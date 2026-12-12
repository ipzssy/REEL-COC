--!strict
-- Phase 9 (CQ V4) : station d'entraînement de vitesse au village (serveur autoritaire).
-- Le joueur paie un palier en pièces, monte sur le dragon de la station et vole sur place pendant une courte séance.
-- La progression est enregistrée en continu : une interruption (bouton, déconnexion, éloignement) ne perd rien.
-- Le dragon, le vent et les anneaux sont dessinés par chaque client (Controllers/TrainingFx) à partir de l'attribut
-- « Entrainement » du joueur ; le serveur ne fait qu'immobiliser le cavalier à la hauteur de la selle.
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Layout = require(Shared.Config.Layout)
local SpeedBonus = require(Shared.Logic.SpeedBonus)
local Guard = require(script.Parent.Guard)
local Session = require(script.Parent.Session)
local MountService = require(script.Parent.MountService)

local TrainingService = {}

local cfg = GameConfig.Training :: any
-- Hauteur du centre du cavalier au-dessus du sol : dragon posé, puis en vol sur place (le dragon client suit le cavalier).
local REST_ROOT = 8.6
local FLY_ROOT = 16
local SEAT_HEIGHT = FLY_ROOT

-- Montée / descente progressive (le cavalier est ancré : aucune physique ne le déplace pendant le vol)
local function glide(root: BasePart, from: number, to: number, seconds: number, still: () -> boolean)
	local steps = math.max(1, math.floor(seconds * 30))
	for i = 1, steps do
		if not still() or not root.Parent then
			return
		end
		local a = i / steps
		local e = a * a * (3 - 2 * a)
		root.CFrame = Layout.TrainingStation * CFrame.new(0, from + (to - from) * e, 0)
		task.wait(seconds / steps)
	end
end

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
	player:SetAttribute("EntrainementProgres", t.progress / cfg.SessionSeconds)
end

function TrainingService.stop(player: Player, why: string?)
	local v = Session.Volatile[player]
	if not v or not v.training then
		return
	end
	v.training = nil
	player:SetAttribute("EntrainementDescente", true)
	local root = rootOf(player)
	if root and root.Anchored then
		task.spawn(function()
			glide(root, root.Position.Y - Layout.TrainingStation.Position.Y, REST_ROOT, 1.1, function()
				return not v.training
			end)
			if not v.training then
				player:SetAttribute("Entrainement", nil)
				player:SetAttribute("EntrainementDescente", nil)
				if root.Parent then
					root.Anchored = false -- pied à terre devant le pupitre, tourné vers le dragon
					root.CFrame = Layout.TrainingStation * CFrame.new(0, 3.5, -15) * CFrame.Angles(0, math.pi, 0)
				end
			end
		end)
	else
		player:SetAttribute("Entrainement", nil)
		player:SetAttribute("EntrainementDescente", nil)
	end
	if why then
		Session.notify(player, "Info", why)
	end
	Session.sync(player)
end

-- Paye le palier suivant (pièces du jeu). Rien n'est dépensé si une séance est déjà payée ou au maximum.
function TrainingService.buy(player: Player): (boolean, string?)
	local profile = Session.profile(player)
	if not profile then
		return false, nil
	end
	local t = state(profile)
	if t.unlocked > t.level then
		return true, nil -- déjà payée : la séance reprend où elle s'était arrêtée
	end
	local price = SpeedBonus.trainingPrice(t.level, cfg)
	if not price then
		return false, "Entraînement terminé : tu as atteint la vitesse maximale de la station."
	end
	if not Session.spend(player, price) then
		return false, `Il te faut {price} pièces pour cette séance.`
	end
	t.unlocked = t.level + 1
	t.progress = 0
	return true, nil
end

