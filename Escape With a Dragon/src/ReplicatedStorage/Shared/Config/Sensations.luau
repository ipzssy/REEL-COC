--!strict
-- V253 suite (2026-12-18) : « game feel » du vol et de la monture. TOUT EST PROVISOIRE (écrit, non testé en jeu) :
-- à régler en jeu, manette en main, sur PC, téléphone et console.
-- Module sans dépendance : lu par le serveur (MountService), le client (VolFx, MountFx, écrans) et les tests Lune.
-- Logique pure : Shared/Logic/SensationsVol (vol, caméra, ailes) et Shared/Logic/MontureDepart (monture de départ).
-- Les vitesses de vol par selle restent dans Config/Vol ; les règles d'économie dans GameConfig.

local Sensations = {}

-- ===== Vol : inertie, pente, ailes =====
Sensations.Vol = {
	-- Piqué / montée : l'énergie de la pente s'ajoute à la vitesse horizontale (PROVISOIRE).
	GainPique = 0.55, -- studs/s gagnés par seconde et par studs/s de descente (piqué = accélère)
	PerteMontee = 0.35, -- studs/s perdus par seconde et par studs/s de montée (montée = ralentit)
	BonusPiqueMax = 1.18, -- vitesse max en piqué = élan × 1,18 (reste sous le contrôle serveur : élan × 1,5 + 6)
	PlancherMontee = 0.55, -- en montée, la vitesse ne descend pas sous 55 % de la croisière (jamais de décrochage)
	RetourEnergie = 0.6, -- 1/s : l'excès de vitesse d'un piqué se dissipe en douceur une fois à plat
	-- Ailes : en plané, quelques battements de relance réguliers (les ailes restent VISIBLES en croisière).
	PeriodeRelance = 3.2, -- s entre deux relances en plané
	DureeRelance = 1.1, -- s de battements par relance
	CadenceRelance = 1.05,
	CadenceElan = 1.75, -- cadence minimale des battements en élan (Maj / R2 / bouton Élan)
	CadenceMontee = 1.5, -- cadence minimale en montée franche
	CadenceStationnaire = 1.3, -- vol sur place : battements appuyés
	SeuilPiquePlane = -6, -- studs/s : en dessous, ailes repliées en plané (piqué), pas de relance
	-- Effets
	TraineesVitesse = 0.85, -- traînées au bout des ailes au-delà de 85 % de l'élan (ou élan tenu)
	TraineesDuree = 0.35, -- s de vie des traînées
	PoussiereDecollage = 28, -- particules (× profil graphique) soulevées au décollage
	PoussiereAtterrissage = 22, -- particules (× profil graphique) à l'atterrissage
	HauteurPoussiere = 14, -- studs : pas de poussière si le sol est plus loin
	ForceBattementMin = 0.45, -- volume relatif du battement en croisière (CreatureSons.evenement)
	ForceBattementMax = 1.15, -- volume relatif en montée, élan ou décollage
}

