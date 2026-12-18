-- Report v181 -> dépôt pour ProgressionInfo (généré par generer.py ; à exécuter en mode Edit dans la place PRIVÉE)
local function empreinte(s)
	s = string.gsub(s, "\r", "")
	local h = 0
	for i = 1, #s do
		h = (h * 131 + string.byte(s, i)) % 1000000007
	end
	return #s, h
end
local cible = game.ReplicatedStorage.Shared.Logic.ProgressionInfo
local l, h = empreinte(cible.Source)
if l == 3425 and h == 759262966 then
	return "ProgressionInfo : déjà à jour, rien écrit"
end
if not (l == 2893 and h == 944355055) then
	return "ProgressionInfo : REFUS, le script de la place n'est pas la version v181 attendue (" .. l .. " octets)"
end
cible.Source = [=====[--!strict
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
	-- Validation conditionnelle phase 1 : si présents, le menu Améliorer applique la MÊME règle que l'indicateur
	-- affiché sur l'œuf (« Accessible » aux nids 2 et 3) au lieu de Marge × gardien. Une seule vérité pour le joueur.
	Seuils: { [string]: number }?,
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

-- vitesse de portage minimale pour qu'un œuf de ce biome soit « Accessible » (nids 2 et 3)
function P.seuilAccessible(b: number, cfg: Cfg): number
	if cfg.Seuils then
		return P.gardien(b, cfg) + cfg.Seuils.Accessible
	end
	return P.gardien(b, cfg) * cfg.Marge
end

-- dernier biome accessible avec cette vitesse de portage (0 si aucun)
function P.biomeMax(vitessePortage: number, cfg: Cfg): number
	local best = 0
	for b = 1, cfg.Biomes do
		if vitessePortage >= P.seuilAccessible(b, cfg) - 1e-9 then
			best = b
		end
	end
	return best
end

-- vitesse à pied (sans œuf) nécessaire pour le biome b avec ce facteur de portage
function P.vitesseRequise(b: number, facteur: number, cfg: Cfg): number
	return P.seuilAccessible(b, cfg) / math.max(1e-6, facteur)
end

-- poids porté sans aucun ralentissement dû au poids (le plancher de taille reste)
function P.poidsSansRalentir(force: number): number
	return force * 0.5
end

-- CQ final phase 1 : indicateur affiché AVANT de voler un œuf (règle « porte ×1,2 » appliquée). Seuils tirés des
-- 516 poursuites réelles (COMPARATIF_POURSUITES.md) : on s'échappe quand la vitesse EN PORTANT atteint environ
-- « vitesse du gardien − 1,5 ». Le nid 1, juste à côté du gardien, demande environ 1,5 de vitesse de plus.
-- PROVISOIRE : seuils réglables dans GameConfig.Guardian.RiskThresholds.
export type Risque = "Accessible" | "Risque" | "TresDifficile"
function P.risque(vitessePortage: number, biome: number, nid: number, cfg: Cfg, seuils: { [string]: number }): Risque
	local ecart = vitessePortage - P.gardien(biome, cfg)
	if nid == 1 then
		ecart -= seuils.Nid1Malus
	end
	if ecart >= seuils.Accessible - 1e-9 then
		return "Accessible"
	elseif ecart >= seuils.Risque - 1e-9 then
		return "Risque"
	end
	return "TresDifficile"
end

P.LibelleRisque = { Accessible = "Accessible", Risque = "Risqué", TresDifficile = "Très difficile" }

return P
]=====]
local l2, h2 = empreinte(cible.Source)
return "ProgressionInfo : "
	.. (if l2 == 3425 and h2 == 759262966 then "reporté et vérifié" else "ÉCHEC de vérification après écriture")
