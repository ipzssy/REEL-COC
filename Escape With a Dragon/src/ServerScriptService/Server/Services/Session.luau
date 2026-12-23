--!strict
-- État de session d'un joueur connecté : profil persistant + données volatiles (base, œuf porté...).
-- Point unique de mutation de l'argent et de synchronisation client.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Catalog = require(Shared.Catalog)
local Economy = require(Shared.Logic.Economy)
local IndexBonus = require(Shared.Logic.IndexBonus)
local SpeedBonus = require(Shared.Logic.SpeedBonus)
local PisteDraconique = require(Shared.Logic.PisteDraconique)
local CFG_PISTE = require(Shared.Config.PisteDraconique) :: any
local DragonRoles = require(Shared.Logic.DragonRoles)
local Net = require(Shared.Net)
local DataService = require(script.Parent.DataService)

export type Volatile = {
	baseIndex: number,
	carryingEgg: { [string]: any }?,
	chasedBy: number?, -- index de biome du gardien qui poursuit
	stunnedUntil: number,
	-- à dos de dragon (MountService) ; bapteme : monture temporaire du baptême de l'air (BaptemeService)
	-- V253 suite : depart = dragon de départ monté sans rôle (il a quitté son habitat `perchoir`) ; selleVol = clé de
	-- Config/Vol.Selles imposée (harnais d'apprenti : selle la plus lente)
	mount: {
		uid: string,
		speed: number,
		strength: number,
		bapteme: boolean?,
		depart: boolean?,
		perchoir: number?,
		selleVol: string?,
	}?,
	inWildAtNightfall: boolean,
	friendCount: number,
	joinedAt: number,
	adminSpeed: number?, -- Admin, places de test : vitesse imposée (commande test.vitesse)
	training: { last: number }?, -- phase 9 : séance d'entraînement en cours (TrainingService)
}

local Session = {}
Session.Volatile = {} :: { [Player]: Volatile }

function Session.profile(player: Player): { [string]: any }?
	return DataService.Profiles[player]
end

function Session.upgradeLevel(profile: { [string]: any }, id: string): number
	return profile.upgrades[id] or 0
end

-- ===== Index (phase 7) : bonus permanents des catégories terminées, recalculés à chaque découverte =====
local indexCategories = IndexBonus.categories(Catalog.indexCatalog(), GameConfig.IndexBonus)
local indexCache: { [any]: { progress: { IndexBonus.Progress }, totals: IndexBonus.Totals } } = {}
setmetatable(indexCache :: any, { __mode = "k" })

function Session.index(profile: { [string]: any }): ({ IndexBonus.Progress }, IndexBonus.Totals)
	local c = indexCache[profile]
	if not c then
		local progress, totals = IndexBonus.evaluate(profile.index, indexCategories)
		c = { progress = progress, totals = totals }
		indexCache[profile] = c
	end
	return c.progress, c.totals
end

function Session.indexBonus(profile: { [string]: any }): IndexBonus.Totals
	local _, totals = Session.index(profile)
	return totals
end

-- ===== Compagnons (phase 7) : jamais producteurs ni monture, une espèce ne compte qu'une fois =====
function Session.companionBonus(profile: { [string]: any }): { strength: number, speed: number, luck: number }
	local cfg = GameConfig.Companions
	local list = {}
	for _, d in profile.dragons do
		local sp = Catalog.Dragons[d.species]
		if sp and DragonRoles.roleOf(d) == "companion" then
			table.insert(list, {
				species = d.species,
				stat = cfg.Stat[sp.archetype] or "luck",
				value = DragonRoles.companionValue(
					Catalog.rarityRank(sp.rarity),
					Catalog.mutationRank(d.mutation),
					cfg
				),
			})
		end
	end
	return DragonRoles.companionTotals(list, cfg.CapPerStat, cfg.Max)
end

function Session.strength(profile: { [string]: any }): number
	local u = GameConfig.Upgrades.Strength
	return (5 + Session.upgradeLevel(profile, "Strength") * u.PerLevel)
		* (1 + Session.indexBonus(profile).strength + Session.companionBonus(profile).strength)
end

-- Phase 9 : bonus des lézards explorateurs (fraction), réduit de moitié avec un œuf. PROVISOIRE.
function Session.explorerBonus(profile: { [string]: any }, carrying: boolean): number
	local cfg = GameConfig.Explorers :: any
	local values = {}
	for _, l in profile.lizards do
		local sp = Catalog.Lizards[l.species]
		if sp and l.role == "explorer" then
			table.insert(values, SpeedBonus.explorerValue(Catalog.rarityRank(sp.rarity), l.level or 0, cfg))
		end
	end
	return SpeedBonus.explorerTotal(values, carrying, cfg)
end

function Session.speedBonus(profile: { [string]: any }, avecOeuf: boolean?): number
	local t = profile.training
	-- V318 (2026-12-19) : la Vitesse ne s'achète plus. Les niveaux déjà achetés restent un PLANCHER (jamais une perte,
	-- jamais un cumul avec la piste qui la remplace) : bonus = max(vitesse achetée, vitesse de la piste).
	local achetee = Session.upgradeLevel(profile, "Speed") * GameConfig.Upgrades.Speed.PerLevel
	local piste = PisteDraconique.vitesse(
		if type(profile.piste) == "table" then profile.piste.level or 0 else 0,
		if t then SpeedBonus.trainingFlat(t.level or 0, GameConfig.Training :: any) else 0,
		CFG_PISTE
	) -- 2026-12-18 : Piste draconique (l'ancienne station de vitesse reste un plancher)
		* (if avecOeuf then CFG_PISTE.VitesseAvecOeuf else 1) -- un œuf porté : facteur de la piste (1 depuis V318)
	local flat = math.max(achetee, piste)
	-- bonus d'Index en % de la vitesse totale (base + améliorations)
	return flat
		+ (GameConfig.Player.BaseWalkSpeed + flat)
			* (Session.indexBonus(profile).speed + Session.companionBonus(profile).speed)
end

-- Vitesse du joueur SANS le poids d'un œuf : base + améliorations + Index + compagnons, puis monture éventuelle.
function Session.freeSpeed(player: Player): number
	local profile, v = Session.profile(player), Session.Volatile[player]
	if v and v.adminSpeed then
		return v.adminSpeed
	end
	local base = GameConfig.Player.BaseWalkSpeed
		+ (if profile then Session.speedBonus(profile, v ~= nil and v.carryingEgg ~= nil) else 0)
	if profile then
		base *= 1 + Session.explorerBonus(profile, v ~= nil and v.carryingEgg ~= nil)
	end
	if not v or not v.mount then
		return base
	end
	local m = GameConfig.Mounts
	return DragonRoles.rideSpeed(base, v.mount.speed, v.carryingEgg ~= nil, m.CarryFactor, m.MaxSpeed)
end

function Session.friendBonus(player: Player): number
	local v = Session.Volatile[player]
	local n = if v then v.friendCount else 0
	return Economy.friendBonus(n, GameConfig.Friends.BonusPerFriend, GameConfig.Friends.MaxBonus)
end

function Session.sellMultiplier(player: Player, profile: { [string]: any }): number
	return (1 + Session.upgradeLevel(profile, "OrbSellValue") * GameConfig.Upgrades.OrbSellValue.PerLevel)
		* (1 + profile.rebirths * GameConfig.Rebirth.MultiplierPerRebirth)
		* (1 + Session.friendBonus(player))
		* (1 + Session.indexBonus(profile).money)
		* (1 + Session.indexBonus(profile).production)
end

function Session.addMoney(player: Player, amount: number, _source: string)
	local profile = Session.profile(player)
	if not profile or amount ~= amount or amount <= 0 or amount == math.huge then
		return
	end
	amount = math.floor(amount)
	profile.money += amount
	profile.totalEarned += amount
	profile.seasonXp += math.max(1, math.floor(math.log10(amount + 1)))
	local ls = player:FindFirstChild("leaderstats")
	if ls then
		(ls:FindFirstChild("Argent") :: NumberValue).Value = profile.money
	end
	Session.fact(player, "money_changed")
end

-- Débit atomique : renvoie false sans rien modifier si les fonds manquent.
function Session.spend(player: Player, amount: number): boolean
	local profile = Session.profile(player)
	if not profile or amount ~= amount or amount < 0 then
		return false
	end
	if profile.money < amount then
		return false
	end
	profile.money -= amount
	local ls = player:FindFirstChild("leaderstats")
	if ls then
		(ls:FindFirstChild("Argent") :: NumberValue).Value = profile.money
	end
	return true
end

-- Faits utiles à l'assistance (branché par AssistanceService) : aucune règle du jeu n'en dépend.
Session.onFact = nil :: ((Player, string, number) -> ())?
Session.assistView = nil :: ((Player) -> { [string]: any }?)? -- branché par AssistanceService (refonte V2)
-- V324 : écouteurs supplémentaires (introduction) : l'assistance garde Session.onFact
local factListeners: { (Player, string, number) -> () } = {}
function Session.addFactListener(f: (Player, string, number) -> ())
	table.insert(factListeners, f)
end
function Session.fact(player: Player, event: string, amount: number?)
	local f = Session.onFact
	if f then
		f(player, event, amount or 1)
	end
	for _, g in factListeners do
		task.spawn(g, player, event, amount or 1)
	end
end

-- Vitesse de marche hors portage d'œuf et hors étourdissement (amélioration Vitesse + bonus d'Index).
-- V324 (corrections) : joueur à l'étape du premier œuf de l'introduction : la nuit ne l'arrête pas
-- (zone sauvage ouverte pour lui, nid du biome 1 rempli, vol permis) ; le tutoriel marche à toute heure.
function Session.introNuit(player: Player): boolean
	local e = player:GetAttribute("IntroEtape")
	return e == "oeuf" or e == "fuite"
