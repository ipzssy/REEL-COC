# MARKETING_GUIDE.md — vidéos promotionnelles d'Escape With a Dragon

**État (2026-12-11) : préparation seulement.** Aucune publicité n'est tournée. La production commence après validation des
nouvelles interfaces de la phase 8. **Aucune vidéo n'est publiée sans l'autorisation écrite de l'utilisateur.**

## Où trouver quoi
| Dossier | Contenu |
|---|---|
| `01_references/` | Vidéos étudiées (gardées sur le PC, jamais sur GitHub) |
| `02_analyses/` | `REF01_ANALYSE.md` : étude complète de la première référence |
| `03_scenarios/` | `SCENARIOS.md` : 11 scénarios, français et anglais |
| `04_rushs/` | Captures du jeu, un dossier par vidéo (PC seulement) |
| `05_montages/` | `monter.py` (monteur), `exemple_fiche.json`, une fiche par vidéo |
| `06_audio/` | `sons.py` (bruitages originaux), voix, musiques, `LICENCES.md` |
| `07_videos_finales/` | Exports (PC seulement) |
| `08_publications/` | `TEXTES.md` : titres, descriptions, hashtags |
| `09_tournage/` | `tournage.luau` (caméras, lumières) et `PLAN_DE_TOURNAGE.md` |
| `REGLES_DE_PRODUCTION.md` | Contrôles obligatoires avant de montrer une vidéo |

## La méthode en une phrase
Un joueur, une menace, un ordre simple par plan : **un mot = une image = une règle**.

## Structure d'une vidéo (15 à 22 s)
| Temps | Rôle | Règle |
|---|---|---|
| 0–1,5 s | Accroche | L'image la plus forte d'abord. Phrase de 8 mots au plus. Ni logo, ni bonjour |
| 1,5–5 s | Promesse | « Tu » + action + danger |
| 5–14 s | Mécaniques | Une idée par phrase, montrée au moment où elle est dite |
| 14–18 s | Pire ou meilleur moment | Révélation, frayeur ou image coupée avant la fin |
| 2 dernières s | Carton | Nom du jeu, « en développement », invitation à suivre |

## Rythme, caméra, transitions
- 10 à 18 plans ; 0,5 à 1,6 s chacun ; jusqu'à 3 s pour une éclosion ou une poursuite. Varier : trois courts, un long.
- La caméra bouge dans chaque plan : approche, orbite, suivi ou trajet. Sujet dans le tiers central.
- Entrée « choc » (zoom + flou, 7 images) une fois sur trois environ ; « noir » (une image noire) deux fois au plus ;
  coupe franche ailleurs. Éviter les clignotements : jamais plus de trois éclairs par seconde.

## Identité visuelle
- Direction « Écailles & Or » (UI_DESIGN.md, à valider) : fond nuit `#150F3A`, violet `#4A36B8`, or `#FFC93C`.
- Police des titres et sous-titres : Fredoka One, comme dans le jeu.
- Sous-titres : un mot à la fois, minuscules, contour nuit, vers 60 % de la hauteur.
- Mots clés, trois par phrase au plus : rouge = danger, or = récompense, bleu = œufs et magie, vert = lézards et argent,
  violet = mutations et fusion.
- Image claire et lisible : c'est notre différence avec la référence, très sombre.

## Voix
- Française et anglaise, jeune, complice, jouée ; tutoiement ; environ 205 mots par minute (la référence va à 231).
- Fin de phrase descendante, montée sur la surprise, silence de 0,3 s avant chaque révélation.
- **Solution à choisir avec l'utilisateur.** Les voix installées sur ce PC sont robotiques : insuffisantes. Pistes : la voix
  de l'utilisateur ou d'un proche (recommandé : naturelle, gratuite, droits clairs), ou un service de voix dont le
  contrat autorise la publicité. Aucun achat sans accord. Ne jamais imiter la voix d'une personne réelle.

## Son
- Bruitages : `python MARKETING/06_audio/sons.py` (7 sons) et `blender/sons/` (4 sons), tous synthétisés par nous.
- Musique : seulement avec une licence écrite couvrant la publicité, notée dans `LICENCES.md`. Les sons à la mode de
  TikTok ne sont pas tous autorisés pour une promotion.
- Volume final −14 LUFS, crête −1,5 dB au plus (la référence sature). La musique reste nettement sous la voix.

## Fabriquer une vidéo
1. Choisir le scénario, vérifier chaque affirmation dans le jeu du jour.
2. Enregistrer la voix, puis `python MARKETING/05_montages/monter.py mots voix.wav fr` ; relire chaque mot.
3. Demander l'accord de filmer, puis suivre `09_tournage/PLAN_DE_TOURNAGE.md`.
4. Copier `exemple_fiche.json`, remplir plans, mots, sons.
5. `python MARKETING/05_montages/monter.py rendre fiche.json sortie.mp4` → 1080 × 1920, 30 images/s.
6. Passer `REGLES_DE_PRODUCTION.md`, envoyer à l'utilisateur, attendre sa validation.
7. Version anglaise : mêmes rushs, voix, mots et carton anglais ; interface anglaise ou plans sans texte français.

## Première série proposée
06 Poursuites (tension), 05 Éclosions (suspense), 01 Concept général. Puis comparer la rétention à 2 s, la durée moyenne vue
et les partages, une seule variable changée à la fois.

## Nouvelle référence reçue
La déposer dans `01_references/` sous `REFnn_…`, écrire `02_analyses/REFnn_ANALYSE.md` sur le même plan que REF01, puis
n'ajouter ici que les techniques réellement nouvelles.
