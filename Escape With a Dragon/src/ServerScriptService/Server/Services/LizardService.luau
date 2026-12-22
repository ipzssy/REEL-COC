--!strict
-- Lézards travailleurs : collecte -> vente -> collecte, en boucle. Simulation serveur par minuteries,
-- animation côté client via les attributs des objets "Travailleur" (Phase, PhaseStart, PhaseDuration).

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Catalog = require(Shared.Catalog)
local SpeedBonus = require(Shared.Logic.SpeedBonus)
local Economy = require(Shared.Logic.Economy)
local Session = require(script.Parent.Session)
local BaseService = require(script.Parent.BaseService)
local Guard = require(script.Parent.Guard)
local DataService = require(script.Parent.DataService)
local HarvestService = require(script.Parent.HarvestService)
local ProductionService = require(script.Parent.ProductionService)

local LizardService = {}

type Worker = {
	uid: string,
	phase: string,
	start: number,
	duration: number,
	carrying: number,
	carryValue: number,
	obj: Configuration,
}
local workers: { [Player]: { [string]: Worker } } = {}

local PATH_LENGTH = GameConfig.Lizards.TrajetReference

function LizardService.activeSlots(profile: { [string]: any }): number
	return math.min(
		GameConfig.Lizards.MaxActiveSlots,
		GameConfig.Lizards.StartingActiveSlots + Session.upgradeLevel(profile, "LizardSlots")
	)
end

