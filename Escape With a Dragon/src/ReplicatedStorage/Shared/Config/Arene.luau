--!strict
-- Arène « Colisée des Blasons » : toutes les valeurs. TOUT EST PROVISOIRE (non validé en jeu).
-- Source : PREPARATION/ARENE/README.md (règles, rangs, médailles) et ARENE_V2.md (réglage v2, mode classé normalisé).
-- Les constantes de combat sont celles de PREPARATION/ARENE/simulation/combat_arene.py (FAMILLES_V2, ULTIMES_V2,
-- ROUE_V2) : le test tests/arene_combat.spec.luau retrouve les 20 duels de référence de la simulation.
-- Aucun module pur ne lit ce fichier tout seul : il est passé en paramètre (testable avec Lune).

local Arene = {}

-- ===== Combat (PROVISOIRE, réglage v2) =====
Arene.Combat = {
	Pas = 0.1, -- pas de simulation (s), boucle serveur à 10 Hz
	DureeMax = 75, -- durée maximale d'une manche (s) ; au-delà : victoire au % de PV restants, égalité = manche nulle
	PvBase = 1200,
	AtqBase = 60,
	DefBase = 40,
	Cadence = 1.0, -- s entre deux attaques automatiques à vitesse 1
	EsquiveRecharge = 4.0, -- s, divisé par la vitesse
	EsquiveFenetre = 0.5, -- s d'invulnérabilité
	CapaciteRecharge = 7.0,
	CapaciteDepart = 3.0, -- première capacité possible après 3 s
	CapacitePreparation = 0.6, -- télégraphe visible (esquivable)
	UltimePreparation = 1.0,
	Jauge = 100,
	JaugeCoupDonne = 7,
	JaugeCapaciteDonnee = 10,
	JaugeCoupRecu = 5,
	AffiniteForte = 1.15,
	AffiniteFaible = 0.90,
}

-- Roue v2 : chaque élément domine le SUIVANT (Nature entre Néant et Eau).
Arene.Roue = {
	"Eau",
	"Feu",
	"Glace",
	"Terre",
	"Foudre",
	"Metal",
	"Cristal",
	"Poison",
	"Vent",
	"Lumiere",
	"Tenebres",
	"Cosmos",
	"Neant",
	"Nature",
}

Arene.NomsElements = {
	Eau = "Eau",
	Feu = "Feu",
	Glace = "Glace",
	Terre = "Terre",
	Foudre = "Foudre",
	Metal = "Métal",
	Cristal = "Cristal",
	Poison = "Poison",
	Vent = "Vent",
	Lumiere = "Lumière",
	Tenebres = "Ténèbres",
	Cosmos = "Cosmos",
	Neant = "Néant",
	Nature = "Nature",
} :: { [string]: string }

export type Famille = {
	pv: number,
	atq: number,
	df: number,
	vit: number,
	nom: string,
	mult: number,
	effet: string?,
	duree: number?,
	valeur: number?,
}
export type Ultime = { nom: string, mult: number, effet: string?, duree: number?, valeur: number? }

-- Capacités de famille (12 archétypes du catalogue), réglage v2.
Arene.Familles = {
	Draconet = { pv = 1.05, atq = 0.95, df = 1.0, vit = 1.1, nom = "Bond ardent", mult = 2.0, effet = "jauge" },
	Wyverne = { pv = 0.95, atq = 1.1, df = 0.9, vit = 1.05, nom = "Piqué foudroyant", mult = 2.2 },
	Quadrupede = { pv = 1.05, atq = 1.0, df = 1.05, vit = 1.0, nom = "Griffes croisées", mult = 2.1 },
	Serpentin = {
		pv = 0.95,
		atq = 0.95,
		df = 0.95,
		vit = 1.15,
		nom = "Étreinte céleste",
		mult = 1.7,
		effet = "etourdit",
		duree = 0.7,
	},
	Amphiptere = { pv = 0.9, atq = 1.05, df = 0.9, vit = 1.2, nom = "Tourbillon", mult = 1.9, effet = "esquive" },
	Behemoth = { pv = 1.23, atq = 0.95, df = 1.2, vit = 0.8, nom = "Charge cuirassée", mult = 1.6, effet = "bouclier" },
	Raie = {
		pv = 0.95,
		atq = 1.0,
		df = 0.95,
		vit = 1.15,
		nom = "Vol plané",
		mult = 1.3,
		effet = "autoesquive",
		duree = 2.5,
	},
	Hydre = { pv = 1.1, atq = 1.05, df = 1.0, vit = 0.88, nom = "Triple morsure", mult = 2.3 },
	Plume = {
		pv = 0.95,
		atq = 1.0,
		df = 0.95,
		vit = 1.05,
		nom = "Plumes de renouveau",
		mult = 1.0,
		effet = "soin",
		valeur = 0.09,
	},
	Cristallin = {
		pv = 1.0,
		atq = 1.0,
		df = 1.15,
		vit = 0.95,
		nom = "Miroir de cristal",
		mult = 1.5,
		effet = "renvoi",
		duree = 4.0,
	},
	Spectral = {
		pv = 0.92,
		atq = 1.1,
		df = 0.92,
		vit = 1.1,
		nom = "Traversée spectrale",
		mult = 1.65,
		effet = "perce",
	},
	Astral = { pv = 0.95, atq = 1.05, df = 0.95, vit = 1.05, nom = "Pluie d'étoiles", mult = 2.6 },
} :: { [string]: Famille }

