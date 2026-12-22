--!strict
-- V324 (brief §1 et §3) : INTRODUCTION guidée, côté client. Le serveur (IntroService) décide de l'étape et la publie
-- dans l'attribut « IntroEtape » ; ce client ne fait que montrer le chemin, UNE aide à la fois, sans grande fenêtre :
--   oeuf / fuite / couveuse : chemin de lumière au sol (CheminSol) + halo et colonne sur la cible ;
--   monter                   : halo sur le bouton « Monture » du HUD (aucune fenêtre) ;
--   envol                    : trois anneaux lumineux devant la base ; les traverser sur sa monture envoie
--                              Intro("anneaux") (le serveur vérifie la monture) ;
--   piste                    : se poser, descendre, puis courir : chemin de lumière vers la piste d'entraînement.
-- Petite bulle discrète en haut (une phrase), bouton « Passer » (donne aussi le dragon, une seule fois, côté serveur),
-- bouton « Aides » qui masque les repères visuels.
--
-- Audit avant lancement (2026-12-22), corrections :
--   F1  : plan d'ouverture (3 s) de l'œuf qui brille jusqu'au joueur, tourné vers la sortie ; coupé dès qu'il bouge ;
--   F2  : le chemin sort par la porte, suit la route et passe sous l'arche (avant : tout droit à travers les murs) ;
--   F15 : anneaux devant la base, caméra tournée vers le premier, faisceau vers le suivant, touche affichée ;
--   F16 : consigne en trois temps après les anneaux (se poser, descendre, courir) ;
--   F17 : la bulle se cache quand un menu est ouvert ;
--   F68 : seul un nid AU SOL est proposé (depuis les bases de droite, le plus proche était un nid perché à 33 studs).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage:WaitForChild("Shared")
local Appareil = require(Shared.Util.Appareil)
local Net = require(Shared.Net)
local Layout = require(Shared.Config.Layout)
local CheminLumiere = require(Shared.Logic.CheminLumiere)
local CheminSol = require(script.Parent.CheminSol)
local Nids = require(script.Parent.Nids)
local State = require(script.Parent.State)
local Hud = require(script.Parent.Parent.UI.Hud)
local Kit = require(script.Parent.Parent.UI.Kit)

local IntroFx = {}

local lp = Players.LocalPlayer
local OR = Color3.fromRGB(255, 214, 90)
local SON_ETAPE = "rbxassetid://121247814490694" -- son ORIGINAL déjà téléversé (passage de niveau)

-- Commandes nommées selon l'appareil utilisé
type Commandes = { monter: string, descendre: string, decoller: string, atterrir: string, vol: string }
local COMMANDES: { [string]: Commandes } = {
	clavier = {
		monter = "touche G",
		descendre = "touche G",
		decoller = "touche F",
		atterrir = "touche F",
		vol = "Espace monte, C descend",
	},
	manette = {
		monter = "bouton Y",
		descendre = "croix vers le bas",
		decoller = "bouton Y",
		atterrir = "bouton Y",
		vol = "A monte, B descend",
	},
	tactile = {
		monter = "bouton « Monture »",
		descendre = "bouton « Monture »",
		decoller = "bouton « Voler »",
		atterrir = "bouton « Atterrir »",
		vol = "« Monter » et « Descendre »",
	},
}

local etat = {
	etape = nil :: string?,
	aides = true,
	gui = nil :: ScreenGui?,
	bulle = nil :: TextLabel?,
	cadre = nil :: Frame?,
	anneauBouton = nil :: Frame?, -- halo posé autour d'un bouton de l'écran
	repere = nil :: Instance?, -- dossier des repères de l'étape (détruit à chaque changement)
	cible = nil :: BasePart?,
	invite = nil :: ProximityPrompt?, -- invite de l'œuf visé (l'œuf peut être pris par un autre joueur)
	route = nil :: { CheminLumiere.P }?, -- chemin au sol de l'étape
	guide = nil :: Beam?, -- faisceau vers le prochain anneau
	anneaux = {} :: { BasePart },
	prochain = 1,
	envoye = false,
	camera = false, -- plan de caméra en cours (la caméra lui appartient)
	bravo = 0, -- horloge de fin du message de félicitations
}

local function appareil(): string
	if Kit.manette then
		return "manette"
	end
	return if Appareil.tactile() then "tactile" else "clavier"
end

local function horsBase(): boolean
	local i = lp:GetAttribute("BaseIndex") :: number?
	local b = i and Layout.Bases[i]
	local racine = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not b or not racine then
		return false
	end
	local p = b:PointToObjectSpace(racine.Position)
	return math.max(math.abs(p.X), math.abs(p.Z)) > CheminLumiere.Mur
end

