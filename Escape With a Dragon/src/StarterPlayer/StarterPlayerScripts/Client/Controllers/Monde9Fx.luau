--!strict
-- CQ V8 (2026-12-13) : effets d'ambiance des biomes des maquettes (World/Monde9), purement visuels et locaux.
-- - Brume légère par biome : teinte et densité de Lighting.Atmosphere fondues autour de chaque frontière (aucune
--   pièce, aucun coût de rendu supplémentaire). Valeurs de base du lieu restaurées hors des biomes concernés.
-- - Particules d'ambiance autour de la caméra (un seul émetteur, taux selon le profil graphique) : spores du marais,
--   flocons de la glace, cendres et chaleur du volcan, étincelles électriques, éclats du cristal, poussière dorée.
-- - Aurore du biome 5 : voiles translucides animés lentement (transparence et ondulation), jamais opaques.
-- - Biome 7 : arcs entre conducteurs qui palpitent, éclairs OCCASIONNELS (brefs, sans flash d'écran ni lumière).
-- Réglages du joueur (Réglages > Effets visuels) : « Légers » = pas d'éclair, particules réduites ; « Aucun » = tout
-- est figé et sans particule. PROVISOIRE : valeurs à régler à l'image dans Studio.

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = game:GetService("ReplicatedStorage").Shared
local Layout = require(Shared.Config.Layout)
local GameConfig = require(Shared.Config.GameConfig)
local GraphicsProfile = require(script.Parent.GraphicsProfile)

local Monde9Fx = {}

type Fx = {
	density: number?, -- densité de l'atmosphère (brume)
	haze: number?,
	color: Color3?,
	particle: {
		color: ColorSequence,
		texture: string,
		rate: number,
		size: number,
		light: number,
		accel: Vector3,
		speed: NumberRange,
		life: NumberRange,
	}?,
}

local C = Color3.fromRGB
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"

-- PROVISOIRE (à régler dans Studio). Biomes sans entrée : atmosphère du lieu, pas de particules.
Monde9Fx.Biomes = {
	[4] = {
		density = 0.4,
		haze = 2.2,
		color = C(170, 205, 175),
		particle = {
			color = ColorSequence.new(C(190, 255, 120), C(90, 240, 210)),
			texture = SPARK,
			rate = 14,
			size = 0.35,
			light = 0.6,
			accel = Vector3.new(0, 0.15, 0),
			speed = NumberRange.new(0.2, 0.8),
			life = NumberRange.new(4, 7),
		},
	},
	[5] = {
		density = 0.32,
		haze = 1.6,
		color = C(215, 232, 255),
		particle = {
			color = ColorSequence.new(C(255, 255, 255), C(220, 240, 255)),
			texture = SPARK,
			rate = 26,
			size = 0.3,
			light = 0.1,
			accel = Vector3.new(0.4, -1.2, 0),
			speed = NumberRange.new(0.5, 1.5),
			life = NumberRange.new(5, 8),
		},
	},
	[6] = {
		density = 0.36,
		haze = 2.4,
		color = C(220, 150, 120),
		particle = {
			color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, C(255, 170, 70)),
				ColorSequenceKeypoint.new(0.5, C(120, 90, 80)),
				ColorSequenceKeypoint.new(1, C(70, 60, 60)),
			}),
			texture = SPARK,
			rate = 22,
			size = 0.28,
			light = 0.5,
			accel = Vector3.new(0, 1.4, 0), -- cendres et braises qui montent avec la chaleur
			speed = NumberRange.new(0.5, 2),
			life = NumberRange.new(3, 6),
		},
	},
	[7] = {
		density = 0.33,
		haze = 1.8,
		color = C(150, 165, 235),
		particle = {
			color = ColorSequence.new(C(160, 230, 255), C(255, 245, 140)),
			texture = SPARK,
			rate = 10,
			size = 0.25,
			light = 0.8,
			accel = Vector3.zero,
			speed = NumberRange.new(1, 3),
			life = NumberRange.new(0.8, 1.6),
		},
	},
	[8] = {
		density = 0.3,
		haze = 1.4,
		color = C(190, 160, 240),
		particle = {
			color = ColorSequence.new(C(255, 130, 230), C(130, 230, 255)),
			texture = SPARK,
			rate = 12,
			size = 0.3,
			light = 0.7,
			accel = Vector3.new(0, -0.2, 0),
			speed = NumberRange.new(0.2, 0.6),
			life = NumberRange.new(4, 7),
		},
	},
	[9] = {
		density = 0.26,
		haze = 1.0,
		color = C(255, 240, 215),
		particle = {
			color = ColorSequence.new(C(255, 240, 160), C(255, 255, 255)),
			texture = SPARK,
			rate = 10,
			size = 0.32,
			light = 0.6,
			accel = Vector3.new(0, 0.3, 0),
			speed = NumberRange.new(0.2, 0.7),
			life = NumberRange.new(5, 8),
		},
	},
	-- Audit avant lancement (F54) : biomes 10 à 12, habillés d'un décor recoloré (GameConfig.Monde9.Variantes)
	[10] = { -- Terres corrompues : brume violacée, spores magenta
		density = 0.38,
		haze = 2.1,
		color = C(186, 128, 196),
		particle = {
			color = ColorSequence.new(C(255, 90, 200), C(150, 70, 255)),
			texture = SPARK,
			rate = 14,
			size = 0.34,
			light = 0.7,
			accel = Vector3.new(0, 0.5, 0),
			speed = NumberRange.new(0.2, 0.9),
			life = NumberRange.new(4, 7),
		},
	},
	[11] = { -- Royaume du néant : air sombre, éclats froids qui tombent lentement
		density = 0.4,
		haze = 1.7,
		color = C(96, 92, 158),
		particle = {
			color = ColorSequence.new(C(190, 215, 255), C(90, 80, 255)),
			texture = SPARK,
			rate = 12,
			size = 0.28,
			light = 0.8,
			accel = Vector3.new(0, -0.25, 0),
			speed = NumberRange.new(0.2, 0.6),
			life = NumberRange.new(5, 8),
		},
	},
	[12] = { -- Dimension primordiale : minuit, poussière d'étoiles dorée
		density = 0.3,
		haze = 1.2,
		color = C(112, 120, 206),
		particle = {
			color = ColorSequence.new(C(255, 220, 130), C(255, 255, 255)),
			texture = SPARK,
			rate = 16,
			size = 0.32,
			light = 0.9,
			accel = Vector3.new(0, 0.2, 0),
			speed = NumberRange.new(0.2, 0.7),
			life = NumberRange.new(5, 8),
		},
	},
} :: { [number]: Fx }

