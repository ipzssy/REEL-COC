# Comparatif des poursuites (contrôle qualité phase 1, §1)

**Statut : MESURES RÉELLES dans Studio (place privée de test). La règle « porte ×1,2 » n'est PAS appliquée au jeu :
elle est activée seulement pendant les essais (`workspace.RegleGardien`). Décision à prendre par vous.**

## Méthode
- Commande `StudioTest campagne` (`StudioTestHook.luau`) : un vrai personnage de Studio, de vrais gardiens, de vrais œufs
  ramassés par le serveur. Le personnage est déplacé par `Humanoid:MoveTo` (pas un humain au clavier).
- Pour chaque essai : profil (Vitesse, Force, entraînement), taille d'œuf, biome, nid, trajectoire, règle.
- Mesures : échappé ou attrapé (et où), durée, distance minimale au gardien, blocages (moins de 2 studs en 2 s).
- **Campagne A** : 240 essais (P0–P3 × 5 tailles × 12 biomes, nid 3, centre) → `campagne_A_matrice.csv`.
- **Campagne B** : 276 essais (nids 1 et 2, trajectoires bord et zigzag, 2e répétition, profils intermédiaires,
  règle actuelle pour comparer) → `campagne_B_matrice.csv`.
- **516 essais, 0 blocage.**

Profils : P0 = débutant (V0 F0 E0, 18 studs/s) · P1 = V5 F5 E1 (21,25) · I1 = V8 F10 E3 (23,55) · I2 = V11 F14 E4 (25,6)
· P2 = V15 F20 E6 (28,5) · P3 = V30 F50 E12 (39). Gardien du biome b : 14 + 1,5 × (b − 1), de 14 à 30,5 studs/s.

## 1. Dernier biome réussi d'affilée (nid 3, centre, règle « porte ×1,2 »)

| Profil (vitesse libre) | Petit | Moyen | Demi-grand | Grand | Gros |
|---|---|---|---|---|---|
| P0 (18) | 4 | 4 | 3 | 2 | 1 |
| P1 (21,25) | 6 | 6 | 5 | 5 | 3 |
| I1 (23,55) | — | 7 | — | 6 | — |
| I2 (25,6) | — | 9 | — | 7 | — |
| P2 (28,5) | 12 * | 11 | 10 | 9 | 8 |
| P3 (39) | 12 | 12 | 12 | 12 | 12 |

\* P2 Petit au biome 12 est un cas limite : réussi au nid 3 (distance minimale 45), raté aux nids 1 et 2.

**Règle observée** : on s'échappe du biome b si la vitesse **en portant l'œuf** est au moins égale à
« vitesse du gardien − 1,5 » environ. Exemples : P0 Moyen 17,05 passe le biome 4 (gardien 18,5), pas le 5 (20) ;
I2 Moyen 24,72 passe le 9 (26), pas le 10 (27,5) ; P2 Gros 24,4 passe le 8 (24,5), pas le 9 (26).

## 2. Ce que la règle actuelle fait, et pourquoi elle est fautive

| Essai | Règle actuelle | Porte ×1,2 |
|---|---|---|
| Débutant P0, petit œuf | **les 12 biomes réussis** (le gardien hors de son biome ne court qu'à 0,9 × la vitesse du porteur) | biomes 1 à 4 |
| Débutant P0, gros œuf | biome 1 seulement | biome 1 seulement |
| P2, petit œuf | 12 biomes | 12 biomes (cas limite) |
| P2, gros œuf | biomes 1 à 8 | biomes 1 à 8 |

La règle actuelle laisse un joueur neuf voler les œufs du biome 12 avec un petit œuf : c'est le défaut confirmé.
La règle « porte » corrige ce cas sans rien changer pour les gros œufs.

## 3. Réponses aux questions du contrôle qualité
- **Les gardiens deviennent-ils inévitables ?** Non, pas pour un joueur qui progresse. Chaque palier de vitesse ouvre
  1 à 2 biomes de plus (18 → 4, 21 → 6, 23,5 → 7, 25,6 → 9, 28,5 → 11, 39 → 12). La progression est régulière :
  il n'y a plus de saut brutal entre P1 et P2 (les profils I1 et I2 se placent entre les deux).
  **Limite** : au **nid 1** (le plus proche du gardien), P1 est attrapé en 3 à 5 s dans son biome dès le biome 5, et P2
  dès le biome 10. Ce nid demande donc nettement plus de vitesse : c'est un choix de risque, pas un mur, car les nids 2
  et 3 restent possibles.
- **La vitesse est-elle utile ?** Oui, c'est le facteur principal (voir tableau 1).
- **La force est-elle utile ?** Oui. Elle réduit le ralentissement de l'œuf : Gros à ×0,53 de la vitesse pour P0, ×0,86
  pour P2, ×0,91 pour P3. Entre Petit et Gros, P2 perd 4 biomes ; P3 n'en perd aucun.
- **Trajectoires** : longer le bord donne le même résultat que le centre. Le zigzag fait perdre environ 1 biome (P1 : 6 → 5,
  P2 : 11 → 10). La distance comptant, il vaut mieux courir droit.
- **Répétitions** : les 2e passages de P0, P1 et P2 (œuf Moyen) donnent exactement les mêmes résultats, à 1 s près.
  Les mesures sont donc reproductibles. Les seules variations apparaissent dans les cas limites (écart de moins de 1 stud/s).
- **Obstacles** : 1 seul objet solide dans le chemin (`Biome09.Nuage`, au bord, négligeable). La roche du biome 6
  (`Biome06.Roche`) était au bord exact du chemin (x = −38,6, rayon 2,85). **Corrigée** dans `WorldBuilder.luau` : elle
  est poussée vers l'extérieur (x ≈ −50,6). À vérifier dans Studio après synchronisation.
- **Écart entre le ralentissement théorique et la vitesse mesurée** : il n'y en a pas. Les 5 vitesses mesurées suivent la
  formule au centième (Petit 18,00, Moyen 17,05, Demi-grand 15,17, Grand 12,64, Gros 9,49 pour P0). Le « ×0,975 » cité
  auparavant pour le petit œuf avait été mesuré **avec un lézard explorateur** (bonus de 5,18 %, réduit de moitié quand
  on porte un œuf). Sans explorateur, un petit œuf (2 kg) ne ralentit pas : la force de départ en compense 2,5 kg.
  `REPRODUCTION_POURSUITE.md` est corrigé.

## 4. Recommandation (à valider)
Appliquer « porte ×1,2 » : elle supprime le défaut, garde la progression régulière et rend la force et la vitesse utiles.
Points à décider avec elle :
1. Garder le nid 1 aussi dangereux, ou ralentir un peu le réveil du gardien sur ce nid.
2. Afficher au joueur, avant de prendre un œuf, s'il a assez de vitesse pour ce biome (la règle du « gardien − 1,5 »
   est simple à calculer et à montrer).

## Limites de ces essais
- Le personnage est déplacé par le serveur : pas de réflexes humains, pas de sauts, pas de virages serrés.
- Un seul essai par case (2 pour l'œuf Moyen) : les cas limites mériteraient plus de répétitions.
- Pas de monture, pas de nuit (`AdminCycle = jour`), un seul joueur dans la partie.
