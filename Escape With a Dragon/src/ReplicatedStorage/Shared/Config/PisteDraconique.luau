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
	SecondesBase = 6, -- PROVISOIRE : niveau 1 en 6 s, niveau 5 en ~1 min, niveau 10 en ~4 min
	SecondesPente = 1.2, -- PROVISOIRE
	SecondesExposant = 1.7, -- PROVISOIRE : niveau 20 en ~23 min, niveau 30 en ~70 min, niveau 50 en ~5 h
	VitesseParNiveau = 0.1, -- PROVISOIRE : studs/s permanents par niveau de piste
	VitesseMax = 3, -- même plafond que l'ancienne station de vitesse (+3 studs/s), atteint au niveau 30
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
