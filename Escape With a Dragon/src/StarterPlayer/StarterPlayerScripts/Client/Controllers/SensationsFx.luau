--!strict
-- V253 « game feel » : outils d'effets PARTAGÉS par RisqueOeuf (prise d'œuf), GuardianFx (poursuite), HatchReveal
-- (éclosion), TrainingFx et ForceFx (entraînement). Purement local et visuel : aucune remote, aucune règle.
-- Ce module n'a pas de start() : il est créé à la demande par les contrôleurs qui le requièrent.
--   * sons : id ORIGINAL de Config/SensationsJeu s'il est renseigné, sinon un son DÉJÀ importé (repli), sinon muet ;
--   * vignette rouge de poursuite (4 bords en dégradé, sans image), pouls, indicateur de distance sans chiffre ;
--   * arrêt sur image très court (caméra figée), voile coloré, bandeau central, texte flottant 3D ;
--   * « réduire » : Réglages > Réduire les animations, Secousses désactivées ou effets allégés -> pas d'arrêt sur
--     image ni de pulsations d'échelle.
-- Écrit, NON TESTÉ EN JEU.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local SensationsJeu = require(game.ReplicatedStorage.Shared.Config.SensationsJeu)
local GraphicsProfile = require(script.Parent.GraphicsProfile)
local Kit = require(script.Parent.Parent.UI.Kit)

local SensationsFx = {}
local lp = Players.LocalPlayer

-- Sons déjà importés dans le jeu (ids existants : HatchReveal, GuardianFx, EntrainementForce, Kit), utilisés
-- tant que les sons originaux de tools/synth_sensations_sounds.py ne sont pas téléversés.
local REPLIS: { [string]: { id: string, hauteur: number, volume: number }? } = {
	PriseOeuf = { id = "rbxassetid://97446277468249", hauteur = 1.35, volume = 0.35 }, -- éclat (éclosion)
	PriseOeufRare = { id = "rbxassetid://124694982710558", hauteur = 1.15, volume = 0.5 }, -- révélation
	Coeur = { id = "rbxassetid://111758387104647", hauteur = 0.55, volume = 0.3 }, -- pas lourd du gardien
	Echappe = { id = "rbxassetid://124694982710558", hauteur = 1.25, volume = 0.5 }, -- révélation
	MonteeEclosion = { id = "rbxassetid://123037261274957", hauteur = 0.8, volume = 0.45 }, -- charge
	Palier = { id = "rbxassetid://121247814490694", hauteur = 1.1, volume = 0.6 }, -- niveau de Force
	Quart = { id = "rbxassetid://121743458310810", hauteur = 1.2, volume = 0.3 }, -- « équipé » (interface)
	-- Tension (boucle) et Impact : aucun repli (la capture a déjà son claquement spatialisé dans GuardianFx)
}

-- Joue un son 2D. cle : entrée de SensationsJeu.Sons. Renvoie le Sound (ou nil si muet).
function SensationsFx.son(cle: string, volume: number?, hauteur: number?): Sound?
	local id = (SensationsJeu.Sons :: any)[cle] :: string?
	local h, v = hauteur or 1, volume
	if not id or id == "" then
		local r = REPLIS[cle]
		if not r then
			return nil
		end
		id = r.id
		h *= r.hauteur
		v = (v or 1) * r.volume
	end
	local s = Instance.new("Sound")
	s.SoundId = id :: string
	s.Volume = v or 0.5
	s.PlaybackSpeed = h * (0.97 + math.random() * 0.06)
	s.SoundGroup = SoundService:FindFirstChild("Effets") :: SoundGroup?
	s.Parent = SoundService
	s.Ended:Once(function()
		s:Destroy()
	end)
	s:Play()
	task.delay(8, function()
		if s.Parent then
			s:Destroy()
		end
	end)
	return s
end

-- Réduction des mouvements (réglages du joueur)
function SensationsFx.reduit(): boolean
	return Kit.reduit or not GraphicsProfile.secousses or GraphicsProfile.reducedEffects
