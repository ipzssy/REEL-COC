--!strict
-- Refonte V2, phase 1 : contrôle serveur des déplacements anormaux (logique pure, tests/movecheck.spec).
--
-- Principe : AUCUNE sanction automatique. Le serveur
-- 1) compare la vitesse horizontale mesurée à la vitesse que LUI a donnée au personnage (Humanoid.WalkSpeed côté
--    serveur, monture et bonus compris), avec une large tolérance (latence, pentes, sauts, poussées physiques) ;
-- 2) ne retient un signalement qu'après plusieurs mesures consécutives trop rapides (un pic isolé est ignoré) ;
-- 3) refuse seulement le GAIN d'une action importante impossible (un œuf rapporté plus vite que la vitesse maximale
--    ne le permet) : l'œuf retourne au nid, le joueur n'est ni expulsé ni pénalisé.
-- Les téléportations faites par le jeu (réapparition, retour à la base, commandes d'administration) produisent des
-- « sauts » : ils sont comptés à titre d'information seulement.

local MoveCheck = {}

MoveCheck.Tolerance = 1.5 -- PROVISOIRE : vitesse mesurée admise = WalkSpeed × 1,5 + marge
MoveCheck.MarginStuds = 6 -- PROVISOIRE : studs/s ajoutés (poussées, glissades, chute en pente)
MoveCheck.JumpStuds = 60 -- au-delà, un déplacement d'un seul pas est une téléportation (comptée, pas jugée)
MoveCheck.ConsecutiveForFlag = 3 -- mesures trop rapides consécutives avant un signalement
MoveCheck.EggTolerance = 1.5 -- PROVISOIRE : marge sur le temps minimal d'un retour au village avec un œuf

export type Verdict = "ok" | "rapide" | "saut"

-- §0.4 (vol en monture) : contrôle 3D. Seule la MONTÉE est jugée (la chute et le piqué relèvent de la gravité).
MoveCheck.UpTolerance = 1.5 -- PROVISOIRE
MoveCheck.UpMarginStuds = 20 -- PROVISOIRE : un saut à pied (≈ 14 studs/s en moyenne sur 0,5 s) reste « ok »

function MoveCheck.allowedUp(maxClimb: number): number
	return math.max(maxClimb, 0) * MoveCheck.UpTolerance + MoveCheck.UpMarginStuds
end

function MoveCheck.allowedSpeed(walkSpeed: number): number
	return math.max(walkSpeed, 0) * MoveCheck.Tolerance + MoveCheck.MarginStuds
end

-- Un pas de mesure : distance horizontale parcourue (studs) pendant dt secondes.
function MoveCheck.judgeStep(distance: number, dt: number, walkSpeed: number): Verdict
	if dt <= 0 then
		return "ok"
	end
	if distance > MoveCheck.JumpStuds then
		return "saut"
	end
	if distance / dt > MoveCheck.allowedSpeed(walkSpeed) then
		return "rapide"
	end
	return "ok"
end

-- Un pas de mesure en 3D : horizontal (studs), up (studs gagnés en hauteur, négatif en descente), pendant dt.
-- maxHorizontal : vitesse donnée par le serveur (WalkSpeed à pied, élan de vol en vol) ; maxClimb : montée permise
-- (0 à pied, montée de la selle en vol).
function MoveCheck.judgeStep3D(
	horizontal: number,
	up: number,
	dt: number,
	maxHorizontal: number,
	maxClimb: number
): Verdict
	if dt <= 0 then
		return "ok"
	end
	if math.sqrt(horizontal * horizontal + up * up) > MoveCheck.JumpStuds then
		return "saut"
	end
	if horizontal / dt > MoveCheck.allowedSpeed(maxHorizontal) or up / dt > MoveCheck.allowedUp(maxClimb) then
		return "rapide"
	end
	return "ok"
end

export type Tracker = { streak: number, flags: number, jumps: number }

function MoveCheck.newTracker(): Tracker
	return { streak = 0, flags = 0, jumps = 0 }
end

-- Met à jour le suivi ; renvoie vrai quand un NOUVEAU signalement est levé.
function MoveCheck.feed(t: Tracker, verdict: string): boolean
	if verdict == "saut" then
		t.jumps += 1
		t.streak = 0
		return false
	end
	if verdict == "rapide" then
		t.streak += 1
		if t.streak == MoveCheck.ConsecutiveForFlag then
			t.flags += 1
			return true
		end
		return false
	end
	t.streak = 0
	return false
end

-- Temps minimal plausible pour rapporter un œuf : distance en ligne droite (borne basse du vrai trajet) à la
-- vitesse maximale autorisée, avec tolérance.
function MoveCheck.minEggSeconds(distance: number, maxSpeed: number): number
	if maxSpeed <= 0 then
		return 0
	end
	return distance / (maxSpeed * MoveCheck.EggTolerance)
end

function MoveCheck.eggPlausible(distance: number, elapsed: number, maxSpeed: number): boolean
	return elapsed >= MoveCheck.minEggSeconds(distance, maxSpeed)
end

return MoveCheck
