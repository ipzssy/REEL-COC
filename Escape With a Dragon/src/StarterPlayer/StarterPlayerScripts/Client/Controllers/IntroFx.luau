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

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage:WaitForChild("Shared")
local Appareil = require(Shared.Util.Appareil)
local Neon = require(Shared.Util.Neon)
local Net = require(Shared.Net)
local Layout = require(Shared.Config.Layout)
local CheminLumiere = require(Shared.Logic.CheminLumiere)
local CheminSol = require(script.Parent.CheminSol)
local Nids = require(script.Parent.Nids)
local State = require(script.Parent.State)
local Hud = require(script.Parent.Parent.UI.Hud)
local Kit = require(script.Parent.Parent.UI.Kit)
local Royaume = require(script.Parent.Parent.UI.Royaume)

local IntroFx = {}

local lp = Players.LocalPlayer
local OR = Color3.fromRGB(255, 214, 90)
local OR_NEON = Neon.pour(OR) -- Lot 24 (F441) : le même or sur les pièces au néon, qui viraient au jaune citron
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
	bandeau = nil :: Royaume.Bandeau?,
	phrase = "",
	seul = false, -- phrase sans les boutons (« Bravo »)
	cle = "", -- format et taille du HUD à la construction du bandeau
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
-- poutre jaune ; deux faisceaux (cœur fin, halo large) qui s'effacent vers le ciel. Rend la fonction qui règle son pied et sa
-- hauteur (en studs, depuis la cible).
local HAUTEUR = 110 -- à peine visible au-delà de la moitié
local function colonne(cible: BasePart): (number, number) -> ()
	local bas, haut = Instance.new("Attachment"), Instance.new("Attachment")
	bas.Parent, haut.Parent = cible, cible
	-- Lot 25 (F443) : un faisceau est uni en travers, et quatre faisceaux superposés dessinaient des bandes à bords francs.
	-- La tache ronde et floue des explosions de Roblox, étirée une seule fois sur la longueur, s'efface dans les deux sens. Son
	-- centre est au pied : la moitié enterrée reste invisible, et la lumière naît en douceur au-dessus du sol.
	for _, c in { { 4, 0.1 }, { 14, 0.6 } } do
		local b = Instance.new("Beam")
		b.Name = "Colonne"
		b.Attachment0, b.Attachment1 = bas, haut
		b.FaceCamera = true
		b.Segments = 40
		b.LightEmission, b.LightInfluence = 1, 0
		b.Color = ColorSequence.new(OR:Lerp(Color3.new(1, 1, 1), 0.35))
		b.Width0, b.Width1 = c[1], c[1]
		b.Texture = "rbxasset://textures/particles/explosion01_implosion_main.dds"
		b.TextureMode = Enum.TextureMode.Stretch
		b.TextureLength, b.TextureSpeed = 1, 0
		b.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 1),
			NumberSequenceKeypoint.new(0.53, c[2]),
			NumberSequenceKeypoint.new(1, c[2]),
		})
		b.Parent = cible
	end
	local function regler(pied: number, hauteur: number)
		bas.Position, haut.Position = Vector3.new(0, pied - hauteur, 0), Vector3.new(0, pied + hauteur, 0)
	end
	regler(0, HAUTEUR)
	return regler
end

