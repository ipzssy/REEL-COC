# BASE_DESIGN.md

Repère local (Layout.Local) : -Z = devant (vers la place), +Z = arrière.

| Élément | Position locale | État |
|---|---|---|
| Vortex | (0, 78, 26) | Écrit : couleur/taille selon Rebirth, rotation client |
| ~~Entonnoir + goulotte~~ | supprimés le 2026-12-17 | remplacés par le cristal flottant du collecteur (`Layout.Local.Funnel` = (0, 5,5, -10)) |
| Collecte | (0, 1, -10) | Écrit : orbes empilées visibles (24 max), invite « Récolter » |
| Chemin des lézards | collecte → vente | Écrit |
| Zone de vente | (0, 1, -44) | Écrit : invite + vente au contact |
| Habitats (≤ 8) | `Shared/Config/HabitatsVol` | Écrit, non testé en jeu (2026-12-17) : fermés (grille, lierre) si non débloqués |
| 3 incubateurs | gauche (x = -42) | Écrit |
| 5 stations de Roll | droite (x = 42) | Écrit |
| Panneau d'améliorations | (-30, 0, -42) | Écrit (ouvre le menu) |
| Vitrine des créatures | (30, 0, -38) | Non commencé |

## Évolution par Rebirth (phase 6/11)
Palier 0-6 : couleur du vortex (violet, cyan, rose, or, vert, rouge, blanc) + taille. À ajouter :
matériaux du sol, bâtiments, particules, sons, animation de production.

## Habillage d'après la maquette 06 (2026-12-09)
Clôture blanche ouverte vers la place, 21 dalles carrées sous les perchoirs, entonnoir en coupe dorée (6 disques),
tornade de 10 anneaux de la coupe au vortex, couleur d'identité par base (1 violet, 2 cyan, 3 or, 4 vert),
stand VENTE à auvent rayé rouge/blanc, 4 flèches dorées sur le chemin des lézards. Primitives en attendant les maillages Blender.

## Entrée (2026-12-11)
Ouverture de clôture : `Layout.GateHalf` = 22 de chaque côté de l'axe (les joueurs se bloquaient dessus). 4 bases testées à pied.

## 12 stades visuels de Rebirth (maquettes V2, 2026-12-12, EN ATTENTE DE VALIDATION)
`blender/scripts/monde9/village9.py` : `STG` (12 palettes) et `rebirth_v2`. Rendus : `REFERENCES/maquettes_phase9/v2/rebirth/`.
Capacité identique à tous les stades (21 emplacements, mêmes positions) ; seul l'habillage change :
socles de pierre (R ≥ 1), anneaux lumineux (R ≥ 3), éclats de cristal (R ≥ 6) ; portique plus haut à chaque stade, flèches
(R ≥ 2), fanal (R ≥ 4), arche (R ≥ 5) ; décor signature par stade : foin (R0), fontaines, obélisques, jardin, statues et
braseros, flèches de glace, canaux et coraux, rubans d'aurore, pylônes et arcs, îlots flottants, fragments et étoiles,
anneaux cosmiques et planète (R11). **Le vortex suit seulement `VortexStages` (Améthyste → Cosmique) : identique pour tous
les joueurs d'un même stade, jamais vendu ni personnalisable en Robux.**
Noël : guirlandes à la couleur du stade (R ≥ 3), boules géantes (R ≥ 6), étoile monumentale (R ≥ 9).

## Habitats et vols groupés — 2026-12-17 (PROVISOIRE, écrit, non testé en jeu)
Décision du propriétaire : fin des 21 emplacements alignés (2 au départ, 4, 6 visé, 8 maximum). Toutes les valeurs
sont dans `src/ReplicatedStorage/Shared/Config/HabitatsVol.luau` et marquées PROVISOIRE.

