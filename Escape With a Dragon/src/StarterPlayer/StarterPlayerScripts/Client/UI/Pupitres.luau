--!strict
-- Panneaux physiques d'amélioration (corrections du propriétaire après son essai de la V296, 2026-12-18) :
-- « de véritables panneaux physiques d'amélioration […] pas simplement un pupitre qui ouvre un menu. Les améliorations
-- doivent être directement visibles et achetables sur les panneaux : grandes icônes, couleurs vives, textes épais avec
-- contours noirs, valeur actuelle → prochaine valeur et prix. Adapte le design à notre univers médiéval draconique. »
--
-- Un grand tableau de bois par amélioration EXISTANTE (aucune amélioration ni valeur nouvelle), disposés en hémicycle
-- dans SA base (construits côté client) : poteaux de chêne, fronton à tête de dragon, gemme de la couleur de
-- l'amélioration, et un affichage lisible de loin (bannière, grande icône, niveau, valeur actuelle → suivante, prix).
--  * Bouton ACHETER sur le panneau (clic / toucher) et invite « Améliorer » (maintien 0,35 s, E / bouton X) ->
--    BuyUpgrade(id, 1) : même intention que le menu, le serveur recalcule prix, maximum et argent (aucune nouvelle remote).
--  * Invite « Détails » (F / bouton Y) -> écran « La forge » (×5, ×10, Max).
--  * Effet et son seulement quand le serveur confirme le nouveau niveau.
-- La Force n'a pas de panneau : elle se gagne gratuitement à la station d'entraînement (Upgrades.Strength.Entrainement).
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

local Pupitres = {}
local lp = Players.LocalPlayer

-- id, icône, nom (2 lignes au plus), couleur vive de la bannière
local LISTE = {
	{ "OrbSellValue", "orb", "VALEUR DES ORBES", "1fa2ff" },
	{ "LizardHarvestSpeed", "speedLizard", "VITESSE DES LÉZARDS", "12c47a" },
	{ "LizardSlots", "lizard", "LÉZARDS ACTIFS", "7ed321" },
	{ "ProductionSlots", "production", "DRAGONS PRODUCTEURS", "ff5a36" },
	{ "Speed", "speedPlayer", "VITESSE DU JOUEUR", "ffb400" },
	{ "RollLuck", "chance", "CHANCE DE ROLL", "b44dff" },
	{ "RollSlots", "roll", "STATIONS DE ROLL", "ff3d8b" },
}

-- PROVISOIRE (réglé en jeu le 2026-12-18 dans les bases compactes) : hémicycle de panneaux DEVANT l'entrée, à droite
-- de l'allée, en miroir de la station de Force (à gauche) : la cour intérieure reste aux lézards, aux vols et à l'accueil.
-- Zone vérifiée libre dans les 4 bases (relevé de cases libres en jeu). Repère LOCAL de base (positions réduites).
local ARC = {
	centre = Vector3.new(27, 0, -61), -- centre de l'hémicycle (au sol) ; le joueur s'y tient et voit tout
	rayon = 13.5,
	ouverture = Vector3.new(-1, 0, 0), -- ouvert vers l'allée d'entrée
	etendue = math.rad(180), -- angle couvert par les 7 panneaux
}
local LARGEUR, HAUTEUR = 5.4, 6.8 -- tableau (studs) ; agrandi le 2026-12-18 après essai à l écran
local PIED = 1.4 -- hauteur du bas du tableau au-dessus du sol

local BOIS = Color3.fromRGB(92, 58, 34)
local BOIS_CLAIR = Color3.fromRGB(138, 92, 52)
local FER = Color3.fromRGB(58, 56, 60)
local PIERRE = Color3.fromRGB(128, 120, 110)
local NOIR = Color3.new(0, 0, 0)
local VERT = Color3.fromRGB(70, 220, 70)
local ROUGE = Color3.fromRGB(230, 60, 50)
local OR = Color3.fromRGB(255, 205, 40)

