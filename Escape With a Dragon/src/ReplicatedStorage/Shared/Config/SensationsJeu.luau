--!strict
-- V253 « game feel » : réglages des SENSATIONS (prise d'œuf, poursuite, éclosion, entraînement). TOUT est PROVISOIRE
-- (écrit, non testé en jeu). Ces valeurs ne changent AUCUNE règle de jeu : ni vitesse, ni distance de capture, ni
-- probabilité, ni équilibrage (GameConfig reste la seule source des règles). Elles ne règlent que le ressenti :
-- durées, intensités, seuils d'affichage, volumes.
-- Module sans dépendance : lisible par le client et par les tests Lune (tests/sensations.spec.luau).
-- Logique pure associée : Shared/Logic/Sensations.

export type Plage = { min: number, max: number } -- min = rareté la plus basse (Commun), max = la plus haute

local SensationsJeu = {}

SensationsJeu.RaretesMax = 12 -- ordre de la rareté la plus haute du catalogue (Primordial)

-- Ids des sons ORIGINAUX synthétisés par tools/synth_sensations_sounds.py (blender/sensations/*.wav).
-- Vides tant que le propriétaire ne les a pas téléversés : chaque effet retombe alors sur un son DÉJÀ importé
-- (voir Controllers/SensationsFx), ou reste muet s'il n'y en a pas.
SensationsJeu.Sons = {
	PriseOeuf = "", -- oeuf_prise.wav
	PriseOeufRare = "", -- oeuf_prise_rare.wav
	Coeur = "", -- poursuite_coeur.wav
	Tension = "", -- poursuite_tension.wav (boucle)
	Echappe = "", -- poursuite_echappe.wav
	Impact = "", -- poursuite_impact.wav
	MonteeEclosion = "", -- eclosion_montee.wav
	Palier = "", -- entrainement_palier.wav
	Quart = "", -- entrainement_quart.wav
}

-- ===== Prise d'un œuf (client : Controllers/RisqueOeuf) =====
SensationsJeu.Prise = {
	ArretImage = { min = 0.045, max = 0.13 } :: Plage, -- s : caméra figée un instant (supprimé si « réduire »)
	Eclat = { min = 14, max = 80 } :: Plage, -- étincelles émises
	Lumiere = { min = 6, max = 22 } :: Plage, -- portée du flash lumineux (studs)
	Flash = { min = 0.9, max = 0.62 } :: Plage, -- transparence du voile coloré d'écran (1 = invisible)
	Onde = { min = 6, max = 16 } :: Plage, -- rayon de l'onde au nid (studs)
	SautDuree = 0.4, -- s : l'œuf « saute » du nid jusqu'aux mains
	SautHauteur = 4, -- studs au-dessus de la ligne droite (arc)
	Rebond = 1.25, -- échelle au moment de l'arrivée (puis retour à 1)
	BandeauDes = 3, -- ordre de rareté dès lequel un bandeau « Œuf Rare ! » s'affiche (3 = Rare)
	FenetreSecondes = 2.5, -- délai max entre l'invite déclenchée et l'œuf reçu du serveur
}

-- ===== Poursuite (client : Controllers/GuardianFx) — RIEN ne change la vitesse, la portée ni la capture =====
SensationsJeu.Poursuite = {
	DistanceLoin = 80, -- studs au corps du gardien : au-delà, tension 0
	DistanceProche = 8, -- en deçà : tension 1 (la capture serveur est à 4 studs du corps)
	Exposant = 1.7, -- > 1 : la tension monte surtout quand il est vraiment proche
	SeuilBattement = 0.2, -- tension minimale pour entendre / voir le cœur
	BattementLent = 1.05, -- s entre deux battements à tension faible
	BattementRapide = 0.36, -- s entre deux battements à tension maximale
	VignetteMin = 0.1, -- opacité de la vignette rouge à tension faible
	VignetteMax = 0.6, -- opacité à tension maximale
	VolumeTension = 0.32, -- volume de la boucle de tension à tension maximale
	SecousseImpact = 0.014, -- amplitude (radians) de la secousse quand on est rattrapé
	DureeImpact = 0.45,
	PoursuiteMinEchappe = 1.2, -- s de poursuite minimale pour célébrer « Échappé ! »
	Indicateur = { -- libellé selon la distance (studs au corps), du plus proche au plus lointain
		{ jusqua = 16, texte = "Il te talonne !" },
		{ jusqua = 38, texte = "Il se rapproche" },
		{ jusqua = math.huge, texte = "Tu le distances" },
	},
}

-- ===== Éclosion (client : Controllers/HatchReveal) =====
SensationsJeu.Eclosion = {
	Duree = { min = 0.65, max = 1.35 } :: Plage, -- multiplicateur des temps de la cinématique (Commun court)
	Tremblements = { min = 3, max = 9 } :: Plage, -- secousses de l'œuf avant les fissures
	Amplitude = { min = 9, max = 22 } :: Plage, -- degrés de la dernière secousse (montée progressive)
	Presentation = { min = 1.8, max = 4.4 } :: Plage, -- s de présentation du dragon (avant le facteur de vitesse)
	Suspense = { min = 0, max = 0.45 } :: Plage, -- s de silence lumineux juste avant l'explosion
	MonteeDes = 2, -- ordre dès lequel la montée sonore est jouée (2 = Peu commun)
	RicheDes = 4, -- ordre dès lequel la séquence est « riche » (4 = Épique : halo, second flash, geste de présentation)
	Gestes = { -- geste joué par le dragon à son apparition (noms de Config/Animations, replis de CreatureAnim)
		simple = "Salut",
		rare = "Rugissement",
		riche = "Presentation",
	},
}

-- ===== Entraînement (client : Controllers/TrainingFx et ForceFx) =====
SensationsJeu.Entrainement = {
	Quarts = 4, -- jalons visibles pendant une séance de vol (« +25 % »)
	DureeChiffre = 1.3, -- s : chiffres qui s'envolent
	PulsationJauge = 1.12, -- échelle de la jauge à chaque répétition validée
	PulsationPalier = 1.25, -- échelle du panneau au palier
	EclatPalier = 45, -- étincelles au palier
}

return SensationsJeu
