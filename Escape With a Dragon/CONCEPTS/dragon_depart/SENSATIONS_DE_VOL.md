# Sensations de vol — propositions (chantier 3, concept)

**Statut : propositions seulement. Aucun code modifié.** Toutes les valeurs sont **PROVISOIRES**, à régler en jeu
(Studio, PC + téléphone) avant toute validation. Elles partent des réglages actuels de
`src/ReplicatedStorage/Shared/Config/Vol.luau` et du comportement décrit dans `VOL_MONTURE.md` (vol écrit, non testé
en jeu). Les prototypes vidéo de `animations/` illustrent chaque point.

## 0. À qui cela s'applique
- **Brindeflamme n'est pas montable aujourd'hui** (Draconet exclu des selles, `saddleCompatible = false`). Pour lui,
  ces sensations concernent ses vols visibles : présentation après l'éclosion, tutoriel, déplacements dans la base,
  vitrine de l'Index. Le rendre montable serait une décision de jeu (équilibrage du vol, taille de la monture) : **non
  proposé ici**.
- Les mêmes règles valent pour **toutes les montures** (Rare et plus) : `VolFx.luau` (caméra) et `MountFx.luau`
  (ailes, inclinaison) ont déjà les points d'accroche nécessaires (`VolFx.inclinaison()`, attribut `EnVol`).

## 1. Inclinaison de la monture en virage (prototype : `animations/braise_plane_virage.mp4`)
| Réglage | Actuel | Proposé (PROVISOIRE) | Pourquoi |
|---|---|---|---|
| Roulis maximal | `RoulisMax` 28° | 28° (Cuir, Course), **32°** (Voltige, Royale) | les selles agiles doivent se *sentir* agiles |
| Gain de roulis | `GainRoulis` 0,45 | 0,45 | inchangé |
| Mise en roulis / retour | lissage unique | entrée **0,18 s**, sortie **0,35 s** (constantes de temps) | on « plonge » dans le virage, on se redresse en douceur |
| Tête | suit le corps | **contre-roulis 55 %** du roulis + regard **40 %** vers l'intérieur du virage | la tête reste presque horizontale : lisible, vivant |
| Queue | ondule | **gouvernail** : lacet de la queue = −35 % du roulis | la queue « tient » le virage |
| Ailes | identiques | aile intérieure −4° d'élévation, doigts de l'aile extérieure +3° | asymétrie visible sans coût |
| Tangage | `TangageMax` 18° | inchangé ; **−5° permanent en plané** (museau légèrement bas) | posture de glisse |

Le cavalier reste droit (déjà le cas dans `MountFx`).

## 2. Caméra et champ de vision pendant l'élan
| Réglage | Actuel (`Vol.Camera`) | Proposé (PROVISOIRE) |
|---|---|---|
| Champ de vision | 70 → 82 en élan | 70 → **84** ; montée en **0,25 s** (sortie rapide = coup de vitesse), retour en **0,6 s** |
| Recul | 22 → 30 studs | inchangé |
| Roulis caméra | 22 % du roulis | 22 %, **plafonné à 6°** (confort sur téléphone) |
| Tremblement | aucun | **aucun en vol** (règle actuelle conservée) ; seule exception : l'atterrissage (§5) |
| Option de confort | — | case « Effets de caméra réduits » dans Réglages : champ de vision +6 au lieu de +14, pas de secousse |

## 3. Synchronisation battements d'ailes / sons / particules (prototype : `animations/braise_battement.mp4`)
- **Une source de vérité : la phase du cycle d'ailes.** Le contrôleur lit la position de l'animation `Vol`
  (`AnimationTrack.TimePosition / Length`) et déclenche les effets sur des phases fixes :
  - **phase 0,30** (fin du coup descendant) : son de battement + bouffée de 6 à 10 particules d'air au bout des ailes ;
  - **phase 0,30** aussi : poussée visuelle du corps (+0,25 stud, déjà dans le prototype) ;
  - aucun son sur le coup montant (sinon bruit de mitraillette).
- Cadence : bébé (Brindeflamme) **0,67 s** par battement (16 images à 24 i/s, prototype) ; grandes montures 0,9 à 1,1 s.
  `AdjustSpeed` existant : 0,8 (plané proche) à 1,4 (montée, élan).
- Variation : 3 variantes du son de battement, hauteur aléatoire ±1,5 demi-ton, jamais deux fois la même d'affilée.
- Plané : on coupe les battements ; boucle de vent continue, volume = vitesse / vitesse d'élan (0,15 à 0,7).

