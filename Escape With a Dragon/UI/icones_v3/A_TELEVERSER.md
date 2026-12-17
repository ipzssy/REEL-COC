# Icônes V3 : fichiers à téléverser sur Roblox (préparé le 2026-12-17, V253)

Rien n'est encore téléversé. Après chaque téléversement, coller l'identifiant `rbxassetid://<nombre>` dans
`src/ReplicatedStorage/Shared/Config/IconesV3.luau` (table `Ids`, ou `Cadres` pour les cases) et dans la colonne « id »
ci-dessous. Une clé laissée vide garde l'icône actuelle : on peut téléverser par lots, sans image vide en jeu.

## Quelle taille téléverser : la version 256 px suffit

| Endroit | Taille affichée (écran 1920 × 1080) | Écran 2560 × 1440 | Téléphone 1688 × 780 |
|---|---|---|---|
| Icône dans une case du HUD (72 % de la case) | 101 px | 135 px | 79 px |
| Pièce de la plaque d'argent (3,1 rem) | 60 px | 79 px | 66 px |
| Icône des boutons Accueil / Sauvage | 40 px | 54 px | 40 px |
| Icônes des menus et des pastilles (1,3 à 4 rem) | 25 à 77 px | 33 à 102 px | 28 à 85 px |

- La plus grande icône du HUD occupe environ 100 px en 1080p et 135 px en 1440p : une image de 256 px reste nette (on la
  réduit toujours, on ne l'agrandit jamais) jusqu'à un écran 4K (≈ 200 px).
- La version 512 px coûterait 4 fois plus de mémoire de texture (≈ 1 Mo décompressé par icône contre ≈ 256 Ko), soit
  ≈ 23 Mo contre ≈ 6 Mo pour les 23 icônes : trop sur les téléphones modestes, pour aucun gain visible.
- Les icônes V3 remplissent déjà leur carré (85 à 96 %) : aucun recadrage (`rect`) n'est nécessaire, contrairement aux
  icônes d'origine d'`Icons.luau`.
- Les versions 512 px restent la source d'archive (et pour les vidéos marketing, si besoin).

## Les 23 icônes (obligatoires) — dossier `UI/icones_v3/export/`

| Clé | Fichier à téléverser | Poids | id |
|---|---|---|---|
| backpack | `UI/icones_v3/export/icon_backpack_256.png` | 56 Ko | rbxassetid://109547333673806 |
| coin | `UI/icones_v3/export/icon_coin_256.png` | 70 Ko | rbxassetid://121505713863647 |
| day | `UI/icones_v3/export/icon_day_256.png` | 83 Ko | rbxassetid://92667916803972 |
| dragon | `UI/icones_v3/export/icon_dragon_256.png` | 58 Ko | rbxassetid://98694492034461 |
| egg | `UI/icones_v3/export/icon_egg_256.png` | 80 Ko | rbxassetid://89834952165620 |
| friends | `UI/icones_v3/export/icon_friends_256.png` | 45 Ko | rbxassetid://80909956471831 |
| fusion | `UI/icones_v3/export/icon_fusion_256.png` | 67 Ko | rbxassetid://114076252738820 |
| home | `UI/icones_v3/export/icon_home_256.png` | 47 Ko | rbxassetid://114457118787913 |
| index | `UI/icones_v3/export/icon_index_256.png` | 44 Ko | rbxassetid://86521527178239 |
| lizard | `UI/icones_v3/export/icon_lizard_256.png` | 54 Ko | rbxassetid://83229949860913 |
| lock | `UI/icones_v3/export/icon_lock_256.png` | 33 Ko | rbxassetid://104583898978608 |
| mount | `UI/icones_v3/export/icon_mount_256.png` | 42 Ko | rbxassetid://99811576923230 |
| night | `UI/icones_v3/export/icon_night_256.png` | 61 Ko | rbxassetid://112227382730769 |
| orb | `UI/icones_v3/export/icon_orb_256.png` | 70 Ko | rbxassetid://101465678858398 |
| rebirth | `UI/icones_v3/export/icon_rebirth_256.png` | 89 Ko | rbxassetid://127171453770076 |
| roll | `UI/icones_v3/export/icon_roll_256.png` | 41 Ko | rbxassetid://117953576590815 |
| settings | `UI/icones_v3/export/icon_settings_256.png` | 66 Ko | rbxassetid://102362898865068 |
| sparkle | `UI/icones_v3/export/icon_sparkle_256.png` | 84 Ko | rbxassetid://111253027749405 |
| speed | `UI/icones_v3/export/icon_speed_256.png` | 90 Ko | rbxassetid://94063058492997 |
| stats | `UI/icones_v3/export/icon_stats_256.png` | 36 Ko | rbxassetid://78313017279685 |
| strength | `UI/icones_v3/export/icon_strength_256.png` | 70 Ko | rbxassetid://72635719948728 |
| upgrade | `UI/icones_v3/export/icon_upgrade_256.png` | 52 Ko | rbxassetid://72731277104417 |
| wild | `UI/icones_v3/export/icon_wild_256.png` | 53 Ko | rbxassetid://79545033732548 |

Total ≈ 1,4 Mo de fichiers.

## Les 6 cases du HUD (facultatives) — dossier `UI/cadres_v3/export/`

Sans elles, les cases sont dessinées par code dans les mêmes couleurs (`Royaume.caseV3`). Image carrée étirée en entier
(pas de 9 tranches) : téléverser la version d'origine 176 px (la case s'affiche entre 48 et 140 px).

