-- CQ V5 : équilibrage expérimental F4 et retour arrière vers l'ancien réglage.
local E = require("../src/ReplicatedStorage/Shared/Logic/Economy")
local GC = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
return function(T)
	local B = GC.Balance
	T.eq(B.Active, "F4", "F4 actif")
	local f4, old = B.Profiles.F4, B.Profiles.Ancien
	T.eq(E.guardianSpeed(14, f4.GuardianSpeedPerBiome, 12), 30.5, "gardien du biome 12 : 30,5")
	T.eq(E.guardianSpeed(14, old.GuardianSpeedPerBiome, 12), 31.6, "ancien biome 12 : 31,6")
	-- plancher : la force réduit de moitié au plus
	T.near(E.carryFloor(0.18, 0, 50, 0.5), 0.18, 1e-9, "Gros sans force : 18 %")
	T.near(E.carryFloor(0.18, 50, 50, 0.5), 0.09, 1e-9, "Gros, force max : 9 %")
	T.near(E.carryFloor(0.18, 99, 50, 0.5), 0.09, 1e-9, "jamais sous 50 %")
	T.near(E.carryFloor(0.18, 25, 50, 0.5), 0.135, 1e-9, "force à moitié")
	-- facteur final : le plancher s'applique même si la force efface le poids
	T.near(E.carrySpeedFactorF(16, 1000, 0.035, 0.45, 0.18, 50, 50, 0.5), 0.91, 1e-9, "très fort : 91 %")
	T.near(E.carrySpeedFactorF(2, 1000, 0.035, 0.45, 0, 50, 50, 0.5), 1, 1e-9, "Petit : aucun plancher")
	T.near(E.carrySpeedFactorF(16, 0, 0.035, 0.45, 0.18, 0, 50, 0.5), 0.45, 1e-9, "faible : plancher du poids d'abord")
	-- l'écart entre tailles ne disparaît jamais au maximum
	local petit = E.carrySpeedFactorF(2, 1000, 0.035, 0.45, f4.CarryFloor.Petit, 50, 50, 0.5)
	local gros = E.carrySpeedFactorF(16, 1000, 0.035, 0.45, f4.CarryFloor.Gros, 50, 50, 0.5)
	T.ok(petit - gros > 0.08, "écart petit/gros conservé au maximum")
	-- retour arrière : l'ancien profil redonne exactement l'ancienne formule
	for _, kg in { 2, 4, 7, 11, 16 } do
		for _, s in { 0, 10, 40, 100 } do
			T.eq(
				E.carrySpeedFactorF(kg, s, 0.035, 0.45, old.CarryFloor.Gros or 0, 50, 50, old.FloorStrengthRelief),
				E.carrySpeedFactor(kg, s, 0.035, 0.45),
				"ancien réglage identique"
			)
		end
	end
	for _, id in { "Petit", "Moyen", "DemiGrand", "Grand", "Gros" } do
		T.ok(f4.CarryFloor[id] ~= nil, "plancher défini : " .. id)
	end
end
