# Simulations V324 (brief §19) — 2026-12-19

Toutes les valeurs restent **PROVISOIRES**. Aucune valeur d'équilibrage n'a été changée après ces simulations :
elles montrent que le nouveau début tient sans réglage supplémentaire.

## 1. Début de partie (30 premières minutes)

Outil : `lune run tools/sim_debutant 30 v324=1 [intro=s]` (nouveau mode `v324` dans `tests/progression_sim.luau` :
introduction, aucun lézard offert, cadeau du jour 1 = 150, 1er lézard adopté au levier pour 250, vente à la main au
tapis tant qu'aucun lézard ne travaille). Médianes de 18 parties (6 heures d'arrivée × 3 graines).
Fichiers bruts : `CAPTURES/v324/sim_debut_*.txt`.

| Scénario (le joueur vend aussi à la main) | 1er lézard | 4e habitat | Gagné en 30 min | Temps morts > 60 s |
|---|---|---|---|---|
| Ancien début, lézard offert (référence) | offert à 0:00 | 3:34 | 33 043 | 0 |
| **V324, introduction 90 s** | **4:32** | **5:27** | **30 489 (−8 %)** | **0** |
| V324, introduction 150 s (joueur lent) | 5:32 | 6:27 | 28 525 (−14 %) | 0 |

Joueur qui ne vend jamais à la main (lézards seuls) : V324 21 296 pièces, 4 temps morts par partie (référence
26 056, 5 temps morts). Le premier lézard est payé vers 4:30–5:30 : le Roll gratuit reste utile tout de suite,
l'adoption arrive dans les 5 premières minutes. Point à surveiller : la simulation achète l'habitat 3 avec le cadeau
(150) avant le lézard ; le tutoriel visuel indique d'abord le tapis de vente puis le levier.

## 2. Nid perché (§13)

Outil : calcul exact à partir de `EGG_DATABASE.json` (`CAPTURES/v324/sim_nid_perche.txt`). Le nid perché tire la
rareté 2 fois et garde la meilleure (`GameConfig.NidPerche.TiragesRarete`). Un nid sur quatre par biome.

| Biome | Rare ou mieux, nid au sol | Nid perché |
|---|---|---|
| Prairie | 6,9 % | 13,4 % |
| Forêt | 8,9 % | 17,0 % |
| Désert | 9,5 % | 18,1 % |
| Marais | 18,4 % | 33,4 % |
| Glace | 59,2 % | 83,3 % |

Les biomes 6 à 12 ne contiennent déjà que des raretés Rare ou mieux : le double tirage y favorise les plus hautes.
Le vol rapide raccourcit l'aller vers les nids, pas le retour avec l'œuf (VOL_V324.md) : les gardiens restent utiles.

## 3. Vitesse et biomes

Les formules de vitesse, de portage et des gardiens ne changent pas en V324 (hors vol, VOL_V324.md) : la simulation
longue existante reste valable (biome 2 accessible à 0:00, biome 5 vers 48 min, 1er œuf hors du biome 1 vers 59 min).
