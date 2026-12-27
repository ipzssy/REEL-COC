# ASSET_IDS.md — assets Roblox importés (compte créateur, Open Cloud, 2026-12-10)

Tous approuvés par la modération. **Le jeu n'est PAS publié** : ces assets sont seulement dans l'inventaire du
créateur et dans le lieu cloud « Lieu du propriétaire : 12092026_1 » (ReplicatedStorage.Assets, enregistré en version 12).
Reconstruction du dossier Assets : exécuter `tools/studio/install_assets.luau` dans Studio (mode Édition) puis enregistrer.

## Créatures (Model FBX + Decal ColorMap ; néons = 2e FBX fusionné, matériau Neon)
| Modèle Assets | Source Blender | Corps | Néons | Couleur |
|---|---|---|---|---|
| Dragon_Quadrupede (Braisillon) | dragons_v2 | 139282779869407 | 104123251442405 | 71940668094987 |
| Dragon_Wyverne (Orageante) | dragons_v2 | 72952120064073 | 87839305794859 | 128296190067344 |
| Dragon_Serpentin (Astreon) | dragons_v2 | 78541003894938 | 102963324763323 | 84633502476691 |
| Lizard_Gecko (v4, commun) | lezard6 (`lizard_v4.py gecko jade`) | 121934428218889 (rév. 2) | — | 125007141557934 |
| Lizard_Varan (v4, rare) | lezard6 (`varan braise`) | 108296938420831 (rév. 2) | — | 132857516509759 |
| Lizard_Basilic (v4, épique) | lezard6 (`basilic azur`) | 105584929494625 (rév. 2) | — | 117816775685488 |
| Lizard_Collerette (v4, légendaire) | lezard6 (`collerette onyx`) | 133785264555758 (rév. 2) | — | 126698756354180 |
| (remplacés) Lizard_Gecko/Varan/Basilic v3 | lezard4 | 86584328395921 / 105980942203327 / 86813667816497 | — | — |
| (ancien bipède, non utilisé) Lizard_Transporteur | lezard | 98818452439321 | — | 136120453168113 |

