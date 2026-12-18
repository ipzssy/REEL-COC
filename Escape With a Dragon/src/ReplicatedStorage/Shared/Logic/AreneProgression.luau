--!strict
-- Arène : progression du joueur (logique pure). PROVISOIRE.
-- Cote cachée (Elo, K 32, départ 1 000) et points de rang affichés (option A : une défaite retire des points, mais
-- jamais sous le seuil du plus haut palier atteint). Médailles draconiques (plafond hebdomadaire, 1re victoire du jour),
-- récompenses DÉTERMINÉES (conditions fixes, aucun tirage, aucune vente), données du profil et leur normalisation.
-- Aucun gain en entraînement ; aucune médaille pour celui qui abandonne.

local AreneProgression = {}

local SEMAINE = 7 * 86400
local JOUR = 86400

-- Données d'arène du profil (bloc `arena`, ajouté par DataService aux anciennes sauvegardes via son modèle).
function AreneProgression.defauts(cfg: any): { [string]: any }
	local d = cfg.Cote.Depart
	return {
		v = 1,
		saison = cfg.Cote.Saison,
		cote = d,
		points = d,
		palierMax = AreneProgression.palier(d, cfg),
		medailles = 0,
		semaine = -1,
		medaillesSemaine = 0,
		refletSemaine = 0,
		jourVictoire = -1,
		victoires = 0,
		defaites = 0,
		nuls = 0,
		abandons = 0,
		duels = 0,
		possede = {},
		titre = nil,
	}
end

local function nombre(x: any, defaut: number): number
	if type(x) ~= "number" or x ~= x or x == math.huge or x == -math.huge then
		return defaut
	end
	return x
end

