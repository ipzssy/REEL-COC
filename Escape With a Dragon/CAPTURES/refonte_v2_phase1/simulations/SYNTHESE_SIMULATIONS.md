# Phase 1 — Simulations de progression (SIMULATIONS, pas des tests réels)

Généré à partir des CSV de ce dossier (`tools/analyse_phase1.luau`, `tools/prix_phase1.luau`). 15 joueurs simulés par profil et par configuration, chacun avec son propre hasard (habileté, temps de recherche, durée des sessions). Les nombres sont des **médianes**, entre parenthèses l'écart **p10–p90** (8 joueurs sur 10 sont dans cet intervalle). Le temps est du **temps de jeu** (hors ligne exclu). Aucun Robux, aucun achat payant.

Simulateur unifié : **une seule règle** d'accès aux biomes, la même poursuite que pour les vols (fin de l'ancien « 90 % » séparé). « Biome accessible » = biome le plus lointain où un œuf Moyen réussit au moins une fois sur deux. « Stagnation » = plus de 10 min de jeu sans achat, éclosion, Renaissance ni vol réussi (seuil PROVISOIRE).

## Configurations comparées

- `actuelle_E0` : Règle actuelle (min(g ; 0,9 × vitesse sans œuf)), Renaissances actuelles
- `porte12_E0` : « Porte » : hors biome, 1,2 × vitesse AVEC l'œuf ; Renaissances actuelles
- `endurance40_E0` : « Endurance » : pleine vitesse 40 s hors biome, puis abandon
- `degressif_E0` : « Dégressif » : vitesse du gardien du biome traversé
- `porte12_E1` : « Porte » + Renaissances plus chères (croissance min. 1,6)
- `porte12_E2` : « Porte » + Renaissances plus chères (croissance min. 2,0)

## Vue d'ensemble (médianes)

### Profil de base

| Configuration | Biome accessible 15 min / 1 h / 5 h / 10 h | Renaissances 1 h / 10 h / 50 h | Revenu/min à 15 min / 1 h | Plus longue stagnation à 5 h / 50 h |
|---|---|---|---|---|
| `actuelle_E0` | 12 / 12 / 12 / 12 | 0 / 16 / 49 | 45 / 45 | 183 min / 183 min |
| `porte12_E0` | 4 / 5 / 10 / 12 | 1 / 9 / 46 | 787 / 7589 | 16 min / 58 min |
| `endurance40_E0` | 5 / 5 / 12 / 12 | 1 / 9 / 45 | 825 / 7218 | 27 min / 68 min |
| `degressif_E0` | 6 / 10 / 12 / 12 | 2 / 13 / 49 | 601 / 25 k | 58 min / 88 min |
| `porte12_E1` | 4 / 5 / 10 / 12 | 1 / 7 / 14 | 787 / 7589 | 21 min / 164 min |
| `porte12_E2` | 4 / 5 / 10 / 12 | 1 / 7 / 13 | 787 / 7589 | 21 min / 192 min |

### Explorateur

| Configuration | Biome accessible 15 min / 1 h / 5 h / 10 h | Renaissances 1 h / 10 h / 50 h | Revenu/min à 15 min / 1 h | Plus longue stagnation à 5 h / 50 h |
|---|---|---|---|---|
| `actuelle_E0` | 12 / 12 / 12 / 12 | 0 / 16 / 49 | 45 / 45 | 192 min / 192 min |
| `porte12_E0` | 5 / 7 / 12 / 12 | 1 / 10 / 46 | 742 / 9893 | 27 min / 64 min |
| `endurance40_E0` | 5 / 9 / 12 / 12 | 1 / 12 / 48 | 582 / 18 k | 49 min / 68 min |
| `degressif_E0` | 7 / 11 / 12 / 12 | 1 / 14 / 49 | 45 / 25 k | 65 min / 76 min |
| `porte12_E1` | 5 / 7 / 12 / 12 | 1 / 8 / 15 | 742 / 9893 | 40 min / 160 min |
| `porte12_E2` | 5 / 7 / 12 / 12 | 1 / 8 / 14 | 742 / 9893 | 39 min / 167 min |

### Occasionnel (45 min à 2 h par jour)

