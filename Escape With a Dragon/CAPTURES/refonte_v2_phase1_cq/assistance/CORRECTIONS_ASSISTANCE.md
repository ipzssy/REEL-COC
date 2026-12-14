# Assistance : corrections du contrôle qualité phase 1 (§4)

| Demande | Correction | Où | Vérification |
|---|---|---|---|
| Grimoire complet, même les pages non découvertes | Toutes les pages sont affichées. Titre « Grimoire · vues/total découvertes » ; une page non vue porte « · à découvrir » en couleur sourde. | `UI/Ecrans/Reglages.luau` | Studio = dépôt ; affichage visuel **non capturé** (demande d'ouvrir l'écran Réglages). |
| Silence en vol sur une monture | `Context.mounted` : aucune indication quand le joueur est sur une monture. | `Logic/Assistance.luau`, `AssistanceService.luau` | Test Lune (`assistance.spec`). |
| Pas de répétition d'un conseil ignoré | Un conseil affiché 60 s sans être suivi se retire, puis revient après 2 min, puis 10 min, puis 30 min (par session). Un autre conseil faisable peut prendre sa place. | mêmes fichiers | Tests Lune (retour après le délai, délais croissants plafonnés). |
| Lisibilité sur petit écran | Sur téléphone, toute la bulle est agrandie pour que la consigne fasse au moins 12 px, sans dépasser la moitié de la largeur de l'écran. | `Assistance.bubbleScale`, `UI/Tutoriel.luau` | Tests Lune pour 568×320, 667×375, 740×360, 812×375, 896×414. **Aucun vrai téléphone testé.** |
| Textes naturels, courts, compréhensibles | 27 textes raccourcis, sans changer ce qu'ils disent. Ex. « Suis la flèche jusqu'à ta base. », « S'il t'attrape, l'œuf retourne au nid. Tu pourras réessayer. » | `UI/AideTextes.luau` | En jeu (profil neuf) : la bulle affiche le nouveau texte, 0 erreur dans la console. |

Valeurs nouvelles, toutes PROVISOIRES : `DisplaySeconds = 60`, `IgnoreDelays = {120, 600, 1800}`, `MinTextPx = 12`,
`MaxWidthShare = 0,5`.

## Refonte graphique médiévale (prévue en phase 2 — RIEN n'est commencé)
Plan seulement, à valider avant la phase 2 :
1. Maquettes d'abord (bulle, grimoire, boutons) : parchemin, bordure de cuir ou de fer forgé, lettrine, sceau de cire
   pour « Plus tard » ; contraste vérifié (texte foncé sur parchemin clair, au moins 4,5 : 1).
2. Le grimoire devient un vrai livre : pages découvertes illustrées, pages « à découvrir » en silhouette.
3. Même structure et mêmes textes qu'aujourd'hui : seule l'apparence change ; tailles minimales du téléphone conservées.
4. Images créées pour le projet (aucune reprise d'un autre jeu), intégrées seulement après votre accord sur les maquettes.