-- Ultimes d'élément (14), réglage v2.
Arene.Ultimes = {
	Feu = { nom = "Brasier royal", mult = 3.0, effet = "brulure", valeur = 0.4 },
	Poison = { nom = "Brume venimeuse", mult = 3.0, effet = "brulure", valeur = 0.4 },
	Glace = { nom = "Hiver éternel", mult = 3.7, effet = "ralentit", duree = 5.0 },
	Foudre = { nom = "Orage captif", mult = 3.0, effet = "etourdit", duree = 0.9 },
	Lumiere = { nom = "Aube aveuglante", mult = 3.0, effet = "etourdit", duree = 0.9 },
	Nature = { nom = "Sève ancestrale", mult = 3.2, effet = "soin", valeur = 0.07 },
	Eau = { nom = "Marée montante", mult = 2.8, effet = "soin", valeur = 0.06 },
	Terre = { nom = "Rempart de roche", mult = 2.7, effet = "bouclier", duree = 5.0, valeur = 0.33 },
	Cristal = { nom = "Prisme", mult = 3.1, effet = "bouclier", duree = 5.0, valeur = 0.33 },
	Metal = { nom = "Armure forgée", mult = 3.3, effet = "bouclier", duree = 5.0, valeur = 0.33 },
	Tenebres = { nom = "Éclipse", mult = 3.5, effet = "perce" },
	Cosmos = { nom = "Supernova", mult = 3.1, effet = "perce" },
	Vent = { nom = "Ouragan", mult = 4.0, effet = "inesquivable" },
	Neant = { nom = "Gouffre du néant", mult = 4.0, effet = "inesquivable" },
} :: { [string]: Ultime }

-- ===== Match =====
Arene.Match = {
	TailleEquipe = 3,
	ManchesGagnantes = 2,
	ManchesMax = 3,
	TempsChoix = 10, -- s de sélection cachée avant chaque manche (à défaut : premier dragon disponible)
	TempsIntro = 4, -- s de présentation avant la manche 1 (2,5 s ensuite)
	TempsIntroSuite = 2.5,
	TempsFinManche = 2.5,
	TempsResultat = 6,
}

-- ===== Rangs (8 paliers ; points de rang = cote de départ 1 000 ; on ne redescend jamais sous un palier atteint) =====
export type Palier = { id: string, nom: string, titre: string, seuil: number, couleur: string } -- couleur : hexadécimal (lisible par Lune)
Arene.Paliers = {
	{ id = "Bronze", nom = "Bronze", titre = "Écuyer", seuil = 0, couleur = "c47a40" },
	{ id = "Argent", nom = "Argent", titre = "Chevalier", seuil = 1025, couleur = "c8d2de" },
	{ id = "Or", nom = "Or", titre = "Baron", seuil = 1075, couleur = "ffc428" },
	{ id = "Emeraude", nom = "Émeraude", titre = "Comte", seuil = 1125, couleur = "2ec878" },
	{ id = "Saphir", nom = "Saphir", titre = "Duc", seuil = 1175, couleur = "3c78ff" },
	{ id = "Rubis", nom = "Rubis", titre = "Prince", seuil = 1225, couleur = "e62850" },
	{
		id = "Champion",
		nom = "Champion draconique",
		titre = "Roi-dragon",
		seuil = 1290,
		couleur = "ff781e",
	},
	{
		id = "Maitre",
		nom = "Maître primordial",
		titre = "Empereur primordial",
		seuil = 1360,
		couleur = "be5aff",
	},
} :: { Palier }

Arene.Cote = {
	Depart = 1000,
	K = 32, -- Elo
	Saison = 1,
	SaisonRemise = 0.5, -- remise de saison : cote ramenée à mi-chemin de 1 000
}

