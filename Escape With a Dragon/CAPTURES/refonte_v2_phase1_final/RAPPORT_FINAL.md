# Rapport final — Contrôle qualité final, phase 1, refonte V2 (2026-12-14)

**État : traité, EN ATTENTE DE VALIDATION (vous et ChatGPT). La phase 2 n'est pas commencée. Rien n'est publié.**
Place privée de test : version **181**. Consignes reçues : `../../PHASE1_CQ_FINAL_INSTRUCTIONS.md`.

## 1. Corrections et ajouts appliqués (place privée)
| Point | Fait | Fichiers |
|---|---|---|
| Poursuites | Règle « porte ×1,2 » **appliquée** ; 5 tailles d'œufs, force et vitesse inchangées | `GameConfig`, `GuardianChase` |
| Indicateur avant le vol | Un mot dans l'invite de l'œuf : Accessible / Risqué / Très difficile, sans chiffre | `Controllers/RisqueOeuf`, `ProgressionInfo.risque` |
| Mobilité après capture | Serveur : vitesse remise puis recalculée ; joueur : filet de sécurité si la vitesse reste à 0 | `EggService`, `Controllers/Mobilite` |
| Assistance | Plus aucun passage obligatoire ; invite « Poser » toujours présente ; ni bulle ni flèche sur un menu ouvert ; ordre Roll → adoption → amélioration ; pas d'amélioration conseillée si elle empêche l'adoption ; pas de « À toi de jouer » avec un lézard en attente | `Assistance`, `AssistanceService`, `Tutoriel` |
| Notifications | Menu ouvert : une seule réponse d'action, en haut au centre ; les annonces attendent la fermeture | `Notifs` |
| Valeur d'orbe | Plus d'arrondi prématuré ; reste reporté à la vente suivante ; Gros = ×1,8 exact | `Economy`, `HarvestService` |
| Multiplicateurs | Vérifiés : même chaîne serveur et affichage, aucun double comptage | (constat) |
| Lézards débordés | Pastille orange / rouge sous l'argent | `Shared/Logic/Transport`, `Hud` |

## 2. Résultats des tests
- `tools/check.sh` : **23 922 assertions, 0 échec, TOUT EST VERT.**
- **Réel dans Studio** (partie de test, profil vierge, votre sauvegarde non touchée) :
  - 36 invites d'œuf portent biome / nid / taille ; règle « porte » active côté serveur ;
  - son étranger 203785492 : absent en Edit et en jeu (client et serveur) ;
  - filet de mobilité : vitesse forcée à 0 → remise à 18 en moins de 3 s (message dans la console) ;
  - 0 erreur dans la console.
- **Vérifié dans le code seulement** : la fermeture de nuit ne fait pas perdre un œuf déjà ramassé (l'évacuation
  exclut le porteur, le retour garde l'œuf, aucun nouveau vol la nuit).
- **Simulations** : 1 600 parties de 50 h (voir §3).

## 3. Économie (détail : `economie_m7/COMPARAISON_ECONOMIQUE.md`, tableaux : `economie_m7/TABLEAUX_M7.md`)
- M7 donne enfin un rythme où les 12 stades sont de vrais accomplissements (R12 vers 50 h, contre 45 Renaissances pour M0).
- **Mais M7 tel quel crée un mur** : attente maximale médiane de 160 min, causée par le prix de la Force (œufs lourds des
  biomes élevés). Non acceptable ; trois corrections possibles, à simuler avant toute application.
- M7b (prix ×1,6 après R11) = M7 au chiffre près : augmenter les prix ne sert à rien en fin de partie.
- **Aucun prix fixé.**

## 4. Études (documents seulement)
- Utilité des dragons : `etudes/ETUDE_UTILITE_DRAGONS.md` (+ `rentabilite_ameliorations_individuelles.csv`).
  Les améliorations individuelles ne sont plus rentables au-delà du niveau 10 environ (coût ×1,42 par niveau).
- Inventaire de 200 dragons : `etudes/ETUDE_INVENTAIRE.md` ; sauvegarde mesurée à **41 Ko (1 % de la limite)**.
- Rebirth définitif : `etudes/PROPOSITION_REBIRTH.md` (12 stades = 12 biomes, récompenses, étoiles de maîtrise).
- Phase 2 : `LISTE_INTERFACES_PHASE2.md` (HUD, 14 menus, révélations, administration ; défauts déjà relevés).

## 5. Inscrit en phase 2 (non corrigé maintenant)
- Portraits des dragons mutés (un Ventelot Or garde l'image verte) : un rendu par mutation, ou un portrait 3D.
- Lisibilité générale (textes coupés dans Améliorer, étiquette du jour) ; pictogramme de risque dessiné.

## 6. Limitations restantes
- **Non vu à l'écran** : le mot de risque dans l'invite. Studio en arrière-plan ne déclenche pas l'affichage des invites ;
  le voir exige d'afficher Studio (votre accord).
- **Non testé réellement** : menus ouverts avec la bulle et les notifications, nuit avec un œuf porté, monture,
  4 vrais joueurs, téléphone, vraie coupure de réseau. Aucune sanction automatique n'existe (signalements seulement).
- L'aide « jusqu'au biome N » du menu Améliorer (marge 0,9) peut dire « accessible » là où l'indicateur dit « Risqué ».
- Le report vers Studio s'est fait par script : quelques commentaires y sont abrégés (code identique au dépôt).
- Sauvegarde FAITE (accord donné) : `EWAD_place_privee_v181.rbxl` (14 965 162 octets, SHA-256 0216953847ad…7fd9) +
  `projet_bc699c3.zip` dans `sauvegardes_refonte_v2/cq_final_v181/` ; seconde copie sur Google Drive (dossier
  « EWAD sauvegarde v181 ») en 3 morceaux de 5 Mo (limite de 7 Mo du connecteur) avec empreintes, commande de
  réassemblage et notice. Le ZIP de 399 Mo reste sur le PC (le code est sur GitHub). Réouverture du .rbxl dans Studio
  non faite (en-tête et structure vérifiés seulement). Troisième copie : dépôt GitHub PRIVÉ `ipzssy/ewad-sauvegardes`
  (`place_v181/`), retéléchargé, empreinte identique.

## 7. Git
Commits de ce contrôle : 0ebf0a9, 40fb7dd et le commit de livraison (voir PROGRESS.md).
