# MARKETING_GUIDE.md — vidéos promotionnelles d'Escape With a Dragon

**État (2026-12-11) : préparation seulement.** Aucune publicité n'est tournée. La production commence après validation des
nouvelles interfaces de la phase 8. **Aucune vidéo n'est publiée sans l'autorisation écrite de l'utilisateur.**

## Où trouver quoi
| Dossier | Contenu |
|---|---|
| `01_references/` | Vidéos étudiées (gardées sur le PC, jamais sur GitHub) |
| `02_analyses/` | `REF01_ANALYSE.md` : étude complète de la première référence |
| `03_scenarios/` | `SCENARIOS.md` : 11 scénarios ; `ACCROCHES.md` : 4 accroches pour chacun, français et anglais |
| `04_rushs/` | Captures du jeu, un dossier par vidéo (PC seulement) |
| `05_montages/` | `monter.py` (monteur), `exemple_fiche.json`, une fiche par vidéo |
| `06_audio/` | `VOIX.md` (comparaison et direction), `voix.py` (atelier vocal), `sons.py` (bruitages, musique), `LICENCES.md` |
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
- Direction « Grand Ciel » (UI_DESIGN.md, à valider) : encre `#14233F`, blanc, orange `#FFB300`, couleurs des menus. `monter.py` utilise
  encore l'ancien fond nuit `#150F3A` : à accorder après validation des interfaces.
- Police des titres et sous-titres : Fredoka One, comme dans le jeu.
- Sous-titres : un mot à la fois, minuscules, contour nuit, vers 60 % de la hauteur.
- Mots clés, trois par phrase au plus : rouge = danger, or = récompense, bleu = œufs et magie, vert = lézards et argent,
  violet = mutations et fusion.
- Image claire et lisible : c'est notre différence avec la référence, très sombre.

## Voix
- Comparaison des outils, droits et direction complète : `06_audio/VOIX.md`.
- Voix synthétique **originale**, décrite par un texte, la même en français et en anglais. Moteur : VoxCPM2 (licence Apache-2.0, 0 €).
  Statut : proposée, à valider à l'écoute. Alternative toujours possible : une vraie voix enregistrée avec l'accord de la personne.
- Jamais de clonage d'une personne sans son autorisation écrite, en particulier celle du vidéaste de référence.
- Chaque réplique est dirigée séparément : intonation, débit, pause, mot accentué, énergie. Viser 190 à 215 mots/min.

## Son
- Bruitages et musique « poursuite » (24 s) : `python MARKETING/06_audio/sons.py`, tout est synthétisé par nous. `blender/sons/` : 4 sons.
- Autre musique : seulement avec une licence écrite couvrant la publicité, notée dans `LICENCES.md`. La bibliothèque commerciale de
  TikTok ne vaut que sur TikTok.
- La musique s'efface automatiquement sous la voix ; final −14 LUFS, crête −1,5 dB au plus (la référence sature).

## Faire mieux que la référence
| Technique de la référence | Notre version |
|---|---|
| Un plan par idée | `jusqu_au_mot` : la coupe tombe une image avant le mot, jamais « à peu près » |
| Mots animés | Texte exact de la partition, minuté réplique par réplique ; un seul mot coloré par phrase |
| Zoom flou à chaque coupe | Alterné avec coupe franche et image noire ; légère impulsion de zoom sur le mot fort |
| Image sombre | Étalonnage clair et saturé, sujet au centre, lumière choisie par scène |
| Capture à la main | Caméra pilotée : orbite, suivi, approche, trajet répétables à l'identique (avant / après) |
| Musique continue | Musique qui respire : baisse sous la voix, silence avant la révélation |
| Une seule accroche | Quatre accroches par scénario, deux montées et comparées : `03_scenarios/ACCROCHES.md` |

## Fabriquer une vidéo
1. Choisir le scénario, vérifier chaque affirmation dans le jeu du jour.
2. Choisir l'accroche, écrire la partition, `voix.py jouer …`, puis `monter.py mots voix.wav fr` ; relire chaque mot.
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

## Compte officiel et première présentation (2026-12-11)
- Compte TikTok officiel : **@escapewithadragon**. Aucune publication sans validation écrite de l'utilisateur.
- Première vidéo (étape 10 du PLAN_DEVELOPPEMENT.md) : vraies interfaces de la phase 8, accroche immédiate, gameplay dès
  la 1re seconde, narration claire, sous-titres animés, plans cohérents, bruitages, musique, voix synchronisée ; FR et EN ;
  1080 × 1920 ; « Jeu en développement » ; aucune fonctionnalité inexistante ; droits des voix et musiques vérifiés ;
  aucun scénario confidentiel envoyé à un service externe sans accord.
