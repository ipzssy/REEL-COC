--!strict
-- Corrections du propriétaire §0.4 (2026-12-16 nuit) : modèle de vol PUR de la monture (aucune API Roblox).
-- Testé par tests/volmonture.spec.luau ; valeurs dans Config/Vol (PROVISOIRE).
--
-- États : Sol → Decollage → Vol ⇄ Plane → Atterrissage → Sol.
--  * Vol : battements ; montée / descente à la demande ; altitude tenue sans commande (vol stationnaire possible).
--  * Plane : ailes déployées, aucune poussée, légère perte d'altitude ; on y entre après un vol stable (sans montée
--    ni élan) assez rapide ; une montée ou l'élan relance les battements. Descente maintenue en plané = piqué
--    (accélère).
--  * Virages naturels : le cap tourne au plus de `virage` rad/s vers la direction demandée ; demi-tour = freinage.
--    Le roulis suit la vitesse de rotation (inclinaison), le tangage suit la pente.
--  * Inertie : la vitesse rejoint la cible avec l'accélération de la selle ; sans commande, elle décroît lentement.
--  * Plafond (Config/Espace.plafond) et sol (hauteur sous la monture) sont fournis par l'appelant.
-- Repère Roblox : cap = angle Y de CFrame.Angles(0, cap, 0) ; direction avant = (-sin cap, 0, -cos cap).

local VolMonture = {}

export type Etat = "Sol" | "Decollage" | "Vol" | "Plane" | "Atterrissage"

export type Vol = {
	etat: Etat,
	t: number, -- secondes passées dans l'état
	vitesse: number, -- vitesse horizontale le long du cap (studs/s)
	vy: number, -- vitesse verticale (studs/s)
	cap: number, -- rad
	roulis: number, -- rad (positif : virage à gauche)
	tangage: number, -- rad (positif : museau relevé)
	stable: number, -- secondes de vol stable (vers le plané)
	atterrir: boolean, -- atterrissage demandé : descend jusqu'au sol
}

export type Entree = {
	dirX: number, -- direction demandée dans le monde (Humanoid.MoveDirection), norme 0..1
	dirZ: number,
	axe: number, -- -1 (descendre) .. 1 (monter)
	elan: boolean,
	basculer: boolean, -- appui « décoller / atterrir » (front montant)
}

export type Params = {
	croisiere: number,
	elan: number,
	montee: number,
	virage: number, -- rad/s
	acceleration: number,
	altitude: number, -- Y actuel
	sol: number, -- Y du sol sous la monture (-math.huge : vide)
	plafond: number, -- Y maximal (Config/Espace)
}

-- Sous-ensemble de Config/Vol utilisé ici (les tests passent le vrai module).
export type Cfg = {
	VitesseMax: number,
	DescenteMax: number,
	DescenteDouce: number,
	ChutePlane: number,
	DelaiPlane: number,
	SeuilPlane: number,
	Freinage: number,
	FreinageAtterrissage: number?, -- « Atterrir » demandé, aucune direction : freinage franc (défaut Freinage)
	DureeDecollage: number,
	ImpulsionDecollage: number,
	DureeAtterrissage: number,
	HauteurPose: number,
	RoulisMax: number,
	GainRoulis: number,
	TangageMax: number,
	MargePlafond: number,
	AccelElan: number?, -- V324 : multiplicateur de l'accélération quand l'élan est tenu (défaut 1)
	ElanDecollage: number?, -- V324 : fraction de la croisière acquise dès le décollage (défaut 0)
}

local ACCEL_VERTICALE = 55 -- studs/s² : la vitesse verticale rejoint sa cible (pas de saut brusque)
local LISSAGE_ROULIS = 4

function VolMonture.nouveau(cap: number?): Vol
	return {
		etat = "Sol",
		t = 0,
		vitesse = 0,
		vy = 0,
		cap = cap or 0,
		roulis = 0,
		tangage = 0,
		stable = 0,
		atterrir = false,
	}
end

-- Écart d'angle le plus court de a vers b, dans ]-pi, pi].
function VolMonture.ecart(a: number, b: number): number
	local d = (b - a) % (2 * math.pi)
	if d > math.pi then
		d -= 2 * math.pi
	end
	return d
end

local function vers(x: number, cible: number, pas: number): number
	if x < cible then
		return math.min(cible, x + pas)
	end
	return math.max(cible, x - pas)
end

local function changer(v: Vol, etat: Etat)
	if v.etat ~= etat then
		v.etat = etat
		v.t = 0
		v.stable = 0
	end
end

function VolMonture.enVol(v: Vol): boolean
	return v.etat ~= "Sol"
end

