# Maquettes V2 : direction « Royaume draconique » (2026-12-15)

**Rien n'est intégré dans le jeu. Rien n'est publié. Aucun prix n'est fixé** (« R$ — · prix non fixé » partout).
Consigne d'origine : `../CQ_GRAPHIQUE_MAQUETTES_V2_INSTRUCTIONS.md`.

## Ce qui est livré
| Fichier | Contenu |
|---|---|
| `RD_1_hud_PC.jpg` / `RD_1_hud_Telephone.jpg` | HUD : écussons de menu, plaques de ressources, objectif de stade, sac, monture |
| `RD_2_inventaire_PC.jpg` / `_Telephone.jpg` | Antre des dragons : 12 cadres de rareté, mutations sur le portrait, fiche du dragon |
| `RD_3_boutique_PC.jpg` / `_Telephone.jpg` | Marché royal : auvent, lanternes, cartes produits illustrées, conditions claires |
| `RD_4_ameliorations_PC.jpg` / `_Telephone.jpg` | La forge : plaques de fonte rivetées, jauges, avant → après, achat ×1/×5/×10/Max |
| `RD_5_rebirth_PC.jpg` / `_Telephone.jpg` | Autel des stades : roue des 12 stades, aperçu du vortex, récompenses, ce qu'on garde / perd |
| `RD_6_icones_Planche.jpg` | 36 icônes originales + 12 emblèmes de stade |
| `RD_7_charte_PC.jpg` | Charte : 5 familles de boutons × 5 états, 12 cadres de rareté, 8 mutations, plaques, typographie |
| `RD_8_structures_Planche.jpg` | Concepts des 5 structures médiévales des panneaux physiques |
| `ANIMATIONS_ET_SONS.md` | Durées, courbes, sons par menu et par récompense, règles de droits |

Source des maquettes : `tools/maquettes_v2/` (HTML + SVG + CSS, rendu par un navigateur sans fenêtre :
`node rendre.mjs "../../CAPTURES/phase2_preparation/maquettes_v2"`). Un contrôle automatique vérifie à chaque rendu
les textes coupés, les éléments hors cadre et les images manquantes : **0 défaut sur les 13 images**.

## La direction en une phrase
Pierre sculptée et or de la Forge pour la structure, parchemin et cuir du Grimoire pour les surfaces de lecture,
cristaux et magie du Cristal pour la progression et les raretés ; ornements en aile et en tête de dragon.

## Les 10 corrections demandées
| # | Demande | Réponse dans les maquettes V2 |
|---|---|---|
| 1 | Icônes illustrées reconnaissables | 36 icônes dessinées (contour épais, volume, reflet) ; pièce frappée d'un œil de dragon, orbe, œuf, selle, enclume, grimoire… |
| 2 | Boutons en relief, états distincts | 5 couleurs × 5 états (normal, survol, appuyé, indisponible, sélectionné), tranche visible, ombre portée |
| 3 | Textes et prix lisibles | Fredoka à contour épais pour les titres et les prix, Builder Sans pour le texte courant ; noms longs réduits automatiquement |
| 4 | Pas de grandes surfaces vides | grilles remplies, bandeaux d'information, plaques de progression en bas de l'inventaire |
| 5 | Pas de motifs répétitifs visibles | grain de matière par bruit non répétitif ; pierres des structures tirées au hasard (déterministe) |
| 6 | Cadres de rareté différents | 12 cadres : fond, bordure et **cimier** propres (planche, feuilles, gemme, cristaux, ailes, cornes, halo, planète, plumes, prisme, œil « ? », couronne de lave) |
| 7 | Une personnalité par menu | Antre (sarcelle), Marché (auvent rayé, bois clair), Forge (fonte et rivets), Autel (violet cosmique) |
| 8 | Portraits et mutations | vrais portraits du jeu ; la mutation colore le portrait lui-même (calque découpé à la silhouette) + badge |
| 9 | Animations et sons | `ANIMATIONS_ET_SONS.md` (intention ; rien n'est programmé) |
| 10 | Mobile confortable | versions 844 × 390 : cibles ≥ 44–52 px, cartes réduites, colonne d'onglets à gauche dans le Marché |

## Boutique et Rebirth
- **Marché royal :** quatre familles de produits (dragons, selles, apparences de base, objets). Chaque carte dit ce
  qu'elle contient, si l'effet est seulement visuel, et que l'objet s'obtient aussi en jouant. Bandeau permanent :
  achats facultatifs, aucun compte à rebours, aucune offre limitée.
- **Autel des stades :** roue des 12 stades aux couleurs réelles des vortex (`VortexStages.luau`) ; chaque emblème
  montre le biome exigé ; aperçu « vortex actuel → vortex suivant » marqué **APERÇU PROVISOIRE** ; récompenses en
  quatre cases ; « Tu gardes » et « Repart à zéro » séparés.
- Les emblèmes suivent la règle **simulée** (la Renaissance n exige le biome n+1, la 12ᵉ est la 1re étoile de maîtrise).
  Cette règle n'est pas encore dans le jeu.

## Différences et limites à connaître
- Ce sont des **images fixes** : aucune animation, aucun son, aucune interaction n'est testée.
- **Rien n'est vérifié dans Roblox.** Les dégradés, le grain et les masques de mutation devront être recréés avec des
  images importées (ImageLabel, 9-slice) : le rendu final sera proche, pas identique.
- Les **portraits et les fonds** sont de vrais rendus du jeu ; les icônes, ornements et structures sont **originaux**.
- Les **structures physiques** sont des concepts 2D, pas des modèles 3D. La règle « pas de bâtiment pour les menus »
  (LIRE_AVANT) est respectée : les structures entourent les panneaux existants, on n'entre dans rien.
- **« Entraînement des dragons »** : aucune mécanique de ce nom n'existe dans le jeu. Le concept attend votre décision
  sur sa fonction.
- La mutation **Galactique** reste moins lisible que les autres sur les portraits sombres.
- Je n'ai pas de téléphone : le confort mobile est estimé à partir des tailles, pas mesuré sur un appareil.
- Les produits du Marché sont des exemples pour la mise en page, pas un catalogue décidé.
