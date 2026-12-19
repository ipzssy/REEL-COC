--!strict
-- V324 (brief §9) : fenêtre des cadeaux quotidiens. S'ouvre SEULE à la connexion quand un cadeau attend, et
-- seulement APRÈS l'introduction (jamais par-dessus le premier œuf). 7 cartes, la carte du jour brille ; « Récupérer »
-- envoie Cadeau("reclamer") : c'est le SERVEUR qui vérifie le jour et paie (CadeauxService). Testé en jeu (V324).

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared.Net)
local CFG = require(Shared.Config.Cadeaux)
local Cadeaux = require(Shared.Logic.Cadeaux)
local State = require(script.Parent.State)

local CadeauxFx = {}

local lp = Players.LocalPlayer
local OR = Color3.fromRGB(255, 204, 70)
local FONT = Enum.Font.FredokaOne

local gui: ScreenGui? = nil
local cartes: { Frame } = {}
local bouton: TextButton? = nil
local dejaOuvert = false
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

local function maj()
	if not gui then
		return
	end
	local s = State.Current
	local e = etat()
	local dispo = Cadeaux.disponible(e, Workspace:GetServerTimeNow(), CFG)
	local suivant = Cadeaux.prochain(e, CFG)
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
	if rappel then
		rappel.Visible = dispo and introFinie()
	end
	if bouton then
		bouton.Text = if dispo then "Récupérer" else "Reviens demain !"
		bouton.AutoButtonColor = dispo
		bouton.BackgroundColor3 = if dispo then Color3.fromRGB(70, 190, 90) else Color3.fromRGB(110, 100, 90)
	end
end

local function ouvrir(oui: boolean)
	if gui then
		gui.Enabled = oui
		if oui then
			maj()
		end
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
	local cam = Workspace.CurrentCamera
	local sc = Instance.new("UIScale")
	sc.Scale = if cam then math.clamp(math.min(cam.ViewportSize.X / 1020, cam.ViewportSize.Y / 520), 0.38, 1) else 1
	sc.Parent = f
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
	fermer.Font = FONT
	fermer.TextSize = 32
	fermer.Text = "✕"
	fermer.TextColor3 = Color3.new(1, 1, 1)
	fermer.Parent = f
	coin(fermer, 28)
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
		local ico = Instance.new("ImageLabel")
		ico.Name = "Illustration"
		ico.BackgroundTransparency = 1
		ico.AnchorPoint = Vector2.new(0.5, 0)
		local t = if r.grand then 118 else 96
		ico.Position, ico.Size = UDim2.new(0.5, 0, 0, 40), UDim2.fromOffset(t, t)
		ico.Image = image(def.image)
		ico.ScaleType = Enum.ScaleType.Fit
		ico.Parent = c
		local m = texte(c, "Montant", if r.grand then 30 else 26, Color3.fromRGB(255, 240, 150))
		m.AnchorPoint = Vector2.new(0, 1)
		m.Position, m.Size = UDim2.new(0, 0, 1, -34), UDim2.new(1, 0, 0, 34)
		local pc = texte(c, "Pieces", 16, Color3.new(1, 1, 1))
		pc.AnchorPoint = Vector2.new(0, 1)
		pc.Position, pc.Size = UDim2.new(0, 0, 1, -12), UDim2.new(1, 0, 0, 22)
		pc.Text = "pièces"
		local ruban = texte(c, "Ruban", 17, Color3.fromRGB(60, 30, 0))
		ruban.AnchorPoint = Vector2.new(0.5, 0.5)
		ruban.Position, ruban.Size = UDim2.new(0.5, 0, 0, 0), UDim2.fromOffset(130, 28)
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
		local coche = texte(pris, "Coche", 72, Color3.fromRGB(120, 255, 140))
		coche.Size = UDim2.fromScale(1, 1)
		coche.Text = "✔"
		coche.ZIndex = 2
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
	local plusTard = grosBouton("PlusTard", -170, 220, Color3.fromRGB(120, 96, 76))
	plusTard.TextSize = 26
	plusTard.Text = "Plus tard"
	plusTard.Activated:Connect(function()
		ouvrir(false)
	end)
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
	r.AnchorPoint = Vector2.new(0, 0.5)
	r.Position, r.Size = UDim2.new(0, 12, 0.5, 150), UDim2.fromOffset(64, 64)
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
	if dejaOuvert or not State.Current or not introFinie() then
		return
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
	State.Changed.Event:Connect(function()
		maj()
		essayerOuvrir()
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
		task.delay(1.4, function()
			ouvrir(false)
		end)
	end)
	essayerOuvrir()
end

return CadeauxFx
