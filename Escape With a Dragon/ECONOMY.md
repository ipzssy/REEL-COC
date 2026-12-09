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
- Rebirth r : `50 000 × 6^r`. Multiplicateur permanent `1 + 0,5 r`.
- Améliorations : `base × croissance^niveau` (tableau dans GameConfig.Upgrades).
- Lézard : prix `250 × 4,2^rang` ; poids de Roll `1000 / 3,1^rang` ; chance +8 %/niveau/rang.

## Incubation
Interpolation géométrique entre petit et gros (tableau du brief). Exemple Commun : 15 s, 32 s, 67 s, 141 s, 300 s.
Nuit : vitesse ×2. Continue hors ligne (horodatages serveur).

## Hors ligne
Production × 60 % plafonnée à 12 h ; argent seulement via le débit des lézards ; collecte plafonnée à 60 orbes.

## À faire
Simulation de progression (courbe argent/heure sur 30 jours) avant tout chiffrage définitif — script Lune prévu
`tests/sim_progression.luau` (phase 6).
