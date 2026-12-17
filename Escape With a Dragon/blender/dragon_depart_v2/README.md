# Brindeflamme « Braise malicieuse » v2 — dragon de départ (PROPOSITION PROVISOIRE)

Refonte visuelle du dragon de départ pour qu'il impressionne dès la première seconde tout en restant attachant.
**Statistiques inchangées** (Commun, Feu, Draconet, puissance 11, vitesse 14… : catalogue non modifié).
Modèle original, construit entièrement par script Blender (sans Tripo). La v1 (`../dragon_depart_v1/`) est conservée telle quelle.

> **Un rendu Blender n'est PAS une preuve d'intégration dans Roblox.** Rien ici n'a été testé dans Studio :
> taille réelle sur le perchoir, `SurfaceAppearance`, lumière, os de liaison, paupières et animations restent à vérifier en jeu.

## Comparatif v1 / v2

| | v1 | v2 |
|---|---|---|
| Triangles | 6 538 (6 386 + 152 Neon) | **8 824** (8 672 + 152 Neon), budget 10 000 |
| Os | 37 | **43** = les 37 de v1 (mêmes noms, directions, hiérarchie) + 6 ajoutés |
| Os ajoutés | — | `Paupiere.L/.R`, `PaupiereBas.L/.R`, `Oreille.L/.R` (enfants de `Tete`) |
| Longueur du corps (unités Blender) | 10,955 | 12,935 (×1,18) |
| Envergure ailes ouvertes | ≈ 9,7 (ailes ×0,7) | **16,79** (1,30 × la longueur du corps) |
| Taille en jeu (même échelle : 9 studs / 10,955 u, puis ×1,35) | 12,2 studs | corps 14,3 studs, envergure 18,6 studs |
| Textures | couleur + rugosité 512 | couleur + rugosité + **normale** 512 (écailles en relief) |
| Paupières / expressions | aucune | clignement par les os du jeu, joie, curiosité, fierté |
| Pistes | Repos, Vol, Plane refaites | Repos, Vol, Plane refaites + **Accueil** (nouvelle) + 19 pistes de la famille adaptées |

Nouveautés visuelles : poitrail plus large, cou plus long, posture fière, grands yeux à iris émeraude peint (reflets
peints, non émissif), 2 grandes cornes balayées vers l'arrière + cornes de joue + corne de nez, collerettes de joue,
toupet, crocs haut et bas, gueule et langue ; grandes ailes (bras, coude, pouce griffu, 4 doigts, membrane festonnée
dégradée avec nervures) qui se replient en cape le long des flancs (dos libre pour la selle, rien ne traîne au sol) ;
écailles peintes (Voronoï), plaques ventrales crème, dos plus foncé, épines dorsales jusqu'à la queue, accents dorés
sur cornes et griffes ; une seule petite surface Neon (la braise du bout de la queue).

Chiffres exacts : `stats.json`.

## Fichiers