| Configuration | Biome accessible 15 min / 1 h / 5 h / 10 h | Renaissances 1 h / 10 h / 50 h | Revenu/min à 15 min / 1 h | Plus longue stagnation à 5 h / 50 h |
|---|---|---|---|---|
| `actuelle_E0` | 12 / 12 / 12 / 12 | 0 / 4 / 48 | 45 / 45 | 58 min / 58 min |
| `porte12_E0` | 4 / 4 / 6 / 9 | 1 / 5 / 32 | 695 / 5966 | 2 min / 2 min |
| `endurance40_E0` | 4 / 5 / 10 / 12 | 1 / 4 / 43 | 767 / 7083 | 4 min / 6 min |
| `degressif_E0` | 6 / 9 / 12 / 12 | 2 / 4 / 50 | 650 / 16 k | 12 min / 22 min |
| `porte12_E1` | 4 / 4 / 6 / 9 | 1 / 5 / 17 | 695 / 5966 | 2 min / 70 min |
| `porte12_E2` | 4 / 4 / 6 / 9 | 1 / 5 / 16 | 695 / 5966 | 2 min / 70 min |

## Détail aux 11 points demandés

Colonnes : argent gagné en tout · revenu par minute · dragons · améliorations achetées · niveau de vitesse · lézards · emplacements · biome accessible · biome le plus lointain volé · Renaissances · objectif le plus fréquent · plus longue stagnation (min).

### `actuelle_E0` — base

| Temps de jeu | Gagné | Revenu/min | Dragons | Amél. | Vitesse | Lézards | Empl. | Biome acc. | Biome volé | Renaissances | Objectif | Stagn. max |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 min | 35 | 41 | 1 | 0 | 0 | 1 | 2 | 12 (9–12) | 0 | 0 | Speed dragon (100%) | 1 |
| 5 min | 181 | 45 | 1 | 0 | 0 | 1 | 2 | 12 (9–12) | 0 | 0 | emplacement (73%) | 2 |
| 10 min | 412 | 45 | 1 | 0 | 0 | 1 | 3 | 12 (9–12) | 11 | 0 | Speed dragon (87%) | 3 |
| 15 min | 643 | 45 | 1 | 0 | 0 | 1 | 3 | 12 (9–12) | 12 | 0 | Speed dragon (93%) | 7 |
| 30 min | 1336 | 45 | 1 | 0 | 0 | 1 | 3 | 12 (9–12) | 12 | 0 | Speed dragon (93%) | 9 |
| 1 h | 2684 | 45 | 1 | 0 | 0 | 1 | 3 | 12 (9–12) | 12 | 0 | Speed dragon (93%) | 32 |
| 2 h | 5379 | 45 | 1 | 0 | 0 | 1 | 3 | 12 (9–12) | 12 | 0 | Speed dragon (93%) | 92 |
| 5 h | 656.4 M | 20.8 M | 3 | 52 | 16 | 3 | 14 | 12 | 12 | 5 (1–8) | Level dragon (40%) | 183 |
| 10 h | 49.3 G | 368.3 M | 7 | 75 | 20 | 4 | 21 | 12 | 12 | 16 (15–19) | emplacement (47%) | 183 |
| 25 h | 1785.0 G | 3.5 G | 16 | 110 | 29 | 8 | 21 | 12 | 12 | 30 (27–35) | Speed dragon (40%) | 183 |
| 50 h | 13870.0 G | 13.3 G | 24 | 122 | 30 | 10 | 21 | 12 | 12 | 49 (45–52) | Renaissance (73%) | 183 |

### `actuelle_E0` — explorateur

| Temps de jeu | Gagné | Revenu/min | Dragons | Amél. | Vitesse | Lézards | Empl. | Biome acc. | Biome volé | Renaissances | Objectif | Stagn. max |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 min | 35 | 41 | 1 | 0 | 0 | 1 | 2 | 12 | 0 | 0 | Speed dragon (100%) | 1 |
| 5 min | 181 | 45 | 1 | 0 | 0 | 1 | 2 | 12 | 0 | 0 | emplacement (93%) | 2 |
| 10 min | 412 | 45 | 1 | 0 | 0 | 1 | 3 | 12 | 12 | 0 | Speed dragon (80%) | 3 |
| 15 min | 643 | 45 | 1 | 0 | 0 | 1 | 3 | 12 | 12 | 0 | Speed dragon (93%) | 7 |
| 30 min | 1336 | 45 | 1 | 0 | 0 | 1 | 3 | 12 | 12 | 0 | Speed dragon (93%) | 9 |
| 1 h | 2684 | 45 | 1 | 0 | 0 | 1 | 3 | 12 | 12 | 0 | Speed dragon (93%) | 39 |
| 2 h | 5379 | 45 | 1 | 0 | 0 | 1 | 3 | 12 | 12 | 0 | Speed dragon (93%) | 98 |
| 5 h | 492.3 M | 23.2 M | 3 | 52 | 16 | 3 | 12 | 12 | 12 | 5 (1–7) | emplacement (40%) | 192 |
| 10 h | 54.4 G | 439.8 M | 7 | 72 | 19 | 4 | 21 | 12 | 12 | 16 (15–19) | Renaissance (40%) | 192 |
| 25 h | 1495.0 G | 3.7 G | 16 | 107 | 28 | 8 | 20 | 12 | 12 | 31 (28–37) | emplacement (47%) | 192 |
| 50 h | 14780.0 G | 11.8 G | 24 | 119 | 30 | 10 | 21 | 12 | 12 | 49 (47–53) | Renaissance (87%) | 192 |