-- ===== File d'attente (serveur de 4 joueurs) =====
Arene.File = {
	Fenetre = 50, -- ± points de cote au départ
	Elargissement = 25, -- + toutes les `PasElargissement` s
	PasElargissement = 5,
	FenetreMax = 300,
	MemeAdversaireMax = 2, -- même adversaire au plus 2 fois par heure
	MemeAdversaireFenetre = 3600,
	DelaiReflet = 20, -- s sans adversaire présent : duel classé contre un Reflet (IA), clairement signalé
	-- compétence de l'IA selon la cote du Reflet (0 = débutant, 1 = expert)
	CompetenceMin = 0.15,
	CompetenceMax = 0.9,
	CompetenceCoteBasse = 900,
	CompetenceCoteHaute = 1400,
	-- entraînement : mannequin réglable, aucun point ni médaille
	Entrainement = { facile = 0.15, moyen = 0.5, difficile = 0.85 } :: { [string]: number },
}

-- ===== Médailles draconiques (monnaie d'arène, jamais vendue) =====
Arene.Medailles = {
	Victoire = 12,
	Defaite = 5, -- la participation compte (jamais pour un abandon)
	Nul = 8,
	PremiereVictoireJour = 25,
	PlafondSemaine = 600,
	Reflet = 2, -- le propriétaire d'un Reflet victorieux (s'il est présent sur le serveur)
	RefletPlafondSemaine = 30,
}

-- ===== Récompenses DÉTERMINÉES : condition fixe et visible, aucun tirage, aucune vente (ni Robux, ni pièces) =====
-- Uniquement honorifiques (titres affichés sur la carte de combat et l'écran Arène) : AUCUN effet de jeu.
-- condition : "palier" (atteindre le palier n), "victoires" (n victoires classées), "duels" (n duels classés terminés),
-- "medailles" (échange contre n médailles).
export type Recompense = { id: string, nom: string, type: string, condition: string, valeur: number }
Arene.Recompenses = {
	-- « Écuyer de l'arène » est déjà le titre du rang Bronze, porté dès le début : la récompense a son propre nom
	{ id = "T_Ecuyer", nom = "Recrue du Colisée", type = "titre", condition = "duels", valeur = 1 },
	{ id = "E_Argent", nom = "Blason d'argent", type = "embleme", condition = "palier", valeur = 2 },
	{ id = "E_Or", nom = "Blason d'or", type = "embleme", condition = "palier", valeur = 3 },
	{ id = "E_Emeraude", nom = "Blason d'émeraude", type = "embleme", condition = "palier", valeur = 4 },
	{ id = "E_Saphir", nom = "Blason de saphir", type = "embleme", condition = "palier", valeur = 5 },
	{ id = "E_Rubis", nom = "Blason de rubis", type = "embleme", condition = "palier", valeur = 6 },
	{ id = "E_Champion", nom = "Blason du Roi-dragon", type = "embleme", condition = "palier", valeur = 7 },
	{ id = "E_Maitre", nom = "Blason primordial", type = "embleme", condition = "palier", valeur = 8 },
	{ id = "T_10", nom = "Duelliste aguerri", type = "titre", condition = "victoires", valeur = 10 },
	{ id = "T_100", nom = "Fléau du Colisée", type = "titre", condition = "victoires", valeur = 100 },
	{ id = "T_500", nom = "Légende des Blasons", type = "titre", condition = "victoires", valeur = 500 },
	{ id = "T_Salut", nom = "Salut du dragonnier", type = "titre", condition = "medailles", valeur = 150 },
	{ id = "T_Braise", nom = "Cœur de braise", type = "titre", condition = "medailles", valeur = 300 },
	{ id = "T_Heraut", nom = "Héraut des Blasons", type = "titre", condition = "medailles", valeur = 900 },
} :: { Recompense }

-- ===== Classement global (OrderedDataStore par saison ; jamais de classement de dépenses ni de temps) =====
Arene.Classement = {
	Store = "Arene_S1_Points",
	Rafraichir = 300, -- s
	Taille = 10,
	EcritureMin = 60, -- s entre deux écritures pour un même joueur
}

-- ===== Remotes C->S : limites (requêtes par fenêtre de secondes) =====
Arene.Limites = {
	SetTeam = { Count = 5, Window = 10 },
	Queue = { Count = 3, Window = 10 },
	Cancel = { Count = 3, Window = 10 },
	Pick = { Count = 3, Window = 5 },
	Action = { Count = 10, Window = 1 },
	Forfeit = { Count = 2, Window = 10 },
	Claim = { Count = 5, Window = 10 },
}

-- ===== Colisée (emplacement réservé : Layout.ColiseeCenter / ColiseeReserve) =====
Arene.Colisee = {
	RayonPiste = 36,
	RayonMur = 68,
	HauteurMur = 30,
	Plot = 18, -- distance des plots Aube (est) et Crépuscule (ouest) au centre
	Camera = { Hauteur = 22, Distance = 55, Fov = 55, FovTelephone = 60 },
	ParvisZ = 66, -- pupitre « Entrer dans l'arène » dans le village (au sud du mur nord, z = 80)
}

return Arene
