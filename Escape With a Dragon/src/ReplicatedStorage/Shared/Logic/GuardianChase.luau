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

-- Refonte V2, phase 1 : variantes de la règle HORS DU BIOME du gardien, comparées en simulation et dans Studio.
-- Règle appliquée : GameConfig.Guardian.OutsideRule = "porte" (validée au CQ final de la phase 1).
--  * "actuelle"  : min(g, facteur × vitesse du joueur SANS œuf)                       (ancienne règle)
--  * "porte"     : min(g, OutsideCarryFactor × vitesse AVEC l'œuf) : l'œuf ralentit vraiment le voleur (APPLIQUÉE)
--  * "degressif" : min(g, vitesse du gardien du biome traversé) : il faiblit en s'éloignant de son territoire
--  * "endurance" : pleine vitesse pendant OutsideEnduranceSeconds hors de son biome, puis il abandonne (0)
export type OutsideParams = {
	rule: string,
	freeSpeed: number, -- vitesse du joueur sans œuf
	carrySpeed: number, -- vitesse réelle du porteur (avec l'œuf)
	outsideFactor: number,
	carryFactor: number,
	enduranceSeconds: number,
	secondsOutside: number,
	speedOfBiome: (number) -> number, -- vitesse du gardien d'un biome donné
}
function GuardianChase.outsideSpeed(
	guardianSpeed: number,
	biomeOfGuardian: number,
	biomeAtPos: number,
	o: OutsideParams
): number
	if biomeAtPos == biomeOfGuardian then
		return guardianSpeed
	end
	if o.rule == "porte" then
		return math.min(guardianSpeed, o.carryFactor * o.carrySpeed)
	elseif o.rule == "degressif" then
		return math.min(guardianSpeed, o.speedOfBiome(math.max(1, biomeAtPos)))
	elseif o.rule == "endurance" then
		return if o.secondsOutside < o.enduranceSeconds then guardianSpeed else 0
	end
	return math.min(guardianSpeed, o.freeSpeed * o.outsideFactor)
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

-- Équité à plusieurs (CQ phase 7) : chaque voleur d'un même biome a SON gardien. `targets` : cible de chaque corps de
-- gardien du biome (false = libre) ; `thieves` : porteurs poursuivables. Une poursuite en cours ne change jamais de
-- cible. Renvoie les nouvelles cibles et les voleurs encore sans gardien (un renfort apparaît pour chacun).
function GuardianChase.assign(targets: { any }, thieves: { any }): ({ any }, { any })
	local out, served = {}, {}
	for i, t in targets do
		local keep = t and not served[t] and table.find(thieves, t) ~= nil
		out[i] = if keep then t else false
		if keep then
			served[t] = true
		end
	end
	local waiting = {}
	for _, t in thieves do
		if not served[t] then
			served[t] = true
			local free = table.find(out, false)
			if free then
				out[free] = t
			else
				table.insert(waiting, t)
			end
		end
	end
	return out, waiting
end

-- CQ gardiens V3 (2026-12-12) : UN SEUL corps physique par biome (pas de copie du boss). Il garde sa cible tant
-- qu'elle reste poursuivable ; sinon il prend le voleur le plus proche de lui. Les autres attendent leur tour.
-- `dist[i]` : distance du gardien au voleur thieves[i].
function GuardianChase.pickSingle(current: any, thieves: { any }, dist: { number }): any
	if current and table.find(thieves, current) then
		return current
	end
	local best, bestD = nil, math.huge
	for i, t in thieves do
		if dist[i] < bestD then
			best, bestD = t, dist[i]
		end
	end
	return best
end

return GuardianChase
