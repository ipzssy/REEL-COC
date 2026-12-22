--!strict
-- Refonte V2, phase 1 : assistance contextuelle non bloquante (remplace TutorialService et son ordre imposé).
-- Relie les faits réels du jeu à la logique pure (Shared/Logic/Assistance). Le client affiche l'indication choisie
-- ici (State.assist) ; il peut seulement changer le niveau, le chemin lumineux, ou repousser l'indication.
-- Aucun blocage : aucune règle du jeu ne dépend de l'assistance.

local Players = game:GetService("Players")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Layout = require(Shared.Config.Layout)
local Assistance = require(Shared.Logic.Assistance)
local RollSocles = require(game.ReplicatedStorage.Shared.Logic.RollSocles)
local Economy = require(Shared.Logic.Economy)
local EconomieActive = require(Shared.EconomieActive)
local Catalog = require(Shared.Catalog)
local MontureDepart = require(Shared.Logic.MontureDepart)
local Introduction = require(Shared.Logic.Introduction)
local Sensations = require(Shared.Config.Sensations)
local DataService = require(script.Parent.DataService)
local Session = require(script.Parent.Session)
local Guard = require(script.Parent.Guard)
local DayNightService = require(script.Parent.DayNightService)

local AssistanceService = {}

local snoozes: { [Player]: { [string]: number } } = {}
local shown: { [Player]: string? } = {}
local shownSince: { [Player]: number } = {} -- début d'affichage du conseil courant
local ignored: { [Player]: { [string]: number } } = {} -- conseils retirés faute d'être suivis (session)

local function compter(t: { [string]: any }, f: ((any) -> boolean)?): number
	local n = 0
	for _, v in t do
		if not f or f(v) then
			n += 1
		end
	end
	return n
end

