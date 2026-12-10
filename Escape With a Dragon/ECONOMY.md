# ECONOMY.md — toutes les valeurs sont PROVISOIRES

Formules : `Shared/Logic/Economy.luau` (testées). Paramètres : `Shared/Config/GameConfig.luau`.

## Valeur d'une orbe
`base × rareté × mutation × taille × (1 + puissance/100) × (1 + 0,12 × (niveau−1))`
puis à la vente : `× (1 + 0,10 × niv. valeur) × (1 + 0,5 × Rebirth) × (1 + bonus amis)`.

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
- Emplacement n (au-delà des 2 gratuits) : `150 × 1,55^(n−3) × (1 + 0,10 × Rebirth)` → 21e ≈ 400 k.
- Rebirth (CQ phase 6, plancher ×1,15 choisi par l'utilisateur) : le prix de la Renaissance suivante, quand on en a
  déjà fait r, vaut `15 000 × Π_{i<r} (1,15 + 8,85 × 0,72^i)` (`Economy.rebirthCost(r, …)`) : ×10 entre la 1re et
  la 2e, puis multiplicateur dégressif vers ×1,15. **Et** au moins `min(21, 5 + 2 r)` emplacements débloqués
  (plafond testé jusqu'à r = 1000).

  | Renaissance n° | 1re | 2e | 3e | 6e | 11e | 21e | 51e |
  |---|---|---|---|---|---|---|---|
  | Coût | **15 000** | 150 000 | 1,12 M | ≈ 101 M | ≈ 4,07 B | ≈ 41,1 B | ≈ 2,83 T |
  (le tableau précédent étiquetait « R1 » le prix payé avec 1 Renaissance déjà faite, c'est-à-dire la 2e : la 1re a
  toujours coûté 15 000 en jeu.)
  Multiplicateur permanent `1 + 0,5 r`. Perdus : argent + emplacements achetés. Conservés : dragons (niveaux et
  vitesse de vol compris), mutations, collection, Index, lézards, œufs, améliorations du panneau.
- Améliorations : `base × croissance^niveau` (tableau dans GameConfig.Upgrades).
- Améliorations individuelles d'un dragon (phase 6, `GameConfig.DragonUpgrades`) — prix `base × ×prod rareté ×
  ×puissance taille × croissance^index` :
  - Niveau : base 40, croissance 1,42, +12 % de valeur d'orbe par niveau, max 30 ;
  - Vitesse de vol : base 60, croissance 1,6, +5 % de vitesse par niveau (trajets plus courts), max 12.
- Lézard : prix `250 × 4,2^rang` ; poids de Roll `1000 / 3,1^rang` ; chance +8 %/niveau/rang.

## Incubation
Interpolation géométrique entre petit et gros (tableau du brief). Exemple Commun : 15 s, 32 s, 67 s, 141 s, 300 s.
Nuit : vitesse ×2. Continue hors ligne (horodatages serveur).

## Hors ligne
Production × 60 % plafonnée à 12 h ; argent seulement via le débit des lézards ; collecte plafonnée à 60 orbes.

## Statistiques affichées (CQ phase 6 — une grandeur = un nom)
| Nom affiché | Calcul | Où |
|---|---|---|
| Pièces par orbe | valeur d'une orbe à la vente : base × rareté × mutation × taille × puissance × niveau × multiplicateurs de vente | carte du dragon (l'éclosion affiche « Pièces par orbe (de base) », sans multiplicateurs) |
| Orbes/min | `60 / aller-retour` (de jour ; ×2 la nuit) | carte du dragon, total de la base |
| Pièces/min | `pièces/orbe × orbes/min × multiplicateurs de vente` | carte du dragon, total de la base |
| Aller-retour (s) | `durée de l'espèce × 16 / vitesse de vol`, minimum 1,5 s | carte du dragon |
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
- Début inchangé et accessible : 1re Renaissance à 15 000 (0,4-0,8 h), 2e vers 1 h, 5e vers 5-7 h.
- Premiers paliers plus doux testés (×4, ×5, ×6 au lieu de ×10) : 10e Renaissance en 8-9 h seulement et sauts
  irréguliers jusqu'à ×5,35 (les emplacements exigés deviennent la vraie limite) → non retenus.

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
écart était déjà x3,37 (graine 3) avant la phase 7 → **le palier R2→R3 reste à surveiller** (problème restant).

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
| Coût de la 1re Renaissance | `Rebirth.BaseCost` (15 000) | décale toute la courbe |
| Multiplicateur du 1er palier | `Rebirth.CostGrowth` (10) | écart 1re → 2e |
| Multiplicateur de fin de partie | `Rebirth.MinCostGrowth` (1,15) | longueur de la fin de partie |
| Vitesse de transition | `Rebirth.CostGrowthDecay` (0,72) | plus petit = arrive plus vite au plancher |
| Bonus permanent | `Rebirth.MultiplierPerRebirth` (0,5) | +50 % de vente par Renaissance |
| Emplacements exigés | `Rebirth.RequiredSlotsBase/PerRebirth` (5 / 2, plafond 21) | condition hors argent |
| Améliorations | `Upgrades.*`, `DragonUpgrades.*` (Base, Growth, PerLevel, Max) | prix et effets |
| Hors ligne | `Offline.Efficiency/MaxSeconds` | 60 %, 12 h |
Après chaque modification : `bash tools/check.sh` (jalons de `tests/progression.spec.luau`) puis
`lune run tools/sim_progression actif 7` pour voir la nouvelle courbe.

Limites du modèle :
- comportement idéalisé (achats optimaux) ;
- pas de perte d'œuf à la poursuite ;
- bonus d'Index inexistant dans le jeu (simulé à titre d'hypothèse uniquement) ;
- pas d'événements ni de boosts.