end

function Session.refreshWalkSpeed(player: Player)
	local profile, v = Session.profile(player), Session.Volatile[player]
	if not profile or not v or v.carryingEgg or os.clock() < v.stunnedUntil then
		return
	end
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = Session.freeSpeed(player)
	end
end

function Session.discover(profile: { [string]: any }, kind: string, id: string)
	profile.index[kind] = profile.index[kind] or {}
	if not profile.index[kind][id] then
		profile.index[kind][id] = true
		indexCache[profile] = nil -- bonus recalculés
		for player, p in DataService.Profiles do
			if p == profile then
				Session.refreshWalkSpeed(player) -- bonus d'Index « vitesse » appliqué tout de suite
			end
		end
	end
end

-- Audit C6 : l'état complet d'un joueur avancé (dragons, lézards, Index…) partait chaque seconde vers chaque joueur.
-- Seules les parties modifiées sont envoyées ; l'événement est fiable et ordonné, le client les recolle
-- (Controllers/State). Première synchronisation d'une session : état complet.
local dernierEnvoi: { [Player]: { [string]: any } } = {}
setmetatable(dernierEnvoi :: any, { __mode = "k" })

local function empreinte(v: any): any
	if type(v) ~= "table" then
		return v
	end
	local ok, json = pcall(HttpService.JSONEncode, HttpService, v)
	return if ok then json else {} -- illisible : toujours considéré comme changé
