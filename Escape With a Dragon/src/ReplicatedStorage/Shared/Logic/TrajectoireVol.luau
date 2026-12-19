--!strict
-- Trajectoire d'un vol groupé habitat -> collecteur -> habitat (2026-12-17, PROVISOIRE). Logique pure (vecteurs en
-- tables {x, y, z}, aucune API Roblox), testée par tests/trajectoirevol.spec.luau.
--
-- Le serveur ne publie que des durées (VolDebut, VolDuree, VolArrivee) ; serveur et client recalculent la même
-- trajectoire en repère LOCAL de base. La position est une fonction CONTINUE du temps : un client qui arrive en
-- retard (joueur qui entre dans la zone) reprend directement à la bonne phase, sans téléportation.
--
-- Phases : Accroupi -> Decollage -> Vol (aller) -> Depot (stationnaire) -> Retour -> Atterrissage -> Repos.
-- V318 (2026-12-19, demande du propriétaire) : avec un vortex (paramètre facultatif de TrajectoireVol.vol), l'aller passe
-- d'abord par la queue de la tornade, DERRIÈRE la base : Vol (habitat -> vortex) -> Collecte (stationnaire, les orbes
-- montent vers le dragon) -> Vol (vortex -> collecteur) -> Depot -> Retour (collecteur -> habitat). Sans vortex :
-- trajet d'avant, inchangé.
-- Trajets : spline de Catmull-Rom centripète (pas de boucle parasite), reparamétrée par la longueur d'arc, parcourue
-- avec un profil de vitesse trapézoïdal (accélération, croisière, freinage : vitesse nulle aux deux bouts).

local TrajectoireVol = {}

export type V3 = { x: number, y: number, z: number }

local function v(x: number, y: number, z: number): V3
	return { x = x, y = y, z = z }
end
local function add(a: V3, b: V3): V3
	return v(a.x + b.x, a.y + b.y, a.z + b.z)
end
local function sub(a: V3, b: V3): V3
	return v(a.x - b.x, a.y - b.y, a.z - b.z)
end
local function mul(a: V3, k: number): V3
	return v(a.x * k, a.y * k, a.z * k)
end
local function len(a: V3): number
	return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z)
end
local function lerp(a: V3, b: V3, t: number): V3
	return v(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t, a.z + (b.z - a.z) * t)
end
TrajectoireVol.v, TrajectoireVol.add, TrajectoireVol.sub, TrajectoireVol.mul, TrajectoireVol.len, TrajectoireVol.lerp =
	v, add, sub, mul, len, lerp

-- Direction horizontale unitaire de a vers b (repli : -Z).
local function dirH(a: V3, b: V3): V3
	local d = v(b.x - a.x, 0, b.z - a.z)
	local l = len(d)
	if l < 1e-6 then
		return v(0, 0, -1)
	end
	return mul(d, 1 / l)
end
TrajectoireVol.dirH = dirH

export type ConfigVol = {
	Accroupi: number,
	Decollage: number,
	Depot: number,
	Atterrissage: number,
	VitesseMult: number,
	AllerMin: number,
	AllerMax: number,
	AltitudeCroisiere: number,
	HauteurSortie: number,
	HauteurStationnaire: number,
	EcartStationnaire: number,
	EcartRetour: number,
	Acceleration: number,
	BalancementDepot: number,
	SecousseAmplitude: number,
	SecousseDuree: number,
	Accroupissement: number,
	CadenceDecollage: number,
	CadenceAtterrissage: number,
	CadenceStationnaire: number,
	CadenceMin: number,
	CadenceMax: number,
	MonteeCadence: number,
	DescentePlane: number,
	SortieRampe: number,
	SortieMontee: number,
	-- V318 (facultatifs : absents = 0 / valeurs de repli)
	Collecte: number?, -- secondes en vol stationnaire dans la queue du vortex
	EcartVortex: number?, -- studs entre la queue et le point de collecte (côté base)
	HauteurMurVortex: number?, -- altitude minimale du passage au-dessus du rempart du fond
	AltitudeVortexCollecteur: number?, -- au-dessus du plus haut des deux points, sur le trajet vortex -> collecteur
	VariationVortex: number?, -- radians : écart d'angle d'un vol à l'autre autour de la queue
	RetourMin: number?,
	RetourMax: number?,
	[string]: any,
}

