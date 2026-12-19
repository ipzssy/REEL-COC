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

## B. Entrée de base en crâne de dragon — `entree_crane/`

Unités = **studs BRUTS de la base V312** (réduits ×0,8 par `EchelleBase`, comme le reste de la base). Origine = sol au
centre de l'ouverture actuelle (axe du rempart avant, z local = −M = −40,9) ; avant (vers la place) = −Y Blender
(export FBX : −Z avant, Y haut ; recaler à l'installation comme pour `TeteDragon`).

| Pièce (= MeshPart) | Triangles | Rôle / réglage proposé |
|---|---|---|
| `Crane` | 9 500 | os sculpté (écailles en relief, orbites, naseaux, fosses temporales), mâchoire inférieure au sol — Material Slate/Limestone, couleur os |
| `Cornes` | 4 722 | 2 grandes cornes annelées, cornes de joue, cornes de sourcil, crête, épines du nez — ivoire |
| `Dents` | 316 | crocs de plus en plus longs vers les côtés, tous HORS du passage |
| `Yeux` | 960 | **Neon** (pièce séparée, couleur réglable) |
| `Runes` | 420 | **Neon**, 14 glyphes gravés (front + colonnes de la gueule) — à allumer/éteindre |
| `Plaque` | 108 | face plane 8,6 × 2,3 (+ biseau), centre (0 ; −9,25 ; 20,68), normale (0 ; −0,848 ; 0,53) : SurfaceGui du nom du propriétaire |
| `Variante1_CornesOr` | 1 136 | gaines d'or sur les pointes de toutes les cornes |
| `Variante2_Runes` | 864 | **Neon**, ~24 glyphes de plus (museau, flancs, mâchoire) |
| `Variante3_Couronne` | 722 | couronne de 5 fleurons d'or + sertissure de la gemme |
| `Variante3_Gemme` | 48 | **Neon**, gemme frontale |

Total sans variante 16 026 triangles ; avec les 3 variantes 18 796. Proposition d'évolution (PROVISOIRE, à brancher dans
`majPorte`) : Renaissance 1 → `Variante1_CornesOr`, 3 → `Variante2_Runes`, 6 → `Variante3_*` (pièces masquées par
`Transparency = 1` sinon) ; couleur des runes = couleur du stade du vortex comme l'actuel `ArcRunes`.

Dimensions : emprise au sol x ∈ [−15,8 ; 15,7] (porte actuelle ±13,3 ; rempart à partir de ±11), hauteur 33,7 (pointes
des cornes), y ∈ [−17,3 ; 17,1] (les grandes cornes partent vers l'intérieur de la base au-dessus du rempart).
**La base n'est pas agrandie.**

Passage : gueule en **arche elliptique** de 21 de large au sol et 11 de haut au centre (porte actuelle : rectangle
18 × 10,1), 17,3 de large à 6,25 (= personnage de 5 studs en jeu). Contrôle automatique : 0 sommet des dents, cornes,
yeux, plaque et runes dans l'arche ; 20 sommets du `Crane` à moins de 5 cm du bord (lissage après découpe).
Seuil : la lèvre du menton dépasse du sol d'environ 0,5 à 1 brut (≤ 0,8 stud).

Collisions (à faire dans Studio) : `CanCollide = false` sur toutes les pièces décoratives, ou au minimum
`CollisionFidelity = PreciseConvexDecomposition` sur `Crane` (une boîte englobante boucherait la gueule) ; garder des
murs invisibles simples pour les colonnes.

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
- Entrée : volumes encore un peu « boudinés » (fusion de formes + remaillage), couleurs à régler dans Studio (une seule
  couleur par MeshPart) ; néons rendus presque blancs dans Blender (teinte réelle donnée par Roblox).
