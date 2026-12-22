--!strict
-- V324 (brief §9) : fenêtre des cadeaux quotidiens. S'ouvre SEULE à la connexion quand un cadeau attend, et
-- seulement APRÈS l'introduction (jamais par-dessus le premier œuf). 7 cartes, la carte du jour brille ; « Récupérer »
-- envoie Cadeau("reclamer") : c'est le SERVEUR qui vérifie le jour et paie (CadeauxService). Testé en jeu (V324).

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage:WaitForChild("Shared")
local Appareil = require(Shared.Util.Appareil)
local Net = require(Shared.Net)
local CFG = require(Shared.Config.Cadeaux)
local Cadeaux = require(Shared.Logic.Cadeaux)
local State = require(script.Parent.State)
local Hud = require(script.Parent.Parent.UI.Hud)
local Kit = require(script.Parent.Parent.UI.Kit)

local CadeauxFx = {}

local lp = Players.LocalPlayer
local OR = Color3.fromRGB(255, 204, 70)
local FONT = Enum.Font.FredokaOne

local gui: ScreenGui? = nil
local cartes: { Frame } = {}
local bouton: TextButton? = nil
local dejaOuvert = false
local introJouee = false -- audit F22 : introduction jouée pendant cette session, aucune fenêtre ne s'ouvre toute seule
local plusTard: TextButton? = nil
local rappel: ImageButton? = nil -- bouton du HUD : rouvre la fenêtre tant qu'un cadeau attend

local function etat(): Cadeaux.Etat
	local s = State.Current
	local c = s and s.cadeaux
	return if type(c) == "table" then c :: any else Cadeaux.nouveau()
end

local function introFinie(): boolean
	local e = lp:GetAttribute("IntroEtape")
	return e == nil or e == "libre"
end

local function image(nom: string): string
	local im = (CFG :: any).Images[nom]
	return if im and im[1] ~= "" then im[1] else (im and im[2] or "")
end

local function couleur(i: number): Color3
	local c = (CFG :: any).Cartes[i].couleur
	return Color3.fromRGB(c[1], c[2], c[3])
end

-- ===== V324 corrections : illustrations 3D en relief (cadeau, pièces, coffre) dans des ViewportFrame =====
-- Construites ici en pièces Roblox (aucune image à téléverser) ; elles tournent doucement tant que la fenêtre est ouverte.
local vignettes: { { modele: Model, base: CFrame, phase: number } } = {}

local function piece(
	m: Model,
	nom: string,
	taille: Vector3,
	cf: CFrame,
	c: Color3,
	mat: Enum.Material?,
	forme: Enum.PartType?
)
	local p = Instance.new("Part")
	p.Name = nom
	p.Size = taille
	p.CFrame = cf
	p.Color = c
	p.Material = mat or Enum.Material.SmoothPlastic
	p.Shape = forme or Enum.PartType.Block
	p.Anchored = true
	p.Parent = m
	return p
end

local ORP = Color3.fromRGB(255, 196, 40)
local function pile(m: Model, x: number, z: number, n: number)
	for k = 0, n - 1 do
		piece(
			m,
			"Piece",
			Vector3.new(0.32, 1.5, 1.5),
			CFrame.new(x, -0.9 + k * 0.34, z) * CFrame.Angles(0, 0, math.pi / 2),
			ORP,
			Enum.Material.Foil,
			Enum.PartType.Cylinder
		)
	end
end