### `actuelle_E0` — occasionnel

| Temps de jeu | Gagné | Revenu/min | Dragons | Amél. | Vitesse | Lézards | Empl. | Biome acc. | Biome volé | Renaissances | Objectif | Stagn. max |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 min | 35 | 41 | 1 | 0 | 0 | 1 | 2 | 12 (5–12) | 0 | 0 | Speed dragon (93%) | 1 |
| 5 min | 181 | 45 | 1 | 0 | 0 | 1 | 2 | 12 (5–12) | 0 | 0 | emplacement (73%) | 2 |
| 10 min | 412 | 45 | 1 | 0 | 0 | 1 | 3 | 12 (5–12) | 11 | 0 | Speed dragon (80%) | 3 |
| 15 min | 643 | 45 | 1 | 0 | 0 | 1 | 3 | 12 (5–12) | 11 | 0 | Speed dragon (80%) | 6 |
| 30 min | 1336 | 45 | 1 | 0 | 0 | 1 | 3 | 12 (5–12) | 12 | 0 | Speed dragon (80%) | 10 |
| 1 h | 2684 | 45 | 1 | 0 | 0 | 1 | 3 | 12 (6–12) | 12 | 0 (0–1) | Speed dragon (73%) | 32 |
| 2 h | 40.0 M | 2.1 M | 4 | 23 | 4 | 3 | 6 | 12 (7–12) | 12 | 0 (0–1) | OrbSellValue (33%) | 58 |
| 5 h | 19.2 G | 45.2 M | 10 | 56 | 16 | 4 | 9 | 12 (8–12) | 12 | 1 (0–3) | Level dragon (40%) | 58 |
| 10 h | 228.4 G | 267.4 M | 22 | 74 | 19 | 7 | 16 | 12 (9–12) | 12 | 4 (1–5) | Level dragon (60%) | 58 |
| 25 h | 7493.0 G | 3.6 G | 24 | 107 | 29 | 10 | 21 | 12 | 12 | 13 (8–15) | Level dragon (47%) | 58 |
| 50 h | 135300.0 G | 24.6 G | 24 | 117 | 30 | 10 | 14 | 12 | 12 | 48 (31–53) | emplacement (67%) | 58 |

### `porte12_E0` — base

| Temps de jeu | Gagné | Revenu/min | Dragons | Amél. | Vitesse | Lézards | Empl. | Biome acc. | Biome volé | Renaissances | Objectif | Stagn. max |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 min | 35 | 41 | 1 | 0 | 0 | 1 | 2 | 4 (3–5) | 1 | 0 | Speed dragon (100%) | 1 |
| 5 min | 465 | 204 | 5 | 0 | 0 | 1 | 2 | 4 (3–5) | 1 | 0 | emplacement (33%) | 1 |
| 10 min | 1699 | 336 | 9 | 1 | 0 | 1 | 3 | 4 (3–5) | 1 | 0 | lézard actif (60%) | 1 |
| 15 min | 4972 | 787 | 13 | 5 | 0 | 2 | 5 | 4 (3–5) | 1 | 0 | Level dragon (33%) | 1 |
| 30 min | 22 k | 1469 | 24 | 7 | 0 | 2 | 6 | 4 (3–5) | 1 | 0 (0–1) | Renaissance (87%) | 2 |
| 1 h | 177 k | 7589 | 24 | 12 | 1 | 3 | 8 | 5 (3–5) | 2 | 1 | Renaissance (80%) | 2 |
| 2 h | 1.6 M | 45 k | 24 | 28 | 6 | 3 | 10 | 6 (4–9) | 6 | 2 (2–3) | Renaissance (60%) | 5 |
| 5 h | 68.3 M | 1.0 M | 24 | 52 | 16 | 5 | 14 | 10 (7–12) | 11 | 5 (4–6) | Level dragon (60%) | 16 |
| 10 h | 5.4 G | 44.3 M | 24 | 90 | 25 | 8 | 18 | 12 (10–12) | 12 | 9 (8–11) | Speed dragon (33%) | 34 |
| 25 h | 567.5 G | 1.6 G | 24 | 112 | 28 | 9 | 18 | 12 | 12 | 23 (17–26) | emplacement (47%) | 47 |
| 50 h | 11010.0 G | 11.1 G | 24 | 120 | 30 | 10 | 21 | 12 | 12 | 46 (40–50) | Renaissance (47%) | 58 |

