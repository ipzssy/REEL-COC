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

-- Audit F3 : pression du gardien. `ecart` : studs entre son corps et le porteur ; `porteur` : vitesse du porteur.
-- Loin derrière un voleur plus rapide que lui, il sprinte ; près de lui, il retrouve sa vitesse. Il ne dépasse donc
-- jamais un voleur qui court sans s'arrêter. Un gardien déjà plus rapide que son voleur garde sa vitesse.
-- Proche et Loin : secondes de course du gardien (écart / vitesse).
export type Pression = { Proche: number, Loin: number, Facteur: number, SprintMax: number }
function GuardianChase.pression(vitesse: number, ecart: number, porteur: number, p: Pression): number
	if vitesse >= porteur * 1.05 then
		return vitesse
	end
	local sprint = math.max(vitesse, math.min(p.Facteur * porteur, p.SprintMax * vitesse))
	local x = math.clamp((ecart / math.max(1, vitesse) - p.Proche) / math.max(0.1, p.Loin - p.Proche), 0, 1)
	return vitesse + (sprint - vitesse) * x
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

-- Audit F206 : un gardien ne dépasse jamais le fond de son biome. Un voleur enfui plus loin le bloquait à la frontière :
-- poursuite affichée sans fin, et plus aucun autre voleur du biome n'était poursuivi. Il abandonne donc `abandon` studs
-- derrière la frontière, et repart dès que le voleur rentre dans le biome. Le fond est vers les z négatifs.
-- F318, F338 : `abandon` suit ce qu'il peut attraper (la moitié de son corps, puis sa distance de capture, depuis l'endroit
-- où son centre s'arrête, ARRET_FOND studs avant la frontière), plus une marge.
GuardianChase.ARRET_FOND = 4
function GuardianChase.abandonFond(longueurCorps: number, capture: number, marge: number): number
	return longueurCorps / 2 + capture - GuardianChase.ARRET_FOND + marge
end

function GuardianChase.aPortee(z: number, fond: number, dejaPoursuivi: boolean, abandon: number): boolean
	return z >= fond - (if dejaPoursuivi then abandon else 0)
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

-- ===== Corrections du propriétaire §0.5 (2026-12-16 nuit) : gardien volant =====
-- Règle R5 retenue après simulation (tools/sim_poursuite_aerienne.py, VOL_MONTURE.md) ; valeurs : Config/Vol.Gardien.
export type AirParams = {
	DelaiDecollage: number,
	HauteurDecollage: number,
	DelaiAtterrissage: number,
	FacteurAir: number,
	PorteAir: number,
}

-- Décolle quand la cible vole depuis assez longtemps ET se trouve hors de portée d'un gardien au sol.
-- voleDepuis : secondes depuis que la cible vole (nil : elle ne vole pas) ; hauteur : studs au-dessus du sol.
function GuardianChase.doitDecoller(voleDepuis: number?, hauteur: number, p: AirParams): boolean
	return voleDepuis ~= nil and voleDepuis >= p.DelaiDecollage and hauteur > p.HauteurDecollage
end

-- Se pose quand la cible est posée (ou volant bas) depuis assez longtemps : la poursuite continue au sol.
function GuardianChase.doitAtterrir(basseDepuis: number?, p: AirParams): boolean
	return basseDepuis ~= nil and basseDepuis >= p.DelaiAtterrissage
end

-- Vitesse en l'air : FacteurAir × sa vitesse au sol dans son biome ; hors de son biome, règle « porte » appliquée à la
-- vitesse de vol du porteur (avec l'œuf).
function GuardianChase.airSpeed(
	groundSpeed: number,
	biomeOfGuardian: number,
	biomeAtPos: number,
	carrierAirSpeed: number,
	p: AirParams
): number
	local ga = groundSpeed * p.FacteurAir
	if biomeAtPos == biomeOfGuardian then
		return ga
	end
	return math.min(ga, p.PorteAir * carrierAirSpeed)
end

-- Altitude visée : celle de la cible, jamais au-dessus du plafond de l'espace aérien (moins une marge et sa
-- demi-hauteur), jamais sous le sol.
function GuardianChase.altitudeVisee(cibleY: number, sol: number, plafond: number, marge: number, demi: number): number
	return math.clamp(cibleY, sol + demi, math.max(sol + demi, plafond - marge - demi))
end

-- Évitement d'obstacles en l'air (sans Pathfinding) : parmi des directions candidates sondées par des rayons
-- (`libre` : distance dégagée, `portee` : longueur du rayon), choisit la meilleure : dégagée ET proche de la direction
-- voulue. Renvoie l'indice du candidat retenu (1 = tout droit si rien ne gêne).
export type Candidat = { x: number, y: number, z: number, libre: number }
function GuardianChase.choisirDirection(
	candidats: { Candidat },
	vx: number,
	vy: number,
	vz: number,
	portee: number
): number
	local n = math.sqrt(vx * vx + vy * vy + vz * vz)
	if n < 1e-6 then
		return 1
	end
	vx, vy, vz = vx / n, vy / n, vz / n
	local meilleur, score = 1, -math.huge
	for i, c in candidats do
		local dot = c.x * vx + c.y * vy + c.z * vz
		local degage = math.clamp(c.libre / math.max(portee, 1), 0, 1)
		-- un chemin bouché ne vaut rien ; à dégagement égal, on garde la direction voulue
		local s = if degage >= 1 then 2 + dot else degage * 2 + dot * 0.5 - 1
		if s > score then
			meilleur, score = i, s
		end
	end
	return meilleur
end

return GuardianChase
