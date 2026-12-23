--!strict
-- Configuration centrale. TOUTES les valeurs marquées PROVISOIRE sont à équilibrer (voir ECONOMY.md).
-- Aucun module ne doit coder une valeur d'équilibrage en dur : tout passe par ici.

local GameConfig = {}

GameConfig.Version = "0.1.0-proto"
GameConfig.MaxPlayers = 4

GameConfig.DayNight = {
	CycleSeconds = 360, -- 6 min (validé)
	DaySeconds = 300, -- 5 min de jour (validé)
	NightProductionMult = 2, -- production x2 la nuit (validé) : durée de trajet / 2
	NightIncubationMult = 2, -- incubation accélérée la nuit (valeur PROVISOIRE)
	WildEvacuationGraceSeconds = 20, -- PROVISOIRE : délai avant téléportation douce des joueurs restés dans la zone sauvage
	DayClockTime = 13,
	NightClockTime = 0,
}

GameConfig.Backpack = {
	Capacity = 15, -- validé
}

-- Bases compactes (décision du propriétaire, 2026-12-17) : abandon des 21 emplacements visibles. 2 au départ, 4 après
-- les premières améliorations, 6 = objectif principal, 8 au maximum seulement si la qualité visuelle reste excellente.
-- Les dragons possédés (inventaire) ne sont pas limités. Simulation : tools/sim_emplacements.luau, ECONOMY.md.
GameConfig.Base = {
	MaxProductionSlots = 8, -- PROVISOIRE : plafond 6 ou 8 (8 par défaut) ; tout le reste s'y adapte
	StartingProductionSlots = 2, -- PROVISOIRE
	SlotBasePrice = 150, -- PROVISOIRE : 3e emplacement
	SlotPriceGrowth = 2, -- PROVISOIRE : prix(n) = base * growth^(n - 3) -> 150, 300, 600, 1 200, 2 400, 4 800
	SlotRebirthPriceIncrease = 0.10, -- PROVISOIRE : +10 % par Rebirth
	-- Sauvegardes d'avant les bases compactes : emplacements achetés au-delà du plafond remboursés en pièces (ancien
	-- prix payé). false = aucun dédommagement. PROVISOIRE (choix à valider par le propriétaire).
	RembourserEmplacementsRetires = true,
}

GameConfig.Production = {
	BaseTripSeconds = 8, -- PROVISOIRE : durée d'un aller-retour vortex pour vitesse 16
	ReferenceSpeed = 16,
	MaxOrbsWaitingInCollector = 60, -- au-delà les dragons attendent (limite instances)
	OrbLifetimeSeconds = 0, -- 0 = n'expire pas
	-- V324 corrections : la monture (rôle « mount ») et le dragon de départ pendant la balade produisent à ce ratio de
	-- leur rythme normal, crédité directement au collecteur (Shared/Logic/ProductionMonture). PROVISOIRE.
	-- Équilibrage : nouveau joueur, Voltrave 331 pièces/min -> 166/min à dos de dragon (avant : 0) ; un dragon posé
	-- dans un habitat produit toujours plus (100 %) : placer reste le meilleur choix dès qu'un habitat est libre.
	MontureRatio = 0.5,
}

GameConfig.Lizards = {
	StartingActiveSlots = 1, -- PROVISOIRE
	MaxActiveSlots = 10, -- PROVISOIRE
	-- Audit F29 : trajet collecteur -> vente (studs) qui sert au CALCUL du temps de livraison. C'est la valeur de toutes
	-- les simulations d'équilibre. La base compacte avait ramené le trajet dessiné à 13 studs : le premier lézard livrait
	-- 2,6 fois la production du dragon de départ. Il redevient une petite aide ; il marche, il ne file plus.
	TrajetReference = 34,
}

-- Phase 9 (CQ V4) : lézards EXPLORATEURS (accompagnent le joueur, bonus de vitesse). Valeurs V2 simulées
-- (tools/simulation_poursuite_v3.py, tools/equilibrage_F.py) : PROVISOIRES, à valider par l'utilisateur.
GameConfig.Explorers = {
	Base = 0.01, -- +1 % par explorateur
	PerRarity = 0.0027, -- +0,27 % par rang de rareté
	PerLevel = 0.0015, -- +0,15 % par niveau
	MaxLevel = 20,
	Cap = 0.12, -- cumul plafonné à +12 %
	WithEgg = 0.5, -- avec un œuf : moitié du bonus (la poursuite reste tendue)
	StartingSlots = 1, -- 1 emplacement gratuit
	MaxSlots = 3,
	SlotPrices = { 25_000, 250_000 }, -- pièces du jeu
	UpgradeBase = 400, -- prix du niveau 1 d'un commun ; × (1 + 0,35 × rang de rareté) × 1,45^niveau
	UpgradeGrowth = 1.45,
	FollowSpeedMin = 14, -- studs/s : vitesse de rattrapage minimale (visuel)
}

