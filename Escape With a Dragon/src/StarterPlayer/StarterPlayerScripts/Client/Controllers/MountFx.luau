--!strict
-- Phase 7 : montures et compagnons (visuel local). Le serveur publie seulement des attributs sur le joueur
-- (« Monture » = espèce|mutation|taille|selle ; « Compagnons » = uid|espèce|mutation|taille;…) et gère hauteur et vitesse.
-- Ce module dessine le dragon sous le cavalier, la selle sur son dos, le galop (os des pattes), et fait planer le
-- joueur local quand la selle le permet (saut maintenu : clavier, manette et bouton tactile).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Assises = require(Shared.Config.Assises)
local Catalog = require(Shared.Catalog)
local DragonRoles = require(Shared.Logic.DragonRoles)
local ModelFactory = require(Shared.Util.ModelFactory)
local CreatureAnim = require(script.Parent.CreatureAnim)
local GraphicsProfile = require(script.Parent.GraphicsProfile)
local Visuals = require(script.Parent.Visuals)

local MountFx = {}
local lp = Players.LocalPlayer
local FAR = math.min(GraphicsProfile.get().creatureFar, 260)

-- Os qui porte la selle, et hauteur du dos au-dessus de cet os (modèle non agrandi, échelle de jeu).
type SeatDef = { bone: string, up: number, float: boolean }
local SEATS: { [string]: SeatDef } = {
	Dragon_Serpentin = { bone = "Corps7", up = 0.7, float = true },
}
local SERPENT_SIZE = 11 -- studs : serpent monté, avant d'être déroulé
local MAX_FLOATING = 15 -- plus grande dimension (studs) d'une monture flottante
local DEFAULT_SEAT: SeatDef = { bone = "Ventre", up = 0.75, float = false }

type LegBone = { bone: Bone, phase: number, amount: number }
type Link = { bone: Bone, rest: CFrame }
type MountVis = {
	key: string,
	model: Model,
	saddle: Model,
	seatBone: Bone?,
	seat: SeatDef,
	offset: Vector3, -- du pivot du modèle au point d'assise (modèle agrandi)
	chain: { Link }?, -- corps d'un serpent, de la queue à la tête
	back: number, -- dos au-dessus de l'os de selle (modèle agrandi)
	lift: number, -- hauteur de flottement ajoutée sous un dragon sans pattes
	legs: { LegBone },
	gait: number,
	lastPos: Vector3?,
	speed: number,
	stage: string?,
	sit: AnimationTrack?,
}
type CompanionVis = { key: string, model: Model, pos: Vector3?, stage: string?, seed: number, lift: number }

local mounts: { [Player]: MountVis } = {}
local companions: { [Player]: { [string]: CompanionVis } } = {}

