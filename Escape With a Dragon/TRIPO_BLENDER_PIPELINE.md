# TRIPO_BLENDER_PIPELINE.md — chaîne Tripo AI + Blender + Roblox Studio

Demandé par l'utilisateur le 2026-12-11. État : outils installés et connectés ; **premier test comparatif réalisé** (section 8), en attente
de la décision de l'utilisateur.

## 1. Règles de l'utilisateur
- Fonctions et crédits GRATUITS uniquement. Aucun abonnement, aucun achat de crédits. Crédits épuisés : Blender seul.
- Avant CHAQUE génération : solde connu + coût calculé. Le MCP ne donne PAS le solde : le lire sur studio.tripo3d.ai
  (compte de l'utilisateur) ou le lui demander.
- Tripo réservé aux modèles complexes ; ce que Blender fait facilement se fait dans Blender.
- Ne remplacer aucun modèle validé sans autorisation. Ne rien publier.
- Aucune intégration définitive d'un modèle Tripo avant vérification des droits (section 4).

## 2. Configuration (2026-12-11)
| Élément | État |
|---|---|
| Skill officiel `tripo-studio-mcp` 0.1.13 | `~/.claude/skills/tripo-studio-mcp`, identique au dépôt officiel. Installation : `npx skills add Tripo-Developer/Tripo-Studio-MCP --skill tripo-studio-mcp -a claude-code -g -y` |
| Serveur MCP `tripo` | portée utilisateur : `claude mcp add --transport http --scope user tripo https://msapi.tripo3d.ai/mcp` ; 39 outils, lecture testée |
| Connexion | OAuth faite par l'utilisateur ; `claude mcp login tripo` dans un vrai terminal. Valable 30 jours, renouvelée à l'usage |
| Blender MCP | module 2.3, protocole 19, vérifié sur Blender 4.5.10. Mise à jour : `uvx mcp-for-blender install-addon` |
| Blender sans fenêtre | `blender.exe -b -P script.py -- args` (préférable : le PC n'a que 8 Go de RAM) |

## 3. Coûts (références officielles, pas un débit constaté)
Offre gratuite : 200 crédits/mois annoncés, 1 tâche à la fois, 10 modèles stockés, 15 exports/mois et
**export limité aux modèles HD v2.5**. Donc toujours générer en `v2.5-20250123` avec l'offre gratuite.

| Opération | Crédits |
|---|---|
| Texte ou image → modèle HD v2.5 / v3.0 / v3.1 | 15 |
| HD v3.5 | 30 |
| Smart Mesh P1 | 35 |
| Texture 2K / 4K | +10 / +20 |
| Quads (HD) | +5 |
| PBR | 5 |
| Remaillage triangles / quads | 5 / 10 |
| Squelette | 20 |
| Mouvement / transfert d'animation | 20 / 10 |
| Export, import | 0 (quota) |
| Multi-vues, segmentation, smart low poly, UV, upscale | réservés aux offres payantes |

Recette visée : HD v2.5 (15) + texture 2K (10) = **25 crédits** ; squelette fait dans Blender (0) et non chez Tripo (20).
Les essais gratuits du site ne s'appliquent pas au MCP.

## 4. Droits commerciaux (lus le 2026-12-11)
- **Conditions d'utilisation, article 5.2.1 (version du 13/11/2026)** : les créations gratuites sont publiques par défaut ;
  l'utilisateur renonce à ses droits et n'importe qui, donc nous aussi, peut les utiliser, modifier et exploiter
  commercialement, sans attribution. Irrévocable, même en payant plus tard.
- **Page de tarifs** : offre gratuite « Non-Commercial Use ». La page d'aide dit aussi « non accordé ».
- Le blog de Tripo reconnaît la contradiction et conseille une confirmation écrite ou une offre payante.
- **Conséquence : modèles Tripo gratuits = test interne uniquement.** Intégration définitive après confirmation écrite de
  Tripo et accord de l'utilisateur. Même autorisé, un dragon gratuit peut être copié par tous : pas d'exclusivité.

**TRELLIS (image vers modèle 3D, gratuit, essayé le 26 décembre 2026 dans Google Colab)** : le modèle est sous licence MIT, mais le
carnet d'essai fabrique son fichier GLB et sa vidéo avec `nvdiffrast` (NVIDIA) et un moteur dérivé de celui de l'Inria, réservés à la
recherche et à l'évaluation. **Aucun fichier sorti de ce carnet n'entre dans le jeu.** Mesuré : 32 s par modèle, 5 908 faces, texture
de 1024 px ; acceptable pour un dragon, lourd pour un lézard. Pour les dragons, nos scripts Blender restent la voie conseillée : 0 €,
aucun droit à vérifier. Trois premiers sculptés ainsi le 28 décembre 2026, en proposition : Ventelot, Galopin des Brises et Bourdrake,
71 % des premiers œufs d'un débutant (`blender/dragons_sculptes`, planches `31a` à `31d`). Rien n'est installé dans le jeu.

## 5. Chaîne de production
1. Brief + références · 2. concept · 3. solde et coût · 4. Tripo si pertinent · 5. import Blender · 6. inspection sous tous
les angles · 7. défauts · 8. amélioration artistique · 9. polygones et textures · 10. squelette et animations ·
11. export Roblox Studio (place de test privée) · 12. contrôle en jeu · 13. performances · 14. comparaison aux maquettes ·
15. validation par l'utilisateur et sauvegarde.

Banc de comparaison (mêmes angles, même lumière) :
`blender -b -P blender/scripts/comparatif_tripo.py -- <modele> <nom> blender/comparatif_tripo [rotation_z]`

## 6. Réglages Roblox
- Moins de 20 000 triangles par MeshPart ; cible des dragons : 3 000 à 8 000 au total. Textures 1024 max.
- Deux maillages : corps (texture) + `_Neon` (Material Neon), même squelette.
- À l'import, le FBX arrive ×100 et fusionne les matériaux d'un maillage ; animations à envoyer à part (KeyframeSequence).

## 7. Problèmes rencontrés
| Problème | Solution |
|---|---|
| `claude mcp login` refusé hors terminal interactif | le lancer dans le panneau Terminal |
| Outils Tripo invisibles dans la session ouverte avant l'installation | nouvelle session, ou `claude -p` avec liste d'outils stricte |
| Pas de solde dans le MCP | le lire sur le site |
| Alerte Snyk « critique » sur le Skill | examinée : elle vise les liens de téléchargement signés ; ne jamais les recopier |
| `install-addon` plante en fin d'affichage (cp1252) | `PYTHONUTF8=1` ; l'installation était correcte |
| Blender MCP injoignable | Blender fermé ou module ancien : mettre à jour, ouvrir Blender, Start MCP Server |

## 8. Test comparatif n° 1 — Cryodrake Souverain (2026-12-11)
A = dragon actuel du jeu (inchangé). B = Tripo HD v2.5 retouché dans Blender. Planche : `blender/comparatif_tripo/planche_comparative.png`.

| Critère | A. Blender seul | B. Tripo + Blender |
|---|---|---|
| Triangles (corps + néon) | 2 892 + 612 = 3 504 | 7 610 + 418 = 8 028 (brut Tripo : 151 360) |
| Maillage | 0 arête ouverte | 0 arête ouverte |
| Textures | palette partagée par toutes les espèces | couleur + relief 1024, propres à ce dragon |
| Squelette | 37 os, quadrupède | 35 os, bipède |
| Animations | 7, communes à la famille | 4 créées (Repos, Vol, Marche, Rugissement), jouées dans Studio |
| Temps | 13 s de calcul | génération 57 s + retouche 12 s + squelette ; ~20 min avec l'écriture des scripts et l'import |
| Crédits | 0 | 25 selon le barème ; débit réel à lire sur le compte. Export : 1 sur 15 |
| 30 copies animées, médianes de 3 passages (vide : 16,9 / 20,8 / 18,6 ms) | 16,5 / 20,5 / 21,5 ms | 16,7 / 21,4 / 22,1 ms |
| Triangles / appels de rendu de la scène | 116 664 / 30 | 252 384 / 24 |

Lecture : B est nettement supérieur en visage, armure, textures et présence ; aucun écart de fluidité mesurable sur ce PC.
Limites : CPU du PC proche de 100 % pendant la mesure ; téléphone et 4 bases pleines NON testés ; pas de LOD dédié.

Écarts du modèle B avec la demande : bipède au lieu de quadrupède (donc incompatible tel quel avec les selles et les animations
de famille), ailes à membrane au lieu de cristal, gueule non ouvrante (pas d'os de mâchoire), style lisse et non à facettes.
Le texte seul ne garantit pas l'anatomie : essayer l'image → 3D avec un rendu de notre quadrupède (même coût).

Retouches faites : branche de queue parasite et trouée supprimée, queue redressée et allongée, taches grises et bleu roi
ramenés à la palette de glace, cristaux du dos et de la queue modélisés, réduction 95 %, nouvelles UV, couleur et relief recuits.

Refaire : `retouche_tripo.py` → `animer_tripo.py` → `export_anims.py` → envoi → `tools/studio/comparatif_tripo.luau`.

Pièges appris :
- `tripo_text_to_model` sans `texture_quality` : texture 2K. Le GLB exporté est compressé (meshopt) : le décoder avec
  `npx @gltf-transform/cli dequantize` avant Blender.
- Le GLB de Tripo est orienté vers +X dans Blender : rotation de -90° pour regarder vers -Y.
- Les « arêtes ouvertes » du brut sont des coutures UV : fusionner les sommets proches avant de juger.
- Deux ailes jamais parfaitement symétriques : pondérer chaque nappe selon sa position mesurée.
- Animations Roblox : envoyer les .rbxmx avec le type `model/x-rbxm` (`x-rbxmx` est refusé).
- Mémoire : une texture unique par espèce pour 93 dragons pèserait bien plus que la palette commune ; réserver aux espèces rares.

Ressources Roblox privées de test : modèle 132367043571856, couleur 81755827686106, relief 71596634384399, Repos 74271205244775,
Vol 85862686424524, Rugissement 71590229739847, Marche 124298399017922. Tripo : modèle 01a26474-9611-7c18-ab0d-0d3063944659.

## 9. Essai n° 2 — à partir d'une image (préparé, NON lancé)
- Image envoyée à Tripo : `blender/comparatif_tripo/reference/reference_trois_quarts.png` (1536 px). Une seule vue : le
  mode plusieurs vues est réservé aux offres payantes.
- Coût prévu : 15 (image → modèle HD v2.5) + 10 (texture) = 25 crédits, une seule génération autorisée.
- Condition : lire le solde sur le compte connecté AVANT. Non rempli le 2026-12-11 (navigateur intégré non connecté).
- Après : ailes remises au repos (relevées de 36° pour l'image), squelette quadrupède, 7 animations, selle, LOD, comparaison à trois.
- Piège : pour décimer un modèle pondéré, appliquer SEULEMENT le modificateur Decimate (`L.decimate_to` perd les poids).
- **Référence v2 (2026-12-11)** : `blender/comparatif_tripo/reference_v2/` (6 vues) — yeux en amande avec paupières,
  ailes en lames de cristal continues, couronne à deux étages, pattes et cou plus hauts ; 23 416 triangles (image de
  référence, jamais importée dans le jeu). Image à envoyer : `reference_v2/reference_trois_quarts.png`.
- Solde revérifié le 2026-12-11 après-midi : la page Tripo du navigateur intégré affiche toujours « Sign in ». Solde
  illisible → **aucune génération, 0 crédit dépensé**.
