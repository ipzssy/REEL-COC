local E = require("../src/ReplicatedStorage/Shared/Logic/Economy")
return function(T)
	local ctx = {
		rarityMult = 1,
		mutationMult = 1,
		baseProduction = 5,
		sellUpgradeLevel = 0,
		sellPerLevel = 0.1,
		rebirths = 0,
		rebirthPerLevel = 0.5,
		friendBonus = 0,
		boostMult = 1,
		indexBonus = 0,
	}
	local d = { species = "x", level = 1, sizeMult = 1, mutation = "Normal", power = 0 }
	T.eq(E.orbValue(d, ctx), 5, "orbe de base")
	ctx.mutationMult = 2
	ctx.friendBonus = 0.15
	ctx.rebirths = 2
	T.eq(E.orbValue(d, ctx), math.floor(5 * 2 * 1.15 * 2 + 0.5), "multiplicateurs cumulés")
	T.eq(E.slotPrice(2, 2, 150, 1.55, 0, 0.1), 0, "slots de départ gratuits")
	T.eq(E.slotPrice(3, 2, 150, 1.55, 0, 0.1), 150, "premier slot payant")
	T.eq(E.slotPrice(3, 2, 150, 1.55, 3, 0.1), 195, "slot plus cher après 3 Rebirth")
	T.ok(E.slotPrice(21, 2, 150, 1.55, 0, 0.1) > E.slotPrice(20, 2, 150, 1.55, 0, 0.1), "prix croissant")
	T.eq(E.friendBonus(5, 0.05, 0.15), 0.15, "bonus amis plafonné")
	T.near(E.friendBonus(1, 0.05, 0.15), 0.05, 1e-9, "1 ami")
	T.near(E.tripSeconds(8, 16, 16, true, 2), 4, 1e-9, "nuit : trajet /2")
	T.eq(E.carrySpeedFactor(2, 10, 0.035, 0.45), 1, "œuf léger non pénalisant")
	T.near(E.carrySpeedFactor(100, 0, 0.035, 0.45), 0.45, 1e-9, "plancher de vitesse")
	-- phase 6 : améliorations individuelles et condition de Renaissance
	T.eq(E.dragonUpgradeCost(40, 1.42, 0, 1, 1), 40, "1er niveau d'un dragon commun")
	T.eq(E.dragonUpgradeCost(40, 1.42, 0, 15, 1.3), 780, "coût proportionnel à la rareté et à la taille")
	T.ok(E.dragonUpgradeCost(40, 1.42, 5, 1, 1) > E.dragonUpgradeCost(40, 1.42, 4, 1, 1), "coût croissant")
	T.near(E.dragonSpeed(14, 2, 0.05), 15.4, 1e-9, "vitesse de vol +5 %/niveau")
	T.ok(
		E.tripSeconds(9, E.dragonSpeed(14, 4, 0.05), 16, false, 2) < E.tripSeconds(9, 14, 16, false, 2),
		"vol plus rapide"
	)
	T.eq(E.rebirthRequiredSlots(0, 5, 2, 21), 5, "1re Renaissance : 5 emplacements")
	T.eq(E.rebirthRequiredSlots(20, 5, 2, 21), 21, "plafond à 21 emplacements")
	T.eq(E.format(999), "999")
	T.eq(E.format(1234), "1.23K")
	T.eq(E.format(15_500_000), "15.5M")
	T.eq(E.format(0 / 0), "0")
end
