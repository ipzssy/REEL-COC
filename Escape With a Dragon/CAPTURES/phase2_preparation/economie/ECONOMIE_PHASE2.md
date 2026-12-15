# Économie phase 2 — prix, courbes et mesures proposés (À VALIDER, rien n'est fixé)

Configuration retenue par la consigne : **C** (V1 + V2 + V3, bonus de Rebirth réduits : couveuses +1 aux
Renaissances 4 et 8, lézards actifs +1 aux 3/6/9, vol +1 % aux 5 et 10). Règles simulées : toutes les tailles d'œufs
comptent, **2 espèces du biome suffisent**. Campagne 3 : 2 configurations × 4 profils × 100 graines, 50 h de jeu
chacune (SIMULATION, pas des joueurs réels). Données : `sim3/`.

## 1. Prix proposés (valeurs actuelles de GameConfig, toutes PROVISOIRES)
Courbes : `courbe_renaissances.svg`, `courbe_forge.svg`. Données complètes : `prix_proposes.json`.

### Renaissances (n° 12 = 1re étoile de maîtrise)
| Renaissance | Prix (pièces) | Emplacements exigés | Multiplicateur après |
|---|---|---|---|
| 1 | 25 k | 6 | ×1,5 |
| 2 | 175 k | 8 | ×2 |
| 3 | 979 k | 10 | ×2,5 |
| 4 | 4,44 M | 12 | ×3 |
| 5 | 16,5 M | 14 | ×3,5 |
| 6 | 51,1 M | 16 | ×4 |
| 7 | 135 M | 18 | ×4,5 |
| 8 | 307 M | 20 | ×5 |
| 9 | 616 M | 21 | ×5,5 |
| 10 | 1,11 Md | 21 | ×6 |
| 11 | 1,82 Md | 21 | ×6,5 |
| 12 | 2,78 Md | 21 | ×7 |

### Forge (prix d'un niveau)
| Amélioration | Niveaux | 1er niveau | 10e niveau | Dernier niveau | Total pour tout acheter |
|---|---|---|---|---|---|
| Vitesse des lézards | 25 | 200 | 13,7 k | 15,8 M | 42,3 M |
| Vitesse | 30 | 250 | 17,2 k | 208 M | 554 M |
| Force | 50 | 250 | 12,9 k | 530 Md | 1,49 T |
| Valeur des orbes | 40 | 300 | 27,2 k | 91 Md | 231 Md |
| Chance de Roll | 30 | 500 | 99,2 k | 12,6 Md | 28,4 Md |
| Lézards actifs | 9 | 1 k | 11 M | 11 M | 16 M |
| Emplacements de Roll | 4 | 5 k | 2,56 M | 2,56 M | 2,92 M |

### Niveaux individuels des dragons (dragon de référence ; le coût suit la rareté et la taille)
niv. 2 : 40 · niv. 5 : 115 · niv. 10 : 661 · niv. 15 : 3,82 k · niv. 20 : 22 k · niv. 31 : 1,04 M. Gain : +12 % de production par niveau.

## 2. Résultats (médianes de 100 parties par profil)
| Mesure | C base | C prudent | C explorateur | C occasionnel |
|---|---|---|---|---|
| 12 biomes avant 25 h | 100 % | 99 % | 100 % | 100 % |
| 1re étoile avant 25 h | 92 % | 91 % | 92 % | 100 % |
| Étoiles à 50 h | 8 | 8 | 9 | **30** |
| **Plus long temps sans Renaissance, avant les 12 biomes** | 4 h 42 | 5 h 01 | 4 h 45 | 2 h 15 |
| Plus long temps sans Renaissance, sur 50 h | 7 h 44 | 7 h 45 | 7 h 43 | 3 h 06 |
| **Plus long temps sans progrès significatif, sur 25 h** | 4 h 15 | 4 h 12 | 4 h 24 | 2 h 31 |
| Plus longue période sans AUCUN progrès (achats compris), sur 25 h | 2 h 10 | 2 h 20 | 2 h 06 | 1 h 04 |

Définitions :
- **sans Renaissance** : temps de jeu entre deux Renaissances ;
- **sans progrès significatif** : ni Renaissance, ni nouveau biome volé, ni nouvelle entrée d'Index, ni collection
  complétée (les achats et les doublons ne comptent pas) ;
- **sans aucun progrès** : l'ancienne mesure, où un achat compte.

Ce que cela montre :
- Avant les 12 biomes, l'attente sans Renaissance la plus longue dure **4 h 40 à 5 h** (Renaissances 8 à 11). Elle vient
  presque toujours de la condition « 2 dragons du biome » : en 100 parties « base », 95 attentes de plus d'une heure à
  la Renaissance 9 (biome 11), 31 à la 8, 17 à la 7. Le joueur achète des améliorations pendant ce temps (le progrès
  « tout compris » ne dépasse pas 2 h 10), mais rien de marquant ne se passe pendant 4 heures.
- Proposition à simuler ensuite (non faite) : rendre les œufs des biomes 9 à 12 un peu plus souvent issus des espèces
  du biome, ou accepter 1 espèce du biome pour les Renaissances 9 à 11. **Je n'ai rien changé.**
- Le profil occasionnel reste beaucoup trop rapide après les 12 biomes (30 étoiles à 50 h contre 8) : cela vient de
  l'incubation hors ligne, conservée comme le demande la consigne. Décision à prendre.

## 3. Étoiles de maîtrise par activités variées (proposition P2_K, simulée, non intégrée)
Cinq familles : exploration (10 œufs volés dans les biomes 10 à 12), captures (40 œufs volés), fusions (5),
collections (collection complète ou nouvelle mutation), dragons (2 dragons au niveau 10). L'étoile k exige k points
nouveaux, mais une famille compte au plus 1 + ⌊k/2⌋ points : impossible de tout faire avec une seule activité.

| Mesure | K base | K prudent | K explorateur | K occasionnel |
|---|---|---|---|---|
| 1re étoile avant 25 h | 96 % | 94 % | 96 % | 100 % |
| Étoiles à 50 h | 12 | 12 | 13 | 42 |
| Plus long temps sans Renaissance sur 50 h | 6 h 52 | 7 h 00 | 6 h 42 | 2 h 38 |

- Le parcours des 12 biomes est identique à C (les étoiles ne commencent qu'après).
- Les étoiles arrivent plus vite (12 au lieu de 8 à 50 h) et la plus longue attente raccourcit d'environ 50 min.
- Les seuils (10, 40, 5, 2) sont des PROPOSITIONS : on peut les relever si l'on veut garder 8 étoiles à 50 h.

## Limites
- Simulation : joueurs modélisés, pas de vrais joueurs ; habileté et choix tirés au hasard.
- Les attentes ne disent pas si le joueur s'ennuie : il peut collectionner, fusionner ou améliorer.
- Les mesures « sans progrès significatif » ne comptent pas les fusions ni les niveaux de dragons.
- Aucun prix ni règle n'est modifié dans le jeu.
