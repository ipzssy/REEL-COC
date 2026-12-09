# Moteur v2 : histoires au format de la référence

Ce moteur rend une histoire racontée au format de la vidéo de référence. Les règles qu'il applique sont mesurées dans `../adn/*.json`, et `../adn/MOTEUR_PRODUCTION.json` décrit la chaîne complète.

## Arborescence attendue

```
v2/
  eng/           ce dossier : engine2.js, common.js, stN.js, index.html, render.mjs, make.sh
  py/            timing2.py, qc.py
  sN/            captions.txt, puis voice/rawI.wav, une phrase par fichier (TTS, voix clonée)
```

Il faut aussi :
- `eng/node_modules`, avec `three@0.170` et `playwright` ;
- un serveur `python3 -m http.server 8771` lancé depuis `v2/`.

## Produire une vidéo

1. `python3 py/timing2.py sN` produit `voice.wav` et `spec.json`. Il retire les silences et applique atempo 1.08.
2. `S=N node eng/sheet.mjs tN` sort une image au milieu de chaque plan. Sers-t'en pour vérifier les cadrages.
3. `eng/make.sh N sN/final.mp4` rend la vidéo en 4 morceaux en parallèle, puis fait le mixage voix + musique et la normalisation à -14 LUFS. Le chemin de `music.mp3` est écrit en dur dans `make.sh`.
4. `python3 py/qc.py sN/final.mp4 sN/spec.json` compare la vidéo aux cibles de `CONTROLE_QUALITE.json`.

## Écrire une nouvelle histoire

Copie un `stN.js`. Chaque plan est un objet `{ l, k, cam/look ou ...at(cible, distance, angle, hauteur), move, f }` :
- `l` est la ligne du texte et `k` l'index du mot où le plan commence. La coupe tombe sur ce mot.
- `move` vaut `in`, `out` ou `none`. Si tu ne le précises pas, le moteur choisit selon le cycle de la référence. Il plafonne aussi les push-in à 44 %.
- `f(u, T, ctx)` place les personnages et les effets. `u` va de 0 à 1 sur la durée du plan.

## Étalonnage final
`python3 py/grade.py sN` → `sN/final_g.mp4` (saturation ~106, gamma par plan si lum<108, baisse globale si lum>142), puis `python3 py/qc.py sN/final_g.mp4`.
