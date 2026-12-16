# Arène — résultats du réglage v2 (PROVISOIRE)

Fichier GÉNÉRÉ par `simulation/experiences_v2.py` (ne pas éditer). Mode : RAPIDE. Graines fixes. Données : DRAGON_DATABASE.json, MUTATIONS.json.

## 1. Contrôle : v1 recalculée (doit redonner les chiffres de RESULTATS.md, §E2b_v1)

v1 : Hydre 37.3 %, Astral 59.1 %, Raie 53.9 %, Néant 38.1 %.

## 2. Réglage v2 — kits purs (équilibre intrinsèque des familles et des éléments)

### Kits purs v2 (12 familles × 14 éléments, statistiques de base identiques, 4648 manches)

| Famille | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Plume | 53.5 % | 776 |  |
| Cristallin | 52.8 % | 774 |  |
| Raie | 51.7 % | 774 |  |
| Spectral | 50.6 % | 774 |  |
| Astral | 49.9 % | 776 |  |
| Wyverne | 49.6 % | 774 |  |
| Hydre | 49.6 % | 774 |  |
| Quadrupede | 49.1 % | 776 |  |
| Draconet | 49.0 % | 774 |  |
| Behemoth | 48.7 % | 776 |  |
| Amphiptere | 47.9 % | 774 |  |
| Serpentin | 47.5 % | 774 |  |

| Élément | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Terre | 55.6 % | 664 | **HORS PLAGE** |
| Vent | 53.0 % | 664 |  |
| Poison | 52.9 % | 664 |  |
| Eau | 52.5 % | 664 |  |
| Cosmos | 51.9 % | 664 |  |
| Cristal | 51.6 % | 664 |  |
| Feu | 51.4 % | 664 |  |
| Foudre | 50.8 % | 664 |  |
| Neant | 48.3 % | 664 |  |
| Lumiere | 48.3 % | 664 |  |
| Glace | 47.4 % | 664 |  |
| Metal | 46.6 % | 664 |  |
| Tenebres | 45.9 % | 664 |  |
| Nature | 43.8 % | 664 | **HORS PLAGE** |

Hors de 45-55 % : Terre 55.6 %, Nature 43.8 %

## 3. Mode CLASSÉ normalisé (v2) — catalogue réel, toutes les paires

Statistiques = kit famille + élément seulement (R = 1, mutation, niveau et espèce ignorés).

### Catalogue réel — classe_v2 (8556 manches, durée moyenne 24.6 s)

| Famille | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Draconet | 53.9 % | 1104 |  |
| Cristallin | 52.4 % | 1104 |  |
| Spectral | 52.1 % | 920 |  |
| Hydre | 51.7 % | 1656 |  |
| Behemoth | 51.7 % | 2024 |  |
| Raie | 51.2 % | 1288 |  |
| Plume | 50.1 % | 1656 |  |
| Wyverne | 49.8 % | 1840 |  |
| Quadrupede | 47.7 % | 1656 |  |
| Astral | 47.1 % | 1104 |  |
| Amphiptere | 46.9 % | 736 |  |
| Serpentin | 46.5 % | 2024 |  |

| Élément | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Feu | 54.2 % | 2024 |  |
| Foudre | 52.8 % | 1288 |  |
| Tenebres | 52.4 % | 920 |  |
| Metal | 51.8 % | 552 |  |
| Neant | 51.0 % | 1104 |  |
| Poison | 51.0 % | 920 |  |
| Nature | 50.6 % | 2024 |  |
| Cristal | 50.5 % | 920 |  |
| Lumiere | 50.4 % | 1472 |  |
| Eau | 49.3 % | 736 |  |
| Glace | 49.0 % | 1472 |  |
| Vent | 46.1 % | 736 |  |
| Terre | 45.4 % | 1288 |  |
| Cosmos | 44.7 % | 1656 |  |

