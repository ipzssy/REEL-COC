# Village compact, défauts de la carte, limites et récupération des chutes

Corrections du propriétaire du 2026-12-16 (nuit), points 2 et 3 (`GAME_DESIGN.md` §0.2 et §0.3,
`CORRECTIONS_PRIORITAIRES.md`). **Écrit, non testé en jeu** : tests Lune et `tools/check.sh` verts, aucune
vérification dans Roblox Studio pour l'instant. Plans calculés : `SUIVI_VISUEL/2026-12-16_corrections_village/`.

**Les 12 biomes ne bougent pas** : `WildEntranceZ = -200`, `BiomeLength = 260`, `BiomeWidth = 200`, `biomeCenter`,
la barrière d'entrée, les nids et le décor des biomes sont inchangés. Seuls la zone des bases et le village changent.

## 1. Nouveau plan du village (`Layout.luau`)

| Élément | Avant | Après |
|---|---|---|
| Village (murs) | 560 × 460, x ±280, z -200 → 260 | **420 × 280**, x ±210, z -200 → 80 (`VillageSize`, `VillageNorthZ`, `VillageCenter`) |
| Place centrale | centre (0, 0, 0), rayon 46 | centre **(0, 0, -45)** (`PlazaCenter`), rayon **40** : au milieu exact des 4 entrées |
| Bases | x ±170, z 60 / 180, tournées vers (0, 0, z × 0,2) | x **±140**, z **-105 / 15**, parallèles, face à l'axe central (`BaseOffsetX/Z`) |
| Parcelles 1/3 et 2/4 | **superposées de 12,4 studs** | **10 studs d'écart** (option A de `PREPARATION/BASES_MONDE`) |
| Devant chaque base | — | bande libre de **33 studs** (`FrontReserve`) : station de Force (`Local.Entrainement`), arrivées, futures portes. Aucun décor de village dedans |
| Station de vol | (80, 0, -120) | **(62, 0, -178)**, entre l'arche et la base 2, pupitre vers la place |
| Classements | 2 + 2 de part et d'autre de la place (x ±76) | « avenue des classements » au nord de la place (x ±24, z 21 et 47), tournés vers l'axe |
| Colisée | — (nord du village à étendre) | **réserve** x ±75, z 53 → 250 (`ColiseeCenter`, `ColiseeReserve`), prairie hors des murs, sans relief ni décor |
| Rebirth / Calice | vertical dans la base | inchangé (plafond du village 150, murs à 400) |

Distances (lignes droites, `distances.md`) :

| Mesure | Avant | Après |
|---|---|---|
| Entrée de base → arche (moyenne) | 317 | **178** (-44 %) |
| Entrée de base → arche (bases 1-2 / 3-4) | 270 / 365 | 125 / 230 |
| Apparition → arche (moyenne) | 334 | 190 |
| Entrée de base → bord de la place | 110 | 62 |
| Entrées base 1 ↔ base 2 (en face) | 228 | 164 |
| Entrées base 1 ↔ base 3 (même côté) | 99 | 120 (les parcelles ne se chevauchent plus) |
| Entrées base 1 ↔ base 4 (diagonale) | 259 | 203 |
| Surface du village | 257 600 | 117 600 (-54 %) |

### Décor du village recalé (`WorldBuilder`, `WorldAmbience`)
- Tout ce qui était centré en (0, 0, 0) suit `PlazaCenter` : place, fontaine, statue, gradins, plaque, jets, fleurs,
  couronne de cerisiers / lanternes, bannières, cristaux et massifs, arches fleuries et allées des 4 bases.
- Allée principale : de l'arche au centre de la place (155 au lieu de 200) ; haies et massifs seulement entre l'arche
  et la place (z < -93), pour ne pas croiser les arches fleuries.
- Couronne de la place, lanternes des allées, cerisiers épars : jamais dans une parcelle ni dans une bande libre
  (`Layout.inBaseArea`, `Layout.villageFree` : parcelles, bandes libres, place, allées des bases, allée principale,
  avenue des classements, station de vol, réserve du Colisée). Cerisiers épars : 40 essais au lieu de 26.
