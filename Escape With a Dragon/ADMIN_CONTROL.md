# ADMIN_CONTROL.md : centre de contrôle administrateur (Ultimate Admin Control)

> Statut (2026-12-11) : **conception, rien n'est intégré au jeu.** Décisions : DECISIONS.md « Validation de la phase 8 et extension majeure ». Plan : PLAN_DEVELOPPEMENT.md.

## But
Gérer presque tout le jeu sans modifier le code : apparitions, tests, récompenses, joueurs, économie, monde, événements,
saisons, boutique, tournage, statistiques. Interface sombre, futuriste et professionnelle (seule exception à la charte claire
« Grand Ciel », réservée à l'équipe), navigation latérale, recherche, favoris, commandes rapides, vraies icônes, aperçus 3D.

## Modules (navigation latérale)
| Module | Contenu | Rôle minimal |
|---|---|---|
| Accueil | commandes rapides, favoris, journal récent, état du serveur | Modérateur |
| Spawn universel | 93 dragons, 60 lézards, gardiens, œufs, orbes, selles, fioles, décorations, objets saisonniers, structures | Administrateur |
| Mode propriétaire | vol, caméra libre, téléportation, vitesse, force, immunité, argent et inventaire de test, profils de test | Propriétaire (test seulement) |
| Distribution | moi, un joueur, plusieurs, un serveur, tous les serveurs ; test (temporaire) ou persistant | Administrateur |
| Joueurs | recherche, progression utile à l'assistance, observation, téléportation, retour à la base, sanctions | Modérateur |
| Économie | prix, production, récolte, Rebirth, vitesse, force, incubation, Roll, œufs, mutations, Index, multiplicateurs | Propriétaire |
| Monde | heure, jour/nuit, ciel, météo, neige, pluie, brouillard, vent, éclairage, sons, apparitions, gardiens, retour à la normale | Organisateur |
| Événements | créateur, modèles, programmation, pause, arrêt (EVENT_SYSTEM.md) | Organisateur |
| Saisons | Normal, Noël, puis les autres (SEASON_SYSTEM.md) | Organisateur |
| Boutique | catalogue, visibilité, prix proposés (SHOP_DESIGN.md) | Propriétaire |
| Tournage | studio de tournage (CINEMATIC_STUDIO.md) | Créateur de contenu |
| Serveurs et statistiques | serveurs actifs, joueurs, performances, mémoire, erreurs, sauvegardes, progression agrégée, maintenance | Administrateur |
| Console | commandes autorisées, autocomplétion, historique, favoris, séquences enregistrées (ADMIN_COMMANDS.md) | selon la commande |
| Développeur | collisions, hitbox, distances, chemins, positions, animations, LOD, mémoire, performances (test seulement) | Administrateur |

## Paramètres du spawn
Espèce, rareté, mutation, taille, niveau, quantité, position, orientation, durée, animation, effets, destinataire.
Recherche par nom, filtres, portraits des créatures (les 153 portraits existants).

## Profils de test
Débutant, intermédiaire, avancé : sauvegardes d'essai séparées (`ESSAI_<nom>_<UserId>`), jamais la sauvegarde réelle.

## Architecture prévue
- Serveur : `AdminService` (permissions, journal, exécution des commandes) + un module par domaine ; tout passe par une table
  de commandes déclarées (nom, rôle minimal, paramètres typés, limites, confirmation, réversibilité). Aucune `loadstring`.
- Client : `UI/Admin/` chargé seulement si le serveur confirme un rôle ; le client n'envoie que des intentions (`Guard.on`).
- Interserveurs : MessagingService pour diffuser ; MemoryStore pour l'état global à jour ; DataStore pour l'historique persistant.
- Sécurité détaillée : ADMIN_SECURITY.md. Tests : ADMIN_TESTS.md.

## Maquettes (2026-12-11, EN ATTENTE DE VALIDATION, rien n'est intégré)
Captures : `REFERENCES/maquettes_phase9/admin/` (20 écrans PC 1600 × 900, 7 écrans téléphone 844 × 390 ×2) ; planches
13 et 14 dans `REFERENCES/maquettes_phase9/planches/`. Sources HTML : `tools/maquettes_admin/` (`admin.js`, `admin.css`,
`rendre_admin.mjs`, Edge sans fenêtre). Données FICTIVES (joueurs, serveurs, chiffres) ; portraits réels du jeu.
Écrans : tableau de bord, palette de commandes (Ctrl K), statistiques, historique, spawn universel, distribution (assistant
en 5 étapes), double confirmation, créateur d'événements, thèmes saisonniers, contrôle du monde, joueurs, économie
(brouillon versionné, impact simulé, garde-fous), serveurs, sauvegardes (comparaison et restauration), permissions (matrice
des rôles), sécurité, console (refus de `loadstring` montré), mode propriétaire privé, studio cinématique, mode développeur.
La boutique est affichée verrouillée (phase 10). Téléphone : barre d'icônes, actions essentielles, mêmes contrôles serveur.

## Maquettes V2 (2026-12-12, EN ATTENTE DE VALIDATION, rien n'est intégré)
Captures : `REFERENCES/maquettes_phase9/v2/admin/`. Sources : `tools/maquettes_admin/` (`pc_v2.js`, `mobile.js`, `mobile.css`).
- **PC** : style sombre conservé, lisibilité relevée (texte 13,5 px, titres 14,5 px, contraste des sous-titres), 17 modules
  conservés + écran « Raccourcis et favoris » (raccourcis clavier réassignables avec détection de conflit, barre d'actions
  rapides réordonnable, favoris, animations réglables) + spawn des 12 gardiens avec aperçu 3D, choix d'animation et
  statistiques réelles de `GameConfig`. Les raccourcis ne donnent aucun droit : chaque commande reste vérifiée par rôle.
- **Téléphone** (vraie interface tactile, paysage comme le jeu) : rail au pouce gauche (Accueil, Spawn, Joueurs, Monde,
  Modules), grande recherche, favoris en tuiles, catégories, cibles ≥ 46 px, texte ≥ 14 px, action principale en bas à
  droite, aperçu 3D (glisser, pincer), **confirmation des actions sensibles par appui long de 2 s dans une feuille du bas**
  (résumé, identifiant, durée d'annulation). 10 écrans : accueil, recherche, spawn, aperçu 3D, confirmation, joueurs,
  monde, événements, distribution, modules. Mêmes contrôles serveur que sur PC ; aucune fonction retirée.