- `Brindeflamme_BraiseMalicieuseV2.blend` — modèle, squelette, toutes les pistes (`*_famille` = pistes d'origine).
- `Brindeflamme_BraiseMalicieuseV2.fbx` — export (mêmes réglages qu'en v1 : -Z avant, Y haut, sans os feuilles) :
  armature `Os_Brindeflamme`, maillages `Brindeflamme` et `Brindeflamme_Neon`.
- `textures/BraiseMalicieuseV2_{Color,Roughness,Normal}.png` — 512 × 512.
- `Anims_BraiseMalicieuseV2.blend` + `anims/*.rbxmx` (23 pistes) + `anims/anims.json`.
  - refaites : `Repos`, `Vol`, `Plane` (bouclées), `Accueil` (3 s, non bouclée : accroupi, ailes ouvertes, deux
    battements, petit bond, yeux souriants) ;
  - adaptées (pistes Dragon_Quadrupede dont seul le repli des ailes est corrigé pour les grandes ailes) :
    Decollage, Atterrissage, Collecte, Depot, Marche, Course, Rugissement, Presentation, Regard, Etirement, Secoue,
    Toilettage, Sommeil, Content, Baillement, Caresse, Salut, Gratte, Flaire.
- `rendus/planche_vues.jpg`, `rendus/planche_expressions.jpg`, `rendus/planche_chronologique.jpg`, `rendus/cycle_v2.mp4` (14 s).
- `scripts/construire.py`, `rendre.py`, `cycle.py`, `assembler.py`.

## Paupières (vérifié en rendu seulement)

`Paupiere.L/.R` ont leur tête au centre de l'œil et leur axe Z local = regard × haut. Le jeu (CreatureAnim) applique
`CFrame.Angles(0, 0, a.z / 100 * 1.8)` ; converti dans Blender (convention F·B·F de `export_anims.py`), cela donne une
rotation de −a autour de Z local, qui **referme** la paupière haute. Planche des expressions : a = 0 (ouvert), 0,9
(mi-clos), 1,8 (fermé) rendus avec exactement cette conversion. À confirmer dans Studio (sens de rotation des `Bone`).

## Installation dans Studio (place PRIVÉE, mode Édition)

1. Envoyer (Open Cloud) : le `.fbx` (type **Model**), `Color.png`, `Roughness.png`, `Normal.png` (type **Image**),
   et si voulu les `anims/*.rbxmx` (type **Animation**).
2. Renseigner `MODELE`, `COULEUR`, `RUGOSITE`, `NORMALE` dans `tools/studio/install_dragon_depart_v2.luau`, l'exécuter
   après `install_assets.luau`. Il crée `ReplicatedStorage.Assets.DragonsVariantes.Brindeflamme_BraiseMalicieuseV2`
   (même échelle que v1, attributs `VarianteDepart`, `AnimSetPropose`, `Provisoire`). Rien d'existant n'est modifié.
3. Renseigner les identifiants d'animation non nuls dans `src/ReplicatedStorage/Shared/Config/DragonDepart.luau`.

## Branchement (fait, inerte sans l'asset)

- `Shared/Config/DragonDepart.luau` : `Variante = "BraiseMalicieuseV2"` (PROVISOIRE ; `nil` = modèle actuel),
  identifiants d'animation (0 = piste de la famille).
- `Shared/Util/ModelFactory.luau` (`dragon`) : pour l'espèce `Brindeflamme` seulement, si
  `Assets.DragonsVariantes.Brindeflamme_BraiseMalicieuseV2` existe avec `VarianteDepart` correspondant, il est cloné à
  la place du modèle actuel et reçoit `AnimSet = "Dragon_BraiseMalicieuseV2"`. Sinon rien ne change, aucune erreur.
- `Shared/Config/Animations.luau` : `Sets.Dragon_BraiseMalicieuseV2` = copie de `Dragon_Quadrupede` surchargée par
  les identifiants non nuls de `DragonDepart`. Tant que tout vaut 0, il est identique au jeu de la famille.
- Non branché : la piste `Accueil` (aucun appel du jeu ne la joue encore) ; l'assise du cavalier (Brindeflamme n'est
  pas montable dans `Assises.luau`, fichier GÉNÉRÉ). Valeurs proposées si on le rend montable : os `Ventre`,
  `up = 0.025`, `large = 0.03` (fractions de la plus grande dimension du maillage, 16,73 u, envergure de liaison
  comprise ; dos à 0,42 u au-dessus de l'os, demi-largeur du tronc 0,50 u). Une zone sans épines est prévue sur le dos.

## Limites connues

- Non testé dans Roblox (voir encadré). L'échelle suppose `ScaleTo(LONGUEUR / plus grande dimension)` comme v1 ;
  comme la boîte du maillage v2 inclut les ailes ouvertes de la pose de liaison, `LONGUEUR` = 13,75 studs.
- Les pistes de la famille non téléversées en version adaptée gardent l'ancien repli : avec les grandes ailes v2, les
  ailes repliées peuvent alors s'écarter en éventail. Téléverser au moins Decollage, Atterrissage, Collecte, Depot.
- Pendant Collecte et Depot (pistes de la famille, jouées en vol à 0,65), les ailes restent mi-repliées : lisible mais
  moins ample que la piste Vol.
- Les textures de mutation (Accroches, palette v4) ne sont pas adaptées à cette texture.
- Le Neon est teint par le jeu (`neonColor` de l'espèce) comme pour les autres modèles propres.

## Refaire

```
blender -b -P scripts/construire.py -- .
blender -b Brindeflamme_BraiseMalicieuseV2.blend -P scripts/rendre.py -- vues rendus/tmp/vues   (expressions, cycle, video)
python scripts/assembler.py vues rendus/tmp/vues rendus/planche_vues.jpg      (expressions, chrono, video)
blender -b Anims_BraiseMalicieuseV2.blend -P ../scripts/export_anims.py -- anims
```
