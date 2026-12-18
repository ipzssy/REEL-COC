# Intégration finale et accès testeurs — préparation (2026-12-18, en arrière-plan)

Rien n'a été fait sur la place principale (106866125914148) : chaque étape ci-dessous attend l'accord du propriétaire.
Rien n'est publié.

## 1. Ce qui compose la version candidate
| Élément | Source | Transport vers la place principale |
|---|---|---|
| Code (178 scripts) + catalogues JSON | dépôt, tag `v1-candidate-def` | Rojo (`rojo serve` + plugin) ou `rojo build` |
| `ReplicatedStorage/Assets` (6 642 objets : dragons, lézards, gardiens, décor, effets) | **place privée seulement** | copier depuis la place privée (voir §2) |
| `ServerStorage/Monde9Meshes` (602 objets, maillages des 9 biomes refaits) | **place privée seulement** | idem |
| Monde, bases, Colisée | construits par les scripts au démarrage | rien à copier |
| `ServerStorage/ArchivesGardiens`, `ArchivesMonde9`, `EssaisMCP`, `Workspace/ComparatifTripo` | essais et archives | **ne pas copier** (aucun script ne les utilise) |

Contrôle du 2026-12-18 : les 178 scripts de la place privée sont identiques au dépôt (empreintes comparées) ; le seul écart
trouvé (catalogue des dragons : Brindeflamme `saddleCompatible` resté à `false` dans Studio depuis la V256) a été corrigé.
Les 223 ressources citées par le code existent sur Roblox (192 images, 31 sons ; l'id `0` d'Ambiance veut dire « aucun son »).

## 2. Intégration (à faire par le propriétaire, ou par Claude avec accord et Studio affichable)
1. Ouvrir la place principale dans Studio et l'**enregistrer telle quelle** (point de retour dans son historique).
2. Dans la place privée : sélectionner `ReplicatedStorage/Assets` et `ServerStorage/Monde9Meshes`, clic droit >
   « Enregistrer dans un fichier » (.rbxm, hors du dépôt), puis dans la place principale : insérer ces fichiers au même
   endroit (remplacer d'éventuels dossiers du même nom après les avoir renommés `_ancien`).
3. Synchroniser le code du tag `v1-candidate-def` par Rojo.
4. Paramètres de l'expérience principale : « Autoriser l'accès Studio aux services API » activé pour les essais
   (DataStore), et vérifier que l'expérience reste **privée** tant que la publication n'est pas décidée.
5. Essai en Play avec un profil d'essai (`ProfilVierge`), jamais `P_<UserId>` ; puis enregistrer.
6. Publication : uniquement sur ordre écrit du propriétaire.
7. Retour arrière : Historique des versions > version de l'étape 1 > Restaurer.

Sauvegardes des joueurs : magasin `EWAD_Profiles_v1`, inchangé ; écritures par `UpdateAsync` avec verrou de session,
sauvegarde à la fermeture (`BindToClose`), aucune réécriture d'une sauvegarde d'une version plus récente, migration
sans suppression de dragon (tests `data`, `profileschema`, `migration_emplacements`, `offline`, `recuperation` verts).
Les profils d'essai et le crochet de test ne fonctionnent que dans Studio ; les commandes de test d'administration
seulement dans la place privée (`AdminRoles.TestPlaces`, le jeu principal n'y figure pas).

## 3. Accès testeurs (recommandé : place privée, sans publication)
- La place privée (106636963352161) reste le terrain d'essai : les sauvegardes y sont séparées du jeu principal
  (univers 10783922406, contre 10783330512 pour le jeu principal : DataStores séparés, vérifié).
- Donner l'accès : Creator Hub > expérience de test > Collaborateurs (ou partage de l'expérience privée avec des comptes
  précis). Action du propriétaire : Claude ne gère pas les comptes.
- Rôle en jeu : ajouter l'UserId du testeur dans `AdminRoles.Team` uniquement s'il doit utiliser le panneau
  d'administration (sinon rien à faire).
- À faire tester en priorité : vrais téléphones (HUD et menus), 4 joueurs réels, Arène à 2 joueurs, Renaissance,
  sauvegarde après déconnexion.

## 4. Réserves connues (non bloquantes)
- `PreviewRebirth` et `GetCatalogOdds` (fonctions client -> serveur en lecture seule) ne passent pas par `Guard`
  (Guard ne gère que les événements) ; elles valident leurs arguments et ne modifient rien. À protéger par une limite
  de fréquence lors d'une prochaine correction testée en jeu.
- Captures du HUD (PC avec décor, téléphone) avec les icônes V4 : attendent que Studio puisse être affiché.
- Médailles et Récompenses (icônes V4) : prêtes, sans emplacement dans l'interface.
