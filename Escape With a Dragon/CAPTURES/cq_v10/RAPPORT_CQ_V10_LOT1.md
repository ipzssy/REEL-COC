# Escape With a Dragon — Contrôle qualité V10, rapport du lot 1

Date : 13 décembre 2026. Place privée de test, version 138. GitHub : commits 89c6679 et c1fb227 (branche claude/escape-dragon-roblox-game-xn099v).

Ce document fait le point sur le premier lot de corrections demandées par le contrôle qualité V10. Il dit ce qui est fait, ce qui est vérifié, et ce qui ne l'est pas encore. Aucun résultat n'est inventé : quand une chose n'a pas été vue ou mesurée, c'est écrit.

## 1. Résumé

- **Fait et testé par le code :** premier Roll du tutoriel garanti Commun, textes du tutoriel, flèche au sol retirée en fin de tutoriel, sons égalisés, simulation F4 sur 100 graines.
- **Fait et posé dans Roblox Studio, mais pas encore vu dans Roblox :** corrections du décor des biomes 1 à 9 (sols de chemin, eau, lave, glace, éclairs, cristal, céleste).
- **Pas commencé :** biomes 10 à 12. La consigne demande d'abord de vérifier les corrections des biomes 1 à 9 à l'image.
- **Pas fait :** séance Studio au premier plan (captures, vidéos, gardiens, compagnons, performances). Elle demande l'accord du propriétaire, car elle prend l'écran.

## 2. Contenu du dossier envoyé

- Ce document (images intégrées).
- Dossier « sons » : 3 extraits MP3 des ambiances.
- Dossier « videos_CQ_V9_avant_corrections » : 6 vidéos filmées dans Studio pendant le contrôle V9. Elles montrent l'état AVANT ce lot, pas les corrections.

## 3. Tutoriel

- Le premier Roll du tutoriel donne toujours un lézard Commun, adoptable pour 250 pièces. La garantie ne joue qu'une fois par profil (champ de sauvegarde « tutoRollGaranti »). Les Rolls suivants suivent les chances normales.
- Nouveaux textes à l'étape du Roll : « Le Roll est gratuit. Ton premier lancer donne un lézard Commun, adoptable pour 250 pièces. »
- Nouveaux textes à l'étape de l'adoption : « Touche Adopter : il rejoint ton équipe et transporte tes orbes. » et « Lancer ne coûte rien ; adopter coûte le prix affiché sous le lézard. »
- Si le joueur n'a pas assez de pièces, une barre de progression s'affiche avec « Il te manque X pièces : tes dragons les produisent. Vends tes orbes pour aller plus vite. »
- La flèche jaune qui restait près du collecteur est corrigée : à la fin du tutoriel, toutes les pièces du tutoriel posées au sol sont détruites.
- **Tests :** 10 nouvelles vérifications automatiques sur la garantie. Toute la batterie passe (22 377 vérifications).
- **Pas encore fait :** rejouer les 16 étapes avec plusieurs profils débutants neufs dans Studio. Au contrôle V9, le défaut était un Roll Rare à 4 410 pièces à l'étape 15 ; il devrait avoir disparu, mais ce n'est pas encore vu en jeu.

Captures du tutoriel au contrôle V9 (avant correction), pour référence :

![Tutoriel V9, étape 15 : le lézard proposé était trop cher (défaut corrigé dans ce lot, pas encore revu en jeu)](../cq_v9/tuto_15_lezard_trop_cher.jpg)

![Tutoriel V9, étape 16 : fin du tutoriel](../cq_v9/tuto_16_termine_index.jpg)

## 4. Décor des biomes 1 à 9

### 4.1 Ce qui a changé

- **Chemins :** chaque biome a maintenant un sol de chemin propre. Prairie : plaques claires et cailloux. Forêt : racines basses et feuilles. Désert : rides de sable. Marais : bois et vase. Glace : givre. Volcan : basalte. Électrique : circuits lumineux. Cristal : éclats violets. Céleste : pavage blanc avec rosaces et liserés dorés. Les distances, collisions et vitesses ne changent pas : le sol de jeu reste le même, seul l'aspect change.
- **Marais (4) :** le terrain est creusé sous l'eau (jusqu'à 2,2 studs), avec des berges. Les planches de la passerelle sont plus épaisses (0,8). La passerelle et le sol du chemin sont affichés en pleine précision, pour éviter qu'ils se simplifient de loin.
- **Glace (5) :** les cristaux sont en verre à facettes, avec plusieurs tons de bleu et de blanc et des formes variées.
- **Volcan (6) :** les « dalles sombres flottantes » étaient en fait les nuages d'orage du biome Électrique, qui débordaient de 40 studs sur le Volcan. Ils sont remis à leur place. Le terrain est creusé le long des rivières de lave (1,6 studs), avec un lac au bout.
- **Électrique (7) :** les sources d'énergie ont des socles rocheux et des câbles de cuivre. Aucun arc électrique n'est posé à moins de 20 studs d'un nid ou du gardien.
- **Cristal (8) :** la seconde arche est différente de la première (taille, couleurs, rythme), et les arches de la grotte varient.
- **Céleste (9) :** le vert des îles est plus doux. Le palais est 1,3 fois plus grand. Les cascades des îles sont plus larges, avec de l'écume.

### 4.2 Avant / après (rendus Blender)

