# Phase 1 — Reproduction du défaut des poursuites DANS ROBLOX (2026-12-14)

Test réel dans Roblox Studio, en mode Play, sur la place privée 106636963352161 (jamais sur le jeu principal).
- Profil de test vierge `ESSAI_p1_poursuite_a_<id>` (attribut `ProfilVierge`, retiré après le test). Aucune amélioration : `upgrades = []`, vitesse 18.
- Code du jeu inchangé (règle actuelle de `EggService.luau:919` : hors de son biome, le gardien va à 0,9 × la vitesse du joueur sans œuf).
- Vol par la vraie invite de proximité (`InputHoldBegin/End`), validé par le serveur (distance ≤ 16).
- Course automatique (`Humanoid:MoveTo`) vers le village. Relevé toutes les 0,5 s : position du joueur, position du gardien et distance horizontale.

Vidéo : `poursuite_reproduction_4_essais.mp4`. L'outil de capture de Studio s'arrête à 30 s, donc la vidéo ne montre que le début. Les relevés couvrent les 4 courses en entier.

## Résultats

| Essai | Biome | Œuf | Vitesse avec l'œuf | Résultat | Durée | Distance minimale |
|---|---|---|---|---|---|---|
| 1 | 9 (gardien 26) | Mythique · Petit | 18,0 | Attrapé au biome 6, **à cause de mon robot de course** | 48 s | 23,9 |
| 2 | 9 | Mythique · Moyen | (non relevée) | Attrapé au biome 6, **même cause** | 48 s | 25,3 |
| 3 | 9 | Cosmique · Demi-grand | plus lente | **Attrapé** au biome 8 (vraie capture) | 25 s | 27,1 |
| 4 | **10** (gardien 27,5) | **Céleste · Petit** | 18,0 | **ÉCHAPPÉ**, œuf sécurisé au village | 134 s | 51,6 |

### Lecture honnête
- **Essais 1 et 2 : pas de capture due aux règles.**
  - Le robot visait la diagonale x ≈ -40. Il s'est bloqué contre une roche du biome 6, `Biome06.Roche` en (-38,6 ; -1600), et est resté immobile à partir de t = 41,9 s.
  - Le gardien l'a alors rattrapé à 16,2 studs/s.
  - Jusqu'au blocage, la distance **augmentait** de 0,6 à 1,8 studs/s : le joueur s'échappait.
  - Les essais 3 et 4 visent le centre du chemin (x = 0) et ne se bloquent plus.
- **Essai 3 : capture normale.** Avec un œuf Demi-grand, le joueur est plus lent que 16,2 studs/s, le gardien le rattrape.
- **Essai 4 : le défaut est reproduit.** Un joueur **sans aucune amélioration** vole un œuf **Céleste** au **biome 10**, puis rentre au village en 134 s.
  - Le gardien poursuit sur **9 biomes**, jusqu'à z = -481.
  - Il perd du terrain tout le temps : la distance passe de 52 à 287. L'écart augmente de 1,8 stud/s, soit exactement 18 − 0,9 × 18.
  - Il ne peut donc jamais rattraper un joueur qui porte un petit œuf.
- La seule protection est le début, dans le biome : le gardien est à 27,5 studs/s, mais il doit d'abord se réveiller (1,4 s) et parcourir 150 studs. Le nid éloigné du gardien est aussi le plus proche du village, et il est donc sans danger.

