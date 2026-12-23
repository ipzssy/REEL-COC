# UI/ — sources des interfaces et des icônes (chaîne validée le 2026-12-17 : Penpot + HTML/CSS + SVG + Blender)

**Style actuel des interfaces (24 décembre 2026) : `CHARTE_INTERFACE.md`.** Les icônes V3 et V4 servent toujours. Les cadres V3 et
les maquettes décrits plus bas ne servent plus : le jeu dessine ses fenêtres sans image de cadre.

## Direction artistique des icônes V2 (demandée le 2026-12-17, PROPOSITION non validée)
Les icônes V1 ont été jugées trop génériques, trop simples et sans identité draconique. Elles sont sauvegardées dans
`ARCHIVES/icones_v1_2026-12-17/` (tag git `icones-v1-sauvegarde`) et restent en service dans le jeu jusqu'à validation.
La V2 vise :
- des illustrations détaillées avec une identité draconique : écailles, crocs, cornes, serres, ailes membraneuses ;
- des matériaux médiévaux : or martelé, fer forgé, cuir, rivets, gemmes ;
- des couleurs vives, du relief (biseau et éclat spéculaire), le grain de la matière, un contour sombre épais (#1a0b04),
  une lumière venant d'en haut à gauche, une ombre portée, et un halo pour ce qui est magique.

## ICÔNES V4 (2026-12-18) : collection finale
Voir `icones_v4/LIRE_MOI.md` : 31 icônes, 6 nouvelles, 3 redessinées, planches et ids. La V3 reste la source des icônes inchangées.

## INTERFACES V3 (2026-12-17 soir, PROPOSITION — DA des icônes validée par ChatGPT sur la planche V2)
- `icones_v3/` : **les 23 icônes du jeu** (mêmes clés que `Config/Icons.luau`). Sources générées par
  `icones_v3/source/_fabrique.py` (coin, egg, orb, rebirth = copies des V2 validées). Nouveaux objets demandés :
  sac à dos d'aventurier (`backpack`), gantelet draconique (`strength`), ailes (`speed`).
  `export/_lisibilite.png` : chaque icône à 24, 32, 48, 64 et 128 px sur fond sombre et clair.
- `cadres_v3/` : boutons (or, vert, bleu, rouge, violet), cases du HUD (6 émaux), plaque de monnaie, pastille d'alerte,
  fenêtre, bandeau de titre, bouton de fermeture, barre de progression (cadre + remplissage), cases d'objet par
  rareté, onglets, bulle de conseil, fond de menu. Découpes 9-slice : `cadres_v3/decoupes.json` (SliceCenter Roblox).
- `maquettes_hud_v3/` : HUD PC 1920 × 1080, HUD téléphone 1688 × 780 (zones joystick et saut de Roblox réservées),
  menu « Mes dragons » ouvert. Fond = capture réelle du biome 1 ; contenu = HUD actuel (`Hud.luau`), habillage V3.
  Les valeurs du menu sont des exemples. Police de la maquette : Segoe UI Black ; police Roblox à choisir (PROPOSITION :
  FredokaOne ou LuckiestGuy).
- Rien n'est envoyé sur Roblox ni branché dans le jeu avant validation.

## V253 (2026-12-17 soir) : cadres allégés
Cases du HUD et boutons Accueil / Sauvage dans un même cadre LÉGER (`Royaume.LEGER`, `Royaume.caseV3`,
`Royaume.navV3`) : contour fin, liseré d'or mince, émail large, ombre douce, plus d'anneau de fer ni de cornières.
Images `cadres_v3/export/case_<émail>_v2.png` (facultatives, dessin par code identique). Icônes `speedPlayer` et
`speedLizard` ajoutées (25 icônes V3). Aperçus avant / après : `maquettes_hud_v3/apercus_integration/apercu_hud_v3_pc.png`
(avant) et `apercu_hud_v253_pc_leger.png`, `apercu_hud_v253_telephone_leger.png` (après) ; générateur
`apercu_hud_v3.py <racine> <sortie> [noms]`.

## Série d'essai `icones_v2/` (4 icônes, validée)
Pièce draconique, œuf de dragon, orbe tenu par des serres, Rebirth (médaillon de fer, vortex, ailes).
- Sources : `icones_v2/source/*.svg`. Le kit de matériaux commun est `_kit.svg` (dégradés, motif d'écailles, filtres
  de relief).
- Rendus : `icones_v2/export/<nom>.png` (512 × 512, fond transparent), `<nom>_256.png`, et `_planche.png` (fond
  sombre et fond clair).
- Couleurs du kit : `jetons_v2.json` (format W3C, importable dans Penpot).
- Les icônes ne sont **pas** envoyées sur Roblox et ne sont pas branchées dans le jeu : elles attendent la validation
  du propriétaire et de ChatGPT.

## Lisibilité constatée (planche `_lisibilite.png`)
Toutes les icônes restent reconnaissables à 32 px. À 24 px, les silhouettes tiennent mais les détails (écailles de
l'œuf, barres des statistiques, pépins du dé) disparaissent : 24 px est à réserver aux compteurs, les boutons du HUD
utilisent 48 px ou plus.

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
