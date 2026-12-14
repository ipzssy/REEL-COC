# Phase 1 — Vidéos de preuve (Roblox Studio, place privée, 2026-12-14, 13 h 27-13 h 33)

Studio au premier plan avec l'accord de l'utilisateur. Profil neuf `ESSAI_p1_video_<id>` (aucune amélioration).
Outil de capture de Studio : 30 s au plus par clip. Compressées en 1280 px (H.264, sans son) pour le dépôt.

| Fichier | Ce qu'on voit | Mesures relevées pendant le clip |
|---|---|---|
| `01_premiere_connexion.mp4` (22 s) | Première connexion : rien d'imposé, bulle « Conseil · Bienvenue ! » en haut, invites actives ; le joueur rejoint sa base | — |
| `02_conseils_valides_seuls.mp4` (30 s) | Dragons posés : « Bien joué : … », le conseil suivant s'affiche seul ; à la tombée de la nuit, le conseil « zone sauvage » est remplacé par « Aide-le ! » (rien de dangereux proposé la nuit) | — |
| `03_reglages_aide.mp4` (30 s) | Réglages → Aide : Complète / Discrète / Aucune, chemin lumineux activé, grimoire qui défile | — |
| `04_biome10_regle_actuelle.mp4` (30 s) | **Ancienne règle** : vol au biome 10 par la vraie invite, course vers le village | vitesse avec l'œuf 17,1 ; distance au gardien (s : studs) 0:149 4:70 8:40 12:43 16:47 20:50 → il ne rattrape plus |
| `05_biome10_regle_porte.mp4` (20 s) | **Règle « porte ×1,2 »** (essai Studio, `workspace.RegleGardien`) : même vol, même nid | vitesse 18 ; 0:149 2:104 4:69 6:49 8:39 10:31 → **rattrapé à 11 s** |
| `06_biome2_vol_reussi_porte.mp4` (30 s) | Règle « porte » : vol au biome 2 **réussi** par le joueur neuf ; **aucune bulle pendant le vol** ; œuf sécurisé au village | vitesse 18 ; 0:147 3:104 6:101 9:107 12:115 15:123 18:131 |

Remarques honnêtes :
- Clip 04 : après la fin du clip, mon script de course s'est arrêté quelques secondes et le personnage immobile a été
  rattrapé. Ce n'est pas un effet de la règle ; la course complète (échappé en 135 s) est mesurée dans
  `poursuite/REPRODUCTION_POURSUITE.md` (essai 4 filmé + course du voleur de test).
- Les courses sont pilotées par script (`Humanoid:MoveTo`), pas par un joueur humain ; le vol passe par la vraie invite.
- « Progression naturelle » sur plusieurs heures : impossible à filmer en clips de 30 s ; elle est simulée
  (`simulations/`), pas filmée.
