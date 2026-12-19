-- Roll sur socles : nombre de socles, prix, chance affichée, doublons, migration
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local R = require("../src/ReplicatedStorage/Shared/Logic/RollSocles")
local W = require("../src/ReplicatedStorage/Shared/Logic/WeightedRoll")
local CFG = GC.Roll :: any

return function(T)
	T.eq(R.socles(0, CFG), 1, "1 socle gratuit")
	T.eq(R.socles(4, CFG), 5, "5 socles au plus")
	T.eq(R.socles(9, CFG), 5, "ancien niveau trop haut : plafonné à 5")
	T.eq(R.prixParSocle(0, CFG), 250, "premier lancement = ancien prix d'adoption d'un Commun")
	T.eq(R.prixLancement(3, 0, CFG), 750, "3 socles : prix × 3")
	T.eq(R.prixLancement(2, 2, CFG), 1500, "Renaissances : prix × (1 + R)")
	T.eq(R.texteChance(0), "×1", "chance de base")
	T.eq(R.texteChance(0.08), "×1,08", "un niveau de chance")
	T.eq(R.texteChance(2.4), "×3,4", "chance maximale")
	T.ok(not R.doublon(9, CFG) and R.doublon(10, CFG), "doublon au-delà de 10 exemplaires")
	T.eq(R.remboursement(0, CFG), 125, "doublon : moitié du prix du socle")
	-- la chance ne dépend pas du nombre de socles et augmente vraiment les raretés hautes
	local e = { { id = "c", weight = 100, rank = 0 }, { id = "r", weight = 1, rank = 3 } }
	local p0 = W.probabilities(W.applyLuck(e, 0)).r
	local p1 = W.probabilities(W.applyLuck(e, 10 * CFG.LuckPerLevel)).r
	T.ok(p1 > p0 * 5, "chance niveau 10 : rare plus de 5 fois plus probable")
	local agg = R.parRarete({ a = 0.5, b = 0.25, c = 0.25 }, function(id)
		return if id == "c" then "Rare" else "Commun"
	end)
	T.eq(agg.Commun, 0.75, "agrégat par rareté")
	-- migration : les anciens tirages gratuits non adoptés disparaissent, les résultats obtenus restent
	local m = R.migrerResultats({ ["1"] = { lizard = "x", rolledAt = 1 }, ["2"] = { lizard = "y", obtenu = true } })
	T.eq(m["1"], nil, "ancien tirage gratuit effacé")
	T.ok(m["2"] ~= nil, "résultat obtenu gardé")
	-- V324 : lancement gratuit, adoption payante
	T.eq(R.prixAdoption(250, 0, CFG), 250, "adoption d'un Commun : prix du catalogue")
	T.eq(R.prixAdoption(250, 2, CFG), 750, "adoption : × (1 + Renaissances)")
	T.ok(R.adoptable({ lizard = "x", v = 2 }), "tirage V324 en attente : adoptable")
	T.ok(not R.adoptable({ lizard = "x", v = 2, adopte = true }), "déjà adopté : plus adoptable")
	T.ok(not R.adoptable({ lizard = "x", obtenu = true }), "ancien résultat : pas adoptable")
	local m2 = R.migrerResultats({ ["1"] = { lizard = "x", v = 2 } })
	T.ok(m2["1"] ~= nil, "tirage V324 en attente conservé au rechargement")
end
