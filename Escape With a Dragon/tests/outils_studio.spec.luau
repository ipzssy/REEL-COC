-- Contrôle qualité V248 : les outils de test Studio (StudioTestHook) écrivent sous la MÊME clé et dans le MÊME
-- DataStore que DataService, et seulement sous le préfixe d'essai (jamais P_<UserId>). Vérification par lecture des
-- sources (le crochet utilise des API Roblox, il ne peut pas tourner sous Lune).
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local S = require("../src/ReplicatedStorage/Shared/Logic/ProfileSchema")

local DS = fs.readFile("src/ServerScriptService/Server/Services/DataService.luau")
local HOOK = fs.readFile("src/ServerScriptService/Server/StudioTestHook.luau")

return function(T)
	local store = string.match(DS, 'local STORE_NAME = "([^"]+)"')
	T.ok(store ~= nil, "STORE_NAME trouvé dans DataService")
	T.eq(string.match(HOOK, 'local STORE_NAME = "([^"]+)"'), store, "même DataStore que DataService")
	T.ok(
		string.find(DS, 'cle = "ESSAI_" .. essai .. "_" .. player.UserId', 1, true) ~= nil,
		"clé d'essai de DataService"
	)
	-- 2026-12-18 nuit : isolement strict, Studio sans ProfilVierge = profil d'essai par défaut, jamais P_<UserId>
	T.ok(
		string.find(DS, 'cle = "ESSAI_studio_" .. player.UserId', 1, true) ~= nil,
		"profil d'essai par défaut dans Studio"
	)
	T.ok(
		string.find(DS, 'GetAttribute("ProfilReelStudio") ~= true', 1, true) ~= nil,
		"vraie sauvegarde seulement sur accord explicite"
	)
	T.ok(string.find(HOOK, 'local PREFIXE_ESSAI = "ESSAI_"', 1, true) ~= nil, "préfixe d'essai du crochet")
	T.ok(string.find(HOOK, 'return PREFIXE_ESSAI .. nom .. "_" .. userId', 1, true) ~= nil, "même forme de clé")
	T.ok(string.find(HOOK, '"P_"', 1, true) ~= nil, "le crochet refuse explicitement P_")
	T.ok(string.find(HOOK, "LOCK_STALE_SECONDS", 1, true) ~= nil, "le crochet respecte le verrou de session")

	-- Le profil passe par le JSON d'un DataStore : la migration donne le même résultat après aller-retour JSON
	local dragons = {}
	for i = 1, 30 do
		dragons[tostring(i)] = {
			species = "Brindeflamme",
			level = 1 + i % 12,
			size = "Moyen",
			mutation = "Normal",
			power = 12,
			slot = if i <= 21 then i else nil,
		}
	end
	local avant = {
		schema = 2,
		money = 50000,
		rebirths = 3,
		productionSlots = 21,
		upgrades = { ProductionSlots = 19 },
		dragons = dragons,
		lizards = {},
		eggs = {},
		nextUid = 34,
	}
	local p = serde.decode("json", serde.encode("json", avant))
	local rep = S.migrate(p, { maxSlots = 8, startSlots = 2, refund = true })
	T.eq(p.productionSlots, 8, "JSON : 8 emplacements")
	local n, poses, vus = 0, 0, {}
	for _, d in p.dragons do
		n += 1
		if d.slot ~= nil then
			poses += 1
			T.ok(not vus[d.slot], "emplacement unique")
			vus[d.slot] = true
		end
	end
	T.eq(n, 30, "JSON : 30 dragons")
	T.eq(poses, 8, "JSON : 8 posés")
	local rembourse = 0
	for k = 9, 21 do
		rembourse += S.ancienPrixEmplacement(k, 3)
	end
	T.eq(p.money, 50000 + rembourse, "remboursement à l'ancien prix (R3)")
	T.eq(#rep.applied, 1, "une étape v2->v3")
	-- rechargement (idempotence : DataService refait clampSlots à chaque chargement)
	local r2 = S.clampSlots(p, 8, 2, function()
		return 1e9
	end)
	T.eq(r2.removedSlots + r2.freedDragons + r2.refund, 0, "second chargement : rien de plus")
end
