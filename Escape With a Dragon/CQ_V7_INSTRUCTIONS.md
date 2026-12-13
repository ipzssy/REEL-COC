# CONTRÔLE QUALITÉ V7 (2026-12-13) — validation conditionnelle des biomes 1 à 3, suite de la phase 9

Document de l'utilisateur, reproduit tel quel. Il prime sur CQ_V6_INSTRUCTIONS.md en cas de conflit.

**Statut** : direction artistique générale des biomes 1 à 3 VALIDÉE ; construction des biomes 4 à 12 AUTORISÉE.
Validation définitive après réception des preuves et du rapport complet.

## 1. Conservation du travail
- Ne pas recommencer inutilement les biomes 1 à 3.
- Conserver les gardiens actuels et leurs animations ; F4 comme réglage expérimental actif ; les 36 nids (3 par biome) ;
  un seul gardien physique par biome.
- Ne pas modifier les mécaniques déjà validées sans autorisation. Conserver une possibilité de retour arrière.

## 2. Amélioration des biomes 1 à 3
- **Prairie enchantée** : vert légèrement moins saturé ; variations de végétation ; détails naturels en bordure du chemin ;
  cascades (mouvement, particules) ; éviter les répétitions visibles des arbres ; textures du chemin sans gêner les poursuites.
- **Forêt ancestrale** : garder densité et grands arbres ; meilleure visibilité du gardien et des œufs ; rayons lumineux
  discrets ; racines, mousse, champignons, variations de végétation ; ambiance mystérieuse mais lisible.
- **Désert oublié** : variations du sable ; ruines, fossiles de dragons, rochers, structures ensablées ; falaises plus
  cohérentes ; particules de sable légères ; pas de grandes surfaces uniformes.

## 3. Portes et transitions
- Plus aucune ancienne barre jaune fluorescente flottante ; supprimer les anciens titres en doublon.
- Titres intégrés dans les structures des portes ; une entrée originale par biome.
- Transitions progressives (terrain, végétation, couleurs, éclairage) ; pas de coupure visible.
- Aucun portail de téléportation ; 12 biomes physiquement consécutifs.

## 4. Biomes 4 à 12 (maquettes V2 validées, intégration Roblox améliorée)
4 Marais mystérieux : eau, brume légère, végétation humide, champignons lumineux, racines, repaires mystérieux.
5 Royaume glacé : glaciers, stalactites, neige, cristaux de glace, cascades gelées, particules de neige.
6 Terres volcaniques : rivières de lave décoratives, fissures lumineuses, roches volcaniques, fumée, braises.
7 Vallée électrique : cristaux électriques, éclairs contrôlés, énergie circulante, structures conductrices.
8 Grottes de cristal : cristaux de tailles variées, reflets colorés, structures minérales, ambiance magique.
9 Royaume céleste : architecture blanche et dorée, nuages, îles flottantes, colonnes, lumière céleste.
10 Terres corrompues : végétation corrompue, fissures violettes, ruines, énergie mystérieuse.
11 Royaume du néant : rochers flottants, énergie cosmique, étoiles, légères distorsions, ambiance dimensionnelle.
12 Dimension primordiale : le plus spectaculaire ; architecture monumentale, anneaux cosmiques, cristaux célestes,
   énergie multicolore, repaire exceptionnel pour Primordrake.
Identité reconnaissable sans le nom. Pas douze variantes colorées du même couloir.

## 5. Immersion et gameplay (chaque biome)
Structure emblématique unique ; 3 nids intégrés au décor ; vrai repaire du gardien ; animations environnementales ;
ambiance sonore originale ; effets adaptés à l'élément ; bonne visibilité en poursuite ; aucun obstacle décoratif
bloquant injustement ; effets réduits ou désactivables dans les paramètres. Le décor ne change pas la difficulté.

## 6. Optimisation obligatoire
247 000 → 577 000 triangles affichés : préoccupant. Avant de généraliser :
- identifier les modèles les plus coûteux ; optimiser maillages et textures ; plusieurs niveaux de détail ;
  réutiliser les modèles ; StreamingEnabled correct ; désactiver les effets éloignés et invisibles ; limiter les
  lumières dynamiques ; optimiser ombres, transparences, particules ; pas de collisions complexes sur le décor ;
  effets adaptés au profil graphique ; pas de trous de chargement pendant une poursuite.
- Objectifs (à vérifier, jamais annoncés sans mesure) : PC 60 FPS stables ; téléphone modeste 30 FPS stables ;
  téléphone performant 60 FPS visés ; tablette et console adaptées.
- Mesures intermédiaires après les biomes 4-6, 7-9, 10-12 : FPS médian, chutes, mémoire, triangles, lumières,
  particules, temps de chargement. Jamais de comparaison entre conditions différentes.

## 7. Équilibrage F4
Conserver F4. Tester les 5 tailles dans les 12 biomes ; force contre vitesse ; chaque combinaison de bonus gratuits ;
poursuites à plusieurs joueurs ; déconnexions, captures, retours d'œufs ; transitions pendant une poursuite ; effet
des bonus futurs (explorateurs, entraînement). Test « biome 8 » : analyser, expliquer, proposer une correction
argumentée, sans toucher au seuil. Présenter les 3 décisions de ECONOMIE_F4_ANALYSE.md et leurs conséquences, sans
appliquer de valeur sans validation. Tous les biomes et toutes les tailles accessibles par une progression gratuite
raisonnable.

## 8. Gardiens et audio
Vérifier les 8 animations dans les décors définitifs ; pieds au sol ; ailes en poursuite ; modèle visible contre zone
de capture ; grands gardiens qui ne traversent pas les falaises ; 5 bruitages réellement fonctionnels ; volumes,
spatialisation, répétitions. Un déclenchement audio n'est pas une validation de la qualité sonore.

## 9. Preuves à fournir
Pour chaque biome : vue aérienne, à hauteur du joueur, de l'entrée, de la structure emblématique, des 3 nids, du
gardien dans son repaire, de jour et de nuit. En plus : vidéo complète du village au biome 12 sans téléportation ;
poursuite réelle dans plusieurs biomes ; capture réussie et retour d'œuf ; avant/après ; planche des 12 biomes ;
rapport complet des performances ; distinction simulations / tests automatisés / vrais essais en jeu.
Preuves finales issues de Roblox Studio ou du jeu privé, pas seulement de Blender.

## 10. Suite du plan (après la carte complète)
1 village central et 4 bases ; 2 les 12 stades de Rebirth et vortex ; 3 entraînement avec le dragon ; 4 lézards
explorateurs ; 5 optimisation globale ; 6 Ultimate Admin Control ; 7 Chute Céleste ; 8 saison et Noël ;
9 contrôle qualité complet de la phase 9. Pas de phase 10 sans validation.

## 11. Règles de travail
Place privée de test uniquement ; rien publier ; rien dépenser ; ne pas toucher à la sauvegarde personnelle, à la
souris, au clavier, au navigateur ni aux autres applications ; demander avant d'afficher ou d'ouvrir une fenêtre ;
sauvegarder régulièrement la place privée ; synchroniser GitHub et la documentation après chaque lot ; signaler
immédiatement défauts, limitations et différences avec les maquettes ; jamais « validé » parce que le code compile.
