--!strict
-- Construit la géométrie du PROTOTYPE (village, 4 bases, 12 biomes linéaires).
-- Les formes simples seront remplacées par les maillages Blender (blender/exports) — voir BLENDER_ASSETS.md.
-- Chaque élément porte un nom stable pour que l'échange de modèle soit un simple remplacement.

local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local Build = require(Shared.Util.Build)
local Layout = require(Shared.Config.Layout)
local HabitatsVol = require(Shared.Config.HabitatsVol)
local GameConfig = require(Shared.Config.GameConfig)
local Catalog = require(Shared.Catalog)
local DecorKit = require(Shared.Util.DecorKit)
local CollectionService = game:GetService("CollectionService")
local WorldAmbience = require(script.Parent.WorldAmbience)
local BiomeDressing = require(script.Parent.BiomeDressing)
local Monde9 = require(script.Parent.Monde9)
local Colisee = require(script.Parent.Colisee) -- finalisation : arène
local Sculptures = require(script.Parent.Sculptures) -- V315 : sculptures Blender (repli : pièces)
local rideau = require(script.Parent.Rideau)
local VortexStages = require(Shared.Config.VortexStages)
local Espace = require(Shared.Config.Espace)
local BaseReference = require(Shared.Config.BaseReference)

local WorldBuilder = {}

type BiomeTheme = { ground: Color3, path: Color3, mat: Enum.Material, decor: string, accent: Color3 }
local THEMES: { BiomeTheme } = {
	{
		ground = Color3.fromRGB(110, 205, 90),
		path = Color3.fromRGB(236, 214, 160),
		mat = Enum.Material.Grass,
		decor = "Fleurs",
		accent = Color3.fromRGB(255, 140, 210),
	},
	{
		ground = Color3.fromRGB(80, 160, 82), -- CQ V2 : éclairci
		path = Color3.fromRGB(184, 146, 100),
		mat = Enum.Material.LeafyGrass,
		decor = "Arbres",
		accent = Color3.fromRGB(120, 255, 160),
	},
	{
		ground = Color3.fromRGB(235, 200, 120),
		path = Color3.fromRGB(210, 170, 100),
		mat = Enum.Material.Sand,
		decor = "Cactus",
		accent = Color3.fromRGB(255, 190, 60),
	},
	{
		ground = Color3.fromRGB(100, 134, 86), -- CQ V2 : éclairci
		path = Color3.fromRGB(140, 122, 90),
		mat = Enum.Material.Mud,
		decor = "Champignons",
		accent = Color3.fromRGB(160, 255, 90),
	},
	{
		ground = Color3.fromRGB(220, 240, 255),
		path = Color3.fromRGB(170, 210, 240),
		mat = Enum.Material.Snow,
		decor = "Glace",
		accent = Color3.fromRGB(120, 220, 255),
	},
	{
		ground = Color3.fromRGB(60, 40, 36),
		path = Color3.fromRGB(110, 60, 40),
		mat = Enum.Material.Basalt,
		decor = "Lave",
		accent = Color3.fromRGB(255, 100, 20),
	},
	{
		ground = Color3.fromRGB(58, 52, 96),
		path = Color3.fromRGB(90, 90, 140),
		mat = Enum.Material.Slate,
		decor = "Pylones",
		accent = Color3.fromRGB(255, 240, 80),
	},
	{
		ground = Color3.fromRGB(70, 50, 110),
		path = Color3.fromRGB(120, 100, 170),
		mat = Enum.Material.Rock,
		decor = "Cristaux",
		accent = Color3.fromRGB(200, 120, 255),
	},
	{
		ground = Color3.fromRGB(250, 250, 255),
		path = Color3.fromRGB(255, 230, 150),
		mat = Enum.Material.Marble,
		decor = "Nuages",
		accent = Color3.fromRGB(255, 220, 120),
	},
	{
		ground = Color3.fromRGB(96, 58, 96), -- CQ V2 : éclairci
		path = Color3.fromRGB(138, 78, 112),
		mat = Enum.Material.CrackedLava,
		decor = "Ronces",
		accent = Color3.fromRGB(200, 40, 255),
	},
	{
		ground = Color3.fromRGB(48, 44, 72), -- CQ V2 : éclairci
		path = Color3.fromRGB(92, 84, 136),
		mat = Enum.Material.Glass,
		decor = "Fragments",
		accent = Color3.fromRGB(140, 110, 255),
	},
	{
		ground = Color3.fromRGB(30, 20, 50),
		path = Color3.fromRGB(255, 200, 255),
		mat = Enum.Material.Neon,
		decor = "Etoiles",
		accent = Color3.fromRGB(255, 255, 255),
	},
}
WorldBuilder.Themes = THEMES

export type BaseRefs = {
	index: number,
	model: Model,
	origin: CFrame,
	collector: BasePart,
	sellZone: BasePart,
	panel: BasePart,
	slots: { BasePart },
	incubators: { BasePart },
	rollStations: { BasePart },
	sign: BillboardGui,
}
export type BiomeRefs = { index: number, model: Model, nests: { BasePart } }

WorldBuilder.Bases = {} :: { BaseRefs }
-- Habitats construits par base : GameConfig.Base.MaxProductionSlots, au plus le nombre d'habitats dessinés (8).
local function nbHabitats(): number
	return math.min(GameConfig.Base.MaxProductionSlots, #HabitatsVol.HabitatsBruts)
end
WorldBuilder.Biomes = {} :: { BiomeRefs }
WorldBuilder.Barrier = nil :: BasePart?
WorldBuilder.Village = nil :: Model?
WorldBuilder.Limits = nil :: Instance?

local rng = Random.new(7)

local function decor(parent: Instance, kind: string, at: Vector3, accent: Color3)
	local s = rng:NextNumber(0.8, 1.5)
	if kind == "Arbres" or kind == "Fleurs" then
		Build.part(
			parent,
			"Tronc",
			Vector3.new(2, 10, 2) * s,
			CFrame.new(at + Vector3.new(0, 5 * s, 0)),
			Color3.fromRGB(120, 80, 50),
			Enum.Material.Wood
		)
		Build.shape(
			parent,
			"Feuillage",
			Enum.PartType.Ball,
			Vector3.one * 11 * s,
			CFrame.new(at + Vector3.new(0, 12 * s, 0)),
			if kind == "Fleurs" then accent else Color3.fromRGB(60, 160, 70),
			Enum.Material.Grass
		)
	elseif kind == "Cactus" then
		Build.shape(
			parent,
			"Cactus",
			Enum.PartType.Cylinder,
			Vector3.new(12 * s, 3, 3),
			CFrame.new(at + Vector3.new(0, 6 * s, 0)) * CFrame.Angles(0, 0, math.pi / 2),
			Color3.fromRGB(70, 160, 80),
			Enum.Material.Grass
		)
	elseif kind == "Champignons" then
		Build.shape(
			parent,
			"Pied",
			Enum.PartType.Cylinder,
			Vector3.new(6 * s, 2, 2),
			CFrame.new(at + Vector3.new(0, 3 * s, 0)) * CFrame.Angles(0, 0, math.pi / 2),
			Color3.fromRGB(230, 220, 200),
			Enum.Material.SmoothPlastic
		)
		local cap = Build.shape(
			parent,
			"Chapeau",
			Enum.PartType.Ball,
			Vector3.new(8, 4, 8) * s,
			CFrame.new(at + Vector3.new(0, 6 * s, 0)),
			accent,
			Enum.Material.Neon
		)
		Build.light(cap, accent, 14, 1)
	elseif kind == "Glace" or kind == "Cristaux" or kind == "Fragments" or kind == "Pylones" then
		local c = Build.part(
			parent,
			"Cristal",
			Vector3.new(3, 12, 3) * s,
			CFrame.new(at + Vector3.new(0, 6 * s, 0))
				* CFrame.Angles(rng:NextNumber(-0.3, 0.3), rng:NextNumber(0, 6), rng:NextNumber(-0.3, 0.3)),
			accent,
			if kind == "Pylones" then Enum.Material.Metal else Enum.Material.Glass
		)
		c.Transparency = if kind == "Pylones" then 0 else 0.2
		Build.light(c, accent, 16, 1.2)
	elseif kind == "Lave" then
		Build.part(
			parent,
			"Coulee",
			Vector3.new(14, 0.4, 8) * s,
			CFrame.new(at + Vector3.new(0, 0.3, 0)),
			accent,
			Enum.Material.Neon
		)
		Build.shape(
			parent,
			"Roche",
			Enum.PartType.Ball,
			Vector3.one * 7 * s,
			-- CQ phase 1 : décalée VERS L'EXTÉRIEUR du chemin (avant : toujours +X, donc vers le chemin côté gauche ;
			-- Biome06.Roche en x = -38,6 bloquait un joueur qui coupait en diagonale)
			CFrame.new(at + Vector3.new(if at.X < 0 then -6 else 6, 2, 0)),
			Color3.fromRGB(40, 30, 30),
			Enum.Material.Basalt
		)
	elseif kind == "Nuages" then
		Build.shape(
			parent,
			"Nuage",
			Enum.PartType.Ball,
			Vector3.new(16, 7, 12) * s,
			CFrame.new(at + Vector3.new(0, 3, 0)),
			Color3.new(1, 1, 1),
			Enum.Material.SmoothPlastic
		)
	else
		Build.part(
			parent,
			"Monolithe",
			Vector3.new(3, 14, 3) * s,
			CFrame.new(at + Vector3.new(0, 7 * s, 0)),
			accent,
			Enum.Material.Neon
		)
	end
end

-- ===== Décor fidèle aux maquettes 02/06 (primitives en attendant les maillages Blender) =====
local PAL = {
	Cobble = Color3.fromRGB(150, 140, 175), -- pavés gris-violet
	CobbleDark = Color3.fromRGB(110, 100, 140),
	Gold = Color3.fromRGB(255, 196, 60),
	Banner = Color3.fromRGB(165, 90, 235), -- CQ V4 : plus clair (paraissait noir à contre-jour)
	Blossom = Color3.fromRGB(255, 170, 215),
	BlossomDeep = Color3.fromRGB(240, 120, 190),
	Bark = Color3.fromRGB(110, 70, 60),
	Water = Color3.fromRGB(110, 210, 255),
	Fence = Color3.fromRGB(235, 225, 205),
}
WorldBuilder.Palette = PAL

local function cherryTree(parent: Instance, at: Vector3, s: number)
	Build.part(
		parent,
		"Tronc",
		Vector3.new(2.2, 11, 2.2) * s,
		CFrame.new(at + Vector3.new(0, 5.5 * s, 0)),
		PAL.Bark,
		Enum.Material.Wood
	)
	for k, off in { Vector3.new(0, 13, 0), Vector3.new(4, 11, 2), Vector3.new(-4, 11.5, -2), Vector3.new(1, 15, -3) } do
		Build.shape(
			parent,
			"Fleurs",
			Enum.PartType.Ball,
			Vector3.one * (if k == 1 then 11 else 7.5) * s,
			CFrame.new(at + off * s),
			if k % 2 == 0 then PAL.BlossomDeep else PAL.Blossom,
			Enum.Material.Grass
		)
	end
end

local function lantern(parent: Instance, at: Vector3)
	Build.part(
		parent,
		"LanternePoteau",
		Vector3.new(0.8, 10, 0.8),
		CFrame.new(at + Vector3.new(0, 5, 0)),
		Color3.fromRGB(60, 45, 80),
		Enum.Material.Metal
	)
	local lamp = Build.part(
		parent,
		"Lanterne",
		Vector3.new(2.2, 2.6, 2.2),
		CFrame.new(at + Vector3.new(0, 10.8, 0)),
		PAL.Gold,
		Enum.Material.Neon
	)
	Build.light(lamp, Color3.fromRGB(255, 200, 110), 18, 1.2)
end

local function banner(parent: Instance, at: Vector3, yaw: number)
	local cf = CFrame.new(at) * CFrame.Angles(0, yaw, 0)
	Build.part(
		parent,
		"BannierePoteau",
		Vector3.new(0.8, 18, 0.8),
		cf * CFrame.new(0, 9, 0),
		PAL.Gold,
		Enum.Material.Metal
	)
	Build.part(
		parent,
		"Banniere",
		Vector3.new(5, 9, 0.3),
		cf * CFrame.new(2.9, 12.5, 0),
		PAL.Banner,
		Enum.Material.Fabric
	)
	Build.part(
		parent,
		"BanniereLiseré",
		Vector3.new(5, 0.6, 0.4),
		cf * CFrame.new(2.9, 8.2, 0),
		PAL.Gold,
		Enum.Material.Metal
	)
end

-- Statue de dragon dorée stylisée (maquette 02) au-dessus de la fontaine
-- CQ V4 : statue = vrai modèle de dragon (wyverne Blender) en or patiné, ailes déployées, sur un socle de marbre.
-- Repli sur l'assemblage de primitives si les assets ne sont pas installés.
local function modelStatue(parent: Instance, at: Vector3): boolean
	local assets = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
	local src = assets and assets:FindFirstChild("Dragon_Wyverne")
	if not src or not src:IsA("Model") then
		return false
	end
	local m = Build.make("Model", { Name = "StatueDragon", Parent = parent }) :: Model
	Build.part(
		m,
		"Socle",
		Vector3.new(12, 6, 12),
		CFrame.new(at + Vector3.new(0, 3, 0)),
		PAL.CobbleDark,
		Enum.Material.Marble
	)
	Build.part(
		m,
		"SocleLisere",
		Vector3.new(12.4, 0.6, 12.4),
		CFrame.new(at + Vector3.new(0, 6.1, 0)),
		PAL.Gold,
		Enum.Material.Foil
	)
	local d = src:Clone()
	d.Name = "Dragon"
	local _, size = d:GetBoundingBox()
	d:ScaleTo(d:GetScale() * 26 / math.max(size.X, size.Z))
	for _, x in d:GetDescendants() do
		if x:IsA("SurfaceAppearance") then
			x:Destroy() -- la texture teintée devenait presque noire : métal doré uni, formes lisibles
		elseif x:IsA("BasePart") then
			x.Color = Color3.fromRGB(232, 180, 80)
			x.Material = Enum.Material.Metal
			x.Anchored = true
			x.CanCollide = false
			x.CanQuery = false
			x.CanTouch = false
			if x.Name == "Neon" then
				x.Color = Color3.fromRGB(140, 220, 255)
			end
		end
	end
	local _, s2 = d:GetBoundingBox()
	d:PivotTo(CFrame.new(at + Vector3.new(0, 6.4, 0)) * CFrame.Angles(0, math.pi, 0))
	-- recale le bas du modèle sur le socle
	local cf2 = d:GetBoundingBox()
	d:PivotTo(d:GetPivot() + Vector3.new(0, (at.Y + 6.4) - (cf2.Position.Y - s2.Y / 2), 0))
	d.Parent = m
	local crystal = Build.part(
		m,
		"Cristal",
		Vector3.new(3, 6, 3),
		CFrame.new(at + Vector3.new(0, 6.4 + s2.Y + 5, 0)) * CFrame.Angles(0, math.rad(45), math.rad(10)),
		Color3.fromRGB(140, 220, 255),
		Enum.Material.Glass,
		{ Transparency = 0.15 }
	)
	Build.light(crystal, Color3.fromRGB(140, 220, 255), 30, 1.2)
	return true
end

local function dragonStatue(parent: Instance, at: Vector3)
	if modelStatue(parent, at) then
		return
	end
	local m = Build.make("Model", { Name = "StatueDragon", Parent = parent }) :: Model
	local gold, mat = PAL.Gold, Enum.Material.Foil
	Build.part(
		m,
		"Socle",
		Vector3.new(10, 6, 10),
		CFrame.new(at + Vector3.new(0, 3, 0)),
		PAL.CobbleDark,
		Enum.Material.Marble
	)
	Build.shape(
		m,
		"Corps",
		Enum.PartType.Ball,
		Vector3.new(7, 8, 10),
		CFrame.new(at + Vector3.new(0, 11, 0)),
		gold,
		mat
	)
	Build.part(
		m,
		"Cou",
		Vector3.new(3, 8, 3),
		CFrame.new(at + Vector3.new(0, 16, -3)) * CFrame.Angles(math.rad(-25), 0, 0),
		gold,
		mat
	)
	Build.shape(
		m,
		"Tete",
		Enum.PartType.Ball,
		Vector3.new(4, 4, 6),
		CFrame.new(at + Vector3.new(0, 20.5, -6)),
		gold,
		mat
	)
	for side = -1, 1, 2 do
		Build.part(
			m,
			"Corne",
			Vector3.new(0.8, 0.8, 4),
			CFrame.new(at + Vector3.new(side * 1.4, 22.5, -4)) * CFrame.Angles(math.rad(30), 0, 0),
			gold,
			mat
		)
		Build.part(
			m,
			"Aile",
			Vector3.new(12, 0.6, 8),
			CFrame.new(at + Vector3.new(side * 8, 16, 1)) * CFrame.Angles(0, 0, side * math.rad(35)),
			gold,
			mat
		)
	end
	Build.part(
		m,
		"Queue",
		Vector3.new(2, 2, 10),
		CFrame.new(at + Vector3.new(0, 9, 8)) * CFrame.Angles(math.rad(20), 0, 0),
		gold,
		mat
	)
	-- Cristal flottant de la fontaine
	local crystal = Build.part(
		m,
		"Cristal",
		Vector3.new(3, 6, 3),
		CFrame.new(at + Vector3.new(0, 27, -6)) * CFrame.Angles(0, math.rad(45), math.rad(10)),
		Color3.fromRGB(140, 220, 255),
		Enum.Material.Glass,
		{ Transparency = 0.15 }
	)
	Build.light(crystal, Color3.fromRGB(140, 220, 255), 30, 2)
end

