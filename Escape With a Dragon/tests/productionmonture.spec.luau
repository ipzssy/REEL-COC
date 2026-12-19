-- V324 corrections : production réduite de la monture (logique pure Shared/Logic/ProductionMonture).
local P = require("../src/ReplicatedStorage/Shared/Logic/ProductionMonture")
local G = require("../src/ReplicatedStorage/Shared/Config/GameConfig")

return function(T)
	local ratio = G.Production.MontureRatio
	T.ok(ratio > 0 and ratio < 1, "production réduite (ni nulle ni complète)")

	-- dragon de départ monté pendant la balade (il a quitté son habitat)
	local dragons = { ["1"] = { species = "Voltrave", depart = true } }
	T.eq(P.uid(dragons, "1"), "1", "monté : il produit au rythme réduit")
	T.eq(P.uid(dragons, nil), nil, "descendu et sans rôle : rien (il retourne dans son habitat)")
	-- monture choisie : produit au rythme réduit, montée ou non
	local avecRole = { ["1"] = { role = "mount" }, ["2"] = { slot = 1 } }
	T.eq(P.uid(avecRole, nil), "1", "monture choisie : rythme réduit")
	T.eq(P.uid({ ["2"] = { slot = 1 } }, "2"), nil, "dragon placé : production normale seulement (pas de double)")

	-- rythme : une orbe toutes les 10 s normalement -> ratio orbe / 10 s
	local total, f = 0, 0
	for _ = 1, 400 do -- 100 s par pas de 0,25 s (boucle serveur)
		local n
		n, f = P.avancer(f, 0.25, 10, ratio, false)
		total += n
	end
	T.eq(total, math.floor(100 * ratio / 10 + 1e-9), "orbes créditées = durée × ratio / durée d'une orbe")
	local n0, f0 = P.avancer(0.5, 5, 10, ratio, true)
	T.eq(n0, 0, "collecteur plein : rien")
	T.eq(f0, 0.5, "collecteur plein : rien d'accumulé en douce")
end
