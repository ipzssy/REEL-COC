--!strict
-- V324 (brief §9) : cadeaux quotidiens, logique PURE (tests/cadeaux.spec.luau ; serveur : CadeauxService).
-- État sauvegardé : { serie = récompenses déjà prises dans le cycle (0..6), jour = dernier jour réclamé (UTC) }.
-- Réclamable une fois par jour ; jamais deux fois le même jour (contrôle serveur) ; aucune perte en cas d'absence.
local Cadeaux = {}

export type Etat = { serie: number, jour: number? }
export type Config = { Recompenses: { { pieces: number, grand: boolean? } }, ParRenaissance: number, DureeJour: number }

function Cadeaux.nouveau(): Etat
	return { serie = 0, jour = nil }
end

function Cadeaux.jourDe(t: number, cfg: Config): number
	return math.floor(t / cfg.DureeJour)
end

function Cadeaux.disponible(e: Etat, t: number, cfg: Config): boolean
	return e.jour == nil or Cadeaux.jourDe(t, cfg) > e.jour
end

-- rang (1..7) de la prochaine récompense
function Cadeaux.prochain(e: Etat, cfg: Config): number
	return (e.serie % #cfg.Recompenses) + 1
end

function Cadeaux.montant(rang: number, renaissances: number, cfg: Config): number
	local r = cfg.Recompenses[rang]
	return math.floor(r.pieces * (1 + math.max(0, renaissances) * cfg.ParRenaissance) + 0.5)
end

-- Réclame : renvoie (rang, pièces) ou nil si déjà réclamé aujourd'hui. Modifie l'état AVANT tout paiement.
function Cadeaux.reclamer(e: Etat, t: number, renaissances: number, cfg: Config): (number?, number?)
	if not Cadeaux.disponible(e, t, cfg) then
		return nil, nil
	end
	local rang = Cadeaux.prochain(e, cfg)
	e.jour = Cadeaux.jourDe(t, cfg)
	e.serie = rang % #cfg.Recompenses
	return rang, Cadeaux.montant(rang, renaissances, cfg)
end

return Cadeaux
