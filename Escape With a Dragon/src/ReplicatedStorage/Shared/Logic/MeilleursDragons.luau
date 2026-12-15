--!strict
-- Phase 2 (intégration) : « Équiper les meilleurs » (logique pure, tests/meilleursdragons.spec.luau).
-- Choisit les dragons posés sur les dalles de production selon un critère : production, vitesse, puissance ou
-- utilisation générale (moyenne des trois, chacune rapportée au meilleur dragon du joueur).
-- Règles :
-- * un dragon monture ou compagnon n'est jamais déplacé (un seul rôle à la fois) ;
-- * un favori (cadenas) déjà posé garde sa dalle : il n'est jamais retiré par ce bouton ;
-- * aucune créature n'est supprimée : les dragons écartés retournent simplement en réserve ;
-- * résultat déterministe (égalité départagée par l'identifiant).
local MeilleursDragons = {}

export type Mode = "production" | "vitesse" | "puissance" | "general"
MeilleursDragons.MODES = { "production", "vitesse", "puissance", "general" } :: { Mode }
MeilleursDragons.LIBELLES = {
	production = "Production",
	vitesse = "Vitesse",
	puissance = "Puissance",
	general = "Général",
} :: { [string]: string }

export type Entree = {
	uid: string,
	slot: number?,
	locked: boolean?,
	role: string?, -- "mount" | "companion" | nil
	production: number, -- orbes par minute (hors multiplicateurs communs à tous les dragons)
	vitesse: number, -- 1 / durée de l'aller-retour
	puissance: number,
}

local function valide(m: any): boolean
	return m == "production" or m == "vitesse" or m == "puissance" or m == "general"
end
MeilleursDragons.valide = valide

-- note d'un dragon pour ce critère (maxima : les meilleures valeurs du joueur, jamais 0)
function MeilleursDragons.note(e: Entree, mode: Mode, max: { [string]: number }): number
	if mode == "production" then
		return e.production
	elseif mode == "vitesse" then
		return e.vitesse
	elseif mode == "puissance" then
		return e.puissance
	end
	return (e.production / max.production + e.vitesse / max.vitesse + e.puissance / max.puissance) / 3
end

-- Renvoie la nouvelle affectation { [uid] = dalle } (les dragons absents de la table ne sont sur aucune dalle) et le
-- nombre de dragons dont la place change.
function MeilleursDragons.choisir(liste: { Entree }, places: number, mode: Mode): ({ [string]: number }, number)
	assert(valide(mode), "critère inconnu")
	local max = { production = 1e-9, vitesse = 1e-9, puissance = 1e-9 }
	for _, e in liste do
		max.production = math.max(max.production, e.production)
		max.vitesse = math.max(max.vitesse, e.vitesse)
		max.puissance = math.max(max.puissance, e.puissance)
	end
	local res: { [string]: number } = {}
	local prises: { [number]: boolean } = {}
	-- 1. favoris déjà posés : ils restent
	for _, e in liste do
		if e.locked and e.slot and not e.role and e.slot <= places and not prises[e.slot] then
			res[e.uid] = e.slot
			prises[e.slot] = true
		end
	end
	-- 2. candidats : tous les autres dragons sans rôle, du meilleur au moins bon
	local cand: { Entree } = {}
	for _, e in liste do
		if not e.role and not res[e.uid] then
			table.insert(cand, e)
		end
	end
	local notes: { [string]: number } = {}
	for _, e in cand do
		notes[e.uid] = MeilleursDragons.note(e, mode, max)
	end
	table.sort(cand, function(a, b)
		if notes[a.uid] ~= notes[b.uid] then
			return notes[a.uid] > notes[b.uid]
		end
		return a.uid < b.uid
	end)
	-- 3. dalles libres : un élu déjà posé garde sa dalle (moins de mouvements), les autres prennent les suivantes
	local libres = places
	for _ in prises do
		libres -= 1
	end
	local elus: { Entree } = {}
	for i = 1, math.max(0, libres) do
		elus[i] = cand[i]
	end
	for _, e in elus do
		if e.slot and e.slot <= places and not prises[e.slot] then
			res[e.uid] = e.slot
			prises[e.slot] = true
		end
	end
	local d = 1
	for _, e in elus do
		if not res[e.uid] then
			while prises[d] do
				d += 1
			end
			res[e.uid] = d
			prises[d] = true
		end
	end
	local changes = 0
	for _, e in liste do
		if res[e.uid] ~= e.slot and not e.role then
			changes += 1
		end
	end
	return res, changes
end

return MeilleursDragons
