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
local VortexFx = require(script.Parent.VortexFx)
local GraphicsProfile = require(script.Parent.GraphicsProfile)
local CreatureAnim = require(script.Parent.CreatureAnim)

local Visuals = {}
Visuals.Settings = { hideOthers = false, reducedEffects = false }

local FAR_DISTANCE = GraphicsProfile.get().creatureFar -- 260 (téléphone) … 420 (PC)
local MID_DISTANCE = 180
local ANIM_FAR = GraphicsProfile.get().animFar -- LOD : squelettes figés au-delà (CQ V4, mesure 4 bases)
local LIZARD_FAR = math.min(FAR_DISTANCE, 180) -- les lézards (petits) disparaissent plus tôt

type DragonVis = {
	model: Model,
	species: string,
	mutation: string,
	orb: BasePart?,
	lastUpdate: number,
	stage: string?,
	animated: boolean,
}
local dragonVis: { [Instance]: DragonVis } = {}
local lizardVis: { [Instance]: Model } = {}
type LizardState = { phase: string?, orb: BasePart?, height: number }
local lizardState: { [Instance]: LizardState } = {}

-- Orbe « verre + cœur lumineux » (CQ V4 : une sphère Neon pleine éblouissait sous le bloom)
local function glassOrb(color: Color3, size: number): Part
	local orb = Instance.new("Part")
	orb.Name = "Orbe"
	orb.Shape = Enum.PartType.Ball
	orb.Size = Vector3.one * size
	orb.Material = Enum.Material.Glass
	orb.Transparency = 0.3
	orb.Reflectance = 0.15
	orb.Color = color
	orb.Anchored = true
	orb.CanCollide = false
	orb.CanQuery = false
	orb.CanTouch = false
	orb.CastShadow = false
	local core = orb:Clone()
	core.Name = "Coeur"
	core.Size = Vector3.one * size * 0.42
	core.Material = Enum.Material.Neon
	core.Transparency = 0
	core.Reflectance = 0
	core.Color = color:Lerp(Color3.new(1, 1, 1), 0.08) -- couleur d'élément lisible, pas de blanc saturé
	core.Anchored = false
	core.Massless = true
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1 = orb, core
	w.Parent = core
	core.Parent = orb
	return orb
end

