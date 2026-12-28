# CHANGELOG.md

## Audit avant lancement — 2026-12-22 au 28 (lots 8 à 27 ; détail et preuves : AUDIT_AVANT_LANCEMENT.md)

- **Sauvegardes et serveur** : l'absence est mesurée une fois et gardée jusqu'au calcul des gains ; les orbes du collecteur
  gardent leur valeur ; un retour rapide ne perd plus les orbes au-delà de 60 ; orbes en vol créditées au départ ; entrée
  refusée si la sauvegarde vient d'une version plus récente du jeu.
- **Arène** : partir pendant la téléportation ne bloque plus le serveur ; serveur qui ferme = duel annulé sans conséquence ;
  résultat classé écrit avant la sauvegarde du départ ; état envoyé 10 fois par seconde au lieu de 60.
- **Œufs et poursuites** : un quatrième œuf se range en réserve quand les incubateurs sont pleins ; un gardien abandonne
  derrière le fond de son biome et repart si le voleur revient ; il se pose
  pour ramasser et décolle pour atteindre un nid perché ; un voleur est ramené au village à toute heure de la nuit.
- **Vol** : atterrissage sans dérive (`Vol.FreinageAtterrissage`), plus d'arrêt net au-dessus d'un toit, deux dispositions
  des boutons de vol (téléphone, tablette).
- **Introduction** : plan d'ouverture joué à chaque fois ; retour à « Vole un œuf » si l'œuf est perdu ; titres et compte à
  rebours à la taille de l'écran ; le premier œuf éclot aussi tout seul après une déconnexion.
- **Téléphone, tablette, télé** : onglets calculés avant de dessiner (`Logic/Onglets`), une seule règle pour reconnaître
  l'appareil (`Util/Appareil`), cadeaux, Roll, piste, bulle de conseil et notifications replacés, invites au doigt séparées ;
  à la manette et au clavier, une touche ne fait plus qu'une action.
- **Scènes plein écran** : `Controllers/Scene` cache et rend l'interface, la caméra et le tchat pour les éclosions, fusions,
  Rebirths et duels.
- **Duel** : écrans de choix, de combat et de résultat refaits (portraits, recharge en cercle, hauteur selon le contenu).
- **Fenêtres** : marges, liserés bruns, croix sur tous les dialogues de choix, pastilles à jour, ornements entiers, vraie icône
  des orbes, vitesse en vol ; réponse à un geste affichée tout de suite, annonce déjà lue non répétée.
- **Textes et chiffres** : 32 textes, 14 chiffres ou messages d'économie et 11 défauts de durée corrigés ; un seul mot par chose
  (incubateur, habitat, Roll, Rebirth) ; durées en heures ; gain par minute doublé affiché la nuit.
- **Carte** (à regarder, Studio affiché) : quatorze défauts de décor corrigés (bannières, herses, bordures, disques d'or des
  habitats fermés…), cristaux à facettes, lumières des biomes au bon endroit.
- **Créatures** : ornements de mutation qui suivent le dragon, œufs rares qui vibrent sans pencher, lézards qui gardent leur
  couloir, particules propres à chaque biome, qualité « Faible » qui agit vraiment.
- **Lot 18, relecture indépendante des planches** : seize défauts de plus, tous corrigés (F300 à F315).
  - Interface : une fenêtre ouverte efface les boutons qu'elle coupe ; cadeaux du jour, panneau du Roll, pastille du jour et de la
    nuit et boutons des scènes refaits avec le cadre du jeu ; notifications plus grandes et sans doublon ; textes du duel mesurés
    à leur taille finale ; portraits fondus dans leur cadre.
  - Caméra : le décor entre la caméra et le joueur devient presque transparent, puis revient (`Controllers/VueDegagee`,
    `Controllers/FormesDecor`, `Logic/FormeDecor`) ; gradins et torches cachés côté caméra pendant un duel.
  - Poursuite : une seule consigne à la fois, titre du gardien en bas, voile rouge sous les boutons.
  - Décor (à regarder, Studio affiché) : un coussin remplace le gros œuf de décor des 48 nids ; plaques et troncs presque noirs
    recolorés, pavage réaligné (35 maillages, `tools/studio/install_monde9_retouches.luau`) ; pelouse prolongée sous les
    collines (F146) ; chemin doré relevé.
  - Dépôt : nom en jeu du testeur masqué sur 20 anciennes images.
- **Lot 19, relecture du code des lots 12 à 18** : treize défauts, tous corrigés (F316 à F328), puis le bandeau (F329).
  - Dragons : la place du premier dragon est gardée pendant qu'on le monte ; changer de compagnon se fait en un seul échange ;
    la part de la monture compte dans la Fusion.
  - Poursuite : distance d'abandon calculée avec la taille du gardien (`GuardianChase.abandonFond`).
  - Duel : abandonner entre deux manches garde l'écran de résultat.
  - Base : devant un incubateur, la touche ne propose plus la Fusion ; la passerelle du marais ne s'efface plus.
  - Cadeaux du jour : plus de bouton par-dessus, plus de réouverture seule, bon choix à la manette.
  - Interface : un seul bandeau pour l'introduction et la recherche d'un adversaire (`Royaume.bandeau`, `Hud.bandeau`) ;
    « Quitter » la piste au même style ; le titre du gardien ne couvre plus le sac.
- **Lot 20, fluidité des menus et relecture du lot 19** (F331 à F356).
  - Fenêtres à cartes : une seule liste pour sept écrans (`Commun.liste`) ; elle dessine ce qu'on voit, puis la suite. Choisir un
    dragon ne refait que sa fiche (`ctx.partie`). Au téléphone, fermer un menu ne refait plus toute l'interface.
  - Dragons : la place gardée au premier dragon n'est plus proposée ni donnée ; aucun changement de rôle ne fait tomber le
    joueur en vol ; un compagnon monté reste compagnon ; une sauvegarde qui avait deux rôles se répare au chargement.
  - Recherche d'un adversaire : elle s'efface devant une fenêtre, une scène ou un conseil déplié ; le reste se pose dessous.
  - iPad : cartes des compagnons et de la fusion remises dans leur cadre, filtres à la taille du doigt.
  - Manette : la carte choisie reste sélectionnée à l'ouverture, en défilant et après la grande carte.
  - Selle et fiole refusées en plein vol au lieu de faire tomber le joueur ; aperçu 3D gardé quand l'écran change de format.
  - Poursuite : plus de zone, au fond d'un biome, où le gardien ne pouvait ni attraper ni abandonner.
- **Lot 21, nouvelles interfaces** (F357 à F369 ; règles : `UI/CHARTE_INTERFACE.md` ; planches `23` à `25`).
  - Tout est redessiné dans un seul style : écran de jeu, fenêtres, annonces, conseils, éclosion, fusion, Rebirth, duel, poursuite
    et panneaux de la base. Fond sombre, une couleur par menu, gros chiffres, prix en vert, cartes à la couleur de la rareté.
  - Aucune fonction retirée. Aucune image ajoutée : cadres, ombres et écailles sont dessinés par Roblox, les icônes sont celles
    du jeu. « La forge » s'appelle maintenant « Améliorations ».
  - Menus plus légers : ils glissent au lieu de grandir, les cartes se dessinent trois par trois, une fenêtre fermée est supprimée
    par petits paquets (`Kit.jeter`).
  - Téléphone : rien sous les boutons de Roblox ni sur le bouton de saut ; champs et filtres plus hauts.
  - Index : « Où les trouver ? » montre les œufs en images, la meilleure chance d'abord.
  - « Lézards au repos » remplace « débordés » quand aucun ne travaille.
  - Réglages morts retirés : `GameConfig.UI`, cadres d'`IconesV3`.
- **Lot 22, interfaces relues et corrigées** (F370 à F395 ; planches `26`).
  - Couleur des boutons : vert = possible, gris = impossible, or = déjà choisi, bleu = aller ailleurs, rouge = fermer ou danger.
  - Au doigt, 30 pixels au moins partout (`Kit.auDoigt` remplace `Kit.hauteurChamp`).
  - Échap, retour arrière et B passent toutes les scènes, puis ferment la carte ; rien ne réagit derrière.
  - « Mes œufs » dit ce qui est possible : incuber, attendre, s'approcher ou aller aux incubateurs.
  - Une fiole est refusée, et gardée, si la mutation du dragon est égale ou plus forte (`MutationStats.canApply`).
  - Taille « Grande » au téléphone : l'heure ne couvre plus « Sauvage », le Roll ne cache plus « Monture ».
  - Le nom d'un gardien attend la fermeture du menu ouvert au lieu d'être perdu.
  - Textes : « un orbe », « ×2 », « /min », « Vitesse · 3,0 s par orbe », « S'entraîner ».
- **Tests de sauvegarde** : ils attendent un fait (verrou rendu, joueur refusé), plus une durée fixe, trop courte sur un ordinateur
  chargé (`Faux.serveur().jusqua`). Le jeu n'était pas en cause.
- **Lot 23, contrôle 3D puis corrections** (F396 à F433 ; planches `27`, vraies captures après corrections : `28a`, `28b`).
  - Bases : arche du 9ᵉ Rebirth retirée, compteur du collecteur relevé, disques d'or et rectangles roses remplacés, vraie auge,
    vrais toits, têtes de dragon sculptées sur la piste, les socles du Roll et le trône du Colisée.
  - Village et Colisée : allées dégagées, lanternes allumées, vraies fleurs et coupes, arcades, herses entières, gradins sans trou.
  - Biomes : 208 pieds de décor reposés sur le relief (`World/PiedsBiomes`), cascades courbes, rives, cristaux à facettes, pitons
    taillés pour les nids perchés, fin du monde en mer de nuages (`World/Monde9Complements`), lueurs des biomes 10 à 12 à la
    bonne couleur ; 206 maillages retouchés dans Studio (`tools/studio/install_monde9_lot23.luau`), anciens numéros gardés.
  - Vue dégagée : table des formes refaite pour les nouveaux maillages, sinon 132 décors ne s'effaçaient plus devant le joueur.
  - Scènes : une seule à la fois, éclosion passée proprement, fusion plus lisible, lumière de l'incubateur réduite.
  - Vol d'un œuf : un seul œuf à l'écran, porté plus bas ; carte « Transport » exacte ; jauge lisible ; annonces l'une après l'autre.
  - Haut de l'écran : un seul message à la fois ; l'annonce d'un œuf rare attend la fin du trajet ou de la scène (F432, F433).
  - Incubateurs pleins avec un œuf prêt : l'invite propose d'éclore, au lieu d'annoncer « Ranger » (F431).
  - Outils : le monde se construit et se regarde hors de Studio (`tools/apercu`) ; essais `decorbiomes` et `liste`.
- **Lot 24, deuxième séance 3D puis corrections** (F434 à F482 ; planches `28d` et `28e`, vraies captures après corrections : `29a` à `29d`).
  - Couleurs : Roblox éclaircit et sature les pièces lumineuses, l'or devenait jaune citron et les teintes pâles devenaient
    blanches. Loi mesurée puis inversée (`Util/Neon`), appliquée partout : bases, village, Colisée, biomes, piste, tornades, yeux et
    cristaux des 93 dragons et 60 lézards.
  - Scènes : premier œuf dégagé de sa lumière jaune, corps du dragon présent dès l'ouverture, ornements des dragons mutés à la
    bonne taille, caméra du Rebirth refaite, plus de touches ni de pancartes pendant une scène.
  - Colisée : pierre claire, braseros, bannières, blasons, tenture sous le trône, lutrin, stèles encadrées ; herse fermée devant
    l'arche, où un mur invisible arrêtait déjà le joueur.
  - Bases et village : arbres, rochers et lanternes du kit, parvis pavé devant chaque base, statue centrale en or, base à neuf
    Rebirths en ivoire et pourpre ; rune ambiguë retirée partout.
  - Roll et piste : socles et levier à griffes et à runes, places à débloquer marquées au sol, œil de dragon au centre de la piste.
  - Lézards : dix trajets sans collision (`Layout.trajetLezard`), le compteur du collecteur reste lisible.
  - Biomes : 79 décors accrochés à des parois retirés, rives, bassin et pont du biome 1, chutes des îles volantes en nappes, panneaux
    des portes attachés, temple des biomes 9 et 12 écarté du gardien ; 57 maillages retouchés dans Studio
    (`tools/studio/install_monde9_lot24.luau`), anciens numéros gardés.
  - Outils : filmer et photographier une séance en une fois (`tools/seance`).
- **Lot 25, troisième séance 3D puis corrections** (F486 à F514 ; planches `29e` à `29h` ; image encore à regarder dans Roblox).
  - Gardiens : une pièce de cou pour chacun des douze (`tools/studio/install_cous_gardiens.luau`) ; la tête flottait devant un cou
    creux pendant le rugissement. Nom placé au-dessus de la tête levée.
  - Couleurs : l'air de la scène fait virer les lueurs jaune pâle au saumon ; `Neon.creature` en tient compte. Stade 11 des tornades,
    cristaux de nuit, traînées des tornades.
  - Bases, village, Colisée : têtes et griffes de pierre toujours là au retour d'une expédition, enseigne « Vente » derrière son
    tapis, paniers creux, emplacements fermés en vrais rochers, bordures, fontaine, seuils, bannières de la porte du Colisée.
  - Scènes : le vrai dragon dès l'ouverture des cartes d'éclosion et de fusion, rareté écrite sous lui, fin du Rebirth côté cour,
    caméra du duel posée tout de suite, chiffres empilés, compte à rebours de l'incubateur d'accord avec la pierre gravée.
  - Fenêtres : une seule image par fiche de dragon, portraits de lézards entiers, bulle « Nouveau dragon » après la scène.
  - Biomes : 24 maillages retouchés dans Studio (`tools/studio/install_monde9_lot25*.luau`, anciens numéros gardés), chutes des îles
    volantes refaites, panneaux des portes 7, 8 et 11 suspendus, un seul nom gravé par porte, nuit plus claire aux biomes 10 et 11.
  - Relecture du code : neuf défauts corrigés puis rejoués en jeu (F506 à F514), dont la carte « Voir en grand » vide une seconde, le
    duel filmé penché après un vol ou dans le vide pendant une éclosion, l'enseigne de vente sur le passage des grands lézards et la
    margelle de la fontaine sans collision.
  - Outils : l'aperçu calculé applique la loi mesurée du néon (`tools/apercu/rendre.py`).
- **Lot 26, derniers restes des biomes et des gardiens** (F483 à F485 ; planches `30a`, `30b` ; image encore à regarder dans Roblox).
  - Sols : à huit frontières, la couleur passe en douceur d'un biome à l'autre, au lieu d'être coupée net de chaque côté du chemin.
    Aucune forme changée (`tools/studio/install_monde9_lot26.luau`).
  - Gardiens : plus de traits noirs entre les plumes, plus de dents noires. Le fond des douze textures est rempli dans Studio, à
    partir des images déjà en place (`tools/studio/install_textures_gardiens.luau`), anciens numéros gardés.
  - Biome 2 : la falaise nue à côté de la cascade a ses colonnes de roche.
  - Rectification : les cinq piles de roche devant les repaires (F483) étaient déjà retirées au lot 25. Le bilan du 24 décembre les
    disait encore en place, par erreur.
  - Outils : écart de couleur et trous mesurés aux frontières (`tools/apercu/frontieres.py`, `trous.py`), suite
    `textures_gardiens`, visite 3D courte étendue au lot 26.
