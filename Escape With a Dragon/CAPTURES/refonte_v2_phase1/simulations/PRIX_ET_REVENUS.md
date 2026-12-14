# Phase 1 — Prix et revenus (SIMULATION, pas un test réel)

Profil de base, habileté 0,98, 5 parties simulées (`tools/prix_phase1.luau`). Pour chaque achat ou Renaissance : la première fois qu'il arrive (médiane du temps de JEU), son coût, et le nombre de **minutes de revenu** qu'il représente à ce moment (coût ÷ revenu par minute). **Aucun prix n'a été modifié** : ce sont les prix actuels (F4, Renaissances E0).

## Règle « porte ×1,2 » (variante recommandée)

| Temps de jeu | Achat | Coût | Minutes de revenu |
|---|---|---|---|
| 2 min | Level dragon | 40 | 0.4 |
| 5 min | emplacement 3 | 150 | 1.2 |
| 12 min | OrbSellValue | 300 | 0.6 |
| 12 min | lézard actif | 1250 | 2.1 |
| 13 min | emplacement 4 | 232 | 0.3 |
| 13 min | LizardHarvestSpeed | 200 | 0.3 |
| 15 min | emplacement 5 | 360 | 0.5 |
| 18 min | lézard PeuCommun | 1050 | 1.0 |
| 20 min | emplacement 6 | 558 | 0.4 |
| 37 min | **R1** | 25 k | 13.7 |
| 42 min | emplacement 7 | 952 | 0.2 |
| 44 min | emplacement 8 | 1476 | 0.3 |
| 44 min | Speed dragon | 173 | 0.0 |
| 46 min | Speed ×1 | 250 | 0.0 |
| 69 min | **R2** | 175 k | 40.8 |
| 75 min | lézard Rare | 4410 | 0.4 |
| 81 min | emplacement 9 | 2496 | 0.2 |
| 88 min | Strength ×1 | 250 | 0.0 |
| 93 min | emplacement 10 | 3868 | 0.3 |
| 119 min | **R3** | 979 k | 94.4 |
| 2.4 h | emplacement 11 | 6496 | 0.1 |
| 2.5 h | Strength ×2 | 987 | 0.0 |
| 2.7 h | Speed ×5 | 26 k | 0.5 |
| 2.9 h | emplacement 12 | 10 k | 0.1 |
| 3.3 h | Speed ×4 | 159 k | 0.9 |
| 3.5 h | **R4** | 4.43 M | 28.1 |
| 3.6 h | emplacement 13 | 17 k | 0.1 |
| 3.7 h | emplacement 14 | 26 k | 0.1 |
| 4.6 h | **R5** | 16.49 M | 43.9 |
| 4.6 h | Speed ×2 | 293 k | 0.5 |
| 4.8 h | emplacement 15 | 43 k | 0.1 |
| 4.9 h | emplacement 16 | 67 k | 0.1 |
| 6.0 h | **R6** | 51.15 M | 79.8 |
| 6.2 h | emplacement 17 | 111 k | 0.1 |
| 6.2 h | emplacement 18 | 172 k | 0.1 |
| 6.9 h | **R7** | 134.70 M | 63.8 |
| 7.1 h | emplacement 19 | 283 k | 0.1 |
| 7.1 h | emplacement 20 | 439 k | 0.1 |
| 7.5 h | Strength ×5 | 78 k | 0.0 |
| 7.9 h | **R8** | 306.70 M | 101.7 |
| 8.2 h | emplacement 21 | 720 k | 0.1 |
| 8.9 h | **R9** | 615.50 M | 59.6 |
| 10.2 h | Strength ×7 | 1.79 M | 0.1 |
| 10.5 h | **R10** | 1.11 G | 32.9 |

Renaissances suivantes : voir `prix_porte12_E0_base.csv`.

## Règle actuelle (pour comparaison)

| Temps de jeu | Achat | Coût | Minutes de revenu |
|---|---|---|---|
| 2 min | Speed dragon | 60 | 1.4 |
| 7 min | emplacement 3 | 150 | 3.3 |
| 3.5 h | OrbSellValue | 300 | 0.0 |
| 3.5 h | emplacement 4 | 232 | 0.0 |
| 3.5 h | Speed ×2 | 650 | 0.0 |
| 3.6 h | LizardHarvestSpeed | 200 | 0.0 |
| 3.6 h | emplacement 5 | 360 | 0.0 |
| 3.6 h | Speed ×1 | 640 | 0.0 |
| 3.6 h | emplacement 6 | 558 | 0.0 |
| 3.6 h | Strength ×2 | 637 | 0.0 |
| 3.7 h | lézard PeuCommun | 1050 | 0.0 |
| 3.7 h | Strength ×1 | 600 | 0.0 |
| 3.8 h | Level dragon | 72 k | 0.1 |
| 3.9 h | Speed ×6 | 43 k | 0.0 |
| 3.9 h | Strength ×5 | 13 k | 0.0 |
| 3.9 h | Speed ×3 | 142 k | 0.1 |
| 4.0 h | **R1** | 25 k | 0.0 |
| 4.0 h | emplacement 7 | 952 | 0.0 |
| 4.0 h | emplacement 8 | 1476 | 0.0 |
| 4.1 h | lézard actif | 1250 | 0.0 |

## Lecture
- Avec « porte », les achats s'enchaînent : un achat ou une Renaissance toutes les quelques minutes pendant la première heure, puis les Renaissances deviennent le principal objectif (14 à 100 minutes de revenu chacune).
- Avec la règle actuelle, presque rien n'est acheté entre 7 min et 3 h 30 de jeu : le joueur simulé vole tout de suite des œufs des biomes 11 et 12, dont l'éclosion dure environ 2 h 30, et n'a qu'un dragon pendant ce temps. **Limite du simulateur** : il n'achète que ce qui se rembourse en moins d'une heure ; un vrai joueur achèterait sans doute de petites améliorations, donc ce creux est probablement exagéré. La cause (œufs de fin de jeu ramenés dès la première minute) est, elle, mesurée dans Roblox.
- **Problème signalé (les deux règles)** : après quelques heures, les emplacements et améliorations ne coûtent plus que 0,1 à 1 minute de revenu. Seules les Renaissances restent des objectifs. À traiter avec de nouvelles activités (décision CQ V9 : pas de hausse artificielle des prix), pas dans cette phase.

