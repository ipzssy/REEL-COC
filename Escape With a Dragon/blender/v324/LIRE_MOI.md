# V324 — modèles Blender (PROPOSITION, PROVISOIRE)

Deux modèles originaux, construits entièrement par script Blender (aucun Tripo, aucun outil payant, 0 crédit).
**Rien n'a été envoyé dans Roblox ni testé dans Studio** : un rendu Blender n'est pas une preuve d'intégration.

Refaire (Blender en arrière-plan, aucune fenêtre) :
```
blender -b --factory-startup -P blender/scripts/v324_modeles.py -- --modele dragon
blender -b --factory-startup -P blender/scripts/v324_modeles.py -- --modele entree
blender -b --factory-startup -P blender/scripts/v324_modeles.py -- --modele rendus      # -> CAPTURES/v324/blender
blender -b blender/v324/dragon_fulguraile/Anims_Fulguraile.blend -P blender/scripts/export_anims.py -- blender/v324/dragon_fulguraile/anims
```

## A. Dragon de départ « Fulguraile » (nom proposé, RARE garanti) — `dragon_fulguraile/`

Construit à partir de `dragon_depart_v2/scripts/construire.py` (NON modifié ; la version dérivée est écrite dans
`construire_genere.py`). Identité : écailles bleu électrique à joints bleu nuit, ventre/gorge en plaques dorées,
grandes cornes dorées annelées + couronne (2e paire), cornes de joue, collerettes bleu → or, grandes ailes (bras, coude,
pouce griffu, 4 doigts, membrane festonnée bleu nuit → cyan à liseré doré et nervures dorées), griffes dorées,
lame de queue dorée + **éclairs lumineux**, **yeux lumineux** (iris dans le maillage Neon, pupille fendue sombre).

