# Refonte V2 — Rapport de la phase 1 (2026-12-14)

Place privée de test uniquement (106636963352161). Jeu principal jamais ouvert. Rien publié, rien acheté.
Sauvegardes de test : clés `ESSAI_…` uniquement (la clé `P_` n'a jamais été lue ni écrite).
Point de restauration : tag `refonte-v2-point-de-restauration` (6e61818) + place v157, intacts.

**Les simulations sont des simulations ; les tests Studio sont des tests réels. Les deux sont toujours nommés.**

## 1. Fonctionnalités réalisées
| Étape de la consigne | État | Preuve |
|---|---|---|
| 1. Protection | fait | tag + place v157 conservés ; versions intermédiaires v163, v166 |
| 2a. Reproduire le défaut des poursuites dans Roblox | **fait, réel** | `poursuite/REPRODUCTION_POURSUITE.md` + vidéo (début seulement) |
| 2b. Simulateur unifié, 11 points, 3 profils, médianes et écarts | fait (simulation) | `simulations/SYNTHESE_SIMULATIONS.md`, CSV |
| 2c. Variantes de poursuite comparées puis **rejouées dans Roblox** | fait, réel (1 course par cas) | `poursuite/REPRODUCTION_POURSUITE.md` §Comparaison |
| 2d. Tableau des prix et revenus | fait (simulation) | `simulations/PRIX_ET_REVENUS.md` |
| 3. Assistance contextuelle non bloquante | **fait, testée en jeu** | `assistance/ASSISTANCE.md` |
| 4. Structures de données (schéma 2) | fait, testé en jeu | `sauvegarde/SAUVEGARDE_SCHEMA_V2.md` |
| 5. Animations (une famille d'abord) | **non commencé** | prévu en phase 3 par la consigne |
| 6. Sécurité (migration sans perte, contrôle des déplacements) | fait, testé en jeu | `sauvegarde/SAUVEGARDE_SCHEMA_V2.md` |
| 7. Preuves vidéo (connexions, vols, progression, assistance, ancienne/nouvelle règle) | **en partie** | seule la reproduction du défaut est filmée (voir §5) |

## 2. Le défaut des poursuites (réel) et la correction proposée
- **Défaut mesuré dans Roblox** : un joueur neuf, sans amélioration, ramène un œuf Céleste du biome 10 (gardien 27,5)
  au village en 135 s ; le gardien ne s'approche jamais à moins de 60 studs, l'écart grandit de 1,8 stud/s.
  Cause : hors de son biome, le gardien est plafonné à 0,9 × la vitesse du joueur **sans** œuf ; un petit œuf ne
  ralentit pas → le gardien est toujours plus lent.
- **Variantes rejouées dans Roblox (même voleur, même nid)** : « porte ×1,2 », « dégressif », « endurance 40 s »
  attrapent toutes le joueur neuf au biome 9. Avec « porte », le joueur neuf réussit aux biomes 3 et 4 et échoue au
  biome 5 : même frontière que la simulation.
- **Rien n'est appliqué** : `GameConfig.Guardian.OutsideRule = "actuelle"`. Les variantes n'existent que pour les
  essais dans Studio.

## 3. Économie (SIMULATIONS)
Vue d'ensemble, profil de base (médianes ; détail des 11 points et des 3 profils dans `SYNTHESE_SIMULATIONS.md`) :

| Règle | Biome accessible 15 min / 1 h / 5 h / 10 h | Renaissances 1 h / 10 h / 50 h | Revenu/min 15 min / 1 h | Plus longue stagnation 5 h / 50 h |
|---|---|---|---|---|
| actuelle | 12 / 12 / 12 / 12 | 0 / 16 / 49 | 45 / 45 | 183 / 183 min |
| **porte ×1,2** | 4 / 5 / 10 / 12 | 1 / 9 / 46 | 787 / 7 589 | 16 / 58 min |
| endurance 40 s | 5 / 5 / 12 / 12 | 1 / 9 / 45 | 825 / 7 218 | 27 / 68 min |
| dégressif | 6 / 10 / 12 / 12 | 2 / 13 / 49 | 601 / 25 k | 58 / 88 min |
| porte + Renaissances ×1,6 | 4 / 5 / 10 / 12 | 1 / 7 / 14 | 787 / 7 589 | 21 / 164 min |
| porte + Renaissances ×2,0 | 4 / 5 / 10 / 12 | 1 / 7 / 13 | 787 / 7 589 | 21 / 192 min |

Biome 12 accessible (médiane) avec « porte » : explorateur 5 h, base 10 h, occasionnel 25 h de jeu.
Avec la règle actuelle : dès la première minute pour tous.

### Recommandation (NON appliquée, à décider)
1. **Poursuite : « porte ×1,2 »** (hors de son biome, le gardien va à 1,2 × la vitesse réelle du porteur, plafonnée
   à sa propre vitesse). Raisons : le début est le plus fluide (achats toutes les quelques minutes, stagnation
   maximale 1-2 min la première heure), les 12 biomes deviennent une vraie progression, la règle est lisible (« l'œuf
   te ralentit, le gardien en profite »), et elle a été vérifiée dans Roblox. « Dégressif » ouvre presque tout en
   1-2 h ; « endurance » crée des creux plus longs.
2. **Coût des Renaissances : ne pas le changer maintenant.** Les courbes plus chères (×1,6 / ×2,0) réduisent les
   Renaissances à 50 h (46 → 14) mais créent de longues stagnations (2 h 45 à 3 h 10) : c'est un mur. 46
   Renaissances en 50 h est sans doute trop rapide : à traiter par du contenu (phase ultérieure), à votre décision.
3. Aucun prix définitif : toutes les valeurs restent PROVISOIRES.

## 4. Modifications (fichiers)
- Sauvegarde et sécurité : `ProfileSchema`, `MoveCheck`, `MoveWatchService`, `DataService`, `EggService`.
- Assistance : `Assistance`, `AssistanceService` (remplace `TutorialService`), `Tutoriel`, `AideTextes`, `Reglages`,
  `OfflineService`, `Hud`, `LizardService`, `RollService`, `Net`, `Session`, `Main`.
- Poursuite : `GuardianChase.outsideSpeed`, `GameConfig.Guardian.OutsideRule/OutsideCarryFactor/
  OutsideEnduranceSeconds`, `EggService` (comportement par défaut inchangé).
- Outils : `tests/progression_sim.luau` (simulateur unifié), `tools/analyse_phase1.luau`, `tools/prix_phase1.luau`,
  commandes Studio `schema`, `assist`.

## 5. Résultats des tests
- `tools/check.sh` : **TOUT EST VERT** (StyLua, luau-lsp, 22 595 assertions Lune, build Rojo).
- Studio = dépôt : sommes de contrôle identiques sur tous les fichiers modifiés. Place privée enregistrée (v168).
- Tests réels : voir les 3 rapports (sauvegarde, poursuite, assistance). Aucune erreur dans la sortie serveur.

## 6. Problèmes restants (signalés)
- **Preuves vidéo manquantes** : premières connexions, vols d'œufs, progression naturelle, assistance, comparaison
  ancienne/nouvelle règle à l'image. Elles exigent Studio au premier plan (~15 min) : **accord demandé**.
- Courses Studio : une seule par cas, petit œuf seulement ; pas de vrai joueur humain.
- Simulateur : achète seulement ce qui se rembourse en moins d'1 h ; le creux de la règle actuelle (183 min) est
  probablement exagéré. Il ne modélise pas plusieurs joueurs ni les vols entre joueurs.
- Fin de partie : emplacements et améliorations ne coûtent plus que 0,1-1 min de revenu après quelques heures.
- Assistance : textes à relire ; non vue sur téléphone ; report de 5 min PROVISOIRE.
- Contrôle des déplacements : tolérances PROVISOIRES, à valider avec de vrais joueurs sur mobile.
- Animations : non commencées (phase 3).

## 7. À vérifier dans Roblox Studio par l'utilisateur
1. Nouveau profil : rien d'imposé, bulle « Conseil » en bas, « Plus tard », « Masquer l'aide ».
2. Réglages → Aide : niveaux, chemin lumineux, grimoire.
3. Porter un œuf : la bulle disparaît.
4. Variante de poursuite : en Play, `workspace:SetAttribute("RegleGardien","porte")` (Studio seulement), puis voler
   au biome 5 ou plus sans amélioration.

## 8. Différences avec les maquettes
Pas de maquette pour la bulle d'aide : elle reprend le style de l'ancienne bulle du tutoriel (sans zone assombrie ni
segments de progression). À maquetter en phase 8 si souhaité.
