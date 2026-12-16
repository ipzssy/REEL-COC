# Vol en monture et poursuites aériennes — dépendances techniques (2026-12-16 nuit)

Demande du propriétaire (GAME_DESIGN §0.4 et §0.5) : vrai vol en monture, recherche d'œufs en volant, gardiens
capables de décoller et de poursuivre dans les airs, sans rendre inutiles les poursuites au sol.

## État actuel (place v233)
- **Monture** (`MountService` serveur, `MountFx` client) : le joueur reste un personnage Humanoid. Le serveur fixe sa
  vitesse de marche (bonus de selle) ; le client dessine le dragon sous lui. Le seul « vol » est un **plané en maintenant
  le saut**, interdit avec un œuf (`GAME_DESIGN` §10 et 13 quater, désormais remplacés).
- **Gardiens** (`EggService.stepGuardian`) : une pièce serveur qui avance **à hauteur fixe**, recalcule un chemin au
  sol (`PathfindingService`), reste dans le couloir de son biome, attrape à `CatchDistance` d'une boîte 3D. Un joueur
  en altitude est donc aujourd'hui hors d'atteinte.
- **Contrôle des déplacements** (`Logic/MoveCheck`, `MoveWatchService`) : vitesse HORIZONTALE comparée au WalkSpeed
  donné par le serveur ; temps minimal d'un retour d'œuf. Aucune notion de vol.
- **Limites du monde** : falaises de couloir pour les biomes ; aucun plafond. Un joueur volant passerait par-dessus.

## Dépendances, dans l'ordre
| # | Brique | Dépend de | Fichiers | Remarques |
|---|---|---|---|---|
| D1 | Modèle de vol pur (états Sol → Décollage → Vol → Plané → Atterrissage ; montée, descente, accélération, inclinaison, portance, altitude maxi) | — | `Shared/Logic/VolMonture.luau` + `tests/volmonture.spec.luau` | Testable sous Lune, valeurs dans `Config/Vol.luau` (PROVISOIRE) |
| D2 | Contrôleur client (le personnage est déjà la propriété réseau du client) : `LinearVelocity` + `AlignOrientation` sur le HumanoidRootPart, Humanoid hors marche pendant le vol | D1 | `Controllers/VolFx.luau` (ou `MountFx`) | Fluidité locale, le serveur ne fait que valider |
| D3 | Commandes PC / téléphone / tablette / console (Input Action System recommandé par Roblox) | D2 | idem | PC : ZQSD/WASD, Espace monter, Ctrl/C descendre, Maj accélérer ; tactile : joystick + boutons Monter / Descendre / Élan ; manette : sticks, A / B, gâchettes |
| D4 | Caméra de vol fluide (recul selon la vitesse, léger roulis, retour doux au sol) | D2 | client | Jamais de mal des transports : amortie, sans tremblement |
| D5 | Ailes synchronisées : `Decollage`, `Vol` (battements), `Plane`, `Atterrissage` des jeux d'animations ; cadence des battements selon montée / accélération (`AdjustSpeed`), roulis (`Inclinaison`) | D1, D2 | `MountFx` | Animations déjà envoyées pour les 6 jeux ; Serpentin : ondulation |
| D6 | Autorité serveur : vol permis par la selle, plafond et vitesse de vol par selle ; **contrôle 3D** des déplacements (vitesse verticale et totale) ; temps minimal de retour d'œuf recalculé avec la vitesse de vol ; poids de l'œuf × Force | D1 | `MountService`, `Logic/MoveCheck`, `MoveWatchService`, `EggService.carrySpeed` | Toujours aucune sanction automatique (CQ final) |
| D7 | Limites de l'espace aérien : plafond par zone, volumes invisibles au-dessus des falaises des couloirs et autour du village ; retour au sol hors carte | D1, carte compacte | `World/*` | **Les biomes ne bougent pas** : on AJOUTE des limites invisibles, sans toucher au décor |
| D8 | Gardien volant : décollage quand la cible vole (hauteur ou durée), déplacement 3D direct avec évitement par lancers de rayons (pas de Pathfinding en l'air), atterrissage quand la cible se pose, plafond identique, même règle hors biome | D6, D7 | `EggService.stepGuardian`, `Logic/GuardianChase`, `GuardianFx` (animations de vol des gardiens) | Le gardien reste lié à son biome et abandonne à l'entrée du village |
| D9 | Équilibrage : simulation des poursuites (sol / air, avec et sans œuf, selon Force et selle), puis essais en jeu | D6, D8 | `tools/` (simulateur), `tests/` | Règle visée ci-dessous, à valider |

## Équilibrage visé (PROPOSITION, à simuler avant de fixer des valeurs)
- Sans œuf, voler est le moyen le plus rapide d'explorer et d'atteindre un nid.
- Avec un œuf, le vol coûte : vitesse de vol réduite par le poids de l'œuf (atténué par la **Force** entraînée), le
  gardien volant est plus rapide en l'air que le porteur volant ; au sol, les obstacles gênent le gardien
  (chemin recalculé) mais pas le joueur qui les connaît. Les deux options restent utiles.
- Rattrapé en vol : chute contrôlée au sol (jamais dans le vide), œuf rendu au nid, étourdissement habituel.
- Un joueur gratuit doit toujours pouvoir atteindre les 12 biomes (règle de l'extension « vitesse »).

## Ordre de travail retenu
1. D1 → D5 (vol jouable, sans œuf d'abord), en parallèle de la carte compacte et de l'entraînement de Force.
2. D6 et D7 dès que la carte compacte est posée.
3. D8 et D9 seulement ensuite : aucune poursuite aérienne n'est fixée sans simulation et essai en jeu.