type Panneau = {
	id: string,
	modele: Model,
	gemme: BasePart,
	niveau: TextLabel,
	avant: TextLabel,
	apres: TextLabel,
	fleche: TextLabel,
	bouton: TextButton,
	prix: TextLabel,
	n: number?,
	cadre: Frame,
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

-- Affichage d'un panneau (SurfaceGui dans le PlayerGui, rattaché au tableau : le bouton est cliquable et tactile)
local function affichage(tableau: BasePart, x: { any }, achat: () -> ()): Panneau
	local couleur = Color3.fromHex(x[4])
	local sg = Instance.new("SurfaceGui")
	sg.Name = "Panneau_" .. x[1]
	sg.Adornee = tableau
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 70
	sg.LightInfluence = 0
	sg.Brightness = 1.15
	sg.MaxDistance = 90
	sg.ResetOnSpawn = false
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.Parent = guis
	-- fond : bois peint sombre, bordure épaisse de la couleur de l'amélioration
	local cadre = Instance.new("Frame")
	cadre.Name = "Cadre"
	cadre.Size = UDim2.fromScale(1, 1)
	cadre.BackgroundColor3 = Color3.fromRGB(40, 26, 18)
	cadre.Parent = sg
	coin(cadre, 0.06)
	contour(cadre, 10, couleur, true)
	local degrade = Instance.new("UIGradient")
	degrade.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(150, 130, 120))
	degrade.Rotation = 90
	degrade.Parent = cadre
	-- bannière de titre
	local banniere = Instance.new("Frame")
	banniere.Name = "Banniere"
	banniere.AnchorPoint = Vector2.new(0.5, 0)
	banniere.Position = UDim2.fromScale(0.5, 0.035)
	banniere.Size = UDim2.fromScale(0.9, 0.17)
	banniere.BackgroundColor3 = couleur
	banniere.Parent = cadre
	coin(banniere, 0.25)
	contour(banniere, 4, NOIR, true)
	local brillant = Instance.new("UIGradient")
	brillant.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(190, 190, 190))
	brillant.Rotation = 90
	brillant.Parent = banniere
	texte(banniere, x[3], UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.94, 0.9), Color3.new(1, 1, 1), 46)
	-- grande icône sur un médaillon
	local medaillon = Instance.new("Frame")
	medaillon.AnchorPoint = Vector2.new(0.5, 0.5)
	medaillon.Position = UDim2.fromScale(0.5, 0.39)
	medaillon.Size = UDim2.fromScale(0.5, 0.29)
	medaillon.SizeConstraint = Enum.SizeConstraint.RelativeXY
	medaillon.BackgroundColor3 = Color3.fromRGB(255, 240, 200)
	medaillon.BackgroundTransparency = 0.82
	medaillon.Parent = cadre
	coin(medaillon, 0.5)
	local icone = Instance.new("ImageLabel")
	icone.BackgroundTransparency = 1
	icone.Image = Kit.iconeV3(x[2]) or ""
	icone.AnchorPoint = Vector2.new(0.5, 0.5)
	icone.Position = UDim2.fromScale(0.5, 0.5)
	icone.Size = UDim2.fromScale(1.15, 1.15)
	icone.ScaleType = Enum.ScaleType.Fit
	icone.Parent = medaillon
	-- niveau (pastille)
	local pastille = Instance.new("Frame")
	pastille.AnchorPoint = Vector2.new(0.5, 0.5)
	pastille.Position = UDim2.fromScale(0.8, 0.27)
	pastille.Size = UDim2.fromScale(0.3, 0.085)
	pastille.BackgroundColor3 = Color3.fromRGB(30, 20, 14)
	pastille.Parent = cadre
	coin(pastille, 0.5)
	contour(pastille, 3, couleur, true)
	local niveau = texte(pastille, "NIV. 0", UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.9, 0.85), OR, 30)
	-- valeur actuelle -> prochaine
	local ligne = Instance.new("Frame")
	ligne.BackgroundTransparency = 1
	ligne.AnchorPoint = Vector2.new(0.5, 0.5)
	ligne.Position = UDim2.fromScale(0.5, 0.64)
	ligne.Size = UDim2.fromScale(0.96, 0.17)
	ligne.Parent = cadre
	local avant = texte(ligne, "", UDim2.fromScale(0.215, 0.5), UDim2.fromScale(0.43, 1), Color3.new(1, 1, 1), 80)
	local fleche = texte(ligne, ">", UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.14, 0.9), OR, 80)
	local apres = texte(ligne, "", UDim2.fromScale(0.785, 0.5), UDim2.fromScale(0.43, 1), VERT, 80)
	-- bouton ACHETER + prix
	local bouton = Instance.new("TextButton")
	bouton.Name = "Acheter"
	bouton.Text = ""
	bouton.AutoButtonColor = true
	bouton.AnchorPoint = Vector2.new(0.5, 0.5)
	bouton.Position = UDim2.fromScale(0.5, 0.85)
	bouton.Size = UDim2.fromScale(0.88, 0.2)
	bouton.BackgroundColor3 = VERT
	bouton.Parent = cadre
	coin(bouton, 0.3)
	contour(bouton, 5, NOIR, true)
	local reflet = Instance.new("UIGradient")
	reflet.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(170, 170, 170))
	reflet.Rotation = 90
	reflet.Parent = bouton
	local piece = Instance.new("ImageLabel")
	piece.BackgroundTransparency = 1
	piece.Image = Kit.iconeV3("coin") or ""
	piece.AnchorPoint = Vector2.new(0, 0.5)
	piece.Position = UDim2.fromScale(0.04, 0.5)
	piece.Size = UDim2.fromScale(0.24, 0.8)
	piece.ScaleType = Enum.ScaleType.Fit
	piece.Parent = bouton
	local prix = texte(bouton, "", UDim2.fromScale(0.62, 0.5), UDim2.fromScale(0.7, 0.86), Color3.new(1, 1, 1), 80)
	bouton.Activated:Connect(achat)
	return {
		id = x[1],
		modele = nil :: any,
		gemme = nil :: any,
		niveau = niveau,
		avant = avant,
		apres = apres,
		fleche = fleche,
		bouton = bouton,
		prix = prix,
		n = nil,
		cadre = cadre,
	}
