--!strict
-- Corrections du propriétaire (2026-12-16) : entraînement de FORCE du personnage, côté client (visuel + commandes).
-- Le serveur (Services/ForceService) valide chaque répétition et publie les attributs du joueur :
--   ForceStation (séance en cours), ForceRep (compteur), ForceNiveau, ForceReps, ForceBesoin, ForceProgres,
--   ForceNiveauGagne (compteur).
-- Ici, pour TOUS les joueurs à l'entraînement (chaque client dessine les autres) :
--   - animation PROCÉDURALE du personnage (Motor6D.Transform, R15 et R6) : garde à la poitrine, flexion, poussée
--     au-dessus de la tête, retour ; une barre de pierre runique tenue entre les mains (visuel local, sans collision) ;
--   - à chaque répétition validée : éclat d'étincelles, onde au sol, « +1 », rune de la station qui pulse ;
--   - à chaque niveau gagné : colonne de lumière, triple onde, confettis, grand « FORCE NIV. N ! ».
-- Pour le joueur local : panneau (niveau, jauge, aide selon l'appareil), commandes PC / tactile / manette,
-- répétition au maintien (cadencée comme le serveur), arrêt en marchant ou par bouton.
-- Écrit, NON TESTÉ EN JEU.
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local SoundService = game:GetService("SoundService")

local Shared = game.ReplicatedStorage.Shared
local CFG = require(Shared.Config.EntrainementForce)
local Net = require(Shared.Net)
local SensationsJeu = require(Shared.Config.SensationsJeu)
local SensationsFx = require(script.Parent.SensationsFx)

local ForceFx = {}
local lp = Players.LocalPlayer
local BRAISE = Color3.fromRGB(255, 140, 60)
local OR = Color3.fromRGB(255, 215, 92)
local DUREE_REP = 0.72 -- durée de l'animation d'une répétition (≤ cadence serveur 0,8 s)
local FAR = 220 -- au-delà, aucun effet pour les autres joueurs

-- ===== utilitaires =====
local function dossier(): Folder
	local f = Workspace:FindFirstChild("VisuelsLocaux") :: Folder?
	if not f then
		local nf = Instance.new("Folder")
		nf.Name = "VisuelsLocaux"
		nf.Parent = Workspace
		return nf
	end
	return f
end

local function piece(nom: string, taille: Vector3, couleur: Color3, mat: Enum.Material, forme: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Name = nom
	p.Size = taille
	p.Color = couleur
	p.Material = mat
	p.Anchored = true
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	p.CastShadow = false
	if forme then
		p.Shape = forme
	end
	return p
end

local function lisse(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

local function stationCF(i: number): CFrame?
	local d = Workspace:FindFirstChild("Monde") or Workspace
	local f = d:FindFirstChild("StationsForce")
	local m = f and f:FindFirstChild("StationForce" .. i) :: Model?
	return if m and m.PrimaryPart then m.PrimaryPart.CFrame * CFrame.new(0, -2, 0) else nil
end

local function runeDe(i: number): BasePart?
	local d = Workspace:FindFirstChild("Monde") or Workspace
	local f = d:FindFirstChild("StationsForce")
	local m = f and f:FindFirstChild("StationForce" .. i)
	return m and m:FindFirstChild("Rune") :: BasePart?
end

-- ===== sons originaux (identifiants vides tant que le propriétaire ne les a pas téléversés) =====
local function son(id: string, volume: number, hauteur: number)
	if id == "" then
		return
	end
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = volume
	s.PlaybackSpeed = hauteur * (0.96 + math.random() * 0.08)
	s.SoundGroup = SoundService:FindFirstChild("Effets") :: SoundGroup?
	s.Parent = SoundService
	s.Ended:Once(function()
		s:Destroy()
	end)
	s:Play()
	task.delay(4, function()
		if s.Parent then
			s:Destroy()
		end
	end)
end

-- ===== effets =====
local function onde(centre: CFrame, couleur: Color3, rayon: number, duree: number)
	local p = piece("Onde", Vector3.new(0.15, 2, 2), couleur, Enum.Material.Neon, Enum.PartType.Cylinder)
	p.CFrame = centre * CFrame.new(0, 0.95, 0) * CFrame.Angles(0, 0, math.pi / 2)
	p.Transparency = 0.15
	p.Parent = dossier()
	TweenService:Create(p, TweenInfo.new(duree, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.15, rayon * 2, rayon * 2),
		Transparency = 1,
	}):Play()
	task.delay(duree + 0.05, p.Destroy, p)
end

local function texteFlottant(pos: Vector3, txt: string, couleur: Color3, taille: number, duree: number)
	local a = piece("Texte", Vector3.new(0.2, 0.2, 0.2), couleur, Enum.Material.SmoothPlastic)
	a.Transparency = 1
	a.CFrame = CFrame.new(pos)
	a.Parent = dossier()
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(taille * 8, taille * 2)
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.Adornee = a
	bb.Parent = a
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.Text = txt
	t.TextColor3 = couleur
	t.TextStrokeTransparency = 0.2
	t.Parent = bb
	local sc = Instance.new("UIScale")
	sc.Scale = 0.4
	sc.Parent = t
	TweenService:Create(sc, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	TweenService:Create(a, TweenInfo.new(duree, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		CFrame = CFrame.new(pos + Vector3.new(0, 3.5, 0)),
	}):Play()
	TweenService
		:Create(
			t,
			TweenInfo.new(duree * 0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, duree * 0.5),
			{
				TextTransparency = 1,
				TextStrokeTransparency = 1,
			}
		)
		:Play()
	task.delay(duree + 0.05, a.Destroy, a)
end

local function etincelles(pos: Vector3, n: number, couleurs: { Color3 }, vitesse: number)
	local a = piece("Eclat", Vector3.new(0.2, 0.2, 0.2), BRAISE, Enum.Material.SmoothPlastic)
	a.Transparency = 1
	a.CFrame = CFrame.new(pos)
	a.Parent = dossier()
	local e = Instance.new("ParticleEmitter")
	local cs = {}
	for k, c in couleurs do
		table.insert(cs, ColorSequenceKeypoint.new((k - 1) / math.max(1, #couleurs - 1), c))
	end
	if #cs == 1 then
		table.insert(cs, ColorSequenceKeypoint.new(1, couleurs[1]))
	end
	e.Color = ColorSequence.new(cs)
	e.LightEmission = 1
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 0) })
	e.Lifetime = NumberRange.new(0.35, 0.7)
	e.Speed = NumberRange.new(vitesse * 0.6, vitesse)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Acceleration = Vector3.new(0, -30, 0)
	e.Drag = 3
	e.Rate = 0
	e.Parent = a
	e:Emit(n)
	task.delay(1, a.Destroy, a)
end

local function pulserRune(i: number, couleur: Color3)
	local r = runeDe(i)
	if not r then
		return
	end
	local c0 = r.Color
	r.Color = couleur
	r.Transparency = 0
	TweenService:Create(r, TweenInfo.new(0.5), { Color = c0, Transparency = 0.35 }):Play()
end

local secousse = 0
local function secouer(force: number)
	secousse = math.max(secousse, force)
end

-- ===== animation procédurale =====
type Rig = {
	r15: boolean,
	root: Motor6D?,
	waist: Motor6D?,
	epD: Motor6D?,
	epG: Motor6D?,
	coD: Motor6D?,
	coG: Motor6D?,
	haD: Motor6D?,
	haG: Motor6D?,
	geD: Motor6D?,
	geG: Motor6D?,
	mainD: BasePart?,
	mainG: BasePart?,
}
type Suivi = {
	player: Player,
	rig: Rig,
	char: Model,
	debutRep: number, -- os.clock() du début de la dernière répétition (animation)
	barre: Model,
	repVu: number,
	niveauVu: number,
	station: number,
	aura: ParticleEmitter,
	auraAtt: Attachment,
}
local suivis: { [Player]: Suivi } = {}

local function motor(char: Model, partie: string, nom: string): Motor6D?
	local p = char:FindFirstChild(partie)
	return p and p:FindFirstChild(nom) :: Motor6D?
end

local function rigDe(char: Model): Rig
	local hum = char:FindFirstChildOfClass("Humanoid")
	local r15 = hum ~= nil and hum.RigType == Enum.HumanoidRigType.R15
	if r15 then
		return {
			r15 = true,
			root = motor(char, "LowerTorso", "Root"),
			waist = motor(char, "UpperTorso", "Waist"),
			epD = motor(char, "RightUpperArm", "RightShoulder"),
			epG = motor(char, "LeftUpperArm", "LeftShoulder"),
			coD = motor(char, "RightLowerArm", "RightElbow"),
			coG = motor(char, "LeftLowerArm", "LeftElbow"),
			haD = motor(char, "RightUpperLeg", "RightHip"),
			haG = motor(char, "LeftUpperLeg", "LeftHip"),
			geD = motor(char, "RightLowerLeg", "RightKnee"),
			geG = motor(char, "LeftLowerLeg", "LeftKnee"),
			mainD = char:FindFirstChild("RightHand") :: BasePart?,
			mainG = char:FindFirstChild("LeftHand") :: BasePart?,
		}
	end
	return {
		r15 = false,
		root = motor(char, "HumanoidRootPart", "RootJoint"),
		epD = motor(char, "Torso", "Right Shoulder"),
		epG = motor(char, "Torso", "Left Shoulder"),
		haD = motor(char, "Torso", "Right Hip"),
		haG = motor(char, "Torso", "Left Hip"),
		mainD = char:FindFirstChild("Right Arm") :: BasePart?,
		mainG = char:FindFirstChild("Left Arm") :: BasePart?,
	}
end

-- Courbe d'une répétition (t de 0 à 1) : flexion s (0..1) et poussée p (0..1).
--   0-0,22 : flexion ; 0,22-0,5 : poussée explosive ; 0,5-0,68 : tenue en haut ; 0,68-1 : retour à la poitrine.
local function courbe(t: number): (number, number)
	if t <= 0 or t >= 1 then
		return 0, 0
	end
	local s, p
	if t < 0.22 then
		s, p = lisse(t / 0.22), 0
	elseif t < 0.5 then
		local u = (t - 0.22) / 0.28
		s, p = 1 - lisse(u), lisse(u)
	elseif t < 0.68 then
		s, p = 0, 1
	else
		s, p = 0, 1 - lisse((t - 0.68) / 0.32)
	end
	return s, p
end

local function poser(rig: Rig, s: number, p: number, souffle: number)
	local A = CFrame.Angles
	if rig.r15 then
		if rig.root then
			rig.root.Transform = CFrame.new(0, -1.05 * s, 0.15 * s) * A(-0.18 * s, 0, 0)
		end
		if rig.waist then
			rig.waist.Transform = A(0.22 * s - 0.12 * p + souffle * 0.03, 0, 0)
		end
		local ep = 0.55 + 2.45 * p -- épaule : bras à la poitrine -> au-dessus de la tête
		local co = 1.95 - 1.8 * p -- coude : avant-bras relevé -> bras tendus
		if rig.epD then
			rig.epD.Transform = A(ep, 0, 0.25 - 0.15 * p)
		end
		if rig.epG then
			rig.epG.Transform = A(ep, 0, -0.25 + 0.15 * p)
		end
		if rig.coD then
			rig.coD.Transform = A(co, 0, 0)
		end
		if rig.coG then
			rig.coG.Transform = A(co, 0, 0)
		end
		if rig.haD then
			rig.haD.Transform = A(1.15 * s, 0, 0.12 * s)
		end
		if rig.haG then
			rig.haG.Transform = A(1.15 * s, 0, -0.12 * s)
		end
		if rig.geD then
			rig.geD.Transform = A(-2.1 * s, 0, 0)
		end
		if rig.geG then
			rig.geG.Transform = A(-2.1 * s, 0, 0)
		end
	else
		-- R6 : épaules sur l'axe X local du joint (bras levé = rotation autour de Z du repère du joint)
		local ep = 1.2 + 1.9 * p
		if rig.epD then
			rig.epD.Transform = A(0, 0, ep)
		end
		if rig.epG then
			rig.epG.Transform = A(0, 0, -ep)
		end
		if rig.root then
			rig.root.Transform = CFrame.new(0, 0, -0.9 * s) * A(0.15 * s, 0, 0)
		end
		if rig.haD then
			rig.haD.Transform = A(0, 0, 0.9 * s)
		end
		if rig.haG then
			rig.haG.Transform = A(0, 0, -0.9 * s)
		end
	end
end

local function barreDe(): Model
	local m = Instance.new("Model")
	m.Name = "BarreDeForce"
	local barre = piece(
		"Barre",
		Vector3.new(5.2, 0.32, 0.32),
		Color3.fromRGB(90, 70, 52),
		Enum.Material.Wood,
		Enum.PartType.Cylinder
	)
	barre.Parent = m
	m.PrimaryPart = barre
	for _, x in { -2.2, 2.2 } do
		local disque = piece(
			"Disque",
			Vector3.new(0.7, 2.1, 2.1),
			Color3.fromRGB(110, 100, 92),
			Enum.Material.Basalt,
			Enum.PartType.Cylinder
		)
		disque:SetAttribute("X", x)
		disque.Parent = m
		local rune =
			piece("RuneDisque", Vector3.new(0.75, 1.3, 1.3), BRAISE, Enum.Material.Neon, Enum.PartType.Cylinder)
		rune:SetAttribute("X", x)
		rune.Transparency = 0.3
		rune.Parent = m
	end
	m.Parent = dossier()
	return m
end

local function placerBarre(sv: Suivi)
	local d, g = sv.rig.mainD, sv.rig.mainG
	if not d or not g then
		return
	end
	local a, b = d.Position, g.Position
	if not sv.rig.r15 then -- R6 : bout des bras
		a = (d.CFrame * CFrame.new(0, -1, 0)).Position
		b = (g.CFrame * CFrame.new(0, -1, 0)).Position
	end
	local milieu = (a + b) / 2
	local axe = a - b
	if axe.Magnitude < 0.05 then
		return
	end
	local root = sv.char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local haut = if root then root.CFrame.LookVector else Vector3.zAxis
	local cf = CFrame.fromMatrix(milieu, axe.Unit, haut:Cross(axe.Unit).Unit)
	for _, p in sv.barre:GetChildren() do
		if p:IsA("BasePart") then
			local x = (p:GetAttribute("X") :: number?) or 0
			p.CFrame = cf * CFrame.new(x, 0, 0)
		end
	end
end

local function finir(player: Player)
	local sv = suivis[player]
	if not sv then
		return
	end
	suivis[player] = nil
	sv.barre:Destroy()
	sv.auraAtt:Destroy()
	-- rend la main à l'Animator : remise à zéro de ce que nous avons posé
	poser(sv.rig, 0, 0, 0)
	for _, m in { sv.rig.epD, sv.rig.epG, sv.rig.coD, sv.rig.coG, sv.rig.root, sv.rig.waist } do
		if m then
			m.Transform = CFrame.identity
		end
	end
end

local function commencer(player: Player, station: number)
	local char = player.Character
	if not char then
		return
	end
	local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	if player ~= lp then
		local cam = Workspace.CurrentCamera
		if cam and (cam.CFrame.Position - root.Position).Magnitude > FAR then
			return
		end
	end
	-- aura de braises aux pieds, plus dense avec la jauge
	local att = Instance.new("Attachment")
	att.Name = "AuraForce"
	att.Position = Vector3.new(0, -2.6, 0)
	att.Parent = root
	local aura = Instance.new("ParticleEmitter")
	aura.Color = ColorSequence.new(BRAISE, OR)
	aura.LightEmission = 0.8
	aura.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0) })
	aura.Lifetime = NumberRange.new(0.6, 1.1)
	aura.Speed = NumberRange.new(1.5, 3)
	aura.SpreadAngle = Vector2.new(70, 70)
	aura.EmissionDirection = Enum.NormalId.Top
	aura.Rate = 4
	aura.Parent = att
	suivis[player] = {
		player = player,
		rig = rigDe(char),
		char = char,
		debutRep = 0,
		barre = barreDe(),
		repVu = (player:GetAttribute("ForceRep") :: number?) or 0,
		niveauVu = (player:GetAttribute("ForceNiveauGagne") :: number?) or 0,
		station = station,
		aura = aura,
		auraAtt = att,
	}
