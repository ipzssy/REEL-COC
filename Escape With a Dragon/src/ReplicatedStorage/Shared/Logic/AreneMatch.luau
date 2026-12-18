--!strict
-- Arène : déroulé d'un MATCH 1 contre 1 (logique pure). PROVISOIRE.
-- 2 manches gagnantes (3 au plus) ; avant chaque manche, chaque côté choisit un dragon de son équipe pas encore
-- utilisé (à défaut : le premier disponible ; une équipe de moins de 3 dragons peut réutiliser un dragon une fois tous
-- employés). Manche nulle possible ; match nul si personne n'a 2 manches après 3 manches à égalité.
-- Abandon et déconnexion : le match s'arrête, l'autre côté gagne (raison gardée pour les messages et les médailles).

local AreneMatch = {}

export type Cote = {
	equipe: { any }, -- éléments opaques (le serveur y met uid, espèce, fiche)
	utilises: { [number]: boolean },
	choix: number?,
	victoires: number,
}

export type Match = {
	mode: string, -- "classe" | "entrainement"
	A: Cote,
	B: Cote,
	manche: number,
	manches: { number }, -- score de A par manche
	fini: boolean,
	gagnant: string?, -- "A" | "B" | nil (nul)
	abandon: string?, -- côté qui a abandonné
	raison: string?, -- "victoire" | "nul" | "abandon" | "deconnexion"
	cfg: any,
}

local function cote(equipe: { any }): Cote
	return { equipe = equipe, utilises = {}, choix = nil, victoires = 0 }
end

function AreneMatch.nouveau(mode: string, equipeA: { any }, equipeB: { any }, cfg: any): Match?
	if #equipeA == 0 or #equipeB == 0 then
		return nil
	end
	return {
		mode = mode,
		A = cote(equipeA),
		B = cote(equipeB),
		manche = 1,
		manches = {},
		fini = false,
		gagnant = nil,
		abandon = nil,
		raison = nil,
		cfg = cfg,
	}
end

local function leCote(m: Match, c: string): Cote
	return if c == "A" then m.A else m.B
end

-- Indices encore jouables (non utilisés ; s'il n'en reste aucun, toute l'équipe redevient jouable).
function AreneMatch.disponibles(m: Match, c: string): { number }
	local s = leCote(m, c)
	local libres = {}
	for i = 1, #s.equipe do
		if not s.utilises[i] then
			table.insert(libres, i)
		end
	end
	if #libres == 0 then
		for i = 1, #s.equipe do
			table.insert(libres, i)
		end
	end
	return libres
end

-- Choix caché du dragon de la manche. Refusé si l'indice n'est pas disponible ou si le match est fini.
function AreneMatch.choisir(m: Match, c: string, index: number): (boolean, string?)
	if m.fini then
		return false, "match terminé"
	end
	if not table.find(AreneMatch.disponibles(m, c), index) then
		return false, "dragon déjà utilisé ou absent de l'équipe"
	end
	leCote(m, c).choix = index
	return true, nil
end

-- Fin du temps de choix : le premier dragon disponible est pris pour un côté qui n'a pas choisi.
function AreneMatch.validerChoix(m: Match): (number, number)
	for _, c in { "A", "B" } do
		local s = leCote(m, c)
		if s.choix == nil then
			s.choix = AreneMatch.disponibles(m, c)[1]
		end
	end
	return m.A.choix :: number, m.B.choix :: number
end

local function terminer(m: Match, gagnant: string?, raison: string)
	m.fini = true
	m.gagnant = gagnant
	m.raison = raison
end

-- Résultat d'une manche (score de A). Renvoie true si le match est terminé.
function AreneMatch.finManche(m: Match, scoreA: number): boolean
	if m.fini then
		return true
	end
	local cfgM = m.cfg.Match
	table.insert(m.manches, scoreA)
	for _, c in { "A", "B" } do
		local s = leCote(m, c)
		if s.choix then
			s.utilises[s.choix] = true
		end
		s.choix = nil
	end
	if scoreA == 1 then
		m.A.victoires += 1
	elseif scoreA == 0 then
		m.B.victoires += 1
	end
	if m.A.victoires >= cfgM.ManchesGagnantes then
		terminer(m, "A", "victoire")
	elseif m.B.victoires >= cfgM.ManchesGagnantes then
		terminer(m, "B", "victoire")
	elseif #m.manches >= cfgM.ManchesMax then
		if m.A.victoires > m.B.victoires then
			terminer(m, "A", "victoire")
		elseif m.B.victoires > m.A.victoires then
			terminer(m, "B", "victoire")
		else
			terminer(m, nil, "nul")
		end
	else
		m.manche += 1
	end
	return m.fini
end

-- Abandon volontaire ou déconnexion : l'autre côté gagne immédiatement.
function AreneMatch.abandonner(m: Match, c: string, raison: string?): boolean
	if m.fini then
		return false
	end
	m.abandon = c
	terminer(m, if c == "A" then "B" else "A", raison or "abandon")
	return true
end

-- Score du match pour un côté : 1 victoire, 0,5 nul, 0 défaite.
function AreneMatch.score(m: Match, c: string): number
	if m.gagnant == nil then
		return 0.5
	end
	return if m.gagnant == c then 1 else 0
end

return AreneMatch
