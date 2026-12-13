--!nocheck
-- CQ V10 : F4 sur 100 graines (SIMULATION UNIQUEMENT, le jeu n'est pas modifié). Règle d'achat actuelle (« fixe »).
-- lune run tools/decisions_f4_v10 [graines]   → REFERENCES/maquettes_phase9/v3_simulations/decisions_f4_v10.json
-- Accès au biome b = jalon « acces_b » (vitesse de portage suffisante). Non atteint = absent des temps.
local Sim = require("../tests/progression_sim")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local process = require("@lune/process")
GC.Balance.Active = "F4"

local N = tonumber(process.args[1]) or 100
local function pct(s, p)
	if #s == 0 then
		return nil
	end
	local i = math.clamp(math.floor(p * (#s - 1) + 0.5) + 1, 1, #s)
	return s[i]
end
local function stats(v)
	local s = table.clone(v)
	table.sort(s)
	local n = #s
	if n == 0 then
		return { n = 0 }
	end
	local mean = 0
	for _, x in s do
		mean += x
	end
	mean /= n
	local var = 0
	for _, x in s do
		var += (x - mean) ^ 2
	end
	return {
		n = n,
		moyenne = mean,
		mediane = pct(s, 0.5),
		min = s[1],
		max = s[n],
		p10 = pct(s, 0.1),
		p90 = pct(s, 0.9),
		ecart = math.sqrt(var / n),
	}
end

local CASES = {
	{ key = "actif_R10_30h", strat = "actif", R = 10, H = 30 },
	{ key = "occasionnel_60h", strat = "occasionnel", R = 50, H = 60 },
	{ key = "soir_60h", strat = "soir", R = 50, H = 60 },
	{ key = "prudent_60h", strat = "prudent", R = 50, H = 60 },
}
local out = { graines = N, profils = {} }
for _, c in CASES do
	local row = { biome = {}, rebirths = {}, achats = {}, renaissances = {}, acces = {}, atteint = {}, niveaux = {} }
	local brut = { biome = {}, rebirths = {}, achats = {}, renaissances = {}, acces = {}, force = {}, vitesse = {} }
	for b = 1, 12 do
		brut.acces[b], row.atteint[b] = {}, 0
	end
	for seed = 1, N do
		local r = Sim.run({ seed = seed, strategy = Sim.STRATEGIES[c.strat], targetRebirths = c.R, maxHours = c.H })
		table.insert(brut.biome, r.biome)
		table.insert(brut.rebirths, r.rebirths)
		table.insert(brut.achats, r.spentBuy)
		table.insert(brut.renaissances, r.spentRebirth)
		table.insert(brut.force, r.upgrades.Strength or 0)
		table.insert(brut.vitesse, r.upgrades.Speed or 0)
		for b = 1, 12 do
			local t = r.milestones["acces_" .. b]
			if t then
				table.insert(brut.acces[b], t / 3600)
				row.atteint[b] += 1
			end
		end
	end
	for _, k in { "biome", "rebirths", "achats", "renaissances", "force", "vitesse" } do
		row[k] = stats(brut[k])
	end
	-- répartition du biome final : explique l'écart min/max
	row.repartition = {}
	for _, b in brut.biome do
		row.repartition[tostring(b)] = (row.repartition[tostring(b)] or 0) + 1
	end
	-- lien force/vitesse ↔ biome final : moyenne des niveaux par biome final
	for b, _ in row.repartition do
		local f, v, n = 0, 0, 0
		for i, x in brut.biome do
			if tostring(x) == b then
				f += brut.force[i]
				v += brut.vitesse[i]
				n += 1
			end
		end
		row.niveaux[b] = { force = f / n, vitesse = v / n, graines = n }
	end
	for b = 1, 12 do
		row.acces[b] = stats(brut.acces[b])
		row.atteint[b] = 100 * row.atteint[b] / N
	end
	out.profils[c.key] = row
	print(
		string.format(
			"%-16s biome méd %d moy %.2f [P10 %d, P90 %d, min %d, max %d] | R méd %d | B8 %d %% B10 %d %% B12 %d %%",
			c.key,
			row.biome.mediane,
			row.biome.moyenne,
			row.biome.p10,
			row.biome.p90,
			row.biome.min,
			row.biome.max,
			row.rebirths.mediane,
			row.atteint[8],
			row.atteint[10],
			row.atteint[12]
		)
	)
end
fs.writeFile("REFERENCES/maquettes_phase9/v3_simulations/decisions_f4_v10.json", serde.encode("json", out, true))
