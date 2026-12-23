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
-- (+Z local). Le dos du cadre touche le mur. x = ±18 : entre le pilier de la porte (±8,6) et les arbres d'angle.
local MUR_Z = -31.84 + 0.5
local POSES = {
	{ centre = Vector3.new(-18, 0, MUR_Z), vers = Vector3.new(-18, 0, 0) },
	{ centre = Vector3.new(18, 0, MUR_Z), vers = Vector3.new(18, 0, 0) },
}
local LARGEUR, HAUTEUR = 13.5, 9.5 -- tableau (studs) — V318 : 10,5 -> 9,5 (mural)
local PIED = 0.9 -- hauteur du bas du tableau au-dessus du sol (V319 : 1,4 -> 0,9, posé sur l'appui de pierre)
-- V319 (2026-12-19, retour ChatGPT sur la V318) : chaque panneau est serti dans un AVANT-CORPS du rempart avant (même
-- grès, même épaisseur que le mur : Layout / WorldBuilder.buildBaseV312), crénelé, avec pilastres, appui et linteau
-- de pierre ; la tête de dragon sert de clé de voûte. Les deux avant-corps encadrent la porte sans gêner l'entrée.
local GRES = Color3.fromRGB(222, 196, 158) -- WorldBuilder REF.Pierre (remparts)
local GRES_SOMBRE = Color3.fromRGB(150, 128, 104)
local MUR_EPAISSEUR = 2.2 * 0.8 -- épaisseur du rempart en jeu (2,2 brut × échelle des bases)
local TITRE = 0.14 -- part de la hauteur occupée par le titre du tableau

local BOIS_CLAIR = Color3.fromRGB(138, 92, 52)
local FER = Color3.fromRGB(58, 56, 60)
local NOIR = Color3.new(0, 0, 0)
local VERT = Color3.fromRGB(70, 220, 70)
local ROUGE = Color3.fromRGB(230, 60, 50)
local OR = Color3.fromRGB(255, 205, 40)

type Panneau = {
	id: string,
	gemme: BasePart,
	niveau: TextLabel,
	avant: TextLabel,
	apres: TextLabel,
	fleche: TextLabel,
	bouton: TextButton,
	prix: TextLabel,
	n: number?,
	invite: ProximityPrompt?,
	haut: boolean, -- case de la rangée du haut (panneau à deux rangées)
	cadre: Frame,
	pos: UDim2, -- place et taille au repos : relues pendant l'animation d'achat, elles grossissaient à chaque achat rapide
	taille: UDim2,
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

local function coin(o: GuiObject, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(r, 0)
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

-- Une case d'amélioration dans la surface du tableau
local function caseUi(surface: Frame, c: Case, achat: () -> ()): Panneau
	local couleur = Color3.fromHex(c.couleur)
	local cadre = Instance.new("Frame")
	cadre.Name = "Case_" .. c.id
	cadre.Position = UDim2.fromScale(c.x + 0.012, TITRE + c.y * (1 - TITRE) + 0.01)
	cadre.Size = UDim2.fromScale(c.l - 0.024, c.h * (1 - TITRE) - 0.02)
	-- 2026-12-18 nuit (retour ChatGPT V307) : fond ENTIÈREMENT de la couleur de l'amélioration (plus de case noire),
	-- dégradé clair en haut, plus soutenu en bas, épais contour noir façon dessin animé
	cadre.BackgroundColor3 = couleur
	cadre.Parent = surface
	coin(cadre, 0.08)
	contour(cadre, 7, NOIR, true)
	local degrade = Instance.new("UIGradient")
	degrade.Color = ColorSequence.new(couleur:Lerp(Color3.new(1, 1, 1), 0.3), couleur:Lerp(Color3.new(0, 0, 0), 0.22))
	degrade.Rotation = 90
	degrade.Parent = cadre
	-- bannière de titre de la couleur de l'amélioration
	local banniere = Instance.new("Frame")
	banniere.AnchorPoint = Vector2.new(0.5, 0)
	banniere.Position = UDim2.fromScale(0.5, 0.04)
	banniere.Size = UDim2.fromScale(0.94, 0.2)
	banniere.BackgroundColor3 = couleur:Lerp(Color3.new(0, 0, 0), 0.35)
	banniere.Parent = cadre
	coin(banniere, 0.3)
	contour(banniere, 4, NOIR, true)
	texte(banniere, c.nom, UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.95, 0.9), Color3.new(1, 1, 1), 60)
	-- grosse icône illustrée à gauche, niveau en dessous
	-- Kit.icone : icône V3 si son image existe, sinon V2 / icône d'origine (le panneau n'est jamais vide)
	local icone = Kit.icone(cadre, c.icone, 10, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.2, 0.47),
		Size = UDim2.fromScale(0.4, 0.46),
	})
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.Parent = icone
	local niveau =
		texte(cadre, "NIV. 0", UDim2.fromScale(0.19, 0.79), UDim2.fromScale(0.32, 0.12), Color3.new(1, 1, 1), 60)
	-- valeur actuelle > suivante
	local avant = texte(cadre, "", UDim2.fromScale(0.53, 0.46), UDim2.fromScale(0.3, 0.32), Color3.new(1, 1, 1), 150)
	local fleche = texte(cadre, ">", UDim2.fromScale(0.71, 0.46), UDim2.fromScale(0.08, 0.26), OR, 140)
	local apres =
		texte(cadre, "", UDim2.fromScale(0.87, 0.46), UDim2.fromScale(0.26, 0.32), Color3.fromRGB(255, 245, 120), 150)
	-- bouton en relief + prix
	local socle = Instance.new("Frame") -- ombre portée sous le bouton (relief)
	socle.AnchorPoint = Vector2.new(0.5, 0.5)
	socle.Position = UDim2.fromScale(0.67, 0.87)
	socle.Size = UDim2.fromScale(0.6, 0.2)
	socle.BackgroundColor3 = Color3.fromRGB(20, 60, 20)
	socle.Parent = cadre
	coin(socle, 0.35)
	local bouton = Instance.new("TextButton")
	bouton.Name = "Acheter"
	bouton.Text = ""
	bouton.AutoButtonColor = true
	bouton.AnchorPoint = Vector2.new(0.5, 0.5)
	bouton.Position = UDim2.fromScale(0.67, 0.84)
	bouton.Size = UDim2.fromScale(0.6, 0.2)
	bouton.BackgroundColor3 = VERT
	bouton.Parent = cadre
	coin(bouton, 0.35)
	contour(bouton, 5, NOIR, true)
	local reflet = Instance.new("UIGradient")
	reflet.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(150, 150, 150))
	reflet.Rotation = 90
	reflet.Parent = bouton
	local piece = Instance.new("ImageLabel")
	piece.BackgroundTransparency = 1
	piece.Image = Kit.iconeV3("coin") or ""
	piece.AnchorPoint = Vector2.new(0, 0.5)
	piece.Position = UDim2.fromScale(0.03, 0.5)
	piece.Size = UDim2.fromScale(0.22, 0.85)
	piece.ScaleType = Enum.ScaleType.Fit
	piece.Parent = bouton
	local prix = texte(bouton, "", UDim2.fromScale(0.6, 0.5), UDim2.fromScale(0.74, 0.86), Color3.new(1, 1, 1), 90)
	bouton.Activated:Connect(achat)
	return {
		id = c.id,
		gemme = nil :: any,
		niveau = niveau,
		avant = avant,
		apres = apres,
		fleche = fleche,
		bouton = bouton,
		prix = prix,
		n = nil,
		invite = nil,
		haut = c.h < 1 and c.y == 0,
		cadre = cadre,
		pos = cadre.Position,
		taille = cadre.Size,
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
		Vector3.new(larg, haut, MUR_EPAISSEUR),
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
			Vector3.new(1.3, 1, MUR_EPAISSEUR),
			pied * CFrame.new(-larg / 2 + 0.65 + k * (larg - 1.3) / 4, haut + 0.9, zMur),
			GRES,
			Enum.Material.Cobblestone
		)
	end
	-- niche : fond de pierre sombre légèrement en retrait, qui fait ressortir le tableau
	part(
		m,
		"Niche",
		Vector3.new(LARGEUR + 1.2, HAUTEUR + 1.2, 0.2),
		pied * CFrame.new(0, PIED + HAUTEUR / 2, 0.42),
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
			couleur,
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
		couleur,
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
		sg.PixelsPerStud = 60
		sg.LightInfluence = 0
		sg.Brightness = 1.15
		sg.MaxDistance = 110
		sg.ResetOnSpawn = false
		sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		sg.Parent = guis
		local surface = Instance.new("Frame")
		surface.Size = UDim2.fromScale(1, 1)
		surface.BackgroundColor3 = Color3.fromRGB(122, 80, 46) -- bois clair (plus de fond noir)
		surface.Parent = sg
		coin(surface, 0.03)
		contour(surface, 12, couleur, true)
		local titre = Instance.new("Frame")
		titre.AnchorPoint = Vector2.new(0.5, 0)
		titre.Position = UDim2.fromScale(0.5, 0.012)
		titre.Size = UDim2.fromScale(0.6, TITRE - 0.024)
		titre.BackgroundColor3 = couleur
		titre.Parent = surface
		coin(titre, 0.3)
		contour(titre, 5, NOIR, true)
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
		if n >= max then
			p.avant.Text = Donnees.valeurAmelioration(p.id, n)
			p.fleche.Text = ""
			p.apres.Text = ""
			p.prix.Text = "MAXIMUM"
			p.bouton.BackgroundColor3 = OR
			p.bouton.AutoButtonColor = false
		else
			local _, cout = Donnees.achats(s, p.id, 1)
			local riche = cout <= (s.money or 0)
			p.avant.Text = Donnees.valeurAmelioration(p.id, n)
			p.fleche.Text = ">" -- chevron : la police n'affiche pas ➜
			p.apres.Text = Donnees.valeurAmelioration(p.id, n + 1)
			p.prix.Text = Donnees.fmt(cout)
			p.bouton.BackgroundColor3 = if riche then VERT else ROUGE
			p.bouton.AutoButtonColor = true
		end
		if p.n ~= nil and n > p.n then -- confirmé par le serveur : effet et son d'achat
			local em = p.gemme:FindFirstChildWhichIsA("ParticleEmitter")
			if em then
				em:Emit(30)
			end
			local pos, taille = p.pos, p.taille
			p.cadre.Size = UDim2.new(taille.X.Scale * 0.9, 0, taille.Y.Scale * 0.9, 0)
			p.cadre.Position = UDim2.new(pos.X.Scale + taille.X.Scale * 0.05, 0, pos.Y.Scale + taille.Y.Scale * 0.05, 0)
			TweenService:Create(
				p.cadre,
				TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ Size = taille, Position = pos }
			):Play()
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
