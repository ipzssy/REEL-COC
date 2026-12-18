--!strict
-- PISTE DRACONIQUE, côté client (2026-12-18). Purement visuel et confort : le serveur (PisteService) décide seul de la
-- progression. Ce contrôleur :
--   - fait courir AUTOMATIQUEMENT le joueur local autour de la piste (Humanoid:MoveTo, aucun clic) ; dès que le joueur
--     touche aux commandes, la course automatique se suspend et il peut sortir tout de suite (ou bouton « Quitter ») ;
--   - affiche, pour TOUS les joueurs qui s'entraînent : l'œuf d'entraînement évolutif dans les bras (taille, couleur,
--     matière selon le niveau), la pose des bras, une traînée élémentaire et du vent ;
--   - joue les sons synchronisés (foulées selon la distance parcourue, passage de niveau) ;
--   - montre l'interface : niveau, barre de progression, vitesse actuelle, capacité de transport, gains animés.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local Layout = require(Shared.Config.Layout)
local CFG = require(Shared.Config.PisteDraconique)
local Piste = require(Shared.Logic.PisteDraconique)
local Net = require(Shared.Net)
local State = require(script.Parent.State)

local PisteFx = {}
local lp = Players.LocalPlayer
local A = CFrame.Angles
local FONT = Enum.Font.FredokaOne

type Suivi = { oeuf: Model?, palier: number, trace: Trail?, vent: ParticleEmitter?, att: { Attachment } }
local suivis: { [Player]: Suivi } = {}

local function son(id: string, volume: number, vitesse: number)
	if id == "" then
		return
	end
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = volume
	s.PlaybackSpeed = vitesse
	s.SoundGroup = SoundService:FindFirstChild("Effets") :: SoundGroup?
	s.Parent = SoundService
	s:Play()
	s.Ended:Once(function()
		s:Destroy()
	end)
end

local function centre(i: number): CFrame
	return Layout.Bases[i] * CFrame.new(Layout.Local.Piste)
end

local function niveauDe(p: Player): number
	return (p:GetAttribute("PisteNiveau") :: number?) or 0
end

-- ===== Œuf d'entraînement évolutif =====
-- 2026-12-18 nuit (corrections groupées) : six œufs aux SILHOUETTES distinctes, pas seulement des couleurs.
-- 1 pierre : coque nue fendillée · 2 mousse : feuilles · 3 givre : pointes de glace · 4 améthyste : cristaux ·
-- 5 or : deux anneaux runiques · 6 braise : cornes et flammes.
local function piece(
	m: Model,
	coque: BasePart,
	nom: string,
	taille: Vector3,
	cf: CFrame,
	c: Color3,
	mat: Enum.Material,
	forme: Enum.PartType?
): BasePart
	local t = Instance.new("Part")
	t.Name = nom
	t.Size = taille
	t.Color = c
	t.Material = mat
	if forme then
		t.Shape = forme
	end
	t.CanCollide, t.CanQuery, t.CanTouch, t.Massless = false, false, false, true
	t.CastShadow = false
	local w = Instance.new("Weld")
	w.Part0, w.Part1 = coque, t
	w.C0 = cf
	w.Parent = t
	t.Parent = m
	return t
end