end

-- ===== panneau et commandes du joueur local =====
local gui: ScreenGui? = nil
local jauge: Frame? = nil
local txtNiveau: TextLabel? = nil
local txtJauge: TextLabel? = nil
local txtAide: TextLabel? = nil
local maintenu = false
local prochaine = 0
local enMarche = 0

local function appareil(): string
	local t = UserInputService:GetLastInputType()
	if t.Name:match("^Gamepad") then
		return "manette"
	end
	if t == Enum.UserInputType.Touch or (UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled) then
		return "tactile"
	end
	return "pc"
end

local AIDE = {
	pc = "Clic ou E : soulever (maintiens pour enchaîner) · Avance ou Q : arrêter",
	tactile = "Touche SOULEVER (maintiens pour enchaîner) · Bouge pour arrêter",
	manette = "R2 ou X : soulever (maintiens pour enchaîner) · B : arrêter",
}

local function majPanneau()
	if not gui then
		return
	end
	local n = (lp:GetAttribute("ForceNiveau") :: number?) or 0
	local reps = (lp:GetAttribute("ForceReps") :: number?) or 0
	local besoin = (lp:GetAttribute("ForceBesoin") :: number?) or 0
	local f = (lp:GetAttribute("ForceProgres") :: number?) or 0
	if txtNiveau then
		txtNiveau.Text = if besoin <= 0 then `Force niv. {n} (maximum)` else `Force niv. {n} → {n + 1}`
	end
	if txtJauge then
		txtJauge.Text = if besoin <= 0 then "Maximum atteint" else `{reps} / {besoin}`
	end
	if jauge then
		TweenService:Create(jauge, TweenInfo.new(0.2), { Size = UDim2.fromScale(math.clamp(f, 0, 1), 1) }):Play()
	end
	if txtAide then
		txtAide.Text = AIDE[appareil()]
	end
