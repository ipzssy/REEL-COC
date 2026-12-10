--!strict
-- Gardiens des 12 biomes (CQ V4) : remplace visuellement la boîte provisoire par un VRAI dragon gardien.
-- La boîte serveur (tag « Gardien ») reste la hitbox et porte toute la logique de poursuite (EggService) ;
-- ce module, purement local, y accroche un modèle Blender animé :
--   * au nid : Repos ; détection d'un voleur (attribut Chasing) : Rugissement puis Vol à basse altitude ;
--   * retour au nid : Plane ; aura de braises et lumière aux couleurs du biome ; yeux lumineux.
-- Familles alternées (quadrupède / wyverne) et taille croissante d'un biome à l'autre.
-- Si le modèle n'existe pas (assets non installés), la boîte redevient visible : rien ne casse.

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local CreatureAnim = require(script.Parent.CreatureAnim)
local GraphicsProfile = require(script.Parent.GraphicsProfile)

local GuardianFx = {}

-- Couleur d'accent de chaque biome (même ordre que WorldBuilder.Themes)
local ACCENTS = {
	Color3.fromRGB(255, 140, 210),
	Color3.fromRGB(120, 255, 160),
	Color3.fromRGB(255, 190, 60),
	Color3.fromRGB(160, 255, 90),
	Color3.fromRGB(120, 220, 255),
	Color3.fromRGB(255, 100, 20),
	Color3.fromRGB(255, 240, 80),
	Color3.fromRGB(200, 120, 255),
	Color3.fromRGB(255, 220, 120),
	Color3.fromRGB(200, 40, 255),
	Color3.fromRGB(140, 110, 255),
	Color3.fromRGB(255, 255, 255),
}

type Vis = {
	model: Model,
	foot: number, -- hauteur du pivot au-dessus du bas du modèle (pieds posés au sol)
	hover: number,
	lastPos: Vector3,
	chasing: boolean,
	state: string?,
}

local vis: { [BasePart]: Vis | false } = {}

local function footOffset(m: Model): number
	local cf, size = m:GetBoundingBox()
	return m:GetPivot().Position.Y - (cf.Position.Y - size.Y / 2)
end

local function buildModel(part: BasePart, biome: number): Model?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local name = if biome % 2 == 1 then "Dragon_Quadrupede" else "Dragon_Wyverne"
	local src = assets and assets:FindFirstChild(name)
	if not src or not src:IsA("Model") then
		return nil
	end
	local m = src:Clone()
	m.Name = "GardienDragon" .. biome
	m:SetAttribute("AnimSet", name)
	-- taille : un peu plus long que la hitbox (silhouette imposante, lisible de loin)
	local _, size = m:GetBoundingBox()
	local k = part.Size.Z * 2.2 / math.max(size.Z, size.X)
	m:ScaleTo(m:GetScale() * k)
	local accent = ACCENTS[biome] or Color3.new(1, 1, 1)
	-- peau assombrie et teintée par le biome : se distingue des dragons de production
	local skin = Color3.fromRGB(150, 140, 150):Lerp(accent, 0.35)
	local root: BasePart? = nil
	for _, d in m:GetDescendants() do
		if d:IsA("SurfaceAppearance") then
			d.Color = skin
		elseif d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			if d.Name == "Neon" then
				d.Color = accent
			end
			if not root or d.Size.Magnitude > root.Size.Magnitude then
				root = d
			end
		end
	end
	if root then
		local att = Instance.new("Attachment")
		att.Parent = root
		local p = GraphicsProfile.get()
		local embers = Instance.new("ParticleEmitter")
		embers.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		embers.Color = ColorSequence.new(accent, Color3.fromRGB(255, 120, 60))
		embers.LightEmission = 0.5
		embers.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.6),
			NumberSequenceKeypoint.new(1, 0),
		})
		embers.Transparency = NumberSequence.new(0.2, 1)
		embers.Lifetime = NumberRange.new(1, 1.8)
		embers.Speed = NumberRange.new(2, 5)
		embers.SpreadAngle = Vector2.new(180, 180)
		embers.Acceleration = Vector3.new(0, 3, 0)
		embers.Rate = 14 * p.particles
		embers.Parent = att
		if p.lights then
			local light = Instance.new("PointLight")
			light.Color = accent
			light.Range = 18
			light.Brightness = 0.9
			light.Parent = root
		end
	end
	m.Parent = Workspace:FindFirstChild("VisuelsLocaux") or Workspace
	return m
end

local function update(dt: number)
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	local camPos = cam.CFrame.Position
	for _, part in CollectionService:GetTagged("Gardien") do
		if not part:IsA("BasePart") then
			continue
		end
		local entry = vis[part]
		if entry == nil then
			local biome = part:GetAttribute("Guardian") :: number? or 1
			local m = buildModel(part, biome)
			if not m then
				part.Transparency = 0 -- repli : la boîte provisoire reste visible
				vis[part] = false
				continue
			end
			local created: Vis =
				{ model = m, foot = footOffset(m), hover = 0, lastPos = part.Position, chasing = false, state = nil }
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
		local chasing = part:GetAttribute("Chasing") == true
		local speed = (part.Position - v.lastPos).Magnitude / math.max(dt, 1 / 240)
		v.lastPos = part.Position
		local state = if chasing then "Vol" elseif speed > 1 then "Plane" else "Repos"
		if chasing and not v.chasing then
			CreatureAnim.oneShot(v.model, "Rugissement")
		end
		v.chasing = chasing
		if state ~= v.state then
			CreatureAnim.loop(v.model, state, nil, 0.4)
			v.state = state
		end
		-- vol rasant pendant la poursuite, posé au nid ; transition douce (pas de saut)
		local targetHover = if state == "Repos" then 0 else 3.5
		v.hover += (targetHover - v.hover) * math.min(1, dt * 3)
		local bob = if state == "Repos" then 0 else math.sin(os.clock() * 5) * 0.4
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
