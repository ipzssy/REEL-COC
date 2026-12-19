--!strict
-- V253 suite (2026-12-18) : sensations du vol en monture (« game feel »). Logique PURE (aucune API Roblox), testée par
-- tests/sensationsvol.spec.luau ; utilisée par Controllers/VolFx (physique, caméra) et Controllers/MountFx (ailes,
-- sons, effets). Valeurs PROVISOIRES : Config/Sensations. ÉCRIT, NON TESTÉ EN JEU.
--
-- Complète Shared/Logic/VolMonture (états, inertie, virages) sans le modifier :
--  * énergie de pente : un piqué accélère au-delà de la croisière, une montée ralentit ; l'excédent se dissipe en
--    douceur une fois à plat (jamais au-delà de élan × BonusPiqueMax ni de Vol.VitesseMax) ;
--  * ailes visibles : relances régulières en plané, battements plus rapides en élan, en montée et sur place ;
--  * caméra : regard cible derrière la monture, légèrement plongeant, décalé vers l'intérieur du virage ; suivi
--    suspendu quand le joueur tourne lui-même la caméra (souris, doigt, stick droit) puis repris progressivement ;
--  * champ de vision qui s'élargit avec la vitesse (vent), roulis de caméra borné ; « Réduire les animations » atténue.
-- Repère : cap = angle Y de CFrame.Angles(0, cap, 0) ; avant = (-sin cap, 0, -cos cap) ; cap croissant = virage à gauche.

local SensationsVol = {}

export type CfgVol = {
	GainPique: number,
	PerteMontee: number,
	BonusPiqueMax: number,
	PlancherMontee: number,
	RetourEnergie: number,
	PeriodeRelance: number,
	DureeRelance: number,
	CadenceRelance: number,
	CadenceElan: number,
	CadenceMontee: number,
	CadenceStationnaire: number,
	SeuilPiquePlane: number,
	TraineesVitesse: number,
	ForceBattementMin: number,
	ForceBattementMax: number,
	[string]: any,
}

export type CfgCamera = {
	Suivi: number,
	SuiviElan: number,
	Plongee: number,
	PlongeeTangage: number,
	Anticipation: number,
	AnticipationMax: number,
	RepriseApresControle: number,
	RepriseDuree: number,
	RoulisCamera: number,
	RoulisCameraMax: number,
	ChampBase: number,
	ChampElan: number,
	ChampPique: number,
	ReduireMouvements: number,
	[string]: any,
}

-- Coefficient de lissage exponentiel indépendant de la cadence d'images (0..1).
function SensationsVol.lissage(taux: number, dt: number): number
	if dt <= 0 or taux <= 0 then
		return 0
	end
	return 1 - math.exp(-taux * dt)
end

-- Écart d'angle le plus court de a vers b, dans ]-pi, pi].
function SensationsVol.ecart(a: number, b: number): number
	local d = (b - a) % (2 * math.pi)
	if d > math.pi then
		d -= 2 * math.pi
	end
	return d
end

-- ===== énergie de pente =====
-- Excédent de vitesse (studs/s, peut être négatif en montée) ajouté à la vitesse du modèle de vol.
-- vitesse : vitesse horizontale du modèle (VolMonture) ; vy : vitesse verticale (studs/s, < 0 en descente).
function SensationsVol.energie(
	excedent: number,
	vitesse: number,
	vy: number,
	dt: number,
	croisiere: number,
	elan: number,
	vitesseMax: number,
	cfg: CfgVol
): number
	if dt <= 0 then
		return excedent
	end
	local e = excedent
	if vy < -1 then
		e += cfg.GainPique * -vy * dt -- piqué : la gravité devient de la vitesse
	elseif vy > 1 then
		e -= cfg.PerteMontee * vy * dt -- montée : on paie l'altitude en vitesse
	end
	-- l'excédent se dissipe toujours un peu (plus franchement quand on vole à plat)
	local taux = if math.abs(vy) <= 1 then cfg.RetourEnergie else cfg.RetourEnergie * 0.25
	e -= e * SensationsVol.lissage(taux, dt)
	-- bornes : jamais plus vite que élan × bonus (ni que le plafond absolu), jamais sous le plancher de montée
	local haut = math.min(vitesseMax, elan * cfg.BonusPiqueMax)
	local bas = math.min(vitesse, croisiere * cfg.PlancherMontee)
	return math.clamp(e, math.min(0, bas - vitesse), math.max(0, haut - vitesse))
