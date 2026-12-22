--!strict
-- Sauvegarde fiable avec VERROU DE SESSION (anti-duplication entre serveurs).
-- - Chargement/sauvegarde exclusivement via UpdateAsync.
-- - Le verrou {jobId, time} est rafraîchi à chaque autosave (60 s) ; un verrou de plus de 3 min (3 autosaves
--   manquées) est considéré mort : reprise automatique après une fermeture inattendue d'un serveur.
-- - Identifiant de serveur unique même en Studio (game.JobId y est vide : deux serveurs Studio se confondaient).
-- - Verrou perdu pendant la partie -> le joueur est déconnecté sans écrire (jamais deux serveurs actifs).
-- - Sauvegarde finale réessayée 3 fois en cas d'erreur DataStore.
-- - Les reçus d'achat sont mémorisés dans le profil (traitement idempotent, voir PurchaseService).
-- - En Studio sans accès API, repli en mémoire (signalé dans la sortie). La mémoire stocke du JSON (même
--   sérialisation qu'un DataStore) et peut être ensemencée par ServerStorage.StudioSaves (StringValue « P_<id> »)
--   pour tester une vraie déconnexion -> arrêt du serveur -> nouveau serveur -> reconnexion (CQ phase 6).

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local AdminRoles = require(script.Parent.Parent.Config.AdminRoles)
local GameConfig = require(game.ReplicatedStorage.Shared.Config.GameConfig)
local RollSocles = require(game.ReplicatedStorage.Shared.Logic.RollSocles)
local ProfileSchema = require(game.ReplicatedStorage.Shared.Logic.ProfileSchema)
local Economy = require(game.ReplicatedStorage.Shared.Logic.Economy)
local AreneProgression = require(game.ReplicatedStorage.Shared.Logic.AreneProgression)
local AreneConfig = require(game.ReplicatedStorage.Shared.Config.Arene)

-- Bases compactes (2026-12-17) : réglages de la migration v2 -> v3 (emplacements au-delà du plafond).
local SLOTS_CTX: ProfileSchema.SlotsContext = {
	maxSlots = GameConfig.Base.MaxProductionSlots,
	startSlots = GameConfig.Base.StartingProductionSlots,
	refund = GameConfig.Base.RembourserEmplacementsRetires == true,
}
-- Prix ACTUEL du n-ième emplacement : rendu si le plafond baisse encore plus tard (8 -> 6), après la migration v3.
local function prixActuel(profile: any): ((n: number) -> number)?
	if not SLOTS_CTX.refund then
		return nil
	end
	local b = GameConfig.Base
	return function(n: number): number
		return Economy.slotPrice(
			n,
			b.StartingProductionSlots,
			b.SlotBasePrice,
			b.SlotPriceGrowth,
			tonumber(profile.rebirths) or 0,
			b.SlotRebirthPriceIncrease
		)
	end
end

-- Refonte V2 (phase 1) : schéma versionné. Les sauvegardes v1 sont migrées au chargement (ProfileSchema.migrate,
-- sans aucune suppression) ; une sauvegarde d'une version FUTURE est chargée en lecture seule et jamais réécrite.
local SCHEMA = ProfileSchema.CURRENT
local STORE_NAME = "EWAD_Profiles_v1"
local AUTOSAVE_SECONDS = 60
local LOCK_STALE_SECONDS = 180 -- PROVISOIRE (DataStore réel, CQ phase 6) : 3 autosaves manquées
local LOAD_RETRIES = 6 -- erreurs DataStore (le cas « verrouillé » attend la mort du verrou, voir load)
local RELEASE_RETRIES = 3
-- Identifiant de CE serveur : JobId en jeu publié, GUID en Studio (JobId vide).
local SERVER_ID = if game.JobId ~= "" then game.JobId else "studio-" .. HttpService:GenerateGUID(false)

export type Profile = { [string]: any }

local DataService = {}
DataService.Profiles = {} :: { [Player]: Profile }
-- Signal minimal qui transmet la RÉFÉRENCE du profil. Un BindableEvent copierait la table : les modifications
-- faites par les abonnés (dragon de départ, gains hors ligne...) étaient perdues (bug vu en Studio le 2026-12-09).
type Signal = {
	Event: { Connect: (any, (Player, Profile) -> ()) -> () },
	Fire: (any, Player, Profile) -> (),
}
local function newSignal(): Signal
	local callbacks: { (Player, Profile) -> () } = {}
	return {
		Event = {
			Connect = function(_, fn: (Player, Profile) -> ())
				table.insert(callbacks, fn)
			end,
		},
		Fire = function(_, player: Player, profile: Profile)
			for _, fn in callbacks do
				task.spawn(fn, player, profile)
			end
		end,
	}
end

DataService.Loaded = newSignal() -- (player, profile)
DataService.Releasing = newSignal() -- (player, profile) juste avant sauvegarde finale
-- Absence pas encore créditée (OfflineService) : les sauvegardes gardent l'heure du dernier départ (audit F107).
DataService.absenceATraiter = {} :: { [Player]: boolean }
-- Vrai dès que le serveur se ferme : les départs qui suivent ne sont pas des abandons (audit F109).
DataService.fermeture = false

-- Comptes dont la sauvegarde finale est en cours sur CE serveur. Sans cette attente, un joueur qui revient aussitôt
-- relirait l'ancienne sauvegarde (même serveur, donc même verrou) et perdrait ses dernières actions (CQ phase 7).
local releasing: { [number]: boolean } = {}
-- Joueurs dont la sauvegarde vient d'une version plus récente du jeu : aucune écriture de données (seul le verrou
-- de session est libéré au départ), pour ne jamais perdre des champs que ce serveur ne connaît pas.
local readOnly: { [number]: boolean? } = {}
DataService.readOnly = readOnly

