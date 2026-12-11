# SEASON_SYSTEM.md : thèmes saisonniers

> Statut (2026-12-11) : **conception, rien n'est intégré au jeu.** Décisions : DECISIONS.md « Validation de la phase 8 et extension majeure ». Plan : PLAN_DEVELOPPEMENT.md.

## Thèmes
Normal, Noël (développés en premier), puis Halloween, Pâques, Été, Printemps, Automne, Hiver, Cosmique, Anniversaire.

## Architecture prévue
- Un thème = un module de données : décors à poser (points d'ancrage nommés dans le monde), éclairage, ciel, météo, sons,
  variantes visuelles des stations, effets ; aucune règle de jeu.
- Points d'ancrage posés par le WorldBuilder ; un thème n'ajoute que des objets décoratifs sans collision (ou des
  collisions qui ne touchent ni chemins ni zones de jeu).
- Activation depuis l'Admin Panel, globale (MemoryStore) ; retour au thème Normal à tout moment.
- Réglage joueur : effets réduits pour les appareils modestes (neige, particules).

## Invariants (testés)
Progression, collisions essentielles, chemins, mécaniques et vortex de Rebirth inchangés (voir règle des vortex, DECISIONS.md).
