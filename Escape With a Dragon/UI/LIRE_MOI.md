# UI/ — sources des interfaces et des icônes (chaîne validée le 2026-12-17 : Penpot + HTML/CSS + SVG + Blender)

## Direction artistique des icônes V2 (demandée le 2026-12-17, PROPOSITION non validée)
Les icônes V1 ont été jugées trop génériques, trop simples et sans identité draconique. Elles sont sauvegardées dans
`ARCHIVES/icones_v1_2026-12-17/` (tag git `icones-v1-sauvegarde`) et restent en service dans le jeu jusqu'à validation.
La V2 vise :
- des illustrations détaillées avec une identité draconique : écailles, crocs, cornes, serres, ailes membraneuses ;
- des matériaux médiévaux : or martelé, fer forgé, cuir, rivets, gemmes ;
- des couleurs vives, du relief (biseau et éclat spéculaire), le grain de la matière, un contour sombre épais (#1a0b04),
  une lumière venant d'en haut à gauche, une ombre portée, et un halo pour ce qui est magique.

## Série d'essai `icones_v2/` (4 icônes)
Pièce draconique, œuf de dragon, orbe tenu par des serres, Rebirth (médaillon de fer, vortex, ailes).
- Sources : `icones_v2/source/*.svg`. Le kit de matériaux commun est `_kit.svg` (dégradés, motif d'écailles, filtres
  de relief).
- Rendus : `icones_v2/export/<nom>.png` (512 × 512, fond transparent), `<nom>_256.png`, et `_planche.png` (fond
  sombre et fond clair).
- Couleurs du kit : `jetons_v2.json` (format W3C, importable dans Penpot).
- Les icônes ne sont **pas** envoyées sur Roblox et ne sont pas branchées dans le jeu : elles attendent la validation
  du propriétaire et de ChatGPT.

## Commandes
- `python tools/rendu_ui.py [serie]` : injecte le kit, rend chaque SVG ou HTML en PNG (Edge ou Chrome, sans fenêtre),
  produit la planche, puis **régénère `POUR_CHATGPT/RESSOURCES_INDEX.md`** automatiquement.
- `python tools/index_ressources.py` : régénère seulement l'index (à lancer avant chaque commit de visuels ou de sons).

## Rôle de chaque outil
| Outil | Rôle |
|---|---|
| SVG / HTML (Claude) | icônes, boutons, cadres, panneaux : sources versionnées, rendu en PNG |
| Blender | objets en 3D réelle (portraits, objets héros), quand le relief vectoriel ne suffit pas |
| Penpot | canevas partagé : composer les écrans PC, téléphone, tablette et console avec ces éléments, relecture par le propriétaire, export |
| Roblox Studio | intégration : PNG ≤ 1024 px → `upload_image` → ImageLabel / ImageButton, découpe 9-slice, TweenService |
