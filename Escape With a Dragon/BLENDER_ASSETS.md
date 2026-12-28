# BLENDER_ASSETS.md

Script : `blender/scripts/build_assets.py` (Blender 5.3, exécuté sans interface). Sorties : `blender/exports/*.fbx`, `blender/previews/*.png`.

## Trois dragons resculptés (2026-12-28) — PROPOSITION, rien n'est installé
Dossier `blender/dragons_sculptes/` (notice : `README.md`). Outil commun `scripts/sculpteur.py` : volumes sculptés, gueule fendue, yeux
et paupières, plumes et voiles, dépliage, peinture, relief, squelette de la famille, contrôles automatiques.

| Dragon | Script | Triangles (corps + néon) | Textures |
|---|---|---|---|
| Ventelot | `ventelot.py` | 9 938 + 32 | 3 × 1024 px |
| Galopin des Brises | `galopin.py` | 12 726 + 84 | 3 × 1024 px |
| Bourdrake | `bourdrake.py` | 10 195 + 224 | 3 × 1024 px |

## Dragons de référence v2 « facettés à néons » (2026-12-09) — en attente de validation
Scripts : `dragon_v2.py <braisillon|orageante> <dossier>`, `serpent_v2.py <dossier>`, `eclosion_preview.py <.blend> <dossier> <hex>`.
Sorties : `blender/dragons_v2/<modele>/` — `<Nom>.fbx` (corps + squelette + animations), `<Nom>_Neon.fbx` (veines,
yeux, nervures : même squelette), `<Nom>_Color/Normal/Roughness.png` (cuites), `.blend`, rendus ; planches
`blender/dragons_v2/Planche_<Nom>.png` ; vidéos `blender/dragons_v2/eclosion/Eclosion_<Nom>.mp4`.
Import Roblox (à faire sur le PC) : 3D Importer → `<Nom>.fbx` en Model avec rig ; SurfaceAppearance.ColorMap =
`<Nom>_Color.png` ; `<Nom>_Neon.fbx` → MeshPart Material=Neon, Color = couleur de l'élément, soudée au même squelette
(ou importée dans le même Model) ; animations → AnimationController. Ranger sous `ReplicatedStorage.Assets` au nom du
champ `model` de l'espèce (ModelFactory les utilise alors à la place des primitives).

## Assets de qualité (contrôle qualité du 2026-12-09) — en attente de validation utilisateur
| Asset | Script | Sorties | Triangles | État |
|---|---|---|---|---|
| Dragon « Brindeflamme » (feu, quadrupède ailé) | `dragon_final.py` | `blender/dragon/` (FBX, .blend, textures Color/Normal/Roughness, vues, séquences) | 14 000 | Candidat dragon de référence |
| Lézard transporteur | `lizard_final.py` | `blender/lezard/` | ~7 000 | Candidat lézard de référence |
| Vortex (12 stades) | `vortex_preview.py` | `blender/vortex/` | — | Aperçu ; le rendu en jeu est fait par `VortexFx` (Beams/particules) |
| Kit de base (14 modèles) | `base_kit.py` | `blender/base/fbx/`, `Base_complete_*.png` | 80–3 700 chacun | Candidat |
| Icônes (20) | `icons.py` | `blender/icones/icon_*.png` (512 px, transparent) | — | Candidat |

Exécution : `python <script>.py <dossier_sortie>` avec le module bpy (variables : `APERCU_RAPIDE=1` rendu rapide,
`SANS_RENDU=1` export + .blend seulement). Le dragon et le lézard doivent exister avant `base_kit.py` et `icons.py`.

### Importer dans Roblox (compte de l'utilisateur requis)
1. Créatures : Studio → Avatar → 3D Importer → `Dragon_Brindeflamme.fbx` (rig + animations) ; appliquer
   `Dragon_Brindeflamme_Color/Normal/Roughness.png` via SurfaceAppearance ; nommer le modèle `Dragon_Quadrupede`
   (champ `model` de l'espèce) et le placer dans `ReplicatedStorage/Assets`. Publier chaque animation
   (Animation Editor → Export) et noter les ids. Idem lézard (`Lezard_Transporteur`).
2. Décor : importer chaque FBX de `blender/base/fbx/` dans `ReplicatedStorage/Assets/Decor/<Nom>` (Model).
   `DecorKit` (serveur) les substitue aux primitives au démarrage.
3. Icônes : Asset Manager → Import → `blender/icones/icon_*.png` ; coller chaque `rbxassetid://` dans
   `src/ReplicatedStorage/Shared/Config/Icons.luau`.

## Anciennes bases procédurales (remplacées)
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
Dragon ≤ 15 000 tris (LOD ≤ 4 000 à prévoir), lézard ≤ 8 000, décor ≤ 1 500 ; matériaux à couleur unie
(les mutations modifient Color/Material sans dupliquer les maillages).
