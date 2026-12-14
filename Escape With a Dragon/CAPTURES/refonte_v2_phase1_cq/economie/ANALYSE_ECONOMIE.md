# Analyse économique (contrôle qualité phase 1, §2)

**Statut : DIAGNOSTIC + PROPOSITIONS. Aucune valeur du jeu n'a été modifiée.**
Sources : `TABLEAUX_ECONOMIE.md` et `revenus_par_espece.csv` (tableaux tirés du vrai code, `tools/eco_tableaux.luau`),
simulations `sim/` (`tools/analyse_cq_eco.luau`, agrégat `sim/AGREGAT.md` par `tools/agreger_eco.py`).
Les simulations sont des modèles : elles reprennent les formules du jeu, mais pas tout ce qu'un vrai joueur fait.

## 1. Les six constats : problème du jeu ou limite du simulateur ?

| Constat | Verdict | Explication |
|---|---|---|
| **24 dragons en 30 min** | **Comportement du jeu, voulu mais trop rapide en fin de début** | 3 couveuses, 15 s d'incubation (Commun Petit), un aller-retour d'environ 60 s au biome 1 : environ 1 dragon par minute. C'est le « départ rapide » voulu. Le vrai défaut est ailleurs : ces dragons du biome 1 valent 37 à 60 pièces/min et deviennent inutiles dès le biome 3. |
| **Nombre de dragons bloqué à 24** | **Limite du simulateur** | Le simulateur arrête de compter au-delà de 24 (« le surplus ne produit jamais »). Le jeu n'a **aucun plafond d'inventaire**. Conséquence réelle : un joueur peut accumuler des centaines de dragons sans usage. Seuls 21 produisent, la fusion (2 → 1) est le seul débouché. La taille de la sauvegarde grandit sans limite : **risque à traiter** (plafond affiché, ou stockage compressé). |
| **46 Renaissances en 50 h** | **Problème du jeu (confirmé par 100 graines × 4 profils)** | Le prix des Renaissances tend vers ×1,15 par Renaissance (R24 = 38 B), alors que le revenu est multiplié par ×2,5 à ×2,9 à chaque nouveau biome, puis encore par +50 % à chaque Renaissance. Après le biome 12 (vers 10 h), une Renaissance coûte moins d'une heure de revenu. 34 de ces 46 Renaissances n'apportent **aucun** stade visuel nouveau. |
| **Améliorations presque gratuites** | **Problème du jeu, en partie** | Les prix sont fixes et exponentiels (×1,5 à ×1,9), mais ne suivent pas le revenu. Exemple : Vitesse au maximum = 553 M au total, soit ~20 s de revenu à 25 h (1,6 B/min). Chance de Roll (28 B) et Force (1,5 T) gardent de l'intérêt plus longtemps. Les améliorations **ne sont pas réinitialisées** par la Renaissance : une fois achetées, elles ne servent plus d'objectif. |
| **Revenus de plusieurs milliards par minute** | **Problème du jeu** | Produit de multiplicateurs : rareté (×1 à ×162 000 entre Commun et Primordial), niveau 30 (×4,5), Valeur des orbes, +50 % par Renaissance (×24 à R46), Index, mutations. Rien ne freine la combinaison. Ce n'est pas grave en soi (les jeux du genre affichent de grands nombres), mais **le prix de ce qui reste à acheter** ne suit pas. |
| **Seulement 12 stades visuels** | **Problème de conception** | 12 vortex (R0 à R11), puis une simple intensification. Avec 46 Renaissances en 50 h, le joueur passe le stade 12 vers 12 h et n'a plus de récompense visible ensuite. |

### Autres défauts trouvés en chemin (vrais défauts du jeu)
- **Arrondi de la valeur d'orbe** : pour un dragon Commun, les tailles Moyen et Demi-grand donnent toutes les deux
  ×1,17, et Gros ×1,67 au lieu de ×1,8. La valeur est arrondie à l'entier **avant** d'être multipliée.
  Proposition : garder les décimales et arrondir seulement le crédit versé au joueur.
- **Goulot des lézards** : un lézard Commun dessert ~1,7 dragon. Le revenu réel est le minimum entre la production
  et le transport. En début de partie, acheter un lézard rapporte souvent plus qu'un dragon. C'est intéressant comme
  choix, mais aucun message ne l'explique au joueur.
