--!strict
-- Arène (finalisation) : côté client du duel. N'affiche que ce que le serveur envoie et ne transmet que des
-- intentions (choix du dragon, Esquive, Capacité, Ultime, abandon). PROVISOIRE, écrit, non testé en jeu.
-- - Interface de combat (maquettes PREPARATION/ARENE 02 et 03) : cartes des combattants, PV, jauge d'ultime, chrono,
--   manches, rappel d'affinité, alerte de télégraphe, 3 gros boutons (même ordre et mêmes couleurs partout),
--   « Abandonner » à gauche, loin des actions ; choix caché du dragon ; écran de résultat.
-- - Commandes : Espace / B = Esquive, Q / X = Capacité, E / Y = Ultime, 1-2-3 = choix (ContextActionService).
-- - Caméra : plan latéral trois-quarts fixe du côté du joueur (README §4.3), rendue à la fin.
-- - Effets (tous les joueurs, y compris spectateurs proches) : cercle de télégraphe au sol, éclats, chiffres de dégâts,
--   « Esquive ! », runes qui s'allument pendant un ultime, marque cyan « REFLET · IA » sur un dragon piloté par l'IA.
-- - Garde le dernier profil d'arène reçu (écran Arène).

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local StarterGui = game:GetService("StarterGui")
local TextService = game:GetService("TextService")
local TweenService = game:GetService("TweenService")

local Shared = game.ReplicatedStorage.Shared
local Appareil = require(Shared.Util.Appareil)
local Neon = require(Shared.Util.Neon)
local Net = require(Shared.Net)
local Cfg = require(Shared.Config.Arene)
local AreneCombat = require(Shared.Logic.AreneCombat)
local CorpsVivant = require(Shared.Logic.CorpsVivant)
local HabitatsVol = require(Shared.Config.HabitatsVol) :: any
local Catalog = require(Shared.Catalog)
local CreatureAnim = require(script.Parent.CreatureAnim)
local Scene = require(script.Parent.Scene)
local Donnees = require(script.Parent.Parent.UI.Donnees)
local Kit = require(script.Parent.Parent.UI.Kit)
local Cartes = require(script.Parent.Parent.UI.Cartes)
local Royaume = require(script.Parent.Parent.UI.Royaume)

local AreneFx = {}
AreneFx.profil = nil :: { [string]: any }?
AreneFx.version = 0
AreneFx.surProfil = nil :: (() -> ())?

local player = Players.LocalPlayer
local hex = Color3.fromHex
local FONT_T, FONT = Enum.Font.FredokaOne, Enum.Font.BuilderSansExtraBold
local ENCRE = Kit.NOIR
local COUL = { esquive = hex("2490ff"), capacite = hex("ff8a1f"), ultime = hex("9b4dff") }
local NUIT, NUIT_BAS = "343753", "1c1e33" -- panneaux du duel, comme les fenêtres du jeu
-- audit F307 : une icône par action, la même sur les boutons du combat et sur les cartes du choix
local ICONE = { esquive = "speedPlayer", capacite = "strength", ultime = "sparkle" }

local majMarques: () -> ()
type Combat = {
	gui: ScreenGui,
	toi: string,
	info: { [string]: any },
	cartes: { [string]: { [string]: any } },
	vues: { [string]: any },
	actif: { [string]: any }?, -- cartes de la manche en cours (A, B)
	boutons: { [string]: { b: TextButton, voile: Frame } },
	choix: Frame,
	annonce: TextLabel,
	alerte: TextLabel,
	affinite: TextLabel,
	chrono: TextLabel,
	score: TextLabel,
	resultat: Frame,
	quitter: TextButton,
	phase: string,
}
local combat: Combat? = nil
local HAUT_FICHE = 62 -- hauteur minimale des fiches des combattants, en pixels (téléphone)

-- ===== petites aides d'interface (échelle : tout en proportions, lisible sur téléphone) =====
local function creer(classe: string, parent: Instance?, p: { [string]: any }): any
	local o = Instance.new(classe)
	for k, v in p do
		(o :: any)[k] = v
	end
	if parent then
		o.Parent = parent
	end
	return o
end
local function coin(o: Instance, r: number?)
	creer("UICorner", o, { CornerRadius = UDim.new(r or 0.2, 0) })
