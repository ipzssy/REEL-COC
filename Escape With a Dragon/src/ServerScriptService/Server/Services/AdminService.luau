--!strict
-- Ultimate Admin Control, partie serveur (phase 9, lot 2). Règles : ADMIN_CONTROL.md, ADMIN_PERMISSIONS.md,
-- ADMIN_SECURITY.md, ADMIN_COMMANDS.md. Logique pure et table des commandes : Shared/Logic/AdminRules.
--
-- Sécurité :
-- - rôle lu ICI par UserId (Config/AdminRoles, jamais répliqué) ; un joueur sans rôle ne reçoit JAMAIS de réponse ;
-- - chaque requête passe par Guard.on (fréquence, types), puis AdminRules.can / validate / extraCheck ;
-- - aucune exécution de code : seules les commandes déclarées ont un gestionnaire ;
-- - confirmations par jeton à usage unique (30 s) ; journal de chaque action et de chaque refus ;
-- - copie de sauvegarde de la cible avant toute modification persistante ; restauration réservée au Propriétaire ;
-- - récompenses de TEST marquées et retirées avant l'enregistrement ; tout profil ayant reçu un don de l'Admin est
--   exclu des classements publics (`adminGranted`) ; les distributions officielles ne le sont pas ;
-- - anti-duplication : une distribution = un identifiant = un reçu dans la sauvegarde du joueur.
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local MessagingService = game:GetService("MessagingService")
local DataStoreService = game:GetService("DataStoreService")
local Stats = game:GetService("Stats")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local Catalog = require(Shared.Catalog)
local GameConfig = require(Shared.Config.GameConfig)
local AdminRules = require(Shared.Logic.AdminRules)
local WeightedRoll = require(Shared.Logic.WeightedRoll)
local GuardianHit = require(Shared.Logic.GuardianHit)
local Net = require(Shared.Net)
local AdminRoles = require(script.Parent.Parent.Config.AdminRoles)
local Guard = require(script.Parent.Guard)
local DataService = require(script.Parent.DataService)
local Session = require(script.Parent.Session)
local BaseService = require(script.Parent.BaseService)
local MutationService = require(script.Parent.MutationService)

local AdminService = {}

local JOURNAL_MAX = 500
local journal: { { [string]: any } } = {}
local pending: { [string]: { by: number, cmd: string, args: { [string]: any }, level: string, expires: number } } = {}
local distributionHistory: { [number]: { number } } = {}
local backups: { [number]: { { id: string, t: number, json: string } } } = {}
local sanctionsMem: { [number]: any } = {}
local refusals: { [number]: number } = {}
-- état « monde » réglé par l'Admin, lu par les autres services et le client (attributs répliqués)
AdminService.World = { cycle = "auto", meteo = "normale" }

local function store(name: string): DataStore?
	if not DataService.usingRealStore() then
		return nil -- Studio sans accès API : mémoire seulement
	end
	local ok, s = pcall(function()
		return DataStoreService:GetDataStore(name)
	end)
	return if ok then s else nil
end

local function isTestPlace(): boolean
	return RunService:IsStudio() or table.find(AdminRoles.TestPlaces, game.PlaceId) ~= nil
end

function AdminService.roleOf(userId: number): string?
	if userId == AdminRoles.Owner then
		return "Proprietaire"
	end
	return AdminRoles.Team[userId]
end

-- ===== Journal =====
local function log(by: Player?, role: string?, cmd: string, args: any, result: string, ok: boolean)
	local entry = {
		t = os.time(),
		by = if by then by.UserId else 0,
		name = if by then by.Name else "système",
		role = role or "",
		cmd = cmd,
		args = args,
		result = result,
		ok = ok,
		server = DataService.SERVER_ID,
	}
	table.insert(journal, 1, entry)
	if #journal > JOURNAL_MAX then
		table.remove(journal)
	end
	local s = store("EWAD_AdminJournal_v1")
	if s and role ~= nil then -- les refus anonymes restent en mémoire (pas d'écriture déclenchable par n'importe qui)
		task.spawn(function()
			pcall(function()
				(s :: DataStore):UpdateAsync(os.date("!%Y-%m-%d") :: string, function(old)
					local list = old or {}
					table.insert(list, 1, entry)
					while #list > 1000 do
						table.remove(list)
					end
					return list
				end)
			end)
		end)
	end
end

local function reply(player: Player, data: { [string]: any })
	Net.event("AdminReply"):FireClient(player, data)