-- La phrase de l'étape, selon ce que le joueur est en train de faire
local function consigne(): string
	local e = etat.etape
	local c = COMMANDES[appareil()]
	local monte = lp:GetAttribute("Monture") ~= nil
	local vole = lp:GetAttribute("EnVol") == true
	if e == "oeuf" then
		return "Suis le chemin doré jusqu'à l'œuf qui brille !"
	elseif e == "fuite" then
		return "Le gardien se réveille ! Rapporte l'œuf dans ta base !"
	elseif e == "couveuse" then
		return "Pose l'œuf dans l'incubateur."
	elseif e == "incubation" then
		return "L'œuf va éclore…"
	elseif e == "monter" then
		return `Ton dragon est né ! Monte sur son dos : {c.monter}.`
	elseif e == "envol" then
		if not monte then
			return `Remonte sur ton dragon : {c.monter}.`
		elseif not vole then
			return `Décolle : {c.decoller} !`
		end
		return `Traverse les anneaux d'or : {math.min(etat.prochain, 3)} / 3 ({c.vol})`
	elseif e == "piste" then
		if vole then
			return `Bien joué ! Reviens te poser dans ta base : {c.atterrir}.`
		elseif monte then
			return `Descends de ton dragon : {c.descendre}.`
		elseif horsBase() then -- posé hors des murs : le chemin doré les contourne
			return "Suis le chemin doré jusqu'à la piste de ta base !"
		end
		return "Cours sur la piste : tu deviens plus rapide !"
	end
	return ""
end

local function dossier(): Folder
	local f = Instance.new("Folder")
	f.Name = "IntroReperes"
	f.Parent = Workspace.CurrentCamera
	return f
end

local function nettoyer()
	if etat.repere then
		etat.repere:Destroy()
		etat.repere = nil
	end
	etat.cible = nil
	etat.invite = nil
	etat.route = nil
	if etat.guide then
		local a0 = etat.guide.Attachment0
		if a0 then
			a0:Destroy()
		end
		etat.guide = nil
	end
	CheminSol.ranger("intro")
	table.clear(etat.anneaux)
	etat.prochain = 1
	etat.envoye = false
end

local function baseCf(): CFrame?
	local i = lp:GetAttribute("BaseIndex") :: number?
	return if i and Layout.Bases[i] then Layout.Bases[i] else nil
end

-- point invisible servant d'ancre au chemin de lumière et au halo
local function ancre(parent: Instance, pos: Vector3): BasePart
	local p = Instance.new("Part")
	p.Name = "Cible"
	p.Size = Vector3.new(1, 1, 1)
	p.Transparency = 1
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.Position = pos
	p.Parent = parent
	return p
end

-- repère d'une base : (x local, z local) -> position du monde (points de passage de Logic/CheminLumiere)
local function reperes(b: CFrame): CheminLumiere.Monde
	return function(x: number, z: number): CheminLumiere.P
		local p = (b * CFrame.new(x, 0, z)).Position
		return { x = p.X, z = p.Z }
	end
end

-- colonne de lumière sur la cible : visible de loin, par-dessus les murs. Audit : un cylindre au néon se lisait comme une
-- poutre jaune ; deux faisceaux (cœur fin, halo large) qui s'effacent vers le ciel.
local function colonne(cible: BasePart)
	local pied, haut = Instance.new("Attachment"), Instance.new("Attachment")
	haut.Position = Vector3.new(0, 64, 0)
	pied.Parent, haut.Parent = cible, cible
	for _, c in { { 1.2, 0.8, 0.2 }, { 5.5, 4, 0.74 } } do
		local b = Instance.new("Beam")
		b.Name = "Colonne"
		b.Attachment0, b.Attachment1 = pied, haut
		b.FaceCamera = true
		b.LightEmission, b.LightInfluence = 1, 0
		b.Color = ColorSequence.new(OR:Lerp(Color3.new(1, 1, 1), 0.35), OR)
		b.Width0, b.Width1 = c[1], c[2]
		b.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, c[3]),
			NumberSequenceKeypoint.new(0.5, c[3] + (1 - c[3]) * 0.4),
			NumberSequenceKeypoint.new(1, 1),
		})
		b.Parent = cible
	end
end

