--!strict
-- Colisée des Blasons (finalisation) : construit dans la réserve prévue (Layout.ColiseeCenter / ColiseeReserve),
-- au nord du mur du village. Primitives du projet (Build), d'après PREPARATION/ARENE (README §4, ARENE_V2 §1) :
-- mur Ø 136 à arcades et frise de bronze, 4 tours à toits d'écailles, 7 rangs de gradins, piste de sable Ø 72 aux
-- cercles de runes Ø 56 (cyan) et Ø 24 (or), plots Aube (est) et Crépuscule (ouest), porte d'Honneur en gueule de dragon
-- au sud, loge des Champions au nord, braseros. Dans le village, sur le parvis (z < 80) : pupitre « Entrer dans
-- l'arène » (ProximityPrompt, ouvre le menu Arène) et 2 stèles du classement. Aucun biome, base ni décor existant touché.
-- PROVISOIRE : géométrie de prototype (≈ 450 pièces), à remplacer par des modèles modulaires après validation.

local Shared = game.ReplicatedStorage.Shared
local Build = require(Shared.Util.Build)
local Layout = require(Shared.Config.Layout)
local Arene = require(Shared.Config.Arene)
local Sculptures = require(script.Parent.Sculptures) -- V315 : têtes de dragon modelées dans Blender
local Catalog = require(Shared.Catalog)
local ModelFactory = require(Shared.Util.ModelFactory)

local Colisee = {}

export type Refs = {
	modele: Model,
	centre: Vector3,
	plotA: CFrame, -- dragon du côté A (Aube, est), tourné vers le centre
	plotB: CFrame,
	posteA: CFrame, -- où se tient le joueur A pendant le duel
	posteB: CFrame,
	runes: { BasePart },
	steles: { Frame },
}
Colisee.Refs = nil :: Refs?

local hex = Color3.fromHex
local PIERRE = hex("c9a36a")
local PIERRE_SOMBRE = hex("9c7a4c")
local SABLE = hex("e6cf98")
local BRONZE = hex("b07a35")
local ROUGE = hex("b3242c")
local OR = hex("ffc42e")
local CYAN = hex("4fe6ff")
local NUIT = hex("23305e")

local function dir(theta: number): Vector3
	return Vector3.new(math.cos(theta), 0, math.sin(theta))
end

-- angle proche d'une ouverture (sud, est, ouest, nord pour la loge) ?
local SUD, EST, OUEST, NORD = -math.pi / 2, 0, math.pi, math.pi / 2
local function ecart(a: number, b: number): number
	local d = (a - b) % (2 * math.pi)
	return math.min(d, 2 * math.pi - d)
end

-- disque horizontal (cylindre couché) dont le dessus est à y
local function disque(
	parent: Instance,
	nom: string,
	c: Vector3,
	diametre: number,
	epaisseur: number,
	y: number,
	couleur: Color3,
	mat: Enum.Material,
	props: Build.Props?
): Part
	return Build.shape(
		parent,
		nom,
		Enum.PartType.Cylinder,
		Vector3.new(epaisseur, diametre, diametre),
		CFrame.new(c.X, y - epaisseur / 2, c.Z) * CFrame.Angles(0, 0, math.pi / 2),
		couleur,
		mat,
		props
	)
end

-- colonne verticale (cylindre debout) dont la base est à y0
local function colonne(
	parent: Instance,
	nom: string,
	at: Vector3,
	diametre: number,
	h: number,
	couleur: Color3,
	mat: Enum.Material
): Part
	return Build.shape(
		parent,
		nom,
		Enum.PartType.Cylinder,
		Vector3.new(h, diametre, diametre),
		CFrame.new(at.X, at.Y + h / 2, at.Z) * CFrame.Angles(0, 0, math.pi / 2),
		couleur,
		mat
	)
end

