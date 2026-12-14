# Proposition : système de Renaissance cohérent (CQ phase 1, §3)

**Statut : PROPOSITION. Aucune valeur du jeu n'a été modifiée.** Les chiffres proviennent du simulateur
(`tests/progression_sim.luau`, options d'essai `biomeGate`, `stars`, `costAfter`) et doivent être validés.

## 1. Ce qui existe aujourd'hui (vérifié dans le code)
| Élément | Aujourd'hui |
|---|---|
| Stades visuels | 12 vortex nommés (`VortexStages`, Améthyste → Cosmique) pour R0 à R11 ; ensuite seulement une « intensification continue » (plus d'étincelles, rotation plus rapide). Habillage de base par stade dessiné (BASE_DESIGN.md), **en attente de validation**. |
| Bonus économique | +50 % de revenu par Renaissance, sans limite (R46 = ×24). |
| Emplacements | Exigés : 6 + 2 × R (21 dès R8). Tous perdus à la Renaissance (retour à 2), puis rachetés, 10 % plus cher par Renaissance. |
| Conservé | Dragons, mutations, collection, Index, **améliorations globales** (vitesse, force, valeur des orbes…). |
| Lien avec les biomes | **Aucun.** Une Renaissance ne demande que de l'argent et des emplacements. |
| Prix | 25 K, puis ×7 décroissant vers ×1,15 : R12 = 2,8 B, R24 = 38 B. |

**Problème constaté (simulations, voir `economie/`)** : le revenu augmente beaucoup plus vite que le prix des
Renaissances. Les nouveaux biomes donnent des raretés ×2,5 à ×2,9 plus rentables chacune, et le bonus de Renaissance
s'y ajoute. Résultat : environ 46 Renaissances en 50 h, dont 34 sans nouveau stade visuel.

## 2. Principe proposé : « un stade = un biome conquis »
Les 12 stades visuels correspondent aux 12 biomes. Chaque Renaissance majeure devient un **accomplissement
lisible** : « j'ai conquis la Forêt, ma base devient Azur ».

| Stade | Renaissance | Condition en plus de l'argent et des emplacements | Récompense concrète (proposition) |
|---|---|---|---|
| 1 Améthyste | R0 | — | — |
| 2 Azur | R1 | un œuf ramené du biome 2 | +50 % revenu ; base : socles de pierre |
| 3 Solaire | R2 | biome 3 | +50 % ; flèches du portique |
| 4 Émeraude | R3 | biome 4 | +50 % ; anneaux lumineux |
| 5 Écarlate | R4 | biome 5 + 10 espèces dans l'Index | +50 % ; fanal ; **+1 couveuse** (à valider) |
| 6 Glacier | R5 | biome 6 | +50 % ; arche |
| 7 Abysses | R6 | biome 7 + 1 mutation obtenue | +50 % ; éclats de cristal |
| 8 Aurore | R7 | biome 8 | +50 % ; **+1 lézard actif** (à valider) |
| 9 Tempête | R8 | biome 9 + 25 espèces | +50 % |
| 10 Céleste | R9 | biome 10 | +50 % ; **+1 couveuse** (à valider) |
| 11 Néant | R10 | biome 11 + 3 mutations différentes | +50 % |
| 12 Cosmique | R11 | biome 12 | +50 % ; décor final (anneaux cosmiques et planète) |
| Étoiles ★1… | R12 et + | prix à fixer + un objectif de collection par étoile | +10 % chacune (au lieu de +50 %) ; une étoile visible sur le portique et le vortex (identique pour tous, jamais vendue) |

Pourquoi :
- **Variété des objectifs** : argent, emplacements, un biome à conquérir (force, vitesse, choix de l'œuf), et parfois
  une collection. On ne fait plus que « attendre l'argent ».
- **Force et vitesse deviennent indispensables** : sans elles, pas de nouveau biome, donc pas de nouveau stade.
- **Pas de mur** : la condition de biome s'obtient en jouant (vols d'œufs), pas en attendant.
- **Après le stade 12** : les étoiles gardent un objectif à long terme, sans casser l'économie (+10 % au lieu de +50 %)
  ni la règle des vortex (identiques par stade et par nombre d'étoiles, jamais vendus).
- **Chaque dragon garde un intérêt** : les conditions d'Index et de mutations valorisent les doublons, les petites
  raretés et les fusions. Aujourd'hui, seuls les 21 meilleurs dragons comptent.

## 3. Résultats de simulation
Détail : `economie/ANALYSE_ECONOMIE.md` §3 (50 graines × 3 profils par modèle).
- **M6 (condition de biome, prix actuels)** : objectifs de jeu clairs, biome 5 atteint dès 30 min, aucune attente ajoutée
  (plus longue attente 60 min, comme aujourd'hui). Mais toujours ~45 Renaissances en 50 h.
- **M5 (condition de biome + prix ×1,6 + étoiles ×2,5)** : 12 Renaissances vers 25 h, 14 à 50 h, ce qui colle aux 12
  stades. Mais **attentes de près de 3 h** après le stade 12 : refusé par le contrôle qualité (« pas de longues périodes vides »).

**Proposition révisée** : la condition de biome (M6) pour les 12 stades, avec les prix actuels des Renaissances 1 à 11.
Au-delà, les étoiles ne doivent pas dépendre seulement de l'argent : chaque étoile demande aussi un objectif de collection
(un biome complété dans l'Index, une mutation, une fusion). Ces objectifs ne sont pas encore simulés (le simulateur ne
joue ni l'Index ni les fusions). Il faut les écrire et les simuler avant de fixer des valeurs.

## 4. Ce qu'il faut décider (rien n'est appliqué)
1. Accepter le principe « un stade = un biome » ?
2. Conditions de collection (10 / 25 espèces, mutations) : oui ou non ?
3. Récompenses concrètes (couveuses, lézard actif) : lesquelles ?
4. Étoiles après le stade 12 : bonus (+10 %), prix, et objectif de collection exigé ?
5. Garder les prix actuels des 11 premières Renaissances (recommandé : les prix plus chers créent des attentes de près de 3 h) ?
