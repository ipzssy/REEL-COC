# ANIMATIONS.md

## Écrit (procédural, côté client — Visuals.luau)
- Dragons : décollage, vol en courbe de Bézier vers le vortex, orbite de récolte, transport d'orbe visible, descente vers l'entonnoir, retour au perchoir, oscillation de vol. Attente si la collecte est pleine.
- Lézards : aller-retour collecte ↔ vente avec rebond de marche, file sur 3 voies.
- Vortex : rotation, couleur et taille par palier de Rebirth. Œufs rares : vibration de coquille + particules + lumière.
- Interface : apparition des menus (UIScale, easing Back).

## À faire (rigs Blender requis)
Dragons : marche, course, vol (battements réels), décollage, atterrissage, repos, récolte, transport, dépôt, monture, éclosion, transformation, mutation.
Lézards : marche, course, récolte, transport, vente, repos. Gardiens : repos, détection, poursuite, retour au nid.
Méthode : animations Blender exportées en FBX → Animation Editor/Importer → AnimationId, jouées via AnimationController.

## Phase 3 — famille prototype « Quadrupède » (2026-12-16) — PROVISOIRE
Squelette du Braisillon (37 os), 24 images/s. Source : `blender/scripts/phase3_braisillon.py` appliqué à
`blender/dragons_v2/braisillon/Braisillon.blend` → copie `blender/dragons_v3/prototype/Braisillon_Phase3.blend`, puis
`export_anims.py` → `blender/dragons_v3/prototype/anims/` → envoi Open Cloud (type `model/x-rbxm`).

| Animation | Images | Boucle | Usage en jeu |
|---|---|---|---|
| Marche, Course | 48, 24 | oui | prêtes, pas encore utilisées (aucun déplacement au sol des dragons) |
| Collecte | 36 | non | au vortex, quand l'orbe apparaît (poids 0,65 sur le vol) |
| Dépôt | 36 | non | à l'atterrissage, quand l'orbe est lâchée |
| Regard, Toilettage, Bâillement, Secoue, Étirement, Content | 36 à 72 | non | gestes au perchoir (ComportementDragon) |
| Sommeil | 96 | oui | la nuit, 35 % des dragons posés |

À faire pour finir la famille prototype : caresse, réaction au propriétaire, rugissement par espèce, virages en vol,
pattes posées par IK. Puis validation, avant les 11 autres familles.

### Lot 2 (2026-12-16 soir) — `phase3_braisillon_lot2.py` → `Braisillon_Phase3_lot2.blend`
| Animation | Images | Usage en jeu |
|---|---|---|
| Caresse | 72 | invite locale « Caresser » (F) sur les dragons posés du joueur |
| Salut | 48 | le propriétaire entre dans un rayon de 14 studs |
| Gratte, Flaire | 48 | gestes au perchoir (poids 2 et 3) |

### Lot 3 (2026-12-16 nuit) — virages et sons
Roulis procédural (`Shared/Logic/Inclinaison.luau`) appliqué par-dessus les animations, toutes familles volantes.
Sons des gestes : `CreatureSons.luau` (Salut, Caresse, Flaire, Gratte, Decollage).

### Grande livraison (2026-12-16 nuit) — gestes des 5 familles à squelette propre — PROVISOIRE
Agent spécialisé : `blender/dragons_v3/phase3_familles/{Wyverne,Hydre,Serpentin,Amphiptere,Raie}/*.rbxmx`
(planches : `phase3_familles/planches/`, assemblées dans `SUIVI_VISUEL/2026-12-16_phase3_grande_livraison/animations_familles.jpg`).
- Wyverne et Hydre : 15 animations (Marche et Course comprises) ; Serpentin, Amphiptère, Raie : 13 (pas de déplacement au sol).
- Gestes : Baillement, Caresse, Collecte, Content, Depot, Etirement, Flaire, Gratte, Regard, Salut, Secoue, Sommeil, Toilettage.
- 69 ressources Animation envoyées (Open Cloud, modération Approved) et ajoutées aux jeux `Dragon_<Famille>` de
  `Config/Animations.luau`. Les 12 familles disposent maintenant de gestes au perchoir (les 7 autres partagent les
  jeux Quadrupède et Wyverne, avec leur profil de cadence).
- Défaut connu : le halo de l'Amphiptère ne suit pas la tête pendant certains gestes.


## Lézards v8 — gestes d'humeur (2026-12-16 nuit) — PROVISOIRE, écrit, non testé en jeu
Script `blender/scripts/lezards_v8_anims.py`, fichiers `blender/lezards_v8/anims/Lizard_<Jeu>/`. 6 gestes par squelette :
Regard, Content, Toilettage, Sommeil (boucle), Salut, plus Lechage (Gecko), GouteAir (Varan), Dresse (Basilic),
Deploiement (Collerette). 24 animations envoyées et approuvées ; première et dernière image = pose de Repos.
Pas encore appelés par le code du jeu (aucun déclencheur d'humeur des lézards) : à brancher.
