# Bases V3 : trois concepts de base compacte et vivante (CHANTIER 2)

**Statut : PROPOSITION, non validée.** Rendus Blender seulement : rien n'est branché dans le jeu, aucun fichier de `src/`,
de `GameConfig`, des JSON ni des 12 biomes n'a été modifié. Un rendu Blender ne prouve rien dans Roblox.

## Fichiers
| Fichier | Contenu |
|---|---|
| `planche_comparaison.png` | les 3 concepts côte à côte (vue 3/4 avec 6 emplacements) + plans 4 / 6 / 8 de chacun + vignette de la base actuelle |
| `planche_sanctuaire.png`, `planche_forteresse.png`, `planche_celeste.png` | pour un concept : vues 3/4 et plans légendés des 3 configurations |
| `rendus/<concept>_<n>_34.jpg` | vue 3/4 depuis la place (1600 × 900, EEVEE), n = 4, 6 ou 8 |
| `rendus/<concept>_<n>_dessus.jpg` | vue de dessus orthographique brute (1000 × 1000) |
| `rendus/<concept>_<n>_plan.json` | positions locales (x, z) de chaque élément, pour les plans et une future intégration |
| `plans/<concept>_<n>_plan.png` | les 9 plans légendés : tanières numérotées, collecteur (C), incubateur (I), station de Force (F), vente (V), entrée (E), flèches de production, des lézards et d'arrivée, emprise, échelle |
| `scripts/lib_bases.py` | bibliothèque commune (formes, matériaux, sol, ciel, caméras, rendu, dragon et lézard de référence) |
| `scripts/concept_sanctuaire.py`, `concept_forteresse.py`, `concept_celeste.py` | un script procédural par concept |
| `scripts/plans_annotes.py`, `scripts/planche.py` | légende des plans et planches (Python + Pillow) |
| `scripts/run_all.sh` | tout régénérer (9 rendus Blender l'un après l'autre, puis plans et planches) ; `sh scripts/run_all.sh rapide` pour un aperçu |

Commande d'un concept (toujours sans fenêtre, un seul Blender à la fois) :
`"C:/Program Files/Blender Foundation/Blender 4.5/blender.exe" -b -P scripts/concept_forteresse.py -- 6 rendus`
(ajouter `rapide` après le dossier pour un aperçu basse définition). Environ 1 à 2 minutes par configuration.

## Ce qui ne change pas : l'emprise réelle
- Parcelle de **110 × 110** (`Layout.BaseSize`), positions en repère local Roblox (x, z ; -z = devant, vers la place).
- Bande libre de **33** devant la parcelle (`Layout.FrontReserve`) ; la **station de Force existante** y reste, à sa place
  actuelle (`Layout.Local.Entrainement` = (-34, 0, -72)) : seul son habillage change dans chaque concept.
- Ouverture d'entrée de **44** (`Layout.GateHalf` = 22) conservée : les grandes montures passent.
- Les plans se lisent « vus depuis la place » : l'entrée est en bas, la gauche de l'image est le côté +x.

## Ce qui disparaît dans les trois concepts
Les 21 dalles carrées répétitives, la clôture blanche, l'entonnoir jaune et sa tornade d'anneaux. Les dragons ne sont plus
alignés sur une grille : chacun a **sa tanière**, orientée vers le collecteur, avec un chemin dédié.

## 1. Sanctuaire enchanté
Intention : une clairière sacrée, douce et vivante ; la base la plus « naturelle ». Lisière d'arbres (verts et cerisiers)
à la place de la clôture, haie fleurie devant, arbre-mère géant au fond comme repère visible de loin.
- **Tanières** : grottes moussues en fer à cheval (rochers empilés, arche de racines, nid de paille, champignons
  lumineux, éclats de cristal), disposées en couronne autour du collecteur, ouvertes vers lui.
- **Collecteur** : puits de lune. Vasque de pierre à l'eau lumineuse, 7 menhirs runiques (ouverts vers l'avant pour les
  lézards), cristal violet flottant entouré d'un halo, orbes qui flottent sur l'eau.
- **Incubateur** : nid de racines sur socle runique, œuf sous deux arches de racines croisées et une lanterne.
- **Station de Force** : cercle des menhirs, tronc à soulever entre deux menhirs runiques, pierres de trois tailles.
- Vie : bassin aux nénuphars, lucioles, fleurs, deux lézards (un porteur vers le comptoir-champignon).
- 4 / 6 / 8 : la couronne s'élargit (110° → 165° → 210°) et les grottes rétrécissent (diamètre 18 → 15 → 13).

