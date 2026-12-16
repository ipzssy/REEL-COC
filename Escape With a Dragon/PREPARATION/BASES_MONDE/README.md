# Préparation « Bases et monde » — architecture médiévale draconique, apparences, passages secrets

> **Statut (2026-12-16) : PRÉPARATION, RIEN N'EST INTÉGRÉ AU JEU.** Aucun fichier du jeu, aucune place Roblox,
> aucun modèle n'a été modifié. Tous les réglages sont **PROVISOIRES**. Aucun prix n'est fixé.
> Cadre : phase 5 de la refonte V2 (`AUDIT_REFONTE_V2.md`, « Monde et bases ») et observations de ChatGPT
> (`OBSERVATIONS_DA_CHATGPT.md`), sans interrompre la phase 3.
>
> Convention : **MESURÉ** = relevé dans le code actuel ou calculé à partir de lui ; **PROPOSÉ** = à valider.

## Contenu du dossier

| Fichier | Rôle |
|---|---|
| `README.md` | ce document |
| `scripts/donnees.py` | source unique des données : valeurs MESURÉES (Layout, GameConfig, biomes9) et PROPOSÉES (secrets, thèmes) |
| `scripts/maquettes.py` | dessine les 4 maquettes PNG (PIL) à partir de `donnees.py` |
| `scripts/verif_secrets.py` | vérifie les secrets (zones protégées, poursuites) et mesure le plan des bases |
| `verification_secrets.md` | résultats générés par `verif_secrets.py` (2026-12-16) |
| `maquettes/01_base_medievale_vue_dessus.png` | plan coté d'une base, 21 emplacements à leurs positions réelles |
| `maquettes/02_base_medievale_elevations.png` | élévation depuis la place + coupe latérale (hauteurs réelles) |
| `maquettes/03_planche_9_themes.png` | les 9 thèmes sur la même structure |
| `maquettes/04_carte_passages_secrets.png` | 12 biomes en enfilade + village et Grotte du Dragon oublié |

Commandes (depuis la racine du projet) :
```
python PREPARATION/BASES_MONDE/scripts/maquettes.py       # quelques secondes
python PREPARATION/BASES_MONDE/scripts/verif_secrets.py   # environ 3 minutes (1 440 poursuites simulées par variante)
```
`verif_secrets.py` importe `tools/simulation_poursuite_v3.py` **en lecture seule** : il n'écrit que dans ce dossier
(lancer l'outil d'origine directement écrit, lui, dans `REFERENCES/maquettes_phase9/v3_simulations/`).

Sources lues : CLAUDE.md, DECISIONS.md, GAME_DESIGN.md, AUDIT_REFONTE_V2.md, REFONTE_V2_INSTRUCTIONS.md (§7, §18-22),
OBSERVATIONS_DA_CHATGPT.md, BASE_DESIGN.md, WORLD_DESIGN.md, SHOP_DESIGN.md, REFERENCES/DIRECTION_ARTISTIQUE_V2.md,
REFERENCES/ANALYSE_MAQUETTES.md, maquettes 06 et rendu Rebirth R05 de la phase 9,
`src/ReplicatedStorage/Shared/Config/Layout.luau`, `GameConfig.luau`, `VortexStages.luau`,
`src/ServerScriptService/Server/World/WorldBuilder.luau` (`buildBase`, `buildEvolution`, `buildBiome`), `Monde9.luau`,
`blender/scripts/monde9/biomes9.py` et `monde9.py` (emblèmes, repaires, cascades), `tools/simulation_poursuite_v3.py`.

---

## Décisions à valider (résumé)

1. **Orientation des bases** (bloquant pour les remparts) : le calcul montre que les parcelles 110 × 110 des bases 1-3
   et 2-4 **se recouvrent d'environ 12 studs** dans le code actuel (§1.6). Proposition : bases parallèles
   (`lookAt(0, 0, z × 1)` au lieu de `z × 0,2`) → 10 studs libres. À confirmer d'abord à l'image dans Studio.
2. **Rempart arrière reculé à z = 60-64** (la clôture actuelle à z = 54 traverse le perchoir 18).
3. **Places des incubateurs 4 et 5** déplacées en (-30 ; 12) et (-30 ; 1) (les positions de `Layout.incubatorLocal`
   tombent sur la station de fusion) : seulement si les incubateurs deviennent achetables.
4. **Thème ≠ Rebirth** : avec les thèmes, le Rebirth cesse de changer les matériaux du sol (`buildEvolution`) ; il ajoute
   des ornements de rang sur des points d'accroche, et garde seul le vortex.