local function ornements(m: Model, coque: BasePart, palier: number, k: number, couleur: Color3)
	local r = 0.6 * k
	local h = 0.77 * k
	if palier == 1 then
		for i = 1, 3 do -- fissures sombres
			piece(
				m,
				coque,
				"Fissure",
				Vector3.new(0.05, 0.45 * k, 0.03),
				CFrame.Angles(0, i * 2.1, 0) * CFrame.new(0, 0.1 * i - 0.1, -r) * CFrame.Angles(0, 0, 0.5 * i),
				Color3.fromRGB(70, 64, 58),
				Enum.Material.Slate
			)
		end
	elseif palier == 2 then
		for i = 1, 5 do -- feuilles enroulées
			local f = Instance.new("WedgePart")
			f.Name = "Feuille"
			f.Size = Vector3.new(0.06, 0.5 * k, 0.3 * k)
			f.Color = Color3.fromRGB(70, 170, 60)
			f.Material = Enum.Material.Grass
			f.CanCollide, f.CanQuery, f.CanTouch, f.Massless = false, false, false, true
			local w = Instance.new("Weld")
			w.Part0, w.Part1 = coque, f
			w.C0 = CFrame.Angles(0, i * 1.26, 0) * CFrame.new(0, -0.25 * k, -r * 0.95) * CFrame.Angles(-0.4, 0, 0)
			w.Parent = f
			f.Parent = m
		end
	elseif palier == 3 then
		for i = 1, 6 do -- pointes de glace
			local a = i * 1.05
			piece(
				m,
				coque,
				"Glace",
				Vector3.new(0.14, 0.55 * k, 0.14),
				CFrame.Angles(0, a, 0) * CFrame.new(0, 0.15 * k, -r * 0.92) * CFrame.Angles(-1.0, 0, 0),
				Color3.fromRGB(200, 240, 255),
				Enum.Material.Glass
			)
		end
		piece(
			m,
			coque,
			"Glace",
			Vector3.new(0.16, 0.5 * k, 0.16),
			CFrame.new(0, h, 0),
			Color3.fromRGB(220, 248, 255),
			Enum.Material.Glass
		)
	elseif palier == 4 then
		for i = 1, 4 do -- cristaux violets
			piece(
				m,
				coque,
				"Cristal",
				Vector3.new(0.2, 0.7 * k, 0.2),
				CFrame.Angles(0, i * 1.57 + 0.4, 0) * CFrame.new(0, 0.35 * k, -r * 0.7) * CFrame.Angles(-0.55, 0, 0.2),
				couleur:Lerp(Color3.new(1, 1, 1), 0.2),
				Enum.Material.Neon
			)
		end
	elseif palier == 5 then
		for i = 0, 1 do -- deux anneaux runiques dorés (tournent avec l'œuf)
			local an = piece(
				m,
				coque,
				"Anneau",
				Vector3.new(0.08, 1.5 * k, 1.5 * k),
				CFrame.Angles(0, i * 1.57, 0.35 + 0.5 * i),
				Color3.fromRGB(255, 214, 80),
				Enum.Material.Neon,
				Enum.PartType.Cylinder
			)
			an.Transparency = 0.15
			local trou = Instance.new("SpecialMesh")
			trou.MeshType = Enum.MeshType.Cylinder
			trou.Scale = Vector3.new(1, 1, 1)
			trou.Parent = an
		end
	elseif palier >= 6 then
		for sx = -1, 1, 2 do -- cornes de braise
			piece(
				m,
				coque,
				"Corne",
				Vector3.new(0.16, 0.6 * k, 0.16),
				CFrame.new(0.28 * k * sx, h * 0.8, 0) * CFrame.Angles(0, 0, -0.45 * sx),
				Color3.fromRGB(40, 20, 16),
				Enum.Material.Basalt
			)
		end
		local feu = Instance.new("Fire")
		feu.Color = couleur
		feu.SecondaryColor = Color3.fromRGB(255, 220, 90)
		feu.Size = 2.5 * k
		feu.Heat = 6
		feu.Parent = coque
	end
	if palier >= 2 then -- traînée de vent derrière l'œuf
		local a0 = Instance.new("Attachment")
		a0.Position = Vector3.new(-0.5 * k, 0, 0)
		a0.Parent = coque
		local a1 = Instance.new("Attachment")
		a1.Position = Vector3.new(0.5 * k, 0, 0)
		a1.Parent = coque
		local tr = Instance.new("Trail")
		tr.Attachment0, tr.Attachment1 = a0, a1
		tr.Color = ColorSequence.new(couleur)
		tr.LightEmission = 0.7
		tr.Lifetime = 0.25 + 0.05 * palier
		tr.Transparency = NumberSequence.new(0.35, 1)
		tr.MinLength = 0.2
		tr.Parent = coque
	end
end

local function creerOeuf(root: BasePart, palier: number): Model
	local d = CFG.Oeufs[palier]
	local couleur = Color3.fromHex(d.couleur)
	local m = Instance.new("Model")
	m.Name = "OeufEntrainement"
	local coque = Instance.new("Part")
	coque.Name = "Coque"
	coque.Shape = Enum.PartType.Ball
	coque.Size = Vector3.new(1.2, 1.2, 1.2) * d.taille
	coque.Color = couleur
	coque.Material = (Enum.Material :: any)[d.matiere] or Enum.Material.SmoothPlastic
	coque.CanCollide, coque.CanQuery, coque.CanTouch, coque.Massless = false, false, false, true
	coque.CastShadow = false
	coque.Parent = m
	local forme = Instance.new("SpecialMesh") -- œuf : un peu plus haut que large
	forme.MeshType = Enum.MeshType.Sphere
	forme.Scale = Vector3.new(1, 1.28, 1)
	forme.Parent = coque
	-- taches (texture de l'œuf), plus claires que la coque
	for k = 1, 5 do
		local t = Instance.new("Part")
		t.Name = "Tache"
		t.Shape = Enum.PartType.Ball
		t.Size = Vector3.new(0.28, 0.28, 0.28) * d.taille * (0.8 + 0.12 * k % 3)
		t.Color = couleur:Lerp(Color3.new(1, 1, 1), 0.55)
		t.Material = if palier >= 5 then Enum.Material.Neon else Enum.Material.SmoothPlastic
		t.CanCollide, t.CanQuery, t.CanTouch, t.Massless = false, false, false, true
		t.CastShadow = false
		local a = k * 2.4
		local cf = CFrame.Angles(0, a, 0) * CFrame.Angles(0.9 * math.sin(k * 1.7), 0, 0)
		local w = Instance.new("Weld")
		w.Part0, w.Part1 = coque, t
		w.C0 = cf * CFrame.new(0, 0, -0.53 * d.taille)
		w.Parent = t
		t.Parent = m
	end
	if palier >= 3 then
		local l = Instance.new("PointLight")
		l.Color = couleur
		l.Range = 6 + palier
		l.Brightness = 0.6 + 0.15 * palier
		l.Parent = coque
	end
	if palier >= 4 then
		local e = Instance.new("ParticleEmitter")
		e.Color = ColorSequence.new(couleur)
		e.LightEmission = 0.8
		e.Rate = 6 + 3 * palier
		e.Lifetime = NumberRange.new(0.4, 0.8)
		e.Speed = NumberRange.new(0.5, 1.5)
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.18), NumberSequenceKeypoint.new(1, 0) })
		e.SpreadAngle = Vector2.new(180, 180)
		e.Parent = coque
	end
	ornements(m, coque, palier, d.taille, couleur)
	local w = Instance.new("Weld")
	w.Name = "Porte"
	w.Part0, w.Part1 = root, coque
	w.C0 = CFrame.new(0, 0.1, -1.25)
	w.Parent = coque
	m.PrimaryPart = coque
	m.Parent = root.Parent
	return m