end

-- ===== Copies de sauvegarde (avant modification persistante) =====
local function backup(target: Player): string?
	local profile = Session.profile(target)
	if not profile then
		return nil
	end
	local ok, json = pcall(HttpService.JSONEncode, HttpService, profile)
	if not ok then
		return nil
	end
	local id = `{os.time()}-{HttpService:GenerateGUID(false):sub(1, 8)}`
	local list = backups[target.UserId] or {}
	backups[target.UserId] = list
	table.insert(list, 1, { id = id, t = os.time(), json = json })
	while #list > 10 do
		table.remove(list)
	end
	local s = if DataService.isTrialKey(target) then nil else store("EWAD_AdminBackups_v1") -- jamais un profil d'essai
	if s then
		task.spawn(function()
			pcall(function()
				(s :: DataStore):SetAsync(`{target.UserId}_{id}`, json)
			end)
		end)
	end
	return id
end

-- ===== Outils =====
local function targetOf(admin: Player, args: { [string]: any }): Player?
	if args.cible then
		return Players:GetPlayerByUserId(args.cible)
	end
	return admin
end

local function markGrant(profile: { [string]: any }, persistent: boolean)
	-- tout don de l'Admin sort le profil des classements publics (anti-faussage), test ou non
	profile.adminGranted = true
	if not persistent then
		profile.adminTest = true
	end
end

local function setMoney(player: Player, profile: { [string]: any }, delta: number)
	profile.money = math.max(0, profile.money + delta)
	local ls = player:FindFirstChild("leaderstats")
	local arg = ls and ls:FindFirstChild("Argent")
	if arg and arg:IsA("NumberValue") then
		arg.Value = profile.money
	end
	Session.fact(player, "money_changed")
end

-- Rafraîchit tout ce que le joueur voit après une action de l'Admin : argent affiché, base (dragons posés),
-- vitesse de marche, état du client.
local function refresh(target: Player, profile: { [string]: any })
	setMoney(target, profile, 0)
	pcall(BaseService.refreshSlots, target)
	Session.refreshWalkSpeed(target)
	Session.sync(target)
end

local function eggContent(eggId: string, rarity: string, size: string, mutation: string): { [string]: any }?
	local egg = Catalog.Eggs[eggId]
	if not egg then
		return nil
	end
	local pool, fallback = {}, {}
	for _, d in Catalog.DragonList do
		if d.rarity == rarity then
			table.insert(fallback, { id = d.id, weight = 1 })
			if d.homeBiome == egg.biome then
				table.insert(pool, { id = d.id, weight = 1 })
			end
		end
	end
	local list = if #pool > 0 then pool else fallback
	if #list == 0 then
		return nil
	end
	local species = WeightedRoll.pick(list, math.random()) :: string
	return { eggId = eggId, rarity = rarity, size = size, species = species, mutation = mutation }
end

local function saddleExists(id: any): boolean
	for _, s in GameConfig.Saddles do
		if s.id == id then
			return true
		end
	end
	return false
end

local ctx: AdminRules.Ctx = {
	exists = function(kind: string, id: any): boolean
		if kind == "player" then
			return typeof(id) == "number" and Players:GetPlayerByUserId(id) ~= nil
		elseif kind == "dragon" then
			return Catalog.Dragons[id] ~= nil
		elseif kind == "lizard" then
			return Catalog.Lizards[id] ~= nil
		elseif kind == "egg" then
			return Catalog.Eggs[id] ~= nil
		elseif kind == "mutation" then
			return Catalog.Mutations[id] ~= nil
		elseif kind == "size" then
			return Catalog.Sizes[id] ~= nil
		elseif kind == "rarity" then
			return Catalog.Rarities[id] ~= nil
		elseif kind == "item" then
			return Catalog.MutationItems[id] ~= nil
		elseif kind == "saddle" then
			return saddleExists(id)
		end
		return false
	end,
}

-- ===== Sanctions =====
local function sanctionOf(userId: number): { [string]: any }?
	local s = store("EWAD_AdminSanctions_v1")
	if not s then
		return sanctionsMem[userId]
	end
	local ok, v = pcall(function()
		return (s :: DataStore):GetAsync(tostring(userId))
	end)
	return if ok then v else nil
end

