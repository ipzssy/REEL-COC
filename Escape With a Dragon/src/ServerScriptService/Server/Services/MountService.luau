--!strict
-- Phase 7 : monture, selles et compagnons (serveur autoritaire).
-- Le serveur décide des rôles, des selles, de la vitesse et de la hauteur ; les modèles sont dessinés par chaque client
-- (Controllers/MountFx) à partir des attributs du joueur « Monture » et « Compagnons » (aucun modèle répliqué).
-- §0.4 (2026-12-16 nuit) : vrai vol. Le serveur publie les vitesses de vol permises (EggService.refreshFlight :
-- VolPermis, VolCroisiere, VolElan, VolMontee…) et l'état « EnVol » (intention du client validée ici) ; le client
-- pilote la physique de son personnage (Controllers/VolFx) ; MoveWatchService contrôle en 3D, sans sanction.
-- V253 suite (2026-12-18, ÉCRIT, NON TESTÉ EN JEU) : monture RAPIDE du dragon de départ (Shared/Logic/MontureDepart,
-- Config/Sensations.Monture.Depart, PROVISOIRE). Sans monture choisie, le bouton Monture fait monter le dragon de
-- départ avec le harnais d'apprenti gratuit (aucun bonus, rien d'enregistré). Il quitte son habitat le temps de la
-- balade (il ne produit pas pendant qu'il porte son joueur) et y retourne quand le joueur descend (ou se déconnecte).
-- Attribut du joueur « MontureDepart » = uid du dragon de départ montable (lu par UI/Donnees : HUD et écran Montures).
-- Faits d'assistance : « monte_dragon » (en selle), « vol_libre » (premier décollage hors baptême).
local Players = game:GetService("Players")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Catalog = require(Shared.Catalog)
local DragonRoles = require(Shared.Logic.DragonRoles)
local MontureDepart = require(Shared.Logic.MontureDepart)
local Sensations = require(Shared.Config.Sensations)
local Guard = require(script.Parent.Guard)
local Session = require(script.Parent.Session)
local DataService = require(script.Parent.DataService)
local BaseService = require(script.Parent.BaseService)
local EggService = require(script.Parent.EggService)

local MountService = {}

local SADDLES: { [string]: DragonRoles.Saddle } = {}
for _, s in GameConfig.Saddles do
	SADDLES[s.id] = s :: any
end

local COLLIDER = "CollisionMonture"
-- V324 corrections : même groupe que WorldBuilder (« Monture » ne heurte pas « PorteCrane ») ; enregistré ici aussi
-- pour ne pas dépendre de l'ordre de chargement des modules
pcall(function() -- (Lune : pas de moteur physique, sans effet)
	local PhysicsService = game:GetService("PhysicsService")
	for _, g in { "PorteCrane", "Monture" } do
		if not PhysicsService:IsCollisionGroupRegistered(g) then
			PhysicsService:RegisterCollisionGroup(g)
		end
	end
	PhysicsService:CollisionGroupSetCollidable("PorteCrane", "Monture", false)
end)
local DEPART = Sensations.Monture.Depart

-- Valeur de l'attribut « Monture » : « espèce|mutation|taille|selle|départ ». Une seule fonction pour l'écrire ET la
-- comparer (audit F66 : refresh comparait 4 champs aux 5 écrits, donc la moindre vente de selle, fusion ou changement
-- de rôle faisait tomber le joueur de sa monture, même en plein vol).
local function cleMonture(d: { [string]: any }, selle: string): string
	return table.concat({ d.species, d.mutation, d.size, selle, if d.depart then "1" else "0" }, "|")
end

local function refreshSpeed(player: Player)
	Session.refreshWalkSpeed(player)
	EggService.refreshCarrySpeed(player)
end

-- Compagnons visibles par tous : « uid|espèce|mutation|taille|départ;… » (même règle que le bonus). Le dernier champ
-- garde l'apparence exclusive du dragon de départ (audit F67). Celui qui porte son joueur n'y est pas : on le voyait
-- deux fois (F337).
local function publishCompanions(player: Player, profile: { [string]: any })
	local list = {}
	for uid, d in profile.dragons do
		if DragonRoles.roleOf(d) == "companion" and not BaseService.enSelle(player, uid) then
			table.insert(list, table.concat({ uid, d.species, d.mutation, d.size, if d.depart then "1" else "0" }, "|"))
		end
	end
	table.sort(list)
	local text = table.concat(list, ";")
	if player:GetAttribute("Compagnons") ~= text then
		player:SetAttribute("Compagnons", text)
	end
end

-- Descend de la monture (sans effet si le joueur est à pied).
function MountService.dismount(player: Player)
	local v = Session.Volatile[player]
	if not v or not v.mount then
		return
	end
	local m = v.mount
	v.mount = nil
	local profile = Session.profile(player)
	if m.depart then
		-- retour au perchoir : son habitat s'il est libre, sinon le premier libre, sinon « Mes dragons »
		local d = profile and profile.dragons[m.uid]
		-- F337 : compagnon, il le reste (il recevait en plus un habitat : deux rôles, bonus perdu)
		if profile and d and DragonRoles.roleOf(d) == "none" then
			d.slot = MontureDepart.retour(profile.dragons, m.uid, m.perchoir, profile.productionSlots)
			if not d.slot and player.Parent then
				Session.notify(player, "Info", "Aucun habitat libre : ton dragon t'attend dans le menu Dragons.")
			end
		end
	end
	-- audit F350 : le compagnon qui portait le joueur réapparaît, aussi après un baptême de l'air ; audit F351 : une monture
	-- choisie pendant la balade n'est plus prise pour le dragon de départ
	if profile then
		publishCompanions(player, profile)
	end
	MountService.publierDepart(player)
	player:SetAttribute("Monture", nil)
	player:SetAttribute("Plane", nil)
	player:SetAttribute("EnVol", nil)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if char and hum then
		local old = hum:GetAttribute("HauteurNormale")
		if typeof(old) == "number" then
			hum.HipHeight = old
		end
		local c = char:FindFirstChild(COLLIDER)
		if c then
			c:Destroy()
		end
		for _, part in char:GetDescendants() do
			local avant = part:GetAttribute("GroupeAvantMonture")
			if part:IsA("BasePart") and type(avant) == "string" then
				part.CollisionGroup = avant
				part:SetAttribute("GroupeAvantMonture", nil)
			end
		end
	end
	refreshSpeed(player)
end

-- Pose le cavalier sur le dragon `uid` (selle `saddleId` pour le visuel, bonus de vitesse et de Force donnés).
-- Contrôles (rôle, selle, compatibilité) faits par l'appelant.
local function seat(
	player: Player,
	uid: string,
	saddleId: string,
	speed: number,
	strength: number,
	extra: { bapteme: boolean?, depart: boolean?, perchoir: number?, selleVol: string? }
): boolean
	local profile, v = Session.profile(player), Session.Volatile[player]
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local d = profile and profile.dragons[uid]
	if not profile or not v or not char or not hum or not root or not d then
		return false
	end
	local sp = Catalog.Dragons[d.species]
	local seatH = DragonRoles.mountSeat(sp.archetype, d.size, GameConfig.Mounts)
	hum:SetAttribute("HauteurNormale", hum.HipHeight)
	-- corps de la monture : bloc invisible sous le cavalier, pour buter sur les murs et le décor comme un vrai dragon
	local box = Instance.new("Part")
	box.Name = COLLIDER
	box.Size = Vector3.new(3.5, math.max(1, seatH - 2), 7)
	box.Transparency = 1
	box.Massless = true
	box.CanQuery = false
	box.CanTouch = false
	root.CFrame += Vector3.new(0, seatH, 0) -- évite de faire naître le bloc dans le sol
	local r6 = hum.RigType == Enum.HumanoidRigType.R6
	hum.HipHeight = DragonRoles.riderHip(seatH, r6) -- bassin posé sur la selle, jambes de part et d'autre
	-- le bloc va de 2 studs au-dessus du sol (marches et bordures passent) jusqu'au dos du dragon
	local groundToRoot = DragonRoles.rootHeight(hum.HipHeight, root.Size.Y, r6)
	box.CFrame = root.CFrame * CFrame.new(0, (seatH + 2) / 2 - groundToRoot, 0)
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1 = root, box
	weld.Parent = box
	box.Parent = char
	-- V324 corrections : cavalier et monture dans le groupe « Monture » (WorldBuilder) : ils traversent les piliers
	-- invisibles de l'entrée en crâne au lieu d'y rester bloqués en vol
	for _, part in char:GetDescendants() do
		if part:IsA("BasePart") then
			part:SetAttribute("GroupeAvantMonture", part.CollisionGroup)
			part.CollisionGroup = "Monture"
		end
	end
	v.mount = {
		uid = uid,
		speed = speed,
		strength = strength,
		bapteme = extra.bapteme,
		depart = extra.depart,
		perchoir = extra.perchoir,
		selleVol = extra.selleVol,
	}
	publishCompanions(player, profile)
	player:SetAttribute("Plane", nil) -- §0.4 : l'ancien plané (saut maintenu) est remplacé par le vrai vol
	player:SetAttribute("Monture", cleMonture(d, saddleId))
	refreshSpeed(player)
	return true
end

function MountService.mount(player: Player): (boolean, string?)
	local profile, v = Session.profile(player), Session.Volatile[player]
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not profile or not v or not char or not hum or not root or hum.Health <= 0 then
		return false, nil
	end
	if v.mount then
		return true, nil
	end
	if os.clock() < v.stunnedUntil then
		return false, "Tu es étourdi"
	end
	local saddle = if profile.saddles[profile.saddle] then SADDLES[profile.saddle] else nil
	local function selleVa(espece: string): boolean
		local sp = Catalog.Dragons[espece]
		return sp ~= nil and saddle ~= nil and (DragonRoles.canRide(sp.saddleCompatible, sp.archetype, saddle))
	end
	local function raison(espece: string): string?
		local sp = Catalog.Dragons[espece]
		if not sp then
			return "Dragon introuvable"
		end
		local _, why = DragonRoles.canRide(sp.saddleCompatible, sp.archetype, saddle)
		return why
	end
	-- V253 suite : monture choisie (comme avant), sinon dragon de départ avec le harnais d'apprenti
	local plan, why = MontureDepart.plan(profile.dragons, GameConfig.StarterDragon, DEPART.Actif, selleVa, raison)
	if not plan then
		return false, why
	end
	local uid = plan.uid
	local d = profile.dragons[uid]
	local perchoir: number? = nil
	if plan.depart then
		perchoir = d.slot
		d.slot = nil -- il quitte son habitat le temps de la balade (ProductionService rend ses orbes en cours)
	end
	local ok
	if plan.harnais then
		ok = seat(player, uid, DEPART.Selle.id, 0, 0, {
			depart = plan.depart or nil,
			perchoir = perchoir,
			selleVol = DEPART.SelleVol,
		})
	elseif saddle then
		ok = seat(player, uid, profile.saddle, saddle.speed, saddle.strength, {
			depart = plan.depart or nil,
			perchoir = perchoir,
		})
	end
	if not ok then
		if plan.depart and not d.slot then
			d.slot = perchoir -- rien n'a changé
		end
		return false, nil
	end
	Session.fact(player, "monte_dragon")
	return true, nil
end

-- V253, baptême de l'air (BaptemeService décide de tout avant l'appel) : monture TEMPORAIRE sur n'importe quel dragon
-- du joueur, même sans rôle de monture ni selle compatible. Aucun bonus de selle (vitesse et Force à 0) ; la vitesse de
-- vol suit la selle la plus lente (EggService.refreshFlight).
function MountService.mountBapteme(player: Player, uid: string, saddleId: string): boolean
	local v = Session.Volatile[player]
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not v or v.mount or not hum or hum.Health <= 0 then
		return false
	end
	return seat(player, uid, saddleId, 0, 0, { bapteme = true })
