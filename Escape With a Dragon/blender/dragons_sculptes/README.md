# Trois dragons resculptés — Ventelot, Galopin des Brises, Bourdrake (PROPOSITION)

Ces trois espèces font 71 % des premiers œufs d'un débutant (défaut F56). Dans le jeu, elles sont encore à facettes, à côté de deux
dragons sculptés (Brindeflamme et Fulguraile). Voici ce qu'elles peuvent devenir. Modèles originaux, construits entièrement par nos
scripts Blender : aucun crédit, aucun achat, aucun modèle venu d'ailleurs.

> **Rien n'est installé dans le jeu.** Aucun modèle n'a été remplacé, le catalogue n'a pas changé.
> **Un rendu Blender n'est PAS une preuve d'intégration dans Roblox** : taille, lumière, textures, paupières et animations
> resteront à vérifier en jeu.

Planches avant et après : `CAPTURES/AUDIT_AVANT_LANCEMENT/31a` à `31d`. Film : `31f_trois_dragons_sculptes.mp4`, même dossier.

## Chiffres

| | Ventelot | Galopin des Brises | Bourdrake |
|---|---|---|---|
| Triangles aujourd'hui | 1 660 + 400 néon | 2 654 + 472 néon | 3 032 + 744 néon |
| **Triangles, proposition** | **9 938** + 32 néon | **12 726** + 84 néon | **10 195** + 224 néon |
| Os : ceux de la famille + ajoutés | 19 + 6 | 31 + 6 | 25 + 6 |
| Taille (largeur × longueur × hauteur, unités Blender) | 16,3 × 16,8 × 3,7 | 12,3 × 13,8 × 7,9 | 12,5 × 12,2 × 7,3 |
| Textures (couleur, rugosité, relief) | 3 × 1024 px | 3 × 1024 px | 3 × 1024 px |
| Animations reprises de la famille | 20 (Raie) | 22 (Wyverne) | 20 (Amphiptere) |

Budget du projet : 15 000 triangles par dragon, 20 000 par pièce pour Roblox. Chiffres complets : `<NOM>/stats.json`.
Contrôlé : aucun sommet sans os ni à plus de quatre os, aucun triangle nul ; chaque FBX a été relu et comparé à son modèle (mêmes os, mêmes
poids, même taille, même nombre de triangles) ; toutes les animations de la famille ont été jouées et mesurées.

## Ce qui change

- **Ventelot**, « cerf-volant vivant » (Vent, famille Raie) : voiles tendues sur des baguettes de bambou, tourbillons de vent,
  oreilles en fanion, queue de cerf-volant avec ses nœuds, losange et rubans. Le corps n'est plus plat : tête ronde et dos bombé (F62).
- **Galopin des Brises**, « petit coureur aux ailes de plumes courtes » (Vent, famille Wyverne) : collerette blanche ébouriffée, plumes
  en couches à pointe dorée, cuisses emplumées, pattes dorées, cornes sarcelle, queue en éventail.
- **Bourdrake**, « bourdon-dragon rayé, ailes d'insecte » (Nature, famille Amphiptère) : corps dodu rayé, nid d'abeilles sur le dos,
  collerette de duvet, quatre ailes rondes et veinées, antennes à pollen, pompon et dard brillant.
- **Les trois** : grands yeux ronds à reflets peints, vraies paupières, gueule fermée au repos, intérieur rouge et langue quand elle
  s'ouvre, écailles ou duvet en relief, quelques petites pièces lumineuses.

## Fichiers

- `<NOM>/<NOM>.blend` : modèle, squelette et toutes les animations de la famille ; `<NOM>/<NOM>.fbx` : export pour Roblox
  (armature `Os_<NOM>`, maillages `<NOM>` et `<NOM>_Neon`) ; `<NOM>/textures/` ; `<NOM>/stats.json`.
- `scripts/sculpteur.py` : outil commun (sculpture par volumes, gueule, yeux, plumes, voiles, dépliage, peinture, squelette, contrôles).
- `scripts/ventelot.py`, `galopin.py`, `bourdrake.py` : un dragon chacun. `scripts/familles.json` : squelettes des familles du jeu.
- `scripts/rendre.py`, `planche.py` : images ; `scripts/controler_poses.py` : mesure les déformations sur toutes les animations.

Refaire un dragon (deux à quatre minutes) :
`blender -b -noaudio --factory-startup -P scripts/bourdrake.py -- <dossier de sortie>`
(brouillon rapide : variables `PAS=0.07`, `TEX=512`, `FBX=0`).

## Animations

Les os de la famille gardent leurs noms, leur hiérarchie et leurs directions (écart mesuré : 0°). Les animations déjà envoyées à
Roblox conviennent donc telles quelles, sans rien renvoyer. Os ajoutés, enfants de `Tete` : `Paupiere.L/.R` (le jeu les anime déjà),
`PaupiereBas.L/.R`, `Oreille.L/.R`.

**Gueule (F516)** : dans les animations envoyées à Roblox, la mâchoire tourne à l'envers et rentre dans le crâne au lieu de s'ouvrir. Dans
ces fichiers `.blend`, elle est remise à l'endroit (`redresser_machoire`). Dans le jeu, c'est `CreatureAnim` qui la remet à l'endroit, pour
tous les dragons.

## Installer dans la place privée (après accord seulement)

1. Partager de nouveau le dossier `blender` dans Studio (Assistant Settings → MCP Permissions → Local file access) : les envois de
   fichiers locaux sont refusés sinon.
2. Envoyer le `.fbx` et les trois textures de chaque dragon.
3. Les ranger dans `ReplicatedStorage.Assets.DragonsVariantes`, comme Fulguraile (`tools/studio/install_fulguraile_v324.luau`), à la
   même échelle que le modèle actuel : 0,7235 stud par unité pour Ventelot, 0,743 pour Galopin des Brises, 0,714 pour Bourdrake.
4. Apprendre ces trois variantes à `ModelFactory.dragon`, qui ne connaît aujourd'hui que les deux dragons de départ : attribut
   `Variante`, `YeuxPeints` (les yeux sont peints dans la texture), et une matière par mutation qui garde le relief et la rugosité
   (`Assets.Mutations.<mutation>.<variante>`). Sans cela, une mutation poserait la palette commune, faite pour un autre dépliage.
5. Refaire les trois portraits, les ancres de mutation (`Accroches`), puis regarder en jeu : repos, vol, collecte, éclosion, les huit
   mutations, la nuit, et mesurer les images par seconde avec quatre bases pleines.

Retour arrière : retirer la variante, l'ancien modèle reste en place.
