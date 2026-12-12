# Variantes de la proposition F — SIMULATION (tools/equilibrage_F.py), aucune valeur appliquée

Base choisie par l'utilisateur : F (ralentissement minimal par taille d'œuf, que la force n'efface pas). Niveau L = vitesse L et force 1,7 L (plafonds 30 / 50). Réussite = au moins 2 nids sur 3.
Bonus gratuits : monture courante (+20 %), 2 explorateurs de rareté moyenne, entraînement (+0,25/biome, plafond 3).
Rythmes (hypothèse PROVISOIRE) : L atteint au biome b = base × (b − 1) × √(1 + 0,5 R) ; base débutant 0, intermédiaire 1,2, régulier 1,6, avancé 2,2.

## F0. F telle que proposée (+1,6 ; 0/4/8/13/18 %)
Vitesse des gardiens : 14.0 · 15.6 · 17.2 · 18.8 · 20.4 · 22.0 · 23.6 · 25.2 · 26.8 · 28.4 · 30.0 · 31.6
Écart de vitesse petit / gros œuf pour un joueur au maximum : **18.0 %** (0 % = la force efface tout).

| Bonus | situations impossibles (œufs × biomes, sur 60) | lesquelles |
|---|---|---|
| aucun | 3 | B11 Gros, B12 Grand, B12 Gros |
| monture | 1 | B12 Gros |
| explorateurs | 1 | B12 Gros |
| entraînement | 0 | — |
| tous | 0 | — |

| Profil | R | œufs réussis sans bonus / avec (sur 60) | petit œuf : biomes réussis sans / avec (sur 12) | gros œuf : sans / avec (sur 12) |
|---|---|---|---|---|
| Débutant | 0 | 8 / 14 | 4 / 6 | 0 / 0 |
| Débutant | 3 | 8 / 14 | 4 / 6 | 0 / 0 |
| Débutant | 6 | 8 / 14 | 4 / 6 | 0 / 0 |
| Débutant | 9 | 8 / 14 | 4 / 6 | 0 / 0 |
| Intermédiaire | 0 | 18 / 41 | 7 / 12 | 0 / 0 |
| Intermédiaire | 3 | 37 / 52 | 12 / 12 | 0 / 4 |
| Intermédiaire | 6 | 41 / 58 | 12 / 12 | 0 / 10 |
| Intermédiaire | 9 | 48 / 59 | 12 / 12 | 2 / 11 |
| Régulier | 0 | 30 / 44 | 12 / 12 | 0 / 1 |
| Régulier | 3 | 44 / 59 | 12 / 12 | 1 / 11 |
| Régulier | 6 | 54 / 59 | 12 / 12 | 8 / 11 |
| Régulier | 9 | 55 / 59 | 12 / 12 | 9 / 11 |
| Avancé | 0 | 40 / 58 | 12 / 12 | 0 / 10 |
| Avancé | 3 | 54 / 59 | 12 / 12 | 8 / 11 |
| Avancé | 6 | 55 / 59 | 12 / 12 | 9 / 11 |
| Avancé | 9 | 55 / 59 | 12 / 12 | 9 / 11 |

Joueur au maximum revenu aux biomes 1-4, marge minimale (studs) : petit œuf [43.6, 43.1, 42.6, 42.1] · gros œuf [34.7, 34.2, 33.6, 33.1]

## F1. Plancher adouci (+1,6 ; 0/3/6/10/14 %)
Vitesse des gardiens : 14.0 · 15.6 · 17.2 · 18.8 · 20.4 · 22.0 · 23.6 · 25.2 · 26.8 · 28.4 · 30.0 · 31.6
Écart de vitesse petit / gros œuf pour un joueur au maximum : **14.0 %** (0 % = la force efface tout).

| Bonus | situations impossibles (œufs × biomes, sur 60) | lesquelles |
|---|---|---|
| aucun | 1 | B12 Gros |
| monture | 0 | — |
| explorateurs | 0 | — |
| entraînement | 0 | — |
| tous | 0 | — |

