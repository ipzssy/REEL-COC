--!strict
-- V253 : baptême de l'air (serveur autoritaire). ÉCRIT, NON TESTÉ EN JEU. Logique pure : Shared/Logic/Bapteme.
-- Valeurs PROVISOIRES : GameConfig.PremiereExperience.Bapteme.
--  * Proposé UNE fois par profil (conseil « bapteme » d'AssistanceService + attribut « BaptemeDispo » = uid du dragon,
--    lu par Controllers/BaptemeFx pour l'invite « Voler »). Drapeau profile.assistance.done.bapteme posé au DÉCOLLAGE.
--  * Le client n'envoie que l'intention « commencer » / « atterrir » (remote Bapteme, Guard.on, 2 par seconde).
--  * Monture temporaire (MountService.mountBapteme) : aucun bonus de selle, vol à la vitesse de la selle la plus lente
--    (EggService.refreshFlight), ramassage d'œuf refusé (EggService.pickUp).
--  * Surveillance toutes les 0,25 s : hors du village -> attribut « BaptemeHorsZone », puis retour doux à la base après
--    GraceHorsZone ; fin du temps -> atterrissage automatique dans la base (fondu « BaptemeAtterrissage », PivotTo).
--  * Toute téléportation voulue est signalée à MoveWatchService (resetPosition) : aucun faux signalement de vitesse.
-- Attributs du joueur : Bapteme (heure serveur de fin), BaptemeDragon (uid), BaptemeHorsZone, BaptemeAtterrissage,
-- BaptemeDispo (uid du dragon proposé, nil si indisponible).
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Layout = require(Shared.Config.Layout)
local Espace = require(Shared.Config.Espace)
local Bapteme = require(Shared.Logic.Bapteme)
local DragonRoles = require(Shared.Logic.DragonRoles)
local DataService = require(script.Parent.DataService)
local Session = require(script.Parent.Session)
local Guard = require(script.Parent.Guard)
local BaseService = require(script.Parent.BaseService)
local MountService = require(script.Parent.MountService)
local MoveWatchService = require(script.Parent.MoveWatchService)
local AssistanceService = require(script.Parent.AssistanceService)

local BaptemeService = {}

local CFG = GameConfig.PremiereExperience.Bapteme
local ZONE = Bapteme.zone({
	demiLargeur = Layout.VillageSize.X / 2,
	zSud = Layout.WildEntranceZ,
	zNord = Layout.VillageNorthZ,
	plafond = Espace.PlafondVillage,
}, CFG)

local etats: { [Player]: Bapteme.Etat } = {}

local function joueurDe(p: { [string]: any }): Player?
	for _, pl in Players:GetPlayers() do
		if DataService.Profiles[pl] == p then
			return pl
		end
	end
	return nil
end

local function fait(p: { [string]: any }): boolean
	local a = p.assistance
	return type(a) == "table" and type(a.done) == "table" and a.done.bapteme == true
end

local function connu(p: { [string]: any }): boolean
	local selles, monture = 0, false
	for _, possede in p.saddles or {} do
		if possede then
			selles += 1
		end
	end
	for _, d in p.dragons or {} do
		if DragonRoles.roleOf(d) == "mount" then
			monture = true
		end
	end
	local a = p.assistance
	return Bapteme.connu({
		eclosions = (p.stats and p.stats.eggsHatched) or 0,
		selles = selles,
		rebirths = tonumber(p.rebirths) or 0,
		monture = monture,
		-- V253 suite : le joueur a déjà décollé librement sur son dragon : le baptême (facultatif) n'a plus lieu d'être
		volLibre = type(a) == "table" and type(a.done) == "table" and a.done.voler_libre == true,
	})
end

-- (proposable maintenant, connu d'office) : branché sur AssistanceService.facts
local function faits(p: { [string]: any }): (boolean, boolean)
	if not CFG.Actif then
		return false, true
	end
	if connu(p) then
		return false, true
	end
	local player = joueurDe(p)
	local v = player and Session.Volatile[player]
	if not player or not v or etats[player] then
		return false, false
	end
	local ameliorations = 0
	for id, niveau in p.upgrades or {} do
		if id ~= "ProductionSlots" and type(niveau) == "number" then
			ameliorations += niveau
		end
	end
	local nb = 0
	for _ in p.dragons or {} do
		nb += 1
	end
	return Bapteme.proposable({
		fait = fait(p),
		revenu = tonumber(p.totalEarned) or 0,
		ameliorations = ameliorations,
		secondesJeu = os.time() - v.joinedAt,
		dragons = nb,
	}, CFG),
		false
end

local function racine(player: Player): (BasePart?, Humanoid?)
	local char = player.Character
	return char and char:FindFirstChild("HumanoidRootPart") :: BasePart?,
		char and char:FindFirstChildOfClass("Humanoid")
end

local function effacerAttributs(player: Player)
	player:SetAttribute("Bapteme", nil)
	player:SetAttribute("BaptemeDragon", nil)
	player:SetAttribute("BaptemeHorsZone", nil)
end

-- Déjà posé dans sa propre parcelle : pas besoin de le ramener.
local function poseChezLui(player: Player): boolean
	local v = Session.Volatile[player]
	local r, hum = racine(player)
	if not v or not r or not hum or hum.FloorMaterial == Enum.Material.Air then
		return false
	end
	local rel = Layout.Bases[v.baseIndex]:PointToObjectSpace(r.Position)
	return math.abs(rel.X) <= Layout.BaseSize.X / 2 and math.abs(rel.Z) <= Layout.BaseSize.Z / 2
end

-- V253 suite : à la fin du baptême, on invite à voler LIBREMENT (bouton Monture, harnais d'apprenti gratuit)
local MESSAGES = {
	fin = "Fin du baptême de l'air ! Touche Monture pour remonter sur ton dragon et voler librement.",
	joueur = "Bel atterrissage ! Touche Monture quand tu veux pour voler librement.",
	hors_zone = "Ton dragon reste au-dessus du village pour son baptême : il t'a ramené à ta base. "
		.. "Touche Monture pour voler librement !",
}

-- Fin du baptême (fin du temps, bouton « Atterrir », sortie de zone prolongée).
function BaptemeService.terminer(player: Player, raison: string)
	if not etats[player] then
		return
	end
	etats[player] = nil
	effacerAttributs(player)
	local message = MESSAGES[raison] or MESSAGES.joueur
	local function descendre()
		local v = Session.Volatile[player]
		if v and v.mount and v.mount.bapteme then
			MountService.dismount(player)
		end
	end
	if poseChezLui(player) then
		descendre()
		Session.notify(player, "Reward", message)
		Session.sync(player)
		return
	end
	-- atterrissage automatique dans la base : fondu au noir côté client, puis retour au point d'apparition
	player:SetAttribute("BaptemeAtterrissage", true)
	task.delay(CFG.FonduSecondes, function()
		if not player.Parent then
			return
		end
		descendre()
		local v = Session.Volatile[player]
		local char = player.Character
		if v and char then
			char:PivotTo(BaseService.homeCFrame(v.baseIndex))
			MoveWatchService.resetPosition(player)
		end
		task.delay(0.2, function()
			player:SetAttribute("BaptemeAtterrissage", nil)
		end)
		Session.notify(player, "Reward", message)
		Session.sync(player)
	end)
end

function BaptemeService.commencer(player: Player)
	local profile, v = Session.profile(player), Session.Volatile[player]
	local r, hum = racine(player)
	if not CFG.Actif or not profile or not v or not r or not hum or hum.Health <= 0 then
		return
	end
	local dispo = faits(profile)
	local uid = (
		Bapteme.choisirDragon(profile.dragons, GameConfig.StarterDragon)
		or Bapteme.choisirDragon(profile.dragons, GameConfig.AncienDragonDepart)
	)
	local pos = r.Position
	local why = Bapteme.refus({
		propose = dispo,
		enCours = etats[player] ~= nil,
		monte = v.mount ~= nil,
		porteOeuf = v.carryingEgg ~= nil,
		etourdi = os.clock() < v.stunnedUntil,
		occupe = v.training ~= nil or player:GetAttribute("EnDuel") == true,
		dragon = uid,
		dansZone = Bapteme.dansZone(pos.X, pos.Y, pos.Z, ZONE),
	})
	if why or not uid then
		Session.notify(player, "Error", why or "Le baptême de l'air n'est pas disponible")
		return
	end
	-- décollage depuis la cour dégagée de sa base (jamais sous le toit d'un habitat)
	local char = player.Character
	if not char then
		return
	end
	char:PivotTo(BaseService.homeCFrame(v.baseIndex))
	MoveWatchService.resetPosition(player)
	if not MountService.mountBapteme(player, uid, CFG.Selle) then
		Session.notify(player, "Error", "Ton dragon ne peut pas décoller maintenant")
		return
	end
	MoveWatchService.resetPosition(player)
	etats[player] = Bapteme.nouveau(uid, os.clock(), CFG)
	player:SetAttribute("BaptemeDispo", nil)
	player:SetAttribute("BaptemeDragon", uid)
	player:SetAttribute("Bapteme", Workspace:GetServerTimeNow() + CFG.Duree)
	AssistanceService.fact(player, "bapteme_fait", 1) -- une seule fois par profil (drapeau enregistré)
	Session.notify(player, "Reward", `Baptême de l'air : {CFG.Duree} secondes au-dessus du village !`)
	Session.sync(player)
end

local function surveiller()
	for player, e in etats do
		local v = Session.Volatile[player]
		if not player.Parent or not v or not v.mount or not v.mount.bapteme then
			-- interrompu ailleurs (personnage réinitialisé, station d'entraînement, dragon libéré…)
			etats[player] = nil
			effacerAttributs(player)
			continue
		end
		local r = racine(player)
		local dedans = true
		if r then
			local p = r.Position
			dedans = Bapteme.dansZone(p.X, p.Y, p.Z, ZONE)
		end
		local verdict = Bapteme.suivre(e, os.clock(), dedans, CFG)
		player:SetAttribute("BaptemeHorsZone", if verdict == "hors_zone" then true else nil)
		if verdict == "fin" then
			BaptemeService.terminer(player, "fin")
		elseif verdict == "ramener" then
			BaptemeService.terminer(player, "hors_zone")
		end
	end
end

local function publierDispo()
	for _, player in Players:GetPlayers() do
		local p = Session.profile(player)
		local uid: string? = nil
		if p and not etats[player] then
			local dispo = faits(p)
			if dispo then
				uid = (
					Bapteme.choisirDragon(p.dragons, GameConfig.StarterDragon)
					or Bapteme.choisirDragon(p.dragons, GameConfig.AncienDragonDepart)
				)
			end
		end
		if player:GetAttribute("BaptemeDispo") ~= uid then
			player:SetAttribute("BaptemeDispo", uid)
		end
	end
end

function BaptemeService.start()
	AssistanceService.faitsBapteme = faits
	MountService.surDescenteBapteme = function(player: Player)
		BaptemeService.terminer(player, "joueur")
	end
	Guard.on(
		"Bapteme",
		{ { kind = "string", oneOf = { "commencer", "atterrir" } } } :: any,
		function(player, action: string)
			if action == "commencer" then
				BaptemeService.commencer(player)
			else
				BaptemeService.terminer(player, "joueur")
			end
		end,
		{ Count = 2, Window = 1 }
	)
	Players.PlayerRemoving:Connect(function(player)
		etats[player] = nil
	end)
	task.spawn(function()
		local n = 0
		while true do
			task.wait(0.25)
			surveiller()
			n += 1
			if n % 4 == 0 then
				publierDispo()
			end
		end
	end)
end

return BaptemeService
