# Arène — résultats du réglage v2 (PROVISOIRE)

Fichier GÉNÉRÉ par `simulation/experiences_v2.py` (ne pas éditer). Mode : complet. Graines fixes. Données : DRAGON_DATABASE.json, MUTATIONS.json.

## 1. Contrôle : v1 recalculée (doit redonner les chiffres de RESULTATS.md, §E2b_v1)

v1 : Hydre 37.8 %, Astral 62.5 %, Raie 60.3 %, Néant 32.5 %.

## 2. Réglage v2 — kits purs (équilibre intrinsèque des familles et des éléments)

### Kits purs v2 (12 familles × 14 éléments, statistiques de base identiques, 13944 manches)

| Famille | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Cristallin | 53.1 % | 2324 |  |
| Draconet | 52.1 % | 2324 |  |
| Plume | 51.3 % | 2324 |  |
| Spectral | 51.0 % | 2324 |  |
| Behemoth | 50.2 % | 2324 |  |
| Serpentin | 49.8 % | 2324 |  |
| Hydre | 49.5 % | 2324 |  |
| Raie | 49.2 % | 2324 |  |
| Amphiptere | 48.7 % | 2324 |  |
| Wyverne | 48.6 % | 2324 |  |
| Quadrupede | 48.5 % | 2324 |  |
| Astral | 48.0 % | 2324 |  |

| Élément | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Terre | 54.8 % | 1992 |  |
| Vent | 53.7 % | 1992 |  |
| Eau | 53.2 % | 1992 |  |
| Poison | 52.9 % | 1992 |  |
| Cristal | 52.4 % | 1992 |  |
| Cosmos | 52.4 % | 1992 |  |
| Foudre | 50.5 % | 1992 |  |
| Lumiere | 50.0 % | 1992 |  |
| Feu | 49.7 % | 1992 |  |
| Neant | 47.3 % | 1992 |  |
| Metal | 46.1 % | 1992 |  |
| Nature | 46.0 % | 1992 |  |
| Glace | 45.9 % | 1992 |  |
| Tenebres | 45.0 % | 1992 |  |

Hors de 45-55 % : aucun.

## 3. Mode CLASSÉ normalisé (v2) — catalogue réel, toutes les paires

Statistiques = kit famille + élément seulement (R = 1, mutation, niveau et espèce ignorés).

### Catalogue réel — classe_v2 (8556 manches, durée moyenne 24.5 s)

| Famille | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Draconet | 53.9 % | 1104 |  |
| Cristallin | 52.0 % | 1104 |  |
| Hydre | 52.0 % | 1656 |  |
| Spectral | 51.6 % | 920 |  |
| Behemoth | 51.6 % | 2024 |  |
| Raie | 51.1 % | 1288 |  |
| Plume | 50.5 % | 1656 |  |
| Wyverne | 49.3 % | 1840 |  |
| Quadrupede | 47.5 % | 1656 |  |
| Amphiptere | 47.3 % | 736 |  |
| Serpentin | 47.2 % | 2024 |  |
| Astral | 46.7 % | 1104 |  |

| Élément | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Feu | 54.1 % | 2024 |  |
| Foudre | 52.7 % | 1288 |  |
| Nature | 52.3 % | 2024 |  |
| Tenebres | 52.1 % | 920 |  |
| Metal | 51.8 % | 552 |  |
| Poison | 50.9 % | 920 |  |
| Neant | 50.7 % | 1104 |  |
| Lumiere | 50.5 % | 1472 |  |
| Cristal | 49.9 % | 920 |  |
| Glace | 49.9 % | 1472 |  |
| Eau | 49.5 % | 736 |  |
| Vent | 46.1 % | 736 |  |
| Cosmos | 44.4 % | 1656 |  |
| Terre | 43.1 % | 1288 |  |

| Rareté | Taux de victoire | Manches |
|---|---|---|
| Commun | 50.5 % | 2760 |
| Peu commun | 49.1 % | 2208 |
| Rare | 50.6 % | 2208 |
| Épique | 52.4 % | 1840 |
| Légendaire | 49.8 % | 1840 |
| Mythique | 50.7 % | 1472 |
| Divin | 51.4 % | 1104 |
| Cosmique | 46.8 % | 1104 |
| Céleste | 49.4 % | 920 |
| Transcendant | 47.7 % | 736 |
| Secret | 49.8 % | 552 |
| Primordial | 45.7 % | 368 |

Alertes (familles 44-56 %, éléments 42-58 %) : aucune.

Dragons Commun/Peu commun/Rare : **50.1 %** ; dragons Mythique et au-dessus : **49.2 %** (écart dû uniquement à la répartition des familles et des éléments dans le catalogue).

| Compétence du joueur au Commun | contre Primordial piloté à 0,5 |
|---|---|
| 0.1 | 23.5 % |
| 0.3 | 34.3 % |
| 0.5 | 47.3 % |
| 0.7 | 60.5 % |
| 0.9 | 73.5 % |

## 4. Mode AMICAL (v2 : alpha 0,02, sans variation d'espèce) — toutes les paires

### Catalogue réel — amical_v2_toutes (8556 manches, durée moyenne 24.7 s)

| Famille | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Spectral | 59.1 % | 920 | **HORS PLAGE** |
| Hydre | 55.2 % | 1656 |  |
| Astral | 54.5 % | 1104 |  |
| Cristallin | 53.7 % | 1104 |  |
| Behemoth | 51.1 % | 2024 |  |
| Plume | 51.0 % | 1656 |  |
| Serpentin | 48.2 % | 2024 |  |
| Raie | 47.9 % | 1288 |  |
| Quadrupede | 47.4 % | 1656 |  |
| Wyverne | 47.1 % | 1840 |  |
| Amphiptere | 44.6 % | 736 |  |
| Draconet | 41.1 % | 1104 | **HORS PLAGE** |

