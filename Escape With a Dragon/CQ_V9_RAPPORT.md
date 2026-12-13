# Rapport du contrôle qualité V9 (2026-12-13)

Place privée 106636963352161, version 135. Jeu principal non touché. Aucune dépense, rien de publié.
Séance Studio au premier plan : 13 h 44 → 14 h 10 (autorisation du CQ V9, ~40 min). Profils de test uniquement :
`ESSAI_admin1` (vues, charge, vidéos) puis `ESSAI_debutant_cq9` (tutoriel). Sauvegarde personnelle jamais touchée.
Preuves : `CAPTURES/cq_v9/` (vidéos, captures, `seance_studio/` = 43 captures brutes de la séance).

Statuts : **T** terminé · **F** fonctionne (vérifié en jeu) · **Te** testé (mesures) · **C** à corriger · **NV** non vérifiable.

## 1. Vues réelles des biomes 4-9
| Élément | Statut | Constat |
|---|---|---|
| Vues aériennes, joueur, gardien B4-B9 (jour) | Te | captures `seance_studio/` |
| Vues de nuit B4-B7 | Te | B8-B9 de nuit non capturées (temps) |
| Entrées des biomes | Te | dans les vidéos de traversée (hauteur de joueur) |
| Les 3 nids de chaque biome en gros plan | NV | seulement B4 photographié ; les autres visibles dans la traversée |
| Comparaison avec la maquette | Te | voir défauts ci-dessous |

