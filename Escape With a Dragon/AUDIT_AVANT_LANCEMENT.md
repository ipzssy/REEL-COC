# AUDIT AVANT LANCEMENT

Contrôle qualité avant lancement. Chaque défaut a une fiche ; l'état est mis à jour à chaque lot.

Quatre niveaux de preuve, jamais confondus : **programmé** (écrit), **synchronisé** (dans la place privée), **testé
automatiquement** (bancs hors ligne), **vu en jeu** (regardé dans Roblox Studio, 3D visible, profil d'essai isolé).

Captures : `CAPTURES/AUDIT_AVANT_LANCEMENT/`. Le jeu n'est pas publié ; la sauvegarde personnelle n'est jamais utilisée.

## Où on en est

| Gravité | Total | Réglés | Restants |
|---|---|---|---|
| P0 (perte de données, faille majeure ou jeu bloqué) | 1 | 0 | 1 |
| P1 (problème important de jeu, de progression ou de performance) | 23 | 0 | 23 |
| P2 (défaut secondaire visuel, ergonomique ou fonctionnel) | 37 | 0 | 37 |
| P3 (finition, facultatif) | 9 | 0 | 9 |

« Réglé » = vu en jeu, ou prouvé par un test automatique quand le défaut ne se voit pas à l'écran.

## Défauts restants

| Id | Gravité | Défaut | État |
|---|---|---|---|
| C2 | P0 | Sauvegardes Roblox indisponibles : le joueur reçoit un profil vide | OUVERT |
| C1 | P1 | Départ pendant le chargement : sauvegarde verrouillée jusqu'à 3 minutes | OUVERT |
| C4 | P1 | Orbes portés par les lézards perdus à la déconnexion | OUVERT |
| C6 | P1 | Profil complet renvoyé à chaque joueur toutes les secondes | OUVERT |
| C7 | P1 | Une erreur sur un joueur bloque la boucle pour tous | OUVERT |
| F1 | P1 | Première image : le débutant tourne le dos à son objectif | OUVERT |
| F2 | P1 | Le chemin de lumière traverse les murs | OUVERT |
| F3 | P1 | Le gardien ne rattrape jamais un joueur qui court | OUVERT |
| F9 | P1 | « Poser l'œuf » refusé alors que l'invite est affichée | OUVERT |
| F10 | P1 | Monter le premier dragon demande trois clics et annonce « Aucune selle » | OUVERT |
| F11 | P1 | Choisir le premier dragon comme monture vide la base et coupe le revenu de moitié | OUVERT |
| F13 | P1 | Portrait et modèle 3D faux pour le dragon reçu | OUVERT |
| F15 | P1 | Anneaux de vol hors de l'écran et aucune touche indiquée | OUVERT |
| F16 | P1 | « Cours sur la piste » alors que le joueur est en vol | OUVERT |
| F20 | P1 | Après l'introduction, les conseils ne parlent ni du Roll gratuit, ni du prochain œuf | OUVERT |
| F22 | P1 | La fenêtre des cadeaux du jour s'ouvre sur la fin de l'introduction | OUVERT |
| F28 | P1 | Un clic dans une zone vide d'une fenêtre la ferme | OUVERT |
| F36 | P1 | Les profils d'essai écrivent dans le vrai classement de l'Arène | OUVERT |
| F38 | P1 | On peut monter sur son dragon ou se téléporter pendant un duel | OUVERT |
| F50 | P1 | Entraînement gratuit sans bouger en portant un œuf | OUVERT |
| F53 | P1 | 6 000 pièces dorment à 30 minutes : rien ne suggère les bonnes améliorations | OUVERT |
| F58 | P1 | Mutations : les deux dragons sculptés deviennent un damier de couleurs | OUVERT |
| F54 | P1 | Biomes 10, 11 et 12 : aspect de prototype | ACCORD REQUIS |
| F56 | P1 | 91 dragons sur 93 restent à facettes, à côté de deux dragons sculptés | ACCORD REQUIS |
| C10 | P2 | Habitat acheté sur le panneau : le dragon en attente n'y est pas placé | OUVERT |
| C11 | P2 | Une base libérée garde les orbes du joueur précédent | OUVERT |
| C13 | P2 | Retirer, libérer ou fusionner le dragon monté : descente brutale ou monture fantôme | OUVERT |
| C15 | P2 | Annonces d'œufs légendaires possibles en rafale | OUVERT |
| F4 | P2 | Bandeaux empilés en haut pendant la poursuite | OUVERT |
| F5 | P2 | Pendant l'introduction, l'objectif contredit la consigne et tous les menus sont affichés | OUVERT |
| F6 | P2 | La nuit, la zone sauvage est annoncée fermée au débutant alors qu'elle est ouverte pour lui | OUVERT |
| F8 | P2 | Éléments en blocs : portail, pitons des nids perchés, cascades, leviers, tours | OUVERT |
| F12 | P2 | Alerte « Lézards débordés » sans aucun lézard, cachée sous l'Index | OUVERT |
| F14 | P2 | Monté à l'arrêt, les ailes repliées se croisent devant la caméra | OUVERT |
| F17 | P2 | La consigne de l'introduction couvre le titre des fenêtres | OUVERT |
| F18 | P2 | La nuit, le ciel reste bleu clair sous l'horizon | OUVERT |
| F21 | P2 | Conseils dépassés : comptoir, bouton LANCER, prix du lancement, œuf qui retourne au nid | OUVERT |
| F23 | P2 | « Quitter » (piste) dessiné sur le bouton Lézards | OUVERT |
| F24 | P2 | Dossier de comparaison oublié dans la place privée | OUVERT |
| F25 | P2 | Notifications cachées par le panneau du Roll | OUVERT |
| F26 | P2 | Texte de félicitations qui déborde de sa pastille | OUVERT |
| F27 | P2 | Les onglets changent de place d'une page à l'autre | OUVERT |
| F29 | P2 | Le premier lézard commun transporte presque tout : il n'est plus « une petite aide » | OUVERT |
| F31 | P2 | Panneaux des couveuses cachés par les défenses | OUVERT |
| F33 | P2 | Titre des fenêtres posé sur le bord du ruban, ruban coupé net | OUVERT |
| F34 | P2 | Fenêtre Arène dans l'ancien style | OUVERT |
| F35 | P2 | Duel classé : aucune information pendant la recherche d'adversaire | OUVERT |
| F37 | P2 | « Aucune perte en cas de défaite » alors que 16 points sont perdus | OUVERT |
| F39 | P2 | Le combattant de l'arène n'est pas le vrai dragon du joueur | OUVERT |
| F41 | P2 | Aucune commande de vol dans les Réglages | OUVERT |
| F42 | P2 | Statues du Colisée tournées vers l'extérieur, socles trop petits | OUVERT |
| F43 | P2 | Restes de l'ancienne tête en blocs derrière l'arche du Colisée | OUVERT |
| F44 | P2 | Dos des panneaux de biome : grands rectangles lumineux vides ; titre du portail coupé | OUVERT |
| F49 | P2 | Illustration de la Renaissance coupée et cachée | OUVERT |
| F51 | P2 | La flèche montre un socle déjà adopté | OUVERT |
| F55 | P2 | Rubans clairs visibles dans le ciel au-delà des remparts | OUVERT |
| F57 | P2 | Panneau PRODUCTION : cartes du bas cachées par l'autel de fusion | OUVERT |
| F59 | P2 | Fente de 2 studs sur le vide entre les biomes | OUVERT |
| F60 | P2 | Raretés « Secret » et « Cosmique » illisibles sur fond sombre | OUVERT |
| F62 | P2 | Famille « Raie » plate et peu lisible | ACCORD REQUIS |
| F65 | P2 | Village et biomes flottent dans le vide, vus en vol | OUVERT |
| F7 | P3 | Panneau PROGRESSION vide pendant les premières secondes | OUVERT |
| F30 | P3 | Cadeaux du jour : illustrations peu lisibles, « Plus tard » reste après la récompense | OUVERT |
| F40 | P3 | Duel : texte « 0 / 1260 » sur une jauge pleine | OUVERT |
| F45 | P3 | Sac : « comptoir » et « bassin » dépassés | OUVERT |
| F46 | P3 | Stèles du Colisée : texte minuscule | OUVERT |
| F47 | P3 | Même icône pour « Son » et « Effets » | OUVERT |
| F52 | P3 | Capture titrée « Impossible », ancien message encore affiché | OUVERT |
| F61 | P3 | Nom des gardiens coupé par le décor | OUVERT |
| F63 | P3 | Pièces détachées dans le biome 3 (portail, planches) | OUVERT |

## Fiches P0

### C2 · Sauvegardes Roblox indisponibles : le joueur reçoit un profil vide

- **Emplacement** : ServerScriptService/Server/Services/DataService (init)
- **Reproduction** : Panne de GetDataStore au démarrage d'un serveur en ligne
- **Cause** : Le service bascule sur une mémoire temporaire même hors de Studio : le joueur croit avoir tout perdu et sa partie ne sera pas enregistrée
- **Correction** : Hors de Studio : réessayer, puis refuser l'entrée avec un message clair au lieu de donner un profil vide
- **Statut** : OUVERT
- **Preuve** : à venir


## Fiches P1

### C1 · Départ pendant le chargement : sauvegarde verrouillée jusqu'à 3 minutes

- **Emplacement** : ServerScriptService/Server/Services/DataService (onPlayerAdded)
- **Reproduction** : Quitter le jeu pendant l'écran de chargement puis revenir
- **Cause** : Le verrou de session est posé, le joueur est déjà parti, le verrou n'est jamais rendu
- **Correction** : Rendre le verrou tout de suite si le joueur est parti
- **Statut** : OUVERT
- **Preuve** : à venir

### C4 · Orbes portés par les lézards perdus à la déconnexion

- **Emplacement** : ServerScriptService/Server/Services/LizardService
- **Reproduction** : Quitter le jeu, reposer ou remplacer un lézard chargé
- **Cause** : Le modèle du lézard est détruit sans créditer ce qu'il porte
- **Correction** : Créditer la charge avant de retirer le lézard et avant la sauvegarde finale
- **Statut** : OUVERT
- **Preuve** : à venir

### C6 · Profil complet renvoyé à chaque joueur toutes les secondes

- **Emplacement** : ServerScriptService/Server/Services/LizardService
- **Reproduction** : Grosse collection, plusieurs lézards
- **Cause** : Une synchronisation complète par seconde, même quand rien n'a changé
- **Correction** : N'envoyer que lorsqu'un lézard a réellement livré
- **Statut** : OUVERT
- **Preuve** : à venir

### C7 · Une erreur sur un joueur bloque la boucle pour tous

- **Emplacement** : ServerScriptService/Server/Services/Session (forEach)
- **Reproduction** : Profil abîmé d'un seul joueur
- **Cause** : Aucune isolation des erreurs
- **Correction** : Isoler chaque joueur et signaler l'erreur dans la console
- **Statut** : OUVERT
- **Preuve** : à venir

### F1 · Première image : le débutant tourne le dos à son objectif

- **Emplacement** : Base du joueur, apparition
- **Reproduction** : Nouveau profil, regarder la première image
- **Cause** : Le personnage apparaît face au fond de la base vide
- **Correction** : Apparition face à la sortie et court plan de caméra qui montre l'œuf lumineux
- **Statut** : OUVERT
- **Preuve** : à venir

### F2 · Le chemin de lumière traverse les murs

- **Emplacement** : Client/Controllers/IntroFx (chemin)
- **Reproduction** : Étapes œuf, fuite, couveuse
- **Cause** : Un seul faisceau en ligne droite du joueur à la cible
- **Correction** : Chemin en plusieurs tronçons : sortie de la base, route, portail, nid, et retour
- **Statut** : OUVERT
- **Preuve** : à venir

### F3 · Le gardien ne rattrape jamais un joueur qui court

- **Emplacement** : Biome 1 (mesuré), autres biomes à simuler
- **Reproduction** : Voler un œuf et courir : 19,8 à 22,2 studs/s contre 12 à 13 pour le gardien
- **Cause** : Vitesse du gardien trop basse par rapport au porteur
- **Correction** : Rapprocher les vitesses : le gardien talonne, sprinte par moments, mais un trajet propre reste gagnant
- **Statut** : OUVERT
- **Preuve** : à venir

### F9 · « Poser l'œuf » refusé alors que l'invite est affichée

- **Emplacement** : ServerScriptService/Server/Services/EggService (useIncubator)
- **Reproduction** : Se placer entre deux couveuses, appuyer sur E
- **Cause** : Seule la couveuse libre la plus proche est acceptée, pas celle dont l'invite est affichée
- **Correction** : Accepter la couveuse visée si elle est libre et à portée
- **Statut** : OUVERT
- **Preuve** : à venir

### F10 · Monter le premier dragon demande trois clics et annonce « Aucune selle »

- **Emplacement** : Bouton Monture du HUD, étape « Monte sur son dos »
- **Reproduction** : Finir l'éclosion du premier dragon, cliquer sur Monture
- **Cause** : La monture de départ n'est publiée qu'à la connexion, jamais après l'éclosion
- **Correction** : Publier la monture dès la naissance ; le bouton fait monter directement
- **Statut** : OUVERT
- **Preuve** : à venir

### F11 · Choisir le premier dragon comme monture vide la base et coupe le revenu de moitié

- **Emplacement** : Client/UI/Ecrans/Montures
- **Reproduction** : Cliquer « Choisir comme monture » sur le dragon de départ
- **Cause** : Le rôle permanent « monture » retire définitivement le dragon de son habitat
- **Correction** : Le dragon de départ se monte directement et revient seul à son habitat
- **Statut** : OUVERT
- **Preuve** : à venir

### F13 · Portrait et modèle 3D faux pour le dragon reçu

- **Emplacement** : Carte d'éclosion, Montures, Dragons, Compagnons
- **Reproduction** : Éclosion du premier dragon
- **Cause** : L'interface ignore l'apparence exclusive « Fulguraile »
- **Correction** : Utiliser le vrai modèle dans tous les écrans
- **Statut** : OUVERT
- **Preuve** : à venir

### F15 · Anneaux de vol hors de l'écran et aucune touche indiquée

- **Emplacement** : Client/Controllers/IntroFx (anneaux)
- **Reproduction** : Monter pour la première fois
- **Cause** : Anneaux placés selon la base, pas selon la caméra ; aucun texte de commande
- **Correction** : Caméra tournée vers le premier anneau, faisceau vers l'anneau suivant, touche affichée selon l'appareil
- **Statut** : OUVERT
- **Preuve** : à venir

### F16 · « Cours sur la piste » alors que le joueur est en vol

- **Emplacement** : Client/Controllers/IntroFx (étape piste)
- **Reproduction** : Finir les anneaux
- **Cause** : Le texte ne tient pas compte de la monture
- **Correction** : Consigne en deux temps : se poser et descendre, puis courir
- **Statut** : OUVERT
- **Preuve** : à venir

### F20 · Après l'introduction, les conseils ne parlent ni du Roll gratuit, ni du prochain œuf

- **Emplacement** : Assistance
- **Reproduction** : Jouer de la 3e à la 30e minute
- **Cause** : Conditions écrites quand un lézard était offert au départ
- **Correction** : Ordre refait : récolter, Roll gratuit, adopter, 2e œuf, améliorations
- **Statut** : OUVERT
- **Preuve** : à venir

### F22 · La fenêtre des cadeaux du jour s'ouvre sur la fin de l'introduction

- **Emplacement** : Client/Controllers/CadeauxFx
- **Reproduction** : Finir le premier tour de piste
- **Cause** : Ouverture automatique dès l'étape « libre »
- **Correction** : Attendre un moment calme, plus tard, et utiliser une pastille en attendant
- **Statut** : OUVERT
- **Preuve** : à venir

### F28 · Un clic dans une zone vide d'une fenêtre la ferme

- **Emplacement** : Client/UI/Fenetre
- **Reproduction** : Cliquer dans l'en-tête de n'importe quelle fenêtre
- **Cause** : Le voile de fond reçoit le clic à travers le panneau
- **Correction** : Le panneau absorbe les clics
- **Statut** : OUVERT
- **Preuve** : à venir

### F36 · Les profils d'essai écrivent dans le vrai classement de l'Arène

- **Emplacement** : ServerScriptService/Server/Services/ArenaService
- **Reproduction** : Finir un duel classé avec un profil d'essai
- **Cause** : Aucun contrôle du type de profil avant l'écriture
- **Correction** : Ne rien écrire pour un profil d'essai ; masquer les lignes sans nom
- **Statut** : OUVERT
- **Preuve** : à venir

### F38 · On peut monter sur son dragon ou se téléporter pendant un duel

- **Emplacement** : Colisée
- **Reproduction** : Touche G pendant un duel
- **Cause** : L'attribut « EnDuel » est lu partout mais jamais posé
- **Correction** : Poser l'attribut et refuser monture et téléportation pendant le duel
- **Statut** : OUVERT
- **Preuve** : à venir

### F50 · Entraînement gratuit sans bouger en portant un œuf

- **Emplacement** : ServerScriptService/Server/Services/PisteService
- **Reproduction** : Rester immobile avec un œuf dans les bras : 0,124 → 0,299 en 11,7 s
- **Cause** : L'entraînement d'aventure ne vérifie pas que le joueur court
- **Correction** : Même condition que la piste : au sol et en course réelle
- **Statut** : OUVERT
- **Preuve** : à venir

### F53 · 6 000 pièces dorment à 30 minutes : rien ne suggère les bonnes améliorations

- **Emplacement** : Assistance, objectif
- **Reproduction** : Jouer 30 minutes en débutant
- **Cause** : Voir F20 ; l'objectif reste bloqué sur l'Index
- **Correction** : Suggérer l'achat utile le plus accessible
- **Statut** : OUVERT
- **Preuve** : à venir

### F58 · Mutations : les deux dragons sculptés deviennent un damier de couleurs

- **Emplacement** : Shared/Util/ModelFactory (applyMutation)
- **Reproduction** : Fulguraile ou Brindeflamme muté
- **Cause** : Texture des dragons à facettes appliquée sur un dépliage incompatible
- **Correction** : Matière et couleur propres à la mutation, relief conservé, yeux ajoutés
- **Statut** : OUVERT
- **Preuve** : CAPTURES (avant) : planche des mutations

### F54 · Biomes 10, 11 et 12 : aspect de prototype

- **Emplacement** : Désert… biomes 10 à 12
- **Reproduction** : Regarder ces biomes depuis le chemin
- **Cause** : Décor de blocs et de cylindres lumineux, sol plat, portails sans nom
- **Correction** : Habillage à refaire dans l'esprit des biomes 1 à 9, sans toucher à leur structure
- **Statut** : ACCORD REQUIS
- **Preuve** : à venir

### F56 · 91 dragons sur 93 restent à facettes, à côté de deux dragons sculptés

- **Emplacement** : Assets.Dragons
- **Reproduction** : Planche des 93 dragons
- **Cause** : Modèles générés à plat avec une palette en damier
- **Correction** : Reprendre les dragons les plus vus en premier ; décision artistique du propriétaire
- **Statut** : ACCORD REQUIS
- **Preuve** : à venir


## Fiches P2

### C10 · Habitat acheté sur le panneau : le dragon en attente n'y est pas placé

- **Emplacement** : ServerScriptService/Server/Services/UpgradeService
- **Reproduction** : Acheter un habitat au panneau avec un dragon en réserve
- **Cause** : Le placement automatique n'existe que pour l'autre bouton d'achat
- **Correction** : Même placement automatique
- **Statut** : OUVERT
- **Preuve** : à venir

### C11 · Une base libérée garde les orbes du joueur précédent

- **Emplacement** : ServerScriptService/Server/Services/BaseService (onRemoving)
- **Reproduction** : Un joueur part, un autre reçoit sa base
- **Cause** : Le collecteur n'est pas vidé
- **Correction** : Vider collecteur et attributs d'affichage
- **Statut** : OUVERT
- **Preuve** : à venir

### C13 · Retirer, libérer ou fusionner le dragon monté : descente brutale ou monture fantôme

- **Emplacement** : ServerScriptService/Server/Services/BaseService, FusionService
- **Reproduction** : Libérer le dragon de départ pendant qu'on le monte
- **Cause** : Aucune vérification de la monture en cours
- **Correction** : Refuser l'action tant que le joueur est en selle
- **Statut** : OUVERT
- **Preuve** : à venir

### C15 · Annonces d'œufs légendaires possibles en rafale

- **Emplacement** : ServerScriptService/Server/Services/EggService (spawnNest)
- **Reproduction** : Plusieurs œufs rares en même temps
- **Cause** : Une annonce par œuf, sans limite
- **Correction** : Une annonce au plus toutes les 20 s
- **Statut** : OUVERT
- **Preuve** : à venir

### F4 · Bandeaux empilés en haut pendant la poursuite

- **Emplacement** : HUD de poursuite
- **Reproduction** : Voler un œuf et regarder le haut de l'écran
- **Cause** : Jauge de danger et carte de l'œuf à la même place
- **Correction** : Places séparées
- **Statut** : OUVERT
- **Preuve** : à venir

### F5 · Pendant l'introduction, l'objectif contredit la consigne et tous les menus sont affichés

- **Emplacement** : HUD
- **Reproduction** : Nouveau profil
- **Cause** : Le HUD ne connaît pas l'introduction
- **Correction** : Masquer objectif et menus inutiles jusqu'à la fin de l'introduction
- **Statut** : OUVERT
- **Preuve** : à venir

### F6 · La nuit, la zone sauvage est annoncée fermée au débutant alors qu'elle est ouverte pour lui

- **Emplacement** : HUD, notifications
- **Reproduction** : Nouveau profil pendant la nuit
- **Cause** : L'exception du débutant n'est pas transmise à l'interface
- **Correction** : Transmettre l'exception
- **Statut** : OUVERT
- **Preuve** : à venir

### F8 · Éléments en blocs : portail, pitons des nids perchés, cascades, leviers, tours

- **Emplacement** : Village et biomes
- **Reproduction** : Visite de la carte
- **Cause** : Assemblages de primitives
- **Correction** : Remplacer les plus visibles par des pièces sculptées existantes
- **Statut** : OUVERT
- **Preuve** : à venir

### F12 · Alerte « Lézards débordés » sans aucun lézard, cachée sous l'Index

- **Emplacement** : HUD
- **Reproduction** : Nouveau profil avec des orbes au sol
- **Cause** : Aucune condition sur le nombre de lézards
- **Correction** : Afficher seulement avec au moins un lézard, à une place libre
- **Statut** : OUVERT
- **Preuve** : à venir

### F14 · Monté à l'arrêt, les ailes repliées se croisent devant la caméra

- **Emplacement** : Client/Controllers/MountFx
- **Reproduction** : Monter Fulguraile et rester immobile
- **Cause** : Pose de repos des ailes non adaptée à la monture
- **Correction** : Ailes à demi ouvertes vers l'arrière quand le dragon porte son joueur
- **Statut** : OUVERT
- **Preuve** : à venir

### F17 · La consigne de l'introduction couvre le titre des fenêtres

- **Emplacement** : Client/Controllers/IntroFx
- **Reproduction** : Ouvrir une fenêtre pendant l'introduction
- **Cause** : Ordre d'affichage supérieur aux fenêtres
- **Correction** : Passer sous les fenêtres
- **Statut** : OUVERT
- **Preuve** : à venir

### F18 · La nuit, le ciel reste bleu clair sous l'horizon

- **Emplacement** : Éclairage
- **Reproduction** : Vue en hauteur la nuit
- **Cause** : La couleur de l'atmosphère ne change pas la nuit
- **Correction** : Atmosphère assombrie avec la nuit
- **Statut** : OUVERT
- **Preuve** : à venir

### F21 · Conseils dépassés : comptoir, bouton LANCER, prix du lancement, œuf qui retourne au nid

- **Emplacement** : Client/UI/AideTextes
- **Reproduction** : Lire les conseils
- **Cause** : Textes d'avant la V324
- **Correction** : Textes refaits
- **Statut** : OUVERT
- **Preuve** : à venir

### F23 · « Quitter » (piste) dessiné sur le bouton Lézards

- **Emplacement** : Client/Controllers/PisteFx
- **Reproduction** : Courir sur la piste
- **Cause** : Même emplacement
- **Correction** : Déplacer
- **Statut** : OUVERT
- **Preuve** : à venir

### F24 · Dossier de comparaison oublié dans la place privée

- **Emplacement** : Workspace.ComparatifTripo
- **Reproduction** : Ouvrir la place
- **Cause** : Reste d'un essai
- **Correction** : Ranger dans ServerStorage
- **Statut** : OUVERT
- **Preuve** : à venir

### F25 · Notifications cachées par le panneau du Roll

- **Emplacement** : HUD
- **Reproduction** : Adopter un lézard
- **Cause** : Même coin d'écran
- **Correction** : Décaler les notifications quand le panneau est ouvert
- **Statut** : OUVERT
- **Preuve** : à venir

### F26 · Texte de félicitations qui déborde de sa pastille

- **Emplacement** : Client/UI/Notifs
- **Reproduction** : Acheter la première amélioration
- **Cause** : Largeur fixe
- **Correction** : Largeur adaptée au texte
- **Statut** : OUVERT
- **Preuve** : à venir

### F27 · Les onglets changent de place d'une page à l'autre

- **Emplacement** : Client/UI/Fenetre
- **Reproduction** : Passer de Collection à Fusion
- **Cause** : Onglets posés après un titre de largeur variable
- **Correction** : Position fixe
- **Statut** : OUVERT
- **Preuve** : à venir

### F29 · Le premier lézard commun transporte presque tout : il n'est plus « une petite aide »

- **Emplacement** : Équilibre
- **Reproduction** : Adopter le premier lézard
- **Cause** : Capacité de transport 2,6 fois supérieure à la production du dragon de départ
- **Correction** : Vitesse et charge de départ réduites, écarts conservés avec les améliorations
- **Statut** : OUVERT
- **Preuve** : à venir

### F31 · Panneaux des couveuses cachés par les défenses

- **Emplacement** : Base
- **Reproduction** : Regarder les couveuses depuis l'entrée
- **Cause** : Panneaux trop bas
- **Correction** : Remonter et avancer les panneaux
- **Statut** : OUVERT
- **Preuve** : à venir

### F33 · Titre des fenêtres posé sur le bord du ruban, ruban coupé net

- **Emplacement** : Client/UI/Fenetre
- **Reproduction** : Ouvrir Dragons ou Couveuses
- **Cause** : Cadrage du ruban
- **Correction** : Recentrer
- **Statut** : OUVERT
- **Preuve** : à venir

### F34 · Fenêtre Arène dans l'ancien style

- **Emplacement** : Client/UI/Ecrans/Arene
- **Reproduction** : Ouvrir Arène
- **Cause** : Écran non repris lors de la refonte
- **Correction** : Même habillage que les autres
- **Statut** : OUVERT
- **Preuve** : à venir

### F35 · Duel classé : aucune information pendant la recherche d'adversaire

- **Emplacement** : Arène
- **Reproduction** : Lancer un duel classé
- **Cause** : Aucun retour
- **Correction** : Bandeau « Recherche d'un adversaire »
- **Statut** : OUVERT
- **Preuve** : à venir

### F37 · « Aucune perte en cas de défaite » alors que 16 points sont perdus

- **Emplacement** : Client/UI/Ecrans/Arene
- **Reproduction** : Lire le texte, perdre un duel
- **Cause** : Texte faux
- **Correction** : Texte exact
- **Statut** : OUVERT
- **Preuve** : à venir

### F39 · Le combattant de l'arène n'est pas le vrai dragon du joueur

- **Emplacement** : ServerScriptService/Server/Services/ArenaService (poserDragon)
- **Reproduction** : Duel avec Fulguraile
- **Cause** : Apparence exclusive ignorée
- **Correction** : Même modèle que dans la base
- **Statut** : OUVERT
- **Preuve** : à venir

### F41 · Aucune commande de vol dans les Réglages

- **Emplacement** : Client/UI/Ecrans/Reglages
- **Reproduction** : Réglages, Commandes
- **Cause** : Liste d'avant le vol
- **Correction** : Liste complète pour clavier, manette et tactile
- **Statut** : OUVERT
- **Preuve** : à venir

### F42 · Statues du Colisée tournées vers l'extérieur, socles trop petits

- **Emplacement** : ServerScriptService/Server/World/Colisee
- **Reproduction** : Arriver au Colisée
- **Cause** : Signe de l'angle inversé, dragon plus grand que le socle
- **Correction** : Tourner vers l'allée, agrandir les socles
- **Statut** : OUVERT
- **Preuve** : CAPTURES (avant) : statues de jour

### F43 · Restes de l'ancienne tête en blocs derrière l'arche du Colisée

- **Emplacement** : ServerScriptService/Server/World/Colisee
- **Reproduction** : Regarder le haut de l'arche
- **Cause** : Ancienne pièce encore construite
- **Correction** : Ne plus la construire quand la sculpture est posée
- **Statut** : OUVERT
- **Preuve** : à venir

### F44 · Dos des panneaux de biome : grands rectangles lumineux vides ; titre du portail coupé

- **Emplacement** : Portails des biomes 1 à 9
- **Reproduction** : Revenir vers le village
- **Cause** : Aucun texte au dos, titre flottant caché par la poutre
- **Correction** : Texte utile au dos (direction du village), titre gravé sur la poutre
- **Statut** : OUVERT
- **Preuve** : à venir

### F49 · Illustration de la Renaissance coupée et cachée

- **Emplacement** : Client/UI/Ecrans/Rebirth
- **Reproduction** : Ouvrir Renaissance
- **Cause** : Cadrage
- **Correction** : Recadrer
- **Statut** : OUVERT
- **Preuve** : à venir

### F51 · La flèche montre un socle déjà adopté

- **Emplacement** : Assistance
- **Reproduction** : Après la première adoption
- **Cause** : Cible non mise à jour
- **Correction** : Cible mise à jour ou conseil retiré
- **Statut** : OUVERT
- **Preuve** : à venir

### F55 · Rubans clairs visibles dans le ciel au-delà des remparts

- **Emplacement** : Base 1, vue vers les biomes
- **Reproduction** : Regarder au-dessus du rempart
- **Cause** : Dessus des reliefs des biomes vus de loin
- **Correction** : Relier les reliefs à un fond (mer de nuages) et masquer les bords
- **Statut** : OUVERT
- **Preuve** : à venir

### F57 · Panneau PRODUCTION : cartes du bas cachées par l'autel de fusion

- **Emplacement** : Base
- **Reproduction** : S'approcher du panneau
- **Cause** : Autel trop près
- **Correction** : Écarter l'autel
- **Statut** : OUVERT
- **Preuve** : à venir

### F59 · Fente de 2 studs sur le vide entre les biomes

- **Emplacement** : Frontières des biomes 1 à 9
- **Reproduction** : Regarder le sol au passage d'un biome à l'autre
- **Cause** : Sol visible long de 258 studs pour un biome de 260
- **Correction** : Étirer le sol visible de 1 %
- **Statut** : OUVERT
- **Preuve** : CAPTURES (avant) : frontière 1-2

### F60 · Raretés « Secret » et « Cosmique » illisibles sur fond sombre

- **Emplacement** : Client/UI/Theme, cartes
- **Reproduction** : Voir une carte de ces raretés
- **Cause** : Couleurs trop sombres
- **Correction** : Contour clair pour ces raretés
- **Statut** : OUVERT
- **Preuve** : à venir

### F62 · Famille « Raie » plate et peu lisible

- **Emplacement** : Assets.Dragons
- **Reproduction** : Planche des dragons
- **Cause** : Silhouette mince
- **Correction** : Liée à F56
- **Statut** : ACCORD REQUIS
- **Preuve** : à venir

### F65 · Village et biomes flottent dans le vide, vus en vol

- **Emplacement** : Carte
- **Reproduction** : Voler haut au-dessus du village
- **Cause** : Rien sous la carte
- **Correction** : Mer de nuages sous la carte
- **Statut** : OUVERT
- **Preuve** : à venir


## Fiches P3

### F7 · Panneau PROGRESSION vide pendant les premières secondes

- **Emplacement** : Base
- **Reproduction** : Regarder le panneau à l'arrivée
- **Cause** : Chargement tardif
- **Correction** : Afficher dès l'arrivée
- **Statut** : OUVERT
- **Preuve** : à venir

### F30 · Cadeaux du jour : illustrations peu lisibles, « Plus tard » reste après la récompense

- **Emplacement** : Client/Controllers/CadeauxFx
- **Reproduction** : Prendre un cadeau
- **Cause** : Finition
- **Correction** : Masquer le bouton, effets remplis
- **Statut** : OUVERT
- **Preuve** : à venir

### F40 · Duel : texte « 0 / 1260 » sur une jauge pleine

- **Emplacement** : Client/Controllers/AreneFx
- **Reproduction** : Début d'une manche
- **Cause** : Texte non réinitialisé
- **Correction** : Réinitialiser
- **Statut** : OUVERT
- **Preuve** : à venir

### F45 · Sac : « comptoir » et « bassin » dépassés

- **Emplacement** : Client/UI/Ecrans/Sac
- **Reproduction** : Ouvrir le Sac
- **Cause** : Textes d'avant la V324
- **Correction** : Textes refaits
- **Statut** : OUVERT
- **Preuve** : à venir

### F46 · Stèles du Colisée : texte minuscule

- **Emplacement** : Colisée
- **Reproduction** : Lire une stèle
- **Cause** : Taille du texte
- **Correction** : Agrandir
- **Statut** : OUVERT
- **Preuve** : à venir

### F47 · Même icône pour « Son » et « Effets »

- **Emplacement** : Client/UI/Ecrans/Reglages
- **Reproduction** : Ouvrir Réglages
- **Cause** : Icône partagée
- **Correction** : Icône propre
- **Statut** : OUVERT
- **Preuve** : à venir

### F52 · Capture titrée « Impossible », ancien message encore affiché

- **Emplacement** : Client/UI/Notifs
- **Reproduction** : Se faire attraper
- **Cause** : Type de message générique
- **Correction** : Titre « Attrapé ! », ancien message retiré
- **Statut** : OUVERT
- **Preuve** : à venir

### F61 · Nom des gardiens coupé par le décor

- **Emplacement** : Biomes
- **Reproduction** : Regarder un gardien
- **Cause** : Étiquette dans le décor
- **Correction** : Étiquette au-dessus
- **Statut** : OUVERT
- **Preuve** : à venir

### F63 · Pièces détachées dans le biome 3 (portail, planches)

- **Emplacement** : Biome 3
- **Reproduction** : Regarder le portail et le temple
- **Cause** : À vérifier
- **Correction** : À vérifier
- **Statut** : OUVERT
- **Preuve** : à venir