Textures lézard « bleed » (CQ V4, fond noir de l'atlas remplacé par dilatation des îlots, `tools/bleed_texture.py`, fichiers `blender/lezard6/bleed/`), assets **Image** : Gecko 102686695447726 · Varan 76381500757837 · Basilic 73736881321660 · Collerette 110389018912234.

Les 8 autres archétypes de lézard utilisent l'une des 4 morphologies (`ModelFactory.LizardFallback`).
Les 9 autres archétypes de dragon restent en primitives tant qu'ils n'ont pas de modèle.

## Œufs de collection (CQ V5, Assets.Oeufs.<Famille> ; `blender/scripts/eggs_v5.py`, textures « bleed » `blender/oeufs/bleed/`)
| Famille | Model | Image couleur | Image relief (normal) |
|---|---|---|---|
| Feu | 77249786333765 | 76217382611838 | 86656188204679 |
| Glace | 110780258860761 | 135362796702969 | 124075500736785 |
| Nature | 87465027220324 | 70757234871902 | 75670217129090 |
| Electricite | 127537241620132 | 124077540893463 | 71373590844807 |
| Cristal | 116472516035819 | 123024258172984 | 127228747324821 |
| Lumiere | 80168744537050 | 125107123808512 | 92740497706029 |
| Tenebres | 72133759393645 | 72278705808956 | 98888199688817 |
| Cosmique | 78812686243913 | 114596539784602 | 108518310131141 |

## Sons de l'entraînement de Force (2026-12-16, `tools/synth_force_sounds.py` -> `blender/force/`, assets Audio, en modération)
- force_repetition.wav : 138017947823073
- force_niveau.wav : 121247814490694

## Sons originaux de l'éclosion (CQ V5, `tools/synth_hatch_sounds.py` -> `blender/sons/`, assets Audio)
| Son | Audio |
|---|---|
| charge | 123037261274957 |
| fissure | 139364148020472 |
| eclat | 97446277468249 |
| revelation | 124694982710558 |

## Décor (Assets.Decor.<Nom> ; FBX + texture cuite `blender/base/fbx/<Nom>_Color.png`)
| Nom | Model | Couleur |
|---|---|---|
| ArbreVert | 114575596106598 | 92343993697125 |
| Buisson | 134008079770592 | 119300848503788 |
| Cerisier | 106071359200336 | 139562440330517 |
| Cloture | 114316130038441 | 88418722075176 |
| Cristaux | 128030030450031 | 97250085109300 |
| Entonnoir | 122569399723188 | 117421690541209 |
| Incubateur | 86760617076776 | 137227210507043 |
| Lanterne | 127439470688377 | 101582502619143 |
| Orbe | 83852333272073 | 120373018772383 |
| PanneauAmeliorations | 122552395798306 | 108557855086646 |
| Perchoir | 113253406736505 | 120364385825388 |
| Rocher | 125375296965459 | 74252916495505 |
| StandVente | 78801025927522 | 98607798577343 |
| StationRoll | 71395242796898 | 99993477946313 |

## Icônes
Les 20 icônes sont importées en assets **Image** le 2026-12-10 (l'ancien Decal icon_coin 83865292074567 ne s'affiche pas dans une ImageLabel : remplacé).

- icon_coin = 114559129043996
- icon_egg = 135915437788111
- icon_mount = 74100474501140 · icon_lock = 126492976964348 · icon_fusion = 112576170449701 (2026-12-11)
- icon_dragon = 101710512380732
- icon_lizard = 94661952406056
- icon_upgrade = 113897498841792
- icon_rebirth = 116251202718291
- icon_index = 121637371679701
- icon_settings = 108339780004513
- icon_stats = 74679083441362
- icon_backpack = 83839828706097
- icon_day = 91024092973450
- icon_night = 82601707048989
- icon_home = 124745244706616
- icon_wild = 107911073371977
- icon_roll = 85733801396616
- icon_orb = 72160663504996
- icon_strength = 71228734697752
- icon_speed = 118438032161799
- icon_friends = 102290997271243
- icon_sparkle = 119429763135178

## Modèles par espèce (phase 7) — source de vérité : `tools/studio/install_dragons.luau`, `install_lezards.luau`
Installés dans la place de test privée (106636963352161) seulement. Pour une autre place : `install_assets.luau`, puis
ces deux scripts, en mode Édition avec Rojo connecté.
- Dragons, 10 lots FBX (92 espèces ; Braisillon garde son modèle v2) : 131138306726890, 80304819813531, 127308799416708, 123734012032817, 85641219835956, 99985840259691, 112339043920988, 86195590022688, 116594728844508, 121480759610617
- Dragons **v4** (2026-12-16, installés, `install_dragons_v4.luau`) : 103758880572944, 135306994224132, 108197172545575, 74099537375271, 113621337186375, 117230825457655, 101538777560687, 80009145046855, 111140988436297, 116678206332260 (la ligne précédente = v3, conservée)
- Dragons, textures couleur / rugosité / métal : 137888840348258, 72710693907567, 123038211335439
- Lézards, 6 lots FBX (10 espèces par lot) : 99281039545221, 107585555512952, 129735200305384, 101236586374900, 103001951220652, 87507873301365 (allégés, 2026-12-11 ; anciens : 115749587844648, 88521740174157, 90154902159664, 136280903606243, 133979690219588, 85503415557389). NE PAS utiliser « Lezards lot N allege » sans « v2 » (squelette absent) ni « Lezards b NN »
- Lézards, 15 textures de 1024 px (4 espèces chacune) : 84687479442359, 88031621514374, 114908828396166, 107761820990134, 85280813715308, 108076735021764, 93245944172733, 116064200759563, 137021830330712, 109932833697098, 107769286441408, 102546077931011, 111065049953966, 128538079326644, 89900325105025

## Points techniques
- L'import Open Cloud fusionne tous les matériaux d'un FBX en UN MeshPart gris : la couleur vient de la texture cuite
  (`CUIRE=1 EXPORT_SEUL=1 blender -b -P scripts/base_kit.py -- base`, métal/transmission neutralisés pour la cuisson).
- Les FBX arrivent ×100 et couchés (créatures) ; `install_assets.luau` remet tête en haut et vers -Z, origine au sol.
- Aucune animation n'est conservée par l'import : mouvement procédural (Visuals) en attendant.

## Animations (assetType Animation, KeyframeSequence exportées par `blender/scripts/export_anims.py`)
Identifiants dans `src/ReplicatedStorage/Shared/Config/Animations.luau` (source de vérité). Fichiers .rbxmx :
`blender/dragons_v2/<dragon>/anims/`, `blender/lezard6/anims_<Lezard>/`.
- Dragon_Quadrupede / Dragon_Wyverne : Repos, Decollage, Vol, Plane, Atterrissage, Rugissement, Presentation
  (Décollage/Atterrissage générés par `add_transitions.py`).
- Dragon_Serpentin : Repos, Nage, Rugissement, Presentation.
- Lizard_* : Repos (respiration, regard, clignement), Marche, Course, Transport, Recolte, Vente.

## Lot 26 (2026-12-27, EN SERVICE dans la place privée version 492) — textures des gardiens et sols des biomes
Images et maillages fabriqués dans Studio, à partir de ceux de la place, par `tools/studio/install_textures_gardiens.luau` et
`tools/studio/install_monde9_lot26.luau` (aucun fichier envoyé). Les modèles des gardiens ne changent pas : seule leur texture
remplace la colonne « Couleur » des tableaux V5.1 et V5.2. Pour réinstaller un gardien de zéro : `install_gardiens5.luau` pose
l'ancienne texture, relancer ensuite `install_textures_gardiens.luau`.
| Gardien | Texture d'origine (gardée dans l'attribut `TextureAvant`) | Texture en service |
|---|---|---|
| 1 Ronce-Pétale | 88767007186936 | 112550550759388 |
| 2 Sylvécorce | 133021291653998 | 104026134249038 |
| 3 Dunacier | 140162534116120 | 136018188474328 |
| 4 Vasombre | 79318296768734 | 118923923503918 |
| 5 Givrecroc | 110559674570469 | 133788484353860 |
| 6 Magmaroc | 77372808711632 | 132914031085320 |
| 7 Fulgurion | 116219376432599 | 97753156594660 |
| 8 Prismaline | 96597014223746 | 119536811006041 |
| 9 Auréon | 104871869846913 | 92060439415258 |
| 10 Nécrospire | 93932982037354 | 121338388557642 |
| 11 Abyssal | 103608759679951 | 75883739864818 |
| 12 Primordrake | 78238819568492 | 115242464437955 |