## 2. Défauts trouvés et corrections
| Biome | Défaut constaté | Correction | Statut |
|---|---|---|---|
| Marais | eau invisible (sous le relief : eau 0,3, relief 1,9-2,3) | eau relevée à 2,58 (Monde9 `LIFT`) | F (mesuré), à revoir à l'image |
| Marais | planches de la passerelle vues comme des contours | probablement normales inversées du maillage | **C** (Blender, réexport) |
| Glace | aurore en « code-barres » vue des biomes 4 et 6 | fondu complet hors du biome 5, voile 0,80-0,88 | F (mesuré : 1,00 en B4/B6, 0,88 en B5) |
| Glace | grands cristaux de glace en néon sans facettes | — | **C** (étendre le verre coloré) |
| Volcan | rivière de lave cachée sous le relief | relevée de 2 studs | F (mesuré), à revoir à l'image |
| Volcan | fissures rouges trop vives | transparence 0,45 | F (mesuré) |
| Volcan | dalles sombres flottantes au-dessus du chemin | — | **C** (non identifiées) |
| Électrique | gros blocs jaunes (pylônes prototypes « Cristal ») | archivés (48 blocs « Cristal » des biomes 4-9, collisions décoratives retirées avec eux) | F |
| Cristal | blocs blancs | verre coloré : facettes, nuances, volume | F (vu à l'image) ; pierres au sol NV |
| Céleste | colonnes qui traversaient le gardien et un nid | colonnes à moins de 16 studs non posées | F (mesuré : 0 restante) |
| Céleste | faisceau jaune du palais surexposé | transparence 0,65 | F (mesuré), à revoir à l'image |
| Céleste | dessus des îles vert trop vif ; palais peu visible | — | **C** (couleurs de sommets, Blender) |
| Fin du biome 9 | ancienne porte prototype « 10 – Terres corrompues » visible | aucune (biomes 10-12 interdits) | **C** (à décider : masquer ?) |

## 3. Transitions 1 → 9
Vidéos `video_traversee_biomes1-5.mp4` et `5-9.mp4` (caméra à hauteur de joueur, 56 s) : chaque arche et chaque
panneau sont lisibles, brume et couleurs changent progressivement. Distances inchangées. Statut : Te.

## 4. Ambiances sonores
9 boucles de 36 s synthétisées de zéro (`tools/sons_biomes.py`, aucune source externe : droits = les nôtres).
Téléversées, **modération « Approved » pour les 9** (vérifié). Fondu de 60 studs aux frontières, volumes
« Ambiance » et « Effets » réglables séparément (Réglages → Son). Statut : écrit et synchronisé ; **je ne les ai
pas écoutées** (je n'entends pas le son) : **NV à l'oreille**, à écouter par vous.

## 5. Performances (PC de test, plafond 60 FPS ; Studio au premier plan, interface masquée)
- 9 biomes × 4 profils : 60/60 FPS partout sauf Ultra B6 55/57, B7 57/58, B8 58/59 (p99 ≤ 23 ms).
  Triangles 152 k (B9) à 362 k (B1) en Élevé ; mémoire client 1,05-1,42 Go. Tableau complet : TESTS.md.
- Sans niveaux de détail : toujours 60 FPS, mais triangles ×1,1 à ×2,7 (B1 969 k), appels de rendu jusqu'à 1 178.
- **Test de charge** (4 bases pleines : 84 dragons, 40 lézards, vortex) : place 60,0 FPS (p99 19,9 ms, 337 k
  triangles, 94 lumières, 54 émetteurs), base 1 60,0 (400 k triangles), entrée biome 1 60,0. Serveur 58,8 Hz
  (pire image 23 ms), 9 443 instances.
- Pas de disparition brutale vue dans les vidéos de traversée (niveaux de détail actifs).
- **Non mesuré** : temps de chargement des biomes, appareil réel faible (téléphone), serveur à 4 vrais joueurs.

## 6. Tutoriel avec un vrai profil débutant (`ESSAI_debutant_cq9`, 0 pièce au départ, aucune commande admin)
Les 16 étapes ont été franchies dans l'ordre par les vraies actions du jeu (déplacements, touche E, boutons) :
1 base → 2 dragon posé → 3 première orbe (11 s) → 4 lézard livre (15 s) → 5 récolte → 6 vente → 7 Prairie →
8 vol d'œuf → 9 évasion (gardien distancé) → 10 incubation → 11 éclosion → 12 200 pièces → 13 amélioration des
lézards → 14 Roll → 15 adoption → 16 Index → « Tutoriel terminé ». Statut : F.
- Bulle : dépliée à chaque nouvelle étape (boutons « Plus tard » / « Passer »), repliée ensuite (captures 06/07). F.
- Flèches au sol : visibles du village à la base. F.
- **Reprise après déconnexion** : sauvegarde puis expulsion à l'étape 11 ; au retour, étape 11 conservée et l'œuf
  avait continué de couver (« Prêt dans 0:01 »). F.
- **Défaut trouvé (C)** : étape 15, le Roll a donné un lézard Rare à 4 410 pièces alors que le débutant en avait
  ~360. La bulle conseille « vends quelques orbes », ce qui ne suffit pas. Relancer (gratuit) a débloqué la situation
  (Commun à 250). Correction proposée : garantir un Commun au premier Roll du tutoriel, ou adapter le conseil.
- Point à vérifier : une flèche jaune reste au sol près du collecteur après la fin du tutoriel (capture
  format_telephone_emule) — décor ou flèche oubliée, non tranché.
- Formats : téléphone, tablette, console **émulés** dans Studio (`FormatEssai`), captures prises. **Aucun appareil
  réel testé** (NV). Fermeture de l'Index au clic : fonctionne (un premier essai de l'outil a cliqué à côté).

## 7. Gardiens
Deux poursuites filmées : Marais sans capture (voleur de test qui s'échappe), Électrique avec capture (rattrapé
en 6,1 s, l'œuf retourne au nid). Difficulté inchangée. **Non fait** : les 8 animations filmées une à une, les
tailles/pieds/ailes/queues en gros plan pour chaque gardien, les sons des gardiens (NV).

## 8. Décisions F4 (F4 conservée) — détail chiffré : ECONOMIE_F4_ANALYSE.md, section CQ V9
Test « biome 8 » : jugé sur la médiane des 8 graines (méthode validée) → médiane 8, extrêmes 7 et 10 : **passe**,
avec un second contrôle (la pire graine doit atteindre le biome 7). Le seuil 8 n'a pas été abaissé.

## 9. Vidéos (CAPTURES/cq_v9, compressées en 1280 px ; originaux dans le dossier temporaire de Studio)
traversée 1→5 et 5→9 (hauteur de joueur), poursuite Marais, poursuite avec capture Électrique, jour → nuit dans la
Glace, 4 profils graphiques dans le Cristal (étiquette du profil à l'écran). **Non filmé** : présentation dédiée
des biomes 4-9, tutoriel en vidéo (captures seulement), 8 animations de gardien.

## 10. Sécurité
Studio mis au premier plan seulement pendant la séance autorisée, puis plus manipulé ; aucune autre application,
aucun navigateur, ni votre souris ni votre clavier (entrées envoyées à la partie de test par l'outil Studio).
GitHub et Studio synchronisés (12 scripts : empreintes identiques). Anciennes versions conservées (archives
`ServerStorage.ArchivesDecor`, vidéos originales, historique Git).

## 11. Tests restants
Écoute des 9 ambiances ; nids en gros plan B5-B9 ; nuit B8-B9 ; 8 animations des gardiens ; vérification à
l'image des corrections (eau, lave, palais, aurore) ; appareil réel téléphone/tablette/console ; temps de
chargement ; serveur à 4 vrais joueurs ; corrections Blender (passerelle, îles, glace) ; décision sur le Roll du
tutoriel et la porte prototype du biome 10.
