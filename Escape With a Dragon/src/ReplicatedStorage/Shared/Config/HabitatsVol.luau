--!strict
-- Habitats de dragons et vols groupés (décision du propriétaire du 2026-12-17 : fin des 21 emplacements alignés).
-- TOUTES LES VALEURS SONT PROVISOIRES : à régler en jeu (Studio, PC + téléphone) puis à valider par le propriétaire.
-- Module pur (aucune API Roblox) : lu par le serveur (ProductionService, WorldBuilder), le client (Visuals) et les
-- tests Lune. Positions en repère LOCAL de base (Layout.Local : X droite, Y haut, -Z = devant, vers la place).
-- Voir BASE_DESIGN.md, section « Habitats et vols groupés — 2026-12-17 ».

local HabitatsVol = {}

-- Production en vols groupés (Shared/Logic/VolsGroupes). Le TAUX MOYEN d'orbes ne change pas : chaque orbe garde la
-- durée de l'ancien aller-retour (ProductionService.tripDuration) ; seul le transport est regroupé.
HabitatsVol.Production = {
	IntervalleLot = 36, -- PROVISOIRE : secondes visées entre deux départs (30 à 45 demandés)
	OrbesMin = 2, -- PROVISOIRE : plus petit lot d'un vol normal
	OrbesMax = 20, -- PROVISOIRE : plus gros lot (dragons très rapides, la nuit)
	PremierLot = 2, -- PROVISOIRE : premier vol après la pose, vite visible pour un débutant
	ReposMin = 6, -- PROVISOIRE : secondes posé au minimum entre deux vols (jamais d'aller-retour enchaîné)
	CapaciteLots = 2, -- PROVISOIRE : l'habitat garde au plus 2 lots ; au-delà il s'arrête (comme l'ancien collecteur plein)
	OrbesVisibles = 10, -- PROVISOIRE : orbes dessinées autour d'un habitat (le compte réel peut être plus grand)
	OrbesPorteesVisibles = 6, -- PROVISOIRE : orbes dessinées sous le dragon en vol
}

-- Vol (Shared/Logic/TrajectoireVol). Durées en secondes, distances en studs.
HabitatsVol.Vol = {
	Accroupi = 0.4, -- PROVISOIRE : le dragon se ramasse avant de sauter
	Decollage = 1.0, -- PROVISOIRE : début du trajet, battements forts
	Depot = 1.8, -- PROVISOIRE : vol stationnaire au-dessus du collecteur, les orbes tombent
	Atterrissage = 1.2, -- PROVISOIRE : fin du trajet retour, freinage
	VitesseMult = 1.0, -- PROVISOIRE : vitesse de croisière = vitesse de vol du dragon × ce facteur
	AllerMin = 2.5, -- PROVISOIRE : bornes du trajet aller (hors accroupi et décollage)
	AllerMax = 7,
	AltitudeCroisiere = 9, -- PROVISOIRE : au-dessus du plus haut des deux points (évite habitats et remparts)
	HauteurSortie = 5, -- PROVISOIRE : montée verticale du décollage (les alcôves ont leur propre valeur)
	HauteurStationnaire = 10, -- PROVISOIRE : au-dessus du bassin du collecteur
	EcartStationnaire = 8, -- PROVISOIRE : point de dépôt décalé vers l'habitat (4,5 -> 8 le 2026-12-18 : dragons superposés vus en jeu)
	EcartRetour = 7, -- PROVISOIRE : le retour passe à côté de l'aller (boucle, pas la même ligne)
	Acceleration = 0.3, -- PROVISOIRE : part de chaque trajet en accélération puis en freinage
	BalancementDepot = 0.35, -- PROVISOIRE : amplitude du balancement en vol stationnaire
	SecousseAmplitude = 0.45, -- PROVISOIRE : écrasement du corps à l'atterrissage (amorti)
	SecousseDuree = 0.6,
	Accroupissement = 0.5, -- PROVISOIRE : le corps descend de 0,5 stud avant le saut
	-- battements d'ailes (même logique que MountFx : cadence selon la montée, plané en descente rapide)
	CadenceDecollage = 1.6,
	CadenceAtterrissage = 1.4,
	CadenceStationnaire = 1.15,
	CadenceMin = 0.85,
	CadenceMax = 1.7,
	MonteeCadence = 12, -- studs/s de montée pour +1 de cadence
	DescentePlane = -1.5, -- studs/s : en dessous (et assez vite), le dragon plane
	TenuePlane = 0.6, -- secondes minimum dans un état d'ailes (pas de clignotement Vol/Plane)
	LissageCap = 6, -- 1/s : vitesse à laquelle le dragon s'oriente (jamais de rotation instantanée)
}

-- Vie au repos (client, Controllers/Visuals) : en plus des gestes et du sommeil existants (ComportementDragon).
HabitatsVol.Repos = {
	PasDelaiMin = 18, -- PROVISOIRE : secondes entre deux petits déplacements sur l'habitat
	PasDelaiMax = 40,
	PasRayon = 1.3, -- PROVISOIRE : le dragon reste sur son lit
	PasDuree = 2.4,
	RegardAmplitude = 0.35, -- PROVISOIRE : radians, tête/corps qui regardent autour
	Respiration = 0.06, -- PROVISOIRE : studs (modèles sans animation surtout)
}

-- Niveaux de détail des vols (client) : en plus de Visuals (masqué au-delà de creatureFar, 10 Hz au-delà de 180).
HabitatsVol.Lod = {
	OrbesHabitat = 150, -- PROVISOIRE : au-delà, pas d'orbes autour des habitats
	DetailsVol = 120, -- PROVISOIRE : au-delà, ni orbes portées ni secousse ni petits pas
}

-- Habitats : au plus 8 (GameConfig.Base.MaxProductionSlots en construit au plus #Habitats). Formes et hauteurs
-- variées, orientés vers le collecteur (Layout.Local.Collector). sol = hauteur du lit (le dragon s'y pose),
-- sortie = montée verticale au décollage (nil = Vol.HauteurSortie). Les 2 premiers sont bas et près du collecteur
-- (départ), puis les côtés (4), le fond (6), les plus hauts en dernier (8). Inspiré de CONCEPTS/bases_v3
-- (Forteresse draconique : alcôves dans le rempart du fond, cour libre au centre).
export type Habitat = { x: number, z: number, sol: number, forme: string, sortie: number? }
HabitatsVol.Habitats = {
	{ x = -14, z = 24, sol = 1.2, forme = "NidRoche" },
	{ x = 14, z = 26, sol = 1.6, forme = "NidRacines" },
	{ x = -32, z = 33, sol = 3.2, forme = "NidRacines" },
	{ x = 32, z = 35, sol = 2.6, forme = "NidRoche" },
	{ x = 0, z = 45, sol = 6, forme = "Alcove", sortie = 3 },
	{ x = -42, z = 44, sol = 4.5, forme = "Alcove", sortie = 3 },
	{ x = 42, z = 44, sol = 5.5, forme = "Alcove", sortie = 3 },
	{ x = -20, z = 49, sol = 8.5, forme = "PicRocheux" },
} :: { Habitat }

HabitatsVol.RayonLit = 5 -- PROVISOIRE : rayon du lit d'un habitat (dragon compris)

-- Habitat i (au-delà de #Habitats, réutilise la liste : ne devrait pas arriver si MaxProductionSlots <= 8).
function HabitatsVol.habitat(i: number): Habitat
	local n = #HabitatsVol.Habitats
	return HabitatsVol.Habitats[((i - 1) % n) + 1]
end

-- ===== Contrôle qualité V248 : dépôts, désynchronisation, éclat des dragons placés (PROVISOIRE) =====
-- Section ajoutée le 2026-12-18 (effets et animations) ; ne modifie ni les positions des habitats ni les règles.

-- Places de dépôt (Shared/Logic/TrajectoireVol.placesDepot, client Visuals) : directions étalées et étages alternés.
HabitatsVol.Depots = {
	Etalement = math.rad(70), -- PROVISOIRE : demi-éventail des directions de dépôt autour du collecteur
	Etage = 3.5, -- PROVISOIRE : studs entre deux étages de dépôt
	Etages = 3, -- PROVISOIRE : nombre d'étages (voisins d'angle toujours à des étages différents)
}

-- Désynchronisation des animations (client, Controllers/CreatureAnim) : graine stable par dragon.
HabitatsVol.Desynchro = {
	Vitesse = 0.08, -- PROVISOIRE : ±8 % sur la cadence des boucles (repos, battements, marche)
	Gestes = 0.05, -- PROVISOIRE : ±5 % sur la vitesse des gestes ponctuels
}

-- Éclat des dragons PLACÉS dans les habitats (client, Visuals.attenuerEclat) : on voit l'anatomie, la mutation et la
-- rareté restent lisibles mais discrètes. Aucune statistique ni règle n'est touchée.
HabitatsVol.Eclat = {
	VeinesTransparence = 0.55, -- PROVISOIRE : veines lumineuses (pièce « Neon ») plus transparentes
	VeinesAssombrir = 0.4, -- PROVISOIRE : part de noir mélangée à leur couleur
	GrandNeon = 0.3, -- PROVISOIRE : une pièce Néon plus grande que cette part du corps redevient mate (plus de néon pleine surface)
	PetitNeonTransparence = 0.35, -- PROVISOIRE : petits éléments Néon (yeux exceptés) un peu voilés
	OrnementsNeonTransparence = 0.45, -- PROVISOIRE : ornements de mutation en Néon (cloques, flammes, étoiles)
	LumiereFacteur = 0.4, -- PROVISOIRE : luminosité de la lumière de mutation × ce facteur
	LumierePortee = 5, -- PROVISOIRE : portée maximale de cette lumière (studs)
	ParticulesTaux = 0.4, -- PROVISOIRE : taux des particules de mutation × ce facteur
	ParticulesEmission = 0.2, -- PROVISOIRE : LightEmission des particules de mutation
	ParticulesTaille = 0.7, -- PROVISOIRE : taille des particules × ce facteur
}

return HabitatsVol