| Relief | Pièce (`ServerStorage.Monde9Meshes`) | Avant | En service |
|---|---|---|---|
| Biome 3 | U_Terrain3_vc | 140683948812759 | 71549394213438 |
| Biome 4 | U_Terrain4_vc | 140030438420835 | 83619263720213 |
| Biome 5 | U_Terrain5_vc | 126610398068209 | 95842073467033 |
| Biome 6 | U_Terrain6_vc | 97188311307144 | 99151341600793 |
| Biome 7 | U_Terrain7_vc | 91565320407902 | 100712727940455 |
| Biome 8 | U_Terrain8_vc | 102492024734456 | 121860492760349 |
| Biome 9 | U_Terrain9_vc | 111422750406576 | 133948343948448 |
| Biome 10 | U_Terrain4_vc_blanc | relief partagé | 122545929505355 |
| Biome 11 | U_Terrain8_vc_blanc | relief partagé | 88826985456764 |
| Biome 12 | U_Terrain9_vc_blanc | relief partagé | 95127901939220 |

Les reliefs des biomes 1 et 2 ne changent pas.

## Gardiens V5.2 — G6 et G8 seulement (2026-12-12 nuit, écailles refaites ; les autres restent en V5.1)
| Gardien | Model | Couleur |
|---|---|---|
| 6 Magmaroc | 92597218477775 | 77372808711632 |
| 8 Prismaline | 89978837537223 | 96597014223746 |
V5.1 de G6/G8 archivés dans `ServerStorage.ArchivesGardiens.V5.1` et `blender/exports/gardiens5_v51/`.

