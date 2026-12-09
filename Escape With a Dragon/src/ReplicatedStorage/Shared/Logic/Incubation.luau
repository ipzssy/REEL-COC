--!strict
-- Durées d'incubation et progression. PUR, testé avec Lune.
-- Interpolation géométrique entre la durée "petit" et "gros" selon le facteur t de la taille.

local Incubation = {}

function Incubation.duration(smallSeconds: number, bigSeconds: number, sizeT: number): number
	local t = math.clamp(sizeT, 0, 1)
	return math.floor(smallSeconds * (bigSeconds / smallSeconds) ^ t + 0.5)
end

-- Travail accompli entre startedAt et now (secondes effectives, nuit accélérée).
-- effectiveSeconds est injecté (DayNight.effectiveSeconds partiellement appliqué) pour rester pur.
function Incubation.progress(
	startedAt: number,
	now: number,
	required: number,
	effectiveSeconds: (number, number) -> number
): (number, boolean)
	if now <= startedAt then
		return 0, false
	end
	local done = effectiveSeconds(startedAt, now)
	local ratio = math.clamp(done / required, 0, 1)
	return ratio, ratio >= 1
end

-- Instant (horloge réelle) auquel l'œuf sera prêt, par recherche dichotomique (la nuit rend la relation non linéaire).
function Incubation.readyAt(startedAt: number, required: number, effectiveSeconds: (number, number) -> number): number
	local lo, hi = startedAt, startedAt + required
	for _ = 1, 40 do
		local mid = (lo + hi) / 2
		if effectiveSeconds(startedAt, mid) >= required then
			hi = mid
		else
			lo = mid
		end
	end
	return math.ceil(hi)
end

return Incubation