end

-- Structure 3D d'un panneau (pièces Roblox, modèle original) : socle de pierre, deux poteaux de chêne, fronton à tête
-- de dragon, cornières de fer, gemme lumineuse. pied = repère au sol, -Z tourné vers le joueur.
local function structure(parent: Instance, nom: string, pied: CFrame, couleur: Color3): (Model, BasePart, BasePart)
	local m = Instance.new("Model")
	m.Name = nom
	local demi = LARGEUR / 2
	part(m, "Socle", Vector3.new(LARGEUR + 1.2, 0.5, 1.6), pied * CFrame.new(0, 0.25, 0), PIERRE, Enum.Material.Slate)
	for _, sx in { -1, 1 } do
		part(
			m,
			"Poteau",
			Vector3.new(0.55, PIED + HAUTEUR + 1.4, 0.55),
			pied * CFrame.new(sx * (demi + 0.3), (PIED + HAUTEUR + 1.4) / 2, 0.1),
			BOIS,
			Enum.Material.Wood
		)
		local pommeau = part(
			m,
			"Pommeau",
			Vector3.new(0.75, 0.75, 0.75),
			pied * CFrame.new(sx * (demi + 0.3), PIED + HAUTEUR + 1.7, 0.1),
			couleur,
			Enum.Material.Neon,
			Enum.PartType.Ball
		)
		pommeau.CanCollide = false
	end
	local tableau = part(
		m,
		"Tableau",
		Vector3.new(LARGEUR, HAUTEUR, 0.3),
		pied * CFrame.new(0, PIED + HAUTEUR / 2, 0),
		BOIS_CLAIR,
		Enum.Material.WoodPlanks
	)
	-- cadre de fer
	for _, sy in { -1, 1 } do
		part(
			m,
			"Ferrure",
			Vector3.new(LARGEUR + 0.2, 0.18, 0.42),
			pied * CFrame.new(0, PIED + HAUTEUR / 2 + sy * (HAUTEUR / 2 + 0.05), 0),
			FER,
			Enum.Material.Metal
		)
	end
	-- fronton : poutre, toiture à deux pans et tête de dragon sculptée
	part(
		m,
		"Fronton",
		Vector3.new(LARGEUR + 1.4, 0.45, 0.9),
		pied * CFrame.new(0, PIED + HAUTEUR + 0.45, 0.1),
		BOIS,
		Enum.Material.Wood
	)
	for _, sx in { -1, 1 } do
		local pan = Instance.new("WedgePart")
		pan.Name = "Toit"
		pan.Anchored = true
		pan.Size = Vector3.new(1.2, 0.9, (LARGEUR + 1.6) / 2)
		pan.CFrame = pied
			* CFrame.new(sx * (LARGEUR + 1.6) / 4, PIED + HAUTEUR + 1.1, 0.1)
			* CFrame.Angles(0, sx * math.pi / 2, 0)
		pan.Color = Color3.fromRGB(120, 40, 36)
		pan.Material = Enum.Material.Slate
		pan.Parent = m
	end
	local tete = part(
		m,
		"TeteDragon",
		Vector3.new(0.9, 0.7, 1.1),
		pied * CFrame.new(0, PIED + HAUTEUR + 1.75, -0.2),
		Color3.fromRGB(70, 66, 62),
		Enum.Material.Basalt
	)
	tete.CanCollide = false
	local museau = Instance.new("WedgePart")
	museau.Name = "Museau"
	museau.Anchored = true
	museau.CanCollide = false
	museau.Size = Vector3.new(0.7, 0.45, 0.8)
	museau.CFrame = tete.CFrame * CFrame.new(0, -0.1, -0.9) * CFrame.Angles(0, math.pi, 0)
	museau.Color = tete.Color
	museau.Material = Enum.Material.Basalt
	museau.Parent = m
	for _, sx in { -1, 1 } do
		local corne = part(
			m,
			"Corne",
			Vector3.new(0.18, 0.7, 0.18),
			tete.CFrame * CFrame.new(sx * 0.3, 0.5, 0.3) * CFrame.Angles(math.rad(-30), 0, sx * math.rad(-20)),
			Color3.fromRGB(230, 220, 190),
			Enum.Material.SmoothPlastic
		)
		corne.CanCollide = false
	end
	local gemme = part(
		m,
		"Gemme",
		Vector3.new(0.6, 0.6, 0.6),
		tete.CFrame * CFrame.new(0, 0.05, -0.56),
		couleur,
		Enum.Material.Neon,
		Enum.PartType.Ball
	)
	gemme.CanCollide = false
	local lumiere = Instance.new("PointLight")
	lumiere.Color = couleur
	lumiere.Range = 7
	lumiere.Brightness = 1.2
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
	local ouv = ARC.ouverture.Unit
	local a0 = math.atan2(ouv.Z, ouv.X)
	for i, x in LISTE do
		local id = x[1]
		-- hémicycle : le panneau i est sur l'arc, opposé à l'ouverture, face tournée vers le centre
		local t = if #LISTE > 1 then (i - 1) / (#LISTE - 1) else 0.5
		local a = a0 + math.pi + (t - 0.5) * ARC.etendue
		local pos = ARC.centre + Vector3.new(math.cos(a), 0, math.sin(a)) * ARC.rayon
		local pied = origine * CFrame.lookAt(pos, Vector3.new(ARC.centre.X, 0, ARC.centre.Z))
		local couleur = Color3.fromHex(x[4])
		local modele, tableau, gemme = structure(f, "Panneau_" .. id, pied, couleur)
		local function acheter()
			Net.event("BuyUpgrade"):FireServer(id, 1)
		end
		local p = affichage(tableau, x, acheter)
		p.modele, p.gemme = modele, gemme
		-- invites : acheter (maintien, clavier et manette) et détails (la forge : ×5, ×10, Max)
		local invite = Instance.new("ProximityPrompt")
		invite.Name = "Ameliorer"
		invite.ActionText = "Améliorer"
		invite.ObjectText = x[3]
		invite.HoldDuration = 0.35
		invite.KeyboardKeyCode = Enum.KeyCode.E
		invite.GamepadKeyCode = Enum.KeyCode.ButtonX
		invite.MaxActivationDistance = 8
		invite.RequiresLineOfSight = false
		invite.UIOffset = Vector2.new(0, 40)
		invite.Parent = tableau
		invite.Triggered:Connect(acheter)
		local details = Instance.new("ProximityPrompt")
		details.Name = "Details"
		details.ActionText = "Détails (×5, ×10, Max)"
		details.ObjectText = ""
		details.KeyboardKeyCode = Enum.KeyCode.F
		details.GamepadKeyCode = Enum.KeyCode.ButtonY
		details.MaxActivationDistance = 8
		details.RequiresLineOfSight = false
		details.UIOffset = Vector2.new(0, -40)
		details.Parent = tableau
		details.Triggered:Connect(function()
			local Hud = require(UI.Hud) :: any
			Hud.open("Ameliorations")
		end)
		local brille = Instance.new("ParticleEmitter")
		brille.Enabled = false
		brille.Color = ColorSequence.new(couleur)
		brille.LightEmission = 1
		brille.Size = NumberSequence.new(0.6, 0)
		brille.Lifetime = NumberRange.new(0.5, 1)
		brille.Speed = NumberRange.new(7, 12)
		brille.SpreadAngle = Vector2.new(180, 180)
		brille.Parent = gemme
		table.insert(panneaux, p)
	end
	f.Parent = Workspace
	baseFaite = baseIndex
end

local function rafraichir(s: { [string]: any })
	for _, p in panneaux do
		local n, max = Donnees.amelioration(s, p.id)
		p.niveau.Text = "NIV. " .. n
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
			p.fleche.Text = ">" -- chevron : la police n affiche pas ➜
			p.apres.Text = Donnees.valeurAmelioration(p.id, n + 1)
			p.prix.Text = Donnees.fmt(cout)
			p.bouton.BackgroundColor3 = if riche then VERT else ROUGE
			p.bouton.AutoButtonColor = true
		end
		if p.n ~= nil and n > p.n then -- confirmé par le serveur : effet d'achat
			local em = p.gemme:FindFirstChildWhichIsA("ParticleEmitter")
			if em then
				em:Emit(30)
			end
			p.cadre.Size = UDim2.fromScale(0.92, 0.92)
			p.cadre.Position = UDim2.fromScale(0.04, 0.04)
			TweenService:Create(
				p.cadre,
				TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
				{ Size = UDim2.fromScale(1, 1), Position = UDim2.fromScale(0, 0) }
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
