# CLAUDE.md — Escape With a Dragon (mémoire permanente)

Jeu Roblox 4 joueurs : dragons producteurs d'orbes, lézards transporteurs, vol d'œufs dans 12 biomes linéaires.
Cahier des charges intégral : GAME_DESIGN.md. Décisions validées/provisoires : DECISIONS.md.

## Avant chaque session
1. Lire PROGRESS.md (état réel), DECISIONS.md, puis le document du domaine touché.
2. Lancer `tools/check.sh` : doit afficher « TOUT EST VERT » avant toute modification.

## Règles non négociables
- Serveur autoritaire : le client n'envoie que des intentions (ids/indices). Jamais d'argent, rareté, résultat.
- Toute remote C->S passe par `Guard.on` (limite de fréquence + validation de types).
- Toute valeur d'équilibrage vit dans `GameConfig.luau` ou les JSON ; marquer PROVISOIRE ce qui n'est pas validé.
- Les catalogues JSON sont GÉNÉRÉS par `tools/generate_databases.py` : modifier le script, pas le JSON.
- Logique pure (sans API Roblox) dans `Shared/Logic/` + test Lune dans `tests/`.
- Ne jamais marquer une fonctionnalité « terminée » sans test réel. Runtime Studio non testé = « écrit, non testé en jeu ».
- Ne jamais publier le jeu sans validation explicite de l'utilisateur.
- Ne supprimer aucune fonctionnalité validée sans justification et accord.
- Créer des contenus originaux (références = mécaniques uniquement).

## Outils
- `tools/setup_toolchain.sh` (Linux) ou `rokit install` (Windows/Mac) : rojo, lune, stylua, luau-lsp.
- `tools/check.sh` : StyLua + luau-lsp (types de l'API Roblox réelle) + tests Lune + `rojo build`.
- Blender : `python blender/scripts/build_assets.py` (module bpy) ou `blender -b -P ...`.
- Synchronisation Studio : `rojo serve` + plugin Rojo dans Studio (voir ARCHITECTURE.md).

## Mettre à jour après chaque modification
PROGRESS.md, CHANGELOG.md, TESTS.md, et le document du domaine concerné.
