-- Phase 7 : bonus permanents de l'Index (catégorie terminée → bonus ; valeurs de GameConfig).
local IB = require("../src/ReplicatedStorage/Shared/Logic/IndexBonus")
local config = {
	Rarities = {
		Commun = { stat = "money", value = 0.05 },
		Rare = { stat = "luck", value = 0.05 },
		Primordial = { stat = "production", value = 0.25 },
	},
	Extra = { lizards = { stat = "harvest", value = 0.10 }, sizes = { stat = "strength", value = 0.05 } },
}
local catalog = {
	rarityOrder = { "Commun", "Rare", "Primordial" },
	dragons = {
		{ id = "a", rarity = "Commun" },
		{ id = "b", rarity = "Commun" },
		{ id = "c", rarity = "Rare" },
		{ id = "p1", rarity = "Primordial" },
		{ id = "p2", rarity = "Primordial" },
	},
	lizards = { "l1", "l2" },
	mutations = { "Normal", "Or" },
	sizes = { "Petit", "Gros" },
	fusions = {},
}
return function(T)
	local cats = IB.categories(catalog, config)
	T.eq(#cats, 5, "3 raretés + lézards + tailles (mutations sans bonus configuré, fusions vides)")
	local _, t0 = IB.evaluate({}, cats)
	T.eq(t0.money, 0, "index vide : aucun bonus")
	local progress, t1 = IB.evaluate({ dragons = { a = true } }, cats)
	T.eq(t1.money, 0, "catégorie Commun incomplète : rien")
	T.eq(progress[1].found, 1, "progression 1/2")
	T.eq(progress[1].total, 2, "total 2")
	local _, t2 = IB.evaluate({ dragons = { a = true, b = true, c = true } }, cats)
	T.eq(t2.money, 0.05, "Commun terminé : +5 % d'argent")
	T.eq(t2.luck, 0.05, "Rare terminé : +5 % de chance")
	T.eq(t2.production, 0, "Primordial incomplet")
	local _, t3 = IB.evaluate({
		dragons = { a = true, b = true, c = true, p1 = true, p2 = true },
		lizards = { l1 = true, l2 = true },
		sizes = { Petit = true, Gros = true },
	}, cats)
	T.eq(t3.production, 0.25, "Primordial : +25 % de production")
	T.eq(t3.harvest, 0.10, "lézards : +10 % de récolte")
	T.eq(t3.strength, 0.05, "tailles : +5 % de force")
	-- cumul de deux catégories sur la même statistique
	config.Extra.mutations = { stat = "money", value = 0.10 }
	local cats2 = IB.categories(catalog, config)
	local _, t4 = IB.evaluate({ dragons = { a = true, b = true }, mutations = { Normal = true, Or = true } }, cats2)
	T.ok(math.abs(t4.money - 0.15) < 1e-9, "cumul : Commun 5 % + mutations 10 % = 15 %")
	-- l'id d'un dragon inconnu dans l'index ne compte pas
	local _, t5 = IB.evaluate({ dragons = { a = true, zzz = true } }, cats)
	T.eq(t5.money, 0, "id étranger ignoré")
end
