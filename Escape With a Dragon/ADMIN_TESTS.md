# ADMIN_TESTS.md : plan de tests du centre de contrôle

> Statut (2026-12-11) : **conception, rien n'est intégré au jeu.** Décisions : DECISIONS.md « Validation de la phase 8 et extension majeure ». Plan : PLAN_DEVELOPPEMENT.md.

| # | Test | Attendu |
|---|---|---|
| 1 | Chaque remote admin envoyée par un joueur sans rôle | refus, aucune modification, ligne au journal |
| 2 | Paramètres forgés (types, bornes, quantités énormes) | refus |
| 3 | Rôle insuffisant (Modérateur → spawn, Créateur → sanction) | refus |
| 4 | Mode propriétaire hors place de test | refus |
| 5 | Distribution rejouée deux fois (même identifiant) | appliquée une seule fois |
| 6 | Distribution « tous les serveurs » pendant qu'un serveur démarre | reçue une fois par joueur |
| 7 | Joueur hors ligne : récompense persistante | reçue à la connexion suivante |
| 8 | Restauration d'une sauvegarde préalable | état identique à l'original |
| 9 | Récompense de test | absente des classements, retirée en fin de session |
| 10 | Économie modifiée puis rétablie | valeurs d'origine, version enregistrée |
| 11 | Sanction sans motif | refus |
| 12 | Console : commande inconnue ou code | refus |
Tests hors jeu (Lune) pour la logique pure ; tests en Studio dans la place privée pour le reste.