end
local function trait(o: Instance, c: Color3?, e: number?)
	creer("UIStroke", o, { Color = c or ENCRE, Thickness = e or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
-- fond en relief, plus clair en haut, comme le reste du jeu (audit F208 : aplats de couleur, aspect de prototype)
local function fond(o: Instance, haut: string, bas: string)
	(o :: any).BackgroundColor3 = Color3.new(1, 1, 1)
	creer("UIGradient", o, { Rotation = 90, Color = ColorSequence.new(hex(haut), hex(bas)) })
end
local function texte(parent: Instance, t: string, p: { [string]: any }): TextLabel
	local l = creer("TextLabel", parent, {
		BackgroundTransparency = 1,
		Font = FONT,
		Text = t,
		TextScaled = true,
		TextColor3 = Color3.new(1, 1, 1),
	})
	creer("UIStroke", l, { Color = ENCRE, Thickness = 1.5 })
	for k, v in p do
		(l :: any)[k] = v
	end
	return l
end
local function barre(parent: Instance, couleur: Color3, p: { [string]: any }): Frame
	local f = creer("Frame", parent, { BackgroundColor3 = Kit.PUITS })
	for k, v in p do
		(f :: any)[k] = v
	end
	coin(f, 0.5)
	trait(f, ENCRE, 1.5)
	local plein = creer("Frame", f, { Name = "Plein", BackgroundColor3 = couleur, Size = UDim2.fromScale(1, 1) })
	coin(plein, 0.5)
	return f
end
local function remplir(f: Frame, x: number)
	local p = f:FindFirstChild("Plein") :: Frame?
	if p then
		p.Size = UDim2.fromScale(math.clamp(if x == x then x else 0, 0, 1), 1)
	end
end

local function nomElement(e: string): string
	return Cfg.NomsElements[e] or e
end

-- plus grand corps (px) qui tient dans l × h ; aux petites tailles les lettres sont plus larges qu'en proportion
-- (audit F307 : « Quadrupède · Foudre » passait à la ligne et perdait « Foudre »), d'où la vérification à la taille finale
local function corps(t: string, police: Enum.Font, l: number, h: number): number
	local infini = Vector2.new(1e5, 1e5)
	local v = TextService:GetTextSize(t, 100, police, infini)
	local c = math.floor(math.max(6, math.min(l / math.max(1, v.X), h / math.max(1, v.Y)) * 100))
	while c > 6 and TextService:GetTextSize(t, c, police, infini).X > l do
		c -= 1
	end
	return c
end

local function envoyer(nom: string, ...: any)
	Net.event(nom):FireServer(...)
end

-- manette : le HUD coupe la sélection automatique, le duel doit donc désigner lui-même le bouton utile (A pour valider,
-- croix pour changer) ; rien n'est sélectionné pendant le combat, où B, X et Y sont les trois actions
local function viser(b: GuiObject?)
	if Kit.manette then
		GuiService.SelectedObject = b
	end
end

-- ===== caméra =====
-- Audit F307 : la caméra passe au-dessus des gradins. Un brasero et sa flamme montaient au milieu de l'image, et les
-- marches nues du premier rang en couvraient le bas. Ce côté du décor s'efface pendant le duel, chez ce joueur seulement.
local PLAN = Vector3.new(1, 0, 1)
local effaces: { [Instance]: boolean } = {}
local arrivees: RBXScriptConnection? = nil
local function rendreDecor()
	if arrivees then
		arrivees:Disconnect()
		arrivees = nil
	end
	for d in effaces do
		if d:IsA("Fire") then
			d.Enabled = true
		elseif d:IsA("BasePart") then
			d.LocalTransparencyModifier = 0
		end
	end
	table.clear(effaces)
end
local function degager(centre: Vector3, camera: Vector3)
	rendreDecor()
	local monde = Workspace:FindFirstChild("Monde")
	local colisee = monde and monde:FindFirstChild("ColiseeDesBlasons")
	if not colisee then
		return
	end
	local cote = (camera - centre) * PLAN
	local function effacer(d: Instance)
		local p = if d:IsA("Fire") then d.Parent else d
		if
			not p
			or not p:IsA("BasePart")
			or not (string.find(p.Name, "^Rang%d") or string.find(p.Name, "^Brasero"))
			or ((p.Position - centre) * PLAN):Angle(cote) > math.rad(40)
		then
			return
		end
		if d:IsA("Fire") then
			effaces[d] = true
			d.Enabled = false
		elseif d:IsA("BasePart") then
			effaces[d] = true
			d.LocalTransparencyModifier = 1
		end
	end
	for _, d in colisee:GetDescendants() do
		effacer(d)
	end
	arrivees = colisee.DescendantAdded:Connect(effacer) -- le Colisée arrive par morceaux
end
local function cameraCombat(centre: Vector3, toi: string)
	local cam = Workspace.CurrentCamera
	local c = Cfg.Colisee.Camera
	local s = if toi == "A" then 1 else -1
	local tel = Appareil.mobile()
	cam.CameraType = Enum.CameraType.Scriptable
	cam.FieldOfView = if tel then c.FovTelephone else c.Fov
	local pos = centre + Vector3.new(s * c.Distance * 0.35, c.Hauteur, -c.Distance)
	local cf = CFrame.lookAt(pos, centre + Vector3.new(0, 4, 0))
	degager(centre, pos)
	cam.CFrame = cf -- lot 25 : placée d'un coup ; en glissant depuis le village, elle traversait la herse et le mur
end
local function cameraNormale()
	rendreDecor()
	local cam = Workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Custom
	cam.FieldOfView = 70
end

-- ===== commandes =====
local ACTIONS = { "AreneEsquive", "AreneCapacite", "AreneUltime", "AreneChoix" }
local function lier()
	local function agir(action: string)
		return function(_: string, etat: Enum.UserInputState, _o: InputObject): Enum.ContextActionResult
			if etat == Enum.UserInputState.Begin and combat and combat.phase == "combat" then
				envoyer("ArenaAction", action)
			end
			return Enum.ContextActionResult.Sink
		end
	end
	local prio = Enum.ContextActionPriority.High.Value
	ContextActionService:BindActionAtPriority(
		"AreneEsquive",
		agir("esquive"),
		false,
		prio,
		Enum.KeyCode.Space,
		Enum.KeyCode.ButtonB
	)
	ContextActionService:BindActionAtPriority(
		"AreneCapacite",
		agir("capacite"),
		false,
		prio,
		Enum.KeyCode.Q,
		Enum.KeyCode.ButtonX
	)
	ContextActionService:BindActionAtPriority(
		"AreneUltime",
		agir("ultime"),
		false,
		prio,
		Enum.KeyCode.E,
		Enum.KeyCode.ButtonY
	)
	ContextActionService:BindActionAtPriority("AreneChoix", function(_, etat, o)
		if etat == Enum.UserInputState.Begin and combat and combat.phase == "choix" then
			local n = if o.KeyCode == Enum.KeyCode.One
				then 1
				elseif o.KeyCode == Enum.KeyCode.Two then 2
				elseif o.KeyCode == Enum.KeyCode.Three then 3
				else nil
			if n then
				envoyer("ArenaPick", n)
			end
		end
		return Enum.ContextActionResult.Pass
	end, false, prio, Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three)
end
local function delier()
	for _, a in ACTIONS do
		ContextActionService:UnbindAction(a)
	end
end

-- ===== interface de combat =====
local function carteCombattant(parent: Instance, droite: boolean): { [string]: any }
	local f = creer("Frame", parent, {
		AnchorPoint = Vector2.new(if droite then 1 else 0, 0),
		Position = UDim2.fromScale(if droite then 0.99 else 0.01, 0.02),
		Size = UDim2.fromScale(0.33, 0.15),
		BackgroundTransparency = 0.1,
	})
	fond(f, NUIT, NUIT_BAS)
	coin(f, 0.12)
	trait(f)
	local nom = texte(f, "", { Position = UDim2.fromScale(0.04, 0.04), Size = UDim2.fromScale(0.92, 0.26) })
	local sous = texte(f, "", {
		Position = UDim2.fromScale(0.04, 0.3),
		Size = UDim2.fromScale(0.92, 0.18),
		Font = Enum.Font.BuilderSansBold,
		TextColor3 = hex("ffe6a8"),
	})
	local pv = barre(f, hex("45c21f"), { Position = UDim2.fromScale(0.04, 0.52), Size = UDim2.fromScale(0.92, 0.2) })
	local pvT = texte(pv, "", { Size = UDim2.fromScale(1, 1), ZIndex = 3 })
	local jauge = barre(f, COUL.ultime, { Position = UDim2.fromScale(0.04, 0.78), Size = UDim2.fromScale(0.92, 0.14) })
	local ia = texte(f, "REFLET · IA", {
		AnchorPoint = Vector2.new(if droite then 1 else 0, 0),
		Position = UDim2.fromScale(if droite then 1 else 0, 1.04),
		Size = UDim2.fromScale(0.5, 0.24),
		BackgroundTransparency = 0,
		BackgroundColor3 = hex("1aa6c4"),
		Visible = false,
	})
	coin(ia, 0.3)
	return { f = f, nom = nom, sous = sous, pv = pv, pvT = pvT, jauge = jauge, ia = ia }
end

local function boutonAction(
	parent: Instance,
	cle: string,
	titre: string,
	touche: string,
	x: number,
	y: number,
	t: number
): { b: TextButton, voile: Frame }
	local b = creer("TextButton", parent, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(x, y),
		Size = UDim2.fromScale(t, t),
		BackgroundColor3 = COUL[cle],
		Text = "",
		AutoButtonColor = true,
	})
	creer("UIAspectRatioConstraint", b, { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Height })
	creer("UIGradient", b, { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), hex("a9a9bd")) })
	coin(b, 0.5)
	trait(b, nil, 3)
	-- au-dessus du voile de recharge : le nom reste blanc (« Ultime » était gris sur violet, audit F307)
	local doigt = Appareil.tactile()
	Kit.icone(b, ICONE[cle], 1, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, if doigt then 0.36 else 0.31),
		Size = UDim2.fromScale(0.46, 0.46),
		ZIndex = 5,
	})
	texte(b, titre, {
		Position = UDim2.fromScale(0.09, if doigt then 0.59 else 0.54),
		Size = UDim2.fromScale(0.82, 0.21),
		Font = FONT_T,
		ZIndex = 5,
	})
	texte(b, touche, {
		Position = UDim2.fromScale(0.22, 0.75),
		Size = UDim2.fromScale(0.56, 0.16),
		TextColor3 = hex("ffe6a8"),
		Visible = not doigt,
		ZIndex = 5,
	})
	-- recharge : un cercle entier, coupé par un dégradé (audit F208 : le rectangle arrondi dépassait du bouton rond)
	local voile = creer("Frame", b, {
		Name = "Voile",
		BackgroundColor3 = Color3.new(0, 0, 0),
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 4,
	})
	coin(voile, 0.5)
	creer("UIGradient", voile, { Rotation = 90 })
	b.Activated:Connect(function()
		if combat and combat.phase == "combat" then
			envoyer("ArenaAction", cle)
		end
	end)
	return { b = b, voile = voile }
