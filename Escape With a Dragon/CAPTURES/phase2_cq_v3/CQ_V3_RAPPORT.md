# CQ V3 — Finalisation des interfaces Royaume draconique : rapport (2026-12-15)

Consigne : `CQ_V3_INSTRUCTIONS.md`. Place privée 106636963352161 enregistrée en **version 213**. Rien de publié,
rien acheté, sauvegarde personnelle (clé `P_<UserId>`) jamais touchée. **Studio n'a pas été mis au premier plan** :
toutes les mesures ci-dessous sont prises Studio en arrière-plan ; elles sont donc indicatives (voir §7).

## 1. Graphisme
| Demande | Fait | Preuve |
|---|---|---|
| Rubans coupés, morceaux de dragon aux extrémités | Cause : Roblox réduit toute image > 1 024 px ; nos rubans faisaient 1 240 px, les tranches tombaient hors de la texture. 14 rubans réexportés en 930 × 144, nouvelles tranches. Têtes entières, plus de morceaux. | `studio/cq3_forge_ruban_centre_icones.jpg`, `cq3_antre_fiche_notification.jpg` |
| Titres centrés | Centrés quand la fenêtre n'a qu'un onglet (Forge, Antre) ; à gauche quand des onglets occupent le centre. | idem |
| Petites statistiques lisibles | Cartes : taille minimale relevée sur PC (0,9), valeur à 92 % de la taille ; fiche de l'Antre sur 2 lignes (« Mutation · Taille » / « Élément · Famille »). | `cq3_antre_fiche_notification.jpg` |
| Vitesse joueur ≠ vitesse lézards | 2 nouvelles icônes originales : botte ailée (joueur) et lézard en course (lézards). | `cq3_forge_ruban_centre_icones.jpg` |
| Notifications au thème | Parchemin, liseré doré, pastille ronde colorée, picto blanc. | `cq3_antre_fiche_notification.jpg`, `cq3_debutant_arrivee_bulle.jpg` |
| Bulle d'assistance médiévale | Parchemin discret en bas à gauche, facultative (réglage existant), non bloquante (aucun clic capturé). | `cq3_debutant_arrivee_bulle.jpg` |

## 2. Inventaire (Antre) et grandes collections
Profil d'essai (clé `ESSAI_phase2integ_<UserId>`), DataStore réel de la place privée, nouvelle commande de test
`remplirDragons` (profil d'essai seulement, 5 000 au plus). **Aucune limite de 200.**

| Dragons | Sauvegarde | Écriture | Ouverture de l'Antre | Défilement | Mémoire interface |
|---|---|---|---|---|---|
| 201 | 25,7 Ko | — | 373 ms | 22 i/s | 42,6 Mo |
| 500 | 59,1 Ko | 776 ms | 441 ms | 22-24 i/s | — |
| 1 000 | 114,9 Ko | 814 ms | 444 ms | ~30 i/s | — |
| 2 000 | 227,4 Ko (5,6 % du plafond de 4 Mo) | 869 ms | 477 ms → 340 ms (nouvelle grille) | 21-25 i/s | 91 Mo → 43 Mo |

- Reconnexion avec 2 000 dragons : profil chargé en ≤ 0,89 s. Création des 2 000 : 52 ms.
- **Cause de l'image à 84 ms** : ce n'est pas le chargement des images (file ContentProvider vide). Chaque carte compte
  62 instances ; construire et détruire 6 cartes par image ≈ 365 instances. Correctif : 3 cartes au plus par image, une
  seule passe par image, liste des cartes visibles en cache, destructions étalées. Illustrations inchangées.
  Résultat à 2 000 : pire image 112-143 ms (bruit de mesure très fort en arrière-plan : 340 / 670 / 1 031 ms pour un
  même code), ≤ 370 instances par image, aucune case vide 0,5 s après un défilement.
- Testé à 2 000 dragons : rotation 3D réelle (caméra +21° en 0,8 s), respiration (recul 3,3 %), recherche
  (« Astral » → 250, « zzzz » → 0 avec message, effacée → 2 000), filtres (Posés 2, Mutations 1 749, Montables 1 313,
  Favoris 0 → 1), favori + cadenas, retrait manuel (2/2 → 1/2, production 296 M → 5,78 M/min, puis reposé),
  Montures et Compagnons ouverts. Équipement automatique et grille : conservés.
- Montures : image de secours ajoutée sous l'aperçu 3D.
- Captures : `cq3_antre_2000_favori.jpg`, `cq3_antre_2000_retrait_manuel.jpg`, `cq3_compagnons_2000.jpg`,
  `cq3_montures_image_secours.jpg`.

## 3. Forge
À l'achat (×1 ou après confirmation) : 12 étincelles d'enclume, ancienne valeur qui monte et s'efface, nouvelle
valeur qui grossit puis revient (couleur « plus »), plaque qui pulse, contour doré, « +n niveau(x) ». Durée 0,35 à
0,7 s, aucun élément cliquable (jamais bloquant), désactivé par « Réduire les animations ». Son d'enclume existant.
Vérifié par sonde (Valeur des orbes 0 → 1 → 2 : 12 étincelles, « +10 % » → nouvelle valeur, « +1 niveau », tout
détruit ensuite). **Non vu en mouvement** : les captures sont trop lentes ; vidéo au premier plan nécessaire.

## 4. Sons
Les 6 WAV : `sons/ui_*.wav` (originaux synthétisés). **Non fait** : vidéo avec le vrai son du jeu, contrôle du volume
relatif, de la saturation et des répétitions à l'écoute. Il faut Studio au premier plan (un son chargé n'est pas un son
validé).

