# ARCHITECTURE.md

## Arborescence
```
default.project.json          Rojo : mappe src/ + les JSON à la racine (→ ModuleScripts sous Shared/Data)
src/ReplicatedStorage/Shared/
  Config/GameConfig.luau      toutes les valeurs d'équilibrage (PROVISOIRE marqué)
  Config/Layout.luau          plan de la carte partagé serveur/client
  Logic/                      logique PURE testée par Lune : Economy, DayNight, Incubation, OfflineProgress, WeightedRoll, RateLimiter
  Catalog.luau                index des catalogues JSON
  Net.luau                    déclaration unique des remotes
  Util/Build.luau, ModelFactory.luau
src/ServerScriptService/Server/
  Main.server.luau            construit le monde, démarre les services (ordre fixe), puis les données
  World/WorldBuilder.luau     géométrie prototype (village, 4 bases, 12 biomes)
  Services/                   DataService, Session, Guard, BaseService, ProductionService, HarvestService,
                              LizardService, UpgradeService, RollService, RebirthService, DayNightService,
                              EggService (œufs + gardiens + incubation), OfflineService
src/StarterPlayer/StarterPlayerScripts/Client/
  Main.client.luau, Controllers/State.luau, Controllers/Visuals.luau, UI/Theme.luau, UI/Hud.luau
tests/                        tests Lune (`lune run tests/run`)
tools/                        generate_databases.py, setup_toolchain.sh, check.sh
blender/                      scripts, exports FBX, aperçus
```

## Sécurité
- Serveur autoritaire ; `Guard.on` = limite de fréquence par joueur/remote + validation de types/bornes + pcall.
- Débit d'argent atomique (`Session.spend`), crédit centralisé (`Session.addMoney`, rejette NaN/inf/négatif).
- Tirages (Roll, œufs, mutations) exclusivement serveur avec `Random.new()`.
- Distance vérifiée serveur pour le vol d'œuf ; téléportations refusées en portage/poursuite.
- Données : verrou de session (UpdateAsync, jobId + horodatage, verrou mort après 180 s, identifiant de serveur unique),
  autosave 60 s, BindToClose, attente (≤ 200 s) puis refus de charger plutôt que d'écraser (kick avec message),
  expulsion si le verrou est repris par un autre serveur, 3 essais pour la sauvegarde de départ.
- Hors ligne : uniquement `os.time()` serveur ; horloge reculée → 0 ; plafond 12 h ; appliqué une fois par chargement.
- Aucune donnée personnelle collectée hors UserId/DisplayName.

## Lien avec Roblox Studio (sur le PC de l'utilisateur)
1. Installer Rokit, puis `rokit install` dans ce dossier.
2. Installer le plugin Rojo dans Studio (`rojo plugin install`).
3. `rojo serve` dans ce dossier → Studio : plugin Rojo → Connect.
4. Game Settings → Security → Enable Studio Access to API Services (sinon sauvegarde en mémoire, signalée en sortie).
5. Play Solo puis Test → Clients and Servers (4 joueurs).
