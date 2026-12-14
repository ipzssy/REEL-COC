-- Refonte V2, phase 1 : simulations comparées (SIMULATIONS, pas des tests réels).
-- Simulateur unifié (tests/progression_sim.luau, opts.unified) : UNE seule règle d'accès aux biomes, la même poursuite
-- que les vols ; hasard par joueur (habileté, temps de recherche, durée des sessions).
-- Usage : lune run tools/analyse_phase1.luau <profil> [graines=15] [config=toutes]
-- Écrit CAPTURES/refonte_v2_phase1/simulations/<config>_<profil>.csv (une ligne par temps de jeu) et _graines.csv.
local Sim = require("../tests/progression_sim")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local fs = require("@lune/fs")
local process = require("@lune/process")
GC.Balance.Active = "F4"

local S = Sim.STRATEGIES
local OUT = "CAPTURES/refonte_v2_phase1/simulations"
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
-- configurations : règle de poursuite × économie
local CONFIGS = {
	{ id = "actuelle_E0", rule = "actuelle", eco = "E0" },
	{ id = "porte12_E0", rule = "porte", extra = { chaseFactor = 1.2 }, eco = "E0" },
	{ id = "endurance40_E0", rule = "endurance", extra = { enduranceSeconds = 40 }, eco = "E0" },
	{ id = "degressif_E0", rule = "degressif", eco = "E0" },
	{ id = "porte12_E1", rule = "porte", extra = { chaseFactor = 1.2 }, eco = "E1" },
	{ id = "porte12_E2", rule = "porte", extra = { chaseFactor = 1.2 }, eco = "E2" },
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
local N = tonumber(process.args[2]) or 15
local only = process.args[3]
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
}

for _, C in CONFIGS do
	if not only or only == C.id then
		local t0 = os.clock()
		local per = {} -- [point][field] = { valeurs }
		local goals = {} -- [point][nom] = nombre
		local seedsCsv =
			{ "config,profil,graine,habilete,point,biome,biome_vole,renaissances,dragons,gagne,stagnation_max_min" }
		for i = 1, #POINTS do
			per[i], goals[i] = {}, {}
			for _, f in FIELDS do
				per[i][f] = {}
			end
		end
		for seed = 1, N do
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
						"%s,%s,%d,%.3f,%s,%d,%d,%d,%d,%.4g,%.1f",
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
						s.stagMax / 60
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
		fs.writeFile(`{OUT}/{C.id}_{nom}.csv`, table.concat(lines, "\n") .. "\n")
		fs.writeFile(`{OUT}/{C.id}_{nom}_graines.csv`, table.concat(seedsCsv, "\n") .. "\n")
		print(string.format("%s %s : %d graines en %.0f s", C.id, nom, N, os.clock() - t0))
	end
end
