# Refaire une séance filmée dans Studio

But : voir le vrai jeu (décor 3D, lumières, animations) en un seul affichage de Studio, sans son, dans un fichier local.
Fenêtre réduite, la 3D est noire : **l'accord du propriétaire est obligatoire avant chaque affichage**.

1. Studio réduit : profil d'essai neuf, simulation arrêtée, `Regie`, `RegieServeur` et `Parcours` copiés dans
   `ServerStorage.EssaisMCP`. Une répétition complète fenêtre réduite avant de demander l'accord.
2. Studio affiché : `filmer.sh <fenêtre> <nom> <secondes>`, puis démarrer la partie.
3. Serveur : `require(game.ServerStorage.EssaisMCP.RegieServeur)(_G)`. Client : `require(game.ReplicatedStorage:WaitForChild("Regie"))(_G)`,
   puis la même chose avec `Parcours`.
4. Actes du parcours complet (218 vues, 13 min 30 le 24 décembre à 18 h 41) : `ACTE1` (début du jeu), `JOUR1`, `ROLLVU`, `NUIT`,
   `JOUR2`, `GALERIE` (toutes les créatures), `MESURES`, `VOLVU`, `FUSIONVUE`, `REBIRTH`, `DUELVU`.
   `_G.JUSQUA("JOUR 1 FINI", 200)` attend la fin d'un acte. Les listes de vues sont dans `_G.P`.
   Revue courte des lots 25 et 26, cinq à six minutes, répétée fenêtre réduite : `REVUE1` (jour, 2 min 30, 83 vues, à lancer avant 130 s du
   cycle), `REVUE2` (nuit), `REVUE3` (Rebirth), puis, film arrêté, `ECLOSIONMESURE`.
5. Studio réduit aussitôt après. `extraire.py <film> <dossier>` lit la bande de repérage en bas à gauche et garde une image par
   vue ; `planche.py <dossier> <sortie> <colonnes> <largeur>` en fait une planche.

Règles apprises
- Décor fantôme sur une image de visite : le jeu efface ce qui se trouve entre la caméra et `Camera.Focus`. `_G.CAM` garde donc
  ce point juste devant la caméra (depuis le lot 25). Un joueur ne voit jamais ces fantômes.
- `_G.DERRIERE_CAMERA = true` sort le personnage de l'image.
- Rebirth et duel : à pied, sinon le jeu les remet à plus tard. `ROLLVU` : jamais juste après un duel.
- Une carte de résultat se ferme avec retour arrière, mais pendant l'animation cette touche passe la scène.
- Une éclosion ouvre tous les œufs prêts : en poser un neuf avant chaque essai.
- Jamais de film ni de capture pendant une mesure d'images par seconde.
- La nuit dure de 300 à 360 s dans un cycle de 360 s (`os.time() % 360`) : prévoir l'ordre des actes.
- Le pseudo du joueur se lit sur les classements, le Colisée et la barre de titre : tout masquer avant de publier une image.
