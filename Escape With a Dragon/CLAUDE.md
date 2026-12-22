# CLAUDE.md — Escape With a Dragon (mémoire permanente)

Jeu Roblox 4 joueurs : dragons producteurs d'orbes, lézards transporteurs, vol d'œufs dans 12 biomes linéaires.
Brief maître (37 sections, textes d'origine) : CAHIER_DES_CHARGES_ORIGINAL.md. Cahier des charges centralisé :
GAME_DESIGN.md. Décisions validées/provisoires : DECISIONS.md (les contrôles qualité récents priment sur le brief).
Plan des 15 phases : section 36 du brief (montures et selles en phase 7).

## REFONTE GLOBALE V2 (2026-12-14) — PRIORITAIRE
Consigne maîtresse : `REFONTE_V2_INSTRUCTIONS.md` ; audit et plan : `AUDIT_REFONTE_V2.md`. Phases 0 à 9,
une à la fois, validation de l'utilisateur ET de ChatGPT à chaque fin de phase. Point de restauration : tag
`refonte-v2-point-de-restauration`.

## PROTOCOLE DE VALIDATION (obligatoire, demandé par l'utilisateur le 2026-12-09)
1. À la fin de CHAQUE phase, s'arrêter AVANT de commencer la suivante.
2. Présenter : fonctionnalités réalisées · modifications effectuées · résultats des tests · problèmes restants ·
   ce que l'utilisateur doit vérifier dans Roblox Studio · différences avec les maquettes.
3. Attendre une validation EXPLICITE de l'utilisateur (il filme un contrôle qualité). Sans accord écrit : phase non validée.
4. Corrections demandées : les appliquer, les tester, présenter à nouveau selon le même format.
5. Aucune phase n'est définitivement validée sans l'accord de l'utilisateur. Statut tenu dans PROGRESS.md.

## Référence graphique permanente
**PRIORITAIRE depuis le 2026-12-09 : `REFERENCES/DIRECTION_ARTISTIQUE_V2.md` + `REFERENCES/videos_v2/`** (4 vidéos de
référence de qualité : dragons détaillés, familles anatomiques, révélation d'éclosion, effets). Niveau de qualité visé ;
modèles originaux uniquement ; mécaniques du cahier des charges inchangées.
`REFERENCES/maquettes/` + `REFERENCES/ANALYSE_MAQUETTES.md` : disposition du HUD, du village et des bases (toujours valables).
À relire avant tout travail Blender, monde, effets ou interface.
Priorité : cahier des charges > `LIRE_AVANT.txt` > images (12 biomes consécutifs sans portails indépendants,
4 bases, 21 emplacements, sac 15, Roll gratuit, pas de bâtiment pour les menus, pas de classement de dépenses).
Vérifier la fidélité visuelle à chaque phase (captures comparées aux maquettes).

## Exigences de validation de chaque phase (section 37 du brief)
Vérifier que le code fonctionne · lancer les tests · inspecter le résultat dans Roblox Studio · comparer visuellement
avec les maquettes · corriger les défauts · documenter · enregistrer des captures · mettre à jour la mémoire.
Jamais « terminé » sans test. Jamais de placeholder définitif pour un élément important. Valeurs non validées :
configuration modifiable, marquée PROVISOIRE.

## Méthode économe (demandée le 2026-12-17)
- Réutiliser scripts, outils et ressources existants (`tools/`, `tools/studio/`) ; automatiser localement le répétitif.
- Ne jamais relire tout le projet : `grep` puis lecture ciblée (offset/limit) des seuls fichiers utiles.
- Sous-agents seulement pour les tâches vraiment complexes ou parallèles.
- Rapports synthétiques ; captures et résultats regroupés en planches (un envoi par lot).
- Pas de test répété sans changement du code concerné ; `check.sh` une fois avant commit.
- Décisions importantes : DECISIONS.md + mémoire du projet, une ligne par décision.
- Ne pas bloquer le développement pour étudier de nouveaux outils.

## Langue
Répondre EXCLUSIVEMENT en français (exigence répétée de l'utilisateur).

## Avant chaque session
1. Lire PROGRESS.md (état réel), DECISIONS.md, puis le document du domaine touché.
2. Lancer `tools/check.sh` : doit afficher « TOUT EST VERT » avant toute modification.

## Règles non négociables
- Serveur autoritaire : le client n'envoie que des intentions (ids/indices). Jamais d'argent, rareté, résultat.
- Toute remote C->S passe par `Guard.on` (limite de fréquence + validation de types).
- Toute valeur d'équilibrage vit dans `GameConfig.luau` ou les JSON ; marquer PROVISOIRE ce qui n'est pas validé.
- Les catalogues JSON sont GÉNÉRÉS par `tools/generate_databases.py` : modifier le script, pas le JSON.
- Logique pure (sans API Roblox) dans `Shared/Logic/` + test Lune dans `tests/`.
- Ne jamais marquer une fonctionnalité « terminée » sans test réel. Runtime Studio non testé = « écrit, non testé en jeu ».
- Ne jamais publier le jeu sans validation explicite de l'utilisateur.
- Ne supprimer aucune fonctionnalité validée sans justification et accord.
- Créer des contenus originaux : les jeux cités inspirent les mécaniques ; les maquettes du projet fixent la direction artistique.

## Production 3D : Tripo + Blender (demandé le 2026-12-11)
Avant tout modèle 3D : lire `TRIPO_BLENDER_PIPELINE.md` et suivre sa chaîne en 15 étapes. Tripo pour les modèles complexes,
Blender pour tout retravailler. Crédits gratuits uniquement ; solde et coût vérifiés avant chaque génération. Modèles Tripo
gratuits : test interne seulement tant que les droits ne sont pas confirmés. Ne remplacer aucun modèle validé sans accord.

## Marketing et vidéos (demandé le 2026-12-11)
Avant toute vidéo : lire `MARKETING/MARKETING_GUIDE.md` (méthode) et `MARKETING/REGLES_DE_PRODUCTION.md` (contrôles).
- Production des publicités seulement après validation des interfaces de la phase 8. **Aucune publication sans autorisation écrite.**
- Captures authentiques de notre jeu, 1080 × 1920, versions française et anglaise, sons aux droits commerciaux prouvés.
- Avant la sortie : mention « Jeu en développement » / « Game in development » sur toute la vidéo. Jamais de fonctionnalité absente.
- Voix : `MARKETING/06_audio/VOIX.md`. Voix synthétique originale, outils gratuits à usage commercial prouvé, aucun clonage sans
  autorisation, aucune dépense. Plusieurs accroches par scénario (`03_scenarios/ACCROCHES.md`).
- S'inspirer des techniques d'une référence, jamais de ses textes, sa voix, sa musique ou ses plans.
- Filmer demande l'accord de l'utilisateur (son écran est occupé). Le marketing n'interrompt pas le développement.

## Outils externes (2026-12-17)
Lire `OUTILS_EXTERNES.md` : Figma (interfaces, plugin installé, compte à connecter), SFXMint (sons CC0, clé gratuite dans la
variable `SFXMINT_API_KEY`, jamais dans le dépôt), Blender, Roblox Studio, GitHub, ChatGPT. Versions gratuites uniquement.
Interfaces sans abonnement : `OUTILS_DESIGN_ALTERNATIVES.md`. Sons : `SONS/CHARTE_SONORE.md` avant tout son. ChatGPT :
`POUR_CHATGPT/` (relancer `python tools/index_ressources.py` avant chaque commit de visuels ou de sons ; `tools/rendu_ui.py`
le fait déjà). Interfaces et icônes : lire `UI/LIRE_MOI.md` (DA des icônes V2 ; V1 refusée et archivée). Penpot : `OUTILS_EXTERNES.md`.

## Plugins Roblox et IA (2026-12-17)
Lire `PLUGINS_ROBLOX.md` avant toute création 3D, effet, animation ou optimisation : MCP officiel déjà branché (ne pas
réinstaller), capacités essayées, plugins tiers vérifiés (ids officiels, prix, aucun achat), mesures SceneAnalysisService.
Installer un plugin tiers = action du propriétaire (Creator Store ou permission `studio.plugin:apis`).

## Outils
- `tools/setup_toolchain.sh` (Linux) ou `rokit install` (Windows/Mac) : rojo, lune, stylua, luau-lsp.
- `tools/check.sh` : StyLua + luau-lsp (types de l'API Roblox réelle) + tests Lune + `rojo build`.
- Blender : `python blender/scripts/build_assets.py` (module bpy) ou `blender -b -P ...`.
- Synchronisation Studio : `rojo serve` + plugin Rojo dans Studio (voir ARCHITECTURE.md).
- Synchronisation sans Rojo (méthode actuelle) : `tools/studio/patch_lignes.py <commit dans Studio> <dossier>` écrit les seules
  lignes modifiées, contrôlées par empreintes (aide : `patch_lignes_aide.luau`) ; contrôle final `empreintes_studio.luau` =
  `empreintes_depot.py`. Ancienne méthode par modèle privé : `paquet_sync.py` + `appliquer_paquet.luau`.
- Roblox refuse un script de 200 000 caractères : `WorldBuilder` y est presque, tout nouveau code va dans un module à part.
- Réglages posés à la main dans la place : `tools/studio/install_*.luau` (à relancer si la place est refaite), dont
  `install_monde9_endroit`, `install_monde9_retouches`, `install_audit_avant_lancement`.
- Essais : `tools/studio/pilote_audit.luau` (ServerStorage.EssaisMCP, à retirer avant toute sortie publique).
- Défauts : `tools/audit/defauts.json` -> `python tools/audit/liste_defauts.py` -> `AUDIT_AVANT_LANCEMENT.md`.

## Mettre à jour après chaque modification
PROGRESS.md, CHANGELOG.md, TESTS.md, et le document du domaine concerné.

## Extension validée le 2026-12-11 (après la phase 8)
Plan et ordre de travail : `PLAN_DEVELOPPEMENT.md` (ne jamais tout commencer en même temps ; maquettes avant chaque
intégration majeure ; phase 10 seulement après validation de la phase 9). Documents : ADMIN_CONTROL, ADMIN_PERMISSIONS,
ADMIN_COMMANDS, ADMIN_SECURITY, ADMIN_TESTS, EVENT_SYSTEM, SEASON_SYSTEM, CHRISTMAS_UPDATE, SPEED_SYSTEM,
LIZARD_PROGRESSION, CINEMATIC_STUDIO, SHOP_DESIGN.
- Admin : rôles vérifiés côté serveur par UserId ; jamais de code arbitraire en production ; journal, confirmations,
  anti-duplication ; mode propriétaire et récompenses de test seulement dans les places de test, hors classements.
- **Vortex = stade de Rebirth uniquement** : identiques pour un même stade, jamais vendus ni personnalisables en Robux.
- Thèmes saisonniers : décor seulement (progression, collisions essentielles, chemins, mécaniques inchangés).
- Vitesse : analyser et simuler AVANT de fixer des valeurs ; un joueur gratuit doit atteindre les 12 biomes.
- Boutique : prix affichés, achats facultatifs, alternatives gratuites, aucune offre déclenchée par l'échec ou le départ.
- TikTok officiel : @escapewithadragon (aucune publication sans validation).
