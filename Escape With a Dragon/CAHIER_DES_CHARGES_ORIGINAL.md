# CAHIER_DES_CHARGES_ORIGINAL.md — Escape With a Dragon

**État au 2026-12-10 : le texte intégral du prompt maître (brief du 2026-12-09, 37 sections) n'est PAS disponible.**
Il a été transmis dans une session cloud. Recherches faites sans résultat : le dépôt, toutes les branches Git (GitHub
compris), le dossier « claude roblox », les conversations Claude Code de ce PC.

Ce fichier conserve donc, **mot pour mot et sans réécriture**, tous les textes d'origine qui existent encore :
1. la synthèse écrite dans la session cloud à partir du brief (premier commit `f708563`) ;
2. `REFERENCES/maquettes/LIRE_AVANT.txt` ;
3. les contrôles qualité de l'utilisateur (annexe), qui complètent ou modifient le brief.

Puis il donne, pour chacune des 37 sections, ce qui en est connu et d'où cela vient, et la comparaison avec
`GAME_DESIGN.md` et `DECISIONS.md`. **Rien n'est inventé** : ce qui est supposé est marqué HYPOTHÈSE.

> **Texte intégral du prompt maître : à coller ici tel quel dès que l'utilisateur le retransmet.**
> La comparaison ci-dessous sera alors refaite ligne à ligne.

---

## 1. Texte d'origine n° 1 — synthèse du brief (session cloud, 2026-12-09), copie exacte

````markdown
# GAME_DESIGN.md — Cahier des charges

Source : brief utilisateur du 2026-12-09 (37 sections). Ce document en est la synthèse opérationnelle ;
toute décision complémentaire est dans DECISIONS.md.

## Boucle principale
1. Les dragons producteurs volent perchoir → vortex → entonnoir : 1 orbe par voyage.
2. Les orbes descendent dans la collecte. Le joueur les ramasse (sac 15) ou les lézards les transportent.
3. Vente → argent → améliorations, emplacements, lézards (Roll gratuit), Rebirth.
4. De jour, exploration des biomes : voler un œuf, fuir les gardiens jusqu'au village, incuber, éclore.
5. Rebirth : reset argent + emplacements, multiplicateur permanent, évolution visuelle de la base.

## Contenu
| Élément | Quantité | Fichier |
|---|---|---|
| Dragons | 93 (15/12/12/10/10/8/6/6/5/4/3/2) | DRAGON_DATABASE.json |
| Lézards | 60 | LIZARD_DATABASE.json |
| Biomes | 12 | WORLD_DESIGN.md |
| Œufs | 12 de biome + 3 d'événement (Or, Diamant, Arc-en-ciel) | EGG_DATABASE.json |
| Tailles | 5 (Petit → Gros, indépendantes de la rareté) | EGG_DATABASE.json |
| Mutations | 8 | MUTATIONS.json |

## Systèmes (section du brief → document)
Bases §7 → BASE_DESIGN.md · Production §8-10 → ECONOMY.md · Roll §11 · Incubation §15 · Poursuites §16 ·
Montures §17 · Améliorations §18 · Rebirth §19 · Hors ligne §20 · Index §21 · Classements §22 · Amis §23 ·
Cadeaux §24 · Passe §25 · Boutique §26 → MONETIZATION.md · Interfaces §27-29 → UI_DESIGN.md ·
Tutoriel §30 · Modélisation §32 → BLENDER_ASSETS.md · Animations §33 → ANIMATIONS.md ·
Optimisation §34 → OPTIMIZATION.md · Architecture §35 → ARCHITECTURE.md.

## Contraintes
- Serveur autoritaire, aucun achat requis pour le tutoriel ou le gameplay principal.
- Achats aléatoires payants : vérifier PolicyService (`ArePaidRandomItemsRestricted`) et afficher les probabilités.
- PC, mobile, tablette, console (navigation manette).
- Ne jamais publier sans validation.

## Tutoriel (16 étapes du brief)
`profile.tutorialStep` existe et avance déjà aux étapes 8 → 11 (amélioration, Roll, achat de lézard).
Flèches, textes et étapes 1-7 / 12-16 : phase 8.
````

## 2. Texte d'origine n° 2 — `REFERENCES/maquettes/LIRE_AVANT.txt`, copie exacte

> Les images sont des références visuelles, pas des plans techniques définitifs. Priorité au cahier des charges : 12 biomes physiques consécutifs, sans portails indépendants ; 4 bases, 21 places de production par base, sac 15 orbes, roll gratuit. Index et autres menus sans bâtiment inutile. Classements de performance au centre, sans classement de dépenses ni récompenses de longues sessions. Ignorer les prix, statistiques et libellés contradictoires des images. Adapter le HUD aux appareils.


## 3. Les 37 sections : ce qui est connu