- **Lot 27, trois dragons resculptés, en proposition** (F56, F62 ; planches `31a` à `31d`, film). Rien n'est installé dans le jeu.
  - Ventelot (cerf-volant vivant), Galopin des Brises (coureur à plumes) et Bourdrake (bourdon-dragon), soit 71 % des premiers œufs
    d'un débutant : modèles originaux faits par nos scripts Blender, sans crédit ni achat (`blender/dragons_sculptes`).
  - Ils gardent le squelette de leur famille : les animations déjà dans le jeu leur vont telles quelles.
- **Gueules à l'endroit** (F516 ; planche `31e`). Chez tous les dragons, la mâchoire tournait à l'envers et rentrait dans le crâne au
  lieu de s'ouvrir ; chez Fulguraile, les dents du bas sortaient par le dessus du museau. `CreatureAnim` la remet à l'endroit pendant
  l'animation. Aucun modèle ni aucune animation n'a changé.
- **Tests** : nouvelles suites `arene_serveur`, `absence`, `incubateurs`, `appareil`, `onglets`, `depart`, `graphismes`,
  `annonces`, `formedecor`.
- Rectification : le message du commit 3c8d2a2 annonce « 33 textes et 21 textes d'économie corrigés ». Deux points n'ont pas été
  changés, car ils demandent un choix du propriétaire : les noms de deux gardiens (F253) et la piste gratuite (F271).

## Audit avant lancement — 2026-12-22 (lots 1 à 7 ; détail et preuves : AUDIT_AVANT_LANCEMENT.md)

- **Sauvegardes** : plus jamais de profil vide si Roblox est en panne (entrée refusée avec un message), verrou rendu si le
  joueur part pendant le chargement, charge des lézards créditée à la déconnexion, erreur d'un joueur isolée des autres,
  synchronisation partielle (seules les données changées partent vers le client).
- **Introduction** : apparition face à l'objectif, HUD allégé, chemin de lumière en tronçons (`Logic/CheminLumiere`,
  `Controllers/CheminSol`) qui passe par les portes et contourne les murs, monture prête dès l'éclosion, touches affichées,
  anneaux à la hauteur du vol, premier œuf presque sans poids, conseils en pause pendant l'introduction.
- **Poursuites** : pression du gardien (`GameConfig.Guardian.Pression`), entraînement seulement en courant.
- **Lézards** : premier lézard = petite aide (`GameConfig.Lizards.TrajetReference`).
- **Arène** : attribut `EnDuel` enfin posé (ni monture ni téléportation), profils d'essai hors classement, vrai dragon du
  joueur, bandeau de recherche, joueur occupé qui garde sa place.
- **Décor des 12 biomes** : 593 maillages remis à l'endroit (ils étaient creux et retournés), reliefs compris ; monuments
  corrigés, lave arrêtée au biome 6, écume et rayons transparents, parois rocheuses entre les biomes ; biomes 10 à 12
  habillés avec les décors des biomes 4, 8 et 9 recolorés ; mer et falaises autour du village ; pitons en roche.
- **Dragons** : ailes en selle, mutations des deux dragons sculptés, apparence exclusive du premier dragon partout.
- **Interface** : ruban et onglets fixes, Arène au style du jeu, notifications ajustées, clic dans une fenêtre sans la fermer,
  raretés lisibles (`Config/CouleursRarete`), conseils et objectif revus.



## Gardiens de l'entrée du Colisée — 2026-12-21 (code, non synchronisé)

- Les deux statues de dragons assis à l'entrée du Colisée (blocs de marbre gris) sont remplacées par de vrais modèles
  de dragons du jeu, texturés et colorés : Braisillon (ouest) et Voltrave (est), 10 studs, sur leur socle de pierre
  cerclé d'or, avec un anneau lumineux à la couleur de l'élément. Sans assets (tests), l'ancien assemblage sert de
  secours, désormais teinté. Statues fixes, sans collision. Non vérifié en jeu (Studio fermé).

## 2026-12-19 — V324 corrections (code, non synchronisé dans Studio)

- **Introduction** : le premier œuf incube 5 s (au lieu de 8) puis **éclot tout seul** ; avant, il fallait revenir
  appuyer sur E (l'essai filmé a attendu ~2 min 30). Pendant l'incubation : lumière qui enfle, colonne dorée qui monte,
  tourbillon d'étincelles, gros chiffres 5…1 (IntroFx `couveuseSpectacle`).
- **Vol** : le plané **tient l'altitude** (`Vol.ChutePlane` 4,5 → 0) ; le linteau invisible de l'ancienne porte V312
  ne collisionne plus ; piliers invisibles dans le groupe `PorteCrane`, cavalier et monture dans le groupe `Monture`
  (ils ne se heurtent plus) : plus de dragon bloqué sous les cornes du crâne.
- **Production** : la monture (rôle « mount ») et le dragon de départ pendant la balade produisent à **50 %**
  (`GameConfig.Production.MontureRatio`), crédités directement au collecteur (aucune orbe en vol, aucun double) ;
  HUD « +X /min » et gains hors connexion à jour. Voltrave d'un nouveau joueur : 331/min → 166/min à dos de dragon
  (avant : 0). Logique pure `Shared/Logic/ProductionMonture` + `tests/productionmonture.spec.luau`.
- **Cadeaux** : croix de fermeture et coche **dessinées** (la police n'a pas ✕ ni ✔ : bouton vide) ; illustrations
  **3D en relief** (cadeau, tas de pièces, coffre) qui tournent dans chaque carte ; tranche et reflet de relief ;
  survol qui soulève la carte ; gerbe de pièces à la récupération. Un jour manqué ne fait toujours rien perdre.

## 2026-12-19 — V324 corrections (essais)
- `TESTS.md` : intro complète jouée au clavier, essais en arrière-plan (Roll, tapis, capture, reprise, migration).
- `CAPTURES/v324/finale/` : 7 captures, planche, vidéo de 30 s.

## 2026-12-19 — V324 (suite : installation, nid perché, simulations, essai en jeu)
- Fulguraile : `Config/DragonDepart.V324`, `ModelFactory.dragon(sp, mutation, depart)`, attribut d'habitat
  `DragonDepart`, 5e champ de `Monture`, `depart` dans la révélation d'éclosion ; installeur `tools/studio/install_fulguraile_v324.luau`.
- Entrée en crâne : `WorldBuilder.buildBaseV312` (porte V312 invisible gardée pour les collisions, crâne sans collision,
  plaque du nom, `majCrane` aux Renaissances 1/3/6) ; installeur `tools/studio/install_entree_crane_v324.luau`.
- Nid perché : `Layout.NidPercheLocal`, piton rocheux + nid 4 de chaque biome, `GameConfig.NidPerche.TiragesRarete = 2`.
- `Capture.DelaiGardien` 0,6 → 3,5 s ; IntroFx : texte de la bulle avant les boutons.
- Simulation : mode `v324` de `tests/progression_sim.luau` / `tools/sim_debutant.luau` ; `SIMULATIONS_V324.md`.

## 2026-12-19 — V324 (grande mise à jour gameplay, étape 1 écrite ; rien synchronisé ni publié)
- Introduction (`Logic/Introduction`, `IntroService`, `Controllers/IntroFx`) : départ sans dragon ni lézard ; œuf
  lumineux, fuite, couveuse (incubation 8 s), éclosion du dragon RARE garanti (Voltrave, drapeau `depart`, une seule
  fois), monter, anneaux de vol, piste ; bulle unique, chemin de lumière, « Passer » (donne aussi le dragon), « Aides ».
- `GameConfig.StarterDragon` = Voltrave, `AncienDragonDepart` = Brindeflamme (anciens profils marqués `depart` : monture
  sans selle conservée), `StarterLizard` = nil. Tutoriel muet pendant l'introduction.
- Roll : levier médiéval physique, tirage GRATUIT, adoption payante par socle (`AdopterLezard`, anti-double), plaques
  (nom, rareté, probabilité réelle, vitesse, capacité, prix).
- Piste : panneau et grande fenêtre supprimés ; gains réels animés autour du personnage, traînée de vent, bouton discret.
- HUD : compteur de vitesse permanent sous l'argent (icône, valeur seule).
- Vente : tapis vert (vente au contact, plus de touche « Vendre »), animation `VenteFx` (orbes, pièces, montant réel).
- Cadeaux quotidiens (`Logic/Cadeaux`, `CadeauxService`, `CadeauxFx`) : 7 récompenses, jour UTC du serveur, aucune perte.
- Agents : capture sans téléportation (œuf au sol, reprise, gardien qui le récupère), alerte « Il te talonne ! » liée
  à l'état serveur `Poursuite`, vol magique des gardiens sans ailes ; vol plus rapide et spectaculaire (`VolSpectacle`,
  `VOL_V324.md`) ; modèles Blender Fulguraile et entrée en crâne (`blender/v324/`, non installés).

## 2026-12-19 — V323 publiée dans l'expérience privée
- Place privée publiée (Alt+P) : la V323 est jouable depuis l'application Roblox ; expérience toujours privée.
- Tag git `v323-essai-prive` ; restauration possible vers V296 / V317 par l'historique des versions.

## 2026-12-19 — V319 (retour ChatGPT sur la V318 : tornade et panneaux)
- `VortexStages` : champs `orbes` (6 au stade 0, +2 par Renaissance), `trainee`, `eclat`. `VortexFx` : orbes lumineuses
  à traînées qui tournent dans l'entonnoir (spirales magiques, intérieur plus rapide, montée et descente lentes,
  `BulkMoveTo`), bras et bord plus opaques (`Opacite` 0,16), éclat 0,5 → 0,62, lumière plus forte à chaque Renaissance.
- `Pupitres` : avant-corps crénelé du rempart (grès, épaisseur du mur), niche, pilastres à chapiteau et lanterne,
  appui et linteau de pierre, tête de dragon en clé de voûte ; panneau abaissé (pied 1,4 → 0,9).

## 2026-12-19 — V318 (vortex extérieur, panneaux muraux, vitesse entraînée seulement)
- `Layout` : vortex derrière la base, hors du rempart du fond (`Vortex` (0,66,66), `QueueVortex` (0,15,62) bruts).
  `VortexFx` : bas de la tornade abaissé (38 → 26) ; stades de Renaissance inchangés.
- `TrajectoireVol` : aller habitat → queue du vortex (phase « Collecte », vol stationnaire) → collecteur → dépôt →
  retour ; points de collecte variés par habitat et par vol ; `longueurs`, `croisiere`, bornes facultatives.
  `ProductionService.flightTimes` : durées avec le vortex. `Visuals` : orbes qui sortent du vortex et restent sous le
  dragon ; plus d'orbes autour de l'habitat (`OrbesVisibles` 0).
- `Pupitres` : panneaux muraux contre la face intérieure du rempart avant (x = ±18), sans poteaux ni socle ; case
  Vitesse retirée (PROGRESSION : Roll et Chance en pleine hauteur).
- Vitesse du joueur : achat retiré (Forge, panneau, `UpgradeService` refuse « Speed »). `PisteDraconique` :
  0,5 stud/s par niveau, plafond 16, facteur œuf 1. `Session.speedBonus` = max(achats passés, piste).

## 2026-12-19 — V315 (sculptures Blender, collecteur, nids, sceaux, tutoriel)
- Blender `sculptures_v315.py` : TeteDragon et Griffe (assets 83451179238337, 125243464502037) ; `Sculptures.luau` les pose.
- `WorldBuilder` : porte (têtes, bagues, runes, griffes), collecteur draconique, nids naturels + incubation, sceaux naturels,
  habitats 1-2 mis en valeur. `Colisee` : têtes sculptées. `PisteService` : 2 statues au lieu de 4.
- Client : `OrbitesFx` (orbes en orbite, local) ; `Tutoriel` : bulle repliée en pastille.
- `install_sculptures.luau` : boîte englobante calculée dans le monde, PrimaryPart retiré (têtes couchées vues en jeu).