local function modele(nom: string, teinte: Color3): Model
	local m = Instance.new("Model")
	if nom == "cadeau" then
		piece(m, "Boite", Vector3.new(2.6, 2.2, 2.6), CFrame.new(0, -0.3, 0), teinte)
		piece(m, "Couvercle", Vector3.new(2.9, 0.6, 2.9), CFrame.new(0, 1.05, 0), teinte:Lerp(Color3.new(1, 1, 1), 0.2))
		for _, r in { Vector3.new(0.5, 2.95, 2.95), Vector3.new(2.95, 2.95, 0.5) } do
			piece(m, "Ruban", r, CFrame.new(0, 0, 0), ORP, Enum.Material.Foil)
		end
		for _, a in { -1, 1 } do
			piece(
				m,
				"Noeud",
				Vector3.new(1.3, 0.7, 0.7),
				CFrame.new(a * 0.55, 1.6, 0) * CFrame.Angles(0, 0, a * 0.6),
				ORP,
				Enum.Material.Foil,
				Enum.PartType.Ball
			)
		end
	elseif nom == "coffre" then
		local bois = Color3.fromRGB(150, 86, 40)
		piece(m, "Corps", Vector3.new(3.2, 1.8, 2.2), CFrame.new(0, -0.5, 0), bois, Enum.Material.Wood)
		piece(
			m,
			"Couvercle", -- demi-cylindre couché dans la longueur (audit F30 : il était debout, le coffre illisible)
			Vector3.new(3.2, 2.2, 2.2),
			CFrame.new(0, 0.4, 0),
			bois:Lerp(Color3.new(0, 0, 0), 0.1),
			Enum.Material.Wood,
			Enum.PartType.Cylinder
		)
		for _, x in { -1.1, 1.1 } do
			piece(m, "Bande", Vector3.new(0.35, 1.9, 2.34), CFrame.new(x, -0.5, 0), ORP, Enum.Material.Foil)
			piece(
				m,
				"Bande",
				Vector3.new(0.35, 2.34, 2.34),
				CFrame.new(x, 0.4, 0),
				ORP,
				Enum.Material.Foil,
				Enum.PartType.Cylinder
			)
		end
		piece(m, "Serrure", Vector3.new(0.6, 0.7, 0.3), CFrame.new(0, 0.3, -1.15), ORP, Enum.Material.Foil)
		local g = piece(
			m,
			"Gemme",
			Vector3.new(0.5, 0.5, 0.5),
			CFrame.new(0, 1.55, 0),
			teinte,
			Enum.Material.Neon,
			Enum.PartType.Ball
		)
		g.Size = Vector3.one * 0.7
	else -- pieces
		pile(m, -0.8, 0.3, 5)
		pile(m, 0.8, 0.3, 3)
		pile(m, 0, -0.7, 7)
	end
	return m
end