-- V324 (corrections) : le PREMIER œuf est spectaculaire et reconnaissable de loin, de jour comme de nuit :
-- grande lumière dorée, gerbe d'étincelles, anneau lumineux qui tourne, rayons qui montent vers le ciel
local function premierOeuf(parent: Instance, c: BasePart)
	local l = Instance.new("PointLight")
	l.Color = OR
	l.Brightness = 5
	l.Range = 30
	l.Shadows = false
	l.Parent = c
	TweenService:Create(l, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
		Brightness = 2,
		Range = 22,
	}):Play()
	local pe = Instance.new("ParticleEmitter")
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Color = ColorSequence.new(OR, Color3.new(1, 1, 1))
	pe.LightEmission = 1
	pe.Rate = 30
	pe.Lifetime = NumberRange.new(1, 1.8)
	pe.Speed = NumberRange.new(3, 7)
	pe.SpreadAngle = Vector2.new(35, 35)
	pe.EmissionDirection = Enum.NormalId.Top
	pe.Acceleration = Vector3.new(0, -3, 0)
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0) })
	pe.Parent = c
	local anneau = Instance.new("Part")
	anneau.Name = "AnneauPremierOeuf"
	anneau.Shape = Enum.PartType.Cylinder
	anneau.Size = Vector3.new(0.25, 7, 7)
	anneau.Material = Enum.Material.Neon
	anneau.Color = OR
	anneau.Transparency = 0.35
	anneau.Anchored, anneau.CanCollide, anneau.CanQuery, anneau.CanTouch, anneau.CastShadow =
		true, false, false, false, false
	anneau.CFrame = CFrame.new(c.Position - Vector3.new(0, 0.6, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	anneau.Parent = parent
	local trou = anneau:Clone()
	trou.Name = "AnneauInterieur"
	trou.Size = Vector3.new(0.3, 5.6, 5.6)
	trou.Color = Color3.new(1, 1, 1)
	trou.Transparency = 0.75
	trou.Parent = parent
	local t0 = os.clock()
	local con
	con = RunService.RenderStepped:Connect(function()
		if not anneau.Parent then
			con:Disconnect()
			return
		end
		local k = os.clock() - t0
		local s = 1 + 0.12 * math.sin(k * 4)
		anneau.Size = Vector3.new(0.25, 7 * s, 7 * s)
		anneau.CFrame = CFrame.new(c.Position + Vector3.new(0, -0.6 + 0.3 * math.sin(k * 2), 0))
			* CFrame.Angles(0, k * 1.5, math.pi / 2)
		trou.CFrame = anneau.CFrame
	end)
	local rayons = Instance.new("ParticleEmitter")
	rayons.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	rayons.Color = ColorSequence.new(OR)
	rayons.LightEmission = 1
	rayons.Rate = 6
	rayons.Lifetime = NumberRange.new(2.2, 2.6)
	rayons.Speed = NumberRange.new(10, 14)
	rayons.SpreadAngle = Vector2.new(4, 4)
	rayons.EmissionDirection = Enum.NormalId.Top
	rayons.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.6), NumberSequenceKeypoint.new(1, 0.2) })
	rayons.Parent = c
end

