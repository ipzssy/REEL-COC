--!strict
-- Niveaux de détail du vortex de Rebirth (refonte V253) : logique pure, sans API Roblox, testée par
-- tests/vortexlod.spec.luau. VortexFx (client) s'en sert pour :
--   * choisir le niveau selon la distance à la caméra, avec HYSTÉRÉSIS (pas de clignotement à la limite) ;
--   * savoir si le vortex est hors du champ de la caméra (animation et particules en pause) ;
--   * construire le PLAN d'un vortex (nombre de Beam, de particules, lumière) : le budget est vérifié par les tests.
-- Le plan ne dépend QUE du stade de Rebirth et du niveau : deux vortex d'un même stade sont identiques.

local VortexLod = {}

VortexLod.COMPLET = 0 -- de près : tourbillon complet
VortexLod.ALLEGE = 1 -- distance moyenne (ou effets réduits)
VortexLod.LEGER = 2 -- au loin (ou profil graphique faible) : quelques Beam
VortexLod.MINIMAL = 3 -- très loin : quasi rien

export type Plan = {
	bras: number, -- bras lumineux en spirale (coque extérieure)
	segmentsBras: number, -- Beam par bras (arcs de Bézier lisses)
	interieur: number, -- bras sombres de la gorge (1 Beam chacun)
	gorge: number, -- colonne sombre centrale prolongée par la queue (1 Beam)
	queue: number, -- filament lumineux de la queue (1 Beam)
	bord: number, -- anneau lumineux du sommet (2 demi-cercles)
	eclair: number, -- Beam réutilisé pour les éclairs (stades à éclairs)
	particules: number, -- émetteurs de particules
	lumiere: number, -- PointLight
	orbiteurs: boolean, -- orbes en orbite des stades avancés
}

-- Nombre de bras lumineux selon le nombre de filaments du stade (VortexStages.strands : 3 à 8)
function VortexLod.brasDuStade(strands: number): number
	return if strands >= 5 then 4 else 3
end

-- Plan d'un vortex pour un niveau et un stade (filaments, éclairs). PROVISOIRE : valeurs à juger en jeu.
function VortexLod.plan(niveau: number, strands: number, eclairs: boolean): Plan
	local bras = VortexLod.brasDuStade(strands)
	if niveau <= VortexLod.COMPLET then
		return {
			bras = bras,
			segmentsBras = 2,
			interieur = 2,
			gorge = 1,
			queue = 1,
			bord = 2,
			eclair = if eclairs then 1 else 0,
			particules = 3,
			lumiere = 1,
			orbiteurs = true,
		}
	elseif niveau == VortexLod.ALLEGE then
		return {
			bras = math.min(bras, 3),
			segmentsBras = 2,
			interieur = 0,
			gorge = 1,
			queue = 1,
			bord = 2,
			eclair = 0,
			particules = 1,
			lumiere = 0,
			orbiteurs = true,
		}
	elseif niveau == VortexLod.LEGER then
		return {
			bras = 2,
			segmentsBras = 2,
			interieur = 0,
			gorge = 1,
			queue = 0,
			bord = 0,
			eclair = 0,
			particules = 0,
			lumiere = 0,
			orbiteurs = false,
		}
	end
	return {
		bras = 0,
		segmentsBras = 0,
		interieur = 0,
		gorge = 1,
		queue = 0,
		bord = 0,
		eclair = 0,
		particules = 0,
		lumiere = 0,
		orbiteurs = false,
	}
end

-- Nombre total de Beam d'un plan
function VortexLod.beams(p: Plan): number
	return p.bras * p.segmentsBras + p.interieur + p.gorge + p.queue + p.bord + p.eclair
end

-- Seuils de distance (studs) : niveau k dès que la distance atteint seuils[k].
-- proche = GraphicsProfile.vortexNear (0 = jamais complet) ; leger, minimal : distances PROVISOIRES.
function VortexLod.seuils(proche: number, leger: number, minimal: number): { number }
	local a = math.max(0, proche)
	local b = math.max(a, leger)
	local c = math.max(b, minimal)
	return { a, b, c }
end

local function brut(distance: number, seuils: { number }, decalage: number): number
	local n = 0
	for _, s in seuils do
		if distance >= s + decalage then
			n += 1
		end
	end
	return n
end

-- Niveau à afficher. courant = niveau actuel (nil au premier calcul) ; marge = hystérésis (studs) : on ne passe
-- au niveau plus léger qu'au-delà de seuil + marge, et on ne revient au plus détaillé qu'en deçà de seuil - marge.
-- plancher = niveau minimal imposé (profil faible, effets réduits).
function VortexLod.choisir(
	courant: number?,
	distance: number,
	seuils: { number },
	marge: number,
	plancher: number
): number
	local n: number
	if courant == nil then
		n = brut(distance, seuils, 0)
	else
		local versLeger = brut(distance, seuils, marge)
		local versDetail = brut(distance, seuils, -marge)
		if versLeger > courant then
			n = versLeger
		elseif versDetail < courant then
			n = versDetail
		else
			n = courant
		end
	end
	return math.clamp(math.max(n, plancher), VortexLod.COMPLET, VortexLod.MINIMAL)
end

-- Le vortex (sphère englobante de rayon `rayon`, à `distance` de la caméra) est-il dans le champ ?
-- cosAngle = cosinus de l'angle entre la direction de visée et la direction du centre ; demiChamp en radians
-- (demi-angle de la diagonale de l'écran). Une marge angulaire tient compte de la taille du vortex.
function VortexLod.dansChamp(cosAngle: number, distance: number, rayon: number, demiChamp: number): boolean
	if distance <= rayon then
		return true
	end
	local angle = math.acos(math.clamp(cosAngle, -1, 1))
	local marge = math.asin(math.clamp(rayon / distance, 0, 1))
	return angle - marge <= demiChamp
end

-- Longueur des poignées d'un arc de Bézier cubique couvrant `angle` radians : 4/3·tan(angle/4) par radian
-- de vitesse angulaire (exact au milieu pour un arc de cercle). Sert à dessiner des spirales lisses avec peu de Beam.
function VortexLod.poignee(angle: number): number
	return 4 / 3 * math.tan(math.abs(angle) / 4)
end

return VortexLod
