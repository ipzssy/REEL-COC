--!strict
-- Gardiens des 12 biomes (CQ V4 -> V5) : chaque gardien est un VRAI dragon, bien plus imposant qu'un dragon de
-- production, avec sa propre identité (Config/Guardians : nom, modèle, peau, accent, effet élémentaire).
-- La boîte serveur (tag « Gardien ») reste la hitbox et porte toute la logique de poursuite (EggService) ;
-- CQ V5 : le modèle est calé sur la LONGUEUR de cette boîte (hitbox = corps visible, sans les ailes).
-- Ce module, purement local :
--   * au nid : Repos ; voleur détecté (attribut Chasing) : Rugissement puis Vol rasant ; retour : Plane ;
--   * effet élémentaire permanent (aura) + yeux lumineux + lumière d'accent ;
--   * présentation : à la première approche (70 studs), rugissement et titre à l'écran.
-- Si le modèle n'existe pas (assets non installés), la boîte redevient visible : rien ne casse.
-- Phase 9, lot 3 : modèles EXCLUSIFS (Assets.Gardiens, un par biome) animés de façon procédurale
-- (Logic/GuardianPose : sommeil, éveil, rugissement, poursuite, capture, abandon, retour ; ailes articulées
-- autour de leur attachement « Charniere »). Les anciens modèles partagés restent le repli.

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Guardians = require(ReplicatedStorage.Shared.Config.Guardians)
local CreatureAnim = require(script.Parent.CreatureAnim)
local GraphicsProfile = require(script.Parent.GraphicsProfile)
local GuardianPose = require(ReplicatedStorage.Shared.Logic.GuardianPose)

local GuardianFx = {}

-- Effets élémentaires : couleur(s), accélération, vitesse, taille, émission lumineuse, densité relative
type Fx = {
	colors: { Color3 },
	accel: Vector3,
	speed: number,
	size: number,
	light: number,
	rate: number,
	drag: number?,
}
local C = Color3.fromRGB
local FX: { [string]: Fx } = {
	Petales = {
		colors = { C(255, 170, 215), C(255, 230, 240) },
		accel = Vector3.new(0, -2, 0),
		speed = 3,
		size = 0.5,
		light = 0.1,
		rate = 10,
	},
	Feuilles = {
		colors = { C(110, 200, 90), C(200, 230, 90) },
		accel = Vector3.new(0, -2.5, 0),
		speed = 3,
		size = 0.55,
		light = 0,
		rate = 10,
	},
	Sable = {
		colors = { C(230, 200, 140), C(200, 160, 100) },
		accel = Vector3.new(2, 0.5, 0),
		speed = 5,
		size = 1.4,
		light = 0,
		rate = 12,
		drag = 1,
	},
	Poison = {
		colors = { C(150, 255, 90), C(90, 160, 60) },
		accel = Vector3.new(0, 2, 0),
		speed = 1.5,
		size = 1.1,
		light = 0.3,
		rate = 10,
	},
	Givre = {
		colors = { C(220, 245, 255), C(150, 210, 255) },
		accel = Vector3.new(0, -3, 0),
		speed = 2,
		size = 0.4,
		light = 0.5,
		rate = 14,
	},
	Braises = {
		colors = { C(255, 170, 60), C(255, 70, 20) },
		accel = Vector3.new(0, 6, 0),
		speed = 3,
		size = 0.45,
		light = 1,
		rate = 16,
	},
	Etincelles = {
		colors = { C(255, 250, 160), C(255, 220, 60) },
		accel = Vector3.zero,
		speed = 9,
		size = 0.3,
		light = 1,
		rate = 14,
		drag = 4,
	},
	Cristaux = {
		colors = { C(240, 190, 255), C(170, 110, 255) },
		accel = Vector3.new(0, 1, 0),
		speed = 1.5,
		size = 0.5,
		light = 0.9,
		rate = 10,
	},
	Lumiere = {
		colors = { C(255, 240, 180), C(255, 210, 120) },
		accel = Vector3.new(0, 3, 0),
		speed = 1.2,
		size = 0.5,
		light = 1,
		rate = 12,
	},
	Ombre = {
		colors = { C(120, 40, 170), C(30, 10, 40) },
		accel = Vector3.new(0, 2.5, 0),
		speed = 1.2,
		size = 1.6,
		light = 0.1,
		rate = 10,
	},
	Neant = {
		colors = { C(140, 110, 255), C(20, 10, 50) },
		accel = Vector3.new(0, 1, 0),
		speed = 0.8,
		size = 1.3,
		light = 0.4,
		rate = 10,
	},
	Etoiles = {
		colors = { C(255, 255, 255), C(200, 190, 255) },
		accel = Vector3.zero,
		speed = 1,
		size = 0.35,
		light = 1,
		rate = 14,
	},
}
GuardianFx.FX = FX