## 5. Économie
- **F4 reste active** (`GameConfig.Economie.Active = "F4"`).
- Sélecteur réversible : `GameConfig.Economie` + `Shared/Logic/EconomieVariante.luau` (logique pure) +
  `Shared/EconomieActive.luau`. « C » n'est appliquée **que** sur la place privée listée ; le jeu principal, un fichier
  local ou une valeur inconnue donnent F4 (test Lune `economievariante`, 30 assertions).
- **Source unique** : le simulateur (`tools/analyse_cq_eco.luau`, configuration `P2_C_V123_rb_reduit`) lit
  maintenant ses paramètres dans `GameConfig.Economie.Variantes.C`.
- **Ce que C change réellement dans le jeu aujourd'hui** : seulement le prix de la Force au-delà du niveau 12
  (×1,3 par niveau au lieu de ×1,55). Serveur (`UpgradeService`) et écran (`Donnees`) utilisent la même fonction.
  Vérifié dans Studio en basculant temporairement sur C : Force niv 36 affichée **26,0 M** (F4 : 1,78 B), achat réel
  débité ~11,55 M net de la production du moment, niveau 36 → 37 ; puis F4 rétablie (somme de contrôle identique au
  dépôt).
- **N'existent PAS encore dans les services** (simulés seulement) : porte de biome pour la Renaissance, étoiles de
  maîtrise, bonus de collection, bonus de Renaissance réduits, achats rapides. Activer C ne les apporte donc pas : le
  simulateur et le jeu ne correspondent que sur le prix de la Force. Le tableau `Implante` le dit explicitement.
- Aucun prix définitif.

### Profil débutant sans injection (clé neuve `ESSAI_debutantV3_<UserId>`, F4)
- Départ : 0 pièce, 1 dragon (Brindeflamme) non posé, 1 lézard, 2 emplacements, sac 0/15.
- Bulle « Bienvenue ! Suis la flèche jusqu'à ta base » + flèche ; une fois dans la base, l'objectif « Complète les
  dragons communs de l'Index » apparaît. Conseils suivants dans l'ordre : poser le dragon → première orbe → zone sauvage.
