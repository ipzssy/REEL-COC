--!strict
-- Phase 9 (CQ V4) : entraînement de vitesse et lézards explorateurs. Logique pure (sans API Roblox), testée par
-- tests/speedbonus.spec.luau. Les valeurs viennent de GameConfig.Training et GameConfig.Explorers (PROVISOIRES).

local SpeedBonus = {}

export type TrainingCfg = {
	PerLevel: number, -- studs/s gagnés par palier terminé
	MaxLevel: number,
	SessionSeconds: number, -- durée d'une séance (un palier)
	PriceBase: number,
	PriceGrowth: number,
}

export type ExplorerCfg = {
	Base: number,
	PerRarity: number, -- par rang de rareté (0 = Commun)
	PerLevel: number,
	MaxLevel: number,
	Cap: number, -- cumul plafonné
	WithEgg: number, -- part du bonus conservée en portant un œuf
	StartingSlots: number,
	MaxSlots: number,
	SlotPrices: { number },
	UpgradeBase: number,
	UpgradeGrowth: number,
}

export type Training = { level: number, progress: number, unlocked: number }

-- ===== Entraînement =====

-- vitesse permanente (studs/s) apportée par les paliers terminés
function SpeedBonus.trainingFlat(level: number, cfg: TrainingCfg): number
	return math.clamp(math.floor(level), 0, cfg.MaxLevel) * cfg.PerLevel
end

-- prix (pièces) de la séance qui mène au palier level + 1 ; nil au maximum
function SpeedBonus.trainingPrice(level: number, cfg: TrainingCfg): number?
	if level >= cfg.MaxLevel then
		return nil
	end
	return math.floor(cfg.PriceBase * cfg.PriceGrowth ^ level + 0.5)
end

-- avance d'une séance : renvoie l'état suivant et le nombre de paliers gagnés (jamais au-delà de ce qui est payé)
function SpeedBonus.trainingAdvance(t: Training, seconds: number, cfg: TrainingCfg): (Training, number)
	local n = { level = t.level, progress = t.progress, unlocked = t.unlocked }
	if n.unlocked <= n.level or n.level >= cfg.MaxLevel then
		return n, 0
	end
	n.progress += math.max(0, seconds)
	local gained = 0
	while n.progress >= cfg.SessionSeconds and n.unlocked > n.level and n.level < cfg.MaxLevel do
		n.progress -= cfg.SessionSeconds
		n.level += 1
		gained += 1
	end
	if n.unlocked <= n.level then
		n.progress = 0 -- séance terminée : rien ne se perd, la suivante démarre à zéro
	end
	return n, gained
end

-- ===== Entraînement AUTOMATIQUE (2026-12-18, corrections du propriétaire) =====
-- Gratuit et sans limite de durée : le joueur se tient dans le cercle de la station, le temps passé s'accumule et chaque
-- palier atteint donne PerLevel studs/s pour toujours. Paliers de plus en plus longs (AutoSecondsBase × AutoGrowth^niveau).
-- Le champ « unlocked » des anciennes sauvegardes (séances payées) n'est plus utilisé ; rien n'est perdu.
export type AutoCfg = { PerLevel: number, MaxLevel: number, AutoSecondsBase: number, AutoGrowth: number }

-- secondes de présence pour passer du palier level au palier level + 1 ; nil au maximum
function SpeedBonus.trainingAutoSeconds(level: number, cfg: AutoCfg): number?
	if level >= cfg.MaxLevel then
		return nil
	end
	return math.floor(cfg.AutoSecondsBase * cfg.AutoGrowth ^ math.max(0, level) + 0.5)
end

-- avance de « seconds » secondes dans le cercle ; renvoie l'état suivant et le nombre de paliers gagnés
function SpeedBonus.trainingAutoAdvance(t: Training, seconds: number, cfg: AutoCfg): (Training, number)
	local n = { level = math.max(0, math.floor(t.level or 0)), progress = math.max(0, t.progress or 0), unlocked = 0 }
	local gained = 0
	local besoin = SpeedBonus.trainingAutoSeconds(n.level, cfg)
	if not besoin then
		n.progress = 0
		return n, 0
	end
	n.progress += math.max(0, seconds)
	while besoin and n.progress >= besoin do
		n.progress -= besoin
		n.level += 1
		gained += 1
		besoin = SpeedBonus.trainingAutoSeconds(n.level, cfg)
	end
	if not besoin then
		n.progress = 0
	end
	return n, gained
end

-- ===== Explorateurs =====

function SpeedBonus.explorerValue(rarityRank: number, level: number, cfg: ExplorerCfg): number
	local lv = math.clamp(math.floor(level), 0, cfg.MaxLevel)
	return cfg.Base + cfg.PerRarity * math.max(0, rarityRank) + cfg.PerLevel * lv
end

-- cumul plafonné ; avec un œuf, seule une part du bonus est conservée (la poursuite reste tendue)
function SpeedBonus.explorerTotal(values: { number }, carrying: boolean, cfg: ExplorerCfg): number
	local sum = 0
	for _, v in values do
		sum += v
	end
	sum = math.min(cfg.Cap, sum)
	return if carrying then sum * cfg.WithEgg else sum
end

function SpeedBonus.explorerSlots(bought: number, cfg: ExplorerCfg): number
	return math.min(cfg.MaxSlots, cfg.StartingSlots + math.max(0, bought))
end

-- prix de l'emplacement suivant ; nil quand tout est débloqué
function SpeedBonus.explorerSlotPrice(bought: number, cfg: ExplorerCfg): number?
	return cfg.SlotPrices[bought + 1]
end

-- prix du niveau suivant d'un explorateur (plus cher pour les raretés hautes, qui donnent davantage)
function SpeedBonus.explorerUpgradePrice(rarityRank: number, level: number, cfg: ExplorerCfg): number?
	if level >= cfg.MaxLevel then
		return nil
	end
	return math.floor(cfg.UpgradeBase * (1 + 0.35 * math.max(0, rarityRank)) * cfg.UpgradeGrowth ^ level + 0.5)
end

-- changement de rôle : un lézard n'a jamais deux rôles ; nombre d'explorateurs limité aux emplacements
function SpeedBonus.setRole(lizards: { [string]: any }, uid: string, role: string, slots: number): (boolean, string?)
	local l = lizards[uid]
	if not l then
		return false, "Lézard introuvable."
	end
	if role ~= "explorer" and role ~= "harvester" then
		return false, "Rôle inconnu."
	end
	if role == "explorer" then
		if l.role == "explorer" then
			return true, nil
		end
		local n = 0
		for _, x in lizards do
			if x.role == "explorer" then
				n += 1
			end
		end
		if n >= slots then
			return false, "Tous tes emplacements d'explorateur sont occupés."
		end
		l.role = "explorer"
		l.rest = nil -- un explorateur n'est plus « au repos » à la base
	else
		l.role = nil -- récolteur : le rôle par défaut (anciennes sauvegardes)
	end
	return true, nil
end

return SpeedBonus
