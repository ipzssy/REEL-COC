-- Corrections du propriétaire (2026-12-16) : récupération automatique des chutes (logique pure).
local R = require("../src/ReplicatedStorage/Shared/Logic/Recuperation")
return function(T)
	-- mêmes valeurs que Layout / Espace (village compact)
	local lim = {
		seuil = -40,
		zNord = 80,
		zFin = -200 - 260 * 12,
		zEntree = -200,
		longueurBiome = 260,
		nbBiomes = 12,
		demiVillage = 210,
		demiBiome = 100,
		hauteurMurs = 400,
		marge = 8,
		hauteurSolSur = 30,
	}
	local function P(x, y, z)
		return { x = x, y = y, z = z }
	end

	-- zones
	T.eq(R.zone(lim, 0), 0, "village")
	T.eq(R.zone(lim, -201), 1, "début du biome 1")
	T.eq(R.zone(lim, -459), 1, "fin du biome 1")
	T.eq(R.zone(lim, -461), 2, "biome 2")
	T.eq(R.zone(lim, -99999), 12, "au-delà du fond : biome 12")

	-- états
	T.eq(R.etat(lim, P(0, 3, -50)), "ok", "place du village")
	T.eq(R.etat(lim, P(0, -41, -500)), "chute", "sous le seuil = chute")
	T.eq(R.etat(lim, P(0, -39, -500)), "ok", "juste au-dessus du seuil")
	T.eq(R.etat(lim, P(150, 5, -500)), "hors", "derrière la falaise d'un biome (x > 100)")
	T.eq(R.etat(lim, P(150, 5, -50)), "ok", "x = 150 est dans le village (demi-largeur 210)")
	T.eq(R.etat(lim, P(0, 5, 120)), "hors", "au nord du mur du village")
	T.eq(R.etat(lim, P(0, 5, lim.zFin - 1)), "hors", "derrière le fond du biome 12")
	T.eq(R.etat(lim, P(0, 450, -500)), "hors", "au-dessus des murs")

	-- sol sûr
	T.ok(R.solSur(lim, P(10, 3, -600), true), "chemin d'un biome au sol")
	T.ok(not R.solSur(lim, P(10, 3, -600), false), "en l'air : pas un sol sûr")
	T.ok(not R.solSur(lim, P(10, 42, -200), true), "sommet de l'arche : trop haut")
	T.ok(not R.solSur(lim, P(97, 3, -600), true), "collé à la falaise : trop près du mur")
	T.ok(not R.solSur(lim, P(0, -45, -600), true), "sous le seuil")

	-- 1) chute avec un dernier sol sûr : retour exact au dernier sol
	local c, s = R.cible(lim, P(105, -60, -640), P(90, 3, -630), false, nil)
	T.eq(s, "dernier_sol", "dernier sol connu")
	T.eq(c.x, 90, "x du dernier sol")
	T.eq(c.z, -630, "z du dernier sol")
	T.eq(c.y, 3, "y du dernier sol")

	-- 2) village sans dernier sol : base du joueur
	c, s = R.cible(lim, P(230, -60, 0), nil, false, P(-104, 3, -105))
	T.eq(s, "base", "village : retour à la base")
	T.eq(c.x, -104, "x de la base")

	-- 3) biome sans dernier sol, sans œuf : début de la zone (côté village)
	c, s = R.cible(lim, P(140, -60, -600), nil, false, P(-104, 3, -105))
	T.eq(s, "debut_zone", "biome : début de zone")
	T.eq(R.zone(lim, -600), 2, "chute dans le biome 2")
	T.eq(c.z, -200 - 260 - 8, "entrée du biome 2, 8 studs à l'intérieur")
	T.eq(c.x, 0, "au milieu du chemin")

	-- 4) porteur d'œuf sans dernier sol : projection à la même profondeur, jamais le début de zone
	c, s = R.cible(lim, P(140, -60, -600), nil, true, nil)
	T.eq(s, "projection", "porteur : projection")
	T.eq(c.z, -600, "même profondeur")
	T.eq(c.x, 92, "ramené dans le couloir (100 - marge)")

	-- 5) porteur d'œuf : un dernier sol plus près du village que la chute est ramené à la profondeur de la chute
	c, s = R.cible(lim, P(20, -60, -900), P(20, 3, -850), true, nil)
	T.eq(s, "projection", "dernier sol trop près du village pour un porteur")
	T.eq(c.z, -900, "aucun raccourci vers le village")
	T.eq(c.x, 20, "même x")
	-- dernier sol plus profond que la chute : gardé tel quel (recul, aucun gain)
	c, s = R.cible(lim, P(20, -60, -900), P(20, 3, -930), true, nil)
	T.eq(s, "dernier_sol", "porteur : dernier sol plus profond conservé")
	T.eq(c.z, -930, "recul seulement")

	-- 6) porteur en sécurité au village : pas de restriction (dernier sol)
	c, s = R.cible(lim, P(0, -60, -100), P(0, 3, -60), false, nil)
	T.eq(s, "dernier_sol", "village : dernier sol")

	-- 7) dernier sol invalide (trop haut) : ignoré
	c, s = R.cible(lim, P(0, -60, -700), P(0, 60, -650), false, nil)
	T.eq(s, "debut_zone", "dernier sol perché ignoré")

	-- 8) au-delà du fond du biome 12 : ramené devant le mur du fond
	c, s = R.cible(lim, P(0, -60, lim.zFin - 50), nil, true, nil)
	T.eq(c.z, lim.zFin + 8, "devant le mur du fond")
	T.eq(s, "projection", "porteur au fond")

	-- 9) au nord du village (coincé derrière le mur) : base si connue
	c, s = R.cible(lim, P(0, 5, 120), nil, false, P(104, 3, 15))
	T.eq(s, "base", "nord du village : base")
	-- sans base : projection dans le village
	c, s = R.cible(lim, P(300, 5, 120), nil, false, nil)
	T.eq(s, "projection", "sans base : projection")
	T.eq(c.z, 72, "sous le mur nord")
	T.eq(c.x, 202, "dans le mur est")
end