-- ===== Spline de Catmull-Rom centripète =====
local function noeud(t: number, a: V3, b: V3): number
	return t + math.max(1e-4, math.sqrt(len(sub(b, a))))
end

local function segment(p0: V3, p1: V3, p2: V3, p3: V3, u: number): V3
	local t0 = 0
	local t1 = noeud(t0, p0, p1)
	local t2 = noeud(t1, p1, p2)
	local t3 = noeud(t2, p2, p3)
	local t = t1 + (t2 - t1) * u
	local a1 = add(mul(p0, (t1 - t) / (t1 - t0)), mul(p1, (t - t0) / (t1 - t0)))
	local a2 = add(mul(p1, (t2 - t) / (t2 - t1)), mul(p2, (t - t1) / (t2 - t1)))
	local a3 = add(mul(p2, (t3 - t) / (t3 - t2)), mul(p3, (t - t2) / (t3 - t2)))
	local b1 = add(mul(a1, (t2 - t) / (t2 - t0)), mul(a2, (t - t0) / (t2 - t0)))
	local b2 = add(mul(a2, (t3 - t) / (t3 - t1)), mul(a3, (t - t1) / (t3 - t1)))
	return add(mul(b1, (t2 - t) / (t2 - t1)), mul(b2, (t - t1) / (t2 - t1)))
end

export type Chemin = { points: { V3 }, us: { number }, cumul: { number }, longueur: number }

local ECHANTILLONS = 16 -- par segment

local function evalU(points: { V3 }, u: number): V3
	local n = #points
	local nseg = n - 1
	local k = math.clamp(math.floor(u), 0, nseg - 1)
	local f = math.clamp(u - k, 0, 1)
	local i = k + 1 -- segment points[i] -> points[i + 1]
	local p1, p2 = points[i], points[i + 1]
	local p0 = if i > 1 then points[i - 1] else sub(mul(p1, 2), p2)
	local p3 = if i + 2 <= n then points[i + 2] else sub(mul(p2, 2), p1)
	if f <= 0 then
		return p1
	elseif f >= 1 then
		return p2
	end
	return segment(p0, p1, p2, p3, f)
end

-- Chemin passant par tous les points (au moins 2), avec table de longueur d'arc.
function TrajectoireVol.chemin(points: { V3 }): Chemin
	local nseg = #points - 1
	local us, cumul = { 0 }, { 0 }
	local prev = points[1]
	local total = 0
	for k = 0, nseg - 1 do
		for s = 1, ECHANTILLONS do
			local u = k + s / ECHANTILLONS
			local p = evalU(points, u)
			total += len(sub(p, prev))
			prev = p
			table.insert(us, u)
			table.insert(cumul, total)
		end
	end
	return { points = points, us = us, cumul = cumul, longueur = total }
end