end

local function envoyerRep()
	local now = os.clock()
	if now < prochaine then
		return
	end
	prochaine = now + CFG.RepIntervalSeconds
	local sv = suivis[lp]
	if sv then
		sv.debutRep = now -- animation tout de suite ; les effets attendent la validation du serveur
	end
	Net.event("ForceTraining"):FireServer("rep")
end

local function arreter()
	maintenu = false
	Net.event("ForceTraining"):FireServer("stop")
end

local function bouton(parent: Instance, texte: string, couleur: Color3, pos: UDim2, taille: UDim2): TextButton
	local b = Instance.new("TextButton")
	b.Text = texte
	b.Font = Enum.Font.FredokaOne
	b.TextScaled = true
	b.TextColor3 = Color3.new(1, 1, 1)
	b.BackgroundColor3 = couleur
	b.Position = pos
	b.Size = taille
	b.AutoButtonColor = true
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.25, 0)
	c.Parent = b
	local st = Instance.new("UIStroke")
	st.Thickness = 2.5
	st.Color = Color3.fromRGB(60, 30, 15)
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.Parent = b
	b.Parent = parent
	return b
end

local function ouvrirPanneau()
	if gui then
		return
	end
	local g = Instance.new("ScreenGui")
	g.Name = "EntrainementForce"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = false
	local cadre = Instance.new("Frame")
	cadre.Name = "Panneau"
	cadre.AnchorPoint = Vector2.new(0.5, 1)
	cadre.Position = UDim2.new(0.5, 0, 1, -16)
	cadre.Size = UDim2.new(0.42, 0, 0.17, 0)
	cadre.BackgroundColor3 = Color3.fromRGB(58, 40, 30)
	cadre.BackgroundTransparency = 0.1
	cadre.Parent = g
	local lim = Instance.new("UISizeConstraint")
	lim.MinSize = Vector2.new(300, 120)
	lim.MaxSize = Vector2.new(620, 170)
	lim.Parent = cadre
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.12, 0)
	c.Parent = cadre
	local st = Instance.new("UIStroke")
	st.Thickness = 3
	st.Color = BRAISE
	st.Parent = cadre
	local function label(nom: string, pos: UDim2, taille: UDim2, couleur: Color3): TextLabel
		local t = Instance.new("TextLabel")
		t.Name = nom
		t.BackgroundTransparency = 1
		t.Font = Enum.Font.FredokaOne
		t.TextScaled = true
		t.TextColor3 = couleur
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.Position = pos
		t.Size = taille
		t.Parent = cadre
		return t
	end
	txtNiveau = label("Niveau", UDim2.fromScale(0.04, 0.06), UDim2.fromScale(0.6, 0.26), OR)
	local fond = Instance.new("Frame")
	fond.Name = "Jauge"
	fond.Position = UDim2.fromScale(0.04, 0.38)
	fond.Size = UDim2.fromScale(0.6, 0.22)
	fond.BackgroundColor3 = Color3.fromRGB(30, 20, 15)
	fond.Parent = cadre
	local cf = Instance.new("UICorner")
	cf.CornerRadius = UDim.new(0.5, 0)
	cf.Parent = fond
	local plein = Instance.new("Frame")
	plein.Name = "Plein"
	plein.Size = UDim2.fromScale(0, 1)
	plein.BackgroundColor3 = BRAISE
	plein.Parent = fond
	local cp = Instance.new("UICorner")
	cp.CornerRadius = UDim.new(0.5, 0)
	cp.Parent = plein
	local gr = Instance.new("UIGradient")
	gr.Color = ColorSequence.new(BRAISE, OR)
	gr.Parent = plein
	jauge = plein
	local tj = Instance.new("TextLabel")
	tj.BackgroundTransparency = 1
	tj.Size = UDim2.fromScale(1, 1)
	tj.Font = Enum.Font.FredokaOne
	tj.TextScaled = true
	tj.TextColor3 = Color3.new(1, 1, 1)
	tj.TextStrokeTransparency = 0.3
	tj.ZIndex = 2
	tj.Parent = fond
	txtJauge = tj
	txtAide = label("Aide", UDim2.fromScale(0.04, 0.68), UDim2.fromScale(0.6, 0.22), Color3.fromRGB(240, 225, 205))
	local soulever =
		bouton(cadre, "SOULEVER", Color3.fromRGB(230, 110, 40), UDim2.fromScale(0.67, 0.08), UDim2.fromScale(0.3, 0.55))
	soulever.Name = "Soulever"
	soulever.InputBegan:Connect(function(io)
		if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
			maintenu = true
			envoyerRep()
		end
	end)
	soulever.InputEnded:Connect(function(io)
		if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
			maintenu = false
		end
	end)
	local stop = bouton(
		cadre,
		"Arrêter",
		Color3.fromRGB(120, 110, 105),
		UDim2.fromScale(0.67, 0.68),
		UDim2.fromScale(0.3, 0.24)
	)
	stop.Name = "Arreter"
	stop.Activated:Connect(arreter)
	g.Parent = lp:WaitForChild("PlayerGui")
	gui = g
	majPanneau()
	-- commandes clavier / manette (prioritaires pendant la séance : le saut à la manette est neutralisé)
	ContextActionService:BindActionAtPriority("ForceSoulever", function(_, etat)
		if etat == Enum.UserInputState.Begin then
			maintenu = true
			envoyerRep()
		elseif etat == Enum.UserInputState.End or etat == Enum.UserInputState.Cancel then
			maintenu = false
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.E, Enum.KeyCode.ButtonR2, Enum.KeyCode.ButtonX)
	ContextActionService:BindActionAtPriority("ForceArreter", function(_, etat)
		if etat == Enum.UserInputState.Begin then
			arreter()
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.Q, Enum.KeyCode.ButtonB)
end