local store: DataStore? = nil
local memoryStore: { [string]: string } = {} -- clé -> JSON
-- Studio uniquement (StudioTestHook) : injection de pannes pour tester la gestion d'erreur.
DataService.debug = { failWrites = 0, frozen = false }
DataService.SERVER_ID = SERVER_ID
DataService.LOCK_STALE_SECONDS = LOCK_STALE_SECONDS

local function template(): Profile
	local t: Profile = {
		schema = SCHEMA,
		money = 0,
		totalEarned = 0,
		orbsSold = 0,
		orbsHarvested = 0,
		rebirths = 0,
		productionSlots = GameConfig.Base.StartingProductionSlots,
		upgrades = {},
		items = {}, -- phase 7 : fioles de mutation (id -> quantité)
		saddles = {}, -- phase 7 : selles possédées (id -> true)
		saddle = "", -- selle équipée
		dragons = {},
		lizards = {}, -- phase 9 : role = "explorer" (absent = récolteur), level = niveau d'explorateur
		explorerSlots = 0, -- phase 9 : emplacements d'explorateur achetés (pièces)
		training = { level = 0, progress = 0, unlocked = 0 }, -- phase 9 : entraînement de vitesse
		eggs = {},
		nextUid = 1,
		rollSlots = {},
		tutoRollGaranti = false, -- CQ V10 : premier Roll du tutoriel garanti Commun déjà utilisé
		backpack = 0,
		backpackValue = 0,
		collector = 0,
		collectorValue = 0,
		index = { dragons = {}, lizards = {}, mutations = {}, sizes = {}, eggs = {}, fusions = {} },
		lastSeen = 0,
		createdAt = os.time(),
		playtimeSeconds = 0,
		playtimeClaimed = {},
		daily = { streakIndex = 0, lastClaimDay = -1 },
		-- tutorial : état créé par TutorialService (phase 8), absent des anciennes sauvegardes
		settings = {},
		receipts = {},
		receiptOrder = {},
		stats = { eggsStolen = 0, guardianEscapes = 0, robuxSpentBuckets = 0 },
		seasonXp = 0,
		-- Arène (finalisation) : bloc ajouté aux anciennes sauvegardes par reconcile (clé absente = valeurs par défaut),
		-- complété champ par champ par ArenaService (AreneProgression.normaliser). Aucun changement de version.
		arena = AreneProgression.defauts(AreneConfig),
	}
	for k, v in ProfileSchema.defaultsV2() do -- structures v2 (combat, favoris, médailles, assistance...)
		t[k] = v
	end
	return t
end

