--!strict
-- Entraînement de FORCE du personnage (corrections du propriétaire, 2026-12-16). Logique pure, testée par
-- tests/entrainementforce.spec.luau. Le serveur (Services/ForceService) est seul à appeler `repetition`.
--
-- Principes :
-- - gratuit et illimité : aucune pièce, aucune limite quotidienne ; seule la cadence est bornée ;
-- - le niveau est celui de la Force existante (upgrades.Strength) : les niveaux achetés avant sont conservés ;
-- - la progression vers le niveau suivant (répétitions) est sauvegardée : une interruption ne perd rien ;
-- - aucun gain hors ligne ni « rattrapage » : un message accepté vaut UNE répétition, quel que soit le temps écoulé.

local EntrainementForce = {}

export type Config = {
	RepIntervalSeconds: number,
	RepBurst: number,
	RepsBase: number,
	RepsPente: number,
	RepsExposant: number,
}

-- Progression sauvegardée : répétitions faites vers le niveau suivant, et total (statistique).
export type Etat = { reps: number, total: number }

-- Répétitions pour passer du niveau L-1 au niveau L (L >= 1).
function EntrainementForce.repetitionsPourNiveau(L: number, cfg: Config): number
	if L < 1 then
		return 0
	end
	return math.max(1, math.floor(cfg.RepsBase + cfg.RepsPente * L ^ cfg.RepsExposant + 0.5))
end

-- Répétitions cumulées depuis le niveau 0 jusqu'au niveau L.
function EntrainementForce.repetitionsCumulees(L: number, cfg: Config): number
	local n = 0
	for i = 1, math.floor(L) do
		n += EntrainementForce.repetitionsPourNiveau(i, cfg)
	end
	return n
end

-- Temps minimal (cadence maximale) pour atteindre le niveau L depuis 0.
function EntrainementForce.secondesCumulees(L: number, cfg: Config): number
	return EntrainementForce.repetitionsCumulees(L, cfg) * cfg.RepIntervalSeconds
end

-- État sûr (sauvegarde absente, ancienne ou abîmée).
function EntrainementForce.normaliser(e: any): Etat
	local reps = if type(e) == "table" then tonumber(e.reps) else nil
	local total = if type(e) == "table" then tonumber(e.total) else nil
	local function sur(x: number?): number
		if not x or x ~= x or x == math.huge or x < 0 then
			return 0
		end
		return math.floor(x)
	end
	return { reps = sur(reps), total = sur(total) }
end

-- Cadence (seau de jetons) : le crédit grandit d'une répétition par RepIntervalSeconds, plafonné à RepBurst (la gigue du
-- réseau peut rapprocher deux messages sans rien faire perdre, mais aucun crédit ne s'accumule au-delà : pas de
-- « rattrapage », pas de gain hors ligne). Une répétition consomme 1 crédit. Le temps qui recule ne crédite rien.
-- Renvoie (acceptée, nouveau crédit).
function EntrainementForce.cadence(credit: number, derniere: number, maintenant: number, cfg: Config): (boolean, number)
	local dt = math.max(0, maintenant - derniere)
	local c = math.min(cfg.RepBurst, math.max(0, credit) + dt / cfg.RepIntervalSeconds)
	if c >= 1 then
		return true, c - 1
	end
	return false, c
end

-- Ajoute UNE répétition. Renvoie le nouveau niveau, le nouvel état et le nombre de niveaux gagnés (0 ou 1).
-- Au niveau maximal, la répétition compte dans le total mais la progression reste à 0.
function EntrainementForce.repetition(niveau: number, etat: Etat, max: number, cfg: Config): (number, Etat, number)
	local e = EntrainementForce.normaliser(etat)
	local n = math.clamp(math.floor(niveau), 0, max)
	e.total += 1
	if n >= max then
		e.reps = 0
		return n, e, 0
	end
	e.reps += 1
	if e.reps >= EntrainementForce.repetitionsPourNiveau(n + 1, cfg) then
		e.reps = 0
		return n + 1, e, 1
	end
	return n, e, 0
end

-- Fraction (0..1) du niveau suivant, pour la jauge. 1 au maximum.
function EntrainementForce.fraction(niveau: number, etat: Etat, max: number, cfg: Config): number
	if niveau >= max then
		return 1
	end
	local besoin = EntrainementForce.repetitionsPourNiveau(niveau + 1, cfg)
	return math.clamp(EntrainementForce.normaliser(etat).reps / besoin, 0, 1)
end

return EntrainementForce
