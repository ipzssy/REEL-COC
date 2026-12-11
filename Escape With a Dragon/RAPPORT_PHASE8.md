# Escape With a Dragon : rapport de contrôle qualité de la phase 8

Date : 11 décembre 2026. Statut : **en attente de validation**. Phase 9 non commencée. Rien n'est publié ; le jeu
principal n'a pas été modifié. Tout est dans la place privée de test 106636963352161 (version 85, enregistrée, non publiée).
Ta sauvegarde personnelle n'a pas été touchée : tous les essais ont utilisé des sauvegardes d'essai séparées
(`ESSAI_phase8`, `phase8b`, `phase8c`, `phase8d`). Aucun compte Roblox n'a été créé : la « sauvegarde vierge » est une
sauvegarde d'essai neuve. Aucune dépense.

## 1. Vidéos (`REFERENCES/tests_studio_phase8/videos/`, 720p, sans son)
| Fichier | Contenu |
|---|---|
| 01_eclosion_avant_correction_rarete_vide.mp4 | éclosion AVANT correction (pastille de rareté vide), gardée pour comparaison |
| 02_fusion_mode_passer.mp4 | fusion avec le réglage « passer les cinématiques » |
| 03_fusion_complete_faisceaux.mp4 | fusion complète, carte de résultat avec 14 faisceaux |
| 04_rebirth.mp4 | Rebirth |
| 05_tutoriel_vol_oeuf_et_course.mp4 | tutoriel : vol de l'œuf et course jusqu'au village |
| 06_tutoriel_eclosion_et_pose.mp4 | tutoriel : éclosion, révélation, pose du dragon |
| 07_gardien_rattrape_le_voleur.mp4 | ancienne fonction : le gardien rattrape le voleur, l'œuf retourne au nid |

Studio filmait en arrière-plan : ces vidéos ne mesurent pas la fluidité. Pas de mention « en développement » : ce sont
des vidéos de contrôle, pas des publicités.

## 2. Captures
- 41 captures nommées dans `REFERENCES/tests_studio_phase8/` (tutoriel, téléphone, tablette, défauts avant/après).
- 11 planches contact numérotées (`planches/`) qui résument les 203 captures de la séance.
- Les 203 captures brutes sont dans `brutes/` sur le PC (75 Mo, non envoyées sur GitHub).

## 3. Tutoriel : durée réellement mesurée
| Essai | Durée | Remarque |
|---|---|---|
| Ancien ordre (sauvegarde `phase8b`) | **13 min 33 s** | trop long : « 200 pièces » 2 min 59 s, « 250 pour adopter » ≈ 5 min, œuf jusqu'à 8 min 27 s |
| Nouvel ordre (sauvegarde `phase8c`) | **6 min 28 s** | dont ≈ 70 s de mon test « Plus tard » et ≈ 40 s de diagnostic |

