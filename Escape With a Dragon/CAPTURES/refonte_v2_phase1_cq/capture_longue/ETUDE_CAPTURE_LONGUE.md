# Étude : capture vidéo longue d'une vraie session de début de jeu (CQ phase 1, §7)

**Statut : étude seulement. Rien n'a été filmé ni lancé. Il faut ton autorisation avant tout essai.**

## Ce qu'il faut obtenir
Une vraie session de début de jeu de 15 à 30 minutes : profil neuf, aucune commande d'administration, aucune ressource
ajoutée, et des déplacements manuels si possible.

## Limite de la méthode actuelle
Jusqu'ici, la capture vidéo de l'outil Studio renvoyait des clips courts, de quelques secondes chacun. Les 6 vidéos de la
phase 1 sont donc des extraits, pas une session continue.

## Outils déjà présents sur le PC (vérifiés, rien n'a été installé)
| Outil | Version | Intérêt | Limite |
|---|---|---|---|
| **ffmpeg, filtre `gfxcapture`** | 9.0.2 | Filme **une seule fenêtre** (Roblox Studio), même cachée derrière d'autres, **sans la mettre au premier plan** ni la déplacer. Pas de cadre jaune (`display_border=0`), pas de curseur (`capture_cursor=0`). Durée illimitée, fichier local. | La fenêtre ne doit pas être réduite. Il faut vérifier par un court essai que Studio continue d'afficher l'image quand il est caché. |
| ffmpeg `ddagrab` / `gdigrab` | 9.0.2 | Filme l'écran entier ou une zone. | Filme aussi tes autres fenêtres : **à éviter** (vie privée, Netflix, Discord…). |
| OBS Studio | installé | Capture de fenêtre (même technique) avec une interface. | Il faudrait ouvrir OBS et toucher à sa configuration : c'est une autre application, à éviter. |

## Méthode proposée (à ton accord)
1. **Essai de 10 secondes** : capture de la fenêtre Studio seule, en arrière-plan, sans toucher à rien d'autre :
   `ffmpeg -f lavfi -i "gfxcapture=window_exe=RobloxStudioBeta.exe:capture_cursor=0:display_border=0:max_framerate=30" -t 10 -c:v libx264 -crf 20 essai.mp4`
   Je regarde ensuite le résultat. S'il est noir ou figé quand Studio est caché, j'arrête et je te le dis.
2. **Session réelle** : un profil neuf de test (`ProfilVierge`, jamais ta sauvegarde), le jeu lancé en Play, aucune commande
   `StudioTest`, aucun argent ajouté.
3. **Déplacements manuels** :
   - **Option A**, la plus authentique : c'est toi qui joues pendant que la capture tourne. Je ne touche ni à la souris ni
     au clavier.
   - **Option B** : je pilote le personnage avec l'outil de navigation de Studio (`character_navigation`, déplacements
     réels du Humanoid). Les clics dans l'interface du jeu passent par l'outil de souris de Studio. Ces outils agissent
     **dans Studio**, mais certains demandent que la fenêtre soit active : il faudrait ton accord pour mettre Studio au
     premier plan pendant la séance.
4. Fichier enregistré dans `CAPTURES/` (local), puis envoyé ici. **Rien n'est publié.**

## Points encore incertains (à vérifier par l'essai)
- L'image de Studio caché derrière d'autres fenêtres : rendu continu ou ralenti ?
- La charge de l'ordinateur (encodage x264 à 30 images/s) : à mesurer pendant l'essai.
- Le son du jeu : `gfxcapture` ne capture pas le son. Il faudrait une capture audio de l'application, non étudiée ici.

## Essai du 2026-12-14, 15 h 50 (avec votre accord)
- Studio mis au premier plan, profil neuf `cq_capture_longue`, Play lancé. Aucune commande de test, aucune ressource ajoutée.
- ffmpeg trouve bien la fenêtre de Studio (1920 × 1032), mais **ne reçoit aucune image** en 20 s.
- Cause trouvée : la session Windows était **verrouillée** (écran de verrouillage actif ; l'image de l'écran était figée à
  14 h 48 alors qu'il était 15 h 53). Windows ne fournit alors plus l'image des fenêtres.
- Correction de la commande pour la prochaine fois : ajouter `-vf "hwdownload,format=bgra"` (le filtre fournit des images
  au format de la carte graphique).
- Play arrêté, profil de test retiré, fichiers vides supprimés. **Capture longue toujours à faire, session déverrouillée.**

## Second essai, 2026-12-14 vers 16 h (vous étiez absent du PC, accord donné)
- ffmpeg : de nouveau aucune image en 25 s.
- Enregistrement interne de Studio (`video_capture`) : délai dépassé, aucun fichier. Dans le jeu, la fenêtre de rendu
  mesurait **1 × 1 pixel** : Studio ne dessine plus rien quand la session Windows est verrouillée ou inactive.
- Conclusion : **aucune capture vidéo n'est possible pendant votre absence.** Il faut une session ouverte et l'écran
  allumé. Play arrêté, profil de test `cq_capture_longue2` retiré, aucun fichier gardé.