end

local function retirer(p: Player)
	local s = suivis[p]
	if not s then
		return
	end
	if s.oeuf then
		s.oeuf:Destroy()
	end
	for _, a in s.att do
		a:Destroy()
	end
	suivis[p] = nil
end

local function equiper(p: Player)
	local char = p.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local palier = Piste.palierOeuf(niveauDe(p), CFG.Oeufs)
	local couleur = Color3.fromHex(CFG.Oeufs[palier].couleur)
	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(0, -1.1, 0.5)
	a0.Parent = root
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(0, 0.9, 0.5)
	a1.Parent = root
	local trace = Instance.new("Trail")
	trace.Attachment0, trace.Attachment1 = a0, a1
	trace.Color = ColorSequence.new(couleur, Color3.new(1, 1, 1))
	trace.LightEmission = 0.7
	trace.Lifetime = 0.35 + 0.02 * palier
	trace.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) })
	trace.WidthScale = NumberSequence.new(1, 0.2)
	trace.Parent = root
	local av = Instance.new("Attachment")
	av.Position = Vector3.new(0, 0.2, -1.6)
	av.Parent = root
	local vent = Instance.new("ParticleEmitter")
	vent.Color = ColorSequence.new(Color3.fromRGB(235, 245, 255))
	vent.LightEmission = 0.4
	vent.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) })
	vent.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.08), NumberSequenceKeypoint.new(1, 0.02) })
	vent.Lifetime = NumberRange.new(0.25, 0.45)
	vent.Speed = NumberRange.new(14, 20)
	vent.Rate = 18
	vent.SpreadAngle = Vector2.new(25, 25)
	vent.EmissionDirection = Enum.NormalId.Back
	vent.Parent = av
	suivis[p] = { oeuf = creerOeuf(root, palier), palier = palier, trace = trace, vent = vent, att = { a0, a1, av } }
