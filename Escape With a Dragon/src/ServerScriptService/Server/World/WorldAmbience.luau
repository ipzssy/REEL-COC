--!strict
-- Relief en Terrain Roblox (collines, crêtes rocheuses, berges) et post-traitement d'éclairage (maquettes 01/02/06).
-- Tout le relief est HORS des zones jouables (parcelles, place, chemin des biomes) : il donne de la profondeur sans
-- gêner les déplacements ni les poursuites. Déterministe (graine fixe) pour que chaque serveur ait la même carte.

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local Layout = require(game.ReplicatedStorage.Shared.Config.Layout)
local FalaiseVillage = require(script.Parent.FalaiseVillage)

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
-- Lot 24 : quatre boules de plus en plus petites faisaient quatre marches, avec un galet d'ardoise posé au sommet. Une boule
-- intermédiaire fond chaque couche dans la suivante et l'ardoise coiffe la couche du haut. Mêmes tirages, dans le même
-- ordre : aucune colline ne change de place.
local function hill(t: Terrain, at: Vector3, radius: number, height: number, rng: Random, rocky: boolean)
	local layers = 4
	local avant: Vector3?, rAvant = nil, 0
	for k = 0, layers - 1 do
		local f = 1 - k / layers
		local r = radius * f
		local y = at.Y + height * (k / layers) - r * 0.55
		local jitter = Vector3.new(rng:NextNumber(-1, 1), 0, rng:NextNumber(-1, 1)) * radius * 0.15
		local c = at + jitter + Vector3.new(0, y - at.Y, 0)
		local matiere = if rocky and k >= 2 then Enum.Material.Rock else Enum.Material.Grass
		if avant then
			t:FillBall(avant:Lerp(c, 0.5), (rAvant + r) / 2, matiere)
		end
		t:FillBall(c, r, matiere)
		avant, rAvant = c, r
	end
	if rocky and avant then
		t:FillBall(avant + Vector3.new(0, rAvant * 0.3, 0), rAvant * 0.86, Enum.Material.Slate)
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
-- sous toute la carte : le relief devient une île. Décor pur : 12 pièces, sans collision, requête, contact ni ombre
-- (la chute est toujours rattrapée par Config/Espace.SeuilChute).
WorldAmbience.NiveauMer = -8 -- dessus de l'eau
function WorldAmbience.mer(parent: Instance)
	local f = Instance.new("Folder")
	f.Name = "Mer"
	for ix = -1, 1 do
		for iz = 0, 3 do -- lot 23 : la mer s'arrêtait à 1 000 studs derrière le dernier biome, un trait net à l'horizon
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

-- F65 : falaise rocheuse entre le village et le biome 1 (forme et explications : World/FalaiseVillage). Écrite point par
-- point dans le Terrain : paroi, ressauts et éboulis, au lieu de boules empilées. À poser APRÈS Monde9.apply, qui efface
-- le relief d'origine du biome 1. Le relief déjà présent (collines des flancs) est conservé : on garde le plus plein.
local MATIERES: { [string]: Enum.Material } = {
	Grass = Enum.Material.Grass,
	Slate = Enum.Material.Slate,
	Rock = Enum.Material.Rock,
}
function WorldAmbience.falaise()
	local t = Workspace.Terrain
	local pas, bloc = 4, 64
	local z0, z1 = Layout.WildEntranceZ - pas, Layout.WildEntranceZ + FalaiseVillage.Avancee
	for _, sens in { -1, 1 } do
		-- restes des crêtes de buildTerrain (dalle de 2 studs et demi-boules) côté village, que Monde9 n'efface pas
		t:FillBlock(
			CFrame.new(sens * 111.5, 46, Layout.WildEntranceZ + 14),
			Vector3.new(47, 108, 32),
			Enum.Material.Air
		)
		for a = 96, FalaiseVillage.Exterieur - 1, bloc do
			local xa, xb = sens * a, sens * (a + bloc)
			local coin = Vector3.new(math.min(xa, xb), -12, z0)
			local region = Region3.new(coin, Vector3.new(math.max(xa, xb), 116, z1))
			local mats, occ = t:ReadVoxels(region, pas)
			local taille = (occ :: any).Size
			for ix = 1, taille.X do
				local x = coin.X + (ix - 0.5) * pas
				for iy = 1, taille.Y do
					local y = coin.Y + (iy - 0.5) * pas
					for iz = 1, taille.Z do
						local d = coin.Z + (iz - 0.5) * pas - Layout.WildEntranceZ
						local o = FalaiseVillage.occupation(x, y, d)
						if o > occ[ix][iy][iz] then
							occ[ix][iy][iz] = o
							mats[ix][iy][iz] = MATIERES[FalaiseVillage.matiere(x, y)]
						end
					end
				end
			end
			t:WriteVoxels(region, pas, mats, occ)
			task.wait() -- un bloc par image : le démarrage du serveur n'est pas figé
		end
	end
end

function WorldAmbience.build(parent: Instance?)
	WorldAmbience.applyLighting()
	WorldAmbience.buildTerrain()
	if parent then
		WorldAmbience.mer(parent)
	end
end

return WorldAmbience