local function fermerPanneau()
	maintenu = false
	ContextActionService:UnbindAction("ForceSoulever")
	ContextActionService:UnbindAction("ForceArreter")
	if gui then
		gui:Destroy()
	end
	gui, jauge, txtNiveau, txtJauge, txtAide = nil, nil, nil, nil, nil
end

-- clic gauche dans le monde (PC) : soulever, sans gêner l'interface (gameProcessed)
UserInputService.InputBegan:Connect(function(io, traite)
	if traite or not gui then
		return
	end
	if io.UserInputType == Enum.UserInputType.MouseButton1 then
		maintenu = true
		envoyerRep()
	end
end)
UserInputService.InputEnded:Connect(function(io)
	if io.UserInputType == Enum.UserInputType.MouseButton1 then
		maintenu = false
	end
end)

-- ===== réactions aux attributs (tous les joueurs) =====
local function repValidee(sv: Suivi)
	local char = sv.char
	local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	if sv.player ~= lp then
		sv.debutRep = os.clock() -- les autres joueurs : animation au rythme des validations
	end
	-- éclat quand la barre arrive en haut (≈ 45 % de l'animation)
	local depuis = os.clock() - sv.debutRep
	local attente = math.max(0, DUREE_REP * 0.45 - depuis)
	task.delay(attente, function()
		if not root.Parent then
			return
		end
		local haut = sv.barre.PrimaryPart and sv.barre.PrimaryPart.Position or (root.Position + Vector3.new(0, 4, 0))
		etincelles(haut, 18, { OR, BRAISE }, 18)
		local st = stationCF(sv.station)
		onde(st or (root.CFrame * CFrame.new(0, -3, 0)), BRAISE, 7, 0.45)
		pulserRune(sv.station, OR)
		texteFlottant(haut + Vector3.new(0, 1.5, 0), "+1", OR, 5, 0.8)
		if sv.player == lp then
			secouer(0.12)
			son(CFG.SonRepetition, 0.5, 1)
			-- V253 : la jauge pulse et s'illumine à chaque répétition validée (progression visible)
			local j = jauge
			if j and j.Parent and j.Parent:IsA("GuiObject") then
				SensationsFx.pulser(j.Parent, SensationsJeu.Entrainement.PulsationJauge)
				j.BackgroundColor3 = Color3.new(1, 1, 1)
				TweenService:Create(j, TweenInfo.new(0.35), { BackgroundColor3 = BRAISE }):Play()
			end
		end
	end)
end

local function niveauGagne(sv: Suivi)
	local char = sv.char
	local root = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local st = stationCF(sv.station) or (root.CFrame * CFrame.new(0, -3, 0))
	-- colonne de lumière qui jaillit puis s'efface
	local col = piece("Colonne", Vector3.new(1, 6, 6), OR, Enum.Material.Neon, Enum.PartType.Cylinder)
	col.CFrame = st * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
	col.Transparency = 0.2
	col.Parent = dossier()
	TweenService:Create(col, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(60, 2, 2),
		CFrame = st * CFrame.new(0, 30, 0) * CFrame.Angles(0, 0, math.pi / 2),
		Transparency = 1,
	}):Play()
	task.delay(1, col.Destroy, col)
	for k = 0, 2 do
		task.delay(k * 0.15, onde, st, if k == 1 then BRAISE else OR, 12 + k * 4, 0.7)
	end
	etincelles(root.Position + Vector3.new(0, 3, 0), 60, { OR, Color3.fromRGB(255, 255, 255), BRAISE }, 30)
	local n = (sv.player:GetAttribute("ForceNiveau") :: number?) or 0
	texteFlottant(root.Position + Vector3.new(0, 6, 0), `FORCE NIV. {n} !`, OR, 9, 1.8)
	pulserRune(sv.station, Color3.fromRGB(255, 255, 255))
	if sv.player == lp then
		secouer(0.45)
		son(CFG.SonNiveau, 0.7, 1)
		-- V253 : jauge pleine qui flamboie, panneau qui pulse, voile doré bref
		local j = jauge
		if j then
			j.Size = UDim2.fromScale(1, 1)
			j.BackgroundColor3 = Color3.new(1, 1, 1)
			TweenService:Create(j, TweenInfo.new(0.9), { BackgroundColor3 = BRAISE }):Play()
			local cadre = j.Parent and j.Parent.Parent
			if cadre and cadre:IsA("GuiObject") then
				SensationsFx.pulser(cadre, SensationsJeu.Entrainement.PulsationPalier)
			end
		end
		SensationsFx.flash(OR, 0.85, 0.5)
	end
