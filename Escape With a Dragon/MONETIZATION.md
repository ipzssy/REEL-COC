# MONETIZATION.md — non implémenté (phase 10)

## Principes
- Aucun achat requis pour le tutoriel ni pour le gameplay principal.
- Achats confirmés explicitement ; prix et effets visibles avant achat.
- Reçus : `ProcessReceipt` idempotent (PurchaseId mémorisé dans le profil, 100 derniers ; octroi + sauvegarde AVANT `PurchaseGranted`). Fonctions `DataService.hasReceipt/addReceipt` déjà écrites.
- Aléatoire payant : contrôler `PolicyService:GetPolicyInfoForPlayerAsync().ArePaidRandomItemsRestricted` ;
  masquer l'offre si restreint ; afficher les probabilités. L'éclosion instantanée n'est PAS aléatoire (contenu figé à l'apparition).
- Statistiques d'achats personnelles visibles du joueur, jamais classées ni récompensées.

## Catégories prévues
Dragons, Lézards, Œufs spéciaux, Selles, Mutations (fioles), Boosts (argent/force/vitesse/incubation),
Cash instantané, Auto-récolte, Auto-vente, Emplacements, Éclosion groupée, Game Pass, Passe premium, Personnalisations.
Prix Robux : à définir avec l'utilisateur.