local function vignette(parent: Instance, nom: string, teinte: Color3, taille: number): ViewportFrame
	local v = Instance.new("ViewportFrame")
	v.Name = "Illustration"
	v.BackgroundTransparency = 1
	v.AnchorPoint = Vector2.new(0.5, 0)
	v.Position, v.Size = UDim2.new(0.5, 0, 0, 38), UDim2.fromOffset(taille, taille)
	v.Ambient = Color3.fromRGB(170, 160, 150)
	v.LightColor = Color3.fromRGB(255, 244, 220)
	v.LightDirection = Vector3.new(-1, -2, -1.5)
	v.Parent = parent
	local m = modele(nom, teinte)
	m.Parent = v
	local cam = Instance.new("Camera")
	cam.FieldOfView = 40
	cam.CFrame = CFrame.lookAt(Vector3.new(0, 3.2, -7.2), Vector3.new(0, 0, 0))
	cam.Parent = v
	v.CurrentCamera = cam
	-- axe de rotation vertical, quelle que soit la première pièce du modèle (la pile de pièces basculait sur le côté)
	m.WorldPivot = CFrame.new()
	table.insert(vignettes, { modele = m, base = CFrame.new(), phase = #vignettes * 0.7 })
	return v
end

-- croix et coche DESSINÉES (la police ne contient pas les symboles ✕ et ✔ : la V324 montrait un bouton vide)
local function trace(parent: Instance, couleurTrait: Color3, epaisseur: number, coche: boolean?)
	local segments: { { number } } = if coche
		then { { 0.38, 0.62, 0.36, 45 }, { 0.6, 0.48, 0.72, -50 } }
		else { { 0.5, 0.5, 0.62, 45 }, { 0.5, 0.5, 0.62, -45 } }
	for _, sg in ipairs(segments) do
		local b = Instance.new("Frame")
		b.Name = "Trait"
		b.AnchorPoint = Vector2.new(0.5, 0.5)
		b.Position = UDim2.fromScale(sg[1], sg[2])
		b.Size = UDim2.new(sg[3], 0, 0, epaisseur)
		b.Rotation = sg[4]
		b.BackgroundColor3 = couleurTrait
		b.BorderSizePixel = 0
		b.ZIndex = 4
		b.Parent = parent
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0.5, 0)
		c.Parent = b
	end
end

-- audit F141 : le bouton était posé à une place fixe (150 px sous le milieu). Selon l'écran, il sortait par le bas, se
-- retrouvait sous le joystick ou mordait sur « Arène », et il restait par-dessus les fenêtres. Il suit maintenant la
-- colonne de gauche du HUD : sous « Arène » s'il y a la place, sinon à sa droite ; caché avec elle et par tout menu.
local cadeauAttend = false
local function placerRappel()
	local r = rappel
	if not r then
		return
	end
	local arene, colonne = Hud.cible("arene"), Hud.cible("Gauche")
	local ecran = r.Parent :: ScreenGui
	if
		not cadeauAttend
		or not arene
		or not (colonne and colonne.Visible)
		or Hud.menu() ~= nil
		or arene.AbsoluteSize.X < 2
	then
		r.Visible = false
		return
	end
	local taille = math.max(48, math.floor(arene.AbsoluteSize.X * 0.72))
	local coinA = arene.AbsolutePosition - ecran.AbsolutePosition
	local milieuX, basA = coinA.X + arene.AbsoluteSize.X / 2, coinA.Y + arene.AbsoluteSize.Y
	local marge = math.floor(taille * 0.2)
	-- la place dessous s'arrête aux statistiques (PC, console) ; au doigt, c'est celle du joystick
	local stats = Hud.cible("Statistiques")
	local limite = if Appareil.mobile()
		then 0
		elseif stats then stats.AbsolutePosition.Y - ecran.AbsolutePosition.Y
		else ecran.AbsoluteSize.Y
	local x, y = milieuX, basA + marge + taille / 2
	if y + taille / 2 > limite then
		x, y = coinA.X + arene.AbsoluteSize.X + marge + taille / 2, coinA.Y + arene.AbsoluteSize.Y / 2
	end
	r.Size = UDim2.fromOffset(taille, taille)
	r.Position = UDim2.fromOffset(math.round(x), math.round(y))
	r.Visible = true
end

local function maj()
	if not gui then
		return
	end
	local s = State.Current
	local e = etat()
	local dispo = Cadeaux.disponible(e, Workspace:GetServerTimeNow(), CFG)
	-- après le 7e cadeau, le serveur repart déjà à zéro : les sept cartes restent cochées jusqu'au lendemain
	local suivant = if not dispo and e.serie == 0 then #CFG.Recompenses + 1 else Cadeaux.prochain(e, CFG)
	for i, c in cartes do
		local pris = i < suivant
		local aujourdhui = dispo and i == suivant
		c.BackgroundColor3 = if pris then couleur(i):Lerp(Color3.fromRGB(40, 40, 40), 0.55) else couleur(i)
		local t = c:FindFirstChild("Montant") :: TextLabel?
		if t then
			t.Text = tostring(Cadeaux.montant(i, if s then s.rebirths or 0 else 0, CFG))
		end
		local v = c:FindFirstChild("Pris") :: Frame?
		if v then
			v.Visible = pris
		end
		local ruban = c:FindFirstChild("Ruban") :: TextLabel?
		if ruban then
			ruban.Visible = aujourdhui
		end
		local st = c:FindFirstChildOfClass("UIStroke")
		if st then
			st.Thickness = if aujourdhui then 6 else 3
			st.Color = if aujourdhui then Color3.fromRGB(255, 255, 255) else Color3.fromRGB(40, 24, 12)
		end
		local sc = c:FindFirstChild("Echelle") :: UIScale?
		if sc then
			sc.Scale = if aujourdhui then 1.08 else 1
		end
	end
	cadeauAttend = dispo and introFinie()
	placerRappel()
	if bouton then
		bouton.Text = if dispo then "Récupérer" else "Reviens demain !"
		bouton.AutoButtonColor = dispo
		bouton.BackgroundColor3 = if dispo then Color3.fromRGB(70, 190, 90) else Color3.fromRGB(110, 100, 90)
		bouton.Position = UDim2.new(0.5, if dispo then 110 else 0, 1, -18)
	end
	if plusTard then
		plusTard.Visible = dispo -- cadeau pris : il n'y a plus rien à remettre à plus tard
	end
end

local function ouvrir(oui: boolean)
	local g = gui
	if not g then
		return
	end
	g.Enabled = oui
	if oui then
		maj()
	end
	-- manette : le bouton utile est sélectionné (A) et B referme ; cette fenêtre ne passe pas par UI/Fenetre
	ContextActionService:UnbindAction("CadeauxFermer")
	local choisi = GuiService.SelectedObject
	if oui and Kit.manette then
		ContextActionService:BindActionAtPriority("CadeauxFermer", function(_, etatTouche)
			if etatTouche == Enum.UserInputState.Begin then
				ouvrir(false)
			end
			return Enum.ContextActionResult.Sink
		end, false, 3001, Enum.KeyCode.ButtonB)
		GuiService.SelectedObject = bouton
	elseif choisi and choisi:IsDescendantOf(g) then
		GuiService.SelectedObject = nil
	end
end

local function coin(parent: Instance, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = parent
end

local function texte(parent: Instance, nom: string, taille: number, couleurTexte: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = nom
	t.BackgroundTransparency = 1
	t.Font = FONT
	t.TextSize = taille
	t.TextColor3 = couleurTexte
	t.TextStrokeTransparency = 0.2
	t.TextStrokeColor3 = Color3.fromRGB(40, 20, 8)
	t.Parent = parent
	return t
end

-- V324 (corrections) : grandes cartes colorées illustrées (cadeau, pièces, coffre), carte du jour agrandie avec
-- un ruban « AUJOURD'HUI », cartes prises assombries et cochées. Fermeture immédiate (✕ ou « Plus tard ») :
-- rien n'est perdu, le serveur garde le cadeau jusqu'à ce qu'il soit récupéré.
local function construire()
	local g = Instance.new("ScreenGui")
	g.Name = "CadeauxQuotidiens"
	g.ResetOnSpawn = false
	g.DisplayOrder = 8
	g.IgnoreGuiInset = true
	g.Enabled = false
	local voile = Instance.new("TextButton")
	voile.Name = "Voile"
	voile.Text = ""
	voile.AutoButtonColor = false
	voile.Size = UDim2.fromScale(1, 1)
	voile.BackgroundColor3 = Color3.new(0, 0, 0)
	voile.BackgroundTransparency = 0.45
	voile.Parent = g
	voile.Activated:Connect(function()
		ouvrir(false)
	end)
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.fromScale(0.5, 0.5)
	f.Size = UDim2.fromOffset(980, 470)
	f.BackgroundColor3 = Color3.fromRGB(64, 40, 24)
	f.Parent = g
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new(Color3.fromRGB(120, 76, 40), Color3.fromRGB(58, 34, 20))
	grad.Rotation = 90
	grad.Parent = f
	-- audit F151 : l'échelle était lue une seule fois au démarrage ; fenêtre agrandie, tablette tournée ou écran encore
	-- inconnu à ce moment-là : les cartes sortaient de l'écran
	local sc = Instance.new("UIScale")
	sc.Parent = f
	local function echelle()
		local t = g.AbsoluteSize
		if t.X > 1 and t.Y > 1 then
			sc.Scale = math.clamp(math.min(t.X / 1020, t.Y / 520), 0.38, 1)
		end
	end
	echelle()
	g:GetPropertyChangedSignal("AbsoluteSize"):Connect(echelle)
	coin(f, 26)
	local s0 = Instance.new("UIStroke")
	s0.Color = OR
	s0.Thickness = 6
	s0.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s0.Parent = f
	local titre = texte(f, "Titre", 46, OR)
	titre.Position, titre.Size = UDim2.fromOffset(0, 14), UDim2.new(1, 0, 0, 54)
	titre.Text = "Cadeaux du jour"
	local sous = texte(f, "Sous", 20, Color3.fromRGB(255, 236, 200))
	sous.Position, sous.Size = UDim2.fromOffset(0, 64), UDim2.new(1, 0, 0, 26)
	sous.Text = "Un cadeau par jour. Un jour manqué ne fait rien perdre."
	local fermer = Instance.new("TextButton")
	fermer.Name = "Fermer"
	fermer.AnchorPoint = Vector2.new(1, 0)
	fermer.Position, fermer.Size = UDim2.new(1, -14, 0, 14), UDim2.fromOffset(56, 56)
	fermer.BackgroundColor3 = Color3.fromRGB(214, 64, 56)
	fermer.Text = ""
	fermer.Parent = f
	coin(fermer, 28)
	trace(fermer, Color3.new(1, 1, 1), 7)
	local sf = Instance.new("UIStroke")
	sf.Color = Color3.fromRGB(90, 20, 16)
	sf.Thickness = 3
	sf.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	sf.Parent = fermer
	fermer.Activated:Connect(function()
		ouvrir(false)
	end)
	local rang = Instance.new("Frame")
	rang.BackgroundTransparency = 1
	rang.Position, rang.Size = UDim2.fromOffset(16, 104), UDim2.new(1, -32, 0, 250)
	rang.Parent = f
	local l = Instance.new("UIListLayout")
	l.FillDirection = Enum.FillDirection.Horizontal
	l.HorizontalAlignment = Enum.HorizontalAlignment.Center
	l.VerticalAlignment = Enum.VerticalAlignment.Center
	l.Padding = UDim.new(0, 12)
	l.Parent = rang
	for i, r in CFG.Recompenses do
		local def = (CFG :: any).Cartes[i]
		local c = Instance.new("Frame")
		c.Name = "Carte" .. i
		c.Size = UDim2.fromOffset(if r.grand then 140 else 118, if r.grand then 236 else 214)
		c.LayoutOrder = i
		c.BackgroundColor3 = couleur(i)
		c.Parent = rang
		coin(c, 18)
		-- relief : tranche sombre en bas de la carte (épaisseur) et reflet en haut
		local tranche = Instance.new("Frame")
		tranche.Name = "Tranche"
		tranche.AnchorPoint = Vector2.new(0, 1)
		tranche.Position, tranche.Size = UDim2.fromScale(0, 1), UDim2.new(1, 0, 0, 9)
		tranche.BackgroundColor3 = Color3.fromRGB(20, 10, 4)
		tranche.BackgroundTransparency = 0.55
		tranche.Parent = c
		coin(tranche, 18)
		local reflet = Instance.new("Frame")
		reflet.Name = "Reflet"
		reflet.Position, reflet.Size = UDim2.fromOffset(6, 5), UDim2.new(1, -12, 0, 30)
		reflet.BackgroundColor3 = Color3.new(1, 1, 1)
		reflet.BackgroundTransparency = 0.78
		reflet.Parent = c
		coin(reflet, 14)
		local e = Instance.new("UIScale")
		e.Name = "Echelle"
		e.Parent = c
		local cg = Instance.new("UIGradient")
		cg.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(170, 170, 170))
		cg.Rotation = 90
		cg.Parent = c
		local cs = Instance.new("UIStroke")
		cs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		cs.Parent = c
		local j = texte(c, "Jour", 24, Color3.new(1, 1, 1))
		j.Position, j.Size = UDim2.fromOffset(0, 8), UDim2.new(1, 0, 0, 28)
		j.Text = "JOUR " .. i
		vignette(c, def.image, couleur(i):Lerp(Color3.new(1, 1, 1), 0.15), if r.grand then 124 else 104)
		-- survol : la carte se soulève
		local survol = Instance.new("UIScale")
		survol.Name = "Survol"
		survol.Parent = c
		c.MouseEnter:Connect(function()
			TweenService:Create(survol, TweenInfo.new(0.15), { Scale = 1.06 }):Play()
		end)
		c.MouseLeave:Connect(function()
			TweenService:Create(survol, TweenInfo.new(0.15), { Scale = 1 }):Play()
		end)
		local m = texte(c, "Montant", if r.grand then 30 else 26, Color3.fromRGB(255, 240, 150))
		m.AnchorPoint = Vector2.new(0, 1)
		m.Position, m.Size = UDim2.new(0, 0, 1, -34), UDim2.new(1, 0, 0, 34)
		local pc = texte(c, "Pieces", 16, Color3.new(1, 1, 1))
		pc.AnchorPoint = Vector2.new(0, 1)
		pc.Position, pc.Size = UDim2.new(0, 0, 1, -12), UDim2.new(1, 0, 0, 22)
		pc.Text = "pièces"
		local ruban = texte(c, "Ruban", 17, Color3.fromRGB(60, 30, 0))
		ruban.AnchorPoint = Vector2.new(0.5, 0.5)
		ruban.Position, ruban.Size = UDim2.new(0.5, 0, 0, -8), UDim2.fromOffset(130, 28)
		ruban.BackgroundTransparency = 0
		ruban.BackgroundColor3 = Color3.fromRGB(255, 236, 120)
		ruban.TextStrokeTransparency = 1
		ruban.Text = "AUJOURD'HUI"
		ruban.ZIndex = 3
		ruban.Visible = false
		coin(ruban, 14)
		local pris = Instance.new("Frame")
		pris.Name = "Pris"
		pris.Size = UDim2.fromScale(1, 1)
		pris.BackgroundColor3 = Color3.new(0, 0, 0)
		pris.BackgroundTransparency = 0.55
		pris.ZIndex = 2
		pris.Visible = false
		pris.Parent = c
		coin(pris, 18)
		local coche = Instance.new("Frame")
		coche.Name = "Coche"
		coche.BackgroundTransparency = 1
		coche.AnchorPoint = Vector2.new(0.5, 0.5)
		coche.Position, coche.Size = UDim2.fromScale(0.5, 0.45), UDim2.fromOffset(80, 80)
		coche.ZIndex = 3
		coche.Parent = pris
		trace(coche, Color3.fromRGB(120, 255, 140), 12, true)
		table.insert(cartes, c)
	end
	local function grosBouton(nom: string, x: number, largeur: number, fond: Color3): TextButton
		local b = Instance.new("TextButton")
		b.Name = nom
		b.AnchorPoint = Vector2.new(0.5, 1)
		b.Position, b.Size = UDim2.new(0.5, x, 1, -18), UDim2.fromOffset(largeur, 66)
		b.Font = FONT
		b.TextSize = 32
		b.TextColor3 = Color3.new(1, 1, 1)
		b.TextStrokeTransparency = 0.3
		b.BackgroundColor3 = fond
		b.Parent = f
		coin(b, 33)
		local st = Instance.new("UIStroke")
		st.Color = Color3.fromRGB(40, 24, 12)
		st.Thickness = 3
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		st.Parent = b
		return b
	end
	local b = grosBouton("Recuperer", 110, 300, Color3.fromRGB(70, 190, 90))
	b.Activated:Connect(function()
		if Cadeaux.disponible(etat(), Workspace:GetServerTimeNow(), CFG) then
			Net.event("Cadeau"):FireServer("reclamer")
		else
			ouvrir(false)
		end
	end)
	local pt = grosBouton("PlusTard", -170, 220, Color3.fromRGB(120, 96, 76))
	pt.TextSize = 26
	pt.Text = "Plus tard"
	pt.Activated:Connect(function()
		ouvrir(false)
	end)
	pt.SelectionImageObject, b.SelectionImageObject = Kit.HALO, Kit.HALO
	plusTard = pt
	bouton = b
	gui = g
	g.Parent = lp:WaitForChild("PlayerGui")
	-- rappel discret à gauche de l'écran : le cadeau non récupéré reste disponible
	local hg = Instance.new("ScreenGui")
	hg.Name = "CadeauRappel"
	hg.ResetOnSpawn = false
	hg.DisplayOrder = 3
	local r = Instance.new("ImageButton")
	r.Name = "Cadeau"
	r.AnchorPoint = Vector2.new(0.5, 0.5)
	r.Size = UDim2.fromOffset(64, 64) -- place et taille : placerRappel
	r.BackgroundColor3 = Color3.fromRGB(236, 90, 140)
	r.Image = image("cadeau")
	r.Visible = false
	r.Parent = hg
	coin(r, 16)
	local st = Instance.new("UIStroke")
	st.Color = OR
	st.Thickness = 3
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.Parent = r
	local pastille = Instance.new("Frame")
	pastille.AnchorPoint = Vector2.new(0.5, 0.5)
	pastille.Position, pastille.Size = UDim2.new(1, -4, 0, 4), UDim2.fromOffset(18, 18)
	pastille.BackgroundColor3 = Color3.fromRGB(230, 40, 40)
	pastille.Parent = r
	coin(pastille, 9)
	r.Activated:Connect(function()
		ouvrir(true)
	end)
	rappel = r
	hg.Parent = lp:WaitForChild("PlayerGui")
end

-- jamais par-dessus l'action : ni pendant un vol, ni pendant une poursuite, ni avec un œuf porté
local function calme(): boolean
	return lp:GetAttribute("Monture") == nil
		and lp:GetAttribute("EnVol") == nil
		and lp:GetAttribute("Poursuite") == nil
		and lp:GetAttribute("CarryingEgg") ~= true
end

-- ouverture automatique : une fois par session, après l'introduction, si un cadeau attend
local function essayerOuvrir()
	if not introFinie() then
		introJouee = true
		return
	end
	if dejaOuvert or introJouee or not State.Current then
		return -- après l'introduction, le cadeau attend sur son bouton du HUD : la fenêtre ne coupe pas le jeu
	end
	if Cadeaux.disponible(etat(), Workspace:GetServerTimeNow(), CFG) then
		dejaOuvert = true
		task.spawn(function()
			-- attend un moment calme (2 s minimum), puis ouvre ; si l'action reprend, la fenêtre se ferme seule
			repeat
				task.wait(2)
			until calme()
			ouvrir(true)
		end)
	end
end

function CadeauxFx.ouvrir()
	ouvrir(true)
end

function CadeauxFx.start()
	construire()
	-- les illustrations tournent doucement et flottent, seulement quand la fenêtre est visible
	RunService.RenderStepped:Connect(function()
		if not (gui and gui.Enabled) then
			return
		end
		local t = os.clock()
		for _, v in vignettes do
			v.modele:PivotTo(
				v.base * CFrame.new(0, 0.15 * math.sin(t * 2 + v.phase), 0) * CFrame.Angles(0, t * 0.8 + v.phase, 0)
			)
		end
	end)
	State.Changed.Event:Connect(function()
		maj()
		essayerOuvrir()
	end)
	Hud.Change.Event:Connect(function() -- menu ouvert ou fermé, interface reconstruite (les places changent ensuite)
		placerRappel()
		task.delay(0.1, placerRappel)
	end)
	lp:GetAttributeChangedSignal("CarryingEgg"):Connect(function() -- la colonne de gauche se cache avec l'œuf
		task.delay(0.1, placerRappel)
	end)
	lp:GetAttributeChangedSignal("IntroEtape"):Connect(function()
		maj()
		essayerOuvrir()
	end)
	for _, nom in { "Monture", "EnVol", "Poursuite", "CarryingEgg" } do
		lp:GetAttributeChangedSignal(nom):Connect(function()
			if gui and gui.Enabled and not calme() then
				ouvrir(false) -- le cadeau reste à récupérer plus tard (bouton du HUD)
			end
		end)
	end
	lp:GetAttributeChangedSignal("CadeauRecu"):Connect(function()
		local i = (lp:GetAttribute("CadeauRecu") :: number?) or 1
		local c = cartes[i]
		if c then
			local s = Instance.new("UIScale")
			s.Scale = 1.3
			s.Parent = c
			TweenService:Create(s, TweenInfo.new(0.4, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		end
		-- gerbe de pièces qui jaillit de la carte (récompense visible, sans texte)
		if c and gui then
			local centre = c.AbsolutePosition + c.AbsoluteSize / 2 - gui.AbsolutePosition
			for k = 1, 14 do
				local pc = Instance.new("Frame")
				pc.AnchorPoint = Vector2.new(0.5, 0.5)
				pc.Size = UDim2.fromOffset(22, 22)
				pc.Position = UDim2.fromOffset(centre.X, centre.Y)
				pc.BackgroundColor3 = ORP
				pc.ZIndex = 10
				pc.Parent = gui
				coin(pc, 11)
				local st = Instance.new("UIStroke")
				st.Color = Color3.fromRGB(150, 90, 0)
				st.Thickness = 2
				st.Parent = pc
				local a = (k / 14) * math.pi * 2
				TweenService:Create(pc, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Position = UDim2.fromOffset(centre.X + math.cos(a) * 160, centre.Y + math.sin(a) * 120 - 60),
					BackgroundTransparency = 1,
				}):Play()
				task.delay(0.75, function()
					pc:Destroy()
				end)
			end
		end
		task.delay(1.4, function()
			ouvrir(false)
		end)
	end)
	essayerOuvrir()
end

return CadeauxFx
