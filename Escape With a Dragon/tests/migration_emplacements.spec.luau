-- Bases compactes (décision du propriétaire, 2026-12-17) : migration v2 -> v3 des sauvegardes.
-- Un profil à 21 emplacements et 30 dragons (21 posés) passe à 8 emplacements : AUCUN dragon supprimé, 8 posés au
-- plus, emplacements uniques et valides, emplacements retirés remboursés (réglage), migration idempotente.
local S = require("../src/ReplicatedStorage/Shared/Logic/ProfileSchema")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local serde = require("@lune/serde")

local CTX = { maxSlots = 8, startSlots = 2, refund = true }

-- Sauvegarde v2 d'un joueur avancé : 21 emplacements, 30 dragons dont 21 posés (emplacements 1 à 21).
local function profil21(): any
	local dragons = {}
	for i = 1, 30 do
		dragons[tostring(i)] = {
			species = "Brindeflamme",
			level = i,
			size = "Moyen",
			mutation = "Normal",
			power = i,
			slot = if i <= 21 then i else nil,
		}
	end
	return {
		schema = 2,
		money = 1000,
		totalEarned = 5_000_000,
		rebirths = 3,
		productionSlots = 21,
		upgrades = { ProductionSlots = 19, Speed = 4 },
		dragons = dragons,
		lizards = { ["31"] = { species = "LezardSable" } },
		eggs = { ["32"] = { eggId = "OeufForet", rarity = "Rare", size = "Petit", state = "inventory" } },
		nextUid = 33,
	}
end

local function compter(p: any): (number, number, { [number]: number })
	local n, poses, parSlot = 0, 0, {}
	for _, d in p.dragons do
		n += 1
		if d.slot ~= nil then
			poses += 1
			parSlot[d.slot] = (parSlot[d.slot] or 0) + 1
		end
	end
	return n, poses, parSlot
end