-- V324 corrections : couveuse SPECTACULAIRE pendant les 5 s d'incubation du premier œuf (aucun texte à lire) :
-- lumière qui enfle, colonne dorée qui monte, tourbillon d'étincelles qui s'accélère, gros chiffres 5…1 au centre.
local function couveuseSpectacle(parent: Instance, inc: Instance)
	local p = if inc:IsA("BasePart") then inc else inc:FindFirstChildWhichIsA("BasePart", true)
	if not p then
		return
	end
	local pret = (inc:GetAttribute("ReadyAt") or p:GetAttribute("ReadyAt")) :: number?
	local fin = if type(pret) == "number" then pret else Workspace:GetServerTimeNow() + 5
	local duree = math.max(0.5, fin - Workspace:GetServerTimeNow())
	local base = p.Position + Vector3.new(0, p.Size.Y / 2, 0)
	local a = Instance.new("Part")
	a.Name = "CouveuseLumiere"
	a.Size = Vector3.one * 0.2
	a.Transparency = 1
	a.Anchored, a.CanCollide, a.CanQuery, a.CanTouch, a.CastShadow = true, false, false, false, false
	a.CFrame = CFrame.new(base + Vector3.new(0, 1.5, 0))
	a.Parent = parent
	local l = Instance.new("PointLight")
	l.Color = OR
	l.Brightness = 1
	l.Range = 12
	l.Shadows = false
	l.Parent = a
	TweenService:Create(l, TweenInfo.new(duree, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Brightness = 9,
		Range = 34,
	}):Play()
	local col = Instance.new("Part")
	col.Name = "CouveuseColonne"
	col.Shape = Enum.PartType.Cylinder
	col.Material = Enum.Material.Neon
	col.Color = OR
	col.Transparency = 0.55
	col.Anchored, col.CanCollide, col.CanQuery, col.CanTouch, col.CastShadow = true, false, false, false, false
	col.Size = Vector3.new(0.5, 2.2, 2.2)
	col.CFrame = CFrame.new(base) * CFrame.Angles(0, 0, math.pi / 2)
	col.Parent = parent
	local pe = Instance.new("ParticleEmitter")
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Color = ColorSequence.new(OR, Color3.new(1, 1, 1))
	pe.LightEmission = 1
	pe.Rate = 15
	pe.Lifetime = NumberRange.new(0.8, 1.4)
	pe.Speed = NumberRange.new(4, 8)
	pe.RotSpeed = NumberRange.new(-180, 180)
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 0) })
	pe.Parent = a
	-- gros chiffres au centre de l'écran (ScreenGui, détruit avec le repère)
	local g = Instance.new("ScreenGui")
	g.Name = "CompteCouveuse"
	g.ResetOnSpawn = false
	g.DisplayOrder = 7
	g.IgnoreGuiInset = true
	local chiffre = Instance.new("TextLabel")
	chiffre.AnchorPoint = Vector2.new(0.5, 0.5)
	chiffre.BackgroundTransparency = 1
	chiffre.Font = Enum.Font.FredokaOne
	chiffre.TextScaled = true
	chiffre.TextColor3 = OR
	chiffre.Text = ""
	chiffre.Parent = g
	local trait = Instance.new("UIStroke")
	trait.Color = Color3.fromRGB(60, 30, 0)
	trait.Thickness = 5
	trait.Parent = chiffre
	g.Parent = lp:WaitForChild("PlayerGui")
	parent.Destroying:Connect(function()
		g:Destroy()
	end)
	local dernier = -1
	local t0 = os.clock()
	local con
	con = RunService.RenderStepped:Connect(function()
		if not col.Parent then
			con:Disconnect()
			g:Destroy()
			return
		end
		local reste = fin - Workspace:GetServerTimeNow()
		local k = math.clamp(1 - reste / duree, 0, 1)
		local h = 2 + 40 * k
		col.Size = Vector3.new(h, 2.2 + 1.5 * k, 2.2 + 1.5 * k)
		col.CFrame = CFrame.new(base + Vector3.new(0, h / 2, 0)) * CFrame.Angles(0, os.clock() - t0, math.pi / 2)
		col.Transparency = 0.55 - 0.3 * k
		pe.Rate = 15 + 120 * k
		local n = math.max(0, math.ceil(reste))
		if n ~= dernier then
			dernier = n
			chiffre.Text = if n > 0 then tostring(n) else ""
			-- audit F169 : au téléphone, le chiffre (200 pixels sur 400) couvrait la consigne : à la taille de l'écran, dessous
			local ecran = Workspace.CurrentCamera.ViewportSize.Y
			local taille = math.min(200, 0.34 * ecran)
			local bas = Kit.basConsigne(g) or 0
			chiffre.Position = UDim2.new(0.5, 0, 0, math.max(0.38 * ecran, bas + 10 + taille / 2))
			chiffre.Size = UDim2.fromOffset(taille * 1.4, taille * 1.4)
			TweenService:Create(chiffre, TweenInfo.new(0.35, Enum.EasingStyle.Back), {
				Size = UDim2.fromOffset(taille, taille),
			}):Play()
		end
	end)
end

local function halo(parent: Instance, objet: Instance)
	local h = Instance.new("Highlight")
	h.FillColor = OR
	h.FillTransparency = 0.6
	h.OutlineColor = Color3.new(1, 1, 1)
	h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	h.Adornee = objet
	h.Parent = parent
	TweenService:Create(
		h,
		TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ FillTransparency = 0.9 }
	):Play()
end

-- L'œuf à prendre : nid AU SOL du premier biome, le plus proche de l'arche (même choix depuis les quatre bases)
local function oeufVise(): (BasePart?, ProximityPrompt?)
	return Nids.proche(1, Vector3.new(CheminLumiere.Prairie.x, 4, CheminLumiere.Prairie.z), true)
end

-- Trois anneaux DEVANT la base (places vérifiées libres dans les quatre bases), en montée douce vers le village. Le bond
-- du décollage amène à 34-37 studs : le premier anneau est à cette hauteur (à 22, il fallait redescendre pour le passer)
local ANNEAUX = { Vector3.new(0, 34, -64), Vector3.new(-10, 37, -100), Vector3.new(8, 40, -136) }
local function construireAnneaux(parent: Instance)
	local b = baseCf()
	if not b then
		return
	end
	local avant = (b * CFrame.new(0, 32, -30)).Position
	for k, off in ANNEAUX do
		local pos = (b * CFrame.new(off)).Position
		local centre = CFrame.lookAt(pos, pos + (pos - avant)) -- tourné vers l'arrivée du joueur
		avant = pos
		local anneau = Instance.new("Model")
		anneau.Name = "Anneau" .. k
		local R = 9
		for s = 0, 15 do
			local a = s * math.pi / 8
			local p = Instance.new("Part")
			p.Size = Vector3.new(1.2, 1.2, 3.8)
			p.Material = Enum.Material.Neon
			p.Color = if k == 1 then OR else Color3.fromRGB(140, 220, 255)
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.CFrame = centre
				* CFrame.new(math.cos(a) * R, math.sin(a) * R, 0)
				* CFrame.Angles(0, 0, a)
				* CFrame.Angles(math.pi / 2, 0, 0)
			p.Parent = anneau
		end
		local c = ancre(anneau, pos)
		c.CFrame = centre
		local at = Instance.new("Attachment")
		at.Name = "Centre"
		at.Parent = c
		anneau.PrimaryPart = c
		anneau.Parent = parent
		table.insert(etat.anneaux, c)
	end
