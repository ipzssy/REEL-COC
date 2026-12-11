# TRIPO_BLENDER_PIPELINE.md — chaîne Tripo AI + Blender + Roblox Studio

Demandé par l'utilisateur le 2026-12-11. État : outils installés et connectés ; **premier test comparatif en cours**.
Les lignes « à mesurer » ne sont pas des résultats.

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

## 8. Test comparatif n° 1 — Cryodrake Souverain (légendaire, quadrupède)
| Critère | Blender seul (générateur v3) | Tripo + Blender |
|---|---|---|
| Triangles | 3 504 | à mesurer |
| Squelette | 37 os | à mesurer |
| Arêtes ouvertes / non-manifold | 0 / 0 | à mesurer |
| Texture | palette 1024 partagée | à mesurer |
| Temps machine | 13 s (hors écriture du générateur) | à mesurer |
| Crédits | 0 | à mesurer |
| Performances Studio | à mesurer | à mesurer |
