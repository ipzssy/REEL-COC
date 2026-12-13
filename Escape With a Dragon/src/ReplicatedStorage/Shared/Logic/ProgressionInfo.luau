--!strict
-- CQ V10 final : informations de progression affichées dans le menu Améliorer (logique pure, sans API Roblox).
-- Règle d'accès = celle du simulateur F4 : un biome est « accessible » avec un œuf quand la vitesse de portage atteint
-- au moins Marge × la vitesse de son gardien (l'avance prise au moment du vol compense le reste). ESTIMATION.
-- Formules recopiées d'Economy (carrySpeedFactorF, guardianSpeed) : le test vérifie qu'elles restent identiques.

export type Cfg = {
	PenaltyPerKg: number,
	MinFactor: number,
	MaxStrengthLevel: number,
	Relief: number,
	GuardianBase: number,
	GuardianPerBiome: number,
	Marge: number,
	Biomes: number,
}

local P = {}

-- facteur de vitesse avec un œuf de ce poids (plancher F4 de la taille compris)
function P.facteur(poids: number, plancher: number, force: number, nivForce: number, cfg: Cfg): number
	local excess = math.max(0, poids - force * 0.5)
	local base = math.max(cfg.MinFactor, 1 - excess * cfg.PenaltyPerKg)
	local r = math.clamp(nivForce / math.max(1, cfg.MaxStrengthLevel), 0, 1)
	return math.min(base, 1 - plancher * (1 - cfg.Relief * r))
end

function P.gardien(b: number, cfg: Cfg): number
	return cfg.GuardianBase + cfg.GuardianPerBiome * (b - 1)
end

-- dernier biome accessible avec cette vitesse de portage (0 si aucun)
function P.biomeMax(vitessePortage: number, cfg: Cfg): number
	local best = 0
	for b = 1, cfg.Biomes do
		if vitessePortage >= P.gardien(b, cfg) * cfg.Marge - 1e-9 then
			best = b
		end
	end
	return best
end

-- vitesse à pied (sans œuf) nécessaire pour le biome b avec ce facteur de portage
function P.vitesseRequise(b: number, facteur: number, cfg: Cfg): number
	return P.gardien(b, cfg) * cfg.Marge / math.max(1e-6, facteur)
end

-- poids porté sans aucun ralentissement dû au poids (le plancher de taille reste)
function P.poidsSansRalentir(force: number): number
	return force * 0.5
end

return P
