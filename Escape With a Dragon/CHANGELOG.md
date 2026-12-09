# CHANGELOG.md

## 0.2.0-proto — 2026-12-09 — intégration des maquettes
- REFERENCES/maquettes (6 images) + ANALYSE_MAQUETTES.md ; protocole de validation dans CLAUDE.md.
- Interface refaite d'après les maquettes : palette violet/or, pilules, colonnes d'icônes, barre rapide, sac centré ;
  profils PC / Tablette / Téléphone / Console ; menus Mes dragons et Paramètres ; table des chances du Roll par rareté.
- Serveur : remote `SetSetting` (liste blanche : hideOthers, reducedEffects, uiScale).
- Monde : village (statue dorée, cerisiers, lanternes, bannières, îles flottantes), bases (clôture, dalles,
  coupe d'entonnoir, tornade à la couleur de la base, stand VENTE rayé, flèches).
- Outil `tools/preview/apercu.sh` : aperçu Blender du monde réel sans Studio.

## 0.1.0-proto — 2026-12-09
- Chaîne d'outils Roblox installée et vérifiée (Rojo, Lune, StyLua, luau-lsp + types Roblox, Blender bpy).
- Projet Rojo, 20 documents de mémoire, générateur de catalogues (93 dragons, 60 lézards, 15 œufs, 5 tailles, 8 mutations).
- Logique pure testée : économie, jour/nuit déterministe, incubation, hors ligne, tirages, limiteur (246 assertions).
- Serveur : sauvegarde à verrou de session, garde des remotes, monde prototype (village, 4 bases, 12 biomes linéaires),
  production d'orbes, récolte/sac/vente, lézards, améliorations, Roll, Rebirth, jour/nuit + barrière, œufs/gardiens/incubation, hors ligne.
- Client : HUD, 6 menus, animation locale des dragons/lézards/vortex, LOD.
- Blender : script de génération + 4 premiers FBX et aperçus.
