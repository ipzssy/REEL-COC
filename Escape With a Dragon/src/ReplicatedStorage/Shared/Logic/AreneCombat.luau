--!strict
-- Arène : combat d'une MANCHE, logique pure (aucune API Roblox), pas fixe de 0,1 s. PROVISOIRE.
-- Portage fidèle de PREPARATION/ARENE/simulation/combat_arene.py (réglage v2, mode classé normalisé) : même ordre des
-- opérations, mêmes arrondis flottants. tests/arene_combat.spec.luau retrouve les 20 duels de référence de la simulation.
--
-- Deux sortes de pilotes par côté :
-- - « humain » : n'agit que par ses intentions ("esquive" | "capacite" | "ultime"), revalidées ici (recharge, jauge,
--   étourdissement, préparation en cours). L'attaque de base reste automatique.
-- - « ia » (Reflet, mannequin d'entraînement) : décisions du joueur simulé de la simulation (compétence 0 à 1) avec un
--   générateur `rng() -> [0, 1[` fourni par le serveur (Random.new(graine)). Le combat lui-même n'a aucun hasard.
-- Statistiques NORMALISÉES (ARENE_V2 §10) : seul le kit famille + élément compte ; ni rareté, ni mutation, ni niveau,
-- ni achat ne changent une statistique de combat.

local AreneCombat = {}

export type Fiche = {
	famille: string,
	element: string,
	pv: number,
	atq: number,
	df: number,
	vit: number,
	indice: number,
}

export type Pilote = { ia: boolean, competence: number, rng: (() -> number)? }

export type Etat = {
	fiche: Fiche,
	famille: any,
	ultime: any,
	pilote: Pilote,
	pv: number,
	t_attaque: number,
	rc_capacite: number,
	rc_esquive: number,
	jauge: number,
	prep: string?,
	t_prep: number,
	esquive_prevue: boolean,
	t_esquive: number,
	t_etourdi: number,
	t_ralenti: number,
	t_bouclier: number,
	val_bouclier: number,
	t_renvoi: number,
	autoesquive: boolean,
	t_autoesquive: number,
	brulure: { { number } },
	mode_malin: boolean?,
	attente: number,
	degats: number,
	esquives: number,
	intention: string?,
}

export type Evenement = { type: string, cote: string, kind: string?, valeur: number? }

export type Manche = {
	cfg: any,
	A: Etat,
	B: Etat,
	t: number,
	fini: boolean,
	score: number?, -- score de A : 1 victoire, 0,5 nul, 0 défaite
	evenements: { Evenement },
}

-- Fiche de combat normalisée (mode classé v2) : seuls la famille et l'élément comptent.
function AreneCombat.fiche(famille: string, element: string, cfg: any): Fiche?
	local f = cfg.Familles[famille]
	if not f or not cfg.Ultimes[element] then
		return nil
	end
	local c = cfg.Combat
	return {
		famille = famille,
		element = element,
		pv = c.PvBase * f.pv,
		atq = c.AtqBase * f.atq,
		df = c.DefBase * f.df,
		vit = f.vit,
		indice = math.floor(100 * (f.pv * f.atq * f.df * f.vit) ^ 0.25 + 0.5),
	}
end

-- Roue des éléments : chaque élément domine le suivant.
function AreneCombat.affinite(att: string, def: string, cfg: any): number
	local roue = cfg.Roue
	local i, j = table.find(roue, att), table.find(roue, def)
	if not i or not j then
		return 1
	end
	local n = #roue
	if i % n + 1 == j then
		return cfg.Combat.AffiniteForte
	end
	if j % n + 1 == i then
		return cfg.Combat.AffiniteFaible
	end
	return 1
end

-- Élément battu par `element` et élément qui le bat (affichage « Glace bat Terre · ta faiblesse : Feu »).
function AreneCombat.forceFaiblesse(element: string, cfg: any): (string?, string?)
	local roue = cfg.Roue
	local i = table.find(roue, element)
	if not i then
		return nil, nil
	end
	local n = #roue
	return roue[i % n + 1], roue[(i - 2) % n + 1]
end

local function nouvelEtat(fiche: Fiche, pilote: Pilote, cfg: any): Etat
	return {
		fiche = fiche,
		famille = cfg.Familles[fiche.famille],
		ultime = cfg.Ultimes[fiche.element],
		pilote = pilote,
		pv = fiche.pv,
		t_attaque = 0.5,
		rc_capacite = cfg.Combat.CapaciteDepart,
		rc_esquive = 0,
		jauge = 0,
		prep = nil,
		t_prep = 0,
		esquive_prevue = false,
		t_esquive = 0,
		t_etourdi = 0,
		t_ralenti = 0,
		t_bouclier = 0,
		val_bouclier = 0,
		t_renvoi = 0,
		autoesquive = false,
		t_autoesquive = 0,
		brulure = {},
		mode_malin = nil,
		attente = 0,
		degats = 0,
		esquives = 0,
		intention = nil,
	}
end

function AreneCombat.nouvelleManche(ficheA: Fiche, ficheB: Fiche, piloteA: Pilote, piloteB: Pilote, cfg: any): Manche
	return {
		cfg = cfg,
		A = nouvelEtat(ficheA, piloteA, cfg),
		B = nouvelEtat(ficheB, piloteB, cfg),
		t = 0,
		fini = false,
		score = nil,
		evenements = {},
	}
end

local function rnd(e: Etat): number
	local r = e.pilote.rng
	return if r then r() else 0.5
end

local function emettre(m: Manche, type_: string, cote: string, kind: string?, valeur: number?)
	table.insert(m.evenements, { type = type_, cote = cote, kind = kind, valeur = valeur })
end

local function degatsDe(m: Manche, att: Etat, dfn: Etat, mult: number, perce: boolean): number
	local aff = AreneCombat.affinite(att.fiche.element, dfn.fiche.element, m.cfg)
	local df = if perce then 0.0 else dfn.fiche.df
	local d = att.fiche.atq * mult * aff * 100.0 / (100.0 + df)
	if dfn.t_bouclier > 0 then
		d *= (1 - dfn.val_bouclier)
	end
	return d
end

local function appliquer(m: Manche, att: Etat, dfn: Etat, dmg: number, coteAtt: string, kind: string)
	local c = m.cfg.Combat
	dfn.pv -= dmg
	att.degats += dmg
	if dfn.t_renvoi > 0 then -- Miroir de cristal : 40 % renvoyés
		att.pv -= 0.4 * dmg
		dfn.degats += 0.4 * dmg
	end
	dfn.jauge = math.min(c.Jauge, dfn.jauge + c.JaugeCoupRecu)
	emettre(m, "coup", coteAtt, kind, dmg)
end

local function lancerPreparation(m: Manche, att: Etat, dfn: Etat, kind: string, coteAtt: string)
	local c = m.cfg.Combat
	att.prep = kind
	att.t_prep = if kind == "capacite" then c.CapacitePreparation else c.UltimePreparation
	emettre(m, "telegraphe", coteAtt, kind, att.t_prep)
	-- Le défenseur IA voit le télégraphe et décide d'esquiver ; un humain doit appuyer lui-même sur Esquive.
	if dfn.pilote.ia then
		local chance = dfn.pilote.competence
		if kind == "ultime" and att.ultime.effet == "inesquivable" then
			chance *= att.ultime.valeur or 0.5 -- zone large : plus dure à éviter
		end
		dfn.esquive_prevue = (dfn.rc_esquive <= 0 and dfn.t_etourdi <= 0 and rnd(dfn) < chance)
		if dfn.esquive_prevue then
			dfn.rc_esquive = c.EsquiveRecharge / dfn.fiche.vit
		end
	end
end

local function resoudre(m: Manche, att: Etat, dfn: Etat, kind: string, coteAtt: string, coteDef: string)
	local c = m.cfg.Combat
	if dfn.esquive_prevue or dfn.t_esquive > 0 or dfn.autoesquive then
		if dfn.autoesquive and not dfn.esquive_prevue then
			dfn.autoesquive = false
		end
		dfn.esquive_prevue = false
		dfn.esquives += 1
		emettre(m, "esquive", coteDef, kind)
		return
	end
	if kind == "capacite" then
		local f = att.famille
		local e = f.effet
		appliquer(m, att, dfn, degatsDe(m, att, dfn, f.mult, e == "perce"), coteAtt, kind)
		att.jauge = math.min(c.Jauge, att.jauge + c.JaugeCapaciteDonnee + (if e == "jauge" then 15 else 0))
		if e == "etourdit" then
			dfn.t_etourdi = f.duree or 1.0
		elseif e == "esquive" then
			att.rc_esquive = 0.0
		elseif e == "bouclier" then
			att.t_bouclier, att.val_bouclier = 4.0, f.valeur or 0.25
		elseif e == "autoesquive" then
			att.autoesquive = true
			att.t_autoesquive = f.duree or 999.0
		elseif e == "soin" then
			att.pv = math.min(att.fiche.pv, att.pv + (f.valeur or 0.10) * att.fiche.pv)
		elseif e == "renvoi" then
			att.t_renvoi = f.duree or 3.0
		end
	else
		local u = att.ultime
		local e = u.effet
		appliquer(m, att, dfn, degatsDe(m, att, dfn, u.mult, e == "perce"), coteAtt, kind)
		if e == "brulure" then
			table.insert(dfn.brulure, { (u.valeur or 0.25) * att.fiche.atq, 4.0 })
		elseif e == "ralentit" then
			dfn.t_ralenti = u.duree or 4.0
		elseif e == "etourdit" then
			dfn.t_etourdi = u.duree or 1.5
		elseif e == "soin" then
			att.pv = math.min(att.fiche.pv, att.pv + (u.valeur or 0.12) * att.fiche.pv)
		elseif e == "bouclier" then
			att.t_bouclier, att.val_bouclier = u.duree or 5.0, u.valeur or 0.35
		end
	end
end

local function lancer(m: Manche, a: Etat, b: Etat, kind: string, cote: string)
	if kind == "ultime" then
		a.jauge = 0.0
	else
		a.rc_capacite = m.cfg.Combat.CapaciteRecharge
	end
	lancerPreparation(m, a, b, kind, cote)
end

local function tick(m: Manche, a: Etat, b: Etat, cote: string, coteB: string)
	local c = m.cfg.Combat
	local PAS = c.Pas
	-- minuteries
	a.rc_capacite -= PAS
	a.rc_esquive -= PAS
	a.t_esquive -= PAS
	a.t_ralenti -= PAS
	a.t_bouclier -= PAS
	a.t_renvoi -= PAS
	a.t_autoesquive -= PAS
	if a.t_autoesquive <= 0 then
		a.autoesquive = false
	end
	for _, br in a.brulure do
		a.pv -= br[1] * PAS
		br[2] -= PAS
	end
	local reste = {}
	for _, br in a.brulure do
		if br[2] > 0 then
			table.insert(reste, br)
		end
	end
	a.brulure = reste
	local intention = a.intention
	a.intention = nil
	if a.t_etourdi > 0 then
		a.t_etourdi -= PAS
		if a.prep then -- étourdi pendant une préparation : action annulée
			a.prep = nil
			b.esquive_prevue = false
			emettre(m, "annule", cote)
		end
		return
	end
	if a.pilote.ia then
		-- esquive gaspillée (joueur simulé qui appuie au hasard)
		if a.rc_esquive <= 0 and rnd(a) < (1 - a.pilote.competence) * 0.02 then
			a.t_esquive = c.EsquiveFenetre
			a.rc_esquive = c.EsquiveRecharge / a.fiche.vit
		end
	elseif intention == "esquive" and a.rc_esquive <= 0 then
		a.t_esquive = c.EsquiveFenetre
		a.rc_esquive = c.EsquiveRecharge / a.fiche.vit
		emettre(m, "saut", cote)
		intention = nil
	end
	if a.prep then
		a.t_prep -= PAS
		if a.t_prep <= 0 then
			local kind = a.prep :: string
			a.prep = nil
			resoudre(m, a, b, kind, cote, coteB)
		end
		return
	end
	if a.pilote.ia then
		if a.jauge >= c.Jauge or a.rc_capacite <= 0 then
			local kind = if a.jauge >= c.Jauge then "ultime" else "capacite"
			if a.mode_malin == nil then
				a.mode_malin = rnd(a) < a.pilote.competence
				a.attente = 0.0
			end
			a.attente += PAS
			if not a.mode_malin or b.rc_esquive > 0.6 or a.attente > 3.0 then
				a.mode_malin = nil
				lancer(m, a, b, kind, cote)
				return
			end
		end
	elseif intention == "ultime" and a.jauge >= c.Jauge then
		lancer(m, a, b, "ultime", cote)
		return
	elseif intention == "capacite" and a.rc_capacite <= 0 then
		lancer(m, a, b, "capacite", cote)
		return
	end
	-- attaque automatique
	a.t_attaque -= PAS
	if a.t_attaque <= 0 then
		local cad = c.Cadence / a.fiche.vit * (if a.t_ralenti > 0 then 1.5 else 1.0)
		a.t_attaque += cad
		if b.t_esquive > 0 then
			b.esquives += 1
			emettre(m, "esquive", coteB, "base")
		else
			appliquer(m, a, b, degatsDe(m, a, b, 1.0, false), cote, "base")
			a.jauge = math.min(c.Jauge, a.jauge + c.JaugeCoupDonne)
		end
	end
end

-- Intention d'un joueur humain, appliquée au prochain pas (la dernière reçue l'emporte).
function AreneCombat.intention(m: Manche, cote: string, action: string)
	local e = if cote == "A" then m.A else m.B
	if not e.pilote.ia and (action == "esquive" or action == "capacite" or action == "ultime") then
		e.intention = action
	end
