# CQ V10 final — rapport (2026-12-13)

Place privée de test 106636963352161 (versions 145 à 157). Jeu principal, sauvegarde personnelle, prix et valeurs
économiques : **non touchés**. Rien publié, rien acheté. Biomes 10 à 12 et phase 10 : non abordés.
Toutes les mesures viennent de Roblox Studio (Play Solo, un seul processus pour l'éditeur, le serveur et le client).

## Classement des fonctionnalités

| Domaine | Fonctionnalité | Statut | Preuve |
|---|---|---|---|
| Graphismes | 63 vues biomes 1 à 9 (54 jour, 9 nuit) | **Testé** | `biomes/`, planches `planche_63_vues_*.jpg` |
| Graphismes | Grands décors devant les nids et gardiens retirés (règle `hidesSpot`, PROVISOIRE) | **Testé** | attribut `DecorRetire` 5/0/2/2/6/4/4/2/7 |
| Graphismes | Gardiens des 9 biomes visibles depuis le chemin | **Testé** | `gardiens/planche_gardiens_apres_correctif.jpg` |
| Graphismes | Traversée biome 1 → 2 filmée | **Testé** | `videos/traversee_b1_b2.mp4` (522 studs en 29 s) |
| Graphismes | Eau et passerelle du Marais, aurore, lave, éclairs, cristaux, palais | **Testé à l'image fixe** ; mouvement non filmé en détail | 63 vues |
| Graphismes | Bandeau du gardien par-dessus une fenêtre | **Corrigé et testé** | traversée refilmée |
| Simulateur F4 | 5 tailles d'œufs, force, vitesse, poursuite calculée, 11 comportements × 100 graines, hors ligne, Renaissances | **Testé ; résultat à corriger** : révèle un défaut d'équilibrage (vol au biome 12 sans amélioration), à confirmer dans Roblox | `mesures/f4_*.csv` |
| Simulateur F4 | Calibrage sur de vraies actions Studio | **Testé** (vitesse 18,0 ; portée de capture réelle) | `mesures/chronometrages_studio.csv` |
| Menu Améliorer | Progression | **Testé** (lot précédent) | `menu/ameliorer_progression_profil_neuf.jpg` |
| Animations | Dragons de base (décollage, vol, plané, repos), lézards | **Testé** | `animations/base_dragons_lezards.mp4` |
| Animations | Poursuite du gardien et portage de l'œuf | **Testé** | `animations/poursuite_portage_oeuf.mp4` |
| Animations | Capture (œuf rendu, joueur relâché) | **Testé** | profil E du tutoriel |
| Animations | Monture et compagnon (suivi, virages, demi-tour, arrêt) | **Testé** | `animations/monture_compagnon.mp4` |
| Animations | Contact des pattes avec le relief, tremblements à l'œil | **Non vérifiable** par mesure seule | — |
| Tutoriel | 16 étapes, Roll Commun garanti, adoption, flèches, Index | **Testé** (profil A) | `tutoriel/` |
| Tutoriel | Ordre inattendu, sauvegardes, reconnexions, Passer, Plus tard | **Testé, 3 défauts corrigés et retestés** | `tutoriel/tutoriel_5_profils.csv` |
| Performances | 4 bases pleines (83 dragons, 40 lézards), 12 gardiens, 4 niveaux graphiques | **Testé avec 1 vrai client** | `perf/performances_4bases.csv` |
| Performances | 4 vrais joueurs connectés, téléphone, tablette, vrai réseau | **Non vérifiable** dans cette séance | — |
| Audio | 9 ambiances, fondus, 9 bruitages, réglages indépendants et sauvegardés | **Testé techniquement** | `audio/audio_mesures.txt` |
| Audio | Qualité sonore à l'oreille | **Non vérifiable** (Claude n'entend pas) | à écouter |
| Audio | `rbxassetid://203785492` | **En attente** : absent de la place, non modifié | — |
| HUD | « Nuit dans figé » → « Jour imposé » ; cycle imposé resté enregistré dans la place retiré | **Corrigé et testé** | place v157 |

