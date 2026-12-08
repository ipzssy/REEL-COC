# Histoire 3D (format « story » low-poly, sous-titres mot par mot)

1. Voix : une phrase par appel Speko `audio_synthesize` (clone « Mikael FR », voir `outils/auto/README.md`), rognée en `voice/vN.wav`.
2. `python3 -I timing.py <dossier_projet> spec.json` : assemble `voice.wav` et calcule les débuts de plans et de mots.
3. Dans un dossier avec `npm install three@0.170.0`, un lien `node_modules/playwright` vers le Playwright global et `Luckiest.ttf` :
   `python3 -m http.server 8765 --bind 127.0.0.1 &` puis
   `node render.mjs video part.mp4 [debut] [fin]` (4 morceaux en parallèle ≈ 12 min pour 52 s).
   `node render.mjs list dossier 100,200` rend des images de contrôle.
4. Concat des morceaux + `voice.wav` avec ffmpeg.

Les plans sont codés dans `scene.js` (tableau `SH`, un plan par phrase).