local function reconcile(data: Profile)
	local t = template()
	for k, v in t do
		if data[k] == nil then
			data[k] = v
		end
	end
	-- 2026-12-18 nuit : Roll sur socles. Les anciens tirages gratuits non adoptés n'ont rien coûté : effacés.
	-- Les niveaux « RollSlots » (anciens emplacements) deviennent des socles tels quels (plafond 5, déjà la limite).
	data.rollSlots = RollSocles.migrerResultats(data.rollSlots)
	for kind, v in t.index do -- catégories d'Index ajoutées après coup (ex. fusions, phase 7)
		if data.index[kind] == nil then
			data.index[kind] = v
		end
	end
	if ProfileSchema.versionOf(data) <= SCHEMA then
		data.schema = SCHEMA
	end
end

function DataService.newUid(profile: Profile): string
	local uid = tostring(profile.nextUid)
	profile.nextUid += 1
	return uid
end

local function ouvrirStore(): boolean
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(STORE_NAME)
	end)
	if ok then
		store = result
	end
	return ok
end

local function update(key: string, fn: (any) -> any): (boolean, any)
	if RunService:IsStudio() and DataService.debug.failWrites > 0 then
		DataService.debug.failWrites -= 1
		return false, "panne DataStore simulée (test Studio)"
	end
	if not store and not RunService:IsStudio() then
		-- Audit C2 : en jeu, la mémoire ne remplace JAMAIS le DataStore. Le joueur recevait un profil vide, puis perdait
		-- toute sa partie. On réessaie ; sans succès, l'erreur remonte et le chargement est refusé avec un message clair.
		if not ouvrirStore() then
			return false, "DataStore indisponible"
		end
	end
	if not store then
		local raw = memoryStore[key]
		local nextValue = fn(if raw then HttpService:JSONDecode(raw) else nil)
		if nextValue ~= nil then
			memoryStore[key] = HttpService:JSONEncode(nextValue)
		end
		local saved = memoryStore[key]
		return true, if saved then HttpService:JSONDecode(saved) else nil
	end
	local s = store :: DataStore
	return pcall(function()
		return s:UpdateAsync(key, fn)
	end)
end

