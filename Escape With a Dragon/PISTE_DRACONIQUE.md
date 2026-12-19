# Piste draconique — système d'entraînement unique (2026-12-18)

Demande du propriétaire (« NOUVEAU SYSTÈME D'ENTRAÎNEMENT VALIDÉ ») : supprimer les deux stations séparées (Force
devant la base, vitesse au village) et les remplacer par **une seule installation**, la Piste draconique, présente
dans **chaque base**. Remplace `ENTRAINEMENT_FORCE.md` (conservé comme historique).

## Fonctionnement
- Le joueur entre dans le cercle de la piste (rayon 7,5 studs) devant sa base, à gauche de l'entrée (les panneaux
  d'amélioration sont à droite). N'importe quelle base convient.
- Un œuf d'entraînement apparaît dans ses bras ; le personnage **court tout seul** autour de la piste (rayon 4,6).
- Le niveau de piste monte avec le temps passé sur la piste, mesuré **par le serveur** (aucun gain hors ligne).
- Un niveau de piste = **+1 niveau de Force** (capacité de transport) **et +0,1 stud/s** de vitesse (plafond +3).
- Gratuit, aucun clic, aucune limite de durée. Toucher aux commandes suspend la course auto : on sort quand on veut.
  Bouton « Quitter » : arrêt immédiat (pas de relance avant d'être sorti du cercle).
- Interdit en portant un œuf, à dos de dragon ou en duel.

## Fichiers
| Rôle | Fichier |
|---|---|
| Valeurs (PROVISOIRES) | `src/ReplicatedStorage/Shared/Config/PisteDraconique.luau` |
| Logique pure + tests | `Shared/Logic/PisteDraconique.luau`, `tests/pistedraconique.spec.luau` |
| Serveur (zone, progression, décor) | `ServerScriptService/Server/Services/PisteService.luau` |
| Client (course, œuf, effets, sons, interface) | `StarterPlayerScripts/Client/Controllers/PisteFx.luau` |
| Position | `Layout.Local.Piste` = (-27, 0, -61) dans le repère de la base |
| Tableau | `lune run tools/tableau_piste.luau` ; simulation : `PISTE=1 lune run tools/sim_force.luau base 1 6 0.05,0.15` |

Retirés : `ForceService`, `TrainingService`, `ForceFx`, `TrainingFx` (code et place), station du village.
`Logic/EntrainementForce` et son test restent (inertes, utilisés par la simulation comparative).

## Direction artistique
Socle de pierre sombre, couloir pavé, deux anneaux et glyphes de runes néon orangées, étoile gravée au centre,
quatre petites statues de dragons assis (yeux lumineux), panneau de bois « Piste draconique ». Œuf évolutif à
6 paliers (pierre 0, mousse 5, givre 10, améthyste 20, or 30, braise 40) : taille ×1 à ×1,5, couleur, matière,
taches, lueur dès le givre, étincelles dès l'améthyste ; il grossit avec un rebond quand il change de palier.
Traînée de la couleur de l'œuf et souffle de vent devant le coureur. Sons : foulée toutes les 3,4 studs parcourus,
son de niveau. Bras en avant (pose appliquée après l'animation de course, R15 et R6).

## Interface
Panneau en haut au centre : niveau, barre de progression (couleur de l'œuf), vitesse actuelle réelle, Force et kilos
portés sans ralentir, bouton Quitter. Annonce animée « NIVEAU N ! Force N · Vitesse +x » à chaque gain.

## Équilibrage (PROVISOIRE, revu le 2026-12-18 nuit : niveau 30 en 31 min au lieu de 72)
Temps d'un niveau : 4 + 0,5 × P^1,7 secondes — rapide au début, plus exigeant ensuite (`tools/tableau_piste.luau`).

| Niveau | Temps du niveau | Cumul | Vitesse | Porte sans ralentir |
|---|---|---|---|---|
| 1 | 5 s | 0,1 min | +0,1 | 4 kg |
| 5 | 12 s | 0,5 min | +0,5 | 8 kg |
| 10 | 29 s | 2,0 min | +1,0 | 12 kg |
| 15 | 54 s | 5,2 min | +1,5 | 18 kg |
| 20 | 85 s | 10,7 min | +2,0 | 22 kg |
| 30 | 166 s | 30,7 min | +3,0 (max) | 32 kg |
| 50 | — | 119,5 min | +3,0 | 52 kg |

**Entraînement d'aventure** : porter un VRAI œuf pendant une poursuite fait progresser la piste à 50 % du rythme de la
piste (`TauxAventure`). La piste reste complémentaire, jamais obligatoire.
**Vitesse avec un œuf** : le bonus de vitesse de la piste compte à moitié quand on porte un œuf (`VitesseAvecOeuf`).
Simulation (profil base, 6 graines, 5 % du temps sur la piste) : biome médian atteint à 5 h = 12 avec le bonus entier
(progression trop rapide), 10 sans bonus, **10 avec le bonus à moitié** (retenu : la vitesse aide sans casser les
poursuites). Le simulateur intègre maintenant ce bonus (`tests/progression_sim`, option `pisteVitesse`).

**Œufs** : six silhouettes distinctes, pas seulement des couleurs — pierre fissurée, mousse à feuilles, givre à pointes
de glace, améthyste à cristaux, or à deux anneaux runiques, braise à cornes et flammes ; traînée de vent dès le 2e.
L'œuf rebondit à chaque foulée et tourne sur lui-même ; la foulée est plus grave et plus forte à chaque œuf.
Statues : pattes griffues, crête dorsale, queue en deux segments, rune lumineuse au socle.

Les cinq premiers niveaux tiennent en moins d'une minute : on n'attend pas sur la piste avant de s'amuser.

### Œufs et poursuites
Simulateur de progression du jeu (`tests/progression_sim`, profil « base », 6 graines), part du temps de jeu
passée sur la piste, comparée à l'ancienne station de Force :

| Temps de jeu médian pour atteindre | F10 | F15 | F20 | F25 | F30 |
|---|---|---|---|---|---|
| Ancienne station, 5 % du temps | 1,5 h | 4,8 h | 11,8 h | 24,5 h | 45,1 h |
| **Piste, 5 % du temps** | 1,4 h | 3,9 h | 8,2 h | 14,8 h | 24,0 h |
| Ancienne station, 15 % | 0,5 h | 1,6 h | 4,0 h | 8,2 h | 15,1 h |
| **Piste, 15 %** | 0,5 h | 1,3 h | 2,8 h | 4,9 h | 8,0 h |

Biome volé médian (piste 5 %) : 5 à 1 h, 11 à 5 h, **12 à 10 h** — identique à l'ancien système ; Renaissances
inchangées à ±3. Conclusion : le début est le même, la Force arrive plus tôt au milieu du jeu (les œufs lourds des
derniers biomes deviennent portables plus vite), sans casser la course aux biomes. **Aucune valeur d'œuf ni de
gardien n'a donc été modifiée.** Limite : le simulateur ne compte pas le bonus de vitesse de la piste (+3 au plus,
contre 14 à 30,5 studs/s pour les gardiens) : effet faible, non mesuré.

## Migration des sauvegardes
- `profile.piste` absent → niveau de piste = Force déjà acquise (achats et ancienne station). Rien n'est perdu.
- La Force ne baisse jamais : `upgrades.Strength = max(ancienne, piste)`.
- L'ancien bonus de vitesse de la station du village (`training.level`) reste un **plancher** : la vitesse de piste
  ne s'ajoute pas, on garde la meilleure des deux.
- Perte assumée : la fraction de répétitions d'un niveau de Force pas encore terminé (moins d'un niveau).

## Vérifié dans Studio (2026-12-18, place privée enregistrée V302, rien publié)
4 pistes construites, aucune collision avec le décor des bases ; entrée → attribut « piste », œuf, interface ;
course automatique sur le cercle (rayon mesuré 4,0) ; niveaux 1 → 5 gagnés en direct, vitesse 18,0 → 18,5 ;
œuf passé de pierre à mousse au niveau 5 ; bouton Quitter : œuf et interface retirés, niveau conservé ; retour
dans le cercle : reprise. Captures et vidéo : `CAPTURES/2026-12-18_piste_draconique/`.

## Réserves
- Correctif du fondu de l'annonce (contour du texte qui restait visible) appliqué et synchronisé, **non revu à l'écran**.
- Sons : réutilisation de sons déjà présents dans le jeu, à remplacer si le propriétaire veut des sons dédiés.
- Pas d'animation de course dédiée : animation par défaut + pose des bras ; vrais téléphones non testés.

## V318 (2026-12-19)
Seule source de vitesse : `VitesseParNiveau` 0,1 → 0,5 ; `VitesseMax` 3 → 16 ; `VitesseAvecOeuf` 0,5 → 1.
