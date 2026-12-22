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
	T.ok(math.abs(E.orbValue(d, ctx) - 5 * 2 * 1.15 * 2) < 1e-9, "multiplicateurs cumulés")
	-- CQ final phase 1 : plus d'arrondi prématuré, chaque taille compte (Commun, production de base 6)
	do
		local c = table.clone(ctx)
		c.baseProduction, c.mutationMult, c.friendBonus, c.rebirths = 6, 1, 0, 0
		local vals = {}
		for _, m in { 1, 1.15, 1.25, 1.5, 1.8 } do
			local dd = table.clone(d)
			dd.sizeMult = m
			table.insert(vals, E.orbValue(dd, c))
		end
		for i = 2, #vals do
			T.ok(vals[i] > vals[i - 1], "taille " .. i .. " strictement plus rentable")
		end
		T.ok(math.abs(vals[5] / vals[1] - 1.8) < 1e-9, "Gros : exactement ×1,8")
	end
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
	-- CQ phase 6 : condition d'emplacements au-delà de la 9e Renaissance (plafond 21, jamais impossible)
	T.eq(E.rebirthRequiredSlots(8, 5, 2, 21), 21, "R9 (8 déjà faites) : 21 emplacements")
	for _, r in { 9, 10, 12, 25, 50, 1000 } do
		T.eq(E.rebirthRequiredSlots(r, 5, 2, 21), 21, "R" .. (r + 1) .. " : condition plafonnée à 21")
	end
	do -- bases compactes (2026-12-17) : configuration réelle, condition jamais au-delà du plafond
		local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
		local B, RB = GC.Base, GC.Rebirth
		local function exige(r, max)
			return E.rebirthRequiredSlots(r, RB.RequiredSlotsBase, RB.RequiredSlotsPerRebirth, max)
		end
		T.eq(B.MaxProductionSlots, 8, "plafond par défaut : 8 emplacements")
		T.eq(B.StartingProductionSlots, 2, "2 emplacements au départ")
		T.eq(GC.Upgrades.ProductionSlots.Max, 6, "« Dragons producteurs » : 6 achats au plus")
		T.eq(exige(0, 8), 4, "1re Renaissance : 4 emplacements")
		T.eq(exige(1, 8), 6, "2e Renaissance : 6 emplacements")
		T.eq(exige(2, 8), 8, "3e Renaissance et suivantes : 8 emplacements")
		for _, r in { 0, 1, 2, 3, 10, 50, 1000 } do
			T.ok(exige(r, 8) <= 8, "R" .. (r + 1) .. " : jamais plus de 8")
			T.ok(exige(r, 6) <= 6, "R" .. (r + 1) .. " : plafond 6 respecté")
		end
		local prix = {}
		for n = 3, 8 do
			table.insert(
				prix,
				E.slotPrice(
					n,
					B.StartingProductionSlots,
					B.SlotBasePrice,
					B.SlotPriceGrowth,
					0,
					B.SlotRebirthPriceIncrease
				)
			)
		end
		T.eq(table.concat(prix, " "), "150 300 600 1200 2400 4800", "prix des emplacements 3 à 8")
		T.eq(RB.MultiplierPerRebirth, 1, "+100 % par Renaissance (compensation)")
	end
	-- coût : croissance qui ralentit (10 -> 1,25), toujours croissante, finie et exacte aux grands niveaux
	T.eq(E.rebirthCost(0, 15000, 10, 1.25, 0.72), 15000, "R1 : coût de base")
	T.eq(E.rebirthCost(1, 15000, 10, 1.25, 0.72), 150000, "R2 : x10")
	do -- configuration réelle du jeu : la 1re Renaissance coûte BaseCost (25 000), la 2e ×7
		local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
		local rb = GC.Rebirth
		T.eq(
			E.rebirthCost(0, rb.BaseCost, rb.CostGrowth, rb.MinCostGrowth, rb.CostGrowthDecay),
			25000,
			"1re Renaissance : 25 000"
		)
		T.eq(E.rebirthCost(1, rb.BaseCost, rb.CostGrowth, rb.MinCostGrowth, rb.CostGrowthDecay), 175000, "2e : 175 000")
		T.eq(rb.MinCostGrowth, 1.15, "plancher choisi par l'utilisateur")
	end
	T.eq(E.rebirthCost(3, 15000, 12), 15000 * 12 ^ 3, "sans paramètres de ralentissement : ancienne formule")
	local prev = 0
	for r = 0, 60 do
		local c = E.rebirthCost(r, 15000, 10, 1.25, 0.72)
		T.ok(c > prev and c < math.huge and c == c, "coût R" .. (r + 1) .. " croissant et fini")
		if r >= 1 then
			local ratio = c / prev
			T.ok(ratio >= 1.25 - 1e-9 and ratio <= 10 + 1e-9, "palier R" .. (r + 1) .. " entre x1,25 et x10")
		end
		prev = c
	end
	local c50 = E.rebirthCost(49, 15000, 10, 1.25, 0.72)
	T.ok(c50 > 1e12 and c50 < 2 ^ 53, "R50 : coût exact en double précision (" .. E.format(c50) .. ")")
	T.ok(c50 + 1 > c50 - 1e25 and (c50 * 1.0000001) > c50, "précision relative conservée")
	T.ok(E.rebirthCost(1e9, 15000, 10, 1.25, 0.72) > 0, "niveau absurde : pas de boucle infinie")
	T.eq(E.format(999), "999")
	T.eq(E.format(1234), "1.23K")
	T.eq(E.format(15_500_000), "15.5M")
	T.eq(E.format(0 / 0), "0")
	T.eq(E.format(1e33), "1.00Dc")
	T.eq(E.format(2.5e36), "2.50Ud")
	T.eq(E.format(1.37e63), "1.37Vg")
	T.eq(E.format(1.234e70), "1.23e70")
	T.eq(E.format(-1.234e70), "-1.23e70")
	T.eq(E.format(9.999e80), "1.00e81")
	T.eq(E.format(math.huge), "∞")
	T.ok(pcall(E.format, 12 ^ 60 * 15000), "format d'un coût R61 en x12 sans erreur")
	T.eq(E.texte(999), "999", "écrit à la française")
	T.eq(E.texte(155584), "155 K")
	T.eq(E.texte(1234), "1,23 K")
	T.eq(E.texte(2.5e21), "2,50 Sx")
	T.eq(E.texte(1.234e70), "1,23e70")
end
