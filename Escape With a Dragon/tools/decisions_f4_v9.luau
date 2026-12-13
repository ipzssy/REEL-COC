--!nocheck
-- CQ V9 : contenu chiffré des décisions F4 sur 8 graines (médiane, extrêmes, stabilité). SIMULATION UNIQUEMENT.
-- lune run tools/decisions_f4_v9   (accès = vitesse de portage suffisante, jalon « acces_b »)
-- Décision 1 (méthode) : règle « valeur fixe » (30 min de revenu par biome) contre « valeur réelle » (gain de revenu
-- attendu d'après les raretés des œufs du biome suivant). Le jeu n'est pas modifié.
local Sim = require("../tests/progression_sim")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local fs = require("@lune/fs")
local serde = require("@lune/serde")
GC.Balance.Active = "F4"

local SEEDS = { 1, 2, 3, 4, 5, 6, 7, 8 }
local function stats(v)
	local s = table.clone(v)
	table.sort(s)
	local n = #s
	local med = if n % 2 == 1 then s[(n + 1) / 2] else (s[n / 2] + s[n / 2 + 1]) / 2
	local mean = 0
	for _, x in s do
		mean += x
	end
	mean /= n
	local var = 0
	for _, x in s do
		var += (x - mean) ^ 2
	end
	return { med = med, min = s[1], max = s[n], ecart = math.sqrt(var / n), valeurs = v }
end
local function fmt(st, unit)
	return string.format("méd %.1f%s (min %.1f, max %.1f, écart-type %.2f)", st.med, unit, st.min, st.max, st.ecart)
end

local out = {}
local CASES = {
	{ key = "actif_R10_30h", strat = "actif", R = 10, H = 30 },
	{ key = "occasionnel_60h", strat = "occasionnel", R = 50, H = 60 },
	{ key = "soir_60h", strat = "soir", R = 50, H = 60 },
	{ key = "prudent_60h", strat = "prudent", R = 50, H = 60 },
}
for _, rule in { "fixe", "reel" } do
	out[rule] = {}
	for _, c in CASES do
		local biomes, b8, b10 = {}, {}, {}
		for _, seed in SEEDS do
			local r = Sim.run({
				seed = seed,
				strategy = Sim.STRATEGIES[c.strat],
				targetRebirths = c.R,
				maxHours = c.H,
				biomeRule = rule,
			})
			table.insert(biomes, r.biome)
			local m = r.milestones
			table.insert(b8, m.acces_8 and m.acces_8 / 3600 or c.H + 1)
			table.insert(b10, m.acces_10 and m.acces_10 / 3600 or c.H + 1)
		end
		local row = { biome = stats(biomes), acces8 = stats(b8), acces10 = stats(b10) }
		out[rule][c.key] = row
		print(
			string.format(
				"%-5s %-16s biome final %s | accès B8 %s | accès B10 %s",
				rule,
				c.key,
				fmt(row.biome, ""),
				fmt(row.acces8, " h"),
				fmt(row.acces10, " h")
			)
		)
	end
end
print("(une valeur « heures max + 1 » signifie : biome non atteint dans la durée simulée)")
fs.writeFile("REFERENCES/maquettes_phase9/v3_simulations/decisions_f4_v9.json", serde.encode("json", out, true))
