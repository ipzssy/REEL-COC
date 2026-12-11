--!strict
-- Lézards travailleurs : collecte -> vente -> collecte, en boucle. Simulation serveur par minuteries,
-- animation côté client via les attributs des objets "Travailleur" (Phase, PhaseStart, PhaseDuration).

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Layout = require(Shared.Config.Layout)
local Catalog = require(Shared.Catalog)
local Tutorial = require(Shared.Logic.Tutorial)
local Session = require(script.Parent.Session)
local BaseService = require(script.Parent.BaseService)
local Guard = require(script.Parent.Guard)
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

local PATH_LENGTH = (Layout.Local.Collector - Layout.Local.SellZone).Magnitude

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
		if s and not l.rest then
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
				local t = profile.tutorial
				local etape = if t then Tutorial.current(t) else nil
				if etape and etape.id == "ramasser_orbes" then
					setPhase(worker, "Waiting", now, 1) -- il laisse les orbes au joueur qui apprend à récolter
				elseif profile.collector > 0 then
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
				w.obj:Destroy()
				mine[uid] = nil :: any
			end
		end
	end)
end

-- Au travail ou au repos, au choix du joueur. Équipe complète : le moins utile laisse sa place.
function LizardService.setRest(player: Player, uid: string, rest: boolean)
	local profile = Session.profile(player)
	local l = profile and profile.lizards[uid]
	if not profile or not l then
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

function LizardService.start()
	Guard.on("RestLizard", { { kind = "string", maxLen = 40 }, { kind = "boolean" } }, LizardService.setRest)
	Players.PlayerRemoving:Connect(function(p)
		local mine = workers[p]
		if mine then
			for _, w in mine do
				w.obj:Destroy()
			end
		end
		workers[p] = nil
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
