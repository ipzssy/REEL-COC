# Voix : comparaison, droits et direction

Relevé du 2026-12-11. Objectif : voix de créateur gaming, naturelle et expressive, en français et en anglais, **sans aucune dépense**.
**Aucune voix de personne réelle n'est clonée**, ni celle du vidéaste de référence.

## Comparaison
| Outil | FR + EN | Expression | Usage commercial gratuit | Sur notre PC (carte 6 Go, 8 Go de RAM) | Verdict |
|---|---|---|---|---|---|
| **VoxCPM2** (OpenBMB) | oui | Voix inventée à partir d'une description, puis jeu dirigé phrase par phrase | **Oui**, Apache-2.0 | Non : environ 8 Go de mémoire vidéo annoncés. Essayé par sa démonstration officielle en ligne | **Retenu** |
| **Qwen3-TTS** (Alibaba) | oui | Voix décrite, émotion décrite | **Oui**, Apache-2.0 | Grand modèle : incertain. Petit (0,6 milliard, 2,5 Go) : probable, non testé | **Second choix, et piste locale** |
| Chatterbox multilingue (Resemble) | oui | Réglage d'intensité ; timbre à fournir | Oui, MIT ; filigrane inaudible ajouté | Probable | Écarté : fin de phrase avalée à l'essai, anglais en échec |
| Kyutai Pocket TTS | oui | Bonne lecture, peu dirigeable | Modèle CC-BY (crédit obligatoire) ; **voix à vérifier une par une**, certaines non commerciales | Oui, sans carte graphique ; accès avec un compte | Secours |
| Kokoro | surtout anglais, une voix française | Lecture neutre | Oui, Apache-2.0 | Oui, très léger | Secours en anglais |
| ElevenLabs gratuit | oui | Excellente | **Non** : usage commercial réservé aux offres payantes | en ligne | Exclu |
| Azure gratuit | oui | Bonne | **Incertain** : droit commercial explicite seulement en offre payante | en ligne | Exclu |
| Google Cloud | oui | Bonne | Annoncé oui, mais **moyen de paiement obligatoire** | en ligne | Exclu (aucune dépense possible par erreur) |
| edge-tts | oui | Correcte | **Non établi** : bibliothèque non officielle | en ligne | Exclu |
| XTTS-v2, F5-TTS, Voxtral TTS, Fish S2 | oui | Bonne | **Non** : licences non commerciales ou de recherche | variable | Exclus |
| Speko, Picsart (déjà reliés) | oui | Variable | selon le fournisseur | en ligne | Solde Speko 0,007 $ ; Picsart 5 crédits : rien dépensé |

Nuances : la licence du **modèle** autorise l'usage commercial ; les **démonstrations en ligne** ont un quota et n'offrent aucune garantie de
disponibilité. Conserver la date, le modèle et la partition de chaque voix utilisée, et relire la licence le jour de la publication. Déclarer
la voix artificielle si la plateforme le demande.

## Droits de VoxCPM2 et solution de secours (vérifié le 2026-12-11)
- **Modèle et code** : licence Apache-2.0, fiche annoncée « free for commercial use ». Conditions : pas d'usurpation, de fraude ni de
  désinformation ; contenu créé par IA à signaler clairement.
- **Démonstration en ligne** : code Apache-2.0, aucune condition commerciale propre trouvée, présentée comme expérimentale. Hugging Face peut la
  modifier ou l'arrêter à tout moment, et le contenu est utilisé à nos risques. Absence d'interdiction trouvée ≠ garantie écrite.
- **Confidentialité** : son code enregistre le texte, la consigne de voix et l'adresse internet dans un journal. Un scénario non publié ne part donc
  qu'avec l'accord de l'utilisateur, sans nom ni donnée personnelle.

| Secours, dans l'ordre | Coût | État |
|---|---|---|
| 1. Garder les prises validées dans `voix/` avec date, modèle et partition | 0 € | possible dès maintenant |
| 2. Qwen3-TTS en ligne, même voix maison (bascule automatique de `voix.py jouer`) | 0 € | écrit ; panne de VoxCPM2 simulée : la bascule part bien, mais **Qwen a refusé toute synthèse le 2026-12-11** : son non prouvé |
| 3. Qwen3-TTS 0,6B installé sur le PC (2,5 Go, Apache-2.0) : plus aucun service extérieur | 0 € | **non installé** : téléchargement à autoriser ; tenue en 6 Go à vérifier |
| 4. Kokoro (0,36 Go, Apache-2.0) : anglais ; une seule voix française, féminine, issue de données CC-BY (crédit à prévoir) | 0 € | non installé |

