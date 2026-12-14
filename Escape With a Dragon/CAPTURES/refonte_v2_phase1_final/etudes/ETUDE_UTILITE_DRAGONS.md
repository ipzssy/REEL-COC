# Utilité des dragons communs et des anciennes espèces (CQ final phase 1, §3)

**Étude seulement : aucune de ces propositions n'est appliquée dans le jeu.** Chiffres tirés des catalogues réels
(`DRAGON_DATABASE.json`, `MUTATIONS.json`) et du simulateur ; tableau détaillé : `rentabilite_ameliorations_individuelles.csv`.

## Le problème mesuré
Un dragon Commun produit environ **38 pièces/min**, un Primordial **5,9 millions/min** (rareté ×162 000). Dès qu'un
joueur pose des dragons de rareté supérieure, les anciens ne produisent plus rien d'utile : dans les simulations, un
joueur garde ses 21 à 24 meilleurs dragons et tous les autres ne servent plus. Le jeu actuel n'a que deux usages pour
eux : la fusion (2 dragons de même espèce et même mutation → mutation suivante) et l'Index.

## Pistes étudiées
| Piste | Ce que ça apporte | Coût / risque | Avis |
|---|---|---|---|
| **Fusions** (existe) | Deux doublons deviennent une mutation supérieure (Or ×1,5 → … Astral ×12). Dans M7, le simulateur fusionne les doublons : de 5 à 40 fusions en 50 h selon le profil (voir ../economie_m7/COMPARAISON_ECONOMIQUE.md). | Aucun nouveau système. | **Garder, mettre en avant** : un doublon Commun n'est plus un déchet. |
| **Collections par biome** (M7) | Compléter les espèces d'un biome donne un bonus permanent (+5 % simulé) et compte pour la maîtrise. Les biomes faciles ont 11 à 12 espèces, dont beaucoup de Communs : ils deviennent utiles. | Les biomes à 2–4 espèces (Céleste, Corrompu, Néant) dépendent de raretés très rares : **ne jamais exiger une collection complète** pour avancer (seulement un bonus). | **Retenir** comme objectif de maîtrise facultatif. |
| **Capacités propres aux espèces** | Un petit effet par espèce (ex. : +x % de vitesse des lézards, incubation plus courte, orbe bonus). Un Commun posé garde un rôle. | 93 espèces à équilibrer, interface à prévoir. | À étudier en phase dédiée, en commençant par une capacité par **famille** plutôt que par espèce. |
| **Arène** | Les combats utilisent la puissance et le niveau, pas la production : un Commun bien amélioré reste jouable. | Système de combat encore à concevoir et à équilibrer. | Bonne piste, mais **après** la refonte graphique. |
| **Compagnon** | Existe déjà (3 compagnons, bonus réels plafonnés). Un compagnon donne une statistique, pas de la production : la rareté compte moins. | Faible. | **Garder**, afficher clairement que tout dragon peut servir. |
| **Améliorations individuelles** | Niveau 1 → 2 rentabilisé en 9 min (Commun) à 2 min (Primordial). Mais au niveau 29 → 30 : 41 000 à 160 000 min. | Le coût monte ×1,42 par niveau alors que le gain reste +12 % de la valeur de base : au-delà du niveau 10 environ, plus aucune rareté ne rentabilise. | **Défaut à corriger** : rendre la courbe moins raide (×1,25 à ×1,3) ou faire progresser le gain. Valeurs à simuler, non fixées. |

## Ce qui a été corrigé dans ce lot
- **Arrondi prématuré de la valeur d'orbe** : la valeur gardait seulement l'entier, ce qui écrasait la taille chez les
  petites raretés (Moyen et Demi-grand = ×1,17 tous les deux chez un Commun, Gros ×1,67 au lieu de ×1,8). Désormais
  la valeur garde ses décimales ; seul le crédit versé au joueur est arrondi, et le reste (< 1 pièce) passe à la vente
  suivante. Testé : les 5 tailles sont strictement croissantes et Gros vaut exactement ×1,8.
- **Multiplicateurs combinés vérifiés** : valeur d'orbe = production de base × rareté × mutation × taille ×
  (1 + puissance/100) × (1 + 0,12 × (niveau − 1)) ; à la vente × (1 + Valeur des orbes) × (1 + 0,5 × Renaissances) ×
  (1 + amis) × (1 + Index argent) × (1 + Index production) ; la nuit, trajet divisé par 2. Le serveur
  (`ProductionService` + `Session.sellMultiplier`) et l'affichage (`Donnees.vue` + `multiplicateurVente`) utilisent
  la même chaîne, **sans double comptage**. Remarque : l'Index « production » est appliqué à la vente, pas au trajet :
  le nom peut tromper, à clarifier dans l'interface.
- **Indicateur « Lézards débordés »** : sous le compteur de pièces, une étiquette orange (« presque saturés », moins de
  15 % de marge) ou rouge (« débordés ») apparaît quand le débit des lézards actifs ne suit plus la production des
  dragons (nuit comprise). Même formule que le serveur (`LizardService.throughput`).
