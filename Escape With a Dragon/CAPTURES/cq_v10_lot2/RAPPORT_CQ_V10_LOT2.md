# Escape With a Dragon — CQ V10, lot 2 : rapport (partie hors Studio affiché)

Date : 13 décembre 2026. Place privée de test, version 139. Consigne : `CQ_V10_LOT2_INSTRUCTIONS.md`.

**État :** les corrections graphiques, l'export reproductible, l'analyse F4, la mémoire et l'identification du contenu
`203785492` sont faits. Les preuves à l'image dans Roblox (63 vues, vidéos, gardiens, compagnons, œufs, tutoriel à
5 profils, FPS) ne sont PAS faites : elles demandent de mettre Studio au premier plan, ce qui attend l'accord du
propriétaire. Aucun rendu Blender de ce dossier n'est une preuve Roblox.

## 1. Corrections graphiques ciblées (biomes 4 à 9)

| Biome | Correction | Où | Vérifié |
|---|---|---|---|
| Marais | Eau jusqu'au bord du chemin (37 studs au lieu de 42), teinte plus présente (3f8a74), transparence 0,22 au lieu de 0,35, reflet 0,18 ; 40 groupes de nénuphars au lieu de 26, plus près du chemin. Le relief creusé suit automatiquement la nouvelle eau. | `cq8.py`, `Monde9.luau` | rendu Blender ; Roblox : à l'image |
| Glace | Rien changé (cristaux à facettes conservés). Aurore jour/nuit : à vérifier à l'image. | — | à l'image |
| Volcan | Chemin lisible : dalles et cendres plus CLAIRES que le chemin (les dalles sombres faisaient des trous) ; orgues basaltiques et roches en strates (17 formations nouvelles) ; lave remontée à −0,05 (était −0,2) pour être vue depuis le chemin. | `cq10.py`, `cq8.py` | rendu Blender ; Roblox : à l'image |
| Électrique | Rien changé (identité conservée). Arcs déjà tenus à 20 studs des nids et du gardien (lot 1). Joueurs et réduction des effets : à vérifier à l'image. | — | à l'image |
| Cristal | Dalles du chemin plus claires que le chemin (plus de trous) ; cristaux en verre moins surexposés côté Roblox (teinte plus saturée ×0,72 au lieu de ×0,8, reflet 0,08 au lieu de 0,15). | `cq10.py`, `Monde9.luau` | à l'image |
| Céleste | Cailloux du chemin blanc-or pâle et deux fois moins nombreux ; pierres de bordure pâles (plus d'orange) ; palais ×1,3 ET quatre flèches blanches à pointe dorée (46 + 14 studs). | `biomes9.py`, `cq10.py` | rendu Blender ; Roblox : à l'image |

**Erreur corrigée du lot 1 :** le rapport du lot 1 disait le palais agrandi ×1,3. C'était faux : la retouche
s'exécutait AVANT la construction du palais et ne trouvait rien. Corrigé (`cq10.post`, appelé après la structure
emblématique). Le palais est agrandi pour la première fois dans ce lot.

**Collisions :** tout le décor des maquettes (passerelle, colonnes, palais, roches) est posé SANS collision ; le sol et
les collisions de jeu restent ceux de `WorldBuilder`. Les colonnes ne peuvent donc pas bloquer un joueur. À confirmer en
marchant dans Studio.

**Exports reproductibles :** la graine des modèles répétés utilisait `hash()` de Python, qui change à chaque lancement.
Remplacée par `zlib.crc32` (`biomes9.py`, `gardiens5.py`). Preuve : le Volcan exporté deux fois de suite donne deux
fichiers JSON identiques octet pour octet (391 pièces les deux fois).

Exports du lot 2 (pièces / modèles / triangles) : B4 409 / 75 / 111 k ; B5 352 / 61 / 92 k ; B6 408 / 65 / 88 k ;
B7 405 / 66 / 95 k ; B8 759 / 143 / 99 k ; B9 238 / 55 / 93 k. Modèles Roblox : B4 112512591988883, B5 115841497546209,
B6 134708283900482, B7 131785737437302, B8 105248436556967, B9 72602526997857 (anciens dans `ArchivesMonde9`, `_CQ10lot1`).

