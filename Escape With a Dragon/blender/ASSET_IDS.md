# ASSET_IDS.md — assets Roblox importés (compte créateur, Open Cloud, 2026-12-10)

Tous approuvés par la modération. **Le jeu n'est PAS publié** : ces assets sont seulement dans l'inventaire du
créateur et dans le lieu cloud « Lieu d'Aisko_hm : 12092026_1 » (ReplicatedStorage.Assets, enregistré en version 12).
Reconstruction du dossier Assets : exécuter `tools/studio/install_assets.luau` dans Studio (mode Édition) puis enregistrer.

## Créatures (Model FBX + Decal ColorMap ; néons = 2e FBX fusionné, matériau Neon)
| Modèle Assets | Source Blender | Corps | Néons | Couleur |
|---|---|---|---|---|
| Dragon_Quadrupede (Braisillon) | dragons_v2 | 139282779869407 | 104123251442405 | 71940668094987 |
| Dragon_Wyverne (Orageante) | dragons_v2 | 72952120064073 | 87839305794859 | 128296190067344 |
| Dragon_Serpentin (Astreon) | dragons_v2 | 78541003894938 | 102963324763323 | 84633502476691 |
| Lizard_Gecko (v4, commun) | lezard6 (`lizard_v4.py gecko jade`) | 121934428218889 (rév. 2) | — | 125007141557934 |
| Lizard_Varan (v4, rare) | lezard6 (`varan braise`) | 108296938420831 (rév. 2) | — | 132857516509759 |
| Lizard_Basilic (v4, épique) | lezard6 (`basilic azur`) | 105584929494625 (rév. 2) | — | 117816775685488 |
| Lizard_Collerette (v4, légendaire) | lezard6 (`collerette onyx`) | 133785264555758 (rév. 2) | — | 126698756354180 |
| (remplacés) Lizard_Gecko/Varan/Basilic v3 | lezard4 | 86584328395921 / 105980942203327 / 86813667816497 | — | — |
| (ancien bipède, non utilisé) Lizard_Transporteur | lezard | 98818452439321 | — | 136120453168113 |

Les 8 autres archétypes de lézard utilisent l'une des 4 morphologies (`ModelFactory.LizardFallback`).
Les 9 autres archétypes de dragon restent en primitives tant qu'ils n'ont pas de modèle.

## Décor (Assets.Decor.<Nom> ; FBX + texture cuite `blender/base/fbx/<Nom>_Color.png`)
| Nom | Model | Couleur |
|---|---|---|
| ArbreVert | 114575596106598 | 92343993697125 |
| Buisson | 134008079770592 | 119300848503788 |
| Cerisier | 106071359200336 | 139562440330517 |
| Cloture | 114316130038441 | 88418722075176 |
| Cristaux | 128030030450031 | 97250085109300 |
| Entonnoir | 122569399723188 | 117421690541209 |
| Incubateur | 86760617076776 | 137227210507043 |
| Lanterne | 127439470688377 | 101582502619143 |
| Orbe | 83852333272073 | 120373018772383 |
| PanneauAmeliorations | 122552395798306 | 108557855086646 |
| Perchoir | 113253406736505 | 120364385825388 |
| Rocher | 125375296965459 | 74252916495505 |
| StandVente | 78801025927522 | 98607798577343 |
| StationRoll | 71395242796898 | 99993477946313 |

## Icônes
icon_coin = 83865292074567. Les 19 autres : à envoyer.

## Points techniques
- L'import Open Cloud fusionne tous les matériaux d'un FBX en UN MeshPart gris : la couleur vient de la texture cuite
  (`CUIRE=1 EXPORT_SEUL=1 blender -b -P scripts/base_kit.py -- base`, métal/transmission neutralisés pour la cuisson).
- Les FBX arrivent ×100 et couchés (créatures) ; `install_assets.luau` remet tête en haut et vers -Z, origine au sol.
- Aucune animation n'est conservée par l'import : mouvement procédural (Visuals) en attendant.

## Animations (assetType Animation, KeyframeSequence exportées par `blender/scripts/export_anims.py`)
Identifiants dans `src/ReplicatedStorage/Shared/Config/Animations.luau` (source de vérité). Fichiers .rbxmx :
`blender/dragons_v2/<dragon>/anims/`, `blender/lezard6/anims_<Lezard>/`.
- Dragon_Quadrupede / Dragon_Wyverne : Repos, Decollage, Vol, Plane, Atterrissage, Rugissement, Presentation
  (Décollage/Atterrissage générés par `add_transitions.py`).
- Dragon_Serpentin : Repos, Nage, Rugissement, Presentation.
- Lizard_* : Repos (respiration, regard, clignement), Marche, Course, Transport, Recolte, Vente.