end

-- ===== ailes =====
-- Corrige l'animation proposée par VolMonture.animation pour garder des battements VISIBLES.
-- horloge : secondes (os.clock) ; elanTenu : l'élan est demandé ; montee : studs/s de montée de la selle.
function SensationsVol.ailes(
	anim: string,
	cadence: number,
	horloge: number,
	vy: number,
	vitesse: number,
	elanTenu: boolean,
	montee: number,
	cfg: CfgVol
): (string, number)
	if anim == "Plane" then
		if vy > cfg.SeuilPiquePlane and (horloge % cfg.PeriodeRelance) < cfg.DureeRelance then
			return "Vol", cfg.CadenceRelance -- relance : quelques battements amples
		end
		return "Plane", 1
	elseif anim == "Vol" then
		local c = cadence
		if elanTenu then
			c = math.max(c, cfg.CadenceElan)
		end
		if vy > montee * 0.4 then
			c = math.max(c, cfg.CadenceMontee)
		end
		if vitesse < 6 then
			c = math.max(c, cfg.CadenceStationnaire)
		end
		return "Vol", math.clamp(c, 0.6, 2.2)
	end
	return anim, cadence
end

-- Volume relatif d'un battement (CreatureSons.evenement) selon la cadence (plus vite = plus fort).
function SensationsVol.forceBattement(anim: string, cadence: number, cfg: CfgVol): number
	if anim == "Decollage" then
		return cfg.ForceBattementMax
	end
	local x = math.clamp((cadence - 0.7) / 1.3, 0, 1)
	return cfg.ForceBattementMin + (cfg.ForceBattementMax - cfg.ForceBattementMin) * x
end

-- Traînées au bout des ailes : en élan ou au-delà de TraineesVitesse × élan ; jamais en mouvements réduits ni avec
-- un profil graphique pauvre en particules.
function SensationsVol.trainees(
	vitesse: number,
	elan: number,
	elanTenu: boolean,
	reduit: boolean,
	particules: number,
	cfg: CfgVol
): boolean
	if reduit or particules < 0.5 then
		return false
	end
	return elanTenu and vitesse > 8 or vitesse >= cfg.TraineesVitesse * elan
end

-- ===== caméra =====
-- Champ de vision visé (degrés) : s'élargit avec la vitesse (vent) et un peu en piqué rapide.
function SensationsVol.champ(
	vitesse: number,
	croisiere: number,
	elan: number,
	vy: number,
	reduit: boolean,
	cfg: CfgCamera
): number
	local frac = math.clamp((vitesse - croisiere * 0.5) / math.max(1, elan - croisiere * 0.5), 0, 1.2)
	local pique = math.clamp((-vy - 15) / 15, 0, 1)
	local f = cfg.ChampBase + (cfg.ChampElan - cfg.ChampBase) * frac + cfg.ChampPique * pique
	if reduit then
		f = cfg.ChampBase + (f - cfg.ChampBase) * cfg.ReduireMouvements
	end
	return f
end

-- Regard visé (lacet, tangage en radians) : derrière la monture, plongeant, décalé vers l'intérieur du virage.
function SensationsVol.regard(
	cap: number,
	roulis: number,
	tangage: number,
	reduit: boolean,
	cfg: CfgCamera
): (number, number)
	local k = if reduit then cfg.ReduireMouvements else 1
	local anticipation = math.clamp(roulis * cfg.Anticipation * k, -cfg.AnticipationMax, cfg.AnticipationMax)
	local pitch = -cfg.Plongee + tangage * cfg.PlongeeTangage
	return cap + anticipation, math.clamp(pitch, -math.rad(60), math.rad(30))