-- Avance le modèle de dt secondes. Renvoie la vitesse dans le monde (vx, vy, vz).
function VolMonture.pas(v: Vol, e: Entree, p: Params, c: Cfg, dt: number): (number, number, number)
	if dt <= 0 then
		local a = v.cap
		return -math.sin(a) * v.vitesse, v.vy, -math.cos(a) * v.vitesse
	end
	v.t += dt
	local hauteur = p.altitude - p.sol
	local norme = math.min(1, math.sqrt(e.dirX * e.dirX + e.dirZ * e.dirZ))
	local axe = math.clamp(e.axe, -1, 1)

	-- bascule décoller / atterrir
	if e.basculer then
		if v.etat == "Sol" then
			changer(v, "Decollage")
			-- V324 : bond vers l'avant, la monture ne part pas de zéro (sensation de puissance)
			v.vitesse = math.max(v.vitesse, p.croisiere * (c.ElanDecollage or 0))
		elseif v.etat == "Vol" or v.etat == "Plane" then
			v.atterrir = not v.atterrir
		end
	end
	if v.etat == "Sol" then
		v.vitesse, v.vy, v.roulis, v.tangage, v.atterrir = 0, 0, 0, 0, false
		return 0, 0, 0
	end
	if v.atterrir and (v.etat == "Vol" or v.etat == "Plane") then
		axe = -1 -- descend jusqu'au sol
		if v.etat == "Plane" then
			changer(v, "Vol")
		end
	end

	-- cap et vitesse horizontale
	local capAvant = v.cap
	local cible = 0
	if norme > 0.05 and v.etat ~= "Atterrissage" then
		local voulu = math.atan2(-e.dirX, -e.dirZ)
		local d = VolMonture.ecart(v.cap, voulu)
		local tour = math.clamp(d, -p.virage * dt, p.virage * dt)
		v.cap = (v.cap + tour + math.pi) % (2 * math.pi) - math.pi
		local maxi = if e.elan and v.etat ~= "Decollage" then p.elan else p.croisiere
		-- demi-tour : on freine pendant qu'on tourne (virage serré naturel)
		cible = math.min(c.VitesseMax, maxi * norme * math.max(0.2, math.cos(d)))
	end
	if v.etat == "Plane" then
		-- aucune poussée : la vitesse se conserve ; le piqué accélère
		if axe < 0 then
			v.vitesse = math.min(math.min(c.VitesseMax, p.elan), v.vitesse + 6 * -axe * dt)
		elseif cible < v.vitesse then
			v.vitesse = vers(v.vitesse, cible, p.acceleration * c.Freinage * dt)
		end
	elseif v.etat == "Atterrissage" then
		v.vitesse = vers(v.vitesse, 0, p.acceleration * 2 * dt)
	else
		local pousse = p.acceleration * (if e.elan then c.AccelElan or 1 else 1) -- V324 : élan nerveux
		local pasV = if cible > v.vitesse then pousse else p.acceleration * c.Freinage
		if norme > 0.05 and cible < v.vitesse then
			pasV = p.acceleration -- freinage volontaire (demi-tour, stick relâché à moitié)
		elseif v.atterrir and norme <= 0.05 then
			pasV = p.acceleration * (c.FreinageAtterrissage or c.Freinage)
		end
		v.vitesse = vers(v.vitesse, cible, pasV * dt)
	end

	-- vertical
	local vyCible = 0
	if v.etat == "Decollage" then
		vyCible = c.ImpulsionDecollage
		v.vy = math.max(v.vy, c.ImpulsionDecollage * 0.6)
		if v.t >= c.DureeDecollage then
			changer(v, "Vol")
		end
	elseif v.etat == "Vol" then
		if axe > 0 then
			vyCible = p.montee * axe
		elseif axe < 0 then
			vyCible = -(if v.atterrir then c.DescenteDouce * 1.6 else c.DescenteMax) * -axe
		end
		-- vers le plané : vol stable, rapide, sans montée ni élan
		if axe <= 0 and not e.elan and not v.atterrir and v.vitesse >= c.SeuilPlane * p.croisiere then
			v.stable += dt
			if v.stable >= c.DelaiPlane then
				changer(v, "Plane")
			end
		else
			v.stable = 0
		end
	elseif v.etat == "Plane" then
		vyCible = if axe < 0 then -c.DescenteMax * -axe else -c.ChutePlane
		if axe > 0 or e.elan or v.vitesse < c.SeuilPlane * p.croisiere * 0.8 then
			changer(v, "Vol")
		end
	elseif v.etat == "Atterrissage" then
		vyCible = -math.clamp(hauteur * 3, 0, 10) -- réception douce jusqu'au contact
		if v.t >= c.DureeAtterrissage then
			changer(v, "Sol")
			v.vitesse, v.vy, v.roulis, v.tangage, v.atterrir = 0, 0, 0, 0, false
			return 0, 0, 0
		end
	end
	v.vy = vers(v.vy, vyCible, ACCEL_VERTICALE * dt)

	-- plafond de l'espace aérien
	local haut = p.plafond - c.MargePlafond
	if p.altitude > p.plafond then
		v.vy = math.min(v.vy, -(p.altitude - p.plafond) * 2 - 2)
	elseif p.altitude >= haut and v.vy > 0 then
		v.vy = 0
	end
	-- se poser : proche du sol en descendant (jamais pendant le bond du décollage)
	-- audit F162 : en plané, frôler un toit ou la statue du village (moins de 3,5 studs) posait la monture d'office. Sans
	-- descente demandée, elle ne se pose que lente et au ras du sol.
	if
		(v.etat == "Vol" or v.etat == "Plane")
		and hauteur <= c.HauteurPose
		and v.vy <= 0.5
		and (axe < 0 or v.atterrir or v.t > 0.3 and hauteur < 1 and v.vitesse < c.SeuilPlane * p.croisiere)
	then
		changer(v, "Atterrissage")
		v.vy = math.max(v.vy, -6)
	end
	-- jamais sous le sol
	if hauteur < 0 and v.vy < 0 then
		v.vy = math.min(-hauteur * 4, 12)
	end

	-- inclinaison dans les virages, tangage selon la pente
	local tourne = VolMonture.ecart(capAvant, v.cap) / dt
	local roulisCible = math.clamp(tourne * c.GainRoulis, -c.RoulisMax, c.RoulisMax)
	v.roulis += (roulisCible - v.roulis) * math.min(1, dt * LISSAGE_ROULIS)
	local tangageCible = math.clamp(math.atan2(v.vy, math.max(v.vitesse, 12)), -c.TangageMax, c.TangageMax)
	v.tangage += (tangageCible - v.tangage) * math.min(1, dt * LISSAGE_ROULIS)

	return -math.sin(v.cap) * v.vitesse, v.vy, -math.cos(v.cap) * v.vitesse