## Gardiens V5.1 (CQ gardiens V3, corrections — 2026-12-12, EN SERVICE dans la place privée version 109, à valider)
Plaques de coude retirées, plaques biseautées, obsidienne (G6) et roche (G8) affinées, cœurs lumineux réduits (G5, G12).
Installés par `tools/studio/install_gardiens5.luau` (VERSION « V5.1 ») ; les V5.0 sont archivés dans
`ServerStorage.ArchivesGardiens.V5`, les V4 dans `ArchivesGardiens.V4`. Fichiers V5.0 : `blender/exports/gardiens5_v50/`.
| Gardien | Model | Couleur |
|---|---|---|
| 1 Ronce-Pétale | 83774457093485 | 88767007186936 |
| 2 Sylvécorce | 133886222097295 | 133021291653998 |
| 3 Dunacier | 72454546312130 | 140162534116120 |
| 4 Vasombre | 79304316621658 | 79318296768734 |
| 5 Givrecroc | 117699706844303 | 110559674570469 |
| 6 Magmaroc | 103172031828463 | 90264880832768 |
| 7 Fulgurion | 135051970604743 | 116219376432599 |
| 8 Prismaline | 114714420001842 | 72617527622681 |
| 9 Auréon | 114665801552686 | 104871869846913 |
| 10 Nécrospire | 133703494698009 | 93932982037354 |
| 11 Abyssal | 116193507666244 | 103608759679951 |
| 12 Primordrake | 135095395652279 | 78238819568492 |

## Gardiens V5.0 sculptés (CQ gardiens V3 — 2026-12-12, ARCHIVÉS dans ServerStorage.ArchivesGardiens.V5, remplacés par V5.1)
Générateur `blender/scripts/monde9/gardiens5.py`, export `export_gardiens5.py` -> `blender/exports/gardiens5/`,
installation `tools/studio/install_gardiens5.luau` (les V4 sont archivés dans ServerStorage.ArchivesGardiens.V4).
| Gardien | Model | Couleur |
|---|---|---|
| 1 Ronce-Pétale | 136162313827727 | 79088893515791 |
| 2 Sylvécorce | 101592638073036 | 113310645835256 |
| 3 Dunacier | 120928473211459 | 83266960285440 |
| 4 Vasombre | 111555633152782 | 125569625403681 |
| 5 Givrecroc | 113607151138548 | 107903456067649 |
| 6 Magmaroc | 105226689949172 | 83527693333307 |
| 7 Fulgurion | 124481244382747 | 126576115268853 |
| 8 Prismaline | 126335367085496 | 93431450118919 |
| 9 Auréon | 124110756000343 | 135634617094998 |
| 10 Nécrospire | 77241641091296 | 121636704176769 |
| 11 Abyssal | 117539022931558 | 91192619495992 |
| 12 Primordrake | 125300545452722 | 126622347253609 |

## Sons d'interface originaux (CQ intégration V2, `tools/synth_ui_sounds.py` -> `blender/sons/ui_*.wav`, assets Audio)
| Son | Audio |
|---|---|
| clic | 79601588482751 |
| refus | 101641245320220 |
| ouverture | 126995338756548 |
| fermeture | 132465197094536 |
| enclume | 78421853821568 |
| equipe | 121743458310810 |

Les 115 images de l'interface V2 sont listées dans `src/ReplicatedStorage/Shared/Config/InterfaceV2.luau`.

### CQ V3 (2026-12-15) : rubans réexportés en 930 × 144 et 2 icônes de vitesse
Sources : `blender/interface_v2/rubans_930/`, `blender/interface_v2/icones_v3/`. Les anciens identifiants (1 240 × 192)
restent sur Roblox, non utilisés (historique dans git).
| Image | Identifiant |
|---|---|
| ruban | 83976607278222 |
| ruban_ameliorations | 129665701273417 |
| ruban_compagnons | 105250782671956 |
| ruban_dragons | 83567684833852 |
| ruban_fusion | 95934868936351 |
| ruban_incubateurs | 93533290984856 |
| ruban_index | 113850074634835 |
| ruban_lezards | 116490980880636 |
| ruban_montures | 99449420283729 |
| ruban_parametres | 102749241256776 |
| ruban_rebirth | 129696912111942 |
| ruban_roll | 99333097128673 |
| ruban_sac | 96516805085564 |
| ruban_selles | 75887375227049 |
| icone_course (vitesse du joueur) | 85643324396498 |
| icone_lezardRapide (vitesse des lézards) | 84005428263983 |

## Bruitages originaux des gardiens (`tools/synth_guardian_sounds.py` -> `blender/sons/gardien_*.wav`, assets Audio)
| Son | Audio |
|---|---|
| rugissement | 77754742721854 |
| respiration | 70787734735563 |
| battement | 121157025402918 |
| claquement | 133892718764747 |
| pas | 111758387104647 |