local function brasero(parent: Instance, at: Vector3, haut: number)
	colonne(parent, "BraseroPied", at, 1.2, haut, PIERRE_SOMBRE, Enum.Material.Slate)
	local coupe = colonne(parent, "BraseroCoupe", at + Vector3.new(0, haut, 0), 3.4, 1.2, BRONZE, Enum.Material.Metal)
	-- audit : le feu sortait d'un cube au néon ; lit de braises au ras de la coupe, flamme au-dessus
	disque(parent, "BraseroBraises", at, 2.8, 0.3, at.Y + haut + 1.35, hex("ff7a1a"), Enum.Material.Neon, {
		CanCollide = false,
		CanQuery = false,
		CastShadow = false,
	})
	local feu = Build.part(
		parent,
		"BraseroFeu",
		Vector3.new(1.4, 0.2, 1.4),
		CFrame.new(at + Vector3.new(0, haut + 1.4, 0)),
		hex("ff8a1f"),
		Enum.Material.Neon,
		{ CanCollide = false, CanQuery = false, CastShadow = false, Transparency = 1 }
	)
	local f = Instance.new("Fire")
	f.Size = 4
	f.Heat = 6
	f.Parent = feu
	Build.light(coupe, hex("ffae4a"), 18, 1.2)
end

local function banniere(parent: Instance, cf: CFrame, couleur: Color3, h: number)
	Build.part(parent, "Banniere", Vector3.new(4, h, 0.3), cf, couleur, Enum.Material.Fabric, { CanCollide = false })
	Build.part(
		parent,
		"BanniereLisere",
		Vector3.new(4.4, 0.5, 0.4),
		cf * CFrame.new(0, h / 2, 0),
		OR,
		Enum.Material.Foil,
		{ CanCollide = false }
	)
	Build.part(
		parent,
		"BanniereEmbleme",
		Vector3.new(1.6, 1.6, 0.4),
		cf * CFrame.new(0, h * 0.15, -0.05) * CFrame.Angles(0, 0, math.pi / 4),
		OR,
		Enum.Material.Foil,
		{ CanCollide = false }
	)
end

