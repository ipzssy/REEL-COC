# Corrections prioritaires — captures et vidéos RÉELLES (2026-12-17)

Place privée v242, Studio mis au premier plan avec l'accord du propriétaire, profil d'essai `phase2integ`
(posé avant le lancement, retiré ensuite), jour imposé pendant la séance (`AdminCycle`, remis à nil).
Commandes envoyées par de vraies touches du clavier (E, F, Espace, W/A/S, Maj, C) via l'outil d'entrée de Studio.

## Zone des bases (APRÈS)
- `apres_bases_vue_haute.jpg` : les 4 bases rapprochées autour de la place, porte de la zone sauvage au premier plan.
- `apres_bases_dessus.jpg` : vue du dessus (le haut de l'image = zone sauvage).
- `apres_bases_nuit.jpg` : même vue, de nuit.
- AVANT : **aucune capture réelle n'existe** de l'ancienne disposition (les captures précédentes montrent les biomes,
  pas le village). Seul le plan calculé est disponible : `../2026-12-16_corrections_village/plan_avant.png`.
  Une vraie capture « avant » demanderait de remettre temporairement l'ancien `Layout` dans Studio.

## Entraînement de Force
- `station_force.jpg` : station devant la base 1 (estrade, râtelier, monolithe, panneau « Force Gratuit »).
- `station_force_seance.jpg` + `force_seance.mp4` : séance réelle, touche E, personnage qui soulève, barre 15 / 144,
  panneau (niveau 12 → 13, boutons Soulever / Arrêter). Caméra fixée de côté pour la prise.

## Vol en monture (NuéeBlanche, selle Voltige)
- `vol_monture.mp4` : F décoller, Espace monter, W avancer, Maj élan, A virer, C descendre, F atterrir. Caméra du jeu.

## Œufs et poursuite aérienne
- `vol_oeuf_nid_proche.mp4` : œuf volé au nid (touche E maintenue, sur la monture), décollage, retour en vol au
  village, message « Bravo ». Nid proche de la porte : la gardienne n'a pas le temps de partir.
- `vol_oeuf_fuite_gardienne.mp4` : nid le plus éloigné du biome 1, caméra du jeu tournée vers l'arrière ; bannière
  « Gardienne de la Prairie — Ronce-Pétale » ; le joueur s'échappe. Relevé serveur : gardienne EN VOL (y 54).
- `poursuite_gardienne_vue_cote.mp4` : même scène filmée par une caméra de spectateur posée par script (pas la
  caméra du jeu). La gardienne court puis s'élève (relevé serveur : y 42, état « vol ») ; elle reste petite à l'image.
- Non filmé : une capture EN L'AIR par la gardienne (les trois fuites ont réussi). La capture en vol a été vérifiée
  le 2026-12-17 par le journal du serveur seulement (voleur de test, TESTS.md).

## Défauts et limites relevés pendant la séance
- La station de Force est simple (formes de base) : à enrichir si le propriétaire le souhaite.
- Les étiquettes de bonus des compagnons (« Force +9,5 % ») flottent au-dessus de la station pendant la séance.
- La caméra libre suit bien la monture en vol ; aucune bascule de l'horizon constatée avec la caméra du jeu.
  Un premier essai montrait une caméra bloquée : c'était un reste de MON réglage de caméra (séance de Force),
  pas un défaut du jeu ; refait dans une partie propre.
- Console : seule erreur, `rbxassetid://203785492` (« Asset type does not match »), origine toujours inconnue.
- Non vérifiés : téléphone, tablette, manette réels ; son (non écouté).
