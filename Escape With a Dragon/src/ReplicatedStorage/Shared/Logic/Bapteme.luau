--!strict
-- Baptême de l'air (V253, PROVISOIRE : GameConfig.PremiereExperience.Bapteme). Logique pure, testée par
-- tests/bapteme.spec.luau ; utilisée par le serveur (BaptemeService, AssistanceService) et le client (BaptemeFx).
--
-- Un nouveau joueur découvre le vol sur SON dragon, UNE fois par profil, sans faciliter le vol d'œufs :
--  * proposé (conseil « bapteme » + invite « Voler » sur le dragon) dès la 1re amélioration achetée, ou au plus tard
--    DelaiSecours secondes de jeu après le 1er revenu si l'amélioration tarde ;
--  * monture TEMPORAIRE (Duree secondes) sur le dragon de départ (sinon le premier dragon possédé), sans bonus de
--    selle, avec la selle de vol la plus lente ;
--  * vol limité au village (bases comprises) : hors zone, avertissement puis retour doux à la base après GraceHorsZone ;
--  * fin : atterrissage automatique dans la base. Ramassage d'œuf refusé pendant tout le baptême.

local Bapteme = {}

export type Config = {
	Duree: number,
	DelaiSecours: number,
	GraceHorsZone: number,
	Marge: number,
	MargePlafond: number,
}

export type Zone = { xMax: number, zMin: number, zMax: number, yMax: number }

export type Etat = {
	uid: string, -- dragon monté
	debut: number,
	fin: number,
	horsDepuis: number?, -- début de la sortie de zone en cours (nil : dans la zone)
}

-- Ce que le serveur sait du joueur pour PROPOSER le baptême.
export type Infos = {
	fait: boolean, -- drapeau profile.assistance.done.bapteme
	revenu: number, -- pièces gagnées depuis la création du profil (totalEarned)
	ameliorations: number, -- niveaux d'amélioration achetés (habitats exclus)
	secondesJeu: number, -- secondes de jeu dans cette session
	dragons: number, -- dragons possédés
}

-- Joueur qui vole déjà ou qui a largement joué : le baptême ne lui est pas proposé (connu d'office).
-- V253 suite : volLibre = le joueur a déjà décollé librement sur sa monture (conseil « voler_libre » appris) :
-- le baptême, facultatif, ne remplace jamais le vrai vol et n'est plus proposé.
export type Experience = {
	eclosions: number,
	selles: number,
	rebirths: number,
	monture: boolean,
	volLibre: boolean?,
}

-- Ce que le serveur vérifie au moment de COMMENCER (intention du client).
export type Demande = {
	propose: boolean, -- Bapteme.proposable(...)
	enCours: boolean,
	monte: boolean, -- déjà à dos de dragon
	porteOeuf: boolean,
	etourdi: boolean,
	occupe: boolean, -- entraînement (vol, Force), duel…
	dragon: string?, -- Bapteme.choisirDragon(...)
	dansZone: boolean,
}

function Bapteme.connu(x: Experience): boolean
	return x.volLibre == true or x.monture or x.selles >= 1 or x.rebirths >= 1 or x.eclosions >= 4
end

function Bapteme.proposable(i: Infos, cfg: Config): boolean
	if i.fait or i.dragons < 1 or i.revenu <= 0 then
		return false
	end
	return i.ameliorations >= 1 or i.secondesJeu >= cfg.DelaiSecours
end

-- Raison du refus (nil : le baptême peut commencer).
function Bapteme.refus(d: Demande): string?
	if d.enCours then
		return "Ton baptême de l'air est déjà en cours"
	elseif not d.propose then
		return "Le baptême de l'air n'est pas disponible"
	elseif d.monte then
		return "Tu es déjà sur un dragon"
	elseif d.porteOeuf then
		return "Rapporte d'abord ton œuf"
	elseif d.etourdi then
		return "Tu es étourdi"
	elseif d.occupe then
		return "Termine d'abord ce que tu fais"
	elseif not d.dragon then
		return "Il te faut un dragon"
	elseif not d.dansZone then
		return "Reviens au village pour ton baptême de l'air"
	end
	return nil
end

-- Le dragon monté : le dragon de départ (espèce `depart`) de plus petit numéro, sinon le premier dragon possédé.
function Bapteme.choisirDragon(dragons: { [string]: { species: string } }, depart: string): string?
	local function avant(a: string, b: string?): boolean
		if not b then
			return true
		end
		local na, nb = tonumber(a), tonumber(b)
		if na and nb then
			return na < nb
		end
		return a < b
	end
	local depuisDepart, premier = nil :: string?, nil :: string?
	for uid, d in dragons do
		if d.species == depart and avant(uid, depuisDepart) then
			depuisDepart = uid
		end
		if avant(uid, premier) then
			premier = uid
		end
	end
	return depuisDepart or premier
end

-- Zone de vol permise : le village (bases comprises), en retrait de `Marge` des murs, sous le plafond du village.
function Bapteme.zone(village: { demiLargeur: number, zSud: number, zNord: number, plafond: number }, cfg: Config): Zone
	return {
		xMax = village.demiLargeur - cfg.Marge,
		zMin = village.zSud + cfg.Marge,
		zMax = village.zNord - cfg.Marge,
		yMax = village.plafond + cfg.MargePlafond,
	}
end

function Bapteme.dansZone(x: number, y: number, z: number, zone: Zone): boolean
	return math.abs(x) <= zone.xMax and z >= zone.zMin and z <= zone.zMax and y <= zone.yMax
end

function Bapteme.nouveau(uid: string, now: number, cfg: Config): Etat
	return { uid = uid, debut = now, fin = now + cfg.Duree, horsDepuis = nil }
end

function Bapteme.restant(e: Etat, now: number): number
	return math.max(0, e.fin - now)
end

-- Un pas de surveillance (serveur) : « vol », « hors_zone » (avertir), « ramener » (retour doux) ou « fin ».
function Bapteme.suivre(e: Etat, now: number, dedans: boolean, cfg: Config): string
	if now >= e.fin then
		return "fin"
	end
	if dedans then
		e.horsDepuis = nil
		return "vol"
	end
	local depuis = e.horsDepuis or now
	e.horsDepuis = depuis
	if now - depuis >= cfg.GraceHorsZone then
		return "ramener"
	end
	return "hors_zone"
end

-- Texte du compteur : « 0:45 ».
function Bapteme.compteur(secondes: number): string
	local s = math.max(0, math.ceil(secondes))
	return string.format("%d:%02d", s // 60, s % 60)
end

return Bapteme
