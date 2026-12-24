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
local Neon = require(Shared.Util.Neon) -- Lot 24 (F441) : la couleur que le joueur voit vraiment
local CollectionService = game:GetService("CollectionService")
local WorldAmbience = require(script.Parent.WorldAmbience)
local BiomeDressing = require(script.Parent.BiomeDressing)
local Monde9 = require(script.Parent.Monde9)
local Colisee = require(script.Parent.Colisee) -- finalisation : arène
local Sculptures = require(script.Parent.Sculptures) -- V315 : sculptures Blender (repli : pièces)
local rideau = require(script.Parent.Rideau)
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
	Gold = Color3.fromRGB(255, 176, 62), -- Lot 24 (F441) : 196 de vert virait au jaune citron sous la lumière bleutée du ciel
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

-- Lot 23 : petit décor que l'on traverse, sans requête, ni contact, ni ombre
local DECOR_LIBRE = { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
local LUMIERE_LANTERNE = Color3.fromRGB(255, 200, 110)

-- Lot 23 : le modèle de lanterne du kit enferme son verre dans une cage pleine (1,49 de côté, de 8,70 à 10,53 de haut) : il
-- restait une boîte noire. Deux volumes croisés affleurent les quatre faces de la cage, barrés d'un fer. sol = pied de la
-- lanterne, k = son échelle ; renvoie un des verres (il peut porter la lumière).
local function verreLanterne(parent: Instance, sol: CFrame, k: number): Part
	local coeur = sol * CFrame.new(0, 9.61 * k, 0)
	local fer, metal = Color3.fromRGB(48, 44, 58), Enum.Material.Metal
	Build.part(parent, "FerLanterne", Vector3.new(1.6, 0.1, 1.6) * k, coeur, fer, metal, DECOR_LIBRE)
	local a, b = Vector3.new(1.56, 1.35, 1.05) * k, Vector3.new(1.05, 1.35, 1.56) * k
	Build.part(parent, "VerreLanterne", a, coeur, Neon.LAMPE, Enum.Material.Neon, DECOR_LIBRE)
	return Build.part(parent, "VerreLanterne", b, coeur, Neon.LAMPE, Enum.Material.Neon, DECOR_LIBRE)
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
	Build.light(lamp, LUMIERE_LANTERNE, 18, 1.2)
	if DecorKit.find("Lanterne") then -- DecorKit pose le modèle et masque la lampe ci-dessus
		verreLanterne(parent, CFrame.new(at), 1)
	end
end

-- Lot 23 : mât rond en bois, barre et pommeau d'or, tissu à deux pointes marqué d'un losange. Avant : un poteau carré doré et
-- un rectangle violet sans motif, qui arrêtaient joueurs et montures. cf = pied du mât, tissu vers +X ; s = échelle.
local function banner(parent: Instance, cf: CFrame, s: number)
	local function finir(p: BasePart)
		p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		p.CastShadow = p.Size.Magnitude > 6
	end
	local tissu, or_ = Enum.Material.Fabric, Enum.Material.Foil
	finir(
		Build.shape(
			parent,
			"BannierePoteau",
			Enum.PartType.Cylinder,
			Vector3.new(18, 0.7, 0.7) * s,
			cf * CFrame.new(0, 9 * s, 0) * CFrame.Angles(0, 0, math.pi / 2),
			PAL.Bark,
			Enum.Material.Wood
		)
	)
	finir(
		Build.shape(
			parent,
			"BannierePommeau",
			Enum.PartType.Ball,
			Vector3.one * 1.2 * s,
			cf * CFrame.new(0, 18.3 * s, 0),
			PAL.Gold,
			or_
		)
	)
	finir(
		Build.part(
			parent,
			"BanniereBarre",
			Vector3.new(5.8, 0.4, 0.4) * s,
			cf * CFrame.new(2.9 * s, 17 * s, 0),
			PAL.Gold,
			or_
		)
	)
	finir(
		Build.part(
			parent,
			"Banniere",
			Vector3.new(5, 7.6, 0.24) * s,
			cf * CFrame.new(2.9 * s, 13.1 * s, 0),
			PAL.Banner,
			tissu
		)
	)
	for cote = -1, 1, 2 do -- pointes du bas : coins renversés, le côté haut vers l'extérieur
		finir(
			Build.wedge(
				parent,
				"Banniere",
				Vector3.new(0.24, 1.9, 2.5) * s,
				cf
					* CFrame.new((2.9 + cote * 1.25) * s, 8.35 * s, 0)
					* CFrame.Angles(0, -cote * math.pi / 2, 0)
					* CFrame.Angles(math.pi, 0, 0),
				PAL.Banner,
				tissu
			)
		)
	end
	finir(
		Build.part(
			parent,
			"BanniereEmbleme",
			Vector3.new(2, 2, 0.4) * s,
			cf * CFrame.new(2.9 * s, 13.4 * s, 0) * CFrame.Angles(0, 0, math.pi / 4),
			PAL.Gold,
			or_
		)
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
	-- Lot 24 (F446) : le socle était un cube nu. Plinthe d'or en bas, losange frappé sur les trois faces sans plaque.
	local bas = CFrame.new(at + Vector3.new(0, 0.35, 0))
	Build.part(m, "SocleLisere", Vector3.new(12.5, 0.7, 12.5), bas, PAL.Gold, Enum.Material.Foil, DECOR_LIBRE)
	for k = 1, 3 do
		Build.part(
			m,
			"SocleEmbleme",
			Vector3.new(2.6, 2.6, 0.3),
			CFrame.new(at + Vector3.new(0, 3.2, 0))
				* CFrame.Angles(0, k * math.pi / 2, 0)
				* CFrame.new(0, 0, -6.05)
				* CFrame.Angles(0, 0, math.pi / 4),
			PAL.Gold,
			Enum.Material.Foil,
			DECOR_LIBRE
		)
	end
	local d = src:Clone()
	d.Name = "Dragon"
	local _, size = d:GetBoundingBox()
	d:ScaleTo(d:GetScale() * 26 / math.max(size.X, size.Z))
	for _, x in d:GetDescendants() do
		if x:IsA("SurfaceAppearance") then
			x:Destroy() -- la texture teintée devenait presque noire : métal doré uni, formes lisibles
		elseif x:IsA("BasePart") then
			-- Lot 24 (F446) : le « Gardien d'Or » était kaki le jour et vert la nuit : or pâle, filets bleus et lumière bleue
			x.Color = Color3.fromRGB(255, 164, 44)
			x.Material = Enum.Material.Metal
			x.Anchored = true
			x.CanCollide = false
			x.CanQuery = false
			x.CanTouch = false
			if x.Name == "Neon" then
				x.Color = Neon.pour(Color3.fromRGB(255, 224, 150))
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
	-- la lumière du cristal ne porte plus jusqu'à la statue : c'est une lueur dorée, devant elle, qui l'éclaire
	Build.light(crystal, Color3.fromRGB(140, 220, 255), 11, 1)
	local feu = Build.part(
		m,
		"StatueLueur",
		Vector3.one * 0.2,
		CFrame.new(at + Vector3.new(0, 7.5 + s2.Y * 0.5, -9)),
		PAL.Gold,
		nil,
		{ Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false }
	)
	Build.light(feu, Color3.fromRGB(255, 214, 150), 22, 1)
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

-- Lot 23 : vrai si un décor de rayon r posé en p mord sur l'allée pavée qui va de la place à l'une des bases (demi-largeur
-- 5,7 bordure comprise). La couronne de la place ne testait que l'allée principale et l'avenue du nord.
local function surAlleeBase(p: Vector3, r: number): boolean
	local pc = Layout.PlazaCenter
	for _, o in Layout.Bases do
		local e = o:PointToWorldSpace(Vector3.new(0, 0, -(Layout.BaseSize.Z / 2 + 8)))
		local axe = Vector3.new(e.X - pc.X, 0, e.Z - pc.Z)
		local d = Vector3.new(p.X - pc.X, 0, p.Z - pc.Z)
		local t = math.clamp(d:Dot(axe) / axe:Dot(axe), 0, 1)
		if (d - axe * t).Magnitude < 5.7 + r then
			return true
		end
	end
	return false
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
		Layout.VillageSize + Vector3.new(36, 0, 0), -- audit F146 : la pelouse passe SOUS les collines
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
	-- Lot 25 : la place dépassait des allées d'un demi-stud ; sa tranche, à l'ombre, dessinait un arc bleu sombre dans le
	-- pavage. Une pente douce de 3,5 studs la rejoint.
	Build.forme(
		village,
		"PlacePente",
		"Talus",
		Vector3.new(Layout.PlazaRadius * 2 / 0.92, 0.58, Layout.PlazaRadius * 2 / 0.92),
		CFrame.new(pc),
		PAL.Cobble,
		Enum.Material.Cobblestone,
		{ CanCollide = true, CastShadow = false }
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
	-- Lot 25 : l'eau dépassait d'un stud au-dessus de sa bordure, comme un tambour de verre bleu. Une margelle la contient ; on
	-- peut y monter.
	Build.forme(
		village,
		"FontaineMargelle",
		"Anneau",
		Vector3.new(22.6, 1.5, 22.6),
		CFrame.new(pc + Vector3.new(0, 2.95, 0)),
		Color3.fromRGB(190, 184, 210),
		Enum.Material.Marble,
		{ CanCollide = true }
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
		-- Lot 23 : quatre lanternes se dressaient à 2,5 studs de l'axe des allées des bases (chacune a déjà les siennes)
		if not nearPath and not avenue and not Layout.inBaseArea(p, 5) and not surAlleeBase(p, 1) then
			if i % 2 == 0 then
				cherryTree(village, p, 1.1)
			else
				lantern(village, p)
			end
		end
	end
	-- Lot 23 : quatre bannières au bord des passages, jamais dedans. Avant : huit mâts en rond, dont quatre au milieu de
	-- l'allée principale et de l'avenue du nord (devant les titres des classements) et quatre derrière les panneaux.
	for side = -1, 1, 2 do
		-- allées des bases 3 et 4 : côté nord, à l'entrée de la place, dans l'alignement de l'arche fleurie et des lanternes
		local e =
			Layout.Bases[if side < 0 then 3 else 4]:PointToWorldSpace(Vector3.new(0, 0, -(Layout.BaseSize.Z / 2 + 8)))
		local dir = Vector3.new(e.X - pc.X, 0, e.Z - pc.Z).Unit
		local nord = Vector3.new(-side * dir.Z, 0, math.abs(dir.X))
		banner(village, CFrame.fromMatrix(pc + dir * 42 + nord * 7.5, nord, Vector3.yAxis), 1)
		-- allée principale : derrière une haie, alignée sur celle du portail, tissu vers l'allée sans la surplomber.
		-- Lot 24 (F435) : elle se dressait dans l'intervalle de deux haies, là où passe le chemin doré du débutant. Pendant
		-- la première marche du jeu, le tissu remplissait l'écran.
		banner(
			village,
			CFrame.new(side * (Layout.PathWidth / 2 + 10), 0, Layout.WildEntranceZ + 50)
				* CFrame.Angles(0, if side < 0 then 0 else math.pi, 0),
			1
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
	-- Arrière-plan : îles flottantes, retirées (ILES_VILLAGE = false) : vues de la place, elles semblaient être des erreurs.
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
		-- Lot 23 : un panneau de chaque paire est 0,03 plus haut : leurs socles dorés se croisent au milieu et scintillaient
		local haut = 14 + i % 2 * 0.03
		local pos = pc + Vector3.new(math.cos(ang) * r, haut, math.sin(ang) * r)
		local cf = CFrame.lookAt(pos, Vector3.new(pc.X, haut, pc.Z))
		-- podium à trois marches (or, argent, bronze) et trophée, devant chaque panneau
		local pied = CFrame.lookAt(Vector3.new(pos.X, 0, pos.Z), Vector3.new(pc.X, 0, pc.Z)) * CFrame.new(0, 0, -4.5)
		for k, m in
			{
				{ x = 0, h = 3, c = PAL.Gold },
				{ x = -3.4, h = 2, c = Color3.fromRGB(205, 210, 220) },
				{ x = 3.4, h = 1.3, c = Color3.fromRGB(170, 105, 60) },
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
				Enum.Material.Metal -- Lot 23 : en Foil, la marche de bronze luisait comme de la lave
			)
		end
		-- Lot 23 : vraie coupe à deux anses (forme « Coupe ») au lieu d'une boule sur un cube. Secours : pied, tige, vasque et col
		-- empilés, deux anses qui touchent la vasque.
		local coupe = pied * CFrame.new(0, 3.28, 0)
		local or_, metal = PAL.Gold, Enum.Material.Metal
		if not Build.forme(village, "TropheeCoupe", "Coupe", Vector3.one * 2.7, coupe, or_, metal) then
			for _, c in { { 1.5, 0.3, 0.15 }, { 0.45, 0.9, 0.7 }, { 1.7, 0.7, 2.25 } } do -- diamètre, hauteur, milieu
				Build.shape(
					village,
					"TropheePied",
					Enum.PartType.Cylinder,
					Vector3.new(c[2], c[1], c[1]),
					coupe * CFrame.new(0, c[3], 0) * CFrame.Angles(0, 0, math.pi / 2),
					or_,
					metal,
					DECOR_LIBRE
				)
			end
			Build.shape(
				village,
				"TropheeCoupe",
				Enum.PartType.Ball,
				Vector3.one * 1.7,
				coupe * CFrame.new(0, 1.9, 0),
				or_,
				metal,
				DECOR_LIBRE
			)
			for _, sx in { -1, 1 } do
				Build.part(
					village,
					"TropheeAnse",
					Vector3.new(0.45, 0.8, 0.25),
					coupe * CFrame.new(sx * 1, 2.1, 0),
					or_,
					metal,
					DECOR_LIBRE
				)
			end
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
				cf * CFrame.new(cote * 10.6, -1, 0.37), -- Lot 23 : 0,4 mettait leur face au ras de celle du cadre
				PAL.Bark,
				Enum.Material.Wood
			)
		end
		-- Lot 23 : le dos, vu des bases et en vol, était un mur brun nu de 40 studs par paire. Tenture à losange entre deux
		-- barres d'or, tenue par deux traverses logées entre les poteaux.
		local function dos(nom: string, taille: Vector3, y: number, z: number, couleur: Color3, mat: Enum.Material)
			local tourne = if taille.X == taille.Y then math.pi / 4 else 0 -- les carrés se posent en losange
			Build.part(
				village,
				nom,
				taille,
				cf * CFrame.new(0, y, z) * CFrame.Angles(0, 0, tourne),
				couleur,
				mat,
				DECOR_LIBRE
			)
		end
		-- Lot 25 : de la couleur du fond et à peine saillantes, on n'en voyait que l'arête éclairée, un fil rose. De vraies
		-- poutres, plus claires et plus épaisses.
		local poutre = Color3.fromRGB(148, 98, 74)
		dos("ClassementTraverse", Vector3.new(20.1, 1.2, 0.8), 10, 1.04, poutre, Enum.Material.Wood)
		dos("ClassementTraverse", Vector3.new(20.1, 1.2, 0.8), -9, 1.04, poutre, Enum.Material.Wood)
		dos("ClassementDos", Vector3.new(10, 14, 0.2), 1, 0.88, PAL.Banner, Enum.Material.Fabric)
		dos("ClassementDosOr", Vector3.new(11, 0.5, 0.4), 8.2, 0.95, PAL.Gold, Enum.Material.Foil)
		dos("ClassementDosOr", Vector3.new(11, 0.5, 0.4), -6.2, 0.95, PAL.Gold, Enum.Material.Foil)
		dos("ClassementDosOr", Vector3.new(3.6, 3.6, 0.3), 1.4, 1.05, PAL.Gold, Enum.Material.Foil)
		dos("ClassementDos", Vector3.new(2.3, 2.3, 0.3), 1.4, 1.08, Color3.fromRGB(88, 40, 120), Enum.Material.Fabric)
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
			CFrame.new(side * (Layout.PathWidth / 2 + 10), 0, Layout.WildEntranceZ + 6)
				* CFrame.Angles(0, if side < 0 then 0 else math.pi, 0),
			1
		)
		-- Lot 23 : 30 -> 37, entre deux haies (elle était plantée dans la première)
		lantern(village, Vector3.new(side * (Layout.PathWidth / 2 + 2), 0, Layout.WildEntranceZ + 37))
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
		-- Lot 24 (F94) : bien plus large que le passage : les falaises (World/FalaiseVillage) cachent les bords du rideau
		Vector3.new(360, 60, 2),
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
	local zNordRes = cz.Z + 70 + 34 -- audit F146 : la mer se voyait entre l'herbe et les collines
	Build.part(
		village,
		"ReserveColisee",
		Vector3.new(math.max(rs.X + 40, Layout.VillageSize.X) + 36, 2, zNordRes - zSud),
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

-- Lot 23 : `surToit` = cristaux seuls, serrés sur la profondeur (la dalle carrée débordait du toit des classements, dans le
-- vide). Au sol, socle rond dont 0,15 stud dépasse, et cristaux enfoncés selon leur taille. Largeur plafonnée à 1,9 : à
-- partir de 2, Build.part choisit le cristal flottant à deux pointes.
local function crystalCluster(parent: Instance, cf: CFrame, color: Color3, s: number, surToit: boolean?)
	local large, profondeur = math.min(0.9 * s, 1.9), if surToit then 0.2 * s else s
	for k, d in { { 0, 0, 3.2, 0 }, { 1.1, 0.6, 2.2, 20 }, { -1, -0.5, 1.8, -24 }, { 0.3, -1.1, 1.4, 12 } } do
		deco(
			parent,
			"Cristal",
			Vector3.new(large, d[3] * s, large),
			cf
				* CFrame.new(d[1] * s, (d[3] / 2 - 0.2) * s, d[2] * profondeur)
				* CFrame.Angles(math.rad(d[4]), math.rad(45 + k * 30), math.rad(d[4] * 0.5)),
			color,
			Enum.Material.Glass,
			{ Transparency = 0.15, CastShadow = false }
		)
	end
	if not surToit then
		deco(
			parent,
			"CristalSocle",
			Vector3.new(0.6, 3.4, 3.4) * s,
			cf * CFrame.new(0, 0.15 - 0.3 * s, 0) * CFrame.Angles(0, 0, math.pi / 2),
			PAL.CobbleDark,
			Enum.Material.Rock
		).Shape =
			Enum.PartType.Cylinder
	end
end

local FLOWER_COLORS = {
	Color3.fromRGB(255, 150, 210),
	Color3.fromRGB(255, 220, 110),
	Color3.fromRGB(170, 140, 255),
	Color3.fromRGB(255, 255, 255),
}

-- Lot 23 : vraie fleur (formes « Tige » et « Corolle ») ; les boules sans tige passaient pour des œufs, dans un jeu où l'on
-- vole des œufs. cf = pied, h = hauteur. Secours, en deux pièces aussi : tige et disque de pétales incliné.
local function fleur(parent: Instance, cf: CFrame, couleur: Color3, h: number)
	local lisse = Enum.Material.SmoothPlastic
	if Build.forme(parent, "FleurTige", "Tige", Vector3.one * h, cf, Color3.new(1, 1, 1), lisse) then
		Build.forme(parent, "FleurCorolle", "Corolle", Vector3.one * h, cf, couleur, lisse)
		return
	end
	Build.part(
		parent,
		"FleurTige",
		Vector3.new(0.12, 0.86 * h, 0.12),
		cf * CFrame.new(0, 0.43 * h, 0),
		Color3.fromRGB(70, 150, 60),
		lisse,
		DECOR_LIBRE
	)
	Build.shape(
		parent,
		"FleurCorolle",
		Enum.PartType.Cylinder,
		Vector3.new(0.14, 0.62 * h, 0.62 * h),
		cf * CFrame.new(0, 0.88 * h, 0) * CFrame.Angles(math.rad(-20), 0, math.pi / 2),
		couleur,
		lisse,
		DECOR_LIBRE
	)
end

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
	-- Lot 23 : tapis de feuillage et deux rangs de fleurs en quinconce, chacune un peu différente. Tirage à part : celui du
	-- fichier place les cerisiers du village, qui ne doivent pas bouger.
	deco(
		parent,
		"MassifVerdure",
		Vector3.new(2.5, 0.2, len - 0.5),
		cf * CFrame.new(0, 0.83, 0),
		Color3.fromRGB(88, 160, 78),
		Enum.Material.LeafyGrass,
		DECOR_LIBRE
	)
	local tirage = Random.new(math.floor(math.abs(cf.X * 7 + cf.Z * 13)))
	local n = math.floor(len) - 1
	for k = 0, n - 1 do
		local x = (k % 2 - 0.5) * 1.5 + tirage:NextNumber(-0.15, 0.15)
		local z = -len / 2 + 0.9 + k * (len - 1.8) / (n - 1)
		local tourne, penche = tirage:NextNumber(0, math.pi * 2), tirage:NextNumber(0.06, 0.24)
		fleur(
			parent,
			cf * CFrame.new(x, 0.78, z) * CFrame.Angles(0, tourne, 0) * CFrame.Angles(penche, 0, 0),
			FLOWER_COLORS[k % #FLOWER_COLORS + 1],
			tirage:NextNumber(1.25, 1.65)
		)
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
	Or = PAL.Gold,
	Flamme = Cr(255, 140, 50),
	Paille = Cr(232, 192, 104),
	Rouge = Cr(200, 44, 52),
	Creme = Cr(250, 232, 190),
	Bleu = Cr(70, 120, 232),
	Eau = Cr(110, 196, 240),
	Lumiere = Cr(255, 186, 110),
	Texte = Cr(255, 230, 160),
	TexteContour = Cr(58, 32, 18),
}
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

-- Lot 24 (F445) : modèle du kit de décor (Assets.Decor), pied en `sol`, `hauteur` en studs, teinte multipliée sur sa texture.
-- Une seule pièce aux facettes douces au lieu de boules et de pavés empilés. nil hors de Studio (essais Lune) : l'appelant garde
-- alors ses pièces simples.
local function rKit(
	parent: Instance,
	nom: string,
	sol: CFrame,
	hauteur: number,
	teinte: Color3?,
	collision: boolean?
): Model?
	local source = DecorKit.find(nom)
	if not source then
		return nil
	end
	local m = source:Clone()
	local _, t = m:GetBoundingBox()
	m:ScaleTo(m:GetScale() * hauteur / t.Y)
	m:PivotTo(sol)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			rFinir(d, collision)
		elseif teinte and d:IsA("SurfaceAppearance") then
			d.Color = teinte
		end
	end
	m.Parent = parent
	return m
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

-- Toit de tour évasé (forme modelée « Cone ») et son épi doré : cf = centre de la base, a = rayon, h = hauteur.
-- Lot 23 : huit coins pleine largeur se croisaient en couronne de dents, plate au sommet. Secours : quatre disques empilés.
local function rToitCone(parent: Instance, cf: CFrame, a: number, h: number, color: Color3)
	local tuiles = Enum.Material.ClayRoofTiles
	local pied = cf * CFrame.new(0, -0.03, 0) -- à peine enfoncé : jamais au ras du dessus de la tour
	if not Build.forme(parent, "ToitCone", "Cone", Vector3.new(2 * a, h, 2 * a), pied, color, tuiles) then
		for k, d in { 1, 0.72, 0.45, 0.2 } do
			rCyl(parent, "ToitCone", h / 4, 2 * a * d, pied * CFrame.new(0, (k - 0.5) * h / 4, 0), color, tuiles)
		end
	end
	rBoule(parent, "Epi", Vector3.one * 0.7, cf * CFrame.new(0, h + 0.15, 0), REF.Or, Enum.Material.Foil)
end

-- Lanterne suspendue (chaîne, chapeau, verre ambré ; V253 : le fond est retiré) sous un point d'attache. Renvoie le verre
-- (porte la lumière). Secours de la lanterne du kit (essais hors Studio).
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
		Neon.LAMPE,
		Enum.Material.Neon
	)
	verre.Transparency = 0.1
	return verre
end

-- Lanterne de l'entrée ; g = point au sol. Lot 24 (F447) : la même lanterne que dans le village, en plus petit, et elle
-- éclaire. Avant : un cube jaune pendu à une potence, sans cage ni lumière.
local function rLanterne(parent: Instance, g: CFrame): Part
	if rKit(parent, "Lanterne", g, 7.2) then
		return verreLanterne(parent, g, 7.2 / 11.5) -- 11,5 : hauteur du modèle au village (échelle 1 du verre)
	end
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

-- Brasero de fer sur fût (V253 : un fût au lieu du trépied de 3 barres) ; g = point au sol.
local function rBrasero(parent: Instance, g: CFrame, haut: number): Part
	rCyl(parent, "BraseroPied", haut - 0.2, 0.55, g * CFrame.new(0, (haut - 0.2) / 2, 0), REF.Fer, Enum.Material.Metal)
	rCyl(parent, "BraseroCoupe", 0.6, 1.7, g * CFrame.new(0, haut, 0), REF.Fer, Enum.Material.Metal)
	rCyl(parent, "BraseroBraises", 0.15, 1.3, g * CFrame.new(0, haut + 0.32, 0), Neon.BRAISE, Enum.Material.Neon)
	local f = rPart(
		parent,
		"BraseroFlamme",
		Vector3.new(0.55, 1.1, 0.55),
		g * CFrame.new(0.15, haut + 0.95, 0) * CFrame.Angles(0, math.rad(45), 0),
		Neon.BRAISE,
		Enum.Material.Neon
	)
	f.Transparency = 0.15
	return f
end

-- Arbre du kit, comme dans le village ; fleuri = cerisier rose. Secours : tronc en deux tronçons, couronne en 3 boules (Lot 24,
-- F445 : c'était l'arbre de toutes les bases, des boules lisses posées sur un bâton).
local function rArbre(parent: Instance, rng: Random, g: CFrame, s: number, fleuri: boolean)
	local base = g * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0)
	if rKit(parent, if fleuri then "Cerisier" else "ArbreVert", base * CFrame.new(0, -0.3, 0), 14 * s) then
		return
	end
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
			-- Lot 23 : le grain sombre de Grass scintillait sur ces roses pâles, comme de la neige de télévision
			if fleuri then Enum.Material.SmoothPlastic else Enum.Material.LeafyGrass
		)
	end
end

-- Buisson fleuri du kit ; secours : une boule et une fleur.
local function rBuisson(parent: Instance, rng: Random, g: CFrame, s: number, fleurs: boolean)
	if rKit(parent, "Buisson", g * CFrame.new(0, -0.15, 0) * CFrame.Angles(0, g.Position.X, 0), 2.75 * s) then
		return
	end
	local boule = g * CFrame.new(0, 1.1 * s, 0)
	rBoule(parent, "Buisson", Vector3.one * 2.9 * s, boule, REF.Feuilles[1], Enum.Material.LeafyGrass)
	if fleurs then
		local a = rng:NextNumber(0, math.pi * 2)
		rBoule(
			parent,
			"Fleur",
			Vector3.one * 0.55,
			g * CFrame.new(math.cos(a) * 1.1 * s, 2.1 * s, math.sin(a) * 0.9 * s),
			REF.Fleurs[rng:NextInteger(1, #REF.Fleurs)],
			Enum.Material.SmoothPlastic
		)
	end
end

-- Rocher du kit, enfoncé d'un cinquième, gris chaud ou verdi par la mousse. Secours : deux blocs coiffés de mousse (Lot 24,
-- F445 : dans la cour, ces pavés presque noirs ne ressemblaient pas à des pierres).
local function rRocher(parent: Instance, rng: Random, g: CFrame, s: number, mousse: boolean)
	local c = g
		* CFrame.new(0, 0.75 * s, 0)
		* CFrame.Angles(math.rad(rng:NextNumber(-8, 8)), rng:NextNumber(0, 6.28), math.rad(rng:NextNumber(-8, 8)))
	local teinte = if mousse then Cr(206, 226, 176) else Cr(255, 238, 214)
	if rKit(parent, "Rocher", c * CFrame.new(0, -1.3 * s, 0), 2.6 * s, teinte, true) then
		return
	end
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
			-- Lot 24 (F448) : le palier le plus prestigieux avait la cour la plus sombre (60, 45, 90). Marbre ivoire et or.
			floor = Color3.fromRGB(240, 220, 182),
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
				if rebirths >= 6 then Neon.pour(stageCore) else PAL.Gold,
				if rebirths >= 6 then Enum.Material.Neon else Enum.Material.Foil,
				{ CanCollide = false, CastShadow = false }
			)
			ring.Shape = Enum.PartType.Cylinder
			if rebirths >= 6 then
				ring.Transparency = 0.35
			end
		end
	end
	-- Incubateurs : liseré d'or au sol (palier 2), lueur du stade (palier 5). Lot 23 : plus rien aux places du Roll, où un
	-- disque plein de 8 studs flottait au-dessus de l'allée tant que l'autel n'était pas acheté (l'autel a sa propre lumière)
	if rebirths >= 2 then
		for i = 1, GameConfig.Eggs.MaxIncubators do
			local sp = Layout.incubatorLocalBrut(i)
			local ring = deco(
				f,
				"CouronneStation",
				Vector3.new(0.16, 9.9, 9.9), -- dépasse de 0,25 l'anneau de runes du nid (9,4), dessus 0,03 plus bas que lui
				at(Vector3.new(sp.X, 0.1, sp.Z)) * CFrame.Angles(0, 0, math.pi / 2),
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
	-- Palier 2 : cristaux de la couleur du stade autour des perchoirs
	if rebirths >= 2 then
		for _, p in
			{
				Vector3.new(-36.25, 0.1, 26.25),
				Vector3.new(36.25, 0.1, 26.25),
				-- Lot 23 : (-24 ; 12) tombait sur la cour, dans la sortie d'un habitat ; place symétrique de la dernière
				Vector3.new(-30, 0.1, 32.5),
				Vector3.new(30, 0.1, 32.5),
			}
		do
			crystalCluster(f, at(p), accent, 1.3)
		end
	end
	-- Palier 4 : couronne de cristaux flottants au-dessus du collecteur (Layout.LocalBrut.Funnel, 2026-12-17)
	-- Lot 23 : resserrée sur le bassin (rayon 14 -> 5,2) et abaissée de 4,3 : dans la petite base, elle flottait au-dessus de
	-- l'enclos des lézards et du tapis de vente, à la hauteur où les dragons déposent leurs orbes. Pointes ouvertes vers le haut.
	if rebirths >= 4 then
		for k = 0, 5 do
			local a = k / 6 * math.pi * 2
			local c = deco(
				f,
				"CristalFlottant",
				Vector3.new(1.2, 3.4, 1.2),
				at(Layout.LocalBrut.Funnel + Vector3.new(math.cos(a) * 5.2, 3.7 + k % 2, math.sin(a) * 5.2))
					* CFrame.Angles(0, -a, math.rad(-12)),
				accent,
				Enum.Material.Glass,
				{ Transparency = 0.1, CanCollide = false, CastShadow = false }
			)
			if k % 2 == 0 then
				Build.light(c, accent, 12, 0.5)
			end
		end
	end
	-- Palier 6 : runes lumineuses le long de l'allée centrale et bannières contre les remparts
	-- Lot 23 : ces cotes dataient de la base de 110 studs : la moitié des runes passait devant la porte et les six mâts se
	-- dressaient derrière le mur. Runes entre l'apparition et le collecteur, au bord de l'allée (demi-largeur 3,5) ; mâts
	-- réduits à 0,7 contre la face intérieure du mur (39,5), entre les nids à gauche et entre les autels du Roll à droite.
	if rebirths >= 6 then
		for k = 0, 5 do
			for side = -1, 1, 2 do
				deco(
					f,
					"Rune",
					Vector3.new(1.4, 0.12, 1.4),
					at(Vector3.new(side * 5.1, 0.3, -28.6 + k * 2.7)) * CFrame.Angles(0, math.rad(45), 0),
					accent,
					Enum.Material.Glass,
					{ Transparency = 0.2, CanCollide = false, CastShadow = false }
				)
			end
		end
		for _, m in { { -39.2, 14 }, { -39.2, 0.5 }, { -39.2, -10.5 }, { 39.2, 15 }, { 39.2, 5 }, { 39.2, -5 } } do
			banner(f, at(Vector3.new(m[1], 0.1, m[2])) * CFrame.Angles(0, math.pi / 2, 0), 0.7)
		end
	end
	-- Palier 9 : rien de plus ici. Lot 23 : l'arche dorée de l'ancienne base barrait la vue 15 studs devant la porte et cachait
	-- le nom du propriétaire ; le crâne d'entrée porte déjà les ornements de ce palier.
	-- bannières aux couleurs du stade (au lieu du violet sombre du village)
	-- Lot 24 (F448) : aux stades dorés, un tissu doré passait pour de la toile de jute. Pourpre royal, losange d'or.
	local tissu = if accent.G > 0.6 and accent.B < 0.4
		then Color3.fromRGB(126, 52, 190)
		else accent:Lerp(Color3.new(1, 1, 1), 0.15)
	for _, d in f:GetDescendants() do
		if d:IsA("BasePart") and d.Name == "Banniere" then
			d.Color = tissu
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
				p.Color = Neon.pour(Color3.fromRGB(214, 110, 255))
				p.Transparency = 0.15
			end
			p.Parent = st
		end
	end
	local centre = Build.part(
		st,
		"Interaction",
		Vector3.new(2, 2, 2),
		cf * CFrame.new(-5.5, 3, 0), -- audit F199 : autel éloigné du panneau (au centre, « Fusionner » gagnait sur ses cases)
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

-- ===== V312 (2026-12-19, retours du véritable test joueur) : base compacte COMMUNE aux quatre bases =====
-- Plan validé : PLAN_REORGANISATION_V312.md. Porte draconique (nom gravé, évolue avec les Renaissances) → apparition
-- entre les deux grands panneaux (client : UI/Pupitres) → collecteur magique au centre, vente dorée juste à droite,
-- cour des lézards à gauche → piste (PisteService) → 8 nids en double arc. Socles du Roll (client : SoclesFx) le long du
-- rempart droit, nids d'incubation le long du rempart gauche. Plus de forge, de donjon ni de texte flottant.
-- Pièces de gameplay identiques (noms, tailles, attributs) : Collecteur, ZoneVente, Incubateur<i>, Roll<i>,
-- Perchoir<i>, Vortex, PanneauAmeliorations, Enseigne. Cotes de construction (réduites ensuite par Layout.Echelle).
local V3 = {
	Ivoire = Color3.fromRGB(232, 222, 198),
	Rune = Color3.fromRGB(255, 192, 72), -- or des runes, tel qu'on le voit (les pièces au néon passent par Neon.pour)
	Magie = Color3.fromRGB(110, 220, 255),
	Violet = Color3.fromRGB(150, 100, 230),
	Banniere = Color3.fromRGB(218, 50, 62), -- Lot 24 : 170, 40, 50 paraissait presque noir à l'ombre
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
		Yeux = { couleur = Neon.pour(yeux), matiere = Enum.Material.Neon },
	}
	if not Sculptures.poser(parent, "TeteDragon", sol, taille, t) then
		teteDragon(parent, sol * CFrame.new(0, taille * 0.27, 0), taille / 5.6, pierre, yeux)
	end
end

-- Anneau de rune au sol (seul le liseré lumineux dépasse). Diamètre d.
local function anneauRune(parent: Instance, cf: CFrame, d: number, couleur: Color3, pierre: Color3)
	local r = rCyl(parent, "AnneauRune", 0.06, d, cf * CFrame.new(0, 0.03, 0), Neon.pour(couleur), Enum.Material.Neon)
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
	-- Lot 24 (F439) : les allées de la porte et du Roll touchent la cour bord à bord, à la même hauteur. Elles la recouvraient
	-- d'un demi-stud, un peu plus haut ou plus bas : une fine ligne sombre coupait le dallage.
	rPart(A, "AlleePorte", Vector3.new(14, 0.3, 10.5), L(0, 0.1, -36.25), REF.Dalle, Enum.Material.Cobblestone, true)
	-- Lot 25 : de chaque côté de l'allée, la pelouse de la base finissait en marche noire et l'herbe changeait de couleur d'un
	-- coup. Une bordure de pierre marque ce seuil, du rempart à l'allée.
	for _, sx in { -1, 1 } do
		rPart(A, "Seuil", Vector3.new(5, 0.44, 1.1), L(sx * 9.4, 0.08, -42), REF.PierreOmbre, Enum.Material.Slate, true)
	end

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
		rToitCone(A, g * CFrame.new(0, 8.8, 0), 3.6, 4.5, REF.Ardoise)
		-- Lot 24 (F290) : bannière rouge vif à barre et losange d'or (avant : un rectangle presque noir, sans motif)
		local drap = LA(Vector3.new(c[1] * (M - 2.1), 5, c[2] * (M - 2.1)), Vector3.new(0, 5, 0))
			* CFrame.new(0, 0, -0.12)
		local barre, losange = CFrame.new(0, 1.9, 0), CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, math.pi / 4)
		rPart(A, "TourBanniere", Vector3.new(2.2, 3.8, 0.15), drap, V3.Banniere, Enum.Material.Fabric)
		rPart(A, "TourBanniereOr", Vector3.new(2.6, 0.3, 0.26), drap * barre, REF.Or, Enum.Material.Foil)
		rPart(A, "TourBanniereOr", Vector3.new(1, 1, 0.24), drap * losange, REF.Or, Enum.Material.Foil)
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
			rPart(A, "PilierRune", Vector3.new(0.9, 4.6, 0.08), L(x, 6.5, zP - 1.93), Neon.OR, Enum.Material.Neon)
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
		rPart(A, "ArcRunes", Vector3.new(2 * PORTE - 2, 0.25, 0.3), L(0, 10, zP - 1.75), Neon.OR, Enum.Material.Neon)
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
		local stade = Neon.pour(VortexStages.forRebirths(math.max(rebirths, 0)).core)
		for k, gm in gemmes do
			local allumee = rebirths >= k * 2 - 1 -- 1 gemme aux Renaissances 1, 3, 5, 7, 9
			gm.Color = if allumee then stade else REF.PierreSombre
			gm.Material = if allumee then Enum.Material.Neon else Enum.Material.Glass
		end
		arc.Color = if rebirths >= 1 then stade else Neon.OR
		for _, f in flammes do
			f.Color = if rebirths >= 6 then stade else Neon.BRAISE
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
		-- Lot 24 (F441) : runes, yeux et gemme de la vraie couleur du stade (l'émeraude s'affichait cyan, l'or citron)
		local stade = Neon.pour(VortexStages.forRebirths(math.max(rebirths, 0)).core)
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
					d.Color = if rebirths >= 1 then stade else Neon.pour(V3.Rune)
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
	local function bord(k: number, retrait: number?): Vector3
		local a, r = k * 2 * math.pi / NM, retrait or 0
		return Vector3.new(col.X + math.cos(a) * (7 - r), 1, col.Z + math.sin(a) * (5 - r))
	end
	-- Lot 25 : chaque bloc s'arrête juste à l'angle extérieur (demi-largeur 0,7). Tous rallongés de la même longueur, ils se
	-- croisaient ou laissaient une fente verticale aux angles.
	local function coin(k: number): number
		local a, b = (bord(k) - bord(k - 1)).Unit, (bord(k + 1) - bord(k)).Unit
		return 0.7 * math.tan(math.acos(math.clamp(a:Dot(b), -1, 1)) / 2)
	end
	for k = 0, NM - 1 do
		local p1, p2 = bord(k), bord(k + 1)
		local e1, e2 = coin(k), coin(k + 1)
		local cfM = LA((p1 + p2) / 2, p2) * CFrame.new(0, 0, (e1 - e2) / 2)
		local long = (p2 - p1).Magnitude + e1 + e2
		rPart(
			A,
			"Margelle",
			-- Lot 23 : un bloc sur deux plus haut de 0,03 : leurs dessus se croisent aux angles et scintillaient
			Vector3.new(1.4, 1.8 + (k % 2) * 0.06, long),
			cfM,
			if k % 2 == 0 then REF.PierreClaire else REF.Pierre,
			Enum.Material.Slate,
			true
		)
		-- Lot 23 : fin filet posé sur le bord intérieur (avant : néon plus large que la pierre, presque blanc) ; les cubes
		-- d'ivoire qui traversaient les cristaux sont retirés. Lot 24 (F449) : ses segments se rejoignent aux angles (chacun
		-- était trop court de 0,35 : le filet était coupé douze fois).
		local r1, r2 = bord(k, 0.45), bord(k + 1, 0.45)
		local li = rPart(
			A,
			"MargelleRune",
			Vector3.new(0.3, 0.16, (r2 - r1).Magnitude + 0.1),
			LA((r1 + r2) / 2, r2) * CFrame.new(0, 0.95 + (k % 2) * 0.02, 0),
			Neon.pour(V3.Magie),
			Enum.Material.Neon
		)
		li.Transparency = 0.2
	end
	-- Lot 23 : fond et eau ovales, glissés sous la margelle : les rectangles laissaient voir les pavés dans les angles
	local fond, onde = L(col.X, 0.2, col.Z), L(col.X, 0.56, col.Z)
	local pierreFond, verre = Enum.Material.Slate, Enum.Material.Glass
	if not Build.forme(A, "FondBassin", "Disque", Vector3.new(13.2, 0.3, 9.2), fond, REF.RocheSombre, pierreFond) then
		rPart(A, "FondBassin", Vector3.new(10.6, 0.3, 7), fond * CFrame.new(0, 0.15, 0), REF.RocheSombre, pierreFond)
	end
	local eau: BasePart = Build.forme(A, "EauMagique", "Disque", Vector3.new(13.2, 0.12, 9.2), onde, V3.Magie, verre)
		or rPart(A, "EauMagique", Vector3.new(10.4, 0.12, 6.8), onde * CFrame.new(0, 0.06, 0), V3.Magie, verre)
	eau.Transparency = 0.35
	eau.CastShadow = false
	rCyl(A, "PiedCristal", 1.1, 3, L(col.X, 1.05, col.Z), REF.PierreSombre, Enum.Material.Slate)
	anneauRune(A, L(col.X, 1.6, col.Z), 3.4, V3.Magie, REF.PierreOmbre)
	-- trois griffes qui enserrent le cristal flottant. Lot 24 (F449) : leurs rochers sortent de l'eau, posés sur le fond du
	-- bassin (ils flottaient 1,2 stud au-dessus), et l'avant reste ouvert (l'un d'eux cachait le bassin derrière le compteur).
	for k = 0, 2 do
		local a = k * 2 * math.pi / 3 + math.pi / 2
		local r = if k == 0 then 1.7 else 2.3 -- celle du fond est sur le petit axe du bassin : son rocher mordait la margelle
		local pied = L(col.X + math.cos(a) * r, 0.3, col.Z + math.sin(a) * r)
		griffe(A, CFrame.lookAt(pied.Position, L(col.X, 0.3, col.Z).Position), 4.9, V3.Ivoire)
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
			if k % 3 == 0 then Neon.OR else Neon.pour(V3.Magie),
			Enum.Material.Neon
		)
		orbe:SetAttribute("Orbite", true)
		orbe:SetAttribute("OrbiteCentre", centreOrbite)
		orbe:SetAttribute("OrbiteRayon", 2.9 + (k % 2) * 0.7)
		orbe:SetAttribute("OrbiteVitesse", 0.9 + (k % 3) * 0.15)
		orbe:SetAttribute("OrbitePhase", k * math.pi / 3)
		orbe:SetAttribute("OrbiteHoule", 0.7)
	end
	-- Lot 23 : pupitre avancé devant la margelle (son bord arrive à 5,73 : la pierre coupait le texte) et relevé vers le
	-- joueur, au lieu de regarder le sol
	rPart(
		A,
		"CompteurPied",
		Vector3.new(4.6, 0.8, 0.5),
		L(col.X, 0.5, col.Z - 6.15),
		REF.PierreSombre,
		Enum.Material.Slate
	)
	local compteur = rPart(
		A,
		"CompteurCollecteur",
		Vector3.new(5.6, 1.1, 0.3),
		L(col.X, 1.15, col.Z - 6.2) * CFrame.Angles(math.rad(28), 0, 0),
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
	-- grande pièce d'or au centre, gravée d'une couronne de runes. Lot 23 : tranche sombre, face d'or et losange frappé (avant :
	-- un disque de néon jaune uni) ; chaque dessus est 0,03 plus haut que le précédent
	rCyl(A, "TapisPiece", 0.08, 4.4, L(sz.X, 0.42, sz.Z), Color3.fromRGB(206, 140, 36), Enum.Material.Foil)
	rCyl(A, "TapisPieceCoeur", 0.1, 3.7, L(sz.X, 0.44, sz.Z), REF.Or, Enum.Material.Foil)
	rPart(
		A,
		"TapisPieceSigne",
		Vector3.new(1.7, 0.1, 1.7),
		L(sz.X, 0.47, sz.Z) * CFrame.Angles(0, math.pi / 4, 0),
		Color3.fromRGB(206, 140, 36),
		Enum.Material.Foil
	)
	rCyl(A, "TapisPieceSigne", 0.1, 0.9, L(sz.X, 0.5, sz.Z), Color3.fromRGB(255, 226, 130), Enum.Material.Foil)
	for k = 0, 7 do
		local a = k * math.pi / 4
		rPart(
			A,
			"TapisRune",
			Vector3.new(0.5, 0.06, 0.5),
			L(sz.X + math.cos(a) * 3.4, 0.4, sz.Z + math.sin(a) * 2.6) * CFrame.Angles(0, a + math.rad(45), 0),
			Neon.pour(VERT_CLAIR),
			Enum.Material.Neon
		)
	end
	-- motif médiéval : bandes dorées le long des grands côtés
	for _, dz in { -3.3, 3.3 } do
		rPart(A, "TapisFrise", Vector3.new(10.4, 0.05, 0.35), L(sz.X, 0.4, sz.Z + dz), REF.Or, Enum.Material.Foil)
	end
	-- cristaux verts sur les bords du cadre, posés sur de petits rochers. Lot 24 (F467) : entre les couloirs des lézards
	for _, c in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
		local x, z = sz.X + c[1] * 4.5, sz.Z + c[2] * 4.6
		rPart(
			A,
			"TapisRoc",
			Vector3.new(1.5, 0.7, 1.5),
			L(x, 0.35, z) * CFrame.Angles(0, 0.6, 0),
			REF.PierreClaire,
			Enum.Material.Rock
		)
		if c[1] > 0 and c[2] < 0 then
			-- Lot 25 : enseigne de bois à l'angle du tapis, au-dessus des lézards (en marche, le plus grand monte à 4,2 studs ;
			-- dressé après la vente, à 5 ; elle commence à 5,08). Au sol, ils cachaient le mot ; six studs plus loin (lot 24),
			-- la stèle seule au milieu de la cour ne disait plus ce qu'elle désignait.
			rPart(A, "TapisMat", Vector3.new(0.45, 6.1, 0.45), L(x, 3.5, z), REF.BoisSombre, Enum.Material.Wood)
			local planche = L(x, 7.3, z)
			local enseigne =
				rPart(A, "EnseigneVente", Vector3.new(4, 1.6, 0.35), planche, REF.Planche, Enum.Material.WoodPlanks)
			for _, dy in { -0.85, 0.85 } do
				local barre = planche * CFrame.new(0, dy, 0)
				rPart(A, "EnseigneVenteOr", Vector3.new(4.3, 0.2, 0.5), barre, REF.Or, Enum.Material.Foil)
			end
			rTexte(enseigne, Enum.NormalId.Front, "Vente", 120)
			rTexte(enseigne, Enum.NormalId.Back, "Vente", 120)
		else
			rCristaux(A, L(x, 0.65, z), VERT, 0.6) -- Lot 23 : cristaux taillés (avant : des cubes de néon presque blancs)
		end
	end

	-- 8. Cour des lézards (reprise des orbes) : bain de sable cerclé de pierres, paniers, abreuvoir
	local cz = Vector3.new(-17.4, 0, -7.5)
	rCyl(A, "CourLezards", 0.2, 11, L(cz.X, 0.3, cz.Z), V3.Sable, Enum.Material.Sand, true)
	for k = 0, 11 do
		local a = k * math.pi / 6
		rRocher(A, rng, L(cz.X + math.cos(a) * 5.8, 0, cz.Z + math.sin(a) * 5.8), 0.45, k % 3 == 0)
	end
	-- Lot 24 (F467) : paniers et abreuvoir rangés de part et d'autre du couloir du quatrième lézard (Layout.trajetLezard)
	for k = -1, 1 do -- Lot 24 (F450) : paniers ouverts, cerclés et garnis de paille (avant : trois tambours pleins)
		local p = L(cz.X - 1.4, 0.4, cz.Z + k * 2.6)
		-- Lot 25 : panier vraiment creux, paille au fond et brins qui dépassent ; plein à ras bord, il ressemblait à un tambour
		local bois, creux = Enum.Material.WoodPlanks, Vector3.new(2.1, 1.05, 2.1)
		if Build.forme(A, "Panier", "Anneau", creux, p, REF.Planche, bois) then
			for _, y in { 0.16, 0.66 } do
				local cercle = Vector3.new(2.28, 0.2, 2.28)
				Build.forme(
					A,
					"PanierBord",
					"Anneau",
					cercle,
					p * CFrame.new(0, y, 0),
					REF.BoisSombre,
					Enum.Material.Wood
				)
			end
			rCyl(A, "PanierPaille", 0.6, 1.8, p * CFrame.new(0, 0.36, 0), REF.Paille, Enum.Material.Sand)
			for b = 0, 2 do
				local brin = CFrame.Angles(0, b * 2.1 + k, 0) * CFrame.new(0.42, 0.86, 0) * CFrame.Angles(0.3, 0, -0.7)
				rPart(A, "PanierBrin", Vector3.new(0.1, 1, 0.1), p * brin, REF.Paille, Enum.Material.Sand)
			end
		else
			rCyl(A, "Panier", 0.95, 1.9, p * CFrame.new(0, 0.47, 0), REF.Planche, bois)
			rCyl(A, "PanierBord", 0.22, 2.2, p * CFrame.new(0, 0.93, 0), REF.BoisSombre, Enum.Material.Wood)
			rCyl(A, "PanierPaille", 0.12, 1.75, p * CFrame.new(0, 0.95, 0), REF.Paille, Enum.Material.Sand)
		end
	end
	-- Lot 23 : un vrai bac, quatre rebords autour d'une eau plus basse qu'eux (avant : une plaque bleue sur un bloc plein)
	local bac = L(cz.X + 4.1, 0, cz.Z) * CFrame.Angles(0, math.pi / 2, 0)
	rPart(A, "Abreuvoir", Vector3.new(3.6, 0.6, 1.2), bac * CFrame.new(0, 0.6, 0), REF.PierreOmbre, Enum.Material.Slate)
	for _, sx in { -1, 1 } do
		local long = bac * CFrame.new(0, 0.75, sx * 0.675)
		rPart(A, "AbreuvoirBord", Vector3.new(4, 0.9, 0.25), long, REF.PierreClaire, Enum.Material.Slate)
		local court = bac * CFrame.new(sx * 1.875, 0.75, 0)
		rPart(A, "AbreuvoirBord", Vector3.new(0.25, 0.9, 1.1), court, REF.PierreClaire, Enum.Material.Slate)
	end
	rPart(A, "AbreuvoirEau", Vector3.new(3.55, 0.12, 1.15), bac * CFrame.new(0, 0.95, 0), REF.Eau, Enum.Material.Glass)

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
			local l = rBoule(A, "Luciole", Vector3.one * 0.35, CFrame.new(centreNid), Neon.OR, Enum.Material.Neon)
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
				l.Color = Neon.pour(c)
				l.Transparency = if r then 0 else 1
			end
		end
		inc:GetAttributeChangedSignal("EggRarity"):Connect(majIncubation)
		majIncubation()
		local pierre = rPart(
			A,
			"PierreNid",
			Vector3.new(3.6, 1.4, 0.35),
			-- Lot 23 : même erreur de signe que le compteur du collecteur, la pierre regardait le sol
			g
				* CFrame.new(0, 0.8, -4.8)
				* CFrame.Angles(math.rad(22), 0, 0),
			REF.PierreClaire,
			Enum.Material.Slate
		)
		plaquesNid[i] = rTexte(pierre, Enum.NormalId.Front, "Libre", 70)
	end
	local function graver(i: number)
		local pret, t = incubators[i]:GetAttribute("ReadyAt") :: number?, plaquesNid[i]
		if not pret then
			t.Text = "Libre"
		else
			local reste = math.ceil(pret - Workspace:GetServerTimeNow()) -- même calcul que le grand chiffre d'IntroFx
			t.Text = if reste <= 0
				then "Prêt à éclore !"
				elseif reste >= 3600 then string.format("%d h %02d", reste // 3600, reste % 3600 // 60)
				else string.format("%d:%02d", reste // 60, reste % 60)
		end
	end
	for i, inc in incubators do
		inc:GetAttributeChangedSignal("ReadyAt"):Connect(function()
			graver(i) -- lot 25 : la pierre restait sur « Libre » jusqu'à une seconde après la pose de l'œuf
		end)
	end
	task.spawn(function() -- temps restant gravé (une fois par seconde, 3 nids par base)
		while model.Parent do
			for i in incubators do
				graver(i)
			end
			task.wait(1 - Workspace:GetServerTimeNow() % 1) -- lot 25 : au changement de seconde, comme le grand chiffre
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
	rPart(A, "AlleeRoll", Vector3.new(8.5, 0.26, 52), L(33.25, 0.12, -10), REF.Dalle, Enum.Material.Cobblestone, true)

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
			anneauRune(ouvertF, frame * CFrame.new(0, 0.08, 0), 12.4, V3.Rune, REF.PierreOmbre)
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
					Vector3.new(0.8, 0.8, 0.16),
					m * CFrame.new(-sx * 1.05, 5.8, 0) * CFrame.Angles(0, 0, math.pi / 4),
					REF.Or,
					Enum.Material.Foil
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
		-- V315 : emplacement scellé NATUREL (plus de disque rose) : terre et mousse cerclées de pierres, menhir gravé qui luit
		-- faiblement. Tout disparaît quand l'habitat est débloqué. Lot 25 : de vrais rochers au lieu de cubes noirs, et les
		-- deux « racines croisées », deux barres droites posées en X, sont retirées.
		rCyl(sceauF, "SceauTerre", 0.2, 8.4, frame * CFrame.new(0, 0.12, 0), REF.Terre, Enum.Material.Ground)
		rCyl(sceauF, "SceauMousse", 0.22, 6, frame * CFrame.new(0.7, 0.18, 0.5), REF.HerbeSombre, Enum.Material.Grass)
		for k = 0, 4 do
			local a = k * 2 * math.pi / 5 + 0.3
			local g = frame * CFrame.Angles(0, a, 0) * CFrame.new(3.9, 0, 0)
			local teinte = if k % 2 == 0 then Cr(206, 226, 176) else Cr(255, 238, 214) -- mêmes teintes que rRocher
			if not rKit(sceauF, "Rocher", g * CFrame.Angles(0, k * 1.9 + i, 0), 1 + (k % 3) * 0.35, teinte) then
				rPart(
					sceauF,
					"SceauPierre",
					Vector3.new(1.5, 0.8 + (k % 3) * 0.3, 1.2),
					g * CFrame.new(0, 0.35, 0) * CFrame.Angles(0.15, 0.7, 0.1),
					if k % 2 == 0 then REF.Roche else REF.RocheSombre,
					Enum.Material.Rock
				)
			end
		end
		local menhir = frame * CFrame.new(0, 1.3, 5.3) * CFrame.Angles(-0.06, 0, 0.04) -- derrière : sortie dégagée
		rPart(sceauF, "SceauMenhir", Vector3.new(1.3, 2.6, 0.8), menhir, REF.PierreOmbre, Enum.Material.Slate)
		-- Lot 24 (F464) : trois coups de griffe, violet sourd. La rune à deux bras levés du lot 23 est reprise par des groupes
		-- extrémistes : pas dans un jeu pour enfants.
		local signe = Color3.fromRGB(96, 64, 150)
		for k = -1, 1 do
			local trait = CFrame.new(k * 0.26, 0.2, -0.42) * CFrame.Angles(0, 0, math.rad(-14))
			local long = if k == 0 then 1.15 else 0.85
			rPart(sceauF, "SceauGriffe", Vector3.new(0.11, long, 0.08), menhir * trait, signe, Enum.Material.Neon).Transparency =
				0.5
		end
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
	-- Lot 25 (F439) : bordure de pierre de chaque côté ; sans elle, l'allée se lisait comme une coupure droite du dallage
	for _, sx in { -1, 1 } do
		rPart(
			A,
			"AlleeBordure",
			Vector3.new(0.5, 0.36, 18),
			L(sx * 3.6, 0.13, -22),
			REF.PierreOmbre,
			Enum.Material.Slate,
			true
		)
	end
	-- Lot 24 (F290, F444) : deux cerisiers contre le mur du fond, décalés des tours dont ils cachaient la bannière. Les deux
	-- arbres de devant et les deux buissons de la porte sont retirés : ils mordaient sur les panneaux d'amélioration.
	for _, c in { { -27.5, 37.6 }, { 27.5, 37.6 } } do
		rArbre(V, rng, L(c[1], 0, c[2]), 0.85, true)
	end
	for _, c in { { -38.5, -30 }, { 38.5, 30 }, { -38.5, 30 }, { 0, 38.5 }, { -34, 38.4 }, { 34, 38.4 } } do
		rBuisson(V, rng, L(c[1], 0, c[2]), 0.8, true)
	end
	for _, c in { { -7.5, -37 }, { 7.5, -37 } } do
		Build.light(rLanterne(A, L(c[1], 0, c[2])), LUMIERE_LANTERNE, 16, 1)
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
	-- V312 (2026-12-19) : la MÊME base compacte pour les quatre bases. Les anciennes bases (V101 à V311) ne servaient plus :
	-- retirées au lot 23, elles restent dans l'historique (commit e019bb4) et dans la version 434 de la place.
	return buildBaseV312(root, index)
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
	-- nid PERCHÉ au sommet d'un piton (accessible en vol) : roches de la couleur du biome, plateforme assez large pour s'y
	-- poser, lueur visible de loin ; le décor aléatoire s'écarte du piton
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
		-- repérable de loin, de jour comme de nuit. Lot 25 : 40 studs et 1,6 blanchissaient toute la colonne de roche la nuit
		Build.light(nest, theme.accent, 28, 0.7)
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
		CFrame.new(pc + Vector3.new(0, 7.4, -6.1)), -- Lot 24 (F446) : à -5,2 elle était DANS le socle (face à -6), invisible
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
	txt.Size = UDim2.fromScale(0.86, 0.84) -- Lot 25 : la seconde ligne touchait les deux bords de la plaque
	txt.Position = UDim2.fromScale(0.07, 0.08)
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
		e.Size = NumberSequence.new(0.85, 0.3) -- Lot 24 : à 0,5 et 18 gouttes par seconde, les jets ne se voyaient pas
		e.Transparency = NumberSequence.new(0.1, 1)
		e.Lifetime = NumberRange.new(0.9, 1.2)
		e.Speed = NumberRange.new(11, 13)
		e.SpreadAngle = Vector2.new(6, 6)
		e.Acceleration = Vector3.new(0, -24, 0)
		e.EmissionDirection = Enum.NormalId.Top
		e.Rate = 26
		e.Parent = jet
	end
	-- Lot 23 : six jardinières de trois fleurs sur la marche basse (large de 1,65, dessus à y = 1), au lieu de 18 boules
	-- posées sur les pavés
	for k = 0, 5 do
		local a = k / 6 * math.pi * 2
		local g = CFrame.new(pc + Vector3.new(math.cos(a) * 14.2, 0.98, math.sin(a) * 14.2)) * CFrame.Angles(0, -a, 0)
		local function rond(nom: string, d: number, h: number, y: number, couleur: Color3, mat: Enum.Material)
			local place = g * CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.pi / 2)
			deco(f, nom, Vector3.new(h, d, d), place, couleur, mat, free).Shape = Enum.PartType.Cylinder
		end
		rond("Jardiniere", 1.5, 0.6, 0.3, PAL.CobbleDark, Enum.Material.Marble)
		rond("JardiniereVerdure", 1.24, 0.2, 0.54, Color3.fromRGB(88, 160, 78), Enum.Material.LeafyGrass)
		for j = 0, 2 do -- en bouquet : chaque fleur penche vers l'extérieur
			fleur(
				f,
				g * CFrame.Angles(0, j * 2 * math.pi / 3, 0) * CFrame.new(0.28, 0.55, 0) * CFrame.Angles(0, 0, -0.24),
				FLOWER_COLORS[(k + j) % #FLOWER_COLORS + 1],
				1.4 + j * 0.15
			)
		end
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
			crystalCluster(f, cf * CFrame.new(0, 13.3, -0.25), Color3.fromRGB(255, 210, 120), 0.9, true)
			for _, lx in { -15, 15 } do
				-- Lot 23 : posée sur les pavés (0,6 ; son pied était enterré) et seulement du côté libre : celle de l'intérieur
				-- traversait le socle du panneau voisin. 15 au lieu de 14 : hors du prolongement de l'allée de la base.
				local pied = (cf * CFrame.new(lx, -13.45, -1)).Position
				if math.abs(pied.Z - pc.Z) > 10 then
					lantern(f, pied)
				end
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
					st.Color = Color3.fromRGB(58, 22, 96) -- Lot 23 : contour d'or sur lettres d'or, elles se collaient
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
		-- Lot 24 (F401) : guirlande de buissons fleuris du kit, piquée de grosses fleurs, posée SUR la poutre (dessus à 15,8).
		-- Avant : sept boules roses au grain de neige, à moitié enfoncées dedans.
		for k = -2, 2 do
			local pied = cf * CFrame.new(k * 3.5, 15.65, 0) * CFrame.Angles(0, math.pi / 2 + k * 0.1, 0)
			if not rKit(f, "Buisson", pied, 1.9 + (k * k % 3) * 0.2) then
				Build.shape(
					f,
					"FeuillesArche",
					Enum.PartType.Ball,
					Vector3.one * 2.6,
					pied * CFrame.new(0, 0.6, 0),
					REF.Feuilles[1],
					Enum.Material.LeafyGrass,
					DECOR_LIBRE
				)
			end
		end
		for k = -3, 3 do -- une fleur devant, une derrière
			local d = 1.15 + (k * k % 5) * 0.12
			Build.shape(
				f,
				"FleursArche",
				Enum.PartType.Ball,
				Vector3.one * d,
				cf * CFrame.new(k * 2.5, 16.5 + (k * k % 3) * 0.35, if k % 2 == 0 then 1 else -1),
				if k % 3 == 0 then Color3.fromRGB(255, 232, 244) elseif k % 2 == 0 then PAL.Blossom else PAL.BlossomDeep,
				Enum.Material.SmoothPlastic,
				DECOR_LIBRE
			)
		end
	end
	-- 5) Grandes formations de cristaux aux quatre coins de la place
	for k = 0, 3 do
		local ang = (k + 0.5) / 4 * math.pi * 2
		-- Lot 23 : un cristal traversait le pied de la lanterne voisine ; ici, 0,7 stud de libre de tous côtés (allée, haie)
		local p = pc + Vector3.new(math.cos(ang) * 64, 0, math.sin(ang) * 60.1)
		if (math.abs(p.X) > Layout.PathWidth / 2 + 6 or p.Z > pc.Z) and not Layout.inBaseArea(p, 6) then
			-- Lot 25 : bleu franc ; la nuit, le bleu pâle (150, 220, 255) devenait presque blanc sous les lanternes
			crystalCluster(f, CFrame.new(p) * CFrame.Angles(0, ang, 0), Color3.fromRGB(74, 158, 240), 2.4)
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
		-- Lot 24 (F451) : l'allée du village finissait dans l'herbe, 8 studs avant la porte. Un parvis rond, au croisement des
		-- deux directions, et un pavage dans l'axe de la base la relient au dallage (AlleePorte finit à 33,2, dessus à 0,2).
		local seuil, bout = 33.2, Layout.BaseSize.Z / 2 + 8
		local axe = o * CFrame.new(0, 0, -(seuil + bout) / 2)
		local rond = CFrame.new(to) * CFrame.Angles(0, 0, math.pi / 2)
		local libre, pierre = { CanCollide = false }, Enum.Material.Cobblestone
		deco(
			f,
			"ParvisPave",
			Vector3.new(11.2, 0.24, bout - seuil),
			axe * CFrame.new(0, 0.08, 0),
			REF.Dalle,
			pierre,
			libre
		)
		for _, d in { { h = 0.16, d = 16.4, c = PAL.CobbleDark }, { h = 0.24, d = 15, c = REF.Dalle } } do
			local place = rond + Vector3.new(0, d.h / 2, 0)
			deco(f, "Parvis", Vector3.new(d.h, d.d, d.d), place, d.c, pierre, libre).Shape = Enum.PartType.Cylinder
		end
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
		-- Lot 23 : à 146°, le massif 3 barrait l'allée de la base 3 ; il prend la place symétrique du massif 1 (124°)
		local a = (if i == 3 then 2.75 else i + 0.25) / 8 * math.pi * 2
		local p = pc + Vector3.new(math.cos(a), 0, math.sin(a)) * (Layout.PlazaRadius + 3)
		if math.abs(p.X) < Layout.PathWidth / 2 + 4 and p.Z < pc.Z then
			continue
		end
		if (math.abs(p.X) < Layout.AvenueHalf and p.Z > pc.Z) or surAlleeBase(p, 5) then
			continue
		end
		if i % 2 == 0 then
			crystalCluster(f, CFrame.new(p) * CFrame.Angles(0, a, 0), Color3.fromRGB(146, 104, 246), 1.6)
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
	-- Lot 24 (F94) : ce voile n'avait que la largeur du mur : on en voyait les deux bords droits et le pied blanc. Il est
	-- maintenant bien plus large que la vue, naît sous le niveau du sol et laisse deviner le ciel.
	fin.Transparency = 1
	local voile = Build.part(
		wild,
		"VoileFin",
		Vector3.new(620, 96, 1),
		CFrame.new(0, 34, endZ - 3),
		Color3.new(),
		nil,
		{ CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
	)
	rideau(voile, 92, Color3.fromRGB(46, 24, 104), Color3.fromRGB(150, 96, 255), 0.45, 0.35)
	for _, b in voile:GetChildren() do
		if b:IsA("Beam") then
			b.Enabled = true
		end
	end
	Monde9.facesPleines(gardiens())
end

return WorldBuilder
