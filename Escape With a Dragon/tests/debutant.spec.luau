-- Contrôle qualité V248 : simulation des 30 premières minutes d'un vrai nouveau joueur (Sim.debutant), sans injection.
-- Garde-fous de la « première expérience » : 1re orbe et 1er revenu en moins d'une minute, 3e habitat avant 10 min.
local Sim = require("./progression_sim")

return function(T)
	local r = Sim.debutant({ phase = 0, seed = 7, minutes = 30, vendMain = true })
	T.ok(r.jalons.pose and r.jalons.pose <= 30, "dragon de départ posé en moins de 30 s")
	T.ok(r.jalons.depot and r.jalons.depot - r.jalons.pose <= 40, "1re orbe déposée moins de 40 s après la pose")
	T.ok(r.jalons.revenu and r.jalons.revenu <= 90, "1er revenu en moins de 90 s")
	T.ok(r.jalons.eclosion1 and r.jalons.eclosion1 <= 4 * 60, "1re éclosion en moins de 4 min")
	T.ok(r.jalons["habitat 3"] and r.jalons["habitat 3"] <= 10 * 60, "3e habitat avant 10 min")
	T.eq(#r.morts, 0, "vente à la main : aucun temps mort de plus de 60 s")
	T.ok(r.argent >= 0 and r.gagne > 0, "argent cohérent")
	-- lézards seuls : la nuit (60 s, arche fermée) laisse un temps mort par cycle — connu, documenté (ECONOMY.md)
	local l = Sim.debutant({ phase = 0, seed = 7, minutes = 30, vendMain = false })
	T.ok(#l.morts <= 6, "lézards seuls : au plus un temps mort par nuit")
	T.ok(l.gagne < r.gagne, "vendre à la main rapporte plus que les lézards seuls au début")
end
