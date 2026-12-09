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

## NON testé (aucun accès à Roblox Studio depuis la session cloud)
Exécution réelle des services, physique, ProximityPrompts, interface, réplication, DataStore, multijoueur,
performances mobile/console. Statut de ces fonctionnalités : « écrit, vérifié statiquement, non testé en jeu ».

## Plan de test Studio (à exécuter par l'utilisateur ou une session reliée au PC)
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
10. Paramètres : « Masquer les dragons des autres joueurs » et la taille d'interface persistent après reconnexion.
