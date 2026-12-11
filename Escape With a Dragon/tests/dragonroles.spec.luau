-- Phase 7 : producteurs / compagnons / monture — rôles exclusifs, selles, vitesse plafonnée, bonus sans doublon.
local R = require("../src/ReplicatedStorage/Shared/Logic/DragonRoles")
return function(T)
	local ds = {
		a = { species = "X", slot = 1 },
		b = { species = "X" },
		c = { species = "Y" },
		d = { species = "Z", role = "mount" },
		e = { species = "W" },
	}
	T.eq(R.roleOf(ds.a), "producer", "slot → producteur")
	T.ok(R.setRole(ds, "a", "companion", 2), "producteur → compagnon")
	T.ok(ds.a.slot == nil and R.roleOf(ds.a) == "companion", "il quitte la production (jamais deux rôles)")
	local ok, why = R.setRole(ds, "b", "companion", 2)
	T.ok(not ok and why:find("espèce") ~= nil, "même espèce deux fois : refusé")
	T.ok(R.setRole(ds, "c", "companion", 2), "2e compagnon")
	T.ok(not R.setRole(ds, "e", "companion", 2), "3e compagnon : refusé (maximum 2)")
	T.ok(R.setRole(ds, "c", "mount", 2), "compagnon → monture")
	T.ok(ds.d.role == nil and ds.c.role == "mount", "une seule monture à la fois")
	T.ok(R.setRole(ds, "c", "none", 2) and R.roleOf(ds.c) == "none", "retour en réserve")
	T.ok(not R.setRole(ds, "zz", "mount", 2), "dragon inexistant : refusé")
	T.ok(not R.setRole(ds, "a", "roi", 2), "rôle inconnu : refusé")

	local cuir = { archetypes = { "Quadrupede" } }
	local royale = { archetypes = { "*" } }
	T.ok(R.canRide(true, "Quadrupede", cuir), "selle compatible")
	T.ok(not R.canRide(true, "Wyverne", cuir), "selle incompatible : refusé")
	T.ok(R.canRide(true, "Wyverne", royale), "selle universelle")
	T.ok(not R.canRide(true, "Wyverne", nil), "sans selle : refusé")
	T.ok(not R.canRide(false, "Draconet", royale), "dragon non montable : refusé")

	T.eq(R.rideSpeed(20, 0.3, false, 0.5, 60), 26, "bonus plein sans œuf")
	T.eq(R.rideSpeed(20, 0.3, true, 0.5, 60), 23, "bonus réduit de moitié avec un œuf")
	T.eq(R.rideSpeed(50, 0.3, false, 0.5, 60), 60, "vitesse plafonnée")
	T.eq(R.rideSpeed(70, 0.3, false, 0.5, 60), 70, "jamais plus lent qu'à pied")

	local t = R.companionTotals({
		{ species = "A", stat = "speed", value = 0.1 },
		{ species = "A", stat = "speed", value = 0.2 },
		{ species = "B", stat = "luck", value = 0.4 },
	}, 0.3, 3)
	T.eq(t.speed, 0.2, "même espèce comptée une seule fois")
	T.eq(t.luck, 0.3, "bonus plafonné")
	T.eq(t.strength, 0, "pas de bonus sans compagnon")

	-- cavalier : bassin sur la selle, quel que soit le type de personnage
	for _, r6 in { true, false } do
		local dos = R.rootHeight(R.riderHip(4, r6), 2, r6) - 1
		T.ok(dos >= 4 and dos < 4.5, "bas du bassin posé sur le dos (R6 et R15)")
	end

	-- hauteur de la monture : selon le corps et la taille, toujours plus imposante que le joueur (5 studs)
	local M = { DefaultSeat = 6, Seat = { Behemoth = 7 }, SizeFactor = { Petit = 0.9, Gros = 1.2 } }
	T.eq(R.mountSeat("Behemoth", "Moyen", M), 7, "hauteur propre au type de corps")
	T.eq(R.mountSeat("Inconnu", "Moyen", M), 6, "type non réglé : hauteur par défaut")
	T.ok(R.mountSeat("Behemoth", "Gros", M) > R.mountSeat("Behemoth", "Petit", M), "un gros dragon est plus haut")

	-- assises générées : une par espèce montable, valeurs plausibles
	local Assises = require("../src/ReplicatedStorage/Shared/Config/Assises")
	local n = 0
	for id, a in Assises do
		n += 1
		T.ok(a.up > 0.02 and a.up < 0.2 and a.large > 0.03 and a.large < 0.25, "assise plausible : " .. id)
	end
	T.ok(n > 50, "toutes les espèces montables ont une assise")
end
