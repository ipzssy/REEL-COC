-- Refonte V2, phase 1 : migration versionnée des sauvegardes (aucune perte, idempotence, version future, cohérence).
local S = require("../src/ReplicatedStorage/Shared/Logic/ProfileSchema")
local Tuto = require("../src/ReplicatedStorage/Shared/Logic/Tutorial")
local serde = require("@lune/serde")

-- Sauvegarde v1 réaliste (forme réelle de DataService.template + inventaire rempli).
local function profilV1(extra)
	local p = {
		schema = 1,
		money = 123456.5,
		totalEarned = 999999,
		orbsSold = 420,
		orbsHarvested = 512,
		rebirths = 2,
		productionSlots = 6,
		upgrades = { Speed = 3, Strength = 2 },
		items = { FioleFeu = 2 },
		saddles = { SelleCuir = true },
		saddle = "SelleCuir",
		dragons = {
			["1"] = { species = "Brindeflamme", level = 4, size = "Moyen", mutation = "Normal", power = 12, slot = 1 },
			["5"] = { species = "Glacelune", level = 1, size = "Gros", mutation = "Or", power = 80 },
		},
		lizards = {
			["2"] = { species = "LezardSable" },
			["7"] = { species = "LezardBraise", role = "explorer", level = 2 },
		},
		explorerSlots = 1,
		training = { level = 3, progress = 0.5, unlocked = 1 },
		eggs = { ["9"] = { eggId = "OeufForet", rarity = "Rare", size = "Petit", state = "inventory" } },
		nextUid = 10,
		rollSlots = { ["1"] = "LezardSable" },
		tutoRollGaranti = true,
		backpack = 3,
		backpackValue = 45,
		collector = 0,
		collectorValue = 0,
		index = { dragons = { Brindeflamme = true }, lizards = {}, mutations = {}, sizes = {}, eggs = {}, fusions = {} },
		lastSeen = 1765000000,
		createdAt = 1764000000,
		playtimeSeconds = 7200,
		playtimeClaimed = { ["1"] = true },
		daily = { streakIndex = 2, lastClaimDay = 20430 },
		tutorial = { step = 5, count = 0, paused = false, skipped = false },
		settings = { music = 0.4 },
		receipts = { abc = true },
		receiptOrder = { "abc" },
		stats = { eggsStolen = 14, guardianEscapes = 9, robuxSpentBuckets = 0, eggsSecured = 11 },
		seasonXp = 30,
	}
	for k, v in extra or {} do
		p[k] = v
	end
	return p
end

local function deepEq(a, b)
	if type(a) ~= type(b) then
		return false
	end
	if type(a) ~= "table" then
		return a == b
	end
	for k, v in a do
		if not deepEq(v, b[k]) then
			return false
		end
	end
	for k in b do
		if a[k] == nil then
			return false
		end
	end
	return true
end

