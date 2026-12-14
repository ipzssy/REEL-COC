# Refonte globale V2 — Phase 0 : audit, problèmes, dépendances et plan (2026-12-14)

Consigne : `REFONTE_V2_INSTRUCTIONS.md`. **Aucune modification du jeu n'a été faite pendant cette phase.**
Point de restauration : tag Git `refonte-v2-point-de-restauration` (commit 6e61818, envoyé sur GitHub) = état
« CQ V10 final » ; place privée de test enregistrée en **version 157** (106636963352161). Jeu principal
(106866125914148) jamais modifié. Sauvegardes : seules des clés d'essai `ESSAI_*` ont servi ; aucun vrai joueur.

Sources relues : PROGRESS, DECISIONS, GAME_DESIGN, CAHIER_DES_CHARGES_ORIGINAL, PLAN_DEVELOPPEMENT, ECONOMY,
ECONOMIE_F4_ANALYSE, consignes CQ V5 à V10, rapports des phases 7-8 et CQ V9-V10, catalogues JSON, et le code
(environ 38 300 lignes de Luau, 24 fichiers de tests Lune, 31 scripts Blender). Inventaire du code fait par lecture
directe ; trois points revérifiés à la main (jeux d'animations, boutique, nombre de « PROVISOIRE »).

---

## 1. État actuel en une page

| Domaine | Ce qui existe et a été testé dans Roblox | Statut |
|---|---|---|
| Boucle principale | dragons → vortex → orbe → collecteur → lézards → vente ; sac de 15 ; Roll gratuit cadencé | Fonctionne, validée (phases 3-6) |
| Économie | 8 améliorations du panneau, 2 améliorations par dragon, emplacements 2 → 21, Rebirth dégressif (25 000 puis ×1,15 au plancher), hors ligne 60 % / 12 h, amis +15 % max, profil F4 | **Provisoire** ; F4 révèle un défaut (§3.1) |
| Catalogue | 93 dragons, 12 raretés, 12 familles, 8 mutations, 7 fusions, 7 fioles, 60 lézards | Données complètes, toutes marquées PROVISOIRE |
| Modèles 3D | 93 dragons et 60 lézards générés par Blender (scripts procéduraux), 12 gardiens sculptés V5 | Validés « avec réserves » / provisoirement |
| Animations | Vraies animations Blender pour **6 familles de dragons sur 12** et **4 familles de lézards sur 12** ; les autres sont **figées** ; gardiens animés par code, pattes recalées au sol | **Insuffisant** pour la V2 |
| Œufs et poursuites | 36 nids, 5 tailles, poids, force, vitesse, 1 gardien par voleur jusqu'au village, capture, anti-téléportation par remote | Fonctionne ; **équilibrage défaillant** (§3.1) |
| Éclosion | cinématique en 11 temps, 4 paliers par rareté, bouton Passer, sons synthétisés | Vue en jeu en phase 8 ; en-tête du fichier encore « non testé » ; particules sans texture |
| Monde | village, 4 bases, 12 biomes en ligne ; décor Blender final sur les biomes 1-9 ; biomes 10-12 en ancien décor | 1-9 validés provisoirement ; 10-12 interdits jusqu'ici |
| Bases | 4 bases, 21 perchoirs, évolution visuelle par Rebirth, vortex à 12 stades | Validées (CQ V5) ; aucune apparence au choix |
| Rebirth | coût, multiplicateur +0,5, conservation (dragons, lézards, améliorations), 12 stades de vortex | Fonctionne ; **aucune cinématique** |
| Jour / nuit | 5 min / 1 min, production ×2, incubation ×2, barrière la nuit | Fonctionne |
| Tutoriel | 16 étapes **linéaires**, pause, passer, reprise, rattrapage ; ne verrouille aucune fonction | Validé (phase 8), 3 défauts corrigés au CQ V10 |
| Interfaces | 16 écrans « Grand Ciel » (panneaux clairs), HUD PC / téléphone, réglages en 5 pages, sélection à la manette | Validées avec réserves ; **style à refaire** selon la V2 |
| Montures, fusion, entraînement, explorateurs, admin | tout intégré et testé (32 commandes admin, rôles, journal) | Provisoire, fonctionne |
| Classements | 4 panneaux au village : top 5 des joueurs **présents** seulement | Incomplet |
| Audio | 9 ambiances de biome, bruitages (gardiens, éclosion, fusion), 2 volumes (ambiance, effets) | Partiel : **aucune musique** |
| Optimisation | 4 niveaux graphiques + auto, LOD du décor, streaming, 60 FPS mesurés avec 4 bases pleines (Ultra : 50) | Bon sur PC ; appareils réels non testés |
| Sauvegarde | DataStore, verrou de session, sauvegarde auto 60 s, fermeture propre, profils d'essai | Testée ; **pas de migration versionnée** |

## 2. Ce que demande la V2 face à l'existant

| § | Exigence V2 | Existant | Écart |
|---|---|---|---|
| 4-5 | Économie simulée avant les prix, tous les revenus | Simulateur F4 (11 profils × 100 graines) | Arène, apparences, collection, panneaux à intégrer ; défaut de poursuite à corriger d'abord |
| 6 | Assistance contextuelle, 3 niveaux, grimoire, rien d'obligatoire | Tutoriel linéaire de 16 étapes | **Refonte** (la logique des faits et sauvegardes est réutilisable) |
| 7 | Direction artistique médiévale fantastique riche | Biomes 1-9 Blender ; village et bases plus simples | Village, bases, biomes 10-12 à faire ; 1-9 à enrichir |
| 8 | Interfaces médiévales, une matière par menu, manette complète | « Grand Ciel » clair et uniforme | **Refonte visuelle** de 16 écrans + HUD ; navigation manette à compléter |
| 9 | Panneaux d'amélioration physiques (13 types) | 1 panneau qui ouvre le menu | **Nouveau** |
| 10 | 12 raretés, familles, mutations visibles | Conforme | Silhouettes et matériaux propres aux raretés hautes à renforcer |
| 11 | ~25 animations par morphologie, sans glissement | 7 états pour 6 familles ; 6 familles figées ; pas d'IK des pattes | **Chantier principal** |
| 12 | Personnalité, caresser, renommer, traînées | Absent | **Nouveau** |
| 13 | Lézards et gardiens animés de qualité | 4 familles de lézards animées sur 12 | **Gros chantier** |
| 14 | Récolte satisfaisante, collecteurs intégrés | Fonctionne ; vente peu spectaculaire | Animations, sons, pièces animées |
| 15 | Équiper les meilleurs, favoris, tris, recherche | Cadenas, tri et recherche dans l'écran Dragons | Équipement automatique et favoris **nouveaux** |
| 16 | Éclosion spectaculaire avec vrais modèles | Cinématique en 11 temps | À enrichir (particules texturées, sons uniques) après les animations |
| 17 | Poursuite : musique, danger lisible, évasion mathématiquement juste | Poursuite sans musique ; règle hors biome défaillante | **Correction de règle** + habillage |
| 18 | 12 biomes reliés, secrets, particularités légères | 9 biomes décorés ; aucun secret | Biomes 10-12, secrets, particularités |
| 19 | Catalogue d'apparences de base modifiant l'architecture | Évolution par Rebirth seulement | **Nouveau** (base à rendre modulaire) |
| 20 | Cinématique de Rebirth, 12 identités | Vortex à 12 stades | **Nouveau** |
| 21 | Jour / nuit conforme, ambiances nocturnes | Conforme | Ambiances nocturnes par biome, repos des créatures |
| 22 | Grotte du Dragon oublié + secrets | Absent | **Nouveau** |
| 23-24 | Arène 1 contre 1, médailles, rangs, classements utiles | Absent ; classements des présents seulement | **Nouveau** (le plus gros système neuf) |
| 25-26 | Social, événements | Visite des bases à pied ; événements prévus (Chute Céleste) non faits | Plus tard (phase 7) |
| 27 | Boutique transparente, pack fixe | Absente (traces orphelines dans la sauvegarde) | Maquettes en phase 2, achats après validation |
| 28 | Index complet (7 catégories) | Index dragons, lézards, mutations | Fusions, apparences, secrets, trophées |
| 29 | Musique + 4 volumes séparés | 9 ambiances, 2 volumes | Musiques, volumes musique et créatures |
| 30 | Multiplateforme mesuré | PC mesuré ; téléphone et console non | Mesures réelles hors de ma portée (§6) |
| 31 | Mode cinématique développeur | Commandes admin + `CINEMATIC_STUDIO.md` (document seulement) | **Nouveau** (outil) |
| 32 | Tests sans admin, vrais joueurs | Profils neufs testés par moi | Vrais nouveaux joueurs : à organiser par toi |

## 3. Problèmes du projet actuel (par gravité)

### 3.1 Bloquants pour l'économie
1. **Poursuite déséquilibrée** (calculée au CQ V10, non encore vue en jeu) : hors de son biome, le gardien est plafonné
   à 0,9 × la vitesse du joueur **sans œuf** (`EggService.luau:919`). Un petit œuf ralentit à peine ; le nid éloigné
   (152 studs) donne assez d'avance ; un joueur sans aucune amélioration vole donc au biome 12 dès la première heure.
   Conséquence : 16 Rebirth en 10 h, force et vitesse inutiles, **toutes les simulations F4 actuelles sont faussées**.
2. Deux règles d'accès aux biomes cohabitent dans le simulateur (ancienne règle « vitesse ≥ 90 % du gardien » et
   poursuite calculée) : résultats contradictoires.
