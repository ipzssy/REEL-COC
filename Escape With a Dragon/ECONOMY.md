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
- Rebirth r (CQ phase 6) : coût `15 000 × Π_{i<r} (1,25 + 8,75 × 0,72^i)` — ×10 au 1er palier, ×7,55 au 2e, …,
  tend vers ×1,25 (`Economy.rebirthCost`). **Et** au moins `min(21, 5 + 2 r)` emplacements débloqués (plafond testé
  jusqu'à r = 1000). Coûts : R1 150 k · R2 1,13 M · R5 ≈ 107 M · R10 ≈ 5,29 B · R20 ≈ 114 B · R50 ≈ 95,2 T
  (entier exact en double, < 2^53). Ancienne formule `15 000 × 12^r` : R50 ≈ 1,4e58, mur infranchissable dès ~R9-R10.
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

| Stratégie (aucun achat Robux) | R1 | R5 | R10 | R20 | R40 | R50 | Biome 12 | Plus grand saut* |
|---|---|---|---|---|---|---|---|---|
| Actif, graine 7 | 0,4 h | 6,4 h | 20,2 h | 56 h | 148 h | > 300 h | 57,8 h | ×2,18 (R3) |
| Actif, graine 21 | | | 23,5 h | 49,7 h | | 220 h | 44,6 h | ×3,02 (R4) |
| Actif, graine 99 | | | 20,6 h | 53,4 h | 158 h | | 49,7 h | ×1,88 |
| Amis (3 amis, +15 %) | | | 24,4 h | | | 263 h | 46,2 h | ×2,58 |
| Explorateur (2 h par biome) | | | 27,7 h | | 177 h | | 97 h | |
| Prudent (épargne 1 h) | | | 12,8 h | | 113 h | | 11,5 h | ×4,84 (R3) |
| Index +1 %/espèce (HYPOTHÈSE) | | | 19,4 h | | | 233 h | 41,4 h | |
| Occasionnel 2 h/jour (temps calendaire) | | | 266 h (~11 j) | | | 1 922 h (~80 j) | 456 h (~19 j) | |
| Soir 1 h/jour (temps calendaire) | | | 720 h (30 j) | | | 2 520 h (105 j) | 864 h (~36 j) | |
*rapport entre deux écarts successifs de Renaissance. Gains hors ligne : 348 T (occasionnel), 437 T (soir).

Constats :
- Les 12 biomes et les Renaissances avancées (R40-R50) sont atteints **sans aucun achat** par toutes les stratégies.
- Aucun blocage : plus de mur exponentiel (l'ancienne formule bloquait vers R9-R10).
- Sauts : les plus grands (×3 à ×4,8) arrivent tôt (R3-R4) sur des écarts courts (1-2 h). En fin de partie, les écarts
  croissent d'environ ×1,2 par Renaissance après R35 (15-24 h par Renaissance vers R45-R50).
- Variante mesurée : plancher 1,15 au lieu de 1,25 → R50 en 90-108 h (fin de partie deux fois plus courte).
  Fichiers `variante_plancher_1.15_*`. Choix à faire avec l'utilisateur.

Limites du modèle :
- comportement idéalisé (achats optimaux) ;
- pas de perte d'œuf à la poursuite ;
- bonus d'Index inexistant dans le jeu (simulé à titre d'hypothèse uniquement) ;
- pas d'événements ni de boosts.
