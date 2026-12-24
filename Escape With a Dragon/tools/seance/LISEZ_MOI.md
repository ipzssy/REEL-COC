# Refaire une séance filmée dans Studio

But : voir le vrai jeu (décor 3D, lumières, animations) en un seul affichage de Studio, sans son, dans un fichier local.
Fenêtre réduite, la 3D est noire : **l'accord du propriétaire est obligatoire avant chaque affichage**.

1. Studio réduit : profil d'essai neuf, simulation arrêtée, `Regie` et `RegieServeur` copiés dans `ServerStorage.EssaisMCP`.
2. Studio affiché : `filmer.sh <fenêtre> <nom> <secondes>`, puis démarrer la partie.
3. Serveur : `require(game.ServerStorage.EssaisMCP.RegieServeur)(_G)`. Client : `require(game.ReplicatedStorage:WaitForChild("Regie"))(_G)`.
4. Actes : `ACTE1` (début du jeu), `ACTE2` (visite de jour), `ACTE2B` (bases pleines), `ACTE3` (nuit), `ACTE4` (mesures),
   `ACTE5` (éclosion, fusion), `ACTE6` (Roll, panneaux). `_G.JUSQUA("ACTE 2 FINI", 200)` attend la fin.
5. Studio réduit aussitôt après. `extraire.py <film> <dossier>` lit la bande de repérage en bas à gauche et garde une image par
   vue ; `planche.py <dossier> <sortie> <colonnes> <largeur>` en fait une planche.

Règles apprises
- `_G.DERRIERE_CAMERA = true` pour juger un décor : le jeu efface ce qui se trouve entre la caméra et le joueur.
- Jamais de film ni de capture pendant une mesure d'images par seconde.
- La nuit dure de 300 à 360 s dans un cycle de 360 s (`os.time() % 360`) : prévoir l'ordre des actes.
- Le pseudo du joueur se lit sur les classements, le Colisée et la barre de titre : tout masquer avant de publier une image.