Comparaisons lot 1 / lot 2 (rendus Blender seulement) : dossier `avant_apres/`.

## 2. Contenu `rbxassetid://203785492`

C'est un **son** (« Pop Close Sound », type 3 = Audio) publié par un autre créateur. Il n'est référencé nulle part dans
la place (8 797 objets inspectés en Édition, 19 378 en jeu côté client, toutes propriétés de contenu) ni dans les
scripts du projet. La demande vient très probablement d'un plugin de Studio. L'avertissement n'a aucun effet sur le
jeu. Non corrigeable dans le projet ; à confirmer en désactivant les plugins un par un (action de l'utilisateur).

## 3. Économie F4 (aucun prix modifié)

Mesures : `mesures/f4_strategies.csv` (20 graines par profil), graphique `graphiques/f4_strategies_temps_de_jeu.png`.

| Profil | Heures réelles | Heures de jeu | Biome médian (min–max) | Force méd. | Vitesse méd. | % biome 10 | % biome 12 |
|---|---|---|---|---|---|---|---|
| Actif | 30 | 30 | 10 (8–11) | 1 | 13 | 80 | 0 |
| Actif sans Renaissance | 30 | 30 | 4 | 0 | 0 | 0 | 0 |
| Actif sans force ni vitesse | 30 | 30 | 4 | 0 | 0 | 0 | 0 |
| Prudent | 30 | 30 | 12 | 1 | 18 | 100 | 100 |
| « Explorateur » | 30 | 30 | 7 (6–8) | 0 | 8 | 0 | 0 |
| Monture + 3 compagnons | 30 | 30 | 10 (10–12) | 0 | 13 | 100 | 5 |
| Occasionnel 2 h/jour | 60 | 5 | 4 (4–5) | 0 | 0 | 0 | 0 |
| Occasionnel 2 h/jour | 360 (15 j) | 30 | 10 (8–12) | 1 | 13 | 85 | 5 |
| Occasionnel 2 h/jour | 720 (30 j) | 60 | 12 | 1 | 18 | 100 | 100 |
| Soir 1 h/jour | 720 (30 j) | 30 | 10 (8–12) | 1 | 13 | 95 | 5 |
| Soir 1 h/jour | 1 440 (60 j) | 60 | 12 | 1 | 18 | 100 | 100 |

### 3.1 Pourquoi les profils occasionnels « progressaient beaucoup moins loin »
Le lot 1 comparait des **heures réelles** : 60 h réelles d'un joueur à 2 h par jour ne font que **5 h de jeu**. À temps
de jeu égal, les occasionnels avancent comme les actifs : biome 10 en 30 h de jeu, biome 12 en 60 h de jeu
(30 jours à 2 h/jour, 60 jours à 1 h/jour). La progression hors ligne compense une partie de l'absence. **Les 12 biomes
sont atteignables gratuitement sans longues sessions**, mais il faut de nombreuses semaines à 1 h par jour.

### 3.2 Pourquoi la force reste à 0 ou 1
Le simulateur décide l'accès à un biome avec **un seul œuf moyen de 4,6 kg**. Avec ce poids, la force ne sert plus au-delà
du niveau 2 ou 3 (la pénalité de poids disparaît à force 5 + 2 × niveau ≥ 2 × poids). Il n'achète donc jamais de force.
Dans le jeu, la force est utile pour les gros œufs. Niveau de vitesse nécessaire pour transporter un œuf jusqu'au
biome 12, selon le niveau de force (calcul avec les formules du jeu) :

| Œuf (poids, part des apparitions) | Force 0 | Force 5 | Force 10 | Force 25 | Force 50 |
|---|---|---|---|---|---|
| Petit (2 kg, 40 %) | 16 | 16 | 16 | 16 | 16 |
| Moyen (4 kg, 30 %) | 18 | 18 | 17 | 17 | 17 |
| Demi-grand (7 kg, 17 %) | 24 | 20 | 19 | 19 | 18 |
| Grand (11 kg, 9 %) | impossible | 22 | 22 | 21 | 19 |
| Gros (16 kg, 4 %) | impossible | impossible | 25 | 23 | 20 |

**Conclusion :** la vitesse a une vraie utilité (c'est elle qui ouvre les biomes). La force a une vraie utilité pour les
œufs Grand et Gros (sans force, impossibles à rapporter dans les derniers biomes ; ils valent ×1,5 et ×1,8), mais le
simulateur ne la voit pas. Au-delà du niveau 10-25, son gain devient faible.

### 3.3 Biome maximal atteint et biome accessible après Renaissance
Dans le jeu, la Renaissance remet à zéro l'argent et les emplacements de production, PAS la force ni la vitesse
(`RebirthService.luau`). Le biome accessible ne redescend donc jamais : **biome maximal atteint = biome accessible en fin
de simulation**, pour toutes les graines. Le chiffre du rapport est ce biome accessible.

### 3.4 Médiane d'accès au biome 10
Elle est calculée **uniquement sur les graines qui l'atteignent** (8 sur 100 au lot 1 pour l'actif plafonné à
10 Renaissances ; 16 sur 20 ici sans plafond). Ce n'est pas le temps d'un joueur typique. Le rapport doit toujours
l'écrire « médiane des joueurs qui y arrivent (n = …) ». Dans le CSV : colonnes `acces_b10_med_h_reussis` et `n_b10`.
Le lot 1 plafonnait aussi l'actif à 10 Renaissances : d'où le biome 8 ; sans ce plafond il atteint le biome 10.

### 3.5 Défauts du simulateur trouvés
- Un seul poids d'œuf (voir 3.2).
- La valeur d'un nouveau biome = revenu / durée d'exploitation. Le profil « explorateur » (durée 120 min au lieu de 30)
  valorise donc MOINS les biomes et achète moins de vitesse : il fait l'inverse de son nom (biome 7).
- Sans Renaissance, l'actif n'achète jamais de vitesse en 30 h : son revenu reste trop bas pour que la règle de
  rentabilité du simulateur accepte l'achat. Un vrai joueur achèterait sans doute plus tôt.

### 3.6 Solutions proposées (RIEN n'est appliqué)
1. Simulateur : transporter le plus gros œuf possible parmi les 5 tailles, avec leur valeur (×1 à ×1,8) — mesurera
   l'utilité réelle de la force.
2. Simulateur : corriger la valeur d'un biome et le profil « explorateur » ; rendre les achats de vitesse plus
   humains (seuil de rentabilité plus long).
3. Chronométrer dans Studio (accord nécessaire) : durée d'un vol d'œuf par biome, revenu par minute aux premiers
   biomes, pour recaler le simulateur.
4. Jeu, seulement si la relecture le demande ensuite : afficher dans l'interface le biome accessible avec la vitesse
   actuelle et le poids maximal transportable selon la force (aucune valeur changée).

### 3.7 Non fait
Comparaison avec des actions réelles chronométrées dans Studio.

## 4. Performances et mémoire

Mesuré Studio en ARRIÈRE-PLAN (`mesures/memoire_studio_arriere_plan.csv`) : mémoire totale 1 658 Mo (client et serveur
sont le même processus en partie solo Studio : non séparables), sons 37,8 Mo (21 objets Sound, aucun en lecture au
village), textures 138,5 Mo, 75 652 instances côté client, 7 224 pièces dans Workspace, serveur 59,1 Hz.
**Non mesuré :** FPS (Studio doit être affiché), 4 joueurs simultanés, bases pleines, gardiens actifs, profils graphiques,
temps de chargement. Aucun appareil réel (téléphone, tablette) n'a été testé.

## 5. Synchronisation

`tools/check.sh` : TOUT EST VERT (22 377 vérifications). Empreintes GitHub = Studio pour les 8 scripts touchés
(`mesures/empreintes_scripts.csv`). Place privée, version 139.

## 6. Reste à faire (séance Studio, accord nécessaire)
Voir `DEFAUTS_RESTANTS.md`.
