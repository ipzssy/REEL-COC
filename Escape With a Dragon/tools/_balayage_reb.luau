local Sim = require("../tests/progression_sim")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
GC.Balance.Active = "F4"
local SN = { 1800, 3600, 7200, 18000, 36000, 90000, 180000 }
print("minGrowth,decay,growth | reb@30m,1h,2h,5h,10h,25h,50h | biome@1h,5h,10h | stagMax")
for _, c in { { 1.15, 0.76, 7 }, { 1.35, 0.8, 7 }, { 1.6, 0.85, 7 }, { 2.0, 0.85, 7 }, { 2.5, 0.9, 7 } } do
	local x = Sim.run({ seed = 1, strategy = Sim.STRATEGIES.actif, eggModel = "v10", unified = true, chaseRule = "porte", chaseFactor = 1.2, maxHours = 2000, targetRebirths = 99, maxPlayHours = 50, snapshots = SN,
		cost = { base = 25000, growth = c[3], minGrowth = c[1], decay = c[2] } })
	local r, b = {}, {}
	for _, s in x.snapshots do table.insert(r, s.rebirths) end
	local S = x.snapshots
	print(string.format("%.2f,%.2f,%d | %s | %d,%d,%d | %.0f", c[1], c[2], c[3], table.concat(r, ","), S[2].biome, S[4].biome, S[5].biome, S[7].stagMax / 60))
end
