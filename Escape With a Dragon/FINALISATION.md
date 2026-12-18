# Phase de finalisation (ouverte le 2026-12-18)

Règle : terminer l'existant, aucune nouvelle fonctionnalité, livraisons groupées. Biomes inchangés, rien de publié.
Rapport de chaque livraison : terminé · reste · blocages · captures · commit.

## Inventaire des fonctionnalités prévues non terminées (par priorité)
| # | Fonctionnalité prévue | Source | État |
|---|---|---|---|
| 1 | Cinématique de Renaissance (9,5 s / 3 s, passable) | PREPARATION/REBIRTH_VORTEX §3 | **FAITE** : vraie Renaissance testée (conditions, remise à 0, sauvegarde + reconnexion, pas de rejeu) ; titre contourné ; caméra toujours rendue libre |
| 2 | Panneaux physiques d'amélioration (améliorations existantes) | PREPARATION/ECLOSIONS_PANNEAUX §2 | **FAITS** : achat + niveaux testés ; arbre déplacé (-31,-34)→(-30,-21) : 7/7 accès libres |
| 3 | Éclosions plus spectaculaires (plans, raretés, version express) | PREPARATION/ECLOSIONS_PANNEAUX §1 | **FAITES** (HatchReveal amélioré) : bandes cinéma, bannière de rareté, contre-jour, Échap/B, express ×2,2 en file ; testé en jeu sans image 3D |
| 4 | Stades de Renaissance : bonus d'identité, condition de biome | PREPARATION/REBIRTH_VORTEX §2 | bonus économiques existants conservés (consigne V1 accélérée) |
| 5 | Arène (duel 1 contre 1, rangs) | PREPARATION/ARENE, refonte phase 6 | **FAITE (1 joueur testé)** : Colisée, file, Reflet IA, entraînement, classé, abandon, sauvegarde ; 2 joueurs réels NON testés |
| 6 | Performances sur vrais appareils, 4 joueurs réels | refonte phase 8-9 | propriétaire (appareils) |
| 7 | Intégration sécurisée dans la place principale avant publication | finitions CQ phase 7 | à la fin, avec accord |

Mis de côté par le propriétaire : guidage visuel et améliorations futures ; activités complémentaires (événements,
boss, courses, saisons) prévues APRÈS validation du jeu principal (refonte phase 7).

## Mesures de performance (2026-12-18, place privée, Studio réduit, 1 joueur)
59 images/s, 7 722 instances (5 467 pièces), 44 émetteurs (~196 particules/s), 53 lumières (0 ombre), 61 GUI 3D,
34 beams, réseau reçu 18 Ko/s. Aucun problème mesuré : pas d'optimisation lancée. Vrais appareils : propriétaire.

Avec le Colisée (2026-12-18) : 59 images/s, 7 681 instances, 5 800 pièces, 34 émetteurs, 71 lumières.

## Arène : reste (imperfections, pas bloquant)
Duel à 2 vrais joueurs non testé (Studio multi-clients) ; aucune image 3D du Colisée (Studio réduit) ; classement global
vide dans Studio (API DataStore) ; reconnexion de 20 s non faite (défaite immédiate) ; une seule piste ; récompenses
honorifiques seulement ; sons et animations propres aux capacités absents. Seuils de rang PROVISOIRES.

## Point de reprise
Prochaine action exacte : contrôle qualité groupé (§13 de la consigne « Finalisation accélérée V1 ») avec images 3D
(accord du propriétaire pour afficher Studio), dont un duel à 2 joueurs (Test > Serveur local, 2 clients).
