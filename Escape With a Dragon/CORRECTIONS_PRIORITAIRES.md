# Corrections prioritaires du propriétaire (2026-12-16 nuit)

Texte de la demande : `GAME_DESIGN.md` §0. Dépendances du vol : `VOL_ET_POURSUITES_AERIENNES.md`.

| # | Correction | Statut | Responsable |
|---|---|---|---|
| 1 | Entraînement de Force du personnage, station devant chaque base, gratuit et illimité | en cours | agent « Force » |
| 2 | Zone des bases et village compacts (biomes inchangés) | en cours | agent « Village et carte » |
| 3 | Défauts de la carte + récupération automatique des chutes | relevé fait (ci-dessous), corrections en cours | agent « Village et carte » |
| 4 | Vrai vol en monture | en cours | agent « Vol » |
| 5 | Œufs et poursuites aériennes | après le vol et la carte (dépendances D6 à D9) | agent « Vol », ensuite |

## Relevé de la carte dans Studio (place v233, partie de test, journal uniquement)
Mesures automatiques sur le monde construit en jeu (`workspace.Monde`). Studio en arrière-plan : aucune image.

### Sol et bords
- **Trous dans le sol** : 10 046 rayons verticaux (village tous les 8 studs, couloir des 12 biomes tous les 10 studs),
  surfaces solides seulement : **0 trou**.
- **Bords** : 396 points le long des deux flancs des 12 biomes, du fond du biome 12 et des bords du village : partout
  un mur ou une pente d'au moins 20 studs. Au-delà des flancs des biomes et du fond : **vide** (aucun sol). Au-delà
  du village : collines (sol à 50-70 studs).
- Hauteur de destruction des pièces tombées : −500. **Aucune récupération du joueur** n'existe aujourd'hui.
- Conclusion : une chute hors carte passe par-dessus les murs (saut sur un décor, plané de monture, futur vol). Il
  faut un plafond et des limites invisibles au-dessus des murs, plus une récupération automatique.

### Éléments décalés par rapport au sol (pied de l'objet au-dessus du sol sous toute son emprise)
Décors volontaires, à **conserver** : îles célestes du biome 9 (`ile_grande`, 43 studs), rochers flottants du
biome 7 (`roc_flottant`, 41 studs), îles et cascades suspendues autour du village, nuages.

À vérifier puis corriger s'ils sont involontaires :
| Biome | Élément | Écart | Remarque |
|---|---|---|---|
| 10, 11, 12 | `Porte` (solide) à (0, 34, z) | 31 studs | portes d'entrée des biomes 10-12 : linteau sans appui ? |
| 1 à 9 + village | `U_PanneauN` à (0, 31, z) | 27 studs | panneaux d'entrée de biome : accrochés à rien ? |
| 3 | `strate3_1` à x = −103 | 8,5 studs | strate de falaise décollée |
| 3 | `strate3_0`, cactus à x = −97 / −104 | 3,1 à 3,4 studs | |
| 5, 8 | `strate5_1`, `strate8_1` à x = ±103 | 2 à 2,8 studs | |
| 2 | `geant`, `geant2` à x = 97 | 1,6 à 2,2 studs | |
| 3, 6, 2, 1 | colonne de sable, orgues de basalte, champignon rouge, arbre clair (x = ±97) | 1,6 à 2,3 studs | |
| village | `BanniereLiseré`, arches de l'allée, panneaux de classement | 3 à 15 studs | probablement accrochés à des poteaux : à vérifier |

Aucune pièce SOLIDE isolée en l'air dans le couloir de jeu (6 855 pièces testées).
