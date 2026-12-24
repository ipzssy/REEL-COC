--!strict
-- Modèles de PROTOTYPE assemblés à partir de primitives, par archétype (silhouettes distinctes).
-- Ils seront remplacés par les maillages Blender importés dans ReplicatedStorage.Assets (même nom de modèle) :
-- si ReplicatedStorage.Assets.<model> existe, il est cloné à la place. Voir BLENDER_ASSETS.md.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Accroches = require(script.Parent.Parent.Config.Accroches)
local DragonDepart = require(script.Parent.Parent.Config.DragonDepart)
local Neon = require(script.Parent.Neon)

local ModelFactory = {}

local ELEMENT_COLORS: { [string]: Color3 } = {
	Feu = Color3.fromRGB(240, 90, 40),
	Glace = Color3.fromRGB(150, 215, 255),
	Foudre = Color3.fromRGB(255, 225, 60),
	Nature = Color3.fromRGB(90, 200, 90),
	Eau = Color3.fromRGB(60, 140, 240),
	Terre = Color3.fromRGB(170, 120, 70),
	Vent = Color3.fromRGB(190, 245, 225),
	Lumiere = Color3.fromRGB(255, 240, 180),
	Tenebres = Color3.fromRGB(90, 40, 130),
	Cristal = Color3.fromRGB(220, 130, 255),
	Cosmos = Color3.fromRGB(70, 60, 220),
	Neant = Color3.fromRGB(35, 25, 50),
	Poison = Color3.fromRGB(140, 230, 60),
	Metal = Color3.fromRGB(170, 180, 195),
}
ModelFactory.ElementColors = ELEMENT_COLORS