local function piste(m: Model, c: Vector3): { BasePart }
	local cfg = Arene.Colisee
	disque(m, "Sol", c, 2 * (cfg.RayonMur + 6), 2, 0.1, PIERRE_SOMBRE, Enum.Material.Cobblestone)
	disque(m, "Piste", c, 2 * cfg.RayonPiste, 1, 0.6, SABLE, Enum.Material.Sand)
	local runes: { BasePart } = {}
	local props = { CanCollide = false, CanQuery = false, CanTouch = false }
	table.insert(runes, disque(m, "RuneExterieure", c, 56, 0.1, 0.66, CYAN, Enum.Material.Neon, props))
	disque(m, "PisteInterieure", c, 54, 0.1, 0.72, SABLE, Enum.Material.Sand, props)
	table.insert(runes, disque(m, "RuneInterieure", c, 24, 0.1, 0.78, OR, Enum.Material.Neon, props))
	disque(m, "PisteCoeur", c, 22, 0.1, 0.84, SABLE, Enum.Material.Sand, props)
	local blason = disque(m, "Blason", c, 7, 0.1, 0.9, OR, Enum.Material.Foil, props)
	Build.part(
		m,
		"BlasonLosange",
		Vector3.new(4, 0.12, 4),
		CFrame.new(c.X, 0.92, c.Z) * CFrame.Angles(0, math.pi / 4, 0),
		ROUGE,
		Enum.Material.SmoothPlastic,
		props
	)
	local _ = blason
	-- 36 glyphes autour du cercle extérieur
	for i = 0, 35 do
		local a = i * math.pi * 2 / 36
		Build.part(
			m,
			"Glyphe",
			Vector3.new(0.6, 0.12, 1.6),
			CFrame.new(c + dir(a) * 26.2 + Vector3.new(0, 0.76, 0)) * CFrame.Angles(0, -a, 0),
			CYAN,
			Enum.Material.Neon,
			props
		)
	end
	-- plots Aube (soleil d'or, est) et Crépuscule (lune bleue, ouest)
	for _, x in { { "PlotAube", 1, OR }, { "PlotCrepuscule", -1, hex("7fa8ff") } } :: { { any } } do
		local p = c + Vector3.new(x[2] * cfg.Plot, 0, 0)
		disque(m, x[1], p, 9, 0.6, 1.3, PIERRE, Enum.Material.Slate)
		disque(m, x[1] .. "Rune", p, 7, 0.1, 1.38, x[3], Enum.Material.Neon, props)
	end
	return runes
end

local function gradins(m: Model, c: Vector3)
	local f = Build.make("Folder", { Name = "Gradins", Parent = m })
	local n = 24
	for rang = 1, 7 do
		local r = 38 + rang * 4 - 2
		local h = 2.4 * rang
		local l = 2 * math.pi * r / n * 1.04
		for i = 0, n - 1 do
			local a = (i + 0.5) * 2 * math.pi / n
			if ecart(a, SUD) > 0.3 and ecart(a, EST) > 0.25 and ecart(a, OUEST) > 0.25 and ecart(a, NORD) > 0.3 then
				local p = c + dir(a) * r
				Build.part(
					f,
					"Rang" .. rang,
					Vector3.new(l, h, 4),
					CFrame.lookAt(Vector3.new(p.X, h / 2, p.Z), Vector3.new(c.X, h / 2, c.Z)),
					if rang % 2 == 0 then PIERRE else PIERRE_SOMBRE,
					Enum.Material.Sandstone
				)
			end
		end
	end
end

local function mur(m: Model, c: Vector3)
	local cfg = Arene.Colisee
	local f = Build.make("Folder", { Name = "Mur", Parent = m })
	local n, r, h = 36, cfg.RayonMur, cfg.HauteurMur
	local l = 2 * math.pi * r / n * 1.05
	for i = 0, n - 1 do
		local a = (i + 0.5) * 2 * math.pi / n
		local porte = ecart(a, SUD) < 0.15 or ecart(a, EST) < 0.1 or ecart(a, OUEST) < 0.1
		local p = c + dir(a) * r
		local regard = function(y: number): CFrame
			return CFrame.lookAt(Vector3.new(p.X, y, p.Z), Vector3.new(c.X, y, c.Z))
		end
		if porte then
			-- linteau au-dessus du passage (16 de haut)
			Build.part(
				f,
				"Linteau",
				Vector3.new(l, h - 16, 4),
				regard(16 + (h - 16) / 2),
				PIERRE,
				Enum.Material.Sandstone
			)
		else
			Build.part(f, "Travee", Vector3.new(l, h, 4), regard(h / 2), PIERRE, Enum.Material.Sandstone)
			-- arcade (creux sombre, face extérieure)
			Build.part(
				f,
				"Arcade",
				Vector3.new(l * 0.5, 10, 0.4),
				regard(9) * CFrame.new(0, 0, 2.1),
				hex("3a2a1a"),
				Enum.Material.Slate,
				{ CanCollide = false }
			)
			if i % 2 == 0 then
				Build.part(f, "Merlon", Vector3.new(l * 0.45, 3, 4), regard(h + 1.5), PIERRE, Enum.Material.Sandstone)
			end
		end
		Build.part(
			f,
			"Frise",
			Vector3.new(l, 1.6, 4.6),
			regard(h - 4),
			BRONZE,
			Enum.Material.DiamondPlate,
			{ CanCollide = false }
		)
		if i % 9 == 4 then
			banniere(f, regard(h - 12) * CFrame.new(0, 0, -2.4), if i % 2 == 0 then ROUGE else NUIT, 12)
		end
	end
	-- herses en mâchoires des portes Aube (est) et Crépuscule (ouest)
	for _, a in { EST, OUEST } do
		local p = c + dir(a) * r
		for k = -3, 3 do
			Build.part(
				f,
				"Herse",
				Vector3.new(0.5, 16.2, 0.5),
				CFrame.lookAt(Vector3.new(p.X, 8, p.Z), Vector3.new(c.X, 8, c.Z)) * CFrame.new(k * 2, 0, 0),
				hex("2b2b33"),
				Enum.Material.Metal,
				{ CanCollide = false }
			)
		end
	end
	-- 4 tours aux diagonales
	for i = 0, 3 do
		local a = math.pi / 4 + i * math.pi / 2
		local p = c + dir(a) * (r - 2)
		colonne(f, "Tour", p, 19, 44, PIERRE_SOMBRE, Enum.Material.Sandstone)
		colonne(f, "ToitTour", p + Vector3.new(0, 44, 0), 22, 4, ROUGE, Enum.Material.Slate)
		colonne(f, "ToitTour", p + Vector3.new(0, 48, 0), 15, 5, ROUGE, Enum.Material.Slate)
		colonne(f, "ToitTour", p + Vector3.new(0, 53, 0), 8, 6, ROUGE, Enum.Material.Slate)
		colonne(f, "Fleche", p + Vector3.new(0, 59, 0), 1.2, 8, OR, Enum.Material.Foil)
		banniere(
			f,
			CFrame.lookAt(Vector3.new(p.X, 30, p.Z), Vector3.new(c.X, 30, c.Z))
				* CFrame.new(0, 0, 9.8)
				* CFrame.Angles(0, math.pi, 0),
			ROUGE,
			14
		)
	end
end

-- porte d'Honneur (sud, côté village). Audit avant lancement (F43) : l'ancienne tête en blocs (crâne, museau, cornes, yeux
-- au néon) dépassait encore derrière le portail sculpté du village et ses yeux orange se voyaient à travers l'arche.
-- Il reste une porte de pierre sobre : piliers, linteau, frises, blason et crocs.
local function porteHonneur(m: Model, c: Vector3)
	local f = Build.make("Folder", { Name = "PorteHonneur", Parent = m })
	local p = c + dir(SUD) * (Arene.Colisee.RayonMur + 3)
	-- tournée vers le village (l'avant de la tête, -Z local, regarde vers l'extérieur)
	local base = CFrame.lookAt(Vector3.new(p.X, 0, p.Z), Vector3.new(p.X, 0, p.Z) + (p - c) * Vector3.new(1, 0, 1))
	for _, s in { -1, 1 } do
		Build.part(
			f,
			"Machoire",
			Vector3.new(4, 16, 8),
			base * CFrame.new(s * 12, 8, 0),
			PIERRE_SOMBRE,
			Enum.Material.Slate
		)
		Build.part(
			f,
			"PorteChapiteau",
			Vector3.new(5.4, 1.4, 9.2),
			base * CFrame.new(s * 12, 16.7, 0),
			hex("e8dcc0"),
			Enum.Material.Marble
		)
	end
	Build.part(
		f,
		"PorteLinteau",
		Vector3.new(30, 5, 8.4),
		base * CFrame.new(0, 19.9, 0),
		PIERRE,
		Enum.Material.Sandstone
	)
	for _, y in { 17.7, 22.6 } do
		Build.part(
			f,
			"PorteFrise",
			Vector3.new(30.6, 0.7, 9),
			base * CFrame.new(0, y, 0),
			if y > 20 then OR else BRONZE,
			if y > 20 then Enum.Material.Foil else Enum.Material.Metal,
			{ CanCollide = false }
		)
	end
	for _, e in { { 3.4, 0.5, OR }, { 2.1, 0.8, ROUGE } } :: { { any } } do -- blason
		Build.part(
			f,
			"PorteBlason",
			Vector3.new(e[1], e[1], e[2]),
			base * CFrame.new(0, 20.1, -4.3) * CFrame.Angles(0, 0, math.pi / 4),
			e[3],
			Enum.Material.Foil,
			{ CanCollide = false }
		)
	end
	for k = -4, 4 do
		Build.wedge(
			f,
			"Croc",
			Vector3.new(1.2, 2.6, 1.2),
			base * CFrame.new(k * 2.2, 16.1, -3) * CFrame.Angles(math.pi, 0, 0),
			hex("f1e6c8"),
			Enum.Material.Marble
		)
	end
	-- V312 (2026-12-19) : plus d'étiquette flottante « COLISÉE DES BLASONS » (vue en jeu au-dessus de la nouvelle
	-- entrée) : le nom est gravé sur le portail du village (entreeMonumentale).