end

-- ===== écran =====
local gui: ScreenGui? = nil -- bandeaux et indicateur, par-dessus l'interface
local bords: { Frame } = {}
local voile: Frame? = nil
local indic: Frame? = nil
local indicTexte: TextLabel? = nil
local indicTrait: UIStroke? = nil
local indicBarre: Frame? = nil

local function ecran(): ScreenGui
	if gui and gui.Parent then
		return gui
	end
	local function calque(nom: string, ordre: number): ScreenGui
		local x = Instance.new("ScreenGui")
		x.Name = nom
		x.ResetOnSpawn = false
		-- tout l'écran, encoche comprise : le voile rouge laissait deux bandes nues sur les côtés d'un téléphone (F164)
		x.ScreenInsets = Enum.ScreenInsets.None
		x.DisplayOrder = ordre
		x.Parent = lp:WaitForChild("PlayerGui")
		return x
	end
	local g = calque("Sensations", 12)
	-- audit F311 : la vignette et les éclairs teintaient les boutons, la bourse et les textes : ils passent dessous
	local dessous = calque("SensationsFond", -1)
	-- vignette : 4 bords en dégradé (aucune image à importer)
	bords = {}
	local defs: { { pos: UDim2, taille: UDim2, rot: number } } = {
		{ pos = UDim2.fromScale(0, 0), taille = UDim2.fromScale(0.22, 1), rot = 0 }, -- gauche
		{ pos = UDim2.fromScale(0.78, 0), taille = UDim2.fromScale(0.22, 1), rot = 180 }, -- droite
		{ pos = UDim2.fromScale(0, 0), taille = UDim2.fromScale(1, 0.24), rot = 90 }, -- haut
		{ pos = UDim2.fromScale(0, 0.76), taille = UDim2.fromScale(1, 0.24), rot = 270 }, -- bas
	}
	for _, d in defs do
		local f = Instance.new("Frame")
		f.Name = "Vignette"
		f.Position, f.Size = d.pos, d.taille
		f.BorderSizePixel = 0
		f.BackgroundColor3 = Color3.fromRGB(150, 10, 20)
		f.BackgroundTransparency = 1
		f.Active = false
		local gr = Instance.new("UIGradient")
		gr.Rotation = d.rot
		gr.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.55, 0.75),
			NumberSequenceKeypoint.new(1, 1),
		})
		gr.Parent = f
		f.Parent = dessous
		table.insert(bords, f)
	end
	local v = Instance.new("Frame")
	v.Name = "Voile"
	v.Size = UDim2.fromScale(1, 1)
	v.BorderSizePixel = 0
	v.BackgroundTransparency = 1
	v.Parent = dessous
	voile = v
	gui = g
	return g
end

-- Vignette : opacité visée (0 = invisible). Ne crée une interpolation que si la valeur change nettement.
local vignetteVisee = 0
function SensationsFx.vignette(opacite: number, couleur: Color3?)
	if math.abs(opacite - vignetteVisee) < 0.04 and not couleur then
		return
	end
	vignetteVisee = opacite
	ecran()
	for _, f in bords do
		if couleur then
			f.BackgroundColor3 = couleur
		end
		TweenService:Create(f, TweenInfo.new(0.35, Enum.EasingStyle.Sine), { BackgroundTransparency = 1 - opacite })
			:Play()
	end
end

-- Pouls : la vignette se gonfle brièvement (battement de cœur visible)
function SensationsFx.pouls(force: number)
	ecran()
	local base = vignetteVisee
	for _, f in bords do
		f.BackgroundTransparency = 1 - math.min(0.85, base + 0.18 * force)
		TweenService:Create(f, TweenInfo.new(0.28, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 - base }):Play()
	end
end

-- Voile coloré plein écran qui s'efface (transparence de départ < 1)
function SensationsFx.flash(couleur: Color3, transparence: number, duree: number)
	ecran()
	local v = voile :: Frame
	v.BackgroundColor3 = couleur
	v.BackgroundTransparency = math.clamp(transparence, 0, 1)
	TweenService:Create(v, TweenInfo.new(duree, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 }):Play()