## Gardiens V4 exclusifs (phase 9, lot 3 — 2026-12-12, REMPLACÉS par la V5, conservés pour le retour arrière)
Export sans couleurs de sommets (`colors_type="NONE"` : Roblox multipliait la texture par elles, modèles 3 à 5 fois
trop sombres), pièces Tete et Machoire articulées, lueurs par pièce (`Lueur<Piece>_<hex>`). Place privée version 101.

| Biome | Modèle | Texture de couleur |
|---|---|---|
| 1 | 98792655865764 | 79011289147632 |
| 2 | 114133539220348 | 119436121519578 |
| 3 | 120162760325886 | 122752093617564 |
| 4 | 102864780084012 | 127106462888755 |
| 5 | 92128396845930 | 136930000435502 |
| 6 | 129314355188768 | 114495063466336 |
| 7 | 71537261060207 | 71579576536020 |
| 8 | 115783597306014 | 74222990372094 |
| 9 | 92182206617756 | 75090193550965 |
| 10 | 138966488550817 | 120151717721530 |
| 11 | 84024641171034 | 105388148786599 |
| 12 | 75457768125355 | 119035225228776 |

Essais abandonnés (sur le compte, utilisés nulle part) : Gardien2_V3 118587183028168, textures 93003107371337 et
101087480751827.

## Gardiens V2 (ABANDONNÉS : trop sombres, sans tête articulée)
Export : `blender/scripts/monde9/export_gardiens.py` (échelle FBX 0,25 : aucune pièce > 2048 unités à l'import).
Installation : `tools/studio/install_gardiens.luau` → `ReplicatedStorage.Assets.Gardiens.Gardien<n>`.
Une première série (échelle 1) a été téléversée puis abandonnée ; elle n'est utilisée nulle part.

| Biome | Modèle | Texture de couleur |
|---|---|---|
| 1 | 139607495380419 | 103948330539912 |
| 2 | 88128411517179 | 91088664626356 |
| 3 | 139183279108129 | 123400012856719 |
| 4 | 130131304434354 | 111631773934097 |
| 5 | 102484599594010 | 80852813831230 |
| 6 | 72437128710141 | 111575325161810 |
| 7 | 72518203346181 | 74968676321974 |
| 8 | 102452957710342 | 120656041206498 |
| 9 | 130184429365173 | 112213476078885 |
| 10 | 73962469055451 | 96848191781326 |
| 11 | 133108484336904 | 102316002504432 |
| 12 | 99466479007415 | 70945310258463 |

## Gestes des familles (2026-12-16 nuit) — 69 animations
Identifiants dans `src/ReplicatedStorage/Shared/Config/Animations.luau` (jeux `Dragon_Wyverne`, `Dragon_Hydre`,
`Dragon_Serpentin`, `Dragon_Amphiptere`, `Dragon_Raie`, blocs « grande livraison »).

## Lézards v8 (2026-12-16 nuit, `blender/lezards_v8/`, installés par `tools/studio/install_lezards.luau` ; v7 : `install_lezards_v7.luau`)
- Modèles Lot_01 à Lot_06 : 86295572165796, 118007545393019, 77068879509743, 70821218153061, 101797007740911, 91942185597449
- Textures Lezards_01 à 15 : 78556805586070, 112590095198280, 93426269993059, 102777532690908, 127349842482226, 130768404104940, 113407413739562, 74673245010937, 109930397933601, 128510037359503, 96984748327754, 127805698110872, 123023280399322, 86254625018547, 96685664080936
- Animations (24, toutes Approved) : voir `src/ReplicatedStorage/Shared/Config/Animations.luau`, jeux `Lizard_*`.

## Sculptures V315 (2026-12-19, `blender/scripts/sculptures_v315.py` -> `blender/sculptures/`, Assets.Decor.<Nom>)
Installées par `tools/studio/install_sculptures.luau` (pivot au sol, avant = -Z). Couleurs et matériaux réglés en jeu.
| Nom | Model | Parties |
|---|---|---|
| TeteDragon | 83451179238337 | Tete (pierre), Cornes (ivoire), Yeux (néon) |
| Griffe | 125243464502037 | Griffe (talon ivoire), Socle (doigt de pierre) |
