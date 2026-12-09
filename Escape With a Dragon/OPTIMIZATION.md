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