-- Phase 9 (CQ V4) : ENTRAÎNEMENT de vitesse (station du village, le joueur vole sur place sur un dragon).
-- Chaque palier se paie en pièces puis se gagne par une courte séance ; interruption sans perte. PROVISOIRE.
GameConfig.Training = {
	PerLevel = 0.25, -- studs/s permanents par palier
	MaxLevel = 12, -- plafond +3 studs/s
	-- 2026-12-18 (corrections du propriétaire) : AUTOMATIQUE, gratuit, sans limite de durée. Se tenir dans le cercle de la
	-- station suffit ; palier L -> L+1 en AutoSecondsBase × AutoGrowth^L secondes (30 s, 38 s, … ~5 min 50 ; +3 studs/s
	-- en ~27 min de présence). Les anciennes séances payantes (SessionSeconds, prix) ne servent plus.
	AutoSecondsBase = 30, -- PROVISOIRE
	AutoGrowth = 1.25, -- PROVISOIRE
	Rayon = 9.5, -- PROVISOIRE : rayon (studs) du cercle d'entraînement (anneau bleu de la plateforme)
	SessionSeconds = 20, -- ancien (séances payantes), plus utilisé
	PriceBase = 1_500, -- ancien
	PriceGrowth = 1.6, -- ancien
	Reach = 16, -- distance (studs) d'affichage du panneau de progression
	Species = "Braisillon", -- dragon de la station (modèle du catalogue, aucun achat)
}

GameConfig.Roll = {
	StartingRollSlots = 1, -- validé : 1 socle gratuit
	MaxRollSlots = 5, -- validé : 5 socles au plus
	-- Corrections groupées (2026-12-18 nuit) : Roll en 3D sur des SOCLES physiques. Un lancement active tous les socles
	-- débloqués (tirages indépendants) et se paie en pièces du jeu ; les lézards obtenus rejoignent la collection.
	PrixParSocle = 250, -- PROVISOIRE : prix d'un tirage sur un socle (= prix de l'ancienne adoption d'un Commun)
	PrixParRenaissance = 1, -- PROVISOIRE : prix × (1 + 1 × Renaissances), comme le multiplicateur de revenus
	RerollCooldownSeconds = 4, -- PROVISOIRE : durée minimale entre deux lancements (animation comprise)
	LuckPerLevel = 0.08, -- PROVISOIRE : chance ×(1 + 0,08 × niveau) par rang de rareté (affichée « ×1,08 »)
	CopiesMax = 10, -- PROVISOIRE : au-delà de 10 exemplaires d'une espèce, le doublon est converti en pièces
	RemboursementDoublon = 0.5, -- PROVISOIRE : part du prix du socle rendue pour un doublon converti
}

GameConfig.Rebirth = {
	-- Phase 7 (CQ) : courbe lissée (tools/optim_rebirth, 6 graines) : plus de mur entre R2 et R3, ~22 h jusqu'à R12
	BaseCost = 25_000, -- PROVISOIRE : 1re Renaissance vers 45 min de jeu actif
	CostGrowth = 7, -- PROVISOIRE (simulation, phase 7) : multiplicateur du 1er palier (R0 -> R1)
	MinCostGrowth = 1.15, -- PROVISOIRE (choix utilisateur, CQ phase 6) : multiplicateur visé en fin de partie
	CostGrowthDecay = 0.76, -- PROVISOIRE : l'écart au minimum diminue de 24 % par palier
	-- Bases compactes (2026-12-17) : +100 % au lieu de +50 % par Renaissance, pour compenser les dragons actifs en moins
	-- (8 au lieu de 21) ; mêmes moments de Renaissance qu'avant à ±10 % jusqu'à R10 (tools/sim_emplacements).
	MultiplierPerRebirth = 1, -- PROVISOIRE : multiplicateur permanent = 1 + 1 * rebirths
	-- Phase 6 : condition en plus du coût — emplacements de production débloqués (preuve de progression)
	RequiredSlotsBase = 4, -- PROVISOIRE : 4 emplacements pour la 1re Renaissance
	RequiredSlotsPerRebirth = 2, -- PROVISOIRE : +2 par Renaissance déjà faite (6 pour la 2e), plafond MaxProductionSlots
}