end

-- interface du jeu masquée pendant le duel (vu à l'image le 2026-12-18 : HUD, sac et conseils par-dessus le combat)
local masques: { ScreenGui } = {}
local chatAvant: boolean? = nil -- au téléphone, sa bulle prend la place de la fiche du joueur : masqué, comme par un menu
local function masquerHud()
	if chatAvant == nil and Appareil.format() == "Phone" then
		chatAvant = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Chat)
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, false)
	end
	for _, g in player:WaitForChild("PlayerGui"):GetChildren() do
		if g:IsA("ScreenGui") and g.Name ~= "AreneCombat" and g.Enabled and g.Name ~= "Chat" then
			g.Enabled = false
			table.insert(masques, g)
		end
	end
end
local function rendreHud()
	for _, g in masques do
		if g.Parent then
			g.Enabled = true
		end
	end
	table.clear(masques)
	if chatAvant then
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, true)
	end
	chatAvant = nil
end

local function fermerCombat()
	local c = combat
	if not c then
		return
	end
	combat = nil
	delier()
	viser(nil)
	c.gui:Destroy()
	cameraNormale()
	rendreHud()
	majMarques()
end

local function construireCombat(info: { [string]: any }): Combat
	local gui = creer("ScreenGui", player:WaitForChild("PlayerGui"), {
		Name = "AreneCombat",
		ResetOnSpawn = false,
		IgnoreGuiInset = false,
		DisplayOrder = 40,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling, -- comme le reste du jeu : boutons et portraits du Kit
	})
	masquerHud()
	local racine = creer("Frame", gui, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
	local moi = carteCombattant(racine, false)
	local lui = carteCombattant(racine, true)
	lui.ia.Visible = info.adversaire.ia
	lui.ia.Text = if info.adversaire.reflet then "REFLET · IA" else "IA"
	lui.ia.Size = UDim2.fromScale(if info.adversaire.reflet then 0.5 else 0.16, 0.24)
	-- audit F307 : chrono et score sur une plaque, affinité sur une pastille (posés à même le décor avant)
	local plaque = creer("Frame", racine, { AnchorPoint = Vector2.new(0.5, 0), BackgroundTransparency = 0.1 })
	fond(plaque, NUIT, NUIT_BAS)
	coin(plaque, 0.12)
	trait(plaque)
	local chrono = texte(plaque, "", {
		Position = UDim2.fromScale(0.06, 0.06),
		Size = UDim2.fromScale(0.88, 0.52),
		Font = FONT_T,
	})
	local score = texte(plaque, "0 - 0", {
		Position = UDim2.fromScale(0.06, 0.58),
		Size = UDim2.fromScale(0.88, 0.35),
		TextColor3 = hex("ffc42e"),
	})
	local affinite = texte(racine, "", {
		AnchorPoint = Vector2.new(0.5, 0),
		Font = Enum.Font.BuilderSansBold,
		TextScaled = false,
		BackgroundColor3 = Kit.NOIR,
		BackgroundTransparency = 0.35,
		Visible = false,
	})
	coin(affinite, 0.5)
	-- lot 25 : l'annonce au-dessus des dragons (elle couvrait la tête de l'adversaire), l'alerte sur le sable vide devant eux, à
	-- côté d'« Esquive » (elle couvrait le dragon du joueur et le cercle rouge qu'elle demande de surveiller)
	local annonce = texte(racine, "", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.3),
		Size = UDim2.fromScale(0.6, 0.1),
		Font = FONT_T,
		TextColor3 = hex("ffc42e"),
	})
	local alerte = texte(racine, "", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.4, 0.74),
		Size = UDim2.fromScale(0.42, 0.07),
		Font = FONT_T,
		TextColor3 = hex("ff4d4d"),
	})
	-- la touche affichée est celle du clavier du joueur : KeyCode.Q est marquée « A » sur un clavier français
	local manette = Kit.manette
	local toucheQ = UserInputService:GetStringForKeyCode(Enum.KeyCode.Q)
	local boutons = {
		esquive = boutonAction(racine, "esquive", "Esquive", if manette then "B" else "Espace", 0.66, 0.84, 0.16),
		capacite = boutonAction(
			racine,
			"capacite",
			"Capacité",
			if manette then "X" elseif toucheQ ~= "" then string.upper(toucheQ) else "Q",
			0.78,
			0.7,
			0.16
		),
		ultime = boutonAction(racine, "ultime", "Ultime", if manette then "Y" else "E", 0.9, 0.84, 0.2),
	}
	local partir = if info.mode == "classe" then "Abandonner" else "Quitter l'entraînement"
	local confirme = 0
	local quitter: Kit.Bouton
	quitter = Kit.bouton(racine, partir, { cle = "AreneQuitter", c = "neutre", t = 1.4 }, {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0.02, 0.97),
		Size = UDim2.fromOffset(Kit.px(19), math.max(Kit.px(3.8), if Appareil.tactile() then 40 else 0)),
	}, function()
		if os.clock() - confirme < 3 then
			envoyer("ArenaForfeit")
			return
		end
		confirme = os.clock()
		quitter.texte(if info.mode == "classe" then "Confirmer : défaite classée" else "Confirmer")
		task.delay(3, function()
			if quitter.o.Parent then
				quitter.texte(partir)
			end
		end)
	end)
	-- audit F174 : les boutons Roblox couvraient le nom et la vie du joueur (au téléphone, presque toute la fiche). Les
	-- deux fiches, de même taille, tiennent entre ces boutons et le chrono ; l'affinité passe dessous.
	local function placer()
		local l, h = gui.AbsoluteSize.X, gui.AbsoluteSize.Y
		if l < 1 or h < 1 then
			return
		end
		local x = math.max(0.01 * l, GuiService.TopbarInset.Min.X - gui.AbsolutePosition.X + 6)
		local y, haut = 0.02 * h, math.max(0.15 * h, HAUT_FICHE)
		local taille = UDim2.fromOffset(math.min(0.33 * l, l / 2 - math.max(0.06 * l, 44) - x), haut)
		moi.f.Position, moi.f.Size = UDim2.fromOffset(x, y), taille
		lui.f.Position, lui.f.Size = UDim2.new(0.99, 0, 0, y), taille
		plaque.Position = UDim2.new(0.5, 0, 0, y)
		plaque.Size = UDim2.fromOffset(2 * math.max(0.06 * l, 44) - 12, haut)
		local ha = math.max(0.042 * h, 20)
		affinite.TextSize = math.floor(ha * 0.72)
		local large = TextService:GetTextSize(affinite.Text, affinite.TextSize, affinite.Font, Vector2.new(1e5, 1e5)).X
		affinite.Position = UDim2.new(0.5, 0, 0, y + haut + 6)
		affinite.Size = UDim2.fromOffset(large + 1.2 * ha, ha)
		affinite.Visible = affinite.Text ~= ""
		annonce.Position = UDim2.new(0.5, 0, 0, math.max(0.3 * h, y + haut + ha + 10 + 0.05 * h)) -- jamais sur l'affinité
	end
	placer()
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(placer)
	affinite:GetPropertyChangedSignal("Text"):Connect(placer)
	local barreRoblox = GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(placer)
	gui.Destroying:Connect(function()
		barreRoblox:Disconnect()
	end)
	local choix = creer("Frame", racine, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.6),
		Size = UDim2.fromScale(0.8, 0.36),
		BackgroundTransparency = 0.08,
		Visible = false,
	})
	fond(choix, NUIT, NUIT_BAS)
	coin(choix, 0.06)
	trait(choix, nil, 3)
	local resultat = creer("Frame", racine, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.56, 0.6),
		Visible = false,
		ZIndex = 10,
	})
	fond(resultat, NUIT, NUIT_BAS)
	coin(resultat, 0.05)
	trait(resultat, nil, 3)
	return {
		gui = gui,
		toi = info.toi,
		info = info,
		cartes = {},
		vues = { moi = moi, lui = lui },
		actif = nil,
		boutons = boutons,
		choix = choix,
		annonce = annonce,
		alerte = alerte,
		affinite = affinite,
		chrono = chrono,
		score = score,
		resultat = resultat,
		quitter = quitter.o,
		phase = "intro",
	}
