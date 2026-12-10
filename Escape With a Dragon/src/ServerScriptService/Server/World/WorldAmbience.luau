--!strict
-- Relief en Terrain Roblox (collines, crêtes rocheuses, berges) et post-traitement d'éclairage (maquettes 01/02/06).
-- Tout le relief est HORS des zones jouables (parcelles, place, chemin des biomes) : il donne de la profondeur sans
-- gêner les déplacements ni les poursuites. Déterministe (graine fixe) pour que chaque serveur ait la même carte.

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local Layout = require(game.ReplicatedStorage.Shared.Config.Layout)

local WorldAmbience = {}

local function ensure(className: string, name: string, props: { [string]: any }): Instance
	local inst = Lighting:FindFirstChild(name)
	if not inst then
		inst = Instance.new(className)
		inst.Name = name
		inst.Parent = Lighting
	end
	local i = inst :: any
	for k, v in props do
		i[k] = v
	end
	return inst :: Instance
end

-- Éclairage : ombres nettes (Future), voile atmosphérique bleuté, bloom doux sur le néon des orbes/vortex,
-- couleurs légèrement saturées façon maquette. DayNightService ne touche qu'à ClockTime/Brightness/Ambient.
function WorldAmbience.applyLighting()
	local l = Lighting :: any
	pcall(function()
		l.Technology = Enum.Technology.Future
	end)
	Lighting.GlobalShadows = true
	Lighting.OutdoorAmbient = Color3.fromRGB(120, 120, 140)
	Lighting.EnvironmentDiffuseScale = 0.6
	Lighting.EnvironmentSpecularScale = 0.6
	Lighting.ShadowSoftness = 0.25
	ensure("Atmosphere", "Atmosphere", {
		Density = 0.28,
		Offset = 0.1,
		Color = Color3.fromRGB(190, 215, 255),
		Decay = Color3.fromRGB(120, 140, 200),
		Glare = 0.2,
		Haze = 1.4,
	})
	ensure("BloomEffect", "Bloom", { Intensity = 0.3, Size = 18, Threshold = 2.2 }) -- CQ V4 : effets qui soulignent sans masquer
	ensure("ColorCorrectionEffect", "Couleurs", {
		Saturation = 0.1,
		Contrast = 0.1,
		Brightness = 0.02,
		TintColor = Color3.fromRGB(255, 250, 245),
	})
	ensure("SunRaysEffect", "Rayons", { Intensity = 0.06, Spread = 0.7 })
	ensure("Sky", "Ciel", { CelestialBodiesShown = true, StarCount = 3000 })
end

-- Colline : empilement de boules (herbe dessus, roche au cœur) — silhouettes douces, peu de voxels.
local function hill(t: Terrain, at: Vector3, radius: number, height: number, rng: Random, rocky: boolean)
	local layers = 4
	for k = 0, layers - 1 do
		local f = 1 - k / layers
		local r = radius * f
		local y = at.Y + height * (k / layers) - r * 0.55
		local jitter = Vector3.new(rng:NextNumber(-1, 1), 0, rng:NextNumber(-1, 1)) * radius * 0.15
		t:FillBall(
			at + jitter + Vector3.new(0, y - at.Y, 0),
			r,
			if rocky and k >= 2 then Enum.Material.Rock else Enum.Material.Grass
		)
	end
	if rocky then
		t:FillBall(at + Vector3.new(0, height * 0.9, 0), radius * 0.22, Enum.Material.Slate)
	end
end

local BIOME_MATS: { { top: Enum.Material, core: Enum.Material } } = {
	{ top = Enum.Material.Grass, core = Enum.Material.Rock },
	{ top = Enum.Material.LeafyGrass, core = Enum.Material.Rock },
	{ top = Enum.Material.Sand, core = Enum.Material.Sandstone },
	{ top = Enum.Material.Snow, core = Enum.Material.Glacier },
	{ top = Enum.Material.Mud, core = Enum.Material.Ground },
	{ top = Enum.Material.Basalt, core = Enum.Material.CrackedLava },
	{ top = Enum.Material.Salt, core = Enum.Material.Limestone },
	{ top = Enum.Material.Rock, core = Enum.Material.Slate },
	{ top = Enum.Material.Ice, core = Enum.Material.Glacier },
	{ top = Enum.Material.Asphalt, core = Enum.Material.Basalt },
	{ top = Enum.Material.Pavement, core = Enum.Material.Rock },
	{ top = Enum.Material.Basalt, core = Enum.Material.Slate },
}

function WorldAmbience.buildTerrain()
	local t = Workspace.Terrain
	local rng = Random.new(20261209)
	-- Couronne de collines autour du village (hors parcelles : |x| > 240 ou z > 250)
	local halfX = Layout.VillageSize.X / 2
	local zMax = Layout.WildEntranceZ + Layout.VillageSize.Z
	for i = 0, 15 do
		local z = Layout.WildEntranceZ + 20 + i * (Layout.VillageSize.Z / 15)
		for _, side in { -1, 1 } do
			hill(
				t,
				Vector3.new(side * (halfX + rng:NextNumber(10, 40)), 0, z),
				rng:NextNumber(38, 60),
				rng:NextNumber(30, 70),
				rng,
				i % 3 == 0
			)
		end
	end
	for i = 0, 12 do
		local x = -halfX + i * (Layout.VillageSize.X / 12)
		hill(
			t,
			Vector3.new(x, 0, zMax + rng:NextNumber(10, 40)),
			rng:NextNumber(40, 64),
			rng:NextNumber(30, 80),
			rng,
			i % 4 == 1
		)
	end
	-- Petites buttes entre les bases et la place (jamais sur la parcelle ni sur la place)
	for _, p in
		{ Vector3.new(-90, 0, 120), Vector3.new(90, 0, 120), Vector3.new(-100, 0, -40), Vector3.new(100, 0, -40) }
	do
		hill(t, p, 16, 6, rng, false)
	end
	-- Biomes : crêtes continues de chaque côté (remplacent visuellement les falaises plates)
	for b = 1, Layout.BiomeCount do
		local c = Layout.biomeCenter(b)
		local m = BIOME_MATS[b]
		for _, side in { -1, 1 } do
			local x = side * (Layout.BiomeWidth / 2 + 6)
			for k = 0, 7 do
				local z = c.Z - Layout.BiomeLength / 2 + (k + 0.5) * (Layout.BiomeLength / 8)
				local h = rng:NextNumber(40, 70)
				t:FillBlock(
					CFrame.new(x + side * 10, h / 2 - 2, z),
					Vector3.new(30, h, Layout.BiomeLength / 8 + 4),
					m.core
				)
				t:FillBall(Vector3.new(x + side * 6, h - 4, z + rng:NextNumber(-8, 8)), rng:NextNumber(14, 22), m.top)
				t:FillBall(Vector3.new(x - side * 4, 4, z), rng:NextNumber(9, 14), m.top)
			end
		end
	end
end

function WorldAmbience.build()
	WorldAmbience.applyLighting()
	WorldAmbience.buildTerrain()
end

return WorldAmbience