-- Phase 6 : améliorations INDIVIDUELLES d'un dragon (achetées dans « Mes dragons », conservées au Rebirth).
-- coût = Base × rareté(prod) × taille(puissance) × Growth^index : le retour sur investissement ne dépend pas de la
-- rareté (un dragon rare coûte plus cher à améliorer mais rapporte d'autant plus).
GameConfig.DragonUpgrades = {
	Level = { Name = "Niveau", Base = 40, Growth = 1.42, PerLevel = 0.12, Max = 30 }, -- PROVISOIRE : +12 % / niveau
	Speed = { Name = "Vitesse de vol", Base = 60, Growth = 1.6, PerLevel = 0.05, Max = 12 }, -- PROVISOIRE : +5 % / niv.
}

GameConfig.Friends = {
	BonusPerFriend = 0.05, -- validé (valeur initiale)
	MaxBonus = 0.15, -- validé
}

GameConfig.Offline = {
	MaxSeconds = 12 * 3600, -- PROVISOIRE : plafond de l'absence comptabilisée
	Efficiency = 0.6, -- PROVISOIRE : production hors ligne à 60 %
	MinSecondsForSummary = 60,
}

GameConfig.Eggs = {
	CarrySpeedPenaltyPerKg = 0.035, -- PROVISOIRE : ralentissement par kg non compensé par la force
	MinCarrySpeedFactor = 0.45,
	DropReturnSeconds = 10, -- PROVISOIRE : œuf lâché revient au nid après 10 s
	CatchStunSeconds = 1.5, -- PROVISOIRE
	MaxIncubators = 3, -- PROVISOIRE (achetables ensuite)
	-- PROVISOIRE (phase 8, mesure en jeu) : le premier œuf du tutoriel éclot vite, quelle que soit sa taille ou sa
	-- rareté (sinon jusqu'à 10 minutes d'attente à l'étape « L'éclosion »). Aucun effet hors tutoriel.
	TutorialIncubationSeconds = 5, -- V324 corrections : le premier œuf incube 5 s puis éclot tout seul
	IncubatorReach = 14, -- distance max (studs) pour poser un œuf dans un incubateur de SA base (vérifiée serveur)
}

-- CQ V5 (2026-12-13) : équilibrage EXPÉRIMENTAL F4 retenu par l'utilisateur (tools/equilibrage_F.py). Les anciens
-- paramètres restent ici : Active = "Ancien" rétablit exactement le comportement d'avant (retour arrière).
GameConfig.Balance = {
	Active = "F4",
	Profiles = {
		Ancien = { GuardianSpeedPerBiome = 1.6, CarryFloor = {} :: { [string]: number }, FloorStrengthRelief = 0 },
		F4 = {
			GuardianSpeedPerBiome = 1.5, -- gardiens : 14 + 1,5 × (biome − 1) ; biome 12 = 30,5 studs/s
			-- ralentissement de référence par taille d'œuf, que la force ne fait pas disparaître
			CarryFloor = { Petit = 0, Moyen = 0.04, DemiGrand = 0.08, Grand = 0.13, Gros = 0.18 },
			-- la force (niveau d'amélioration / maximum) réduit ce ralentissement, au plus de moitié
			FloorStrengthRelief = 0.5,
		},
	},
}

-- CQ V3 interfaces (2026-12-15) : sélecteur RÉVERSIBLE de variante économique. « F4 » reste active partout.
-- « C » (simulateur : P2_C_V123_rb_reduit) n'est acceptée que sur les places privées listées ; ailleurs, F4.
-- Ces paramètres sont la SOURCE UNIQUE : le simulateur (tools/analyse_cq_eco.luau) les lit ici.
-- `Implante` liste les mécanismes de C réellement présents dans les services ; les autres restent à écrire.
-- PROVISOIRE : aucun prix définitif.
GameConfig.Economie = {
	Active = "F4", -- "F4" | "C"
	PlacesPrivees = { 106636963352161 } :: { number }, -- place privée de test (jamais le jeu principal)
	Variantes = {
		F4 = {} :: { [string]: any },
		C = {
			strengthSoft = { from = 12, growth = 1.3 }, -- prix de la Force ×1,3 par niveau au-delà du 12
			biomeGate = true, -- la Renaissance r+1 exige un œuf volé dans le biome r+2
			stars = { from = 11, share = 0.2 }, -- au-delà du stade 11 : étoiles, bonus ×0,2
			collection = { need = 2, bonus = 0.05, fusion = true, anySize = true },
			rebirthBonus = { incub = { 4, 8 }, liz = { 3, 6, 9 }, vol = { 5, 10 }, volPct = 0.01 },
		} :: { [string]: any },
	},
	Implante = { strengthSoft = true } :: { [string]: boolean },
}

-- CQ V6 lot 2 : décor des maquettes V2 (World/Monde9). Biomes activés ; vide = ancien décor partout (retour
-- arrière). Un biome n'est remplacé que si TOUS ses maillages sont téléversés (World/Monde9Assets).
GameConfig.Monde9 = {
	Biomes = { 1, 2, 3, 4, 5, 6, 7, 8, 9 } :: { number }, -- PROVISOIRE : 1-3 validés, 4-6 validés provisoirement (CQ V8, corrigés), 7-9 en essai
	MaxLightsPerBiome = 11, -- PROVISOIRE : à mesurer (FPS) dans Studio
	-- Audit avant lancement (F54) : les biomes 10 à 12 n'ont pas de maquette (monolithes au néon, sol plat). Ils
	-- reprennent le décor TERMINÉ d'un autre biome, recoloré : `Source` = biome d'origine, `Teinte` = multiplicateur des
	-- couleurs peintes (0 à 1), `Lueurs` = remplacement de chaque lueur, `Lueur` = lueur par défaut. La disposition de
	-- jeu (nids, chemin, gardien, murs) ne change pas. Réversible : retirer une entrée rend l'ancien décor du biome.
	-- PROVISOIRE : direction artistique à valider par le propriétaire.
	Variantes = {
		-- Terres corrompues : le marais mort, pourri par une énergie violette
		[10] = {
			Source = 4,
			Teinte = { 0.92, 0.5, 0.95 },
			Lueur = "d04dff",
			Lueurs = {
				b6ff59 = "ff3fae",
				a8ff59 = "ff3fae",
				["2fdfc7"] = "b13dff",
				b459ff = "8a35ff",
				["7dff99"] = "ff7ad9",
				deffc2 = "e7a6ff",
				ffd179 = "ff8a4a",
				ffdba0 = "ff9d6b",
				ffffff = "f3d4ff",
				f9fcff = "c98bff",
				f5faff = "b26bff",
				f3fbff = "9a4dff",
				["3f8974"] = "5b1f7d", -- eau du marais
			},
		},
		-- Royaume du néant : la grotte de cristal, éteinte et glacée, percée de lueurs bleu nuit
		[11] = {
			Source = 8,
			Teinte = { 0.36, 0.34, 0.62 },
			Lueur = "4b3bd6",
			Lueurs = {
				["7fe6ff"] = "6fb4ff",
				ff79e6 = "5a3dff",
				ffafef = "8f8bff",
				ffc9f2 = "a9b4ff",
				ffd26a = "cfe0ff",
				d079ff = "4a49ff",
				c399ff = "3f37b8",
				d5afff = "6a63e0",
				b479ff = "3a2bb0",
				["995bff"] = "2f239a",
				["7939df"] = "241a80",
			},
		},
		-- Dimension primordiale : le royaume céleste à minuit, or et étoiles
		[12] = {
			Source = 9,
			Teinte = { 0.46, 0.43, 0.86 },
			Lueur = "ffcf5a",
			Lueurs = {
				c2ecff = "7f9dff",
				fff2c0 = "b9a2ff",
				ffef9f = "ffd766",
				ffe69f = "ffc94a",
				ffe179 = "ffc23a",
				ffd849 = "ffb92e",
				fff7d5 = "cbb8ff",
			},
		},
	} :: { [number]: { Source: number, Teinte: { number }, Lueur: string, Lueurs: { [string]: string } } },
}

GameConfig.Guardian = {
	BaseSpeed = 14, -- biome 1
	SpeedPerBiome = 1.6, -- ANCIEN réglage (avant F4) : utilisé seulement si GameConfig.Balance.Active = "Ancien"
	-- Phase 7 (correction validée) : un gardien qui a pris un voleur en chasse le poursuit jusqu'à l'ENTRÉE DU VILLAGE,
	-- à travers les biomes précédents. Hors de son biome, sa vitesse est plafonnée à ce facteur × la vitesse du joueur
	-- SANS œuf : un joueur assez fort (œuf non ralentissant) le distance lentement, un joueur trop chargé est rattrapé.
	OutsideBiomeSpeedFactor = 0.9, -- PROVISOIRE
	-- Refonte V2, phase 1 : règle hors biome (Shared/Logic/GuardianChase.outsideSpeed).
	-- CQ final phase 1 (2026-12-14) : règle « porte » VALIDÉE pour la place privée de test (516 poursuites réelles).
	-- Hors de son biome, le gardien court à min(sa vitesse ; 1,2 × la vitesse RÉELLE du porteur avec l'œuf).
	-- Les autres variantes restent essayables dans Studio (attribut workspace « RegleGardien »).
	OutsideRule = "porte", -- VALIDÉ (place privée) : "actuelle" | "porte" | "degressif" | "endurance"
	OutsideCarryFactor = 1.2, -- VALIDÉ (place privée de test), valeur encore ajustable
	-- Audit F3 : un gardien plus lent que son voleur restait loin derrière (aucun danger ressenti). Distancé, il sprinte
	-- (Facteur × la vitesse du porteur, au plus SprintMax × la sienne) puis retrouve sa vitesse normale près de lui : il
	-- talonne. Un trajet propre reste gagnant, une hésitation se paie. Les poursuites perdues d'avance (gardien déjà plus
	-- rapide) ne changent pas. Proche et Loin sont en SECONDES de course du gardien : la marge d'erreur du joueur est la
	-- même dans tous les biomes (un arrêt de 1 s passe, un arrêt de 2 s se paie). Mesures : tools/sim_poursuites.luau.
	-- PROVISOIRE.
	Pression = { Proche = 0.9, Loin = 2, Facteur = 1.3, SprintMax = 1.9 },
	-- CQ final phase 1 : indicateur avant le vol (écart = vitesse en portant − vitesse du gardien). PROVISOIRE.
	RiskThresholds = { Accessible = 0, Risque = -1.5, Nid1Malus = 1.5 },
	OutsideEnduranceSeconds = 40, -- PROVISOIRE (variante « endurance »)
	PathRecomputeSeconds = 0.4,
	CatchDistance = 4, -- distance au CORPS (boîte orientée) du gardien, CQ V5
	-- audit F206 : derrière le fond de son biome, il laisse partir le voleur ce nombre de studs après sa portée réelle.
	-- F318 : 60 studs comptés depuis le fond avant, il en atteint 14 à 22 ; entre les deux, il restait bloqué. F338 : la
	-- marge en valait encore 8 au lieu de 4 ; un stud suffit, il ne reprend un voleur laissé que s'il rentre dans le biome
	AbandonFond = 1,
	WakeSeconds = 1.4, -- PROVISOIRE (CQ V5) : rugissement de réveil avant la poursuite (avance du voleur)
	BodyLength = 28, -- PROVISOIRE (CQ V5) : longueur du corps du gardien du biome 1 (dragon de production ≈ 12)
	BodyLengthPerBiome = 1.5, -- PROVISOIRE : +1,5 stud par biome (biome 12 ≈ 44)
	-- PROVISOIRE (CQ gardiens V3) : taille VISUELLE des gardiens exclusifs par rapport à la hitbox ; le museau reste au
	-- bord de la zone de capture, le surplus part vers l'arrière. Essais : Workspace attribut « EchelleGardiens ».
	VisualScale = 1.3,
	-- PROVISOIRE (validation provisoire V5.1) : taille visuelle UNIFORME (corps, pattes, tête, cou, ailes) par biome,
	-- indépendante de la zone de capture du serveur (BodyLength, CatchDistance inchangés). Les derniers gardiens sont
	-- les plus imposants. Essais : Workspace attribut « EchelleGardiens » = multiplicateur appliqué à cette table
	-- (le changer reconstruit les gardiens à chaud, en Studio).
	VisualScaleByBiome = { 1.3, 1.35, 1.4, 1.45, 1.5, 1.55, 1.6, 1.65, 1.7, 1.75, 1.8, 1.9 },
	-- CQ gardiens V3 : false = UN SEUL gardien physique par biome (voleurs poursuivis l'un après l'autre, le plus
	-- proche d'abord) ; true = ancienne règle CQ phase 7 (une copie « renfort » par voleur supplémentaire).
	Reinforcements = false, -- PROVISOIRE
}

GameConfig.Player = {
	BaseWalkSpeed = 18,
	SpeedMode = "Hybrid", -- "Player" | "Dragon" | "Hybrid" : choix à tester en prototype (cahier des charges §18)
}

-- Améliorations du panneau physique. cost(level) = base * growth^level ; effect(level) = perLevel * level
GameConfig.Upgrades = {
	LizardHarvestSpeed = {
		Name = "Vitesse des lézards",
		Base = 200,
		Growth = 1.6,
		PerLevel = 0.08,
		Max = 25,
		Unit = "%",
	},
	OrbSellValue = { Name = "Valeur des orbes", Base = 300, Growth = 1.65, PerLevel = 0.10, Max = 40, Unit = "%" },
	-- CQ V248 (première expérience) : Base 1 000 -> 500, PROVISOIRE. Un seul Lézardeau (1 orbe par voyage) bride le
	-- débutant dès le 2e dragon ; le 2e lézard actif arrive plus tôt. Simulation (tools/sim_debutant, sim_emplacements) :
	-- revenu à 30 min +50 % (lézards seuls), Renaissances R1-R12 inchangées (±0,03 h). Voir ECONOMY.md.
	LizardSlots = { Name = "Lézards actifs", Base = 500, Growth = 3.2, PerLevel = 1, Max = 9, Unit = "" },
	-- Corrections du propriétaire (2026-12-16) : la Force se GAGNE à la station d'entraînement (gratuit, illimité ;
	-- Config/EntrainementForce, Services/ForceService). Elle ne se vend plus au panneau (Entrainement = true) ; Base et
	-- Growth restent pour le simulateur (référence « achat ») et la variante économique C. Niveaux achetés conservés.
	Strength = {
		Name = "Force",
		Base = 250,
		Growth = 1.55,
		PerLevel = 2,
		Max = 50,
		Unit = "",
		Entrainement = true, -- PROVISOIRE (décision du propriétaire à confirmer) : false = achat en pièces rétabli
	},
	-- V318 (2026-12-19, demande du propriétaire) : la Vitesse ne s'achète plus (Piste draconique + œufs portés en
	-- aventure). Entrainement = true : refusée par le serveur, absente du panneau et de la Forge. Les niveaux déjà
	-- achetés restent appliqués (Session.walkSpeed) : aucun joueur ne perd de vitesse. Base/Growth : simulateur seulement.
	Speed = { Name = "Vitesse", Base = 250, Growth = 1.6, PerLevel = 0.6, Max = 30, Unit = "", Entrainement = true },
	ProductionSlots = {
		Name = "Habitats de dragons",
		Base = 0,
		Growth = 1,
		PerLevel = 1,
		Max = GameConfig.Base.MaxProductionSlots - GameConfig.Base.StartingProductionSlots, -- 6 (bases compactes)
		Unit = "",
		UsesSlotPricing = true,
	},
	-- 2026-12-18 nuit : chance et socles sont INDÉPENDANTS (aucun prérequis, prix et progression propres). PROVISOIRE.
	RollLuck = { Name = "Chance de Roll", Base = 400, Growth = 1.7, PerLevel = 1, Max = 30, Unit = "niv." },
	RollSlots = { Name = "Socles de Roll", Base = 1_500, Growth = 5, PerLevel = 1, Max = 4, Unit = "" },
}

GameConfig.RateLimits = { -- requêtes max par fenêtre de secondes, par joueur et par remote
	Default = { Count = 10, Window = 1 },
	Purchase = { Count = 3, Window = 1 },
}

GameConfig.Playtime = { -- paliers cumulés (secondes), validés
	300,
	900,
	1800,
	2700,
	4500,
	9000,
	10800,
}

-- Phase 7 : bonus PERMANENTS de l'Index quand une catégorie est TERMINÉE (cumulables).
-- Statistiques : money (argent à la vente), speed (vitesse du joueur), luck (chance du Roll), strength (force),
-- incubation (vitesse d'incubation), harvest (vitesse de récolte des lézards), production (valeur produite).
GameConfig.IndexBonus = {
	Rarities = { -- valeurs PROVISOIRES données par l'utilisateur (2026-12-10)
		Commun = { stat = "money", value = 0.05 },
		PeuCommun = { stat = "speed", value = 0.05 },
		Rare = { stat = "luck", value = 0.05 },
		Epique = { stat = "strength", value = 0.10 },
		Legendaire = { stat = "money", value = 0.10 },
		Mythique = { stat = "incubation", value = 0.10 },
		Divin = { stat = "harvest", value = 0.10 },
		Cosmique = { stat = "money", value = 0.15 },
		Celeste = { stat = "luck", value = 0.10 },
		Transcendant = { stat = "strength", value = 0.15 },
		Secret = { stat = "money", value = 0.20 },
		Primordial = { stat = "production", value = 0.25 },
	},
	Extra = { -- PROVISOIRE (proposition, non chiffrée par le brief)
		lizards = { stat = "harvest", value = 0.10 }, -- les 60 lézards
		mutations = { stat = "money", value = 0.10 }, -- les 8 mutations obtenues sur des dragons
		sizes = { stat = "strength", value = 0.05 }, -- les 5 tailles
		fusions = { stat = "luck", value = 0.10 }, -- toutes les recettes de fusion réalisées
	},
}

-- Phase 7 : fusion de deux dragons (même espèce, même mutation → mutation supérieure). PROVISOIRE.
GameConfig.Fusion = {
	Enabled = true, -- coût en pièces activé (le brief : « coût éventuel »)
	Base = 250, -- coût = Base × multiplicateur de rareté × multiplicateur de la mutation obtenue
	ImportantRarityRank = 4, -- Légendaire et plus : confirmation renforcée
	ImportantMutationRank = 2, -- Diamant et plus : confirmation renforcée
}

-- Phase 7 : monture. Une selle compatible est obligatoire. TOUT est PROVISOIRE.
-- Ne contourne ni biomes ni poursuites : pas de vol libre (plané seulement, interdit avec un œuf), bonus réduit avec un
-- œuf, vitesse plafonnée, et la vitesse des gardiens hors de leur biome suit la vitesse réelle du joueur monté.
GameConfig.Mounts = {
	-- part du bonus de vitesse conservée avec un œuf en main. 0,5 faisait atteindre le biome 12 deux fois plus vite
	-- (simulation, ECONOMY.md « Montures et compagnons ») : réduit à 0,2.
	CarryFactor = 0.2,
	MaxSpeed = 60, -- studs/s à dos de dragon
	GlideFallSpeed = 14, -- vitesse de chute maximale en planant (saut maintenu)
	-- CQ phase 7 « montures plus imposantes » : hauteur du dos (studs) ; le dragon est agrandi pour l'atteindre
	-- (18 à 25 studs de long ; avant : 4 studs, 12 à 15 de long). Multipliée selon la taille du dragon. PROVISOIRE.
	DefaultSeat = 6,
	Seat = {
		Quadrupede = 6.2,
		Behemoth = 6.8,
		Cristallin = 6.2,
		Hydre = 6,
		Astral = 5.8,
		Wyverne = 5.6,
		Plume = 5.6,
		Amphiptere = 5.6,
		Serpentin = 5.2,
		Raie = 5,
	} :: { [string]: number },
	SizeFactor = { Petit = 0.92, Moyen = 1, DemiGrand = 1.06, Grand = 1.13, Gros = 1.22 } :: { [string]: number },
	MinZoom = 18, -- recul minimal de la caméra à dos de dragon (studs)
}
GameConfig.Saddles = {
	{
		id = "Cuir",
		name = "Selle de Cuir",
		price = 5_000,
		speed = 0.15,
		strength = 0.05,
		glide = false,
		archetypes = { "Quadrupede", "Behemoth", "Cristallin" },
	},
	{
		id = "Voltige",
		name = "Selle de Voltige",
		price = 15_000,
		speed = 0.20,
		strength = 0,
		glide = true,
		archetypes = { "Wyverne", "Plume", "Raie", "Amphiptere" },
	},
	{
		id = "Ondine",
		name = "Selle Ondine",
		price = 15_000,
		speed = 0.18,
		strength = 0.10,
		glide = false,
		archetypes = { "Serpentin", "Hydre", "Astral" },
	},
	{
		id = "Course",
		name = "Selle de Course",
		price = 100_000,
		speed = 0.30,
		strength = 0,
		glide = false,
		archetypes = { "Quadrupede", "Wyverne", "Serpentin", "Plume", "Raie", "Amphiptere" },
	},
	{
		id = "Royale",
		name = "Selle Royale",
		price = 1_000_000,
		speed = 0.35,
		strength = 0.15,
		glide = true,
		archetypes = { "*" },
	},
}

-- Phase 7 : compagnons (suivent le joueur, ne produisent pas). PROVISOIRE.
GameConfig.Companions = {
	Max = 3,
	Base = 0.02, -- +2 % pour un Commun Normal
	PerRarity = 0.01, -- +1 % par rang de rareté
	PerMutation = 0.005, -- +0,5 % par rang de mutation
	CapPerStat = 0.30, -- plafond par statistique
	Stat = { -- statistique donnée selon le type de corps
		Quadrupede = "strength",
		Behemoth = "strength",
		Hydre = "strength",
		Cristallin = "strength",
		Wyverne = "speed",
		Serpentin = "speed",
		Raie = "speed",
		Amphiptere = "speed",
		Draconet = "luck",
		Plume = "luck",
		Spectral = "luck",
		Astral = "luck",
	} :: { [string]: string },
}

-- Phase 2 (intégration contrôlée, 2026-12-15) : direction « Royaume draconique ». PROVISOIRE.
-- Seuls le HUD et les écrans listés passent au nouveau style ; les autres menus restent en « Grand Ciel » tant que ces
-- trois interfaces n'ont pas été testées dans Studio et validées (consigne : tester avant de généraliser).
-- Theme = "GrandCiel" rend immédiatement l'ancienne interface (aucune donnée de joueur concernée).
GameConfig.UI = {
	Theme = "Royaume", -- "Royaume" | "GrandCiel"
	-- Validation conditionnelle du CQ V3 (2026-12-16) : la direction Royaume s'applique à TOUS les menus (avant :
	-- l'Antre et la Forge seulement ; les autres gardaient les icônes de l'ancienne planche, vides après réduction).
	EcransRoyaume = {
		Dragons = true,
		Ameliorations = true,
		Sac = true,
		SacOeufs = true,
		Fioles = true,
		Fusion = true,
		Montures = true,
		Selles = true,
		Compagnons = true,
		Lezards = true,
		Roll = true,
		Index = true,
		IndexLezards = true,
		IndexOeufs = true,
		IndexMutations = true,
		Rebirth = true,
		Arene = true, -- audit F34 : même habillage que les autres menus
		Oeufs = true,
		MesOeufs = true,
		Parametres = true,
		BonRetour = true,
	} :: { [string]: boolean },
	-- matière intérieure de chaque écran (personnalité du menu, maquettes V2) ; PROVISOIRE pour les nouveaux écrans
	Matieres = {
		Dragons = "antre",
		Fusion = "autel",
		Montures = "antre",
		Selles = "antre",
		Compagnons = "antre",
		Ameliorations = "forge",
		Sac = "marche",
		SacOeufs = "marche",
		Fioles = "autel",
		Lezards = "marche",
		Roll = "marche",
		Rebirth = "autel",
		Arene = "marche",
		IndexMutations = "autel",
	} :: { [string]: string },
}

-- V324 (brief §2) : dragon de départ = Voltrave (RARE, Foudre, quadrupède ailé), garanti à la première éclosion de
-- l'introduction (aucun tirage). Variante visuelle exclusive « bleu électrique et or » : Config/DragonDepart.
-- Les anciens profils gardent leur Brindeflamme (marqué `depart` à l'arrivée : monture sans selle inchangée).
GameConfig.StarterDragon = "Voltrave"
GameConfig.AncienDragonDepart = "Brindeflamme"
-- V324 (brief §13) : le nid perché (Layout.NidPercheLocal) tire sa rareté plusieurs fois et garde la meilleure :
-- récompense du détour en vol. PROVISOIRE.
GameConfig.NidPerche = { TiragesRarete = 2 }
GameConfig.StarterLizard = nil :: string? -- V324 (brief §4) : AUCUN lézard offert ; le premier s'obtient au Roll

-- Première expérience (V253, 2026-12-18) : TOUT EST PROVISOIRE, à régler avec un vrai nouveau profil en jeu.
-- Logique pure : Shared/Logic/PremiereExperience (tests/premiereexperience.spec.luau). Statistiques du dragon de départ
-- inchangées ; seul le TOUT PREMIER lot d'orbes du profil est avancé (2 orbes, une seule fois : ~20 pièces).
GameConfig.PremiereExperience = {
	PoseAuto = true, -- PROVISOIRE : le dragon de départ est posé dans l'habitat 1 à la création du profil
	DureeOrbePremierLot = 1, -- PROVISOIRE : secondes par orbe du 1er lot du profil (normal : ~10,3 s pour Brindeflamme)
	PortageMin = 0.9, -- audit F87 : le tout premier œuf se porte sans peine, quelle que soit sa taille
	AttenteMax = 20, -- PROVISOIRE : le dragon attend au plus 20 s après le chargement (client muet, ancien client)
	AttenteApresBienvenue = 14, -- PROVISOIRE : après l'accueil, il attend au plus 14 s une caresse (V294 : 8 s trop court)
	DelaiApresCaresse = 1.2, -- PROVISOIRE : la caresse se joue avant le départ (le 1er lot part ~2 s après)
	Bienvenue = { -- client (Controllers/Bienvenue) : courte scène d'accueil, sautable, une fois par profil
		Duree = 5.5, -- PROVISOIRE : ≤ 6 s demandées
		RecuCamera = 11, -- PROVISOIRE : studs entre la caméra et le dragon pendant le salut
		AuraSecondes = 25, -- PROVISOIRE : aura dorée discrète autour du dragon de départ (vue par ce joueur seul)
	},
	-- Baptême de l'air (logique pure : Shared/Logic/Bapteme, tests/bapteme.spec.luau ; serveur : BaptemeService).
	-- Une fois par profil, monture temporaire sur le dragon de départ, sans bonus de selle, vol limité au village.
	Bapteme = {
		Actif = true,
		Duree = 45, -- PROVISOIRE : secondes de vol
		Selle = "Cuir", -- PROVISOIRE : statistiques de vol de la selle la plus lente (Config/Vol.Selles), aucun bonus
		DelaiSecours = 180, -- PROVISOIRE : proposé après 3 min de jeu si la 1re amélioration n'est pas encore achetée
		GraceHorsZone = 3, -- PROVISOIRE : secondes hors du village avant le retour doux à la base
		Marge = 6, -- studs en retrait des murs du village et de l'arche
		MargePlafond = 10, -- studs tolérés au-dessus du plafond de vol du village
		FonduSecondes = 0.5, -- fondu au noir avant le retour à la base (atterrissage automatique)
	},
}

return GameConfig
