# PROGRESS.md — avancement réel (2026-12-11)

## 2026-12-28 — AUDIT AVANT LANCEMENT, LOTS 1 À 27 (place privée v493 ; rien publié)
- Toutes les interfaces refaites dans un seul style, « Nuit draconique » (`UI/CHARTE_INTERFACE.md`) : écran de jeu, fenêtres,
  annonces, scènes et panneaux de la base. Point de retour avant la refonte : lot 20, version 418 de la place.
- Interfaces relues par cinq relecteurs automatiques indépendants : 29 remarques, toutes traitées, puis vues en jeu (F370 à F395).
- Contrôle 3D fait le 24 décembre, Studio affiché une demi-heure : introduction, 12 biomes, poursuites, fenêtres et images par
  seconde (planches `27`). Huit relecteurs indépendants ont ensuite regardé les images : 96 remarques, corrigées au lot 23
  (F396 à F430).
- Vol, éclosion, fusion et interface rejoués ensuite avec Studio réduit, sur PC et téléphone simulé : trois défauts de plus,
  corrigés (F431 à F433).
- Deuxième séance, Studio affiché un quart d'heure : les corrections du lot 23 sont bonnes (planches `28a` à `28c`). Six
  relecteurs indépendants ont regardé les images ; ce qui restait est corrigé au lot 24 (F434 à F482) : lumière du premier œuf,
  or jaune citron, façade du Colisée, arbres et lanternes des bases, scène de Rebirth, socles du Roll, couloirs des lézards,
  biomes (planches `28d`, `28e`).
- Troisième séance, Studio affiché un quart d'heure : le lot 24 est bon (planches `29a` à `29d`). Ce que les images montraient
  encore est corrigé au lot 25 (F486 à F514) : têtes des gardiens détachées de leur cou, reflets jaunes qui viraient au saumon,
  décor de la base perdu après une expédition, enseigne de vente, scènes et fenêtres, douze biomes. Le code a été relu par quatre
  relecteurs indépendants, chaque défaut étant ensuite contre-vérifié. Mesuré en jeu Studio réduit, vu en images calculées
  (planches `29e` à `29h`) ; l'image reste à regarder dans Roblox.
- Lot 26, sans afficher Studio : sol fondu entre les biomes, textures des douze gardiens sans traits noirs, falaise du biome 2
  (F483 à F485, planches `30a` et `30b`). Même réserve : l'image reste à regarder dans Roblox.
- Lot 27 : Ventelot, Galopin des Brises et Bourdrake resculptés dans Blender, en proposition (planches `31a` à `31d`). Aucun modèle du
  jeu n'est remplacé : l'accord du propriétaire est attendu. En les animant, un défaut ancien est apparu : tous les dragons fermaient
  la gueule à l'envers. Corrigé dans le code et mesuré en jeu, Studio réduit (F516, planche `31e`).
- Images par seconde, Studio affiché, après le lot 24 : 60 (plafond) avec quatre bases complètes, dans les biomes, en poursuite
  et en duel ; 57,9 pendant la fusion (49,7 au départ). Éclosion : 60, mesurée après le lot 23.
- 521 fiches de défaut dans AUDIT_AVANT_LANCEMENT.md : 486 réglées, 35 restantes (aucun P0 ; 2 P1).
- Un P1 attend une décision du propriétaire (F56, dragons à facettes) ; l'autre est corrigé, son image reste à regarder (F487,
  cou des gardiens). Parmi les autres, 25 sont corrigés et restent à regarder, 2 petits restes ne sont pas
  corrigés (F505, portraits à renvoyer ; F515, reflets sur deux gardiens sombres).
- Quatre autres fiches attendent un choix du propriétaire (F62, F104, F253, F271) ; deux demandent un deuxième joueur (F133) ou
  une vraie manette (F72).
- Planches avant/après pour ChatGPT : `CAPTURES/AUDIT_AVANT_LANCEMENT/` (68 planches, un film et une notice).
- Reste à faire : un regard 3D sur les lots 25 à 27 (visite de cinq minutes prête), essai à quatre joueurs, vrais appareils,
  puis version publiée sans les dossiers d'essai (`ServerStorage.EssaisMCP` et archives).
- Conditions du lancement non remplies à ce jour : P1 à regarder, multijoueur, vrais appareils, avis de testeurs, images
  publicitaires.

## 2026-12-19 — V324 CORRECTIONS : INTRO COMPLÈTE JOUÉE AU CLAVIER (place privée v330 ; rien publié)
- Intro entière jouée sans déplacement automatique du jeu : œuf -> fuite -> couveuse -> éclosion -> monture -> 3 anneaux -> piste -> libre.
- Vérifiés en arrière-plan : Roll gratuit, sac rempli + tapis vert avant tout lézard, adoption, capture sans téléportation, reprise de l'œuf, migration.
- Défauts trouvés : dragon bloqué par une corne de l'entrée en vol ; monture = revenu 0 ; croix absente sur la fenêtre des cadeaux ;
  vol qui perd de l'altitude. Captures : `CAPTURES/v324/finale/`. V324 NON publiée (accord requis).

