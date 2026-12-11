# SPEED_SYSTEM.md : système de vitesse

> Statut (2026-12-11) : **conception, rien n'est intégré au jeu.** Décisions : DECISIONS.md « Validation de la phase 8 et extension majeure ». Plan : PLAN_DEVELOPPEMENT.md.

## 1. Inventaire des formules existantes (relevé dans `GameConfig.luau`, 2026-12-11)
| Élément | Valeur actuelle (PROVISOIRE) |
|---|---|
| Vitesse de départ du joueur | `Player.BaseWalkSpeed` = 18 studs/s, mode « Hybrid » |
| Amélioration Vitesse | +0,6 par niveau, 30 niveaux, prix 250 × 1,6^niv |
| Amélioration Force | +2 par niveau, 50 niveaux, prix 250 × 1,55^niv |
| Poids des œufs | −3,5 % de vitesse par kg au-delà de force × 0,5 ; plancher 45 % |
| Gardiens | 14 + 1,6 × (biome − 1) studs/s (biome 12 ≈ 31,6) ; hors de leur biome : 0,9 × vitesse du joueur sans œuf |
| Compagnons | 3 au maximum ; +2 % + 1 %/rang de rareté + 0,5 %/rang de mutation ; plafond 30 % par statistique |
| Montures | plafond 60 studs/s ; avec un œuf, 20 % seulement du bonus (`CarryFactor`) ; pas de vol avec un œuf |
| Selles | +15 % à +35 % de vitesse, +0 % à +15 % de force selon la selle |
| Index | Peu commun complété : +5 % vitesse ; Épique : +10 % force ; Transcendant : +15 % force ; tailles : +5 % force |
| Rebirth | multiplicateur d'argent seulement (pas de vitesse) |

## 2. À faire avant toute modification (étape 7 du plan)
1. Calculer, biome par biome, la vitesse d'un joueur gratuit (avec et sans œuf, avec la force atteignable) face au gardien.
2. Repérer les biomes où un joueur gratuit ne peut plus distancer le gardien (risque de blocage).
3. Simuler l'ajout des lézards explorateurs et du dragon d'entraînement ; vérifier le plafond pour les joueurs avancés.
4. Présenter les résultats (tableaux, courbes) AVANT de fixer les valeurs.

## 3. Contraintes validées
Un joueur gratuit atteint les 12 biomes ; les gardiens gardent leur intérêt ; les joueurs avancés ne deviennent pas
excessivement rapides ; achats jamais obligatoires.
