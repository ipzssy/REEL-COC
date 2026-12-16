--!strict
-- Phase 3, lot 3 : inclinaison d'une créature volante dans les virages (roulis proportionnel à la vitesse de
-- rotation, lissé). Logique pure, testée par tests/inclinaison.spec.luau. Angles en radians ; un cap qui augmente
-- (virage à gauche vu du dessus) donne un roulis positif (aile gauche vers le bas autour de l'axe avant -Z).

local Inclinaison = {}

Inclinaison.GAIN = 0.4 -- radians de roulis par radian/seconde de rotation (PROVISOIRE)
Inclinaison.MAX = math.rad(35) -- dragon en vol libre (PROVISOIRE)
Inclinaison.MAX_MONTURE = math.rad(16) -- monture : le cavalier reste droit, inclinaison plus discrète (PROVISOIRE)
Inclinaison.LISSAGE = 5 -- vitesse de retour vers la cible (1/s)
Inclinaison.DT_MAX = 0.5 -- au-delà (image sautée, modèle réapparu), on ne déduit aucune rotation

-- Écart le plus court de a vers b, dans ]-pi, pi].
function Inclinaison.ecart(a: number, b: number): number
	local d = (b - a) % (2 * math.pi)
	if d > math.pi then
		d -= 2 * math.pi
	end
	return d
end

-- Roulis suivant : `actif` faux (au sol, posé) ramène doucement à plat.
function Inclinaison.suivante(
	roulis: number,
	capPrec: number,
	cap: number,
	dt: number,
	actif: boolean,
	max: number?
): number
	if dt <= 0 then
		return roulis
	end
	local limite = max or Inclinaison.MAX
	local cible = 0
	if actif and dt <= Inclinaison.DT_MAX then
		cible = math.clamp(Inclinaison.ecart(capPrec, cap) / dt * Inclinaison.GAIN, -limite, limite)
	end
	return roulis + (cible - roulis) * math.min(1, math.min(dt, Inclinaison.DT_MAX) * Inclinaison.LISSAGE)
end

return Inclinaison
