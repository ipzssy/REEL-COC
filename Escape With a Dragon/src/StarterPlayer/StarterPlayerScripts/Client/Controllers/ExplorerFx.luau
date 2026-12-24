--!strict
-- Phase 9 (CQ V4) : lézards explorateurs, visuel local. Le serveur publie seulement l'attribut « Explorateurs »
-- (uid|espèce;…) sur chaque joueur ; le bonus de vitesse est calculé par le serveur (Session.explorerBonus).
-- Ils courent sur les côtés du joueur, un peu en retrait (jamais entre la caméra et le joueur), suivent le sol, se
-- fondent quand la caméra les frôle, ne bloquent ni la caméra, ni les clics, ni la poursuite (aucune collision).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Catalog = require(Shared.Catalog)
local DragonRoles = require(Shared.Logic.DragonRoles)
local ModelFactory = require(Shared.Util.ModelFactory)
local CreatureAnim = require(script.Parent.CreatureAnim)
local GraphicsProfile = require(script.Parent.GraphicsProfile)
local Visuals = require(script.Parent.Visuals)

local ExplorerFx = {}
local lp = Players.LocalPlayer

type Runner = {
	model: Model,
	pos: Vector3?,
	yaw: number,
	speed: number,
	ground: number?,
	probe: number,
	seed: number,
	stage: string?,
	fade: number,
}
local runners: { [Player]: { [string]: Runner } } = {}

-- places : à gauche, à droite, puis plus à gauche ; en retrait pour laisser la vue dégagée devant le joueur
local SPOTS = { Vector3.new(-4.5, 0, 2.5), Vector3.new(4.5, 0, 2.5), Vector3.new(-8, 0, 5) }
local MOUNTED_SPREAD = 2.2 -- autour d'une monture, plus écartés
local sol = RaycastParams.new()
sol.FilterType = Enum.RaycastFilterType.Exclude
sol.RespectCanCollide = true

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

local function make(speciesId: string, seed: number): Runner?
	local sp = Catalog.Lizards[speciesId]
	if not sp then
		return nil
	end
	local m = ModelFactory.lizard(sp :: any, Catalog.rarityColor(sp.rarity))
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
			d.CastShadow = false
		end
	end
	m.Name = "Explorateur"
	m.Parent = folder()
	return { model = m, pos = nil, yaw = 0, speed = 0, ground = nil, probe = 0, seed = seed, stage = nil, fade = 0 }
end

local function setFade(r: Runner, v: number)
	if math.abs(v - r.fade) < 0.02 then
		return
	end
	r.fade = v
	for _, d in r.model:GetDescendants() do
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = v
		end
	end
end

