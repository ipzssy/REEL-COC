# REPRISE_LOCALE.md — travailler avec Roblox Studio et Blender du PC

## Constat (vérifié le 2026-12-09)
La session cloud ne peut pas piloter le PC « micky » : ses 4 dossiers Remote Control (dont « claude roblox »)
sont listés mais **non servis aux sessions cloud**. Causes possibles, d'après l'outil : application Claude du PC à
mettre à jour (Windows : version qui sert les dossiers), ou exécution de commandes par les sessions cloud non autorisée.
Le projet ne dépend d'aucune machine : tout est dans Git (dépôt `ipzssy/REEL-COC`, branche
`claude/escape-dragon-roblox-game-xn099v`). Rien n'est à recommencer.

## Option A (recommandée) — Claude Code en local sur le PC
1. Installer Git et Claude Code sur le PC (Claude Desktop → onglet Code, ou `npm install -g @anthropic-ai/claude-code`).
2. Récupérer le projet :
   ```
   git clone https://github.com/ipzssy/REEL-COC.git
   cd REEL-COC
   git checkout claude/escape-dragon-roblox-game-xn099v
   cd "Escape With a Dragon"
   ```
3. Outils Roblox : installer Rokit (https://github.com/rojo-rbx/rokit), puis `rokit install` dans le dossier
   (installe rojo, lune, stylua, luau-lsp aux versions de `rokit.toml`). Lancer `tools/check.sh` (Git Bash) : « TOUT EST VERT ».
4. Roblox Studio :
   - Plugin Rojo : `rojo plugin install`, puis dans le dossier : `rojo serve` ; dans Studio, onglet Plugins → Rojo → Connect.
   - MCP officiel de Studio : Studio → Assistant → Settings → MCP Servers → activer « Enable Studio as MCP server »,
     puis « Quick connect » → Claude Code (indicateur vert = connecté). Claude peut alors lancer le jeu, lire la sortie,
     inspecter et modifier le place ouvert, et faire des captures.
5. Blender : `claude mcp add blender uvx mcp-for-blender`, puis `uvx mcp-for-blender install-addon`, activer l'addon
   dans Blender (Préférences → Add-ons) et cliquer « Connect » dans le panneau BlenderMCP. Prérequis : uv installé par
   son installateur officiel (pas par pip), Blender ≥ 3.0.
   Sans MCP, les scripts du dépôt marchent aussi : `blender -b -P blender/scripts/<script>.py`.
6. Démarrer Claude Code dans le dossier `Escape With a Dragon` : il lit CLAUDE.md, PROGRESS.md et reprend là.

## Option B — garder l'application mobile/web et piloter le PC
Sur le PC, dans le dossier du projet cloné (étape 2) : `claude remote-control`. La session apparaît dans
l'application Claude Code ; elle tourne sur le PC, donc avec Studio et Blender. Alternative : mettre à jour
l'application Claude du PC et autoriser les sessions cloud à exécuter des commandes dans Paramètres → Claude Code →
Remote Control, puis demander à la session cloud de réessayer (succès non garanti).

## Ce qui reste fait dans le cloud en attendant
Modélisation/rig/animation Blender par script (module bpy), code Luau vérifié contre les types Roblox, tests Lune,
aperçus Blender du monde (`tools/preview/apercu.sh`). Tout test « en jeu » exige Studio (options A ou B).

Sources : https://create.roblox.com/docs/studio/mcp · https://github.com/Roblox/studio-rust-mcp-server ·
https://github.com/ahujasid/blender-mcp
