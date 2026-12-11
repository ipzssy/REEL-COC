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

-- Décision utilisateur (2026-12-11) : UN SEUL gardien par joueur, celui du biome d'où vient l'œuf transporté. Il se
-- lance dès le vol, même si le porteur a déjà quitté son biome ; jamais au village (0).
function GuardianChase.canAcquire(guardianBiome: number, eggBiome: number, targetBiome: number): boolean
	return eggBiome == guardianBiome and targetBiome ~= 0
end

return GuardianChase