local function update(p: Player, dt: number, now: number, cam: Camera)
	local text = (p:GetAttribute("Explorateurs") :: string?) or ""
	local char = p.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local mine = runners[p]
	if not mine then
		mine = {}
		runners[p] = mine
	end
	local seen: { [string]: boolean } = {}
	local listed: { [string]: boolean } = {}
	for _, item in string.split(text, ";") do
		listed[item] = true
	end
	local camPos = cam.CFrame.Position
	local far = math.min(GraphicsProfile.get().creatureFar, 220)
	local visible = root ~= nil
		and hum ~= nil
		and text ~= ""
		and (root.Position - camPos).Magnitude < far
		and not (p ~= lp and Visuals.Settings.hideOthers)
		and not Visuals.sansLezards -- pendant une fusion, ils traversaient l'image tout près de la caméra
		and p:GetAttribute("Entrainement") == nil
	if visible and root and hum and char then
		local mounted = p:GetAttribute("Monture") ~= nil
		local feetY = root.Position.Y
			- DragonRoles.rootHeight(hum.HipHeight, root.Size.Y, hum.RigType == Enum.HumanoidRigType.R6)
		local _, yaw = root.CFrame:ToOrientation()
		local face = CFrame.new(root.Position.X, 0, root.Position.Z) * CFrame.Angles(0, yaw, 0)
		local vel = root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
		local chase = math.max(GameConfig.Explorers.FollowSpeedMin, vel.Magnitude * 1.35)
		for i, item in string.split(text, ";") do
			local f = string.split(item, "|")
			local key = f[1] .. "|" .. (f[2] or "")
			if i > #SPOTS then
				break
			end
			seen[key] = true
			local r = mine[key]
			if not r then
				local nr = make(f[2] or "", i * 1.9)
				if not nr then
					continue
				end
				mine[key] = nr
				r = nr
			end
			local run = r :: Runner
			local spot = face * (SPOTS[i] * (if mounted then MOUNTED_SPREAD else 1))
			local from = run.pos or (spot + Vector3.new(0, feetY, 0))
			if (Vector3.new(from.X, 0, from.Z) - Vector3.new(root.Position.X, 0, root.Position.Z)).Magnitude > 60 then
				from = spot + Vector3.new(0, feetY, 0) -- téléportation : il rejoint le joueur
			end
			-- rattrapage à vitesse bornée (court, ne glisse pas)
			local flat = Vector3.new(from.X, 0, from.Z)
			local to = spot - flat
			local step = math.min(to.Magnitude, chase * dt + to.Magnitude * (1 - math.exp(-dt * 2)))
			local moved = if to.Magnitude > 0.01 then to.Unit * step else Vector3.zero
			flat += moved
			run.speed += (moved.Magnitude / math.max(dt, 1 / 240) - run.speed) * math.min(1, dt * 8)
			-- sol sous ses pattes (sondé 4 fois par seconde), sinon hauteur des pieds du joueur
			if now > run.probe then
				run.probe = now + 0.25
				sol.FilterDescendantsInstances = { folder(), char :: any }
				local hit = Workspace:Raycast(flat + Vector3.new(0, feetY + 6, 0), Vector3.new(0, -14, 0), sol)
				run.ground = if hit then hit.Position.Y else nil
			end
			local gy = run.ground or feetY
			local y = from.Y + (gy - from.Y) * (1 - math.exp(-dt * 12))
			local here = Vector3.new(flat.X, y, flat.Z)
			run.pos = here
			if run.speed > 0.8 and moved.Magnitude > 0.003 then
				local wantYaw = math.atan2(-moved.X, -moved.Z)
				local d = (wantYaw - run.yaw + math.pi) % (2 * math.pi) - math.pi
				run.yaw += math.clamp(d, -math.rad(420) * dt, math.rad(420) * dt)
			else
				local d = (yaw - run.yaw + math.pi) % (2 * math.pi) - math.pi
				run.yaw += d * math.min(1, dt * 3)
			end
			run.model:PivotTo(CFrame.new(here + Vector3.new(0, 0.6, 0)) * CFrame.Angles(0, run.yaw, 0))
			local stage = if run.speed < 0.8 then "Repos" elseif run.speed > 9 then "Course" else "Marche"
			if stage == "Repos" then
				CreatureAnim.loop(run.model, "Repos", 0.9 + (run.seed % 0.3))
			else
				CreatureAnim.loop(
					run.model,
					stage,
					math.clamp(run.speed / (if stage == "Course" then 12 else 5), 0.6, 2.2)
				)
			end
			-- jamais un mur devant la caméra : il s'efface quand elle le frôle
			local dCam = (here - camPos).Magnitude
			setFade(run, if dCam < 5 then 0.85 elseif dCam < 8 then 0.45 else 0)
			if not run.model.Parent then
				run.model.Parent = folder()
			end
		end
	end
	for key, r in mine do
		if not seen[key] then
			if listed[key] then
				r.model.Parent = nil -- caché (loin, autres joueurs masqués, entraînement) : gardé pour plus tard
				r.pos = nil
			else
				r.model:Destroy()
				mine[key] = nil
			end
		end
	end
end

function ExplorerFx.start()
	Players.PlayerRemoving:Connect(function(p)
		local mine = runners[p]
		if mine then
			for _, r in mine do
				r.model:Destroy()
			end
		end
		runners[p] = nil
	end)
	RunService.PreSimulation:Connect(function(dt)
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local now = os.clock()
		for _, p in Players:GetPlayers() do
			update(p, dt, now, cam)
		end
	end)
end

return ExplorerFx
