# Direction artistique v2 — exigences prioritaires (utilisateur, 2026-12-09)

Priorité : cahier des charges (mécaniques inchangées) > ce document > maquettes v1 (`maquettes/`, toujours valables
pour la disposition du HUD, du village et des bases). Style : cartoon coloré, identité propre, aucun plagiat.

## 1. Niveau de qualité des dragons
Silhouettes originales et reconnaissables · écailles complexes · plaques d'armure naturelles · ailes détaillées et
articulées · cornes travaillées · yeux expressifs · griffes et queues détaillées · matériaux riches (PBR) · détails
lumineux intégrés au corps · animations fluides · effets élémentaires personnalisés · particules et auras cohérentes.
Les dragons v1 (Brindeflamme, assemblage procédural de primitives) sont jugés TROP SIMPLES.

## 2. Familles anatomiques (pas de simples recolorations sur 93 espèces)
Classiques quadrupèdes · Wyvernes · Serpentins célestes · Cristallins · Cosmiques · Blindés · Spectraux ·
Élémentaires · Primordiaux (silhouettes uniques). Chaque famille : anatomie, matériaux, animations et effets propres.
Ordre : 3 modèles de référence d'abord — (1) commun de départ, (2) légendaire élémentaire, (3) cosmique ou
primordial d'exception — puis validation utilisateur AVANT tout le catalogue.

## 3. Révélation / éclosion (référence : vidéo n°2)
Œuf qui apparaît sur un socle magique → placement caméra → rotation / mouvement de l'œuf → runes qui s'activent →
accumulation d'énergie → fissures lumineuses → ouverture de la coquille → explosion de particules → apparition du
dragon → animation de présentation → affichage nom, rareté, taille, mutation, statistiques.
Effets distinctifs selon la rareté · bouton « Passer » · version optimisée mobile.

## 4. Décors à relever
Entonnoir, vortex, socles des dragons, incubateurs, stations Roll, laboratoire de mutations, panneau d'améliorations,
bâtiments, 12 biomes, 4 bases, classements centraux. S'inspirer des socles, anneaux magiques, colonnes, cristaux et
structures fantastiques des vidéos.

## 5. Effets spéciaux (dans Roblox Studio, réellement)
ParticleEmitter, Beam, Trail, textures originales, matériaux lumineux, animations, lumières, auras élémentaires.
Interdit : sphères lumineuses posées ou anneaux superposés. Exigé : mouvement, volume, variations d'intensité, personnalité.

## 6. Optimisation
LOD, effets simplifiés à distance, profils graphiques Téléphone / Tablette / PC / Console ; performances MESURÉES dans Studio.

## 7. Livrables de validation
3 dragons (vues multiples + animations) · éclosion complète · aperçu dans une vraie base · résultats de tests Studio ·
performances avec plusieurs créatures. Un rendu Blender n'est PAS une preuve de fonctionnement dans Roblox.

## Méthode de production (analyse 2026-12-09)
- Constat : la modélisation par script (squelette de « skin » + primitives, `blender/scripts/*_final.py`) plafonne
  sous ce niveau : pas de sculpture des écailles et plaques, topologie non dirigée, textures procédurales génériques.
- Voie retenue (à confirmer par l'utilisateur, coût et licence à sa charge) : génération IA de maillages texturés
  (Meshy via Composio, disponible dans la session ; alternatives Tripo, Rodin, Hunyuan3D) à partir de planches de concept
  originales, puis Blender scripté pour : nettoyage, retopologie / décimation au budget Roblox, découpe en pièces,
  carte d'émission des détails lumineux, rig de famille réutilisable, animations, export FBX.
- Effets : textures de particules originales générées (Blender / IA image) + ParticleEmitter/Beam/Trail réglés en Studio.
- Vérification en jeu : uniquement sur le PC de l'utilisateur (Studio + MCP), voir `REPRISE_LOCALE.md`.

## Analyse des vidéos
À faire dès réception des fichiers (voir `videos_v2/LIRE.md`).
