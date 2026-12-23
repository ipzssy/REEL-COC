# ECONOMY.md — toutes les valeurs sont PROVISOIRES

Formules : `Shared/Logic/Economy.luau` (testées). Paramètres : `Shared/Config/GameConfig.luau`.

## Valeur d'une orbe
`base × rareté × mutation × taille × (1 + puissance/100) × (1 + 0,12 × (niveau−1))`
puis à la vente : `× (1 + 0,10 × niv. valeur) × (1 + 1 × Rebirth) × (1 + bonus amis)` (+50 % par Rebirth avant le 2026-12-17).

| Rareté | ×prod | Rareté | ×prod |
|---|---|---|---|
| Commun | 1 | Divin | 260 |
| Peu commun | 2,5 | Cosmique | 700 |
| Rare | 6 | Céleste | 1 800 |
| Épique | 15 | Transcendant | 5 000 |
| Légendaire | 40 | Secret | 14 000 |
| Mythique | 100 | Primordial | 40 000 |

Mutations : Normal 1 · Or 1,5 · Diamant 2 · Arc-en-ciel 3 · Radioactif 4 · Galactique 6 · Spectral 8 · Astral 12.
Tailles (puissance) : 1 / 1,15 / 1,3 / 1,5 / 1,8 ; fréquence 40/30/17/9/4 %.

## Rythme
- Trajet : `tripSeconds × 16 / vitesse`, ÷2 la nuit, minimum 1,5 s. Dragon de départ ≈ 8-9 s → ~7 orbes/min.
- Emplacement n (au-delà des 2 gratuits, 8 au plus depuis le 2026-12-17) : `150 × 2^(n−3) × (1 + 0,10 × Rebirth)` →
  150, 300, 600, 1 200, 2 400, 4 800 (avant : `150 × 1,55^(n−3)`, 21e ≈ 400 k). Voir « Bases compactes ».
