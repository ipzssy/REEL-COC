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
- Rebirth r : `15 000 × 12^r` (phase 6) **et** au moins `5 + 2 r` emplacements de production débloqués (max 21).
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

## Simulation de progression (phase 6) — `tests/progression_sim.luau`
Joueur gratuit simulé avec les vraies formules et catalogues : vol d'œufs (cycle 30 + 22·biome s), biome accessible
si vitesse × portage ≥ 0,9 × vitesse du gardien, incubation (nuit moyennée), 3 incubateurs, vente, débit des lézards,
achats rangés par rentabilité, Renaissance dès que possible. `lune run tools/sim_progression` (graines 7, 21, 99) ;
`tests/progression.spec.luau` vérifie les jalons dans `tools/check.sh`.

| Jalon | Graine 7 / 21 / 99 (fourchette) |
|---|---|
| 1er achat | 1,3 min |
| 2e lézard actif | 9-15 min |
| 5 emplacements | 13-19 min |
| Renaissance 1 | 0,5-0,7 h |
| Renaissance 2 | +0,3-0,6 h |
| Renaissance 3 | +1,1-1,3 h |
| Renaissance 4 | +4,3-5,1 h |
| Renaissance 5 | +10-12 h |
| Renaissance 6 | +12-16 h |
| Biome 4 / 6 / 8 | ~5-6 h / ~15-18 h / ~22-30 h |

Limites : modèle approché (pas de mutation, pas de joueur actif la nuit, pas d'amis). La 2e Renaissance est parfois
plus rapide que la 1re (dragons et lézards conservés) ; biomes 9-12 hors des 30 premières heures.
