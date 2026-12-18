--!strict
-- Crochet de TEST réservé à Roblox Studio (jamais actif en jeu publié : Main ne le démarre que si RunService:IsStudio()).
-- Sert aux tests de charge : un script lancé depuis Studio ne partage pas l'état des modules du serveur,
-- il passe donc par cette BindableFunction (ServerStorage.StudioTest).
--   Invoke("fillBase", userId?) : 21 emplacements, 21 dragons variés, 10 lézards actifs.
--   Invoke("fillOthers")        : remplit VISUELLEMENT les bases 2 à 4 (21 dragons en vol + 10 lézards chacune,
--                                  Rebirths variés) pour mesurer les performances « 4 bases pleines » à 1 joueur.
--   Invoke("stats")             : nombre d'instances par base.
--   Invoke("grant", amount)     : phase 6 — crédite `amount` (simule du temps de jeu entre deux étapes du parcours
--                                  de progression ; toutes les dépenses restent faites par les vrais menus).
--   Invoke("profile")           : résumé du profil (argent, emplacements, Rebirth, améliorations, dragons).
--   Invoke("snapshot")          : état détaillé et comparable (dragons, mutations, lézards, œufs, lastSeen...).
--   Invoke("export")            : sauvegarde JSON en mémoire du 1er joueur (après sa déconnexion réelle).
--   Invoke("kick")              : déconnecte réellement le 1er joueur (PlayerRemoving -> sauvegarde réelle).
--   Invoke("foreignLock", age)  : pose le verrou d'un AUTRE serveur, vieux de `age` s, sur la sauvegarde.
--   Invoke("saveNow")           : sauvegarde immédiate (DataService.save) ; renvoie le succès.
--   Invoke("failWrites", n)     : les n prochaines écritures DataStore échouent (gestion d'erreur).
--   Invoke("crash")             : fermeture inattendue simulée (plus aucune écriture, verrou laissé).
--   Invoke("upgrade", "Strength=10") : niveau d'amélioration ; Invoke("chase") : état des poursuites.
--   Invoke("info")              : identifiant du serveur, DataStore réel ou mémoire.
--   Invoke("campagne", json)    : campagne d'essais de poursuite (CQ phase 1), voir plus bas.
--   Invoke("limiterDragons", n) : CQ intégration V2, mesure de l'Antre avec n dragons. Met de côté EN MÉMOIRE les
--                                  dragons non posés au-delà de n ; n = 0 les restitue. Clé d'essai seulement.
--   Invoke("remplirDragons", n) : CQ V3, grandes collections : ajoute des dragons variés (espèces, tailles, mutations)
--                                  par le vrai BaseService jusqu'à n au total. Clé d'essai seulement (jamais P_<UserId>).
--   Invoke("securite")          : tests de sécurité réels (CQ phase 1) : prise simultanée, déconnexion et reconnexion
--                                  avec un œuf, téléportations du jeu et grande vitesse donnée par le serveur.
-- Contrôle qualité V248 (procédures détaillées dans TESTS.md) :
--   Invoke("preparerMigration", nom) : écrit dans le VRAI DataStore, sous la clé d'ESSAI « ESSAI_<nom>_<UserId> »
--                                  (jamais P_<UserId>), un profil au format v2 d'AVANT (21 emplacements, 30 dragons dont
--                                  21 posés, Renaissance 3). Refusé si un verrou de session est actif sur cette clé, si
--                                  la session en cours l'utilise, ou si la clé contient une sauvegarde d'essai étrangère.
--   Invoke("verifierMigration")   : après relance avec ProfilVierge = nom, compare le profil chargé (migré par le vrai
--                                  DataService) à l'état d'avant : version, emplacements, dragons, posés, argent, journal.
--   Invoke("journalNouveauJoueur", "json"|"reset"?) : horodatage des premiers événements RÉELS de la session (faits du
--                                  jeu + changements du profil : habitat acheté, amélioration, œuf, éclosion...) et
--                                  temps morts (> 60 s sans jalon). Lecture seule : rien n'est donné au joueur.
--   Invoke("mesurePerf")          : instances par base côté serveur (pièces, lumières, particules, Beam, modèles
--                                  animés) et cadence du serveur. Les dragons, lézards et vortex sont dessinés par le
--                                  CLIENT : mesure des images/s avec tools/studio/mesure_perf_client.luau.

local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Catalog = require(Shared.Catalog)
local Session = require(script.Parent.Services.Session)
local BaseService = require(script.Parent.Services.BaseService)
local DataService = require(script.Parent.Services.DataService)
local HttpService = game:GetService("HttpService")

local StudioTestHook = {}

local function sortedKeys(t: { [string]: any }): { string }
	local keys = {}
	for k in t do
		table.insert(keys, k)
	end
	table.sort(keys)
	return keys
end

