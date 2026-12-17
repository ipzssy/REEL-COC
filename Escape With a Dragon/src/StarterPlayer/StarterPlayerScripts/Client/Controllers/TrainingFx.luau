--!strict
-- Phase 9 (CQ V4) : station d'entraînement de vol, visuel local et panneau. Le serveur (TrainingService) ancre le
-- cavalier, compte la séance et publie les attributs « Entrainement », « EntrainementDescente », « EntrainementProgres ».
-- Ici : le dragon de la station (posé, décollage, vol sur place avec battements d'ailes, descente, atterrissage), le vent
-- qui forcit avec la séance, les anneaux d'air, la pose assise du cavalier local et le panneau de progression.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Layout = require(Shared.Config.Layout)
local Catalog = require(Shared.Catalog)
local Assises = require(Shared.Config.Assises)
local Net = require(Shared.Net)
local SpeedBonus = require(Shared.Logic.SpeedBonus)
local ModelFactory = require(Shared.Util.ModelFactory)
local CreatureAnim = require(script.Parent.CreatureAnim)
local GraphicsProfile = require(script.Parent.GraphicsProfile)
local State = require(script.Parent.State)
local SensationsFx = require(script.Parent.SensationsFx)
local Sensations = require(Shared.Logic.Sensations)
local SensationsJeu = require(Shared.Config.SensationsJeu)

local TrainingFx = {}
local lp = Players.LocalPlayer
local cfg = GameConfig.Training :: any
local STATION = Layout.TrainingStation
local PLATFORM_TOP = 1.6
local REST_SEAT = 7.0 -- hauteur d'assise, dragon posé (le serveur pose le cavalier à 8,6 = assise + 1,6)
local ROOT_TO_SEAT = 1.6
local FAR = 320
local BLUE = Color3.fromRGB(110, 210, 255)

type Dragon = {
	model: Model,
	at: Vector3, -- point d'assise dans le repère du pivot (modèle agrandi)
	seatY: number,
	stage: string,
	rings: { CylinderHandleAdornment },
	anchor: BasePart,
	wind: ParticleEmitter,
	sparks: ParticleEmitter,
	gust: Attachment,
}
local dragon: Dragon? = nil
local sitTrack: AnimationTrack? = nil

local function folder(): Folder
	local f = Workspace:FindFirstChild("VisuelsLocaux") :: Folder?
	if not f then
		local nf = Instance.new("Folder")
		nf.Name = "VisuelsLocaux"
		nf.Parent = Workspace
		return nf
	end
	return f
end

local function build(): Dragon?
	local sp = Catalog.Dragons[cfg.Species]
	if not sp then
		return nil
	end
	local model = ModelFactory.dragon(sp :: any, nil)
	local body = model:FindFirstChild("Corps") :: BasePart?
	local size = if body then math.max(body.Size.X, body.Size.Y, body.Size.Z) else 9
	local fit = Assises[sp.id]
	local up = if fit then fit.up * size else 0.75
	local pivot = model:GetPivot()
	local at = Vector3.new(0, 3, 0)
	for _, d in model:GetDescendants() do
		if d:IsA("Bone") and d.Name == "Ventre" then
			at = pivot:PointToObjectSpace(d.WorldPosition) + Vector3.new(0, up, 0)
			break
		end
	end
	local k = (REST_SEAT - PLATFORM_TOP) / math.max(at.Y, 0.5)
	model:ScaleTo(model:GetScale() * k)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
		end
	end
	model.Name = "DragonEntrainement"
	model.Parent = folder()
	-- vent : attaché au sol de la plateforme, souffle vers l'extérieur sous les ailes
	local gust = Instance.new("Attachment")
	gust.Name = "VentEntrainement"
	gust.WorldCFrame = STATION * CFrame.new(0, PLATFORM_TOP + 0.4, 0)
	gust.Parent = Workspace.Terrain
	local wind = Instance.new("ParticleEmitter")
	wind.Texture = "rbxasset://textures/particles/smoke_main.dds"
	wind.Color = ColorSequence.new(Color3.fromRGB(225, 240, 255))
	wind.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.4), NumberSequenceKeypoint.new(1, 4.5) })
	wind.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 1) })
	wind.Lifetime = NumberRange.new(0.6, 1.1)
	wind.Speed = NumberRange.new(10, 18)
	wind.SpreadAngle = Vector2.new(180, 8)
	wind.EmissionDirection = Enum.NormalId.Front
	wind.Rate = 0
	wind.Parent = gust
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(BLUE)
	sparks.LightEmission = 0.8
	sparks.Size = NumberSequence.new(0.35, 0)
	sparks.Lifetime = NumberRange.new(0.8, 1.4)
	sparks.Speed = NumberRange.new(4, 9)
	sparks.SpreadAngle = Vector2.new(25, 25)
	sparks.EmissionDirection = Enum.NormalId.Top
	sparks.Rate = 0
	sparks.Parent = gust
	-- anneaux d'air : montent de la plateforme vers le dragon en s'élargissant
	local anchor = Instance.new("Part")
	anchor.Name = "AncreAnneaux"
	anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch = true, false, false, false
	anchor.Transparency = 1
	anchor.Size = Vector3.one
	anchor.CFrame = STATION
	anchor.Parent = folder()
	local rings = {}
	for i = 1, 2 do
		local r = Instance.new("CylinderHandleAdornment")
		r.Name = "AnneauAir" .. i
		r.Adornee = anchor
		r.Color3 = BLUE
		r.Height = 0.25
		r.Radius = 5
		r.InnerRadius = 4.6
		r.Transparency = 1
		r.ZIndex = 0
		r.AlwaysOnTop = false
		r.Parent = anchor
		table.insert(rings, r)
	end
	return {
		model = model,
		at = at * k,
		seatY = REST_SEAT,
		stage = "",
		rings = rings,
		anchor = anchor :: BasePart,
		wind = wind,
		sparks = sparks,
		gust = gust,
	}
