# Escape With a Dragon : rapport de contrôle qualité de la phase 7

Date : 11 décembre 2026. Statut : **en attente de validation**. Phase 8 non commencée. Rien n'est publié, le jeu
principal n'a pas été modifié ; tout est dans la place privée de test.

## 1. Vidéos
| Fichier | Durée | Contenu |
|---|---|---|
| phase7_1_huit_mutations.mp4 | 53 s | vue d'ensemble, puis un gros plan par mutation avec ses statistiques |
| phase7_2_cinematique_fusion.mp4 | 28 s | menu, choix des deux dragons, aperçu, double confirmation, cinématique entière |
| phase7_3_poursuite_et_depot.mp4 | 1 min 54 | vol au biome 7, fuite jusqu'au village, retour à la base, dépôt |
| phase7_4_trois_compagnons.mp4 | 32 s | les trois compagnons actifs, un gros plan chacun, puis ils suivent le joueur |
| phase7_5_quatre_bases.mp4 | 1 min 18 | vue d'ensemble, chaque base, puis gros plans des dragons |

Conditions de tournage :
- Studio filmait en arrière-plan : 9 à 30 images par seconde selon les plans. Ces vidéos ne mesurent pas la fluidité du jeu.
- Poursuite : la vitesse du joueur a été réglée entre 18 et 26 studs/s pour garder le gardien à l'image.
- Poursuite : mon script de marche s'est bloqué sur la clôture de la base. J'ai replacé le joueur dans sa base avec le
  même œuf avant de filmer le dépôt. Une première prise, sans coupure, avait réussi le trajet entier, mais un lampadaire
  cachait le dépôt.
- Quatre bases : les bases 2 à 4 sont remplies par une commande de test, pas par de vrais joueurs.

## 2. Fonctionnalités réalisées
- 93 dragons et 60 lézards avec leur propre modèle.
- 8 mutations avec matière et accessoire 3D.
- Fusion : deux dragons de même espèce et même mutation donnent la mutation supérieure, dans une station de chaque base.
- 5 selles : Cuir, Voltige, Ondine, Course, Royale.
- 3 compagnons au maximum, avec un bonus de force, de vitesse ou de chance.
- Bonus de l'Index.
- Gardiens : un seul poursuit chaque joueur, celui de l'œuf transporté. Il abandonne à l'entrée du village.
- L'œuf doit être rapporté et posé dans un incubateur de sa propre base.

| Mutation | Production | Vitesse de vol | Puissance |
|---|---|---|---|
| Normal | ×1 | ×1 | +0 |
| Or | ×1,5 | ×1,05 | +5 |
| Diamant | ×2 | ×1,10 | +10 |
| Arc-en-ciel | ×3 | ×1,15 | +15 |
| Radioactif | ×4 | ×1,20 | +20 |
| Galactique | ×6 | ×1,25 | +30 |
| Spectral | ×8 | ×1,30 | +40 |
| Astral | ×12 | ×1,40 | +50 |

## 3. Corrections faites pendant le tournage
1. Un œuf posé dans un incubateur était invisible. Il apparaît maintenant sous la cloche et disparaît à l'éclosion.
2. Les aperçus du menu Fusion restaient vides environ une seconde après « Chargement… ». L'indicateur reste maintenant
   affiché jusqu'à l'apparition du dragon.
3. Le dernier plan de la fusion est plus rapproché du dragon obtenu.

## 4. Nouvelles valeurs du Rebirth (provisoires)
Formule du prix quand on a déjà fait r Rebirths : 25 000 × produit, pour i de 0 à r − 1, de (1,15 + 5,85 × 0,76^i).

| Rebirth | 1er | 2e | 3e | 6e | 11e | 21e | 51e |
|---|---|---|---|---|---|---|---|
| Nouveau prix | **25 000** | 175 000 | 979 k | 51,1 M | 1,82 B | 23,7 B | 1,71 T |
| Ancien prix | 15 000 | 150 000 | 1,12 M | 101 M | 4,07 B | 41,1 B | 2,83 T |

- Emplacements de dragons exigés : 6 + 2 par Rebirth déjà fait, 21 au maximum.
- But : supprimer la marche entre le 2e et le 3e Rebirth. Dans les simulations, le pire saut des temps médians passe de
  ×2,4 à ×1,65.
- Temps simulés d'un joueur actif sans achat : 1er à 0,4 h, 5e à 4,9 h, 10e à 17 h, 50e à 89 h, biome 12 à 51,5 h.

## 5. Résultats des tests
- Tests automatiques : 704 vérifications réussies, aucun échec.
- Poursuite à pied depuis le biome 7, deux fois : 1 gardien au maximum, 0 au village, œuf gardé.
- Dépôt : refusé dans la base d'un voisin, accepté dans la sienne.
- Capture à l'arrêt sur une grande monture : attrapé en 1,4 s, chute de la monture.
- 4e compagnon refusé.
- Œufs en incubation toujours visibles après reconnexion ; éclosion de deux œufs réussie.
- Quatre bases pleines (84 dragons, 40 lézards) sur ce PC, fenêtre au premier plan : environ 59 images par seconde en
  médiane, avec des ralentissements (10 % des images prennent 44 ms ou plus). Temps des scripts réduit de 2,03 à 1,25 ms.

## 6. Problèmes restants
- Deux voleurs dans le même biome : il n'y a qu'un corps de gardien par biome, ils sont donc poursuivis l'un après l'autre.
- Rien n'est testé à plusieurs joueurs, ni sur téléphone, tablette, console ou manette réels.
- Rebirth : selon le hasard de la partie, l'écart avant le 3e peut encore être ×2,97. Un joueur qui achète tout avant de
  renaître attend 5,3 h avant le 2e.
- À l'arrêt, les grandes ailes cachent un peu le cavalier. Au changement de monture, le cavalier est seul environ 1 s.
- Un message d'erreur ancien dans la console (ressource 203785492), sans effet visible.
- Tripo : compte non connecté, solde illisible. Aucune génération lancée, aucun crédit dépensé pour le 2e essai. Droits
  commerciaux non confirmés, aucun modèle Tripo dans le jeu.

## 7. À vérifier dans Roblox Studio
1. Voler un œuf loin, rejoindre le village, vérifier que le gardien abandonne, puis poser l'œuf dans sa base.
2. Regarder les œufs sous la cloche de chaque incubateur.
3. Fusionner deux dragons identiques à la station de sa base.
4. Équiper trois compagnons, puis tenter un quatrième.
5. Essayer les cinq selles et juger la taille des montures.
6. Juger la lisibilité des huit mutations.
7. Dire si 25 000 convient pour le premier Rebirth.

## 8. Différences avec les maquettes et les vidéos de référence
- Les dragons gardent un style à facettes, moins détaillé que les vidéos de référence.
- Les nids sont encore de simples plateformes rondes et les décors de biomes restent à enrichir.
- Les étiquettes des compagnons et du gardien se chevauchent parfois pendant la poursuite.
