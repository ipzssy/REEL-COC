--!strict
-- Première expérience (V253, 2026-12-18, PROVISOIRE) : logique pure, testée par tests/premiereexperience.spec.luau.
-- Utilisée par le serveur (ProductionService) et la simulation du débutant (tests/progression_sim : Sim.debutant).
--
-- Déroulé visé pour un VRAI nouveau profil (aucune ressource injectée) :
--   0 s   apparition dans la cour de sa base, tourné vers son dragon (déjà posé dans l'habitat 1) ;
--   0-6 s accueil (client) : le dragon salue, la caméra le cadre, sautable ;
--   ~9 s  le joueur caresse son dragon (invite « Caresser », touche F) : 1re interaction ;
--   ~11 s le dragon, content, décolle avec ses 2 premières orbes (1er lot avancé, une seule fois par profil) ;
--   ~25 s le lézard vend : 1er revenu.
-- Le dragon de départ « attend » le joueur : sa production ne démarre qu'à la caresse, après l'accueil (plafonné) ou au
-- plus tard AttenteMax secondes après le chargement. Rien n'est bloqué : tout le reste du jeu est libre.

local PremiereExperience = {}

export type Config = {
	DureeOrbePremierLot: number,
	AttenteMax: number,
	AttenteApresBienvenue: number,
	DelaiApresCaresse: number,
}

export type Etat = {
	uid: string, -- dragon de départ concerné
	libereA: number, -- heure à laquelle sa production démarre
	bienvenueVue: boolean,
	caresse: boolean,
}

-- Nouveau profil : le dragon de départ attendra au plus AttenteMax secondes.
function PremiereExperience.nouvelle(uid: string, now: number, cfg: Config): Etat
	return { uid = uid, libereA = now + cfg.AttenteMax, bienvenueVue = false, caresse = false }
end

-- L'accueil est terminé (ou sauté) : le dragon attend encore au plus AttenteApresBienvenue secondes une caresse.
function PremiereExperience.bienvenue(e: Etat, now: number, cfg: Config)
	if e.bienvenueVue then
		return
	end
	e.bienvenueVue = true
	e.libereA = math.min(e.libereA, now + cfg.AttenteApresBienvenue)
end

-- Première caresse : le dragon part bientôt (jamais plus tard que prévu).
function PremiereExperience.caresse(e: Etat, now: number, cfg: Config)
	if e.caresse then
		return
	end
	e.caresse = true
	e.libereA = math.min(e.libereA, now + cfg.DelaiApresCaresse)
end

function PremiereExperience.liberee(e: Etat, now: number): boolean
	return now >= e.libereA
end

-- Durée de l'orbe en cours : avancée tant que le premier lot du profil n'est pas parti, normale ensuite.
function PremiereExperience.dureeOrbe(
	accelere: boolean,
	premierLotEnCours: boolean,
	normale: number,
	cfg: Config
): number
	if accelere and premierLotEnCours then
		return math.min(normale, cfg.DureeOrbePremierLot)
	end
	return normale
end

return PremiereExperience
