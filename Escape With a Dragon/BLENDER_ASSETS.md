# BLENDER_ASSETS.md

Script : `blender/scripts/build_assets.py` (Blender 5.3, exécuté sans interface). Sorties : `blender/exports/*.fbx`, `blender/previews/*.png`.

| Asset | Triangles | État |
|---|---|---|
| Dragon_Quadrupede | 9 000 | Base procédurale : lisible, proportions chibi. **Pas au niveau final** (sculpt, topologie animable, UV/texture à faire) |
| Oeuf_Base | — | Base procédurale |
| Entonnoir | — | Base procédurale |
| Orbe | — | Base procédurale |

## Stratégie pour 93 espèces sans 93 recolorations
12 rigs d'archétype (Draconet, Wyverne, Quadrupède, Serpentin, Amphiptère, Béhémoth, Raie, Hydre, Plume,
Cristallin, Spectral, Astral) + modules interchangeables : 8 cornes, 8 ailes, 8 queues, 8 écailles
(champ `silhouette` de chaque dragon). Le modèle Roblox porte le nom `Dragon_<Archetype>` ; ModelFactory clone
`ReplicatedStorage.Assets.<nom>` s'il existe, sinon assemble le prototype en primitives.

## Import Roblox
Studio → 3D Importer → FBX → rig : vérifier l'échelle (1 unité = 1 stud) → MeshPart → placer dans `ReplicatedStorage/Assets`.
L'upload des maillages exige le compte Roblox de l'utilisateur (impossible depuis la session cloud).

## Budgets
Dragon ≤ 9 000 tris (LOD ≤ 2 500 à prévoir), lézard ≤ 3 000, décor ≤ 1 500 ; matériaux à couleur unie
(les mutations modifient Color/Material sans dupliquer les maillages).
