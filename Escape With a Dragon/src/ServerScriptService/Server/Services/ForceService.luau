--!strict
-- Corrections du propriétaire (2026-12-16) : entraînement de FORCE du PERSONNAGE (et non du dragon). Serveur autoritaire.
-- - Une station devant chacune des 4 bases (Layout.Local.Entrainement), construite à l'exécution (pièces Roblox,
--   modèle original) dans workspace.Monde.StationsForce.
-- - Gratuit et illimité : aucune pièce, aucune limite quotidienne ni de durée.
-- - AUTOMATIQUE (2026-12-18, corrections du propriétaire) : entrer dans le cercle d'une station lance la séance ; le
--   serveur compte UNE répétition toutes les Config.AutoRepSeconds tant que le joueur y reste ; sortir l'arrête. Aucun
--   clic, aucune répétition envoyée par le client, aucun gain hors ligne.
-- - Le niveau gagné est le niveau « Strength » existant (profile.upgrades.Strength) : niveaux achetés conservés, effets
--   inchangés (EggService, Session.strength). La progression vers le niveau suivant est sauvegardée dans
--   profile.forceTraining = { reps, total } (créé à la demande : aucune migration nécessaire).
-- - Interdit en portant un œuf, à dos de dragon ou pendant l'entraînement de vol (TrainingService).
-- - Toutes les stations sont ouvertes à tous (Config.EntrainementForce.AnyBase) : voir ENTRAINEMENT_FORCE.md.
-- Attributs publiés au joueur (lus par Controllers/ForceFx sur TOUS les clients) :
--   ForceStation (numéro de station pendant une séance), ForceRep (compteur de répétitions acceptées),
--   ForceNiveau, ForceReps, ForceBesoin, ForceProgres (0..1), ForceNiveauGagne (compteur de niveaux gagnés).
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Layout = require(Shared.Config.Layout)
local CFG = require(Shared.Config.EntrainementForce)
local EF = require(Shared.Logic.EntrainementForce)
local Guard = require(script.Parent.Guard)
local Session = require(script.Parent.Session)

local ForceService = {}

local MAX = GameConfig.Upgrades.Strength.Max
local MARGE = 3 -- studs de tolérance pendant une séance (le personnage bouge un peu en soulevant)

type Seance = { station: number, derniere: number }
local seances: { [Player]: Seance } = {}
local sortis: { [Player]: boolean } = {} -- a demandé l'arrêt : pas de relance avant d'avoir quitté le cercle

-- Repère d'une station : origine au sol, -Z local tourné vers la place (comme la base).
function ForceService.stationCFrame(i: number): CFrame
	return Layout.Bases[i] * CFrame.new(Layout.Local.Entrainement)
end

local function rootOf(player: Player): BasePart?
	local char = player.Character
	return char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function distanceH(a: Vector3, b: Vector3): number
	return Vector2.new(a.X - b.X, a.Z - b.Z).Magnitude
end

local function etat(profile: { [string]: any }): EF.Etat
	local e = EF.normaliser(profile.forceTraining)
	profile.forceTraining = e
	return e
end

local function publier(player: Player, profile: { [string]: any })
	local e = etat(profile)
	local n = Session.upgradeLevel(profile, "Strength")
	player:SetAttribute("ForceNiveau", n)
	player:SetAttribute("ForceReps", e.reps)
	player:SetAttribute("ForceBesoin", if n >= MAX then 0 else EF.repetitionsPourNiveau(n + 1, CFG))
	player:SetAttribute("ForceProgres", EF.fraction(n, e, MAX, CFG))
end

-- Raison d'un refus (nil = autorisé). Lue au début ET à chaque répétition.
local function interdit(player: Player): string?
	local v = Session.Volatile[player]
	if not v then
		return ""
	end
	if v.carryingEgg then
		return "Rapporte d'abord ton œuf avant de t'entraîner."
	end
	if v.mount then
		return "Descends de ton dragon pour t'entraîner."
	end
	if v.training then
		return "Termine d'abord ton entraînement de vol."
	end
	return nil
end

local function stationProche(player: Player, marge: number): number?
	local root = rootOf(player)
	if not root then
		return nil
	end
	for i in Layout.Bases do
		if distanceH(root.Position, ForceService.stationCFrame(i).Position) <= CFG.Reach + marge then
			return i
		end
	end
	return nil
end

function ForceService.stop(player: Player, why: string?)
	if not seances[player] then
		return
	end
	seances[player] = nil
	player:SetAttribute("ForceStation", nil)
	if why then
		Session.notify(player, "Info", why)
	end
end