| Élément | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Neant | 59.5 % | 1104 | **HORS PLAGE** |
| Tenebres | 57.6 % | 920 |  |
| Lumiere | 54.4 % | 1472 |  |
| Cristal | 54.0 % | 920 |  |
| Cosmos | 53.7 % | 1656 |  |
| Feu | 52.2 % | 2024 |  |
| Foudre | 51.5 % | 1288 |  |
| Metal | 49.1 % | 552 |  |
| Poison | 48.5 % | 920 |  |
| Nature | 48.3 % | 2024 |  |
| Glace | 47.6 % | 1472 |  |
| Eau | 40.2 % | 736 | **HORS PLAGE** |
| Terre | 38.0 % | 1288 | **HORS PLAGE** |
| Vent | 38.0 % | 736 | **HORS PLAGE** |

| Rareté | Taux de victoire | Manches |
|---|---|---|
| Commun | 36.7 % | 2760 |
| Peu commun | 43.9 % | 2208 |
| Rare | 48.1 % | 2208 |
| Épique | 52.6 % | 1840 |
| Légendaire | 53.0 % | 1840 |
| Mythique | 55.9 % | 1472 |
| Divin | 57.8 % | 1104 |
| Cosmique | 54.3 % | 1104 |
| Céleste | 57.7 % | 920 |
| Transcendant | 58.9 % | 736 |
| Secret | 60.0 % | 552 |
| Primordial | 57.6 % | 368 |

Alertes (familles 44-56 %, éléments 42-58 %) : Spectral 59.1 %, Draconet 41.1 %, Neant 59.5 %, Eau 40.2 %, Terre 38.0 %, Vent 38.0 %

## 5. Mode AMICAL v2 — même mesure que la v1 (duels entre dragons de MÊME rareté seulement)

Mesure pessimiste : elle fait surtout jouer des dragons rares entre eux (Astral : 6 dragons, Néant : 6) ; l'élément Néant y rencontre surtout Cosmos (Cosmique : 4 Cosmos pour 1 Néant ; Primordial : Alpha Draconis Cosmos contre Omega Draconis Néant).

### Catalogue réel — amical_v2_meme_rarete (2430 manches, durée moyenne 25.2 s)

| Famille | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Spectral | 55.6 % | 144 |  |
| Hydre | 52.5 % | 402 |  |
| Astral | 51.9 % | 132 |  |
| Draconet | 51.5 % | 486 |  |
| Amphiptere | 51.5 % | 234 |  |
| Cristallin | 50.9 % | 270 |  |
| Behemoth | 50.7 % | 612 |  |
| Plume | 50.4 % | 474 |  |
| Wyverne | 50.4 % | 594 |  |
| Quadrupede | 49.3 % | 516 |  |
| Raie | 47.2 % | 426 |  |
| Serpentin | 45.2 % | 570 |  |

| Élément | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Cosmos | 56.1 % | 204 |  |
| Nature | 55.8 % | 714 |  |
| Tenebres | 54.4 % | 192 |  |
| Feu | 54.0 % | 630 |  |
| Metal | 53.0 % | 186 |  |
| Lumiere | 50.0 % | 318 |  |
| Foudre | 49.9 % | 396 |  |
| Glace | 49.5 % | 462 |  |
| Cristal | 48.9 % | 234 |  |
| Poison | 46.9 % | 306 |  |
| Eau | 46.4 % | 288 |  |
| Terre | 44.2 % | 504 |  |
| Vent | 43.3 % | 300 |  |
| Neant | 34.9 % | 126 | **HORS PLAGE** |

Alertes (familles 44-56 %, éléments 42-58 %) : Neant 34.9 %

## 6. Essai écarté : variation d'espèce divisée par deux (/120 et /80) au lieu de supprimée

### Catalogue réel — amical_essai_demi_espece_meme_rarete (2430 manches, durée moyenne 25.1 s)

| Famille | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Astral | 56.8 % | 132 | **HORS PLAGE** |
| Plume | 56.2 % | 474 | **HORS PLAGE** |
| Amphiptere | 56.2 % | 234 | **HORS PLAGE** |
| Raie | 52.9 % | 426 |  |
| Spectral | 51.4 % | 144 |  |
| Wyverne | 51.3 % | 594 |  |
| Behemoth | 48.6 % | 612 |  |
| Hydre | 48.3 % | 402 |  |
| Draconet | 47.9 % | 486 |  |
| Quadrupede | 47.4 % | 516 |  |
| Serpentin | 46.1 % | 570 |  |
| Cristallin | 45.0 % | 270 |  |

| Élément | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Nature | 57.0 % | 714 |  |
| Cosmos | 56.4 % | 204 |  |
| Lumiere | 55.3 % | 318 |  |
| Poison | 53.3 % | 306 |  |
| Feu | 52.9 % | 630 |  |
| Vent | 50.2 % | 300 |  |
| Metal | 50.0 % | 186 |  |
| Glace | 47.8 % | 462 |  |
| Cristal | 47.0 % | 234 |  |
| Tenebres | 46.4 % | 192 |  |
| Foudre | 45.6 % | 396 |  |
| Eau | 44.1 % | 288 |  |
| Terre | 43.6 % | 504 |  |
| Neant | 35.7 % | 126 | **HORS PLAGE** |

Alertes : Astral 56.8 %, Plume 56.2 %, Amphiptere 56.2 %, Neant 35.7 %

_Durée de calcul : 145 s._
