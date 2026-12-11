# Braisillon garde son modèle v2 et sa texture peinte : sept versions recolorées (rampe de la mutation selon la clarté locale).
# Usage : python blender/scripts/mutation_braisillon.py <texture.png> <dossier>
import sys, re, os
import numpy as np
from PIL import Image
src = open(os.path.join(os.path.dirname(__file__), "accroches.py"), encoding="utf-8").read()
T = dict(re.findall(r'"(\w+)": \("([0-9A-F ]+)"', src))
im = np.asarray(Image.open(sys.argv[1]).convert("RGB").resize((512, 512), Image.LANCZOS)).astype(float) / 255
lum = im @ np.array([.3, .59, .11]); rang = np.interp(lum, np.sort(lum.ravel())[::64], np.linspace(0, 1, len(lum.ravel()[::64])))
os.makedirs(sys.argv[2], exist_ok=True)
for nom in ["Or", "Diamant", "ArcEnCiel", "Radioactif", "Galactique", "Spectral", "Astral"]:
    if nom == "ArcEnCiel":
        import colorsys
        rampe = [tuple(int(255 * c) for c in colorsys.hsv_to_rgb(h, s, v)) for h, s, v in ((.75, .7, .45), (.6, .75, .95), (.47, .7, .95), (.15, .7, 1), (.95, .6, 1), (.1, .3, 1))]
    else:
        p = T[nom].split(); rampe = [tuple(int(p[k][j:j + 2], 16) for j in (0, 2, 4)) for k in (9, 4, 2, 0, 3, 1)]
    a = np.array(rampe, float)
    out = np.stack([np.interp(rang, np.linspace(0, 1, 6), a[:, c]) for c in range(3)], -1)
    Image.fromarray(out.astype("uint8")).save(os.path.join(sys.argv[2], f"Braisillon_{nom}.png"))