end

-- ===== Pose des bras (porter l'œuf) : après l'Animator, sur les seules épaules et coudes =====
local function motor(char: Model, partie: string, nom: string): Motor6D?
	local p = char:FindFirstChild(partie)
	return p and p:FindFirstChild(nom) :: Motor6D?
end

local function poserBras(char: Model)
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum and hum.RigType == Enum.HumanoidRigType.R15 then
		local d, g = motor(char, "RightUpperArm", "RightShoulder"), motor(char, "LeftUpperArm", "LeftShoulder")
		local cd, cg = motor(char, "RightLowerArm", "RightElbow"), motor(char, "LeftLowerArm", "LeftElbow")
		if d then
			d.Transform = A(1.05, 0, 0.42)
		end
		if g then
			g.Transform = A(1.05, 0, -0.42)
		end
		if cd then
			cd.Transform = A(0.55, 0, 0)
		end
		if cg then
			cg.Transform = A(0.55, 0, 0)
		end
	else
		local d, g = motor(char, "Torso", "Right Shoulder"), motor(char, "Torso", "Left Shoulder")
		if d then
			d.Transform = A(0, 0, 1.35)
		end
		if g then
			g.Transform = A(0, 0, -1.35)
		end
	end
end

-- ===== Interface =====
local ui: { [string]: any } = {}

local function texte(parent: Instance, t: string, pos: UDim2, taille: UDim2, couleur: Color3, max: number): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position, l.Size = pos, taille
	l.Font = FONT
	l.Text = t
	l.TextColor3 = couleur
	l.TextScaled = true
	l.TextXAlignment = Enum.TextXAlignment.Left
	local c = Instance.new("UITextSizeConstraint")
	c.MaxTextSize = max
	c.Parent = l
	local st = Instance.new("UIStroke")
	st.Thickness = 2.5
	st.Parent = l
	l.Parent = parent
	return l
end

local function construireUi()
	local g = Instance.new("ScreenGui")
	g.Name = "PisteDraconique"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = false
	g.Enabled = false
	g.DisplayOrder = 4
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0)
	f.Position = UDim2.new(0.5, 0, 0, 96)
	f.Size = UDim2.fromOffset(390, 150)
	f.BackgroundColor3 = Color3.fromRGB(46, 30, 20)
	f.BackgroundTransparency = 0.08
	f.Parent = g
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0, 14)
	coin.Parent = f
	local bord = Instance.new("UIStroke")
	bord.Thickness = 3
	bord.Color = Color3.fromRGB(255, 190, 70)
	bord.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	bord.Parent = f
	local echelle = Instance.new("UIScale")
	echelle.Parent = f
	ui.echelle = echelle
	texte(f, "PISTE DRACONIQUE", UDim2.fromOffset(14, 8), UDim2.fromOffset(230, 26), Color3.fromRGB(255, 214, 120), 26)
	ui.niveau = texte(f, "NIV. 0", UDim2.fromOffset(250, 8), UDim2.fromOffset(126, 26), Color3.new(1, 1, 1), 26)
	ui.niveau.TextXAlignment = Enum.TextXAlignment.Right
	local fond = Instance.new("Frame")
	fond.Position, fond.Size = UDim2.fromOffset(14, 42), UDim2.fromOffset(362, 22)
	fond.BackgroundColor3 = Color3.fromRGB(20, 12, 8)
	fond.Parent = f
	local c2 = Instance.new("UICorner")
	c2.CornerRadius = UDim.new(0.5, 0)
	c2.Parent = fond
	local barre = Instance.new("Frame")
	barre.Size = UDim2.fromScale(0, 1)
	barre.BackgroundColor3 = Color3.fromRGB(255, 170, 60)
	barre.Parent = fond
	local c3 = Instance.new("UICorner")
	c3.CornerRadius = UDim.new(0.5, 0)
	c3.Parent = barre
	ui.barre = barre
	ui.pct = texte(fond, "0 %", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), Color3.new(1, 1, 1), 18)
	ui.pct.TextXAlignment = Enum.TextXAlignment.Center
	ui.vitesse = texte(f, "", UDim2.fromOffset(14, 72), UDim2.fromOffset(362, 24), Color3.fromRGB(140, 230, 255), 22)
	ui.force = texte(f, "", UDim2.fromOffset(14, 98), UDim2.fromOffset(250, 40), Color3.fromRGB(255, 150, 140), 20)
	ui.force.TextWrapped = true
	local q = Instance.new("TextButton")
	q.Name = "Quitter"
	q.Position, q.Size = UDim2.fromOffset(272, 104), UDim2.fromOffset(104, 34)
	q.BackgroundColor3 = Color3.fromRGB(220, 70, 60)
	q.Font = FONT
	q.Text = "Quitter"
	q.TextColor3 = Color3.new(1, 1, 1)
	q.TextScaled = true
	q.Parent = f
	local c4 = Instance.new("UICorner")
	c4.CornerRadius = UDim.new(0, 10)
	c4.Parent = q
	local s4 = Instance.new("UIStroke")
	s4.Thickness = 2
	s4.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s4.Parent = q
	ui.quitter = q
	-- gain animé au passage de niveau
	local gain = texte(g, "", UDim2.fromScale(0.5, 0.42), UDim2.fromOffset(520, 90), Color3.fromRGB(255, 220, 90), 60)
	gain.AnchorPoint = Vector2.new(0.5, 0.5)
	gain.TextXAlignment = Enum.TextXAlignment.Center
	gain.TextTransparency = 1
	gain.Visible = false
	ui.gain = gain
	ui.gui = g
	g.Parent = lp:WaitForChild("PlayerGui")