-- ===== Caméra de vol : suivi amorti derrière et au-dessus, anticipation dans les virages =====
Sensations.Camera = {
	Suivi = 2.4, -- 1/s : la caméra se replace derrière la monture (plus haut = plus raide)
	SuiviElan = 3.4, -- 1/s : à pleine vitesse, le replacement est plus franc
	Plongee = math.rad(14), -- regard incliné vers le bas (caméra légèrement au-dessus)
	PlongeeTangage = 0.35, -- part du tangage de la monture reprise par la caméra (piqué : la caméra plonge)
	Anticipation = 0.55, -- rad de décalage du regard par rad de roulis (on voit où l'on tourne)
	AnticipationMax = math.rad(16),
	RepriseApresControle = 1.4, -- s : après un mouvement manuel (souris, doigt, stick droit), suivi suspendu
	RepriseDuree = 1.2, -- s : puis le suivi reprend progressivement
	RoulisCamera = 0.22, -- part du roulis de la monture reprise par la caméra
	RoulisCameraMax = math.rad(7),
	ChampBase = 70, -- degrés
	ChampElan = 84, -- degrés à pleine vitesse (vent)
	ChampPique = 3, -- degrés de plus en piqué rapide
	LissageChamp = 3, -- 1/s
	ReduireMouvements = 0.35, -- facteur appliqué au roulis, à l'anticipation et au champ si « Réduire les animations »
}

-- ===== V324 (point 14) : vol spectaculaire. PROVISOIRE, écrit, NON TESTÉ EN JEU. Logique : Shared/Logic/SensationsVol =====
-- Réduction : Réglages > « Effets visuels » (aucun / légers / complets) et « Réduire les animations », combinés au profil
-- graphique (GraphicsProfile.particles) par SensationsVol.niveauEffets. 0 = aucun effet de vitesse.
Sensations.Spectacle = {
	Reduction = { aucun = 0, legers = 0.45, complets = 1, Animations = 0.5 }, -- facteurs multipliés entre eux
	-- Vent : boucle sonore dont le volume et la hauteur suivent la vitesse (son déjà importé, voir MountFx)
	VentDebut = 0.3, -- fraction de l'élan sous laquelle le vent est presque muet
	VentVolumeMin = 0.05,
	VentVolumeMax = 0.6,
	VentHauteurMin = 0.8,
	VentHauteurMax = 1.35,
	-- Lignes de vitesse et filets d'air autour du cavalier (ParticleEmitter local)
	LignesDebut = 0.55, -- fraction de l'élan où les lignes apparaissent
	LignesTaux = 70, -- particules/s à pleine vitesse (× niveau d'effets)
	-- Particules élémentaires (couleur de l'élément du dragon, ModelFactory.ElementColors) derrière la monture
	ElementTaux = 22, -- particules/s à pleine vitesse (× niveau d'effets) ; un peu même en croisière
	ElementMin = 0.25, -- part du taux en vol lent
	-- Effet de passage : franchir ce seuil de l'élan déclenche un souffle (son + élargissement bref du champ)
	SeuilPassage = 0.92,
	RearmementPassage = 0.8, -- il faut redescendre sous 80 % de l'élan pour le réarmer
	ChampPassage = 6, -- degrés ajoutés un instant
	DureePassage = 0.45, -- s
	-- Corps : pattes repliées en vol, tête vers l'intérieur du virage, queue qui ondule avec l'effort
	PattesRepli = math.rad(55), -- rotation des épaules / cuisses repliées (sens à vérifier en jeu par squelette)
	PattesRepliBas = math.rad(-40), -- avant-bras / tibias ramenés sous le ventre
	DureeRepli = 0.6, -- s après le décollage (et pour les déplier avant l'atterrissage)
	TeteVirage = 0.6, -- rad de lacet de la tête par rad de roulis
	TeteTangage = 0.5, -- part du tangage compensée (la tête regarde l'horizon)
	TeteMax = math.rad(25),
	QueueAmplitude = math.rad(7), -- ondulation de base de la queue en vol
	QueueAmplitudeEffort = math.rad(9), -- ajoutée à pleine vitesse
	QueueFrequence = 1.6, -- Hz
	QueueVirage = 0.5, -- la queue part à l'opposé du virage (contrepoids)
}

-- ===== Monture de départ =====
-- Le dragon de départ (GameConfig.StarterDragon) peut être monté dès les premières minutes, sans rien acheter :
-- harnais d'apprenti GRATUIT, jamais enregistré dans la sauvegarde (aucune migration, rien de retiré).
-- Statistiques de débutant inchangées : aucun bonus de vitesse ni de Force ; vol à la vitesse de la selle la plus lente.
-- Pendant la balade il QUITTE son habitat (il ne produit pas pendant qu'il te porte) et y retourne quand tu descends.
Sensations.Monture = {
	Depart = {
		Actif = true,
		Selle = {
			id = "Apprenti",
			name = "Harnais d'apprenti",
			price = 0,
			speed = 0,
			strength = 0,
			glide = false,
			archetypes = { "*" }, -- réservé au dragon de départ (MontureDepart.harnaisPour)
		},
		SelleVol = "Cuir", -- statistiques de vol (Config/Vol.Selles) : la selle la plus lente
		VisuelSelle = "Cuir", -- modèle 3D et image utilisés pour le harnais (Assets.Objets, Images)
		ApresRevenu = true, -- conseil « Monte sur ton dragon » seulement après le premier revenu
	},
}

return Sensations
