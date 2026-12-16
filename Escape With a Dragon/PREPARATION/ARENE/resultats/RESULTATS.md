# Résultats de simulation de l'arène — PROVISOIRE

Fichier GÉNÉRÉ par `simulation/experiences.py` (ne pas éditer). Données : DRAGON_DATABASE.json (93 dragons) et MUTATIONS.json. Graines fixes : relancer le script redonne les mêmes chiffres. Mode : complet.

## E0. Contrôle : biais de position (même dragon contre lui-même)
Moyenne sur 10 dragons × 400 manches : **51.1 %** pour le premier joueur (attendu ≈ 50 %).

## E1. Harmonisation des statistiques : balayage d'alpha
`R = (P_eff/10)^alpha` : alpha = 1 → statistiques brutes proportionnelles à la puissance du catalogue ;
alpha = 0 → toutes les raretés égales. Compétence égale (0,5) pour les colonnes « tournoi ».

| alpha | Commun (tournoi) | Primordial (tournoi) | Primordial contre Commun, compétence égale | Commun EXPERT (0,85) contre Primordial DÉBUTANT (0,25) | Écart PV Primordial/Commun |
|---|---|---|---|---|---|
| 0.0 | 52.3 % | 39.9 % | 47.2 % | 90.3 % | ×1.01 |
| 0.01 | 44.4 % | 43.3 % | 62.2 % | 82.5 % | ×1.04 |
| 0.02 | 38.6 % | 46.2 % | 73.2 % | 66.8 % | ×1.07 |
| 0.03 | 32.3 % | 50.4 % | 82.0 % | 53.5 % | ×1.10 |
| 0.05 | 24.0 % | 58.4 % | 95.0 % | 23.8 % | ×1.16 |
| 0.07 | 16.4 % | 63.6 % | 99.5 % | 6.0 % | ×1.22 |
| 0.1 | 10.3 % | 68.3 % | 100.0 % | 0.0 % | ×1.32 |
| 0.25 | 2.4 % | 82.9 % | 100.0 % | 0.0 % | ×1.98 |
| 1.0 | 2.2 % | 89.7 % | 100.0 % | 0.0 % | ×14.56 |

Critère automatique (Primordial contre Commun entre 60 et 75 % à compétence égale ET Commun expert ≥ 50 % contre Primordial débutant) → **alpha retenu = 0.02** (plus grande valeur qui satisfait le critère).

## E2a_v0. Tournoi complet des 93 dragons (alpha = 0.02, compétence égale, familles a_v0)
8556 manches. Durée moyenne d'une manche : **25.6 s** (médiane 24.2 s, max 60.5 s).

| Rareté | Taux de victoire | Manches |
|---|---|---|
| Commun | 39.5 % | 2760 |
| Peu commun | 45.2 % | 2208 |
| Rare | 48.7 % | 2208 |
| Épique | 56.5 % | 1840 |
| Légendaire | 51.9 % | 1840 |
| Mythique | 59.8 % | 1472 |
| Divin | 52.5 % | 1104 |
| Cosmique | 53.6 % | 1104 |
| Céleste | 58.4 % | 920 |
| Transcendant | 50.3 % | 736 |
| Secret | 48.6 % | 552 |
| Primordial | 46.3 % | 368 |

