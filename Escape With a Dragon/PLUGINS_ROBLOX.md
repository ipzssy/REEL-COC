# PLUGINS_ROBLOX.md — outils Roblox Studio et IA (vérifié le 2026-12-17)

Règle : ne jamais prétendre piloter un plugin sans l'avoir essayé. « Essayé » ci-dessous = appel réel depuis Claude sur
la place privée 106636963352161 (studio_id de la place privée, Studio 0.751.0.7511587). Sources : Creator Store (métadonnées
officielles `economy.roblox.com/v2/assets/<id>/details`), DevForum des auteurs, GitHub officiel. Rien n'a été acheté.

## 1. MCP officiel Roblox Studio (connexion `Roblox_Studio`) — DÉJÀ BRANCHÉ, ne pas réinstaller
- Source : https://github.com/Roblox/roblox-studio-agent-plugin (MIT, Roblox Corporation) et
  https://create.roblox.com/docs/studio/mcp. Le dépôt n'a ni release ni numéro de version : la « dernière version » se
  juge à la liste des outils. Notre connexion expose TOUS les outils documentés + d'autres plus récents (generate_texture,
  generate_scene, video_capture, generate_animation_from_video, skills, permissions, list_plugin_actions/open_plugin/
  capture_plugin_gui) → elle est plus récente que la doc publique. L'annuaire de plugins Claude ne propose pas d'autre
  version officielle : **aucune installation, pour ne pas créer de connexion en double.**