local function setSanction(userId: number, value: { [string]: any }?)
	sanctionsMem[userId] = value
	local s = store("EWAD_AdminSanctions_v1")
	if s then
		pcall(function()
			if value then
				(s :: DataStore):SetAsync(tostring(userId), value)
			else
				(s :: DataStore):RemoveAsync(tostring(userId))
			end
		end)
	end
end

local function banned(userId: number): (boolean, string?)
	local v = sanctionOf(userId)
	if v and v.kind == "ban" and (v.untilTime == 0 or v.untilTime > os.time()) then
		return true, v.motif
	end
	return false, nil
end

-- ===== Distributions (anti-duplication par reçu) =====
local function applyDistribution(player: Player, d: { [string]: any }): boolean
	local profile = Session.profile(player)
	if not profile then
		return false
	end
	local key = AdminRules.receiptKey(d.id)
	if DataService.hasReceipt(profile, key) then
		return false
	end
	DataService.addReceipt(profile, key)
	if d.recompense == "argent" then
		setMoney(player, profile, d.valeur)
	elseif d.recompense == "fiole" and Catalog.MutationItems[d.objet] then
		MutationService.grantItem(profile, d.objet, d.valeur)
	end
	Session.notify(player, "Reward", d.message or "Cadeau de l'équipe du jeu !")
	Session.sync(player)
	return true
end

local function activeDistributions(): { { [string]: any } }
	local s = store("EWAD_AdminDistributions_v1")
	if not s then
		return AdminService.MemDistributions
	end
	local ok, v = pcall(function()
		return (s :: DataStore):GetAsync("actives")
	end)
	return if ok and typeof(v) == "table" then v else {}
end
AdminService.MemDistributions = {} :: { { [string]: any } }

local function publishDistribution(d: { [string]: any })
	local s = store("EWAD_AdminDistributions_v1")
	if not s then
		table.insert(AdminService.MemDistributions, d)
		return
	end
	pcall(function()
		(s :: DataStore):UpdateAsync("actives", function(old)
			local list = {}
			for _, x in (old or {}) :: { any } do
				if x.expires > os.time() then
					table.insert(list, x)
				end
			end
			table.insert(list, d)
			return list
		end)
	end)
end

-- ===== Gestionnaires des commandes déclarées =====
type Handler = (admin: Player, role: string, a: { [string]: any }) -> (boolean, any)
local H: { [string]: Handler } = {}

local function forTarget(admin: Player, a: { [string]: any }, fn: (Player, { [string]: any }) -> any): (boolean, any)
	local target = targetOf(admin, a)
	local profile = target and Session.profile(target)
	if not target or not profile then
		return false, "joueur introuvable"
	end
	local persistent = a.persistant == true
	if persistent then
		backup(target)
	end
	local r = fn(target, profile)
	markGrant(profile, persistent)
	refresh(target, profile)
	return true, r
end

