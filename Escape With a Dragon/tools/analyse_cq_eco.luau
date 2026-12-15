-- CQ phase 1 (refonte V2) : comparaison de MODÈLES ÉCONOMIQUES, 100 graines par configuration (SIMULATIONS).
-- Dérivé de tools/analyse_phase1.luau. Les modèles changent des valeurs EN MÉMOIRE seulement (jamais GameConfig).
-- Usage : lune run tools/analyse_cq_eco.luau <profil> <graine_debut> <graine_fin> <modele>
-- Écrit CAPTURES/refonte_v2_phase1_cq/economie/sim/<modele>_<profil>_<debut>.csv
local Sim = require("../tests/progression_sim")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local fs = require("@lune/fs")
local process = require("@lune/process")
GC.Balance.Active = "F4"

local S = Sim.STRATEGIES
local OUT = process.env.SIM_OUT or "CAPTURES/refonte_v2_phase1_cq/economie/sim"
fs.writeDir(OUT)

-- temps de JEU demandés : 1, 5, 10, 15, 30 min, 1, 2, 5, 10, 25, 50 h
local POINTS = { 60, 300, 600, 900, 1800, 3600, 7200, 18000, 36000, 90000, 180000 }
local LIB = { "1 min", "5 min", "10 min", "15 min", "30 min", "1 h", "2 h", "5 h", "10 h", "25 h", "50 h" }