3. Les 100 graines d'un profil donnent presque le même résultat : le modèle a trop peu de hasard pour mesurer les
   écarts entre joueurs.
4. Profils d'équilibrage doublés (Ancien et F4), une valeur codée en dur (0,12 dans `Economy.orbValue`).

### 3.2 Qualité visible (ce qui donne l'impression de prototype)
5. Six familles de dragons et huit familles de lézards **sans aucune animation** ; les autres n'ont que 7 états ;
   aucune pose des pattes sur le terrain (risque de glissement).
6. Interfaces claires et uniformes, loin de l'identité médiévale demandée ; aucune icône de l'onglet Son distincte.
7. Village et bases plus simples que les biomes 1-9 ; biomes 10-12 encore en ancien décor.
8. Vente et récolte peu gratifiantes ; aucune musique ; éclosion sans textures de particules.

### 3.3 Conception
9. Tutoriel linéaire : il impose un ordre et une bulle ; contraire à la V2 (aucun ordre obligatoire).
10. Classements limités aux joueurs présents ; pas de classement global (OrderedDataStore).
11. Aucune activité de fin de partie autre que le Rebirth (décision CQ V9 : « de nouvelles activités plutôt qu'une
    hausse des prix » ; l'arène y répond).

### 3.4 Technique
12. Sauvegarde en schéma 1 sans migration versionnée : à corriger **avant** d'ajouter des données (apparences,
    médailles, favoris, connaissances, secrets).