| § | Sujet | Contenu connu | Document d'arrivée |
|---|---|---|---|
| §1-6 | Concept, joueurs, plateformes, boucle | 4 joueurs, 4 bases, dragons → orbes → lézards → vente ; 12 biomes collés sans portails ; PC/mobile/tablette/console ; aucun achat requis | GAME_DESIGN §1-2 |
| §7 | Bases | 21 emplacements, vortex, entonnoir, collecte, chemin des lézards, vente, incubateurs, Roll, panneau | BASE_DESIGN.md |
| §8-10 | Production, orbes, économie | 1 orbe par voyage ; valeur selon rareté/mutation/taille/puissance ; sac 15 ; amis +5 %/ami max +15 % | ECONOMY.md |
| §11 | Lézards et Roll | 60 lézards, Roll gratuit, emplacements de Roll 1 → 5, Chance de Roll, probabilités affichées | LIZARD_DATABASE.json |
| §12-14 | (contenu exact inconnu) | Jamais cité par numéro. Probablement œufs / raretés / tailles / mutations (93 dragons, 12 raretés, 5 tailles, 8 mutations, 15 œufs) — HYPOTHÈSE | DRAGON/EGG_DATABASE.json, MUTATIONS.json |
| §15 | Incubation | durée selon rareté et taille (tableau du brief, interpolé), continue hors connexion | GAME_DESIGN §9 |
| §16 | Poursuites | gardien par biome qui poursuit le voleur | GAME_DESIGN §10 |
| §17 | Montures | montures et selles — règles détaillées absentes | GAME_DESIGN §10 |
| §18 | Améliorations | 8 améliorations du panneau ; vitesse du joueur Player/Dragon/Hybrid « à tester en prototype » | GameConfig.luau |
| §19 | Rebirth | reset argent + emplacements, multiplicateur permanent, évolution visuelle, coûts croissants | ECONOMY.md |
| §20 | Hors connexion | progression hors connexion | ECONOMY.md |
| §21 | Index | Index de collection ; bonus non précisé localement | GAME_DESIGN §14 |
| §22 | Classements | pas de classement de dépenses | GAME_DESIGN §15 |
| §23 | Amis | bonus d'amis | ECONOMY.md |
| §24 | Cadeaux | cadeaux de temps de jeu (paliers 5 → 180 min) | GAME_DESIGN §16 |
| §25 | Passe | passe saisonnier | GAME_DESIGN §16 |
| §26 | Boutique | catégories ; PolicyService + probabilités pour les achats aléatoires | MONETIZATION.md |
| §27-29 | Interfaces | HUD, une monnaie, menus depuis le HUD, statistiques en bas | UI_DESIGN.md |
| §30 | Tutoriel | 16 étapes | GAME_DESIGN §18 |
| §31 | (contenu exact inconnu) | Jamais cité par numéro. Probablement sons/audio (AUDIO.md n'a pas de § d'origine) — HYPOTHÈSE | AUDIO.md |
| §32 | Modélisation | Blender, modèles originaux | BLENDER_ASSETS.md |
| §33 | Animations | animations des dragons/lézards | ANIMATIONS.md |
| §34 | Optimisation | StreamingEnabled, budgets | OPTIMIZATION.md |
| §35 | Architecture | serveur autoritaire, Guard.on, verrou de session, reçus idempotents | ARCHITECTURE.md |
| §36-37 | (contenu exact inconnu) | Jamais cités. Probablement plan des 15 phases et règles de livraison/validation (le plan en 15 phases de PROGRESS.md n'a pas de § d'origine) — HYPOTHÈSE | PROGRESS.md |

## 4. Comparaison avec GAME_DESIGN.md et DECISIONS.md

Aucune décision validée n'est supprimée : ce tableau signale seulement les écarts.

### Manquant (prévu, pas encore dans le jeu)

| § | Fonctionnalité | État / écart |
|---|---|---|
| §17 | Montures et selles | phase 7, règles détaillées à fournir |
| §12-14 (hyp.) | Fusions et fioles de mutation | fusion déterministe proposée [P], non codée |
| §22 | Classements mondiaux, régionaux, entre amis | seulement 4 panneaux top 5 du serveur |
| §24 | Récompenses des cadeaux de temps de jeu | paliers seulement, récompenses non écrites |
| §25 | Contenu du passe saisonnier | XP comptée seulement |
| §26 | Boutique et prix Robux | non implémentée (phase 10) |
| §30 | Tutoriel guidé 16 étapes | étapes 8 → 11 seulement ; texte des 16 étapes absent du PC |
| §31 (hyp.) | Sons, musiques, ambiances | AUDIO.md « non commencé » |
| §7 / §9 | Biomes et bases définitifs, 9 biomes restants | géométrie prototype |
| §21 | Bonus de l'Index | 0 % appliqué, valeur non écrite |
| §27-29 | Vraies cartes de dragons et de lézards | liste des finitions |
| §35 | Reçus d'achat idempotents testés ; message « chargement… » pendant l'attente du verrou | à faire |

### Modifié (décision validée ou provisoire qui change le texte d'origine)

| § | Fonctionnalité | État / écart |
|---|---|---|
| §19 | Coût du Rebirth | `15 000 × 12^r` → croissance dégressive plancher ×1,15 [P, choix utilisateur] ; 1er Rebirth 15 000 inchangé |
| §19 | Emplacements nécessaires au Rebirth | `5 + 2 r` plafonné à 21 [V CQ phase 6] |
| §18 | Améliorations individuelles des dragons | ajoutées en phase 6 (Niveau, Vitesse de vol), conservées [V] |
| §18 | Vitesse du joueur | « Hybrid » provisoire au lieu d'un choix fixe [P] |
| §8-10 | Production de nuit ×2 | réalisée par des trajets 2× plus courts (respecte « 1 orbe par voyage ») [P] |
| §1-6 | Nuit | zone sauvage fermée la nuit, retour au village après 20 s [P] |
| §1-6 / §16 | Fin de la fuite | synthèse d'origine : « fuir les gardiens **jusqu'au village** » ; jeu : le gardien ne quitte pas son biome et l'œuf se dépose **à la base** — À CONFIRMER |
| §7 | Vortex | 12 stades visuels par Rebirth [V CQ 2026-12-09] (précision, pas de contradiction) |
| §11 | Roll | cadence 12 s par emplacement ajoutée [P] |
| §35 | Sauvegarde | verrou mort après 180 s, attente au chargement, expulsion si verrou repris [P, CQ phase 6] |

### Oublié ou en conflit (à trancher par l'utilisateur)

