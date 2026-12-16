-- PRÉPARATION Rebirth/vortex (2026-12-16) : vérifie que les bonus PROPOSÉS des 12 stades restent cohérents avec F4.
-- SIMULATION SEULEMENT : n'écrit rien dans le jeu, ne modifie pas GameConfig (valeurs changées en mémoire uniquement).
-- Usage (depuis la racine du dépôt) :
--   lune run PREPARATION/REBIRTH_VORTEX/sim_bonus_stades.luau [graine_debut] [graine_fin] [heures_de_jeu]
-- Sortie : PREPARATION/REBIRTH_VORTEX/resultats_sim_bonus.json + résumé texte à l'écran.
local Sim = require("../../tests/progression_sim")
local GC = require("../../src/ReplicatedStorage/Shared/Config/GameConfig")
local fs = require("@lune/fs")
local process = require("@lune/process")
local serde = require("@lune/serde")
GC.Balance.Active = "F4" -- économie active du jeu

local S0 = tonumber(process.args[1]) or 1
local S1 = tonumber(process.args[2]) or 12
local HEURES = tonumber(process.args[3]) or 50

-- Coût des Renaissances = valeurs ACTUELLES du jeu (GameConfig.Rebirth), inchangées
local COUT = {
	base = GC.Rebirth.BaseCost,
	growth = GC.Rebirth.CostGrowth,
	minGrowth = GC.Rebirth.MinCostGrowth,
	decay = GC.Rebirth.CostGrowthDecay,
}

-- Bonus de stade PROPOSÉS (README §2) : couveuses +1 aux stades 4 et 8, lézards actifs +1 aux stades 3, 6, 9,
-- vitesse de vol +1 % aux stades 5 et 10 (= « bonus réduits » de la variante C, déjà dans le simulateur).
-- Les autres récompenses de stade (titres, emblèmes, décor, effets du vortex) n'ont AUCUN effet économique.
local BONUS = { incub = { 4, 8 }, liz = { 3, 6, 9 }, vol = { 5, 10 }, volPct = 0.01 }
-- Référence « trop fort » : bonus pleins de la variante B (déjà rejetée), pour situer la proposition.
local BONUS_PLEIN = { incub = { 3, 6, 9 }, liz = { 2, 5, 8, 11 }, vol = { 4, 7, 10 }, volPct = 0.02 }

local CONFIGS = {
	{ id = "F4_actuel", extra = {} },
	{ id = "F4_bonus_proposes", extra = { rbBonus = BONUS } },
	{ id = "F4_bonus_proposes_porte_biome", extra = { rbBonus = BONUS, biomeGate = true } },
	{ id = "F4_bonus_pleins_reference", extra = { rbBonus = BONUS_PLEIN } },
}
local PROFILS = { "actif", "occasionnel" }

local function mediane(v: { number }): number?
	if #v == 0 then
		return nil
	end
	local s = table.clone(v)
	table.sort(s)
	local n = #s
	if n % 2 == 1 then
		return s[(n + 1) // 2]
	end
	return (s[n // 2] + s[n // 2 + 1]) / 2
end

local out = { graines = { S0, S1 }, heures_de_jeu = HEURES, cout = COUT, resultats = {} }
for _, prof in PROFILS do
	for _, C in CONFIGS do
		local tR: { [number]: { number } } = {} -- tR[k] = temps (h, calendaire) de la k-ième Renaissance
		local atteint: { [number]: number } = {}
		for k = 1, 13 do
			tR[k], atteint[k] = {}, 0
		end
		local biomes = {}
		for seed = S0, S1 do
			local o = {
				seed = seed,
				strategy = Sim.STRATEGIES[prof],
				eggModel = "v10",
				unified = true,
				chaseRule = "porte",
				chaseFactor = 1.2,
				cost = COUT,
				maxHours = 5000,
				targetRebirths = 13,
				maxPlayHours = HEURES,
			}
			for k, v in C.extra do
				o[k] = v
			end
			local x = Sim.run(o)
			for k = 1, 13 do
				local t = x.rebirthTimes[k]
				if t then
					table.insert(tR[k], t / 3600)
					atteint[k] += 1
				end
			end
			table.insert(biomes, x.biome)
		end
		local ligne = { profil = prof, config = C.id, mediane_h = {}, parties_ayant_atteint = {}, biome_final_med = mediane(biomes) }
		for k = 1, 13 do
			ligne.mediane_h[k] = mediane(tR[k]) or -1
			ligne.parties_ayant_atteint[k] = atteint[k]
		end
		table.insert(out.resultats, ligne)
		local txt = {}
		for k = 1, 13 do
			local m = ligne.mediane_h[k]
			table.insert(txt, if m >= 0 then string.format("%.1f", m) else "—")
		end
		print(string.format("%-12s %-32s R1..R13 (h, médiane) : %s | biome final méd %s", prof, C.id, table.concat(txt, " "), tostring(ligne.biome_final_med)))
	end
end
fs.writeFile("PREPARATION/REBIRTH_VORTEX/resultats_sim_bonus.json", serde.encode("json", out, true))
print("Écrit : PREPARATION/REBIRTH_VORTEX/resultats_sim_bonus.json")