Familles et éléments : duels entre dragons **de même rareté** seulement (l'effet de la rareté est retiré).

| Famille | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Raie | 83.6 % | 426 | **DÉSÉQUILIBRE** |
| Plume | 65.3 % | 474 | **DÉSÉQUILIBRE** |
| Serpentin | 59.0 % | 570 | **DÉSÉQUILIBRE** |
| Amphiptere | 57.5 % | 234 | **DÉSÉQUILIBRE** |
| Astral | 50.0 % | 132 |  |
| Quadrupede | 47.5 % | 516 |  |
| Wyverne | 46.5 % | 594 |  |
| Behemoth | 42.6 % | 612 | **DÉSÉQUILIBRE** |
| Cristallin | 38.3 % | 270 | **DÉSÉQUILIBRE** |
| Hydre | 36.1 % | 402 | **DÉSÉQUILIBRE** |
| Spectral | 35.1 % | 144 | **DÉSÉQUILIBRE** |
| Draconet | 30.1 % | 486 | **DÉSÉQUILIBRE** |

| Élément | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Eau | 77.1 % | 288 | **DÉSÉQUILIBRE** |
| Lumiere | 67.8 % | 318 | **DÉSÉQUILIBRE** |
| Cosmos | 59.8 % | 204 | **DÉSÉQUILIBRE** |
| Nature | 59.3 % | 714 | **DÉSÉQUILIBRE** |
| Vent | 53.0 % | 300 |  |
| Foudre | 47.1 % | 396 |  |
| Feu | 45.5 % | 630 |  |
| Glace | 45.5 % | 462 |  |
| Cristal | 45.3 % | 234 |  |
| Terre | 43.8 % | 504 |  |
| Poison | 40.4 % | 306 | **DÉSÉQUILIBRE** |
| Tenebres | 34.6 % | 192 | **DÉSÉQUILIBRE** |
| Metal | 33.1 % | 186 | **DÉSÉQUILIBRE** |
| Neant | 21.0 % | 126 | **DÉSÉQUILIBRE** |

Alertes : famille Raie 83.6 %, famille Plume 65.3 %, famille Serpentin 59.0 %, famille Amphiptere 57.5 %, famille Behemoth 42.6 %, famille Cristallin 38.3 %, famille Hydre 36.1 %, famille Spectral 35.1 %, famille Draconet 30.1 %, élément Eau 77.1 %, élément Lumiere 67.8 %, élément Cosmos 59.8 %, élément Nature 59.3 %, élément Poison 40.4 %, élément Tenebres 34.6 %, élément Metal 33.1 %, élément Neant 21.0 %

## E2c_v0. Kits purs (12 familles × 14 éléments, statistiques identiques) — _v0
13944 manches (une paire sur 2, deux sens).

| Famille | Taux | | Élément | Taux |
|---|---|---|---|---|
| Raie | 76.0 % | | Eau | 67.0 % |
| Plume | 57.3 % | | Nature | 62.8 % |
| Behemoth | 54.8 % | | Foudre | 55.3 % |
| Serpentin | 54.6 % | | Lumiere | 54.2 % |
| Wyverne | 52.7 % | | Terre | 53.0 % |
| Quadrupede | 50.0 % | | Cristal | 53.0 % |
| Hydre | 49.2 % | | Cosmos | 52.7 % |
| Amphiptere | 46.9 % | | Feu | 47.1 % |
| Cristallin | 46.6 % | | Poison | 47.0 % |
| Draconet | 40.2 % | | Vent | 46.8 % |
| Spectral | 36.6 % | | Metal | 45.7 % |
| Astral | 35.1 % | | Tenebres | 43.7 % |
| | | | Glace | 38.2 % |
| | | | Neant | 33.5 % |

Hors de la plage 44-56 % : Draconet, Raie, Plume, Spectral, Astral, Glace, Nature, Eau, Tenebres, Neant

## E2c_v1. Kits purs (12 familles × 14 éléments, statistiques identiques) — _v1
13944 manches (une paire sur 2, deux sens).

| Famille | Taux | | Élément | Taux |
|---|---|---|---|---|
| Behemoth | 54.8 % | | Cosmos | 56.4 % |
| Cristallin | 53.8 % | | Vent | 54.6 % |
| Draconet | 52.7 % | | Eau | 54.0 % |
| Spectral | 52.1 % | | Cristal | 53.1 % |
| Hydre | 49.9 % | | Poison | 53.0 % |
| Wyverne | 49.5 % | | Foudre | 51.4 % |
| Raie | 49.5 % | | Nature | 51.4 % |
| Astral | 48.3 % | | Terre | 51.4 % |
| Quadrupede | 48.3 % | | Lumiere | 50.6 % |
| Plume | 48.2 % | | Feu | 50.1 % |
| Amphiptere | 47.1 % | | Glace | 44.3 % |
| Serpentin | 45.5 % | | Metal | 44.3 % |
| | | | Tenebres | 43.4 % |
| | | | Neant | 42.1 % |

Hors de la plage 44-56 % : Tenebres, Cosmos, Neant

## E2b_v1. Tournoi complet des 93 dragons (alpha = 0.02, compétence égale, familles b_v1)
8556 manches. Durée moyenne d'une manche : **24.6 s** (médiane 23.3 s, max 57.7 s).

| Rareté | Taux de victoire | Manches |
|---|---|---|
| Commun | 34.2 % | 2760 |
| Peu commun | 43.1 % | 2208 |
| Rare | 47.5 % | 2208 |
| Épique | 51.6 % | 1840 |
| Légendaire | 48.0 % | 1840 |
| Mythique | 61.9 % | 1472 |
| Divin | 57.0 % | 1104 |
| Cosmique | 61.5 % | 1104 |
| Céleste | 65.2 % | 920 |
| Transcendant | 60.1 % | 736 |
| Secret | 55.8 % | 552 |
| Primordial | 56.2 % | 368 |

Familles et éléments : duels entre dragons **de même rareté** seulement (l'effet de la rareté est retiré).

| Famille | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Astral | 62.5 % | 132 | **DÉSÉQUILIBRE** |
| Raie | 60.3 % | 426 | **DÉSÉQUILIBRE** |
| Serpentin | 56.3 % | 570 | **DÉSÉQUILIBRE** |
| Wyverne | 53.0 % | 594 |  |
| Amphiptere | 52.4 % | 234 |  |
| Spectral | 50.7 % | 144 |  |
| Cristallin | 50.0 % | 270 |  |
| Plume | 49.1 % | 474 |  |
| Quadrupede | 48.8 % | 516 |  |
| Draconet | 45.6 % | 486 |  |
| Behemoth | 43.5 % | 612 | **DÉSÉQUILIBRE** |
| Hydre | 37.8 % | 402 | **DÉSÉQUILIBRE** |

| Élément | Taux de victoire | Manches | Alerte |
|---|---|---|---|
| Cosmos | 59.8 % | 204 | **DÉSÉQUILIBRE** |
| Lumiere | 59.7 % | 318 | **DÉSÉQUILIBRE** |
| Eau | 58.9 % | 288 | **DÉSÉQUILIBRE** |
| Vent | 53.5 % | 300 |  |
| Feu | 52.5 % | 630 |  |
| Glace | 51.9 % | 462 |  |
| Nature | 47.6 % | 714 |  |
| Terre | 47.5 % | 504 |  |
| Foudre | 47.0 % | 396 |  |
| Metal | 46.2 % | 186 |  |
| Tenebres | 44.5 % | 192 |  |
| Poison | 44.3 % | 306 |  |
| Cristal | 44.2 % | 234 |  |
| Neant | 32.5 % | 126 | **DÉSÉQUILIBRE** |

Alertes : famille Astral 62.5 %, famille Raie 60.3 %, famille Serpentin 56.3 %, famille Behemoth 43.5 %, famille Hydre 37.8 %, élément Cosmos 59.8 %, élément Lumiere 59.7 %, élément Eau 58.9 %, élément Neant 32.5 %

## E3. Influence des mutations (alpha = 0.02)
Chaque dragon muté affronte le MÊME dragon sans mutation (compétence égale). Deux règles comparées :
« actuelle » = bonus plat de `MutationStats.power` (P + powerBonus) ; « proposée » = P × (1 + powerBonus/500).

| Mutation | powerBonus | Règle actuelle : muté contre normal | Règle proposée | Commun muté contre Primordial normal (règle actuelle, alpha = 1, stats brutes) |
|---|---|---|---|---|
| Or | +5 | 50.8 % | 49.4 % | 0.0 % |
| Diamant | +10 | 52.1 % | 49.7 % | 0.0 % |
| Arc-en-ciel | +15 | 54.4 % | 49.7 % | 0.0 % |
| Radioactif | +20 | 55.8 % | 49.7 % | 0.0 % |
| Galactique | +30 | 59.2 % | 49.7 % | 0.0 % |
| Spectral | +40 | 61.0 % | 49.7 % | 0.0 % |
| Astral | +50 | 62.7 % | 50.0 % | 0.0 % |

Remarque chiffrée (données) : un Commun de puissance 9 avec Astral (+50, règle actuelle) atteint 59 de puissance, soit le niveau d'un **Légendaire** ; avec la règle proposée : 9.9.

## E4. Compétence contre rareté (alpha = 0.02)
Taux de victoire de la ligne (dragons de la rareté indiquée, compétence indiquée) contre un adversaire Légendaire de compétence 0,5. La compétence simule : réaction aux télégraphes, esquives non gaspillées, capacités placées quand l'esquive adverse est en recharge.

| Rareté \ compétence | 0.1 | 0.3 | 0.5 | 0.7 | 0.9 |
|---|---|---|---|---|---|
| Commun | 13.0 % | 13.8 % | 28.2 % | 46.0 % | 58.8 % |
| Rare | 20.8 % | 24.5 % | 35.0 % | 60.8 % | 71.5 % |
| Légendaire | 32.5 % | 36.8 % | 46.8 % | 66.0 % | 75.5 % |
| Divin | 35.0 % | 36.8 % | 44.0 % | 65.8 % | 72.2 % |
| Céleste | 40.8 % | 45.8 % | 65.0 % | 76.0 % | 91.0 % |
| Primordial | 36.2 % | 40.0 % | 60.0 % | 74.4 % | 88.8 % |

Niveau individuel (amélioration « Niveau » déjà existante) : même dragon niveau 30 contre niveau 1, compétence égale ; puis Commun niveau 30 contre Primordial niveau 1 :

| +% par niveau | niveau 30 contre niveau 1 (même dragon) | Commun niv. 30 contre Primordial niv. 1 |
|---|---|---|
| 0.4 % (niv. 30 = +11.6 %) | 90.1 % | 74.4 % |
| 0.2 % (niv. 30 = +5.8 %) | 80.2 % | 39.4 % |
| 0.1 % (niv. 30 = +2.9 %) | 68.8 % | 23.8 % |

## E5. Saison simulée : matchmaking, rangs et avantage payant (alpha = 0.02)
400 joueurs simulés (compétence ~ N(0,5 ; 0,18), 15 % de payeurs avec +2 raretés, activité 20 à 120 matchs), appariement par cote la plus proche, meilleur des 3 manches, Elo K = 32. Écart de cote moyen entre adversaires : 17 points.

| Corrélation de Spearman avec … | compétence | indice moyen de l'équipe | nombre de matchs joués |
|---|---|---|---|
| cote cachée (matchmaking) | 0.70 | 0.49 | -0.02 |
| points de rang, option A (plancher) | 0.56 | 0.40 | 0.38 |
| points de rang, option B (aucune perte) | 0.14 | 0.12 | 0.95 |

Payeurs (+2 raretés) : cote moyenne 1057, taux de victoire 53.6 % ; non-payeurs : 989, 49.4 %.
Régression de la cote : **+50 points par +0,1 de compétence**, **+28 points par rareté maximale supplémentaire** (2 raretés payées ≈ +56 points, soit l'équivalent de 0.11 de compétence).

Répartition finale des rangs :

| Rang | Option A (plancher) | Option B (aucune perte) |
|---|---|---|
| Bronze | 29.2 % | 0.0 % |
| Argent | 9.2 % | 0.2 % |
| Or | 9.0 % | 3.5 % |
| Émeraude | 10.8 % | 7.5 % |
| Saphir | 9.8 % | 7.8 % |
| Rubis | 13.0 % | 6.5 % |
| Champion draconique | 11.0 % | 10.5 % |
| Maître primordial | 8.0 % | 64.0 % |

_Durée de calcul : 635 s._
