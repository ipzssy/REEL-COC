--!strict
-- Colisée des Blasons (finalisation) : construit dans la réserve prévue (Layout.ColiseeCenter / ColiseeReserve),
-- au nord du mur du village. Primitives du projet (Build), d'après PREPARATION/ARENE (README §4, ARENE_V2 §1) :
-- mur Ø 136 à arcades et frise de bronze, 4 tours à toits de tuiles, 7 rangs de gradins, piste de sable Ø 72 aux
-- cercles de runes Ø 56 (cyan) et Ø 24 (or), plots Aube (est) et Crépuscule (ouest), porte d'Honneur en gueule de dragon
-- au sud, loge des Champions au nord, braseros. Dans le village, sur le parvis (z < 80) : pupitre « Entrer dans
-- l'arène » (ProximityPrompt, ouvre le menu Arène) et 2 stèles du classement. Aucun biome, base ni décor existant touché.
-- PROVISOIRE : géométrie de prototype (≈ 670 pièces), à remplacer par des modèles modulaires après validation.

local Shared = game.ReplicatedStorage.Shared
local Build = require(Shared.Util.Build)
local Layout = require(Shared.Config.Layout)
local Arene = require(Shared.Config.Arene)
local Neon = require(Shared.Util.Neon) -- Lot 24 (F441) : la couleur que le joueur voit vraiment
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
-- Lot 24 (F452) : la façade vue du village est à contre-jour toute la journée ; ce grès doré y devenait gris-vert presque noir.
-- Même pierre claire et taillée que les remparts des bases.
local PIERRE = hex("dec49e")
local PIERRE_SOMBRE = hex("bb9c70")
local TAILLEE = Enum.Material.Cobblestone
local SABLE = hex("e6cf98")
local BRONZE = hex("b07a35")
local ROUGE = hex("b3242c")
local TISSU = hex("da323e") -- bannières et tentures : le rouge des tuiles paraissait noir à l'ombre
local OR = hex("ffb03e")
local CYAN = hex("4fe6ff")
local NUIT = hex("3a5cc4")
local MARBRE = hex("e8dcc0")
local FER = hex("2b2b33")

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

