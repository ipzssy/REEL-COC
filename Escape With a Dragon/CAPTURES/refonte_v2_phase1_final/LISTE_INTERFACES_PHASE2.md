# Phase 2 : liste exhaustive des interfaces à refaire (préparation seulement)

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

## E. Exigences transversales (rappel des consignes)
- Lisibilité : texte minimal 12 px sur téléphone, contrastes, aucune coupure de texte.
- Aucun élément d'aide par-dessus un bouton ; une seule indication à la fois ; aucun menu forcé.
- Même identité sur PC, tablette, téléphone et manette.
- Maquettes originales, validées par vous et ChatGPT avant intégration.
