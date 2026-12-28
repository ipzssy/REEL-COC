# TESTS.md

## Audit avant lancement — 2026-12-22 au 28 (place privée v343 à v493, rien publié)

Chaque partie a son propre profil neuf (plus de 80 parties, `Audit_debutant_…`, `Audit_ui_…` puis `Audit_3d_…`) : la sauvegarde personnelle n'est ni
lue ni écrite. Le détail, défaut par défaut, est dans AUDIT_AVANT_LANCEMENT.md ; les images dans `CAPTURES/AUDIT_AVANT_LANCEMENT/`.

**Vu en jeu, Studio affiché (22 décembre)**

| Essai | Résultat |
|---|---|
| Partie débutant complète, sans aide ni accélération | nid atteint en 10,5 s, poursuite finie 5,9 s après le vol, œuf posé 14 s après le vol, introduction jusqu'à « libre » |
| Récolte et vente à pied | 15 orbes sur 15, vente de 0 à 696 pièces |
| 12 biomes, pitons, portes, falaises, Colisée, nuit, mutations, gardiens | regardés un par un, avant et après |
| Poursuite depuis le nid 3, capture, œuf repris au sol | bon ; aucune téléportation |
| Duel classé, cadeau du jour, deuxième éclosion | bons |
| Images par seconde dans la base d'un débutant, de jour | 53,7 en moyenne, pire image 39 ms, 295 dessins, 258 312 triangles, 2 305 Mo |

**Vu en jeu, Studio affiché (24 décembre, 11 h 51 à 12 h 20 ; planches `27`)**

| Essai | Résultat |
|---|---|
| Débutant, vraies touches, rien de donné | poursuite 0,1 s après le vol, finie en 7,8 s ; œuf posé en 11,6 s ; éclosion, monture, décollage et deux anneaux |
| Plan d'ouverture | bon ; un cerisier et une boule rose passaient devant l'œuf (F140, caméra déplacée au lot 23) |
| Titres de dix gardiens, premiers nids des biomes 5 à 12 | entiers, devant le décor |
| Dix fenêtres ouvertes devant le vrai décor | lisibles, portraits 3D présents |
| Deux vraies poursuites, dont une avec un œuf légendaire | gardien visible, boutons verrouillés, consigne unique |
| Fusion Or + Or → Diamant, deux fois ; duel d'entraînement | bons ; scène de fusion trop chargée (F427) |

**Vu en jeu après le lot 23, Studio réduit (24 décembre, PC et téléphone simulé ; planche `27f`)**

| Essai | Résultat |
|---|---|
| Première éclosion, puis une éclosion passée au retour arrière | 5,2 s après la pose ; plus rien de la coquille dans le monde |
| Fusion Or + Or → Diamant, un œuf posé pendant la scène | l'éclosion attend son tour ; panneaux de la base masqués, puis rendus |
| Vol, fuite et retour avec une annonce d'œuf rare, PC et téléphone | un message à la fois ; relevé automatique : aucune superposition |
| Trois incubateurs pleins, un œuf mûrit pendant le trajet | l'invite propose d'éclore, puis l'œuf porté prend la place |
| Cerisier, puis piton d'un nid perché, devant la caméra | transparents à 80 %, puis rendus |
| Débutant au format téléphone, du départ à la première carte | nid en 14,4 s de marche, poursuite de 6,5 s, aucune superposition |

**Vu en jeu, Studio affiché (24 décembre, 15 h 47 à 16 h 01 ; planches `28a` à `28c`)**

| Essai | Résultat |
|---|---|
| 188 vues : bases, village, Colisée, 12 biomes de jour et de nuit, fin du monde | corrections du lot 23 bonnes ; ce qui restait est corrigé au lot 24 |
| Scènes filmées : plan d'ouverture, vol, deux éclosions, fusion | bonnes ; lumière du premier œuf trop forte (F434) |
| Vrai Rebirth, filmé | caméra dans un panneau et éclair blanc (F437), scène refaite au lot 24 |
| Levier, cinq lézards tirés, panneaux de près | bons ; dessin des socles refait (F469) |
| Images par seconde, dix endroits | tableau dans OPTIMIZATION.md |