| § | Fonctionnalité | État / écart |
|---|---|---|
| §24 ↔ LIRE_AVANT | Cadeaux de temps de jeu jusqu'à **180 min** | LIRE_AVANT.txt interdit les « récompenses de longues sessions » : CONFLIT POSSIBLE, à trancher |
| §22 | Classement « Temps joué » | absent [P] — cohérent avec LIRE_AVANT, à confirmer |
| §12-14, §31, §36, §37 | Sections jamais citées | contenu inconnu : impossible de vérifier qu'aucune règle n'a été oubliée sans le texte intégral |
| §15 | Nombre d'incubateurs et prix | 3 provisoires, règle d'origine non retrouvée |
| §1-6 | Effets de déplacement par biome (glace, sable, vent) | listés « à faire », non validés |
| §19 | Nombre maximal de Rebirth | aucun plafond ; non précisé |

### Points à faire trancher par l'utilisateur
1. Cadeaux de temps de jeu jusqu'à 180 min **contre** « sans récompenses de longues sessions » (LIRE_AVANT).
2. Fin de la fuite : « jusqu'au village » (synthèse d'origine) ou « jusqu'à la base » (jeu actuel) ?
3. Contenu des §12-14, §31, §36, §37 (jamais cités).
4. Informations manquantes déjà listées dans GAME_DESIGN.md (Index, montures, fusions, passe, prix, tutoriel…).

---

## Annexe — contrôles qualité de l'utilisateur, copies exactes
Ces messages font partie des exigences : ils précisent ou modifient le brief.

### Message du 2026-12-09 21:36 (UTC)

````text
Oui, tu peux continuer les tests, mais je ne valide pas encore l'étape graphique ni le passage à la phase 6.
ChatGPT a également analysé mon enregistrement du jeu dans Roblox Studio.
Maintenant que la connexion locale fonctionne, je veux que tu exploites réellement cette connexion pour terminer les tests et les importations.
PRIORITÉ 1 — IMPORTATION DES MODÈLES
Importe les véritables modèles Blender disponibles :

* Les trois dragons de référence.
* Leurs textures.
* Leurs animations.
* Leurs parties lumineuses.
* Les modèles de décor.
* Les nouvelles icônes.

Automatise au maximum les opérations.
Vérifie que les modèles importés remplacent réellement les formes provisoires.
PRIORITÉ 2 — TESTS FONCTIONNELS
Continue les tests C à F ainsi que les 14 points de TESTS.md.
Vérifie notamment :

* Le démarrage avec un nouveau joueur.
* Le premier dragon producteur.
* La récupération d'une orbe dans le vortex.
* Le dépôt dans l'entonnoir.
* La récolte manuelle.
* Les orbes visibles dans le sac à dos.
* La limite de 15 orbes.
* La vente et l'augmentation de l'argent.
* Le Roll gratuit.
* L'acquisition du premier lézard.
* La récolte automatique.
* La récupération d'un œuf sauvage.
* La poursuite par le gardien.
* Le retour à la base.
* L'incubation réelle.
* L'éclosion réelle.
* Les améliorations.
* Le Rebirth.
* Le cycle jour/nuit.

Teste le véritable parcours d'un nouveau joueur sans lui ajouter artificiellement des ressources, afin de vérifier qu'il peut progresser normalement.
PRIORITÉ 3 — CORRECTIONS DES ÉCLOSIONS
Corrige les cinq défauts que tu as identifiés.
Masque le HUD pendant la cinématique, améliore le cadrage du dragon, corrige l'éclairage, réduis le flash Cosmique et utilise les véritables modèles 3D.
Conserve le bouton Passer.
Vérifie également la restauration complète de la caméra et du HUD après chaque éclosion.
PRIORITÉ 4 — INTERFACE
Corrige les chevauchements avec les éléments natifs de Roblox.
Les probabilités très faibles ne doivent pas apparaître comme nulles lorsqu'elles ne le sont pas.
Remplace les emojis et les éléments provisoires par les véritables icônes.
Améliore les boutons, les contrastes, la lisibilité et la cohérence avec nos maquettes.
PRIORITÉ 5 — COMPATIBILITÉ
Teste réellement les profils PC, téléphone, tablette et console.
Vérifie que rien ne gêne les déplacements, la caméra, le joystick, le saut et les interactions.
Mesure les performances avec plusieurs dragons et lézards actifs, puis avec quatre bases complètes.
L'émulation mobile ne remplace pas un test sur un véritable téléphone : distingue bien les deux résultats.
PRIORITÉ 6 — QUALITÉ GRAPHIQUE
Les gardiens sont encore des blocs, les arbres trop simples, les plateformes trop lumineuses et les décors insuffisamment détaillés.
Termine les corrections graphiques prévues dans notre précédent contrôle qualité V3, sans oublier les nouveaux lézards quadrupèdes.
PRIORITÉ 7 — SYNCHRONISATION
Coordonne le travail de la session locale et de la session cloud.
Évite les modifications contradictoires ou les pertes de code.
Utilise le même dépôt Git et documente les changements réellement effectués.
Vérifie également les trois avertissements d'assets signalés dans la console.
Une fois ces opérations terminées, présente-moi les résultats, les captures, les tests réussis, les problèmes restants et le fichier du jeu actualisé.
Réponds exclusivement en français.
Attends ma validation avant de commencer la phase 6.
````

### Message du 2026-12-09 22:42 (UTC)

````text
CONTRÔLE QUALITÉ — VALIDATION FONCTIONNELLE PARTIELLE

Nous avons analysé ton rapport avec ChatGPT.

Les progrès fonctionnels sont encourageants. Nous validons provisoirement les mécaniques testées, mais pas encore la phase complète ni la qualité graphique.

PRIORITÉ 1 — DÉBLOQUER LES IMPORTATIONS

Guide-moi précisément, étape par étape, pour :

* Redémarrer Roblox Studio.
* Accorder les permissions MCP nécessaires.
* Autoriser le dossier Blender du projet.
* Reconnecter Rojo.
* Résoudre l’authentification GitHub.
* Synchroniser les sessions locale et cloud.

Vérifie chaque connexion après mon intervention.

PRIORITÉ 2 — IMPORTER LES VÉRITABLES MODÈLES