-- pièce articulée d'un gardien exclusif : aile (AileG/AileD), Tete ou Machoire (suit la tête) ; « suiveurs » =
-- lueurs Neon attachées à la pièce (LueurTete, LueurAileG...), déplacées avec elle
type Wing = {
	part: BasePart,
	rest: CFrame,
	hinge: Vector3,
	side: number,
	kind: string,
	followers: { { part: BasePart, rest: CFrame } },
}

type Vis = {
	model: Model,
	foot: number, -- hauteur du pivot au-dessus du bas du modèle (pieds posés au sol)
	hover: number,
	lastPos: Vector3,
	chasing: boolean,
	state: string?,
	biome: number,
	presented: boolean,
	fx: { ParticleEmitter },
	-- modèle exclusif : pose procédurale
	wings: { Wing }?,
	pose: GuardianPose.Pose?,
	roarAt: number?,
	catchAt: number?,
	giveUpAt: number?,
	capture: number?,
	introAt: number?,
}

local vis: { [BasePart]: Vis | false } = {}

local function footOffset(m: Model): number
	local cf, size = m:GetBoundingBox()
	return m:GetPivot().Position.Y - (cf.Position.Y - size.Y / 2)
end

-- longueur « corps » d'un modèle : extension avant-arrière (Z), indépendante de l'envergure des ailes
local function bodyLength(m: Model): number
	local lo, hi = math.huge, -math.huge
	local pv = m:GetPivot()
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			local p = pv:PointToObjectSpace(d.Position)
			lo = math.min(lo, p.Z - d.Size.Z / 2)
			hi = math.max(hi, p.Z + d.Size.Z / 2)
		end
	end
	return hi - lo
end

local function emitter(parent: Instance, fx: Fx, rateMult: number): ParticleEmitter
	local e = Instance.new("ParticleEmitter")
	e.Color = ColorSequence.new(fx.colors[1], fx.colors[2] or fx.colors[1])
	e.LightEmission = fx.light
	e.LightInfluence = if fx.light > 0.5 then 0 else 0.6
	e.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.2, fx.size),
		NumberSequenceKeypoint.new(1, 0),
	})
	e.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.3),
		NumberSequenceKeypoint.new(1, 1),
	})
	e.Lifetime = NumberRange.new(1.2, 2.4)
	e.Speed = NumberRange.new(fx.speed * 0.4, fx.speed)
	e.Drag = fx.drag or 0
	e.SpreadAngle = Vector2.new(180, 180)
	e.Acceleration = fx.accel
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-90, 90)
	e.Rate = fx.rate * rateMult
	e.Parent = parent
	return e
end