function ForceService.begin(player: Player, station: number?): (boolean, string?)
	local profile = Session.profile(player)
	if not profile then
		return false, nil
	end
	if seances[player] then
		return true, nil
	end
	local raison = interdit(player)
	if raison then
		return false, if raison ~= "" then raison else nil
	end
	local i = stationProche(player, 0)
	if not i or (station and station ~= i) then
		return false, "Approche-toi d'une station d'entraînement de Force."
	end
	if not CFG.AnyBase then
		local v = Session.Volatile[player]
		if not v or v.baseIndex ~= i then
			return false, "Entraîne-toi à la station devant TA base."
		end
	end
	local now = os.clock()
	seances[player] = { station = i, derniere = now }
	publier(player, profile)
	player:SetAttribute("ForceStation", i)
	if Session.upgradeLevel(profile, "Strength") >= MAX then
		Session.notify(player, "Info", "Force maximale atteinte : tu peux continuer pour le plaisir !")
	end
	return true, nil
end

local function repetition(player: Player)
	local s = seances[player]
	local profile = Session.profile(player)
	if not s or not profile then
		return
	end
	local raison = interdit(player)
	if raison then
		ForceService.stop(player, if raison ~= "" then raison else nil)
		return
	end
	local root = rootOf(player)
	if not root or distanceH(root.Position, ForceService.stationCFrame(s.station).Position) > CFG.Reach + MARGE then
		ForceService.stop(player, nil)
		return
	end
	s.derniere = os.clock()
	local avant = Session.upgradeLevel(profile, "Strength")
	local niveau, e, gagne = EF.repetition(avant, etat(profile), MAX, CFG)
	profile.forceTraining = e
	player:SetAttribute("ForceRep", ((player:GetAttribute("ForceRep") :: number?) or 0) + 1)
	if gagne > 0 then
		profile.upgrades.Strength = niveau
		player:SetAttribute("ForceNiveauGagne", ((player:GetAttribute("ForceNiveauGagne") :: number?) or 0) + 1)
		local kg = math.floor(Session.strength(profile) * 0.5 * 10 + 0.5) / 10
		local txt = string.gsub(tostring(kg), "%.", ",")
		Session.notify(player, "Reward", `Force niveau {niveau} ! Tu portes {txt} kg sans ralentir.`)
		Session.sync(player)
	end
	publier(player, profile)
end

-- Station : estrade ronde, râtelier de poids de pierre, monolithe runique (jauge allumée par le client) et panneau.
local function construire(i: number, dossier: Folder)
	local cf = ForceService.stationCFrame(i)
	local model = Instance.new("Model")
	model.Name = "StationForce" .. i
	model:SetAttribute("Station", i)
	local function part(
		name: string,
		size: Vector3,
		at: CFrame,
		color: Color3,
		mat: Enum.Material,
		shape: Enum.PartType?
	): Part
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.Size = size
		p.CFrame = at
		p.Color = color
		p.Material = mat
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if shape then
			p.Shape = shape
		end
		p.Parent = model
		return p
	end
	local pierre = Color3.fromRGB(146, 132, 118)
	local sombre = Color3.fromRGB(96, 86, 78)
	local braise = Color3.fromRGB(255, 140, 60)
	local bois = Color3.fromRGB(118, 82, 52)
	local cyl = CFrame.Angles(0, 0, math.pi / 2)
	-- estrade : posée SUR le sol (y = 0), marches basses : on y monte en marchant
	part(
		"Estrade",
		Vector3.new(0.8, 17, 17),
		cf * CFrame.new(0, 0.4, 0) * cyl,
		pierre,
		Enum.Material.Slate,
		Enum.PartType.Cylinder
	)
	local tapis = part(
		"Tapis",
		Vector3.new(0.15, 9, 9),
		cf * CFrame.new(0, 0.86, 0) * cyl,
		Color3.fromRGB(150, 60, 40),
		Enum.Material.Fabric,
		Enum.PartType.Cylinder
	)
	tapis.CanCollide = false
	local anneau = part(
		"Anneau",
		Vector3.new(0.12, 15.4, 15.4),
		cf * CFrame.new(0, 0.82, 0) * cyl,
		braise,
		Enum.Material.Neon,
		Enum.PartType.Cylinder
	)
	anneau.CanCollide = false
	local interieur = part(
		"AnneauInterieur",
		Vector3.new(0.14, 14.6, 14.6),
		cf * CFrame.new(0, 0.84, 0) * cyl,
		pierre,
		Enum.Material.Slate,
		Enum.PartType.Cylinder
	)
	interieur.CanCollide = false
	-- râtelier à l'arrière (+Z local, côté base) : deux montants, une traverse, quatre poids de pierre
	for _, x in { -4.5, 4.5 } do
		part("Montant", Vector3.new(1, 5, 1), cf * CFrame.new(x, 3.3, 6.2), bois, Enum.Material.Wood)
	end
	part("Traverse", Vector3.new(10.5, 0.8, 1.2), cf * CFrame.new(0, 5.4, 6.2), bois, Enum.Material.Wood)
	for k, x in { -3.2, -1.1, 1.1, 3.2 } do
		local d = 1.6 + k * 0.25
		part(
			"Poids",
			Vector3.new(0.9, d, d),
			cf * CFrame.new(x, 1.1 + d / 2, 6.2) * cyl,
			sombre,
			Enum.Material.Basalt,
			Enum.PartType.Cylinder
		)
	end
	-- monolithe runique à gauche : sa rune s'allume avec la jauge (Controllers/ForceFx)
	part("Monolithe", Vector3.new(2.4, 8, 2.4), cf * CFrame.new(-7.2, 4.8, 2), sombre, Enum.Material.Basalt)
	part("Chapiteau", Vector3.new(3, 0.8, 3), cf * CFrame.new(-7.2, 9.2, 2), pierre, Enum.Material.Slate)
	local rune = part("Rune", Vector3.new(0.2, 4.6, 1.2), cf * CFrame.new(-7.2, 5, 0.75), braise, Enum.Material.Neon)
	rune.CanCollide = false
	rune.Transparency = 0.35
	-- panneau tourné vers la place (-Z local)
	local panneau = part("Panneau", Vector3.new(5, 2.6, 0.5), cf * CFrame.new(6.6, 3.6, -1.5), bois, Enum.Material.Wood)
	part("Pied", Vector3.new(0.6, 2.4, 0.6), cf * CFrame.new(6.6, 1.2, -1.5), bois, Enum.Material.Wood)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.Parent = panneau
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Font = Enum.Font.FredokaOne
	label.TextColor3 = Color3.fromRGB(255, 235, 200)
	label.Text = "Force\nGratuit · auto"
	label.Parent = gui
	-- centre (invisible) : repère de la zone ; plus d'invite, l'entraînement démarre en entrant dans le cercle
	local centre = part("Centre", Vector3.new(2, 2, 2), cf * CFrame.new(0, 2, 0), braise, Enum.Material.SmoothPlastic)
	centre.Transparency = 1
	centre.CanCollide = false
	centre.CanQuery = false
	model.PrimaryPart = centre
	model.Parent = dossier