return function(T)
	T.eq(S.CURRENT, 3, "schéma courant = 3 (bases compactes)")
	T.eq(S.TUTO_FINISHED, Tuto.Finished, "fin de l'ancien tutoriel alignée sur Tutorial.Finished")

	-- 1. Migration v1 -> v2 : aucune donnée existante modifiée ni perdue
	local avant = profilV1()
	local p = S.deepCopy(avant)
	local fp0 = S.fingerprint(p)
	local rep = S.migrate(p)
	T.eq(rep.from, 1, "version de départ 1")
	T.eq(rep.to, 3, "version d'arrivée 3")
	T.eq(#rep.applied, 2, "deux étapes appliquées (v1->v2, v2->v3)")
	T.eq(p.schema, 3, "schema écrit = 3")
	for k, v in avant do
		if k ~= "schema" then
			T.ok(deepEq(v, p[k]), "champ conservé à l'identique : " .. k)
		end
	end
	local fp1 = S.fingerprint(p)
	for k, v in fp0 do
		T.eq(fp1[k], v, "empreinte conservée : " .. k)
	end
	T.eq(fp1.dragons, 2, "2 dragons")
	T.eq(fp1.lizards, 2, "2 lézards")
	T.eq(fp1.eggs, 1, "1 œuf")

	-- 2. Structures v2 présentes, bonus à 0 %
	for k in S.defaultsV2() do
		T.ok(p[k] ~= nil, "structure v2 présente : " .. k)
	end
	for k, v in p.econBonuses do
		T.eq(v, 0, "bonus économique à 0 : " .. k)
	end
	T.eq(p.assistance.level, "complet", "tutoriel en cours : assistance complète")
	T.eq(p.autoEquip.dragons, false, "équipement auto désactivé par défaut")
	T.eq(#S.check(p, false), 0, "aucune incohérence après migration")

	-- 3. Idempotence : relancer la migration ne change rien
	local copie = S.deepCopy(p)
	local rep2 = S.migrate(p)
	T.eq(#rep2.applied, 0, "aucune étape la seconde fois")
	T.ok(deepEq(copie, p), "profil identique après une seconde migration")

	-- 4. Aller-retour JSON (forme réellement stockée dans le DataStore)
	local relu = serde.decode("json", serde.encode("json", p))
	local fp2 = S.fingerprint(relu)
	for k, v in fp1 do
		T.eq(fp2[k], v, "JSON : empreinte conservée " .. k)
	end
	T.eq(S.versionOf(relu), 3, "JSON : version conservée")

	-- 5. Ancien tutoriel terminé ou passé -> assistance discrète
	local fini = profilV1({ tutorial = { step = Tuto.Finished, count = 0, paused = false, skipped = false } })
	S.migrate(fini)
	T.eq(fini.assistance.level, "discret", "tutoriel terminé : assistance discrète")
	local passe = profilV1({ tutorial = { step = 3, count = 0, paused = true, skipped = true } })
	S.migrate(passe)
	T.eq(passe.assistance.level, "discret", "tutoriel passé : assistance discrète")
	local sansTuto = profilV1({ tutorial = nil })
	sansTuto.tutorial = nil
	S.migrate(sansTuto)
	T.eq(sansTuto.assistance.level, "complet", "sans état de tutoriel : assistance complète")

	-- 6. Version absente (très ancienne sauvegarde) traitée comme v1
	local vieux = profilV1()
	vieux.schema = nil
	T.eq(S.versionOf(vieux), 1, "version absente = 1")
	T.eq(S.migrate(vieux).to, 3, "version absente migrée en 3")

	-- 7. Une structure v2 déjà présente (essai partiel) n'est jamais écrasée
	local partiel = profilV1({ favorites = { dragons = { ["1"] = true }, lizards = {} } })
	S.migrate(partiel)
	T.eq(partiel.favorites.dragons["1"], true, "favori existant conservé")

	-- 8. Version future : rien n'est touché, signalé
	local futur = profilV1({ schema = 4, champInconnu = { a = 1 } })
	local copieFutur = S.deepCopy(futur)
	local rf = S.migrate(futur)
	T.ok(rf.future, "version future détectée")
	T.ok(deepEq(copieFutur, futur), "version future laissée intacte")

	-- 9. Cohérence : compteur en retard réparé sans perte ; doublon signalé, jamais effacé
	local retard = profilV1({ nextUid = 3 })
	S.migrate(retard)
	local pb = S.check(retard, true)
	T.ok(#pb >= 1, "nextUid en retard signalé")
	T.eq(retard.nextUid, 10, "nextUid réparé au-delà du plus grand uid (9)")
	T.eq(S.fingerprint(retard).dragons, 2, "réparation sans perte")
	local doublon = profilV1()
	doublon.eggs["5"] = { eggId = "OeufForet", rarity = "Rare", size = "Petit", state = "inventory" }
	S.migrate(doublon)
	local pd = S.check(doublon, true)
	local vu = false
	for _, s in pd do
		if string.find(s, "en double", 1, true) then
			vu = true
		end
	end
	T.ok(vu, "uid en double signalé")
	T.ok(
		doublon.dragons["5"] ~= nil and doublon.eggs["5"] ~= nil,
		"doublon conservé des deux côtés (pas d'effacement)"
	)

	-- 10. Nombres invalides remis à 0, bonus non nul signalé
	local nan = profilV1({ money = 0 / 0, backpackValue = -5 })
	S.migrate(nan)
	S.check(nan, true)
	T.eq(nan.money, 0, "argent NaN remis à 0")
	T.eq(nan.backpackValue, 0, "valeur négative remise à 0")
	local bonus = profilV1()
	S.migrate(bonus)
	bonus.econBonuses.sale = 10
	T.ok(#S.check(bonus, false) == 1, "bonus non nul signalé en phase 1")

	-- 11. Un dragon posé et compagnon à la fois (F337) : il garde son habitat, le rôle en trop disparaît
	local double = profilV1()
	S.migrate(double)
	double.dragons = {
		["901"] = { species = "Braisillon", slot = 1, role = "companion" },
		["902"] = { species = "Braisillon", role = "companion" },
	}
	double.nextUid = 903
	T.ok(#S.check(double, true) == 1, "deux rôles : signalé une fois")
	T.ok(double.dragons["901"].slot == 1 and double.dragons["901"].role == nil, "deux rôles : il reste producteur")
	T.eq(double.dragons["902"].role, "companion", "un vrai compagnon n'est pas touché")
	T.eq(#S.check(double, true), 0, "réparé une fois pour toutes")
end