end

local function surveiller(player: Player)
	local function etat()
		local st = player:GetAttribute("ForceStation") :: number?
		if st and not suivis[player] then
			commencer(player, st)
			if player == lp then
				ouvrirPanneau()
			end
		elseif not st and suivis[player] then
			finir(player)
			if player == lp then
				fermerPanneau()
			end
		end
	end
	player:GetAttributeChangedSignal("ForceStation"):Connect(etat)
	player:GetAttributeChangedSignal("ForceRep"):Connect(function()
		local sv = suivis[player]
		local n = (player:GetAttribute("ForceRep") :: number?) or 0
		if sv and n > sv.repVu then
			sv.repVu = n
			repValidee(sv)
		end
	end)
	player:GetAttributeChangedSignal("ForceNiveauGagne"):Connect(function()
		local sv = suivis[player]
		local n = (player:GetAttribute("ForceNiveauGagne") :: number?) or 0
		if sv and n > sv.niveauVu then
			sv.niveauVu = n
			niveauGagne(sv)
		end
	end)
	player.CharacterRemoving:Connect(function()
		finir(player)
		if player == lp then
			fermerPanneau()
		end
	end)
	if player == lp then
		for _, a in { "ForceNiveau", "ForceReps", "ForceBesoin", "ForceProgres" } do
			player:GetAttributeChangedSignal(a):Connect(majPanneau)
		end
	end
	etat()