- Rebirth (corrigé en phase 7, 2026-12-11, NON validé) : le prix de la Renaissance suivante, quand on en a déjà fait r,
  vaut `25 000 × Π_{i<r} (1,15 + 5,85 × 0,76^i)` (`Economy.rebirthCost(r, …)`) : ×7 entre la 1re et la 2e, puis
  multiplicateur dégressif vers ×1,15 (plancher choisi par l'utilisateur, conservé). **Et** au moins
  `min(8, 4 + 2 r)` emplacements débloqués (avant le 2026-12-17 : `min(21, 6 + 2 r)`).

  | Renaissance n° | 1re | 2e | 3e | 6e | 11e | 21e | 51e |
  |---|---|---|---|---|---|---|---|
  | Coût actuel | **25 000** | 175 000 | 979 k | ≈ 51,1 M | ≈ 1,82 B | ≈ 23,7 B | ≈ 1,71 T |
  | Avant (phase 6) | 15 000 | 150 000 | 1,12 M | ≈ 101 M | ≈ 4,07 B | ≈ 41,1 B | ≈ 2,83 T |
  Multiplicateur permanent `1 + r` (avant le 2026-12-17 : `1 + 0,5 r`). Perdus : argent + emplacements achetés. Conservés : dragons (niveaux et
  vitesse de vol compris), mutations, collection, Index, lézards, œufs, améliorations du panneau.
- Améliorations : `base × croissance^niveau` (tableau dans GameConfig.Upgrades).
- Améliorations individuelles d'un dragon (phase 6, `GameConfig.DragonUpgrades`) — prix `base × ×prod rareté ×
  ×puissance taille × croissance^index` :
  - Niveau : base 40, croissance 1,42, +12 % de valeur d'orbe par niveau, max 30 ;
  - Vitesse de vol : base 60, croissance 1,6, +5 % de vitesse par niveau (trajets plus courts), max 12.
- Lézards actifs (CQ V248) : `500 × 3,2^niveau` (avant 1 000, voir « Première expérience »).
- Lézard : prix `250 × 4,2^rang` ; poids de Roll `1000 / 3,1^rang` ; chance +8 %/niveau/rang.

## Bases compactes (décision du propriétaire, 2026-12-17) — `tools/sim_emplacements.luau`
Abandon des 21 emplacements visibles : 2 au départ, 4 après les premières améliorations, 6 = objectif principal,
8 au plus (6 possible : `Base.MaxProductionSlots`). Inventaire illimité, indépendant des dragons actifs.
Compensation retenue (la plus simple, testée contre un multiplicateur fixe de valeur d'orbe et un bonus par habitat) :
**+100 % de vente par Renaissance au lieu de +50 %**. Raison : la perte n'apparaît qu'après la 2e Renaissance (l'ancien
modèle exigeait 10, 12... 21 emplacements) ; un bonus fixe ou par habitat gonflait le début de partie (×2,5 à ×4 à 30 min).

Joueur « actif », médianes sur 6 graines (7, 3, 11, 29, 41, 57), heures de jeu :

| | Revenu 10 min | 1 h | 3 h | 10 h | 24 h | R1 | R2 | R3 | R5 | R8 | R10 | R12 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Avant (21 empl., +50 %) | 282/min | 7,0 K | 150 K | 2,42 M | 32,9 M | 0,68 h | 1,14 | 1,66 | 4,29 | 10,8 | 15,7 | 20,7 |
| 8 empl., sans compensation | 282 | 5,8 K | 111 K | 638 K | 5,6 M | 0,72 | 1,26 | 1,73 | 4,73 | 15,9 | > 24 h | > 24 h |
| **8 empl., +100 % (retenu)** | 282 | 12,1 K | 246 K | 2,60 M | 20,6 M | 0,69 | 1,10 | 1,50 | 3,39 | 10,7 | 16,2 | 23,4 |
| 6 empl., +100 % | 282 | 12,1 K | 230 K | 2,29 M | 21,0 M | 0,69 | 1,10 | 1,49 | 3,42 | 10,6 | 17,2 | > 24 h |
Le revenu en pièces/min n'est pas comparable d'une ligne à l'autre après R1 (multiplicateur différent) : ce sont les
moments des Renaissances qui comptent (même coût). Écart retenu/avant : ±10 % jusqu'à R10, R5 un peu plus tôt, R12 +13 %.

| Emplacement | 3e | 4e | 5e | 6e | 7e | 8e | 9e → 21e |
|---|---|---|---|---|---|---|---|
| Prix avant (R0) | 150 | 232 | 360 | 558 | 865 | 1 340 | 2 080 → 400 K |
| **Prix retenu (R0)** | 150 | 300 | 600 | 1 200 | 2 400 | 4 800 | — |
| Atteint vers (graine 7 / médiane 8 graines) | 6 min | 12 / 15 min | 29 / 39 min | 32 / 44 min | — | 74 / 87 min | — |
Condition de Renaissance : R1 4 emplacements, R2 6, R3 et suivantes 8 (jamais au-delà du plafond, testé avec 6 et 8).
Le prix des emplacements pèse peu (croissance 1,55, 2, 2,5 ou 3 : mêmes Renaissances à ±5 %).

Biomes (joueur simulé, 120 h, médianes 6 graines) — sensibles au modèle d'achat :
| | Biome 7 | Biome 8 | Biome 10 | Biome 12 | R20 | R50 |
|---|---|---|---|---|---|---|
| Avant, joueur d'origine | 9,5 h | 13,5 h | 27,7 h | 45,6 h | 41,6 h | 86,5 h |
| Retenu, joueur d'origine | 13,7 h | 19,5 h | 32,6 h | 40,5 h | 39,5 h | 75,8 h |
| Avant, force/vitesse rentables en 10 min* | 8,8 h | 10,6 h | 18,6 h | 33,0 h | 34,0 h | 74,4 h |
| Retenu, force/vitesse rentables en 10 min* | 8,3 h | 11,2 h | 17,5 h | 30,2 h | 32,0 h | 64,0 h |
*Le joueur simulé d'origine n'achète force et vitesse qu'en dehors de l'épargne de la Renaissance, c'est-à-dire surtout
pendant le long rachat des 21 emplacements ; avec 8 emplacements ce rachat est court et le biome 8 recule. Avec la
règle `biomeHorizon = 600` (la force/vitesse qui ouvre un biome reste achetée si rentable en 10 min), les deux modèles
sont équivalents : `tests/progression.spec.luau` juge désormais l'accès aux biomes avec cette règle (médiane 8, minimum 8).

Migration des sauvegardes (schéma v3, `ProfileSchema.clampSlots`, test `tests/migration_emplacements.spec.luau`) :
emplacements ramenés à 8 ; dragons posés au-delà (ou en double, ou sur un emplacement invalide) rangés dans
l'inventaire, **aucun dragon supprimé** ; emplacements retirés remboursés à l'ancien prix payé (21 → 8 : 1,12 M à R0,
1,46 M à R3, 2,25 M à R10). Contrôle refait à chaque chargement (si le plafond passe à 6, les 7e-8e sont rendus au prix actuel).

## Première expérience — 30 premières minutes (CQ V248, 2026-12-18) — `tools/sim_debutant.luau`
Simulation à événements discrets (`Sim.debutant`, pas de 0,25 s comme le serveur) avec les VRAIS modules : vols
groupés (`VolsGroupes` + `HabitatsVol.Production` : 1er lot 2 orbes, puis ~36 s), durée de vol (`TrajectoireVol`,
habitats réels), lézards (`LizardService` : 1 orbe par voyage pour le Lézardeau, trajet de 34 studs), prix de GameConfig.
Aucune injection : 0 pièce, Brindeflamme Moyen à poser soi-même, un Lézardeau. Hypothèses (PROVISOIRES, à confronter à
`Invoke("journalNouveauJoueur")`) : base atteinte en 15 s, pose 5 s, œuf du biome 1 en 64 s aller-retour (réussite 90 %),
zone sauvage fermée la nuit, 1er œuf éclos en ≤ 30 s, achats rentables en moins de 15 min. Médianes de 18 parties
(6 heures d'arrivée dans le cycle jour/nuit × 3 graines). « Temps mort » = plus de 60 s sans action possible ni
récompense notable (le revenu passif des lézards ne compte pas).

| Moment (min:s) | Lézards seuls, avant | Lézards seuls, **retenu** | Vente à la main, avant | Vente à la main, **retenu** |
|---|---|---|---|---|
| Dragon de départ posé | 0:20 | 0:20 | 0:20 | 0:20 |
| 1er décollage / 1re orbe déposée | 0:41 / 0:47 | 0:41 / 0:47 | 0:41 / 0:47 | 0:41 / 0:47 |
| 1er revenu | 0:51 | 0:51 | 0:51 | 0:51 |
| 1er œuf ramené / 1re éclosion | 2:04 / 2:30 | 2:04 / 2:30 | 2:04 / 2:30 | 2:04 / 2:30 |
| 1re amélioration (niveau du dragon, 46) | 2:38 | 2:38 | 2:38 | 2:38 |
| 3e habitat acheté (150) | 8:09 | 8:09 | 6:46 | 6:46 |
| 4e habitat acheté (300) | 13:33 | 13:33 (1/18 après 30 min) | 13:14 | 13:14 |
| Temps morts > 60 s (nombre, total) | 5, 6:32 | 5, 6:30 | 0 | 0 |
| Gagné en 30 min | 2 677 | **4 022** | 7 652 | **9 318** |
| Revenu à 30 min (pièces/min) | 266 | **312** | 348 | **540** |

Constats :
1. **Goulot du Lézardeau** : 1 orbe par voyage (~0,14 orbe/s), soit à peu près la production d'un seul dragon. Dès le
   2e dragon, le joueur qui ne vend pas à la main voit son collecteur se remplir sans gagner plus.
2. **Temps morts = la nuit** : chaque cycle de 6 min laisse ~70 à 84 s sans rien à faire (nuit de 60 s + fin de jour
   trop courte pour un vol de 64 s) au joueur qui ne vend pas à la main ; aucun temps mort s'il ramasse et vend.
3. Les vols groupés retardent la 1re orbe de ~27 s après la pose (lot de 2 orbes de 10,3 s + vol). `PremierLot = 1`
   l'avancerait de 11 s (0:47 → 0:36) sans rien changer d'autre (proposition, fichier `HabitatsVol.luau` d'un autre chantier).
4. Le prix du 3e habitat compte peu : 100 au lieu de 150 → 6:04 au lieu de 6:46 (vente à la main), R1 0,73 h au lieu
   de 0,69 h : **non appliqué**.
5. La simulation longue (`Sim.run`, pas de 2 s, modèle continu) est plus optimiste au début (282/min à 10 min,
   1,2 K/min à 30 min) : elle suppose des lézards toujours suffisants et des achats immédiats.
6. Biomes (simulation longue v10, règle « porte ») : biomes 1 à 4 accessibles dès le départ, biome 5 vers 49 min ; le
   joueur simulé reste au biome 1 puis vole son 1er œuf hors biome 1 vers 63 min (biomes 2-4 peu rentables pour lui).

**Appliqué (PROVISOIRE)** : `GameConfig.Upgrades.LizardSlots.Base` 1 000 → **500** (2e lézard actif = 500 + 250 pour
l'adopter). Gain net sur 30 min (+50 % gagné, lézards seuls ; +22 % à la main) et Renaissances inchangées
(`lune run tools/sim_emplacements actuel x x x x x x 500`, 6 graines) :

| | Revenu 10 min | 30 min | 1 h | R1 | R2 | R3 | R5 | R8 | R10 | R12 |
|---|---|---|---|---|---|---|---|---|---|---|
| Avant (1 000) | 282/min | 1,21 K | 12,1 K | 0,69 h | 1,10 | 1,50 | 3,39 | 10,74 | 16,24 | 23,43 |
| Retenu (500) | 382/min | 1,18 K | 11,9 K | 0,68 h | 1,07 | 1,52 | 3,39 | 10,75 | 16,24 | 23,41 |

Propositions non appliquées (hors de mes fichiers ou de mon mandat) : `HabitatsVol.Production.PremierLot = 1` ; une
activité de nuit pour le débutant (la vente à la main, le Roll gratuit et les éclosions sont déjà possibles la nuit :
l'assistance pourrait les proposer quand l'arche se ferme) ; Lézardeau de départ à 2 orbes par voyage (catalogue généré).

## Incubation
Interpolation géométrique entre petit et gros (tableau du brief). Exemple Commun : 15 s, 32 s, 67 s, 141 s, 300 s.
Nuit : vitesse ×2. Continue hors ligne (horodatages serveur).

## Hors ligne
Production × 60 % plafonnée à 12 h ; argent seulement via le débit des lézards ; collecte plafonnée à 60 orbes.

## Statistiques affichées (CQ phase 6 — une grandeur = un nom)
| Nom affiché | Calcul | Où |
|---|---|---|
| Valeur d'une orbe | base × rareté × mutation × taille × puissance × niveau × multiplicateurs de vente | fiche du dragon, éclosion, fusion (même calcul partout) |
| Orbes/min | `60 / temps par orbe` (de jour ; ×2 la nuit) | carte du dragon, total de la base |
| Pièces/min | `pièces/orbe × orbes/min × multiplicateurs de vente` | carte du dragon, total de la base |
| Temps par orbe (s) | `durée de l'espèce × 16 / vitesse de vol`, minimum 1,5 s | carte du dragon |
| Vitesse de vol | vitesse de l'espèce × taille × (1 + 5 % × niveau de vol) | carte du dragon, éclosion |
| Puissance | puissance tirée à l'éclosion, +1 % de valeur par point | carte du dragon |
| Multiplicateurs de vente | Renaissance × Valeur des orbes × Amis (détaillés) | en-tête « Mes dragons » |
« Pièces/min » suppose que les lézards suivent (débit suffisant), ce que l'en-tête indique.

## Simulation de progression v2 (CQ phase 6) — `tests/progression_sim.luau`
Joueur gratuit simulé avec les vraies formules et catalogues : espèces réelles par rareté et biome, **tailles,
mutations naturelles, améliorations individuelles des dragons (niveau, vitesse de vol), vitesse et nombre de lézards
actifs, jour/nuit explicite (trajets ×2, pas d'œuf la nuit), hors ligne avec le vrai `OfflineProgress.compute`,
bonus d'amis, bonus d'Index hypothétique, multiplicateur de Renaissance**. Achats rangés par rentabilité sur le revenu
moyen jour+nuit ; Renaissance quand rien n'est rentable sous l'horizon d'épargne de la stratégie.
`lune run tools/sim_progression <stratégie> <graine> [heures] [renaissances]` ; résultats bruts dans
`REFERENCES/simulations_phase6/` ; `tests/progression.spec.luau` vérifie les jalons dans `tools/check.sh`.

Résultats avec le plancher ×1,15 (choix provisoire de l'utilisateur, 2026-12-10). « Ne » = n-ième Renaissance faite.
| Stratégie (aucun achat Robux) | 1re | 5e | 10e | 20e | 40e | 50e | Biome 12 | Plus grand saut* |
|---|---|---|---|---|---|---|---|---|
| Actif, graine 7 | 0,4 h | 6,3 h | 23,1 h | 54,2 h | 87,3 h | 107,7 h | 55,3 h | ×2,18 (3e) |
| Actif, graine 21 | 0,6 h | 6,8 h | 22,1 h | 44,1 h | 69,5 h | 89,9 h | 44,1 h | ×4,43 (33e)** |
| Actif, graine 99 | 0,4 h | 5,2 h | 20,3 h | 45,7 h | 83,7 h | 111 h | 50,8 h | ×2,24 |
| Amis (3 amis, +15 %) | 0,4 h | 6,3 h | 23,7 h | 42,2 h | 75,3 h | 89,7 h | 42,3 h | ×2,58 (3e) |
| Explorateur (force/vitesse d'abord) | 0,4 h | 6,4 h | 24,7 h | 57 h | 115 h | 146,7 h | 98,6 h | ×2,18 |
| Prudent (achète tout avant) | 0,8 h | 7,4 h | 12,7 h | 25,8 h | 52,3 h | 75,7 h | 11,5 h | ×5,08 (17e)** |
| Index +1 %/espèce (HYPOTHÈSE) | 0,4 h | 5,8 h | 16,4 h | 34,4 h | 60,5 h | 74,5 h | 29,9 h | ×2,23 |
| Occasionnel 2 h/jour (calendaire) | 0,4 h | 73,5 h | 266 h (11 j) | 577 h | 792 h | 984 h (41 j) | 456 h (19 j) | sans objet*** |
| Soir 1 h/jour (calendaire) | 0,4 h | 169 h | 720 h (30 j) | 1 224 h | 1 537 h | 1 800 h (75 j) | 840 h (35 j) | sans objet*** |

*rapport entre deux écarts successifs. **saut ponctuel après un écart très court (0,6 h → 2,5 h) : pas un mur.
***en temps calendaire, les écarts sont des multiples d'un jour (on renaît en début de session) : le rapport n'a pas de sens.
Gains hors ligne : 61,5 T (occasionnel), 119 T (soir).

Constats :
- Les 12 biomes et la 50e Renaissance sont atteints **sans aucun achat** par toutes les stratégies.
- Aucun blocage ; avec ×1,15 la fin de partie ne s'allonge plus (écarts de 1 à 3,5 h jusqu'à la 50e en jeu actif),
  contre 15-24 h avec ×1,25 (ancien plancher).
- (Résultats de la phase 6, ANCIENS coûts.) 1re Renaissance à 15 000 (0,4-0,8 h), 2e vers 1 h, 5e vers 5-7 h. Depuis le
  2026-12-11 elle coûte **25 000** : voir la section suivante.
- Premiers paliers plus doux testés (×4, ×5, ×6 au lieu de ×10) : 10e Renaissance en 8-9 h seulement et sauts
  irréguliers jusqu'à ×5,35 (les emplacements exigés deviennent la vraie limite) → non retenus.

## Rebirth, réglage de la phase 7 (2026-12-11) — `tools/optim_rebirth.luau`
But : supprimer la marche entre la 2e et la 3e Renaissance. Médiane sur 6 graines du temps (h) entre deux Renaissances :

| | R1 | R2 | R3 | R4 | R5 | R6 | R7 | R8 | R9 | R10 | R11 | R12 | Pire saut des médianes |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Avant (15 000 ; ×10 ; 0,72) | 0,62 | 0,50 | 1,19 | 1,31 | 2,50 | 2,89 | 3,09 | 3,75 | 3,05 | 2,98 | 2,75 | 2,98 | ×2,4 (R3) |
| **Après (25 000 ; ×7 ; 0,76)** | 0,73 | 0,57 | 0,94 | 1,12 | 1,69 | 2,02 | 1,96 | 2,34 | 2,42 | 2,40 | 2,70 | 1,65 | ×1,65 (R3) |

Sur une graine isolée, le pire saut passe de ×3,49 à ×2,97 (toujours R3) : mieux, pas parfait.

Courbe longue avec ces valeurs (graine 7 sauf mention ; les tableaux de la phase 6 ci-dessus datent des anciens coûts) :
| Stratégie (aucun achat Robux) | R1 | R5 | R10 | R20 | R40 | R50 | Biome 12 |
|---|---|---|---|---|---|---|---|
| Actif | 0,4 h | 4,9 h | 17,0 h | 39,6 h | 72,2 h | 89,2 h | 51,5 h |
| Actif, graine 21 | 0,8 h | 5,0 h | 16,2 h | 38,2 h | 69,5 h | 88,9 h | 43,3 h |
| Amis (+15 %) | 0,4 h | 4,5 h | 14,9 h | 33,2 h | 61,5 h | 77,9 h | 33,5 h |
| Explorateur | 0,4 h | 5,0 h | 14,9 h | 42,9 h | 89,3 h | 107,1 h | 77,5 h |
| Prudent | 0,9 h | 9,4 h | 13,1 h | 27,2 h | 50,3 h | 64,2 h | 19,1 h |
| Occasionnel 2 h/jour (calendaire) | 0,4 h | 73 h | 242 h (10 j) | 505 h | 793 h | 890 h (37 j) | 504 h (21 j) |

Les 12 biomes et la 50e Renaissance restent atteints sans achat. Reste irrégulier : « Prudent » attend 5,3 h avant sa
2e Renaissance, parce qu'il achète tout ce qui est rentable avant de renaître.

## Montures et compagnons (phase 7)
Stratégie `equipe` (selle de Cuir + 3 compagnons à +4 % de force dès R1), médiane sur 7 graines :

| Réglage | Biome 8 | Biome 12 | R10 | R30 |
|---|---|---|---|---|
| Sans monture ni compagnons | 12,8 h | 50,4 h | 24,4 h | 66,1 h |
| Bonus de monture avec œuf ×0,5 (1er réglage, rejeté) | 7,6 h | 25,3 h | 16,9 h | 42,6 h |
| **Bonus de monture avec œuf ×0,2 (retenu, PROVISOIRE)** | 9,6 h | 37,3 h | 18,8 h | 53,2 h |

La simulation ne compte ni le prix de la selle ni la production perdue des 3 compagnons : l'avantage réel est moindre.

## Mutations et statistiques (phase 7)
Vitesse de vol et puissance ajoutées : la simulation (graine 7) passe de R10 23,1 h à 20,1 h et R50 107,7 h à
102,1 h. Le test du « palier brutal » mesure désormais la MÉDIANE sur 8 graines (une mutation précoce chanceuse
raccourcissait l'écart R1→R2 d'une graine et gonflait le rapport suivant). Avant/après sur 12 graines : le pire
écart était déjà x3,37 (graine 3) avant la phase 7 → palier R2→R3 adouci le 2026-12-11 (« Rebirth, réglage de la phase 7 »).

## Bonus de l'Index (phase 7) — `Shared/Logic/IndexBonus`, `GameConfig.IndexBonus`
Appliqués côté serveur : argent et production multiplient la vente (`Session.sellMultiplier`), vitesse en % de la
vitesse de marche, chance ajoutée à la chance du Roll, force en % de la force, incubation divise la durée, récolte
s'ajoute à la vitesse des lézards. Simulation relancée (graine 7, 300 h, 50 Renaissances) :

| Stratégie | R10 | R50 | Catégories terminées | Effet argent |
|---|---|---|---|---|
| Actif | 23,1 h | 107,7 h | 1 (Tailles) | ×1,00 |
| Actif sans Index | 23,1 h | 107,7 h | 0 | ×1,00 |
| Explorateur | 24,7 h | 146,7 h | 3 | ×1,00 |
| Occasionnel 2 h/j | 265,7 h | — | 1 | ×1,00 |

Conclusion : les catégories d'espèces se terminent très tard (il faut toutes les espèces de chaque rareté, réparties
sur les 12 biomes) ; les bonus ne déséquilibrent pas la courbe. Ils récompensent la collection en fin de partie.

## Modifier l'économie (toutes les valeurs dans `Shared/Config/GameConfig.luau`)
| Réglage | Clé | Effet |
|---|---|---|
| Coût de la 1re Renaissance | `Rebirth.BaseCost` (25 000) | décale toute la courbe |
| Multiplicateur du 1er palier | `Rebirth.CostGrowth` (7) | écart 1re → 2e |
| Multiplicateur de fin de partie | `Rebirth.MinCostGrowth` (1,15) | longueur de la fin de partie |
| Vitesse de transition | `Rebirth.CostGrowthDecay` (0,76) | plus petit = arrive plus vite au plancher |
| Bonus permanent | `Rebirth.MultiplierPerRebirth` (1) | +100 % de vente par Renaissance (0,5 avant les bases compactes) |
| Emplacements exigés | `Rebirth.RequiredSlotsBase/PerRebirth` (4 / 2, plafond `Base.MaxProductionSlots`) | condition hors argent |
| Plafond d'emplacements | `Base.MaxProductionSlots` (8 ; 6 possible) | « Dragons producteurs » s'y adapte |
| Remboursement migration | `Base.RembourserEmplacementsRetires` (true) | emplacements retirés rendus en pièces |
| Améliorations | `Upgrades.*`, `DragonUpgrades.*` (Base, Growth, PerLevel, Max) | prix et effets |
| Hors ligne | `Offline.Efficiency/MaxSeconds` | 60 %, 12 h |
Après chaque modification : `bash tools/check.sh` (jalons de `tests/progression.spec.luau`) puis
`lune run tools/sim_progression actif 7` pour voir la nouvelle courbe.

Limites du modèle :
- comportement idéalisé (achats optimaux) ;
- pas de perte d'œuf à la poursuite ;
- bonus d'Index inexistant dans le jeu (simulé à titre d'hypothèse uniquement) ;
- pas d'événements ni de boosts.

## Bilan d'une fusion (2026-12-11, valeurs non modifiées)
Deux dragons identiques de mutation m donnent un dragon de mutation supérieure. Rapport = mult(m+1) ÷ (2 × mult(m)),
avant l'effet de la vitesse et de la puissance de la mutation : toujours moins que la somme des deux, mais plus par
place occupée. Perte sur la production cumulée : 25 % ou 33 % selon le palier. Gain : une place libérée. Intéressant quand les places
manquent, défavorable quand elles sont libres. Réglages : `MUTATIONS.json` (généré) et `Fusion` dans `GameConfig`.

## Extension du 2026-12-11 : à simuler avant de fixer des valeurs
- Vitesse (permanente, force, explorateurs, compagnons, montures, selles, Index, Rebirth, poids des œufs) : inventaire des
  formules actuelles dans SPEED_SYSTEM.md ; simulations à relancer et présenter avant tout changement.
- Améliorations individuelles des lézards et emplacements d'explorateurs payés en pièces : impact à simuler.
- Économie réglable depuis l'Admin Panel : versions enregistrées et réversibles ; GameConfig reste la valeur par défaut.
- Boutique : aucun prix fixé avant validation (SHOP_DESIGN.md).

## V318 (2026-12-19) — équilibrage sans achat de vitesse
Achat de Vitesse retiré ; la Force et la vitesse se gagnent gratuitement sur la piste. Le simulateur, lui, fait encore payer la
Force (voir la fin de ce document). Outil : `tools/sim_sans_vitesse.luau`.
| Réglage | Médiane biome à 30 h | Biome 8 | Biome 12 |
|---|---|---|---|
| Avant (achat de vitesse) | 8 | 10,4 h | 41,6 h |
| Sans achat, piste d'origine | 4 | jamais | jamais |
| V318 : piste 0,5 / 16 / 1 | 8 | 10,1 h | 36,9 h |

## Audit avant lancement (2026-12-22) — PROVISOIRE
- `Guardian.Pression` = { Proche 0,9 · Loin 2 · Facteur 1,3 · SprintMax 1,9 } : le gardien garde le contact sans rattraper un
  trajet propre (`tools/sim_poursuites.luau`, 40 cas : 1 capture avant, 1 après ; plus de 30 studs de retard, 38 puis 15).
- `Lizards.TrajetReference` = 34 studs : le premier lézard ne transporte plus toute la production ; écarts entre lézards et
  améliorations conservés.
- `PremiereExperience.PortageMin` = 0,9 : vitesse minimale avec le premier œuf, pendant l'introduction seulement.
- Débutant simulé (`lune run tools/sim_debutant 30 v324=1 main=0`, 18 parties, médianes) : fin de l'introduction 1:30, premier
  lézard 4:32, première amélioration 5:10, quatrième habitat 10:46, 20 840 pièces en 30 minutes, plus long creux 1:24.
- Joueur actif (`tools/sim_progression`) : Rebirth 1 à 0,4 h, 5 à 2,8 h, 10 à 14,4 h, 20 à 28,5 h, 50 à 67,3 h ; biome 12 à 36,9 h.
  Ces durées supposent la Force payée en pièces. Avec la piste gratuite du vrai jeu : biome 12 possible après 12 à 23 min de
  piste, Rebirth 1 vers 1 h, 10 vers 5 à 6 h, 20 vers 7 à 10 h, 50 vers 25 à 42 h. Aucune valeur n'a été changée : garder ce
  rythme ou ralentir la piste est un choix du propriétaire (F271).