-- V324 (corrections) : le PREMIER œuf est spectaculaire et reconnaissable de loin, de jour comme de nuit :
-- grande lumière dorée, gerbe d'étincelles, anneau lumineux qui tourne, rayons qui montent vers le ciel
local function premierOeuf(parent: Instance, c: BasePart)
	local l = Instance.new("PointLight")
	l.Color = OR
	l.Shadows = false
	local lampe = Instance.new("Attachment") -- au-dessus de l'œuf : placée en son centre, elle éclairait tout sauf lui
	lampe.Position = Vector3.new(0, 3.5, 0)
	lampe.Parent = c
	l.Parent = lampe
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
	-- Lot 23 : un vrai anneau, en seize segments. C'était un disque plein, avec un second disque dedans en guise de trou : une
	-- assiette jaune qui coupait le nid
	local anneau = Instance.new("Model")
	anneau.Name = "AnneauPremierOeuf"
	local centre = CFrame.new(c.Position - Vector3.new(0, 0.6, 0))
	for s = 0, 15 do
		local p = Instance.new("Part")
		p.Size = Vector3.new(0.25, 0.25, 1.35) -- un seizième du tour, à 3,3 studs du centre
		p.Material = Enum.Material.Neon
		p.Color = OR_NEON
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.CFrame = centre * CFrame.Angles(0, s * math.pi / 8, 0) * CFrame.new(3.3, 0, 0)
		p.Parent = anneau
	end
	anneau.WorldPivot = centre
	anneau.Parent = parent
	local t0 = os.clock()
	local con
	con = RunService.RenderStepped:Connect(function()
		if not anneau.Parent then
			con:Disconnect()
			return
		end
		local k = os.clock() - t0
		anneau:PivotTo(centre * CFrame.new(0, 0.3 * math.sin(k * 2), 0) * CFrame.Angles(0, k * 1.5, 0))
		-- Lot 24 (F434) : réglée pour la nuit, cette lumière brûlait en plein jour l'herbe, les arbres et l'œuf lui-même :
		-- tout était jaune. Faible le jour (midi), pleine la nuit, avec la même respiration.
		local nuit = math.clamp((math.abs(Lighting.ClockTime - 12) - 4) / 3, 0, 1)
		local souffle = 0.5 + 0.5 * math.sin(k * 3.5)
		l.Brightness = (0.35 + 0.35 * souffle) + (0.8 + 1.2 * souffle) * nuit
		l.Range = 14 + 2 * souffle + 7 * nuit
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
	-- Lot 23 : à 9 d'intensité sur 34 studs, le dallage et les murs clairs brûlaient jusqu'au blanc
	TweenService:Create(l, TweenInfo.new(duree, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Brightness = 3,
		Range = 20,
	}):Play()
	-- Lot 23 : la même colonne que les autres repères, à la place du cylindre au néon (une poutre jaune à bords nets)
	local regler = colonne(a)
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
	local con
	con = RunService.RenderStepped:Connect(function()
		if not a.Parent then
			con:Disconnect()
			g:Destroy()
			return
		end
		local reste = fin - Workspace:GetServerTimeNow()
		local k = math.clamp(1 - reste / duree, 0, 1)
		regler(-1.5, 4 + 80 * k) -- « a » est à 1,5 stud au-dessus de l'incubateur ; 2 à 40 studs de lumière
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

-- voile : part d'or posée sur l'objet au plus fort. Lot 24 (F434) : à 0,4 l'œuf perdait ses propres couleurs
local function halo(parent: Instance, objet: Instance, voile: number?)
	local v = voile or 0.4
	local h = Instance.new("Highlight")
	h.FillColor = OR
	h.FillTransparency = 1 - v
	h.OutlineColor = Color3.new(1, 1, 1)
	h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	h.Adornee = objet
	h.Parent = parent
	TweenService:Create(
		h,
		TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ FillTransparency = 1 - v / 4 }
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
			p.Color = if k == 1 then OR_NEON else Neon.pour(Color3.fromRGB(140, 220, 255))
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
	-- Lot 23 : trajectoire calculée sur le vrai décor, pour les trois nids au sol et les quatre bases. Partie du côté de l'arche,
	-- la caméra avait un œuf de décor devant le bon, puis reculait à travers un cerisier. Elle part maintenant du côté de
	-- l'allée centrale, où rien ne pousse, et monte droit avant de revenir : à 9,6 studs au moins de tout feuillage
	local allee = Vector3.new(if oeuf.X > 0 then -1 else 1, 0, 0)
	local village = Vector3.zAxis
	local a = oeuf + allee * 11 - village * 5 + Vector3.new(0, 4.5, 0)
	local a2 = oeuf + allee * 15 - village * 2 + Vector3.new(0, 6.5, 0)
	local c1 = a2 - village * 20 + Vector3.new(0, 100, 0)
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
			halo(f, p, 0.16)
			local c = ancre(f, p.Position)
			etat.cible, etat.invite = c, invite
			etat.route = CheminLumiere.versNid(reperes(b), { x = p.Position.X, z = p.Position.Z })
			colonne(c)(p.Size.Y / 2 + 0.5, HAUTEUR) -- F434 : elle part au-dessus de l'œuf, pas de son milieu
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

local function ecrire(phrase: string, seul: boolean?)
	etat.phrase, etat.seul = phrase, seul == true
	if etat.bandeau then
		etat.bandeau.ecrire(phrase, seul)
	end
end

-- Première interface que voit un nouveau joueur : mêmes briques et mêmes tailles que le HUD. C'était un dessin à part, en
-- pixels fixes : lettres et boutons minuscules sur une télé, trop petits pour un doigt au téléphone.
local function construireUi()
	local cle = `{Kit.format} {Kit.rem} {Kit.manette}`
	if etat.cle == cle then
		return
	end
	etat.cle = cle
	local ancien, avant = etat.gui, etat.bandeau
	local g = Kit.creer("ScreenGui", nil, {
		Name = "Introduction",
		ResetOnSpawn = false,
		DisplayOrder = 6,
		-- F341 : d'après l'étape. Copié de l'ancien écran, il restait éteint après l'éclosion si la commande changeait
		-- pendant la scène (manette, doigt) : plus de consigne ni de « Passer »
		Enabled = (etat.etape ~= nil and etat.etape ~= "libre") or etat.bravo > os.clock(),
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, -- comme le HUD
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	g.Parent = lp:WaitForChild("PlayerGui")
	local tel = Kit.tel()
	local function libelle(): string
		return if etat.aides then "Aides : oui" else "Aides : non"
	end
	local b: Royaume.Bandeau
	b = Hud.bandeau(g, "Consigne", { -- nom lu par Kit.basConsigne : ce qui s'affiche en haut passe dessous
		{
			cle = "IntroAides",
			texte = libelle(),
			l = if tel then 8.6 else 7.8,
			clic = function()
				etat.aides = not etat.aides
				b.boutons[1].texte(libelle())
				majRepere()
			end,
		},
		{
			cle = "IntroPasser",
			texte = "Passer",
			l = if tel then 6.6 else 5.8,
			clic = function()
				Net.event("Intro"):FireServer("passer")
			end,
		},
	}, false)
	-- halo qui bat autour du bouton à toucher (Monture, Voler, Atterrir)
	local h = Kit.zone(g, { Name = "HaloBouton", Visible = false })
	Kit.coin(h, 1.25)
	Kit.contour(h, 0.35, OR)
	b.f.Visible = avant == nil or avant.f.Visible -- caché par une scène ou un menu : il le reste
	etat.gui, etat.bandeau, etat.anneauBouton = g, b, h
	ecrire(etat.phrase, etat.seul)
	if ancien then
		ancien:Destroy()
	end
end

local function preparerUi()
	Hud.avec(construireUi)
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
		ecrire("Bravo, tu es prêt ! À toi de jouer.", true)
	end
	if etat.gui then
		etat.gui.Enabled = actif or etat.bravo > os.clock()
	end
	if actif then
		ecrire(consigne())
	end
	if avant ~= nil and (actif or etat.bravo > os.clock()) then
		son()
	end
	local cadre = etat.bandeau and etat.bandeau.f
	if cadre then
		local s = cadre:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
		s.Parent = cadre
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
	local g, cadre, h = etat.gui, etat.bandeau and etat.bandeau.f, etat.anneauBouton
	if not g or not cadre or not h then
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
	if etat.phrase ~= texte then
		ecrire(texte)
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
				colorerAnneau(etat.prochain, Neon.pour(Color3.fromRGB(110, 255, 140)))
				son()
				etat.prochain += 1
				colorerAnneau(etat.prochain, OR_NEON)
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
	preparerUi()
	Hud.Change.Event:Connect(preparerUi) -- HUD reconstruit à une autre taille : le bandeau suit
	lp:GetAttributeChangedSignal("IntroEtape"):Connect(changer)
	lp.CharacterAdded:Connect(function()
		task.wait(1)
		majRepere()
	end)
	RunService.Heartbeat:Connect(suivre)
	changer()
end

return IntroFx
