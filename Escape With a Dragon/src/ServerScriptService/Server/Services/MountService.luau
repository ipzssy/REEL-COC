--!strict
-- Phase 7 : monture, selles et compagnons (serveur autoritaire).
-- Le serveur décide des rôles, des selles, de la vitesse et de la hauteur ; les modèles sont dessinés par chaque client
-- (Controllers/MountFx) à partir des attributs du joueur « Monture » et « Compagnons » (aucun modèle répliqué).
-- §0.4 (2026-12-16 nuit) : vrai vol. Le serveur publie les vitesses de vol permises (EggService.refreshFlight :
-- VolPermis, VolCroisiere, VolElan, VolMontee…) et l'état « EnVol » (intention du client validée ici) ; le client
-- pilote la physique de son personnage (Controllers/VolFx) ; MoveWatchService contrôle en 3D, sans sanction.
local Players = game:GetService("Players")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Catalog = require(Shared.Catalog)
local DragonRoles = require(Shared.Logic.DragonRoles)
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

local function refreshSpeed(player: Player)
	Session.refreshWalkSpeed(player)
	EggService.refreshCarrySpeed(player)
end

local function mountUid(profile: { [string]: any }): string?
	for uid, d in profile.dragons do
		if DragonRoles.roleOf(d) == "mount" then
			return uid
		end
	end
	return nil
end

-- Descend de la monture (sans effet si le joueur est à pied).
function MountService.dismount(player: Player)
	local v = Session.Volatile[player]
	if not v or not v.mount then
		return
	end
	v.mount = nil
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
	bapteme: boolean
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
	v.mount = { uid = uid, speed = speed, strength = strength, bapteme = if bapteme then true else nil }
	player:SetAttribute("Plane", nil) -- §0.4 : l'ancien plané (saut maintenu) est remplacé par le vrai vol
	player:SetAttribute("Monture", table.concat({ d.species, d.mutation, d.size, saddleId }, "|"))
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
	local uid = mountUid(profile)
	if not uid then
		return false, "Choisis d'abord une monture dans « Mes dragons »"
	end
	local d = profile.dragons[uid]
	local sp = Catalog.Dragons[d.species]
	local saddle = if profile.saddles[profile.saddle] then SADDLES[profile.saddle] else nil
	local ok, why = DragonRoles.canRide(sp.saddleCompatible, sp.archetype, saddle)
	if not ok or not saddle then
		return false, why
	end
	seat(player, uid, profile.saddle, saddle.speed, saddle.strength, false)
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
	return seat(player, uid, saddleId, 0, 0, true)
end

-- Branché par BaptemeService : la demande de descente (bouton Monture) pendant un baptême passe par lui.
MountService.surDescenteBapteme = nil :: ((Player) -> ())?

-- Compagnons visibles par tous : « espèce|mutation|taille;… » (même règle que le bonus).
local function publishCompanions(player: Player, profile: { [string]: any })
	local list = {}
	for uid, d in profile.dragons do
		if DragonRoles.roleOf(d) == "companion" then
			table.insert(list, uid .. "|" .. d.species .. "|" .. d.mutation .. "|" .. d.size)
		end
	end
	table.sort(list)
	local text = table.concat(list, ";")
	if player:GetAttribute("Compagnons") ~= text then
		player:SetAttribute("Compagnons", text)
	end
end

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
	elseif v.mount then
		local d = profile.dragons[v.mount.uid]
		local key = player:GetAttribute("Monture")
		if
			not d
			or DragonRoles.roleOf(d) ~= "mount"
			or key ~= table.concat({ d.species, d.mutation, d.size, profile.saddle }, "|")
		then
			MountService.dismount(player)
		end
	end
	publishCompanions(player, profile)
	refreshSpeed(player)
	Session.sync(player)
end

function MountService.setRole(player: Player, uid: string, role: string): (boolean, string?)
	local profile = Session.profile(player)
	local d = profile and profile.dragons[uid]
	if not profile or not d then
		return false, "Dragon introuvable"
	end
	if role == "mount" and not Catalog.Dragons[d.species].saddleCompatible then
		return false, "Ce dragon est trop petit ou trop léger pour être monté"
	end
	local ok, why = DragonRoles.setRole(profile.dragons, uid, role, GameConfig.Companions.Max)
	if ok then
		MountService.refresh(player)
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
	Guard.on("SetDragonRole", { uidArg, idArg } :: any, function(player, uid: string, role: string)
		report(player, MountService.setRole(player, uid, role))
	end)
	Guard.on("BuySaddle", { idArg } :: any, function(player, id: string)
		report(player, MountService.buySaddle(player, id))
	end)
	Guard.on("EquipSaddle", { idArg } :: any, function(player, id: string)
		report(player, MountService.equipSaddle(player, id))
	end)
	Guard.on("ToggleMount", {}, function(player)
		local v = Session.Volatile[player]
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
end

return MountService
