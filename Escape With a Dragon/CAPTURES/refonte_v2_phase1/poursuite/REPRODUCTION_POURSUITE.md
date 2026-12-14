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
- Avec un petit œuf, la vitesse affichée reste **18,0** : aucun ralentissement visible, au lieu du ×0,975 prévu.
- Le gardien d'un biome **quitte son biome** et suit le joueur jusqu'aux portes du village. Il n'y a pas de limite de distance ; seule sa vitesse change.
- La roche `Biome06.Roche` en (-38,6 ; -1600) est **dans** la largeur du chemin, qui fait 70 studs, soit |x| < 35 en comptant le bord. Elle peut bloquer un joueur réel qui coupe en diagonale. C'est à vérifier ; elle reste en place pour l'instant.

## Conclusion
- La règle actuelle permet à un joueur neuf de vider les biomes avancés avec les petits œufs. Le défaut vu dans le simulateur F4 existe bel et bien dans le jeu réel.
- Les variantes de correction seront simulées, puis rejouées dans Roblox **avant** toute application définitive.
