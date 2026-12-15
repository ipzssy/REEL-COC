# Contrôle qualité phase 2, intégration V2 : rapport (2026-12-15)

Consigne : `CQ_INTEGRATION_V2_INSTRUCTIONS.md`. Place privée 106636963352161 synchronisée et enregistrée (**v202**).
Profil d'essai `ESSAI_phase2integ` (jamais la sauvegarde personnelle), attribut retiré à la fin. Rien de publié,
rien acheté, phase 3 non commencée, aucun autre menu modifié.

**Toutes les mesures ont été faites avec Studio EN ARRIÈRE-PLAN** (pas d'autorisation de le mettre au premier plan
dans cette séance) : le monde apparaît noir sur les captures et les images par seconde ne sont pas représentatives.

## 1. Fidélité aux maquettes V2
- **115 ressources originales** exportées des maquettes (`tools/maquettes_v2/exporter.mjs`) et envoyées comme images
  du compte créateur : 36 icônes, 12 emblèmes, 12 cadres de rareté, cimiers, panneaux, coins, boutons en relief,
  plaque, 13 rubans. Table : `src/ReplicatedStorage/Shared/Config/InterfaceV2.luau`. Images redimensionnables par
  tranches (9-slice), sans déformation.
- Grand Ciel n'est pas recoloré. Les écailles blanches sont retirées.
- Corrigé pendant le contrôle : boutons en relief sans texte et plaque d'argent vide. Les images passaient
  au-dessus du texte : elles sont maintenant placées dessous.
- **Écart restant :** le ruban titre est aligné à gauche et non centré comme dans les maquettes.

## 2. HUD
Accueil et Sauvage conservés en relief ; plaque d'argent V2 avec son montant ; pastille « Lézards débordés »
compacte. Capture : `studio/cq2_hud.jpg` (monde noir : arrière-plan).

## 3. Inventaire (Antre)
- Aperçu 3D : ViewportFrame opaque, modèle chargé (61 pièces), image de secours, glisser pour tourner.
- Compteurs : « 2 / 2 posés », « 201 dragons », « 93 / 93 espèces », « n favori(s) ». Le compteur a été raccourci
  (« posés »), car il recouvrait le filtre « Favoris ».
- Alpha Draconis : la fiche affiche maintenant « Mutation Spectral · Élément Cosmos · Famille Astral ». Il n'y a pas
  d'incohérence : « Spectral » est la mutation, « Astral » la famille.
- **Capacité :** le jeu n'a **aucune limite d'inventaire**. Les « 202 » étaient le nombre de dragons donnés au profil
  d'essai (201 dragons ; le compteur interne `nextUid` vaut 203). Ce n'était pas une capacité de 200.

## 4. « Équiper les meilleurs » (essais réels, serveur vérifié)
| Essai | Résultat |
|---|---|
| Puissance | « 1 dragon équipé, 1 retiré » |
| Général (clic réel dans la fenêtre) | « 1 dragon équipé, 1 retiré » : Alpha en 1, Dragon Oublié en 2 |
| Production | « 1 dragon équipé, 1 retiré » : retour à 358 M/min |
| Vitesse et Puissance avec Omega en favori | « Tes meilleurs dragons sont déjà posés » : favori conservé |
| Emplacement vidé + compagnon sur Alpha n° 42, puis Production | « 1 dragon équipé » ; le compagnon n'est **pas** posé |
- Aucun dragon n'est supprimé ; l'état a été restauré (favori retiré, rôle retiré).
- Le message apparaît maintenant **même menu ouvert** (genre « Équipement »), dans la bande libre à gauche.
- Monture : non testée séparément (même règle que le compagnon dans `MeilleursDragons`, couverte par les tests Lune).
- Inventaire plein : sans objet (aucune limite).

