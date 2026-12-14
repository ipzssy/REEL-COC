local Sim = require("../tests/progression_sim")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
GC.Balance.Active = "F4"
local SN = { 60, 300, 900, 1800, 3600, 7200, 18000, 36000, 90000, 180000 }
local V = {
	{ "actuelle", {} }, { "degressif", {} },
	{ "porte", { chaseFactor = 1.05 } }, { "porte", { chaseFactor = 1.1 } }, { "porte", { chaseFactor = 1.2 } },
	{ "endurance", { enduranceSeconds = 15 } }, { "endurance", { enduranceSeconds = 25 } }, { "endurance", { enduranceSeconds = 40 } },
}
print("regle,param,acces@1m,5m,15m,30m,1h,2h,5h,10h,25h,50h | reb@1h,5h,10h,50h | vitesse@10h | stagMax(min)")
for _, v in V do
	local o = { seed = 1, strategy = Sim.STRATEGIES.actif, eggModel = "v10", unified = true, chaseRule = v[1], maxHours = 2000, targetRebirths = 99, maxPlayHours = 50, snapshots = SN }
	for k, x in v[2] do o[k] = x end
	local x = Sim.run(o)
	local a, r = {}, {}
	for _, s in x.snapshots do table.insert(a, s.biome .. "/" .. s.biomeVole) end
	local S = x.snapshots
	print(string.format("%s,%s,%s | %d,%d,%d,%d | %d | %.0f", v[1], tostring(v[2].chaseFactor or v[2].enduranceSeconds or "-"), table.concat(a, ","), S[5].rebirths, S[7].rebirths, S[8].rebirths, S[10].rebirths, S[8].speed, S[10].stagMax / 60))
end
