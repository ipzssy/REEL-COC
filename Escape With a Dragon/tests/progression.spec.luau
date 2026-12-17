--!nocheck
-- Phase 6 (simulation v2) : la courbe d'un joueur gratuit reste dans les cibles (simulation déterministe).
local Sim = require("./progression_sim")
return function(T)
	local r = Sim.run({ seed = 7, strategy = Sim.STRATEGIES.actif, targetRebirths = 10, maxHours = 30 })
	local m, rt = r.milestones, r.rebirthTimes
	T.ok(m.achat_1 and m.achat_1 < 3 * 60, "premier achat en moins de 3 min")
	-- Bases compactes (2026-12-17) : 4 emplacements après les premières améliorations, 6 = objectif principal
	T.ok(m["emplacement 4"] and m["emplacement 4"] < 20 * 60, "4 emplacements en moins de 20 min")
	T.ok(m["emplacement 6"] and m["emplacement 6"] < 60 * 60, "6 emplacements en moins d'une heure")
	T.ok(rt[1] and rt[1] >= 15 * 60 and rt[1] <= 60 * 60, "1re Renaissance entre 15 et 60 min")
	T.eq(#rt, 10, "10 Renaissances sans achat payant en moins de 30 h de jeu actif")
	-- Palier : médiane sur 8 graines (phase 7 : une graine seule dépend trop de la chance d'une mutation précoce,
	-- qui raccourcit l'écart R1→R2 et gonfle le rapport suivant ; voir ECONOMY.md).
	local jumps, biomes = {}, {}
	for seed = 1, 8 do
		local rs = Sim.run({ seed = seed, strategy = Sim.STRATEGIES.actif, targetRebirths = 10, maxHours = 30 })
		table.insert(jumps, rs.maxJump)
		-- Bases compactes (2026-12-17) : le joueur simulé n'achetait force et vitesse qu'en dehors de l'épargne de la
		-- Renaissance, c'est-à-dire surtout pendant le rachat des 21 emplacements. Avec 8 emplacements ce rachat dure
		-- quelques secondes : il achète aussi la force/vitesse qui ouvre un biome si elle est rentable en 10 min
		-- (biomeHorizon). Mesure (6 graines, ECONOMY.md) : biome 8 à 10,6 h (21 empl.) contre 11,2 h (8 empl.).
		local rb = Sim.run({
			seed = seed,
			strategy = Sim.STRATEGIES.actif,
			targetRebirths = 10,
			maxHours = 30,
			biomeHorizon = 600,
		})
		table.insert(biomes, rb.biome)
	end
	table.sort(jumps)
	local median = (jumps[4] + jumps[5]) / 2
	T.ok(median <= 2.5, string.format("aucun palier brutal (médiane du pire écart x%.2f sur 8 graines)", median))
	T.ok(jumps[8] <= 4, string.format("même la graine la moins chanceuse reste sous x4 (x%.2f)", jumps[8]))
	T.ok(r.gaps[10] > r.gaps[2], "la 10e Renaissance demande plus de temps que la 2e")
	-- Seuil d'origine conservé (biome 8). CQ V9 (méthode validée par l'utilisateur) : jugé sur la MÉDIANE des 8 graines,
	-- comme les paliers ; les extrêmes sont affichés et la graine la moins chanceuse ne doit pas passer sous le biome 7.
	table.sort(biomes)
	local medB = (biomes[4] + biomes[5]) / 2
	T.ok(
		medB >= 8,
		string.format(
			"le joueur atteint au moins le biome 8 en jouant (médiane %.1f sur 8 graines ; extrêmes %d et %d ; graine 7 : %d)",
			medB,
			biomes[1],
			biomes[8],
			r.biome
		)
	)
	T.ok(biomes[1] >= 7, string.format("même la graine la moins chanceuse atteint le biome 7 (biome %d)", biomes[1]))
	local long = Sim.run({ seed = 7, strategy = Sim.STRATEGIES.actif, targetRebirths = 50, maxHours = 120 })
	T.eq(long.biome, 12, "les 12 biomes sont atteints sans achat (jeu actif, 120 h simulées)")
	T.ok(m.mutation_Or ~= nil, "les mutations naturelles apparaissent")
end
