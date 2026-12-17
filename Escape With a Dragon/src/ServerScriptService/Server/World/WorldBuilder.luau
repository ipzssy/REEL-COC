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
local VortexStages = require(Shared.Config.VortexStages)
local Espace = require(Shared.Config.Espace)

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
	return math.min(GameConfig.Base.MaxProductionSlots, #HabitatsVol.Habitats)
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
			cherryTree(village, p, rng:NextNumber(0.9, 1.4))
		end
	end
	-- Arrière-plan : îles flottantes et cascades (décor VOLONTAIRE, sans collision, hors des murs du village)
	for i, at in
		{
			Vector3.new(-half.X - 60, 90, pc.Z + 60),
			Vector3.new(half.X + 50, 110, pc.Z - 20),
			Vector3.new(-half.X - 45, 130, Layout.WildEntranceZ + 40),
			Vector3.new(half.X + 60, 80, Layout.VillageNorthZ + 20),
			Vector3.new(0, 150, Layout.VillageNorthZ + 250),
		}
	do
		floatingIsland(village, at, 0.9 + (i % 3) * 0.3)
	end
	-- Panneaux de classement (contenu rempli par LeaderboardService, phase 10)
	for i, title in { "Meilleurs récolteurs", "Richesse", "Collection", "Rebirth" } do
		-- Village compact : « avenue des classements » au nord de la place (vers le futur Colisée), deux panneaux de
		-- chaque côté, tournés vers l'axe central (avant : de part et d'autre de la place, à x = ±76).
		local side = if i <= 2 then -1 else 1
		local z = pc.Z + Layout.PlazaRadius + (if i % 2 == 1 then 26 else 52)
		local x = side * (Layout.AvenueHalf + 8)
		local cf = CFrame.lookAt(Vector3.new(x, 14, z), Vector3.new(0, 14, z))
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
		Enum.Material.ForceField,
		{
			Transparency = 1,
			CanCollide = false,
			CanQuery = false,
		}
	)
	WorldBuilder.Barrier = barrier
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

