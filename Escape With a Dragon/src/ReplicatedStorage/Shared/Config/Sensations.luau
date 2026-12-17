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
