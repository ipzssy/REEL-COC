--!strict
-- DEUX GRANDS PANNEAUX PHYSIQUES D'AMÉLIORATION (corrections groupées du propriétaire, 2026-12-18 nuit ; remplacent
-- les 7 tableaux en hémicycle). « Regroupe les 7 améliorations existantes sur deux grands panneaux physiques » :
--   Panneau 1 — PRODUCTION : dragons producteurs (habitats), valeur des orbes, lézards actifs, vitesse des lézards.
--   Panneau 2 — PROGRESSION : socles de Roll et chance CÔTE À CÔTE (V318 : la vitesse du joueur ne s'achète plus).
-- Chaque case : couleur vive propre, grosse icône, texte blanc épais à contour noir, valeur actuelle > suivante, prix,
-- « MAXIMUM » au plafond, bouton en relief. Achat DIRECT sur le panneau (clic / toucher) ou par l'invite de la case
-- (E / bouton X ; rangée du haut : R / bouton Y) -> BuyUpgrade(id, 1) ; le serveur recalcule prix, maximum et argent. Effet et son quand le serveur
-- confirme le nouveau niveau. Construits côté client dans SA base. La Force et la vitesse n'ont pas de case : elles se
-- gagnent sur la Piste draconique.
-- V318 (2026-12-19, demande du propriétaire) : PANNEAUX MURAUX plaqués contre la face intérieure du rempart avant, de
-- part et d'autre de la porte, tournés vers la cour : plus de poteaux ni de socle, entrée et allée entièrement libres.
local Players = game:GetService("Players")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local Net = require(Shared.Net)
local Layout = require(Shared.Config.Layout)
local UI = script.Parent
local Kit = require(UI.Kit)
local Donnees = require(UI.Donnees)
local State = require(UI.Parent.Controllers.State)
local Appareil = require(Shared.Util.Appareil)
local Neon = require(Shared.Util.Neon)

local Pupitres = {}
local lp = Players.LocalPlayer

type Case = { id: string, icone: string, nom: string, couleur: string, x: number, y: number, l: number, h: number }
-- cases en fraction du tableau (x, y = coin haut-gauche sous le titre ; l, h = taille)
local PANNEAUX = {
	{
		nom = "PRODUCTION",
		couleur = "ff8a00",
		cases = {
			{
				id = "ProductionSlots",
				icone = "production",
				nom = "HABITATS DE DRAGONS",
				couleur = "ff4a2a",
				x = 0,
				y = 0,
				l = 0.5,
				h = 0.5,
			},
			{
				id = "OrbSellValue",
				icone = "orb",
				nom = "VALEUR DES ORBES",
				couleur = "1fa2ff",
				x = 0.5,
				y = 0,
				l = 0.5,
				h = 0.5,
			},
			{
				id = "LizardSlots",
				icone = "lizard",
				nom = "LÉZARDS ACTIFS",
				couleur = "6fd321",
				x = 0,
				y = 0.5,
				l = 0.5,
				h = 0.5,
			},
			{
				id = "LizardHarvestSpeed",
				icone = "speedLizard",
				nom = "VITESSE DES LÉZARDS",
				couleur = "00c9a7",
				x = 0.5,
				y = 0.5,
				l = 0.5,
				h = 0.5,
			},
		} :: { Case },
	},
	{
		nom = "PROGRESSION",
		couleur = "b44dff",
		cases = {
			{
				id = "RollSlots",
				icone = "roll",
				nom = "SOCLES DE ROLL",
				couleur = "ff3d8b",
				x = 0,
				y = 0,
				l = 0.5,
				h = 1,
			},
			{ id = "RollLuck", icone = "chance", nom = "CHANCE", couleur = "9b4dff", x = 0.5, y = 0, l = 0.5, h = 1 },
		} :: { Case },
	},
}

-- PROVISOIRE (2026-12-18 nuit, bases compactes) : deux tableaux alignés devant l'entrée, à droite de l'allée, tournés
-- vers elle (repère LOCAL de base, positions réduites). Le joueur les lit depuis l'allée sans détour.
-- V312 (2026-12-19, test joueur) : les deux grands panneaux sont DANS la base, de part et d'autre de l'apparition
-- (Layout.Local.Spawn = (0, 3, -25,6) en jeu), tournés vers la porte (lisibles dès l'entrée) : Progression à gauche, Production à droite.
-- V318 : contre le rempart avant (axe à z = -40,9 × 0,8 = -32,7 ; face intérieure à -31,84), tournés vers la cour
-- (+Z local). Le dos du cadre touche le mur. Lot 24 : x = ±19,8 (avant ±18). Le grand crâne de la porte s'arrête à
-- ±12 et coupait le bord intérieur des tableaux ; ils commencent maintenant à ±13 et les tours d'angle à ±30.
local MUR_Z = -31.84 + 0.5
local POSES = {
	{ centre = Vector3.new(-19.8, 0, MUR_Z), vers = Vector3.new(-19.8, 0, 0) },
	{ centre = Vector3.new(19.8, 0, MUR_Z), vers = Vector3.new(19.8, 0, 0) },
}
local LARGEUR, HAUTEUR = 13.5, 9.5 -- tableau (studs) — V318 : 10,5 -> 9,5 (mural)
local PIED = 0.9 -- hauteur du bas du tableau au-dessus du sol (V319 : 1,4 -> 0,9, posé sur l'appui de pierre)
-- V319 (2026-12-19, retour ChatGPT sur la V318) : chaque panneau est serti dans un AVANT-CORPS du rempart avant (même
-- grès, même épaisseur que le mur : Layout / WorldBuilder.buildBaseV312), crénelé, avec pilastres, appui et linteau
-- de pierre ; la tête de dragon sert de clé de voûte. Les deux avant-corps encadrent la porte sans gêner l'entrée.
local GRES = Color3.fromRGB(222, 196, 158) -- WorldBuilder REF.Pierre (remparts)
local GRES_SOMBRE = Color3.fromRGB(150, 128, 104)
local MUR_EPAISSEUR = 2.2 * 0.8 -- épaisseur du rempart en jeu (2,2 brut × échelle des bases)
-- Lot 24 : l'avant-corps dépasse le mur de 0,1 stud de chaque côté. Même épaisseur, même axe, même pierre : les deux
-- faces étaient confondues sur quatre studs et la nuit les rayait de hachures.
local AVANT_CORPS = MUR_EPAISSEUR + 0.2
local TITRE = 0.14 -- part de la hauteur occupée par le titre du tableau
-- les cases sont dessinées en pixels du tableau (810 × 570) : bandeau du nom, valeurs, puis niveau et prix
local PX = 60 -- pixels par stud
local BANDE, BAS, MARGE, ECART = 48, 72, 14, 12

local BOIS_CLAIR = Color3.fromRGB(138, 92, 52)
local FER = Color3.fromRGB(58, 56, 60)
local NOIR = Kit.NOIR
local VERT, ROUGE, OR = Kit.BOUTONS.vert, Kit.BOUTONS.rouge, Kit.BOUTONS.jaune -- face et lèvre

type Panneau = {
	id: string,
	gemme: BasePart,
	niveau: TextLabel,
	mots: { TextLabel }, -- valeur actuelle, chevron, valeur suivante
	large: number, -- place de cette ligne et du prix, en pixels du tableau
	largePrix: number,
	bouton: TextButton,
	levre: Frame, -- bas du bouton, plus sombre
	piece: ImageLabel,
	prix: TextLabel,
	n: number?,
	invite: ProximityPrompt?,
	haut: boolean, -- case de la rangée du haut (panneau à deux rangées)
	echelle: UIScale, -- effet d'achat
}
local panneaux: { Panneau } = {}
local dossier: Folder? = nil
local guis: Folder? = nil
local baseFaite: number? = nil

local function part(
	parent: Instance,
	nom: string,
	taille: Vector3,
	cf: CFrame,
	couleur: Color3,
	mat: Enum.Material,
	forme: Enum.PartType?
): Part
	local p = Instance.new("Part")
	p.Name = nom
	p.Anchored = true
	p.Size = taille
	p.CFrame = cf
	p.Color = couleur
	p.Material = mat
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if forme then
		p.Shape = forme
	end
	p.Parent = parent
	return p
end

-- arrondi en pixels du tableau ; `haut` : les deux coins du haut seulement (bandeau collé au bord)
local function coin(o: GuiObject, r: number, haut: boolean?)
	local c = Instance.new("UICorner") :: any -- arrondis par coin : plus récents que les types
	c.CornerRadius = UDim.new(0, r)
	if haut then
		c.BottomLeftRadius, c.BottomRightRadius = UDim.new(), UDim.new()
	end
	c.Parent = o
end

local function contour(o: GuiObject, epaisseur: number, couleur: Color3?, bord: boolean?)
	local s = Instance.new("UIStroke")
	s.Thickness = epaisseur
	s.Color = couleur or NOIR
	s.LineJoinMode = Enum.LineJoinMode.Round
	if bord then
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	end
	s.Parent = o
end

-- texte épais blanc (ou de couleur) à contour noir, ajusté à sa boîte
local function texte(parent: Instance, t: string, pos: UDim2, taille: UDim2, couleur: Color3, max: number): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = pos
	l.Size = taille
	l.Font = Enum.Font.FredokaOne
	l.Text = t
	l.TextColor3 = couleur
	l.TextScaled = true
	l.TextWrapped = true
	l.Parent = parent
	local c = Instance.new("UITextSizeConstraint")
	c.MaxTextSize = max
	c.Parent = l
	contour(l, 4)
	return l
end

-- mots d'une ligne (valeurs, prix) : une seule taille, la plus grande qui tienne dans la largeur
local function mot(parent: Instance, ordre: number, couleur: Color3): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.LayoutOrder = ordre
	l.Size = UDim2.new()
	l.AutomaticSize = Enum.AutomaticSize.XY
	l.Font = Enum.Font.FredokaOne
	l.Text = ""
	l.TextColor3 = couleur
	l.Parent = parent
	contour(l, 4)
	return l
end
local function ecrire(mots: { TextLabel }, textes: { string }, max: number, large: number)
	local change = false
	for i, m in mots do
		change = change or m.Text ~= (textes[i] or "")
	end
	if not change then
		return -- appelée à chaque gain d'argent
	end
	local total = 0
	for i, m in mots do
		local t = textes[i] or ""
		m.Text, m.Visible = t, t ~= ""
		if t ~= "" then
			total += TextService:GetTextSize(t, 100, m.Font, Vector2.new(1e4, 1e4)).X
		end
	end
	local taille = math.floor(math.min(max, 100 * (large - ECART * (#textes - 1)) / math.max(1, total)))
	for _, m in mots do
		m.TextSize = taille
	end
end
local function rangee(parent: Instance, ecart: number)
	local l = Instance.new("UIListLayout")
	l.FillDirection = Enum.FillDirection.Horizontal
	l.HorizontalAlignment = Enum.HorizontalAlignment.Center
	l.VerticalAlignment = Enum.VerticalAlignment.Center
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding = UDim.new(0, ecart)
	l.Parent = parent
end

-- Une case d'amélioration dans la surface du tableau
local function caseUi(surface: Frame, c: Case, achat: () -> ()): Panneau
	local couleur, blanc = Color3.fromHex(c.couleur), Color3.new(1, 1, 1)
	local l = math.floor((c.l - 0.024) * LARGEUR * PX)
	local h = math.floor((c.h * (1 - TITRE) - 0.02) * HAUTEUR * PX)
	local haute = c.h == 1 -- toute la hauteur du tableau : l'icône au-dessus des valeurs, sinon à leur gauche
	local cadre = Instance.new("Frame")
	cadre.Name = "Case_" .. c.id
	cadre.AnchorPoint = Vector2.new(0.5, 0.5)
	cadre.Position = UDim2.fromScale(c.x + c.l / 2, TITRE + (c.y + c.h / 2) * (1 - TITRE))
	cadre.Size = UDim2.fromOffset(l, h)
	-- 2026-12-18 nuit (retour ChatGPT V307) : fond ENTIÈREMENT de la couleur de l'amélioration (plus de case noire),
	-- dégradé clair en haut, plus soutenu en bas, épais contour noir façon dessin animé
	cadre.BackgroundColor3 = couleur
	cadre.Parent = surface
	coin(cadre, 20)
	contour(cadre, 7, NOIR, true)
	local degrade = Instance.new("UIGradient")
	degrade.Color = ColorSequence.new(couleur:Lerp(blanc, 0.3), couleur:Lerp(Color3.new(0, 0, 0), 0.22))
	degrade.Rotation = 90
	degrade.Parent = cadre
	local echelle = Instance.new("UIScale")
	echelle.Parent = cadre
	-- bandeau du nom, sur toute la largeur
	local bandeau = Instance.new("Frame")
	bandeau.Size = UDim2.new(1, 0, 0, BANDE)
	bandeau.BackgroundColor3 = couleur:Lerp(NOIR, 0.45)
	bandeau.Parent = cadre
	coin(bandeau, 20, true)
	texte(bandeau, c.nom, UDim2.fromScale(0.5, 0.5), UDim2.new(1, -2 * MARGE, 0.84, 0), blanc, 36)
	-- grosse icône illustrée. Kit.icone : icône V3 si son image existe, sinon V2 / icône d'origine (jamais vide)
	local milieu = h - BANDE - BAS
	local ti = if haute then 184 else 102
	Kit.icone(cadre, c.icone, 1, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = if haute
			then UDim2.new(0.5, 0, 0, BANDE + milieu * 0.35)
			else UDim2.fromOffset(MARGE + ti / 2, BANDE + milieu / 2 + 4),
		Size = UDim2.fromOffset(ti, ti),
	})
	-- valeur actuelle > suivante
	local large = if haute then l - 2 * MARGE else l - ti - 3 * MARGE
	local valeurs = Instance.new("Frame")
	valeurs.Name = "Valeurs"
	valeurs.BackgroundTransparency = 1
	valeurs.AnchorPoint = Vector2.new(0.5, 0.5)
	valeurs.Position = if haute
		then UDim2.new(0.5, 0, 0, BANDE + milieu * 0.82)
		else UDim2.fromOffset(l - MARGE - large / 2, BANDE + milieu / 2 + 4)
	valeurs.Size = UDim2.fromOffset(large, 90)
	valeurs.Parent = cadre
	rangee(valeurs, ECART)
	local mots = { mot(valeurs, 1, blanc), mot(valeurs, 2, Kit.OR), mot(valeurs, 3, Color3.fromRGB(255, 245, 120)) }
	-- niveau, puis bouton en relief avec le prix
	local lp = math.floor(l * 0.6)
	local ln = l - lp - 3 * MARGE
	local niveau =
		texte(cadre, "NIV. 0", UDim2.new(0, MARGE + ln / 2, 1, -MARGE - 27), UDim2.fromOffset(ln, 36), blanc, 34)
	local socle = Instance.new("Frame") -- lèvre du bouton (relief)
	socle.AnchorPoint = Vector2.new(1, 1)
	socle.Position = UDim2.new(1, -MARGE, 1, -MARGE)
	socle.Size = UDim2.fromOffset(lp, 54)
	socle.BackgroundColor3 = VERT[2]
	socle.Parent = cadre
	coin(socle, 14)
	contour(socle, 5, NOIR, true)
	local bouton = Instance.new("TextButton")
	bouton.Name = "Acheter"
	bouton.Text = ""
	bouton.AutoButtonColor = true
	bouton.Size = UDim2.new(1, 0, 1, -8)
	bouton.BackgroundColor3 = VERT[1]
	bouton.Parent = socle
	coin(bouton, 14)
	local contenu = Instance.new("Frame")
	contenu.BackgroundTransparency = 1
	contenu.Size = UDim2.fromScale(1, 1)
	contenu.Parent = bouton
	rangee(contenu, 8)
	local piece = Kit.icone(contenu, "coin", 1, { LayoutOrder = 1, Size = UDim2.fromOffset(38, 38) })
	local prix = mot(contenu, 2, blanc)
	bouton.Activated:Connect(achat)
	return {
		id = c.id,
		gemme = nil :: any,
		niveau = niveau,
		mots = mots,
		large = large,
		largePrix = lp - 2 * MARGE,
		bouton = bouton,
		levre = socle,
		piece = piece,
		prix = prix,
		n = nil,
		invite = nil,
		haut = c.h < 1 and c.y == 0,
		echelle = echelle,
	}
end

-- Structure 3D d'un grand panneau (modèle original). V319 : avant-corps crénelé du rempart (grès), niche, pilastres,
-- appui et linteau de pierre, tête de dragon en clé de voûte, ferrures, gemme. pied = repère au sol, -Z vers le joueur.
local function structure(parent: Instance, nom: string, pied: CFrame, couleur: Color3): (Model, BasePart, BasePart)
	local m = Instance.new("Model")
	m.Name = nom
	local demi = LARGEUR / 2
	-- V319 : avant-corps du rempart (le dos touche la face intérieure du mur, +Z local = vers le mur)
	local haut = PIED + HAUTEUR + 3.1 -- sommet du mur surélevé (au-dessus de la clé de voûte)
	local zMur = 0.5 + MUR_EPAISSEUR / 2 -- axe du rempart (la pose est à 0,5 stud de sa face intérieure)
	local larg = LARGEUR + 4.2
	part(
		m,
		"AvantCorps",
		Vector3.new(larg, haut, AVANT_CORPS),
		pied * CFrame.new(0, haut / 2, zMur),
		GRES,
		Enum.Material.Cobblestone
	)
	part(
		m,
		"Couronnement",
		Vector3.new(larg + 0.4, 0.45, MUR_EPAISSEUR + 0.5),
		pied * CFrame.new(0, haut + 0.2, zMur),
		GRES_SOMBRE,
		Enum.Material.Slate
	)
	for k = 0, 4 do -- merlons, comme le reste du rempart
		part(
			m,
			"Merlon",
			Vector3.new(1.3, 1, AVANT_CORPS),
			pied * CFrame.new(-larg / 2 + 0.65 + k * (larg - 1.3) / 4, haut + 0.9, zMur),
			GRES,
			Enum.Material.Cobblestone
		)
	end
	-- niche : fond de pierre sombre légèrement en retrait, qui fait ressortir le tableau. Lot 24 : juste derrière lui, devant
	-- le couronnement du rempart (à 0,26), qui traversait la niche
	part(
		m,
		"Niche",
		Vector3.new(LARGEUR + 1.2, HAUTEUR + 1.2, 0.3),
		pied * CFrame.new(0, PIED + HAUTEUR / 2, 0.33),
		GRES_SOMBRE,
		Enum.Material.Slate
	)
	-- appui (rebord sous le tableau) et linteau (au-dessus), pilastres à chapiteau de part et d'autre
	part(
		m,
		"Appui",
		Vector3.new(LARGEUR + 2.6, 0.5, 1.1),
		pied * CFrame.new(0, PIED - 0.25, 0),
		GRES_SOMBRE,
		Enum.Material.Slate
	)
	part(
		m,
		"Linteau",
		Vector3.new(LARGEUR + 2.6, 0.9, 1.1),
		pied * CFrame.new(0, PIED + HAUTEUR + 0.45, 0),
		GRES_SOMBRE,
		Enum.Material.Slate
	)
	for _, sx in { -1, 1 } do
		local x = sx * (demi + 1.0)
		part(
			m,
			"Pilastre",
			Vector3.new(1.3, PIED + HAUTEUR + 0.9, 1.0),
			pied * CFrame.new(x, (PIED + HAUTEUR + 0.9) / 2, 0.05),
			GRES,
			Enum.Material.Cobblestone
		)
		part(
			m,
			"Plinthe",
			Vector3.new(1.7, 0.6, 1.3),
			pied * CFrame.new(x, 0.3, 0.05),
			GRES_SOMBRE,
			Enum.Material.Slate
		)
		part(
			m,
			"Chapiteau",
			Vector3.new(1.8, 0.5, 1.4),
			pied * CFrame.new(x, PIED + HAUTEUR + 1.1, 0.05),
			GRES_SOMBRE,
			Enum.Material.Slate
		)
		-- lanterne magique à la couleur du panneau, sur le chapiteau
		local pommeau = part(
			m,
			"Pommeau",
			Vector3.new(0.9, 0.9, 0.9),
			pied * CFrame.new(x, PIED + HAUTEUR + 1.8, 0.05),
			Neon.pour(couleur), -- Lot 24 (F441) : l'orange du panneau sortait jaune citron, le violet rose
			Enum.Material.Neon,
			Enum.PartType.Ball
		)
		pommeau.CanCollide = false
	end
	local tableau = part(
		m,
		"Tableau",
		Vector3.new(LARGEUR, HAUTEUR, 0.35),
		pied * CFrame.new(0, PIED + HAUTEUR / 2, 0),
		BOIS_CLAIR,
		Enum.Material.WoodPlanks
	)
	for _, sy in { -1, 1 } do
		part(
			m,
			"Ferrure",
			Vector3.new(LARGEUR + 0.3, 0.22, 0.5),
			pied * CFrame.new(0, PIED + HAUTEUR / 2 + sy * (HAUTEUR / 2 + 0.06), 0),
			FER,
			Enum.Material.Metal
		)
	end
	local tete = part(
		m,
		"TeteDragon",
		Vector3.new(1.3, 1, 1.5),
		pied * CFrame.new(0, PIED + HAUTEUR + 1.45, -0.2), -- V319 : clé de voûte posée sur le linteau
		Color3.fromRGB(70, 66, 62),
		Enum.Material.Basalt
	)
	tete.CanCollide = false
	for _, sx in { -1, 1 } do
		local corne = part(
			m,
			"Corne",
			Vector3.new(0.25, 1, 0.25),
			tete.CFrame * CFrame.new(sx * 0.4, 0.7, 0.4) * CFrame.Angles(math.rad(-30), 0, sx * math.rad(-20)),
			Color3.fromRGB(230, 220, 190),
			Enum.Material.SmoothPlastic
		)
		corne.CanCollide = false
	end
	local gemme = part(
		m,
		"Gemme",
		Vector3.new(0.8, 0.8, 0.8),
		tete.CFrame * CFrame.new(0, 0.05, -0.8),
		Neon.pour(couleur),
		Enum.Material.Neon,
		Enum.PartType.Ball
	)
	gemme.CanCollide = false
	local lumiere = Instance.new("PointLight")
	lumiere.Color = couleur
	lumiere.Range = 12
	lumiere.Brightness = 1.4
	lumiere.Parent = gemme
	m.PrimaryPart = tableau
	m.Parent = parent
	return m, tableau, gemme
end

local function construire(baseIndex: number)
	if dossier then
		dossier:Destroy()
	end
	if guis then
		guis:Destroy()
	end
	table.clear(panneaux)
	local f = Instance.new("Folder")
	f.Name = "PanneauxAmeliorations"
	dossier = f
	local g = Instance.new("Folder")
	g.Name = "PanneauxAmeliorations"
	g.Parent = lp:WaitForChild("PlayerGui")
	guis = g
	local origine = Layout.Bases[baseIndex]
	for k, def in PANNEAUX do
		local pose = POSES[k]
		local pied = origine * CFrame.lookAt(pose.centre, Vector3.new(pose.vers.X, 0, pose.vers.Z))
		local couleur = Color3.fromHex(def.couleur)
		local _, tableau, gemme = structure(f, "Panneau_" .. def.nom, pied, couleur)
		local sg = Instance.new("SurfaceGui")
		sg.Name = "Panneau_" .. def.nom
		sg.Adornee = tableau
		sg.Face = Enum.NormalId.Front
		sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = PX
		sg.LightInfluence = 0
		sg.Brightness = 1.15
		sg.MaxDistance = 200 -- Lot 25 : 110 ; en vol au-dessus de sa base, le joueur voyait deux planches nues
		sg.ResetOnSpawn = false
		sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		sg.Parent = guis
		local surface = Instance.new("Frame")
		surface.Size = UDim2.fromScale(1, 1)
		surface.BackgroundColor3 = Kit.FOND -- la nuit des fenêtres du jeu
		surface.Parent = sg
		coin(surface, 17)
		contour(surface, 12, NOIR, true)
		local titre = Instance.new("Frame")
		titre.Size = UDim2.fromScale(1, TITRE - 0.012) -- bandeau sur toute la largeur, comme une fenêtre
		titre.BackgroundColor3 = couleur
		titre.Parent = surface
		coin(titre, 17, true)
		texte(titre, def.nom, UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.95, 0.9), Color3.new(1, 1, 1), 90)
		local brille = Instance.new("ParticleEmitter")
		brille.Enabled = false
		brille.Color = ColorSequence.new(couleur)
		brille.LightEmission = 1
		brille.Size = NumberSequence.new(0.7, 0)
		brille.Lifetime = NumberRange.new(0.5, 1)
		brille.Speed = NumberRange.new(8, 14)
		brille.SpreadAngle = Vector2.new(180, 180)
		brille.Parent = gemme
		for _, c in def.cases do
			local id = c.id
			local function acheter()
				Net.event("BuyUpgrade"):FireServer(id, 1)
			end
			local p = caseUi(surface, c, acheter)
			p.gemme = gemme
			-- invite de la case (clavier E / manette X), placée sur la case
			local a = Instance.new("Attachment")
			a.Name = "Invite_" .. id
			local cx = (c.x + c.l / 2 - 0.5) * LARGEUR
			local cy = (0.5 - (TITRE + (c.y + c.h / 2) * (1 - TITRE))) * HAUTEUR
			a.Position = Vector3.new(-cx, cy, -0.3)
			a.Parent = tableau
			local invite = Instance.new("ProximityPrompt")
			invite.Name = "Ameliorer"
			invite.ActionText = "Améliorer"
			invite.ObjectText = c.nom
			invite.HoldDuration = 0.3
			-- audit F180 : avec une seule touche, l'invite la plus proche gagnait toujours, donc la rangée du bas :
			-- Habitats et Valeur des orbes ne s'achetaient ni au clavier ni à la manette
			invite.KeyboardKeyCode = if p.haut then Enum.KeyCode.R else Enum.KeyCode.E
			invite.GamepadKeyCode = if p.haut then Enum.KeyCode.ButtonY else Enum.KeyCode.ButtonX
			invite.MaxActivationDistance = 9
			invite.RequiresLineOfSight = false
			invite.Parent = a
			invite.Triggered:Connect(acheter)
			p.invite = invite
			table.insert(panneaux, p)
		end
	end
	f.Parent = Workspace
	baseFaite = baseIndex
end

local function rafraichir(s: { [string]: any })
	for _, p in panneaux do
		local n, max = Donnees.amelioration(s, p.id)
		p.niveau.Text = "NIV. " .. n
		if p.invite then -- rien à acheter au maximum ; au doigt, la case du haut se touche et reste lisible
			p.invite.Enabled = n < max and not (p.haut and Appareil.tactile())
		end
		local vaut = Donnees.valeurAmelioration(p.id, n)
		p.piece.Visible = n < max
		if n >= max then
			ecrire(p.mots, { vaut }, 72, p.large)
			ecrire({ p.prix }, { "MAXIMUM" }, 36, p.largePrix)
			p.bouton.BackgroundColor3, p.levre.BackgroundColor3 = OR[1], OR[2]
			p.bouton.AutoButtonColor = false
		else
			local _, cout = Donnees.achats(s, p.id, 1)
			local riche = cout <= (s.money or 0)
			-- chevron : la police n'affiche pas ➜
			ecrire(p.mots, { vaut, ">", Donnees.valeurAmelioration(p.id, n + 1) }, 72, p.large)
			ecrire({ p.prix }, { Donnees.fmt(cout) }, 36, p.largePrix - 46)
			local c = if riche then VERT else ROUGE
			p.bouton.BackgroundColor3, p.levre.BackgroundColor3 = c[1], c[2]
			p.bouton.AutoButtonColor = true
		end
		if p.n ~= nil and n > p.n then -- confirmé par le serveur : effet et son d'achat
			local em = p.gemme:FindFirstChildWhichIsA("ParticleEmitter")
			if em then
				em:Emit(30)
			end
			p.echelle.Scale = 0.9
			TweenService
				:Create(p.echelle, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
				:Play()
			Kit.son("enclume")
		end
		p.n = n
	end
end

function Pupitres.start()
	State.Changed.Event:Connect(function(s)
		if not s or not s.baseIndex or not Layout.Bases[s.baseIndex] then
			return
		end
		if baseFaite ~= s.baseIndex then
			construire(s.baseIndex)
		end
		rafraichir(s)
	end)
	if State.Current then
		State.Changed:Fire(State.Current)
	end
end

return Pupitres
