# Suivi visuel — 2026-12-16 (nuit) : phase 3, grande livraison (lots 4 à 8 regroupés)

**Statut :** PROVISOIRE, en cours — place privée v233. Les livrables des agents spécialisés sont ajoutés au fur et à mesure.

> **Toutes les images de ce dossier sont des RENDUS BLENDER des modèles réellement installés dans le jeu**, pas des
> captures Roblox : Studio est resté en arrière-plan (premier plan refusé le 16/12 au soir), le monde 3D n'y est pas
> rendu. La comparaison **en jeu** (vitrine des 93 dragons, des 8 mutations et des 60 lézards) est prête :
> prises `vitrine_<Famille>`, `vitrine_mutations`, `vitrine_lezards` de `tools/visite/prises.luau`, à exécuter à la
> prochaine séance au premier plan.

## Images
| Fichier | Contenu |
|---|---|
| [familles.jpg](familles.jpg) | Les **93 dragons des 12 familles**, une ligne par famille, du Commun au plus rare, avec le jeu d'animations utilisé |
| [raretes.jpg](raretes.jpg) | Grille famille × rareté : lecture de la progression des raretés |
| [mutations.jpg](mutations.jpg) | 3 dragons × **8 mutations**, avec les textures de mutation du jeu (sans ornements, particules ni lumière ajoutés en jeu) |
| [avant_apres.jpg](avant_apres.jpg) | v3 (haut) / v4 (bas) sur 6 dragons — différence faible à cette distance |
| [gros_plan_v3_v4.jpg](gros_plan_v3_v4.jpg) | Gros plan Brindeflamme : pupille fendue, reflet, cornes cerclées, écailles des flancs |
| [animations_familles.jpg](animations_familles.jpg) | Les 69 gestes des familles Wyverne, Hydre, Serpentin, Amphiptère et Raie (8 images par geste, rendu Blender sur le squelette du jeu) |
| [rebirth_douze_stades.jpg](rebirth_douze_stades.jpg) | PRÉPARATION (dessin 2D, non intégré) : identités des 12 stades de Renaissance |
| [rebirth_storyboard_rebirth.jpg](rebirth_storyboard_rebirth.jpg) | PRÉPARATION : story-board de la cinématique de Renaissance (7 plans) |
| [rebirth_calice_pieces.jpg](rebirth_calice_pieces.jpg) | PRÉPARATION : pièces du « Calice draconique » qui remplacerait l'entonnoir |

## Modèles v4 (installés dans la place v232)
- `blender/scripts/dragon_especes_v4.py` (surcouche ; `dragon_especes.py` v3 conservé, réinstallable par
  `tools/studio/install_dragons.luau`). Mêmes squelettes, mêmes os, même palette : animations compatibles.
- Yeux : pupille fendue sombre + reflet clair. Cornes : 3 anneaux de croissance. Flancs : 2 rangées d'écailles en
  tuiles décalées (sauf Cristallin). Légendaire et plus : runes lumineuses sur le dos (plus denses dès Mythique) ;
  Divin et plus : deux braises entre les cornes.
- 10 lots envoyés (modération : Approved) et installés par `tools/studio/install_dragons_v4.luau` : 92 dragons,
  0 erreur (Braisillon garde son modèle v2).

## Mouvement par famille
- `Animations.Profils` : cadence et préférences de gestes propres aux 12 familles (Behemoth ×0,78 lourd, Draconet
  ×1,2 vif, Plume qui lisse ses plumes, Astral ×0,85 majestueux…). PROVISOIRE.
- Vérifié en jeu (journal) : Alpha Draconis (Astral) joue à 0,85, Omega Draconis (Hydre) à 0,90, le dragon
  d'entraînement (Quadrupède) à 1,00.

## Gardiens
- Contour lumineux à la couleur du gardien (Highlight masqué derrière le décor). Vérifié en jeu : 2 gardiens du
  biome 1 l'affichent (Ronce-Pétale, Sylvécorce). Rendu visuel à juger au premier plan.

## Défauts connus
- À distance de jeu normale, les détails v4 (pupilles, anneaux, écailles) sont discrets ; les runes des raretés
  hautes sont peu visibles sur les dragons sombres.
- Planches des mutations : sans les effets ajoutés par le jeu (ornements, particules, lumière, transparence Spectral).

## Gestes des 5 familles à squelette propre (v233)
- 69 animations envoyées et branchées ; chargement vérifié en jeu pour les 69 ; lecture vérifiée sur Wyverne et
  Serpentin (Salut 2 s, Sommeil 4 s). Hydre, Amphiptère, Raie : à voir à l'écran à la prochaine séance.
- Défaut : le halo de l'Amphiptère ne suit pas la tête.