- **Position de la dalle** : sans effet (seul le nombre d'emplacements compte). Ce n'est pas un défaut, mais il ne faut
  pas l'annoncer comme une stratégie.

## 2. Ce que demande le contrôle qualité, et comment on y répond
- « Ne pas seulement augmenter les prix » : les modèles M5 et M6 ajoutent une **condition de jeu** (biome conquis) à la
  Renaissance, au lieu de rendre l'argent plus rare.
- « Progression initiale rapide » : les 30 premières minutes ne changent dans aucun modèle (R1 vers 30 à 60 min).
- « Chaque dragon garde un intérêt » : voir §4 (Index par biome, fusions, dragons « gardiens d'emplacement »).
- Tableau complet revenus et coûts, dragons et lézards : `TABLEAUX_ECONOMIE.md`, `revenus_par_espece.csv` (93 espèces).

## 3. Comparaison des modèles
Simulations : M0 = 100 graines × 4 profils ; M1, M3, M4, M5, M6 = 50 graines × 3 profils (base, prudent, occasionnel).
Valeurs : médianes. « Attente » = plus longue période sans rien d'utile à acheter ou à faire (minutes). Détail : `sim/AGREGAT.md`.

| Modèle | Ce qui change | R à 2 h | R à 10 h | R à 25 h | R à 50 h | Attente max à 50 h (base / prudent) |
|---|---|---|---|---|---|---|
| **M0 actuel** | — | 2 | 9 | 22 | **45** | 58 / 46 min |
| M1 Renaissance ×1,6 | prix ×1,6 par Renaissance, au lieu de tendre vers ×1,15 | 2 | 7 | 12 | 14 | **164 / 161 min** |
| M3 stades ×3 | prix ×3 minimum, décroissance 0,8 | 2 | 7 | 11 | 13 | **172 / 169 min** |
| M4 bonus réduit | ×1,6 + bonus +25 % au lieu de +50 % + emplacements plus chers | 2 | 7 | 11 | 14 | **172 / 169 min** |
| M5 stades = biomes | condition « biome R+2 conquis » + prix ×1,6 + étoiles (×2,5) après R11 | 3 | 7,5 | 12 | 14 | **176 / 161 min** |
| M6 biomes, prix actuels | seulement la condition « biome R+2 conquis » | 3 | 9 | 22 | 45 | 60 / 57 min |

Profil « occasionnel » : même tendance (M0 32 R à 50 h ; M1 à M5 entre 15 et 17 R, avec une attente de 68 à 71 min).

### Ce que montrent les simulations
1. **Augmenter les prix ne suffit pas** (M1, M3, M4, M5). Cela ramène bien le nombre de Renaissances à 12–15 en 50 h,
   ce qui colle aux 12 stades. Mais cela crée des **attentes de près de 3 heures** sans objectif, ce que le contrôle
   qualité interdit (« sans longues périodes vides »).
2. **La condition de biome seule** (M6) donne un vrai objectif de jeu aux 12 premiers stades. Le joueur conquiert les biomes
   plus tôt (biome 5 dès 30 min au lieu du biome 1), sans aucune attente supplémentaire. Elle ne freine pas la fin de
   partie : après le biome 12, le rythme redevient celui de M0.
3. **Aucun modèle testé ne remplit toutes les conditions.** Il faut combiner :
   - pour les stades 1 à 12, la condition de biome de M6 avec les prix actuels (début rapide, accomplissements nets) ;
   - après le stade 12, **des objectifs qui ne sont pas de l'argent** : collection par biome, mutations, fusions,
     améliorations restantes. Ils occupent le temps que M1 à M5 laissent vide.
   Le simulateur ne sait pas encore jouer ces objectifs (collection, fusions) : ce modèle combiné (« M7 ») **n'est pas
   simulé**. Il faut d'abord écrire ces règles, puis les simuler, avant toute décision chiffrée.

### Avantages et inconvénients
| Modèle | Avantages | Inconvénients |
|---|---|---|
| M0 | début rapide, jamais bloqué | 34 Renaissances sans nouveau stade, revenus démesurés, améliorations vite finies |
| M1 / M3 | nombre de Renaissances ≈ nombre de stades | attentes de près de 3 h, monotonie (attendre l'argent) |
| M4 | revenus plus raisonnables | mêmes attentes, progression plus lente partout |
| M5 | stades liés aux biomes, étoiles ensuite | attentes de près de 3 h après le stade 12 |
| M6 | objectifs de jeu, aucune attente ajoutée, prix inchangés | ne règle pas la fin de partie |
| M7 (proposé, non simulé) | combine M6 et des objectifs variés | demande de nouvelles règles, à simuler d'abord |


## 4. Garder un intérêt à chaque dragon (propositions, rien d'appliqué)
1. **Index par biome** : compléter les espèces d'un biome donne un bonus permanent modeste (+5 %) et compte pour les
   conditions de stade (voir `rebirth/PROPOSITION_REBIRTH.md`).
2. **Fusion** déjà existante : la mettre en avant pour les dragons en surplus (conseil de l'assistance quand le joueur
   a plus de dragons que d'emplacements).
3. **Plafond d'inventaire affiché** (par exemple 200), avec un message clair, pour protéger la sauvegarde.
4. **Corriger l'arrondi** pour que la taille de l'œuf compte vraiment chez les petites raretés.
