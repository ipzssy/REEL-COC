--!strict
-- Station d'entraînement de VITESSE (village), côté client. 2026-12-18 (corrections du propriétaire) : AUTOMATIQUE,
-- gratuit et sans limite de durée. Le serveur (TrainingService) compte le temps passé dans le cercle et publie
-- « Entrainement » (« zone ») et « EntrainementProgres ». Ici : la course sur place du joueur local (animation de course
-- officielle du script Animate), le vent qui tourbillonne autour de chaque joueur qui s'entraîne, et le panneau de
-- progression (palier, gain, temps restant). Plus de dragon à chevaucher ni de bouton.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Layout = require(Shared.Config.Layout)
local SpeedBonus = require(Shared.Logic.SpeedBonus)
local GraphicsProfile = require(script.Parent.GraphicsProfile)
local State = require(script.Parent.State)
local SensationsFx = require(script.Parent.SensationsFx)
local Sensations = require(Shared.Logic.Sensations)
local SensationsJeu = require(Shared.Config.SensationsJeu)

local TrainingFx = {}
local lp = Players.LocalPlayer
local cfg = GameConfig.Training :: any
local STATION = Layout.TrainingStation
local BLUE = Color3.fromRGB(110, 210, 255)

-- course sur place du joueur local (pistes officielles du script Animate du personnage)
local runTrack: AnimationTrack? = nil
local function courir(on: boolean)
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not on or not char or not hum or hum.MoveDirection.Magnitude > 0.1 then
		if runTrack then
			runTrack:Stop(0.2)
			runTrack = nil
		end
		return
	end
	if runTrack and runTrack.IsPlaying then
		return
	end
	local animate = char:FindFirstChild("Animate")
	local dossier = animate and animate:FindFirstChild("run")
	local anim = dossier and dossier:FindFirstChildWhichIsA("Animation")
	local animator = hum:FindFirstChildOfClass("Animator")
	if anim and animator then
		local t = animator:LoadAnimation(anim)
		t.Priority = Enum.AnimationPriority.Action
		t.Looped = true
		t:Play(0.2, 1, 1.4)
		runTrack = t
	end
end

-- vent autour de chaque joueur qui s'entraîne (vu par tous les clients)
local vents: { [Player]: ParticleEmitter } = {}
local function vent(p: Player, on: boolean, prog: number)
	local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local e = vents[p]
	if not on or not root then
		if e then
			e:Destroy()
			vents[p] = nil
		end
		return
	end
	if not e or e.Parent ~= root then
		if e then
			e:Destroy()
		end
		local n = Instance.new("ParticleEmitter")
		n.Name = "VentEntrainement"
		n.Color = ColorSequence.new(Color3.new(1, 1, 1), BLUE)
		n.LightEmission = 0.6
		n.Transparency = NumberSequence.new(0.3, 1)
		n.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 0.5) })
		n.Lifetime = NumberRange.new(0.4, 0.7)
		n.Shape = Enum.ParticleEmitterShape.Cylinder
		n.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
		n.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
		n.Speed = NumberRange.new(2, 4)
		n.RotSpeed = NumberRange.new(-200, 200)
		n.SpreadAngle = Vector2.new(10, 10)
		n.Parent = root
		vents[p] = n
		e = n
	end
	local em = e :: ParticleEmitter
	em.Rate = (14 + 40 * prog) * GraphicsProfile.get().particles
	em.Speed = NumberRange.new(2 + 4 * prog, 4 + 8 * prog)
end

-- ===== panneau =====
type Panel = {
	gui: ScreenGui,
	title: TextLabel,
	info: TextLabel,
	bar: Frame,
	fill: Frame,
}
local panel: Panel? = nil