| | |
|---|---|
| Fichiers | `Fulguraile.fbx` (armature `Os_Fulguraile`, maillages `Fulguraile` + `Fulguraile_Neon`), `Fulguraile.blend`, `Anims_Fulguraile.blend`, `textures/Fulguraile_{Color,Roughness,Normal}.png` (512), `anims/*.rbxmx` (24) + `anims.json`, `stats.json` |
| Triangles | corps **8 822** + Neon **344** = 9 166 (budget 10 000 par maillage respecté) |
| Taille (unités Blender) | longueur du corps 14,12 ; plus grande dimension 16,73 ; envergure ailes ouvertes 16,79 (même échelle que v2) |
| Os | **44** = les 37 os de la famille `Dragon_Quadrupede` (mêmes noms, directions, hiérarchie) + 6 os v2 (`Paupiere.L/.R`, `PaupiereBas.L/.R`, `Oreille.L/.R`) + **`Selle`** (enfant de `Ventre`, tête posée sur le dos = point d'attache du cavalier) |
| Pistes | refaites : `Repos`, `Vol`, `Plane` (bouclées), `Accueil` (3 s), **`Eclosion`** (4 s, nouvelle : roulé tête basse yeux fermés → se déplie → rugit gueule ouverte → déploie les ailes → pose fière ailes ouvertes) ; adaptées de la famille (repli d'ailes corrigé) : `Decollage`, `Atterrissage`, `Rugissement`, `Presentation`, `Collecte`, `Depot`, `Marche`, `Course`, `Regard`, `Etirement`, `Secoue`, `Toilettage`, `Sommeil`, `Content`, `Baillement`, `Caresse`, `Salut`, `Gratte`, `Flaire` |
| Assise (format `Assises.luau`) | os `Ventre`, up 0,025, large 0,03 (identique à v2) — ou l'os `Selle` directement |

Os principaux : `Racine, Bassin, Ventre, Torse, Cou1, Cou2, Tete, Machoire, AileBras/AileAvantBras/Doigt1-4 (.L/.R),
Epaule/AvantBras/Main (.L/.R), Queue1-5, Cuisse/Tibia/Pied (.L/.R)` + ajoutés ci-dessus.

Installation (place PRIVÉE, mode Édition, après accord) : même procédure que `dragon_depart_v2/README.md`
(Open Cloud : FBX type Model, 3 PNG type Image, `.rbxmx` type Animation ; script du type
`tools/studio/install_dragon_depart_v2.luau` à dupliquer pour `Fulguraile`). Le maillage `_Neon` doit recevoir
`Material = Neon` (couleur proposée cyan 115, 225, 255) ; le jeu peut le teindre comme les autres néons.
Les pistes de famille déjà publiées restent compatibles (mêmes noms d'os) ; `Selle` n'est animé par aucune piste.

## B. Entrée de base en crâne de dragon — `entree_crane/` — **v2 (2026-12-19)**

**v1 refusée** par le propriétaire (« ressemble trop à un rocher » : ellipsoïdes fondues par remaillage voxel, un seul
œil visible de face). Conservée : `EntreeCrane_v1.fbx`, `EntreeCrane_v1.blend`, `stats_v1.json` (régénérable par
`--modele entree_v1`).

**v2** : crâne de dragon **low poly à facettes nettes**, construit par coupes (lofts) + booléens exacts, **sans
remaillage** (`blender/scripts/v324_crane_v2.py`, appelé par `v324_modeles.py -- --modele entree`). Anatomie : museau
allongé vers −Y (pointe à y = −22), arête nasale et crêtes maxillaires, naseaux creusés, marche frontale, arcades
sourcilières en surplomb, **deux orbites tournées vers l'avant-extérieur** avec deux yeux néon en amande à pupille fendue
(visibles de face), mâchoire supérieure évasée dont la lèvre (bourrelet de gencive) descend le long de l'arche, rangées de
dents + 4 grands crocs supérieurs, branches de la mâchoire inférieure au sol avec dents et crocs dressés, menton plat sous
le seuil, colonnes de charnière, arcs zygomatiques, fosses temporales, crête sagittale épineuse ; 2 grandes cornes
annelées (vers l'extérieur puis l'arrière et le haut), 2 cornes arrière, 2 cornes de joue, 2 cornes de sourcil.
Ombres des creux cuites en **couleur de sommet `Col`** (Crane, Cornes) dans le FBX.

Unités = **studs BRUTS de la base V312** (réduits ×0,8 par `EchelleBase`). Origine = sol au centre du passage ; avant =
−Y Blender (export FBX : −Z avant, Y haut, mêmes réglages qu'en v1).

| Pièce (= MeshPart) | Triangles | Rôle / réglage proposé |
|---|---|---|
| `Crane` | 2 778 | os à facettes (voir ci-dessus) — couleur os ivoire |
| `Cornes` | 1 404 | cornes annelées à facettes + épines (crête, chanfrein, joues) — ivoire plus sombre / brun clair |
| `Dents` | 392 | dents, crocs, incisives : pointes toutes HORS de l'arche — blanc cassé |
| `Yeux` | 72 | **Neon**, deux amandes par œil séparées par une fente (pupille) |
| `Runes` | 372 | **Neon**, glyphes sur les colonnes de la gueule et sous les orbites |
| `Plaque` | 44 | face plane 8,6 × 2,3 (+ biseau 0,12) sur la marche frontale, entre les arcades |
| `Variante1_CornesOr` | 664 | gaines d'or sur les 42 % terminaux de toutes les cornes |
| `Variante2_Runes` | 912 | **Neon**, glyphes du museau, des flancs des colonnes et des branches |
| `Variante3_Couronne` | 78 | 5 fleurons d'or sur le crâne + 8 griffes de sertissure |
| `Variante3_Gemme` | 20 | **Neon**, gemme frontale au-dessus de la plaque |

Total sans variante **5 062** triangles ; avec les 3 variantes **6 736** (≤ 20 000).

**Largeur totale exacte (x) : 38,31** avec variantes, 38,19 sans (v1 : 38,54) — le jeu met l'envoi à l'échelle par sa
largeur. Boîte : x ∈ [−19,155 ; 19,155], y ∈ [−22,14 ; 18,50], z ∈ [0 ; 38,27]. Emprise au sol x ∈ [−15 ; 15].
⚠ Profondeur et hauteur plus grandes qu'en v1 (museau plus long vers la place : y min −22,1 au lieu de −17,3 ; pointes
des cornes à 38,3 au lieu de 33,7) : vérifier dans Studio que le museau ne gêne rien devant la porte.

**Plaque** : centre (0 ; −5,687 ; 21,933), normale (0 ; −0,961 ; 0,276) = 16° de la verticale (v1 : 32°), face visible de
face au-dessus des yeux. Le nom va sur la face avant de la boîte englobante.

Passage : **arche elliptique** de 21 de large au sol et 11 de haut au centre, 17,3 de large à 6,25 (= personnage de 5 studs
en jeu), y ∈ [−16,5 ; 9]. Contrôle automatique (stats.json) : **0 sommet et 0 face** de toutes les pièces dans l'arche
(marge 0,05). Seuil : le menton plat dépasse du sol de 0,85 brut au plus.

Collisions (à faire dans Studio) : `CanCollide = false` sur les pièces décoratives, ou au minimum
`CollisionFidelity = PreciseConvexDecomposition` sur `Crane` (une boîte englobante boucherait la gueule).

Rendus v2 : `CAPTURES/v324/blender/crane_v2_face.png`, `crane_v2_trois_quarts.png`, `crane_v2_profil.png`,
`crane_v2_variantes.png` (variantes 1 + 2 + 3), `crane_v1_v2_comparaison.png` (v1 à gauche, v2 à droite, de face) —
`-- --modele rendus_crane`.

## Rendus (locaux, Eevee) — `CAPTURES/v324/blender/`
`fulguraile_trois_quarts.png`, `fulguraile_profil.png`, `fulguraile_tete.png`, `fulguraile_eclosion_debut.png`,
`fulguraile_eclosion_rugissement.png`, `fulguraile_eclosion_ailes_deployees.png`, `entree_crane_face.png`,
`entree_crane_trois_quarts.png`, `entree_crane_profil.png`, `entree_crane_base_sans_variante.png`,
`entree_crane_toutes_variantes.png`.

## Limites connues
- Non testé dans Roblox : échelle, SurfaceAppearance, sens des os, collisions, lisibilité de la plaque.
- Fulguraile garde la silhouette et le corps de Brindeflamme v2 (même construction) : c'est une nouvelle espèce par les
  couleurs, cornes, yeux, queue et ailes, pas par l'anatomie. Les cornes sont imposantes ; à réduire si gênantes en selle.
- `Eclosion` : la pose de départ est « recroquevillée tête basse » et non une vraie boule ; à vérifier en jeu dans
  la coquille.
- Entrée v2 : non encore vue dans Roblox ; une seule couleur par MeshPart, l'ombre des creux dépend de la prise en charge
  des couleurs de sommet du FBX par l'importateur Roblox (sinon, seul l'éclairage du jeu marque les creux).
