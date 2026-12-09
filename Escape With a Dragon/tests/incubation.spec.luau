local I = require("../src/ReplicatedStorage/Shared/Logic/Incubation")
local DN = require("../src/ReplicatedStorage/Shared/Logic/DayNight")
return function(T)
	T.eq(I.duration(15, 300, 0), 15, "petit commun")
	T.eq(I.duration(15, 300, 1), 300, "gros commun")
	local mid = I.duration(15, 300, 0.5)
	T.ok(mid > 15 and mid < 300, "interpolé")
	T.eq(mid, 67, "géométrique sqrt(15*300)")
	local eff = function(a, b)
		return DN.effectiveSeconds(a, b, 360, 300, 2)
	end
	local e = DN.EPOCH
	local r, done = I.progress(e, e + 150, 300, eff)
	T.near(r, 0.5, 1e-9)
	T.eq(done, false)
	r, done = I.progress(e, e + 360, 300, eff)
	T.eq(done, true, "prêt")
	-- départ au début de la nuit : 300 s requis, la nuit (60 s) vaut 120 s => prêt à 60 + 180 = 240 s
	T.eq(I.readyAt(e + 300, 300, eff), e + 300 + 240, "readyAt avec nuit")
	r = I.progress(e + 100, e + 50, 300, eff)
	T.eq(r, 0, "horloge reculée")
end