end

-- Esquive, Capacité et Ultime : seulement pendant une manche (ils dépassaient derrière le choix et le résultat, F174)
local function actions(c: Combat, visible: boolean)
	for _, x in c.boutons do
		x.b.Visible = visible
	end
end

-- place disponible (une interface tout juste créée n'a pas encore de taille)
local function taille(c: Combat): (number, number)
	local v = c.gui.AbsoluteSize
	if v.X < 2 or v.Y < 2 then
		v = Workspace.CurrentCamera.ViewportSize
	end
	return v.X, v.Y
end

local function montrerChoix(c: Combat, data: { [string]: any })
	c.phase = "choix"
	actions(c, false)
	local f = c.choix
	for _, x in f:GetChildren() do
		if x:IsA("GuiObject") then
			x:Destroy()
		end
	end
	f.Visible = true
	-- audit F208 : chaque carte montre le dragon (seulement des noms avant). Au téléphone, le panneau prend plus de place :
	-- il n'y a encore aucun combat derrière
	local L, H = taille(c)
	local hc = math.max(H * 0.36, math.min(170, H * 0.5))
	-- audit F307 : panneau plus large et portrait plus étroit au téléphone (le nom des attaques y faisait 7 px)
	local petit = H < 500
	local large = if petit then 0.95 else 0.8
	f.Size = UDim2.new(large, 0, 0, hc)
	f.Position = UDim2.fromScale(0.5, if petit then 0.57 else 0.6)
	local lc, m = large * L * 0.3, large * L * 0.012
	local vl, vh = math.floor(math.min(hc * 0.59, lc * (if petit then 0.32 else 0.38))), math.floor(hc * 0.59)
	local x0 = vl + 2 * m
	texte(f, `Manche {data.manche} : choisis ton dragon ({data.temps} s)`, {
		Position = UDim2.fromScale(0.03, 0.03),
		Size = UDim2.fromScale(0.94, 0.16),
		Font = FONT_T,
	})
	local eq = c.info.moi.equipe
	local premier: GuiObject? = nil
	-- audit F307 : même taille de lettres d'une carte à l'autre (un nom court était deux fois plus gros qu'un long)
	local rangs: { [number]: { corps: number, l: { TextLabel } } } = {}
	for i, carte in eq do
		local dispo = table.find(data.disponibles, i) ~= nil
		local b = creer("TextButton", f, {
			Position = UDim2.fromScale(0.025 + (i - 1 + (Cfg.Match.TailleEquipe - #eq) / 2) * 0.325, 0.24), -- centrées
			Size = UDim2.fromScale(0.3, 0.7),
			Text = "",
			AutoButtonColor = dispo,
			Selectable = dispo,
			SelectionImageObject = Kit.HALO,
		})
		if dispo and not premier then
			premier = b
		end
		b.BackgroundColor3 = if dispo
			then (Kit.RARETE[carte.rarete] or Kit.RARETE.Commun):Lerp(Kit.NOIR, 0.6)
			else Kit.PUITS
		coin(b, 0.1)
		trait(b)
		local vue = Cartes.vue(b, vl, vh, {
			rarete = carte.rarete,
			mutation = carte.mutation,
			cle = "D_" .. carte.species,
			depart = carte.depart,
			place = "duel" .. i,
		})
		vue.AnchorPoint, vue.Position = Vector2.new(0, 0.5), UDim2.new(0, m, 0.5, 0)
		if not dispo then
			local voile = creer("Frame", vue, {
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 0.45,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 5,
			})
			Kit.coin(voile, 0.7)
			texte(voile, "Déjà engagé", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.92, 0.2),
			})
		end
		local function ligne(rang: number, t: string, y: number, h: number, p: { [string]: any }?, cle: string?)
			local x = x0
			if cle then
				local cote = math.floor(h * hc * 0.7 * 1.15)
				Kit.icone(b, ICONE[cle], 1, {
					Position = UDim2.new(0, x, y - h * 0.08, 0),
					Size = UDim2.fromOffset(cote, cote),
				})
				x += cote + 4
			end
			local o: { [string]: any } = p or {}
			o.Position, o.Size = UDim2.new(0, x, y, 0), UDim2.new(1, -x - m, h, 0)
			o.TextXAlignment, o.TextScaled, o.TextWrapped = Enum.TextXAlignment.Left, false, false
			local label = texte(b, t, o)
			local r: { corps: number, l: { TextLabel } } = rangs[rang] or { corps = 1000, l = {} }
			r.corps = math.min(r.corps, corps(t, label.Font, lc - x - m, h * hc * 0.7))
			table.insert(r.l, label)
			rangs[rang] = r
		end
		local petite = Enum.Font.BuilderSansBold
		ligne(1, `{i}. {carte.nom}`, 0.07, 0.21)
		-- petit écran : la famille seule (à deux, illisible) ; l'élément se lit toujours sur l'icône du portrait
		local famille = Donnees.nom(carte.famille)
		ligne(2, if petit then famille else `{famille} · {nomElement(carte.element)}`, 0.31, 0.16, { Font = petite })
		Cartes.element(b, carte.element, math.max(1.9, vh * 0.2 / Kit.rem), {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0, m + 4, 0.5, 4 - vh / 2),
			ZIndex = 6,
		})
		ligne(3, carte.capacite, 0.54, 0.16, { Font = petite, TextColor3 = hex("ffe6a8") }, "capacite")
		ligne(3, carte.ultime, 0.76, 0.16, { Font = petite, TextColor3 = hex("ffe6a8") }, "ultime")
		b.Activated:Connect(function()
			if dispo then
				envoyer("ArenaPick", i)
				for _, o in f:GetChildren() do
					if o:IsA("TextButton") then
						o.BackgroundTransparency = if o == b then 0 else 0.5
					end
				end
			end
		end)
	end
	local limite = math.huge
	for rang = 1, 3 do -- le nom, puis la famille, puis les attaques : jamais plus gros que la ligne du dessus
		local r = rangs[rang]
		if r then
			limite = math.min(limite, r.corps)
			for _, l in r.l do
				l.TextSize = limite
			end
		end
	end
	viser(premier)
end

local function majAffinite(c: Combat, a: { [string]: any }, b: { [string]: any })
	local mien = if c.toi == "A" then a else b
	local bat, faible = AreneCombat.forceFaiblesse(mien.element, Cfg)
	c.affinite.Text =
		`{nomElement(mien.element)} bat {nomElement(bat or "?")} · ta faiblesse : {nomElement(faible or "?")}`
end

local function montrerResultat(c: Combat, r: { [string]: any })
	c.phase = "fin"
	actions(c, false)
	c.choix.Visible = false
	c.annonce.Text = "" -- « Manche gagnée ! » restait écrit au-dessus de la fenêtre
	c.alerte.Text = ""
	c.affinite.Text = ""
	c.quitter.Visible = false -- audit F201 : « Abandonner » restait proposé sous le résultat
	local f = c.resultat
	f.Visible = true
	-- audit F207 : hauteur selon le nombre de lignes. Fixe, elle laissait un grand vide après un entraînement et
	-- écrivait sous « Continuer » dès la septième ligne (victoire classée avec récompenses)
	local _, H = taille(c)
	local marge, hTitre = H * 0.022, math.clamp(H * 0.11, 32, 90)
	local hLigne, hBouton = math.clamp(H * 0.052, 17, 42), math.max(H * 0.08, 40)
	local titre = if r.score == 1 then "Victoire !" elseif r.score == 0 then "Défaite" else "Égalité"
	texte(f, titre, {
		Position = UDim2.new(0.05, 0, 0, marge),
		Size = UDim2.new(0.9, 0, 0, hTitre),
		Font = FONT_T,
		TextColor3 = if r.score == 1 then hex("ffc42e") else Color3.new(1, 1, 1),
		ZIndex = 11,
	})
	local lignes = {}
	if r.raison == "abandon" or r.raison == "deconnexion" then
		table.insert(
			lignes,
			if r.abandon == r.toi
				then (if r.mode == "classe"
					then "Tu as quitté le duel : défaite classée."
					else "Tu as quitté l'entraînement.")
				else `{r.adversaire} a quitté le duel : victoire.`
		)
	end
	if r.adversaireIA then
		table.insert(lignes, `Adversaire : {r.adversaire} (IA)`)
	end
	local b = r.bilan
	if r.mode ~= "classe" then
		table.insert(lignes, "Entraînement : ni points ni médailles.")
	elseif b then
		local d = math.floor(b.deltaPoints + 0.5)
		table.insert(lignes, `Points de rang : {if d >= 0 then "+" else ""}{d}`)
		table.insert(
			lignes,
			`Médailles draconiques : +{b.medailles}` .. (if b.premiereDuJour then " (1re victoire du jour)" else "")
		)
		if b.palierApres > b.palierAvant then
			table.insert(lignes, "Nouveau rang : " .. Cfg.Paliers[b.palierApres].nom .. " !")
		end
		for _, id in b.debloques do
			for _, rec in Cfg.Recompenses do
				if rec.id == id then
					table.insert(lignes, "Débloqué : " .. rec.nom)
				end
			end
		end
	end
	for i, l in lignes do
		texte(f, l, {
			Position = UDim2.new(0.06, 0, 0, marge + hTitre + (i - 1) * hLigne),
			Size = UDim2.new(0.88, 0, 0, hLigne * 0.86),
			Font = Enum.Font.BuilderSansBold,
			ZIndex = 11,
		})
	end
	local total = 3.5 * marge + hTitre + #lignes * hLigne + hBouton
	f.Size = UDim2.new(0.56, 0, 0, total)
	-- au milieu, ou juste sous les fiches quand il est haut (petit écran)
	local sousFiches = 0.02 * H + math.max(0.15 * H, HAUT_FICHE) + 6 + total / 2
	f.Position = UDim2.new(0.5, 0, 0, math.min(math.max(H / 2, sousFiches), H - total / 2 - 2))
	-- audit F307 : lettres à la hauteur du bouton (petites sur un grand écran)
	local ok = Kit.bouton(f, "Continuer", {
		cle = "AreneContinuer",
		c = "vert",
		t = 0.42 * hBouton / Kit.rem,
		gros = true,
	}, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -1.25 * marge),
		Size = UDim2.fromOffset(3.8 * hBouton, hBouton),
		ZIndex = 11,
	}, fermerCombat)
	viser(ok.o)
	task.delay(Cfg.Match.TempsResultat + 6, function()
		if combat == c then
			fermerCombat()
		end
	end)
