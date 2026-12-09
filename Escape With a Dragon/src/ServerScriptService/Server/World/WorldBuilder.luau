--!strict
-- Construit la géométrie du PROTOTYPE (village, 4 bases, 12 biomes linéaires).
-- Les formes simples seront remplacées par les maillages Blender (blender/exports) — voir BLENDER_ASSETS.md.
-- Chaque élément porte un nom stable pour que l'échange de modèle soit un simple remplacement.

local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local Build = require(Shared.Util.Build)
local Layout = require(Shared.Config.Layout)
local GameConfig = require(Shared.Config.GameConfig)
local Catalog = require(Shared.Catalog)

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
		ground = Color3.fromRGB(56, 128, 64),
		path = Color3.fromRGB(150, 112, 72),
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
		ground = Color3.fromRGB(70, 96, 64),
		path = Color3.fromRGB(96, 84, 60),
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
		ground = Color3.fromRGB(60, 30, 60),
		path = Color3.fromRGB(90, 40, 70),
		mat = Enum.Material.CrackedLava,
		decor = "Ronces",
		accent = Color3.fromRGB(200, 40, 255),
	},
	{
		ground = Color3.fromRGB(20, 18, 30),
		path = Color3.fromRGB(45, 40, 70),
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
WorldBuilder.Biomes = {} :: { BiomeRefs }
WorldBuilder.Barrier = nil :: BasePart?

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
			CFrame.new(at + Vector3.new(6, 2, 0)),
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

local function buildVillage(root: Instance)
	local village = Build.make("Model", { Name = "Village", Parent = root }) :: Model
	local center = Vector3.new(0, -1, (Layout.WildEntranceZ + 260) / 2)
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
		CFrame.new(0, 0.1, 0) * CFrame.Angles(0, 0, math.pi / 2),
		Color3.fromRGB(230, 220, 200),
		Enum.Material.Cobblestone
	)
	-- Fontaine centrale (repère visuel)
	local f = Build.shape(
		village,
		"Fontaine",
		Enum.PartType.Cylinder,
		Vector3.new(4, 18, 18),
		CFrame.new(0, 2, 0) * CFrame.Angles(0, 0, math.pi / 2),
		Color3.fromRGB(90, 180, 255),
		Enum.Material.Glass
	)
	f.Transparency = 0.3
	-- Panneaux de classement (contenu rempli par LeaderboardService, phase 10)
	for i, title in { "Meilleurs récolteurs", "Richesse", "Collection", "Rebirth" } do
		local x = (i - 2.5) * 26
		local board = Build.part(
			village,
			"Classement_" .. i,
			Vector3.new(22, 26, 1.5),
			CFrame.new(x, 14, 44) * CFrame.Angles(0, math.pi, 0),
			Color3.fromRGB(40, 40, 70),
			Enum.Material.SmoothPlastic
		)
		Build.billboard(board, title, Color3.fromRGB(255, 220, 80), UDim2.fromOffset(300, 50), Vector3.new(0, 15, 0))
		board:SetAttribute("Leaderboard", title)
	end
	-- Chemin vers la zone sauvage
	Build.part(
		village,
		"Allee",
		Vector3.new(Layout.PathWidth, 0.2, 200),
		CFrame.new(0, 0.05, Layout.WildEntranceZ + 100),
		Color3.fromRGB(236, 214, 160),
		Enum.Material.Sandstone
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
	Build.billboard(top, "ZONE SAUVAGE", Color3.fromRGB(255, 240, 120), UDim2.fromOffset(360, 70), Vector3.new(0, 6, 0))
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
	-- Murs invisibles du village
	local half = Layout.VillageSize / 2
	for _, w in
		{
			{ Vector3.new(2, 80, Layout.VillageSize.Z), Vector3.new(-half.X, 40, center.Z) },
			{ Vector3.new(2, 80, Layout.VillageSize.Z), Vector3.new(half.X, 40, center.Z) },
			{ Vector3.new(Layout.VillageSize.X, 80, 2), Vector3.new(0, 40, center.Z + half.Z) },
		}
	do
		Build.part(village, "Limite", w[1], CFrame.new(w[2]), Color3.new(), nil, { Transparency = 1, CanQuery = false })
	end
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
	-- Perchoirs (21) : seuls les achetés sont colorés (attribut Unlocked mis par BaseService)
	local slots: { BasePart } = {}
	for i = 1, GameConfig.Base.MaxProductionSlots do
		local p = Layout.slotLocal(i)
		local pillar = Build.shape(
			model,
			"Perchoir" .. i,
			Enum.PartType.Cylinder,
			Vector3.new(p.Y, 7, 7),
			at(Vector3.new(p.X, p.Y / 2, p.Z)) * CFrame.Angles(0, 0, math.pi / 2),
			Color3.fromRGB(120, 120, 140),
			Enum.Material.Slate
		)
		pillar:SetAttribute("Slot", i)
		slots[i] = pillar
	end
	-- Vortex (visuel animé côté client, évolue avec les Rebirth)
	local vortex = Build.shape(
		model,
		"Vortex",
		Enum.PartType.Cylinder,
		Vector3.new(2, 34, 34),
		at(Layout.Local.Vortex) * CFrame.Angles(0, 0, math.pi / 2),
		Color3.fromRGB(150, 90, 255),
		Enum.Material.Neon,
		{
			CanCollide = false,
			Transparency = 0.25,
		}
	)
	Build.light(vortex, Color3.fromRGB(170, 110, 255), 60, 3)
	-- Entonnoir + goulotte
	local funnelCF = at(Layout.Local.Funnel)
	Build.shape(
		model,
		"Entonnoir",
		Enum.PartType.Cylinder,
		Vector3.new(3, 16, 16),
		funnelCF * CFrame.Angles(0, 0, math.pi / 2),
		Color3.fromRGB(240, 200, 90),
		Enum.Material.Metal
	)
	Build.shape(
		model,
		"EntonnoirCol",
		Enum.PartType.Cylinder,
		Vector3.new(10, 5, 5),
		funnelCF * CFrame.new(0, -6, 0) * CFrame.Angles(0, 0, math.pi / 2),
		Color3.fromRGB(200, 160, 70),
		Enum.Material.Metal
	)
	Build.part(
		model,
		"Goulotte",
		Vector3.new(4, 1, 18),
		at(Vector3.new(0, 2, 2)) * CFrame.Angles(math.rad(-8), 0, 0),
		Color3.fromRGB(230, 190, 90),
		Enum.Material.Metal
	)
	local collector = Build.part(
		model,
		"Collecteur",
		Vector3.new(16, 1, 12),
		at(Layout.Local.Collector),
		Color3.fromRGB(255, 210, 90),
		Enum.Material.Neon,
		{ Transparency = 0.2 }
	)
	Build.billboard(
		collector,
		"Collecte",
		Color3.fromRGB(255, 255, 255),
		UDim2.fromOffset(160, 40),
		Vector3.new(0, 6, 0)
	)
	local sell = Build.part(
		model,
		"ZoneVente",
		Vector3.new(16, 1, 10),
		at(Layout.Local.SellZone),
		Color3.fromRGB(80, 230, 120),
		Enum.Material.Neon,
		{ Transparency = 0.2 }
	)
	Build.billboard(sell, "VENTE", Color3.fromRGB(120, 255, 140), UDim2.fromOffset(160, 44), Vector3.new(0, 6, 0))
	-- Chemin des lézards collecte -> vente
	Build.part(
		model,
		"CheminLezards",
		Vector3.new(6, 0.3, 34),
		at(Vector3.new(0, 0.45, -27)),
		Color3.fromRGB(170, 140, 100),
		Enum.Material.Ground
	)
	-- Panneau d'améliorations physique
	local panel = Build.part(
		model,
		"PanneauAmeliorations",
		Vector3.new(16, 12, 1.2),
		at(Layout.Local.UpgradePanel + Vector3.new(0, 7, 0)),
		Color3.fromRGB(60, 50, 110),
		Enum.Material.SmoothPlastic
	)
	Build.billboard(
		panel,
		"AMÉLIORATIONS",
		Color3.fromRGB(255, 220, 90),
		UDim2.fromOffset(240, 46),
		Vector3.new(0, 8, 0)
	)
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
		at(Vector3.new(0, 18, -52)),
		Color3.new(),
		nil,
		{ Transparency = 1, CanCollide = false, CanQuery = false }
	)
	local sign = Build.billboard(signPart, "Base libre", Color3.new(1, 1, 1), UDim2.fromOffset(300, 60), Vector3.zero)
	model.PrimaryPart = model:FindFirstChild("Sol") :: BasePart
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
	Build.billboard(
		gate,
		string.format("%d · %s", index, Catalog.Biomes[index].name),
		Color3.new(1, 1, 1),
		UDim2.fromOffset(320, 60),
		Vector3.new(0, 6, 0)
	).Name =
		"Titre"
	-- Décor hors du chemin (ne gêne pas les poursuites)
	for _ = 1, 26 do
		local side = if rng:NextNumber() < 0.5 then -1 else 1
		local x = side * rng:NextNumber(Layout.PathWidth / 2 + 8, Layout.BiomeWidth / 2 - 8)
		local z = rng:NextNumber(-Layout.BiomeLength / 2 + 6, Layout.BiomeLength / 2 - 6)
		decor(model, theme.decor, center + Vector3.new(x, 0, z), theme.accent)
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
	local refs: BiomeRefs = { index = index, model = model, nests = nests }
	return refs
end

function WorldBuilder.build()
	local root = Workspace:FindFirstChild("Monde") or Build.make("Folder", { Name = "Monde", Parent = Workspace })
	buildVillage(root)
	for i = 1, #Layout.Bases do
		WorldBuilder.Bases[i] = buildBase(root, i)
	end
	local wild = Build.make("Folder", { Name = "ZoneSauvage", Parent = root })
	for i = 1, Layout.BiomeCount do
		WorldBuilder.Biomes[i] = buildBiome(wild, i)
	end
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
