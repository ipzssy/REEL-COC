# Sauvegarde de restauration — refonte V2 (2026-12-14)

Ce dossier est indépendant du dépôt Git et de Roblox.

| Fichier | Contenu |
|---|---|
| place_v157/EWAD_place_privee_v157.rbxl | Copie complète de la place privée 106636963352161, version 157 (« Télécharger une copie » de Studio) : scripts, modèles 3D (ReplicatedStorage.Assets, 6 589 objets), décor des biomes (ServerStorage.Monde9Meshes, 602), archives (ArchivesMonde9, ArchivesGardiens) |
| projet_restauration_tag_6e61818.zip | Projet au tag Git `refonte-v2-point-de-restauration` (6e61818), sans CAPTURES, REFERENCES ni MARKETING : code, tests, outils, catalogues JSON, documents, sources Blender (712 FBX, 816 PNG, 20 .blend, 63 animations KeyframeSequence .rbxmx) |
| ressources_hors_git.zip | Fichiers ignorés par Git mais utiles : 60 textures des lézards v7, 9 ambiances .wav |

## Empreintes SHA-256
```
287782eabdaaf70dc23f62dcdf2dfd8924aa8c9ba7c5845540f351f11c42f864  place_v157/EWAD_place_privee_v157.rbxl
1557cf5c7911ba87c2026277b95cdaa39293a27814b5037889757ffc931daf10  projet_restauration_tag_6e61818.zip
c32fd692cc939bdc09426542a0c6ab4e45fcd9025aec706adfb80f8ed241b3cf  ressources_hors_git.zip
```

## Vérifications faites le 2026-12-14
- Archive du projet extraite dans un dossier vide, `rojo build` réussi, 22 397 assertions des tests Lune au vert.
- Les deux archives ZIP passent le contrôle d'intégrité (aucun fichier corrompu).
- Le .rbxl rouvert dans Studio : 9 227 instances, 1 999 maillages, 117 textures, identiques à la place d'origine ; 40 maillages préchargés avec succès.

## Restaurer
1. Code : extraire le ZIP du projet, puis `rojo build` ou `rojo serve` (voir ARCHITECTURE.md).
2. Place complète : ouvrir le .rbxl dans Studio puis « Publier sous » vers une place de TEST (jamais le jeu principal sans accord).
3. Si Roblox perdait les ressources téléversées : les sources FBX, PNG et animations du ZIP se réimportent (blender/ASSET_IDS.md, tools/studio/install_*.luau).

## Vérification complémentaire (contrôle qualité phase 1, 2026-12-14) — dossier `phase1_cq/`
Faite sans toucher à l'écran (Blender en arrière-plan, Lune, lecture de Studio).

| Élément | Vérification | Résultat |
|---|---|---|
| Archives ZIP | contrôle d'intégrité puis extraction dans un dossier vide | intègres |
| Modèles Blender (.blend) | les 20 fichiers rouverts dans Blender 4.5 | 20/20 ; 20 squelettes, 443 os, 77 actions, 0 image manquante |
| Modèles exportés (.fbx) | en-tête des 712 fichiers ; 36 réellement importés (1 sur 20) | 712/712 ; importés sans erreur (ex. lot de lézards v7 : 19 maillages, 180 os) |
| Textures (.png) | en-tête et dimensions des 876 fichiers (dont les 60 textures des lézards v7 hors Git) | 876/876 |
| Animations (.rbxmx) | lecture XML des 67 fichiers | 67/67, 1 406 poses |
| Identifiants des assets Roblox | `inventaire_assets_v157.csv` lu directement dans le .rbxl (outil `tools/sauvegarde/inventaire_rbxl.luau`) | 2 238 identifiants : 1 999 maillages, 182 textures, 57 cités dans le code (animations, sons, images) |
| Concordance avec la place vivante | liste des maillages de Studio (place privée ouverte, phase 1 livrée) comparée au fichier | 1 999 = 1 999, somme de contrôle identique (1049012261) |
| Scripts | somme de chacun des 126 scripts dans Studio et dans le dépôt (`sommes_scripts_depot_et_studio.txt`) | 126/126 identiques (somme globale 808281867) |

Détail fichier par fichier : `verification_sources_3d.csv`.

### Ce qui manque encore
- **Pas de copie .rbxl de la place v168 elle-même.** Les moyens sans écran sont refusés : le droit Open Cloud
  « legacy-asset:manage » n'est pas accordé, et Studio refuse d'envoyer un fichier vers l'ordinateur (127.0.0.1 hors de
  sa liste autorisée). Il faut « Fichier → Enregistrer une copie » avec Studio au premier plan (accord nécessaire).
- En attendant, la v168 se reconstitue exactement : le décor et les modèles sont ceux de la v157 (maillages identiques,
  vérifié), et seuls les scripts ont changé, tous dans le dépôt au commit de la phase 1.

### Restaurer la v168 depuis cette sauvegarde
1. Ouvrir `place_v157/EWAD_place_privee_v157.rbxl` dans Studio.
2. Récupérer le dépôt au tag `refonte-v2-phase1-videos` (ou plus récent), lancer `rojo serve`, se connecter avec le
   plugin Rojo : les trois arbres Shared, Server et Client prennent la version du dépôt.
3. Contrôler : `tools/sauvegarde/sommes_scripts.luau` sur `rojo build` doit donner la même somme que Studio.
4. Publier vers une place de TEST seulement.
