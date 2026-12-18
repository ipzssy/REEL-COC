--!strict
-- Piste draconique : logique pure (sans API Roblox), testée par tests/pistedraconique.spec.luau.
-- Le serveur (Services/PisteService) est seul à faire avancer la progression, d'après le temps RÉELLEMENT passé sur la
-- piste (jamais de gain hors ligne ni de rattrapage).

local PisteDraconique = {}

export type Config = {
	Max: number,
	SecondesBase: number,
	SecondesPente: number,
	SecondesExposant: number,
	VitesseParNiveau: number,
	VitesseMax: number,
}

export type Etat = { level: number, progress: number }

-- secondes pour passer du niveau P au niveau P+1 ; nil au maximum
function PisteDraconique.secondes(P: number, cfg: Config): number?
	local p = math.max(0, math.floor(P))
	if p >= cfg.Max then
		return nil
	end
	return math.floor(cfg.SecondesBase + cfg.SecondesPente * p ^ cfg.SecondesExposant + 0.5)
end

-- secondes cumulées depuis le niveau 0 jusqu'au niveau P
function PisteDraconique.secondesCumulees(P: number, cfg: Config): number
	local n = 0
	for i = 0, math.min(math.floor(P), cfg.Max) - 1 do
		n += PisteDraconique.secondes(i, cfg) :: number
	end
	return n
end

-- état sûr (sauvegarde absente, ancienne ou abîmée)
function PisteDraconique.normaliser(e: any, cfg: Config): Etat
	local function sur(x: any): number
		local v = tonumber(x)
		if not v or v ~= v or v == math.huge or v < 0 then
			return 0
		end
		return v
	end
	local lvl = math.clamp(math.floor(sur(if type(e) == "table" then e.level else nil)), 0, cfg.Max)
	local prog = sur(if type(e) == "table" then e.progress else nil)
	if lvl >= cfg.Max then
		prog = 0
	end
	return { level = lvl, progress = prog }
end

-- Migration des anciennes sauvegardes : le niveau de piste part du niveau de Force déjà acquis (achats + ancienne
-- station). Rien n'est retiré : la Force reste au moins à son ancienne valeur, la vitesse aussi (voir vitesse()).
function PisteDraconique.migrer(ancienneForce: number, cfg: Config): Etat
	return { level = math.clamp(math.floor(tonumber(ancienneForce) or 0), 0, cfg.Max), progress = 0 }
end

-- avance de « dt » secondes passées sur la piste ; renvoie l'état suivant et le nombre de niveaux gagnés
function PisteDraconique.avancer(e: Etat, dt: number, cfg: Config): (Etat, number)
	local n = PisteDraconique.normaliser(e, cfg)
	local besoin = PisteDraconique.secondes(n.level, cfg)
	if not besoin then
		return n, 0
	end
	n.progress += math.max(0, dt)
	local gagne = 0
	while besoin and n.progress >= besoin do
		n.progress -= besoin
		n.level += 1
		gagne += 1
		besoin = PisteDraconique.secondes(n.level, cfg)
	end
	if not besoin then
		n.progress = 0
	end
	return n, gagne
end

-- fraction (0..1) vers le niveau suivant
function PisteDraconique.fraction(e: Etat, cfg: Config): number
	local besoin = PisteDraconique.secondes(e.level, cfg)
	if not besoin then
		return 1
	end
	return math.clamp(e.progress / besoin, 0, 1)
end

-- vitesse permanente (studs/s) : celle du niveau de piste, jamais moins que l'ancienne station (ancienBonus)
function PisteDraconique.vitesse(P: number, ancienBonus: number, cfg: Config): number
	local v = math.min(cfg.VitesseMax, math.max(0, math.floor(P)) * cfg.VitesseParNiveau)
	return math.max(v, math.max(0, ancienBonus or 0))
end

-- niveau de Force effectif : celui de la piste, jamais moins que l'ancien niveau (achats d'avant)
function PisteDraconique.force(P: number, ancienneForce: number): number
	return math.max(math.floor(P), math.floor(ancienneForce or 0))
end

-- palier visuel de l'œuf (indice dans cfg.Oeufs) pour le niveau P
function PisteDraconique.palierOeuf(P: number, paliers: { any }): number
	local k = 1
	for i, o in paliers do
		if P >= o.niveau then
			k = i
		end
	end
	return k
end

return PisteDraconique