Estimation pour un vrai joueur : **5 à 6 minutes**. Corrections qui ont raccourci le tutoriel (PROVISOIRES, à valider) :
- **Ordre changé** : le vol d'œuf, l'abri, l'incubation et l'éclosion (étapes 7 à 11) passent avant les économies et
  les améliorations. Le 2ᵉ dragon produit +268 pièces/min, donc « 200 pièces » prend 15 s au lieu de 3 min, et le Roll
  tombe sur un lézard abordable au premier essai (≈ 40 s d'attente au lieu de 5 min).
- **Œuf du tutoriel plafonné à 30 s** (`GameConfig.Eggs.TutorialIncubationSeconds`), seulement pour le premier œuf d'un
  joueur qui suit le tutoriel. Vérifié : œuf Rare prêt en 28 s.

Vérifiés en jeu : les 16 étapes de bout en bout (deux fois), « Plus tard » (pause, notification, la progression continue),
« Reprendre » dans Réglages (repart à la bonne étape), « Passer le tutoriel » (confirmation, puis « Tutoriel passé · 0 étape
faite sur 16 »), notification finale « Tutoriel terminé ».

## 4. Fonctionnalités vérifiées
- **17 interfaces** et chaque bouton : HUD, Sac, Dragons, Lézards, Roll, Œufs/Incubateurs, Améliorer (×1/×5/Max), Index
  (4 onglets), Fusion, Montures, Selles, Compagnons, Rebirth, Réglages, Retour, Résultat (éclosion et fusion), Tutoriel.
- **93/93 cartes de dragons et 60/60 cartes de lézards** : toutes ouvertes, portrait, nom, rareté et biome présents.
- **Éclosions et fusions** : grande carte de résultat, faisceaux, bouton « Passer » (corrigé), réglage « passer les cinématiques ».
- **Notifications** : succès, erreurs (« Rattrapé ! L'œuf retourne au nid »), pause du tutoriel, Rebirth.
- **Réglages** : enregistrés et relus après reconnexion ; tutoriel (état, reprendre, passer).
- **Anciennes fonctions** : récolte, vente, vol d'œuf, gardien qui rattrape, abri, incubateurs, monture (vitesse 22,7 → 30,6),
  lézards transporteurs, Roll, améliorations, Rebirth, jour/nuit, écran de Retour, sauvegarde et reprise.
- **Console** : aucune erreur du jeu côté client ni côté serveur (les seules erreurs venaient de mes scripts de test).

## 5. Téléphone, tablette, manette, performances
- **Téléphone** (format forcé dans Studio, 1736 × 801) : HUD, Retour, Dragons, Fusion, Améliorations, Index, Œufs, Lézards.
  Aucun texte sous 11 px (HUD 22 textes, Dragons 125, Index 107). Très lisible.
- **Tablette** : HUD et Lézards, lisibles ; la fenêtre laisse le jeu visible sur les côtés.
- **Manette** : le code gère A, B, X, Y, L1, R1 et la sélection visible des boutons, mais **les outils de Studio ne savent
  pas simuler une manette** (les touches arrivent comme du clavier). **Non testé : à vérifier avec une vraie manette.**
- **Vrais appareils** : non testés. Le format est forcé dans Studio ; il n'y a ni joystick ni bouton de saut tactile.
- **Performances** (PC de 8 Go, Studio au premier plan) : base 60 images/s (pire image 22 ms) ; menu Dragons ouvert
  57 images/s (une image de 53 ms à l'ouverture, le temps de construire 93 cartes) ; Prairie 60 images/s.
  Mémoire totale du client ≈ 880 Mo dans Studio.

## 6. Modifications faites pendant ces tests
- Bouton « Passer » de l'éclosion sans texte (superposition des calques) : corrigé dans `Kit.bouton`.
- Lézard du Roll qui flottait au-dessus du socle : corrigé.
- Ordre du tutoriel et plafond de 30 s pour le premier œuf (voir §3) ; test `tutorial.spec` réécrit.
- Améliorations : l'effet affiché suit ×1/×5/Max. Fusion et Rebirth : flèche vers la droite. Réglages : « étape(s) faite(s) ».
- Format d'essai téléphone/tablette/console dans Studio seulement (`workspace.FormatEssai`, ignoré hors de Studio).
- Contrôles : `tools/check.sh` **TOUT EST VERT** (18 710 assertions, build OK).

## 7. Problèmes restants (mineurs)
- Étape « Ta première amélioration » : la flèche cache une partie du titre de la carte.
- Étape « Vole un œuf » : la flèche de bord d'écran passe sur le bouton Index. Étape « Index » : la flèche couvre l'argent.
- Roll sans lézard tiré : le socle blanc ressemble à une barre vide.
- Fiole : espace vide dans la fenêtre de choix.
- Améliorations sur téléphone : les phrases d'explication sont masquées pour gagner de la place.
- Non revus en jeu : la fiche Dragons après une recherche suivie d'une libération ; le texte « Rebirth n° ».
- Manette, vrais téléphones et tablettes, plusieurs joueurs réels : non testés.

## 8. À vérifier par toi dans Roblox Studio
1. Ouvrir la place privée, lancer Play sur une sauvegarde d'essai (attribut `ProfilVierge` dans ServerStorage).
2. Faire le tutoriel entier et juger le nouvel ordre et la durée.
3. Essayer une vraie manette si tu en as une, et l'émulateur d'appareils de Studio (téléphone, tablette).
4. Regarder la carte de résultat d'une fusion et d'une éclosion.

## 9. Différences avec les maquettes
- **Ordre du tutoriel changé** (vol d'œuf avant les économies) : PROVISOIRE, à valider.
- Téléphone : 4 colonnes et texte d'au moins 1,15 rem ; phrases des améliorations masquées.
- Orbes du sac affichés à leur valeur moyenne ; colonne droite du HUD sous la liste des joueurs sur PC.
- Jour/nuit sur une seule ligne ; bulle du tutoriel repliable (se replie après 8 s) ; objectif et statistiques déplacés sur tablette.
- Pas d'assombrissement autour des cibles dans le monde ; « Ta base » en petite plaque.
- « Cours jusqu'au village ! » au lieu de « Le gardien te poursuit ! ».
- Certaines icônes coupées ; la barre du bas dépasse sous les grandes fenêtres.

## 10. Décisions
- Lézardeau gratuit au démarrage : **validé provisoirement** par toi.
- Ordre du tutoriel et plafond de 30 s : PROVISOIRES, en attente de ta validation.
