--!strict
-- Corrections du propriétaire (2026-12-16 nuit) : récupération automatique du joueur tombé dans le vide ou coincé
-- hors des limites. Logique PURE (aucune API Roblox, nombres seulement), testée par tests/recuperation.spec.luau.
-- Le serveur (Services/RecuperationService) mesure, appelle ces fonctions et replace le personnage.
--
-- Règles (jamais de sanction) :
-- 1. Sous Limites.seuil (chute dans le vide) : récupération immédiate. Hors des limites (coincé derrière un mur,
--    au-dessus des murs) pendant Recuperation.DelaiHors secondes : récupération.
-- 2. Point de retour : le DERNIER SOL SÛR connu (dernier appui au sol, dans les limites, à hauteur normale), sinon
--    la base du joueur s'il était au village, sinon le début de la zone (entrée du biome, côté village), sinon la
--    projection de sa position dans les limites.
-- 3. Œuf porté : l'œuf est CONSERVÉ (une chute n'est pas une capture : ce n'est pas le gardien qui l'a repris).
--    Pour qu'une chute ne serve jamais de raccourci, le point de retour d'un porteur dans la zone sauvage n'est
--    jamais plus près du village (z plus grand) que l'endroit où il est tombé ; le début de zone (côté village)
--    ne lui est jamais proposé : on projette sa position dans le couloir, à la même profondeur.

local Recuperation = {}

Recuperation.DelaiHors = 1.0 -- PROVISOIRE : secondes hors des limites avant récupération (coincé dans un mur…)
Recuperation.Pause = 1.5 -- PROVISOIRE : secondes sans nouvelle récupération ni enregistrement après un retour

export type Point = { x: number, y: number, z: number }
export type Limites = {
	seuil: number, -- Y de chute dans le vide
	zNord: number, -- bord nord du village
	zFin: number, -- fond du biome 12
	zEntree: number, -- entrée de la zone sauvage (début du biome 1)
	longueurBiome: number,
	nbBiomes: number,
	demiVillage: number, -- demi-largeur X du village
	demiBiome: number, -- demi-largeur X des couloirs des biomes
	hauteurMurs: number, -- au-dessus : hors limites
	marge: number, -- distance minimale aux murs d'un point de retour
	hauteurSolSur: number, -- au-dessus, un appui n'est pas un « sol sûr » (toit, sommet d'arche, décor haut)
}
export type Etat = "ok" | "chute" | "hors"
export type Source = "dernier_sol" | "base" | "debut_zone" | "projection"

-- 0 = village, 1..nbBiomes = biome (même règle que Layout.biomeAt).
function Recuperation.zone(lim: Limites, z: number): number
	if z > lim.zEntree then
		return 0
	end
	return math.clamp(math.floor((lim.zEntree - z) / lim.longueurBiome) + 1, 1, lim.nbBiomes)
end

function Recuperation.demiLargeur(lim: Limites, z: number): number
	return if Recuperation.zone(lim, z) == 0 then lim.demiVillage else lim.demiBiome
end

function Recuperation.etat(lim: Limites, p: Point): Etat
	if p.y < lim.seuil then
		return "chute"
	end
	if p.y > lim.hauteurMurs or p.z > lim.zNord or p.z < lim.zFin then
		return "hors"
	end
	if math.abs(p.x) > Recuperation.demiLargeur(lim, p.z) then
		return "hors"
	end
	return "ok"
end

-- Un appui au sol peut-il servir de point de retour ?
function Recuperation.solSur(lim: Limites, p: Point, auSol: boolean): boolean
	if not auSol or Recuperation.etat(lim, p) ~= "ok" then
		return false
	end
	if p.y > lim.hauteurSolSur then
		return false
	end
	if p.z > lim.zNord - lim.marge or p.z < lim.zFin + lim.marge then
		return false
	end
	return math.abs(p.x) <= Recuperation.demiLargeur(lim, p.z) - lim.marge
end

local function clampZ(lim: Limites, z: number): number
	return math.clamp(z, lim.zFin + lim.marge, lim.zNord - lim.marge)
end

local function projette(lim: Limites, p: Point): Point
	local z = clampZ(lim, p.z)
	local d = Recuperation.demiLargeur(lim, z) - lim.marge
	return { x = math.clamp(p.x, -d, d), y = 0, z = z }
end

-- Point de retour. `dernier` : dernier sol sûr connu (ou nil) ; `base` : point d'apparition de la base du joueur
-- (ou nil) ; `porteOeuf` : le joueur porte un œuf DANS la zone sauvage (non encore en sécurité au village).
-- Renvoie le point (y = 0 : le serveur cherche le sol par un rayon vertical, sauf pour le dernier sol) et sa source.
function Recuperation.cible(lim: Limites, p: Point, dernier: Point?, porteOeuf: boolean, base: Point?): (Point, Source)
	local zoneP = Recuperation.zone(lim, clampZ(lim, p.z))
	local cible: Point
	local source: Source
	if dernier and Recuperation.solSur(lim, dernier, true) then
		cible, source = { x = dernier.x, y = dernier.y, z = dernier.z }, "dernier_sol"
	elseif zoneP == 0 and base then
		cible, source = { x = base.x, y = base.y, z = base.z }, "base"
	elseif zoneP >= 1 and not porteOeuf then
		local debut = lim.zEntree - (zoneP - 1) * lim.longueurBiome - lim.marge
		cible, source = { x = 0, y = 0, z = debut }, "debut_zone"
	else
		cible, source = projette(lim, p), "projection"
	end
	-- anti-raccourci : un porteur d'œuf dans la zone sauvage ne revient jamais plus près du village que sa chute
	if porteOeuf and zoneP >= 1 then
		local zMax = clampZ(lim, p.z)
		if cible.z > zMax then
			local d = lim.demiBiome - lim.marge
			cible = { x = math.clamp(cible.x, -d, d), y = 0, z = zMax }
			source = "projection"
		end
	end
	return cible, source
end

return Recuperation
