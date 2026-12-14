-- Refonte V2, phase 1 : tableau des prix et revenus (SIMULATION, pas un test réel).
-- Pour le profil de base (habileté 0,98, 10 s de recherche), 5 graines : chaque achat et chaque Renaissance avec
-- son coût, le temps de JEU où il arrive (médiane) et le nombre de minutes de revenu qu'il représente.
-- Usage : lune run tools/prix_phase1.luau [regle=porte] [facteur=1.2]
local Sim = require("../tests/progression_sim")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local fs = require("@lune/fs")
local process = require("@lune/process")
GC.Balance.Active = "F4"

local rule = process.args[1] or "porte"
local factor = tonumber(process.args[2]) or 1.2
local N = 5
local rows = {} -- [nom] = { played = {}, cost = {}, minutes = {} }
local order = {}
for seed = 1, N do
	local trace = { events = {}, samples = {} }
	Sim.run({
		seed = seed,
		strategy = table.clone(Sim.STRATEGIES.actif),
		eggModel = "v10",
		unified = true,
		chaseRule = rule,
		chaseFactor = factor,
		skill = 0.98,
		calib = { fixe = 10 },
		cost = { base = 25000, growth = 7, minGrowth = 1.15, decay = 0.76 },
		maxHours = 5000,
		targetRebirths = 99,
		maxPlayHours = 50,
		snapshots = { 180000 },
		trace = trace,
	})
	local seen = {}
	for _, e in trace.events do
		if (e.kind == "achat" or e.kind == "renaissance") and not seen[e.name] then
			seen[e.name] = true
			local r = rows[e.name]
			if not r then
				r = { played = {}, cost = {}, minutes = {}, kind = e.kind }
				rows[e.name] = r
				table.insert(order, e.name)
			end
			table.insert(r.played, e.played or e.t)
			table.insert(r.cost, e.cost)
			table.insert(r.minutes, if (e.incomePerMin or 0) > 0 then e.cost / e.incomePerMin else 0)
		end
	end
end
local function med(v)
	local s = table.clone(v)
	table.sort(s)
	return s[math.floor((#s + 1) / 2)]
end
table.sort(order, function(a, b)
	return med(rows[a].played) < med(rows[b].played)
end)
local out = { "type,nom,parties,temps_de_jeu_median_min,cout_median,minutes_de_revenu_median" }
for _, n in order do
	local r = rows[n]
	table.insert(
		out,
		string.format("%s,%s,%d,%.1f,%.4g,%.1f", r.kind, n, #r.played, med(r.played) / 60, med(r.cost), med(r.minutes))
	)
end
local path =
	`CAPTURES/refonte_v2_phase1/simulations/prix_{rule}{(rule == "porte" and factor == 1.2) and "12" or ""}_E0_base.csv`
fs.writeFile(path, table.concat(out, "\n") .. "\n")
print(path, #order, "lignes")