Important : les images suivantes sont des rendus du décor dans Blender, faits à partir des mêmes fichiers que ceux envoyés dans Roblox. Ce ne sont PAS des captures de Roblox. L'eau, le verre et la lumière ne rendront pas exactement pareil dans Roblox. À gauche l'état du contrôle V9, à droite l'état après ce lot. Dans les vues aériennes, les voiles verts en haut de l'image sont l'aurore du biome Glace voisin : elle n'apparaît que dans l'aperçu Blender, le jeu la masque hors du biome 5. Les rendus sont rapides (960 × 540), donc un peu flous.

{{RENDUS}}

### 4.3 Vérifications faites dans Roblox Studio (sans affichage)

- Les 9 modèles ont été envoyés sur Roblox et acceptés par la modération. Ils sont importés dans la place privée ; les anciennes versions sont gardées dans un dossier d'archives.
- Dans une partie de test, le décor se construit sans erreur de script.
- Les 9 sols de chemin sont présents. L'eau du marais est à 0,35 de haut, en verre transparent à 35 %. La lave est en matériau lumineux. Les cristaux de glace sont en verre transparent à 18 %.
- Un avertissement existait déjà avant ce lot : un contenu « rbxassetid://203785492 » refuse de se charger. Il ne vient pas du code du projet ; il reste à identifier dans la place.

### 4.4 Ce qui n'est pas encore vérifié

- Le rendu réel dans Roblox de l'eau, du verre, des nouveaux sols et des éclairs, de jour comme de nuit.
- L'aurore de la Glace de jour et de nuit.
- Le Céleste : vérifier qu'aucune colonne ne gêne les nids ou le gardien.
- **Problème connu :** dans le Volcan, le nombre d'objets de décor est passé de 473 à 398 d'une exportation à l'autre. La cause probable est un tirage au hasard non reproductible dans les scripts Blender, présent avant ce lot. À corriger.

## 5. Sons

- Le volume des 9 ambiances variait de 6,3 dB (de −17,6 à −23,9 LUFS). Les volumes du jeu sont maintenant réglés pour que toutes soient au même niveau (−21 LUFS).
- Les raccords de boucle sont propres pour les 9 sons : aucun saut audible au moment où la boucle recommence.
- En traversant les biomes, deux ambiances au plus jouent en même temps (pendant les fondus), et il n'y a pas de trou de son.
- **Non mesuré :** la mémoire utilisée par les sons dans Studio.
- **Non validé :** la qualité artistique des sons. Les 3 extraits joints sont à écouter : « 01_neuf_ambiances_12s » (12 secondes de chaque biome), « 02_raccords_de_boucle » (le moment où chaque boucle recommence), « 03_traversee_biomes_1-9 » (traversée continue avec les fondus du jeu).

## 6. Économie : réglage F4 sur 100 graines

Simulation seulement. Les joueurs simulés n'achètent rien en Robux. Les prix n'ont pas été augmentés.

Profils : « Actif » joue 30 h en renaissant dès que possible. « Occasionnel » joue 2 h par jour sur 60 h réelles. « Soir » joue 1 h par jour sur 60 h réelles. « Prudent » joue activement 60 h et achète tout avant de renaître.

| Profil | Biome final, médiane | Moyenne | P10 – P90 | Min – max | Renaissances (médiane) |
|---|---|---|---|---|---|
| Actif, 30 h | 8 | 7,9 | 7 – 8 | 6 – 10 | 10 |
| Occasionnel, 60 h | 5 | 4,6 | 4 – 5 | 4 – 6 | 5 |
| Soir, 60 h | 4 | 4,0 | 4 – 4 | 4 – 4 | 3 |
| Prudent, 60 h | 12 | 12,0 | 12 – 12 | 12 – 12 | 49 |

![Part des joueurs simulés qui atteignent chaque biome](images/f4_100_graines.png)

- Temps médian pour atteindre un biome. Actif : biome 5 en 4,3 h, biome 8 en 11 h, biome 10 en 12,2 h. Prudent : biome 8 en 5,7 h, biome 10 en 8,7 h, biome 12 en 15,1 h.
- Coûts cumulés médians. Actif : 39 millions en achats et 2,2 milliards en Renaissances. Prudent : 151 milliards en achats et 9 800 milliards en Renaissances.
- Force et vitesse : la force reste presque toujours au niveau 0 ou 1. La vitesse monte à 10 (médiane) chez l'actif et à 18 chez le prudent.
- **À retenir :** un joueur gratuit très actif peut atteindre le biome 12. Les joueurs qui jouent 1 à 2 h par jour restent aux biomes 4 et 5 après 60 h réelles.
- **Non fait :** comparaison de ces chiffres avec des actions réelles chronométrées dans Studio. « 2 h jusqu'au biome 12 » n'est pas un résultat réel.

## 7. Ce qui reste à faire dans ce contrôle

- Séance Studio au premier plan (avec accord) : captures avant/après des biomes 4 à 9 de jour et de nuit, vidéos des gardiens (repos, déplacement, poursuite, capture, retour au nid) et des compagnons, tutoriel avec plusieurs profils neufs, FPS et mémoire avec plusieurs joueurs, mémoire des sons.
- Biomes 10 à 12 (noms, structures, gardiens, 3 nids chacun, sons, transitions), après la vérification des biomes 1 à 9.
- Inventaire du village, vidéo continue du village au biome 12, rapport final du contrôle V10.

## 8. Questions pour la relecture

- Les choix de sol de chemin par biome conviennent-ils ?
- Les sons des 9 biomes sont-ils acceptables, ou faut-il en refaire ?
- Les résultats F4 (joueurs à 1-2 h par jour bloqués aux biomes 4-5) sont-ils acceptables tant que les prix ne bougent pas ?
