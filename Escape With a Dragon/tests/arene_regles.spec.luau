-- Arène : match (manches, égalité, abandon, déconnexion), rangs et points, médailles, récompenses, matchmaking,
-- migration des sauvegardes (bloc `arena`).
local fs = require("@lune/fs")
local M = require("../src/ReplicatedStorage/Shared/Logic/AreneMatch")
local P = require("../src/ReplicatedStorage/Shared/Logic/AreneProgression")
local F = require("../src/ReplicatedStorage/Shared/Logic/AreneFile")
local S = require("../src/ReplicatedStorage/Shared/Logic/ProfileSchema")
local cfg = require("../src/ReplicatedStorage/Shared/Config/Arene")

local T0 = 1_800_000_000 -- un instant fixe (secondes)

return function(T)
	-- ===== Match : manches, choix, égalité =====
	local m = assert(M.nouveau("classe", { "a1", "a2", "a3" }, { "b1", "b2", "b3" }, cfg))
	T.ok(M.nouveau("classe", {}, { "b" }, cfg) == nil, "équipe vide refusée")
	T.ok(M.choisir(m, "A", 2), "choix du dragon 2")
	local a, b = M.validerChoix(m)
	T.eq(a, 2, "choix gardé")
	T.eq(b, 1, "choix par défaut : premier disponible")
	T.eq(M.finManche(m, 1), false, "1-0 : le match continue")
	T.eq(M.choisir(m, "A", 2), false, "dragon déjà utilisé refusé")
	T.eq(M.choisir(m, "B", 1), false, "dragon déjà utilisé refusé (B)")
	T.eq(#M.disponibles(m, "A"), 2, "2 dragons restants")
	M.validerChoix(m)
	T.eq(M.finManche(m, 0.5), false, "manche nulle : le match continue")
	M.validerChoix(m)
	T.eq(M.finManche(m, 0), true, "3 manches jouées : fin")
	T.eq(m.gagnant, nil, "1 manche partout + 1 nulle : match nul")
	T.eq(m.raison, "nul", "raison : nul")
	T.eq(M.score(m, "A"), 0.5, "score nul A")
	T.eq(M.score(m, "B"), 0.5, "score nul B")

	local v = assert(M.nouveau("classe", { "a" }, { "b1", "b2" }, cfg))
	M.validerChoix(v)
	M.finManche(v, 1)
	T.eq(#M.disponibles(v, "A"), 1, "équipe d'un seul dragon : réutilisable")
	M.validerChoix(v)
	T.eq(M.finManche(v, 1), true, "2 manches gagnantes : fin")
	T.eq(v.gagnant, "A", "A gagne 2-0")
	T.eq(M.score(v, "B"), 0, "B perd")
	T.eq(M.abandonner(v, "B"), false, "abandon après la fin : sans effet")

	-- ===== Abandon et déconnexion =====
	local ab = assert(M.nouveau("classe", { "a" }, { "b" }, cfg))
	M.validerChoix(ab)
	M.finManche(ab, 1) -- A mène 1-0
	T.ok(M.abandonner(ab, "A", "deconnexion"), "déconnexion de A")
	T.eq(ab.gagnant, "B", "victoire attribuée à l'adversaire même s'il était mené")
	T.eq(ab.abandon, "A", "abandonneur noté")
	T.eq(ab.raison, "deconnexion", "raison gardée")

	-- ===== Rangs, points, Elo =====
	T.eq(#cfg.Paliers, 8, "8 rangs")
	T.eq(cfg.Paliers[1].nom, "Bronze", "premier rang Bronze")
	T.eq(cfg.Paliers[8].nom, "Maître primordial", "dernier rang Maître primordial")
	for i = 2, #cfg.Paliers do
		T.ok(cfg.Paliers[i].seuil > cfg.Paliers[i - 1].seuil, "seuils croissants " .. i)
	end
	T.eq(P.palier(1000, cfg), 1, "1 000 = Bronze")
	T.eq(P.palier(1025, cfg), 2, "1 025 = Argent")
	T.eq(P.palier(5000, cfg), 8, "au-delà : Maître primordial")
	local d1 = P.elo(1000, 1100, 1, 32)
	local d2 = P.elo(1100, 1000, 0, 32)
	T.near(d1 + d2, 0, 1e-9, "Elo à somme nulle")
	T.ok(d1 > 16, "battre plus fort rapporte plus de 16")
	T.near(P.elo(1000, 1000, 0.5, 32), 0, 1e-9, "nul entre égaux : 0")

	local x = P.defauts(cfg)
	T.eq(x.points, 1000, "points de départ 1 000")
	-- montée en Argent puis défaites : jamais sous le seuil d'Argent
	x.points, x.cote = 1020, 1020
	local bil = P.appliquer(x, { score = 1, coteAdverse = 1020, abandon = false, t = T0 }, cfg)
	T.eq(bil.palierApres, 2, "victoire : passage en Argent")
	T.eq(bil.medailles, cfg.Medailles.Victoire + cfg.Medailles.PremiereVictoireJour, "1re victoire du jour")
	T.ok(bil.premiereDuJour, "bonus du jour signalé")
	for _ = 1, 10 do
		P.appliquer(x, { score = 0, coteAdverse = 1000, abandon = false, t = T0 + 60 }, cfg)
	end
	T.eq(x.points, cfg.Paliers[2].seuil, "défaites : bloqué au seuil d'Argent (option A)")
	T.ok(x.cote < 1000, "la cote cachée, elle, descend")
	T.eq(P.palier(x.points, cfg), 2, "toujours Argent")
	local b2 = P.appliquer(x, { score = 1, coteAdverse = 1000, abandon = false, t = T0 + 120 }, cfg)
	T.eq(b2.medailles, cfg.Medailles.Victoire, "2e victoire du même jour : sans bonus")

	-- ===== Médailles : abandon, nul, plafond hebdomadaire =====
	local y = P.defauts(cfg)
	local ba = P.appliquer(y, { score = 0, coteAdverse = 1000, abandon = true, t = T0 }, cfg)
	T.eq(ba.medailles, 0, "abandon : aucune médaille")
	T.eq(y.abandons, 1, "abandon compté")
	T.eq(y.defaites, 1, "abandon = défaite classée")
	T.ok(y.points <= 1000, "abandon : pas de points gagnés")
	local bn = P.appliquer(y, { score = 0.5, coteAdverse = 1000, abandon = false, t = T0 }, cfg)
	T.eq(bn.medailles, cfg.Medailles.Nul, "nul : médailles de participation")
	local z = P.defauts(cfg)
	local total = 0
	for i = 1, 100 do
		total += P.appliquer(z, { score = 1, coteAdverse = z.cote, abandon = false, t = T0 + i }, cfg).medailles
	end
	T.eq(total, cfg.Medailles.PlafondSemaine, "plafond de 600 médailles par semaine")
	T.eq(P.gagnerMedailles(z, 12, T0 + 8 * 86400, cfg), 12, "nouvelle semaine : plafond remis à zéro")
	local w = P.defauts(cfg)
	local r = 0
	for _ = 1, 30 do
		r += P.refletVictorieux(w, T0, cfg)
	end
	T.eq(r, cfg.Medailles.RefletPlafondSemaine, "Reflet : plafond de 30 par semaine")

	-- ===== Récompenses déterminées, aucune récompense payante ni avantage =====
	local ids = {}
	for _, rec in cfg.Recompenses do
		T.ok(not ids[rec.id], "id unique " .. rec.id)
		ids[rec.id] = true
		T.ok(rec.type == "titre" or rec.type == "embleme", "honorifique seulement : " .. rec.id)
		T.ok(
			rec.condition == "palier"
				or rec.condition == "victoires"
				or rec.condition == "duels"
				or rec.condition == "medailles",
			"condition fixe (ni Robux, ni pièces, ni tirage) : " .. rec.id
		)
		T.ok(
			rec.prixRobux == nil and rec.bonus == nil and rec.chance == nil,
			"aucun prix, bonus ni hasard : " .. rec.id
		)
	end
	local src = fs.readFile("src/ReplicatedStorage/Shared/Config/Arene.luau")
	T.ok(not string.find(src, "Robux", 1, true) or string.find(src, "ni Robux", 1, true), "aucun prix en Robux")
	T.ok(x.possede.E_Argent, "blason d'argent débloqué au palier")
	T.ok(x.possede.T_Ecuyer, "titre du 1er duel débloqué")
	local q = P.defauts(cfg)
	local ok, msg = P.reclamer(q, "T_Salut", cfg)
	T.eq(ok, false, "pas assez de médailles : " .. msg)
	q.medailles = 200
	T.ok(P.reclamer(q, "T_Salut", cfg), "échange de 150 médailles")
	T.eq(q.medailles, 50, "médailles dépensées")
	T.eq(q.titre, "T_Salut", "titre porté")
	T.eq(P.reclamer(q, "T_Salut", cfg), true, "re-cliquer : retire le titre")
	T.eq(q.titre, nil, "titre retiré")
	T.eq(q.medailles, 50, "jamais payé deux fois")
	T.eq((P.reclamer(q, "E_Maitre", cfg)), false, "palier non atteint : refusé")
	T.eq((P.reclamer(q, "inconnue", cfg)), false, "récompense inconnue refusée")

	-- ===== Saison =====
	local s = P.defauts(cfg)
	s.cote, s.points, s.palierMax = 1300, 1300, 7
	P.remiseSaison(s, 2, cfg)
	T.eq(s.cote, 1150, "remise à mi-chemin de 1 000")
	T.eq(s.palierMax, P.palier(1150, cfg), "palier recalculé")
	P.remiseSaison(s, 2, cfg)
	T.eq(s.cote, 1150, "même saison : pas de double remise")

	-- ===== Matchmaking =====
	local file = {
		{ id = 1, cote = 1000, depuis = 0 },
		{ id = 2, cote = 1200, depuis = 0 },
		{ id = 3, cote = 1030, depuis = 1 },
	}
	local hist = {}
	local paires, reflets = F.apparier(file, hist, 2, cfg)
	T.eq(#paires, 1, "une paire formée")
	T.eq(paires[1][1].id + paires[1][2].id, 4, "1 apparié avec 3 (cote la plus proche)")
	T.eq(#reflets, 0, "personne au Reflet avant le délai")
	T.eq(#file, 1, "2 reste dans la file")
	T.eq(F.fenetre(file[1], 0, cfg), 50, "fenêtre de départ ±50")
	T.eq(F.fenetre(file[1], 12, cfg), 100, "élargie de 25 toutes les 5 s")
	T.eq(F.fenetre(file[1], 10_000, cfg), 300, "plafond ±300")
	table.insert(file, { id = 4, cote = 1000, depuis = 3 })
	local p2 = F.apparier(file, hist, 4, cfg)
	T.eq(#p2, 0, "écart 200 trop grand au début")
	local p3 = F.apparier(file, hist, 3 + 5 * 6, cfg)
	T.eq(#p3, 1, "la fenêtre s'élargit avec l'attente : appariés")
	-- même adversaire au plus 2 fois par heure
	F.noter(hist, 7, 8, 100, cfg)
	F.noter(hist, 8, 7, 200, cfg)
	local f2 = { { id = 7, cote = 1000, depuis = 300 }, { id = 8, cote = 1000, depuis = 300 } }
	local p4, r4 = F.apparier(f2, hist, 301, cfg)
	T.eq(#p4, 0, "3e rencontre dans l'heure refusée")
	T.eq(#r4, 0, "pas encore de Reflet")
	local p5, r5 = F.apparier(f2, hist, 300 + cfg.File.DelaiReflet, cfg)
	T.eq(#p5, 0, "toujours refusé")
	T.eq(#r5, 2, "délai dépassé : chacun reçoit un Reflet")
	T.eq(#f2, 0, "file vidée")
	T.eq(F.rencontres(hist, 7, 8, 100 + 3600, cfg), 1, "une rencontre sort de la fenêtre d'une heure")
	T.ok(F.competence(800, cfg) == cfg.File.CompetenceMin, "compétence minimale bornée")
	T.ok(F.competence(2000, cfg) == cfg.File.CompetenceMax, "compétence maximale bornée")
	T.ok(F.competence(1200, cfg) > F.competence(1000, cfg), "Reflet mieux classé = plus habile")
	local inst = {
		{ proprietaire = 1, nom = "moi", cote = 1000, equipe = { 1 } },
		{ proprietaire = 2, nom = "loin", cote = 1300, equipe = { 1 } },
		{ proprietaire = 3, nom = "proche", cote = 1050, equipe = { 1 } },
		{ proprietaire = 4, nom = "vide", cote = 1000, equipe = {} },
	}
	T.eq((F.choisirReflet(inst, 1, 1000) :: any).nom, "proche", "Reflet le plus proche, jamais soi-même ni vide")

	-- ===== Migration : une sauvegarde existante reçoit le bloc `arena` sans rien perdre =====
	local vieux = {
		schema = 3,
		money = 12345,
		rebirths = 2,
		nextUid = 10,
		dragons = { ["1"] = { species = "Brindeflamme", slot = 1 } },
		lizards = {},
		eggs = {},
		combat = { team = { "1" }, wins = 0, losses = 0, rating = 0, lastFightAt = 0 },
		champFutur = { garde = true },
	}
	local avant = S.fingerprint(vieux)
	S.migrate(vieux)
	-- DataService.reconcile complète les clés absentes à partir de son modèle, qui contient `arena`
	local modele = { arena = P.defauts(cfg) }
	for k, val in modele do
		if vieux[k] == nil then
			vieux[k] = val
		end
	end
	P.normaliser(vieux.arena, cfg)
	T.eq(vieux.arena.points, 1000, "migration : points de départ")
	T.eq(vieux.arena.medailles, 0, "migration : 0 médaille")
	local apres = S.fingerprint(vieux)
	for k, val in avant do
		T.eq(apres[k], val, "migration : rien de perdu (" .. k .. ")")
	end
	T.eq(vieux.combat.team[1], "1", "équipe existante conservée")
	T.ok(vieux.champFutur.garde, "champ inconnu conservé")
	-- bloc partiel ou abîmé : complété et réparé, champs existants gardés
	local abime = { points = 0 / 0, medailles = 40, inconnu = "x", possede = "faux", palierMax = 99 }
	P.normaliser(abime, cfg)
	T.eq(abime.points, 1000, "NaN réparé")
	T.eq(abime.medailles, 40, "médailles gardées")
	T.eq(abime.inconnu, "x", "champ inconnu gardé")
	T.eq(type(abime.possede), "table", "possede réparé")
	T.eq(abime.palierMax, 8, "palier borné")
	T.eq(P.normaliser(nil, cfg).points, 1000, "bloc absent : valeurs par défaut")
	-- le modèle de DataService contient bien le bloc (branchement vérifié dans le code)
	local ds = fs.readFile("src/ServerScriptService/Server/Services/DataService.luau")
	T.ok(
		string.find(ds, "arena = AreneProgression.defauts(", 1, true) ~= nil,
		"DataService : bloc arena dans le modèle"
	)
end
