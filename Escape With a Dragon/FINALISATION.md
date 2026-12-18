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
| 5 | Arène (duel 1 contre 1, rangs) | PREPARATION/ARENE, refonte phase 6 | **FAITE** : Colisée, file, Reflet IA (marqué « IA »), entraînement, classé, abandon, sauvegarde ; **duel à 2 joueurs testé** (Studio, serveur local + 2 clients) : dégâts des deux côtés, déconnexion = victoire de l'autre (+16 points, +37 médailles, titre) |
| 6 | Performances sur vrais appareils, 4 joueurs réels | refonte phase 8-9 | propriétaire (appareils) |
| 7 | Intégration sécurisée dans la place principale avant publication | finitions CQ phase 7 | **préparée** (sauvegarde + procédure ci-dessous) ; l'intégration elle-même attend l'accord du propriétaire |

Mis de côté par le propriétaire : guidage visuel et améliorations futures ; activités complémentaires (événements,
boss, courses, saisons) prévues APRÈS validation du jeu principal (refonte phase 7).

## Mesures de performance (2026-12-18, place privée, Studio réduit, 1 joueur)
59 images/s, 7 722 instances (5 467 pièces), 44 émetteurs (~196 particules/s), 53 lumières (0 ombre), 61 GUI 3D,
34 beams, réseau reçu 18 Ko/s. Aucun problème mesuré : pas d'optimisation lancée. Vrais appareils : propriétaire.

Avec le Colisée (2026-12-18) : 59 images/s, 7 681 instances, 5 800 pièces, 34 émetteurs, 71 lumières.

## Arène : reste (imperfections acceptées pour la V1)
Reconnexion de 20 s non faite (quitter = défaite immédiate, vérifié à 2 joueurs) ; une seule piste ; récompenses
honorifiques seulement ; sons et animations propres aux capacités absents. Seuils de rang PROVISOIRES. Les profils
d'essai écrivent dans le classement de l'univers PRIVÉ (10783922406), distinct du jeu principal.

## Contrôle qualité V1 (2026-12-18, Studio affiché avec accord, PC libre)
Planche de visite pour ChatGPT : `CAPTURES/controle_v1_2026-12-18/planche_visite_v1.jpg` (10 vues : village, Colisée,
piste, parvis, HUD téléphone, écran Arène téléphone, classement, duel IA sans HUD, duel 2 joueurs, victoire par
déconnexion) + `planche_eclosion.jpg`, `planche_renaissance.jpg`. Performances : 59 images/s avec Studio affiché ;
serveur local + 2 clients tient sur 8 Go mais ne laisse que 0,6 à 0,8 Go libres (4 clients : impossible sur ce PC).

## Version candidate V1 : sauvegarde et restauration
- **Code** : tag git `v1-candidate` (branche `claude/escape-dragon-roblox-game-xn099v`). Points antérieurs conservés :
  `refonte-v2-point-de-restauration`, `phase2-integration-point-de-restauration`.
- **Place privée** 106636963352161 : version **288** (Team Create). Restaurer : Studio > Fichier > Historique des
  versions > v288 > Restaurer. Versions antérieures intactes (v283 = livraison 2).
- **Reconstruire depuis le dépôt** : `git checkout v1-candidate` puis `rojo build -o EWAD.rbxl` (ou `rojo serve` + plugin).
- **Intégration dans la place principale** (106866125914148, NON faite, accord du propriétaire requis) :
  1. dans Studio, ouvrir la place principale et l'enregistrer telle quelle (point de retour : son historique) ;
  2. synchroniser le code du tag `v1-candidate` (Rojo) ; aucune donnée joueur n'est migrée : le schéma de sauvegarde
     est inchangé (champ `arena` ajouté par défaut à la lecture, aucun dragon supprimé) ;
  3. vérifier en Play un profil d'essai (jamais `P_<UserId>`), puis publier seulement sur ordre du propriétaire ;
  4. en cas de problème : Historique des versions > version précédente > Restaurer.

## Point de reprise
V1 candidate prête (tag v1-candidate) ; icônes V4 = base provisoire (UI/icones_v4), remplacées progressivement par
les créations premium validées avec ChatGPT. Place privée v294 (validation finale en jeu faite, tag `v1-candidate-finale`, voir INTEGRATION_ET_TESTEURS.md et CAPTURES/validation_v1_finale_2026-12-18). En attente du propriétaire : moment où Studio peut
être affiché (captures du HUD PC et téléphone avec les icônes V4), vrais appareils / 4 joueurs, intégration puis
publication. Aucune autre tâche de finalisation autorisée ne reste sans affichage de Studio.