| Profil | R | œufs réussis sans bonus / avec (sur 60) | petit œuf : biomes réussis sans / avec (sur 12) | gros œuf : sans / avec (sur 12) |
|---|---|---|---|---|
| Débutant | 0 | 8 / 14 | 4 / 6 | 0 / 0 |
| Débutant | 3 | 8 / 14 | 4 / 6 | 0 / 0 |
| Débutant | 6 | 8 / 14 | 4 / 6 | 0 / 0 |
| Débutant | 9 | 8 / 14 | 4 / 6 | 0 / 0 |
| Intermédiaire | 0 | 19 / 47 | 7 / 12 | 0 / 0 |
| Intermédiaire | 3 | 42 / 58 | 12 / 12 | 0 / 10 |
| Intermédiaire | 6 | 49 / 58 | 12 / 12 | 2 / 10 |
| Intermédiaire | 9 | 56 / 59 | 12 / 12 | 9 / 11 |
| Régulier | 0 | 32 / 52 | 12 / 12 | 0 / 4 |
| Régulier | 3 | 50 / 59 | 12 / 12 | 3 / 11 |
| Régulier | 6 | 56 / 59 | 12 / 12 | 9 / 11 |
| Régulier | 9 | 57 / 59 | 12 / 12 | 10 / 11 |
| Avancé | 0 | 48 / 58 | 12 / 12 | 1 / 10 |
| Avancé | 3 | 56 / 59 | 12 / 12 | 9 / 11 |
| Avancé | 6 | 57 / 59 | 12 / 12 | 10 / 11 |
| Avancé | 9 | 57 / 59 | 12 / 12 | 10 / 11 |

Joueur au maximum revenu aux biomes 1-4, marge minimale (studs) : petit œuf [43.6, 43.1, 42.6, 42.1] · gros œuf [36.6, 36.1, 35.6, 35.0]

## F2. La force réduit le plancher, jamais sous 50 % (+1,6 ; 0/4/8/13/18 %)
Vitesse des gardiens : 14.0 · 15.6 · 17.2 · 18.8 · 20.4 · 22.0 · 23.6 · 25.2 · 26.8 · 28.4 · 30.0 · 31.6
Écart de vitesse petit / gros œuf pour un joueur au maximum : **9.0 %** (0 % = la force efface tout).

| Bonus | situations impossibles (œufs × biomes, sur 60) | lesquelles |
|---|---|---|
| aucun | 0 | — |
| monture | 0 | — |
| explorateurs | 0 | — |
| entraînement | 0 | — |
| tous | 0 | — |

| Profil | R | œufs réussis sans bonus / avec (sur 60) | petit œuf : biomes réussis sans / avec (sur 12) | gros œuf : sans / avec (sur 12) |
|---|---|---|---|---|
| Débutant | 0 | 8 / 14 | 4 / 6 | 0 / 0 |
| Débutant | 3 | 8 / 14 | 4 / 6 | 0 / 0 |
| Débutant | 6 | 8 / 14 | 4 / 6 | 0 / 0 |
| Débutant | 9 | 8 / 14 | 4 / 6 | 0 / 0 |
| Intermédiaire | 0 | 18 / 42 | 7 / 12 | 0 / 0 |
| Intermédiaire | 3 | 40 / 58 | 12 / 12 | 0 / 10 |
| Intermédiaire | 6 | 50 / 58 | 12 / 12 | 3 / 10 |
| Intermédiaire | 9 | 57 / 59 | 12 / 12 | 10 / 11 |
| Régulier | 0 | 30 / 52 | 12 / 12 | 0 / 4 |
| Régulier | 3 | 54 / 59 | 12 / 12 | 7 / 11 |
| Régulier | 6 | 57 / 59 | 12 / 12 | 10 / 11 |
| Régulier | 9 | 58 / 59 | 12 / 12 | 11 / 11 |
| Avancé | 0 | 48 / 58 | 12 / 12 | 1 / 10 |
| Avancé | 3 | 57 / 59 | 12 / 12 | 10 / 11 |
| Avancé | 6 | 58 / 59 | 12 / 12 | 11 / 11 |
| Avancé | 9 | 58 / 59 | 12 / 12 | 11 / 11 |

