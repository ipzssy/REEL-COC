"""Dilate les îlots UV d'une texture dans le fond (« bleed ») pour éviter que le fond noir de l'atlas
ne déborde sur le modèle quand Roblox réduit la texture (mipmaps). CQ V4 : taches noires sur les lézards.
Usage : python tools/bleed_texture.py entree.png sortie.png"""
import sys
import numpy as np
from PIL import Image, ImageFilter

src, dst = sys.argv[1], sys.argv[2]
im = np.asarray(Image.open(src).convert("RGB")).astype(np.float32)
mask = im.max(axis=2) > 12  # pixels peints (le fond de l'atlas est noir pur)
# bord anticrénelé des îlots (mélangé au noir) : érodé de 2 px puis reconstruit par la dilatation
core = mask.copy()
for _ in range(2):
    pm = np.pad(core, 1)
    core = core & pm[:-2, 1:-1] & pm[2:, 1:-1] & pm[1:-1, :-2] & pm[1:-1, 2:]
filled = core.copy()
mask = core
acc = im * core[..., None]
for _ in range(64):  # 64 px de marge : suffisant jusqu'au mip 1/64
    if filled.all():
        break
    pad_c = np.pad(acc, ((1, 1), (1, 1), (0, 0)))
    pad_m = np.pad(filled.astype(np.float32), 1)
    s = np.zeros_like(acc)
    n = np.zeros(filled.shape, np.float32)
    for dy in (0, 1, 2):
        for dx in (0, 1, 2):
            s += pad_c[dy : dy + filled.shape[0], dx : dx + filled.shape[1]]
            n += pad_m[dy : dy + filled.shape[0], dx : dx + filled.shape[1]]
    grow = (~filled) & (n > 0)
    acc[grow] = s[grow] / n[grow][:, None]
    filled |= grow
# le reste (loin de tout îlot) prend la couleur moyenne
acc[~filled] = im[mask].mean(axis=0)
Image.fromarray(acc.clip(0, 255).astype(np.uint8)).save(dst)
print(dst, "ok")