- Îles flottantes et cascades (VOLONTAIRES, sans collision) recalées hors des nouveaux murs.
- Relief (Terrain) : l'emprise du village est d'abord vidée (les anciennes buttes à (±100, -40) et (±90, 120)
  tomberaient sur les parcelles), puis la couronne de collines est posée **hors** des murs (centre à 0,84 r + 4 au-delà :
  aucune colline n'entre dans le village) et de part et d'autre de la réserve du Colisée ; deux petites buttes entre
  l'arche et les bases 1/2.
- Ambiances sonores (client `Ambiance`) et éclairage : fondés sur `WildEntranceZ`, inchangés. Clients vérifiés :
  `Ambiance`, `BiomeLightFx`, `Monde9Fx`, `VortexFx`, `Visuals`, `FusionFx`, `TrainingFx`, `Tutoriel` lisent `Layout`
  (aucune position du village écrite en dur). `StudioTestHook` : vitrine des mutations déplacée au nord de l'avenue.
- Positions écrites en dur hors de mes fichiers : **aucune** dans `EggService`, `MountService`, `TrainingService`
  (tous passent par `Layout`).

## 2. Défauts de la carte (relevé Studio v233 + audit des données sources)

Audit : `blender -b` sur les données de `Monde9Data` (1 667 pièces des biomes 1 à 9, |x| ≤ 112), en recalculant le
relief **visuel** exporté (`biomes9.height` aplati comme `export_monde9`). Résultat : **aucun décor « vc » ne flotte
au-dessus du relief visuel** (seule exception : l'eau du marais, au-dessus de son creux, voulue).

| Élément du relevé | Verdict (données sources) | Correction |
|---|---|---|
| `Porte` biomes 10-12, (0, 34, z), 31 studs | **involontaire** : linteau néon sans appui | linteau sans collision + 2 piliers posés au sol sous ses extrémités (x = ±41, hors du chemin) |
| `Porte` biomes 1-9 (masquée par Monde9) | **involontaire** : barre invisible mais SOLIDE à 31,5-36,5 (obstacle fantôme pour le vol) | sans collision ni requête ; piliers masqués ET traversables (le seuil sculpté a ses propres piliers) |
| `U_PanneauN` (0, 31, z), 27 studs | **voulu** : panneau suspendu sous le seuil sculpté `Seuil<i>` (`emble9.threshold`, arche à 40-52) | conservé |
| strates 3/5/8 (x ±103), cactus, `geant`, colonnes, orgues, champignons, arbres (x ±97) | **posés sur le relief visuel** (écart ≤ 0 sous leur emprise) ; le relief visuel remonte de |x| = 92 à 106 mais le sol de collision reste plat à y = 0 → le joueur s'enfonçait de 1 à 8 studs près des falaises | **berges** : rampes de collision invisibles de |x| = 93 à 100, par tronçons de 10 studs, hauteur mesurée (`World/BergesBiomes.luau`, généré par `tools/berges_monde9.py`) ; posées seulement si le décor Monde9 du biome est posé |
| `BanniereLiseré`, arches de l'allée, panneaux de classement (village) | **voulus** : liseré sous l'étoffe d'une bannière à poteau ; arches et panneaux sur poteaux | conservés (recalés avec le village) |
| Îles célestes (biome 9), rochers flottants (biome 7), nuages, aurores, îles et cascades du village, cristal de la fontaine | **voulus** | conservés |
| Vide au-delà des flancs des biomes et du fond | murs de 60 (falaises) / 80 (fond) franchissables en planant ou en volant | **limites invisibles** (§3) |
| Vide au sud du village (|x| > 100, z < -200) | aucun mur | murs sud du village (§3) |
| Parcelles 1/3 et 2/4 superposées de 12,4 | involontaire | bases parallèles (§1) |

## 3. Limites invisibles (`WorldBuilder.buildLimits`, dossier `Monde/Limites`)

Murs **ajoutés** (aucun décor de biome modifié), de y = -20 à `Espace.HauteurMurs` = 400 : flancs ouest / est / nord
du village, deux tronçons sud de part et d'autre de l'entrée du biome 1, un mur de 10 studs au-dessus de chaque
falaise de chaque biome (face intérieure à |x| = 100), le fond du biome 12. `CanCollide` (personnages, montures) ;
`CanQuery = false` : invisibles pour les lancers de rayons du jeu (caméra, sol des gardiens, visée) ; `CanTouch = false`.
Pas besoin de CollisionGroups. Le tronçon central du mur nord s'ouvrira vers le Colisée à son intégration.

`Espace.luau` (API inchangée, lue par le vol) : `SeuilChute = -40`, `plafond(pos)` = 150 au village / 120 dans les
biomes, `demiLargeur(pos)` = 210 au village / 100 dans les biomes ; ajouts : `PlafondVillage`, `PlafondBiomes`,
`HauteurMurs`, `ZNord`, `ZFin`, `dedans(pos, marge)`. Toutes les valeurs sont PROVISOIRES.

## 4. Récupération automatique (`Shared/Logic/Recuperation` + `Services/RecuperationService`)

- Mesure toutes les 0,25 s. Sous `SeuilChute` : retour immédiat. Hors des limites (coincé derrière un mur, au-dessus
  de 400) pendant 1 s : retour. Ignoré si mort, assis (station de vol) ou ancré (cinématique).
- Point de retour : **dernier sol sûr** (dernier appui au sol, dans les limites, à 8 studs des murs, à moins de 30 de
  haut) ; sinon la **base** du joueur s'il était au village ; sinon le **début de la zone** (entrée du biome, côté
  village) ; sinon la projection de sa position dans les limites. Sol trouvé par un rayon vertical.
- **Œuf porté : conservé** (choix proposé). Une chute n'est pas une capture : le gardien n'a rien repris, et renvoyer
  l'œuf au nid punirait un défaut de la carte. Anti-raccourci : un porteur dans la zone sauvage ne revient jamais plus
  près du village que l'endroit de sa chute, et le début de zone ne lui est jamais proposé (projection à la même
  profondeur). La poursuite continue normalement.