## 4. Traînées de vent (prototype : traînées blanches de `braise_plane_virage.mp4`)
- `Trail` sur deux `Attachment` au bout de chaque aile : actif au-dessus de **60 %** de la vitesse de croisière ;
  `Lifetime` 0,25 s, largeur 0,3 → 0 stud, transparence 0,45 → 1, couleur blanc chaud ; en virage, seule l'aile
  extérieure garde sa traînée pleine (l'intérieure à 50 %).
- Élan : `ParticleEmitter` de « lignes de vitesse » devant la caméra (texture originale à produire), débit 0 → 40/s
  selon l'élan, durée de vie 0,2 s. Désactivé par « Effets réduits » et par le profil graphique Téléphone.
- Dragons de feu (Brindeflamme) : 2 à 4 braises par battement sortant du toupet et de la queue (couleur de la crête).

## 5. Décollage et atterrissage (prototypes : `braise_decollage.mp4`, `braise_atterrissage.mp4`)
- **Décollage** (`DureeDecollage` 0,7 s actuel → proposé **0,75 s**) : accroupi 0,15 s, ailes levées, grand coup
  d'aile avec anneau de poussière au sol (12 particules, rayon 1,5 → 4,6 studs, 0,9 s), son de décollage.
- **Atterrissage** (`DureeAtterrissage` 0,45 s actuel → proposé **0,55 s**) : ailes en freinage (battements vers
  l'avant), pattes tendues, contact, **écrasement** du corps (−0,3 stud puis rebond +0,06 en 0,25 s), ailes repliées.
- **Secousse à l'atterrissage** (seule secousse de caméra) : un seul coup vertical amorti, **0,5 stud** vers le bas,
  retour en **0,3 s**, amplitude × (vitesse verticale / `DescenteMax`), plafonnée ; nulle si « Effets réduits ».
- Anneau de poussière identique au décollage (matière selon le sol si l'information existe ; sinon beige).

## 6. Sons candidats (déjà repérés dans `SONS/SELECTION_V1.md`, licence CC0, aucun téléchargé ici)
| Moment | Candidats (page d'écoute) | Traitement proposé |
|---|---|---|
| Battement | [animal-wing-flap-09](https://sfxmint.com/sounds/animal-wing-flap-09) · [animal-wing-flap-14](https://sfxmint.com/sounds/animal-wing-flap-14) · [monster-movement-10](https://sfxmint.com/sounds/monster-movement-10) | bébé : tel quel ; grandes montures : −4 demi-tons |
| Décollage | [vulture-09](https://sfxmint.com/sounds/vulture-09) · [transition-whoosh-72](https://sfxmint.com/sounds/transition-whoosh-72) | superposer whoosh + 1er battement |
| Atterrissage | [shockwave-05](https://sfxmint.com/sounds/shockwave-05) · [breathing-04](https://sfxmint.com/sounds/breathing-04) | shockwave à −8 dB + souffle du dragon |
| Élan | [ambience-wind-71](https://sfxmint.com/sounds/ambience-wind-71) · [short-video-whoosh-03](https://sfxmint.com/sounds/short-video-whoosh-03) | whoosh à l'entrée en élan, vent en boucle |
| Vent continu | [blizzard-wind-10](https://sfxmint.com/sounds/blizzard-wind-10) · [hurricane-01](https://sfxmint.com/sounds/hurricane-01) | boucle à préparer, filtrée (passe-bas) à basse vitesse |
| Cri du bébé | [dragon-roar-03](https://sfxmint.com/sounds/dragon-roar-03) · [dragon-roar-02](https://sfxmint.com/sounds/dragon-roar-02) | **+4 demi-tons**, court (< 0,8 s) : un « piaillement » de dragonnet |

Respecter `SONS/CHARTE_SONORE.md` avant tout choix définitif ; les traitements (hauteur, filtre) doivent être notés
avec leur recette, comme l'exige la charte.

## 7. Ordre de test conseillé (quand le vol sera testé dans Studio)
1. Roulis/tête/queue (§1) sur une selle Cuir puis Voltige.
2. Champ de vision d'élan et option de confort (§2), sur téléphone d'abord.
3. Sons synchronisés à la phase (§3), puis traînées (§4).
4. Atterrissage et secousse (§5) en dernier : c'est le point le plus sensible au mal des transports.