local SADDLE_LOOK: { [string]: { leather: Color3, trim: Color3 } } = {
	Cuir = { leather = Color3.fromRGB(128, 76, 42), trim = Color3.fromRGB(205, 170, 110) },
	Voltige = { leather = Color3.fromRGB(48, 112, 196), trim = Color3.fromRGB(235, 240, 250) },
	Ondine = { leather = Color3.fromRGB(28, 140, 140), trim = Color3.fromRGB(150, 240, 225) },
	Course = { leather = Color3.fromRGB(190, 38, 44), trim = Color3.fromRGB(30, 30, 36) },
	Royale = { leather = Color3.fromRGB(96, 44, 160), trim = Color3.fromRGB(255, 205, 80) },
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

local function piece(m: Model, shape: Enum.PartType, size: Vector3, cf: CFrame, color: Color3, mat: Enum.Material): Part
	local p = Instance.new("Part")
	p.Shape = shape
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = m
	return p
end

-- Selle : assise creusée, pommeau et troussequin, quartiers sur les flancs, sangle, étriers, détails propres au type.
local function buildSaddle(id: string, rx: number, rz: number): Model
	local look = SADDLE_LOOK[id] or SADDLE_LOOK.Cuir
	local m = Instance.new("Model")
	m.Name = "Selle" .. id
	local L, M = look.leather, Enum.Material.Leather
	local metal = if id == "Royale" then Enum.Material.Foil else Enum.Material.Metal
	local seat = piece(m, Enum.PartType.Block, Vector3.new(1.5, 0.3, 2), CFrame.new(0, 0.05, 0), L, M)
	m.PrimaryPart = seat
	piece(m, Enum.PartType.Cylinder, Vector3.new(1.4, 0.5, 0.5), CFrame.new(0, 0.3, -1), look.trim, M)
	piece(m, Enum.PartType.Cylinder, Vector3.new(1.6, 0.7, 0.6), CFrame.new(0, 0.38, 1), look.trim, M)
	-- quartiers, sangle et étriers suivent la courbe du corps (demi-largeur rx, demi-hauteur rz, sommet à y = 0)
	local function arc(a: number, side: number): CFrame
		local tangent = CFrame.Angles(0, 0, -side * math.atan2(math.sin(a) * rz, math.cos(a) * rx))
		return CFrame.new(side * math.sin(a) * rx * 1.04, (math.cos(a) * 1.04 - 1) * rz, 0) * tangent
	end
	local step = 0.5 / math.max(0.6, (rx + rz) / 2) -- environ un demi-stud par segment
	for _, x in { -1, 1 } do
		local a = math.asin(math.min(0.85, 0.55 / rx))
		local dark = L:Lerp(Color3.new(0, 0, 0), 0.15)
		local drop = arc(a, x)
		for i = 1, 12 do
			if a > math.rad(165) then
				break
			end
			local wide = i <= 3
			local cf = arc(a, x)
			piece(
				m,
				Enum.PartType.Block,
				if wide then Vector3.new(0.62, 0.14, 1.5 - i * 0.12) else Vector3.new(0.6, 0.08, 0.3),
				cf,
				if wide then dark else look.trim,
				M
			)
			if i == 3 then
				drop = cf
			end
			a += step
		end
		local foot = drop.Position + Vector3.new(x * 0.14, 0, -0.25)
		piece(
			m,
			Enum.PartType.Block,
			Vector3.new(0.1, 0.6, 0.12),
			CFrame.new(foot - Vector3.new(0, 0.3, 0)),
			look.trim,
			M
		)
		piece(
			m,
			Enum.PartType.Block,
			Vector3.new(0.42, 0.1, 0.5),
			CFrame.new(foot - Vector3.new(0, 0.62, 0)),
			look.trim,
			metal
		)
	end
	if id == "Voltige" then -- petits ailerons
		for _, x in { -1, 1 } do
			piece(
				m,
				Enum.PartType.Block,
				Vector3.new(0.9, 0.08, 0.7),
				CFrame.new(x * 1.25, 0.1, 0.9) * CFrame.Angles(0, math.rad(x * -25), math.rad(x * 20)),
				look.trim,
				Enum.Material.Fabric
			)
		end
	elseif id == "Ondine" then -- perles
		for i = -2, 2 do
			piece(
				m,
				Enum.PartType.Ball,
				Vector3.one * 0.26,
				CFrame.new(i * 0.32, 0.72, 1.05),
				look.trim,
				Enum.Material.Glass
			)
		end
	elseif id == "Course" then -- bandes de course
		for _, x in { -0.3, 0.3 } do
			piece(
				m,
				Enum.PartType.Block,
				Vector3.new(0.18, 0.04, 2),
				CFrame.new(x, 0.22, 0),
				Color3.new(1, 1, 1),
				Enum.Material.Fabric
			)
		end
	elseif id == "Royale" then -- gemme et franges dorées
		piece(
			m,
			Enum.PartType.Ball,
			Vector3.one * 0.4,
			CFrame.new(0, 0.75, -1.05),
			Color3.fromRGB(255, 70, 140),
			Enum.Material.Glass
		)
		for i = -2, 2 do
			piece(
				m,
				Enum.PartType.Block,
				Vector3.new(0.14, 0.4, 0.08),
				CFrame.new(i * 0.3, 0.1, 1.32),
				look.trim,
				Enum.Material.Foil
			)
		end
	end
	return m
end

local function prepare(model: Model)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
		end
	end
end

local LEGS: { [string]: { number } } = { -- {phase, amplitude}
	["Epaule.L"] = { 0, 0.55 },
	["Epaule.R"] = { 0.5, 0.55 },
	["Cuisse.L"] = { 0.5, 0.6 },
	["Cuisse.R"] = { 0, 0.6 },
	["AvantBras.L"] = { 0.2, 0.35 },
	["AvantBras.R"] = { 0.7, 0.35 },
	["Tibia.L"] = { 0.7, 0.4 },
	["Tibia.R"] = { 0.2, 0.4 },
}

local function stopSit(v: MountVis)
	if v.sit then
		v.sit:Stop(0.15)
		v.sit = nil
	end
end

local function removeMount(p: Player)
	local v = mounts[p]
	if v then
		stopSit(v)
		v.model:Destroy()
		v.saddle:Destroy()
		mounts[p] = nil
	end
end

-- Maillons du serpent (Corps1..n puis Tete) : pour chacun, repère « vers l'avant / vers le dos » dans l'espace de l'os.
local function serpentChain(model: Model): { Link }
	local byName: { [string]: Bone } = {}
	for _, d in model:GetDescendants() do
		if d:IsA("Bone") then
			byName[d.Name] = d
		end
	end
	local list: { Bone } = {}
	while byName["Corps" .. #list + 1] do
		table.insert(list, byName["Corps" .. #list + 1])
	end
	if byName.Tete then
		table.insert(list, byName.Tete)
	end
	local links = {}
	for i, b in list do
		local here = b.WorldCFrame
		local nextPos = if list[i + 1] then list[i + 1].WorldPosition else nil
		local jaw = byName.Machoire
		if not nextPos and jaw then -- tête : elle regarde dans le prolongement horizontal du dernier maillon
			local back = list[i - 1].WorldPosition
			nextPos = here.Position + (here.Position - back) * Vector3.new(1, 0, 1)
		end
		local dir = if nextPos then nextPos - here.Position else here.LookVector
		links[i] = { bone = b, rest = here.Rotation:Inverse() * CFrame.lookAlong(Vector3.zero, dir, Vector3.yAxis) }
	end
	return links
end

-- Déroule le serpent sous le cavalier : corps allongé qui ondule, cou relevé, tête vers l'avant.
-- Renvoie la position de l'os de selle dans le repère de la racine du squelette.
local function poseSerpent(v: MountVis, links: { Link }, rootCf: CFrame): Vector3
	local n, seatAt = #links, Vector3.zero
	local seatI = 1
	for i, l in links do
		if l.bone == v.seatBone then
			seatI = i
		end
	end
	local turn = rootCf:Inverse() * v.model:GetPivot()
	local first = links[1].bone.Parent
	local parent = CFrame.identity
	if first and first:IsA("Bone") then
		first.Transform = CFrame.identity
		parent = first.CFrame
	end
	for i, l in links do
		local away = math.abs(i - seatI)
		local yaw = math.sin(v.gait * math.pi * 1.6 + i * 0.95) * math.min(0.55, 0.06 + away * 0.13)
		local pitch = 0
		if i == n then
			yaw *= 0.2
		elseif i > seatI + 1 then
			pitch = 0.5 -- cou relevé
		elseif i < seatI then
			pitch = 0.1 * math.sin(v.gait * math.pi * 1.2 + i * 0.6)
		end
		local want = turn.Rotation * CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0) * l.rest:Inverse()
		local free = parent * l.bone.CFrame
		l.bone.Transform = free.Rotation:Inverse() * want.Rotation
		parent = CFrame.new(free.Position) * want.Rotation
		if i == seatI then
			seatAt = free.Position
		end
	end
	return seatAt
end

local function makeMount(p: Player, key: string): MountVis?
	local f = string.split(key, "|")
	local sp = Catalog.Dragons[f[1]]
	if not sp then
		return nil
	end
	local model = ModelFactory.dragon(sp :: any, f[2])
	local def = SEATS[sp.model] or DEFAULT_SEAT
	local fit = Assises[sp.id]
	local body = model:FindFirstChild("Corps") :: BasePart?
	local size = if body then math.max(body.Size.X, body.Size.Y, body.Size.Z) else 9
	local up = if fit then fit.up * size else def.up
	local bone: Bone? = nil
	local legs: { LegBone } = {}
	for _, d in model:GetDescendants() do
		if d:IsA("Bone") then
			if d.Name == def.bone and not bone then
				bone = d
			end
			local leg = LEGS[d.Name]
			if leg then
				table.insert(legs, { bone = d, phase = leg[1], amount = leg[2] })
			end
		end
	end
	local pivot = model:GetPivot()
	local at: Vector3
	if bone then
		at = pivot:PointToObjectSpace((bone :: Bone).WorldPosition) + Vector3.new(0, up, 0)
	else
		local part = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
		at = if part
			then pivot:PointToObjectSpace(part.Position) + Vector3.new(0, part.Size.Y / 2, 0)
			else Vector3.new(0, 3, 0)
	end
	-- le dos arrive toujours à la hauteur d'assise fixée par le serveur
	local height = GameConfig.Mounts.Seat[sp.archetype] or GameConfig.Mounts.DefaultSeat
	local k = height / math.max(at.Y, 0.5)
	local lift = 0
	if #legs == 0 then -- dragon sans pattes (raie, spectre, serpent) : taille plafonnée, il flotte à hauteur de selle
		k = if def.float then SERPENT_SIZE / size else math.min(k, MAX_FLOATING / size)
		lift = height - at.Y * k
	end
	model:ScaleTo(model:GetScale() * k)
	prepare(model)
	model.Name = "Monture"
	model.Parent = folder()
	local rx = if fit then fit.large * size * k else 1
	local rz = if fit then fit.up * size * k else 1
	local saddle = buildSaddle(f[4], math.max(0.7, rx), math.max(0.6, rz))
	saddle.Parent = folder()
	local v: MountVis = {
		key = key,
		model = model,
		saddle = saddle,
		seatBone = bone,
		seat = def,
		offset = at * k,
		lift = lift,
		back = up * k,
		chain = if def.float then serpentChain(model) else nil,
		legs = legs,
		gait = 0,
		lastPos = nil,
		speed = 0,
		stage = nil,
		sit = nil,
	}
	mounts[p] = v
	return v
end

-- Pose assise : animation « assis » officielle du personnage (celle de son script Animate, R6 ou R15).
local function playSit(v: MountVis, char: Model, hum: Humanoid)
	if v.sit and v.sit.IsPlaying then
		return
	end
	local animate = char:FindFirstChild("Animate")
	local folderSit = animate and animate:FindFirstChild("sit")
	local anim = folderSit and folderSit:FindFirstChildWhichIsA("Animation")
	local animator = hum:FindFirstChildOfClass("Animator")
	if anim and animator then
		local t = animator:LoadAnimation(anim)
		t.Priority = Enum.AnimationPriority.Action4
		t.Looped = true
		t:Play(0.15)
		v.sit = t
	end
end

local function setStage(v: { model: Model, stage: string? }, stage: string, speed: number?)
	if v.stage ~= stage then
		CreatureAnim.loop(v.model, stage, speed, 0.3)
		v.stage = stage
	end
end

local function jumpHeld(hum: Humanoid): boolean
	return hum.Jump
		or UserInputService:IsKeyDown(Enum.KeyCode.Space)
		or UserInputService:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonA)
end

-- Plané du joueur local : chute ralentie tant que le saut est maintenu. Interdit avec un œuf.
local function glide(hum: Humanoid, root: BasePart): boolean
	if not lp:GetAttribute("Plane") or lp:GetAttribute("CarryingEgg") or not jumpHeld(hum) then
		return false
	end
	if hum:GetState() ~= Enum.HumanoidStateType.Freefall then
		return false
	end
	local vel = root.AssemblyLinearVelocity
	local maxFall = GameConfig.Mounts.GlideFallSpeed
	if vel.Y < -maxFall then
		root.AssemblyLinearVelocity = Vector3.new(vel.X, -maxFall, vel.Z)
	end
	return vel.Y < 0
end

local function hiddenFor(p: Player, root: BasePart, camPos: Vector3): boolean
	return (root.Position - camPos).Magnitude > FAR or (p ~= lp and Visuals.Settings.hideOthers)
end

local function updateMount(p: Player, dt: number, camPos: Vector3)
	local key = p:GetAttribute("Monture") :: string?
	local v = mounts[p]
	local char = p.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if v and (v.key ~= key or not char or not root) then
		removeMount(p)
		v = nil :: any
	end
	if not key or not char or not hum or not root then
		return
	end
	if not v then
		local nv = makeMount(p, key)
		if not nv then
			return
		end
		v = nv
	end
	if hiddenFor(p, root, camPos) then
		v.model.Parent, v.saddle.Parent = nil, nil
		v.stage = nil
		return
	elseif not v.model.Parent then
		v.model.Parent, v.saddle.Parent = folder(), folder()
	end
	if p == lp then
		playSit(v, char, hum)
	end
	local pos = root.Position
	local moved = if v.lastPos then pos - v.lastPos else Vector3.zero
	v.lastPos = pos
	local flat = Vector3.new(moved.X, 0, moved.Z).Magnitude / math.max(dt, 1 / 240)
	v.speed += (math.min(flat, 90) - v.speed) * math.min(1, dt * 10)
	local airborne = hum.FloorMaterial == Enum.Material.Air
	local gliding = p == lp and glide(hum, root)
	local stage = if gliding then "Plane" elseif airborne then "Vol" else "Repos"
	if v.seat.float and (airborne or v.speed > 2) then
		stage = "Nage"
	end
	setStage(v, stage, 1)
	local _, yaw = root.CFrame:ToOrientation()
	local ground = pos.Y - DragonRoles.rootHeight(hum.HipHeight, root.Size.Y, hum.RigType == Enum.HumanoidRigType.R6)
	ground += v.lift
	local base = CFrame.new(pos.X, ground, pos.Z) * CFrame.Angles(0, yaw, 0)
	-- galop : pattes en diagonale, léger roulis du corps
	local amp = if airborne then 0 else math.clamp(v.speed / 22, 0, 1)
	v.gait += dt * (1.2 + v.speed * 0.07)
	local bob = math.abs(math.sin(v.gait * math.pi * 2)) * 0.18 * amp
	if v.chain then
		v.gait += dt * 0.25 -- ondule aussi à l'arrêt
		local rootPart = v.model:FindFirstChild("RootPart") :: BasePart?
		local rootCf = if rootPart then rootPart.CFrame else v.model:GetPivot()
		local seatAt = v.model:GetPivot():PointToObjectSpace(rootCf * poseSerpent(v, v.chain, rootCf))
		base *= CFrame.new(0, v.offset.Y - v.back, 0) * CFrame.new(-seatAt)
	else
		base *= CFrame.new(-v.offset.X, bob, -v.offset.Z) * CFrame.Angles(
			math.sin(v.gait * math.pi * 2) * 0.035 * amp,
			0,
			0
		)
	end
	v.model:PivotTo(base)
	for _, leg in v.legs do
		if amp > 0.02 then
			local a = math.sin((v.gait + leg.phase) * math.pi * 2) * leg.amount * amp
			leg.bone.Transform *= CFrame.Angles(a, 0, 0)
		end
	end
	local seatY = ground + v.offset.Y + bob
	v.saddle:PivotTo(CFrame.new(pos.X, seatY, pos.Z) * CFrame.Angles(0, yaw, 0))
end

local function updateCompanions(p: Player, dt: number, now: number, camPos: Vector3)
	local text = (p:GetAttribute("Compagnons") :: string?) or ""
	local char = p.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local mine = companions[p]
	if not mine then
		mine = {}
		companions[p] = mine
	end
	local seen: { [string]: boolean } = {}
	if root and text ~= "" and not hiddenFor(p, root, camPos) then
		local list = string.split(text, ";")
		for i, entry in list do
			local f = string.split(entry, "|")
			local sp = Catalog.Dragons[f[2]]
			if not sp then
				continue
			end
			seen[entry] = true
			local c = mine[entry]
			if not c then
				local model = ModelFactory.dragon(sp :: any, f[3])
				local _, size = model:GetBoundingBox()
				model:ScaleTo(model:GetScale() * 5 / math.max(size.X, size.Y, size.Z))
				prepare(model)
				model.Name = "Compagnon"
				model.Parent = folder()
				c = { key = entry, model = model, pos = nil, stage = nil, seed = i * 1.7, lift = 3 }
				mine[entry] = c
			end
			local side = if i == 1 then -1 elseif i == 2 then 1 else 0
			local back = if i == 3 then 8 else 4.5
			local mounted = p:GetAttribute("Monture") ~= nil
			local spread = if mounted then 8 else 5
			local _, yaw = root.CFrame:ToOrientation()
			local goal = (CFrame.new(root.Position) * CFrame.Angles(0, yaw, 0) * CFrame.new(side * spread, 1.2, back)).Position
				+ Vector3.new(0, math.sin(now * 1.8 + c.seed) * 0.5, 0)
			local from = c.pos or goal
			if (from - goal).Magnitude > 60 then
				from = goal -- téléportation du joueur : le compagnon le rejoint
			end
			local nextPos = from:Lerp(goal, 1 - math.exp(-dt * 5))
			local dir = Vector3.new(goal.X - from.X, 0, goal.Z - from.Z)
			c.pos = nextPos
			local look = if dir.Magnitude > 1.2 then dir.Unit else root.CFrame.LookVector * Vector3.new(1, 0, 1)
			if look.Magnitude < 0.1 then
				look = Vector3.new(0, 0, -1)
			end
			local want = CFrame.lookAt(nextPos, nextPos + look)
			local rot = c.model:GetPivot().Rotation:Lerp(want.Rotation, 1 - math.exp(-dt * 7))
			c.model:PivotTo(CFrame.new(nextPos) * rot)
			setStage(c, "Vol", 1)
		end
	end
	for entry, c in mine do
		if not seen[entry] then
			c.model:Destroy()
			mine[entry] = nil
		end
	end
end

function MountFx.start()
	Players.PlayerRemoving:Connect(function(p)
		removeMount(p)
		local mine = companions[p]
		if mine then
			for _, c in mine do
				c.model:Destroy()
			end
		end
		companions[p] = nil
	end)
	-- PreSimulation : après l'Animator, pour ajouter le galop aux os des pattes.
	RunService.PreSimulation:Connect(function(dt)
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local now = os.clock()
		for _, p in Players:GetPlayers() do
			updateMount(p, dt, cam.CFrame.Position)
			updateCompanions(p, dt, now, cam.CFrame.Position)
		end
	end)
end

return MountFx
