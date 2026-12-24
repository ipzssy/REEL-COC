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

local Shared = game.ReplicatedStorage.Shared
local Layout = require(Shared.Config.Layout)
local CFG = require(Shared.Config.PisteDraconique)
local Neon = require(Shared.Util.Neon)
local GameConfig = require(Shared.Config.GameConfig)
local Piste = require(Shared.Logic.PisteDraconique)
local Net = require(Shared.Net)
local Scene = require(script.Parent.Scene)
local Hud = require(script.Parent.Parent.UI.Hud)
local Kit = require(script.Parent.Parent.UI.Kit)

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
				Neon.pour(couleur:Lerp(Color3.new(1, 1, 1), 0.2)), -- Lot 24 (F441) : violets, plus blancs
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
				Neon.OR,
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
	coque.Color = if d.matiere == "Neon" then Neon.pour(couleur) else couleur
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
		local clair = couleur:Lerp(Color3.new(1, 1, 1), 0.55)
		t.Color = if palier >= 5 then Neon.pour(clair) else clair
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

-- V324 (brief §7) : plus de grande fenêtre noire. Seul reste un petit bouton discret « Quitter » ; les gains RÉELS
-- s'animent autour du personnage (chiffres qui montent, éclairs, traînée de vent), l'œuf évolue dans ses bras.
-- Aux tailles du HUD (avant : 34 pixels de haut partout, trop petit pour un doigt).
local function construireUi(clic: () -> ())
	local cle = `{Kit.format} {Kit.rem} {Kit.manette}`
	if ui.cle == cle then
		return
	end
	local ancien = ui.gui
	local g = Kit.creer("ScreenGui", nil, {
		Name = "PisteDraconique",
		ResetOnSpawn = false,
		Enabled = ancien ~= nil and ancien.Enabled,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, -- comme le HUD
		DisplayOrder = 4,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local tel = Kit.tel()
	ui.quitter = Kit.bouton(g, "Quitter", { cle = "Quitter", c = "rouge", t = if tel then 1.4 else 1.25 }, {
		AnchorPoint = Vector2.new(0.5, 0),
		Size = UDim2.fromOffset(Kit.px(if tel then 9 else 8), math.max(42, Kit.px(3))),
	}, clic).o
	ui.gui, ui.cle, ui.haut, ui.ecart = g, cle, Kit.px(Hud.sousNavigation()), Kit.px(0.8)
	g.Parent = lp:WaitForChild("PlayerGui")
	if ancien then
		ancien:Destroy()
	end
end

-- « Quitter » : juste sous Accueil / Sauvage, et sous ce qui s'y trouve déjà (consigne de l'introduction, recherche d'un
-- adversaire, bulle de conseil). Audits F23 et F179 : à 108 pixels fixes, il tombait sur le personnage au téléphone.
local function placerQuitter(hud: Instance?)
	local g = ui.gui
	local y = math.max(ui.haut, (Kit.basBandeau(g) or 0) + ui.ecart)
	local conseil = (hud and hud:FindFirstChild("Tutoriel")) :: GuiObject?
	local bulle = (if conseil and conseil.Visible then conseil:FindFirstChild("Bulle") else nil) :: GuiObject?
	if bulle and bulle.Visible and bulle.AbsolutePosition.Y - g.AbsolutePosition.Y < 0.5 * g.AbsoluteSize.Y then
		y = math.max(y, bulle.AbsolutePosition.Y + bulle.AbsoluteSize.Y - g.AbsolutePosition.Y + ui.ecart)
	end
	ui.quitter.Position = UDim2.new(0.5, 0, 0, y)
end

-- chiffre de gain qui jaillit près du personnage puis monte et s'efface (BillboardGui dans le monde)
local function jaillir(root: BasePart, t: string, couleur: Color3, decal: number)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(170, 44)
	bb.StudsOffsetWorldSpace = Vector3.new(decal, 2.2, 0)
	bb.AlwaysOnTop = true
	bb.LightInfluence = 0
	bb.Adornee = root
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.Font = FONT
	l.TextScaled = true
	l.Text = t
	l.TextColor3 = couleur
	local st = Instance.new("UIStroke")
	st.Thickness = 3
	st.Parent = l
	l.Parent = bb
	bb.Parent = lp:WaitForChild("PlayerGui")
	TweenService:Create(bb, TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		StudsOffsetWorldSpace = Vector3.new(decal * 1.4, 5.2, 0),
	}):Play()
	task.delay(0.8, function()
		TweenService:Create(l, TweenInfo.new(0.6), { TextTransparency = 1 }):Play()
		TweenService:Create(st, TweenInfo.new(0.6), { Transparency = 1 }):Play()
	end)
	task.delay(1.5, function()
		bb:Destroy()
	end)
