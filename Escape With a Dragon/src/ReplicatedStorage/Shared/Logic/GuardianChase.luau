--!strict
-- Règles pures de la poursuite (phase 7, correction validée) : un gardien poursuit son voleur jusqu'à l'entrée du
-- village ; hors de son biome sa vitesse est plafonnée selon la vitesse du joueur sans œuf.
local GuardianChase = {}

-- Vitesse effective du gardien. biomeOfGuardian : son biome ; biomeAtPos : biome où il se trouve (0 = village).
function GuardianChase.speed(
	guardianSpeed: number,
	biomeOfGuardian: number,
	biomeAtPos: number,
	playerFreeSpeed: number,
	outsideFactor: number
): number
	if biomeAtPos == biomeOfGuardian then
		return guardianSpeed
	end
	return math.min(guardianSpeed, playerFreeSpeed * outsideFactor)
end

-- La poursuite continue tant que la cible porte l'œuf hors du village (biome ~= 0).
function GuardianChase.keepsTarget(targetCarrying: boolean, targetBiome: number): boolean
	return targetCarrying and targetBiome ~= 0
end

-- Une cible n'est ACQUISE que dans le biome du gardien et à portée de détection.
function GuardianChase.canAcquire(guardianBiome: number, playerBiome: number, distance: number, aggro: number): boolean
	return playerBiome == guardianBiome and distance < aggro
end

return GuardianChase
