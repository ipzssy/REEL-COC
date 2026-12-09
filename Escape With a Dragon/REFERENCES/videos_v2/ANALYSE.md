# Analyse des 5 vidéos de référence v2 (2026-12-09)

Fichiers : `ref01.mp4` … `ref05.mp4` (copies des envois de l'utilisateur) ; planches : `planches/*.jpg`.

## Constat principal (change la méthode)
Les 5 vidéos montrent des créations faites PAR CLAUDE dans Roblox Studio (bandeaux « Claude make a dragon »,
« Claude Design Opus 5.5 », « Opus 5.5 Claude + ForgeGUI MCP », « 10 minutes with claude »). Ce ne sont ni des
sculptures d'artiste ni des maillages IA : ce sont des modèles **à facettes** (low-poly à ombrage plat, éclats
triangulaires, parfois voxels), dont la richesse vient de trois choses :
1. **Silhouette hérissée** : crinières et crêtes faites de dizaines d'éclats allongés, ailes à nervures marquées.
2. **Lumière intégrée au corps** : lignes néon (fissures, veines, bandes) sur un corps sombre, yeux lumineux,
   crocs blancs, halo coloré.
3. **Mise en scène** : fond sombre, contre-jour coloré, socle octogonal sombre à bord lumineux, particules,
   éclats, anneaux d'onde, bloom.
Conséquence : ce niveau est atteignable avec notre chaîne (Blender scripté → maillage à facettes + maillage néon
séparé → MeshPart Roblox, ou construction en pièces) **à condition de changer de style** : passer du lisse « peluche »
(Brindeflamme v1) au facetté cristallin à néons. Le générateur IA (Meshy) n'est plus nécessaire.

## Par vidéo
- **ref01** (Studio, « Claude make a dragon ») : 2 dragons voxels — un requin-dragon bleu nuit à bandes cyan néon et
  griffes cyan ; un dragon mécanique blanc/or à ailes dorées segmentées et yeux jaunes. Leçon : contraste corps
  sombre / lignes néon, silhouettes très typées.
- **ref02** (éclosion, « Claude Design ») : **référence de la révélation**. Séquence observée :
  1. œuf dans une cage dorée sur socle orné, chaînes + cadenas, losanges cyan à flèches qui orbitent (appels à toucher) ;
  2. touches → anneau cyan, le cadenas passe au vert ; 3. le cadenas saute, les barreaux s'ouvrent comme des pétales,
  pluie d'étincelles ; 4. œuf nu à réseau de fissures dorées lumineuses (Voronoï), anneau doré au pied ;
  5. charge : traits lumineux radiaux ; 6. flash blanc + onde circulaire ; 7. gerbe d'étincelles, éclats de coquille ;
  8. coupe : la créature (lion cristal violet) sur socle octogonal, fond noir violet ; 9. présentation : regard,
  veines qui pulsent ; 10. explosion d'éclats de cristal + paillettes ; 11. pose finale, veines allumées.
  Palette : or/orange pour l'œuf, couleur de l'élément pour la créature.
- **ref03** (« best dragon design on roblox ») : dragon serpentin céleste dans l'espace, corps en S, écailles bleues
  bordées d'or, nageoires/crinières cyan, bulles lumineuses, profondeur de champ. Famille « serpentins célestes ».
- **ref04** (Studio + ForgeGUI MCP) : dragon bleu nuit à grandes ailes membraneuses facettées, monté par le joueur,
  en jeu dans un monde à grille. Leçon : échelle (dragon ≫ joueur), lisibilité en vol.
- **ref05** (« 10 minutes with claude ») : vitrine de créatures avec étiquette nom + taille (« NOVA DEVOURER 28 STUDS
  TALL · 61 LONG ») : loup-dragon cosmique à facettes bleu/violet, néons cyan, souffle de cristal ; serpent marin vert
  d'eau enroulé sur socle à spirale avec colonnes dorées ; mammouth « horloger » brun/or à anneaux d'engrenages.
  Leçon : socles thématiques par créature, souffle élémentaire en Beam/Particle, fiche nom + taille.

## Règles d'originalité
On reprend des PRINCIPES (facettes, néons, mise en scène, rythme de révélation), jamais une créature, un nom, une
cage ou une composition précise. Nos créatures : dragons uniquement, noms et silhouettes propres, révélation propre
(pas de cage à cadenas : notre œuf vient d'un nid volé → incubateur à runes).
