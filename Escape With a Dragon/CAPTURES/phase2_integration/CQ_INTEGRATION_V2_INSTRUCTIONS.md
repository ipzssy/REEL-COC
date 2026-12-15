# Contrôle qualité — phase 2 — intégration V2 (reçu le 2026-12-15, après le commit 8e4c888)

Phase 2 NON validée : intégration graphique pas assez fidèle aux 13 maquettes V2 (ne pas recolorer « Grand Ciel »).
Points demandés (résumé fidèle de la consigne de l'utilisateur et de ChatGPT) :
1. Fidélité : vrais écussons, bordures dorées, boutons en relief, rubans centrés, matériaux, ornements, 36 icônes,
   12 emblèmes, cadres de rareté ; supprimer les écailles blanches répétitives ; exporter les vraies ressources des
   maquettes, textures optimisées, éléments redimensionnables sans déformation (9-slice).
2. HUD : disposition des maquettes ; Accueil/Sauvage avec restrictions ; plaques, jour/nuit, sac, écussons, objectif,
   commandes de monture, notifications ; alerte « Lézards débordés » compacte ; captures avec le monde visible.
3. Inventaire : aperçu 3D bloqué sur « Chargement » en priorité ; image de secours immédiate ; dragon entier, rotation,
   mutation visible ; respiration ; cartes un peu plus petites sur PC ; compteurs (possédés/capacité, espèces, équipés,
   favoris) ; rareté, mutation, niveau, production exacts ; incohérence Alpha Draconis (Spectral / Astral).
4. Équipement automatique : tester les 4 critères, favoris, monture, compagnon, inventaire plein, dalles partielles ;
   message « 2 dragons équipés, 2 retirés » ; ne rien supprimer ni vendre.
5. Optimisation : grille virtualisée ou réutilisée ; portraits visibles seulement ; mesurer ouverture, défilement,
   recherche, mémoire, FPS, libération ; 10/50/100/200 dragons ; expliquer 202 dragons pour une capacité de 200.
6. Forge : apparence des maquettes ; ×1/×5/×10/Max ; niveau, max, valeur actuelle, après, effet, coût total ;
   descriptions absentes sur PC ; catégories si besoin ; conseil court au lieu du paragraphe de calculs.
7. Notifications : gestionnaire central ; ne jamais couvrir bouton, prix, titre, confirmation, commande ; position selon
   le menu ouvert ; assistance facultative.
8. Animations et sons (ANIMATIONS_ET_SONS.md) : ouverture/fermeture, boutons, équipement, amélioration, confirmation,
   transitions, réduction des animations ; corriger l'avertissement du son 203785492.
9. Résolutions réelles : 1920×1080, 1366×768, téléphone 844×390, petit téléphone, tablette, manette ; zones de sécurité.
10. Performances : demander l'autorisation de mettre Studio au premier plan ; monde visible, dragons animés, menus ouverts,
    ouvertures/fermetures répétées.
11. Économie : confirmer si la configuration C est appliquée en v193 ; configuration active, prix, revenus.
12. Livraison : comparatifs maquette/Studio, captures avec le monde, vidéos (HUD, inventaire, Forge, animations et sons),
    recherche et favoris, résolutions, FPS et mémoire, rapport, commit, version privée.
Ne pas généraliser aux autres menus avant validation. Pas de phase 3. Rien publier.