end

-- Animation de la monture et cadence des battements (AdjustSpeed) selon l'état.
function VolMonture.animation(v: Vol, p: Params): (string, number)
	if v.etat == "Decollage" then
		return "Decollage", 1.2
	elseif v.etat == "Atterrissage" then
		return "Atterrissage", 1
	elseif v.etat == "Plane" then
		return "Plane", 1
	elseif v.etat == "Vol" then
		local montee = math.max(0, v.vy) / math.max(1, p.montee)
		local effort = math.max(0, v.vitesse - p.croisiere) / math.max(1, p.elan - p.croisiere)
		local surPlace = if v.vitesse < 6 then 0.15 else 0 -- vol stationnaire : battements appuyés
		local descente = if v.vy < -2 then -0.25 else 0
		return "Vol", math.clamp(1 + 0.6 * montee + 0.5 * effort + surPlace + descente, 0.7, 2)
	end
	return "Repos", 1
end

export type Selle = { vol: number, elan: number, montee: number, virage: number, acceleration: number }
export type CfgOeuf = {
	CoefOeuf: number,
	ExposantPoids: number,
	ElanAvecOeuf: number,
	BonusAir: number?, -- V324 : studs/s ajoutés SANS œuf (défaut 0 = formule d'avant V324)
	CroisiereMax: number?, -- V324 : plafond de la croisière SANS œuf (défaut vitesseMax)
}

-- Vitesses de vol publiées par le serveur. vitesseMontee : vitesse montée au sol (Session.freeSpeed, œuf compris s'il
-- y en a un) ; facteurPortage : nil sans œuf, sinon le facteur de portage (la Force l'améliore).
-- V324 : sans œuf, croisière = (vitesseMontee + BonusAir) × vol, plafonnée à CroisiereMax (vol nettement plus rapide
-- que la course) ; avec un œuf, formule inchangée (règle R5 des gardiens volants) et petit élan ElanAvecOeuf.
-- La progression compte : vitesseMontee contient la piste draconique, les explorateurs et la vitesse du dragon monté.
function VolMonture.vitesses(
	selle: Selle,
	vitesseMontee: number,
	facteurPortage: number?,
	oeuf: CfgOeuf,
	vitesseMax: number
): { croisiere: number, elan: number, montee: number }
	if facteurPortage == nil then
		local croisiere =
			math.min(vitesseMax, oeuf.CroisiereMax or vitesseMax, (vitesseMontee + (oeuf.BonusAir or 0)) * selle.vol)
		return {
			croisiere = croisiere,
			elan = math.min(vitesseMax, croisiere * selle.elan),
			montee = selle.montee,
		}
	end
	local f = math.clamp(facteurPortage, 0, 1) ^ oeuf.ExposantPoids
	local croisiere = math.min(vitesseMax, vitesseMontee * oeuf.CoefOeuf * f)
	return {
		croisiere = croisiere,
		elan = math.min(vitesseMax, croisiere * oeuf.ElanAvecOeuf),
		montee = selle.montee * f,
	}
end

return VolMonture
