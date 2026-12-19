-- V324 §15-16 : nouveau système de capture (œuf au sol, reprise, gardien qui récupère) et état de poursuite unique.
local C = require("../src/ReplicatedStorage/Shared/Logic/Capture")
local Cfg = require("../src/ReplicatedStorage/Shared/Config/Capture")
return function(T)
	local lim = { demiLargeur = 100, zEntree = -200, zFin = -3200, margeMurs = 10, margeVillage = 12, margeFond = 8 }

	-- 1. Point de chute toujours dans les limites jouables
	local p = C.ramener(150, -500, lim)
	T.eq(p.x, 90, "hors du couloir : ramené à 10 studs du mur")
	T.eq(p.z, -500, "profondeur conservée")
	p = C.ramener(0, -150, lim)
	T.eq(p.z, -212, "jamais au village : ramené dans la zone sauvage")
	p = C.ramener(-300, -9000, lim)
	T.eq(p.x, -90, "mur gauche")
	T.eq(p.z, -3192, "jamais au-delà du fond")
	local cs = C.candidats(80, -700, lim)
	T.eq(#cs, 3, "trois candidats : impact, mi-chemin, centre du chemin")
	T.eq(cs[2].x, 40, "mi-chemin")
	T.eq(cs[3].x, 0, "centre du chemin")
	T.eq(#C.candidats(0, -700, lim), 1, "déjà au centre : un seul candidat")

	-- sol valide : ni vide, ni sous le seuil, ni sur un décor haut
	T.ok(C.solValide(2, -40, 30), "sol normal")
	T.ok(not C.solValide(nil, -40, 30), "vide : refusé")
	T.ok(not C.solValide(-60, -40, 30), "sous le seuil de chute : refusé")
	T.ok(not C.solValide(55, -40, 30), "sommet d'arche : refusé")
	T.eq(C.choisir({ nil, 70, 3 }, 3, -40, 30), 3, "premier sol valide retenu (centre du chemin)")
	T.eq(C.choisir({ 1, 3 }, 2, -40, 30), 1, "l'impact d'abord")
	T.eq(C.choisir({ nil, nil, nil }, 3, -40, 30), nil, "aucun sol : retour direct au nid")
	T.eq(C.choisir({ 24, 2 }, 2, -40, 30, 1, 10), 2, "sommet de rocher (23 studs au-dessus du chemin) : écarté")
	T.eq(C.choisir({ 6, 2 }, 2, -40, 30, 1, 10), 1, "petite bosse : acceptée")

	-- 3. Protection : pas d'impacts répétés
	T.ok(C.capturable(10, nil), "sans protection : capturable")
	T.ok(not C.capturable(10, 10 + Cfg.ProtectionSecondes), "protégé juste après l'impact")
	T.ok(C.capturable(13.5, 13), "protection terminée")

	-- 2 et 4. Reprise : un seul propriétaire à la fois, priorité au joueur rattrapé
	local o = { etat = "sol", voleurId = 1, tombeA = 100 }
	T.ok(C.peutReprendre(101, o, 1, false, 100.8, 5, 12, 6), "le voleur reprend son œuf")
	local ok, r = C.peutReprendre(100.5, o, 1, false, 100.8, 5, 12, 6)
	T.ok(not ok and r == "etourdi", "pas pendant l'étourdissement")
	ok, r = C.peutReprendre(101, o, 2, false, 0, 5, 12, 6)
	T.ok(not ok and r == "priorite", "un autre joueur attend la fin de la priorité")
	T.ok(C.peutReprendre(107, o, 2, false, 0, 5, 12, 6), "après la priorité, un autre joueur peut le prendre")
	ok, r = C.peutReprendre(101, o, 1, false, 0, 20, 12, 6)
	T.ok(not ok and r == "trop_loin", "distance vérifiée")
	ok, r = C.peutReprendre(101, o, 1, true, 0, 5, 12, 6)
	T.ok(not ok and r == "porte_deja", "déjà un œuf en main")
	o.etat = "fini"
	ok, r = C.peutReprendre(101, o, 1, false, 0, 5, 12, 6)
	T.ok(not ok and r == "plus_au_sol", "œuf déjà repris : seconde prise refusée (pas de duplication)")
	T.ok(not C.gardienAtteint(o, 0, 10, 3), "le gardien ne prend pas un œuf déjà repris")
	o.etat = "gardien"
	T.ok(not C.peutReprendre(101, o, 1, false, 0, 5, 12, 6), "œuf emporté par le gardien : plus reprenable")

	-- gardien qui récupère, expiration
	local s = { etat = "sol", voleurId = 1, tombeA = 0 }
	T.ok(C.gardienAtteint(s, 12, 10, 3), "à portée de son corps")
	T.ok(not C.gardienAtteint(s, 14, 10, 3), "trop loin")
	T.ok(not C.expire(30, s, 45), "pas encore expiré")
	T.ok(C.expire(45, s, 45), "expiré : retour au nid")

	-- recul
	local dx, dz = C.directionRecul(0, 0, 3, 4)
	T.ok(math.abs(dx - 0.6) < 1e-9 and math.abs(dz - 0.8) < 1e-9, "recul : du gardien vers le joueur")
	dx, dz = C.directionRecul(5, 5, 5, 5)
	T.ok(dx == 0 and dz == 1, "confondus : vers le village")

	-- 5. État unique de poursuite (bug « Il te talonne ! » resté affiché)
	local a, b = {}, {}
	local cibles = { { joueur = a, biome = 3 } }
	T.eq(C.etatPoursuite(a, cibles, true, false), 3, "poursuivi par le gardien du biome 3")
	T.eq(C.etatPoursuite(b, cibles, true, false), nil, "autre joueur : pas poursuivi")
	T.eq(C.etatPoursuite(a, cibles, true, true), nil, "œuf en sécurité au village : fin de poursuite")
	T.eq(C.etatPoursuite(a, cibles, false, false), nil, "œuf perdu / repris par le gardien : fin")
	T.eq(C.etatPoursuite(a, {}, true, false), nil, "gardien sans cible (abandon) : fin")
	T.ok(C.poursuiteActive(3, true, false), "affichage actif")
	T.ok(
		not C.poursuiteActive(nil, true, false),
		"état serveur absent (déconnexion, mort, réapparition) : tout éteint"
	)
	T.ok(not C.poursuiteActive(3, false, false), "sans œuf : tout éteint")
	T.ok(not C.poursuiteActive(3, true, true), "zone sûre : tout éteint")

	-- réglages cohérents
	T.ok(Cfg.EtourdissementSecondes < Cfg.ProtectionSecondes, "protection plus longue que l'étourdissement")
	T.ok(Cfg.EtourdissementSecondes <= 1, "le joueur reprend vite le contrôle")
end
