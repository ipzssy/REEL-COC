# Bases V4 : 3 concepts × 2 / 4 / 6 / 8 habitats, à l'échelle réelle

**Statut : PROPOSITION, non validée.** Ce sont des rendus Blender, pas des captures Roblox. Rien n'est branché dans le jeu :
aucun fichier de `src/`, aucun JSON ni aucun des 12 biomes n'a été modifié. `bases_v3/` est conservé tel quel comme sauvegarde.

## À regarder en premier
| Fichier | Contenu |
|---|---|
| `planche_comparaison.png` | les 3 concepts côte à côte : vue aérienne (6), plans 2/4/6/8, vue joueur à l'arrivée, vue joueur devant l'habitat 1 |
| `planche_sanctuaire.png`, `planche_forteresse.png`, `planche_celeste.png` | un concept : vue aérienne, vue du vol vers le collecteur, plans 2/4/6/8, 3 vues à hauteur du joueur, liste des habitats |
| `planche_echelle.png` | personnage R15 + dragons Petit / Moyen / Grand / Gros devant un habitat, toise tous les 5 studs, dans les 3 concepts |
| `plans/<concept>_plan_<n>.jpg` | plans légendés (orange = débloqué, gris + cadenas = visible mais fermé ; C, I, V, F, E ; emprise 110 × 110) |
| `rendus/<concept>_<vue>.jpg` | rendus bruts EEVEE : `dessus_2/4/6/8`, `aerien_6`, `joueur_arrivee`, `joueur_habitat1`, `joueur_habitat5`, `vol`, `echelle` ; `<concept>_plan.json` = positions |
| `scripts/` | `lib_bases.py` (copie améliorée de la V3), `concept_*.py`, `planche.py`, `run_all.sh` (≈ 2 min pour tout refaire) |

Relancer : `sh scripts/run_all.sh` (ajouter `rapide` pour un aperçu). Blender sans fenêtre, un seul à la fois.

## Ce qui change par rapport à la V3
- **8 habitats toujours présents dans le décor, tous différents** (forme, hauteur, orientation, matériau, intégration). Ceux qui ne sont
  pas débloqués sont **fermés mais visibles**, avec un écusson numéroté et un cadenas : le joueur voit ce qu'il gagnera.
  Configurations : 2 au départ → 4 → 6 (objectif) → 8 (option). L'ordre de déblocage va de l'entrée vers le fond, le 7 et le 8
  étant intégrés au repère du fond (donjon, arbre-mère, îlots sommitaux).
- **Plus aucune plateforme répétée, clôture blanche ni entonnoir jaune.**
- **Échelle réelle** : personnage R15 et dragons à leur taille de jeu (avant : dragons réduits pour tenir dans des tanières trop petites).
- **Vues à hauteur du joueur** (caméra Roblox par défaut : 12 studs derrière, 4 au-dessus de la tête, champ vertical 70°).
- **Nouveau rythme de production** : orbes accumulées près de chaque habitat (panier, coupe, nid), puis vol occasionnel vers le
  collecteur sur une courbe dégagée au-dessus des toits (pointillés lumineux dans la vue `vol`).
- Les habitats ouverts sont éclairés de l'intérieur (défaut « alcôves sombres » de la V3 corrigé). La poutre-barrière de la porte
  de la forteresse a disparu ; la lisière avant du sanctuaire est basse pour ne plus cacher les habitats.

## Les 3 concepts (ordre de déblocage 1 → 8)
- **Sanctuaire enchanté** : grotte du rocher · nid dans les racines d'un chêne · terrier de la colline · rocher de la cascade (perché 6) ·
  grotte de cristal · saule pleureur · creux de l'arbre-mère · nid sur sa branche haute (perché 12).
  Fermés : rideau de lierre, ronces, porte ronde et lierre, brume, cristaux éteints, lianes, écorce, cocon de feuilles.
- **Forteresse draconique** : alcôve du rempart · écurie de forge · tour-nid (perchée 8) · pavillon de joute · salle voûtée d'angle ·
  balcon du chemin de ronde (perché 6) · portail du donjon · terrasse du donjon (perchée 11).
  Fermés : herse et planches clouées, bâche, toit de planches, tente fermée, grande porte, braseros éteints.