### Constats secondaires (mesurés)
- Avec un petit œuf, la vitesse affichée reste **18,0**. **Corrigé au contrôle qualité (2026-12-14) : c'est la valeur attendue.** Un petit œuf pèse 2 kg, et la force de départ (5) en compense 5 × 0,5 = 2,5 kg ; le plancher F4 d'un petit œuf est 0. Le « ×0,975 » de PROGRESS/TESTS avait été mesuré **avec un lézard explorateur** (bonus de 5,18 %, réduit de moitié quand on porte un œuf : 1,0259 / 1,0518 = 0,975). Sans explorateur, les vitesses mesurées dans la campagne A suivent la formule au centième près (Moyen 17,055 = 18 × (1 − 1,5 × 0,035) ; Gros 9,495).
- Le gardien d'un biome **quitte son biome** et suit le joueur jusqu'aux portes du village. Il n'y a pas de limite de distance ; seule sa vitesse change.
- La roche `Biome06.Roche` en (-38,6 ; -1600) est **dans** la largeur du chemin, qui fait 70 studs, soit |x| < 35 en comptant le bord. Elle peut bloquer un joueur réel qui coupe en diagonale. C'est à vérifier ; elle reste en place pour l'instant. **Corrigée au contrôle qualité : la roche est maintenant poussée vers l'extérieur du chemin (x ≈ −50,6, à vérifier en jeu).**

## Conclusion
- La règle actuelle permet à un joueur neuf de vider les biomes avancés avec les petits œufs. Le défaut vu dans le simulateur F4 existe bel et bien dans le jeu réel.
- Les variantes de correction seront simulées, puis rejouées dans Roblox **avant** toute application définitive.

## Comparaison des règles DANS ROBLOX (2026-12-14, après-midi)

Test réel dans Roblox Studio, mode Play, place privée, profil `ESSAI_p1_regles_<id>`, Studio en ARRIÈRE-PLAN (pas d'image).
- Variantes ajoutées au jeu sans changer le comportement : `GuardianChase.outsideSpeed` + `GameConfig.Guardian.OutsideRule`
  (défaut **"actuelle"**). Une variante ne s'essaie que dans Studio, par l'attribut `workspace.RegleGardien`.
- Voleur de test du jeu (vrai `EggService.pickUp`, course au centre du chemin), **sans aucune amélioration** :
  vitesse 18 avec l'œuf (petit œuf, aucun ralentissement), nid 3 (le plus proche du village), jour imposé.
- Avant chaque course : gardien immobile dans son repaire depuis 3 s et nid plein. Un premier essai « porte » a été
  **écarté** : le gardien revenait encore de la course précédente et se trouvait entre le voleur et le village.

| Biome | Gardien | Règle | Résultat | Durée | Distance mini | Distances relevées (s : studs) |
|---|---|---|---|---|---|---|
| 10 | 27,5 | actuelle | **ÉCHAPPÉ** (village) | 135 s | 60 | 0:144 10:65 20:82 … 130:278 |
| 10 | 27,5 | porte ×1,2 | attrapé au biome 9 | 18 s | 25 | 0:144 10:53 |
| 10 | 27,5 | dégressif | attrapé au biome 9 | 12 s | 25 | 0:144 10:42 |
| 10 | 27,5 | endurance 40 s | attrapé au biome 9 | 12 s | 26 | 0:144 10:39 |
| 3 | 17 | porte ×1,2 | **ÉCHAPPÉ** | 34 s | 110 | 0:143 5:110 … 30:133 (s'éloigne) |
| 4 | 18,5 | porte ×1,2 | **ÉCHAPPÉ** (de justesse) | 49 s | 82 | 0:143 5:109 … 45:84 (se rapproche de 0,5/s) |
| 5 | 20 | porte ×1,2 | attrapé au biome 2 | 44 s | 21 | 0:143 5:104 … 40:29 |

Lecture :
- Les trois variantes ferment la faille : un joueur neuf ne ramène plus un œuf du biome 10.
- Avec « porte », un joueur neuf réussit jusqu'au biome 4 et échoue au biome 5 : c'est exactement la frontière donnée
  par la simulation (« 4 biomes accessibles au début »). Plus loin, il faut de la vitesse (améliorations, Renaissances).
- Une seule course par cas, un seul type d'œuf (petit) : ce sont des preuves de principe, pas des statistiques.
- Pas de vidéo de ces courses : Studio n'était pas au premier plan (accord demandé dans le rapport).
- Rien n'est appliqué : `OutsideRule` reste "actuelle" tant que l'utilisateur et ChatGPT n'ont pas choisi.
