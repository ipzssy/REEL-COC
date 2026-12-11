# ADMIN_COMMANDS.md : commandes et console

> Statut (2026-12-11) : **conception, rien n'est intégré au jeu.** Décisions : DECISIONS.md « Validation de la phase 8 et extension majeure ». Plan : PLAN_DEVELOPPEMENT.md.

## Forme d'une commande déclarée
`nom`, `rôle minimal`, `paramètres` (types, bornes), `confirmation` (aucune / simple / double), `réversible` (oui/non +
action inverse), `portée` (moi, joueur, serveur, global), `limite` (fréquence, quantité maximale).

## Premières commandes prévues (étape 5 du plan)
| Commande | Rôle | Paramètres |
|---|---|---|
| spawn.dragon | Administrateur | espèce, mutation, taille, niveau, quantité, destinataire, test/persistant |
| spawn.lezard | Administrateur | espèce, niveau, quantité, destinataire |
| spawn.oeuf | Administrateur | œuf, rareté, mutation garantie, taille, position ou destinataire |
| spawn.objet | Administrateur | selle, fiole, décoration, structure, durée |
| tp / retour.base / observer | Modérateur | joueur cible |
| test.vol / test.camera / test.vitesse / test.force / test.immunite | Propriétaire, place de test | valeur |
| test.profil | Propriétaire, place de test | débutant, intermédiaire, avancé |
| monde.heure / monde.meteo / monde.normal | Organisateur | valeur |
| sanction.avertir / exclure / bannir / annuler | Modérateur (permanent : Administrateur) | joueur, motif, durée |

## Console
Autocomplétion, recherche, historique, favoris, paramètres, séquences enregistrées réutilisables (suite de commandes
autorisées). **Jamais d'exécution de code arbitraire en production.**
