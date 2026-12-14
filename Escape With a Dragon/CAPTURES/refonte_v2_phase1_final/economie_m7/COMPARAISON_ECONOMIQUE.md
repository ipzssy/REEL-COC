# Comparaison économique M0 / M6 / M7 / M7b (CQ final phase 1, §2)

**100 graines par profil et par modèle** (4 profils × 4 modèles = 1 600 parties simulées de 50 h). Tableaux complets :
`TABLEAUX_M7.md` (médiane [P10 – P90]) ; données brutes : `sim/`. Outils : `tests/progression_sim.luau` (option `m7`),
`tools/analyse_cq_eco.luau`, `tools/agrege_m7.py`. **Aucun prix n'est fixé ; rien n'est appliqué dans le jeu.**

| Modèle | Contenu |
|---|---|
| M0 | Jeu actuel |
| M6 | Stade R exige le biome R+2 conquis, prix actuels |
| M7 | Stade R exige « 3 dragons éclos d'œufs du biome R » ; fusion des doublons ; bonus de collection +5 % ; après R12, étoiles de maîtrise |
| M7b | M7 + coût ×1,6 par Renaissance après R11 |

## Profil « base » (médianes)
| | Renaissances 5 h | 10 h | 25 h | 50 h | Attente max à 50 h | Stagnations à 50 h | Fusions 50 h |
|---|---|---|---|---|---|---|---|
| M0 | 5 | 9 | 22 | **45** | 56 min | 13,5 | 0 |
| M6 | 5 | 9 | 23 | 45 | 58 min | 14 | 0 |
| M7 | 4 | 6 | 8 | **12** | **160 min** | **35** | 31 |
| M7b | identique à M7 | | | | | | |

Profils prudent, explorateur, occasionnel : mêmes tendances (M7 : 11 à 17 Renaissances à 50 h contre 33 à 47 pour M0 ;
occasionnel : attentes courtes dans tous les modèles, 69 min au plus en M7).

## Ce que montrent les simulations
1. **Début rapide : oui dans tous les modèles.** 1re Renaissance en moins d'1 h ; M7 ouvre même plus de biomes la 1re heure
   (biome 7 contre 4), car le joueur est poussé vers les œufs des biomes suivants.
2. **Rythme des 12 stades : seul M7 en fait de vrais accomplissements.** M0 et M6 enchaînent 45 Renaissances en 50 h
   (le 12e stade est dépassé vers 10 h et ne veut plus rien dire). M7 place R12 vers 50 h.
3. **Mais M7 crée un mur : NON acceptable en l'état.** Attente maximale médiane de 160 min et 35 stagnations à 50 h.
   Cause identifiée : dans 64 à 69 % des cas, l'objectif suivant est l'amélioration **Force**. Pour ramener 3 œufs
   d'un biome élevé, le joueur doit porter des œufs lourds, et le prix de la Force monte plus vite que ses revenus.
4. **M7b = M7 au chiffre près.** Le prix après R11 ne joue aucun rôle : c'est l'objectif de maîtrise qui limite.
   Inutile d'augmenter les prix pour ralentir la fin de partie.
5. **Fusions** : 21 à 106 fusions en 50 h selon le profil ; les doublons deviennent utiles (voir l'étude sur l'utilité des dragons).
   **Mutations découvertes** : 3 à 5 sur 8 seulement, à revoir pour qu'elles comptent dans la maîtrise.
6. **Plusieurs voies** : le profil occasionnel (sessions courtes) garde des attentes faibles dans tous les modèles ;
   l'explorateur progresse aussi vite que le joueur de base. Aucune voie n'exige d'achat.

## Recommandation (à valider)
Garder **M7 comme direction** (stades = biomes, maîtrise après R12, fusion des doublons), mais **pas tel quel**.
Avant de l'appliquer, une prochaine série de simulations devra supprimer le mur de Force par l'une de ces pistes :
- compter **n'importe quelle taille d'œuf** du biome, y compris les petits (déjà portables) ;
- ou adoucir la courbe de prix de la Force au-delà du biome 6 ;
- ou baisser l'exigence à **2 dragons** par biome.
Objectif chiffré proposé : attente maximale médiane inférieure à 60 min, comme dans M0, avec R12 entre 25 et 50 h.
