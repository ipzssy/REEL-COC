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

## Maquettes de la phase 9 (2026-12-11, EN ATTENTE DE VALIDATION, rien n'est intégré)
Rendus Blender originaux : `REFERENCES/maquettes_phase9/carte/` ; planches annotées : `REFERENCES/maquettes_phase9/planches/`.
Sources : `blender/scripts/monde9/` (`lib9` matériaux et rendu, `props9` décors à facettes, `biomes9` relief et habillage des
12 biomes, `village9` village, bases, piste, événements, Noël, `monde9` vues). Positions reprises de `Layout.luau`.
Commande : `blender -b --factory-startup -P blender/scripts/monde9/monde9.py -- <sortie> <vues> [--rapide] [--noel]`.
- Relief : prairie centrale, falaises en terrasses de |x| 102 à 150, fondu de 60 studs entre biomes, mur de fin au biome 12.
- Chaque biome : décors propres (cerisiers et menhirs, arbres géants, arches et cage thoracique, mares, lac gelé et aurore,
  volcans et rivières de lave, pylônes et arcs électriques, cristal titan, îles flottantes et temple, monolithes et poison,
  fragments et failles, planètes et porte primordiale), 3 nids, repaire creusé dans la falaise avec gardien, porte nommée.
- Gardiens : modèles de dragons existants utilisés comme remplaçants provisoires (les modèles propres des gardiens restent à faire).
- Bases : plan de `Layout.Local` (21 perchoirs, entonnoir, vortex, collecteur, 4 incubateurs, 3 Roll, panneau, stand).
  Décor par paliers de Rebirth (PROVISOIRE) : R0-2 pierre et bois ; R3-6 muret et bannières ; R7-10 piliers à cristaux et
  cercle runique ; R11+ marbre, or et couronne de cristaux. Le vortex suit seulement `VortexStages` (règle absolue).
- Village : place et fontaine au dragon d'or, 3 classements de performance au nord de la place, routes vers les 4 bases et
  l'entrée sauvage, piste d'entraînement au sud (entre les bases 3 et 4), place des événements (ouest) et site d'atterrissage
  de la Chute Céleste (est), forêt de pins sur les collines, îles flottantes.
- Noël : sol du village enneigé, grand sapin, cadeaux, bonshommes de neige, sucres d'orge, arche, guirlandes ; bases décorées ;
  biomes : guirlandes et couronne sur la porte, cadeaux près des nids, lanternes aux couleurs de l'élément.
Différences avec la maquette 02 : l'entrée sauvage montre la porte « 1. PRAIRIE ENCHANTÉE » (pas d'arche dorée séparée) ;
classements au nord de la place et non sur les côtés ; cascades des collines retirées (illisibles vues de haut).

## Maquettes de la phase 9, version 2 (2026-12-12, EN ATTENTE DE VALIDATION, rien n'est intégré)
Réponse au contrôle qualité « Phase 9 V2 ». Rendus : `REFERENCES/maquettes_phase9/v2/` (comparaisons avant/après dans `v2/comparaisons/`).
Nouveaux modules Blender : `archi9` (bibliothèque d'architecture : maisons à colombages, tours, ponts, cascades à écume et
brume, rivières, ruines, falaises en dalles, arbres détaillés, lanternes), `emble9` (12 structures emblématiques et seuils),
`gardiens9` (12 gardiens exclusifs, nids, créatures de Noël).
- **12 structures emblématiques**, une par biome, dans une clairière à droite du chemin (x ≈ 122) : jamais sur le chemin.
- **Transitions progressives** : plus de portes lumineuses identiques ; chaque seuil est un ouvrage propre à l'élément
  (arche de branches, colonnes de grès, arche de glace, etc.) et le décor se mélange sur 60 studs.
- **Relief** : terrain élargi à |x| 420, falaises en strates (`cliff_slab`) qui rompent les pentes lisses, particules
  d'ambiance par biome, lumières d'appoint pour les biomes sombres (4, 6, 8, 10, 11).
- **Cascades** réintégrées : 4 gorges presque verticales dans le relief du village (`VFALLS`), écume, brume, transparence,
  bassins ; cascades sous les îles flottantes paires.
- **Chemin des poursuites** : |x| < 36 laissé libre (aucun décor, nid ou structure dedans) ; nids à 1,25 × leur taille au bord.
- **Village** : maisons et boutiques à colombages, 3 tours, ruisseau avec pont, entrée monumentale « ZONES SAUVAGES »
  (tours, arche, herse, dragon d'or, braseros) au nord, station d'entraînement au sud, zone d'événements, routes des 4 bases.
- Lumières et repères : panneau de nom de biome avec dos sombre (lisible dans les deux sens).
Écarts restants (à corriger si demandé) : biome 2 vu de haut moyennement lisible ; biomes 4, 6, 10 un peu sombres.
