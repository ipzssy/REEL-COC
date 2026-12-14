# Phase 2 : liste exhaustive des interfaces (v2, complétée après la validation conditionnelle)

**Rien n'est commencé.** Ordre prévu par vos consignes : d'abord des **maquettes originales** dans le thème médiéval
fantastique des dragons (identité visuelle professionnelle, pas des rectangles recolorés), **toutes validées** avant
la moindre intégration. Chaque ligne indique ce qui existe aujourd'hui (fichier) et les défauts déjà relevés à corriger
pendant la refonte.

## A. Interface permanente (HUD)
| # | Élément | Fichier actuel | Défauts relevés / exigences |
|---|---|---|---|
| A1 | Plaque d'argent + gain par minute + alerte « Lézards débordés » | `UI/Hud.luau` | Alerte ajoutée ce lot (provisoire, à dessiner). |
| A2 | Boutons Accueil / Sauvage et horloge jour-nuit | `UI/Hud.luau` | Lisibilité de « Jour dans 0:06 ». |
| A3 | Colonnes de gauche (Index, Rebirth) et de droite (Monture, Réglages) | `UI/Hud.luau` | Pastilles de notification à harmoniser. |
| A4 | Barre du bas : Sac, Dragons, Lézards, Œufs, Améliorer + jauge du sac (15) | `UI/Hud.luau` | Taille au doigt sur téléphone. |
| A5 | Notifications (cartes, bandeau d'œuf rare, « Sac plein », « Bien joué ») | `UI/Notifs.luau` | Corrigé ce lot : plus rien sur les boutons des menus ; à redessiner. |
| A6 | Bulle de conseil (assistance), halo, flèches, chemin au sol | `UI/Tutoriel.luau` | Corrigé ce lot : rien par-dessus un menu ; une seule indication ; à redessiner. |
| A7 | Indicateur de risque avant le vol (Accessible / Risqué / Très difficile) | `Controllers/RisqueOeuf.luau` | Aujourd'hui un mot dans l'invite Roblox : prévoir un vrai pictogramme. |
| A8 | Invites du monde (Poser, Voler l'œuf, Vendre, Ramasser, Incuber, Monter…) | serveur + `Tutoriel.luau` | Style unifié des invites. |

## B. Menus (fenêtres)
| # | Menu | Fichier | À reprendre |
|---|---|---|---|
| B1 | Sac (orbes, fioles, œufs) | `Ecrans/Sac`, `Fioles`, `MesOeufs` | |
| B2 | Dragons : collection, fiche, améliorations, cadenas, favoris, fusion, libérer | `Ecrans/Dragons`, `Commun` | Capacité « n / 200 », tri, favoris, fusion des doublons (étude inventaire). **Portraits des dragons mutés** (voir C3). |
| B3 | Lézards : équipe, explorateurs, repos | `Ecrans/Lezards` | La bulle cachait la Réserve (corrigé). |
| B4 | Roll de lézards : tirage, chances, adopter, relancer | `Ecrans/Roll` | Les notifications cachaient « Adopter » et « Lancer » (corrigé) ; nom du lézard et bouton toujours visibles. |
| B5 | Incubateurs et réserve d'œufs | `Ecrans/Incubateurs` | |
| B6 | Améliorer (8 améliorations, ×1 / ×5 / Max, aide de progression) | `Ecrans/Ameliorations` | Texte coupé (« aucu… ») et titre couvert par la flèche (corrigé pour la flèche) ; lisibilité de l'aide du bas. |
| B7 | Index (dragons, lézards, œufs, mutations) + collections par biome (M7) | `Ecrans/Index` | Ajouter la vue « collections par biome ». |
| B8 | Fusion | `Ecrans/Fusion` | Ajouter « Fusionner les doublons ». |
| B9 | Montures et selles | `Ecrans/Montures`, `Selles` | |
| B10 | Compagnons | `Ecrans/Compagnons` | Dire clairement que toute rareté peut servir. |
| B11 | Rebirth : 12 stades = 12 biomes, puis étoiles de prestige | `Ecrans/Rebirth` | À refaire selon la proposition définitive (objectif de biome, aperçu du stade suivant). |
| B12 | Réglages (aide, sons, affichage, commandes) + **grimoire** | `Ecrans/Reglages`, `AideTextes` | Grimoire entièrement consultable : en faire un vrai livre. |
| B13 | « Content de te revoir » (gains hors ligne) | `Ecrans/Retour` | |
| B14 | Entraînement de vol | `Controllers/TrainingFx` | |

## C. Révélations et effets d'interface
| # | Élément | Fichier | À reprendre |
|---|---|---|---|
| C1 | Révélation d'éclosion (« Nouveau dragon ! », grande carte) | `UI/Resultat`, `Controllers/HatchReveal` | |
| C2 | Révélation de fusion | `Controllers/FusionFx` | |
| C3 | **Cartes de collection** (cadre, fond, portrait) | `UI/Cartes.luau` | **Défaut de la capture longue** : un dragon muté (Ventelot Or) garde le portrait vert normal. Les portraits sont des images fixes par espèce : il faut un rendu par mutation (ou un portrait 3D en direct). Tâche phase 2 précise : portraits des 8 mutations pour les 93 espèces, ou rendu 3D dans la carte. |
| C4 | Aperçus 3D des menus | `UI/Apercu.luau` | |
| C5 | Panneaux dans le monde (étiquettes de dragons, base, entraînement) | `WorldBuilder`, `Build`, `Monde9`, `TrainingService` | |

## D. Administration (hors joueurs)
| D1 | Panneau Ultimate Admin Control | `UI/AdminPanel.luau` | Maquettes déjà validées en phase 9 : à harmoniser seulement. |


## F. Ajouts demandés le 2026-12-14 (validation conditionnelle)
**FUTUR** = fonctionnalité identifiée mais **non programmée** : maquette seulement, aucune ligne de code avant décision.

| # | Interface | État | Identité du menu | Exigences |
|---|---|---|---|---|
| F1 | Boutique (onglets : packs, apparences, selles, boosts) | à refaire | Marché royal : auvent, étals, sceaux | Prix affichés avant l'achat, tout est facultatif, alternative gratuite, aucune offre déclenchée par l'échec ou le départ |
| F2 | Pack de démarrage | à créer | Marché royal | Contenu exact listé, achat unique, **prix transparent**, rien d'inaccessible gratuitement ; prix fixé seulement après validation |
| F3 | Catalogue des apparences de base | à créer | Catalogue royal | Décor seulement ; le vortex reste celui du stade de Rebirth (jamais vendu) |
| F4 | Aperçu 3D des bases | à créer | Catalogue royal | Rotation, zoom ; version légère (image fixe) sur téléphone |
| F5 | Arène et classement | **FUTUR** | Pierre, bannières, trophées, emblèmes | Aucun classement fondé sur les dépenses |
| F6 | Récompenses de l'arène | **FUTUR** | Arène | Récompenses cosmétiques ou de progression mesurée |
| F7 | Événements | **FUTUR** | Selon l'événement (décor seulement) | Cf. EVENT_SYSTEM.md |
| F8 | Activités entre amis | **FUTUR** | Village | Bonus d'amis déjà présent ; activités à définir |
| F9 | Panneaux physiques d'amélioration (village et bases) | à créer | Forge | Valeur actuelle → suivante, prix, illustration ; Force, Vitesse, dragons, lézards, œufs (couveuses), emplacements |
| F10 | Découverte des secrets | à créer | Grimoire | Indices progressifs, jamais la solution forcée |
| F11 | Pass de saison | **FUTUR** | Selon la saison | Cf. SEASON_SYSTEM.md ; parcours gratuit complet |
| F12 | Équipement automatique des meilleurs dragons et lézards | à créer | Inventaire | Un bouton ; respecte favoris et protections ; annulable |
| F13 | Inventaire 200 dragons : recherche, tri, filtres, favoris, protection, fusion des doublons | à refaire (B2) | Cuir et parchemin | Aucune suppression automatique ; réserve d'attente quand l'inventaire est plein |
| F14 | Lézards | à refaire (B3) | Bois, végétation, illustrations | |
| F15 | Œufs et couveuses | à refaire (B5) | Cristaux, nids, magie | |
| F16 | Index et assistance = vrai grimoire | à refaire (B7, B12) | Grimoire | Pages tournées, consultable à tout moment |
| F17 | Rebirth | à refaire (B11) | Runes, énergie cosmique, aperçu de transformation | Condition, gains, ce qui est gardé, confirmation |
| F18 | Option « réduire les animations et les effets lumineux » | à créer | Réglages | Respectée par toutes les animations ci-dessous |

## G. Animations et retours d'interaction (toutes les directions)
Réaction au clic · survol PC · sélection manette (contour net) · retour tactile · ouverture et fermeture fluides
(jamais bloquantes) · confirmation d'achat · amélioration réussie · équipement d'un dragon · fusion · éclosion ·
Rebirth · sons d'interface cohérents. Les animations longues (éclosion, fusion, Rebirth) se passent d'un toucher.

## H. Cartes de dragons (point 8 de la validation)
- Portrait = **l'espèce ET la mutation possédées** (défaut C3). Deux pistes, à mesurer avant de choisir :
  1. Portrait 3D en direct (ViewportFrame) avec **cache** : un seul rendu par couple espèce + mutation affiché,
     réutilisé ; au plus N ViewportFrames actifs (cartes visibles seulement).
  2. **Alternative légère pour téléphone** : images pré-rendues dans Blender (93 espèces × 8 mutations = 744 images,
     ~45 Mo à 448 px ; ou atlas 256 px) ; aussi utilisées si le téléphone est lent.
- Informations : nom, rareté, mutation, niveau, production, capacités, statut équipé, favori. Sur la carte :
  portrait, nom, rareté, niveau, production, pastilles équipé / favori / protégé ; **mutation et capacités dans la
  fiche** (à droite) pour ne pas surcharger la carte.

## E. Exigences transversales (rappel des consignes)
- Lisibilité : texte minimal 12 px sur téléphone, contrastes, aucune coupure de texte.
- Aucun bouton caché, aucun conseil par-dessus une action, aucun tutoriel obligatoire, menus faciles à fermer.
- Vision dégagée pendant les déplacements (centre de l'écran libre).
- Même identité sur PC, tablette, téléphone et manette ; commandes accessibles ; aucun achat imposé.
- Maquettes originales, validées par vous et ChatGPT avant intégration.
