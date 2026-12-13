-- CQ V10 lot 2 : analyse F4 SANS changer les prix. Usage : lune run tools/analyse_f4_lot2.luau [graines=20]
-- Compare les stratégies à TEMPS DE JEU ÉGAL (le temps réel inclut les absences des profils occasionnels),
-- avec/sans Renaissance, avec/sans achats de force et vitesse, explorateurs. Écrit CAPTURES/cq_v10_lot2/mesures/.
local Sim = require("../tests/progression_sim")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local fs = require("@lune/fs")
local process = require("@lune/process")
GC.Balance.Active = "F4"
local N = tonumber(process.args[1]) or 20

local function med(v)
	local s = table.clone(v)
	table.sort(s)
	return s[math.max(1, math.floor((#s + 1) / 2))], s[1], s[#s]
end

-- temps de jeu effectif : 24 h/jour pour les actifs (simulation continue), 2 h ou 1 h par jour sinon
local CASES = {
	{ key = "actif_30hJeu", strat = "actif", R = 50, H = 30, jeu = 30 },
	{ key = "actif_sansRenaissance_30hJeu", strat = "actif", R = 0, H = 30, jeu = 30 },
	{ key = "actif_sansForceVitesse_30hJeu", strat = "actif", R = 50, H = 30, jeu = 30, noTrain = true },
	{ key = "prudent_30hJeu", strat = "prudent", R = 50, H = 30, jeu = 30 },
	{ key = "explorateur_30hJeu", strat = "explorateur", R = 50, H = 30, jeu = 30 },
	{ key = "equipe_30hJeu", strat = "equipe", R = 50, H = 30, jeu = 30 },
	{ key = "occasionnel_60hReel_5hJeu", strat = "occasionnel", R = 50, H = 60, jeu = 5 },
	{ key = "occasionnel_15jours_30hJeu", strat = "occasionnel", R = 50, H = 360, jeu = 30 },
	{ key = "occasionnel_30jours_60hJeu", strat = "occasionnel", R = 50, H = 720, jeu = 60 },
	{ key = "soir_30jours_30hJeu", strat = "soir", R = 50, H = 720, jeu = 30 },
	{ key = "soir_60jours_60hJeu", strat = "soir", R = 50, H = 1440, jeu = 60 },
}
local csv = {
	"profil,graines,heures_reelles,heures_de_jeu,biome_med,biome_min,biome_max,renaissances_med,force_med,vitesse_med,pct_b8,pct_b10,pct_b12,acces_b10_med_h_reussis,n_b10",
}
for _, c in CASES do
	local b, r, f, v, a10 = {}, {}, {}, {}, {}
	local n8, n10, n12 = 0, 0, 0
	for seed = 1, N do
		local x = Sim.run({
			seed = seed,
			strategy = Sim.STRATEGIES[c.strat],
			targetRebirths = c.R,
			maxHours = c.H,
			noTrain = c.noTrain,
		})
		table.insert(b, x.biome)
		table.insert(r, x.rebirths)
		table.insert(f, x.upgrades.Strength or 0)
		table.insert(v, x.upgrades.Speed or 0)
		if x.milestones.acces_8 then
			n8 += 1
		end
		if x.milestones.acces_10 then
			n10 += 1
			table.insert(a10, x.milestones.acces_10 / 3600)
		end
		if x.milestones.acces_12 then
			n12 += 1
		end
	end
	local bm, bmin, bmax = med(b)
	local a = if #a10 > 0 then string.format("%.1f", (med(a10))) else ""
	local line = string.format(
		"%s,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%s,%d",
		c.key,
		N,
		c.H,
		c.jeu,
		bm,
		bmin,
		bmax,
		(med(r)),
		(med(f)),
		(med(v)),
		math.floor(100 * n8 / N + 0.5),
		math.floor(100 * n10 / N + 0.5),
		math.floor(100 * n12 / N + 0.5),
		a,
		n10
	)
	print(line)
	table.insert(csv, line)
end
fs.writeDir("CAPTURES/cq_v10_lot2/mesures")
fs.writeFile("CAPTURES/cq_v10_lot2/mesures/f4_strategies.csv", table.concat(csv, "\n") .. "\n")
