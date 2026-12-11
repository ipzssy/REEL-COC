# SHOP_DESIGN.md : boutique et Game Pass (phase 10, après validation de la phase 9)

> Statut (2026-12-11) : **conception, rien n'est intégré au jeu.** Décisions : DECISIONS.md « Validation de la phase 8 et extension majeure ». Plan : PLAN_DEVELOPPEMENT.md.

## Contenus privilégiés
Dragons identifiés, œufs à contenu garanti, lézards identifiés, selles, fioles de mutation garanties, créatures de Noël,
accessoires, packs à contenu fixe. Raccourcis graphiques vers les améliorations de force, vitesse, production, incubation
(inspiration fonctionnelle du bouton « ×2 Force » de la capture ; illustrations et identité visuelle propres au jeu).

## Règles
- Prix, contenus, avantages et durées clairement affichés ; achats facultatifs ; alternative gratuite pour l'essentiel.
- Pas de fenêtres d'achat répétitives, de fausses promotions, ni d'offres déclenchées par un échec ou une envie de quitter.
- Aucun prix définitif avant validation. **Les vortex ne sont jamais vendus.**
- Transactions protégées par les mécanismes officiels Roblox (MarketplaceService, `ProcessReceipt` idempotent,
  attribution sauvegardée avant d'accuser réception).
- Gestion de la boutique depuis l'Admin Panel (visibilité, contenus, prix proposés). Voir aussi MONETIZATION.md.