- Jamais de sanction : rien n'est retiré, `MoveWatch` est remis à zéro (pas de signalement « téléportation »).
  Message « Tu es revenu sur la terre ferme. », attributs `Recuperations` (compteur) et `RecupereA` (heure serveur,
  pour un fondu côté client si on le souhaite). Journal des 50 dernières récupérations (`RecuperationService.Journal`).
- Tests : `tests/recuperation.spec.luau` (zones, états, sol sûr, 4 sources, anti-raccourci du porteur, bords).

**À ajouter dans `Main.server.luau`** (liste `order`, après `"MoveWatchService"`) : `"RecuperationService",`

## 5. À vérifier en jeu (Studio)
1. Vue de dessus du village : 4 parcelles sans chevauchement, bandes libres dégagées devant chaque base, place,
   allées des bases, avenue des classements lisible depuis la place, station de vol accessible, aucun cerisier sur
   une allée, aucune colline dans le village. Captures avant / après réelles.
2. Apparition, retour à la base la nuit, flèches du tutoriel (rejoindre la base, zone sauvage), stand de vente,
   fusion, vortex, entonnoir : tout est en coordonnées locales de base, mais à revoir à l'image.
3. Murs : impossible de sortir en sautant sur un décor, en planant ou (plus tard) en volant, au village, le long des
   12 biomes et au fond du biome 12 ; la caméra ne « cogne » pas sur les murs invisibles.
4. Berges : marcher le long des falaises des biomes 1 à 9 (pieds sur la pente visuelle, pas dedans ni au-dessus).
5. Portes des biomes 10 à 12 avec leurs piliers ; biomes 1 à 9 : rien de solide en l'air sous le seuil sculpté.
6. Récupération : se faire tomber (commande de test ou Studio) au village, dans un biome, avec un œuf ; vérifier le
   point de retour, l'œuf conservé, l'absence de signalement MoveWatch, le message.
7. Performances : 30 murs et au plus 468 coins invisibles ajoutés (pièces ancrées, sans rendu).

## 6. Décisions à valider
- Plan proposé (bases à ±140, place à z = -45, bande libre de 33, avenue des classements au nord).
- Réserve du Colisée **hors** des murs actuels (le village reste compact ; à l'intégration, le mur nord recule).
- Œuf **conservé** lors d'une récupération (avec la règle anti-raccourci), plutôt qu'un retour au nid.
- Berges invisibles près des falaises (alternative : re-exporter le relief des biomes 1-9 plat jusqu'à |x| = 100).
- Valeurs PROVISOIRES : `SeuilChute` -40, plafonds 150 / 120, murs 400, délai hors limites 1 s, marge 8, sol sûr ≤ 30.

## 7. Points incertains
- Rien n'a été vu dans Studio : les positions du décor recalé sont vérifiées par calcul (plan, `inBaseArea`,
  `villageFree`), pas à l'image. Les cerisiers épars dépendent du tirage Roblox (`Random.new(7)`), non reproductible
  hors Studio.
- L'orientation des coins (`WedgePart` : côté haut à +Z local) est celle de la documentation Roblox ; à confirmer à
  l'image (une berge à l'envers serait une petite marche contre la falaise).
- Le terrain sauvegardé dans la place (si des collines anciennes y sont enregistrées) est effacé sur l'emprise du
  village au démarrage ; hors du village, rien n'est effacé.
- `Local.Entrainement` (station de Force) tombe dans la bande libre : (-68, -139), (68, -71), (-68, -19), (68, 49).
