--!strict
-- Production d'orbes : chaque dragon placé fait des allers-retours vortex -> entonnoir, UNE orbe par voyage.
-- Le serveur gère uniquement les minuteries et l'économie ; le vol est animé côté client à partir des
-- attributs TripStart/TripDuration du perchoir (aucune réplication de CFrame par image pour 84 dragons).

local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Layout = require(Shared.Config.Layout)
local Catalog = require(Shared.Catalog)
local Economy = require(Shared.Logic.Economy)
local DayNight = require(Shared.Logic.DayNight)
local MutationStats = require(Shared.Logic.MutationStats)
local Session = require(script.Parent.Session)
local BaseService = require(script.Parent.BaseService)
local WorldBuilder = require(script.Parent.Parent.World.WorldBuilder)

local ProductionService = {}

export type Trip = { start: number, duration: number }
local trips: { [Player]: { [string]: Trip } } = {}

ProductionService.ORB_COLORS = {
	Feu = Color3.fromRGB(255, 110, 40),
	Glace = Color3.fromRGB(140, 220, 255),
	Electricite = Color3.fromRGB(255, 240, 70),
	Nature = Color3.fromRGB(110, 230, 90),
	Eau = Color3.fromRGB(60, 150, 255),
	Terre = Color3.fromRGB(190, 140, 80),
	Vent = Color3.fromRGB(200, 255, 230),
	Lumiere = Color3.fromRGB(255, 250, 200),
	Tenebres = Color3.fromRGB(110, 40, 160),
	Cristal = Color3.fromRGB(230, 140, 255),
	Cosmos = Color3.fromRGB(90, 70, 255),
	Neant = Color3.fromRGB(30, 20, 40),
	Poison = Color3.fromRGB(150, 255, 60),
	Metal = Color3.fromRGB(190, 200, 210),
}

function ProductionService.isNight(): boolean
	local dn = GameConfig.DayNight
	return DayNight.forced(
		DayNight.state(os.time(), dn.CycleSeconds, dn.DaySeconds),
		game.ReplicatedStorage:GetAttribute("AdminCycle")
	).isNight
end

-- Valeur brute d'une orbe (hors multiplicateurs de vente/Rebirth/amis appliqués à la vente).
function ProductionService.orbValue(dragon: { [string]: any }): number
	local species = Catalog.Dragons[dragon.species]
	local size = Catalog.Sizes[dragon.size]
	local mutation = Catalog.Mutations[dragon.mutation]
	return Economy.orbValue({
		species = dragon.species,
		level = dragon.level,
		sizeMult = size and size.powerMult or 1,
		mutation = dragon.mutation,
		power = MutationStats.power(dragon.power or 0, mutation),
	}, {
		rarityMult = Catalog.Rarities[species.rarity].productionMult,
		mutationMult = mutation and mutation.mult or 1,
		baseProduction = species.baseStats.baseProduction,
		sellUpgradeLevel = 0,
		sellPerLevel = 0,
		rebirths = 0,
		rebirthPerLevel = 0,
		friendBonus = 0,
		boostMult = 1,
		indexBonus = 0,
	})
end

-- Vitesse de vol avec l'amélioration individuelle « Vitesse de vol » (phase 6).
function ProductionService.flightSpeed(dragon: { [string]: any }): number
	local species = Catalog.Dragons[dragon.species]
	return Economy.dragonSpeed(
		MutationStats.speed(species.baseStats.speed, Catalog.Mutations[dragon.mutation]),
		dragon.speedLevel or 0,
		GameConfig.DragonUpgrades.Speed.PerLevel
	)
end

function ProductionService.tripDuration(dragon: { [string]: any }): number
	local species = Catalog.Dragons[dragon.species]
	local p = GameConfig.Production
	return Economy.tripSeconds(
		species.baseStats.tripSeconds,
		ProductionService.flightSpeed(dragon),
		p.ReferenceSpeed,
		ProductionService.isNight(),
		GameConfig.DayNight.NightProductionMult
	)
end

-- Taux théorique (orbes/s, valeur moyenne) utilisé par la progression hors connexion.
function ProductionService.rates(profile: { [string]: any }): (number, number)
	local perSecond, valueSum = 0, 0
	for _, d in profile.dragons do
		if d.slot and d.slot <= profile.productionSlots then
			local species = Catalog.Dragons[d.species]
			local dur = Economy.tripSeconds(
				species.baseStats.tripSeconds,
				ProductionService.flightSpeed(d),
				GameConfig.Production.ReferenceSpeed,
				false,
				1
			)
			perSecond += 1 / dur
			valueSum += ProductionService.orbValue(d) / dur
		end
	end
	return perSecond, if perSecond > 0 then valueSum / perSecond else 0
end

local function orbFolder(base: WorldBuilder.BaseRefs): Folder
	local f = base.model:FindFirstChild("Orbes") :: Folder?
	if not f then
		local nf = Instance.new("Folder")
		nf.Name = "Orbes"
		nf.Parent = base.model
		return nf
	end
	return f
end

