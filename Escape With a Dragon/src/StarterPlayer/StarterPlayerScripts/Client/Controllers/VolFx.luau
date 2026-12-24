--!strict
-- Corrections du propriétaire §0.4 (2026-12-16 nuit) : VRAI vol à dos de dragon (joueur local). ÉCRIT, NON TESTÉ EN JEU.
--
-- Le personnage est la propriété réseau du client : ce module pilote sa physique par contraintes (LinearVelocity +
-- AlignOrientation sur le HumanoidRootPart, Humanoid en PlatformStand) à partir du modèle pur Logic/VolMonture.
-- Le serveur reste juge : il publie les vitesses permises (attributs VolPermis, VolCroisiere, VolElan, VolMontee,
-- VolVirage, VolAcceleration — EggService.refreshFlight), valide l'intention « decoller » / « atterrir » (attribut
-- EnVol, MountService) et contrôle les déplacements en 3D (MoveWatchService, sans sanction).
--
-- Commandes (Input Action System, recommandé par Roblox) :
--   PC      : ZQSD / WASD (déplacement, relatif à la caméra), Espace monter, Ctrl ou C descendre, Maj élan,
--             F décoller / atterrir ; au sol, maintenir le saut (Espace) décolle aussi.
--   Manette : stick gauche, A monter, B descendre, gâchette droite (R2) élan, Y décoller / atterrir.
--   Tactile : joystick habituel + boutons « Voler », « Monter », « Descendre », « Élan », « Atterrir » ; maintenir le
--             bouton de saut décolle aussi.
-- Caméra : recul et champ de vision qui suivent la vitesse, léger roulis dans les virages, tout amorti.
-- Capture en vol (attribut ChuteControlee) : chute freinée jusqu'au sol, ramenée vers le chemin si aucun sol dessous.
-- V253 suite (2026-12-18, ÉCRIT, NON TESTÉ EN JEU) : « game feel » (Shared/Logic/SensationsVol, Config/Sensations,
-- PROVISOIRE) :
--  * énergie de pente : le piqué accélère au-delà de la croisière, la montée ralentit, l'excédent se dissipe à plat ;
--  * ailes visibles : relances régulières en plané, battements rapides en élan, montée et vol sur place ;
--  * caméra de poursuite : se replace en douceur derrière la monture, légèrement au-dessus (regard plongeant), anticipe
--    les virages (décalage VISUEL seulement, retiré avant la lecture des commandes : aucune boucle de direction),
--    suspendue dès que le joueur tourne lui-même la caméra (souris, doigt, stick droit) puis reprise progressivement ;
--    champ de vision qui s'élargit avec la vitesse (vent) ; roulis léger ; retour propre à l'atterrissage.
--    La caméra reste celle de Roblox (Custom) : souris, tactile et manette fonctionnent comme d'habitude.
--  * « Réduire les animations » (Réglages) atténue roulis, anticipation et champ de vision.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage.Shared
local Appareil = require(Shared.Util.Appareil)
local GameConfig = require(Shared.Config.GameConfig)
local Vol = require(Shared.Config.Vol)
local IconesV3 = require(Shared.Config.IconesV3)
local Images = require(Shared.Config.Images)
local Espace = require(Shared.Config.Espace)
local VolMonture = require(Shared.Logic.VolMonture)
local SensationsVol = require(Shared.Logic.SensationsVol)
local Sensations = require(Shared.Config.Sensations)
local State = require(script.Parent.State)
local DragonRoles = require(Shared.Logic.DragonRoles)
local Net = require(Shared.Net)

local VolFx = {}
local lp = Players.LocalPlayer