Je veux maintenant voir les véritables modèles dans Roblox Studio :

* Braisillon.
* Orageante.
* Astreon.
* Leurs textures.
* Leurs animations.
* Leurs effets lumineux.
* Les nouveaux lézards quadrupèdes.
* Les véritables décors.
* Les icônes originales.

Termine les modèles manquants avant leur importation.

Remplace réellement les formes provisoires.

PRIORITÉ 3 — QUALITÉ GRAPHIQUE

Reprends toutes les corrections de notre précédent contrôle qualité V3.

Améliore la base, les gardiens, les arbres, les sols, les incubateurs, les socles, le vortex, l’entonnoir et les interfaces.

Corrige particulièrement la surexposition des zones de collecte et de vente.

Le dragon doit être parfaitement visible pendant l’éclosion. Sur la dernière capture, il ressemble à une silhouette blanche lumineuse.

Réduis les flashs et corrige les matériaux Neon trop intenses.

Respecte les nouvelles vidéos de référence et nos maquettes.

PRIORITÉ 4 — TESTS RESTANTS

* Tester un véritable Rebirth, et pas seulement son panneau.
* Retester l’achat des améliorations.
* Retester l’ordre du panneau Roll.
* Vérifier les sauvegardes réelles.
* Vérifier les revenus hors connexion.
* Vérifier l’incubation hors connexion.
* Terminer les 14 points de TESTS.md.
* Vérifier la fermeture de la zone sauvage la nuit.
* Vérifier les multiplicateurs nocturnes.
* Vérifier la chaîne complète de production en mouvement.

PRIORITÉ 5 — PERFORMANCES

Les 60 Hz du serveur avec une seule base sont encourageants, mais ils ne prouvent pas que le jeu est fluide côté joueur.

Teste quatre bases complètes avec 84 dragons producteurs, les lézards, les compagnons et les gardiens.

Mesure :

* FPS client.
* Temps de rendu.
* Mémoire.
* Performances serveur.
* Quantité de modèles affichés.
* Coût des particules.
* Fluidité des déplacements.

Distingue les tests réalisés dans le simulateur des tests sur de véritables appareils.

PRIORITÉ 6 — DOCUMENTATION

Synchronise tout sur GitHub.

Enregistre les captures de tests, les modifications et les résultats dans les fichiers de suivi.

Vérifie que la version locale correspond exactement à la version du dépôt.

PROCHAINE VALIDATION

Je veux voir une véritable vidéo de gameplay dans Roblox Studio avec les modèles importés, les animations, les effets, les interfaces et la production complète.

Ne considère pas les formes provisoires comme définitives.

Ne commence pas encore la phase 6.

Réponds uniquement en français et accompagne-moi pour résoudre les blocages techniques.
````

### Message du 2026-12-10 08:15 (UTC)

````text
CONTRÔLE QUALITÉ — PRIORITÉS SUIVANTES

Nous avons analysé ton rapport et les nouveaux lézards avec ChatGPT.

L’importation des modèles et le fonctionnement de la production constituent une avancée importante.

Passe d’abord aux corrections graphiques et aux animations avant de produire les neuf autres familles de dragons.

1. Lézards

La morphologie à quatre pattes correspond mieux à ma référence, mais il faut encore améliorer considérablement leur apparence.

* Corps plus compact et arrondi.
* Tête plus grosse et attachante.
* Yeux mieux intégrés au visage.
* Regard plus expressif.
* Écailles plus larges et arrondies.
* Moins d’épines pour les espèces communes.
* Pattes plus naturelles.
* Queue plus expressive.
* Matériaux plus colorés.
* Meilleure finition générale.

Recompare précisément le résultat à mon image de référence des petits reptiles noirs et blancs.

Je veux également que les différentes espèces possèdent de véritables différences morphologiques, et pas uniquement des couleurs différentes.

2. Animations — priorité importante

Résous le problème des animations Blender qui ne sont pas conservées lors de l’importation.

Étudie les méthodes d’importation compatibles avec les rigs, les os et les animations Roblox.

Je veux de véritables animations :

* Battements d’ailes.
* Décollage.
* Atterrissage.
* Vol.
* Respiration.
* Marche.
* Course.
* Mouvements de tête.
* Mouvements de queue.
* Clignements des yeux.
* Récolte.
* Transport des orbes.
* Vente.

Le déplacement calculé par le code doit être accompagné d’animations naturelles.

3. Corrections graphiques

Corrige en priorité :

* La surexposition de la collecte et de la vente.
* Les matériaux Neon trop lumineux.
* L’éclairage du village.
* Les couleurs des décors.
* Les textures.
* Les ombres.
* Les effets du vortex.
* Les socles.
* Les incubateurs.
* L’orientation des panneaux.

Compare le véritable résultat dans Studio avec les maquettes et les vidéos de référence.

4. Éclosions

Teste maintenant les éclosions avec les véritables dragons importés.

Vérifie le cadrage, les animations, les effets élémentaires, les particules, la visibilité du dragon et la fiche finale.

Le résultat doit se rapprocher de mes vidéos de référence.

5. Interface

Importe les 19 icônes restantes.

Vérifie leur qualité et leur lisibilité dans le véritable HUD.

Respecte les dispositions prévues pour PC, téléphone, tablette et console.

6. Performances

Teste quatre bases complètes avec 84 dragons producteurs, les lézards, les vortex et les effets.

Mesure les performances côté client et serveur.

Prépare des modèles et effets simplifiés pour les appareils moins puissants.

7. Tests et documentation

Installe les outils de vérification manquants si nécessaire et autorisé.

Relance l’ensemble des tests.

Conserve la synchronisation GitHub.

Ne supprime aucune mécanique validée.

8. Prochaine validation

Présente-moi une vidéo réelle dans Roblox Studio montrant :

