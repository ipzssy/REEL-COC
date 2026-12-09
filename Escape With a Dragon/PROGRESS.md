# PROGRESS.md — avancement réel (2026-12-09)

Légende : ✅ fait et testé · 🟡 écrit + vérifié statiquement, non testé en jeu · ⬜ non commencé

| Phase | Contenu | État |
|---|---|---|
| 1 | Environnement | ✅ Rojo 7.6.1, Lune 0.10.4, StyLua 2.1, luau-lsp 1.53 + types Roblox, Blender 5.3.1 (bpy) — dans la session cloud. ❌ Roblox Studio et Blender du PC : non joignables (voir « Blocages ») |
| 2 | Documentation + architecture | ✅ 20 fichiers mémoire, catalogues générés et validés |
| 3 | Base complète prototype | 🟡 4 bases, 21 perchoirs, vortex, entonnoir, collecte, vente, incubateurs, Roll, panneau |
| 4 | Dragon / orbe / sac / lézard / vente | 🟡 boucle complète écrite |
| 5 | Biome, œuf, gardien, retour, incubation | 🟡 12 biomes linéaires, 36 nids, 12 gardiens, incubation nuit ×2 |
| 6 | Progression, améliorations, Rebirth | 🟡 8 améliorations, Rebirth avec aperçu ; ⬜ améliorations individuelles des dragons, montures, selles |
| 7 | Catalogue, Roll, mutations, fusions | 🟡 données + Roll + mutations naturelles ; ⬜ fusion, fioles |
| 8 | Interfaces, tutoriel | 🟡 HUD + 6 menus ; ⬜ tutoriel guidé, paramètres, inventaire |
| 9 | 12 biomes et 4 bases définitifs | ⬜ (géométrie prototype seulement) |
| 10 | Classements, récompenses, passe, boutique | ⬜ (panneaux physiques posés, XP comptée) |
| 11 | Sons, animations, effets | ⬜ (animations procédurales seulement) |
| 12 | Sauvegarde, sécurité, hors ligne | 🟡 verrou de session, reçus idempotents (fonctions), hors ligne testé en logique |
| 13-15 | Optimisation, tests, version finale | ⬜ |

Assets Blender : 4 bases procédurales (dragon quadrupède 9 000 tris, œuf, entonnoir, orbe) — qualité non finale.

## Blocages
1. Roblox Studio : la session tourne dans un conteneur Linux cloud. Le dossier « claude roblox » du PC « micky » est
   listé mais non servi aux sessions cloud (application Claude à mettre à jour ou exécution de commandes non autorisée).
2. Références visuelles : aucune vidéo, capture ni maquette transmise → dossier REFERENCES vide.
3. Upload des maillages et publication : nécessitent le compte Roblox de l'utilisateur.

## Prochaine étape
Test Studio (TESTS.md, plan en 8 points), puis corrections, puis phase 6 (améliorations individuelles, montures/selles, fusion).