### `porte12_E0` — explorateur

| Temps de jeu | Gagné | Revenu/min | Dragons | Amél. | Vitesse | Lézards | Empl. | Biome acc. | Biome volé | Renaissances | Objectif | Stagn. max |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 min | 35 | 41 | 1 | 0 | 0 | 1 | 2 | 5 (4–5) | 0 | 0 | Speed dragon (100%) | 1 |
| 5 min | 385 | 195 | 2 | 0 | 0 | 1 | 2 | 5 (4–5) | 5 | 0 | Level dragon (40%) | 2 |
| 10 min | 1709 | 394 | 3 | 0 | 0 | 1 | 3 | 5 (4–5) | 5 | 0 | lézard actif (53%) | 2 |
| 15 min | 4564 | 742 | 5 | 3 | 0 | 2 | 4 | 5 (4–5) | 5 | 0 | Level dragon (33%) | 2 |
| 30 min | 23 k | 1654 | 9 | 7 | 0 | 2 | 6 | 5 (4–6) | 5 | 0 | Renaissance (73%) | 3 |
| 1 h | 211 k | 9893 | 15 | 19 | 6 | 3 | 8 | 7 (4–9) | 7 | 1 (1–2) | Renaissance (73%) | 5 |
| 2 h | 2.3 M | 97 k | 19 | 35 | 12 | 4 | 12 | 9 (7–10) | 9 | 3 (2–4) | Renaissance (53%) | 16 |
| 5 h | 238.1 M | 3.6 M | 22 | 61 | 19 | 6 | 14 | 12 (10–12) | 11 | 6 (6–7) | Level dragon (33%) | 27 |
| 10 h | 9.7 G | 142.8 M | 24 | 91 | 25 | 8 | 18 | 12 | 12 | 10 (9–12) | Level dragon (53%) | 43 |
| 25 h | 1038.0 G | 2.4 G | 24 | 114 | 28 | 10 | 17 | 12 | 12 | 25 (23–28) | emplacement (60%) | 51 |
| 50 h | 9366.0 G | 10.2 G | 24 | 119 | 30 | 10 | 21 | 12 | 12 | 46 (45–51) | emplacement (53%) | 64 |

### `porte12_E0` — occasionnel

| Temps de jeu | Gagné | Revenu/min | Dragons | Amél. | Vitesse | Lézards | Empl. | Biome acc. | Biome volé | Renaissances | Objectif | Stagn. max |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 min | 35 | 41 | 1 | 0 | 0 | 1 | 2 | 4 (3–4) | 1 | 0 | Speed dragon (100%) | 1 |
| 5 min | 477 | 205 | 5 | 0 | 0 | 1 | 3 | 4 (3–4) | 1 | 0 | emplacement (47%) | 1 |
| 10 min | 1692 | 362 | 9 | 1 | 0 | 1 | 3 | 4 (3–4) | 1 | 0 | lézard actif (53%) | 1 |
| 15 min | 4808 | 695 | 13 | 5 | 0 | 2 | 5 | 4 (3–4) | 1 | 0 | Level dragon (27%) | 1 |
| 30 min | 21 k | 1562 | 24 | 7 | 0 | 2 | 6 | 4 (3–4) | 1 | 0 (0–1) | Renaissance (87%) | 2 |
| 1 h | 205 k | 5966 | 24 | 11 | 1 | 3 | 8 | 4 (3–4) | 1 | 1 | Renaissance (47%) | 2 |
| 2 h | 11.1 M | 23 k | 24 | 18 | 3 | 3 | 9 | 5 (4–7) | 5 | 2 (2–3) | Level dragon (60%) | 2 |
| 5 h | 79.5 M | 90 k | 24 | 31 | 6 | 4 | 12 | 6 (5–9) | 6 | 4 (3–4) | Level dragon (60%) | 2 |
| 10 h | 1.3 G | 2.2 M | 24 | 54 | 16 | 6 | 16 | 9 (7–12) | 9 | 5 (4–5) | Level dragon (67%) | 2 |
| 25 h | 598.2 G | 508.3 M | 24 | 94 | 28 | 9 | 20 | 12 (11–12) | 12 | 8 (6–10) | Level dragon (47%) | 2 |
| 50 h | 49140.0 G | 14.2 G | 24 | 111 | 30 | 10 | 13 | 12 | 12 | 32 (19–44) | emplacement (73%) | 2 |

Les tableaux détaillés des 4 autres configurations sont dans les CSV (`<config>_<profil>.csv`), une ligne par point, avec p10, médiane et p90 de chaque valeur ; `_graines.csv` donne chaque joueur simulé.