-- Complète un bloc d'arène ancien ou partiel sans rien effacer (champs inconnus conservés).
function AreneProgression.normaliser(a: any, cfg: any): { [string]: any }
	if type(a) ~= "table" then
		return AreneProgression.defauts(cfg)
	end
	local d = AreneProgression.defauts(cfg)
	for k, v in d do
		if a[k] == nil then
			a[k] = v
		elseif type(v) == "number" then
			a[k] = nombre(a[k], v)
		end
	end
	if type(a.possede) ~= "table" then
		a.possede = {}
	end
	if a.titre ~= nil and type(a.titre) ~= "string" then
		a.titre = nil
	end
	a.palierMax = math.clamp(math.floor(a.palierMax), 1, #cfg.Paliers)
	return a
end

-- Palier (indice 1 à 8) correspondant à des points de rang.
function AreneProgression.palier(points: number, cfg: any): number
	local p = 1
	for i, t in cfg.Paliers do
		if points >= t.seuil then
			p = i
		end
	end
	return p
end

-- Variation Elo pour A (score 1 / 0,5 / 0). B reçoit l'opposé : somme nulle.
function AreneProgression.elo(coteA: number, coteB: number, scoreA: number, k: number): number
	local attendu = 1 / (1 + 10 ^ ((coteB - coteA) / 400))
	return k * (scoreA - attendu)
end

function AreneProgression.semaine(t: number): number
	return math.floor(t / SEMAINE)
end
function AreneProgression.jour(t: number): number
	return math.floor(t / JOUR)
end

local function nouvelleSemaine(a: any, t: number)
	local s = AreneProgression.semaine(t)
	if a.semaine ~= s then
		a.semaine = s
		a.medaillesSemaine = 0
		a.refletSemaine = 0
	end
end

-- Ajoute des médailles dans la limite du plafond hebdomadaire. Renvoie le nombre réellement gagné.
function AreneProgression.gagnerMedailles(a: any, n: number, t: number, cfg: any): number
	nouvelleSemaine(a, t)
	local g = math.max(0, math.min(n, cfg.Medailles.PlafondSemaine - a.medaillesSemaine))
	a.medailles += g
	a.medaillesSemaine += g
	return g
end

-- Récompenses débloquées par les conditions fixes (palier, victoires, duels). Renvoie les nouveaux ids.
function AreneProgression.debloquer(a: any, cfg: any): { string }
	local nouveaux = {}
	for _, r in cfg.Recompenses do
		if not a.possede[r.id] then
			local ok = (r.condition == "palier" and a.palierMax >= r.valeur)
				or (r.condition == "victoires" and a.victoires >= r.valeur)
				or (r.condition == "duels" and a.duels >= r.valeur)
			if ok then
				a.possede[r.id] = true
				table.insert(nouveaux, r.id)
			end
		end
	end
	return nouveaux
end

export type Bilan = {
	score: number,
	deltaCote: number,
	deltaPoints: number,
	medailles: number,
	palierAvant: number,
	palierApres: number,
	debloques: { string },
	premiereDuJour: boolean,
}

-- Applique le résultat d'un duel CLASSÉ au bloc d'arène. Le serveur seul l'appelle, après la fin du match.
-- o : score (1 / 0,5 / 0), coteAdverse, abandon (ce joueur a quitté ou s'est déconnecté), t (os.time()).
function AreneProgression.appliquer(
	a: any,
	o: { score: number, coteAdverse: number, abandon: boolean, t: number },
	cfg: any
): Bilan
	local avant = a.palierMax
	local delta = AreneProgression.elo(a.cote, o.coteAdverse, o.score, cfg.Cote.K)
	a.cote += delta
	local plancher = cfg.Paliers[a.palierMax].seuil
	local pointsAvant = a.points
	if delta >= 0 then
		a.points += delta
	else
		a.points = math.max(plancher, a.points + delta) -- on ne redescend jamais sous un palier atteint
	end
	a.palierMax = math.max(a.palierMax, AreneProgression.palier(a.points, cfg))
	a.duels += 1
	local gain, premiere = 0, false
	if o.abandon then
		a.abandons += 1
		a.defaites += 1
	elseif o.score == 1 then
		a.victoires += 1
		gain = cfg.Medailles.Victoire
		local j = AreneProgression.jour(o.t)
		if a.jourVictoire ~= j then
			a.jourVictoire = j
			premiere = true
			gain += cfg.Medailles.PremiereVictoireJour
		end
	elseif o.score == 0 then
		a.defaites += 1
		gain = cfg.Medailles.Defaite
	else
		a.nuls += 1
		gain = cfg.Medailles.Nul
	end
	local medailles = if gain > 0 then AreneProgression.gagnerMedailles(a, gain, o.t, cfg) else 0
	return {
		score = o.score,
		deltaCote = delta,
		deltaPoints = a.points - pointsAvant,
		medailles = medailles,
		palierAvant = avant,
		palierApres = a.palierMax,
		debloques = AreneProgression.debloquer(a, cfg),
		premiereDuJour = premiere,
	}
end

-- Le Reflet d'un joueur a gagné : petite part de médailles (plafond propre). Rien n'est perdu si le Reflet perd.
function AreneProgression.refletVictorieux(a: any, t: number, cfg: any): number
	nouvelleSemaine(a, t)
	local g = math.max(0, math.min(cfg.Medailles.Reflet, cfg.Medailles.RefletPlafondSemaine - a.refletSemaine))
	if g <= 0 then
		return 0
	end
	a.refletSemaine += g
	return AreneProgression.gagnerMedailles(a, g, t, cfg)
end

function AreneProgression.recompense(id: string, cfg: any): any
	for _, r in cfg.Recompenses do
		if r.id == id then
			return r
		end
	end
	return nil
end

-- Réclamer une récompense : échange en médailles (condition "medailles"), ou porter un titre déjà possédé.
-- Renvoie (ok, message).
function AreneProgression.reclamer(a: any, id: string, cfg: any): (boolean, string)
	local r = AreneProgression.recompense(id, cfg)
	if not r then
		return false, "Récompense inconnue"
	end
	if a.possede[id] then
		if r.type ~= "titre" then
			return false, "Déjà obtenue"
		end
		a.titre = if a.titre == id then nil else id
		return true, if a.titre then "Titre porté : " .. r.nom else "Titre retiré"
	end
	if r.condition ~= "medailles" then
		return false, "Condition pas encore remplie"
	end
	if a.medailles < r.valeur then
		return false, "Pas assez de médailles draconiques"
	end
	a.medailles -= r.valeur
	a.possede[id] = true
	if r.type == "titre" and a.titre == nil then
		a.titre = id
	end
	return true, "Obtenu : " .. r.nom
end

-- Remise de saison douce : cote ramenée à mi-chemin du départ, points = cote, palier recalculé.
function AreneProgression.remiseSaison(a: any, saison: number, cfg: any)
	if a.saison == saison then
		return
	end
	local d = cfg.Cote.Depart
	a.cote = d + (a.cote - d) * cfg.Cote.SaisonRemise
	a.points = a.cote
	a.palierMax = AreneProgression.palier(a.points, cfg)
	a.saison = saison
end

return AreneProgression
