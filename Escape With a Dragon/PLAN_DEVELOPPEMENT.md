# PLAN_DEVELOPPEMENT.md : plan de l'extension (2026-12-11)

Ordre imposé par l'utilisateur (section 18). Chaque étape se termine par : tests dans la place privée, captures et
vidéos, documentation, synchronisation GitHub, présentation. **Maquettes présentées et validées avant chaque intégration
majeure.** Jamais : publication, dépense, sauvegarde personnelle touchée, contrôle de l'écran sans accord.

| # | Étape | Livrables | Validation demandée |
|---|---|---|---|
| 1 | Dernières corrections de la phase 8 | flèches du tutoriel, Roll, Fioles, recherche Dragons, portraits mutés, flashs, tutoriel rejoué | FAIT le 2026-12-11 (à contrôler) |
| 2 | Enregistrement des décisions | DECISIONS.md, 12 nouveaux documents, ce plan | FAIT le 2026-12-11 |
| 3 | Maquettes | carte complète (12 biomes, village, 4 bases, zones d'entraînement et d'événements) ; Admin Panel (accueil, spawn, joueurs, économie, monde, console) ; PC + téléphone | oui, avant les étapes 4 à 6 |
| 4 | Architecture admin sécurisée | AdminService, rôles par UserId, table de commandes, journal, anti-duplication, tests de refus | oui (rapport de sécurité) |
| 5 | Spawn et outils de test | spawn universel, mode propriétaire (places de test), profils débutant/intermédiaire/avancé, distribution, joueurs | oui |
| 6 | Phase 9 : finalisation de la carte | relief, végétation, rochers, cristaux, cascades, bâtiments, transitions, repaires, nids, espacement des dragons, éclairage, décors de Rebirth | **validation de la phase 9** |
| 7 | Vitesse et lézards explorateurs | analyse des formules, simulations présentées AVANT les valeurs, rôles, améliorations individuelles, maquettes et comparaison du dragon d'entraînement | oui (valeurs) |
| 8 | Saisons et Noël | système de thèmes, Normal + Noël, concepts de créatures de Noël (maquettes d'abord) | oui |
| 9 | Chute Céleste et événements | créateur d'événements, modèles, synchronisation globale, Chute Céleste | oui |
| 10 | Tournage et 1re publicité | studio de tournage, vidéo FR + EN 1080 × 1920 avec vraies interfaces, mention « en développement » | oui, aucune publication sans accord |
| 11 | Boutique (phase 10) | seulement après validation de la phase 9 | oui |

## Ordre après le contrôle qualité V6 (2026-12-13) — fait foi
1. Vérification de F4 (simulations, puis essais réels dans Studio après autorisation d'affichage).
2. Carte et biomes (priorité) : présenter d'abord les premières zones réellement intégrées, puis généraliser.
3. Village central. 4. Bases, Rebirth et vortex. 5. Entraînement et explorateurs. 6. Optimisation mesurée.
7. Ultimate Admin Control. 8. Chute Céleste. 9. Saisons et Noël. 10. Contrôle qualité global de la phase 9.
Détail : `CQ_V6_INSTRUCTIONS.md`, puis `CQ_V7_INSTRUCTIONS.md` (carte : optimisation, biomes 4-6, 7-9, 10-12 avec mesures intermédiaires, puis améliorations 1-3 et preuves). Pas de phase 10 avant validation complète.

## Suite de la phase 9 après le contrôle qualité V5 (2026-12-13)
Ordre des lots restants : (A) F4 et vérification des gardiens → (B) carte complète et qualité graphique des 12 biomes
→ (C) village et 4 bases → (D) Rebirth et vortex → (E) entraînement et explorateurs aux maquettes → (F) optimisation
mesurée → (G) Ultimate Admin complet → (H) Chute Céleste → (I) Noël et saisons. Détail : CQ_V5_INSTRUCTIONS.md.

## Risques identifiés
- PC de 8 Go : Studio sature avec de grosses scènes ; travailler par zone, mesurer les performances à chaque biome.
- Outils de test : une lecture de texte coupée au milieu d'un caractère accentué a figé Studio 5 minutes (corrigé de mon côté).
- Manette, vrais téléphones et tablettes, multijoueur : non testables par mes outils ; à faire par l'utilisateur (PROGRESS.md).
- Admin global (tous les serveurs) : demande une expérience publiée pour être testé en vrai ; en privé, simulation à 2 serveurs Studio.