end

local function loge(m: Model, c: Vector3)
	local f = Build.make("Folder", { Name = "LogeChampions", Parent = m })
	local p = c + dir(NORD) * 54
	local base = CFrame.lookAt(Vector3.new(p.X, 0, p.Z), Vector3.new(c.X, 0, c.Z))
	Build.part(f, "Estrade", Vector3.new(30, 14, 16), base * CFrame.new(0, 7, 0), PIERRE, Enum.Material.Sandstone)
	Build.part(f, "Tapis", Vector3.new(26, 0.2, 12), base * CFrame.new(0, 14.1, 0), ROUGE, Enum.Material.Fabric)
	for _, x in { -13, 13 } do
		for _, z in { -6, 6 } do
			colonne(f, "Pilier", (base * CFrame.new(x, 14, z)).Position, 1.6, 15, hex("f1e6c8"), Enum.Material.Marble)
		end
	end
	Build.part(f, "Dais", Vector3.new(32, 2, 18), base * CFrame.new(0, 30, 0), ROUGE, Enum.Material.Fabric)
	Build.part(f, "Trone", Vector3.new(4, 7, 3), base * CFrame.new(0, 17.5, 4), OR, Enum.Material.Foil)
	brasero(f, (base * CFrame.new(-11, 14, -6)).Position, 3)
	brasero(f, (base * CFrame.new(11, 14, -6)).Position, 3)
