# Vol en monture et poursuites aériennes (GAME_DESIGN §0.4 et §0.5)

État : **écrit, non testé en jeu** (2026-12-16 nuit). Tests Lune verts ; aucune vérification dans Studio. Toutes les
valeurs sont PROVISOIRES (`src/ReplicatedStorage/Shared/Config/Vol.luau`). Plan des dépendances :
`VOL_ET_POURSUITES_AERIENNES.md` (D1 à D9).

## V253 suite (2026-12-18) : monture rapide et sensations de vol — ÉCRIT, NON TESTÉ EN JEU
Valeurs PROVISOIRES : `Shared/Config/Sensations.luau` (sections `Vol`, `Camera`, `Monture`). Logique pure :
`Shared/Logic/SensationsVol.luau` (`tests/sensationsvol.spec.luau`) et `Shared/Logic/MontureDepart.luau`
(`tests/monturedepart.spec.luau`).
- **Monture de départ** : sans monture choisie, le bouton Monture fait monter Brindeflamme avec le **harnais d'apprenti**
  gratuit (aucun bonus, vol à la vitesse de la selle de cuir, rien d'enregistré dans la sauvegarde). Il quitte son habitat
  pendant la balade (il ne produit pas) et y revient quand le joueur descend, se fait attraper, réapparaît ou se déconnecte
  (son habitat s'il est libre, sinon le premier libre, sinon « Mes dragons »). `saddleCompatible` de Brindeflamme = vrai
  (`tools/generate_databases.py`), statistiques inchangées.
- **Assistance** : « Monte sur ton dragon » dès le 1er revenu, puis « Apprends à voler » (seul conseil montré en selle,
  validé au premier décollage), tous deux AVANT le baptême de l'air. Le baptême reste facultatif (« Plus tard » respecté) et
  n'est plus proposé une fois le vol libre appris ; sa fin invite à voler librement.
- **Sensations** : piqué qui accélère / montée qui ralentit (énergie de pente), battements de relance en plané, battements
  rapides en élan / montée / sur place, son de battement calé sur la boucle d'ailes jouée, sons de décollage et
  d'atterrissage, poussière au décollage, traînées au bout des ailes en élan, champ de vision élargi par la vitesse.
- **Caméra** : reste la caméra Custom de Roblox ; en vol, elle se replace en douceur derrière la monture, légèrement
  au-dessus, anticipe les virages (décalage visuel retiré avant la lecture des commandes), se suspend dès que le joueur la
  tourne (souris, doigt, stick droit) ; « Réduire les animations » atténue roulis, anticipation et champ de vision.

## Ce qui a été fait
| Brique | Fichiers | Résumé |
|---|---|---|
| D1 modèle de vol pur | `Shared/Logic/VolMonture.luau`, `tests/volmonture.spec.luau`, `Shared/Config/Vol.luau` | États Sol → Décollage → Vol ⇄ Plané → Atterrissage ; montée, descente, piqué, vol stationnaire ; accélération avec inertie ; virages à vitesse de rotation limitée (agilité de la selle), roulis et tangage ; plafond ; vitesses selon la selle ; poids de l'œuf atténué par la Force. |
| D2 physique | `Client/Controllers/VolFx.luau` | `LinearVelocity` + `AlignOrientation` sur le HumanoidRootPart, Humanoid en `PlatformStand` pendant le vol ; mur latéral de l'espace aérien (`Espace.demiLargeur`). |
| D3 commandes | `VolFx.luau` | Input Action System (contextes `VolSol`, `VolAir` absorbant, `VolDeplacement`), boutons tactiles `VolTactile`. |
| D4 caméra | `VolFx.luau` | Recul minimal et champ de vision qui suivent la vitesse, léger roulis dans les virages, tout amorti (aucun tremblement). |
| D5 ailes | `Client/Controllers/MountFx.luau` | `Decollage`, `Vol` (cadence `AdjustSpeed` selon montée et élan), `Plane`, `Atterrissage` ; Serpentin : `Nage` (ondulation plus rapide en vol) ; inclinaison de la monture (le cavalier reste droit). Autres joueurs : attribut `EnVol` + vitesse observée. L'ancien plané « saut maintenu » est retiré. |
| D6 autorité serveur | `MountService.luau`, `EggService.refreshFlight`, `Logic/MoveCheck.luau`, `MoveWatchService.luau` | Le serveur calcule et publie les vitesses de vol (`VolPermis`, `VolCroisiere`, `VolElan`, `VolMontee`, `VolVirage`, `VolAcceleration`), valide l'intention `VolMonture` (`decoller` / `atterrir`, via `Guard.on`) → `EnVol`. Contrôle 3D (montée et horizontale), toujours sans sanction automatique. Temps minimal du retour d'œuf calculé avec la vitesse de vol. Vol avec œuf permis. |
| D8 gardien volant | `EggService.stepGuardian`, `Logic/GuardianChase.luau` (+ tests), `Client/Controllers/GuardianFx.luau` | Décolle quand la cible est haute depuis 0,8 s, vol 3D direct avec évitement par 5 lancers de rayons (aucun Pathfinding en l'air), plafond et couloir respectés, atterrit quand la cible se pose, capture 3D (boîte du corps), retour au nid en volant puis atterrissage. Attribut `EnVol` sur la hitbox → ailes, pattes repliées, tangage ; gardiens terrestres : lévitation élémentaire. |
| D9 simulation | `tools/sim_poursuite_aerienne.py` | 7 règles comparées (ci-dessous). Règle **R5** retenue. |

## Commandes par plateforme
| Action | PC (clavier) | Manette | Téléphone / tablette |
|---|---|---|---|
| Se déplacer | ZQSD / WASD (relatif à la caméra) | Stick gauche | Joystick habituel |
| Décoller | F, ou maintenir Espace pendant un saut | Y, ou maintenir A pendant un saut | Bouton « Voler », ou maintenir le bouton de saut |
| Monter | Espace | A | Bouton « Monter » |
| Descendre / piqué | Ctrl gauche ou C | B | Bouton « Descendre » |
| Élan (accélérer) | Maj gauche | Gâchette droite (R2) | Bouton « Élan » |
| Atterrir | F (la monture descend seule et se pose) ; ou descendre jusqu'au sol | Y | Bouton « Atterrir » |
| Plané | automatique : vol rapide et stable sans monter ni élan ; monter ou élan relance les battements | idem | idem |

Les boutons tactiles n'apparaissent qu'en entrée tactile (`UserInputService.PreferredInput`). En vol, le contexte
`VolAir` (priorité 2000, absorbant) empêche Espace de sauter et Maj de basculer la caméra verrouillée.
**À régler dans Studio** (un script ne le peut pas) : `Workspace.PlayerScriptsUseInputActionSystem = Enabled`, pour que
l'absorption fonctionne aussi face aux scripts par défaut du joueur.

## Réglages (Config/Vol.luau, PROVISOIRES)
- Vitesse de croisière sans œuf = vitesse montée au sol × `vol` de la selle ; élan = croisière × `elan` ; plafond
  absolu 80 studs/s.

| Selle | vol | élan | montée (studs/s) | virage (°/s) | accélération |
|---|---|---|---|---|---|
| Cuir | 1,15 | 1,30 | 14 | 85 | 16 |
| Voltige | 1,35 | 1,40 | 20 | 140 | 26 |
| Ondine | 1,25 | 1,35 | 17 | 115 | 22 |
| Course | 1,25 | 1,40 | 16 | 100 | 24 |
| Royale | 1,40 | 1,45 | 22 | 130 | 30 |

- Avec un œuf : vitesse = vitesse montée avec l'œuf × 1,15 × (facteur de portage)² ; montée × (facteur)² ; pas
  d'élan supplémentaire. Le facteur de portage est celui du sol (`Economy.carrySpeedFactorF`) : **la Force entraînée
  le rapproche de 1**, donc réduit la pénalité en vol encore plus qu'au sol.
- Gardien : décollage si la cible est à plus de 6 studs du sol depuis 0,8 s ; 1,2 s de décollage ; vitesse en l'air
  1,10 × sa vitesse au sol ; hors de son biome min(sa vitesse ; 1,25 × vitesse de vol du porteur) ; montée 22 studs/s ;
  se pose 1 s après que la cible s'est posée (ou vole bas) ; rayons d'évitement de 34 studs.
- Capture en vol : œuf rendu au nid, étourdissement habituel, descente de monture, **chute contrôlée** (22 studs/s
  au plus, ramené vers le chemin à 30 studs/s si aucun sol dessous).
- Contrôle des déplacements : en vol, horizontale ≤ élan × 1,5 + 6, montée ≤ max(montée, 26) × 1,5 + 20 studs/s ;
  à pied, montée ≤ 20 studs/s (un saut passe). Trois mesures consécutives avant un signalement ; aucune sanction.

## Simulation (tools/sim_poursuite_aerienne.py, graine fixe, ≈ 1 min)
Modèle 1D le long du couloir, règles du code (gardiens F4, capture à 4 studs du corps, réveil 1,4 s, règle « porte »
hors biome), aléas : détours du gardien au sol 0–15 %, obstacles du joueur 0–10 % (rase-mottes 5–20 %), réaction
0–0,6 s. 12 biomes × 3 nids × 5 tailles d'œufs (pondérées par leur fréquence), 3 profils types (hypothèses) :
Débutant monté (Vitesse 0, Force 0, Cuir), Intermédiaire (15, 25, Course), Avancé (30, 50, Royale).
Stratégies : au sol monté, vol haut (25 studs), rase-mottes (8 studs). **Ce ne sont pas des mesures en jeu.**

Taux d'évasion (durée moyenne de la poursuite) :

| Règle | Profil | Sol | Vol haut | Rase-mottes |
|---|---|---|---|---|
| R0 gardien qui ne vole pas (état actuel) | Débutant | 28 % (14 s) | **100 % (62 s)** | 84 % (50 s) |
| | Intermédiaire | 87 % (49 s) | 100 % (37 s) | 100 % (43 s) |
| | Avancé | 100 % (44 s) | 100 % (28 s) | 100 % (32 s) |
| R1 décolle si hauteur > 10, ×1,0, vol libre avec œuf | Débutant | 28 % | 77 % (41 s) | 84 % (50 s) |
| | Intermédiaire | 87 % | 100 % | 100 % |
| R2 décolle après 0,8 s de vol, ×1,15, vol libre | Débutant | 28 % | 55 % (26 s) | 42 % (20 s) |
| | Intermédiaire | 87 % | 100 % (37 s) | 99 % (42 s) |
| R3 idem ×1,15, vol avec œuf 1,15→1,10 × facteur² | Débutant | 28 % | 20 % (11 s) | 12 % (8 s) |
| | Intermédiaire | 87 % | 74 % (35 s) | 55 % (26 s) |
| R4 ×1,10, coef 1,10, facteur² | Débutant | 28 % | 22 % (12 s) | 15 % (9 s) |
| | Intermédiaire | 87 % | 79 % (40 s) | 59 % (29 s) |
| **R5 ×1,10, coef 1,15, facteur² (RETENUE)** | Débutant | 28 % (14 s) | 26 % (14 s) | 18 % (10 s) |
| | Intermédiaire | 87 % (49 s) | 84 % (42 s) | 65 % (32 s) |
| | Avancé | 100 % (44 s) | 100 % (38 s) | 99 % (43 s) |
| R6 R5 + endurance du gardien 25 s | Débutant | 28 % | 28 % (12 s) | 19 % (9 s) |
| | Intermédiaire | 87 % | 91 % (23 s) | 73 % (21 s) |

R5 par taille d'œuf (évasion sol / vol haut / rase-mottes) :

| Œuf | Débutant | Intermédiaire | Avancé |
|---|---|---|---|
| Petit | 33 / **41** / 27 % | 93 / **97** / 76 % | 100 / 100 / 100 % |
| Moyen | **31** / 25 / 18 % | **89** / 83 / 64 % | 100 / 100 / 100 % |
| Demi-grand | **21** / 10 / 8 % | **83** / 75 / 61 % | 100 / 100 / 100 % |
| Grand | **9** / 3 / 0 % | **76** / 67 / 48 % | 100 / 100 / 98 % |
| Gros | **1** / 0 / 0 % | **72** / 55 / 39 % | 100 / 100 / 89 % |

Vitesses (studs/s), R5 : Intermédiaire — sol avec petit œuf 28,6, vol avec petit œuf 32,9 ; gros œuf : sol 24,8, vol
24,6 ; **sans œuf, vol 43,9 contre 35,1 au sol** (aller au nid plus vite). Gardiens au sol 14 / 21,5 / 30,5 (biomes
1 / 6 / 12), en l'air 15,4 / 23,7 / 33,6.

**Pourquoi R5** : sans gardien volant (R0, R1, R2), voler avec l'œuf rend les poursuites au sol inutiles (100 % d'évasion
en vol pour tous). R5 garde : le vol le plus rapide pour aller chercher un œuf ; voler avec un petit œuf un peu plus
sûr que courir ; courir au sol nettement meilleur avec un œuf moyen ou plus gros ; le rase-mottes jamais avantageux ;
des écarts qui dépendent de la Force (pénalité au carré du facteur de portage). R6 (endurance) raccourcit trop les
poursuites et refait du vol la solution unique pour l'Intermédiaire. Limite connue : le profil Avancé s'échappe
toujours, au sol comme en l'air (déjà le cas aujourd'hui, hors du sujet du vol).

## Ce qui reste à tester en jeu (rien n'a été essayé dans Studio)
1. Décollage (F, saut maintenu, bouton tactile, Y), montée, descente, élan, plané automatique, atterrissage (F et
   descente au sol) ; aucune secousse du personnage ; `Humanoid.MoveDirection` toujours renseigné en `PlatformStand`
   (sinon l'action de secours `Deplacer` prend le relais au clavier et à la manette, pas au joystick tactile).
2. Ailes : cadence en montée et en élan, Plane, Decollage et Atterrissage visibles ; Serpentin qui ondule ; roulis et
   tangage de la monture ; vu par un 2e joueur (attribut `EnVol`).
3. Caméra : recul, champ de vision, roulis léger ; retour à la normale après l'atterrissage et à la descente de monture.
4. Plafond (`Espace.plafond`) et murs latéraux ; collisions avec le décor en vol (bloc `CollisionMonture`).
5. Contrôle des déplacements : aucun signalement en vol normal, au décollage ni après une chute.
6. Gardien : décollage, poursuite en l'air, évitement des arbres et falaises, plafond, atterrissage quand on se pose,
   retour au nid en volant ; capture en vol → chute contrôlée, œuf au nid, étourdissement ; jamais de chute dans le vide.
7. Équilibrage réel (sol / air, avec et sans œuf, selon la Force et la selle) comparé à la simulation.
8. Téléphone, tablette (Device Simulator) et manette (Controller Emulator).

## Décisions à valider
- Vol permis pour **toutes** les selles (statistiques différentes), l'ancien attribut « glide » n'est plus utilisé ;
  l'écran Selles affiche encore « Plané : Oui/Non » (`UI/Ecrans/Selles.luau`, hors de ce chantier).
- Règle R5 et ses valeurs ; vol avec œuf permis ; gardiens terrestres qui « lévitent » pour poursuivre en l'air.
- Touches : F pour décoller/atterrir, B (manette) pour descendre, R2 pour l'élan.