## 2. Forteresse draconique
Intention : la base la plus « héroïque » et la plus lisible ; un château fort miniature dont on est le seigneur.
Remparts bas crénelés, 4 tours d'angle à toits rouges et bannières, porte fortifiée (deux tours à cornes d'or, poutre
haute portant un écu et des étendards, ouverture de 44 conservée).
- **Tanières** : alcôves voûtées creusées dans les remparts (arc de pierre, toit à deux pans, cornes dorées, écu,
  deux braseros de fer, lit de paille). Elles libèrent toute la cour.
- **Collecteur** : creuset-brasier. Grande coupe d'or martelé sur quatre pattes de dragon griffues, or en fusion, orbes,
  quatre poteaux de fer et chaînes, sur une estrade octogonale de braises.
- **Incubateur** : couveuse de forge. Foyer de braises, cage de fer forgé en dôme, hotte et cheminée, enclume, soufflet.
- **Station de Force** : cour d'armes. Sable, barre chargée de disques de fer, mannequin d'entraînement, poids.
- Vie : pelouses et jardinières fleuries, tonneaux, râteliers de lances, torches, statue d'or du dragon au fond (4 et 6).
- 4 / 6 / 8 : 2 alcôves au fond + 2 sur les côtés ; puis 2 + 4 ; puis 4 + 4 (la statue cède sa place à 8).

## 3. Royaume céleste
Intention : la base la plus « merveilleuse » et aérienne ; marbre blanc, or, bleu ciel, nuages, îlots flottants au loin.
Bordure de nuages à la place de la clôture, arche céleste dorée entre deux colonnes ailées.
- **Tanières** : pavillons ronds sur terrasses surélevées (colonnade, dôme ouvert à nervures d'or, cristal au sommet,
  coussin bleu, escalier vers le jardin, nuages sous la terrasse). La hauteur donne une hiérarchie visuelle.
- **Collecteur** : astrolabe solaire. Vasque d'eau dorée, faisceau de lumière, quatre colonnes ailées portant une sphère
  armillaire d'or autour d'un cœur solaire, orbes qui montent dans le faisceau.
- **Incubateur** : autel du soleil, œuf dans un berceau d'anneaux d'or devant un disque solaire rayonnant.
- **Station de Force** : arène des vents, colonnes surmontées de pierres flottantes, boules de marbre cerclées d'or.
- Vie : esplanade de marbre, arbres en fleurs, parterres, kiosque de vente à dôme bleu.
- 4 / 6 / 8 : 4 pavillons en arc au fond ; puis + 2 sur les côtés ; puis + 4 sur les côtés, sur des terrasses plus
  hautes au fond (5,5) qu'à l'avant (2).