end

-- parvis dans le village : pupitre et stèles du classement d'arène
-- V312 (2026-12-19, test joueur) : ENTRÉE MONUMENTALE de l'arène, dans le village, adossée au mur nord : portail à
-- deux tours, tête de dragon sculptée au-dessus de l'arche (yeux de braise), nom gravé « Colisée des Blasons »,
-- grandes bannières, deux statues de dragons assis, et avenue lumineuse depuis la place (braseros + runes au sol).
-- Aucun texte flottant. Le pupitre « Entrer dans l'arène » reste au même endroit (Arene.Colisee.ParvisZ).
local function teteSculptee(parent: Instance, cf: CFrame, s: number)
	local function p(nom: string, t: Vector3, c: CFrame, couleur: Color3, mat: Enum.Material)
		Build.part(
			parent,
			nom,
			t * s,
			cf * CFrame.new(c.Position * s) * c.Rotation,
			couleur,
			mat,
			{ CanCollide = false }
		)
	end
	p("TeteCrane", Vector3.new(6, 4.6, 6.4), CFrame.new(), PIERRE_SOMBRE, Enum.Material.Slate)
	p("TeteMuseau", Vector3.new(4.2, 2.8, 5), CFrame.new(0, -0.6, -5), PIERRE_SOMBRE, Enum.Material.Slate)
	p(
		"TeteMachoire",
		Vector3.new(3.8, 1.1, 5),
		CFrame.new(0, -2.5, -4.4) * CFrame.Angles(math.rad(16), 0, 0),
		PIERRE,
		Enum.Material.Slate
	)
	for _, sx in { -1, 1 } do
		p("TeteOeil", Vector3.new(1, 0.8, 0.3), CFrame.new(sx * 1.8, 1, -3.3), hex("ff5a1f"), Enum.Material.Neon)
		p(
			"TeteCorne",
			Vector3.new(1.1, 1.1, 6),
			CFrame.new(sx * 2.3, 2.6, 3) * CFrame.Angles(math.rad(30), math.rad(-16 * sx), 0),
			hex("f1e6c8"),
			Enum.Material.Marble
		)
		p("TeteCroc", Vector3.new(0.5, 1.4, 0.5), CFrame.new(sx * 1.3, -2.2, -7.2), hex("f1e6c8"), Enum.Material.Marble)
		p(
			"TeteCollerette",
			Vector3.new(0.6, 5, 4),
			CFrame.new(sx * 3.6, 0.6, 1) * CFrame.Angles(0, 0, math.rad(-20 * sx)),
			BRONZE,
			Enum.Material.Metal
		)
	end
end

-- V334 (2026-12-21) : gardiens de l'entrée = VRAIS modèles de dragons du jeu (texturés, couleurs de l'élément) sur un
-- socle de pierre cerclé d'or et d'un anneau lumineux ; l'ancien assemblage de blocs gris n'est plus qu'un secours
-- (place sans assets, tests Lune), désormais teinté à la couleur du dragon.
-- Audit avant lancement (F42) : ils regardaient dehors, sur un socle trop petit pour leurs ailes. Ce sont maintenant les
-- deux dragons SCULPTÉS du jeu (« Braise malicieuse » et « Fulguraile »), sur un socle rond à leur taille, ailes ouvertes,
-- tournés vers le joueur qui remonte l'allée.
local GARDIENS_ENTREE = { "Brindeflamme", "Voltrave" } -- côté ouest, côté est
local HAUTEUR_GARDIEN = 9.5 -- studs, au-dessus du socle

