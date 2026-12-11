# Plan de tournage

**État : outils écrits, NON testés dans Studio** (fermé depuis le plantage du 11/12). Types vérifiés. À essayer avant le premier rush.

## Principe
- Uniquement dans la place privée de test, en mode Play. `tournage.luau` n'est pas synchronisé par Rojo : il n'entre jamais dans le jeu.
- L'utilisateur donne son accord avant chaque séance : filmer occupe l'écran et la mémoire (8 Go).
- Image couchée : la caméra tourne de 90°, l'écran 1920 × 1080 donne donc un vrai 1080 × 1920 ; `"pivoter": true` au montage.
  L'interface du jeu ne peut pas être filmée ainsi : la prendre droite, puis recadrer (perte de netteté) ou l'afficher en format téléphone.

## Les deux pupitres
| Besoin | Commande |
|---|---|
| Caméras, lumières, menus cachés | vue client : `ReplicatedStorage.Tournage:Invoke(...)` (mode d'emploi en tête de `tournage.luau`) |
| Créatures, œufs, mutations, montures, poursuites | vue serveur : commandes `StudioTest` déjà existantes |

## Mise en scène par sujet
| Sujet | Préparer (StudioTest) | Filmer (Tournage) |
|---|---|---|
| Dragons, lézards | `fillBase`, `dragon "Voltrave=Normal"` | orbite basse, lumière `dore` |
| Mutations | `mutShowcase "Espece"` | même `approche` pour chaque dragon, coupe sur le même cadre |
| Éclosion | `egg`, incuber, `ripen` ; ou `tools/studio/eclosion_test.luau` | `cinematique` (caméra du jeu) |
| Poursuite | `voleur "3=1=200"` (personnage de test) ou joueur réel ; `chase` pour l'état | `suivi`, décalage `{0,5,-14}` (de face), `tremble` 0,4 |
| Montures | `ride "Espece=Course"` | `suivi` de profil `{14,3,0}`, au ras du sol |
| Fusion | deux `dragon` identiques, station | `cinematique` |
| Biomes 1 à 3 | aucun | `trajet` dans l'axe du chemin, lumière par lieu |
| Bases, vortex | base vide puis `fillBase` ; `tools/studio/vortex_stades.luau` | même `orbite` avant et après |

## Séance type
1. Accord de l'utilisateur ; fermer les programmes lourds **qu'il choisit** ; ouvrir la place privée, lancer Play.
2. `Invoke("preparer", { vertical = true })`, puis `Invoke("etat")` : noter la taille de l'écran.
3. Trois prises par plan, 2 s de marge avant et après. Nom : `06_P03_prise2.mp4`.
4. Refaire une prise sous l'éclairage réel du jeu si un éclairage spécial change l'apparence.
5. `Invoke("fin")`, arrêter Play **sans enregistrer** la place.

## À vérifier au premier essai
Netteté et fluidité de l'enregistreur, redressement de l'image, cinématiques couchées, retour complet à la normale après `fin`,
mémoire disponible.
