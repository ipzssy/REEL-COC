# TESTS.md

## Automatisés — `tools/check.sh` (2026-12-09, session cloud Linux)
| Étape | Résultat |
|---|---|
| StyLua (format) | OK |
| luau-lsp analyze, mode strict, définitions API Roblox (luau-lsp 1.53.0) | OK, 0 erreur sur 32 fichiers Luau |
| Lune : economy, daynight, incubation, offline, roll, ratelimit, data | 246 assertions OK |
| `rojo build` → EscapeWithADragon.rbxlx | OK |

Ce que couvrent les tests Lune : formules d'économie, prix, bonus d'amis, formatage ; cycle jour/nuit et
chevauchements de nuit ; incubation (interpolation, nuit, horloge reculée) ; hors ligne (nuit ×2, plafond,
sans lézard, horloge reculée) ; tirages pondérés + fréquence empirique ; limiteur ; cohérence des catalogues (93/60/12/8, répartition, œufs sans dragon).

## Aperçu visuel hors Studio — `tools/preview/apercu.sh`
Exécute le vrai `WorldBuilder.build()` dans Lune (1 361 pièces), rendu Blender → `REFERENCES/apercus/`.
A détecté et fait corriger : entonnoir plat (→ coupe), vortex sans lien avec l'entonnoir (→ tornade continue),
classements masquant la place (→ déplacés sur les côtés).

## Contrôle qualité du 2026-12-09 — ce qui a été réellement vérifié
- `tools/check.sh` : TOUT EST VERT (295 assertions, dont `vortex` : 12 stades, chaque Rebirth change nom + couleur,
  effets croissants, échelle bornée).
- Rendus Blender réels (Cycles) inspectés image par image : dragon (7 vues, 3 animations), lézard (5 vues, 3 animations),
  vortex (stades 0/3/7/11), base complète (vue 3/4, face, vue joueur), 16 icônes. Défauts trouvés et corrigés pendant la
  session : origine des modèles du kit (enterrés), dalles surexposées, vortex « spaghetti » puis rose, icônes Freestyle.
- **Non vérifié** : tout ce qui suit dans Roblox Studio. Aucun écran de Studio n'a été affiché ; rien n'est « validé
  visuellement » en jeu.

## Studio — session locale sur le PC de l'utilisateur, 2026-12-09 (commit b795559, Play Solo)
- A ✅ « serveur prêt », aucune erreur rouge ; DataStore en mémoire (normal hors API). 3 avertissements
  « rbxassetid://203785492 type d'asset incorrect » : id absent de src/ (origine à identifier, non bloquant).
- B ✅ `eclosion_test.luau` : 4 cinématiques (Commun, Rare, Légendaire, Cosmique) enchaînées SANS erreur ; éclats,
  croissance du dragon, rayons dorés (Légendaire), flash + teinte (Cosmique), fiche complète, Passer/Continuer ;
  après fermeture : caméra Custom/Humanoid/FOV 70, aucun résidu (GUI, workspace, ColorCorrection) ; fond sombre OK.
- Défauts relevés puis corrigés dans le code (à re-vérifier en Studio) : HUD visible pendant la cinématique →
  masqué puis restauré ; fiche semi-transparente → opaque ; fiche cachant le bas du dragon → caméra recadrée ;
  scène trop sombre au palier Légendaire, runes peu visibles, œuf terne → 2 lumières de scène, runes en incrustations
  Neon (les glyphes Unicode ne s'affichaient pas), œuf plus clair ; flash Cosmique beige ~1 s → 0,3 s, plus léger.
- Non faits : C (parcours réel), D (téléphone), E (performances), F (plan en 14 points). Dragons encore en primitives
  (FBX non importés).

## NON testé (aucun accès à Roblox Studio depuis la session cloud)
Exécution réelle des services, physique, ProximityPrompts, interface, réplication, DataStore, multijoueur,
performances mobile/console. Statut de ces fonctionnalités : « écrit, vérifié statiquement, non testé en jeu ».

## Plan de test Studio (à exécuter par l'utilisateur ou une session reliée au PC)
0. v2 — Éclosion : Play, barre de commande vue serveur → `tools/studio/eclosion_test.luau` : 4 cinématiques à la suite
   (Commun, Rare, Légendaire, Cosmique). Vérifier : socle + runes + fissures + éclats + dragon + fiche ; bouton Passer
   (saute à la fiche, puis ferme) ; caméra rendue au joueur ; refaire en émulation Téléphone (plus court, moins de
   particules, pas de faisceaux) ; MicroProfiler : pas de pic > 33 ms pendant l'explosion.
0b. v2 — Performance : importer Braisillon/Orageante/Astreon (corps + _Neon), en poser 21 sur les perchoirs d'une base
   et 4 bases occupées : FPS PC et émulation téléphone, à noter ici.
1. Play Solo : sortie « [Escape With a Dragon] serveur prêt », aucune erreur rouge.
2. Le dragon de départ vole perchoir → vortex → entonnoir ; une orbe tombe dans la collecte toutes les ~9 s.
3. « Récolter » remplit le sac (x/15, orbes visibles dans le dos) ; marcher sur VENTE crédite l'argent.
4. Panneau → Améliorations : achat débite le bon montant.
5. Station Roll → ROLL → Acheter : un lézard transporte collecte → vente, l'argent monte seul.
6. SAUVAGE → voler un œuf → le gardien poursuit → retour au village → œuf en incubation (menu Œufs).
7. Test → 4 clients : 4 bases distinctes, bonus amis si amis.
8. Quitter/revenir après 5 min : récapitulatif hors ligne cohérent.
9. Interface : tester en émulation Téléphone (iPhone), Tablette (iPad) et Console (Xbox) dans Studio ;
   joystick et saut jamais recouverts, menus fermables, manette : B ferme le menu.
10. Vortex : coller `tools/studio/vortex_stades.luau` dans la barre de commande (Play, vue Serveur) — 13 paliers de 4 s :
    couleur, nom de stade, particules et éclairs changent à chaque valeur ; aucune gêne de caméra au sol.
11. Relief et éclairage : collines autour du village, crêtes dans chaque biome, aucune colline sur une parcelle,
    la place ou le chemin ; ombres et brume visibles ; FPS mobile (émulation) acceptable.
12. Chaîne d'orbe à filmer (journal écrit : `tools/studio/trace_chaine_orbe.luau`, 90 s) : dragon décolle → entre dans le vortex → ressort avec une orbe → la dépose dans l'entonnoir
    → orbe visible dans la collecte → lézard la ramasse → la porte à VENTE → l'argent augmente.
13. Récolte manuelle : orbes visibles dans le sac à dos du joueur, blocage à 15/15.
14. Paramètres : « Masquer les dragons des autres joueurs » et la taille d'interface persistent après reconnexion.
