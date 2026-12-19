--!strict
-- ROLL SUR SOCLES (2026-12-18 nuit, corrections groupées du propriétaire). PUR, testé avec Lune.
-- Un lancement active TOUS les socles débloqués (1 à 5) ; chaque socle tire indépendamment. Le prix total est
-- connu avant le lancement. La chance (amélioration indépendante du nombre de socles) s'applique à tous les socles.
local RollSocles = {}

export type Cfg = {
	StartingRollSlots: number,
	MaxRollSlots: number,
	PrixParSocle: number,
	PrixParRenaissance: number,
	LuckPerLevel: number,
	CopiesMax: number,
	RemboursementDoublon: number,
}

-- nombre de socles actifs pour un niveau d'amélioration « RollSlots » (anciens niveaux conservés, plafond 5)
function RollSocles.socles(niveau: number?, cfg: Cfg): number
	return math.clamp(cfg.StartingRollSlots + math.floor(niveau or 0), 1, cfg.MaxRollSlots)
end

function RollSocles.prixParSocle(renaissances: number?, cfg: Cfg): number
	return math.floor(cfg.PrixParSocle * (1 + cfg.PrixParRenaissance * math.max(0, renaissances or 0)) + 0.5)
end

local function prixLancement(socles: number, renaissances: number?, cfg: Cfg): number
	return socles * RollSocles.prixParSocle(renaissances, cfg)
end
RollSocles.prixLancement = prixLancement

-- multiplicateur de chance AFFICHÉ (par rang de rareté) : ×(1 + chance)
function RollSocles.multiplicateur(chance: number): number
	return 1 + math.max(0, chance)
end

-- texte « ×1,08 »
function RollSocles.texteChance(chance: number): string
	local m = RollSocles.multiplicateur(chance)
	local t = if m >= 10 then string.format("%.1f", m) else string.format("%.2f", m)
	t = string.gsub(t, "0+$", "")
	t = string.gsub(t, "%.$", "")
	return "×" .. string.gsub(t, "%.", ",")
end

-- probabilités par rareté à partir des probabilités par espèce
function RollSocles.parRarete(probas: { [string]: number }, rareteDe: (string) -> string?): { [string]: number }
	local out: { [string]: number } = {}
	for id, p in probas do
		local r = rareteDe(id)
		if r then
			out[r] = (out[r] or 0) + p
		end
	end
	return out
end

-- un nouvel exemplaire est-il un doublon à convertir ? (copies déjà possédées de l'espèce)
function RollSocles.doublon(copies: number, cfg: Cfg): boolean
	return copies >= cfg.CopiesMax
end

function RollSocles.remboursement(renaissances: number?, cfg: Cfg): number
	return math.floor(RollSocles.prixParSocle(renaissances, cfg) * cfg.RemboursementDoublon + 0.5)
end

-- V324 (brief du propriétaire) : le LANCEMENT est gratuit ; c'est l'ADOPTION d'un lézard tiré qui coûte des pièces.
-- Prix d'adoption = prix de l'espèce (catalogue) × (1 + PrixParRenaissance × Renaissances).
function RollSocles.prixAdoption(prixEspece: number, renaissances: number?, cfg: Cfg): number
	return math.floor(prixEspece * (1 + cfg.PrixParRenaissance * math.max(0, renaissances or 0)) + 0.5)
end

-- Un résultat V324 en attente d'adoption : { lizard, v = 2, adopte = false }.
function RollSocles.adoptable(r: any): boolean
	return type(r) == "table" and r.v == 2 and r.adopte ~= true and type(r.lizard) == "string"
end

-- Migration : l'ancien Roll laissait des lézards tirés GRATUITEMENT, non adoptés, dans les emplacements. Ils n'ont rien
-- coûté : on les efface (aucune perte). Les résultats du nouveau système (marqués `obtenu`) sont gardés.
function RollSocles.migrerResultats(rollSlots: { [string]: any }?): { [string]: any }
	local out = {}
	for k, r in (rollSlots or {}) :: { [string]: any } do
		if type(r) == "table" and (r.obtenu or r.v == 2) then -- V324 : les tirages en attente d'adoption restent
			out[k] = r
		end
	end
	return out
end

return RollSocles
