# Rapport : contrôle qualité de la phase 1 (Refonte V2)

Consigne : `PHASE1_CQ_INSTRUCTIONS.md`. **La phase 2 n'est pas commencée.** Aucune valeur d'équilibrage définitive
n'a été changée : la règle de poursuite, les prix et les Renaissances restent ceux de la version 168.
Place privée de test : **version 172** (106636963352161). Le jeu principal n'a pas été touché.

## Ce qui a été fait, et où le lire

| § | Sujet | Résultat | Document |
|---|---|---|---|
| 1 | Poursuites | 516 essais **réels** : 12 biomes, 5 tailles, 6 profils, 3 nids, 3 trajectoires, répétitions, règle actuelle et « porte ×1,2 ». 0 blocage. | `poursuite/COMPARATIF_POURSUITES.md`, `campagne_A_matrice.csv`, `campagne_B_matrice.csv` |
| 1 | Roche du biome 6 | Déplacée hors du chemin (x −38,6 → −50,6), vérifiée en jeu. | `WorldBuilder.luau` |
| 1 | Écart ×0,975 | Pas d'écart : la mesure avait été faite avec un lézard explorateur. Document corrigé. | `REPRODUCTION_POURSUITE.md` |
| 2 | Économie | 6 constats classés (jeu ou simulateur), tableaux complets, modèles comparés. | `economie/ANALYSE_ECONOMIE.md`, `TABLEAUX_ECONOMIE.md`, `revenus_par_espece.csv`, `sim/AGREGAT.md` |
| 3 | Rebirth | Proposition « 1 stade = 1 biome conquis » + étoiles après le stade 12. Rien appliqué. | `rebirth/PROPOSITION_REBIRTH.md` |
| 4 | Assistance | 5 corrections faites et testées ; plan graphique de phase 2 décrit, non commencé. | `assistance/CORRECTIONS_ASSISTANCE.md` |
| 5 | Sécurité | 7/7 tests réels dans Studio ; latence simulée : 0 faux positif. | `securite/RAPPORT_SECURITE.md` |
| 6 | Sauvegarde | Sauvegarde complète hors dépôt, vérifiée, avec procédure de restauration. | `sauvegarde/` |
| 7 | Capture longue | **Faite** : 17 min 25 s réelles, profil neuf, aucune commande d'administration. 7 défauts d'affichage et de tutoriel relevés (notifications et bulle sur les boutons, ordre du tutoriel). | `capture_longue/session_debut_de_jeu.mp4`, `CONSTATS_CAPTURE_LONGUE.md` |

## Fichiers du jeu modifiés
`Logic/Assistance.luau`, `Services/AssistanceService.luau`, `UI/Tutoriel.luau`, `UI/Ecrans/Reglages.luau`,
`UI/AideTextes.luau`, `World/WorldBuilder.luau` (roche), `Services/EggService.luau` et `StudioTestHook.luau`
(commandes de test Studio seulement). Studio = dépôt (sommes de contrôle identiques pour les 8 fichiers).
Outils : `tools/eco_tableaux.luau`, `tools/analyse_cq_eco.luau`, `tools/agreger_eco.py`. Tests :
`tests/assistance.spec.luau` (complété), `tests/securite_reseau.spec.luau` (nouveau), options d'essai dans
`tests/progression_sim.luau`.

## Décisions qui vous reviennent (rien n'est appliqué)
1. Appliquer « porte ×1,2 » (recommandé) ; garder ou adoucir le nid 1.
2. Modèle économique (voir le comparatif) et correction de l'arrondi de la valeur des orbes.
3. Système de Renaissance « 1 stade = 1 biome » et ses récompenses.
4. Plafond d'inventaire des dragons.
5. Capture longue : faite (accord donné). Reste à décider quels défauts relevés corriger en phase 2.

## Limitations restantes (signalées)
- Les poursuites sont jouées par un personnage déplacé par le serveur, pas par un humain. Pas de monture, de nuit,
  ni de partie à plusieurs.
- Les simulations économiques sont des modèles. Elles ne font ni fusions, ni Index par biome, ni mutations recherchées.
- Aucun vrai téléphone testé (tailles d'écran calculées seulement). Le grimoire corrigé n'a pas été vu à l'image.
- Un tricheur à ×1,4 n'est pas détecté par le contrôle des déplacements.
- `PlaceVersion` lu dans Studio (Edit) vaut 158 alors que l'enregistrement a créé la version 172 : écart d'affichage
  de Studio, la version 172 fait foi.
- Capture longue : pas de son, un seul joueur, personnage déplacé par l'outil de Studio ; vitesse bloquée à 0 après une capture à vérifier sur un vrai client.
