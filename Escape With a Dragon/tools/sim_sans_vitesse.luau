--!nocheck
-- V318 (2026-12-19) : effet du retrait de l'achat de Vitesse sur la progression des biomes.
-- lune run tools/sim_sans_vitesse  -> médiane du biome atteint (8 graines, 10 Renaissances, 30 h) et heures des biomes.
local Sim = require("../tests/progression_sim")
local biomes, h8, h12 = {}, {}, {}
for seed = 1, 8 do
	local r = Sim.run({
		seed = seed,
		strategy = Sim.STRATEGIES.actif,
		targetRebirths = 10,
		maxHours = 30,
		biomeHorizon = 600,
	})
	table.insert(biomes, r.biome)
	table.insert(h8, r.milestones.biome_8 and r.milestones.biome_8 / 3600 or 99)
end
table.sort(biomes)
table.sort(h8)
local long = Sim.run({ seed = 7, strategy = Sim.STRATEGIES.actif, targetRebirths = 50, maxHours = 120 })
print(
	string.format(
		"biome 30 h : médiane %.1f (min %d, max %d) ; biome 8 médiane %.1f h",
		(biomes[4] + biomes[5]) / 2,
		biomes[1],
		biomes[8],
		(h8[4] + h8[5]) / 2
	)
)
print(
	string.format(
		"120 h : biome %d ; biome 12 à %s",
		long.biome,
		long.milestones.biome_12 and string.format("%.1f h", long.milestones.biome_12 / 3600) or "jamais"
	)
)
