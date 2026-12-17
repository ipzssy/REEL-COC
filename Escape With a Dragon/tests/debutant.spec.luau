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
	-- V253 (première expérience, objectifs du propriétaire) : 1re interaction < 10 s, 1er revenu < 30 s
	T.ok(r.jalons.caresse and r.jalons.caresse <= 10, "1re interaction (caresse) en moins de 10 s")
	T.ok(r.jalons.revenu <= 30, "1er revenu en moins de 30 s")
	local sans = Sim.debutant({ phase = 0, seed = 7, minutes = 30, vendMain = true, caresse = false })
	T.ok(sans.jalons.revenu and sans.jalons.revenu <= 35, "sans caresse : le dragon part quand même (revenu < 35 s)")
	-- sans déséquilibrer l'économie : le 1er lot avancé (une fois) change à peine le gain des 30 premières minutes.
	-- Une partie seule est chaotique (un œuf ramené plus tôt change toute la suite) : médianes de 18 parties
	-- (6 heures d'arrivée × 3 graines), comme tools/sim_debutant.
	local function mediane(premiere)
		local l = {}
		for _, phase in { 0, 60, 120, 180, 240, 300 } do
			for _, seed in { 7, 11, 29 } do
				local p =
					Sim.debutant({ phase = phase, seed = seed, minutes = 30, vendMain = true, premiere = premiere })
				table.insert(l, p.gagne)
			end
		end
		table.sort(l)
		return (l[9] + l[10]) / 2
	end
	local apres, avant = mediane(nil), mediane(false)
	T.ok(math.abs(apres - avant) <= 0.03 * avant, "gain médian sur 30 min : écart ≤ 3 % avec l'ancien début")
	-- lézards seuls : la nuit (60 s, arche fermée) laisse un temps mort par cycle — connu, documenté (ECONOMY.md)
	local l = Sim.debutant({ phase = 0, seed = 7, minutes = 30, vendMain = false })
	T.ok(#l.morts <= 6, "lézards seuls : au plus un temps mort par nuit")
	T.ok(l.gagne < r.gagne, "vendre à la main rapporte plus que les lézards seuls au début")
end
