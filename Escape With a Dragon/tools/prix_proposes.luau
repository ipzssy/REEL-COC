-- Phase 2 intégration : prix PROPOSÉS (configuration C), calculés avec les formules du jeu (Economy.luau) et les
-- valeurs actuelles de GameConfig. Sortie : JSON lu par tools/courbes_prix.py. Rien n'est validé ni modifié.
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local E = require("../src/ReplicatedStorage/Shared/Logic/Economy")
local fs = require("@lune/fs")
local serde = require("@lune/serde")

local out = { ameliorations = {}, renaissances = {}, emplacements = {}, niveaux = {} }
for id, u in GC.Upgrades do
	if type(u) == "table" and u.Base and u.Base > 0 then
		local l, cumul = {}, 0
		for n = 0, u.Max - 1 do
			local c = E.upgradeCost(u.Base, u.Growth, n)
			cumul += c
			table.insert(l, { niveau = n + 1, prix = c, cumul = cumul })
		end
		out.ameliorations[id] = { nom = u.Name, max = u.Max, parNiveau = u.PerLevel, unite = u.Unit, liste = l }
	end
end
local rb = GC.Rebirth
for r = 0, 20 do
	table.insert(out.renaissances, {
		renaissance = r + 1,
		prix = E.rebirthCost(r, rb.BaseCost, rb.CostGrowth, rb.MinCostGrowth, rb.CostGrowthDecay),
		emplacements = E.rebirthRequiredSlots(
			r,
			rb.RequiredSlotsBase,
			rb.RequiredSlotsPerRebirth,
			GC.Base.MaxProductionSlots
		),
		multiplicateur = 1 + (r + 1) * rb.MultiplierPerRebirth,
	})
end
local b = GC.Base
for _, r in { 0, 5, 10 } do
	local l = {}
	for n = b.StartingProductionSlots + 1, b.MaxProductionSlots do
		table.insert(
			l,
			{
				emplacement = n,
				prix = E.slotPrice(
					n,
					b.StartingProductionSlots,
					b.SlotBasePrice,
					b.SlotPriceGrowth,
					r,
					b.SlotRebirthPriceIncrease
				),
			}
		)
	end
	out.emplacements["R" .. r] = l
end
-- niveaux individuels : le coût relatif ne dépend pas de la rareté ni de la taille (multiplicateur commun) ;
-- la courbe est donc donnée pour un dragon de référence (multiplicateurs 1)
local du = GC.DragonUpgrades.Level
for i = 0, du.Max - 1 do
	table.insert(
		out.niveaux,
		{ niveau = i + 2, prix = E.dragonUpgradeCost(du.Base, du.Growth, i, 1, 1), gain = du.PerLevel }
	)
end
fs.writeFile("CAPTURES/phase2_preparation/economie/prix_proposes.json", serde.encode("json", out, true))
print("ok")