end

local function conclure(m: Manche)
	local a, b = m.A, m.B
	if a.pv <= 0 and b.pv <= 0 then
		m.score = 0.5
	elseif b.pv <= 0 then
		m.score = 1.0
	elseif a.pv <= 0 then
		m.score = 0.0
	else
		local ra, rb = a.pv / a.fiche.pv, b.pv / b.fiche.pv
		m.score = if ra > rb + 1e-9 then 1.0 elseif rb > ra + 1e-9 then 0.0 else 0.5
	end
	m.fini = true
end

-- Avance d'un pas (0,1 s). Renvoie les événements du pas (télégraphes, coups, esquives) pour les effets.
function AreneCombat.pas(m: Manche): { Evenement }
	m.evenements = {}
	if m.fini then
		return m.evenements
	end
	local PAS = m.cfg.Combat.Pas
	-- ordre alterné à chaque pas pour ne favoriser personne (même calcul flottant que la simulation)
	if math.floor(m.t / PAS) % 2 == 0 then
		tick(m, m.A, m.B, "A", "B")
		tick(m, m.B, m.A, "B", "A")
	else
		tick(m, m.B, m.A, "B", "A")
		tick(m, m.A, m.B, "A", "B")
	end
	m.t += PAS
	if m.A.pv <= 0 or m.B.pv <= 0 or not (m.t < m.cfg.Combat.DureeMax) then
		conclure(m)
	end
	return m.evenements