5. **Thèmes sans aucun bonus de jeu** (ce qui règle la question de l'équilibrage du §19 de la consigne V2), tous
   obtenables gratuitement ; achat facultatif possible pour 5 thèmes au plus ; 3 thèmes de prestige jamais vendus.
6. **Secrets** : 12 alcôves (une par biome) hors du couloir, scellées pour qui porte un œuf, sans gain vers le village ;
   récompenses cosmétiques et Index seulement ; Grotte du Dragon oublié derrière la cascade ouest du village.
7. **Couloir de poursuite** : ses collisions restent droites ; les courbes sont seulement visuelles (§3.1).

---

## 1. Architecture médiévale draconique des bases : « l'Aire des Dragonniers »

### 1.1 Existant (MESURÉ dans le code)

| Élément | Position locale (X, Y, Z) | Réalisation actuelle (WorldBuilder.buildBase) |
|---|---|---|
| Parcelle | 110 × 110, clôture à ±54 | herbe + dalle de pavés 90 × 100, clôture blanche en bois |
| Ouverture avant | ±22 (`Layout.GateHalf`) | stand de vente au milieu (±8) → 14 studs libres de chaque côté |
| 21 perchoirs | 3 rangées de 7 en arc : x = -37,5 → 37,5 ; z = 24-30 / 36-42 / 48-54 ; sommet à y = 2 / 5 / 8 | cylindres d'ardoise + dalles de marbre |
| Entonnoir | (0, 14, 18), sortie (0, 3, 6) | 6 disques dorés empilés (diamètre max. 22) |
| Vortex | (0, 78, 26) | repère invisible ; tornade côté client (VortexFx), **12 stades de Rebirth** |
| Collecteur | (0, 1, -10) | bassin de pierre à rebord doré |
| Vente | (0, 1, -44) | estrade + auvent rayé rouge et blanc |
| Panneau d'améliorations | (-30, 0, -42) | panneau 16 × 12 (ouvre le menu) |
| Vitrine | (30, 0, -38) | non commencée |
| Incubateurs | (-42, 1, 12 − 11 (i−1)), **3** (PROVISOIRE) | cylindres néon orange |
| Stations Roll | (42, 1, 12 − 11 (i−1)), **5** | dalles néon bleues |
| Fusion | (-44,5 ; 0,3 ; -27), échelle 0,85 | station de la phase 7 |
| Évolution par Rebirth | matériaux du sol par palier, anneaux, cristaux, bannières, arche au palier 9 | `buildEvolution` |

Lecture : l'aspect « plateforme industrielle » vient du sol plat entièrement dallé, des primitives néon (incubateurs,
Roll) et de l'entonnoir en disques empilés. Les positions fonctionnelles, elles, sont bonnes et restent toutes
identiques dans la proposition.

### 1.2 Concept (PROPOSÉ)

Une **aire fortifiée de dragonniers** : enceinte basse crénelée, quatre tours d'angle et une porte à deux tours,
autour d'un **hémicycle de gradins** où les dragons trônent sur des perchoirs à griffes, face à un **calice runique**
qui nourrit le vortex. Silhouette en couronne : les tours et la grande statue arrière encadrent le vortex, qui reste
le point focal de chaque base. Style : pierre taillée, bois, ferronnerie dorée, runes lumineuses, couleurs saturées
(maquettes 02/06), formes généreuses et lisibles vues de haut. Aucun bâtiment fermé : rien ne sert à ouvrir un menu.

Maquettes : `maquettes/01_base_medievale_vue_dessus.png` et `maquettes/02_base_medievale_elevations.png`.