Sources : [licence du code](https://github.com/OpenBMB/VoxCPM) · [démonstration](https://huggingface.co/spaces/openbmb/VoxCPM-Demo) ·
[conditions Hugging Face](https://huggingface.co/terms-of-service) · [Qwen3-TTS 0,6B](https://huggingface.co/Qwen/Qwen3-TTS-12Hz-0.6B-Base)

## Essais mesurés (phrases neutres, sans nom du jeu)
| Extrait | Mots/min | Hauteur médiane | Étendue | Mots reconnus |
|---|---|---|---|---|
| VoxCPM2, d'un bloc, français | 162 à 253 | 140 à 200 Hz | 8 à 12,5 demi-tons | 91 à 100 % |
| **VoxCPM2, phrase par phrase, français** | 189 | 124 Hz | **14,1** | **100 %** |
| **VoxCPM2, phrase par phrase, anglais** | 144 | 162 Hz | **13,6** | **100 %** |
| Qwen3-TTS, français / anglais | 188 / 162 | 286 / 271 Hz (trop aigu) | 12,8 / 12,4 | 100 % / 100 % |
| Chatterbox, français | 273 (trop rapide) | 192 Hz | 9,8 | 95 % |

Ces chiffres ne jugent ni le naturel ni l'accent : **seule l'écoute de l'utilisateur décide**. Points à écouter : le premier « Attends » (le
logiciel entend parfois « Athens »), l'accent anglais (voix créée en français), le débit anglais un peu lent.

## La voix maison
`voix/maison.wav` (PC seulement) : voix synthétique originale créée à partir de la description `PERSONNAGE` de `voix.py`. Elle sert de timbre
commun aux deux langues : un seul « créateur » bilingue. Statut : **proposée, à valider à l'écoute**.

## Direction : sept leviers, réglés pour chaque réplique
| Levier | Réglage | Règle |
|---|---|---|
| Intonation | `jeu` (en anglais, mieux compris) | question : monte ; ordre : descend net ; mystère : grave et retenu |
| Débit | `vitesse` ou `duree` | viser 190 à 215 mots/min ; menace plus lente, liste plus rapide ; jamais hors de 0,9 à 1,15 |
| Pauses | `pause` | 0,10 à 0,15 s entre deux idées ; 0,30 à 0,40 s avant une révélation |
| Articulation | phrases de 10 mots au plus | couper une phrase longue en deux répliques ; écrire les nombres en lettres |
| Accentuation | « strong emphasis on … » | **un** mot par réplique, le même que celui coloré dans les sous-titres |
| Énergie | `energie` de −2 à +3 dB | commencer bas pour pouvoir monter ; un seul sommet par vidéo |
| Synchronisation | `jusqu_au_mot` dans la fiche de montage | l'image arrive avec le mot, une image d'avance |

Produire deux ou trois prises des répliques importantes et garder la meilleure : le résultat change à chaque essai.

## Mixage (automatique dans `monter.py`)
1. Voix : graves inutiles coupés sous 85 Hz, « boîte » réduite à 300 Hz, présence à 3,6 kHz, « s » adoucis, niveaux égalisés.
2. Musique : baisse automatiquement dès que la voix parle (attaque 15 ms, retour 260 ms) ; remonte dans les silences.
3. Bruitages : légèrement réduits sous la voix ; l'impact principal tombe sur le mot le plus fort.
4. Final : −14 LUFS, crête −1,5 dB, en deux passes. Mesuré sur les deux essais : −14,0 LUFS et −1,5 dB.

## Utilisation
```
python voix.py creer fr voix/maison.wav 3 voxcpm
python voix.py jouer exemple_partition_fr.json voix/essai.wav
python ../05_montages/monter.py mots voix/essai.wav fr
```
Le texte est envoyé au service en ligne : demander l'accord de l'utilisateur avant d'y envoyer un vrai scénario.

## Sources
[VoxCPM2](https://huggingface.co/openbmb/VoxCPM2) · [Qwen3-TTS](https://github.com/QwenLM/Qwen3-TTS) · [Chatterbox](https://huggingface.co/ResembleAI/chatterbox) ·
[voix Kyutai](https://huggingface.co/kyutai/tts-voices) · [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M) · [ElevenLabs, droits](https://elevenlabs.io/docs/help-center/legal/can-i-publish-the-content-i-generate-on-the-platform) ·
[Azure, réponse du forum Microsoft](https://learn.microsoft.com/en-us/answers/questions/6085784/commercial-use-of-azure-ai-speech-free-tier-f0-neu) · [Google Cloud, tarifs](https://cloud.google.com/text-to-speech/pricing) ·
[musique commerciale TikTok](https://ads.tiktok.com/help/article/commercial-music-library)
