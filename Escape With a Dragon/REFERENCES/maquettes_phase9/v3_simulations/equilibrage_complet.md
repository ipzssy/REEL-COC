# Équilibrage complet — SIMULATION (tools/equilibrage_complet.py), aucune valeur appliquée

Échelle : niveau L = niveau de vitesse L et de force 1,7 L (plafonds 30 / 50). Réussite = au moins 2 nids sur 3.
Bonus = monture courante (+20 %), 2 explorateurs de rareté moyenne (formules V2), entraînement (+0,25/biome, plafond 3).
Le Rebirth agit sur les revenus (multiplicateur 1 + 0,5 × R), donc sur le rythme L atteint (profils ci-dessous, hypothèses).

## A. Actuel
Vitesse des gardiens : 14.0 · 15.6 · 17.2 · 18.8 · 20.4 · 22.0 · 23.6 · 25.2 · 26.8 · 28.4 · 30.0 · 31.6

| Biome | Petit | Moyen | Demi-grand | Grand | Gros | (avec bonus) Petit | Moyen | Demi-grand | Grand | Gros |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 0 | 0 | 0 | 1 | 3 | | 0 | 0 | 0 | 0 | 3 |
| 2 | 0 | 0 | 1 | 2 | 4 | | 0 | 0 | 0 | 1 | 3 |
| 3 | 0 | 0 | 1 | 3 | 6 | | 0 | 0 | 1 | 2 | 4 |
| 4 | 0 | 1 | 2 | 4 | 6 | | 0 | 0 | 1 | 3 | 5 |
| 5 | 3 | 3 | 3 | 4 | 7 | | 0 | 0 | 1 | 4 | 6 |
| 6 | 5 | 5 | 5 | 5 | 7 | | 0 | 1 | 2 | 4 | 6 |
| 7 | 7 | 7 | 7 | 7 | 8 | | 2 | 2 | 3 | 4 | 6 |
| 8 | 9 | 9 | 9 | 9 | 9 | | 3 | 3 | 3 | 4 | 7 |
| 9 | 11 | 11 | 11 | 11 | 11 | | 5 | 5 | 5 | 5 | 7 |
| 10 | 14 | 14 | 14 | 14 | 14 | | 6 | 6 | 6 | 6 | 7 |
| 11 | 16 | 16 | 16 | 16 | 16 | | 7 | 7 | 7 | 7 | 8 |
| 12 | 18 | 18 | 18 | 18 | 18 | | 9 | 9 | 9 | 9 | 9 |

| Rythme | œufs réussis sans bonus (/60) | avec bonus gratuits (/60) | petit œuf 12 biomes sans / avec bonus | gros œuf avec bonus (biomes /12) |
|---|---|---|---|---|
| Débutant (aucun achat) | 8 | 14 | NON / NON | 0 |
| Gratuit occasionnel | 44 | 56 | NON / oui | 8 |
| Gratuit régulier (R0-R3) | 59 | 59 | oui / oui | 11 |
| Avancé (R6+, revenus × 4) | 60 | 60 | oui / oui | 12 |

Joueur de fin de partie (L 30, tous bonus) revenu aux biomes 1-4, marge minimale sur le gros œuf (studs) : [43.6, 43.1, 42.6, 42.1]  · gros œuf impossible sans bonus aux biomes : aucun

## B. Recommandation précédente (+1,8 ; +8 %)
Vitesse des gardiens : 14.0 · 15.8 · 17.6 · 19.4 · 21.2 · 23.0 · 24.8 · 26.6 · 28.4 · 30.2 · 32.0 · 33.8

| Biome | Petit | Moyen | Demi-grand | Grand | Gros | (avec bonus) Petit | Moyen | Demi-grand | Grand | Gros |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 0 | 0 | 0 | 1 | 3 | | 0 | 0 | 0 | 0 | 3 |
| 2 | 0 | 0 | 1 | 3 | 5 | | 0 | 0 | 0 | 2 | 4 |
| 3 | 0 | 1 | 2 | 4 | 7 | | 0 | 0 | 1 | 3 | 6 |
| 4 | 1 | 2 | 3 | 6 | 8 | | 0 | 0 | 2 | 4 | 7 |
| 5 | 4 | 4 | 4 | 6 | 10 | | 0 | 1 | 3 | 6 | 8 |
| 6 | 6 | 6 | 6 | 7 | 11 | | 1 | 2 | 4 | 6 | 9 |
| 7 | 9 | 9 | 9 | 9 | 12 | | 3 | 3 | 4 | 7 | 10 |
| 8 | 11 | 11 | 11 | 11 | 13 | | 5 | 5 | 5 | 7 | 11 |
| 9 | 13 | 13 | 13 | 13 | 14 | | 6 | 6 | 6 | 8 | 12 |
| 10 | 16 | 16 | 16 | 16 | 16 | | 8 | 8 | 8 | 9 | 13 |
| 11 | 18 | 18 | 18 | 18 | 18 | | 10 | 10 | 10 | 10 | 14 |
| 12 | 20 | 20 | 20 | 20 | 20 | | 11 | 11 | 11 | 11 | 15 |

