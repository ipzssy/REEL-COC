# AUDIT AVANT LANCEMENT

Contrôle qualité avant lancement. Chaque défaut a une fiche ; l'état est mis à jour à chaque lot.

Quatre niveaux de preuve, jamais confondus : **programmé** (écrit), **synchronisé** (dans la place privée), **testé
automatiquement** (bancs hors ligne), **vu en jeu** (regardé ou mesuré dans une vraie partie, profil d'essai isolé).

Deux limites à connaître. Depuis le 22 décembre, la plupart des essais ont été faits avec la fenêtre de Studio réduite :
l'interface et les mesures y sont réelles, mais la 3D n'est pas affichée. Le 24 décembre, trois séances Studio affiché (une
demi-heure, puis deux fois un quart d'heure) ont permis de juger la 3D et les images par seconde, corrections du lot 24
comprises. Ce qui a été repris ensuite (lots 25 à 27) n'a été vu qu'en image calculée ou mesuré en jeu : l'image reste « à
regarder ». Téléphones, tablettes et télé sont **simulés** par Studio, jamais de vrais appareils.

Captures : `CAPTURES/AUDIT_AVANT_LANCEMENT/` (« planche 10 » = fichiers `10…`). Le jeu n'est pas publié ; la sauvegarde
personnelle n'est jamais utilisée.

## Où on en est

| Gravité | Total | Réglés | Restants |
|---|---|---|---|
| P0 (perte de données, faille majeure ou jeu bloqué) | 1 | 1 | 0 |
| P1 (problème important de jeu, de progression ou de performance) | 49 | 47 | 2 |
| P2 (défaut secondaire visuel, ergonomique ou fonctionnel) | 227 | 213 | 14 |
| P3 (finition, facultatif) | 244 | 225 | 19 |

« Réglé » = vu en jeu, ou prouvé par un test automatique quand le défaut ne se voit pas à l'écran.

## Conditions du lancement

| Condition | Remplie | Où on en est |
|---|---|---|
| Aucun défaut P0 ou P1 ouvert | NON | F56, F487 |
| Introduction jouable en entier | OUI | Jouée du début à la fin, au clavier puis au doigt sur téléphone simulé ; revue le 24 décembre devant le vrai décor, jusqu'au deuxième anneau |
| Boucle principale vérifiée | OUI | Vol d'un œuf, éclosion, production, récolte, vente, lézards, fusion et Rebirth faits dans de vraies parties |
| Sauvegardes fiables | OUI | Vraie déconnexion puis retour, verrous et pannes testés automatiquement |
| Multijoueur vérifié | NON | Un duel à deux joueurs essayé le 18 décembre, avant l'audit ; quatre vrais joueurs jamais essayés |
| Performances acceptables | EN PARTIE | 60 images par seconde (plafond) avec quatre bases complètes, dans les biomes, en poursuite et en duel, sur PC, après le lot 24 ; 57,9 pendant la fusion ; éclosion à remesurer ; vrais téléphones non mesurés |
| Essais sur de vrais appareils | NON | Téléphones, tablettes et télé seulement simulés ; aucune vraie manette |
| Retours de plusieurs testeurs | NON | Seul le propriétaire a joué |
| Images publicitaires fidèles au jeu | NON | À refaire avec l'interface et le décor actuels |

## Défauts restants

| Id | Gravité | Défaut | État |
|---|---|---|---|
| F56 | P1 | 91 dragons sur 93 restent à facettes, à côté de deux dragons sculptés | ACCORD REQUIS |
| F487 | P1 | Tête des douze gardiens détachée d'un cou creux quand ils rugissent | programmé · synchronisé |
| F62 | P2 | Famille « Raie » plate et peu lisible | ACCORD REQUIS |
| F72 | P2 | Manette : Y fait descendre du dragon au lieu de décoller | programmé · synchronisé |
| F414 | P2 | Cascades en escalier de blocs bleus | programmé · synchronisé |
| F437 | P2 | Rebirth : caméra dans un panneau, éclair tout blanc, petit titre | programmé · synchronisé |
| F475 | P2 | Biome 1 : bassin qui flotte, pont qui s'arrête au milieu de l'eau, butte d'un autre style | programmé · synchronisé |
| F477 | P2 | Panneaux des portes suspendus dans le vide ou coupés par leur arche | programmé · synchronisé |
| F486 | P2 | Auréoles, plumes et crêtes jaune pâle : saumon dès qu'on s'éloigne ; orbes d'or orange | programmé · synchronisé |
| F489 | P2 | Tornade du stade 11 brûlée en blanc | programmé · synchronisé |
| F490 | P2 | Longs rubans droits à travers les tornades | programmé · synchronisé |
| F491 | P2 | Écriteau « Vente » isolé au milieu de la cour | programmé · synchronisé |
| F492 | P2 | La nuit, cristaux du village et rochers des nids perchés presque blancs | programmé · synchronisé |
| F493 | P2 | Veines de lave moutarde, raccords visibles | programmé · synchronisé |
| F494 | P2 | Un disque d'eau sort de la falaise au-dessus de l'étang | programmé · synchronisé |
| F516 | P2 | Les dragons n'ouvrent jamais la gueule : la mâchoire rentre dans le crâne | programmé · synchronisé |
| F104 | P3 | Sphinx du biome 3 faits de blocs simples | ACCORD REQUIS |
| F133 | P3 | Arriver pendant un duel : dragons figés | programmé · synchronisé |
| F253 | P3 | Deux gardiens portent le nom d'un dragon à collectionner | ACCORD REQUIS |
| F271 | P3 | Piste gratuite : le biome 12 s'ouvre après 12 à 23 min de course | ACCORD REQUIS |
| F439 | P3 | Ligne sombre dans le pavage de la cour | programmé · synchronisé |
| F443 | P3 | Halo du compte à rebours : rectangle pâle aux bords francs | programmé · synchronisé |
| F450 | P3 | Paniers des lézards : trois tambours pleins | programmé · synchronisé |
| F476 | P3 | Collines en marches d'escalier, pieds des arcs du biome 8 en pavés | programmé · synchronisé |
| F480 | P3 | Biomes 10 à 12 : or marron, gardien noir sur noir, sol presque noir la nuit | programmé · synchronisé |
| F484 | P3 | Sol coupé net entre deux biomes, loin du chemin | programmé · synchronisé |
| F485 | P3 | Traits noirs sur les gardiens, falaise nue au biome 2 | programmé · synchronisé |
| F498 | P3 | Petits défauts des bases et du village | programmé · synchronisé |
| F499 | P3 | Colisée : jours entre les travées, bannières cachées par la porte | programmé · synchronisé |
| F500 | P3 | Petits défauts des biomes 1 à 4 | programmé · synchronisé |
| F501 | P3 | Petits défauts des biomes 5 à 8 et 11 | programmé · synchronisé |
| F502 | P3 | Petits défauts des biomes 9, 10 et 12 | programmé · synchronisé |
| F504 | P3 | Nom du gardien écrit en travers de sa tête levée | programmé · synchronisé |
| F505 | P3 | Derniers petits restes, sans effet sur le jeu | OUVERT |
| F515 | P3 | Facettes blanches sur les gardiens sombres | OUVERT |

## Fiches P0

### C2 · Sauvegardes Roblox indisponibles : le joueur reçoit un profil vide

- **Emplacement** : ServerScriptService/Server/Services/DataService (init)
- **Reproduction** : Panne de GetDataStore au démarrage d'un serveur en ligne
- **Cause** : Le service bascule sur une mémoire temporaire même hors de Studio : le joueur croit avoir tout perdu et sa partie ne sera pas enregistrée
- **Correction** : Hors de Studio : réessayer, puis refuser l'entrée avec un message clair au lieu de donner un profil vide
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : tests/sauvegardes_audit.spec.luau


## Fiches P1

### C1 · Départ pendant le chargement : sauvegarde verrouillée jusqu'à 3 minutes

- **Emplacement** : ServerScriptService/Server/Services/DataService (onPlayerAdded)
- **Reproduction** : Quitter le jeu pendant l'écran de chargement puis revenir
- **Cause** : Le verrou de session est posé, le joueur est déjà parti, le verrou n'est jamais rendu
- **Correction** : Rendre le verrou tout de suite si le joueur est parti
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : tests/sauvegardes_audit.spec.luau

### C4 · Orbes portés par les lézards perdus à la déconnexion

- **Emplacement** : ServerScriptService/Server/Services/LizardService
- **Reproduction** : Quitter le jeu, reposer ou remplacer un lézard chargé
- **Cause** : Le modèle du lézard est détruit sans créditer ce qu'il porte
- **Correction** : Créditer la charge avant de retirer le lézard et avant la sauvegarde finale
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : tests/sauvegardes_audit.spec.luau

### C6 · Profil complet renvoyé à chaque joueur toutes les secondes

- **Emplacement** : ServerScriptService/Server/Services/LizardService
- **Reproduction** : Grosse collection, plusieurs lézards
- **Cause** : Une synchronisation complète par seconde, même quand rien n'a changé
- **Correction** : N'envoyer que lorsqu'un lézard a réellement livré
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : tests/sauvegardes_audit.spec.luau

### C7 · Une erreur sur un joueur bloque la boucle pour tous

- **Emplacement** : ServerScriptService/Server/Services/Session (forEach)
- **Reproduction** : Profil abîmé d'un seul joueur
- **Cause** : Aucune isolation des erreurs
- **Correction** : Isoler chaque joueur et signaler l'erreur dans la console
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : tests/sauvegardes_audit.spec.luau

### F1 · Première image : le débutant tourne le dos à son objectif

- **Emplacement** : Base du joueur, apparition
- **Reproduction** : Nouveau profil, regarder la première image
- **Cause** : Le personnage apparaît face au fond de la base vide
- **Correction** : Apparition face à la sortie et court plan de caméra qui montre l'œuf lumineux
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12, Studio affiché : départ, trajet, nid, vol, fuite et éclosion lisibles dès la première seconde ; planche 27a

### F2 · Le chemin de lumière traverse les murs

- **Emplacement** : Client/Controllers/IntroFx (chemin)
- **Reproduction** : Étapes œuf, fuite, couveuse
- **Cause** : Un seul faisceau en ligne droite du joueur à la cible
- **Correction** : Chemin en plusieurs tronçons : sortie de la base, route, portail, nid, et retour
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : tests/cheminlumiere.spec.luau ; partie débutant du 22/12, profil isolé. Complété par F68 et F86

### F3 · Le gardien ne rattrape jamais un joueur qui court

- **Emplacement** : Biome 1 (mesuré), autres biomes à simuler
- **Reproduction** : Voler un œuf et courir : 19,8 à 22,2 studs/s contre 12 à 13 pour le gardien
- **Cause** : Vitesse du gardien trop basse par rapport au porteur
- **Correction** : Rapprocher les vitesses : le gardien talonne, sprinte par moments, mais un trajet propre reste gagnant
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : tools/sim_poursuites.luau (40 cas : gardien à plus de 30 studs, 38 fois avant, 15 après) et trois poursuites jouées au clavier

### F9 · « Poser l'œuf » refusé alors que l'invite est affichée

- **Emplacement** : ServerScriptService/Server/Services/EggService (useIncubator)
- **Reproduction** : Se placer entre deux couveuses, appuyer sur E
- **Cause** : Seule la couveuse libre la plus proche est acceptée, pas celle dont l'invite est affichée
- **Correction** : Accepter la couveuse visée si elle est libre et à portée
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : dépôt accepté au premier appui, trois essais

### F10 · Monter le premier dragon demande trois clics et annonce « Aucune selle »

- **Emplacement** : Bouton Monture du HUD, étape « Monte sur son dos »
- **Reproduction** : Finir l'éclosion du premier dragon, cliquer sur Monture
- **Cause** : La monture de départ n'est publiée qu'à la connexion, jamais après l'éclosion
- **Correction** : Publier la monture dès la naissance ; le bouton fait monter directement
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Partie complète d'un nouveau joueur, planche 07

### F11 · Choisir le premier dragon comme monture vide la base et coupe le revenu de moitié

- **Emplacement** : Client/UI/Ecrans/Montures
- **Reproduction** : Cliquer « Choisir comme monture » sur le dragon de départ
- **Cause** : Le rôle permanent « monture » retire définitivement le dragon de son habitat
- **Correction** : Le dragon de départ se monte directement et revient seul à son habitat
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : monté puis descendu : le dragon reprend son habitat et son revenu

### F13 · Portrait et modèle 3D faux pour le dragon reçu

- **Emplacement** : Carte d'éclosion, Montures, Dragons, Compagnons
- **Reproduction** : Éclosion du premier dragon
- **Cause** : L'interface ignore l'apparence exclusive « Fulguraile »
- **Correction** : Utiliser le vrai modèle dans tous les écrans
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : deux éclosions, carte et portrait exacts

### F15 · Anneaux de vol hors de l'écran et aucune touche indiquée

- **Emplacement** : Client/Controllers/IntroFx (anneaux)
- **Reproduction** : Monter pour la première fois
- **Cause** : Anneaux placés selon la base, pas selon la caméra ; aucun texte de commande
- **Correction** : Caméra tournée vers le premier anneau, faisceau vers l'anneau suivant, touche affichée selon l'appareil
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : Partie débutant complète, profil isolé Audit_debutant_6, Studio affiché : les trois anneaux sont devant le joueur, touche affichée

### F16 · « Cours sur la piste » alors que le joueur est en vol

- **Emplacement** : Client/Controllers/IntroFx (étape piste)
- **Reproduction** : Finir les anneaux
- **Cause** : Le texte ne tient pas compte de la monture
- **Correction** : Consigne en deux temps : se poser et descendre, puis courir
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 08

### F20 · Après l'introduction, les conseils ne parlent ni du Roll gratuit, ni du prochain œuf

- **Emplacement** : Assistance
- **Reproduction** : Jouer de la 3e à la 30e minute
- **Cause** : Conditions écrites quand un lézard était offert au départ
- **Correction** : Ordre refait : récolter, Roll gratuit, adopter, 2e œuf, améliorations
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : tests/assistance.spec.luau ; complété par F89

### F22 · La fenêtre des cadeaux du jour s'ouvre sur la fin de l'introduction

- **Emplacement** : Client/Controllers/CadeauxFx
- **Reproduction** : Finir le premier tour de piste
- **Cause** : Ouverture automatique dès l'étape « libre »
- **Correction** : Attendre un moment calme, plus tard, et utiliser une pastille en attendant
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Aucune fenêtre à la fin de l'introduction, planche 07

### F28 · Un clic dans une zone vide d'une fenêtre la ferme

- **Emplacement** : Client/UI/Fenetre
- **Reproduction** : Cliquer dans l'en-tête de n'importe quelle fenêtre
- **Cause** : Le voile de fond reçoit le clic à travers le panneau
- **Correction** : Le panneau absorbe les clics
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : Partie débutant complète, profil isolé Audit_debutant_6, Studio affiché : un clic dans le vide ne ferme plus la fenêtre

### F36 · Les profils d'essai écrivent dans le vrai classement de l'Arène

- **Emplacement** : ServerScriptService/Server/Services/ArenaService
- **Reproduction** : Finir un duel classé avec un profil d'essai
- **Cause** : Aucun contrôle du type de profil avant l'écriture
- **Correction** : Ne rien écrire pour un profil d'essai ; masquer les lignes sans nom
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : duel joué avec un profil d'essai : rien d'écrit dans le classement

### F38 · On peut monter sur son dragon ou se téléporter pendant un duel

- **Emplacement** : Colisée
- **Reproduction** : Touche G pendant un duel
- **Cause** : L'attribut « EnDuel » est lu partout mais jamais posé
- **Correction** : Poser l'attribut et refuser monture et téléportation pendant le duel
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : duel complet : ni monture ni téléportation possibles

### F50 · Entraînement gratuit sans bouger en portant un œuf

- **Emplacement** : ServerScriptService/Server/Services/PisteService
- **Reproduction** : Rester immobile avec un œuf dans les bras : 0,124 → 0,299 en 11,7 s
- **Cause** : L'entraînement d'aventure ne vérifie pas que le joueur court
- **Correction** : Même condition que la piste : au sol et en course réelle
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : tests/sauvegardes_audit.spec.luau

### F53 · 6 000 pièces dorment à 30 minutes : rien ne suggère les bonnes améliorations

- **Emplacement** : Assistance, objectif
- **Reproduction** : Jouer 30 minutes en débutant
- **Cause** : Voir F20 ; l'objectif reste bloqué sur l'Index
- **Correction** : Suggérer l'achat utile le plus accessible
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : tests/assistance.spec.luau

### F54 · Biomes 10, 11 et 12 : aspect de prototype

- **Emplacement** : Biomes 10 à 12
- **Reproduction** : Regarder ces biomes depuis le chemin
- **Cause** : Décor de blocs et de cylindres lumineux, sol plat
- **Correction** : Décors des biomes 4, 8 et 9 repris avec leurs propres couleurs ; structure, nids et chemins inchangés ; réversible
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 02 (à juger par le propriétaire)

### F56 · 91 dragons sur 93 restent à facettes, à côté de deux dragons sculptés

- **Emplacement** : Assets.Dragons
- **Reproduction** : Planche des 93 dragons
- **Cause** : Modèles générés à plat avec une palette en damier
- **Correction** : Reprendre les dragons les plus vus en premier ; décision artistique du propriétaire
- **Statut** : ACCORD REQUIS
- **Preuve** : Trois dragons resculptés dans Blender et PROPOSÉS le 28/12 : Ventelot, Galopin des Brises, Bourdrake, 71 % des premiers œufs d'un débutant (planches 31a à 31d). Rien n'est remplacé dans le jeu : accord du propriétaire attendu

### F58 · Mutations : les deux dragons sculptés deviennent un damier de couleurs

- **Emplacement** : Shared/Util/ModelFactory (applyMutation)
- **Reproduction** : Fulguraile ou Brindeflamme muté
- **Cause** : Texture des dragons à facettes appliquée sur un dépliage incompatible
- **Correction** : Matière et couleur propres à la mutation, relief conservé, yeux ajoutés
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 04

### F66 · Joueur éjecté de sa monture à la moindre actualisation

- **Emplacement** : Server/Services/MountService
- **Reproduction** : Choisir une monture, puis vendre une selle ou fusionner
- **Cause** : La comparaison lit 4 des 5 informations de la monture : elle croit toujours à un changement
- **Correction** : Comparer les 5 informations
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Achat, changement de rôle et fusion en selle : jamais désarçonné (mesuré en jeu, Studio réduit)

### F68 · Depuis les bases de droite, l'introduction envoie vers un nid perché

- **Emplacement** : Client/Controllers/IntroFx
- **Reproduction** : Commencer dans la base 2 ou 4
- **Cause** : Le nid le plus proche était celui du piton, à 33 studs de haut
- **Correction** : Seul un nid au sol est proposé
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : tests/cheminlumiere.spec.luau

### F74 · Fusionner le premier dragon lui fait perdre son apparence et sa monture gratuite

- **Emplacement** : Server/Services/FusionService
- **Reproduction** : Fusionner Fulguraile
- **Cause** : L'information n'était pas transmise au dragon obtenu
- **Correction** : Transmettre l'information
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : tests/sauvegardes_audit.spec.luau

### F75 · Joueur en vol, poursuivi ou chargé d'un œuf jeté dans un duel

- **Emplacement** : Server/Services/ArenaService
- **Reproduction** : S'inscrire en duel puis partir en vol
- **Cause** : Aucune vérification au moment du départ
- **Correction** : Il garde sa place et passe son tour
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Œuf dans les mains, demande de duel : refus « Rapporte d'abord ton œuf à ta base » ; en selle : refus clair (mesuré en jeu, Studio réduit)

### F78 · Décors des biomes et gardiens creux, vus de l'intérieur

- **Emplacement** : Biomes 1 à 12, 12 gardiens
- **Reproduction** : Regarder un arbre ou un gardien de près
- **Cause** : Maillages importés avec leurs faces tournées vers l'intérieur
- **Correction** : 593 maillages corrigés, gardiens affichés des deux côtés ; réversible
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planches 01, 02 et 04

### F79 · Décors des biomes posés à l'envers : monuments enterrés dans les collines

- **Emplacement** : Biomes 1 à 12
- **Reproduction** : Comparer le jeu et les maquettes
- **Cause** : L'import fait un demi-tour, la préparation des fichiers ne corrigeait que la moitié
- **Correction** : Chaque maillage et chaque relief remis à l'endroit ; réversible
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planches 01, 02 et 03

### F90 · Onglets poussés hors du cadre dans quatre fenêtres

- **Emplacement** : Client/UI/Royaume
- **Reproduction** : Ouvrir Dragons, Index, Œufs ou Lézards
- **Cause** : Défaut créé par la correction F33
- **Correction** : Ruban de largeur fixe
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planches 10, 17 et 18

### F105 · La scène de bienvenue pouvait démarrer pendant l'introduction

- **Emplacement** : Client/Controllers/Bienvenue
- **Reproduction** : Première connexion
- **Cause** : Aucune condition
- **Correction** : Scène réservée aux joueurs qui ont fini l'introduction
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : partie débutant du 22/12, profil isolé

### F108 · Un joueur qui part pendant sa téléportation au Colisée bloque l'arène pour tout le serveur

- **Emplacement** : ServerScriptService/Server/Services/ArenaService (lancerDuel, placer)
- **Reproduction** : Lancer un duel et quitter le jeu dans les secondes de téléportation
- **Cause** : Une erreur sur le personnage parti laissait le Colisée « occupé »
- **Correction** : Les deux côtés sont inscrits d'abord, le départ passe par l'abandon normal, le personnage est relu après l'attente. Une recherche annulée pendant ce temps ne relance plus de duel
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Banc serveur hors ligne : le test échoue sur l'ancien code et passe sur le nouveau (arene_serveur.spec)

### F140 · Le plan d'ouverture sur l'œuf ne se jouait presque jamais

- **Emplacement** : Client/Controllers/IntroFx
- **Reproduction** : Rejoindre le jeu pour la première fois
- **Cause** : L'œuf était trouvé avant l'arrivée du personnage et le plan était compté comme vu
- **Correction** : Le plan attend le personnage (15 s au plus)
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance : l'œuf est dégagé pendant tout le plan ; sa lumière trop forte est la fiche F434

### F149 · Antre des dragons : onglet « Compagnons » impossible à toucher

- **Emplacement** : Client/UI/Fenetre, Shared/Logic/Onglets
- **Reproduction** : Ouvrir Dragons sur téléphone, tablette ou télé
- **Cause** : Cinq onglets plus larges que l'en-tête
- **Correction** : Place calculée avant de dessiner : le ruban rétrécit d'abord
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : Test onglets (tous les formats) ; vu sur téléphones, tablette, télé simulés et PC

### F153 · Téléphone : un lézard mis au repos ne peut plus être rappelé

- **Emplacement** : Client/UI/Ecrans/Lezards
- **Reproduction** : Mettre un lézard au repos avec dix lézards
- **Cause** : Il restait 3 pixels de haut pour la liste « Au repos »
- **Correction** : La colonne défile d'un bloc
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : téléphone simulé (iPhone 16 Pro), dix lézards : mis au repos puis rappelé

### F160 · Œuf coincé dans les mains quand les incubateurs sont pleins

- **Emplacement** : ServerScriptService/Server/Services/EggService
- **Reproduction** : Trois œufs en incubation, en rapporter un quatrième
- **Cause** : Aucune action ne permettait de le poser
- **Correction** : L'incubateur le range en réserve et le dit
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : Test incubateurs ; fait en jeu sur téléphone simulé (iPhone 16 Pro)

### F396 · Arche dorée en travers du crâne d'entrée

- **Emplacement** : Bases, 9ᵉ Rebirth
- **Reproduction** : Regarder l'entrée d'une base à neuf Rebirths
- **Cause** : Un décor de l'ancienne base, resté devant la nouvelle entrée
- **Correction** : Arche retirée, bannières ramenées sur les remparts
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance

### F397 · Compteur du collecteur coupé par la margelle

- **Emplacement** : Bases, collecteur
- **Reproduction** : Lire le compteur depuis l'entrée
- **Cause** : Le panneau était à moitié dans la pierre
- **Correction** : Relevé, incliné vers le joueur, devant la margelle
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance ; planche 28a

### F398 · Grands disques d'or à plat le long du mur

- **Emplacement** : Bases, socles du Roll et incubateurs
- **Reproduction** : Regarder les socles du Roll
- **Cause** : Cerclages prévus pour les anciens socles
- **Correction** : Retirés au Roll, fins autour des incubateurs
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance

### F409 · Décors qui flottent : temple, arbres, rochers

- **Emplacement** : Biomes 1 à 12
- **Reproduction** : Regarder le pied des décors
- **Cause** : Le relief a été creusé après la pose des décors
- **Correction** : 208 pieds recalculés sur le relief (`tools/pieds_monde9.py`), socles du temple
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Suite `decorbiomes` ; Rendu de la vraie construction, avant et après ; à regarder dans Roblox ; planche 27e

### F410 · Portes 8 et 11 : barres de néon nues

- **Emplacement** : Biomes 8 et 11
- **Reproduction** : Passer la porte
- **Cause** : Cristaux laissés en néon plat
- **Correction** : Vrais cristaux à facettes
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance ; planche 28b

### F411 · Nid du biome 8 : muraille sombre devant l'œuf

- **Emplacement** : Biome 8
- **Reproduction** : Arriver au premier nid par le chemin
- **Cause** : Coquille de cristal trop haute, ouverte vers la falaise
- **Correction** : Abaissée et tournée vers le chemin
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance ; planche 28b

### F412 · Nid perché du biome 7 : pointe suspendue et planche bleue

- **Emplacement** : Biome 7
- **Reproduction** : Voler jusqu'au nid perché
- **Cause** : Strate de falaise redimensionnée en guise de support
- **Correction** : Piton taillé exprès pour les douze nids perchés ; rocher volant retiré
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance ; planche 28b

### F413 · Biomes 10 et 11 : lueurs d'une autre couleur que prévu

- **Emplacement** : Biomes 10 et 11
- **Reproduction** : Regarder les champignons et les cristaux
- **Cause** : Teinte du biome multipliée par la couleur propre du maillage
- **Correction** : Copies claires des douze maillages lumineux
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance ; planche 28b

### F426 · Éclosion passée : l'œuf restait planté dans le dragon

- **Emplacement** : Éclosion
- **Reproduction** : Passer la scène avec B
- **Cause** : La scène sautée ne rangeait pas la coquille
- **Correction** : Tout ce qui sert à l'attente est rangé
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu en jeu : éclosion passée au retour arrière, plus rien de la coquille dans le monde

### F434 · Premier œuf noyé dans une lumière jaune

- **Emplacement** : Introduction
- **Reproduction** : Arriver avec un profil neuf, en plein jour
- **Cause** : Lumière et voile d'or réglés pour la nuit
- **Correction** : Lumière qui suit l'heure, voile d'or réduit, l'œuf garde ses couleurs
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance : l'œuf et son nid se lisent dès la première image

### F442 · Éclosion : le corps du dragon arrivait après ses ornements

- **Emplacement** : Éclosion
- **Reproduction** : Faire éclore un œuf
- **Cause** : Dragon créé au moment de l'éclat, puis téléchargé
- **Correction** : Créé et chargé pendant que l'œuf tremble
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Mesuré en jeu, Studio réduit : le corps est là dès que l'œuf s'ouvre

### F465 · Éclosion d'un dragon muté : une couronne treize fois trop grande cache la scène

- **Emplacement** : Éclosion, fusion
- **Reproduction** : Faire éclore un dragon Or
- **Cause** : Les ornements retirés de loin ne suivaient pas la taille du dragon
- **Correction** : Remis à la taille du dragon quand il revient
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : Test `mutationfx` ; mesuré en jeu sur une éclosion et une fusion : proportion constante

### F487 · Tête des douze gardiens détachée d'un cou creux quand ils rugissent

- **Emplacement** : Biomes 1 à 12
- **Reproduction** : Faire rugir un gardien
- **Cause** : Tête et cou sont deux pièces ; rien ne remplissait l'écart
- **Correction** : Pièce de cou modelée pour chacun (`install_cous_gardiens.luau`)
- **Statut** : programmé · synchronisé
- **Preuve** : Mesuré en jeu le 24/12, Studio réduit : le cou reste accroché pendant tout le rugissement (écart 0,001 stud) ; image à regarder ; planche 29e


## Fiches P2

### C10 · Habitat acheté sur le panneau : le dragon en attente n'y est pas placé

- **Emplacement** : ServerScriptService/Server/Services/UpgradeService
- **Reproduction** : Acheter un habitat au panneau avec un dragon en réserve
- **Cause** : Le placement automatique n'existe que pour l'autre bouton d'achat
- **Correction** : Même placement automatique
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : tests/sauvegardes_audit.spec.luau

### C11 · Une base libérée garde les orbes du joueur précédent

- **Emplacement** : ServerScriptService/Server/Services/BaseService (onRemoving)
- **Reproduction** : Un joueur part, un autre reçoit sa base
- **Cause** : Le collecteur n'est pas vidé
- **Correction** : Vider collecteur et attributs d'affichage
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : tests/sauvegardes_audit.spec.luau

### C13 · Retirer, libérer ou fusionner le dragon monté : descente brutale ou monture fantôme

- **Emplacement** : ServerScriptService/Server/Services/BaseService, FusionService
- **Reproduction** : Libérer le dragon de départ pendant qu'on le monte
- **Cause** : Aucune vérification de la monture en cours
- **Correction** : Refuser l'action tant que le joueur est en selle
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : tests/sauvegardes_audit.spec.luau

### C15 · Annonces d'œufs légendaires possibles en rafale

- **Emplacement** : ServerScriptService/Server/Services/EggService (spawnNest)
- **Reproduction** : Plusieurs œufs rares en même temps
- **Cause** : Une annonce par œuf, sans limite
- **Correction** : Une annonce au plus toutes les 20 s
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Test annonces : 12 œufs légendaires en 3 s, une seule annonce (échec vérifié sans la limite)

### F4 · Bandeaux empilés en haut pendant la poursuite

- **Emplacement** : HUD de poursuite
- **Reproduction** : Voler un œuf et regarder le haut de l'écran
- **Cause** : Jauge de danger et carte de l'œuf à la même place
- **Correction** : Places séparées
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planches 08 et 09

### F5 · Pendant l'introduction, l'objectif contredit la consigne et tous les menus sont affichés

- **Emplacement** : HUD
- **Reproduction** : Nouveau profil
- **Cause** : Le HUD ne connaît pas l'introduction
- **Correction** : Masquer objectif et menus inutiles jusqu'à la fin de l'introduction
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 08

### F6 · La nuit, la zone sauvage est annoncée fermée au débutant alors qu'elle est ouverte pour lui

- **Emplacement** : HUD, notifications
- **Reproduction** : Nouveau profil pendant la nuit
- **Cause** : L'exception du débutant n'est pas transmise à l'interface
- **Correction** : Transmettre l'exception
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Introduction pendant la nuit, téléphone simulé (Galaxy A06) : zone annoncée ouverte pour le débutant

### F8 · Éléments en blocs : portail, pitons des nids perchés, cascades

- **Emplacement** : Village et biomes
- **Reproduction** : Visite de la carte
- **Cause** : Assemblages de primitives restés visibles à côté des sculptures
- **Correction** : Pitons en roche naturelle avec le vrai nid, têtes de dragon sculptées sur les portails, blocs provisoires des biomes 4, 6 et 9 retirés
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planches 03 et 05

### F12 · Alerte « Lézards débordés » sans aucun lézard, cachée sous l'Index

- **Emplacement** : HUD
- **Reproduction** : Nouveau profil avec des orbes au sol
- **Cause** : Aucune condition sur le nombre de lézards
- **Correction** : Afficher seulement avec au moins un lézard, à une place libre
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Partie débutant complète, profil isolé Audit_debutant_7 : collecteur qui déborde sans lézard, aucune alerte « Lézards débordés »

### F14 · Monté à l'arrêt, les ailes repliées se croisent devant la caméra

- **Emplacement** : Client/Controllers/MountFx
- **Reproduction** : Monter Fulguraile et rester immobile
- **Cause** : L'os de l'aile replie dans le mauvais sens quand le dragon porte son joueur
- **Correction** : Ailes à demi ouvertes vers l'arrière en selle ; dragon de face, à l'arrêt et en vol revus
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planches 08 et 14

### F17 · La consigne de l'introduction couvre le titre des fenêtres

- **Emplacement** : Client/Controllers/IntroFx
- **Reproduction** : Ouvrir une fenêtre pendant l'introduction
- **Cause** : Ordre d'affichage supérieur aux fenêtres
- **Correction** : Passer sous les fenêtres
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Réglages ouverts pendant l'introduction, téléphone simulé (Galaxy A06) : titre dégagé

### F18 · La nuit, le ciel reste bleu clair sous l'horizon

- **Emplacement** : Éclairage
- **Reproduction** : Vue en hauteur la nuit
- **Cause** : La couleur de l'atmosphère ne change pas la nuit
- **Correction** : Atmosphère assombrie avec la nuit
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 16

### F21 · Conseils dépassés : comptoir, bouton LANCER, prix du lancement, œuf qui retourne au nid

- **Emplacement** : Client/UI/AideTextes
- **Reproduction** : Lire les conseils
- **Cause** : Textes d'avant la V324
- **Correction** : Textes refaits
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : conseils de récolte, vente, levier et adoption relus à l'écran

### F23 · « Quitter » (piste) dessiné sur le bouton Lézards

- **Emplacement** : Client/Controllers/PisteFx
- **Reproduction** : Courir sur la piste
- **Cause** : Même emplacement
- **Correction** : Déplacer
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : « Quitter » passé sous le bandeau, vu pendant la course

### F24 · Dossier de comparaison oublié dans la place privée

- **Emplacement** : Workspace.ComparatifTripo
- **Reproduction** : Ouvrir la place
- **Cause** : Reste d'un essai
- **Correction** : Ranger dans ServerStorage
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Retiré du monde (Workspace vide en mode édition), rangé dans ServerStorage.EssaisMCP

### F25 · Notifications cachées par le panneau du Roll

- **Emplacement** : HUD
- **Reproduction** : Adopter un lézard
- **Cause** : Même coin d'écran
- **Correction** : Décaler les notifications quand le panneau est ouvert
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Message à gauche du panneau, planche 12

### F26 · Texte de félicitations qui déborde de sa pastille

- **Emplacement** : Client/UI/Notifs
- **Reproduction** : Acheter la première amélioration
- **Cause** : Largeur fixe
- **Correction** : Largeur adaptée au texte
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : « Bien joué ! » entier dans sa pastille, planche 19 (image d'avant de F200)

### F27 · Les onglets changent de place d'une page à l'autre

- **Emplacement** : Client/UI/Fenetre
- **Reproduction** : Passer de Collection à Fusion
- **Cause** : Largeur du ruban calculée sur le titre
- **Correction** : Ruban de largeur fixe : les onglets ne bougent plus
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 10

### F29 · Le premier lézard commun transporte presque tout : il n'est plus « une petite aide »

- **Emplacement** : Équilibre
- **Reproduction** : Adopter le premier lézard
- **Cause** : Capacité de transport 2,6 fois supérieure à la production du dragon de départ
- **Correction** : Vitesse et charge de départ réduites, écarts conservés avec les améliorations
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : tools/sim_debutant.luau

### F31 · Panneaux des incubateurs cachés par les défenses

- **Emplacement** : Base
- **Reproduction** : Regarder les incubateurs depuis l'entrée
- **Cause** : Panneaux trop bas
- **Correction** : Remonter et avancer les panneaux
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12, Studio affiché ; planche 27c

### F33 · Titre des fenêtres posé sur le bord du ruban, ruban coupé net

- **Emplacement** : Client/UI/Fenetre
- **Reproduction** : Ouvrir Dragons ou Couveuses
- **Cause** : L'image du ruban est rognée, et non réduite, quand la fenêtre est plus petite qu'elle
- **Correction** : Ruban dessiné en morceaux nets, titre centré dessus
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 10

### F34 · Fenêtre Arène dans l'ancien style

- **Emplacement** : Client/UI/Ecrans/Arene
- **Reproduction** : Ouvrir Arène
- **Cause** : Écran non repris lors de la refonte
- **Correction** : Même habillage que les autres
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 10

### F35 · Duel classé : aucune information pendant la recherche d'adversaire

- **Emplacement** : Arène
- **Reproduction** : Lancer un duel classé
- **Cause** : Aucun retour
- **Correction** : Bandeau « Recherche d'un adversaire »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Recherche avec « Annuler », planche 13

### F37 · « Aucune perte en cas de défaite » alors que 16 points sont perdus

- **Emplacement** : Client/UI/Ecrans/Arene
- **Reproduction** : Lire le texte, perdre un duel
- **Cause** : Texte faux
- **Correction** : Texte exact
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Partie débutant complète, profil isolé Audit_debutant_7 : « Une défaite retire quelques points de rang… »

### F39 · Le combattant de l'arène n'est pas le vrai dragon du joueur

- **Emplacement** : ServerScriptService/Server/Services/ArenaService (poserDragon)
- **Reproduction** : Duel avec Fulguraile
- **Cause** : Apparence exclusive ignorée
- **Correction** : Même modèle que dans la base
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vrai dragon du joueur en combat, planche 13

### F41 · Aucune commande de vol dans les Réglages

- **Emplacement** : Client/UI/Ecrans/Reglages
- **Reproduction** : Réglages, Commandes
- **Cause** : Liste d'avant le vol
- **Correction** : Liste complète pour clavier, manette et tactile
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Partie débutant complète, profil isolé Audit_debutant_6, Studio affiché

### F42 · Statues du Colisée tournées vers l'extérieur, socles trop petits

- **Emplacement** : ServerScriptService/Server/World/Colisee
- **Reproduction** : Arriver au Colisée
- **Cause** : Dragons de profil et sans couleur, socles trop petits
- **Correction** : Deux vrais dragons colorés tournés vers l'allée, socles agrandis
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 06

### F43 · Restes de l'ancienne tête en blocs derrière l'arche du Colisée

- **Emplacement** : ServerScriptService/Server/World/Colisee
- **Reproduction** : Regarder le haut de l'arche
- **Cause** : Ancienne pièce encore construite
- **Correction** : Ne plus la construire quand la sculpture est posée
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 06

### F44 · Dos des panneaux de biome : grands rectangles lumineux vides ; titre du portail coupé

- **Emplacement** : Portails des biomes 1 à 9
- **Reproduction** : Revenir vers le village
- **Cause** : Aucun texte au dos, titre flottant caché par la poutre
- **Correction** : Texte utile au dos (direction du village), titre gravé sur la poutre
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 05

### F49 · Illustration de la Renaissance coupée et cachée

- **Emplacement** : Client/UI/Ecrans/Rebirth
- **Reproduction** : Ouvrir Renaissance
- **Cause** : Cadrage
- **Correction** : Recadrer
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 10

### F51 · La flèche montre un socle déjà adopté

- **Emplacement** : Assistance
- **Reproduction** : Après la première adoption
- **Cause** : Cible non mise à jour
- **Correction** : Cible mise à jour ou conseil retiré
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : tests/assistance.spec.luau

### F55 · Rubans clairs visibles dans le ciel au-delà des remparts

- **Emplacement** : Base 1, vue vers les biomes
- **Reproduction** : Regarder au-dessus du rempart
- **Cause** : Dessus des reliefs des biomes vus de loin
- **Correction** : Mer continue sous la carte et falaises derrière les remparts
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 05

### F57 · Panneau PRODUCTION : cartes du bas cachées par l'autel de fusion

- **Emplacement** : Base
- **Reproduction** : S'approcher du panneau
- **Cause** : Autel trop près
- **Correction** : Écarter l'autel
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : base vue de haut, autel écarté

### F59 · Fente sur le vide entre les biomes

- **Emplacement** : Frontières des biomes 1 à 9
- **Reproduction** : Regarder le sol au passage d'un biome à l'autre
- **Cause** : Reliefs posés à l'envers (F79) et bords de collines ouverts
- **Correction** : Reliefs remis à l'endroit, parois rocheuses entre les biomes. Trous restants : F92
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 03

### F60 · Raretés « Secret » et « Cosmique » illisibles sur fond sombre

- **Emplacement** : Client/UI/Theme, cartes
- **Reproduction** : Voir une carte de ces raretés
- **Cause** : Couleurs trop sombres
- **Correction** : Contour clair pour ces raretés
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : tests/raretes.spec.luau

### F62 · Famille « Raie » plate et peu lisible

- **Emplacement** : Assets.Dragons
- **Reproduction** : Planche des dragons
- **Cause** : Silhouette mince
- **Correction** : Liée à F56
- **Statut** : ACCORD REQUIS
- **Preuve** : Ventelot, le plus vu de la famille, est resculpté avec du volume, en proposition (planche 31b) ; pas dans le jeu

### F65 · Village et biomes flottent dans le vide, vus en vol

- **Emplacement** : Carte
- **Reproduction** : Voler haut au-dessus du village
- **Cause** : Rien sous la carte
- **Correction** : Mer sous la carte, falaises naturelles derrière les remparts, anciennes dalles effacées
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : tests/falaise.spec.luau ; avant et après, planche 05

### F67 · Le premier dragon perd son apparence exclusive en compagnon et pendant la fusion

- **Emplacement** : MountService, FusionFx
- **Reproduction** : Choisir Fulguraile comme compagnon
- **Cause** : L'apparence du catalogue est utilisée
- **Correction** : Transmettre l'apparence exclusive
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Compagnon et scène de fusion : apparence Fulguraile gardée (mesuré en jeu, Studio réduit)

### F69 · Bouton « Sauvage » : arrivée dos à la zone sauvage

- **Emplacement** : DayNightService, Bienvenue
- **Reproduction** : Cliquer sur « Sauvage »
- **Cause** : Orientation d'arrivée vers le village
- **Correction** : Personnage et caméra tournés vers l'arche
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Arrivée face à la zone sauvage, PC et téléphone simulé (Galaxy A06)

### F70 · Flèches au sol des conseils tournées d'un quart de tour

- **Emplacement** : Client/UI/Tutoriel
- **Reproduction** : Suivre un conseil qui montre un lieu
- **Cause** : Orientation du faisceau
- **Correction** : Même chemin de lumière que l'introduction
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : chemin vu en jeu vers la porte et vers la piste

### F71 · « Monte sur son dos » : aucun repère sur le bouton

- **Emplacement** : Client/Controllers/IntroFx
- **Reproduction** : Atteindre cette étape
- **Cause** : Aucun halo
- **Correction** : Halo et flèche sur le bouton Monture
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Partie complète d'un nouveau joueur, planche 07

### F72 · Manette : Y fait descendre du dragon au lieu de décoller

- **Emplacement** : Client/UI/Hud
- **Reproduction** : Appuyer sur Y en selle
- **Cause** : Une touche pour deux actions
- **Correction** : En selle, Y décolle et se pose
- **Statut** : programmé · synchronisé
- **Preuve** : Relu seulement : la manette simulée n'atteint pas les commandes de vol ; à essayer avec une vraie manette

### F73 · Saccade d'environ 35 ms chaque seconde

- **Emplacement** : Client/UI/Tutoriel
- **Reproduction** : Suivre un conseil
- **Cause** : Recherche dans les 13 597 objets de la carte
- **Correction** : Recherche limitée aux nids
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 720 images en 12 s avec les conseils : aucune au-delà de 23 ms (Studio réduit : prouve l'absence de saccade, pas les images par seconde)

### F76 · Panneau du Roll dessiné par-dessus les fenêtres

- **Emplacement** : Client/Controllers/SoclesFx
- **Reproduction** : Ouvrir un menu près des socles
- **Cause** : Ordre d'affichage
- **Correction** : Le panneau se retire quand un menu est ouvert
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Fenêtre ouverte devant les socles, téléphone simulé (Galaxy A06) : panneau retiré

### F77 · Arène : « Ton équipe » figée à la connexion

- **Emplacement** : Server/Services/ArenaService
- **Reproduction** : Faire éclore un dragon puis ouvrir l'Arène
- **Cause** : Liste envoyée une seule fois
- **Correction** : Liste refaite à chaque changement
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : nouveau dragon présent aussitôt

### F80 · Écume des cascades et rayons du palais solaire en blocs opaques

- **Emplacement** : Biomes 1, 8 et 9
- **Reproduction** : Regarder une cascade
- **Cause** : La transparence est perdue à l'export
- **Correction** : Transparence réglée pièce par pièce
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 03

### F81 · Marais : brume en boules opaques et étang en plastique vert

- **Emplacement** : Biomes 4 et 10
- **Reproduction** : Regarder le sanctuaire englouti
- **Cause** : Même cause que F80, étang posé au-dessus de sa rive
- **Correction** : Brume retirée, eau posée au niveau de la rive
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance : étang et brume des biomes 4 et 10

### F82 · La rivière de lave déborde de 54 studs dans le biome 7

- **Emplacement** : Frontière 6-7
- **Reproduction** : Suivre la lave vers le sud
- **Cause** : Rivière plus longue que le biome
- **Correction** : Rivière arrêtée au bord, marche de son lit fermée
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Rivière arrêtée au bord du biome 6, vu en jeu (aucune image d'avant)

### F83 · Escaliers à l'envers et porte flottante

- **Emplacement** : Arbre-mère, temple du sphinx, palais de glace
- **Reproduction** : Regarder ces trois monuments
- **Cause** : Pièces mal orientées dans les fichiers d'origine
- **Correction** : Pièces remises à l'endroit
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 03

### F86 · Posé derrière sa base, le chemin de lumière traverse le mur

- **Emplacement** : Shared/Logic/CheminLumiere
- **Reproduction** : Atterrir derrière la base
- **Cause** : Le chemin supposait un joueur devant sa porte
- **Correction** : Le chemin contourne les murs et rentre par la porte
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : Partie débutant complète, profil isolé Audit_debutant_6, Studio affiché : chemin autour du mur, vu du dessus ; cheminlumiere.spec

### F87 · Un premier œuf lourd double le temps du retour

- **Emplacement** : Server/Services/EggService
- **Reproduction** : Voler un « Gros » œuf en premier
- **Cause** : Le poids normal s'applique dès l'introduction
- **Correction** : Premier œuf presque sans poids
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Partie débutant complète, profil isolé Audit_debutant_7 et la précédente : vitesse 18 avec le premier œuf (aucun « Gros » œuf rencontré)

### F88 · Au décollage, le premier anneau est dans le dos du joueur

- **Emplacement** : Client/Controllers/IntroFx
- **Reproduction** : Monter puis décoller
- **Cause** : Le bond part devant le dragon, orienté au hasard ; anneaux trop bas
- **Correction** : Dragon et caméra tournés vers le premier anneau, anneaux à la hauteur du vol
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : Partie débutant complète, profil isolé Audit_debutant_6, Studio affiché

### F89 · Premier conseil après l'introduction : pas le bon

- **Emplacement** : Server/Services/AssistanceService
- **Reproduction** : Finir l'introduction
- **Cause** : Les conseils cachés pendant l'introduction comptaient comme ignorés
- **Correction** : Conseils en pause pendant l'introduction
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : Partie débutant complète, profil isolé Audit_debutant_6, Studio affiché

### F92 · Trous au pied des parois entre les biomes

- **Emplacement** : Frontières 2-3 et 3-4
- **Reproduction** : S'approcher du bord
- **Cause** : Facettes tordues et première colonne trop loin
- **Correction** : Parois refaites, une colonne à chaque sommet, visibles des deux côtés
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance : plus de trou entre les biomes 2 et 3

### F93 · « Lézards débordés » cachée derrière l'Index

- **Emplacement** : Client/UI/Hud
- **Reproduction** : Avoir plus d'orbes que les lézards ne peuvent en porter
- **Cause** : Même place que le bouton
- **Correction** : Alerte sous l'argent
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC : planche 10 ; téléphone simulé (Galaxy A06) : alerte sous la vitesse, planche 17

### F98 · Objectif : « Achète un habitat » alors qu'un habitat est vide

- **Emplacement** : Shared/Logic/Assistance
- **Reproduction** : Poser un dragon sur deux habitats
- **Cause** : Les places libres n'étaient pas comptées
- **Correction** : Pas de conseil d'habitat tant qu'il en reste un vide
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : assistance.spec : plus de conseil « habitat » quand un habitat est vide

### F107 · Gains hors ligne effacés si une sauvegarde tombe juste après l'arrivée

- **Emplacement** : ServerScriptService/Server/Services/OfflineService, DataService
- **Reproduction** : Revenir après plusieurs heures et repartir dans la seconde, ou tomber sur la sauvegarde périodique à l'arrivée
- **Cause** : Chaque sauvegarde réécrivait l'heure du dernier passage avant qu'elle ait servi au calcul
- **Correction** : L'absence est mesurée une fois au chargement et gardée jusqu'au calcul
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Banc serveur hors ligne : le test échoue sur l'ancien code et passe sur le nouveau (absence.spec)

### F110 · Sauvegarde d'une version plus récente : on joue sans que rien ne soit enregistré

- **Emplacement** : ServerScriptService/Server/Services/DataService (load)
- **Reproduction** : Rejoindre un vieux serveur après avoir joué sur un serveur plus récent
- **Cause** : Le refus d'écrire était silencieux
- **Correction** : Refus d'entrée avec un message clair, avant tout verrou : la progression reste intacte
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Banc serveur hors ligne : le test échoue sur l'ancien code et passe sur le nouveau (absence.spec)

### F113 · Capture en vol : le gardien « ramasse » l'œuf au sol sans descendre

- **Emplacement** : ServerScriptService/Server/Services/EggService (gardien)
- **Reproduction** : Se faire rattraper en vol avec un œuf
- **Cause** : Seule la distance horizontale était mesurée
- **Correction** : Le gardien se pose avant de ramasser
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Capture en vol : le gardien se pose avant de ramasser (mesuré en jeu, Studio réduit)

### F114 · Sommet du nid perché : porteur d'œuf impossible à rattraper

- **Emplacement** : ServerScriptService/Server/Services/EggService (gardien)
- **Reproduction** : Voler l'œuf perché et rester debout sur la plateforme
- **Cause** : Debout sur la plateforme, le joueur était compté comme « au sol » et le gardien restait dessous
- **Correction** : Il décolle quand la cible est sur une plateforme
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Debout sur la plateforme : gardien en vol, rattrapé en 5,8 s (mesuré en jeu, Studio réduit)

### F115 · « Accessible » faux quand le joueur est monté

- **Emplacement** : Client/Controllers/RisqueOeuf
- **Reproduction** : Regarder un nid depuis sa monture
- **Cause** : Le bonus de selle était compté en entier, le serveur n'en garde que 20 % avec un œuf
- **Correction** : Même calcul que le serveur
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : En selle devant un nid du biome 6 : « Très difficile » ; avec l'œuf 17,7 contre 22 pour le gardien, l'annonce est juste

### F116 · Panneau du Roll : probabilités périmées

- **Emplacement** : Client/Controllers/SoclesFx
- **Reproduction** : Changer de compagnon ou gagner un bonus d'Index, puis regarder les probabilités
- **Cause** : Seule l'amélioration de chance était surveillée, ni l'Index ni les compagnons
- **Correction** : Rechargé dès que la chance réelle change
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Probabilités à jour après un changement de chance, téléphone simulé (Galaxy A06)

### F118 · Duel qui commence pendant une éclosion, une fusion ou une Renaissance : caméra perdue

- **Emplacement** : Client/Controllers/HatchReveal, FusionFx, RenaissanceFx, AreneFx
- **Reproduction** : Être en file d'attente et lancer une éclosion
- **Cause** : La cinématique rendait la caméra normale en plein duel
- **Correction** : La cinématique s'arrête et l'arène reprend la vue de combat
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Duel lancé pendant une fusion puis pendant une éclosion : la caméra revient au duel, interface rendue à la fin

### F119 · Près des bords de la zone sauvage, le chemin de retour file à travers le décor

- **Emplacement** : Shared/Logic/CheminLumiere
- **Reproduction** : Courir avec un œuf le long du bord d'un biome
- **Cause** : Correction F86 appliquée sans limite de distance
- **Correction** : Le contournement de la base ne sert plus que dans le village
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Vérifié sur les quatre bases (cheminlumiere.spec)

### F122 · Introduction : consigne « Pose l'œuf » alors que l'œuf est perdu

- **Emplacement** : Shared/Logic/Introduction
- **Reproduction** : Ressortir du village avec le premier œuf et se faire prendre
- **Cause** : L'étape ne revenait en arrière que pendant la fuite
- **Correction** : L'introduction revient à « Vole un œuf »
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : introduction.spec

### F124 · Ornements de mutation décalés du dragon après un aller-retour

- **Emplacement** : Client/Controllers/MutationFx
- **Reproduction** : S'éloigner d'un dragon muté puis revenir
- **Cause** : Pose de repos mesurée de nouveau à chaque retour, sur un dragon en mouvement
- **Correction** : Pose mesurée une seule fois et gardée
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 23 ornements suivis, aller-retour de 600 studs : écart 0,000 stud (mesuré en jeu, Studio réduit)

### F125 · Éclosion à cheval sur le jour et la nuit : mauvais éclairage ensuite

- **Emplacement** : Client/Controllers/HatchReveal
- **Reproduction** : Faire éclore un œuf juste au changement jour/nuit
- **Cause** : L'éclairage du début de la scène était remis tel quel
- **Correction** : L'éclairage du moment est relu à la fin
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Éclosion à cheval sur la tombée de la nuit : éclairage de nuit gardé ensuite (mesuré en jeu, Studio réduit)

### F126 · À partir du biome 5, les particules restent celles du biome précédent

- **Emplacement** : Client/Controllers/Monde9Fx
- **Reproduction** : Traverser les biomes 4, 5, 6 à pied
- **Cause** : Le numéro du biome était retenu, pas l'effet réellement affiché
- **Correction** : Particules changées à l'entrée de chaque biome
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Biomes 4 à 12 traversés : chacun a ses particules (mesuré en jeu, Studio réduit)

### F127 · Qualité « Faible » sans effet sur la distance d'affichage des dragons

- **Emplacement** : Client/Controllers/Visuals
- **Reproduction** : Passer en qualité Faible
- **Cause** : Distances lues une seule fois au démarrage
- **Correction** : Relues à chaque passage
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : À 230 studs : 0 créature affichée en Faible, 7 en Élevé, changement immédiat (mesuré en jeu, Studio réduit)

### F128 · « Passer » pendant la Renaissance : caméra tirée vers la scène

- **Emplacement** : Client/Controllers/RenaissanceFx, HatchReveal
- **Reproduction** : Appuyer sur « Passer » au début de la scène
- **Cause** : L'animation de caméra continuait
- **Correction** : Animation coupée avant de rendre la caméra
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : « Passer » dès le début : caméra rendue derrière le joueur (mesuré en jeu, Studio réduit)

### F135 · « Quitter » de la piste affiché par-dessus toutes les fenêtres

- **Emplacement** : Client/Controllers/PisteFx
- **Reproduction** : Courir sur la piste et ouvrir n'importe quel menu
- **Cause** : Interface de la piste jamais masquée
- **Correction** : Masquée quand une fenêtre est ouverte
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Onze fenêtres ouvertes pendant l'entraînement (Audit_debutant_7) : pastille absente

### F139 · Un bandeau de notification recouvre la consigne de l'introduction

- **Emplacement** : Client/UI/Notifs
- **Reproduction** : Recevoir un bandeau pendant l'introduction
- **Cause** : Même place à l'écran
- **Correction** : Le bandeau passe sous la consigne
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Bandeau sous la consigne, PC et téléphones simulés

### F142 · Lézards : « Tous tes lézards travaillent » alors qu'il n'y en a aucun

- **Emplacement** : Client/UI/Ecrans/Lezards
- **Reproduction** : Ouvrir la fenêtre Lézards sans lézard
- **Cause** : Texte prévu pour une liste vide de lézards au repos
- **Correction** : Deux textes : aucun lézard, ou tous au travail
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Fenêtre sans lézard : texte juste, PC et téléphone simulé (iPhone 16 Pro)

### F144 · Arène, onglet « Équipe » : aspect de prototype

- **Emplacement** : Client/UI/Ecrans/Arene
- **Reproduction** : Ouvrir Arène, onglet Équipe
- **Cause** : Aucun portrait, liste coupée à gauche, textes collés au bord
- **Correction** : Cartes de dragon du reste du jeu, places avec portrait
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 10

### F147 · Téléphone : bouton des cadeaux coupé par le bas de l'écran

- **Emplacement** : Client/Controllers/CadeauxFx
- **Reproduction** : Rejoindre le jeu sur un téléphone
- **Cause** : Place fixe, 150 pixels sous le milieu de l'écran
- **Correction** : Il suit la colonne de gauche du HUD
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Téléphones, tablettes et télé simulés, planche 17

### F148 · Téléphone : « Voler » posé sur les fenêtres ouvertes

- **Emplacement** : Client/Controllers/VolFx
- **Reproduction** : Monter en selle, puis ouvrir Réglages
- **Cause** : Bouton jamais caché
- **Correction** : Caché dès qu'une fenêtre est ouverte
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : téléphone simulé (iPhone 16 Pro) et téléphone simulé (Galaxy A06)

### F150 · Téléphone : le tchat ne revient plus après la première fenêtre

- **Emplacement** : Client/UI/Hud
- **Reproduction** : Ouvrir puis fermer une fenêtre
- **Cause** : Interface reconstruite menu ouvert : « caché » retenu comme normal
- **Correction** : L'état d'origine est gardé, la reconstruction inutile est retirée
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : téléphone simulé (iPhone 16 Pro) : tchat revenu après chaque fenêtre

### F151 · Cadeaux du jour : cartes hors de l'écran

- **Emplacement** : Client/Controllers/CadeauxFx
- **Reproduction** : Ouvrir les cadeaux sur un téléphone
- **Cause** : Taille lue une seule fois, au démarrage
- **Correction** : Taille recalculée à chaque changement d'écran
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 17

### F155 · Téléphone : boutons de vol sur l'horloge, Monture et Réglages

- **Emplacement** : Client/Controllers/VolFx, Shared/Config/Vol
- **Reproduction** : Décoller sur un téléphone
- **Cause** : Places prévues pour une tablette
- **Correction** : Deux dispositions, refaites quand l'écran change de taille
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : téléphone simulé (Galaxy A06), téléphone simulé (iPhone 16 Pro) et tablette simulée (iPad)

### F157 · Index : la collection d'œufs bloquée à 12 / 15

- **Emplacement** : Client/UI/Ecrans/Index
- **Reproduction** : Trouver les douze œufs des biomes
- **Cause** : Trois œufs spéciaux, jamais donnés, étaient comptés
- **Correction** : Ils ne comptent que si le joueur en a un
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : « Œufs des biomes 0 / 12 », téléphone simulé (Galaxy A06)

### F161 · Atterrissage : la monture glisse encore de 66 studs

- **Emplacement** : Client/Controllers/VolFx, Shared/Config/Vol
- **Reproduction** : Toucher « Atterrir » et lâcher le joystick
- **Cause** : Freinage faible, et la descente relançait la monture
- **Correction** : Freinage doublé, la descente ne relance plus
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Atterrissage droit, relevé en jeu

### F162 · Vol arrêté net au-dessus de la statue du village

- **Emplacement** : Shared/Logic/VolMonture
- **Reproduction** : Planer au ras de la statue
- **Cause** : À moins de 3,5 studs d'un toit, la monture se posait d'office
- **Correction** : Elle ne se pose que lente et au ras du sol
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Passage au-dessus de la statue sans arrêt, relevé en jeu

### F168 · Téléphone avec un clavier branché : interface du PC

- **Emplacement** : Shared/Util/Appareil
- **Reproduction** : Brancher un clavier à un téléphone
- **Cause** : « Pas de clavier » servait de preuve
- **Correction** : Une seule règle pour tout le jeu, avec son test
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : Test appareil ; avant et après sur téléphone simulé (iPhone 16 Pro)

### F169 · Introduction au téléphone : titres et compte à rebours sur la consigne

- **Emplacement** : Client/Controllers/SensationsFx, IntroFx
- **Reproduction** : Faire l'introduction sur un téléphone
- **Cause** : Tailles et places fixes
- **Correction** : Placés dessous, à la taille de l'écran
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, téléphone simulé (Galaxy A06), planche 17

### F171 · Une seule erreur arrête l'horloge du HUD pour toute la partie

- **Emplacement** : Client/UI/Hud
- **Reproduction** : Jouer à la manette : bande d'aide vide
- **Cause** : Toutes les mises à jour dans le même fil
- **Correction** : Chacune dans son fil
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Bande d'aide remplie, télé simulée (Xbox)

### F174 · Duel au téléphone : fiche du joueur sous les boutons Roblox

- **Emplacement** : Client/Controllers/AreneFx
- **Reproduction** : Lancer un duel sur un téléphone
- **Cause** : Fiches à une place fixe
- **Correction** : Deux fiches égales entre ces boutons et le chrono
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Téléphone simulé (Galaxy A06), après correction, planche 13

### F176 · Roll : les probabilités couvrent le sac et la barre de menus

- **Emplacement** : Client/Controllers/SoclesFx
- **Reproduction** : Ouvrir « Probabilités » devant les socles
- **Cause** : Dépliées à gauche sans vérifier la place
- **Correction** : Elles remplacent le levier dans le même cadre
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : téléphone simulé (Galaxy A06) et télé simulée (Xbox), planches 17 et 18

### F178 · Au doigt, toucher « Adopter » tirait le levier

- **Emplacement** : Client/Controllers/SoclesFx
- **Reproduction** : Toucher « Adopter » devant le premier socle
- **Cause** : Les deux invites se chevauchaient
- **Correction** : Le levier n'a son invite qu'en face de lui
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Adoption au doigt, téléphone simulé (Galaxy A06)

### F180 · Panneau PRODUCTION : rangée du haut impossible à acheter au clavier

- **Emplacement** : Client/UI/Pupitres
- **Reproduction** : Se placer devant Habitats, appuyer sur E
- **Cause** : Une seule touche : la rangée du bas gagnait toujours
- **Correction** : R (ou Y) pour la rangée du haut
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Clavier et télé simulée (Xbox)

### F181 · Manette : Y adopte le lézard et fait aussi monter sur le dragon

- **Emplacement** : Client/UI/Hud
- **Reproduction** : Appuyer sur Y devant un socle
- **Cause** : Même touche pour deux actions
- **Correction** : L'invite passe d'abord
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : télé simulée (Xbox)

### F183 · Téléphone : la bulle de conseil prend le toucher d'une invite

- **Emplacement** : Client/UI/Tutoriel, Hud
- **Reproduction** : Toucher « Adopter » sous la bulle
- **Cause** : La bulle passait devant
- **Correction** : Elle s'efface tant qu'elle couvre une invite
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : téléphone simulé (Galaxy A06)

### F184 · Téléphone : « Voler » par-dessus le panneau du Roll

- **Emplacement** : Client/Controllers/SoclesFx
- **Reproduction** : Aller aux socles en selle
- **Cause** : Deux boutons au même endroit
- **Correction** : En selle, seules les invites restent
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : téléphone simulé (Galaxy A06)

### F185 · Téléphone : vue de travers après Accueil ou Sauvage

- **Emplacement** : Client/Controllers/Bienvenue
- **Reproduction** : Toucher « Sauvage »
- **Cause** : La caméra tactile de Roblox gardait son ancien cap
- **Correction** : Une image en mode libre la fait repartir du bon cap
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : téléphone simulé (Galaxy A06)

### F186 · Rebirth : panneau du Roll, cadeau et joystick par-dessus la scène

- **Emplacement** : Client/Controllers/Scene, RenaissanceFx
- **Reproduction** : Faire un Rebirth au téléphone
- **Cause** : Seul le HUD était caché
- **Correction** : Un module commun cache et rend l'interface pour toutes les scènes
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, téléphone simulé (Galaxy A06)

### F191 · Duel classé : partir juste après la fin efface le résultat

- **Emplacement** : ServerScriptService/Server/Services/ArenaService
- **Reproduction** : Quitter dans les 2,5 s après la dernière manche
- **Cause** : Résultat écrit après la sauvegarde du départ
- **Correction** : Résultat appliqué avant la sauvegarde
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Test arene_serveur (échec vérifié sur l'ancien code)

### F192 · Retour d'absence : les orbes du collecteur perdent leur valeur

- **Emplacement** : ServerScriptService/Server/Services/OfflineService
- **Reproduction** : Retirer ses dragons, quitter, revenir
- **Cause** : Tout était vendu au prix des dragons posés aujourd'hui
- **Correction** : Les anciennes orbes gardent leur valeur et partent d'abord
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Test absence (échec vérifié sur l'ancien code)

### F193 · Touche maintenue devant une invite : la monture décolle aussi

- **Emplacement** : Client/Controllers/VolFx
- **Reproduction** : En selle, maintenir F devant un socle
- **Cause** : Même touche pour deux actions
- **Correction** : L'invite à maintenir passe d'abord
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Au clavier ; manette relue seulement

### F195 · Une éclosion part sous le résultat d'un duel

- **Emplacement** : Client/Controllers/Scene, HatchReveal
- **Reproduction** : Un œuf éclot à la fin d'un duel
- **Cause** : Le résultat reste jusqu'à 12 s après le duel
- **Correction** : L'éclosion attend que le résultat soit fermé
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC 1366 : éclosion juste après « Continuer »

### F199 · « Fusionner » passe devant « Lézards actifs »

- **Emplacement** : ServerScriptService/Server/World/WorldBuilder
- **Reproduction** : Se placer devant le panneau PRODUCTION
- **Cause** : Autel de fusion trop près du panneau
- **Correction** : Invite de l'autel éloignée
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : Test basereference ; panneau essayé au clavier

### F202 · Tablette : panneau du Roll sur la moitié d'« Améliorer »

- **Emplacement** : Client/Controllers/SoclesFx
- **Reproduction** : Aller aux socles sur une tablette
- **Cause** : Largeur fixe
- **Correction** : Il prend la place à droite de la barre
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : tablette simulée (iPad), avant et après, planche 18

### F206 · Poursuite sans fin d'un voleur parti vers le fond

- **Emplacement** : Shared/Logic/GuardianChase
- **Reproduction** : Voler un œuf et fuir vers le biome suivant
- **Cause** : Le gardien s'arrête à sa frontière sans abandonner
- **Correction** : Il abandonne 60 studs plus loin, choisit un autre voleur et repart au retour
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : Test guardianchase ; en jeu : abandon à 64 studs, complice poursuivi aussitôt, chasse reprise au retour

### F208 · Duel : choix, combat et résultat d'aspect prototype

- **Emplacement** : Client/Controllers/AreneFx
- **Reproduction** : Lancer un duel
- **Cause** : Aplats de couleur, seulement des noms
- **Correction** : Portraits, boutons en relief, recharge en cercle
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 13

### F215 · Montures : harnais gratuit promis à tous les dragons

- **Emplacement** : Client/UI/Donnees, Ecrans/Montures
- **Reproduction** : Choisir un autre dragon que le premier
- **Cause** : Règle du premier dragon affichée pour tous
- **Correction** : « Il te faudra aussi une selle qui lui va »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 19

### F217 · Réponses « À savoir » retenues jusqu'à la fermeture du menu

- **Emplacement** : Client/UI/Notifs
- **Reproduction** : Toucher « Incuber » loin des incubateurs
- **Cause** : Seules certaines annonces passaient
- **Correction** : Une réponse à un geste s'affiche tout de suite
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC, planche 11

### F218 · Trois dialogues de choix sans croix

- **Emplacement** : Client/UI/Fenetre, Fusion, Dragons, Compagnons
- **Reproduction** : Ouvrir « Choisis le deuxième dragon »
- **Cause** : Il fallait toucher le fond, sans le savoir
- **Correction** : Croix ajoutée ; B ferme aussi
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC, téléphone et télé simulés, planches 11, 17, 18 et 19

### F222 · Sac : des boules blanches à la place des orbes

- **Emplacement** : Client/UI/Ecrans/Sac
- **Reproduction** : Récolter des orbes, ouvrir le Sac
- **Cause** : Image prévue pour être teintée, jamais teintée
- **Correction** : Icône d'orbe du reste du jeu
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après avec de vraies orbes récoltées, planches 10 et 19 ; téléphone simulé, planche 17

### F224 · Nuit : promesse de retour fausse avec un œuf en main

- **Emplacement** : Zone sauvage, tombée de la nuit
- **Reproduction** : Voler un œuf juste avant la nuit, puis attendre
- **Cause** : Le même message partait à tous les joueurs
- **Correction** : Message à part : continue à courir vers le village
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Œuf en main à la tombée de la nuit : « Continue à courir », PC

### F225 · « Apprends à voler » : la bulle disparaît une fois en selle

- **Emplacement** : Bulle de conseil
- **Reproduction** : Passer l'introduction, puis monter sur le dragon
- **Cause** : Sans cible à montrer, toute l'aide était cachée
- **Correction** : La bulle reste et son bouton devient « Décoller ! »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Bulle « Décoller ! » en selle, téléphone simulé, planche 17

### F226 · Selles : « Plané Oui / Non » ne sert plus à rien

- **Emplacement** : Menu Dragons, onglet Selles
- **Reproduction** : Comparer deux selles
- **Cause** : Vieille règle, plus lue par le jeu
- **Correction** : Afficher le vrai bonus de vitesse en vol
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Onglet Selles, planche 11

### F227 · Duel : touche « Q » fausse sur un clavier français

- **Emplacement** : Arène, boutons d'action
- **Reproduction** : Faire un duel en AZERTY ou à la manette
- **Cause** : Noms des touches écrits en dur
- **Correction** : Lire la vraie touche ; B, X, Y à la manette
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Duel au clavier français : A, E, Espace, PC

### F229 · « Bien joué » : le texte sort de sa pastille verte

- **Emplacement** : Haut de l'écran
- **Reproduction** : Finir un conseil au titre long
- **Cause** : Pastille de largeur fixe
- **Correction** : Largeur calculée d'après le texte
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Titre le plus long, téléphone simulé (Galaxy A06) : pastille 242 pixels, texte 201

### F255 · Duel à la manette : impossible de choisir son dragon

- **Emplacement** : Arène, choix et écran de fin
- **Reproduction** : Lancer un duel à la manette
- **Cause** : Aucun bouton n'était sélectionné
- **Correction** : Sélectionner le premier dragon, puis « Continuer »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : télé simulée (Xbox)

### F257 · Reconnexion : les orbes au-delà de 60 disparaissent

- **Emplacement** : Collecteur, retour en jeu
- **Reproduction** : Quitter avec plus de 60 orbes, puis revenir
- **Cause** : Le plafond de 60 coupait aussi les orbes déjà gagnées
- **Correction** : Le plafond ne vise plus que l'absence
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Test offline

### F258 · Roll : prix d'adoption périmé après une Renaissance

- **Emplacement** : Socles du Roll
- **Reproduction** : Tirer un lézard, faire un Rebirth, lire la plaque
- **Cause** : Prix écrit une seule fois, à la révélation
- **Correction** : Plaque et touche F suivent les Renaissances
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Plaque et invite avant et après un Rebirth, PC

### F261 · Équipe complète : habitat vidé sans avertir, compagnon perdu

- **Emplacement** : Écran Compagnons
- **Reproduction** : Avec 3 compagnons, en choisir un autre
- **Cause** : Remplacement fait avant l'avertissement
- **Correction** : Avertir d'abord ; même espèce : prendre sa place
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : « Emmener Galopin des Brises ? », PC

### F262 · Force : « Œuf porté sans ralentir » annonce un poids faux

- **Emplacement** : Écran Améliorations, carte Force
- **Reproduction** : Force niveau 14, porter un œuf Gros
- **Cause** : Le texte oubliait le ralenti dû à la taille
- **Correction** : Afficher le vrai ralenti d'un œuf Gros
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Carte Force, PC

### F263 · Carte d'éclosion : chiffres plus bas que la fiche du dragon

- **Emplacement** : Carte d'éclosion
- **Reproduction** : Au Rebirth 10, éclore puis ouvrir la fiche
- **Cause** : Valeurs brutes, sans les bonus du joueur
- **Correction** : Même calcul que la fiche du dragon
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Carte d'éclosion et fiche du dragon : mêmes chiffres, PC

### F272 · Qualité « Auto » : le niveau monte et descend sans fin

- **Emplacement** : Réglages graphiques, mode Auto
- **Reproduction** : Appareil à 45 images/s en Élevé, 60 en Moyen
- **Cause** : Le jeu oubliait que le niveau n'avait pas tenu
- **Correction** : Attendre 4 fois plus avant de réessayer
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Test graphismes

### F284 · Colisée : l'herbe et les pavés scintillent pendant les duels

- **Emplacement** : Colisée, autour de la piste
- **Reproduction** : Lancer un duel et regarder autour de la piste
- **Cause** : Herbe et pavés exactement à la même hauteur
- **Correction** : Pavés remontés de 0,1
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12, Studio affiché ; planche 27c

### F299 · Grands disques d'or en l'air sur les habitats fermés

- **Emplacement** : Les 4 bases, habitats 3 à 8
- **Reproduction** : Faire 3 Rebirths, regarder les habitats fermés
- **Cause** : Les anneaux suivent la hauteur des nids surélevés
- **Correction** : Anneaux posés au sol
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12, Studio affiché ; planche 27c

### F302 · Boutons du jeu coupés derrière une fenêtre ouverte

- **Emplacement** : Toutes les fenêtres, écrans 16/9 et téléphone
- **Reproduction** : Ouvrir Selles : « Rebirt » et « onture » dépassent du cadre
- **Cause** : L'interface de jeu restait entière derrière la fenêtre
- **Correction** : Une zone touchée par la fenêtre s'efface ; les autres restent
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC, téléphone, tablette et télé simulés, planches 10, 17 et 18

### F304 · Cadeau du jour : petit bouton sans nom, fenêtre dans l'ancien style

- **Emplacement** : Colonne de gauche, fenêtre des cadeaux
- **Reproduction** : Finir l'introduction, ouvrir les cadeaux
- **Cause** : Écran fait avant la nouvelle interface
- **Correction** : Case « Cadeau » comme les autres, à droite d'Arène si la place manque ; fenêtre refaite avec le cadre du jeu
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planches 10, 18 et 19 ; cadeau vraiment récupéré sur PC et téléphone simulé

### F305 · Scènes : « Continuer » sous les rayons, « Passer » coupé, boutons trop petits au doigt

- **Emplacement** : Éclosion, fusion, Rebirth
- **Reproduction** : Faire éclore un œuf sur téléphone
- **Cause** : Ordre d'affichage commun à toute la scène ; hauteur calculée pour un grand écran
- **Correction** : Boutons du jeu devant les rayons ; 42 pixels de haut au moins sur téléphone (28 avant)
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planches 17 et 19

### F307 · Duel : noms et attaques coupés sur les cartes de choix

- **Emplacement** : Arène, PC, téléphone et télé
- **Reproduction** : Choisir Croc-Venin : la carte affiche « 3. »
- **Cause** : Texte ajusté à une taille, affiché à une autre ; cartes trop étroites
- **Correction** : Texte mesuré à sa taille finale, cartes plus larges, écriture d'au moins 12 pixels sur téléphone
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planches 13 et 17 ; tous les textes tiennent dans leur cadre

### F308 · Roll : panneau d'ancien style, chances difficiles à comparer, « Objectif » dessous

- **Emplacement** : Socles des lézards
- **Reproduction** : S'approcher du levier, ouvrir les probabilités
- **Cause** : Panneau fait avant la nouvelle interface ; deux façons d'écrire une chance
- **Correction** : Panneau refait, une ligne par rareté, « Objectif » caché pendant ce temps
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planches 11, 17 et 18

### F310 · Un arbre ou un mur passe devant la caméra et cache tout l'écran

- **Emplacement** : Prairie et forêt, porte-crâne des bases, gradins du Colisée
- **Reproduction** : Courir sous les arbres de la prairie avec un œuf
- **Cause** : Décor sans collision : la caméra de Roblox ne le voit pas
- **Correction** : Ce qui passe entre la caméra et le joueur devient presque transparent, puis revient ; gradins et torches cachés côté caméra pendant un duel
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12, Studio affiché : le crâne et les arbres s'effacent devant le joueur ; yeux et runes suivent depuis le lot 23 ; revérifié en jeu après la retouche des maillages (cerisier, piton d'un nid perché)

### F311 · Poursuite : titre sur la tête du gardien, voile rouge sur les boutons, deux consignes à la fois

- **Emplacement** : Vol d'un œuf
- **Reproduction** : Voler un œuf et regarder l'écran
- **Cause** : Chaque effet s'affichait au centre, sans tenir compte des autres
- **Correction** : Titre du gardien en bas, voile sous les boutons, une seule consigne, jauge cachée quand le gardien est loin
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Interface finale, planche 09

### F312 · Introduction : « Suis le chemin doré », mais on ne le voit pas

- **Emplacement** : Base, pelouse et village
- **Reproduction** : Commencer une partie et chercher le chemin
- **Cause** : Ruban posé au ras du sol, caché par les pavés et l'herbe
- **Correction** : Ruban et flèches relevés au-dessus des pavés
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12, Studio affiché, pendant deux vraies poursuites ; planche 27b

### F313 · L'œuf à voler est caché dans un gros œuf de décor

- **Emplacement** : Les 48 nids
- **Reproduction** : Regarder un nid de près avant de voler l'œuf
- **Cause** : Le modèle du nid contenait déjà un œuf, plus gros que celui à voler
- **Correction** : Œuf de décor remplacé par un coussin ; l'œuf à voler est posé dessus
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12, Studio affiché : l'œuf à voler se voit seul dans la plupart des nids ; derniers œufs de décor retirés au lot 23

### F314 · Plaques presque noires sur les chemins, troncs noirs, bord du pavage en dents de scie

- **Emplacement** : Biomes 2, 4 et 10 (chemins), forêt (troncs), biomes 9 et 12 (pavage)
- **Reproduction** : Traverser la forêt à pied
- **Cause** : Couleurs sombres écrasées à l'import des modèles ; rangées de pavés décalées
- **Correction** : Huit modèles recolorés, 48 rangées de pavés réalignées
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12, Studio affiché ; dernières pièces trop sombres recolorées au lot 23

### F316 · Un dragon rappelé, éclos ou fusionné prenait l'habitat du premier dragon pendant qu'on le montait

- **Emplacement** : Base ; compagnons, éclosion, fusion
- **Reproduction** : Monter le premier dragon, puis rappeler un compagnon avec une base pleine
- **Cause** : La place quittée par le premier dragon n'était pas gardée
- **Correction** : Cette place reste réservée ; l'autre dragon attend dans le menu Dragons et le joueur est prévenu
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : tests/transactions.spec.luau ; en jeu : compagnon en réserve, premier dragon revenu chez lui à la descente

### F317 · Base pleine : en changeant de compagnon, un habitat restait vide et l'ancien compagnon en réserve

- **Emplacement** : Menu Dragons, Compagnons
- **Reproduction** : Base pleine, trois compagnons ; en remplacer un
- **Cause** : Deux demandes séparées : la première ne trouvait aucune place
- **Correction** : Une seule demande d'échange, traitée d'un coup par le serveur
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : tests/transactions.spec.luau ; échange fait à l'écran, une seule notification

### F318 · Voleur arrêté derrière la frontière du fond : la poursuite ne finissait pas

- **Emplacement** : Fond des 12 biomes
- **Reproduction** : Voler un œuf, s'arrêter 14 à 60 studs derrière la frontière
- **Cause** : Distance d'abandon plus grande que la portée du gardien
- **Correction** : Distance calculée avec la taille du gardien : il laisse un voleur qu'il ne peut plus attraper
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : tests/guardianchase.spec.luau, 12 biomes ; en jeu, biome 1 : poursuite finie 26 studs derrière la frontière

### F321 · Panneau du Roll et bouton « Quitter » cliquables par-dessus « Cadeaux du jour »

- **Emplacement** : Base
- **Reproduction** : Ouvrir le cadeau près du levier du Roll
- **Cause** : Cette fenêtre n'était pas comptée comme ouverte
- **Correction** : Ils s'effacent, puis reviennent
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu en jeu près du levier

### F322 · Téléphone : « Cadeaux du jour » se fermait et se rouvrait tout seul

- **Emplacement** : Interface, téléphone
- **Reproduction** : Ouvrir le cadeau au téléphone
- **Cause** : Un changement de la bande du haut refaisait toute l'interface
- **Correction** : Pas de reconstruction tant que la fenêtre est ouverte
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Téléphone simulé : même fenêtre pendant 5 s

### F325 · Marais : passerelle et lanternes effacées d'un bout à l'autre

- **Emplacement** : Biomes 4 et 10
- **Reproduction** : Marcher sur la passerelle
- **Cause** : Un seul modèle de 247 studs : l'effacement du décor le prenait en entier
- **Correction** : Passerelle et pièces de moins de 4 studs de haut exclues
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : tests/formedecor.spec.luau ; en jeu : aucun effacement sur toute la marche

### F333 · Menu Dragons : choisir un dragon figeait le jeu et faisait clignoter la liste

- **Emplacement** : Menu Dragons, Collection
- **Reproduction** : 60 dragons ; toucher une carte
- **Cause** : Toute la fenêtre était refaite pour changer la fiche
- **Correction** : Seule la fiche est refaite ; la liste ne bouge plus
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Une image de 92 ms avant, 22 à 30 ms après (PC)

### F334 · L'habitat gardé au premier dragon était encore proposé, et donné, à un autre

- **Emplacement** : Éclosion, menu Dragons
- **Reproduction** : Monter le premier dragon, puis poser un autre dragon
- **Cause** : L'écran et la demande « Poser » ne savaient pas que la place était gardée
- **Correction** : La place gardée n'est plus proposée, et le serveur la refuse
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : tests/transactions.spec.luau ; en jeu : « L'habitat vide attend le dragon que tu montes » ; planche 21

### F336 · Changer un rôle en plein vol faisait tomber le joueur

- **Emplacement** : Menu Dragons, Montures et Compagnons
- **Reproduction** : En vol, changer le rôle du dragon monté ou le remplacer
- **Cause** : Seul le changement de monture était refusé en vol
- **Correction** : Refusé dans tous les cas, avec « Descends d'abord de ton dragon »
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : tests/transactions.spec.luau ; refus vus en jeu

### F337 · Premier dragon compagnon, monté puis descendu : deux rôles à la fois, bonus perdu

- **Emplacement** : Base ; compagnons
- **Reproduction** : Choisir le premier dragon comme compagnon, le monter, descendre
- **Cause** : La descente lui redonnait un habitat sans regarder son rôle
- **Correction** : Il reste compagnon ; une sauvegarde déjà touchée se répare au chargement, sans perdre de dragon
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : tests/transactions.spec.luau, tests/profileschema.spec.luau ; vu en jeu

### F339 · « Recherche d'un adversaire » restait par-dessus les fenêtres et les scènes

- **Emplacement** : Arène, partout
- **Reproduction** : Lancer une recherche, ouvrir « Cadeaux du jour »
- **Cause** : Ce bandeau ne savait pas qu'une fenêtre avait tout l'écran
- **Correction** : Il s'efface, puis revient ; la recherche continue
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu en jeu avec le cadeau du jour

### F340 · « Recherche d'un adversaire » cachait la carte de risque du nid et deux annonces

- **Emplacement** : PC, tablette, télé
- **Reproduction** : Chercher un adversaire, s'approcher d'un nid
- **Cause** : Tous se posaient à la même hauteur
- **Correction** : Ils se posent sous le bandeau
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Carte du nid, œuf rare et « Bien joué » vus sous le bandeau ; planche 21

### F341 · Changer de commande pendant l'éclosion effaçait la consigne de l'introduction

- **Emplacement** : Introduction
- **Reproduction** : Toucher une manette pendant la première éclosion
- **Cause** : Le bandeau refait copiait l'état éteint de l'ancien
- **Correction** : Son état vient de l'étape en cours
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Interface refaite pendant l'éclosion : la consigne revient

### F344 · Montures, Compagnons et filtres : le jeu se figeait avec beaucoup de dragons

- **Emplacement** : Fenêtres à cartes
- **Reproduction** : 60 dragons ; ouvrir « Montures » ou changer de filtre
- **Cause** : Toutes les cartes étaient dessinées dans la même image
- **Correction** : Une seule liste pour sept écrans : elle dessine ce qu'on voit, puis la suite (`Commun.liste`)
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Montures 128 → 56 ms, Compagnons 132 → 39 ms, filtres 157 → 66 ms ; 200 dragons sur Galaxy A06 simulé : 73 ms, aucune case vide

### F345 · iPad : les cartes de « Compagnons » et de « Fusion » dépassaient de leur cadre

- **Emplacement** : Fenêtres Compagnons et Fusion, iPad
- **Reproduction** : Ouvrir « Compagnons » sur un iPad
- **Cause** : Largeur des cartes calculée sur la hauteur seulement
- **Correction** : Elle tient compte aussi de la place en largeur
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : iPad 9e et 10e génération simulés : rien ne dépasse ; planche 22

### F348 · « Habitat libre : poser ici » proposé pour le dragon que l'on monte

- **Emplacement** : Base
- **Reproduction** : Monter le premier dragon devant un habitat libre
- **Cause** : L'invite ne regardait pas quel dragon attendait
- **Correction** : Invite réservée aux dragons vraiment en attente
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : En jeu : en selle, aucune invite « Poser »

### F349 · Changer de selle ou utiliser une fiole en plein vol faisait tomber le joueur

- **Emplacement** : Menus Selles et Fioles
- **Reproduction** : En vol, changer de selle
- **Cause** : Le dragon était recréé sous le joueur
- **Correction** : Refusé en vol, avant de rien changer ni consommer
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : tests/transactions.spec.luau ; en jeu : « Descends d'abord de ton dragon », selle et fiole intactes

### F352 · L'aperçu 3D du dragon disparaissait quand l'interface se refaisait menu ouvert

- **Emplacement** : Fenêtres à aperçu 3D
- **Reproduction** : Menu Dragons ouvert, changer de commande
- **Cause** : L'aperçu était détruit avec l'ancienne fenêtre
- **Correction** : Il est mis de côté puis rendu à la nouvelle fenêtre
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Interface refaite deux fois menu ouvert : l'aperçu reste

### F353 · Manette : plus rien de sélectionné après avoir fermé la grande carte

- **Emplacement** : Fenêtres à cartes, manette
- **Reproduction** : Ouvrir la grande carte d'un dragon, la fermer
- **Cause** : La sélection n'était pas rendue
- **Correction** : Elle revient sur la carte d'où l'on vient
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Xbox simulée : retour sur la bonne carte ; appui réel sur une manette non essayé

### F357 · Les menus saccadaient en s'ouvrant et en se fermant

- **Emplacement** : Toutes les fenêtres
- **Reproduction** : 60 dragons ; ouvrir puis fermer « Dragons »
- **Cause** : La fenêtre grandissait : tous ses textes étaient recalculés à chaque image ; à la fermeture, elle était supprimée d'un bloc
- **Correction** : Elle glisse au lieu de grandir ; fermée, elle est cachée tout de suite puis supprimée par petits paquets
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Meilleure ouverture 114 → 73 ms, meilleure fermeture 99 → 34 ms (PC chargé, 60 dragons ; interface seulement)

### F358 · Téléphone : titres de fenêtres et haut d'« Index » sous les boutons de Roblox

- **Emplacement** : Cadeaux, petites fenêtres, écran de jeu
- **Reproduction** : Petit téléphone simulé, ouvrir « Cadeaux du jour »
- **Cause** : La place prise par ces boutons n'était pas comptée
- **Correction** : Titres et colonnes commencent après eux
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Galaxy A06 et iPhone 7 simulés ; planche 25

### F359 · Écran tactile : le panneau du Roll couvrait le bouton de saut

- **Emplacement** : Base, devant le levier
- **Reproduction** : S'approcher du levier avec un téléphone
- **Cause** : Panneau posé dans le même coin que ce bouton
- **Correction** : Il se pose au-dessus, selon la taille de l'écran
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Galaxy A06, Redmi Pad et iPad 10 simulés ; planche 25

### F370 · Manette : plus rien de sélectionné dans une petite fenêtre

- **Emplacement** : Améliorations, « Détails »
- **Reproduction** : Xbox simulée, ouvrir « Détails » deux fois
- **Cause** : Le bouton « Fermer » écrit en toutes lettres était écarté comme la croix
- **Correction** : Seule la croix est écartée ; elle reste le dernier choix
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Xbox simulée : « Fermer » est entouré d'or ; vraie manette à essayer ; planche 26c

### F371 · « Passer (B) » ne passait rien pendant la fusion

- **Emplacement** : Fusion, accueil, éclosion, Rebirth
- **Reproduction** : Fusionner, appuyer sur B ou retour arrière
- **Cause** : Chaque scène écoutait ses propres touches ; deux les avaient oubliées
- **Correction** : Une seule règle pour toutes : la touche passe la scène, puis ferme la carte ; rien ne réagit derrière
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC, retour arrière : éclosion, fusion et Rebirth passés, fenêtre gardée ; vraie manette à essayer

### F372 · Le nom du gardien n'apparaissait jamais si un menu était ouvert

- **Emplacement** : Entrée du repaire d'un gardien
- **Reproduction** : Ouvrir l'Index, entrer dans le repaire, fermer l'Index
- **Cause** : La présentation était abandonnée dès qu'elle voyait une fenêtre
- **Correction** : Elle attend la fermeture, vingt secondes au plus
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC, biome 3 : « Gardien du désert · Dunacier » arrive après la fermeture

### F373 · Une fiole pouvait remplacer une meilleure mutation

- **Emplacement** : Sac, fioles
- **Reproduction** : Utiliser une fiole d'Or sur un dragon Astral
- **Cause** : Seule la même mutation était refusée
- **Correction** : Refusée si la mutation du dragon est égale ou plus forte ; la fiole est gardée
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : Toutes les paires testées ; en jeu, fiole d'Or refusée sans être consommée

### F376 · « Incuber » restait vert loin des incubateurs

- **Emplacement** : Incubateurs, « Mes œufs »
- **Reproduction** : Ouvrir « Mes œufs » dans la zone sauvage
- **Cause** : Le bouton ne regardait ni la distance ni les places
- **Correction** : Il dit ce qui est possible : « Incuber », « Incubateurs occupés », « Approche-toi… » ou « Aller aux incubateurs »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : iPhone 7 simulé et PC ; planches 26b et 26c

### F377 · Améliorer un explorateur : bouton vert sans l'argent

- **Emplacement** : Lézards, explorateurs
- **Reproduction** : Choisir un explorateur avec 10 pièces
- **Cause** : Ce bouton ne suivait pas la règle des achats
- **Correction** : Gris, avec « Il te manque… »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : iPhone 7 simulé

### F381 · Le bouton payant « Vitesse » ne correspondait à aucune ligne

- **Emplacement** : Dragons
- **Reproduction** : Lire la fiche d'un dragon
- **Cause** : La ligne s'appelait « Temps par orbe »
- **Correction** : « Vitesse · 3,0 s par orbe » : le même mot que le bouton
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC, téléphone, tablette et télé simulés ; planche 26b

### F382 · Petit téléphone : le bonus des compagnons était caché

- **Emplacement** : Compagnons
- **Reproduction** : iPhone 7 simulé, ouvrir « Compagnons »
- **Cause** : Les trois places prenaient la moitié de la fenêtre
- **Correction** : Places en bandeau : une rangée entière de cartes se voit, bonus compris
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : iPhone 7 et Galaxy A06 simulés ; planche 26c

### F383 · Force : « Piste 0 % » ne disait pas quoi faire

- **Emplacement** : Améliorations
- **Reproduction** : Lire la carte « Force »
- **Cause** : Un pourcentage à la place d'une action
- **Correction** : « S'entraîner · 0 % », avec une phrase
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC et télé simulée ; planche 26b

### F384 · « Astral » et « Spectral » : famille ou mutation ?

- **Emplacement** : Selles, Montures, Dragons
- **Reproduction** : Lire les dragons acceptés par la Selle Ondine
- **Cause** : Deux mots servent aux deux
- **Correction** : Le mot « Famille » est toujours écrit
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC ; planche 26b

### F385 · Index : deux biomes voisins ont le même dessin d'œuf

- **Emplacement** : Index, Œufs
- **Reproduction** : Comparer Désert oublié et Terres volcaniques
- **Cause** : Un dessin par famille d'œufs, c'est voulu
- **Correction** : Le numéro du biome est écrit sous chaque œuf
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : iPad 10 et iPhone 7 simulés

### F399 · Orbes du collecteur marron, eau trouée

- **Emplacement** : Bases, collecteur
- **Reproduction** : Remplir le collecteur et le regarder de près
- **Cause** : Coque en verre qui prend la couleur de l'eau ; cœur lumineux resté à l'origine du monde
- **Correction** : Coque lisse, cœur ambré soudé au centre, bassin refait
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance, base complète, orbes en vol ; planche 28a

### F400 · Bornes des habitats fermés : rectangles rose vif

- **Emplacement** : Bases, habitats
- **Reproduction** : Regarder un habitat fermé
- **Cause** : Sceau au néon sans dessin
- **Correction** : Runes sobres gravées
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance

### F401 · Feuillage rose granuleux

- **Emplacement** : Village, bases
- **Reproduction** : S'approcher d'un cerisier
- **Cause** : Matière « herbe » sur une boule rose
- **Correction** : Feuillage lisse
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance : arches en vraies fleurs

### F402 · Toits des tours en dents ou en disques empilés

- **Emplacement** : Bases, Colisée
- **Reproduction** : Regarder les tours
- **Cause** : Cônes imités avec des blocs
- **Correction** : Vraie forme de cône, tuiles
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance

### F404 · 337 000 triangles pour les seules sculptures d'une base

- **Emplacement** : Bases
- **Reproduction** : Compter les triangles d'une base complète
- **Cause** : Même modèle détaillé pour une griffe de 3 studs et une statue de 17
- **Correction** : Versions légères sous 10 studs : tête 19 774 → 3 656, griffe 4 980 → 820
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Mesuré le 24/12, Studio affiché : 607 000 → 491 000 triangles vus des incubateurs, 482 000 → 380 000 dans une base complète ; 60 images par seconde

### F405 · Fleurs et mâts plantés sur les allées

- **Emplacement** : Village
- **Reproduction** : Marcher de la base 3 à la place
- **Cause** : Placement en cercle sans regarder les allées
- **Correction** : Allées libres ; l'avenue de l'arène touche la place
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance ; planche 28a

### F406 · Lanternes noires, éteintes même la nuit

- **Emplacement** : Village
- **Reproduction** : Regarder une lanterne de nuit
- **Cause** : Modèle sans verre ni lumière propre
- **Correction** : Verre ambré allumé, lanternes moins nombreuses et mieux placées
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance, de jour et de nuit ; planche 28a

### F407 · Classements : dos vide, titres collés, trophées en boules

- **Emplacement** : Village
- **Reproduction** : Faire le tour d'un panneau
- **Cause** : Pièces provisoires
- **Correction** : Tentures au dos, contour sombre des titres, vraies coupes
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance ; planche 28a

### F408 · Colisée : rectangles noirs sur le mur, trône en bloc jaune, encoches des gradins

- **Emplacement** : Colisée
- **Reproduction** : Faire le tour du Colisée
- **Cause** : Géométrie de prototype
- **Correction** : Arcades en plein cintre, trône sculpté, crocs, herses et gradins refaits
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance ; planche 28a

### F414 · Cascades en escalier de blocs bleus

- **Emplacement** : Biomes 1, 2, 4, 5, 6, 8, 9, 12
- **Reproduction** : Regarder une cascade
- **Cause** : Empilement de pavés dans la maquette
- **Correction** : Nappes courbes, écume à la base ; nuages sous les chutes du palais
- **Statut** : programmé · synchronisé
- **Preuve** : Vu le 24/12, 3e séance : bonnes nappes, mais des disques d'écume suspendus aux biomes 9 et 12. Nouvelle chute au lot 25, 30 en place en jeu ; Image calculée ; à regarder dans Roblox ; planche 29g

### F415 · Étangs, marais et lave sans rive

- **Emplacement** : Biomes 1, 3, 4, 6, 10
- **Reproduction** : Regarder le bord de l'eau
- **Cause** : Surface posée à plat, bord en dents de scie
- **Correction** : Un plan par rive, berges de pierre et de roseaux
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance ; planche 29c

### F416 · Ailes de deux gardiens en néon uni

- **Emplacement** : Biomes 7 et 11
- **Reproduction** : Regarder Fulgurion ou Abyssal
- **Cause** : Membrane entière en néon
- **Correction** : Voile translucide où les os se lisent
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance : plus de contour à travers la membrane, qui reste d'un bleu très vif

### F417 · Biome 9 aveuglant, nuages opaques au biome 12

- **Emplacement** : Biomes 9 et 12
- **Reproduction** : Traverser en plein jour
- **Cause** : Sol blanc pur ; nuages bleu nuit
- **Correction** : Sol et exposition adoucis ; nuages clairs
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance ; planche 29c

### F418 · Sphinx noyé dans le rocher du nid perché

- **Emplacement** : Biome 3
- **Reproduction** : Regarder le temple depuis le nid
- **Cause** : Le nid perché a été ajouté sur le sphinx de droite
- **Correction** : Sphinx de droite retiré
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Suite `decorbiomes` : aucun décor dans un nid, un gardien ou le chemin

### F419 · Titres des portes dédoublés vus de biais

- **Emplacement** : Portes des biomes
- **Reproduction** : Regarder « Prairie enchantée » depuis la base
- **Cause** : Lettres au néon épaisses d'un demi-stud
- **Correction** : Lettres fines, blanc adouci
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance ; planche 28b

### F421 · Vol d'un œuf : deux œufs côte à côte, sol brûlé en jaune

- **Emplacement** : Nids
- **Reproduction** : Voler un œuf légendaire
- **Cause** : Copie d'animation à côté du vrai œuf ; projecteur au sol
- **Correction** : Un seul œuf visible, halo sur l'œuf seulement
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Bancs `sensations` et `transport` ; mesuré en jeu : un seul œuf visible pendant le vol ; lumière du nid à regarder

### F422 · La carte « Transport » décrivait un autre œuf

- **Emplacement** : Écran de jeu
- **Reproduction** : Voler un œuf avec d'autres œufs en réserve
- **Cause** : La carte lisait le dernier œuf du sac
- **Correction** : Elle lit l'œuf porté
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : Banc automatique ; vu en jeu : la carte décrit bien l'œuf volé

### F423 · L'œuf porté cachait l'horizon

- **Emplacement** : Transport à pied
- **Reproduction** : Courir avec un gros œuf
- **Cause** : Œuf posé trop haut au-dessus de la tête
- **Correction** : Abaissé selon sa taille ; un « Gros » cache encore une petite partie du ciel
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Banc automatique ; mesuré en jeu : bas de l'œuf 1,2 stud au-dessus du centre de la tête ; image à regarder

### F424 · Jauge de poursuite illisible devant les arbres

- **Emplacement** : Poursuite
- **Reproduction** : Fuir devant un feuillage
- **Cause** : Texte vert sans contour
- **Correction** : Cadre sombre et contour
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu en jeu pendant une vraie poursuite : texte cerné sur cadre sombre, lisible devant les arbres

### F427 · Fusion : dragons cachés, panneau « Production » derrière la carte

- **Emplacement** : Fusion
- **Reproduction** : Fusionner deux dragons
- **Cause** : Griffes et éclats devant la caméra ; panneaux de la base laissés allumés
- **Correction** : Dragons tournés vers la caméra, éclats réduits, panneaux masqués, portrait aux couleurs de la mutation
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance ; planche 28c ; 54,5 images par seconde (49,7 avant)

### F428 · Deux scènes pouvaient se chevaucher

- **Emplacement** : Éclosion, fusion, Rebirth
- **Reproduction** : Poser un œuf prêt pendant une fusion
- **Cause** : Aucune scène ne regardait si une autre était en cours
- **Correction** : La suivante attend son tour
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu en jeu : œuf posé pendant une fusion, l'éclosion se joue après la carte de fusion

### F429 · Incubateur : sol brûlé par la lumière, rubans devant le dragon

- **Emplacement** : Éclosion
- **Reproduction** : Regarder la fin du compte à rebours
- **Cause** : Lumière et poutre trop fortes, rubans jamais éteints
- **Correction** : Lumière réduite, rubans éteints à l'éclosion, socle refait
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance ; planche 28c

### F431 · Incubateurs pleins avec un œuf prêt : l'invite disait « Ranger » mais faisait éclore

- **Emplacement** : Incubateurs
- **Reproduction** : Rentrer avec un œuf quand les trois incubateurs sont pleins et l'un prêt
- **Cause** : L'invite regardait les places libres, pas les œufs prêts
- **Correction** : « Éclore / voir l'incubation » tant qu'un œuf est prêt ; message « Fais éclore ton œuf prêt pour lui faire une place »
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : Suite `incubateurs` ; vu en jeu au téléphone simulé : l'œuf prêt éclot, puis l'œuf porté prend sa place

### F432 · Annonce « Œuf rare repéré ! » cachée par la jauge du gardien ou la carte de l'œuf

- **Emplacement** : Écran de jeu, PC et téléphone
- **Reproduction** : Recevoir l'annonce pendant une fuite
- **Cause** : Plusieurs messages prévus au même endroit, sous « Accueil / Sauvage »
- **Correction** : Un seul à la fois : l'annonce attend la fin du trajet ou de la scène, une minute au plus ; au doigt, elle passe sous la vitesse et la bulle de conseil s'efface
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu en jeu sur PC, téléphone et tablette simulés ; planche 27f

### F433 · Téléphone : « Échappé ! » et « Œuf Rare ! » par-dessus d'autres messages

- **Emplacement** : Poursuite, téléphone
- **Reproduction** : Voler un œuf rare, puis rentrer au village
- **Cause** : Titres placés sans regarder les cartes déjà affichées ; carte de l'œuf sur deux lignes minuscules
- **Correction** : Titre sur une ligne, sous la jauge ou la consigne ; notifications dessous ; carte de l'œuf sur une ligne
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu en jeu sur téléphone simulé, relevé automatique : aucune superposition ; planche 27f

### F435 · Deux bannières plantées dans le chemin doré du débutant

- **Emplacement** : Village
- **Reproduction** : Suivre le chemin doré jusqu'à la zone sauvage
- **Cause** : Posées dans l'intervalle de deux haies
- **Correction** : Reculées contre les haies
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Mesuré en jeu, Studio réduit : chemin libre

### F436 · « Fusionner » et pancartes des lézards affichés pendant les scènes

- **Emplacement** : Fusion, éclosion, Rebirth
- **Reproduction** : Lancer une fusion près de l'autel
- **Cause** : Les scènes ne masquaient que l'écran de jeu
- **Correction** : Touches et pancartes cachées pendant la scène, rendues après
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Mesuré en jeu, Studio réduit

### F437 · Rebirth : caméra dans un panneau, éclair tout blanc, petit titre

- **Emplacement** : Rebirth
- **Reproduction** : Faire un Rebirth
- **Cause** : Plans calculés pour l'ancienne orientation des bases
- **Correction** : Plans refaits dans le repère de la base, éclair bref, grand titre
- **Statut** : programmé · synchronisé
- **Preuve** : Vu le 24/12, 3e séance : bon trajet, mais une corne passait devant à la fin. Nouvelle fin au lot 25, jouée en jeu : la caméra reste côté cour ; image à regarder ; planches 29d et 29h

### F441 · Tout l'or lumineux s'affiche jaune citron

- **Emplacement** : Partout
- **Reproduction** : Regarder une rune ou une lampe allumée
- **Cause** : Roblox éclaircit et sature les pièces au néon : un or devient citron, une couleur pâle devient blanche
- **Correction** : Loi mesurée sur douze couleurs de vraies images, puis inversée (`Util/Neon`) : on écrit la couleur voulue
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance : bases, village et biomes ; quelques lampes mates reprises au lot 25

### F445 · Arbres en boules sur un bâton, cailloux en pavés noirs

- **Emplacement** : Bases
- **Reproduction** : Regarder la cour
- **Cause** : Pièces provisoires
- **Correction** : Arbres, buissons et rochers du kit de décor
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance ; planche 29a

### F446 · Statue centrale kaki le jour, verte la nuit, sur un cube nu

- **Emplacement** : Village
- **Reproduction** : Regarder le « Gardien d'Or »
- **Cause** : Or pâle sous une lumière bleue
- **Correction** : Or franc, lumière chaude, plinthe ornée, plaque visible
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance, de jour et de nuit ; planche 29b

### F447 · Lampes d'entrée des bases : un cube jaune pendu à une potence

- **Emplacement** : Bases
- **Reproduction** : Regarder l'entrée
- **Cause** : Pièce provisoire
- **Correction** : Lanternes du village en plus petit, qui éclairent
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance ; planches 29a et 29b

### F448 · Base à neuf Rebirths plus sombre que les autres, tissus en toile de jute

- **Emplacement** : Bases, 9e Rebirth
- **Reproduction** : Regarder une base à neuf Rebirths
- **Cause** : Sol violet foncé, tissu doré
- **Correction** : Marbre ivoire et or, tissus pourpres
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance ; planche 29a

### F451 · L'allée du village finit dans l'herbe avant la porte de la base

- **Emplacement** : Village
- **Reproduction** : Marcher de la place à sa base
- **Cause** : Allée arrêtée 8 studs trop tôt
- **Correction** : Parvis rond pavé au croisement
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance ; planche 29b

### F452 · Façade du Colisée presque noire

- **Emplacement** : Colisée
- **Reproduction** : Regarder le Colisée depuis le village
- **Cause** : À contre-jour toute la journée, pierre trop sombre
- **Correction** : Pierre claire, grands braseros
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance ; planche 29b

### F453 · Arcades coupées par les piliers de la porte, créneaux épars

- **Emplacement** : Colisée
- **Reproduction** : Regarder la porte
- **Cause** : Travées calculées sans la porte
- **Correction** : Bannières à la place, un créneau par travée, blasons
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance ; planche 29b ; les bannières de la porte sont reprises au lot 25 (F499)

### F457 · Arche du Colisée ouverte, mais un mur invisible arrête le joueur

- **Emplacement** : Colisée
- **Reproduction** : Marcher vers l'arche
- **Cause** : L'arène s'ouvre par le pupitre, pas par l'arche
- **Correction** : Herse fermée, on voit la piste au travers
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Mesuré en jeu, Studio réduit : le joueur s'arrête à la herse ; « Entrer dans l'arène » au pupitre ; planche 28d

### F460 · Stèles des combattants : deux petites lignes perdues dans la pierre

- **Emplacement** : Colisée
- **Reproduction** : Lire une stèle
- **Cause** : Texte trop petit, à même la roche
- **Correction** : Panneau sombre cerclé d'or, texte agrandi
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance ; planche 29b

### F463 · Yeux, cristaux et veines des créatures blancs ou d'une autre couleur

- **Emplacement** : 43 dragons sur 93, 46 lézards sur 60
- **Reproduction** : Comparer une créature à sa fiche
- **Cause** : Même défaut du néon que F441
- **Correction** : Couleur du catalogue rétablie
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance. Les jaunes pâles, saumon de loin, sont la fiche F486

### F464 · Une rune gravée ressemblait à un signe repris par des groupes extrémistes

- **Emplacement** : Bases, crâne d'entrée et habitats fermés
- **Reproduction** : Regarder les gravures
- **Cause** : Rune ancienne prise comme simple motif
- **Correction** : Retirée partout, remplacée par trois coups de griffe
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Recomptée sur les maillages dans Studio : zéro

### F466 · Veines des dragons assombries qui changent de teinte

- **Emplacement** : Bases
- **Reproduction** : Comparer un dragon posé et sa carte
- **Cause** : On assombrissait la couleur du néon, pas la couleur vue
- **Correction** : On assombrit ce que l'œil voit
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance

### F467 · Lézards qui traversent la margelle, l'abreuvoir, les paniers et la pancarte « Vente »

- **Emplacement** : Bases
- **Reproduction** : Regarder dix lézards travailler
- **Cause** : Couloirs droits tracés sans regarder le décor
- **Correction** : Dix trajets calculés entre les meubles ; pancarte devant eux
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : Test `basereference` (dix trajets) ; suivi en jeu pendant 55 s ; planche 28e

### F469 · Socles et levier du Roll : planchettes dorées, cristaux en barres de verre, taches jaunes

- **Emplacement** : Bases
- **Reproduction** : Regarder les socles de près
- **Cause** : Pièces provisoires
- **Correction** : Quatre vraies griffes, cristaux taillés, frise de runes
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance ; planche 29a

### F470 · Panneaux PRODUCTION et PROGRESSION coupés par le crâne de l'entrée

- **Emplacement** : Bases
- **Reproduction** : Lire un panneau depuis la cour
- **Cause** : Trop près du crâne
- **Correction** : Écartés de 1,8 stud
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance ; du milieu de la cour, une corne passe encore devant le haut du cadre (accepté)

### F474 · 79 arbres, rochers et plaques de neige accrochés à des parois

- **Emplacement** : Biomes 1 à 12
- **Reproduction** : Longer les falaises
- **Cause** : Posés sans regarder la pente
- **Correction** : Règle de pente dans `tools/pieds_monde9.py` : ils sont retirés
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Test `decorbiomes`

### F475 · Biome 1 : bassin qui flotte, pont qui s'arrête au milieu de l'eau, butte d'un autre style

- **Emplacement** : Biome 1
- **Reproduction** : Faire le tour du bassin
- **Cause** : Décor posé à plat sur un sol en pente
- **Correction** : Soubassement et rochers, marches et îlot, falaise reculée
- **Statut** : programmé · synchronisé
- **Preuve** : Vu le 24/12, 3e séance : bon bassin, mais pont d'une autre pierre. Repris au lot 25 ; Image calculée ; à regarder dans Roblox ; planche 29e

### F477 · Panneaux des portes suspendus dans le vide ou coupés par leur arche

- **Emplacement** : Portes 2, 4 à 6, 8 à 12
- **Reproduction** : Passer les portes
- **Cause** : Même hauteur pour toutes les portes
- **Correction** : Lianes ou tiges de métal ; panneaux abaissés
- **Statut** : programmé · synchronisé
- **Preuve** : Vu le 24/12, 3e séance : portes 2, 4, 5, 6, 9 et 12 bonnes ; 7, 8 et 11 encore dans le vide. Suspendues au lot 25, en place en jeu ; image à regarder ; planche 29f

### F478 · Un décor s'efface devant le joueur, ses fenêtres et ses lanternes restent en l'air

- **Emplacement** : Biomes
- **Reproduction** : Passer derrière un pilier du biome 9
- **Cause** : Seule la pierre était connue du système
- **Correction** : Un décor et ses lumières portent le même numéro
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Mesuré en jeu, Studio réduit aux biomes 8 et 9 : tout s'efface, puis tout revient

### F479 · Temple rond traversé par les ailes du gardien

- **Emplacement** : Biomes 9 et 12
- **Reproduction** : Regarder Auréon ou Primordrake
- **Cause** : Posé à la place du gardien
- **Correction** : Reculé et réduit, terrain plat
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance

### F481 · Maillages des biomes : cristaux sans attache, fonds noirs carrés, glaçons alignés, éclairs sans pylône

- **Emplacement** : Biomes 1 à 9
- **Reproduction** : S'approcher des arcs, des repaires et de la bobine
- **Cause** : Raccourcis de la maquette
- **Correction** : 57 maillages retouchés dans Studio (`install_monde9_lot24.luau`), anciens numéros gardés
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance, biomes 1 à 9 ; planche 29c

### F482 · Fusion : lumière et éclats d'une autre couleur que la mutation

- **Emplacement** : Fusion
- **Reproduction** : Fusionner deux dragons Or
- **Cause** : Couleur corrigée pour le néon appliquée aussi à la lumière
- **Correction** : Chaque matière reçoit sa couleur
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance : fusion de deux dragons Or

### F486 · Auréoles, plumes et crêtes jaune pâle : saumon dès qu'on s'éloigne ; orbes d'or orange

- **Emplacement** : Dragons, lézards, collecteur
- **Reproduction** : Regarder un dragon jaune pâle à 50 studs
- **Cause** : L'air de la scène retire une part de la lumière : le canal le plus fort reste plein, les autres baissent
- **Correction** : `Neon.creature` règle ces lueurs pour 10 à 80 studs ; orbes d'un or plus franc
- **Statut** : programmé · synchronisé
- **Preuve** : Test `neon` ; image à regarder

### F488 · Têtes de pierre et griffes de sa base absentes au retour d'une expédition

- **Emplacement** : Bases
- **Reproduction** : Passer une minute au biome 10, puis rentrer
- **Cause** : Le jeu oubliait les pièces qu'il avait cachées quand la zone se déchargeait
- **Correction** : L'état est relu sur la pièce elle-même
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Mesuré en jeu le 24/12, Studio réduit : 75 s au biome 10, puis 21 pièces sur 21 visibles

### F489 · Tornade du stade 11 brûlée en blanc

- **Emplacement** : Bases
- **Reproduction** : Atteindre le 11e stade
- **Cause** : Couleurs trop claires pour le néon
- **Correction** : Teintes plus profondes
- **Statut** : programmé · synchronisé
- **Preuve** : Image à regarder

### F490 · Longs rubans droits à travers les tornades

- **Emplacement** : Bases
- **Reproduction** : Regarder une tornade une dizaine de secondes
- **Cause** : La traînée d'un éclat le suivait quand il revenait à son point de départ
- **Correction** : Traînée coupée pendant le saut
- **Statut** : programmé · synchronisé
- **Preuve** : Mesuré en jeu le 24/12, Studio réduit : 14 traînées sur 14 rallumées après leur saut ; image à regarder

### F491 · Écriteau « Vente » isolé au milieu de la cour

- **Emplacement** : Bases
- **Reproduction** : Entrer dans la cour
- **Cause** : Posé loin de son tapis pour libérer un couloir de lézard
- **Correction** : Panneau de bois sur poteau, juste derrière le tapis
- **Statut** : programmé · synchronisé
- **Preuve** : Image calculée ; à regarder dans Roblox ; planche 29e

### F492 · La nuit, cristaux du village et rochers des nids perchés presque blancs

- **Emplacement** : Village, biomes
- **Reproduction** : Traverser le village la nuit
- **Cause** : Lumières trop fortes, trop près de la pierre
- **Correction** : Intensités baissées
- **Statut** : programmé · synchronisé
- **Preuve** : Image à regarder

### F493 · Veines de lave moutarde, raccords visibles

- **Emplacement** : Biome 6
- **Reproduction** : Suivre une veine au sol
- **Cause** : Tronçons translucides, doublés à chaque raccord
- **Correction** : Veines pleines, plus orange que la rivière
- **Statut** : programmé · synchronisé
- **Preuve** : Image calculée ; à regarder dans Roblox ; planche 29f

### F494 · Un disque d'eau sort de la falaise au-dessus de l'étang

- **Emplacement** : Biome 10
- **Reproduction** : Regarder la falaise depuis le nid perché
- **Cause** : Pied d'une chute du biome 9, trop près de la frontière
- **Correction** : Cinq chutes tournées autour de leur île
- **Statut** : programmé · synchronisé
- **Preuve** : Mesuré en jeu le 24/12, Studio réduit : les cinq à leur nouvelle place ; image calculée ; à regarder dans Roblox ; planche 29g

### F495 · Carte de fusion : un autre dragon pendant 1,7 seconde

- **Emplacement** : Fusion, éclosion
- **Reproduction** : Fusionner deux dragons Or
- **Cause** : Le dessin de l'espèce restait affiché en attendant le vrai modèle
- **Correction** : Modèle préparé pendant la scène
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Mesuré en jeu le 24/12, Studio réduit : le bon modèle 0,02 s après l'ouverture de la carte, animations réduites comprises ; scène passée aussitôt : un anneau, puis le bon modèle ; planche 29h

### F496 · Fiche d'un dragon : image et modèle superposés, puis un aplat rouge

- **Emplacement** : Fenêtre Dragons
- **Reproduction** : Choisir un dragon mutant
- **Cause** : Les deux couches s'affichaient ensemble
- **Correction** : Une seule à la fois, sur le fond de sa rareté
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu en jeu le 24/12, Studio réduit : fiche, « Voir en grand » et bouton Image ; planche 29h

### F497 · Mot de rareté sur la tête d'un grand dragon

- **Emplacement** : Éclosion
- **Reproduction** : Faire éclore un dragon de grande taille
- **Cause** : Mot placé en haut de l'image
- **Correction** : Placé sous le dragon
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Mesuré en jeu le 24/12, Studio réduit : à 86 % de la hauteur sur PC et sur téléphone simulé ; planche 29h

### F506 · « Voir en grand » : carte vide plus d'une seconde

- **Emplacement** : Fenêtres Dragons et Fusion
- **Reproduction** : Ouvrir en grand un dragon mutant ou le dragon de départ
- **Cause** : Le dessin et l'anneau d'attente étaient cachés, et le modèle n'est dessiné qu'une seconde après son arrivée à l'écran
- **Correction** : Le dessin reste jusqu'au modèle ; sans dessin, l'anneau tourne tout de suite
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Mesuré en jeu le 24/12, Studio réduit : dessin dès la première image, modèle à 1,6 s ; dragon de départ : anneau à 0,2 s

### F516 · Les dragons n'ouvrent jamais la gueule : la mâchoire rentre dans le crâne

- **Emplacement** : Tous les dragons, Fulguraile et Brindeflamme compris
- **Reproduction** : Regarder un rugissement, un bâillement ou la carte d'éclosion : les dents du bas de Fulguraile sortent par le dessus du museau
- **Cause** : Sens de rotation inversé dans les scripts Blender : la mâchoire monte de 24 à 44 degrés dans toutes les animations envoyées
- **Correction** : `CreatureAnim` remet la rotation à l'endroit juste après l'animation, pour tous les squelettes de dragon (`Animations.MachoireInversee`) ; aucun modèle ni animation renvoyé
- **Statut** : programmé · synchronisé
- **Preuve** : Code corrigé et synchronisé (place privée v493), avec des tests automatiques. Mesuré en jeu le 28/12, Studio réduit : 36 dragons, les sept jeux d'animations, deux minutes ; la mâchoire ne monte plus jamais, elle descend de 32° au rugissement et de 34° à l'éclosion. Images calculées avant et après : planche 31e. Reste à regarder en 3D dans Roblox


## Fiches P3

### F7 · Panneau PROGRESSION vide pendant les premières secondes

- **Emplacement** : Base
- **Reproduction** : Regarder le panneau à l'arrivée
- **Cause** : Chargement tardif
- **Correction** : Afficher dès l'arrivée
- **Statut** : ÉCARTÉ (pas un défaut)
- **Preuve** : non reproduit : le panneau était plein à chaque arrivée

### F30 · Cadeaux du jour : illustrations peu lisibles, « Plus tard » reste après la récompense

- **Emplacement** : Client/Controllers/CadeauxFx
- **Reproduction** : Prendre un cadeau
- **Cause** : Finition
- **Correction** : Masquer le bouton, effets remplis
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12, Studio affiché : fenêtre des cadeaux nette devant le vrai décor ; planche 27d

### F40 · Duel : texte « 0 / 1260 » sur une jauge pleine

- **Emplacement** : Client/Controllers/AreneFx
- **Reproduction** : Début d'une manche
- **Cause** : Texte non réinitialisé
- **Correction** : Réinitialiser
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Début de manche, téléphone simulé (Galaxy A06) : jauge et chiffre d'accord

### F45 · Sac : « comptoir » et « bassin » dépassés

- **Emplacement** : Client/UI/Ecrans/Sac
- **Reproduction** : Ouvrir le Sac
- **Cause** : Textes d'avant la V324
- **Correction** : Textes refaits
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Partie débutant complète, profil isolé Audit_debutant_7

### F46 · Stèles du Colisée : texte minuscule

- **Emplacement** : Colisée
- **Reproduction** : Lire une stèle
- **Cause** : Taille du texte
- **Correction** : Agrandir
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 06

### F47 · Même icône pour « Son » et « Effets »

- **Emplacement** : Client/UI/Ecrans/Reglages
- **Reproduction** : Ouvrir Réglages
- **Cause** : Icône partagée
- **Correction** : Icône propre
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 10

### F52 · Capture titrée « Impossible », ancien message encore affiché

- **Emplacement** : Client/UI/Notifs
- **Reproduction** : Se faire attraper
- **Cause** : Type de message générique
- **Correction** : Titre « Attrapé ! », ancien message retiré
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : « Attrapé ! » seul à l'écran, PC

### F61 · Nom des gardiens coupé par le décor

- **Emplacement** : Biomes
- **Reproduction** : Regarder un gardien
- **Cause** : Étiquette dans le décor
- **Correction** : Nom devant le décor, effacé au-delà de 120 studs
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12, Studio affiché : titres de dix gardiens entiers, devant le décor ; planche 27b

### F63 · Pièces détachées dans le biome 3 (portail, planches)

- **Emplacement** : Biome 3
- **Reproduction** : Regarder le portail et le temple
- **Cause** : À vérifier
- **Correction** : À vérifier
- **Statut** : ÉCARTÉ (pas un défaut)
- **Preuve** : C'était le décor retourné du biome 3 (F79) ; pièces en place depuis, planche 1

### F84 · Lave affichée rouge pur

- **Emplacement** : Biome 6
- **Reproduction** : Regarder la rivière
- **Cause** : La matière lumineuse rougit les couleurs
- **Correction** : Teinte compensée
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 03

### F85 · Panneaux des biomes 10 à 12 sans numéro

- **Emplacement** : Portails 10 à 12
- **Reproduction** : Lire les portails
- **Cause** : Texte différent des neuf premiers
- **Correction** : Même présentation
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : portail 10 vu, 11 et 12 lus dans la place

### F91 · Pavé gris au milieu du ruban des titres courts

- **Emplacement** : Client/UI/Royaume
- **Reproduction** : Ouvrir l'Index ou le Sac
- **Cause** : Bande de 480 pixels écrasée dans 30
- **Correction** : Deux moitiés nettes
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Partie débutant complète, profil isolé Audit_debutant_6, Studio affiché : fenêtres sans blocs gris

### F94 · Barrière de nuit et bout du monde : grands rectangles nets

- **Emplacement** : Portail 1, biome 12
- **Reproduction** : Regarder l'arche la nuit
- **Cause** : Un seul faisceau plat
- **Correction** : Rideaux de lumière
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance : le rideau n'a plus de bord net

### F95 · « Quitter » (piste) sous le bandeau de l'introduction

- **Emplacement** : Client/Controllers/PisteFx
- **Reproduction** : Courir sur la piste pendant l'introduction
- **Cause** : Même hauteur
- **Correction** : Bouton descendu
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : vu pendant la course

### F96 · Noms de familles sans accents

- **Emplacement** : Dragons, Arène
- **Reproduction** : Lire « Quadrupede »
- **Cause** : Identifiant affiché tel quel
- **Correction** : Nom affiché avec accents
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : fenêtre Dragons

### F97 · Boutons « Annuler » et « Abandonner » trop gros

- **Emplacement** : Arène
- **Reproduction** : Lancer un duel
- **Cause** : Taille de texte automatique
- **Correction** : Taille plafonnée
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Tailles relevées en jeu : « Annuler » 103 × 31, « Quitter l'entraînement » 382 × 56

### F99 · Lézards : un onglet seul décentre le titre

- **Emplacement** : Client/UI/Fenetre
- **Reproduction** : Ouvrir Lézards
- **Cause** : Onglet inutile
- **Correction** : Onglets dessinés à partir de deux
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Partie débutant complète, profil isolé Audit_debutant_6, Studio affiché

### F100 · Montures : « 20 > 20 »

- **Emplacement** : Client/UI/Ecrans/Montures
- **Reproduction** : Regarder une monture de départ
- **Cause** : Comparaison affichée même sans gain
- **Correction** : « 20, comme à pied »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Partie débutant complète, profil isolé Audit_debutant_6, Studio affiché : « 20, comme à pied »

### F101 · Halo du conseil Index posé sur le compteur de vitesse

- **Emplacement** : Client/UI/Hud
- **Reproduction** : Recevoir le conseil Index
- **Cause** : Bouton trop près du compteur
- **Correction** : Colonne de gauche un peu plus basse
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Conseil Index avec son halo : ne touche plus le compteur de vitesse, téléphone simulé (Galaxy A06)

### F102 · Index, Mutations : « Normal » est un cercle vide

- **Emplacement** : Client/UI/Ecrans/Index
- **Reproduction** : Ouvrir Index, Mutations
- **Cause** : Aucun dessin pour l'absence de mutation
- **Correction** : Une perle blanche pour l'absence de mutation
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Partie débutant complète, profil isolé Audit_debutant_7 : perle blanche

### F103 · « Tes œufs et tes biomes » : texte dense

- **Emplacement** : La forge, Détails
- **Reproduction** : Ouvrir Détails
- **Cause** : Trop de lignes
- **Correction** : Cartes avec dessin de l'œuf, poids et biome
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Partie débutant complète, profil isolé Audit_debutant_7 : une carte par taille et par biome

### F104 · Sphinx du biome 3 faits de blocs simples

- **Emplacement** : Biome 3
- **Reproduction** : Regarder les deux sphinx
- **Cause** : Modèle d'origine
- **Correction** : À juger par le propriétaire
- **Statut** : ACCORD REQUIS
- **Preuve** : à venir

### F106 · Cou du dragon monté figé dans les virages

- **Emplacement** : Client/Controllers/VolSpectacle
- **Reproduction** : Tourner en vol
- **Cause** : Mauvais nom d'os
- **Correction** : Nom corrigé
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Mesuré en vol : cou droit en ligne droite, tête tournée de 17 à 18° du côté du virage, à droite comme à gauche

### F109 · Mise à jour du serveur pendant un duel classé : défaite pour abandon

- **Emplacement** : ServerScriptService/Server/Services/ArenaService, DataService
- **Reproduction** : Fermer le serveur pendant un duel classé
- **Cause** : Les départs forcés étaient comptés comme des abandons
- **Correction** : Serveur qui se ferme : duel annulé sans conséquence
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Banc serveur hors ligne : le test échoue sur l'ancien code et passe sur le nouveau (arene_serveur.spec)

### F111 · Hors ligne, les orbes du collecteur vendues au prix des dragons actuels

- **Emplacement** : ServerScriptService/Server/Services/OfflineService
- **Reproduction** : Laisser des orbes au collecteur, retirer ses dragons, partir puis revenir
- **Cause** : Anciennes et nouvelles orbes vendues à la même valeur moyenne
- **Correction** : Les orbes déjà au collecteur gardent leur valeur
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Banc serveur hors ligne : le test échoue sur l'ancien code et passe sur le nouveau (absence.spec)

### F112 · Classement de l'arène en retard après un départ en plein duel

- **Emplacement** : ServerScriptService/Server/Services/ArenaService
- **Reproduction** : Quitter juste après un duel classé
- **Cause** : Écriture limitée à une par minute, jamais reprogrammée
- **Correction** : Classement réécrit au départ
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Banc serveur hors ligne : le test échoue sur l'ancien code et passe sur le nouveau (arene_serveur.spec)

### F117 · Annuler sa recherche de duel pendant qu'un autre duel se lance est sans effet

- **Emplacement** : ServerScriptService/Server/Services/ArenaService (file)
- **Reproduction** : Annuler pendant que deux autres joueurs sont téléportés au Colisée
- **Cause** : La file était remise en place après l'attente
- **Correction** : Réglé par F108 : plus aucune attente dans la file
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Banc serveur hors ligne : le test échoue sur l'ancien code et passe sur le nouveau (arene_serveur.spec)

### F120 · La nuit, « Voler l'œuf » ne fait rien et n'explique rien

- **Emplacement** : ServerScriptService/Server/Services/EggService
- **Reproduction** : Tenir la touche devant un nid la nuit
- **Cause** : Refus silencieux
- **Correction** : Le refus est annoncé
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Nid touché pendant la nuit, téléphone simulé (Galaxy A06) : le refus est écrit

### F121 · Voleur rattrapé tard dans la nuit jamais ramené au village

- **Emplacement** : ServerScriptService/Server/Services/DayNightService
- **Reproduction** : Se faire prendre plus de 20 s après la tombée de la nuit
- **Cause** : Retour essayé une seule fois, à 20 s
- **Correction** : Vérifié pendant toute la nuit
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Rattrapé 25 s après la tombée de la nuit : ramené au village (mesuré en jeu, Studio réduit)

### F123 · Piste : « Quitter » laisse le joueur planté sur le cercle

- **Emplacement** : Client/Controllers/PisteFx, ServerScriptService/Server/Services/PisteService
- **Reproduction** : Cliquer « Quitter » pendant la course automatique
- **Cause** : La course automatique reprenait la main avant la réponse du serveur
- **Correction** : Il rejoint l'allée, la course ne reprend qu'après être sorti du cercle
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : absence.spec

### F129 · Lumières éteintes de loin qui se rallument à l'approche

- **Emplacement** : Client/Controllers/DecorLod, Server/World/WorldBuilder
- **Reproduction** : Un voisin fait éclore son œuf pendant qu'on est loin, puis revenir
- **Cause** : L'état voulu par le serveur n'était pas publié
- **Correction** : État publié et relu
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Aller-retour : les effets éteints par le serveur restent éteints (mesuré en jeu, Studio réduit)

### F130 · Les œufs rares penchent de plus en plus au lieu de vibrer

- **Emplacement** : Client/Controllers/Visuals
- **Reproduction** : Laisser un œuf Épique plusieurs minutes dans son nid
- **Cause** : Rotations ajoutées les unes aux autres
- **Correction** : Vibration autour de la pose de repos
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 150 s d'affilée : inclinaison stable à 3,2° (mesuré en jeu, Studio réduit)

### F131 · Ajouter un lézard fait sauter les autres d'un couloir à l'autre

- **Emplacement** : Client/Controllers/Visuals
- **Reproduction** : Obtenir un nouveau lézard pendant que d'autres travaillent
- **Cause** : Le couloir dépendait du rang dans la liste
- **Correction** : Chaque lézard garde son couloir
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Un lézard part au repos puis revient : les autres gardent leur couloir, plus grand pas 0,4 stud (mesuré en jeu, Studio réduit)

### F132 · Renaissance validée en selle : la scène prend la caméra en plein vol

- **Emplacement** : Client/Controllers/RenaissanceFx
- **Reproduction** : Valider en volant et voler encore deux minutes
- **Cause** : L'attente expirait sans revérifier
- **Correction** : Scène sautée si le joueur vole toujours
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Rebirth validé en plein vol : aucune scène, caméra gardée ; elle part une fois au sol (mesuré en jeu, Studio réduit)

### F133 · Arriver pendant un duel : dragons figés

- **Emplacement** : Client/Controllers/AreneFx
- **Reproduction** : Rejoindre le serveur pendant une manche
- **Cause** : Seuls les dragons ajoutés ensuite étaient animés
- **Correction** : Les dragons déjà présents le sont aussi
- **Statut** : programmé · synchronisé
- **Preuve** : Relu seulement : il faut un deuxième joueur qui arrive pendant une manche

### F134 · Depuis la base voisine, le chemin traverse son mur

- **Emplacement** : Shared/Logic/CheminLumiere
- **Reproduction** : Entrer chez le voisin du même côté
- **Cause** : Seuls les murs de sa propre base étaient connus
- **Correction** : On sort d'abord par la porte du voisin
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : cheminlumiere.spec

### F136 · Le chemin du premier conseil grimpe sur le socle d'une statue

- **Emplacement** : Shared/Logic/CheminLumiere
- **Reproduction** : Terminer l'introduction sur la piste
- **Cause** : Trajet en ligne droite dans la cour
- **Correction** : Point de passage à côté de l'obstacle
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : cheminlumiere.spec

### F137 · Cristaux du village et des bases : de simples pavés de verre

- **Emplacement** : Shared/Util/Build, village, bases
- **Reproduction** : Regarder un cristal de près
- **Cause** : Une pièce rectangulaire en verre
- **Correction** : Deux formes à facettes, même taille et même nombre de pièces
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance : cristaux du village et du collecteur ; ceux des socles du Roll sont refaits au lot 24 (F469)

### F138 · « À découvrir » écrit en deux tailles

- **Emplacement** : Client/UI/Cartes
- **Reproduction** : Ouvrir l'Index
- **Cause** : Taille calculée sur la valeur cachée
- **Correction** : Taille calculée sur le texte affiché
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Index ouvert (Audit_debutant_7) : une seule taille

### F141 · Bouton des cadeaux allumé par-dessus le voile d'une fenêtre, et décentré

- **Emplacement** : Client/Controllers/CadeauxFx
- **Reproduction** : Ouvrir une fenêtre
- **Cause** : Interface à part, à une place fixe, jamais assombrie
- **Correction** : Il suit la colonne de gauche du HUD et se cache avec elle
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Bouton sous « Arène » ou à sa droite, caché par les fenêtres : PC, téléphones, tablettes et télé simulés

### F143 · « Tes œufs et tes biomes » : pastille verte sur le poids

- **Emplacement** : Client/UI/Ecrans/Ameliorations
- **Reproduction** : La forge, Détails
- **Cause** : Trois éléments trop serrés
- **Correction** : La pastille du biome a sa propre place
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : La forge, Détails : poids lisible, PC et téléphone simulé (Galaxy A06)

### F145 · Rebirth : coches plus basses que leur texte

- **Emplacement** : Client/UI/Ecrans/Rebirth
- **Reproduction** : Ouvrir Rebirth
- **Cause** : Alignement
- **Correction** : Coches alignées sur la première ligne du texte
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 10

### F146 · Fossé et mer visibles entre la pelouse et les collines

- **Emplacement** : Tout le tour du village et du Colisée
- **Reproduction** : Voler près du bord du village et regarder vers le bas
- **Cause** : La pelouse s'arrêtait au mur invisible, les collines commencent 4 à 14 studs plus loin
- **Correction** : Pelouse prolongée de 18 studs, sous les collines
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : Balayage de la carte construite, en jeu : 11 trous avant, aucun visible après (2 cases hors de la carte) ; 12 biomes sans trou ; test basereference (échec vérifié sur l'ancien code)

### F152 · Rebirth au téléphone : dernière ligne hors de sa carte

- **Emplacement** : Client/UI/Ecrans/Rebirth
- **Reproduction** : Ouvrir Rebirth sur un petit téléphone
- **Cause** : Réduction du texte coupée faute de retour à la ligne
- **Correction** : Retour à la ligne remis
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : téléphone simulé (Galaxy A06)

### F154 · Téléphone : petits boutons de 17 à 23 pixels de haut

- **Emplacement** : Client/UI/Kit
- **Reproduction** : Toucher un filtre ou une pastille
- **Cause** : Tailles prévues pour la souris
- **Correction** : Hauteur minimale plus grande sur téléphone
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Contrôle automatique des tailles : 0 remarque sur les fenêtres principales

### F156 · Télé : jauge « Puissance » hors de son panneau

- **Emplacement** : Client/UI/Ecrans/Dragons
- **Reproduction** : Ouvrir la fiche d'un dragon à la manette
- **Cause** : Portrait trop haut
- **Correction** : Portrait ajusté à la place qui reste
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : télé simulée (Xbox)

### F158 · Sac : onglet « Fioles » toujours vide

- **Emplacement** : Client/UI/Hud
- **Reproduction** : Ouvrir le Sac
- **Cause** : Aucune action du jeu ne donne encore de fiole
- **Correction** : L'onglet apparaît quand le joueur en possède une
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC et téléphone simulé, avec et sans fiole

### F159 · Cadeau récupéré : gerbe de pièces 58 pixels trop haut

- **Emplacement** : Client/Controllers/CadeauxFx
- **Reproduction** : Récupérer un cadeau
- **Cause** : Hauteur de la barre Roblox comptée deux fois
- **Correction** : Un seul repère pour toute la fenêtre
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Pièces au bon endroit, PC et téléphone simulé (iPhone 16 Pro)

### F163 · Téléphone : première lettre du titre d'éclosion cachée

- **Emplacement** : Client/UI/Resultat
- **Reproduction** : Faire éclore un œuf sur un téléphone
- **Cause** : Largeur des boutons Roblox non comptée
- **Correction** : Titre décalé de leur largeur réelle
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Titre entier : iPhone 16 Pro simulé ; Galaxy A06 simulé, planche 17

### F164 · Téléphone à encoche : scènes coupées net sur les côtés

- **Emplacement** : Client/Controllers/FusionFx, RenaissanceFx, SensationsFx
- **Reproduction** : Fusionner deux dragons sur un téléphone
- **Cause** : Fonds limités à la zone sûre de l'écran
- **Correction** : Les fonds vont jusqu'au bord
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Fusion avant et après, planche 17

### F165 · Téléphone : notification sous la consigne de l'introduction

- **Emplacement** : Client/UI/Notifs
- **Reproduction** : Recevoir une notification pendant l'introduction
- **Cause** : Même place à l'écran
- **Correction** : Notification sous la consigne
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : téléphone simulé (Galaxy A06)

### F166 · « Objectif » replié garde l'ombre du panneau déplié

- **Emplacement** : Client/UI/Hud
- **Reproduction** : Replier la carte « Objectif »
- **Cause** : Ombre de hauteur fixe
- **Correction** : L'ombre suit la carte
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC 1366

### F167 · Étoile du propriétaire par-dessus Rebirth, Arène et les fenêtres

- **Emplacement** : Client/UI/AdminPanel
- **Reproduction** : Jouer avec le compte du propriétaire
- **Cause** : Place fixe, jamais cachée
- **Correction** : Cachée pendant les fenêtres et les duels (fini par F177)
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Voir F177

### F170 · Téléphone : les onglets glissent de 44 pixels sous le doigt

- **Emplacement** : Client/UI/Fenetre
- **Reproduction** : Changer d'onglet juste après l'ouverture
- **Cause** : La barre Roblox rétrécit quand le tchat est caché
- **Correction** : La plus grande largeur vue est gardée
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : téléphone simulé (iPhone 16 Pro) et téléphone simulé (Galaxy A06)

### F172 · Carte de transport : « Très difficile » couvre le texte

- **Emplacement** : Client/UI/Hud
- **Reproduction** : S'approcher d'un œuf lourd
- **Cause** : Largeur partagée au hasard
- **Correction** : Le mot de droite prend sa place d'abord
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : téléphone simulé (Galaxy A06)

### F173 · Petit téléphone : la jauge du gardien barre son texte

- **Emplacement** : Client/Controllers/SensationsFx
- **Reproduction** : Voler un œuf sur un petit téléphone
- **Cause** : Place en pixels
- **Correction** : Place en proportion de l'écran
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : téléphone simulé (Galaxy A06)

### F175 · Téléphone : bulle de conseil sur le cadeau et le joystick

- **Emplacement** : Client/UI/Tutoriel
- **Reproduction** : Recevoir un conseil qui montre un bouton
- **Cause** : Bulle envoyée dans un coin
- **Correction** : Toujours en haut, au centre
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : téléphone simulé (Galaxy A06)

### F177 · Étoile du propriétaire sur les commandes du téléphone

- **Emplacement** : Client/UI/AdminPanel
- **Reproduction** : Jouer au téléphone avec le compte du propriétaire
- **Cause** : Place fixe
- **Correction** : À côté d'Index, seulement quand rien n'est ouvert
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : téléphone simulé (Galaxy A06)

### F179 · Petit écran : « Quitter » de la piste au milieu de la vue

- **Emplacement** : Client/Controllers/PisteFx
- **Reproduction** : Courir sur la piste au téléphone
- **Cause** : Place fixe, 108 pixels sous le haut
- **Correction** : Sous Accueil et Sauvage, ou sous la bulle
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : téléphone simulé (Galaxy A06)

### F182 · « À pied » caché sous le halo du conseil

- **Emplacement** : Client/UI/Hud
- **Reproduction** : Recevoir le conseil « Monture »
- **Cause** : Étiquette collée au bouton
- **Correction** : Étiquette écartée du halo
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : téléphone simulé (Galaxy A06)

### F187 · Téléphone : icône du tchat sur la fenêtre après une fusion

- **Emplacement** : Client/Controllers/Scene, FusionFx
- **Reproduction** : Fusionner, puis revenir à la fenêtre
- **Cause** : Tchat rendu alors qu'une fenêtre est ouverte
- **Correction** : Module commun aux scènes
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, téléphone simulé (Galaxy A06)

### F188 · Annonce d'œuf rare sous la consigne de l'introduction

- **Emplacement** : Client/UI/Notifs
- **Reproduction** : Arriver pendant une annonce
- **Cause** : Même place à l'écran
- **Correction** : Pas d'annonce avant la fin de l'introduction
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC, avant et après

### F189 · Flèche d'aide posée sur « Rebirth »

- **Emplacement** : Client/UI/Tutoriel
- **Reproduction** : Suivre un conseil dont la cible est à gauche
- **Cause** : La cible était derrière la colonne de boutons
- **Correction** : La flèche reste entre les deux colonnes
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC 1366, avant et après

### F190 · Fioles au téléphone : une phrase couvre « Puissance »

- **Emplacement** : Client/UI/Ecrans/Fioles
- **Reproduction** : Ouvrir Fioles sur un petit téléphone
- **Cause** : Carte trop basse
- **Correction** : Carte plus haute
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : téléphone simulé (Galaxy A06), avant et après

### F194 · Choisir sa monture comme compagnon renvoie l'autre pour rien

- **Emplacement** : Client/UI/Ecrans/Compagnons
- **Reproduction** : En selle, choisir sa monture comme compagnon
- **Cause** : L'autre partait avant le refus du serveur
- **Correction** : Le refus est vérifié d'abord
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC 1366

### F196 · « Quitter » de la piste rallumé après une scène

- **Emplacement** : Client/Controllers/PisteFx
- **Reproduction** : Courir, puis lancer un duel
- **Cause** : La scène rallumait tout
- **Correction** : Bouton coupé à la fin de la course
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC 1366

### F197 · Biomes : une porte ou une grotte sans sa lumière

- **Emplacement** : ServerScriptService/Server/World/Monde9
- **Reproduction** : Comparer les biomes la nuit
- **Cause** : Les lumières ignorées comptaient dans le plafond
- **Correction** : Seules les lumières posées comptent, plafond 11
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12, Studio affiché : premier nid, de jour et de nuit ; planche 27a

### F198 · Télé : carte « Objectif » à moitié sous le panneau du Roll

- **Emplacement** : Client/UI/Hud
- **Reproduction** : Aller aux socles à la manette
- **Cause** : Même coin de l'écran
- **Correction** : La carte se retire
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : télé simulée (Xbox), avant et après, planche 18

### F200 · Trois notifications de suite couvrent « Réglages »

- **Emplacement** : Client/UI/Notifs, Hud
- **Reproduction** : Recevoir trois annonces
- **Cause** : Pile sans limite de hauteur
- **Correction** : Jamais plus haut que la colonne de droite
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après sur PC, planche 19 ; tablette simulée (iPad)

### F201 · « Quitter » encore proposé sous le résultat d'un duel

- **Emplacement** : Client/Controllers/AreneFx
- **Reproduction** : Finir un duel
- **Cause** : Bouton oublié
- **Correction** : Caché dès le résultat
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC

### F203 · Carte « Objectif » : la flèche ne change jamais de sens

- **Emplacement** : Client/UI/Hud
- **Reproduction** : Replier puis déplier la carte
- **Cause** : Une liste ignore la rotation de ses éléments
- **Correction** : Image lue à l'envers
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC et tablette simulée

### F204 · Petit téléphone : « Accueil » couvre la plaque d'argent

- **Emplacement** : Client/UI/Hud
- **Reproduction** : Regarder le haut de l'écran
- **Cause** : Boutons centrés sans regarder la plaque
- **Correction** : Ils se décalent juste assez
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : téléphone simulé (Galaxy A06), avant et après

### F205 · Téléphone : flèche d'« Objectif » trop petite pour un doigt

- **Emplacement** : Client/UI/Hud
- **Reproduction** : Replier la carte au doigt
- **Cause** : 21 × 19 pixels
- **Correction** : Tout l'en-tête répond
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : téléphone simulé (Galaxy A06)

### F207 · Résultat de duel : grand vide, ou texte sous « Continuer »

- **Emplacement** : Client/Controllers/AreneFx
- **Reproduction** : Gagner un duel classé avec récompenses
- **Cause** : Panneau de hauteur fixe
- **Correction** : Hauteur selon le nombre de lignes
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC, téléphone et télé simulés, planche 13

### F209 · Arène : liste des dragons vide après « Passer »

- **Emplacement** : ServerScriptService/Server/Services/ArenaService
- **Reproduction** : Passer l'introduction, ouvrir l'Arène
- **Cause** : Liste lue seulement à certaines actions
- **Correction** : Relue à chaque changement de la collection
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : Test arene_serveur ; PC, avant et après

### F210 · « La nuit tombe » affichée après le lever du jour

- **Emplacement** : Client/UI/Notifs
- **Reproduction** : Garder une fenêtre ouverte pendant la nuit
- **Cause** : Annonce gardée en attente
- **Correction** : Jour et nuit s'effacent l'un l'autre
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Tablette simulée, avant et après

### F211 · Contenu des fenêtres collé au cadre doré

- **Emplacement** : Client/UI/Fenetre
- **Reproduction** : Ouvrir une fenêtre
- **Cause** : Marge oubliée
- **Correction** : Marge ajoutée partout
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 10

### F212 · Liserés bleus et icônes au trait sur le parchemin

- **Emplacement** : Client/UI/Kit, Ecrans
- **Reproduction** : Ouvrir Arène, Réglages ou Sac
- **Cause** : Couleurs d'un ancien thème
- **Correction** : Liserés bruns, icônes du jeu
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC, planches 10 et 11

### F213 · Fusion : phrases peu claires

- **Emplacement** : Client/UI/Ecrans/Fusion
- **Reproduction** : Ouvrir Fusion
- **Cause** : « Aucun habitat » au lieu de dire que rien ne produit
- **Correction** : Phrases réécrites
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 10

### F214 · Montures : la vitesse en vol n'est pas donnée

- **Emplacement** : Client/UI/Ecrans/Montures
- **Reproduction** : Ouvrir Montures
- **Cause** : Seule la vitesse au sol était écrite
- **Correction** : Ligne « En vol », une icône par sorte de vitesse
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 10

### F216 · Un dragon sans rôle reste sans habitat, sans message

- **Emplacement** : ServerScriptService/Server/Services/MountService
- **Reproduction** : Renvoyer un compagnon, habitats libres
- **Cause** : Rien ne le replaçait
- **Correction** : Il prend un habitat libre, sinon le jeu le dit
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : Test transactions ; PC

### F219 · Pastilles des onglets périmées

- **Emplacement** : Client/UI/Fenetre, Hud
- **Reproduction** : Utiliser une fiole
- **Cause** : Nombre écrit à l'ouverture seulement
- **Correction** : Pastilles suivies en direct
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : téléphone simulé (Galaxy A06) : 2, puis 1, puis plus rien

### F220 · Une annonce déjà lue revient à chaque fermeture de fenêtre

- **Emplacement** : Client/UI/Notifs
- **Reproduction** : Recevoir une annonce, ouvrir puis fermer une fenêtre
- **Cause** : Remise en attente sans regarder si elle a été lue
- **Correction** : Lue 1,2 s : elle ne revient pas
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC : annonce longue vue une fois, annonce brève revue une fois

### F221 · Textes flous : cadenas de la fusion, force, durées, noms des œufs

- **Emplacement** : Client/UI/Ecrans
- **Reproduction** : Lire Fusion, La forge, Mes œufs
- **Cause** : Phrases trop courtes ou en minutes
- **Correction** : Phrases complètes, durées en heures, nom entier de l'œuf
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC, planches 10 et 19

### F223 · Couronnes et gemmes des cartes rognées en haut des listes

- **Emplacement** : Client/UI/Kit, Ecrans/Lezards
- **Reproduction** : Ouvrir Dragons ou Lézards avec des raretés hautes
- **Cause** : Marge du haut plus petite que l'ornement
- **Correction** : Marge calculée d'après la carte
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après avec de vrais lézards adoptés, planches 10 et 19 ; téléphone simulé, planche 17

### F228 · Conseil « encore de la place » alors que la base est pleine

- **Emplacement** : Conseil « Un deuxième dragon »
- **Reproduction** : Passer l'introduction, puis faire éclore un œuf
- **Cause** : Le dragon offert n'était pas compté
- **Correction** : Conseil retiré dès que le joueur a deux dragons
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Test assistance

### F230 · Plaque du lézard : « LéGENDAIRE » et vitesse coupée

- **Emplacement** : Socles de Roll
- **Reproduction** : Tirer un lézard légendaire
- **Cause** : Accents oubliés, chiffre après la virgule retiré
- **Correction** : Accents en majuscules, vitesse avec sa virgule
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Plaque d'un lézard légendaire, PC

### F231 · Relancer efface les lézards non adoptés, sans le dire

- **Emplacement** : Conseil du premier Roll
- **Reproduction** : Tirer un lézard rare, puis relancer
- **Cause** : Le conseil disait « autant que tu veux »
- **Correction** : Le conseil prévient avant de relancer
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Bulle dépliée, téléphone simulé (Galaxy A06)

### F232 · « Incubateur libre » demandé alors que tout est occupé

- **Emplacement** : Menu Œufs, bouton Incuber
- **Reproduction** : Trois œufs en incubation, en poser un quatrième
- **Cause** : Un seul message pour deux cas différents
- **Correction** : Message à part quand tout est occupé
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : « Tes incubateurs sont occupés : range-le en réserve », téléphone simulé (iPhone 16 Pro)

### F233 · Longue incubation affichée « 480 min 0 s »

- **Emplacement** : Incubateurs de la base
- **Reproduction** : Incuber un œuf primordial, puis appuyer dessus
- **Cause** : Temps toujours écrit en minutes
- **Correction** : Écrire « 8 h 00 » à partir d'une heure
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : « Incubation 10 h 00 », PC

### F234 · Éclosion : « ArcEnCiel » au lieu de « Arc-en-ciel »

- **Emplacement** : Message d'éclosion
- **Reproduction** : Faire éclore un œuf Arc-en-ciel
- **Cause** : Nom interne affiché au joueur
- **Correction** : Afficher le nom français du catalogue
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Fiche « Arc-en-ciel », PC

### F235 · « Meilleurs récolteurs » montrait l'argent gagné

- **Emplacement** : Village, panneaux de classement
- **Reproduction** : Lire le premier panneau de classement
- **Cause** : Mauvais titre, nombres écrits à l'anglaise
- **Correction** : Titre « Pièces gagnées », nombres à la française
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Panneau du village, PC

### F236 · Les messages citent « Mes dragons », un menu absent

- **Emplacement** : Messages de la monture
- **Reproduction** : Descendre du dragon, habitats tous pris
- **Cause** : Ancien nom du menu resté dans les phrases
- **Correction** : Écrire « menu Dragons, onglet Montures »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : « Aucun habitat libre : ton dragon t'attend dans le menu Dragons », PC

### F237 · Prix écrits en entier : « Il te faut 427004953 pièces »

- **Emplacement** : Refus d'achat : lézards et fusion
- **Reproduction** : Adopter un lézard cher sans assez de pièces
- **Cause** : Nombre brut collé dans la phrase
- **Correction** : Prix raccourci : « 427 M »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : « Il te faut 77,7 K pièces pour adopter… », PC

### F238 · Trois noms pour l'incubateur : couveuse, nid, incubateur

- **Emplacement** : Base et introduction
- **Reproduction** : Suivre l'introduction jusqu'à la base
- **Cause** : Un mot différent selon les fichiers
- **Correction** : Dire « incubateur » partout
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 12 invites « Incubateur » dans la carte, aucun « couveuse » (relevé en jeu) ; l'ancien panneau de bois n'existe plus

### F239 · Cinq noms pour la place d'un dragon

- **Emplacement** : Améliorer, Dragons, Rebirth
- **Reproduction** : Chercher « habitat » dans Améliorer
- **Cause** : Anciens mots restés : dalle, place, producteurs
- **Correction** : Dire « habitat » partout
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : La forge et Rebirth, PC, planche 10

### F240 · Deux mots pour une même chose : Roll, Rebirth, autel

- **Emplacement** : Améliorer, Rebirth, fusion
- **Reproduction** : Comparer le conseil et la carte des socles
- **Cause** : Anciens mots restés dans quatre textes
- **Correction** : Un seul mot pour chaque chose
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : La forge, PC, planche 10

### F241 · Symboles absents de la police : croix, coche, flèche

- **Emplacement** : Piste, socles, introduction
- **Reproduction** : Courir sur la piste ou adopter un lézard
- **Cause** : La police du jeu n'a pas ces symboles
- **Correction** : Symboles retirés : « Quitter », « ADOPTÉ ! »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : « ADOPTÉ ! » sur PC, « Quitter » sur téléphone simulé (Galaxy A06)

### F242 · Quitter un entraînement affiche « défaite classée »

- **Emplacement** : Arène, écran de fin
- **Reproduction** : Lancer un entraînement, puis le quitter
- **Cause** : Le type de duel n'était pas regardé
- **Correction** : « Tu as quitté l'entraînement »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Entraînement quitté, PC

### F243 · « F devant le socle » affiché aussi au téléphone

- **Emplacement** : Panneau des socles de Roll
- **Reproduction** : Lancer un Roll au téléphone ou à la manette
- **Cause** : Touche écrite en dur
- **Correction** : Écrire seulement « devant le socle »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Panneau des socles, téléphone simulé (Galaxy A06)

### F244 · Conseils de vol sans explication pour le téléphone

- **Emplacement** : Bulles de conseil sur le vol
- **Reproduction** : Ouvrir la bulle de vol sur un téléphone
- **Cause** : Même texte sur tous les appareils
- **Correction** : Texte à part qui montre les boutons de l'écran
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Bulle dépliée, téléphone simulé (Galaxy A06)

### F245 · Rebirth : la hausse du prix des lézards n'est pas dite

- **Emplacement** : Écran Rebirth
- **Reproduction** : Faire un Rebirth, puis adopter un lézard
- **Cause** : L'écran n'annonçait que la hausse des habitats
- **Correction** : Ligne « Lézards plus chers à adopter »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Fenêtre et question du Rebirth, planches 10 et 11

### F246 · Choisir une monture vide son habitat sans prévenir

- **Emplacement** : Menu Dragons, onglet Montures
- **Reproduction** : Choisir un dragon posé dans un habitat
- **Cause** : La demande partait sans question
- **Correction** : Demander avant : moitié moins d'orbes
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : « Choisir Arc-Tonnerre ? », PC

### F247 · « Les gardiens te poursuivent » : il n'y en a qu'un

- **Emplacement** : Message après un vol d'œuf
- **Reproduction** : Voler un œuf
- **Cause** : Texte resté au pluriel
- **Correction** : « Le gardien te poursuit »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : « Cours jusqu'au village ! Le gardien te poursuit. », vol sur le nid perché, PC

### F248 · Index : « Lancer un Roll » ne lance rien

- **Emplacement** : Index, onglet Lézards
- **Reproduction** : Toucher le bouton vert
- **Cause** : Le Roll se fait maintenant sur les socles
- **Correction** : Bouton renommé « Où les trouver ? »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Index, onglet Lézards, PC

### F249 · Objectif : majuscule de trop à « Épiques »

- **Emplacement** : Objectif à l'écran
- **Reproduction** : Arriver à l'objectif des dragons épiques
- **Cause** : La mise en minuscules oublie le É
- **Correction** : Écrire « épiques » directement
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : « Complète les dragons épiques de l'Index », PC

### F250 · Arène : « 1 victoires »

- **Emplacement** : Écran de l'arène
- **Reproduction** : Gagner son premier duel classé
- **Cause** : Mots toujours au pluriel
- **Correction** : Accorder avec le nombre
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Écran Arène, PC

### F251 · « Piste devant ta base » : elle est dans la base

- **Emplacement** : Améliorer, bouton Force
- **Reproduction** : Toucher Force, puis chercher la piste
- **Cause** : Ancien emplacement resté dans le texte
- **Correction** : « Piste draconique de ta base »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Réponse du bouton Force, PC

### F252 · Cadeaux : cartes décochées après le jour 7

- **Emplacement** : Fenêtre des cadeaux
- **Reproduction** : Récupérer le cadeau du jour 7
- **Cause** : Le compteur repart tout de suite à zéro
- **Correction** : Garder les 7 cartes cochées jusqu'au lendemain
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : tests/cadeaux.spec.luau ; nouvelle fenêtre regardée en jeu : les sept cartes restent cochées, « Reviens demain ! »

### F253 · Deux gardiens portent le nom d'un dragon à collectionner

- **Emplacement** : Biomes du volcan et de la foudre
- **Reproduction** : Comparer les gardiens et l'Index
- **Cause** : Magmaroc et Fulgurion sont utilisés deux fois
- **Correction** : Renommer les deux gardiens : choix du propriétaire
- **Statut** : ACCORD REQUIS
- **Preuve** : Noms libres proposés : Basaltor et Voltarion

### F254 · Montures : « encore trop petits » est une fausse raison

- **Emplacement** : Menu Dragons, onglet Montures
- **Reproduction** : N'avoir que des dragons communs
- **Cause** : Un dragon ne grandit pas ; sa rareté compte
- **Correction** : Conseiller un dragon Rare ou mieux
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Montures sans dragon assez grand, PC

### F256 · Cadeaux à la manette : A et B ne font rien

- **Emplacement** : Fenêtre des cadeaux
- **Reproduction** : Revenir en jeu à la manette avec un cadeau
- **Cause** : Aucun bouton choisi, touche B non prévue
- **Correction** : A récupère le cadeau, B ferme la fenêtre
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : télé simulée (Xbox)

### F259 · Roll : les trois raretés les plus rares ne sont pas affichées

- **Emplacement** : Panneau Probabilités du Roll
- **Reproduction** : Ouvrir Probabilités avec beaucoup de Chance
- **Cause** : La liste s'arrêtait à 8 lignes
- **Correction** : La 8e ligne regroupe le reste : « ou mieux »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Probabilités avec beaucoup de chance, PC

### F260 · Poser un œuf avec E : œuf pris au hasard, sans le dire

- **Emplacement** : Incubateurs de la base
- **Reproduction** : Garder plusieurs œufs en réserve, appuyer sur E
- **Cause** : Liste lue sans ordre, message sans œuf ni durée
- **Correction** : Le plus ancien d'abord ; rareté et durée dites
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Test incubateurs

### F264 · Le gain par minute ne double pas la nuit

- **Emplacement** : HUD, sous l'argent
- **Reproduction** : Regarder « +X /min » quand la nuit tombe
- **Cause** : Le HUD montrait toujours la valeur de jour
- **Correction** : Doubler le chiffre pendant la nuit
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Argent par minute doublé la nuit, PC

### F265 · Piste : « +1 force » alors que la Force monte de 2

- **Emplacement** : Piste, animation de niveau
- **Reproduction** : Gagner un niveau sur la piste
- **Cause** : L'animation montrait les niveaux, pas la Force
- **Correction** : Multiplier par la Force gagnée à chaque niveau
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : « +2 force », PC

### F266 · Levier du Roll : il bouge et sonne sans rien tirer

- **Emplacement** : Levier du Roll
- **Reproduction** : Relancer 3 s après le tirage précédent
- **Cause** : Le serveur refuse avant 4 s, sans message
- **Correction** : Levier bloqué, bouton « RECHARGE… »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Levier relancé trop tôt : « RECHARGE… », PC

### F267 · Montures : vitesse à pied sans le bonus des explorateurs

- **Emplacement** : Écran Montures
- **Reproduction** : Avoir des explorateurs, ouvrir Montures
- **Cause** : Le calcul oubliait le bonus des explorateurs
- **Correction** : Ajouter le bonus, réduit avec un œuf
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Montures avec un explorateur, PC

### F268 · Arène : le total de la semaine passée reste affiché

- **Emplacement** : Écran Arène, médailles
- **Reproduction** : Finir à 600 / 600, revenir la semaine suivante
- **Cause** : Remise à zéro seulement au prochain gain
- **Correction** : Envoyer 0 si la semaine a changé
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Test arene_serveur

### F269 · Fiche du dragon : « Aller-retour » est le temps d'une orbe

- **Emplacement** : Fiche du dragon
- **Reproduction** : Lire la fiche, puis chronométrer le dragon
- **Cause** : Nom resté d'avant les vols groupés
- **Correction** : Libellé « Temps par orbe »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Fiche du dragon, PC, planche 11

### F270 · Attente annoncée trop courte quand les lézards débordent

- **Emplacement** : Fenêtre « Pas assez de pièces »
- **Reproduction** : Lézards débordés, tenter un achat trop cher
- **Cause** : Calcul sur toute la production, pas sur la vente
- **Correction** : Compter seulement ce que les lézards portent
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Même achat : 2 h 24 avec dix lézards, 8 h 08 avec un seul, PC

### F271 · Piste gratuite : le biome 12 s'ouvre après 12 à 23 min de course

- **Emplacement** : Piste draconique, ECONOMY.md
- **Reproduction** : Courir sur la piste sans rien faire d'autre
- **Cause** : La Force ne coûte plus rien, le document la faisait encore payer
- **Correction** : Document corrigé ; garder ou ralentir la piste : choix du propriétaire
- **Statut** : ACCORD REQUIS
- **Preuve** : Durées calculées hors ligne ; ECONOMY.md corrigé

### F273 · Premier œuf : pas d'éclosion automatique après un départ

- **Emplacement** : Couveuse, tout premier œuf
- **Reproduction** : Poser le 1er œuf, quitter avant 5 s, revenir
- **Cause** : Éclosion programmée une seule fois, au dépôt
- **Correction** : La reprogrammer au retour du joueur
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Départ 2 s avant l'éclosion, retour : l'œuf éclot seul (vraie déconnexion, vraie sauvegarde d'essai)

### F274 · Invite « Poser » : elle garde un ancien dragon

- **Emplacement** : Habitat libre
- **Reproduction** : Fusionner le dragon proposé, appuyer sur E
- **Cause** : Dragon figé à la création de l'invite
- **Correction** : Refaire l'invite si ce dragon n'attend plus
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Dragon proposé devenu compagnon : l'invite propose le suivant, PC

### F275 · Duel : état envoyé 60 fois par seconde au lieu de 10

- **Emplacement** : Arène, pendant un duel
- **Reproduction** : Lancer un duel et compter les envois
- **Cause** : Envoi placé hors de la boucle à 10 pas
- **Correction** : Envoyer seulement quand le combat avance
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Test arene_serveur

### F276 · « Base libre » garde le décor du joueur parti

- **Emplacement** : Base libérée
- **Reproduction** : Un joueur à 6 Renaissances quitte la partie
- **Cause** : Nombre de Renaissances jamais remis à zéro
- **Correction** : Le remettre à 0 au départ
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Test depart

### F277 · Panneau d'améliorations : la case grossit à chaque achat

- **Emplacement** : Panneau mural d'améliorations
- **Reproduction** : Acheter très vite la même amélioration
- **Cause** : Taille relue en pleine animation
- **Correction** : Retenir la taille normale à la création
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Achats très rapides : la case garde sa taille, PC

### F278 · Serveur plein : l'arrivée à la base est retardée

- **Emplacement** : Arrivée en jeu, 4e joueur
- **Reproduction** : Rejoindre un serveur où 3 joueurs jouent
- **Cause** : L'arrivée attendait la recherche des amis
- **Correction** : Chercher les amis à part
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Test depart

### F279 · Sac à dos : orbes portées invisibles à l'arrivée

- **Emplacement** : Dos du personnage
- **Reproduction** : Quitter avec des orbes dans le sac, revenir
- **Cause** : Seule la réapparition mettait le sac à jour
- **Correction** : L'afficher aussi si le personnage est déjà là
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Retour avec des orbes : sac visible sur le dos (relevé en jeu)

### F280 · Départ : orbes en vol perdues selon l'ordre des événements

- **Emplacement** : Départ d'un joueur, production
- **Reproduction** : Quitter avec des orbes en vol
- **Cause** : Suivi parfois vidé avant d'être compté
- **Correction** : Ne rien vider tant que le profil est là
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Test depart

### F281 · Une écoute de plus à chaque reconstruction de l'interface

- **Emplacement** : HUD, bouton Œufs
- **Reproduction** : Tourner le téléphone plusieurs fois
- **Cause** : Écoute absente de la liste à couper
- **Correction** : La ranger dans la liste coupée
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 22 reconstructions de l'interface en jeu : mémoire inchangée (8,64 Mo avant et après)

### F282 · Décor : une écoute de plus par lumière à chaque retour

- **Emplacement** : Décor lointain, petits appareils
- **Reproduction** : S'éloigner puis revenir plusieurs fois
- **Cause** : Écoute jamais coupée quand le décor est retiré
- **Correction** : La couper au retrait du décor
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 60 retraits de 39 lumières et émetteurs en jeu : mémoire inchangée (88 puis 84 Ko)

### F283 · Biomes : les lumières des nids sont au mauvais endroit

- **Emplacement** : Les 12 biomes, nids au sol
- **Reproduction** : Aller au nid 1 du biome 1 : pas de lumière
- **Cause** : Position écrite avant d'accrocher la lumière
- **Correction** : Accrocher d'abord, puis placer ; ignorer les égarées
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12, Studio affiché ; planche 27a

### F285 · Des cristaux poussent dans le levier du Roll

- **Emplacement** : Les 4 bases, levier du Roll
- **Reproduction** : Faire 2 Renaissances, aller au levier du Roll
- **Cause** : Place des cristaux choisie avant le levier
- **Correction** : Cristaux déplacés dans un coin libre
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12, Studio affiché ; planche 27c

### F286 · Colisée : bannières des tours posées à l'envers

- **Emplacement** : Colisée, les 4 tours
- **Reproduction** : Regarder une tour depuis l'extérieur
- **Cause** : L'emblème doré est tourné vers la tour
- **Correction** : Bannières tournées d'un demi-tour
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12, Studio affiché ; planche 27c

### F287 · Les cristaux au pied des incubateurs flottent

- **Emplacement** : Les 4 bases, 12 incubateurs
- **Reproduction** : Regarder les cristaux à côté d'un incubateur
- **Cause** : Cristaux posés trop haut
- **Correction** : Cristaux descendus de 1 stud
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12, Studio affiché ; planche 27c

### F288 · Tapis de vente : la bordure de pierre est invisible

- **Emplacement** : Les 4 bases, tapis de vente
- **Reproduction** : Chercher le cadre de pierre autour du tapis
- **Cause** : La bordure est juste sous le pavé
- **Correction** : Bordures de pierre et d'or remontées
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12, Studio affiché ; planche 27c

### F289 · L'eau de l'abreuvoir scintille avec la pierre

- **Emplacement** : Les 4 bases, zone des lézards
- **Reproduction** : Regarder l'abreuvoir des lézards
- **Cause** : Eau et pierre exactement à la même hauteur
- **Correction** : Eau remontée au-dessus du bac
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance ; planche 28a

### F290 · Bases : les bannières des tours flottent devant les tours

- **Emplacement** : Les 4 bases, tours d'angle
- **Reproduction** : Regarder une tour d'angle depuis la cour
- **Cause** : Distance fausse depuis que les bases sont réduites
- **Correction** : Bannières collées contre la tour
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance ; planche 29a

### F291 · Colisée : les herses est et ouest sont en l'air

- **Emplacement** : Colisée, portes est et ouest
- **Reproduction** : Regarder les barreaux des deux portes
- **Cause** : Barreaux trop courts pour le passage
- **Correction** : Barreaux allongés du sol au linteau
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12, Studio affiché : herses en place ; élargies à toute l'ouverture au lot 23

### F292 · Petits décors en l'air dans le village et les bases

- **Emplacement** : Place du village et bases
- **Reproduction** : Regarder de près fleurs, trophées et lanternes
- **Cause** : Pièces posées un peu trop haut ou trop loin
- **Correction** : Cinq familles de pièces remises au contact
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance ; planche 28a

### F293 · Statues de dragon : bout de queue et crête en l'air

- **Emplacement** : Pistes d'entraînement des 4 bases
- **Reproduction** : Regarder de près les statues de la piste
- **Cause** : Queue mal placée et une crête en trop
- **Correction** : Queue recollée, dernière crête retirée
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance

### F294 · Le seuil de la porte scintille après 1 Rebirth

- **Emplacement** : Les 4 bases, porte et allée du Roll
- **Reproduction** : Faire 1 Rebirth, regarder le seuil
- **Cause** : Seuil et cour exactement à la même hauteur
- **Correction** : Seuil un peu baissé, allée du Roll remontée
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12, Studio affiché ; planche 27c

### F295 · Décor de Rebirth planté hors du rempart, runes en l'air

- **Emplacement** : Les 4 bases, bords et allée
- **Reproduction** : Faire 6 Rebirths, faire le tour de la base
- **Cause** : Places prévues pour les anciennes bases, plus grandes
- **Correction** : Cristaux dedans, bannières au mur, runes au sol
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12, Studio affiché ; planche 27c

### F296 · Les bases 3 et 4 sont plus loin de l'arche

- **Emplacement** : Village, bases 3 et 4
- **Reproduction** : Rapporter un œuf à pied en base 1, puis en base 3
- **Cause** : Disposition voulue du village compact
- **Correction** : Rien à changer
- **Statut** : ÉCARTÉ (pas un défaut)
- **Preuve** : Disposition voulue du village compact

### F297 · Colisée : anneaux de la piste très proches en hauteur

- **Emplacement** : Colisée, piste
- **Reproduction** : Regarder les anneaux de la piste en duel
- **Cause** : Écart petit, mais suffisant : pas de défaut prouvé
- **Correction** : Pas obligatoire ; écarts agrandis quand même
- **Statut** : ÉCARTÉ (pas un défaut)
- **Preuve** : Aucune face confondue ; écarts agrandis quand même

### F298 · Bases et pistes : couches de sol très proches

- **Emplacement** : Habitats fermés, allées et pistes
- **Reproduction** : Regarder de loin la mousse d'un habitat fermé
- **Cause** : Écart petit, mais aucune face confondue
- **Correction** : Pas obligatoire ; mousse un peu remontée
- **Statut** : ÉCARTÉ (pas un défaut)
- **Preuve** : Aucune face confondue ; mousse remontée quand même

### F300 · Textes et nombres : accords, arrondis et mots différents d'un écran à l'autre

- **Emplacement** : Dragons, Fusion, La forge, Roll, Lézards
- **Reproduction** : Lire « Taille Grand », 269 pour deux dragons à 134, des chances à trois décimales
- **Cause** : Textes assemblés mot à mot ; chaque écran arrondissait à sa façon
- **Correction** : « Taille : Grand », « par habitat », un seul arrondi, un seul chiffre pour le ralentissement d'un œuf
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Toutes les fenêtres relues sur PC, téléphone, tablette et télé simulés ; planches 10, 11 et 17

### F301 · Petites fenêtres : texte collé au cadre doré

- **Emplacement** : Questions, choix, « Pas assez de pièces », « Où les trouver ? »
- **Reproduction** : Ouvrir « Équiper les meilleurs »
- **Cause** : Marge du parchemin absente dans les petits dialogues
- **Correction** : Même marge partout, texte centré sous le titre
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 19

### F303 · Pastille « Nuit dans » collée au bord, jauge écrasée sur téléphone

- **Emplacement** : En haut à droite
- **Reproduction** : Regarder la jauge du jour sur un petit téléphone
- **Cause** : Largeur fixe ; hauteur calculée sans la barre de Roblox
- **Correction** : Alignée sur Accueil et Sauvage, plus large ; la jauge garde sa place
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 17 ; PC, trois téléphones, tablette et télé simulés

### F306 · Notifications trop petites, en double ou restées trop longtemps

- **Emplacement** : Messages à droite
- **Reproduction** : Lire un message pendant une fuite ; poser son premier œuf
- **Cause** : Petit corps de texte ; la scène et le serveur annonçaient le même fait
- **Correction** : Texte plus grand, doublons retirés
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après, planche 19

### F309 · Icônes à double sens, contrastes faibles, portraits coupés net

- **Emplacement** : Réglages, Index, Montures, raretés
- **Reproduction** : Lire l'onglet « Commandes » ; ouvrir Montures avec un dragon muté
- **Cause** : Icônes reprises d'autres boutons ; image carrée dans un cadre large
- **Correction** : Manette et point d'interrogation, encres plus foncées, bords des portraits fondus, portrait posé sur le bas du cadre
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC, planches 10, 11 et 19 ; téléphone simulé, planche 17

### F315 · Lézards : bord du haut du bouton « Plus de places » coupé

- **Emplacement** : Client/UI/Ecrans/Lezards
- **Reproduction** : Adopter un lézard, ouvrir Lézards
- **Cause** : Bouton collé au bord de la liste qui défile, son liseré dépassait
- **Correction** : Bouton descendu de l'épaisseur du liseré, aligné sur le titre
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Avant et après en jeu ; état final, planche 10

### F319 · Duel : abandonner entre deux manches fermait l'écran de résultat

- **Emplacement** : Colisée
- **Reproduction** : Perdre une manche, abandonner pendant la pause
- **Cause** : Après la pause, une manche de plus commençait et recouvrait le résultat
- **Correction** : La pause s'arrête dès que le duel est jugé
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : tests/arene_serveur.spec.luau ; en jeu : écran « Défaite » resté affiché

### F320 · Devant le 3e incubateur, la touche ouvrait la Fusion

- **Emplacement** : Base, autel de fusion
- **Reproduction** : Un œuf en main, aller au 3e incubateur
- **Cause** : Autel à six studs, sur la même touche
- **Correction** : « Fusionner » s'efface près d'un incubateur ou avec un œuf en main
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : tests/basereference.spec.luau ; en jeu : une seule invite à chaque place

### F323 · Manette : à la deuxième ouverture, « Plus tard » était choisi d'avance

- **Emplacement** : Cadeaux du jour, télé
- **Reproduction** : Ouvrir, fermer, rouvrir le cadeau à la manette
- **Cause** : Le dernier bouton choisi était gardé en mémoire
- **Correction** : Le choix repart sur « Récupérer »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Télé simulée : « Récupérer » choisi aux deux ouvertures

### F324 · « Cadeaux du jour » revenait tout seul après « Plus tard »

- **Emplacement** : Cadeaux du jour
- **Reproduction** : Ouvrir le cadeau soi-même, choisir « Plus tard »
- **Cause** : L'ouverture automatique ne savait pas qu'il avait été vu
- **Correction** : Elle ne se fait plus une fois la fenêtre vue
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : En jeu : aucune réouverture en 20 s de marche

### F326 · Le titre du gardien couvrait la carte « Sac à dos »

- **Emplacement** : Première approche d'un gardien
- **Reproduction** : Approcher un gardien pour la première fois
- **Cause** : Même place à l'écran
- **Correction** : La carte s'efface pendant le titre
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : En jeu, biome 2 : carte effacée 3,5 s, puis revenue

### F327 · La flèche de la carte « Objectif » ne se retournait plus

- **Emplacement** : Interface, en bas à droite
- **Reproduction** : Plier puis déplier la carte
- **Cause** : La flèche était cherchée sous un ancien nom
- **Correction** : Nom corrigé
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vue pliée et dépliée en jeu

### F328 · Fusion : la part de la monture était oubliée

- **Emplacement** : Menu Dragons, Fusion
- **Reproduction** : Choisir sa monture pour la fusion
- **Cause** : Seuls les dragons posés étaient comptés
- **Correction** : La monture compte pour moitié, comme dans la production
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : tests/fusion.spec.luau ; en jeu : 194 par minute pour une monture

### F329 · Bandeau de l'introduction : ancien style, trop bas au téléphone

- **Emplacement** : Introduction, recherche d'un adversaire, « Quitter » la piste
- **Reproduction** : Commencer une partie au téléphone
- **Cause** : Dessiné à part, à une place fixe
- **Correction** : Un seul bandeau au style du jeu, placé par l'interface ; boutons d'au moins 42 pixels au doigt
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Neuf formats simulés : texte entier, rien de couvert ; « Annuler » essayé sur une vraie recherche ; planche 20

### F330 · Calculs faits à chaque image pour des objets lointains

- **Emplacement** : Socles du Roll, dragons des bases
- **Reproduction** : Relever le coût des scripts avec quatre bases pleines
- **Cause** : Aucun arrêt selon la distance
- **Correction** : Rien n'est calculé quand l'objet est loin
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Socles : 0,09 puis 0,03 ms par image ; total des scripts inchangé, environ 2 ms (Studio réduit : ce n'est pas une mesure d'images par seconde)

### F331 · L'appareil et le niveau de qualité étaient relus à chaque image

- **Emplacement** : Tous les écrans, en permanence
- **Reproduction** : Relever le coût des scripts (`tools/studio/cout_scripts.luau`)
- **Cause** : La règle qui reconnaît l'appareil tournait à chaque image
- **Correction** : Relus une fois par seconde
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 12,7 puis 0,7 ms de scripts par seconde ; niveaux vérifiés sur cinq appareils simulés

### F332 · Téléphone : toute l'interface était refaite après chaque fermeture de fenêtre

- **Emplacement** : Interface, téléphone
- **Reproduction** : Ouvrir puis fermer un menu au téléphone
- **Cause** : La barre de Roblox glisse pendant 0,3 s ; mesurée en route, elle paraissait changée
- **Correction** : La mesure attend la fin du glissement
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Galaxy A06 simulé : aucune reconstruction après la fermeture

### F335 · Près d'un incubateur, « Fusionner » pouvait rester affiché

- **Emplacement** : Base, autel de fusion
- **Reproduction** : Arriver dans une base qui se charge lentement
- **Cause** : Les incubateurs arrivés après l'autel n'étaient jamais pris en compte
- **Correction** : La liste est relue tant qu'elle n'est pas complète
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : En jeu : incubateur arrivé après l'autel, « Fusionner » s'efface

### F338 · Fond d'un biome : quelques studs où le gardien ne pouvait ni attraper ni abandonner

- **Emplacement** : Fond des biomes 1 à 11
- **Reproduction** : Voler un œuf, s'arrêter 14 à 22 studs derrière la frontière
- **Cause** : Distance d'abandon comptée depuis la frontière, pas depuis l'endroit où il s'arrête
- **Correction** : Les deux distances partent du même point (`GuardianChase.ARRET_FOND`)
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : tests/guardianchase.spec.luau, 12 biomes ; en jeu, biome 1 : œuf repris à 13 studs, abandon à 17

### F342 · Téléphone : la bulle de conseil se posait sur « Recherche d'un adversaire »

- **Emplacement** : Conseils, téléphone
- **Reproduction** : Chercher un adversaire avec un conseil affiché
- **Cause** : Place calculée sans tenir compte de ce bandeau
- **Correction** : Repliée, la bulle se pose à côté ; dépliée, elle efface le bandeau le temps de la lire
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Galaxy A06 simulé : bandeau effacé, puis revenu ; planche 21

### F343 · La commande « créer un dragon » de l'admin prenait l'habitat gardé

- **Emplacement** : Menu admin
- **Reproduction** : Créer un dragon pour un joueur en selle sur le premier dragon
- **Cause** : Elle n'avait pas reçu la règle de la place gardée
- **Correction** : Même règle que partout
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : tests/transactions.spec.luau (règle commune) ; commande non essayée en jeu

### F346 · iPad : filtres et petites pastilles trop bas pour le doigt

- **Emplacement** : Fenêtres à filtres, iPad
- **Reproduction** : Toucher un filtre de « Dragons » sur un iPad
- **Cause** : Hauteur de 22 à 24 pixels
- **Correction** : Plus hauts dès que l'on joue au doigt
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : iPad simulés : aucun bouton sous 30 pixels dans Dragons, Fusion, Compagnons et Lézards

### F347 · Manette : « Onglet suivant » annoncé dans une fenêtre sans onglet

- **Emplacement** : Fenêtre Lézards, manette
- **Reproduction** : Ouvrir « Lézards » avec une manette
- **Cause** : La légende ne comptait pas les onglets
- **Correction** : Annoncé seulement s'il y a plusieurs onglets
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Xbox simulée : « Choisir, Fermer » seulement

### F350 · Un compagnon restait invisible après le baptême de l'air

- **Emplacement** : Compagnons
- **Reproduction** : Faire le baptême sur un compagnon, puis descendre
- **Cause** : La descente ne redonnait pas la liste des compagnons
- **Correction** : Liste renvoyée à chaque descente
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : tests/transactions.spec.luau ; baptême non rejoué en jeu

### F351 · « Ne plus monter » absent après avoir choisi une autre monture en selle

- **Emplacement** : Fenêtre Montures
- **Reproduction** : En selle sur le premier dragon, choisir une autre monture, descendre
- **Cause** : L'ancien dragon restait annoncé comme monture de départ
- **Correction** : État renvoyé à chaque descente
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : tests/transactions.spec.luau ; en jeu : état remis à zéro à la descente

### F354 · Manette : à l'ouverture, la sélection partait sur la première carte

- **Emplacement** : Fenêtres à cartes, manette
- **Reproduction** : Choisir une carte de la 2e rangée, fermer, rouvrir
- **Cause** : La carte choisie n'était pas encore dessinée
- **Correction** : Elle est dessinée en premier
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Xbox simulée : carte choisie de la 2e rangée sélectionnée dès l'ouverture

### F355 · Manette : la sélection se perdait après un long défilement

- **Emplacement** : Fenêtres à cartes, manette
- **Reproduction** : Descendre de plusieurs écrans dans la collection
- **Cause** : La carte sélectionnée était détruite en sortant de l'écran
- **Correction** : Elle est gardée tant qu'elle est sélectionnée
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Xbox simulée : même carte après quatre écrans, aller et retour

### F356 · Téléphone : un bouton changeait de taille en boucle

- **Emplacement** : Menu Dragons, bouton Vitesse
- **Reproduction** : iPhone 7 simulé, ouvrir « Dragons » avec un prix long
- **Cause** : Le texte réduit changeait la place disponible, et ainsi de suite
- **Correction** : Pour un même texte, la taille ne peut que diminuer
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 82 changements et 9 avertissements avant, 3 et 0 après

### F360 · Probabilités du Roll : la croix rouge était cachée derrière le bandeau

- **Emplacement** : Panneau du Roll
- **Reproduction** : Toucher « Probabilités »
- **Cause** : Le bandeau était dessiné par-dessus la croix
- **Correction** : La croix passe devant
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC et Galaxy A06 simulé ; planche 25

### F361 · « Qui laisse sa place ? » : les cartes sortaient de la fenêtre

- **Emplacement** : Compagnons
- **Reproduction** : Avoir trois compagnons, en choisir un quatrième
- **Cause** : Taille des cartes calculée sans la hauteur du bandeau
- **Correction** : Les trois cartes tiennent dans le cadre
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu sur PC ; planche 25

### F362 · « Œuf rare repéré » s'affichait sous « Recherche d'un adversaire »

- **Emplacement** : Écran de jeu
- **Reproduction** : Chercher un adversaire quand un œuf rare apparaît
- **Cause** : La nouvelle annonce se posait à la même hauteur
- **Correction** : Elle se pose dessous ; plus étroite au téléphone
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC et Galaxy A06 simulé ; planche 25

### F363 · Téléphone : le titre du gardien couvrait l'objectif

- **Emplacement** : Entrée du repaire d'un gardien
- **Reproduction** : Entrer dans le biome 3 avec un téléphone
- **Cause** : Largeur fixée à 60 % de l'écran
- **Correction** : Titre plus étroit, posé entre les boutons
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Galaxy A06 simulé ; planche 25

### F364 · Télé : « À pied » était coupé par le bord des fenêtres

- **Emplacement** : Écran de jeu, télé
- **Reproduction** : Xbox simulée, ouvrir « Arène »
- **Cause** : Cette étiquette ne suivait pas la règle des boutons coupés
- **Correction** : Elle s'efface quand une fenêtre la touche
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Xbox simulée : Rebirth et Dragons ; planche 24b

### F365 · Téléphone : recherche et filtres trop bas pour le doigt

- **Emplacement** : Dragons, Compagnons, Lézards, Incubateurs, Index
- **Reproduction** : Toucher un filtre sur un petit téléphone
- **Cause** : Hauteur prévue pour la souris
- **Correction** : 26 pixels au moins ; toute la ligne « Manquants seulement » réagit
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Galaxy A06 et iPhone 7 simulés

### F366 · « Où les trouver ? » répondait par une longue phrase

- **Emplacement** : Index
- **Reproduction** : Index, toucher « Où les trouver ? »
- **Cause** : Liste de biomes écrite à la suite
- **Correction** : Les œufs sont montrés en images, la meilleure chance d'abord
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Galaxy A06 et iPhone 7 simulés ; planche 24a

### F367 · Arène au téléphone : texte serré, « Placer » trop bas pour le doigt

- **Emplacement** : Fenêtre Arène, téléphone
- **Reproduction** : Ouvrir « Arène » sur un petit téléphone
- **Cause** : Texte prévu pour un grand écran
- **Correction** : Phrase plus courte, médaille à côté du rang, boutons plus hauts
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Galaxy A06 et iPhone 7 simulés ; planche 24a

### F368 · Petite tablette : le panneau du Roll coupait « Réglages » et cachait un message

- **Emplacement** : Base, devant le levier
- **Reproduction** : Redmi Pad simulé, s'approcher du levier pendant une annonce
- **Cause** : Panneau remonté sans regarder ce qu'il touche
- **Correction** : « Réglages » s'efface tant qu'on reste devant le levier ; le message se pose à gauche du panneau
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Redmi Pad et Galaxy A06 simulés ; planche 25

### F369 · « Lézards débordés » affiché alors qu'ils se reposaient tous

- **Emplacement** : Écran de jeu
- **Reproduction** : Mettre tous ses lézards au repos
- **Cause** : Aucun lézard au travail était compté comme des lézards trop lents
- **Correction** : « Lézards au repos », avec le bon conseil ; l'objectif ne propose plus d'acheter leur vitesse
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu en jeu ; planche 25

### F374 · Cliquer à côté d'une fenêtre la faisait disparaître d'un coup

- **Emplacement** : Toutes les fenêtres
- **Reproduction** : Ouvrir « Dragons », cliquer sur le décor
- **Cause** : Le clic était pris pour l'ordre « ferme sans glisser »
- **Correction** : Elle glisse, comme avec la croix
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC : position suivie image par image, sortie en 0,15 s

### F375 · Petit téléphone : croix, onglets et boutons trop petits pour le doigt

- **Emplacement** : Toutes les fenêtres
- **Reproduction** : iPhone 7 simulé, mesurer les boutons
- **Cause** : Tailles réduites avec l'écran, sans minimum
- **Correction** : 30 pixels au moins partout (`Kit.auDoigt`)
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : iPhone 7, Galaxy A06 et iPad 10 simulés : seul l'interrupteur « Manquants » est plus petit, mais toute sa ligne réagit

### F378 · Fusion du dragon de départ : la carte montrait un autre animal

- **Emplacement** : Fusion
- **Reproduction** : Fusionner le dragon de départ avec un Voltrave
- **Cause** : Son apparence exclusive n'était pas transmise à la carte du résultat
- **Correction** : Elle est transmise à toutes les cartes
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : En jeu, la carte contient bien le modèle Fulguraile ; image à regarder, Studio affiché

### F379 · Fusion refusée : les deux dragons choisis étaient remplacés

- **Emplacement** : Fusion
- **Reproduction** : Choisir une paire, manquer d'argent au moment de confirmer
- **Cause** : Le choix était effacé dès l'envoi
- **Correction** : Il reste, avec la raison du refus
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC : « Pas assez d'argent (938 pièces) », la paire reste ; planche 26b

### F380 · Dragons : la fiche restait sur un dragon absent de la liste

- **Emplacement** : Dragons
- **Reproduction** : Choisir un dragon sans mutation, puis toucher « Mutations »
- **Cause** : La fiche ne suivait que la recherche, pas les filtres
- **Correction** : Elle passe au premier dragon montré
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC : Voltrave choisi, puis « Mutations » : la fiche passe à Alpha Draconis

### F386 · La rareté « Secret » ne se lisait pas

- **Emplacement** : Toutes les cartes
- **Reproduction** : Regarder la carte d'un dragon Secret
- **Cause** : Texte presque noir sur fond sombre
- **Correction** : Écrite dans sa teinte claire
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC : L'Origine Fêlée

### F387 · Écran tactile : toucher les statistiques ouvrait l'Index

- **Emplacement** : Écran de jeu
- **Reproduction** : Toucher l'argent, puis le bas du panneau
- **Cause** : Le doigt passait au travers
- **Correction** : Le toucher ferme le panneau
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : iPhone 7, Galaxy A06 et iPad 10 simulés

### F388 · Taille « Grande » : l'heure couvrait la fin de « Sauvage »

- **Emplacement** : Écran de jeu, petit téléphone
- **Reproduction** : iPhone 7 simulé, taille « Grande »
- **Cause** : Largeurs prévues pour la taille normale
- **Correction** : Les deux boutons se resserrent, l'heure prend le reste
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : iPhone 7 et Galaxy A06 simulés ; planche 26c

### F389 · Taille « Grande » : « Monture » disparaissait près du levier

- **Emplacement** : Base, téléphone
- **Reproduction** : Galaxy A06 simulé, taille « Grande », s'approcher du levier
- **Cause** : Le panneau du Roll montait jusqu'à lui
- **Correction** : Panneau réduit juste ce qu'il faut
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : iPhone 7 et Galaxy A06 simulés ; planche 26c

### F390 · La couleur des boutons ne voulait pas toujours dire la même chose

- **Emplacement** : Fusion, Rebirth, Arène, Réglages, Dragons
- **Reproduction** : Comparer « Fusionner » (rose), « Duel classé » (or), « Annuler la recherche » (gris)
- **Cause** : Couleurs choisies écran par écran
- **Correction** : Vert : action ou achat possible ; gris : impossible ; or : déjà choisi ; bleu : aller ailleurs ; rouge : fermer ou danger
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC, téléphone, tablette et télé simulés ; planches 26b et 26c

### F391 · « Orbe » écrit au féminin, « x2 », « / min »

- **Emplacement** : Tous les écrans
- **Reproduction** : Lire « La première orbe »
- **Cause** : Faute répétée d'un écran à l'autre
- **Correction** : « Un orbe », « ×2 » et « /min » partout
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Recherche dans tous les textes : plus aucun cas ; vu dans l'aide et sur les fiches

### F392 · « Lézards au repos » alors que le lézard explorait

- **Emplacement** : Écran de jeu
- **Reproduction** : Un seul lézard, « Explorer avec moi »
- **Cause** : L'alerte comptait seulement ceux du collecteur
- **Correction** : « Aucun lézard actif »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : PC et iPhone 7 simulé

### F393 · Aperçu 3D : erreur dans le journal en fermant vite une fenêtre

- **Emplacement** : Dragons, Lézards, Montures
- **Reproduction** : Fermer la fenêtre pendant que l'anneau tourne
- **Cause** : La boucle de l'anneau continuait sur un objet déjà jeté
- **Correction** : Elle s'arrête avec la fenêtre
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Journal sans erreur pendant toutes les parties d'essai du lot

### F394 · Téléphone : « Probabilités » mordait sur sa phrase

- **Emplacement** : Panneau du Roll
- **Reproduction** : Galaxy A06 simulé, s'approcher du levier
- **Cause** : Bouton agrandi pour le doigt sans déplacer la phrase
- **Correction** : Lignes resserrées, bouton posé en bas
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Galaxy A06 et iPhone 7 simulés, tailles « Normale » et « Grande »

### F395 · « Favoris » vide n'expliquait pas comment en avoir

- **Emplacement** : Dragons
- **Reproduction** : Toucher « Favoris 0 »
- **Cause** : Même phrase que pour les autres filtres
- **Correction** : « Touche le cadenas d'un dragon pour le garder ici. »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : iPhone 7 simulé ; planche 26c

### F403 · Tapis de vente : cristaux en cubes, pièce sans dessin

- **Emplacement** : Bases
- **Reproduction** : Regarder le tapis vert
- **Cause** : Pièces provisoires
- **Correction** : Cristaux taillés, pièce frappée
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 2e séance ; planche 28a

### F420 · Petits restes : champignon dans un gardien, lampes sans colonne, épis en l'air

- **Emplacement** : Biomes 2, 4, 9, 10, 12
- **Reproduction** : Regarder les abords des repaires
- **Cause** : Pièces retirées une par une, leur moitié lumineuse restait
- **Correction** : Un décor est retiré en entier
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance

### F425 · Annonces qui se gênent

- **Emplacement** : Écran de jeu
- **Reproduction** : Voler un œuf rare, rentrer à la base
- **Cause** : Chaque annonce s'affichait sans regarder les autres
- **Correction** : Une à la fois ; titre rare au-dessus de l'œuf ; « Y aller » seulement de loin
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : Banc automatique ; vu en jeu : « Y aller » seulement de loin, annonces l'une après l'autre

### F430 · L'écran de jeu descendait pendant la première seconde

- **Emplacement** : Écran de jeu
- **Reproduction** : Entrer dans le jeu
- **Cause** : La hauteur de la barre de Roblox arrivait après l'affichage
- **Correction** : L'écran attend cette hauteur, 1,5 s au plus
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu en jeu au téléphone simulé, deux arrivées : l'écran ne bouge plus

### F438 · Carte de résultat par-dessus les cornes et les ailes

- **Emplacement** : Éclosion, fusion
- **Reproduction** : Faire éclore un grand dragon
- **Cause** : Scène centrée sans tenir compte de la carte
- **Correction** : Scène décalée du côté libre
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance, éclosion et fusion

### F439 · Ligne sombre dans le pavage de la cour

- **Emplacement** : Bases
- **Reproduction** : Regarder l'entrée de la cour
- **Cause** : Deux dallages superposés
- **Correction** : Bord à bord, à la même hauteur
- **Statut** : programmé · synchronisé
- **Preuve** : Vu le 24/12, 3e séance : le bord des dalles restait une ligne nette. Bordure de pierre au lot 25 ; Image calculée ; à regarder dans Roblox

### F440 · « La nuit tombe » affiché à l'arrivée, en fin de nuit

- **Emplacement** : Écran de jeu
- **Reproduction** : Entrer dans le jeu la nuit
- **Cause** : L'annonce partait au démarrage du serveur
- **Correction** : Pas d'annonce au démarrage
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance, arrivée de nuit

### F443 · Halo du compte à rebours : rectangle pâle aux bords francs

- **Emplacement** : Introduction, incubateur
- **Reproduction** : Regarder la fin du compte à rebours
- **Cause** : Un seul faisceau large
- **Correction** : Trois largeurs superposées
- **Statut** : programmé · synchronisé
- **Preuve** : Vu le 24/12, 3e séance : halo encore en bandes. Dégradé rond au lot 25 ; image à regarder ; planche 29h

### F444 · Quatre cerisiers au même endroit dans les quatre bases

- **Emplacement** : Bases
- **Reproduction** : Regarder les bases du ciel
- **Cause** : Même décor répété sans air
- **Correction** : Deux cerisiers, contre le mur du fond
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance

### F449 · Collecteur : anneau de runes brisé, griffes posées sur l'eau

- **Emplacement** : Bases
- **Reproduction** : Regarder le bassin de près
- **Cause** : Segments trop courts, rochers trop hauts
- **Correction** : Segments joints aux angles, rochers posés au fond
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance

### F450 · Paniers des lézards : trois tambours pleins

- **Emplacement** : Bases
- **Reproduction** : Regarder le coin des lézards
- **Cause** : Pièces provisoires
- **Correction** : Paniers ouverts, cerclés, garnis de paille
- **Statut** : programmé · synchronisé
- **Preuve** : Vu le 24/12, 3e séance : le dessus restait un bouchon plein. Paniers creux au lot 25 ; Image calculée ; à regarder dans Roblox ; planche 29e

### F454 · Frise du Colisée en tôle d'usine

- **Emplacement** : Colisée
- **Reproduction** : Regarder la frise de près
- **Cause** : Mauvaise matière
- **Correction** : Métal lisse
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance ; planche 29b

### F455 · Longues barres dorées sur les toits

- **Emplacement** : Colisée
- **Reproduction** : Regarder les tours
- **Cause** : Épis provisoires
- **Correction** : Boule, hampe fine, fanion
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance ; planche 29b

### F456 · Mur nu sous le trône, en face de la caméra de combat

- **Emplacement** : Colisée
- **Reproduction** : Lancer un duel
- **Cause** : Rien n'y avait été posé
- **Correction** : Grande tenture aux armes du Colisée
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance ; planche 29b

### F458 · Nom du Colisée brun sur gris, illisible

- **Emplacement** : Colisée
- **Reproduction** : Lire le nom depuis la place
- **Cause** : Contraste trop faible
- **Correction** : Lettres d'or sur bois sombre cerclé d'or
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance ; planche 29b

### F459 · Pupitre d'inscription : un simple bloc

- **Emplacement** : Colisée
- **Reproduction** : S'approcher du pupitre
- **Cause** : Pièce provisoire
- **Correction** : Lutrin sculpté, livre des duels ouvert
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance

### F461 · Orbes et traînées des tornades claires brûlées en blanc

- **Emplacement** : Bases, cinq stades de tornade
- **Reproduction** : Regarder la tornade au stade Solaire ou Céleste
- **Cause** : Couleurs pâles au néon
- **Correction** : Couleurs franches et corrigées
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance : stades 2, 5, 7, 8 et 9 ; planche 29c. Le stade 11 est la fiche F489

### F462 · Deux lézards au repos cachent le compteur du collecteur

- **Emplacement** : Bases
- **Reproduction** : Lire le compteur depuis l'entrée
- **Cause** : Couloirs à 2 studs du milieu
- **Correction** : Attente de part et d'autre du compteur
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Mesuré en jeu, Studio réduit avec dix lézards

### F468 · Un joueur pouvait tomber derrière la herse et y rester

- **Emplacement** : Colisée
- **Reproduction** : Voler puis se laisser tomber entre la herse et le mur
- **Cause** : Vide de deux studs
- **Correction** : Rempli jusqu'au mur et jusqu'au-dessus de l'arche
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Mesuré en jeu, Studio réduit : plus de vide

### F471 · Piste : runes sous les dalles, astérisque au centre

- **Emplacement** : Bases
- **Reproduction** : Regarder la piste du dessus
- **Cause** : Runes posées trop bas
- **Correction** : Œil de dragon et huit runes sur médaillons
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance ; planche 29a

### F472 · Pierre rayée la nuit à l'entrée des bases

- **Emplacement** : Bases
- **Reproduction** : Regarder le mur de nuit
- **Cause** : Faces exactement confondues
- **Correction** : Décalées d'un dixième de stud
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu le 24/12 après correction, Studio affiché, 3e séance, de nuit

### F473 · Base d'un débutant : quatre places vides à côté du premier socle

- **Emplacement** : Bases
- **Reproduction** : Regarder le Roll au début du jeu
- **Cause** : Rien n'annonçait les socles à acheter
- **Correction** : Dalle et losange éteint, remplacés à l'achat
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Vu en jeu : achat au panneau, la dalle laisse place au socle

### F476 · Collines en marches d'escalier, pieds des arcs du biome 8 en pavés

- **Emplacement** : Limites de la carte, biome 8
- **Reproduction** : Regarder l'horizon
- **Cause** : Boules et pavés trop peu nombreux
- **Correction** : Boules intermédiaires, roche en couches
- **Statut** : programmé · synchronisé
- **Preuve** : Vu le 24/12, 3e séance : collines acceptées ; pieds des arcs encore en pile de papier. Colonnes de falaise entières au lot 25 ; Image calculée ; à regarder dans Roblox

### F480 · Biomes 10 à 12 : or marron, gardien noir sur noir, sol presque noir la nuit

- **Emplacement** : Biomes 10 à 12
- **Reproduction** : Traverser de nuit
- **Cause** : Teintes trop sombres sur toute la pierre
- **Correction** : Monuments, chemin et lumières éclaircis
- **Statut** : programmé · synchronisé
- **Preuve** : Vu le 24/12, 3e séance : ors et monuments bons ; sol du biome 10 encore presque noir la nuit. Éclairci la nuit seulement au lot 25 (mesuré en jeu : exposition 0,55 le jour, 1,40 la nuit) ; image à regarder

### F483 · Entrée de quatre repaires presque cachée par des piles de roche

- **Emplacement** : Biomes 2, 6, 8 et 11
- **Reproduction** : Chercher l'entrée du repaire
- **Cause** : Déjà ainsi dans les maquettes
- **Correction** : Cinq piles de roche retirées au lot 25
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : Mesuré en jeu le 26/12, Studio réduit : plus aucune pile aux six endroits (cinq piles, celle du biome 8 servant aussi au 11). Le bilan du 24 décembre les disait encore en place par erreur ; planche 30b

### F484 · Sol coupé net entre deux biomes, loin du chemin

- **Emplacement** : Huit frontières : 3-4 à 6-7 et 8-9 à 11-12, de chaque côté du chemin
- **Reproduction** : Regarder la pente en volant
- **Cause** : Couleur peinte dans le maillage de chaque relief, sans raccord avec le voisin
- **Correction** : Couleurs fondues de part et d'autre, formes inchangées (`install_monde9_lot26.luau`)
- **Statut** : programmé · synchronisé
- **Preuve** : Écart de couleur moyen mesuré le long des frontières : 1 à 45 avant, 0 à 2 après ; reliefs relevés en jeu, Studio réduit ; image calculée ; à regarder dans Roblox ; planche 30a

### F485 · Traits noirs sur les gardiens, falaise nue au biome 2

- **Emplacement** : Douze gardiens ; biome 2, falaise ouest
- **Reproduction** : Regarder de près les plumes et les dents d'Auréon, puis la falaise à côté de la cascade ouest du biome 2
- **Cause** : Des faces plus fines qu'un point de la texture tombaient sur son fond noir ; aucune colonne de roche au sud de la cascade
- **Correction** : Fond des douze textures rempli, chaque face fine reprend la couleur de la face voisine (`install_textures_gardiens.luau`) ; quatre colonnes de roche et deux rochers
- **Statut** : programmé · synchronisé
- **Preuve** : En jeu le 27/12, Studio réduit : les douze gardiens portent leur nouvelle texture, 346 ressources chargées sur 346 ; image calculée ; à regarder dans Roblox ; planche 30b

### F498 · Petits défauts des bases et du village

- **Emplacement** : Bases, village
- **Reproduction** : Faire le tour d'une base et de la place
- **Cause** : Arc bleu au bord de la place, base nue de la fontaine, dos des classements, seuil de la porte, coins des murs, emplacements fermés, panneaux vides de loin
- **Correction** : Dix retouches
- **Statut** : programmé · synchronisé
- **Preuve** : Pièces en place en jeu, place traversée sans sauter ; image calculée ; à regarder dans Roblox ; planche 29e

### F499 · Colisée : jours entre les travées, bannières cachées par la porte

- **Emplacement** : Colisée
- **Reproduction** : Regarder la façade
- **Cause** : Travées trop courtes de quelques dixièmes
- **Correction** : Longueur exacte ; bannières écartées
- **Statut** : programmé · synchronisé
- **Preuve** : Image calculée ; à regarder dans Roblox ; planche 29e

### F500 · Petits défauts des biomes 1 à 4

- **Emplacement** : Biomes 1 à 4
- **Reproduction** : Longer les frontières et les étangs
- **Cause** : Lames de falaise nues, mousse en plaques, lamelles de champignon, ors du sphinx, temple du marais, rive de l'oasis
- **Correction** : Six maillages et leurs rochers repris
- **Statut** : programmé · synchronisé
- **Preuve** : Image calculée ; à regarder dans Roblox

### F501 · Petits défauts des biomes 5 à 8 et 11

- **Emplacement** : Biomes 5 à 8, 11
- **Reproduction** : Lever les yeux
- **Cause** : Aurores en dents de scie, chute de lave coupée, fentes en tirets, éclairs à côté de leurs disques, fil des nids en l'air, lampes éteintes
- **Correction** : 17 maillages retouchés dans Studio, anciens numéros gardés
- **Statut** : programmé · synchronisé
- **Preuve** : En place en jeu ; image calculée ; à regarder dans Roblox ; planche 29f

### F502 · Petits défauts des biomes 9, 10 et 12

- **Emplacement** : Biomes 9, 10, 12
- **Reproduction** : Faire le tour du palais
- **Cause** : Chutes en fil vues de côté ou sorties du mur, entrée du repaire bouchée, lampes éteintes, flèches sans pied, roseaux sous une patte, deux écritures de portes
- **Correction** : Chute refaite, becs de marbre, socles, nom gravé pareil sur les douze portes
- **Statut** : programmé · synchronisé
- **Preuve** : Noms et chutes relevés en jeu ; image calculée ; à regarder dans Roblox ; planche 29g

### F503 · Petits défauts des scènes et des fenêtres

- **Emplacement** : Éclosion, duel, Roll, listes
- **Reproduction** : Jouer chaque scène
- **Cause** : Bulle « Nouveau dragon » avant la scène, pierre « Libre » sous un œuf, textes du duel sur les dragons, invite du levier pendant le tirage, lézards devant la fusion, portraits coupés
- **Correction** : Neuf retouches
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Jouées et mesurées en jeu le 24/12, Studio réduit ; planche 29h

### F504 · Nom du gardien écrit en travers de sa tête levée

- **Emplacement** : Biomes
- **Reproduction** : Faire rugir un gardien
- **Cause** : Hauteur prise tête basse
- **Correction** : Nom 15 % plus haut
- **Statut** : programmé · synchronisé
- **Preuve** : Image à regarder

### F505 · Derniers petits restes, sans effet sur le jeu

- **Emplacement** : Dragons
- **Reproduction** : Regarder de très près
- **Cause** : Une plume isolée sur quelques dragons à facettes (dépend de F56), ailes presque blanches de Voltrave à l'éclosion, portraits plats des mutants dans les listes, légers écarts de teinte de trois espèces
- **Correction** : Renvoyer des portraits (envoi de fichiers bloqué pour l'instant)
- **Statut** : OUVERT
- **Preuve** : Vu le 24/12, Studio affiché, 3e séance

### F507 · Dragon de départ : cadre vide toute la partie après un téléchargement raté

- **Emplacement** : Fenêtres Dragons et Montures
- **Reproduction** : Couper le réseau pendant le premier affichage de sa carte
- **Cause** : Un modèle incomplet est caché pour laisser voir le dessin ; ce dragon n'en a pas
- **Correction** : Sans dessin derrière, le modèle reste affiché
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Mesuré en jeu le 24/12, Studio réduit : avec un vrai téléchargement refusé, l'aperçu reste visible, rouvert aussi

### F508 · Éclosion passée aussitôt : carte vide pendant une seconde

- **Emplacement** : Éclosion
- **Reproduction** : Appuyer sur « Passer » dans la première seconde
- **Cause** : L'anneau d'attente n'apparaissait qu'après deux secondes
- **Correction** : Anneau après 0,6 s
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Mesuré en jeu le 24/12, Studio réduit : anneau à 0,6 s, modèle à 1,0 s

### F509 · « Manche gagnée ! » reste écrit au-dessus de la fenêtre de résultat

- **Emplacement** : Duel
- **Reproduction** : Finir un duel
- **Cause** : Texte jamais effacé ; remonté au lot 25, il n'était plus caché par la fenêtre
- **Correction** : Effacé à l'arrivée du résultat
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Mesuré en jeu le 24/12, Studio réduit : plus aucun texte sous le résultat, après 0,5 et 3 s

### F510 · Duel filmé dans le vide s'il commence pendant la secousse d'une éclosion rare

- **Emplacement** : Duel, éclosion
- **Reproduction** : Entrer en duel pendant la secousse d'un œuf rare
- **Cause** : La secousse continuait d'écrire la caméra une fois sa scène fermée
- **Correction** : Elle s'arrête avec l'écran de la scène
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Mesuré en jeu le 24/12, Studio réduit : duel déclenché en pleine secousse, aucune image dans le vide ; 0 cas sur 96 en simulation (47 avant)

### F511 · Les grands lézards traversent la nouvelle enseigne « Vente »

- **Emplacement** : Bases
- **Reproduction** : Activer cinq ou sept lézards à collerette
- **Cause** : Enseigne posée à 3 studs du sol, au-dessus de deux couloirs
- **Correction** : Relevée à 5,08 studs ; test `basereference`
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Mesuré en jeu le 24/12, Studio réduit : bas des quatre enseignes à 5,08 studs, plus grand lézard 4,97 ; planche 29e

### F512 · On s'enfonce dans la margelle de la fontaine

- **Emplacement** : Village
- **Reproduction** : Sauter sur le bord de la fontaine
- **Cause** : Pièce posée sans collision au lot 25
- **Correction** : Collision en anneau, milieu ouvert
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Mesuré en jeu le 24/12, Studio réduit : le personnage tient debout dessus, le bassin reste ouvert

### F513 · Duel commencé juste après un vol : vue penchée jusqu'à la fin

- **Emplacement** : Duel, vol
- **Reproduction** : Descendre de sa monture en plein virage, puis entrer en duel
- **Cause** : Le roulis de vol s'appliquait aussi à la caméra fixe du duel
- **Correction** : Roulis, anticipation et champ de vision du vol réservés à la caméra du joueur
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Mesuré en jeu le 24/12, Studio réduit : descente à 6,8° de roulis, duel 0,05 s plus tard : 0,00° et champ de 55° tenus

### F514 · Lézard explorateur à moitié transparent après une fusion

- **Emplacement** : Fusion
- **Reproduction** : Fusionner avec un lézard explorateur près de la caméra, puis s'éloigner
- **Cause** : Sa transparence du moment était rendue à la fin, alors qu'il s'était éloigné
- **Correction** : Il sort de l'image pendant la scène, comme les lézards de la base
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : Mesuré en jeu le 24/12, Studio réduit : absent pendant la fusion, opaque après

### F515 · Facettes blanches sur les gardiens sombres

- **Emplacement** : Biomes 10 et 11
- **Reproduction** : Regarder Nécrospire ou Abyssal face au soleil
- **Cause** : Pas une erreur de texture : le soleil se reflète en blanc sur le plastique lisse des facettes plates
- **Correction** : Matière mate pour ces gardiens, à choisir Studio affiché
- **Statut** : OUVERT
- **Preuve** : Vu le 24/12, Studio affiché ; sans effet sur le jeu
