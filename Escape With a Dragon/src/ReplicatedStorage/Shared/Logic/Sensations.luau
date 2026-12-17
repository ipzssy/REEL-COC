--!strict
-- V253 « game feel » : logique PURE des sensations (sans API Roblox), testée par tests/sensations.spec.luau.
-- Valeurs : Shared/Config/SensationsJeu (PROVISOIRE). Rien ici ne touche aux règles de jeu : on ne calcule que des
-- intensités, des durées et des libellés d'effets visuels / sonores.

local Sensations = {}

export type Plage = { min: number, max: number }

-- Intensité 0..1 d'une rareté (ordre 1 = Commun → 0 ; ordre max → 1).
function Sensations.intensite(ordre: number, ordreMax: number): number
	if ordreMax <= 1 then
		return 0
	end
	return math.clamp((ordre - 1) / (ordreMax - 1), 0, 1)
end

function Sensations.plage(p: Plage, k: number): number
	return p.min + (p.max - p.min) * math.clamp(k, 0, 1)
end

export type Prise = { arret: number, eclat: number, lumiere: number, flash: number, onde: number, bandeau: boolean }

-- Prise d'un œuf : tout est proportionnel à la rareté.
function Sensations.prise(ordre: number, cfg: any, ordreMax: number): Prise
	local k = Sensations.intensite(ordre, ordreMax)
	return {
		arret = Sensations.plage(cfg.ArretImage, k),
		eclat = math.floor(Sensations.plage(cfg.Eclat, k) + 0.5),
		lumiere = Sensations.plage(cfg.Lumiere, k),
		flash = Sensations.plage(cfg.Flash, k),
		onde = Sensations.plage(cfg.Onde, k),
		bandeau = ordre >= cfg.BandeauDes,
	}
end

-- Point d'un arc (saut de l'œuf) entre a et b, hauteur h au milieu ; t de 0 à 1. Composantes séparées (testable).
function Sensations.arc(ax: number, ay: number, az: number, bx: number, by: number, bz: number, h: number, t: number)
	local u = math.clamp(t, 0, 1)
	local e = 1 - (1 - u) * (1 - u) -- départ vif, arrivée douce
	return ax + (bx - ax) * e, ay + (by - ay) * e + h * 4 * u * (1 - u), az + (bz - az) * e
end

-- Tension 0..1 selon la distance au CORPS du gardien (courbe : monte surtout de près).
function Sensations.tension(distance: number, cfg: any): number
	local loin, proche = cfg.DistanceLoin, cfg.DistanceProche
	if distance >= loin then
		return 0
	elseif distance <= proche then
		return 1
	end
	local x = 1 - (distance - proche) / (loin - proche)
	return x ^ cfg.Exposant
end

-- Intervalle entre deux battements de cœur (nil : pas de battement sous le seuil).
function Sensations.intervalleBattement(tension: number, cfg: any): number?
	if tension < cfg.SeuilBattement then
		return nil
	end
	local k = (tension - cfg.SeuilBattement) / math.max(1e-6, 1 - cfg.SeuilBattement)
	return cfg.BattementLent + (cfg.BattementRapide - cfg.BattementLent) * math.clamp(k, 0, 1)
end

function Sensations.vignette(tension: number, cfg: any): number
	if tension <= 0 then
		return 0
	end
	return cfg.VignetteMin + (cfg.VignetteMax - cfg.VignetteMin) * math.clamp(tension, 0, 1)
end

-- Libellé lisible de la distance (aucun chiffre).
function Sensations.libelleDistance(distance: number, cfg: any): string
	for _, seuil in cfg.Indicateur do
		if distance <= seuil.jusqua then
			return seuil.texte
		end
	end
	return cfg.Indicateur[#cfg.Indicateur].texte
end

-- Suivi de la poursuite du joueur local. etat = { depuis: number? (début de la poursuite) }.
-- Événements : "debut" (un gardien me prend pour cible), "rattrape", "echappe" (la poursuite cesse alors que je
-- tiens toujours l'œuf, ou qu'il est en sécurité), "fin" (poursuite finie sans célébration : œuf lâché, trop court).
export type Suivi = { depuis: number? }
function Sensations.suiviPoursuite(
	etat: Suivi,
	chasse: boolean,
	porte: boolean,
	enSecurite: boolean,
	rattrape: boolean,
	maintenant: number,
	cfg: any
): (Suivi, string?)
	if chasse and not rattrape then
		if etat.depuis == nil then
			return { depuis = maintenant }, "debut"
		end
		return etat, nil
	end
	if etat.depuis == nil then
		return etat, nil
	end
	local duree = maintenant - etat.depuis
	if rattrape then
		return { depuis = nil }, "rattrape"
	end
	if (porte or enSecurite) and duree >= cfg.PoursuiteMinEchappe then
		return { depuis = nil }, "echappe"
	end
	return { depuis = nil }, "fin"
end

export type Eclosion = {
	duree: number,
	tremblements: number,
	amplitude: number,
	presentation: number,
	suspense: number,
	montee: boolean,
	riche: boolean,
	geste: string,
}

-- Paramètres de la cinématique d'éclosion selon la rareté : courte pour Commun, longue et riche dès Épique.
-- Courbe en racine : l'écart se creuse surtout entre Commun et Épique / Légendaire (12 raretés au catalogue).
function Sensations.eclosion(ordre: number, cfg: any, ordreMax: number): Eclosion
	local k = math.sqrt(Sensations.intensite(ordre, ordreMax))
	local riche = ordre >= cfg.RicheDes
	local geste = if riche then cfg.Gestes.riche elseif ordre >= 3 then cfg.Gestes.rare else cfg.Gestes.simple
	return {
		duree = Sensations.plage(cfg.Duree, k),
		tremblements = math.floor(Sensations.plage(cfg.Tremblements, k) + 0.5),
		amplitude = Sensations.plage(cfg.Amplitude, k),
		presentation = Sensations.plage(cfg.Presentation, k),
		suspense = Sensations.plage(cfg.Suspense, k),
		montee = ordre >= cfg.MonteeDes,
		riche = riche,
		geste = geste,
	}
end

-- Amplitude (degrés) du i-ème tremblement sur n : monte de 35 % à 100 % de l'amplitude finale.
function Sensations.tremblement(i: number, n: number, amplitude: number): number
	if n <= 1 then
		return amplitude
	end
	local k = (i - 1) / (n - 1)
	return amplitude * (0.35 + 0.65 * k)
end

-- Paliers franchis entre deux niveaux (0 si baisse ou première lecture).
function Sensations.paliersFranchis(avant: number?, apres: number): number
	if avant == nil or apres <= avant then
		return 0
	end
	return apres - avant
end

-- Jalon (quart) atteint par une progression 0..1 ; sert à afficher « +25 % » une seule fois par jalon.
function Sensations.jalon(progression: number, nombre: number): number
	return math.clamp(math.floor(progression * nombre + 1e-9), 0, nombre)
end

return Sensations