## 2026-12-19 — V324 SYNCHRONISÉE ET ESSAYÉE EN JEU AVEC UN PROFIL NEUF (place privée v328 ; rien publié)
check.sh TOUT EST VERT. Place privée synchronisée et sauvegardée (version 328 ; V323 conservée dans l'historique et le
tag `v323-essai-prive`). Fait depuis l'étape 1 : Fulguraile installé (variante exclusive du dragon `depart`, habitat,
monture et éclosion), entrée en crâne installée sur les 4 bases (nom gravé, variantes Renaissance 1/3/6, porte V312
en repli invisible), nid perché par biome (piton rocheux, accessible en vol, double tirage de rareté), délai de reprise
de l'œuf porté à 3,5 s, simulations du nouveau début (`SIMULATIONS_V324.md`). Le point 18 (panneaux PRODUCTION /
PROGRESSION) était déjà conforme depuis la V318.
Essai filmé (Studio affiché avec l'accord du propriétaire, profil `Essai_V324_c`) : départ à 0 pièce sans dragon ni
lézard → vol de l'œuf → fuite → couveuse → éclosion du Voltrave RARE (apparence Fulguraile) → monture sans selle →
3 anneaux → fin de l'introduction → cadeaux ouverts tout seuls (150 reçus, double réclamation refusée) → œuf du nid
perché pris à dos de dragon. 4 bases remplies : 55,3 images/s (V248 : 47,6). Vidéo `CAPTURES/v324/essai_v324_profil_neuf.mp4`,
planche `CAPTURES/v324/PLANCHE_V324_ESSAI.jpg`.
Points à vérifier : l'étape « piste » s'est validée pendant un vol scripté au-dessus de la base (piste_gain reçu en
vol ? à confirmer) ; crâne d'entrée d'aspect « bosselé » (un seul œil bien visible) ; invite « Améliorations » placée
dans l'entrée ; téléphone, tablette et console non testés (aucun appareil disponible) ; un essai à deux joueurs réels
n'a pas été fait.

## 2026-12-19 — V324 ÉTAPE 1 ÉCRITE ET TESTÉE EN LUNE (non synchronisée, non testée en jeu, rien publié)
check.sh TOUT EST VERT (nouvelles suites : introduction, cadeaux, capture ; transactions et permissions adaptées).
Fait : points 1 (logique + client), 3, 4, 5, 6 (plaques), 7, 8, 9, 10, 12, 14, 15, 16 (écrits). Modèles Blender 2 et 11
produits (rendus `CAPTURES/v324/blender/`), pas encore installés. Restent : installation Fulguraile (variante du
dragon `depart`) et du crâne d'entrée, nids hauts (13), regroupement des pupitres (18), simulations d'équilibrage du
nouveau départ (19), synchronisation dans la place privée, essai filmé avec profil neuf (accord d'écran requis).

## 2026-12-19 — V323 PUBLIÉE DANS L'EXPÉRIENCE PRIVÉE (jouable depuis Roblox, sans Studio)
Validée par ChatGPT sur captures. Publiée par Alt+P (Studio affiché ~1 min avec l'accord du propriétaire, puis réduit) ;
message de Studio : « a été publié sur Roblox ». Expérience 10783922406 toujours PRIVATE (lu par Open Cloud après
publication). Sauvegardes : historique des versions Roblox (V296 = version jouable précédente, V317, V323) + tag git
`v323-essai-prive`. Hors Studio, le jeu utilise la sauvegarde de l'expérience privée (P_<UserId>), séparée du jeu
principal ; ProfilVierge ne sert que dans Studio. En attente des retours du propriétaire après sa partie.

## 2026-12-19 — V319 VUE À L'IMAGE, PRÊTE À TESTER (place privée, version 323 ; V317 conservée ; rien publié)
Captures (Studio affiché avec l'accord du propriétaire, puis réduit) : `CAPTURES/v319/PLANCHE_V319.jpg`. De jour, la
première V319 restait trop pâle (mélange additif fondu dans le ciel) : bras et bord plus opaques (×0,55), couleurs
saturées, LightEmission 0,15, orbes plus grosses (1,35), traînées plus larges et plus longues (0,9 s au stade 0).
Lisible de jour comme de nuit à l'image. Panneaux sertis vus en jeu : bien intégrés, entrée dégagée.

### Synchronisation précédente (version 321)
Synchronisée (VortexStages, VortexFx, Pupitres). Essai court en jeu (Studio réduit) : aucune erreur, client 60 i/s,
tornade proche : 6 orbes à traînées au stade 0 (bases lointaines : version allégée), 2 avant-corps construits.
Profil d'essai du propriétaire : `ServerStorage.ProfilVierge = "Proprietaire_V319"` (départ débutant, aucune autre
sauvegarde lue ni écrite). Non vu à l'image : rendu de la tornade V319 et des avant-corps (Studio non affiché).

### V319 écrite
Disposition V318 validée (tornades derrière les bases conservées). Tornade plus lisible dès le stade 0 (bras et bord
plus opaques, plus d'éclat), orbes lumineuses dont les traînées dessinent des spirales dans l'entonnoir (6 au stade 0,
+2 par Renaissance, traînées plus longues et lumière plus forte à chaque palier). Panneaux sertis dans un avant-corps
crénelé du rempart (pilastres, appui, linteau, clé de voûte), entrée dégagée. Anciens bonus de vitesse conservés,
sans remboursement (décision du propriétaire). Équilibrage revérifié : médiane biome 8 à 30 h (min 8), biome 12 en
36,9 h ; piste au maximum : 18 + 16 = 34 studs/s sans œuf (gardien du biome 12 : 30,5).

## 2026-12-19 — V318 EN JEU (place privée synchronisée ; V317 = sauvegarde ; rien publié)
Vu en jeu avec un VRAI profil débutant (argent 0, 2 habitats, dragon de départ ; ni grant, ni ripen) : le dragon
décolle, franchit le rempart du fond, reste en vol stationnaire dans la queue de la tornade derrière la base, revient
au-dessus du collecteur (8,9 à 11 s), dépose, rentre à son habitat (vol de 14,5 s, un départ toutes les ~31 s).
Récolte manuelle au collecteur : sac 0 → 3 ; vente : sac 3 → 0, argent 260 → 280. Achat de vitesse refusé par le
serveur (« Force et vitesse s'entraînent gratuitement sur la Piste draconique… ») ; panneaux sans case Vitesse
(6 cases). Panneaux muraux de part et d'autre de la porte, entrée dégagée. Tornade construite derrière les 4 bases
(x = ±171,4). Client 60 i/s, serveur 60 Hz. Film `CAPTURES/v318/cycle_dragon_vortex_v318.mp4` (non versionné),
planches `CAPTURES/v318/PLANCHE_CYCLE_V318.jpg`, `PLANCHE_V318.jpg`.
Problème rencontré : l'outil de navigation automatique du personnage a figé Studio (relancé ; scripts conservés par
Team Create). Enregistrement : « aucune modification non enregistrée » (Team Create enregistre lui-même).
Limites : tornade peu visible de nuit et vue de très haut (stade 0, transparente) ; panneaux plus hauts que le
rempart ; essai à deux joueurs non fait.

### V318 écrite (tests verts)
Retours sur la V317 : (1) tornade déplacée DERRIÈRE chaque base, hors des remparts ; les dragons décollent, passent
au-dessus du rempart du fond, prennent leurs orbes dans la queue du vortex (vol stationnaire, battements), reviennent
avec les orbes visibles sous eux, les déposent au collecteur puis rentrent à leur habitat ; trajets variés d'un vol à
l'autre ; évolution du vortex selon les Renaissances conservée. (2) Panneaux d'amélioration plaqués contre le rempart
avant, de part et d'autre de la porte, sans pied : entrée dégagée ; achats directs inchangés. (3) Achat de vitesse
retiré (panneau, Forge, serveur) ; vitesse et force par la Piste draconique (entraînement et vrais œufs en aventure) ;
achats passés conservés comme plancher. Simulation sans achat : médiane biome 8 à 30 h (min 8), biome 12 en 36,9 h
(avant : 8, 41,6 h). Tests : `check.sh` TOUT EST VERT (trajectoires : 36 772 vérifications, dont franchissement du
mur du fond et collecte hors des remparts pour les 8 habitats).
Reste : synchronisation Studio, vrai profil débutant (récolte manuelle, vente), film du cycle d'un dragon, vue aérienne
en jeu, contrôle des 4 bases (demande l'autorisation d'afficher Studio).

## 2026-12-19 — V315 EN JEU (place privée, version 317 enregistrée ; V314 conservée dans l'historique ; rien publié)
Retours ChatGPT sur la V314 traités : tête de dragon et griffe sculptées sous Blender (porte, statues et entrée de l'arène),
collecteur draconique (griffes, cristaux, eau magique, 6 orbes en orbite), nids naturels (œufs visibles, lucioles et
particules d'incubation), sceaux naturels des habitats verrouillés, 2 premiers habitats mis en valeur (anneau doré,
fanions), statues de la piste qui masquaient les habitats 1-2 retirées, tutoriel replié en pastille.
Vu en jeu, 4 bases remplies (8 dragons, lézards au maximum, 3 œufs qui couvent) : client 60 i/s (pire image 21 ms),
serveur 59,6 Hz, 10 752 pièces dans workspace (839 à 927 par base), mémoire client 2,2 Go.
Corrigé à l'image : têtes sculptées couchées (pivot faussé par le PrimaryPart importé) → réinstallées debout.
Films : `CAPTURES/v316/visite_village_base_v316.mp4`, `cycle_production_v316.mp4` (30 s chacun, limite de l'outil) ;
planche `CAPTURES/v316/PLANCHE_V316.jpg`. 3e film `vente_eclosion_v316.mp4` : lézards qui vident le collecteur et vendent (argent 1,43 B → 1,44 B),
puis éclosion d'un œuf mûri (révélation « Commun », nouveau dragon). Non fait : essai à deux joueurs réels ; récolte
manuelle au sac non montrée (les lézards avaient déjà vidé le collecteur).

## 2026-12-19 — V312 SYNCHRONISÉE ET VUE EN JEU (place privée, version 314 enregistrée ; rien publié)
Profil d'essai neuf (argent 0, 2 habitats). Vu à l'image : base compacte identique ×4 (702 pièces chacune), porte avec
« Base de [joueur] » gravé, collecteur, vente, nids, habitats ouverts/scellés, lézard face au joueur avec plaque
réduite, classements autour de la fontaine, entrée de l'arène (nom gravé). Roll : refusé depuis la place, accepté
dans la base. FPS 4 bases : client 59,9 i/s, serveur 59,8 Hz. Corrigé après l'image : étiquette flottante du Colisée
retirée. Planche : `CAPTURES/2026-12-19_reorganisation/PLANCHE_V312_EN_JEU.jpg`.
Non fait : essai à deux joueurs réels (l'outil ne lance qu'un joueur ; couvert par le test `transactions`), vidéo.

## 2026-12-19 — V312 ÉCRITE (plan validé par le propriétaire et ChatGPT ; NON synchronisée dans Studio, rien publié)
Une seule base compacte pour les 4 bases (84 studs bruts, 67 en jeu ; avant 110/88) : porte draconique (têtes de dragon,
nom gravé, gemmes/arc/ailes selon les Renaissances), apparition entre les 2 grands panneaux (dans la base), collecteur
magique au centre + vente dorée collée + cour des lézards, piste dans la base, nids d'incubation (griffes, cristaux,
runes, temps gravé), socles du Roll le long du rempart, 8 habitats en double arc (2 ouverts, 6 dalles scellées).
Forge supprimée (plus construite). Lézards face au joueur, plaques réduites (nom, rareté, valeur). Aide : bulle
repliée + chemin lumineux actif par défaut. Roll : refusé hors de sa base (serveur). Classements autour de la
fontaine (centre exact du village), podiums et trophées ; entrée monumentale de l'arène + avenue pavée et éclairée.
Vues aériennes CALCULÉES (pas des captures) : `CAPTURES/2026-12-19_reorganisation/PLANCHE_V312_VUES_AERIENNES.jpg`.
Reste : synchroniser dans la place privée (Studio fermé), partie avec un profil neuf, essai à 2 joueurs, visite
filmée, planche avant/après réelle, FPS 4 bases.

## 2026-12-19 — RETOURS DU TEST JOUEUR (V311 = restauration ; rien publié)
Plan de réorganisation base + village proposé : `PLAN_REORGANISATION_V312.md` (en attente de validation).
Fait : piste draconique réservée au propriétaire (serveur) + test `permissions_bases`.

## 2026-12-19 — VÉRIFICATIONS STUDIO AFFICHÉ (place privée V311, profil d'essai `visuels2_…`, rien publié)
Captures et vidéos : `CAPTURES/2026-12-18_retours_v307/` (planche `PLANCHE_RECAP_V311.jpg`). Panneaux, autels, Roll à
5 socles, plaques d'infos lisibles, carte PC et téléphone, piste, montée/descente du dragon : vus à l'image.
Correctif : plaques d'infos `AlwaysOnTop = false` (avec `true` elles ne se dessinaient pas). FPS 4 bases : 44,8 i/s
(V307 : 41,8), serveur 43,5 Hz. **Version jouable privée : enregistrée (V311), PAS publiée** — l'outil ne sait
qu'enregistrer ; la publication de la place privée se fait par Fichier > Publier sur Roblox (propriétaire).

## 2026-12-18 nuit — RETOURS V307 (place privée V309, rien publié ; V307 = sauvegarde)
Panneaux à fonds colorés, autels médiévaux, lézards agrandis, carte du Roll en parchemin (probabilités dépliables),
piste pavée avec runes gravées et statues sur colonnes, ombres des petits décors coupées, profils d'essai isolés.
Vérifié par les données : poursuite réelle (XP), couloirs d'envol, HUD téléphone. **Captures après : à faire avec
Studio affiché (accord du propriétaire)** — la 3D n'est pas rendue quand Studio n'est pas à l'écran.

## 2026-12-18 nuit — CORRECTIONS GROUPÉES (place privée V307, rien publié ; V302 = restauration)
Roll en 3D sur 1 à 5 socles physiques (un lancement, tirages indépendants, prix affiché), chance indépendante,
2 grands panneaux physiques (Production, Progression), piste accélérée (niveau 30 en 31 min) avec XP d'aventure et
6 œufs distincts. Testé en jeu : achats, 5 socles, sauvegarde après reconnexion, perfs 4 bases. Reste à voir à
l'écran : panneaux d'infos des lézards (capture impossible). Détail : ROLL_SOCLES.md, PISTE_DRACONIQUE.md.

## 2026-12-18 — PISTE DRACONIQUE (place privée V302, rien publié)
Les deux stations (Force et vitesse) sont remplacées par une seule Piste draconique dans chaque base : course
automatique avec un œuf évolutif, un niveau = +1 Force et +0,1 vitesse, migration sans perte. Testée en jeu, capture
et vidéo réelles. Bases compactes et panneaux d'amélioration conservés. Détail : PISTE_DRACONIQUE.md.

## 2026-12-18 — ICÔNES V4 (place privée)
31 icônes cohérentes, 11 téléversées, branchées par clé (Arène, Incubation, Chance, Production, Compagnons, Détails,
Fusion, vitesses). Planches : `UI/icones_v4/export/`. Détail : `UI/icones_v4/LIRE_MOI.md`.

## 2026-12-18 — VERSION CANDIDATE V1 (tag v1-candidate, place privée v288)
Contrôle qualité groupé fait avec images : duel à 2 joueurs, déconnexion, récompenses, classement, téléphone, éclosions,
Renaissance, Colisée. Correctifs : HUD masqué en duel, écran Arène au téléphone, accents, plan de Renaissance.
Restent au propriétaire : vrais appareils / 4 joueurs, intégration puis publication. Détail : FINALISATION.md.

## 2026-12-18 — FINALISATION ACCÉLÉRÉE V1, livraison 2 (place privée v283)
Éclosions améliorées, Renaissance vérifiée de bout en bout (bug de caméra corrigé), pupitres dégagés, arène 1 contre 1
intégrée et testée à 1 joueur. Reste : contrôle qualité groupé avec images 3D et duel à 2 joueurs. Détail : FINALISATION.md.

## 2026-12-18 — PHASE DE FINALISATION OUVERTE (inventaire : FINALISATION.md)
Livraison 1 : cinématique de Renaissance et pupitres d'amélioration intégrés et essayés en jeu (place v276) ; images 3D
faites (planches dans CAPTURES/finalisation_2026-12-18, place v278). Suivant : éclosions plus spectaculaires (FINALISATION.md n° 3).

## État au 2026-12-18 — V256 testée en jeu (profil vierge)
Dragon de départ v2 en jeu : apparence, animations, caresse, monture, décollage et vol OK ; boucle complète
(orbes → œuf sauvage → poursuite → éclosion) OK. Les trois défauts vus (ailes, bulle au téléphone, œuf de la révélation) sont corrigés et
vérifiés (v271) ; « Monter ! » fonctionne. Bulle au téléphone : plus aucun chevauchement (vérifié, place v273).
Arc VFX / Brushtool : en attente de la permission `studio.plugin:apis` (action du propriétaire). Détail : TESTS.md.

**2026-12-17 (nuit, fin) — V256 « VALIDATION CONDITIONNELLE ET SUITE » ÉCRITE HORS STUDIO (non testée en jeu).**
Priorités 2 à 4 du propriétaire : dragon de départ v2 (Blender, `blender/dragon_depart_v2/`, branché mais inerte tant que le
modèle n'est pas téléversé), monture rapide du dragon de départ (harnais d'apprenti gratuit, non sauvegardé), sensations de
vol et caméra, prise d'œuf / poursuite / éclosion / entraînement plus expressives, cadres allégés, Accueil/Sauvage
harmonisés, 2 icônes de vitesse, structures flottantes corrigées (îles du village retirées par interrupteur). Tests Lune
verts. Priorité 1 (partie filmée de 10-15 min, téléphone, FPS au premier plan) : en attente de l'accord du propriétaire.

**2026-12-17 (nuit, suite) — V253 SYNCHRONISÉE DANS STUDIO ET ESSAYÉE (place privée, version 261).** Les 35 fichiers
du lot sont dans Studio, tailles identiques à GitHub ; aucune erreur de script au démarrage. Icônes V3 : 23 icônes + 6 cases
téléversées, ids dans IconesV3 (dépôt et Studio) ; les 28 icônes du HUD sont en V3. Nouveau profil (essai_v253_a) : apparition
au point (0,3,-22) de la base 1, regard et caméra tournés vers Brindeflamme posé dans l'habitat 1. Base 1 : 896 pièces
(1 484 avant). Vortex : 34 Beam, 6 émetteurs, 0 interface pour les 4 (598 Beam, 21 émetteurs, 26 interfaces en V248).
Images/s avec 4 bases remplies : 60,0 (plafond de Studio ; 41,1 en V248), p95 18 ms ; DOUTE : Studio a été réduit pendant
la séance (le propriétaire utilisait son PC), donc une partie des mesures a pu être prise fenêtre réduite. NON FAIT (séance
interrompue par respect du propriétaire) : partie réelle de 10 min, vidéos, captures rapprochées, réglages réduits, aperçu
téléphone. ProfilVierge remis à nil.

**2026-12-17 (nuit) — V253 CORRECTIONS GROUPÉES ÉCRITES, NON TESTÉES EN JEU.** check.sh TOUT EST VERT (115 105 assertions).
Première expérience (apparition (0,3,-22) dégagée face au dragon posé automatiquement, accueil 5,5 s, caresse → 1er revenu
simulé 0:22), baptême de l'air 45 s (village + bases, ramassage d'œuf refusé), animations vivantes (sortie horizontale des
abris, pattes repliées, respiration, tête, queue, sons calés, LOD lézards/dragons), vortex refait (≤ 60 Beam pour 4 bases au
lieu de 598, 4 niveaux de détail), base de référence 1 485 → 898 pièces (habitats dégagés, test basereference), icônes V3
branchées avec repli (ids à téléverser). Studio fermé : synchronisation et vérification en jeu à faire (accord requis).

**2026-12-17 (soir, séance au premier plan avec accord) — V248 VUE EN JEU.** Preuves : CAPTURES/cq_v248_2026-12-17/
(LIRE_MOI.md). 41 images/s avec 4 bases remplies (décor des bases +17, vortex V248 +12 avec 598 Beam, lézards +11,
dragons +10). Vidéo rapprochée du cycle d'un dragon faite. DÉFAUTS : nouveau joueur qui apparaît dans l'échoppe, invite
« Poser » invisible, vortex en segments plats, décollage sous la voûte de l'habitat 5, pattes figées en vol. Vrai nouveau
joueur : 1er revenu à 1:31. Rien corrigé dans ce lot : attendre l'avis du propriétaire.

**2026-12-17 (soir) — V248 SYNCHRONISÉE ET ESSAYÉE CÔTÉ SERVEUR (place privée).** Les 12 fichiers du lot V248 sont
dans Studio, identiques à GitHub. Constaté en jeu : base 1 construite avec l'architecture de référence (1 484 pièces,
12 lumières, 8 habitats, enseigne gravée « Base de … »), aucune erreur de script. **Migration réelle 21 -> 8 : CONFORME**
(DataStore réel, clé d'essai, 30 dragons conservés, 8 posés, 13 rangés, remboursement 1 460 539 une seule fois ; 2e chargement
sans nouvelle migration). Serveur à 60 Hz ; zone sauvage = 145 lumières et 60 particules sur 253 lumières au total (suspect
n° 1 pour les 47,6 images/s, À CONFIRMER côté client). Nouveau joueur passif : 0 pièce en 3 min, dragon non posé tant que le
joueur n'agit pas. RESTE (demande le premier plan de Studio, autorisation à demander) : images/s client, partie réelle de
10 min, vidéo rapprochée du cycle d'un dragon, captures de la base de référence et du vortex.

**2026-12-18 — CONTRÔLE QUALITÉ V248 (ÉCRIT, NON TESTÉ EN JEU).** Base de référence (base 1 seulement, réglage
BaseReference PROVISOIRE) : remparts de grès, donjon, échoppe, forge, 8 habitats naturels et médiévaux, végétation, chemins,
signalétique gravée ; 1 492 pièces, 12 lumières. Vortex à profondeur (3 couches, gorge sombre, runes). Éclat des dragons placés
atténué. Animations désynchronisées, dépôts étalés sur 3 étages. Décor du biome 1 masqué vu du village (Monde9Lod, biomes intacts).
Outils Studio : preparerMigration / verifierMigration / journalNouveauJoueur / mesurePerf. Prix du 2e lézard 1 000 -> 500 (PROVISOIRE).
Dragon de départ « Braise malicieuse » v1 (6 538 triangles, PROPOSITION, non installé) : blender/dragon_depart_v1/.

**2026-12-18 — BASES COMPACTES TESTÉES EN JEU (place privée, version 248).** 12 fichiers synchronisés (identiques à
GitHub), sauvegarde d'essai ProfilVierge (remise à nil). Constaté : 8 habitats par base (2 ouverts au départ, fermés
visibles ensuite), vols publiés par le serveur, orbes qui s'accumulent, dépôts au collecteur, écran Améliorations
« Dragons producteurs 6/6 · 8 · Maximum », 47,6 images/s avec 4 bases pleines. Corrigé en jeu : queue de la tornade qui
traversait la cour (point QueueVortex), dragons superposés au dépôt (EcartStationnaire 8). Captures : CAPTURES/bases_compactes_2026-12-18.
NON testé en jeu : migration d'une vraie sauvegarde à 21 emplacements (tests Lune seulement), tutoriel, téléphone.

**2026-12-18 — BASES COMPACTES (21 → 8 emplacements) : ÉCRIT, VÉRIFIÉ PAR TESTS, NON TESTÉ EN JEU.** Abandon des 21
emplacements validé par le propriétaire. Code : 8 habitats variés au plus (2 gratuits), production en vols groupés (même
taux), vol naturel côté client, nouvelle économie (+100 % par Renaissance, R1 = 4 emplacements, R2 = 6, puis 8), migration
des sauvegardes v3 sans perte de dragon (remboursement des emplacements retirés). check.sh TOUT EST VERT (39 825 assertions).
Visuels : `CONCEPTS/bases_v4` (3 concepts × 2/4/6/8, vues joueur, échelle). Reste : test jouable dans la place privée.

**2026-12-17 (nuit) — INTERFACES V3, BASES V3, PREMIER DRAGON : PROPOSITIONS VISUELLES À COMPARER.** DA des icônes V2
validée par ChatGPT. Livrés (rien n'est intégré au jeu) : 23 icônes V3 + test de lisibilité (`UI/icones_v3`), kit de
cadres/boutons/fenêtres 9-slice (`UI/cadres_v3`), maquettes HUD PC, téléphone et menu (`UI/maquettes_hud_v3`) ; 3 concepts
de base × 4/6/8 emplacements (`CONCEPTS/bases_v3`) ; 3 variantes du dragon de départ Brindeflamme + expressions + 5
animations (`CONCEPTS/dragon_depart`). Penpot toujours en attente de connexion. Biomes inchangés.

**2026-12-17 (soir) — PENPOT INSTALLÉ, REFONTE DES ICÔNES LANCÉE EN ESSAI.** Chaîne Penpot + HTML/CSS + SVG + Blender
validée par le propriétaire et ChatGPT. Penpot MCP installé (connexion du compte à faire). Icônes V1 sauvegardées
(`ARCHIVES/icones_v1_2026-12-17`, tag `icones-v1-sauvegarde`). Série d'essai de 4 icônes V2 draconiques (`UI/icones_v2`),
non intégrée au jeu, à valider. Biomes inchangés.

**2026-12-17 (suite) — ENVIRONNEMENT SANS ABONNEMENT (aucun code du jeu modifié).** Installation Figma/SFXMint validée par
le propriétaire et ChatGPT. Alternatives à Figma étudiées (`OUTILS_DESIGN_ALTERNATIVES.md`) ; chaîne SVG/HTML → PNG testée.
Sons : charte (`SONS/CHARTE_SONORE.md`), sélection triée (52 sons retenus, 43 écartés), page d'écoute locale ; page SFXMint
reportée (limite gratuite atteinte). Accès de ChatGPT par `POUR_CHATGPT/`. Rien n'est validé ; biomes et DA inchangés (GDD V3).

**2026-12-17 — OUTILS FIGMA ET SFXMINT INSTALLÉS (aucun code du jeu modifié).** Plugin Figma installé, connexion du
compte en attente du propriétaire ; SFXMint installé et testé (recherche OK, téléchargement bloqué sans clé gratuite).
Sélection sonore candidate en 15 catégories : `SFXMINT_BIBLIOTHEQUE.md`. Mode d'emploi permanent : `OUTILS_EXTERNES.md`.
Refonte artistique NON lancée (attend validation).

**2026-12-17 — SÉANCE FILMÉE (Studio au premier plan, accord).** Captures réelles de la zone des bases (après),
station et séance de Force, vol en monture, vol d'œuf et fuite avec gardienne en vol : `SUIVI_VISUEL/2026-12-17_corrections_reel`.
Pas de capture réelle « avant » (n'existait pas). Capture en l'air par la gardienne non filmée. Non validé.

**2026-12-17 (nuit) — CORRECTIONS PRIORITAIRES INTÉGRÉES ET ESSAYÉES EN JEU (place v242, sans image).** Force du
personnage (4 stations gratuites, cadence vérifiée), village compact, 30 murs invisibles, récupération des chutes
(3 cas vérifiés), vrai vol en monture (décollage, montée, élan, atterrissage vérifiés), gardiens volants (décollage
et capture en l'air vérifiés après un correctif). Restent : captures avant/après et vidéos réelles (Studio au premier
plan = accord du propriétaire), vrais appareils, réglage manuel `PlayerScriptsUseInputActionSystem`, décisions
listées dans `CORRECTIONS_PRIORITAIRES.md`. Non validé.

**2026-12-16 (nuit) — CORRECTIONS PRIORITAIRES DU PROPRIÉTAIRE EN COURS.** Inscrites au cahier des charges
(`GAME_DESIGN.md` §0, suivi `CORRECTIONS_PRIORITAIRES.md`) : entraînement de Force du personnage (gratuit, illimité,
devant chaque base), village et bases compacts (biomes inchangés), défauts de la carte + récupération des chutes,
vrai vol en monture, poursuites aériennes (dépendances : `VOL_ET_POURSUITES_AERIENNES.md`). Relevé de la carte fait
dans Studio (0 trou, bords fermés mais vide au-delà, éléments décalés listés). Trois agents au travail. Non validé.

**2026-12-16 (nuit) — PHASE 3, GRANDE LIVRAISON EN COURS (place v233).** 69 gestes des familles Wyverne, Hydre,
Serpentin, Amphiptère et Raie branchés (chargement vérifié en jeu) ; préparation Rebirth/vortex livrée (décisions à
valider dans `PREPARATION/REBIRTH_VORTEX/README.md`). Dragons v4 (93, yeux, cornes, écailles,
raretés hautes) installés ; profils de mouvement par famille ; contour des gardiens ; planches des 12 familles, des
raretés et des 8 mutations (`SUIVI_VISUEL/2026-12-16_phase3_grande_livraison`, rendus Blender) ; vitrine en jeu prête
pour la séance au premier plan. Agents en cours : lézards v8, maquette 3D du Colisée (arène v2). Non validé.

**2026-12-16 (nuit) — PHASE 3 LOT 3 (place v230).** Virages en vol (dragons et montures), 5 sons originaux de
dragons sur les gestes, plan de 20 prises automatiques ; observations ChatGPT archivées ; plan des lots 4 à 8.

**2026-12-16 (soir) — COLLABORATION VISUELLE + PHASE 3 LOT 2 (place v228).** `CAPTURES/VISITE_COMPLETE` (interfaces
réelles, parties 3D à filmer quand Studio pourra passer au premier plan — refusé ce soir), `SUIVI_VISUEL/`, `INDEX_VISUEL.md`.
Famille Quadrupède : 22 animations, salut au propriétaire, caresse (F), testés en jeu par le journal des animations.

**2026-12-16 (fin d'après-midi) — PHASE 3 COMMENCÉE : FAMILLE PROTOTYPE « QUADRUPÈDE » (place v223).** 11 animations
nouvelles (18 au total), comportement au perchoir (gestes, sommeil la nuit), collecte et dépôt de l'orbe, testés en jeu
et filmés. Reste pour la famille prototype : ~7 animations (caresse, réaction au propriétaire, rugissement par espèce,
virage, chute, pattes posées par IK), puis validation avant les 11 autres familles, les lézards et les effets.
ProfilVierge remis à nil, F4 active. Rien de publié.

**2026-12-16 (après-midi) — PASSE GROUPÉE TESTÉE EN JEU (place privée v220, Studio au premier plan).** Studio et Git
resynchronisés ; filtres 781 → 82 ms ; montures entières ; compagnons affectés et conservés ; thème Royaume sur tous
les menus ; six sons vérifiés (démarrage 0,33 s → < 0,08 s) ; Forge filmée avec son ; téléphone, tablette, console
simulés. Limites listées dans TESTS.md. Ensuite : phase 3.

**2026-12-16 — VALIDATION CONDITIONNELLE DU CQ V3, DERNIÈRE PASSE GROUPÉE EN COURS.** Consigne :
`VALIDATION_CQ_V3_INSTRUCTIONS.md`. Fait dans le dépôt (check vert) : pic de 781 ms des filtres (destruction étalée,
2 000 écouteurs supprimés), cadrage des montures (portrait entier). **Écrit, non testé en jeu** : Studio est ouvert sans
la place ; l'ouvrir et filmer exige l'accord de l'utilisateur (premier plan). Économie : F4 conservée ; d'après le
simulateur, 12e biome atteint en médiane vers 10 h de jeu (p10 : 25 h), jugé ambitieux mais accessible, rien changé.
Manquent pour avancer : la vidéo de référence graphique et le brief « Astume » (introuvables sur le PC et dans le
dépôt). Phase 3 : autorisée après cette passe.

**2026-12-15 (fin de soirée) — CQ V3 « FINALISATION DES INTERFACES ROYAUME » TRAITÉ (place privée v213), EN ATTENTE
DE VALIDATION.** Rubans réexportés (coupure causée par la réduction des images > 1 024 px), titres centrés, icônes de
vitesse joueur/lézards distinctes, notifications et bulle d'aide en parchemin, effets de la Forge (étincelles,
ancienne → nouvelle valeur). Antre testée à 500, 1 000 et 2 000 dragons (sauvegarde 227 Ko, reconnexion < 0,9 s,
image lente : trop d'instances par image, corrigé). Sélecteur F4/C réversible (C limité à la place privée, F4
active) ; seul le prix de la Force est branché, le reste de C n'existe que dans le simulateur. Profil débutant sans
injection : ≈ 40 pièces/min, conforme au simulateur. Restent : tout ce qui exige Studio au premier plan (monde visible,
vraies résolutions, FPS, vidéos avec son). Rapport : `CAPTURES/phase2_cq_v3/CQ_V3_RAPPORT.md`. Rien de publié.

**2026-12-15 (soir) — CQ INTÉGRATION V2 TRAITÉ (place privée v202), EN ATTENTE DE VALIDATION.**
115 ressources des maquettes dans le jeu, Antre à la demande (défilement 221 → 84 ms), « Équiper les meilleurs »
testé sur 4 critères + favori + compagnon, Forge ×1/×5/×10/Max testée, 6 sons d'interface originaux. Restent : ruban
non centré, résolutions réelles et images par seconde avec le monde visible (Studio au premier plan requis),
avertissement 203785492. Rapport : `CAPTURES/phase2_integration/CQ_INTEGRATION_V2_RAPPORT.md`. Rien de publié.

**2026-12-15 (fin de nuit) — INTÉGRATION PHASE 2 TESTÉE DANS STUDIO (place privée v193), NON VALIDÉE.**
HUD, Antre (202 dragons, « Équiper les meilleurs ») et Forge (×10, Max, coût confirmé) fonctionnent sur un profil
d'essai ; 5 défauts trouvés et corrigés (titre des fenêtres absent, jour/nuit vide, pastille monture, colonne gauche en
tablette, message). Restent : portrait « Chargement », formulations, images par seconde et vidéo non mesurables (Studio
en arrière-plan). Détail : `CAPTURES/phase2_integration/INTEGRATION_PHASE2.md` §4. Rien de publié, phase 3 non commencée.

**2026-12-15 (nuit) — INTÉGRATION PHASE 2 « ROYAUME DRACONIQUE » COMMENCÉE (direction validée 8,2/10).**
Consigne : `PHASE2_INTEGRATION_INSTRUCTIONS.md` ; état détaillé : `CAPTURES/phase2_integration/INTEGRATION_PHASE2.md`.
Dans le DÉPÔT (commit 04f89b3, check vert) : composants Royaume réutilisables ; HUD, Antre des dragons (« Équiper les
meilleurs », favoris, recherche, tri, détails sur téléphone) et Forge (×10, coût total confirmé). **Écrit, non testé en
jeu** : Studio fermé, place privée toujours en v186 sans ces changements. Économie : mesures séparées (temps sans
Renaissance / sans progrès significatif) et étoiles de maîtrise variées : `CAPTURES/phase2_preparation/economie/ECONOMIE_PHASE2.md` (avant les 12 biomes, jusqu’à ~5 h sans Renaissance aux Renaissances 8 à 11, à cause de la condition « 2 dragons du biome »).
17 maquettes complémentaires livrées (`maquettes_v2/complementaires/`). Rien de publié, aucun prix fixé, phase 3 non commencée.

**2026-12-15 (soir) — CQ GRAPHIQUE PHASE 2 : MAQUETTES V2 « ROYAUME DRACONIQUE » LIVRÉES, EN ATTENTE DE VALIDATION
(utilisateur + ChatGPT).** Consigne : `CAPTURES/phase2_preparation/CQ_GRAPHIQUE_MAQUETTES_V2_INSTRUCTIONS.md`.
13 images (HUD, inventaire, boutique, améliorations, Rebirth en PC + téléphone ; planche de 36 icônes + 12 emblèmes ;
charte ; 5 structures physiques en concepts 2D), `PRESENTATION_V2.md`, `ANIMATIONS_ET_SONS.md` dans
`CAPTURES/phase2_preparation/maquettes_v2/`. Contrôle automatique : 0 texte coupé, 0 élément hors cadre. Rien
d'intégré, rien de publié, aucun prix. Économie : correction du faux « défaut du simulateur » (voir ci-dessous) ;
avance du profil occasionnel étudiée (`economie/COMPARAISON_CAMPAGNE2.md` §7). Report SubscribeAsync dans la place
v186 : toujours en attente (Studio fermé).

**2026-12-15, 14 h — Campagne 2 terminée (3 200 parties, Studio fermé) : CAPTURES/phase2_preparation/economie/
COMPARAISON_CAMPAGNE2.md. V1+V2+V3 + bonus Rebirth réduits (C) = meilleur compromis (stade 12 à 25 h : ~92 %) ;
niveaux de dragons sans effet sur le rythme ; occasionnel désormais TROP rapide. Aucun prix fixé.
[Corrigé le soir : l'« imprécision du simulateur » annoncée n'existait pas — libellé trompeur, voir le §7 et l'en-tête
de COMPARAISON_CAMPAGNE2.md ; la cause « gains hors ligne » a aussi été démentie par la simulation.]**

**2026-12-15 — Studio vérifié (accord donné) : la place privée est en v186, code identique au dépôt (les reports
n'étaient pas perdus : Team Create). 18/18 tests réels. Restauration du .rbxl v181 testée sur une copie : contenu
complet, mais démarrage bloqué en fichier local (SubscribeAsync) — correction proposée. Deuxième campagne de
simulations en pause (128 paquets, 7 faits), à reprendre Studio fermé.**

**2026-12-14 (nuit) — VALIDATION CONDITIONNELLE PHASE 1 : PRÉPARATION DE LA PHASE 2 (aucune intégration graphique).**
Consigne : `PHASE2_PREPARATION_INSTRUCTIONS.md`. Fait : 3 directions artistiques en maquettes (24 écrans + planches,
`CAPTURES/phase2_preparation/maquettes/`, comparaison `PROPOSITIONS_DIRECTIONS.md`) ; liste des interfaces v2 ;
aide de progression alignée sur l'indicateur de risque (code + test) ; 18 tests réels (nuit avec œuf, capture à pied,
monture) ; variantes économiques V1–V7 dans le simulateur (campagne en cours / résultats : `economie/`) ; ressources
3D complètes copiées dans le dépôt privé. **Studio s'est fermé (manque de mémoire) : les reports dans la place sont
perdus, la place reste en v181** (le code est dans le dépôt). En attente : sélection d'une direction + validation.

**2026-12-14 (soir) — CONTRÔLE QUALITÉ FINAL PHASE 1 TRAITÉ, EN ATTENTE DE VALIDATION (utilisateur + ChatGPT).
Phase 2 interdite.** Rapport : `CAPTURES/refonte_v2_phase1_final/RAPPORT_FINAL.md`. Règle « porte ×1,2 » APPLIQUÉE
(place privée) ; indicateur Accessible / Risqué / Très difficile ; filet de mobilité ; assistance sans tutoriel
obligatoire (ordre Roll → adoption → amélioration, rien par-dessus un menu) ; orbes sans arrondi ; alerte « Lézards
débordés » ; simulateur M7 (collections, fusions, maîtrise) 100 graines × 4 profils ; études dragons, inventaire 200,
Rebirth définitif ; liste des interfaces de la phase 2. Place privée v181. Sauvegarde .rbxl v181 faite (PC + Google Drive).

**2026-12-14 (17 h) — Capture longue du CQ phase 1 faite** (accord donné) : 17 min 25 s d'une vraie session de début
de jeu, profil neuf, aucune commande d'administration. Constats : `CAPTURES/refonte_v2_phase1_cq/capture_longue/CONSTATS_CAPTURE_LONGUE.md`.
Aucun code modifié. Toujours en attente de validation ; phase 2 interdite.

**2026-12-14 (nuit) — CONTRÔLE QUALITÉ PHASE 1 TRAITÉ, EN ATTENTE DE VALIDATION (utilisateur + ChatGPT). Phase 2 interdite.**
Rapport : `CAPTURES/refonte_v2_phase1_cq/RAPPORT_CQ_PHASE1.md`. 516 poursuites réelles (règle « porte ×1,2 » toujours
NON appliquée) ; roche du biome 6 déplacée ; ×0,975 expliqué (explorateur) ; économie diagnostiquée et 6 modèles simulés
(M0 100 graines × 4 profils, autres 50 × 3) ; proposition Rebirth « 1 stade = 1 biome » ; assistance corrigée (monture,
conseil ignoré, téléphone, grimoire complet, textes courts) ; sécurité 7/7 réelle. Aucune valeur d'équilibrage changée.
Place privée v172. Capture longue NON faite (accord requis).

**2026-12-14 — REFONTE V2 : PHASE 1 TERMINÉE, EN ATTENTE DE VALIDATION (utilisateur + ChatGPT). Phase 2 interdite.**
Rapport : `CAPTURES/refonte_v2_phase1/RAPPORT_PHASE1.md`. Défaut des poursuites reproduit DANS Roblox et variantes
rejouées (porte ×1,2 / dégressif / endurance : le joueur neuf ne ramène plus un œuf du biome 10). Simulateur unifié :
6 configurations × 3 profils × 15 joueurs, 11 points. Recommandation « porte ×1,2 », coût des Renaissances inchangé :
NON appliquée (`OutsideRule = "actuelle"`). Assistance contextuelle non bloquante (TutorialService supprimé), testée en
jeu. Sauvegarde schéma 2 et contrôle des déplacements testés en jeu. Place v168. 6 vidéos filmées (Studio au premier plan, accord donné). Animations : phase 3.


**2026-12-14 — REFONTE GLOBALE V2 : PHASE 0 (audit) FAITE, EN ATTENTE D'AUTORISATION. Aucune modification du jeu.**
Consigne : `REFONTE_V2_INSTRUCTIONS.md`. Audit, problèmes, dépendances, plan : `AUDIT_REFONTE_V2.md`. Point de
restauration : tag Git `refonte-v2-point-de-restauration` (6e61818) + place privée v157. Phase 1 interdite avant
l'accord de l'utilisateur et de ChatGPT.


**2026-12-13 (CQ V10, lot 2, partie hors écran) — Corrections ciblées biomes 4-9 (eau du marais, chemins du volcan et
du cristal, roches variées, Céleste sans pierres orange, flèches du palais), exports reproductibles (crc32), analyse F4
par stratégie à temps de jeu égal (aucun prix changé), mémoire mesurée en arrière-plan, `203785492` identifié (son d'un
autre créateur, hors projet). Erreur du lot 1 corrigée : le palais ×1,3 n'était pas appliqué. Place v139. NON fait :
toutes les preuves à l'image (accord Studio demandé). Rapport : CAPTURES/cq_v10_lot2/. Biomes 10-12 interdits.**

**2026-12-13 (CQ V10, lot 1) — Studio en ARRIÈRE-PLAN. Tutoriel : premier Roll garanti Commun (250 pièces, une
fois par profil), textes du Roll et de l'adoption réécrits, barre « il te manque X pièces », flèches au sol retirées à
la fin. Biomes 1-9 : sol de chemin propre à chaque biome, relief creusé sous l'eau (marais, −2,2) et la lave (−1,6),
glace en verre à facettes, nuages d'orage déplacés (cause des « dalles sombres » du volcan), socles et câbles des
sources électriques, arches cristal variées, vert céleste adouci, palais ×1,3. Sons égalisés à −21 LUFS, 3 extraits
à écouter. F4 simulée sur 100 graines. Place version 138, commit 89c6679. NON vérifié à l'image : tout le décor
(accord Studio demandé). Biomes 10-12 : pas commencés (attendent la vérification des biomes 1-9).**

**2026-12-13 (CQ V9) — Séance Studio au premier plan (13 h 44-14 h 10, autorisée) : vues des biomes 4-9, FPS des
9 biomes × 4 profils et test de charge (84 dragons : 60 FPS, serveur 58,8 Hz), 6 vidéos, tutoriel complet avec un
VRAI profil débutant (16/16, reprise après déconnexion OK). Corrections : aurore, eau, lave, fissures, palais,
colonnes, blocs prototypes ; ambiances sonores des 9 biomes (approuvées, non écoutées) ; test « biome 8 » jugé sur
la médiane de 8 graines (passe). Place version 135. Restes : CQ_V9_RAPPORT.md §11. Phase 9 non validée ; attente
du CQ V10.**

**2026-12-13 (CQ V8) — Biomes 4-6 corrigés, biomes 7-9 construits et posés dans la place privée (version 132,
commit 4f9d31b puis documentation). Vérifié en jeu, Studio en ARRIÈRE-PLAN : 9 biomes appliqués, 0 maillage manquant,
eau du marais en verre, aurore en 4 voiles animés, lave en néon, braises flottantes supprimées, brume et particules
actives. NON vérifié à l'image : rendu réel des biomes 4-9 dans Studio, jour/nuit, gros plans des gardiens, vidéos,
FPS sans flou (Studio doit être affiché : accord demandé). Test « biome 8 » : toujours ouvert. Phase 9 non validée.**


**2026-12-13 (suite) — Studio affiché avec accord : FPS mesurés (60 FPS plafond sur ce PC, avec et sans niveaux de
détail ; triangles −25 à −40 %), biomes 4-6 vus à l'image et capturés, aurore du biome 5 corrigée. Place version 131.**

**2026-12-13 — CQ V7, lot « optimisation + biomes 4-6 » : niveaux de détail du décor écrits et vérifiés en jeu
(étiquettes, tri par distance, mode de mesure) ; biomes 1-6 posés dans la place privée (version 130). Triangles
envoyés au rendu, calculés sur les données : 140-300 k selon le profil au lieu de 476 k. FPS réels NON mesurés
(Studio en arrière-plan : 15 images/s plafonnées, rien n'est dessiné ; l'afficher demande votre accord). Biomes 4-6 :
NON vus à l'image. Test « biome 8 » : analysé, correction proposée, rien d'appliqué. Phase 9 non validée.**

**2026-12-12 (nuit, CQ V4) — Entraînement de vol et lézards explorateurs INTÉGRÉS dans la place privée (valeurs
PROVISOIRES), profils graphiques à 4 niveaux, variantes F simulées (rien d'appliqué à l'équilibrage).** Place privée
version 118. Testé en jeu : séance payée, vol, palier gagné (+0,25 stud/s), interruption sans perte, rôle explorateur
exclusif, emplacement acheté, niveau, bonus de vitesse, suivi à 25 studs/s. Non vérifié à l'image : rendu 3D de la
station et de l'écran des lézards (Studio réduit en fin de séance). FPS réels non mesurables sans Studio au premier plan.

**2026-12-12 (nuit, suite) — Gardiens V5.1 VALIDÉS PROVISOIREMENT. G6/G8 V5.2 ; taille uniforme par biome (1,3 → 1,9, PROPOSITION) testée par mesures (0 contact décor, pattes au sol) ; profilage 4 bases (vortex et lumières = premiers postes) et optimisations client ; 7 propositions d'équilibrage simulées (rien appliqué). FPS après optimisation NON mesurés (Studio non affiché). Studio fermé avant l'enregistrement : G6/G8 V5.2 et scripts à réinstaller dans la place privée. Ensuite : monde définitif (lots suivants du plan). Phase 9 non validée.**

**2026-12-12 (fin de soirée) — Lot 3, CQ gardiens V3 : 12 gardiens V5.1 sculptés installés (place privée version 109), V5.0 et V4 archivés ; 48 captures, planche, avant/après, vidéos d'animations, d'Omega, de poursuite à 3 voleurs et d'une vraie capture ; sons originaux. En attente de la présentation à l'utilisateur. Taille (VisualScale 1,3) PROVISOIRE, téléphone non testé. Phase 9 non validée.**

**2026-12-12 (nuit) — Lot 3, gardiens V4 : 12 gardiens réinstallés (couleurs corrigées, tête et gueule articulées), 8 animations filmées pour les 12, poursuite à 3 voleurs et capture vérifiées en jeu. Place privée version 101, commit a873246. Restent : équilibrage +8 %/+1,8 (provisoire) en jeu, Admin (34 commandes, distribution de test), monde, saisons/Noël/Chute Céleste, performances. Phase 9 non validée.**

**2026-12-12 (soir) — PHASE 9 : INTÉGRATION EN COURS DANS LA PLACE PRIVÉE (lots 1, 2 et 3 en partie ; rien n'est
publié ; phase 10 interdite).** Place privée enregistrée en version 96, sauvegardes d'essai seulement (clé ESSAI_admin1).
- Lots 1-2 (Ultimate Admin) : serveur, panneau PC et téléphone, 34 commandes déclarées, testées en jeu (ADMIN_TESTS).
  Commandes prévues pour un lot suivant clairement signalées : `evenement.chute` et `evenement.programmer` (lot 5),
  `saison.activer` (lot 4) ; elles sont refusées par le serveur et affichées « Prévue · lot N ».
- Lot 3 : 12 gardiens exclusifs V2 dans le jeu (modèles propres, texture cuite, lueurs Neon, ailes articulées) ;
  8 animations procédurales (sommeil, éveil, rugissement, poursuite, capture, abandon, retour, déplacement) ; vérifiés
  en jeu par mesures (battement mesuré 0,83 rad, déplacement réel) ; `spawn.gardien` branché (démonstration).
  Biomes 2, 4, 10, 11 éclaircis (palettes + exposition locale avec fondu ; mesuré : +0,45 EV au biome 11).
- NON vérifié visuellement : rendu 3D des gardiens et des biomes (Studio est réduit, les captures 3D demandent l'accord
  de l'utilisateur pour afficher la fenêtre). Reste du lot 3 : nids propres, structures emblématiques, transitions.
- Équilibrage de vitesse : balayage 5/8/10/12/15 % et 4 progressions des gardiens (SPEED_SYSTEM §4 bis) ;
  recommandation provisoire non appliquée (gardiens +1,8/biome, poids +8 %/biome), en attente de validation.

**2026-12-12 — PHASE 9 V2 : MAQUETTES REFAITES APRÈS LE CONTRÔLE QUALITÉ, EN ATTENTE DE VALIDATION (rien n'est intégré,
rien n'est publié, phase 10 interdite).** Rendus haute résolution : `REFERENCES/maquettes_phase9/v2/` (admin, biomes,
emblemes, transitions, village, rebirth, gardiens, nids, entrainement, chute, jeu, noel, carte, optimisation,
comparaisons, planches). Détails : CHANGELOG.md ; propositions chiffrées : DECISIONS.md (fin), LIZARD_PROGRESSION.md, OPTIMIZATION.md.

**2026-12-12 — PHASE 9, MAQUETTES PRÊTES, EN ATTENTE DE VALIDATION (rien n'est intégré au jeu, rien n'est publié).**
Carte : 55 rendus Blender (`REFERENCES/maquettes_phase9/carte/`) : 12 biomes, 11 transitions, carte vue du ciel et en
perspective, village, 4 bases, évolution selon le Rebirth (R0, R3, R7, R11), nids, 6 repaires de gardiens, entraînement de
vitesse, lézards explorateurs, zones d'événements, Chute Céleste, version Noël (village, carte, bases, 3 biomes).
Ultimate Admin Control : 20 écrans PC + 7 téléphone (`REFERENCES/maquettes_phase9/admin/`). Planches annotées :
`REFERENCES/maquettes_phase9/planches/` (15). Sources : `blender/scripts/monde9/`, `tools/maquettes_admin/`, `tools/planches_phase9.py`.
Gardiens : modèles de dragons existants en remplacement provisoire. Phase 10 interdite avant validation.

**2026-12-11 (fin de nuit) — PHASE 8 VALIDÉE AVEC RÉSERVES par l'utilisateur. Dernières corrections faites (CHANGELOG).
Extension majeure décidée : plan dans PLAN_DEVELOPPEMENT.md, étape suivante = maquettes de la carte et de l'Admin Panel
(à valider avant intégration). Phase 9 non commencée ; phase 10 après validation de la phase 9. Rien n'est publié.**
TESTS RESTANTS (non réalisables avec mes outils, à faire par l'utilisateur ou plus tard) :
- vrais téléphones et tablettes (tactile réel, joystick, saut) ;
- manette réelle (A, B, X, Y, L1, R1, sélection des boutons) : les outils de Studio ne l'émulent pas ;
- multijoueur réel (4 joueurs, deux voleurs dans le même biome) ;
- Rebirth n° 2 et suivants en jeu réel (texte « Rebirth n° » vérifié dans le code seulement) ;
- flash de la fusion après adoucissement : non refilmé ; flèche du Roll pendant le tutoriel : corrigée, non revue en jeu.

**2026-12-11 (nuit) — PHASE 8 INTÉGRÉE ET TESTÉE EN JEU, EN ATTENTE DE VALIDATION. Rapport : RAPPORT_PHASE8.md.**
15 images envoyées, place privée version 85 (non publiée). 17 interfaces, 93 + 60 cartes, tutoriel complet deux fois
(13 min 33 s avec l'ancien ordre, 6 min 28 s avec le nouvel ordre PROVISOIRE), éclosions, fusions, notifications, réglages,
anciennes fonctions : vérifiés. Téléphone et tablette en format forcé : lisibles. Manette et vrais appareils : NON testés.
60 images/s. Phase 9 interdite. Rien n'est publié.

**2026-12-11 (soir) — PHASE 8 : direction « Grand Ciel » VALIDÉE ; interfaces et tutoriel écrits dans le code, types et tests
hors jeu au vert. RESTE : envoyer les 15 images (`blender/interface/`), mettre à jour la place privée 106636963352161, tester
chaque bouton et le tutoriel entier en jeu, filmer. Rien n'est publié ; phase 9 interdite.**

**2026-12-11 (fin d'après-midi) — PHASE 7 VALIDÉE AVEC RÉSERVES par l'utilisateur (fonctionnel et artistique
provisoire). PHASE 8 AUTORISÉE : interfaces et tutoriel. Portraits validés provisoirement. Étape en cours : 2e direction « Grand Ciel »
(17 écrans, cartes de collection, 16 étapes du tutoriel), EN ATTENTE DE VALIDATION ; rien n'est intégré au jeu. Phase 9 interdite avant validation. Rien n'est publié.**
Maquettes : `REFERENCES/maquettes_phase8/`, sources `tools/maquettes/`, règles dans UI_DESIGN.md.
Marketing (en parallèle, ne bloque rien) : stratégie et outils prêts dans `MARKETING/` ; production après validation des
interfaces de la phase 8 ; voix maison FR/EN proposée, à valider à l'écoute ; plateau de tournage non testé en jeu.
Phase 8, préparé sans intégration : logique du tutoriel testée hors du jeu (`Logic/Tutorial`) ; 153 portraits de créatures rendus (93 dragons, 60 lézards).
Corrections demandées avant la phase 8 (détail TESTS.md) :
- fait et testé : un gardien par voleur dans le même biome ; bases accessibles à pied ; transactions, déconnexions et
  sauvegardes simulées ; trajet complet à pied base → biome 12 → base ;
- fait, pas encore vu à l'écran : bilan de production avant/après dans le menu Fusion ; arche et bannières écartées ;
- **RESTE À PROUVER dans Studio** (planté par manque de mémoire à 16:01) : retour depuis le biome 12 avec l'œuf ET le
  gardien aux trousses ; déconnexion réelle pendant un transport et pendant une fusion ;
- plus tard : relancer les simulations économiques quand les autres fonctions seront finies.

**2026-12-11 (après-midi) — 2e série de corrections de la phase 7 faite, EN ATTENTE DE VALIDATION. Phase 8 NON
commencée. Rien n'est publié ; jeu principal non modifié.** Détail : CHANGELOG, TESTS « 2e série » et
« Démonstrations filmées » (5 vidéos remises). Rebirth : 1er à 25 000 au lieu de 15 000 (ECONOMY.md).
Reste ouvert : 2e essai Tripo (compte non connecté, solde illisible, 0 crédit dépensé) ; deux voleurs du même biome
poursuivis l'un après l'autre ; appareils réels et multijoueur non testés ; saut Rebirth R3 jusqu'à ×2,97 selon la
graine ; au repos les grandes ailes cachent un peu le cavalier.

**2026-12-11 — Tripo + Blender installés, test comparatif n° 1 réalisé (TRIPO_BLENDER_PIPELINE.md §8), décision de
l'utilisateur attendue.** Modèle de test non intégré au jeu ; droits commerciaux de l'offre gratuite non confirmés.

**2026-12-11 — PHASE 7 RÉALISÉE, EN ATTENTE DE VALIDATION (phase 6 validée le 2026-12-10). Phase 8 NON commencée.
Rien n'est publié.** 93 dragons et 60 lézards ont chacun leur modèle ; mutations, fioles, fusions, Index, montures, selles et
compagnons sont en jeu ; sauvegarde vérifiée sur le vrai DataStore de l'expérience privée (TESTS.md « Phase 7 »).
**Non validé / reste ouvert** :
- performances avec 4 bases pleines : pas de mesure fiable (PC saturé par d'autres programmes), à refaire ;
- téléphone, tablette et console RÉELS non testés (seulement la taille d'écran) ; manette non testée ;
- les nouveaux modèles sont installés dans la place de test privée, PAS dans la place principale ;
- jusqu'à 10 gardiens en poursuite à partir du biome 12 ; marche économique entre les Rebirth 2 et 3 ;
- sources des fioles de mutation (boutique, cadeaux, événements) : phases suivantes ;
- CORRIGÉ (2026-12-11) : la fenêtre « BON RETOUR ! » restait au-dessus du menu ouvert avec E (l'invite marchait, le menu
  était caché dessous) ; icônes Monture, Fusion et cadenas ; testé en jeu, place privée version 51 ;
- CORRIGÉ (2026-12-11) : lézards à 4 400 triangles (médiane, cible 4 500 ; max 5 500), textures et os inchangés ;
- Tripo, 2e essai : référence Blender prête (`blender/comparatif_tripo/reference/`), génération NON lancée : solde
  illisible tant que le compte n'est pas connecté dans le navigateur intégré.

**2026-12-10 — CQ phase 6, dernières corrections (CHANGELOG 0.6.2) : plancher ×1,15, 1er Rebirth 15 000, vrai
DataStore testé (11 points ✅, expérience privée séparée). Phase 7 NON commencée. Jeu principal non publié ni
modifié.** CAHIER_DES_CHARGES_ORIGINAL.md : structure des 37 sections +
§12, 13, 14, 31, 36, 37 reçus, comparaison faite. Reste ouvert : correction §16 (gardien/retour à la base), bonus de
l'Index, message « chargement… » pendant l'attente du verrou, valeurs économiques non définitives.

**2026-12-10 — CQ phase 6 : corrections faites et testées (CHANGELOG 0.6.1, TESTS.md « CQ phase 6 », ECONOMY.md,
GAME_DESIGN.md reconstitué). Phase 6 approuvée provisoirement, en attente de validation définitive. Phase 7 NON
commencée. Rien n'est publié.** Reste ouvert : test sur le VRAI DataStore (accès API Studio à activer avec l'accord de
l'utilisateur), valeurs économiques non définitives, bonus de l'Index non défini (GAME_DESIGN.md).

**2026-12-10 — Phase 6 (progression, améliorations, Rebirth) : réalisée et testée (CHANGELOG 0.6.0, TESTS.md,
ECONOMY.md, vidéo REFERENCES/tests_studio_phase6/).**

## Liste des finitions obligatoires pour la version finale (ne bloquent pas le développement)
Du CQ V5 (texte de l'utilisateur, 2026-12-10) :
1. Créer de véritables nids d'œufs adaptés aux biomes, au lieu de simples plateformes rondes.
2. Enrichir les décors des biomes.
3. Améliorer les montagnes et les transitions.
4. Enrichir le décor des cinématiques d'éclosion.
5. Ajouter des effets élémentaires plus personnalisés.
6. Créer de véritables cartes de dragons et de lézards dans les menus.
7. Améliorer progressivement les portraits, les icônes et les statistiques.
8. Terminer les neuf biomes restants.

Du CQ phase 7 (texte de l'utilisateur, 2026-12-11) :
- Réduire la saturation de certaines mutations.
- Améliorer les effets du dragon Radioactif.
- Éviter que les ailes cachent le cavalier.
- Améliorer les transitions entre montures.
- Éviter le chevauchement des compagnons et de leurs étiquettes.
- Améliorer le cadrage de la fusion.
- Retravailler les nids et les incubateurs.
- Espacer visuellement les dragons producteurs.
- Identifier l'erreur de ressource 203785492 (« Asset type does not match requested type », 6 fois au lancement ;
  identifiant absent de notre code, origine inconnue).
- Tester les vrais appareils et quatre véritables joueurs.
- Réduire les ralentissements et les pics de temps d'image.
- Intégrer les assets validés dans la place principale de manière sécurisée avant publication.

Du brief (§16) — **CORRIGÉ et testé le 2026-12-10 (début de phase 7, TESTS.md)** :
- le gardien poursuit jusqu'à l'entrée du village (aujourd'hui : abandon à 160 studs du nid) ;
- le joueur rapporte l'œuf jusqu'à sa base pour l'incuber (aujourd'hui : posé automatiquement à l'entrée du village).
Correspondance complète brief ↔ phases : `CAHIER_DES_CHARGES_ORIGINAL.md`.
9. ~~Terminer les familles de dragons encore provisoires.~~ Fait en phase 7 (en attente de validation).
10. Implémenter les futurs classements mondiaux, régionaux et entre amis.
11. Vérifier les performances sur de véritables appareils.
12. Corriger les éventuels ralentissements du streaming.

Du CQ phase 6 (2026-12-10), pour la phase interface :
13. Vraies **cartes de dragons** : portrait ou aperçu 3D, nom, rareté, taille, mutation, niveau, production, force,
    vitesse, boutons d'amélioration (les améliorations individuelles actuelles sont conservées).

**CQ V5 : VALIDÉ AVEC RÉSERVES (2026-12-10).** Validés : direction des dragons, lézards (morphologie, animations,
circulation), orbes, vortex, 8 familles × 5 tailles d'œufs, éclosion, gardiens, biomes linéaires, biomes 1-3,
évolution des bases par Rebirth, village, direction de l'interface.
Finitions obligatoires pour la version finale (ne bloquent pas le développement) : nids adaptés à chaque biome,
décors de biomes plus riches, montagnes et transitions, décor d'éclosion plus riche, effets élémentaires plus
personnalisés, vraies cartes de dragons et lézards dans les menus (portraits, icônes, statistiques), 9 biomes
restants, familles de dragons provisoires, classements mondiaux/régionaux/amis, performances sur vrais appareils,
ralentissements de streaming.

**2026-12-10 — Contrôle qualité V5 : les 12 points sont traités et filmés dans Studio (CHANGELOG 0.5.4, TESTS.md,
vidéos REFERENCES/tests_studio_cq_v5/). En attente de validation. Phase 6 NON commencée. Rien n'est publié.**
Restent : biomes 4-12 en décor prototype (après validation des biomes 1-3), performances téléphone/console réelles
non mesurées, classements mondiaux, régionaux et entre amis seulement prévus (GAME_DESIGN.md).

**2026-12-10 — Contrôle qualité V4 : toutes les corrections demandées sont faites et vérifiées dans Studio
(CHANGELOG 0.5.3, TESTS.md, vidéos REFERENCES/tests_studio_2026-12-10/). En attente de validation. Phase 6 NON commencée.**
Restent hors périmètre V4 : 9 familles de dragons sans modèle (primitives, non demandées), console et tactile réels
non testés, poursuite du gardien non refilmée.


**Validation utilisateur (protocole CLAUDE.md) : aucune phase validée à ce jour.**
Étape « Intégration des maquettes » : **NON VALIDÉE** (contrôle qualité du 2026-12-09).
Nouvelle direction artistique v2 reçue le 2026-12-09 (REFERENCES/DIRECTION_ARTISTIQUE_V2.md) ; 5 vidéos reçues et
analysées (REFERENCES/videos_v2/ANALYSE.md). **Étape « Dragons de référence v2 + éclosion » présentée, NON VALIDÉE** :
3 dragons facettés (rendus Blender, FBX), aperçu vidéo d'éclosion, cinématique Roblox **testée en Studio le 2026-12-09
(4 paliers sans erreur, défauts visuels corrigés, à re-vérifier)**. Mise à jour du 2026-12-09 (session locale) :
parcours réel d'un nouveau joueur ✅ testé sans triche jusqu'à la vraie éclosion, aux améliorations et au panneau
Rebirth ; profils téléphone/tablette/console testés au simulateur et corrigés ; performances serveur OK, client à
remesurer (rendu Studio bloqué). **2026-12-10 : import DÉBLOQUÉ et fait** (blender/ASSET_IDS.md) — 3 dragons v2, 3 lézards quadrupèdes et 14 décors
texturés affichés en jeu (testé en Play Solo, TESTS.md) ; 9 archétypes de dragon encore en primitives, icônes (19/20)
à envoyer, animations non conservées par l'import. Ancien état : Import des modèles Blender toujours BLOQUÉ (permission Open Cloud `asset:read`/
`asset:write` non accordée dans Studio) : les dragons restent en formes provisoires. Détails : TESTS.md.
Étape précédente : corrections du contrôle qualité (connexion locale, premier dragon, premier lézard, vortex par Rebirth,
base de qualité représentative, icônes) — présentée le 2026-12-09, en attente de validation. Phase 6 NON commencée.

Légende : ✅ fait et testé · 🟡 écrit + vérifié statiquement, non testé en jeu · ⬜ non commencé

| Phase | Contenu | État |
|---|---|---|
| 1 | Environnement | ✅ Rojo 7.6.1, Lune 0.10.4, StyLua 2.1, luau-lsp 1.53 + types Roblox, Blender 5.3.1 (bpy) — dans la session cloud. ❌ Roblox Studio et Blender du PC : non joignables (voir « Blocages ») |
| 2 | Documentation + architecture | ✅ 20 fichiers mémoire, catalogues générés et validés |
| 3 | Base complète prototype | 🟡 4 bases, 21 perchoirs, vortex, entonnoir, collecte, vente, incubateurs, Roll, panneau |
| 4 | Dragon / orbe / sac / lézard / vente | 🟡 boucle complète écrite |
| 5 | Biome, œuf, gardien, retour, incubation | 🟡 12 biomes linéaires, 36 nids, 12 gardiens, incubation nuit ×2 |
| 6 | Progression, améliorations, Rebirth | ✅ **VALIDÉE (2026-12-10)** — testé en Studio : 8 améliorations, améliorations individuelles des dragons, Rebirth (coût + emplacements), simulation ; en attente de validation ; ⬜ montures, selles (phase 7) |
| 7 | Catalogue, Roll, mutations, fusions, montures | 🟡 réalisée et testée dans Studio (2026-12-11), **en attente de validation** ; performances à remesurer |
| 8 | Interfaces, tutoriel | 🟡 HUD maquettes 03/04 multi-appareils + 8 menus (dont Dragons, Paramètres) ; ⬜ tutoriel guidé |
| 9 | 12 biomes et 4 bases définitifs | ⬜ (géométrie prototype seulement) |
| 10 | Classements, récompenses, passe, boutique | ⬜ (panneaux physiques posés, XP comptée) |
| 11 | Sons, animations, effets | ⬜ (animations procédurales seulement) |
| 12 | Sauvegarde, sécurité, hors ligne | 🟡 vrai DataStore testé (expérience privée séparée : sauvegarde, reconnexion, hors ligne, 2 serveurs réels, erreurs, crash) ; ⬜ message d'attente du verrou, reçus d'achat |
| 13-15 | Optimisation, tests, version finale | ⬜ |

Assets Blender (candidats, à valider) : dragon Brindeflamme 14 000 tris + 5 animations, lézard transporteur ~7 000 tris
+ 5 animations, 14 modèles de décor, 16 icônes, aperçu des 12 stades du vortex. **Aucun n'est encore importé dans
Roblox** (upload = compte de l'utilisateur) : en jeu, le prototype en primitives reste affiché tant que l'import n'est pas fait.

Assets v2 (`blender/dragons_v2/`, candidats) : Braisillon 5 618 tris + néons 2 580, Orageante 4 818 + 2 932,
Astreon 6 692 + 6 812 ; 5 animations chacun (Repos, Vol/Nage, Plane, Rugissement, Presentation) ; 3 vidéos d'éclosion.
Non importés dans Roblox.

## Blocages
1. Roblox Studio : la session tourne dans un conteneur Linux cloud. Le dossier « claude roblox » du PC « micky » est
   listé mais non servi aux sessions cloud (application Claude à mettre à jour ou exécution de commandes non autorisée).
2. Références visuelles : 6 maquettes reçues le 2026-12-09 (REFERENCES/maquettes), analysées dans ANALYSE_MAQUETTES.md.
3. Upload des maillages et publication : nécessitent le compte Roblox de l'utilisateur. Au 2026-12-09 23h, l'outil
   Open Cloud de Studio répond encore « Scope 'asset:read' has not been granted » : à accorder dans Studio →
   Assistant → Settings → MCP Permissions (asset:read + asset:write, et dossier `blender/` approuvé).

## Prochaine étape
1. Reprise locale (REPRISE_LOCALE.md) : Claude Code sur le PC + MCP Roblox Studio + Rojo + MCP Blender.
2. Import des FBX/icônes (BLENDER_ASSETS.md) puis plan de test Studio (TESTS.md, 14 points, chaîne d'orbe filmée).
3. Après validation explicite seulement : phase 6.

## Fidélité aux maquettes (dernier contrôle : 2026-12-09, `tools/preview/apercu.sh` → REFERENCES/apercus/)
| Élément | État |
|---|---|
| HUD PC/mobile (03/04) | Disposition reproduite ; 16 icônes originales rendues (affichées dès l'import de leurs ids, emoji sinon) ; emojis en milieu de phrase dans les menus encore présents ; pas de rendu possible sans Studio |
| Village (02) | Place pavée gris-violet, statue de dragon dorée + cristal, cerisiers, lanternes, bannières, îles flottantes, arche « ZONES SAUVAGES » |
| Base (06) | Kit Blender + scène complète rendue (`blender/base/`) ; en jeu : primitives jusqu'à l'import. Relief Terrain + éclairage ajoutés (non vus dans Studio) |
| Vortex | Tornade à 12 stades par Rebirth (aperçu Blender) ; rendu Roblox `VortexFx` non vu dans Studio |
| Dragons (01/06) | Premier dragon Blender de qualité (candidat) ; les 92 autres espèces restent à produire après validation |
| Lézards chibis (06) | Premier lézard Blender (candidat) |
| Bâtiments-menus, portails (02) | Écartés volontairement (cahier des charges) |

## CQ V6 (2026-12-13) — en cours
- Lot 1 (F4) : vérifications et simulations faites (`ECONOMIE_F4_ANALYSE.md`) ; essais réels dans Studio NON faits
  (affichage de Studio non autorisé). Test « biome 8 » en échec sous F4 (écart connu, décision demandée).
- Lot 2 (carte) : biomes 1-3 des maquettes V2 **intégrés et vus en jeu** (place privée, Studio affiché avec accord).
  Modèles téléversés (Open Cloud, gratuit) : 124944798463842 / 98539706212970 / 80330081354501. Import Roblox : axe X
  inversé et sol du relief tourné vers le bas, corrigés par `blender/scripts/monde9/miroir_fbx_roblox.py`.
  Ancien Terrain du biome effacé, ancien titre flottant des portes masqué. Captures avant/après prises.
  Reste visible : l'ancienne porte jaune « ZONES SAUVAGES » du village (hors biome). Biomes 4-12 : ancien décor.
- Lot 1, essais réels (2026-12-13, Studio) : vitesse des gardiens = 14 + 1,5 × (biome − 1) mesurée dans les 12 biomes
  (écart max +0,31) ; ralentissement des 5 tailles mesuré avec le vrai ramassage (Force 0 : Petit ×0,975, Moyen
  ×0,928, Demi-grand ×0,826, Grand ×0,689, Gros ×0,519 = formule F4 × 0,975, demi-bonus d'explorateur avec œuf) ;
  déconnexion en portant : œuf rendu au nid après 10 s, 36/36 nids pleins ; 5 bruitages entendus (déclenchés) en jeu.
  **Défaut corrigé** : respiration du gardien recréée ~28 fois/s au retour (vitesse client non lissée, `GuardianFx`).
  Tests réalisés par voleurs de test et par l'avatar de test, PAS par de vrais joueurs.
- Performances : avant (ancien décor) 60,0 FPS médian ; après : mesures instables (61 / 57 / 48 FPS) selon la charge
  du PC. Comparaison alternée dans la même session (TESTS.md) : avec décor V2 51,4 / 42,5 / 48,6, sans 50,8 / 46,9 FPS
  médians : écart (~3 %) inférieur au bruit ; triangles ×2,3 (577 k contre 247 k). Objectifs 60 FPS PC / 30 mobile NON
  vérifiés (PC chargé, aucun essai mobile). Place privée enregistrée : version 127. `GameConfig.Monde9.Biomes = {1,2,3}`.

## CQ V10 final — séance Studio du 2026-12-13 (en cours)
- 63 vues filmées dans Roblox (jour 54 + nuit 9, biomes 1 à 9) : `CAPTURES/cq_v10_final/biomes/{jour,nuit}/`, planches
  `planche_63_vues_1-5.jpg` et `_6-9.jpg`. Vidéos sources compressées dans `CAPTURES/cq_v10_final/videos/`.
- Défauts vus à l'image : vues aériennes des biomes 6, 8 et 9 bouchées (caméra dans le relief du biome voisin, réglage de
  prise de vue et non défaut du jeu) ; gardiens des biomes 8 et 9 cachés par des géodes et un nuage du décor.
- Correctif `Monde9.luau` : un grand décor (≥ 10 studs de haut) placé entre le chemin et un nid ou la place du gardien
  n'est plus posé (sol, chemin, eau, lave, nids, falaises et palais toujours posés). Nombre retiré dans l'attribut
  `DecorRetire` du dossier Monde9 : 5/0/2/2/6/4/4/2/7 pour les biomes 1 à 9. Place v145, empreinte 1129004308.
  **Non revérifié à l'image** : Studio a été réduit pendant la reprise des vues des gardiens (images grises, écartées).
- Distances réelles mesurées par PathfindingService (base 1 → nids) : 381/483/537 studs au biome 1, +259 studs par biome.
- Simulateur F4 (`tests/progression_sim.luau`, modèle v10) : la réussite d'un vol ne vient plus d'une courbe arbitraire,
  mais d'une poursuite calculée avec les règles du jeu (réveil 1,4 s, distance de capture 4, vitesse du gardien hors
  biome plafonnée à 0,9 × vitesse du joueur sans œuf), la géométrie mesurée des 3 nids et ±14 % d'imprécision.
  Relance des 100 graines × 11 profils en cours. Aucun prix ni valeur économique modifié.

### Suite de la séance du 2026-12-13 (place v146)
- Gardiens des 9 biomes refilmés après le correctif Monde9 : tous visibles depuis le chemin (`CAPTURES/cq_v10_final/gardiens/`). **Vérifié dans Roblox.**
- Traversée filmée biomes 1 → 2 : 522 studs en 29 s, vitesse réelle 18,0 pour 18 (aucun blocage sur le chemin).
- Correctif `GuardianFx.luau` : le bandeau de présentation du gardien passait par-dessus une fenêtre ouverte (retour hors ligne) ; il attend désormais sa fermeture (20 s au plus) ou est sauté. Vérifié : plus de superposition dans la traversée refilmée.
- 6 vols réels chronométrés au biome 1 (`mesures/chronometrages_studio.csv`) : 2 à 3 captures sur 5 essais valables. Cause de l'écart avec le simulateur : la capture se mesure depuis la boîte du corps du gardien (portée réelle ≈ 4 + demi-longueur du corps = 18 studs au biome 1), et non depuis son centre. Simulateur corrigé avec cette règle, 100 graines relancées.
- Le robot de test se bloque parfois dans le village (pathfinding, rayon 2) : ses temps d'aller ne servent pas au calibrage ; seule la vitesse sur chemin droit (18,0) est retenue.
- Audio : `rbxassetid://203785492` échoue en Studio (« Asset type does not match requested type », 6 fois au lancement). Non modifié, en attente de la confirmation de son origine.

### F4 final (2026-12-13, 21 h 35) — résultat à corriger
11 profils × 100 graines : biome 12 dès 10 h de jeu pour presque tous les profils ; le profil SANS force ni vitesse vole
au biome 12 (accès officiel 4). Cause calculée : gardien hors biome plafonné à 0,9 × vitesse du joueur SANS œuf
(EggService.luau:919) + nid lointain (152 studs). Non vérifié dans Roblox ; aucune valeur modifiée ; décision demandée.
Rapport : CAPTURES/cq_v10_final/RAPPORT_FINAL.md.

### Fin de la séance du 2026-12-13 (places v152 à v154, commits 0db1f00 et b232955)
- Tutoriel, 5 profils neufs sans commande admin (`CAPTURES/cq_v10_final/tutoriel/tutoriel_5_profils.csv`) : A 16/16 ;
  B ordre inattendu ; C « Passer » puis reprise ; D « Plus tard » ; E déconnexion et capture. **3 défauts trouvés et
  corrigés, puis retestés dans Roblox** : étapes de position bloquées en pause ; étape 10 impossible sans œuf ;
  saut 8 → 10 alors que l'œuf volé était encore exposé.
- Animations en jeu (`CAPTURES/cq_v10_final/animations/`) : dragons de base, lézards, poursuite et portage, monture et
  compagnon. Aucun bond de position à l'écran (mesuré image par image).
- Charge (83 dragons, 40 lézards, 4 bases, 12 gardiens) : 60 FPS médians en Faible, Moyen et Élevé ; Ultra 50 entre
  les bases ; serveur 59,5 Hz pendant une poursuite. Un seul vrai client (bases 2 à 4 remplies visuellement).
- Audio : 9 ambiances chargées et en fondu, 9 bruitages chargés, réglages indépendants et conservés. `203785492`
  absent de la place (origine extérieure), non modifié.
- F4 : relance finale des 11 profils × 100 graines en cours.

- 2026-12-18 : version candidate définitive préparée en arrière-plan (tag `v1-candidate-def`, place privée v292) ; intégration et accès testeurs : INTEGRATION_ET_TESTEURS.md. Reste : captures HUD (Studio affiché), vrais appareils, intégration et publication sur accord.
- 2026-12-18 : validation finale V1 en jeu faite (partie complète profil neuf, interfaces, téléphone simulé, perfs) ; tag `v1-candidate-finale`, place v294. Reste : vrais appareils, 4 joueurs, intégration et publication sur accord.
- 2026-12-18 : V294 validée par le propriétaire comme candidate aux essais joueurs. Guide ACCES_JOUEURS_ET_TESTEURS.md (testeurs anticipés Roblox, mode Essai, rien de public). Caresse : enquête en cours (Studio fermé).
- 2026-12-18 : caresse corrigée et vérifiée (V296), place privée publiée en mode Essai (toujours PRIVATE). À faire par le propriétaire : taille de serveur 4, inviter les testeurs, essai téléphone réel et à 4.
- 2026-12-18 soir : bases compactes, panneaux physiques d'amélioration, entraînements automatiques — écrits, testés en jeu sans affichage ; captures et vidéo à faire (Studio affiché).
- 2026-12-18 soir : corrections vérifiées à l'écran (clic, touche E, vidéo) ; place privée V301 enregistrée, non publiée ; validation du propriétaire attendue.