| Rareté | Taux de victoire | Manches |
|---|---|---|
| Commun | 50.7 % | 2760 |
| Peu commun | 48.7 % | 2208 |
| Rare | 50.7 % | 2208 |
| Épique | 52.3 % | 1840 |
| Légendaire | 49.8 % | 1840 |
| Mythique | 50.7 % | 1472 |
| Divin | 50.9 % | 1104 |
| Cosmique | 47.0 % | 1104 |
| Céleste | 49.8 % | 920 |
| Transcendant | 47.8 % | 736 |
| Secret | 50.4 % | 552 |
| Primordial | 45.9 % | 368 |

Alertes (familles 44-56 %, éléments 42-58 %) : aucune.

Dragons Commun/Peu commun/Rare : **50.1 %** ; dragons Mythique et au-dessus : **49.3 %** (écart dû uniquement à la répartition des familles et des éléments dans le catalogue).

| Compétence du joueur au Commun | contre Primordial piloté à 0,5 |
|---|---|
| 0.1 | 21.7 % |
| 0.3 | 27.9 % |
| 0.5 | 43.3 % |
| 0.7 | 59.6 % |
| 0.9 | 77.1 % |

## 4. Mode AMICAL (v2 : alpha 0,02, sans variation d'espèce) — toutes les paires

### Catalogue réel — amical_v2_toutes (8556 manches, durée moyenne 24.7 s)

| Famille | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Spectral | 59.1 % | 920 | **HORS PLAGE** |
| Hydre | 55.0 % | 1656 |  |
| Astral | 55.0 % | 1104 |  |
| Cristallin | 54.5 % | 1104 |  |
| Behemoth | 51.2 % | 2024 |  |
| Plume | 50.2 % | 1656 |  |
| Quadrupede | 47.8 % | 1656 |  |
| Raie | 47.7 % | 1288 |  |
| Wyverne | 47.2 % | 1840 |  |
| Serpentin | 47.2 % | 2024 |  |
| Amphiptere | 44.2 % | 736 |  |
| Draconet | 42.3 % | 1104 | **HORS PLAGE** |

| Élément | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Neant | 59.7 % | 1104 | **HORS PLAGE** |
| Tenebres | 57.5 % | 920 |  |
| Cristal | 54.7 % | 920 |  |
| Lumiere | 54.5 % | 1472 |  |
| Cosmos | 54.0 % | 1656 |  |
| Feu | 52.5 % | 2024 |  |
| Foudre | 51.4 % | 1288 |  |
| Metal | 49.8 % | 552 |  |
| Poison | 49.1 % | 920 |  |
| Glace | 46.9 % | 1472 |  |
| Nature | 46.0 % | 2024 |  |
| Terre | 40.8 % | 1288 | **HORS PLAGE** |
| Eau | 39.6 % | 736 | **HORS PLAGE** |
| Vent | 38.0 % | 736 | **HORS PLAGE** |

| Rareté | Taux de victoire | Manches |
|---|---|---|
| Commun | 37.0 % | 2760 |
| Peu commun | 43.8 % | 2208 |
| Rare | 48.2 % | 2208 |
| Épique | 52.1 % | 1840 |
| Légendaire | 52.8 % | 1840 |
| Mythique | 55.5 % | 1472 |
| Divin | 57.8 % | 1104 |
| Cosmique | 54.7 % | 1104 |
| Céleste | 57.9 % | 920 |
| Transcendant | 59.0 % | 736 |
| Secret | 60.3 % | 552 |
| Primordial | 57.7 % | 368 |

Alertes (familles 44-56 %, éléments 42-58 %) : Spectral 59.1 %, Draconet 42.3 %, Neant 59.7 %, Terre 40.8 %, Eau 39.6 %, Vent 38.0 %

## 5. Mode AMICAL v2 — même mesure que la v1 (duels entre dragons de MÊME rareté seulement)