end

local function envoyerEtat(player: Player, etat: { [string]: any })
	local avant = dernierEnvoi[player]
	local maintenant: { [string]: any } = {}
	local change: { [string]: any } = {}
	local retires: { string } = {}
	for cle, valeur in etat do
		local e = empreinte(valeur)
		maintenant[cle] = e
		if not avant or avant[cle] ~= e then
			change[cle] = valeur
		end
	end
	for cle in avant or {} :: { [string]: any } do
		if maintenant[cle] == nil then
			table.insert(retires, cle)
		end
	end
	dernierEnvoi[player] = maintenant
	if avant and next(change) == nil and #retires == 0 then
		return -- rien de neuf
	end
	Net.event("StateSync"):FireClient(player, change, avant ~= nil, retires)
end

-- Sous-ensemble PUBLIC du profil envoyé au client (jamais de reçus ni de données internes).
function Session.sync(player: Player)
	local profile = Session.profile(player)
	local v = Session.Volatile[player]
	if not profile or not v then
		return
	end
	local eggs = {}
	for uid, e in profile.eggs do
		eggs[uid] = {
			eggId = e.eggId,
			size = e.size,
			state = e.state,
			incubator = e.incubator,
			readyAt = e.readyAt,
			startedAt = e.startedAt,
			rarityHint = e.rarityHint,
			guaranteedMutation = e.guaranteedMutation,
		}
	end
	envoyerEtat(player, {
		money = profile.money,
		backpack = profile.backpack,
		backpackValue = math.floor(profile.backpackValue * Session.sellMultiplier(player, profile)),
		backpackCapacity = GameConfig.Backpack.Capacity,
		collector = profile.collector,
		rebirths = profile.rebirths,
		upgrades = profile.upgrades,
		items = profile.items,
		saddles = profile.saddles,
		saddle = profile.saddle,
		mounted = v.mount ~= nil,
		perchoir = if v.mount and v.mount.depart then v.mount.perchoir else nil, -- habitat gardé au dragon de départ (F334)
		companionBonus = Session.companionBonus(profile),
		productionSlots = profile.productionSlots,
		strength = Session.strength(profile),
		speed = Session.freeSpeed(player),
		friendBonus = Session.friendBonus(player),
		dragons = profile.dragons,
		lizards = profile.lizards,
		explorerSlots = profile.explorerSlots or 0, -- phase 9
		explorerBonus = Session.explorerBonus(profile, false),
		training = profile.training,
		piste = profile.piste, -- 2026-12-18 : Piste draconique
		eggs = eggs,
		rollSlots = profile.rollSlots,
		index = profile.index,
		indexProgress = (Session.index(profile)),
		indexBonus = Session.indexBonus(profile),
		baseIndex = v.baseIndex,
		tutorial = profile.tutorial, -- ancien tutoriel : conservé dans la sauvegarde, plus affiché (refonte V2)
		assist = if Session.assistView then Session.assistView(player) else nil,
		settings = profile.settings,
		seasonXp = profile.seasonXp,
		carryingEgg = v.carryingEgg ~= nil,
		intro = profile.intro, -- V324 : introduction des 90 premières secondes
		cadeaux = profile.cadeaux, -- V324 : cadeaux journaliers
	})
end

function Session.notify(player: Player, kind: string, text: string)
	Net.event("Notify"):FireClient(player, kind, text)
end

function Session.notifyAll(kind: string, text: string)
	Net.event("Notify"):FireAllClients(kind, text)
end

function Session.rarityName(id: string): string
	local r = Catalog.Rarities[id]
	return if r then r.name else id
end

-- Audit C7 : chaque joueur est isolé. Une erreur sur un profil est signalée et n'arrête plus la boucle des autres.
-- Un joueur dont la sauvegarde finale est en cours est ignoré : rien ne doit plus changer dans son profil.
local derniereAlerte = -math.huge
function Session.forEach(fn: (Player, { [string]: any }, Volatile) -> ())
	for _, player in Players:GetPlayers() do
		local p, v = Session.profile(player), Session.Volatile[player]
		if p and v and not DataService.enDepart(player) then
			local ok, erreur = (pcall :: any)(fn, player, p, v)
			if not ok and os.clock() - derniereAlerte > 5 then
				derniereAlerte = os.clock()
				warn("[Session] erreur isolée sur un joueur : " .. tostring(erreur))
			end
		end
	end
end

return Session