local etat: VolMonture.Vol = VolMonture.nouveau(0)
local dernierParams: VolMonture.Params? = nil
local actif = false -- contraintes en place (vol ou chute contrôlée)
local chute = false -- chute contrôlée après une capture en vol
local demandeA = 0 -- horloge de la dernière demande « decoller » (attente de l'accord du serveur)
local basculer = false -- front montant « décoller / atterrir »
local sautTenu = 0 -- secondes de saut maintenu en l'air (décollage au saut)
local champBase: number? = nil
local recul = 0
local rollCam = 0
-- V253 suite : sensations
local SV, SC = Sensations.Vol, Sensations.Camera
local excedent = 0 -- énergie de pente (studs/s ajoutés à la vitesse du modèle de vol)
local vitesseTotale = 0
local vyCourant = 0
local elanTenu = false
local dernierControle = -math.huge -- horloge du dernier mouvement manuel de la caméra
local anticipation = 0 -- décalage visuel (rad) appliqué à la caméra cette image
local anticipationAppliquee = 0 -- part réellement appliquée (retirée avant la lecture des commandes)
local focusApplique: Vector3? = nil
-- V324 (point 14) : effet de passage à grande vitesse (souffle + champ de vision élargi un instant)
local SP = Sensations.Spectacle
local passageArme = true
local passageA = -math.huge

local function reduit(): boolean
	local s = State.Current
	local r = s and s.settings
	return type(r) == "table" and r.reduceMotion == true
end

type Pieces = { att: Attachment, lv: LinearVelocity, ao: AlignOrientation }
local pieces: Pieces? = nil

-- ===== Entrées (Input Action System) =====
type Actions = {
	sol: InputContext,
	air: InputContext,
	decoller: InputAction,
	sautVol: InputAction,
	monter: InputAction,
	descendre: InputAction,
	elan: InputAction,
	atterrir: InputAction,
	deplacer: InputAction,
}
local actions: Actions

type Boutons = {
	gui: ScreenGui,
	voler: TextButton,
	monter: TextButton,
	descendre: TextButton,
	elan: TextButton,
	atterrir: TextButton,
}
local boutons: Boutons

-- Bouton rond : une image (flèche ou ailes) et un petit mot dessous, cerclés d'or comme le reste du HUD.
-- icone : nom d'icône, « haut » ou « bas » (flèche)
local function bouton(parent: Instance, nom: string, texte: string, icone: string): TextButton
	local b = Instance.new("TextButton")
	b.Name = nom
	b.Text = ""
	b.BackgroundColor3 = Color3.new(1, 1, 1)
	b.BackgroundTransparency = 0.12
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.AutoButtonColor = true
	b.Visible = false
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(1, 0)
	coin.Parent = b
	local fond = Instance.new("UIGradient")
	fond.Rotation = 90
	fond.Color = ColorSequence.new(Color3.fromRGB(104, 78, 176), Color3.fromRGB(38, 24, 74))
	fond.Parent = b
	local trait = Instance.new("UIStroke")
	trait.Thickness = 2.5
	trait.Color = Color3.fromRGB(255, 190, 64)
	trait.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	trait.Parent = b
	local im = Instance.new("ImageLabel")
	im.Name = "Image"
	im.BackgroundTransparency = 1
	im.AnchorPoint = Vector2.new(0.5, 0.5)
	im.Position = UDim2.fromScale(0.5, 0.36)
	im.Size = UDim2.fromScale(0.5, 0.5)
	im.ScaleType = Enum.ScaleType.Fit
	if icone == "haut" or icone == "bas" then
		local r = Images.Rects.fleche
		im.Image = Images.Ids[r[1]] or ""
		im.ImageRectOffset, im.ImageRectSize = Vector2.new(r[2], r[3]), Vector2.new(r[4], r[4])
		im.Rotation = if icone == "haut" then 180 else 0
	else
		im.Image = IconesV3.image(icone)
	end
	im.Parent = b
	local mot = Instance.new("TextLabel")
	mot.Name = "Mot"
	mot.BackgroundTransparency = 1
	mot.AnchorPoint = Vector2.new(0.5, 0)
	mot.Position = UDim2.fromScale(0.5, 0.6)
	mot.Size = UDim2.fromScale(0.86, 0.24)
	mot.Font = Enum.Font.FredokaOne
	mot.Text = texte
	mot.TextScaled = true
	mot.TextColor3 = Color3.new(1, 1, 1)
	mot.Parent = b
	local cerne = Instance.new("UIStroke")
	cerne.Thickness = 1.5
	cerne.Color = Color3.fromRGB(30, 16, 50)
	cerne.Parent = mot
	b.Parent = parent
	return b
end

-- Boutons tactiles autour du bouton de saut (côté droit), visibles seulement en entrée tactile.
-- audit F148 : les places étaient celles d'une tablette. Sur un téléphone, « Atterrir » et « Monter » couvraient l'horloge,
-- Monture et Réglages. Deux dispositions (Config/Vol.Tactile), refaites quand l'écran change de taille.
local function creerBoutons(): Boutons
	local gui = Instance.new("ScreenGui")
	gui.Name = "VolTactile"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 5
	gui.Parent = lp:WaitForChild("PlayerGui")
	local l: Boutons = {
		gui = gui,
		voler = bouton(gui, "Voler", "Voler", "speed"),
		monter = bouton(gui, "Monter", "Monter", "haut"),
		descendre = bouton(gui, "Descendre", "Descendre", "bas"),
		elan = bouton(gui, "Elan", "Élan", "speed"),
		atterrir = bouton(gui, "Atterrir", "Atterrir", "bas"),
	}
	local function disposer()
		local T = Vol.Tactile
		local petit = math.min(gui.AbsoluteSize.X, gui.AbsoluteSize.Y) <= T.Seuil
		local places: { [string]: { number } } = if petit then T.Petit else T.Grand
		for nom, p in places do
			local b = (l :: any)[nom] :: TextButton
			b.Position = UDim2.new(1, -p[1], 1, -p[2])
			b.Size = UDim2.fromOffset(p[3], p[3])
		end
	end
	disposer()
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(disposer)
	return l
end

-- une fenêtre du jeu a tout l'écran : « Voler » restait posé dessus et cachait des réglages (audit F148)
local function ecranOccupe(): boolean
	local pg = lp:FindFirstChildOfClass("PlayerGui")
	local hud = pg and pg:FindFirstChild("HUD")
	return hud ~= nil and (hud:FindFirstChild("Fenetre") ~= nil or hud:FindFirstChild("Dialogue") ~= nil)
end

-- En vol, le saut de Roblox ne sert à rien et se trouvait sous nos boutons : il devient transparent, puis revient au sol.
-- (transparent et non caché : un doigt posé dessus au décollage doit pouvoir se relever normalement)
local saut: ImageButton? = nil
local sautAvant = 0
local function effacerSaut(oui: boolean)
	if oui and not saut then
		local pg = lp:FindFirstChildOfClass("PlayerGui")
		local cadre = pg and pg:FindFirstChild("TouchGui") and (pg :: any).TouchGui:FindFirstChild("TouchControlFrame")
		local b = cadre and cadre:FindFirstChild("JumpButton")
		if b and b:IsA("ImageButton") then
			sautAvant = b.ImageTransparency
			b.ImageTransparency = 1
			saut = b
		end
	elseif not oui and saut then
		saut.ImageTransparency = sautAvant
		saut = nil
	end
end

local function action(ctx: InputContext, nom: string, typ: Enum.InputActionType?): InputAction
	local a = Instance.new("InputAction")
	a.Name = nom
	a.Type = typ or Enum.InputActionType.Bool
	a.Parent = ctx
	return a
end

local function lier(a: InputAction, nom: string, touche: Enum.KeyCode?, ui: GuiButton?)
	local b = Instance.new("InputBinding")
	b.Name = nom
	if touche then
		b.KeyCode = touche
	end
	if ui then
		b.UIButton = ui
	end
	b.Parent = a
end

local function creerActions(btn: Boutons): Actions
	local dossier = Instance.new("Folder")
	dossier.Name = "EntreesVol"
	-- au sol (monté) : n'absorbe rien (le saut et la marche restent ceux de Roblox)
	local sol = Instance.new("InputContext")
	sol.Name = "VolSol"
	sol.Priority = 1000
	sol.Sink = false
	sol.Enabled = false
	sol.Parent = dossier
	-- en vol : prioritaire et absorbant (Espace ne saute plus, Maj ne bascule plus la caméra verrouillée)
	local air = Instance.new("InputContext")
	air.Name = "VolAir"
	air.Priority = 2000
	air.Sink = true
	air.Enabled = false
	air.Parent = dossier

	local decoller = action(sol, "Decoller")
	lier(decoller, "Clavier", Enum.KeyCode.F)
	lier(decoller, "Manette", Enum.KeyCode.ButtonY)
	lier(decoller, "Tactile", nil, btn.voler)
	local sautVol = action(sol, "SautVol") -- saut maintenu : décolle (le saut lui-même reste celui de Roblox)
	lier(sautVol, "Clavier", Enum.KeyCode.Space)
	lier(sautVol, "Manette", Enum.KeyCode.ButtonA)

	local monter = action(air, "Monter")
	lier(monter, "Clavier", Enum.KeyCode.Space)
	lier(monter, "Manette", Enum.KeyCode.ButtonA)
	lier(monter, "Tactile", nil, btn.monter)
	local descendre = action(air, "Descendre")
	lier(descendre, "Clavier", Enum.KeyCode.LeftControl)
	lier(descendre, "ClavierC", Enum.KeyCode.C)
	lier(descendre, "Manette", Enum.KeyCode.ButtonB)
	lier(descendre, "Tactile", nil, btn.descendre)
	local elan = action(air, "Elan")
	lier(elan, "Clavier", Enum.KeyCode.LeftShift)
	lier(elan, "Manette", Enum.KeyCode.ButtonR2)
	lier(elan, "ManetteL3", Enum.KeyCode.ButtonL3) -- V324 : clic du stick gauche (habitude « sprint »)
	lier(elan, "Tactile", nil, btn.elan)
	local atterrir = action(air, "Atterrir")
	lier(atterrir, "Clavier", Enum.KeyCode.F)
	lier(atterrir, "Manette", Enum.KeyCode.ButtonY)
	lier(atterrir, "Tactile", nil, btn.atterrir)
	-- déplacement de secours (si Humanoid.MoveDirection ne suit plus en PlatformStand) : non absorbant
	local libre = Instance.new("InputContext")
	libre.Name = "VolDeplacement"
	libre.Priority = 500
	libre.Sink = false
	libre.Enabled = true
	libre.Parent = dossier
	local deplacer = action(libre, "Deplacer", Enum.InputActionType.Direction2D)
	local clavier = Instance.new("InputBinding")
	clavier.Name = "Clavier"
	clavier.Up, clavier.Down = Enum.KeyCode.W, Enum.KeyCode.S
	clavier.Left, clavier.Right = Enum.KeyCode.A, Enum.KeyCode.D
	clavier.Parent = deplacer
	lier(deplacer, "Manette", Enum.KeyCode.Thumbstick1)

	dossier.Parent = ReplicatedStorage -- recommandation Roblox : contextes dans ReplicatedStorage (local au client)
	return {
		sol = sol,
		air = air,
		decoller = decoller,
		sautVol = sautVol,
		monter = monter,
		descendre = descendre,
		elan = elan,
		atterrir = atterrir,
		deplacer = deplacer,
	}
end

local tactile = Appareil.tactile

-- ===== Physique =====
local function retirerPieces()
	if pieces then
		pieces.lv:Destroy()
		pieces.ao:Destroy()
		pieces.att:Destroy()
		pieces = nil
	end
end

local function poserPieces(root: BasePart): Pieces
	if pieces and pieces.att.Parent == root then
		return pieces
	end
	retirerPieces()
	local att = Instance.new("Attachment")
	att.Name = "VolAttache"
	att.Parent = root
	local lv = Instance.new("LinearVelocity")
	lv.Name = "VolVitesse"
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	lv.MaxForce = math.huge
	lv.VectorVelocity = root.AssemblyLinearVelocity
	lv.Parent = root
	local ao = Instance.new("AlignOrientation")
	ao.Name = "VolOrientation"
	ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
	ao.Attachment0 = att
	ao.Responsiveness = 18
	ao.MaxTorque = math.huge
	ao.CFrame = root.CFrame.Rotation
	ao.Parent = root
	local p: Pieces = { att = att, lv = lv, ao = ao }
	pieces = p
	return p
end

local sonde = RaycastParams.new()
sonde.FilterType = Enum.RaycastFilterType.Exclude
sonde.RespectCanCollide = true

-- Hauteur Y du sol sous les pieds, exprimée en hauteur de la racine posée (nil : vide sous le joueur).
local function solSous(char: Model, root: BasePart, hum: Humanoid): number?
	local ignore: { Instance } = { char }
	local loc = Workspace:FindFirstChild("VisuelsLocaux")
	if loc then
		table.insert(ignore, loc)
	end
	sonde.FilterDescendantsInstances = ignore
	local hit = Workspace:Raycast(root.Position, Vector3.new(0, -500, 0), sonde)
	if not hit then
		return nil
	end
	return hit.Position.Y + DragonRoles.rootHeight(hum.HipHeight, root.Size.Y, hum.RigType == Enum.HumanoidRigType.R6)
end

local function attr(nom: string, defaut: number): number
	local v = lp:GetAttribute(nom)
	return if type(v) == "number" then v else defaut
end

local function sortir(hum: Humanoid?)
	if actif then
		actif = false
		chute = false
		retirerPieces()
		if hum and hum.Parent then
			hum.PlatformStand = false
			hum:ChangeState(Enum.HumanoidStateType.Freefall)
		end
	end
	if etat.etat ~= "Sol" then
		etat = VolMonture.nouveau(etat.cap)
	end
	excedent, vitesseTotale, vyCourant, elanTenu = 0, 0, 0, false
	if lp:GetAttribute("EnVol") then
		Net.event("VolMonture"):FireServer("atterrir")
	end
end

local function entrer(root: BasePart, hum: Humanoid)
	actif = true
	poserPieces(root)
	hum.PlatformStand = true
end

local function camera(dt: number, vitesse: number, croisiere: number, elan: number)
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	local k = 1 - math.exp(-Vol.Camera.Lissage * dt)
	local enVol = actif and not chute
	-- lot 25 : une scène (duel, éclosion) qui commence juste après un vol garde son propre champ, et une vue droite (plus bas)
	local libre = cam.CameraType == Enum.CameraType.Custom
	if enVol and libre and not champBase then
		champBase = cam.FieldOfView
	end
	local frac = if enVol
		then math.clamp((vitesse - croisiere * 0.5) / math.max(1, elan - croisiere * 0.5), 0, 1)
		else 0
	-- V253 suite : champ relatif au réglage du joueur, élargi par la vitesse et le piqué (vent)
	local champCible = if enVol
		then (champBase or SC.ChampBase)
			+ SensationsVol.champ(vitesse, croisiere, elan, vyCourant, reduit(), SC :: any)
			- SC.ChampBase
			+ (if reduit() then 0 else SP.ChampPassage * math.max(0, 1 - (os.clock() - passageA) / SP.DureePassage))
		else (champBase or cam.FieldOfView)
	if libre then
		cam.FieldOfView += (champCible - cam.FieldOfView) * SensationsVol.lissage(SC.LissageChamp, dt)
	end
	if libre and not enVol and champBase and math.abs(cam.FieldOfView - champBase) < 0.2 then
		cam.FieldOfView = champBase
		champBase = nil
	end
	-- recul : jamais plus près que Recul en vol, un peu plus loin à pleine vitesse
	local cible = if enVol then Vol.Camera.Recul + (Vol.Camera.ReculElan - Vol.Camera.Recul) * frac else 0
	recul += (cible - recul) * k
	if enVol then
		lp.CameraMinZoomDistance = math.min(math.max(recul, GameConfig.Mounts.MinZoom), lp.CameraMaxZoomDistance)
	elseif recul > 0.5 and lp:GetAttribute("Monture") ~= nil then
		lp.CameraMinZoomDistance = math.min(math.max(GameConfig.Mounts.MinZoom, recul * 0.5), lp.CameraMaxZoomDistance)
	end
end

local function pas(dt: number)
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not char or not hum or not root or hum.Health <= 0 then
		if actif then
			sortir(hum)
		end
		actions.sol.Enabled, actions.air.Enabled = false, false
		return
	end
	local monte = lp:GetAttribute("Monture") ~= nil
	local permis = monte and lp:GetAttribute("VolPermis") == true
	local now = os.clock()

	-- chute contrôlée après une capture en vol (le serveur a fait descendre le joueur de sa monture)
	local chuteA = lp:GetAttribute("ChuteControlee")
	if type(chuteA) == "number" and Workspace:GetServerTimeNow() - chuteA < 8 and not monte then
		local sol = solSous(char, root, hum)
		if sol and root.Position.Y - sol < 1.5 then
			if actif then
				sortir(hum)
			end
			lp:SetAttribute("ChuteControlee", nil) -- local : fin de la chute
		else
			if not actif or not chute then
				retirerPieces()
				entrer(root, hum)
				chute = true
				etat = VolMonture.nouveau(etat.cap)
			end
			local p = poserPieces(root)
			local horiz = Vector3.zero
			if not sol then
				-- aucun sol dessous : ramené vers le chemin (axe du couloir, x = 0)
				horiz = Vector3.new(-math.sign(root.Position.X) * Vol.Chute.RetourCouloir, 0, 0)
			end
			p.lv.VectorVelocity = horiz + Vector3.new(0, -Vol.Chute.VitesseMax, 0)
			p.ao.CFrame = root.CFrame.Rotation
		end
		camera(dt, 0, 1, 2)
		return
	elseif chute then
		sortir(hum)
	end

	if not permis then
		if actif then
			sortir(hum)
		end
		actions.sol.Enabled, actions.air.Enabled = false, false
		for _, b in { boutons.voler, boutons.monter, boutons.descendre, boutons.elan, boutons.atterrir } do
			b.Visible = false
		end
		effacerSaut(false)
		camera(dt, 0, 1, 2)
		return
	end

	local enVol = VolMonture.enVol(etat)
	actions.sol.Enabled = not enVol
	actions.air.Enabled = enVol
	local touch = tactile() and not ecranOccupe()
	effacerSaut(touch and enVol)
	boutons.voler.Visible = touch and not enVol
	boutons.monter.Visible = touch and enVol
	boutons.descendre.Visible = touch and enVol
	boutons.elan.Visible = touch and enVol
	boutons.atterrir.Visible = touch and enVol

	-- décollage au saut maintenu (clavier, manette, bouton de saut tactile)
	if not enVol then
		local tenu = actions.sautVol:GetState() == true or hum.Jump
		local enLair = hum.FloorMaterial == Enum.Material.Air
		sautTenu = if tenu and enLair then sautTenu + dt else 0
		if sautTenu >= 0.25 then
			basculer = true
			sautTenu = 0
		end
	end
	local demande = basculer
	basculer = false
	if demande and not enVol then
		if now < demandeA + 0.4 then
			demande = false -- anti-rebond
		else
			demandeA = now
			Net.event("VolMonture"):FireServer("decoller")
		end
	end
	-- le serveur a refusé (étourdi, plus de monture…) : on se pose
	if enVol and not lp:GetAttribute("EnVol") and now > demandeA + 1.5 then
		sortir(hum)
		return
	end

	-- entrée de déplacement : MoveDirection (joystick tactile compris), sinon action de secours relative à la caméra
	local dir = hum.MoveDirection
	if dir.Magnitude < 0.05 then
		local d2 = actions.deplacer:GetState() :: Vector2
		local cam = Workspace.CurrentCamera
		if cam and typeof(d2) == "Vector2" and d2.Magnitude > 0.1 then
			local avant = cam.CFrame.LookVector * Vector3.new(1, 0, 1)
			local droite = cam.CFrame.RightVector * Vector3.new(1, 0, 1)
			if avant.Magnitude > 0.01 then
				dir = (avant.Unit * d2.Y + droite.Unit * d2.X)
				if dir.Magnitude > 1 then
					dir = dir.Unit
				end
			end
		end
	end
	local axe = (if actions.monter:GetState() == true then 1 else 0)
		- (if actions.descendre:GetState() == true then 1 else 0)
	local sol = solSous(char, root, hum)
	local params: VolMonture.Params = {
		croisiere = attr("VolCroisiere", 30),
		elan = attr("VolElan", 40),
		montee = attr("VolMontee", 14),
		virage = math.rad(attr("VolVirage", 90)),
		acceleration = attr("VolAcceleration", 16),
		altitude = root.Position.Y,
		sol = sol or -math.huge,
		plafond = Espace.plafond(root.Position),
	}
	if not enVol then
		local _, yaw = root.CFrame:ToOrientation()
		etat.cap = yaw
	end
	local vx, vy, vz = VolMonture.pas(etat, {
		dirX = dir.X,
		dirZ = dir.Z,
		axe = axe,
		elan = actions.elan:GetState() == true,
		basculer = demande,
	}, params, Vol :: any, dt)
	dernierParams = params
	-- V253 suite : énergie de pente (piqué = plus vite, montée = plus lent), seulement en vol battu ou plané
	elanTenu = actions.elan:GetState() == true
	if etat.atterrir then
		excedent *= math.max(0, 1 - 6 * dt) -- la descente vers le sol ne relance pas la monture vers l'avant (F161)
	elseif etat.etat == "Vol" or etat.etat == "Plane" then
		excedent = SensationsVol.energie(
			excedent,
			etat.vitesse,
			vy,
			dt,
			params.croisiere,
			params.elan,
			Vol.VitesseMax,
			SV :: any
		)
	else
		excedent = 0
	end
	if excedent ~= 0 then
		local total = math.max(0, etat.vitesse + excedent)
		vx, vz = -math.sin(etat.cap) * total, -math.cos(etat.cap) * total
	end
	vitesseTotale = math.max(0, etat.vitesse + excedent)
	vyCourant = vy
	-- V324 : passage à grande vitesse (franchissement de 92 % de l'élan, réarmé sous 80 %)
	if etat.etat == "Vol" or etat.etat == "Plane" then
		local declenche
		passageArme, declenche = SensationsVol.passage(passageArme, vitesseTotale, params.elan, SP :: any)
		if declenche then
			passageA = os.clock()
			local s = State.Current and State.Current.settings
			local volume = if type(s) == "table" and type(s.volEffets) == "number" then s.volEffets else 1
			local souffle = Instance.new("Sound")
			souffle.SoundId = "rbxasset://sounds/action_falling.ogg" -- son livré avec Roblox (souffle d'air)
			souffle.PlaybackSpeed = 1.7
			souffle.Volume = 0.7 * volume
			souffle.Parent = game:GetService("SoundService")
			souffle:Play()
			task.delay(0.7, function()
				souffle:Destroy()
			end)
		end
	else
		passageArme = true
	end

	if VolMonture.enVol(etat) then
		if not actif then
			entrer(root, hum)
		end
		local p = poserPieces(root)
		-- mur invisible latéral de l'espace aérien (Config/Espace) : la vitesse vers l'extérieur est annulée
		local demi = Espace.demiLargeur(root.Position)
		if math.abs(root.Position.X) > demi - 2 and math.sign(vx) == math.sign(root.Position.X) then
			vx = 0
		end
		p.lv.VectorVelocity = Vector3.new(vx, vy, vz)
		-- le cavalier reste droit ; la monture s'incline (MountFx)
		p.ao.CFrame = CFrame.Angles(0, etat.cap, 0)
	elseif actif then
		sortir(hum)
	end
	camera(dt, vitesseTotale, params.croisiere, params.elan)
end

-- ===== API pour MountFx (ailes synchronisées, inclinaison) =====
-- Animation de la monture du joueur local et cadence des battements ; nil au sol.
function VolFx.animation(): (string?, number?)
	if not VolMonture.enVol(etat) or not dernierParams then
		return nil, nil
	end
	local p = dernierParams :: VolMonture.Params
	local anim, cadence = VolMonture.animation(etat, p)
	-- V253 suite : ailes toujours visibles (relances en plané, battements rapides en élan, montée, sur place)
	return SensationsVol.ailes(anim, cadence, os.clock(), etat.vy, vitesseTotale, elanTenu, p.montee, SV :: any)
end

-- V253 suite : effort du vol local (MountFx : traînées au bout des ailes, son des battements).
-- (vitesse horizontale réelle, vitesse d'élan permise, élan demandé)
function VolFx.effort(): (number, number, boolean)
	local p = dernierParams
	return vitesseTotale, if p then p.elan else 40, elanTenu
end

function VolFx.inclinaison(): (number, number)
	return etat.roulis, etat.tangage
end

function VolFx.enVol(): boolean
	return VolMonture.enVol(etat)
end

-- V253 : décollage demandé par le jeu (baptême de l'air, Controllers/BaptemeFx) ; même chemin que la touche F
-- (intention « decoller » envoyée au serveur, qui valide). Sans effet si le vol n'est pas permis.
function VolFx.demanderDecollage()
	if not VolMonture.enVol(etat) then
		basculer = true
	end
end

function VolFx.start()
	boutons = creerBoutons()
	actions = creerActions(boutons)
	-- audit F193 : une invite à MAINTENIR sur la même touche (« Adopter », rangée du haut d'un panneau) passe avant le
	-- décollage : F ou Y faisait les deux
	local invites: { [ProximityPrompt]: boolean } = {}
	local serviceInvites = game:GetService("ProximityPromptService")
	serviceInvites.PromptShown:Connect(function(p: ProximityPrompt)
		invites[p] = true
	end)
	serviceInvites.PromptHidden:Connect(function(p: ProximityPrompt)
		invites[p] = nil
	end)
	actions.decoller.Pressed:Connect(function()
		local f = UserInputService:IsKeyDown(Enum.KeyCode.F)
		local y = false
		for _, manette in UserInputService:GetConnectedGamepads() do -- la manette utilisée n'est pas toujours la première
			y = y or UserInputService:IsGamepadButtonDown(manette, Enum.KeyCode.ButtonY)
		end
		for p in invites do
			if p.Enabled and p.HoldDuration > 0 and p:IsDescendantOf(Workspace) then
				if (f and p.KeyboardKeyCode == Enum.KeyCode.F) or (y and p.GamepadKeyCode == Enum.KeyCode.ButtonY) then
					return
				end
			end
		end
		basculer = true
	end)
	actions.atterrir.Pressed:Connect(function()
		basculer = true
	end)
	lp.CharacterAdded:Connect(function()
		actif, chute = false, false
		pieces = nil
		etat = VolMonture.nouveau(0)
	end)
	RunService.PreSimulation:Connect(function(dt)
		pas(math.min(dt, 0.1))
	end)
	-- V253 suite : mouvements MANUELS de la caméra (souris clic droit ou verrouillée, doigt hors boutons, stick droit) :
	-- le suivi automatique se suspend, puis reprend progressivement (Sensations.Camera.RepriseApresControle)
	UserInputService.InputChanged:Connect(function(input, traite)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseMovement then
			if
				UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
				or UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
			then
				dernierControle = os.clock()
			end
		elseif t == Enum.UserInputType.Touch then
			if not traite then
				dernierControle = os.clock()
			end
		elseif input.KeyCode == Enum.KeyCode.Thumbstick2 then
			if input.Position.Magnitude > 0.25 then
				dernierControle = os.clock()
			end
		end
	end)
	-- Avant la lecture des commandes (déplacement relatif à la caméra) : on retire le décalage VISUEL d'anticipation
	-- de l'image précédente, pour que la direction demandée ne dépende jamais de lui (pas de virage qui s'entretient).
	RunService:BindToRenderStep("VolCameraAvant", Enum.RenderPriority.First.Value, function()
		local cam = Workspace.CurrentCamera
		if
			cam
			and focusApplique
			and math.abs(anticipationAppliquee) > 1e-5
			and cam.CameraType == Enum.CameraType.Custom
		then
			local f = focusApplique :: Vector3
			cam.CFrame = CFrame.new(f) * CFrame.Angles(0, -anticipationAppliquee, 0) * CFrame.new(-f) * cam.CFrame
		end
		anticipationAppliquee, focusApplique = 0, nil
	end)
	-- Après la caméra de Roblox : suivi amorti derrière la monture (persistant, sans anticipation), puis anticipation
	-- visuelle et léger roulis (autour de l'axe de visée : ne change pas la direction regardée).
	RunService:BindToRenderStep("VolCameraRoulis", Enum.RenderPriority.Camera.Value + 1, function(dt)
		local cam = Workspace.CurrentCamera
		local enVol = actif and not chute
		local moinsDeMouvements = reduit()
		if cam and enVol and cam.CameraType == Enum.CameraType.Custom and dernierParams then
			local p = dernierParams :: VolMonture.Params
			local focus = cam.Focus.Position
			local distance = (cam.CFrame.Position - focus).Magnitude
			local poids = SensationsVol.poidsSuivi(os.clock() - dernierControle, SC :: any)
			if poids > 0 and distance > 0.5 then
				local look = cam.CFrame.LookVector
				local yaw, pitch = SensationsVol.angles(look.X, look.Y, look.Z)
				local yawC, pitchC = SensationsVol.regard(etat.cap, 0, etat.tangage, moinsDeMouvements, SC :: any)
				local taux = SensationsVol.tauxSuivi(vitesseTotale, p.croisiere, p.elan, SC :: any)
				local k = SensationsVol.lissage(taux, dt) * poids
				yaw, pitch = SensationsVol.suivre(yaw, pitch, yawC, pitchC, k)
				local dx, dy, dz = SensationsVol.direction(yaw, pitch)
				local dir = Vector3.new(dx, dy, dz)
				cam.CFrame = CFrame.lookAt(focus - dir * distance, focus)
			end
			local yawA = SensationsVol.regard(0, etat.roulis, 0, moinsDeMouvements, SC :: any)
			anticipation += (yawA - anticipation) * SensationsVol.lissage(Vol.Camera.Lissage, dt)
		else
			anticipation += (0 - anticipation) * SensationsVol.lissage(Vol.Camera.Lissage * 1.5, dt)
		end
		if cam and math.abs(anticipation) > 1e-4 and cam.CameraType == Enum.CameraType.Custom then
			local f = cam.Focus.Position
			cam.CFrame = CFrame.new(f) * CFrame.Angles(0, anticipation, 0) * CFrame.new(-f) * cam.CFrame
			anticipationAppliquee, focusApplique = anticipation, f
		end
		local cible = if enVol then SensationsVol.roulisCamera(etat.roulis, moinsDeMouvements, SC :: any) else 0
		rollCam += (cible - rollCam) * (1 - math.exp(-Vol.Camera.Lissage * dt))
		if cam and math.abs(rollCam) > 0.0005 and cam.CameraType == Enum.CameraType.Custom then
			cam.CFrame *= CFrame.Angles(0, 0, rollCam) -- sur la vue fixe d'une scène, ces roulis s'additionnaient
		end
	end)
end

return VolFx