end

local function surveiller()
	local now = os.clock()
	for player, s in seances do
		if not player.Parent then
			seances[player] = nil
			continue
		end
		local root = rootOf(player)
		local raison = interdit(player)
		if raison then
			ForceService.stop(player, if raison ~= "" then raison else nil)
		elseif
			not root or distanceH(root.Position, ForceService.stationCFrame(s.station).Position) > CFG.Reach + MARGE
		then
			ForceService.stop(player, nil)
		elseif now - s.derniere >= CFG.AutoRepSeconds then
			repetition(player) -- automatique : une répétition par AutoRepSeconds, comptée par le serveur seul
		end
	end
	-- entrer dans le cercle d'une station lance la séance (sauf après un « stop » volontaire, jusqu'à la sortie)
	for _, player in Players:GetPlayers() do
		if seances[player] then
			continue
		end
		local dedans = stationProche(player, 0) ~= nil
		if not dedans then
			sortis[player] = nil
		elseif not sortis[player] and not interdit(player) then
			ForceService.begin(player, nil)
		end
	end
	-- niveau affiché (jauge des clients) : publié dès que le profil est chargé, puis à chaque changement
	for _, player in Players:GetPlayers() do
		local profile = Session.profile(player)
		if profile and player:GetAttribute("ForceNiveau") ~= Session.upgradeLevel(profile, "Strength") then
			publier(player, profile)
		end
	end
end

function ForceService.start()
	local monde = Workspace:FindFirstChild("Monde") or Workspace
	local dossier = monde:FindFirstChild("StationsForce") :: Folder?
	if dossier then
		dossier:Destroy()
	end
	local nouveau = Instance.new("Folder")
	nouveau.Name = "StationsForce"
	for i in Layout.Bases do
		construire(i, nouveau)
	end
	nouveau.Parent = monde
	Guard.on(
		"ForceTraining",
		{ { kind = "string", oneOf = { "start", "rep", "stop" } } },
		function(player, action: string)
			if action == "rep" then
				return -- ignoré : les répétitions sont automatiques (comptées par le serveur)
			elseif action == "start" then
				local ok, msg = ForceService.begin(player, nil)
				if msg then
					Session.notify(player, if ok then "Info" else "Error", msg)
				end
			else
				sortis[player] = true
				ForceService.stop(player, nil)
			end
		end,
		{ Count = 6, Window = 1 } -- au-delà de la cadence maximale (1,25/s) : marge pour la gigue réseau
	)
	local function suivre(player: Player)
		player.CharacterRemoving:Connect(function()
			ForceService.stop(player, nil)
		end)
	end
	Players.PlayerAdded:Connect(suivre)
	for _, p in Players:GetPlayers() do
		suivre(p)
	end
	Players.PlayerRemoving:Connect(function(p)
		seances[p] = nil
		sortis[p] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(0.25)
			xpcall(surveiller, function(err)
				warn("[Force]", err)
			end)
		end
	end)
end

return ForceService