-- Étape d'animation d'un aller-retour (fraction f du trajet, voir tripPose).
-- Découpage d'un aller-retour (CQ V4) : décollage, vol vers le vortex, orbite, plané vers l'entonnoir,
-- atterrissage en arc, puis REPOS visible sur le perchoir (aucune téléportation : chaque étape part du point
-- où la précédente s'arrête, et le trajet suivant repart du perchoir).
local T_TAKEOFF, T_CLIMB, T_ORBIT, T_GLIDE, T_LAND = 0.08, 0.4, 0.5, 0.76, 0.88

local function tripStage(f: number, waiting: boolean): string
	if waiting or f <= 0.001 or f >= T_LAND then
		return "Repos"
	elseif f < T_TAKEOFF then
		return "Decollage"
	elseif f < T_ORBIT then
		return "Vol"
	elseif f < T_GLIDE then
		return "Plane"
	end
	return "Atterrissage"
end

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
	local swirl = vortex + Vector3.new(0, -6, 0)
	if f < T_TAKEOFF then
		local t = f / T_TAKEOFF
		return perch:Lerp(up, t * t), vortex, false
	elseif f < T_CLIMB then
		local t = (f - T_TAKEOFF) / (T_CLIMB - T_TAKEOFF)
		return bezier(up, (up + vortex) / 2 + Vector3.new(0, 20, 0), swirl, t), vortex, false
	elseif f < T_ORBIT then
		local a = (f - T_CLIMB) / (T_ORBIT - T_CLIMB) * math.pi * 2
		return swirl + Vector3.new(math.cos(a) * 8, 0, math.sin(a) * 8) - Vector3.new(8, 0, 0),
			swirl + Vector3.new(math.cos(a + 0.4) * 8, 0, math.sin(a + 0.4) * 8) - Vector3.new(8, 0, 0),
			true
	elseif f < T_GLIDE then
		local t = (f - T_ORBIT) / (T_GLIDE - T_ORBIT)
		return bezier(swirl, (swirl + funnel) / 2 + Vector3.new(10, 0, 0), funnel, t), funnel, true
	elseif f < T_LAND then
		-- atterrissage en arc (remontée puis descente douce sur le perchoir)
		local t = (f - T_GLIDE) / (T_LAND - T_GLIDE)
		local e = 1 - (1 - t) * (1 - t)
		return bezier(funnel, (funnel + perch) / 2 + Vector3.new(0, 8, 0), perch, e), perch + (perch - funnel), false
	end
	return perch, perch + (perch - funnel), false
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
					stage = nil,
					animated = CreatureAnim.has(model),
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
			if v.animated then
				local far = dist > ANIM_FAR
				CreatureAnim.setPaused(v.model, far)
				if far then
					v.stage = nil -- l'animation d'étape reprendra en se rapprochant
				end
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
			-- animation Blender adaptée à l'étape du trajet (gestes de transition en surimpression)
			local stage = tripStage(f, slot:GetAttribute("Waiting") == true)
			if v.animated and stage ~= v.stage then
				if stage == "Decollage" then
					CreatureAnim.oneShot(v.model, "Decollage")
					CreatureAnim.loop(v.model, "Vol")
				elseif stage == "Atterrissage" then
					CreatureAnim.oneShot(v.model, "Atterrissage")
					CreatureAnim.loop(v.model, "Repos", nil, 0.6)
				else
					CreatureAnim.loop(v.model, stage)
				end
				v.stage = stage
			end
			local dir = look - pos
			local cf = if dir.Magnitude > 0.1
				then CFrame.lookAt(pos, pos + Vector3.new(dir.X, dir.Y * 0.3, dir.Z))
				else CFrame.new(pos)
			-- léger roulis vertical en vol (les ailes battent via l'animation ; plus marqué sans animation)
			if f > 0.02 and f < 0.98 and (not v.animated or stage == "Vol") then
				cf += Vector3.new(0, math.sin(now * 8) * (if v.animated then 0.15 else 0.4), 0)
			end
			v.model:PivotTo(cf)
			if carrying and not v.orb then
				local orb = glassOrb(
					ModelFactory.ElementColors[(Catalog.Dragons[species] :: any).element] or Color3.new(1, 1, 1),
					1.4
				)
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

-- longueur de foulée relative (les animations sont faites pour un lézard non agrandi)
local STRIDE = ModelFactory.LizardScale
local ORB_BACK = 0.6 -- hauteur du dos / hauteur de la boîte englobante (crêtes comprises)

local function updateLizards(now: number, camPos: Vector3)
	for obj, model in lizardVis do
		if not obj.Parent then
			model:Destroy()
			lizardVis[obj] = nil
			lizardState[obj] = nil
		end
	end
	for _, base in (Workspace:WaitForChild("Monde")):GetChildren() do
		local baseIndex = tonumber(string.match(base.Name, "^Base(%d+)$"))
		local workers = base:FindFirstChild("Travailleurs")
		if not baseIndex or not workers then
			continue
		end
		-- points d'arrêt devant le réceptacle (rebord de pierre) et au pied de l'estrade de vente (CQ V4)
		local collector = Layout.toWorld(baseIndex, Layout.Local.Collector + Vector3.new(0, 0, -6.5))
		local sell = Layout.toWorld(baseIndex, Layout.Local.SellZone + Vector3.new(0, 0, 6.5))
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
			local ldist = (collector - camPos).Magnitude
			if ldist > LIZARD_FAR then
				m.Parent = nil
				continue
			elseif not m.Parent then
				m.Parent = folder()
			end
			CreatureAnim.setPaused(m, ldist > ANIM_FAR)
			local phase = obj:GetAttribute("Phase")
			local start = obj:GetAttribute("PhaseStart") :: number? or now
			local dur = math.max(0.1, obj:GetAttribute("PhaseDuration") :: number? or 1)
			local t = math.clamp((now - start) / dur, 0, 1)
			local lane = Vector3.new((i - 1) % 3 - 1, 0, 0) * 2.4
			local a, b = sell, collector
			if phase == "ToSell" then
				a, b = collector, sell
			elseif phase == "Waiting" then
				a, b = collector, collector
			end
			local st = lizardState[obj]
			if not st then
				st = { phase = nil, orb = nil, height = m:GetExtentsSize().Y }
				lizardState[obj] = st
			end
			local s = st :: LizardState
			local animated = CreatureAnim.has(m)
			local dir = (b - a)
			-- animation selon la phase : récolte au départ, transport de l'orbe, vente à l'arrivée, retour
			local speed = dir.Magnitude / dur
			if phase ~= s.phase then
				if phase == "ToSell" then
					CreatureAnim.oneShot(m, "Recolte")
				elseif s.phase == "ToSell" then
					CreatureAnim.oneShot(m, "Vente")
				end
				s.phase = phase
			end
			if phase == "Waiting" or speed < 0.2 then
				CreatureAnim.loop(m, "Repos")
			elseif phase == "ToSell" then
				CreatureAnim.loop(m, "Transport", math.clamp(speed / (5 * STRIDE), 0.6, 2))
			elseif speed > 9 then
				CreatureAnim.loop(m, "Course", math.clamp(speed / (12 * STRIDE), 0.7, 2))
			else
				CreatureAnim.loop(m, "Marche", math.clamp(speed / (5 * STRIDE), 0.6, 2))
			end
			-- orbe porté sur le dos pendant le trajet vers la vente
			if phase == "ToSell" and not s.orb then
				local orb = glassOrb(Color3.fromRGB(255, 205, 90), 1.1)
				orb.Parent = m
				s.orb = orb
			elseif phase ~= "ToSell" and s.orb then
				(s.orb :: BasePart):Destroy()
				s.orb = nil
			end
			local hop = if animated then 0 else math.abs(math.sin(now * 10)) * 0.15
			-- a/b sont au niveau des plateaux (y local 1) ; le chemin est à y 0,6 : pattes posées au sol
			local pos = a:Lerp(b, t) + lane + Vector3.new(0, -0.4 + hop, 0)
			local cf = if dir.Magnitude > 0.1 then CFrame.lookAt(pos, pos + dir) else CFrame.new(pos)
			m:PivotTo(cf)
			if s.orb then
				-- CQ V4 : posée sur le dos (la boîte englobante inclut crêtes et épines : 0.92 faisait flotter l'orbe)
				(s.orb :: BasePart).CFrame = cf * CFrame.new(0, s.height * ORB_BACK + 0.3, 0.35)
			end
		end
	end
end

local function updateBases(dt: number, now: number, camPos: Vector3)
	-- Tornade magique : évolue à chaque Rebirth (VortexFx + Shared/Config/VortexStages)
	VortexFx.update(dt, now, camPos, Visuals.Settings.reducedEffects)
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
			updateBases(acc, now, cam.CFrame.Position)
			acc = 0
		end
	end)
end

return Visuals