-- Studio uniquement : ServerStorage:SetAttribute("ProfilVierge", "nom") avant de lancer le test utilise une sauvegarde
-- à part (joueur tout neuf la première fois). La vraie sauvegarde du testeur n'est ni lue ni écrite.
-- 2026-12-18 nuit (isolement STRICT demandé par le propriétaire après un accès accidentel) : dans Studio, SANS
-- ProfilVierge, on prend un profil d'essai par défaut (« ESSAI_studio_… »), jamais « P_<UserId> ». La vraie
-- sauvegarde n'est utilisable dans Studio que si le propriétaire pose lui-même ServerStorage « ProfilReelStudio » = true.
-- La clé est figée au premier appel pour toute la session du joueur (un changement d'attribut en cours de partie ne
-- fait jamais écrire ailleurs).
local clesFigees: { [Player]: string } = {}
local function keyFor(player: Player): string
	local deja = clesFigees[player]
	if deja then
		return deja
	end
	local cle = "P_" .. player.UserId
	if RunService:IsStudio() then
		local ss = game:GetService("ServerStorage")
		local essai = ss:GetAttribute("ProfilVierge")
		if typeof(essai) == "string" and essai ~= "" then
			cle = "ESSAI_" .. essai .. "_" .. player.UserId
		elseif ss:GetAttribute("ProfilReelStudio") ~= true then
			cle = "ESSAI_studio_" .. player.UserId
			warn(
				"[DataService] Studio : profil d'essai par défaut ("
					.. cle
					.. "), la vraie sauvegarde n'est pas touchée"
			)
		end
	elseif table.find(AdminRoles.TestPlaces, game.PlaceId) then
		-- V324 corrections (demande du propriétaire : refaire l'introduction depuis Roblox sans effacer sa sauvegarde) :
		-- PLACE PRIVÉE DE TEST UNIQUEMENT (jamais la place principale) : ServerStorage « ProfilEssaiEnLigne » = "nom"
		-- donne à chaque joueur un profil d'essai séparé (« ESSAI_nom_<UserId> », tout neuf la première fois).
		-- La vraie sauvegarde « P_<UserId> » n'est ni lue ni écrite. Retirer l'attribut = retour à la vraie sauvegarde.
		local essai = game:GetService("ServerStorage"):GetAttribute("ProfilEssaiEnLigne")
		if typeof(essai) == "string" and essai ~= "" then
			cle = "ESSAI_" .. essai .. "_" .. player.UserId
		end
	end
	clesFigees[player] = cle
	return cle
end
game:GetService("Players").PlayerRemoving:Connect(function(p)
	task.delay(30, function() -- après la dernière sauvegarde de départ
		if not p.Parent then
			clesFigees[p] = nil
		end
	end)
end)

-- Studio uniquement (tests de sauvegarde, CQ phase 6) : absence DÉCLARÉE, posée avant le lancement par
-- ServerStorage:SetAttribute("StudioAbsenceSeconds", n) (+ « StudioEggRemainingSeconds » : temps d'incubation qui
-- restait aux œufs au moment de la déconnexion). Appliquée une seule fois par serveur, signalée dans la sortie.
local function studioDeclareAbsence(data: Profile)
	local ss = game:GetService("ServerStorage")
	local absence = ss:GetAttribute("StudioAbsenceSeconds")
	if not RunService:IsStudio() or typeof(absence) ~= "number" then
		return
	end
	ss:SetAttribute("StudioAbsenceSeconds", nil)
	data.lastSeen = (data.lastSeen or os.time()) - absence
	local remaining = ss:GetAttribute("StudioEggRemainingSeconds")
	if typeof(remaining) == "number" then
		for _, egg in data.eggs do
			if egg.state == "incubating" then
				egg.startedAt = data.lastSeen - 60
				egg.readyAt = data.lastSeen + remaining
			end
		end
	end
	warn(("[DataService] Studio : absence déclarée de %d s appliquée (test)"):format(absence))
end

-- Profil chargé, ou nil et (parfois) le message à montrer au joueur dont le chargement est refusé.
function DataService.load(player: Player): (Profile?, string?)
	local key = keyFor(player)
	local errors = 0
	local t0 = os.clock()
	while releasing[player.UserId] and player.Parent do
		task.wait(0.1)
	end
	while player.Parent do
		local lockedByOther, future = false, false
		local ok, result = update(key, function(stored)
			stored = stored or { data = template(), lock = nil }
			-- audit F110 : sauvegarde écrite par une version plus récente du jeu. On la refuse AVANT de poser le verrou :
			-- le joueur passait toute sa partie sur cet ancien serveur sans que rien ne soit enregistré, ni annoncé.
			if ProfileSchema.versionOf(stored.data) > SCHEMA then
				future = true
				return nil
			end
			local lock = stored.lock
			if lock and lock.jobId ~= SERVER_ID and os.time() - lock.time < LOCK_STALE_SECONDS then
				lockedByOther = true
				return nil -- annule l'écriture
			end
			stored.lock = { jobId = SERVER_ID, time = os.time() }
			return stored
		end)
		if future then
			warn("[DataService] sauvegarde de version plus récente : chargement refusé", player.UserId)
			return nil,
				"Ce serveur utilise une ancienne version du jeu. Rejoins une nouvelle partie : ta progression est intacte."
		end
		if ok and result and not lockedByOther then
			local data = result.data
			local report = ProfileSchema.migrate(data, SLOTS_CTX)
			readOnly[player.UserId] = if report.future then true else nil
			if report.future then
				warn(
					"[DataService] sauvegarde de version future",
					report.from,
					"> ",
					SCHEMA,
					": lecture seule",
					player.UserId
				)
			elseif #report.applied > 0 then
				print(
					"[DataService] migration",
					report.from,
					"->",
					report.to,
					player.UserId,
					table.concat(report.applied, " | ")
				)
			end
			reconcile(data)
			if not report.future then
				-- Plafond d'emplacements à chaque chargement (idempotent) : aucun dragon supprimé, ceux posés au-delà
				-- reviennent dans l'inventaire.
				local rs = ProfileSchema.clampSlots(data, SLOTS_CTX.maxSlots, SLOTS_CTX.startSlots, prixActuel(data))
				if rs.removedSlots > 0 or rs.freedDragons > 0 then
					print(
						"[DataService] emplacements ramenés au plafond",
						player.UserId,
						rs.removedSlots,
						rs.freedDragons,
						rs.refund
					)
				end
				local issues = ProfileSchema.check(data, true)
				if #issues > 0 then
					warn(
						"[DataService] incohérences corrigées sans perte",
						player.UserId,
						table.concat(issues, " | ")
					)
				end
			end
			studioDeclareAbsence(data)
			return data
		end
		if lockedByOther then
			-- Un autre serveur tient la sauvegarde : on attend qu'il la libère (départ normal : quelques secondes)
			-- ou que son verrou meure (fermeture inattendue : au plus LOCK_STALE_SECONDS).
			if os.clock() - t0 > LOCK_STALE_SECONDS + 20 then
				return nil
			end
			task.wait(5)
		else
			errors += 1
			warn("[DataService] erreur de chargement", errors, "/", LOAD_RETRIES, player.UserId, result)
			if errors >= LOAD_RETRIES then
				return nil
			end
			task.wait(2 ^ errors * 0.5)
		end
	end
	return nil
end

function DataService.save(player: Player, release: boolean): boolean
	local profile = DataService.Profiles[player]
	if not profile then
		return false
	end
	if DataService.debug.frozen then
		return false -- Studio : serveur « planté », plus aucune écriture (test de fermeture inattendue)
	end
	if readOnly[player.UserId] then
		-- Version future : on ne réécrit jamais les données, on libère seulement notre verrou au départ.
		if release then
			update(keyFor(player), function(stored)
				if stored and stored.lock and stored.lock.jobId == SERVER_ID then
					stored.lock = nil
					return stored
				end
				return nil
			end)
			readOnly[player.UserId] = nil
		end
		return true
	end
	if not DataService.absenceATraiter[player] then
		profile.lastSeen = os.time()
	end
	local attempts = if release then RELEASE_RETRIES else 1
	for attempt = 1, attempts do
		local lockLost = false
		local ok, err = update(keyFor(player), function(stored)
			if stored and stored.lock and stored.lock.jobId ~= SERVER_ID then
				lockLost = true
				return nil -- un autre serveur a pris la main : ne jamais écraser
			end
			if not release and (releasing[player.UserId] or DataService.Profiles[player] ~= profile) then
				return nil -- départ entre-temps : une sauvegarde périodique en retard reposerait le verrou
			end
			return { data = profile, lock = if release then nil else { jobId = SERVER_ID, time = os.time() } }
		end)
		if lockLost then
			-- L'écriture est refusée et signalée comme échec. Ce serveur n'est plus propriétaire : on arrête la
			-- partie ici plutôt que de laisser le joueur progresser dans une copie qui ne sera jamais sauvée.
			warn("[DataService] verrou détenu par un autre serveur : sauvegarde refusée pour", player.UserId)
			if not release and DataService.Profiles[player] == profile then
				DataService.Profiles[player] = nil
				player:Kick("Ta progression a été ouverte sur un autre serveur. Reconnecte-toi.")
			end
			return false
		end
		if ok then
			return true
		end
		warn("[DataService] échec de sauvegarde", attempt, "/", attempts, player.UserId, err)
		if attempt < attempts then
			task.wait(attempt)
		end
	end
	return false
end

-- Audit C1 : le joueur est parti pendant le chargement. Le verrou vient d'être posé pour rien : on le rend tout de
-- suite (avant, il bloquait sa prochaine connexion jusqu'à 3 minutes). Les données ne sont pas touchées.
local function rendreVerrou(player: Player)
	if Players:GetPlayerByUserId(player.UserId) then
		return -- déjà revenu sur ce serveur : le verrou est le sien
	end
	releasing[player.UserId] = true
	for essai = 1, RELEASE_RETRIES do
		local ok = update(keyFor(player), function(stored)
			if stored and stored.lock and stored.lock.jobId == SERVER_ID then
				stored.lock = nil
				return stored
			end
			return nil
		end)
		if ok then
			break
		end
		task.wait(essai)
	end
	readOnly[player.UserId] = nil
	releasing[player.UserId] = nil
end

local function onPlayerAdded(player: Player)
	local profile, motif = DataService.load(player)
	if not player.Parent then
		if profile then
			rendreVerrou(player)
		end
		return
	end
	if not profile then
		player:Kick(motif or "Impossible de charger ta progression en sécurité. Réessaie dans un instant.")
		return
	end
	DataService.Profiles[player] = profile
	DataService.Loaded:Fire(player, profile)
end

local function onPlayerRemoving(player: Player)
	local profile = DataService.Profiles[player]
	if not profile or releasing[player.UserId] then
		return -- déjà en cours (départ du joueur puis fermeture du serveur)
	end
	releasing[player.UserId] = true
	DataService.Releasing:Fire(player, profile)
	DataService.save(player, true)
	DataService.Profiles[player] = nil
	DataService.absenceATraiter[player] = nil
	releasing[player.UserId] = nil
end

function DataService.init()
	if not ouvrirStore() then
		warn(
			if RunService:IsStudio()
				then "[DataService] DataStore indisponible (Studio sans accès API ?) : sauvegarde EN MÉMOIRE uniquement."
				else "[DataService] DataStore indisponible : nouvelle tentative à chaque chargement."
		)
	end
	-- Test d'accès réel (GetDataStore réussit même sans accès API)
	if store and RunService:IsStudio() then
		local s = store :: DataStore
		local probe = pcall(function()
			s:GetAsync("__probe")
		end)
		if not probe then
			warn("[DataService] Accès API DataStore refusé en Studio : sauvegarde EN MÉMOIRE uniquement.")
			store = nil
		end
	end
	-- Studio, mode mémoire : reprise d'une sauvegarde exportée d'une session de test précédente
	local seeds = game:GetService("ServerStorage"):FindFirstChild("StudioSaves")
	if not store and RunService:IsStudio() and seeds then
		for _, v in seeds:GetChildren() do
			if v:IsA("StringValue") then
				memoryStore[v.Name] = v.Value
				warn("[DataService] Studio : sauvegarde de test reprise pour", v.Name)
			end
		end
	end
end

-- Studio uniquement (StudioTestHook) : lecture / écriture brute de la sauvegarde en mémoire.
function DataService.studioMemory(key: string, value: string?): string?
	if not RunService:IsStudio() or store then
		return nil
	end
	if value then
		memoryStore[key] = value
	end
	return memoryStore[key]
end

-- Studio uniquement : lecture / modification brute de l'enregistrement (DataStore réel OU mémoire), en JSON.
function DataService.studioRaw(key: string, mutate: ((any) -> any)?): string?
	if not RunService:IsStudio() then
		return nil
	end
	local ok, result = update(key, function(stored)
		if mutate and stored then
			return mutate(stored)
		end
		return stored -- lecture : réécrit la même valeur pour obtenir une lecture fraîche (pas le cache de GetAsync)
	end)
	if not ok then
		return "erreur : " .. tostring(result)
	end
	if result == nil and store then
		local s = store :: DataStore
		local okGet, got = pcall(function()
			return s:GetAsync(key)
		end)
		result = if okGet then got else nil
	end
	return if result ~= nil then HttpService:JSONEncode(result) else nil
end

-- Vrai si ce joueur joue sur une sauvegarde d'ESSAI (Studio + ProfilVierge) : jamais sa sauvegarde réelle.
function DataService.isTrialKey(player: Player): boolean
	return string.sub(keyFor(player), 1, 6) == "ESSAI_"
end

-- Vrai pendant la sauvegarde finale d'un joueur : plus aucune boucle de jeu ne doit modifier son profil.
function DataService.enDepart(player: Player): boolean
	return releasing[player.UserId] == true
end

function DataService.usingRealStore(): boolean
	return store ~= nil
end

function DataService.start()
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, p in Players:GetPlayers() do
		task.spawn(onPlayerAdded, p)
	end
	task.spawn(function()
		while true do
			task.wait(AUTOSAVE_SECONDS)
			for player in DataService.Profiles do
				task.spawn(DataService.save, player, false)
			end
		end
	end)
	game:BindToClose(function()
		DataService.fermeture = true
		for player in table.clone(DataService.Profiles) do
			task.spawn(onPlayerRemoving, player)
		end
		local t0 = os.clock()
		-- attend aussi les départs déjà en cours au moment de la fermeture
		while (next(DataService.Profiles) ~= nil or next(releasing) ~= nil) and os.clock() - t0 < 25 do
			task.wait(0.1)
		end
	end)
end

-- Mémorise un reçu (idempotence des achats). Garde les 100 derniers.
function DataService.hasReceipt(profile: Profile, purchaseId: string): boolean
	return profile.receipts[purchaseId] == true
end
function DataService.addReceipt(profile: Profile, purchaseId: string)
	profile.receipts[purchaseId] = true
	table.insert(profile.receiptOrder, purchaseId)
	while #profile.receiptOrder > 100 do
		profile.receipts[table.remove(profile.receiptOrder, 1)] = nil
	end
end

DataService.GenerateGuid = function(): string
	return HttpService:GenerateGUID(false)
end

return DataService