- Dragon posé (par l'appel réseau du bouton, pas par un clic) : **+13 pièces à 30 s, +33 à 60 s, +73 à 120 s**
  (≈ 40/min). Le simulateur F4 prévoit 39,1/min à 1 min : correspondance.
- Simulateur F4 (20 graines, médiane) : 537 pièces à 5 min, 1 944 à 10 min, 26 280 à 30 min, 1re Renaissance vers
  1 h, 3 Renaissances à 2 h, 12 biomes atteints vers 10 h ; début rapide puis plus exigeant, sans blocage
  artificiel relevé dans ces 20 parties. C : voir §5 bis.
- Non fait : parcourir le début en jouant réellement (vol d'œuf, Roll à 250 pièces) ; demande Studio au premier plan.

### 5 bis. Simulateur : F4 contre C (profil « base », 20 graines, médianes ; `economie/*_resume.csv`)
| Temps | Gagné F4 | Gagné C | Renaissances F4 / C | Biome F4 / C | Plus longue stagnation F4 / C |
|---|---|---|---|---|---|
| 5 min | 537 | 344 | 0 / 0 | 4 / 4 | 54 s / 104 s |
| 30 min | 26 280 | 23 520 | 0 / 0 | 4 / 4 | 100 s / 162 s |
| 1 h | 202 500 | 163 300 | 1 / 1 | 5 / 6 | 122 s / 410 s |
| 2 h | 1,66 M | 2,23 M | 3 / 3 | 8 / 8 | 3,6 min / 15 min |
| 5 h | 77,7 M | 123 M | 5 / 6 | 10 / 12 | 17 min / 43 min |
| 10 h | 6,17 B | 6,56 B | 10 / 8 | 12 / 12 | 40 min / 70 min |
| 25 h | 864 B | 695 B | 23 / 13 | 12 / 12 | 50 min / 2,5 h |

Lecture : C est un peu plus lente dans les 30 premières minutes, atteint les 12 biomes plus tôt (≈ 5 h contre ≈ 10 h)
et freine ensuite les Renaissances (porte de biome, maîtrise) avec des stagnations plus longues après 10 h. Ces
chiffres valent pour le **simulateur** ; dans le jeu, C ne change aujourd'hui que le prix de la Force.

## 6. Captures (Studio, arrière-plan, fenêtre 1 736 × 801)
`studio/` : cq3_forge_ruban_centre_icones, cq3_forge_apres_achat, cq3_antre_fiche_notification, cq3_antre_2000_favori,
cq3_antre_2000_retrait_manuel, cq3_compagnons_2000, cq3_montures_avant_cadre_vide, cq3_montures_image_secours,
cq3_debutant_arrivee_bulle, cq3_debutant_dans_la_base.
**Le monde 3D n'apparaît pas** sur ces captures (fond noir), et les ViewportFrame (aperçus 3D des dragons) non plus :
c'est une limite de la capture en arrière-plan, pas du jeu.

## 7. Non fait faute de premier plan (demande d'autorisation en cours)
HUD avec le monde visible (base, biomes, transport d'œuf, poursuite, jour/nuit, monture), vraies résolutions de
l'émulateur Studio, images par seconde et mémoire fiables, vidéos avec son, rendu 3D et animations de la Forge vus en
mouvement. Aucun appareil physique n'a été testé ; tout ce qui concerne téléphone et tablette est de l'émulation.

## 8. Comparaison aux maquettes V2
- Conformes : rubans (têtes et titre), parchemins (notifications, bulle), icônes de vitesse distinctes, cartes de
  rareté, plaques de la Forge.
- Écarts : Montures et Compagnons encore à l'ancien thème (prévu : après validation) ; image de secours des montures
  cadrée trop serrée (tête seulement) ; animations non comparées (pas de vidéo).

## 9. Anomalies restantes
1. Changer de filtre depuis « Tous » à 2 000 dragons : une image de 781 ms (destruction de la grande grille), puis
   367 et 289 ms.
2. Cadrage de l'image de secours des montures trop serré.
3. Affectation d'un compagnon non retestée à 2 000 dragons.
4. Avertissement 203785492 toujours présent (probablement un module externe, pas notre code).
5. StudioTestHook dans Studio différait du dépôt avant ce lot (base différente) : commande insérée par remplacement
   ciblé ; à resynchroniser entièrement lors du prochain lot.
6. Mesures d'images par seconde peu fiables (arrière-plan).