* La base complète.
* Les dragons animés.
* Les nouveaux lézards.
* Le vortex.
* La production complète.
* Une éclosion avec un véritable dragon.
* Les interfaces.
* Les performances.

Ne commence pas encore la production massive du catalogue ni la phase 6.

Nous devons d’abord valider un véritable standard de qualité graphique et d’animation.

Réponds exclusivement en français.
````

### Message du 2026-12-10 09:45 (UTC)

````text
CONTRÔLE QUALITÉ GLOBAL V4 — CORRECTIONS DANS ROBLOX STUDIO

Nous avons analysé tes derniers rapports et les deux nouvelles vidéos de gameplay avec ChatGPT.

Les avancées techniques sont approuvées provisoirement :

* Importation des modèles Blender.
* Intégration des animations.
* Production des dragons.
* Transport des orbes par les lézards.
* Fonctionnement général du jeu.
* Disposition linéaire des biomes.

Cependant, la qualité graphique générale n’est toujours pas validée.

Ne commence pas la phase 6.

1. Références permanentes

Relis obligatoirement :

* Les six maquettes initiales.
* Les vidéos de Shoot a Bug.
* Les nouvelles vidéos de dragons premium.
* Les vidéos d’éclosion.
* Les références des petits lézards quadrupèdes.
* Les derniers contrôles qualité.
* Le cahier des charges complet.

Compare chaque modification à ces références.

2. Éclairage et surexposition

Priorité absolue.

Les dernières vidéos montrent une zone de collecte jaune extrêmement lumineuse et une zone de vente verte fluorescente.

Corrige :

* Bloom.
* Intensité des matériaux Neon.
* Éclairage.
* Contrastes.
* Saturation.
* Particules.
* Luminosité des orbes.
* Surfaces lumineuses.

Les effets doivent mettre en valeur les objets, et non masquer leurs formes.

Ne transforme pas simplement toutes les surfaces en matériaux lumineux.

3. Récolte et vente

Supprime l’apparence provisoire des grandes plateformes jaunes et vertes.

Crée une véritable zone de collecte intégrée à la base :

* Réceptacle magique.
* Orbes visibles individuellement.
* Effets lumineux maîtrisés.
* Bordures décoratives.
* Indications d’interaction lisibles.

Crée une véritable zone de vente intégrée au stand.

Conserve le fonctionnement actuel.

Le dragon rapporte une seule orbe, la dépose dans l’entonnoir et le lézard vient la récupérer pour la vendre.

Le joueur peut également transporter jusqu’à 15 orbes dans son sac à dos.

4. Lézards

Conserve les quatre morphologies quadrupèdes.

Améliore :

* Leur taille en jeu.
* Leurs proportions.
* Leurs expressions.
* Leurs yeux.
* Leurs écailles.
* Leurs couleurs.
* Leurs textures.
* Leurs queues.
* Leurs animations.

Les lézards doivent être suffisamment visibles pour que les joueurs puissent reconnaître leur espèce.

Vérifie que leurs pattes touchent naturellement le sol et que leur déplacement ne ressemble pas à du glissement.

Vérifie également la position de l’orbe sur leur dos.

Ajoute des différences visuelles entre les espèces d’une même famille.

5. Dragons

Conserve les trois nouvelles références artistiques.

Améliore leur lisibilité en jeu et vérifie leur échelle par rapport au joueur.

Les joueurs doivent pouvoir apprécier leurs silhouettes, leurs ailes, leurs détails et leurs mutations.

Vérifie visuellement :

* Décollage.
* Vol.
* Battements d’ailes.
* Plané.
* Atterrissage.
* Repos.
* Transport d’orbe.
* Transitions.
* Mouvements des queues.

Évite les téléportations visuelles et les changements brusques de position.

Ne produis pas encore les neuf autres familles avant validation du standard actuel.

6. Vortex

Retravaille la tornade magique.

Je veux :

* Un véritable effet de volume.
* Des spirales fluides.
* Des couleurs cohérentes.
* Des particules.
* Des mouvements naturels.
* Une transition propre avec l’entonnoir.
* Une évolution visible à chaque Rebirth.

Vérifie le résultat en mouvement dans Roblox Studio.

7. Base personnelle

La base actuelle est trop vide et trop répétitive.

Conserve sa structure, mais améliore :

* Sols.
* Chemins.
* Socles.
* Clôtures.
* Lanternes.
* Cristaux.
* Végétation.
* Incubateurs.
* Stations Roll.
* Stand de vente.
* Panneau d’améliorations.
* Entonnoir.
* Décorations.

Respecte les 21 emplacements maximum.

Crée une évolution visuelle importante selon le Rebirth.

Ne surcharge pas les zones de circulation.

8. Village central

La place centrale doit se rapprocher de notre maquette validée.

Ajoute une véritable architecture fantastique, des chemins détaillés, des décorations, des arbres, des cristaux, une statue travaillée et des panneaux de classement lisibles.

Conserve les quatre bases par serveur.

Pas de bâtiments inutiles pour les menus.

9. Biomes et gardiens

Conserve les douze biomes physiquement successifs.

Le gardien représenté par un bloc rose doit rester uniquement un élément provisoire.

Prépare un premier véritable gardien dragon avec son modèle, ses animations et ses effets.

Chaque biome devra progressivement recevoir sa propre identité graphique.

Ne modifie pas les mécaniques de poursuite déjà fonctionnelles.

10. Interfaces

Importe les 19 icônes restantes.

Retravaille les boutons, menus, contours, dégradés, textes et animations d’interface.

Je veux une interface proche du niveau graphique de nos maquettes, pas une succession de rectangles violets.

Améliore particulièrement :

* Accueil.
* Sauvage.
* Roll des lézards.
* Améliorations.
* Inventaire.
* Statistiques.
* Sac à dos.
* Compteur jour/nuit.

Conserve le Roll gratuit.