return function(T)
	-- 1. Le cas demandé : 21 emplacements, 30 dragons dont 21 posés -> 8 emplacements
	local p = profil21()
	local rep = S.migrate(p, CTX)
	T.eq(rep.from, 2, "départ v2")
	T.eq(rep.to, 3, "arrivée v3")
	T.eq(#rep.applied, 1, "une étape (v2->v3)")
	T.eq(p.productionSlots, 8, "21 emplacements ramenés à 8")
	T.eq(p.upgrades.ProductionSlots, 6, "niveau « Dragons producteurs » = 6")
	T.eq(p.upgrades.Speed, 4, "autres améliorations intactes")
	local n, poses, parSlot = compter(p)
	T.eq(n, 30, "30 dragons conservés (aucune suppression)")
	T.ok(poses <= 8, "8 dragons posés au plus (" .. poses .. ")")
	T.eq(poses, 8, "les emplacements 1 à 8 gardent leur dragon")
	for slot, k in parSlot do
		T.eq(k, 1, "emplacement " .. slot .. " occupé par un seul dragon")
		T.ok(slot >= 1 and slot <= 8 and slot == math.floor(slot), "emplacement " .. slot .. " valide")
	end
	for i = 1, 8 do
		T.eq(p.dragons[tostring(i)].slot, i, "dragon " .. i .. " reste sur son emplacement")
	end
	for i = 9, 21 do
		T.eq(p.dragons[tostring(i)].slot, nil, "dragon " .. i .. " revient dans l'inventaire")
		T.eq(p.dragons[tostring(i)].level, i, "dragon " .. i .. " garde son niveau")
	end
	-- remboursement : ancien prix des emplacements 9 à 21 (3 Renaissances : +30 %)
	local attendu = 0
	for k = 9, 21 do
		attendu += math.floor(150 * 1.55 ^ (k - 3) * 1.3)
	end
	T.eq(p.money, 1000 + attendu, "emplacements retirés remboursés à l'ancien prix (" .. attendu .. " pièces)")
	T.ok(attendu > 1_000_000 and attendu < 2_000_000, "ordre de grandeur du remboursement (" .. attendu .. ")")
	T.eq(S.fingerprint(p).lizards, 1, "lézards intacts")
	T.eq(S.fingerprint(p).eggs, 1, "œufs intacts")
	T.eq(#S.check(p, false), 0, "aucune incohérence")

	-- 2. Idempotence : seconde migration et contrôle de chargement sans effet
	local copie = S.deepCopy(p)
	T.eq(#S.migrate(p, CTX).applied, 0, "aucune étape la seconde fois")
	local r2 = S.clampSlots(p, 8, 2, function()
		return 999
	end)
	T.eq(r2.removedSlots + r2.freedDragons + r2.refund, 0, "contrôle de chargement : rien à faire")
	T.eq(serde.encode("json", p), serde.encode("json", copie), "profil identique après une seconde passe")

	-- 3. Sans dédommagement (réglage false) : argent inchangé, dragons identiques
	local sans = profil21()
	S.migrate(sans, { maxSlots = 8, startSlots = 2, refund = false })
	T.eq(sans.money, 1000, "aucun remboursement si le réglage est désactivé")
	T.eq((compter(sans)), 30, "30 dragons conservés sans remboursement")

	-- 4. Doublons et emplacements invalides : rangés dans l'inventaire, jamais supprimés
	local sale = profil21()
	sale.productionSlots = 5
	sale.upgrades.ProductionSlots = 3
	sale.dragons["1"].slot = 2 -- même emplacement que le dragon 2 (le plus ancien, 1, le garde)
	sale.dragons["3"].slot = 3.5
	sale.dragons["4"].slot = 0
	sale.dragons["5"].slot = "5"
	S.migrate(sale, CTX)
	local n4, poses4, par4 = compter(sale)
	T.eq(n4, 30, "doublons : 30 dragons conservés")
	T.eq(sale.productionSlots, 5, "5 emplacements conservés (sous le plafond)")
	T.eq(sale.money, 1000, "rien à rembourser sous le plafond")
	T.eq(sale.dragons["1"].slot, 2, "le plus ancien garde l'emplacement disputé")
	T.eq(sale.dragons["2"].slot, nil, "le doublon revient dans l'inventaire")
	T.eq(sale.dragons["3"].slot, nil, "emplacement décimal invalide")
	T.eq(sale.dragons["4"].slot, nil, "emplacement 0 invalide")
	T.eq(sale.dragons["5"].slot, nil, "emplacement texte invalide")
	T.eq(poses4, 1, "seul le dragon 1 reste posé (emplacement 2) ; les emplacements 6 à 21 n'existent pas")
	for _, k in par4 do
		T.eq(k, 1, "aucun emplacement partagé")
	end

	-- 5. Plafond abaissé plus tard à 6 (réglage « qualité visuelle ») : même règle, prix actuel rendu
	local p6 = profil21()
	S.migrate(p6, CTX)
	local avant = p6.money
	local r6 = S.clampSlots(p6, 6, 2, function(k)
		return k * 100
	end)
	T.eq(p6.productionSlots, 6, "plafond 6 : 6 emplacements")
	T.eq(r6.freedDragons, 2, "dragons des emplacements 7 et 8 rangés")
	T.eq(p6.money, avant + 700 + 800, "emplacements 7 et 8 remboursés")
	T.eq((compter(p6)), 30, "plafond 6 : 30 dragons conservés")

	-- 6. Valeurs absurdes : jamais sous les emplacements gratuits, jamais d'erreur
	local bizarre = profil21()
	bizarre.productionSlots = 0 / 0
	S.migrate(bizarre, CTX)
	T.eq(bizarre.productionSlots, 2, "nombre d'emplacements invalide -> 2 gratuits")
	T.eq((compter(bizarre)), 30, "valeur invalide : 30 dragons conservés")

	-- 7. Réglages du jeu : le contexte par défaut suit la décision (8 emplacements, 2 gratuits, remboursement)
	T.eq(S.SLOTS_DEFAULT.maxSlots, GC.Base.MaxProductionSlots, "plafond par défaut = GameConfig")
	T.eq(S.SLOTS_DEFAULT.startSlots, GC.Base.StartingProductionSlots, "gratuits par défaut = GameConfig")
	T.eq(S.SLOTS_DEFAULT.refund, GC.Base.RembourserEmplacementsRetires, "remboursement par défaut = GameConfig")

	-- 8. Aller-retour JSON (forme stockée)
	local relu = serde.decode("json", serde.encode("json", p))
	T.eq((compter(relu)), 30, "JSON : 30 dragons")
	T.eq(S.versionOf(relu), 3, "JSON : version 3")
end