local function brasero(parent: Instance, at: Vector3, haut: number, portee: number?)
	colonne(parent, "BraseroPied", at, 1.2, haut, PIERRE_SOMBRE, Enum.Material.Slate)
	local coupe = colonne(parent, "BraseroCoupe", at + Vector3.new(0, haut, 0), 3.4, 1.2, BRONZE, Enum.Material.Metal)
	-- audit : le feu sortait d'un cube au néon ; lit de braises au ras de la coupe, flamme au-dessus
	disque(parent, "BraseroBraises", at, 2.8, 0.3, at.Y + haut + 1.35, Neon.BRAISE, Enum.Material.Neon, {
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
	Build.light(coupe, hex("ffae4a"), portee or 18, if portee then 1.8 else 1.2)
end

-- Herse de fer, pied au sol en `cf` : barreaux tous les `pas` studs, `n` de chaque côté du milieu, et des traverses.
local function herse(parent: Instance, cf: CFrame, n: number, pas: number, haut: number, traverses: { number })
	local function barre(nom: string, taille: Vector3, x: number, y: number)
		Build.part(parent, nom, taille, cf * CFrame.new(x, y, 0), FER, Enum.Material.Metal, { CanCollide = false })
	end
	for k = -n, n do
		barre("Herse", Vector3.new(0.5, haut + 0.2, 0.5), k * pas, haut / 2)
	end
	for _, y in traverses do
		barre("HerseTraverse", Vector3.new(2 * n * pas + 0.6, 0.5, 0.6), 0, y)
	end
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
		-- Lot 23 : 0,08 (0,05 mettait le dos de l'emblème exactement dans le plan du tissu : il scintillait)
		cf
			* CFrame.new(0, h * 0.15, -0.08)
			* CFrame.Angles(0, 0, math.pi / 4),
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
	table.insert(runes, disque(m, "RuneInterieure", c, 24, 0.1, 0.78, Neon.OR, Enum.Material.Neon, props))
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
	for _, x in { { "PlotAube", 1, Neon.OR }, { "PlotCrepuscule", -1, Neon.pour(hex("6f9dff")) } } :: { { any } } do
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
		-- Lot 23 : longueur prise au bord EXTÉRIEUR du rang (r + 2), là où les blocs s'écartent le plus :
		-- mesurée au milieu, elle laissait une petite encoche noire à chaque raccord
		local l = 2 * (r + 2.1) * math.tan(math.pi / n)
		for i = 0, n - 1 do
			local a = (i + 0.5) * 2 * math.pi / n
			if ecart(a, SUD) > 0.3 and ecart(a, EST) > 0.25 and ecart(a, OUEST) > 0.25 and ecart(a, NORD) > 0.3 then
				local p = c + dir(a) * r
				local h = 2.4 * rang + 0.04 * (i % 2) -- un bloc sur deux : deux dessus au même niveau scintilleraient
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

-- Lot 23 : arcade aveugle en plein cintre. pied = bas de l'arcade sur la face du mur, +Z vers le dehors. Le creux
-- affleure la pierre et l'encadrement de marbre dépasse : avant, une plaque presque noire à bords nets sortait du mur.
local function arcade(parent: Instance, pied: CFrame)
	local creux, e, h = 2.6, 0.7, 7 -- demi-largeur du creux, épaisseur de l'encadrement, hauteur où l'arc commence
	local ombre, gres, marbre = hex("6b5236"), Enum.Material.Sandstone, Enum.Material.Marble
	local props = { CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
	local d = 2 * creux + 0.3 -- le creux passe un peu SOUS l'encadrement : pas de liseré de mur entre les deux
	Build.part(parent, "Arcade", Vector3.new(d, h, 0.2), pied * CFrame.new(0, h / 2, 0), ombre, gres, props)
	Build.shape(
		parent,
		"ArcadeCintre",
		Enum.PartType.Cylinder,
		Vector3.new(0.14, d, d),
		pied * CFrame.new(0, h, 0) * CFrame.Angles(0, math.pi / 2, 0),
		ombre,
		gres,
		props
	)
	Build.part(
		parent,
		"ArcadeSeuil",
		Vector3.new(2 * (creux + e) + 0.8, 0.6, 1.2),
		pied * CFrame.new(0, -0.25, 0),
		MARBRE,
		marbre,
		props
	)
	for _, s in { -1, 1 } do
		local cf = pied * CFrame.new(s * (creux + e / 2), h / 2, 0)
		Build.part(parent, "ArcadePied", Vector3.new(e, h, 0.9), cf, MARBRE, marbre, props)
	end
	for k = -2, 2 do -- cinq claveaux, un sur deux en retrait de 0,04 : leurs bouts se croisent
		Build.part(
			parent,
			"ArcadeClaveau",
			Vector3.new(2 * (creux + e) * math.tan(math.pi / 10), e, 0.82 + 0.08 * (k % 2)),
			pied * CFrame.new(0, h, 0) * CFrame.Angles(0, 0, k * math.pi / 5) * CFrame.new(0, creux + e / 2, 0),
			MARBRE,
			marbre,
			props
		)
	end
end

-- Lot 23 : toit de tour pointu en tuiles, r = rayon à l'égout (avant : trois disques rouges empilés, comme une pièce
-- montée). Même forme que les tours des bases (Build.forme) ; sans elle, pyramide à huit pans : chaque pan est fait
-- de deux plaques en triangle qui se rejoignent à la pointe (des coins de pleine largeur laissaient un sommet plat).
local function toitTour(parent: Instance, p: Vector3, r: number, h: number)
	local tuiles = Enum.Material.ClayRoofTiles
	if Build.forme(parent, "ToitTour", "Cone", Vector3.new(2 * r, h, 2 * r), CFrame.new(p), ROUGE, tuiles) then
		-- la forme est sans collision, or une monture en vol peut se poser là-haut : une boule invisible suit sa pente
		local appui = Vector3.one * r * 1.36
		Build.shape(parent, "ToitAppui", Enum.PartType.Ball, appui, CFrame.new(p + Vector3.yAxis), ROUGE, nil, {
			Transparency = 1,
			CastShadow = false,
		})
		return
	end
	local b, pente = r * math.tan(math.pi / 8), math.sqrt(r * r + h * h) -- demi-côté à l'égout, longueur du pan
	local monte, dehors = Vector3.new(0, h, r) / pente, Vector3.new(0, r, -h) / pente
	for k = 0, 7 do
		local pan = CFrame.new(p) * CFrame.Angles(0, k * math.pi / 4, 0)
		for _, s in { -1, 1 } do
			local at = Vector3.new(s * b / 2, 0, -r) + monte * pente / 2 - dehors * 0.2
			Build.wedge(
				parent,
				"ToitTour",
				Vector3.new(0.4, pente, b),
				pan * CFrame.fromMatrix(at, dehors * -s, monte, Vector3.new(-s, 0, 0)),
				ROUGE,
				tuiles
			)
		end
	end
end

local function mur(m: Model, c: Vector3)
	local cfg = Arene.Colisee
	local f = Build.make("Folder", { Name = "Mur", Parent = m })
	local n, r = 36, cfg.RayonMur
	-- Lot 25 : longueur exacte de la face extérieure (r + 2) : les travées se touchent arête contre arête. Plus longues, elles
	-- laissaient à chaque angle une fente verticale de haut en bas.
	local l = 2 * (r + 2) * math.tan(math.pi / n)
	for i = 0, n - 1 do
		-- Lot 23 : une travée sur deux plus haute de 0,04 : leurs dessus se recouvrent aux angles et scintillaient vus du ciel
		local h = cfg.HauteurMur + i % 2 * 0.04
		local a = (i + 0.5) * 2 * math.pi / n
		local porte = ecart(a, SUD) < 0.15 or ecart(a, EST) < 0.1 or ecart(a, OUEST) < 0.1
		local p = c + dir(a) * r
		local regard = function(y: number): CFrame
			return CFrame.lookAt(Vector3.new(p.X, y, p.Z), Vector3.new(c.X, y, c.Z))
		end
		if porte then
			-- linteau au-dessus du passage (16 de haut)
			Build.part(f, "Linteau", Vector3.new(l, h - 16, 4), regard(16 + (h - 16) / 2), PIERRE, TAILLEE)
		else
			Build.part(f, "Travee", Vector3.new(l, h, 4), regard(h / 2), PIERRE, TAILLEE)
			-- Lot 24 (F453) : pas d'arcade contre la porte d'Honneur, dont les piliers les coupaient en deux : une bannière
			if ecart(a, SUD) < 0.3 then
				-- Lot 25 : décalée vers l'extérieur de la travée ; les piliers de la porte en cachaient la moitié
				local cote = math.sign(regard(13).XVector:Dot(p - (c + dir(SUD) * r)))
				banniere(f, regard(13) * CFrame.new(cote * 2.6, 0, 2.3) * CFrame.Angles(0, math.pi, 0), TISSU, 15)
			elseif i % 9 ~= 4 then -- ces travées-là sont dans les tours
				arcade(f, regard(4) * CFrame.new(0, 0, 2))
			end
		end
		-- Lot 24 (F453) : un créneau par travée (un sur deux avant : épars, et pas en miroir de chaque côté de la porte)
		if i % 9 ~= 4 then
			Build.part(f, "Merlon", Vector3.new(l * 0.5, 3, 4), regard(h + 1.5), PIERRE, TAILLEE)
		end
		-- la façade sud, celle qu'on voit du village, porte les blasons du Colisée sur sa frise
		if ecart(a, SUD) > 0.3 and ecart(a, SUD) < 1.1 and i % 9 ~= 4 then
			Build.part(
				f,
				"FriseBlason",
				Vector3.new(1.7, 1.7, 0.3),
				regard(h - 4) * CFrame.new(0, 0, 2.35) * CFrame.Angles(0, 0, math.pi / 4),
				OR,
				Enum.Material.Foil,
				{ CanCollide = false, CanQuery = false, CastShadow = false }
			)
		end
		Build.part(
			f,
			"Frise",
			Vector3.new(2 * (r + 2.3) * math.tan(math.pi / n), 1.6, 4.6),
			regard(h - 4),
			BRONZE,
			Enum.Material.Metal, -- Lot 24 (F454) : c'était une tôle antidérapante d'usine
			{ CanCollide = false }
		)
		if i % 9 == 4 then
			banniere(f, regard(h - 12) * CFrame.new(0, 0, -2.4), if i % 2 == 0 then TISSU else NUIT, 12)
		end
	end
	-- herses en mâchoires des portes Aube (est) et Crépuscule (ouest)
	-- Lot 23 : la grille ferme toute l'ouverture (deux travées, 24 studs ; elle n'en couvrait que la moitié)
	for _, a in { EST, OUEST } do
		local p = c + dir(a) * r
		herse(f, CFrame.lookAt(Vector3.new(p.X, 0, p.Z), Vector3.new(c.X, 0, c.Z)), 6, 1.95, 16, { 4, 9, 14 })
	end
	-- 4 tours aux diagonales
	for i = 0, 3 do
		local a = math.pi / 4 + i * math.pi / 2
		local p = c + dir(a) * (r - 2)
		colonne(f, "Tour", p, 19, 44, hex("cdb088"), TAILLEE)
		colonne(f, "ToitCorniche", p + Vector3.new(0, 43.2, 0), 20.6, 1, MARBRE, Enum.Material.Marble)
		toitTour(f, p + Vector3.new(0, 44, 0), 11, 15)
		-- Lot 24 (F455) : épi de faîtage (boule, hampe fine, fanion) au lieu d'une longue barre dorée
		colonne(f, "Fleche", p + Vector3.new(0, 57.7, 0), 0.6, 7, OR, Enum.Material.Foil) -- pied pris dans la pointe
		local boule = CFrame.new(p + Vector3.new(0, 59, 0))
		Build.shape(f, "FlecheBoule", Enum.PartType.Ball, Vector3.one * 2, boule, OR, Enum.Material.Foil)
		Build.wedge(
			f,
			"FlecheFanion",
			Vector3.new(0.15, 2.2, 4),
			CFrame.new(p + Vector3.new(0, 63.4, 0)) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.new(0, 0, -2.2),
			TISSU,
			Enum.Material.Fabric
		).CanCollide =
			false
		banniere(
			f,
			CFrame.lookAt(Vector3.new(p.X, 30, p.Z), Vector3.new(c.X, 30, c.Z))
				* CFrame.new(0, 0, 9.8)
				* CFrame.Angles(0, math.pi, 0),
			TISSU,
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
		Build.part(f, "Machoire", Vector3.new(4, 16, 8), base * CFrame.new(s * 12, 8, 0), PIERRE_SOMBRE, TAILLEE)
		-- Lot 24 (F452) : un grand brasero devant chaque pilier éclaire la façade, toujours à l'ombre
		brasero(f, (base * CFrame.new(s * 17.5, 0, -7)).Position, 5, 26)
		Build.part(
			f,
			"PorteChapiteau",
			Vector3.new(5.4, 1.4, 9.2),
			base * CFrame.new(s * 12, 16.7, 0),
			MARBRE,
			Enum.Material.Marble
		)
	end
	Build.part(f, "PorteLinteau", Vector3.new(30, 5, 8.4), base * CFrame.new(0, 19.9, 0), PIERRE, TAILLEE)
	-- Lot 23 : la frise d'or passe SOUS le dessus du linteau (22,4) ; elle le recouvrait en entier : une grande planche
	-- jaune, vue du ciel
	for _, y in { 17.7, 21.95 } do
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
			base * CFrame.new(0, 19.9, -4.3) * CFrame.Angles(0, 0, math.pi / 4),
			e[3],
			Enum.Material.Foil,
			{ CanCollide = false }
		)
	end
	-- Lot 23 : de VRAIS crocs, la pointe en bas : deux coins dos à dos (un seul coin, vu de face, n'était qu'un
	-- rectangle), un long, un court. Dans un passage : sans collision
	for k = -4, 4 do
		local h = if k % 2 == 0 then 3 else 2.2
		for _, s in { -1, 1 } do
			local croc = Build.wedge(
				f,
				"Croc",
				Vector3.new(1.2, h, 0.65),
				base
					* CFrame.new(k * 2.2 + s * 0.325, 17.4 - h / 2, -3)
					* CFrame.Angles(0, s * math.pi / 2, 0)
					* CFrame.Angles(math.pi, 0, 0),
				hex("f1e6c8"),
				Enum.Material.Marble
			)
			croc.CanCollide, croc.CastShadow = false, false
		end
	end
	-- V312 (2026-12-19) : plus d'étiquette flottante « COLISÉE DES BLASONS » (vue en jeu au-dessus de la nouvelle
	-- entrée) : le nom est gravé sur le portail du village (entreeMonumentale).
end

-- Lot 23 : le trône des Champions (avant : un seul bloc jaune). pied = dessus du tapis, avant = -Z, vers l'arène.
local function trone(parent: Instance, pied: CFrame)
	local dore, tissu = Enum.Material.Foil, Enum.Material.Fabric
	local petit = { CanCollide = false, CastShadow = false }
	local function piece(nom: string, taille: Vector3, at: Vector3, couleur: Color3, mat: Enum.Material, props: any?)
		Build.part(parent, nom, taille, pied * CFrame.new(at), couleur, mat, props)
	end
	piece("TroneMarche", Vector3.new(7, 0.75, 5.4), Vector3.new(0, 0.125, 0), MARBRE, Enum.Material.Marble)
	piece("Trone", Vector3.new(4, 7, 0.8), Vector3.new(0, 3.9, 1.5), OR, dore)
	piece("TroneAssise", Vector3.new(3.9, 1.6, 3), Vector3.new(0, 1.25, -0.1), OR, dore)
	piece("TroneTenture", Vector3.new(2.9, 4.2, 0.2), Vector3.new(0, 4.5, 1.05), ROUGE, tissu, petit)
	piece("TroneCoussin", Vector3.new(3, 0.4, 2.3), Vector3.new(0, 2.15, -0.2), ROUGE, tissu, petit)
	for _, s in { -1, 1 } do
		piece("TroneAccoudoir", Vector3.new(0.7, 3, 3.1), Vector3.new(s * 2.1, 1.95, -0.2), OR, dore)
		local pommeau = pied * CFrame.new(s * 1.6, 7.6, 1.5)
		Build.shape(parent, "TronePommeau", Enum.PartType.Ball, Vector3.one * 0.9, pommeau, OR, dore, petit)
	end
	-- le cou de la sculpture est en arrière de son pivot (0,3 x la taille) : la tête avance pour reposer sur le dossier
	Sculptures.poser(parent, "TeteDragon", pied * CFrame.new(0, 7.1, 0.2), 4.4, {
		Tete = { couleur = OR, matiere = Enum.Material.Metal },
		Cornes = { couleur = hex("f1e6c8"), matiere = Enum.Material.Marble },
		Yeux = { couleur = hex("ff5a1f"), matiere = Enum.Material.Neon },
	})
end

-- Lot 24 (F456) : grande tenture aux armes du Colisée sous le trône, en face de la caméra de combat (avant : un mur nu, deux
-- halos sur les côtés et du noir au milieu). cf = milieu de la tenture sur la face du mur, avant = -Z.
local function tenture(parent: Instance, cf: CFrame)
	local plat = { CanCollide = false, CanQuery = false, CastShadow = false }
	local droit, dore = CFrame.Angles(0, 0, math.pi / 4), Enum.Material.Foil
	local function piece(nom: string, taille: Vector3, at: CFrame, couleur: Color3, mat: Enum.Material)
		return Build.part(parent, nom, taille, cf * at, couleur, mat, plat)
	end
	piece("Tenture", Vector3.new(13, 12, 0.3), CFrame.new(0, 0, -0.1), TISSU, Enum.Material.Fabric)
	for _, x in { -5.9, 5.9 } do
		piece("TentureGalon", Vector3.new(0.5, 12, 0.36), CFrame.new(x, 0, -0.13), OR, dore)
	end
	piece("TentureTringle", Vector3.new(14.6, 0.7, 0.8), CFrame.new(0, 6, -0.3), OR, dore)
	piece("TentureBlason", Vector3.new(5.4, 5.4, 0.36), CFrame.new(0, -0.3, -0.16) * droit, OR, dore)
	piece("TentureBlason", Vector3.new(4.3, 4.3, 0.36), CFrame.new(0, -0.3, -0.22) * droit, NUIT, Enum.Material.Fabric)
	piece("TentureBlason", Vector3.new(1.9, 1.9, 0.36), CFrame.new(0, -0.3, -0.28) * droit, OR, dore)
	local feu = piece("TentureLueur", Vector3.one * 0.2, CFrame.new(0, 1, -6), OR, dore)
	feu.Transparency = 1
	Build.light(feu, hex("ffd9a0"), 20, 1.1)
end

local function loge(m: Model, c: Vector3)
	local f = Build.make("Folder", { Name = "LogeChampions", Parent = m })
	local p = c + dir(NORD) * 54
	local base = CFrame.lookAt(Vector3.new(p.X, 0, p.Z), Vector3.new(c.X, 0, c.Z))
	Build.part(f, "Estrade", Vector3.new(30, 14, 16), base * CFrame.new(0, 7, 0), PIERRE, TAILLEE)
	tenture(f, base * CFrame.new(0, 7.2, -8))
	Build.part(f, "Tapis", Vector3.new(26, 0.2, 12), base * CFrame.new(0, 14.1, 0), ROUGE, Enum.Material.Fabric)
	for _, x in { -13, 13 } do
		for _, z in { -6, 6 } do
			colonne(f, "Pilier", (base * CFrame.new(x, 14, z)).Position, 1.6, 15, hex("f1e6c8"), Enum.Material.Marble)
		end
	end
	Build.part(f, "Dais", Vector3.new(32, 2, 18), base * CFrame.new(0, 30, 0), ROUGE, Enum.Material.Fabric)
	trone(f, base * CFrame.new(0, 14.2, 3.5))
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
	colonne(parent, "StatueAnneau", pied + Vector3.new(0, 4.2, 0), 14.6, 0.1, Neon.pour(couleur), Enum.Material.Neon)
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
		Build.part(f, "Tour", Vector3.new(8, 26, 8), t * CFrame.new(0, 16, 0), PIERRE, TAILLEE)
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
		-- Lot 23 : au milieu de la face avant (à l'angle de la tour, le tissu traversait la stèle voisine)
		banniere(f, t * CFrame.new(0, 14.2, -4.25), TISSU, 13.4)
		statueAssise(
			f,
			face * CFrame.new(sx * 36, 0, -8) * CFrame.Angles(0, sx * 0.6, 0),
			GARDIENS_ENTREE[if sx < 0 then 1 else 2]
		)
	end
	Build.part(f, "Arche", Vector3.new(36, 6, 6), face * CFrame.new(0, 26, 0), PIERRE, Enum.Material.Cobblestone)
	Build.part(f, "ArcheFrise", Vector3.new(36.6, 1, 6.6), face * CFrame.new(0, 23, 0), BRONZE, Enum.Material.Metal)
	-- Lot 24 (F441) : neuf petites runes gravées dans la frise. C'était une barre lumineuse d'un seul tenant, jaune citron.
	local grave = { CanCollide = false, CanQuery = false, CastShadow = false }
	for k = -4, 4 do
		local trait = k % 2 ~= 0
		Build.part(
			f,
			"ArcheRunes",
			if trait then Vector3.new(0.2, 0.75, 0.12) else Vector3.new(0.52, 0.52, 0.12),
			face * CFrame.new(k * 3.4, 23, -3.32) * CFrame.Angles(0, 0, if trait then 0 else math.pi / 4),
			Neon.OR,
			Enum.Material.Neon,
			grave
		)
	end
	-- Lot 24 (F457) : l'arche était grande ouverte, mais un mur invisible (WorldBuilder, « LimiteVillageN ») arrête le joueur
	-- deux studs plus loin. Une herse la ferme : on voit la piste au travers et le pupitre reste la seule entrée. Un panneau
	-- invisible porte la collision, pas les barreaux : la caméra traverse ce qui est invisible, elle buterait sur du fer.
	-- Il va jusqu'au mur et jusqu'au-dessus de l'arche : en tombant entre les deux, un joueur n'en serait plus sorti (F468).
	herse(f, face, 9, 1.93, 23, { 4, 10, 16, 21 })
	Build.part(f, "HerseAppui", Vector3.new(36, 29, 5.4), face * CFrame.new(0, 14.5, 2.3), FER, nil, {
		Transparency = 1,
		CanTouch = false,
		CastShadow = false,
	})
	-- deux lueurs chaudes sous la corniche : le portail est à contre-jour toute la journée
	for _, x in { -12, 12 } do
		local lueur = Build.part(f, "PortailLueur", Vector3.one * 0.2, face * CFrame.new(x, 21, -9), OR, nil, grave)
		lueur.Transparency = 1
		Build.light(lueur, hex("ffcf90"), 24, 1.2)
	end
	-- Lot 24 (F458) : lettres d'or sur bois sombre cerclé d'or, lisibles de jour comme de nuit (brunes sur pierre grise avant)
	Build.part(
		f,
		"PlaqueCadre",
		Vector3.new(23, 4.3, 0.3),
		face * CFrame.new(0, 26, -3.12),
		OR,
		Enum.Material.Foil,
		grave
	)
	local plaque = Build.part(
		f,
		"PlaqueColisee",
		Vector3.new(22.2, 3.5, 0.4),
		face * CFrame.new(0, 26, -3.2),
		hex("4a2f24"),
		Enum.Material.Wood,
		{ CanCollide = false }
	)
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 30
	sg.LightInfluence = 0
	sg.MaxDistance = 220
	sg.Parent = plaque
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(0.94, 0.8)
	l.Position = UDim2.fromScale(0.03, 0.1)
	l.Font = Enum.Font.Fantasy
	l.TextScaled = true
	l.TextColor3 = hex("ffd884")
	l.Text = "COLISÉE DES BLASONS"
	Build.make("UIStroke", { Thickness = 3, Color = hex("2a160c"), Parent = l })
	l.Parent = sg
	-- V315 : sculpture monumentale modelée dans Blender (cornes, écailles, crocs, yeux de braise) sur l'arche
	if not Sculptures.poser(f, "TeteDragon", face * CFrame.new(0, 29, -0.8), 15) then
		teteSculptee(f, face * CFrame.new(0, 33, -1.5), 1.25)
	end
	-- avenue lumineuse depuis la place : braseros alternés et liserés de runes au sol
	local pc = Layout.PlazaCenter
	local z0, z1 = pc.Z + Layout.PlazaRadius + 4, zP - 12
	-- chemin pavé de la place jusqu'au portail (il n'y avait que de l'herbe entre les deux)
	-- Lot 23 : il part 2 studs SOUS le bord rond de la place (dessus 0,6 contre 0,2) ; il en manquait 4, en herbe
	-- Lot 24 (F457) : il continue derrière la herse jusque sur le dallage du Colisée (il s'arrêtait net sous l'arche)
	local debut = pc.Z + Layout.PlazaRadius - 2
	local fin = Layout.ColiseeCenter.Z - Arene.Colisee.RayonMur - 4
	Build.part(
		f,
		"AvenueArene",
		Vector3.new(18, 0.2, fin - debut),
		CFrame.new(0, 0.1, (debut + fin) / 2),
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
	-- Lot 24 (F441) : petites runes serties dans le pavé, de chaque côté. C'étaient deux bandes jaunes, un marquage de route.
	for k = 0, 5 do
		for _, sx in { -1, 1 } do
			local at = CFrame.new(sx * 7, 0.2, debut + 8 + k * 11) * CFrame.Angles(0, math.pi / 4, 0)
			Build.part(f, "AvenueDalle", Vector3.new(1.9, 0.08, 1.9), at, hex("6e5a48"), Enum.Material.Slate, grave)
			Build.part(f, "AvenueRunes", Vector3.new(0.9, 0.12, 0.9), at, Neon.OR, Enum.Material.Neon, grave)
		end
	end
end

local function parvis(village: Instance, c: Vector3): { Frame }
	local cfg = Arene.Colisee
	local f = Build.make("Model", { Name = "ParvisArene", Parent = village })
	local z = cfg.ParvisZ
	-- Lot 24 (F459) : un vrai lutrin (socle rond, fût, tête de dragon d'or, livre des duels ouvert, blason qui luit au-dessus).
	-- C'était une caisse brune. Même place, même invite.
	local at = Vector3.new(0, 0, z)
	local sansChoc = { CanCollide = false, CastShadow = false }
	colonne(f, "PupitreMarche", at, 5.4, 0.5, PIERRE_SOMBRE, Enum.Material.Slate)
	colonne(f, "PupitreMarche", at + Vector3.new(0, 0.5, 0), 4, 0.4, MARBRE, Enum.Material.Marble)
	local socle = colonne(f, "PupitreArene", at + Vector3.new(0, 0.5, 0), 1.7, 2.5, MARBRE, Enum.Material.Marble)
	local lit = CFrame.new(0, 3.75, z - 0.2) * CFrame.Angles(-0.42, 0, 0)
	Build.part(f, "PupitrePlateau", Vector3.new(5, 0.4, 3.3), lit, BRONZE, Enum.Material.Metal)
	Build.part(
		f,
		"PupitreRebord",
		Vector3.new(5, 0.7, 0.3),
		lit * CFrame.new(0, 0.3, -1.6),
		OR,
		Enum.Material.Foil,
		sansChoc
	)
	Build.part(
		f,
		"LivreCouverture",
		Vector3.new(4.3, 0.14, 2.7),
		lit * CFrame.new(0, 0.27, 0.1),
		ROUGE,
		Enum.Material.Leather,
		sansChoc
	)
	for _, s in { -1, 1 } do
		local page = lit * CFrame.new(s * 1, 0.42, 0.1) * CFrame.Angles(0, 0, s * 0.1)
		Build.part(
			f,
			"LivrePage",
			Vector3.new(1.96, 0.2, 2.4),
			page,
			hex("f6ecd2"),
			Enum.Material.SmoothPlastic,
			sansChoc
		)
	end
	Sculptures.poser(f, "TeteDragon", CFrame.new(0, 1.2, z - 0.7), 2.4, {
		Tete = { couleur = OR, matiere = Enum.Material.Metal },
		Cornes = { couleur = hex("f1e6c8"), matiere = Enum.Material.Marble },
		Yeux = { couleur = Neon.BRAISE, matiere = Enum.Material.Neon },
	})
	Build.part(
		f,
		"PupitreEmbleme",
		Vector3.new(1.1, 1.1, 0.25),
		CFrame.new(0, 6.3, z) * CFrame.Angles(0, 0, math.pi / 4),
		Neon.OR,
		Enum.Material.Neon,
		sansChoc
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
		Build.part(f, "SteleArene_" .. i, Vector3.new(10, 18, 2), cf, PIERRE_SOMBRE, TAILLEE)
		-- Lot 24 (F460) : panneau sombre cerclé d'or, texte agrandi. À même la roche, deux petites lignes se perdaient en haut
		-- d'une stèle aux trois quarts vide.
		local encadre = { CanCollide = false, CastShadow = false }
		local dos, devant = cf * CFrame.new(0, -0.1, -1.1), cf * CFrame.new(0, -0.1, -1.2)
		Build.part(f, "SteleCadre", Vector3.new(9, 16.6, 0.3), dos, OR, Enum.Material.Foil, encadre)
		local taille = Vector3.new(8.4, 16, 0.3)
		local panneau =
			Build.part(f, "StelePanneau", taille, devant, hex("2b2140"), Enum.Material.SmoothPlastic, encadre)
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
		sg.Parent = panneau
		local liste = Instance.new("Frame")
		liste.BackgroundTransparency = 1
		liste.Size = UDim2.fromScale(1, 1)
		liste.Parent = sg
		local lay = Instance.new("UIListLayout")
		lay.Padding = UDim.new(0, 6)
		lay.HorizontalAlignment = Enum.HorizontalAlignment.Center
		lay.VerticalAlignment = Enum.VerticalAlignment.Center
		-- audit (F46) : sans cela, l'ordre alphabétique mettait le titre en dernier et « Ligne10 » après « Ligne1 »
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.Parent = liste
		local titre = Instance.new("TextLabel")
		titre.Name = "Titre"
		titre.LayoutOrder = 0
		titre.BackgroundTransparency = 1
		titre.Size = UDim2.new(1, -24, 0, 104)
		titre.Font = Enum.Font.FredokaOne
		titre.TextScaled = true
		Build.make("UITextSizeConstraint", { MaxTextSize = 48, Parent = titre }) -- audit : même taille sur les deux stèles
		titre.TextColor3 = hex("ffcf6e")
		titre.Text = if i == 1 then "Classement\nde l'arène" else "Rangs\ndu serveur"
		titre.Parent = liste
		local places = if i == 1 then 10 else 4 -- un serveur compte quatre joueurs : quatre grandes lignes
		for l = 1, places do
			local t = Instance.new("TextLabel")
			t.Name = "Ligne" .. l
			t.LayoutOrder = l
			-- une réglure par place : le tableau se lit comme un tableau, même presque vide
			t.BackgroundColor3 = Color3.new(1, 1, 1)
			t.BackgroundTransparency = if l % 2 == 1 then 0.9 else 0.94
			t.Size = UDim2.new(1, -24, 0, if i == 1 then 43 else 110)
			t.Font = Enum.Font.BuilderSansBold
			t.TextScaled = true
			t.TextColor3 = Color3.new(1, 1, 1)
			t.Text = ""
			Build.make("UICorner", { CornerRadius = UDim.new(0, 8), Parent = t })
			-- un pseudo a jusqu'à vingt caractères : la ligne passe sur deux rangs au lieu de toucher les bords
			local marge = UDim.new(0, 8)
			Build.make("UIPadding", { PaddingLeft = marge, PaddingRight = marge, Parent = t })
			Build.make("UITextSizeConstraint", { MaxTextSize = if i == 1 then 30 else 36, Parent = t })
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
		-- Lot 23 : entre la piste (36) et le premier rang (38), qui coupait le pied en deux
		brasero(m, c + dir(a) * 37, 4)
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