end

-- éclairs et étincelles au moment du gain (effets réduits si le profil graphique est allégé)
local function eclairs(root: BasePart)
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(Color3.fromRGB(120, 220, 255), Color3.fromRGB(255, 240, 140))
	e.LightEmission = 1
	e.Size = NumberSequence.new(0.7, 0)
	e.Lifetime = NumberRange.new(0.35, 0.7)
	e.Speed = NumberRange.new(8, 16)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Rate = 0
	e.Parent = root
	e:Emit(28)
	task.delay(1, function()
		e:Destroy()
	end)
end

-- traînée de vent derrière le coureur pendant l'entraînement (retirée à la sortie)
local function traineeVent(p: Player, active: boolean)
	local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local ancienne = root:FindFirstChild("TraineeVent")
	if ancienne then
		ancienne:Destroy()
	end
	for _, n in { "VentA", "VentB" } do
		local a = root:FindFirstChild(n)
		if a then
			a:Destroy()
		end
	end
	if not active then
		return
	end
	local a0 = Instance.new("Attachment")
	a0.Name = "VentA"
	a0.Position = Vector3.new(0, 1.1, 0.4)
	a0.Parent = root
	local a1 = Instance.new("Attachment")
	a1.Name = "VentB"
	a1.Position = Vector3.new(0, -1.4, 0.4)
	a1.Parent = root
	local t = Instance.new("Trail")
	t.Name = "TraineeVent"
	t.Attachment0, t.Attachment1 = a0, a1
	t.Lifetime = 0.35
	t.LightEmission = 0.6
	t.Color = ColorSequence.new(Color3.fromRGB(200, 240, 255))
	t.Transparency = NumberSequence.new(0.55, 1)
	t.WidthScale = NumberSequence.new(1, 0.2)
	t.Parent = root
end

local function annoncerGain(n: number)
	local char = lp.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local gagne = math.max(1, (lp:GetAttribute("PisteGain") :: number?) or 1)
	local dv = Piste.vitesse(n, 0, CFG) - Piste.vitesse(n - gagne, 0, CFG) -- gain de vitesse RÉEL (0 au plafond)
	if dv > 0.001 then
		jaillir(
			root,
			"⚡ +" .. string.gsub(string.format("%.1f", dv), "%.", ",") .. " vitesse",
			Color3.fromRGB(120, 225, 255),
			-1.6
		)
	end
	local force = gagne * GameConfig.Upgrades.Strength.PerLevel -- la Force du HUD monte de 2 par niveau
	jaillir(root, "💪 +" .. force .. " force", Color3.fromRGB(255, 170, 120), 1.6)
	eclairs(root)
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
		ui.gui.Enabled = false -- audit F196 : l'arène ou une scène pouvait rallumer « Quitter » après la course
		return
	end
	-- audit F135 : « Quitter » restait affiché par-dessus toutes les fenêtres
	local hud = lp.PlayerGui:FindFirstChild("HUD")
	ui.gui.Enabled = not Scene.occupe()
	placerQuitter(hud)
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
	local function clic()
		Net.event("Piste"):FireServer("quitter")
		suspenduJusqua = os.clock() + 3 -- audit F123 : la course automatique reprenait aussitôt la main
		local i = lp:GetAttribute("PisteBase") :: number?
		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if i and hum then
			hum:MoveTo((centre(i) * CFrame.new(CFG.RayonZone + 3, 0, 0)).Position) -- vers l'allée
		end
	end
	local function preparerUi()
		Hud.avec(function()
			construireUi(clic)
		end)
	end
	preparerUi()
	Hud.Change.Event:Connect(preparerUi) -- HUD reconstruit à une autre taille : le bouton suit
	local function suivre(p: Player)
		local precedent = niveauDe(p)
		p:GetAttributeChangedSignal("Entrainement"):Connect(function()
			traineeVent(p, p:GetAttribute("Entrainement") == "piste")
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
	end)
end

return PisteFx