## 2026-12-19 — V312 en jeu
- `Colisee` : étiquette flottante « COLISÉE DES BLASONS » retirée (vue en jeu au-dessus de l'entrée).

## 2026-12-19 — V312 (réorganisation des bases et du village)
- `WorldBuilder.buildBaseV312` : base compacte commune aux 4 bases (ancienne `buildBase`/référence et Forge plus construites).
- `Layout`, `HabitatsVol` : nouvelles cotes (base 84, habitats en double arc, piste interne, socles, nids, fusion).
- `Pupitres` : panneaux dans la base, face à la porte. `SoclesFx` : lézards face au joueur, plaques réduites.
- `RollService.dansSaBase` : Roll refusé hors de sa base. `Assistance` : chemin lumineux par défaut, bulle repliée.
- `WorldBuilder` (village) : classements autour de la fontaine + podiums ; `Colisee` : entrée monumentale, avenue.
- Outils : `tests/construire_monde.luau` (partagé), `tools/vue_dessus_v312.luau` + `.py` (vue aérienne calculée).

## 2026-12-19 — retours du test joueur
- `PisteService` : seul le propriétaire de la base s'entraîne sur sa piste (contrôle serveur).
- Test `tests/permissions_bases.spec.luau` ; plan `PLAN_REORGANISATION_V312.md` et vue aérienne proposée.

## 2026-12-19 — vérifications Studio affiché (place privée V311)
- `SoclesFx` : plaque d'infos `AlwaysOnTop = false` (vérifié à l'image ; avec `true` elle ne s'affichait pas).
- Captures, vidéos et planche : `CAPTURES/2026-12-18_retours_v307/`.

## Retours ChatGPT sur la V307 (2026-12-18 nuit, place privée V309)
- `Pupitres` : cases entièrement colorées (plus de fond noir), icônes, valeurs et niveau agrandis, bois clair.
- `SoclesFx` : autel médiéval (marches octogonales, fût sculpté, serres, pilier à tête de dragon gueule ouverte,
  cristaux sur rochers, runes gravées) ; lézards ×1,4 ; plaque d'infos en SurfaceGui tournée vers la caméra ; carte
  parchemin, probabilités repliées, dépliées vers la gauche.
- `PisteService` : 48 dalles en deux rangées, 12 runes gravées, statues ×1,8 sur colonnes, allée pavée d'entrée.
- `GraphicsProfile.allegerOmbres` : ombres coupées sur les pièces de moins de 3 studs (bases, piste, autels).
- `DataService.keyFor` : Studio sans ProfilVierge = « ESSAI_studio_<id> » ; clé figée par session. Test Lune.
- `StudioTestHook` : commande `aventurePiste` (vrai ramassage d'œuf, XP mesurée).

## Corrections groupées (2026-12-18 nuit, place privée V307)
- Roll sur socles : `RollService` réécrit (remote `LancerRoll`, tirage par socle, doublons en pièces), `Logic/RollSocles`
  + test, `Controllers/SoclesFx` (autels, révélation, carte de lancement) ; écran Roll retiré du menu ; migration des
  anciens tirages ; tutoriel, aide et assistance au prix du lancement ; chance affichée « ×1,08 ».
- `Pupitres` : 7 tableaux remplacés par 2 grands panneaux à cases (achat direct, invite par case, MAXIMUM).
- Piste : niveaux plus rapides, XP en portant un vrai œuf, bonus de vitesse à moitié avec un œuf, 6 œufs distincts,
  course animée, foulée par œuf, statues détaillées ; simulateur avec le bonus de vitesse.
- Base : sable des enclos et 2 arbres retirés devant les socles (même suite aléatoire : décor et biomes inchangés).
- Liens des captures : `CAPTURES/` en majuscules (404 sur GitHub corrigés).

## Piste draconique (2026-12-18, place privée V302)
- Nouveau système d'entraînement unique : `PisteService`, `PisteFx`, `Config/Logic PisteDraconique`, test Lune.
- Retirés : ForceService, TrainingService, ForceFx, TrainingFx et la station du village ; remote « Piste » ajoutée.
- Vitesse (Session, Donnees) : bonus de piste, l'ancienne station de vitesse devient un plancher. Carte Force de
  l'écran Améliorer : progression de la piste. `tools/tableau_piste.luau` ; `tools/sim_force.luau` mode `PISTE=1`.

## Icônes V4, finalisation (2026-12-18, place privée, après v288)
- 31 icônes d'une même famille (`UI/icones_v4`) : 6 nouvelles (arène, chance, production, incubation, médaille,
  récompenses), 3 redessinées (compagnons, détails / quêtes, fusion), vitesses du joueur et des lézards téléversées ;
  Argent V3 validée inchangée. Branchées par clé seulement (aucune interface refaite) ; repli sur l'ancienne icône.

## Finalisation accélérée V1, contrôle qualité et version candidate (2026-12-18, place privée v288, tag v1-candidate)
- Arène : l'interface du jeu est masquée pendant un duel et rendue à la fin ; écran Arène lisible au téléphone
  (boutons dans l'écran) ; marque « IA » sur l'adversaire.
- Éclosions : nom de rareté en majuscules accentuées (« LÉGENDAIRE »). Renaissance : plan final sans obstacle.
- Duel à 2 joueurs, déconnexion et récompenses vérifiés ; procédure de sauvegarde et de restauration (FINALISATION.md).

## Finalisation accélérée V1, livraison 2 (2026-12-18, place privée v281)
- Éclosions (`HatchReveal`, système existant amélioré) : bandes cinéma (masquées sur téléphone), bannière du nom de la
  rareté à sa couleur, contre-jour qui s'éclaire pour les raretés 5+, Échap / B / retour arrière pour passer dès 0,5 s,
  version express (×2,2) quand d'autres éclosions attendent.
- Cinématiques : la caméra est toujours rendue libre à la fin (bug réel : caméra figée si une cinématique démarrait
  pendant la bienvenue). Titre de la Renaissance avec contour noir.
- Pupitres : arbre de la base déplacé de (-31,-34) à (-30,-21) ; il occupait la place devant 2 pupitres.
- Arène « Colisée des Blasons » (préparation PREPARATION/ARENE réutilisée) : Colisée en primitives dans la réserve
  (0,0,180) + pupitre et stèles sur le parvis ; duel 1 contre 1 en 2 manches gagnantes, 3 dragons, choix caché ;
  statistiques normalisées (seuls famille et élément comptent : aucun avantage payant ni de rareté) ; cote Elo, 8 rangs,
  médailles, titres et blasons ; file avec fenêtre qui s'élargit, Reflet IA après 20 s, entraînement 3 difficultés ;
  abandon / déconnexion = défaite sans perte matérielle. Logique pure `Shared/Logic/Arene*` + 2 suites Lune ;
  `ArenaService`, `Colisee`, `AreneFx`, écran `Arene`, bouton « Arène » du HUD. Valeurs PROVISOIRES (`Config/Arene`).

## Finalisation, livraison 1 (2026-12-18, place privée v276)
- Inventaire des fonctionnalités prévues non terminées : `FINALISATION.md`.
- Cinématique de Renaissance (`Controllers/RenaissanceFx.luau`) : locale, déclenchée quand le nombre de Renaissances
  augmente ; 7 plans (serment, vortex, éclat, rune du stade, orbite, salut des dragons, titre « Renaissance n · stade »
  + multiplicateur) ; version courte 3 s si le stade a déjà été vu dans la session ; « Passer » dès 0,8 s (bouton,
  Échap, B) ; différée en vol, en selle ou avec un œuf. Durées PROVISOIRES.
- Pupitres d'amélioration (`UI/Pupitres.luau`) : 7 pupitres de pierre autour de la forge, dans sa propre base, pour les
  améliorations existantes (la Force reste à la station). Plaque : icône, nom, niveau → suivant, prix (« manque »).
  « Améliorer » (maintien 0,35 s, E / X) = même achat serveur que la forge ; « Détails » (F / Y) ouvre la forge. Effet
  et son seulement quand le serveur confirme. Emplacements PROVISOIRES trouvés par recherche automatique de zones libres.

## Corrections après la séance V256 (2026-12-18, testées en jeu, place privée v271)
- Ailes devant la caméra : un dragon d'habitat placé entre la caméra et le joueur (ou contre la caméra) devient
  translucide pour ce joueur (`Controllers/Visuals.luau`, `degagerVue`, 0,75 PROVISOIRE) ; jamais en selle, et sans
  annuler un masquage déjà fait par un autre effet (baptême de l'air, fusion).
- Téléphone et tablette : la bulle de conseil se place à droite de la colonne Index / Rebirth et au-dessus de la
  barre Sac / Dragons / Lézards / Œufs / Améliorer quand elle la chevaucherait (`UI/Tutoriel.luau`, `placer`).
- Éclosion : l'œuf révélé est celui du nid et de l'incubateur (famille du biome, champ `famille` envoyé par
  `EggService`, repli sur l'élément du dragon dans `HatchReveal`).

## Séance V256 — dragon de départ v2 en jeu (2026-12-18, place privée, deux profils vierges)
- V256 synchronisée dans Studio par paquet (`tools/studio/paquet_sync.py`, 32 scripts) ; 7 animations v2 branchées
  (`Config/DragonDepart.luau`), geste « Accueil » joué à la caresse (`Controllers/Bienvenue.luau`).
- `tools/studio/filmer.sh` : enregistrement ffmpeg de la fenêtre Studio avec le son.
- Vidéos locales (non versionnées, trop lourdes) : `CAPTURES/seance_v256_2026-12-18/partie_complete.mp4`, `partie2.mp4`.

## Environnement de développement (2026-12-17)
- `PLUGINS_ROBLOX.md` : MCP Roblox (capacités essayées), 13 plugins vérifiés sur sources officielles, outils d'optimisation,
  mesures SceneAnalysisService (579 k triangles / 359 appels hors ombres, 84 lumières actives).
- Dragon de départ v2 téléversé (modèle 97563173846103, 3 textures) et installé dans la place privée (v263) :
  `ReplicatedStorage.Assets.DragonsVariantes.Brindeflamme_BraiseMalicieuseV2`, 43 os. Code V256 pas encore synchronisé.
- Essais MCP rangés dans `ServerStorage.EssaisMCP` (tour procédurale, lanterne générée) ; matériau `EWAD_EssaiPaveChateau`.

## V256 — validation conditionnelle V253 : dragon de départ, game feel, cohérence (2026-12-17, écrit, non testé en jeu)
- Dragon de départ v2 « Braise malicieuse » : 8 824 triangles, 43 os (37 de la famille + paupières, oreilles), envergure
  18,6 studs, écailles (couleur + rugosité + normale), 23 pistes dont Repos/Vol/Plane/Accueil refaites.
  `Config/DragonDepart.luau`, `ModelFactory`, `Animations` ; installeur `tools/studio/install_dragon_depart_v2.luau`.
- Monture de départ : Brindeflamme montable (`saddleCompatible`) avec un harnais d'apprenti gratuit (stats de la selle de
  cuir, jamais sauvegardé) ; retour au perchoir ; conseils « Monte sur ton dragon » / « Apprends à voler » ; baptême
  toujours facultatif et plus proposé après un vol libre (`MontureDepart`, `MountService`, `Assistance`, `Bapteme`).
  EggService : vitesse du harnais forcée sur Cuir.
- Vol : piqué/montée, battements visibles et sonores, traînées, poussière, FOV, caméra de poursuite amortie
  (`Config/Sensations`, `Logic/SensationsVol`, `VolFx`, `MountFx`).
- Prise d'œuf (arrêt sur image, saut de l'œuf), poursuite (vignette, cœur, « Échappé ! »), éclosion graduée par rareté,
  entraînement animé (`Config/SensationsJeu`, `Logic/Sensations`, `SensationsFx`, `RisqueOeuf`, `GuardianFx`,
  `HatchReveal`, `TrainingFx`, `ForceFx`) ; 9 sons originaux dans `blender/sensations/` (à téléverser) ; la case Œufs du
  HUD pulse à la prise.
- Cadre léger des cases (`Royaume.LEGER`), Accueil/Sauvage en `Royaume.navV3`, icônes `speedPlayer`/`speedLizard` et cases
  `_v2` produites (à téléverser), structures flottantes corrigées (`WorldBuilder`, `ILES_VILLAGE = false`).
- Tests : suites `sensations`, `sensationsvol`, `monturedepart`.

## V253 — synchronisation Studio et icônes V3 téléversées (2026-12-17)
- Les 35 fichiers V253 copiés dans la place privée (version 261) ; tailles contrôlées.
- 23 icônes V3 et 6 cases V3 téléversées ; ids dans `Shared/Config/IconesV3.luau` et `UI/icones_v3/A_TELEVERSER.md`.
- Essai en jeu : voir TESTS.md (60 images/s avec 4 bases remplies, sous réserve ; base 1 : 896 pièces ; vortex : 34 Beam).

## V253 — corrections groupées (écrites, non testées en jeu)
- Première expérience : Layout.Local.Spawn (0,3,-22), pose automatique du dragon de départ, Bienvenue.luau (accueil), remote
  Bienvenue (Guard.on), premier lot accéléré une fois (GameConfig.PremiereExperience, PROVISOIRE), invite « Poser » relevée.
- Baptême de l'air : Bapteme.luau, BaptemeService, BaptemeFx, remote Bapteme, étape d'assistance en fin de liste.
- Animations : CorpsVivant.luau, sorties horizontales (HabitatsVol), CreatureAnim/Sons/Visuals, LOD d'animation.
- Vortex : VortexFx réécrit, VortexLod.luau (logique pure).
- Base de référence : WorldBuilder (habitats, cour, chemins, remparts), 898 pièces.
- Interfaces : IconesV3.luau, Kit/Royaume/Hud (cases V3, tailles tactiles), UI/icones_v3/A_TELEVERSER.md.
- Tests : vortexlod, corpsvivant, bapteme, basereference, premiereexperience ; debutant et assistance adaptés.

## Preuves en jeu V248 — 2026-12-17 (soir)
- CAPTURES/cq_v248_2026-12-17/ : captures, vidéo du cycle d'un dragon, planche, mesure d'images/s. Aucun code modifié.

## V248 synchronisée et essayée côté serveur — 2026-12-17 (soir)
- Place privée : WorldBuilder, BaseReference, VortexFx, Visuals, CreatureAnim, MutationFx, Monde9Lod, HabitatsVol,
  TrajectoireVol, ProductionService, GameConfig, StudioTestHook identiques à GitHub.
- StudioTestHook.verifierMigration : contrôle d'argent indicatif aux sessions suivantes (fausse alerte constatée à
  l'essai d'idempotence : les gains de la 1re session dépassaient le remboursement).

## Contrôle qualité V248 — 2026-12-18
- WorldBuilder : architecture de la base de référence (BaseReference.Bases = {[1]=true}) ; textes flottants retirés sur cette base.
- VortexFx réécrit ; Visuals.attenuerEclat ; CreatureAnim graine par dragon ; TrajectoireVol.placesDepot (serveur aligné) ; Monde9Lod masque le décor hors couloir vu du village.
- StudioTestHook : preparerMigration, verifierMigration, journalNouveauJoueur, mesurePerf ; tools/studio/mesure_perf_client.luau ; Sim.debutant.
- GameConfig.Upgrades.LizardSlots.Base 1000 -> 500 (PROVISOIRE). blender/dragon_depart_v1/ + tools/studio/install_dragon_depart_v1.luau.

## Essai en jeu des bases compactes — 2026-12-18
- `Layout.Local.QueueVortex` : la queue de la tornade descend presque verticalement au fond (ne traverse plus la cour).
- `HabitatsVol.Vol.EcartStationnaire` 4,5 -> 8 : dépôts côte à côte. Captures `CAPTURES/bases_compactes_2026-12-18/`.

## Bases compactes — 2026-12-18
- Économie (`GameConfig`) : MaxProductionSlots 8, SlotPriceGrowth 2, ProductionSlots.Max 6, Rebirth 4/2, ×(1+1·R),
  `RembourserEmplacementsRetires`. `tools/sim_emplacements.luau`.
- Sauvegardes : `ProfileSchema` v3 (`clampSlots`), contrôle à chaque chargement (`DataService`) ; `tests/migration_emplacements.spec.luau`.
- Vols groupés : `Logic/VolsGroupes`, `Logic/TrajectoireVol`, `Config/HabitatsVol` ; `ProductionService` (lots, attributs
  VolDebut/VolDuree/VolArrivee/OrbesHabitat/OrbesPortees/Waiting ; orbes en attente créditées sur DataService.Releasing).
- Habitats : `WorldBuilder.buildHabitat` (8 habitats variés, fermés tant que non débloqués), rempart crénelé, collecteur
  à cristal ; `Visuals.updateDragons` (repos autonome, décollage, courbes lissées, dépôt, atterrissage amorti).
- `CONCEPTS/bases_v4/` : 3 concepts × 2/4/6/8 habitats, vues aériennes, vues joueur, planche d'échelle.

## Interfaces V3, bases V3, premier dragon — 2026-12-17 (nuit)
- `UI/icones_v3/` (23 icônes, `_fabrique.py`, `_lisibilite.png`), `UI/cadres_v3/` (26 éléments, `decoupes.json`),
  `UI/maquettes_hud_v3/` (hud_pc, hud_mobile, menu_dragons_pc).
- `tools/rendu_ui.py` : taille HTML par `<meta name="taille">`, planche en grille, planche de lisibilité 24→128 px.
- `CONCEPTS/bases_v3/` : Sanctuaire enchanté, Forteresse draconique, Royaume céleste ; rendus Blender (JPEG), 9 plans
  légendés, planches, README avec 11 questions d'économie.
- `CONCEPTS/dragon_depart/` : Braise malicieuse (recommandée), Petit protecteur, Éclaireur des vents ; planche
  d'expressions ; 5 MP4 (repos, battement, décollage, plané en virage, atterrissage) ; `SENSATIONS_DE_VOL.md`.
- Index ChatGPT : nouveaux groupes (interfaces, icônes, cadres V3, bases, dragon de départ).

## Penpot et icônes V2 — 2026-12-17 (soir)
- Serveur MCP `penpot` ajouté (portée utilisateur) ; procédure de connexion dans `OUTILS_EXTERNES.md`.
- `ARCHIVES/icones_v1_2026-12-17/` + tag `icones-v1-sauvegarde`.
- `UI/` : kit de matériaux `icones_v2/source/_kit.svg`, 4 icônes d'essai (pièce, œuf, orbe, Rebirth), `jetons_v2.json`, `LIRE_MOI.md`.
- `tools/rendu_ui.py` (SVG/HTML → PNG, planche, puis index ChatGPT automatique) ; `index_ressources.py` couvre `UI/` et les archives.

## Environnement sans abonnement — 2026-12-17
- `OUTILS_DESIGN_ALTERNATIVES.md` (Penpot, Lunacy, SVG/HTML, Canva, Figma comparés) ; test `OUTILS_TEST/chaine_html_png/`.
- `SONS/` : `CHARTE_SONORE.md`, `SELECTION_V1.md`, `selection_v1.json`, `ecoute_selection_v1.html`, `payload_listen_page.json`.
  `SFXMINT_BIBLIOTHEQUE.md` marqué remplacé.
- `tools/index_ressources.py` → `POUR_CHATGPT/` (index avec liens bruts, 10 planches contact, 22 fiches sonores mesurées).

## Outils externes — 2026-12-17
- Figma : plugin officiel `figma@claude-plugins-official` v2.2.211 installé (portée utilisateur) ; authentification à faire.
- SFXMint : serveur MCP `sfxmint` ajouté (portée utilisateur), testé ; `SFXMINT_BIBLIOTHEQUE.md` (63 sons candidats CC0).
- Nouveau `OUTILS_EXTERNES.md` (rôles, connexions, limites gratuites, méthode) ; renvois dans `CLAUDE.md` et `AUDIO.md`.

## Corrections prioritaires du propriétaire — 2026-12-16/17 (nuit), place v242 — EN COURS, non validé
- **Force du personnage** : `Config/EntrainementForce`, `Logic/EntrainementForce` (+ test), `Services/ForceService`,
  `Controllers/ForceFx`. Une station devant chaque base (estrade, râtelier, monolithe runique), gratuite et illimitée,
  1 répétition / 0,8 s au plus (seau de jetons), progression sauvegardée (`profile.forceTraining`), niveaux achetés
  conservés ; animation procédurale R15/R6, barre runique, étincelles, onde, « +1 », grand effet de niveau, panneau
  PC / tactile / manette. Achat de la Force en pièces désactivé (`Strength.Entrainement = true`, PROVISOIRE).
  Sons originaux `blender/force/*.wav` (138017947823073, 121247814490694). `tools/sim_force.luau`, `ENTRAINEMENT_FORCE.md`.
- **Village compact** : `Layout` (bases parallèles x ±140, z −105 / 15, place (0, 0, −45), village 420 × 280, réserve
  du Colisée au nord), `WorldBuilder`, `WorldAmbience` ; biomes et `WildEntranceZ` inchangés. `VILLAGE_COMPACT.md`,
  `tools/plan_village.py`.
- **Carte** : `Config/Espace` (seuil de chute, plafonds, hauteur des murs), 30 murs invisibles (`Monde/Limites`),
  linteau de porte sans collision + piliers posés au sol, berges invisibles le long des falaises (`World/BergesBiomes`,
  `tools/berges_monde9.py`). Récupération automatique : `Logic/Recuperation` (+ test), `Services/RecuperationService`
  (dernier sol sûr, œuf conservé, jamais de raccourci, aucune sanction).
- **Vol en monture** (commit f92d494, intégré ici) : `Config/Vol`, `Logic/VolMonture` (+ test), `Controllers/VolFx`
  (Input Action System, caméra, chute contrôlée), `MountService` (intention `VolMonture`), `MoveCheck` 3D, `MountFx`
  (battements synchronisés, roulis, tangage).
- **Poursuites aériennes** : `EggService` (gardien qui décolle, vole avec évitement par rayons, se pose, capture en 3D),
  `Logic/GuardianChase` (règle R5), `GuardianFx` (ailes, lévitation des terrestres).
- Correctif après essai en jeu : la mesure de hauteur de la cible exclut désormais le personnage de la cible lui-même
  (le rayon touchait le corps d'un personnage de test et le gardien ne décollait jamais).

## Phase 3, grande livraison (lots 4 à 8 regroupés) — 2026-12-16 (nuit), place v232 — EN COURS
- Dragons v4 : `blender/scripts/dragon_especes_v4.py` (surcouche, v3 conservée) — pupilles, reflets, cornes cerclées,
  écailles des flancs, runes et braises des raretés hautes ; 10 lots envoyés et installés (`install_dragons_v4.luau`).
- `Animations.Profils` : cadence et préférences de gestes par famille (12) ; `ModelFactory` pose l'attribut `Famille` ;
  `CreatureAnim` applique la cadence et expose `gestes` ; `ComportementDragon.geste` accepte un profil.
- `GuardianFx` : contour lumineux (Highlight) à la couleur de chaque gardien.
- `tools/visite/comparaisons.py` (planches familles, raretés, avant/après, mutations, lézards) ;
  `blender/scripts/comparaison_mutations.py` ; vitrine en jeu ajoutée au plan de prises (`vitrine_*`).
- `PHASE3_PLAN_SUITE.md` corrigé : couverture des 12 familles (l'ancien tableau listait les 6 jeux d'animations).
- Préparations (agents, dossier `PREPARATION/`) : Rebirth et vortex, éclosions et panneaux, bases et passages
  secrets, arène. Rien n'est intégré au jeu.
- Animations des familles : 69 gestes (Wyverne 15, Hydre 15, Serpentin 13, Amphiptère 13, Raie 13) envoyés et
  branchés dans `Animations.luau` ; place v233.
- Préparation Rebirth terminée : `PREPARATION/REBIRTH_VORTEX/` (12 stades, story-board de la cinématique, « Calice
  draconique », calcul des coûts, simulation des bonus). Planches copiées dans le suivi visuel.

## Phase 3, lot 3 + observations ChatGPT — 2026-12-16 (nuit), place v230
- `OBSERVATIONS_DA_CHATGPT.md` : observations artistiques archivées (monde, bases, créatures, captures manquantes).
- `PHASE3_PLAN_SUITE.md` : état par famille et lots 4 à 8 ; préparation bases et monde (sans les commencer).
- `Shared/Logic/Inclinaison.luau` (+ test) : roulis dans les virages ; utilisé par `Visuals` (trajets) et `MountFx` (vol).
- `tools/synth_creature_sounds.py` → 5 sons originaux `dragon_*.wav`, envoyés ; `CreatureSons.luau` les joue avec
  les gestes (`CreatureAnim.oneShot`).
- `tools/visite/prises.luau` + `prise.py` : plan de 20 prises de vue cadrées automatiquement.

## Collaboration visuelle + phase 3, lot 2 — 2026-12-16 (soir)
- `tools/visite/classer.py` + `noter.py` : classement automatique des captures réelles (copie, vidéos compressées avec le
  son, planches de contact horodatées, séquences de 8 images, README par section, `INDEX_VISUEL.md`).
- `CAPTURES/VISITE_COMPLETE/` (17 sections) : 21 captures réelles des interfaces + liens vers les captures Studio
  antérieures ; parties 3D « à filmer » (Studio au premier plan refusé). `SUIVI_VISUEL/` créé (3 relevés).
- Phase 3, lot 2 : `blender/scripts/phase3_braisillon_lot2.py` (Caresse, Salut, Gratte, Flaire), envoyées en ressources
  privées ; `ComportementDragon.salue` (+ tests) ; `Visuals.relation` : salut au propriétaire et invite locale
  « Caresser » (F). Place privée v228.

## Phase 3 — famille prototype « Quadrupède » (Braisillon), premier lot — 2026-12-16
- `blender/scripts/phase3_braisillon.py` : 11 animations ajoutées au squelette existant (Marche, Course, Collecte,
  Dépôt, Regard, Étirement, Secoue, Toilettage, Sommeil, Content, Bâillement) ; copie `blender/dragons_v3/prototype/`
  (le .blend validé reste intact). Envoyées comme ressources Animation privées du compte (ids dans Animations.luau).
- `Shared/Logic/ComportementDragon` (+ test Lune) : gestes de vie pondérés, délais 7-16 s, sommeil la nuit pour 35 %
  des dragons posés (valeurs PROVISOIRES).
- `Visuals` : collecte de l'orbe au vortex et dépôt à l'arrivée (gestes mêlés au vol, poids 0,65), vie au perchoir.
  Corrige un défaut ancien : une boucle demandée pendant la pause de distance n'était jamais relancée.
- `CreatureAnim.oneShot` : poids facultatif ; `CreatureAnim.dispo`.
- Place privée v223. `export_anims.py` : « Sommeil » joué en boucle.

## Validation conditionnelle CQ V3 — dernière passe groupée — 2026-12-16
- `Hud.remplir` : un grand menu est retiré de l'écran tout de suite puis détruit par paquets de 400 éléments par
  image (cause du pic de 781 ms au changement de filtre de l'Antre à 2 000 dragons).
- `Ecrans/Dragons` : un seul rappel après la recherche (avant : un écouteur « Visible » par case, 2 000 à 2 000 dragons).
- `Cartes.vue` : option `entier` (portrait entier centré) ; `Ecrans/Montures` l'utilise (avant : la tête seule).
- Studio resynchronisé avec Git (13 scripts différaient, 0 après correction, sommes de contrôle sur 130 scripts).
- `GameConfig.Interface.EcransRoyaume` : TOUS les menus passent au thème Royaume (avant : Antre et Forge seulement ;
  les autres gardaient des icônes vides). Matières PROVISOIRES : autel (Fusion, Fioles, Rebirth, Mutations), antre
  (Montures, Selles, Compagnons), marché (Sac, Lézards, Roll).
- `Hud.eclaircir` : sur une matière sombre, le texte posé sur le fond passe en clair avec contour (« Choisir un
  compagnon », « Sur qui l'utiliser ? » étaient illisibles).
- `Kit.son` : un modèle chargé par son, copié à chaque lecture. Démarrage mesuré 0,33 s → 0,02-0,07 s.
- Testé en jeu (place v220, Studio au premier plan) : voir TESTS.md.

## CQ V3 interfaces — 2026-12-15 (fin de soirée), place privée v213
- `InterfaceV2` : 14 rubans en 930 × 144 (nouvelles tranches), icônes `course` et `lezardRapide`.
- `Royaume.ruban` : proportions et taille minimale ; `Fenetre` : titre centré si un seul onglet ; `Cartes` : textes
  plus grands sur PC ; `Kit` : icônes de vitesse distinctes.
- `Notifs` et `Tutoriel` : parchemin Royaume (liseré, pastille, dégradé).
- `Ecrans/Ameliorations` : effets d'achat (étincelles, ancienne/nouvelle valeur, « +n niveau »), sans effet si
  « Réduire les animations ».
- `Ecrans/Dragons` : fiche sur 2 lignes ; grille : 3 cartes par image, une passe par image, cache des cartes visibles,
  destructions étalées. `Ecrans/Montures` : image de secours sous l'aperçu 3D.
- `GameConfig.Economie`, `Logic/EconomieVariante` (+ test `economievariante`), `Shared/EconomieActive` ;
  `UpgradeService` et `Donnees` calculent le prix via la variante active (F4 : inchangé).
- `tools/analyse_cq_eco.luau` : la configuration C lit `GameConfig.Economie.Variantes.C`.
- `StudioTestHook` : commande `remplirDragons` (profil d'essai seulement, 5 000 au plus).

## CQ intégration V2 — 2026-12-15 (soir), place privée v202
- `InterfaceV2.luau` (nouveau) : 115 ressources originales des maquettes ; Kit/Royaume les utilisent (relief, cadre de
  pierre, ruban, plaque, cadres de rareté) ; images placées sous le texte (ZIndex -1).
- `Ecrans/Dragons` : grille à la demande (6 cartes par image), compteurs dragons/espèces/favoris, compteur « posés ».
- `BaseService` + `Notifs` : genre « Equip » (« n équipés, n retirés »), affiché même menu ouvert.
- `Ecrans/Ameliorations` : conseil reformulé (Vitesse du joueur) ; sons enclume/refus.
- `Kit.son` + `tools/synth_ui_sounds.py` : 6 sons d'interface originaux (groupe « Effets », 8/s au plus) ; clic,
  ouverture et fermeture des fenêtres, équipement.
- `StudioTestHook` : commande `limiterDragons` (mesures, clé d'essai seulement).

## Intégration phase 2 — corrections après le test dans Studio (2026-12-15)
- `Royaume.ruban` : gemme et titre dans un conteneur à part (le titre des fenêtres sortait de l'écran).
- `Hud` : liseré des plaques parchemin posé par-dessus la plaque (jour/nuit vide) ; pastille de monture à gauche de
  l'écusson ; colonne gauche sous l'alerte des lézards ; message de transport reformulé.
- `Cartes` : variable renommée ; `tests/progression_sim.luau` reformaté (check de nouveau vert).
- Place privée synchronisée et enregistrée (v188 puis v193).

## Intégration phase 2 « Royaume draconique » — 2026-12-15 (dépôt seulement, non testé en jeu)
- `UI/Royaume.luau` (nouveau) : palette, habillage par matière, ruban, plaque, écusson, 12 cadres de rareté, ornements.
- `Kit` : boutons en relief, thème capturé au clic (`Kit.portee`) ; `Fenetre` : option `matiere`, dialogues habillés.
- `Hud` : Accueil/Sauvage verrouillés pendant le transport, état de la monture, difficulté de l'œuf
  (`RisqueOeuf.Change`), objectif rétractable, HUD allégé.
- `Logic/MeilleursDragons.luau` + `tests/meilleursdragons.spec.luau` ; remote `EquipBest` (BaseService, Guard.on).
- `Ecrans/Dragons` : Équiper les meilleurs, filtre Favoris, tri mutation, recherche étendue, Détails sur téléphone.
- `Ecrans/Ameliorations` : ×10, confirmation du coût total ; `Donnees.achats` : « Max » s'arrête si l'argent manque.
- `Cartes` : cadres Royaume, liseré des mutations Galactique/Astral/Spectral ; `Apercu` : respiration.
- `GameConfig.UI` PROVISOIRE.
- Simulateur : mesures `sansRbMax`, `sansRbMax12`, `sigMax`, `sigTotal`, `sigCount` ; option `m8` (étoiles de maîtrise
  par activités variées) ; configuration `P2_K_C_etoiles_variees` ; `tools/prix_proposes.luau`.

## Maquettes V2 « Royaume draconique » + économie — 2026-12-15 (aucune intégration)
- `tools/maquettes_v2/` : icones.js (36 icônes + 12 emblèmes), ornements.js (coins, bannière, cimiers de rareté),
  structures.js (5 concepts de structures), v2.css, v2.js (8 écrans), rendre.mjs (rendu sans fenêtre + contrôles).
- Simulateur : option `incubPauseOffline` (inactive par défaut) ; configurations P2_H, P2_I (gains hors ligne
  plafonnés) et P2_J (incubation suspendue hors ligne) ; `campagne_phase2b.sh` accepte `PROFILS` et `SEULES`.
- `agrege_phase2b.py` : colonnes « 12 biomes » (≥ 11 Renaissances) et « 1re étoile » (≥ 12) au lieu de « stade 12 ».
- `COMPARAISON_CAMPAGNE2.md` corrigé (il n'y avait pas de défaut du simulateur).

## Correctif — 2026-12-15 (accord de l'utilisateur)
- `AdminService` : `MessagingService:SubscribeAsync` lancé dans un `task.spawn` ; il bloquait le démarrage du serveur
  hors place publiée (restauration d'un .rbxl local). DANS LE DÉPÔT ; à reporter dans la place privée (Studio fermé
  pendant la campagne de simulations).

## Préparation phase 2 (validation conditionnelle) — 2026-12-14
- `ProgressionInfo` : champ `Seuils` et `seuilAccessible` ; `biomeMax` / `vitesseRequise` suivent la règle de
  l'indicateur de risque (avant : 0,9 × gardien dans le menu, 1,0 × gardien dans l'indicateur). Textes du menu
  Améliorer et de `RisqueOeuf` mis à jour. Test de cohérence ajouté (`progressioninfo.spec`).
- `StudioTestHook` : commande `phase2` (nuit avec œuf, capture à pied, monture).
- Simulateur : options `strengthSoft`, `dragonGrowth`, `levelProg`, `rbBonus`, `m7.anySize` (inactives par défaut) ;
  configurations V1–V7 (`tools/analyse_cq_eco.luau`), `tools/campagne_phase2.sh`, `tools/agrege_phase2.py`.
- Maquettes : `tools/maquettes_p2/` (3 directions, rendu sans fenêtre + contrôle automatique des textes coupés).
- Aucune valeur de jeu modifiée ; aucun prix fixé.

## Refonte V2, contrôle qualité final phase 1 — 2026-12-14
- Poursuite : `Guardian.OutsideRule = "porte"` (×1,2), seuils `RiskThresholds` ; indicateur avant le vol
  (`Controllers/RisqueOeuf`, `ProgressionInfo.risque`) ; filet de mobilité (`Controllers/Mobilite`, attribut `EtourdiFin`).
- Assistance : ordre de proposition `Assistance.Ordre` ; pas d'amélioration conseillée si elle bloque l'adoption ;
  pas d'« À toi de jouer » avec un lézard en attente ; invite « Poser » toujours présente ; ni bulle ni flèche sur un
  menu ouvert ; notifications des menus en haut au centre, une à la fois, annonces différées.
- Économie : `Economy.orbValue` sans arrondi, reste de vente reporté (`HarvestService.sellRaw`) ; `Shared/Logic/Transport`
  + pastille « Lézards débordés » (`Hud`).
- Outils : simulateur M7 (`m7`), `tools/agrege_m7.py`, `tools/mesure_sauvegarde.luau`. Tests : `transport.spec`, ajouts
  `progressioninfo`, `assistance`, `economy`.

## Refonte V2, contrôle qualité phase 1 — 2026-12-14
- Assistance : silence sur une monture ; conseil ignoré retiré après 60 s puis de retour après 2 / 10 / 30 min ;
  bulle agrandie sur téléphone (`Assistance.bubbleScale`) ; grimoire avec toutes les pages (« à découvrir ») ;
  27 textes raccourcis (`AideTextes`).
- Monde : la roche du décor « Lave » est décalée vers l'extérieur du chemin (`WorldBuilder`).
- Studio seulement : commandes `campagne` et `securite` (`StudioTestHook`), `testReset` / `testGuardianPart` (`EggService`).
- Outils : `tools/eco_tableaux.luau`, `tools/analyse_cq_eco.luau`, `tools/agreger_eco.py` ; options d'essai du
  simulateur (`biomeGate`, `stars`, `costAfter`). Test nouveau : `tests/securite_reseau.spec.luau`.

## Refonte V2, phase 1 — 2026-12-14
- Sauvegarde versionnée schéma 2 (`ProfileSchema`, migration sans perte, lecture seule des versions futures) ;
  structures futures vides (bonus à 0 %) ; `MoveCheck` / `MoveWatchService` (signalements sans sanction) ; œuf
  rapporté trop vite refusé (`EggService`).
- Assistance contextuelle : `Shared/Logic/Assistance`, `AssistanceService` (remplace `TutorialService`, supprimé),
  bulle « Conseil » (`UI/Tutoriel`, `UI/AideTextes`), Réglages → Aide (niveaux, chemin, grimoire), remote
  `Assistance`. « Content de te revoir » remplacé par une notification, seulement s'il y a des gains.
- Poursuite : `GuardianChase.outsideSpeed` + `GameConfig.Guardian.OutsideRule` (défaut "actuelle", inchangé),
  essai dans Studio par `workspace.RegleGardien`.
- Simulateur unifié (`progression_sim` : `unified`, `chaseRule`, relevés, stagnations, objectifs) ;
  `tools/analyse_phase1.luau`, `tools/prix_phase1.luau` ; commandes Studio `schema`, `assist`.
- Tests : `profileschema.spec`, `movecheck.spec`, `assistance.spec`, variantes dans `guardianchase.spec`.
- `CAPTURES/refonte_v2_phase1/` : rapport, poursuite, sauvegarde, assistance, simulations (CSV + synthèses).


## CQ V10 final — 2026-12-13
- `Tutorial.luau` : `Tutorial.sansOeuf` (retour à « vole un œuf » si plus aucun œuf à l'étape « pose l'œuf ») ; faits
  `eggsHeld` et `eggExposed` ; l'étape « mets-le à l'abri » attend que l'œuf porté soit à l'abri.
- `TutorialService.luau` : étapes de position (base, zone sauvage) suivies aussi en pause ; `facts(p, player)` ;
  `sansOeuf` au chargement. Tests Lune ajoutés (`tests/tutorial.spec.luau`).
- `Monde9.luau` : règle `hidesSpot` (grands décors devant un nid ou un gardien non posés, attribut `DecorRetire`).
- `GuardianFx.luau` : le bandeau du gardien attend la fermeture d'une fenêtre ouverte.
- Simulateur : modèle v10 (poursuite calculée, portée de capture réelle) ; `tools/analyse_f4_final.luau`.
- `CAPTURES/cq_v10_final/` : vues, vidéos, gardiens, tutoriel, animations, perf, audio, mesures, rapport final.

## CQ V10, lot 2 — 2026-12-13
- `CQ_V10_LOT2_INSTRUCTIONS.md` ; dossier `CAPTURES/cq_v10_lot2/` (rapport, défauts restants, mesures CSV, graphiques,
  comparaisons, sons).
- Blender : graines stables `zlib.crc32` (`biomes9.py`, `gardiens5.py`) ; `cq10.post` (retouches après la structure
  emblématique) ; `fix6` orgues basaltiques et roches en strates ; `fix9` palais ×1,3 + 4 flèches ; sols 6 et 8 éclaircis ;
  Céleste : cailloux et bordures pâles ; marais : eau jusqu'à 37 studs, teinte 3f8a74, 40 nénuphars ; lave à −0,05 ;
  `monde9.py --plat` applique les creux.
- Monde9 : eau 0,22 / reflet 0,18 ; cristaux en verre ×0,72, reflet 0,08. Modèles 4-9 re-téléversés (`Monde9Assets`).
- Simulateur : option `noTrain` ; `tools/analyse_f4_lot2.luau` ; `tools/doc_word.py` (lot 1).

## CQ V10, lot 1 — 2026-12-13
- `CQ_V10_INSTRUCTIONS.md`, DECISIONS (section CQ V10).
- Tutoriel : `Tutorial.guaranteedRoll` / `pickCommon`, `RollService` (Commun garanti au premier Roll, champ de profil
  `tutoRollGaranti`), `UI/Tutoriel` (`rangerSol`, nouveaux textes, barre de progression vers le prix d'adoption).
- Blender : nouveau `blender/scripts/monde9/cq10.py` (sols `SolChemin1-9`, relief creusé eau/lave, palais ×1,3) ;
  `cq8.py`, `biomes9.py`, `props9.py`, `emble9.py`, `export_monde9.py` (verre « VerreVC », nuages, arches, couleurs).
- Monde9 : relèvement V9 de l'eau et de la lave retiré (le relief est creusé à la place) ; classe « verre »
  (PROVISOIRE). Modèles des 9 biomes re-téléversés (`Monde9Assets`, anciens ids en commentaire ; anciens dossiers
  dans `ServerStorage.ArchivesMonde9`, suffixe `_avantCQ10`) ; RenderFidelity Precise sur passerelles et sols.
- Ambiance : gains égalisés à −21 LUFS. `tools/extraits_audio.py` → `CAPTURES/cq_v10/audio/`.
- Simulation : `progression_sim` (dépenses suivies), `tools/decisions_f4_v10.luau` (100 graines, 4 profils).

## CQ V9 : vérifications Studio, sons, corrections — 2026-12-13
- `CQ_V9_INSTRUCTIONS.md`, `CQ_V9_RAPPORT.md` (preuves et statuts), DECISIONS.
- Cristaux des biomes 7-8 en verre coloré (Monde9 `style`).
- Ambiances sonores : `tools/sons_biomes.py` (synthèse originale), `Controllers/Ambiance.luau` (fondus 60 studs,
  groupes « Ambiance » et « Effets »), page Réglages → Son, volumes enregistrés (`BaseService` : volAmbiance,
  volEffets) ; effets des gardiens, fusions et éclosions dans le groupe « Effets ».
- Monde9 : eau du marais +2,3 et rivière de lave +2,0 (étaient sous le relief) ; fissures 0,45 ; faisceau du palais
  0,65 ; colonnes à moins de 16 studs d'un nid ou du gardien non posées ; blocs prototypes « Cristal » archivés
  (`ServerStorage.ArchivesDecor`).
- Monde9Fx : aurore effacée hors du biome 5, voile 0,80-0,88 dedans.
- Test « biome 8 » sur la médiane de 8 graines + contrôle de la pire graine (seuil 8 inchangé).
- `tools/decisions_f4_v9.luau` + option `biomeRule = "reel"` du simulateur (mesure seulement).
- Générateur `monde9_to_luau.py` : classes écrites en texte (erreur de types du biome 4) ; 3 avertissements
  d'analyse corrigés (WorldBuilder, GraphicsProfile, GuardianFx).

## CQ V8 : corrections des biomes 4-6, biomes 7-9 construits — 2026-12-13
- `CQ_V8_INSTRUCTIONS.md` (consigne), DECISIONS.
- Nouveau module Blender `blender/scripts/monde9/cq8.py` (appelé par `biomes9.dress` pour les biomes 4 à 9).
- **2026-12-16 (nuit) — Lézards v8 installés** (place v237) : 60 modèles retravaillés (yeux expressifs, pupilles,
  collerette, +18 % de triangles), 15 textures, 24 gestes d'humeur dans `Config/Animations.luau` ; tailles
  `Config/Lezards.luau` régénérées ; ancien installateur conservé (`install_lezards_v7.luau`).
- **Marais (4)** : vraies nappes d'eau marécageuse (2 maillages, rive organique, îlots de vase ; verre semi-transparent
  dans Roblox, sol de jeu inchangé à 0 : eau à la cheville, purement visuelle) ; cause de l'aspect « prairie » trouvée :
  les anciennes mares étaient exportées en NÉON vert opaque. Racines géantes en arches, palétuviers sur échasses avec
  mousse pendante, roselières et massettes, nénuphars fleuris, champignons lumineux de tailles variées (petits, moyens,
  géants), sol de vase. Passerelle refaite : tronçons décalés et légèrement tournés, planches claires de largeurs et
  teintes variées, planches de réparation et manquantes, longerons, pieux, lanternes, mousse, pierres de gué.
  Îlots de vase et racines basses autour des nids ; racines géantes, mousse et champignon géant autour du repaire.
- **Glace (5)** : aurore refaite en 4 voiles de bandes étroites séparées (plus de surface plate), animés côté client ;
  aiguilles de givre en éventail, vagues gelées, corniches à stalactites sur les pentes, congères, pics enneigés
  lointains, seconde cascade gelée, creux de neige et cristaux autour des nids, stalactites et aiguilles au repaire.
- **Volcan (6)** : débris rouges flottants = 20 braises figées en l'air (« Braises », bloc de 346 × 50 × 226) :
  supprimées, remplacées par des cendres en particules (client). Lave exportée en NÉON (elle sortait en plastique
  orange : émission liée à une texture non reconnue) ; cascade de lave sans écume blanche ; rivières de lave sinueuses
  avec croûte, lacs de lave ; fissures incandescentes ramifiées ; obsidienne ; fumerolles ; rocs veinés de lave ;
  nids dans des couronnes de basalte et d'obsidienne ; flèches d'obsidienne et coulées autour du repaire.
- **Électrique (7)** : cristaux conducteurs cerclés de cuivre, arcs entre conducteurs, orgues de magnétite, roches
  flottantes (≥ 34 studs au-dessus du sol jouable), porte Tesla monumentale (2 tours de 62 studs, roche suspendue),
  socles de cuivre aux nids ; éclairs du ciel séparés des arcs (apparitions brèves seulement).
- **Cristal (8)** : géodes d'améthyste, prismes hexagonaux (formes plates, pas les aiguilles de la glace), éclats au
  sol, 2 arches cristallines au-dessus du chemin (≥ 34 studs), bassins-miroirs, grottes-géodes illuminées dans les
  parois, nids dans des coupes de géode.
- **Céleste (9)** : ruines blanches et dorées, allée de colonnes monumentales, îles flottantes à cascades de plus en
  plus hautes vers le palais, bancs de nuages, porte solaire (anneau d'or à 46-74 studs), socles de marbre aux nids.
- Sol propre à chaque biome (`GROUND_VAR`) : vase, neige bleutée, cendres, sable magnétique, violet, or pâle.
- Export : classe « lave » → Néon (`export_monde9.py`) ; `archi9.waterfall2(lava=True)`.
- Aperçus Blender : `monde9.py --plat` (relief du jeu), vues `aerienN` et `joueurN`.
- **Client `Controllers/Monde9Fx` (nouveau)** : brume légère par biome (Atmosphere fondue aux frontières, aucune pièce),
  un seul émetteur de particules qui suit la caméra (spores, flocons, cendres montantes, étincelles, éclats,
  poussière dorée ; taux × profil graphique), aurore animée, arcs qui palpitent, éclairs occasionnels (0,12 s toutes
  les 5 à 11 s, sans flash d'écran ni lumière). Réglages > Effets visuels : « Légers » = sans éclair, particules
  ÷ 2 ; « Aucun » = tout figé, aucune particule.
- **Tutoriel** : bulle plus étroite (26 / 24 rem dépliée au lieu de 29), repliée après 5 s au lieu de 8, jamais au
  centre de l'écran au doigt ; pendant une poursuite (œuf porté), aucune flèche sauf celle qui ramène l'œuf.
- Modèles téléversés (Open Cloud, gratuit) : biomes 4-9 ; versions V7 des biomes 4-6 archivées
  (`ServerStorage.ArchivesMonde9.Biome0X_V7`). `GameConfig.Monde9.Biomes = {1..9}`. Place privée version 132.


## CQ V7 (suite) — 2026-12-13
- Mesures FPS avec Studio affiché ; captures des biomes 4-6 (`CAPTURES/cq_v7/`).
- Correctif : aurore du biome 5 translucide (0,7) au lieu d'une plaque Neon opaque. Place privée version 131.

## Phase 9, CQ V7 : optimisation du décor, biomes 4-6 intégrés (essai) — 2026-12-13
- `CQ_V7_INSTRUCTIONS.md` (consigne V7) ; DECISIONS, PLAN.
- Export (`export_monde9.py`) : relief à grille de 6 (12 040 triangles par biome au lieu de 27 300) ; version allégée
  « L_… » (Decimate, ~30 %) de chaque modèle répété de 120 triangles ou plus.
- `monde9_to_luau.py` : colonne « lod » (1 complet, 2 allégé, 3 petit répété, 4 structure unique ; relief sans niveau).
- `World/Monde9` : étiquette `M9Lod` + attribut, pas d'ombre pour les versions allégées ; correctif de type ligne 122.
- `Controllers/Monde9Lod` (nouveau, client) : affiche complet / allégé / rien selon la distance horizontale à la
  caméra (400 pièces par image) ; distances `decorNear/decorFar/smallFar/uniqueFar` dans `GraphicsProfile`
  (PROVISOIRES) ; `Workspace.LodTest = "off"` (Studio) rétablit tout en complet pour les mesures.
- Biomes 1-6 réexportés et téléversés (Open Cloud, gratuit) ; MeshParts en CollisionFidelity Box ; anciens dossiers
  archivés (`ServerStorage.ArchivesMonde9`). `GameConfig.Monde9.Biomes = {1..6}` (4-6 en essai). Place version 130.

## Phase 9, CQ V6 : carte des biomes 1-3 en jeu, essais réels de F4 — 2026-12-13
- Biomes 1-3 des maquettes V2 intégrés (place privée, version 127) : `export_monde9.py` exporte aussi un FBX unique
  par biome ; `miroir_fbx_roblox.py` (nouveau) corrige l'import Roblox (axe X inversé, sol du relief retourné) ;
  `monde9_to_luau.py` au format compact ; `World/Monde9` lit `ServerStorage.Monde9Meshes`, efface le Terrain de
  l'ancien décor du biome et masque les anciens titres de porte. `GameConfig.Monde9.Biomes = {1, 2, 3}` (PROVISOIRE).
- Correctif `GuardianFx` : vitesse des gardiens lissée côté client (la respiration était recréée ~28 fois/s au retour
  au nid ; mode qui alternait Retour/Sommeil à chaque image).
- Essais réels de F4 (vitesses, tailles d'œufs, déconnexion, sons, zone de capture) et mesures FPS : TESTS.md.

## Phase 9, CQ V6 : vérification de F4, analyse économique, préparation de la carte — 2026-12-13
- `CQ_V6_INSTRUCTIONS.md` ; DECISIONS, PLAN (ordre des 10 lots).
- Test de progression : seuil d'origine « biome 8 » RÉTABLI (abaissé à 7 au lot précédent sans justification
  suffisante) ; il échoue sous F4 (biome 7), écart documenté dans `ECONOMIE_F4_ANALYSE.md`.
- Simulateur économique : jalon `acces_b` (accès réel) et journal facultatif (`opts.trace`).
- `tools/equilibrage_F4_profils.py` corrigé : arrondi classique, niveau de départ par profil, totaux vérifiés et
  affichés, chemin le moins cher (vitesse et force libres). Ancien rapport conservé (`_v1`).
- `tools/analyse_economie_f4.luau` (revenus, Renaissances, hors ligne, périodes creuses) ; `ECONOMIE_F4_ANALYSE.md`.
- Carte : `blender/scripts/monde9/export_monde9.py` exporte les biomes des maquettes V2 (biomes 1-3 faits :
  modèles répétés exportés une fois, relief aplati dans la zone jouable, repaires sans gardien figé, lumières) ;
  `tools/monde9_to_luau.py` -> `World/Monde9Data` ; chargeur `World/Monde9` (visuel seulement, désactivé tant que
  `GameConfig.Monde9.Biomes` est vide et que les maillages ne sont pas téléversés).

## Phase 9, CQ V5 lot A : équilibrage F4 expérimental — 2026-12-13
- `GameConfig.Balance` : profils « Ancien » (retour arrière exact) et « F4 » (actif) ; gardiens +1,5/biome,
  ralentissement minimal 0/4/8/13/18 % par taille, réduit par la force jusqu'à la moitié au plus.
- `Economy.carryFloor`, `carrySpeedFactorF`, `guardianSpeed` ; `EggService` (portage, vitesse des gardiens) et
  panneau Admin lisent le profil actif. Test `balancef4.spec` (dont l'identité exacte de l'ancien réglage).
- Simulateur économique aligné sur le profil actif ; `tools/compare_f4_progression.luau` (temps Ancien / F4) ;
  `tools/equilibrage_F4_profils.py` (profils, force et vitesse séparées, coûts).
- `CQ_V5_INSTRUCTIONS.md` : instructions du contrôle qualité V5 enregistrées.

## Phase 9, CQ V4 : entraînement de vol, explorateurs, profils graphiques — 2026-12-12 (nuit)
- `Shared/Logic/SpeedBonus.luau` (nouveau, test `speedbonus.spec`) : paliers d'entraînement, prix, séance interruptible,
  bonus des explorateurs plafonné (moitié avec un œuf), emplacements, niveaux, rôle exclusif.
- `GameConfig.Training` et `GameConfig.Explorers` (PROVISOIRES) ; `Layout.TrainingStation` (village, 80, 0, −120).
- `TrainingService` (nouveau) : station construite au village, invite d'action, séance payée en pièces, cavalier ancré,
  montée et descente progressives, progression enregistrée en continu, un cavalier à la fois.
- `TrainingFx` (nouveau, client) : dragon de la station posé / décollage / vol sur place / descente / atterrissage,
  battements accélérés avec la séance, vent et anneaux d'air progressifs, pose assise, panneau de progression.
- `ExplorerFx` (nouveau, client) : explorateurs sur les côtés du joueur, sans collision, effacés près de la caméra.
- `LizardService` : remotes `SetLizardRole`, `BuyExplorerSlot`, `UpgradeExplorer` ; un explorateur ne récolte jamais.
- `Session` : vitesse = base + améliorations + entraînement, puis × (1 + bonus des explorateurs).
- Écran des lézards : rangée « Explorateurs », boutons « Explorer avec moi », « Retour à la récolte », « Niveau ».
- `GraphicsProfile` réécrit : Faible / Moyen / Élevé / Ultra, choix automatique selon l'appareil puis selon les FPS
  mesurés ; réglage « Qualité graphique » ; `VortexFx`, `DecorLod`, `GuardianFx` lisent le profil.
- `tools/equilibrage_F.py` (nouveau) : 6 variantes de la proposition F simulées.

## Phase 9, lot 3 : validation provisoire V5.1 — taille, optimisation, équilibrage — 2026-12-12 (nuit)
- G6 / G8 V5.2 : écailles d'obsidienne et de géode en rangées, petites, enfoncées et plus claires (plus de blocs sombres).
- `GameConfig.Guardian.VisualScaleByBiome` (PROVISOIRE) : taille visuelle uniforme 1,3 → 1,9 selon le biome ; zone de capture inchangée.
- `GuardianFx` : reconstruction à chaque changement de `EchelleGardiens` ; pattes posées sur le vrai sol (la boîte serveur
  repose sur le nid) ; au repos, dégagement de la queue face aux parois. Admin : taille du biome affichée.
- `VortexFx` : niveaux de détail des anneaux de volume. `DecorLod` (nouveau) : lumières et particules du décor selon la distance.
- `install_gardiens5.luau` : version par gardien (`v`), archivage par version, gardiens à jour ignorés.
- `tools/equilibrage_complet.py` (nouveau) : 7 propositions d'équilibrage simulées.

## Phase 9, lot 3 : CQ gardiens V3 — gardiens V5.1 — 2026-12-12 (fin de soirée)
- `gardiens5.py` V5.1 : plaques de coude/genou rectangulaires retirées, plaques biseautées (0,5), obsidienne (G6) et
  roche (G8) affinées, cœur et gemmes de G5 plus saturés, cœur d'Omega réduit.
- `GuardianFx.luau` : lueurs Neon claires resaturées (plus de taches blanches) ; bruitages originaux synthétisés
  (`tools/synth_guardian_sounds.py`) : rugissement, respiration au sommeil, battement d'ailes, claquement, pas.
- `install_gardiens5.luau` : identifiants V5.1, archivage automatique de la version précédente (`ArchivesGardiens.V5`).
- Preuves : `REFERENCES/captures_phase9/gardiens_v51_studio/` (48 vues, planche, avant/après V4, essais de taille),
  vidéos `REFERENCES/captures_phase9/videos/` (Omega 8 animations, G2-G3, poursuite 3 voleurs, vraie capture).

## Phase 9, lot 3 suite : gardiens V4 (tête et gueule articulées) — 2026-12-12 (soir)
- `export_gardiens.py` : FBX sans couleurs de sommets (correction des modèles trop sombres), pièces `Tete` et
  `Machoire` séparées, matériaux conservés à la fusion (yeux lumineux), lueurs nommées par pièce.
- `install_gardiens.luau` : identifiants V4, charnières de tête et de mâchoire.
- `GuardianPose.luau` : champs `head`, `headYaw`, `jaw` pour les 8 modes (tests Lune étendus).
- `GuardianFx.luau` : tête articulée sur le corps, mâchoire sur la tête, lueurs qui suivent leur pièce.
- Valeurs PROVISOIRES validées par l'utilisateur à vérifier en jeu : poids des œufs +8 %/biome, gardiens +1,8 stud/s/biome.

## Phase 9, intégration lot 3 (gardiens, éclairage) — 2026-12-12
- `blender/scripts/monde9/export_gardiens.py` (nouveau) : export des 12 gardiens V2 (Corps, AileG/AileD, Lueur_<hex>),
  texture de couleur cuite 1024 px, FBX à l'échelle 0,25 (au-delà de 2048 unités, Roblox réduit une pièce seule).
- `tools/studio/install_gardiens.luau` (nouveau) : `ReplicatedStorage.Assets.Gardiens` (pivot au sol, charnières).
- `Shared/Logic/GuardianPose.luau` (nouveau, testé) : modes et poses ; `GuardianPose.demo` pour l'Admin.
- `Controllers/GuardianFx.luau` : modèle exclusif prioritaire, ailes articulées, pose lissée ; ancien modèle en repli.
- `Config/Guardians.luau` : champ `exclusive` ; `EggService` : attribut `Capture` (heure serveur) à chaque capture.
- `AdminService` : `spawn.gardien` (hitbox de démonstration sans poursuite, 3 au plus, 90 s) ; `AdminRules` : retrait
  de `planned`.
- `Shared/Logic/BiomeLight.luau` + `Controllers/BiomeLightFx.luau` (nouveaux) : exposition par biome, fondu de 120 studs
  aux frontières ; `WorldBuilder` : palettes des biomes 2, 4, 10, 11 éclaircies.
- `blender/ASSET_IDS.md` : identifiants des 24 fichiers (modèles et textures).

## Phase 9, intégration lots 1-2 (Ultimate Admin) — 2026-12-12
- `AdminService`, `AdminRules`, `AdminPanel` (nouveaux), DayNight.forced, Hud (horloge figée, mode tournage),
  DataService.isTrialKey, Session (vitesse de test), EggService (immunité de test), LeaderboardService (exclusion).
- Commandes prévues signalées par lot ; `refresh` après toute modification d'un profil ; rail téléphone 54 px.


## Phase 9 V2 : refonte des maquettes après contrôle qualité — 2026-12-12 (EN ATTENTE DE VALIDATION)
- `blender/scripts/monde9/archi9.py` (nouveau) : architecture (maisons à colombages, tours, ponts, cascades à écume et
  brume, rivières, ruines, falaises en dalles, arbres détaillés, lanternes).
- `emble9.py` (nouveau) : 12 structures emblématiques et 12 seuils de transition propres à l'élément ; dos sombre des
  panneaux de nom (le dos lumineux apparaissait comme un rectangle vert dans le ciel).
- `gardiens9.py` (nouveau) : 12 gardiens exclusifs (repos, rugissement, sommeil), 12 nids, créatures et œufs de Noël.
- `biomes9.py` : terrain élargi, strates, cascades dans des gorges, lumières d'appoint, nids propres.
- `village9.py` : village fantastique, entrée monumentale, 3 concepts d'entraînement sur place, 12 stades de Rebirth
  (`STG`, `rebirth_v2`), cinématique de la Chute Céleste (5 plans), Noël des bases selon le Rebirth et des biomes.
- `monde9.py` : vues gardienN, nids12, chute_story, noel_creatures, entrainementA/B/C, lod (mesure des triangles,
  `budgets_mesures.json`) ; scène des explorateurs refaite ; diagnostic `DIAG_ZONE` (objet visible dans une zone de l'image).
- `tools/maquettes_admin/` : `mobile.js` + `mobile.css` (vraie interface tactile, 10 écrans), `pc_v2.js` (raccourcis
  et favoris, spawn des gardiens avec aperçu 3D), lisibilité de `admin.css`, format `mob` dans `rendre_admin.mjs`.
- `tools/maquettes/ecrans_v2.js` : écrans des lézards explorateurs (onglet, HUD).
- `tools/simulation_vitesse_v2.py`, `tools/comparaisons_phase9_v2.py`, `tools/planches_phase9_v2.py` (nouveaux).
- Documentation : WORLD_DESIGN, BASE_DESIGN, ADMIN_CONTROL, CHRISTMAS_UPDATE, LIZARD_PROGRESSION, OPTIMIZATION, DECISIONS.
- Aucun fichier de `src/` modifié ; place privée inchangée ; rien n'est publié.

## Phase 9 : maquettes de la carte et de l'Ultimate Admin Control — 2026-12-12 (EN ATTENTE DE VALIDATION)
- `blender/scripts/monde9/` : bibliothèque de rendu (matériaux à couleurs par face, dispersion par nœuds géométriques, ciel
  stylisé, brume colorée), décors à facettes, relief et habillage des 12 biomes, village, bases (décor par palier de Rebirth,
  vortex de `VortexStages`), piste d'entraînement, zones d'événements, Chute Céleste, décor de Noël.
- `tools/maquettes_admin/` : 20 écrans de l'Admin Panel (PC) et 7 (téléphone), données fictives, portraits réels.
- `tools/planches_phase9.py` : 15 planches annotées. Documentation : WORLD_DESIGN.md, ADMIN_CONTROL.md.
- Aucun fichier de `src/` modifié ; place privée inchangée (version 89) ; rien n'est publié.

## Phase 8 validée avec réserves, dernières corrections — 2026-12-11 (place privée version 89)
- Tutoriel : flèche sous les boutons dans les menus, sur le côté pour les boutons du bord, au bout des boutons très larges,
  flèche de bord d'écran hors des colonnes du HUD et au-dessus du sac à dos.
- Roll : plus de socle vide sans lézard. Fioles : fiche d'effet de la fiole ; dialogues de confirmation à la hauteur du texte.
- Dragons : la fiche suit la recherche (sans perdre la saisie). Portraits teintés selon la mutation portée.
- Éclosion et fusion : flashs adoucis (transparence 0,6 à 0,75, lumière réduite).
- Décisions et 12 documents de l'extension (ADMIN_*, EVENT, SEASON, CHRISTMAS, SPEED, LIZARD_PROGRESSION, CINEMATIC, SHOP)
  + PLAN_DEVELOPPEMENT.md. Rien de l'extension n'est intégré.

## Phase 8, tests en jeu et corrections — 2026-12-11 (place privée version 85, EN ATTENTE DE VALIDATION)
- Tutoriel réordonné (PROVISOIRE) : vol d'œuf, abri, incubation, éclosion avant les économies ; `Tutorial.Index`.
- Premier œuf du tutoriel plafonné à 30 s (`GameConfig.Eggs.TutorialIncubationSeconds`, PROVISOIRE).
- `Kit.bouton` : texte des boutons à ZIndex élevé visible (bouton « Passer » de l'éclosion). Roll : lézard posé sur le socle.
- Améliorations ×1/×5/Max, flèches Fusion et Rebirth, accords des Réglages. `workspace.FormatEssai` (Studio seulement).
- Captures et vidéos : `REFERENCES/tests_studio_phase8/`.

## Phase 8, intégration des interfaces et du tutoriel — 2026-12-11 (code écrit et vert, PAS ENCORE TESTÉ EN JEU)
- Client : `UI/Kit`, `Fenetre`, `Cartes`, `Commun`, `Donnees`, `Notifs`, 17 écrans dans `UI/Ecrans/`, nouveau `Hud` (coque,
  onglets, manette, tactile), `Tutoriel`, `Resultat` (grande carte d'éclosion et de fusion). Ancien `Theme` supprimé.
- Serveur : `TutorialService` ; `Tutorial`, `IndexOpened`, `RestLizard`, `ReleaseDragon` ; achat groupé d'améliorations ;
  réglages `reduceMotion`, `effects`, `shake`, `skipCutscenes`. « Passer le tutoriel » garde l'étape et peut être repris.
- Nouveau joueur : Brindeflamme n'est plus posé d'office (étape 2) et un Lézardeau est offert (PROVISOIRE).
- Studio : `ServerStorage.ProfilVierge` = sauvegarde d'essai à part, la vraie n'est pas touchée.

## Phase 8, maquettes 2e version « Grand Ciel » — 2026-12-11 (NON validées, rien d'intégré au jeu)
- Anciens panneaux violets abandonnés. 17 écrans, cartes de collection (93 + 60), charte, états, 16 étapes du tutoriel ; PC, téléphone,
  tablette, console. Sources `tools/maquettes/` (`composants.js`, `ecrans.js`, `tutoriel.js`) ; décors réels dans `scenes/`.
- Voix : bascule de secours VoxCPM2 → Qwen dans `voix.py` ; droits et confidentialité dans `VOIX.md`.

## Voix et accroches publicitaires, logique du tutoriel — 2026-12-11
- `MARKETING/06_audio/VOIX.md` et `voix.py` : outils comparés, voix maison originale FR/EN (VoxCPM2), jeu dirigé par réplique.
- `monter.py` : coupe sur le mot, minutage par réplique, musique qui s'efface sous la voix, volume final en deux passes.
- `03_scenarios/ACCROCHES.md` : 44 accroches FR/EN. `sons.py` : musique originale.
- `blender/portraits/` complété : 93 dragons et 60 lézards, fond transparent, pas encore envoyés à Roblox.
- `Shared/Logic/Tutorial.luau` : 16 étapes, rattrapage, pause, passer. **Non branché au jeu** (maquettes à valider).

## Marketing, préparation — 2026-12-11 (aucune publicité tournée ni publiée)
- Dossier `MARKETING/` : analyse de la référence REF01, guide, 11 scénarios FR/EN, règles, textes de publication.
- `05_montages/monter.py` (monteur vertical) et `06_audio/sons.py` (7 bruitages originaux) : essayés sur d'anciennes captures.
- `09_tournage/tournage.luau` (caméras et lumières, Studio seulement, hors du jeu) : écrit, non testé en jeu.

## Phase 8, étape 1 — 2026-12-11 — maquettes (NON validées, rien d'intégré au jeu)
- 20 planches + déclinaisons téléphone, tablette, console : `REFERENCES/maquettes_phase8/`, sources `tools/maquettes/`.
- Portraits à fond transparent rendus depuis nos modèles (`blender/scripts/portraits.py`, `portraits_objets.py`).

## Corrections du CQ phase 7 — 2026-12-11 (phase 7 validée avec réserves)
- Plusieurs voleurs dans un biome : un gardien de renfort par voleur (`GuardianChase.assign`, `EggService`).
- `DataService` : un joueur qui revient attend la fin de la sauvegarde de son départ (verrou `releasing`).
- Œuf transporté rendu avant la sauvegarde de départ.
- `Fusion.balance` : production cumulée des deux dragons, production obtenue, gain par place ; affiché dans le menu.
- Entrée des bases élargie (`Layout.GateHalf` = 22), bannières et arche de Rebirth écartées.

## Corrections phase 7, 2e série — 2026-12-11 (NON validées)
- Gardiens : un seul par joueur, celui du biome de l'œuf (`GuardianChase.canAcquire`).
- Mutations : 8 matières et accessoires 3D accrochés aux os (`MutationFx`, `Config/Accroches`, `blender/objets_v7`).
- Montures agrandies ; 5 selles modélisées (Cuir, Voltige, Ondine, Course, Royale) posées selon le corps du dragon.
- Station de fusion physique dans chaque base ; cinématique dans le monde (`FusionFx`) ; fusion refusée hors du village.
- Compagnons : étiquette à taille fixe, rôle visible.
- Rebirth : 25 000, ×7 dégressif 0,76, 6 + 2 r emplacements (ECONOMY.md) ; `tools/optim_rebirth.luau`.
- Aperçus 3D en cache, anneau et « Chargement… » (`UI/Apercu`) dans le Roll et la Fusion.
- `Controllers/Champ` : animations allégées hors de l'image.
- Œufs posés visibles sous la cloche des incubateurs (`EggService.showIncubating`), retirés à l'éclosion et au départ.
- Aperçus : l'indicateur attend que le modèle soit réellement dessiné ; dernier plan de la fusion plus rapproché.
- Référence v2 du Cryodrake pour Tripo. Aucune génération, aucun crédit dépensé.

## Corrections phase 7 — 2026-12-11 (NON validées)
- Lézards allégés : médiane 6 004 → 4 400 triangles, maximum 8 674 → 5 500 (`alleger` dans `lezard_especes.py`) ; UV,
  textures, os et tailles identiques. Option `UV_DEPUIS=<packs>` : refait les maillages sans recuire les textures.
- « BON RETOUR ! » se ferme quand un menu s'ouvre (`panels.BonRetour`).
- Icônes originales selle, cadenas, fusion ; `icons.py` se lance avec `blender -b -P ... -- <dossier> [noms]`.
- Référence haute qualité du Cryodrake Souverain pour Tripo (`reference_cryodrake.py`), 5 vues ; hors du jeu.

## Outils 3D — 2026-12-11 — Tripo + Blender (test, aucun modèle du jeu modifié)
- Skill et MCP Tripo installés, Blender MCP réparé ; `TRIPO_BLENDER_PIPELINE.md` créé.
- Scripts `comparatif_tripo.py`, `retouche_tripo.py`, `animer_tripo.py`, `tools/studio/comparatif_tripo.luau`.
- Cryodrake Souverain de test dans `Workspace.ComparatifTripo` (place privée, version 48).

## 0.7.0-dev — 2026-12-11 — phase 7 réalisée (NON validée)
- Dragons : 92 modèles par espèce (`blender/scripts/dragon_identites.py`, `dragon_especes.py`) + Braisillon (modèle de
  référence) ; `ModelFactory.dragon` prend d'abord `Assets.Dragons.<id>`.
- Lézards : 60 modèles par espèce sur 12 morphologies (`lezard_identites.py`, `lezard_especes.py`), tailles, crêtes,
  queues et textures propres, tempérament d'animation par morphologie (`Visuals.TEMPER`, PROVISOIRE) ; prix, capacité,
  vitesse et chances inchangés.
- Roll : aperçu 3D tournant et description du lézard proposé. Index : liste des 60 lézards.
- Corrigé : l'aperçu du Roll restait vide au premier affichage (image non redessinée après le téléchargement).
- Commandes de test : bases remplies avec toutes les espèces, `snapshot` détaillé, `noSaddles`.
- Gardiens : poursuite jusqu'à l'entrée du village à travers les biomes (vitesse plafonnée hors de leur biome).
- Œufs : gardés en main au village, posés volontairement dans un incubateur libre de sa base (invite unique
  « Poser l'œuf » / « Éclore »), plus aucune incubation automatique ; mort/déconnexion au village → inventaire.
- Montures : 5 selles (Cuir, Voltige, Ondine, Course, Royale) compatibles selon la famille, vitesse et force, plané ;
  `MountService`, `Controllers/MountFx`, `Shared/Logic/DragonRoles` ; bouton Monture, touche G, bouton Y.
  Rendu 3D vérifié dans Studio (8 montures photographiées).
- Compagnons : 3 maximum, bonus de force, vitesse ou chance selon la famille ; un dragon a un seul rôle.
- Fusions : deux dragons de la même espèce et de la même mutation → mutation supérieure (résultat affiché avant,
  coût PROVISOIRE `GameConfig.Fusion`), panneau Fusion, cadenas de protection, confirmation renforcée des dragons
  importants, animation, Index « Fusions » ; `FusionService`, `Shared/Logic/Fusion`, `Controllers/FusionFx`.
- Mutations : chacune change aussi la vitesse de vol (×1,05 → ×1,40) et la puissance (+5 → +50) en plus de la
  production ; apparence = matière de la mutation (remplace la texture), particules propres, animations client
  (`Controllers/MutationFx`), halo sur les œufs mutés des nids ; fioles de mutation garanties (`MutationService`,
  remote `UseMutationItem`) sur un dragon ou un œuf, depuis l'interface.
- Index : bonus permanents par catégorie terminée (12 raretés + lézards, mutations, tailles, fusions),
  `Shared/Logic/IndexBonus` + `tests/indexbonus.spec.luau`, écran Index par catégorie ; simulations relancées.
- `Shared/Logic/GuardianChase` + `tests/guardianchase.spec.luau` ; commandes de test `upgrade`, `chase`.

## 0.6.2-proto — 2026-12-10 — CQ phase 6, dernières corrections (NON validée)
- Économie : plancher du coût de Rebirth ×1,15 (choix de l'utilisateur, provisoire) ; 1er Rebirth confirmé à 15 000
  (le « 150 000 » était le 2e : étiquette corrigée, test ajouté sur le vrai `GameConfig`) ; simulations refaites ;
  section « Modifier l'économie » dans ECONOMY.md.
- Sauvegarde : identifiant de serveur unique, verrou mort après 180 s, attente du verrou au chargement, expulsion si
  le verrou est repris, 3 essais à la déconnexion ; outils Studio `failWrites`, `crash`, `info`, absence déclarée.
- `CAHIER_DES_CHARGES_ORIGINAL.md` : structure exacte des 37 sections, texte des §12, 13, 14, 31, 36, 37, réponses de
  l'utilisateur, comparaison avec le jeu (écarts, manquants avec phase prévue) ; GAME_DESIGN, DECISIONS, CLAUDE.md à jour.
- Tests sur le VRAI DataStore dans une expérience privée séparée : 11 vérifications dont deux serveurs réels
  simultanés et reprise après crash (TESTS.md).

## 0.6.1-proto — 2026-12-10 — corrections du contrôle qualité de la phase 6 (NON validée)
- Rebirth : plafond des emplacements nécessaires (21) prouvé par tests jusqu'à r = 1000 ; coût à croissance
  dégressive (×10 puis vers ×1,25) au lieu de `12^r` (mur après R9) ; grands nombres : suffixes jusqu'à « Vg »,
  notation scientifique au-delà, « ∞ », correction 1e33 → « 1.00Dc ».
- Simulation v2 : mutations, tailles, raretés réelles, améliorations des dragons, lézards, jour/nuit, hors ligne réel,
  amis, Index hypothétique ; 9 stratégies de joueurs gratuits (`tools/sim_progression`, `REFERENCES/simulations_phase6/`).
- Statistiques renommées : pièces/orbe, orbes/min, pièces/min, aller-retour, vitesse de vol, puissance,
  multiplicateurs de vente détaillés (panneau Dragons, éclosion).
- Sauvegarde : une sauvegarde refusée (verrou d'un autre serveur) est signalée comme échec ; magasin mémoire Studio au
  format JSON + graine `ServerStorage.StudioSaves` ; commandes de test `snapshot/export/kick/foreignLock/saveNow`.
- Test réel de déconnexion/reconnexion en Studio + 3 tests de duplication (TESTS.md).
- Documentation : GAME_DESIGN.md reconstitué (sources + 13 informations manquantes), DECISIONS.md, ECONOMY.md,
  liste complète des finitions CQ V5 + cartes de dragons (PROGRESS.md).

## 0.6.0-proto — 2026-12-10 — phase 6 : progression, améliorations, Rebirth (NON validée)
- Améliorations individuelles des dragons depuis « Mes dragons » : Niveau (+12 % par orbe) et Vitesse de vol
  (+5 %, trajets plus courts) ; coût selon rareté et taille ; conservées à la Renaissance (remote `UpgradeDragon`
  via `Guard.on`, serveur autoritaire).
- Panneau Dragons : production de jour par minute, valeur d'une orbe, durée du vol et orbes/min de chaque dragon.
- Rebirth : coût 15 K × 12^r et condition « 5 + 2 r emplacements débloqués » ; panneau ✅/❌ argent et
  emplacements ; bouton « Débloque N emplacements » ; pastille « ! » seulement si les deux conditions sont remplies.
- Améliorations : avantage concret affiché (force → poids porté sans ralentir, vitesse, lézards au travail, etc.).
- Simulation de progression (`tests/progression_sim.luau`, `tools/sim_progression.luau`) + test des jalons.
- Studio : commandes de test `grant` et `profile` (Studio uniquement).

## 0.5.4-proto — 2026-12-10 — contrôle qualité V5 (NON validé)
- Lézards : couloirs individuels, comptoir à 10 cases, rotation lissée, respiration, tête, queue, clignements.
- Dragons et vortex : vortex Céleste or vers rose (plus de blanc), spirales plus fluides et transparentes, veines
  atténuées, nuit plus lisible, fondus d'animation plus doux.
- Œufs : 8 familles originales (Feu, Glace, Nature, Électricité, Cristal, Lumière, Ténèbres, Cosmique) en 5 tailles
  (`blender/scripts/eggs_v5.py`, `Logic/EggFamilies` + test).
- Éclosion : effets naturels (lueur, éclats de coquille, runes de la famille), 4 sons originaux, fiche détaillée,
  scène lisible de nuit, dragon face à la caméra ; bouton Passer et effets réduits conservés.
- Gardiens : 12 gardiens nommés (`Config/Guardians`), ~2,3x un dragon, peau et effet propres au biome ; capture au
  contact du corps (`Logic/GuardianHit` + test) ; rugissement de réveil de 1,4 s (PROVISOIRE) qui laisse fuir.
- Biomes 1-3 finis (`World/BiomeDressing`) : Prairie, Forêt, Désert ; reliefs, végétation, ruines, nids habillés,
  transitions ; décor sans collision, chemin large conservé ; 12 biomes conservés.
- Village : socle à gradins, plaque, jets d'eau, haies, arches fleuries au-dessus des allées des bases, cristaux ;
  classements avec socle, ornements dorés, cristal, lanternes, titre lisible.
- Bases : sol, dalles, anneaux de socle, couronnes d'incubateurs et de stations Roll par palier de Rebirth (0, 1, 3,
  6, 9) ; aucune collision ajoutée.
- Interface : texte des boutons lisible (le dégradé teintait le texte), reflets, liseré doré intérieur, ouverture et
  fermeture animées, retour au survol et à l'appui.
- Performance : mesures Studio dans OPTIMIZATION.md (téléphone et console réels non mesurés).
- Tests : 352 assertions Lune (suites `eggfamilies`, `guardianhit`).

## 0.5.3-proto — 2026-12-10 — contrôle qualité V4, suite et fin (NON validé)
- Outils : StyLua 2.1.0, luau-lsp 1.53.0 et Lune 0.10.4 installés depuis leurs releases GitHub officielles ;
  `tools/check.sh` complet sur le PC (TOUT EST VERT, 295 assertions).
- Dragons : 1,35x plus grands (lisibles face au joueur) ; trajet décollage -> montée -> orbite -> plané -> atterrissage
  -> repos sur le perchoir, sans téléportation (orbite continue, arrivée en courbe de Bézier) ; orbe transporté.
- Vortex : rayon en t^1,5, bandes pleines (volume réel), queue hélicoïdale jusque dans l'entonnoir, cylindre de fumée,
  éclat réduit pour les stades clairs ; **bug corrigé** : les attaches des éclairs et de l'entonnoir étaient placées
  avant leur parent (décalage de toute la position de la base -> rayons violets traversant le ciel). Même correction
  dans la cinématique d'éclosion.
- Base : goulotte en pierre, allées, massifs de fleurs, lanternes, cristaux, cerisiers ; évolution visible par Rebirth
  (liseré doré, bannières, cristaux, cristaux flottants, runes, arche de marbre) aux couleurs du stade du vortex.
- Village : statue = vrai modèle de wyverne en métal doré sur socle de marbre ; allées pavées vers les 4 bases,
  lanternes, cristaux et massifs autour de la place ; classements en panneaux de bois lisibles (SurfaceGui, top 5
  des joueurs présents : richesse, meilleurs récolteurs, collection, Rebirth) via `LeaderboardService`. Aucun
  classement de dépenses. Étiquettes Collecte/Vente limitées à 90 studs (plus de chevauchement entre bases).
- Gardiens : vrai dragon (quadrupède ou wyverne selon le biome) à la place du bloc rose, pieds au sol, repos / vol /
  rugissement au départ de la poursuite ; hitbox et mécanique de poursuite inchangées (`GuardianFx`, client).
- Lézards : textures « bleed » (le fond noir de l'atlas débordait en taches noires avec les mipmaps ;
  `tools/bleed_texture.py`, 4 nouvelles images) ; orbe posé sur le dos (0,6 x hauteur au lieu de 0,92).
- Interface : les 20 icônes importées en assets **Image** et branchées (`Config/Icons`), recadrées sur leur zone
  utile ; icône compensée sous le UIPadding (elle chevauchait le texte) et bornée à 28 % de la largeur (écrans
  étroits) ; pilules Jour/Nuit élargies ; « Retirer · n°X » tient sur une ligne.
- Éclosion : fiche déplacée à droite (le dragon révélé reste visible en entier).
- Performance : LOD des animations (`animFar` par profil), lézards masqués au-delà de 180 studs.

## 0.5.2-proto — 2026-12-10 — contrôle qualité V4, 1re partie : surexposition, collecte/vente, lézards, vortex (NON validé)
- Éclairage : bloom 0,6/28/1,6 -> 0,3/18/2,2 ; saturation 0,18 -> 0,1 ; luminosité de jour 2,2 -> 1,8 ; ambiances baissées.
- Collecte : la plaque jaune Neon devient un réceptacle (bassin d'ardoise, rebords pavés à liseré doré, fond de verre
  ambré, 4 piliers à cristaux, lumière douce). Vente : la plaque verte Neon devient une estrade en planches avec
  bordures, tapis rouge et or et coffres de pièces, intégrée au stand. Fonctionnement inchangé (mêmes pièces
  `Collecteur`/`ZoneVente`, invites et contact conservés).
- Orbes (collecteur, dragons, lézards) : coque de verre teintée + petit cœur Neon au lieu d'une sphère Neon pleine.
- Lézards : 1,5x plus grands, teinte propre à chaque espèce sur la texture, pattes au sol (ils flottaient de 0,8),
  vitesse d'animation adaptée à la foulée, arrêt devant le réceptacle et au pied de l'estrade, orbe posé sur le dos.
- Vortex : émission lumineuse réduite, 6 anneaux translucides superposés (volume), traînées de fumée en spirale,
  couronne de brume à l'embouchure de l'entonnoir, orbiteurs en verre, lumière 2,5 -> 1,2.
- Outils : `tools/studio/patch_sources.py` / `push_sources.py` (secours quand le plugin Rojo ne synchronise pas).

## 0.5.1-proto — 2026-12-10 — animations Blender dans Roblox + lézards v4 (NON validé)
- **Animations conservées** : l'import FBX ne garde que les os. Nouvelle chaîne : action Blender ->
  `blender/scripts/export_anims.py` (KeyframeSequence .rbxmx, repère d'os Roblox = Blender tourné de 180° autour de Y,
  mesuré dans Studio) -> asset Animation (Open Cloud) -> Animator côté client. 50 animations uploadées.
- `add_transitions.py` : Décollage et Atterrissage générés pour les dragons ailés.
- `Shared/Config/Animations.luau` (ids) + `Client/Controllers/CreatureAnim.luau` (boucles d'état + gestes,
  fondus) ; Visuals choisit l'animation selon le trajet (repos, décollage, vol, plané avec orbe, atterrissage) et la
  phase des lézards (récolte, transport avec orbe sur le dos, vente, marche/course selon la vitesse).
- Lézards v4 (`lizard_v4.py`) : 4 morphologies (gecko commun, varan rare, basilic épique, collerette légendaire),
  grosse tête, yeux intégrés avec paupières animées, grandes écailles rondes, 18 os pondérés.
- **Bug corrigé** `lib_creature.weight_by_segments` : les étiquettes de pièces étaient lues après la création des
  groupes de sommets (lecture de zéros) -> seuls 3 os étaient pondérés (cause des lézards v3 « rigides »).
- install_assets : 4 lézards v4, AnimationController + Animator conservés.

## 0.5.0-proto — 2026-12-10 — vrais modèles importés dans le lieu Studio (NON validé)
- Import Open Cloud (compte créateur, rien de publié) : 3 dragons v2 + néons, 3 nouveaux lézards QUADRUPÈDES
  (gecko, varan, basilic — `blender/scripts/lizard_quadruped.py`), 14 décors texturés. Identifiants : `blender/ASSET_IDS.md`.
- `tools/studio/install_assets.luau` : reconstruit ReplicatedStorage.Assets (orientation, échelle, origine au sol, textures).
- `base_kit.py` : `CUIRE=1` cuit une texture couleur par décor (l'import fusionne les matériaux) ; incubateur sans dôme
  ni œuf (dôme de verre ajouté en jeu).
- DecorKit : nouvelles règles (incubateurs + dôme de verre, stations Roll, panneau, cerisiers, arbres, lanternes),
  mise à l'échelle par largeur/hauteur, orientation horizontale seule, origine au sol ; appliqué aussi au village et
  aux biomes.
- ModelFactory : néons des modèles teintés par l'élément ; mutations sur maillages texturés (teinte de la
  SurfaceAppearance) ; lézards sans modèle -> quadrupède le plus proche.
- HatchReveal : le dragon est posé sur le socle quelle que soit son origine (plus de dragon flottant).

## 0.4.2-proto — 2026-12-09 — corrections issues des tests Studio locaux (parcours réel + appareils)
- DataService : `Loaded`/`Releasing` deviennent un signal qui passe la RÉFÉRENCE du profil (un BindableEvent copiait
  la table : le dragon de départ et les gains hors ligne étaient perdus).
- HarvestService : orbes du sac plus grosses (0,75) et plus en arrière (non cachées par l'avatar), sans collision.
- HUD : probabilités < 0,001 % affichées « 1 sur N » (plus de « 0.00 % ») ; invites Roll/Améliorations sans
  WaitForChild bloquant (streaming) ; un clic n'est plus perdu quand l'état se met à jour pendant l'appui
  (reconstruction des panneaux reportée au relâchement) ; panneau Roll : boutons ROLL avant la table des chances.
- HUD multi-appareils : cibles tactiles agrandies sur téléphone (≥ 44 px pour la barre rapide) ; profil calculé
  sur la vraie taille d'écran ; statistiques repliées sur tout écran tactile (ne couvrent plus le joystick) ;
  marge de zone sûre TV (4-4,5 %) sur console.
- `StudioTestHook` (Studio uniquement, jamais en jeu publié) : `ServerStorage.StudioTest` pour les tests de charge.

## 0.4.1-proto — 2026-12-09 — retours du premier test Studio de l'éclosion
- HatchReveal : HUD masqué pendant la cinématique, fiche opaque, caméra de fiche recadrée, éclairage de scène,
  runes en incrustations Neon, œuf plus clair, flash raccourci. Rendus v2 : sol mat, poses corrigées.

## 0.4.0-proto — 2026-12-09 — direction artistique v2 (NON validée)
- Références : 5 vidéos utilisateur + planches + analyse (`REFERENCES/videos_v2/`). Méthode révisée : facettes + néons
  en Blender scripté (Meshy abandonné).
- Blender : `lib_facette.py` ; `dragon_v2.py` (Braisillon, Orageante) ; `serpent_v2.py` (Astreon) ;
  `eclosion_preview.py` (aperçu vidéo des 11 temps). `lib_creature.bake_textures` crée une couche UV si besoin ;
  compositeur forcé sur CPU (plantage GPU sans carte graphique).
- Roblox : `HatchReveal.luau` (cinématique d'éclosion client, 4 paliers de rareté, bouton Passer, mode allégé),
  `GraphicsProfile.luau` (téléphone/tablette/console/PC ; distance d'affichage des créatures), événement `HatchReveal`
  envoyé par `EggService.hatchReady`, `tools/studio/eclosion_test.luau`.

## 0.3.1-proto — 2026-12-09 — corrections après relecture des rendus
- Base : dalles en appareil de briques, station Roll identifiable (dé flottant + faisceau), flux du vortex discret,
  cadrage 3/4 montrant toute la tornade.
- HUD : plus aucun emoji en milieu de phrase ; 4 icônes ajoutées (force, vitesse, amis, étincelles) ; icône dragon = tête.
- `tools/studio/` : scripts de barre de commande (défilement des 13 stades du vortex, journal de la chaîne d'orbe).

## 0.3.0-proto — 2026-12-09 — contrôle qualité (non validé) : premiers assets de qualité
- Dragon final « Brindeflamme » (feu) : modèle Blender original 14 000 tris, écailles, ailes nervurées à membranes,
  cornes, yeux expressifs, squelette 37 os, 5 animations (Repos, Vol, Plane, Décollage, Rugissement), textures cuites,
  FBX + .blend ; 7 vues + 3 animations en GIF (`REFERENCES/apercus/creatures/`).
- Lézard transporteur final : chibi violet ~7 000 tris, sacoche, 5 animations (Marche, Transport d'orbe, Repos,
  Ramasser, Déposer), FBX + .blend.
- Vortex : 12 stades par Rebirth (`VortexStages`), `VortexFx` client (Beams en spirale, particules, éclairs, LOD,
  effets réduits) ; ancien anneau rose supprimé ; aperçu Blender des stades 0/3/7/11.
- Kit de base Blender (14 modèles, FBX) : perchoir, entonnoir-coupe, stand VENTE, clôture, lanterne, cerisier, arbre,
  buisson, cristaux, rocher, incubateur, station Roll, panneau Améliorations, orbe ; scène de base complète rendue.
- `DecorKit` : remplace automatiquement les primitives par les modèles du kit dès qu'ils sont importés dans
  `ReplicatedStorage.Assets.Decor` (perchoirs reflètent le verrouillage).
- `WorldAmbience` : relief en Terrain (collines autour du village, crêtes par biome, matériaux par biome) et
  éclairage (Future, Atmosphere, Bloom, ColorCorrection, SunRays).
- 16 icônes originales (Blender) + `Shared/Config/Icons` + `Theme.iconize` : l'image remplace l'emoji dès que l'id
  Roblox est renseigné.
- `REPRISE_LOCALE.md` : procédure pour travailler avec Studio et Blender du PC (Claude Code local + MCP Studio + Rojo).

## 0.2.0-proto — 2026-12-09 — intégration des maquettes
- REFERENCES/maquettes (6 images) + ANALYSE_MAQUETTES.md ; protocole de validation dans CLAUDE.md.
- Interface refaite d'après les maquettes : palette violet/or, pilules, colonnes d'icônes, barre rapide, sac centré ;
  profils PC / Tablette / Téléphone / Console ; menus Mes dragons et Paramètres ; table des chances du Roll par rareté.
- Serveur : remote `SetSetting` (liste blanche : hideOthers, reducedEffects, uiScale).
- Monde : village (statue dorée, cerisiers, lanternes, bannières, îles flottantes), bases (clôture, dalles,
  coupe d'entonnoir, tornade à la couleur de la base, stand VENTE rayé, flèches).
- Outil `tools/preview/apercu.sh` : aperçu Blender du monde réel sans Studio.

## 0.1.0-proto — 2026-12-09
- Chaîne d'outils Roblox installée et vérifiée (Rojo, Lune, StyLua, luau-lsp + types Roblox, Blender bpy).
- Projet Rojo, 20 documents de mémoire, générateur de catalogues (93 dragons, 60 lézards, 15 œufs, 5 tailles, 8 mutations).
- Logique pure testée : économie, jour/nuit déterministe, incubation, hors ligne, tirages, limiteur (246 assertions).
- Serveur : sauvegarde à verrou de session, garde des remotes, monde prototype (village, 4 bases, 12 biomes linéaires),
  production d'orbes, récolte/sac/vente, lézards, améliorations, Roll, Rebirth, jour/nuit + barrière, œufs/gardiens/incubation, hors ligne.
- Client : HUD, 6 menus, animation locale des dragons/lézards/vortex, LOD.
- Blender : script de génération + 4 premiers FBX et aperçus.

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

## 2026-12-18 — Version candidate définitive (tag `v1-candidate-def`)
- Studio : catalogue des dragons resynchronisé (Brindeflamme peut porter une selle, comme dans le dépôt depuis la V256).
- INTEGRATION_ET_TESTEURS.md : composition de la version, ressources propres à la place, procédure d'intégration, accès testeurs, réserves.

## 2026-12-18 — Validation finale V1 (tag `v1-candidate-finale`, place privée v294)
- Guard.func : limite de fréquence et validation des types pour les RemoteFunctions ; PreviewRebirth et GetCatalogOdds y passent.
- Captures, planche et 2 vidéos de validation : CAPTURES/validation_v1_finale_2026-12-18 ; HUD PC et téléphone simulé dans UI/icones_v4/export.

## 2026-12-18 — V296 (place privée, publiée en mode Essai)
- Caresse du dragon de départ : le dragon attend 14 s (au lieu de 8) après l'accueil ; pas de conseil de caresse la nuit.
- Guide ACCES_JOUEURS_ET_TESTEURS.md (jouer hors Studio, testeurs anticipés).

## 2026-12-18 soir — corrections après l'essai de la V296 (V296 = sauvegarde)
- Bases plus compactes : facteur unique `Config/EchelleBase` = 0,8 (110 → 88 studs). WorldBuilder construit aux cotes
  d'origine (`Layout.LocalBrut`, `HabitatsVol.HabitatsBruts`) puis réduit chaque base d'un bloc (`Model:ScaleTo`) ; le jeu
  lit `Layout.Local` / `HabitatsVol.Habitats` déjà réduits. Centres rapprochés (x ±129, z place ± 50) : l'entrée reste à
  x = ±85 et chaque parcelle tient dans l'ancienne. Biomes, village et barrière inchangés.
- Panneaux physiques d'amélioration (UI/Pupitres) : 7 grands tableaux de bois médiévaux (poteaux, fronton à tête de dragon,
  gemme), en hémicycle devant l'entrée à droite. Bannière de couleur vive, grande icône, NIV., valeur actuelle ➜ suivante,
  bouton ACHETER avec le prix (vert / rouge si trop cher / doré au maximum), textes épais à contour noir. Achat direct
  par clic/toucher ou invite E (manette X) ; « Détails » F ouvre la forge (×5, ×10, Max).
- Entraînement de Force automatique : entrer dans le cercle lance la séance, le serveur compte 1 répétition par seconde
  (`AutoRepSeconds`, PROVISOIRE), sortir l'arrête. Plus de bouton SOULEVER ni de clic.
- Entraînement de vitesse automatique, gratuit, sans limite de durée : se tenir dans le cercle de la station (rayon 9,5) ;
  palier L → L+1 en 30 × 1,25^L s (PROVISOIRE), +0,25 stud/s par palier, +3 au maximum (~27 min). Plus de séance payante
  ni de vol sur le dragon de la station ; course sur place et vent autour du joueur.
- 2026-12-18 (soir, suite) : panneaux agrandis après essai à l'écran (5,4 × 6,8, valeurs 80 px max, chevron), hémicycle rayon 13,5. Place privée enregistrée V301.
