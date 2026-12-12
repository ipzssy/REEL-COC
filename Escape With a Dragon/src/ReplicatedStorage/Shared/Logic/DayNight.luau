--!strict
-- Cycle jour/nuit DÉTERMINISTE dérivé de l'heure serveur (os.time / workspace:GetServerTimeNow()).
-- Tous les serveurs partagent le même cycle ; le calcul hors connexion réutilise exactement ces fonctions.
-- Jour = [0, daySeconds[, Nuit = [daySeconds, cycleSeconds[.

local DayNight = {}

DayNight.EPOCH = 1_767_225_600 -- 2026-01-01 00:00 UTC, ancre arbitraire du cycle

export type State = { isNight: boolean, phaseTime: number, timeLeft: number, cycleIndex: number }

function DayNight.state(t: number, cycle: number, day: number): State
	local rel = t - DayNight.EPOCH
	local cycleIndex = math.floor(rel / cycle)
	local phaseTime = rel - cycleIndex * cycle
	local isNight = phaseTime >= day
	local timeLeft = if isNight then cycle - phaseTime else day - phaseTime
	return { isNight = isNight, phaseTime = phaseTime, timeLeft = timeLeft, cycleIndex = cycleIndex }
end

-- Admin (phase 9, monde.cycle) : « jour » / « nuit » imposés, sinon l'état du cycle normal. Temps restant figé à 0.
function DayNight.forced(s: State, force: any): State
	if force ~= "jour" and force ~= "nuit" then
		return s
	end
	return { isNight = force == "nuit", phaseTime = s.phaseTime, timeLeft = 0, cycleIndex = s.cycleIndex }
end

-- Nombre de secondes de NUIT comprises dans [t0, t1].
function DayNight.nightOverlap(t0: number, t1: number, cycle: number, day: number): number
	if t1 <= t0 then
		return 0
	end
	local night = cycle - day
	local function cumulative(t: number): number -- secondes de nuit entre EPOCH et t
		local rel = t - DayNight.EPOCH
		local k = math.floor(rel / cycle)
		local phase = rel - k * cycle
		return k * night + math.max(0, phase - day)
	end
	return cumulative(t1) - cumulative(t0)
end

-- Secondes "effectives" entre t0 et t1 quand la nuit multiplie la vitesse par nightMult.
function DayNight.effectiveSeconds(t0: number, t1: number, cycle: number, day: number, nightMult: number): number
	if t1 <= t0 then
		return 0
	end
	return (t1 - t0) + (nightMult - 1) * DayNight.nightOverlap(t0, t1, cycle, day)
end

return DayNight