end

-- ===== effets 3D (tous les joueurs) =====
local function combattants(duel: number): { [string]: Model }
	local out = {}
	local monde = Workspace:FindFirstChild("Monde")
	local col = monde and monde:FindFirstChild("ColiseeDesBlasons")
	if not col then
		return out
	end
	for _, m in col:GetChildren() do
		if m:IsA("Model") and m:GetAttribute("AreneDuel") == duel then
			out[m:GetAttribute("AreneCote") :: string] = m
		end
	end
	return out
end

local function sol(m: Model): Vector3
	local cf, t = m:GetBoundingBox()
	return Vector3.new(cf.Position.X, cf.Position.Y - t.Y / 2 + 0.2, cf.Position.Z)
end

local function eclat(at: Vector3, couleur: Color3, taille: number, duree: number)
	local p = creer("Part", Workspace, {
		Name = "AreneEclat",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Shape = Enum.PartType.Ball,
		Material = Enum.Material.Neon,
		Color = Neon.pour(couleur),
		Size = Vector3.one * taille * 0.3,
		Position = at,
		Transparency = 0.2,
	})
	TweenService:Create(p, TweenInfo.new(duree), { Size = Vector3.one * taille, Transparency = 1 }):Play()
	task.delay(duree, p.Destroy, p)