end

local function majUi()
	local n = niveauDe(lp)
	local pr = (lp:GetAttribute("PisteProgres") :: number?) or 0
	ui.niveau.Text = if n >= CFG.Max then "NIV. " .. n .. " MAX" else "NIV. " .. n
	ui.barre.Size = UDim2.fromScale(if n >= CFG.Max then 1 else pr, 1)
	ui.barre.BackgroundColor3 = Color3.fromHex(CFG.Oeufs[Piste.palierOeuf(n, CFG.Oeufs)].couleur)
	ui.pct.Text = if n >= CFG.Max then "Maximum" else math.floor(pr * 100) .. " %"
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local vit = if hum then hum.WalkSpeed else 0
	local s = State.Current
	local force = if s then tonumber(s.strength) or 0 else 0
	ui.vitesse.Text = string.gsub(string.format("Vitesse : %.1f studs/s", vit), "%.", ",")
	ui.force.Text = string.format("Force %d · porte %d kg sans ralentir", n, math.floor(force * 0.5))
	local cam = Workspace.CurrentCamera
	ui.echelle.Scale = if cam then math.clamp(cam.ViewportSize.X / 1000, 0.62, 1) else 1
end

local derniereAnnonce = 0
local function annoncerGain(n: number)
	local g: TextLabel = ui.gain
	local vit = Piste.vitesse(n, 0, CFG)
	local v = string.gsub(string.format("%.1f", vit), "%.", ",")
	g.Text = string.format("NIVEAU %d !\nForce %d · Vitesse +%s", n, n, v)
	g.Visible = true
	g.TextTransparency = 0
	g.Size = UDim2.fromOffset(260, 45)
	TweenService:Create(g, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(520, 90) }):Play()
	local contour = g:FindFirstChildOfClass("UIStroke")
	if contour then
		contour.Transparency = 0
	end
	local jeton = os.clock()
	derniereAnnonce = jeton
	task.delay(1.6, function()
		TweenService:Create(g, TweenInfo.new(0.5), { TextTransparency = 1 }):Play()
		if contour then
			TweenService:Create(contour, TweenInfo.new(0.5), { Transparency = 1 }):Play()
		end
		task.wait(0.55)
		if derniereAnnonce == jeton then
			g.Visible = false -- le contour ne suit pas TextTransparency : on masque le texte à la fin
		end
	end)
	son(CFG.SonNiveau, 0.7, 1)
end

-- ===== Course automatique du joueur local =====
local controles: any = nil
local suspenduJusqua = 0
local derniere: Vector3? = nil
local parcours = 0