-- Îles flottantes + cascades en arrière-plan (hors zone jouable, sans collision)
local ILES_VILLAGE = false -- PROVISOIRE (V253) : îles flottantes d'arrière-plan du village
local function floatingIsland(parent: Instance, at: Vector3, s: number)
	local props = { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
	Build.shape(
		parent,
		"Ile",
		Enum.PartType.Ball,
		Vector3.new(40, 14, 34) * s,
		CFrame.new(at),
		Color3.fromRGB(150, 120, 110),
		Enum.Material.Rock,
		props
	)
	Build.shape(
		parent,
		"IleHerbe",
		Enum.PartType.Cylinder,
		Vector3.new(3, 40, 34) * s,
		CFrame.new(at + Vector3.new(0, 6 * s, 0)) * CFrame.Angles(0, 0, math.pi / 2),
		Color3.fromRGB(120, 210, 110),
		Enum.Material.Grass,
		props
	)
	Build.part(
		parent,
		"Cascade",
		Vector3.new(6 * s, 60 * s, 1),
		CFrame.new(at + Vector3.new(10 * s, -30 * s, -14 * s)),
		PAL.Water,
		Enum.Material.Glass,
		{ Transparency = 0.35, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
	)
end

local function buildVillage(root: Instance)
	local village = Build.make("Model", { Name = "Village", Parent = root }) :: Model
	WorldBuilder.Village = village
	-- Village compact (corrections du propriétaire 2026-12-16) : sol limité au village, place au centre des 4 entrées.
	local center = Layout.VillageCenter - Vector3.new(0, 1, 0)
	local pc = Layout.PlazaCenter
	Build.part(
		village,
		"Sol",
		Layout.VillageSize,
		CFrame.new(center),
		Color3.fromRGB(120, 200, 100),
		Enum.Material.Grass
	)
	Build.shape(
		village,
		"Place",
		Enum.PartType.Cylinder,
		Vector3.new(1, Layout.PlazaRadius * 2, Layout.PlazaRadius * 2),
		CFrame.new(pc + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, math.pi / 2),
		PAL.Cobble,
		Enum.Material.Cobblestone
	)
	-- Fontaine centrale (repère visuel) surmontée de la statue de dragon dorée
	local f = Build.shape(
		village,
		"Fontaine",
		Enum.PartType.Cylinder,
		Vector3.new(4, 18, 18),
		CFrame.new(pc + Vector3.new(0, 2, 0)) * CFrame.Angles(0, 0, math.pi / 2),
		Color3.fromRGB(90, 180, 255),
		Enum.Material.Glass
	)
	f.Transparency = 0.3
	Build.shape(
		village,
		"FontaineBord",
		Enum.PartType.Cylinder,
		Vector3.new(3, 22, 22),
		CFrame.new(pc + Vector3.new(0, 1.5, 0)) * CFrame.Angles(0, 0, math.pi / 2),
		PAL.CobbleDark,
		Enum.Material.Marble
	)
	dragonStatue(village, pc + Vector3.new(0, 4, 0))
	-- Couronne de cerisiers, lanternes et bannières autour de la place (maquette 02)
	local ring = Layout.PlazaRadius + 8
	for i = 0, 11 do
		local a = i / 12 * math.pi * 2
		local p = pc + Vector3.new(math.cos(a) * ring, 0, math.sin(a) * ring)
		local nearPath = math.abs(p.X) < Layout.PathWidth / 2 + 6 and p.Z < pc.Z
		local avenue = math.abs(p.X) < Layout.AvenueHalf + 6 and p.Z > pc.Z
		-- village compact : rien dans la bande libre devant les bases
		if not nearPath and not avenue and not Layout.inBaseArea(p, 5) then
			if i % 2 == 0 then
				cherryTree(village, p, 1.1)
			else
				lantern(village, p)
			end
		end
	end
	for i = 0, 7 do
		local a = (i + 0.5) / 8 * math.pi * 2
		banner(
			village,
			pc + Vector3.new(math.cos(a) * (Layout.PlazaRadius - 2), 0, math.sin(a) * (Layout.PlazaRadius - 2)),
			-a
		)
	end
	-- Cerisiers épars dans le village, hors parcelles, bandes libres, allées, place et réserves (Layout.villageFree).
	-- Village compact : plus dense qu'avant (40 essais sur une surface deux fois plus petite).
	local half = Layout.VillageSize / 2
	for _ = 1, 40 do
		local x = rng:NextNumber(-half.X + 10, half.X - 10)
		local z = rng:NextNumber(Layout.WildEntranceZ + 10, Layout.VillageNorthZ - 10)
		local p = Vector3.new(x, 0, z)
		if Layout.villageFree(p, 7) then
			local s = rng:NextNumber(0.9, 1.4)
			-- audit F65 : rien au pied de la falaise (même tirage : les autres arbres ne bougent pas)
			if math.abs(x) < 90 or z > Layout.WildEntranceZ + 32 then
				cherryTree(village, p, s)
			end
		end
	end
	-- Arrière-plan : îles flottantes et cascades (décor sans collision, hors des murs du village). V253 (2026-12-17) :
	-- retirées (ILES_VILLAGE = false, PROVISOIRE) — vues depuis la place (capture CQ V253), un disque d'herbe posé sur
	-- un caillou et des cascades qui s'arrêtent dans le vide lisaient comme des structures flottantes involontaires.
	-- true les rétablit telles quelles (aucune autre dépendance).
	for i, at in
		{
			Vector3.new(-half.X - 60, 90, pc.Z + 60),
			Vector3.new(half.X + 50, 110, pc.Z - 20),
			Vector3.new(-half.X - 45, 130, Layout.WildEntranceZ + 40),
			Vector3.new(half.X + 60, 80, Layout.VillageNorthZ + 20),
			Vector3.new(0, 150, Layout.VillageNorthZ + 250),
		}
	do
		if ILES_VILLAGE then
			floatingIsland(village, at, 0.9 + (i % 3) * 0.3)
		end
	end
	-- Panneaux de classement (contenu rempli par LeaderboardService, phase 10)
	for i, title in { "Pièces gagnées", "Richesse", "Collection", "Rebirth" } do
		-- Village compact : « avenue des classements » au nord de la place (vers le futur Colisée), deux panneaux de
		-- chaque côté, tournés vers l'axe central (avant : de part et d'autre de la place, à x = ±76).
		-- V312 (2026-12-19, test joueur) : classements au CENTRE EXACT du village, en couronne autour de la fontaine et
		-- de la statue dorée, tournés vers elle. Angles ±18,5° de l'est et de l'ouest : l'axe nord (arène), l'axe sud
		-- (zones sauvages) et les quatre allées diagonales des bases restent libres.
		local ang =
			math.rad(if i <= 2 then 180 + (if i == 1 then -18.5 else 18.5) else (if i == 3 then -18.5 else 18.5))
		local r = 32
		local pos = pc + Vector3.new(math.cos(ang) * r, 14, math.sin(ang) * r)
		local cf = CFrame.lookAt(pos, Vector3.new(pc.X, 14, pc.Z))
		-- podium à trois marches (or, argent, bronze) et trophée, devant chaque panneau
		local pied = CFrame.lookAt(Vector3.new(pos.X, 0, pos.Z), Vector3.new(pc.X, 0, pc.Z)) * CFrame.new(0, 0, -4.5)
		for k, m in
			{
				{ x = 0, h = 3, c = Color3.fromRGB(255, 205, 60) },
				{ x = -3.4, h = 2, c = Color3.fromRGB(205, 210, 220) },
				{ x = 3.4, h = 1.3, c = Color3.fromRGB(205, 130, 70) },
			}
		do
			Build.part(
				village,
				"PodiumMarche",
				Vector3.new(3.2, m.h, 3.2),
				pied * CFrame.new(m.x, m.h / 2, 0),
				Color3.fromRGB(235, 228, 212),
				Enum.Material.Marble
			)
			Build.part(
				village,
				"PodiumRang" .. k,
				Vector3.new(3.3, 0.3, 3.3),
				pied * CFrame.new(m.x, m.h + 0.15, 0),
				m.c,
				Enum.Material.Foil
			)
		end
		local coupe = pied * CFrame.new(0, 3.3, 0)
		Build.part(
			village,
			"TropheePied",
			Vector3.new(0.9, 1.2, 0.9),
			coupe * CFrame.new(0, 0.6, 0),
			Color3.fromRGB(255, 205, 60),
			Enum.Material.Foil
		)
		Build.shape(
			village,
			"TropheeCoupe",
			Enum.PartType.Ball,
			Vector3.new(1.9, 1.7, 1.9),
			coupe * CFrame.new(0, 1.9, 0),
			Color3.fromRGB(255, 205, 60),
			Enum.Material.Foil
		)
		for _, sx in { -1, 1 } do
			Build.part(
				village,
				"TropheeAnse",
				Vector3.new(0.3, 1, 0.3),
				coupe * CFrame.new(sx * 0.95, 2, 0),
				Color3.fromRGB(255, 205, 60),
				Enum.Material.Foil
			)
		end
		-- CQ V4 : panneau lisible = cadre de bois sombre, liseré doré, petit toit, poteaux ; texte sur SurfaceGui
		-- (titre + 5 lignes) rempli par LeaderboardService. Plus de billboard flottant (chevauchements).
		local board = Build.part(
			village,
			"Classement_" .. i,
			Vector3.new(20, 22, 1.2),
			cf,
			Color3.fromRGB(46, 36, 70),
			Enum.Material.Wood
		)
		Build.part(
			village,
			"ClassementCadre",
			Vector3.new(21.6, 23.6, 1),
			cf * CFrame.new(0, 0, 0.3),
			PAL.Bark,
			Enum.Material.Wood
		)
		Build.part(
			village,
			"ClassementLisere",
			Vector3.new(22, 0.5, 1.4),
			cf * CFrame.new(0, 11.9, 0),
			PAL.Gold,
			Enum.Material.Foil
		)
		Build.wedge(
			village,
			"ClassementToit",
			Vector3.new(23, 2.4, 2.2),
			cf * CFrame.new(0, 13.3, -0.6),
			PAL.BlossomDeep,
			Enum.Material.WoodPlanks
		)
		for cote = -1, 1, 2 do
			Build.part(
				village,
				"ClassementPoteau",
				Vector3.new(1.2, 26, 1.2),
				cf * CFrame.new(cote * 10.6, -1, 0.4),
				PAL.Bark,
				Enum.Material.Wood
			)
		end
		local gui = Instance.new("SurfaceGui")
		gui.Name = "Ecran"
		gui.Face = Enum.NormalId.Front
		gui.CanvasSize = Vector2.new(400, 440)
		gui.LightInfluence = 0
		gui.MaxDistance = 260
		gui.Parent = board
		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 6)
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = gui
		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 12)
		pad.Parent = gui
		for row = 0, 5 do
			local label = Instance.new("TextLabel")
			label.Name = if row == 0 then "Titre" else "Ligne" .. row
			label.LayoutOrder = row
			label.Size = UDim2.new(0.92, 0, 0, if row == 0 then 70 else 56)
			label.BackgroundColor3 = if row == 0 then Color3.fromRGB(120, 60, 190) else Color3.fromRGB(30, 24, 50)
			label.BackgroundTransparency = if row == 0 then 0 else 0.15
			label.Font = Enum.Font.FredokaOne
			label.TextScaled = true
			label.TextColor3 = if row == 0
				then Color3.fromRGB(255, 220, 80)
				elseif row == 1 then Color3.fromRGB(255, 215, 90)
				elseif row == 2 then Color3.fromRGB(220, 225, 240)
				elseif row == 3 then Color3.fromRGB(235, 160, 100)
				else Color3.new(1, 1, 1)
			label.Text = if row == 0 then title else ("%d.  —"):format(row)
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0, 12)
			corner.Parent = label
			local stroke = Instance.new("UIStroke")
			stroke.Thickness = 2
			stroke.Color = Color3.fromRGB(20, 10, 40)
			stroke.Parent = label
			label.Parent = gui
		end
		board:SetAttribute("Leaderboard", title)
	end
	-- Chemin vers la zone sauvage (de l'arche au centre de la place)
	local alleeLen = pc.Z - Layout.WildEntranceZ
	Build.part(
		village,
		"Allee",
		Vector3.new(Layout.PathWidth, 0.2, alleeLen),
		CFrame.new(0, 0.05, Layout.WildEntranceZ + alleeLen / 2),
		PAL.Cobble,
		Enum.Material.Cobblestone
	)
	-- Arche + barrière de nuit
	Build.part(
		village,
		"Arche_G",
		Vector3.new(6, 40, 6),
		CFrame.new(-Layout.PathWidth / 2 - 4, 20, Layout.WildEntranceZ),
		Color3.fromRGB(110, 80, 160),
		Enum.Material.Marble
	)
	Build.part(
		village,
		"Arche_D",
		Vector3.new(6, 40, 6),
		CFrame.new(Layout.PathWidth / 2 + 4, 20, Layout.WildEntranceZ),
		Color3.fromRGB(110, 80, 160),
		Enum.Material.Marble
	)
	local top = Build.part(
		village,
		"Arche_Haut",
		Vector3.new(Layout.PathWidth + 20, 6, 8),
		CFrame.new(0, 42, Layout.WildEntranceZ),
		Color3.fromRGB(140, 100, 200),
		Enum.Material.Marble
	)
	top.Color = PAL.Gold
	top.Material = Enum.Material.Foil
	for side = -1, 1, 2 do
		banner(
			village,
			Vector3.new(side * (Layout.PathWidth / 2 + 10), 0, Layout.WildEntranceZ + 6),
			if side < 0 then 0 else math.pi
		)
		lantern(village, Vector3.new(side * (Layout.PathWidth / 2 + 2), 0, Layout.WildEntranceZ + 30))
		lantern(village, Vector3.new(side * (Layout.PathWidth / 2 + 2), 0, Layout.WildEntranceZ + 90))
	end
	Build.billboard(
		top,
		"ZONES SAUVAGES",
		Color3.fromRGB(255, 240, 120),
		UDim2.fromOffset(360, 70),
		Vector3.new(0, 6, 0)
	)
	local barrier = Build.part(
		village,
		"BarriereNuit",
		Vector3.new(Layout.BiomeWidth, 60, 2),
		CFrame.new(0, 30, Layout.WildEntranceZ),
		Color3.fromRGB(120, 80, 255),
		Enum.Material.SmoothPlastic,
		{
			Transparency = 1,
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		}
	)
	rideau(barrier, 46, Color3.fromRGB(120, 80, 255), Color3.fromRGB(110, 200, 255), 0.62, 1)
	WorldBuilder.Barrier = barrier -- DayNightService allume le rideau la nuit
	-- Prairie de réserve du futur Colisée, au nord, derrière le mur du village (rien n'y est posé ; collines
	-- de WorldAmbience écartées). Sol visuel seulement tant que l'arène n'est pas intégrée.
	local cz, rs = Layout.ColiseeCenter, Layout.ColiseeReserve
	local zSud = Layout.VillageNorthZ
	local zNordRes = cz.Z + 70 + 12
	Build.part(
		village,
		"ReserveColisee",
		Vector3.new(math.max(rs.X + 40, Layout.VillageSize.X), 2, zNordRes - zSud),
		CFrame.new(cz.X, -1, (zSud + zNordRes) / 2),
		Color3.fromRGB(120, 200, 100),
		Enum.Material.Grass,
		{ CanCollide = false, CanQuery = false, CanTouch = false }
	)
end

-- ===== Limites invisibles (corrections du propriétaire 2026-12-16 : chutes hors de la carte) =====
-- Murs invisibles jusqu'à Espace.HauteurMurs autour du village, au-dessus des falaises des 12 biomes et au fond du
-- biome 12 : on ne sort plus en sautant, en planant ou en volant. Volumes AJOUTÉS (aucun décor de biome modifié).
-- CanCollide pour les personnages et les montures ; CanQuery coupé : invisibles pour les lancers de rayons du jeu
-- (caméra, sol des gardiens, visée) ; CanTouch coupé.
local function buildLimits(root: Instance)
	local folder = Build.make("Folder", { Name = "Limites", Parent = root })
	local H = Espace.HauteurMurs
	local props = { Transparency = 1, CanQuery = false, CanTouch = false, CastShadow = false }
	local function wall(name: string, size: Vector3, at: Vector3)
		local p = Build.part(folder, name, size, CFrame.new(at), Color3.new(), Enum.Material.SmoothPlastic, props)
		p.CanCollide = true
	end
	local yc = (H - 20) / 2 -- de -20 à H
	local hy = H + 20
	-- village : flancs est / ouest, nord (le tronçon central s'ouvrira vers le Colisée), sud de part et d'autre de
	-- l'entrée du biome 1 (au-delà des falaises du biome 1 : vide avant cette correction)
	local half = Layout.VillageSize / 2
	local vc = Layout.VillageCenter
	local t = 4
	wall("LimiteVillageO", Vector3.new(t, hy, Layout.VillageSize.Z + 2 * t), Vector3.new(-half.X - t / 2, yc, vc.Z))
	wall("LimiteVillageE", Vector3.new(t, hy, Layout.VillageSize.Z + 2 * t), Vector3.new(half.X + t / 2, yc, vc.Z))
	wall(
		"LimiteVillageN",
		Vector3.new(Layout.VillageSize.X + 2 * t, hy, t),
		Vector3.new(0, yc, Layout.VillageNorthZ + t / 2)
	)
	local inner = Layout.BiomeWidth / 2
	local sudLen = half.X - inner
	for _, side in { -1, 1 } do
		wall(
			"LimiteVillageS",
			Vector3.new(sudLen + t, hy, t),
			Vector3.new(side * (inner + sudLen / 2 + t / 2), yc, Layout.WildEntranceZ - t / 2)
		)
	end
	-- biomes : au-dessus et le long des falaises (face intérieure à x = ±100), un tronçon par biome (taille < 2048)
	for i = 1, Layout.BiomeCount do
		local c = Layout.biomeCenter(i)
		for _, side in { -1, 1 } do
			wall(
				string.format("LimiteBiome%02d", i),
				Vector3.new(10, hy, Layout.BiomeLength + 2),
				Vector3.new(side * (inner + 5), yc, c.Z)
			)
		end
	end
	-- fond du biome 12 (le mur « FinDuMonde » ne faisait que 80 studs de haut)
	wall("LimiteFin", Vector3.new(Layout.BiomeWidth + 20, hy, 10), Vector3.new(0, yc, Layout.EndZ - 5))
	WorldBuilder.Limits = folder
end

local Palette = PAL

-- ===== Habillage de la base (CQ V4) : allées pavées, massifs, lanternes, cristaux, arbustes =====
-- Tout est décoratif (CanQuery/CanTouch coupés) : la circulation reste libre (allées de 8+ studs).
local function deco(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	mat: Enum.Material,
	props: Build.Props?
): Part
	local p = Build.part(parent, name, size, cf, color, mat, props)
	p.CanQuery = false
	p.CanTouch = false
	return p
end

local function crystalCluster(parent: Instance, cf: CFrame, color: Color3, s: number)
	for k, d in { { 0, 0, 3.2, 0 }, { 1.1, 0.6, 2.2, 20 }, { -1, -0.5, 1.8, -24 }, { 0.3, -1.1, 1.4, 12 } } do
		deco(
			parent,
			"Cristal",
			Vector3.new(0.9, d[3], 0.9) * s,
			cf
				* CFrame.new(d[1] * s, d[3] * s / 2 - 0.2, d[2] * s)
				* CFrame.Angles(math.rad(d[4]), math.rad(45 + k * 30), math.rad(d[4] * 0.5)),
			color,
			Enum.Material.Glass,
			{ Transparency = 0.15, CastShadow = false }
		)
	end
	deco(
		parent,
		"CristalSocle",
		Vector3.new(3.2, 0.6, 3.2) * s,
		cf * CFrame.new(0, 0.1, 0),
		PAL.CobbleDark,
		Enum.Material.Rock
	)
end

local function bush(parent: Instance, at: Vector3, s: number)
	for k, o in { Vector3.new(0, 1.3, 0), Vector3.new(1.2, 1, 0.6), Vector3.new(-1.1, 0.9, -0.5) } do
		Build.shape(
			parent,
			"Buisson",
			Enum.PartType.Ball,
			Vector3.one * (if k == 1 then 3 else 2.2) * s,
			CFrame.new(at + o * s),
			if k == 2 then Color3.fromRGB(70, 150, 80) else Color3.fromRGB(85, 175, 90),
			Enum.Material.LeafyGrass,
			{ CanQuery = false, CanTouch = false }
		)
	end
end

local FLOWER_COLORS = {
	Color3.fromRGB(255, 150, 210),
	Color3.fromRGB(255, 220, 110),
	Color3.fromRGB(170, 140, 255),
	Color3.fromRGB(255, 255, 255),
}

local function flowerBed(parent: Instance, cf: CFrame, len: number)
	deco(
		parent,
		"Massif",
		Vector3.new(3, 0.8, len),
		cf * CFrame.new(0, 0.4, 0),
		Color3.fromRGB(100, 70, 55),
		Enum.Material.Ground
	)
	deco(
		parent,
		"MassifBord",
		Vector3.new(3.6, 0.6, len + 0.6),
		cf * CFrame.new(0, 0.3, 0),
		PAL.Cobble,
		Enum.Material.Cobblestone
	)
	local n = math.floor(len / 1.6)
	for k = 0, n - 1 do
		local z = -len / 2 + 0.8 + k * 1.6
		Build.shape(
			parent,
			"Fleur",
			Enum.PartType.Ball,
			Vector3.one * 0.9,
			cf * CFrame.new((k % 2 - 0.5) * 1.1, 1.1, z),
			FLOWER_COLORS[k % #FLOWER_COLORS + 1],
			Enum.Material.SmoothPlastic,
			{ CanCollide = false, CanQuery = false, CanTouch = false }
		)
	end
end

local function dressBase(model: Model, origin: CFrame)
	local f = Build.make("Folder", { Name = "Habillage", Parent = model })
	local function at(v: Vector3): CFrame
		return origin * CFrame.new(v)
	end
	local pave = Color3.fromRGB(226, 208, 172)
	local edge = Color3.fromRGB(170, 150, 120)
	-- Allée d'entrée (entrée -> stand de vente) et allée transversale (incubateurs <-> stations Roll)
	for _, a in
		{
			{ Vector3.new(-15, 0.42, -50), Vector3.new(9, 0.1, 12) },
			{ Vector3.new(15, 0.42, -50), Vector3.new(9, 0.1, 12) },
			{ Vector3.new(-21, 0.42, -26), Vector3.new(30, 0.1, 7) },
			{ Vector3.new(21, 0.42, -26), Vector3.new(30, 0.1, 7) },
			{ Vector3.new(-42, 0.42, 1), Vector3.new(7, 0.1, 50) },
			{ Vector3.new(42, 0.42, 1), Vector3.new(7, 0.1, 50) },
		} :: { { Vector3 } }
	do
		deco(f, "Allee", a[2], at(a[1]), pave, Enum.Material.Pavement, { CanCollide = false })
		deco(
			f,
			"AlleeBord",
			a[2] + Vector3.new(1, -0.04, 1),
			at(a[1] - Vector3.new(0, 0.03, 0)),
			edge,
			Enum.Material.Cobblestone,
			{ CanCollide = false }
		)
	end
	-- Massifs de fleurs le long des clôtures latérales
	for side = -1, 1, 2 do
		for _, z in { -38, -12, 20 } do -- 2026-12-17 : z = 40 laissé aux habitats d'angle
			flowerBed(f, at(Vector3.new(side * 51, 0.2, z)), 12)
		end
	end
	-- Lanternes (entrée, allée, coins arrière) ; remplacées par le modèle Blender Lanterne via DecorKit
	for _, p in
		{
			Vector3.new(-23.5, 0, -55),
			Vector3.new(23.5, 0, -55),
			Vector3.new(-25.5, 0, -18), -- CQ V5 : hors de l'aire des lézards (46 de large)
			Vector3.new(25.5, 0, -18),
			Vector3.new(-48, 0, 24),
			Vector3.new(48, 0, 24),
			Vector3.new(-51.5, 0, -27), -- derrière la station de fusion
			Vector3.new(48, 0, -24),
		}
	do
		lantern(f, origin:PointToWorldSpace(p))
	end
	-- Cristaux améthyste dans la cour (2026-12-17 : déplacés, l'entonnoir et les coins arrière accueillent les habitats)
	local amethyst = Color3.fromRGB(190, 150, 255)
	for _, p in { Vector3.new(-24, 0.4, 10), Vector3.new(24, 0.4, 12) } do
		crystalCluster(f, at(p), amethyst, 1.1)
	end
	-- Arbustes et petits cerisiers aux coins avant
	for side = -1, 1, 2 do
		bush(f, origin:PointToWorldSpace(Vector3.new(side * 50, 0.4, -50)), 1.2)
		bush(f, origin:PointToWorldSpace(Vector3.new(side * 27, 0.4, -51)), 0.9)
		bush(f, origin:PointToWorldSpace(Vector3.new(side * 50, 0.4, 8)), 1)
		cherryTree(f, origin:PointToWorldSpace(Vector3.new(side * 47, 0.4, -47)), 0.6)
	end
end

-- =====================================================================================================================
-- ===== BASE DE RÉFÉRENCE (contrôle qualité V248 du propriétaire, 2026-12-18 ; Shared/Config/BaseReference) =====
-- « Repenser l'architecture complète… véritables habitats naturels et médiévaux… végétation, relief, chemins, matériaux
-- travaillés… signalétique intégrée au décor ». Forteresse draconique (CONCEPTS/bases_v4) enrichie : terrasse haute,
-- escaliers, talus, rochers moussus, chemins de dalles irrégulières, arbres, lierre, bâtiments à colombages et toits de
-- tuiles, fenêtres éclairées de l'intérieur, enseignes de bois (SurfaceGui) à la place des inscriptions flottantes.
-- Budget (CQ V248, 47,6 images/s mesurées) : pièces ancrées, décor sans collision ni requête ni contact, pas d'ombre
-- pour les petits décors, au plus 12 PointLight par base, aucun ParticleEmitter.
local Cr = Color3.fromRGB
local REF = {
	Pierre = Cr(222, 196, 158), -- grès chaud des remparts
	PierreClaire = Cr(238, 222, 192),
	PierreOmbre = Cr(178, 152, 124),
	PierreSombre = Cr(130, 114, 102),
	Roche = Cr(152, 142, 134),
	RocheSombre = Cr(112, 104, 100),
	Dalle = Cr(214, 198, 172),
	Pave = { Cr(198, 184, 164), Cr(172, 160, 148), Cr(216, 194, 158), Cr(188, 170, 142) },
	Terre = Cr(176, 134, 92),
	TerreClaire = Cr(196, 158, 112),
	Herbe = Cr(112, 186, 76),
	HerbeSombre = Cr(84, 152, 64),
	Feuilles = { Cr(88, 172, 70), Cr(122, 198, 86), Cr(62, 138, 60), Cr(150, 206, 92) },
	Fleuri = { Cr(255, 178, 214), Cr(246, 130, 186), Cr(255, 210, 228) },
	Fleurs = { Cr(255, 92, 110), Cr(255, 206, 72), Cr(176, 132, 255), Cr(255, 255, 255), Cr(255, 146, 60) },
	Bois = Cr(124, 84, 54),
	BoisSombre = Cr(78, 52, 38),
	Planche = Cr(184, 134, 88),
	Enduit = Cr(246, 230, 200),
	Tuile = Cr(204, 78, 54),
	Ardoise = Cr(86, 98, 132),
	Fer = Cr(56, 54, 62),
	Or = Cr(255, 196, 60),
	Vitre = Cr(255, 188, 104),
	Flamme = Cr(255, 140, 50),
	FlammeCoeur = Cr(255, 220, 120),
	Paille = Cr(232, 192, 104),
	Rouge = Cr(200, 44, 52),
	Creme = Cr(250, 232, 190),
	Bleu = Cr(56, 92, 186),
	Eau = Cr(110, 196, 240),
	Lumiere = Cr(255, 186, 110),
	Texte = Cr(255, 230, 160),
	TexteContour = Cr(58, 32, 18),
}
local TERRASSE_Z = 37.4 -- bord avant de la terrasse haute (repère local de base)
local TERRASSE_Y = 2.55 -- dessus de la terrasse haute
local SOL_Y = 0.1 -- dessus du sol de la parcelle (Sol : BaseSize.Y = 1 à y = -0,4)
local ROT_Z = CFrame.Angles(0, 0, math.pi / 2)

-- Finitions communes : décor sans collision, ni requête, ni contact ; pas d'ombre sous 5 studs (V253 : 4 -> 5).
local function rFinir(p: BasePart, collision: boolean?)
	p.CanCollide = collision == true
	p.CanTouch = false
	if collision ~= true then
		p.CanQuery = false
	end
	local s = p.Size
	if math.max(s.X, s.Y, s.Z) < 5 then
		p.CastShadow = false
	end
end

-- V324 corrections : groupes de collision « PorteCrane » (piliers invisibles de l'entrée en crâne) et « Monture »
-- (cavalier et corps de sa monture, MountService) : une monture passe la gueule du crâne sans buter sur un mur invisible.
local GROUPE_PORTE, GROUPE_MONTURE = "PorteCrane", "Monture"
pcall(function() -- (Lune : pas de moteur physique, sans effet)
	local PhysicsService = game:GetService("PhysicsService")
	for _, g in { GROUPE_PORTE, GROUPE_MONTURE } do
		if not PhysicsService:IsCollisionGroupRegistered(g) then
			PhysicsService:RegisterCollisionGroup(g)
		end
	end
	PhysicsService:CollisionGroupSetCollidable(GROUPE_PORTE, GROUPE_MONTURE, false)
end)

local function rPart(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	mat: Enum.Material,
	collision: boolean?
): Part
	local p = Build.part(parent, name, size, cf, color, mat)
	rFinir(p, collision)
	return p
end

local function rBoule(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	mat: Enum.Material,
	collision: boolean?
): Part
	local p = Build.shape(parent, name, Enum.PartType.Ball, size, cf, color, mat)
	rFinir(p, collision)
	return p
end

-- Cylindre VERTICAL (axe = Y de cf).
local function rCyl(
	parent: Instance,
	name: string,
	hauteur: number,
	diametre: number,
	cf: CFrame,
	color: Color3,
	mat: Enum.Material,
	collision: boolean?
): Part
	local p = Build.shape(
		parent,
		name,
		Enum.PartType.Cylinder,
		Vector3.new(hauteur, diametre, diametre),
		cf * ROT_Z,
		color,
		mat
	)
	rFinir(p, collision)
	return p
end

-- Disque tourné vers -Z de cf (oculus, écus ronds).
local function rDisque(
	parent: Instance,
	name: string,
	epaisseur: number,
	diametre: number,
	cf: CFrame,
	color: Color3,
	mat: Enum.Material
): Part
	local p = Build.shape(
		parent,
		name,
		Enum.PartType.Cylinder,
		Vector3.new(epaisseur, diametre, diametre),
		cf * CFrame.Angles(0, math.pi / 2, 0),
		color,
		mat
	)
	rFinir(p, false)
	return p
end

-- Coin (WedgePart) : pente vers -Z, face haute à +Z.
local function rCoin(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	mat: Enum.Material,
	collision: boolean?
): WedgePart
	local w = Build.wedge(parent, name, size, cf, color, mat)
	rFinir(w, collision)
	return w
end

-- Poutre de section carrée tendue entre deux points du monde.
local function rPoutre(
	parent: Instance,
	name: string,
	a: Vector3,
	b: Vector3,
	ep: number,
	color: Color3,
	mat: Enum.Material
): Part
	local len = (b - a).Magnitude
	return rPart(parent, name, Vector3.new(ep, ep, len), CFrame.lookAt((a + b) / 2, b), color, mat)
end

-- Inscription peinte sur une planche (SurfaceGui, lisible mais petite) : remplace les grands textes flottants.
local function rTexte(planche: BasePart, face: Enum.NormalId, texte: string, distance: number?): TextLabel
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Inscription" .. face.Name
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0.35
	gui.MaxDistance = distance or 120 -- V253 : 140 -> 120 (plaques des habitats : 90, nom du propriétaire : 160)
	gui.Parent = planche
	local l = Instance.new("TextLabel")
	l.Name = "Label"
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(0.9, 0.78)
	l.Position = UDim2.fromScale(0.05, 0.11)
	l.Font = Enum.Font.Fantasy
	l.TextScaled = true
	l.TextColor3 = REF.Texte
	l.Text = texte
	local st = Instance.new("UIStroke")
	st.Thickness = 2
	st.Color = REF.TexteContour
	st.Parent = l
	l.Parent = gui
	return l
end

-- Enseigne de bois sculpté : planche + cadre sombre ; inscription à l'avant (-Z de cf) et, si dos, à l'arrière.
local function rEnseigne(
	parent: Instance,
	cf: CFrame,
	texte: string,
	w: number,
	h: number,
	dos: boolean?,
	distance: number?
): (Part, TextLabel, TextLabel?)
	rPart(parent, "EnseigneCadre", Vector3.new(w + 0.45, h + 0.45, 0.2), cf, REF.BoisSombre, Enum.Material.Wood)
	local planche = rPart(parent, "EnseignePlanche", Vector3.new(w, h, 0.32), cf, REF.Planche, Enum.Material.WoodPlanks)
	local avant = rTexte(planche, Enum.NormalId.Front, texte, distance)
	local arriere = if dos then rTexte(planche, Enum.NormalId.Back, texte, distance) else nil
	return planche, avant, arriere
end

-- Panneau planté (poteaux + planche + petite traverse) ; g = point au sol, -Z vers le lecteur.
local function rPanneau(parent: Instance, g: CFrame, texte: string, w: number, h: number): TextLabel
	local yc = 2.5 + h / 2
	if w <= 3.2 then
		rPart(
			parent,
			"PanneauPoteau",
			Vector3.new(0.45, yc + h / 2 + 0.2, 0.45),
			g * CFrame.new(0, (yc + h / 2 + 0.2) / 2, 0.3),
			REF.BoisSombre,
			Enum.Material.Wood
		)
	else
		for _, s in { -1, 1 } do
			rPart(
				parent,
				"PanneauPoteau",
				Vector3.new(0.45, yc + h / 2 + 0.3, 0.45),
				g * CFrame.new(s * (w / 2 - 0.3), (yc + h / 2 + 0.3) / 2, 0.28),
				REF.BoisSombre,
				Enum.Material.Wood
			)
		end
	end
	rPart(
		parent,
		"PanneauChapeau",
		Vector3.new(w + 0.9, 0.32, 0.7),
		g * CFrame.new(0, yc + h / 2 + 0.38, 0.1),
		REF.BoisSombre,
		Enum.Material.Wood
	)
	local _, label = rEnseigne(parent, g * CFrame.new(0, yc, 0), texte, w, h)
	return label
end

-- Toit à deux pans (tuiles) : cf = centre à la hauteur de l'égout, faîtage le long de X de cf. V253 : les deux rives
-- (baguettes d'égout presque invisibles) sont retirées, le faîtage reste.
local function rToit2Pans(
	parent: Instance,
	cf: CFrame,
	w: number,
	d: number,
	h: number,
	color: Color3,
	mat: Enum.Material,
	sansFaitage: boolean?
)
	for _, s in { -1, 1 } do
		local c = cf * CFrame.new(0, h / 2, s * d / 4)
		if s == 1 then
			c *= CFrame.Angles(0, math.pi, 0)
		end
		rCoin(parent, "Toit", Vector3.new(w, h, d / 2), c, color, mat).CastShadow = true
	end
	if sansFaitage then
		return
	end
	rPart(
		parent,
		"Faitage",
		Vector3.new(w + 0.3, 0.45, 0.6),
		cf * CFrame.new(0, h + 0.05, 0),
		REF.BoisSombre,
		Enum.Material.Wood
	)
end

-- Toit conique (pyramide à n pans, épi doré) : cf = centre de la base.
local function rToitCone(parent: Instance, cf: CFrame, a: number, h: number, color: Color3, cotes: number?)
	local n = cotes or 8
	local larg = 2 * a * math.tan(math.pi / n) + 0.08
	for k = 0, n - 1 do
		local c = cf * CFrame.Angles(0, k * 2 * math.pi / n, 0) * CFrame.new(0, h / 2, -a / 2)
		rCoin(parent, "ToitCone", Vector3.new(larg, h, a), c, color, Enum.Material.ClayRoofTiles).CastShadow = true
	end
	rBoule(parent, "Epi", Vector3.one * 0.7, cf * CFrame.new(0, h + 0.25, 0), REF.Or, Enum.Material.Foil)
end

-- Fenêtre à croisillons éclairée de l'intérieur (verre ambré) ; cf : -Z vers l'extérieur.
local function rFenetre(parent: Instance, cf: CFrame, w: number, h: number, simple: boolean?): Part
	rPart(parent, "FenetreCadre", Vector3.new(w + 0.5, h + 0.5, 0.45), cf, REF.BoisSombre, Enum.Material.Wood)
	local vitre = rPart(
		parent,
		"FenetreLueur",
		Vector3.new(w, h, 0.2),
		cf * CFrame.new(0, 0, -0.18),
		REF.Vitre,
		Enum.Material.Neon
	)
	vitre.Transparency = 0.2
	if simple then -- V253 : fenêtres hautes vues de loin (tours d'angle) : cadre et lueur seulement
		return vitre
	end
	rPart(
		parent,
		"Croisillon",
		Vector3.new(0.18, h, 0.14),
		cf * CFrame.new(0, 0, -0.32),
		REF.BoisSombre,
		Enum.Material.Wood
	)
	rPart(
		parent,
		"Appui",
		Vector3.new(w + 0.9, 0.28, 0.6),
		cf * CFrame.new(0, -h / 2 - 0.3, -0.2),
		REF.PierreClaire,
		Enum.Material.Slate
	)
	return vitre
end

-- Mur à colombages (torchis + pans de bois sombres et écharpes) ; cf : centre du mur, -Z = face décorée.
local function rColombage(parent: Instance, cf: CFrame, w: number, h: number)
	rPart(parent, "Torchis", Vector3.new(w, h, 0.7), cf, REF.Enduit, Enum.Material.Plaster, true)
	local z, e = -0.38, 0.45
	local function bois(nom: string, size: Vector3, x: number, y: number)
		rPart(parent, nom, size, cf * CFrame.new(x, y, z), REF.BoisSombre, Enum.Material.Wood)
	end
	bois("Sabliere", Vector3.new(w + 0.1, e, 0.3), 0, -h / 2 + e / 2)
	bois("Sabliere", Vector3.new(w + 0.1, e, 0.3), 0, h / 2 - e / 2)
	for _, x in { -w / 2 + e / 2, w / 2 - e / 2 } do
		bois("Colombe", Vector3.new(e, h, 0.3), x, 0)
	end
	local function echarpe(x1: number, y1: number, x2: number, y2: number)
		rPoutre(
			parent,
			"Echarpe",
			(cf * CFrame.new(x1, y1, z)).Position,
			(cf * CFrame.new(x2, y2, z)).Position,
			0.36,
			REF.BoisSombre,
			Enum.Material.Wood
		)
	end
	if w > 5 then
		bois("Colombe", Vector3.new(e, h, 0.3), 0, 0)
		echarpe(-w / 2 + e, -h / 2 + e, -e, h / 2 - e)
		echarpe(w / 2 - e, -h / 2 + e, e, h / 2 - e)
	else
		echarpe(-w / 2 + e, -h / 2 + e, w / 2 - e, h / 2 - e)
	end
end

-- Lanterne suspendue (chaîne, chapeau, verre ambré ; V253 : le fond est retiré) sous un point d'attache. Renvoie le verre (porte la lumière).
local function rLanterneSuspendue(parent: Instance, cfHaut: CFrame, chaine: number): Part
	if chaine >= 0.5 then -- V253 : chaînes de moins d'un demi-stud omises (invisibles)
		rPart(
			parent,
			"Chaine",
			Vector3.new(0.12, chaine, 0.12),
			cfHaut * CFrame.new(0, -chaine / 2, 0),
			REF.Fer,
			Enum.Material.Metal
		)
	end
	rPart(
		parent,
		"LanterneChapeau",
		Vector3.new(1.05, 0.3, 1.05),
		cfHaut * CFrame.new(0, -chaine - 0.15, 0),
		REF.Fer,
		Enum.Material.Metal
	)
	local verre = rPart(
		parent,
		"LanterneLueur",
		Vector3.new(0.72, 0.95, 0.72),
		cfHaut * CFrame.new(0, -chaine - 0.78, 0),
		REF.Vitre,
		Enum.Material.Neon
	)
	verre.Transparency = 0.1
	return verre
end

-- Lanterne de bois sur poteau à potence (remplace les lampadaires de métal) ; g = point au sol, potence vers -Z.
local function rLanterne(parent: Instance, g: CFrame): Part
	rPart(parent, "LanternePieu", Vector3.new(0.55, 6.6, 0.55), g * CFrame.new(0, 3.3, 0), REF.Bois, Enum.Material.Wood)
	rPart(
		parent,
		"LanternePotence",
		Vector3.new(0.32, 0.32, 2.1),
		g * CFrame.new(0, 6.3, -0.85),
		REF.BoisSombre,
		Enum.Material.Wood
	)
	return rLanterneSuspendue(parent, g * CFrame.new(0, 6.15, -1.7), 0)
end

-- Torche murale (support de fer, coupe, flamme) ; cf sur la face du mur, -Z vers l'extérieur.
local function rTorche(parent: Instance, cf: CFrame): Part
	rPart(
		parent,
		"TorcheSupport",
		Vector3.new(0.25, 0.25, 1),
		cf * CFrame.new(0, 0, -0.5),
		REF.Fer,
		Enum.Material.Metal
	)
	rPart(
		parent,
		"TorcheCoupe",
		Vector3.new(0.6, 0.45, 0.6),
		cf * CFrame.new(0, 0.15, -1),
		REF.Fer,
		Enum.Material.Metal
	)
	local f = rPart(
		parent,
		"TorcheFlamme",
		Vector3.new(0.42, 0.85, 0.42),
		cf * CFrame.new(0, 0.75, -1) * CFrame.Angles(0, math.rad(45), 0),
		REF.Flamme,
		Enum.Material.Neon
	)
	f.Transparency = 0.15
	return f
end

-- Brasero de fer sur fût (V253 : un fût au lieu du trépied de 3 barres) ; g = point au sol.
local function rBrasero(parent: Instance, g: CFrame, haut: number): Part
	rCyl(parent, "BraseroPied", haut - 0.2, 0.55, g * CFrame.new(0, (haut - 0.2) / 2, 0), REF.Fer, Enum.Material.Metal)
	rCyl(parent, "BraseroCoupe", 0.6, 1.7, g * CFrame.new(0, haut, 0), REF.Fer, Enum.Material.Metal)
	rCyl(parent, "BraseroBraises", 0.15, 1.3, g * CFrame.new(0, haut + 0.32, 0), REF.Flamme, Enum.Material.Neon)
	local f = rPart(
		parent,
		"BraseroFlamme",
		Vector3.new(0.55, 1.1, 0.55),
		g * CFrame.new(0.15, haut + 0.95, 0) * CFrame.Angles(0, math.rad(45), 0),
		REF.Flamme,
		Enum.Material.Neon
	)
	f.Transparency = 0.15
	return f
end

-- Arbre (tronc en deux tronçons, contreforts, branches, couronne en 5 volumes) ; fleuri = cerisier rose.
local function rArbre(parent: Instance, rng: Random, g: CFrame, s: number, fleuri: boolean)
	local base = g * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0)
	rCyl(parent, "Tronc", 5.2 * s, 1.7 * s, base * CFrame.new(0, 2.5 * s, 0), REF.Bois, Enum.Material.Wood, true)
	local haut = base
		* CFrame.new(0, 4.8 * s, 0)
		* CFrame.Angles(math.rad(rng:NextNumber(5, 11)), 0, math.rad(rng:NextNumber(-6, 6)))
	rCyl(parent, "Tronc", 4.4 * s, 1.25 * s, haut * CFrame.new(0, 2 * s, 0), REF.Bois, Enum.Material.Wood)
	local sommet = (haut * CFrame.new(0, 3.8 * s, 0)).Position -- V253 : branches retirées (cachées par la couronne)
	local teintes = if fleuri then REF.Fleuri else REF.Feuilles
	for k, c in
		{
			{ 0, 1.9, 0, 8.6 },
			{ 2.9, 0.6, 1.1, 6.4 },
			{ -2.8, 0.9, -0.9, 6.6 },
		}
	do
		rBoule(
			parent,
			"Feuillage",
			Vector3.one * c[4] * s * rng:NextNumber(0.9, 1.1),
			CFrame.new(sommet + base:VectorToWorldSpace(Vector3.new(c[1], c[2], c[3]) * s)),
			teintes[(k + rng:NextInteger(0, 3)) % #teintes + 1],
			if fleuri then Enum.Material.Grass else Enum.Material.LeafyGrass
		)
	end
end

-- Buisson (3 volumes) avec quelques fleurs.
local function rBuisson(parent: Instance, rng: Random, g: CFrame, s: number, fleurs: boolean)
	for k, b in { { 0, 1.1, 0, 2.9 }, { 1.3, 0.85, 0.5, 2.2 } } do
		rBoule(
			parent,
			"Buisson",
			Vector3.one * b[4] * s,
			g * CFrame.new(b[1] * s, b[2] * s, b[3] * s),
			REF.Feuilles[k],
			Enum.Material.LeafyGrass
		)
	end
	if fleurs then
		for k = 1, 1 do
			local a = rng:NextNumber(0, math.pi * 2)
			rBoule(
				parent,
				"Fleur",
				Vector3.one * 0.55,
				g * CFrame.new(math.cos(a) * 1.1 * s, 2.1 * s, math.sin(a) * 0.9 * s),
				REF.Fleurs[(k + rng:NextInteger(0, 4)) % #REF.Fleurs + 1],
				Enum.Material.SmoothPlastic
			)
		end
	end
end

-- Touffe d'herbes hautes (2 brins, V253 : 3 -> 2).
local function rTouffe(parent: Instance, rng: Random, g: CFrame, s: number)
	local teintes = { REF.Herbe, REF.HerbeSombre, Cr(160, 206, 96) }
	for k = 0, 1 do
		local hauteur = rng:NextNumber(1.3, 2.2) * s
		local c = g
			* CFrame.Angles(0, k * 2.6 + rng:NextNumber(-0.4, 0.4), 0)
			* CFrame.new(0.25, 0, 0)
			* CFrame.Angles(math.rad(rng:NextNumber(-12, 4)), 0, 0)
			* CFrame.new(0, hauteur / 2, 0)
		rCoin(parent, "HerbeHaute", Vector3.new(0.26, hauteur, 0.95 * s), c, teintes[k + 1], Enum.Material.Grass)
	end
end

-- Rocher (deux blocs) coiffé de mousse.
local function rRocher(parent: Instance, rng: Random, g: CFrame, s: number, mousse: boolean)
	local c = g
		* CFrame.new(0, 0.75 * s, 0)
		* CFrame.Angles(math.rad(rng:NextNumber(-8, 8)), rng:NextNumber(0, 6.28), math.rad(rng:NextNumber(-8, 8)))
	rPart(parent, "Rocher", Vector3.new(3.4, 2.3, 2.8) * s, c, REF.Roche, Enum.Material.Rock, true)
	rPart(
		parent,
		"Rocher",
		Vector3.new(2.2, 1.6, 2) * s,
		c * CFrame.new(1.7 * s, -0.25 * s, 0.9 * s) * CFrame.Angles(0, 0.6, 0.15),
		REF.RocheSombre,
		Enum.Material.Rock,
		true
	)
	if mousse then
		rPart(
			parent,
			"Mousse",
			Vector3.new(2.9, 0.4, 2.3) * s,
			c * CFrame.new(-0.15 * s, 1.15 * s, 0),
			REF.HerbeSombre,
			Enum.Material.LeafyGrass
		)
	end
end

-- Lierre plaqué sur un mur ; cf au centre de la plaque, -Z vers l'extérieur du mur. V253 : 2 plaques (au lieu de 3).
local function rLierre(parent: Instance, rng: Random, cf: CFrame, w: number, h: number)
	rPart(
		parent,
		"Lierre",
		Vector3.new(w, h, 0.22),
		cf * CFrame.new(0, 0, -0.12),
		REF.Feuilles[3],
		Enum.Material.LeafyGrass
	)
	rPart(
		parent,
		"Lierre",
		Vector3.new(w * 0.55, h * 0.55, 0.24),
		cf * CFrame.new(w * 0.3, -h * 0.4, -0.16) * CFrame.Angles(0, 0, rng:NextNumber(-0.3, 0.3)),
		REF.Feuilles[1],
		Enum.Material.LeafyGrass
	)
end

-- Muret de pierres sèches de a à b (repère local de base o), hauteurs irrégulières, mousse sur un bloc sur deux.
local function rMuret(parent: Instance, rng: Random, o: CFrame, a: Vector3, b: Vector3, haut: number)
	local d = b - a
	local n = math.max(1, math.floor(d.Magnitude / 3.2))
	local long = d.Magnitude / n
	for k = 0, n - 1 do
		local p = a + d * ((k + 0.5) / n)
		local hh = haut * rng:NextNumber(0.8, 1.15)
		local cf = o
			* CFrame.lookAt(Vector3.new(p.X, p.Y + hh / 2, p.Z), Vector3.new(b.X, p.Y + hh / 2, b.Z))
			* CFrame.Angles(0, rng:NextNumber(-0.06, 0.06), 0)
		rPart(
			parent,
			"Muret",
			Vector3.new(1.1, hh, long + 0.25),
			cf,
			if k % 2 == 0 then REF.Pierre else REF.PierreOmbre,
			Enum.Material.Cobblestone,
			true
		)
		if k % 3 == 0 then
			rPart(
				parent,
				"MuretMousse",
				Vector3.new(1, 0.25, long * 0.7),
				cf * CFrame.new(0, hh / 2 + 0.1, 0),
				REF.HerbeSombre,
				Enum.Material.LeafyGrass
			)
		end
	end
end

-- Chemin pavé de a à b (local) : une bande de pavés (matériau Cobblestone, teinte variée par chemin) posée sur le sol.
-- V253 (optimisation, 1 484 -> <= 900 pièces) : 1 pièce par chemin au lieu d'une bande de terre + ~10 dalles.
local function rChemin(parent: Instance, rng: Random, o: CFrame, a: Vector3, b: Vector3, w: number, y0: number)
	local d = Vector3.new(b.X - a.X, 0, b.Z - a.Z)
	local len = d.Magnitude
	if len < 1 then
		return
	end
	local mid = Vector3.new((a.X + b.X) / 2, y0, (a.Z + b.Z) / 2)
	local cf = o * CFrame.lookAt(mid, mid + d)
	rPart(
		parent,
		"CheminPave",
		Vector3.new(w + 0.4, 0.26, len + 0.8),
		cf * CFrame.new(0, 0.05, 0),
		REF.Pave[rng:NextInteger(1, #REF.Pave)],
		Enum.Material.Cobblestone,
		true
	)
end

-- Marches de pierre (montée <= 0,75 stud) descendant du lit (sol) vers l'avant jusqu'au niveau bas ; renvoie la
-- distance du pied de l'escalier au centre de l'habitat. Les blocs descendent jusqu'au sol (jamais suspendus).
local function rMarches(parent: Instance, frame: CFrame, sol: number, bas: number, dz0: number, largeur: number): number
	local n = math.max(1, math.ceil((sol - bas) / 0.75))
	local montee = (sol - bas) / n
	for k = 1, n - 1 do
		local top = sol - montee * k
		rPart(
			parent,
			"Marche",
			Vector3.new(largeur, top - SOL_Y + 0.1, 1.6),
			frame * CFrame.new(0, (top + SOL_Y) / 2 - 0.05, -(dz0 + (k - 1) * 1.6 + 0.8)),
			if k % 2 == 0 then REF.PierreOmbre else REF.Pierre,
			Enum.Material.Slate,
			true
		)
	end
	return dz0 + (n - 1) * 1.6
end

-- ===== Évolution visible de la base à chaque Rebirth (CQ V4) =====
-- Paliers cumulés ; la couleur d'accent suit le stade du vortex. Reconstruit à chaque changement d'attribut.
-- Bases compactes (2026-12-18, Config/EchelleBase) : réduit d'un bloc les instances données autour de l'origine de la base
-- (positions, tailles, maillages, particules, lumières : Model:ScaleTo). Les pièces sont construites aux cotes brutes.
local function compacter(instances: { Instance }, origin: CFrame)
	if Layout.Echelle == 1 or #instances == 0 then
		return
	end
	local parents: { [Instance]: Instance? } = {}
	local tmp = Instance.new("Model")
	for _, x in instances do
		parents[x] = x.Parent
		x.Parent = tmp
	end
	tmp.WorldPivot = origin
	tmp:ScaleTo(Layout.Echelle)
	for _, x in instances do
		x.Parent = parents[x]
	end
	tmp:Destroy()
end

local buildEvolutionBrut: (Model, CFrame, number) -> ()
local function buildEvolution(model: Model, origin: CFrame, rebirths: number)
	buildEvolutionBrut(model, origin, rebirths)
	local evo = model:FindFirstChild("Evolution")
	if evo and model:GetAttribute("Compactee") then
		compacter({ evo }, origin) -- reconstruite à un Rebirth, après la réduction de la base
	end
end
function buildEvolutionBrut(model: Model, origin: CFrame, rebirths: number)
	local old = model:FindFirstChild("Evolution")
	if old then
		old:Destroy()
	end
	local function at(v: Vector3): CFrame
		return origin * CFrame.new(v)
	end
	-- CQ V5 : évolution LISIBLE des matériaux à chaque palier (appliquée aussi à 0 pour restaurer).
	-- Palier 0 pavés gris · 1 marbre clair · 3 marbre veiné teinté · 6 marbre poli de la couleur du stade · 9 or.
	local stageCore = VortexStages.forRebirths(math.max(rebirths, 0)).core
	local floorTier = if rebirths >= 9
		then 4
		elseif rebirths >= 6 then 3
		elseif rebirths >= 3 then 2
		elseif rebirths >= 1 then 1
		else 0
	type FloorLook = { floor: Color3, floorMat: Enum.Material, slot: Color3, slotMat: Enum.Material }
	local FLOOR: { [number]: FloorLook } = {
		[0] = {
			floor = Color3.fromRGB(196, 186, 220), -- = pierre de départ de buildBase
			floorMat = Enum.Material.Cobblestone,
			slot = Color3.fromRGB(205, 190, 235),
			slotMat = Enum.Material.Marble,
		},
		[1] = {
			floor = Color3.fromRGB(226, 222, 232),
			floorMat = Enum.Material.Marble,
			slot = Color3.fromRGB(240, 230, 250),
			slotMat = Enum.Material.Marble,
		},
		[2] = {
			floor = Color3.fromRGB(215, 205, 235):Lerp(stageCore, 0.12),
			floorMat = Enum.Material.Marble,
			slot = PAL.Gold:Lerp(Color3.new(1, 1, 1), 0.45),
			slotMat = Enum.Material.Marble,
		},
		[3] = {
			floor = Color3.fromRGB(70, 60, 100):Lerp(stageCore, 0.25),
			floorMat = Enum.Material.Marble,
			slot = stageCore:Lerp(Color3.new(1, 1, 1), 0.35),
			slotMat = Enum.Material.Glass,
		},
		[4] = {
			floor = Color3.fromRGB(60, 45, 90),
			floorMat = Enum.Material.Marble,
			slot = PAL.Gold,
			slotMat = Enum.Material.Foil,
		},
	}
	local look = FLOOR[floorTier]
	-- Base de référence V248 : la cour garde ses pavés de grès chaud au palier 0 (pas de dallage violet)
	local reference = model:GetAttribute("ArchitectureReference") == true
	if reference and floorTier == 0 then
		look = {
			floor = REF.Dalle,
			floorMat = Enum.Material.Cobblestone,
			slot = REF.PierreClaire,
			slotMat = Enum.Material.Cobblestone,
		}
	end
	local dalle = model:FindFirstChild("Dalle")
	if dalle and dalle:IsA("BasePart") then
		dalle.Color = look.floor
		dalle.Material = look.floorMat
	end
	for i = 1, nbHabitats() do
		local hab = model:FindFirstChild("Habitat" .. i)
		local d = hab and hab:FindFirstChild("Dalle" .. i)
		if d and d:IsA("BasePart") then
			d.Color = look.slot
			d.Material = look.slotMat
		end
	end
	if rebirths <= 0 then
		return
	end
	local f = Build.make("Folder", { Name = "Evolution" }) :: Folder
	-- Socles des perchoirs : anneau doré au sol dès le palier 3, lueur du stade dès le palier 6 (plat : ne gêne pas)
	if rebirths >= 3 then
		for i = 1, nbHabitats() do
			local sp = Layout.slotLocalBrut(i)
			local ring = deco(
				f,
				"AnneauSocle",
				Vector3.new(0.3, HabitatsVol.RayonLitBrut * 2 + 2, HabitatsVol.RayonLitBrut * 2 + 2),
				at(Vector3.new(sp.X, 0.05, sp.Z)) * CFrame.Angles(0, 0, math.pi / 2),
				if rebirths >= 6 then stageCore else PAL.Gold,
				if rebirths >= 6 then Enum.Material.Neon else Enum.Material.Foil,
				{ CanCollide = false, CastShadow = false }
			)
			ring.Shape = Enum.PartType.Cylinder
			if rebirths >= 6 then
				ring.Transparency = 0.35
			end
		end
	end
	-- Incubateurs et stations Roll : couronne au sol (palier 2), lueur du stade (palier 5)
	if rebirths >= 2 then
		local spots = {}
		for i = 1, GameConfig.Eggs.MaxIncubators do
			table.insert(spots, Layout.incubatorLocalBrut(i))
		end
		for i = 1, 3 do
			table.insert(spots, Layout.rollLocalBrut(i))
		end
		for _, sp in spots do
			local ring = deco(
				f,
				"CouronneStation",
				Vector3.new(0.25, 8, 8),
				at(Vector3.new(sp.X, 0.55, sp.Z)) * CFrame.Angles(0, 0, math.pi / 2),
				PAL.Gold,
				Enum.Material.Foil,
				{ CanCollide = false, CastShadow = false }
			)
			ring.Shape = Enum.PartType.Cylinder
			if rebirths >= 5 then
				local glow = deco(
					f,
					"LueurStation",
					Vector3.new(0.2, 0.2, 0.2),
					at(Vector3.new(sp.X, 3, sp.Z)),
					stageCore,
					Enum.Material.Neon,
					{ CanCollide = false, Transparency = 1 }
				)
				Build.light(glow, stageCore, 12, 0.7)
			end
		end
	end
	local accent = VortexStages.forRebirths(rebirths).core
	-- Palier 1 : liseré doré autour du dallage + bannières à l'entrée (la base de référence a déjà les siennes)
	local liseres: { { number } } =
		{ { 0, -50.2, 90.6, 0.6 }, { 0, 50.2, 90.6, 0.6 }, { -45.2, 0, 0.6, 100 }, { 45.2, 0, 0.6, 100 } }
	if reference then
		liseres = {}
	end
	for _, e in liseres do
		deco(
			f,
			"LisereOr",
			Vector3.new(e[3], 0.5, e[4]),
			at(Vector3.new(e[1], 0.45, e[2])),
			PAL.Gold,
			Enum.Material.Foil,
			{ CanCollide = false }
		)
	end
	for side = -1, 1, 2 do
		if not reference then
			banner(f, origin:PointToWorldSpace(Vector3.new(side * (Layout.GateHalf + 1.5), 0, -55)), 0)
		end
	end
	-- Palier 2 : cristaux de la couleur du stade autour des perchoirs
	if rebirths >= 2 then
		for _, p in
			{
				Vector3.new(-36.25, 0.4, 26.25),
				Vector3.new(36.25, 0.4, 26.25),
				Vector3.new(-24, 0.4, 12),
				Vector3.new(30, 0.4, 32.5),
			}
		do
			crystalCluster(f, at(p), accent, 1.3)
		end
	end
	-- Palier 4 : couronne de cristaux flottants au-dessus du collecteur (Layout.LocalBrut.Funnel, 2026-12-17)
	if rebirths >= 4 then
		for k = 0, 5 do
			local a = k / 6 * math.pi * 2
			local c = deco(
				f,
				"CristalFlottant",
				Vector3.new(1.2, 3.4, 1.2),
				at(Layout.LocalBrut.Funnel + Vector3.new(math.cos(a) * 14, 8 + (k % 2) * 2, math.sin(a) * 14))
					* CFrame.Angles(0, a, math.rad(15)),
				accent,
				Enum.Material.Glass,
				{ Transparency = 0.1, CanCollide = false, CastShadow = false }
			)
			if k % 2 == 0 then
				Build.light(c, accent, 12, 0.5)
			end
		end
	end
	-- Palier 6 : runes lumineuses le long de l'allée et bannières sur les côtés
	if rebirths >= 6 then
		for k = 0, 5 do
			for side = -1, 1, 2 do
				deco(
					f,
					"Rune",
					Vector3.new(1.4, 0.12, 1.4),
					at(Vector3.new(side * 7.5, 0.3, -50 + k * 6)) * CFrame.Angles(0, math.rad(45), 0),
					accent,
					Enum.Material.Glass,
					{ Transparency = 0.2, CanCollide = false }
				)
			end
		end
		for _, z in { -30, 0, 30 } do
			banner(f, origin:PointToWorldSpace(Vector3.new(-43.5, 0, z)), math.pi / 2)
			banner(f, origin:PointToWorldSpace(Vector3.new(43.5, 0, z)), -math.pi / 2)
		end
	end
	-- Palier 9 : arche monumentale à l'entrée
	if rebirths >= 9 then
		for side = -1, 1, 2 do
			deco(
				f,
				"ArchePilier",
				Vector3.new(3, 22, 3),
				at(Vector3.new(side * (Layout.GateHalf + 1.5), 11, -56)),
				PAL.Cobble,
				Enum.Material.Marble
			)
			crystalCluster(f, at(Vector3.new(side * (Layout.GateHalf + 1.5), 22, -56)), accent, 1.2)
		end
		deco(
			f,
			"ArcheLinteau",
			Vector3.new(2 * Layout.GateHalf + 6, 3, 3.4),
			at(Vector3.new(0, 21, -56)),
			PAL.Cobble,
			Enum.Material.Marble
		)
		for _, y in { 19.4, 22.6 } do
			deco(
				f,
				"ArcheLisere",
				Vector3.new(2 * Layout.GateHalf + 6.2, 0.3, 3.6),
				at(Vector3.new(0, y, -56)),
				PAL.Gold,
				Enum.Material.Foil
			)
		end
	end
	-- bannières aux couleurs du stade (au lieu du violet sombre du village)
	for _, d in f:GetDescendants() do
		if d:IsA("BasePart") and d.Name == "Banniere" then
			d.Color = accent:Lerp(Color3.new(1, 1, 1), 0.15)
		end
	end
	f.Parent = model
end

-- Station de fusion physique (phase 7, CQ) : deux autels, griffes de pierre et cœur de cristal (blender/objets_v7).
-- Le cœur et l'anneau sont animés par chaque client (Controllers/FusionFx). L'interaction ouvre le menu Fusion.
local function buildFusionStation(model: Model, index: number, sansEtiquette: boolean?)
	local cf = Layout.fusionCFrameBrut(index)
	local k = Layout.FusionScale
	local st = Build.make("Model", { Name = "StationFusion", Parent = model }) :: Model
	st:SetAttribute("Base", index)
	local assets = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
	local objets = assets and assets:FindFirstChild("Objets")
	for _, nom in { "Station", "Station_Lueur", "Station_Anneau", "Station_Coeur" } do
		local source = objets and objets:FindFirstChild(nom) :: BasePart?
		if source then
			local p = source:Clone()
			p.Size = (source:GetAttribute("Taille") :: Vector3) * k
			p.CFrame = cf * CFrame.new((source:GetAttribute("Centre") :: Vector3) * k)
			p.Anchored = true
			p.CanCollide = nom == "Station"
			if p.Material == Enum.Material.Neon then
				p.Color = Color3.fromRGB(214, 110, 255)
				p.Transparency = 0.15
			end
			p.Parent = st
		end
	end
	local centre = Build.part(
		st,
		"Interaction",
		Vector3.new(2, 2, 2),
		cf * CFrame.new(0, 3, 3),
		Color3.new(),
		nil,
		{ Transparency = 1, CanCollide = false, CanQuery = false }
	)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "PromptFusion"
	prompt.ActionText = "Fusionner"
	prompt.ObjectText = "Autel de fusion"
	prompt.HoldDuration = 0.2
	prompt.MaxActivationDistance = 15
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute("Base", index)
	prompt.Parent = centre
	if not sansEtiquette then
		local label = Build.billboard(
			centre,
			"FUSION",
			Color3.fromRGB(235, 170, 255),
			UDim2.fromOffset(150, 40),
			Vector3.new(0, 7.5, 0)
		)
		label.MaxDistance = 80
	end
	CollectionService:AddTag(st, "StationFusion")
end

-- ===== Habitats de dragons (2026-12-17, PROVISOIRE ; Shared/Config/HabitatsVol) =====
-- Remplacent les 21 piliers et dalles identiques : au plus 8 habitats variés (nid de roche, nid de racines, alcôve
-- dans le rempart du fond, pic rocheux), à des hauteurs différentes, tous ouverts vers le collecteur. Formes Roblox
-- simples (en attendant le concept final choisi par le propriétaire : Sanctuaire, Forteresse ou Royaume céleste).
-- La pièce de gameplay reste « Perchoir<i> » (invisible, enfant direct de la base : BaseService, Visuals, Tutoriel
-- et StudioTestHook la retrouvent par son nom) ; tout le décor est dans le modèle « Habitat<i> ».
-- Habitat non débloqué : visible mais fermé (grille de fer, lierre, cadenas), sans lumière.
local HAB = {
	Roche = Color3.fromRGB(128, 118, 134),
	RocheSombre = Color3.fromRGB(92, 84, 100),
	Mousse = Color3.fromRGB(96, 146, 72),
	Paille = Color3.fromRGB(214, 178, 98),
	Bois = Color3.fromRGB(112, 76, 52),
	Fer = Color3.fromRGB(60, 58, 66),
	Lierre = Color3.fromRGB(58, 120, 52),
	Toit = Color3.fromRGB(170, 52, 44),
	Flamme = Color3.fromRGB(255, 150, 60),
	Champignon = Color3.fromRGB(120, 230, 255),
}

local function buildHabitat(model: Model, origin: CFrame, i: number): BasePart
	local h = HabitatsVol.habitatBrut(i)
	local col = Layout.LocalBrut.Collector
	local frame = origin * CFrame.lookAt(Vector3.new(h.x, 0, h.z), Vector3.new(col.X, 0, col.Z))
	local hab = Build.make("Model", { Name = "Habitat" .. i, Parent = model }) :: Model
	local verrou = Build.make("Folder", { Name = "Verrou", Parent = hab }) :: Folder
	local sol = h.sol
	local R = HabitatsVol.RayonLitBrut
	local function at(x: number, y: number, z: number): CFrame
		return frame * CFrame.new(x, y, z)
	end
	-- Socle rocheux (hauteur du lit) : blocs empilés et tournés, jamais un pilier régulier
	if sol > 0.6 then
		local s = Build.part(
			hab,
			"Socle",
			Vector3.new(R * 2.3, sol, R * 2.1),
			at(0, sol / 2 - 0.05, 0.4),
			HAB.Roche,
			Enum.Material.Rock
		)
		s.CFrame *= CFrame.Angles(0, math.rad(7 * i), 0)
		for k = 0, 3 do
			local a = math.rad(35 + k * 95 + i * 23)
			local taille = Vector3.new(3.2 + (k % 2) * 1.5, sol * (0.55 + 0.12 * k), 3 + (i % 3))
			deco(
				hab,
				"Rocher",
				taille,
				at(math.cos(a) * (R + 0.6), taille.Y / 2 - 0.1, math.sin(a) * (R + 0.6))
					* CFrame.Angles(math.rad(6 * (k - 1)), a, math.rad(5 * k)),
				if k % 2 == 0 then HAB.Roche else HAB.RocheSombre,
				Enum.Material.Rock
			)
		end
		-- marches de pierre vers l'avant (le propriétaire peut monter caresser son dragon)
		local marches = math.floor(sol / 1.4)
		for k = 1, marches do
			deco(
				hab,
				"Marche",
				Vector3.new(4.5, sol * k / (marches + 1), 2.2),
				at(-R * 0.35, sol * k / (marches + 1) / 2, -R - 1.2 - (marches - k) * 2.1),
				HAB.RocheSombre,
				Enum.Material.Slate
			)
		end
	end
	-- Liseré de pierre sous le lit (teinté à chaque palier de Rebirth : buildEvolution, « Dalle<i> »)
	local lisere = Build.shape(
		hab,
		"Dalle" .. i,
		Enum.PartType.Cylinder,
		Vector3.new(0.45, R * 2 + 0.8, R * 2 + 0.8),
		at(0, sol - 0.2, 0) * CFrame.Angles(0, 0, math.pi / 2),
		Color3.fromRGB(205, 190, 235),
		Enum.Material.Marble
	)
	lisere.CanQuery = false
	-- Lit : paille (nids) ou mousse (racines), légèrement creusé
	Build.shape(
		hab,
		"Lit",
		Enum.PartType.Cylinder,
		Vector3.new(0.4, R * 2 - 0.6, R * 2 - 0.6),
		at(0, sol + 0.05, 0) * CFrame.Angles(0, 0, math.pi / 2),
		if h.forme == "NidRacines" then HAB.Mousse else HAB.Paille,
		if h.forme == "NidRacines" then Enum.Material.Grass else Enum.Material.Sand,
		{ CanQuery = false }
	)
	-- Rebord du nid : branches entrecroisées (nids) ou pierres (alcôves), ouvert à l'avant vers le collecteur
	for k = 0, 9 do
		local a = math.rad(-60 + k * 30) -- de -60° à 210° : l'avant (-Z, a = 270°) reste dégagé
		local cfR = at(math.cos(a) * (R - 0.3), sol + 0.45, math.sin(a) * (R - 0.3))
		if h.forme == "Alcove" then
			deco(
				hab,
				"Pierre",
				Vector3.new(1.5, 1, 1.3),
				cfR * CFrame.Angles(0, a, math.rad(8 * (k % 3))),
				HAB.RocheSombre,
				Enum.Material.Slate
			)
		else
			local b = deco(
				hab,
				"Branche",
				Vector3.new(3.2, 0.55, 0.55),
				cfR * CFrame.Angles(0, -a + math.pi / 2, math.rad(if k % 2 == 0 then 14 else -10)),
				HAB.Bois,
				Enum.Material.Wood
			)
			b.Shape = Enum.PartType.Cylinder
		end
	end
	local lumiere: Part? = nil
	if h.forme == "NidRoche" then
		-- abri de grands rochers derrière le lit + cristaux
		for k = 0, 2 do
			local a = math.rad(55 + k * 35)
			deco(
				hab,
				"Abri",
				Vector3.new(3.6, 6 + k, 3),
				at(math.cos(a) * (R + 0.8), sol + (6 + k) / 2 - 0.4, math.sin(a) * (R + 0.8))
					* CFrame.Angles(math.rad(-8), a, math.rad(6 - k * 6)),
				HAB.Roche,
				Enum.Material.Rock
			)
		end
		crystalCluster(hab, at(R - 0.5, sol, R - 0.8), Color3.fromRGB(190, 150, 255), 0.9)
		lumiere = deco(
			hab,
			"LueurCristal",
			Vector3.one * 0.4,
			at(R - 0.5, sol + 2.5, R - 0.8),
			Color3.new(1, 1, 1),
			Enum.Material.Neon,
			{ Transparency = 1, CanCollide = false }
		)
	elseif h.forme == "NidRacines" then
		-- deux arches de racines au-dessus du lit, mousse, champignons lumineux
		for side = -1, 1, 2 do
			for k = 0, 4 do
				local a = k / 4 * math.pi
				local r = deco(
					hab,
					"Racine",
					Vector3.new(3, 0.9 - k * 0.06, 0.9 - k * 0.06),
					at(side * 1.6 + math.cos(a) * R * 0.85, sol + math.sin(a) * 6, R * 0.35 + side * 0.8)
						* CFrame.Angles(0, 0, a + math.pi / 2)
						* CFrame.Angles(math.rad(side * 10), 0, 0),
					HAB.Bois,
					Enum.Material.Wood
				)
				r.Shape = Enum.PartType.Cylinder
			end
		end
		for k = 0, 2 do
			local x, z = R * (0.9 - k * 0.5), R * 0.9
			deco(
				hab,
				"PiedChampignon",
				Vector3.new(0.4, 1.2 + k * 0.4, 0.4),
				at(x, sol + 0.6 + k * 0.2, z),
				Color3.fromRGB(230, 225, 210),
				Enum.Material.SmoothPlastic
			)
			local c = deco(
				hab,
				"Champignon",
				Vector3.new(1.4, 0.6, 1.4),
				at(x, sol + 1.3 + k * 0.4, z),
				HAB.Champignon,
				Enum.Material.Neon,
				{ Transparency = 0.15, CanCollide = false }
			)
			c.Shape = Enum.PartType.Ball
			if k == 0 then
				lumiere = c
			end
		end
	elseif h.forme == "Alcove" then
		-- alcôve voûtée : mur du fond, joues, toit à deux pans rouge, cornes dorées, écu, braseros
		local H = 10
		deco(
			hab,
			"MurFond",
			Vector3.new(R * 2 + 3, H, 2),
			at(0, sol + H / 2 - 0.2, R + 1),
			PAL.Cobble,
			Enum.Material.Cobblestone
		)
		for side = -1, 1, 2 do
			deco(
				hab,
				"Joue",
				Vector3.new(2, H, R * 2 + 1),
				at(side * (R + 1.5), sol + H / 2 - 0.2, 0.5),
				PAL.Cobble,
				Enum.Material.Cobblestone
			)
			deco(
				hab,
				"Arc",
				Vector3.new(1.6, 2.2, 2.6),
				at(side * (R - 0.3), sol + H - 1.4, -R + 0.2) * CFrame.Angles(0, 0, math.rad(side * -35)),
				PAL.CobbleDark,
				Enum.Material.Cobblestone
			)
			local toit = Build.wedge(
				hab,
				"Toit",
				Vector3.new(R * 2 + 3, 3.4, R + 2.6),
				at(side * (R + 2.6) / 2, sol + H + 1.5, 0.5) * CFrame.Angles(0, -side * math.pi / 2, 0),
				HAB.Toit,
				Enum.Material.Slate
			)
			toit.CanQuery = false
			local corne = Build.wedge(
				hab,
				"Corne",
				Vector3.new(0.6, 3, 1.4),
				at(side * (R + 2.2), sol + H + 1.6, -R - 0.4) * CFrame.Angles(math.rad(-20), 0, math.rad(side * 25)),
				PAL.Gold,
				Enum.Material.Foil
			)
			corne.CanQuery = false
			-- brasero de fer à l'avant
			deco(
				hab,
				"BraseroPied",
				Vector3.new(0.5, 3, 0.5),
				at(side * (R + 0.8), sol + 1.5, -R - 0.9),
				HAB.Fer,
				Enum.Material.Metal
			)
			local coupe = deco(
				hab,
				"Brasero",
				Vector3.new(0.8, 1.6, 1.6),
				at(side * (R + 0.8), sol + 3.1, -R - 0.9) * CFrame.Angles(0, 0, math.pi / 2),
				HAB.Fer,
				Enum.Material.Metal
			)
			coupe.Shape = Enum.PartType.Cylinder
			local fl = deco(
				hab,
				"Flamme",
				Vector3.new(0.9, 1.1, 0.9),
				at(side * (R + 0.8), sol + 4, -R - 0.9) * CFrame.Angles(0, math.rad(45), 0),
				HAB.Flamme,
				Enum.Material.Neon,
				{ Transparency = 0.2, CanCollide = false, CastShadow = false }
			)
			if side == 1 then
				lumiere = fl
			end
		end
		deco(hab, "Ecu", Vector3.new(2.6, 3.2, 0.4), at(0, sol + H * 0.62, R - 0.05), PAL.Gold, Enum.Material.Foil)
		deco(
			hab,
			"EcuCoeur",
			Vector3.new(1.4, 1.8, 0.2),
			at(0, sol + H * 0.62, R - 0.3),
			HAB.Toit,
			Enum.Material.Fabric
		)
	elseif h.forme == "PicRocheux" then
		-- nid au sommet d'un pic : aiguilles de roche autour, bannière
		for k = 0, 2 do
			local a = math.rad(70 + k * 55)
			deco(
				hab,
				"Aiguille",
				Vector3.new(2, 7 - k, 2),
				at(math.cos(a) * (R + 0.2), sol + (7 - k) / 2 - 0.5, math.sin(a) * (R + 0.2))
					* CFrame.Angles(math.rad(-10), a, math.rad(10)),
				HAB.RocheSombre,
				Enum.Material.Rock
			)
		end
		deco(hab, "Hampe", Vector3.new(0.4, 9, 0.4), at(-R + 0.4, sol + 4.5, R - 0.6), HAB.Bois, Enum.Material.Wood)
		deco(
			hab,
			"Banniere",
			Vector3.new(0.15, 3.6, 2.4),
			at(-R + 0.4, sol + 7, R + 0.6),
			PAL.Banner,
			Enum.Material.Fabric,
			{ CanCollide = false }
		)
		crystalCluster(hab, at(R - 1, sol, R - 1), Color3.fromRGB(255, 190, 120), 0.8)
		lumiere = deco(
			hab,
			"LueurCristal",
			Vector3.one * 0.4,
			at(R - 1, sol + 2.2, R - 1),
			Color3.new(1, 1, 1),
			Enum.Material.Neon,
			{ Transparency = 1, CanCollide = false }
		)
	end
	local eclairage = if lumiere then Build.light(lumiere, Color3.fromRGB(255, 190, 120), 14, 0.7) else nil
	-- Fermeture des habitats non débloqués : grille de fer + lierre + cadenas (aucune collision : ne piège personne)
	for k = -2, 2 do
		deco(
			verrou,
			"Barreau",
			Vector3.new(0.3, 5.5, 0.3),
			at(k * 1.8, sol + 2.75, -R + 0.3),
			HAB.Fer,
			Enum.Material.Metal,
			{ CanCollide = false }
		)
	end
	for _, y in { 1.2, 4.6 } do
		deco(
			verrou,
			"Traverse",
			Vector3.new(8, 0.35, 0.35),
			at(0, sol + y, -R + 0.3),
			HAB.Fer,
			Enum.Material.Metal,
			{ CanCollide = false }
		)
	end
	for k = 0, 5 do
		deco(
			verrou,
			"Lierre",
			Vector3.new(1.6 + (k % 2), 0.3, 1.2),
			at(-3.4 + k * 1.35, sol + 5 - (k % 3) * 1.4, -R + 0.15) * CFrame.Angles(math.rad(80), 0, math.rad(k * 25)),
			HAB.Lierre,
			Enum.Material.Grass,
			{ CanCollide = false, CastShadow = false }
		)
	end
	deco(
		verrou,
		"Cadenas",
		Vector3.new(1.1, 1.3, 0.5),
		at(0, sol + 2.6, -R),
		PAL.Gold,
		Enum.Material.Foil,
		{ CanCollide = false }
	)
	-- Pièce de gameplay : le dessus du lit, orientée vers le collecteur (LookVector)
	local slot = Build.part(
		model,
		"Perchoir" .. i,
		Vector3.new(5, 1, 5),
		frame * CFrame.new(0, sol - 0.5, 0),
		Color3.fromRGB(90, 90, 100),
		Enum.Material.Slate,
		{ Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }
	)
	slot:SetAttribute("Slot", i)
	slot:SetAttribute("Habitat", h.forme)
	local function sync()
		local ouvert = slot:GetAttribute("Unlocked") == true
		for _, d in verrou:GetChildren() do
			if d:IsA("BasePart") then
				d.Transparency = if ouvert then 1 else 0
			end
		end
		if eclairage then
			eclairage.Enabled = ouvert
			eclairage:SetAttribute("Actif", ouvert)
		end
	end
	slot:GetAttributeChangedSignal("Unlocked"):Connect(sync)
	sync()
	return slot
end

-- ===== Habitats de la base de référence (V248) : 8 tanières différentes, naturelles ou médiévales =====
-- Positions, hauteurs de lit et sorties de vol INCHANGÉES (Shared/Config/HabitatsVol). Pièce de gameplay identique
-- (« Perchoir<i> », invisible, enfant direct de la base, attributs Slot / Habitat / Unlocked). Décor dans « Habitat<i> »,
-- « Dalle<i> » gardée pour l'évolution de Rebirth. Fermé = planches clouées en croix, cadenas et ronces (sans collision),
-- lumière éteinte. Chaque habitat a une seule PointLight (8 au total).
local STYLES_HABITAT = { "Grotte", "Chene", "Ecurie", "TourNid", "Donjon", "Voute", "Balcon", "Pic" }

-- Trois prismes de cristal (verre) ; renvoie le plus grand (peut porter la lumière de l'habitat).
local function rCristaux(parent: Instance, cf: CFrame, color: Color3, s: number): Part
	local grand: Part? = nil
	for k, d in { { 0, 0, 3, 0 }, { 0.9, 0.5, 2, 18 }, { -0.8, -0.4, 1.6, -22 } } do
		local c = rPart(
			parent,
			"Cristal",
			Vector3.new(0.8, d[3], 0.8) * s,
			cf
				* CFrame.new(d[1] * s, d[3] * s / 2 - 0.15, d[2] * s)
				* CFrame.Angles(math.rad(d[4]), math.rad(45 + k * 30), math.rad(d[4] * 0.5)),
			color,
			Enum.Material.Glass
		)
		c.Transparency = 0.15
		if k == 1 then
			grand = c
		end
	end
	return grand :: Part
end

-- V253 (contrôle qualité V248, retours du propriétaire) : « les dragons doivent rester visibles », « éviter les obstacles
-- qui cachent les créatures et bloquent la caméra ». Règles communes aux 8 habitats (vérifiées hors Studio par
-- tests/basereference.spec.luau) :
--   * rien au-dessus du lit jusqu'à 6 studs (colonne de rayon 4,5) ; plafonds, toits et voûtes supprimés ou reculés
--     derrière le lit ;
--   * rien devant l'ouverture sur 10 studs (sortie horizontale des dragons, largeur 10, jusqu'à 6 studs au-dessus du lit),
--     y compris le décor des AUTRES habitats (l'écurie 3 est sous la sortie de la voûte 6, la tour 4 sous celle du balcon 7,
--     la grotte 1 à côté de celle de l'écurie 3 : leurs éléments hauts sont donc sur le côté opposé) ;
--   * les grands volumes sont derrière ou sur les côtés : ils encadrent le dragon sans le cacher depuis la cour et depuis
--     le point d'apparition.
local function habitatReference(model: Model, origin: CFrame, i: number, rng: Random): (BasePart, Vector3)
	local h = HabitatsVol.habitatBrut(i)
	local col = Layout.LocalBrut.Collector
	local frame = origin * CFrame.lookAt(Vector3.new(h.x, 0, h.z), Vector3.new(col.X, 0, col.Z))
	local hab = Build.make("Model", { Name = "Habitat" .. i, Parent = model }) :: Model
	local verrou = Build.make("Folder", { Name = "Verrou", Parent = hab }) :: Folder
	local sol, R = h.sol, HabitatsVol.RayonLitBrut
	local pied = if h.z >= TERRASSE_Z then TERRASSE_Y else SOL_Y
	local style = STYLES_HABITAT[i] or "Grotte"
	local function at(x: number, y: number, z: number): CFrame
		return frame * CFrame.new(x, y, z)
	end
	local function pt(x: number, y: number, z: number): Vector3
		return frame:PointToWorldSpace(Vector3.new(x, y, z))
	end
	-- Lit commun : liseré de pierre (teinté par buildEvolution), paille, 2 brindilles (arrière, l'avant reste ouvert vers
	-- le collecteur)
	local lisere = Build.shape(
		hab,
		"Dalle" .. i,
		Enum.PartType.Cylinder,
		Vector3.new(0.45, R * 2 + 0.8, R * 2 + 0.8),
		at(0, sol - 0.2, 0) * ROT_Z,
		REF.PierreClaire,
		Enum.Material.Cobblestone
	)
	lisere.CanQuery = false
	lisere.CanTouch = false
	rCyl(hab, "Lit", 0.4, R * 2 - 0.6, at(0, sol + 0.05, 0), REF.Paille, Enum.Material.Sand)
	for k = 0, 1 do
		local a = math.rad(30 + k * 120) -- 30° : arrière droit, 150° : arrière gauche
		local b = Build.shape(
			hab,
			"Brindille",
			Enum.PartType.Cylinder,
			Vector3.new(3.6, 0.55, 0.55),
			at(math.cos(a) * (R - 0.3), sol + 0.4, math.sin(a) * (R - 0.3))
				* CFrame.Angles(0, -a + math.pi / 2, math.rad(if k % 2 == 0 then 12 else -9)),
			REF.Bois,
			Enum.Material.Wood
		)
		rFinir(b, false)
	end
	local lueur: Part? = nil
	local escalier: { dz0: number, largeur: number, bas: number }? = nil
	local plaqueP = Vector3.new(-(R + 0.9), sol, -R * 0.45) -- plaque numérotée : à gauche, hors de la sortie
	local plaqueBas = sol -- pied du piquet (sur l'estrade, le podium ou la tour)
	-- Socle rocheux irrégulier : bloc principal + 3 rochers bas autour (côtés et arrière, jamais l'avant)
	local function socleRoche(materiau: Enum.Material, couleur: Color3)
		local hs = sol - pied
		if hs < 0.3 then
			return
		end
		rCyl(hab, "Socle", hs + 0.1, R * 2 + 0.6, at(0, pied + hs / 2 - 0.05, 0.2), couleur, materiau, true)
		for k = 0, 2 do
			local a = math.rad(20 + k * 70 + rng:NextNumber(-8, 8))
			local t = Vector3.new(3.4 + (k % 2) * 1.2, hs + rng:NextNumber(0.1, 0.45), 2.8 + (k % 2) * 0.6)
			rPart(
				hab,
				"SocleRocher",
				t,
				at(math.cos(a) * (R + 0.9), pied + t.Y / 2 - 0.1, math.sin(a) * (R + 0.9))
					* CFrame.Angles(0, a + rng:NextNumber(-0.3, 0.3), 0),
				if k % 2 == 0 then REF.Roche else REF.PierreOmbre,
				Enum.Material.Rock,
				true
			)
		end
	end

	if style == "Grotte" then
		-- 1. Grotte aux cristaux : dolmen moussu DERRIÈRE le lit (deux pierres levées, linteau, lierre pendant), cristaux
		-- bleus lumineux sur le côté droit. Plus de parois sombres autour du joueur ni de voûte au-dessus du lit.
		-- Côté gauche bas : la sortie de l'écurie 3 passe à côté.
		socleRoche(Enum.Material.Rock, REF.Roche)
		for _, s in { -1, 1 } do
			rPart(
				hab,
				"PierreLevee",
				Vector3.new(2.5, 5.6, 2.3),
				at(s * 3.6, sol + 2.5, R + 1.4) * CFrame.Angles(0, s * 0.12, math.rad(s * 3)),
				REF.Roche,
				Enum.Material.Rock,
				true
			)
		end
		rPart(
			hab,
			"Linteau",
			Vector3.new(10.2, 1.6, 2.9),
			at(0, sol + 5.9, R + 1.4) * CFrame.Angles(0, 0, math.rad(2)),
			REF.PierreOmbre,
			Enum.Material.Rock,
			true
		)
		rPart(
			hab,
			"LinteauMousse",
			Vector3.new(9.6, 0.45, 2.5),
			at(0, sol + 6.9, R + 1.4),
			REF.Herbe,
			Enum.Material.LeafyGrass
		)
		for k, x in { -2.2, 2.4 } do
			rPart(
				hab,
				"LierrePendant",
				Vector3.new(0.9, 1.6 + k * 0.4, 0.3),
				at(x, sol + 4.4 - k * 0.2, R - 0.15),
				REF.Feuilles[k],
				Enum.Material.LeafyGrass
			)
		end
		lueur = rCristaux(hab, at(R + 2.2, pied, 0.8), Cr(120, 226, 255), 1.15)
		rCristaux(hab, at(1.6, sol, R + 0.3), Cr(150, 236, 255), 0.55)
		rTouffe(hab, rng, at(R + 1.3, pied, -R + 0.8), 1)
		rTouffe(hab, rng, at(-(R + 1.1), pied, 1.5), 0.9)
		plaqueBas = pied
		escalier = { dz0 = R + 0.6, largeur = 4.5, bas = SOL_Y }
	elseif style == "Chene" then
		-- 2. Nid dans les racines d'un grand chêne : tronc DERRIÈRE le lit, racines basses qui l'enserrent, couronne haute,
		-- lanterne sur une branche latérale, champignons rouges
		socleRoche(Enum.Material.LeafyGrass, REF.HerbeSombre)
		rCyl(hab, "ChenePied", 3, 6.6, at(0, pied + 1.5, R + 3.4), REF.Bois, Enum.Material.Wood, true)
		rCyl(hab, "CheneTronc", 17, 4.6, at(0, pied + 9.5, R + 3.4), REF.Bois, Enum.Material.Wood, true)
		for _, s in { -1, 1 } do
			rPoutre(
				hab,
				"Racine",
				pt(s * 2.2, pied + 1.3, R + 2.4),
				pt(s * (R + 1.1), pied + 0.7, R * 0.25),
				1.1,
				REF.Bois,
				Enum.Material.Wood
			)
			rPoutre(
				hab,
				"Racine",
				pt(s * (R + 1.1), pied + 0.7, R * 0.25),
				pt(s * (R + 0.4), pied + 0.3, -R * 0.6),
				0.85,
				REF.Bois,
				Enum.Material.Wood
			)
			rPoutre(
				hab,
				"Branche",
				pt(0, pied + 13, R + 3.4),
				pt(s * 4.6, pied + 16.5, R + 2.4),
				1,
				REF.Bois,
				Enum.Material.Wood
			)
		end
		for k, c in
			{
				{ 0, 19.5, R + 4.4, 11.5 },
				{ 4.8, 17.4, R + 3, 9 },
				{ -4.6, 17.8, R + 3.4, 9 },
				{ 1, 21.6, R + 6.4, 8.5 },
			}
		do
			rBoule(
				hab,
				"Feuillage",
				Vector3.one * c[4],
				at(c[1], pied + c[2], c[3]),
				REF.Feuilles[(k % 4) + 1],
				Enum.Material.LeafyGrass
			)
		end
		-- branche basse portant la lanterne, sur le côté (jamais au-dessus du lit)
		rPoutre(
			hab,
			"BrancheBasse",
			pt(-1.6, pied + 9, R + 2.4),
			pt(-R - 1.8, pied + 10.2, R * 0.3),
			0.7,
			REF.Bois,
			Enum.Material.Wood
		)
		lueur = rLanterneSuspendue(hab, at(-R - 1.5, pied + 10, R * 0.3), 1.2)
		for k = 0, 1 do
			local x, z = R * 0.95 - k * 1.1, R + 1.2 + k * 0.6
			rCyl(
				hab,
				"ChampignonPied",
				1 + k * 0.4,
				0.45,
				at(x, pied + 0.5 + k * 0.2, z),
				REF.Creme,
				Enum.Material.SmoothPlastic
			)
			rBoule(
				hab,
				"Champignon",
				Vector3.new(1.5, 0.75, 1.5),
				at(x, pied + 1.1 + k * 0.4, z),
				REF.Rouge,
				Enum.Material.SmoothPlastic
			)
		end
		rBuisson(hab, rng, at(R + 2, pied, -1.2), 0.8, true)
		plaqueBas = pied
		escalier = { dz0 = R + 0.8, largeur = 4, bas = SOL_Y }
	elseif style == "Ecurie" then
		-- 3. Écurie : estrade maçonnée, stalle BASSE à l'arrière (la sortie de la voûte 6 passe juste au-dessus), appentis
		-- à colombages et toit de tuiles sur le CÔTÉ gauche (la sortie du pic 8 passe à droite), foin, fer à cheval doré,
		-- fenêtre, abreuvoir à droite, lanterne pendue au poteau de l'appentis.
		local hs = sol - pied
		rPart(
			hab,
			"Soubassement",
			Vector3.new(R * 2 + 3, hs + 0.1, R * 2 + 2.4),
			at(0, pied + hs / 2 - 0.05, 0.6),
			REF.Pierre,
			Enum.Material.Cobblestone,
			true
		)
		rPart(
			hab,
			"SoubassementCouvre",
			Vector3.new(R * 2 + 3.4, 0.35, R * 2 + 2.8),
			at(0, sol - 0.2, 0.6),
			REF.PierreOmbre,
			Enum.Material.Slate,
			true
		)
		rPart(
			hab,
			"Stalle",
			Vector3.new(R * 2 + 1.6, 1.3, 0.5),
			at(0, sol + 0.65, R + 1.2),
			REF.Planche,
			Enum.Material.WoodPlanks,
			true
		)
		for _, x in { -(R + 0.6), 0, R + 0.6 } do
			rPart(
				hab,
				"StallePoteau",
				Vector3.new(0.5, 1.7, 0.6),
				at(x, sol + 0.85, R + 1.2),
				REF.BoisSombre,
				Enum.Material.Wood
			)
		end
		-- appentis latéral (x de -(R + 1,3) à -(R + 6,7))
		local xs = -(R + 4)
		rPart(
			hab,
			"AppentisSol",
			Vector3.new(5.6, hs + 0.1, 8),
			at(xs, pied + hs / 2 - 0.05, 1.8),
			REF.PierreOmbre,
			Enum.Material.Cobblestone,
			true
		)
		rColombage(hab, at(xs, sol + 3.6, R + 1.6), 5.4, 7.2)
		for _, dx in { -2.4, 2.4 } do
			rPart(
				hab,
				"AppentisPoteau",
				Vector3.new(0.6, 7, 0.6),
				at(xs + dx, sol + 3.5, -1.8),
				REF.BoisSombre,
				Enum.Material.Wood
			)
		end
		rCoin(
			hab,
			"Appentis",
			Vector3.new(6.4, 1.8, 8.4),
			at(xs, sol + 7.9, 1.8),
			REF.Tuile,
			Enum.Material.ClayRoofTiles
		).CastShadow =
			true
		rFenetre(hab, at(xs, sol + 4.6, R + 1.15), 1.5, 1.3)
		rPart(
			hab,
			"FerACheval",
			Vector3.new(0.9, 1, 0.15),
			at(xs + 1.9, sol + 5.8, R + 1.15),
			REF.Or,
			Enum.Material.Foil
		)
		rPart(
			hab,
			"Foin",
			Vector3.new(2.6, 1.4, 1.8),
			at(xs - 0.3, sol + 0.75, 3) * CFrame.Angles(0, 0.3, 0),
			REF.Paille,
			Enum.Material.Sand
		)
		rPart(
			hab,
			"Foin",
			Vector3.new(2.2, 1.3, 1.6),
			at(xs - 0.6, sol + 2.05, 3.2) * CFrame.Angles(0, -0.2, 0),
			REF.Paille,
			Enum.Material.Sand
		)
		rPart(
			hab,
			"Abreuvoir",
			Vector3.new(1.2, 0.9, 3),
			at(R + 0.9, sol + 0.45, -0.8),
			REF.Planche,
			Enum.Material.WoodPlanks
		)
		local eau = rPart(
			hab,
			"AbreuvoirEau",
			Vector3.new(0.9, 0.12, 2.7),
			at(R + 0.9, sol + 0.86, -0.8),
			REF.Eau,
			Enum.Material.Glass
		)
		eau.Transparency = 0.3
		-- lanterne pendue au poteau avant de l'appentis (hors des sorties des habitats 3, 6 et 8)
		lueur = rLanterneSuspendue(hab, at(xs + 2.4, sol + 6.4, -2.5), 0.4)
		rPart(
			hab,
			"Potence",
			Vector3.new(0.3, 0.3, 1),
			at(xs + 2.4, sol + 6.55, -2.2),
			REF.BoisSombre,
			Enum.Material.Wood
		)
		plaqueP = Vector3.new(R + 0.9, sol, -R * 0.45 + 1.6)
		escalier = { dz0 = R + 0.6, largeur = 4, bas = SOL_Y }
	elseif style == "TourNid" then
		-- 4. Tour-nid : tour ronde basse, couronne de merlons bas à l'arrière (la sortie du balcon 7 passe au-dessus),
		-- échauguette à toit conique et fanion sur le CÔTÉ gauche, brasero à l'avant gauche, lierre
		local hs = sol - pied
		rCyl(hab, "Tour", hs + 0.05, R * 2 + 2.4, at(0, pied + hs / 2, 0), REF.Pierre, Enum.Material.Cobblestone, true)
		rCyl(hab, "TourCouvre", 0.45, R * 2 + 3, at(0, sol - 0.2, 0), REF.PierreOmbre, Enum.Material.Slate, true)
		for k = 0, 4 do
			local a = math.rad(15 + k * 37.5)
			rPart(
				hab,
				"Merlon",
				Vector3.new(1.7, 1.2, 1.1),
				at(math.cos(a) * (R + 0.9), sol + 0.55, math.sin(a) * (R + 0.9)) * CFrame.Angles(0, -a + math.pi / 2, 0),
				REF.Pierre,
				Enum.Material.Cobblestone,
				true
			)
		end
		local xe, ze = -(R + 2.6), 1.2
		local he = sol - pied + 6.5
		rCyl(hab, "Echauguette", he, 3.4, at(xe, pied + he / 2, ze), REF.PierreClaire, Enum.Material.Cobblestone, true)
		rCyl(hab, "EchauguetteCorniche", 0.5, 4, at(xe, pied + he, ze), REF.PierreOmbre, Enum.Material.Slate)
		rToitCone(hab, at(xe, pied + he + 0.2, ze), 2, 3.6, REF.Ardoise, 6)
		local m = rPart(
			hab,
			"Meurtriere",
			Vector3.new(0.35, 1.3, 0.2),
			at(xe + 0.9, sol + 3.6, ze - 1.4) * CFrame.Angles(0, math.rad(32), 0),
			REF.Vitre,
			Enum.Material.Neon
		)
		m.Transparency = 0.2
		rPart(
			hab,
			"Fanion",
			Vector3.new(0.12, 1.2, 2.2),
			at(xe, pied + he + 5.6, ze + 1.1),
			REF.Bleu,
			Enum.Material.Fabric
		)
		rPart(
			hab,
			"FanionHampe",
			Vector3.new(0.25, 2.4, 0.25),
			at(xe, pied + he + 5.4, ze),
			REF.BoisSombre,
			Enum.Material.Wood
		)
		lueur = rBrasero(hab, at(-(R + 1.7), sol, -2.6), 2.2)
		local a = math.rad(300)
		local p = Vector3.new(math.cos(a) * (R + 1.25), pied + hs * 0.55, math.sin(a) * (R + 1.25))
		rLierre(hab, rng, at(p.X, p.Y, p.Z) * CFrame.Angles(0, -a - math.pi / 2, 0), 2.4, hs * 0.8)
		plaqueP = Vector3.new(R + 0.9, sol, -R * 0.45)
		escalier = { dz0 = R + 1.3, largeur = 4, bas = SOL_Y }
	elseif style == "Donjon" then
		-- 5. Estrade d'honneur du donjon : podium, tapis rouge, arc clavé à clé dorée PLAQUÉ contre le donjon (derrière
		-- le lit), bannière, torches, braseros sur les côtés, lanterne sous la clé. Plus de plafond ni de piédroits
		-- latéraux : le dragon est visible de toute la cour et décolle sans obstacle.
		local hs = sol - pied
		rPart(
			hab,
			"Podium",
			Vector3.new(R * 2 + 4.6, hs + 0.1, 11.8),
			at(0, pied + hs / 2 - 0.05, -0.3),
			REF.Pierre,
			Enum.Material.Cobblestone,
			true
		)
		rPart(
			hab,
			"PodiumCouvre",
			Vector3.new(R * 2 + 4.8, 0.35, 0.9),
			at(0, sol - 0.15, -6.15),
			REF.PierreOmbre,
			Enum.Material.Slate,
			true
		)
		rPart(hab, "Tapis", Vector3.new(3.4, 0.08, 2), at(0, sol + 0.04, -5.6), REF.Rouge, Enum.Material.Fabric)
		local ouv, za = R + 2, R + 0.7
		for _, s in { -1, 1 } do
			rPart(
				hab,
				"Pilastre",
				Vector3.new(2.2, 7.4, 2),
				at(s * ouv, sol + 3.6, za),
				REF.PierreClaire,
				Enum.Material.Cobblestone,
				true
			)
			rTorche(hab, at(s * ouv, sol + 4.8, za - 1))
			rBrasero(hab, at(s * (R + 2.2), sol, -4.2), 1.8)
			-- joues de l'escalier monumental
			rCoin(
				hab,
				"EscalierJoue",
				Vector3.new(0.9, sol - SOL_Y - 0.1, 11.2),
				at(s * 4, (sol + SOL_Y) / 2 - 0.05, -(R + 1.2 + 5.6)),
				REF.PierreOmbre,
				Enum.Material.Cobblestone,
				true
			)
		end
		for k = 0, 4 do
			local a = k * math.pi / 4
			rPart(
				hab,
				if k == 2 then "Clef" else "Claveau",
				Vector3.new(if k == 2 then 3 else 2.8, 3.4, 2),
				at(math.cos(a) * ouv, sol + 7.3 + math.sin(a) * ouv, za) * CFrame.Angles(0, 0, a),
				if k % 2 == 0 then REF.PierreClaire else REF.Pierre,
				Enum.Material.Cobblestone,
				true
			)
		end
		rPart(
			hab,
			"ClefEcu",
			Vector3.new(1.3, 1.3, 0.3),
			at(0, sol + 7.3 + ouv, za - 1.15) * CFrame.Angles(0, 0, math.rad(45)),
			REF.Or,
			Enum.Material.Foil
		)
		rPart(hab, "Banniere", Vector3.new(4, 6.4, 0.15), at(0, sol + 8.4, R + 1.6), REF.Rouge, Enum.Material.Fabric)
		rPart(hab, "BanniereLisere", Vector3.new(4.2, 0.4, 0.2), at(0, sol + 5.3, R + 1.55), REF.Or, Enum.Material.Foil)
		rPart(
			hab,
			"BanniereEmbleme",
			Vector3.new(1.6, 1.6, 0.1),
			at(0, sol + 9, R + 1.5) * CFrame.Angles(0, 0, math.rad(45)),
			REF.Or,
			Enum.Material.Foil
		)
		lueur = rLanterneSuspendue(hab, at(0, sol + 7.3 + ouv - 1.7, za - 0.4), 1.2)
		escalier = { dz0 = R + 1.2, largeur = 7, bas = SOL_Y }
	elseif style == "Voute" then
		-- 6. Chapelle voûtée d'angle : murs latéraux et toit d'ardoise RECULÉS derrière le milieu du lit, arc en plein
		-- cintre au-dessus du dragon (à plus de 6 studs), oculus éclairé dans le pignon, écus, torche, lierre
		local hs = sol - pied
		rPart(
			hab,
			"Podium",
			Vector3.new(R * 2 + 3.6, hs + 0.1, R * 2 + 2.4),
			at(0, pied + hs / 2 - 0.05, 0.5),
			REF.Pierre,
			Enum.Material.Cobblestone,
			true
		)
		local ouv, zf = R + 1.6, -0.6
		for _, s in { -1, 1 } do
			rPart(
				hab,
				"Mur",
				Vector3.new(1.8, 9.6, R + 2.5 - zf),
				at(s * ouv, sol + 4.8, (zf + R + 2.5) / 2),
				REF.Pierre,
				Enum.Material.Cobblestone,
				true
			)
			rPart(
				hab,
				"Ecoincon",
				Vector3.new(2.6, 3.2, 1.8),
				at(s * (ouv - 0.6), sol + 11.2, zf),
				REF.Pierre,
				Enum.Material.Cobblestone,
				true
			)
		end
		rPart(
			hab,
			"MurFond",
			Vector3.new(R * 2 + 5, 9.6, 1.8),
			at(0, sol + 4.8, R + 1.6),
			REF.Pierre,
			Enum.Material.Cobblestone,
			true
		)
		for k = 0, 4 do
			local a = k * math.pi / 4
			rPart(
				hab,
				if k == 2 then "Clef" else "Claveau",
				Vector3.new(2.6, 3.4, 2),
				at(math.cos(a) * ouv, sol + 7.2 + math.sin(a) * ouv, zf) * CFrame.Angles(0, 0, a),
				if k % 2 == 0 then REF.PierreClaire else REF.PierreOmbre,
				Enum.Material.Cobblestone,
				true
			)
		end
		rToit2Pans(
			hab,
			at(0, sol + 12.4, (zf + R + 2.5) / 2) * CFrame.Angles(0, math.pi / 2, 0),
			R + 3.5 - zf,
			ouv * 2 + 3,
			4,
			REF.Ardoise,
			Enum.Material.RoofShingles
		)
		rDisque(hab, "OculusCadre", 0.4, 2.4, at(0, sol + 14, zf - 0.9), REF.BoisSombre, Enum.Material.Wood)
		local oc = rDisque(hab, "OculusLueur", 0.3, 1.8, at(0, sol + 14, zf - 1.1), REF.Vitre, Enum.Material.Neon)
		oc.Transparency = 0.2
		for _, s in { -1, 1 } do
			rPart(hab, "Ecu", Vector3.new(1.8, 2.2, 0.3), at(s * 2.6, sol + 5.6, R + 0.6), REF.Or, Enum.Material.Foil)
			rPart(
				hab,
				"EcuCoeur",
				Vector3.new(1, 1.4, 0.15),
				at(s * 2.6, sol + 5.6, R + 0.4),
				if s < 0 then REF.Rouge else REF.Bleu,
				Enum.Material.Fabric
			)
		end
		lueur = rTorche(hab, at(-(ouv - 0.9), sol + 4.6, 3.2) * CFrame.Angles(0, -math.pi / 2, 0))
		rLierre(hab, rng, at(ouv + 0.95, sol + 3.6, 3) * CFrame.Angles(0, -math.pi / 2, 0), 3, 5.5)
		escalier = { dz0 = R + 0.7, largeur = 4, bas = TERRASSE_Y }
	elseif style == "Balcon" then
		-- 7. Balcon fleuri du chemin de ronde : plancher sur poteaux, garde-corps et jardinières, mur à porte et fenêtre,
		-- auvent rayé bleu et crème au-dessus de l'arrière du lit (à plus de 8 studs)
		rPart(
			hab,
			"Plancher",
			Vector3.new(R * 2 + 2.4, 0.7, R * 2 + 2.4),
			at(0, sol - 0.35, 0.4),
			REF.Planche,
			Enum.Material.WoodPlanks,
			true
		)
		for _, z in { -R + 0.2, R + 0.6 } do
			rPart(
				hab,
				"Solive",
				Vector3.new(R * 2 + 2.4, 0.5, 0.6),
				at(0, sol - 0.95, z),
				REF.BoisSombre,
				Enum.Material.Wood
			)
			for _, s in { -1, 1 } do
				-- V253 : poteaux descendus jusqu'au sol de la base (y 0) ; un poteau partait de la terrasse (pied) et
				-- flottait à 2,5 studs au-dessus de l'herbe là où il dépasse le bord de la terrasse
				local hp = sol - 1.2
				rPart(
					hab,
					"Poteau",
					Vector3.new(0.7, hp, 0.7),
					at(s * (R + 0.6), hp / 2, z),
					REF.Bois,
					Enum.Material.Wood,
					true
				)
			end
		end
		for _, s in { -1, 1 } do
			rPoutre(
				hab,
				"JambeDeForce",
				pt(s * (R + 0.6), pied + 0.4, -R + 1.2),
				pt(s * (R + 0.6), sol - 1.2, -R + 3.4),
				0.4,
				REF.BoisSombre,
				Enum.Material.Wood
			)
			for k = 0, 1 do
				rPart(
					hab,
					"Balustre",
					Vector3.new(0.32, 1.6, 0.32),
					at(s * (R + 0.9), sol + 0.8, -R + 0.4 + k * R * 2),
					REF.Bois,
					Enum.Material.Wood
				)
			end
			rPart(
				hab,
				"MainCourante",
				Vector3.new(0.34, 0.3, R * 2 + 0.6),
				at(s * (R + 0.9), sol + 1.7, 0.4),
				REF.BoisSombre,
				Enum.Material.Wood
			)
			rPart(
				hab,
				"Jardiniere",
				Vector3.new(0.8, 0.6, 2.4),
				at(s * (R + 1.35), sol + 1.6, -R + 1.6),
				REF.Bois,
				Enum.Material.WoodPlanks
			)
			for k = 0, 0 do
				rBoule(
					hab,
					"Fleur",
					Vector3.new(0.9, 0.8, 2),
					at(s * (R + 1.35), sol + 2.05, -R + 1.6),
					REF.Fleurs[(k + i + (s + 1)) % #REF.Fleurs + 1],
					Enum.Material.SmoothPlastic
				)
			end
		end
		rPart(
			hab,
			"MurFond",
			Vector3.new(R * 2 + 4, 9.5, 1.6),
			at(0, sol + 4.4, R + 1.9),
			REF.Pierre,
			Enum.Material.Cobblestone,
			true
		)
		rPart(
			hab,
			"Porte",
			Vector3.new(2.4, 3.8, 0.3),
			at(-2.6, sol + 1.9, R + 1),
			REF.BoisSombre,
			Enum.Material.WoodPlanks
		)
		rPart(
			hab,
			"PorteLinteau",
			Vector3.new(3.2, 0.5, 0.5),
			at(-2.6, sol + 4, R + 0.95),
			REF.PierreClaire,
			Enum.Material.Slate
		)
		rFenetre(hab, at(2.8, sol + 4.4, R + 1), 1.6, 1.8)
		for k = 0, 2 do
			rPart(
				hab,
				"Auvent",
				Vector3.new((R * 2 + 3) / 3, 0.18, 4.6),
				at(-(R * 2 + 3) / 2 + (k + 0.5) * (R * 2 + 3) / 3, sol + 8.85, R - 1.1)
					* CFrame.Angles(math.rad(-13), 0, 0),
				if k % 2 == 0 then REF.Bleu else REF.Creme,
				Enum.Material.Fabric
			)
		end
		rPart(
			hab,
			"Potence",
			Vector3.new(0.3, 0.3, 1.5),
			at(R - 0.6, sol + 6.6, R + 0.4),
			REF.BoisSombre,
			Enum.Material.Wood
		)
		lueur = rLanterneSuspendue(hab, at(R - 0.6, sol + 6.45, R - 0.2), 0.4)
		rLierre(hab, rng, at(-R - 0.6, sol + 6.5, R + 1.05), 2.2, 4.5)
		plaqueP = Vector3.new(-(R + 0.9), sol, -R * 0.75)
	else
		-- 8. Pic rocheux moussu : rochers empilés CLAIRS (plus de gros bloc sombre), corniche de mousse à l'avant avec
		-- cristaux violets, éclats derrière seulement, conifère et cascade sur les côtés, bannière ; dragons seulement
		rPart(
			hab,
			"PicBase",
			Vector3.new(10, 3.4, 9),
			at(0.3, pied + 1.7, 1) * CFrame.Angles(0, math.rad(12), 0),
			REF.Roche,
			Enum.Material.Rock,
			true
		)
		local hm = sol - pied - 3.1
		rPart(
			hab,
			"PicMilieu",
			Vector3.new(8.4, hm, 7.6),
			at(-0.4, pied + 3.2 + hm / 2, 0.6) * CFrame.Angles(0, math.rad(-18), 0),
			REF.PierreOmbre,
			Enum.Material.Rock,
			true
		)
		rCyl(hab, "PicSommet", 0.6, R * 2 + 1, at(0, sol - 0.3, 0), REF.Roche, Enum.Material.Rock, true)
		for k, a in { 70, 118 } do
			local r = math.rad(a)
			local hh = sol - pied + 0.4 - k * 0.8
			rPart(
				hab,
				"Eclat",
				Vector3.new(2, hh, 2),
				at(math.cos(r) * (R + 1), pied + hh / 2, math.sin(r) * (R + 1))
					* CFrame.Angles(math.rad(-8), r, math.rad(9)),
				REF.Roche,
				Enum.Material.Rock,
				true
			)
		end
		rPart(
			hab,
			"Corniche",
			Vector3.new(7, 0.4, 2.6),
			at(0.4, pied + 3.5, -3.6),
			REF.HerbeSombre,
			Enum.Material.LeafyGrass
		)
		rCristaux(hab, at(2, pied + 3.7, -3.8), Cr(196, 156, 255), 0.9)
		rCyl(hab, "SapinTronc", 3, 0.6, at(R + 2.2, pied + 1.5, 2.2), REF.Bois, Enum.Material.Wood)
		rBoule(
			hab,
			"Sapin",
			Vector3.new(3.2, 4.2, 3.2),
			at(R + 2.2, pied + 4.6, 2.2),
			REF.Feuilles[3],
			Enum.Material.LeafyGrass
		)
		rBoule(
			hab,
			"Sapin",
			Vector3.new(2.2, 3, 2.2),
			at(R + 2.2, pied + 7, 2.2),
			REF.Feuilles[1],
			Enum.Material.LeafyGrass
		)
		local eau = rPart(
			hab,
			"Cascade",
			Vector3.new(0.3, sol - pied - 1, 2),
			at(-R - 0.9, pied + (sol - pied - 1) / 2, 1.2),
			REF.Eau,
			Enum.Material.Glass
		)
		eau.Transparency = 0.35
		local vasque = rCyl(hab, "Vasque", 0.3, 4, at(-R - 1.8, pied + 0.15, 1.2), REF.Eau, Enum.Material.Glass)
		vasque.Transparency = 0.3
		rCyl(hab, "VasqueBord", 0.5, 4.8, at(-R - 1.8, pied + 0.1, 1.2), REF.PierreOmbre, Enum.Material.Cobblestone)
		rPart(
			hab,
			"Hampe",
			Vector3.new(0.3, 9, 0.3),
			at(-R + 1.2, sol + 4.5, R - 1.2),
			REF.BoisSombre,
			Enum.Material.Wood
		)
		rPart(
			hab,
			"Banniere",
			Vector3.new(0.15, 3.6, 2.4),
			at(-R + 1.2, sol + 7, R + 0.1),
			REF.Rouge,
			Enum.Material.Fabric
		)
		rPart(
			hab,
			"Traverse",
			Vector3.new(2, 0.25, 0.25),
			at(-R + 0.3, sol + 8.4, R - 1.2),
			REF.BoisSombre,
			Enum.Material.Wood
		)
		lueur = rLanterneSuspendue(hab, at(-R - 0.5, sol + 8.3, R - 1.2), 0.4)
		plaqueP = Vector3.new(-2.6, pied + 3.7, -4.3)
		plaqueBas = pied + 3.7
	end

	-- Escalier vers l'avant (le propriétaire peut monter voir son dragon) et pied du chemin
	local pas = R + 1
	if escalier then
		pas = rMarches(hab, frame, sol, escalier.bas, escalier.dz0, escalier.largeur)
	end
	-- Plaque numérotée (bois) sur un piquet, à gauche du lit (hors de la sortie des dragons)
	local plaque = at(plaqueP.X, plaqueP.Y, plaqueP.Z)
	local hp = plaqueP.Y - plaqueBas + 2.2
	rPart(
		hab,
		"PlaquePiquet",
		Vector3.new(0.3, hp, 0.3),
		plaque * CFrame.new(0, 2.2 - hp / 2, 0.15),
		REF.BoisSombre,
		Enum.Material.Wood
	)
	local planche = rPart(
		hab,
		"PlaqueNumero",
		Vector3.new(1.3, 1.4, 0.22),
		plaque * CFrame.new(0, 1.95, 0),
		REF.Planche,
		Enum.Material.WoodPlanks
	)
	rTexte(planche, Enum.NormalId.Front, tostring(i), 90)
	-- Fermeture : deux planches clouées (une en écharpe, une horizontale) et un gros cadenas doré (aucune collision ;
	-- transparentes une fois ouvert)
	local z = -R + 0.1
	rPart(
		verrou,
		"PlancheCroisee",
		Vector3.new(0.7, 8.4, 0.3),
		at(0, sol + 3.2, z) * CFrame.Angles(0, 0, math.rad(48)),
		REF.Planche,
		Enum.Material.WoodPlanks
	)
	rPart(verrou, "Planche", Vector3.new(8.6, 0.9, 0.3), at(0, sol + 2.2, z - 0.18), REF.Bois, Enum.Material.WoodPlanks)
	rPart(verrou, "Cadenas", Vector3.new(1.2, 1.3, 0.5), at(0, sol + 3.2, z - 0.45), REF.Or, Enum.Material.Foil)
	local eclairage = if lueur then Build.light(lueur, REF.Lumiere, 16, 0.75) else nil
	-- Pièce de gameplay : identique à buildHabitat (dessus du lit, orientée vers le collecteur)
	local slot = Build.part(
		model,
		"Perchoir" .. i,
		Vector3.new(5, 1, 5),
		frame * CFrame.new(0, sol - 0.5, 0),
		Color3.fromRGB(90, 90, 100),
		Enum.Material.Slate,
		{ Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }
	)
	slot:SetAttribute("Slot", i)
	slot:SetAttribute("Habitat", h.forme)
	local function sync()
		local ouvert = slot:GetAttribute("Unlocked") == true
		for _, d in verrou:GetChildren() do
			if d:IsA("BasePart") then
				d.Transparency = if ouvert then 1 else 0
			end
		end
		if eclairage then
			eclairage.Enabled = ouvert
			eclairage:SetAttribute("Actif", ouvert)
		end
	end
	slot:GetAttributeChangedSignal("Unlocked"):Connect(sync)
	sync()
	return slot, origin:PointToObjectSpace(frame:PointToWorldSpace(Vector3.new(0, 0, -(pas + 0.6))))
end

-- ===== Base de référence complète (V248) =====
local function buildBaseReference(root: Instance, index: number): BaseRefs
	local origin = Layout.Bases[index]
	local o = origin
	local rng = Random.new(4100 + index)
	local model = Build.make("Model", { Name = "Base" .. index, Parent = root }) :: Model
	model:SetAttribute("ArchitectureReference", true)
	local A = Build.make("Folder", { Name = "Architecture", Parent = model }) :: Folder
	local V = Build.make("Folder", { Name = "Vegetation", Parent = model }) :: Folder
	local function L(x: number, y: number, z: number): CFrame
		return o * CFrame.new(x, y, z)
	end
	local function LV(v: Vector3): CFrame
		return o * CFrame.new(v)
	end
	local function LA(p: Vector3, cible: Vector3): CFrame
		return o * CFrame.lookAt(p, cible)
	end
	local function face(p: Vector3, dir: Vector3): CFrame -- -Z tourné vers dir (lecteur, extérieur d'un mur)
		return LA(p, p + dir)
	end
	local VERS_COUR, VERS_PLACE = Vector3.new(0, 0, 1), Vector3.new(0, 0, -1)
	local VERS_DROITE, VERS_GAUCHE = Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0)

	-- 1. Sol herbeux et cour pavée autour du collecteur (« Dalle » : teintée à chaque palier de Rebirth)
	Build.part(model, "Sol", Layout.BaseSizeBrut, L(0, -0.4, 0), REF.Herbe, Enum.Material.LeafyGrass)
	local dalle = Build.shape(
		model,
		"Dalle",
		Enum.PartType.Cylinder,
		Vector3.new(0.3, 34, 34),
		L(0, 0.2, -2) * ROT_Z,
		REF.Dalle,
		Enum.Material.Cobblestone
	)
	dalle.CanTouch = false
	rCyl(A, "DalleBord", 0.26, 35.6, L(0, 0.18, -2), REF.PierreOmbre, Enum.Material.Slate, true)

	-- 2. Remparts de grès (7 studs), socle sombre, chemin de ronde, merlons ; ouverts à l'avant (Layout.GateHalf)
	local H_MUR, EP = 7, 2.6
	local bord = 55 - EP / 2
	type Segment = { c: Vector3, len: number, axeX: boolean, n: Vector3 }
	local segments: { Segment } = {
		{ c = Vector3.new(0, 0, bord), len = 110, axeX = true, n = VERS_COUR },
		{ c = Vector3.new(-bord, 0, 0), len = 110, axeX = false, n = VERS_GAUCHE },
		{ c = Vector3.new(bord, 0, 0), len = 110, axeX = false, n = VERS_DROITE },
		{
			c = Vector3.new(-(55 + Layout.GateHalf) / 2, 0, -bord),
			len = 55 - Layout.GateHalf,
			axeX = true,
			n = VERS_PLACE,
		},
		{
			c = Vector3.new((55 + Layout.GateHalf) / 2, 0, -bord),
			len = 55 - Layout.GateHalf,
			axeX = true,
			n = VERS_PLACE,
		},
	}
	local gx = Layout.GateHalf + 4 -- axe des tours de porte
	local tours = {
		Vector3.new(-51.5, 0, 51.5),
		Vector3.new(51.5, 0, 51.5),
		Vector3.new(-51.5, 0, -51.5),
		Vector3.new(51.5, 0, -51.5),
	}
	local function libre(p: Vector3): boolean -- pas de merlon dans une tour ni derrière le donjon
		for _, t in tours do
			if math.abs(p.X - t.X) < 5.4 and math.abs(p.Z - t.Z) < 5.4 then
				return false
			end
		end
		if math.abs(math.abs(p.X) - gx) < 4.4 and p.Z < -50 then
			return false
		end
		return not (math.abs(p.X) < 13.5 and p.Z > 50)
	end
	for _, s in segments do
		local size = if s.axeX then Vector3.new(s.len, H_MUR, EP) else Vector3.new(EP, H_MUR, s.len)
		rPart(A, "Rempart", size, LV(s.c + Vector3.new(0, H_MUR / 2, 0)), REF.Pierre, Enum.Material.Cobblestone, true)
		rPart(
			A,
			"RempartSocle",
			Vector3.new(size.X + 0.5, 1.3, size.Z + 0.5),
			LV(s.c + Vector3.new(0, 0.65, 0)),
			REF.PierreOmbre,
			Enum.Material.Cobblestone,
			true
		)
		rPart(
			A,
			"RempartChemin",
			Vector3.new(size.X + 0.5, 0.5, size.Z + 0.5),
			LV(s.c + Vector3.new(0, H_MUR + 0.25, 0)),
			REF.PierreOmbre,
			Enum.Material.Slate,
			true
		)
		local along = if s.axeX then Vector3.new(1, 0, 0) else Vector3.new(0, 0, 1)
		local n = math.floor(s.len / 9.5) -- V253 : un merlon tous les ~9,5 studs (au lieu de 5), plus larges
		for k = 0, n do
			local p = s.c + along * ((k / n - 0.5) * (s.len - 2)) + s.n * (EP / 2 - 0.45)
			if libre(p) then
				rPart(
					A,
					"Merlon",
					if s.axeX then Vector3.new(3.2, 1.8, 1) else Vector3.new(1, 1.8, 3.2),
					LV(p + Vector3.new(0, H_MUR + 1.3, 0)),
					REF.Pierre,
					Enum.Material.Cobblestone
				)
			end
		end
	end
	-- Tours d'angle rondes, toits coniques de tuiles, fenêtre éclairée vers la cour, fanion
	for _, c in tours do
		rCyl(A, "Tour", 13, 9, LV(c + Vector3.new(0, 6.5, 0)), REF.Pierre, Enum.Material.Cobblestone, true)
		rCyl(A, "TourCorniche", 0.8, 10.4, LV(c + Vector3.new(0, 13.2, 0)), REF.PierreOmbre, Enum.Material.Slate)
		rToitCone(A, LV(c + Vector3.new(0, 13.6, 0)), 5.5, 8, REF.Tuile, 6)
		local vc = Vector3.new(-c.X, 0, -c.Z).Unit
		local fp = c + vc * 4.45 + Vector3.new(0, 8.6, 0)
		rFenetre(A, face(fp, vc), 1.3, 2.2, true)
		rPart(
			A,
			"Fanion",
			Vector3.new(0.12, 1.3, 2.4),
			LV(c + Vector3.new(0, 23.2, 1.2)),
			REF.Rouge,
			Enum.Material.Fabric
		)
		rPart(
			A,
			"FanionHampe",
			Vector3.new(0.25, 2.6, 0.25),
			LV(c + Vector3.new(0, 23.1, 0)),
			REF.BoisSombre,
			Enum.Material.Wood
		)
	end

	-- 3. Châtelet d'entrée : deux tours carrées crénelées, bannières, torches, passerelle de bois portant l'enseigne
	-- gravée au nom du propriétaire (remplace le texte flottant « Base de … »)
	for _, s in { -1, 1 } do
		local c = Vector3.new(s * gx, 0, -bord)
		rPart(
			A,
			"TourPorte",
			Vector3.new(7, 15, 7),
			LV(c + Vector3.new(0, 7.5, 0)),
			REF.Pierre,
			Enum.Material.Cobblestone,
			true
		)
		rPart(
			A,
			"TourPorteCorniche",
			Vector3.new(7.8, 0.6, 7.8),
			LV(c + Vector3.new(0, 15.3, 0)),
			REF.PierreOmbre,
			Enum.Material.Slate
		)
		for _, d in { Vector3.new(-1, 0, -1), Vector3.new(1, 0, -1), Vector3.new(-1, 0, 1), Vector3.new(1, 0, 1) } do
			rPart(
				A,
				"Merlon",
				Vector3.new(1.8, 1.6, 1.8),
				LV(c + d * 3 + Vector3.new(0, 16.4, 0)),
				REF.Pierre,
				Enum.Material.Cobblestone
			)
		end
		rPart(
			A,
			"Banniere",
			Vector3.new(3, 6, 0.15),
			LV(c + Vector3.new(0, 9.4, -3.6)),
			REF.Rouge,
			Enum.Material.Fabric
		)
		rPart(
			A,
			"BanniereLisere",
			Vector3.new(3.2, 0.4, 0.2),
			LV(c + Vector3.new(0, 6.5, -3.65)),
			REF.Or,
			Enum.Material.Foil
		)
		rPart(
			A,
			"BanniereEmbleme",
			Vector3.new(1.3, 1.3, 0.1),
			LV(c + Vector3.new(0, 10, -3.7)) * CFrame.Angles(0, 0, math.rad(45)),
			REF.Or,
			Enum.Material.Foil
		)
		rTorche(A, face(c + Vector3.new(-s * 3.5, 6.5, -2.2), Vector3.new(-s, 0, 0)))
		rLierre(A, rng, face(c + Vector3.new(s * 1.2, 3.2, 3.52), VERS_COUR), 3, 4.5)
	end
	local portee = 2 * gx - 7
	rPart(
		A,
		"Passerelle",
		Vector3.new(portee + 1, 1.2, 3.4),
		L(0, 13.6, -bord),
		REF.Planche,
		Enum.Material.WoodPlanks,
		true
	)
	for _, z in { -1.5, 1.5 } do
		rPart(
			A,
			"PasserellePoutre",
			Vector3.new(portee + 1, 0.7, 0.6),
			L(0, 12.75, -bord + z),
			REF.BoisSombre,
			Enum.Material.Wood
		)
		rPart(
			A,
			"GardeCorps",
			Vector3.new(portee, 0.35, 0.35),
			L(0, 15.4, -bord + z),
			REF.BoisSombre,
			Enum.Material.Wood
		)
		for k = 0, 2 do
			rPart(
				A,
				"GardeCorpsPoteau",
				Vector3.new(0.4, 1.4, 0.4),
				L(-portee / 2 + 1 + k * (portee - 2) / 2, 14.9, -bord + z),
				REF.Bois,
				Enum.Material.Wood
			)
		end
	end
	for _, s in { -1, 1 } do
		rPoutre(
			A,
			"JambeDeForce",
			o:PointToWorldSpace(Vector3.new(s * (gx - 3.5), 9.4, -bord)),
			o:PointToWorldSpace(Vector3.new(s * (gx - 6.5), 12.4, -bord)),
			0.55,
			REF.BoisSombre,
			Enum.Material.Wood
		)
	end
	local _, nomAvant, nomArriere = rEnseigne(A, L(0, 10.4, -bord), "Base libre", 15, 2.8, true, 160)
	-- BaseRefs.sign (BaseService écrit « Base de … » dans son Label) : billboard DÉSACTIVÉ, recopié sur l'enseigne gravée
	local signPart = Build.part(
		model,
		"Enseigne",
		Vector3.new(1, 1, 1),
		L(0, 13, -54),
		Color3.new(),
		nil,
		{ Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }
	)
	local sign = Build.billboard(signPart, "Base libre", Color3.new(1, 1, 1), UDim2.fromOffset(300, 60), Vector3.zero)
	sign.Enabled = false
	local signLabel = sign:FindFirstChild("Label") :: TextLabel
	signLabel:GetPropertyChangedSignal("Text"):Connect(function()
		nomAvant.Text = signLabel.Text
		if nomArriere then
			nomArriere.Text = signLabel.Text
		end
	end)

	-- 4. Relief : terrasse haute au fond (2,55), couronnement de pierre, deux escaliers latéraux, talus herbeux
	local profT = 52.4 - TERRASSE_Z
	rPart(
		A,
		"Terrasse",
		Vector3.new(104.8, TERRASSE_Y - 0.25, profT),
		L(0, (TERRASSE_Y - 0.25) / 2, TERRASSE_Z + profT / 2),
		REF.Pierre,
		Enum.Material.Cobblestone,
		true
	)
	rPart(
		A,
		"TerrasseHerbe",
		Vector3.new(104.8, 0.3, profT - 0.9),
		L(0, TERRASSE_Y - 0.15, TERRASSE_Z + 0.9 + (profT - 0.9) / 2),
		REF.Herbe,
		Enum.Material.LeafyGrass,
		true
	)
	rPart(
		A,
		"TerrasseCouronnement",
		Vector3.new(104.8, 0.45, 1.1),
		L(0, TERRASSE_Y - 0.2, TERRASSE_Z + 0.55),
		REF.PierreOmbre,
		Enum.Material.Slate,
		true
	)
	for _, s in { -1, 1 } do
		local x = if s < 0 then -21 else 23
		for k = 1, 4 do
			local top = TERRASSE_Y * k / 4
			local z0 = TERRASSE_Z - 6 + (k - 1) * 1.5
			rPart(
				A,
				"Marche",
				Vector3.new(4, top, TERRASSE_Z - z0),
				L(x, top / 2, (z0 + TERRASSE_Z) / 2),
				if k % 2 == 0 then REF.PierreOmbre else REF.Pierre,
				Enum.Material.Slate,
				true
			)
		end
		for _, sx in { -1, 1 } do
			rCoin(
				A,
				"EscalierJoue",
				Vector3.new(0.8, 3.1, 6.4),
				L(x + sx * 2.4, 1.55, TERRASSE_Z - 3),
				REF.PierreOmbre,
				Enum.Material.Cobblestone,
				true
			)
		end
		-- talus herbeux le long des remparts latéraux (derrière couveuses et enclos)
		local tz0, tz1 = if s < 0 then -15 else -48, 18
		rCoin(
			V,
			"Talus",
			Vector3.new(tz1 - tz0, 2, 4.6),
			LA(Vector3.new(s * 50.1, 1.05, (tz0 + tz1) / 2), Vector3.new(0, 1.05, (tz0 + tz1) / 2)),
			REF.HerbeSombre,
			Enum.Material.LeafyGrass,
			true
		)
	end
	-- jardinières au pied de la terrasse
	for _, s in { -1, 1 } do
		local x = s * 12
		rPart(
			V,
			"Jardiniere",
			Vector3.new(9, 1, 1.4),
			L(x, 0.6, TERRASSE_Z - 0.75),
			REF.Planche,
			Enum.Material.WoodPlanks,
			true
		)
		for k = 0, 3 do
			rBoule(
				V,
				"Fleur",
				Vector3.one * rng:NextNumber(0.8, 1.05),
				L(x - 3.3 + k * 2.2, 1.5, TERRASSE_Z - 0.75 + rng:NextNumber(-0.2, 0.2)),
				REF.Fleurs[(k + index) % #REF.Fleurs + 1],
				Enum.Material.SmoothPlastic
			)
		end
	end

	-- 5. Donjon au fond (repère visible de loin) : fenêtres éclairées, chemin de ronde, échauguettes, écu
	local yb = TERRASSE_Y
	rPart(A, "Donjon", Vector3.new(24, 24.5, 5.4), L(0, yb + 12.25, 53.3), REF.Pierre, Enum.Material.Cobblestone, true)
	rPart(
		A,
		"DonjonSocle",
		Vector3.new(24.6, 1.4, 5.8),
		L(0, yb + 0.7, 53.3),
		REF.PierreOmbre,
		Enum.Material.Cobblestone,
		true
	)
	rPart(A, "DonjonCouronne", Vector3.new(25, 0.8, 6.2), L(0, yb + 24.9, 53.3), REF.PierreOmbre, Enum.Material.Slate)
	for k = 0, 5 do
		rPart(
			A,
			"Merlon",
			Vector3.new(1.8, 1.8, 1.1),
			L(-10 + k * 4, yb + 26.2, 50.75),
			REF.Pierre,
			Enum.Material.Cobblestone
		)
	end
	rToit2Pans(A, L(0, yb + 25.3, 53.6), 21, 4.6, 3, REF.Tuile, Enum.Material.ClayRoofTiles)
	for _, s in { -1, 1 } do
		for _, y in { 11, 18 } do
			rFenetre(A, L(s * 9.8, y, 50.55), 1.4, 2.4)
		end
		rCyl(A, "Echauguette", 9, 4.2, L(s * 12.6, 20.6, 51.4), REF.Pierre, Enum.Material.Cobblestone)
		rToitCone(A, L(s * 12.6, 25.1, 51.4), 2.6, 5, REF.Tuile, 4)
	end
	rPart(A, "Fanion", Vector3.new(0.12, 1.6, 3), L(-12.6, 32, 52.9), REF.Rouge, Enum.Material.Fabric)
	rPart(A, "FanionHampe", Vector3.new(0.25, 3.4, 0.25), L(-12.6, 31.6, 51.4), REF.BoisSombre, Enum.Material.Wood)

	-- 6. Habitats (au plus 8, voir habitatReference) et leurs pieds d'escalier pour les chemins
	local slots: { BasePart } = {}
	local pieds: { Vector3 } = {}
	for i = 1, nbHabitats() do
		slots[i], pieds[i] = habitatReference(model, origin, i, rng)
	end

	-- 7. Repère du vortex (la tornade est construite par le client : VortexFx)
	Build.part(
		model,
		"Vortex",
		Vector3.new(2, 2, 2),
		LV(Layout.LocalBrut.Vortex),
		Color3.new(1, 1, 1),
		nil,
		{ Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }
	)

	-- 8. Collecteur : bassin de pierre taillée (pièce de gameplay inchangée), margelle, piliers à braseros, cristal
	-- flottant (magie), dallage rayonnant gravé (plus de runes néon), plaque « Collecte »
	local col = Layout.LocalBrut.Collector
	local collector =
		Build.part(model, "Collecteur", Vector3.new(12, 1, 8), LV(col), Cr(96, 84, 78), Enum.Material.Slate)
	-- V253 : margelle avant amincie (1,4 -> 0,9) pour laisser le rond d'apparition (7 studs autour de (0, -22)) dégagé
	for _, e in { { 0, 4.6, 14, 1.4 }, { 0, -4.35, 14, 0.9 }, { 6.6, 0, 1.4, 8 }, { -6.6, 0, 1.4, 8 } } do
		rPart(
			A,
			"Margelle",
			Vector3.new(e[3], 1.8, e[4]),
			L(col.X + e[1], 1, col.Z + e[2]),
			REF.Pierre,
			Enum.Material.Cobblestone,
			true
		)
		rPart(
			A,
			"MargelleCouvre",
			Vector3.new(e[3] + 0.3, 0.3, e[4] + 0.3),
			L(col.X + e[1], 2.05, col.Z + e[2]),
			REF.PierreClaire,
			Enum.Material.Slate
		)
	end
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			local b = col + Vector3.new(sx * 6.6, 0, sz * 4.6)
			rPart(
				A,
				"PilierCollecteur",
				Vector3.new(1.8, 3.2, 1.8),
				L(b.X, 1.7, b.Z),
				REF.PierreOmbre,
				Enum.Material.Cobblestone,
				true
			)
			rPart(
				A,
				"PilierChapeau",
				Vector3.new(2.1, 0.4, 2.1),
				L(b.X, 3.5, b.Z),
				REF.PierreClaire,
				Enum.Material.Slate
			)
			if sz < 0 then
				rCyl(A, "BraseroCoupe", 0.6, 1.5, L(b.X, 4, b.Z), REF.Fer, Enum.Material.Metal)
				local f = rPart(
					A,
					"BraseroFlamme",
					Vector3.new(0.6, 1, 0.6),
					L(b.X, 4.75, b.Z) * CFrame.Angles(0, math.rad(45), 0),
					REF.Flamme,
					Enum.Material.Neon
				)
				f.Transparency = 0.15
			else
				rBoule(A, "PilierBoule", Vector3.one * 1.2, L(b.X, 4.3, b.Z), REF.PierreClaire, Enum.Material.Slate)
			end
		end
	end
	local cristal = Build.part(
		model,
		"CristalCollecteur",
		Vector3.new(1.6, 3.2, 1.6),
		LV(Layout.LocalBrut.Funnel) * CFrame.Angles(0, math.rad(45), 0),
		Cr(255, 205, 120),
		Enum.Material.Glass,
		{ Transparency = 0.15, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
	)
	Build.light(cristal, Cr(255, 210, 140), 14, 0.6)
	for k = 0, 3 do
		local a = (k + 0.5) / 4 * math.pi * 2
		rPart(
			A,
			"DalleGravee",
			Vector3.new(2.6, 0.16, 1.6),
			L(col.X + math.cos(a) * 9.4, 0.4, col.Z + math.sin(a) * 7.4) * CFrame.Angles(0, -a, 0),
			if k % 2 == 0 then REF.PierreSombre else REF.PierreOmbre,
			Enum.Material.Slate
		)
	end
	-- plaque « Collecte » posée en pupitre sur la margelle avant (lisible depuis l'apparition, hors du rond dégagé)
	rEnseigne(
		A,
		face(Vector3.new(col.X, 2.55, col.Z - 4.2), VERS_PLACE) * CFrame.Angles(math.rad(50), 0, 0),
		"Collecte",
		4.4,
		1.1
	)

	-- 9. Cour des lézards (terre battue, murets de pierres sèches) et paniers de dépôt (au lieu des cases dorées)
	rPart(A, "CheminLezards", Vector3.new(46, 0.26, 30), L(0, 0.25, -27), REF.Terre, Enum.Material.Ground, true)
	for _, s in { -1, 1 } do
		rMuret(A, rng, o, Vector3.new(s * 23.8, 0.1, -41), Vector3.new(s * 23.8, 0.1, -32.5), 0.9)
		rMuret(A, rng, o, Vector3.new(s * 23.8, 0.1, -26), Vector3.new(s * 23.8, 0.1, -15.5), 0.9)
	end
	for k = 0, 4 do
		for _, sgn in { -1, 1 } do
			local x = sgn * (2.2 + k * 4.4)
			rCyl(
				A,
				"Panier",
				1.1,
				2.1,
				L(x, 0.9, Layout.LocalBrut.SellZone.Z + 6.4),
				REF.Paille,
				Enum.Material.WoodPlanks
			)
		end
	end

	-- 10. Comptoir des marchands (vente) : estrade (pièce de gameplay « ZoneVente », vente au contact), échoppe à
	-- colombages, toit de tuiles, auvent rayé, enseigne « Vente », tonneaux, caisses, coffre de pièces
	local sz = Layout.LocalBrut.SellZone
	local sell = Build.part(model, "ZoneVente", Vector3.new(16, 1, 10), LV(sz), REF.Planche, Enum.Material.WoodPlanks)
	for _, e in { { 0, 5.2, 16.8, 0.8 }, { 8.2, 0, 0.8, 10 }, { -8.2, 0, 0.8, 10 } } do
		rPart(
			A,
			"EstradeBord",
			Vector3.new(e[3], 1.3, e[4]),
			L(sz.X + e[1], 0.85, sz.Z + e[2]),
			REF.BoisSombre,
			Enum.Material.Wood,
			true
		)
	end
	local zb = sz.Z - 8.4 -- fond de l'échoppe
	rPart(
		A,
		"EchoppePlancher",
		Vector3.new(16.4, 1.4, 5.4),
		L(0, 0.8, zb + 2.4),
		REF.Planche,
		Enum.Material.WoodPlanks,
		true
	)
	-- fond ouvert (mur bas à colombages côté porte) : depuis l'entrée, on voit la cour sous le toit de l'échoppe
	rColombage(A, face(Vector3.new(0, 2.8, zb - 0.2), VERS_PLACE), 16, 2.6)
	for _, s in { -1, 1 } do
		rPart(
			A,
			"EchoppePoteau",
			Vector3.new(0.8, 6.5, 0.8),
			L(s * 7.8, 4.75, zb - 0.2),
			REF.BoisSombre,
			Enum.Material.Wood
		)
	end
	rPart(A, "Jardiniere", Vector3.new(12, 0.7, 1), L(0, 4.45, zb - 0.9), REF.Planche, Enum.Material.WoodPlanks)
	for k = 0, 3 do
		rBoule(
			A,
			"Fleur",
			Vector3.one * 0.95,
			L(-4.8 + k * 3.2, 5, zb - 0.9),
			REF.Fleurs[k % #REF.Fleurs + 1],
			Enum.Material.SmoothPlastic
		)
	end
	for _, s in { -1, 1 } do
		rColombage(A, face(Vector3.new(s * 8, 4.75, zb + 2.4), Vector3.new(s, 0, 0)), 5, 6.5)
		rPart(
			A,
			"EchoppePoteau",
			Vector3.new(0.8, 6.5, 0.8),
			L(s * 7.8, 4.75, zb + 5.3),
			REF.BoisSombre,
			Enum.Material.Wood
		)
		rPart(
			A,
			"AuventMat",
			Vector3.new(0.3, 4.3, 0.3),
			L(s * 7.6, 3.65, zb + 10.2),
			REF.BoisSombre,
			Enum.Material.Wood
		)
	end
	rPart(
		A,
		"ComptoirMarchand",
		Vector3.new(14, 1.3, 1.3),
		L(0, 2.15, zb + 4.6),
		REF.Planche,
		Enum.Material.WoodPlanks,
		true
	)
	rPart(A, "ComptoirPlateau", Vector3.new(14.6, 0.3, 1.7), L(0, 2.95, zb + 4.6), REF.Bois, Enum.Material.Wood)
	rToit2Pans(A, L(0, 8, zb + 2.4), 18.4, 7.6, 3.2, REF.Tuile, Enum.Material.ClayRoofTiles)
	for k = 0, 3 do
		rPart(
			A,
			"Auvent",
			Vector3.new(16 / 4, 0.2, 5.4),
			L(-8 + (k + 0.5) * 16 / 4, 6.65, zb + 7.85) * CFrame.Angles(math.rad(16.7), 0, 0),
			if k % 2 == 0 then REF.Rouge else REF.Creme,
			Enum.Material.Fabric
		)
	end
	rPart(A, "AuventLambrequin", Vector3.new(16.2, 0.6, 0.15), L(0, 5.6, zb + 10.45), REF.Rouge, Enum.Material.Fabric)
	rEnseigne(A, face(Vector3.new(0, 9, zb + 6.4), VERS_COUR) * CFrame.Angles(math.rad(12), 0, 0), "Vente", 6, 1.8)
	for _, t in { { -6, 2.6, zb + 1.6 }, { 6.2, 2.6, zb + 1.2 } } do
		rCyl(A, "Tonneau", 2.2, 1.8, L(t[1], t[2], t[3]), REF.Bois, Enum.Material.WoodPlanks)
	end
	rPart(A, "Caisse", Vector3.new(1.6, 1.6, 1.6), L(-3.8, 2.3, zb + 1), REF.Planche, Enum.Material.WoodPlanks)
	rPart(A, "CoffrePieces", Vector3.new(1.8, 1, 1.1), L(3, 3.6, zb + 4.6), REF.Bois, Enum.Material.Wood)
	rPart(A, "Pieces", Vector3.new(1.5, 0.35, 0.8), L(3, 4.2, zb + 4.6), REF.Or, Enum.Material.Foil)
	local lueurVente = rLanterneSuspendue(A, L(6.4, 7.6, zb + 5.6), 0.5)
	Build.light(lueurVente, REF.Lumiere, 16, 0.8)

	-- 11. Forge des améliorations : atelier à colombages contre le rempart, toit d'ardoise, cheminée, foyer, enclume,
	-- panneau « Améliorations » (la pièce de gameplay reste à Layout.LocalBrut.UpgradePanel, invisible)
	local fx, fz = -39.3, -48.8
	rColombage(A, face(Vector3.new(fx, 3.35, -45.2), VERS_COUR), 15, 6.5)
	rColombage(A, face(Vector3.new(fx + 7.5, 3.35, fz), VERS_DROITE), 7.2, 6.5)
	rPart(A, "ForgePorte", Vector3.new(2.6, 4.2, 0.3), L(fx + 3, 2.2, -44.8), REF.BoisSombre, Enum.Material.WoodPlanks)
	rFenetre(A, face(Vector3.new(fx - 3.5, 3.8, -44.95), VERS_COUR), 2.4, 1.8)
	rToit2Pans(A, L(fx, 6.6, fz), 16.6, 9.2, 3.4, REF.Ardoise, Enum.Material.RoofShingles)
	rPart(A, "Cheminee", Vector3.new(2, 7.5, 2), L(fx - 4, 7.5, fz - 1.7), REF.PierreOmbre, Enum.Material.Cobblestone)
	rPart(
		A,
		"ChemineeCouvre",
		Vector3.new(2.6, 0.5, 2.6),
		L(fx - 4, 11.5, fz - 1.7),
		REF.PierreSombre,
		Enum.Material.Slate
	)
	rPart(
		A,
		"Foyer",
		Vector3.new(3, 2.2, 2.4),
		L(fx + 5.5, 1.2, -43.6),
		REF.PierreSombre,
		Enum.Material.Cobblestone,
		true
	)
	local braises =
		rPart(A, "ForgeBraises", Vector3.new(2.2, 0.25, 1.6), L(fx + 5.5, 2.35, -43.6), REF.Flamme, Enum.Material.Neon)
	braises.Transparency = 0.1
	Build.light(braises, Cr(255, 150, 70), 14, 0.8)
	rPart(A, "EnclumePied", Vector3.new(1, 1.4, 0.8), L(fx + 1.6, 0.8, -42.6), REF.Fer, Enum.Material.Metal, true)
	rPart(A, "Enclume", Vector3.new(2.2, 0.6, 1), L(fx + 1.6, 1.8, -42.6), REF.Fer, Enum.Material.Metal)
	rCoin(
		A,
		"EnclumeBigorne",
		Vector3.new(1, 0.6, 0.8),
		L(fx + 0.1, 1.8, -42.6) * CFrame.Angles(0, math.pi / 2, 0),
		REF.Fer,
		Enum.Material.Metal
	)
	rCyl(A, "Baquet", 1.4, 1.6, L(fx - 6, 0.8, -43.6), REF.Bois, Enum.Material.WoodPlanks, true)
	rPanneau(A, face(Vector3.new(fx - 1.5, 0.1, -43.2), VERS_COUR), "Améliorations", 5.4, 1.5)
	local panel = Build.part(
		model,
		"PanneauAmeliorations",
		Vector3.new(16, 12, 1.2),
		LV(Layout.LocalBrut.UpgradePanel + Vector3.new(0, 7, 0)),
		Cr(60, 50, 110),
		Enum.Material.SmoothPlastic,
		{ Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }
	)

	-- 12. Autel de fusion (modèle Blender inchangé), sans étiquette flottante : panneau de bois à côté
	buildFusionStation(model, index, true)
	rPanneau(A, face(Vector3.new(-41, 0.1, -17.8), VERS_DROITE), "Fusion", 3.2, 1.2)

	-- 13. Couveuses (incubateurs) : socle de pierre, nid de paille, brindilles, auvent de tuiles sur 4 poteaux.
	-- Pièce de gameplay « Incubateur<i> » inchangée (position, taille, attribut), rendue invisible ; l'œuf repose à
	-- part.Position.Y + 0,3 (EggService.showIncubating), juste dans la paille.
	local incubators: { BasePart } = {}
	for i = 1, GameConfig.Eggs.MaxIncubators do
		local p = Layout.incubatorLocalBrut(i)
		local inc = Build.shape(
			model,
			"Incubateur" .. i,
			Enum.PartType.Cylinder,
			Vector3.new(3, 8, 8),
			LV(p + Vector3.new(0, 1.5, 0)) * ROT_Z,
			Cr(255, 160, 80),
			Enum.Material.SmoothPlastic
		)
		inc.Transparency = 1
		inc.CanCollide = false
		inc:SetAttribute("Incubator", i)
		incubators[i] = inc
		rCyl(A, "CouveuseTambour", 2.6, 6, L(p.X, 1.3, p.Z), REF.Pierre, Enum.Material.Cobblestone, true)
		rCyl(A, "CouveusePaille", 0.4, 4.6, L(p.X, 2.65, p.Z), REF.Paille, Enum.Material.Sand)
		-- V253 : bourrelet de brindilles d'une pièce (au lieu de 5 brindilles)
		rCyl(A, "CouveuseBourrelet", 0.5, 5.2, L(p.X, 2.75, p.Z), REF.Bois, Enum.Material.Wood)
		for _, d in
			{
				Vector3.new(-2.3, 0, -2.3),
				Vector3.new(2.3, 0, -2.3),
				Vector3.new(-2.3, 0, 2.3),
				Vector3.new(2.3, 0, 2.3),
			}
		do
			rPart(
				A,
				"CouveusePoteau",
				Vector3.new(0.45, 6, 0.45),
				L(p.X + d.X, 4.3, p.Z + d.Z),
				REF.BoisSombre,
				Enum.Material.Wood
			)
		end
		rToit2Pans(
			A,
			L(p.X, 7.3, p.Z) * CFrame.Angles(0, math.pi / 2, 0),
			6.6,
			6.6,
			1.8,
			REF.Tuile,
			Enum.Material.ClayRoofTiles,
			true
		)
		if i == 2 then
			Build.light(rLanterneSuspendue(A, L(p.X + 2.3, 7.2, p.Z), 0.5), REF.Lumiere, 20, 0.7)
		end
	end
	rPanneau(A, face(Vector3.new(-35.8, 0.1, 18.6), VERS_DROITE), "Couveuses", 4.4, 1.2)

	-- 14. Enclos des lézards (stations de Roll) : bain de sable cerclé de pierres, pierre plate où se chauffer.
	-- Pièces « Roll<i> » inchangées (invites du client), invisibles.
	local rolls: { BasePart } = {}
	for i = 1, GameConfig.Roll.MaxRollSlots do
		local p = Layout.rollLocalBrut(i)
		local st = Build.part(
			model,
			"Roll" .. i,
			Vector3.new(8, 2, 8),
			LV(p + Vector3.new(0, 1, 0)),
			Cr(90, 200, 255),
			Enum.Material.SmoothPlastic,
			{ Transparency = 1, CanCollide = false }
		)
		st:SetAttribute("RollSlot", i)
		rolls[i] = st
		rCyl(A, "EnclosBord", 0.45, 7.8, L(p.X, 0.32, p.Z), REF.PierreOmbre, Enum.Material.Cobblestone, true)
		-- 2026-12-18 nuit : le sable et la pierre chaude laissent la place aux AUTELS des socles de Roll (construits par
		-- le client, Controllers/SoclesFx) ; l'anneau de pierre marque la place réservée à chacun des 5 socles.
	end
	rPanneau(A, face(Vector3.new(36.2, 0.1, 18.6), VERS_GAUCHE), "Lézards", 3.6, 1.2)

	-- 15. Chemins de dalles irrégulières (entrée → cour des lézards → collecteur → habitats → stands)
	local centrePlace, rayonPlace = Vector3.new(0, 0, -2), 16.5
	local function chemin(ax: number, az: number, bx: number, bz: number, w: number)
		rChemin(A, rng, o, Vector3.new(ax, 0, az), Vector3.new(bx, 0, bz), w, SOL_Y)
	end
	chemin(-15, -57, -15, -43, 6)
	chemin(15, -57, 15, -43, 6)
	chemin(-27, -45, -27, -16, 4)
	chemin(-27, -16, -15.5, -6.5, 4)
	chemin(27, -40, 27, -16, 4)
	chemin(27, -16, 15.5, -6.5, 4)
	chemin(-16, 1, -36, 1, 4)
	chemin(-36, -14, -36, 16, 4)
	chemin(-36, -14, -37.5, -22, 4)
	chemin(16, 1, 35.5, 1, 4)
	chemin(35.5, -36, 35.5, 16, 4)
	chemin(22.5, 23, 22.5, 31, 4)
	-- vers chaque habitat au sol : du bord de la cour pavée au pied de l'escalier
	for i, p in pieds do
		if p.Z < TERRASSE_Z - 1.5 then
			local d = Vector3.new(p.X - centrePlace.X, 0, p.Z - centrePlace.Z)
			if d.Magnitude > rayonPlace + 1 then
				rChemin(
					A,
					rng,
					o,
					centrePlace + d.Unit * (rayonPlace - 0.5),
					Vector3.new(p.X, 0, p.Z),
					if i == 5 then 6 else 4,
					SOL_Y
				)
			end
		end
	end
	-- sur la terrasse : des escaliers latéraux vers les habitats du fond
	for _, c in
		{
			{ Vector3.new(-21, 0, 39.4), Vector3.new(-17.6, 0, 42.6) },
			{ Vector3.new(23, 0, 39.4), Vector3.new(26.5, 0, 43) },
			{ Vector3.new(26.5, 0, 43), Vector3.new(31, 0, 43) },
		}
	do
		rChemin(A, rng, o, c[1], c[2], 3.4, TERRASSE_Y)
	end

	-- 16. Végétation : arbres, cerisiers en fleurs, buissons, herbes hautes, rochers moussus, lierre, massifs
	rArbre(V, rng, L(45, SOL_Y, -46), 1.15, false)
	rArbre(V, rng, L(-30, SOL_Y, -21), 0.85, false) -- finalisation : déplacé de (-31,-34), il bloquait 2 pupitres
	-- 2026-12-18 nuit : arbre retiré (il cachait les socles de Roll). Construit hors du monde pour garder la même
	-- suite de tirages aléatoires (le reste du décor, biomes compris, ne bouge pas).
	rArbre(Instance.new("Folder"), rng, L(31.5, SOL_Y, -26), 0.85, false)
	rArbre(V, rng, L(-48, SOL_Y, 25), 1.1, false)
	rArbre(V, rng, L(48, SOL_Y, 24), 1.1, false)
	-- V253 : cerisiers déplacés de (±22, 9) vers (±30, -5) : ils cachaient les habitats 3, 4, 6 et 7 depuis l'apparition
	rArbre(V, rng, L(-30, SOL_Y, -5), 0.75, true)
	-- 2026-12-18 nuit : arbre retiré (il cachait les socles de Roll). Construit hors du monde pour garder la même
	-- suite de tirages aléatoires (le reste du décor, biomes compris, ne bouge pas).
	rArbre(Instance.new("Folder"), rng, L(30, SOL_Y, -5), 0.75, true)
	for _, b in
		{
			{ -50, -17, 0 },
			{ 33, -48, 0 },
			{ -49.5, -8, 1 },
			{ 49.5, -20, 1 },
			{ 49.5, 8, 1 },
			{ 38, -51, 0 },
			{ -31, 50, TERRASSE_Y },
			{ 24, 49.5, TERRASSE_Y },
			{ 14, 50, TERRASSE_Y },
		}
	do
		rBuisson(V, rng, L(b[1], b[3], b[2]), rng:NextNumber(0.9, 1.25), rng:NextNumber() < 0.6)
	end
	for _, t in
		{
			{ 43, -44, 0 },
			{ -29, -36, 0 },
			{ -46, 27, 0 },
			{ 46, 22, 0 },
			{ -36, 48, TERRASSE_Y },
			{ 30, 47, TERRASSE_Y },
		}
	do
		rTouffe(V, rng, L(t[1], t[3] + 0.05, t[2]), rng:NextNumber(0.9, 1.2))
	end
	for _, r in
		{
			{ -50.2, -2, 1, 1.1 },
			{ 50, -12, 1, 1 },
			{ 50.4, 6, 1, 0.85 },
			{ 38.5, -49.5, 0, 1 },
			{ 32, 50.5, TERRASSE_Y, 1 },
			{ -34, 51, TERRASSE_Y, 1.1 },
		}
	do
		rRocher(V, rng, L(r[1], r[3], r[2]), r[4], true)
	end
	rLierre(V, rng, face(Vector3.new(-52.25, 4, -6), VERS_DROITE), 4, 5.5)
	rLierre(V, rng, face(Vector3.new(-52.25, 4.6, 30), VERS_DROITE), 3, 4.5)
	rLierre(V, rng, face(Vector3.new(52.25, 4.5, -24), VERS_GAUCHE), 4, 5)
	rLierre(V, rng, face(Vector3.new(52.25, 4.2, 29), VERS_GAUCHE), 3.5, 4.5)
	rLierre(V, rng, face(Vector3.new(40, 4, -52.25), VERS_COUR), 3.5, 5)
	rLierre(V, rng, face(Vector3.new(-44, 1.25, TERRASSE_Z - 0.12), VERS_PLACE), 5, 2.2)
	rLierre(V, rng, face(Vector3.new(44, 1.25, TERRASSE_Z - 0.12), VERS_PLACE), 4, 2.2)
	-- massifs ronds bordés de pierres au bord de la cour pavée
	for _, s in { -1, 1 } do
		local p = Vector3.new(s * 17, 0, 8)
		rCyl(V, "MassifBord", 0.7, 4.2, L(p.X, 0.4, p.Z), REF.PierreOmbre, Enum.Material.Cobblestone, true)
		rCyl(V, "MassifTerre", 0.2, 3.6, L(p.X, 0.8, p.Z), REF.Terre, Enum.Material.Ground)
		rBoule(
			V,
			"MassifFeuillage",
			Vector3.new(2.6, 1.3, 2.6),
			L(p.X, 1.1, p.Z),
			REF.Feuilles[2],
			Enum.Material.LeafyGrass
		)
		for k = 0, 2 do
			local a = k / 3 * math.pi * 2
			rBoule(
				V,
				"Fleur",
				Vector3.one * 0.85,
				L(p.X + math.cos(a) * 1.2, 1.75, p.Z + math.sin(a) * 1.2),
				REF.Fleurs[(k + s + 2) % #REF.Fleurs + 1],
				Enum.Material.SmoothPlastic
			)
		end
	end

	-- 17. Lanternes de bois (verre ambré, sans PointLight : budget lumières)
	local function lanterne(x: number, z: number, dir: Vector3)
		local p = Vector3.new(x, if z >= TERRASSE_Z then TERRASSE_Y else SOL_Y, z)
		rLanterne(A, face(p, dir))
	end
	lanterne(-25.5, -12.5, VERS_DROITE)
	lanterne(25.5, -12.5, VERS_GAUCHE)
	lanterne(-24.5, 39.8, VERS_DROITE)
	lanterne(20, 40.5, VERS_GAUCHE)

	model.PrimaryPart = model:FindFirstChild("Sol") :: BasePart
	model:GetAttributeChangedSignal("Rebirths"):Connect(function()
		buildEvolution(model, origin, (model:GetAttribute("Rebirths") :: number?) or 0)
	end)
	local refs: BaseRefs = {
		index = index,
		model = model,
		origin = origin,
		collector = collector,
		sellZone = sell,
		panel = panel,
		slots = slots,
		incubators = incubators,
		rollStations = rolls,
		sign = sign,
	}
	return refs
end

-- ===== V312 (2026-12-19, retours du véritable test joueur) : base compacte COMMUNE aux quatre bases =====
-- Plan validé : PLAN_REORGANISATION_V312.md. Porte draconique (nom gravé, évolue avec les Renaissances) → apparition
-- entre les deux grands panneaux (client : UI/Pupitres) → collecteur magique au centre, vente dorée juste à droite,
-- cour des lézards à gauche → piste (PisteService) → 8 nids en double arc. Socles du Roll (client : SoclesFx) le long du
-- rempart droit, nids d'incubation le long du rempart gauche. Plus de forge, de donjon ni de texte flottant.
-- Pièces de gameplay identiques (noms, tailles, attributs) : Collecteur, ZoneVente, Incubateur<i>, Roll<i>,
-- Perchoir<i>, Vortex, PanneauAmeliorations, Enseigne. Cotes de construction (réduites ensuite par Layout.Echelle).
local V3 = {
	Ivoire = Color3.fromRGB(232, 222, 198),
	Rune = Color3.fromRGB(255, 176, 70),
	Magie = Color3.fromRGB(110, 220, 255),
	Violet = Color3.fromRGB(150, 100, 230),
	Banniere = Color3.fromRGB(170, 40, 50),
	Sable = Color3.fromRGB(222, 196, 140),
}

-- Tête de dragon sculptée (pierre), museau vers -Z de cf. s = échelle.
local function teteDragon(parent: Instance, cf: CFrame, s: number, pierre: Color3, yeux: Color3)
	local function p(nom: string, t: Vector3, c: CFrame, couleur: Color3, mat: Enum.Material)
		rPart(parent, nom, t * s, cf * CFrame.new(c.Position * s) * c.Rotation, couleur, mat)
	end
	p("Crane", Vector3.new(2.6, 2, 3), CFrame.new(0, 0, 0), pierre, Enum.Material.Slate)
	p("Museau", Vector3.new(1.8, 1.2, 2.4), CFrame.new(0, -0.2, -2.4), pierre, Enum.Material.Slate)
	p(
		"Machoire",
		Vector3.new(1.6, 0.5, 2.4),
		CFrame.new(0, -1.1, -2.1) * CFrame.Angles(math.rad(14), 0, 0),
		pierre,
		Enum.Material.Slate
	)
	p(
		"Arcade",
		Vector3.new(2.8, 0.5, 1),
		CFrame.new(0, 0.85, -1.2) * CFrame.Angles(math.rad(-12), 0, 0),
		pierre,
		Enum.Material.Slate
	)
	for _, sx in { -1, 1 } do
		p("Oeil", Vector3.new(0.45, 0.35, 0.2), CFrame.new(0.75 * sx, 0.45, -1.62), yeux, Enum.Material.Neon)
		p(
			"Corne",
			Vector3.new(0.5, 0.5, 2.6),
			CFrame.new(1 * sx, 1.1, 1.4) * CFrame.Angles(math.rad(28), math.rad(-14 * sx), 0),
			V3.Ivoire,
			Enum.Material.Marble
		)
		p("Croc", Vector3.new(0.22, 0.6, 0.22), CFrame.new(0.55 * sx, -0.95, -3.35), V3.Ivoire, Enum.Material.Marble)
		p(
			"Naseau",
			Vector3.new(0.3, 0.2, 0.2),
			CFrame.new(0.45 * sx, 0.12, -3.6),
			REF.PierreSombre,
			Enum.Material.Slate
		)
	end
end

-- Griffe sculptée qui monte de g (repère au sol) et se recourbe vers -Z. h = hauteur.
local function griffePieces(parent: Instance, g: CFrame, h: number, couleur: Color3)
	local w = h * 0.3
	rPart(
		parent,
		"GriffeBase",
		Vector3.new(w, h * 0.55, w),
		g * CFrame.new(0, h * 0.27, 0),
		REF.PierreSombre,
		Enum.Material.Slate,
		true
	)
	rPart(
		parent,
		"GriffeMilieu",
		Vector3.new(w * 0.8, h * 0.4, w * 0.8),
		g * CFrame.new(0, h * 0.68, -h * 0.1) * CFrame.Angles(math.rad(-30), 0, 0),
		couleur,
		Enum.Material.Marble
	)
	rPart(
		parent,
		"GriffePointe",
		Vector3.new(w * 0.55, h * 0.35, w * 0.55),
		g * CFrame.new(0, h * 0.92, -h * 0.32) * CFrame.Angles(math.rad(-68), 0, 0),
		couleur,
		Enum.Material.Marble
	)
end

-- V315 : griffe modelée dans Blender (talon d'ivoire sur un doigt de pierre écailleux) ; repli : assemblage de pièces.
local function griffe(parent: Instance, g: CFrame, h: number, couleur: Color3)
	local t: Sculptures.Teintes = {
		Griffe = { couleur = couleur, matiere = Enum.Material.Marble },
		Socle = { couleur = REF.PierreSombre, matiere = Enum.Material.Slate },
	}
	if not Sculptures.poser(parent, "Griffe", g, h * 1.1, t) then
		griffePieces(parent, g, h, couleur)
	end
end

-- V315 : tête de dragon modelée dans Blender (base posée en sol, museau vers -Z) ; repli : teteDragon (pièces).
local function teteSculptee(parent: Instance, sol: CFrame, taille: number, pierre: Color3, yeux: Color3)
	local t: Sculptures.Teintes = {
		Tete = { couleur = pierre, matiere = Enum.Material.Slate },
		Cornes = { couleur = V3.Ivoire, matiere = Enum.Material.Marble },
		Yeux = { couleur = yeux, matiere = Enum.Material.Neon },
	}
	if not Sculptures.poser(parent, "TeteDragon", sol, taille, t) then
		teteDragon(parent, sol * CFrame.new(0, taille * 0.27, 0), taille / 5.6, pierre, yeux)
	end
end

-- Anneau de rune au sol (seul le liseré lumineux dépasse). Diamètre d.
local function anneauRune(parent: Instance, cf: CFrame, d: number, couleur: Color3, pierre: Color3)
	local r = rCyl(parent, "AnneauRune", 0.06, d, cf * CFrame.new(0, 0.03, 0), couleur, Enum.Material.Neon)
	r.Transparency = 0.25
	rCyl(parent, "AnneauRuneCoeur", 0.08, d - 0.6, cf * CFrame.new(0, 0.05, 0), pierre, Enum.Material.Slate)
end

local function buildBaseV312(root: Instance, index: number): BaseRefs
	local origin = Layout.Bases[index]
	local o = origin
	local rng = Random.new(5200 + index)
	local model = Build.make("Model", { Name = "Base" .. index, Parent = root }) :: Model
	model:SetAttribute("ArchitectureReference", true)
	model:SetAttribute("DispositionV312", true)
	local A = Build.make("Folder", { Name = "Architecture", Parent = model }) :: Folder
	local V = Build.make("Folder", { Name = "Vegetation", Parent = model }) :: Folder
	local function L(x: number, y: number, z: number): CFrame
		return o * CFrame.new(x, y, z)
	end
	local function LA(p: Vector3, cible: Vector3): CFrame
		return o * CFrame.lookAt(p, cible)
	end
	local H = Layout.BaseSizeBrut.X / 2 -- 42
	local M = H - 1.1 -- axe des remparts
	local PORTE = 9 -- demi-ouverture de la porte

	-- 1. Sol et cour pavée (« Dalle » : teintée à chaque palier de Renaissance, buildEvolution)
	Build.part(model, "Sol", Layout.BaseSizeBrut, L(0, -0.4, 0), REF.Herbe, Enum.Material.LeafyGrass)
	Build.part(model, "Dalle", Vector3.new(58, 0.3, 46), L(0, 0.1, -8), REF.Dalle, Enum.Material.Cobblestone)
	rPart(A, "AlleePorte", Vector3.new(14, 0.3, 11), L(0, 0.08, -36), REF.Dalle, Enum.Material.Cobblestone, true)

	-- 2. Remparts bas crénelés, tours d'angle
	local function mur(a: Vector3, b: Vector3)
		local d = b - a
		local c = (a + b) / 2
		local cf = LA(Vector3.new(c.X, 2.5, c.Z), Vector3.new(c.X - d.Z, 2.5, c.Z + d.X))
		rPart(A, "Rempart", Vector3.new(d.Magnitude, 5, 2.2), cf, REF.Pierre, Enum.Material.Cobblestone, true)
		rPart(
			A,
			"Couronnement",
			Vector3.new(d.Magnitude + 0.3, 0.5, 2.8),
			cf * CFrame.new(0, 2.75, 0),
			REF.PierreSombre,
			Enum.Material.Slate
		)
		local n = math.max(1, math.floor(d.Magnitude / 3.4))
		for k = 0, n - 1, 2 do
			rPart(
				A,
				"Merlon",
				Vector3.new(1.5, 1.1, 2.2),
				cf * CFrame.new(-d.Magnitude / 2 + (k + 0.5) * d.Magnitude / n, 3.55, 0),
				REF.Pierre,
				Enum.Material.Cobblestone
			)
		end
	end
	mur(Vector3.new(-M, 0, -M), Vector3.new(-PORTE - 2, 0, -M))
	mur(Vector3.new(PORTE + 2, 0, -M), Vector3.new(M, 0, -M))
	mur(Vector3.new(-M, 0, M), Vector3.new(M, 0, M))
	mur(Vector3.new(-M, 0, -M), Vector3.new(-M, 0, M))
	mur(Vector3.new(M, 0, -M), Vector3.new(M, 0, M))
	for _, c in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
		local g = L(c[1] * M, 0, c[2] * M)
		rCyl(A, "Tour", 8, 6, g * CFrame.new(0, 4, 0), REF.Pierre, Enum.Material.Cobblestone, true)
		rCyl(A, "TourCouronne", 0.8, 6.8, g * CFrame.new(0, 8.4, 0), REF.PierreSombre, Enum.Material.Slate)
		rToitCone(A, g * CFrame.new(0, 8.8, 0), 3.6, 4.5, REF.Ardoise, 8)
		rPart(
			A,
			"TourBanniere",
			Vector3.new(1.8, 3.6, 0.15),
			LA(Vector3.new(c[1] * (M - 2.1), 5, c[2] * (M - 2.1)), Vector3.new(0, 5, 0)) * CFrame.new(0, 0, -0.1),
			V3.Banniere,
			Enum.Material.Fabric
		)
	end

	-- 3. PORTE DRACONIQUE : deux piliers à tête de dragon, linteau gravé du nom du propriétaire, arc de runes, braseros.
	-- Évolue à chaque Renaissance (gemmes, flammes, ailes sculptées au palier 3) : majPorte plus bas.
	local zP = -M
	local avantPorte: { [Instance]: boolean } = {} -- V324 : pièces déjà là (le reste = la porte, remplaçable par le crâne)
	for _, c in A:GetDescendants() do
		avantPorte[c] = true
	end
	for _, sx in { -1, 1 } do
		local x = sx * (PORTE + 1.8)
		rPart(A, "PilierSocle", Vector3.new(5, 1.4, 5), L(x, 0.7, zP), REF.PierreSombre, Enum.Material.Slate, true)
		rPart(A, "Pilier", Vector3.new(3.8, 10, 3.8), L(x, 6.4, zP), REF.Pierre, Enum.Material.Cobblestone, true)
		rPart(A, "PilierChapiteau", Vector3.new(4.6, 0.8, 4.6), L(x, 11.8, zP), REF.PierreSombre, Enum.Material.Slate)
		teteSculptee(
			A,
			LA(Vector3.new(x, 12.2, zP - 0.4), Vector3.new(x * 0.6, 12.2, zP - 10)),
			6.2,
			REF.Pierre,
			V3.Rune
		)
		-- V315 : pilier sculpté (bagues de pierre, rune verticale gravée en façade, deux griffes qui l'agrippent)
		for _, yb in { 3.4, 9.6 } do
			rPart(A, "PilierBague", Vector3.new(4.15, 0.5, 4.15), L(x, yb, zP), REF.PierreSombre, Enum.Material.Slate)
		end
		local runeP =
			rPart(A, "PilierRune", Vector3.new(0.9, 4.6, 0.08), L(x, 6.5, zP - 1.93), V3.Rune, Enum.Material.Neon)
		runeP.Transparency = 0.3
		for _, dx in { -1.25, 1.25 } do
			local pied = L(x + dx, 1.4, zP - 2.7)
			griffe(A, CFrame.lookAt(pied.Position, L(x, 1.4, zP).Position), 2.6, V3.Ivoire)
		end
		rPart(
			A,
			"PorteBanniere",
			Vector3.new(2.6, 6, 0.15),
			L(x - sx * 1.97, 6.6, zP + 1.2) * CFrame.Angles(0, math.pi / 2, 0),
			V3.Banniere,
			Enum.Material.Fabric
		)
		rPart(
			A,
			"PorteBanniereOr",
			Vector3.new(2.7, 0.35, 0.18),
			L(x - sx * 1.99, 3.7, zP + 1.2) * CFrame.Angles(0, math.pi / 2, 0),
			REF.Or,
			Enum.Material.Foil
		)
	end
	rPart(
		A,
		"Linteau",
		Vector3.new(2 * PORTE + 7.6, 2.6, 3.4),
		L(0, 11.4, zP),
		REF.Pierre,
		Enum.Material.Cobblestone,
		true
	)
	rPart(
		A,
		"LinteauCorniche",
		Vector3.new(2 * PORTE + 8.4, 0.6, 4),
		L(0, 12.95, zP),
		REF.PierreSombre,
		Enum.Material.Slate
	)
	for _, sx in { -1, 1 } do -- écoinçons de l'arc
		rCoin(
			A,
			"Ecoincon",
			Vector3.new(3, 2.6, 3.4),
			L(sx * (PORTE - 1.5), 8.8, zP) * CFrame.Angles(0, sx * math.pi / 2, math.pi),
			REF.Pierre,
			Enum.Material.Cobblestone
		)
	end
	local arc =
		rPart(A, "ArcRunes", Vector3.new(2 * PORTE - 2, 0.25, 0.3), L(0, 10, zP - 1.75), V3.Rune, Enum.Material.Neon)
	arc.Transparency = 0.1
	local plaque =
		rPart(A, "PlaqueNom", Vector3.new(15, 2, 0.35), L(0, 11.4, zP - 1.85), REF.PierreClaire, Enum.Material.Slate)
	local nomAvant = rTexte(plaque, Enum.NormalId.Front, "Base libre", 160)
	local plaqueDos = rPart(
		A,
		"PlaqueNomCour",
		Vector3.new(15, 2, 0.35),
		L(0, 11.4, zP + 1.85),
		REF.PierreClaire,
		Enum.Material.Slate
	)
	local nomArriere = rTexte(plaqueDos, Enum.NormalId.Back, "Base libre", 120)
	local gemmes: { Part } = {}
	for k = -2, 2 do
		local gm = rBoule(
			A,
			"GemmePorte",
			Vector3.new(1, 1, 1),
			L(k * 3.6, 13.6, zP - 1.4),
			REF.PierreSombre,
			Enum.Material.Glass
		)
		table.insert(gemmes, gm)
	end
	local flammes: { Part } = {}
	for _, sx in { -1, 1 } do
		local f = rBrasero(A, L(sx * (PORTE + 5.4), 0, zP - 3.2), 3.4)
		table.insert(flammes, f)
		Build.light(f, REF.Flamme, 14, 0.9)
	end
	local ailes = Build.make("Folder", { Name = "AilesPorte", Parent = A }) :: Folder
	for _, sx in { -1, 1 } do
		for k = 0, 2 do
			local w = rCoin(
				ailes,
				"AileSculptee",
				Vector3.new(0.4, 3.2 - k * 0.7, 4 - k * 0.6),
				L(sx * (PORTE + 4.6 + k * 1.6), 13.4 + k * 0.5, zP) * CFrame.Angles(0, sx * math.pi / 2, 0),
				REF.Pierre,
				Enum.Material.Slate
			)
			w.Transparency = 1
		end
	end
	local function majPorte(rebirths: number)
		local stade = VortexStages.forRebirths(math.max(rebirths, 0)).core
		for k, gm in gemmes do
			local allumee = rebirths >= k * 2 - 1 -- 1 gemme aux Renaissances 1, 3, 5, 7, 9
			gm.Color = if allumee then stade else REF.PierreSombre
			gm.Material = if allumee then Enum.Material.Neon else Enum.Material.Glass
		end
		arc.Color = if rebirths >= 1 then stade else V3.Rune
		for _, f in flammes do
			f.Color = if rebirths >= 6 then stade else REF.Flamme
		end
		for _, w in ailes:GetChildren() do
			(w :: BasePart).Transparency = if rebirths >= 3 then 0 else 1
		end
	end
	-- V324 (brief §11) : ENTRÉE EN CRÂNE DE DRAGON (blender/v324/entree_crane, installée dans
	-- ReplicatedStorage.Assets.EntreeCrane par tools/studio/install_entree_crane_v324.luau). La gueule ouverte est le
	-- passage ; la porte V312 devient invisible mais garde ses collisions (piliers et linteau = bords de la gueule) ;
	-- nom du propriétaire gravé sur la plaque du front ; variantes : Renaissance 1 cornes d'or, 3 runes, 6 couronne.
	-- Sans l'asset (Lune, autre place) : porte V312 inchangée.
	local assetsRS = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
	local craneModele = assetsRS and assetsRS:FindFirstChild("EntreeCrane")
	local crane: Model? = nil
	local nomCrane: TextLabel? = nil
	if craneModele and craneModele:IsA("Model") then
		for _, c in A:GetDescendants() do
			if not avantPorte[c] then
				if c:IsA("BasePart") then
					c.Transparency = 1
					c.CastShadow = false
					-- V324 corrections : le linteau invisible arrêtait les dragons en vol sous les cornes du crâne ; les
					-- piliers restent un bord de gueule à pied, mais une monture les traverse (groupe « PorteCrane »)
					if c.Name == "Linteau" then
						c.CanCollide = false
					elseif c.CanCollide then
						c.CollisionGroup = GROUPE_PORTE
					end
				elseif c:IsA("Light") or c:IsA("ParticleEmitter") or c:IsA("SurfaceGui") or c:IsA("Fire") then
					(c :: any).Enabled = false
				end
			end
		end
		local cr = craneModele:Clone()
		cr.Name = "EntreeCrane"
		cr:PivotTo(L(0, 0, zP))
		for _, d in cr:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
			end
		end
		local pl = cr:FindFirstChild("Plaque", true)
		if pl and pl:IsA("BasePart") then
			nomCrane = rTexte(pl, Enum.NormalId.Front, "Base libre", 160)
		end
		cr.Parent = model
		crane = cr
		ailes:ClearAllChildren() -- les ailes sculptées de la porte ne réapparaissent pas au palier 3
	end
	local function majCrane(rebirths: number)
		if not crane then
			return
		end
		local stade = VortexStages.forRebirths(math.max(rebirths, 0)).core
		for _, d in crane:GetDescendants() do
			if d:IsA("BasePart") then
				local n = d.Name
				if n == "Variante1_CornesOr" then
					d.Transparency = if rebirths >= 1 then 0 else 1
				elseif n == "Variante2_Runes" then
					d.Transparency = if rebirths >= 3 then 0.1 else 1
					d.Color = stade
				elseif n == "Variante3_Couronne" or n == "Variante3_Gemme" then
					d.Transparency = if rebirths >= 6 then 0 else 1
					if n == "Variante3_Gemme" then
						d.Color = stade
					end
				elseif n == "Runes" or n == "Yeux" then
					d.Color = if rebirths >= 1 then stade else V3.Rune
				end
			end
		end
	end
	majPorte(0)
	majCrane(0)
	model:GetAttributeChangedSignal("Rebirths"):Connect(function()
		local r = (model:GetAttribute("Rebirths") :: number?) or 0
		majPorte(r)
		majCrane(r)
		if crane then -- la porte invisible ne se rallume pas aux Renaissances
			for _, g in gemmes do
				g.Transparency = 1
			end
		end
	end)
	-- BaseRefs.sign (BaseService y écrit « Base de … ») : billboard DÉSACTIVÉ, recopié sur le linteau gravé
	local signPart = Build.part(
		model,
		"Enseigne",
		Vector3.new(1, 1, 1),
		L(0, 13, zP),
		Color3.new(),
		nil,
		{ Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }
	)
	local sign = Build.billboard(signPart, "Base libre", Color3.new(1, 1, 1), UDim2.fromOffset(300, 60), Vector3.zero)
	sign.Enabled = false
	local signLabel = sign:FindFirstChild("Label") :: TextLabel
	signLabel:GetPropertyChangedSignal("Text"):Connect(function()
		nomAvant.Text = signLabel.Text
		nomArriere.Text = signLabel.Text
		if nomCrane then
			nomCrane.Text = signLabel.Text
		end
	end)

	-- 4. Apparition : cercle de runes entre les deux panneaux
	local sp = Layout.LocalBrut.Spawn
	anneauRune(A, L(sp.X, 0.25, sp.Z), 7.4, V3.Magie, REF.PierreClaire)

	-- 5. Panneau d'améliorations (pièce invisible, les deux grands panneaux sont construits par le client)
	local panel = Build.part(
		model,
		"PanneauAmeliorations",
		Vector3.new(16, 12, 1.2),
		L(Layout.LocalBrut.UpgradePanel.X, 7, Layout.LocalBrut.UpgradePanel.Z),
		Color3.new(),
		nil,
		{ Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }
	)

	-- 6. COLLECTEUR MAGIQUE : bassin taillé (pièce « Collecteur », orbes empilées dedans par ProductionService), margelle
	-- à liseré lumineux, quatre griffes d'ivoire, cristal flottant (la tornade y plonge), compteur gravé.
	local col = Layout.LocalBrut.Collector
	local collector = Build.part(
		model,
		"Collecteur",
		Vector3.new(12, 1, 8),
		L(col.X, col.Y, col.Z),
		REF.PierreSombre,
		Enum.Material.Slate
	)
	-- V315 : bassin draconique en ellipse (12 blocs de margelle à liseré de runes et crocs d'ivoire), eau magique,
	-- trois griffes sculptées qui portent le cristal, amas de cristaux, orbes en orbite (animées par le client :
	-- Controllers/OrbitesFx). La pièce « Collecteur » (gameplay) devient le fond invisible du bassin.
	collector.Transparency = 1
	local NM = 12
	local function bord(k: number): Vector3
		local a = k * 2 * math.pi / NM
		return Vector3.new(col.X + math.cos(a) * 7, 1, col.Z + math.sin(a) * 5)
	end
	for k = 0, NM - 1 do
		local p1, p2 = bord(k), bord(k + 1)
		local cfM = LA((p1 + p2) / 2, p2)
		local long = (p2 - p1).Magnitude + 0.45
		rPart(
			A,
			"Margelle",
			Vector3.new(1.4, 1.8, long),
			cfM,
			if k % 2 == 0 then REF.PierreClaire else REF.Pierre,
			Enum.Material.Slate,
			true
		)
		local li = rPart(
			A,
			"MargelleRune",
			Vector3.new(1.45, 0.16, long - 0.3),
			cfM * CFrame.new(0, 0.95, 0),
			V3.Magie,
			Enum.Material.Neon
		)
		li.Transparency = 0.2
		if k % 3 == 1 then
			rPart(
				A,
				"MargelleCroc",
				Vector3.new(0.55, 1.1, 0.55),
				cfM * CFrame.new(0, 1.45, 0) * CFrame.Angles(0, math.rad(45), 0),
				V3.Ivoire,
				Enum.Material.Marble
			)
		end
	end
	rPart(A, "FondBassin", Vector3.new(10.6, 0.3, 7), L(col.X, 0.35, col.Z), REF.RocheSombre, Enum.Material.Slate)
	local eau =
		rPart(A, "EauMagique", Vector3.new(10.4, 0.12, 6.8), L(col.X, 0.62, col.Z), V3.Magie, Enum.Material.Glass)
	eau.Transparency = 0.35
	rCyl(A, "PiedCristal", 1.1, 3, L(col.X, 1.05, col.Z), REF.PierreSombre, Enum.Material.Slate)
	anneauRune(A, L(col.X, 1.6, col.Z), 3.4, V3.Magie, REF.PierreOmbre)
	for k = 0, 2 do -- trois griffes qui enserrent le cristal flottant
		local a = k * 2 * math.pi / 3 + math.pi / 6
		local pied = L(col.X + math.cos(a) * 2.3, 1.6, col.Z + math.sin(a) * 2.3)
		griffe(A, CFrame.lookAt(pied.Position, L(col.X, 1.6, col.Z).Position), 4.6, V3.Ivoire)
	end
	for _, c in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
		rCristaux(A, L(col.X + c[1] * 5.6, 1.9, col.Z + c[2] * 3.1), if c[2] > 0 then V3.Magie else V3.Violet, 0.5)
	end
	local cristal = rPart(
		model,
		"CristalCollecteur",
		Vector3.new(1.3, 2.4, 1.3),
		L(col.X, 6.6, col.Z) * CFrame.Angles(0, math.rad(45), math.rad(8)),
		V3.Magie,
		Enum.Material.Glass
	)
	cristal.Transparency = 0.15
	Build.light(cristal, V3.Magie, 16, 1.1)
	local centreOrbite = L(col.X, 5.4, col.Z).Position
	for k = 0, 5 do
		local orbe = rBoule(
			A,
			"OrbeOrbite",
			Vector3.one * (if k % 2 == 0 then 0.75 else 0.55),
			CFrame.new(centreOrbite),
			if k % 3 == 0 then REF.Or else V3.Magie,
			Enum.Material.Neon
		)
		orbe:SetAttribute("Orbite", true)
		orbe:SetAttribute("OrbiteCentre", centreOrbite)
		orbe:SetAttribute("OrbiteRayon", 2.9 + (k % 2) * 0.7)
		orbe:SetAttribute("OrbiteVitesse", 0.9 + (k % 3) * 0.15)
		orbe:SetAttribute("OrbitePhase", k * math.pi / 3)
		orbe:SetAttribute("OrbiteHoule", 0.7)
	end
	local compteur = rPart(
		A,
		"CompteurCollecteur",
		Vector3.new(5.6, 1.1, 0.3),
		L(col.X, 1.25, col.Z - 5.3) * CFrame.Angles(math.rad(-15), 0, 0),
		REF.PierreClaire,
		Enum.Material.Slate
	)
	local compteurTexte = rTexte(compteur, Enum.NormalId.Front, "Collecteur · 0 orbe", 90)
	collector:GetAttributeChangedSignal("Count"):Connect(function()
		local n = (collector:GetAttribute("Count") :: number?) or 0
		compteurTexte.Text = "Collecteur · " .. n .. (if n > 1 then " orbes" else " orbe")
	end)

	-- 7. VENTE (V324, brief §10) : la maison de vente est remplacée par un TAPIS DE VENTE vert, ouvert et compact.
	-- Marcher dessus vend tout le sac (HarvestService, sans touche). Pièce de gameplay « ZoneVente » = le tapis lui-même
	-- (plat, au ras du sol) ; bordure de pierre taillée et d'or, grande pièce d'or gravée au centre, runes et cristaux
	-- verts aux angles, petite stèle gravée « Vente » tournée vers l'apparition.
	local sz = Layout.LocalBrut.SellZone
	local VERT = Color3.fromRGB(46, 160, 82)
	local VERT_CLAIR = Color3.fromRGB(110, 230, 140)
	local sell =
		Build.part(model, "ZoneVente", Vector3.new(12, 0.36, 8), L(sz.X, 0.2, sz.Z), VERT, Enum.Material.Fabric)
	sell:SetAttribute("TapisVente", true)
	rPart(A, "TapisCadreOr", Vector3.new(12.8, 0.34, 8.8), L(sz.X, 0.17, sz.Z), REF.Or, Enum.Material.Foil)
	rPart(
		A,
		"TapisCadrePierre",
		Vector3.new(14, 0.28, 10),
		L(sz.X, 0.14, sz.Z),
		REF.PierreClaire,
		Enum.Material.Slate,
		true
	)
	-- grande pièce d'or au centre, gravée d'une couronne de runes
	rCyl(A, "TapisPiece", 0.08, 4.4, L(sz.X, 0.42, sz.Z), REF.Or, Enum.Material.Foil)
	rCyl(A, "TapisPieceCoeur", 0.1, 2.6, L(sz.X, 0.44, sz.Z), Color3.fromRGB(255, 214, 90), Enum.Material.Neon)
	for k = 0, 7 do
		local a = k * math.pi / 4
		rPart(
			A,
			"TapisRune",
			Vector3.new(0.5, 0.06, 0.5),
			L(sz.X + math.cos(a) * 3.4, 0.4, sz.Z + math.sin(a) * 2.6) * CFrame.Angles(0, a + math.rad(45), 0),
			VERT_CLAIR,
			Enum.Material.Neon
		)
	end
	-- motif médiéval : bandes dorées le long des grands côtés
	for _, dz in { -3.3, 3.3 } do
		rPart(A, "TapisFrise", Vector3.new(10.4, 0.05, 0.35), L(sz.X, 0.4, sz.Z + dz), REF.Or, Enum.Material.Foil)
	end
	-- cristaux verts aux quatre angles, posés sur de petits rochers
	for _, c in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
		local x, z = sz.X + c[1] * 6.6, sz.Z + c[2] * 4.6
		rPart(
			A,
			"TapisRoc",
			Vector3.new(1.5, 0.7, 1.5),
			L(x, 0.35, z) * CFrame.Angles(0, 0.6, 0),
			REF.PierreClaire,
			Enum.Material.Rock
		)
		for h = 0, 2 do
			rPart(
				A,
				"TapisCristal",
				Vector3.new(0.45, 1.4 + h * 0.5, 0.45),
				L(x + (h - 1) * 0.3, 1.1 + h * 0.2, z)
					* CFrame.Angles(math.rad((h - 1) * 14), h, math.rad((h - 1) * -10)),
				VERT_CLAIR,
				Enum.Material.Neon
			)
		end
	end
	local stele = rPart(
		A,
		"TapisStele",
		Vector3.new(3.6, 1.6, 0.5),
		L(sz.X, 0.8, sz.Z - 5.6),
		REF.PierreClaire,
		Enum.Material.Slate,
		true
	)
	rTexte(stele, Enum.NormalId.Front, "Vente", 120)

	-- 8. Cour des lézards (reprise des orbes) : bain de sable cerclé de pierres, paniers, abreuvoir
	local cz = Vector3.new(-16.5, 0, -7.5)
	rCyl(A, "CourLezards", 0.2, 11, L(cz.X, 0.3, cz.Z), V3.Sable, Enum.Material.Sand, true)
	for k = 0, 11 do
		local a = k * math.pi / 6
		rRocher(A, rng, L(cz.X + math.cos(a) * 5.8, 0, cz.Z + math.sin(a) * 5.8), 0.45, k % 3 == 0)
	end
	for k = -1, 1 do
		rCyl(A, "Panier", 1.1, 2, L(cz.X + k * 2.6, 0.95, cz.Z + 2.4), REF.Paille, Enum.Material.WoodPlanks)
	end
	rPart(A, "Abreuvoir", Vector3.new(4, 0.9, 1.6), L(cz.X, 0.75, cz.Z - 2.6), REF.PierreClaire, Enum.Material.Slate)
	rPart(A, "AbreuvoirEau", Vector3.new(3.4, 0.1, 1.1), L(cz.X, 1.22, cz.Z - 2.6), REF.Eau, Enum.Material.Glass)

	-- 9. Repère du vortex (la tornade est construite par le client : VortexFx)
	Build.part(
		model,
		"Vortex",
		Vector3.new(2, 2, 2),
		L(Layout.LocalBrut.Vortex.X, Layout.LocalBrut.Vortex.Y, Layout.LocalBrut.Vortex.Z),
		Color3.new(1, 1, 1),
		nil,
		{ Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }
	)

	-- 10. Autel de fusion (modèle Blender inchangé), le long du rempart gauche, près de l'entrée
	buildFusionStation(model, index, true)

	-- 11. NIDS D'INCUBATION : roche, couronne de branches tressées, paille, trois griffes d'ivoire autour de l'œuf,
	-- cristaux, anneau de runes, lueur de la couleur de l'œuf, pierre gravée du temps restant (mise à jour ci-dessous).
	-- Pièce « Incubateur<i> » inchangée (invisible ; l'œuf repose à part.Position.Y + 0,3, EggService.showIncubating).
	local incubators: { BasePart } = {}
	local plaquesNid: { TextLabel } = {}
	for i = 1, GameConfig.Eggs.MaxIncubators do
		local p = Layout.incubatorLocalBrut(i)
		local g = LA(Vector3.new(p.X, 0, p.Z), Vector3.new(0, 0, p.Z))
		local inc = Build.shape(
			model,
			"Incubateur" .. i,
			Enum.PartType.Cylinder,
			Vector3.new(3, 8, 8),
			L(p.X, p.Y + 1.5, p.Z) * ROT_Z,
			Cr(255, 160, 80),
			Enum.Material.SmoothPlastic
		)
		inc.Transparency = 1
		inc.CanCollide = false
		inc:SetAttribute("Incubator", i)
		incubators[i] = inc
		anneauRune(A, g * CFrame.new(0, 0.15, 0), 9.4, V3.Rune, REF.PierreOmbre)
		-- V315 : nid NATUREL. Roche moussue, lit de mousse et de paille au niveau exact où repose l'œuf (y 2,8 :
		-- Incubateur à y 2,5, œuf posé à +0,3), couronne de branches tressées basse (l'œuf reste entièrement visible).
		rCyl(A, "NidTerre", 0.3, 8.6, g * CFrame.new(0, 0.15, 0), REF.Terre, Enum.Material.Ground)
		rCyl(A, "NidRoche", 2.3, 6.6, g * CFrame.new(0, 1.15, 0), REF.Roche, Enum.Material.Rock, true)
		rCyl(A, "NidMousse", 0.3, 6.9, g * CFrame.new(0, 2.2, 0), REF.HerbeSombre, Enum.Material.Grass)
		rCyl(A, "NidPaille", 0.4, 4.6, g * CFrame.new(0, 2.6, 0), REF.Paille, Enum.Material.Sand)
		for k = 0, 2 do
			rRocher(A, rng, g * CFrame.Angles(0, k * 2.1 + 0.4, 0) * CFrame.new(3.6, 0, 0), 0.42, true)
		end
		for k = 0, 11 do
			local a = k * math.pi / 6
			rPart(
				A,
				"NidBranche",
				Vector3.new(0.45, 0.45, 2.2),
				g
					* CFrame.Angles(0, a, 0)
					* CFrame.new(2.75, 2.75 + (k % 2) * 0.18, 0)
					* CFrame.Angles(0, 0, math.rad(14)),
				if k % 2 == 0 then REF.Bois else REF.BoisSombre,
				Enum.Material.Wood
			)
		end
		for k = 0, 2 do
			-- audit (F31) : une griffe se dressait juste devant la pierre gravée ; l'avant du nid reste libre
			local a = k * 2 * math.pi / 3
			local pied = g * CFrame.Angles(0, a, 0) * CFrame.new(0, 0, 3.9)
			griffe(
				A,
				CFrame.lookAt(pied.Position, g.Position + Vector3.new(0, pied.Position.Y - g.Position.Y, 0)),
				5.2,
				V3.Ivoire
			)
		end
		rCristaux(A, g * CFrame.new(-3.4, 0.4, 2.6), V3.Violet, 0.55)
		rCristaux(A, g * CFrame.new(3.4, 0.4, 2.6), V3.Magie, 0.45)
		local lueurPart = rPart(
			A,
			"NidLueur",
			Vector3.new(0.2, 0.2, 0.2),
			g * CFrame.new(0, 3.4, 0),
			Color3.new(),
			Enum.Material.SmoothPlastic
		)
		lueurPart.Transparency = 1
		local lueur = Build.light(lueurPart, V3.Rune, 12, 0.5)
		-- V315 : effets d'incubation (seulement quand un œuf couve) : étincelles qui montent de la couleur de la
		-- rareté et trois lucioles en orbite autour de l'œuf (Controllers/OrbitesFx).
		local etincelles = Instance.new("ParticleEmitter")
		etincelles.Name = "Incubation"
		etincelles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		etincelles.Rate = 6
		etincelles.Lifetime = NumberRange.new(1.2, 2)
		etincelles.Speed = NumberRange.new(1, 2)
		etincelles.SpreadAngle = Vector2.new(25, 25)
		etincelles.Size = NumberSequence.new(0.35, 0)
		etincelles.LightEmission = 0.8
		etincelles.Enabled = false
		etincelles.Parent = lueurPart
		local lucioles: { BasePart } = {}
		local centreNid = (g * CFrame.new(0, 3.9, 0)).Position
		for k = 0, 2 do
			local l = rBoule(A, "Luciole", Vector3.one * 0.35, CFrame.new(centreNid), V3.Rune, Enum.Material.Neon)
			l.Transparency = 1
			l:SetAttribute("Orbite", true)
			l:SetAttribute("OrbiteCentre", centreNid)
			l:SetAttribute("OrbiteRayon", 2)
			l:SetAttribute("OrbiteVitesse", 1.3)
			l:SetAttribute("OrbitePhase", k * 2 * math.pi / 3)
			l:SetAttribute("OrbiteHoule", 0.5)
			table.insert(lucioles, l)
		end
		local function majIncubation()
			local r = inc:GetAttribute("EggRarity") :: string?
			local c = if r then Catalog.rarityTexte(r) else V3.Rune
			lueur.Color = c
			lueur.Brightness = if r then 1.2 else 0.5
			etincelles.Enabled = r ~= nil
			etincelles:SetAttribute("Actif", r ~= nil)
			etincelles.Color = ColorSequence.new(c)
			for _, l in lucioles do
				l.Color = c
				l.Transparency = if r then 0 else 1
			end
		end
		inc:GetAttributeChangedSignal("EggRarity"):Connect(majIncubation)
		majIncubation()
		local pierre = rPart(
			A,
			"PierreNid",
			Vector3.new(3.6, 1.4, 0.35),
			g * CFrame.new(0, 0.9, -4.8) * CFrame.Angles(math.rad(-22), 0, 0),
			REF.PierreClaire,
			Enum.Material.Slate
		)
		plaquesNid[i] = rTexte(pierre, Enum.NormalId.Front, "Libre", 70)
	end
	task.spawn(function() -- temps restant gravé (une fois par seconde, 3 nids par base)
		while model.Parent do
			for i, inc in incubators do
				local pret = inc:GetAttribute("ReadyAt") :: number?
				local t = plaquesNid[i]
				if not pret then
					t.Text = "Libre"
				else
					local reste = pret - os.time()
					t.Text = if reste <= 0
						then "Prêt à éclore !"
						elseif reste >= 3600 then string.format("%d h %02d", reste // 3600, reste % 3600 // 60)
						else string.format("%d:%02d", reste // 60, reste % 60)
				end
			end
			task.wait(1)
		end
	end)

	-- 12. Socles du Roll : places réservées (les autels sont construits par le client, Controllers/SoclesFx)
	local rolls: { BasePart } = {}
	for i = 1, GameConfig.Roll.MaxRollSlots do
		local p = Layout.rollLocalBrut(i)
		local st = Build.part(
			model,
			"Roll" .. i,
			Vector3.new(8, 2, 8),
			L(p.X, p.Y + 1, p.Z),
			Cr(90, 200, 255),
			Enum.Material.SmoothPlastic,
			{ Transparency = 1, CanCollide = false }
		)
		st:SetAttribute("RollSlot", i)
		rolls[i] = st
	end
	rPart(A, "AlleeRoll", Vector3.new(9, 0.26, 52), L(33, 0.17, -10), REF.Dalle, Enum.Material.Cobblestone, true)

	-- 13. HABITATS en double arc (Shared/Config/HabitatsVol) : nid ouvert tourné vers le collecteur (décollage vertical).
	-- Fermé : seule une dalle scellée au ras du sol (rune et cadenas) ; tout le nid apparaît quand il est débloqué.
	local slots: { BasePart } = {}
	for i = 1, nbHabitats() do
		local h = HabitatsVol.habitatBrut(i)
		local hab = Build.make("Model", { Name = "Habitat" .. i, Parent = model }) :: Model
		local ouvertF = Build.make("Folder", { Name = "Ouvert", Parent = hab }) :: Folder
		local sceauF = Build.make("Folder", { Name = "Sceau", Parent = hab }) :: Folder
		local frame = LA(Vector3.new(h.x, 0, h.z), Vector3.new(col.X, 0, col.Z))
		local sol = h.sol
		if sol > 2 then
			rCyl(
				ouvertF,
				"Promontoire",
				sol - 0.3,
				11.5,
				frame * CFrame.new(0, (sol - 0.3) / 2, 0),
				REF.Roche,
				Enum.Material.Slate,
				true
			)
			for k = 0, 4 do
				rRocher(ouvertF, rng, frame * CFrame.Angles(0, k * 1.3, 0) * CFrame.new(5.8, 0, 0), 0.7, k % 2 == 0)
			end
		else
			rCyl(
				ouvertF,
				"Socle",
				sol - 0.3,
				11,
				frame * CFrame.new(0, (sol - 0.3) / 2, 0),
				REF.PierreSombre,
				Enum.Material.Slate,
				true
			)
		end
		rCyl(
			hab,
			"Dalle" .. i,
			0.4,
			10.2,
			frame * CFrame.new(0, sol - 0.2, 0),
			REF.PierreClaire,
			Enum.Material.Cobblestone,
			true
		)
		rCyl(ouvertF, "LitPaille", 0.2, 8, frame * CFrame.new(0, sol + 0.05, 0), REF.Paille, Enum.Material.Sand)
		for k = 0, 13 do
			local a = k * math.pi / 7
			rPart(
				ouvertF,
				"Branche",
				Vector3.new(0.7, 0.7, 2.9),
				frame
					* CFrame.Angles(0, a, 0)
					* CFrame.new(4.55, sol + 0.4 + (k % 2) * 0.3, 0)
					* CFrame.Angles(0, 0, math.rad(22)),
				if k % 2 == 0 then REF.Bois else REF.BoisSombre,
				Enum.Material.Wood
			)
		end
		for _, sx in { -1, 1 } do -- deux griffes basses à l'arrière : rien au-dessus du lit (envol libre)
			local pied = frame * CFrame.new(sx * 3.6, sol, 4.4)
			griffe(ouvertF, CFrame.lookAt(pied.Position, (frame * CFrame.new(0, sol, 0)).Position), 4.2, V3.Ivoire)
		end
		rCristaux(ouvertF, frame * CFrame.new(0, sol, 5.4), if i % 2 == 0 then V3.Magie else V3.Violet, 0.6)
		-- pas de PointLight par nid (budget de 12 lumières par base) : le cristal néon suffit
		if i <= 2 then -- V315 : les deux premiers habitats mis en valeur (anneau d'or au sol, deux fanions)
			anneauRune(ouvertF, frame * CFrame.new(0, 0.08, 0), 13, REF.Or, REF.PierreOmbre)
			for _, sx in { -1, 1 } do
				local m = frame * CFrame.new(sx * 5.4, 0, 3.4)
				rCyl(ouvertF, "MatFanion", 7.4, 0.35, m * CFrame.new(0, 3.7, 0), REF.BoisSombre, Enum.Material.Wood)
				rBoule(ouvertF, "MatPommeau", Vector3.one * 0.7, m * CFrame.new(0, 7.5, 0), REF.Or, Enum.Material.Foil)
				rPart(
					ouvertF,
					"Fanion",
					Vector3.new(1.9, 3, 0.1),
					m * CFrame.new(-sx * 1.05, 5.7, 0),
					if i == 1 then V3.Banniere else REF.Bleu,
					Enum.Material.Fabric
				)
				rPart(
					ouvertF,
					"FanionOr",
					Vector3.new(1.9, 0.25, 0.12),
					m * CFrame.new(-sx * 1.05, 4.15, 0),
					REF.Or,
					Enum.Material.Foil
				)
			end
		end
		-- V315 : emplacement scellé NATUREL (plus de disque rose) : terre et mousse cerclées de pierres, racines
		-- croisées, menhir gravé d'une rune qui luit faiblement. Tout disparaît quand l'habitat est débloqué.
		rCyl(sceauF, "SceauTerre", 0.2, 8.4, frame * CFrame.new(0, 0.12, 0), REF.Terre, Enum.Material.Ground)
		rCyl(sceauF, "SceauMousse", 0.22, 6, frame * CFrame.new(0.7, 0.18, 0.5), REF.HerbeSombre, Enum.Material.Grass)
		for k = 0, 4 do
			local a = k * 2 * math.pi / 5 + 0.3
			rPart(
				sceauF,
				"SceauPierre",
				Vector3.new(1.5, 0.8 + (k % 3) * 0.3, 1.2),
				frame * CFrame.Angles(0, a, 0) * CFrame.new(3.9, 0.35, 0) * CFrame.Angles(0.15, 0.7, 0.1),
				if k % 2 == 0 then REF.Roche else REF.RocheSombre,
				Enum.Material.Rock
			)
		end
		for k = 0, 1 do
			rPart(
				sceauF,
				"SceauRacine",
				Vector3.new(0.35, 0.3, 7),
				frame * CFrame.Angles(0, k * math.pi / 3 + 0.4, 0) * CFrame.new(0, 0.32, 0),
				REF.BoisSombre,
				Enum.Material.Wood
			)
		end
		local menhir = frame * CFrame.new(0, 1.3, 5.3) * CFrame.Angles(-0.06, 0, 0.04) -- derrière : sortie dégagée
		rPart(sceauF, "SceauMenhir", Vector3.new(1.3, 2.6, 0.8), menhir, REF.PierreOmbre, Enum.Material.Slate)
		local runeS = rPart(
			sceauF,
			"SceauRune",
			Vector3.new(0.5, 1.3, 0.06),
			menhir * CFrame.new(0, 0.15, -0.42),
			V3.Violet,
			Enum.Material.Neon
		)
		runeS.Transparency = 0.3
		local slot = Build.part(
			model,
			"Perchoir" .. i,
			Vector3.new(5, 1, 5),
			frame * CFrame.new(0, sol - 0.5, 0),
			Color3.fromRGB(90, 90, 100),
			Enum.Material.Slate,
			{ Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }
		)
		slot:SetAttribute("Slot", i)
		slot:SetAttribute("Habitat", h.forme)
		local dalleI = hab:FindFirstChild("Dalle" .. i) :: BasePart
		local transparences: { [BasePart]: number } = {}
		for _, d in ouvertF:GetDescendants() do
			if d:IsA("BasePart") then
				transparences[d] = d.Transparency
			end
		end
		local transSceau: { [BasePart]: number } = {}
		for _, d in sceauF:GetDescendants() do
			if d:IsA("BasePart") then
				transSceau[d] = d.Transparency
			end
		end
		local function sync()
			local ouvert = slot:GetAttribute("Unlocked") == true
			for d, t in transparences do
				d.Transparency = if ouvert then t else 1
				d.CanCollide = ouvert and d.Name ~= "LitPaille" and (d.Name == "Promontoire" or d.Name == "Socle")
			end
			dalleI.Transparency = if ouvert then 0 else 1
			dalleI.CanCollide = ouvert
			for d, t in transSceau do
				d.Transparency = if ouvert then 1 else t
				d.CanCollide = false
			end
		end
		slot:GetAttributeChangedSignal("Unlocked"):Connect(sync)
		sync()
		slots[i] = slot
	end

	-- 14. Allée centrale (porte → collecteur → piste) et végétation le long des remparts
	rPart(
		A,
		"AlleeCentrale",
		Vector3.new(7, 0.32, 18),
		L(0, 0.12, -22),
		REF.PierreClaire,
		Enum.Material.Cobblestone,
		true
	)
	for _, c in { { -35, 36 }, { 35, 36 }, { -36, -36 }, { 36, -36 } } do
		rArbre(V, rng, L(c[1], 0, c[2]), 0.85, c[2] > 0)
	end
	for _, c in
		{
			{ -14, -38.5 },
			{ 14, -38.5 },
			{ -38.5, -30 },
			{ 38.5, 30 },
			{ -38.5, 30 },
			{ 0, 38.5 },
			{ -26, 38.5 },
			{ 26, 38.5 },
		}
	do
		rBuisson(V, rng, L(c[1], 0, c[2]), 0.8, true)
	end
	for _, c in { { -7.5, -37 }, { 7.5, -37 } } do
		rLanterne(A, L(c[1], 0, c[2]))
	end

	model:GetAttributeChangedSignal("Rebirths"):Connect(function()
		buildEvolution(model, origin, (model:GetAttribute("Rebirths") :: number?) or 0)
	end)
	local refs: BaseRefs = {
		index = index,
		model = model,
		origin = origin,
		collector = collector,
		sellZone = sell,
		panel = panel,
		slots = slots,
		incubators = incubators,
		rollStations = rolls,
		sign = sign,
	}
	return refs
end

local function buildBase(root: Instance, index: number): BaseRefs
	-- V312 (2026-12-19) : la MÊME base compacte pour les quatre bases (fin de la base « de référence » isolée)
	if true then
		return buildBaseV312(root, index)
	end
	-- V248 : architecture de référence (Shared/Config/BaseReference), les autres bases gardent l'ancienne
	if BaseReference.estReference(index) then
		return buildBaseReference(root, index)
	end
	local origin = Layout.Bases[index]
	local model = Build.make("Model", { Name = "Base" .. index, Parent = root }) :: Model
	local function at(v: Vector3): CFrame
		return origin * CFrame.new(v)
	end
	local stone = Color3.fromRGB(196, 186, 220)
	Build.part(
		model,
		"Sol",
		Layout.BaseSizeBrut,
		at(Vector3.new(0, -0.4, 0)),
		Color3.fromRGB(150, 220, 130),
		Enum.Material.Grass
	)
	Build.part(model, "Dalle", Vector3.new(90, 0.4, 100), at(Vector3.new(0, 0.2, 0)), stone, Enum.Material.Cobblestone)
	-- Rempart bas crénelé autour de la parcelle (2026-12-17 : remplace la clôture blanche ; inspiré de la Forteresse
	-- draconique de CONCEPTS/bases_v3), ouvert à l'avant vers la place (Layout.GateHalf inchangé)
	local half = Layout.BaseSizeBrut.X / 2 - 1
	for _, seg in
		{
			{ Vector3.new(Layout.BaseSizeBrut.X - 2, 0, 0), Vector3.new(0, 0, half) },
			{ Vector3.new(0, 0, Layout.BaseSizeBrut.Z - 2), Vector3.new(-half, 0, 0) },
			{ Vector3.new(0, 0, Layout.BaseSizeBrut.Z - 2), Vector3.new(half, 0, 0) },
			{ Vector3.new(half - Layout.GateHalf, 0, 0), Vector3.new(-(half + Layout.GateHalf) / 2, 0, -half) },
			{ Vector3.new(half - Layout.GateHalf, 0, 0), Vector3.new((half + Layout.GateHalf) / 2, 0, -half) },
		} :: { { Vector3 } }
	do
		local len, mid = seg[1], seg[2]
		local size = Vector3.new(math.max(len.X, 1.8), 3.4, math.max(len.Z, 1.8))
		Build.part(model, "Rempart", size, at(mid + Vector3.new(0, 1.7, 0)), PAL.Cobble, Enum.Material.Cobblestone)
		Build.part(
			model,
			"RempartChaperon",
			size + Vector3.new(0.4, -3.1, 0.4),
			at(mid + Vector3.new(0, 3.55, 0)),
			PAL.CobbleDark,
			Enum.Material.Slate,
			{ CanQuery = false }
		)
		local n = math.floor(math.max(len.X, len.Z) / 5)
		for k = 0, n do
			local f = if n == 0 then 0.5 else k / n
			local p = mid
				+ (if len.X > 0 then Vector3.new((f - 0.5) * len.X, 0, 0) else Vector3.new(0, 0, (f - 0.5) * len.Z))
			deco(
				model,
				"Merlon",
				Vector3.new(1.6, 1.4, 1.6),
				at(p + Vector3.new(0, 4.4, 0)),
				PAL.Cobble,
				Enum.Material.Cobblestone
			)
		end
	end
	-- Deux tours d'angle au fond, toits rouges (repères visibles de loin)
	for side = -1, 1, 2 do
		local c = Vector3.new(side * (half - 1), 0, half - 1)
		Build.shape(
			model,
			"Tour",
			Enum.PartType.Cylinder,
			Vector3.new(11, 7, 7),
			at(c + Vector3.new(0, 5.5, 0)) * CFrame.Angles(0, 0, math.pi / 2),
			PAL.Cobble,
			Enum.Material.Cobblestone
		)
		for k = 0, 3 do
			local w = Build.wedge(
				model,
				"TourToit",
				Vector3.new(7.6, 4, 3.8),
				at(c + Vector3.new(0, 13, 0)) * CFrame.Angles(0, k * math.pi / 2, 0) * CFrame.new(0, 0, -1.9),
				HAB.Toit,
				Enum.Material.Slate
			)
			w.CanQuery = false
		end
	end
	-- Habitats de dragons (2026-12-17) : au plus 8, variés (voir buildHabitat). Attribut Unlocked mis par BaseService.
	local slots: { BasePart } = {}
	for i = 1, nbHabitats() do
		slots[i] = buildHabitat(model, origin, i)
	end
	-- Vortex : simple repère invisible ; la tornade animée est construite côté client (VortexFx),
	-- en Beams et particules, et évolue à chaque Rebirth.
	Build.part(
		model,
		"Vortex",
		Vector3.new(2, 2, 2),
		at(Layout.LocalBrut.Vortex),
		Color3.new(1, 1, 1),
		nil,
		{ Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }
	)
	-- Réceptacle magique (CQ V4) : bassin de pierre à rebord doré, fond de verre ambré, piliers à cristaux.
	-- Plus de plaque Neon : la lumière vient d'une PointLight douce et des orbes elles-mêmes.
	local col = Layout.LocalBrut.Collector
	local collector = Build.part(
		model,
		"Collecteur",
		Vector3.new(12, 1, 8),
		at(col),
		Color3.fromRGB(78, 66, 104),
		Enum.Material.Slate
	)
	Build.part(
		model,
		"CollecteurFond",
		Vector3.new(11, 0.1, 7),
		at(col + Vector3.new(0, 0.52, 0)),
		Color3.fromRGB(255, 196, 110),
		Enum.Material.Glass,
		{ Transparency = 0.55, CanCollide = false, CanQuery = false, CastShadow = false }
	)
	for _, e in { { 0, 4.6, 14, 1.2 }, { 0, -4.6, 14, 1.2 }, { 6.6, 0, 1.2, 8 }, { -6.6, 0, 1.2, 8 } } do
		Build.part(
			model,
			"Rebord",
			Vector3.new(e[3], 1.6, e[4]),
			at(col + Vector3.new(e[1], 0.8, e[2])),
			PAL.CobbleDark,
			Enum.Material.Cobblestone
		)
		Build.part(
			model,
			"RebordOr",
			Vector3.new(e[3] + 0.1, 0.22, e[4] + 0.1),
			at(col + Vector3.new(e[1], 1.7, e[2])),
			PAL.Gold,
			Enum.Material.Foil
		)
	end
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			local base = col + Vector3.new(sx * 6.6, 0, sz * 4.6)
			Build.part(
				model,
				"Pilier",
				Vector3.new(1.6, 4, 1.6),
				at(base + Vector3.new(0, 2, 0)),
				PAL.Cobble,
				Enum.Material.Slate
			)
			Build.part(
				model,
				"PilierCristal",
				Vector3.new(0.9, 1.8, 0.9),
				at(base + Vector3.new(0, 4.9, 0)) * CFrame.Angles(0, math.rad(45), math.rad(12 * sx)),
				Color3.fromRGB(255, 205, 120),
				Enum.Material.Glass,
				{ Transparency = 0.2 }
			)
		end
	end
	Build.light(collector, Color3.fromRGB(255, 200, 120), 14, 0.8)
	-- Collecteur magique (2026-12-17 : remplace l'entonnoir jaune) : cristal flottant au-dessus du bassin, où plonge
	-- la queue de la tornade (Layout.LocalBrut.Funnel) ; anneau de runes au sol. Les dragons déposent leurs lots au-dessus.
	local cristal = Build.part(
		model,
		"CristalCollecteur",
		Vector3.new(1.8, 3.6, 1.8),
		at(Layout.LocalBrut.Funnel) * CFrame.Angles(0, math.rad(45), 0),
		Color3.fromRGB(255, 205, 120),
		Enum.Material.Glass,
		{ Transparency = 0.15, CanCollide = false, CanQuery = false, CastShadow = false }
	)
	Build.light(cristal, Color3.fromRGB(255, 215, 150), 12, 0.6)
	for k = 0, 7 do
		local a = k / 8 * math.pi * 2
		deco(
			model,
			"RuneCollecteur",
			Vector3.new(1.2, 0.12, 1.2),
			at(col + Vector3.new(math.cos(a) * 8.6, -0.38, math.sin(a) * 6.8)) * CFrame.Angles(0, a + math.rad(45), 0),
			Color3.fromRGB(255, 200, 110),
			Enum.Material.Neon,
			{ Transparency = 0.35, CanCollide = false, CastShadow = false }
		)
	end
	Build.billboard(
		collector,
		"Collecte",
		Color3.fromRGB(255, 255, 255),
		UDim2.fromOffset(160, 40),
		Vector3.new(0, 6, 0)
	).MaxDistance =
		90 -- CQ V4 : les étiquettes des bases voisines ne se superposent plus de loin
	-- Zone de vente intégrée au stand : estrade en planches, tapis rouge et or, coffres de pièces.
	local sz = Layout.LocalBrut.SellZone
	local sell = Build.part(
		model,
		"ZoneVente",
		Vector3.new(16, 1, 10),
		at(sz),
		Color3.fromRGB(150, 104, 70),
		Enum.Material.WoodPlanks
	)
	for _, e in { { 0, 5.2, 16.8, 0.8 }, { 8.2, 0, 0.8, 10 }, { -8.2, 0, 0.8, 10 } } do
		Build.part(
			model,
			"EstradeBord",
			Vector3.new(e[3], 1.3, e[4]),
			at(sz + Vector3.new(e[1], 0.15, e[2])),
			Color3.fromRGB(105, 70, 50),
			Enum.Material.Wood
		)
	end
	Build.part(
		model,
		"Tapis",
		Vector3.new(9, 0.08, 6),
		at(sz + Vector3.new(0, 0.54, 0)),
		Color3.fromRGB(170, 40, 60),
		Enum.Material.Fabric,
		{ CanCollide = false }
	)
	Build.part(
		model,
		"TapisBord",
		Vector3.new(9.6, 0.06, 6.6),
		at(sz + Vector3.new(0, 0.52, 0)),
		PAL.Gold,
		Enum.Material.Fabric,
		{ CanCollide = false }
	)
	for k, x in { -5.5, 5.5 } do
		local chest = Build.part(
			model,
			"Coffre",
			Vector3.new(2.4, 1.6, 1.6),
			at(sz + Vector3.new(x, 1.3, -3.4)),
			Color3.fromRGB(120, 75, 45),
			Enum.Material.Wood
		)
		Build.part(
			model,
			"CoffrePieces",
			Vector3.new(2.1, 0.5, 1.3),
			chest.CFrame * CFrame.new(0, 0.95, 0),
			PAL.Gold,
			Enum.Material.Foil
		)
		if k == 1 then
			Build.light(chest, Color3.fromRGB(255, 210, 120), 10, 0.6)
		end
	end
	Build.billboard(sell, "VENTE", Color3.fromRGB(255, 255, 255), UDim2.fromOffset(160, 44), Vector3.new(0, 11, 0)).MaxDistance =
		90
	-- Stand de vente à auvent rayé rouge et blanc (maquette 06)
	local stall = Layout.LocalBrut.SellZone + Vector3.new(0, 0, -7)
	Build.part(
		model,
		"Comptoir",
		Vector3.new(14, 3.5, 3),
		at(stall + Vector3.new(0, 1.75, 0)),
		Color3.fromRGB(170, 110, 70),
		Enum.Material.Wood
	)
	for side = -1, 1, 2 do
		Build.part(
			model,
			"StandPoteau",
			Vector3.new(0.8, 9, 0.8),
			at(stall + Vector3.new(side * 7, 4.5, 0)),
			HAB.Bois, -- 2026-12-17 : plus de bois blanc
			Enum.Material.Wood
		)
	end
	for k = 0, 6 do
		Build.part(
			model,
			"Auvent",
			Vector3.new(2, 0.5, 7),
			at(stall + Vector3.new(-6 + k * 2, 9.3, 1.5)) * CFrame.Angles(math.rad(-15), 0, 0),
			if k % 2 == 0 then Color3.fromRGB(230, 50, 60) else Color3.new(1, 1, 1),
			Enum.Material.Fabric
		)
	end
	-- Chemin des lézards collecte -> vente
	Build.part(
		model,
		"CheminLezards",
		Vector3.new(46, 0.3, 30), -- CQ V5 : aire des lézards, 10 couloirs individuels de 4,4
		at(Vector3.new(0, 0.45, -27)),
		Color3.fromRGB(170, 140, 100),
		Enum.Material.Ground
	)
	-- bordure de pierre de l'aire des lézards (CQ V5)
	for _, b in
		{
			{ Vector3.new(-23.4, 0.55, -27), Vector3.new(0.8, 0.5, 30.8) },
			{ Vector3.new(23.4, 0.55, -27), Vector3.new(0.8, 0.5, 30.8) },
		}
	do
		Build.part(model, "BordureAire", b[2], at(b[1]), Color3.fromRGB(205, 200, 190), Enum.Material.Cobblestone)
	end
	-- Flèches dorées indiquant le sens collecte -> vente (maquette 06)
	for k = 0, 3 do
		Build.wedge(
			model,
			"Fleche",
			Vector3.new(0.3, 4, 3),
			at(Vector3.new(0, 0.75, -16 - k * 8)) * CFrame.Angles(0, math.pi, math.pi / 2),
			Palette.Gold
		)
	end
	-- CQ V5 : comptoir de vente élargi, un point de dépôt par lézard (10 cases dorées)
	Build.part(
		model,
		"ComptoirVente",
		Vector3.new(46, 0.35, 4),
		at(Vector3.new(0, 0.5, Layout.LocalBrut.SellZone.Z + 5)),
		Color3.fromRGB(150, 105, 65),
		Enum.Material.WoodPlanks
	)
	for k = 0, 4 do
		for _, sgn in { -1, 1 } do
			Build.part(
				model,
				"CaseDepot",
				Vector3.new(2.4, 0.38, 2.4),
				at(Vector3.new(sgn * (2.2 + k * 4.4), 0.52, Layout.LocalBrut.SellZone.Z + 5)),
				Palette.Gold,
				Enum.Material.Metal
			)
		end
	end
	-- Panneau d'améliorations physique
	local panel = Build.part(
		model,
		"PanneauAmeliorations",
		Vector3.new(16, 12, 1.2),
		at(Layout.LocalBrut.UpgradePanel + Vector3.new(0, 7, 0)),
		Color3.fromRGB(60, 50, 110),
		Enum.Material.SmoothPlastic
	)
	local panelLabel = Build.billboard(
		panel,
		"AMÉLIORATIONS",
		Color3.fromRGB(255, 220, 90),
		UDim2.fromOffset(240, 46),
		Vector3.new(0, 12.5, 0)
	)
	panelLabel.MaxDistance = 80 -- de loin, seul le nom de la base reste affiché (plus de chevauchement)
	dressBase(model, origin)
	buildFusionStation(model, index)
	local incubators: { BasePart }, rolls: { BasePart } = {}, {}
	for i = 1, GameConfig.Eggs.MaxIncubators do
		local inc = Build.shape(
			model,
			"Incubateur" .. i,
			Enum.PartType.Cylinder,
			Vector3.new(3, 8, 8),
			at(Layout.incubatorLocalBrut(i) + Vector3.new(0, 1.5, 0)) * CFrame.Angles(0, 0, math.pi / 2),
			Color3.fromRGB(255, 160, 80),
			Enum.Material.Neon
		)
		inc:SetAttribute("Incubator", i)
		incubators[i] = inc
	end
	for i = 1, GameConfig.Roll.MaxRollSlots do
		local st = Build.part(
			model,
			"Roll" .. i,
			Vector3.new(8, 2, 8),
			at(Layout.rollLocalBrut(i) + Vector3.new(0, 1, 0)),
			Color3.fromRGB(90, 200, 255),
			Enum.Material.Neon
		)
		st:SetAttribute("RollSlot", i)
		rolls[i] = st
		-- V253 : la station (bas à y 1) flottait 0,6 stud au-dessus du dallage (haut à y 0,4) : socle de pierre
		Build.part(
			model,
			"RollSocle",
			Vector3.new(8.6, 0.6, 8.6),
			at(Layout.rollLocalBrut(i) + Vector3.new(0, -0.3, 0)),
			PAL.CobbleDark,
			Enum.Material.Cobblestone,
			{ CanCollide = false, CastShadow = false }
		)
	end
	local signPart = Build.part(
		model,
		"Enseigne",
		Vector3.new(1, 1, 1),
		at(Vector3.new(0, 26, -54)),
		Color3.new(),
		nil,
		{ Transparency = 1, CanCollide = false, CanQuery = false }
	)
	local sign = Build.billboard(signPart, "Base libre", Color3.new(1, 1, 1), UDim2.fromOffset(300, 60), Vector3.zero)
	model.PrimaryPart = model:FindFirstChild("Sol") :: BasePart
	model:GetAttributeChangedSignal("Rebirths"):Connect(function()
		buildEvolution(model, origin, (model:GetAttribute("Rebirths") :: number?) or 0)
	end)
	local refs: BaseRefs = {
		index = index,
		model = model,
		origin = origin,
		collector = collector,
		sellZone = sell,
		panel = panel,
		slots = slots,
		incubators = incubators,
		rollStations = rolls,
		sign = sign,
	}
	return refs
end

local function buildBiome(root: Instance, index: number): BiomeRefs
	local theme = THEMES[index]
	local center = Layout.biomeCenter(index)
	local model = Build.make("Model", { Name = string.format("Biome%02d", index), Parent = root }) :: Model
	model:SetAttribute("BiomeIndex", index)
	Build.part(
		model,
		"Sol",
		Vector3.new(Layout.BiomeWidth, 2, Layout.BiomeLength),
		CFrame.new(center - Vector3.new(0, 1, 0)),
		theme.ground,
		theme.mat
	)
	Build.part(
		model,
		"Chemin",
		Vector3.new(Layout.PathWidth, 0.3, Layout.BiomeLength),
		CFrame.new(center + Vector3.new(0, 0.1, 0)),
		theme.path,
		Enum.Material.Ground
	)
	-- Murs latéraux (falaises) : empêchent de contourner et de rester bloqué hors carte
	for _, side in { -1, 1 } do
		Build.part(
			model,
			"Falaise",
			Vector3.new(10, 60, Layout.BiomeLength),
			CFrame.new(center + Vector3.new(side * (Layout.BiomeWidth / 2 + 5), 30, 0)),
			theme.ground:Lerp(Color3.new(0, 0, 0), 0.35),
			Enum.Material.Rock
		)
	end
	-- Porte entre biomes (repère de progression)
	local gateZ = center.Z + Layout.BiomeLength / 2
	local gate = Build.part(
		model,
		"Porte",
		Vector3.new(Layout.PathWidth + 16, 5, 5),
		CFrame.new(0, 34, gateZ),
		theme.accent,
		Enum.Material.Neon
	)
	-- Corrections du propriétaire (2026-12-16) : le linteau flottait à 31,5 studs sans appui (biomes 10-12) et, rendu
	-- invisible par Monde9 (biomes 1-9), restait une barre SOLIDE en l'air (gênante pour le vol). Linteau sans
	-- collision + deux piliers posés au sol sous ses extrémités, hors du chemin (|x| = 41 > 35). Monde9 masque et
	-- rend traversables ces piliers là où le seuil sculpté de la maquette les remplace.
	gate.CanCollide = false
	gate.CanQuery = false
	for _, side in { -1, 1 } do
		Build.part(
			model,
			"PortePilier",
			Vector3.new(4, 31.6, 4),
			CFrame.new(side * (Layout.PathWidth / 2 + 6), 15.8, gateZ),
			theme.accent:Lerp(Color3.new(0, 0, 0), 0.45),
			Enum.Material.Slate
		)
	end
	Build.billboard(
		gate,
		string.format("%d · %s", index, Catalog.Biomes[index].name),
		Color3.new(1, 1, 1),
		UDim2.fromOffset(320, 60),
		Vector3.new(0, 6, 0)
	).Name =
		"Titre"
	-- Décor hors du chemin (ne gêne pas les poursuites)
	-- CQ V5 : clairière de 30 studs autour de chaque nid (œufs et gardien jamais masqués par le décor)
	-- biomes 1 à 3 : habillage complet par BiomeDressing (CQ V5) ; tirages conservés pour la reproductibilité
	for _ = 1, 26 do
		local side = if rng:NextNumber() < 0.5 then -1 else 1
		local x = side * rng:NextNumber(Layout.PathWidth / 2 + 8, Layout.BiomeWidth / 2 - 8)
		local z = rng:NextNumber(-Layout.BiomeLength / 2 + 6, Layout.BiomeLength / 2 - 6)
		local clear = true
		for n = 1, 3 do
			local nl = Layout.nestLocal(n)
			if (Vector3.new(x, 0, z) - Vector3.new(nl.X, 0, nl.Z - 10)).Magnitude < 30 then
				clear = false
			end
		end
		local np = Layout.NidPercheLocal
		if (Vector3.new(x, 0, z) - Vector3.new(np.X, 0, np.Z)).Magnitude < 22 then
			clear = false -- V324 : le piton du nid perché reste dégagé
		end
		if clear and index > 3 then
			decor(model, theme.decor, center + Vector3.new(x, 0, z), theme.accent)
		end
	end
	local nests: { BasePart } = {}
	for n = 1, 3 do
		local p = center + Layout.nestLocal(n)
		local nest = Build.shape(
			model,
			"Nid" .. n,
			Enum.PartType.Cylinder,
			Vector3.new(2, 14, 14),
			CFrame.new(p + Vector3.new(0, 0.5, 0)) * CFrame.Angles(0, 0, math.pi / 2),
			Color3.fromRGB(130, 90, 50),
			Enum.Material.WoodPlanks
		)
		nest:SetAttribute("Nest", n)
		nest:SetAttribute("Biome", index)
		nests[n] = nest
	end
	-- V324 (brief §13) : nid PERCHÉ au sommet d'un piton rocheux (accessible en vol à dos de dragon). Roches empilées
	-- de la couleur du biome, plateforme assez large pour s'y poser, lueur visible de loin. Ne modifie pas la disposition
	-- du biome (le décor aléatoire s'écarte simplement du piton).
	do
		local np = Layout.NidPercheLocal
		local pied = center + Vector3.new(np.X, 0, np.Z)
		local hauteur = np.Y
		local roche = theme.ground:Lerp(Color3.fromRGB(110, 104, 96), 0.55)
		local rr = Random.new(index * 7919)
		local piton = Build.make("Model", { Name = "PitonNidPerche", Parent = model }) :: Model
		local etages = 5
		for k = 0, etages - 1 do
			local f = k / etages
			local larg = 18 - f * 6
			Build.part(
				piton,
				"Roche",
				Vector3.new(larg + rr:NextNumber(-1, 1), hauteur / etages + 1.5, larg + rr:NextNumber(-1, 1)),
				CFrame.new(
					pied + Vector3.new(rr:NextNumber(-0.8, 0.8), (k + 0.5) * hauteur / etages, rr:NextNumber(-0.8, 0.8))
				)
					* CFrame.Angles(rr:NextNumber(-0.06, 0.06), rr:NextNumber(0, math.pi), rr:NextNumber(-0.06, 0.06)),
				roche:Lerp(Color3.new(0, 0, 0), rr:NextNumber(0, 0.15)),
				Enum.Material.Slate
			)
		end
		for k = 1, 6 do -- saillies : silhouette de falaise, pas de colonne lisse
			local a = k / 6 * math.pi * 2 + rr:NextNumber(-0.3, 0.3)
			local y = rr:NextNumber(3, hauteur - 6)
			local r = 9 - y / hauteur * 3
			Build.part(
				piton,
				"Saillie",
				Vector3.new(rr:NextNumber(4, 7), rr:NextNumber(3, 5), rr:NextNumber(4, 7)),
				CFrame.new(pied + Vector3.new(math.cos(a) * r, y, math.sin(a) * r))
					* CFrame.Angles(rr:NextNumber(-0.5, 0.5), a, rr:NextNumber(-0.5, 0.5)),
				roche:Lerp(Color3.new(1, 1, 1), 0.08),
				Enum.Material.Slate
			)
		end
		Build.shape(
			piton,
			"Plateforme",
			Enum.PartType.Cylinder,
			Vector3.new(2, 24, 24),
			CFrame.new(pied + Vector3.new(0, hauteur - 1, 0)) * CFrame.Angles(0, 0, math.pi / 2),
			theme.ground,
			theme.mat
		)
		local nest = Build.shape(
			model,
			"Nid" .. Layout.NidPerche,
			Enum.PartType.Cylinder,
			Vector3.new(2, 14, 14),
			CFrame.new(pied + Vector3.new(0, hauteur + 0.5, 0)) * CFrame.Angles(0, 0, math.pi / 2),
			Color3.fromRGB(130, 90, 50),
			Enum.Material.WoodPlanks
		)
		nest:SetAttribute("Nest", Layout.NidPerche)
		nest:SetAttribute("Biome", index)
		nest:SetAttribute("Perche", true)
		Build.light(nest, theme.accent, 40, 1.6) -- repérable de loin, de jour comme de nuit
		nests[Layout.NidPerche] = nest
	end
	BiomeDressing.dress(model, index, nests)
	-- CQ V6 lot 2 : décor des maquettes V2 si activé et téléversé (visuel seulement, chargé sans bloquer le démarrage)
	task.spawn(function()
		local ok, pose = pcall(Monde9.apply, model, index)
		if not ok then
			warn("[Monde9] biome " .. index .. " : " .. tostring(pose))
		elseif pose then
			-- audit : relief ajouté après coup (Monde9 vient d'effacer le relief prototype de ce biome)
			if index == 1 then
				WorldAmbience.falaise()
			end
			Monde9.piton(model, index)
		end
	end)
	local refs: BiomeRefs = { index = index, model = model, nests = nests }
	return refs
end

-- ===== Village (CQ V4) : allées vers les 4 bases, cristaux et massifs autour de la place =====
-- ===== CQ V5 (point 5) : finition du village =====
-- Statue : socle à gradins, plaque gravée, jets d'eau, couronne de fleurs ; classements : socle de pierre, ornements
-- dorés, cristal sommital, lanternes, titre en dégradé ; allées : haies, massifs, arches fleuries au-dessus des allées
-- des bases (hauteur libre 14 studs). Tout est décoratif (sans collision) : 4 bases et entrée sauvage inchangées.
local function dressVillageV5(village: Instance, f: Instance)
	local gold, marble = PAL.Gold, Color3.fromRGB(236, 232, 245)
	local free = { CanCollide = false, CastShadow = false }
	local pc = Layout.PlazaCenter -- village compact : tout ce qui était centré en (0, 0, 0) suit la place
	-- 1) Statue : gradins de marbre autour du socle, liserés d'or, plaque, jets d'eau, fleurs
	for k, r in { 15, 13.2 } do
		local step = deco(
			f,
			"Gradin",
			Vector3.new(k * 0.9, r * 2, r * 2),
			CFrame.new(pc + Vector3.new(0, k * 0.45 + 0.1, 0)) * CFrame.Angles(0, 0, math.pi / 2),
			marble:Lerp(PAL.CobbleDark, 0.15 * k),
			Enum.Material.Marble,
			{ CanCollide = false }
		)
		step.Shape = Enum.PartType.Cylinder
		local trim = deco(
			f,
			"GradinOr",
			Vector3.new(0.3, r * 2 + 0.3, r * 2 + 0.3),
			CFrame.new(pc + Vector3.new(0, k * 0.9 - 0.12, 0)) * CFrame.Angles(0, 0, math.pi / 2),
			gold,
			Enum.Material.Foil,
			free
		)
		trim.Shape = Enum.PartType.Cylinder
	end
	local plaque = deco(
		f,
		"Plaque",
		Vector3.new(7, 2.4, 0.4),
		CFrame.new(pc + Vector3.new(0, 7.6, -5.2)), -- V253 : plaquée sur la face avant du socle (z -5), plus en l'air
		gold,
		Enum.Material.Foil,
		free
	)
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.CanvasSize = Vector2.new(350, 120)
	sg.LightInfluence = 0.3
	sg.MaxDistance = 120
	sg.Parent = plaque
	local txt = Instance.new("TextLabel")
	txt.BackgroundTransparency = 1
	txt.Size = UDim2.fromScale(1, 1)
	txt.Font = Enum.Font.FredokaOne
	txt.TextScaled = true
	txt.TextColor3 = Color3.fromRGB(80, 50, 20)
	txt.Text = "Le Gardien d'Or\nprotecteur du village"
	txt.Parent = sg
	plaque.CFrame = CFrame.lookAt(plaque.Position, plaque.Position + Vector3.new(0, 0, -1))
	for k = 0, 5 do
		local ang = k / 6 * math.pi * 2
		local jet = deco(
			f,
			"Jet",
			Vector3.new(0.6, 0.6, 0.6),
			CFrame.new(pc + Vector3.new(math.cos(ang) * 9.5, 3.5, math.sin(ang) * 9.5)),
			Color3.fromRGB(150, 220, 255),
			Enum.Material.Glass,
			{ CanCollide = false, Transparency = 1 }
		)
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Color = ColorSequence.new(Color3.fromRGB(190, 235, 255), Color3.fromRGB(120, 200, 255))
		e.LightEmission = 0.3
		e.Size = NumberSequence.new(0.5, 0.15)
		e.Transparency = NumberSequence.new(0.2, 1)
		e.Lifetime = NumberRange.new(0.9, 1.2)
		e.Speed = NumberRange.new(11, 13)
		e.SpreadAngle = Vector2.new(6, 6)
		e.Acceleration = Vector3.new(0, -24, 0)
		e.EmissionDirection = Enum.NormalId.Top
		e.Rate = 18
		e.Parent = jet
	end
	for k = 0, 17 do
		local ang = k / 18 * math.pi * 2
		Build.shape(
			f,
			"FleurStatue",
			Enum.PartType.Ball,
			Vector3.one * 1.2,
			CFrame.new(pc + Vector3.new(math.cos(ang) * 16.2, 1.15, math.sin(ang) * 16.2)),
			FLOWER_COLORS[k % #FLOWER_COLORS + 1],
			Enum.Material.SmoothPlastic,
			{ CanCollide = false, CanQuery = false, CanTouch = false }
		)
	end
	-- 2) Classements : socle, ornements, cristal, lanternes, titre en dégradé
	for _, board in village:GetChildren() do
		if board:IsA("BasePart") and string.match(board.Name, "^Classement_%d") then
			local cf = board.CFrame
			deco(
				f,
				"ClassementSocle",
				Vector3.new(24, 2.6, 4),
				cf * CFrame.new(0, -13, 0.6),
				PAL.CobbleDark,
				Enum.Material.Marble,
				{ CanCollide = false }
			)
			deco(
				f,
				"ClassementSocleOr",
				Vector3.new(24.4, 0.4, 4.4),
				cf * CFrame.new(0, -11.6, 0.6),
				gold,
				Enum.Material.Foil,
				free
			)
			for _, cx in { -10.8, 10.8 } do
				for _, cy in { -11.6, 11.6 } do
					deco(
						f,
						"Ornement",
						Vector3.new(1.8, 1.8, 0.6),
						cf * CFrame.new(cx, cy, -0.5) * CFrame.Angles(0, 0, math.rad(45)),
						gold,
						Enum.Material.Foil,
						free
					)
				end
			end
			crystalCluster(
				f,
				cf * CFrame.new(0, 14.6, 0) * CFrame.Angles(-math.pi / 2, 0, 0) * CFrame.Angles(math.pi / 2, 0, 0),
				Color3.fromRGB(255, 210, 120),
				0.9
			)
			for _, lx in { -14, 14 } do
				lantern(f, (cf * CFrame.new(lx, -14.3, -1)).Position)
			end
			local gui = board:FindFirstChild("Ecran")
			local title = gui and gui:FindFirstChild("Titre")
			if title and title:IsA("TextLabel") then
				-- dégradé sur un fond séparé : un UIGradient posé sur le TextLabel teinterait aussi le texte
				title.BackgroundTransparency = 1
				title.ZIndex = 2
				local fond = Instance.new("Frame")
				fond.Name = "Fond"
				fond.Size = UDim2.fromScale(1, 1)
				fond.BackgroundColor3 = Color3.new(1, 1, 1)
				fond.ZIndex = 1
				local fc = Instance.new("UICorner")
				fc.CornerRadius = UDim.new(0, 12)
				fc.Parent = fond
				local grad = Instance.new("UIGradient")
				grad.Color = ColorSequence.new(Color3.fromRGB(150, 80, 230), Color3.fromRGB(90, 50, 170))
				grad.Rotation = 90
				grad.Parent = fond
				fond.Parent = title
				local st = title:FindFirstChildOfClass("UIStroke")
				if st then
					st.Color = gold
					st.Thickness = 3
				end
			end
		end
	end
	-- 3) Allée principale : haies basses et massifs de fleurs de part et d'autre (sans réduire la largeur)
	for _, side in { -1, 1 } do
		for k = 0, 5 do
			local z = Layout.WildEntranceZ + 24 + k * 26
			local x = side * (Layout.PathWidth / 2 + 3)
			-- village compact : les haies s'arrêtent avant les arches fleuries des allées des bases
			if z < pc.Z - Layout.PlazaRadius - 8 then
				deco(
					f,
					"Haie",
					Vector3.new(2.4, 2.2, 14),
					CFrame.new(x, 1.1, z),
					Color3.fromRGB(70, 150, 80),
					Enum.Material.LeafyGrass,
					{ CanCollide = false }
				)
				flowerBed(f, CFrame.new(x + side * 3, 0, z), 12)
			end
		end
	end
	-- 4) Arches fleuries au-dessus des allées des bases (hauteur libre 14 studs)
	for _, o in Layout.Bases do
		local entrance = o:PointToWorldSpace(Vector3.new(0, 0, -(Layout.BaseSize.Z / 2 + 8))) -- V312 : porte compacte
		local dir = (Vector3.new(entrance.X, 0, entrance.Z) - pc).Unit
		local mid = pc + dir * (Layout.PlazaRadius + 8)
		local cf = CFrame.lookAt(mid, mid + dir)
		for _, sx in { -7.5, 7.5 } do
			deco(
				f,
				"ArcheAllee",
				Vector3.new(1.4, 15, 1.4),
				cf * CFrame.new(sx, 7.5, 0),
				PAL.Fence,
				Enum.Material.Wood,
				{ CanCollide = false }
			)
		end
		deco(
			f,
			"ArcheAlleeHaut",
			Vector3.new(17, 1.2, 2),
			cf * CFrame.new(0, 15.2, 0),
			PAL.Fence,
			Enum.Material.Wood,
			free
		)
		for k = -3, 3 do
			Build.shape(
				f,
				"FleursArche",
				Enum.PartType.Ball,
				Vector3.one * 2.4,
				cf * CFrame.new(k * 2.3, 15.9, 0),
				if k % 2 == 0 then PAL.Blossom else PAL.BlossomDeep,
				Enum.Material.Grass,
				{ CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
			)
		end
	end
	-- 5) Grandes formations de cristaux aux quatre coins de la place
	for k = 0, 3 do
		local ang = (k + 0.5) / 4 * math.pi * 2
		local p = pc + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (Layout.PlazaRadius + 18)
		if (math.abs(p.X) > Layout.PathWidth / 2 + 6 or p.Z > pc.Z) and not Layout.inBaseArea(p, 6) then
			crystalCluster(f, CFrame.new(p) * CFrame.Angles(0, ang, 0), Color3.fromRGB(150, 220, 255), 2.4)
		end
	end
end

local function dressVillage(village: Instance)
	local f = Build.make("Folder", { Name = "Habillage", Parent = village })
	local pave = Color3.fromRGB(214, 196, 168)
	local pc = Layout.PlazaCenter
	for _, o in Layout.Bases do
		-- allée de la place à l'entrée de la base (devant = -Z local de la base)
		local entrance = o:PointToWorldSpace(Vector3.new(0, 0, -(Layout.BaseSize.Z / 2 + 8))) -- V312 : porte compacte
		local from = pc + (Vector3.new(entrance.X, 0, entrance.Z) - pc).Unit * (Layout.PlazaRadius - 2)
		local to = Vector3.new(entrance.X, 0, entrance.Z)
		local len = (to - from).Magnitude
		local cf = CFrame.lookAt((from + to) / 2 + Vector3.new(0, 0.12, 0), to + Vector3.new(0, 0.12, 0))
		deco(f, "AlleeBase", Vector3.new(10, 0.15, len), cf, pave, Enum.Material.Pavement, { CanCollide = false })
		deco(
			f,
			"AlleeBaseBord",
			Vector3.new(11.4, 0.1, len),
			cf * CFrame.new(0, -0.04, 0),
			PAL.CobbleDark,
			Enum.Material.Cobblestone,
			{ CanCollide = false }
		)
		-- lanternes le long de l'allée
		for k = 1, 2 do
			local p = cf * CFrame.new(0, 0, -len / 2 + k * len / 3)
			for side = -1, 1, 2 do
				local lp = (p * CFrame.new(side * 7.5, 0, 0)).Position - Vector3.new(0, 0.12, 0)
				if not Layout.inBaseArea(lp, 1) then -- bande libre devant la base : aucun poteau
					lantern(f, lp)
				end
			end
		end
	end
	-- cristaux et massifs de fleurs autour de la place, entre les cerisiers
	for i = 0, 7 do
		local a = (i + 0.25) / 8 * math.pi * 2
		local p = pc + Vector3.new(math.cos(a), 0, math.sin(a)) * (Layout.PlazaRadius + 3)
		if math.abs(p.X) < Layout.PathWidth / 2 + 4 and p.Z < pc.Z then
			continue
		end
		if math.abs(p.X) < Layout.AvenueHalf and p.Z > pc.Z then
			continue
		end
		if i % 2 == 0 then
			crystalCluster(f, CFrame.new(p) * CFrame.Angles(0, a, 0), Color3.fromRGB(170, 140, 255), 1.6)
		else
			flowerBed(f, CFrame.lookAt(p, pc) * CFrame.Angles(0, math.pi / 2, 0), 10)
		end
	end
	dressVillageV5(village, f)
end

-- modèles des gardiens (absents des essais hors Studio)
local function gardiens(): Instance?
	local assets = game.ReplicatedStorage:FindFirstChild("Assets")
	return assets and assets:FindFirstChild("Gardiens")
end

function WorldBuilder.build()
	local root = Workspace:FindFirstChild("Monde") or Build.make("Folder", { Name = "Monde", Parent = Workspace })
	WorldAmbience.build(root) -- éclairage, relief et mer
	buildVillage(root)
	buildLimits(root)
	dressVillage(root:FindFirstChild("Village") :: Instance)
	for i = 1, #Layout.Bases do
		WorldBuilder.Bases[i] = buildBase(root, i)
		-- Modèles Blender du kit s'ils ont été importés dans ReplicatedStorage.Assets.Decor (sinon : prototype).
		-- La base de référence V248 a son propre décor (pièces de gameplay invisibles) : pas de substitution.
		-- V312 : aucune substitution de décor (les quatre bases ont la même architecture)
		-- bases compactes : toute la base est réduite d'un bloc autour de son origine
		local m = WorldBuilder.Bases[i].model
		m.WorldPivot = WorldBuilder.Bases[i].origin
		m:ScaleTo(Layout.Echelle)
		m:SetAttribute("Compactee", true)
	end
	local wild = Build.make("Folder", { Name = "ZoneSauvage", Parent = root })
	for i = 1, Layout.BiomeCount do
		WorldBuilder.Biomes[i] = buildBiome(wild, i)
	end
	-- arbres, cerisiers et lanternes du village et des biomes
	local village = root:FindFirstChild("Village")
	if village then
		DecorKit.apply(village)
	end
	DecorKit.apply(wild)
	-- Finalisation : Colisée des Blasons dans la réserve prévue (rien d'autre n'est déplacé)
	Colisee.build(root)
	-- Fond de carte : mur final derrière le biome 12
	local endZ = Layout.WildEntranceZ - Layout.BiomeLength * Layout.BiomeCount
	local fin = Build.part(
		wild,
		"FinDuMonde",
		Vector3.new(Layout.BiomeWidth + 20, 80, 4),
		CFrame.new(0, 40, endZ - 2),
		Color3.fromRGB(20, 10, 40),
		Enum.Material.SmoothPlastic,
		{ CastShadow = false }
	)
	rideau(fin, 78, Color3.fromRGB(46, 24, 104), Color3.fromRGB(150, 96, 255), 0.95, 0.35)
	for _, b in fin:GetChildren() do
		if b:IsA("Beam") then
			b.Enabled = true
		end
	end
	Monde9.facesPleines(gardiens())
end

return WorldBuilder