| Rythme | œufs réussis sans bonus (/60) | avec bonus gratuits (/60) | petit œuf 12 biomes sans / avec bonus | gros œuf avec bonus (biomes /12) |
|---|---|---|---|---|
| Débutant (aucun achat) | 6 | 12 | NON / NON | 0 |
| Gratuit occasionnel | 24 | 52 | NON / oui | 4 |
| Gratuit régulier (R0-R3) | 57 | 59 | oui / oui | 11 |
| Avancé (R6+, revenus × 4) | 60 | 60 | oui / oui | 12 |

Joueur de fin de partie (L 30, tous bonus) revenu aux biomes 1-4, marge minimale sur le gros œuf (studs) : [43.6, 43.1, 42.6, 42.1]  · gros œuf impossible sans bonus aux biomes : aucun

## C. Œufs différenciés (+1,6 ; 0/3/6/9/12 %)
Vitesse des gardiens : 14.0 · 15.6 · 17.2 · 18.8 · 20.4 · 22.0 · 23.6 · 25.2 · 26.8 · 28.4 · 30.0 · 31.6

| Biome | Petit | Moyen | Demi-grand | Grand | Gros | (avec bonus) Petit | Moyen | Demi-grand | Grand | Gros |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 0 | 0 | 0 | 1 | 3 | | 0 | 0 | 0 | 0 | 3 |
| 2 | 0 | 0 | 1 | 3 | 5 | | 0 | 0 | 0 | 2 | 4 |
| 3 | 0 | 0 | 2 | 4 | 7 | | 0 | 0 | 1 | 3 | 6 |
| 4 | 0 | 1 | 3 | 6 | 9 | | 0 | 0 | 2 | 4 | 7 |
| 5 | 3 | 3 | 4 | 6 | 10 | | 0 | 0 | 2 | 5 | 9 |
| 6 | 5 | 5 | 5 | 7 | 12 | | 0 | 1 | 3 | 6 | 10 |
| 7 | 7 | 7 | 7 | 8 | 14 | | 2 | 2 | 4 | 7 | 11 |
| 8 | 9 | 9 | 9 | 10 | 15 | | 3 | 3 | 4 | 7 | 13 |
| 9 | 11 | 11 | 11 | 11 | 16 | | 5 | 5 | 5 | 8 | 14 |
| 10 | 14 | 14 | 14 | 14 | 17 | | 6 | 6 | 6 | 9 | 15 |
| 11 | 16 | 16 | 16 | 16 | 19 | | 7 | 7 | 7 | 10 | 17 |
| 12 | 18 | 18 | 18 | 18 | 20 | | 9 | 9 | 9 | 11 | 18 |

| Rythme | œufs réussis sans bonus (/60) | avec bonus gratuits (/60) | petit œuf 12 biomes sans / avec bonus | gros œuf avec bonus (biomes /12) |
|---|---|---|---|---|
| Débutant (aucun achat) | 8 | 14 | NON / NON | 0 |
| Gratuit occasionnel | 36 | 48 | NON / oui | 0 |
| Gratuit régulier (R0-R3) | 56 | 59 | oui / oui | 11 |
| Avancé (R6+, revenus × 4) | 60 | 60 | oui / oui | 12 |

Joueur de fin de partie (L 30, tous bonus) revenu aux biomes 1-4, marge minimale sur le gros œuf (studs) : [43.6, 43.1, 42.6, 42.1]  · gros œuf impossible sans bonus aux biomes : aucun

## D. Différenciés + fin plus dure (+1,6 puis +2,2 dès le 7)
Vitesse des gardiens : 14.0 · 15.6 · 17.2 · 18.8 · 20.4 · 22.0 · 24.2 · 26.4 · 28.6 · 30.8 · 33.0 · 35.2

