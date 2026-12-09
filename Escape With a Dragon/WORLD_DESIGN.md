# WORLD_DESIGN.md

Coordonnées : `src/ReplicatedStorage/Shared/Config/Layout.luau` (source de vérité, partagée serveur/client).

```
Z+ ┌──────── Village (560 × 460) ────────┐
   │  [Base 3]                  [Base 4] │   z = 180
   │  [Base 1]   Place + 4      [Base 2] │   z = 60, x = ±170
   │           classements               │
   └────────── Arche / barrière ─────────┘   z = -200
      Biome 1  (z -200 → -460)
      Biome 2  (z -460 → -720)
      ...
      Biome 12 (z -3060 → -3320)  puis mur de fin
```

| # | Biome | Éléments | Décor prototype | Gardien (studs/s) |
|---|---|---|---|---|
| 1 | Prairie enchantée | Nature, Vent | arbres fleuris | 14 |
| 2 | Forêt ancestrale | Nature, Terre | arbres | 15,6 |
| 3 | Désert oublié | Terre, Feu | cactus | 17,2 |
| 4 | Marais mystérieux | Poison, Eau | champignons lumineux | 18,8 |
| 5 | Royaume glacé | Glace, Eau | cristaux de glace | 20,4 |
| 6 | Terres volcaniques | Feu, Terre | coulées de lave | 22 |
| 7 | Vallée électrique | Foudre, Métal | pylônes | 23,6 |
| 8 | Grottes de cristal | Cristal, Lumière | cristaux | 25,2 |
| 9 | Royaume céleste | Lumière, Vent | nuages | 26,8 |
| 10 | Terres corrompues | Ténèbres, Poison | monolithes | 28,4 |
| 11 | Royaume du néant | Néant, Ténèbres | fragments | 30 |
| 12 | Dimension primordiale | Cosmos, Néant | étoiles | 31,6 |

Chaque biome : sol + chemin de 70 studs, falaises latérales, 26 décors hors du chemin, 3 nids alternés,
1 gardien, porte nommée à l'entrée. Raretés accessibles par biome : EGG_DATABASE.json (`rarityWeights`).

## À faire (phase 9)
Décors Blender par biome, effets d'ambiance (particules, son), particularités de déplacement
(glace glissante, sable ralentissant, vent latéral...), éclairage par zone.

## Habillage du village d'après la maquette 02 (2026-12-09)
Place en pavés gris-violet, fontaine + statue de dragon dorée et cristal flottant, couronne de cerisiers et lanternes,
8 bannières violettes à liseré doré, cerisiers épars, 5 îles flottantes avec cascades (sans collision), allée pavée,
arche dorée « ZONES SAUVAGES » (une seule entrée : pas de portails par biome), classements sur les côtés de la place.
