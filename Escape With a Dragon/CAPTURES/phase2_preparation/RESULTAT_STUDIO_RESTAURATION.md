# Studio : vérification de la place privée et test réel de restauration du .rbxl (2026-12-15)

Ces vérifications ont été faites avec l'autorisation de l'utilisateur d'ouvrir Studio. La campagne de simulations a été
mise en pause pendant ce temps, pour éviter de manquer de mémoire : il restait 991 Mo libres.

## 1. Place privée (106636963352161) : les corrections n'étaient PAS perdues
- **Version trouvée.** La place était en **v185**, et non en v181. Comme c'est une place **Team Create**, Studio
  conserve les modifications au fil de l'eau : les reports faits avant la panne du 14 décembre avaient été conservés.
  **Le rapport précédent (« reports perdus, place encore en v181 ») était donc faux, et il est corrigé.**
- **Comparaison avec le dépôt.** Les 125 scripts de code de la place ont été comparés au dépôt, commentaires et
  espaces mis à part. Ils sont **tous identiques**, y compris les 4 scripts corrigés (ProgressionInfo, RisqueOeuf,
  Ameliorations, StudioTestHook). **Studio et GitHub sont synchronisés.**
- **Scripts de report.** Ceux préparés dans `tools/report_v181/` ont correctement **refusé d'écrire**, car les scripts
  n'étaient pas en version v181. Ils ne servent plus.
- **Tests réels**, profil vierge « Phase2_v185_a » : **18 sur 18 réussis**.
  - Nuit avec un œuf porté : 6 tests.
  - Capture à pied : 4 tests.
  - Monture : 8 tests. Vitesse en selle 24,3, avec l'œuf 19,26.
- **Aide de progression et indicateur de risque**, côté joueur, avec la vraie configuration (profil F4, gardien 14
  +1,5 par biome) : **1 548 essais, 0 désaccord**.
- **Enregistrement.** Le profil de test a été retiré, puis la place enregistrée en **v186**, avec un contenu identique.
  Cela évite une fenêtre de confirmation à la fermeture.

## 2. Restauration réelle de la sauvegarde .rbxl v181
- **Fichier testé.** Une **copie** de `EWAD_place_privee_v181.rbxl`, avec la même empreinte SHA-256 `0216953847…`.
  L'original n'a jamais été ouvert et son empreinte est vérifiée intacte après le test.
- **Ouverture.** La copie s'ouvre dans Studio sans erreur.
- **Contenu, comparé à la place cloud :**
  - les nombres d'objets sont identiques dans les cinq services (Workspace 94, ReplicatedStorage 6 637,
    ServerScriptService 43, ServerStorage 2 448, StarterPlayer 55) ;
  - les MeshParts aussi (ReplicatedStorage 525, ServerStorage 2 207) ;
  - sur 125 scripts, **121 sont identiques**, et seuls les 4 scripts corrigés après la v181 diffèrent, ce qui est
    attendu.
- **Démarrage en Play.** Le monde se construit (8 977 objets) et le joueur apparaît. Mais **le serveur ne termine pas
  son démarrage** : le message « serveur prêt » n'apparaît pas et le profil n'est pas chargé.
  - **Cause, mesurée :** `MessagingService:SubscribeAsync` (dans `AdminService.start`) reste bloqué au-delà de 8 s
    dans un fichier local, qui n'est rattaché à aucune place (PlaceId 0). Il est appelé dans un `pcall`, mais sans
    `task.spawn`. Les services suivants et `DataService.start()` ne démarrent donc jamais.
  - **Conséquence pour la restauration :** le fichier `.rbxl` contient bien tout le jeu. Pour le faire tourner, il faut
    soit le **republier sur la place privée**, soit **corriger ce blocage**.
  - **Correction proposée, non appliquée, en attente d'accord :** lancer l'abonnement dans un `task.spawn`. C'est une
    ligne dans `AdminService`. Elle protège aussi le jeu publié si MessagingService venait à ne pas répondre.
- **Après le test.** Le profil de test a été retiré et la copie enregistrée. Seule la copie de test a été modifiée.

## 3. Point ouvert : la ressource `203785492`
La console affiche 6 fois « ContentId rbxassetid://203785492 failed: Asset type does not match ». Cette ressource
n'est référencée **nulle part** dans la place : ni dans les propriétés des objets, ni dans le code, côté serveur comme
côté joueur. Elle vient probablement de Studio lui-même ou d'un module intégré. Elle est sans effet visible sur le jeu.
