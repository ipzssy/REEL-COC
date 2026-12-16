local I = require("../src/ReplicatedStorage/Shared/Logic/Inclinaison")
return function(T)
	-- écart le plus court, y compris en passant par ±pi
	T.ok(math.abs(I.ecart(0, 0.5) - 0.5) < 1e-9, "écart simple")
	T.ok(math.abs(I.ecart(3.0, -3.0) - (2 * math.pi - 6)) < 1e-9, "écart à travers pi")
	T.ok(math.abs(I.ecart(0, -0.2) + 0.2) < 1e-9, "écart négatif")
	-- virage à gauche régulier : roulis positif, converge vers la cible
	local r = 0
	for _ = 1, 120 do
		r = I.suivante(r, 0, 0.5 / 60, 1 / 60, true) -- 0,5 rad/s
	end
	T.ok(math.abs(r - 0.2) < 0.01, "converge vers 0,5 × 0,4 = 0,2 rad")
	-- virage serré : borné
	r = 0
	for _ = 1, 120 do
		r = I.suivante(r, 0, 0.1, 1 / 60, true) -- 6 rad/s
	end
	T.ok(math.abs(r - I.MAX) < 0.01, "plafonné à MAX")
	r = 0
	for _ = 1, 120 do
		r = I.suivante(r, 0, -0.1, 1 / 60, true, I.MAX_MONTURE)
	end
	T.ok(math.abs(r + I.MAX_MONTURE) < 0.01, "virage à droite, plafond monture")
	-- posé : retour à plat
	for _ = 1, 120 do
		r = I.suivante(r, 0, 0.1, 1 / 60, false)
	end
	T.ok(math.abs(r) < 0.01, "inactif : revient à plat")
	-- image sautée : pas de rotation déduite d'un grand dt
	T.eq(I.suivante(0, 0, 3, 2, true), 0, "dt trop grand : pas de roulis")
	T.eq(I.suivante(0.3, 0, 1, 0, true), 0.3, "dt nul : inchangé")
end
