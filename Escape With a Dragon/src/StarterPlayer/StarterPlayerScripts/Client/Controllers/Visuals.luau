--!strict
-- Animation locale des créatures à partir des minuteries serveur (aucune position répliquée) :
-- dragons producteurs (perchoir -> vortex -> entonnoir -> perchoir), lézards, vortex, œufs rares.
-- Niveaux de détail : au-delà de FAR_DISTANCE les modèles sont masqués ; au-delà de MID_DISTANCE, mise à jour à 10 Hz.

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")

local Shared = game.ReplicatedStorage.Shared
local Layout = require(Shared.Config.Layout)
local Catalog = require(Shared.Catalog)
local ModelFactory = require(Shared.Util.ModelFactory)

local Visuals = {}
Visuals.Settings = { hideOthers = false, reducedEffects = false }

local FAR_DISTANCE = 420
local MID_DISTANCE = 180

type DragonVis = { model: Model, species: string, mutation: string, orb: BasePart?, lastUpdate: number }
local dragonVis: { [Instance]: DragonVis } = {}
local lizardVis: { [Instance]: Model } = {}

-- Identité de couleur par base (maquette 06) : 1 violet, 2 cyan, 3 or, 4 vert.
-- Les Rebirth font évoluer le vortex (taille, vitesse, éclat) sans effacer cette identité.
local VORTEX_COLORS = {
	Color3.fromRGB(150, 90, 255),
	Color3.fromRGB(60, 200, 255),
	Color3.fromRGB(255, 200, 60),
	Color3.fromRGB(90, 255, 140),
}

local function folder(): Folder
	local f = Workspace:FindFirstChild("VisuelsLocaux") :: Folder?
	if not f then
		local nf = Instance.new("Folder")
		nf.Name = "VisuelsLocaux"
		nf.Parent = Workspace
		return nf
	end
	return f
end

local function bezier(a: Vector3, b: Vector3, c: Vector3, t: number): Vector3
	return a:Lerp(b, t):Lerp(b:Lerp(c, t), t)
end

-- Position du dragon pour une fraction f du trajet.
local function tripPose(baseIndex: number, perch: Vector3, f: number): (Vector3, Vector3, boolean)
	local vortex = Layout.toWorld(baseIndex, Layout.Local.Vortex)
	local funnel = Layout.toWorld(baseIndex, Layout.Local.Funnel + Vector3.new(0, 6, 0))
	local up = perch + Vector3.new(0, 14, 0)
	if f < 0.1 then
		return perch:Lerp(up, f / 0.1), vortex, false
	elseif f < 0.45 then
		local t = (f - 0.1) / 0.35
		return bezier(up, (up + vortex) / 2 + Vector3.new(0, 20, 0), vortex + Vector3.new(0, -6, 0), t), vortex, false
	elseif f < 0.55 then
		local a = (f - 0.45) / 0.1 * math.pi * 2
		local c = vortex + Vector3.new(0, -6, 0)
		return c + Vector3.new(math.cos(a) * 8, 0, math.sin(a) * 8),
			c + Vector3.new(math.cos(a + 0.4) * 8, 0, math.sin(a + 0.4) * 8),
			true
	elseif f < 0.85 then
		local t = (f - 0.55) / 0.3
		return bezier(vortex + Vector3.new(0, -6, 0), (vortex + funnel) / 2 + Vector3.new(10, 0, 0), funnel, t),
			funnel,
			true
	else
		local t = (f - 0.85) / 0.15
		return funnel:Lerp(perch, t), perch + (perch - funnel), false
	end
end

local function updateDragons(now: number, camPos: Vector3, frameClock: number)
	for slot, vis in dragonVis do
		local species = slot:GetAttribute("DragonSpecies")
		if not slot.Parent or species ~= vis.species or slot:GetAttribute("Mutation") ~= vis.mutation then
			vis.model:Destroy()
			dragonVis[slot] = nil
		end
	end
	for _, base in (Workspace:WaitForChild("Monde")):GetChildren() do
		local baseIndex = tonumber(string.match(base.Name, "^Base(%d+)$"))
		if not baseIndex then
			continue
		end
		local mine = base:GetAttribute("OwnerUserId") == game.Players.LocalPlayer.UserId
		for _, slot in base:GetChildren() do
			local species = slot:GetAttribute("DragonSpecies") :: string?
			if not species or not slot:IsA("BasePart") then
				continue
			end
			local vis = dragonVis[slot]
			if not vis then
				local data = Catalog.Dragons[species]
				if not data then
					continue
				end
				local model = ModelFactory.dragon(data :: any, slot:GetAttribute("Mutation") :: string?)
				model.Parent = folder()
				vis = {
					model = model,
					species = species,
					mutation = slot:GetAttribute("Mutation") :: string,
					orb = nil,
					lastUpdate = 0,
				}
				dragonVis[slot] = vis
			end
			local v = vis :: DragonVis
			local perch = (slot :: BasePart).Position + Vector3.new(0, (slot :: BasePart).Size.X / 2 + 1, 0)
			local dist = (perch - camPos).Magnitude
			local hidden = dist > FAR_DISTANCE or (Visuals.Settings.hideOthers and not mine)
			if hidden then
				if v.model.Parent then
					v.model.Parent = nil
				end
				continue
			elseif not v.model.Parent then
				v.model.Parent = folder()
			end
			if dist > MID_DISTANCE and frameClock - v.lastUpdate < 0.1 then
				continue
			end
			v.lastUpdate = frameClock
			local start = slot:GetAttribute("TripStart") :: number? or now
			local dur = slot:GetAttribute("TripDuration") :: number? or 8
			local f = math.clamp((now - start) / dur, 0, 0.999)
			if slot:GetAttribute("Waiting") then
				f = 0
			end
			local pos, look, carrying = tripPose(baseIndex, perch, f)
			local dir = look - pos
			local cf = if dir.Magnitude > 0.1
				then CFrame.lookAt(pos, pos + Vector3.new(dir.X, dir.Y * 0.3, dir.Z))
				else CFrame.new(pos)
			-- battement d'ailes simulé par oscillation verticale en vol
			if f > 0.02 and f < 0.98 then
				cf += Vector3.new(0, math.sin(now * 8) * 0.4, 0)
			end
			v.model:PivotTo(cf)
			if carrying and not v.orb then
				local orb = Instance.new("Part")
				orb.Shape = Enum.PartType.Ball
				orb.Size = Vector3.one * 1.4
				orb.Material = Enum.Material.Neon
				orb.Color = ModelFactory.ElementColors[(Catalog.Dragons[species] :: any).element] or Color3.new(1, 1, 1)
				orb.Anchored = true
				orb.CanCollide = false
				orb.CanQuery = false
				orb.Parent = v.model
				v.orb = orb
			elseif not carrying and v.orb then
				(v.orb :: BasePart):Destroy()
				v.orb = nil
			end
			if v.orb then
				(v.orb :: BasePart).CFrame = cf * CFrame.new(0, -1.2, -2.2)
			end
		end
	end