| Biome | Petit | Moyen | Demi-grand | Grand | Gros | (avec bonus) Petit | Moyen | Demi-grand | Grand | Gros |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 0 | 0 | 0 | 1 | 3 | | 0 | 0 | 0 | 0 | 3 |
| 2 | 0 | 0 | 1 | 3 | 5 | | 0 | 0 | 0 | 2 | 4 |
| 3 | 0 | 0 | 2 | 4 | 7 | | 0 | 0 | 1 | 3 | 6 |
| 4 | 0 | 1 | 3 | 6 | 9 | | 0 | 0 | 2 | 4 | 7 |
| 5 | 3 | 3 | 4 | 6 | 10 | | 0 | 0 | 2 | 5 | 9 |
| 6 | 5 | 5 | 5 | 7 | 12 | | 0 | 1 | 3 | 6 | 10 |
| 7 | 8 | 8 | 8 | 8 | 14 | | 2 | 2 | 4 | 7 | 12 |
| 8 | 11 | 11 | 11 | 11 | 15 | | 4 | 4 | 4 | 8 | 14 |
| 9 | 14 | 14 | 14 | 14 | 17 | | 7 | 7 | 7 | 9 | 15 |
| 10 | 17 | 17 | 17 | 17 | 18 | | 9 | 9 | 9 | 10 | 16 |
| 11 | 19 | 19 | 19 | 19 | 20 | | 11 | 11 | 11 | 11 | 17 |
| 12 | 22 | 22 | 22 | 22 | 22 | | 13 | 13 | 13 | 13 | 18 |

| Rythme | œufs réussis sans bonus (/60) | avec bonus gratuits (/60) | petit œuf 12 biomes sans / avec bonus | gros œuf avec bonus (biomes /12) |
|---|---|---|---|---|
| Débutant (aucun achat) | 8 | 14 | NON / NON | 0 |
| Gratuit occasionnel | 24 | 48 | NON / oui | 0 |
| Gratuit régulier (R0-R3) | 56 | 59 | oui / oui | 11 |
| Avancé (R6+, revenus × 4) | 60 | 60 | oui / oui | 12 |

Joueur de fin de partie (L 30, tous bonus) revenu aux biomes 1-4, marge minimale sur le gros œuf (studs) : [43.6, 43.1, 42.6, 42.1]  · gros œuf impossible sans bonus aux biomes : aucun

## E. Gros œufs exigeants (+1,7 ; 0/2/6/12/18 %)
Vitesse des gardiens : 14.0 · 15.7 · 17.4 · 19.1 · 20.8 · 22.5 · 24.2 · 25.9 · 27.6 · 29.3 · 31.0 · 32.7

| Biome | Petit | Moyen | Demi-grand | Grand | Gros | (avec bonus) Petit | Moyen | Demi-grand | Grand | Gros |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 0 | 0 | 0 | 1 | 3 | | 0 | 0 | 0 | 0 | 3 |
| 2 | 0 | 0 | 1 | 3 | 6 | | 0 | 0 | 0 | 2 | 5 |
| 3 | 0 | 0 | 2 | 4 | 8 | | 0 | 0 | 1 | 3 | 7 |
| 4 | 1 | 1 | 3 | 6 | 10 | | 0 | 0 | 2 | 5 | 8 |
| 5 | 3 | 3 | 4 | 7 | 12 | | 0 | 1 | 3 | 6 | 11 |
| 6 | 6 | 6 | 6 | 8 | 14 | | 1 | 1 | 3 | 7 | 13 |
| 7 | 8 | 8 | 8 | 10 | 17 | | 2 | 2 | 4 | 8 | 14 |
| 8 | 10 | 10 | 10 | 11 | 18 | | 4 | 4 | 4 | 9 | 16 |
| 9 | 12 | 12 | 12 | 12 | 20 | | 5 | 5 | 5 | 10 | 18 |
| 10 | 15 | 15 | 15 | 15 | 22 | | 7 | 7 | 7 | 11 | 20 |
| 11 | 17 | 17 | 17 | 17 | 24 | | 9 | 9 | 9 | 11 | 22 |
| 12 | 19 | 19 | 19 | 19 | 26 | | 10 | 10 | 10 | 13 | 24 |

| Rythme | œufs réussis sans bonus (/60) | avec bonus gratuits (/60) | petit œuf 12 biomes sans / avec bonus | gros œuf avec bonus (biomes /12) |
|---|---|---|---|---|
| Débutant (aucun achat) | 7 | 12 | NON / NON | 0 |
| Gratuit occasionnel | 29 | 47 | NON / oui | 0 |
| Gratuit régulier (R0-R3) | 48 | 55 | oui / oui | 7 |
| Avancé (R6+, revenus × 4) | 59 | 60 | oui / oui | 12 |

Joueur de fin de partie (L 30, tous bonus) revenu aux biomes 1-4, marge minimale sur le gros œuf (studs) : [43.6, 43.1, 42.6, 42.1]  · gros œuf impossible sans bonus aux biomes : aucun

## F. Charge incompressible (+1,6 ; ralentissement mini 0/4/8/13/18 %)
Vitesse des gardiens : 14.0 · 15.6 · 17.2 · 18.8 · 20.4 · 22.0 · 23.6 · 25.2 · 26.8 · 28.4 · 30.0 · 31.6

