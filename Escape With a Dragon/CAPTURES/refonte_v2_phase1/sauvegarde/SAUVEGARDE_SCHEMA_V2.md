# Phase 1 — Sauvegarde versionnée (schéma 2) et contrôles serveur (2026-12-14)

## Ce qui a été fait
- `Shared/Logic/ProfileSchema.luau` (logique pure) contient :
  - `CURRENT = 2` et une migration par version, appliquées dans l'ordre ;
  - `migrate`, `check`, `fingerprint` et `defaultsV2`.
  - **Aucune migration ne supprime de donnée.**
- **Structures v2** : `combat`, `autoEquip`, `favorites`, `appearances` (apparence « base »), `econBonuses` (production, vente, Roll, vitesse et hors ligne, **tous à 0 %**), `medals`, `secrets`, `collections` et `assistance`.
  - `assistance` contient : niveau `complet` / `discret` / `aucun`, `path` (chemin lumineux) à faux, indications validées et pages du grimoire.
  - Ces structures sont vides : aucune arène et aucune fonctionnalité des phases suivantes.
- **Joueur qui avait terminé ou passé l'ancien tutoriel** : son assistance passe en `discret`.
- `DataService` :
  - migration au chargement, puis réconciliation, puis contrôle de cohérence avec réparation sans perte (journalisée) ;
  - **une sauvegarde de version future** est chargée en **lecture seule** : jamais réécrite, seul le verrou de session est libéré au départ.
- `Shared/Logic/MoveCheck.luau` et `MoveWatchService` : surveillance serveur des déplacements.
  - Vitesse mesurée comparée à la vitesse **donnée par le serveur**, avec une tolérance de ×1,5 plus 6 studs/s (PROVISOIRE).
  - Un signalement n'est levé qu'après 3 mesures consécutives trop rapides.
  - Les téléportations sont comptées, jamais jugées.
  - **Aucune sanction** : une ligne dans la sortie serveur et un compteur `MouvementSignalements` pour l'administration.
- `EggService` : un œuf rapporté plus vite que la vitesse maximale ne le permet (avec ×1,5 de marge) **n'est pas accordé**.
  - Il retourne au nid, avec un message neutre.
  - Le joueur n'est ni expulsé ni pénalisé.
- Commande de test Studio `schema` : version, empreinte d'inventaire, incohérences, lecture seule. Elle ne lit jamais la clé `P_`.

## Tests automatiques (Lune) — `tools/check.sh` : TOUT EST VERT, 22 509 assertions
`profileschema.spec` vérifie :
- tous les champs v1 conservés à l'identique ;
- l'empreinte inchangée ;
- l'idempotence et l'aller-retour JSON ;
- l'ancien tutoriel terminé ou passé (assistance `discret`) ;
- la version absente, la structure partielle conservée et la version future intacte ;
- `nextUid` réparé, un uid en double signalé sans effacement, NaN ou négatif remis à 0, et un bonus non nul signalé.

`movecheck.spec` vérifie :
- vitesses légitimes de 14,9 à 60 et poussées de +40 % acceptées ;
- pic isolé ignoré, triche ×3 signalée une seule fois, téléportation non jugée ;
- retour réel de l'essai 4 (2 406 studs en 134 s) plausible, le même en 30 s refusé.

## Tests RÉELS dans Roblox Studio (place privée, DataStore réel, clés `ESSAI_` uniquement)
| Test | Résultat |
|---|---|
| Nouveau joueur (`p1_preparation`) | schéma 2 dès la création, bonus tous à 0, 0 incohérence |
| **Vraie sauvegarde v1** écrite par l'ancien code (`p1_poursuite_a`), copiée et enrichie (`p1_migration` : 12 345 pièces, 2 dragons, 1 lézard, 1 œuf, nextUid en retard) | sortie : `migration 1 -> 2 … ajout appearances, assistance, autoEquip, collections, combat, econBonuses, favorites, medals, secrets`, puis `incohérences corrigées sans perte … nextUid 4 <= plus grand uid 4`. Inventaire identique : 12 345 pièces, 2 dragons, 1 lézard, 1 œuf, nextUid 5 |
| **Déconnexion puis reconnexion** | aucune nouvelle migration, inventaire identique ; DataStore : schéma 2, verrou libéré |
| **Sauvegarde de version future** (`p1_futur`, schéma 3, champ inconnu) | `version future 3 > 2 : lecture seule`. Après une sauvegarde forcée et l'arrêt : DataStore inchangé (schéma 3, 777 pièces, champ inconnu présent, aucun champ v2 ajouté), verrou libéré |
| Sauvegarde d'origine `p1_poursuite_a` | non touchée (schéma 1) |
| Marche normale 6 s | 0 signalement |
| Vitesse modifiée côté client (60 au lieu de 18) pendant 4 s | **1** signalement (`42 studs/s pour 33 autorisés`), aucune expulsion |
| Voleur de test qui court du nid 3 du biome 1 au village | œuf sécurisé, 0 signalement |
| Voleur de test **téléporté** au village 1 s après le vol | refusé : `251 studs en 1.2 s (minimum 9.3 s à 18.0 studs/s)` ; œuf rendu au nid, 1 signalement |
| Bilan du biome 1 (contrôle de duplication) | nid 1 vide puis plein après 12 s, nid 3 porté puis vide ; jamais de double |

Place privée enregistrée : version 163. Code Studio = dépôt, vérifié par des sommes de contrôle sur les 6 fichiers modifiés.

## Limites et problèmes trouvés (signalés)
- **Écran imposé à la connexion** : « Content de te revoir ! » (gains hors ligne) s'ouvre seul, même avec 0 gain. Tant qu'il est ouvert, il **désactive toutes les invites** (`Hud.gameplay(false)`).
  - C'est contraire au principe « aucun menu forcé » de la refonte. Il sera traité à l'étape de l'assistance : simple notification, et seulement s'il y a des gains.
- **Invites de vol** : elles ne s'affichent pas quand Studio n'est pas au premier plan. Je n'ai pas remis Studio devant.
  - Le test du joueur réel (vol puis téléportation) a donc été fait avec le **voleur de test du jeu**, qui passe par le vrai `EggService.pickUp`.
- La surveillance des déplacements ne connaît pas les téléportations voulues par le jeu (réapparition, commandes d'administration). Elles ne lèvent pas de signalement de vitesse, mais un administrateur qui téléporte un joueur portant un œuf le lui ferait perdre (signalé dans le journal).
- Les tolérances (×1,5 ; +6 studs/s ; 3 mesures) sont **PROVISOIRES**. Elles sont à valider avec de vrais joueurs sur mobile, où la latence est plus forte.