- Permissions de l'expérience privée (get_permissions) : asset:read/write OUI, dossier de téléversement approuvé
  `blender/`, réseau des scripts NON, **`studio.plugin:apis` NON** (installer/lister les plugins par l'API demande que le
  propriétaire l'autorise dans Studio > MCP permissions > Autre).

| Capacité | Outil | Essai réel 2026-12-17 | Résultat |
|---|---|---|---|
| Execute Luau | execute_luau | oui (Edit, Server, Client) | OK, Studio réduit compris |
| Generate Procedural Model | generate_procedural_model | « tour-perchoir médiévale » | OK : `DragonPerchTower`, 78 pièces, 12×16×12, attributs réglables. Rangé dans `ServerStorage.EssaisMCP` (non utilisé en jeu) |
| Generate Mesh | generate_mesh | lanterne médiévale (1 500 tri max) | OK : 1 MeshPart texturé 2×3,4×1,3, asset 112661783588755. Rangé dans `ServerStorage.EssaisMCP` |
| Generate Material | generate_material | pavés de cour de château | OK : MaterialVariant `EWAD_EssaiPaveChateau` (Cobblestone), 4 cartes |
| Generate Texture / Scene / Animation | generate_texture / generate_scene / generate_animation | non essayés | generate_animation ne fait que du **R15 humanoïde** : inutile pour les dragons (Blender reste la voie) |
| Search / Insert Asset | search_asset / insert_asset | insertion faite par les générateurs | OK |
| Téléversement | upload_image, open_cloud_invoke /assets/v1 | dragon v2 : FBX + 3 images | OK : modèle 97563173846103, couleur 139710267882489, normale 93602846155629 (approuvés), rugosité 72425922490958 (en modération) |
| Screen Capture / Vidéo | screen_capture / video_capture | déjà utilisés aux séances précédentes | **Vue 3D noire quand Studio est réduit** : exige Studio au premier plan (accord du propriétaire) |
| Playtest | start_stop_play | oui | OK en arrière-plan |
| Simulation des commandes | user_keyboard_input, user_mouse_input, character_navigation | séances V242/V253 | OK au premier plan |
| Subagents | subagent (explore, screen_capture, unit_test) | non essayé ici | — |
| Skills Roblox | list_roblox_skills / get_roblox_skill | oui (rbx-plugins, rbx-import-asset, rbx-scene-analysis) | OK : 17 skills (profilage, scène, simulateur d'appareils, réseau…) |
| Analyse de scène | SceneAnalysisService via execute_luau (Play) | oui, 4 bases remplies | OK, voir §4 |
| Gestion des plugins | PluginService (List/InstallCloudPluginAsync) | oui | **Refusé : `studio.plugin:apis` non accordé** |

À NE PAS utiliser sans accord : `submit_feedback` (envoie un rapport à Roblox), toute publication (`universe:publish` est
d'ailleurs refusé), toute action sur la place principale.

## 2. Plugins tiers (Creator Store) — état et recommandation

L'interface du jeu et le monde sont **générés par code (Rojo)** : un plugin qui modifie des instances à la souris produit un
résultat que Rojo écrase ou qui reste hors du dépôt. D'où peu de plugins vraiment utiles ici.

| Plugin | Id officiel | Auteur | Prix | MAJ | Export Luau / API | Pilotable par MCP | Installé | Recommandation |
|---|---|---|---|---|---|---|---|---|
| Arc (VFX) v3.0.3 | 118257542877059 | sevenIIl | Gratuit | 14/12/2026 (bêta) | **Oui** : ModuleScript `Start({Target,Attach,Position})`/`Cancel()` | Lecture en jeu par code : oui ; édition : interface | Non | **À installer** (vortex, éclosions, Rebirth, auras) puis exporter les effets dans `src/` |
| Brushtool 2.1 | 2268520847 | XAXA (vérifié) | Gratuit | 14/05/2026 | Non | Non (interface) | Non | Utile pour le décor organique de la base/village, résultat à exporter en modèle |
| RigEdit Lite | 1274343708 | Arch_Mage (vérifié) | Gratuit | 28/03/2026 | Non | Non | Non | Facultatif : nos rigs viennent de Blender (installeurs Luau) |
| Stravant GapFill & Extrude | 165687726 | stravant (MIT) | Gratuit | 16/02/2026 | Non | Non | Non | Moyen (arches, toits) ; la même chose se code par CFrame |
| Archimedes v3.1.9 | 144938633 | Scriptos | Gratuit | 03/10/2024 | Non | Non | Non | Étudier : les arcs se génèrent en code |
| Building Tools by F3X | 144950355 | GigsD4X / F3X | Gratuit | 09/06/2026 | Non | Non | Non | Ignorer (doublon des outils Studio) |
| Part to Terrain (Quenty) | 1618177131 | Quenty (vérifié) | Gratuit | 31/10/2025 | Non (équivalent : `Terrain:FillBlock/FillBall`) | Non | Non | Ignorer : execute_luau fait pareil |
| Sine VFX | 96645663824840 | RoPotat0 | **Payant** | 30/11/2026 | Module + API Studio `shared.sv` | Partiel | Non | Étudié seulement (aucun achat) |
| VFX Suite | 14328968969 | PrimeVoxel (vérifié) | **Payant** | 29/05/2026 | Non | Non | Non | Étudié seulement |
| Moon Animator 2 | 4725618216 | xsixx | **Payant** | 09/12/2026 | KeyframeSequence | Non | Non | Étudié seulement ; Blender + pistes `.rbxmx` couvrent le besoin |
| AutoScale Lite | 1496745047 | ZacBytes | Gratuit (Plus payant) | 13/10/2026 | Non | Non | Non | Ignorer (UI par code, UIScale déjà géré) |
| UI Suite Lite | 111635582882820 | AceVendarion | Gratuit (Pro payant) | 31/08/2026 | Non | Non | Non | Ignorer |
| Scalify Lite v1.3 | 86454792318691 | LilimoisieDev | Gratuit | 04/10/2026 | Non | Non | Non | Ignorer (éventuellement audit ponctuel) |

Copies douteuses à éviter : sites `*.pages.dev` « Moon Animator free » / « RigEdit download », dépôts GitHub tiers de
Moon Animator. **N'installer que les ids ci-dessus.** Permissions (injection de scripts, HTTP) : demandées par Studio au
premier lancement ; refuser HTTP sauf besoin. Aucun script de plugin n'entre dans le jeu principal.

**Installation** : les plugins tiers s'obtiennent par « Obtenir » sur le Creator Store avec le compte du propriétaire puis
s'activent dans Studio (fenêtre visible), ou par `PluginService:InstallCloudPluginAsync` une fois `studio.plugin:apis`
accordé. Les deux demandent une action du propriétaire : à faire pendant une séance au premier plan, avec son accord.

## 3. Outils intégrés d'optimisation

| Outil | Par script / MCP | Interface seulement |
|---|---|---|
| Analyse de scène | `SceneAnalysisService` (essayé, OK en Play) | vue Scene Analysis |
| Script Performance | `ScriptProfilerService` (non essayé) | panneau |
| Developer Console | `Stats`, `get_console_output` | graphiques |
| MicroProfiler | skill `rbx-perf-profiling` (non essayé) | Ctrl+F6 |
| Device Emulator | skill `rbx-device-simulator-lua` (non essayé) ; capture = premier plan | choix manuel |
| Material Manager | `MaterialService`/`MaterialVariant`, `generate_material` (essayé) | éditeur |
| Asset Manager | search/insert/upload (essayés) | panneau |

## 4. Mesures réelles du 2026-12-17 (place privée v261 + essais, Play, 4 bases remplies, Studio réduit)
- Rendu client (vue par défaut) : 966 254 triangles / 538 appels de dessin, dont ombres 387 172 / 179.
  **Hors ombres : 579 082 triangles, 359 appels** — repère Roblox pour 60 im/s : ~800 000 / ~600.
- Objets 3D : 14 524 (7 798 MeshPart, 5 239 Part) ; 4 385 os ; **328 PointLight dont 84 actives** côté client ;
  75 émetteurs de particules ; 532 SurfaceAppearance.
- Mémoire des scripts : serveur 3,6 Mo (WorldBuilder 0,5 Mo), client 7,3 Mo ; mémoire d'animation 0,2 Mo ; aucune fuite
  notable (35 objets non rattachés, tous des BindableEvent). Mémoire totale du client Studio : 836 Mo.
- Pistes : réduire les lumières ponctuelles actives (les plus coûteuses sur mobile), surveiller les ombres (179 appels).

## 5. Utilisation recommandée
1. Création 3D : Blender (`-b`) → téléversement Open Cloud → installeur Luau. `generate_mesh` pour de petits accessoires,
   `generate_procedural_model` pour des structures réglables (à exporter dans le code avant d'en dépendre).
2. Effets : Arc (après installation) → export ModuleScript dans `src/`.
3. Performances : `SceneAnalysisService` à chaque livraison, comparé au §4.
4. Toujours sur la place privée ; jamais de plugin dans la place principale ; ne pas toucher aux 12 biomes.