-- économies (courbe de coût des Renaissances) ; E0 = valeurs actuelles du jeu
local ECO = {
	E0 = { base = 25000, growth = 7, minGrowth = 1.15, decay = 0.76 },
	E1 = { base = 25000, growth = 7, minGrowth = 1.6, decay = 0.85 },
	E2 = { base = 25000, growth = 7, minGrowth = 2.0, decay = 0.85 },
}
-- modèles économiques comparés (règle de poursuite « porte ×1,2 » partout)
ECO.E3 = { base = 25000, growth = 7, minGrowth = 3.0, decay = 0.8 }
local CONFIGS = {
	-- M0 : valeurs actuelles du jeu
	{ id = "M0_actuel", rule = "porte", extra = { chaseFactor = 1.2 }, eco = "E0" },
	-- M1 : Renaissances plus chères en fin de partie (croissance minimale ×1,6)
	{ id = "M1_renaissance_x1_6", rule = "porte", extra = { chaseFactor = 1.2 }, eco = "E1" },
	-- M2 : Renaissances encore plus chères (×2,0)
	{ id = "M2_renaissance_x2", rule = "porte", extra = { chaseFactor = 1.2 }, eco = "E2" },
	-- M3 : 12 stades « longs » (croissance minimale ×3) : chaque Renaissance est un vrai palier
	{ id = "M3_stades_x3", rule = "porte", extra = { chaseFactor = 1.2 }, eco = "E3" },
	-- M4 : prix actuels, bonus de Renaissance réduit de moitié (+25 % au lieu de +50 %) et emplacements plus chers
	{
		id = "M4_bonus_reduit",
		rule = "porte",
		extra = { chaseFactor = 1.2 },
		eco = "E1",
		gc = function()
			GC.Rebirth.MultiplierPerRebirth = 0.25
			GC.Base.SlotPriceGrowth = 1.75
		end,
	},
	-- M5 : PROPOSITION « 12 stades = 12 biomes » : la Renaissance r+1 exige un œuf du biome r+2 ; prix E1 ;
	-- après le stade 12, « étoiles » : bonus réduit (×0,2) et prix ×2,5 par étoile
	{
		id = "M5_stades_biomes",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			costAfter = { from = 11, growth = 2.5 },
		},
		eco = "E1",
	},
	-- M6 : la même condition de biome avec les prix actuels (effet de la seule condition)
	{ id = "M6_biomes_prix_actuels", rule = "porte", extra = { chaseFactor = 1.2, biomeGate = true }, eco = "E0" },
	-- CQ final phase 1 : M7 = M6 (stades 1 à 12 = biome conquis, prix actuels) + objectif de biome (3 espèces du biome
	-- dans la collection) + fusions des doublons + bonus de collection complète (+5 %) ; après le stade 12, étoiles de
	-- prestige : bonus ×0,2 par étoile et un objectif de MAÎTRISE de plus par étoile (collection, mutation, fusions,
	-- amélioration au maximum). Prix inchangés (E0). PROVISOIRE, simulation seulement.
	{
		id = "M7_objectifs",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			m7 = { collectionNeed = 3, collectionBonus = 0.05, fusion = true },
		},
		eco = "E0",
	},
	-- M7b : même chose avec des étoiles plus chères (×1,6 par étoile après le stade 12)
	{
		id = "M7b_objectifs_etoiles_x1_6",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			costAfter = { from = 11, growth = 1.6 },
			m7 = { collectionNeed = 3, collectionBonus = 0.05, fusion = true },
		},
		eco = "E0",
	},
	-- Validation conditionnelle : un petit œuf du biome exigé compte pour la conquête
	{
		id = "V1_toutes_tailles",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			m7 = { collectionNeed = 3, collectionBonus = 0.05, fusion = true, anySize = true },
		},
		eco = "E0",
	},
	-- prix de la Force ×1,3 par niveau au-delà du niveau 12 (au lieu de ×1,55)
	{
		id = "V2_force_adoucie",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			m7 = { collectionNeed = 3, collectionBonus = 0.05, fusion = true },
			strengthSoft = { from = 12, growth = 1.3 },
		},
		eco = "E0",
	},
	-- 2 dragons éclos par biome au lieu de 3
	{
		id = "V3_deux_dragons",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			m7 = { collectionNeed = 2, collectionBonus = 0.05, fusion = true },
		},
		eco = "E0",
	},
	-- améliorations individuelles ×1,25 au lieu de ×1,42
	{
		id = "V4a_niveaux_x1_25",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			m7 = { collectionNeed = 3, collectionBonus = 0.05, fusion = true },
			dragonGrowth = 1.25,
		},
		eco = "E0",
	},
	-- améliorations individuelles ×1,30
	{
		id = "V4b_niveaux_x1_30",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			m7 = { collectionNeed = 3, collectionBonus = 0.05, fusion = true },
			dragonGrowth = 1.30,
		},
		eco = "E0",
	},
	-- gain d'un niveau croissant : +0,12 × (1 + (niveau − 1)/15)
	{
		id = "V5_niveaux_progressifs",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			m7 = { collectionNeed = 3, collectionBonus = 0.05, fusion = true },
			levelProg = 15,
		},
		eco = "E0",
	},
	-- V1 + V2 + V3 + V4b + V5 ensemble
	{
		id = "V6_combinee",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			m7 = { collectionNeed = 2, collectionBonus = 0.05, fusion = true, anySize = true },
			strengthSoft = { from = 12, growth = 1.3 },
			dragonGrowth = 1.30,
			levelProg = 15,
		},
		eco = "E0",
	},
	-- V6 + récompenses de Rebirth (couveuses 3/6/9, lézards 2/5/8/11, vol +2 % 4/7/10)
	{
		id = "V7_combinee_rebirth",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			m7 = { collectionNeed = 2, collectionBonus = 0.05, fusion = true, anySize = true },
			strengthSoft = { from = 12, growth = 1.3 },
			dragonGrowth = 1.30,
			levelProg = 15,
			rbBonus = true,
		},
		eco = "E0",
	},
	-- V1 + V2 + V3 + récompenses de Rebirth, SANS V4 / V5 (qui retardent la Renaissance du joueur occasionnel)
	{
		id = "V8_sans_niveaux",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			m7 = { collectionNeed = 2, collectionBonus = 0.05, fusion = true, anySize = true },
			strengthSoft = { from = 12, growth = 1.3 },
			rbBonus = true,
		},
		eco = "E0",
	},
	-- Préparation phase 2, deuxième campagne (100 graines × 4 profils, achat rapide pour tous)
	-- Référence M7 + achat rapide (correction de l'anomalie du profil occasionnel)
	{
		id = "P2_R0_M7",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			m7 = { collectionNeed = 3, collectionBonus = 0.05, fusion = true },
			rapidBuy = true,
		},
		eco = "E0",
	},
	-- V1 + V2 + V3 seules
	{
		id = "P2_A_V123",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			m7 = { collectionNeed = 2, collectionBonus = 0.05, fusion = true, anySize = true },
			strengthSoft = { from = 12, growth = 1.3 },
			rapidBuy = true,
		},
		eco = "E0",
	},
	-- A + bonus de Rebirth complets (couveuses 3/6/9, lézards 2/5/8/11, vol +2 % 4/7/10)
	{
		id = "P2_B_V123_rb_plein",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			m7 = { collectionNeed = 2, collectionBonus = 0.05, fusion = true, anySize = true },
			strengthSoft = { from = 12, growth = 1.3 },
			rapidBuy = true,
			rbBonus = true,
		},
		eco = "E0",
	},
	-- A + bonus réduits : couveuses 4/8, lézards 3/6/9, vol +1 % 5/10
	{
		id = "P2_C_V123_rb_reduit",
		rule = "porte",
		-- CQ V3 interfaces : paramètres lus dans GameConfig.Economie.Variantes.C (source unique avec le jeu)
		extra = {
			chaseFactor = 1.2,
			biomeGate = GC.Economie.Variantes.C.biomeGate,
			stars = GC.Economie.Variantes.C.stars,
			m7 = {
				collectionNeed = GC.Economie.Variantes.C.collection.need,
				collectionBonus = GC.Economie.Variantes.C.collection.bonus,
				fusion = GC.Economie.Variantes.C.collection.fusion,
				anySize = GC.Economie.Variantes.C.collection.anySize,
			},
			strengthSoft = GC.Economie.Variantes.C.strengthSoft,
			rapidBuy = true,
			rbBonus = GC.Economie.Variantes.C.rebirthBonus,
		},
		eco = "E0",
	},
	-- A + bonus minimaux : couveuse 6, lézards 4/8/12, pas de vol
	{
		id = "P2_D_V123_rb_minimal",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			m7 = { collectionNeed = 2, collectionBonus = 0.05, fusion = true, anySize = true },
			strengthSoft = { from = 12, growth = 1.3 },
			rapidBuy = true,
			rbBonus = { incub = { 6 }, liz = { 4, 8, 12 }, vol = {}, volPct = 0 },
		},
		eco = "E0",
	},
	-- Phase 2 intégration (2026-12-15) : C retenue + étoiles de maîtrise fondées sur des activités variées
	{
		id = "P2_K_C_etoiles_variees",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			m7 = { collectionNeed = 2, collectionBonus = 0.05, fusion = true, anySize = true },
			m8 = { exploration = 10, captures = 40, fusions = 5, dragons = 2, niveau = 10 },
			strengthSoft = { from = 12, growth = 1.3 },
			rapidBuy = true,
			rbBonus = { incub = { 4, 8 }, liz = { 3, 6, 9 }, vol = { 5, 10 }, volPct = 0.01 },
		},
		eco = "E0",
	},
	-- CQ graphique phase 2 (2026-12-15) : avance du profil occasionnel = gains hors ligne (12 h à 60 %).
	-- C + absence comptée 4 h au plus (60 %)
	{
		id = "P2_H_C_horsligne_4h",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			m7 = { collectionNeed = 2, collectionBonus = 0.05, fusion = true, anySize = true },
			strengthSoft = { from = 12, growth = 1.3 },
			rapidBuy = true,
			rbBonus = { incub = { 4, 8 }, liz = { 3, 6, 9 }, vol = { 5, 10 }, volPct = 0.01 },
		},
		eco = "E0",
		gc = function()
			GC.Offline.MaxSeconds = 4 * 3600
		end,
	},
	-- C + absence comptée 8 h au plus, à 30 %
	{
		id = "P2_I_C_horsligne_8h_30",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			m7 = { collectionNeed = 2, collectionBonus = 0.05, fusion = true, anySize = true },
			strengthSoft = { from = 12, growth = 1.3 },
			rapidBuy = true,
			rbBonus = { incub = { 4, 8 }, liz = { 3, 6, 9 }, vol = { 5, 10 }, volPct = 0.01 },
		},
		eco = "E0",
		gc = function()
			GC.Offline.MaxSeconds = 8 * 3600
			GC.Offline.Efficiency = 0.3
		end,
	},
	-- C + incubation suspendue hors ligne (test de cause : l'avance de l'occasionnel vient-elle des œufs ?)
	{
		id = "P2_J_C_incub_pause_horsligne",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			m7 = { collectionNeed = 2, collectionBonus = 0.05, fusion = true, anySize = true },
			strengthSoft = { from = 12, growth = 1.3 },
			rapidBuy = true,
			rbBonus = { incub = { 4, 8 }, liz = { 3, 6, 9 }, vol = { 5, 10 }, volPct = 0.01 },
			incubPauseOffline = true,
		},
		eco = "E0",
	},
	-- C + étoiles de maîtrise deux fois plus exigeantes
	{
		id = "P2_E_V123_rb_reduit_etoiles2",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			m7 = { collectionNeed = 2, collectionBonus = 0.05, fusion = true, anySize = true },
			strengthSoft = { from = 12, growth = 1.3 },
			rapidBuy = true,
			rbBonus = { incub = { 4, 8 }, liz = { 3, 6, 9 }, vol = { 5, 10 }, volPct = 0.01 },
			masteryStep = 2,
		},
		eco = "E0",
	},
	-- A + niveaux individuels plus rentables : +20 %/niveau au lieu de +12 % (prix ×1,42 inchangé)
	{
		id = "P2_F_V123_niveaux_20",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			m7 = { collectionNeed = 2, collectionBonus = 0.05, fusion = true, anySize = true },
			strengthSoft = { from = 12, growth = 1.3 },
			rapidBuy = true,
			levelGain = 20 / 12,
		},
		eco = "E0",
	},
	-- A + gain composé ×1,08 par niveau (prix ×1,42 inchangé)
	{
		id = "P2_G_V123_niveaux_composes",
		rule = "porte",
		extra = {
			chaseFactor = 1.2,
			biomeGate = true,
			stars = { from = 11, share = 0.2 },
			m7 = { collectionNeed = 2, collectionBonus = 0.05, fusion = true, anySize = true },
			strengthSoft = { from = 12, growth = 1.3 },
			rapidBuy = true,
			levelCompound = 0.08,
		},
		eco = "E0",
	},
}
-- générateur déterministe pour le hasard PAR JOUEUR (indépendant de celui de la partie)
local function lcg(seed)
	local x = (seed * 7919 + 104729) % 2147483647
	return function()
		x = (x * 48271) % 2147483647
		return x / 2147483647
	end