Vérifie la lisibilité sur PC, téléphone, tablette et console.

11. Éclosions

Teste les cinématiques avec les véritables modèles de dragons importés.

Applique les corrections du contrôle qualité V3.

Les œufs, effets et révélations doivent correspondre à leur élément et leur rareté.

Le dragon doit être parfaitement visible.

Évite les flashs excessifs.

Conserve le bouton Passer et restaure correctement la caméra et le HUD.

12. Performances

Teste quatre bases complètes :

* 84 dragons producteurs.
* Lézards actifs.
* Vortex.
* Orbes.
* Compagnons.
* Animations.
* Effets spéciaux.

Mesure les performances côté client et serveur.

Prévois des niveaux de détail et des effets réduits pour mobile.

Ne considère pas les 60 Hz du serveur comme une preuve de fluidité graphique côté joueur.

13. Présentation finale

Je veux une véritable démonstration dans Roblox Studio montrant :

1. La base complète.
2. Les dragons en gros plan.
3. Leurs animations de production.
4. Le vortex.
5. Le dépôt des orbes.
6. Les lézards en gros plan.
7. Le transport des orbes.
8. La vente.
9. La récolte manuelle.
10. Les menus.
11. Une véritable éclosion.
12. Le village central.
13. Le premier gardien.
14. Les performances.

Effectue les corrections directement dans Roblox Studio et Blender lorsque tes connexions le permettent.

Conserve le travail existant et synchronise GitHub.

Mets à jour les fichiers de mémoire et de suivi.

Ne supprime aucune fonctionnalité précédemment validée.

Réponds exclusivement en français.

Attends notre validation avant de commencer la phase 6.
````

### Message du 2026-12-10 13:36 (UTC)

````text
Continue de le m'envoyer des vidéo pour mieux voir comme tu as fait la

CONTRÔLE QUALITÉ V5 — FINITIONS CIBLÉES

Nous avons analysé les trois vidéos de démonstration du contrôle qualité V4 avec ChatGPT.

Les améliorations sont nettement visibles. Nous approuvons provisoirement la nouvelle direction des dragons, des lézards, de la collecte, de la vente et du vortex.

Ne recommence pas ces systèmes depuis zéro.

Il faut maintenant améliorer les détails et terminer les éléments encore insuffisants.

1. Lézards

Conserve les quatre morphologies et leurs nouvelles couleurs.

Corrige :

* Les chevauchements entre les lézards.
* Les accumulations devant la vente.
* Les collisions visuelles.
* Les éventuels glissements.
* Les transitions entre la marche, la récolte et la vente.

Crée des positions d’attente individuelles et un système de circulation fluide.

Ajoute davantage de personnalité dans les animations : mouvements de tête, queue, respiration et clignements.

2. Dragons

Conserve la direction artistique actuelle.

Vérifie la lisibilité des dragons en plein jour et pendant la nuit.

Réduis les effets lumineux lorsqu’ils masquent les détails du modèle.

Continue à améliorer naturellement les transitions entre les animations.

3. Vortex

Le nouveau vortex est bien meilleur.

Conserve son fonctionnement et son volume.

Corrige le stade Céleste trop blanc.

Améliore légèrement la fluidité des spirales et la transparence des effets.

Chaque stade de Rebirth doit rester visuellement reconnaissable.

4. Base personnelle

Conserve la nouvelle organisation de la collecte et de la vente.

Ajoute davantage de différences entre les royaumes selon le Rebirth.

Travaille les matériaux, les motifs des sols, les socles, les incubateurs et les stations Roll.

Les bases doivent sembler évoluer réellement avec la progression du joueur.

Ne gêne jamais les déplacements.

5. Village central

La structure actuelle est approuvée provisoirement.

Améliore sa qualité artistique :

* Statue dorée plus détaillée.
* Socle mieux travaillé.
* Allées plus belles.
* Végétation variée.
* Massifs de fleurs.
* Cristaux.
* Lanternes.
* Architecture fantastique.
* Panneaux de classement plus élégants.

Conserve les quatre bases et l’entrée principale des zones sauvages.

Les classements actuels concernent les joueurs présents sur le serveur. Conserve dans le cahier des charges les futurs classements mondiaux, régionaux et entre amis.

6. Gardiens

Le premier véritable gardien constitue une bonne avancée.

Il doit cependant être beaucoup plus imposant qu’un dragon ordinaire.

Améliore :

* Sa taille.
* Sa silhouette.
* Ses animations.
* Ses effets élémentaires.
* Son nid.
* Sa présentation.

Teste une véritable récupération d’œuf suivie d’une poursuite.

Vérifie que la hitbox correspond à son apparence et que le joueur peut réellement lui échapper.

Chaque biome devra posséder son propre gardien identifiable.

7. Biomes

La disposition linéaire est validée.

En revanche, la qualité des environnements reste insuffisante.

Les biomes ressemblent encore à des couloirs simples avec quelques éléments de décoration.

Travaille davantage :

* Les reliefs.
* Les arbres.
* Les plantes.
* Les rochers.
* Les cristaux.
* Les ruines.
* Les nids.
* Les transitions entre les biomes.
* L’éclairage.
* Les particularités de chaque environnement.

Commence par finaliser les trois premiers biomes avant de reproduire ce niveau de qualité sur les autres.

Respecte les douze biomes successifs et conserve des chemins suffisamment larges pour les poursuites.

8. Modèles des œufs

Les œufs doivent devenir de véritables objets de collection.

L’œuf blanc actuellement utilisé dans l’éclosion est trop simple.

Crée plusieurs familles visuelles :

* Feu.
* Glace.
* Nature.
* Électricité.
* Cristal.
* Lumière.
* Ténèbres.
* Cosmique.

Ajoute des textures, des motifs, des fissures naturelles et des effets adaptés.

Respecte les cinq tailles validées : petit, moyen, demi-grand, grand et gros.