local function buildModel(part: BasePart, biome: number): (Model?, { ParticleEmitter }, { Wing }?)
	local info = Guardians[biome] or Guardians[1]
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local folder = assets and assets:FindFirstChild("Gardiens")
	local src = info.exclusive and folder and folder:FindFirstChild(info.exclusive)
	local exclusive = src ~= nil and src:IsA("Model")
	if not exclusive then
		src = assets and assets:FindFirstChild(info.model)
	end
	if not src or not src:IsA("Model") then
		return nil, {}, nil
	end
	local m = src:Clone()
	m.Name = "Gardien_" .. info.name
	if not exclusive then
		m:SetAttribute("AnimSet", info.model)
	end
	-- CQ V5 : longueur du corps = longueur de la hitbox serveur (ce qu'on voit = ce qui attrape)
	m:ScaleTo(m:GetScale() * part.Size.Z / bodyLength(m))
	local root: BasePart? = nil
	for _, d in m:GetDescendants() do
		if d:IsA("SurfaceAppearance") then
			-- CQ V5 : la texture du dragon de production (rouge, verte…) masquait la teinte du biome ;
			-- le gardien prend la couleur de son biome sur une matière écailleuse.
			local host = d.Parent
			if host and host:IsA("BasePart") then
				host.Color = info.skin
				host.Material = Enum.Material.Slate
			end
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			if d.Name == "Neon" then
				d.Color = info.accent
			elseif d.Name == "Oeil" or d.Name == "Pupille" then
				d.Material = Enum.Material.Neon
				d.Color = info.accent
			end
			if not root or d.Size.Magnitude > root.Size.Magnitude then
				root = d
			end
		end
	end
	local emitters = {}
	if root then
		local p = GraphicsProfile.get()
		local fx = FX[info.fx] or FX.Braises
		-- aura le long du corps (volume de la pièce principale) + nappe au sol sous le gardien
		table.insert(emitters, emitter(root, fx, p.particles))
		local feet = Instance.new("Attachment")
		feet.Name = "Sol"
		feet.Position = root.CFrame:PointToObjectSpace(root.Position - Vector3.new(0, root.Size.Y / 2, 0))
		feet.Parent = root
		local ground = emitter(feet, fx, p.particles * 0.6)
		ground.SpreadAngle = Vector2.new(80, 80)
		ground.Speed = NumberRange.new(fx.speed * 0.6, fx.speed * 1.4)
		table.insert(emitters, ground)
		if p.lights then
			local light = Instance.new("PointLight")
			light.Color = info.accent
			light.Range = part.Size.Z
			light.Brightness = 0.7
			light.Shadows = false
			light.Parent = root
		end
	end
	local wings: { Wing }? = nil
	if exclusive then
		local pv = m:GetPivot()
		local list: { Wing } = {}
		local byName: { [string]: Wing } = {}
		for _, w in m:GetChildren() do
			local hinge = w:FindFirstChild("Charniere")
			if w:IsA("BasePart") and hinge and hinge:IsA("Attachment") then
				local rest = pv:ToObjectSpace(w.CFrame)
				local j: Wing = {
					part = w,
					rest = rest,
					hinge = pv:PointToObjectSpace(hinge.WorldPosition),
					side = if rest.Position.X >= 0 then 1 else -1,
					kind = if w.Name == "Tete" then "tete" elseif w.Name == "Machoire" then "machoire" else "aile",
					followers = {},
				}
				byName[w.Name] = j
				table.insert(list, j)
			end
		end
		for _, d in m:GetChildren() do
			local owner = d:IsA("BasePart") and string.match(d.Name, "^Lueur(%a+)$")
			local j = owner and byName[owner]
			if j then
				table.insert(j.followers, { part = d :: BasePart, rest = pv:ToObjectSpace((d :: BasePart).CFrame) })
			end
		end
		-- la tête d'abord (la mâchoire en dépend)
		table.sort(list, function(a, b)
			return (if a.kind == "tete" then 0 else 1) < (if b.kind == "tete" then 0 else 1)
		end)
		wings = list
	end
	m.Parent = Workspace:FindFirstChild("VisuelsLocaux") or Workspace
	return m, emitters, wings
end

-- Présentation à la première rencontre : bandeau-titre discret en haut de l'écran
local function presentation(info: Guardians.Guardian)
	local pg = Players.LocalPlayer:FindFirstChild("PlayerGui")
	if not pg then
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "PresentationGardien"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 20
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.new(0.5, 0, 0.17, 0)
	frame.Size = UDim2.fromOffset(520, 92)
	frame.BackgroundColor3 = Color3.fromRGB(14, 10, 24)
	frame.BackgroundTransparency = 1
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 16)
	corner.Parent = frame
	local stroke = Instance.new("UIStroke")
	stroke.Color = info.accent
	stroke.Thickness = 2.5
	stroke.Transparency = 1
	stroke.Parent = frame
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, 0, 0.42, 0)
	title.Position = UDim2.fromScale(0, 0.06)
	title.Font = Enum.Font.GothamBold
	title.TextScaled = true
	title.TextColor3 = info.accent
	title.TextTransparency = 1
	title.Text = string.gsub(string.gsub(string.upper(info.title), "é", "É"), "ê", "Ê")
	title.Parent = frame
	local name = title:Clone()
	name.Size = UDim2.new(1, 0, 0.5, 0)
	name.Position = UDim2.fromScale(0, 0.46)
	name.Font = Enum.Font.FredokaOne
	name.TextColor3 = Color3.new(1, 1, 1)
	name.Text = info.name
	local ns = Instance.new("UIStroke")
	ns.Color = info.accent:Lerp(Color3.new(0, 0, 0), 0.5)
	ns.Thickness = 2
	ns.Transparency = 1
	ns.Parent = name
	name.Parent = frame
	local sc = Instance.new("UISizeConstraint")
	sc.MaxSize = Vector2.new(520, 92)
	sc.Parent = frame
	frame.Size = UDim2.new(0.6, 0, 0, 92)
	frame.Parent = gui
	gui.Parent = pg
	local function fade(to: number, t: number)
		local info_ = TweenInfo.new(t, Enum.EasingStyle.Quad)
		TweenService:Create(frame, info_, { BackgroundTransparency = 0.25 + 0.75 * to }):Play()
		TweenService:Create(stroke, info_, { Transparency = to }):Play()
		TweenService:Create(title, info_, { TextTransparency = to }):Play()
		TweenService:Create(name, info_, { TextTransparency = to }):Play()
		TweenService:Create(ns, info_, { Transparency = to }):Play()
	end
	fade(0, 0.4)
	task.delay(2.8, function()
		fade(1, 0.6)
		task.wait(0.7)
		gui:Destroy()
	end)