end
local function between(r, a, b)
	return a + (b - a) * r()
end

-- profils demandés : explorateur, base, occasionnel (tous gratuits, sans Robux)
local PROFILS = {
	prudent = function(r)
		local st = table.clone(S.prudent) -- achète tout ce qui est rentable avant de renaître
		return st, { skill = between(r, 0.88, 1.05), fixe = between(r, 7, 15) }
	end,
	base = function(r)
		local st = table.clone(S.actif)
		return st, { skill = between(r, 0.88, 1.08), fixe = between(r, 6, 14) }
	end,
	explorateur = function(r)
		local st = table.clone(S.actif)
		st.curiosite = between(r, 0.08, 0.16) -- goût pour les biomes lointains
		st.minSucc = between(r, 0.35, 0.5) -- accepte plus de risque
		return st, { skill = between(r, 0.95, 1.12), fixe = between(r, 5, 10) }
	end,
	occasionnel = function(r)
		local st = table.clone(S.occasionnel)
		st.session = { playHours = between(r, 0.75, 2) } -- 45 min à 2 h par jour, puis hors ligne
		st.minSucc = between(r, 0.55, 0.7) -- prudent
		return st, { skill = between(r, 0.85, 1.02), fixe = between(r, 8, 18) }
	end,
}

local nom = process.args[1] or "base"
local S0 = tonumber(process.args[2]) or 1
local S1 = tonumber(process.args[3]) or 100
local only = process.args[4]
local N = S1 - S0 + 1
local mk = assert(PROFILS[nom], "profil inconnu : " .. nom)

