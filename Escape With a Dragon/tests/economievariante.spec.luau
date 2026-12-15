-- CQ V3 interfaces : sélecteur de variante économique (F4 / C) et prix de la Force adoucie.
local V = require("../src/ReplicatedStorage/Shared/Logic/EconomieVariante")
local E = require("../src/ReplicatedStorage/Shared/Logic/Economy")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
return function(T)
	local PRIVEE, PRINCIPAL = 106636963352161, 106866125914148
	local cfg = GC.Economie
	T.eq(cfg.Active, "F4", "F4 reste la variante active livrée")
	T.ok(table.find(cfg.PlacesPrivees, PRINCIPAL) == nil, "le jeu principal n'est jamais une place privée")
	-- C demandée : appliquée seulement sur la place privée
	local essai = table.clone(cfg)
	essai.Active = "C"
	T.eq((V.choisir(essai, PRIVEE)), "C", "C sur la place privée")
	T.eq((V.choisir(essai, PRINCIPAL)), "F4", "jamais C sur le jeu principal")
	T.eq((V.choisir(essai, 0)), "F4", "jamais C dans un fichier local")
	essai.Active = "Inconnue"
	T.eq((V.choisir(essai, PRIVEE)), "F4", "valeur inconnue : F4")
	-- prix : F4 = formule d'origine pour toutes les améliorations
	local u = GC.Upgrades.Strength
	for lv = 0, 20 do
		T.eq(
			V.coutAmelioration("Strength", u, lv, cfg.Variantes.F4, cfg.Implante, E.upgradeCost),
			E.upgradeCost(u.Base, u.Growth, lv),
			"F4 Force niv " .. lv
		)
	end
	-- C : identique jusqu'au niveau 12, puis ×1,3 par niveau (même formule que tests/progression_sim.luau)
	local C = cfg.Variantes.C
	T.eq(
		V.coutAmelioration("Strength", u, 11, C, cfg.Implante, E.upgradeCost),
		E.upgradeCost(u.Base, u.Growth, 11),
		"C avant le seuil"
	)
	local p12 = E.upgradeCost(u.Base, u.Growth, 12)
	T.eq(V.coutAmelioration("Strength", u, 12, C, cfg.Implante, E.upgradeCost), p12, "C au seuil")
	T.ok(
		math.abs(V.coutAmelioration("Strength", u, 15, C, cfg.Implante, E.upgradeCost) - p12 * 1.3 ^ 3) < 1e-6,
		"C : ×1,3 par niveau"
	)
	local o = GC.Upgrades.OrbSellValue
	T.eq(
		V.coutAmelioration("OrbSellValue", o, 20, C, cfg.Implante, E.upgradeCost),
		E.upgradeCost(o.Base, o.Growth, 20),
		"C ne touche que la Force"
	)
	-- mécanisme non implanté : sans effet
	T.eq(
		V.coutAmelioration("Strength", u, 15, C, {}, E.upgradeCost),
		E.upgradeCost(u.Base, u.Growth, 15),
		"non implanté : aucun effet"
	)
end