-- Phase 7 : sur un maillage texturé, une teinte multipliée assombrissait la texture (mutations illisibles) :
-- la mutation REMPLACE désormais la texture par sa matière (or massif, verre de diamant, champ d'énergie...).
type Look = { color: Color3?, material: Enum.Material?, transparency: number?, reflectance: number? }
local MUTATION_LOOK: { [string]: Look } = {
	Or = { color = Color3.fromRGB(255, 196, 46), material = Enum.Material.Foil, reflectance = 0.15 },
	Diamant = { color = Color3.fromRGB(160, 240, 255), material = Enum.Material.Glass, transparency = 0.2 },
	ArcEnCiel = { color = Color3.fromRGB(255, 120, 200), material = Enum.Material.SmoothPlastic, reflectance = 0.1 },
	Radioactif = { color = Color3.fromRGB(90, 230, 50), material = Enum.Material.Neon, transparency = 0.15 },
	Galactique = { color = Color3.fromRGB(120, 80, 255), material = Enum.Material.ForceField },
	Spectral = { color = Color3.fromRGB(215, 230, 255), material = Enum.Material.Glass, transparency = 0.55 },
	Astral = { color = Color3.fromRGB(255, 236, 190), material = Enum.Material.Foil, reflectance = 0.25 },
}

local function p(
	model: Model,
	name: string,
	shape: Enum.PartType,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	mat: Enum.Material?
): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = shape
	part.Size = size
	part.CFrame = cf
	part.Color = color
	part.Material = mat or Enum.Material.SmoothPlastic
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Parent = model
	return part
end

local function wing(model: Model, side: number, span: number, color: Color3, style: string)
	if style == "Aucune" then
		return
	end
	local mat = if style == "Énergie" or style == "Cristal" then Enum.Material.Neon else Enum.Material.SmoothPlastic
	local w = p(
		model,
		"Aile",
		Enum.PartType.Block,
		Vector3.new(span, 0.25, span * 0.55),
		CFrame.new(side * (span / 2 + 0.6), 1.4, 0.2) * CFrame.Angles(0, 0, side * math.rad(15)),
		color,
		mat
	)
	w.Transparency = if style == "Énergie" then 0.35 else 0
	if style == "Doubles paires" then
		p(
			model,
			"Aile",
			Enum.PartType.Block,
			Vector3.new(span * 0.7, 0.2, span * 0.4),
			CFrame.new(side * (span * 0.35 + 0.6), 1.1, 1.3) * CFrame.Angles(0, 0, side * math.rad(25)),
			color,
			mat
		)
	end
end

ModelFactory.DragonScale = 1.35

-- Jeu d'animations par famille : mêmes os que les modèles v2 pour les familles à pattes (dragon_especes.py)
local ANIM_PAR_FAMILLE: { [string]: string } = {
	Draconet = "Dragon_Quadrupede",
	Behemoth = "Dragon_Quadrupede",
	Quadrupede = "Dragon_Quadrupede",
	Plume = "Dragon_Quadrupede",
	Cristallin = "Dragon_Quadrupede",
	Astral = "Dragon_Quadrupede",
	Wyverne = "Dragon_Wyverne",
	Spectral = "Dragon_Wyverne",
	Serpentin = "Dragon_Serpentin",
	Hydre = "Dragon_Hydre",
	Amphiptere = "Dragon_Amphiptere",
	Raie = "Dragon_Raie",
}

-- Construit un dragon : body plan selon l'archétype, puis cornes/ailes/queue.
function ModelFactory.dragon(species: { [string]: any }, mutation: string?, depart: boolean?): Model
	local asset = ReplicatedStorage:FindFirstChild("Assets")
	-- modèle propre à l'espèce (phase 7), sinon modèle de la famille
	local especes = asset and asset:FindFirstChild("Dragons")
	local propre = especes and especes:FindFirstChild(species.id)
	-- dragon de départ : variante PROVISOIRE (Config/DragonDepart), seulement si son asset est installé
	local animSet: string? = nil
	local variante: string?, ailesAuSol, yeuxPeints = nil, false, false
	local voulu = DragonDepart.Variante
	-- V324 : le dragon de DÉPART (drapeau `depart`) porte l'apparence exclusive Fulguraile ; les Voltrave obtenus
	-- autrement gardent le modèle du catalogue
	local v324 = DragonDepart.V324
	if depart and v324 and v324.Variante and species.id == v324.Espece then
		local variantes = asset and asset:FindFirstChild("DragonsVariantes")
		local v = variantes and variantes:FindFirstChild(species.id .. "_" .. v324.Variante)
		if v and v:IsA("Model") and v:GetAttribute("VarianteDepart") == v324.Variante then
			propre = v
			animSet = v324.JeuAnimations
			variante, ailesAuSol = v.Name, v324.AilesAuSol == true
		end
	elseif voulu and species.id == DragonDepart.Espece then
		local variantes = asset and asset:FindFirstChild("DragonsVariantes")
		local v = variantes and variantes:FindFirstChild(species.id .. "_" .. voulu)
		if v and v:IsA("Model") and v:GetAttribute("VarianteDepart") == voulu then
			propre = v
			animSet = DragonDepart.JeuAnimations
			variante, yeuxPeints = v.Name, DragonDepart.YeuxPeints == true
		end
	end
	local custom = propre or (asset and asset:FindFirstChild(species.model))
	if custom and custom:IsA("Model") then
		-- modèle Blender texturé (SurfaceAppearance) : les veines lumineuses prennent la couleur de l'élément
		local m = custom:Clone()
		m.Name = species.id
		-- CQ V4 : dragon plus imposant que le joueur (lisibilité sur le perchoir et en vol)
		m:ScaleTo(m:GetScale() * ModelFactory.DragonScale)
		-- jeu d'animations (Shared/Config/Animations)
		m:SetAttribute("AnimSet", animSet or ANIM_PAR_FAMILLE[species.archetype] or custom.Name)
		m:SetAttribute("Famille", species.archetype) -- profil de mouvement (Animations.Profils)
		if variante then
			m:SetAttribute("Variante", variante) -- palette de mutation propre (applyMutation)
			m:SetAttribute("AilesAuSol", if ailesAuSol then true else nil) -- CreatureAnim
			m:SetAttribute("YeuxPeints", if yeuxPeints then true else nil)
		end
		local elem = if propre and species.neonColor
			then Color3.fromHex(species.neonColor)
			else ELEMENT_COLORS[species.element]
		if elem then
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") and d.Name == "Neon" then
					-- CQ V5 : veines atténuées (le Neon pur sous le bloom noyait écailles et visage). Lot 24 (F463) : et de la
					-- vraie couleur de l'espèce ; 43 dragons sur 93 luisaient en jaune citron, en blanc ou d'une autre teinte
					d.Color = Neon.pour(elem, Neon.DOUX)
					d.Transparency = math.max(d.Transparency, 0.2)
				end
			end
		end
		ModelFactory.applyMutation(m, mutation)
		return m
	end
	local model = Instance.new("Model")
	model.Name = species.id
	local base = ELEMENT_COLORS[species.element] or Color3.new(1, 1, 1)
	local dark = base:Lerp(Color3.new(0, 0, 0), 0.35)
	local light = base:Lerp(Color3.new(1, 1, 1), 0.45)
	local arch: string = species.archetype
	local s = species.silhouette
	local body: Part
	if arch == "Serpentin" or arch == "Amphiptere" then
		body = p(model, "Corps", Enum.PartType.Ball, Vector3.new(1.6, 1.6, 1.6), CFrame.new(0, 1, 0), base)
		for i = 1, 6 do
			p(
				model,
				"Segment",
				Enum.PartType.Ball,
				Vector3.one * (1.5 - i * 0.12),
				CFrame.new(math.sin(i) * 0.6, 1 + math.cos(i * 0.8) * 0.4, i * 1.1),
				if i % 2 == 0 then base else dark
			)
		end
	elseif arch == "Raie" then
		body = p(model, "Corps", Enum.PartType.Block, Vector3.new(5, 0.7, 3.5), CFrame.new(0, 1, 0.5), base)
	elseif arch == "Behemoth" then
		body = p(
			model,
			"Corps",
			Enum.PartType.Block,
			Vector3.new(3.2, 2.4, 4.2),
			CFrame.new(0, 1.6, 0.3),
			base,
			Enum.Material.Slate
		)
		for _, x in { -1.2, 1.2 } do
			for _, z in { -1.2, 1.6 } do
				p(
					model,
					"Patte",
					Enum.PartType.Cylinder,
					Vector3.new(1.4, 1, 1),
					CFrame.new(x, 0.4, z) * CFrame.Angles(0, 0, math.pi / 2),
					dark
				)
			end
		end
	elseif arch == "Draconet" then
		body = p(model, "Corps", Enum.PartType.Ball, Vector3.new(2.2, 2, 2.4), CFrame.new(0, 1.2, 0.3), base)
	elseif arch == "Cristallin" then
		body = p(
			model,
			"Corps",
			Enum.PartType.Block,
			Vector3.new(2, 2, 3),
			CFrame.new(0, 1.3, 0.3) * CFrame.Angles(0, 0, math.rad(45)),
			base,
			Enum.Material.Glass
		)
	elseif arch == "Spectral" or arch == "Astral" then
		body = p(
			model,
			"Corps",
			Enum.PartType.Ball,
			Vector3.new(2, 1.8, 3.4),
			CFrame.new(0, 1.3, 0.3),
			base,
			Enum.Material.Neon
		)
		body.Transparency = if arch == "Spectral" then 0.4 else 0.1
	else -- Quadrupede, Wyverne, Hydre, Plume
		body = p(model, "Corps", Enum.PartType.Ball, Vector3.new(2, 1.8, 3.4), CFrame.new(0, 1.3, 0.3), base)
	end
	model.PrimaryPart = body
	-- Ventre clair
	if arch ~= "Raie" and arch ~= "Cristallin" then
		p(model, "Ventre", Enum.PartType.Ball, Vector3.new(1.4, 1.2, 2.2), body.CFrame * CFrame.new(0, -0.4, 0), light)
	end
	-- Têtes (3 pour l'hydre)
	local heads: { number } = if arch == "Hydre" then { -0.9, 0, 0.9 } else { 0 }
	for _, hx in heads do
		local neckLen = if arch == "Wyverne" or arch == "Hydre" then 1.4 else 0.6
		local headCF = CFrame.new(hx, 1.9 + neckLen * 0.5, -1.8 - neckLen * 0.5)
		p(
			model,
			"Cou",
			Enum.PartType.Cylinder,
			Vector3.new(neckLen + 0.6, 0.7, 0.7),
			CFrame.new(hx, 1.7 + neckLen * 0.25, -1.2 - neckLen * 0.3) * CFrame.Angles(0, math.pi / 2, math.rad(40)),
			base
		)
		local head = p(model, "Tete", Enum.PartType.Ball, Vector3.new(1.3, 1.1, 1.5), headCF, base)
		p(
			model,
			"Museau",
			Enum.PartType.Ball,
			Vector3.new(0.9, 0.7, 0.9),
			head.CFrame * CFrame.new(0, -0.15, -0.75),
			light
		)
		for _, ex in { -0.32, 0.32 } do
			p(
				model,
				"Oeil",
				Enum.PartType.Ball,
				Vector3.one * 0.32,
				head.CFrame * CFrame.new(ex, 0.2, -0.55),
				Color3.new(1, 1, 1),
				Enum.Material.Neon
			)
			p(
				model,
				"Pupille",
				Enum.PartType.Ball,
				Vector3.one * 0.16,
				head.CFrame * CFrame.new(ex, 0.2, -0.7),
				Color3.new(0.05, 0.05, 0.1)
			)
		end
		-- Cornes selon la silhouette
		local h = s.horns
		if h == "Courbes" or h == "Droites" or h == "Spirale" or h == "Multiples" then
			local n = if h == "Multiples" then 4 else 2
			for i = 1, n do
				local side = if i % 2 == 0 then 1 else -1
				local back = (i - 1) // 2 * 0.35
				p(
					model,
					"Corne",
					Enum.PartType.Block,
					Vector3.new(0.18, 0.9, 0.18),
					head.CFrame
						* CFrame.new(side * 0.35, 0.75, 0.2 + back)
						* CFrame.Angles(math.rad(if h == "Droites" then -10 else -40), 0, side * math.rad(15)),
					light
				)
			end
		elseif h == "Couronne" then
			for i = 0, 4 do
				p(
					model,
					"Couronne",
					Enum.PartType.Block,
					Vector3.new(0.15, 0.6, 0.15),
					head.CFrame * CFrame.new(math.cos(i) * 0.45, 0.7, math.sin(i) * 0.3),
					Color3.fromRGB(255, 210, 60),
					Enum.Material.Foil
				)
			end
		elseif h == "Bois de cerf" then
			for _, side in { -1, 1 } do
				p(
					model,
					"Bois",
					Enum.PartType.Block,
					Vector3.new(0.15, 1.2, 0.15),
					head.CFrame * CFrame.new(side * 0.4, 0.9, 0.2) * CFrame.Angles(0, 0, side * math.rad(30)),
					Color3.fromRGB(150, 110, 70)
				)
				p(
					model,
					"Bois",
					Enum.PartType.Block,
					Vector3.new(0.12, 0.6, 0.12),
					head.CFrame * CFrame.new(side * 0.7, 1.2, 0.1) * CFrame.Angles(0, 0, side * math.rad(-20)),
					Color3.fromRGB(150, 110, 70)
				)
			end
		elseif h == "Lame frontale" then
			p(
				model,
				"Lame",
				Enum.PartType.Block,
				Vector3.new(0.12, 0.5, 1.2),
				head.CFrame * CFrame.new(0, 0.6, -0.2),
				light,
				Enum.Material.Metal
			)
		end
	end
	-- Ailes
	local span = if arch == "Raie" then 0 elseif arch == "Behemoth" then 2.4 elseif arch == "Draconet" then 2 else 3.6
	if span > 0 and arch ~= "Serpentin" then
		for _, side in { -1, 1 } do
			wing(model, side, span, dark, s.wings)
		end
	end
	-- Pattes (quadrupède/draconet/plume) ou 2 pattes (wyverne)
	if arch == "Quadrupede" or arch == "Draconet" or arch == "Plume" or arch == "Hydre" or arch == "Cristallin" then
		for _, x in { -0.7, 0.7 } do
			for _, z in { -0.8, 1.2 } do
				p(
					model,
					"Patte",
					Enum.PartType.Cylinder,
					Vector3.new(1, 0.55, 0.55),
					CFrame.new(x, 0.45, z) * CFrame.Angles(0, 0, math.pi / 2),
					dark
				)
			end
		end
	elseif arch == "Wyverne" then
		for _, x in { -0.6, 0.6 } do
			p(
				model,
				"Patte",
				Enum.PartType.Cylinder,
				Vector3.new(1.1, 0.6, 0.6),
				CFrame.new(x, 0.45, 0.8) * CFrame.Angles(0, 0, math.pi / 2),
				dark
			)
		end
	end
	-- Queue
	if arch ~= "Serpentin" and arch ~= "Amphiptere" then
		local t = s.tail
		local tail = p(
			model,
			"Queue",
			Enum.PartType.Cylinder,
			Vector3.new(2.4, 0.5, 0.5),
			CFrame.new(0, 1, 2.6) * CFrame.Angles(0, math.pi / 2, math.rad(-15)),
			base
		)
		local tip = tail.CFrame * CFrame.new(1.3, 0, 0)
		if t == "Massue" then
			p(model, "Massue", Enum.PartType.Ball, Vector3.one * 0.9, tip, dark)
		elseif t == "Éventail" or t == "Plumet" then
			p(model, "Eventail", Enum.PartType.Block, Vector3.new(0.9, 0.15, 1.4), tip, light)
		elseif t == "Flamme" then
			p(
				model,
				"Flamme",
				Enum.PartType.Ball,
				Vector3.one * 0.8,
				tip,
				Color3.fromRGB(255, 140, 30),
				Enum.Material.Neon
			)
		elseif t == "Lame" then
			p(model, "Lame", Enum.PartType.Block, Vector3.new(1, 0.1, 0.5), tip, light, Enum.Material.Metal)
		elseif t == "Double" then
			p(
				model,
				"Pointe",
				Enum.PartType.Block,
				Vector3.new(0.7, 0.2, 0.2),
				tip * CFrame.Angles(0, math.rad(25), 0),
				dark
			)
			p(
				model,
				"Pointe",
				Enum.PartType.Block,
				Vector3.new(0.7, 0.2, 0.2),
				tip * CFrame.Angles(0, math.rad(-25), 0),
				dark
			)
		else
			p(model, "Pointe", Enum.PartType.Block, Vector3.new(0.6, 0.35, 0.35), tip, dark)
		end
	end
	-- Écailles : épines dorsales / taches lumineuses
	if s.scales == "Épines dorsales" or s.scales == "Plaques" then
		for i = 0, 3 do
			p(
				model,
				"Epine",
				Enum.PartType.Block,
				Vector3.new(0.15, 0.5, 0.4),
				body.CFrame * CFrame.new(0, body.Size.Y / 2, -0.9 + i * 0.6),
				light
			)
		end
	elseif s.scales == "Taches lumineuses" then
		for i = 0, 2 do
			p(
				model,
				"Tache",
				Enum.PartType.Ball,
				Vector3.one * 0.35,
				body.CFrame * CFrame.new(0.5 - i * 0.5, body.Size.Y / 2 - 0.1, i * 0.4),
				light,
				Enum.Material.Neon
			)
		end
	end
	ModelFactory.applyMutation(model, mutation)
	-- Origine au sol, face -Z
	return model
end

-- Ornements 3D par mutation (Assets.Objets, blender/scripts/objets_phase7.py), accrochés aux os et animés par
-- Controllers/MutationFx. taille : en fraction de la longueur du corps ; orbite : tourne autour du dragon.
type Ornement = {
	mesh: string,
	os: { string },
	taille: number,
	color: Color3?,
	material: Enum.Material?,
	transparency: number?,
	teinte: boolean?, -- arc-en-ciel : une teinte par os
	recul: number?, -- décalage vers l'arrière / le haut, en fraction de la longueur
	orbite: boolean?,
}
local LIGNE = { "Cou1", "Torse", "Bassin", "Queue1", "Queue3" }
local ORNEMENTS: { [string]: { Ornement } } = {
	Or = {
		{ mesh = "Orn_Couronne", os = { "Tete" }, taille = 0.13 },
		{ mesh = "Orn_Lingot", os = LIGNE, taille = 0.1 },
	},
	Diamant = {
		{
			mesh = "Orn_Diamants",
			os = { "Tete", "Cou1", "Torse", "Bassin", "Queue1", "Queue3" },
			taille = 0.12,
			color = Color3.fromRGB(150, 232, 255),
			material = Enum.Material.Glass,
			transparency = 0.15,
		},
	},
	ArcEnCiel = {
		{
			mesh = "Orn_Plume",
			os = { "Tete", "Cou1", "Torse", "Ventre", "Bassin", "Queue1", "Queue2", "Queue3", "Queue4" },
			taille = 0.13,
			teinte = true,
			material = Enum.Material.SmoothPlastic,
		},
	},
	Radioactif = {
		{
			mesh = "Orn_Cloques",
			os = { "Cou1", "Torse", "Bassin", "Queue2" },
			taille = 0.1,
			color = Color3.fromRGB(150, 255, 40),
			material = Enum.Material.Neon,
			transparency = 0.1,
		},
	},
	Galactique = {
		{ mesh = "Orn_Planete", os = { "Torse" }, taille = 0.13, orbite = true },
		{
			mesh = "Orn_Etoile",
			os = { "Torse", "Torse", "Torse" },
			taille = 0.07,
			orbite = true,
			color = Color3.fromRGB(200, 235, 255),
			material = Enum.Material.Neon,
		},
	},
	Spectral = {
		{
			mesh = "Orn_Flamme",
			os = { "Tete", "Cou1", "Torse", "Bassin", "Queue2", "Queue4" },
			taille = 0.12,
			color = Color3.fromRGB(70, 160, 235),
			material = Enum.Material.Neon,
			transparency = 0.5,
		},
		{ mesh = "Orn_Chaine", os = { "Queue4" }, taille = 0.1 },
	},
	Astral = {
		{ mesh = "Orn_Halo", os = { "Tete" }, taille = 0.13, recul = 0.07 },
		{
			mesh = "Orn_Etoile",
			os = { "Torse", "Torse" },
			taille = 0.08,
			orbite = true,
			color = Color3.fromRGB(255, 226, 140),
			material = Enum.Material.Neon,
		},
	},
}
-- couleur des veines lumineuses du dragon muté (sinon elles garderaient la couleur de l'espèce)
local NEON_MUTATION: { [string]: Color3 } = {
	Or = Color3.fromRGB(255, 186, 48),
	Diamant = Color3.fromRGB(120, 220, 255),
	ArcEnCiel = Color3.fromRGB(255, 120, 220),
	Radioactif = Color3.fromRGB(150, 255, 40),
	Galactique = Color3.fromRGB(190, 70, 255),
	Spectral = Color3.fromRGB(120, 190, 255),
	Astral = Color3.fromRGB(120, 165, 255),
}
-- os équivalents des familles sans pattes
local OS_SERPENT: { [string]: string } = {
	Cou1 = "Corps9",
	Torse = "Corps7",
	Ventre = "Corps5",
	Bassin = "Corps3",
	Queue1 = "Corps2",
	Queue2 = "Corps1",
}

local function ornements(model: Model, mutation: string)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local objets = assets and assets:FindFirstChild("Objets")
	local corps = model:FindFirstChild("Corps") :: BasePart?
	local liste = ORNEMENTS[mutation]
	if not objets or not corps or not liste then
		return
	end
	local bones: { [string]: Bone } = {}
	for _, d in model:GetDescendants() do
		if d:IsA("Bone") then
			bones[d.Name] = d
		end
	end
	local accroches = Accroches[model.Name] or {}
	local long = math.max(corps.Size.X, corps.Size.Y, corps.Size.Z)
	local rot = model:GetPivot().Rotation
	local f = Instance.new("Folder")
	f.Name = "Ornements"
	for _, o in liste do
		local source = objets:FindFirstChild(o.mesh) :: BasePart?
		if not source then
			continue
		end
		for i, voulu in o.os do
			local nom = if bones[voulu] then voulu else OS_SERPENT[voulu]
			local bone = nom and bones[nom]
			if not bone then
				continue
			end
			local a = accroches[nom] or { 0, 0.06, 0 }
			local part = source:Clone()
			local k = o.taille * long * (if voulu == "Queue3" or voulu == "Queue4" then 0.7 else 1)
			part.Size = (source:GetAttribute("Taille") :: Vector3) * k
			local recul = (o.recul or 0) * long
			local ancre = bone.WorldPosition
				+ rot * (Vector3.new(a[1], a[2], a[3]) * long + Vector3.new(0, recul, recul))
			part.CFrame = CFrame.new(ancre) * rot * CFrame.new((source:GetAttribute("Centre") :: Vector3) * k)
			if o.color then
				part.Color = if o.material == Enum.Material.Neon then Neon.pour(o.color, Neon.DOUX) else o.color
			elseif o.teinte then
				part.Color = Color3.fromHSV((i - 1) / #o.os, 0.75, 1)
			end
			if o.material then
				part.Material = o.material
			end
			part.Transparency = o.transparency or 0
			part:SetAttribute("Os", nom)
			part:SetAttribute("Orbite", if o.orbite then i + (if o.mesh == "Orn_Planete" then 3 else 0) else nil)
			part:SetAttribute("Teinte", if o.teinte then (i - 1) / #o.os else nil)
			part.Parent = f
		end
	end
	-- audit (F58) : yeux peints sur une texture que la mutation remplace : recréés, lumineux, à la place des paupières
	local yeux: { string } = if model:GetAttribute("YeuxPeints") then { "L", "R" } else {}
	for _, cote in yeux do
		local paupiere, tete = bones["Paupiere." .. cote], bones.Tete
		if paupiere and tete then
			local oeil = Instance.new("Part")
			oeil.Name = "OeilMutation"
			oeil.Shape = Enum.PartType.Ball
			oeil.Size = Vector3.one * 0.027 * long
			oeil.CFrame = CFrame.new(paupiere.WorldPosition) * rot
			oeil.Color = Neon.pour(NEON_MUTATION[mutation]:Lerp(Color3.new(1, 1, 1), 0.3), Neon.DOUX)
			oeil.Material = Enum.Material.Neon
			oeil.Anchored, oeil.CanCollide, oeil.CanQuery, oeil.CanTouch = true, false, false, false
			oeil.CastShadow = false
			oeil:SetAttribute("Os", "Tete")
			oeil.Parent = f
		end
	end
	f.Parent = model
end

-- Audit (F58) : couleur du corps des dragons SCULPTÉS sous chaque mutation. Leur dépliage de texture est unique : la
-- palette commune y dessinait un damier. Leur propre palette (Assets.Mutations.<mutation>.<variante>) garde le relief et
-- la rugosité d'origine, sans couleur : celle-ci vient d'ici. Les standards gardent leur palette peinte.
local TEINTE_VARIANTE: { [string]: Color3 } = {
	Or = Color3.fromRGB(255, 190, 45),
	Diamant = Color3.fromRGB(150, 232, 255),
	ArcEnCiel = Color3.fromRGB(255, 110, 200),
	Radioactif = Color3.fromRGB(110, 225, 50),
	Galactique = Color3.fromRGB(70, 45, 160),
	Spectral = Color3.fromRGB(170, 210, 255),
	Astral = Color3.fromRGB(255, 240, 205),
}

-- Phase 7 (CQ) : chaque mutation a SA palette complète (corps, ventre, plaques, cornes, membranes, yeux distincts), sa
-- matière (métal, verre, lueur) et ses ornements 3D. Modèles sans texture : ancienne teinte simple.
function ModelFactory.applyMutation(model: Model, mutation: string?)
	local look = mutation and MUTATION_LOOK[mutation]
	if not look or not mutation then
		return
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local toutes = assets and assets:FindFirstChild("Mutations")
	local palettes = toutes and toutes:FindFirstChild(mutation)
	local variante = model:GetAttribute("Variante") :: string?
	local palette = palettes
		and (
			if variante
				then palettes:FindFirstChild(variante) -- jamais la palette commune : le dépliage est différent
				else palettes:FindFirstChild(model.Name) or palettes:FindFirstChild("Palette")
		)
	for _, d in model:GetDescendants() do
		if not d:IsA("BasePart") or d.Name == "Oeil" or d.Name == "Pupille" or d.Name == "RootPart" then
			continue
		end
		local sa = d:FindFirstChildOfClass("SurfaceAppearance")
		if d.Name == "Neon" then
			d.Color = Neon.pour(NEON_MUTATION[mutation], Neon.DOUX)
		elseif sa and palette then
			sa:Destroy()
			palette:Clone().Parent = d
			if variante then
				d.Color = TEINTE_VARIANTE[mutation] or d.Color
			end
			if mutation == "Spectral" then
				d.Transparency = 0.35
			end
		else
			if sa then
				sa:Destroy()
			end
			d.Reflectance = look.reflectance or d.Reflectance
			if look.color then
				d.Color = if sa then look.color else d.Color:Lerp(look.color, 0.75)
			end
			d.Material = look.material or d.Material
			d.Transparency = math.max(d.Transparency, look.transparency or 0)
		end
	end
	model:SetAttribute("Mutation", mutation)
	if model.PrimaryPart then
		local light = Instance.new("PointLight")
		light.Name = "MutationLight"
		light.Range = 8
		light.Brightness = 0.6 -- CQ V5 : 1,2 éclaboussait le modèle
		light.Color = NEON_MUTATION[mutation]
		light.Parent = model.PrimaryPart
		ModelFactory.mutationParticles(model, mutation)
		ornements(model, mutation)
	end
	-- animations d'effet (arc-en-ciel, pulsation, orbites) : client, Controllers/MutationFx
	CollectionService:AddTag(model, "MutationFx")
end

-- Phase 7 : particules propres à chaque mutation (identité visuelle en production, exploration, éclosion).
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local MUTATION_PARTICLES: { [string]: { [string]: any } } = {
	Or = { tex = SPARK, colors = { Color3.fromRGB(255, 215, 80), Color3.fromRGB(255, 170, 30) }, rate = 5, size = 0.35 },
	Diamant = {
		tex = SPARK,
		colors = { Color3.fromRGB(220, 255, 255), Color3.fromRGB(110, 220, 255) },
		rate = 7,
		size = 0.3,
	},
	ArcEnCiel = {
		tex = SPARK,
		colors = {
			Color3.fromRGB(255, 80, 80),
			Color3.fromRGB(255, 220, 60),
			Color3.fromRGB(80, 255, 120),
			Color3.fromRGB(80, 160, 255),
			Color3.fromRGB(200, 90, 255),
		},
		rate = 9,
		size = 0.4,
	},
	Radioactif = {
		tex = SMOKE,
		colors = { Color3.fromRGB(150, 255, 80), Color3.fromRGB(60, 200, 40) },
		rate = 6,
		size = 0.5,
		rise = 3,
	},
	Galactique = {
		tex = SPARK,
		colors = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 110, 255), Color3.fromRGB(80, 60, 200) },
		rate = 14,
		size = 0.22,
	},
	Spectral = {
		tex = SMOKE,
		colors = { Color3.fromRGB(220, 235, 255), Color3.fromRGB(160, 190, 255) },
		rate = 5,
		size = 1.1,
		rise = 1.5,
		transparency = 0.6,
	},
	Astral = {
		tex = SPARK,
		colors = { Color3.fromRGB(255, 250, 225), Color3.fromRGB(255, 215, 130) },
		rate = 10,
		size = 0.35,
	},
}

function ModelFactory.mutationParticles(model: Model, mutation: string)
	local cfg = MUTATION_PARTICLES[mutation]
	local root = model.PrimaryPart
	if not cfg or not root then
		return
	end
	local att = Instance.new("Attachment")
	att.Name = "MutationFx"
	att.Parent = root
	local pe = Instance.new("ParticleEmitter")
	pe.Name = "MutationParticles"
	pe.Texture = cfg.tex
	local keys = {}
	for i, c in cfg.colors do
		table.insert(keys, ColorSequenceKeypoint.new((i - 1) / math.max(1, #cfg.colors - 1), c))
	end
	pe.Color = ColorSequence.new(keys)
	pe.Rate = cfg.rate
	pe.Lifetime = NumberRange.new(1, 1.8)
	pe.Speed = NumberRange.new(cfg.rise or 0.5)
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, cfg.size),
		NumberSequenceKeypoint.new(1, 0),
	})
	pe.Transparency = NumberSequence.new(cfg.transparency or 0.1, 1)
	pe.LightEmission = 0.8
	pe.Shape = Enum.ParticleEmitterShape.Box
	pe.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	pe.Parent = att
	-- la boîte d'émission couvre le corps : l'attache porte la taille via un Part invisible n'est pas nécessaire,
	-- on agrandit l'émission par la vitesse/étalement et on place l'attache au centre du modèle
	att.WorldPosition = model:GetBoundingBox().Position
	pe.EmissionDirection = Enum.NormalId.Top
end

local LIZARD_COLORS = {
	Color3.fromRGB(110, 200, 90),
	Color3.fromRGB(240, 160, 60),
	Color3.fromRGB(90, 170, 240),
	Color3.fromRGB(220, 90, 160),
	Color3.fromRGB(250, 220, 80),
}

-- Chaque espèce a son modèle (Assets.Lezards) ; les animations viennent de la morphologie v4 la plus proche.
-- Sert aussi de repli si le modèle d'espèce n'est pas installé.
local LIZARD_FALLBACK: { [string]: string } = {
	Anolis = "Lizard_Gecko",
	Scinque = "Lizard_Gecko",
	Salamandre = "Lizard_Gecko",
	Iguane = "Lizard_Varan",
	Heloderme = "Lizard_Varan",
	Uromastyx = "Lizard_Gecko",
	Cameleon = "Lizard_Basilic",
	Moloch = "Lizard_Collerette",
}
ModelFactory.LizardFallback = LIZARD_FALLBACK

ModelFactory.LizardScale = 1.5
local LIZARD_TINTS = {
	Color3.fromRGB(255, 255, 255),
	Color3.fromRGB(120, 230, 160),
	Color3.fromRGB(255, 170, 90),
	Color3.fromRGB(120, 180, 255),
	Color3.fromRGB(240, 130, 200),
	Color3.fromRGB(255, 230, 110),
	Color3.fromRGB(170, 130, 255),
}
local function hashName(s: string): number
	local h = 0
	for i = 1, #s do
		h = (h * 31 + string.byte(s, i)) % 100003
	end
	return h
end

function ModelFactory.lizard(species: { [string]: any }, rarityColor: Color3): Model
	local asset = ReplicatedStorage:FindFirstChild("Assets")
	local especes = asset and asset:FindFirstChild("Lezards")
	local propre = especes and especes:FindFirstChild(species.id)
	if propre and propre:IsA("Model") then
		local m = propre:Clone()
		m:SetAttribute("AnimSet", LIZARD_FALLBACK[species.archetype] or species.model)
		m:ScaleTo(m:GetScale() * ModelFactory.LizardScale)
		local neon = m:FindFirstChild("Neon")
		if neon and neon:IsA("BasePart") then
			-- Lot 24 (F463) : le cristal du gecko et l'auréole du séraphin étaient des taches blanches sans forme
			neon.Color = Neon.pour(Color3.fromHex(species.neonColor), Neon.DOUX)
		end
		return m
	end
	local custom = asset and asset:FindFirstChild(species.model)
	if not custom and asset then
		local arch = string.match(species.model, "^Lizard_(.+)$")
		local alt = arch and LIZARD_FALLBACK[arch]
		custom = alt and asset:FindFirstChild(alt)
	end
	if custom and custom:IsA("Model") then
		local m = custom:Clone()
		m.Name = species.id
		m:SetAttribute("AnimSet", custom.Name) -- jeu d'animations (Shared/Config/Animations)
		-- CQ V4 : lézards plus grands (espèce lisible à distance de jeu) ; l'origine reste au sol
		m:ScaleTo(m:GetScale() * ModelFactory.LizardScale)
		-- différence visuelle entre espèces d'une même morphologie : teinte propre à l'espèce sur la texture
		local tint = LIZARD_TINTS[(hashName(species.id) % #LIZARD_TINTS) + 1]
		for _, d in m:GetDescendants() do
			if d:IsA("SurfaceAppearance") then
				d.Color = Color3.new(1, 1, 1):Lerp(tint, 0.4)
			end
		end
		return m
	end
	local model = Instance.new("Model")
	model.Name = species.id
	local idx = (#species.name % #LIZARD_COLORS) + 1
	local c = LIZARD_COLORS[idx]
	local body = p(model, "Corps", Enum.PartType.Ball, Vector3.new(1.1, 0.7, 2.2), CFrame.new(0, 0.6, 0), c)
	model.PrimaryPart = body
	local head = p(model, "Tete", Enum.PartType.Ball, Vector3.new(0.9, 0.7, 1), CFrame.new(0, 0.75, -1.3), c)
	for _, ex in { -0.28, 0.28 } do
		p(
			model,
			"Oeil",
			Enum.PartType.Ball,
			Vector3.one * 0.32,
			head.CFrame * CFrame.new(ex, 0.25, -0.2),
			Color3.new(1, 1, 1),
			Enum.Material.Neon
		)
		p(
			model,
			"Pupille",
			Enum.PartType.Ball,
			Vector3.one * 0.15,
			head.CFrame * CFrame.new(ex, 0.25, -0.35),
			Color3.new(0, 0, 0)
		)
	end
	p(
		model,
		"Queue",
		Enum.PartType.Cylinder,
		Vector3.new(1.8, 0.3, 0.3),
		CFrame.new(0, 0.5, 1.8) * CFrame.Angles(0, math.pi / 2, 0),
		c
	)
	for _, x in { -0.55, 0.55 } do
		for _, z in { -0.6, 0.6 } do
			p(
				model,
				"Patte",
				Enum.PartType.Ball,
				Vector3.new(0.35, 0.35, 0.5),
				CFrame.new(x, 0.2, z),
				c:Lerp(Color3.new(0, 0, 0), 0.3)
			)
		end
	end
	local arch = species.archetype
	if arch == "Collerette" then
		p(
			model,
			"Collerette",
			Enum.PartType.Cylinder,
			Vector3.new(0.1, 1.6, 1.6),
			head.CFrame * CFrame.new(0, 0, 0.45) * CFrame.Angles(0, math.pi / 2, 0),
			rarityColor
		)
	elseif arch == "Moloch" or arch == "Basilic" then
		for i = 0, 3 do
			p(
				model,
				"Epine",
				Enum.PartType.Block,
				Vector3.new(0.12, 0.4, 0.2),
				CFrame.new(0, 1, -0.6 + i * 0.4),
				rarityColor
			)
		end
	elseif arch == "Cameleon" then
		p(
			model,
			"Crete",
			Enum.PartType.Block,
			Vector3.new(0.1, 0.5, 0.6),
			head.CFrame * CFrame.new(0, 0.45, 0.1),
			rarityColor
		)
	end
	-- Petit sac de transport (repère de rareté)
	p(
		model,
		"Sacoche",
		Enum.PartType.Block,
		Vector3.new(0.9, 0.4, 0.7),
		CFrame.new(0, 1.05, 0.2),
		rarityColor,
		Enum.Material.Fabric
	)
	return model
end

return ModelFactory
