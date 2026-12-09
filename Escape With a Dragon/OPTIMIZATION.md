# OPTIMIZATION.md

## En place
- StreamingEnabled activé (default.project.json).
- Dragons et lézards : aucune physique ni réplication de position ; le serveur écrit 4 attributs par trajet,
  chaque client interpole. 84 dragons = ~4 écritures d'attributs toutes les ~8 s par dragon.
- LOD client : modèles masqués au-delà de 420 studs, mises à jour à 10 Hz au-delà de 180 studs, option « masquer les dragons des autres ».
- Orbes de collecte plafonnées à 24 instances par base ; orbes du sac sans collision ni masse.
- Gardiens immobiles sans cible ; chemins recalculés toutes les 0,4 s seulement en poursuite.
- Œufs rares retrouvés par tag (CollectionService), pas de parcours du Workspace.

## Points de vigilance (à mesurer en Studio)
- `Session.sync` envoie le profil public toutes les secondes : passer à des deltas si > 5 Ko.
- PivotTo de modèles en primitives (≈ 40 parties) : remplacer par MeshPart unique Blender (1 pièce).
- Pathfinding : mesurer le coût avec 4 poursuites simultanées.
Cibles : 60 FPS PC, 30 FPS mobile milieu de gamme, < 1 Go mémoire client.

## Budget des dragons v2 (calcul, 2026-12-09 — à confirmer par mesure Studio)
| Modèle | Corps | Néons | Total |
|---|---|---|---|
| Braisillon | 5 618 | 2 580 | 8 198 |
| Orageante | 4 818 | 2 932 | 7 750 |
| Astreon | 6 692 | 6 812 | 13 504 |
Pire cas théorique : 21 dragons × ~8 000 = ~170 000 triangles par base pleine, ~680 000 pour 4 bases pleines.
Mesures prévues : MeshPart.RenderFidelity = Automatic (LOD natif de Roblox) ; `GraphicsProfile` masque les créatures
au-delà de 260 studs (téléphone) à 420 (PC) ; option « Masquer les dragons des autres joueurs ». Si le téléphone
reste sous 30 FPS avec 4 bases pleines : version LOD exportée à ~2 000 triangles (décimation du même script),
et néons d'Astreon allégés (barbillons, constellations et étoiles : répartition à mesurer).