local function pct(v, p)
	local s = table.clone(v)
	table.sort(s)
	if #s == 0 then
		return 0
	end
	local i = math.clamp(math.floor(p * (#s - 1) + 1.5), 1, #s)
	return s[i]
end

local FIELDS = {
	"earned",
	"incomePerMin",
	"dragons",
	"upgrades",
	"speed",
	"strength",
	"lizards",
	"slots",
	"biome",
	"biomeVole",
	"rebirths",
	"vols",
	"captures",
	"goalMinutes",
	"stagCount",
	"stagMax",
	"colComplete",
	"fusions",
	"mutations",
	"sansRbMax",
	"sansRbMax12",
	"sigMax",
	"sigTotal",
	"sigCount",
}

for _, C in CONFIGS do
	if only == C.id then
		if C.gc then
			C.gc()
		end
		local t0 = os.clock()
		local per = {} -- [point][field] = { valeurs }
		local goals = {} -- [point][nom] = nombre
		local seedsCsv = {
			"config,profil,graine,habilete,point,biome,biome_vole,renaissances,dragons,gagne,stagnation_max_min,revenu_min,emplacements,ameliorations,objectif,objectif_min,nb_stagnations",
		}
		local stagCsv = { "config,profil,graine,debut_h,minutes,stade,objectif" }
		for i = 1, #POINTS do
			per[i], goals[i] = {}, {}
			for _, f in FIELDS do
				per[i][f] = {}
			end
		end
		for seed = S0, S1 do
			local r = lcg(seed * 31 + #nom)
			local strat, hz = mk(r)
			local o = {
				seed = seed,
				strategy = strat,
				eggModel = "v10",
				unified = true,
				chaseRule = C.rule,
				skill = hz.skill,
				calib = { fixe = hz.fixe },
				cost = ECO[C.eco],
				maxHours = 5000,
				targetRebirths = 99,
				maxPlayHours = 50,
				snapshots = POINTS,
			}
			for k, v in C.extra or {} do
				o[k] = v
			end
			local x = Sim.run(o)
			for _, g in x.stagLog or {} do
				table.insert(
					stagCsv,
					string.format(
						"%s,%s,%d,%.2f,%.1f,%d,%s",
						C.id,
						nom,
						seed,
						g.startH,
						g.minutes,
						g.rebirths,
						'"' .. string.gsub(tostring(g.goal), '"', "") .. '"'
					)
				)
			end
			for i, s in x.snapshots do
				for _, f in FIELDS do
					table.insert(per[i][f], s[f])
				end
				-- l'objectif est résumé par sa famille (« emplacement 7 » -> « emplacement »)
				local g = string.gsub(s.goal, "%s*[×]?%d+$", "")
				g = string.gsub(g, " %d+$", "")
				goals[i][g] = (goals[i][g] or 0) + 1
				table.insert(
					seedsCsv,
					string.format(
						"%s,%s,%d,%.3f,%s,%d,%d,%d,%d,%.4g,%.1f,%.4g,%d,%d,%s,%.1f,%d",
						C.id,
						nom,
						seed,
						hz.skill,
						LIB[i],
						s.biome,
						s.biomeVole,
						s.rebirths,
						s.dragons,
						s.earned,
						s.stagMax / 60,
						s.incomePerMin,
						s.slots,
						s.upgrades,
						'"' .. tostring(s.goal) .. '"',
						s.goalMinutes or 0,
						s.stagCount or 0
					)
				)
			end
		end
		local head = { "config,profil,graines,temps_de_jeu" }
		for _, f in FIELDS do
			table.insert(head, f .. "_p10," .. f .. "_med," .. f .. "_p90")
		end
		table.insert(head, "objectif_le_plus_frequent,part_objectif")
		local lines = { table.concat(head, ",") }
		for i = 1, #POINTS do
			local row = { C.id, nom, tostring(N), LIB[i] }
			for _, f in FIELDS do
				local v = per[i][f]
				table.insert(row, string.format("%.4g,%.4g,%.4g", pct(v, 0.1), pct(v, 0.5), pct(v, 0.9)))
			end
			local bestG, bestN = "-", 0
			for g, n in goals[i] do
				if n > bestN then
					bestG, bestN = g, n
				end
			end
			table.insert(row, '"' .. bestG .. '"')
			table.insert(row, string.format("%.0f%%", 100 * bestN / N))
			table.insert(lines, table.concat(row, ","))
		end
		fs.writeFile(`{OUT}/{C.id}_{nom}_{S0}_resume.csv`, table.concat(lines, "\n") .. "\n")
		fs.writeFile(`{OUT}/{C.id}_{nom}_{S0}.csv`, table.concat(seedsCsv, "\n") .. "\n")
		fs.writeFile(`{OUT}/stag_{C.id}_{nom}_{S0}.csv`, table.concat(stagCsv, "\n") .. "\n")
		print(string.format("%s %s : %d graines en %.0f s", C.id, nom, N, os.clock() - t0))
	end
end