| Biome | Petit | Moyen | Demi-grand | Grand | Gros | (avec bonus) Petit | Moyen | Demi-grand | Grand | Gros |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 0 | 0 | 0 | 1 | 3 | | 0 | 0 | 0 | 0 | 3 |
| 2 | 0 | 0 | 1 | 2 | 4 | | 0 | 0 | 0 | 1 | 3 |
| 3 | 0 | 0 | 1 | 3 | 6 | | 0 | 0 | 1 | 2 | 4 |
| 4 | 0 | 2 | 3 | 6 | 8 | | 0 | 0 | 1 | 3 | 5 |
| 5 | 3 | 4 | 5 | 9 | 12 | | 0 | 0 | 1 | 5 | 7 |
| 6 | 5 | 6 | 8 | 12 | 15 | | 0 | 1 | 3 | 7 | 9 |
| 7 | 7 | 9 | 10 | 15 | 18 | | 2 | 3 | 4 | 9 | 12 |
| 8 | 9 | 11 | 13 | 18 | 21 | | 3 | 5 | 6 | 12 | 14 |
| 9 | 11 | 13 | 15 | 21 | 25 | | 5 | 6 | 8 | 14 | 17 |
| 10 | 14 | 15 | 17 | 25 | 28 | | 6 | 8 | 9 | 16 | 19 |
| 11 | 16 | 18 | 20 | 28 | impossible | | 7 | 9 | 11 | 18 | 22 |
| 12 | 18 | 20 | 22 | impossible | impossible | | 9 | 11 | 13 | 21 | 24 |

| Rythme | œufs réussis sans bonus (/60) | avec bonus gratuits (/60) | petit œuf 12 biomes sans / avec bonus | gros œuf avec bonus (biomes /12) |
|---|---|---|---|---|
| Débutant (aucun achat) | 8 | 14 | NON / NON | 0 |
| Gratuit occasionnel | 25 | 43 | NON / oui | 0 |
| Gratuit régulier (R0-R3) | 45 | 59 | oui / oui | 11 |
| Avancé (R6+, revenus × 4) | 55 | 60 | oui / oui | 12 |

Joueur de fin de partie (L 30, tous bonus) revenu aux biomes 1-4, marge minimale sur le gros œuf (studs) : [34.7, 34.2, 33.6, 33.1]  · gros œuf impossible sans bonus aux biomes : [11, 12]

## G. Charge incompressible + progression douce (+1,7 ; 0/0/3/6/9 % ; mini 0/4/8/13/18 %)
Vitesse des gardiens : 14.0 · 15.7 · 17.4 · 19.1 · 20.8 · 22.5 · 24.2 · 25.9 · 27.6 · 29.3 · 31.0 · 32.7

| Biome | Petit | Moyen | Demi-grand | Grand | Gros | (avec bonus) Petit | Moyen | Demi-grand | Grand | Gros |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 0 | 0 | 0 | 1 | 3 | | 0 | 0 | 0 | 0 | 3 |
| 2 | 0 | 0 | 1 | 3 | 5 | | 0 | 0 | 0 | 2 | 4 |
| 3 | 0 | 0 | 2 | 4 | 7 | | 0 | 0 | 1 | 3 | 6 |
| 4 | 1 | 2 | 3 | 7 | 9 | | 0 | 0 | 1 | 4 | 7 |
| 5 | 3 | 5 | 6 | 10 | 12 | | 0 | 0 | 2 | 5 | 8 |
| 6 | 6 | 7 | 9 | 13 | 16 | | 1 | 2 | 3 | 8 | 10 |
| 7 | 8 | 9 | 11 | 17 | 19 | | 2 | 4 | 5 | 10 | 13 |
| 8 | 10 | 12 | 14 | 20 | 23 | | 4 | 5 | 7 | 13 | 16 |
| 9 | 12 | 14 | 16 | 23 | 26 | | 5 | 7 | 9 | 15 | 18 |
| 10 | 15 | 17 | 19 | 26 | 30 | | 7 | 9 | 11 | 18 | 21 |
| 11 | 17 | 19 | 21 | 29 | impossible | | 9 | 10 | 12 | 20 | 23 |
| 12 | 19 | 21 | 23 | impossible | impossible | | 10 | 12 | 14 | 23 | 26 |

| Rythme | œufs réussis sans bonus (/60) | avec bonus gratuits (/60) | petit œuf 12 biomes sans / avec bonus | gros œuf avec bonus (biomes /12) |
|---|---|---|---|---|
| Débutant (aucun achat) | 7 | 13 | NON / NON | 0 |
| Gratuit occasionnel | 21 | 42 | NON / oui | 0 |
| Gratuit régulier (R0-R3) | 41 | 56 | oui / oui | 8 |
| Avancé (R6+, revenus × 4) | 53 | 60 | oui / oui | 12 |

Joueur de fin de partie (L 30, tous bonus) revenu aux biomes 1-4, marge minimale sur le gros œuf (studs) : [34.7, 34.1, 33.6, 33.1]  · gros œuf impossible sans bonus aux biomes : [11, 12]