| Fonction (inchangée) | Nouvelle forme | Position | Collision |
|---|---|---|---|
| Clôture | **Remparts** crénelés (h 6-7, ép. 3-4), 4 tours d'angle (Ø 12, h 24), arrière reculé à z 60-64 | bord de parcelle | oui (boîtes simples) |
| Entrée | **Porte du Dragon** : 2 tours (Ø 10, h 26) à x = ±26,5, arche dont le dessous est à 18 studs, herse relevée décorative, blason du propriétaire | z = -55 | tours oui ; arche et herse non ; **ouverture ±22 conservée** |
| Perchoirs | **Perchoirs à griffes** (socle Ø 7, 4 griffes de pierre) sur **3 gradins en arc** ; sommet exactement à y 2 / 5 / 8 | `Layout.slotLocal` | gradins oui ; griffes non |
| Accès aux gradins | 2 escaliers latéraux (x = ±46,5) | z 20 → 46 | oui |
| Entonnoir | **Calice runique** : vasque de pierre dorée (y 10-18), 3 anneaux de runes qui tournent lentement (client), cristal au col | (0, 14, 18) | non |
| Goulotte | **Rivière de lumière** : aqueduc de pierre, liquide lumineux (Beam texturé) | (0, 3, 6) → collecteur | non |
| Collecteur | **Bassin des orbes** : fontaine à tête de dragon, orbes empilées visibles | (0, 1, -10) | rebord bas oui |
| Chemin des lézards | **Chemin des porteurs** : dallage clair, flèches-runes dorées incrustées | collecteur → vente | non (sol) |
| Vente | **Comptoir du marchand** : échoppe à colombages, auvent rayé conservé (identité maquette 06), coffres de pièces | (0, 1, -44), ±8 | comptoir oui |
| Incubateurs | **Couveuses à braise** : nids de pierre et arceaux de fer, braises lumineuses, sous la **halle ouverte des couvées** (toit sur poteaux, aucun mur côté cour) | x -42 (et -30 pour 4-5) | couveuses oui ; toit non |
| Roll | **Autels d'invocation** : table de pierre + 3 menhirs runiques | x 42 | autel oui ; menhirs non |
| Vitrine | **Galerie des trophées** : 3 socles (ornements de secrets, trophées d'arène plus tard) | (30, 0, -38) | oui |
| Panneau(x) d'amélioration | zone réservée front gauche (lot « panneaux physiques », séparé) | autour de (-30, 0, -42) | — |
| Statues | **S1** : grand dragon gardien de l'aire (h 32) derrière le rempart arrière ; **S2** : 2 petits dragons de garde au sommet des tours de porte | (0, 0, 70) ; tours | S1 socle seulement |
| Éclairage | 8 braseros (PointLight) au plus + lanternes et runes en matériaux lumineux | voir plan | non |
| Identité | bannières des tours de porte à la couleur de la base (1 violet, 2 cyan, 3 or, 4 vert), blason au nom du joueur | tours, arche | non |

### 1.3 Pièces modulaires à modéliser dans Blender (PROPOSÉ)

Toutes les pièces partagent un atlas de textures par thème (couleur, normales, rugosité, métal ; 1024 px) et des
**points d'accroche** (Attachments nommés) pour les ornements de thème et de rang. Triangles : LOD0 visé
(LOD1 ≈ 40 %, généré par décimation, et laissé à `RenderFidelity = Automatic`). Plafond d'import Roblox d'environ
20 000 triangles par maillage : à revérifier au moment de l'import. Dimensions en studs (L × l × h).

| # | Pièce | Dimensions | Tris LOD0 | Qté / base | Matériaux (thème « Bourg ») | Points d'accroche |
|---|---|---|---|---|---|---|
| 1 | `REMPART_Droit_12` | 12 × 3,5 × 6,5 (créneaux compris) | 350 | ≈ 26 | pierre taillée, chaperon de pierre claire | `Orn_Merlon`, `Orn_Face` |
| 2 | `REMPART_Raccord` (angle et bout) | 4 × 4 × 7 | 250 | 8 | pierre taillée | — |
| 3 | `TOUR_Angle` | Ø 12 × 24 + toit conique | 1 800 | 4 | pierre, ardoise ou tuiles, bois | `Rang_Cimier`, `Orn_Toit`, `Orn_Pied`, `Lum_Fenetre` |
| 4 | `TOUR_Porte` | Ø 10 × 26 | 1 600 | 2 | pierre, tuiles, fer doré | `Rang_Cimier`, `Statue_S2`, `Banniere` |
| 5 | `ARCHE_Porte` | portée 44, sommet 30, dessous à 18 | 2 200 | 1 | pierre, clé de voûte dorée | `Rang_Arche`, `Blason` |
| 6 | `HERSE_Decor` | 40 × 1 × 6 (relevée) | 300 | 1 | fer noirci | — |
| 7 | `GRADIN_Arc_R1/R2/R3` | 88 × 12 × 1 / 4 / 7 | 600 | 3 | pierre, marches de bois | `Orn_Bord` |
| 8 | `ESCALIER_Gradins` | 5 × 26 × 7 | 400 | 2 | pierre | — |
| 9 | `PERCHOIR_Griffes` (+ variante verrouillée : chaîne et sceau runique) | Ø 7 × 1,2 + griffes h 2,6 | 700 (+200) | 21 | pierre sombre, griffes de pierre polie | `Rang_Socle`, `Dragon` (dépose) |
| 10 | `CALICE_Runique` | Ø 22 × 8 (y 10-18) + pied | 3 500 | 1 | pierre dorée, cristal | `Rang_Couronne`, `Sortie` |
| 11 | `ANNEAU_Runique` (3 tailles) | Ø 26 / 20 / 14 | 300 | 3 | métal doré + runes lumineuses | — |
| 12 | `AQUEDUC_Lumiere` | 4 × 16 × 5 | 700 | 1 | pierre, liquide lumineux (Beam) | — |
| 13 | `BASSIN_Orbes` | Ø 14 × 3 + tête de dragon | 2 400 | 1 | pierre, bronze | `Orbes` (pile visible) |
| 14 | `COUVEUSE_Braise` (+ variante emplacement libre) | 8 × 8 × 6 | 1 200 | 3 (5) | pierre, fer, braises lumineuses | `Oeuf` |
| 15 | `HALLE_Couvees` (ouverte) | 27 × 33 × 12 | 3 000 | 1 | poteaux de bois, toit de tuiles | `Orn_Toit`, `Lum_Lanterne` |
| 16 | `AUTEL_Invocation` + 3 menhirs | Ø 8,4 × 1,5 ; menhirs h 6,6 | 1 000 | 5 | pierre, runes lumineuses | `Rune` |
| 17 | `COMPTOIR_Marchand` | 16 × 8 × 10 | 2 500 | 1 | colombages, toile rayée, coffres | `Pieces` |
| 18 | `GALERIE_Trophees` | 12 × 6 × 6 | 1 200 | 1 | pierre, velours, or | `Trophee_1..3` |
| 19 | `STATUE_Gardien` (S1) | 16 × 20 × 32 | 10 000 | 1 | pierre sculptée, yeux lumineux | `Rang_Statue` |
| 20 | `STATUE_Garde` (S2) | 4 × 6 × 8 | 3 000 | 2 | pierre ou bronze | — |
| 21 | `BRASERO_Pied` | 2 × 2 × 5 | 250 | 8 | fer, flamme (ParticleEmitter + PointLight) | — |
| 22 | `LANTERNE_Poteau` | 1 × 1 × 9 | 150 | 6 | bois, fer, verre lumineux | — |
| 23 | `BANNIERE_Tour` | 3 × 0,2 × 8 | 40 | 6 | tissu (texture à la couleur de la base) | — |
| 24 | `BLASON_Base` | 6 × 1 × 6 | 300 | 1 | bois, or (nom du joueur en interface 3D) | — |
| — | Sol de la cour, chemin des porteurs | — | 0 | — | MaterialVariant « pavés » + Decals de runes | — |

**Budget total visé ≈ 84 000 triangles par base en LOD0 (≈ 336 000 pour 4 bases)**, plus 15 000 au plus d'ornements
de thème par base. À mesurer dans Studio : la seule mesure existante (60 FPS sur PC avec 4 bases pleines, Ultra : 50)
porte sur les bases actuelles, beaucoup plus légères. Si le budget est dépassé : instancier une seule pièce de rempart,
fusionner les petites pièces par base, réduire S1 en LOD1 à partir de 150 studs.

### 1.4 Règles de construction (PROPOSÉ)

- **Positions** : aucune position de `Layout.Local`, `slotLocal`, `incubatorLocal` (1-3), `rollLocal`, `fusionCFrame`
  ne change. Le sommet des perchoirs reste à y = 2 / 5 / 8 (hauteur de dépose des dragons).
- **Collisions** : boîtes simples (`CollisionFidelity = Box` ou `Hull`) pour remparts, tours, gradins, escaliers,
  couveuses, autels, comptoir ; tout ornement, toit, bannière, griffe, arche au-dessus de 18 : `CanCollide = false`,
  `CanQuery = false`. Rien dans l'ouverture ±22 ni sur le chemin des lézards. Les collisions sont **identiques pour
  les 9 thèmes** (seule la géométrie décorative change).
- **Lisibilité** : remparts bas (la caméra passe au-dessus) ; les invites (incubateurs, Roll, collecte, vente) restent
  visibles de la porte ; les perchoirs achetés et verrouillés se distinguent par la variante (chaîne et sceau
  runique) en plus du grisé actuel.
- **Aucun bâtiment de menu** : halle, galerie et comptoir sont ouverts et servent les fonctions existantes.
- **Éclairage** : 8 PointLight par base au plus (braseros) ; lanternes, runes, braises et calice en matériaux
  lumineux ; ombres désactivées sur les petites lumières. Ambiance nocturne : les braseros s'intensifient la nuit.
- **Effets** (DIRECTION_ARTISTIQUE_V2 §5) : runes du calice animées en rotation, flammes à texture originale, liquide
  de l'aqueduc en Beam texturé ; aucune sphère lumineuse posée.

### 1.5 Points d'accroche pour le Rebirth (coordination avec le lot « Rebirth »)

Pour que le thème (architecture) et le rang (Rebirth) coexistent sans se contredire :
`Rang_Cimier` (sommet des 6 tours), `Rang_Arche` (clé de voûte), `Rang_Couronne` (bord du calice), `Rang_Socle`
(21 perchoirs), `Rang_Statue` (statue S1), et un cercle de runes au sol `Rang_Sol` autour du calice. Le lot Rebirth
décide de ce qui s'y pose (12 identités) ; le vortex reste piloté par `VortexStages` seulement. **Décision à valider** :
avec les thèmes, `buildEvolution` ne change plus les matériaux du sol (sinon un thème « Glace » deviendrait doré au
palier 9) ; ses ornements actuels (anneaux, cristaux, bannières, arche) migrent vers ces points d'accroche.

### 1.6 Problèmes mesurés sur le plan actuel (à confirmer dans Studio)

Calculés par `scripts/verif_secrets.py` à partir de `Layout.luau` (détails dans `verification_secrets.md`) :

| Constat | Mesure | Conséquence pour les remparts | Proposition |
|---|---|---|---|
| **Les parcelles des bases 1-3 (et 2-4) se recouvrent** | `lookAt(0, 0, z × 0,2)` tourne les bases 3/4 d'environ 40° et 1/2 d'environ 16° ; recouvrement ≈ **12,4 studs** ; le coin avant gauche de la base 3 tombe dans la base 1 au point local (42,6 ; 5,4), sur la ligne des stations Roll | impossible de poser 4 tours d'angle et des remparts continus | **Option A (recommandée)** : bases parallèles (`k = 1`) → 10 studs libres ; seule la place des 4 bases dans le monde change (tout l'intérieur est en local) ; à revérifier : routes du village (`Monde9`), apparition, flèches du tutoriel, caméra. **Option B** : `k = 0,8` → 2,7 studs (trop juste pour des remparts). **Option C** : garder l'orientation et des pans coupés : il faudrait couper ≥ 30 studs aux angles, ce qui heurte le panneau, la fusion et les perchoirs 15/21 → déconseillé |
| La clôture arrière traverse le perchoir 18 | perchoir 18 en (0, 8, 54), rayon 3,5 ; clôture à z = 54 | rempart arrière impossible à z = 54 | rempart à z = 60-64 (vers l'extérieur du village ; la marge arrière ne réduit pas l'écart entre bases voisines, voir tableau) |
| Incubateurs 4 et 5 sur la fusion | `incubatorLocal(4)` = (-42, 1, -21), `(5)` = (-42, 1, -32) ; fusion à (-44,5 ; -27) | — | (-30 ; 1 ; 12) et (-30 ; 1 ; 1), sous la halle élargie |
| Le calice surplombe le perchoir 4 | entonnoir y 10-18 au-dessus du perchoir 4 (0, 2, 24) | inchangé (déjà le cas) | garder la vasque ≤ Ø 22 ; vérifier qu'un grand dragon en 4 ne traverse pas le calice |