## Comparaison rapide
| | Sanctuaire | Forteresse | Céleste |
|---|---|---|---|
| Lisibilité de loin | moyenne (arbres hauts) | **très bonne** (murs, tours) | bonne (blanc et or) |
| Place libre au centre | bonne | **la plus grande** (tanières dans les murs) | bonne |
| Identité draconique | faible (nature) | **forte** (cornes, braseros, statue) | moyenne |
| Cohérence avec la DA des icônes V2 (or martelé, fer, pierre, cuir) | moyenne | **la plus proche** | moyenne (or, marbre) |
| Variation par Rebirth (stades) | saisons, floraisons | bannières, toits, métaux | ciel, hauteur des terrasses |
| Coût estimé en pièces Roblox | élevé (beaucoup d'arbres) | moyen | moyen |
| Risque de collision ou de blocage | arbres et rochers près des tanières | murs (à vérifier avec les montures) | escaliers, terrasses |

## 4, 6 ou 8 emplacements : différences visibles
- **4** : chaque dragon est mis en valeur (tanières les plus grandes), beaucoup de place pour le décor ; risque de base
  « vide » si la progression se fait surtout par le nombre de dragons.
- **6** : meilleur équilibre visuel dans les trois concepts ; c'est la configuration des vues 3/4 principales.
- **8** : la couronne ou les murs se remplissent, les tanières rétrécissent (13 à 14 de diamètre) et les dragons doivent
  être réduits (échelle 0,55 à 0,68 du dragon de référence) ; encore lisible, mais c'est le maximum raisonnable sur
  110 × 110 sans perdre l'effet « tanière ».

## Impacts sur le gameplay et l'économie : QUESTIONS À DÉCIDER (rien n'a été modifié)
**Conflit avec une règle validée** : le cahier des charges et `CLAUDE.md` fixent **21 emplacements** ;
`GameConfig.Base.MaxProductionSlots = 21` est marqué « validé ». Passer à 4-8 demande d'abord l'accord écrit du propriétaire.
1. **Production totale** : avec 8 dragons au lieu de 21, la production maximale baisse d'environ 62 % (4 : -81 %) à dragons
   égaux. Faut-il multiplier la production par dragon (≈ ×2,6 pour 8, ×5,25 pour 4), ou accepter un rythme plus lent ?
2. **Achat d'emplacements** : `StartingProductionSlots = 2`, prix `150 × 1,55^(n-2)`, amélioration « Dragons producteurs »
   (`Max = 19`). Avec 4-8, il reste 2 à 6 achats : la courbe et les prix sont à refaire (sinon la progression est trop courte).
3. **Condition de Renaissance** : `RequiredSlotsBase = 6` + 2 par Renaissance (plafond 21) devient impossible au-delà
   d'une ou deux Renaissances. Remplacer par une autre preuve de progression (niveau des dragons, rareté, biome volé ?).
4. **Dragons en trop** : que deviennent les dragons au-delà des emplacements ? Réserve/étable, rotation, vente, fusion
   plus incitée ? La collection (Index) n'est pas touchée, mais la valeur d'un emplacement augmente beaucoup.
5. **Lézards** : `Lizards.MaxActiveSlots = 10` et `LizardSlots Max = 9` ont été pensés pour 21 dragons ; à revoir.
6. **Collecteur** : `MaxOrbsWaitingInCollector = 60` et la durée de trajet `BaseTripSeconds = 8` n'ont plus de sens si le
   vortex et l'entonnoir disparaissent : les orbes vont-elles directement de la tanière au collecteur (chemins orange des plans) ?
7. **Vortex de Rebirth** : il reste la signature du stade (`VortexStages`, identique pour tous). Proposition : le garder
   au-dessus du collecteur (au-dessus du cristal, du creuset ou dans le faisceau de l'astrolabe). Non représenté ici.
8. **Éléments existants non placés dans ces concepts** : 5 stations de Roll, station de fusion, panneau d'améliorations,
   vitrine, 3 incubateurs (un seul dessiné). Ils doivent trouver leur place (côtés libres de la cour ou de la clairière).
9. **Stades visuels de Rebirth V2** (`blender/scripts/monde9/village9.py`, 12 palettes, en attente de validation) : ils
   supposent 21 emplacements. Choisir un concept revient à redessiner ces 12 stades sur sa base.
10. **Monétisation et boutique** : vérifier qu'aucune offre ne repose sur le nombre d'emplacements.
11. **Collisions** : remparts, terrasses et escaliers à tester avec les montures, le vol et la récupération des chutes.

## Limites et défauts honnêtes des rendus
- Ce sont des **maquettes de principe** en formes simples (low poly à facettes) : pas de modèles finis, pas d'optimisation
  Roblox, aucun nombre de triangles vérifié, aucun FBX exporté.
- Le dragon montré dans les tanières est le **dragon de référence V2 Braisillon** (même modèle partout, pose « Repos »),
  à une échelle réduite pour tenir dans les tanières ; il paraît petit dans les vues larges. Le dragon de départ du
  CHANTIER 3 n'est pas utilisé.
- Les tanières sont **ouvertes et peu profondes** : depuis la caméra du joueur, l'intérieur des alcôves de la forteresse
  est sombre, et les grottes du sanctuaire ressemblent encore à des enclos de rochers vues de haut.
- Pas d'effets réels (particules, faisceaux animés, lumières dynamiques) : les lueurs sont de simples matières
  émissives avec un halo de compositeur. Le faisceau de l'astrolabe est un cône semi-transparent.
- Pas de contours épais dessinés (la DA des icônes V2 en a) : un contour Freestyle est prévu dans `lib_bases.setup_render`
  (`outline=True`) mais n'a **pas été essayé** (temps de rendu et mémoire sur ce PC). Les matières sont des couleurs unies avec un bruit léger, sans textures peintes.
- Le relief du village autour de la parcelle est approximatif (prairie et collines génériques), pas la carte réelle ;
  les bases voisines, la place et les allées ne sont pas représentées.
- Sanctuaire : les grands arbres de la lisière masquent une partie des tanières en vue de joueur ; l'arbre-mère cache
  les tanières du fond sur la vue de dessus. Forteresse : la poutre haute de la porte se lit comme une barrière dans
  certaines vues ; les murs pourraient gêner la caméra. Céleste : la pelouse reste très uniforme, les îlots flottants
  du fond sont sommaires et l'arche dorée masque en partie l'astrolabe dans la vue 3/4.
- Aucune vérification dans Roblox Studio (comme demandé) : distances de marche, caméra et collisions non testées.