local function corner(o: Instance, r: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
end

local function label(parent: Instance, size: UDim2, pos: UDim2, font: Enum.Font, color: Color3): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size, t.Position = size, pos
	t.Font = font
	t.TextScaled = true
	t.TextColor3 = color
	t.Parent = parent
	return t
end

local function buildPanel(): Panel
	local gui = Instance.new("ScreenGui")
	gui.Name = "Entrainement"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 4
	gui.Enabled = false
	gui.Parent = lp:WaitForChild("PlayerGui")
	local f = Instance.new("Frame")
	f.Name = "Panneau"
	-- à droite, sous les boutons Monture / Réglages : ne recouvre ni le sac à dos ni la barre du bas
	f.AnchorPoint = Vector2.new(1, 0.5)
	f.Position = UDim2.new(1, -140, 0.6, 0)
	f.Size = UDim2.new(0.3, 0, 0, 90)
	f.BackgroundColor3 = Color3.fromRGB(28, 40, 66)
	f.BackgroundTransparency = 0.12
	f.Parent = gui
	corner(f, 16)
	local stroke = Instance.new("UIStroke")
	stroke.Color = BLUE
	stroke.Thickness = 2
	stroke.Parent = f
	local lim = Instance.new("UISizeConstraint")
	lim.MinSize = Vector2.new(300, 0)
	lim.MaxSize = Vector2.new(520, 200)
	lim.Parent = f
	local title =
		label(f, UDim2.new(1, -24, 0, 26), UDim2.fromOffset(12, 8), Enum.Font.FredokaOne, Color3.fromRGB(255, 236, 190))
	title.Text = "Entraînement de vitesse · automatique"
	local info =
		label(f, UDim2.new(1, -24, 0, 20), UDim2.fromOffset(12, 38), Enum.Font.GothamMedium, Color3.new(1, 1, 1))
	local bar = Instance.new("Frame")
	bar.Name = "Barre"
	bar.Position = UDim2.fromOffset(12, 64)
	bar.Size = UDim2.new(1, -24, 0, 14)
	bar.BackgroundColor3 = Color3.fromRGB(14, 20, 34)
	bar.Parent = f
	corner(bar, 7)
	local fill = Instance.new("Frame")
	fill.Name = "Remplissage"
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = BLUE
	fill.Parent = bar
	corner(fill, 7)
	return { gui = gui, title = title, info = info, bar = bar, fill = fill }
end

local function virgule(x: number, d: number): string
	return (string.gsub(string.format("%." .. d .. "f", x), "%.", ","))
end

local shownProgress = 0
local lastAttr = -1
local attrAt = 0

-- ===== V253 « game feel » : progression VISIBLE de l'entraînement =====
-- Chaque quart de séance : « +25 % » qui s'envole au-dessus du dragon, petit éclat et pulsation de la jauge.
-- Chaque palier gagné : jauge qui flamboie, panneau qui pulse, « Palier N ! +0,25 stud/s » (bandeau et chiffres 3D),
-- étincelles autour du dragon de la station, son de palier.
local SE = SensationsJeu.Entrainement
local dernierPalier: number? = nil
local dernierJalon = 0

local function auDessusDuDragon(): Vector3 -- (nom conservé) au-dessus du joueur local
	local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		return root.Position + Vector3.new(0, 4.5, 0)
	end
	return STATION.Position + Vector3.new(0, 6, 0)
end

local function quartAtteint(p: Panel, jalon: number)
	SensationsFx.pulser(p.bar, 1.06)
	SensationsFx.son("Quart", 0.7)
	SensationsFx.texte3D(
		auDessusDuDragon(),
		string.format("+%d %%", math.floor(100 / SE.Quarts + 0.5)),
		BLUE,
		4,
		SE.DureeChiffre
	)
	if jalon >= SE.Quarts then
		SensationsFx.eclat(auDessusDuDragon(), 20, BLUE, 12)
	end
end

local function palierGagne(p: Panel, lvl: number)
	local blanc = Color3.new(1, 1, 1)
	p.fill.Size = UDim2.fromScale(1, 1)
	p.fill.BackgroundColor3 = blanc
	game:GetService("TweenService"):Create(p.fill, TweenInfo.new(0.8), { BackgroundColor3 = BLUE }):Play()
	local cadre = p.gui:FindFirstChild("Panneau")
	if cadre and cadre:IsA("GuiObject") then
		SensationsFx.pulser(cadre, SE.PulsationPalier)
	end
	local gain = "+" .. virgule(cfg.PerLevel, 2) .. " stud/s"
	SensationsFx.bandeau(`Palier {lvl} !`, Color3.fromRGB(150, 225, 255), "Vitesse " .. gain .. " pour toujours", 1.8)
	SensationsFx.texte3D(auDessusDuDragon(), gain, Color3.fromRGB(255, 236, 150), 6, SE.DureeChiffre * 1.3)
	SensationsFx.eclat(auDessusDuDragon(), SE.EclatPalier, BLUE, 20)
	SensationsFx.son("Palier", 0.8)
end

local function updatePanel(near: boolean)
	local s = State.Current
	local mine = lp:GetAttribute("Entrainement") ~= nil
	if not panel then
		if not near and not mine then
			return
		end
		panel = buildPanel()
	end
	local p = panel :: Panel
	p.gui.Enabled = (near or mine) and s ~= nil
	if not p.gui.Enabled or not s then
		return
	end
	local t = s.training or { level = 0, progress = 0, unlocked = 0 }
	local lvl = t.level or 0
	if Sensations.paliersFranchis(dernierPalier, lvl) > 0 then
		palierGagne(p, lvl)
		dernierJalon = SE.Quarts -- la jauge redescend sans refêter les quarts
	end
	dernierPalier = lvl
	local gain = SpeedBonus.trainingFlat(lvl, cfg)
	local besoin = SpeedBonus.trainingAutoSeconds(lvl, cfg)
	local attr = (lp:GetAttribute("EntrainementProgres") :: number?)
		or (if besoin then (t.progress or 0) / besoin else 1)
	if attr ~= lastAttr then
		lastAttr, attrAt = attr, os.clock()
	end
	local target = attr
	if mine and besoin then
		target = math.min(1, attr + (os.clock() - attrAt) / besoin)
	end
	shownProgress += (target - shownProgress) * 0.25
	p.fill.Size = UDim2.fromScale(math.clamp(shownProgress, 0, 1), 1)
	local jalon = Sensations.jalon(shownProgress, SE.Quarts)
	if mine and jalon > dernierJalon then
		quartAtteint(p, jalon)
	end
	dernierJalon = if mine then jalon else Sensations.jalon(attr, SE.Quarts)
	local head = string.format("Palier %d / %d · vitesse +%s stud/s", lvl, cfg.MaxLevel, virgule(gain, 2))
	if not besoin then
		p.info.Text = head .. " · maximum atteint"
	elseif mine then
		local reste = math.max(0, math.ceil((1 - shownProgress) * besoin))
		p.info.Text = string.format("%s · encore %d s → +%s", head, reste, virgule(cfg.PerLevel, 2))
	else
		p.info.Text = head .. " · entre dans le cercle (gratuit)"
	end
end

local function update()
	local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local near = root ~= nil and (root.Position - STATION.Position).Magnitude < cfg.Reach + 14
	updatePanel(near)
	courir(lp:GetAttribute("Entrainement") ~= nil)
	for _, p in Players:GetPlayers() do
		local on = p:GetAttribute("Entrainement") ~= nil
		vent(p, on, (p:GetAttribute("EntrainementProgres") :: number?) or 0)
	end
end

function TrainingFx.start()
	RunService.Heartbeat:Connect(update)
	Players.PlayerRemoving:Connect(function(p)
		vent(p, false, 0)
	end)
end

return TrainingFx
