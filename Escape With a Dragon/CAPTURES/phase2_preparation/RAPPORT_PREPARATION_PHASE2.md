# Rapport : validation conditionnelle de la phase 1, préparation de la phase 2

Date : du 14 au 15 décembre 2026. Consigne : `PHASE2_PREPARATION_INSTRUCTIONS.md`.

**Rien n'est publié ni intégré graphiquement, et aucun prix n'est fixé.**

> **Correction du 15/12 (voir `RESULTAT_STUDIO_RESTAURATION.md`) :** les reports n'étaient **pas** perdus. La place
> (Team Create) était en v185, avec un code identique au dépôt pour ses 125 scripts. Elle est maintenant en v186.

## Ce qui est livré
| Point | Livrable | État |
|---|---|---|
| 1. Économie | `economie/COMPARAISON_VARIANTES.md`, `TABLEAU_VARIANTES.md`, `sim/` | V1 à V8 simulées sur 4 profils |
| 2. Rebirth | même document, section « Bonus de Rebirth combinés » | simulés : trop forts tels quels |
| 3. Inventaire | maquettes « inventaire » | 200 places, recherche, filtres, favoris, protection, fusion, équipement automatique, réserve ; jamais de suppression |
| 4, 6, 7, 11. Direction artistique | `PROPOSITIONS_DIRECTIONS.md`, `maquettes/` | 3 directions × 8 écrans, planches, comparaison |
| 5. Interfaces | `LISTE_INTERFACES_PHASE2_v2.md` | ajouts F1 à F18, fonctionnalités futures marquées « FUTUR » |
| 8. Cartes de dragons | liste v2, section H | portrait 3D avec cache, ou 744 images pré-rendues pour téléphone ; mesure à faire |
| 9. Panneaux physiques | maquettes « Forge » (4 panneaux) | maquette seulement |
| 12. Tests et correction | voir ci-dessous | partiel |

## Correction faite : l'aide de progression contredisait l'indicateur de risque
- **Cause.** Le menu Améliorer jugeait un biome accessible dès 90 % de la vitesse du gardien ; l'indicateur de risque
  exigeait 100 %.
- **Correction.** Les deux utilisent désormais la même règle (`ProgressionInfo.seuilAccessible`).
- **Vérification.** Un test vérifie l'accord sur 33 vitesses × 12 biomes. `tools/check.sh` : 27 777 vérifications,
  TOUT EST VERT.
- **Pas encore dans Studio.** La correction est écrite dans le dépôt mais n'est **pas dans la place**, car le report a
  été perdu lors de la panne de Studio.

## Tests réels dans Studio (Play, profil vierge) : 18 sur 18 réussis
**Nuit avec un œuf porté**
- l'œuf est gardé après le délai ;
- le joueur n'est pas renvoyé de force ;
- il revient au village sans perte ;
- l'entrée de nuit dans la zone sauvage est refusée.

**Capture à pied**
- vitesse 0 ;
- puis 18 rendue.

**Monture**

| Étape | Résultat |
|---|---|
| En selle | 24,3 |
| Avec un œuf | 18,49 |
| Rattrapé par le gardien | chute de selle, vitesse rendue |

**Non testé (à faire avec votre accord ou sur un vrai appareil)**
- notifications avec un menu ouvert ;
- indicateur de risque affiché à l'écran : Studio en arrière-plan ne l'affiche pas ;
- vrai téléphone ;
- multijoueur ;
- coupure réseau ;
- restauration réelle du `.rbxl` : il faut ouvrir Studio.

## Sauvegarde indépendante des ressources 3D
Le dossier `blender/` complet a été copié dans le dépôt GitHub **privé** `ipzssy/ewad-sauvegardes`, avec les empreintes
SHA-256 :
- 1 807 fichiers ;
- 713 modèles FBX/OBJ/GLB ;
- les fichiers `.blend` ;
- les textures.

Le `.rbxl` v181 y était déjà.

## Problèmes et limites
1. **Studio s'est fermé (OutOfMemory)** pendant que 10 simulations tournaient.
   - Les reports dans la place, non enregistrés, sont perdus : aide de progression, indicateur, commande de test.
   - La place reste en v181 ; tout le code est dans le dépôt.
   - Pour la suite : au plus 5 simulations à la fois, ou Studio fermé.
2. **Anomalie du simulateur.** Le profil « occasionnel » s'effondre dès que plusieurs variantes sont combinées, sans
   cause identifiée. Probablement un défaut de la stratégie simulée, non prouvé.
3. **Moins de graines pour les variantes** (25 à 50) que pour la référence (100).
4. **Maquettes.**
   - Polices Windows, à remplacer par leurs équivalents Roblox.
   - Textures SVG ; il faudra des images 9-slice.
   - Les icônes sont celles du projet ; le nouveau jeu d'icônes viendra après le choix.
   - Les aperçus 3D sont simulés par des images.
   - Rien n'a été vu sur un vrai téléphone.

## Décisions attendues
1. **Le choix d'une direction artistique.** Recommandation : D1 « Forge royale », avec le Grimoire pour l'Index et le
   Cristal pour les Œufs et le Rebirth. Les autres maquettes ne seront faites qu'après ce choix.
2. **Les variantes économiques à retenir.** Recommandation :
   - retenir V2 et V3, plus V1 pour la clarté ;
   - écarter V4 et V5 ;
   - réduire les bonus de Rebirth, puis les simuler à nouveau.
3. **Rouvrir la place privée dans Studio**, pour y reporter les corrections et tester la restauration du `.rbxl`.
   Cela affichera une fenêtre : il faut votre accord.
