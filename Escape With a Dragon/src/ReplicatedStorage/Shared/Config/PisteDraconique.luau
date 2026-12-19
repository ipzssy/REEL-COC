--!strict
-- PISTE DRACONIQUE (2026-12-18, nouveau système d'entraînement validé par le propriétaire). Remplace les deux stations
-- séparées (Force devant la base, Vitesse au village). Une petite piste circulaire dans CHAQUE base : le joueur y entre,
-- un œuf magique apparaît dans ses bras, son personnage court seul autour de la piste et UN niveau d'entraînement monte.
-- Ce niveau améliore EN MÊME TEMPS :
--   - la Force (portage des œufs lourds) : niveau de Force = niveau de piste (upgrades.Strength, mêmes formules) ;
--   - la vitesse de déplacement : + VitesseParNiveau stud/s par niveau, au plus VitesseMax.
-- Gratuit, sans clic, sans limite de durée ; on quitte la piste quand on veut.
-- Temps pour passer du niveau P au niveau P+1 : SecondesBase + SecondesPente × P ^ SecondesExposant (rapide au début,
-- puis plus exigeant). Simulation : tools/sim_piste.luau (PISTE_DRACONIQUE.md). TOUTES LES VALEURS SONT PROVISOIRES.
return {
	Max = 50, -- = GameConfig.Upgrades.Strength.Max (niveau de Force maximal)
	-- Corrections groupées (2026-12-18 nuit) : « revois les 72 minutes du niveau 30 » -> environ 30 min sur la piste
	SecondesBase = 4, -- PROVISOIRE : niveau 1 en 4 s, niveau 5 en ~35 s, niveau 10 en ~2 min
	SecondesPente = 0.5, -- PROVISOIRE
	SecondesExposant = 1.7, -- PROVISOIRE : niveau 20 en ~10 min, niveau 30 en ~31 min, niveau 50 en ~2 h
	-- Expérience gagnée en AVENTURE (2026-12-18 nuit) : porter un véritable œuf fait aussi progresser la piste, à ce
	-- taux du rythme de la piste (l'entraînement complète le jeu, il ne le précède pas). PROVISOIRE.
	TauxAventure = 0.5,
	-- V318 (2026-12-19) : l'achat de Vitesse est supprimé ; la piste reprend son rôle (avant : 0,1 / niveau, plafond 3,
	-- moitié avec un œuf). Réglage recalculé par tools/sim_sans_vitesse (8 graines) : biome 8 à 10,1 h (avant 10,4 h avec
	-- l'achat), biome 12 à 36,9 h (avant 41,6 h). PROVISOIRE.
	VitesseParNiveau = 0.5, -- PROVISOIRE : studs/s permanents par niveau de piste
	-- Simulation (2026-12-18 nuit) : le bonus entier pendant les poursuites amenait le biome 12 vers 5 h de jeu au lieu
	-- de 10 h. Avec un œuf porté, il compte à moitié (comme le bonus des explorateurs). PROVISOIRE.
	VitesseAvecOeuf = 1, -- V318 : compte en entier, comme l'ancienne vitesse achetée (sans quoi le biome 12 n'est jamais atteint)
	VitesseMax = 16, -- V318 : plafond (ancien achat : +18 au niveau 30), atteint au niveau 32
	-- Géométrie (repère LOCAL de base, positions réduites ; voir Layout.Local.Piste)
	RayonCourse = 4.6, -- cercle suivi par le coureur
	RayonZone = 7.5, -- entrer dans ce rayon lance l'entraînement (vérifié par le serveur)
	-- Paliers de l'œuf d'entraînement (niveau minimal, nom, couleur, matériau, taille) : purement visuels
	Oeufs = {
		{ niveau = 0, nom = "Œuf de pierre", couleur = "c9bfae", matiere = "Slate", taille = 1.0 },
		{ niveau = 5, nom = "Œuf de mousse", couleur = "62c46a", matiere = "Grass", taille = 1.1 },
		{ niveau = 10, nom = "Œuf de givre", couleur = "6fd3ff", matiere = "Glass", taille = 1.2 },
		{ niveau = 20, nom = "Œuf d'améthyste", couleur = "b260ff", matiere = "Marble", taille = 1.3 },
		{ niveau = 30, nom = "Œuf d'or", couleur = "ffcc33", matiere = "Foil", taille = 1.4 },
		{ niveau = 40, nom = "Œuf de braise", couleur = "ff5a2a", matiere = "Neon", taille = 1.5 },
	},
	-- Sons ORIGINAUX déjà téléversés (anciennes stations) : foulée rythmée et passage de niveau
	SonFoulee = "rbxassetid://138017947823073",
	SonNiveau = "rbxassetid://121247814490694",
}
