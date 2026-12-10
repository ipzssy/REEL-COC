--!nocheck
-- Phase 6 (simulation v2) : la courbe d'un joueur gratuit reste dans les cibles (simulation déterministe).
local Sim = require("./progression_sim")
return function(T)
	local r = Sim.run({ seed = 7, strategy = Sim.STRATEGIES.actif, targetRebirths = 10, maxHours = 30 })
	local m, rt = r.milestones, r.rebirthTimes
	T.ok(m.achat_1 and m.achat_1 < 3 * 60, "premier achat en moins de 3 min")
	T.ok(m["5_emplacements"] and m["5_emplacements"] < 30 * 60, "5 emplacements en moins de 30 min")
	T.ok(rt[1] and rt[1] >= 15 * 60 and rt[1] <= 60 * 60, "1re Renaissance entre 15 et 60 min")
	T.eq(#rt, 10, "10 Renaissances sans achat payant en moins de 30 h de jeu actif")
	T.ok(r.maxJump <= 2.5, string.format("aucun palier brutal (pire écart x%.2f)", r.maxJump))
	T.ok(r.gaps[10] > r.gaps[2], "la 10e Renaissance demande plus de temps que la 2e")
	T.ok(r.biome >= 8, "le joueur atteint au moins le biome 8 en jouant (biome " .. r.biome .. ")")
	T.ok(m.mutation_Or ~= nil, "les mutations naturelles apparaissent")
end