end

-- Faisceau doré du dragon vers le prochain anneau
local function guider(parent: Instance?)
	local racine = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local c = etat.anneaux[etat.prochain]
	local centre = c and c:FindFirstChild("Centre") :: Attachment?
	local g = etat.guide
	if g and (not centre or not racine) then
		g.Enabled = false
		return
	end
	if not racine or not centre then
		return
	end
	if not g and parent then
		local a0 = Instance.new("Attachment")
		a0.Name = "IntroGuide"
		a0.Position = Vector3.new(0, -1, -9) -- devant la tête du dragon
		a0.Parent = racine
		local n = Instance.new("Beam")
		n.Attachment0 = a0
		n.FaceCamera = true
		n.Width0, n.Width1 = 0.5, 2.4
		n.Segments = 1
		n.LightEmission, n.LightInfluence = 0.8, 0
		n.Color = ColorSequence.new(OR)
		n.Transparency = NumberSequence.new(0.8, 0.35)
		n.Parent = parent
		etat.guide = n
		g = n
	end
	if g then
		g.Attachment1 = centre
		g.Enabled = true
	end
end

local function colorerAnneau(k: number, couleur: Color3)
	local c = etat.anneaux[k]
	local m = c and c.Parent
	if not m then
		return
	end
	for _, p in m:GetChildren() do
		if p:IsA("BasePart") and p ~= c then
			p.Color = couleur
		end
	end
end

local function son()
	local s = Instance.new("Sound")
	s.SoundId = SON_ETAPE
	s.Volume = 0.45
	s.Parent = Workspace.CurrentCamera
	s:Play()
	task.delay(3, function()
		s:Destroy()
	end)
end

-- ===== plans de caméra (courts, coupés dès que le joueur agit) =====
local function reglages(): { [string]: any }
	local s = State.Current
	return if s and type(s.settings) == "table" then s.settings else {}
end

-- Joue `image(u)` (u de 0 à 1) pendant `duree` secondes, puis rend la caméra au joueur, posée sur `fin`.
local function filmer(duree: number, fin: () -> CFrame, image: (number) -> CFrame)
	local cam = Workspace.CurrentCamera
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if etat.camera or not cam or not hum or cam.CameraType ~= Enum.CameraType.Custom then
		return
	end
	etat.camera = true
	cam.CameraType = Enum.CameraType.Scriptable
	local coupe = false
	local t0 = os.clock()
	local entree = UserInputService.InputBegan:Connect(function(i)
		local t = i.UserInputType
		if
			os.clock() - t0 > 0.35
			and (
				t == Enum.UserInputType.Keyboard
				or t == Enum.UserInputType.Touch
				or t == Enum.UserInputType.MouseButton1
				or t == Enum.UserInputType.MouseButton2
				or t == Enum.UserInputType.Gamepad1
			)
		then
			coupe = true
		end
	end)
	while not coupe and os.clock() - t0 < duree and hum.Parent and hum.Health > 0 do
		if hum.MoveDirection.Magnitude > 0.1 then
			break
		end
		cam.CFrame = image((os.clock() - t0) / duree)
		RunService.RenderStepped:Wait()
	end
	entree:Disconnect()
	cam.CameraType = Enum.CameraType.Custom
	cam.CFrame = fin()
	etat.camera = false
end