end

-- Branché par BaptemeService : la demande de descente (bouton Monture) pendant un baptême passe par lui.
MountService.surDescenteBapteme = nil :: ((Player) -> ())?

-- Après tout changement de rôle, fusion ou fiole : descend si la monture n'est plus valable, recalcule les bonus.
function MountService.refresh(player: Player)
	local profile, v = Session.profile(player), Session.Volatile[player]
	if not profile or not v then
		return
	end
	if v.mount and v.mount.bapteme then
		-- baptême : seule la disparition du dragon y met fin ici (le reste est surveillé par BaptemeService)
		if not profile.dragons[v.mount.uid] then
			MountService.dismount(player)
		end
	elseif v.mount and v.mount.depart then
		-- monture de départ : descend si le dragon a disparu, a été reposé ou choisi comme vraie monture
		local d = profile.dragons[v.mount.uid]
		if not d or d.slot ~= nil or d.role == "mount" then
			MountService.dismount(player)
		end
	elseif v.mount then
		local d = profile.dragons[v.mount.uid]
		local key = player:GetAttribute("Monture")
		local selle = if v.mount.selleVol then DEPART.Selle.id else profile.saddle -- harnais : clé fixe
		if not d or DragonRoles.roleOf(d) ~= "mount" or key ~= cleMonture(d, selle) then
			MountService.dismount(player)
		end
	end
	publishCompanions(player, profile)
	MountService.publierDepart(player)
	refreshSpeed(player)
	Session.sync(player)
