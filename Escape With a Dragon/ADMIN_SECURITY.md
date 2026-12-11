# ADMIN_SECURITY.md : sécurité du centre de contrôle

> Statut (2026-12-11) : **conception, rien n'est intégré au jeu.** Décisions : DECISIONS.md « Validation de la phase 8 et extension majeure ». Plan : PLAN_DEVELOPPEMENT.md.

## Règles
1. Serveur autoritaire : chaque remote admin passe par `Guard.on` puis par la vérification du rôle ; refus silencieux côté
   joueur, journalisé côté serveur.
2. Aucune exécution de code arbitraire (`loadstring` interdit en production). La console n'appelle que des commandes déclarées.
3. Journal des actions sensibles : qui, quoi, cible, motif, avant/après, horodatage, serveur. Conservé en DataStore.
4. Sauvegarde préalable de la cible avant toute modification persistante ; restauration sécurisée depuis le journal.
5. Confirmations (double pour : tous les serveurs, bannissement permanent, économie publique, restauration).
6. Anti-duplication : identifiant unique par distribution, appliqué une seule fois (vérifié dans la sauvegarde du joueur) ;
   conflits interserveurs : verrou de session existant + ordre d'application par identifiant.
7. Limites : quantités et fréquences plafonnées par commande et par rôle.
8. Séparation test / public : récompenses de test marquées et retirées en fin de session ; exclues des classements.
9. Données personnelles : seulement ce qui sert à l'assistance (progression, sanctions). Rien d'autre.

## Tests obligatoires (ADMIN_TESTS.md)
Refus systématique des commandes envoyées par un joueur non autorisé, y compris avec des paramètres forgés.