end

local function updateLizards(now: number, camPos: Vector3)
	for obj, model in lizardVis do
		if not obj.Parent then
			model:Destroy()
			lizardVis[obj] = nil
		end
	end
	for _, base in (Workspace:WaitForChild("Monde")):GetChildren() do
		local baseIndex = tonumber(string.match(base.Name, "^Base(%d+)$"))
		local workers = base:FindFirstChild("Travailleurs")
		if not baseIndex or not workers then
			continue
		end
		local collector = Layout.toWorld(baseIndex, Layout.Local.Collector)
		local sell = Layout.toWorld(baseIndex, Layout.Local.SellZone)
		for i, obj in workers:GetChildren() do
			local model = lizardVis[obj]
			if not model then
				local sp = Catalog.Lizards[obj:GetAttribute("Species") :: string]
				if not sp then
					continue
				end
				local m = ModelFactory.lizard(sp :: any, Catalog.rarityColor(sp.rarity))
				m.Parent = folder()
				lizardVis[obj] = m
				model = m
			end
			local m = model :: Model
			if (collector - camPos).Magnitude > FAR_DISTANCE then
				m.Parent = nil
				continue
			elseif not m.Parent then
				m.Parent = folder()
			end
			local phase = obj:GetAttribute("Phase")
			local start = obj:GetAttribute("PhaseStart") :: number? or now
			local dur = math.max(0.1, obj:GetAttribute("PhaseDuration") :: number? or 1)
			local t = math.clamp((now - start) / dur, 0, 1)
			local lane = Vector3.new((i - 1) % 3 - 1, 0, 0) * 1.8
			local a, b = sell, collector
			if phase == "ToSell" then
				a, b = collector, sell
			elseif phase == "Waiting" then
				a, b = collector, collector
			end
			local pos = a:Lerp(b, t) + lane + Vector3.new(0, 0.4 + math.abs(math.sin(now * 10)) * 0.15, 0)
			local dir = (b - a)
			m:PivotTo(if dir.Magnitude > 0.1 then CFrame.lookAt(pos, pos + dir) else CFrame.new(pos))
		end
	end
end

local function updateBases(now: number)
	for _, base in (Workspace:WaitForChild("Monde")):GetChildren() do
		local vortex = base:FindFirstChild("Vortex") :: BasePart?
		if vortex then
			local reb = (base:GetAttribute("Rebirths") :: number?) or 0
			local idx = tonumber(string.match(base.Name, "^Base(%d)$")) or 1
			local color = VORTEX_COLORS[idx] or VORTEX_COLORS[1]
			vortex.Color = color:Lerp(Color3.new(1, 1, 1), math.min(reb, 10) * 0.035)
			vortex.CFrame = CFrame.new(vortex.Position)
				* CFrame.Angles(0, now * (1 + reb * 0.3), 0)
				* CFrame.Angles(0, 0, math.pi / 2)
			vortex.Size = Vector3.new(2, 34 + math.min(reb, 10) * 2, 34 + math.min(reb, 10) * 2)
		end
	end
	-- vibration des œufs rares (sauvages ou portés)
	if not Visuals.Settings.reducedEffects then
		for _, d in CollectionService:GetTagged("OeufRare") do
			if d:IsA("BasePart") and d.Anchored then
				local k = (d:GetAttribute("Shake") :: number) * 0.01
				d.CFrame = d.CFrame * CFrame.Angles(math.sin(now * 30) * k, 0, math.cos(now * 27) * k)
			end
		end
	end
end

function Visuals.start()
	local acc = 0
	RunService.RenderStepped:Connect(function(dt)
		local cam = Workspace.CurrentCamera
		if not cam or not Workspace:FindFirstChild("Monde") then
			return
		end
		local now = Workspace:GetServerTimeNow()
		local clock = os.clock()
		updateDragons(now, cam.CFrame.Position, clock)
		updateLizards(now, cam.CFrame.Position)
		acc += dt
		if acc > 0.05 then
			acc = 0
			updateBases(now)
		end
	end)
end

return Visuals