local function statueSecours(parent: Instance, cf: CFrame, couleur: Color3)
	local function p(nom: string, t: Vector3, c: CFrame, teinte: Color3?)
		Build.part(parent, nom, t, cf * c, teinte or couleur, Enum.Material.SmoothPlastic)
	end
	local ventre = couleur:Lerp(Color3.new(1, 1, 1), 0.35)
	p("StatueCorps", Vector3.new(4, 6, 5), CFrame.new(0, 6.3, 0.6) * CFrame.Angles(math.rad(-12), 0, 0))
	p("StatueCou", Vector3.new(2.2, 4, 2.4), CFrame.new(0, 10, -1.2) * CFrame.Angles(math.rad(-20), 0, 0), ventre)
	if not Sculptures.poser(parent, "TeteDragon", cf * CFrame.new(0, 11.1, -1.9), 5.2) then
		teteSculptee(parent, cf * CFrame.new(0, 12.4, -2.4), 0.55)
	end
	for _, sx in { -1, 1 } do
		p("StatuePatte", Vector3.new(1.4, 3.6, 1.6), CFrame.new(sx * 1.4, 4.9, -2.2))
		p("StatueCuisse", Vector3.new(1.8, 3, 4), CFrame.new(sx * 2.4, 4.6, 1.2))
		p(
			"StatueAile",
			Vector3.new(0.5, 6, 5),
			CFrame.new(sx * 2.6, 9.4, 2.4) * CFrame.Angles(math.rad(25), 0, math.rad(-25 * sx)),
			couleur:Lerp(Color3.new(0, 0, 0), 0.25)
		)
	end
	p("StatueQueue", Vector3.new(1.4, 1.2, 6), CFrame.new(0, 3.7, 5))
end

local function statueAssise(parent: Instance, cf: CFrame, espece: string)
	local pied = cf.Position
	local sp = Catalog.Dragons[espece] :: any
	local couleur = if sp and sp.neonColor then Color3.fromHex(sp.neonColor) else ROUGE
	colonne(parent, "StatueSocle", pied, 18, 1.2, hex("6b6478"), Enum.Material.Slate)
	colonne(parent, "StatueSocle", pied + Vector3.new(0, 1.2, 0), 15.5, 3, hex("c9bda6"), Enum.Material.Marble)
	colonne(parent, "StatueSocleOr", pied + Vector3.new(0, 3.4, 0), 16.2, 0.5, OR, Enum.Material.Foil)
	-- liseré lumineux : un disque clair posé sur un disque néon à peine plus large
	colonne(parent, "StatueAnneau", pied + Vector3.new(0, 4.2, 0), 14.6, 0.1, couleur, Enum.Material.Neon)
	colonne(parent, "StatueDessus", pied + Vector3.new(0, 4.2, 0), 13.4, 0.2, hex("c9bda6"), Enum.Material.Marble)
	local ok, m = pcall(ModelFactory.dragon, sp :: any, "Normal", true)
	if not (sp and ok and m) then
		statueSecours(parent, cf * CFrame.new(0, 1.3, 0), couleur)
		return
	end
	local modele = m :: Model
	for _, d in modele:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
		elseif d:IsA("AnimationController") then
			d:Destroy() -- statue : pas d'animation serveur
		end
	end
	modele.Name = "GardienEntree_" .. espece
	local _, taille = modele:GetBoundingBox()
	if taille.Y > 0.1 then
		modele:ScaleTo(modele:GetScale() * HAUTEUR_GARDIEN / taille.Y)
	end
	local haut = cf * CFrame.new(0, 4.4, 0)
	modele:PivotTo(haut)
	local boite, t2 = modele:GetBoundingBox()
	modele:PivotTo(haut + Vector3.new(0, haut.Position.Y - (boite.Position.Y - t2.Y / 2), 0))
	modele.Parent = parent
end

