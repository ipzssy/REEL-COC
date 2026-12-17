# POUR_CHATGPT — comment consulter les maquettes, icônes et sons depuis GitHub

Le dépôt est **public** : ChatGPT peut ouvrir les liens sans compte. Branche de travail :
`claude/escape-dragon-roblox-game-xn099v`.

## Point d'entrée (lien à donner à ChatGPT)
https://github.com/ipzssy/REEL-COC/blob/claude/escape-dragon-roblox-game-xn099v/Escape%20With%20a%20Dragon/POUR_CHATGPT/RESSOURCES_INDEX.md

## Ce qu'il y trouve
| Besoin | Où | Comment le lire |
|---|---|---|
| Voir une famille d'images d'un coup | `planches/*.jpg` (icônes, portraits, maquettes, captures récentes) | lien **brut** (`raw.githubusercontent.com`) : s'affiche comme une image |
| Voir une image précise | lien « brut » de chaque ligne de l'index | idem |
| Lire la source d'une icône ou d'un bouton | fichiers `.svg` / `.html` (texte) | lien « page » ou « brut » |
| Juger un son original déjà dans le dépôt | tableau des sons : durée, LUFS, crête + image forme d'onde et spectrogramme (`sons/*.png`) | image brute ; chiffres dans `mesures_sons.json` |
| Juger la sélection SFXMint | `../SONS/SELECTION_V1.md` + `../SONS/selection_v1.json` (événement, sons candidats, écartés, lacunes) | les pages `sfxmint.com/sounds/<nom>` donnent titre, description et licence |
| Règles de cohérence sonore | `../SONS/CHARTE_SONORE.md` | texte |
| Comparatif des outils de design | `../OUTILS_DESIGN_ALTERNATIVES.md` | texte |
| Plugins Roblox, MCP, mesures de performance | `../PLUGINS_ROBLOX.md` | texte |

## Limites (à connaître)
- ChatGPT ne peut **pas écouter** un son à partir d'un lien GitHub. Pour une vraie écoute, le propriétaire télécharge
  le fichier (ou l'écoute sur la page SFXMint) et le dépose dans ChatGPT, qui peut alors l'analyser.
- Les liens « bruts » suivent la branche : une ressource modifiée se voit dès le commit poussé. Pour figer une version,
  remplacer le nom de la branche par l'empreinte du commit dans le lien.
- Les fichiers sous licence non redistribuable (Sonniss, Pixabay…) ne sont jamais dans le dépôt : seul leur manifeste y est.

## Mise à jour (Claude, après chaque lot visuel ou sonore)
`python tools/index_ressources.py` (depuis « Escape With a Dragon »), puis commit et push. Le script ne fait que lire
les ressources : il régénère l'index, les planches et les fiches sonores.
