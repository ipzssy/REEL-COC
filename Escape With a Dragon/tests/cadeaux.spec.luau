local Cadeaux = require("../src/ReplicatedStorage/Shared/Logic/Cadeaux")
local CFG = require("../src/ReplicatedStorage/Shared/Config/Cadeaux")

return function(T)
	local J = CFG.DureeJour
	local e = Cadeaux.nouveau()
	T.ok(Cadeaux.disponible(e, 10 * J, CFG), "premier cadeau disponible")
	local r, p = Cadeaux.reclamer(e, 10 * J + 5, 0, CFG)
	T.eq(r, 1, "jour 1")
	T.eq(p, 150, "montant du jour 1")
	local r2 = Cadeaux.reclamer(e, 10 * J + 3000, 0, CFG)
	T.eq(r2, nil, "jamais deux fois le même jour")
	T.ok(not Cadeaux.disponible(e, 11 * J - 1, CFG), "pas avant minuit UTC")
	T.eq((Cadeaux.reclamer(e, 11 * J, 0, CFG)), 2, "lendemain : jour 2")
	-- absence de 5 jours : aucune perte, on reprend au jour 3
	T.eq((Cadeaux.reclamer(e, 16 * J, 0, CFG)), 3, "absence : la série continue")
	for k = 4, 7 do
		T.eq((Cadeaux.reclamer(e, (13 + k) * J, 0, CFG)), k, "jour " .. k)
	end
	T.eq((Cadeaux.reclamer(e, 30 * J, 0, CFG)), 1, "après le 7e, le cycle recommence")
	T.eq(Cadeaux.montant(7, 2, CFG), 4000, "renaissances : montant augmenté")
end