Mesure pessimiste : elle fait surtout jouer des dragons rares entre eux (Astral : 6 dragons, Néant : 6) ; l'élément Néant y rencontre surtout Cosmos (Cosmique : 4 Cosmos pour 1 Néant ; Primordial : Alpha Draconis Cosmos contre Omega Draconis Néant).

### Catalogue réel — amical_v2_meme_rarete (810 manches, durée moyenne 25.2 s)

| Famille | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Hydre | 54.5 % | 134 |  |
| Astral | 52.3 % | 44 |  |
| Cristallin | 52.2 % | 90 |  |
| Spectral | 52.1 % | 48 |  |
| Behemoth | 52.0 % | 204 |  |
| Draconet | 51.9 % | 162 |  |
| Raie | 51.4 % | 142 |  |
| Amphiptere | 50.6 % | 78 |  |
| Wyverne | 50.0 % | 198 |  |
| Plume | 49.1 % | 158 |  |
| Quadrupede | 48.5 % | 172 |  |
| Serpentin | 41.8 % | 190 | **HORS PLAGE** |

| Élément | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Metal | 58.9 % | 62 | **HORS PLAGE** |
| Foudre | 55.7 % | 132 |  |
| Cosmos | 52.9 % | 68 |  |
| Cristal | 52.6 % | 78 |  |
| Poison | 52.5 % | 102 |  |
| Feu | 51.9 % | 210 |  |
| Nature | 51.5 % | 238 |  |
| Tenebres | 50.8 % | 64 |  |
| Eau | 50.0 % | 96 |  |
| Glace | 50.0 % | 154 |  |
| Lumiere | 45.8 % | 106 |  |
| Terre | 44.3 % | 168 |  |
| Vent | 43.5 % | 100 |  |
| Neant | 33.3 % | 42 | **HORS PLAGE** |

Alertes (familles 44-56 %, éléments 42-58 %) : Serpentin 41.8 %, Metal 58.9 %, Neant 33.3 %

## 6. Essai écarté : variation d'espèce divisée par deux (/120 et /80) au lieu de supprimée

### Catalogue réel — amical_essai_demi_espece_meme_rarete (810 manches, durée moyenne 25.2 s)

| Famille | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Raie | 60.2 % | 142 | **HORS PLAGE** |
| Plume | 58.9 % | 158 | **HORS PLAGE** |
| Amphiptere | 57.7 % | 78 | **HORS PLAGE** |
| Astral | 56.8 % | 44 | **HORS PLAGE** |
| Hydre | 50.4 % | 134 |  |
| Wyverne | 48.7 % | 198 |  |
| Quadrupede | 47.4 % | 172 |  |
| Serpentin | 47.1 % | 190 |  |
| Behemoth | 47.1 % | 204 |  |
| Draconet | 44.4 % | 162 |  |
| Spectral | 43.8 % | 48 | **HORS PLAGE** |
| Cristallin | 41.7 % | 90 | **HORS PLAGE** |

| Élément | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Nature | 57.6 % | 238 |  |
| Poison | 56.4 % | 102 |  |
| Lumiere | 54.7 % | 106 |  |
| Cosmos | 52.9 % | 68 |  |
| Feu | 52.4 % | 210 |  |
| Glace | 50.0 % | 154 |  |
| Metal | 49.2 % | 62 |  |
| Eau | 49.0 % | 96 |  |
| Foudre | 48.9 % | 132 |  |
| Vent | 48.0 % | 100 |  |
| Cristal | 46.2 % | 78 |  |
| Terre | 40.8 % | 168 | **HORS PLAGE** |
| Tenebres | 39.1 % | 64 | **HORS PLAGE** |
| Neant | 35.7 % | 42 | **HORS PLAGE** |

Alertes : Raie 60.2 %, Plume 58.9 %, Amphiptere 57.7 %, Astral 56.8 %, Spectral 43.8 %, Cristallin 41.7 %, Terre 40.8 %, Tenebres 39.1 %, Neant 35.7 %

_Durée de calcul : 123 s._