| Clé (`IconesV3.Cadres`) | Fichier à téléverser | Boutons | id |
|---|---|---|---|
| case_bleu | `UI/cadres_v3/export/case_bleu.png` | Index | |
| case_vert | `UI/cadres_v3/export/case_vert.png` | Monture, Lézards | |
| case_rouge | `UI/cadres_v3/export/case_rouge.png` | Dragons | |
| case_orange | `UI/cadres_v3/export/case_orange.png` | Réglages, Sac | |
| case_violet | `UI/cadres_v3/export/case_violet.png` | Rebirth, Améliorer | |
| case_or | `UI/cadres_v3/export/case_or.png` | Œufs | |

## Renseigner les ids

1. Téléverser les fichiers (Asset Manager de Studio ou Open Cloud), en type Image (Decal → id d'image).
2. Dans `IconesV3.luau` : `coin = "rbxassetid://123…",` (le module refuse tout ce qui n'a pas la forme
   `rbxassetid://<chiffres>` et garde alors l'icône actuelle).
3. Interrupteur `IconesV3.Actif` (PROVISOIRE) : `false` rend l'interface exactement comme avant (icônes V2/V1, écussons V2).
4. Vérifier en jeu (PC et téléphone) : chaque icône porte l'attribut `Serie` (« V3 », « V2 » ou « V1 ») qui montre quelle
   image est réellement affichée.

## V253 (2026-12-17, soir) : 8 nouveaux fichiers À TÉLÉVERSER

### Les deux icônes de vitesse (terminent la série : 25 icônes V3)
Même fabrique et même kit que les 23 autres (`UI/icones_v3/source/_fabrique.py`, contour #1a0b04, relief, halo cyan
et traînées de vent de la famille « speed »). Lisibilité vérifiée à 24, 32, 48, 64 et 128 px (`export/_lisibilite.png`) :
la botte et le lézard en course restent reconnaissables à 24 px (silhouette), détails dès 32 px. Utilisées par l'écran
Améliorations (la forge) ; tant que l'id est vide, l'icône actuelle reste affichée.

| Clé (`IconesV3.Ids`) | Fichier à téléverser | Sujet | id |
|---|---|---|---|
| speedPlayer | `UI/icones_v3/export/icon_speedPlayer_256.png` | botte de cuir ailée (Vitesse du joueur) | |
| speedLizard | `UI/icones_v3/export/icon_speedLizard_256.png` | lézard vert lancé en pleine course (Vitesse des lézards) | |

### Les 6 cases ALLÉGÉES du HUD (remplacent les cases lourdes)
Plus d'anneau de fer ni de griffes : contour fin, liseré d'or mince, émail plus large, ombre douce
(`UI/cadres_v3/source/_fabrique.py`, bloc « Cases du HUD ALLÉGÉES »). Tant que les ids sont vides, `Royaume.caseV3`
dessine déjà ce cadre allégé par code : aucune urgence, le rendu est le même. Les anciennes cases (`case_<émail>.png`,
ids ci-dessous) ne sont plus lues ; elles restent dans le dépôt et dans `IconesV3.Cadres` pour revenir en arrière.

| Clé (`IconesV3.Cadres`) | Fichier à téléverser (176 px) | Boutons | id |
|---|---|---|---|
| case_bleu_v2 | `UI/cadres_v3/export/case_bleu_v2.png` | Index | |
| case_vert_v2 | `UI/cadres_v3/export/case_vert_v2.png` | Monture, Lézards | |
| case_rouge_v2 | `UI/cadres_v3/export/case_rouge_v2.png` | Dragons | |
| case_orange_v2 | `UI/cadres_v3/export/case_orange_v2.png` | Réglages, Sac | |
| case_violet_v2 | `UI/cadres_v3/export/case_violet_v2.png` | Rebirth, Améliorer | |
| case_or_v2 | `UI/cadres_v3/export/case_or_v2.png` | Œufs | |

Accueil et Sauvage n'ont pas besoin d'image : ils sont dessinés par code dans le même cadre léger (`Royaume.navV3`).

## Téléversement réalisé (V253, 2026-12-17, après-midi) — cases lourdes, plus utilisées depuis le soir

Les 23 icônes (256 px) et les 6 cases `UI/cadres_v3/export/case_<émail>.png` ont été téléversées depuis la place
privée de test (outil `upload_image` de Studio, aucune dépense). Ids renseignés dans `Shared/Config/IconesV3.luau`,
dans le dépôt ET dans Studio (place enregistrée, version 261). Contrôle en jeu : les 28 icônes du HUD portent
l'attribut `Serie = "V3"` (aucune V2 ni V1 restante).

| Case | id |
|---|---|
| case_bleu | rbxassetid://94200689459645 |
| case_vert | rbxassetid://108484868856527 |
| case_rouge | rbxassetid://74170408418212 |
| case_orange | rbxassetid://124236170422350 |
| case_violet | rbxassetid://114665946425893 |
| case_or | rbxassetid://132375087325756 |