-- Audit avant lancement (F18) : la nuit, l'atmosphère gardait ses couleurs de jour (bande bleu clair sous l'horizon,
-- reliefs lointains laiteux). DayNightService fait passer ClockTime de 13 (jour) à 0 (nuit) : on en tire la part de nuit.
Monde9Fx.Nuit = { couleur = C(60, 66, 110), declin = C(36, 38, 72), force = 0.85 } -- PROVISOIRE (réglé à l'image)
function Monde9Fx.partNuit(heure: number): number
	return math.clamp((9 - heure) / 5, 0, 1)
end
Monde9Fx.Blend = 60 -- studs de fondu de part et d'autre d'une frontière (comme BiomeLight)

-- biome actif sous la caméra et poids du fondu vers le voisin
local function weights(z: number): (number, number, number)
	local d = Layout.WildEntranceZ - z
	local b = math.floor(d / Layout.BiomeLength) + 1
	local within = d - (b - 1) * Layout.BiomeLength
	local other, w = b, 0
	if within < Monde9Fx.Blend then
		other, w = b - 1, 0.5 * (1 - within / Monde9Fx.Blend)
	elseif Layout.BiomeLength - within < Monde9Fx.Blend then
		other, w = b + 1, 0.5 * (1 - (Layout.BiomeLength - within) / Monde9Fx.Blend)
	end
	return b, other, w
end

local function enabled(b: number): boolean
	return table.find(GameConfig.Monde9.Biomes, b) ~= nil or (GameConfig.Monde9 :: any).Variantes[b] ~= nil
end

-- pièces animées (arrivent avec le streaming) : repérées par leur nom de maquette
local auroras: { [MeshPart]: { cf: CFrame, k: number } } = {}
local arcs: { [MeshPart]: boolean } = {}
local bolts: { [MeshPart]: boolean } = {}

local function track(p: Instance)
	if not p:IsA("MeshPart") then
		return
	end
	local n = p.Name
	local k = n:match("^U_Aurore(%d)")
	if k then
		auroras[p] = { cf = p.CFrame, k = tonumber(k) or 0 }
	elseif n:find("ArcsConducteurs", 1, true) or n:find("ArcsPylones", 1, true) then
		arcs[p] = true
	elseif n:find("^U_Eclairs") then
		bolts[p] = true
		p.Transparency = 1 -- éclairs du ciel : visibles seulement par brèves apparitions
	end
end

local function untrack(p: Instance)
	auroras[p :: any] = nil
	arcs[p :: any] = nil
	bolts[p :: any] = nil
end

function Monde9Fx.start()
	for _, p in CollectionService:GetTagged("M9Lod") do
		track(p)
	end
	CollectionService:GetInstanceAddedSignal("M9Lod"):Connect(track)
	CollectionService:GetInstanceRemovedSignal("M9Lod"):Connect(untrack)

	local atm = Lighting:FindFirstChildOfClass("Atmosphere")
	local base = if atm then { density = atm.Density, haze = atm.Haze, color = atm.Color, declin = atm.Decay } else nil

	-- émetteur unique qui suit la caméra (particules en coordonnées du monde)
	local holder = Instance.new("Part")
	holder.Name = "Monde9Ambiance"
	holder.Anchored, holder.CanCollide, holder.CanQuery, holder.CanTouch = true, false, false, false
	holder.Transparency = 1
	holder.Size = Vector3.new(110, 30, 110)
	local em = Instance.new("ParticleEmitter")
	em.Shape = Enum.ParticleEmitterShape.Box
	em.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	em.Rate = 0
	em.SpreadAngle = Vector2.new(180, 180)
	em.RotSpeed = NumberRange.new(-40, 40)
	em.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0.3),
		NumberSequenceKeypoint.new(0.8, 0.4),
		NumberSequenceKeypoint.new(1, 1),
	})
	em.Parent = holder
	holder.Parent = Workspace.CurrentCamera or Workspace

	local current: Fx? = nil
	local nextBolt = os.clock() + 6
	local boltUntil = 0
	local boltPart: MeshPart? = nil

	RunService.RenderStepped:Connect(function()
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local profile = GraphicsProfile.get()
		local reduced = GraphicsProfile.reducedEffects
		local none = GraphicsProfile.sansEffets
		local now = os.clock()
		local z = cam.Focus.Position.Z
		local b, other, w = weights(z)
		local fa: Fx? = if enabled(b) then Monde9Fx.Biomes[b] else nil
		local fb: Fx? = if enabled(other) then Monde9Fx.Biomes[other] else nil

		-- brume : fondu entre le biome courant et son voisin, retour aux valeurs du lieu ailleurs
		if atm and base then
			local function val(f: Fx?): (number, number, Color3)
				if f and f.density then
					return f.density, f.haze or base.haze, f.color or base.color
				end
				return base.density, base.haze, base.color
			end
			local d1, h1, c1 = val(fa)
			local d2, h2, c2 = val(fb)
			local dens = d1 + (d2 - d1) * w
			atm.Density += (dens - atm.Density) * 0.05
			atm.Haze += ((h1 + (h2 - h1) * w) - atm.Haze) * 0.05
			local nuit = Monde9Fx.partNuit(Lighting.ClockTime) * Monde9Fx.Nuit.force
			atm.Color = atm.Color:Lerp(c1:Lerp(c2, w):Lerp(Monde9Fx.Nuit.couleur, nuit), 0.05)
			atm.Decay = atm.Decay:Lerp(base.declin:Lerp(Monde9Fx.Nuit.declin, nuit), 0.05)
		end

		-- particules d'ambiance
		holder.CFrame = CFrame.new(cam.Focus.Position + Vector3.new(0, 8, 0))
		local fx = if w > 0.4 and fb then fb else fa
		if fx and fx.particle and not none then
			local pa = fx.particle
			-- audit F126 : on retient l'effet CHOISI, pas le numéro du biome : à la frontière, l'effet est encore celui du
			-- voisin, et il restait dans tout le biome (marais au lieu de neige dans le royaume glacé)
			if current ~= fx then
				current = fx
				em.Color, em.Texture, em.LightEmission = pa.color, pa.texture, pa.light
				em.Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(0.3, pa.size),
					NumberSequenceKeypoint.new(1, 0),
				})
				em.Acceleration, em.Speed, em.Lifetime = pa.accel, pa.speed, pa.life
			end
			em.Rate = pa.rate * profile.particles * (if reduced then 0.5 else 1)
		else
			em.Rate = 0
			current = nil
		end

		-- aurore : lente respiration et ondulation (figée si effets « Aucun »)
		-- CQ V9 : vue des biomes 4 et 6, l'aurore formait des barres opaques (« code-barres »). Elle s'efface
		-- entièrement hors du biome 5 (fondu sur 50 studs après la frontière) et reste un voile léger dedans.
		-- PROVISOIRE (réglé à l'image).
		local camZ = workspace.CurrentCamera.CFrame.Position.Z
		local z5a = Layout.WildEntranceZ - Layout.BiomeLength * 4
		local z5b = z5a - Layout.BiomeLength
		local outside = math.max(0, camZ - z5a, z5b - camZ)
		local presence = math.clamp(1 - outside / 50, 0, 1)
		for p, info in auroras do
			local base
			if none then
				base = 0.84
			else
				local t = now * 0.35 + info.k * 1.7
				base = 0.8 + 0.08 * (0.5 + 0.5 * math.sin(t))
				p.CFrame = info.cf * CFrame.new(math.sin(t * 0.7) * 3, math.sin(t * 0.5) * 1.5, 0)
			end
			p.Transparency = 1 - (1 - base) * presence
		end

		-- arcs entre conducteurs : palpitation douce
		for p in arcs do
			p.Transparency = if none then 0.35 else 0.15 + 0.35 * (0.5 + 0.5 * math.sin(now * 5 + p.Position.Z * 0.05))
		end

		-- éclairs occasionnels (biome 7 seulement si la caméra s'y trouve ; jamais en effets réduits)
		if boltPart and now > boltUntil then
			boltPart.Transparency = 1
			boltPart = nil
		end
		if not reduced and not none and (b == 7 or other == 7) and enabled(7) and now > nextBolt then
			local list = {}
			for p in bolts do
				table.insert(list, p)
			end
			if #list > 0 then
				boltPart = list[math.random(1, #list)]
				if boltPart then
					boltPart.Transparency = 0.25
				end
				boltUntil = now + 0.12
			end
			nextBolt = now + math.random(50, 110) / 10
		end
	end)
end

return Monde9Fx