-- Position à la fraction s (0..1) de la LONGUEUR du chemin (vitesse uniforme le long de la courbe).
function TrajectoireVol.surChemin(c: Chemin, s: number): V3
	if s <= 0 then
		return c.points[1]
	elseif s >= 1 then
		return c.points[#c.points]
	end
	local cible = s * c.longueur
	local lo, hi = 1, #c.cumul
	while hi - lo > 1 do
		local mid = (lo + hi) // 2
		if c.cumul[mid] < cible then
			lo = mid
		else
			hi = mid
		end
	end
	local l0, l1 = c.cumul[lo], c.cumul[hi]
	local f = if l1 > l0 then (cible - l0) / (l1 - l0) else 0
	return evalU(c.points, c.us[lo] + (c.us[hi] - c.us[lo]) * f)
end

-- Profil de vitesse trapézoïdal : x (temps 0..1) -> s (distance 0..1). Vitesse nulle en 0 et en 1, dérivée continue.
function TrajectoireVol.profil(x: number, a: number): number
	x = math.clamp(x, 0, 1)
	if a <= 0 then
		return x
	end
	a = math.min(a, 0.5)
	local vmax = 1 / (1 - a)
	if x < a then
		return 0.5 * vmax * x * x / a
	elseif x <= 1 - a then
		return 0.5 * vmax * a + vmax * (x - a)
	end
	local y = 1 - x
	return 1 - 0.5 * vmax * y * y / a
end

-- ===== Points de passage =====

-- Place de dépôt propre à un habitat (V248) : direction (angle autour du collecteur) et étage (studs en plus).
export type PlaceDepot = { angle: number, etage: number }
export type ConfigDepots = { Etalement: number, Etage: number, Etages: number }

-- Angle horizontal de la direction d (0 = +Z, sens de +X).
local function angleDe(d: V3): number
	return math.atan2(d.x, d.z)
end

-- Places de dépôt de tous les habitats (V248, contrôle qualité : « éviter que plusieurs dragons se superposent ») :
-- habitats triés par angle autour du collecteur ; leurs directions de dépôt sont réparties régulièrement sur
-- ±Etalement autour de la direction moyenne (deux habitats presque alignés ne déposent plus au même point) et les
-- voisins de ce tri sont étagés (0, Etage, 2 × Etage… sur Etages niveaux) : deux dépôts simultanés ne se chevauchent
-- pas. Fonction pure des positions : identique sur tous les clients, stable dans le temps (aucun saut).
function TrajectoireVol.placesDepot(
	habitats: { any }, -- au moins { x, z } (HabitatsVol.Habitats)
	collecteur: V3,
	cfg: ConfigDepots
): { PlaceDepot }
	local n = #habitats
	local ordre: { { i: number, a: number } } = {}
	for i, h in habitats do
		table.insert(ordre, { i = i, a = angleDe(dirH(collecteur, v(h.x, 0, h.z))) })
	end
	table.sort(ordre, function(p, q)
		if p.a == q.a then
			return p.i < q.i
		end
		return p.a < q.a
	end)
	local places: { PlaceDepot } = {}
	local amin, amax = if n > 0 then ordre[1].a else 0, if n > 0 then ordre[n].a else 0
	-- habitats tout autour du collecteur (écart > 180°) : on garde les angles propres, seuls les étages changent
	local etaler = n > 1 and amax - amin <= math.pi
	local centre = (amin + amax) / 2
	for rang, o in ordre do
		local a = if etaler then centre - cfg.Etalement + 2 * cfg.Etalement * (rang - 1) / (n - 1) else o.a
		places[o.i] = { angle = a, etage = ((rang - 1) % math.max(1, cfg.Etages)) * cfg.Etage }
	end
	return places
end

-- Point de dépôt au-dessus du collecteur, décalé vers l'habitat (deux dragons ne se superposent pas).
-- place (facultative, V248) : direction et étage propres à l'habitat (placesDepot) ; sans place : direction de l'habitat.
function TrajectoireVol.stationnaire(collecteur: V3, perchoir: V3, cfg: ConfigVol, place: PlaceDepot?): V3
	local d = if place then v(math.sin(place.angle), 0, math.cos(place.angle)) else dirH(collecteur, perchoir)
	local etage = if place then place.etage else 0
	return add(add(collecteur, mul(d, cfg.EcartStationnaire)), v(0, cfg.HauteurStationnaire + etage, 0))
end

-- Côté du retour (perpendiculaire horizontale à l'aller) : le dragon décrit une boucle.
local function cote(a: V3, b: V3): V3
	local d = dirH(a, b)
	return v(-d.z, 0, d.x)
end

-- Sortie d'habitat (V253) : hauteur = hauteur de vol au sortir du lit ; avant = distance HORIZONTALE parcourue vers
-- l'avant (vers le collecteur) à cette faible hauteur avant de monter. avant = 0 : habitat ouvert, montée directe.
-- Habitats couverts (voûte, plafond, appentis, auvent) : le dragon quitte l'abri à l'horizontale avant de prendre de
-- l'altitude (contrôle qualité V248 : décollage vertical à travers le plafond du donjon), et revient de même.
export type Sortie = { hauteur: number, avant: number }

local function sortieDe(sortie: Sortie?, cfg: ConfigVol): (number, number)
	if sortie then
		return sortie.hauteur, math.max(0, sortie.avant)
	end
	return cfg.HauteurSortie, 0
end
TrajectoireVol.sortieDe = sortieDe

-- Points de la sortie horizontale (depuis le lit, dans la direction fwd) : bas, puis début de la montée.
local function pointsSortie(perchoir: V3, fwd: V3, h: number, avant: number, cfg: ConfigVol): { V3 }
	return {
		add(add(perchoir, mul(fwd, avant * 0.45)), v(0, h * 0.75, 0)), -- bond vers l'avant, encore sous l'abri
		add(add(perchoir, mul(fwd, avant)), v(0, h, 0)), -- bord de l'abri : toujours bas
		add(add(perchoir, mul(fwd, avant + cfg.SortieRampe)), v(0, h + cfg.SortieMontee, 0)), -- dehors : la montée commence
	}
end

function TrajectoireVol.pointsAller(perchoir: V3, stat: V3, sortie: Sortie?, cfg: ConfigVol): { V3 }
	local fwd = dirH(perchoir, stat)
	local h, avant = sortieDe(sortie, cfg)
	local haut = math.max(perchoir.y, stat.y) + cfg.AltitudeCroisiere
	local milieu = lerp(perchoir, stat, 0.5)
	local a2 = v(milieu.x, haut, milieu.z)
	local a3 = add(add(stat, mul(fwd, -6)), v(0, 2.5, 0)) -- arrive un peu haut, côté habitat, puis freine
	if avant > 0 then
		local pts = { perchoir }
		for _, p in pointsSortie(perchoir, fwd, h, avant, cfg) do
			table.insert(pts, p)
		end
		table.insert(pts, a2)
		table.insert(pts, a3)
		table.insert(pts, stat)
		return pts
	end
	local a1 = add(add(perchoir, v(0, h, 0)), mul(fwd, 1.5))
	return { perchoir, a1, a2, a3, stat }
end

function TrajectoireVol.pointsRetour(stat: V3, perchoir: V3, sortie: Sortie?, cfg: ConfigVol): { V3 }
	local fwd = dirH(stat, perchoir)
	local c = cote(stat, perchoir)
	local h, avant = sortieDe(sortie, cfg)
	local haut = math.max(perchoir.y, stat.y) + cfg.AltitudeCroisiere
	local b1 = add(add(stat, v(0, 3, 0)), mul(c, 3))
	local milieu = lerp(stat, perchoir, 0.5)
	local b2 = add(v(milieu.x, haut + 2, milieu.z), mul(c, cfg.EcartRetour))
	if avant > 0 then
		-- arrivée basse devant l'abri, puis entrée horizontale jusqu'au lit (sortie parcourue à l'envers)
		local sortiePts = pointsSortie(perchoir, mul(fwd, -1), h, avant, cfg)
		return { stat, b1, b2, sortiePts[3], sortiePts[2], sortiePts[1], perchoir }
	end
	-- approche : face à l'habitat, un peu au-dessus du lit, puis descente freinée
	local b3 = add(add(perchoir, mul(fwd, -4)), v(0, math.max(2.5, h * 0.8), 0))
	return { stat, b1, b2, b3, perchoir }
end

-- Durée du trajet aller (hors accroupi et décollage) pour une longueur et une vitesse de vol (studs/s).
-- V318 : mini / maxi facultatifs (trajet retour : RetourMin / RetourMax ; avec vortex, l'aller est bien plus long).
function TrajectoireVol.dureeAller(
	longueur: number,
	vitesse: number,
	cfg: ConfigVol,
	mini: number?,
	maxi: number?
): number
	local vit = math.max(1, vitesse * cfg.VitesseMult)
	-- profil trapézoïdal : vitesse moyenne = (1 - a / 2) × vitesse de croisière... arrondi au dixième
	local moyen = vit * (1 - math.min(cfg.Acceleration, 0.5) / 2)
	local t = longueur / moyen - cfg.Decollage
	return math.floor(math.clamp(t, mini or cfg.AllerMin, maxi or cfg.AllerMax) * 10 + 0.5) / 10
end

-- Durées publiées par le serveur : (durée totale, arrivée au-dessus du collecteur).
-- V318 : retour (facultatif) = durée du trajet collecteur -> habitat ; avecVortex : la collecte s'ajoute à l'aller.
function TrajectoireVol.duree(aller: number, cfg: ConfigVol, retour: number?, avecVortex: boolean?): (number, number)
	local arrivee = cfg.Accroupi + cfg.Decollage + aller + (if avecVortex then cfg.Collecte or 0 else 0)
	return arrivee + cfg.Depot + (retour or aller) + cfg.Atterrissage, arrivee
end

-- ===== Phases =====
export type Phases = {
	accroupi: number,
	arriveeVortex: number, -- V318 : arrivée dans la queue du vortex (= finAller sans vortex)
	finCollecte: number, -- V318 : départ du vortex vers le collecteur (= finAller sans vortex)
	finAller: number, -- = arrivée au-dessus du collecteur
	finDepot: number,
	debutAtterrissage: number,
	total: number,
	decollage: number,
}

-- fracVortex (V318, facultatif) : part du trajet aller (en longueur) entre l'habitat et le vortex.
function TrajectoireVol.phases(volDuree: number, volArrivee: number, cfg: ConfigVol, fracVortex: number?): Phases
	local finDepot = volArrivee + cfg.Depot
	local total = math.max(volDuree, finDepot + 0.1)
	local arriveeVortex, finCollecte = volArrivee, volArrivee
	if fracVortex then
		local collecte = math.min(cfg.Collecte or 0, math.max(0, volArrivee - cfg.Accroupi - 0.4))
		local trajet = math.max(0.2, volArrivee - cfg.Accroupi - collecte)
		arriveeVortex = cfg.Accroupi + trajet * math.clamp(fracVortex, 0.05, 0.95)
		finCollecte = arriveeVortex + collecte
	end
	return {
		accroupi = cfg.Accroupi,
		arriveeVortex = arriveeVortex,
		finCollecte = finCollecte,
		decollage = cfg.Accroupi + cfg.Decollage,
		finAller = volArrivee,
		finDepot = finDepot,
		debutAtterrissage = math.max(finDepot, total - cfg.Atterrissage),
		total = total,
	}
end

-- Nom de la phase à l'instant t (secondes depuis VolDebut ; t < 0 ou t >= total : « Repos »).
function TrajectoireVol.nomPhase(t: number, ph: Phases): string
	if t < 0 or t >= ph.total then
		return "Repos"
	elseif t < ph.accroupi then
		return "Accroupi"
	elseif t < ph.decollage then
		return "Decollage"
	elseif t < ph.finAller then
		if t >= ph.arriveeVortex and t < ph.finCollecte then
			return "Collecte" -- V318 : stationnaire dans la queue du vortex
		end
		return "Vol"
	elseif t < ph.finDepot then
		return "Depot"
	elseif t < ph.debutAtterrissage then
		return "Retour"
	end
	return "Atterrissage"
end

-- ===== V318 : passage par le vortex extérieur =====

-- Point de collecte : à EcartVortex studs de la queue, du côté de la base, tourné selon la position de l'habitat
-- (les habitats de gauche arrivent par la gauche) et selon la variante du vol (0..1 : chaque vol est un peu différent).
function TrajectoireVol.pointVortex(queue: V3, perchoir: V3, cfg: ConfigVol, variante: number?): V3
	local d = dirH(queue, perchoir)
	local w = (variante or 0.5) - 0.5
	local a = math.clamp(perchoir.x * 0.035, -0.9, 0.9) + w * 2 * (cfg.VariationVortex or 0)
	local c, s = math.cos(a), math.sin(a)
	local dr = v(d.x * c - d.z * s, 0, d.x * s + d.z * c)
	return add(add(queue, mul(dr, cfg.EcartVortex or 3)), v(0, w * 2, 0))
end

-- Habitat -> vortex : décollage (sortie de l'habitat comme avant), passage AU-DESSUS du rempart du fond, arrivée
-- freinée face à la queue.
function TrajectoireVol.pointsVersVortex(
	perchoir: V3,
	vp: V3,
	stat: V3,
	sortie: Sortie?,
	cfg: ConfigVol,
	variante: number?
): { V3 }
	local fwd = dirH(perchoir, vp)
	local h, avant = sortieDe(sortie, cfg)
	local w = (variante or 0.5) - 0.5
	local milieu = lerp(perchoir, vp, 0.5)
	local a2 = add(
		v(milieu.x, math.max(cfg.HauteurMurVortex or 0, milieu.y + 3) + w * 3, milieu.z),
		mul(cote(perchoir, vp), w * 4)
	)
	local a3 = add(add(vp, mul(fwd, -5)), v(0, 1.8, 0)) -- arrive un peu haut, côté base, puis freine
	local pts = { perchoir }
	if avant > 0 then
		for _, p in pointsSortie(perchoir, dirH(perchoir, stat), h, avant, cfg) do
			table.insert(pts, p)
		end
	else
		table.insert(pts, add(add(perchoir, v(0, h, 0)), mul(fwd, 1.5)))
	end
	table.insert(pts, a2)
	table.insert(pts, a3)
	table.insert(pts, vp)
	return pts
end

-- Vortex -> collecteur : le dragon repart vers la base, repasse le rempart et arrive au-dessus du collecteur.
function TrajectoireVol.pointsVortexCollecteur(vp: V3, stat: V3, cfg: ConfigVol, variante: number?): { V3 }
	local fwd = dirH(vp, stat)
	local w = (variante or 0.5) - 0.5
	local b1 = add(add(vp, mul(fwd, 4)), v(0, 2, 0))
	local milieu = lerp(vp, stat, 0.5)
	local haut = math.max(vp.y, stat.y) + (cfg.AltitudeVortexCollecteur or 3)
	local b2 = add(v(milieu.x, haut, milieu.z), mul(cote(vp, stat), (if w < 0 then -1 else 1) * cfg.EcartRetour * 0.6))
	local b3 = add(add(stat, mul(fwd, -6)), v(0, 2.5, 0))
	return { vp, b1, b2, b3, stat }
end

-- Longueurs (aller complet, retour) d'un vol : le serveur en déduit les durées publiées.
function TrajectoireVol.longueurs(
	perchoir: V3,
	collecteur: V3,
	sortie: Sortie?,
	cfg: ConfigVol,
	place: PlaceDepot?,
	queue: V3?
): (number, number)
	local stat = TrajectoireVol.stationnaire(collecteur, perchoir, cfg, place)
	local retour = TrajectoireVol.chemin(TrajectoireVol.pointsRetour(stat, perchoir, sortie, cfg)).longueur
	if not queue then
		return TrajectoireVol.chemin(TrajectoireVol.pointsAller(perchoir, stat, sortie, cfg)).longueur, retour
	end
	local vp = TrajectoireVol.pointVortex(queue, perchoir, cfg, 0.5)
	local a = TrajectoireVol.chemin(TrajectoireVol.pointsVersVortex(perchoir, vp, stat, sortie, cfg, 0.5)).longueur
	local b = TrajectoireVol.chemin(TrajectoireVol.pointsVortexCollecteur(vp, stat, cfg, 0.5)).longueur
	return a + b, retour
end

export type Vol = {
	aller: Chemin,
	retour: Chemin,
	phases: Phases,
	perchoir: V3,
	stat: V3,
	allerB: Chemin?, -- V318 : vortex -> collecteur
	vortex: V3?, -- V318 : point de collecte
}

-- queue / variante (V318, facultatifs) : bout de la queue du vortex (repère local) et variante du vol (0..1).
function TrajectoireVol.vol(
	perchoir: V3,
	collecteur: V3,
	sortie: Sortie?,
	volDuree: number,
	volArrivee: number,
	cfg: ConfigVol,
	place: PlaceDepot?,
	queue: V3?,
	variante: number?
): Vol
	local stat = TrajectoireVol.stationnaire(collecteur, perchoir, cfg, place)
	if queue then
		local vp = TrajectoireVol.pointVortex(queue, perchoir, cfg, variante)
		local a = TrajectoireVol.chemin(TrajectoireVol.pointsVersVortex(perchoir, vp, stat, sortie, cfg, variante))
		local b = TrajectoireVol.chemin(TrajectoireVol.pointsVortexCollecteur(vp, stat, cfg, variante))
		return {
			aller = a,
			allerB = b,
			retour = TrajectoireVol.chemin(TrajectoireVol.pointsRetour(stat, perchoir, sortie, cfg)),
			phases = TrajectoireVol.phases(
				volDuree,
				volArrivee,
				cfg,
				a.longueur / math.max(1e-3, a.longueur + b.longueur)
			),
			perchoir = perchoir,
			stat = stat,
			vortex = vp,
		}
	end
	return {
		aller = TrajectoireVol.chemin(TrajectoireVol.pointsAller(perchoir, stat, sortie, cfg)),
		retour = TrajectoireVol.chemin(TrajectoireVol.pointsRetour(stat, perchoir, sortie, cfg)),
		phases = TrajectoireVol.phases(volDuree, volArrivee, cfg),
		perchoir = perchoir,
		stat = stat,
	}
end

-- Écrasement amorti à l'atterrissage (0 au contact, 0 à la fin, continu) ; t = secondes depuis le contact.
function TrajectoireVol.secousse(t: number, cfg: ConfigVol): number
	local d = cfg.SecousseDuree
	if t <= 0 or t >= d then
		return 0
	end
	local x = t / d
	return -cfg.SecousseAmplitude * math.sin(x * math.pi * 3) * (1 - x) * (1 - x)
end

-- Position (repère local de base) à l'instant t depuis VolDebut. Continue sur tout l'axe du temps.
function TrajectoireVol.position(vol: Vol, t: number, cfg: ConfigVol): V3
	local ph = vol.phases
	if t < 0 then
		return vol.perchoir
	elseif t < ph.accroupi then
		-- le corps se ramasse (descend puis remonte au moment du saut) : 0 aux deux bouts
		local x = t / ph.accroupi
		return add(vol.perchoir, v(0, -cfg.Accroupissement * math.sin(x * math.pi), 0))
	elseif t < ph.finAller then
		local b, vp = vol.allerB, vol.vortex
		if b and vp then
			if t < ph.arriveeVortex then
				local x = (t - ph.accroupi) / math.max(0.05, ph.arriveeVortex - ph.accroupi)
				return TrajectoireVol.surChemin(vol.aller, TrajectoireVol.profil(x, cfg.Acceleration))
			elseif t < ph.finCollecte then
				-- collecte : léger tournoiement autour du point, nul aux deux bouts
				local x = (t - ph.arriveeVortex) / math.max(0.05, ph.finCollecte - ph.arriveeVortex)
				local env = math.sin(x * math.pi)
				local r = cfg.BalancementDepot * 1.6 * env
				return add(
					vp,
					v(
						math.sin(x * math.pi * 2) * r,
						math.sin(x * math.pi * 3) * r * 0.5,
						(1 - math.cos(x * math.pi * 2)) * r * 0.5
					)
				)
			end
			local x = (t - ph.finCollecte) / math.max(0.05, ph.finAller - ph.finCollecte)
			return TrajectoireVol.surChemin(b, TrajectoireVol.profil(x, cfg.Acceleration))
		end
		local x = (t - ph.accroupi) / (ph.finAller - ph.accroupi)
		return TrajectoireVol.surChemin(vol.aller, TrajectoireVol.profil(x, cfg.Acceleration))
	elseif t < ph.finDepot then
		local x = (t - ph.finAller) / (ph.finDepot - ph.finAller)
		local env = math.sin(x * math.pi) -- balancement nul aux deux bouts
		return add(
			vol.stat,
			v(
				math.sin(x * math.pi * 2) * cfg.BalancementDepot * 0.6 * env,
				math.sin(x * math.pi * 4) * cfg.BalancementDepot * env,
				0
			)
		)
	elseif t < ph.total then
		local x = (t - ph.finDepot) / (ph.total - ph.finDepot)
		return TrajectoireVol.surChemin(vol.retour, TrajectoireVol.profil(x, cfg.Acceleration))
	end
	return add(vol.perchoir, v(0, TrajectoireVol.secousse(t - ph.total, cfg), 0))
end

-- V318 : vitesse de croisière déduite d'un vol publié (aller complet, collecte exclue).
function TrajectoireVol.croisiere(vol: Vol, cfg: ConfigVol): number
	local ph = vol.phases
	local l = vol.aller.longueur + (if vol.allerB then vol.allerB.longueur else 0)
	local temps = ph.finAller - ph.accroupi - (ph.finCollecte - ph.arriveeVortex)
	return l / math.max(0.1, temps) / (1 - math.min(cfg.Acceleration, 0.5) / 2)
end

-- Battements d'ailes selon la phase et le mouvement (même idée que MountFx) : (animation, cadence).
-- vy = vitesse verticale (studs/s), vitesse = vitesse horizontale, croisiere = vitesse de croisière.
function TrajectoireVol.ailes(
	phase: string,
	vy: number,
	vitesse: number,
	croisiere: number,
	cfg: ConfigVol
): (string, number)
	if phase == "Decollage" or phase == "Accroupi" then
		return "Vol", cfg.CadenceDecollage
	elseif phase == "Depot" or phase == "Collecte" then
		return "Vol", cfg.CadenceStationnaire
	elseif phase == "Atterrissage" then
		return "Vol", cfg.CadenceAtterrissage
	elseif phase == "Vol" or phase == "Retour" then
		local relatif = if croisiere > 0 then vitesse / croisiere else 0
		if vy < cfg.DescentePlane and relatif > 0.45 then
			return "Plane", 1
		end
		local c = 0.9 + 0.25 * relatif + math.max(0, vy) / cfg.MonteeCadence
		return "Vol", math.clamp(c, cfg.CadenceMin, cfg.CadenceMax)
	end
	return "Repos", 1
end

return TrajectoireVol