local function makeOrb(color: Color3, size: number): Part
	local orb = Instance.new("Part")
	orb.Name = "Orbe"
	orb.Shape = Enum.PartType.Ball
	orb.Size = Vector3.one * size
	-- CQ V4 : coque de verre teintée + petit cœur lumineux (une sphère Neon pleine éblouissait sous le bloom)
	orb.Material = Enum.Material.Glass
	orb.Transparency = 0.3
	orb.Reflectance = 0.15
	orb.Color = color
	orb.Anchored = true
	orb.CanCollide = false
	orb.CanQuery = false
	orb.CanTouch = false
	orb.CastShadow = false
	local core = Instance.new("Part")
	core.Name = "Coeur"
	core.Shape = Enum.PartType.Ball
	core.Size = Vector3.one * size * 0.42
	core.Material = Enum.Material.Neon
	core.Color = color:Lerp(Color3.new(1, 1, 1), 0.08) -- couleur d'élément lisible, pas de blanc saturé
	core.Anchored = false
	core.Massless = true
	core.CanCollide = false
	core.CanQuery = false
	core.CanTouch = false
	core.CastShadow = false
	core.CFrame = orb.CFrame
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1 = orb, core
	w.Parent = core
	core.Parent = orb
	return orb
end
ProductionService.makeOrb = makeOrb

-- Empilement visuel des orbes en attente dans le collecteur (max 24 instances par base).
function ProductionService.refreshCollector(player: Player)
	local base, profile = BaseService.baseOf(player), Session.profile(player)
	if not base or not profile then
		return
	end
	local folder = orbFolder(base)
	local want = math.min(profile.collector, 24)
	local have = folder:GetChildren()
	for i = #have, want + 1, -1 do
		have[i]:Destroy()
	end
	for i = #have + 1, want do
		local col = ((i - 1) % 6) - 2.5
		local row = ((i - 1) // 6) % 2
		local layer = (i - 1) // 12
		local orb = makeOrb(ProductionService.ORB_COLORS.Lumiere:Lerp(Color3.fromRGB(255, 200, 60), 0.6), 1.25)
		orb.CFrame = base.collector.CFrame * CFrame.new(col * 1.7, 1.15 + layer * 1.25, (row - 0.5) * 2.4)
		orb.Parent = folder
	end
	base.collector:SetAttribute("Count", profile.collector)
end

local function depositOrb(
	player: Player,
	base: WorldBuilder.BaseRefs,
	profile: { [string]: any },
	dragon: { [string]: any }
)
	local value = ProductionService.orbValue(dragon)
	profile.collector += 1
	profile.collectorValue += value
	Session.fact(player, "orb_produced")
	-- Orbe visible qui descend de l'entonnoir vers la collecte
	local species = Catalog.Dragons[dragon.species]
	local orb = makeOrb(ProductionService.ORB_COLORS[species.orbType] or Color3.new(1, 1, 1), 2)
	local from = Layout.toWorld(base.index, Layout.Local.Funnel)
	local mid = Layout.toWorld(base.index, Layout.Local.FunnelOutlet)
	orb.CFrame = CFrame.new(from)
	orb.Parent = Workspace
	local t1 = TweenService:Create(
		orb,
		TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ CFrame = CFrame.new(mid) }
	)
	t1:Play()
	t1.Completed:Once(function()
		local t2 = TweenService:Create(
			orb,
			TweenInfo.new(0.7, Enum.EasingStyle.Sine),
			{ CFrame = base.collector.CFrame * CFrame.new(0, 1.5, 0) }
		)
		t2:Play()
		t2.Completed:Once(function()
			orb:Destroy()
			ProductionService.refreshCollector(player)
		end)
	end)
end

local function tick()
	local now = Workspace:GetServerTimeNow()
	Session.forEach(function(player, profile, _v)
		local base = BaseService.baseOf(player)
		if not base then
			return
		end
		local mine = trips[player]
		if not mine then
			mine = {}
			trips[player] = mine
		end
		local active = {}
		for uid, d in profile.dragons do
			if d.slot and d.slot <= profile.productionSlots then
				active[uid] = true
				local slot = base.slots[d.slot]
				local trip = mine[uid]
				if not trip then
					trip = { start = now, duration = ProductionService.tripDuration(d) }
					mine[uid] = trip
				elseif now >= trip.start + trip.duration then
					if profile.collector >= GameConfig.Production.MaxOrbsWaitingInCollector then
						slot:SetAttribute("Waiting", true)
						continue -- le dragon attend que la collecte se vide
					end
					slot:SetAttribute("Waiting", false)
					depositOrb(player, base, profile, d)
					trip.start = now
					trip.duration = ProductionService.tripDuration(d)
				end
				slot:SetAttribute("Mutation", d.mutation) -- immédiat après une fiole ou une fusion (phase 7)
				if slot:GetAttribute("TripStart") ~= trip.start then
					slot:SetAttribute("DragonSpecies", d.species)
					slot:SetAttribute("TripStart", trip.start)
					slot:SetAttribute("TripDuration", trip.duration)
				end
			end
		end
		for uid in mine do
			if not active[uid] then
				mine[uid] = nil
			end
		end
		for i, slot in base.slots do
			local occupied = false
			for _, d in profile.dragons do
				if d.slot == i then
					occupied = true
					break
				end
			end
			if not occupied and slot:GetAttribute("DragonSpecies") then
				slot:SetAttribute("DragonSpecies", nil)
			end
		end
	end)
end

function ProductionService.start()
	Players.PlayerRemoving:Connect(function(p)
		trips[p] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(0.25)
			xpcall(tick, function(err)
				warn("[Production]", err)
			end)
		end
	end)
end

return ProductionService
