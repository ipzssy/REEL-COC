--!strict
-- Production en vols groupés (2026-12-17, PROVISOIRE) : logique pure, testée par tests/volsgroupes.spec.luau.
--
-- Avant : chaque dragon faisait un aller-retour toutes les ~8 s et rapportait UNE orbe par voyage (va-et-vient
-- incessant). Maintenant l'HABITAT produit les orbes une à une, au MÊME rythme (même minuterie, même durée par orbe :
-- ProductionService.tripDuration) ; quand un lot est prêt, le dragon décolle, emporte tout le lot, le dépose dans
-- le collecteur, revient et se pose. Seul le transport est regroupé : le nombre d'orbes produites est identique, et
-- les orbes livrées ne retardent que du lot en cours (borné). rates() et la production hors ligne ne changent pas.
--
-- Ordre d'une étape : production, dépôt, atterrissage, départ. Aucune API Roblox : le serveur appelle `avancer`
-- toutes les 0,25 s et publie l'état en attributs ; le client anime le vol à partir de ces attributs.

local VolsGroupes = {}

export type Config = {
	IntervalleLot: number,
	OrbesMin: number,
	OrbesMax: number,
	PremierLot: number,
	ReposMin: number,
	CapaciteLots: number,
}

export type Etat = {
	prodDebut: number, -- minuterie de production (identique à l'ancien TripStart)
	prodDuree: number, -- durée de l'orbe en cours (identique à l'ancien TripDuration)
	enAttente: number, -- orbes prêtes autour de l'habitat
	portees: number, -- orbes emportées par le dragon en vol
	enVol: boolean,
	volDebut: number,
	volDuree: number,
	volArrivee: number, -- secondes après volDebut : le dragon est au-dessus du collecteur
	depot: number, -- durée du dépôt (stationnaire)
	deposeFait: boolean,
	poseDepuis: number, -- heure du dernier atterrissage (ou de la pose dans l'habitat)
	premier: boolean, -- premier vol depuis la pose : petit lot, vite visible
	attend: boolean, -- bloqué (collecteur plein ou habitat plein)
}

export type Contexte = {
	dureeOrbe: number, -- ProductionService.tripDuration du dragon, à cet instant (jour/nuit compris)
	volDuree: number, -- durée totale d'un vol (TrajectoireVol.duree)
	volArrivee: number, -- arrivée au-dessus du collecteur (secondes après le départ)
	depot: number, -- durée du dépôt
	collecteurPlein: boolean,
}

function VolsGroupes.nouveau(now: number, dureeOrbe: number, reposMin: number): Etat
	return {
		prodDebut = now,
		prodDuree = dureeOrbe,
		enAttente = 0,
		portees = 0,
		enVol = false,
		volDebut = 0,
		volDuree = 0,
		volArrivee = 0,
		depot = 0,
		deposeFait = true,
		poseDepuis = now - reposMin, -- peut partir dès que le premier lot est prêt
		premier = true,
		attend = false,
	}
end

-- Taille du lot : assez d'orbes pour ~IntervalleLot secondes, et jamais moins que ce que l'habitat produit pendant un
-- vol plus le repos minimal (sinon le dragon repartirait aussitôt posé : les allers-retours incessants d'avant).
function VolsGroupes.tailleLot(dureeOrbe: number, volDuree: number, premier: boolean, cfg: Config): number
	if premier then
		return cfg.PremierLot
	end
	local d = math.max(0.1, dureeOrbe)
	local n = math.max(math.floor(cfg.IntervalleLot / d + 0.5), math.ceil((volDuree + cfg.ReposMin) / d))
	return math.clamp(n, cfg.OrbesMin, cfg.OrbesMax)
end

-- Capacité de l'habitat : au-delà la production s'arrête (équivalent de l'ancien « collecteur plein »).
function VolsGroupes.capacite(dureeOrbe: number, volDuree: number, cfg: Config): number
	return VolsGroupes.tailleLot(dureeOrbe, volDuree, false, cfg) * cfg.CapaciteLots
end

-- Avance l'état jusqu'à `now`. Renvoie (orbes produites, orbes déposées dans le collecteur) pendant cette étape.
function VolsGroupes.avancer(e: Etat, now: number, ctx: Contexte, cfg: Config): (number, number)
	local produites, deposees = 0, 0
	e.attend = false
	-- 1. production : même minuterie que l'ancien aller-retour (une orbe par durée, durée relue à chaque orbe)
	if now >= e.prodDebut + e.prodDuree then
		if e.enAttente >= VolsGroupes.capacite(ctx.dureeOrbe, ctx.volDuree, cfg) then
			e.attend = true -- habitat plein : la minuterie attend (comme l'ancien dragon devant un collecteur plein)
		else
			e.enAttente += 1
			produites += 1
			e.prodDebut = now
			e.prodDuree = ctx.dureeOrbe
		end
	end
	if e.enVol then
		-- 2. dépôt du lot à la fin du vol stationnaire au-dessus du collecteur
		if not e.deposeFait and now >= e.volDebut + e.volArrivee + e.depot then
			deposees = e.portees
			e.portees = 0
			e.deposeFait = true
		end
		-- 3. atterrissage
		if now >= e.volDebut + e.volDuree then
			e.enVol = false
			e.poseDepuis = now
			if not e.deposeFait then -- sécurité (vol publié plus court que prévu)
				deposees += e.portees
				e.portees = 0
				e.deposeFait = true
			end
		end
	end
	-- 4. départ : lot prêt, assez reposé, collecteur pas plein
	if not e.enVol then
		local lot = VolsGroupes.tailleLot(ctx.dureeOrbe, ctx.volDuree, e.premier, cfg)
		if e.enAttente >= lot and now - e.poseDepuis >= cfg.ReposMin then
			if ctx.collecteurPlein then
				e.attend = true
			else
				e.enVol = true
				e.volDebut = now
				e.volDuree = ctx.volDuree
				e.volArrivee = ctx.volArrivee
				e.depot = ctx.depot
				e.portees = e.enAttente
				e.enAttente = 0
				e.deposeFait = false
				e.premier = false
			end
		end
	end
	return produites, deposees
end

-- Orbes non encore livrées (retrait du dragon, départ du joueur) : elles sont créditées d'un coup, rien n'est perdu.
function VolsGroupes.vider(e: Etat): number
	local n = e.enAttente + e.portees
	e.enAttente, e.portees = 0, 0
	return n
end

return VolsGroupes
