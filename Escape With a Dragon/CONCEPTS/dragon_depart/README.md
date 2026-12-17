# Chantier 3 — Premier dragon (concepts et prototypes)

**Statut : concept à valider (propriétaire + ChatGPT). Rien n'est intégré au jeu**, aucun fichier de `src/`, des JSON,
des biomes ou de `tools/` n'a été modifié. Rendus Blender 4.5 (EEVEE) sans fenêtre ; un rendu Blender n'est pas une
preuve de fonctionnement dans Roblox.

## Le dragon de départ réel
Le dragon offert au début est **Brindeflamme** (`GameConfig.StarterDragon = "Brindeflamme"`, donné en taille *Moyen*,
mutation *Normal* par `BaseService`), et non Braisillon (Peu commun, dragon de la station d'entraînement). Fiche
actuelle (`DRAGON_DATABASE.json`, PROVISOIRE) : Commun · Feu · Draconet · « bébé dragon de feu, toupet et queue en
flamme » · puissance 11, vitesse 14, force 5, production de base 5,18, trajet 9,0 s · non montable.
Les trois variantes gardent cette identité : **même espèce, même squelette, mêmes animations**.

## À regarder
| Fichier | Contenu |
|---|---|
| `planche_comparaison.png` | les 3 variantes côte à côte (3/4 + ailes ouvertes) : **choix à faire ici** |
| `planche_braise.png` · `planche_protecteur.png` · `planche_eclaireur.png` | face, 3/4, profil, dos ailes ouvertes, gros plans œil, cornes, écailles, membrane |
| `planche_expressions_braise.png` | content, curieux, déterminé, fatigué, endormi, effrayé (variante recommandée) |
| `animations/braise_repos.mp4` | repos 4 s en boucle : respiration, regard, clignements, petit frisson d'ailes |
| `animations/braise_battement.mp4` | cycle de battement (0,67 s), 2 boucles, pattes repliées, nuages qui défilent |
| `animations/braise_decollage.mp4` | décollage 2,5 s : accroupi, ailes levées, grand coup d'aile, poussière |
| `animations/braise_plane_virage.mp4` | plané 4 s : virage à droite puis à gauche, contre-roulis de la tête, queue gouvernail, traînées de vent |
| `animations/braise_atterrissage.mp4` | atterrissage 2,5 s : freinage des ailes, pattes tendues, écrasement, ailes repliées, poussière |
| `SENSATIONS_DE_VOL.md` | propositions chiffrées (PROVISOIRES) pour le vol en jeu et sons candidats |
| `scripts/dragon_depart.py` | générateur Blender (variantes, expressions, animations) |
| `scripts/assembler.py` | planches (PIL) et vidéos (ffmpeg) |
| `rendus/` | images sources de chaque vue (les images des animations sont supprimées après l'encodage : régénérables) |

Refaire : `blender -b -P scripts/dragon_depart.py -- <planche|expressions|anim> <braise|protecteur|eclaireur> <dossier>/rendus`
puis `python scripts/assembler.py tout braise`.

## Les trois partis pris
1. **Braise malicieuse** — espiègle et lumineux : toupet et crête de flammes émissives, grands yeux émeraude
   (complémentaires de l'orange : regard lisible de loin), cornes courtes cerclées d'anneaux de croissance, queue en
   flamme. C'est la lecture la plus directe de la fiche actuelle (« toupet et queue en flamme »).
2. **Petit protecteur** — trapu et rassurant : corps ×1,12, cornes de bélier, plastron et plaques dorsales d'or
   martelé à rivets, queue-masse, yeux ambre. Lien le plus fort avec la DA médiévale des interfaces.
3. **Éclaireur des vents** — léger et aérien : ailes ×1,18, ailerons de membrane, cornes balayées vers l'arrière,
   queue en plumes, yeux bleu ciel. Promesse de vol, mais le moins « feu » des trois.

Points communs travaillés : tête ×1,1 et yeux ×1,1 (proportions de bébé), œil en 6 couches (blanc, liseré, iris
lumineux bombé, pupille fendue, 2 reflets), paupières haute et basse + sourcils, cornes en dégradé, écailles en relief
(cellules bombées, joints sombres, teinte variable par écaille, ventre clair à plaques), ailes à 4 doigts et pouce
griffu, membrane translucide nervurée, contour sombre épais (#1a0b04, même contour que les icônes V2).

## Recommandation : « Braise malicieuse »
- C'est le plus **reconnaissable à distance** (silhouette en flamme, yeux verts sur corps orange) et le plus fidèle à la
  fiche et au nom de l'espèce : aucun changement de données nécessaire.
- Ses flammes émissives donnent la « lumière intégrée au corps » demandée par la DA V2 sans ajout coûteux.
- À emprunter au *Petit protecteur* si l'on veut renforcer le lien médiéval : **un seul** élément d'or martelé
  (anneaux de cornes dorés ou petite plaque de poitrail), pas le plastron complet.

## Équilibrage débutant (proposition, aucun fichier modifié)
Calcul avec les formules d'`ECONOMY.md` (valeurs PROVISOIRES, sans améliorations ni multiplicateurs de vente) :

| | Brindeflamme (départ) | Braisillon (Peu commun, comparaison) |
|---|---|---|
| Valeur d'une orbe | 5,18 × 1 × 1 × 1,15 (Moyen) × 1,11 (puissance 11) ≈ **6,6** | 5,52 × 2,5 × 1,15 × 1,20 ≈ 19,0 |
| Trajet | 9,0 × 16 / 14 ≈ **10,3 s** | 8,7 × 16 / 16 = 8,7 s |
| Débit | ≈ 5,8 orbes/min → **≈ 38 pièces/min** | ≈ 6,9 orbes/min → ≈ 131 pièces/min (×3,4) |

- Sa production de base (5,18) est **exactement la médiane des 15 dragons Communs** (4,55 à 5,71) : ni piège ni
  avantage. **Proposition : ne rien changer aux statistiques.** Il doit rester faible en production pour que le premier
  œuf éclos soit une vraie progression.
- **Gratifiant sans toucher à l'économie** : tout passe par le visuel et le comportement.
  - *Croissance cosmétique* liée au niveau qu'on achète déjà (amélioration « Niveau », max 30) : niv. 10 crête plus
    haute et braises au battement ; niv. 20 flamme de queue double et iris plus lumineux ; niv. 30 aura de chaleur
    légère. **Aucun effet sur les statistiques.**
  - *Personnalité* : salut quand le joueur revient à la base (expression « content »), sommeil la nuit
    (« endormi »), sursaut quand un gardien rugit au loin (« effrayé »), air « déterminé » pendant ses trajets.
  - *Soin des animations* : repos vivant (respiration, regard, clignements), battement rapide de bébé, atterrissage
    avec écrasement : c'est ce qui le rend attachant, pas un bonus.
- À décider (non proposé ici) : le rendre montable. Les sensations de vol (`SENSATIONS_DE_VOL.md`) s'appliquent
  aujourd'hui à ses vols visibles et à toutes les montures Rare et plus.

## Limites honnêtes
- **Style différent du catalogue actuel** : ces concepts sont lisses et « dessin animé » (contours, gros yeux),
  alors que les dragons v4 du jeu sont à facettes. Soit le dragon de départ devient une mascotte assumée, soit il faut
  décider d'une direction commune avant de refaire d'autres espèces. **Décision du propriétaire nécessaire.**
- **Trop lourd pour Roblox en l'état** : 39 000 triangles (Braise), 36 000 (Protecteur), 45 000 (Éclaireur) avant
  optimisation ; limite 20 000 par MeshPart. Il faudra décimer ou retopologiser, puis **cuire** les matériaux
  procéduraux (écailles, membrane, dégradés) en textures pour `SurfaceAppearance`.
- **Contour épais** : obtenu par coque inversée. Possible dans Roblox (deuxième maillage aux normales inversées, faces
  simple face), mais cela double les triangles : à tester avant d'y compter.
- **Expressions** : construites en géométrie pour la planche. En jeu, seul le clignement est animé par un os
  (`Paupiere.L/.R`) dans ce prototype ; il faudra des os de sourcils, de paupière basse et de mâchoire (déjà présent)
  pour jouer les autres expressions.
- **Squelette** : proche de celui du jeu (Bassin, Ventre, Torse, Cou, Tête, Queue, ailes à 4 doigts) mais pas identique
  (Cou2, Queue5, Paupières en plus) : les `Accroches.luau` de Brindeflamme seraient à refaire à l'intégration.
- **Animations** : prototypes à images clés simples, non exportés en FBX, non testés dans Roblox ; la lumière d'EEVEE
  n'est pas celle de Roblox.
- **Écailles** : motif procédural ; de très près il évoque parfois des pavés plutôt que des écailles qui se
  chevauchent.
