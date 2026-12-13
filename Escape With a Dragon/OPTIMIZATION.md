# OPTIMIZATION.md

## Mesures CQ V9 (2026-12-13) — voir TESTS.md
60 FPS (plafond du PC) dans les 9 biomes en Faible, Moyen et Élevé ; Ultra 55-58 FPS dans les biomes 6-8. Niveaux de
détail : triangles divisés par 1,1 à 2,7. Charge à 84 dragons : 60 FPS, serveur 58,8 Hz. Non mesuré : chargement,
appareil faible réel.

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

## Phase 9 V2 : budgets des nouveaux éléments et profils graphiques (2026-12-12, PROPOSITION, rien n'est intégré)
Triangles **mesurés** dans Blender (`monde9.py lod` → `budgets_mesures.json`, copie dans `REFERENCES/maquettes_phase9/v2/optimisation/`).
| Élément (LOD 0) | Triangles |
|---|---|
| Gardiens 1 à 12 | 2 074 (Wyrm de foudre) à 5 386 (Séraphin solaire) ; moyenne ≈ 3 540 |
| Nids 1 à 12 (avec œufs) | 822 à 1 396 |
| Maison à colombages | 2 438 |
| Tour | 1 640 |
| Pont à arches | 2 368 |
| Cascade (avec bassin, écume) | 1 530 |
| Arbre détaillé | 524 |
Démonstration LOD (`optimisation_lod.png`) : gardien 6 = 3 398 → 1 188 (LOD 1, 35 %) → 374 (LOD 2, 10 %) ; maison 2 438 → 852 → ~730.
Production : chaque modèle est exporté en 3 niveaux (décimation du même script) ; Roblox choisit via `RenderFidelity =
Automatic` pour les MeshPart, et notre `Champ` client masque ou fige au-delà des distances du profil.

### Scène la plus lourde visée : 84 dragons + 40 lézards + 4 joueurs
- Dragons : 84 × ~8 000 (LOD 0) serait ~670 000 triangles ; avec la répartition des distances d'une base vue depuis le
  village (≈ 20 % proches, 40 % moyens, 40 % lointains) : ~16 × 8 000 + 34 × 2 800 + 34 × 800 ≈ **250 000**.
- Lézards (40, ~3 000 chacun) : ~8 proches + 32 en LOD 1/2 ≈ **55 000**. Joueurs : négligeable.
- Décor du village et d'un biome visible (streaming) : **≈ 350 000 à 450 000** en LOD mélangés (instances partagées).
- Total visé : **≈ 0,7 million de triangles sur PC**, ≈ 0,35 million sur téléphone (profil Mobile ci-dessous). À mesurer en Studio.

### Profils graphiques proposés (PROVISOIRES ; repris par `GraphicsProfile` et `Champ`)
| Profil | Créatures animées | Masquage | Particules | Cascades / eau | Ombres | Cible |
|---|---|---|---|---|---|---|
| PC | 40 | 420 studs | 100 % | animées, écume, brume | oui | 60 i/s |
| Console | 30 | 360 studs | 75 % | animées, écume | oui | 60 i/s |
| Tablette | 20 | 300 studs | 50 % | animées, sans brume | légères | 30-60 i/s |
| Téléphone | 12 | 260 studs | 25 % | texture défilante seule | non | 30 i/s |
Textures : atlas de couleurs par biome (facettes colorées par sommet, pas de textures lourdes) ; 1 matériau partagé par
famille ; néons en matériau Neon unique. Streaming : `StreamingEnabled` (déjà actif), biomes en modèles `Atomic`
regroupés par biome, rayon cible 512 studs, nids, gardiens et chemin marqués `Persistent` seulement là où la poursuite
l'exige (gardien de la zone du joueur). Les décors d'ambiance (îles flottantes, cascades lointaines) sont `StreamingMode =
Nonatomic` et sans collision.
**Non mesuré** : téléphone, tablette, console réels ; ces chiffres sont des objectifs à vérifier en phase d'intégration.

## Profilage phase 9 — 4 bases pleines (2026-12-12 nuit, Studio solo, structure mesurée côté client)
- Instances 79 958 (client + serveur dans le même processus Studio), mémoire totale 579 Mo.
- Faisceaux actifs : 760, dont 512 dans les anneaux de volume des 4 vortex (8 anneaux × 16 faisceaux) → plus gros poste d'effets.
- Lumières : 170 PointLight actives (ZoneSauvage 78, Village 34, Bases 58), sans ombres, aucune gestion de distance.
- Particules : ~110 émetteurs actifs (~950 particules/s : décor ~550/s, vortex ~390/s).
- Dragons des bases : modèles légers (6 à 9 pièces), animés sous LOD (Champ.luau) — pas le premier poste.
- Gardiens : désactivés au-delà de 300 studs ; 12 670 à 18 000 triangles chacun.
Optimisations appliquées (client seulement) : `VortexFx` niveaux de détail (complet < 200 studs sur PC / 130 sur mobile,
un anneau sur deux jusqu'à 420, filaments seuls au-delà ; téléphone et effets réduits : un anneau sur deux) ;
`DecorLod` (lumières : PC 240, console 200, tablette 120, téléphone 70 studs ; particules : 300/260/200/160 studs, débit ×
profil). Résultat structurel : lumières 170 → 92, faisceaux 760 → 632 depuis le village.
**FPS non mesurés après optimisation** (Studio non affiché). À FAIRE fenêtre affichée : FPS médian/p95, MicroProfiler
(CPU client, rendu), puis émulateur d'appareils ; vrais téléphones par l'utilisateur. Serveur : non séparable en Studio
solo (un test « Serveur local + 2 clients » est possible avec accord).

## Profils graphiques (2026-12-12 nuit, CQ V4)
`Controllers/GraphicsProfile` : Faible / Moyen / Élevé / Ultra. Choix automatique (téléphone → Faible, tablette → Moyen,
PC → Élevé, plafonné par la qualité Roblox), puis descente d'un niveau si le FPS médian passe sous 85 % de l'objectif
(30 mobile, 60 PC) et remontée après 3 mesures à 98 %. Réglage « Qualité graphique » (auto ou forcé).
Mesures réelles et limites : `REFERENCES/captures_phase9/cq_v4_gardiens/PERFORMANCES_CQ_V4.md` (FPS bloqués à 15 par
Studio sans focus : aucune conclusion de FPS possible).

## Décor des maquettes (CQ V7, 2026-12-13)
`Controllers/Monde9Lod` (client) : chaque pièce de `World/Monde9` porte l'étiquette `M9Lod` et un niveau (1 complet,
2 allégé, 3 petit répété, 4 structure unique ; relief sans niveau, toujours affiché). Masquage par
`LocalTransparencyModifier` selon la distance horizontale à la caméra, 400 pièces examinées par image. Distances dans
`GraphicsProfile`. Mesure A/B : `Workspace.LodTest = "off"` (Studio). Triangles envoyés au rendu (calcul) : 476 k → 140 à
300 k pour 6 biomes. Collisions du décor : aucune (CanCollide false, CollisionFidelity Box). FPS : voir TESTS.md.

## CQ V10 lot 2 (2026-12-13) — mesures en arrière-plan seulement
Triangles des exports 4-9 : 111 k, 92 k, 88 k, 95 k, 99 k, 93 k. Mémoire solo Studio 1 658 Mo (client = serveur, même
processus), sons 37,8 Mo, textures 138,5 Mo, 75 652 instances. FPS, 4 joueurs, bases pleines : NON mesurés (Studio à
afficher, accord demandé). Aucun appareil réel testé.