end

function ForceFx.start()
	Players.PlayerAdded:Connect(surveiller)
	for _, p in Players:GetPlayers() do
		surveiller(p)
	end
	Players.PlayerRemoving:Connect(finir)
	UserInputService.LastInputTypeChanged:Connect(function()
		if txtAide then
			txtAide.Text = AIDE[appareil()]
		end
	end)
	-- l'invite de la station est masquée pendant sa propre séance (la touche E sert alors à soulever)
	local function invites(visible: boolean)
		local d = Workspace:FindFirstChild("Monde") or Workspace
		local f = d:FindFirstChild("StationsForce")
		if not f then
			return
		end
		for _, x in f:GetDescendants() do
			if x:IsA("ProximityPrompt") then
				x.Enabled = visible
			end
		end
	end
	-- après l'animation par défaut (Animator) : Stepped écrase les Transform des articulations entraînées
	RunService.Stepped:Connect(function()
		local now = os.clock()
		for _, sv in suivis do
			if not sv.char.Parent then
				continue
			end
			local t = (now - sv.debutRep) / DUREE_REP
			local s, p = courbe(t)
			poser(sv.rig, s, p, math.sin(now * 3))
			placerBarre(sv)
			local f = (sv.player:GetAttribute("ForceProgres") :: number?) or 0
			sv.aura.Rate = 4 + 26 * f
		end
	end)
	local invitesVisibles = true
	RunService.Heartbeat:Connect(function(dt)
		local local_ = suivis[lp]
		if invitesVisibles ~= (local_ == nil) then
			invitesVisibles = local_ == nil
			invites(invitesVisibles)
		end
		if local_ then
			if maintenu then
				envoyerRep()
			end
			-- marcher arrête la séance (après 0,3 s, pour ne pas couper sur un petit glissement)
			local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
			if hum and hum.MoveDirection.Magnitude > 0.5 then
				enMarche += dt
				if enMarche > 0.3 then
					enMarche = 0
					arreter()
				end
			else
				enMarche = 0
			end
		end
	end)
	-- petite secousse de caméra, appliquée APRÈS le script de caméra
	RunService:BindToRenderStep("ForceSecousse", Enum.RenderPriority.Camera.Value + 1, function(dt)
		if secousse > 0.001 then
			local cam = Workspace.CurrentCamera
			if cam then
				cam.CFrame = cam.CFrame
					* CFrame.new((math.random() - 0.5) * secousse, (math.random() - 0.5) * secousse, 0)
			end
			secousse *= math.exp(-dt * 10)
		end
	end)
end

return ForceFx
