# ADMIN_PERMISSIONS.md : rôles et autorisations

> Statut (2026-12-11) : **conception, rien n'est intégré au jeu.** Décisions : DECISIONS.md « Validation de la phase 8 et extension majeure ». Plan : PLAN_DEVELOPPEMENT.md.

## Principe
Toutes les autorisations sont vérifiées **côté serveur** par UserId Roblox, à chaque commande. Le client ne décide jamais.
La liste des UserId vit dans une configuration serveur (jamais répliquée au client) ; le Propriétaire est fixé dans le code.

## Rôles (du plus large au plus restreint)
| Rôle | Peut | Ne peut pas |
|---|---|---|
| Propriétaire | tout, y compris l'économie, les rôles, le mode propriétaire en test | exécuter du code arbitraire en production |
| Administrateur | spawn, distribution, joueurs, statistiques, monde, développeur | changer l'économie publique, les rôles |
| Modérateur | consulter, observer, téléporter pour aider, retour à la base, avertir, exclure, bannir temporairement | spawn, récompenses, économie |
| Organisateur d'événements | événements, saisons, monde, annonces | sanctions, économie, récompenses hors événement |
| Créateur de contenu | studio de tournage en environnement privé | toute action sur les joueurs ou l'économie |

## Règles
- Bannissement permanent et annulation d'une sanction d'un autre : Administrateur minimum ; motif obligatoire.
- Mode propriétaire et récompenses de test : uniquement dans les places de test (liste de PlaceId autorisés).
- Toute élévation de rôle est journalisée ; un rôle retiré prend effet à la commande suivante.