9. Animation d’éclosion

Recompare les cinématiques actuelles à mes vidéos de référence.

Améliore :

* Le modèle de l’œuf.
* Le socle magique.
* Le décor de la scène.
* Les runes.
* Les mouvements de caméra.
* Les fissures.
* Les fragments de coquille.
* Les particules.
* Les effets élémentaires.
* Les animations de présentation.
* Les effets sonores originaux.

Les grands rayons jaunes actuels sont trop géométriques.

Je veux des effets plus naturels, fluides et mieux intégrés.

Le dragon doit rester parfaitement visible.

Retravaille la fiche finale avec de véritables icônes de statistiques, la couleur de rareté, la taille et la mutation.

Conserve le bouton Passer et les options de réduction des effets.

10. Interface

Les nouvelles icônes sont une amélioration.

Travaille maintenant la finition des menus :

* Meilleurs contours.
* Dégradés.
* Typographie lisible.
* Contrastes.
* Animations d’ouverture et fermeture.
* Cartes de dragons.
* Cartes de lézards.
* Panneaux d’améliorations.
* Menu Roll.
* Inventaire.

Conserve une interface légère et adaptée à toutes les plateformes.

Aucun élément ne doit gêner le joueur.

11. Performances

L’amélioration de 18,9 FPS à 34–38 FPS dans Studio est encourageante.

Continue l’optimisation sans sacrifier inutilement la qualité graphique.

Vérifie :

* Les FPS client.
* La fréquence serveur.
* La mémoire.
* Les particules.
* Les animations.
* Les collisions.
* Les quatre bases pleines.
* Les poursuites de gardiens.

Distingue les résultats Studio des véritables performances sur téléphone et console.

12. Validation

Présente-moi les corrections avec des vidéos réelles dans Roblox Studio.

Montre particulièrement :

1. Les lézards sans chevauchement.
2. La production des dragons.
3. Le nouveau village.
4. Les trois premiers biomes travaillés.
5. Une véritable poursuite du gardien.
6. Les nouveaux œufs.
7. Une éclosion complète améliorée.
8. Les menus.
9. Les performances.

Conserve toutes les mécaniques précédemment validées.

Synchronise GitHub et mets à jour la documentation.

Ne publie rien sans mon autorisation.

Réponds exclusivement en français et attends notre validation avant de commencer la phase 6.
````

### Message du 2026-12-10 16:26 (UTC)

````text
CONTRÔLE QUALITÉ V5 — VALIDÉ AVEC RÉSERVES

Nous avons analysé les sept vidéos et ton rapport complet avec ChatGPT.

Nous validons le contrôle qualité V5 comme standard graphique et fonctionnel provisoire.

Tu es désormais autorisé à commencer la phase 6.

Éléments approuvés

* Direction artistique des dragons.
* Morphologie et animations des lézards.
* Circulation des lézards.
* Production et vente des orbes.
* Vortex.
* Huit familles d’œufs.
* Cinq tailles d’œufs.
* Éclosions fonctionnelles.
* Gardiens.
* Disposition linéaire des biomes.
* Direction artistique des trois premiers biomes.
* Évolution des bases selon le Rebirth.
* Structure du village.
* Direction graphique des interfaces.

Ne recommence pas ces systèmes depuis zéro.

Améliorations à conserver dans la liste des finitions

* Créer de véritables nids d’œufs adaptés aux biomes, au lieu de simples plateformes rondes.
* Enrichir les décors des biomes.
* Améliorer les montagnes et les transitions.
* Enrichir le décor des cinématiques d’éclosion.
* Ajouter des effets élémentaires plus personnalisés.
* Créer de véritables cartes de dragons et de lézards dans les menus.
* Améliorer progressivement les portraits, les icônes et les statistiques.
* Terminer les neuf biomes restants.
* Terminer les familles de dragons encore provisoires.
* Implémenter les futurs classements mondiaux, régionaux et entre amis.
* Vérifier les performances sur de véritables appareils.
* Corriger les éventuels ralentissements du streaming.

Ces améliorations restent obligatoires pour la version finale, mais elles ne doivent pas empêcher de poursuivre le développement des fonctionnalités.

PHASE 6 — PROGRESSION, AMÉLIORATIONS ET REBIRTH

Reprends maintenant le cahier des charges original et termine intégralement la phase 6.

Vérifie et développe :

* L’économie du jeu.
* La valeur des orbes.
* La vitesse de récolte des lézards.
* Le nombre de lézards actifs.
* La force du joueur.
* La vitesse du joueur et des dragons.
* Les améliorations individuelles des dragons.
* Les 21 emplacements de production.
* La chance du Roll gratuit.
* Les emplacements supplémentaires de Roll.
* Les conditions du Rebirth.
* Les coûts croissants des Rebirth.
* Les multiplicateurs permanents.
* La réinitialisation de l’argent et des emplacements achetés.
* La conservation des dragons et des éléments validés.
* L’évolution graphique du royaume et du vortex.
* L’équilibrage des revenus et des prix.
* La progression hors connexion.

Le début du jeu doit être accessible et permettre de comprendre rapidement toutes les mécaniques. La difficulté doit ensuite augmenter progressivement, tout en conservant une progression gratuite viable.

Les statistiques, coûts, probabilités et avantages doivent être clairement affichés.

Teste un véritable parcours de progression, depuis un nouveau compte jusqu’à plusieurs Rebirth.

Conserve toutes les fonctionnalités précédemment validées.

Continue d’utiliser Blender, Roblox Studio, Rojo et les outils de vérification installés.

Relance les tests automatiques après chaque modification importante.

Synchronise GitHub et mets à jour la documentation permanente.

Ne publie jamais le jeu sans mon autorisation.

À la fin de la phase 6, arrête-toi et présente-moi les résultats, les vidéos, les tests et les problèmes restants pour notre prochain contrôle qualité.