local function entreeMonumentale(village: Instance)
	local f = Build.make("Model", { Name = "EntreeArene", Parent = village })
	local zP = Layout.VillageNorthZ - 5 -- portail adossé au mur nord
	local face = CFrame.lookAt(Vector3.new(0, 0, zP), Vector3.new(0, 0, zP - 10)) -- -Z vers la place (sud)
	for _, sx in { -1, 1 } do
		local t = face * CFrame.new(sx * 22, 0, 0)
		Build.part(
			f,
			"TourSocle",
			Vector3.new(10, 3, 10),
			t * CFrame.new(0, 1.5, 0),
			PIERRE_SOMBRE,
			Enum.Material.Slate
		)
		Build.part(f, "Tour", Vector3.new(8, 26, 8), t * CFrame.new(0, 16, 0), PIERRE, Enum.Material.Cobblestone)
		Build.part(f, "TourFrise", Vector3.new(8.6, 1.2, 8.6), t * CFrame.new(0, 22, 0), BRONZE, Enum.Material.Metal)
		for k = -1, 1 do
			Build.part(
				f,
				"TourMerlon",
				Vector3.new(2.2, 2, 8.6),
				t * CFrame.new(k * 3, 30, 0),
				PIERRE,
				Enum.Material.Cobblestone
			)
		end
		banniere(f, t * CFrame.new(-sx * 4.3, 15, -4.3) * CFrame.Angles(0, sx * math.pi / 4, 0), ROUGE, 14)
		statueAssise(
			f,
			face * CFrame.new(sx * 36, 0, -8) * CFrame.Angles(0, sx * 0.6, 0),
			GARDIENS_ENTREE[if sx < 0 then 1 else 2]
		)
	end
	Build.part(f, "Arche", Vector3.new(36, 6, 6), face * CFrame.new(0, 26, 0), PIERRE, Enum.Material.Cobblestone)
	Build.part(f, "ArcheFrise", Vector3.new(36.6, 1, 6.6), face * CFrame.new(0, 23, 0), BRONZE, Enum.Material.Metal)
	local runes = Build.part(
		f,
		"ArcheRunes",
		Vector3.new(30, 0.35, 0.3),
		face * CFrame.new(0, 22.3, -3.2),
		OR,
		Enum.Material.Neon,
		{ CanCollide = false }
	)
	runes.Transparency = 0.1
	local plaque = Build.part(
		f,
		"PlaqueColisee",
		Vector3.new(22, 3.4, 0.4),
		face * CFrame.new(0, 26, -3.2),
		hex("e8dcc0"),
		Enum.Material.Slate,
		{ CanCollide = false }
	)
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 30
	sg.LightInfluence = 0.3
	sg.MaxDistance = 220
	sg.Parent = plaque
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(0.94, 0.8)
	l.Position = UDim2.fromScale(0.03, 0.1)
	l.Font = Enum.Font.Fantasy
	l.TextScaled = true
	l.TextColor3 = hex("5a3a1a")
	l.Text = "COLISÉE DES BLASONS"
	l.Parent = sg
	-- V315 : sculpture monumentale modelée dans Blender (cornes, écailles, crocs, yeux de braise) sur l'arche
	if not Sculptures.poser(f, "TeteDragon", face * CFrame.new(0, 29, -0.8), 15) then
		teteSculptee(f, face * CFrame.new(0, 33, -1.5), 1.25)
	end
	-- avenue lumineuse depuis la place : braseros alternés et liserés de runes au sol
	local pc = Layout.PlazaCenter
	local z0, z1 = pc.Z + Layout.PlazaRadius + 4, zP - 12
	-- chemin pavé de la place jusqu'au portail (il n'y avait que de l'herbe entre les deux)
	Build.part(
		f,
		"AvenueArene",
		Vector3.new(18, 0.2, z1 - z0 + 14),
		CFrame.new(0, 0.1, (z0 + z1 + 14) / 2),
		hex("d6c4a8"),
		Enum.Material.Pavement,
		{ CanCollide = false }
	)
	local n = 4
	for k = 0, n - 1 do
		local z = z0 + (z1 - z0) * (k + 0.5) / n
		for _, sx in { -1, 1 } do
			brasero(f, Vector3.new(sx * (Layout.AvenueHalf - 3), 0, z), 4)
		end
	end
	for _, sx in { -1, 1 } do
		local liseret = Build.part(
			f,
			"AvenueRunes",
			Vector3.new(0.4, 0.08, z1 - z0),
			CFrame.new(sx * 4, 0.22, (z0 + z1) / 2),
			hex("ffc42e"),
			Enum.Material.Neon,
			{ CanCollide = false, CanQuery = false }
		)
		liseret.Transparency = 0.35
	end
end