**Habitats** (`WorldBuilder.buildHabitat`) : `min(GameConfig.Base.MaxProductionSlots, 8)` habitats variés autour de la
cour, tous ouverts vers le collecteur : 1 nid de roche et 2 nid de racines bas près du collecteur (départ), 3-4 sur
terrasses latérales, 5-7 alcôves voûtées dans le rempart du fond (toit rouge, cornes d'or, écu, braseros), 8 nid au
sommet d'un pic rocheux. Hauteurs de 1,2 à 8,5 studs, socles de rochers irréguliers, marches vers le lit. Non débloqué :
visible mais fermé (grille de fer, lierre, cadenas, sans lumière). La pièce de gameplay reste `Perchoir<i>` (invisible ;
BaseService, Tutoriel, StudioTestHook inchangés) ; `Layout.slotLocal(i)` renvoie le lit de l'habitat i.
Supprimés : 21 piliers et dalles, clôture blanche (→ rempart bas crénelé en pierre + 2 tours d'angle à toit rouge),
entonnoir doré et goulotte (→ collecteur magique : bassin existant + cristal flottant + anneau de runes, où plonge la
queue de la tornade). Le vortex de Rebirth, la vente, les lézards, les incubateurs, le Roll, la fusion, le panneau
d'améliorations et la station de Force sont inchangés.

**Production en vols groupés** (`Shared/Logic/VolsGroupes`, serveur `ProductionService`) : l'habitat produit une
orbe à chaque « durée d'aller-retour » d'avant (même minuterie, jour/nuit compris) : le TAUX ne change pas
(`tests/volsgroupes.spec.luau` : même nombre d'orbes produites sur 10 min, jour, nuit ×2, bascule, dragon lent et très
rapide ; aucune orbe perdue ; taux livré sur 1 h à moins de 1 %). `rates()` et la production hors ligne sont intacts.
Quand un lot est prêt (≈ `IntervalleLot` 36 s d'orbes : 5 de jour, 9 la nuit pour un dragon de 8 s ; 2 pour le premier
vol), le dragon décolle, emporte tout, dépose au-dessus du collecteur (crédit à la fin du dépôt), revient et se pose ;
au moins `ReposMin` 6 s posé entre deux vols. Collecteur plein : il attend posé (`Waiting`), l'habitat s'arrête à
2 lots. Dragon retiré, déplacé ou vendu : ses orbes en attente et en vol sont créditées.
Attributs publiés sur `Perchoir<i>` (aucune CFrame répliquée) : `VolDebut`, `VolDuree`, `VolArrivee`, `OrbesHabitat`,
`OrbesPortees`, `Waiting`, `DragonSpecies`, `Mutation` (`TripStart`/`TripDuration` ne sont plus utilisés).

**Vol naturel** (`Shared/Logic/TrajectoireVol`, client `Visuals`) : accroupi 0,4 s → décollage 1 s (battements forts)
→ aller sur spline Catmull-Rom centripète (croisière 9 studs au-dessus du point le plus haut, profil de vitesse
trapézoïdal : accélération et freinage) → dépôt stationnaire 1,8 s (balancement, orbes lâchées une à une dans le bassin)
→ retour par une autre ligne (boucle de 7 studs) → atterrissage freiné 1,2 s → écrasement amorti 0,6 s. Ailes : cadence
selon la montée et la vitesse, plané en descente rapide (tenue 0,6 s minimum), orientation, tangage et roulis lissés.
Repos : gestes, sommeil la nuit, salut et caresse (existants) + petits pas sur le lit (18-40 s), regard qui se promène.
Orbes : petites orbes qui apparaissent autour de l'habitat, aspirées par le dragon au départ, lot porté sous lui.
Position = fonction continue du temps (test de continuité à 0,01 s près sur les 8 habitats) : un client en retard
reprend à la bonne phase. LOD : masqué au-delà de `creatureFar`, 10 Hz au-delà de 180, orbes et petits pas coupés
au-delà de 120-150 studs, squelettes figés selon `Champ`.

**À vérifier en jeu** : lisibilité des habitats et des grilles, collisions (socles, marches, rempart, tours) et passage
des montures, trajectoires (aucune traversée de toit d'alcôve, du rempart ou d'un autre habitat), dépôts simultanés,
cadence des ailes et plané, secousse, petits pas (glissement ?), performances 4 bases × 8 dragons, ordre de la
sauvegarde au départ du joueur (orbes en attente créditées seulement si le profil est encore en mémoire).