- **Royaume céleste** : pavillon à coupole · nid de nuage (perché 4) · belvédère (perché 9) · temple à fronton · îlot flottant bas (5) ·
  anneau solaire (3) · îlot haut (9) · îlot sommital (14), reliés par un pont d'or. Fermés : nuages, dôme de nuage, rideaux de soie, disque éteint.

## Dimensions retenues et sources
- **Parcelle** : 110 × 110 + bande libre de 33 devant (`Layout.BaseSize`, `Layout.FrontReserve`), entrée de 44, station de Force à
  sa place actuelle (-34, -72) (`Layout.Local.Entrainement`). Tous les habitats tiennent dans l'emprise (pointillés des plans) ;
  seuls la couronne et les racines de l'arbre-mère du Sanctuaire débordent de quelques studs à l'arrière (à réduire).
- **Personnage** : R15 standard, 5,25 studs (jambes 2, torse 2, tête 1,2), 1 stud = 1 unité Blender.
- **Dragons** : `GameConfig` indique « dragon de production ≈ 12 » (gardien : `BodyLength = 28`, ×1,3 à l'écran) ; `ModelFactory.DragonScale = 1.35`.
  Le modèle de référence Braisillon (`blender/dragons_v2`) mesure 16,05 × 7,8 × 7,2 à l'échelle 1 ; il est remis à l'échelle sur la longueur.
  `Catalog.Sizes` (EGG_DATABASE : Petit, Moyen, Demi-grand, Grand, Gros ; il n'y a pas de « Colossal ») ne contient **aucune taille
  visuelle**, seulement `powerMult` et le poids : aujourd'hui tous les dragons du jeu ont la même taille. **Proposition PROVISOIRE**
  utilisée ici : Petit 10, Moyen 12, Demi-grand 13,5, Grand 15, Gros 18 studs (hauteur ≈ 0,49 × longueur : Moyen ≈ 5,8, Gros ≈ 8,7).
- **Habitats** : 11 à 17 de large, 10 à 17 de haut (au sol) ; perchoirs à 3 – 14 studs.

## Avis honnête sur 8 emplacements
À l'échelle réelle, **8 habitats tiennent dans 110 × 110** dans les trois concepts, avec collecteur, incubateur, vente et allées.
Mais le 7 et le 8 n'existent que parce qu'ils sont **greffés sur le repère du fond** (donjon, arbre-mère, îlots) ; ils sont serrés
l'un contre l'autre et moins lisibles que les six autres, surtout dans la forteresse. **6 est la configuration la plus belle et la plus
claire** ; 8 reste acceptable dans le Royaume céleste (îlots en hauteur, rien ne masque) et dans le Sanctuaire, plus discutable dans la
Forteresse. Je conseille de viser 6 et de garder 7-8 comme récompense tardive « de prestige » seulement si le test en jeu confirme la lisibilité.

## Concept qui me paraît le meilleur
**La Forteresse draconique** : la plus lisible depuis l'entrée (remparts, tours, donjon comme repère), la plus « draconique », la plus
cohérente avec la DA des icônes V2 (or martelé, fer, pierre), et ses habitats intégrés aux murs libèrent la cour. Le **Royaume céleste**
est le plus spectaculaire pour 7-8 (îlots flottants) ; le **Sanctuaire** est le plus doux mais ses arbres masquent davantage.

## Défauts restants
- Maquettes de principe en formes simples : pas de modèles finis, pas d'optimisation Roblox, aucun FBX, collisions et caméra non testées en jeu.
- Un seul modèle de dragon (Braisillon, sombre à veines de lave) pour toutes les tailles ; le dragon de départ du CHANTIER 3 n'est pas utilisé.
- Les vols, décollages et atterrissages ne sont qu'**une image fixe** (pose « Vol » sur une courbe) ; pas d'animation ni de prototype jouable.
- Les dragons à l'échelle réelle paraissent petits dans les vues aériennes : c'est la vérité de l'échelle 12, à garder en tête.
- Forteresse : 7 et 8 serrés contre le donjon ; le temple du céleste se lit comme une boîte vu de dos ; écussons numérotés simples.
- Pas de contours épais ni de textures peintes (couleurs unies + bruit) ; effets lumineux = matières émissives, pas de particules.
- Vortex de Rebirth, stations de Roll, fusion, panneau d'améliorations et 3 incubateurs non placés (comme en V3).
- Rythme « un vol toutes les 30 à 60 s » et tailles visuelles = propositions ; l'économie (revenus, prix, Rebirth) n'a pas été recalculée ici.