local function parvis(village: Instance, c: Vector3): { Frame }
	local cfg = Arene.Colisee
	local f = Build.make("Model", { Name = "ParvisArene", Parent = village })
	local z = cfg.ParvisZ
	local socle = Build.part(
		f,
		"PupitreArene",
		Vector3.new(5, 3.5, 3),
		CFrame.new(0, 1.75, z),
		PIERRE_SOMBRE,
		Enum.Material.Slate
	)
	Build.part(
		f,
		"PupitrePlateau",
		Vector3.new(6, 0.6, 4),
		CFrame.new(0, 3.9, z - 0.3) * CFrame.Angles(-0.35, 0, 0),
		BRONZE,
		Enum.Material.Metal
	)
	Build.part(
		f,
		"PupitreEmbleme",
		Vector3.new(2, 2, 0.3),
		CFrame.new(0, 2.2, z - 1.6) * CFrame.Angles(0, 0, math.pi / 4),
		OR,
		Enum.Material.Neon,
		{ CanCollide = false }
	)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "InviteArene"
	prompt.ActionText = "Entrer dans l'arène"
	prompt.ObjectText = "Colisée des Blasons"
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = socle
	entreeMonumentale(village) -- V312 : le portail remplace l'étiquette flottante « ARÈNE »
	local listes = {}
	for i, x in { -12, 12 } do
		local cf = CFrame.lookAt(Vector3.new(x, 9, z + 6), Vector3.new(x, 9, z - 20))
		local stele = Build.part(f, "SteleArene_" .. i, Vector3.new(10, 18, 2), cf, PIERRE_SOMBRE, Enum.Material.Slate)
		Build.part(
			f,
			"SteleCouronne",
			Vector3.new(11, 1.2, 2.6),
			cf * CFrame.new(0, 9.6, 0),
			BRONZE,
			Enum.Material.Metal
		)
		local sg = Instance.new("SurfaceGui")
		sg.Face = Enum.NormalId.Front
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 40
		sg.LightInfluence = 0
		sg.Parent = stele
		local liste = Instance.new("Frame")
		liste.BackgroundTransparency = 1
		liste.Size = UDim2.fromScale(1, 1)
		liste.Parent = sg
		local lay = Instance.new("UIListLayout")
		lay.Padding = UDim.new(0, 5)
		lay.HorizontalAlignment = Enum.HorizontalAlignment.Center
		lay.VerticalAlignment = Enum.VerticalAlignment.Center
		-- audit (F46) : sans cela, l'ordre alphabétique mettait le titre en dernier et « Ligne10 » après « Ligne1 »
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.Parent = liste
		local titre = Instance.new("TextLabel")
		titre.Name = "Titre"
		titre.LayoutOrder = 0
		titre.BackgroundTransparency = 1
		titre.Size = UDim2.new(1, -16, 0, 68)
		titre.Font = Enum.Font.FredokaOne
		titre.TextScaled = true
		Build.make("UITextSizeConstraint", { MaxTextSize = 36, Parent = titre }) -- audit : même taille sur les deux stèles
		titre.TextColor3 = OR
		titre.Text = if i == 1 then "Classement de l'arène" else "Rangs du serveur"
		titre.Parent = liste
		for l = 1, 10 do
			local t = Instance.new("TextLabel")
			t.Name = "Ligne" .. l
			t.LayoutOrder = l
			t.BackgroundTransparency = 1
			t.Size = UDim2.new(1, -16, 0, 56)
			t.Font = Enum.Font.BuilderSansBold
			t.TextScaled = true
			t.TextColor3 = Color3.new(1, 1, 1)
			t.Text = ""
			t.Parent = liste
		end
		table.insert(listes, liste)
	end
	local _ = c
	return listes
end

function Colisee.build(root: Instance): Refs
	local c = Layout.ColiseeCenter
	local m = Build.make("Model", { Name = "ColiseeDesBlasons", Parent = root }) :: Model
	local runes = piste(m, c)
	gradins(m, c)
	mur(m, c)
	porteHonneur(m, c)
	loge(m, c)
	for i = 0, 7 do
		local a = (i + 0.5) * math.pi / 4
		brasero(m, c + dir(a) * 38, 4)
	end
	local village = root:FindFirstChild("Village") or root
	local steles = parvis(village, c)
	local cfg = Arene.Colisee
	local function plot(s: number): CFrame
		local p = c + Vector3.new(s * cfg.Plot, 1.4, 0)
		return CFrame.lookAt(p, Vector3.new(c.X, 1.4, c.Z))
	end
	local function poste(s: number): CFrame
		local p = c + Vector3.new(s * (cfg.RayonPiste - 4), 3.8, -6)
		return CFrame.lookAt(p, Vector3.new(c.X, 3.8, c.Z))
	end
	local refs: Refs = {
		modele = m,
		centre = c,
		plotA = plot(1),
		plotB = plot(-1),
		posteA = poste(1),
		posteB = poste(-1),
		runes = runes,
		steles = steles,
	}
	Colisee.Refs = refs
	return refs
end

return Colisee
