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
	-- V318 : 10 -> 0. Les orbes viennent du vortex extérieur (le dragon va les y chercher) : plus d'orbes autour de
	-- l'habitat. Le compte réel (attribut OrbesHabitat) reste publié par le serveur.
	OrbesVisibles = 0, -- PROVISOIRE : orbes dessinées autour d'un habitat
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
	-- V318 (2026-12-19) : passage par le vortex extérieur, derrière la base (Layout.Local.QueueVortex)
	AllerVortexMin = 6, -- PROVISOIRE : bornes de l'aller complet habitat -> vortex -> collecteur (hors collecte)
	AllerVortexMax = 14,
	RetourMin = 2.5, -- PROVISOIRE : bornes du retour collecteur -> habitat (= anciennes bornes de l'aller)
	RetourMax = 7,
	Collecte = 1.6, -- PROVISOIRE : secondes en vol stationnaire dans la queue du vortex (les orbes montent vers lui)
	EcartVortex = 4, -- PROVISOIRE : studs entre le bout de la queue et le point de collecte, côté base
	VariationVortex = 0.5, -- PROVISOIRE : radians d'écart d'un vol à l'autre autour de la queue
	HauteurMurVortex = 12, -- PROVISOIRE : altitude mini du passage au-dessus du rempart du fond (tours ≈ 10,4)
	AltitudeVortexCollecteur = 4, -- PROVISOIRE : marge au-dessus des deux points sur le trajet vortex -> collecteur
	AltitudeCroisiere = 9, -- PROVISOIRE : au-dessus du plus haut des deux points (évite habitats et remparts)
	HauteurSortie = 5, -- PROVISOIRE : montée verticale du décollage des habitats OUVERTS (sortie = nil)
	-- V253 : habitats couverts (Habitats[i].sortie) : après la sortie horizontale, rampe de montée progressive
	SortieRampe = 4, -- PROVISOIRE : studs parcourus vers l'avant pendant le début de la montée
	SortieMontee = 2.5, -- PROVISOIRE : studs gagnés sur cette rampe (ensuite : vers l'altitude de croisière)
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
	-- V253 : animation procédurale du corps (Shared/Logic/CorpsVivant, Controllers/CreatureAnim.corps)
	CorpsComplet = 55, -- PROVISOIRE : en deçà, tout le corps (pattes, tête, queue, respiration, clignements)
	CorpsSimple = 110, -- PROVISOIRE : en deçà, pattes repliées / tendues seulement (silhouette) ; au-delà, pose des pistes
	CorpsSimpleHz = 15, -- PROVISOIRE : fréquence des os procéduraux entre CorpsComplet et CorpsSimple
	DragonMiHz = 20, -- PROVISOIRE : mise à jour des dragons au-delà de DragonMi (10 Hz au-delà de 180, inchangé)
	DragonMi = 90,
	ReposFige = 120, -- PROVISOIRE : au-delà, un dragon posé ne « regarde » plus autour (aucun PivotTo s'il ne bouge pas)
	-- lézards (mesure réelle : les masquer = +11 images/s) : fréquence selon la distance, aucun PivotTo s'ils sont immobiles
	LezardPleinHz = 60, -- PROVISOIRE : à moins de LezardProche
	LezardProche = 45,
	LezardMiHz = 20, -- PROVISOIRE : jusqu'à LezardMi
	LezardMi = 100,
	LezardLoinHz = 8, -- PROVISOIRE : au-delà
	LezardVie = 45, -- PROVISOIRE : regard, paupières, queue (était 70)
}

-- ===== V253 : corps vivant (Shared/Logic/CorpsVivant ; client CreatureAnim.corps) — TOUT PROVISOIRE =====
-- Angles en DEGRÉS, convention des os Blender (blender/scripts/phase3_familles_anims.py : X = plier / baisser, Z =
-- tourner, Y = pencher). Les décalages s'ajoutent à la pose de repos des os ; les pistes Blender jouent par-dessus.
HabitatsVol.Corps = {
	-- pattes repliées en vol (1 = repli complet) ; os absents (Serpentin, Amphiptère, Raie) : ignorés
	Repli = {
		Cuisse = 35, -- cuisse vers l'arrière
		Tibia = 55, -- genou plié
		Pied = -30, -- pied rabattu
		Epaule = 25, -- bras vers l'arrière
		AvantBras = -65, -- avant-bras replié contre le poitrail
		Main = 45,
	},
	RepliDebut = 0.35, -- part du décollage passée au sol (poussée des pattes) avant de replier
	RepliDuree = 0.5, -- secondes pour replier
	ExtensionAvance = 0.7, -- secondes AVANT le début de l'atterrissage où les pattes commencent à se tendre
	ExtensionTendue = -0.3, -- valeur atteinte juste avant le contact (< 0 : pattes tendues vers l'avant, prêtes)
	Amorti = 0.35, -- secondes après le contact pour revenir à la pose de repos (absorption)
	-- respiration (os Torse, Bassin, Cou1)
	RespirationRepos = 1.6, -- degrés
	RespirationFreq = 0.24, -- Hz au repos
	Essoufflement = 2.2, -- degrés en plus juste après l'atterrissage
	EssoufflementFreq = 0.32, -- Hz en plus juste après l'atterrissage
	EssoufflementDuree = 7, -- secondes pour retrouver le souffle
	-- tête et cou
	RegardMax = 45, -- degrés : rotation maximale tête + cou vers une cible (joueur proche, collecteur, virage)
	RegardJoueur = 18, -- studs : le dragon posé suit des yeux un joueur plus proche
	RegardVirage = 0.8, -- la tête regarde dans le virage (× roulis)
	TeteNiveau = 0.6, -- la tête compense ce part du roulis (horizon stable)
	RegardDepot = 14, -- degrés : museau baissé vers le collecteur pendant le dépôt
	RegardFlane = 9, -- degrés : flânerie de la tête au repos (deux fréquences, jamais identique)
	-- queue (os Queue1..Queue5 : onde de la base vers la pointe)
	QueueRepos = 5,
	QueueVol = 7,
	QueueFreqRepos = 0.35, -- Hz
	QueueFreqVol = 0.7,
	QueueVirage = 0.35, -- contre-courbure dans les virages (× roulis, croît vers la pointe)
	QueueTangage = 6, -- degrés : queue relevée en vol (équilibre)
	-- clignements (os Paupiere.L/R s'ils existent ; sinon pièces « Oeil » aplaties ; sinon rien)
	ClignePeriode = 3.6, -- secondes en moyenne
	ClignDuree = 0.16,
	ClignDouble = 0.15, -- part de doubles clignements
	-- ailes : réglage de pose par phase (s'ajoute aux pistes)
	AilesFreinage = 14, -- degrés de balayage vers l'avant à l'atterrissage (freinage)
	AilesStationnaire = 8, -- degrés d'ouverture en plus en vol stationnaire au-dessus du collecteur
	SensBalayage = 1, -- PROVISOIRE : -1 si le freinage part vers l'arrière en jeu
	-- tangage du corps : redressement (cabré) pendant le freinage de l'atterrissage
	Cabre = 0.28, -- radians
	-- battements selon la taille : grand dragon = battements plus lents et plus amples
	TailleRef = 14, -- studs (diagonale de la boîte englobante) d'un dragon « moyen »
	CadenceTailleMin = 0.72,
	CadenceTailleMax = 1.15,
	RoulisTaille = 0.6, -- un très grand dragon s'incline moins (× MAX, interpolé)
	Rebond = 0.18, -- studs : le corps monte à chaque abaissement d'ailes (× effort)
	DecalageBattement = 0.25, -- PROVISOIRE : instant de l'abaissement des ailes dans la boucle « Vol » (0..1)
}

-- Ailes proportionnées (V253, CQ : « ailes petites pour sa taille ») : les os de l'aile (AileAvantBras*, Doigt*) sont
-- éloignés de leur os parent de ce facteur ; la membrane suit (maillage déformé par les os). PROVISOIRE : la vraie
-- correction est dans Blender (TRIPO_BLENDER_PIPELINE.md) ; ce facteur ne touche que les dragons PLACÉS.
HabitatsVol.Ailes = {
	Familles = {
		Behemoth = 1.3, -- corps massif, ailes du modèle trop courtes
		Hydre = 1.2,
		Quadrupede = 1.1,
		Cristallin = 1.1,
		Astral = 1.1,
		Draconet = 1,
		Plume = 1,
		Wyverne = 1,
		Spectral = 1,
		Amphiptere = 1,
		Raie = 1, -- l'aile EST le corps : jamais allongée
		Serpentin = 1,
	} :: { [string]: number },
	Especes = {
		ArdentEternel = 1.35, -- vidéo CQ V248 (04_cycle_dragon_rapproche) : ailes petites pour sa taille
	} :: { [string]: number },
	Max = 1.45, -- borne de sécurité (au-delà, la membrane se déforme trop)
}

-- Sons du cycle (client, Controllers/CreatureSons) : battements synchronisés, décollage, atterrissage.
HabitatsVol.Sons = {
	MaxSimultanes = 6, -- PROVISOIRE : sons de créatures joués en même temps, toutes créatures confondues
	MaxBattements = 3, -- PROVISOIRE : dont battements d'ailes
	PorteeBattement = 55, -- PROVISOIRE : studs (au-delà : aucun son lancé)
	PorteeDecollage = 80,
	PorteeAtterrissage = 70,
}

-- Habitats : au plus 8 (GameConfig.Base.MaxProductionSlots en construit au plus #Habitats). Formes et hauteurs
-- variées, orientés vers le collecteur (Layout.Local.Collector). sol = hauteur du lit (le dragon s'y pose).
-- sortie (V253, PROVISOIRE) : { hauteur, avant } = le dragon quitte son lit à « hauteur » studs et parcourt « avant »
-- studs À L'HORIZONTALE vers le collecteur avant de monter (même chemin à l'envers à l'atterrissage) ; nil = habitat
-- ouvert, montée directe de Vol.HauteurSortie. Distances relevées sur la géométrie de WorldBuilder.habitatReference
-- (STYLES_HABITAT, repère de l'habitat tourné vers le collecteur, -Z = avant) : bord avant de l'abri + longueur du
-- corps et de la queue d'un grand dragon. Les noms « forme » sont ceux de l'ancien décor (encore lus par WorldBuilder).
export type Habitat = {
	x: number,
	z: number,
	sol: number,
	forme: string,
	sortie: { hauteur: number, avant: number }?,
}
HabitatsVol.HabitatsBruts = {
	-- V312 (2026-12-19, test joueur) : nids ouverts en DOUBLE ARC derrière la piste, tous tournés vers le collecteur.
	-- Arc intérieur (rayon 25 autour de (0, 2,5)) : 1 et 2 au centre, bien visibles depuis l'apparition, puis 3 et 4.
	-- Arc extérieur (rayon 35, décalé de 15°) sur des rochers plus hauts : 5 à 8. 12,6 studs entre deux nids voisins :
	-- décollage vertical (sortie = nil) sans se gêner. Les nids fermés ne sont qu'une dalle scellée au ras du sol.
	{ x = -6.5, z = 26.6, sol = 1.6, forme = "NidRoche" },
	{ x = 6.5, z = 26.6, sol = 1.6, forme = "NidRacines" },
	{ x = -17.7, z = 20.2, sol = 1.6, forme = "NidRacines" },
	{ x = 17.7, z = 20.2, sol = 1.6, forme = "NidRoche" },
	{ x = -17.5, z = 32.8, sol = 3.4, forme = "NidRoche" },
	{ x = 17.5, z = 32.8, sol = 3.4, forme = "NidRacines" },
	{ x = -30.3, z = 20, sol = 3.4, forme = "NidRacines" },
	{ x = 30.3, z = 20, sol = 3.4, forme = "NidRoche" },
} :: { Habitat }

-- Bases compactes (2026-12-18) : HabitatsBruts = cotes de construction (WorldBuilder) ; le jeu (vols, dépôts, lézards)
-- lit Habitats, les mêmes habitats réduits du facteur de Config/EchelleBase (la base entière est réduite d'un bloc).
-- (dans Roblox : le module voisin ; dans les tests Lune, où « script » n'existe pas : le même fichier par son chemin)
local ECHELLE: number = if script ~= nil
	then require(script.Parent.EchelleBase) :: any
	else (require :: any)("./EchelleBase")
HabitatsVol.Habitats = {} :: { Habitat }
for _, h in HabitatsVol.HabitatsBruts do
	local s = h.sortie
	table.insert(HabitatsVol.Habitats, {
		x = h.x * ECHELLE,
		z = h.z * ECHELLE,
		sol = h.sol * ECHELLE,
		forme = h.forme,
		sortie = if s then { hauteur = s.hauteur, avant = s.avant * ECHELLE } else nil, -- hauteur : taille du dragon (non réduite)
	})
end

HabitatsVol.RayonLitBrut = 5 -- PROVISOIRE : rayon du lit d'un habitat (dragon compris), cotes de construction
HabitatsVol.RayonLit = HabitatsVol.RayonLitBrut * ECHELLE

-- Habitat i (au-delà de #Habitats, réutilise la liste : ne devrait pas arriver si MaxProductionSlots <= 8).
function HabitatsVol.habitat(i: number): Habitat
	local n = #HabitatsVol.Habitats
	return HabitatsVol.Habitats[((i - 1) % n) + 1]
end
function HabitatsVol.habitatBrut(i: number): Habitat
	local n = #HabitatsVol.HabitatsBruts
	return HabitatsVol.HabitatsBruts[((i - 1) % n) + 1]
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