**Vu en jeu après le lot 24, Studio réduit (24 décembre ; tout est mesuré, l'image reste à regarder)**

| Essai | Résultat |
|---|---|
| Éclosion puis fusion de dragons Or | corps entier dès l'ouverture ; ornement à la bonne taille sur 578 images (treize fois trop grand avant, F465) |
| Dix lézards suivis pendant 55 s | aucun ne traverse un meuble de la cour (F467) |
| Achat du deuxième socle au panneau PROGRESSION | le socle remplace la dalle (F473) |
| Vrai Rebirth, duel d'entraînement, vol d'un œuf | scène de 9,5 s avec la nouvelle caméra ; duel entier dans l'arène refaite ; jauge lisible |
| Marcher vers l'arche du Colisée | arrêté à la herse ; « Entrer dans l'arène » au pupitre |
| La nuit | six rideaux allumés sur 360 studs à l'entrée de la zone sauvage |
| Piliers du biome 9 et géode du biome 8 devant le joueur | pierre et lumières s'effacent puis reviennent ensemble |
| Carte complète | 57 maillages retouchés en place, 12 762 pièces, 226 lumières, aucune erreur dans la console |

**Vu en jeu, Studio affiché (24 décembre, 18 h 41 à 18 h 55 ; planches `29a` à `29d`)**

| Essai | Résultat |
|---|---|
| 217 vues : bases à 0, 3, 6 et 9 Rebirths, village, Colisée, 12 biomes, nuit, fin du monde | corrections du lot 24 bonnes ; ce qui restait est corrigé au lot 25 |
| Scènes filmées : premières minutes, éclosion de jour et de nuit, tirage, vol, fusion, Rebirth, duel | bonnes ; cou des gardiens ouvert pendant le rugissement (F487) |
| Images par seconde, douze endroits | tableau dans OPTIMIZATION.md |
| Galerie des dragons mutés, images par seconde pendant une éclosion | pas filmée, pas mesurées cette fois |

**Vu en jeu après le lot 25, Studio réduit (24 décembre ; tout est mesuré, l'image reste à regarder)**

| Essai | Résultat |
|---|---|
| Rugissement d'un gardien | le cou reste accroché à la tête et au corps (écart 0,001 stud) |
| 75 s au biome 10, puis retour | les 21 têtes et griffes de la base sont là (F488) |
| Éclosion et fusion, animations réduites comprises | la carte montre le bon modèle dès son ouverture (F495) |
| Éclosion passée aussitôt | un anneau à 0,6 s, puis le bon modèle à 1,0 s (F508) |
| « Voir en grand » : dragon mutant, dragon de départ, téléchargement refusé | jamais de carte vide (F506, F507) |
| Vrai Rebirth | la caméra finit côté cour, jamais dans le crâne |
| Levier du Roll | l'invite disparaît pendant le tirage, la touche passe toujours l'animation |
| Duel d'entraînement, PC et téléphone simulé | caméra en place dès la première image, textes à l'écart des dragons |
| Duel lancé en plein virage de vol, puis en pleine secousse d'éclosion | vue droite, jamais dans le vide (F510, F513) |
| Fusion avec un lézard explorateur | absent de l'image, opaque au retour (F514) |
| Enseigne de vente, margelle de la fontaine | plus haute que le plus grand lézard ; on tient debout dessus (F511, F512) |
| Douze portes, 30 chutes d'îles | un nom gravé par porte ; aucune ancienne chute |
| Biomes 10 et 11, jour puis nuit | exposition 0,55 → 1,40 et 0,45 → 0,85 |
| Champignons et rochers de lave refaits, devant le joueur | ils s'effacent toujours |
| Carte complète | 12 810 pièces, 226 lumières, aucune erreur dans la console |

**Vu en jeu après le lot 26, Studio réduit (26 et 27 décembre ; tout est mesuré, l'image reste à regarder)**

| Essai | Résultat |
|---|---|
| Textures des douze gardiens | en place sur les 205 pièces, 346 ressources chargées sur 346 |
| Texture d'avant et texture nouvelle affichées à l'écran | plus de fond noir (planche `30b`) |
| Sols des biomes 3 à 12 | chacun montre son nouveau maillage (1 et 2 inchangés) |
| Entrées des repaires, biomes 2, 6, 8 et 11 | aucune pile de roche |
| Falaise du biome 2 | six pièces, sans collision ; la colonne qui gêne la caméra s'efface à 80 %, rien ne bouge vu du chemin |
| Visite 3D courte, 83 vues | jouée en entier en 2 min 28 s, aucune vue ni aucun gardien manquant, console propre |

**Mesuré en jeu après le lot 27, Studio réduit (28 décembre ; tout est mesuré, l'image reste à regarder)**

| Essai | Résultat |
|---|---|
| Gueules des dragons (F516) : 36 dragons, les sept jeux d'animations, deux minutes ; monture, dragons au travail, éclosion d'un œuf de volcan | la mâchoire ne monte plus jamais ; elle descend de 32° au rugissement, de 34° quand le dragon se présente après l'éclosion, de 18° au dépôt et de 15° à la collecte |
| Console pendant cet essai | aucune erreur du jeu (une ressource ancienne déjà connue, sans effet) |

**Trois dragons proposés (lot 27), contrôlés dans Blender seulement** : ils ne sont pas dans le jeu.

| Contrôle | Résultat |
|---|---|
| Sommets sans os, sommets à plus de quatre os, triangles nuls, dépliage hors de l'image | 0 pour les trois |
| Direction des os par rapport au squelette de la famille | écart 0° : les animations du jeu leur vont |
| Étirement de la peau pendant les 20 à 22 animations de la famille (1 = aucun ; dépassé par une arête sur mille) | Ventelot 1,60, Galopin 1,92, Bourdrake 2,06, à la toilette, où la tête se retourne vers l'aile ; 1,67 au plus pour tous les autres gestes |
| Fichier FBX relu et comparé au modèle | mêmes os, mêmes poids, même taille, même nombre de triangles |
| Clignement, gueule ouverte et fermée, sommeil, vol, nuit, à côté d'un joueur | regardés un par un (planches `31b` à `31d`) |

Mesuré hors de Studio, sur les maillages du jeu : écart de couleur moyen du sol de 1 à 45 avant et de 0 à 2 après, aux huit frontières ;
aucun trou entre deux biomes.

**Vu en jeu, Studio réduit (22 au 24 décembre)** : l'interface et les mesures sont réelles, la 3D n'est pas affichée.

| Essai | Résultat |
|---|---|
| Tous les boutons de toutes les fenêtres, un par un | tout répond ; défauts F215 à F223 trouvés et corrigés |
| Contrôle automatique de l'interface (textes coupés, boutons trop petits ou superposés) | 0 remarque sur 13 fenêtres, PC, téléphone, tablette et télé |
| Déconnexion 2 s avant l'éclosion du premier œuf, puis retour | l'œuf éclot seul, l'introduction reprend à la bonne étape |
| Gardien : fuite vers le fond, complice resté dans le biome, retour | abandon à 64 studs, complice poursuivi aussitôt, chasse reprise au retour |
| Nid perché : rester debout sur la plateforme avec l'œuf | le gardien s'envole, capture en 5,8 s, il se pose avant de ramasser |
| Nuit : rattrapé 25 s après la tombée de la nuit | ramené au village |
| Monture : achat, changement de rôle, fusion en selle | jamais désarçonné |
| Duel lancé pendant une fusion puis pendant une éclosion | la caméra revient au duel, interface rendue à la fin |
| Rebirth validé en vol, puis passé dès le début | aucune scène en vol ; caméra rendue derrière le joueur |
| Conseils affichés pendant 12 s | 720 images, aucune au-delà de 23 ms (prouve l'absence de saccade, pas les images par seconde) |
| Vraie fusion, deux habitats achetés, vrai Rebirth | 595 + 595 → 860 pièces par minute ; argent à 0, ventes × 2, cadeaux × 1,5, 2 habitats |
| Au doigt sur téléphone simulé : œuf posé, éclos, dragon monté, décollage, atterrissage | bon ; boutons de 42 à 66 pixels |
| Sept lézards tirés puis adoptés, récolte au collecteur | sept orbes dans le sac, vendues sur le tapis vert |
| Décor entre la caméra et le joueur | effacé, puis rendu (mesuré ; image à regarder) |
| Les 48 nids après retouche | œuf posé sur son coussin (mesuré ; image à regarder) |
| Voleur arrêté 26 studs derrière la frontière du fond, biome 1 | poursuite finie |
| Compagnon rappelé pendant qu'on monte le premier dragon ; échange de compagnon, base pleine | chacun revient à sa place, un seul message |
| Duel : abandon entre deux manches | l'écran de résultat reste |
| Bandeau de l'introduction et de la recherche d'un adversaire, neuf formats | texte entier, rien de couvert, boutons d'au moins 42 pixels au doigt |
| Cadeaux du jour sur PC, téléphone et télé | la fenêtre ne se rouvre pas seule ; « Récupérer » choisi d'avance à la manette |
| Premier dragon compagnon, monté, descendu ; place gardée ; changement de rôle en vol | chacun garde sa place, refus expliqués |
| Voleur arrêté 13 puis 17 studs derrière la frontière du fond, biome 1 | œuf repris, puis abandon : plus de zone morte |
| Recherche d'un adversaire avec une fenêtre, un nid, une annonce ou un conseil à l'écran | rien de caché ; elle s'efface puis revient |
| Fenêtres à cartes, 60 dragons sur PC | pire image à l'ouverture : Dragons 156 → 56 ms, Montures 128 → 56, Compagnons 132 → 39 ; aucune case vide en défilant |
| Menu Dragons, 200 dragons, Galaxy A06 simulé | pire image 73 ms à l'ouverture ; aucune case vide en défilant |
| Vol au-dessus des 12 biomes, réglage téléphone, quatre bases pleines | 3 498 images, pire 28 ms : aucun à-coup causé par les scripts (ce n'est pas une mesure d'images par seconde) |
| Selle ou fiole changée en plein vol | refus expliqué, rien de consommé, le joueur ne tombe plus |
| Compagnons, Fusion, Dragons et Lézards sur iPad 9 et 10 simulés | rien ne dépasse, aucun bouton sous 30 pixels |
| Sélection à la manette, Xbox simulée (appuis simulés à la souris) | gardée à l'ouverture, après un long défilement et après la grande carte |
| Bouton « Vitesse », iPhone 7 simulé | 82 changements de taille avant, 3 après ; aucun avertissement |
| Nouvelles interfaces, PC : 18 menus ouverts l'un après l'autre | 0 remarque du contrôle automatique, rien ne reste à l'écran après fermeture |
| Nouvelles interfaces : Galaxy A06, iPhone 7, Redmi Pad, iPad 10, Xbox et petit PC simulés | fenêtres regardées une par une ; défauts F358 à F368 trouvés et corrigés |
| Nouvelles interfaces, vrais gestes | cadeau reçu, fusion Or → Diamant, deux œufs éclos, compagnon ajouté, Rebirth, vol et poursuite, duel d'entraînement, dix lézards mis au repos, sac rempli de 15 orbes |
| Nouvelle interface, vrai débutant sur PC, rien de donné | introduction entière, cadeau de 150 pièces, 9 orbes récoltés, vente de 150 à 567 pièces, Roll gratuit, premier lézard adopté (planche 26a) |
| Nouvelles interfaces après relecture : iPhone 7, Galaxy A06, Redmi Pad, iPad 10, Xbox simulés et PC | aucun recouvrement ; au doigt, rien sous 30 pixels, sauf un interrupteur dont toute la ligne réagit |
| Retour arrière pendant une éclosion, une fusion et un Rebirth, sur PC | la scène passe, puis la carte se ferme ; la fenêtre ouverte derrière est gardée |
| Fusion refusée faute d'argent au moment de confirmer | raison affichée, les deux dragons choisis restent |
| Menu Dragons, 60 dragons, ordinateur très occupé par d'autres programmes | meilleure ouverture 114 → 73 ms, meilleure fermeture 99 → 34 ms (interface seulement, pas une mesure d'images par seconde) |
| Mémoire : 27 ouvertures de fenêtres, trois tours des 12 biomes, 22 reconstructions de l'interface, 4 éclosions, 4 fusions, 7 duels | jeu : de 8,4 à 9,0 Mo côté joueur, 4,6 Mo côté serveur ; aucune accumulation |
| Coût des scripts du joueur, quatre bases pleines (`tools/studio/cout_scripts.luau`) | environ 2 ms par image ; le rendu n'est pas compté : ce n'est pas une mesure d'images par seconde |

**Appareils simulés par Studio** (jamais de vrais appareils) : iPhone 16 Pro, iPhone 7, Galaxy A06, iPad 9 et 10, Redmi Pad, Xbox,
PC 1366 × 768. Introduction complète au doigt sur iPhone et Galaxy A06.

**Automatique** : `tools/check.sh`, 273 136 assertions, aucune suite en échec. Les suites `arene_serveur`, `absence`, `annonces`
et `basereference` échouent bien sur l'ancien code.

**Relecture indépendante** : cinq relecteurs automatiques ont regardé les planches sans connaître les corrections. Leurs
remarques ont donné les fiches F300 à F315 ; quatre ont été écartées après contrôle dans le jeu. Quatre autres ont relu le code
des lots 12 à 18 : treize défauts réels, tous corrigés (F316 à F328). Le lot 19 : onze (F334 à F343). Le lot 20 : huit. Quatre (F348 à F351) confirmés par un second relecteur ; quatre (F352 à F355) jugés sur le code par moi seul, puis vus en jeu. F356 trouvé et reproduit en jeu.
Les nouvelles interfaces (lot 21) : cinq relecteurs (images et code), 29 remarques, toutes
traitées (F370 à F393). F394 et F395 trouvés en jeu.
Les images de la séance du 24 décembre : huit relecteurs, 96 remarques, corrigées au lot 23 (F396 à F430).
Celles de la deuxième séance : six relecteurs ; ce qui restait est corrigé au lot 24 (F434 à F482).
Celles de la troisième : six relecteurs ; ce qui restait est corrigé au lot 25 (F486 à F505). Le code du lot 25 a ensuite été relu
par quatre relecteurs indépendants, chaque défaut étant contre-vérifié : neuf défauts, tous corrigés puis rejoués en jeu (F506 à F514).
Suites ajoutées au lot 24 : `neon` (couleur que le joueur voit, 153 créatures comprises) et `mutationfx` (ornements des dragons
mutés) ; `basereference` suit les dix trajets des lézards entre les meubles.
Un essai oublié ne passe plus inaperçu : la suite `liste` échoue si un fichier `*.spec.luau` n'est jamais lancé ou si un nom de
suite n'existe pas (`premiereexperience` ne tournait plus).

**Pas encore vérifié**

- Studio affiché : image 3D du lot 25 (cou des gardiens, bases, village, Colisée, douze biomes, fin du Rebirth) et du lot 26 (sols
  entre les biomes, textures des gardiens, falaise du biome 2), gueules des dragons (lot 27), galerie des dragons mutés, images par seconde pendant une éclosion. Visite courte prête (`REVUE1` à `REVUE3`, tools/seance/LISEZ_MOI.md).
- Quatre vrais joueurs ensemble, vrais téléphones et tablettes, vraie manette (commandes de vol).

## Profil débutant en ligne — 2026-12-19 nuit (place privée v336, NON publiée)

- DataService : sur la place privée de test (AdminRoles.TestPlaces) seulement, ServerStorage « ProfilEssaiEnLigne » =
  « Debutant_1 » donne à chaque joueur un profil séparé « ESSAI_Debutant_1_<UserId> » (tout neuf la première fois) ;
  la vraie sauvegarde « P_<UserId> » n'est ni lue ni écrite. Place principale : code jamais actif.
- Place privée enregistrée **v336** = v333 + ce réglage, attribut posé. V323 et toutes les versions restent dans
  l'historique. **Non publiée** : la fenêtre de Studio est réduite et ne peut être restaurée qu'à la main.
- Pour revenir à la vraie sauvegarde : retirer l'attribut « ProfilEssaiEnLigne » de ServerStorage, enregistrer, publier.

## V324 corrections — synchronisation et essai (2026-12-19 soir, place privée v333, profil Essai_V324_fin1, accord écran 30 min)

| Étape | Résultat |
|---|---|
| Synchronisation (10 scripts) puis enregistrement | ✅ place privée **v333** (non publiée) |
| Œuf pris (E), retour à la base avec l'œuf, dépôt dans la couveuse | ✅ étapes oeuf → fuite → couveuse → incubation |
| Compte à rebours de la couveuse | ✅ gros chiffre lu à l'écran (« 1 ») |
| **Éclosion automatique** du premier œuf (sans E) | ✅ étape « monter » atteinte ~5 s après le dépôt |
| Vidéo | ❌ `video_capture` : délai dépassé puis « unable to get the file path » |
| Vue 3D | ❌ noire dans les captures (Studio en arrière-plan : le rendu 3D ne se fait pas) ; le HUD seul est capturé |

**Non vérifié en jeu, faute de temps et de rendu** : durée totale de l'intro, vol à travers le crâne, altitude en
plané, ailes des gardiens, poursuites terrestres et aériennes, alertes, production de la monture, Roll, lézards,
piste, tapis vert, cadeaux 3D, 12 nids perchés. Les tests Lune couvrent la logique (altitude, production réduite).
Défaut vu : appui sur E au mauvais endroit → « Impossible : pas assez d'argent » (un panneau d'achat proche du chemin).

## V324 corrections — 2026-12-19 (place privée v330, Studio RÉDUIT, profils isolés)
Invites déclenchées comme un appui sur E (ProximityPrompt:InputHoldBegin côté client), marche par Humanoid:MoveTo.
| Essai | Résultat |
|---|---|
| Intro la nuit (Essai_V324_nuit1, horloge 0 h) | joueur près d'un œuf du biome 1 : PAS renvoyé à la base ; 48 œufs disponibles |
| Levier du Roll | actionné à 6 studs : argent 0 -> 0 (tirage gratuit), socle « Adopter · 250 » |
| Sac rempli naturellement + tapis vert (0 lézard) | récolte réelle 15/15 ; marcher sur le tapis : sac 0/15, +696 pièces, sans touche |
| Adoption du premier lézard | payée au socle, serveur : 1 lézard ; plus aucun socle à adopter (pas de double) |
| Capture | œuf volé, gardien rattrape : œuf lâché, joueur déplacé de 0,0 stud (aucune téléportation) |
| Reprise de l'œuf | invite « Reprendre l'œuf » trouvée et utilisée : œuf de nouveau porté |
| Anciens joueurs (preparerMigration / verifierMigration) | MIGRATION RÉELLE CONFORME : 30 dragons, 3 lézards, argent, intro « libre » |
| Alertes après retour à la base | NON VÉRIFIÉ : Studio s'est fermé pendant l'essai |
| Vidéos, nids perchés, crâne v2 vu en jeu, ailes des gardiens, vol rapide | NON FAITS : Studio ne doit pas passer devant Netflix (consigne du propriétaire) |

## V324 corrections — partie filmée au clavier (2026-12-19, place privée v330, profil neuf Essai_V324_film1, accord du propriétaire)
Déplacements au clavier (W/A/D/Espace/E/F) et clics de souris dans le jeu ; caméra orientée par script pour diriger.
| Étape | Résultat |
|---|---|
| Premier œuf | colonne de lumière, anneau, étincelles bien visibles (capture 01) ; atteint à pied, E : œuf volé, poursuite lancée |
| Fuite | retour au village à pied, poursuite arrêtée, étape « couveuse » |
| Couveuse | E sur l'incubateur : « Œuf posé », incubation ~2 min 30, puis E : éclosion (capture 02), dragon Rare Voltrave |
| Monter | bouton Monture -> « Choisir comme monture » (harnais d'apprenti) -> « Monter » : étape envol |
| Envol | Espace : décollage ; 3 anneaux traversés en vol réel ; étape piste |
| Piste | à pied sur la piste de la base : « Entrainement=piste », niveau 3 -> 4, vitesse 19,5 -> 20,0, intro « libre » |
| Cadeaux | rappel à gauche après l'intro ; fenêtre « Cadeaux du jour », 7 cartes colorées (capture 07) |
| DÉFAUT 1 | en vol vers l'anneau 1, le dragon reste BLOQUÉ contre une corne de l'entrée (capture 04) ; cause à vérifier (crâne v2 ou porte V312) |
| DÉFAUT 2 | le dragon choisi comme monture ne produit plus : revenu 331/min -> 0/min (seul dragon du nouveau joueur) |
| DÉFAUT 3 | bouton rouge de fermeture des cadeaux : la croix ne s'affiche pas |
| DÉFAUT 4 | en vol, l'avancée fait perdre de l'altitude : il faut tenir Espace pour rester à hauteur des anneaux (contrôle peu intuitif) |
| Vidéo | 30 s seulement (l'enregistreur de Studio s'arrête seul) : marche jusqu'au premier œuf |
| Non refait | vente, Roll, capture et reprise (déjà vérifiés en arrière-plan) ; ailes des gardiens, nids perchés, poursuites aériennes |

## V324 en jeu — 2026-12-19 (place privée v328, profil neuf Essai_V324_c, Studio affiché avec accord)
| Essai | Résultat |
|---|---|
| check.sh | TOUT EST VERT (129 431 assertions) |
| Départ | 0 pièce, 0 dragon, 0 lézard, bulle « Un œuf brille… », compteur de vitesse 18,0 |
| Introduction complète | vol de l'œuf → fuite → couveuse → éclosion Voltrave RARE (Fulguraile) → monture sans selle → 3 anneaux → libre |
| Fulguraile | texture Fulguraile dans l'habitat ET sur la monture (SurfaceAppearance vérifiée) |
| Entrée en crâne | 4 bases, 30,8 × 27,6 × 27,5 studs, « Base de [joueur] » sur la plaque, autres bases « Base libre » |
| Nid perché | 12 nids à y = 30,5, 12 œufs « Nid perché · … », œuf pris à dos de dragon |
| Cadeaux | ouverture automatique après l'introduction, 150 reçus, 2e réclamation refusée |
| Capture (essai précédent) | capturé sans téléportation ; délai de reprise allongé à 3,5 s (invite non observée à 0,6 s) |
| 4 bases remplies | 55,3 images/s, pire image 35 ms, 7 913 pièces, 1 099 Mo (client Studio) |
| Console | aucune erreur (avertissement connu 203785492, hors de notre code) |
| Téléphone / tablette / console | non testés (aucun appareil disponible) |

## V315 en jeu — 2026-12-19 (place privée v316 puis v317)
| Essai | Résultat |
|---|---|
| Console | aucune erreur de script (seul avertissement : ancien asset 203785492) |
| 4 bases remplies (fillBase + fillOthers) | client 60 i/s, pire image 21 ms ; serveur 59,6 Hz ; 10 752 pièces |
| PlaceEgg ×3 près des nids | 3 nids occupés, EggRarity posé, effets d'incubation visibles |
| Orientation des sculptures | couchées d'abord → corrigé, debout et face à l'avant (capture) |
| Films visite + production + vente/éclosion | faits (30 s chacun) ; vente automatique par les lézards, éclosion avec révélation |
| Deux joueurs réels | non fait |

## V312 en jeu — 2026-12-19 (place privée v314)
| Essai | Résultat |
|---|---|
| Roll lancé depuis la place | Refusé (aucun lézard, aucune dépense) |
| Roll lancé dans sa base | Accepté (−250, +1 lézard) |
| FPS, 4 bases | client 59,9 i/s, serveur 59,8 Hz |
| Console | aucune erreur de script (seul avertissement : ancien asset 203785492) |
| Deux joueurs réels | non fait (un seul joueur possible par l'outil) |

## V312 — 2026-12-19 (hors Studio)
| Essai | Résultat |
|---|---|
| `check.sh` (StyLua, luau-lsp, Lune, rojo build) | TOUT EST VERT, 111 376 assertions (moins qu'avant : plus d'habitat couvert à mesurer) |
| `basereference` (base construite par le vrai WorldBuilder) | ≤ 12 lumières, aucun BillboardGui, vues dégagées depuis l'apparition V312 |
| `transactions` | Roll refusé hors de sa base, accepté dedans, un seul Roll par double envoi |
| `permissions_bases` | piste, collecteur, vente, incubateurs, Roll, achats sans indice de base |
| Studio | **non testé en jeu** (Studio fermé) |

## Retours du test joueur — 2026-12-19
| Essai | Résultat |
|---|---|
| Tests Lune (dont `permissions_bases`) | VERT, 113 878 assertions |
| Piste d'une autre base | Refusée par le serveur (code) ; à vérifier en jeu avec deux joueurs |

## Vérifications Studio affiché — 2026-12-19 (place privée V311, profil `visuels2_1797633000`)
| Essai | Résultat |
|---|---|
| Deux panneaux (capture après) | OK : cases colorées, icônes, niveaux, valeurs → suivante lisibles |
| Roll 5 socles (vidéo) | OK : 5 tirages, lézards posés sur les autels, carte LANCER 5x |
| Plaques au-dessus des lézards | OK à l'image après `AlwaysOnTop = false` (nom, rareté, chance, valeur, orbes, vitesse, mutation) |
| Carte Roll PC, probas ouvertes/fermées | OK |
| Téléphone simulé, carte fermée | OK, aucun chevauchement |
| Téléphone simulé, probas ouvertes | À SURVEILLER : bord gauche à ~4 px du bouton « Améliorer » (pas de chevauchement mesuré) |
| Piste, personnage en marche (vidéo) | OK ; poursuite réelle : niveau 0 → 1 (progrès 0,713) en 12 s |
| FPS 4 bases remplies, vue base 1, 5 s | 44,8 i/s client (V307 : 41,8), serveur 43,5 Hz (V307 : 44,6) — gain faible |
| Dragon monté puis descendu (vidéo) | OK : altitude 3 → 8, retour au sol (y 2,9). Décollage depuis l'habitat vu en gros plan seulement |

## Retours V307 — 2026-12-18 nuit (place privée V309, profil d'essai `visuels_…`)
| Essai | Résultat |
|---|---|
| Tests Lune (dont isolement des profils) | VERT, 113 876 assertions |
| Poursuite réelle : vrai ramassage d'œuf (EggService.pickUp, biome 1), 15 s | OK : piste niveau 0 (0,66 s) → niveau 1 (+1,47 s) ; œuf repris en route |
| Plaques d'infos (5 socles) | 5 SurfaceGui actives, 211 × 119 px ; **non vues à l'image** (Studio non affiché) |
| Couloirs d'envol des 32 habitats (4 bases) contre autels, panneaux, piste | aucun obstacle (contrôle géométrique, pas de vol filmé) |
| HUD téléphone simulé, carte repliée | dans l'écran, aucun chevauchement |
| HUD téléphone simulé, probabilités dépliées | chevauchait Réglages → dépliage vers la gauche (corrigé, non remesuré) |
| Performances 4 bases pleines | cause trouvée : 2 193 petites pièces projetant une ombre (2 052 coupées) ; gain NON mesurable (Studio non affiché : 60 i/s sans rendu) |
| Captures « après » | NON FAITES : la 3D est noire quand Studio n'est pas à l'écran |

## Corrections groupées — 2026-12-18 nuit (place privée V307, profil vierge `groupees_…`)
| Essai | Résultat |
|---|---|
| Tests Lune (dont rollsocles, pistedraconique, transactions « double lancement ») | VERT, 113 874 assertions |
| Roll avec 1 socle | OK : 1 lézard posé, couleur de rareté |
| Achat du 2e socle puis de la chance, lancement à 2 socles | OK : 2 tirages, prix 2 × 250, chance niveau 1 |
| Achat jusqu'à 5 socles, 6e achat | OK : 5 socles construits ; 6e refusé (MAXIMUM affiché) |
| Lancement à 5 socles (vidéo réelle) | OK : 5 tirages indépendants (Commun, Peu commun, Rare…), carte « LANCER 5× · 1,25 K », « PASSER » |
| Probabilités affichées | OK : par rareté, chance ×1,08 appliquée (Commun 70,37 %, Rare 6,406 %…) |
| Panneaux d'infos des lézards | actifs et dimensionnés (moteur) ; **non visibles à la capture** (aucun BillboardGui capturé, même un test) |
| 2 panneaux, achats directs | OK : 7 cases, icônes, actuel > suivant, prix, MAXIMUM |
| Entraînement automatique sur la piste | OK : entrée = course, niveau 2 en quelques secondes, annonce |
| XP d'aventure | test Lune seulement (pas de poursuite jouée dans Studio) |
| Sauvegarde après reconnexion | OK : 5 socles, chance 1, 9 lézards |
| 4 bases pleines | 41,8 images/s (Studio en arrière-plan, indicatif), serveur 44,6 Hz |
| Format téléphone simulé (FormatEssai) | carte déplacée en bas à droite après chevauchement de Monture ; vrais appareils NON testés |
| Collisions des dragons (décollage, vol, atterrissage) | non rejouées : implantation des habitats inchangée |


## Finalisation accélérée V1 — 2026-12-18 (place privée v281, essais réels dans Studio, Studio réduit)
| Essai | Résultat |
|---|---|
| Vraie Renaissance (2 M pièces d'essai, 2 emplacements achetés, intention `Rebirth`) | OK : cinématique « Renaissance 1 · Azur » (contour), argent remis à 0, Rebirth 1, emplacements remis, pupitre ProductionSlots Niv. 0 |
| Caméra après la Renaissance | **DÉFAUT trouvé** (restait figée si lancée pendant la bienvenue) → corrigé, Custom après reconnexion |
| Reconnexion avec le même profil | OK : Rebirth 1 conservé, base au stade 1, cinématique non rejouée |
| 2 éclosions à la suite (Primordial puis Commun) | OK : bannière « PRIMORDIAL », bandes 40 px, fiche du Commun ensuite (express) |
| Accès devant les 7 pupitres (boîte 3×5×3 devant chaque plaque) | avant : 5/7 (un tronc) → après déplacement de l'arbre : 7/7, arbre sans contact |
| Performances (1 joueur, Studio réduit) | 59 images/s, 7 722 instances, 44 émetteurs, 53 lumières sans ombre, 18 Ko/s : rien à corriger |
| Images 3D des éclosions | NON FAITES (Studio réduit : écran du propriétaire respecté) |
| Arène : tests Lune (20 duels de référence de la simulation, rangs, file, abandon, migration) | VERT (check.sh) |
| Arène : construction du Colisée (place v283) | 391 pièces, aucun chevauchement solide avec le reste du monde |
| Arène : entraînement réel « facile » | OK : téléporté au bord de la piste, 2 manches, 84 effets, résultat « ni points ni médailles », retour parvis, caméra rendue |
| Arène : duel classé à 1 joueur | OK : Reflet IA après 21 s, défaite, cote 1000→984, 5 médailles, titre Écuyer |
| Arène : reconnexion | OK : 984 points, 5 médailles, titre conservés |
| Arène : abandon d'un entraînement | OK : fin + résultat immédiats, caméra rendue |
| Arène : duel à 2 vrais joueurs, déconnexion en plein match | NON TESTÉ (Studio multi-clients à lancer) ; couvert seulement par les tests Lune |
| Performances avec le Colisée | 59 images/s, 7 681 instances, 71 lumières |

## Contrôle qualité V248 — outils d'essai (2026-12-18)
Commandes du crochet Studio (`src/ServerScriptService/Server/StudioTestHook.luau`, Studio uniquement), appelées côté
serveur par `game.ServerStorage.StudioTest:Invoke(...)`. Tests Lune : `tests/outils_studio.spec.luau` (même DataStore et
même forme de clé que DataService, préfixe d'essai, verrou ; migration après aller-retour JSON, idempotence),
`tests/debutant.spec.luau` (première expérience simulée). **Aucun de ces outils n'a encore été lancé dans Studio.**

### Migration réelle 21 → 8 — procédure
But : prouver la migration v2 → v3 par le VRAI chemin (DataStore réel, `DataService.load`, verrou, `ProfileSchema.migrate`
puis `clampSlots`), sans jamais toucher la sauvegarde réelle `P_<UserId>` du propriétaire.
1. Prérequis : place enregistrée dans le cloud, « Enable Studio Access to API Services » activé. Sans DataStore réel
   (`Invoke("info")` → « DataStore réel=false »), `preparerMigration` refuse : en mémoire, rien ne survit à l'arrêt du test.
2. En mode édition : `game.ServerStorage:SetAttribute("ProfilVierge", "outil")` (n'importe quel nom SAUF celui de
   l'essai). Lancer Play. `preparerMigration` refuse si la session utilise la vraie sauvegarde.
3. Côté serveur : `game.ServerStorage.StudioTest:Invoke("preparerMigration", "migr21")`. Écrit sous
   `ESSAI_migr21_<UserId>` (DataStore `EWAD_Profiles_v1`) un profil v2 : schéma 2, 21 emplacements,
   `upgrades.ProductionSlots = 19`, 30 dragons variés dont 21 posés sur 1..21, 3 lézards, 50 000 pièces, Renaissance 3.
   Refus : verrou de session de moins de 180 s sur la clé, session en cours sur cette clé (ProfilVierge = migr21), clé
   contenant une sauvegarde d'essai non préparée par l'outil (conservée). La réponse donne l'état ATTENDU et le journal.
4. Arrêter le test. `game.ServerStorage:SetAttribute("ProfilVierge", "migr21")`. Relancer Play.
   Sortie attendue : `[DataService] migration 2 -> 3 <UserId> v2->v3 : emplacements 21 -> 8 (plafond 8), 13 dragon(s)
   rangé(s) dans l'inventaire, <N> pièces rendues`.
5. `Invoke("verifierMigration")` : version, emplacements (8), niveau « Dragons producteurs » (6), 30 dragons (aucun
   manquant ni modifié), posés ≤ 8 uniques et valides (mêmes que la migration attendue), lézards/œufs conservés, argent
   avant → après avec le remboursement attendu (1,46 M environ à R3 ; un écart ≥ remboursement = remboursé deux fois),
   incohérences, journal. Première ligne : « MIGRATION RÉELLE : TOUT EST CONFORME » ou le nombre d'échecs.
6. Idempotence : arrêter, relancer (toujours ProfilVierge = migr21), `Invoke("verifierMigration")` : mêmes valeurs,
   aucune nouvelle ligne de migration, argent sans second remboursement.
7. Recommencer : `preparerMigration` accepte de réécrire une clé qu'il a lui-même préparée (aucun verrou actif).
8. Fin : remettre `ProfilVierge` à la valeur habituelle (ou l'effacer pour revenir à la vraie sauvegarde, à éviter).

### Vrai nouveau joueur (sans injection) — procédure
1. `game.ServerStorage:SetAttribute("ProfilVierge", "neuf_<date>_<n>")` (nom JAMAIS utilisé : profil vierge), Play.
2. Jouer réellement 10 minutes sans `grant`, `fillBase`, `upgrade` ni `assist argent=` (aucune ressource donnée).
3. `Invoke("journalNouveauJoueur")` (ou `"json"`) : horodatages depuis le chargement (dragon posé, 1re orbe déposée,
   1er revenu, 1re vente par un lézard / à la main, zone sauvage, œuf pris / ramené / couvé, éclosion, habitat n° k
   acheté, 1re amélioration du panneau, 1re amélioration d'un dragon, dragon n° k, Roll, lézard adopté), compteurs et
   temps morts (> 60 s sans jalon). Lecture seule. Première ligne : « profil NEUF au chargement » attendu.
4. Comparer à `lune run tools/sim_debutant 10` (tableau d'ECONOMY.md « Première expérience »). `"reset"` remet t = 0.

### Performances 4 bases — procédure
1. Play, côté serveur : `Invoke("fillBase")`, `Invoke("fillOthers")`, puis `Invoke("mesurePerf")` : instances par base
   (pièces, maillages, lumières, particules, Beam, Trail, GUI 3D, modèles animés), dragons et lézards que chaque client
   devra dessiner, 10 ensembles les plus lourds du monde, cadence du serveur (Hz).
2. Fenêtre Studio AU PREMIER PLAN (accord du propriétaire), PC au repos, caméra fixe voyant les 4 bases.
3. Côté CLIENT : coller `tools/studio/mesure_perf_client.luau` (execute_luau en contexte client ou barre de commande
   sur « Client »). Il rend la main aussitôt et imprime `[mesurePerf]` pendant ~2 min 30 : inventaire des visuels
   locaux, images/s de référence, puis sans vortex, sans dragons des autres bases, sans aucun dragon, sans lézards, sans
   décor des bases, sans le reste du monde, sans lumières, sans particules/Beam/Trail, sans tout (vortex + créatures +
   décor des bases), et référence finale (stabilité). Masquages LOCAUX et restaurés ; rien n'est répliqué ni sauvegardé.
4. Résultat aussi dans l'attribut local `workspace.MesurePerfResultat` (JSON).

## V256 — 2026-12-17 (nuit, fin), hors Studio
- `lune run tests/run.luau` : 115 473 assertions OK, 0 suite en échec (nouvelles suites sensations, sensationsvol,
  monturedepart). Analyse hors Studio des structures flottantes : 9 ensembles → 0.
- RIEN n'est testé en jeu : scénarios de vérification dans les rapports (PROGRESS / CHANGELOG V256) à jouer pendant la
  séance filmée.

## V253 — 2026-12-17 (nuit), DANS STUDIO (place privée, version 261)
- Synchronisation : 35 fichiers, contrôle de taille de chaque Source après patch : tous OK.
- Démarrage Play : « serveur prêt », aucune erreur de script (seul avertissement : rbxassetid://203785492, type
  d'asset incorrect, antérieur à V253).
- Nouveau profil `essai_v253_a` (attribut ProfilVierge) : apparition (-118 ; 3,3 ; -105) = local (0,3,-22) de la base 1,
  regard (-0,96 ; 0 ; -0,29) vers le dragon de départ ; 1 dragon posé, 2 emplacements ; aucun temps mort > 60 s à 0:21.
- HUD : 28 icônes, attribut Serie = V3 pour les 28 (cases V3 avec images téléversées). Capture
  CAPTURES/cq_v253_2026-12-17/01_quatre_bases_remplies_hud_v3_pc.jpg.
- mesurePerf serveur (4 bases remplies, fillBase + fillOthers) : Base1 896 pièces, 12 lumières, 17 GUI 3D ; serveur 54 Hz.
- Vortex (client) : 34 Beam, 6 émetteurs, 0 interface ; bases 1 et 3 niveau Complet (12 Beam, 3 émetteurs),
  bases 2 et 4 niveau Léger (5 Beam).
- Images/s client (caméra fixe au-dessus du village, 4 bases visibles, 10 s par scénario) : référence 60,0 (p95 18,3 ms) ;
  sans vortex 60,0 ; sans dragons 60,0 ; sans lézards 60,0 ; sans vortex + créatures + décor 60,0 ; fin 59,9. Plafond de
  Studio atteint : la marge réelle n'est pas mesurable ainsi. Vue rapprochée du vortex stade 9 (base 4) : 60,0, p95 17,9 ms.
  RÉSERVE : la fenêtre de Studio a été réduite par le propriétaire pendant la séance (vue 3D noire sur certaines
  captures) ; refaire la mesure fenêtre visible pour la confirmer.
- NON TESTÉ : partie de 10 minutes, baptême de l'air, accueil (bandeau non vu : déjà terminé au moment du contrôle),
  vidéos et sons, réglages réduits, émulation téléphone. Aucun appareil mobile réel disponible.

## V253 — 2026-12-17 (nuit), hors Studio
check.sh TOUT EST VERT, 115 105 assertions. sim_debutant (médianes de 18 parties) : 1re interaction 0:09, 1er revenu 0:22
(avant 0:51), 1re amélioration 2:27 (avant 2:38), gain 30 min inchangé à ±1 %. Base 1 : 898 pièces (avant 1 485), 12
lumières, rond d'apparition et sorties d'habitats sans obstacle (test basereference). **Rien n'est encore vérifié en jeu.**

## Résultats réels V248 — 2026-12-17 (soir, place privée, sans premier plan)
| Essai | Résultat |
|---|---|
| Démarrage serveur après synchronisation | OK, aucune erreur de script (seul avertissement connu : rbxassetid://203785492, type de ressource) |
| Base de référence (base 1) | construite : 1 484 pièces, 12 lumières, 8 Perchoir, enseigne gravée « Base de [joueur] » ; bases 2-4 : 714 pièces, 19 lumières (ancienne architecture) |
| `preparerMigration("migr21")` | DataStore réel = true ; profil v2 écrit sous `ESSAI_migr21_<UserId>` |
| Chargement migr21 | sortie : `[DataService] migration 2 -> 3 … emplacements 21 -> 8 (plafond 8), 13 dragon(s) rangé(s) dans l'inventaire, 1460539 pièces rendues` |
| `verifierMigration` (1re session) | **MIGRATION RÉELLE : TOUT EST CONFORME** (version 3, 8 emplacements, niveau 6, 30/30 dragons, 8 posés, 3 lézards, 0 incohérence) |
| Idempotence (2e chargement) | aucune nouvelle ligne de migration ; valeurs identiques. Contrôle d'argent en ÉCHEC = fausse alerte de l'outil (gains de la 1re session ; revenu mesuré ≈ 36 000 pièces/s, ventes par paquets de ~1,9 M) → outil corrigé |
| `mesurePerf` (serveur, après `fillOthers`) | 60,0 Hz. Base1 1 554 pièces / 12 lumières / 17 GUI 3D ; Base2-4 758-815 pièces / 19-28 lumières ; Monde.ZoneSauvage 5 472 pièces (4 747 maillages), **145 lumières, 60 particules** ; monde entier 9 947 pièces, 253 lumières, 66 particules |
| Nouveau joueur passif (`neuf_20261217_1`, 2 min 56) | profil NEUF ; 0 pièce, 1 dragon non posé, temps mort continu : le début dépend d'un geste du joueur (à jouer pour de vrai) |
| NON FAIT (premier plan de Studio requis) | images/s client (`mesure_perf_client.luau`), partie réelle de 10 min, vidéo du cycle d'un dragon, captures |

ProfilVierge remis à nil à la fin.

Séance au premier plan (même soir) : images/s client 41,1 (détail et défauts dans CAPTURES/cq_v248_2026-12-17/LIRE_MOI.md) ;
vrai nouveau joueur `neuf_20261217_2` : dragon posé 1:00, 1re orbe 1:28, 1er revenu 1:31 ; apparition dans l'échoppe (défaut).

## Essai en jeu des bases compactes — 2026-12-18 (place privée v248)
- Serveur : 8 perchoirs et 8 habitats par base ; Unlocked 2 au départ ; fillBase -> vols publiés (VolDuree 9,4 à 14,4 s), OrbesHabitat 0 à 7, aucun Waiting.
- Visuel (Studio au premier plan, autorisé) : vidéos de 30 s ; trajectoires courbes, orbes portées, dépôt au-dessus du collecteur.
- Défauts trouvés et corrigés : queue de tornade en diagonale dans la cour ; dragons superposés au point de dépôt.
- Performances : 47,6 images/s (base pleine + 3 bases remplies visuellement).
- Écran Améliorations : « Dragons producteurs » 6/6, 8, texte « Un habitat de plus pour un dragon ».
- Non vérifié en jeu : migration réelle 21 -> 8, tutoriel avec les habitats, téléphone, collisions avec montures.

## Bases compactes — 2026-12-18
- check.sh : TOUT EST VERT (StyLua, luau-lsp, 39 825 assertions Lune, rojo build).
- Nouveaux tests : volsgroupes (taux identique à l'ancien système sur 10 min / 1 h, jour, nuit, transitions ; aucune orbe
  perdue), trajectoirevol (continuité toutes les 0,01 s, reprise d'un client en retard), migration_emplacements (21 → 8,
  30 dragons conservés, idempotence, doublons, plafond 6).
- progression.spec : jalons adaptés (4 emplacements < 20 min, 6 < 1 h) ; accès aux biomes jugé avec `biomeHorizon` (PROVISOIRE).
- NON testé en jeu : habitats, vols, collisions, Tutoriel, migration d'un vrai profil, performances 4 bases × 8 dragons.

## Interfaces V3, bases, dragon — 2026-12-17 (nuit)
- Icônes : 23 PNG 512² transparents ; lisibilité examinée à 24/32/48/64/128 px (planche) ; 3 itérations (gantelet,
  cornes, amis, lune refaits). Non testées dans Roblox.
- Cadres : 26 PNG, découpes appliquées en CSS border-image dans les maquettes (équivalent SliceCenter, non vérifié dans Roblox).
- Maquettes HUD : rendues et examinées à l'image (PC 1920×1080, téléphone 1688×780, menu). Pas un test d'appareil réel.
- Penpot : `claude mcp get penpot` → « Needs authentication » ; création/modification/export NON testés.
- Bases et dragon : rendus Blender examinés par les agents puis par le coordinateur (planches) ; aucun test en jeu.

## Penpot et icônes V2 — 2026-12-17 (soir)
- `claude mcp get penpot` : « Needs authentication » ; aucun outil Penpot visible → création, modification et export
  Penpot NON testés (connexion du compte en attente).
- `tools/rendu_ui.py icones_v2` : 4 PNG 512 × 512 à fond transparent (vérifié par le script), planche examinée à l'image
  après 3 itérations (dragon de la pièce, serres de l'orbe, ailes du Rebirth, écailles de l'œuf redessinés).
  Non envoyées sur Roblox, non testées en jeu.

## Environnement sans abonnement — 2026-12-17 (tests réels)
- Chaîne HTML/SVG → PNG : Edge sans fenêtre → `bouton_test.png` 512 × 160 et `icone_oeuf_test.png` 256 × 256, alpha 0
  au coin (transparence OK), rendu vérifié à l'image. Envoi Roblox non refait.
- SFXMint par le MCP de la conversation : `get_sound_set` fantasy-rpg et roblox-game OK, 2 recherches OK, puis
  « Daily limit reached » (20 appels par jour sans clé) → `create_listen_page` non créée.
- Page d'écoute locale : affichage vérifié dans le navigateur intégré ; lecture du son NON vérifiée (réseau incertain).
- `tools/index_ressources.py` : 676 lignes d'index, 10 planches, 22 sons mesurés (ffmpeg ebur128) ; planche des icônes
  et fiche `force_niveau` vérifiées à l'image. `tools/check.sh` non relancé (aucun fichier Luau modifié).

## Outils externes — 2026-12-17 (tests réels)
- `claude mcp list` : `sfxmint … √ Connected` ; `plugin:figma:figma … ! Needs authentication` (compte non connecté).
- SFXMint, requêtes JSON-RPC directes : `initialize` OK (version 1.13.0), `tools/list` = 18 outils, 15 `search_sounds`
  réussies (7 catégories avec correspondance exacte, 8 « proches »), licence CC0-1.0 sur chaque résultat.
- SFXMint, téléchargement d'un MP3 sans clé : HTTP 429 `download_limit` (attendu). Aucun son téléchargé.
- Figma : aucun outil testé (connexion du compte requise). Lecture, création, export : NON vérifiés.

## Corrections prioritaires — séance FILMÉE 2026-12-17, Studio AU PREMIER PLAN (accord), place v242
Vraies touches du clavier envoyées au jeu ; profil d'essai ; jour imposé puis remis.
- Force : touche E → répétitions validées (barre 15 / 144), personnage animé, panneau affiché. Vu à l'image.
- Vol : F décolle, Espace monte, W avance, Maj élan, A vire, C descend, F atterrit (posé, EnVol nil). Vu à l'image,
  caméra du jeu qui suit la monture, ailes déployées.
- Œuf sur la monture : E maintenu 1 s à moins de 12 studs → œuf pris ; vol jusqu'au village → « sécurisé », « Bravo ».
  À 12,7 studs le nid ne réagit pas (distance d'activation 12 : voulu).
- Gardienne du biome 1 : décolle pendant la fuite (relevé y 42 à 54, état « vol »), puis revient se poser au repaire.
  Les trois fuites ont réussi : capture en l'air NON filmée (vérifiée seulement par journal, voir plus bas).
- Console : aucune erreur de script ; `rbxassetid://203785492` toujours présent.
- Défaut de MA méthode (pas du jeu) : un premier essai de vol avait une caméra bloquée par mon réglage de caméra de la
  séance de Force ; refait dans une partie propre.
- Non vérifiés : vrai téléphone, tablette, manette ; son.

## Corrections prioritaires — 2026-12-17 (nuit), place v242, Studio en ARRIÈRE-PLAN (aucune image)
- Synchronisation Studio : 28 fichiers, chacun vérifié par somme de contrôle (« OK »).
- `tools/check.sh` : TOUT EST VERT (28 102 assertions, 0 suite en échec, rojo build OK ; tests `entrainementforce`, `recuperation`, `volmonture` compris).
- En jeu, clé d'essai (`ProfilVierge` posé en Edit AVANT le lancement, remis à nil après) :
  - Monde : 4 stations de Force (`Monde/StationsForce`, (−68, −139), (68, −71), (−68, −19), (68, 49)) ; 30 murs
    dans `Monde/Limites`.
  - Force : séance ouverte à la station 1, 6 répétitions à 0,85 s → 6 acceptées (reps 0 → 6 / 144), panneau et barre
    présents ; rafale de 8 messages → 2 acceptées (crédit maximal) ; « stop » ferme la séance et le panneau.
  - Récupération : chute à y −60 au village → replacé au dernier sol sûr (0, 4, −120) ; sortie au-delà du mur est
    → récupéré (le joueur est d'abord tombé sous le seuil) ; chute au biome 3 → (0, 4, −700). Journal serveur correct.
  - Vol (NueeBlanche, selle Voltige) : VolPermis, croisière 36,9, élan 51,7, montée 20 publiés. Décollage (y 7,8 →
    31,7, EnVol, PlatformStand), montée 1,5 s → y 58, altitude tenue, descente → atterrissage automatique (EnVol nil).
    Vol en avant : élan mesuré 52,6 studs/s ; arrêté par le mur ouest du village (x −208) ; « Atterrir » → posé.
    Commandes déclenchées par `InputAction:Fire` (pas de vrai clavier, tactile ni manette).
  - Poursuite aérienne (voleur de test au nid 1 du biome 1, soulevé à +25 studs) : 1er essai, le gardien ne décollait
    pas (défaut trouvé : le rayon touchait le corps du voleur) ; corrigé ; 2e essai : décollage à t = 2,0 s, vol à
    y 34, capture en l'air à t = 7,6 s, œuf rendu, `ChuteControlee` posé.
  - Console : aucune erreur de script. Message « rbxassetid://203785492 Asset type does not match » ×6, introuvable
    dans les instances de la place (origine inconnue, à suivre).
- NON vérifié : rendu à l'écran (stations, effets, ailes, caméra de vol), animation du gardien qui se pose, vrais
  appareils (téléphone, tablette, console), réglage `PlayerScriptsUseInputActionSystem`, sons (en modération).

## Phase 3 grande livraison — 2026-12-16 (nuit), place v232, Studio en ARRIÈRE-PLAN
- (v233) `tools/check.sh` : TOUT EST VERT après l'ajout des 69 animations.
- (v233) En jeu, client : les 69 animations se chargent (PreloadAsync : Wyverne 15/15, Hydre 15/15, Serpentin 13/13,
  Amphiptère 13/13, Raie 13/13). Sur les modèles Wyverne (22 animations) et Serpentin (17) présents : Salut lancé,
  durées réelles Salut 2 s, Sommeil 4 s, Toilettage 3 s, Caresse 3 s. Hydre, Amphiptère, Raie : chargement vérifié,
  lecture sur modèle non vérifiée (aucun modèle posé pendant l'essai).
- (v233) Incident : l'attribut `ProfilVierge` a été posé APRÈS le lancement ; le chargement a donc lu la sauvegarde
  réelle et y a posé un verrou de session (données non modifiées, verrou périmé après 180 s). Les sauvegardes de
  la séance sont allées vers la clé d'essai. Règle rappelée : poser l'attribut en mode Edit AVANT de lancer.
- `tools/check.sh` : TOUT EST VERT (27 860 assertions ; `comportement` : profil de famille, Regard à 0 jamais tiré,
  Content ×3 → 3529 / 20000).
- Installation des 92 dragons v4 : 0 erreur (os relus par EditableMesh).
- En jeu (journal) : cadence de la boucle selon la famille — Astral 0,85, Hydre 0,90, Quadrupède 1,00 ; contour des
  gardiens présent sur les 2 gardiens du biome 1 (couleurs propres).
- Non vérifié : rendu à l'écran des modèles v4, des contours et de la vitrine (premier plan refusé).

## Phase 3 lot 3 — 2026-12-16 (nuit), place v230, Studio en ARRIÈRE-PLAN
- `tools/check.sh` : TOUT EST VERT (nouveau test `inclinaison` : écart d'angle, convergence, plafonds, retour à plat).
- En jeu : 5 sons chargés ; son « Salut » attaché au dragon et joué pendant le geste ; roulis max 33,4° des dragons
  en vol (base 1, 20 s) ; monture : 5,5° en l'air, 0° posée. Plan de prises : caméra placée sur base 2, biomes 10 et 12
  (biomes chargés par streaming ; centre recalé sur la boîte englobante, écart de 24 studs corrigé).
- Non vérifié : image et écoute (premier plan refusé ce soir).

## Collaboration visuelle + phase 3 lot 2 — 2026-12-16 (soir), place v223 → v228, Studio en ARRIÈRE-PLAN
- `tools/check.sh` : TOUT EST VERT (test `comportement` étendu : répartition sur 20, salut au propriétaire).
- Interfaces : 21 captures réelles (clics par `instance_path` ; les clics par coordonnées tombent à côté et ferment la fenêtre).
- En jeu (journal des animations, sans image) : Salut à l'approche, Caresse par la touche F, Gratte/Secoue/Regard au
  perchoir ; nuit imposée → 1 dragon endormi sur 9 (premier Sommeil vu). Flaire non observé pendant l'essai (tirage).
- Non vérifié : rendu visuel de ces animations en jeu (Studio en arrière-plan), vidéos du premier joueur, des bases,
  biomes, poursuite, éclosion (voir `CAPTURES/VISITE_COMPLETE`, sections « reste à filmer »).

## Phase 3 — famille prototype, premier lot — 2026-12-16 (place v220 → v223, Studio au premier plan)
- `tools/check.sh` : TOUT EST VERT, nouveau test `comportement` (répartition des gestes, délais, 35 % de dormeurs).
- Blender (arrière-plan) : planche des 11 animations à leurs images clés, poses dans le bon sens.
- En jeu, Alpha Draconis (jeu Dragon_Quadrupede) :
  - au perchoir : Content 7 s, Regard 19 s, Toilettage 34 s ; boucle Repos sous les gestes (après correction) ;
  - trajet (lancé côté client seulement, sans toucher au serveur) : Décollage, Vol, Collecte à 3,6 s, Plané,
    Atterrissage et Dépôt à 6,8 s ; vidéos `CAPTURES/phase2_validation_v3/videos/phase3_*.mp4`.
- Non vérifié : Sommeil en jeu (nuit atteinte en fin de séance, dragon testé non tiré au sort), Marche et Course (aucun
  déplacement au sol des dragons dans le jeu actuel), rendu sur téléphone réel.
- Limite : loin de la caméra, la pause de distance relance « Repos » par intermittence (invisible, hors champ).

## Validation conditionnelle CQ V3 — 2026-12-16
- `tools/check.sh` : TOUT EST VERT après les corrections (filtres, montures).
- **2026-12-16 (nuit) — Lézards v8, installation** : 6 modèles et 24 animations « Approved », 15 textures actives
  (10 encore en modération) ; installation Studio : 60 lézards, 0 erreur, 18 os chacun ; place sauvegardée v237.
  NON VÉRIFIÉ : affichage et lecture des gestes en partie (aucune partie lancée), clignements des anciennes animations.
- **Testé en jeu** (place privée v216 → v220, Studio au premier plan avec accord, profil ESSAI_phase2integ, 2 000 dragons) :
  - Monde 3D visible ; 60 images/s au repos.
  - Filtres de l'Antre : « Tous » → « Posés » pire image **82 ms** (avant 781), moyenne 17,9 ms ; « Posés » → « Tous »
    une image de **218 ms** (recréation de 2 000 cases) : limite restante.
  - Montures : portrait de secours puis dragon 3D entiers et centrés.
  - Compagnons : affectation par clic, 1/3, Chance +16,5 % ; conservée après redémarrage de la partie.
  - Thème Royaume sur les 20 écrans : Sac, Fioles, Fusion, Montures, Compagnons, Lézards, Roll, Rebirth, Index,
    Incubateurs, Réglages vérifiés en capture (`CAPTURES/phase2_validation_v3/studio/`).
  - Sons : clic, ouverture, fermeture, enclume (vrai achat), équipe (« Équiper les meilleurs ») déclenchés par de vraies
    actions, démarrage 17-74 ms ; refus lu directement (impossible à provoquer avec 52 B d'argent). Vidéo de la Forge
    avec son : deux pics audio aux deux achats (max -9,6 dB).
  - Forge filmée : `CAPTURES/phase2_validation_v3/videos/forge_achats_v4.mp4` (Vitesse 16 → 17, Chance de Roll 0 → 1,
    éclat et bannière mise à jour).
  - Formats simulés dans Studio (`FormatEssai`, pas de vrais appareils) : téléphone, tablette, console, PC.
- Limites : ouverture de l'Antre à 2 000 dragons, sons retardés de plus d'une seconde par la construction ; console :
  cadre de sélection limité au haut de la carte, jauge jour/nuit qui touche l'angle du panneau ; Réglages : icône « Son »
  = étoile.

## CQ V3 interfaces — Studio (2026-12-15, v213, Studio en arrière-plan)
- OK : rubans et icônes (captures) ; effets de la Forge par sonde ; Antre à 500 / 1 000 / 2 000 dragons (sauvegarde,
  écriture, ouverture, défilement, reconnexion, rotation 3D, respiration, recherche, filtres, favori, retrait manuel) ;
  variante C sur la place privée (prix Force niv 36 affiché 26,0 M = débit serveur, niveau 37), F4 rétablie ; profil
  débutant neuf (`ESSAI_debutantV3`) : 0 → 73 pièces en 2 min, conseils dans l'ordre.
- Lune : `economievariante` (sélecteur, refus hors place privée, prix F4 inchangés, Force adoucie). `tools/check.sh` :
  TOUT EST VERT (27 830 assertions).
- Simulateur F4 et C, profil base, 20 graines : `CAPTURES/phase2_cq_v3/economie/`.
- Non faits : monde visible, vraies résolutions, FPS fiables, vidéos et écoute des sons (premier plan requis) ;
  compagnon à 2 000 dragons ; appareils physiques.

## CQ intégration V2 — Studio (2026-12-15 soir, v202, profil ESSAI_phase2integ, Studio en arrière-plan)
- OK : Équiper les meilleurs (Production, Puissance, Général par clic réel, Vitesse) ; favori conservé ; compagnon non
  posé ; message visible menu ouvert. Forge ×1 (10→11) et ×5 (11→16) vérifiés côté serveur ; ×10/Max affichés ;
  « Détails ». Sons : déclenchés et chargés (clic, ouverture, fermeture, enclume, équipement).
- Mesures Antre 10/50/100/200 dragons, défilement (pire image 84 ms), recherche : voir le rapport.
- Non faits : résolutions réelles, images par seconde avec le monde, vidéos (premier plan requis) ; écoute des sons ;
  appareils physiques ; monture dans « Équiper les meilleurs » (tests Lune seulement).
- `tools/check.sh` : TOUT EST VERT.

## Intégration phase 2 — test dans Studio (2026-12-15, place privée v193, profil d'essai ESSAI_phase2integ)
- OK : démarrage serveur sans erreur ; Antre à 202 dragons ; « Équiper les meilleurs » (Production) vérifié côté serveur ;
  Forge ×10 et Max avec confirmation du coût total, niveaux vérifiés côté serveur ; HUD en transport (verrouillage, message).
- Émulation seulement (FormatEssai) : téléphone, tablette, console. Aucun vrai appareil ; manette non émulable.
- Non valables : images par seconde (~15, plafond de Studio en arrière-plan) ; vidéo en échec.
- Non testés : favoris, recherche, difficulté de l'œuf regardé, objectif replié, avant/après « Grand Ciel » dans cette séance.
- `tools/check.sh` : TOUT EST VERT après corrections (27 798 assertions).

## Intégration phase 2 (2026-12-15) — AUTOMATIQUE seulement
- `tools/check.sh` : TOUT EST VERT (27 798 assertions), dont `meilleursdragons` : 4 critères, favoris, monture,
  critère invalide, aucun mouvement inutile, 200 dragons / 21 dalles / 5 favoris, cas limites.
- NON testé : rien dans Studio (HUD, Antre, Forge, EquipBest en réseau), aucun émulateur, aucun vrai appareil.

## Maquettes V2 (2026-12-15) — rendu sans fenêtre, contrôle AUTOMATIQUE (pas un test en jeu)
- 13 images, 0 texte coupé, 0 élément hors cadre, 0 image manquante, 0 exception JavaScript ; chaque image regardée.
- NON testé : rien dans Roblox, aucune animation, aucun son, aucun vrai téléphone.
- `tools/check.sh` : TOUT EST VERT (27 775 assertions) après l'ajout de l'option du simulateur.

## Campagne économique 2 (2026-12-15) — SIMULATION : 8 configurations × 4 profils × 100 graines, 128/128 paquets
- Résultats et limites : CAPTURES/phase2_preparation/economie/COMPARAISON_CAMPAGNE2.md (tableau : TABLEAU_CAMPAGNE2.md).
- CORRIGÉ : il n'y avait pas de défaut. Règle simulée : Renaissance n → biome n+1, donc les 12 biomes sont finis à
  la 11e Renaissance et la 12e est la 1re étoile. Seul l'ancien libellé « stade 12 » était trompeur.

## Studio, vérification et restauration (2026-12-15) — détail : CAPTURES/phase2_preparation/RESULTAT_STUDIO_RESTAURATION.md
- RÉEL : place privée v185 (Team Create) = dépôt (125 scripts identiques hors commentaires) ; 18/18 tests « phase2 » ;
  aide ↔ indicateur côté joueur : 1 548 essais, 0 désaccord ; place enregistrée en v186 (contenu identique).
- RÉEL : restauration d'une COPIE du .rbxl v181 : s'ouvre, objets et maillages identiques à la place, 121 scripts
  identiques + les 4 corrigés après v181 ; MAIS le serveur ne finit pas de démarrer en fichier local
  (MessagingService:SubscribeAsync bloque sans PlaceId) : correction proposée, non appliquée.
- Console : 6 × « rbxassetid://203785492 failed » ; ressource absente de la place (origine Studio probable).

## Préparation phase 2 (2026-12-14) — détail : CAPTURES/phase2_preparation/
- `tools/check.sh` : 27 777 vérifications, TOUT EST VERT (dont la cohérence aide ↔ indicateur sur 33 vitesses × 12 biomes).
- RÉEL (Studio, Play, profil vierge « Phase2_prep_c ») : 18/18 —
  nuit avec œuf porté (œuf gardé après le délai, pas de renvoi forcé, retour au village sans perte, entrée de nuit
  refusée) ; capture à pied (vitesse 0 puis 18 rendue) ; monture (24,3 en selle, 18,49 avec l'œuf, rattrapée,
  chute de selle, vitesse rendue).
- NON TESTÉ : notifications avec menus ouverts ; indicateur à l'écran (Studio en arrière-plan) ; téléphone réel ;
  multijoueur ; coupure réseau ; restauration réelle du .rbxl (demande d'ouvrir Studio). Console non relue (panne).
- Studio fermé par OutOfMemory pendant la campagne de simulations (10 en parallèle) : campagne relancée à 5.
- Maquettes : 24 écrans rendus, contrôle automatique sans défaut (hors rubans décoratifs D2).

## Refonte V2, contrôle qualité final phase 1 (2026-12-14, place v181) — détail : CAPTURES/refonte_v2_phase1_final/
- `tools/check.sh` : 23 922 assertions, 0 échec, TOUT EST VERT.
- RÉEL (Studio, Play, profil vierge) : 36 invites d'œuf portent biome / nid / taille ; règle « porte » active côté serveur ;
  son 203785492 absent (Edit, client et serveur) ; filet de mobilité : vitesse forcée à 0 → remise à 18 en < 3 s.
- NON VU : le mot de risque dans l'invite (Studio en arrière-plan ne déclenche pas PromptShown ; logique testée en Lune) ;
  notifications et bulle avec un menu ouvert ; nuit avec un œuf porté (vérifié dans le code seulement) ; monture ;
  multijoueur réel ; téléphone.
- SIMULATION : M0 / M6 / M7 / M7b, 100 graines × 4 profils (`economie_m7/`).

- RÉEL (2026-12-14, 17 h) : capture longue de 17 min 25 s (place v172, profil neuf, sans commande d'administration) :
  tutoriel, vol d'œuf, poursuite, incubation, éclosion, Roll et adoption, améliorations, nuit. 0 erreur du jeu.
  7 défauts relevés (CONSTATS_CAPTURE_LONGUE.md). Vitesse bloquée à 0 après une capture : probablement l'outil, à confirmer.

## Refonte V2, contrôle qualité phase 1 (2026-12-14, place v172) — détail : CAPTURES/refonte_v2_phase1_cq/
- `tools/check.sh` : 22 693 assertions, 0 échec (mise en forme corrigée ensuite). Studio = dépôt (8 sommes de contrôle).
- RÉEL : 516 poursuites (campagnes A et B), 0 blocage ; vitesses mesurées = formule au centième.
- RÉEL : sécurité 7/7 (prise simultanée, déconnexion avec œuf, reconnexion rapide, double départ, 7 téléportations,
  60 studs/s sans signalement) ; roche en x = −50,6 ; nouvelle bulle affichée, 0 erreur console.
- SIMULATION : réseau (0 faux positif, tricheurs ×2/×3 signalés, ×1,4 non détecté) ; économie M0–M6 (`economie/sim/`).
- NON fait : téléphone réel, plusieurs joueurs réels, capture longue, grimoire vu à l'image.

## Refonte V2, phase 1 (2026-12-14, place v168) — détail : CAPTURES/refonte_v2_phase1/RAPPORT_PHASE1.md
- `tools/check.sh` : TOUT EST VERT (22 595 assertions). Studio = dépôt (sommes de contrôle).
- RÉEL (Studio, arrière-plan) : défaut reproduit (biome 10, joueur neuf échappé en 135 s, règle actuelle) ;
  porte ×1,2, dégressif, endurance 40 s : attrapé au biome 9 ; porte : échappé biomes 3 et 4, attrapé biome 5.
  1 course par cas, petit œuf.
- RÉEL : schéma 2 (création, migration v1 réelle sans perte, reconnexion, version future en lecture seule), contrôle
  des déplacements (vitesse ×3 signalée, téléportation avec œuf refusée).
- RÉEL : assistance sur profil neuf (conseil, validation hors ordre, niveaux, plus tard, chemin, Roll Commun 250,
  reconnexion sans perte, pas d'écran imposé, invites actives, 0 erreur).
- SIMULATION : 6 configurations × 3 profils × 15 joueurs × 11 points (`simulations/`).
- Vidéos (réelles) : `videos/` (6 clips). NON fait : téléphone, plusieurs joueurs réels.


## Phase 9, CQ V10 lot 2 (2026-12-13, place v139) — détail : CAPTURES/cq_v10_lot2/RAPPORT_CQ_V10_LOT2.md
- `tools/check.sh` : TOUT EST VERT (22 377). Empreintes GitHub = Studio : 8/8 (`mesures/empreintes_scripts.csv`).
- Export reproductible : Volcan exporté 2 fois, JSON identiques (391 pièces).
- F4, 20 graines × 11 profils (`mesures/f4_strategies.csv`) : à 30 h de jeu actif 10, occasionnel 10, soir 10, prudent 12 ;
  à 60 h de jeu occasionnel et soir 12 ; sans Renaissance ou sans force/vitesse : 4.
- Mémoire (Studio en arrière-plan, solo) : 1 658 Mo, sons 37,8 Mo, 75 652 instances client ; serveur 59,1 Hz.
- `203785492` : son « Pop Close Sound » d'un autre créateur, absent de la place et des scripts.
- NON fait : vues et vidéos Roblox, gardiens, compagnons, œufs, tutoriel 5 profils, FPS, 4 joueurs.

## Phase 9, CQ V10 lot 1 (2026-12-13, place privée version 138, Studio en arrière-plan)
- `tools/check.sh` : **TOUT EST VERT**, 22 377 assertions (dont 10 nouvelles sur le Roll garanti).
- Empreintes dépôt = Studio pour 16 scripts (Monde9, Monde9Assets, RollService, DataService, Tutorial, Tutoriel,
  Ambiance, Monde9Data/Biome01-09).
- Partie de test (profil `mesure_cq10b`) : 9 sols de chemin présents ; eau du marais y 0,35 (verre 0,35) ; lave y −0,2
  (néon) ; cristaux de glace en verre (0,18). Aucune erreur de script ; avertissement préexistant
  `rbxassetid://203785492` (type d'asset, introuvable dans le dépôt, à identifier dans Studio).
- Sons (fichiers) : écart de volume ramené de 6,3 dB à 0 par les gains ; raccords propres ; 2 boucles au plus à la fois.
  Mémoire des sons dans Studio : NON mesurée. Qualité artistique : NON validée (à écouter).
- F4, 100 graines (`decisions_f4_v10.json`) : actif 30 h → biome médian 8 (P10 7, P90 8, min 6, max 10, 10 Renaissances) ;
  occasionnel 60 h → 5 (4-6) ; soir 60 h → 4 ; prudent 60 h → 12 pour les 100 graines (biome 12 à 15,1 h médiane).
  Simulation seulement : non comparée à des actions réelles dans Studio.
- NON fait : vérification à l'image des biomes 1-9, tutoriel en jeu avec plusieurs profils, gardiens, compagnons,
  performances multi-clients (séance Studio au premier plan à autoriser).

## Phase 9, CQ V9 (2026-12-13, place privée version 135) — détail et statuts : CQ_V9_RAPPORT.md
- `tools/check.sh` : **TOUT EST VERT**, 22 368 assertions (le test « biome 8 » passe sur la médiane : 8, extrêmes 7 et 10).
- Empreintes dépôt = Studio pour les 12 scripts V9 (Monde9, Biome04, WorldBuilder, Ambiance, GuardianFx,
  GraphicsProfile, Monde9Fx, BaseService, FusionFx, HatchReveal, Reglages, Main).
- Sons : 9 Audio, modération « Approved » (vérifié par Open Cloud). Non écoutés.
- FPS (Studio au premier plan, plafond 60) — Élevé : B1 60 (362 k tri, 168 rendus, 1 416 Mo), B2 60 (320 k), B3 60
  (298 k), B4 59,8 (333 k), B5 60 (275 k), B6 58,8 (p99 21 ms, 246 k), B7 59,5 (242 k), B8 60,1 (189 k), B9 60 (152 k).
  Faible / Moyen : 60 partout. Ultra : B6 55, B7 57, B8 58, reste 60. Sans niveaux de détail : 60 partout, B1 969 k tri.
- Charge (4 bases pleines, 84 dragons, 40 lézards) : 60,0 FPS place / base / entrée ; serveur 58,8 Hz ; 9 443 instances.
- Tutoriel, profil neuf `ESSAI_debutant_cq9`, sans commande admin : 16/16 ; reprise après déconnexion à l'étape 11 OK.
  Défaut : Roll Rare à 4 410 pièces à l'étape 15 (relance nécessaire).
- Corrections mesurées en jeu : eau B4 y 2,58 ; lave B6 y 2,35 ; aurore transparence 1,00 en B4 et B6, 0,88 en B5 ;
  0 bloc « Cristal » restant (48 archivés) ; 0 colonne près des nids et du gardien B9. Non revues à l'image.

## Phase 9, CQ V8 (2026-12-13, place privée version 132, Studio en ARRIÈRE-PLAN, profil ESSAI_admin1)
- `tools/check.sh` : 22 363 assertions OK ; seul échec, connu et laissé ouvert (consigne CQ V8 §11) :
  `progression.spec:25` biome 8 (le joueur simulé atteint le biome 7). Build OK.
- Export Blender (`export_monde9.py -- 4 5 6 7 8 9`) : relief de la zone jouable = 0 dans les 6 biomes. Triangles
  affichés (tout le biome, avant niveaux de détail) : B4 107 k, B5 89 k, B6 83 k, B7 92 k, B8 96 k, B9 82 k.
- Studio, mode Édition : MeshParts importés 74 / 60 / 58 / 63 / 137 / 53 (= nombre de FBX de l'export).
- Empreintes des 16 scripts touchés : dépôt = Studio (Monde9Assets, Monde9, Monde9Fx, Monde9Lod, Tutoriel, Main,
  GameConfig, Monde9Data/Biome01-09).
- Partie de test (serveur) : `Monde9.missing(b)` = 0 pour b = 1..9 ; pièces posées par biome 447 / 390 / 263 /
  579 / 565 / 510 / 571 / 959 / 389. `U_EauMarais*` : Glass 0,35 ; `U_Aurore0-3` : Neon 0,70 ; `U_RiviereLave` :
  Neon ; aucune pièce « Braises ».
- Partie de test (client, personnage posé sur place) : marais → émetteur actif, Atmosphere densité 0,40 / brume 2,19 ;
  biome 7 → densité 0,33, éclairs cachés entre deux apparitions ; aurore : transparences 0,67-0,76 (animées). Profil
  « Faible » (adaptation automatique : Studio en arrière-plan), d'où des taux de particules réduits.
- Console : seulement l'avertissement déjà connu « rbxassetid://203785492 … Asset type does not match » (origine non
  identifiée, antérieure au CQ V8).
- Non testé : rendu à l'image (couleurs réelles, lisibilité de l'eau, densité de la brume, aurore de nuit), éclair vu
  à l'écran, FPS / temps d'image / mémoire sans flou, scénarios chargés (§9), téléphone réel, tutoriel à l'image.

## Phase 9, CQ V7 (2026-12-13, place privée version 130, Studio en ARRIÈRE-PLAN, profil ESSAI_admin1)
- Synchronisation Studio = dépôt vérifiée par empreintes (11 scripts modifiés, identiques).
- En jeu (serveur) : biomes 1-6 posés (449 / 389 / 262 / 449 / 434 / 297 pièces), 2 103 pièces étiquetées `M9Lod`.
- En jeu (client, profil Élevé), caméra à l'entrée du biome 1 : niveau 1 (complet) 79/494 affichés, niveau 2 (allégé)
  276/494, niveau 3 25/103, niveau 4 61/78 ; `LodTest = off` : 494/494, 0/494, 103/103, 78/78 (attendu). Le client
  n'a reçu que 1 169 pièces sur 2 103 (StreamingEnabled, autour du personnage) : normal.
- FPS : **mesure impossible** dans cet état (Studio non affiché : 15 images/s plafonnées, 0 triangle dessiné, identique
  avec et sans niveaux de détail). Objectifs 60 FPS PC / 30 et 60 mobile NON vérifiés.
- Calcul (données d'export, pas une mesure) des triangles envoyés au rendu, 6 biomes, caméra à l'entrée du biome :

  | Vue | Sans LOD | Faible | Moyen | Élevé | Ultra |
  |---|---|---|---|---|---|
  | B1 | 476 k | 140 k | 165 k | 193 k | 231 k |
  | B3 | 476 k | 170 k | 207 k | 238 k | 302 k |
  | B5 | 476 k | 152 k | 174 k | 199 k | 247 k |
  | B6 | 476 k | 142 k | 159 k | 177 k | 209 k |

- `check.sh` : 22 363 assertions OK ; seul échec : « progression : biome 8 (biome 7) » (connu) ; build OK.
- Test « biome 8 », sensibilité (simulation, joueur actif, R10, graines 1 à 8) : règle actuelle (30 min) 8,8,10,8,8,8,7,7 ;
  20 min : 8 partout ; 10 min : 8 à 10 ; 5 min : 10 à 11. Le test n'utilise que la graine 7 (une des deux à 7).

## Phase 9, CQ V7 — mesures avec Studio AFFICHÉ (accord de l'utilisateur, place version 131)
Profil Élevé, personnage posé à l'entrée du biome, caméra fixe à hauteur de joueur, 5 s par mesure, alternance
niveaux de détail actifs (on) / coupés (off). Fenêtre « Content de te revoir » ouverte pendant ces mesures (flou de menu
actif : conditions identiques entre on et off, mais plus lourdes qu'en jeu). Plafond de l'écran : 60 images/s.

| Vue | Mode | FPS médian | 1 % le plus lent | Triangles dessinés | Appels de dessin |
|---|---|---|---|---|---|
| B1 | on | 60,3 | 18,6 ms | 254 k | 156 |
| B1 | off | 60,1 | 18,6 ms | 426 k | 245 |
| B1 | off | 60,1 | 19,4 ms | 334 k | 151 |
| B4 | on | 60,1 / 59,8 | 18,9 / 20,9 ms | 203 k / 207 k | 200 / 205 |
| B4 | off | 59,6 / 59,6 | 22,1 / 24,5 ms | 271 k / 278 k | 231 / 233 |
| B6 | on | 59,9 | 19,6 ms | 149 k | 149 |
| B6 | off | 59,3 | 54,0 ms | 154 k | 164 |

- Trois mesures à 15 FPS écartées : Studio avait perdu le premier plan (valeurs de Studio sans focus).
- Mémoire du client : 1 100 à 1 730 Mo selon la vue (baisse continue pendant la séance : libération des biomes quittés).
- Lecture : sur ce PC, 60 FPS (plafond) avec ou sans niveaux de détail ; le gain se voit sur les triangles (−25 à −40 %),
  les appels de dessin et les ralentissements ponctuels (1 % le plus lent). Téléphone : NON testé (aucun appareil).
- Captures `CAPTURES/cq_v7/` : B4 Marais, B5 Glacé, B6 Volcanique à hauteur de joueur ; vue aérienne B4-B6.
- **Défaut trouvé et corrigé** : l'aurore du biome 5 (`U_Aurore`, Neon opaque de 520 studs) paraissait une plaque cyan
  plate depuis le Marais et du ciel → Transparency 0,7 (`Monde9.style`). Avant/après dans `CAPTURES/cq_v7/`.

## Phase 9, CQ V6 (2026-12-13, place privée, Studio affiché avec accord, profil ESSAI_admin1)
Tests automatisés en jeu (scripts dans Studio, voleurs de test et avatar de test) ; AUCUN test avec de vrais joueurs.
- Vitesse des gardiens en poursuite (Heartbeat, après le rugissement de 1,4 s, dans leur biome) : biomes 1-12 =
  14,0 / 15,5 / 17,0 / 18,5 / 20,0 / 21,5 / 23,31 / 24,5 / 26,0 / 27,5 / 29,0 / 30,5 (attendu 14 + 1,5 × (b − 1)).
  Une première mesure à 0,25 s d'intervalle était faussée (réveil compté, voleur rattrapé) : non retenue.
- Ralentissement en portant (vraie invite « Voler l'œuf », vitesse imposée / parcourue sur 1 s), Force 0 :
  Petit 25,13 / 25,21 ; Moyen 23,92 / 23,91 ; Demi-grand 21,29 / 21,41 ; Grand 17,77 / 17,81 ; Gros 13,37 / 13,39
  (libre 25,77). = formule F4 × 0,975 (bonus d'explorateur 5,18 % réduit de moitié avec un œuf, voulu).
  Force 50 : Petit ×0,975, Moyen ×0,956, Demi-grand ×0,936, Grand ×0,912 (formule × 0,975).
- Déconnexion simulée d'un voleur portant un œuf : nid « vide » puis plein après 10 s (DropReturnSeconds) ;
  36/36 œufs posés ; bilan des 12 biomes sans doublon ni perte.
- Sons des gardiens (création des Sound côté client pendant une vraie poursuite) : rugissement, pas (terrestres,
  biomes 1-2), battement (volant, biome 3), claquement à la capture, respiration au sommeil. Écoute humaine non faite.
  Défaut trouvé : 342 respirations en 12 s → corrigé (2 après correction).
- Zone de capture / visuel : B1 zone 12×9×28 (+4) contre visuel 12×21×37 ; B2 12×9×30 / 22×32×41 ; B3 13×10×31 /
  44×30×44 (ailes et ramure exclues). Zone inchangée.
- 8 animations : modes de GuardianPose (Sommeil, Éveil, Rugissement, Déplacement, Poursuite, Capture, Abandon,
  Retour) déduits des sons et d'une capture en poursuite ; chaque animation n'a pas été filmée une à une.
- FPS, vue fixe (0,70,−160) → (0,0,−330), 10 s : avant 60,0 médian, 1 % lent 18,7 ms, 242 508 triangles ;
  après 61,4 / 57,5 / 47,7 (charge du PC variable). Alterné même session (8 s) : avec V2 51,4 / 42,5 / 48,6 ;
  sans V2 50,8 / 46,9 ; triangles 577 k / 247 k. Mobile non mesuré.

## Phase 9, CQ V4 (2026-12-12 nuit, place privée version 118, profil ESSAI_admin1)
- [OK] Lune : 22 329 assertions (dont `speedbonus` : paliers, prix, interruption, plafonds, rôle exclusif).
- [OK] Entraînement en jeu : 1 500 pièces payées, cavalier à 16 studs, panneau « encore 19 s », palier 1 gagné,
  vitesse 24,00 → 24,25, atterrissage automatique ; arrêt à 7,7 s puis reprise sans nouveau paiement, palier 2 atteint.
- [OK] Explorateurs en jeu : 2e explorateur refusé avec 1 place, accepté après achat ; 5 niveaux achetés ; les deux
  lézards quittent la récolte ; bonus +5,18 % → vitesse 24,50 → 25,77 ; à 25 studs/s ils restent à ±4,5 studs sur les
  côtés, 2,5 à 2,9 studs en retrait.
- [NON VÉRIFIÉ À L'IMAGE] station, dragon en vol, vent, écran des lézards (rendu 3D suspendu, Studio réduit).
- [NON TESTÉ] œuf porté avec explorateurs en vraie poursuite (logique testée par Lune), plusieurs joueurs à la station,
  téléphone réel, FPS réels (plafond de 15 FPS sans focus, voir captures_phase9/cq_v4_gardiens/PERFORMANCES_CQ_V4.md).

## Phase 9, gardiens V4 en jeu (2026-12-12 soir, place privée, profil ESSAI_admin1)
- [OK] Les 12 gardiens installés avec tête et mâchoire ; captures individuelles `REFERENCES/captures_phase9/gardiens/`.
- [OK] Cycle des 8 animations filmé pour les 12 (4 vidéos de 25 s, `REFERENCES/captures_phase9/videos/`).
  Mesures (gardien 12) : tête de −0,31 (sommeil) à +0,54 rad (rugissement), gueule ouverte jusqu'à 0,73 rad
  (rugissement, capture), lacet 0,25 au réveil et à l'abandon ; les yeux suivent la tête (écart 0).
- [OK] 3 voleurs simultanés (biome 1) : poursuite d'un seul gardien, les 3 œufs arrivent au village, abandon puis
  retour au repaire (vidéo `poursuite_3_voleurs_biome1.mp4`).
- [OK] Capture (biome 2, voleur ralenti à 6 studs/s) : rattrapé en 7 s, « L'œuf retourne au nid », gardien de retour
  au repaire en 7 s. Vidéo ratée (caméra masquée par un arbre), à refaire.
- [NON TESTÉ] Vrais joueurs multiples (seulement des voleurs de test), 5 tailles × 12 biomes, valeurs +8 %/+1,8.

## Maquettes de la phase 9 V2 (2026-12-12)
Contrôles faits (visuels, sur chaque image) : 12 emblèmes, 11 transitions, village (4 vues), 3 concepts d'entraînement,
12 stades de Rebirth, 12 gardiens, 12 nids, 5 plans de la Chute Céleste, créatures et village de Noël, scène des
explorateurs, vue LOD ; 22 écrans Admin PC et 10 téléphone (aucun débordement détecté par `rendre_admin.mjs`), écrans des
explorateurs PC et téléphone. Défauts trouvés et corrigés : lézards de profil puis cachés, rectangle vert (dos du panneau
de nom), badge qui recouvrait le bouton Rebirth, boutons coupés sur téléphone, filigrane sur les boutons mobiles,
légende du graphique coupée. Chemin des poursuites : seuil du biome 8 vérifié (base des éclats à |x| = 44, hors du chemin).
Simulation de vitesse : `python tools/simulation_vitesse_v2.py` (tableau en sortie, graphique). Non testé : rien n'est
intégré au jeu (aucun test Studio possible à ce stade).

## Test comparatif Tripo / Blender (2026-12-11, place privée)
Import, échelle, 35 os, 4 animations et 30 copies animées vérifiés en mode Jeu : voir TRIPO_BLENDER_PIPELINE.md §8.
Non testé : téléphone, 4 bases pleines.

## Automatisés — `tools/check.sh` (2026-12-09, session cloud Linux)
| Étape | Résultat |
|---|---|
| StyLua (format) | OK |
| luau-lsp analyze, mode strict, définitions API Roblox (luau-lsp 1.53.0) | OK, 0 erreur sur 32 fichiers Luau |
| Lune : economy, daynight, incubation, offline, roll, ratelimit, data | 246 assertions OK |
| `rojo build` → EscapeWithADragon.rbxlx | OK |

Ce que couvrent les tests Lune : formules d'économie, prix, bonus d'amis, formatage ; cycle jour/nuit et
chevauchements de nuit ; incubation (interpolation, nuit, horloge reculée) ; hors ligne (nuit ×2, plafond,
sans lézard, horloge reculée) ; tirages pondérés + fréquence empirique ; limiteur ; cohérence des catalogues (93/60/12/8, répartition, œufs sans dragon).

## Aperçu visuel hors Studio — `tools/preview/apercu.sh`
Exécute le vrai `WorldBuilder.build()` dans Lune (1 361 pièces), rendu Blender → `REFERENCES/apercus/`.
A détecté et fait corriger : entonnoir plat (→ coupe), vortex sans lien avec l'entonnoir (→ tornade continue),
classements masquant la place (→ déplacés sur les côtés).

## Contrôle qualité du 2026-12-09 — ce qui a été réellement vérifié
- `tools/check.sh` : TOUT EST VERT (295 assertions, dont `vortex` : 12 stades, chaque Rebirth change nom + couleur,
  effets croissants, échelle bornée).
- Rendus Blender réels (Cycles) inspectés image par image : dragon (7 vues, 3 animations), lézard (5 vues, 3 animations),
  vortex (stades 0/3/7/11), base complète (vue 3/4, face, vue joueur), 16 icônes. Défauts trouvés et corrigés pendant la
  session : origine des modèles du kit (enterrés), dalles surexposées, vortex « spaghetti » puis rose, icônes Freestyle.
- **Non vérifié** : tout ce qui suit dans Roblox Studio. Aucun écran de Studio n'a été affiché ; rien n'est « validé
  visuellement » en jeu.

## Studio — session locale sur le PC de l'utilisateur, 2026-12-09 (commit b795559, Play Solo)
- A ✅ « serveur prêt », aucune erreur rouge ; DataStore en mémoire (normal hors API). 3 avertissements
  « rbxassetid://203785492 type d'asset incorrect » : id absent de src/ (origine à identifier, non bloquant).
- B ✅ `eclosion_test.luau` : 4 cinématiques (Commun, Rare, Légendaire, Cosmique) enchaînées SANS erreur ; éclats,
  croissance du dragon, rayons dorés (Légendaire), flash + teinte (Cosmique), fiche complète, Passer/Continuer ;
  après fermeture : caméra Custom/Humanoid/FOV 70, aucun résidu (GUI, workspace, ColorCorrection) ; fond sombre OK.
- Défauts relevés puis corrigés dans le code (à re-vérifier en Studio) : HUD visible pendant la cinématique →
  masqué puis restauré ; fiche semi-transparente → opaque ; fiche cachant le bas du dragon → caméra recadrée ;
  scène trop sombre au palier Légendaire, runes peu visibles, œuf terne → 2 lumières de scène, runes en incrustations
  Neon (les glyphes Unicode ne s'affichaient pas), œuf plus clair ; flash Cosmique beige ~1 s → 0,3 s, plus léger.
- Non faits : C (parcours réel), D (téléphone), E (performances), F (plan en 14 points). Dragons encore en primitives
  (FBX non importés).

## Studio — session locale, suite (2026-12-09, Play Solo, parcours réel SANS ressources ajoutées)
Test C — vrai nouveau joueur (aucune triche) :
- ✅ départ : Brindeflamme présent au slot 1 (après correctif DataService) ; le collecteur se remplit.
- ✅ récolte manuelle (« Récolter », maintien 0,25 s) ; orbes visibles dans le dos (après correctif) ; limite 15/15.
- ✅ vente en marchant sur la zone de vente (7/orbe) ; ✅ Roll gratuit par le vrai bouton ; ✅ premier lézard acheté.
- ✅ récolte automatique par le lézard (+21 en 16 s) ; ✅ cycle jour/nuit (notifications, production ×2 la nuit).
- ✅ SAUVAGE → biome 1 ; ✅ vol d'œuf (« Voler l'œuf ») ; ✅ poursuite du gardien (47 → 32 → 18 studs) ;
  ✅ rattrapé → l'œuf retourne au nid ; ✅ 2e essai : « Œuf Commun sécurisé », placé seul dans l'incubateur 1.
- ✅ incubation réelle (~2 min 30) puis vraie éclosion : nouvelle cinématique (HUD masqué, runes Neon), fiche
  Ventelot Commun · Diamant ; après « Continuer » : caméra Custom, FOV 70, HUD restauré, dragon placé au slot 2.
- ✅ améliorations : panneau OK, achat « Dragons producteurs » 150 (slots 2 → 3). ⚠ 1er clic perdu → corrigé (voir CHANGELOG).
- ✅ Rebirth : panneau, coût 50.0K, pertes/conservés/multiplicateur affichés, « Fonds insuffisants » grisé.
- ⬜ non refait cette fois : chaîne vortex → entonnoir filmée (tools/studio/trace_chaine_orbe.luau).
Vérifications des correctifs locaux : ✅ probabilités minuscules « 0.004 % », « 1 sur 141K », « 1 sur 1.35M » ;
✅ orbes dans le dos visibles ; ✅ invites Roll/Améliorations sans « infinite yield ».

Test D — profils d'appareils (simulateur Studio, PAS un vrai téléphone) :
- Galaxy A06 (800×360, pire cas) : ❌ boutons latéraux 21×21 px, navigation 22 px → corrigé → ✅ barre rapide 44×44,
  colonnes 39 px, navigation 36 px ; joystick et saut libres ; aucun chevauchement sac/barre.
- iPad 10e gén. : ✅ cibles ≥ 44 px. ❌ simulateur avec clavier → mise en page PC, panneau Stats SUR le joystick →
  corrigé (stats repliées sur tout écran tactile). ⚠ le simulateur renvoie parfois une caméra 1×1 > 10 s : le profil
  retombe alors sur « Phone » (mise en page tactile la plus sûre). À revérifier sur un vrai appareil.
- Xbox One (1920×1080, 10-foot) : ❌ colonnes à 8 px du bord (overscan TV) → corrigé → ✅ tout le HUD en zone sûre.
- Console : aucune erreur.

Test E — performances (partiel) :
- Base pleine (21 dragons, 10 lézards actifs, via `ServerStorage.StudioTest`, Studio uniquement) : serveur ✅ 60 Hz,
  pire frame 25 ms ; +7 instances serveur seulement (créatures dessinées côté client).
- Côté client : ⚠ mesure NON fiable — le rendu 3D de Studio est devenu noir en cours de session (même partie neuve
  sans charge : 15 FPS, écran noir). À refaire après redémarrage de Studio, puis avec 4 bases pleines (test multi-clients).

## Studio — import des vrais modèles (2026-12-10, Play Solo, lieu cloud version 8)
- ✅ 33 + 7 envois Open Cloud approuvés ; Assets reconstruit sans erreur (tailles vérifiées : dragons 9-10 studs,
  lézards 4,2-4,6, décors à l'échelle 1 m = 1 stud ; os du cou des lézards vers -Z).
- ✅ En jeu : DecorKit remplace 84 perchoirs, 12 incubateurs, 20 stations Roll, 4 entonnoirs, 4 stands, 4 panneaux,
  52 arbres, 18 cerisiers, 9 lanternes ; aucune erreur de script (seuls avertissements : textures encore en génération
  côté Roblox au premier lancement).
- ✅ `StudioTest fillBase` : 21 dragons en vol de production (modèles réels pour Quadrupède/Wyverne/Serpentin,
  primitives pour les 9 autres archétypes), 10 lézards quadrupèdes sur le chemin, argent qui monte (27 M).
- ⬜ Non revérifié cette fois : cinématique d'éclosion avec un modèle réel, panneau d'améliorations (orientation à
  contrôler de près), luminosité des zones collecte/vente, performances 4 bases, `tools/check.sh` (StyLua, luau-lsp et
  Lune absents du PC : seul `rojo build` a été lancé, OK).

## Studio — animations et lézards v4 (2026-12-10, lieu cloud, enregistré en version 12)
- Os conservés à l'import : Dragon_Quadrupede 72 os (corps + néons), Wyverne 61, Serpentin 27 ; lézards v4 18 os.
- Animation « Vol » jouée sur Dragon_Quadrupede (Animator:StepAnimations en édition) : ailes levées et déployées,
  capture vérifiée après correction du repère (première version : ailes tordues -> corrigé).
- Play Solo + `fillBase` : dragons Quadrupède/Wyverne/Serpentin et lézards Gecko/Varan/Basilic/Collerette ont 1 à 3
  pistes actives ; os Queue2 d'un lézard et AileBras.L d'une wyverne bougent (Transform mesuré sur 0,2 s).
- 25 dragons d'autres familles restent en primitives sans animation (pas encore de modèle Blender).
- NON vérifié visuellement en jeu : la fenêtre Studio était réduite (captures noires) -> à revoir sur la vidéo.

## Studio — CQ V4 suite (2026-12-10, Play Solo, lieu cloud enregistré en version 25)
Vidéos : `REFERENCES/tests_studio_2026-12-10/demo_cq_v4_{1,2,3}_*.mp4` (3 x 30 s, hors git).
- `tools/check.sh` : TOUT EST VERT après chaque modification.
- Village (capture) : statue dorée, classements remplis (« 1. [joueur] · … »), allées, cristaux. ✅
- Gardien biome 1 (capture) : vrai dragon, plus de bloc rose ; agrandi et posé au sol après une 1re capture. ✅
  Poursuite déclenchée par un vrai vol d'œuf : NON refaite (mécanique serveur inchangée).
- Icônes : 20/20 affichées au HUD (captures avant/après recadrage et correction du chevauchement). ✅
- Éclairs du vortex : 4 rayons de 199 à 266 studs mesurés avant correction, 0 après. ✅
- Éclosion déclenchée par la vraie remote (Infernus, Fulgurion, Chronodrake, Orion Draconis) : vrai modèle, rayons,
  pas de flash plein écran ; « Passer » -> fiche ; fermeture -> caméra Custom, FOV 70, HUD rétabli, scène supprimée. ✅
- Lézards (capture rapprochée) : taches noires disparues, yeux lisibles, orbe sur le dos, pattes au sol. ✅
- Nuit (ClockTime 22) : lisible, pas de surexposition ; jour : OK. ✅
- Format téléphone (fenêtre 996x409) et tablette (816x769) : HUD et menu « Mes dragons » sans chevauchement après
  corrections. Console (manette, marge TV) : NON testé (pas d'émulation manette via MCP). Tactile réel : NON testé.
- Performance (Studio = client + serveur dans un seul processus, valeurs relatives) : 4 bases pleines, 74 modèles,
  69 pistes d'animation : 33,8 FPS sur la place, 38,0 FPS dans la base (pire image 58-69 ms), serveur 26,7 Hz,
  mémoire 801 Mo (avant LOD : 18,9 FPS dans les mêmes conditions).
- Artefact de test connu : `require(Shared.Net)` depuis l'outil MCP crée un 2e dossier Remotes (cache de modules
  propre au plugin) — pas un bug du jeu.

## Studio — CQ V5 (2026-12-10, Play Solo, vidéos REFERENCES/tests_studio_cq_v5/)
- `tools/check.sh` : TOUT EST VERT, 352 assertions.
- Lézards (v5_1), œufs 8 familles × 5 tailles (v5_6), éclosion (v5_7) : vérifiés à l'image.
- Gardiens (v5_8) : prise d'œuf réelle à la touche E ; fuite réussie (biomes 1 et 3) ; capture au contact du corps
  (biome 2), étourdissement 1,5 s, œuf rendu au nid.
- Biomes 1-3 (v5_9) : survol complet.
- Village et bases (v5_10) : tour de la place ; une base passée aux paliers Rebirth 0, 1, 3, 6 et 9.
- Interface (v5_11) : menus ouverts et fermés à la souris (Renaissance, Index, Dragons, Paramètres, Œufs, Roll,
  Améliorations) ; texte des boutons lisible.
- Performances (Studio seulement) :

| Lieu (Studio, Play Solo, PC) | Client | Pire image | Mémoire client |
|---|---|---|---|
| Village (place) | 41 FPS | 30 ms | 391 Mo |
| Entre les 4 bases au palier Rebirth 9 | 40 FPS | 125 ms (1 pic) | 408 Mo |
| Biome 1 Prairie | 42 FPS | 55 ms | 481 Mo |
| Biome 2 Forêt | 43 FPS | 31 ms | 557 Mo |
| Biome 3 Désert | 42 FPS | 83 ms | 441 Mo |
| Poursuite (œuf pris en biome 1, gardien actif) | 39 FPS | 39 ms | 646 Mo |

Serveur : 39,5 Hz avec les 4 bases au palier 9 ; 36,2 Hz pendant la poursuite ; 460 Mo. Monde : 4 623 parts,
69 émetteurs de particules, 240 lumières. **Mesures Studio uniquement** : le client et le serveur tournent dans le
même processus que l'éditeur, ce qui plafonne autour de 40 FPS / 40 Hz. Téléphone, tablette et console réels :
**non mesurés**, à faire sur appareil avant publication.

## Studio — Phase 6 (2026-12-10, Play Solo, vidéo REFERENCES/tests_studio_phase6/phase6_parcours_nouveau_compte_R3.mp4)
Nouveau compte (profil vierge : 0 argent, 2 emplacements, 0 Renaissance, 0 lézard). Toutes les actions passent par
les vrais menus et le vrai serveur. **Le temps de jeu entre les étapes est simulé par `StudioTest:Invoke("grant")`**
(argent crédité, montants indiqués par la simulation) — déclaré, pas un parcours de 30 h réel.
- ✅ Collecte réelle au collecteur + vente au comptoir (0 → 35 / 42).
- ✅ Roll gratuit, achat d'un lézard (250), menus Améliorations : 3 emplacements (→ 5), 1 lézard actif de plus.
- ✅ Vol d'un vrai œuf (biome 1), retour, incubation, éclosion, fiche, nouveau dragon placé seul sur l'emplacement 2
  (1er parcours ; dans la prise filmée l'œuf n'a pas été ramassé, étape sautée).
- ✅ « Mes dragons » : Niveau 1 → 3 et Vitesse de vol 0 → 1 ; valeur 7 → 8 / orbe, vol 10,3 → 9,8 s, 40 → 49 / min.
- ✅ R1 refusée tant que l'argent manque (« Fonds insuffisants »), puis faite (15 K) : argent 0, emplacements 2,
  dragons et niveaux conservés, base au stade 1.
- ✅ R2 : argent suffisant mais 2/7 emplacements → ❌, bouton « Débloque 7 emplacements », serveur refuse ; après achat
  de 5 emplacements → faite (×2,0). R3 avec 9 emplacements → faite (×2,5), base au stade 3, survol filmé.
- ✅ Pastille « ! » du bouton Rebirth : corrigée pendant le test (ne tenait compte que de l'argent).
- ✅ Automatisés : `tools/check.sh` TOUT EST VERT (dont `progression.spec`, `economy.spec` +7 assertions).
- ⬜ Non testé : progression hors ligne réelle (formule testée en Lune seulement), vrais appareils, multijoueur.

## NON testé (aucun accès à Roblox Studio depuis la session cloud)
Exécution réelle des services, physique, ProximityPrompts, interface, réplication, DataStore, multijoueur,
performances mobile/console. Statut de ces fonctionnalités : « écrit, vérifié statiquement, non testé en jeu ».

## Plan de test Studio (à exécuter par l'utilisateur ou une session reliée au PC)
0. v2 — Éclosion : Play, barre de commande vue serveur → `tools/studio/eclosion_test.luau` : 4 cinématiques à la suite
   (Commun, Rare, Légendaire, Cosmique). Vérifier : socle + runes + fissures + éclats + dragon + fiche ; bouton Passer
   (saute à la fiche, puis ferme) ; caméra rendue au joueur ; refaire en émulation Téléphone (plus court, moins de
   particules, pas de faisceaux) ; MicroProfiler : pas de pic > 33 ms pendant l'explosion.
0b. v2 — Performance : importer Braisillon/Orageante/Astreon (corps + _Neon), en poser 21 sur les perchoirs d'une base
   et 4 bases occupées : FPS PC et émulation téléphone, à noter ici.
1. Play Solo : sortie « [Escape With a Dragon] serveur prêt », aucune erreur rouge.
2. Le dragon de départ vole perchoir → vortex → entonnoir ; une orbe tombe dans la collecte toutes les ~9 s.
3. « Récolter » remplit le sac (x/15, orbes visibles dans le dos) ; marcher sur VENTE crédite l'argent.
4. Panneau → Améliorations : achat débite le bon montant.
5. Station Roll → ROLL → Acheter : un lézard transporte collecte → vente, l'argent monte seul.
6. SAUVAGE → voler un œuf → le gardien poursuit → retour au village → œuf en incubation (menu Œufs).
7. Test → 4 clients : 4 bases distinctes, bonus amis si amis.
8. Quitter/revenir après 5 min : récapitulatif hors ligne cohérent.
9. Interface : tester en émulation Téléphone (iPhone), Tablette (iPad) et Console (Xbox) dans Studio ;
   joystick et saut jamais recouverts, menus fermables, manette : B ferme le menu.
10. Vortex : coller `tools/studio/vortex_stades.luau` dans la barre de commande (Play, vue Serveur) — 13 paliers de 4 s :
    couleur, nom de stade, particules et éclairs changent à chaque valeur ; aucune gêne de caméra au sol.
11. Relief et éclairage : collines autour du village, crêtes dans chaque biome, aucune colline sur une parcelle,
    la place ou le chemin ; ombres et brume visibles ; FPS mobile (émulation) acceptable.
12. Chaîne d'orbe à filmer (journal écrit : `tools/studio/trace_chaine_orbe.luau`, 90 s) : dragon décolle → entre dans le vortex → ressort avec une orbe → la dépose dans l'entonnoir
    → orbe visible dans la collecte → lézard la ramasse → la porte à VENTE → l'argent augmente.
13. Récolte manuelle : orbes visibles dans le sac à dos du joueur, blocage à 15/15.
14. Paramètres : « Masquer les dragons des autres joueurs » et la taille d'interface persistent après reconnexion.

## CQ phase 6 — 2026-12-10 (Studio, Play Solo, PC local)

### Rebirth et grands nombres (Lune, `tests/economy.spec.luau`)
- Emplacements nécessaires = 21 pour r = 8, 9, 10, 12, 25, 50 et 1000 ; 5 + 2 r en dessous. ✅
- (Anciennes valeurs, remplacées le 2026-12-11 par 25 000 / 175 000.) Coût (plancher ×1,15) : 1er Rebirth 15 000, 2e 150 000 (+ test du vrai `GameConfig`) ; coûts strictement croissants,
  finis, rapports entre paliers ∈ [1,15 ; 10] ; 51e Rebirth ≈ 2,83 T (entier exact, < 2^53) ; niveau 1e9 sans boucle infinie. ✅
- Formatage : 1.00Dc, 2.50Ud, 1.37Vg, 1.23e70, -1.23e70, 1.00e81, ∞ ; 1e33 → « 1.00Dc » (avant : « 999No »). ✅

### Simulations (Lune) — voir ECONOMY.md et `REFERENCES/simulations_phase6/`
9 stratégies + 2 variantes ; `tests/progression.spec.luau` (actif, graine 7) dans `check.sh` : 1er achat < 3 min,
5 emplacements < 30 min, R1 entre 15 et 60 min, 10 Renaissances atteintes, saut max ≤ 2,5, biome ≥ 8, mutation Or vue. ✅

### Statistiques du panneau « Mes dragons » (capture `REFERENCES/tests_studio_phase6/cq_sauvegarde/1_*.jpg`)
Chronodrake : 428K pièces/orbe × 11,9 orbes/min = 5,10M pièces/min ; aller-retour 5,0 s ⇒ 60/5,0 = 12 orbes/min
(affichage arrondi d'un aller-retour 5,04 s) ; en-tête : 177,8 orbes/min, 14,1M pièces/min, multiplicateurs détaillés.
Après 3 niveaux + 2 niveaux de vol : 582K × 13,1 = 7,63M pièces/min, vitesse 22,0 (+10 %), aller-retour 4,6 s. ✅

### Déconnexion / reconnexion RÉELLES (sauvegarde) — limites en fin de section
Environnement : Studio, accès API DataStore **désactivé** (réglage de sécurité du jeu, non modifié sans accord) ⇒
magasin mémoire **au format JSON identique à DataStore** (encodé/décodé à chaque écriture). Le passage d'un serveur à
l'autre se fait en exportant la sauvegarde JSON écrite par le serveur A, puis en la déposant dans
`ServerStorage.StudioSaves.P_<userId>` (Studio uniquement) que le serveur B relit à son démarrage. Déconnexion = vrai
`Player:Kick()` (événements PlayerRemoving → sauvegarde avec libération du verrou), reconnexion = nouveau Play
(nouveau serveur, vrai chargement `DataService.load` + `OfflineService`).

| Étape | Résultat |
|---|---|
| A. Profil construit : 21 dragons (8 mutations, 5 tailles), 10 lézards, LizardSlots 9, 21 emplacements, 1 œuf **volé dans le biome 1 et rapporté à pied** puis mis en incubation, 1 dragon retiré de la production | ✅ |
| A. Kick réel → sauvegarde : argent 41 070 750, verrou **libéré** (`lock = nil`), `lastSeen` = heure du kick, 4,6 Ko | ✅ |
| Absence : `lastSeen` reculé de 7 200 s (2 h **déclarées**, plus ~1 min 20 réelles) | — |
| B. Nouveau serveur : 21 dragons (mêmes uid, espèces, niveaux, mutations, tailles, emplacements, dragon retiré toujours retiré), 10 lézards, LizardSlots 9, 21 emplacements, Rebirth 0, `nextUid` 23 | ✅ identique |
| B. « BON RETOUR ! » : absence 2 h 01 min, **+1,00 B** pièces, 14,2 K orbes produites et vendues, œuf prêt (1), en incubation (0) — capture `2_bon_retour_2h.jpg` | ✅ |
| B. Améliorations après reconnexion (Chronodrake niv. 4, vol 2) puis sauvegarde | ✅ |
| Duplication 1 : verrou posé par un « autre serveur », +1 B accordé localement, sauvegarde | ✅ écriture refusée, argent sauvé inchangé (1 091 799 400) |
| ↳ défaut trouvé : la sauvegarde refusée renvoyait « réussi » | **corrigé** (`DataService.save` → `false` + avertissement), revérifié en Studio : normale = true, avec verrou étranger = false ✅ |
| Duplication 2 : reconnexion pendant qu'un autre serveur tient un verrou **récent** | ✅ chargement refusé, joueur expulsé (« Impossible de charger ta progression en sécurité »), sauvegarde intacte |
| Duplication 3 : verrou **périmé** (700 s > 600 s) | ✅ chargement normal, verrou repris par ce serveur |
| ↳ contenu : 21 dragons, 10 lézards, œuf, Chronodrake niv. 4 vol 2 (amélioration de la session B conservée) | ✅ |
| ↳ hors ligne appliqué **une seule fois** : +32,8 M au chargement (~3 min d'absence réelle), puis +17,4 M en 65 s = revenu en ligne seul (une sauvegarde automatique est passée) | ✅ |
| Aucun uid de dragon en double, `nextUid` conservé (23) à chaque étape | ✅ |
| Nettoyage : `StudioSaves` supprimé du lieu | ✅ |

**Limites (honnêtes)** : ce n'est PAS un vrai DataStore Roblox ; la concurrence entre deux serveurs est simulée par un
verrou forgé (pas deux serveurs réels simultanés) ; les 2 h d'absence sont déclarées en reculant `lastSeen`.
Pour un test sur le vrai DataStore : activer « Enable Studio Access to API Services » (accord de l'utilisateur requis),
puis rejouer exactement le même protocole (commandes `snapshot`, `kick`, `export`, `foreignLock`, `saveNow` de
`StudioTestHook`).

## Phase 7 — lézards, sauvegarde, écrans, performances (Studio, place de test privée, 2026-12-11)
`tools/check.sh` : TOUT EST VERT, 683 assertions.

| Test | Résultat |
|---|---|
| 93 dragons | ✅ 92 modèles propres + Braisillon (référence) ; aucun en formes provisoires |
| 60 lézards | ✅ 18 os chacun, tous affichés en marche, aucun sans modèle ni animation ; `lezards_vitrine.jpg`, `planche_lezards_60.jpg` |
| Lézards au travail | ✅ orbe sur le dos, trajets réels dans la base ; `lezards_base.jpg` |
| Roll (PC, format téléphone, format tablette) | ✅ gratuit, aperçu 3D, description, chances ; `lezards_roll*.jpg`. Défaut corrigé : aperçu vide au premier affichage |
| Aperçu au tout premier tirage d'une espèce | ⚠️ peut rester vide quelques secondes, le temps du téléchargement (PC saturé) |
| Index | ✅ 60 lézards listés après les dragons ; `lezards_index.jpg` |
| Monture, bouton du HUD en format tablette | ✅ vitesse 19 → 26 |
| Plané | ✅ chute de 55 studs : 3,66 s saut maintenu, 0,74 s sans. Depuis un simple saut (7 studs), effet presque invisible |
| Vol d'œuf en étant monté (biome 1, touche E) | ✅ œuf pris, vitesse 26 → 20,5 (bonus réduit), alerte des gardiens |
| VRAI DataStore (expérience privée) | ✅ selles achetées et équipée, fusion, fiole, cadenas, compagnon, lézard acheté : identiques après arrêt et nouveau serveur ; 2e achat de la même selle refusé |
| Performance, 4 bases pleines | ❌ NON VALIDÉ. Meilleure mesure : 38 images/s seul, 27 avec 4 bases (80 créatures, 495 000 triangles, 383 appels), avec un encodage vidéo en parallèle. Ensuite 4 à 15 images/s, même SANS aucune créature (0,7 Go de mémoire libre, processeur vers 100 %) : c'est la machine qui limitait. Référence du CQ V4 : 34 images/s |
| Téléphone, tablette, console réels ; manette ; tactile | ❌ NON TESTÉ (seule la taille d'écran a été simulée) |
| Console du jeu | aucune erreur de script ; avertissement répété `rbxassetid://203785492` (absent de nos sources, origine non trouvée) |

## Phase 7 — corrections obligatoires œufs / gardiens (Studio, Play Solo, 2026-12-10)
Lune : `tests/guardianchase.spec.luau` (12 assertions : vitesse pleine dans son biome, plafonnée hors biome, abandon à
l'entrée du village, acquisition seulement dans son biome). Studio (magasin mémoire, jeu principal non publié) :

| Test | Résultat |
|---|---|
| Biome 1 : vol, retour au village | ✅ œuf **toujours en main** au village (`CarryingEgg`, `EggSecured`), profil **sans œuf** (aucune incubation automatique) |
| Biome 10 (Force 85, vitesse 30) : vol puis course | ✅ gardiens 8, 7, 6, 5, 4, 3, 2, 1 en chasse ; le gardien 8 suit le joueur jusqu'au **biome 1** (z −731) ; à z −136 (village) : **plus aucun gardien en chasse**, œuf en main et sécurisé |
| Biome 12 (vitesse 36) : vol puis course de 107 s | ✅ 10 gardiens en chasse, le gardien 10 suit jusqu'au biome 1 (z −1200), abandon de tous à l'entrée du village, œuf en main |
| Arrêt pendant la poursuite (hors du biome du gardien) | ✅ rattrapé par les gardiens qui ont quitté leur biome → l'œuf retourne au nid |
| Retour à SA base, invite « Poser l'œuf » | ✅ œuf du biome 10 posé dans l'incubateur 2 (Œuf corrompu, 6 177 s) ; capture `REFERENCES/tests_studio_phase7/1_*.jpg` |
| Mort au village avec l'œuf en sécurité | ✅ l'œuf passe dans l'**inventaire** (pas perdu, pas incubé) |
| Bouton « Incuber » loin de la base | ✅ refusé (œuf reste dans l'inventaire) |
| Invite d'un incubateur de la base 2 (pas la sienne) | ✅ rien posé (refus serveur : base vérifiée) |
| Incubateur occupé le plus proche | ✅ l'invite affiche « Éclore / voir l'incubation » et donne le temps restant (une seule invite par incubateur) |
| Invite de l'incubateur 1 libre de SA base | ✅ œuf de l'inventaire posé, incubation démarrée |

Observation d'équilibrage (PROVISOIRE) : depuis le biome 12, jusqu'à 10 gardiens poursuivent en même temps ; sans
améliorations de vitesse/force, le retour depuis les biomes lointains est très difficile (voulu ? à valider en jeu).

## Phase 7 — montures, selles, compagnons (Studio, 2026-12-10)
Lune : `tests/dragonroles.spec.luau` (23 vérifications : rôles exclusifs, selles, vitesse plafonnée, bonus sans doublon).

| Test (remotes et touches réelles) | Résultat |
|---|---|
| Refus serveur | ✅ monter sans monture, dragon trop petit, selle sans argent, selle non possédée ou incompatible, rôle inconnu, dragon inexistant, selle déjà possédée |
| Monter / descendre | ✅ touche G, bouton Y de la manette ; changer pour une selle incompatible fait descendre ; mort : monture retirée, hauteur et vitesse rétablies |
| Vitesse | ✅ 18 → 24,3 (Royale +35 %) |
| Œuf pris depuis la monture | ✅ touche E, biome 1 et biome 7 |
| Rattrapé par le gardien | ✅ chute de la monture, œuf perdu, étourdi 1,5 s, bloc de collision retiré |
| Fuite biome 7 → village montée | ✅ 68 s, 1 à 6 gardiens à 58-126 studs, œuf en sécurité (mesuré avec `CarryFactor` 0,5, réduit depuis à 0,2) |
| Collisions | ✅ bute contre un tronc du village |
| Plané (saut maintenu) | ✅ chute 7,3 s au lieu de 1,5 s depuis 130 studs ; coupé avec un œuf |
| Compagnons | ✅ 3 maximum, même espèce refusée, quittent la production, force 29 → 31,17 (+7,5 %), 3 visuels à 7-8 studs du joueur |
| Panneau « Monture & compagnons » | ✅ clics réels (`8_*.jpg`) ; corrigés : « Force : 31.174999 », accents des familles |
| **NON vérifié** | ❌ **rendu 3D** de la monture, de la selle, du galop, de la pose assise et des compagnons ; caméra à l'œil ; téléphone, tablette. Le rendu 3D de Studio est tombé (mémoire du PC saturée, événement Windows 2004) puis Studio s'est fermé. Achat d'une selle payante : refus testés, achat réussi non testé |

## Phase 7 — fusions (Studio, 2026-12-10)
Lune : `tests/fusion.spec.luau` (compatibilité, résultat, chaîne complète Normal→Astral, coût, protection).

| Test | Résultat |
|---|---|
| Refus serveur (remote réelle) | ✅ même dragon deux fois, mutations différentes, espèces différentes, dragon protégé (cadenas), dragon inexistant |
| Fusion complète par l'interface | ✅ Mes dragons → Fusion → choisir 2 Braisillon Normal → aperçu « Braisillon Or (Moyen) », avant → après (20 → 30 pièces/orbe, vol 16,0 → 16,8, puissance 23 → 28), coût 938 → animation → Braisillon Or (`7a/7b/7c_*.jpg`) |
| État serveur | ✅ les 2 dragons consommés, le nouveau reprend l'emplacement de production 2, argent 3000 → 2062, Index fusions 1/7 |
| Dragon important (Légendaire) | ✅ refusé sans confirmation, accepté après confirmation |

## Phase 7 — mutations (Studio, 2026-12-10)
Lune : `tests/mutationstats.spec.luau` (production, vitesse de vol et puissance croissantes ; 7 fioles valides).

| Test | Résultat |
|---|---|
| Vitrine des 8 mutations (même espèce Braisillon) | ✅ 8 apparences distinctes : texture d'origine, or massif, verre de diamant, arc-en-ciel animé, néon radioactif pulsé, champ d'énergie galactique, verre spectral ondulant, or pâle + anneaux orbitaux · `3_*.jpg` |
| Défaut trouvé puis corrigé | les teintes multipliées assombrissaient la texture (Or/Diamant illisibles) → la mutation remplace la texture par sa matière ; les anneaux Astral étaient des disques pleins (`5_*.jpg`) → anneaux en segments |
| Fiole sur un dragon (remote réelle) | ✅ refus : fiole non possédée, dragon inexistant, fiole épuisée, cible invalide (Guard) ; succès : Brindeflamme Normal → **Or**, perchoir mis à jour tout de suite |
| Fiole sur un œuf (interface : choisir la fiole, « Appliquer ») | ✅ « Astral garanti » affiché dans l'inventaire (`4_*.jpg`) ; œuf tiré **Normal** → posé à l'incubateur → éclosion : Galopin des Brises **Astral** (serveur) |
| Exploration | ✅ œuf muté dans un nid du biome 10 : halo + étincelles de la couleur de la mutation, invite « Mythique · Petit · ✦ Or » (`6_*.jpg`) |
| Inventaire | ✅ pastille colorée « ✦ Or x1,5 », puissance avec bonus de mutation |
| Éclosion | ✅ cinématique avec le modèle muté (Astral) |

## Phase 7 — bonus de l'Index (Studio, 2026-12-10)
Lune : `tests/indexbonus.spec.luau` (13 assertions). Studio, commande de test `indexCat` :

| Catégorie complétée | Résultat serveur |
|---|---|
| Peu commun | vitesse +5 % → WalkSpeed du personnage 18 → 18,9 immédiatement ✅ |
| Commun | vente ×1,05 ✅ |
| Épique | force 5 → 5,5 ✅ |
| Primordial | vente ×1,05 → ×1,3125 (+25 % production) ✅ |
| Lézards | récolte +10 % ✅ · Rare : chance +5 % ✅ · Mythique : incubation +10 % ✅ |
| Mutations + Secret | argent cumulé +35 % (5 + 10 + 20) → vente ×1,35 ✅ |
| Écran Index | 16 catégories, progression, bonus, coche verte ; capture `REFERENCES/tests_studio_phase7/2_*.jpg` ✅ |

### VRAI DataStore Roblox — 2026-12-10 (CQ phase 6, dernières corrections)
Environnement : expérience **privée séparée** « EWAD - Test DataStore (prive) » (lieu 106636963352161, univers
10783922406), accès API Studio activé **uniquement** dans cette expérience. Jeu principal (lieu 106866125914148,
univers 10783330512) : aucun réglage ni donnée modifiés. Magasin `EWAD_Profiles_v1`, clé `P_7713293654`.
`info` au démarrage : « DataStore réel=true ». Captures : `REFERENCES/tests_studio_phase6/cq_sauvegarde/4_*`, `5_*`, `6_*`.

| # | Vérification | Méthode | Résultat |
|---|---|---|---|
| 1 | Sauvegarde réelle | profil construit (21 dragons, 8 mutations, 10 lézards, 21 emplacements, 2 œufs **volés dans le biome 1 et rapportés à pied**, 1 dragon retiré), vrai `Player:Kick()` | ✅ relu dans le DataStore : 21 dragons, Chronodrake niv. 4 vol 2, argent 540,8 M, `lock = nil`, 4,9 Ko |
| 2 | Déconnexion / reconnexion | kick puis nouveau Play (nouveau serveur, `studio-<GUID>` différent) | ✅ profil identique (uid, espèces, niveaux, mutations, tailles, emplacements, dragon retiré, `nextUid` 24) |
| 3 | Redémarrage du serveur | arrêt/relance du Play entre chaque étape (4 serveurs successifs) | ✅ |
| 4 | Dragons conservés | snapshot avant/après | ✅ 21/21 |
| 5 | Mutations et améliorations | Normal, Or, Diamant, Arc-en-ciel, Radioactif, Spectral, Astral, Galactique ; Chronodrake niv. 4 vol 2 ; LizardSlots 9 | ✅ identiques |
| 6 | Incubation hors connexion | absence **déclarée** de 2 h (outil Studio `StudioAbsenceSeconds`), il restait 1 h d'incubation aux 2 œufs | ✅ « Œufs prêts : 2 · en incubation : 0 » |
| 7 | Revenus hors connexion | même absence | ✅ « BON RETOUR ! » 2 h 01 min, +1,22 B, 14,3 K orbes produites et vendues (capture 4) |
| 8 | Protection contre les duplications | 2 serveurs sur le même profil (n° 9) ; écriture en échec (n° 10) ; crash (n° 11) | ✅ jamais deux profils chargés en même temps ; aucun argent dupliqué ni perdu en dehors de la session non sauvegardée du crash |
| 9 | Verrouillage entre **deux serveurs réels** | client Roblox dans un **vrai serveur Roblox** de l'expérience de test (JobId `8277e932…`, verrou âge 40 s) + serveur Studio avec le même compte | ✅ Studio **n'a pas chargé** le profil (écran à 0, capture 5) ; client live fermé → le serveur live sauvegarde et libère → Studio charge **16 s après**, argent 1,912 B (gains du serveur live conservés, pas de retour en arrière) |
| 10 | Erreurs de sauvegarde | `failWrites 2` : 2 sauvegardes automatiques en échec | ✅ `false`, `false`, joueur toujours connecté, données gardées en mémoire ; 3e sauvegarde `true` → stocké = mémoire (1 914 070 761) |
| 10b | Échecs à la déconnexion | `failWrites 2` puis kick | ✅ 3e essai réussi : argent stocké à jour, verrou libéré |
| 11 | Fermeture inattendue du serveur | sauvegarde (1 930 370 714), +900 M non sauvegardés, `crash` (serveur gelé, joueurs expulsés sans sauvegarde), arrêt du Play | ✅ verrou du serveur mort resté posé ; nouveau serveur : attente, profil récupéré **183 s après le crash** (verrou mort à 180 s), argent = dernière sauvegarde + 3 min hors ligne (1,957 B), les 900 M non sauvegardés perdus (pas dupliqués) (capture 6) |

Défauts trouvés et corrigés pendant ce test :
- En Studio `game.JobId` est vide : deux serveurs Studio auraient eu le même identifiant de verrou → `SERVER_ID` unique.
- Verrou mort après 600 s : reprise trop lente après un crash → 180 s.
- Le chargement expulsait tout de suite si un verrou récent existait → attente (jusqu'à 200 s).
- L'éditeur Studio ne peut pas écrire dans le DataStore (« Access forbidden ») → l'absence déclarée passe par un
  attribut `ServerStorage.StudioAbsenceSeconds` lu par le serveur au chargement (Studio uniquement, appliqué une fois).

Limites : l'absence de 2 h est déclarée (pas 2 h réelles) ; le « crash » est simulé (serveur gelé + arrêt du Play),
pas une panne d'infrastructure Roblox ; un seul compte testé. Problème restant : pendant l'attente du verrou
(jusqu'à ~3 min après un crash), le joueur voit un HUD vide sans message « chargement de ta progression… ».

## Corrections phase 7 — 2026-12-11 (place privée, version 51)
| Vérification | Résultat |
|---|---|
| Menu ouvert avec E pendant « BON RETOUR ! » | ✅ reproduit (menu caché dessous), corrigé, revu en jeu : le menu Roll s'affiche seul |
| Icône Monture en jeu | ✅ visible ; icônes Fusion et cadenas importées, ❌ pas encore regardées dans leur panneau |
| 60 lézards allégés installés | ✅ 60/60, mêmes os (écart max 0,0014 stud), tailles et textures ; médiane 4 400 triangles |
| Marche avant/après, 5 espèces | ✅ pas de déchirure visible (`blender/lezards_v7/captures/avant_apres_marche.jpg`) |
| Base réelle | ✅ 10 lézards animés, transport d'orbe visible (`base_allegee.jpg`) |
| Gain d'images par seconde | ❌ non mesuré (PC sans mémoire libre : 0,45 Go) |
| `rbxassetid://203785492` | origine non trouvée parmi les objets visibles du client |

## Corrections phase 7, 2e série — 2026-12-11 (place privée)
`tools/check.sh` : 699 assertions, 0 suite en échec, « TOUT EST VERT ».

| Vérification en jeu | Résultat |
|---|---|
| Œuf volé au biome 7, fuite sur Cryodrake (selle Royale) jusqu'au village | ✅ jamais plus d'1 gardien en chasse du biome 4 au village (relevé 10 fois/s), celui du biome 7, à travers les autres biomes |
| Entrée du village | ✅ 0 gardien en chasse, œuf toujours en main |
| Dépôt dans la base 2 (voisin) | ✅ refusé |
| Dépôt dans un incubateur libre de sa base | ✅ accepté, incubation lancée |
| Capture à dos de grande monture, sans bouger (biome 1) | ✅ attrapé 1,4 s après le vol, chute de la monture |
| Début de la fuite (biomes 7 à 5) | non relevé (l'outil de mesure a coupé) |
| Deux joueurs poursuivis en même temps | ❌ non testé (un seul compte) |
| Station de fusion présente dans les 4 bases, touche E | ✅ |
| Fusion complète à la souris : 2 Cryodrake Spectral → Astral | ✅ aperçu, statistiques, double confirmation, caméra rendue |
| 5 selles sur 5 corps différents (Behemoth, Wyverne, Serpentin, Plume, Quadrupède) | ✅ montées, animées, sauts ; vitesse 22–26 |
| Performances 4 bases pleines | voir OPTIMIZATION.md |
| Téléphone, tablette, console, manette réels | ❌ non testés |

## Démonstrations filmées de la phase 7 — 2026-12-11 (place privée)
Cinq vidéos (30 i/s, images réelles 9 à 30 i/s selon les plans, Studio en arrière-plan) : mutations, fusion, poursuite,
compagnons, quatre bases.

| Vérification | Résultat |
|---|---|
| 8 mutations, un gros plan chacune | ✅ matière et accessoire lisibles, statistiques affichées |
| Fusion à la souris : 2 Cryodrake Galactique → Spectral | ✅ aperçu, double confirmation, cinématique complète, personnage et compagnons masqués |
| Aperçus : cadre vide 1 s après « Chargement… » | ❌ trouvé en filmant → corrigé (`Apercu.TEMPS_DESSIN`), refilmé : plus aucun cadre vide |
| Poursuite à pied, biome 7 → village (2 prises) | ✅ 1 gardien au maximum, distance 60–154 studs, 0 au village, œuf gardé |
| Dépôt dans un incubateur de sa base | ✅ accepté (incubateurs 3 puis 2) |
| Œuf visible dans l'incubateur | ❌ absent (trouvé en filmant) → corrigé, ✅ 3 œufs visibles, réapparaissent à la reconnexion |
| Éclosion de 2 œufs prêts | ✅ cinématique, les deux œufs quittent leur cloche |
| Incubateurs vidés au départ du joueur | écrit, non testé à plusieurs |
| 3 compagnons actifs | ✅ Force +9,5 %, Vitesse +8,5 %, Chance +9,5 % ; suivent le joueur |
| 4 bases remplies | ✅ 21 dragons et 10 lézards par base (bases 2 à 4 remplies par la commande de test) |

Conditions de tournage : vitesse du joueur réglée (18 à 26 studs/s) pour garder le gardien à l'image ; 2e prise : script
de marche bloqué sur la clôture, joueur replacé dans sa base avec le même œuf avant le dépôt (la 1re prise est sans coupure).

## CQ phase 7, dernières corrections — 2026-12-11 (place privée, Studio en arrière-plan)
| Vérification | Résultat |
|---|---|
| 3 voleurs (PNJ) dans le biome 3 | ✅ 3 gardiens, chacun suit son voleur |
| Trajet à pied base → biome 12 → base → incubateur, sans téléportation, vitesse 22,8 constante | ✅ 327 s |
| Pics de vitesse mesurés (25 à 42 studs/s) pendant ce trajet | rattrapages après blocage du PC ; `WalkSpeed` inchangé |
| Accès aux 4 bases par l'ouverture élargie | ✅ |
| Arche et bannières écartées selon le Rebirth | écrit, non testé en jeu |
| Retour depuis le biome 12 AVEC l'œuf, gardien en poursuite | ❌ non prouvé : 3 essais (œuf non pris ; œuf perdu ; Studio planté) |
| Départ pendant un transport, pendant une fusion ; achats simultanés ; double dépense (`tests/transactions.spec`) | ✅ simulés avec un faux serveur |
| Retour pendant la sauvegarde du départ | ✅ simulé ; le même test échoue avec l'ancien `DataService` |
| Déconnexion réelle dans Studio, vrais joueurs | non testé |
| Maquettes phase 8 : images manquantes et textes qui débordent | ✅ contrôle automatique (`tools/maquettes/rendre.mjs`) + relecture visuelle |

Studio 16:01 : arrêt par manque de mémoire après 5 h (16,5 Go virtuels). Place sauvegardée avant (version 65).

## Outils marketing (2026-12-11)
- `monter.py` : montage technique de 6,2 s à partir de 4 captures → 1080 × 1920, 30 images/s, mention visible, crête −1,5 dB,
  −15,1 LUFS (essai sans voix ni musique ; cible −14). À remesurer avec une vraie voix.
- `tournage.luau` : types vérifiés (luau-lsp) ; **jamais exécuté dans Studio**.

## Voix, mixage et tutoriel (2026-12-11)
- Voix dirigée par réplique : 100 % des mots reconnus par transcription automatique en FR et en EN, seule ; sous la musique, 100 % en EN,
  « Attends » entendu « Athens » en FR. Naturel et accent : à juger par l'utilisateur.
- Deux essais montés (11,4 s et 12,1 s) : 1080 × 1920, −14,0 LUFS, crête −1,5 dB, mention visible. Anciennes captures, pas des publicités.
- `tutorial.spec` : parcours complet, œuf repris par le gardien, rattrapage, pause, passer, sauvegarde anormale. Hors du jeu seulement.

## Maquettes « Grand Ciel » et secours vocal (2026-12-11)
- 66 images rendues sans fenêtre : aucune image manquante ; débordements restants voulus (pastilles, œufs rognés) ; contrôle visuel des écrans.
  Aucun test en jeu : ce sont des maquettes. Lisibilité sur un vrai téléphone : à juger par l'utilisateur.
- `voix.py` : VoxCPM2 répond (1 réplique neutre) ; panne simulée : la bascule vers Qwen part ; Qwen refuse la synthèse, secours non prouvé.

## Phase 8 en jeu — 2026-12-11 (place privée version 85, sauvegardes d'essai séparées)
- Tutoriel complet : ancien ordre 13 min 33 s, nouvel ordre 6 min 28 s ; Plus tard, Reprendre, Passer vérifiés ; œuf Rare prêt en 28 s.
- 17 interfaces et leurs boutons, 93/93 dragons, 60/60 lézards, éclosions, fusions, notifications, réglages persistants.
- Anciennes fonctions : récolte, vente, vol, gardien, abri, incubation, monture (22,7 → 30,6), Roll, Rebirth, Retour.
- Téléphone et tablette (format forcé) : aucun texte sous 11 px. Manette : non émulable dans Studio, NON testée.
- 60 images/s en base et dans la Prairie, 57 avec le menu Dragons ouvert. Console : aucune erreur du jeu.
- `tools/check.sh` : TOUT EST VERT, 18 710 assertions. Détail : RAPPORT_PHASE8.md.

## Dernières corrections de la phase 8 — 2026-12-11 (place privée version 89)
- Tutoriel complet sur sauvegarde vierge `phase8e`, SANS commande de test (œuf réellement couvé 28 s) : 16 étapes,
  « Tutoriel terminé ». Chronomètre brut 1 263 s, dont 3 gels de Studio de 5 min causés par mes outils (texte coupé au
  milieu d'un caractère accentué) : **≈ 6 min 03 s réelles** ; l'étape « 200 pièces » a été franchie d'office (argent
  gagné pendant un gel), ≈ 15 s de plus pour un vrai joueur.
- Flèches : Améliorer (dessous, titre lisible), Index (côté, argent visible), bord d'écran (hors colonnes du HUD) : vus en jeu.
- Roll sans lézard : plus de socle vide (vu). Fioles : fiche d'effet + dialogue ajusté au texte (vus).
- Dragons : recherche « brin » laissait la fiche sur Bourdrake (défaut reproduit) ; corrigé, « zen » → fiche Zénith, saisie conservée.
- Portraits : teinte de la mutation réellement portée (Diamant, Or vus) ; éclosion : flash adouci (vu).
- `tools/check.sh` : TOUT EST VERT.

## Maquettes de la phase 9 — 2026-12-12
- Rendus Blender en arrière-plan (`-b`), aperçus 960 × 540 puis définitifs 1600 × 900 (56 échantillons) : 55 images sans erreur.
- Défauts trouvés sur les aperçus et corrigés : arcs électriques du biome 7 devant la caméra, dalles du chemin trop denses,
  marais et terres corrompues trop sombres, brume grise du village, cascades en colonnes, lézards sans texture (nœud créé),
  chronomètre caché derrière son panneau, caméra de la transition 11→12 dans un rocher, cadrages des bases et de la carte.
- Admin Panel : capture par Edge sans fenêtre (`rendre_admin.mjs`), contrôle automatique des images manquantes et des
  débordements (barre latérale et graphique du tableau de bord corrigés), aucune erreur JavaScript.
- Non testé : rien n'est intégré au jeu (aucun test en jeu possible pour des maquettes).

## Phase 9, lot 3 en jeu — 2026-12-12 (place privée version 96, clé ESSAI_admin1)
- Lune : 20 051+ assertions (GuardianPose : modes, bornes, démonstration, lissage ; BiomeLight : continuité, valeurs).
- Import : proportions du corps identiques à Blender au millième (gardiens 1, 6, 7) ; 12 modèles, ailes et charnières.
- En jeu : gardien 1 affiché à la place de l'ancien modèle (28 × 20 studs, posé au sol) ; `spawn.gardien` biome 6
  (cycle) et biome 12 (poursuite) via le vrai canal Admin avec confirmation ; mesures : ailes −0,26 à 0,56 rad,
  déplacement 38 studs, cycle des 8 animations.
- Exposition mesurée : biome 11 = 0,45 ; frontière 3-4 = 0,175 ; village = 0.
- Non testé : rendu visuel 3D (Studio réduit), poursuite réelle par un gardien exclusif avec capture, plusieurs voleurs.

## CQ gardiens V3 — gardiens V5 sculptés (Studio, place de test privée 106636963352161, profil admin1, 2026-12-12)
| Test | Résultat |
|---|---|
| `tools/check.sh` | ✅ TOUT EST VERT (22 298 assertions ; nouveaux tests `guardianpose` terrestres/regard/respiration, `guardianchase.pickSingle`) |
| 12 modèles V5 importés, V4 archivés dans `ServerStorage.ArchivesGardiens.V4` | ✅ 11 à 25 pièces animables par gardien, aucune pièce > 18 000 triangles |
| Construction client des 12 gardiens, sans erreur | ✅ (les gardiens à plus de 300 studs de la caméra restent masqués, comme prévu) |
| Sons originaux (rugissement, respiration en boucle au sommeil, battement, claquement, pas) | ✅ présents sur les modèles ; audio en modération Roblox au moment du test |
| 1 voleur, biome 2 | ✅ poursuite, œuf sécurisé au village, gardien revenu au repos |
| 3 voleurs, biome 3 (dont 1 ralenti à 7 studs/s) | ✅ un seul gardien : il suit le premier jusqu'au village, passe au voleur ralenti et le capture ; œuf rendu au nid en 10 s |
| 4 voleurs + déconnexion du voleur poursuivi, biome 4 | ✅ nid vide puis rempli 10 s après, cible changée, nouvelle capture ; les 3 nids redeviennent pleins |
| 2 voleurs, biome 5 | ✅ |
| Œufs dupliqués ou perdus (bilan `Invoke("oeufs", biome)` après chaque cas) | ✅ jamais de « !DOUBLE » ni « !DUPLIQUE » |
| Performances, 4 bases pleines (84 dragons, 40 lézards), PC de développement | ⚠️ client 29,3 FPS médian, image 34,1 ms (p95 48,4 ms, max 68 ms), 17 images > 50 ms sur 569, 475 Mo. Serveur 29,4 Hz : en Studio solo, client et serveur tournent dans le même processus, la mesure serveur n'est donc pas indépendante. Explorateurs et compagnons pas encore intégrés. |
| Performances, plateau avec gardiens animés et effets | ⚠️ 33,1 FPS médian, image 30,2 ms (p95 41,9 ms, un pic à 210 ms au chargement d'un modèle) |
| Gardiens V5.1 réinstallés (place version 109), V5.0 et V4 archivés (12 + 12) | ✅ |
| 48 captures Studio V5.1 (trois quarts, face, profil, avec avatar) | ✅ plaques rectangulaires disparues ; restent quelques plaques sombres sur le dos de G6 et G8 |
| 3 voleurs, biome 1, V5.1 (vidéo) | ✅ un seul gardien, cible VoleurTest1 puis abandon ; 3 œufs livrés ; jamais « !DOUBLE » ni « !DUPLIQUE » |
| Vraie capture, biome 1, voleur ralenti à 8 studs/s (vidéo) | ✅ capture à 7 s, « Rattrapé ! L'œuf retourne au nid », nid vide puis plein ; capture visible, sans arbre devant |
| Essais de taille ×1 ; ×1,15 ; ×1,30 (G1 dans son biome) | ❌ ESSAI INVALIDE (corrigé le 2026-12-12, nuit) : le modèle était gardé en cache, les 3 captures montraient la même taille. L'agrandissement est en réalité uniforme (`ScaleTo`). Voir « Taille V5.2 » ci-dessous |
| Textures V5.1 au premier chargement | ⚠️ « Asset content representation is being generated » pendant le traitement Roblox, puis affichées |
| Téléphone réel | ❌ NON TESTÉ (aucune mesure sur téléphone : rien n'est estimé à sa place) |

## Gardiens V5.2, taille, optimisation, équilibrage (validation provisoire V5.1, 2026-12-12 nuit, place privée, profil admin1)
| Test | Résultat |
|---|---|
| `tools/check.sh` | ✅ TOUT EST VERT |
| G6 et G8 V5.2 (écailles en rangées, enfoncées, plus claires) : export, téléversement (modèles approuvés), installation, V5.1 archivés (`ArchivesGardiens.V5.1`) | ✅ installés en Studio ; ⚠️ Studio a été fermé avant l'enregistrement de la place : à réinstaller (`tools/studio/install_gardiens5.luau`) |
| Taille : reconstruction des gardiens à chaque changement de l'attribut `EchelleGardiens` | ✅ (cause de l'essai invalide corrigée) |
| Taille, 12 gardiens au repos, collisions avec le décor (GetPartsInPart, pièces collidables au-dessus du sol), 3 tailles | ancienne ×1,3 uniforme : B12 touche falaise + monolithe ; proposition ×1,3 → ×1,9 AVANT correction : queue de G7-G12 dans la falaise ; APRÈS correction : ✅ 0 contact sur 12 ; grande ×1,56 → ×2,28 : 2 pattes arrière dans le nid 2 (B2, B6) |
| Pattes posées (rayon sous chaque patte) | AVANT : 2 à 3 studs au-dessus du sol (la boîte serveur repose sur le nid) ; APRÈS : ✅ −0,9 à +0,8 stud (respiration et posture comprises) |
| Poursuites avec taille ×1,9 (B12) et ×1,6 (B7), voleur ralenti, contacts décor mesurés toutes les 0,3 s | ✅ 0 contact (52 mesures, 16 et 7 en poursuite) ; œufs : aucun « !DOUBLE » / « !DUPLIQUE » |
| Profilage 4 bases pleines (structure, client) | 760 faisceaux actifs (vortex : 128 par vortex dans les anneaux), 170 lumières, ~110 émetteurs (~950 particules/s), 80 000 instances (Studio solo : client + serveur), 579 Mo |
| Après optimisation (vortex par niveaux de détail, `DecorLod`) | ✅ lumières actives 170 → 92, faisceaux 760 → 632 depuis le village (vortex proches complets) |
| FPS après optimisation | ❌ NON MESURÉ : Studio n'était pas affiché (rendu en arrière-plan, 60 FPS plafonné, non comparable aux 29 FPS) ; mesure à refaire fenêtre affichée |
| Téléphone, tablette, console réels | ❌ NON TESTÉS |
| Équilibrage : `tools/equilibrage_complet.py` (12 biomes × 3 nids × 5 œufs × niveaux 0-30, avec/sans monture + explorateurs + entraînement, 4 rythmes, 7 propositions) | SIMULATION (pas un test en jeu) : `REFERENCES/maquettes_phase9/v3_simulations/equilibrage_complet.md/.png` |

## 2026-12-13 — CQ V10 final
- tools/check.sh : TOUT EST VERT après le correctif Monde9 et la poursuite du simulateur.
- 63 vues extraites des vidéos Studio (jour et nuit). Gardiens après correctif : NON VÉRIFIÉ (Studio réduit).
- Gardiens après correctif : VÉRIFIÉ à l'image (9/9 visibles). Bandeau du gardien : vérifié dans la traversée. 6 vols chronométrés (CSV).
- Tutoriel, 5 profils neufs (A à E) dans Roblox : 3 défauts corrigés puis retestés (pause, œuf perdu, saut 8 → 10). Tests Lune ajoutés (sansOeuf, œuf exposé).
- Animations filmées (base, poursuite, monture + compagnon) : aucun bond de position à l'écran.
- Charge 4 bases (83 dragons, 40 lézards, 12 gardiens) : 60 FPS médians Faible/Moyen/Élevé ; Ultra 50 entre les bases ; serveur 59,5 Hz. Un seul vrai client.
- Audio : 9 ambiances, 9 bruitages, réglages indépendants et sauvegardés : vérifiés techniquement (non écoutés).
- HUD cycle imposé : « Jour imposé » vérifié ; cycle normal rétabli dans la place (v157).
- F4, 11 profils × 100 graines : biome 12 à 10 h pour presque tous ; le profil sans amélioration vole au biome 12 → défaut d'équilibrage du gardien hors biome (calculé, NON vérifié dans Roblox). Aucune valeur modifiée.

## 2026-12-18 — Séance V256 : dragon de départ v2 et partie vierge (place privée 106636963352161)
Deux profils vierges (`ProfilVierge`), aucune ressource injectée. Planches : `CAPTURES/seance_v256_2026-12-18/`.
| Test | Résultat |
|---|---|
| Dragon v2 au perchoir (modèle, textures, échelle) | OK (gros plans d1 à d5) |
| Animations v2 (Repos joué, Accueil à la caresse) | OK, pistes vérifiées dans l'Animator |
| Caresse (invite F) | OK |
| Monture par le bouton HUD, production à 0/min pendant la balade, retour au perchoir | OK |
| Décollage, vol, virages, élan | OK (46 i/s pendant l'enregistrement) |
| Bouton « Monter ! » du conseil | OK (revérifié aux coordonnées exactes du bouton : état « Montée ») |
| Orbes du bassin Collecte | OK |
| Vol d'œuf, poursuite (« Il te talonne ! »), boutons de voyage verrouillés | OK |
| Retour à la base, pose de l'œuf, éclosion (30 s), révélation et carte | OK (Ventelot, Commun) |
| Format téléphone (`FormatEssai = Phone`) | OK, mais la bulle de conseil masque le bouton Rebirth |
| Performances | 40 à 46 i/s avec ffmpeg actif ; mémoire client 486 Mo (Studio total 1 062 Mo) |
| Plugins Arc / Brushtool | NON INSTALLÉS : `studio.plugin:apis` toujours refusé |

## 2026-12-18 — Vérification des trois corrections (place privée, profil vierge, version 271)
| Correction | Résultat |
|---|---|
| Dragon entre caméra et joueur : translucide | OK (0,75) ; dragon simplement devant le joueur : opaque (0) |
| Bulle de conseil au téléphone | OK : bulle x 172..694, y 127..584 ; colonne jusqu'à x = 142 ; barre du bas dès y = 614 (capture `bulle_telephone_corrigee.jpg`) |
| Œuf de la révélation | OK : famille « Nature » envoyée et œuf `Assets.Oeufs.Nature` affiché, comme au nid de la Prairie |

## 2026-12-18 — Finalisation, livraison 1 (place privée, profils vierges, Studio réduit : scène 3D non visible)
| Essai | Résultat |
|---|---|
| Cinématique longue (stade 1) | OK : caméra scriptée et HUD masqué de 0,4 à 8,6 s, tout rendu à 10,5 s |
| Version courte (stade déjà vu) | OK (environ 3 s) |
| « Passer » (Échap après 1,2 s) | OK : fin à 2,3 s, caméra et HUD rendus |
| Titre et sous-titre | vus à l'image (capture) ; centrage corrigé ensuite, non recapturé |
| Pupitres : collisions | 7/7 sans contact avec le décor (contrôle pièce par pièce, base 1) ; bases 2-4 : sol seulement |
| Pupitres : plaques | textes justes (niveau, prix, « manque » quand l'argent ne suffit pas) |
| Pupitres : achat | OK : maintien de E devant « Dragons producteurs » → niveau 0 → 1, 150 pièces débitées, plaque à jour |
| Images des pupitres et de la cinématique en 3D | FAITES avec accord (Studio au premier plan, puis réduit) : `CAPTURES/finalisation_2026-12-18/planche_pupitres.jpg`, `planche_renaissance.jpg` (vidéo locale 16 s) ; titre rouge peu lisible sur le décor → contour noir ajouté (place v278) |

## 2026-12-18 — Contrôle qualité V1 (place privée, Studio affiché avec accord, version 288)
| Test | Résultat |
|---|---|
| Duel IA : HUD masqué, marque « IA », retour du HUD | OK (image) |
| Écran Arène et classement au format téléphone | OK (image) |
| Duel classé à 2 joueurs (serveur local + 2 clients) | OK : appariement, choix, dégâts des deux côtés |
| Déconnexion d'un joueur en plein duel | OK : victoire de l'autre, +16 points, +37 médailles, titre débloqué |
| Classement global (univers privé) | OK : « 1. [joueur] Bronze · 984 » |
| Éclosions, Renaissance, Colisée à l'image | OK (planches) |
| Performances, Studio affiché | 59 images/s ; 2 clients : 0,6-0,8 Go libres sur 8 Go |
| Reconnexion après coupure (20 s) | non prévue en V1 (défaite immédiate) |
| Vrais appareils, 4 joueurs | NON testé (propriétaire) |

## 2026-12-18 — Icônes V4
| Test | Résultat |
|---|---|
| Transparence des 31 PNG (4 coins alpha = 0) | OK |
| Marges : symbole entre 76 % et 98 % du carré | OK |
| Lisibilité 32 / 48 / 64 / 128 px, fonds sombre et clair | OK ; Arène la plus chargée à 32 px mais reconnaissable |
| Argent V3 validée inchangée (fichier identique) | OK |
| HUD PC en jeu : icône Arène affichée dans sa case, sans chevauchement | OK (capture, décor non rendu : fenêtre Studio en arrière-plan) |
| check.sh (types, tests, build) | TOUT EST VERT |

## Vérification finale en arrière-plan (2026-12-18, Studio jamais affiché)
- Scripts place privée = dépôt : 178/178 identiques après correction de `Data/Dragons` (Brindeflamme `saddleCompatible`).
- Ressources : 223/223 trouvées sur Roblox (192 images, 31 sons) via MarketplaceService ; le préchargement en Studio non affiché échoue pour toutes, y compris celles déjà vues à l'écran : il n'est pas probant.
- Sauvegardes : tests verts ; verrou de session, BindToClose, crochet de test limité à Studio, commandes de test limitées à la place privée ; univers séparés vérifiés.
- Non fait (exige Studio affiché) : captures du HUD PC et téléphone avec icônes V4.

## Validation finale V1 en jeu (2026-12-18, Studio affiché avec accord, place privée v294)
- Partie complète, profil neuf sans injection (voir CAPTURES/validation_v1_finale_2026-12-18/LIRE_MOI.md) : OK.
- Brindeflamme : monté (statut « Montée ») et en vol (12,8 m, 30,5 m/s, EnVol) ; écran Montures avec harnais d'apprenti : OK.
- `Guard.func` (PreviewRebirth, GetCatalogOdds) : écrans Rebirth et Roll alimentés en jeu ; check.sh vert.
- Interfaces PC : Lézards, Roll, Rebirth, Index, Arène, Forge, Dragons, Montures, Incubateurs, Réglages : s'ouvrent, aucun chevauchement vu.
- Téléphone SIMULÉ (FormatEssai) : HUD et Forge lisibles. Vrais téléphones : NON testés.
- Performances (PC du propriétaire, 1 joueur) : 60 images/s, pire image 30 ms, 545 Mo, 78 551 instances, ping 1 ms.
- Sons : 35 chargés, ambiance en lecture, aucun son en échec (non écoutés). Animations : 4 pistes actives + cinématique d'éclosion vue.
- Réserves : la caresse n'a pas été enregistrée par le serveur lors de l'essai (appui trop loin, puis dragon endormi la nuit) ;
  le tutoriel continue sans elle. Alertes MoveWatch dues à la navigation accélérée de l'outil d'essai (journal seulement).
  Erreur de chargement `rbxassetid://203785492` : absente du projet et de la place (avatar ou Roblox).

## Caresse du dragon de départ (2026-12-18, Studio, profils neufs)
- Reproduit : caresse comptée par le serveur (`dragon_caresse`) quand elle est faite à moins de 12 studs du dragon posé,
  MAIS fenêtre très courte : le dragon repart 8 s après l'accueil, puis l'invite n'existe que lorsqu'il est posé
  (~33 s sur 60) et jamais la nuit (il dort) ; le conseil se retire seul au bout de 60 s.
- Correction (V296) : attente après l'accueil 8 -> 14 s ; pas de conseil « caresse » la nuit (test Lune ajouté).
- Vérifié en jeu, profil neuf : conseil affiché, invite vue après 4,4 s de marche (48 studs), caresse comptée avant le
  départ du dragon, le tutoriel passe à l'étape suivante. Cas « nuit » : vérifié par le test Lune seulement.

## Corrections après l'essai de la V296 (2026-12-18, Studio, place privée, Studio réduit)
- Lune : 113 777 assertions, 0 échec (nouveaux cas : vitesse automatique dans `speedbonus.spec`).
- Bases : les 4 bases construites puis réduites (échelle 0,80, boîte ~91 × 91), centres (±129, -95 / 5).
- Panneaux : 7 construits devant l'entrée de la base 1, aucun contact avec le décor ni entre eux ; achat envoyé comme le
  bouton : « NIV. 0 · +0 % ➜ +10 % · 300 » devient « NIV. 1 · +10 % ➜ +20 % · 495 ».
- Force : 5 répétitions en 6 s sans aucun clic dans le cercle ; 0 après la sortie (séance close).
- Vitesse : palier 1 gagné après 30 s dans le cercle (marche 18 → 18,25) ; arrêt à la sortie.
- NON VÉRIFIÉ À L'ÉCRAN (Studio réduit, vue 3D non rendue) : apparence des bases et des panneaux, clic sur le bouton
  ACHETER, invite E, animations d'entraînement. Captures et vidéo à faire avec Studio affiché.

### Vérification à l'écran (2026-12-18, Studio affiché avec accord, place privée enregistrée en V301, rien publié)
- Base compacte vue du ciel : conforme (CAPTURES/2026-12-18_corrections/1_base_compacte.jpg).
- Panneaux : icônes chargées après quelques secondes ; agrandis (5,4 × 6,8 studs, valeurs plus grosses, chevron « > »
  car la police n'affiche pas ➜) ; 7 panneaux, aucun contact.
- VRAI clic souris sur ACHETER (Chance de Roll) : NIV. 0 -> NIV. 1, « +8 % > +16 % » ; panneau trop cher en rouge.
- VRAIE touche E maintenue devant « Valeur des orbes » : achat fait (1,52 K -> 1,22 K). L'invite n'apparaît que si le
  panneau est à l'écran (caméra derrière le joueur).
- Vidéo réelle 30 s (video_corrections_studio_720p.mp4) : base, achats, Force AUTO 1/10 -> 7/10 sans clic, vitesse automatique.

## Piste draconique (2026-12-18, Studio, profil vierge, place privée enregistrée V302, rien publié)
- Lune : test `pistedraconique` (courbe, migration, vitesse, paliers d'œuf) ; suite complète verte.
- En jeu : 4 pistes sans collision ; entrée → œuf + interface ; course auto (rayon 4,0) ; niveaux 1 → 5 en direct,
  vitesse 18,0 → 18,5 ; œuf pierre → mousse au niveau 5 ; Quitter → œuf et interface retirés, niveau gardé ; reprise.
- Captures et vidéo (16 s) : `CAPTURES/2026-12-18_piste_draconique/`. Non revu à l'écran : correctif du fondu de l'annonce.

## V318 (2026-12-19, Lune, hors Studio)
- `trajectoirevol` : cycle par le vortex pour les 8 habitats × 3 variantes : phase Collecte, collecte hors des remparts
  (z > mur + 3) dans la queue, dépôt au collecteur, aucune téléportation (< 1,5 stud par 0,02 s), rempart du fond
  franchi au-dessus de 9 studs, retour à l'habitat, points de collecte variés.
- `pistedraconique` : niveau 10 → +5 stud/s. `progression`, `debutant` : verts sans achat de vitesse.
- `check.sh` : TOUT EST VERT.
- En jeu (Studio, place privée, profil débutant neuf) : cycle habitat → vortex → collecteur → habitat filmé ;
  récolte manuelle 0 → 3 orbes, vente 3 → 0 (+20) ; BuyUpgrade « Speed » refusé ; 6 cases sur les panneaux ;
  client 60 i/s, serveur 60 Hz.

## V319 (2026-12-19, Lune)
- `vortex` : orbes internes ≥ 6 au stade 0, jamais de recul et toujours un gain à chaque Renaissance, bornées (≤ 34).
- `progression`, `debutant`, `pistedraconique` : verts ; `tools/sim_sans_vitesse` : médiane biome 8, biome 12 en 36,9 h.
- `check.sh` : TOUT EST VERT.
- En jeu (place privée, 2026-12-19) : tornade lisible de jour et de nuit au stade 0 après réglage, panneaux sertis
  construits et bien intégrés (captures `CAPTURES/v319/`). Non vu : stades élevés à l'image, essai à deux joueurs.