13. Aucun contrôle serveur de la position ou de la vitesse (vitesse truquée ou téléportation hors remote possibles).
14. Fichiers géants (WorldBuilder 2 024 lignes, Hud 1 185, EggService 1 085, GuardianFx 1 089) : à découper
    progressivement quand on les touche, pas en une fois.
15. Double système de décor (Monde9 + ancien WorldBuilder) ; décors archivés dans la place.
16. Les modèles 3D vivent dans la place (`ReplicatedStorage.Assets`), pas dans le dépôt : sans la place, le jeu
    retombe sur des primitives. Point de restauration réel = tag Git **et** version 157 de la place.
17. Traces orphelines : `receipts` et un `PurchaseService` inexistant, `seasonXp` inutilisé, 3 commandes admin
    seulement prévues.
18. 78 valeurs marquées PROVISOIRE dans le code.

## 4. Contradictions avec des décisions déjà validées (arbitrage nécessaire)
| # | Décision validée | Ce que demande la V2 | Ma proposition |
|---|---|---|---|
| A | Phase 8 : direction « Grand Ciel » (panneaux clairs) validée | Interfaces médiévales, une matière par menu | La V2 remplace « Grand Ciel » ; l'ancienne version reste dans Git |
| B | Phase 8 : tutoriel de 16 étapes, ordre validé | Assistance contextuelle sans ordre | Garder la logique (faits, sauvegarde, rattrapage, Roll Commun garanti, œuf à 30 s) et retirer l'ordre imposé |
| C | CQ V9-V10 : biomes 10-12 et phase 10 (boutique) interdits | Phases 5 (biomes) et 2 (maquettes de boutique) | Biomes 10-12 en phase 5 ; boutique en maquettes seulement, achats réels après validation du jeu principal |
| D | PLAN_DEVELOPPEMENT : Admin, Chute Céleste, saisons et Noël | Événements en phase 7 seulement | Les reporter en phase 7 ; l'Admin existant est conservé |
| E | F4 « conservée provisoirement, aucune valeur modifiée sans validation » | Refonte complète de l'économie | Phase 1 : je propose des valeurs simulées, rien n'est appliqué sans ton accord |
| F | Améliorations du panneau conservées au Rebirth | Afficher clairement conservé / réinitialisé | Inchangé, affiché avant confirmation |