end

-- Modèle exclusif : pose procédurale (Logic/GuardianPose) + ailes articulées
local function animateExclusive(v: Vis, part: BasePart, dt: number, chasing: boolean, speed: number, hrp: BasePart?)
	local now = os.clock()
	if chasing and not v.chasing then
		v.roarAt = now
		for _, e in v.fx do
			e:Emit(25) -- éruption d'élément au départ de la poursuite
		end
	elseif v.chasing and not chasing then
		v.giveUpAt = now
	end
	v.chasing = chasing
	local cap = part:GetAttribute("Capture") :: number?
	if cap and cap ~= v.capture then
		if v.capture ~= nil or Workspace:GetServerTimeNow() - cap < 2 then
			v.catchAt = now
		end
		v.capture = cap
	end
	local demo = part:GetAttribute("Demo") :: string?
	local target = GuardianPose.compute(if demo
		then GuardianPose.demo(demo, now)
		else {
			t = now,
			chasing = chasing,
			moving = speed > 1,
			near = hrp ~= nil and (hrp.Position - part.Position).Magnitude < 80,
			sinceRoar = v.roarAt and now - v.roarAt,
			sinceCatch = v.catchAt and now - v.catchAt,
			sinceGiveUp = v.giveUpAt and now - v.giveUpAt,
			sinceIntro = v.introAt and now - v.introAt,
		})
	local cur = GuardianPose.blend(v.pose or target, target, dt)
	v.pose = cur
	v.state = cur.mode
	local cf = part.CFrame
		* CFrame.new(0, -part.Size.Y / 2 + v.foot + cur.hover, -cur.forward)
		* CFrame.Angles(cur.pitch, cur.yaw, 0)
	v.model:PivotTo(cf)
	local headCf = cf
	for _, w in v.wings :: { Wing } do
		local base: CFrame
		if w.kind == "tete" then
			base = cf
				* CFrame.new(w.hinge)
				* CFrame.Angles(0, cur.headYaw, 0)
				* CFrame.Angles(cur.head, 0, 0)
				* CFrame.new(-w.hinge)
			headCf = base
		elseif w.kind == "machoire" then
			base = headCf * CFrame.new(w.hinge) * CFrame.Angles(-cur.jaw, 0, 0) * CFrame.new(-w.hinge)
		else
			base = cf * CFrame.new(w.hinge) * CFrame.Angles(0, 0, w.side * cur.wing) * CFrame.new(-w.hinge)
		end
		w.part.CFrame = base * w.rest
		for _, f in w.followers do
			f.part.CFrame = base * f.rest
		end
	end
