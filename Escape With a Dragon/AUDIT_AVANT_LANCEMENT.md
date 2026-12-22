# AUDIT AVANT LANCEMENT

Contrôle qualité avant lancement. Chaque défaut a une fiche ; l'état est mis à jour à chaque lot.

Quatre niveaux de preuve, jamais confondus : **programmé** (écrit), **synchronisé** (dans la place privée), **testé
automatiquement** (bancs hors ligne), **vu en jeu** (regardé dans Roblox Studio, 3D visible, profil d'essai isolé).

Captures : `CAPTURES/AUDIT_AVANT_LANCEMENT/`. Le jeu n'est pas publié ; la sauvegarde personnelle n'est jamais utilisée.

## Où on en est

| Gravité | Total | Réglés | Restants |
|---|---|---|---|
| P0 (perte de données, faille majeure ou jeu bloqué) | 1 | 1 | 0 |
| P1 (problème important de jeu, de progression ou de performance) | 33 | 28 | 5 |
| P2 (défaut secondaire visuel, ergonomique ou fonctionnel) | 74 | 48 | 26 |
| P3 (finition, facultatif) | 41 | 23 | 18 |

« Réglé » = vu en jeu, ou prouvé par un test automatique quand le défaut ne se voit pas à l'écran.

## Défauts restants

| Id | Gravité | Défaut | État |
|---|---|---|---|
| F1 | P1 | Première image : le débutant tourne le dos à son objectif | programmé · synchronisé |
| F56 | P1 | 91 dragons sur 93 restent à facettes, à côté de deux dragons sculptés | ACCORD REQUIS |
| F66 | P1 | Joueur éjecté de sa monture à la moindre actualisation | programmé · synchronisé |
| F75 | P1 | Joueur en vol, poursuivi ou chargé d'un œuf jeté dans un duel | programmé · synchronisé |
| C15 | P2 | Annonces d'œufs légendaires possibles en rafale | programmé · synchronisé |
| F6 | P2 | La nuit, la zone sauvage est annoncée fermée au débutant alors qu'elle est ouverte pour lui | programmé · synchronisé |
| F17 | P2 | La consigne de l'introduction couvre le titre des fenêtres | programmé · synchronisé |
| F31 | P2 | Panneaux des couveuses cachés par les défenses | programmé · synchronisé |
| F62 | P2 | Famille « Raie » plate et peu lisible | ACCORD REQUIS |
| F67 | P2 | Le premier dragon perd son apparence exclusive en compagnon et pendant la fusion | programmé · synchronisé |
| F69 | P2 | Bouton « Sauvage » : arrivée dos à la zone sauvage | programmé · synchronisé |
| F72 | P2 | Manette : Y fait descendre du dragon au lieu de décoller | programmé · synchronisé |
| F73 | P2 | Saccade d'environ 35 ms chaque seconde | programmé · synchronisé |
| F76 | P2 | Panneau du Roll dessiné par-dessus les fenêtres | programmé · synchronisé |
| F81 | P2 | Marais : brume en boules opaques et étang en plastique vert | programmé |
| F92 | P2 | Trous au pied des parois entre les biomes | programmé · synchronisé |
| F93 | P2 | « Lézards débordés » cachée derrière l'Index | programmé · synchronisé |
| F30 | P3 | Cadeaux du jour : illustrations peu lisibles, « Plus tard » reste après la récompense | programmé · synchronisé |
| F40 | P3 | Duel : texte « 0 / 1260 » sur une jauge pleine | programmé · synchronisé |
| F52 | P3 | Capture titrée « Impossible », ancien message encore affiché | programmé · synchronisé |
| F94 | P3 | Barrière de nuit et bout du monde : grands rectangles nets | programmé · synchronisé |
| F97 | P3 | Boutons « Annuler » et « Abandonner » trop gros | programmé · synchronisé |
| F101 | P3 | Halo du conseil Index posé sur le compteur de vitesse | programmé · synchronisé |
| F104 | P3 | Sphinx du biome 3 faits de blocs simples | ACCORD REQUIS |
| F106 | P3 | Cou du dragon monté figé dans les virages | programmé · synchronisé |
| F113 | P2 | Capture en vol : le gardien « ramasse » l'œuf au sol sans descendre | programmé · synchronisé |
| F114 | P2 | Sommet du nid perché : porteur d'œuf impossible à rattraper | programmé · synchronisé |
| F115 | P2 | « Accessible » faux quand le joueur est monté | programmé · synchronisé |
| F116 | P2 | Panneau du Roll : probabilités périmées | programmé · synchronisé |
| F118 | P2 | Duel qui commence pendant une éclosion, une fusion ou une Renaissance : caméra perdue | programmé · synchronisé |
| F120 | P3 | La nuit, « Voler l'œuf » ne fait rien et n'explique rien | programmé · synchronisé |
| F121 | P3 | Voleur rattrapé tard dans la nuit jamais ramené au village | programmé · synchronisé |
| F124 | P2 | Ornements de mutation décalés du dragon après un aller-retour | programmé · synchronisé |
| F125 | P2 | Éclosion à cheval sur le jour et la nuit : mauvais éclairage ensuite | programmé · synchronisé |
| F126 | P2 | À partir du biome 5, les particules restent celles du biome précédent | programmé · synchronisé |
| F127 | P2 | Qualité « Faible » sans effet sur la distance d'affichage des dragons | programmé · synchronisé |
| F128 | P2 | « Passer » pendant la Renaissance : caméra tirée vers la scène | programmé · synchronisé |
| F129 | P3 | Lumières éteintes de loin qui se rallument à l'approche | programmé · synchronisé |
| F130 | P3 | Les œufs rares penchent de plus en plus au lieu de vibrer | programmé · synchronisé |
| F131 | P3 | Ajouter un lézard fait sauter les autres d'un couloir à l'autre | programmé · synchronisé |
| F132 | P3 | Renaissance validée en selle : la scène prend la caméra en plein vol | programmé · synchronisé |
| F133 | P3 | Arriver pendant un duel : dragons figés | programmé · synchronisé |
| F139 | P2 | Un bandeau de notification recouvre la consigne de l'introduction | programmé · synchronisé |
| F140 | P1 | Le plan d'ouverture sur l'œuf ne se jouait presque jamais | programmé · synchronisé |
| F141 | P3 | Bouton des cadeaux allumé par-dessus le voile d'une fenêtre, et décentré | OUVERT |
| F142 | P2 | Lézards : « Tous tes lézards travaillent » alors qu'il n'y en a aucun | OUVERT |
| F143 | P3 | « Tes œufs et tes biomes » : pastille verte sur le poids | OUVERT |
| F144 | P2 | Arène, onglet « Équipe » : aspect de prototype | OUVERT |
| F145 | P3 | Rebirth : coches plus basses que leur texte | OUVERT |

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
- **Statut** : programmé · synchronisé
- **Preuve** : Trajet de caméra enregistré en jeu (voir F140) ; image à regarder, Studio affiché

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
- **Preuve** : 07_introduction_deroule.jpg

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
- **Preuve** : 07_introduction_deroule.jpg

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
- **Preuve** : 10_fenetres_avant_apres.jpg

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
- **Preuve** : 02_biomes_7_a_12_avant_apres.jpg (à juger par le propriétaire)

### F56 · 91 dragons sur 93 restent à facettes, à côté de deux dragons sculptés

- **Emplacement** : Assets.Dragons
- **Reproduction** : Planche des 93 dragons
- **Cause** : Modèles générés à plat avec une palette en damier
- **Correction** : Reprendre les dragons les plus vus en premier ; décision artistique du propriétaire
- **Statut** : ACCORD REQUIS
- **Preuve** : à venir

### F58 · Mutations : les deux dragons sculptés deviennent un damier de couleurs

- **Emplacement** : Shared/Util/ModelFactory (applyMutation)
- **Reproduction** : Fulguraile ou Brindeflamme muté
- **Cause** : Texture des dragons à facettes appliquée sur un dépliage incompatible
- **Correction** : Matière et couleur propres à la mutation, relief conservé, yeux ajoutés
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 15_mutations_avant_apres.jpg

### F66 · Joueur éjecté de sa monture à la moindre actualisation

- **Emplacement** : Server/Services/MountService
- **Reproduction** : Choisir une monture, puis vendre une selle ou fusionner
- **Cause** : La comparaison lit 4 des 5 informations de la monture : elle croit toujours à un changement
- **Correction** : Comparer les 5 informations
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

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
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F78 · Décors des biomes et gardiens creux, vus de l'intérieur

- **Emplacement** : Biomes 1 à 12, 12 gardiens
- **Reproduction** : Regarder un arbre ou un gardien de près
- **Cause** : Maillages importés avec leurs faces tournées vers l'intérieur
- **Correction** : 593 maillages corrigés, gardiens affichés des deux côtés ; réversible
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 01 et 02 (biomes), 04_gardiens_avant_apres.jpg

### F79 · Décors des biomes posés à l'envers : monuments enterrés dans les collines

- **Emplacement** : Biomes 1 à 12
- **Reproduction** : Comparer le jeu et les maquettes
- **Cause** : L'import fait un demi-tour, la préparation des fichiers ne corrigeait que la moitié
- **Correction** : Chaque maillage et chaque relief remis à l'endroit ; réversible
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 01_biomes_1_a_6_avant_apres.jpg, 02_biomes_7_a_12_avant_apres.jpg

### F90 · Onglets poussés hors du cadre dans quatre fenêtres

- **Emplacement** : Client/UI/Royaume
- **Reproduction** : Ouvrir Dragons, Index, Œufs ou Lézards
- **Cause** : Défaut créé par la correction F33
- **Correction** : Ruban de largeur fixe
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 10_fenetres_avant_apres.jpg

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
- **Statut** : programmé · synchronisé
- **Preuve** : Trajet de caméra enregistré en jeu : 1,2 s sur l'œuf, puis retour à la base ; image à regarder, Studio affiché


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
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F4 · Bandeaux empilés en haut pendant la poursuite

- **Emplacement** : HUD de poursuite
- **Reproduction** : Voler un œuf et regarder le haut de l'écran
- **Cause** : Jauge de danger et carte de l'œuf à la même place
- **Correction** : Places séparées
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 09_poursuite_deroule.jpg

### F5 · Pendant l'introduction, l'objectif contredit la consigne et tous les menus sont affichés

- **Emplacement** : HUD
- **Reproduction** : Nouveau profil
- **Cause** : Le HUD ne connaît pas l'introduction
- **Correction** : Masquer objectif et menus inutiles jusqu'à la fin de l'introduction
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 07_introduction_deroule.jpg

### F6 · La nuit, la zone sauvage est annoncée fermée au débutant alors qu'elle est ouverte pour lui

- **Emplacement** : HUD, notifications
- **Reproduction** : Nouveau profil pendant la nuit
- **Cause** : L'exception du débutant n'est pas transmise à l'interface
- **Correction** : Transmettre l'exception
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F8 · Éléments en blocs : portail, pitons des nids perchés, cascades

- **Emplacement** : Village et biomes
- **Reproduction** : Visite de la carte
- **Cause** : Assemblages de primitives restés visibles à côté des sculptures
- **Correction** : Pitons en roche naturelle avec le vrai nid, têtes de dragon sculptées sur les portails, blocs provisoires des biomes 4, 6 et 9 retirés
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 05_village_avant_apres.jpg, 03_monuments_avant_apres.jpg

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
- **Preuve** : 14_vol_et_ailes.jpg

### F17 · La consigne de l'introduction couvre le titre des fenêtres

- **Emplacement** : Client/Controllers/IntroFx
- **Reproduction** : Ouvrir une fenêtre pendant l'introduction
- **Cause** : Ordre d'affichage supérieur aux fenêtres
- **Correction** : Passer sous les fenêtres
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F18 · La nuit, le ciel reste bleu clair sous l'horizon

- **Emplacement** : Éclairage
- **Reproduction** : Vue en hauteur la nuit
- **Cause** : La couleur de l'atmosphère ne change pas la nuit
- **Correction** : Atmosphère assombrie avec la nuit
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 05_village_avant_apres.jpg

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
- **Preuve** : Absent de la place privée (contrôlé dans Studio)

### F25 · Notifications cachées par le panneau du Roll

- **Emplacement** : HUD
- **Reproduction** : Adopter un lézard
- **Cause** : Même coin d'écran
- **Correction** : Décaler les notifications quand le panneau est ouvert
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 12_lezards_deroule.jpg

### F26 · Texte de félicitations qui déborde de sa pastille

- **Emplacement** : Client/UI/Notifs
- **Reproduction** : Acheter la première amélioration
- **Cause** : Largeur fixe
- **Correction** : Largeur adaptée au texte
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 09_poursuite_deroule.jpg

### F27 · Les onglets changent de place d'une page à l'autre

- **Emplacement** : Client/UI/Fenetre
- **Reproduction** : Passer de Collection à Fusion
- **Cause** : Largeur du ruban calculée sur le titre
- **Correction** : Ruban de largeur fixe : les onglets ne bougent plus
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 10_fenetres_avant_apres.jpg

### F29 · Le premier lézard commun transporte presque tout : il n'est plus « une petite aide »

- **Emplacement** : Équilibre
- **Reproduction** : Adopter le premier lézard
- **Cause** : Capacité de transport 2,6 fois supérieure à la production du dragon de départ
- **Correction** : Vitesse et charge de départ réduites, écarts conservés avec les améliorations
- **Statut** : programmé · synchronisé · testé automatiquement
- **Preuve** : tools/sim_debutant.luau

### F31 · Panneaux des couveuses cachés par les défenses

- **Emplacement** : Base
- **Reproduction** : Regarder les couveuses depuis l'entrée
- **Cause** : Panneaux trop bas
- **Correction** : Remonter et avancer les panneaux
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F33 · Titre des fenêtres posé sur le bord du ruban, ruban coupé net

- **Emplacement** : Client/UI/Fenetre
- **Reproduction** : Ouvrir Dragons ou Couveuses
- **Cause** : L'image du ruban est rognée, et non réduite, quand la fenêtre est plus petite qu'elle
- **Correction** : Ruban dessiné en morceaux nets, titre centré dessus
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 10_fenetres_avant_apres.jpg

### F34 · Fenêtre Arène dans l'ancien style

- **Emplacement** : Client/UI/Ecrans/Arene
- **Reproduction** : Ouvrir Arène
- **Cause** : Écran non repris lors de la refonte
- **Correction** : Même habillage que les autres
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 10_fenetres_avant_apres.jpg

### F35 · Duel classé : aucune information pendant la recherche d'adversaire

- **Emplacement** : Arène
- **Reproduction** : Lancer un duel classé
- **Cause** : Aucun retour
- **Correction** : Bandeau « Recherche d'un adversaire »
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 13_duel_deroule.jpg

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
- **Preuve** : 13_duel_deroule.jpg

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
- **Preuve** : 06_colisee_avant_apres.jpg

### F43 · Restes de l'ancienne tête en blocs derrière l'arche du Colisée

- **Emplacement** : ServerScriptService/Server/World/Colisee
- **Reproduction** : Regarder le haut de l'arche
- **Cause** : Ancienne pièce encore construite
- **Correction** : Ne plus la construire quand la sculpture est posée
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 06_colisee_avant_apres.jpg

### F44 · Dos des panneaux de biome : grands rectangles lumineux vides ; titre du portail coupé

- **Emplacement** : Portails des biomes 1 à 9
- **Reproduction** : Revenir vers le village
- **Cause** : Aucun texte au dos, titre flottant caché par la poutre
- **Correction** : Texte utile au dos (direction du village), titre gravé sur la poutre
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 05_village_avant_apres.jpg

### F49 · Illustration de la Renaissance coupée et cachée

- **Emplacement** : Client/UI/Ecrans/Rebirth
- **Reproduction** : Ouvrir Renaissance
- **Cause** : Cadrage
- **Correction** : Recadrer
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 10_fenetres_avant_apres.jpg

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
- **Preuve** : 05_village_avant_apres.jpg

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
- **Preuve** : 03_monuments_avant_apres.jpg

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
- **Preuve** : à venir

### F65 · Village et biomes flottent dans le vide, vus en vol

- **Emplacement** : Carte
- **Reproduction** : Voler haut au-dessus du village
- **Cause** : Rien sous la carte
- **Correction** : Mer sous la carte, falaises naturelles derrière les remparts, anciennes dalles effacées
- **Statut** : programmé · synchronisé · testé automatiquement · vu en jeu
- **Preuve** : tests/falaise.spec.luau ; 05_village_avant_apres.jpg

### F67 · Le premier dragon perd son apparence exclusive en compagnon et pendant la fusion

- **Emplacement** : MountService, FusionFx
- **Reproduction** : Choisir Fulguraile comme compagnon
- **Cause** : L'apparence du catalogue est utilisée
- **Correction** : Transmettre l'apparence exclusive
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F69 · Bouton « Sauvage » : arrivée dos à la zone sauvage

- **Emplacement** : DayNightService, Bienvenue
- **Reproduction** : Cliquer sur « Sauvage »
- **Cause** : Orientation d'arrivée vers le village
- **Correction** : Personnage et caméra tournés vers l'arche
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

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
- **Preuve** : 07_introduction_deroule.jpg

### F72 · Manette : Y fait descendre du dragon au lieu de décoller

- **Emplacement** : Client/UI/Hud
- **Reproduction** : Appuyer sur Y en selle
- **Cause** : Une touche pour deux actions
- **Correction** : En selle, Y décolle et se pose
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F73 · Saccade d'environ 35 ms chaque seconde

- **Emplacement** : Client/UI/Tutoriel
- **Reproduction** : Suivre un conseil
- **Cause** : Recherche dans les 13 597 objets de la carte
- **Correction** : Recherche limitée aux nids
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F76 · Panneau du Roll dessiné par-dessus les fenêtres

- **Emplacement** : Client/Controllers/SoclesFx
- **Reproduction** : Ouvrir un menu près des socles
- **Cause** : Ordre d'affichage
- **Correction** : Le panneau se retire quand un menu est ouvert
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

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
- **Preuve** : 03_monuments_avant_apres.jpg

### F81 · Marais : brume en boules opaques et étang en plastique vert

- **Emplacement** : Biomes 4 et 10
- **Reproduction** : Regarder le sanctuaire englouti
- **Cause** : Même cause que F80, étang posé au-dessus de sa rive
- **Correction** : Brume retirée, eau posée au niveau de la rive
- **Statut** : programmé
- **Preuve** : brume vue en jeu ; bord de l'étang à revoir

### F82 · La rivière de lave déborde de 54 studs dans le biome 7

- **Emplacement** : Frontière 6-7
- **Reproduction** : Suivre la lave vers le sud
- **Cause** : Rivière plus longue que le biome
- **Correction** : Rivière arrêtée au bord, marche de son lit fermée
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 03_monuments_avant_apres.jpg

### F83 · Escaliers à l'envers et porte flottante

- **Emplacement** : Arbre-mère, temple du sphinx, palais de glace
- **Reproduction** : Regarder ces trois monuments
- **Cause** : Pièces mal orientées dans les fichiers d'origine
- **Correction** : Pièces remises à l'endroit
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 03_monuments_avant_apres.jpg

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
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F93 · « Lézards débordés » cachée derrière l'Index

- **Emplacement** : Client/UI/Hud
- **Reproduction** : Avoir plus d'orbes que les lézards ne peuvent en porter
- **Cause** : Même place que le bouton
- **Correction** : Alerte sous l'argent
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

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
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F114 · Sommet du nid perché : porteur d'œuf impossible à rattraper

- **Emplacement** : ServerScriptService/Server/Services/EggService (gardien)
- **Reproduction** : Voler l'œuf perché et rester debout sur la plateforme
- **Cause** : Debout sur la plateforme, le joueur était compté comme « au sol » et le gardien restait dessous
- **Correction** : Il décolle quand la cible est sur une plateforme
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F115 · « Accessible » faux quand le joueur est monté

- **Emplacement** : Client/Controllers/RisqueOeuf
- **Reproduction** : Regarder un nid depuis sa monture
- **Cause** : Le bonus de selle était compté en entier, le serveur n'en garde que 20 % avec un œuf
- **Correction** : Même calcul que le serveur
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F116 · Panneau du Roll : probabilités périmées

- **Emplacement** : Client/Controllers/SoclesFx
- **Reproduction** : Changer de compagnon ou gagner un bonus d'Index, puis regarder les probabilités
- **Cause** : Seule l'amélioration de chance était surveillée, ni l'Index ni les compagnons
- **Correction** : Rechargé dès que la chance réelle change
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F118 · Duel qui commence pendant une éclosion, une fusion ou une Renaissance : caméra perdue

- **Emplacement** : Client/Controllers/HatchReveal, FusionFx, RenaissanceFx, AreneFx
- **Reproduction** : Être en file d'attente et lancer une éclosion
- **Cause** : La cinématique rendait la caméra normale en plein duel
- **Correction** : La cinématique s'arrête et l'arène reprend la vue de combat
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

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
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F125 · Éclosion à cheval sur le jour et la nuit : mauvais éclairage ensuite

- **Emplacement** : Client/Controllers/HatchReveal
- **Reproduction** : Faire éclore un œuf juste au changement jour/nuit
- **Cause** : L'éclairage du début de la scène était remis tel quel
- **Correction** : L'éclairage du moment est relu à la fin
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F126 · À partir du biome 5, les particules restent celles du biome précédent

- **Emplacement** : Client/Controllers/Monde9Fx
- **Reproduction** : Traverser les biomes 4, 5, 6 à pied
- **Cause** : Le numéro du biome était retenu, pas l'effet réellement affiché
- **Correction** : Particules changées à l'entrée de chaque biome
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F127 · Qualité « Faible » sans effet sur la distance d'affichage des dragons

- **Emplacement** : Client/Controllers/Visuals
- **Reproduction** : Passer en qualité Faible
- **Cause** : Distances lues une seule fois au démarrage
- **Correction** : Relues à chaque passage
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F128 · « Passer » pendant la Renaissance : caméra tirée vers la scène

- **Emplacement** : Client/Controllers/RenaissanceFx, HatchReveal
- **Reproduction** : Appuyer sur « Passer » au début de la scène
- **Cause** : L'animation de caméra continuait
- **Correction** : Animation coupée avant de rendre la caméra
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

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
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F142 · Lézards : « Tous tes lézards travaillent » alors qu'il n'y en a aucun

- **Emplacement** : Client/UI/Ecrans/Lezards
- **Reproduction** : Ouvrir la fenêtre Lézards sans lézard
- **Cause** : Texte prévu pour une liste vide de lézards au repos
- **Correction** : À corriger
- **Statut** : OUVERT
- **Preuve** : à venir

### F144 · Arène, onglet « Équipe » : aspect de prototype

- **Emplacement** : Client/UI/Ecrans/Arene
- **Reproduction** : Ouvrir Arène, onglet Équipe
- **Cause** : Aucun portrait, liste coupée à gauche, textes collés au bord
- **Correction** : À corriger avec les cartes déjà utilisées ailleurs
- **Statut** : OUVERT
- **Preuve** : à venir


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
- **Statut** : programmé · synchronisé
- **Preuve** : Partie débutant complète, profil isolé Audit_debutant_7 : cadeau pris (0 → 150 pièces), « Plus tard » retiré ; illustrations à revoir, Studio affiché

### F40 · Duel : texte « 0 / 1260 » sur une jauge pleine

- **Emplacement** : Client/Controllers/AreneFx
- **Reproduction** : Début d'une manche
- **Cause** : Texte non réinitialisé
- **Correction** : Réinitialiser
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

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
- **Preuve** : 06_colisee_avant_apres.jpg

### F47 · Même icône pour « Son » et « Effets »

- **Emplacement** : Client/UI/Ecrans/Reglages
- **Reproduction** : Ouvrir Réglages
- **Cause** : Icône partagée
- **Correction** : Icône propre
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 11_fenetres_finales.jpg

### F52 · Capture titrée « Impossible », ancien message encore affiché

- **Emplacement** : Client/UI/Notifs
- **Reproduction** : Se faire attraper
- **Cause** : Type de message générique
- **Correction** : Titre « Attrapé ! », ancien message retiré
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F61 · Nom des gardiens coupé par le décor

- **Emplacement** : Biomes
- **Reproduction** : Regarder un gardien
- **Cause** : Étiquette dans le décor
- **Correction** : Étiquette au-dessus
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : nom au-dessus du décor, 12 biomes regardés

### F63 · Pièces détachées dans le biome 3 (portail, planches)

- **Emplacement** : Biome 3
- **Reproduction** : Regarder le portail et le temple
- **Cause** : À vérifier
- **Correction** : À vérifier
- **Statut** : ÉCARTÉ (pas un défaut)
- **Preuve** : pièces du décor retourné (F79), à leur place depuis la correction

### F84 · Lave affichée rouge pur

- **Emplacement** : Biome 6
- **Reproduction** : Regarder la rivière
- **Cause** : La matière lumineuse rougit les couleurs
- **Correction** : Teinte compensée
- **Statut** : programmé · synchronisé · vu en jeu
- **Preuve** : 01_biomes_1_a_6_avant_apres.jpg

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
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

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
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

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
- **Statut** : programmé · synchronisé
- **Preuve** : Partie débutant complète, profil isolé Audit_debutant_7 : plus de contact entre le compteur de vitesse et la colonne ; halo d'Index pas encore revu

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
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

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
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F121 · Voleur rattrapé tard dans la nuit jamais ramené au village

- **Emplacement** : ServerScriptService/Server/Services/DayNightService
- **Reproduction** : Se faire prendre plus de 20 s après la tombée de la nuit
- **Cause** : Retour essayé une seule fois, à 20 s
- **Correction** : Vérifié pendant toute la nuit
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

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
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F130 · Les œufs rares penchent de plus en plus au lieu de vibrer

- **Emplacement** : Client/Controllers/Visuals
- **Reproduction** : Laisser un œuf Épique plusieurs minutes dans son nid
- **Cause** : Rotations ajoutées les unes aux autres
- **Correction** : Vibration autour de la pose de repos
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F131 · Ajouter un lézard fait sauter les autres d'un couloir à l'autre

- **Emplacement** : Client/Controllers/Visuals
- **Reproduction** : Obtenir un nouveau lézard pendant que d'autres travaillent
- **Cause** : Le couloir dépendait du rang dans la liste
- **Correction** : Chaque lézard garde son couloir
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F132 · Renaissance validée en selle : la scène prend la caméra en plein vol

- **Emplacement** : Client/Controllers/RenaissanceFx
- **Reproduction** : Valider en volant et voler encore deux minutes
- **Cause** : L'attente expirait sans revérifier
- **Correction** : Scène sautée si le joueur vole toujours
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

### F133 · Arriver pendant un duel : dragons figés

- **Emplacement** : Client/Controllers/AreneFx
- **Reproduction** : Rejoindre le serveur pendant une manche
- **Cause** : Seuls les dragons ajoutés ensuite étaient animés
- **Correction** : Les dragons déjà présents le sont aussi
- **Statut** : programmé · synchronisé
- **Preuve** : à venir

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
- **Cause** : Interface à part, jamais assombrie ; centre à 44 au lieu de 72
- **Correction** : À corriger
- **Statut** : OUVERT
- **Preuve** : à venir

### F143 · « Tes œufs et tes biomes » : pastille verte sur le poids

- **Emplacement** : Client/UI/Ecrans/Ameliorations
- **Reproduction** : La forge, Détails
- **Cause** : Trois éléments trop serrés
- **Correction** : À corriger
- **Statut** : OUVERT
- **Preuve** : à venir

### F145 · Rebirth : coches plus basses que leur texte

- **Emplacement** : Client/UI/Ecrans/Rebirth
- **Reproduction** : Ouvrir Rebirth
- **Cause** : Alignement
- **Correction** : À corriger
- **Statut** : OUVERT
- **Preuve** : à venir