-- ===== Évolution visible de la base à chaque Rebirth (CQ V4) =====
-- Paliers cumulés ; la couleur d'accent suit le stade du vortex. Reconstruit à chaque changement d'attribut.
local function buildEvolution(model: Model, origin: CFrame, rebirths: number)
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
			local sp = Layout.slotLocal(i)
			local ring = deco(
				f,
				"AnneauSocle",
				Vector3.new(0.3, HabitatsVol.RayonLit * 2 + 2, HabitatsVol.RayonLit * 2 + 2),
				at(Vector3.new(sp.X, sp.Y + 0.05, sp.Z)) * CFrame.Angles(0, 0, math.pi / 2),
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
			table.insert(spots, Layout.incubatorLocal(i))
		end
		for i = 1, 3 do
			table.insert(spots, Layout.rollLocal(i))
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
	-- Palier 1 : liseré doré autour du dallage + bannières à l'entrée
	for _, e in { { 0, -50.2, 90.6, 0.6 }, { 0, 50.2, 90.6, 0.6 }, { -45.2, 0, 0.6, 100 }, { 45.2, 0, 0.6, 100 } } do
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
		banner(f, origin:PointToWorldSpace(Vector3.new(side * (Layout.GateHalf + 1.5), 0, -55)), 0)
	end
	-- Palier 2 : cristaux de la couleur du stade autour des perchoirs
	if rebirths >= 2 then
		for _, p in
			{ Vector3.new(-50, 0.4, 22), Vector3.new(50, 0.4, 22), Vector3.new(-24, 0.4, 12), Vector3.new(26, 0.4, 14) }
		do
			crystalCluster(f, at(p), accent, 1.3)
		end
	end
	-- Palier 4 : couronne de cristaux flottants au-dessus du collecteur (Layout.Local.Funnel, 2026-12-17)
	if rebirths >= 4 then
		for k = 0, 5 do
			local a = k / 6 * math.pi * 2
			local c = deco(
				f,
				"CristalFlottant",
				Vector3.new(1.2, 3.4, 1.2),
				at(Layout.Local.Funnel + Vector3.new(math.cos(a) * 14, 8 + (k % 2) * 2, math.sin(a) * 14))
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
					at(Vector3.new(side * 7.5, 0.5, -50 + k * 6)) * CFrame.Angles(0, math.rad(45), 0),
					accent,
					Enum.Material.Glass,
					{ Transparency = 0.2, CanCollide = false }
				)
			end
		end
		for _, z in { -30, 0, 30 } do
			banner(f, origin:PointToWorldSpace(Vector3.new(-52, 0, z)), math.pi / 2)
			banner(f, origin:PointToWorldSpace(Vector3.new(52, 0, z)), -math.pi / 2)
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
local function buildFusionStation(model: Model, index: number)
	local cf = Layout.fusionCFrame(index)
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
	local label = Build.billboard(
		centre,
		"FUSION",
		Color3.fromRGB(235, 170, 255),
		UDim2.fromOffset(150, 40),
		Vector3.new(0, 7.5, 0)
	)
	label.MaxDistance = 80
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
	local h = HabitatsVol.habitat(i)
	local col = Layout.Local.Collector
	local frame = origin * CFrame.lookAt(Vector3.new(h.x, 0, h.z), Vector3.new(col.X, 0, col.Z))
	local hab = Build.make("Model", { Name = "Habitat" .. i, Parent = model }) :: Model
	local verrou = Build.make("Folder", { Name = "Verrou", Parent = hab }) :: Folder
	local sol = h.sol
	local R = HabitatsVol.RayonLit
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
		end
	end
	slot:GetAttributeChangedSignal("Unlocked"):Connect(sync)
	sync()
	return slot
end

local function buildBase(root: Instance, index: number): BaseRefs
	local origin = Layout.Bases[index]
	local model = Build.make("Model", { Name = "Base" .. index, Parent = root }) :: Model
	local function at(v: Vector3): CFrame
		return origin * CFrame.new(v)
	end
	local stone = Color3.fromRGB(196, 186, 220)
	Build.part(
		model,
		"Sol",
		Layout.BaseSize,
		at(Vector3.new(0, -0.4, 0)),
		Color3.fromRGB(150, 220, 130),
		Enum.Material.Grass
	)
	Build.part(model, "Dalle", Vector3.new(90, 0.4, 100), at(Vector3.new(0, 0.2, 0)), stone, Enum.Material.Cobblestone)
	-- Rempart bas crénelé autour de la parcelle (2026-12-17 : remplace la clôture blanche ; inspiré de la Forteresse
	-- draconique de CONCEPTS/bases_v3), ouvert à l'avant vers la place (Layout.GateHalf inchangé)
	local half = Layout.BaseSize.X / 2 - 1
	for _, seg in
		{
			{ Vector3.new(Layout.BaseSize.X - 2, 0, 0), Vector3.new(0, 0, half) },
			{ Vector3.new(0, 0, Layout.BaseSize.Z - 2), Vector3.new(-half, 0, 0) },
			{ Vector3.new(0, 0, Layout.BaseSize.Z - 2), Vector3.new(half, 0, 0) },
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
		at(Layout.Local.Vortex),
		Color3.new(1, 1, 1),
		nil,
		{ Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }
	)
	-- Réceptacle magique (CQ V4) : bassin de pierre à rebord doré, fond de verre ambré, piliers à cristaux.
	-- Plus de plaque Neon : la lumière vient d'une PointLight douce et des orbes elles-mêmes.
	local col = Layout.Local.Collector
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
	-- la queue de la tornade (Layout.Local.Funnel) ; anneau de runes au sol. Les dragons déposent leurs lots au-dessus.
	local cristal = Build.part(
		model,
		"CristalCollecteur",
		Vector3.new(1.8, 3.6, 1.8),
		at(Layout.Local.Funnel) * CFrame.Angles(0, math.rad(45), 0),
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
	local sz = Layout.Local.SellZone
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
	local stall = Layout.Local.SellZone + Vector3.new(0, 0, -7)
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
		at(Vector3.new(0, 0.5, Layout.Local.SellZone.Z + 5)),
		Color3.fromRGB(150, 105, 65),
		Enum.Material.WoodPlanks
	)
	for k = 0, 4 do
		for _, sgn in { -1, 1 } do
			Build.part(
				model,
				"CaseDepot",
				Vector3.new(2.4, 0.38, 2.4),
				at(Vector3.new(sgn * (2.2 + k * 4.4), 0.52, Layout.Local.SellZone.Z + 5)),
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
		at(Layout.Local.UpgradePanel + Vector3.new(0, 7, 0)),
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
			at(Layout.incubatorLocal(i) + Vector3.new(0, 1.5, 0)) * CFrame.Angles(0, 0, math.pi / 2),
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
			at(Layout.rollLocal(i) + Vector3.new(0, 1, 0)),
			Color3.fromRGB(90, 200, 255),
			Enum.Material.Neon
		)
		st:SetAttribute("RollSlot", i)
		rolls[i] = st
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
	BiomeDressing.dress(model, index, nests)
	-- CQ V6 lot 2 : décor des maquettes V2 si activé et téléversé (visuel seulement, chargé sans bloquer le démarrage)
	task.spawn(function()
		local ok, err = pcall(Monde9.apply, model, index)
		if not ok then
			warn("[Monde9] biome " .. index .. " : " .. tostring(err))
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
		CFrame.new(pc + Vector3.new(0, 7.6, -6.3)),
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
			CFrame.new(pc + Vector3.new(math.cos(ang) * 16.2, 1.4, math.sin(ang) * 16.2)),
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
				cf * CFrame.new(0, 15.2, 0) * CFrame.Angles(-math.pi / 2, 0, 0) * CFrame.Angles(math.pi / 2, 0, 0),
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
		local entrance = o:PointToWorldSpace(Vector3.new(0, 0, -58))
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
		local entrance = o:PointToWorldSpace(Vector3.new(0, 0, -58))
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

function WorldBuilder.build()
	local root = Workspace:FindFirstChild("Monde") or Build.make("Folder", { Name = "Monde", Parent = Workspace })
	WorldAmbience.build()
	buildVillage(root)
	buildLimits(root)
	dressVillage(root:FindFirstChild("Village") :: Instance)
	for i = 1, #Layout.Bases do
		WorldBuilder.Bases[i] = buildBase(root, i)
		-- Modèles Blender du kit s'ils ont été importés dans ReplicatedStorage.Assets.Decor (sinon : prototype)
		DecorKit.apply(WorldBuilder.Bases[i].model)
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
	-- Fond de carte : mur final derrière le biome 12
	local endZ = Layout.WildEntranceZ - Layout.BiomeLength * Layout.BiomeCount
	Build.part(
		wild,
		"FinDuMonde",
		Vector3.new(Layout.BiomeWidth + 20, 80, 4),
		CFrame.new(0, 40, endZ - 2),
		Color3.fromRGB(20, 10, 40),
		Enum.Material.ForceField
	)
end

return WorldBuilder
