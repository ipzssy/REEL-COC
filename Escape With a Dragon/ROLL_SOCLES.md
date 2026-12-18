# ROLL SUR SOCLES 3D (2026-12-18 nuit, corrections groupées) — PROVISOIRE, À FAIRE VALIDER

Remplace le Roll gratuit dans une grande fenêtre + adoption payante. Place privée V307 (rien publié). V302 reste le
point de restauration.

## Règles
- **Socles** : 1 gratuit, achat jusqu'à 5 sur le panneau « Progression » (amélioration `RollSlots`, en pièces du jeu).
  Les 5 places existent dès le départ dans chaque base (colonne locale x ≈ 33,6), la base n'est pas agrandie.
  Chaque socle acheté apparaît dans la base, visible de tous (attribut de base `SoclesRoll`).
- **Chance** : amélioration INDÉPENDANTE (`RollLuck`), dès le début, appliquée à tous les socles. Affichée
  « ×1,08 » par niveau (multiplicateur sur les raretés). Les deux améliorations sont côte à côte sur le panneau.
- **Lancement** : un seul bouton active TOUS les socles ; chaque socle tire indépendamment ; révélation simultanée.
  Prix total affiché sur le bouton avant de lancer (« LANCER 5× · 1,25 K »). Jamais de Robux, aucun achat aléatoire payant.
- **Doublons** : au-delà de 10 exemplaires d'une espèce, le lézard est converti en pièces (50 % du prix d'un socle).
- Premier lancement d'un nouveau joueur : un Commun garanti (comme avant).

## Valeurs (GameConfig.Roll, PROVISOIRES)
| Valeur | Réglage | Pourquoi |
|---|---|---|
| Prix d'un socle par lancement | 250 × (1 + Renaissances) | = prix de l'ancienne adoption d'un Commun : le tutoriel garde la même dépense |
| Délai entre deux lancements | 4 s | durée de l'animation |
| Socles de Roll | 1 500, croissance ×5, 4 achats (2 > 3 > 4 > 5) | 1 500 · 7 500 · 37 500 · 187 500 |
| Chance | 400, croissance ×1,7, 30 niveaux, +0,08 par niveau | ×1,08 > ×1,16 … ×3,4 |

## Écran et animation (Controllers/SoclesFx)
Autels draconiques en pièces Roblox (modèle original) : base et fût de pierre, plateau, 4 griffes, tête de dragon
sculptée aux yeux lumineux et cornes, 8 runes, 3 cristaux, lumière. Déroulé : socles qui s'illuminent → silhouettes
noires → vrais modèles animés → runes et cristaux à la couleur de la rareté → informations au-dessus (nom, rareté,
probabilité réelle, valeur, orbes, vitesse, mutation ou doublon). Le joueur reste libre de tourner autour ; le bouton
devient « PASSER » pendant l'animation. Effets des rares coupés avec le réglage graphique « sans effets ».
Carte en bas à droite près des socles : socles x / 5, chance, probabilités réelles par rareté (actualisées après un
achat de chance), bouton LANCER / PASSER, derniers résultats. Invite E / bouton X sur le premier socle.

## Migration
Les anciens tirages gratuits non adoptés sont effacés (ils n'avaient rien coûté). Les niveaux `RollSlots` déjà
achetés deviennent des socles tels quels (même plafond 5) : aucune compensation nécessaire. Chance, lézards, argent :
inchangés (`RollSocles.migrerResultats`, test `tests/rollsocles.spec`).

## Vérifié dans Studio (V307)
1 socle, achat du 2e, chance avec 2 socles, lancement à 5 socles (5 tirages, couleurs de rareté), achat au-delà du
maximum refusé, sauvegarde après reconnexion (5 socles, chance 1, 9 lézards). **Non vu à l'écran** : les panneaux
d'informations au-dessus des lézards (actifs et dimensionnés selon le moteur, mais l'outil de capture n'affiche aucun
panneau flottant, même un panneau de test) — à vérifier par le propriétaire.
Captures : `CAPTURES/2026-12-18_corrections_groupees/`.

## Retours V307 (V309)
Autel médiéval (plus d'anneau lumineux), lézards plus grands, informations sur une plaque tournée vers la caméra,
carte parchemin cohérente avec les menus, probabilités repliées (bouton « ◀ Probabilités », ouverture à gauche).
