# Phase 1 — Assistance contextuelle non bloquante (2026-12-14)

## Ce qui change pour le joueur
- **Plus de tutoriel imposé.** Tout est permis dès la première connexion : invites, menus, zone sauvage, Roll, vente.
  Aucun ordre, aucune caméra imposée, aucune zone assombrie, aucun menu ouvert d'office.
- **Une seule indication à la fois**, courte, en bas de l'écran (bulle « Conseil »). C'est toujours la première
  indication **pas encore connue** ET **faisable maintenant** (ex. pas « vends tes orbes » sans orbe).
- **Validation automatique** : l'indication disparaît dès que le joueur fait l'action, même sans l'avoir lue, même
  dans le désordre (« Bien joué : … »). Une action faite avant l'indication la valide aussi.
- **Silence** quand le joueur porte un œuf (vol, poursuite) ou est en duel. La nuit, rien n'est proposé dans la zone
  sauvage.
- **Boutons** : « Plus tard » (repousse cette indication 5 min, PROVISOIRE) et « Masquer l'aide » (niveau « aucun »,
  sans confirmation, réversible).
- **Réglages → Aide** : niveau Complète / Discrète (bulle repliée, sans flèche ni chemin) / Aucune ; chemin lumineux
  au sol **facultatif** (désactivé par défaut) ; **grimoire** permanent : toutes les indications déjà vues.
- **Écran « Content de te revoir »** : supprimé à la connexion (il bloquait les invites). Remplacé par une notification
  « Pendant ton absence : +X pièces · N œufs prêts », et seulement s'il y a des gains.
- Conservés hors de l'aide : premier Roll garanti Commun (250 pièces), premier œuf en 30 s.
- Anciens joueurs : leurs étapes du tutoriel sont converties (rien n'est reproposé) ; tutoriel fini ou passé → « Discrète ».

## Fichiers
`Shared/Logic/Assistance.luau` (logique pure), `AssistanceService.luau` (remplace `TutorialService`, supprimé),
`Client/UI/Tutoriel.luau` (bulle), `Client/UI/AideTextes.luau`, `Client/UI/Ecrans/Reglages.luau` (page Aide),
`OfflineService.luau`, `Hud.luau`, `EggService.luau`, `LizardService.luau`, `RollService.luau`, `Net.luau`
(remote `Assistance`, validée par `Guard.on`), `Session.luau`, commande Studio `assist`.

## Tests automatiques (Lune) — `tests/assistance.spec.luau`
Ordre et identifiants ; validation hors ordre ; silence (œuf, duel) ; nuit ; report « plus tard » ; 3 niveaux ;
conversion de l'ancien tutoriel ; Roll garanti ; premier œuf ; **20 joueurs aléatoires × 2 000 actions qui ignorent
tous les conseils** : jamais d'erreur, jamais plus d'une indication, jamais d'indication impossible, jamais rien
pendant un vol. `tools/check.sh` : TOUT EST VERT (22 595 assertions).

## Tests RÉELS dans Roblox Studio (Studio en arrière-plan, profil `ESSAI_p1_assist_<id>`)
| Test | Résultat |
|---|---|
| Profil neuf | schéma 2, assistance « complet », chemin désactivé ; conseil `rejoindre_base` ; **invites actives** ; aucune fenêtre ouverte |
| Bulle (client) | « Conseil · Bienvenue ! · Rejoins ta base : la flèche te montre où elle est. · Plus tard · Masquer l'aide » |
| Joueur qui **ignore** le conseil et part dans la Prairie (il faisait nuit) | aucun blocage. 1er passage : renvoyé au village par la nuit avant le contrôle de 0,5 s, non compté ; 2e passage : `zone_sauvage` appris |
| Retour à la base | `rejoindre_base` validé seul → conseil suivant `poser_dragon` |
| Niveaux | discret : même conseil, affichage replié ; **aucun : plus aucun conseil** ; complet : revient |
| « Plus tard » | conseil masqué (nil) ; action invalide (`pause`) ignorée par le serveur ; `chemin_on` enregistré |
| Pose du dragon (vraie remote) | conseil suivant `premiere_orbe` |
| Premier Roll (vraie remote) | Basilic Junior, **Commun, 250 pièces** ; conseil suivant `lezard_transporte` |
| Déconnexion → reconnexion | 6 connaissances + grimoire conservés ; aucune ré-proposition ; **pas d'écran « Content de te revoir »** (gains nuls) ; invites actives |
| Sortie serveur | aucune erreur |

## Limites (signalées)
- **Pas de vidéo** de l'assistance : Studio n'était pas au premier plan (accord demandé).
- Un passage très court dans la zone sauvage (moins de 0,5 s, ex. renvoyé par la nuit) n'est pas compté : sans
  conséquence (le conseil reste affiché, rien n'est bloqué).
- Les textes sont ceux de l'ancien tutoriel, raccourcis pour 4 d'entre eux : relecture souhaitée.
- Testé sur PC seulement ; la bulle n'a pas été vue sur téléphone dans cette phase.
- Durée du report (5 min) : PROVISOIRE.
