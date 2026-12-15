# Restauration de la place privée v181 et report des corrections perdues (préparé, NON exécuté)

**Rien ne sera fait avant votre autorisation explicite d'ouvrir une fenêtre Roblox Studio.**
- Toutes les étapes ont lieu sur la place PRIVÉE (106636963352161), jamais sur le jeu principal.
- Rien n'est publié publiquement.
- Aucune simulation ne doit tourner pendant ces étapes (risque de manque de mémoire).

## Ce qui a été perdu lors de la panne
Le dépôt contient 4 scripts que la place v181 n'a pas reçus. Ils correspondent au code du commit `bc699c3`, comparé à
la version actuelle du dépôt.

| Script (place) | v181 | Dépôt | Contenu |
|---|---|---|---|
| ReplicatedStorage.Shared.Logic.ProgressionInfo | 2 893 o | 3 425 o | règle « Accessible » commune (`seuilAccessible`) |
| StarterPlayerScripts.Client.Controllers.RisqueOeuf | 2 775 o | 2 868 o | seuils transmis à ProgressionInfo |
| StarterPlayerScripts.Client.UI.Ecrans.Ameliorations | 11 130 o | 11 262 o | textes de l'aide alignés sur l'indicateur |
| ServerScriptService.Server.StudioTestHook | 37 405 o | 43 294 o | commande de test `phase2` (nuit, capture, monture) |

## Outils préparés (`tools/report_v181/`)
| Outil | Rôle |
|---|---|
| `verifier.luau` | Lecture seule. Indique, pour chaque script, s'il est en « version v181 », « déjà à jour » ou « INCONNU ». |
| `appliquer_<script>.luau` | Remplace le script **uniquement s'il a exactement l'empreinte v181**, puis relit et vérifie. Sinon il refuse sans rien écrire. |
| `inventaire.luau` | Lecture seule. Compte les objets, les scripts et les maillages par service, avec une empreinte du code. Sert à comparer la place et la copie restaurée. |
| `generer.py` | Régénère les scripts ci-dessus depuis le dépôt. |

**Essai hors Studio, sur une place simulée :**
- report de la version v181, même avec des fins de ligne Windows : reporté, et le contenu relu est identique au dépôt ;
- report sur un script inconnu : refusé, rien n'est écrit.

## Étapes (après votre accord)
1. **Préparation.** Vérifier qu'aucune simulation ne tourne et qu'il reste au moins 2 Go de mémoire libre.
2. **Ouverture.** Ouvrir la place privée dans Studio. **Une fenêtre s'affiche** : c'est le moment qui demande votre
   accord.
3. **Inventaire.** Lancer `inventaire.luau` et noter le résultat de la place cloud v181.
4. **Vérification.** Lancer `verifier.luau`. Attendu : les 4 scripts en « version v181 ». Si un script est
   « INCONNU », je m'arrête et je vous le signale.
5. **Report.** Lancer les 4 `appliquer_*.luau`. Attendu : « reporté et vérifié » pour chacun.
6. **Tests réels.** En Play, avec un profil vierge :
   - commande `phase2` : nuit avec un œuf, capture, monture ;
   - accord entre l'aide de progression et l'indicateur.

   Puis relire la console.
7. **Enregistrement.** Enregistrer la place privée, qui passe en v182.
8. **Fermeture.** Fermer la place.
9. **Restauration réelle.** Ouvrir **la copie de test**
   `sauvegardes_refonte_v2/test_restauration_v181/EWAD_v181_COPIE_DE_TEST.rbxl`, jamais l'original. Son empreinte
   SHA-256 est identique à l'original : `0216953847…`. Puis :
   - lancer `inventaire.luau` et comparer avec l'étape 3 : tout doit être identique ;
   - lancer `verifier.luau` : attendu, 4 × « version v181 » ;
   - faire une partie courte en Play pour vérifier que le jeu démarre ;
   - fermer **sans enregistrer**.
10. **Documentation.** Mettre à jour TESTS, PROGRESS et le rapport, puis enregistrer sur GitHub.

Durée estimée : 20 à 30 minutes de fenêtre Studio ouverte.
