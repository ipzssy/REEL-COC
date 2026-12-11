# BASE_DESIGN.md

Repère local (Layout.Local) : -Z = devant (vers la place), +Z = arrière.

| Élément | Position locale | État |
|---|---|---|
| Vortex | (0, 78, 26) | Écrit : couleur/taille selon Rebirth, rotation client |
| Entonnoir + goulotte | (0, 14, 18) | Écrit ; maillage Blender `Entonnoir.fbx` prêt |
| Collecte | (0, 1, -10) | Écrit : orbes empilées visibles (24 max), invite « Récolter » |
| Chemin des lézards | collecte → vente | Écrit |
| Zone de vente | (0, 1, -44) | Écrit : invite + vente au contact |
| 21 perchoirs | 3 rangées de 7 en arc | Écrit : grisés si non achetés |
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
