--!nocheck
-- Rapport de progression (phase 6, simulation v2) : lune run tools/sim_progression <strategie> <graine> [heures] [renaissances]
-- Stratégies : actif, prudent, explorateur, amis, occasionnel, soir, sansIndex (voir tests/progression_sim.luau).
local Sim = require("../tests/progression_sim")
local E = require("../src/ReplicatedStorage/Shared/Logic/Economy")
local process = require("@lune/process")
local stdio = require("@lune/stdio")
local a = process.args
local key = a[1] or "actif"
local r = Sim.run({
	seed = tonumber(a[2]) or 7,
	strategy = Sim.STRATEGIES[key],
	maxHours = tonumber(a[3]) or 300,
	targetRebirths = tonumber(a[4]) or 50,
})
local function h(t)
	return if t then string.format("%.1f h", t / 3600) else "—"
end
local m = r.milestones
local out = {
	string.format("STRATÉGIE %s (graine %s) : %s", key, a[2] or "7", Sim.STRATEGIES[key].name),
	string.format(
		"1er achat %s · 5 emplacements %s · 2e lézard actif %s",
		h(m.achat_1),
		h(m["5_emplacements"]),
		h(m["lézard actif"])
	),
	string.format(
		"Biomes : 4 %s · 6 %s · 8 %s · 10 %s · 12 %s",
		h(m.biome_4),
		h(m.biome_6),
		h(m.biome_8),
		h(m.biome_10),
		h(m.biome_12)
	),
	string.format(
		"Mutations : Or %s · Diamant %s · Arc-en-ciel %s · Radioactif %s",
		h(m.mutation_Or),
		h(m.mutation_Diamant),
		h(m.mutation_ArcEnCiel),
		h(m.mutation_Radioactif)
	),
}
local rs = {}
for _, i in { 1, 2, 3, 5, 10, 15, 20, 25, 30, 40, 50 } do
	table.insert(rs, string.format("R%d %s", i, h(r.rebirthTimes[i])))
end
table.insert(out, "Renaissances : " .. table.concat(rs, " · "))
local gs = {}
for i, g in r.gaps do
	table.insert(gs, string.format("%.1f", g / 3600))
end
table.insert(out, "Écarts (h) : " .. table.concat(gs, " "))
table.insert(
	out,
	string.format(
		"Saut max x%.2f (R%d) · fin %s · biome %d · %d espèces · Index %d catég. (x%.2f) · revenu %s pièces/min · hors ligne %s",
		r.maxJump,
		r.maxJumpAt,
		h(r.endTime),
		r.biome,
		r.indexCount,
		r.indexCategoriesDone,
		r.indexMoneyMult,
		E.format(r.incomePerMin),
		E.format(r.offlineEarned)
	)
)
stdio.write(table.concat(out, "\n") .. "\n")