-- Gardien de démonstration (places de test) : même hitbox et même modèle exclusif qu'en jeu, SANS logique de
-- poursuite (absent d'EggService) ; le client joue l'animation demandée (ou toutes à la suite). 3 au plus, 90 s.
local demos: { BasePart } = {}
local MOVING = { deplacement = true, poursuite = true, retour = true, cycle = true }
H["spawn.gardien"] = function(admin, _, a)
	local root = admin.Character and admin.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return false, "personnage absent"
	end
	local biome: number = a.biome
	local anim: string = a.animation or "cycle"
	local gc = GameConfig.Guardian
	local sx, sy, sz = GuardianHit.bodySize(biome, gc.BodyLength, gc.BodyLengthPerBiome)
	local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
	look = if look.Magnitude > 0.01 then look.Unit else Vector3.new(0, 0, -1)
	local ground = root.Position.Y - 3 -- hauteur approximative des pieds
	local at = Vector3.new(root.Position.X, ground + sy / 2, root.Position.Z) + look * (sz * 0.5 + 18)
	local body = Instance.new("Part")
	body.Name = "GardienDemo"
	body.Size = Vector3.new(sx, sy, sz)
	body.CFrame = CFrame.lookAt(at, Vector3.new(root.Position.X, at.Y, root.Position.Z))
	body.Anchored = true
	body.CanCollide = false
	body.CanQuery = false
	body.CanTouch = false
	body.Transparency = 1
	body:SetAttribute("Guardian", biome)
	body:SetAttribute("Demo", anim)
	CollectionService:AddTag(body, "Gardien")
	body.Parent = Workspace
	table.insert(demos, body)
	while #demos > 3 do
		local old = table.remove(demos, 1) :: BasePart
		old:Destroy()
	end
	local home = body.CFrame
	task.spawn(function()
		local t0 = os.clock()
		while body.Parent and os.clock() - t0 < 90 do
			if MOVING[anim] then
				-- CQ gardiens V3 : cercle de 26 studs, le gardien face à sa direction de marche (aucun glissement
				-- latéral) ; vitesse proche du jeu (poursuite ≈ 21 studs/s, marche ≈ 10)
				local w = (os.clock() - t0) * (if anim == "poursuite" then 0.8 else 0.4)
				local pos = home * Vector3.new(math.sin(w) * 26, 0, math.cos(w) * 26 - 26)
				local dir = home:VectorToWorldSpace(Vector3.new(math.cos(w), 0, -math.sin(w)))
				body.CFrame = CFrame.lookAt(pos, pos + dir)
			end
			task.wait(1 / 20)
		end
		body:Destroy()
	end)
	return true, `gardien du biome {biome} ({anim}) pendant 90 s`
end

H["spawn.dragon"] = function(admin, _, a)
	return forTarget(admin, a, function(cible, profile)
		local made = 0
		for _ = 1, a.quantite do
			local uid = BaseService.createDragon(
				profile,
				a.espece,
				a.taille,
				a.mutation,
				BaseService.perchoirReserve(cible) -- F316 : jamais dans l'habitat du dragon qu'il monte
			)
			if uid then
				profile.dragons[uid].level = a.niveau or 1
				profile.dragons[uid].adminTest = if a.persistant then nil else true
				made += 1
			end
		end
		Session.fact(cible, "dragon_recu")
		return `{made} × {a.espece}`
	end)
end

H["spawn.lezard"] = function(admin, _, a)
	return forTarget(admin, a, function(_target, profile)
		for _ = 1, a.quantite do
			local uid = DataService.newUid(profile)
			profile.lizards[uid] =
				{ species = a.espece, obtainedAt = os.time(), adminTest = if a.persistant then nil else true }
		end
		Session.discover(profile, "lizards", a.espece)
		return `{a.quantite} × {a.espece}`
	end)
end

H["spawn.oeuf"] = function(admin, _, a)
	return forTarget(admin, a, function(_target, profile)
		local made = 0
		for _ = 1, a.quantite do
			local c = eggContent(a.oeuf, a.rarete, a.taille, a.mutation)
			if c then
				local uid = DataService.newUid(profile)
				profile.eggs[uid] = {
					eggId = c.eggId,
					rarity = c.rarity,
					size = c.size,
					species = c.species,
					mutation = c.mutation,
					rarityHint = c.rarity,
					state = "inventory",
					adminTest = if a.persistant then nil else true,
				}
				made += 1
			end
		end
		return `{made} × {a.oeuf}`
	end)
end

H["donner.argent"] = function(admin, _, a)
	return forTarget(admin, a, function(target, profile)
		setMoney(target, profile, a.montant)
		if not a.persistant then
			local v = Session.Volatile[target] :: any
			if v then
				v.adminTestMoney = (v.adminTestMoney or 0) + a.montant
			end
		end
		return `{a.montant} pièces`
	end)
end

H["donner.fiole"] = function(admin, _, a)
	return forTarget(admin, a, function(target, profile)
		MutationService.grantItem(profile, a.objet, a.quantite)
		if not a.persistant then
			local v = Session.Volatile[target] :: any
			if v then
				v.adminTestItems = v.adminTestItems or {}
				v.adminTestItems[a.objet] = (v.adminTestItems[a.objet] or 0) + a.quantite
			end
		end
		return `{a.quantite} × {a.objet}`
	end)
end

H["donner.selle"] = function(admin, _, a)
	return forTarget(admin, a, function(target, profile)
		local had = profile.saddles[a.selle] == true
		profile.saddles[a.selle] = true
		if not a.persistant and not had then
			local v = Session.Volatile[target] :: any
			if v then
				v.adminTestSaddles = v.adminTestSaddles or {}
				v.adminTestSaddles[a.selle] = true
			end
		end
		return a.selle
	end)
end

H["distribution"] = function(admin, _, a)
	local hist = distributionHistory[admin.UserId] or {}
	distributionHistory[admin.UserId] = hist
	if not AdminRules.allowDistribution(hist, os.time()) then
		return false, "limite de distributions par heure atteinte"
	end
	table.insert(hist, os.time())
	local d = {
		id = HttpService:GenerateGUID(false),
		recompense = a.recompense,
		objet = a.objet,
		valeur = a.valeur,
		message = a.message,
		expires = os.time() + 7 * 24 * 3600,
	}
	local n = 0
	if a.portee == "joueur" then
		local p = Players:GetPlayerByUserId(a.cible)
		if p and applyDistribution(p, d) then
			n += 1
		end
	else
		for _, p in Players:GetPlayers() do
			if applyDistribution(p, d) then
				n += 1
			end
		end
		if a.portee == "tous" then
			-- joueurs hors ligne : appliquée à leur prochaine connexion (reçu = une seule fois)
			publishDistribution(d)
			pcall(function()
				MessagingService:PublishAsync("EWAD_AdminGlobal_v1", { kind = "distribution", d = d })
			end)
		end
	end
	return true, `distribution {d.id:sub(1, 8)} : {n} joueur(s) ici`
end

H["annonce"] = function(_admin, _, a)
	Session.notifyAll("Announce", a.texte)
	if a.portee == "tous" then
		pcall(function()
			MessagingService:PublishAsync("EWAD_AdminGlobal_v1", { kind = "annonce", texte = a.texte })
		end)
	end
	return true, "annonce envoyée"
end

H["monde.cycle"] = function(_admin, _, a)
	AdminService.World.cycle = a.phase
	game.ReplicatedStorage:SetAttribute("AdminCycle", a.phase)
	return true, `cycle : {a.phase}`
end

H["monde.meteo"] = function(_admin, _, a)
	AdminService.World.meteo = a.meteo
	game.ReplicatedStorage:SetAttribute("Meteo", a.meteo)
	return true, `météo : {a.meteo}`
end

H["monde.normal"] = function()
	AdminService.World.cycle = "auto"
	AdminService.World.meteo = "normale"
	game.ReplicatedStorage:SetAttribute("AdminCycle", "auto")
	game.ReplicatedStorage:SetAttribute("Meteo", "normale")
	return true, "monde rétabli"
end

H["joueurs.liste"] = function()
	local list = {}
	for _, p in Players:GetPlayers() do
		local v = Session.Volatile[p]
		local profile = Session.profile(p)
		table.insert(list, {
			userId = p.UserId,
			nom = p.Name,
			affichage = p.DisplayName,
			base = if v then v.baseIndex else 0,
			rebirths = if profile then profile.rebirths else 0,
			role = AdminService.roleOf(p.UserId),
		})
	end
	return true, list
end

local function count(t: any): number
	local n = 0
	for _ in t or {} do
		n += 1
	end
	return n
end

-- Inspection : seulement ce qui sert à l'assistance (progression), aucune donnée personnelle.
H["joueur.inspecter"] = function(_admin, _, a)
	local p = Players:GetPlayerByUserId(a.cible)
	local profile = p and Session.profile(p)
	if not p or not profile then
		return false, "joueur introuvable"
	end
	return true,
		{
			nom = p.Name,
			argent = profile.money,
			rebirths = profile.rebirths,
			dragons = count(profile.dragons),
			lezards = count(profile.lizards),
			oeufs = count(profile.eggs),
			tutoriel = profile.tutorial and profile.tutorial.step or nil,
			tempsDeJeu = profile.playtimeSeconds,
			testAdmin = profile.adminTest == true,
		}
end

local function rootOf(p: Player): BasePart?
	local c = p.Character
	return c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
end

H["joueur.teleporter"] = function(admin, _, a)
	local p = Players:GetPlayerByUserId(a.cible)
	local from, to = rootOf(admin), p and rootOf(p)
	if not from or not to then
		return false, "personnage introuvable"
	end
	from.CFrame = to.CFrame * CFrame.new(0, 0, 6)
	return true, `téléporté vers {(p :: Player).Name}`
end

H["joueur.retour"] = function(_admin, _, a)
	local p = Players:GetPlayerByUserId(a.cible)
	local v = p and Session.Volatile[p]
	local r = p and rootOf(p)
	local base = v and workspace:FindFirstChild("Monde") and workspace.Monde:FindFirstChild(`Base{v.baseIndex}`)
	if not r or not base then
		return false, "base introuvable"
	end
	local spawnPart = base:FindFirstChild("Spawn", true) :: BasePart?
	local at = if spawnPart then spawnPart.Position else (base :: Model):GetPivot().Position
	r.CFrame = CFrame.new(at + Vector3.new(0, 5, 0))
	return true, `{(p :: Player).Name} renvoyé à sa base`
end

H["sanction.avertir"] = function(_admin, _, a)
	local p = Players:GetPlayerByUserId(a.cible)
	if not p then
		return false, "joueur introuvable"
	end
	Session.notify(p, "Warning", `Avertissement de l'équipe : {a.motif}`)
	return true, "averti"
end

H["sanction.exclure"] = function(admin, _, a)
	local p = Players:GetPlayerByUserId(a.cible)
	if not p then
		return false, "joueur introuvable"
	end
	if AdminService.roleOf(p.UserId) == "Proprietaire" or p == admin then
		return false, "impossible sur ce compte"
	end
	p:Kick(`Exclu par l'équipe : {a.motif}`)
	return true, "exclu"
end

H["sanction.bannir"] = function(admin, _, a)
	local p = Players:GetPlayerByUserId(a.cible)
	if a.cible == AdminRoles.Owner or a.cible == admin.UserId then
		return false, "impossible sur ce compte"
	end
	setSanction(a.cible, {
		kind = "ban",
		motif = a.motif,
		by = admin.UserId,
		t = os.time(),
		untilTime = if a.heures == 0 then 0 else os.time() + a.heures * 3600,
	})
	if p then
		p:Kick(`Banni par l'équipe : {a.motif}`)
	end
	return true, if a.heures == 0 then "banni (permanent)" else `banni {a.heures} h`
end

H["sanction.annuler"] = function(_admin, _, a)
	setSanction(a.userId, nil)
	return true, "sanction annulée"
end

H["journal.lire"] = function(_admin, _, a)
	local n = math.min(a.nombre or 50, #journal)
	return true, table.move(journal, 1, n, 1, {})
end

H["serveur.etat"] = function()
	return true,
		{
			serveur = DataService.SERVER_ID,
			joueurs = #Players:GetPlayers(),
			maxJoueurs = Players.MaxPlayers,
			memoireMo = math.floor(Stats:GetTotalMemoryUsageMb()),
			battementServeur = math.floor(workspace:GetRealPhysicsFPS()),
			dureeSecondes = math.floor(workspace.DistributedGameTime),
			placeDeTest = isTestPlace(),
			sauvegardeReelle = DataService.usingRealStore(),
		}
end

H["stats.jeu"] = function()
	local dragons, lizards, eggs, money = 0, 0, 0, 0
	for _, p in Players:GetPlayers() do
		local profile = Session.profile(p)
		if profile then
			dragons += count(profile.dragons)
			lizards += count(profile.lizards)
			eggs += count(profile.eggs)
			money += profile.money
		end
	end
	return true, { joueurs = #Players:GetPlayers(), dragons = dragons, lezards = lizards, oeufs = eggs, argent = money }
end

H["sauvegarde.inspecter"] = function(_admin, _, a)
	local p = Players:GetPlayerByUserId(a.cible)
	if not p then
		return false, "joueur introuvable"
	end
	local list = {}
	for _, b in (backups[p.UserId] or {}) :: { { id: string, t: number, json: string } } do
		table.insert(list, { id = b.id, t = b.t, taille = #b.json })
	end
	return true, { copies = list, cle = if DataService.usingRealStore() then "réelle" else "mémoire Studio" }
end

H["sauvegarde.restaurer"] = function(_admin, _, a)
	local p = Players:GetPlayerByUserId(a.cible)
	local profile = p and Session.profile(p)
	if not p or not profile then
		return false, "joueur introuvable"
	end
	local found
	for _, b in (backups[p.UserId] or {}) :: { { id: string, t: number, json: string } } do
		if b.id == a.copie then
			found = b
		end
	end
	if not found then
		return false, "copie introuvable"
	end
	local ok, data = pcall(HttpService.JSONDecode, HttpService, found.json)
	if not ok or typeof(data) ~= "table" then
		return false, "copie illisible"
	end
	backup(p) -- l'état actuel reste récupérable
	for k in profile do
		profile[k] = nil
	end
	for k, v in data do
		profile[k] = v
	end
	refresh(p, profile)
	return true, `copie {a.copie} restaurée`
end

H["roles.lister"] = function()
	local list = { { userId = AdminRoles.Owner, role = "Proprietaire" } }
	for id, r in AdminRoles.Team do
		table.insert(list, { userId = id, role = r })
	end
	return true, list
end

H["test.vitesse"] = function(admin, _, a)
	local v = Session.Volatile[admin] :: any
	if v then
		v.adminSpeed = a.valeur
	end
	Session.refreshWalkSpeed(admin)
	return true, `vitesse de test {a.valeur}`
end

H["test.immunite"] = function(admin, _, a)
	admin:SetAttribute("AdminImmunite", a.actif)
	return true, if a.actif then "immunité active" else "immunité coupée"
end

-- Profils de test : seulement sur une sauvegarde d'ESSAI (jamais la sauvegarde réelle « P_<UserId> »).
local PROFILS = {
	debutant = { money = 500, upgrades = {} },
	intermediaire = { money = 250_000, upgrades = { Speed = 10, Strength = 18, LizardSlots = 3 } },
	avance = { money = 50_000_000, upgrades = { Speed = 26, Strength = 45, LizardSlots = 7 }, rebirths = 5 },
}
H["test.profil"] = function(admin, _, a)
	local profile = Session.profile(admin)
	if not profile or not DataService.isTrialKey(admin) then
		return false, "réservé aux sauvegardes d'essai (ESSAI_*)"
	end
	local preset = PROFILS[a.profil]
	local v = Session.Volatile[admin] :: any
	if v then
		v.adminTestMoney = nil -- l'argent est remplacé : rien à retirer ensuite
	end
	profile.money = preset.money
	profile.upgrades = table.clone(preset.upgrades)
	profile.rebirths = (preset :: any).rebirths or 0
	markGrant(profile, true)
	refresh(admin, profile)
	return true, `profil {a.profil} appliqué`
end

H["tournage.hud"] = function(admin, _, a)
	admin:SetAttribute("Tournage", a.actif)
	return true, if a.actif then "HUD masqué" else "HUD affiché"
end

H["prefs.enregistrer"] = function(admin, _, a)
	local profile = Session.profile(admin)
	local ok, raw = pcall(HttpService.JSONDecode, HttpService, a.donnees)
	local prefs = ok and AdminRules.cleanPrefs(raw)
	if not profile or not prefs then
		return false, "préférences invalides"
	end
	profile.adminPrefs = prefs
	return true, prefs
end

AdminService.Handlers = H

-- ===== Retrait des récompenses de test avant l'enregistrement =====
local function stripTest(player: Player, profile: { [string]: any })
	if not profile.adminTest then
		return
	end
	for _, kind in { "dragons", "lizards", "eggs" } do
		for uid, x in profile[kind] or {} do
			if typeof(x) == "table" and x.adminTest then
				profile[kind][uid] = nil
			end
		end
	end
	local v = Session.Volatile[player] :: any
	if v then
		if v.adminTestMoney then
			profile.money = math.max(0, profile.money - v.adminTestMoney)
		end
		for id, n in v.adminTestItems or {} do
			profile.items[id] = math.max(0, (profile.items[id] or 0) - n)
		end
		for id in v.adminTestSaddles or {} do
			profile.saddles[id] = nil
			if profile.saddle == id then
				profile.saddle = ""
			end
		end
	end
	profile.adminTest = nil
end
AdminService.stripTest = stripTest

-- ===== Traitement d'une requête =====
function AdminService.handle(player: Player, cmd: string, args: any, token: string?)
	local role = AdminService.roleOf(player.UserId)
	if not role then
		-- joueur ordinaire : aucune réponse (ne révèle rien), refus journalisé en mémoire, compté
		refusals[player.UserId] = (refusals[player.UserId] or 0) + 1
		if refusals[player.UserId] <= 5 then
			log(player, nil, tostring(cmd):sub(1, 40), nil, "refus : aucun rôle", false)
		end
		return
	end
	-- confirmation d'une demande en attente
	if token ~= nil then
		local p = pending[token]
		pending[token] = nil
		if not p or p.by ~= player.UserId or p.expires < os.clock() or p.cmd ~= cmd then
			reply(player, { kind = "result", cmd = cmd, ok = false, message = "confirmation expirée ou invalide" })
			return
		end
		args = p.args
	end
	local allowed, why = AdminRules.can(role, cmd, isTestPlace())
	if not allowed then
		log(player, role, cmd, nil, `refus : {why}`, false)
		reply(player, { kind = "result", cmd = cmd, ok = false, message = why })
		return
	end
	local valid, clean = AdminRules.validate(cmd, args, ctx)
	if not valid then
		log(player, role, cmd, nil, `refus : {clean}`, false)
		reply(player, { kind = "result", cmd = cmd, ok = false, message = clean })
		return
	end
	local okExtra, whyExtra = AdminRules.extraCheck(cmd, clean, role)
	if not okExtra then
		log(player, role, cmd, clean, `refus : {whyExtra}`, false)
		reply(player, { kind = "result", cmd = cmd, ok = false, message = whyExtra })
		return
	end
	if
		cmd == "distribution" and not AdminRules.allowDistribution(distributionHistory[player.UserId] or {}, os.time())
	then
		reply(
			player,
			{ kind = "result", cmd = cmd, ok = false, message = "limite de distributions par heure atteinte" }
		)
		return
	end
	local level = AdminRules.confirmLevel(cmd, clean)
	if token == nil and level ~= "none" then
		local t = HttpService:GenerateGUID(false)
		pending[t] = {
			by = player.UserId,
			cmd = cmd,
			args = clean,
			level = level,
			expires = os.clock() + AdminRules.Limits.ConfirmSeconds,
		}
		reply(player, { kind = "confirm", cmd = cmd, args = clean, level = level, token = t })
		return
	end
	local handler = H[cmd]
	if not handler then
		reply(player, { kind = "result", cmd = cmd, ok = false, message = "module pas encore intégré" })
		return
	end
	local okRun, ok, result = pcall(handler, player, role, clean)
	if not okRun then
		log(player, role, cmd, clean, "erreur interne", false)
		warn(`[AdminService] {cmd} : {ok}`)
		reply(player, { kind = "result", cmd = cmd, ok = false, message = "erreur interne (journalisée)" })
		return
	end
	log(player, role, cmd, clean, if typeof(result) == "string" then result else "ok", ok)
	reply(player, { kind = "result", cmd = cmd, ok = ok, data = result })
end

-- Commandes enregistrées par les autres modules intégrés plus tard (saisons, Chute Céleste, gardiens...).
function AdminService.register(cmd: string, handler: Handler)
	assert(AdminRules.Commands[cmd], `commande non déclarée : {cmd}`)
	H[cmd] = handler
end

function AdminService.start()
	DataService.Releasing.Event:Connect(stripTest)
	DataService.Loaded.Event:Connect(function(player: Player, _profile)
		task.spawn(function()
			for _, d in activeDistributions() do
				if d.expires > os.time() then
					applyDistribution(player, d)
				end
			end
		end)
	end)
	Players.PlayerAdded:Connect(function(player)
		local isBanned, motif = banned(player.UserId)
		if isBanned then
			player:Kick(`Accès suspendu : {motif or ""}`)
		end
	end)
	-- Préparation phase 2 : l'abonnement est lancé à part (task.spawn). Hors place publiée (fichier .rbxl local,
	-- PlaceId 0) SubscribeAsync ne rend jamais la main : appelé directement, il bloquait tout le démarrage du serveur.
	task.spawn(pcall, function()
		MessagingService:SubscribeAsync("EWAD_AdminGlobal_v1", function(msg)
			local m = msg.Data
			if typeof(m) ~= "table" then
				return
			end
			if m.kind == "annonce" and typeof(m.texte) == "string" then
				Session.notifyAll("Announce", m.texte:sub(1, 140))
			elseif m.kind == "distribution" and typeof(m.d) == "table" then
				for _, p in Players:GetPlayers() do
					applyDistribution(p, m.d)
				end
			end
		end)
	end)
	Guard.on("AdminHello", {}, function(player)
		local role = AdminService.roleOf(player.UserId)
		if not role then
			return -- aucune réponse : l'interface d'administration n'est jamais envoyée à un joueur ordinaire
		end
		player:SetAttribute("AdminRole", role)
		local profile = Session.profile(player)
		reply(player, {
			kind = "hello",
			role = role,
			testPlace = isTestPlace(),
			server = DataService.SERVER_ID,
			prefs = profile and profile.adminPrefs or nil,
		})
	end, { Count = 2, Window = 5 })
	Guard.on("AdminRequest", {
		{ kind = "string", maxLen = 40 },
		{ kind = "table" },
		{ kind = "string", maxLen = 40, optional = true },
	}, AdminService.handle, { Count = 8, Window = 2 })
end

return AdminService