## 5. Dépendances entre les fonctionnalités
```
Sauvegarde versionnée (schéma 2) ──► tout ce qui ajoute des données (connaissances, favoris, apparences, médailles, secrets)
Règle de poursuite corrigée ──► simulations justes ──► prix ──► panneaux physiques, boutique, récompenses d'arène
Modèle de statistiques des dragons (production, vitesse, force, combat) ──► équipement automatique ──► arène
Direction artistique (maquettes phase 2) ──► interfaces, panneaux, village, bases, apparences
Animations par famille (phase 3) ──► éclosion, Rebirth, montures, arène, personnalité, mode cinématique
Base modulaire (pièces remplaçables) ──► apparences de base ──► Rebirth spectaculaire (base transformée)
Village refait ──► Grotte du Dragon oublié, colisée de l'arène
Arène (statistiques + animations + interfaces) ──► médailles ──► classements de combat
Audio (phase 8) se branche sur les événements déjà émis par chaque système (prévu dès leur écriture)
```
Conséquence : l'ordre des phases 1 à 6 de la V2 est le bon. Deux exceptions, que je propose :
- définir dès la **phase 1** le schéma des statistiques de combat (sans arène), pour que l'équipement automatique et
  l'économie en tiennent compte ;
- prévoir dès la **phase 1** les emplacements de bonus (apparences, collection, arène) à 0 %, réglés ensuite.

## 6. Limites honnêtes de mes outils (à connaître avant de valider le plan)
- **Appareils** : je n'ai ni téléphone, ni tablette, ni console, ni manette. Je teste la taille d'écran et la logique ;
  les mesures réelles et la manette devront être faites par toi (protocole écrit fourni).
- **Vrais nouveaux joueurs** : je ne peux pas en recruter. Je fournirai une fiche d'observation à remplir.
- **Multijoueur réel** : Studio ne simule qu'un vrai client et des joueurs factices ; un test à 4 comptes réels est
  nécessaire avant la validation finale.
- **Animations** : je les crée par scripts Blender (squelettes et poses calculées), sans capture de mouvement ni
  animateur. Je peux viser la qualité demandée famille par famille, mais **c'est le plus gros risque de qualité** du
  projet ; je propose de valider d'abord une famille complète (~25 animations) avant de généraliser.
- **Musique** : je ne compose pas de vraie musique orchestrale. Options sans dépense : sons de la bibliothèque Roblox
  dont les droits sont vérifiés, ou musique générée par un outil gratuit à usage commercial prouvé. À décider en
  phase 8.
- **PC de 8 Go** : Studio sature sur les grosses scènes ; travail par zone et mesures à chaque étape.
- **Écran** : chaque séance Studio au premier plan demande ton accord ; sans lui, je n'ai pas de preuves à l'image.
- Tripo : crédits gratuits seulement, droits commerciaux non confirmés : je ne l'utilise pas pour des éléments finaux.

## 7. Plan détaillé de la refonte

Règle commune à chaque phase : maquettes avant intégration majeure ; place privée seulement ; tests Lune + essais
dans Roblox ; captures et vidéos Studio ; rapport selon §34 ; commit + tag par phase ; **arrêt et attente de ta
validation et de celle de ChatGPT**. Rien n'est publié.

### Phase 1 — Fondations (économie, sauvegardes, assistance)
1. Sauvegarde schéma 2 : migrations versionnées et testées, ancienne sauvegarde relue sans perte ; contrôle serveur
   de la vitesse et des positions (signalement, pas de sanction automatique au départ).