### 1.7 Remplacement progressif (PROPOSÉ, chaque étape testée dans Studio avec captures)

1. Décision d'orientation (§1.6) et test des 4 bases à pied et en monture.
2. Remparts, tours, porte (collisions) → test des entrées, de la monture et des lézards.
3. Gradins et perchoirs à griffes → test de dépose des 21 dragons (petits et grands), invites, grisé.
4. Calice, aqueduc, bassin → test de la chaîne vortex → orbe → collecteur → lézards → vente.
5. Couveuses, halle, autels, comptoir, galerie → test des invites et de l'éclosion.
6. Statues, braseros, bannières, blason → mesure des FPS avec 4 bases pleines (PC, puis protocole téléphone).
7. Thèmes (§2), puis branchement des ornements de rang (lot Rebirth).

---

## 2. Apparences de bases (9 thèmes)

### 2.1 Principe (PROPOSÉ)

Un thème **habille la même structure modulaire** : mêmes pièces, mêmes positions, mêmes collisions. Il change :
- les **matériaux** (MaterialVariant de la pierre, du bois, du toit, du métal) et l'**atlas de textures** des pièces
  (SurfaceAppearance préparées, clonées depuis un dossier par thème : à vérifier, la modification des textures d'une
  SurfaceAppearance par script à l'exécution est restreinte dans Roblox) ;
- les **ornements** posés sur les points d'accroche `Orn_*` (≤ 15 000 triangles par base, sans collision) ;
- la **palette** (pierre, toit, bois/métal, accent, lumière), la **couleur des lumières**, les **particules d'ambiance**
  (lucioles, flocons, braises, poussière d'étoiles…), la **végétation** et une boucle d'ambiance sonore discrète.

Un thème ne change **jamais** : le vortex (couleur, taille, effets : stade de Rebirth seulement), les positions,
les collisions, les invites, la couleur d'identité de la base (bannières), ni aucune statistique.

### 2.2 Catalogue (PROPOSÉ) — planche : `maquettes/03_planche_9_themes.png`

| # | Thème (nom proposé) | Thème de la consigne V2 | Matériaux et ornements | Lumière / particules | Obtention gratuite proposée |
|---|---|---|---|---|---|
| 1 | Bourg des Dragonniers | Village médiéval | pierre taillée beige, colombages, tuiles brun-rouge, ferronnerie dorée, bannières | chaude, braseros | **offert dès le départ** (défaut) |
| 2 | Sylve ancienne | Forêt enchantée | pierre moussue, bois vivant, toits de feuilles, racines autour des tours, champignons | verte, lucioles | Écailles 1 et 2 (secrets Prairie et Forêt) |
| 3 | Bastion de givre | Glace | pierre bleu pâle, glace translucide, argent, stalactites, neige sur les créneaux | froide, flocons | Écaille 5 + 1re évasion réussie au biome 5 |
| 4 | Forteresse infernale | Forteresse infernale | basalte, fer noirci, bronze, cornes, rigoles de lave (lumière, sans dégâts) | orange, braises | Écaille 6 + 1re évasion réussie au biome 6 |
| 5 | Palais de cristal | Palais de cristal | marbre blanc rosé, toits de cristal améthyste, grappes de cristaux | rose-violet, reflets | Écaille 8 + 1re évasion réussie au biome 8 |
| 6 | Cité des nuées | Céleste | pierre blanche, toits bleu ciel, ailes d'or sur les tours, nuages au pied des murs | dorée, plumes | Écaille 9 + 1re évasion réussie au biome 9 |
| 7 | Sanctuaire divin | Sanctuaire divin | marbre ivoire, or, colonnes cannelées, auréoles, statues ailées | blanche, rayons | Grotte du Dragon oublié + 6 Écailles au choix |
| 8 | Citadelle cosmique | Citadelle cosmique | pierre de nuit, toits violets étoilés, argent, anneaux orbitaux | violette, étoiles | Écailles 11 et 12 + 1re évasion réussie au biome 12 |
| 9 | Aire primordiale | Primordial | roche ancienne, ossements fossiles monumentaux, ambre, runes prismatiques | prismatique | les 12 Écailles + Grotte (**jamais vendu**) |

Les conditions gratuites s'appuient sur les secrets (§3) et sur des « premières évasions » : à brancher sur les faits
de progression déjà sauvegardés (à vérifier dans `Session`/sauvegarde), et à faire passer au simulateur seulement
pour estimer **quand** un joueur gratuit les obtient (aucun effet économique, puisqu'aucun bonus).

### 2.3 Obtention et boutique (respect de SHOP_DESIGN.md)

- **Aucun avantage de jeu** : les thèmes sont purement visuels (option retenue pour éviter tout « payer pour gagner »
  et toute nouvelle variable d'équilibrage ; la consigne V2 admettait des bonus pour les achats en monnaie du jeu :
  **décision à valider**).
- **Alternative gratuite pour chacun des 9 thèmes** (tableau ci-dessus).
- **Achat facultatif** : proposé pour 5 thèmes au plus (2 à 6) comme simple raccourci, prix affiché, contenu montré
  en aperçu 3D avant l'achat ; **Sanctuaire divin, Citadelle cosmique et Aire primordiale ne sont jamais vendus**
  (prestige d'exploration). Variante possible : achat en pièces du jeu (puits de monnaie) au lieu de Robux, à simuler
  avant. **Aucun prix n'est proposé ici.**
- Jamais d'offre déclenchée par un échec, une capture ou une envie de quitter ; pas de fenêtre répétée.
- **Le vortex n'est jamais vendu ni personnalisable** (règle absolue de CLAUDE.md).

### 2.4 Aperçu 3D, conservation, données

- **Catalogue royal** (menu, pas un bâtiment) : base miniature qui tourne dans un ViewportFrame, bascule jour / nuit,
  et « essayer sur ma base » pendant 20 s (affichage local, côté client, rien n'est enregistré).
- Changer de thème : gratuit, instantané, à volonté une fois le thème possédé ; refusé pendant une poursuite.
- **Conservé au Rebirth** (thèmes possédés et thème actif).
- Données (sauvegarde schéma 2, déjà prévue par l'audit) : `apparences = { possedees = {id…}, active = id }` ;
  serveur autoritaire : le client n'envoie que l'identifiant du thème voulu (`Guard.on`), le serveur vérifie la
  possession et pose l'attribut `Theme` sur le modèle de la base ; chaque client construit l'habillage localement
  (comme VortexFx), avec LOD.
- Index : catégorie « Apparences » (9 entrées, découvertes / à découvrir).

---

## 3. Passages secrets, ruines, chemins secondaires (12 biomes + village)

### 3.1 Règles d'équité de la poursuite (PROPOSÉ)

Zones protégées (MESURÉES dans Layout.luau et biomes9.py, repère local du biome, zl > 0 = côté village) :
couloir libre |x| < 36 ; murs latéraux à |x| = 100 ; nids à (±62 ; -70 / 0 / +70) avec clairière de 30 ;
structure emblématique à (122 ; +75), rayon 52 ; repaire du gardien à (+112 ; -75) pour les biomes impairs et
(-112 ; -75) pour les pairs ; cascades de `biomes9.FALLS` ; fondus de 60 studs entre biomes.

1. Chaque secret est une **alcôve ouverte dans le mur latéral** (|x| ≥ 100), hors de toutes les zones protégées.
2. **Aucun gain vers le village** : un secret est un cul-de-sac ou une boucle qui ressort au même endroit ou plus
   profond ; jamais de liaison entre deux biomes.
3. **Scellé pour qui porte un œuf** : à la prise d'un œuf, le serveur place le personnage dans un groupe de collision
   « PorteurOeuf » qui heurte les « Sceaux » des entrées (runes rouges visibles) ; impossible de s'y cacher du gardien.
4. **Couloir intouché** : ses collisions restent droites et planes ; « casser l'impression de couloir » se fait par
   le sol (tracé du chemin qui ondule à l'intérieur des 70 studs), les bords irréguliers au-delà de |x| = 36, le
   relief et le décor hors du couloir. Tout vrai dénivelé ou toute courbe des collisions du couloir exige une nouvelle
   simulation (voir §3.6 : +5 % de trajet coûte environ 100 poursuites réussies sur 1 440).
5. Rien n'est révélé par l'assistance ; les indices sont visuels et sonores, visibles depuis le chemin.

### 3.2 Les 12 secrets (PROPOSÉ) — carte : `maquettes/04_carte_passages_secrets.png`

| Biome | Secret | Type | Place (x ; zl) | Indice visible | Défi / interaction | Récompense (non payante) |
|---|---|---|---|---|---|---|
| 1 Prairie enchantée | L'Arbre creux aux pétales | passage caché + interactif | (-132 ; -28) | pétales qui s'échappent d'un cerisier géant collé à la falaise | toucher 5 pierres fleuries dans l'ordre d'éclosion | Écaille 1, ornement « Guirlande de pétales » |
| 2 Forêt ancestrale | La Vigie des Anciens Bois | chemin secondaire (canopée) + ruine | (-124 ; +20) | racines en escalier, lanternes de mousse | passerelles de branches, retour par un toboggan de racines | Écaille 2, page « Les premiers dragonniers » |
| 3 Désert oublié | Le Tombeau ensablé | passage caché + ruine | (-130 ; +4) | sable qui s'écoule en spirale vers une dalle en œil | tourner 3 statues de dragons-chacals vers le soleil | Écaille 3, ornement « Urnes des sables » |
| 4 Marais mystérieux | Le Sanctuaire englouti | chemin secondaire (nénuphars) + ruine | (+128 ; -22) | nénuphars géants qui s'illuminent à l'approche | sauts de nénuphar en nénuphar (champignons rebondissants) | Écaille 4, ornement « Lanternes des marais » |
| 5 Royaume glacé | La Grotte derrière la cascade gelée | passage caché | (-132 ; -18) | fissure bleutée et souffle de neige derrière la cascade | traverser le rideau gelé ; dragon ancien pris dans la glace | Écaille 5, fresque « Le Dragon de givre » |
| 6 Terres volcaniques | La Forge des anciens | interactif + ruine | (+130 ; -26) | marteau géant fiché dans la roche, étincelles | levier : un pont d'obsidienne descend (dans l'alcôve) | Écaille 6, ornement « Enclume draconique » |
| 7 Vallée électrique | Le Pylône endormi | interactif + boucle | (-128 ; +8) | arc électrique interrompu entre deux cristaux | tourner 3 cristaux, porte de maintenance, tunnel en boucle | Écaille 7, ornement « Cristaux-tempête » |
| 8 Grottes de cristal | La Salle des échos | interactif (mélodie) + passage | (+128 ; -30) | 4 cristaux qui sonnent une mélodie à l'approche | rejouer la mélodie de 4 notes | Écaille 8, ornement « Géode chantante » |
| 9 Royaume céleste | L'Escalier de nuages | chemin secondaire (plateformes) | (-136 ; +22) | nuages plus denses, dorés, toujours un peu visibles | monter jusqu'à un petit temple, redescente « en plume » | Écaille 9, ornement « Plumes d'or » |
| 10 Terres corrompues | Le Sanctuaire purifié | interactif + ruine | (+128 ; -28) | 3 braseros éteints dans une brume violette | allumer les 3 braseros : la brume se dissipe | Écaille 10, ornement « Brasero de purification » |
| 11 Royaume du néant | La Faille inversée | passage caché | (-130 ; 0) | débris qui « tombent » vers le haut | salle au décor à l'envers (gravité du joueur inchangée) | Écaille 11, ornement « Fragment du néant » |
| 12 Dimension primordiale | L'Atlas des étoiles | interactif (constellation) + ruine | (+128 ; -34) | étoiles posées au sol, constellation incomplète | déplacer 3 étoiles ; l'observatoire s'ouvre | Écaille 12, ornement « Sphère armillaire » |

Vérification géométrique (`verification_secrets.md` §1) : les 12 secrets laissent **64 studs** de marge au couloir
libre, au moins 8 studs aux clairières des nids (biome 4, la plus juste), 23 studs à la clairière emblématique
(biome 4), et ont un gain vers le village de 0 (culs-de-sac) ou négatif (boucles des biomes 2, 7 et 9).

### 3.3 Relief et personnalité des bords du chemin (PROPOSÉ, hors |x| < 36)

| Biome | Bords et relief (hors couloir) | Élément interactif d'ambiance (sans effet de jeu, hors couloir) |
|---|---|---|
| 1 | terrasses fleuries, menhirs, ruisseau qui serpente le long du bord | papillons qui s'envolent au passage |
| 2 | racines géantes en arches au-dessus des bords, sous-bois en contrebas | champignons qui s'allument |
| 3 | dunes, arches de grès, cage thoracique fossile | sable qui glisse des dunes |
| 4 | mares, passerelles de planches, saules penchés | grenouilles et bulles |
| 5 | blocs de glace, lac gelé en contrebas, aurore | cristaux de givre qui tintent |
| 6 | coulées de lave en contrebas, colonnes de basalte | jets de vapeur (visuels seulement) |
| 7 | pylônes en ruine, arcs électriques entre rochers | étincelles qui suivent le joueur |
| 8 | grappes de cristaux géants, plafond de géodes au-dessus des falaises | cristaux qui sonnent |
| 9 | îlots flottants, ponts de nuages au loin | plumes dorées qui tombent |
| 10 | monolithes, flaques de poison hors couloir | brume qui s'écarte au passage |
| 11 | fragments flottants, failles | débris qui tournent autour du joueur |
| 12 | planètes, anneaux, porte primordiale | constellations qui s'allument |

Nids et gardiens (observation de ChatGPT) : chaque nid posé dans une niche du décor propre au biome (souche, dune,
îlot gelé, cratère…), à sa place actuelle ; repaire du gardien éclairé et creusé dans la falaise (déjà présent dans
les maquettes V2 de la phase 9), avec des traces (griffures, ossements, trésor) menant vers lui.

### 3.4 Grotte du Dragon oublié (village) — consigne V2 §22

**Gratuite, accessible dès le début, par exploration seule, jamais révélée par l'assistance.**

| Étape | Proposition |
|---|---|
| Entrée | derrière la **cascade ouest du village** (MESURÉ dans biomes9 `VFALLS` : x ≈ -305, z ≈ -70, largeur 16 ; entre la base 1 et l'entrée sauvage). Indice : des runes pâles brillent derrière l'eau quand on s'approche. |
| Clé ancestrale | 3 « dents de pierre » cachées dans le village : D1 sous l'arche du pont du ruisseau (z ≈ -108), D2 dans le creux d'un vieux cerisier au bord ouest, D3 au pied de la cascade nord, derrière l'écume. Positions PROVISOIRES, à caler sur le village refait. |
| Tunnel | les runes s'allument une à une sous les pas ; légère pente ; quelques fresques racontant la légende des dragonniers. |
| Porte scellée | 3 creux en forme de dent : la porte s'ouvre quand le joueur possède les 3 dents. |
| Sanctuaire | dragon de pierre endormi, coffre, fresque ; courte révélation (passable) : la statue s'éveille. |
| Récompense | **dragon secret exclusif « Dragon oublié »**, une fois par joueur, gratuit ; entrée Index « Secrets » ; condition du thème « Sanctuaire divin ». |

Contraintes techniques relevées : la cascade est **hors des murs invisibles du village** (|x| = 280) et le relief des
collines n'existe aujourd'hui qu'en décor **sans collision** (`Monde9` : visuel seulement) → la grotte demande une
ouverture locale du mur invisible et une vraie géométrie de collision fermée (impossible de sortir de la carte).
Statistiques du Dragon oublié : **à décider et à simuler** (un dragon de rareté « Secret » offert dès le début pourrait
déséquilibrer le début de partie ; proposition : apparence unique, production modeste, sans bonus de rareté).

### 3.5 Récompenses : jamais payantes

- **Écailles de mémoire** (12) et Grotte : une seule fois par joueur ; catégorie « Secrets » de l'Index (13 entrées).
- Ornements cosmétiques pour la galerie des trophées de la base ; pages du grimoire (légende) ; titre « Gardien des
  mémoires » à 12 Écailles ; conditions gratuites des thèmes (§2.2).
- **Aucune monnaie répétable** (pas de « route de farm ») ; si un petit coffre de pièces était voulu, il serait unique
  et à ajouter au simulateur économique avant intégration.
- Rien de tout cela n'est vendu ni accéléré en Robux.

### 3.6 Vérifier l'équilibrage avec `tools/simulation_poursuite_v3.py`

`scripts/verif_secrets.py` réutilise les fonctions de l'outil (gardien, profils, vitesses, poursuite) sans le
modifier. Résultats (2026-12-16, détails dans `verification_secrets.md`) :

| Variante | Jeu actuel (code relevé) | Proposition V3 (+8 % / +1,8) |
|---|---|---|
| Contrôle : outil d'origine = copie du script | 1 139 = 1 139 / 1 440 | 1 055 = 1 055 / 1 440 |
| **Secrets proposés** (gain 0, couloir inchangé) | **1 139 (+0)** | **1 055 (+0)** |
| Raccourci hypothétique de 20 studs (interdit) | 1 139 (+0) | 1 055 (+0) |
| Raccourci hypothétique de 40 studs (interdit) | 1 142 (+3) | 1 055 (+0) |
| Couloir réellement sinueux, trajet +5 % | 1 033 (-106) | 968 (-87) |
| Couloir réellement sinueux, trajet +10 % | 947 (-192) | 883 (-172) |

Lecture : les secrets ne changent pas la simulation **par construction** (ils ne touchent ni le trajet, ni le gardien,
ni l'arrivée). Le vrai risque n'est pas le raccourci final (les captures ont lieu près du nid), mais (a) une cachette
où le gardien ne suit pas — d'où le sceau pour les porteurs d'œuf — et (b) un couloir allongé par des courbes ou des
dénivelés, qui avantage fortement le gardien. Protocole avant toute intégration réelle du relief :
1. mesurer dans Studio la longueur réelle du trajet nid → village (ou le temps à vitesse fixe) avant / après ;
2. reporter le rapport dans `verif_secrets.py` (paramètre `allonge` de `bilan`) et comparer au tableau ;
3. si l'écart dépasse quelques poursuites, compenser ou renoncer au relief dans le couloir ;
4. vérifier dans Studio, en poursuite réelle, que le gardien franchit les pentes sans se bloquer.

---

## 4. Maquettes

| Image | Contenu | Exactitude |
|---|---|---|
| `01_base_medievale_vue_dessus.png` | plan coté (1 case = 10 studs), 21 perchoirs numérotés, calice, vortex, bassin, chemin des porteurs, vente, couveuses, autels, fusion, zone des panneaux, statues, braseros, ouverture ±22 | positions fonctionnelles exactes (Layout.luau) ; architecture PROPOSÉE |
| `02_base_medievale_elevations.png` | élévation depuis la place (porte et remparts avant en transparence) et coupe latérale | hauteurs réelles des perchoirs, de l'entonnoir et du vortex ; reste PROPOSÉ |
| `03_planche_9_themes.png` | même structure habillée par les 9 thèmes, palettes, matériaux, obtention gratuite | schématique (pas un rendu 3D) |
| `04_carte_passages_secrets.png` | 12 biomes (nids, emblèmes, repaires, cascades, couloir, secrets et parcours), village (bases avec leur rotation réelle, recouvrement visible), séquence de la Grotte | positions MESURÉES + secrets PROPOSÉS |

Ce sont des plans schématiques dessinés en Python (style parchemin), pas des rendus Blender : un rendu Blender puis une
capture Studio seront nécessaires avant toute validation visuelle (DIRECTION_ARTISTIQUE_V2 §7).

## 5. Points incertains

- Le recouvrement des parcelles des bases 1-3 et 2-4 est **calculé**, pas vu : à confirmer par une capture du dessus
  dans Studio. L'orientation parallèle proposée déplace la façade des bases 3/4 par rapport à la place et demande de
  refaire les routes du village dans les maquettes `Monde9`.
- Dimensions réelles de la station de fusion et des grands dragons sur les perchoirs : non mesurées (conflits possibles
  avec la halle et le calice).
- Budget de triangles par base (≈ 84 000) : estimation, à mesurer en FPS avec 4 bases pleines.
- Changement de textures par thème : passer par des SurfaceAppearance préparées et clonées (restriction de Roblox à
  vérifier avant de coder) ; MaterialVariant changeable par nom.
- Les faits « 1re évasion réussie au biome N » existent-ils déjà dans la sauvegarde ? À vérifier.
- La simulation de poursuite est en 2D et suppose un gardien qui coupe en ligne droite ; elle ne modélise ni les pentes,
  ni les obstacles, ni une cachette : d'où les règles strictes du §3.1.
- Statistiques et rareté du Dragon oublié : à décider et à simuler.
- Positions des 3 dents de pierre et de la grotte : à recaler sur le village refait.