end

-- Arrêt sur image : la caméra reste figée quelques centièmes de seconde (le monde continue : jeu à plusieurs).
local figeeJusqua = 0
local figeeCF: CFrame? = nil
function SensationsFx.arretImage(duree: number)
	if SensationsFx.reduit() or duree <= 0 then
		return
	end
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	local deja = figeeCF ~= nil
	figeeCF = cam.CFrame
	figeeJusqua = os.clock() + duree
	if deja then
		return
	end
	RunService:BindToRenderStep("SensationsArret", Enum.RenderPriority.Camera.Value + 2, function()
		local c = Workspace.CurrentCamera
		if os.clock() >= figeeJusqua or not figeeCF or not c then
			figeeCF = nil
			RunService:UnbindFromRenderStep("SensationsArret")
			return
		end
		c.CFrame = figeeCF :: CFrame
	end)
end

-- Bandeau central (titre + sous-titre), apparition avec rebond
-- Place de l'indicateur, en pixels, donnée par le HUD : sous Accueil / Sauvage, là où se tient la carte de l'œuf
-- (retirée pendant une poursuite). Audit F4 : à 64 px fixes, il recouvrait la barre du haut et la carte.
local place = { y = 88, l = 270, h = 44 }
function SensationsFx.placerIndicateur(y: number, l: number, h: number)
	place.y, place.l, place.h = y, l, h
end

-- Lot 23 : un titre seul (« Œuf Rare ! ») se range juste sous la jauge du gardien, à sa mesure. À 30 % de l'écran, il
-- s'écrivait sur l'œuf qui arrive au-dessus de la tête. Audit F169 : pendant l'introduction, sous la consigne aussi.
local function placeTitre(calque: Instance?): (number, number)
	local bas = Kit.basBandeau(calque)
	local y = math.max(place.y + place.h + 8, if bas then bas + place.h + 16 else 0)
	return y, 1.5 * place.h
end
-- bas de ce titre : au téléphone, les notifications d'un transport passent dessous (Notifs)
function SensationsFx.basTitre(calque: Instance?): number
	local y, h = placeTitre(calque)
	return y + h
end