-- V253 : branché par BaptemeService ; (profil) -> (baptême proposable maintenant, baptême connu d'office)
AssistanceService.faitsBapteme = nil :: (({ [string]: any }) -> (boolean, boolean))?

-- V253 suite : monture rapide du dragon de départ. Joueur qui sait déjà monter : monture choisie, selle, Renaissance.
local function montureConnue(p: { [string]: any }): boolean
	if (tonumber(p.rebirths) or 0) >= 1 then
		return true
	end
	for _, possede in p.saddles or {} do
		if possede then
			return true
		end
	end
	for _, d in p.dragons or {} do
		if d.role == "mount" and not d.slot then
			return true
		end
	end
	return false
end
-- Une monture choisie, ou le dragon de départ (harnais d'apprenti gratuit), peut être montée.
function AssistanceService.montureDispo(p: { [string]: any }): boolean
	local dragons = p.dragons or {}
	if MontureDepart.monture(dragons) then
		return true
	end
	return Sensations.Monture.Depart.Actif and MontureDepart.dragonDepart(dragons, GameConfig.StarterDragon) ~= nil
end

function AssistanceService.facts(p: { [string]: any }): Assistance.Facts
	local U = GameConfig.Upgrades.LizardHarvestSpeed
	local niveaux = p.upgrades
	local lv = niveaux.LizardHarvestSpeed or 0
	-- V324 : lancer est gratuit, c'est l'ADOPTION du lézard tiré qui se paie (audit F20) : prix du moins cher en attente
	local nbLezards = compter(p.lizards)
	local prixAttente: number? = nil
	for _, r in p.rollSlots or {} do
		local l = if RollSocles.adoptable(r) then Catalog.Lizards[r.lizard] else nil
		if l then
			local prix = RollSocles.prixAdoption(l.price, p.rebirths, GameConfig.Roll :: any)
			prixAttente = math.min(prixAttente or prix, prix)
		end
	end
	-- jamais un conseil d'achat qui empêcherait d'adopter le tout premier lézard
	local function bloque(cout: number): boolean
		return nbLezards == 0 and prixAttente ~= nil and p.money - cout < prixAttente
	end
	local function achat(id: string): (boolean, number)
		local u = (GameConfig.Upgrades :: any)[id]
		local n = niveaux[id] or 0
		local cout = EconomieActive.coutAmelioration(id, u, n)
		return n < u.Max and p.money >= cout and not bloque(cout), cout
	end
	local vitessePayable = achat("LizardHarvestSpeed")
	local valeurPayable = achat("OrbSellValue")
	local lezardsPayable = achat("LizardSlots")
	local b = GameConfig.Base
	local places = p.productionSlots or b.StartingProductionSlots
	local prixHabitat = Economy.slotPrice(
		places + 1,
		b.StartingProductionSlots,
		b.SlotBasePrice,
		b.SlotPriceGrowth,
		p.rebirths,
		b.SlotRebirthPriceIncrease
	)
	local baptemeDispo, baptemeConnu = false, false
	local fb = AssistanceService.faitsBapteme
	if fb then
		baptemeDispo, baptemeConnu = fb(p)
	end
	return {
		placedDragons = compter(p.dragons, function(d)
			return d.slot ~= nil
		end),
		unplacedDragons = compter(p.dragons, function(d)
			return d.slot == nil and d.role ~= "mount" and d.role ~= "companion" -- monture, compagnon : à leur place
		end),
		orbsSold = p.stats.soldByHand or 0,
		money = p.money,
		lizardUpgrades = lv,
		lizards = nbLezards,
		eggsSecured = p.stats.eggsSecured or p.stats.eggsStolen or 0,
		incubating = compter(p.eggs, function(e)
			return e.state == "incubating"
		end),
		hatched = p.stats.eggsHatched or 0,
		eggsHeld = compter(p.eggs, function(e)
			return e.state == "inventory"
		end),
		collector = p.collector or 0,
		backpack = p.backpack or 0,
		upgradeAffordable = lv < U.Max and vitessePayable,
		rollAffordable = prixAttente ~= nil and p.money >= prixAttente,
		adoptPending = prixAttente ~= nil,
		upgradeBlocksAdopt = false, -- déjà compté dans chaque « payable » (bloque)
		habitats = places - b.StartingProductionSlots,
		habitatPayable = places < b.MaxProductionSlots and p.money >= prixHabitat and not bloque(prixHabitat),
		valeurOrbes = niveaux.OrbSellValue or 0,
		valeurPayable = valeurPayable,
		lezardsActifs = niveaux.LizardSlots or 0,
		lezardsPayable = lezardsPayable,
		baptemeDispo = baptemeDispo,
		baptemeConnu = baptemeConnu,
		revenu = tonumber(p.totalEarned) or 0,
		montureDispo = AssistanceService.montureDispo(p),
		montureConnue = montureConnue(p),
	}
end

local function state(p: { [string]: any }): Assistance.State
	local a = p.assistance
	if type(a) ~= "table" then
		a = Assistance.new()
		p.assistance = a
	end
	a.done = a.done or {}
	a.grimoire = a.grimoire or {}
	if not Assistance.validLevel(a.level) then
		a.level = "complet"
	end
	if a.cheminV312 == nil then -- V312 : une seule fois, le chemin lumineux devient actif (désactivable dans Réglages)
		a.cheminV312 = true
		a.path = true
	end
	a.path = a.path == true
	return a
end

-- Calcule l'indication du moment ; renvoie vrai si elle a changé (le client est alors resynchronisé).
function AssistanceService.refresh(player: Player): boolean
	local p = Session.profile(player)
	local v = Session.Volatile[player]
	if not p or not v then
		return false
	end
	local a = state(p)
	local f = AssistanceService.facts(p)
	local learned = Assistance.learn(a, f)
	local ctx = {
		carryingEgg = v.carryingEgg ~= nil,
		duel = player:GetAttribute("EnDuel") == true,
		mounted = v.mount ~= nil,
		-- audit F89 : pendant l'introduction, le client cache l'aide ; comptée comme « montrée puis ignorée », la première
		-- (« Récolte tes orbes ») était reportée et l'Index passait devant
		busy = Introduction.active(p.intro),
		night = DayNightService.IsNight,
		now = os.clock(),
		snoozed = snoozes[player],
	}
	local hint = Assistance.pick(a, f, ctx)
	-- CQ phase 1 : un conseil resté affiché sans être suivi se retire seul, puis revient de plus en plus tard
	if
		hint
		and hint == shown[player]
		and os.clock() - (shownSince[player] or os.clock()) > Assistance.DisplaySeconds
	then
		local counts = ignored[player] or {}
		counts[hint] = (counts[hint] or 0) + 1
		ignored[player] = counts
		local reports = snoozes[player] or {}
		reports[hint] = os.clock() + Assistance.ignoreDelay(counts[hint])
		snoozes[player] = reports
		ctx.snoozed = reports
		hint = Assistance.pick(a, f, ctx)
	end
	if hint then
		a.grimoire[hint] = true -- page ouverte dès que l'indication a été montrée
	end
	local changed = learned or hint ~= shown[player]
	if hint ~= shown[player] then
		shownSince[player] = os.clock()
	end
	shown[player] = hint
	return changed
end

-- Vue envoyée au client (Session.sync)
function AssistanceService.view(player: Player): { [string]: any }?
	local p = Session.profile(player)
	if not p then
		return nil
	end
	local a = state(p)
	return { hint = shown[player], level = a.level, path = a.path, grimoire = a.grimoire, done = a.done }
end

function AssistanceService.fact(player: Player, event: string, _amount: number)
	local p = Session.profile(player)
	if not p then
		return
	end
	local a = state(p)
	local learned = Assistance.event(a, event, AssistanceService.facts(p))
	if AssistanceService.refresh(player) or learned then
		Session.sync(player)
	end
end

function AssistanceService.start()
	Session.onFact = AssistanceService.fact
	Session.assistView = AssistanceService.view
	DataService.Loaded.Event:Connect(function(player: Player, p)
		local a = state(p)
		-- ancien tutoriel : les étapes déjà passées deviennent des connaissances (ajout seulement, jamais de perte)
		local t = p.tutorial
		if type(t) == "table" then
			Assistance.fromTutorial(a, tonumber(t.step))
		end
		AssistanceService.refresh(player)
		Session.sync(player)
	end)
	Players.PlayerRemoving:Connect(function(player)
		snoozes[player] = nil
		shown[player] = nil
		shownSince[player] = nil
		ignored[player] = nil
	end)
	Guard.on(
		"Assistance",
		{ { kind = "string", oneOf = { "complet", "discret", "aucun", "chemin_on", "chemin_off", "plus_tard" } } },
		function(player, action: string)
			local p = Session.profile(player)
			if not p then
				return
			end
			local a = state(p)
			if Assistance.validLevel(action) then
				a.level = action
			elseif action == "chemin_on" or action == "chemin_off" then
				a.path = action == "chemin_on"
			elseif action == "plus_tard" then
				local h = shown[player]
				if h then
					local reports = snoozes[player] or {}
					reports[h] = os.clock() + Assistance.SnoozeSeconds
					snoozes[player] = reports
				end
			end
			AssistanceService.refresh(player)
			Session.sync(player)
		end
	)
	Guard.on("IndexOpened", {}, function(player)
		AssistanceService.fact(player, "index_opened", 1)
	end)
	-- faits de position et conditions qui changent sans événement (argent, nuit, collecteur, œuf porté)
	task.spawn(function()
		while true do
			task.wait(0.5)
			for _, player in Players:GetPlayers() do
				local p, v = Session.profile(player), Session.Volatile[player]
				local char = player.Character
				local r = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
				if p and v and r then
					local a = state(p)
					if not a.done.rejoindre_base then
						if
							(Layout.toWorld(v.baseIndex, Vector3.new(0, 3, 4) * Layout.Echelle) - r.Position).Magnitude
							< 24
						then
							AssistanceService.fact(player, "entered_base", 1)
						end
					end
					if not a.done.zone_sauvage and Layout.biomeAt(r.Position) > 0 then
						AssistanceService.fact(player, "entered_wild", 1)
					end
					if AssistanceService.refresh(player) then
						Session.sync(player)
					end
				end
			end
		end
	end)
end

return AssistanceService