-- Les N meilleurs lézards (débit = capacité × vitesse) travaillent, sauf ceux mis au repos (phase 8).
-- À égalité : le plus ancien d'abord, comme dans l'interface (Donnees.lezards).
function LizardService.activeLizards(profile: { [string]: any }): { string }
	local list = {}
	for uid, l in profile.lizards do
		local s = Catalog.Lizards[l.species]
		if s and not l.rest and l.role ~= "explorer" then -- un explorateur ne récolte jamais
			table.insert(list, { uid = uid, score = s.capacity * s.moveSpeed })
		end
	end
	table.sort(list, function(a, b)
		if a.score ~= b.score then
			return a.score > b.score
		end
		return a.uid < b.uid
	end)
	local out = {}
	for i = 1, math.min(#list, LizardService.activeSlots(profile)) do
		out[i] = list[i].uid
	end
	return out
end

function LizardService.legSeconds(profile: { [string]: any }, speciesId: string): number
	local s = Catalog.Lizards[speciesId]
	local bonus = 1
		+ Session.upgradeLevel(profile, "LizardHarvestSpeed") * GameConfig.Upgrades.LizardHarvestSpeed.PerLevel
		+ Session.indexBonus(profile).harvest
	return PATH_LENGTH / (s.moveSpeed * bonus)
end

-- Débit théorique (orbes/s) pour la progression hors connexion.
function LizardService.throughput(profile: { [string]: any }): number
	local total = 0
	for _, uid in LizardService.activeLizards(profile) do
		local l = profile.lizards[uid]
		local s = Catalog.Lizards[l.species]
		total += s.capacity / (2 * LizardService.legSeconds(profile, l.species) + 0.5)
	end
	return total
end

-- Audit C4 : un lézard rappelé (repos, remplacement, départ du joueur) rend sa charge au collecteur. Avant, les orbes
-- qu'il portait disparaissaient, à chaque déconnexion et à chaque changement d'équipe.
local function rappeler(profile: { [string]: any }, w: Worker)
	if w.carrying > 0 then
		profile.collector += w.carrying
		profile.collectorValue += w.carryValue
		w.carrying, w.carryValue = 0, 0
	end
	w.obj:Destroy()
end

-- Tous les lézards d'un joueur (départ) : appelé une seule fois avec effet, quel que soit l'ordre des événements.
local function rappelerTous(player: Player, profile: { [string]: any }?)
	local mine = workers[player]
	workers[player] = nil
	for _, w in mine or {} :: { [string]: Worker } do
		if profile then
			rappeler(profile, w)
		else
			w.obj:Destroy()
		end
	end
end

local function setPhase(w: Worker, phase: string, now: number, duration: number)
	w.phase, w.start, w.duration = phase, now, duration
	w.obj:SetAttribute("Phase", phase)
	w.obj:SetAttribute("PhaseStart", now)
	w.obj:SetAttribute("PhaseDuration", duration)
	w.obj:SetAttribute("Carrying", w.carrying)
end

local function tick()
	local now = Workspace:GetServerTimeNow()
	Session.forEach(function(player, profile, _v)
		local base = BaseService.baseOf(player)
		if not base then
			return
		end
		local mine = workers[player]
		if not mine then
			mine = {}
			workers[player] = mine
		end
		local folder = base.model:FindFirstChild("Travailleurs") :: Folder?
		if not folder then
			local f = Instance.new("Folder")
			f.Name = "Travailleurs"
			f.Parent = base.model
			folder = f
		end
		local active = LizardService.activeLizards(profile)
		local keep = {}
		for _, uid in active do
			keep[uid] = true
			local l = profile.lizards[uid]
			local w: Worker? = mine[uid]
			local leg = LizardService.legSeconds(profile, l.species)
			if not w then
				local obj = Instance.new("Configuration")
				obj.Name = "Lezard_" .. uid
				obj:SetAttribute("Species", l.species)
				obj.Parent = folder
				local created: Worker =
					{ uid = uid, phase = "", start = now, duration = 0, carrying = 0, carryValue = 0, obj = obj }
				mine[uid] = created
				setPhase(created, "ToCollector", now, leg)
				w = created
			end
			local worker = w :: Worker
			if now < worker.start + worker.duration then
				continue
			end
			if worker.phase == "ToCollector" or worker.phase == "Waiting" then
				-- refonte V2 : le lézard ne laisse plus les orbes au joueur (ancienne étape imposée du tutoriel)
				if profile.collector > 0 then
					local cap = Catalog.Lizards[l.species].capacity
					local take = math.min(cap, profile.collector)
					local avg = profile.collectorValue / profile.collector
					profile.collector -= take
					profile.collectorValue = math.max(0, profile.collectorValue - avg * take)
					worker.carrying, worker.carryValue = take, avg * take
					ProductionService.refreshCollector(player)
					setPhase(worker, "ToSell", now, leg + 0.25)
				else
					setPhase(worker, "Waiting", now, 1)
				end
			elseif worker.phase == "ToSell" then
				HarvestService.sellRaw(player, worker.carrying, worker.carryValue)
				Session.fact(player, "lizard_delivered")
				worker.carrying, worker.carryValue = 0, 0
				setPhase(worker, "ToCollector", now, leg + 0.25)
			end
		end
		for uid, w in mine do
			if not keep[uid] then
				local portait = w.carrying > 0
				rappeler(profile, w)
				mine[uid] = nil :: any
				if portait then
					ProductionService.refreshCollector(player)
				end
			end
		end
	end)
end

-- Au travail ou au repos, au choix du joueur. Équipe complète : le moins utile laisse sa place.
function LizardService.setRest(player: Player, uid: string, rest: boolean)
	local profile = Session.profile(player)
	local l = profile and profile.lizards[uid]
	if not profile or not l or l.role == "explorer" then -- un explorateur n'est ni au travail ni au repos
		return
	end
	if rest then
		l.rest = true
	else
		l.rest = nil
		for _ = 1, GameConfig.Lizards.MaxActiveSlots + 1 do
			local actifs = LizardService.activeLizards(profile)
			if table.find(actifs, uid) or #actifs == 0 then
				break
			end
			profile.lizards[actifs[#actifs]].rest = true
		end
	end
	Session.sync(player)
end

-- ===== Phase 9 : lézards explorateurs (accompagnent le joueur, bonus de vitesse) =====
local EXPLO = GameConfig.Explorers :: any

-- Attribut lu par les clients (Controllers/ExplorerFx) : « uid|espèce;… », trié pour rester stable.
function LizardService.publishExplorers(player: Player)
	local profile = Session.profile(player)
	if not profile then
		return
	end
	local l = {}
	for uid, x in profile.lizards do
		if x.role == "explorer" then
			table.insert(l, uid .. "|" .. x.species)
		end
	end
	table.sort(l)
	local text = table.concat(l, ";")
	player:SetAttribute("Explorateurs", if text == "" then nil else text)
end

function LizardService.explorerSlots(profile: { [string]: any }): number
	return SpeedBonus.explorerSlots(profile.explorerSlots or 0, EXPLO)
end

local function afterChange(player: Player)
	LizardService.publishExplorers(player)
	Session.refreshWalkSpeed(player)
	Session.sync(player)
end

function LizardService.setRole(player: Player, uid: string, role: string): (boolean, string?)
	local profile = Session.profile(player)
	if not profile then
		return false, nil
	end
	local ok, msg = SpeedBonus.setRole(profile.lizards, uid, role, LizardService.explorerSlots(profile))
	if ok then
		afterChange(player)
	end
	return ok, msg
end

function LizardService.buyExplorerSlot(player: Player): (boolean, string?)
	local profile = Session.profile(player)
	if not profile then
		return false, nil
	end
	local bought = profile.explorerSlots or 0
	local price = SpeedBonus.explorerSlotPrice(bought, EXPLO)
	if not price then
		return false, "Tous les emplacements d'explorateur sont débloqués."
	end
	if not Session.spend(player, price) then
		return false, `Il te faut {Economy.texte(price)} pièces.`
	end
	profile.explorerSlots = bought + 1
	afterChange(player)
	return true, "Nouvel emplacement d'explorateur débloqué !"
end

function LizardService.upgradeExplorer(player: Player, uid: string): (boolean, string?)
	local profile = Session.profile(player)
	local l = profile and profile.lizards[uid]
	local sp = l and Catalog.Lizards[l.species]
	if not profile or not l or not sp then
		return false, nil
	end
	local level = l.level or 0
	local price = SpeedBonus.explorerUpgradePrice(Catalog.rarityRank(sp.rarity), level, EXPLO)
	if not price then
		return false, "Niveau maximum atteint."
	end
	if not Session.spend(player, price) then
		return false, `Il te faut {Economy.texte(price)} pièces.`
	end
	l.level = level + 1
	afterChange(player)
	return true, nil
end

function LizardService.start()
	Guard.on("RestLizard", { { kind = "string", maxLen = 40 }, { kind = "boolean" } }, LizardService.setRest)
	local function report(player: Player, ok: boolean, msg: string?)
		if msg then
			Session.notify(player, if ok then "Reward" else "Error", msg)
		end
	end
	Guard.on(
		"SetLizardRole",
		{ { kind = "string", maxLen = 40 }, { kind = "string", maxLen = 12 } } :: any,
		function(player, uid: string, role: string)
			report(player, LizardService.setRole(player, uid, role))
		end
	)
	Guard.on("BuyExplorerSlot", {}, function(player)
		report(player, LizardService.buyExplorerSlot(player))
	end)
	Guard.on("UpgradeExplorer", { { kind = "string", maxLen = 40 } } :: any, function(player, uid: string)
		report(player, LizardService.upgradeExplorer(player, uid))
	end)
	DataService.Loaded.Event:Connect(function(player: Player)
		LizardService.publishExplorers(player)
	end)
	-- avant la sauvegarde finale, quel que soit l'événement reçu en premier
	DataService.Releasing.Event:Connect(rappelerTous)
	Players.PlayerRemoving:Connect(function(p)
		rappelerTous(p, DataService.Profiles[p])
	end)
	task.spawn(function()
		local syncAt = 0
		while true do
			task.wait(0.2)
			xpcall(tick, function(err)
				warn("[Lizards]", err)
			end)
			if os.clock() > syncAt then
				syncAt = os.clock() + 1
				for _, p in Players:GetPlayers() do
					Session.sync(p)
				end
			end
		end
	end)
end

return LizardService
