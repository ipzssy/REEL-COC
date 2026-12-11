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


## Mesures CQ V5 (2026-12-10, Studio)
| Lieu (Studio, Play Solo, PC) | Client | Pire image | Mémoire client |
|---|---|---|---|
| Village (place) | 41 FPS | 30 ms | 391 Mo |
| Entre les 4 bases au palier Rebirth 9 | 40 FPS | 125 ms (1 pic) | 408 Mo |
| Biome 1 Prairie | 42 FPS | 55 ms | 481 Mo |
| Biome 2 Forêt | 43 FPS | 31 ms | 557 Mo |
| Biome 3 Désert | 42 FPS | 83 ms | 441 Mo |
| Poursuite (œuf pris en biome 1, gardien actif) | 39 FPS | 39 ms | 646 Mo |

Serveur : 39,5 Hz avec les 4 bases au palier 9 ; 36,2 Hz pendant la poursuite ; 460 Mo. Monde : 4 623 parts,
69 émetteurs de particules, 240 lumières. **Mesures Studio uniquement** : le client et le serveur tournent dans le
même processus que l'éditeur, ce qui plafonne autour de 40 FPS / 40 Hz. Téléphone, tablette et console réels :
**non mesurés**, à faire sur appareil avant publication.

## Mesures phase 7 — 4 bases pleines (2026-12-11, Studio)
80 créatures visibles, PC i5-9300H + GTX 1660 Ti, Studio en Play Solo. PC chargé par d'autres programmes : on lit la
**médiane** de la durée d'image, pas la moyenne.

| Mesure | Valeur |
|---|---|
| Durée d'image médiane | ~17 ms (~59 images/s, plafond 60) |
| 10 % des images les plus rapides | ≤ 11 ms |
| 10 % des images les plus lentes | ≥ 44 ms (autres programmes : processeur à 100 %) |
| Moyennes brutes observées | 23 à 58 images/s selon la charge du PC |
| Scripts client par image, sans → avec `Champ` | 2,03 → 1,25 ms |
| Animation des créatures, sans → avec `Champ` | 1,60 → 0,76 ms |

`Champ` n'anime complètement que les créatures à l'image (budget 12/20/30/40 selon le profil graphique).
Gain d'images par seconde : **non démontré**, noyé dans la variation due aux autres programmes. Téléphone, tablette,
console : **non mesurés**.
