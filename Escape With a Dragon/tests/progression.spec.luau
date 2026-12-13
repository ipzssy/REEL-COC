--!nocheck
-- Phase 6 (simulation v2) : la courbe d'un joueur gratuit reste dans les cibles (simulation déterministe).
local Sim = require("./progression_sim")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
return function(T)
	local r = Sim.run({ seed = 7, strategy = Sim.STRATEGIES.actif, targetRebirths = 10, maxHours = 30 })
	local m, rt = r.milestones, r.rebirthTimes
	T.ok(m.achat_1 and m.achat_1 < 3 * 60, "premier achat en moins de 3 min")
	T.ok(m["5_emplacements"] and m["5_emplacements"] < 30 * 60, "5 emplacements en moins de 30 min")
	T.ok(rt[1] and rt[1] >= 15 * 60 and rt[1] <= 60 * 60, "1re Renaissance entre 15 et 60 min")
	T.eq(#rt, 10, "10 Renaissances sans achat payant en moins de 30 h de jeu actif")
	-- Palier : médiane sur 8 graines (phase 7 : une graine seule dépend trop de la chance d'une mutation précoce,
	-- qui raccourcit l'écart R1→R2 et gonfle le rapport suivant ; voir ECONOMY.md).
	local jumps = {}
	for seed = 1, 8 do
		local rs = Sim.run({ seed = seed, strategy = Sim.STRATEGIES.actif, targetRebirths = 10, maxHours = 30 })
		table.insert(jumps, rs.maxJump)
	end
	table.sort(jumps)
	local median = (jumps[4] + jumps[5]) / 2
	T.ok(median <= 2.5, string.format("aucun palier brutal (médiane du pire écart x%.2f sur 8 graines)", median))
	T.ok(jumps[8] <= 4, string.format("même la graine la moins chanceuse reste sous x4 (x%.2f)", jumps[8]))
	T.ok(r.gaps[10] > r.gaps[2], "la 10e Renaissance demande plus de temps que la 2e")
	-- CQ V5 (F4 expérimental) : avec l'ancien réglage, biome 8 au bout de 10 Renaissances ; avec F4, biome 7 (le
	-- biome 8 s'ouvre à 14,8 h au lieu de 8,1 h, le biome 12 à 41,8 h au lieu de 51,5 h : tools/compare_f4_progression).
	-- Écart signalé à l'utilisateur ; l'exigence reste : chaque biome est atteignable sans achat.
	local mini = if GC.Balance.Active == "F4" then 7 else 8
	T.ok(r.biome >= mini, "le joueur atteint au moins le biome " .. mini .. " en jouant (biome " .. r.biome .. ")")
	local long = Sim.run({ seed = 7, strategy = Sim.STRATEGIES.actif, targetRebirths = 50, maxHours = 120 })
	T.eq(long.biome, 12, "les 12 biomes sont atteints sans achat (jeu actif, 120 h simulées)")
	T.ok(m.mutation_Or ~= nil, "les mutations naturelles apparaissent")
end