## 5. Performances de l'Antre (Studio en arrière-plan)
| Dragons | Première image | Cartes construites | Mémoire |
|---|---|---|---|
| 10 | 308 ms | 10 | 384 Mo |
| 50 | 389 ms | 36 | 410 Mo |
| 100 | 424 ms | 36 | 367 Mo |
| 200 | 285 ms | 36 | 381 Mo |
| 201 (après correctif) | 402 ms | 36 | 397 Mo |
- Grille à la demande : seules les cartes visibles sont construites, puis 6 au plus par image au défilement.
- Défilement de 200 dragons : pire image **221 ms → 84 ms** après correctif ; 90 cartes au plus en mémoire.
- Recherche : 18 à 167 ms ; la plus lente survient quand le dragon choisi est caché (l'écran est reconstruit).
- Ensuite environ 55 à 60 images par seconde, valeur NON représentative (arrière-plan).

## 6. Forge (essais réels)
- ×1 : Vitesse 10 → 11, argent débité, carte et conseil mis à jour.
- ×5 : fenêtre de confirmation avec avant → après et coût total (695 K) ; Vitesse 11 → 16 vérifiée côté serveur.
- ×10 et Max : chaque carte affiche « +n » et le coût des niveaux abordables ; le bouton est grisé avec un cadenas
  s'il manque de l'argent ; « Stations de Roll » plafonnée à +4.
- Chaque carte : niveau / maximum, valeur actuelle → après, effet, coût. « Détails » ouvre les calculs.
- Conseil reformulé : « Conseil : encore 2 niveaux de Vitesse du joueur pour atteindre le biome 11 avec un œuf
  Moyen. » (l'ancienne phrase confondait la Vitesse du joueur et celle des lézards).
- Captures : `studio/cq2_forge_*.jpg`.

## 7. Notifications
Gestionnaire central (`Notifs.luau`) : placement selon le menu ouvert, jamais sur un bouton, un prix ou un titre ;
les messages répétés sont comptés (« × n ») au lieu d'être empilés. Les informations attendent la fermeture du menu ;
les réponses aux actions du joueur (argent, récompense, succès, erreur, équipement) s'affichent tout de suite.

## 8. Animations et sons
- **6 sons d'interface ORIGINAUX**, synthétisés de zéro (`tools/synth_ui_sounds.py`, aucun échantillon ni licence
  tierce) : clic, refus, ouverture, fermeture, enclume, équipement. Envoyés comme ressources audio du compte créateur.
  Ils sont branchés sur le groupe « Effets » (volume réglable) et limités à 8 par seconde.
- Vérifié en jeu : chaque son se déclenche au bon moment et se charge (durées 0,09 à 0,45 s). Lors du premier essai,
  ils n'étaient pas encore chargés car la modération de Roblox était en cours. Je ne les ai **pas entendus** :
  il faut les écouter.
- Animations : ouverture (montée + échelle, `Back Out`), fermeture rapide, survol et appui des boutons. Le réglage
  « Réduire les animations » existe déjà et supprime les mouvements (Kit, fenêtres, aperçu 3D).
- **Non fait :** secousse d'un bouton indisponible, sons propres à chaque menu, étincelles de la Forge. Prévu par
  `ANIMATIONS_ET_SONS.md`, non intégré.
- **Avertissement 203785492 non résolu :** « Asset type does not match requested type » au lancement. Cet
  identifiant n'est ni dans le dépôt ni dans aucune propriété des instances (client et serveur). Origine probable :
  un plugin de Studio ou un script interne de Roblox. Sans effet sur le jeu.

## 9. Résolutions, appareils, performances
**Non fait dans ce contrôle.** Les captures à 1920×1080, 1366×768, 844×390, petit téléphone, tablette et manette, ainsi
que les mesures d'images par seconde avec le monde visible, demandent de mettre Studio au premier plan. Le contrôle
précédent avait vérifié ces formats uniquement par émulation. Aucun appareil physique n'a été testé.

## 10. Économie
La configuration **C n'est PAS appliquée** : elle n'existe que dans le simulateur `tools/analyse_cq_eco.luau`.
Configuration active : `GameConfig.Balance.Active = "F4"`. Aucun prix n'a été modifié.

## 11. Différences entre Studio et le dépôt
- `StudioTestHook` : la version de Studio diffère de celle du dépôt (commentaires). Seule la commande
  `limiterDragons` (outil de mesure, clé d'essai uniquement) a été insérée.
- Tous les fichiers du jeu modifiés ont été vérifiés par somme de contrôle entre Studio et le dépôt.