end

-- Abrège une manche (abandon) sans calculer de score.
function AreneCombat.interrompre(m: Manche)
	m.fini = true
end

-- Instantané compact pour l'interface (aucune donnée cachée : tout est déjà visible à l'écran).
function AreneCombat.instantane(m: Manche): { [string]: any }
	local function cote(e: Etat)
		return {
			pv = math.max(0, e.pv),
			pvMax = e.fiche.pv,
			jauge = e.jauge,
			rcCapacite = math.max(0, e.rc_capacite),
			rcEsquive = math.max(0, e.rc_esquive),
			prep = e.prep,
			etourdi = e.t_etourdi > 0,
			bouclier = e.t_bouclier > 0,
		}
	end
	return { t = m.t, A = cote(m.A), B = cote(m.B) }
end

-- Duel simulé entre deux pilotes IA (tests, équilibrage). Renvoie score de A, durée, PV restants.
function AreneCombat.simuler(
	ficheA: Fiche,
	ficheB: Fiche,
	compA: number,
	compB: number,
	rng: () -> number,
	cfg: any
): (number, number, number, number)
	local m = AreneCombat.nouvelleManche(
		ficheA,
		ficheB,
		{ ia = true, competence = compA, rng = rng },
		{ ia = true, competence = compB, rng = rng },
		cfg
	)
	while not m.fini do
		AreneCombat.pas(m)
	end
	return m.score :: number, m.t, m.A.pv, m.B.pv
end

return AreneCombat
