# Tableaux économiques (CQ phase 1) — valeurs actuelles, toutes PROVISOIRES

Calculés par `tools/eco_tableaux.luau` avec les formules du jeu. Revenus **de jour** (la nuit, les trajets sont 2 fois plus courts : revenu ×2), **avant** les bonus globaux (valeur de vente, Renaissance, amis, Index), sauf mention.

**Emplacement :** la position d'un dragon dans la base n'a aucun effet sur son revenu (la durée du trajet dépend de l'espèce et de sa vitesse, pas de la dalle). Seul le **nombre** d'emplacements compte : 21 au maximum produisent.

## 1. Revenu par rareté de dragon (moyenne des espèces, œuf Petit, mutation Normale)

| Rareté | Espèces | Mult. | Trajet | Pièces/min niv. 1 | Niv. 30 + vitesse 12 | Gain | Coût niv. 30 | Coût vitesse 12 | Rentabilité des améliorations | Biomes (œufs) |
|---|---|---|---|---|---|---|---|---|---|---|
| Commun | 15 | ×1 | 9.2 s | 37 | 269 | ×7.1 | 2.48M | 28.0K | 10832 min | 1–4 |
| Peu commun | 12 | ×2.5 | 8.4 s | 114 | 823 | ×7.2 | 6.21M | 70.1K | 8860 min | 1–5 |
| Rare | 12 | ×6 | 8.9 s | 292 | 2.10K | ×7.2 | 14.9M | 168K | 8339 min | 1–6 |
| Épique | 10 | ×15 | 7.5 s | 912 | 6.53K | ×7.2 | 37.2M | 420K | 6702 min | 2–7 |
| Légendaire | 10 | ×40 | 8.3 s | 2.48K | 17.8K | ×7.2 | 99.3M | 1.12M | 6543 min | 3–8 |
| Mythique | 8 | ×100 | 6.3 s | 8.25K | 59.1K | ×7.2 | 248M | 2.80M | 4934 min | 4–9 |
| Divin | 6 | ×260 | 7.5 s | 21.2K | 152K | ×7.2 | 645M | 7.29M | 4987 min | 5–10 |
| Cosmique | 6 | ×700 | 6.3 s | 75.0K | 538K | ×7.2 | 1.73B | 19.6M | 3798 min | 6–11 |
| Céleste | 5 | ×1800 | 5.2 s | 227K | 1.63M | ×7.2 | 4.47B | 50.4M | 3216 min | 7–12 |
| Transcendant | 4 | ×5000 | 5.7 s | 657K | 4.71M | ×7.2 | 12.4B | 140M | 3099 min | 8–12 |
| Secret | 3 | ×14000 | 6.5 s | 1.67M | 12.0M | ×7.2 | 34.7B | 392M | 3406 min | 9–12 |
| Primordial | 2 | ×40000 | 5.6 s | 5.99M | 42.9M | ×7.2 | 99.3B | 1.12B | 2719 min | 10–12 |

Les améliorations individuelles coûtent proportionnellement à la rareté : leur durée de rentabilité est **la même pour toutes les raretés**. Un dragon Commun amélioré (×6.9) reste loin d'un dragon de rareté supérieure non amélioré (×2,5 à ×40 par rang).

## 2. Multiplicateurs (dragon de référence : Brindeflamme, 34 pièces/min)

| Facteur | Effet sur le revenu | Remarque |
|---|---|---|
| Taille Petit | ×1.00 | 40 % des œufs |
| Taille Moyen | ×1.17 | 30 % des œufs |
| Taille DemiGrand | ×1.17 | 17 % des œufs |
| Taille Grand | ×1.50 | 9 % des œufs |
| Taille Gros | ×1.67 | 4 % des œufs |
| Mutation Normal | ×1.00 | prod ×1, vol ×1, puissance +0 ; — % |
| Mutation Or | ×1.58 | prod ×1.5, vol ×1.05, puissance +5 ; 6 % |
| Mutation Diamant | ×2.38 | prod ×2, vol ×1.1, puissance +10 ; 2.5 % |
| Mutation ArcEnCiel | ×3.83 | prod ×3, vol ×1.15, puissance +15 ; 1 % |
| Mutation Radioactif | ×5.40 | prod ×4, vol ×1.2, puissance +20 ; 0.4 % |
| Mutation Galactique | ×9.17 | prod ×6, vol ×1.25, puissance +30 ; 0.15 % |
| Mutation Spectral | ×13.65 | prod ×8, vol ×1.3, puissance +40 ; 0.06 % |
| Mutation Astral | ×23.33 | prod ×12, vol ×1.4, puissance +50 ; 0.02 % |
| Niveau 5 | ×1.50 | coût cumulé 293 (Commun Petit) |
| Niveau 10 | ×2.00 | coût cumulé 2.14K (Commun Petit) |
| Niveau 20 | ×3.17 | coût cumulé 74.4K (Commun Petit) |
| Niveau 30 | ×4.33 | coût cumulé 2.48M (Commun Petit) |
| Vitesse de vol 4 | ×1.20 | coût cumulé 556 |
| Vitesse de vol 8 | ×1.40 | coût cumulé 4.19K |
| Vitesse de vol 12 | ×1.60 | coût cumulé 28.0K |
| Valeur des orbes niv. 10 | ×1.83 | global |
| Valeur des orbes niv. 20 | ×2.83 | global |
| Valeur des orbes niv. 40 | ×4.83 | global |
| Renaissance 1 | ×1.50 | global, permanent |
| Renaissance 5 | ×3.33 | global, permanent |
| Renaissance 12 | ×6.67 | global, permanent |
| Renaissance 24 | ×12.50 | global, permanent |
| Renaissance 46 | ×23.00 | global, permanent |
| Nuit | ×2.00 | 1 min sur 6 |
| Amis (3) | ×1.15 | global |

## 3. Lézards par rareté (transport des orbes vers la vente)

| Rareté | Espèces | Vitesse | Capacité | Débit (sans amélioration) | Dragons servis (trajet 9 s) | Prix moyen | Chance au Roll (niv. 0) |
|---|---|---|---|---|---|---|---|
| Commun | 12 | 10.1 | 1.3 | 11 orbes/min | 1.7 | 250 | 72.6 % |
| Peu commun | 10 | 12.1 | 1.5 | 15 orbes/min | 2.2 | 1.05K | 19.5 % |
| Rare | 9 | 14.3 | 2.4 | 28 orbes/min | 4.2 | 4.41K | 5.67 % |
| Épique | 8 | 16.5 | 2.1 | 28 orbes/min | 4.1 | 18.5K | 1.62 % |
| Légendaire | 7 | 19.0 | 3.1 | 46 orbes/min | 6.9 | 77.7K | 0.459 % |
| Mythique | 5 | 21.2 | 3.2 | 52 orbes/min | 7.8 | 326K | 0.106 % |
| Divin | 4 | 23.1 | 4.2 | 74 orbes/min | 11.1 | 1.37M | 0.0273 % |
| Cosmique | 2 | 25.7 | 4.5 | 86 orbes/min | 12.9 | 5.76M | 0.0044 % |
| Céleste | 1 | 28.1 | 5.0 | 103 orbes/min | 15.4 | 24.2M | 0.000709 % |
| Transcendant | 1 | 29.6 | 5.0 | 107 orbes/min | 16.1 | 101M | 0.000229 % |
| Secret | 1 | 31.9 | 6.0 | 137 orbes/min | 20.5 | 427M | 7.38e-05 % |

Le revenu réel est **le plus petit** entre la production des dragons et le débit des lézards (plus la vente à la main). Débit ×(1 + 8 % × niveau « Vitesse des lézards », max 25).

## 4. Coûts

| Emplacement | R0 | R5 | R10 | R20 |
|---|---|---|---|---|
| Emplacement 3 | 150 | 225 | 300 | 450 |
| Emplacement 6 | 558 | 837 | 1.11K | 1.67K |
| Emplacement 9 | 2.08K | 3.12K | 4.16K | 6.24K |
| Emplacement 12 | 7.74K | 11.6K | 15.4K | 23.2K |
| Emplacement 15 | 28.8K | 43.2K | 57.6K | 86.5K |
| Emplacement 18 | 107K | 161K | 214K | 322K |
| Emplacement 21 | 400K | 600K | 800K | 1.20M |

| Amélioration globale | Niv. 1 | Niv. 10 | Dernier niveau | Max | Total |
|---|---|---|---|---|---|
| Chance de Roll | 500 | 99.1K | 12.6B | 30 | 28.4B |
| Emplacements de Roll | 5.00K | 2.56M (niv. 4) | 2.56M | 4 | 2.92M |
| Force | 250 | 12.9K | 529B | 50 | 1.49T |
| Lézards actifs | 1.00K | 10.9M (niv. 9) | 10.9M | 9 | 15.9M |
| Valeur des orbes | 300 | 27.1K | 90.9B | 40 | 230B |
| Vitesse | 250 | 17.1K | 207M | 30 | 553M |
| Vitesse des lézards | 200 | 13.7K | 15.8M | 25 | 42.2M |

| Renaissance | Coût | Cumul | Emplacements exigés | Multiplicateur après |
|---|---|---|---|---|
| R1 | 25.0K | 25.0K | 6 | ×1.5 |
| R2 | 175K | 200K | 8 | ×2.0 |
| R3 | 979K | 1.17M | 10 | ×2.5 |
| R4 | 4.43M | 5.61M | 12 | ×3.0 |
| R5 | 16.4M | 22.1M | 14 | ×3.5 |
| R6 | 51.1M | 73.2M | 16 | ×4.0 |
| R7 | 134M | 207M | 18 | ×4.5 |
| R8 | 306M | 514M | 20 | ×5.0 |
| R9 | 615M | 1.13B | 21 | ×5.5 |
| R10 | 1.10B | 2.23B | 21 | ×6.0 |
| R11 | 1.82B | 4.06B | 21 | ×6.5 |
| R12 | 2.78B | 6.84B | 21 | ×7.0 |
| R16 | 9.16B | 32.6B | 21 | ×9.0 |
| R20 | 20.0B | 94.8B | 21 | ×11.0 |
| R24 | 37.8B | 216B | 21 | ×13.0 |
