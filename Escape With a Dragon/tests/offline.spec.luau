local O = require("../src/ReplicatedStorage/Shared/Logic/OfflineProgress")
local DN = require("../src/ReplicatedStorage/Shared/Logic/DayNight")
return function(T)
	local e = DN.EPOCH
	local eff = function(a, b)
		return DN.effectiveSeconds(a, b, 360, 300, 2)
	end
	local base = {
		lastSeen = e,
		now = e + 3600,
		maxSeconds = 43200,
		efficiency = 1,
		orbsPerSecond = 1,
		avgOrbValue = 10,
		lizardOrbsPerSecond = 10,
		collectorCapacity = 60,
		collectorStart = 0,
		effectiveSeconds = eff,
	}
	local r = O.compute(base)
	T.eq(r.orbsProduced, 4200, "1 h dont 10 min de nuit x2")
	T.eq(r.orbsSold, 4200)
	T.eq(r.moneyEarned, 42000)
	base.lizardOrbsPerSecond = 0
	r = O.compute(base)
	T.eq(r.moneyEarned, 0, "sans lézard rien n'est vendu")
	T.eq(r.collectorEnd, 60, "collecteur plafonné")
	-- reconnexion aussitôt : 250 orbes sauvegardées (habitats et vols compris) ne redescendent pas à 60
	local plein = table.clone(base)
	plein.collectorStart, plein.now = 250, e + 5
	T.eq(O.compute(plein).collectorEnd, 250, "orbes déjà au collecteur gardées")
	plein.now = e + 3600
	T.eq(O.compute(plein).collectorEnd, 250, "l'absence n'ajoute rien au-delà du plafond")
	plein.lizardOrbsPerSecond = 0.01
	T.eq(O.compute(plein).orbsSold, 36, "les lézards en vendent une partie")
	T.eq(O.compute(plein).collectorEnd, 214, "les orbes vendues ne sont pas remplacées au-delà du plafond")
	base.now = e - 1000
	r = O.compute(base)
	T.eq(r.elapsed, 0, "horloge reculée => 0")
	T.eq(r.orbsProduced, 0)
	base.now = e + 10 * 86400
	base.lizardOrbsPerSecond = 10
	r = O.compute(base)
	T.eq(r.elapsed, 43200, "plafond d'absence")
end
