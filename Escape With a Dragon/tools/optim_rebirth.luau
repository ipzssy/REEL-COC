--!nocheck
-- Comparaison de réglages des Renaissances : lune run tools/optim_rebirth <growth> <decay> <min> <base> [slotsBase] [slotsPer]
-- Affiche l'écart médian (h) avant chaque Renaissance et le pire saut d'un palier au suivant, sur 6 graines.
local Sim = require("../tests/progression_sim")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local a = require("@lune/process").args
local function n(i, d)
	return tonumber(a[i]) or d
end
GC.Rebirth.RequiredSlotsBase = n(5, GC.Rebirth.RequiredSlotsBase)
GC.Rebirth.RequiredSlotsPerRebirth = n(6, GC.Rebirth.RequiredSlotsPerRebirth)
local cost = { growth = n(1, 10), decay = n(2, 0.72), minGrowth = n(3, 1.15), base = n(4, 15000) }
local gaps, worst, ends = {}, {}, {}
for _, seed in { 7, 3, 11, 29, 41, 57 } do
	local r = Sim.run({ seed = seed, strategy = Sim.STRATEGIES.actif, maxHours = 45, targetRebirths = 12, cost = cost })
	local w, at = 0, 0
	for i, g in r.gaps do
		gaps[i] = gaps[i] or {}
		table.insert(gaps[i], g / 3600)
		if i > 1 and g / r.gaps[i - 1] > w then
			w, at = g / r.gaps[i - 1], i
		end
	end
	table.insert(worst, string.format("%.2f(R%d)", w, at))
	table.insert(ends, string.format("%.0f", (r.rebirthTimes[#r.rebirthTimes] or 0) / 3600))
end
local med = {}
for i, l in gaps do
	table.sort(l)
	med[i] = string.format("%.2f", l[(#l + 1) // 2])
end
print(
	table.concat(a, " "),
	"| médianes",
	table.concat(med, " "),
	"| pire",
	table.concat(worst, " "),
	"| fin h",
	table.concat(ends, " ")
)