local function fillBase(player: Player): string
	local profile = Session.profile(player)
	if not profile then
		return "pas de profil"
	end
	profile.productionSlots = GameConfig.Base.MaxProductionSlots
	local species = sortedKeys(Catalog.Dragons)
	local sizes = sortedKeys(Catalog.Sizes)
	local mutations = sortedKeys(Catalog.Mutations)
	local n = 0
	for _ in profile.dragons do
		n += 1
	end
	local i = 0
	while n < GameConfig.Base.MaxProductionSlots do
		i += 1
		BaseService.createDragon(
			profile,
			species[(i - 1) % #species + 1],
			sizes[(i - 1) % #sizes + 1],
			mutations[(i - 1) % #mutations + 1]
		)
		n += 1
	end
	profile.upgrades.LizardSlots = GameConfig.Upgrades.LizardSlots.Max
	local lizards = sortedKeys(Catalog.Lizards)
	for k = 1, 10 do
		local uid = tostring(os.clock()) .. "_" .. k
		profile.lizards["test" .. k .. "_" .. string.sub(uid, -4)] =
			{ species = lizards[(k * 7 - 1) % #lizards + 1], obtainedAt = os.time() }
	end
	BaseService.refreshSlots(player)
	Session.sync(player)
	return ("base remplie : %d dragons, lézards actifs max"):format(n)
end

local function fillOthers(): string
	local monde = workspace:FindFirstChild("Monde")
	local species = sortedKeys(Catalog.Dragons)
	local lizards = sortedKeys(Catalog.Lizards)
	local now = workspace:GetServerTimeNow()
	local filled = 0
	for b = 2, 4 do
		local base = monde and monde:FindFirstChild("Base" .. b)
		if not base or base:GetAttribute("OwnerUserId") then
			continue
		end
		base:SetAttribute("Rebirths", (b - 1) * 3)
		for i = 1, GameConfig.Base.MaxProductionSlots do
			local slot = base:FindFirstChild("Perchoir" .. i)
			if slot then
				slot:SetAttribute("Unlocked", true)
				slot:SetAttribute("DragonSpecies", species[(i + b * 5) % #species + 1])
				-- vols groupés (2026-12-17) : vols factices décalés, de ~11 s, toutes les ~40 s
				slot:SetAttribute("VolDuree", 11)
				slot:SetAttribute("VolArrivee", 4.5)
				slot:SetAttribute("VolDebut", now - (i * 5.3) % 40)
				slot:SetAttribute("OrbesHabitat", i % 5)
			end
		end
		local f = base:FindFirstChild("Travailleurs") or Instance.new("Folder")
		f.Name = "Travailleurs"
		f.Parent = base
		for k = 1, 10 do
			local obj = Instance.new("Configuration")
			obj.Name = "LezardTest" .. k
			obj:SetAttribute("Species", lizards[(k * 7 + b * 13) % #lizards + 1])
			obj:SetAttribute("Phase", if k % 2 == 0 then "ToSell" else "ToCollector")
			obj:SetAttribute("PhaseStart", now - k * 0.4)
			obj:SetAttribute("PhaseDuration", 6)
			obj.Parent = f
		end
		filled += 1
	end
	return ("%d bases remplies visuellement"):format(filled)
end

local function stats(): string
	local out = {}
	local monde = workspace:FindFirstChild("Monde")
	for b = 1, 4 do
		local base = monde and monde:FindFirstChild("Base" .. b)
		if base then
			table.insert(out, ("Base%d=%d"):format(b, #base:GetDescendants()))
		end
	end
	table.insert(out, "workspace=" .. #workspace:GetDescendants())
	return table.concat(out, " ")
end

local misDeCote: { [string]: any } = {} -- dragons retirés temporairement par « limiterDragons »

-- ===== Contrôle qualité V248 : migration réelle 21 -> 8 =====
local ProfileSchema = require(Shared.Logic.ProfileSchema)
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

-- Doivent rester identiques à DataService (STORE_NAME et keyFor) : vérifié par tests/outils_studio.spec.luau.
local STORE_NAME = "EWAD_Profiles_v1"
local PREFIXE_ESSAI = "ESSAI_"
local MARQUE_MIGRATION = "_essaiMigration" -- témoin rangé dans le profil préparé : état d'AVANT (JSON), date, nom

local function cleEssai(nom: string, userId: number): string
	return PREFIXE_ESSAI .. nom .. "_" .. userId
end

-- Réglages de la migration : les MÊMES que DataService (SLOTS_CTX).
local function contexteEmplacements(): ProfileSchema.SlotsContext
	return {
		maxSlots = GameConfig.Base.MaxProductionSlots,
		startSlots = GameConfig.Base.StartingProductionSlots,
		refund = GameConfig.Base.RembourserEmplacementsRetires == true,
	}
end

-- Profil v2 d'AVANT les bases compactes : 21 emplacements (19 achetés), 30 dragons variés dont 21 posés sur 1..21,
-- 3 lézards, 50 000 pièces, Renaissance 3. Mêmes champs que DataService.template() de l'époque (schéma 2).
local function profilAvant(): { [string]: any }
	local especes, tailles = sortedKeys(Catalog.Dragons), sortedKeys(Catalog.Sizes)
	local now = os.time()
	local dragons: { [string]: any } = {}
	local index: { [string]: any } = { dragons = {}, lizards = {}, mutations = {}, sizes = {}, eggs = {}, fusions = {} }
	index.mutations.Normal = true
	for i = 1, 30 do
		local sp, sz = especes[(i * 7) % #especes + 1], tailles[i % #tailles + 1]
		local s, z = Catalog.Dragons[sp], Catalog.Sizes[sz]
		dragons[tostring(i)] = {
			species = sp,
			level = 1 + i % 12,
			speedLevel = i % 4,
			size = sz,
			mutation = "Normal",
			power = math.floor(s.baseStats.power * z.powerMult),
			slot = if i <= 21 then i else nil,
			obtainedAt = now - 86400 + i,
		}
		index.dragons[sp] = true
		index.sizes[sz] = true
	end
	local lezards: { [string]: any } = {}
	local liste = sortedKeys(Catalog.Lizards)
	for k = 1, 3 do
		local sp = liste[(k * 5) % #liste + 1]
		lezards[tostring(30 + k)] = { species = sp, obtainedAt = now - 3600 }
		index.lizards[sp] = true
	end
	local data: { [string]: any } = {
		schema = 2,
		money = 50_000,
		totalEarned = 3_000_000,
		orbsSold = 120_000,
		orbsHarvested = 4_000,
		rebirths = 3,
		productionSlots = 21,
		upgrades = { ProductionSlots = 19, OrbSellValue = 8, LizardSlots = 2, LizardHarvestSpeed = 5 },
		items = {},
		saddles = {},
		saddle = "",
		dragons = dragons,
		lizards = lezards,
		explorerSlots = 0,
		training = { level = 0, progress = 0, unlocked = 0 },
		eggs = {},
		nextUid = 34,
		rollSlots = {},
		tutoRollGaranti = true,
		backpack = 0,
		backpackValue = 0,
		collector = 0,
		collectorValue = 0,
		index = index,
		lastSeen = now,
		createdAt = now - 7 * 86400,
		playtimeSeconds = 36_000,
		playtimeClaimed = {},
		daily = { streakIndex = 0, lastClaimDay = -1 },
		settings = {},
		receipts = {},
		receiptOrder = {},
		stats = { eggsStolen = 40, guardianEscapes = 12, robuxSpentBuckets = 0 },
		seasonXp = 0,
	}
	for k, v in ProfileSchema.defaultsV2() do
		data[k] = v
	end
	data.assistance.level = "discret"
	return data
end

local function compterTable(t: any): number
	local n = 0
	for _ in (if type(t) == "table" then t else {}) :: any do
		n += 1
	end
	return n
end

local function preparerMigration(nom: any): string
	if not RunService:IsStudio() then
		return "refusé : Studio uniquement"
	end
	if type(nom) ~= "string" or not string.match(nom, "^[%w_]+$") or #nom > 40 then
		return 'refusé : nom d\'essai attendu (lettres, chiffres, _ ; 40 caractères au plus), ex. Invoke("preparerMigration", "migr21")'
	end
	if not DataService.usingRealStore() then
		return "refusé : DataStore réel indisponible (accès API désactivé ?). En mémoire, la sauvegarde ne survit pas à "
			.. "l'arrêt du test : activer « Enable Studio Access to API Services » puis relancer."
	end
	local player = Players:GetPlayers()[1]
	if not player then
		return "refusé : aucun joueur (lancer un test Play)"
	end
	if not DataService.isTrialKey(player) then
		return "refusé : la session en cours utilise la VRAIE sauvegarde (P_<UserId>). Poser d'abord "
			.. 'ServerStorage:SetAttribute("ProfilVierge", "outil") puis relancer le test.'
	end
	if ServerStorage:GetAttribute("ProfilVierge") == nom then
		return "refusé : la session en cours tient déjà cette clé (ProfilVierge = "
			.. nom
			.. "). Utiliser un autre "
			.. "ProfilVierge pour préparer, puis relancer avec ProfilVierge = "
			.. nom
			.. "."
	end
	local cle = cleEssai(nom, player.UserId)
	if string.sub(cle, 1, #PREFIXE_ESSAI) ~= PREFIXE_ESSAI or string.sub(cle, 1, 2) == "P_" then
		return "refusé : clé hors préfixe d'essai (" .. cle .. ")"
	end
	local data = profilAvant()
	local avantJson = HttpService:JSONEncode(data)
	data[MARQUE_MIGRATION] = { nom = nom, prepareLe = os.time(), avant = avantJson }
	-- état attendu après la migration (même logique que DataService.load : migrate puis clampSlots idempotent)
	local attendu = ProfileSchema.deepCopy(HttpService:JSONDecode(avantJson))
	local rep = ProfileSchema.migrate(attendu, contexteEmplacements())
	local poses = 0
	for _, d in attendu.dragons do
		if d.slot ~= nil then
			poses += 1
		end
	end
	local refus: string? = nil
	local store = DataStoreService:GetDataStore(STORE_NAME)
	local ok, err = pcall(function()
		store:UpdateAsync(cle, function(stored: any): any
			refus = nil
			if type(stored) == "table" then
				local lock = stored.lock
				if
					type(lock) == "table"
					and os.time() - (tonumber(lock.time) or 0) < DataService.LOCK_STALE_SECONDS
				then
					refus = ("refusé : verrou de session actif sur %s (serveur %s, posé il y a %d s). Arrêter la session "):format(
						cle,
						tostring(lock.jobId),
						os.time() - (tonumber(lock.time) or 0)
					) .. ("qui la tient ou attendre %d s."):format(DataService.LOCK_STALE_SECONDS)
					return nil
				end
				if type(stored.data) == "table" and stored.data[MARQUE_MIGRATION] == nil then
					refus = "refusé : "
						.. cle
						.. " contient une sauvegarde d'essai qui n'a pas été préparée par cet "
						.. "outil (conservée). Choisir un autre nom."
					return nil
				end
			end
			return { data = data, lock = nil }
		end)
	end)
	if not ok then
		return "erreur DataStore : " .. tostring(err)
	end
	if refus then
		return refus :: string
	end
	return table.concat({
		("préparé : %s (DataStore réel %s) — schéma 2, 21 emplacements, 30 dragons dont 21 posés, %d pièces, R%d"):format(
			cle,
			STORE_NAME,
			data.money,
			data.rebirths
		),
		("attendu après chargement : schéma %d, %d emplacements, 30 dragons, %d posés, %d pièces (+%d remboursées)"):format(
			ProfileSchema.CURRENT,
			attendu.productionSlots,
			poses,
			attendu.money,
			attendu.money - data.money
		),
		"journal attendu : " .. table.concat(rep.applied, " | "),
		('suite : arrêter le test, ServerStorage:SetAttribute("ProfilVierge", "%s"), relancer, puis '):format(nom)
			.. 'Invoke("verifierMigration")',
	}, "\n")
end

local function verifierMigration(): string
	local player = Players:GetPlayers()[1]
	local p = player and Session.profile(player)
	if not player or not p then
		return "pas de profil"
	end
	if not DataService.isTrialKey(player) then
		return "refusé : profil d'essai requis (ProfilVierge = nom préparé)"
	end
	local temoin = p[MARQUE_MIGRATION]
	if type(temoin) ~= "table" or type(temoin.avant) ~= "string" then
		return 'ce profil n\'a pas été préparé par Invoke("preparerMigration", nom) (ProfilVierge = '
			.. tostring(ServerStorage:GetAttribute("ProfilVierge"))
			.. ")"
	end
	local avant = HttpService:JSONDecode(temoin.avant)
	local attendu = ProfileSchema.deepCopy(avant)
	local rep = ProfileSchema.migrate(attendu, contexteEmplacements())
	local lignes, echecs = {}, 0
	local function verifier(okCond: boolean, texte: string)
		if not okCond then
			echecs += 1
		end
		table.insert(lignes, (if okCond then "OK     " else "ÉCHEC  ") .. texte)
	end
	verifier(
		p.schema == ProfileSchema.CURRENT,
		("version %s (attendu %d, avant %s)"):format(tostring(p.schema), ProfileSchema.CURRENT, tostring(avant.schema))
	)
	verifier(
		p.productionSlots == attendu.productionSlots,
		("emplacements %s (avant %s, attendu %s)"):format(
			tostring(p.productionSlots),
			tostring(avant.productionSlots),
			tostring(attendu.productionSlots)
		)
	)
	local achetes = tonumber(p.upgrades and p.upgrades.ProductionSlots) or 0
	verifier(
		achetes == p.productionSlots - GameConfig.Base.StartingProductionSlots,
		("niveau « Dragons producteurs » %d (avant %s)"):format(achetes, tostring(avant.upgrades.ProductionSlots))
	)
	-- dragons : aucun supprimé, aucun modifié
	local manquants, modifies = 0, 0
	for uid, d in avant.dragons do
		local apres = p.dragons[uid]
		if not apres then
			manquants += 1
		elseif
			apres.species ~= d.species
			or apres.level ~= d.level
			or apres.size ~= d.size
			or apres.mutation ~= d.mutation
		then
			modifies += 1
		end
	end
	local n = compterTable(p.dragons)
	verifier(
		n == compterTable(avant.dragons) and manquants == 0 and modifies == 0,
		("dragons %d (avant %d) ; manquants %d ; modifiés %d"):format(
			n,
			compterTable(avant.dragons),
			manquants,
			modifies
		)
	)
	-- posés : au plus le plafond, emplacements uniques et valides, mêmes dragons que la migration attendue
	local poses, doublons, invalides, differents = 0, 0, 0, 0
	local pris: { [number]: boolean } = {}
	for uid, d in p.dragons do
		if d.slot ~= nil then
			poses += 1
			local s = d.slot
			if type(s) ~= "number" or s < 1 or s > p.productionSlots then
				invalides += 1
			elseif pris[s] then
				doublons += 1
			else
				pris[s] = true
			end
			local att = attendu.dragons[uid]
			if not att or att.slot ~= s then
				differents += 1
			end
		end
	end
	verifier(
		poses <= GameConfig.Base.MaxProductionSlots and doublons == 0 and invalides == 0,
		("posés %d (avant 21, plafond %d) ; doublons %d ; invalides %d ; écarts avec la migration attendue %d"):format(
			poses,
			GameConfig.Base.MaxProductionSlots,
			doublons,
			invalides,
			differents
		) .. (if differents > 0 then " (le joueur a pu déplacer des dragons depuis le chargement)" else "")
	)
	verifier(
		compterTable(p.lizards) >= compterTable(avant.lizards) and compterTable(p.eggs) >= compterTable(avant.eggs),
		("lézards %d (avant %d) ; œufs %d (avant %d)"):format(
			compterTable(p.lizards),
			compterTable(avant.lizards),
			compterTable(p.eggs),
			compterTable(avant.eggs)
		)
	)
	-- argent : remboursement des emplacements retirés, une seule fois (les gains depuis le chargement s'ajoutent)
	-- Essai du 2026-12-17 : à la 2e session (idempotence), l'argent contient aussi les gains de la 1re session, ce qui
	-- dépasse vite le remboursement : le contrôle n'est alors qu'indicatif (l'idempotence se lit à l'absence d'une
	-- seconde ligne « [DataService] migration » : la migration v2 -> v3 ne s'applique qu'à un profil de version 2).
	local premiere = temoin.verifieLe == nil
	if premiere then
		temoin.verifieLe = os.time()
	end
	local rembourse = attendu.money - avant.money
	local ecart = (tonumber(p.money) or 0) - attendu.money
	if not premiere then
		table.insert(
			lignes,
			("INFO   argent %s (session suivante : gains des sessions précédentes inclus, contrôle indicatif ; "):format(
				tostring(p.money)
			) .. "vérifier qu'aucune nouvelle ligne « [DataService] migration » n'apparaît dans la sortie)"
		)
	end
	verifier(
		not premiere or (ecart >= 0 and ecart < math.max(1, rembourse)),
		("argent avant %d -> après %s ; remboursement attendu %d ; écart %d (gains depuis le chargement : production, "):format(
			avant.money,
			tostring(p.money),
			rembourse,
			ecart
		) .. "hors ligne ; un écart >= au remboursement = remboursé deux fois)"
	)
	local issues = ProfileSchema.check(p, false)
	verifier(#issues == 0, ("incohérences : %d %s"):format(#issues, table.concat(issues, " | ")))
	table.insert(lignes, "journal (recalculé, identique à la ligne « [DataService] migration » de la sortie) :")
	for _, l in rep.applied do
		table.insert(lignes, "  " .. l)
	end
	table.insert(
		lignes,
		("préparé le %s ; lecture seule %s"):format(
			os.date("!%Y-%m-%d %H:%M:%S UTC", tonumber(temoin.prepareLe) or 0),
			tostring(DataService.readOnly[player.UserId] == true)
		)
	)
	table.insert(
		lignes,
		1,
		if echecs == 0 then "MIGRATION RÉELLE : TOUT EST CONFORME" else `MIGRATION RÉELLE : {echecs} ÉCHEC(S)`
	)
	return table.concat(lignes, "\n")
end

-- ===== Contrôle qualité V248 : journal d'un VRAI nouveau joueur (lecture seule) =====
-- Faits du jeu (Session.fact) et changements du profil relevés deux fois par seconde. Rien n'est donné ni modifié.
local NOMS_FAITS: { [string]: string } = {
	entered_base = "entre dans sa base",
	dragon_placed = "dragon posé dans un habitat",
	orb_produced = "orbe déposée au collecteur (1er lot)",
	lizard_delivered = "lézard livre des orbes à la vente",
	money_changed = "premier revenu (pièces)",
	orb_picked = "orbes ramassées à la main",
	orbs_sold = "vente à la main",
	entered_wild = "entre dans la zone sauvage",
	egg_stolen = "œuf pris dans un nid",
	egg_lost = "œuf perdu (rattrapé)",
	egg_secured = "œuf ramené à la base",
	egg_incubated = "œuf mis à couver",
	egg_hatched = "éclosion",
	rolled = "Roll",
	lizard_bought = "lézard adopté",
	lizard_upgrade = "amélioration des lézards",
	index_opened = "Index ouvert",
}
-- faits répétitifs : seul le premier est un jalon (les suivants sont comptés)
type Journal = {
	t0: number,
	nouveau: boolean,
	jalons: { { t: number, nom: string } },
	vus: { [string]: boolean },
	compte: { [string]: number },
	etat: { slots: number, dragons: number, niveaux: number, rebirths: number, upgrades: { [string]: number } },
}
local journaux: { [number]: Journal } = {}

local function etatProfil(p: any): any
	local niveaux, n = 0, 0
	for _, d in p.dragons do
		n += 1
		niveaux += (tonumber(d.level) or 1) + (tonumber(d.speedLevel) or 0)
	end
	local ups = {}
	for k, v in p.upgrades do
		ups[k] = tonumber(v) or 0
	end
	return {
		slots = tonumber(p.productionSlots) or 0,
		dragons = n,
		niveaux = niveaux,
		rebirths = tonumber(p.rebirths) or 0,
		upgrades = ups,
	}
end

local function nouveauJournal(p: any): Journal
	return {
		t0 = os.clock(),
		nouveau = (tonumber(p.totalEarned) or 0) == 0 and (tonumber(p.orbsSold) or 0) == 0,
		jalons = {},
		vus = {},
		compte = {},
		etat = etatProfil(p),
	}
end

local function journalDe(player: Player): Journal?
	local j = journaux[player.UserId]
	if not j then
		local p = Session.profile(player)
		if not p then
			return nil
		end
		j = nouveauJournal(p)
		journaux[player.UserId] = j
	end
	return j
end

local function jalon(j: Journal, cle: string, nom: string)
	if not j.vus[cle] then
		j.vus[cle] = true
		table.insert(j.jalons, { t = os.clock() - j.t0, nom = nom })
	end
end

local function noterFait(player: Player, event: string, amount: number)
	local j = journalDe(player)
	if not j then
		return
	end
	j.compte[event] = (j.compte[event] or 0) + (if event == "orb_produced" then 1 else amount)
	local nom = NOMS_FAITS[event]
	if nom then
		jalon(j, "fait:" .. event, nom)
	end
end

local function sonderProfils()
	for _, player in Players:GetPlayers() do
		local p = Session.profile(player)
		local j = p and journalDe(player)
		if not p or not j then
			continue
		end
		local avant, apres = j.etat, etatProfil(p)
		for s = avant.slots + 1, apres.slots do
			jalon(j, "habitat" .. s, ("habitat n° %d acheté"):format(s))
		end
		for id, lv in apres.upgrades do
			if id ~= "ProductionSlots" and lv > (avant.upgrades[id] or 0) then
				jalon(j, "amelioration", "première amélioration du panneau (" .. id .. ")")
				jalon(j, "amelioration:" .. id, ("amélioration %s niveau %d"):format(id, lv))
			end
		end
		if apres.niveaux > avant.niveaux and apres.dragons <= avant.dragons then
			jalon(j, "dragonAmeliore", "première amélioration d'un dragon (niveau ou vitesse de vol)")
		end
		if apres.dragons > avant.dragons then
			jalon(j, "dragons" .. apres.dragons, ("dragon n° %d obtenu"):format(apres.dragons))
		end
		if apres.rebirths > avant.rebirths then
			jalon(j, "rebirth" .. apres.rebirths, ("Renaissance %d"):format(apres.rebirths))
		end
		j.etat = apres
	end
end

local function journalTexte(player: Player, mode: string?): string
	local j = journalDe(player)
	local p = Session.profile(player)
	if not j or not p then
		return "pas de profil"
	end
	if mode == "reset" then
		journaux[player.UserId] = nouveauJournal(p)
		return "journal remis à zéro (t = 0 maintenant)"
	end
	local maintenant = os.clock() - j.t0
	-- temps morts : plus de 60 s entre deux jalons (début et instant présent compris)
	local morts = {}
	local prec = 0
	for _, e in j.jalons do
		if e.t - prec > 60 then
			table.insert(morts, { de = prec, a = e.t })
		end
		prec = e.t
	end
	if maintenant - prec > 60 then
		table.insert(morts, { de = prec, a = maintenant, enCours = true })
	end
	if mode == "json" then
		return HttpService:JSONEncode({
			duree = maintenant,
			nouveau = j.nouveau,
			essai = DataService.isTrialKey(player),
			jalons = j.jalons,
			compte = j.compte,
			tempsMorts = morts,
			argent = p.money,
			gagne = p.totalEarned,
			emplacements = p.productionSlots,
		})
	end
	local function mmss(t: number): string
		return ("%02d:%02d"):format(t // 60, math.floor(t % 60))
	end
	local lignes = {
		("Journal nouveau joueur — %s de jeu ; profil %s ; sauvegarde d'essai %s"):format(
			mmss(maintenant),
			if j.nouveau then "NEUF au chargement" else "NON neuf (déjà des gains au chargement)",
			tostring(DataService.isTrialKey(player))
		),
	}
	for _, e in j.jalons do
		table.insert(lignes, ("  %s  %s"):format(mmss(e.t), e.nom))
	end
	local cs = {}
	for k, v in j.compte do
		table.insert(cs, k .. "=" .. v)
	end
	table.sort(cs)
	table.insert(lignes, "Compteurs : " .. table.concat(cs, " "))
	table.insert(
		lignes,
		("État : %d pièces, %d gagnées, %d emplacements, %d dragons"):format(
			p.money,
			p.totalEarned,
			p.productionSlots,
			compterTable(p.dragons)
		)
	)
	if #morts == 0 then
		table.insert(lignes, "Temps morts (> 60 s sans jalon) : aucun")
	else
		for _, m in morts do
			table.insert(
				lignes,
				("Temps mort : %s -> %s (%d s)%s"):format(
					mmss(m.de),
					mmss(m.a),
					math.floor(m.a - m.de),
					if m.enCours then " en cours" else ""
				)
			)
		end
	end
	return table.concat(lignes, "\n")
end

-- ===== Contrôle qualité V248 : instances par base (serveur) =====
type Compte = { [string]: number }
local function compterInstances(racine: Instance): Compte
	local c: Compte = {
		total = 0,
		parties = 0,
		maillages = 0,
		lumieres = 0,
		particules = 0,
		beams = 0,
		trails = 0,
		guis = 0,
		decals = 0,
		sons = 0,
		animes = 0,
	}
	for _, d in racine:GetDescendants() do
		c.total += 1
		if d:IsA("BasePart") then
			c.parties += 1
			if d:IsA("MeshPart") then
				c.maillages += 1
			end
		elseif d:IsA("Light") then
			c.lumieres += 1
		elseif d:IsA("ParticleEmitter") then
			c.particules += 1
		elseif d:IsA("Beam") then
			c.beams += 1
		elseif d:IsA("Trail") then
			c.trails += 1
		elseif d:IsA("SurfaceGui") or d:IsA("BillboardGui") then
			c.guis += 1
		elseif d:IsA("Decal") then
			c.decals += 1
		elseif d:IsA("Sound") then
			c.sons += 1
		elseif d:IsA("AnimationController") or d:IsA("Humanoid") then
			c.animes += 1
		end
	end
	return c
end

local function ligneCompte(nom: string, c: Compte): string
	return ("%-10s total %6d · pièces %5d (maillages %4d) · lumières %3d · particules %3d · Beam %3d · Trail %2d · "):format(
		nom,
		c.total,
		c.parties,
		c.maillages,
		c.lumieres,
		c.particules,
		c.beams,
		c.trails
	) .. ("GUI 3D %3d · décalques %3d · sons %3d · modèles animés %2d"):format(
		c.guis,
		c.decals,
		c.sons,
		c.animes
	)
end

local function mesurePerf(): string
	local lignes = { "mesurePerf (serveur) — instances par base" }
	local monde = workspace:FindFirstChild("Monde")
	for b = 1, 4 do
		local base = monde and monde:FindFirstChild("Base" .. b)
		if base then
			local dragons, lezards = 0, 0
			for _, s in base:GetChildren() do
				if string.match(s.Name, "^Perchoir%d+$") and s:GetAttribute("DragonSpecies") then
					dragons += 1
				end
			end
			local tr = base:FindFirstChild("Travailleurs")
			lezards = if tr then #tr:GetChildren() else 0
			table.insert(lignes, ligneCompte("Base" .. b, compterInstances(base)))
			table.insert(
				lignes,
				("           propriétaire %s · Renaissances %s · dragons à dessiner %d · lézards à dessiner %d"):format(
					tostring(base:GetAttribute("OwnerUserId") or "-"),
					tostring(base:GetAttribute("Rebirths") or 0),
					dragons,
					lezards
				)
			)
		end
	end
	-- autres grands ensembles du monde (biomes, village...) : les 10 plus lourds
	local autres = {}
	for _, enfant in workspace:GetChildren() do
		if enfant ~= monde and not enfant:IsA("Terrain") and not enfant:IsA("Camera") then
			table.insert(autres, { nom = enfant.Name, c = compterInstances(enfant) })
		end
	end
	if monde then
		for _, enfant in monde:GetChildren() do
			if not string.match(enfant.Name, "^Base%d$") then
				table.insert(autres, { nom = "Monde." .. enfant.Name, c = compterInstances(enfant) })
			end
		end
	end
	table.sort(autres, function(a, b)
		return a.c.total > b.c.total
	end)
	table.insert(lignes, "Autres ensembles (10 plus lourds) :")
	for i = 1, math.min(10, #autres) do
		table.insert(lignes, ligneCompte(string.sub(autres[i].nom, 1, 24), autres[i].c))
	end
	table.insert(lignes, ligneCompte("workspace", compterInstances(workspace)))
	-- cadence du serveur sur 2 s
	local images, t0 = 0, os.clock()
	local conn = RunService.Heartbeat:Connect(function()
		images += 1
	end)
	task.wait(2)
	conn:Disconnect()
	table.insert(
		lignes,
		("Serveur : %.1f Hz (Heartbeat sur 2 s). Dragons, lézards et vortex sont dessinés par le CLIENT : "):format(
			images / (os.clock() - t0)
		) .. "lancer tools/studio/mesure_perf_client.luau pour les images/s."
	)
	return table.concat(lignes, "\n")
end

function StudioTestHook.start()
	local fn = Instance.new("BindableFunction")
	fn.Name = "StudioTest"
	-- V248 : journal du nouveau joueur. Chaîné devant le branchement d'AssistanceService (démarré avant ce crochet).
	local faitOriginal = Session.onFact
	Session.onFact = function(player: Player, event: string, amount: number)
		pcall(noterFait, player, event, amount)
		if faitOriginal then
			faitOriginal(player, event, amount)
		end
	end
	DataService.Loaded.Event:Connect(function(player: Player, p)
		journaux[player.UserId] = nouveauJournal(p)
	end)
	Players.PlayerRemoving:Connect(function(player)
		journaux[player.UserId] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(0.5)
			pcall(sonderProfils)
		end
	end)
	fn.OnInvoke = function(command: string, userId: number?)
		local arg: any = userId
		if command == "preparerMigration" then
			return preparerMigration(arg)
		elseif command == "verifierMigration" then
			return verifierMigration()
		elseif command == "journalNouveauJoueur" then
			local player = Players:GetPlayers()[1]
			return if player then journalTexte(player, if type(arg) == "string" then arg else nil) else "aucun joueur"
		elseif command == "mesurePerf" then
			return mesurePerf()
		end
		if command == "limiterDragons" then
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			if not profile or not DataService.isTrialKey(player) then
				return "refusé : profil d'essai requis"
			end
			for uid, d in misDeCote do -- toujours restituer d'abord
				profile.dragons[uid] = d
			end
			table.clear(misDeCote)
			local n = tonumber(userId) or 0
			if n > 0 then
				local libres = {}
				local total = 0
				for uid, d in profile.dragons do
					total += 1
					if d.slot == nil then
						table.insert(libres, uid)
					end
				end
				table.sort(libres)
				local i = 1
				while total > n and i <= #libres do
					misDeCote[libres[i]] = profile.dragons[libres[i]]
					profile.dragons[libres[i]] = nil
					total -= 1
					i += 1
				end
			end
			Session.sync(player)
			local reste = 0
			for _ in profile.dragons do
				reste += 1
			end
			return `{reste} dragons dans le profil`
		elseif command == "remplirDragons" then
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			if not profile or not DataService.isTrialKey(player) then
				return "refusé : profil d'essai requis"
			end
			local cible = math.clamp(tonumber(userId) or 0, 0, 5000)
			local especes, tailles, mutations =
				sortedKeys(Catalog.Dragons), sortedKeys(Catalog.Sizes), sortedKeys(Catalog.Mutations)
			local total = 0
			for _ in profile.dragons do
				total += 1
			end
			local t0, k = os.clock(), total
			while total < cible do
				k += 1
				local uid = BaseService.createDragon(
					profile,
					especes[(k * 7) % #especes + 1],
					tailles[(k * 3) % #tailles + 1],
					mutations[(k * 5) % #mutations + 1]
				)
				if not uid then
					break
				end
				total += 1
			end
			local dt = os.clock() - t0
			Session.sync(player)
			-- taille de la sauvegarde encodée (limite DataStore : 4 Mo par clé)
			local octets = #HttpService:JSONEncode(profile)
			return string.format(
				"%d dragons dans le profil (création %.0f ms, sauvegarde %.1f Ko)",
				total,
				dt * 1000,
				octets / 1024
			)
		elseif command == "fillBase" then
			local player = if userId then Players:GetPlayerByUserId(userId) else Players:GetPlayers()[1]
			return if player then fillBase(player) else "aucun joueur"
		elseif command == "upgrade" then
			-- Invoke("upgrade", "Strength=10") : fixe un niveau d'amélioration (tests de transport/poursuite)
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			local name, lvl = string.match(tostring(userId), "^(%w+)=(%d+)$")
			if not profile or not name then
				return "usage : upgrade Nom=niveau"
			end
			profile.upgrades[name] = tonumber(lvl)
			Session.sync(player)
			return `{name} = {lvl} ; force {Session.strength(profile)} ; bonus vitesse {Session.speedBonus(profile)}`
		elseif command == "indexCat" then
			-- Invoke("indexCat", "Commun") : découvre toute une catégorie d'Index (rareté, lizards, mutations,
			-- sizes) puis renvoie les bonus ; Invoke("indexCat", "reset") vide l'Index.
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			if not profile then
				return "aucun joueur"
			end
			local which = tostring(userId)
			if which == "reset" then
				for kind in profile.index do
					profile.index[kind] = {}
				end
				Session.discover(profile, "eggs", "__reset") -- invalide le cache des bonus
				profile.index.eggs = {}
			else
				local cat = Catalog.indexCatalog()
				if cat[which] then
					for _, id in cat[which] do
						Session.discover(profile, which, id)
					end
				else
					for _, d in Catalog.DragonList do
						if d.rarity == which then
							Session.discover(profile, "dragons", d.id)
						end
					end
				end
			end
			Session.sync(player)
			local b = Session.indexBonus(profile)
			return string.format(
				"argent %+.0f%% vitesse %+.0f%% chance %+.0f%% force %+.0f%% incub %+.0f%% récolte %+.0f%% prod %+.0f%% | force=%.1f vitesse=%.1f vente x%.3f",
				b.money * 100,
				b.speed * 100,
				b.luck * 100,
				b.strength * 100,
				b.incubation * 100,
				b.harvest * 100,
				b.production * 100,
				Session.strength(profile),
				GameConfig.Player.BaseWalkSpeed + Session.speedBonus(profile),
				Session.sellMultiplier(player, profile)
			)
		elseif command == "item" then
			-- Invoke("item", "FioleOr=3") : donne des fioles de mutation (les sources en jeu viennent en phase 9+)
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			local id, n = string.match(tostring(userId), "^(%w+)=(%d+)$")
			if not profile or not id or not Catalog.MutationItems[id] then
				return "usage : item FioleOr=3"
			end
			profile.items = profile.items or {}
			profile.items[id] = (profile.items[id] or 0) + tonumber(n) :: number
			Session.sync(player)
			return `{id} = {profile.items[id]}`
		elseif command == "mutShowcase" then
			-- Invoke("mutShowcase", "Braisillon") : la même espèce avec les 8 mutations, alignée au village (captures)
			local ModelFactory = require(game.ReplicatedStorage.Shared.Util.ModelFactory)
			local Layout = require(game.ReplicatedStorage.Shared.Config.Layout)
			local old = workspace:FindFirstChild("VitrineMutations")
			if old then
				old:Destroy()
			end
			local folder = Instance.new("Folder")
			folder.Name = "VitrineMutations"
			local sp = Catalog.Dragons[tostring(userId)] or Catalog.DragonList[1]
			for i, m in Catalog.MutationList do
				local model = ModelFactory.dragon(sp :: any, m.id)
				-- village compact : alignés au nord de l'avenue des classements, tournés vers la place
				model:PivotTo(CFrame.new(-42 + (i - 1) * 12, 3, Layout.PlazaCenter.Z + 112))
				model.Parent = folder
			end
			folder.Parent = workspace
			return "vitrine : " .. sp.name
		elseif command == "egg" then
			-- Invoke("egg", "OeufPrairie") : un œuf dans l'inventaire (contenu tiré par le vrai EggService)
			local EggService = require(script.Parent.Services.EggService)
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			local c = EggService.rollContent(tostring(userId))
			if not profile or not c then
				return "usage : egg OeufPrairie"
			end
			local uid = DataService.newUid(profile)
			profile.eggs[uid] = {
				eggId = c.eggId,
				rarity = c.rarity,
				size = c.size,
				species = c.species,
				mutation = c.mutation,
				rarityHint = c.rarity,
				state = "inventory",
			}
			Session.sync(player)
			return `œuf {uid} : {c.eggId} {c.rarity} {c.size} mutation tirée {c.mutation}`
		elseif command == "ripen" then
			-- Invoke("ripen") : les œufs en incubation sont prêts tout de suite (test d'éclosion)
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			local n = 0
			for _, e in (profile and profile.eggs or {}) do
				if e.state == "incubating" then
					e.startedAt = os.time() - (e.required or 0) - 1 -- l'éclosion lit startedAt + required
					e.readyAt = os.time() - 1
					n += 1
				end
			end
			return `{n} œuf(s) prêt(s)`
		elseif command == "dragon" then
			-- Invoke("dragon", "Braisillon=Normal") : crée un dragon (taille Moyen) via le vrai BaseService
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			local sp, mut = string.match(tostring(userId), "^(%w+)=(%w+)$")
			if not profile or not sp then
				return "usage : dragon Espece=Mutation"
			end
			local uid = BaseService.createDragon(profile, sp, "Moyen", mut :: string)
			BaseService.refreshSlots(player)
			Session.sync(player)
			return `dragon {uid} : {sp} {mut}`
		elseif command == "ride" then
			-- Invoke("ride", "Braisillon") : dragon Grand de l'espèce en monture, TOUTES les selles offertes (test)
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			if not profile then
				return "aucun joueur"
			end
			for _, z in GameConfig.Saddles do
				profile.saddles[z.id] = true
			end
			-- Invoke("ride", "Braisillon=Cuir") : selle choisie (Royale par défaut)
			local req = string.split(tostring(userId), "=")
			profile.saddle = req[2] or "Royale"
			local uid = BaseService.createDragon(profile, req[1], "Grand", req[3] or "Normal")
			if not uid then
				return "espèce inconnue"
			end
			local Mount = require(script.Parent.Services.MountService) :: any
			Mount.dismount(player)
			local ok, why = Mount.setRole(player, uid, "mount")
			if ok then
				ok, why = Mount.mount(player)
			end
			Session.sync(player)
			return `monture {uid} : {ok} {why or ""}`
		elseif command == "noSaddles" then
			-- Invoke("noSaddles") : retire toutes les selles (test d'achat réel)
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			if not profile then
				return "aucun joueur"
			end
			profile.saddles, profile.saddle = {}, ""
			Session.sync(player)
			return "selles retirées"
		elseif command == "chase" then
			-- état des poursuites : gardiens en chasse (biome, position Z) et porteur (biome, sécurisé)
			local out = {}
			for _, g in workspace:GetDescendants() do
				if g:IsA("BasePart") and g:GetAttribute("Guardian") and g:GetAttribute("Chasing") then
					table.insert(out, `G{g:GetAttribute("Guardian")}@z{math.floor(g.Position.Z)}`)
				end
			end
			for _, p in Players:GetPlayers() do
				local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
				table.insert(
					out,
					`{p.Name}: z{if r then math.floor(r.Position.Z) else "?"} œuf={tostring(
						p:GetAttribute("CarryingEgg")
					)} sécurisé={tostring(p:GetAttribute("EggSecured"))}`
				)
			end
			return table.concat(out, " | ")
		elseif command == "voleur" then
			-- Invoke("voleur", "3=1=200") : voleur de TEST (personnage sans compte) au nid 1 du biome 3 ; il vole l'œuf
			-- par le vrai EggService.pickUp puis court vers le village. 3e nombre : durée max en secondes.
			-- État lisible dans workspace.VoleurTest<n> (attributs Etat, Z).
			local EggService = require(script.Parent.Services.EggService) :: any
			local req = string.split(tostring(userId), "=")
			local biome, index = tonumber(req[1]) or 1, tonumber(req[2]) or 1
			local tag = tonumber(req[4]) or index -- 4e nombre : numéro du voleur (plusieurs voleurs d'un même nid)
			local nest = EggService.nestAt(biome, index)
			if not nest or not nest.model then
				return "nid vide"
			end
			local rig = Players:CreateHumanoidModelFromDescription(
				Instance.new("HumanoidDescription"),
				Enum.HumanoidRigType.R15
			)
			rig.Name = "VoleurTest" .. tag
			local hum = rig:FindFirstChildOfClass("Humanoid") :: Humanoid
			hum.WalkSpeed = GameConfig.Player.BaseWalkSpeed
			rig.Parent = workspace
			local p = nest.part.Position
			rig:PivotTo(CFrame.new(p.X - math.sign(p.X) * 12, 5, p.Z))
			local root = rig:FindFirstChild("HumanoidRootPart") :: BasePart
			root:SetNetworkOwner(nil)
			-- faux joueur : mêmes champs que ceux lus par EggService, aucun profil ni sauvegarde
			local fake = {
				Name = rig.Name,
				UserId = -tag,
				Parent = Players,
				Character = rig,
				SetAttribute = function(_, k: string, v: any)
					rig:SetAttribute(k, v)
				end,
				GetAttribute = function(_, k: string)
					return rig:GetAttribute(k)
				end,
			} :: any
			local notify = Session.notify
			Session.notify = function(who: any, kind: string, text: string)
				if typeof(who) == "Instance" then
					notify(who :: any, kind, text)
				else
					rig:SetAttribute("Etat", text)
				end
			end
			Session.Volatile[fake] = { baseIndex = 0, stunnedUntil = 0, friendCount = 0, joinedAt = os.time() } :: any
			task.wait(0.5)
			EggService.pickUp(fake, nest)
			local stop = os.clock() + (tonumber(req[3]) or 120)
			rig:GetAttributeChangedSignal("Deconnecter"):Connect(function()
				-- déconnexion simulée : même traitement que PlayerRemoving, puis le personnage disparaît
				EggService.simulateLeave(fake)
				Session.Volatile[fake] = nil
				rig:Destroy()
			end)
			task.spawn(function()
				while os.clock() < stop and rig.Parent and root.Position.Z < -190 do
					hum:MoveTo(Vector3.new(0, root.Position.Y, math.min(root.Position.Z + 30, -180)))
					task.wait(0.3)
				end
				rig:SetAttribute("Arrive", root.Position.Z >= -200)
				task.wait(8)
				if rig.Parent then
					EggService.finishTestThief(fake)
				end
				Session.Volatile[fake] = nil
				rig:Destroy()
			end)
			return `{rig.Name} : œuf en main {tostring(rig:GetAttribute("CarryingEgg"))}`
		elseif command == "campagne" then
			-- CQ phase 1 (poursuites) : Invoke("campagne", json) lance en tâche de fond une série de lots ; chaque lot fait
			-- courir au plus UN voleur par biome (un gardien ne poursuit que les voleurs de son biome : lots indépendants).
			-- Essai : { b, nid, taille, force, vit, entr, traj = "centre"|"bord"|"zigzag", regle, rep }. Les vitesses
			-- viennent des VRAIES formules du jeu (Session/EggService) : libre = 18 + vit × 0,6 + entraînement ;
			-- avec l'œuf = libre × facteur de portage (poids de la taille, force). Résultats : ServerStorage attributs
			-- « CampagneEtat » et « CampagneResultats » (JSON). Invoke("campagne", "stop") arrête après le lot en cours.
			if tostring(userId) == "stop" then
				ServerStorage:SetAttribute("CampagneStop", true)
				return "arrêt demandé"
			end
			local EggService = require(script.Parent.Services.EggService) :: any
			local Economy = require(Shared.Logic.Economy)
			local SpeedBonus = require(Shared.Logic.SpeedBonus)
			local Layout = require(Shared.Config.Layout)
			local lots = HttpService:JSONDecode(tostring(userId)) :: { { any } }
			ServerStorage:SetAttribute("CampagneStop", nil)
			local results: { any } = {}
			local notify = Session.notify
			Session.notify = function(who: any, kind: string, text: string)
				if typeof(who) == "Instance" then
					notify(who :: any, kind, text)
				end
			end
			local function course(e: any, tag: number): { [string]: any }
				local size = Catalog.Sizes[e.taille]
				local eg = GameConfig.Eggs
				local bal = GameConfig.Balance.Profiles[GameConfig.Balance.Active]
				local libre = GameConfig.Player.BaseWalkSpeed
					+ e.vit * GameConfig.Upgrades.Speed.PerLevel
					+ SpeedBonus.trainingFlat(e.entr or 0, GameConfig.Training :: any)
				local facteur = Economy.carrySpeedFactorF(
					size.weightKg,
					5 + e.force * GameConfig.Upgrades.Strength.PerLevel,
					eg.CarrySpeedPenaltyPerKg,
					eg.MinCarrySpeedFactor,
					bal.CarryFloor[e.taille] or 0,
					e.force,
					GameConfig.Upgrades.Strength.Max,
					bal.FloorStrengthRelief
				)
				local rec: { [string]: any } = {}
				for k, v in e do
					rec[k] = v
				end
				rec.vLibre, rec.vPorte = libre, libre * facteur
				local nest = EggService.nestAt(e.b, e.nid)
				if not nest or not nest.model then
					rec.resultat = "nid vide"
					return rec
				end
				local rig = Players:CreateHumanoidModelFromDescription(
					Instance.new("HumanoidDescription"),
					Enum.HumanoidRigType.R15
				)
				rig.Name = "VoleurCampagne" .. tag
				local hum = rig:FindFirstChildOfClass("Humanoid") :: Humanoid
				rig.Parent = workspace
				local p = nest.part.Position
				local side = if p.X >= 0 then 1 else -1
				rig:PivotTo(CFrame.new(p.X - side * 12, 5, p.Z))
				local root = rig:FindFirstChild("HumanoidRootPart") :: BasePart
				root:SetNetworkOwner(nil)
				local fake = {
					Name = rig.Name,
					UserId = -1000 - tag,
					Parent = Players,
					Character = rig,
					SetAttribute = function(_, k: string, v: any)
						rig:SetAttribute(k, v)
					end,
					GetAttribute = function(_, k: string)
						return rig:GetAttribute(k)
					end,
				} :: any
				Session.Volatile[fake] = {
					baseIndex = 0,
					stunnedUntil = 0,
					friendCount = 0,
					joinedAt = os.time(),
					adminSpeed = libre,
				} :: any
				task.wait(0.5)
				EggService.pickUp(fake, nest)
				if not rig:GetAttribute("CarryingEgg") then
					rec.resultat = "prise refusée"
					Session.Volatile[fake] = nil
					rig:Destroy()
					return rec
				end
				hum.WalkSpeed = rec.vPorte
				local g = EggService.testGuardianPart(e.b)
				local t0 = os.clock()
				local minD = math.huge
				local blocages: { { x: number, z: number, t: number } } = {}
				local hist: { { t: number, p: Vector3 } } = {}
				local function cibleX(z: number): number
					if e.traj == "bord" then
						return side * 28
					elseif e.traj == "zigzag" then
						return 28 * math.sin(z / 90)
					end
					return 0
				end
				local fin = "temps dépassé"
				while os.clock() - t0 < (e.max or 240) do
					local pos = root.Position
					if not rig:GetAttribute("CarryingEgg") then
						fin = "attrapé"
						rec.biomeCapture = Layout.biomeAt(pos)
						break
					end
					if pos.Z >= -200 then
						fin = "échappé"
						break
					end
					local z = pos.Z + 30
					hum:MoveTo(Vector3.new(cibleX(z), pos.Y, math.min(z, -180)))
					if g then
						minD = math.min(
							minD,
							(Vector3.new(g.Position.X, 0, g.Position.Z) - Vector3.new(pos.X, 0, pos.Z)).Magnitude
						)
					end
					table.insert(hist, { t = os.clock(), p = pos })
					while #hist > 0 and os.clock() - hist[1].t > 2 do
						local old = table.remove(hist, 1) :: { t: number, p: Vector3 }
						if (pos - old.p).Magnitude < 2 then
							local deja = false
							for _, b in blocages do
								deja = deja or (math.abs(b.x - pos.X) < 10 and math.abs(b.z - pos.Z) < 10)
							end
							if not deja then
								table.insert(
									blocages,
									{ x = math.floor(pos.X), z = math.floor(pos.Z), t = math.floor(os.clock() - t0) }
								)
							end
							hum.Jump = true
						end
					end
					task.wait(0.2)
				end
				rec.resultat, rec.duree, rec.distMin = fin, math.floor((os.clock() - t0) * 10) / 10, math.floor(minD)
				if #blocages > 0 then
					rec.blocages = blocages
				end
				EggService.finishTestThief(fake)
				Session.Volatile[fake] = nil
				rig:Destroy()
				return rec
			end
			task.spawn(function()
				for i, lot in lots do
					if ServerStorage:GetAttribute("CampagneStop") then
						break
					end
					local regle = lot[1] and lot[1].regle
					workspace:SetAttribute("RegleGardien", regle)
					for _, e in lot do
						EggService.testReset(e.b)
					end
					local deadline = os.clock() + 25
					repeat
						task.wait(1)
						local plein = true
						for _, e in lot do
							local n = EggService.nestAt(e.b, e.nid)
							plein = plein and n ~= nil and n.model ~= nil
						end
					until plein or os.clock() > deadline
					ServerStorage:SetAttribute("CampagneEtat", `lot {i}/{#lots} en cours`)
					local restants = #lot
					for k, e in lot do
						task.spawn(function()
							local ok, rec = pcall(course, e, i * 100 + k)
							table.insert(
								results,
								if ok then rec else { b = e.b, resultat = "erreur", detail = tostring(rec) }
							)
							restants -= 1
						end)
					end
					while restants > 0 do
						task.wait(0.5)
					end
					ServerStorage:SetAttribute("CampagneResultats", HttpService:JSONEncode(results))
				end
				Session.notify = notify
				ServerStorage:SetAttribute("CampagneEtat", `terminé : {#results} essais`)
			end)
			return `campagne lancée : {#lots} lots`
		elseif command == "securite" then
			-- CQ phase 1 : tests de sécurité RÉELS sur les vrais services (aucun profil touché : faux voleurs sans
			-- sauvegarde ; le joueur de Studio n'est que déplacé). Renvoie un rapport ligne par ligne.
			local EggService = require(script.Parent.Services.EggService) :: any
			local MoveWatch = require(script.Parent.Services.MoveWatchService) :: any
			local Layout = require(Shared.Config.Layout)
			local lignes: { string } = {}
			local function note(ok: boolean, txt: string)
				table.insert(lignes, (if ok then "OK   " else "ÉCHEC ") .. txt)
			end
			local n = 0
			local function voleur(biome: number, nid: number, uid: number?): (any, Model)
				n += 1
				local nest = EggService.nestAt(biome, nid)
				local rig = Players:CreateHumanoidModelFromDescription(
					Instance.new("HumanoidDescription"),
					Enum.HumanoidRigType.R15
				)
				rig.Name = "VoleurSecurite" .. n
				rig.Parent = workspace
				local p = nest.part.Position
				rig:PivotTo(CFrame.new(p.X - (if p.X >= 0 then 1 else -1) * 8, 5, p.Z))
				local fake = {
					Name = rig.Name,
					UserId = uid or (-2000 - n),
					Parent = Players,
					Character = rig,
					SetAttribute = function(_, k: string, v: any)
						rig:SetAttribute(k, v)
					end,
					GetAttribute = function(_, k: string)
						return rig:GetAttribute(k)
					end,
				} :: any
				Session.Volatile[fake] = {
					baseIndex = 0,
					stunnedUntil = 0,
					friendCount = 0,
					joinedAt = os.time(),
					adminSpeed = 18,
				} :: any
				return fake, rig
			end
			local function fin(fake: any, rig: Model)
				pcall(EggService.finishTestThief, fake)
				Session.Volatile[fake] = nil
				rig:Destroy()
			end
			local function attendreNid(b: number, i: number): boolean
				for _ = 1, 40 do
					local nest = EggService.nestAt(b, i)
					if nest and nest.model then
						return true
					end
					task.wait(0.5)
				end
				return false
			end
			local notifyAvant = Session.notify
			Session.notify = function() end
			local ok, err = pcall(function()
				-- 1. deux voleurs prennent le même œuf dans la même image
				EggService.testReset(2)
				if attendreNid(2, 1) then
					local a, ra = voleur(2, 1)
					local b, rb = voleur(2, 1)
					task.wait(0.3)
					local nest = EggService.nestAt(2, 1)
					task.spawn(EggService.pickUp, a, nest)
					task.spawn(EggService.pickUp, b, nest)
					task.wait(0.2)
					local nb = (if ra:GetAttribute("CarryingEgg") then 1 else 0)
						+ (if rb:GetAttribute("CarryingEgg") then 1 else 0)
					note(nb == 1, `prise simultanée du même œuf : {nb} porteur(s) (attendu 1)`)
					-- 2. déconnexion du porteur : l'œuf revient au nid, aucun double
					local porteur = if ra:GetAttribute("CarryingEgg") then a else b
					EggService.simulateLeave(porteur)
					task.wait(0.2)
					note(nest.model == nil, "déconnexion avec l'œuf : le nid reste vide pendant le retour")
					local revenu = attendreNid(2, 1)
					note(revenu, `l'œuf revient au nid ({GameConfig.Eggs.DropReturnSeconds} s prévus)`)
					-- 3. reconnexion rapide (même identifiant) : l'ancien porteur ne tient plus rien, le nouveau peut voler
					local c, rc = voleur(2, 1, porteur.UserId)
					task.wait(0.3)
					EggService.pickUp(c, EggService.nestAt(2, 1))
					note(
						rc:GetAttribute("CarryingEgg") == true
							and not (if porteur == a then ra else rb):GetAttribute("CarryingEgg"),
						"reconnexion rapide : un seul œuf porté, par la nouvelle session"
					)
					-- 4. double déconnexion (départ signalé deux fois) : aucune erreur, aucun œuf en double
					local ok2 = pcall(function()
						EggService.simulateLeave(c)
						EggService.simulateLeave(c)
					end)
					note(ok2, "départ signalé deux fois : aucune erreur")
					note(attendreNid(2, 1), "après le double départ : un seul œuf, revenu au nid")
					fin(a, ra)
					fin(b, rb)
					fin(c, rc)
				else
					note(false, "nid 2-1 jamais rempli (tests 1 à 4 non faits)")
				end
				-- 5. téléportations voulues par le jeu et grande vitesse donnée par le serveur (joueur de Studio)
				local pl = Players:GetPlayers()[1]
				local root = pl and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
				local hum = pl and pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
				local v = pl and Session.Volatile[pl]
				if pl and root and hum and v then
					local avant = tonumber(pl:GetAttribute("MouvementSignalements")) or 0
					local j0 = #MoveWatch.Journal
					local vitesseAvant = hum.WalkSpeed
					for _ = 1, 3 do
						pl.Character:PivotTo(Layout.WildSpawn * CFrame.Angles(0, math.pi, 0))
						task.wait(0.6)
						pl.Character:PivotTo(BaseService.homeCFrame(v.baseIndex))
						task.wait(0.6)
					end
					-- téléportation courte (moins de 60 studs) deux fois de suite
					pl.Character:PivotTo(root.CFrame * CFrame.new(0, 0, -40))
					task.wait(0.5)
					pl.Character:PivotTo(root.CFrame * CFrame.new(0, 0, -40))
					task.wait(1.5)
					-- vitesse de monture accordée par le serveur (60 studs/s) pendant 6 s
					hum.WalkSpeed = GameConfig.Mounts.MaxSpeed
					local depart = root.Position
					hum:MoveTo(depart + Vector3.new(0, 0, -400))
					task.wait(6)
					local parcouru = (root.Position - depart).Magnitude
					hum.WalkSpeed = vitesseAvant
					pl.Character:PivotTo(BaseService.homeCFrame(v.baseIndex))
					task.wait(1)
					local apres = tonumber(pl:GetAttribute("MouvementSignalements")) or 0
					local journal = {}
					for i = j0 + 1, #MoveWatch.Journal do
						table.insert(journal, MoveWatch.Journal[i])
					end
					note(
						apres == avant,
						`téléportations du jeu (7) + course à 60 studs/s ({math.floor(parcouru)} studs) : {apres - avant} signalement(s)`
					)
					if #journal > 0 then
						table.insert(lignes, "     journal : " .. table.concat(journal, " | "))
					end
				else
					note(false, "aucun joueur de Studio : test 5 non fait")
				end
			end)
			Session.notify = notifyAvant
			if not ok then
				note(false, "erreur : " .. tostring(err))
			end
			return table.concat(lignes, "\n")
		elseif command == "vitesse" then
			-- Invoke("vitesse") : état de l'entraînement et des explorateurs (phase 9), vitesse réelle calculée
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			if not profile then
				return "aucun joueur"
			end
			local roles = {}
			for uid, l in profile.lizards do
				table.insert(roles, `{uid}:{l.species}:{l.role or "recolte"}:{l.level or 0}`)
			end
			table.sort(roles)
			local t = profile.training or {}
			return string.format(
				"argent=%d palier=%s progres=%.1f paye=%s | places explo=%d bonus explo=%.4f | vitesse libre=%.2f | %s",
				profile.money,
				tostring(t.level),
				t.progress or 0,
				tostring(t.unlocked),
				profile.explorerSlots or 0,
				Session.explorerBonus(profile, false),
				Session.freeSpeed(player),
				table.concat(roles, " ")
			)
		elseif command == "oeufs" then
			-- Invoke("oeufs", "2") : bilan des nids et des gardiens du biome 2 (aucun œuf dupliqué ni perdu)
			local EggService = require(script.Parent.Services.EggService) :: any
			return EggService.audit(tonumber(tostring(userId)) or 1)
		elseif command == "fillOthers" then
			return fillOthers()
		elseif command == "stats" then
			return stats()
		elseif command == "grant" then
			local player = Players:GetPlayers()[1]
			if player and typeof(userId) == "number" then
				Session.addMoney(player, userId, "studio")
				Session.sync(player)
				return "crédité " .. tostring(userId)
			end
			return "aucun joueur"
		elseif command == "profile" then
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			if not profile then
				return "pas de profil"
			end
			local ups = {}
			for k, v in profile.upgrades do
				table.insert(ups, k .. "=" .. tostring(v))
			end
			table.sort(ups)
			local ds = {}
			for _, d in profile.dragons do
				table.insert(
					ds,
					("%s(niv%d,vol%d,slot%s)"):format(d.species, d.level or 1, d.speedLevel or 0, tostring(d.slot))
				)
			end
			local liz = 0
			for _ in profile.lizards do
				liz += 1
			end
			return ("argent=%d emplacements=%d rebirths=%d lezards=%d | %s | %s"):format(
				profile.money,
				profile.productionSlots,
				profile.rebirths,
				liz,
				table.concat(ups, ","),
				table.concat(ds, " ")
			)
		elseif command == "snapshot" then
			local player = Players:GetPlayers()[1]
			local p = player and Session.profile(player)
			if not p then
				return "pas de profil"
			end
			local ds = {}
			for uid, d in p.dragons do
				table.insert(
					ds,
					("%s:%s/niv%d/vol%d/%s/%s/slot%s"):format(
						uid,
						d.species,
						d.level or 1,
						d.speedLevel or 0,
						tostring(d.mutation),
						tostring(d.size),
						tostring(d.slot)
					)
						.. (if d.role then "/" .. d.role else "")
						.. (if d.locked then "/verrou" else "")
				)
			end
			table.sort(ds)
			local idx = {}
			for kind, t in p.index do
				table.insert(idx, kind .. "=" .. #sortedKeys(t))
			end
			table.sort(idx)
			local lz = {}
			for uid, l in p.lizards do
				table.insert(lz, uid .. ":" .. tostring(l.species or l.id or "?") .. (if l.active then "*" else ""))
			end
			table.sort(lz)
			local eg = {}
			for uid, e in p.eggs do
				table.insert(
					eg,
					("%s:%s/%s/pret-dans-%ds"):format(
						uid,
						tostring(e.state),
						tostring(e.eggId or e.rarity),
						math.floor((e.readyAt or 0) - os.time())
					)
				)
			end
			table.sort(eg)
			local ups = {}
			for k, v in p.upgrades do
				table.insert(ups, k .. "=" .. tostring(v))
			end
			table.sort(ups)
			return HttpService:JSONEncode({
				money = p.money,
				slots = p.productionSlots,
				rebirths = p.rebirths,
				upgrades = table.concat(ups, ","),
				dragons = ds,
				lizards = lz,
				eggs = eg,
				collector = p.collector,
				saddle = p.saddle,
				saddles = table.concat(sortedKeys(p.saddles), ","),
				items = p.items,
				index = table.concat(idx, ","),
				lastSeenAgo = os.time() - (p.lastSeen or 0),
				nextUid = p.nextUid,
			})
		elseif command == "export" then
			-- Enregistrement brut (DataStore RÉEL si l'accès API est actif, sinon mémoire)
			return DataService.studioRaw("P_" .. tostring(userId or Players:GetPlayers()[1].UserId))
		elseif command == "kick" then
			local player = Players:GetPlayers()[1]
			if player then
				player:Kick("Test de déconnexion (Studio)")
				return "déconnecté"
			end
			return "aucun joueur"
		elseif command == "foreignLock" then
			local player = Players:GetPlayers()[1]
			local key = "P_" .. tostring(if player then player.UserId else 0)
			local res = DataService.studioRaw(key, function(stored)
				stored.lock = { jobId = "AUTRE_SERVEUR", time = os.time() - (userId or 0) }
				return stored
			end)
			return if res then "verrou étranger posé" else "pas de sauvegarde"
		elseif command == "failWrites" then
			DataService.debug.failWrites = userId or 1
			return "prochaines écritures en échec : " .. tostring(DataService.debug.failWrites)
		elseif command == "crash" then
			-- Fermeture inattendue simulée : plus aucune écriture (ni départ, ni BindToClose), verrou laissé en place
			DataService.debug.frozen = true
			for _, p in Players:GetPlayers() do
				p:Kick("Test : fermeture inattendue du serveur (Studio)")
			end
			return "serveur gelé, joueurs expulsés sans sauvegarde"
		elseif command == "aventurePiste" then
			-- 2026-12-18 nuit : XP de piste pendant une VRAIE poursuite (profil d'essai) : vrai ramassage d'un œuf par
			-- EggService.pickUp (biome 1, nid 1), le joueur garde l'œuf N secondes (défaut 12) ; avant / après lus
			-- dans le vrai profil. Le transport et la remise de l'œuf restent ceux du jeu (rien n'est simulé ici).
			local EggService = require(script.Parent.Services.EggService) :: any
			local player = Players:GetPlayers()[1]
			local v = player and Session.Volatile[player] :: any
			local profile = player and Session.profile(player)
			local char = player and player.Character
			if not (v and profile and char) then
				return "aucun joueur prêt"
			end
			local duree = tonumber(tostring(userId)) or 12
			local function etat(): string
				local e = profile.piste or {}
				return `niveau {tostring(e.level)} progrès {string.format("%.3f", tonumber(e.progress) or 0)}`
			end
			local avant = etat()
			EggService.testReset(1)
			local nest
			for _ = 1, 40 do
				nest = EggService.nestAt(1, 1)
				if nest and nest.model then
					break
				end
				task.wait(0.5)
			end
			if not (nest and nest.model) then
				return "aucun nid prêt dans le biome 1"
			end
			char:PivotTo(CFrame.new(nest.part.Position + Vector3.new(0, 4, 0)))
			task.wait(0.4)
			EggService.pickUp(player, nest)
			task.wait(0.2)
			if not v.carryingEgg then
				return "œuf non ramassé (nuit ? distance ?) ; " .. avant
			end
			task.wait(duree)
			return `avant : {avant} | œuf porté {duree} s | après : {etat()} | porte encore : {tostring(
				v.carryingEgg ~= nil
			)}`
		elseif command == "phase2" then
			-- Validation conditionnelle phase 1 : vérifications RÉELLES sur les vrais services, avec le joueur de Studio
			-- (profil de test « ProfilVierge » uniquement) : nuit avec un œuf porté, capture normale puis mobilité,
			-- monture (vitesse, œuf, capture). Renvoie un rapport ligne par ligne.
			local EggService = require(script.Parent.Services.EggService) :: any
			local Layout = require(Shared.Config.Layout)
			local RS = game.ReplicatedStorage
			local lignes: { string } = {}
			local function note(ok: boolean, txt: string)
				table.insert(lignes, (if ok then "OK   " else "ÉCHEC ") .. txt)
			end
			local player = Players:GetPlayers()[1]
			local v = player and Session.Volatile[player] :: any
			local char = player and player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
			if not (v and hum and root and char) then
				return "aucun joueur prêt"
			end
			local function attendreNid(b: number, i: number): any
				for _ = 1, 40 do
					local nest = EggService.nestAt(b, i)
					if nest and nest.model then
						return nest
					end
					task.wait(0.5)
				end
				return nil
			end
			local function ramasser(b: number, i: number): boolean
				EggService.testReset(b)
				local nest = attendreNid(b, i)
				if not nest then
					return false
				end
				char:PivotTo(CFrame.new(nest.part.Position + Vector3.new(0, 4, 0)))
				task.wait(0.4)
				EggService.pickUp(player, nest)
				task.wait(0.2)
				return v.carryingEgg ~= nil
			end
			-- se faire rattraper : se poser contre le gardien du biome
			local function seFaireAttraper(b: number): boolean
				local g = EggService.testGuardianPart(b)
				if not g then
					return false
				end
				for _ = 1, 30 do
					char:PivotTo(g.CFrame * CFrame.new(0, 0, -(g.Size.Z / 2 + 1)))
					task.wait(0.2)
					if not v.carryingEgg then
						return true
					end
				end
				return false
			end
			local function mobilite(etiquette: string)
				local fin = (player:GetAttribute("EtourdiFin") :: number?) or 0
				local attente = math.max(0, fin - workspace:GetServerTimeNow()) + 1.5
				note(hum.WalkSpeed == 0, `{etiquette} : immobilisé juste après la capture ({hum.WalkSpeed})`)
				task.wait(attente)
				local libre = Session.freeSpeed(player)
				note(
					hum.WalkSpeed > 0 and math.abs(hum.WalkSpeed - libre) < 0.01,
					`{etiquette} : vitesse rendue après l'étourdissement ({hum.WalkSpeed}, attendu {libre})`
				)
			end
			local cycleAvant = RS:GetAttribute("AdminCycle")
			local ok, err = pcall(function()
				-- A. Nuit avec un œuf porté
				RS:SetAttribute("AdminCycle", "jour")
				task.wait(1.5)
				note(ramasser(2, 3), "nuit : œuf ramassé de jour (biome 2, nid 3)")
				-- à l'abri des gardiens : entrée du biome 1, côté village
				char:PivotTo(CFrame.new(0, 5, Layout.WildEntranceZ - 15))
				RS:SetAttribute("AdminCycle", "nuit")
				task.wait(1.5)
				note(
					v.inWildAtNightfall == true,
					"nuit : le joueur est noté « dans la zone sauvage à la tombée de la nuit »"
				)
				task.wait(GameConfig.DayNight.WildEvacuationGraceSeconds + 2)
				local z = root.Position.Z
				note(v.carryingEgg ~= nil, "nuit : l'œuf est toujours porté après le délai d'évacuation")
				note(
					Layout.biomeAt(root.Position) > 0,
					`nuit : le porteur n'est pas renvoyé de force (Z = {math.floor(z)})`
				)
				-- retour au village : l'œuf est mis à l'abri (déposé/sécurisé), pas perdu
				char:PivotTo(CFrame.new(0, 5, Layout.WildEntranceZ + 30))
				task.wait(2)
				local p = Session.profile(player) :: any
				local enSac = 0
				for _, e in p.eggs do
					if e.state ~= "incubating" then
						enSac += 1
					end
				end
				note(
					v.carryingEgg == nil or player:GetAttribute("CarryingEgg") ~= nil,
					`nuit : retour au village sans perte (œufs non couvés : {enSac}, porte encore : {v.carryingEgg ~= nil})`
				)
				-- entrer la nuit est refusé
				if v.carryingEgg then
					EggService.simulateLeave(player)
				end
				v.inWildAtNightfall = false
				char:PivotTo(CFrame.new(0, 5, Layout.WildEntranceZ - 30))
				task.wait(1.5)
				note(Layout.biomeAt(root.Position) == 0, "nuit : entrer dans la zone sauvage renvoie au village")
				RS:SetAttribute("AdminCycle", "jour")
				task.wait(1.5)
				-- B. Capture normale à pied puis mobilité
				note(ramasser(1, 2), "capture : œuf ramassé (biome 1, nid 2)")
				note(seFaireAttraper(1), "capture : le gardien du biome 1 rattrape le porteur")
				mobilite("capture à pied")
				-- C. Monture
				local profil = Session.profile(player) :: any
				for _, zz in GameConfig.Saddles do
					profil.saddles[zz.id] = true
				end
				profil.saddle = "Royale"
				local uidM = BaseService.createDragon(profil, "Magmaroc", "Grand", "Normal")
				local Mount = require(script.Parent.Services.MountService) :: any
				local okM, whyM = Mount.setRole(player, uidM, "mount")
				if okM then
					okM, whyM = Mount.mount(player)
				end
				local r = `{okM} {whyM or ""}`
				note(v.mount ~= nil, `monture : en selle ({r})`)
				local sansOeuf = hum.WalkSpeed
				note(sansOeuf > GameConfig.Player.BaseWalkSpeed, `monture : plus rapide qu'à pied ({sansOeuf})`)
				note(ramasser(1, 3), "monture : œuf ramassé en selle")
				note(hum.WalkSpeed < sansOeuf, `monture : ralentie avec l'œuf ({hum.WalkSpeed} < {sansOeuf})`)
				note(seFaireAttraper(1), "monture : rattrapée par le gardien")
				task.wait(0.3)
				note(v.mount == nil, "monture : le joueur tombe de sa monture à la capture")
				mobilite("capture en selle")
			end)
			if not ok then
				note(false, "erreur : " .. tostring(err))
			end
			RS:SetAttribute("AdminCycle", cycleAvant)
			pcall(function()
				char:PivotTo(CFrame.new(0, 5, Layout.WildEntranceZ + 40))
			end)
			return table.concat(lignes, "\n")
		elseif command == "info" then
			return ("serveur=%s DataStore réel=%s verrou mort après %ds"):format(
				DataService.SERVER_ID,
				tostring(DataService.usingRealStore()),
				DataService.LOCK_STALE_SECONDS
			)
		elseif command == "schema" then
			-- Refonte V2 (phase 1) : version de la sauvegarde chargée, empreinte d'inventaire, incohérences, lecture seule
			local player = Players:GetPlayers()[1]
			local p = player and Session.profile(player)
			if not p then
				return "pas de profil"
			end
			local ProfileSchema = require(game.ReplicatedStorage.Shared.Logic.ProfileSchema)
			local fp = ProfileSchema.fingerprint(p)
			local bonus = {}
			for k, v in p.econBonuses or {} do
				table.insert(bonus, k .. "=" .. tostring(v))
			end
			table.sort(bonus)
			return ("schema=%s argent=%s rebirths=%d dragons=%d lezards=%d oeufs=%d nextUid=%s assistance=%s bonus[%s] incoherences=%d lectureSeule=%s essai=%s"):format(
				tostring(p.schema),
				tostring(p.money),
				fp.rebirths,
				fp.dragons,
				fp.lizards,
				fp.eggs,
				tostring(p.nextUid),
				tostring(p.assistance and p.assistance.level),
				table.concat(bonus, ","),
				#ProfileSchema.check(p, false),
				tostring(DataService.readOnly[player.UserId] == true),
				tostring(DataService.isTrialKey(player))
			)
		elseif command == "assist" then
			-- Refonte V2 (phase 1) : état de l'assistance ; arg facultatif « fait=<événement> », « niveau=<niveau> »,
			-- « chemin=on|off », « plus_tard » ou « argent=<n> » (profils d'essai seulement pour l'argent)
			local player = Players:GetPlayers()[1]
			local p = player and Session.profile(player)
			if not p then
				return "pas de profil"
			end
			local AssistanceService = require(script.Parent.Services.AssistanceService) :: any
			local a = tostring((userId :: any) or "")
			local cle, val = a:match("^(%w+)=(.+)$")
			if cle == "fait" then
				AssistanceService.fact(player, val, 1)
			elseif cle == "niveau" then
				p.assistance.level = val
			elseif cle == "chemin" then
				p.assistance.path = val == "on"
			elseif cle == "argent" and DataService.isTrialKey(player) then
				p.money = tonumber(val) or p.money
			end
			AssistanceService.refresh(player)
			Session.sync(player)
			local v: { [string]: any } = (Session.assistView and Session.assistView(player)) or {}
			local done, gr = sortedKeys(v.done or {}), sortedKeys(v.grimoire or {})
			return ("conseil=%s niveau=%s chemin=%s porteOeuf=%s appris[%d]=%s grimoire=%d"):format(
				tostring(v.hint),
				tostring(v.level),
				tostring(v.path),
				tostring(Session.Volatile[player] and Session.Volatile[player].carryingEgg ~= nil),
				#done,
				table.concat(done, ","),
				#gr
			)
		elseif command == "saveNow" then
			local player = Players:GetPlayers()[1]
			return if player then tostring(DataService.save(player, false)) else "aucun joueur"
		end
		return "commande inconnue"
	end
	fn.Parent = ServerStorage
	warn("[StudioTestHook] actif (Studio uniquement)")
end

return StudioTestHook