end

local function rider(): Player?
	for _, p in Players:GetPlayers() do
		if p:GetAttribute("Entrainement") then
			return p
		end
	end
	return nil
end

local function setStage(d: Dragon, stage: string, speed: number)
	if d.stage ~= stage then
		if stage == "Vol" and (d.stage == "Repos" or d.stage == "") then
			CreatureAnim.oneShot(d.model, "Decollage")
		elseif stage == "Repos" and d.stage ~= "" then
			CreatureAnim.oneShot(d.model, "Atterrissage")
		end
		d.stage = stage
	end
	CreatureAnim.loop(d.model, stage, speed, 0.35)
end

-- Pose assise officielle (script Animate du personnage) pour le cavalier local
local function sit(on: boolean)
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not on or not char or not hum then
		if sitTrack then
			sitTrack:Stop(0.2)
			sitTrack = nil
		end
		return
	end
	if sitTrack and sitTrack.IsPlaying then
		return
	end
	local animate = char:FindFirstChild("Animate")
	local folderSit = animate and animate:FindFirstChild("sit")
	local anim = folderSit and folderSit:FindFirstChildWhichIsA("Animation")
	local animator = hum:FindFirstChildOfClass("Animator")
	if anim and animator then
		local t = animator:LoadAnimation(anim)
		t.Priority = Enum.AnimationPriority.Action4
		t.Looped = true
		t:Play(0.2)
		sitTrack = t
	end
end

