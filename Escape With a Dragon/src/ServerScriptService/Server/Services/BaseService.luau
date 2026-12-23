--!strict
-- Attribution des 4 bases, apparition, leaderstats, bonus d'amis, emplacements de production.

local Players = game:GetService("Players")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Layout = require(Shared.Config.Layout)
local Catalog = require(Shared.Catalog)
local Economy = require(Shared.Logic.Economy)
local MutationStats = require(Shared.Logic.MutationStats)
local MeilleursDragons = require(Shared.Logic.MeilleursDragons)
local DataService = require(script.Parent.DataService)
local Session = require(script.Parent.Session)
local Guard = require(script.Parent.Guard)
local WorldBuilder = require(script.Parent.Parent.World.WorldBuilder)

local BaseService = {}
BaseService.RolesChanged = Instance.new("BindableEvent") -- (player) un dragon a changé de rôle (MountService)
local owners: { [number]: Player } = {}

function BaseService.baseOf(player: Player): WorldBuilder.BaseRefs?
	local v = Session.Volatile[player]
	return if v then WorldBuilder.Bases[v.baseIndex] else nil
end

-- V253 : apparition dans la cour, personnage tourné vers l'habitat 1 (dragon de départ), à l'horizontale. Le repère
-- de chaque base (Layout.Bases) gère l'orientation : base 1, -Z local = +X monde ; les bases d'en face sont tournées.
-- Audit F1 : `versSortie` tourne le personnage vers la porte (première minute : la base est vide, l'œuf est dehors).
function BaseService.homeCFrame(baseIndex: number, versSortie: boolean?): CFrame
	local origin = Layout.Bases[baseIndex]
	local de = Layout.Local.Spawn
	if versSortie then
		return origin * CFrame.new(de) -- la porte de chaque base est du côté -Z local
	end
	local vers = Layout.slotLocal(1)
	local cible = Vector3.new(vers.X, de.Y, vers.Z)
	if (cible - de).Magnitude < 0.1 then
		return origin * CFrame.new(de) * CFrame.Angles(0, math.pi, 0)
	end
	return origin * CFrame.lookAt(de, cible)
end

-- Nouveaux profils de la session : joueur -> uid du dragon de départ (ProductionService, première expérience).
BaseService.Nouveaux = {} :: { [Player]: string }

-- Crée une instance de dragon dans le profil (unique point de création).
function BaseService.createDragon(
	profile: { [string]: any },
	speciesId: string,
	sizeId: string,
	mutation: string,
	reserve: number? -- habitat à laisser libre (perchoirReserve)
): string?
	local species = Catalog.Dragons[speciesId]
	local size = Catalog.Sizes[sizeId]
	if not species or not size or not Catalog.Mutations[mutation] then
		return nil
	end
	local uid = DataService.newUid(profile)
	profile.dragons[uid] = {
		species = speciesId,
		level = 1,
		size = sizeId,
		mutation = mutation,
		power = math.floor(species.baseStats.power * size.powerMult),
		slot = nil,
		obtainedAt = os.time(),
	}
	Session.discover(profile, "dragons", speciesId)
	Session.discover(profile, "mutations", mutation)
	Session.discover(profile, "sizes", sizeId)
	BaseService.autoAssign(profile, uid, reserve)
	return uid
end

-- F316 : habitat que le dragon de départ a laissé le temps d'une balade. Il l'attend : personne ne s'y installe tout
-- seul, sinon il ne travaille plus à la descente (nil : pas de balade en cours).
function BaseService.perchoirReserve(player: Player): number?
	local v = Session.Volatile[player]
	local m = v and v.mount
	return if m and m.depart then m.perchoir else nil
end

function BaseService.autoAssign(profile: { [string]: any }, uid: string, reserve: number?)
	local used = {}
	if reserve then
		used[reserve] = true
	end
	for _, d in profile.dragons do
		if d.slot then
			used[d.slot] = true
		end
	end
	for s = 1, profile.productionSlots do
		if not used[s] then
			profile.dragons[uid].slot = s
			return
		end
	end
end

-- Dragons du joueur avec leur production théorique, sans les multiplicateurs communs à tous (même calcul que l'écran).
local function entreesDragons(profile: { [string]: any }): { MeilleursDragons.Entree }
	local liste: { MeilleursDragons.Entree } = {}
	local du = GameConfig.DragonUpgrades
	for uid, d in profile.dragons do
		local sp = Catalog.Dragons[d.species]
		if sp then
			local mutation = Catalog.Mutations[d.mutation]
			local size = Catalog.Sizes[d.size]
			local rar = Catalog.Rarities[sp.rarity].productionMult
			local puissance = MutationStats.power(d.power or 0, mutation)
			local orbe = Economy.orbValue({
				species = d.species,
				level = d.level or 1,
				sizeMult = if size then size.powerMult else 1,
				mutation = d.mutation,
				power = puissance,
			}, {
				rarityMult = rar,
				mutationMult = if mutation then mutation.mult else 1,
				baseProduction = sp.baseStats.baseProduction,
				sellUpgradeLevel = 0,
				sellPerLevel = 0,
				rebirths = 0,
				rebirthPerLevel = 0,
				friendBonus = 0,
				boostMult = 1,
				indexBonus = 0,
			})
			local vitesse = Economy.dragonSpeed(
				MutationStats.speed(sp.baseStats.speed, mutation),
				d.speedLevel or 0,
				du.Speed.PerLevel
			)
			local trajet =
				Economy.tripSeconds(sp.baseStats.tripSeconds, vitesse, GameConfig.Production.ReferenceSpeed, false, 1)
			table.insert(
				liste,
				{
					uid = uid :: string,
					slot = d.slot,
					locked = d.locked,
					role = if d.role == "mount" or d.role == "companion" then d.role else nil,
					production = orbe * 60 / math.max(0.01, trajet),
					vitesse = 1 / math.max(0.01, trajet),
					puissance = puissance,
				} :: any
			)
		end
	end
	return liste
end

-- Habitat de plus (menu ou panneau, audit C10) ou habitat laissé libre (F317) : le meilleur dragon qui attend une place
-- s'y installe tout de suite. Renvoie son uid, nil si personne n'a bougé.
function BaseService.installerEnAttente(player: Player, profile: { [string]: any }): string?
	local choix: MeilleursDragons.Entree? = nil
	for _, e in entreesDragons(profile) do
		if not e.slot and not e.role and not BaseService.enSelle(player, e.uid) then
			if not choix or e.production > choix.production then
				choix = e
			end
		end
	end
	if not choix then
		return nil
	end
	BaseService.autoAssign(profile, choix.uid, BaseService.perchoirReserve(player))
	return if profile.dragons[choix.uid].slot then choix.uid else nil
end

-- Audit C13 : le dragon qui porte son joueur ne change ni de place, ni de forme, ni de propriétaire (uid nil : n'importe
-- quel dragon monté). Avant : chute en plein vol, ou dragon à la fois au travail et sous le joueur.
BaseService.DESCENDS = "Descends d'abord de ton dragon"
function BaseService.enSelle(player: Player, uid: string?): boolean
	local v = Session.Volatile[player]
	local m = v and v.mount
	return m ~= nil and (uid == nil or m.uid == uid)
end

function BaseService.refreshSlots(player: Player)
	local base, profile = BaseService.baseOf(player), Session.profile(player)
	if not base or not profile then
		return
	end
	for i, slot in base.slots do
		local unlocked = i <= profile.productionSlots
		slot:SetAttribute("Unlocked", unlocked)
		slot.Color = if unlocked then Color3.fromRGB(150, 120, 230) else Color3.fromRGB(90, 90, 100)
		slot.Material = if unlocked then Enum.Material.Marble else Enum.Material.Slate
	end
end

local function countFriends(player: Player): number
	local n = 0
	for _, other in Players:GetPlayers() do
		if other ~= player then
			local ok, isFriend = pcall(player.IsFriendsWith, player, other.UserId)
			if ok and isFriend then
				n += 1
			end
		end
	end
	return n
end

local function refreshFriends()
	for _, player in Players:GetPlayers() do
		local v = Session.Volatile[player]
		if v then
			v.friendCount = countFriends(player)
			Session.sync(player)
		end
	end
end

local function onLoaded(player: Player, profile: { [string]: any })
	local index: number? = nil
	for i = 1, #Layout.Bases do
		if not owners[i] then
			index = i
			break
		end
	end
	if not index then
		player:Kick("Serveur complet.")
		return
	end
	owners[index] = player
	Session.Volatile[player] = {
		baseIndex = index,
		carryingEgg = nil,
		chasedBy = nil,
		stunnedUntil = 0,
		inWildAtNightfall = false,
		friendCount = 0,
		joinedAt = os.time(),
	}
	local base = WorldBuilder.Bases[index]
	base.model:SetAttribute("OwnerUserId", player.UserId)
	base.model:SetAttribute("Rebirths", profile.rebirths)
	local label = base.sign:FindFirstChild("Label") :: TextLabel
	label.Text = "Base de " .. player.DisplayName
	-- V324 (brief §1 et §4) : un nouveau joueur commence SANS dragon ni lézard. Son premier dragon (RARE garanti) naît de
	-- l'œuf qu'il vole pendant l'introduction (IntroService) ; aucun lézard n'est offert (il l'obtient au Roll).
	-- Les joueurs d'avant la V324 gardent tout ce qu'ils possèdent (dragons et lézards).
	local IntroService = require(script.Parent.IntroService) :: any
	IntroService.init(player, profile)
	if
		next(profile.dragons) ~= nil
		and type(profile.assistance) == "table"
		and type(profile.assistance.done) == "table"
	then
		-- profil existant : l'accueil du dragon de départ (une fois par profil) n'est jamais joué (ajout sans perte)
		profile.assistance.done.bienvenue = true
	end
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	local money = Instance.new("NumberValue")
	money.Name = "Argent"
	money.Value = profile.money
	money.Parent = ls
	local reb = Instance.new("IntValue")
	reb.Name = "Rebirth"
	reb.Value = profile.rebirths
	reb.Parent = ls
	ls.Parent = player
	player:SetAttribute("BaseIndex", index)
	BaseService.refreshSlots(player)
	-- à part : jusqu'à six questions à Roblox l'une après l'autre ; le joueur attendait au point d'apparition par défaut
	task.spawn(refreshFriends)
	local function apparition(): CFrame
		return BaseService.homeCFrame(index, player:GetAttribute("IntroEtape") == "oeuf")
	end
	player.CharacterAdded:Connect(function(char)
		task.defer(function()
			local root = char:WaitForChild("HumanoidRootPart", 10) :: BasePart?
			if root then
				char:PivotTo(apparition())
			end
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.WalkSpeed = Session.freeSpeed(player)
			end
		end)
	end)
	if player.Character then
		player.Character:PivotTo(apparition())
	end
	Session.sync(player)
end

local function onRemoving(player: Player)
	local v = Session.Volatile[player]
	if v then
		owners[v.baseIndex] = nil
		local base = WorldBuilder.Bases[v.baseIndex]
		base.model:SetAttribute("OwnerUserId", nil)
		base.model:SetAttribute("Rebirths", 0) -- cornes d'or, runes, couronne et tourbillon du joueur parti
		local label = base.sign:FindFirstChild("Label") :: TextLabel
		label.Text = "Base libre"
		for _, slot in base.slots do
			slot:SetAttribute("Unlocked", false)
			-- audit C11 : rien du joueur précédent ne reste affiché dans la base libérée
			for _, attribut in
				{
					"DragonSpecies",
					"DragonDepart",
					"Mutation",
					"VolDebut",
					"VolDuree",
					"VolArrivee",
					"OrbesHabitat",
					"OrbesPortees",
					"Waiting",
				}
			do
				slot:SetAttribute(attribut, nil)
			end
		end
		local orbes = base.model:FindFirstChild("Orbes")
		if orbes then
			orbes:ClearAllChildren()
		end
		if base.collector then
			base.collector:SetAttribute("Count", 0)
		end
		-- incubateurs vidés : ses œufs sont dans sa sauvegarde, plus dans la base libérée
		for _, part in base.incubators do
			for _, attribut in { "ReadyAt", "EggRarity", "OeufUid" } do
				part:SetAttribute(attribut, nil)
			end
			local oeuf = part:FindFirstChild("Oeuf")
			if oeuf then
				oeuf:Destroy()
			end
			local invite = part:FindFirstChild("PoserOeuf") :: ProximityPrompt?
			if invite then
				invite.ActionText = "Poser l'œuf"
			end
		end
	end
	Guard.forget(player)
	BaseService.Nouveaux[player] = nil
	task.defer(function()
		Session.Volatile[player] = nil
		refreshFriends()
	end)
end

function BaseService.start()
	DataService.Loaded.Event:Connect(onLoaded)
	-- Releasing est déclenché avant la sauvegarde finale : Volatile doit encore exister à ce moment.
	Players.PlayerRemoving:Connect(onRemoving)

	-- Préférences joueur : liste blanche stricte (clé -> validation de valeur). Aucune donnée personnelle.
	local function oui(v: any): boolean
		return type(v) == "boolean"
	end
	local SETTINGS: { [string]: (any) -> boolean } = {
		reduceMotion = oui, -- phase 8
		shake = oui,
		skipCutscenes = oui,
		effects = function(v)
			return v == "aucun" or v == "legers" or v == "complets"
		end,
		hideOthers = function(v)
			return type(v) == "boolean"
		end,
		reducedEffects = function(v)
			return type(v) == "boolean"
		end,
		uiScale = function(v)
			return v == 0.85 or v == 1 or v == 1.15
		end,
		volAmbiance = function(v) -- CQ V9 : volume des ambiances de biome (0, 25, 50, 75, 100 %)
			return v == 0 or v == 0.25 or v == 0.5 or v == 0.75 or v == 1
		end,
		volEffets = function(v) -- CQ V9 : volume des effets sonores (gardiens, éclosion, fusion)
			return v == 0 or v == 0.25 or v == 0.5 or v == 0.75 or v == 1
		end,
		graphics = function(v) -- CQ V4 phase 9 : qualité graphique locale
			return v == "auto" or v == "faible" or v == "moyen" or v == "eleve" or v == "ultra"
		end,
	}
	Guard.on(
		"SetSetting",
		{ { kind = "string", maxLen = 24 }, { kind = "any" } },
		function(player, key: string, value: any)
			local profile = Session.profile(player)
			local check = SETTINGS[key]
			if not profile or not check or not check(value) then
				return
			end
			profile.settings[key] = value
			Session.sync(player)
		end
	)

	Guard.on("BuySlot", {}, function(player)
		local profile = Session.profile(player)
		if not profile or profile.productionSlots >= GameConfig.Base.MaxProductionSlots then
			return
		end
		local b = GameConfig.Base
		local price = Economy.slotPrice(
			profile.productionSlots + 1,
			b.StartingProductionSlots,
			b.SlotBasePrice,
			b.SlotPriceGrowth,
			profile.rebirths,
			b.SlotRebirthPriceIncrease
		)
		if not Session.spend(player, price) then
			Session.notify(player, "Error", "Pas assez d'argent")
			return
		end
		profile.productionSlots += 1
		BaseService.installerEnAttente(player, profile)
		BaseService.refreshSlots(player)
		Session.sync(player)
	end)

	Guard.on(
		"AssignDragon",
		{ { kind = "string", maxLen = 12 }, { kind = "number", min = 0, max = GameConfig.Base.MaxProductionSlots } },
		function(player, uid: string, slot: number)
			local profile = Session.profile(player)
			if
				not profile
				or not profile.dragons[uid]
				or slot ~= math.floor(slot)
				or slot > profile.productionSlots
			then
				return
			end
			if BaseService.enSelle(player, uid) or slot == BaseService.perchoirReserve(player) then
				Session.notify(player, "Error", BaseService.DESCENDS)
				return
			end
			for _, d in profile.dragons do
				if d.slot == slot then
					d.slot = nil
				end
			end
			local d = profile.dragons[uid]
			d.slot = if slot == 0 then nil else slot
			if d.slot then
				d.role = nil -- un seul rôle : producteur
				BaseService.RolesChanged:Fire(player)
				Session.fact(player, "dragon_placed")
			end
			Session.sync(player)
		end
	)

	-- « Équiper les meilleurs » (phase 2 intégration) : le serveur classe lui-même les dragons (même calcul que l'écran,
	-- sans les multiplicateurs communs à tous les dragons). Favoris posés gardés, montures et compagnons jamais déplacés,
	-- aucune créature supprimée (tests/meilleursdragons.spec.luau).
	Guard.on("EquipBest", { { kind = "string", oneOf = MeilleursDragons.MODES :: any } }, function(player, mode: string)
		local profile = Session.profile(player)
		if not profile or not MeilleursDragons.valide(mode) then
			return
		end
		local v = Session.Volatile[player]
		if v and v.mount and v.mount.depart then -- son habitat l'attend : ne pas le donner à un autre
			Session.notify(player, "Error", BaseService.DESCENDS)
			return
		end
		local liste = entreesDragons(profile)
		local choix, changes = MeilleursDragons.choisir(liste, profile.productionSlots, mode :: MeilleursDragons.Mode)
		if changes == 0 then
			Session.notify(player, "Equip", "Tes meilleurs dragons sont déjà posés")
			return
		end
		-- CQ intégration V2 : résultat compréhensible (« 2 dragons équipés, 2 retirés ») au lieu de « 4 déplacés »
		local equipes, retires, ranges = 0, 0, 0
		for _, e in liste do
			if not e.role then
				local avant, apres = e.slot, choix[e.uid]
				if avant == nil and apres ~= nil then
					equipes += 1
				elseif avant ~= nil and apres == nil then
					retires += 1
				elseif avant ~= apres then
					ranges += 1
				end
				profile.dragons[e.uid].slot = apres
			end
		end
		BaseService.RolesChanged:Fire(player)
		Session.fact(player, "dragon_placed")
		local morceaux = {}
		if equipes > 0 then
			table.insert(
				morceaux,
				string.format(
					"%d dragon%s équipé%s",
					equipes,
					if equipes > 1 then "s" else "",
					if equipes > 1 then "s" else ""
				)
			)
		end
		if retires > 0 then
			table.insert(morceaux, string.format("%d retiré%s", retires, if retires > 1 then "s" else ""))
		end
		if ranges > 0 then
			table.insert(morceaux, string.format("%d changé%s d'emplacement", ranges, if ranges > 1 then "s" else ""))
		end
		-- « Equip » : réponse à l'action du joueur, affichée même menu ouvert (« Info » attendait la fermeture)
		Session.notify(player, "Equip", table.concat(morceaux, ", "))
		Session.sync(player)
	end, { Count = 2, Window = 2 })

	-- Libérer un dragon (phase 8) : définitif, sans contrepartie. Jamais un dragon protégé, occupé ou le dernier.
	Guard.on("ReleaseDragon", { { kind = "string", maxLen = 12 } }, function(player, uid: string)
		local profile = Session.profile(player)
		local d = profile and profile.dragons[uid]
		if not profile or not d then
			return
		end
		if BaseService.enSelle(player, uid) then
			Session.notify(player, "Error", BaseService.DESCENDS)
			return
		elseif d.locked then
			Session.notify(player, "Error", "Ce dragon est protégé : ouvre d'abord son cadenas")
			return
		elseif d.role then
			Session.notify(player, "Error", "Retire d'abord son rôle de monture ou de compagnon")
			return
		elseif next(profile.dragons, (next(profile.dragons))) == nil then
			Session.notify(player, "Error", "Tu ne peux pas libérer ton dernier dragon")
			return
		end
		profile.dragons[uid] = nil
		Session.sync(player)
		Session.fact(player, "dragon_libere")
	end)
end

function BaseService.slotPrice(profile: { [string]: any }): number
	local b = GameConfig.Base
	return Economy.slotPrice(
		profile.productionSlots + 1,
		b.StartingProductionSlots,
		b.SlotBasePrice,
		b.SlotPriceGrowth,
		profile.rebirths,
		b.SlotRebirthPriceIncrease
	)
end

return BaseService