local function vecteurJoueur(): Vector3
	if not controles then
		local ok, pm = pcall(function()
			return (require :: any)(lp:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
		end)
		controles = if ok then pm:GetControls() else false
	end
	if controles then
		return controles:GetMoveVector()
	end
	return Vector3.zero
end

local function courir(dt: number)
	local i = lp:GetAttribute("PisteBase") :: number?
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not i or not hum or not root or lp:GetAttribute("Entrainement") ~= "piste" then
		derniere = nil
		return
	end
	local now = os.clock()
	if vecteurJoueur().Magnitude > 0.1 then
		suspenduJusqua = now + 1.2 -- le joueur reprend la main : il peut sortir tout de suite
	end
	if now >= suspenduJusqua then
		local c = centre(i)
		local rel = c:PointToObjectSpace(root.Position)
		local a = math.atan2(rel.Z, rel.X) + 0.55 -- un peu en avant sur le cercle
		hum:MoveTo((c * CFrame.new(math.cos(a) * CFG.RayonCourse, 0, math.sin(a) * CFG.RayonCourse)).Position)
	end
	-- course originale : l'œuf serré contre le torse rebondit à chaque foulée et tourne lentement sur lui-même
	local oeuf = char:FindFirstChild("OeufEntrainement")
	local coque = oeuf and oeuf:FindFirstChild("Coque")
	local porte = coque and coque:FindFirstChild("Porte") :: Weld?
	if porte then
		local t = now * 9
		porte.C0 = CFrame.new(0, 0.1 + 0.12 * math.abs(math.sin(t)), -1.25)
			* CFrame.Angles(0.12 * math.sin(t), now * 1.5, 0)
	end
	-- foulées synchronisées avec la distance réellement parcourue
	local pos = root.Position
	if derniere then
		parcours += Vector2.new(pos.X - derniere.X, pos.Z - derniere.Z).Magnitude
		if parcours >= 3.4 then
			parcours = 0
			-- son propre à chaque œuf : plus l'œuf est évolué, plus la foulée est grave et puissante
			local palier = Piste.palierOeuf(niveauDe(lp), CFG.Oeufs)
			son(CFG.SonFoulee, 0.2 + 0.03 * palier, 1.65 - 0.08 * palier + math.random() * 0.15)
		end
	end
	derniere = pos
end

function PisteFx.start()
	construireUi()
	ui.quitter.Activated:Connect(function()
		Net.event("Piste"):FireServer("quitter")
		local i = lp:GetAttribute("PisteBase") :: number?
		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if i and hum then
			hum:MoveTo((centre(i) * CFrame.new(CFG.RayonZone + 3, 0, 0)).Position) -- vers l'allée
		end
	end)
	local function suivre(p: Player)
		local precedent = niveauDe(p)
		p:GetAttributeChangedSignal("Entrainement"):Connect(function()
			if p:GetAttribute("Entrainement") == "piste" then
				equiper(p)
			else
				retirer(p)
				if p == lp then
					local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
					local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
					if hum and root and os.clock() >= suspenduJusqua then
						hum:MoveTo(root.Position) -- arrête la course automatique
					end
				end
			end
			if p == lp then
				ui.gui.Enabled = p:GetAttribute("Entrainement") == "piste"
			end
		end)
		p:GetAttributeChangedSignal("PisteNiveau"):Connect(function()
			local n = niveauDe(p)
			if n > precedent and suivis[p] then
				local palier = Piste.palierOeuf(n, CFG.Oeufs)
				local s = suivis[p]
				if palier ~= s.palier then -- l'œuf évolue : nouveau, qui grossit
					retirer(p)
					equiper(p)
					local o = suivis[p] and suivis[p].oeuf
					local coque = o and o.PrimaryPart
					if coque then
						local fin = coque.Size
						coque.Size = fin * 0.4
						TweenService:Create(coque, TweenInfo.new(0.6, Enum.EasingStyle.Elastic), { Size = fin }):Play()
					end
				end
				if p == lp then
					annoncerGain(n)
				end
			end
			precedent = n
		end)
		p.CharacterRemoving:Connect(function()
			retirer(p)
		end)
		if p:GetAttribute("Entrainement") == "piste" then
			equiper(p)
		end
	end
	Players.PlayerAdded:Connect(suivre)
	for _, p in Players:GetPlayers() do
		suivre(p)
	end
	Players.PlayerRemoving:Connect(retirer)
	RunService.Stepped:Connect(function()
		for p in suivis do
			if p.Character then
				poserBras(p.Character)
			end
		end
	end)
	RunService.Heartbeat:Connect(function(dt)
		courir(dt)
		if ui.gui.Enabled then
			majUi()
		end
	end)
end

return PisteFx