-- ===== panneau =====
type Panel = {
	gui: ScreenGui,
	title: TextLabel,
	info: TextLabel,
	bar: Frame,
	fill: Frame,
	button: TextButton,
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
	f.Size = UDim2.new(0.3, 0, 0, 132)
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
	title.Text = "Entraînement de vol"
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
	local button = Instance.new("TextButton")
	button.Name = "Action"
	button.AnchorPoint = Vector2.new(0.5, 0)
	button.Position = UDim2.new(0.5, 0, 0, 86)
	button.Size = UDim2.new(0.7, 0, 0, 36)
	button.BackgroundColor3 = Color3.fromRGB(76, 190, 92)
	button.Font = Enum.Font.FredokaOne
	button.TextScaled = true
	button.TextColor3 = Color3.new(1, 1, 1)
	button.Parent = f
	corner(button, 12)
	local pad = Instance.new("UIPadding")
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 5), UDim.new(0, 5)
	pad.Parent = button
	button.Activated:Connect(function()
		Net.event("Training"):FireServer(if lp:GetAttribute("Entrainement") then "stop" else "start")
	end)
	return { gui = gui, title = title, info = info, bar = bar, fill = fill, button = button }
end

local function virgule(x: number, d: number): string
	return (string.gsub(string.format("%." .. d .. "f", x), "%.", ","))
end

local shownProgress = 0
local lastAttr = -1
local attrAt = 0

-- ===== V253 « game feel » : progression VISIBLE de l'entraînement de vol =====
-- Chaque quart de séance : « +25 % » qui s'envole au-dessus du dragon, petit éclat et pulsation de la jauge.
-- Chaque palier gagné : jauge qui flamboie, panneau qui pulse, « Palier N ! +0,25 stud/s » (bandeau et chiffres 3D),
-- étincelles autour du dragon de la station, son de palier.
local SE = SensationsJeu.Entrainement
local dernierPalier: number? = nil
local dernierJalon = 0