local function doux(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- F1 : première image du jeu. L'œuf qui brille, puis la caméra remonte la route jusque derrière le joueur, tourné vers
-- la sortie. Jamais si le joueur bouge déjà, ou s'il a coupé les cinématiques.
local ouvertureVue = false
local function ouverture(oeuf: Vector3)
	if ouvertureVue then
		return
	end
	ouvertureVue = true
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end
	-- audit F140 : l'œuf est souvent trouvé AVANT l'arrivée du personnage. Le plan était alors marqué comme vu et perdu
	-- pour de bon : on attend le personnage (15 s au plus)
	local racine: BasePart? = nil
	local hum: Humanoid? = nil
	local limite = os.clock() + 15
	while os.clock() < limite do
		local char = lp.Character
		racine = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
		hum = char and char:FindFirstChildOfClass("Humanoid")
		if racine and hum then
			break
		end
		task.wait(0.2)
	end
	task.wait(0.6) -- le serveur a demandé le décor du nid (IntroService) : il finit d'apparaître
	local r = reglages()
	local b = baseCf()
	if r.reduceMotion or r.skipCutscenes or not b or not racine or not hum then
		return
	end
	if hum.MoveDirection.Magnitude > 0.1 or etat.etape ~= "oeuf" then
		return
	end
	local sortie = b.LookVector
	local function fin(): CFrame
		local p = racine.Position
		-- vue un peu plongeante (≈ 19°) : à plat, le personnage cachait le chemin doré qui part droit devant lui
		return CFrame.lookAt(p - sortie * 12.5 + Vector3.new(0, 8.5, 0), p + sortie * 16 - Vector3.new(0, 1.5, 0))
	end
	local arrivee = fin().Position
	local plat = Vector3.new(CheminLumiere.Prairie.x, oeuf.Y, CheminLumiere.Prairie.z) - oeuf
	local dir = (plat * Vector3.new(1, 0, 1)).Unit
	local cote = dir:Cross(Vector3.yAxis)
	local a = oeuf + dir * 12 + cote * 6 + Vector3.new(0, 4.5, 0)
	local a2 = oeuf + dir * 15 - cote * 1.5 + Vector3.new(0, 6.5, 0)
	local c1 = a2 + dir * 45 + Vector3.new(0, 60, 0)
	local c2 = arrivee - sortie * 14 + Vector3.new(0, 58, 0)
	local GROS, TOTAL = 1.2, 3.5 -- secondes : gros plan sur l'œuf, puis retour vers le joueur
	filmer(TOTAL, fin, function(u: number): CFrame
		local t = u * TOTAL
		if t < GROS then
			return CFrame.lookAt(a:Lerp(a2, t / GROS), oeuf + Vector3.new(0, 1, 0))
		end
		local k = doux((t - GROS) / (TOTAL - GROS))
		local m = 1 - k
		local pos = a2 * (m * m * m) + c1 * (3 * m * m * k) + c2 * (3 * m * k * k) + arrivee * (k * k * k)
		local vers = (oeuf + Vector3.new(0, 1, 0)):Lerp(racine.Position + sortie * 30, doux((k - 0.4) / 0.6))
		return CFrame.lookAt(pos, vers)
	end)
end

-- F15, F88 : en selle, le dragon ET la caméra se tournent vers le premier anneau (0,7 s). Le bond du décollage part
-- devant le dragon : sans cela, l'anneau passait dans le dos du joueur.
local function regarderAnneau()
	local cam = Workspace.CurrentCamera
	local char = lp.Character
	local racine = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local c = etat.anneaux[1]
	if not cam or not racine or not hum or not c then
		return
	end
	local function tourner(k: number)
		if hum.MoveDirection.Magnitude < 0.1 and not lp:GetAttribute("EnVol") then
			local plat = (c.Position - racine.Position) * Vector3.new(1, 0, 1)
			racine.CFrame = racine.CFrame:Lerp(CFrame.lookAt(racine.Position, racine.Position + plat), k)
		end
	end
	if reglages().reduceMotion then
		tourner(1)
		return
	end
	local depart = cam.CFrame
	local recul = math.clamp((depart.Position - racine.Position).Magnitude, 12, 24)
	local function fin(): CFrame
		local p = racine.Position
		local dir = ((c.Position - p) * Vector3.new(1, 0, 1)).Unit
		return CFrame.lookAt(p - dir * recul + Vector3.new(0, 7, 0), c.Position)
	end
	filmer(0.7, fin, function(u: number): CFrame
		tourner(doux(u))
		return depart:Lerp(fin(), doux(u))
	end)
	tourner(1)
end

local function majRepere()
	nettoyer()
	local e = etat.etape
	if not e or e == "libre" or not etat.aides then
		return
	end
	local f = dossier()
	etat.repere = f
	local b = baseCf()
	if e == "oeuf" and b then
		local p, invite = oeufVise()
		if p then
			halo(f, p)
			local c = ancre(f, p.Position)
			etat.cible, etat.invite = c, invite
			etat.route = CheminLumiere.versNid(reperes(b), { x = p.Position.X, z = p.Position.Z })
			colonne(c)
			premierOeuf(f, c)
			task.spawn(ouverture, p.Position)
		end
	elseif (e == "fuite" or e == "couveuse" or e == "incubation") and b then
		local lieu = Layout.incubatorLocal(1)
		local c = ancre(f, (b * CFrame.new(lieu)).Position + Vector3.new(0, 1, 0))
		etat.cible = c
		if e ~= "incubation" then
			local m = reperes(b)
			etat.route = CheminLumiere.versBase(m, m(lieu.X, lieu.Z))
			colonne(c)
		end
		local monde = Workspace:FindFirstChild("Monde")
		local base = monde and monde:FindFirstChild("Base" .. tostring(lp:GetAttribute("BaseIndex")))
		local inc = base and base:FindFirstChild("Incubateur1", true)
		if inc then
			halo(f, inc)
			if e == "incubation" then
				couveuseSpectacle(f, inc)
			end
		end
	elseif e == "envol" then
		construireAnneaux(f)
		guider(f)
		task.spawn(regarderAnneau)
	elseif e == "piste" and b then
		local lieu = Layout.Local.Piste
		local c = ancre(f, (b * CFrame.new(lieu)).Position + Vector3.new(0, 1, 0))
		etat.cible = c
		local m = reperes(b)
		etat.route = CheminLumiere.versBase(m, m(lieu.X, lieu.Z), CheminLumiere.VersPiste)
		colonne(c)
	end
end

local function construireUi()
	local cam = Workspace.CurrentCamera
	local petit = cam ~= nil and cam.ViewportSize.X < 1000 -- téléphone : la phrase et les boutons tiennent sur une ligne
	local g = Instance.new("ScreenGui")
	g.Name = "Introduction"
	g.ResetOnSpawn = false
	g.DisplayOrder = 6
	g.Enabled = false
	local cadre = Instance.new("Frame")
	cadre.Name = "Consigne" -- lu par SensationsFx : l'indicateur de poursuite passe dessous
	cadre.AnchorPoint = Vector2.new(0.5, 0)
	cadre.Position = UDim2.new(0.5, 0, 0, 58)
	cadre.Size = UDim2.fromOffset(0, 40)
	cadre.AutomaticSize = Enum.AutomaticSize.X
	cadre.BackgroundColor3 = Color3.fromRGB(40, 26, 16)
	cadre.BackgroundTransparency = 0.25
	cadre.Parent = g
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0.5, 0)
	coin.Parent = cadre
	local trait = Instance.new("UIStroke")
	trait.Color = OR
	trait.Thickness = 2
	trait.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	trait.Parent = cadre
	local liste = Instance.new("UIListLayout")
	liste.FillDirection = Enum.FillDirection.Horizontal
	liste.VerticalAlignment = Enum.VerticalAlignment.Center
	liste.Padding = UDim.new(0, 10)
	liste.SortOrder = Enum.SortOrder.LayoutOrder
	liste.Parent = cadre
	local marge = Instance.new("UIPadding")
	marge.PaddingLeft, marge.PaddingRight = UDim.new(0, 16), UDim.new(0, 8)
	marge.Parent = cadre
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromOffset(0, 40)
	t.AutomaticSize = Enum.AutomaticSize.X
	t.Font = Enum.Font.FredokaOne
	t.TextSize = if petit then 15 else 20
	t.TextColor3 = Color3.new(1, 1, 1)
	t.LayoutOrder = 0
	t.Parent = cadre
	local function bouton(texte: string, ordre: number, action: () -> ()): TextButton
		local bt = Instance.new("TextButton")
		bt.Size = UDim2.fromOffset(0, 30)
		bt.AutomaticSize = Enum.AutomaticSize.X
		bt.BackgroundColor3 = Color3.fromRGB(80, 56, 36)
		bt.Font = Enum.Font.FredokaOne
		bt.TextSize = if petit then 13 else 16
		bt.Text = texte
		bt.TextColor3 = Color3.fromRGB(255, 230, 190)
		bt.LayoutOrder = ordre
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0.5, 0)
		c.Parent = bt
		local m = Instance.new("UIPadding")
		m.PaddingLeft, m.PaddingRight = UDim.new(0, 10), UDim.new(0, 10)
		m.Parent = bt
		bt.Activated:Connect(action)
		bt.Parent = cadre
		return bt
	end
	local aides: TextButton
	aides = bouton("Aides : oui", 2, function()
		etat.aides = not etat.aides
		aides.Text = if etat.aides then "Aides : oui" else "Aides : non"
		majRepere()
	end)
	bouton("Passer", 3, function()
		Net.event("Intro"):FireServer("passer")
	end)
	-- halo qui bat autour du bouton à toucher (Monture, Voler, Atterrir)
	local h = Instance.new("Frame")
	h.Name = "HaloBouton"
	h.BackgroundTransparency = 1
	h.Visible = false
	h.Parent = g
	local ch = Instance.new("UICorner")
	ch.CornerRadius = UDim.new(0, 18)
	ch.Parent = h
	local th = Instance.new("UIStroke")
	th.Color = OR
	th.Thickness = 5
	th.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	th.Parent = h
	etat.gui, etat.bulle, etat.cadre, etat.anneauBouton = g, t, cadre, h
	g.Parent = lp:WaitForChild("PlayerGui")
