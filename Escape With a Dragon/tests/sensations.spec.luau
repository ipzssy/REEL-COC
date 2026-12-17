-- V253 « game feel » : logique pure des sensations (Shared/Logic/Sensations, réglages Config/SensationsJeu).
local S = require("../src/ReplicatedStorage/Shared/Logic/Sensations")
local C = require("../src/ReplicatedStorage/Shared/Config/SensationsJeu")

return function(T)
	local MAX = C.RaretesMax
	T.eq(S.intensite(1, MAX), 0, "Commun : intensité 0")
	T.eq(S.intensite(MAX, MAX), 1, "rareté maximale : intensité 1")
	T.eq(S.intensite(99, MAX), 1, "au-delà : bornée")
	T.eq(S.intensite(3, 1), 0, "catalogue d'une seule rareté : 0")

	-- prise d'œuf : tout croît avec la rareté
	local p1, p5, p12 = S.prise(1, C.Prise, MAX), S.prise(5, C.Prise, MAX), S.prise(12, C.Prise, MAX)
	T.near(p1.arret, C.Prise.ArretImage.min, 1e-9, "arrêt sur image minimal pour Commun")
	T.near(p12.arret, C.Prise.ArretImage.max, 1e-9, "arrêt sur image maximal pour Primordial")
	T.ok(p1.eclat < p5.eclat and p5.eclat < p12.eclat, "éclat proportionnel à la rareté")
	T.ok(p1.lumiere < p12.lumiere, "lumière proportionnelle")
	T.ok(p1.flash > p12.flash, "voile plus opaque pour les raretés hautes")
	T.ok(p12.arret <= 0.15, "arrêt sur image toujours très court")
	T.ok(not p1.bandeau and not S.prise(2, C.Prise, MAX).bandeau, "pas de bandeau pour Commun / Peu commun")
	T.ok(S.prise(3, C.Prise, MAX).bandeau, "bandeau dès Rare")

	-- arc du saut de l'œuf
	local x, y, z = S.arc(0, 0, 0, 10, 2, -4, 4, 0)
	T.ok(x == 0 and y == 0 and z == 0, "arc : départ au nid")
	x, y, z = S.arc(0, 0, 0, 10, 2, -4, 4, 1)
	T.ok(math.abs(x - 10) < 1e-9 and math.abs(y - 2) < 1e-9 and math.abs(z + 4) < 1e-9, "arc : arrivée aux mains")
	local _, ym = S.arc(0, 0, 0, 0, 0, 0, 4, 0.5)
	T.near(ym, 4, 1e-9, "arc : sommet au milieu")

	-- poursuite : tension
	local P = C.Poursuite
	T.eq(S.tension(P.DistanceLoin + 5, P), 0, "loin : aucune tension")
	T.eq(S.tension(P.DistanceProche - 1, P), 1, "tout près : tension maximale")
	local prev = -1
	for d = P.DistanceLoin, P.DistanceProche, -4 do
		local t = S.tension(d, P)
		T.ok(t >= prev, "tension croissante quand il se rapproche (" .. d .. ")")
		prev = t
	end
	T.ok(S.tension(40, P) < 0.5, "à mi-distance la tension reste modérée (courbe)")
	T.eq(S.intervalleBattement(0.05, P), nil, "pas de cœur sous le seuil")
	T.near(S.intervalleBattement(1, P) :: number, P.BattementRapide, 1e-9, "cœur rapide au maximum")
	T.near(S.intervalleBattement(P.SeuilBattement, P) :: number, P.BattementLent, 1e-9, "cœur lent au seuil")
	T.ok((S.intervalleBattement(0.9, P) :: number) < (S.intervalleBattement(0.4, P) :: number), "le cœur accélère")
	T.eq(S.vignette(0, P), 0, "aucune vignette sans tension")
	T.near(S.vignette(1, P), P.VignetteMax, 1e-9, "vignette maximale")
	T.eq(S.libelleDistance(5, P), "Il te talonne !", "libellé proche")
	T.eq(S.libelleDistance(30, P), "Il se rapproche", "libellé moyen")
	T.eq(S.libelleDistance(500, P), "Tu le distances", "libellé lointain")

	-- poursuite : événements
	local e, ev = S.suiviPoursuite({}, true, true, false, false, 10, P)
	T.eq(ev, "debut", "début de poursuite")
	T.eq(e.depuis, 10, "date de début")
	local e2, ev2 = S.suiviPoursuite(e, true, true, false, false, 11, P)
	T.eq(ev2, nil, "poursuite en cours : aucun événement")
	T.eq(e2.depuis, 10, "date conservée")
	local _, ev3 = S.suiviPoursuite(e, false, true, false, false, 15, P)
	T.eq(ev3, "echappe", "le gardien abandonne, l'œuf est en main : échappé")
	local _, ev4 = S.suiviPoursuite(e, false, false, true, false, 15, P)
	T.eq(ev4, "echappe", "œuf en sécurité : échappé")
	local _, ev5 = S.suiviPoursuite(e, true, false, false, true, 12, P)
	T.eq(ev5, "rattrape", "rattrapé (prioritaire sur la poursuite)")
	local _, ev6 = S.suiviPoursuite(e, false, false, false, false, 15, P)
	T.eq(ev6, "fin", "œuf perdu sans capture : fin sans célébration")
	local _, ev7 = S.suiviPoursuite(e, false, true, false, false, 10.5, P)
	T.eq(ev7, "fin", "poursuite trop courte : pas de « Échappé ! »")
	local _, ev8 = S.suiviPoursuite({}, false, true, false, false, 20, P)
	T.eq(ev8, nil, "sans poursuite : rien")

	-- éclosion : courte pour Commun, longue et riche pour Épique et plus
	local E = C.Eclosion
	local c, r, ep, lg = S.eclosion(1, E, MAX), S.eclosion(3, E, MAX), S.eclosion(4, E, MAX), S.eclosion(5, E, MAX)
	local top = S.eclosion(MAX, E, MAX)
	T.ok(c.duree < 1 and top.duree > 1, "Commun accéléré, rareté maximale allongée")
	T.ok(c.presentation < lg.presentation and lg.presentation < top.presentation, "présentation plus longue")
	T.ok(c.tremblements < top.tremblements, "plus de tremblements pour les raretés hautes")
	T.ok(not c.riche and not r.riche and ep.riche and lg.riche, "riche dès Épique")
	T.eq(c.geste, E.Gestes.simple, "geste simple pour Commun")
	T.eq(r.geste, E.Gestes.rare, "rugissement pour Rare")
	T.eq(lg.geste, E.Gestes.riche, "présentation pour Légendaire")
	T.ok(not c.montee and r.montee, "montée sonore dès Peu commun")
	T.eq(c.suspense, 0, "aucun suspense pour Commun")
	T.ok(top.suspense > 0, "suspense pour les raretés hautes")
	-- durée totale indicative (à vitesse 1) : Commun nettement plus court que Légendaire
	local function total(x)
		return 6.5 * x.duree + x.presentation + x.suspense
	end
	T.ok(total(c) < 7, "Commun : moins de 7 s")
	T.ok(total(lg) > total(c) + 3, "Légendaire : au moins 3 s de plus que Commun")
	T.near(S.tremblement(1, 5, 20), 7, 1e-9, "1er tremblement à 35 %")
	T.near(S.tremblement(5, 5, 20), 20, 1e-9, "dernier tremblement à 100 %")
	T.ok(S.tremblement(3, 5, 20) > S.tremblement(2, 5, 20), "tremblements croissants")
	T.eq(S.tremblement(1, 1, 12), 12, "un seul tremblement : amplitude finale")

	-- entraînement
	T.eq(S.paliersFranchis(nil, 3), 0, "première lecture : aucun palier fêté")
	T.eq(S.paliersFranchis(2, 3), 1, "un palier franchi")
	T.eq(S.paliersFranchis(3, 3), 0, "rien de neuf")
	T.eq(S.paliersFranchis(4, 0), 0, "remise à zéro : rien")
	T.eq(S.jalon(0, 4), 0, "jalon 0")
	T.eq(S.jalon(0.26, 4), 1, "premier quart")
	T.eq(S.jalon(0.75, 4), 3, "troisième quart pile")
	T.eq(S.jalon(1.2, 4), 4, "borné")
end