local function auDessusDuDragon(): Vector3
	local d = dragon
	if d and d.model.Parent then
		return d.model:GetPivot().Position + Vector3.new(0, 6, 0)
	end
	return STATION.Position + Vector3.new(0, 12, 0)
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
	local price = SpeedBonus.trainingPrice(lvl, cfg)
	local paid = (t.unlocked or 0) > lvl
	-- progression de la séance : attribut serveur (toutes les 0,5 s), lissée entre deux mises à jour
	local attr = (lp:GetAttribute("EntrainementProgres") :: number?)
		or (if paid then (t.progress or 0) / cfg.SessionSeconds else 0)
	if attr ~= lastAttr then
		lastAttr, attrAt = attr, os.clock()
	end
	local target = attr
	if mine and not lp:GetAttribute("EntrainementDescente") then
		target = math.min(1, attr + (os.clock() - attrAt) / cfg.SessionSeconds)
	end
	shownProgress += (target - shownProgress) * 0.25
	p.fill.Size = UDim2.fromScale(math.clamp(shownProgress, 0, 1), 1)
	-- jalons de la séance en cours (seulement pour mon vol, jamais au chargement d'une séance reprise)
	local jalon = Sensations.jalon(shownProgress, SE.Quarts)
	if mine and jalon > dernierJalon then
		quartAtteint(p, jalon)
	end
	dernierJalon = if mine then jalon else Sensations.jalon(attr, SE.Quarts)
	local head = string.format("Palier %d / %d · vitesse +%s stud/s", lvl, cfg.MaxLevel, virgule(gain, 2))
	if not price then
		p.info.Text = head .. " · maximum atteint"
		p.button.Text = if mine then "Descendre" else "Entraînement terminé"
		p.button.BackgroundColor3 = Color3.fromRGB(120, 130, 150)
		return
	end
	local reste = math.max(0, math.ceil((1 - shownProgress) * cfg.SessionSeconds))
	if mine then
		p.info.Text = string.format("%s · encore %d s → +%s", head, reste, virgule(cfg.PerLevel, 2))
		p.button.Text = "Descendre (progression gardée)"
		p.button.BackgroundColor3 = Color3.fromRGB(200, 120, 70)
	elseif paid then
		p.info.Text = string.format("%s · séance payée, reprends-la !", head)
		p.button.Text = "Reprendre le vol"
		p.button.BackgroundColor3 = Color3.fromRGB(76, 190, 92)
	else
		local riche = (s.money or 0) >= price
		p.info.Text = string.format("%s · prochain palier +%s", head, virgule(cfg.PerLevel, 2))
		p.button.Text = string.format("Voler · %d pièces", price)
		p.button.BackgroundColor3 = if riche then Color3.fromRGB(76, 190, 92) else Color3.fromRGB(120, 130, 150)
	end
end

local function update(dt: number, now: number)
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	local camDist = (cam.CFrame.Position - STATION.Position).Magnitude
	local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local near = root ~= nil and (root.Position - STATION.Position).Magnitude < cfg.Reach + 14
	updatePanel(near)
	sit(lp:GetAttribute("Entrainement") ~= nil and root ~= nil and root.Anchored)
	if camDist > FAR then
		if dragon then
			dragon.model.Parent = nil
			dragon.wind.Rate, dragon.sparks.Rate = 0, 0
		end
		return
	end
	if not dragon then
		dragon = build()
		if not dragon then
			return
		end
	end
	local d = dragon :: Dragon
	if not d.model.Parent then
		d.model.Parent = folder()
	end
	local who = rider()
	local whoRoot = who and who.Character and who.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local wantSeat = REST_SEAT
	if whoRoot then
		wantSeat = math.max(REST_SEAT, whoRoot.Position.Y - STATION.Position.Y - ROOT_TO_SEAT)
	end
	d.seatY += (wantSeat - d.seatY) * (1 - math.exp(-dt * 14))
	local flying = d.seatY > REST_SEAT + 0.4
	local descending = who ~= nil and who:GetAttribute("EntrainementDescente") == true
	local prog = if who then (who:GetAttribute("EntrainementProgres") :: number?) or 0 else 0
	-- vol sur place : léger tangage autour du point d'assise (le cavalier ne bouge pas, les ailes battent)
	local pitch = if flying then math.sin(now * 2.6) * 0.035 - 0.05 else 0
	local roll = if flying then math.sin(now * 1.3) * 0.025 else 0
	local seat = STATION * CFrame.new(0, d.seatY, 0) * CFrame.Angles(pitch, 0, roll)
	d.model:PivotTo(seat * CFrame.new(-d.at))
	if who and not descending then
		setStage(d, "Vol", 1 + prog * 0.6) -- les battements s'accélèrent avec la séance
	elseif flying then
		setStage(d, "Plane", 1)
	else
		setStage(d, "Repos", 1)
	end
	-- vent progressif, étincelles et anneaux d'air (réduits par le profil graphique)
	local k = GraphicsProfile.get().particles
	local lift = math.clamp((d.seatY - REST_SEAT) / 7, 0, 1)
	d.wind.Rate = if who and not descending then (12 + 46 * prog) * lift * k else 0
	d.wind.Speed = NumberRange.new(9 + 12 * prog, 16 + 16 * prog)
	d.sparks.Rate = if who and not descending then (4 + 16 * prog) * lift * k else 0
	for i, r in d.rings do
		if who and not descending and lift > 0.5 and k > 0.4 then
			local a = ((now * 0.7) + (i - 1) * 0.5) % 1
			local y = PLATFORM_TOP + a * (d.seatY - PLATFORM_TOP - 1)
			local w = 4 + a * 5
			r.Radius, r.InnerRadius = w, w - 0.35
			r.CFrame = CFrame.new(0, y, 0) * CFrame.Angles(math.pi / 2, 0, 0)
			r.Transparency = 0.35 + a * 0.65
		else
			r.Transparency = 1
		end
	end
end

function TrainingFx.start()
	RunService.PreSimulation:Connect(function(dt)
		update(dt, os.clock())
	end)
end

return TrainingFx