Joueur au maximum revenu aux biomes 1-4, marge minimale (studs) : petit œuf [43.6, 43.1, 42.6, 42.1] · gros œuf [39.1, 38.6, 38.0, 37.5]

## F3. Fin moins raide (+1,5 ; 0/4/8/13/18 %)
Vitesse des gardiens : 14.0 · 15.5 · 17.0 · 18.5 · 20.0 · 21.5 · 23.0 · 24.5 · 26.0 · 27.5 · 29.0 · 30.5
Écart de vitesse petit / gros œuf pour un joueur au maximum : **18.0 %** (0 % = la force efface tout).

| Bonus | situations impossibles (œufs × biomes, sur 60) | lesquelles |
|---|---|---|
| aucun | 1 | B12 Gros |
| monture | 0 | — |
| explorateurs | 0 | — |
| entraînement | 0 | — |
| tous | 0 | — |

| Profil | R | œufs réussis sans bonus / avec (sur 60) | petit œuf : biomes réussis sans / avec (sur 12) | gros œuf : sans / avec (sur 12) |
|---|---|---|---|---|
| Débutant | 0 | 8 / 15 | 4 / 6 | 0 / 0 |
| Débutant | 3 | 8 / 15 | 4 / 6 | 0 / 0 |
| Débutant | 6 | 8 / 15 | 4 / 6 | 0 / 0 |
| Débutant | 9 | 8 / 15 | 4 / 6 | 0 / 0 |
| Intermédiaire | 0 | 20 / 42 | 9 / 12 | 0 / 0 |
| Intermédiaire | 3 | 39 / 56 | 12 / 12 | 0 / 8 |
| Intermédiaire | 6 | 44 / 58 | 12 / 12 | 1 / 10 |
| Intermédiaire | 9 | 54 / 59 | 12 / 12 | 7 / 11 |
| Régulier | 0 | 33 / 49 | 12 / 12 | 0 / 3 |
| Régulier | 3 | 47 / 59 | 12 / 12 | 2 / 11 |
| Régulier | 6 | 56 / 59 | 12 / 12 | 9 / 11 |
| Régulier | 9 | 57 / 59 | 12 / 12 | 10 / 11 |
| Avancé | 0 | 41 / 58 | 12 / 12 | 0 / 10 |
| Avancé | 3 | 56 / 59 | 12 / 12 | 9 / 11 |
| Avancé | 6 | 57 / 59 | 12 / 12 | 10 / 11 |
| Avancé | 9 | 57 / 59 | 12 / 12 | 10 / 11 |

Joueur au maximum revenu aux biomes 1-4, marge minimale (studs) : petit œuf [43.6, 43.1, 42.6, 42.1] · gros œuf [34.7, 34.2, 33.6, 33.1]

## F4. F2 + fin moins raide (+1,5 ; force → plancher ≥ 50 %)
Vitesse des gardiens : 14.0 · 15.5 · 17.0 · 18.5 · 20.0 · 21.5 · 23.0 · 24.5 · 26.0 · 27.5 · 29.0 · 30.5
Écart de vitesse petit / gros œuf pour un joueur au maximum : **9.0 %** (0 % = la force efface tout).

| Bonus | situations impossibles (œufs × biomes, sur 60) | lesquelles |
|---|---|---|
| aucun | 0 | — |
| monture | 0 | — |
| explorateurs | 0 | — |
| entraînement | 0 | — |
| tous | 0 | — |