## Corrections de cette séance (toutes retestées dans Roblox)
1. `Monde9.luau` : grands décors qui cachaient nids et gardiens.
2. `GuardianFx.luau` : bandeau du gardien par-dessus la fenêtre de retour hors ligne.
3. Tutoriel : étapes de position bloquées pendant la pause « Plus tard » (profil D → D2 : 4 étapes faites en pause).
4. Tutoriel : étape « pose l'œuf » impossible sans œuf (profil E : retour à « vole un œuf » à la reconnexion et à la capture).
5. Tutoriel : saut 8 → 10 alors que l'œuf volé était encore dans la Prairie (profil E : 9 tenu, 10 à l'entrée du village).
6. HUD : texte du cycle imposé ; attribut `AdminCycle = jour` resté dans la place après les prises de vue de jour.

## Tutoriel (5 profils neufs, sans commande admin)
Voir `tutoriel/tutoriel_5_profils.csv`. A : 16/16 en environ 13 min. B : vol avant la base, œuf conservé à la
reconnexion. C : « Passer » conservé après reconnexion, reprise depuis Réglages avec rattrapage. D/D2 : pause puis
reprise. E : déconnexion pendant le portage (œuf perdu, règle du jeu) et capture à l'étape 9.

## Animations
Voir `animations/animations_mesures.txt`. Aucun bond de position à l'écran : dragons de base sur 1 777 images, monture
et compagnon sur 921 images. Hors champ, les dragons ne sont mis à jour que 4 fois par seconde, par économie voulue et
invisible. Compagnon à 12-19 studs du joueur.

## Performances
Voir `perf/`. Avec 83 dragons, 40 lézards et 12 gardiens : 60 FPS médians en Faible, Moyen et Élevé dans les 3 lieux
mesurés, sans aucune image au-delà de 33 ms ; **Ultra : 50 FPS entre les 4 bases**, 60 ailleurs ; poursuite en Ultra à
60 FPS médians (pire image 31 ms). Serveur 59,5 Hz pendant la poursuite (pire pas 42 ms). Mémoire Studio
1,25 à 2,0 Go (éditeur compris). Changement de niveau graphique appliqué en moins de 1,5 s. Chargement en Studio : 1,0 s.
Limites : un seul vrai client, les bases 2 à 4 étant remplies visuellement ; appareils mobiles non mesurés.

## Audio
Voir `audio/audio_mesures.txt`.

## F4
Simulation terminée à 21 h 35 : 11 profils × 100 graines, comparés après 10, 30 et 60 h de jeu.
Fichiers : `mesures/f4_<profil>.csv` (percentiles) et `mesures/f4_<profil>_graines.csv` (une ligne par partie).
Aucun prix ni aucune valeur du jeu modifié.

| Profil | Biome accessible (10 h / 30 h / 60 h) | Biome le plus loin volé à 10 h | Renaissances à 10 h | Force / vitesse à 10 h | Captures |
|---|---|---|---|---|---|
| Actif | 12 / 12 / 12 | 12 | 16 | 21 / 19 | 14 % |
| Prudent | 12 / 12 / 12 | 12 | 16 | 26 / 30 | 12 % |
| Sans Renaissance | 11 / 12 / 12 | 12 | 0 | 15 / 17 | 14 % |
| Renaissance tardive | 12 / 12 / 12 | 12 | 16 | 26 / 30 | 11 % |
| Sans force ni vitesse | 4 / 4 / 4 | **12** | 16 | 0 / 0 | 16 % |
| Craintif | 12 / 12 / 12 | 12 | 16 | 7 / 21 | 8 % |
| Audacieux | 12 / 12 / 12 | 12 | 16 | 16 / 18 | 15 % |
| Explorateur | 12 / 12 / 12 | 12 | 16 | 21 / 19 | 14 % |
| Équipe (monture) | 12 / 12 / 12 | 12 | 16 | 22 / 17 | 14 % |
| Occasionnel 2 h/jour | 12 / 12 / 12 | 12 | 5 | 21 / 19 | 13 % |
| Soir 1 h/jour | 12 / 12 / 12 | 12 | 1 | 21 / 19 | 11 % |

