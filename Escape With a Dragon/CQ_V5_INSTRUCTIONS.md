# CQ_V5_INSTRUCTIONS.md — contrôle qualité V5 de la phase 9 (reçu le 2026-12-13)

Instructions de l'utilisateur, enregistrées pour la suite de la phase 9. Elles priment sur les documents plus anciens.
Phase 10 interdite avant la validation définitive de la phase 9.

## Décisions
1. **Gardiens** : design des 12 validé provisoirement (G6 et G8 V5.2 compris). Modèles, 8 animations et bruitages
   conservés ; vérifier que les sons sont approuvés et jouent dans Roblox. Un gardien physique par biome, 36 nids
   (3 par biome). Aucun renommage sans accord.
2. **Taille** : base de test ×1,3 (biome 1) → ×1,9 (biome 12), uniforme sur tout le corps. Zone de capture inchangée.
   À vérifier : pieds au sol, collisions avec le décor, ailes en poursuite, cohérence de la capture, passage entre
   biomes, ni flottement ni glissement, lisibilité sur téléphone. Les derniers gardiens doivent paraître plus imposants.
3. **Équilibrage F4 (expérimental)** : gardiens +1,5 par biome ; ralentissements de référence 0/4/8/13/18 % selon la
   taille de l'œuf ; la force réduit ce ralentissement sans descendre sous 50 % de sa valeur. Anciens paramètres
   conservés pour revenir en arrière. Tests : 12 biomes, 36 nids, 5 tailles ; force et vitesse séparément ; profils
   débutant, occasionnel, intermédiaire, avancé, avec monture, avec explorateurs, avec entraînement, avec tous les bonus
   gratuits ; coûts et temps de progression. Aucun biome ni type d'œuf ne doit exiger des Robux. Les simulations ne
   valent pas validation : essais réels nécessaires.

## Lots à poursuivre (ordre de PLAN_DEVELOPPEMENT.md)
4. **Carte complète, priorité haute** : retrouver dans Studio la qualité des maquettes V2 — 12 biomes, 11 transitions,
   structures emblématiques, falaises travaillées, cascades animées, végétation variée, vrais cristaux, chemins
   texturés, repaires par gardien, nids par élément, particules, éclairage par biome. Biome 12 : vraie dimension
   primordiale. Identité propre à chaque biome. Ne jamais bloquer les trajectoires des joueurs et des gardiens.
5. **Village et 4 bases** : fontaine au dragon doré, classements de performance, bâtiments médiévaux fantastiques,
   entrée monumentale, cascades, îles flottantes, zones événementielles ; 4 bases de 21 emplacements, sans régression.
6. **Rebirth et vortex** : 12 stades ; même stade = exactement le même vortex ; jamais vendu. Le stade change
   progressivement couleurs, matériaux, bordures, arches, runes, cristaux, lumières et vortex. 21 producteurs maximum.
7. **Entraînement** (SPEED_SYSTEM.md) : pas de tapis de course ; dragon qui vole sur place ; jauge d'expérience visible,
   montée, décollage, battements d'ailes, vent, descente, niveaux, progression sauvegardée, bonus équilibré, arrêt et
   reprise. Complément facultatif, sans obliger à rester connecté.
8. **Lézards** : récolteurs (base) et explorateurs (zones sauvages, bonus de vitesse). Les explorateurs courent
   derrière le joueur, suivent ses changements de direction, adaptent leur animation, ne bloquent jamais, ne traversent
   pas le décor de façon visible, bonus selon espèce et niveau, améliorables en pièces, rôle modifiable, cumul plafonné.
   Interfaces et HUD conformes aux maquettes validées.
9. **Optimisation** : 29 FPS avec 4 bases pleines = insuffisant. Travailler LOD, faisceaux des vortex, particules,
   lumières, animations distantes, chargement progressif des biomes, objets hors champ, mémoire, serveur, réseau.
   Mesures avant/après dans les mêmes conditions. Objectifs : 60 FPS stables sur PC, 30 FPS stables sur téléphone
   modeste, pas de chute forte pendant éclosions, événements et poursuites. Cas : 4 bases pleines, 84 dragons,
   récolteurs, explorateurs, 4 joueurs, gardiens actifs. Jamais d'estimation présentée comme mesure.
10. **Ultimate Admin** : tous les modules des maquettes, aucune commande décorative. Vérifier permissions serveur,
    distributions, sauvegardes, restauration, apparitions (dragons, œufs, lézards, gardiens), événements, saisons,
    raccourcis, mode tournage, historiques, confirmations, anti-duplication, exclusion des ressources de test des
    classements. Jeu principal et place privée séparés.
11. **Chute Céleste** : étoile, traînée, descente, impact, onde, œuf, rareté affichée, récupération (possible plus
    tard, sans rester connecté) ; déclenchement depuis l'Admin testé.
12. **Noël** : village décoré, sapins, neige, guirlandes, cadeaux, éclairage festif, dragons et œufs d'événement,
    gardien d'événement, Chute Céleste de Noël, décor adapté aux 12 biomes ; chemins, collisions et mécaniques
    identiques ; système de saisons réutilisable.

## Règles de travail
- Travaux techniques autorisés sans prendre le contrôle de l'écran.
- Jamais : souris ou clavier sans autorisation ; Netflix, Discord, navigateurs ou autres applications ; Studio mis au
  premier plan sans accord ; dépense ; publication ; sauvegarde personnelle.
- Conserver les anciennes versions ; enregistrer et synchroniser GitHub régulièrement ; tout documenter.
- Fin de chaque lot : preuves réelles dans Roblox (captures Studio, vidéos, mesures, tests, défauts restants), pas
  seulement des rendus Blender ou des affirmations.
