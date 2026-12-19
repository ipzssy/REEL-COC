--!nocheck
-- Contrôle qualité V248 : les 30 premières minutes d'un VRAI nouveau joueur (aucune injection), vols groupés compris.
-- lune run tools/sim_debutant [minutes] [cle=valeur ...]
--   cles : premierLot, intervalle (HabitatsVol.Production), prix3 (GameConfig.Base.SlotBasePrice), croissance,
--          lezBase (GameConfig.Upgrades.LizardSlots.Base), horizon (achats, défaut 900 s), main=0|1 (vente à la main ; défaut : les deux variantes)
--          premiere=0|1 (V253 : 0 = ancien début, pose à la main ; défaut GameConfig.PremiereExperience.PoseAuto),
--          caresse=0|1 (V253 : 0 = le joueur ne caresse pas son dragon, départ au plafond)
-- Médianes sur 6 moments d'arrivée dans le cycle jour/nuit (0, 60, ..., 300 s) et 3 graines.
local Sim = require("../tests/progression_sim")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local args = require("@lune/process").args
local minutes = tonumber(args[1]) or 30
local prod, base, horizon, main, premiere, caresse = {}, {}, 900, nil, nil, nil
local v324, intro = false, nil
for i = 2, #args do
	local k, v = string.match(args[i], "^(%w+)=([%d%.]+)$")
	v = tonumber(v)
	if k == "premierLot" then
		prod.PremierLot = v
	elseif k == "intervalle" then
		prod.IntervalleLot = v
	elseif k == "prix3" then
		base.SlotBasePrice = v
	elseif k == "croissance" then
		base.SlotPriceGrowth = v
	elseif k == "horizon" then
		horizon = v
	elseif k == "lezBase" then
		GC.Upgrades.LizardSlots.Base = v
	elseif k == "main" then
		main = v == 1
	elseif k == "premiere" then
		premiere = v == 1
	elseif k == "caresse" then
		caresse = v == 1
	elseif k == "v324" then
		v324 = v == 1
	elseif k == "intro" then
		intro = v
	end
end
local CLES = {
	{ "pose", "dragon de départ posé" },
	{ "caresse", "1re caresse (interaction)" },
	{ "cadeau", "cadeau du jour 1" },
	{ "lezard", "1er lézard adopté" },
	{ "decollage", "1er décollage" },
	{ "depot", "1re orbe déposée" },
	{ "revenu", "1er revenu" },
	{ "sauvage", "1er départ zone sauvage" },
	{ "oeuf1", "1er œuf ramené" },
	{ "eclosion1", "1re éclosion" },
	{ "habitatOccupe2", "2e habitat occupé" },
	{ "amelioration", "1re amélioration" },
	{ "habitat 3", "3e habitat acheté" },
	{ "habitat 4", "4e habitat acheté" },
	{ "eclosion2", "2e éclosion" },
	{ "eclosion3", "3e éclosion" },
}
local function med(l)
	table.sort(l)
	local n = #l
	if n == 0 then
		return math.huge
	end
	return if n % 2 == 1 then l[(n + 1) // 2] else (l[n // 2] + l[n // 2 + 1]) / 2
end
local function mmss(t)
	if t == math.huge then
		return "  —  "
	end
	return string.format("%2d:%02d", t // 60, math.floor(t % 60))
end
local function lot(vendMain)
	local vals, morts, totMort, nbMorts, gagne, revenu, nonAtteint = {}, {}, {}, {}, {}, {}, {}
	local exemple
	for _, phase in { 0, 60, 120, 180, 240, 300 } do
		for _, seed in { 7, 11, 29 } do
			local r = Sim.debutant({
				phase = phase,
				seed = seed,
				minutes = minutes,
				vendMain = vendMain,
				prod = prod,
				base = base,
				horizon = horizon,
				premiere = premiere,
				v324 = v324,
				intro = intro,
				caresse = caresse,
			})
			exemple = exemple or r
			for _, c in CLES do
				vals[c[1]] = vals[c[1]] or {}
				local v = r.jalons[c[1]]
				table.insert(vals[c[1]], v or math.huge)
				if not v then
					nonAtteint[c[1]] = (nonAtteint[c[1]] or 0) + 1
				end
			end
			table.insert(totMort, r.totalMort)
			table.insert(nbMorts, #r.morts)
			table.insert(gagne, r.gagne)
			table.insert(revenu, r.revenuMin)
			local m = 0
			for _, x in r.morts do
				m = math.max(m, x.a - x.de)
			end
			table.insert(morts, m)
		end
	end
	print(
		string.format(
			"== Vente à la main : %s (18 parties : 6 heures d'arrivée × 3 graines, médianes)",
			if vendMain then "oui" else "non (lézards seuls)"
		)
	)
	for _, c in CLES do
		local na = nonAtteint[c[1]]
		print(
			string.format(
				"  %-26s %s%s",
				c[2],
				mmss(med(vals[c[1]])),
				if na then string.format("  (non atteint %d/18)", na) else ""
			)
		)
	end
	print(
		string.format(
			"  Temps morts > 60 s : %.0f par partie, plus long %s, total %s ; gagné en %d min : %d pièces ; revenu final %d/min",
			med(nbMorts),
			mmss(med(morts)),
			mmss(med(totMort)),
			minutes,
			med(gagne),
			med(revenu)
		)
	)
	return exemple
end
print(
	string.format(
		"RÉGLAGE : premier lot %s, intervalle %s s, 3e habitat %s, croissance %s",
		tostring(prod.PremierLot or "actuel"),
		tostring(prod.IntervalleLot or "actuel"),
		tostring(base.SlotBasePrice or "actuel"),
		tostring(base.SlotPriceGrowth or "actuel")
	)
)
local ex
if main == nil or main == false then
	ex = lot(false)
end
if main == nil or main == true then
	ex = lot(true)
end
print("Exemple (arrivée au début du jour, graine 7) :")
for _, e in ex.ordre do
	print("  " .. mmss(e.t) .. "  " .. e.texte)
end
for _, m in ex.morts do
	print(string.format("  temps mort %s -> %s (%d s)", mmss(m.de), mmss(m.a), m.a - m.de))
end
-- Biomes : la simulation longue (modèle d'œufs v10, poursuites calculées, règle « porte ») dit quand un biome devient
-- accessible (œuf Moyen réussi au moins une fois sur deux) et quand le joueur y vole son 1er œuf hors biome 1.
local acces2, acces5, horsB1 = {}, {}, {}
for _, seed in { 7, 3, 11, 29, 41, 57 } do
	local r = Sim.run({
		seed = seed,
		eggModel = "v10",
		unified = true,
		chaseRule = "porte",
		chaseFactor = 1.2,
		maxHours = 4,
		targetRebirths = 3,
	})
	table.insert(acces2, r.milestones.acces_2 or math.huge)
	table.insert(acces5, r.milestones.acces_5 or math.huge)
	local m = math.huge
	for b = 2, 12 do
		m = math.min(m, r.milestones["biome_" .. b] or math.huge)
	end
	table.insert(horsB1, m)
end
print(
	string.format(
		"Biomes (simulation longue v10, 6 graines, médianes) : biome 2 accessible %s, biome 5 accessible %s, 1er œuf hors biome 1 %s",
		mmss(med(acces2)),
		mmss(med(acces5)),
		mmss(med(horsB1))
	)
)