end

local bulles: { [Model]: { BillboardGui } } = {}
local function bulle(m: Model, t: string, couleur: Color3)
	local cf, taille = m:GetBoundingBox()
	local a = creer("Part", Workspace, {
		Name = "AreneTexte",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		Transparency = 1,
		Size = Vector3.one,
		Position = cf.Position + Vector3.new(0, taille.Y / 2 + 2, 0),
	})
	local bb = creer("BillboardGui", a, { Size = UDim2.fromOffset(160, 50), AlwaysOnTop = true, MaxDistance = 180 })
	texte(bb, t, { Size = UDim2.fromScale(1, 1), Font = FONT_T, TextColor3 = couleur })
	TweenService:Create(a, TweenInfo.new(0.9), { Position = a.Position + Vector3.new(0, 4, 0) }):Play()
	-- lot 25 : deux coups rapprochés écrivaient leurs chiffres l'un sur l'autre ; les plus anciens montent d'une ligne
	local la: { BillboardGui } = bulles[m] or {}
	bulles[m] = la
	for i, x in la do
		TweenService:Create(x, TweenInfo.new(0.1), { SizeOffset = Vector2.new(0, 0.85 * (#la - i + 1)) }):Play()
	end
	table.insert(la, bb)
	task.delay(0.9, function()
		table.remove(la, 1) -- même durée pour toutes : la première partie est la plus ancienne
		if #la == 0 then
			bulles[m] = nil
		end
		a:Destroy()
	end)
end

local function telegraphe(m: Model, kind: string, duree: number, couleur: Color3)
	local d = if kind == "ultime" then 18 else 11
	local p = creer("Part", Workspace, {
		Name = "AreneTelegraphe",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Shape = Enum.PartType.Cylinder,
		Material = Enum.Material.Neon,
		Color = Neon.pour(couleur),
		Transparency = 0.55,
		Size = Vector3.new(0.2, 2, 2),
		CFrame = CFrame.new(sol(m)) * CFrame.Angles(0, 0, math.pi / 2),
	})
	TweenService:Create(p, TweenInfo.new(duree), { Size = Vector3.new(0.2, d, d), Transparency = 0.25 }):Play()
	task.delay(duree + 0.15, p.Destroy, p)
end

local function runes(allumer: boolean)
	local monde = Workspace:FindFirstChild("Monde")
	local col = monde and monde:FindFirstChild("ColiseeDesBlasons")
	if not col then
		return
	end
	for _, n in { "RuneExterieure", "RuneInterieure" } do
		local r = col:FindFirstChild(n) :: BasePart?
		if r then
			TweenService:Create(r, TweenInfo.new(0.25), { Transparency = if allumer then 0 else 0.5 }):Play()
		end
	end
end

local function surFx(data: { [string]: any })
	local mods = combattants(data.duel)
	for _, e in data.evenements do
		local att = mods[e.cote]
		local def = mods[if e.cote == "A" then "B" else "A"]
		if e.type == "telegraphe" and att and def then
			telegraphe(def, e.kind, e.valeur or 0.6, if e.kind == "ultime" then COUL.ultime else hex("ff3030"))
			CreatureAnim.oneShot(att, "Rugissement")
			if e.kind == "ultime" then
				runes(true)
				task.delay(1.4, runes, false)
			end
			if combat and e.cote ~= combat.toi then
				combat.alerte.Text = if e.kind == "ultime"
					then "ULTIME ADVERSE : ESQUIVE !"
					else "Capacité adverse : esquive !"
				task.delay(e.valeur or 0.6, function()
					if combat then
						combat.alerte.Text = ""
					end
				end)
			end
		elseif e.type == "coup" and def then
			local fort = e.kind ~= "base"
			eclat(
				sol(def) + Vector3.new(0, 3, 0),
				if fort then COUL[e.kind] or hex("ffffff") else hex("fff1c0"),
				if fort then 10 else 4,
				0.35
			)
			if fort or (combat ~= nil) then
				bulle(
					def,
					"-" .. math.floor((e.valeur or 0) + 0.5),
					if fort then hex("ffc42e") else Color3.new(1, 1, 1)
				)
			end
		elseif e.type == "esquive" then
			local m = mods[e.cote]
			if m then
				bulle(m, "Esquive !", hex("4fe6ff"))
			end
		elseif e.type == "annule" and att then
			bulle(att, "Étourdi !", hex("ffe14d"))
		end
	end
end

-- audit F39 : les combattants respirent et bougent (avant : figés sur leur plot), ailes à l'échelle de la base
local function animer(m: Instance)
	if not m:IsA("Model") or not m:GetAttribute("AreneCote") then
		return
	end
	local sp = Catalog.Dragons[m:GetAttribute("AreneEspece") :: any]
	if sp then
		CreatureAnim.allongerAiles(m, CorpsVivant.facteurAiles(sp.id, sp.archetype or "", HabitatsVol.Ailes))
	end
	CreatureAnim.loop(m, "Repos")
end

-- audit F307 : dans son propre duel, le joueur lit déjà « IA » sur la fiche de l'adversaire ; la marque posée au-dessus du
-- dragon est pour les spectateurs
function majMarques()
	local monde = Workspace:FindFirstChild("Monde")
	local col = monde and monde:FindFirstChild("ColiseeDesBlasons")
	for _, m in if col then col:GetChildren() else {} do
		local a = m:FindFirstChild("MarqueIA")
		local bb = a and a:FindFirstChildOfClass("BillboardGui")
		if bb then
			bb.Enabled = combat == nil
		end
	end
end

-- marque des dragons pilotés par l'IA (jamais présentés comme des joueurs)
local function marquerIA(m: Instance)
	if not m:IsA("Model") or m:GetAttribute("AreneIA") ~= true then
		return
	end
	creer("Highlight", m, {
		FillTransparency = 1,
		OutlineColor = hex("4fe6ff"),
		DepthMode = Enum.HighlightDepthMode.Occluded,
	})
	local cf, t = m:GetBoundingBox()
	local a = creer("Part", m, {
		Name = "MarqueIA",
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		Transparency = 1,
		Size = Vector3.one,
		Position = cf.Position + Vector3.new(0, t.Y / 2 + 3, 0),
	})
	local bb = creer("BillboardGui", a, {
		Size = UDim2.fromOffset(64, 34),
		MaxDistance = 200,
		Enabled = combat == nil,
	})
	local l = texte(bb, "IA", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 0,
		BackgroundColor3 = hex("1aa6c4"),
	})
	coin(l, 0.3)
end

-- ===== état à 10 Hz =====
local function surEtat(e: { [string]: any })
	local c = combat
	if not c or c.phase ~= "combat" then
		return
	end
	local mien, sien = e[c.toi], e[if c.toi == "A" then "B" else "A"]
	for _, x in { { c.vues.moi, mien }, { c.vues.lui, sien } } :: { { any } } do
		local v, s = x[1], x[2]
		remplir(v.pv, s.pv / s.pvMax)
		v.pvT.Text = `{math.ceil(s.pv)} / {math.floor(s.pvMax)}`
		remplir(v.jauge, s.jauge / Cfg.Combat.Jauge)
	end
	local reste = math.max(0, Cfg.Combat.DureeMax - e.t)
	c.chrono.Text = string.format("%d s", math.ceil(reste))
	local CC = Cfg.Combat
	local function voile(cle: string, part: number)
		local v = c.boutons[cle].voile
		v.Visible = part > 0.01
		local g = v:FindFirstChildOfClass("UIGradient")
		if g and v.Visible then
			local k = math.clamp(1 - part, 0.001, 0.998)
			local n = NumberSequenceKeypoint.new
			g.Transparency = NumberSequence.new({ n(0, 1), n(k, 1), n(k + 0.001, 0.45), n(1, 0.45) })
		end
	end
	local vit = 1
	if c.actif then
		vit = Cfg.Familles[c.actif[c.toi].famille].vit
	end
	voile("esquive", mien.rcEsquive / (CC.EsquiveRecharge / vit))
	voile("capacite", if mien.prep or mien.etourdi then 1 else mien.rcCapacite / CC.CapaciteRecharge)
	voile("ultime", if mien.prep or mien.etourdi then 1 else 1 - mien.jauge / CC.Jauge)
end

-- ===== recherche d'un adversaire (audit F35 : rien ne disait que la recherche continuait) =====
local recherche: ScreenGui? = nil
local function majRecherche(enFile: boolean, debut: number?)
	if not enFile then
		if recherche then
			recherche:Destroy()
			recherche = nil
		end
		return
	end
	if recherche then
		return
	end
	local gui = creer("ScreenGui", player:WaitForChild("PlayerGui"), {
		Name = "AreneRecherche",
		ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets, -- comme le HUD
		DisplayOrder = 6,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	recherche = gui
	local b: Royaume.Bandeau
	local Hud = require((script.Parent.Parent :: any).UI.Hud) :: any
	Hud.avec(function()
		b = Hud.bandeau(gui, "Recherche", { -- nom lu par Kit.basBandeau
			{
				cle = "AreneAnnuler",
				texte = "Annuler",
				l = if Kit.tel() then 7.4 else 6.6,
				clic = function()
					envoyer("ArenaCancel")
				end,
			},
		}, true)
	end)
	local depuis = debut or os.clock()
	gui:SetAttribute("Depuis", depuis)
	task.spawn(function()
		while recherche == gui do
			-- F339 : une fenêtre ou une scène a tout l'écran (« Annuler » prenait ses clics ; il est aussi dans l'écran Arène),
			-- et l'introduction garde une seule phrase à la fois
			gui.Enabled = not Scene.occupe() and Kit.basConsigne(gui) == nil and not Kit.conseilDeplie()
			local t = math.floor(os.clock() - depuis)
			local occupe = AreneFx.profil and AreneFx.profil.occupe
			b.ecrire(
				if player:GetAttribute("Monture") ~= nil
					then "Arène : descends de ton dragon"
					elseif player:GetAttribute("CarryingEgg") == true then "Arène : rapporte d'abord ton œuf"
					elseif occupe then `Colisée occupé : tu es dans la file ({t} s)`
					else `Recherche d'un adversaire… {t} s`
			)
			task.wait(0.2)
		end
	end)
end

local function surEvenement(nom: string, data: { [string]: any })
	if nom == "fx" then
		surFx(data)
		return
	end
	if nom == "debut" then
		majRecherche(false)
		fermerCombat()
		local ok, Hud = pcall(require, (script.Parent.Parent :: any).UI.Hud)
		if ok then
			pcall((Hud :: any).fermer)
		end
		combat = construireCombat(data)
		majMarques()
		actions(combat :: Combat, false)
		lier()
		if data.centre then
			cameraCombat(data.centre, data.toi)
		end
		local c = combat :: Combat
		c.vues.moi.nom.Text = player.DisplayName
		c.vues.lui.nom.Text = data.adversaire.nom
		c.annonce.Text = if data.mode == "classe" then "Duel classé" else "Entraînement"
		-- audit F118 : une éclosion, une fusion ou une Renaissance en cours rend la caméra et l'interface en se fermant :
		-- le reste du duel se jouait sans la vue de combat, menus par-dessus
		task.spawn(function()
			while combat == c do
				task.wait(0.25)
				if combat == c and data.centre and Workspace.CurrentCamera.CameraType ~= Enum.CameraType.Scriptable then
					masquerHud()
					cameraCombat(data.centre, data.toi)
				end
			end
		end)
		return
	end
	local c = combat
	if not c then
		return
	end
	if nom == "choix" then
		c.annonce.Text = ""
		c.chrono.Text = `Manche {data.manche}`
		montrerChoix(c, data)
	elseif nom == "intro" then
		c.phase = "intro"
		c.choix.Visible = false
		actions(c, true)
		viser(nil)
		c.actif = { A = data.A, B = data.B }
		local mien = if c.toi == "A" then data.A else data.B
		local sien = if c.toi == "A" then data.B else data.A
		c.vues.moi.sous.Text = `{mien.nom} · {Donnees.nom(mien.famille)} · {nomElement(mien.element)}`
		c.vues.lui.sous.Text = `{sien.nom} · {Donnees.nom(sien.famille)} · {nomElement(sien.element)}`
		for _, x in { { c.vues.moi, mien }, { c.vues.lui, sien } } :: { { any } } do
			remplir(x[1].pv, 1)
			local pv = math.floor(x[2].pv or 0)
			x[1].pvT.Text = `{pv} / {pv}` -- audit F40 : la jauge pleine gardait le « 0 » de la manche précédente
		end
		remplir(c.vues.moi.jauge, 0)
		remplir(c.vues.lui.jauge, 0)
		majAffinite(c, data.A, data.B)
		c.annonce.Text = `Manche {data.manche}`
		task.delay(math.max(0, (data.duree or 3) - 1), function()
			if combat == c and c.phase == "intro" then
				c.annonce.Text = "Combattez !"
			end
		end)
	elseif nom == "combat" then
		c.phase = "combat"
		task.delay(0.8, function()
			if combat == c and c.annonce.Text == "Combattez !" then
				c.annonce.Text = ""
			end
		end)
	elseif nom == "finManche" then
		c.phase = "pause"
		c.annonce.Text = if data.score == 1
			then "Manche gagnée !"
			elseif data.score == 0 then "Manche perdue"
			else "Manche nulle"
		local v = data.victoires
		c.score.Text = if c.toi == "A" then `{v.A} - {v.B}` else `{v.B} - {v.A}`
	elseif nom == "resultat" then
		montrerResultat(c, data)
	elseif nom == "fin" and c.phase ~= "fin" then
		-- match annulé par le serveur (aucune conséquence) : on rend la main
		task.delay(1, function()
			if combat == c then
				fermerCombat()
			end
		end)
	end
end

function AreneFx.start()
	Net.event("ArenaProfile").OnClientEvent:Connect(function(p)
		AreneFx.profil = p
		AreneFx.version += 1
		majRecherche(p.enFile == true and p.enDuel ~= true)
		local f = AreneFx.surProfil
		if f then
			task.spawn(f)
		end
	end)
	Net.event("ArenaEvent").OnClientEvent:Connect(function(nom, data)
		local ok, err = pcall(surEvenement :: any, nom, data)
		if not ok then
			warn("[AreneFx] " .. tostring(err))
		end
	end)
	Net.event("ArenaState").OnClientEvent:Connect(surEtat)
	local H = require((script.Parent.Parent :: any).UI.Hud) :: any
	H.Change.Event:Connect(function() -- HUD reconstruit à une autre taille : le bandeau de recherche suit
		local g = recherche
		if g then
			majRecherche(false)
			majRecherche(true, g:GetAttribute("Depuis") :: number)
		end
	end)
	-- pupitre du parvis : ouvre le menu Arène (aucun bâtiment n'est obligatoire : le HUD y mène aussi)
	ProximityPromptService.PromptTriggered:Connect(function(prompt)
		if prompt.Name == "InviteArene" then
			local ok, Hud = pcall(require, (script.Parent.Parent :: any).UI.Hud)
			if ok then
				(Hud :: any).open("Arene")
			end
		end
	end)
	task.spawn(function()
		local monde = Workspace:WaitForChild("Monde", 60)
		local col = monde and monde:WaitForChild("ColiseeDesBlasons", 60)
		if col then
			local function traiter(m: Instance)
				task.wait(0.2)
				local fin = os.clock() + 10
				while m:IsA("Model") and m.Parent and not m:FindFirstChildWhichIsA("BasePart") and os.clock() < fin do
					task.wait(0.2) -- ses pièces arrivent après lui
				end
				pcall(animer, m)
				pcall(marquerIA, m)
			end
			col.ChildAdded:Connect(traiter)
			for _, m in col:GetChildren() do
				task.spawn(traiter, m) -- audit F133 : duel déjà commencé à mon arrivée
			end
		end
	end)
end

return AreneFx