function TrainingService.begin(player: Player): (boolean, string?)
	local v = Session.Volatile[player]
	local profile = Session.profile(player)
	local root = rootOf(player)
	if not v or not profile or not root then
		return false, nil
	end
	if v.training then
		return true, nil
	end
	if v.carryingEgg then
		return false, "Rapporte d'abord ton œuf."
	end
	if (root.Position - Layout.TrainingStation.Position).Magnitude > cfg.Reach then
		return false, "Approche-toi de la station d'entraînement."
	end
	for _, p in Players:GetPlayers() do -- une seule selle : un cavalier à la fois
		local pv = Session.Volatile[p]
		if p ~= player and pv and pv.training then
			return false, `{p.DisplayName} s'entraîne déjà. Attends ton tour !`
		end
	end
	local ok, msg = TrainingService.buy(player)
	if not ok then
		return false, msg
	end
	MountService.dismount(player)
	v.training = { last = os.clock() + 1.2 } -- la séance compte une fois en l'air
	local session = v.training
	root.Anchored = true
	root.CFrame = Layout.TrainingStation * CFrame.new(0, REST_ROOT, 0)
	player:SetAttribute("EntrainementDescente", nil)
	player:SetAttribute("Entrainement", cfg.Species)
	task.spawn(function()
		task.wait(0.35) -- le dragon déploie ses ailes
		glide(root, REST_ROOT, FLY_ROOT, 1.1, function()
			return v.training == session
		end)
	end)
	publish(player, state(profile))
	Session.sync(player)
	return true, nil
end

local function tick()
	local now = os.clock()
	for _, player in Players:GetPlayers() do
		local v = Session.Volatile[player]
		local profile = Session.profile(player)
		if not v or not v.training or not profile then
			continue
		end
		local root = rootOf(player)
		if not root or (root.Position - Layout.TrainingStation.Position).Magnitude > cfg.Reach + SEAT_HEIGHT + 4 then
			TrainingService.stop(player, nil) -- téléporté ou personnage réinitialisé : progression conservée
			continue
		end
		local t = state(profile)
		local nextT, gained = SpeedBonus.trainingAdvance(t, math.max(0, now - v.training.last), cfg)
		v.training.last = math.max(v.training.last, now)
		t.level, t.progress, t.unlocked = nextT.level, nextT.progress, nextT.unlocked
		publish(player, t)
		if gained > 0 then
			Session.refreshWalkSpeed(player)
			local total = SpeedBonus.trainingFlat(t.level, cfg)
			TrainingService.stop(player, nil)
			local txt = string.gsub(string.format("%.2f", total), "%.", ",")
			Session.notify(player, "Reward", `Palier {t.level} atteint ! Vitesse permanente +{txt} stud/s.`)
		end
	end
end

-- Station : plateforme ronde, piliers runiques et invite d'action. Les effets animés sont côté client.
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
	label.Text = "Entraînement\nde vol"
	label.Parent = gui
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "Entrainer"
	prompt.ActionText = "S'entraîner"
	prompt.ObjectText = "Dragon de la station"
	prompt.HoldDuration = 0.3
	prompt.MaxActivationDistance = cfg.Reach
	prompt.RequiresLineOfSight = false
	prompt.Parent = sign
	prompt.Triggered:Connect(function(player)
		local ok, msg = TrainingService.begin(player)
		if msg then
			Session.notify(player, if ok then "Info" else "Error", msg)
		end
	end)
	model.Parent = Workspace:FindFirstChild("Monde") or Workspace
end

function TrainingService.start()
	build()
	Guard.on("Training", { { kind = "string", maxLen = 8 } }, function(player, action: string)
		local ok, msg = true, nil
		if action == "start" then
			ok, msg = TrainingService.begin(player)
		elseif action == "stop" then
			TrainingService.stop(player, "Séance interrompue : ta progression est gardée.")
		elseif action == "buy" then
			ok, msg = TrainingService.buy(player)
			Session.sync(player)
		end
		if msg then
			Session.notify(player, if ok then "Info" else "Error", msg)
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
			task.wait(0.5)
			xpcall(tick, function(err)
				warn("[Training]", err)
			end)
		end
	end)
end

return TrainingService
