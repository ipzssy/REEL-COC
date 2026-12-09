--!strict
-- Sauvegarde fiable avec VERROU DE SESSION (anti-duplication entre serveurs).
-- - Chargement/sauvegarde exclusivement via UpdateAsync.
-- - Le verrou {jobId, time} est rafraîchi à chaque autosave ; un verrou de plus de 10 min est considéré mort.
-- - Les reçus d'achat sont mémorisés dans le profil (traitement idempotent, voir PurchaseService).
-- - En Studio sans accès API, repli en mémoire (signalé dans la sortie).

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local GameConfig = require(game.ReplicatedStorage.Shared.Config.GameConfig)

local SCHEMA = 1
local STORE_NAME = "EWAD_Profiles_v1"
local AUTOSAVE_SECONDS = 60
local LOCK_STALE_SECONDS = 600
local LOAD_RETRIES = 6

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

local store: DataStore? = nil
local memoryStore: { [string]: any } = {}

local function template(): Profile
	return {
		schema = SCHEMA,
		money = 0,
		totalEarned = 0,
		orbsSold = 0,
		orbsHarvested = 0,
		rebirths = 0,
		productionSlots = GameConfig.Base.StartingProductionSlots,
		upgrades = {},
		dragons = {},
		lizards = {},
		eggs = {},
		nextUid = 1,
		rollSlots = {},
		backpack = 0,
		backpackValue = 0,
		collector = 0,
		collectorValue = 0,
		index = { dragons = {}, lizards = {}, mutations = {}, sizes = {}, eggs = {} },
		lastSeen = 0,
		createdAt = os.time(),
		playtimeSeconds = 0,
		playtimeClaimed = {},
		daily = { streakIndex = 0, lastClaimDay = -1 },
		tutorialStep = 1,
		settings = {},
		receipts = {},
		receiptOrder = {},
		stats = { eggsStolen = 0, guardianEscapes = 0, robuxSpentBuckets = 0 },
		seasonXp = 0,
	}
end

local function reconcile(data: Profile)
	for k, v in template() do
		if data[k] == nil then
			data[k] = v
		end
	end
	data.schema = SCHEMA
end

function DataService.newUid(profile: Profile): string
	local uid = tostring(profile.nextUid)
	profile.nextUid += 1
	return uid
end

local function update(key: string, fn: (any) -> any): (boolean, any)
	if not store then
		local nextValue = fn(memoryStore[key])
		if nextValue ~= nil then
			memoryStore[key] = nextValue
		end
		return true, memoryStore[key]
	end
	local s = store :: DataStore
	return pcall(function()
		return s:UpdateAsync(key, fn)
	end)
end

local function keyFor(player: Player): string
	return "P_" .. player.UserId
end

function DataService.load(player: Player): Profile?
	local key = keyFor(player)
	for attempt = 1, LOAD_RETRIES do
		local lockedByOther = false
		local ok, result = update(key, function(stored)
			stored = stored or { data = template(), lock = nil }
			local lock = stored.lock
			if lock and lock.jobId ~= game.JobId and os.time() - lock.time < LOCK_STALE_SECONDS then
				lockedByOther = true
				return nil -- annule l'écriture
			end
			stored.lock = { jobId = game.JobId, time = os.time() }
			return stored
		end)
		if ok and result and not lockedByOther then
			local data = result.data
			reconcile(data)
			return data
		end
		if not player.Parent then
			return nil
		end
		task.wait(if lockedByOther then 5 else 2 ^ attempt * 0.5)
	end
	return nil
end

function DataService.save(player: Player, release: boolean): boolean
	local profile = DataService.Profiles[player]
	if not profile then
		return false
	end
	profile.lastSeen = os.time()
	local ok = update(keyFor(player), function(stored)
		if stored and stored.lock and stored.lock.jobId ~= game.JobId then
			return nil -- un autre serveur a pris la main : ne jamais écraser
		end
		return { data = profile, lock = if release then nil else { jobId = game.JobId, time = os.time() } }
	end)
	if not ok then
		warn("[DataService] échec de sauvegarde pour", player.UserId)
	end
	return ok
end

local function onPlayerAdded(player: Player)
	local profile = DataService.load(player)
	if not player.Parent then
		return
	end
	if not profile then
		player:Kick("Impossible de charger ta progression en sécurité. Réessaie dans un instant.")
		return
	end
	DataService.Profiles[player] = profile
	DataService.Loaded:Fire(player, profile)
end

local function onPlayerRemoving(player: Player)
	local profile = DataService.Profiles[player]
	if not profile then
		return
	end
	DataService.Releasing:Fire(player, profile)
	DataService.save(player, true)
	DataService.Profiles[player] = nil
end

function DataService.init()
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(STORE_NAME)
	end)
	if ok then
		store = result
	else
		warn("[DataService] DataStore indisponible (Studio sans accès API ?) : sauvegarde EN MÉMOIRE uniquement.")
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
		local pending = 0
		for player in DataService.Profiles do
			pending += 1
			task.spawn(function()
				onPlayerRemoving(player)
				pending -= 1
			end)
		end
		local t0 = os.clock()
		while pending > 0 and os.clock() - t0 < 25 do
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