end

-- Attribut « MontureDepart » : uid du dragon de départ montable avec le harnais (aucune monture choisie), sinon nil.
function MountService.publierDepart(player: Player)
	local profile, v = Session.profile(player), Session.Volatile[player]
	local uid: string? = nil
	if profile and DEPART.Actif then
		if v and v.mount and v.mount.depart then
			uid = v.mount.uid
		elseif not MontureDepart.monture(profile.dragons) then
			uid = MontureDepart.dragonDepart(profile.dragons, GameConfig.StarterDragon)
		end
	end
	if player:GetAttribute("MontureDepart") ~= uid then
		player:SetAttribute("MontureDepart", uid)
	end
end

-- audit F216 : un dragon qui n'est plus monture ni compagnon retrouve un habitat libre, comme le dragon de départ.
-- Avant, il restait dans la collection sans produire, à côté d'un habitat vide, et rien ne le disait.
local function ranger(player: Player, profile: { [string]: any }, uid: string)
	local d = profile.dragons[uid]
	if not d or DragonRoles.roleOf(d) ~= "none" then
		return
	end
	BaseService.autoAssign(profile, uid, BaseService.perchoirReserve(player))
	local nom = Catalog.Dragons[d.species].name
	Session.notify(
		player,
		"Info",
		if d.slot
			then nom .. " s'installe dans un habitat libre."
			else "Aucun habitat libre : " .. nom .. " t'attend dans le menu Dragons."
	)
