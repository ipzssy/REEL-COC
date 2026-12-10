--!nocheck
-- Rapport de la simulation de progression (phase 6) : `lune run tools/sim_progression`
local Sim = require("../tests/progression_sim")
local E = require("../src/ReplicatedStorage/Shared/Logic/Economy")
for _, seed in { 7, 21, 99 } do
	local r = Sim.run({ seed = seed, targetRebirths = 6, maxHours = 60 })
	print(string.format("== graine %d ==", seed))
	local m = r.milestones
	local function at(k)
		return if m[k] then string.format("%.1f min", m[k] / 60) else "—"
	end
	print("1er achat", at("achat_1"), "| 5 emplacements", at("5_emplacements"), "| 2e lézard actif", at("lézard actif"))
	for b = 1, 12 do
		if m["biome_" .. b] then
			print(string.format("  biome %d atteint à %s", b, at("biome_" .. b)))
		end
	end
	local prev = 0
	for i, tt in r.rebirthTimes do
		print(string.format("  Renaissance %d : %.1f h (+%.1f h)", i, tt / 3600, (tt - prev) / 3600))
		prev = tt
	end
	print(string.format("fin %.1f h | revenu %s/min | %d dragons | biome max %d", r.endTime / 3600, E.format(r.incomePerMin), r.dragons, r.biome))
	if seed == 7 then
		for i = 1, math.min(#r.log, 60) do
			print(r.log[i])
		end
	end
end
