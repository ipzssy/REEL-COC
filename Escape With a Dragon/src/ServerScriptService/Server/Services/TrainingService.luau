--!strict
-- Entraînement de VITESSE du personnage (serveur autoritaire). Station au village (Layout.TrainingStation).
-- 2026-12-18 (corrections du propriétaire) : « automatique, gratuit et illimité en durée. Le joueur entre dans la zone,
-- son personnage s'entraîne automatiquement et gagne progressivement de la vitesse, sans devoir cliquer. Lorsqu'il quitte
-- la zone, l'entraînement s'arrête. » Plus de séance payante ni de vol sur le dragon de la station.
-- Le temps passé dans le cercle (GameConfig.Training.Rayon) s'accumule (profile.training.progress, sauvegardé) ; chaque
-- palier (SpeedBonus.trainingAutoSeconds) donne PerLevel studs/s pour toujours. Aucun gain hors ligne : seul le temps
-- réellement passé dans le cercle, mesuré par le serveur, compte. Interdit en portant un œuf ou à dos de dragon.
-- Attributs publiés au joueur (Controllers/TrainingFx) : « Entrainement » (« zone » pendant l'entraînement),
-- « EntrainementProgres » (0..1 vers le palier suivant).
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Layout = require(Shared.Config.Layout)
local SpeedBonus = require(Shared.Logic.SpeedBonus)
local Guard = require(script.Parent.Guard)
local Session = require(script.Parent.Session)

local TrainingService = {}

local cfg = GameConfig.Training :: any

local function state(profile: { [string]: any }): SpeedBonus.Training
	local t = profile.training
	if type(t) ~= "table" then
		t = { level = 0, progress = 0, unlocked = 0 }
		profile.training = t
	end
	return t
end

local function rootOf(player: Player): BasePart?
	local char = player.Character
	return char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function publish(player: Player, t: SpeedBonus.Training)
	local besoin = SpeedBonus.trainingAutoSeconds(t.level, cfg)
	player:SetAttribute("EntrainementProgres", if besoin then math.clamp(t.progress / besoin, 0, 1) else 1)
end

-- vrai si le joueur se tient dans le cercle d'entraînement (et peut s'entraîner)
local function dansLaZone(player: Player): boolean
	local v = Session.Volatile[player]
	local root = rootOf(player)
	if not v or not root or v.carryingEgg or v.mount then
		return false
	end
	local rel = Layout.TrainingStation:PointToObjectSpace(root.Position)
	return Vector2.new(rel.X, rel.Z).Magnitude <= cfg.Rayon and rel.Y > -2 and rel.Y < 12
end

function TrainingService.stop(player: Player, why: string?)
	local v = Session.Volatile[player]
	if not v or not v.training then
		return
	end
	v.training = nil
	player:SetAttribute("Entrainement", nil)
	if why then
		Session.notify(player, "Info", why)
	end
	Session.sync(player)
end

local function tick()
	local now = os.clock()
	for _, player in Players:GetPlayers() do
		local v = Session.Volatile[player]
		local profile = Session.profile(player)
		if not v or not profile then
			continue
		end
		if not dansLaZone(player) then
			if v.training then
				TrainingService.stop(player, nil) -- progression conservée
			end
			continue
		end
		local t = state(profile)
		if not v.training then
			v.training = { last = now }
			player:SetAttribute("Entrainement", "zone")
			publish(player, t)
			continue
		end
		local dt = math.clamp(now - v.training.last, 0, 1) -- jamais de rattrapage (pause du serveur)
		v.training.last = now
		local nextT, gained = SpeedBonus.trainingAutoAdvance(t, dt, cfg)
		t.level, t.progress, t.unlocked = nextT.level, nextT.progress, nextT.unlocked
		publish(player, t)
		if gained > 0 then
			Session.refreshWalkSpeed(player)
			Session.sync(player)
			local total = SpeedBonus.trainingFlat(t.level, cfg)
			local txt = string.gsub(string.format("%.2f", total), "%.", ",")
			Session.notify(player, "Reward", `Palier {t.level} atteint ! Vitesse permanente +{txt} stud/s.`)
		end
	end