Taux de réussite : 100 % des graines atteignent le biome 12 à 10 h pour tous les profils, sauf « sans Renaissance »
(biome 12 à 60 h) et « sans force ni vitesse » (0 %). Les percentiles 10, 50 et 90 sont presque toujours égaux.

### Résultat à ne PAS utiliser pour régler l'économie
Ces chiffres ne mesurent pas une progression réaliste. Ils révèlent un **défaut d'équilibrage du jeu**, que le
simulateur reproduit fidèlement :
- Hors de son biome, le gardien est plafonné à 90 % de la vitesse du joueur **sans œuf**
  (`EggService.luau:919`, `GameConfig.Guardian.OutsideBiomeSpeedFactor = 0.9`, PROVISOIRE).
- Un petit œuf (2 kg, 40 % des apparitions) ralentit à peine le joueur, qui finit donc toujours par distancer le
  gardien pendant la longue traversée vers le village.
- Le nid le plus éloigné du gardien (152 studs, mesuré dans Studio) laisse assez d'avance pour sortir du biome avant
  d'être rattrapé, même au biome 12 (gardien à 30,5 studs/s, joueur à 18).
- Conséquence calculée : un joueur **sans aucune amélioration** vole des œufs du biome 12 dès la première heure, d'où
  16 Renaissances en 10 h et l'accès à tous les biomes.

La colonne « biome accessible » utilise encore l'ancienne règle (vitesse ≥ 90 % du gardien avec un œuf de 4,6 kg) :
elle ne correspond plus à ce que le joueur peut réellement voler.

**Non vérifié dans Roblox** : aucun vol au biome 9 (ou 12) avec un profil neuf n'a été filmé. C'est la prochaine
mesure à faire avant toute décision. Aucun réglage n'a été modifié (consigne : pas de valeur économique sans validation).
Pistes à soumettre (non appliquées) : gardien hors biome plafonné sur la vitesse AVEC œuf ; vitesse minimale pour entrer
dans un biome ; nids plus proches du gardien.

Pas de graphique : toutes les courbes seraient plates (biome 12 partout), un graphique n'apporterait rien.

## Problèmes restants
- **F4 / équilibrage : un joueur sans amélioration peut voler au biome 12** (gardien hors biome plafonné sur la vitesse sans œuf). Non vérifié dans Roblox, aucune valeur modifiée.
- F4 : les 100 graines d'un profil donnent presque le même résultat (peu de hasard dans le modèle).
- Onglet « Son » des Réglages : même icône d'étincelles que l'onglet « Effets » (mineur, non corrigé).
- Ultra : 50 FPS entre les 4 bases pleines (objectif 60 non atteint dans ce lieu).
- La bulle du tutoriel est restée dépliée 18 s pendant un trajet sur le profil de charge (non examiné).
- Le profil de test `cq10_charge` (21 dragons de test) apparaît en tête du tableau « Meilleurs récolteurs » de la
  **place privée** (1,0 B) : données de test, à effacer avant toute ouverture de cette place.
- Les 4 vrais joueurs, le téléphone et la tablette restent à mesurer.
- `203785492` : origine à confirmer (plugin de Studio probable).
- Biomes 6, 8 et 9 : décors retirés devant les nids (règle PROVISOIRE) à valider à l'image par l'utilisateur.

## À vérifier dans Roblox Studio par l'utilisateur
- Écouter les 9 ambiances et les bruitages (volumes PROVISOIRES).
- Regarder `animations/*.mp4` : pattes, ailes et queues en mouvement.
- Jouer le tutoriel en volant un œuf puis en se faisant attraper (retour à l'étape 8).
- Comparer les biomes 6, 8 et 9 aux maquettes (décors retirés).

## Différences avec les maquettes
- Grands décors retirés devant les nids et les gardiens (5/0/2/2/6/4/4/2/7 par biome) : la lisibilité du jeu passe
  avant la fidélité exacte aux maquettes (décision PROVISOIRE).