function SensationsFx.bandeau(titre: string, couleur: Color3, sousTitre: string?, duree: number?)
	local g = ecran()
	local milieu, haut = 0.3 * g.AbsoluteSize.Y, 96
	local y, h = placeTitre(g)
	-- sans deuxième ligne quand la place manque : au téléphone, « Échappé ! Le gardien abandonne » couvrait la carte
	-- « Transport » et la notification ; pendant l'introduction, la consigne le dit déjà
	if Kit.tel() or milieu - haut / 2 < y then
		sousTitre = nil
	end
	if not sousTitre then
		milieu, haut = y + h / 2, h
	end
	local f = Instance.new("Frame")
	f.Name = "Bandeau"
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Position = UDim2.new(0.5, 0, 0, milieu)
	f.Size = UDim2.new(0.5, 0, 0, haut)
	f.BackgroundTransparency = 1
	f.Parent = g
	local lim = Instance.new("UISizeConstraint")
	lim.MaxSize = Vector2.new(620, haut)
	lim.Parent = f
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, if sousTitre then 0.62 else 1)
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.Text = titre
	t.TextColor3 = couleur
	t.Parent = f
	local st = Instance.new("UIStroke")
	st.Thickness = 3
	st.Color = Kit.NOIR
	st.Parent = t
	local s: TextLabel? = nil
	if sousTitre then
		local ns = Instance.new("TextLabel")
		ns.BackgroundTransparency = 1
		ns.Position = UDim2.fromScale(0, 0.62)
		ns.Size = UDim2.fromScale(1, 0.34)
		ns.Font = Enum.Font.BuilderSansExtraBold
		ns.TextScaled = true
		ns.Text = sousTitre
		ns.TextColor3 = Color3.new(1, 1, 1)
		ns.TextStrokeTransparency = 0.35
		ns.Parent = f
		s = ns
	end
	local sc = Instance.new("UIScale")
	sc.Scale = if SensationsFx.reduit() then 1 else 0.4
	sc.Parent = f
	TweenService:Create(sc, TweenInfo.new(0.32, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	local d = duree or 1.6
	task.delay(d, function()
		local info = TweenInfo.new(0.35)
		TweenService:Create(t, info, { TextTransparency = 1 }):Play()
		TweenService:Create(st, info, { Transparency = 1 }):Play()
		if s then
			TweenService:Create(s, info, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		end
		task.wait(0.4)
		f:Destroy()
	end)
end

-- pendant l'introduction, la consigne occupe déjà cette place : l'indicateur passe dessous
local function hautIndicateur(): number
	local bas = Kit.basBandeau(gui)
	return if bas then math.max(place.y, bas + 8) else place.y
end

-- Indicateur de poursuite (haut de l'écran) : mot + jauge de proximité, aucun chiffre. nil = caché.
function SensationsFx.indicateur(texte: string?, tension: number)
	if not texte then
		if indic then
			(indic :: Frame).Visible = false
		end
		return
	end
	if not indic then
		local g = ecran()
		local f = Instance.new("Frame")
		f.Name = "Poursuite"
		f.AnchorPoint = Vector2.new(0.5, 0)
		f.BackgroundColor3 = Kit.NOIR
		f.BackgroundTransparency = 0.2 -- Lot 23 : comme la consigne, se lit sur n'importe quel décor (0,35 avant)
		f.Parent = g
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0.2, 0)
		c.Parent = f
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Position = UDim2.new(0, 10, 0.07, 0) -- en proportion : sur un petit téléphone la jauge barrait le mot (F173)
		t.Size = UDim2.new(1, -20, 0.55, 0)
		t.Font = Enum.Font.FredokaOne
		t.TextScaled = true
		t.TextColor3 = Color3.new(1, 1, 1)
		t.Parent = f
		-- Lot 23 : sans contour, « Tu le distances » se noyait dans les feuillages
		local trait = Instance.new("UIStroke")
		trait.Color = Kit.NOIR
		trait.Parent = t
		local fond = Instance.new("Frame")
		fond.Position = UDim2.new(0, 12, 0.68, 0)
		fond.Size = UDim2.new(1, -24, 0.18, 0)
		fond.BackgroundColor3 = Kit.PUITS
		fond.BorderSizePixel = 0
		fond.Parent = f
		local cf = Instance.new("UICorner")
		cf.CornerRadius = UDim.new(0.5, 0)
		cf.Parent = fond
		local b = Instance.new("Frame")
		b.Size = UDim2.fromScale(0, 1)
		b.BorderSizePixel = 0
		b.Parent = fond
		local cb = Instance.new("UICorner")
		cb.CornerRadius = UDim.new(0.5, 0)
		cb.Parent = b
		indic, indicTexte, indicTrait, indicBarre = f, t, trait, b
	end
	local f, contour = indic :: Frame, indicTrait :: UIStroke
	if not f.Visible or f.Size.X.Offset ~= place.l then
		f.Size = UDim2.fromOffset(place.l, place.h)
		contour.Thickness = math.max(1, 0.045 * place.h) -- 2 pixels sur ordinateur, 1 au téléphone
	end
	f.Position = UDim2.new(0.5, 0, 0, hautIndicateur())
	f.Visible = true
	local t = indicTexte :: TextLabel
	if t.Text ~= texte then
		t.Text = texte
	end
	local col = Color3.fromRGB(150, 240, 150):Lerp(Color3.fromRGB(255, 60, 60), tension)
	t.TextColor3 = col
	local b = indicBarre :: Frame
	b.BackgroundColor3 = col
	b.Size = UDim2.fromScale(math.clamp(tension, 0.04, 1), 1)
end

-- Boucle sonore de tension (volume suivi sans saut). Muette tant que l'id original n'est pas téléversé.
local boucle: Sound? = nil
function SensationsFx.tension(volume: number)
	local id = SensationsJeu.Sons.Tension
	if id == "" then
		return
	end
	if not boucle then
		if volume <= 0.01 then
			return
		end
		local s = Instance.new("Sound")
		s.Name = "TensionPoursuite"
		s.SoundId = id
		s.Looped = true
		s.Volume = 0
		s.SoundGroup = SoundService:FindFirstChild("Effets") :: SoundGroup?
		s.Parent = SoundService
		s:Play()
		boucle = s
	end
	local s = boucle :: Sound
	if math.abs(s.Volume - volume) > 0.02 then
		TweenService:Create(s, TweenInfo.new(0.4), { Volume = volume }):Play()
	end
	if volume <= 0.01 then
		local fin = s
		boucle = nil
		task.delay(0.45, function()
			fin:Destroy()
		end)
	end
end

-- Pulsation d'échelle d'un élément d'interface (compteur, jauge, panneau)
function SensationsFx.pulser(o: GuiObject, echelle: number)
	if SensationsFx.reduit() then
		return
	end
	local sc = o:FindFirstChild("SensationsEchelle") :: UIScale?
	if not sc then
		local n = Instance.new("UIScale")
		n.Name = "SensationsEchelle"
		n.Parent = o
		sc = n
	end
	local u = sc :: UIScale
	u.Scale = echelle
	TweenService:Create(u, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = 1 }):Play()
end

-- Texte 3D qui s'envole (chiffres de progression)
function SensationsFx.texte3D(pos: Vector3, txt: string, couleur: Color3, taille: number, duree: number)
	local a = Instance.new("Part")
	a.Name = "TexteSensation"
	a.Anchored, a.CanCollide, a.CanQuery, a.CanTouch = true, false, false, false
	a.Transparency = 1
	a.Size = Vector3.new(0.2, 0.2, 0.2)
	a.CFrame = CFrame.new(pos)
	a.Parent = Workspace:FindFirstChild("VisuelsLocaux") or Workspace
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
	TweenService:Create(a, TweenInfo.new(duree, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		CFrame = CFrame.new(pos + Vector3.new(0, 4, 0)),
	}):Play()
	TweenService:Create(
		t,
		TweenInfo.new(duree * 0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.In, 0, false, duree * 0.5),
		{ TextTransparency = 1, TextStrokeTransparency = 1 }
	):Play()
	task.delay(duree + 0.05, a.Destroy, a)
end

-- Éclat de particules ponctuel à une position (nettoyé tout seul)
function SensationsFx.eclat(pos: Vector3, n: number, couleur: Color3, vitesse: number)
	if GraphicsProfile.sansEffets then
		return
	end
	local a = Instance.new("Part")
	a.Name = "EclatSensation"
	a.Anchored, a.CanCollide, a.CanQuery, a.CanTouch = true, false, false, false
	a.Transparency = 1
	a.Size = Vector3.new(0.2, 0.2, 0.2)
	a.CFrame = CFrame.new(pos)
	a.Parent = Workspace:FindFirstChild("VisuelsLocaux") or Workspace
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(Color3.new(1, 1, 1), couleur)
	e.LightEmission = 1
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
	e.Lifetime = NumberRange.new(0.35, 0.8)
	e.Speed = NumberRange.new(vitesse * 0.5, vitesse)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Drag = 3
	e.Acceleration = Vector3.new(0, -12, 0)
	e.Rate = 0
	e.Parent = a
	e:Emit(math.floor(n * GraphicsProfile.get().particles + 0.5))
	task.delay(1.2, a.Destroy, a)
end

-- Signal pour l'interface (le HUD peut faire pulser le compteur d'œufs) : (rareté: string)
SensationsFx.PriseOeuf = Instance.new("BindableEvent")

return SensationsFx
