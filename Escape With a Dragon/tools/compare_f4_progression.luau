--!nocheck
-- CQ V5 : temps de progression (simulation économique, modèle simplifié de portage) Ancien vs F4, par stratégie.
-- lune run tools/compare_f4_progression [heures]
local Sim = require("../tests/progression_sim")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local process = require("@lune/process")
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local H = tonumber(process.args[1]) or 120
local STRATS = { "soir", "occasionnel", "prudent", "actif", "explorateur", "equipe" }
local out = {}
for _, bal in { "Ancien", "F4" } do
	GC.Balance.Active = bal
	out[bal] = {}
	for _, key in STRATS do
		local r = Sim.run({ seed = 7, strategy = Sim.STRATEGIES[key], maxHours = H, targetRebirths = 50 })
		local m = r.milestones
		local row = { name = Sim.STRATEGIES[key].name, biome = r.biome, biomes = {}, levels = {} }
		for b = 1, 12 do
			row.biomes["B" .. b] = m["biome_" .. b] and m["biome_" .. b] / 3600 or nil
			local n = m["niveaux_b" .. b]
			row.levels["B" .. b] = n and { vitesse = n.speed, force = n.strength } or nil
		end
		out[bal][key] = row
		local s = {}
		for b = 2, 12, 2 do
			local v = row.biomes["B" .. b]
			table.insert(s, string.format("B%d %s", b, v and string.format("%.1f h", v) or "—"))
		end
		print(string.format("%-6s %-12s biome final %2d | %s", bal, key, r.biome, table.concat(s, " · ")))
	end
end
fs.writeFile("REFERENCES/maquettes_phase9/v3_simulations/progression_F4.json", serde.encode("json", out, true))
