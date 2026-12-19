--!nocheck
-- Simulation de progression d'un joueur GRATUIT (phase 6, v2 après le contrôle qualité), déterministe, avec les
-- VRAIES formules (Economy, OfflineProgress) et les VRAIES valeurs (GameConfig, catalogues JSON).
-- Utilisée par tests/progression.spec.luau (assertions) et tools/sim_progression.luau (rapport).
-- Pris en compte : raretés et espèces réelles, tailles, mutations naturelles, niveaux et vitesse de vol des
-- dragons, vitesse et nombre de lézards actifs, Roll gratuit, bonus d'amis, jour/nuit (trajets ×2 la nuit, pas
-- d'œuf la nuit), revenus hors connexion (60 %, plafond 12 h), multiplicateur de Renaissance, bonus d'Index
-- (phase 7 : vrais bonus de catégories terminées, Shared/Logic/IndexBonus + GameConfig.IndexBonus).
-- Hypothèses de jeu (PROVISOIRES, voir ECONOMY.md) :
--  * un vol d'œuf dans le biome b prend 30 + 22·b s ; biome atteignable si la vitesse de portage dépasse
--    90 % de la vitesse du gardien (le rugissement de réveil donne l'avance) ;
--  * achats gloutons par délai de rentabilité ; la stratégie fixe le moment de la Renaissance.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local E = require("../src/ReplicatedStorage/Shared/Logic/Economy")
local OP = require("../src/ReplicatedStorage/Shared/Logic/OfflineProgress")
local IB = require("../src/ReplicatedStorage/Shared/Logic/IndexBonus")
local PISTE = require("../src/ReplicatedStorage/Shared/Config/PisteDraconique")
-- V318 : améliorations de personnage que le joueur simulé peut « acheter » (la Force y représente le temps passé sur
-- la Piste draconique) ; la Vitesse en est retirée dès qu'elle n'est plus vendue (Upgrades.Speed.Entrainement).
local ACHAT_FORCE_VITESSE = if (GC.Upgrades.Speed :: any).Entrainement then { "Strength" } else { "Strength", "Speed" }

local function load(f)
	return serde.decode("json", fs.readFile(f))
end
local D, L, EG, MU =
	load("DRAGON_DATABASE.json"), load("LIZARD_DATABASE.json"), load("EGG_DATABASE.json"), load("MUTATIONS.json")

local RAR, RORDER = {}, {}
for i, r in D.rarities do
	RAR[r.id] = { mult = r.productionMult, rank = i }
	RORDER[i] = r.id
end
local SPECIES = {} -- rareté -> liste d'espèces
for _, d in D.dragons do
	SPECIES[d.rarity] = SPECIES[d.rarity] or {}
	table.insert(SPECIES[d.rarity], d)
end
local MUTS = {} -- de la plus rare à la plus commune (même ordre que EggService.rollContent)
for i = #MU.mutations, 2, -1 do
	local m = MU.mutations[i]
	table.insert(MUTS, {
		id = m.id,
		mult = m.mult,
		chance = m.naturalChancePercent or 0,
		speedMult = m.speedMult,
		powerBonus = m.powerBonus,
	})
end
local LSTAT, LORDER = {}, {}
for _, l in L.lizards do
	local s = LSTAT[l.rarity] or { n = 0, speed = 0, cap = 0, price = l.price, weight = l.rollWeight }
	s.n += 1
	s.speed += l.moveSpeed
	s.cap += l.capacity
	LSTAT[l.rarity] = s
end
for _, id in RORDER do
	local s = LSTAT[id]
	if s then
		s.speed /= s.n
		s.cap /= s.n
		table.insert(LORDER, id)
	end
end
local totalW = 0
for _, id in LORDER do
	totalW += LSTAT[id].weight * LSTAT[id].n
end

local PATH = 34 -- studs entre collecteur et vente (Layout)
-- CQ final phase 1 (M7) : fusion = deux dragons de même espèce et même mutation -> mutation suivante (MUTATIONS.json)
local NEXTMUT, MUTMULT = {}, {}
for _, r in MU.fusionRecipes do
	NEXTMUT[r.inputs[1]] = r.result
end
for _, m in MU.mutations do
	MUTMULT[m.id] = m.mult
end
local SIZES = EG.sizes
local DN = GC.DayNight

-- générateur congruentiel (déterministe, indépendant de la plateforme)
local function rng(seed)
	local x = seed
	return function()
		x = (x * 1103515245 + 12345) % 2147483648
		return x / 2147483648
	end
end

local function pickWeighted(weights, r)
	local keys = {}
	for k in weights do
		table.insert(keys, k)
	end
	table.sort(keys, function(a, b)
		return tostring(a) < tostring(b)
	end)
	local total = 0
	for _, k in keys do
		total += weights[k]
	end
	local acc = r * total
	for _, k in keys do
		acc -= weights[k]
		if acc <= 0 then
			return k
		end
	end
	return keys[#keys]
end

local Sim = {}

-- Stratégies de joueurs gratuits (toutes jouent sans aucun achat Robux).
Sim.STRATEGIES = {
	actif = { name = "Actif, Renaissance dès que possible", saveHorizon = 300, biomeMinutes = 30 },
	prudent = { name = "Actif, achète tout avant de renaître", saveHorizon = 3600, biomeMinutes = 30 },
	explorateur = { name = "Explorateur (priorité force/vitesse)", saveHorizon = 300, biomeMinutes = 120 },
	amis = { name = "Actif avec 3 amis (+15 %)", saveHorizon = 300, biomeMinutes = 30, friends = 3 },
	occasionnel = {
		name = "Occasionnel 2 h/jour + hors ligne",
		saveHorizon = 300,
		biomeMinutes = 30,
		session = { playHours = 2 },
	},
	soir = {
		name = "Soirée 1 h/jour + hors ligne",
		saveHorizon = 300,
		biomeMinutes = 30,
		session = { playHours = 1 },
	},
	equipe = {
		name = "Actif avec monture (selle de Cuir) et 3 compagnons Rares",
		saveHorizon = 300,
		biomeMinutes = 30,
		-- dès la 1re Renaissance : bonus de portage réels (GameConfig), selle achetée
		team = { mountSpeed = 0.15, companionStat = 0.04 * 3 },
	},
	sansIndex = {
		name = "Actif SANS bonus d'Index (comparaison)",
		saveHorizon = 300,
		biomeMinutes = 30,
		noIndex = true,
	},
}

do -- catégories d'Index réelles (lézards exclus : le Roll du modèle ne suit pas les espèces)
	local mut, siz = {}, {}
	for _, m in MU.mutations do
		table.insert(mut, m.id)
	end
	for _, z in EG.sizes do
		table.insert(siz, z.id)
	end
	Sim.INDEX_CATEGORIES = IB.categories(
		{ rarityOrder = RORDER, dragons = D.dragons, lizards = {}, mutations = mut, sizes = siz, fusions = {} },
		GC.IndexBonus
	)
end

function Sim.run(opts)
	opts = opts or {}
	local strat = opts.strategy or Sim.STRATEGIES.actif
	local maxHours = opts.maxHours or 40
	local targetRebirths = opts.targetRebirths or 5
	local rand = rng(opts.seed or 7)
	local RB = GC.Rebirth
	local cost = opts.cost
		or { base = RB.BaseCost, growth = RB.CostGrowth, minGrowth = RB.MinCostGrowth, decay = RB.CostGrowthDecay }
	local U = GC.Upgrades
	local friendBonus = math.min(GC.Friends.MaxBonus, (strat.friends or 0) * GC.Friends.BonusPerFriend)
	local st = {
		money = 0,
		spentBuy = 0, -- CQ V10 : pièces dépensées en achats (mesure seulement)
		spentRebirth = 0, -- CQ V10 : pièces dépensées en Renaissances
		slots = GC.Base.StartingProductionSlots,
		rebirths = 0,
		up = {},
		dragons = {},
		lizards = { { rarity = "Commun" } }, -- lézard de départ
		incub = {},
		eggTimer = 0,
		index = {},
		indexCount = 0,
		ix = { dragons = {}, mutations = {}, sizes = {} },
		indexMult = 1,
		indexDone = 0,
		offlineEarned = 0,
		-- refonte V2 (relevés) : argent gagné au total, dernier progrès (temps de JEU), stagnations, prochain objectif
		earned = 0,
		lastProgress = 0,
		stagCount = 0,
		stagMax = 0,
		goal = nil :: any,
		-- CQ final phase 1 (modèle M7, SIMULATION) : collections par biome, mutations vues, fusions, maîtrise
		col = {} :: { [string]: { [string]: boolean } },
		colN = {} :: { [string]: number },
		mutSeen = {} :: { [string]: boolean },
		fusions = 0,
		hatchedFrom = {} :: { [number]: number }, -- M7 : dragons éclos par biome d'origine de l'œuf
		colComplete = 0,
		m0 = nil :: number?,
		stars = 0,
		stagLog = {} :: { any },
		-- Phase 2 intégration (mesures séparées, SIMULATION) :
		--  temps de jeu sans Renaissance (max, et max avant les 12 biomes) ;
		--  temps de jeu sans progrès SIGNIFICATIF (Renaissance, nouveau biome volé, nouvelle entrée d'Index,
		--  collection complétée ; les achats et les doublons éclos ne comptent pas)
		lastRb = 0,
		sansRbMax = 0,
		sansRbMax12 = 0,
		lastSig = 0,
		sigMax = 0,
		sigTotal = 0,
		sigCount = 0,
		hautsVols = 0, -- œufs volés avec succès dans les biomes 10 à 12 (exploration, étoiles variées)
		m8base = nil :: { [string]: number }?,
	}
	local M7 = opts.m7 -- nil hors M7
	-- Validation conditionnelle phase 1 (SIMULATION seulement, aucune valeur du jeu modifiée) :
	--  opts.strengthSoft = { from = niveau, growth = g } : prix de la Force ×g par niveau au-delà de « from »
	--  opts.dragonGrowth = g : croissance du prix des niveaux individuels (jeu : 1,42)
	--  opts.levelProg = k : le gain d'un niveau grandit (+0,12 × (1 + (niveau−1)/k)) au lieu de +0,12 constant
	--  opts.rbBonus = true : couveuses +1 aux stades 3/6/9, lézards actifs +1 aux stades 2/5/8/11, vol +2 % aux 4/7/10
	--  M7.anySize = true : pour le biome exigé, un petit œuf (toujours portable) compte aussi
	--  opts.rbBonus = { incub = {stades}, liz = {stades}, vol = {stades}, volPct = p } : variante réglable
	--  opts.levelGain = m : gain d'un niveau ×m (jeu : +12 %/niveau) ; opts.levelCompound = r : gain composé (1+r)^n
	--  opts.masteryStep = k : étoile de maîtrise n = k × n objectifs de maîtrise (jeu M7 : 1)
	local RBB = if type(opts.rbBonus) == "table"
		then opts.rbBonus
		else { incub = { 3, 6, 9 }, liz = { 2, 5, 8, 11 }, vol = { 4, 7, 10 }, volPct = 0.02 }
	local function rbCount(stades: { number }?): number
		if not opts.rbBonus or not stades then
			return 0
		end
		local n = 0
		for _, k in stades do
			if st.rebirths >= k then
				n += 1
			end
		end
		return n
	end
	local function maxIncub(): number
		return GC.Eggs.MaxIncubators + rbCount(RBB.incub)
	end
	local function flightMult(): number
		return 1 + (RBB.volPct or 0.02) * rbCount(RBB.vol)
	end
	local function upCost(id: string, lv: number): number
		local u = GC.Upgrades[id]
		local soft = opts.strengthSoft
		if id == "Strength" and soft and lv >= soft.from then
			return E.upgradeCost(u.Base, u.Growth, soft.from) * soft.growth ^ (lv - soft.from)
		end
		return E.upgradeCost(u.Base, u.Growth, lv)
	end
	local function effLevel(level: number): number
		if opts.levelCompound then
			return 1 + ((1 + opts.levelCompound) ^ (level - 1) - 1) / 0.12
		end
		if opts.levelGain then
			return 1 + (level - 1) * opts.levelGain
		end
		local k = opts.levelProg
		if not k then
			return level
		end
		local n = level - 1
		return 1 + n * (1 + (n - 1) / (2 * k)) -- somme de 1 + (i−1)/k pour i = 1..n
	end
	local BIOME_SPECIES = {} -- biome -> nombre d'espèces qui y vivent
	for _, d in D.dragons do
		BIOME_SPECIES[d.homeBiome] = (BIOME_SPECIES[d.homeBiome] or 0) + 1
	end
	local function lvl(id)
		return st.up[id] or 0
	end
	local playedForProgress = 0 -- mis à jour par la boucle (temps de jeu cumulé)
	local STAG = opts.stagnationSeconds or 600 -- PROVISOIRE : 10 min de jeu sans aucun progrès = stagnation
	local function progress()
		local gap = playedForProgress - st.lastProgress
		if gap > STAG then
			st.stagCount += 1
			-- Préparation phase 2 : journal des stagnations (début en heures de jeu, durée, stade, objectif)
			table.insert(st.stagLog, {
				startH = st.lastProgress / 3600,
				minutes = gap / 60,
				rebirths = st.rebirths,
				goal = if st.goal then st.goal.name else "-",
			})
		end
		st.stagMax = math.max(st.stagMax, gap)
		st.lastProgress = playedForProgress
	end
	local function progressSig()
		local gap = playedForProgress - st.lastSig
		if gap > STAG then
			st.sigCount += 1
			st.sigTotal += gap
		end
		st.sigMax = math.max(st.sigMax, gap)
		st.lastSig = playedForProgress
	end
	local function discover(sp, sizeId, mutId)
		local changed = false
		if not st.index[sp] then
			st.index[sp] = true
			st.indexCount += 1
			changed = true
		end
		if sizeId and not st.ix.sizes[sizeId] then
			st.ix.sizes[sizeId] = true
			changed = true
		end
		if mutId and not st.ix.mutations[mutId] then
			st.ix.mutations[mutId] = true
			changed = true
		end
		st.ix.dragons = st.index
		if changed then
			progressSig()
		end
		if changed and not strat.noIndex then
			local progress, totals = IB.evaluate(st.ix, Sim.INDEX_CATEGORIES)
			st.indexMult = (1 + totals.money) * (1 + totals.production)
			st.indexDone = 0
			for _, c in progress do
				if c.done then
					st.indexDone += 1
				end
			end
		end
	end
	local function newDragon(sp, sizeIdx, mut)
		discover(sp.id, SIZES[sizeIdx].id, mut.id)
		if mut.id ~= "Normal" then
			st.mutSeen[mut.id] = true
		end
		local hb = sp.homeBiome
		if hb then
			st.col[hb] = st.col[hb] or {}
			if not st.col[hb][sp.id] then
				st.col[hb][sp.id] = true
				st.colN[hb] = (st.colN[hb] or 0) + 1
				if st.colN[hb] == BIOME_SPECIES[hb] then
					st.colComplete += 1
					progressSig()
				end
			end
		end
		return {
			mutId = mut.id,
			species = sp.id,
			rarity = sp.rarity,
			size = SIZES[sizeIdx].powerMult,
			mutMult = mut.mult,
			prod = sp.baseStats.baseProduction,
			power = sp.baseStats.power + (mut.powerBonus or 0), -- phase 7 : la mutation change les stats
			speed = sp.baseStats.speed * (mut.speedMult or 1),
			trip = sp.baseStats.tripSeconds,
			level = 1,
			speedLevel = 0,
		}
	end
	local starter = SPECIES.Commun[1]
	for _, d in D.dragons do
		if d.name == "Brindeflamme" then
			starter = d
		end
	end
	table.insert(st.dragons, newDragon(starter, 1, { id = "Normal", mult = 1 }))

	-- CQ phase 1 (proposition Rebirth, SIMULATION) : opts.stars = { from = 11, share = 0.2 } -> au-delà de `from`
	-- Renaissances, chacune ne compte que pour `share` dans le multiplicateur (« étoiles »)
	local function effRebirths()
		local S = opts.stars
		if S and st.rebirths > S.from then
			return S.from + (st.rebirths - S.from) * S.share
		end
		return st.rebirths
	end
	local function orbValue(d)
		return E.orbValue(
			{ species = "", level = effLevel(d.level), sizeMult = d.size, mutation = "", power = d.power },
			{
				rarityMult = RAR[d.rarity].mult,
				mutationMult = d.mutMult,
				baseProduction = d.prod,
				sellUpgradeLevel = lvl("OrbSellValue"),
				sellPerLevel = U.OrbSellValue.PerLevel,
				rebirths = effRebirths(),
				rebirthPerLevel = RB.MultiplierPerRebirth,
				friendBonus = friendBonus,
				boostMult = 1,
				indexBonus = st.indexMult * (1 + (if M7 then M7.collectionBonus * st.colComplete else 0)) - 1,
			}
		)
	end
	local function tripOf(d, night)
		local sp = E.dragonSpeed(d.speed, d.speedLevel, GC.DragonUpgrades.Speed.PerLevel)
		return E.tripSeconds(d.trip, sp, GC.Production.ReferenceSpeed, night, DN.NightProductionMult)
	end
	local dirty = true
	local function placed()
		if dirty then
			dirty = false
			for _, d in st.dragons do
				d._score = orbValue(d) / tripOf(d, false)
			end
			table.sort(st.dragons, function(a, b)
				return a._score > b._score
			end)
		end
		local out = {}
		for i = 1, math.min(st.slots, #st.dragons) do
			out[i] = st.dragons[i]
		end
		return out
	end
	local function lizardRate()
		local bonus = 1 + lvl("LizardHarvestSpeed") * U.LizardHarvestSpeed.PerLevel
		local active = math.min(#st.lizards, GC.Lizards.StartingActiveSlots + lvl("LizardSlots") + rbCount(RBB.liz))
		local total = 0
		for i = 1, active do
			local s = LSTAT[st.lizards[i].rarity]
			total += s.cap / (2 * PATH / (s.speed * bonus) + 0.5)
		end
		return total
	end
	local function sortLizards()
		table.sort(st.lizards, function(a, b)
			return RAR[a.rarity].rank > RAR[b.rarity].rank
		end)
	end
	-- revenu (pièces/s), production (orbes/s), orbes livrées/s, valeur moyenne d'une orbe
	local function income(night, online)
		local prod, valueRate = 0, 0
		for _, d in placed() do
			local t = tripOf(d, night)
			prod += 1 / t
			valueRate += orbValue(d) / t
		end
		local hunting = #st.incub < maxIncub() and not night
		-- vente manuelle : sac de 15 en ~45 s quand le joueur reste à la base, ~1/5 quand il chasse
		local manual = if not online then 0 elseif hunting then 15 / 45 / 5 else 15 / 45
		local delivered = math.min(prod, lizardRate() + manual)
		local avg = if prod > 0 then valueRate / prod else 0
		return delivered * avg, prod, delivered, avg
	end
	-- revenu moyen sur un cycle jour/nuit (sert aux décisions d'achat)
	local function avgIncome()
		local day = income(false, true)
		local night = income(true, true)
		return (day * DN.DaySeconds + night * (DN.CycleSeconds - DN.DaySeconds)) / DN.CycleSeconds
	end
	local function strength()
		local team = strat.team
		local mul = if team and st.rebirths >= 1 then 1 + team.companionStat else 1
		return (5 + lvl("Strength") * U.Strength.PerLevel) * mul
	end
	-- Piste draconique (2026-12-18) : opts.pisteVitesse = function(niveauDeForce) -> studs/s ajoutés à la marche
	-- (le niveau de piste = le niveau de Force acquis). Absent : 0 (comportement antérieur inchangé).
	-- V318 : la Vitesse ne s'achète plus (GameConfig.Upgrades.Speed.Entrainement) : sans opts.pisteVitesse, la piste
	-- donne sa vitesse réelle (niveau de piste = niveau de Force), comptée comme avec un œuf porté (VitesseAvecOeuf).
	local function vitessePiste(): number
		if opts.pisteVitesse then
			return opts.pisteVitesse(lvl("Strength"))
		elseif (U.Speed :: any).Entrainement then
			return math.min(PISTE.VitesseMax, lvl("Strength") * PISTE.VitesseParNiveau) * PISTE.VitesseAvecOeuf
		end
		return 0
	end
	local unifiedBest: (() -> number)? = nil -- refonte V2 : opts.unified -> même poursuite que les vols
	local function bestBiome()
		if unifiedBest then
			return unifiedBest()
		end
		local walk = (GC.Player.BaseWalkSpeed + lvl("Speed") * U.Speed.PerLevel + vitessePiste()) * flightMult()
		if strat.team and st.rebirths >= 1 then
			walk *= 1 + strat.team.mountSpeed * GC.Mounts.CarryFactor
		end
		-- CQ V5 : profil d'équilibrage actif (F4 : ralentissement minimal d'un œuf moyen, réduit par la force)
		local bal = GC.Balance.Profiles[GC.Balance.Active] or GC.Balance.Profiles.Ancien
		local f = E.carrySpeedFactorF(
			4.6,
			strength(),
			GC.Eggs.CarrySpeedPenaltyPerKg,
			GC.Eggs.MinCarrySpeedFactor,
			bal.CarryFloor.Moyen or 0,
			lvl("Strength"),
			U.Strength.Max,
			bal.FloorStrengthRelief
		)
		local best = 1
		for b = 1, 12 do
			local g = E.guardianSpeed(GC.Guardian.BaseSpeed, bal.GuardianSpeedPerBiome, b)
			if walk * f >= g * 0.9 then
				best = b
			end
		end
		return best
	end
	-- ===== CQ V10 final : modèle d'œufs à 5 tailles (opts.eggModel = "v10") =====
	-- Le joueur choisit un biome ET un œuf parmi les 3 nids disponibles selon sa valeur (rareté du biome × taille),
	-- sa chance de réussite (vitesse de portage / vitesse du gardien) et la durée du vol. Hypothèses CALIBRABLES
	-- (opts.calib, mesurées dans Studio) : distance village→nid, temps fixe, courbe de réussite.
	local CAL = opts.calib or {}
	local D0 = CAL.d0 or 340 -- studs base -> entrée du biome 1 (mesuré dans Studio : nid central B1 à 483 studs)
	local BIOME_LEN = CAL.biomeLen or 259 -- mesuré : +259 studs par biome
	local FIXE = CAL.fixe or 8 -- s : prise de l'œuf (0,6 s), recherche du nid, dépôt
	local function walkSpeed()
		local w = (GC.Player.BaseWalkSpeed + lvl("Speed") * U.Speed.PerLevel + vitessePiste()) * flightMult()
		if strat.team and st.rebirths >= 1 then
			w *= 1 + strat.team.mountSpeed * GC.Mounts.CarryFactor
		end
		return w
	end
	local BAL = GC.Balance.Profiles[GC.Balance.Active] or GC.Balance.Profiles.Ancien
	local function sizeFactor(si)
		local z = SIZES[si]
		return E.carrySpeedFactorF(
			z.weightKg,
			strength(),
			GC.Eggs.CarrySpeedPenaltyPerKg,
			GC.Eggs.MinCarrySpeedFactor,
			BAL.CarryFloor[z.id] or 0,
			lvl("Strength"),
			U.Strength.Max,
			BAL.FloorStrengthRelief
		)
	end
	-- CQ V10 final : poursuite calculée avec les règles du jeu (GameConfig.Guardian) et la géométrie mesurée dans Studio
	-- (nids à ±70 studs du centre, gardien au repos à (62, centre − 19)). Le voleur court à u = v × facteur ; le gardien
	-- part après WakeSeconds, court à g dans son biome, puis à min(g, 0,9 × v) hors de son biome jusqu'au village.
	-- Capture si l'écart tombe à CatchDistance. Incertitude ±10 % sur u (détours, sauts) -> probabilité de réussite.
	local GG = GC.Guardian
	local NIDS = { -- distance gardien -> nid, distance à courir dans le biome jusqu'à sa sortie côté village
		{ gap = 152.6, l1 = 60 },
		{ gap = 19, l1 = 130 },
		{ gap = 134, l1 = 200 },
	}
	local function echappe(bb, nest, u, v)
		local g = E.guardianSpeed(GC.Guardian.BaseSpeed, BAL.GuardianSpeedPerBiome, bb)
		local n = NIDS[nest]
		-- CQ V10 final (mesuré dans Studio) : la capture se mesure depuis la BOÎTE du corps (GuardianHit.distanceToBox),
		-- portée réelle = CatchDistance + demi-longueur du corps (≈ 18 studs au biome 1), pas 4 studs depuis le centre.
		local reach = GG.CatchDistance + (GG.BodyLength + GG.BodyLengthPerBiome * (bb - 1)) / 2
		local gap = n.gap + u * GG.WakeSeconds
		gap += (u - g) * (n.l1 / u)
		if gap <= reach then
			return false
		end
		local l2 = BIOME_LEN * (bb - 1)
		local rule = opts.chaseRule or "actuelle"
		if rule == "actuelle" then
			-- règle du jeu actuel (EggService) : hors de son biome, min(g, 0,9 × vitesse SANS œuf)
			local gout = math.min(g, GG.OutsideBiomeSpeedFactor * v)
			return gap + (u - gout) * (l2 / u) > reach
		elseif rule == "porte" then
			-- variante A : plafond hors biome basé sur la vitesse AVEC œuf : min(g, f × u), f = opts.chaseFactor
			local gout = math.min(g, (opts.chaseFactor or 1.1) * u)
			return gap + (u - gout) * (l2 / u) > reach
		elseif rule == "degressif" then
			-- variante B : hors de son biome, le gardien court à la vitesse du gardien du biome TRAVERSÉ (il faiblit
			-- en s'éloignant de son territoire) ; vérifié à la sortie de chaque biome
			for k = bb - 1, 1, -1 do
				local gk = math.min(g, E.guardianSpeed(GC.Guardian.BaseSpeed, BAL.GuardianSpeedPerBiome, k))
				gap += (u - gk) * (BIOME_LEN / u)
				if gap <= reach then
					return false
				end
			end
			return true
		elseif rule == "endurance" then
			-- variante C : hors de son biome, le gardien garde sa pleine vitesse pendant E secondes puis abandonne
			local E2 = opts.enduranceSeconds or 25
			local tOut = math.min(E2, l2 / u)
			return gap + (u - g) * tOut > reach
		end
		error("règle de poursuite inconnue : " .. tostring(rule))
	end
	local Q = { 0.86, 0.9, 0.94, 0.98, 1.0, 1.02, 1.06, 1.1, 1.14 }
	local function pSuccNid(bb, nest, v, k)
		local ok = 0
		for _, q in Q do
			if echappe(bb, nest, v * k * q * (opts.skill or 1), v) then
				ok += 1
			end
		end
		return math.clamp(ok / #Q, 0.03, 0.97)
	end
	if opts.unified then
		-- biome ACCESSIBLE = le plus lointain où un œuf Moyen du meilleur nid réussit au moins une fois sur deux,
		-- avec la même règle de poursuite que les vols (plus de seconde règle « 90 % du gardien »)
		local moyen = 1
		for i, z in SIZES do
			if z.id == "Moyen" then
				moyen = i
			end
		end
		unifiedBest = function()
			local v, k = walkSpeed(), sizeFactor(moyen)
			local best = 1
			for bb = 1, 12 do
				local p = 0
				for nest = 1, 3 do
					p = math.max(p, pSuccNid(bb, nest, v, k))
				end
				if p >= 0.5 then
					best = bb
				end
			end
			return best
		end
	end
	local QB = {}
	for bb = 1, 12 do
		local w, s2 = 0, 0
		for r, wt in EG.eggs[bb].rarityWeights do
			w += wt
			s2 += wt * RAR[r].mult
		end
		QB[bb] = s2 / w
	end
	local IB_INC = {}
	for bb = 1, 12 do
		IB_INC[bb] = {}
		for si = 1, #SIZES do
			local w, s2 = 0, 0
			for r, wt in EG.eggs[bb].rarityWeights do
				w += wt
				local tq = EG.incubationSeconds[r]
				s2 += wt * tq.small * (tq.big / tq.small) ^ SIZES[si].incubationT * 6 / 7
			end
			IB_INC[bb][si] = s2 / w
		end
	end
	local function tripTime(bb, v, k)
		local d = D0 + BIOME_LEN * (bb - 1) + BIOME_LEN * 0.5
		return d / v + d / (v * k) + FIXE
	end
	-- note d'un œuf (taille si) dans le biome bb pour ce joueur ; nil si le joueur le refuse (risque trop grand)
	local function eggScore(bb, si, v, nest)
		local k = sizeFactor(si)
		local ps = pSuccNid(bb, nest or 1, v, k)
		local minS = strat.minSucc or 0.5
		if ps < minS then
			return nil, ps, 0
		end
		local val = QB[bb] * SIZES[si].powerMult
		local tt = tripTime(bb, v, k) + (NIDS[nest or 1].l1 - 130) * (1 / v + 1 / (v * k))
		-- les couveuses sont le goulot : un œuf rare les occupe longtemps (temps moyen du biome, partagé)
		local occ = IB_INC[bb][si] / maxIncub()
		local score = ps * val / (tt + occ) * (1 + (strat.curiosite or 0) * bb)
		return score, ps, tt
	end
	-- potentiel moyen de vol (tailles selon leurs probabilités d'apparition) : sert à valoriser force et vitesse
	local function potential()
		local v = walkSpeed()
		local best = 0
		for bb = 1, 12 do
			local tot, wsum = 0, 0
			for si, z in SIZES do
				local sc = 0
				for nest = 1, 3 do
					sc += (eggScore(bb, si, v, nest) or 0) / 3
				end
				-- 3 nids : la meilleure taille présente ; approximation : chaque taille pondérée par sa présence
				local pres = 1 - (1 - z.spawnPercent / 100) ^ 3
				tot += (sc or 0) * pres
				wsum += pres
			end
			best = math.max(best, tot / wsum)
		end
		return best
	end
	st.v10 = { vols = 0, captures = 0, tailles = {}, biomeMaxVole = 0, plan = nil }

	local function incubSeconds(rarity, sizeIdx)
		local t = EG.incubationSeconds[rarity]
		local k = SIZES[sizeIdx].incubationT
		return t.small * (t.big / t.small) ^ k * 6 / 7 -- nuit ×2 moyennée
	end
	local function rollMutation()
		local u = rand() * 100
		local acc = 0
		for _, m in MUTS do
			acc += m.chance
			if u < acc then
				return m
			end
		end
		return { id = "Normal", mult = 1 }
	end

	local log, milestones = {}, {}
	local trace = opts.trace -- CQ V6 : journal facultatif des événements (analyse des périodes creuses)
	local function mark(key, t)
		if not milestones[key] then
			milestones[key] = t
			if trace then
				table.insert(trace.events, { t = t, kind = "jalon", name = key })
			end
		end
	end
	local rebirthTimes = {}
	local snapIdx: number? = nil
	local snapOut = {}
	local t = 0
	local maxT = maxHours * 3600
	local nextBuy = 0
	local playSeconds = if strat.session then strat.session.playHours * 3600 else math.huge
	local playedSeconds = 0
	local totalPlayed = 0
	while t < maxT and st.rebirths < targetRebirths do
		local dt = if t < 2 * 3600 then 2 elseif t < 12 * 3600 then 5 else 15
		local night = (t % DN.CycleSeconds) >= DN.DaySeconds
		-- éclosions
		for i = #st.incub, 1, -1 do
			local e = st.incub[i]
			if e.done <= t then
				table.insert(st.dragons, newDragon(e.species, e.size, e.mutation))
				if e.b then
					st.hatchedFrom[e.b] = (st.hatchedFrom[e.b] or 0) + 1
				end
				dirty = true
				progress()
				table.remove(st.incub, i)
				-- M7 : le joueur fusionne ses doublons tant qu'il a du surplus (aucun dragon posé n'est perdu)
				if M7 and M7.fusion then
					local fused = true
					while fused and #st.dragons > st.slots do
						fused = false
						local seen = {}
						for k, d in st.dragons do
							local key = d.species .. "|" .. d.mutId
							local j = seen[key]
							if j and NEXTMUT[d.mutId] then
								local a = st.dragons[j]
								local nm = NEXTMUT[d.mutId]
								a.mutId, a.mutMult = nm, MUTMULT[nm]
								a.level = math.max(a.level, d.level)
								a.size = math.max(a.size, d.size)
								st.mutSeen[nm] = true
								table.remove(st.dragons, k)
								st.fusions += 1
								fused, dirty = true, true
								break
							end
							seen[key] = k
						end
					end
				end
				-- le joueur garde ses meilleurs dragons (au-delà de 24, le surplus ne produit jamais)
				if #st.dragons > 24 then
					placed()
					table.remove(st.dragons, #st.dragons)
				end
				mark("dragon_" .. e.species.rarity, t)
				if e.mutation.mult > 1 then
					mark("mutation_" .. e.mutation.id, t)
				end
			end
		end
		-- vol d'œufs (jour uniquement : la nuit, l'entrée des biomes est fermée)
		if opts.eggModel == "v10" and not night and #st.incub < maxIncub() then
			local V = st.v10
			if not V.plan then
				-- 3 nids par biome, taille tirée selon les probabilités réelles ; le joueur choisit le meilleur œuf
				local v = walkSpeed()
				local sw = {}
				for i, z in SIZES do
					sw[i] = z.spawnPercent
				end
				local bestP, bestSc = nil, -1
				for bb = 1, 12 do
					for nest = 1, 3 do
						local si = pickWeighted(sw, rand())
						local sc, ps, tt = eggScore(bb, si, v, nest)
						if M7 and M7.anySize and bb == math.min(12, st.rebirths + 2) and not sc then
							si = 1 -- un petit œuf de ce biome compte aussi pour la conquête
							sc, ps, tt = eggScore(bb, si, v, nest)
						end
						-- condition de biome de la Renaissance : le joueur vise le biome exigé dès qu'il le peut
						local colOk = true
						if M7 and bb == math.min(12, st.rebirths + 2) then
							local enCours = 0
							for _, e in st.incub do
								if e.b == bb then
									enCours += 1
								end
							end
							colOk = (st.hatchedFrom[bb] or 0) + enCours >= M7.collectionNeed
						end
						if
							sc
							and opts.biomeGate
							and bb >= math.min(12, st.rebirths + 2)
							and (V.biomeMaxVole < bb or (bb == math.min(12, st.rebirths + 2) and not colOk))
						then
							sc *= 1000
						end
						if sc and sc > bestSc then
							bestSc, bestP = sc, { b = bb, si = si, ps = ps, tt = tt }
						end
					end
				end
				V.plan = bestP or { b = 1, si = 1, ps = 0.97, tt = tripTime(1, v, 1) }
				st.eggTimer = 0
			end
			st.eggTimer += dt
			local P = V.plan
			if st.eggTimer >= P.tt then
				V.plan = nil
				V.vols += 1
				if rand() < P.ps then
					local egg = EG.eggs[P.b]
					local rarity = pickWeighted(egg.rarityWeights, rand())
					local pool, fallback = {}, SPECIES[rarity]
					for _, d in fallback do
						if d.homeBiome == egg.biome then
							table.insert(pool, d)
						end
					end
					local list = if #pool > 0 then pool else fallback
					local sp = list[math.clamp(math.floor(rand() * #list) + 1, 1, #list)]
					table.insert(st.incub, {
						b = P.b,
						species = sp,
						size = P.si,
						mutation = rollMutation(),
						done = t + incubSeconds(rarity, P.si),
					})
					V.tailles[SIZES[P.si].id] = (V.tailles[SIZES[P.si].id] or 0) + 1
					if P.b > V.biomeMaxVole then
						progressSig()
					end
					if P.b >= 10 then
						st.hautsVols += 1
					end
					V.biomeMaxVole = math.max(V.biomeMaxVole, P.b)
					progress()
					mark("biome_" .. P.b, t)
				else
					V.captures += 1
				end
			end
		elseif opts.eggModel ~= "v10" and not night and #st.incub < maxIncub() then
			st.eggTimer += dt
			local b = bestBiome()
			if st.eggTimer >= 30 + 22 * b then
				st.eggTimer = 0
				local egg = EG.eggs[b]
				local rarity = pickWeighted(egg.rarityWeights, rand())
				local sw = {}
				for i, s in SIZES do
					sw[i] = s.spawnPercent
				end
				local size = pickWeighted(sw, rand())
				local pool, fallback = {}, SPECIES[rarity]
				for _, d in fallback do
					if d.homeBiome == egg.biome then
						table.insert(pool, d)
					end
				end
				local list = if #pool > 0 then pool else fallback
				local sp = list[math.clamp(math.floor(rand() * #list) + 1, 1, #list)]
				table.insert(st.incub, {
					species = sp,
					size = size,
					mutation = rollMutation(),
					done = t + incubSeconds(rarity, size),
				})
				mark("biome_" .. b, t)
				mark(string.format("niv_b%d", b), t) -- CQ V5 : niveaux atteints à l'ouverture du biome
				milestones["niveaux_b" .. b] = milestones["niveaux_b" .. b]
					or { speed = lvl("Speed"), strength = lvl("Strength"), t = t }
			end
		end
		local inc = income(night, true)
		st.money += inc * dt
		st.earned += inc * dt
		-- achats
		if t >= nextBuy then
			nextBuy = t + (if t < 2 * 3600 then 20 elseif t < 12 * 3600 then 40 else 90)
			local reqSlots = E.rebirthRequiredSlots(
				st.rebirths,
				RB.RequiredSlotsBase,
				RB.RequiredSlotsPerRebirth,
				GC.Base.MaxProductionSlots
			)
			local rCost = E.rebirthCost(st.rebirths, cost.base, cost.growth, cost.minGrowth, cost.decay)
			-- CQ phase 1 (SIMULATION) : opts.costAfter = { from = 11, growth = 2.5 } -> au-delà, ×growth par Renaissance
			if opts.costAfter and st.rebirths > opts.costAfter.from then
				rCost = E.rebirthCost(opts.costAfter.from, cost.base, cost.growth, cost.minGrowth, cost.decay)
					* opts.costAfter.growth ^ (st.rebirths - opts.costAfter.from)
			end
			-- CQ phase 1 (SIMULATION) : opts.biomeGate -> la Renaissance r+1 exige un œuf volé dans le biome r+2 (stade = biome)
			local needB = math.min(12, st.rebirths + 2)
			local gateBlocked = opts.biomeGate and st.v10 and st.v10.biomeMaxVole < needB
			local gateWhy = "biome " .. needB
			-- M7 : stades 1 à 12 = biome conquis ET 3 espèces de ce biome dans la collection (objectif de biome)
			if M7 and not gateBlocked and st.rebirths < 11 then
				if (st.hatchedFrom[needB] or 0) < M7.collectionNeed then
					gateBlocked, gateWhy = true, M7.collectionNeed .. " dragons du biome " .. needB
				end
			end
			-- M7 : après le stade 12, chaque étoile de prestige demande un objectif de maîtrise de plus
			-- (collection de biome complète, nouvelle mutation, 5 fusions, amélioration au maximum)
			if M7 and st.rebirths >= 11 then
				local maxed = 0
				for id, u in U do
					if type(u) == "table" and u.Max and lvl(id) >= u.Max then
						maxed += 1
					end
				end
				local nm = 0
				for _ in st.mutSeen do
					nm += 1
				end
				local mastery = st.colComplete + nm + maxed + math.floor(st.fusions / 5)
				st.m0 = st.m0 or mastery
				if opts.m8 then
					-- Phase 2 (SIMULATION) : étoiles fondées sur des activités VARIÉES. Cinq familles de points :
					-- exploration (vols réussis en biomes 10-12 / 10), captures (œufs volés / 40), fusions (/ 5),
					-- collections (collections complètes + mutations vues), maîtrise des dragons (dragons niveau 10+ / 2).
					-- L'étoile k exige k points nouveaux, mais une même famille compte au plus 1 + ⌊k/2⌋ points :
					-- impossible de tout faire avec une seule activité.
					local m8 = opts.m8
					local niv10 = 0
					for _, d in st.dragons do
						if (d.level or 1) >= (m8.niveau or 10) then
							niv10 += 1
						end
					end
					local pts = {
						exploration = math.floor(st.hautsVols / (m8.exploration or 10)),
						captures = math.floor((st.v10.vols - st.v10.captures) / (m8.captures or 40)),
						fusions = math.floor(st.fusions / (m8.fusions or 5)),
						collections = st.colComplete + nm,
						dragons = math.floor(niv10 / (m8.dragons or 2)),
					}
					st.m8base = st.m8base or table.clone(pts)
					local k = st.rebirths - 10
					local cap = 1 + math.floor(k / 2)
					local total = 0
					for c, v in pts do
						total += math.min(cap, math.max(0, v - (st.m8base :: any)[c]))
					end
					if total < k then
						gateBlocked, gateWhy = true, "maîtrise variée"
					end
				elseif mastery < st.m0 + (opts.masteryStep or 1) * (st.rebirths - 10) then
					gateBlocked, gateWhy = true, "maîtrise"
				end
			end
			local base = avgIncome()
			-- CQ V6 : accès réel (vitesse de portage suffisante), distinct du premier œuf volé (« biome_b »),
			-- qui attend aussi une couveuse libre et le minuteur de vol
			for ab = 1, bestBiome() do
				mark("acces_" .. ab, t)
			end
			local opts2 = {}
			local function option(name, c, gain, apply, progression)
				if c and gain and gain > 0 and c > 0 then
					table.insert(
						opts2,
						{ name = name, cost = c, payback = c / gain, apply = apply, progression = progression }
					)
				end
			end
			-- emplacement de production
			if st.slots < GC.Base.MaxProductionSlots then
				local price = E.slotPrice(
					st.slots + 1,
					GC.Base.StartingProductionSlots,
					GC.Base.SlotBasePrice,
					GC.Base.SlotPriceGrowth,
					st.rebirths,
					GC.Base.SlotRebirthPriceIncrease
				)
				local gain
				if #st.dragons > st.slots then
					st.slots += 1
					gain = avgIncome() - base
					st.slots -= 1
				end
				-- en dessous de la condition de Renaissance, un emplacement vide reste utile pour l'atteindre
				if (not gain or gain <= 0) and st.slots < reqSlots then
					gain = math.max(base, 1) * 0.05
				end
				option("emplacement " .. (st.slots + 1), price, gain, function()
					st.slots += 1
				end)
			end
			local function tryUpgrade(id)
				local u = U[id]
				if lvl(id) >= u.Max then
					return
				end
				local c = upCost(id, lvl(id))
				st.up[id] = lvl(id) + 1
				local gain = avgIncome() - base
				st.up[id] -= 1
				option(id, c, gain, function()
					st.up[id] = lvl(id) + 1
				end)
			end
			tryUpgrade("OrbSellValue")
			tryUpgrade("LizardHarvestSpeed")
			if lvl("LizardSlots") < U.LizardSlots.Max then
				local c = E.upgradeCost(U.LizardSlots.Base, U.LizardSlots.Growth, lvl("LizardSlots"))
					+ LSTAT.Commun.price
				st.up.LizardSlots = lvl("LizardSlots") + 1
				table.insert(st.lizards, { rarity = "Commun" })
				local gain = avgIncome() - base
				table.remove(st.lizards, #st.lizards)
				st.up.LizardSlots -= 1
				option("lézard actif", c, gain, function()
					st.up.LizardSlots = lvl("LizardSlots") + 1
					table.insert(st.lizards, { rarity = "Commun" })
				end)
			end
			-- meilleur lézard obtenu au Roll gratuit (raretés atteignables en ~10 min de Roll)
			for _, rid in LORDER do
				local p = LSTAT[rid].weight * LSTAT[rid].n / totalW
				local worst = st.lizards[#st.lizards]
				if p >= 1 / 50 and worst and RAR[rid].rank > RAR[worst.rarity].rank then
					local old = worst.rarity
					worst.rarity = rid
					local gain = avgIncome() - base
					worst.rarity = old
					option("lézard " .. rid, LSTAT[rid].price, gain, function()
						st.lizards[#st.lizards].rarity = rid
					end)
				end
			end
			-- améliorations individuelles des dragons placés
			for _, d in placed() do
				for _, kind in { "Level", "Speed" } do
					local u = GC.DragonUpgrades[kind]
					local idx = if kind == "Level" then d.level - 1 else d.speedLevel
					if idx < u.Max then
						local g = if kind == "Level" and opts.dragonGrowth then opts.dragonGrowth else u.Growth
						local c = E.dragonUpgradeCost(u.Base, g, idx, RAR[d.rarity].mult, d.size)
						local key = if kind == "Level" then "level" else "speedLevel"
						d[key] += 1
						local gain = avgIncome() - base
						d[key] -= 1
						option(kind .. " dragon", c, gain, function()
							d[key] += 1
						end)
					end
				end
			end
			-- force / vitesse : paquet de niveaux nécessaire pour atteindre le biome suivant
			-- CQ V10 lot 2 : opts.noTrain = true -> le joueur n'achète jamais force ni vitesse (analyse seulement)
			if opts.eggModel == "v10" and not opts.noTrain then
				local pot0 = potential()
				for _, id in ACHAT_FORCE_VITESSE do
					local u = U[id]
					local lv0 = lvl(id)
					local c, bestK, bestR, bestC, bestV = 0, 0, 0, 0, 0
					for k = 1, 8 do
						if lv0 + k > u.Max then
							break
						end
						c += upCost(id, lv0 + k - 1)
						st.up[id] = lv0 + k
						local gainFrac = if pot0 > 0 then potential() / pot0 - 1 else 0
						-- un meilleur potentiel de vol ne relève le revenu qu'au fil des éclosions : part réalisée
						-- dans l'horizon d'achat = CAL.realisation (hypothèse, 0,3 par défaut ; sensibilité testée)
						local value = math.max(base, 0.2) * gainFrac * (CAL.realisation or 0.3)
						-- condition de biome de la Renaissance : la force/vitesse qui ouvre le biome exigé vaut cher
						if gateBlocked and bestBiome() >= needB then
							value = math.max(value, math.max(base, 0.2) * c / 120)
						end
						if value / c > bestR then
							bestR, bestK, bestC, bestV = value / c, k, c, value
						end
					end
					st.up[id] = lv0
					if bestK > 0 then
						local kk = bestK
						option(id .. " ×" .. kk, bestC, bestV, function()
							st.up[id] = lvl(id) + kk
						end)
					end
				end
			end
			for _, id in (if opts.noTrain or opts.eggModel == "v10" then {} else ACHAT_FORCE_VITESSE) do
				local u = U[id]
				local before, lv0 = bestBiome(), lvl(id)
				local c, k = 0, 0
				while lv0 + k < u.Max and k < 8 do
					c += upCost(id, lv0 + k)
					k += 1
					st.up[id] = lv0 + k
					if bestBiome() > before then
						break
					end
				end
				local after = bestBiome()
				st.up[id] = lv0
				if after > before and before < 12 then
					local kk = k
					-- CQ V9 : opts.biomeRule = "reel" -> valeur d'un biome = gain de revenu attendu si les dragons
					-- produisaient au niveau moyen des œufs du nouveau biome (remplacement immédiat : estimation haute).
					local value = math.max(base, 0.2) / (strat.biomeMinutes * 60)
					if opts.biomeRule == "reel" then
						local function q(bb)
							local w, s2 = 0, 0
							for r, wt in EG.eggs[bb].rarityWeights do
								w += wt
								s2 += wt * RAR[r].mult
							end
							return s2 / w
						end
						value = math.max(base, 0.2) * math.max(0, q(after) / q(before) - 1)
					end
					option(id .. " ×" .. kk, c, value, function()
						st.up[id] = lvl(id) + kk
					end, true)
				end
			end
			table.sort(opts2, function(a, b)
				return a.payback < b.payback
			end)
			local saving = st.slots >= reqSlots
			local horizon = if saving then strat.saveHorizon else 3600
			local best = opts2[1]
			local wantsMore = best and best.payback <= horizon
			-- Bases compactes (2026-12-17) : opts.biomeHorizon -> la force ou la vitesse qui ouvre un biome reste achetée
			-- pendant l'épargne de la Renaissance si sa rentabilité est sous cet horizon (objectif de progression).
			if not wantsMore and opts.biomeHorizon then
				for _, o in opts2 do
					if o.progression and o.payback <= opts.biomeHorizon then
						best, wantsMore = o, true
						break
					end
				end
			end
			if saving and gateBlocked then
				st.goal = { name = gateWhy .. " pour la Renaissance", cost = 0 }
			elseif saving and not wantsMore and not strat.noRebirth then
				st.goal = { name = "Renaissance " .. (st.rebirths + 1), cost = rCost }
			elseif best then
				st.goal = { name = best.name, cost = best.cost }
			elseif not saving then
				st.goal = { name = "emplacements pour la Renaissance (" .. reqSlots .. ")", cost = 0 }
			end
			if saving and not gateBlocked and st.money >= rCost and not wantsMore and not strat.noRebirth then
				st.spentRebirth += rCost
				st.money = 0
				st.slots = GC.Base.StartingProductionSlots
				st.rebirths += 1
				dirty = true
				progress()
				progressSig()
				local gapRb = totalPlayed - st.lastRb
				st.sansRbMax = math.max(st.sansRbMax, gapRb)
				if st.rebirths <= 11 then
					st.sansRbMax12 = math.max(st.sansRbMax12, gapRb)
				end
				st.lastRb = totalPlayed
				table.insert(rebirthTimes, t)
				if trace then
					table.insert(trace.events, {
						t = t,
						played = totalPlayed,
						kind = "renaissance",
						name = "R" .. st.rebirths,
						cost = rCost,
						incomePerMin = avgIncome() * 60,
					})
				end
				table.insert(
					log,
					string.format("%7.1f h  RENAISSANCE %d (coût %s)", t / 3600, st.rebirths, E.format(rCost))
				)
			elseif wantsMore and st.money >= best.cost then
				st.money -= best.cost
				st.spentBuy += best.cost
				best.apply()
				-- Préparation phase 2 (SIMULATION) : opts.rapidBuy -> le joueur enchaîne les achats (boutons ×5 / Max)
				-- au lieu d'attendre 20 à 90 s entre deux achats ; sans cela, un joueur riche aux sessions courtes
				-- (profil occasionnel) passe toute sa session à acheter et ne renaît jamais (anomalie V6–V8).
				if opts.rapidBuy then
					nextBuy = t
				end
				dirty = true
				progress()
				sortLizards()
				if trace then
					table.insert(trace.events, {
						t = t,
						played = totalPlayed,
						kind = "achat",
						name = best.name,
						cost = best.cost,
						incomePerMin = avgIncome() * 60,
					})
				end
				mark("achat_1", t)
				mark(best.name, t)
			end
		end
		if st.slots >= 5 then
			mark("5_emplacements", t)
		end
		if trace and t >= (trace.nextSample or 0) then
			trace.nextSample = t + 1800
			table.insert(trace.samples, {
				t = t,
				income = avgIncome(),
				rebirths = st.rebirths,
				biome = bestBiome(),
				speed = lvl("Speed"),
				strength = lvl("Strength"),
				dragons = #st.dragons,
				offline = st.offlineEarned,
			})
		end
		t += dt
		playedSeconds += dt
		totalPlayed += dt
		playedForProgress = totalPlayed
		if opts.snapshots then
			local snaps = opts.snapshots
			snapIdx = snapIdx or 1
			while snaps[snapIdx] and totalPlayed >= snaps[snapIdx] do
				local ups = 0
				for _, lv in st.up do
					ups += lv
				end
				local inc60 = avgIncome() * 60
				local g = st.goal
				local wait = if g and g.cost > st.money and inc60 > 0 then (g.cost - st.money) / inc60 else 0
				table.insert(snapOut, {
					played = snaps[snapIdx],
					realHours = t / 3600,
					earned = st.earned,
					money = st.money,
					incomePerMin = inc60,
					dragons = #st.dragons,
					placed = math.min(#st.dragons, st.slots),
					upgrades = ups,
					speed = lvl("Speed"),
					strength = lvl("Strength"),
					lizards = #st.lizards,
					slots = st.slots,
					biome = bestBiome(),
					biomeVole = st.v10.biomeMaxVole,
					rebirths = st.rebirths,
					vols = st.v10.vols,
					captures = st.v10.captures,
					goal = if g then g.name else "-",
					goalMinutes = wait,
					stagCount = st.stagCount,
					stagMax = math.max(st.stagMax, totalPlayed - st.lastProgress),
					sansRbMax = math.max(st.sansRbMax, totalPlayed - st.lastRb),
					sansRbMax12 = if st.rebirths < 11
						then math.max(st.sansRbMax12, totalPlayed - st.lastRb)
						else st.sansRbMax12,
					sigMax = math.max(st.sigMax, totalPlayed - st.lastSig),
					sigTotal = st.sigTotal + (if totalPlayed - st.lastSig > STAG then totalPlayed - st.lastSig else 0),
					sigCount = st.sigCount,
					colComplete = st.colComplete,
					fusions = st.fusions,
					mutations = (function()
						local n = 0
						for _ in st.mutSeen do
							n += 1
						end
						return n
					end)(),
				})
				snapIdx += 1
			end
			if not snaps[snapIdx] then
				break
			end
		end
		if opts.maxPlayHours and totalPlayed >= opts.maxPlayHours * 3600 then
			break
		end
		-- fin de session : le joueur se déconnecte, la progression hors ligne est rejouée par OfflineProgress
		if playedSeconds >= playSeconds then
			local away = 24 * 3600 - playSeconds
			local _, prod, _, avg = income(false, false)
			local r = OP.compute({
				lastSeen = t,
				now = t + away,
				maxSeconds = GC.Offline.MaxSeconds,
				efficiency = GC.Offline.Efficiency,
				orbsPerSecond = prod,
				avgOrbValue = avg,
				lizardOrbsPerSecond = lizardRate(),
				collectorCapacity = 60,
				collectorStart = 0,
				effectiveSeconds = function(a, b)
					return (b - a)
						* (DN.DaySeconds + (DN.CycleSeconds - DN.DaySeconds) * DN.NightProductionMult)
						/ DN.CycleSeconds
				end,
			})
			st.money += r.moneyEarned
			st.earned += r.moneyEarned
			st.offlineEarned += r.moneyEarned
			-- essai CQ phase 2 : incubation suspendue pendant l'absence (le vrai jeu, lui, continue de couver)
			if opts.incubPauseOffline then
				for _, e in st.incub do
					e.done += away
				end
			end
			t += away
			playedSeconds = 0
		end
	end
	local gaps, maxJump, maxJumpAt = {}, 1, 0
	for i, rt in rebirthTimes do
		gaps[i] = rt - (rebirthTimes[i - 1] or 0)
		if i >= 3 and gaps[i - 1] > 0 then
			local j = gaps[i] / gaps[i - 1]
			if j > maxJump then
				maxJump, maxJumpAt = j, i
			end
		end
	end
	return {
		rebirthTimes = rebirthTimes,
		gaps = gaps,
		stagLog = st.stagLog,
		maxJump = maxJump,
		maxJumpAt = maxJumpAt,
		milestones = milestones,
		log = log,
		endTime = t,
		incomePerMin = avgIncome() * 60,
		dragons = #st.dragons,
		biome = bestBiome(),
		upgrades = st.up,
		indexCount = st.indexCount,
		indexCategoriesDone = st.indexDone,
		indexMoneyMult = st.indexMult,
		rebirths = st.rebirths,
		spentBuy = st.spentBuy,
		spentRebirth = st.spentRebirth,
		offlineEarned = st.offlineEarned,
		v10 = st.v10, -- CQ V10 final : vols, captures, tailles volées, biome maximal volé
		playHours = totalPlayed / 3600,
		snapshots = snapOut, -- refonte V2 : relevés aux temps de jeu demandés (opts.snapshots, en secondes)
	}
end

-- ===== Contrôle qualité V248 : les 30 PREMIÈRES MINUTES d'un vrai nouveau joueur (SIMULATION, pas de 2 en 2 s) =====
-- Modèle à événements discrets (pas de 0,25 s, comme le serveur) avec les VRAIS modules : vols groupés
-- (Shared/Logic/VolsGroupes + Config/HabitatsVol.Production), durée de vol (Shared/Logic/TrajectoireVol + habitats réels),
-- lézards (capacité, vitesse, trajet collecteur -> vente de LizardService), prix et effets de GameConfig, catalogues.
-- Aucune injection : 0 pièce, le Brindeflamme Moyen de départ (à poser soi-même) et un Lézardeau.
-- Hypothèses de comportement (PROVISOIRES, à comparer à Invoke("journalNouveauJoueur") en jeu) :
--  * arrivée à la base 15 s, pose du dragon 5 s ; un œuf du biome 1 : aller-retour 64 s (vitesse 18, œuf Moyen),
--    réussite 90 % ; 5 s pour le mettre à couver ; la zone sauvage est fermée la nuit (pas de départ si le vol ne
--    finit pas avant la nuit) ; 3 couveuses ; 1er œuf éclos en 30 s au plus (Assistance.firstEggFast) ;
--  * vendMain : le joueur ramasse le collecteur (sac de 15) et vend lui-même quand il n'a rien d'autre à faire
--    et qu'au moins 4 orbes attendent (8 s) ; sinon seuls les lézards vendent ;
--  * achats : le moins cher des achats rentables en moins de `horizon` s (900 par défaut) (habitat seulement s'il a un dragon à poser,
--    ou s'il en manque pour la 1re Renaissance) ;
--  * temps mort = plus de 60 s d'affilée sans aucune action possible ni récompense notable (achat, éclosion, œuf).
-- V253 (première expérience, GameConfig.PremiereExperience) : si PoseAuto, le dragon de départ est posé d'office
-- (habitat 1) et attend le joueur ; hypothèses PROVISOIRES : accueil Bienvenue.Duree s, puis 3,5 s de marche et une
-- caresse (opts.caresse = false : le joueur ne caresse pas, départ au plafond AttenteApresBienvenue) ; 1er lot avancé
-- (PremiereExperience.dureeOrbe). opts.premiere = false rend l'ancien début (marche 15 s, pose 5 s).
-- opts : phase (secondes dans le cycle jour/nuit au départ), minutes, vendMain, seed, horizon, premiere, caresse,
--        prod = { remplace HabitatsVol.Production }, base = { remplace GameConfig.Base }, venteParNiveau.
function Sim.debutant(opts)
	opts = opts or {}
	local HV = require("../src/ReplicatedStorage/Shared/Config/HabitatsVol")
	local VG = require("../src/ReplicatedStorage/Shared/Logic/VolsGroupes")
	local PE = require("../src/ReplicatedStorage/Shared/Logic/PremiereExperience")
	local PEC = GC.PremiereExperience
	-- V324 (opts.v324) : introduction (opts.intro s, défaut 90), aucun lézard offert, cadeau du jour 1, 1er lézard adopté
	-- au levier de Roll (prix du lézard Commun), vente à la main au tapis tant qu'aucun lézard ne travaille.
	local v324 = opts.v324 == true
	local premiere = PEC.PoseAuto and opts.premiere ~= false and not v324
	local MARCHE_DRAGON = 3.5 -- PROVISOIRE : du point d'apparition à portée de caresse (~40 studs)
	local etatPE = if premiere then PE.nouvelle("depart", 0, PEC) else nil
	local okT, TV = pcall(require, "../src/ReplicatedStorage/Shared/Logic/TrajectoireVol")
	local volsDe0
	local cfg = table.clone(HV.Production)
	for k, v in (opts.prod or {}) :: any do
		cfg[k] = v
	end
	local B = table.clone(GC.Base)
	for k, v in (opts.base or {}) :: any do
		B[k] = v
	end
	local U = GC.Upgrades
	local rand = rng(opts.seed or 7)
	local DT = 0.25
	local FIN = (opts.minutes or 30) * 60
	local HOR = opts.horizon or 900 -- un débutant achète ce qui se rembourse en moins de 15 min
	local COLLECTEUR = { x = 0, y = 1, z = -10 } -- Layout.Local.Collector
	local CHEMIN_LEZARD = 34 -- |Collector - SellZone| (Layout.Local)
	local VOL_OEUF, P_OEUF, POSE, VENTE_MAIN = 64, 0.9, 5, 8

	local cacheVols = {}
	local function volsDe(slot, vitesse)
		local cle = slot .. "|" .. vitesse
		local c = cacheVols[cle]
		if c then
			return c[1], c[2]
		end
		local a, b = volsDe0(slot, vitesse)
		cacheVols[cle] = { a, b }
		return a, b
	end
	function volsDe0(slot, vitesse)
		local h = HV.habitat(slot)
		local V = HV.Vol
		if okT then
			local ok, a, b = pcall(function()
				local per = TV.v(h.x, h.sol + 1, h.z)
				local stat = TV.stationnaire(TV.v(COLLECTEUR.x, COLLECTEUR.y, COLLECTEUR.z), per, V)
				local l = TV.chemin(TV.pointsAller(per, stat, h.sortie, V)).longueur
				return TV.duree(TV.dureeAller(l, vitesse, V), V)
			end)
			if ok and a then
				return a, b
			end
		end
		local l = math.sqrt(h.x ^ 2 + (h.z - COLLECTEUR.z) ^ 2) + 15
		local aller = math.clamp(l / vitesse, V.AllerMin, V.AllerMax)
		return V.Accroupi + V.Decollage + 2 * aller + V.Depot + V.Atterrissage,
			V.Accroupi + V.Decollage + aller + V.Depot
	end

	-- dragons : valeur d'une orbe (pièces brutes) et durée d'une orbe, comme ProductionService
	local function dragonDe(sp, sizeId)
		local z
		for _, s in SIZES do
			if s.id == sizeId then
				z = s
			end
		end
		return {
			sp = sp,
			size = z,
			power = math.floor(sp.baseStats.power * z.powerMult),
			level = 1,
			speedLevel = 0,
			slot = nil,
		}
	end
	local function valeur(d)
		return E.orbValue(
			{ species = "", level = d.level, sizeMult = d.size.powerMult, mutation = "", power = d.power },
			{
				rarityMult = RAR[d.sp.rarity].mult,
				mutationMult = 1,
				baseProduction = d.sp.baseStats.baseProduction,
				sellUpgradeLevel = 0,
				sellPerLevel = 0,
				rebirths = 0,
				rebirthPerLevel = 0,
				friendBonus = 0,
				boostMult = 1,
				indexBonus = 0,
			}
		)
	end
	local function vitesse(d)
		return E.dragonSpeed(d.sp.baseStats.speed, d.speedLevel, GC.DragonUpgrades.Speed.PerLevel)
	end
	local function dureeOrbe(d, nuit)
		return E.tripSeconds(
			d.sp.baseStats.tripSeconds,
			vitesse(d),
			GC.Production.ReferenceSpeed,
			nuit,
			DN.NightProductionMult
		)
	end
	local starter
	for _, d in D.dragons do
		if d.id == GC.StarterDragon then
			starter = d
		end
	end
	local st = {
		money = 0,
		gagne = 0,
		slots = B.StartingProductionSlots,
		up = {},
		dragons = { dragonDe(starter, "Moyen") },
		lezards = if v324
			then {}
			else {
				{ cap = LSTAT.Commun.cap, vit = LSTAT.Commun.speed, phase = "aller", fin = 0, porte = 0, val = 0 },
			},
		collecteur = 0,
		collVal = 0,
		couveuses = {},
		eclos = 0,
	}
	local lv = function(id)
		return st.up[id] or 0
	end
	local function multVente()
		return 1 + lv("OrbSellValue") * (opts.venteParNiveau or U.OrbSellValue.PerLevel)
	end
	local jalons, ordre = {}, {}
	local function jalon(cle, t, texte)
		if not jalons[cle] then
			jalons[cle] = t
			table.insert(ordre, { t = t, cle = cle, texte = texte or cle })
		end
	end
	local function vendre(n, val, t, parMain)
		if n <= 0 then
			return
		end
		local p = val * multVente()
		st.money += p
		st.gagne += p
		jalon("revenu", t, "1er revenu")
		if parMain then
			jalon("venteMain", t, "1re vente à la main")
		end
	end
	-- revenu stable (pièces/s) des dragons posés, limité par le débit des lézards (+ main si vendMain)
	local function debitLezards()
		local bonus = 1 + lv("LizardHarvestSpeed") * U.LizardHarvestSpeed.PerLevel
		local tot = 0
		for i = 1, math.min(#st.lezards, GC.Lizards.StartingActiveSlots + lv("LizardSlots")) do
			local l = st.lezards[i]
			tot += l.cap / (2 * (CHEMIN_LEZARD / (l.vit * bonus) + 0.25))
		end
		return tot
	end
	local function revenu()
		local prod, val = 0, 0
		for _, d in st.dragons do
			if d.slot then
				local du = dureeOrbe(d, false)
				prod += 1 / du
				val += valeur(d) / du
			end
		end
		if prod <= 0 then
			return 0
		end
		local main = opts.vendMain or (v324 and #st.lezards == 0)
		local livre = math.min(prod, debitLezards() + (if main then 15 / 60 else 0))
		return livre * val / prod * multVente()
	end
	local function poser(t)
		local pris = {}
		for _, d in st.dragons do
			if d.slot then
				pris[d.slot] = true
			end
		end
		for _, d in st.dragons do
			if not d.slot then
				for s = 1, st.slots do
					if not pris[s] then
						d.slot, pris[s] = s, true
						d.etat = nil
						jalon("habitatOccupe" .. s, t, ("habitat %d occupé"):format(s))
						break
					end
				end
			end
		end
	end
	-- options d'achat : { nom, prix, gain (pièces/s), appliquer }
	local function options()
		local base, out = revenu(), {}
		local function opt(nom, prix, gain, f)
			if prix and gain and gain > 0 then
				table.insert(out, { nom = nom, prix = prix, retour = prix / gain, f = f })
			end
		end
		local libres = 0
		for _, d in st.dragons do
			if not d.slot then
				libres += 1
			end
		end
		if st.slots < B.MaxProductionSlots then
			local prix = E.slotPrice(
				st.slots + 1,
				B.StartingProductionSlots,
				B.SlotBasePrice,
				B.SlotPriceGrowth,
				0,
				B.SlotRebirthPriceIncrease
			)
			local gain = 0
			if libres > 0 then
				-- gain réel : un dragon de plus ne rapporte rien si les lézards sont déjà le goulot
				local libre
				for _, d in st.dragons do
					if not d.slot then
						libre = d
					end
				end
				libre.slot = st.slots + 1
				gain = revenu() - base
				libre.slot = nil
			end
			if gain <= 0 and st.slots < GC.Rebirth.RequiredSlotsBase then
				gain = math.max(base, 0.1) * 0.05
			end
			opt("habitat " .. (st.slots + 1), prix, gain, function()
				st.slots += 1
			end)
		end
		for _, id in { "OrbSellValue", "LizardHarvestSpeed" } do
			if lv(id) < U[id].Max then
				st.up[id] = lv(id) + 1
				local g = revenu() - base
				st.up[id] -= 1
				opt(id, E.upgradeCost(U[id].Base, U[id].Growth, lv(id)), g, function()
					st.up[id] = lv(id) + 1
				end)
			end
		end
		if lv("LizardSlots") < U.LizardSlots.Max then
			local prix = E.upgradeCost(U.LizardSlots.Base, U.LizardSlots.Growth, lv("LizardSlots")) + LSTAT.Commun.price
			st.up.LizardSlots = lv("LizardSlots") + 1
			table.insert(
				st.lezards,
				{ cap = LSTAT.Commun.cap, vit = LSTAT.Commun.speed, phase = "aller", fin = 0, porte = 0, val = 0 }
			)
			local g = revenu() - base
			table.remove(st.lezards)
			st.up.LizardSlots -= 1
			opt("LizardSlots", prix, g, function()
				st.up.LizardSlots = lv("LizardSlots") + 1
				table.insert(
					st.lezards,
					{ cap = LSTAT.Commun.cap, vit = LSTAT.Commun.speed, phase = "aller", fin = 0, porte = 0, val = 0 }
				)
			end)
		end
		for _, d in st.dragons do
			if d.slot then
				for _, k in { "Level", "Speed" } do
					local u = GC.DragonUpgrades[k]
					local cle = if k == "Level" then "level" else "speedLevel"
					local idx = if k == "Level" then d.level - 1 else d.speedLevel
					if idx < u.Max then
						d[cle] += 1
						local g = revenu() - base
						d[cle] -= 1
						opt(
							"dragon " .. k,
							E.dragonUpgradeCost(u.Base, u.Growth, idx, RAR[d.sp.rarity].mult, d.size.powerMult),
							g,
							function()
								d[cle] += 1
							end
						)
					end
				end
			end
		end
		return out
	end

	local phase0 = opts.phase or 0
	local joueur = { action = "marche", fin = 15, oeuf = nil }
	if v324 then
		joueur.action, joueur.fin = "intro", opts.intro or 90
	end
	if premiere then
		st.dragons[1].slot = 1
		st.dragons[1].premiere = true
		jalon("pose", 0, "dragon de départ posé d'office (habitat 1)")
		joueur.action, joueur.fin = "accueil", PEC.Bienvenue.Duree
	end
	local mortDepuis, morts, totalMort = nil, {}, 0
	local achats = {}
	local t = 0
	while t < FIN do
		t += DT
		local cyc = (phase0 + t) % DN.CycleSeconds
		local nuit = cyc >= DN.DaySeconds
		local now = t
		-- 1. production (vrais vols groupés)
		for _, d in st.dragons do
			if d.slot and not (d.premiere and etatPE and not PE.liberee(etatPE, now)) then
				local normale = dureeOrbe(d, nuit)
				local vd, va = volsDe(d.slot, vitesse(d))
				if not d.etat then
					d.accelere = d.premiere == true
					d.etat = VG.nouveau(now, PE.dureeOrbe(d.accelere, true, normale, PEC), cfg.ReposMin)
				end
				local du = PE.dureeOrbe(d.accelere == true, d.etat.premier, normale, PEC)
				local _, dep = VG.avancer(d.etat, now, {
					dureeOrbe = du,
					volDuree = vd,
					volArrivee = va,
					depot = HV.Vol.Depot,
					collecteurPlein = st.collecteur >= GC.Production.MaxOrbsWaitingInCollector,
				}, cfg)
				if d.accelere and not d.etat.premier then
					d.accelere = false
					d.etat.prodDuree = normale -- comme ProductionService : une seule orbe avancée par orbe du 1er lot
				end
				if d.etat.enVol then
					jalon("decollage", t, "1er décollage (lot de " .. d.etat.portees .. " orbes)")
				end
				if dep > 0 then
					st.collecteur += dep
					st.collVal += dep * valeur(d)
					jalon("depot", t, "1re orbe déposée au collecteur")
				end
			end
		end
		-- 2. lézards (LizardService : aller au collecteur, prendre, aller vendre)
		local bonus = 1 + lv("LizardHarvestSpeed") * U.LizardHarvestSpeed.PerLevel
		for i = 1, math.min(#st.lezards, GC.Lizards.StartingActiveSlots + lv("LizardSlots")) do
			local l = st.lezards[i]
			local leg = CHEMIN_LEZARD / (l.vit * bonus)
			if t >= l.fin then
				if l.phase == "aller" or l.phase == "attente" then
					if st.collecteur > 0 then
						local n = math.min(l.cap, st.collecteur)
						local v = st.collVal / st.collecteur * n
						st.collecteur -= n
						st.collVal -= v
						l.porte, l.val, l.phase, l.fin = n, v, "vente", t + leg + 0.25
					else
						l.phase, l.fin = "attente", t + 1
					end
				elseif l.phase == "vente" then
					vendre(l.porte, l.val, t, false)
					jalon("lezardVend", t, "1re vente par un lézard")
					l.porte, l.val, l.phase, l.fin = 0, 0, "aller", t + leg + 0.25
				end
			end
		end
		-- 3. couveuses
		for i = #st.couveuses, 1, -1 do
			local c = st.couveuses[i]
			if t >= c.fin then
				table.remove(st.couveuses, i)
				table.insert(st.dragons, c.dragon)
				st.eclos += 1
				jalon(
					"eclosion" .. st.eclos,
					t,
					("éclosion n° %d (%s %s)"):format(st.eclos, c.dragon.sp.rarity, c.dragon.size.id)
				)
				poser(t)
			end
		end
		-- 4. joueur
		local recompense = false
		if t >= joueur.fin then
			if joueur.action == "accueil" then
				PE.bienvenue(etatPE, t, PEC)
				jalon("accueil", t, "fin de l'accueil du dragon")
				joueur.action, joueur.fin = "versDragon", t + MARCHE_DRAGON
			elseif joueur.action == "versDragon" then
				if opts.caresse ~= false then
					PE.caresse(etatPE, t, PEC)
					jalon("caresse", t, "1re caresse (1re interaction)")
				end
				recompense = true
				joueur.action = "libre"
			elseif joueur.action == "intro" then
				st.dragons[1].slot = 1
				jalon("pose", t, "fin de l'introduction : dragon de départ RARE dans l'habitat 1")
				local cadeau = opts.cadeau or 150
				st.money += cadeau
				st.gagne += cadeau
				jalon("cadeau", t, "cadeau du jour 1 (" .. cadeau .. ")")
				joueur.action = "libre"
			elseif joueur.action == "marche" then
				joueur.action, joueur.fin = "pose", t + POSE
			elseif joueur.action == "pose" then
				st.dragons[1].slot = 1
				jalon("pose", t, "dragon de départ posé")
				joueur.action = "libre"
			elseif joueur.action == "oeuf" then
				if rand() < P_OEUF then
					local egg = EG.eggs[1]
					local rarity = pickWeighted(egg.rarityWeights, rand())
					local pool = {}
					for _, d in SPECIES[rarity] do
						if d.homeBiome == egg.biome then
							table.insert(pool, d)
						end
					end
					if #pool == 0 then
						pool = SPECIES[rarity]
					end
					local sp = pool[math.clamp(math.floor(rand() * #pool) + 1, 1, #pool)]
					local sw = {}
					for i, z in SIZES do
						sw[i] = z.spawnPercent
					end
					local z = SIZES[pickWeighted(sw, rand())]
					local tq = EG.incubationSeconds[rarity]
					local du = tq.small * (tq.big / tq.small) ^ z.incubationT * 6 / 7
					if st.eclos == 0 and #st.couveuses == 0 then
						du = math.min(du, GC.Eggs.TutorialIncubationSeconds)
					end
					table.insert(st.couveuses, { fin = t + POSE + du, dragon = dragonDe(sp, z.id) })
					jalon(
						"oeuf" .. (st.eclos + #st.couveuses),
						t,
						("œuf n° %d ramené (%s %s)"):format(st.eclos + #st.couveuses, rarity, z.id)
					)
				else
					jalon("oeufPerdu", t, "1er œuf perdu (rattrapé)")
				end
				recompense = true
				joueur.action, joueur.fin = "libre", t + POSE
			elseif joueur.action == "vente" then
				vendre(joueur.n, joueur.v, t, true)
				joueur.action = "libre"
			elseif joueur.action == "achat" then
				joueur.action = "libre"
			end
		end
		if
			v324
			and joueur.action == "libre"
			and t >= joueur.fin
			and #st.lezards == 0
			and st.money >= LSTAT.Commun.price
		then
			st.money -= LSTAT.Commun.price
			table.insert(
				st.lezards,
				{ cap = LSTAT.Commun.cap, vit = LSTAT.Commun.speed, phase = "aller", fin = t + 4, porte = 0, val = 0 }
			)
			jalon("lezard", t, "1er lézard adopté au levier (" .. LSTAT.Commun.price .. ")")
			joueur.action, joueur.fin = "achat", t + 4
		end
		if joueur.action == "libre" and t >= joueur.fin then
			local agi = false
			-- achats (le moins cher des rentables)
			local meilleur
			for _, o in (if t >= (joueur.prochainChoix or 0) then options() else {}) do
				if o.retour <= HOR and o.prix <= st.money and (not meilleur or o.prix < meilleur.prix) then
					meilleur = o
				end
			end
			if meilleur then
				st.money -= meilleur.prix
				meilleur.f()
				poser(t)
				table.insert(achats, { t = t, nom = meilleur.nom, prix = meilleur.prix })
				if string.sub(meilleur.nom, 1, 7) == "habitat" then
					jalon(meilleur.nom, t, meilleur.nom .. " acheté (" .. meilleur.prix .. ")")
				else
					jalon("amelioration", t, "1re amélioration (" .. meilleur.nom .. ", " .. meilleur.prix .. ")")
				end
				joueur.action, joueur.fin, agi, recompense = "achat", t + 2, true, true
			elseif not nuit and #st.couveuses < GC.Eggs.MaxIncubators and DN.DaySeconds - cyc >= VOL_OEUF then
				jalon("sauvage", t, "1er départ en zone sauvage")
				joueur.action, joueur.fin, agi = "oeuf", t + VOL_OEUF, true
			elseif (opts.vendMain or (v324 and #st.lezards == 0)) and st.collecteur >= 4 then
				local n = math.min(15, st.collecteur)
				local v = st.collVal / st.collecteur * n
				st.collecteur -= n
				st.collVal -= v
				joueur.action, joueur.fin, joueur.n, joueur.v, agi = "vente", t + VENTE_MAIN, n, v, true
			end
			if not meilleur then
				joueur.prochainChoix = t + 2 -- le joueur regarde ses achats toutes les 2 s
			end
			if not agi then
				mortDepuis = mortDepuis or t
			end
		end
		if joueur.action ~= "libre" or recompense then
			if mortDepuis and t - mortDepuis > 60 then
				table.insert(morts, { de = mortDepuis, a = t })
				totalMort += t - mortDepuis
			end
			mortDepuis = nil
		end
	end
	if mortDepuis and t - mortDepuis > 60 then
		table.insert(morts, { de = mortDepuis, a = t, enCours = true })
		totalMort += t - mortDepuis
	end
	table.sort(ordre, function(a, b)
		return a.t < b.t
	end)
	return {
		jalons = jalons,
		ordre = ordre,
		morts = morts,
		totalMort = totalMort,
		achats = achats,
		argent = st.money,
		gagne = st.gagne,
		slots = st.slots,
		dragons = #st.dragons,
		revenuMin = revenu() * 60,
		premierLot = cfg.PremierLot,
	}
end

return Sim