end

-- Station : plateforme ronde, piliers runiques et panneau. Les effets animés sont côté client.
local function build()
	local model = Instance.new("Model")
	model.Name = "StationEntrainement"
	local cf = Layout.TrainingStation
	local function part(
		name: string,
		size: Vector3,
		at: CFrame,
		color: Color3,
		mat: Enum.Material,
		shape: Enum.PartType?
	)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.Size = size
		p.CFrame = at
		p.Color = color
		p.Material = mat
		p.TopSurface = Enum.SurfaceType.Smooth
		if shape then
			p.Shape = shape
		end
		p.Parent = model
		return p
	end
	local stone = Color3.fromRGB(150, 140, 128)
	part(
		"Plateforme",
		Vector3.new(1.6, 26, 26),
		cf * CFrame.new(0, 0.8, 0) * CFrame.Angles(0, 0, math.pi / 2),
		stone,
		Enum.Material.Slate,
		Enum.PartType.Cylinder
	)
	part(
		"Cercle",
		Vector3.new(0.2, 19, 19),
		cf * CFrame.new(0, 1.65, 0) * CFrame.Angles(0, 0, math.pi / 2),
		Color3.fromRGB(90, 200, 255),
		Enum.Material.Neon,
		Enum.PartType.Cylinder
	).CanCollide =
		false
	part(
		"CercleInterieur",
		Vector3.new(0.25, 17.6, 17.6),
		cf * CFrame.new(0, 1.7, 0) * CFrame.Angles(0, 0, math.pi / 2),
		Color3.fromRGB(120, 112, 104),
		Enum.Material.Slate,
		Enum.PartType.Cylinder
	).CanCollide =
		false
	for i = 0, 3 do
		local a = i * math.pi / 2 + math.pi / 4
		local at = cf * CFrame.new(math.cos(a) * 12, 0, math.sin(a) * 12)
		part("Pilier", Vector3.new(2.2, 9, 2.2), at * CFrame.new(0, 4.5, 0), stone, Enum.Material.Slate)
		local rune = part(
			"Rune",
			Vector3.new(1.3, 1.3, 1.3),
			at * CFrame.new(0, 9.8, 0) * CFrame.Angles(math.pi / 4, 0, math.pi / 4),
			Color3.fromRGB(90, 200, 255),
			Enum.Material.Neon
		)
		rune.CanCollide = false
	end
	local sign = part(
		"Pupitre",
		Vector3.new(4, 3, 1),
		cf * CFrame.new(0, 2.6, -13.5),
		Color3.fromRGB(110, 78, 50),
		Enum.Material.Wood
	)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.Parent = sign
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Font = Enum.Font.FredokaOne
	label.TextColor3 = Color3.fromRGB(255, 240, 200)
	label.Text = "Vitesse\nGratuit · auto"
	label.Parent = gui
	model.Parent = Workspace:FindFirstChild("Monde") or Workspace
end

function TrainingService.start()
	build()
	-- ancienne remote (séances payantes) : seul « stop » reste accepté, sans effet sur la sauvegarde
	Guard.on("Training", { { kind = "string", maxLen = 8 } }, function(player, action: string)
		if action == "stop" then
			TrainingService.stop(player, nil)
		end
	end)
	local function watch(player: Player)
		player.CharacterRemoving:Connect(function()
			TrainingService.stop(player, nil)
		end)
	end
	Players.PlayerAdded:Connect(watch)
	for _, p in Players:GetPlayers() do
		watch(p)
	end
	Players.PlayerRemoving:Connect(function(p)
		TrainingService.stop(p, nil)
	end)
	task.spawn(function()
		while true do
			task.wait(0.25)
			xpcall(tick, function(err)
				warn("[Training]", err)
			end)
		end
	end)
end

return TrainingService
