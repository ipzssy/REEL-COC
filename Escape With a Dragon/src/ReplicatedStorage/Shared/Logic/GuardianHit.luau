--!strict
-- CQ V5 : la capture par un gardien suit sa silhouette (boîte orientée du corps) et non plus un rayon
-- autour de son centre. Logique pure (testée par tests/guardianhit.spec.luau).

local GuardianHit = {}

-- Distance d'un point (exprimé dans le repère local de la boîte) à une boîte centrée de demi-tailles hx, hy, hz.
-- 0 si le point est dans la boîte.
function GuardianHit.distanceToBox(x: number, y: number, z: number, hx: number, hy: number, hz: number): number
	local dx = math.max(math.abs(x) - hx, 0)
	local dy = math.max(math.abs(y) - hy, 0)
	local dz = math.max(math.abs(z) - hz, 0)
	return math.sqrt(dx * dx + dy * dy + dz * dz)
end

-- Taille de la hitbox d'un gardien selon son biome (longueur du corps L ; largeur et hauteur proportionnelles).
function GuardianHit.bodySize(biome: number, baseLength: number, perBiome: number): (number, number, number)
	local l = baseLength + perBiome * (biome - 1)
	return l * 0.42, l * 0.32, l
end

return GuardianHit