end

local function update(dt: number)
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	local camPos = cam.CFrame.Position
	local char = Players.LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	for _, part in CollectionService:GetTagged("Gardien") do
		if not part:IsA("BasePart") then
			continue
		end
		local entry = vis[part]
		if entry == nil then
			local biome = part:GetAttribute("Guardian") :: number? or 1
			local m, emitters, wings = buildModel(part, biome)
			if not m then
				part.Transparency = 0 -- repli : la boîte provisoire reste visible
				vis[part] = false
				continue
			end
			local created: Vis = {
				model = m,
				foot = footOffset(m),
				hover = 0,
				lastPos = part.Position,
				chasing = false,
				state = nil,
				biome = biome,
				presented = part.Name == "GardienRenfort", -- un renfort n'est pas présenté une 2e fois
				fx = emitters,
				wings = wings,
			}
			vis[part] = created
			entry = created
		end
		if entry == false then
			continue
		end
		local v = entry :: Vis
		-- LOD : rien à animer au-delà de 300 studs (les biomes sont longs)
		local far = (part.Position - camPos).Magnitude > 300
		if far then
			if v.model.Parent then
				v.model.Parent = nil
			end
			continue
		elseif not v.model.Parent then
			v.model.Parent = Workspace:FindFirstChild("VisuelsLocaux") or Workspace
		end
		-- présentation à la première approche
		if not v.presented and hrp and (hrp.Position - part.Position).Magnitude < 70 then
			v.presented = true
			v.introAt = os.clock()
			CreatureAnim.oneShot(v.model, "Rugissement")
			presentation(Guardians[v.biome] or Guardians[1])
		end
		local chasing = part:GetAttribute("Chasing") == true
		local speed = (part.Position - v.lastPos).Magnitude / math.max(dt, 1 / 240)
		v.lastPos = part.Position
		if v.wings then
			animateExclusive(v, part, dt, chasing, speed, hrp)
			continue
		end
		local state = if chasing then "Vol" elseif speed > 1 then "Plane" else "Repos"
		if chasing and not v.chasing then
			CreatureAnim.oneShot(v.model, "Rugissement")
			for _, e in v.fx do
				e:Emit(25) -- éruption d'élément au départ de la poursuite
			end
		end
		v.chasing = chasing
		if state ~= v.state then
			CreatureAnim.loop(v.model, state, nil, 0.45)
			v.state = state
		end
		-- vol rasant pendant la poursuite, posé au nid ; transition douce (pas de saut)
		local targetHover = if state == "Repos" then 0 else 2.5
		v.hover += (targetHover - v.hover) * math.min(1, dt * 3)
		local bob = if state == "Repos" then 0 else math.sin(os.clock() * 4) * 0.35
		v.model:PivotTo(part.CFrame * CFrame.new(0, -part.Size.Y / 2 + v.foot + v.hover + bob, 0))
	end
	for part, entry in vis do
		if not part.Parent then
			if entry ~= false then
				(entry :: Vis).model:Destroy()
			end
			vis[part] = nil
		end
	end
end

function GuardianFx.start()
	RunService.RenderStepped:Connect(update)
end

-- Pour les tests : nombre de gardiens matérialisés
function GuardianFx.count(): number
	local n = 0
	for _, e in vis do
		if e then
			n += 1
		end
	end
	return n
end

return GuardianFx