end

-- Poids du suivi automatique (0..1) selon le temps écoulé depuis le dernier mouvement manuel de la caméra.
function SensationsVol.poidsSuivi(depuisControle: number, cfg: CfgCamera): number
	if depuisControle < cfg.RepriseApresControle then
		return 0
	end
	return math.clamp((depuisControle - cfg.RepriseApresControle) / math.max(0.01, cfg.RepriseDuree), 0, 1)
end

-- Taux de suivi (1/s) : plus franc à pleine vitesse.
function SensationsVol.tauxSuivi(vitesse: number, croisiere: number, elan: number, cfg: CfgCamera): number
	local frac = math.clamp((vitesse - croisiere) / math.max(1, elan - croisiere), 0, 1)
	return cfg.Suivi + (cfg.SuiviElan - cfg.Suivi) * frac
end

-- Un pas de suivi : rapproche (lacet, tangage) de la cible, par le plus court chemin, sans dépasser.
function SensationsVol.suivre(
	yaw: number,
	pitch: number,
	yawCible: number,
	pitchCible: number,
	k: number
): (number, number)
	local kk = math.clamp(k, 0, 1)
	return yaw + SensationsVol.ecart(yaw, yawCible) * kk, pitch + (pitchCible - pitch) * kk
end

-- Roulis de caméra (radians, autour de l'axe de visée) : une part bornée du roulis de la monture.
function SensationsVol.roulisCamera(roulis: number, reduit: boolean, cfg: CfgCamera): number
	local r = math.clamp(-roulis * cfg.RoulisCamera, -cfg.RoulisCameraMax, cfg.RoulisCameraMax)
	return if reduit then r * cfg.ReduireMouvements else r
end

-- Direction de visée -> (lacet, tangage) et inverse (même convention que le cap de VolMonture).
function SensationsVol.angles(lx: number, ly: number, lz: number): (number, number)
	local n = math.sqrt(lx * lx + ly * ly + lz * lz)
	if n < 1e-6 then
		return 0, 0
	end
	return math.atan2(-lx, -lz), math.asin(math.clamp(ly / n, -1, 1))
end

function SensationsVol.direction(yaw: number, pitch: number): (number, number, number)
	local c = math.cos(pitch)
	return -math.sin(yaw) * c, math.sin(pitch), -math.cos(yaw) * c
end

-- ===== V324 (point 14) : spectacle du vol. Valeurs : Config/Sensations.Spectacle =====
export type CfgSpectacle = {
	Reduction: { [string]: number },
	VentDebut: number,
	VentVolumeMin: number,
	VentVolumeMax: number,
	VentHauteurMin: number,
	VentHauteurMax: number,
	LignesDebut: number,
	LignesTaux: number,
	ElementTaux: number,
	ElementMin: number,
	SeuilPassage: number,
	RearmementPassage: number,
	DureeRepli: number,
	TeteVirage: number,
	TeteTangage: number,
	TeteMax: number,
	QueueAmplitude: number,
	QueueAmplitudeEffort: number,
	QueueFrequence: number,
	QueueVirage: number,
	[string]: any,
}

-- Niveau des effets de vitesse (0..1) : réglage « Effets visuels » (aucun / legers / complets, défaut complets),
-- « Réduire les animations », et part de particules du profil graphique (0..1).
function SensationsVol.niveauEffets(
	effets: string?,
	reduireAnimations: boolean,
	particules: number,
	cfg: CfgSpectacle
): number
	local r = cfg.Reduction
	local n = r[effets or "complets"] or r.complets or 1
	if reduireAnimations then
		n *= r.Animations or 1
	end
	return math.clamp(n * math.clamp(particules, 0, 1), 0, 1)
end

-- Fraction de vitesse (0..1) entre un seuil (fraction de l'élan) et l'élan.
function SensationsVol.fraction(vitesse: number, elan: number, debut: number): number
	local e = math.max(1, elan)
	return math.clamp((vitesse / e - debut) / math.max(0.01, 1 - debut), 0, 1)
end

-- Vent : (volume, hauteur) de la boucle sonore. Le volume n'est PAS réduit par le niveau d'effets (son), seulement
-- par le volume des effets du joueur, appliqué par l'appelant.
function SensationsVol.vent(vitesse: number, elan: number, enVol: boolean, cfg: CfgSpectacle): (number, number)
	if not enVol then
		return 0, cfg.VentHauteurMin
	end
	local f = SensationsVol.fraction(vitesse, elan, cfg.VentDebut)
	return cfg.VentVolumeMin + (cfg.VentVolumeMax - cfg.VentVolumeMin) * f,
		cfg.VentHauteurMin + (cfg.VentHauteurMax - cfg.VentHauteurMin) * f
end

-- Taux (particules/s) des lignes de vitesse et des particules élémentaires.
function SensationsVol.tauxEffets(
	vitesse: number,
	elan: number,
	enVol: boolean,
	niveau: number,
	cfg: CfgSpectacle
): (number, number)
	if not enVol or niveau <= 0 then
		return 0, 0
	end
	local lignes = cfg.LignesTaux * SensationsVol.fraction(vitesse, elan, cfg.LignesDebut) * niveau
	local f = math.clamp(vitesse / math.max(1, elan), 0, 1)
	local element = cfg.ElementTaux * (cfg.ElementMin + (1 - cfg.ElementMin) * f) * niveau
	return lignes, element
end

-- Effet de passage à grande vitesse : renvoie (armé, déclenché). Se déclenche au franchissement de SeuilPassage × élan
-- et ne se réarme qu'après être redescendu sous RearmementPassage × élan (pas de répétition en tremblant au seuil).
function SensationsVol.passage(arme: boolean, vitesse: number, elan: number, cfg: CfgSpectacle): (boolean, boolean)
	local f = vitesse / math.max(1, elan)
	if arme and f >= cfg.SeuilPassage then
		return false, true
	end
	if not arme and f < cfg.RearmementPassage then
		return true, false
	end
	return arme, false
end

-- Repli des pattes (0 = dépliées, 1 = repliées) : progressif après le décollage, dépliées pour se poser.
function SensationsVol.repliPattes(repli: number, etat: string, dt: number, cfg: CfgSpectacle): number
	local cible = if etat == "Vol" or etat == "Plane" then 1 else 0
	local pas = dt / math.max(0.05, cfg.DureeRepli)
	if repli < cible then
		return math.min(cible, repli + pas)
	end
	return math.max(cible, repli - pas)
end

-- Tête : (lacet, tangage) en radians ajoutés à l'animation. Elle regarde vers l'intérieur du virage et garde
-- l'horizon quand la monture pique ou monte.
function SensationsVol.tete(roulis: number, tangage: number, cfg: CfgSpectacle): (number, number)
	local lacet = math.clamp(roulis * cfg.TeteVirage, -cfg.TeteMax, cfg.TeteMax)
	local tang = math.clamp(-tangage * cfg.TeteTangage, -cfg.TeteMax, cfg.TeteMax)
	return lacet, tang
end

-- Queue : lacet (rad) du segment k (1 = base) : onde qui se propage vers la pointe, plus ample avec l'effort
-- (0..1), et contrepoids à l'opposé du virage.
function SensationsVol.queue(horloge: number, k: number, roulis: number, effort: number, cfg: CfgSpectacle): number
	local amp = cfg.QueueAmplitude + cfg.QueueAmplitudeEffort * math.clamp(effort, 0, 1)
	local onde = math.sin(horloge * cfg.QueueFrequence * 2 * math.pi - k * 0.9) * amp
	return onde - roulis * cfg.QueueVirage * (k / 3)
end

return SensationsVol