end

-- remplace : compagnon qui laisse sa place à `uid`. F317 : en deux demandes, l'ancien cherchait un habitat avant que le
-- nouveau ne quitte le sien (« Aucun habitat libre », à côté d'un habitat vide).
function MountService.setRole(player: Player, uid: string, role: string, remplace: string?): (boolean, string?)
	local profile = Session.profile(player)
	local d = profile and profile.dragons[uid]
	if not profile or not d then
		return false, "Dragon introuvable"
	end
	if role == "mount" and not Catalog.Dragons[d.species].saddleCompatible then
		return false, "Ce dragon est trop petit ou trop léger pour être monté"
	end
	local ancienne = MontureDepart.monture(profile.dragons)
	local function porte(autre: string?): boolean
		return autre ~= nil and BaseService.enSelle(player, autre)
	end
	-- audit C13, F336 : en vol, rien ne retire au joueur le dragon qui le porte (il tombait) : ni son propre rôle, ni un
	-- compagnon qui prend sa place, ni une nouvelle monture
	if
		porte(uid) and (role == "companion" or player:GetAttribute("EnVol"))
		or player:GetAttribute("EnVol") and (porte(remplace) or role == "mount" and porte(ancienne))
	then
		return false, BaseService.DESCENDS
	end
	if role == "mount" and d.depart and DEPART.Actif then
		-- audit F11 : le dragon de départ se monte sans rôle et rentre seul à son habitat. Le « choisir » libère donc
		-- la monture précédente, au lieu de vider sa place (la base perdait la moitié de ses revenus).
		if ancienne and ancienne ~= uid then
			DragonRoles.setRole(profile.dragons, ancienne, "none", GameConfig.Companions.Max)
			ranger(player, profile, ancienne)
		end
		MountService.refresh(player)
		return true, nil
	end
	local habitat = d.slot
	local sortant = if role == "companion" and remplace and remplace ~= uid then profile.dragons[remplace] else nil
	if sortant and DragonRoles.roleOf(sortant) ~= "companion" then
		sortant = nil
	end
	if sortant then
		sortant.role = nil
	end
	local ok, why = DragonRoles.setRole(profile.dragons, uid, role, GameConfig.Companions.Max)
	if ok then
		if role == "none" then
			ranger(player, profile, uid)
		elseif role == "mount" and ancienne and ancienne ~= uid then
			ranger(player, profile, ancienne) -- elle prend l'habitat que la nouvelle monture vient de quitter
		elseif sortant then
			ranger(player, profile, remplace :: string)
		end
		if habitat and not d.slot then -- son habitat ne reste pas vide si un dragon attend une place
			local vide = true
			for _, autre in profile.dragons do
				vide = vide and autre.slot ~= habitat
			end
			local installe = if vide then BaseService.installerEnAttente(player, profile) else nil
			if installe then
				local nom = Catalog.Dragons[profile.dragons[installe].species].name
				Session.notify(player, "Info", nom .. " prend l'habitat laissé libre.")
			end
		end
		MountService.refresh(player)
	elseif sortant then
		sortant.role = "companion" -- refusé : personne n'est renvoyé
	end
	return ok, why
end

function MountService.buySaddle(player: Player, id: string): (boolean, string?)
	local profile, s = Session.profile(player), SADDLES[id]
	if not profile or not s then
		return false, nil
	end
	if profile.saddles[id] then
		return false, "Tu possèdes déjà cette selle"
	end
	if not Session.spend(player, s.price) then
		return false, "Pas assez d'argent"
	end
	profile.saddles[id] = true
	if not profile.saddles[profile.saddle] then
		profile.saddle = id
	end
	MountService.refresh(player)
	return true, s.name .. " achetée !"
end

function MountService.equipSaddle(player: Player, id: string): (boolean, string?)
	local profile = Session.profile(player)
	if not profile or not SADDLES[id] or not profile.saddles[id] then
		return false, "Tu ne possèdes pas cette selle"
	end
	if player:GetAttribute("EnVol") and BaseService.enSelle(player) then -- audit F349 : le joueur tombait
		return false, BaseService.DESCENDS
	end
	profile.saddle = id
	MountService.refresh(player)
	return true, nil
end

function MountService.start()
	local uidArg = { kind = "string", maxLen = 12 }
	local idArg = { kind = "string", maxLen = 16 }
	local function report(player: Player, ok: boolean, msg: string?)
		if msg then
			Session.notify(player, if ok then "Reward" else "Error", msg)
		end
	end
	local remplaceArg = { kind = "string", maxLen = 12, optional = true }
	Guard.on(
		"SetDragonRole",
		{ uidArg, idArg, remplaceArg } :: any,
		function(player, uid: string, role: string, remplace: string?)
			report(player, MountService.setRole(player, uid, role, remplace))
		end
	)
	Guard.on("BuySaddle", { idArg } :: any, function(player, id: string)
		report(player, MountService.buySaddle(player, id))
	end)
	Guard.on("EquipSaddle", { idArg } :: any, function(player, id: string)
		report(player, MountService.equipSaddle(player, id))
	end)
	Guard.on("ToggleMount", {}, function(player)
		local v = Session.Volatile[player]
		if player:GetAttribute("EnDuel") then -- audit F38 : le joueur est à sa place dans l'arène jusqu'à la fin
			report(player, false, "Termine d'abord ton duel")
			return
		end
		local fin = MountService.surDescenteBapteme
		if v and v.mount and v.mount.bapteme and fin then
			fin(player)
		elseif v and v.mount then
			MountService.dismount(player)
		else
			report(player, MountService.mount(player))
		end
		Session.sync(player)
	end)
	-- §0.4 : décoller / atterrir (intention). Le serveur vérifie monture, vol permis, étourdissement.
	Guard.on("VolMonture", { { kind = "string", maxLen = 10 } } :: any, function(player, action: string)
		local v = Session.Volatile[player]
		if action == "atterrir" then
			player:SetAttribute("EnVol", nil)
		elseif action == "decoller" then
			if v and v.mount and player:GetAttribute("VolPermis") == true and os.clock() >= v.stunnedUntil then
				if not v.mount.bapteme and player:GetAttribute("EnVol") ~= true then
					Session.fact(player, "vol_libre") -- V253 suite : premier vrai vol (assistance)
				end
				player:SetAttribute("EnVol", true)
			else
				player:SetAttribute("EnVol", nil)
			end
		end
	end)
	EggService.Caught.Event:Connect(function(player: Player)
		MountService.dismount(player)
		Session.sync(player)
	end)
	BaseService.RolesChanged.Event:Connect(MountService.refresh)
	-- audit F10 : le premier dragon se monte dès sa naissance (avant : seulement après une reconnexion)
	Session.addFactListener(function(player: Player, event: string)
		if event == "egg_hatched" then
			MountService.publierDepart(player)
		end
	end)
	local function watch(player: Player)
		player.CharacterRemoving:Connect(function()
			MountService.dismount(player)
		end)
	end
	Players.PlayerAdded:Connect(watch)
	for _, p in Players:GetPlayers() do
		watch(p)
	end
	DataService.Loaded.Event:Connect(function(player: Player)
		task.wait(1)
		MountService.refresh(player)
	end)
	-- V253 suite : avant la sauvegarde finale, le dragon de départ monté retourne à son habitat
	DataService.Releasing.Event:Connect(function(player: Player)
		MountService.dismount(player)
	end)
end

return MountService