Réponds exclusivement en français.
````

### Message du 2026-12-10 17:36 (UTC)

````text
CONTRÔLE QUALITÉ — PHASE 6

Nous avons analysé ton rapport et la vidéo complète avec ChatGPT.

Nous approuvons provisoirement le fonctionnement des améliorations, du Roll, de la production et du Rebirth.

Cependant, plusieurs corrections sont nécessaires avant la validation définitive.

1. BUG IMPORTANT DU REBIRTH

La formule actuelle demande 5 + 2r emplacements.

Or, le maximum validé est de 21 emplacements de dragons producteurs.

À partir du dixième Rebirth, la condition devient impossible à satisfaire.

Corrige cette formule pour plafonner les emplacements nécessaires à 21.

Teste les Rebirth au-delà du neuvième, notamment les niveaux 10, 12, 25 et 50.

Vérifie également la précision des grandes valeurs numériques.

2. ÉQUILIBRAGE ÉCONOMIQUE

Le multiplicateur de prix ×12 reste provisoire.

Effectue plusieurs simulations complètes en prenant en compte :

* Les mutations.
* Les tailles des dragons.
* Les raretés.
* Les améliorations individuelles.
* La vitesse des lézards.
* Le nombre de lézards actifs.
* Les bonus d’amis.
* La production nocturne.
* Les revenus hors connexion.
* Les bonus de l’Index.
* Les multiplicateurs permanents.

Simule plusieurs comportements de joueurs gratuits, avec différentes stratégies de progression.

Vérifie la possibilité d’atteindre les douze biomes et les Rebirth avancés sans achat obligatoire.

Évite les blocages économiques et les augmentations de difficulté excessivement brutales.

Ne considère pas les chiffres actuels comme définitifs.

3. STATISTIQUES

Vérifie la cohérence entre :

* Valeur par orbe.
* Orbes par minute.
* Argent par minute.
* Durée du trajet.
* Vitesse de vol.
* Puissance.
* Multiplicateurs actifs.

Le rapport indique parfois une valeur en pièces par minute, puis en orbes par minute pour des chiffres similaires.

Chaque statistique doit être correctement nommée et calculée.

4. PROGRESSION HORS CONNEXION

Effectue un véritable test de déconnexion et de reconnexion dans un environnement de test autorisé.

Vérifie :

* La sauvegarde des dragons.
* Les niveaux des dragons.
* Les améliorations.
* Les lézards.
* L’argent.
* Les emplacements.
* Les Rebirth.
* Les mutations.
* Les œufs en incubation.
* Les revenus générés pendant l’absence.

Teste également les risques de duplication lors des reconnexions.

Les calculs seuls ne suffisent pas pour valider cette fonctionnalité.

5. INTERFACE DES DRAGONS

Conserve les améliorations individuelles actuelles.

Inscris dans la liste des finitions la création de véritables cartes de dragons avec :

* Portrait ou aperçu 3D.
* Nom.
* Rareté.
* Taille.
* Mutation.
* Niveau.
* Production.
* Force.
* Vitesse.
* Boutons d’amélioration.

Cette finition pourra être réalisée pendant la phase dédiée aux interfaces.

6. DOCUMENTATION

Tu as indiqué que le cahier des charges original n’était pas présent dans le dépôt.

Il faut corriger ce problème.

Reconstitue et centralise toutes les décisions validées dans GAME_DESIGN.md et DECISIONS.md à partir des documents existants et du prompt maître que je t’ai transmis.

Identifie explicitement les informations manquantes au lieu d’inventer des règles.

Conserve également la liste de toutes les finitions graphiques du CQ V5.

7. VALIDATION

Présente les nouvelles simulations, les corrections du Rebirth et les résultats des tests de sauvegarde.

Relance les vérifications automatiques.

Synchronise GitHub.

Ne publie rien.

Ne commence pas encore la phase 7 avant notre validation définitive.

Réponds exclusivement en français.
````

### Message du 2026-12-10 18:19 (UTC)

````text
CONTRÔLE QUALITÉ PHASE 6 — DERNIÈRES CORRECTIONS

Nous approuvons les corrections réalisées et les résultats des 509 assertions.

Avant de commencer la phase 7, termine les points suivants.

1. DataStore

Je t’autorise à tester le véritable DataStore Roblox dans une expérience privée de test séparée du jeu principal.

Active Enable Studio Access to API Services uniquement dans cette expérience de test.

Vérifie :

* Sauvegarde réelle.
* Déconnexion et reconnexion.
* Redémarrage du serveur.
* Conservation des dragons.
* Conservation des mutations et améliorations.
* Incubation hors connexion.
* Revenus hors connexion.
* Protection contre les duplications.
* Verrouillage entre deux serveurs réels.
* Gestion des erreurs de sauvegarde.
* Récupération après une fermeture inattendue du serveur.

Ne modifie pas les données du jeu principal.

2. Économie

Nous choisissons provisoirement le multiplicateur minimal ×1,15.

Vérifie également le coût du premier Rebirth : il était prévu à 15 000 pièces, mais ton nouveau tableau indique 150 000.

Corrige cette incohérence et conserve une progression initiale accessible.

Les valeurs économiques devront rester facilement modifiables lorsque toutes les fonctionnalités seront intégrées.

3. Cahier des charges original

Je vais te retransmettre le prompt maître original contenant les 37 sections.

Crée un fichier CAHIER_DES_CHARGES_ORIGINAL.md et conserve-le intégralement.

Compare-le avec GAME_DESIGN.md et DECISIONS.md.

Identifie toutes les fonctionnalités manquantes, modifiées ou oubliées.

Ne supprime aucune décision validée.

4. Validation

Relance les vérifications automatiques, synchronise GitHub et présente les résultats du véritable DataStore.

Ne commence pas encore la phase 7.

Réponds exclusivement en français.
````
