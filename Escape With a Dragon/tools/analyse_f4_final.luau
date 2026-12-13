-- CQ V10 final : simulations F4 avec le modèle d'œufs à 5 tailles (tests/progression_sim.luau, eggModel = "v10").
-- AUCUN prix ni valeur du jeu modifié. Comparaison à DURÉE DE JEU ÉGALE (opts.maxPlayHours).
-- Usage : lune run tools/analyse_f4_final.luau <profil> [graines=100] [calib.json]
-- Écrit CAPTURES/cq_v10_final/mesures/f4_<profil>.csv (une ligne par durée) et f4_<profil>_graines.csv.
local Sim = require("../tests/progression_sim")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local process = require("@lune/process")
GC.Balance.Active = "F4"

local S = Sim.STRATEGIES
-- comportements réalistes (tous gratuits, sans Robux) ; minSucc = risque accepté, curiosite = goût pour les biomes loin
local PROFILS = {
	actif = { base = S.actif },
	prudent = { base = S.prudent }, -- achète tout avant de renaître
	sansRenaissance = { base = S.actif, extra = { noRebirth = true } },
	renaissanceTardive = { base = S.actif, extra = { saveHorizon = 7200 } },
	sansForceVitesse = { base = S.actif, noTrain = true },
	craintif = { base = S.actif, extra = { minSucc = 0.85 } },
	audacieux = { base = S.actif, extra = { minSucc = 0.2 } },
	explorateur = { base = S.actif, extra = { curiosite = 0.12, minSucc = 0.45 } },
	equipe = { base = S.equipe },
	occasionnel = { base = S.occasionnel }, -- 2 h/jour + hors ligne
	soir = { base = S.soir }, -- 1 h/jour + hors ligne
}
local DUREES = { 10, 30, 60 } -- heures DE JEU

local nom = process.args[1] or "actif"
local N = tonumber(process.args[2]) or 100
local calib = if process.args[3] then serde.decode("json", fs.readFile(process.args[3])) else nil
local P = assert(PROFILS[nom], "profil inconnu : " .. nom)
local strat = table.clone(P.base)
for k, v in P.extra or {} do
	strat[k] = v
end

local function pct(v, p)
	local s = table.clone(v)
	table.sort(s)
	if #s == 0 then
		return 0
	end
	local i = math.clamp(math.floor(p * (#s - 1) + 1.5), 1, #s)
	return s[i]
end

local lignes = {
	"profil,heures_de_jeu,graines,acces_p10,acces_p50,acces_p90,acces_min,acces_max,vole_p50,vole_max,"
		.. "pct_acces_b8,pct_acces_b10,pct_acces_b12,renaissances_p50,force_p50,force_p90,vitesse_p50,vitesse_p90,"
		.. "captures_pct,part_grand_gros_pct,acces_b10_h_p50_reussis,n_b10",
}
local graines = { "profil,heures_de_jeu,graine,acces,vole_max,renaissances,force,vitesse,vols,captures" }
for _, H in DUREES do
	local acc, vol, reb, fo, vi, a10 = {}, {}, {}, {}, {}, {}
	local n8, n10, n12, vols, caps, gg, tot = 0, 0, 0, 0, 0, 0, 0
	for seed = 1, N do
		local x = Sim.run({
			seed = seed,
			strategy = strat,
			targetRebirths = 99,
			maxHours = 24 * 400,
			maxPlayHours = H,
			noTrain = P.noTrain,
			eggModel = "v10",
			calib = calib,
		})
		local V = x.v10
		table.insert(acc, x.biome)
		table.insert(vol, V.biomeMaxVole)
		table.insert(reb, x.rebirths)
		table.insert(fo, x.upgrades.Strength or 0)
		table.insert(vi, x.upgrades.Speed or 0)
		n8 += if x.biome >= 8 then 1 else 0
		n10 += if x.biome >= 10 then 1 else 0
		n12 += if x.biome >= 12 then 1 else 0
		if x.milestones.acces_10 then
			table.insert(a10, x.milestones.acces_10 / 3600)
		end
		vols += V.vols
		caps += V.captures
		for id, n in V.tailles do
			tot += n
			if id == "Grand" or id == "Gros" then
				gg += n
			end
		end
		table.insert(
			graines,
			string.format(
				"%s,%d,%d,%d,%d,%d,%d,%d,%d,%d",
				nom,
				H,
				seed,
				x.biome,
				V.biomeMaxVole,
				x.rebirths,
				x.upgrades.Strength or 0,
				x.upgrades.Speed or 0,
				V.vols,
				V.captures
			)
		)
	end
	local l = string.format(
		"%s,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%d,%.1f,%.1f,%s,%d",
		nom,
		H,
		N,
		pct(acc, 0.1),
		pct(acc, 0.5),
		pct(acc, 0.9),
		pct(acc, 0),
		pct(acc, 1),
		pct(vol, 0.5),
		pct(vol, 1),
		math.floor(100 * n8 / N + 0.5),
		math.floor(100 * n10 / N + 0.5),
		math.floor(100 * n12 / N + 0.5),
		pct(reb, 0.5),
		pct(fo, 0.5),
		pct(fo, 0.9),
		pct(vi, 0.5),
		pct(vi, 0.9),
		if vols > 0 then 100 * caps / vols else 0,
		if tot > 0 then 100 * gg / tot else 0,
		if #a10 > 0 then string.format("%.1f", pct(a10, 0.5)) else "",
		#a10
	)
	print(l)
	table.insert(lignes, l)
end
fs.writeDir("CAPTURES/cq_v10_final/mesures")
fs.writeFile("CAPTURES/cq_v10_final/mesures/f4_" .. nom .. ".csv", table.concat(lignes, "\n") .. "\n")
fs.writeFile("CAPTURES/cq_v10_final/mesures/f4_" .. nom .. "_graines.csv", table.concat(graines, "\n") .. "\n")
