# EVENT_SYSTEM.md : créateur d'événements

> Statut (2026-12-11) : **conception, rien n'est intégré au jeu.** Décisions : DECISIONS.md « Validation de la phase 8 et extension majeure ». Plan : PLAN_DEVELOPPEMENT.md.

## Paramètres d'un événement
Nom, description, illustration, thème, début et fin, zone, créatures spéciales, œufs spéciaux, gardiens spéciaux, objectifs,
récompenses, multiplicateurs, annonces, portée (individuelle, serveur, globale).

## Cycle de vie
Brouillon → programmé → en cours → en pause → terminé → état normal restauré. Lancer, programmer, mettre en pause, arrêter
depuis l'Admin Panel. Modèles d'événements réutilisables.

## Synchronisation
Événement global : état dans MemoryStore + annonce MessagingService ; un serveur qui démarre pendant l'événement lit
l'état et le rejoint en cours. Fin : chaque serveur restaure l'état normal.

## Règles du joueur
Accès gratuit, objectifs raisonnables, récompenses récupérables plus tard (boîte de récompenses), sans obligation de
rester connecté longtemps. Aucun objectif lié à un achat.

## Premier événement : Chute Céleste
Séquence : changement du ciel, étoile filante, traînée lumineuse, descente de l'œuf, onde à l'atterrissage, présentation de
la rareté, récupération. Récompenses surtout Rare ou Épique. Variantes élémentaires et saisonnières (Noël : étoile dorée
entourée de flocons). Admin : destinataire, rareté, taille, élément, lieu, quantité. Récompense gardée si le joueur part ;
jamais déclenchée par une tentative de déconnexion.