end

local function changer()
	local e = lp:GetAttribute("IntroEtape") :: string?
	if e == etat.etape then
		return
	end
	local avant = etat.etape
	etat.etape = e
	local actif = e ~= nil and e ~= "libre"
	if avant == "piste" and e == "libre" then -- introduction jouée jusqu'au bout
		etat.bravo = os.clock() + 5
		if etat.bulle then
			etat.bulle.Text = "Bravo, tu es prêt ! À toi de jouer."
		end
	end
	if etat.gui then
		etat.gui.Enabled = actif or etat.bravo > os.clock()
	end
	if etat.bulle and actif then
		etat.bulle.Text = consigne()
	end
	if avant ~= nil and (actif or etat.bravo > os.clock()) then
		son()
	end
	if etat.cadre then
		for _, x in etat.cadre:GetChildren() do -- « Aides » et « Passer » : seulement pendant l'introduction
			if x:IsA("TextButton") then
				x.Visible = actif
			end
		end
		local s = etat.cadre:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
		s.Parent = etat.cadre
		s.Scale = 1.15
		TweenService:Create(s, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	end
	majRepere()
end

-- Bouton de l'écran à toucher maintenant (nil : aucun)
local function boutonUtile(): GuiObject?
	local e = etat.etape
	local monte = lp:GetAttribute("Monture") ~= nil
	local vole = lp:GetAttribute("EnVol") == true
	if e == "monter" or (e == "envol" and not monte) or (e == "piste" and monte and not vole) then
		return Hud.cible("monture")
	end
	if appareil() == "tactile" and monte and ((e == "envol" and not vole) or (e == "piste" and vole)) then
		local pg = lp:FindFirstChildOfClass("PlayerGui")
		local vol = pg and pg:FindFirstChild("VolTactile")
		return vol and vol:FindFirstChild(if vole then "Atterrir" else "Voler") :: GuiObject?
	end
	return nil
end

local function majInterface()
	local g, bulle, cadre, h = etat.gui, etat.bulle, etat.cadre, etat.anneauBouton
	if not g or not bulle or not cadre or not h then
		return
	end
	local menu = Hud.menu() ~= nil
	local pg = lp:FindFirstChildOfClass("PlayerGui")
	local eclosion = pg ~= nil and pg:FindFirstChild("Eclosion") ~= nil -- la cinématique a tout l'écran
	cadre.Visible = not menu and not eclosion
	if etat.etape == "libre" or etat.etape == nil then
		h.Visible = false
		if g.Enabled and os.clock() > etat.bravo then
			g.Enabled = false
		end
		return
	end
	local texte = consigne()
	if bulle.Text ~= texte then
		bulle.Text = texte
	end
	local o = if etat.aides and not menu and not eclosion then boutonUtile() else nil
	if o and o.Visible and o.AbsoluteSize.X > 2 then
		local b = 5 + 4 * math.abs(math.sin(os.clock() * 4))
		local p = o.AbsolutePosition - g.AbsolutePosition
		h.Position = UDim2.fromOffset(p.X - b, p.Y - b)
		h.Size = UDim2.fromOffset(o.AbsoluteSize.X + 2 * b, o.AbsoluteSize.Y + 2 * b)
		h.Visible = true
	else
		h.Visible = false
	end
end

-- suivi : chemin au sol, œuf visé (un autre joueur peut le prendre), anneaux traversés sur la monture
local dernierScan = 0
local function suivre()
	local e = etat.etape
	if not e then
		return
	end
	majInterface()
	if e == "libre" or not etat.aides then
		return
	end
	local now = os.clock()
	if e == "oeuf" and now - dernierScan > 1 then
		dernierScan = now
		local i = etat.invite
		if not i or not i.Enabled or not i:IsDescendantOf(Workspace) then
			majRepere()
		end
	end
	local route = etat.route
	if route and not etat.camera then
		CheminSol.montrer("intro", route, reglages().reduceMotion == true)
	end
	if e == "envol" and not etat.envoye then
		local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local c = etat.anneaux[etat.prochain]
		if root and c then
			local local_ = c.CFrame:PointToObjectSpace(root.Position)
			if math.abs(local_.Z) < 6 and Vector2.new(local_.X, local_.Y).Magnitude < 11 then
				colorerAnneau(etat.prochain, Color3.fromRGB(110, 255, 140))
				son()
				etat.prochain += 1
				colorerAnneau(etat.prochain, OR)
				guider(etat.repere)
				if etat.prochain > #etat.anneaux then
					etat.envoye = true
					Net.event("Intro"):FireServer("anneaux")
				end
			end
		end
	end
end

function IntroFx.start()
	construireUi()
	lp:GetAttributeChangedSignal("IntroEtape"):Connect(changer)
	lp.CharacterAdded:Connect(function()
		task.wait(1)
		majRepere()
	end)
	RunService.Heartbeat:Connect(suivre)
	changer()
end

return IntroFx
