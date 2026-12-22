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
	-- Village compact (corrections du propriétaire 2026-12-16) : on efface d'abord tout relief déjà présent sur
	-- l'emprise du village (anciennes buttes à (±100, -40) et (±90, 120) qui tomberaient maintenant sur les
	-- parcelles), puis on repose la couronne de collines HORS des murs. Une colline de rayon r a une emprise au sol
	-- de 0,84 r (boule centrée 0,55 r sous le sol) : son centre est placé à 0,84 r + 4 au-delà du mur, jamais dedans.
	local half = Layout.VillageSize / 2
	local zSud, zNord = Layout.WildEntranceZ, Layout.VillageNorthZ
	t:FillBlock(
		CFrame.new(0, 50, (zSud + zNord) / 2),
		Vector3.new(Layout.VillageSize.X - 2, 140, Layout.VillageSize.Z - 2),
		Enum.Material.Air
	)
	local function hors(r: number): number
		return 0.84 * r + 4 + rng:NextNumber(0, 10)
	end
	local cz, rs = Layout.ColiseeCenter, Layout.ColiseeReserve
	local zColisee = cz.Z + 70 + 12 -- fond de la réserve du Colisée
	-- flancs est / ouest (du sud du village jusqu'au fond de la réserve du Colisée)
	for i = 0, 15 do
		local z = zSud + 10 + i * ((zColisee - zSud) / 15)
		for _, side in { -1, 1 } do
			local r = rng:NextNumber(38, 60)
			hill(t, Vector3.new(side * (half.X + hors(r)), 0, z), r, rng:NextNumber(30, 70), rng, i % 3 == 0)
		end
	end
	-- nord : de part et d'autre de la réserve du Colisée (laissée libre), puis derrière elle
	for i = 0, 12 do
		local x = -half.X + i * (Layout.VillageSize.X / 12)
		local r = rng:NextNumber(40, 64)
		if math.abs(x) - 0.84 * r > rs.X / 2 + 16 then
			hill(t, Vector3.new(x, 0, zNord + hors(r)), r, rng:NextNumber(30, 80), rng, i % 4 == 1)
		end
		hill(t, Vector3.new(x, 0, zColisee + hors(r)), r, rng:NextNumber(30, 80), rng, i % 4 == 1)
	end
	-- Petites buttes entre l'arche et les bases 1 / 2 (hors parcelles, bandes libres et station de vol)
	for _, p in { Vector3.new(-150, 0, -182), Vector3.new(150, 0, -182) } do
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

-- ===== Audit avant lancement =====
-- F55 : vu en vol, le village et les biomes flottaient dans le vide. Une mer calme s'étend maintenant jusqu'à l'horizon,
-- sous toute la carte : le relief devient une île. Décor pur : 9 pièces, sans collision, requête, contact ni ombre
-- (la chute est toujours rattrapée par Config/Espace.SeuilChute).
WorldAmbience.NiveauMer = -8 -- dessus de l'eau
function WorldAmbience.mer(parent: Instance)
	local f = Instance.new("Folder")
	f.Name = "Mer"
	for ix = -1, 1 do
		for iz = 0, 2 do
			local p = Instance.new("Part")
			p.Name = "Mer"
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.CastShadow = false
			p.Size = Vector3.new(2048, 2, 2048)
			p.CFrame = CFrame.new(ix * 2048, WorldAmbience.NiveauMer - 1, 800 - iz * 2048)
			p.Color = Color3.fromRGB(52, 128, 186)
			p.Material = Enum.Material.SmoothPlastic
			p.Reflectance = 0.12
			p.Parent = f
		end
	end
	f.Parent = parent
end

-- F65 : le relief du biome 1 s'arrête net derrière le village ; sa tranche dessinait des rubans verts dans le ciel,
-- au-dessus des bases. Une crête rocheuse la cache. Elle est dans l'emprise du biome 1 : à poser APRÈS Monde9.apply, qui
-- efface le relief d'origine de ce biome. Hors du couloir jouable (|x| > 103).
function WorldAmbience.crete()
	local t = Workspace.Terrain
	local rng = Random.new(20261222)
	for _, sx in { -1, 1 } do
		local ph = rng:NextNumber(0, 6)
		for i = 0, 15 do
			local x = 140 + i * 20
			local h = 112 + 16 * math.sin(i * 0.9 + ph) + 9 * math.sin(i * 2.3 + ph) + rng:NextNumber(-5, 5)
			h -= math.max(0, i - 12) * 10 + (if i == 0 then 22 else 0)
			for k = 0, 6 do
				local f = k / 6
				local r = 31 - 13 * f + rng:NextNumber(-2, 2)
				local mat = if f < 0.25 or f > 0.93
					then Enum.Material.Grass
					elseif rng:NextNumber() < 0.22 then Enum.Material.Slate
					else Enum.Material.Rock
				t:FillBall(
					Vector3.new(
						sx * (x + rng:NextNumber(-4, 4)),
						f * (h - r),
						Layout.WildEntranceZ - 40 + rng:NextNumber(-5, 5) + 6 * f
					),
					r,
					mat
				)
			end
		end
		task.wait()
	end
end

-- F8 : les pitons des nids perchés étaient des cubes empilés. Même place, même hauteur, en vraie roche : pied évasé,
-- taille plus fine, éboulis, chapeau de la matière du biome. À poser APRÈS Monde9.apply (qui efface le relief du biome).
local M = Enum.Material
local PITONS: { { roche: Enum.Material, chapeau: Enum.Material } } = {
	{ roche = M.Rock, chapeau = M.Grass },
	{ roche = M.Slate, chapeau = M.LeafyGrass },
	{ roche = M.Sandstone, chapeau = M.Sand },
	{ roche = M.Basalt, chapeau = M.Mud },
	{ roche = M.Glacier, chapeau = M.Snow },
	{ roche = M.Basalt, chapeau = M.CrackedLava },
	{ roche = M.Slate, chapeau = M.Rock },
	{ roche = M.Slate, chapeau = M.Slate },
	{ roche = M.Limestone, chapeau = M.Salt },
	{ roche = M.Basalt, chapeau = M.Ground },
	{ roche = M.Slate, chapeau = M.Basalt },
	{ roche = M.Basalt, chapeau = M.Slate },
}
function WorldAmbience.piton(pied: Vector3, hauteur: number, index: number)
	local t = Workspace.Terrain
	local m = PITONS[index] or PITONS[1]
	local rng = Random.new(index * 7919)
	for k = 0, 9 do
		local f = k / 9
		t:FillCylinder(
			CFrame.new(pied + Vector3.new(rng:NextNumber(-1.4, 1.4), -2 + f * (hauteur - 1), rng:NextNumber(-1.4, 1.4))),
			5,
			7.2 + 5.5 * (1 - f) ^ 2 + 4 * f ^ 5,
			m.roche
		)
	end
	for k = 1, 6 do
		local a = k / 6 * math.pi * 2 + rng:NextNumber(-0.4, 0.4)
		t:FillBall(
			pied + Vector3.new(math.cos(a) * 9, rng:NextNumber(0, 9), math.sin(a) * 9),
			rng:NextNumber(3.5, 5.5),
			m.roche
		)
	end
	t:FillCylinder(CFrame.new(pied + Vector3.new(0, hauteur - 2, 0)), 3.6, 12, m.chapeau)
end

function WorldAmbience.build(parent: Instance?)
	WorldAmbience.applyLighting()
	WorldAmbience.buildTerrain()
	if parent then
		WorldAmbience.mer(parent)
	end
end

return WorldAmbience
