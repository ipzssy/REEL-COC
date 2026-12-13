# CQ V10 lot 2 — défauts et vérifications restants (2026-12-13, place v139)

## Non vérifié dans Roblox (Studio au premier plan, accord nécessaire)
- 63 vues : pour chaque biome 1-9, vue aérienne, hauteur de joueur, jour, nuit, 3 nids, gardien rapproché, transition.
- Traversée continue filmée des 9 biomes à vitesse normale.
- Eau du marais (transparence 0,22), verre de la glace, cristaux du biome 8 (surexposition), lave remontée, flèches du palais.
- Aurore de la glace en mouvement, jour et nuit ; surfaces lumineuses uniformes.
- Éclairs : jamais devant œufs, gardiens, joueurs ; option de réduction des effets ; pas de flash agressif.
- Collisions : passerelle, colonnes du Céleste (le décor n'a aucune collision : à confirmer en marchant).
- 8 animations des gardiens filmées ; pieds, ailes, queues, transitions, poursuite, capture, retour au nid.
- Compagnons (dragons, lézards) : suivi, collisions, fluidité, tremblements.
- 5 tailles d'œufs dans plusieurs biomes avec différents niveaux de force et de vitesse.
- Tutoriel : 5 profils neufs sans argent ni admin (16 étapes, adoption, aides, sauvegarde, reconnexion, flèches).
- FPS médians et à-coups ; 4 bases pleines, 84 dragons, 40 lézards, 4 joueurs, gardiens actifs, profils graphiques,
  transitions, temps de chargement.
- Bruitages des gardiens et transitions sonores écoutés en jeu.
- Chronométrages réels pour recaler F4.

## Défauts connus
- Simulateur F4 : un seul poids d'œuf (force sous-estimée) ; valeur des biomes et profil « explorateur » incohérents.
- Avertissement `rbxassetid://203785492` : son d'un autre créateur demandé par un plugin de Studio probablement ; pas
  dans le projet.
- Lot 1 : le palais ×1,3 annoncé n'était pas appliqué (corrigé au lot 2).
- Mémoire client et serveur non séparables en partie solo Studio (même processus) : il faut une partie à plusieurs
  clients pour les distinguer.
- Aucun test sur appareil réel.
