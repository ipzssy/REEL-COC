--!nocheck
-- Phase 6 : la courbe de progression d'un joueur gratuit reste dans les cibles (simulation déterministe).
local Sim = require("./progression_sim")
return function(T)
	local r = Sim.run({ seed = 7, targetRebirths = 5, maxHours = 30 })
	local m, rt = r.milestones, r.rebirthTimes
	T.ok(m.achat_1 and m.achat_1 < 3 * 60, "premier achat en moins de 3 min")
	T.ok(m["5_emplacements"] and m["5_emplacements"] < 30 * 60, "5 emplacements en moins de 30 min")
	T.eq(#rt, 5, "5 Renaissances atteintes sans achat payant en moins de 30 h")
	T.ok(rt[1] >= 20 * 60 and rt[1] <= 60 * 60, "1re Renaissance entre 20 et 60 min")
	local function gap(i)
		return rt[i] - (rt[i - 1] or 0)
	end
	for i = 3, 5 do
		T.ok(gap(i) > gap(i - 1), "Renaissance " .. i .. " plus longue que la précédente")
	end
	T.ok(r.biome >= 5, "le joueur progresse vers les biomes profonds")
end
