# LIZARD_PROGRESSION.md : rôles et progression des lézards

> Statut (2026-12-11) : **conception, rien n'est intégré au jeu.** Décisions : DECISIONS.md « Validation de la phase 8 et extension majeure ». Plan : PLAN_DEVELOPPEMENT.md.

## Rôles (un seul à la fois par lézard)
- **Récolteur** (rôle actuel) : travaille dans la base, récupère et vend les orbes.
- **Explorateur** (nouveau) : accompagne le joueur dans les biomes, court derrière lui, augmente sa vitesse, participe
  visuellement à l'exploration. Bonus selon espèce, rareté et niveau ; plusieurs emplacements à débloquer en pièces ;
  cumul plafonné par l'équilibrage (SPEED_SYSTEM.md).
- Suivi naturel : trajectoire lissée, évitement des obstacles, jamais devant la caméra, réduits sur appareils modestes.

## Améliorations individuelles (payées en pièces)
Niveau · vitesse de déplacement · bonus de vitesse en exploration · vitesse de récolte · capacité de transport des orbes.
Les cartes et fiches validées affichent la valeur actuelle, la suivante et le prix (même présentation que les dragons).

## À vérifier
Sauvegarde (migration des lézards existants vers le rôle Récolteur, niveau 1) ; influence sur l'économie par simulation.

## Dragon d'entraînement (à comparer avant intégration)
Station magique : le joueur monte un dragon qui vole sur place (battements d'ailes, courants d'air, anneaux, particules,
cavalier animé) ; objectifs courts et variés donnant une vitesse permanente ; interruption et reprise possibles.
Plusieurs maquettes et une comparaison avec les explorateurs (intérêt, coût, risque d'inflation de vitesse) avant décision.

## Maquettes V2 et équilibrage (2026-12-12, EN ATTENTE DE VALIDATION, rien n'est intégré)
Écrans : `REFERENCES/maquettes_phase9/v2/jeu/` (onglets Récolteurs / Explorateurs, fiche, amélioration, HUD en exploration).
Propositions PROVISOIRES testées par `tools/simulation_vitesse_v2.py` (formules réelles de `GameConfig.luau`) :
- bonus d'un explorateur : 1 % + 0,27 % par rang de rareté + 0,15 % par niveau (niveau 20 maximum) ;
- 2 emplacements (1 gratuit, 1 en pièces), 3e à 250 K pièces ; cumul plafonné à **12 %** ;
- avec un œuf, **50 %** du bonus seulement (la poursuite reste tendue) ;
- entraînement : +0,25 stud/s par palier, plafond +3 studs/s.
Résultat (œuf « Grand » 11 kg) : le joueur gratuit est un peu plus lent que le gardien aux biomes 1 et 2 (−1,6 et
−0,3 stud/s, **déjà le cas aujourd'hui sans explorateurs** ; avec un œuf Petit de 2 kg, la marge y est de +4,5 et +5,6 studs/s),
puis plus rapide de +1,0 (biome 3) à +9,7 studs/s (biome 12). Les explorateurs et l'entraînement **augmentent** la marge du
joueur gratuit à chaque biome. Joueur avancé : 52,6 studs/s avec un œuf, 55,4 sans (sous le plafond des montures, 60).
Graphique : `REFERENCES/maquettes_phase9/v2/jeu/equilibrage_vitesse.png`.

## Intégration (2026-12-12 nuit, CQ V4, place privée, valeurs PROVISOIRES)
Rôle `role = "explorer"` sur le lézard (absent = récolteur, migration automatique) ; `profile.explorerSlots` ; niveau
`level`. Serveur : `LizardService.setRole / buyExplorerSlot / upgradeExplorer`, attribut joueur « Explorateurs ».
Client : `Controllers/ExplorerFx` (suivi), écran des lézards (rangée Explorateurs). Dragon d'entraînement : `TrainingService`
+ `Controllers/TrainingFx`, station au village. Tests : TESTS.md « Phase 9, CQ V4 ».
