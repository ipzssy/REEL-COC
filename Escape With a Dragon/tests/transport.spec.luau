-- CQ final phase 1 : indicateur « les lézards ne suivent plus la production » (Shared/Logic/Transport).
local T = require("../src/ReplicatedStorage/Shared/Logic/Transport")

return function(t)
	-- capacité 10, vitesse 8, trajet 40 studs : 5 s par aller, cycle 10,5 s -> 57,1 orbes/min
	t.ok(math.abs(T.debitMin(10, 8, 1, 40) - 10 * 60 / 10.5) < 1e-9, "débit d'un lézard")
	t.ok(T.debitMin(10, 8, 1.5, 40) > T.debitMin(10, 8, 1, 40), "l'amélioration de vitesse augmente le débit")
	t.eq(T.etat(0, 0), "ok", "aucune production : rien à signaler")
	t.eq(T.etat(100, 99), "deborde", "transport insuffisant")
	t.eq(T.etat(100, 110), "juste", "moins de 15 % de marge")
	t.eq(T.etat(100, 120), "ok", "marge confortable")
end
