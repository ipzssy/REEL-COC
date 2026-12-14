# Sécurité (contrôle qualité phase 1, §5)

## A. Tests réels dans Studio (place privée de test, 2026-12-14, version 172)
Commande `StudioTest securite` (`StudioTestHook.luau`), vrais services du serveur, profil vierge `cq_securite`
(aucune sauvegarde de joueur touchée ; les voleurs sont des personnages de test sans sauvegarde).

```
OK   prise simultanée du même œuf : 1 porteur(s) (attendu 1)
OK   déconnexion avec l'œuf : le nid reste vide pendant le retour
OK   l'œuf revient au nid (10 s prévus)
OK   reconnexion rapide : un seul œuf porté, par la nouvelle session
OK   départ signalé deux fois : aucune erreur
OK   après le double départ : un seul œuf, revenu au nid
OK   téléportations du jeu (7) + course à 60 studs/s (332 studs) : 0 signalement(s)
```
Console : aucune erreur.

| Point demandé | Résultat |
|---|---|
| Déconnexion imprévue avec un œuf | L'œuf revient au nid ; il n'est jamais dupliqué. |
| Reconnexion rapide (même joueur) | L'ancienne session ne garde rien, la nouvelle peut voler normalement. |
| Actions simultanées | Deux voleurs dans la même image : un seul obtient l'œuf. |
| Duplication | Aucun œuf en double, même avec un départ signalé deux fois. |
| Monture (60 studs/s donnés par le serveur) | Aucun signalement. |
| Téléportations légitimes (accueil, zone sauvage, sauts courts) | Aucun signalement. |

## B. Latence et faux positifs (simulation, `tests/securite_reseau.spec.luau`)
La détection des mouvements (`MoveWatch`) a été rejouée avec des réseaux simulés : ping, gigue, et coupures (le serveur
voit le joueur figé, puis le rattrapage d'un coup).
- Réseaux bon, mobile et mauvais (300 ms, coupures de 2 s) × vitesses 14, 18, 33, 40, 60 × 200 parties : **0 faux positif**.
- Téléportations : comptées comme des sauts, **0 signalement**.
- Tricheurs ×2 et ×3 : signalés dans 50 parties sur 50.
- Œufs : un honnête avec 300 ms d'avance est accepté ; une téléportation vers le village est refusée.
- 68 vérifications, toutes réussies.

## Limites restantes (à connaître)
- Un tricheur à ×1,4 n'est **pas** détecté : la marge choisie pour éviter les faux positifs sur mauvais réseau le laisse
  passer. Il reste borné par les contrôles de plausibilité des œufs.
- Les déconnexions réelles d'un vrai client (fermeture du jeu, perte du Wi-Fi) n'ont pas été testées sur appareil :
  le test simule le départ côté serveur (`simulateLeave`), qui suit le même chemin que `PlayerRemoving`.
- Un seul vrai joueur dans la partie de test ; pas de test à 4 joueurs réels.