2. Poursuite : **vérifier d'abord le défaut dans Roblox** (profil neuf, nid éloigné, petit œuf), puis proposer 2-3
   corrections simulées (ex. plafond hors biome basé sur la vitesse avec œuf). Aucune valeur appliquée sans accord.
3. Simulateur unifié : une seule règle d'accès, plus de hasard réaliste, tous les revenus (y compris les bonus futurs
   à 0 %), profils gratuit / occasionnel / expérimenté. Tableau économique complet (chaque prix vs revenu au moment
   de l'achat), stagnations, améliorations inutiles, inflation. Tu valides les valeurs avant application.
4. Assistance contextuelle (logique + affichage simple provisoire) : connaissances sauvegardées, une indication à la
   fois, 3 niveaux, désactivation, silence pendant poursuite et vol ; reprise de ce qui marche dans le tutoriel actuel.
5. Schéma des statistiques de dragon (production, vitesse, force, combat) pour l'équipement auto et l'arène.
**Preuves** : 5 profils neufs sans admin, simulations, migration testée sur des copies de sauvegardes d'essai.

### Phase 2 — Direction artistique et interfaces (maquettes d'abord)
1. Planche d'identité : matières, palette, typographie, icônes, cadres par menu (boutique, dragons, lézards, œufs,
   inventaire, index, Rebirth, forge, catalogue royal, arène), animations de boutons, bruitages d'interface.
2. Maquettes PC, téléphone, tablette, console du HUD, de 10 menus, du grimoire d'aide et des panneaux physiques.
3. **Validation des maquettes**, puis intégration : nouveau socle d'interface, navigation manette complète
   (GamepadService, ordre de sélection), zones tactiles, réduction des effets, 4 volumes sonores.
4. Panneaux physiques d'amélioration dans les bases (13 types) avec achat direct et alternative dans le menu.

### Phase 3 — Créatures
1. Prototype d'**une** famille de dragons complète (~25 animations, pattes posées par IK, désynchronisation) →
   validation → généralisation aux 12 familles, puis aux lézards et à la mise à niveau des gardiens.
2. Différenciation des raretés hautes (silhouette, matériaux, effets) et des mutations.
3. Personnalité légère (réactions au propriétaire, caresser, renommer, rugissements par espèce, traînées).
4. Équipement automatique, favoris, tris, recherche.

### Phase 4 — Expérience principale
Production et récolte (collecteurs intégrés, vente gratifiante, moins de lumières), poursuites (musique dynamique,
danger lisible, célébration, règle corrigée), éclosions avec les nouveaux modèles et animations, montures.

### Phase 5 — Monde et bases
Village refait, base modulaire, catalogue d'apparences (9 thèmes, aperçu 3D, conservées au Rebirth), cinématique
de Rebirth (12 identités), biomes 10-12 et enrichissement des 1-9, ambiances nocturnes, Grotte du Dragon oublié et
premiers secrets.

### Phase 6 — Arène
Colisée, duel 1 contre 1 seulement, statistiques et capacités, commandes simples sur tous les appareils,
matchmaking, médailles et récompenses déterminées, rangs Bronze → Maître primordial, classements globaux.
Aucune perte en cas de défaite, aucun pari.

### Phase 7 — Activités complémentaires (après validation du jeu principal)
Événements (Chute Céleste en premier), boss coopératifs, courses, saisons et Noël, social.

### Phase 8 — Audio et optimisation
Musiques, bruitages synchronisés, mixage ; mesures PC + protocole appareils réels ; 4 bases pleines avec joueurs.

### Phase 9 — Validation finale
Tests complets du §32, sécurité, sauvegardes, boutique réelle (si validée), mode cinématique et supports
promotionnels (aucune publication sans accord).

## 8. Décisions que j'attends de toi avant la phase 1
1. Accord pour remplacer la direction « Grand Ciel » et le tutoriel linéaire (contradictions A et B).
2. Accord pour vérifier le défaut de poursuite dans Studio en début de phase 1 (Studio au premier plan ~15 min).
3. Accord sur les deux ajouts à la phase 1 (statistiques de combat, emplacements de bonus à 0 %).
4. Accord sur la méthode des animations : une famille prototype validée avant les 11 autres.