| Profil | R | œufs réussis sans bonus / avec (sur 60) | petit œuf : biomes réussis sans / avec (sur 12) | gros œuf : sans / avec (sur 12) |
|---|---|---|---|---|
| Débutant | 0 | 8 / 15 | 4 / 6 | 0 / 0 |
| Débutant | 3 | 8 / 15 | 4 / 6 | 0 / 0 |
| Débutant | 6 | 8 / 15 | 4 / 6 | 0 / 0 |
| Débutant | 9 | 8 / 15 | 4 / 6 | 0 / 0 |
| Intermédiaire | 0 | 20 / 43 | 9 / 12 | 0 / 0 |
| Intermédiaire | 3 | 45 / 58 | 12 / 12 | 0 / 10 |
| Intermédiaire | 6 | 55 / 58 | 12 / 12 | 8 / 10 |
| Intermédiaire | 9 | 57 / 59 | 12 / 12 | 10 / 11 |
| Régulier | 0 | 36 / 54 | 12 / 12 | 0 / 6 |
| Régulier | 3 | 57 / 59 | 12 / 12 | 10 / 11 |
| Régulier | 6 | 57 / 59 | 12 / 12 | 10 / 11 |
| Régulier | 9 | 58 / 59 | 12 / 12 | 11 / 11 |
| Avancé | 0 | 48 / 58 | 12 / 12 | 1 / 10 |
| Avancé | 3 | 57 / 59 | 12 / 12 | 10 / 11 |
| Avancé | 6 | 58 / 59 | 12 / 12 | 11 / 11 |
| Avancé | 9 | 58 / 59 | 12 / 12 | 11 / 11 |

Joueur au maximum revenu aux biomes 1-4, marge minimale (studs) : petit œuf [43.6, 43.1, 42.6, 42.1] · gros œuf [39.1, 38.6, 38.0, 37.5]

## F5. F4 avec plancher adouci (+1,5 ; 0/3/6/10/14 %, force → ≥ 50 %)
Vitesse des gardiens : 14.0 · 15.5 · 17.0 · 18.5 · 20.0 · 21.5 · 23.0 · 24.5 · 26.0 · 27.5 · 29.0 · 30.5
Écart de vitesse petit / gros œuf pour un joueur au maximum : **7.0 %** (0 % = la force efface tout).

| Bonus | situations impossibles (œufs × biomes, sur 60) | lesquelles |
|---|---|---|
| aucun | 0 | — |
| monture | 0 | — |
| explorateurs | 0 | — |
| entraînement | 0 | — |
| tous | 0 | — |

| Profil | R | œufs réussis sans bonus / avec (sur 60) | petit œuf : biomes réussis sans / avec (sur 12) | gros œuf : sans / avec (sur 12) |
|---|---|---|---|---|
| Débutant | 0 | 8 / 15 | 4 / 6 | 0 / 0 |
| Débutant | 3 | 8 / 15 | 4 / 6 | 0 / 0 |
| Débutant | 6 | 8 / 15 | 4 / 6 | 0 / 0 |
| Débutant | 9 | 8 / 15 | 4 / 6 | 0 / 0 |
| Intermédiaire | 0 | 24 / 49 | 9 / 12 | 0 / 1 |
| Intermédiaire | 3 | 52 / 58 | 12 / 12 | 5 / 10 |
| Intermédiaire | 6 | 57 / 58 | 12 / 12 | 10 / 10 |
| Intermédiaire | 9 | 57 / 59 | 12 / 12 | 10 / 11 |
| Régulier | 0 | 42 / 57 | 12 / 12 | 0 / 9 |
| Régulier | 3 | 57 / 59 | 12 / 12 | 10 / 11 |
| Régulier | 6 | 57 / 59 | 12 / 12 | 10 / 11 |
| Régulier | 9 | 58 / 59 | 12 / 12 | 11 / 11 |
| Avancé | 0 | 56 / 58 | 12 / 12 | 9 / 10 |
| Avancé | 3 | 57 / 59 | 12 / 12 | 10 / 11 |
| Avancé | 6 | 58 / 59 | 12 / 12 | 11 / 11 |
| Avancé | 9 | 58 / 59 | 12 / 12 | 11 / 11 |

Joueur au maximum revenu aux biomes 1-4, marge minimale (studs) : petit œuf [43.6, 43.1, 42.6, 42.1] · gros œuf [40.1, 39.6, 39.0, 38.5]

