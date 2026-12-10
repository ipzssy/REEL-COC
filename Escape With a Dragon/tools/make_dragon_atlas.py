# Texture-palette unique des 93 dragons (phase 7) : 1 cellule = 1 matière × 1 nuance d'une espèce.
# Usage : python tools/make_dragon_atlas.py -> blender/dragons_v3/Palette_Color.png, _Roughness.png, _Metalness.png
import os, sys
sys.dont_write_bytecode = True
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
sys.path.insert(0, os.path.join(ROOT, "blender", "scripts"))
import dragon_identites as I
from PIL import Image, ImageDraw

PX = 16
N = I.GRILLE * PX
NUANCES = (0.76, 1.0, 1.0)
# (rugosité, métal) par matière : corps ventre plaque accent accent2 corne membrane dent gueule sombre
FINITION = [(0.6, 0), (0.65, 0), (0.4, 0.25), (0.5, 0), (0.5, 0), (0.4, 0.1), (0.7, 0), (0.35, 0), (0.5, 0), (0.6, 0)]
color = Image.new("RGB", (N, N), (128, 128, 128))
rough = Image.new("L", (N, N), 150)
metal = Image.new("L", (N, N), 0)
dc, dr, dm = ImageDraw.Draw(color), ImageDraw.Draw(rough), ImageDraw.Draw(metal)
METALLIQUES = {"Ferrailleur", "Forgeron", "TitanDeFer", "Chronodrake"}
for sid in I.IDS:
    for m, hx in enumerate(I.couleurs(sid)):
        rgb = [int(hx[i:i + 2], 16) for i in (0, 2, 4)]
        for k, f in enumerate(NUANCES):
            c = [round(v * f) for v in rgb]
            if k == 2:  # facette claire : tire vers le blanc
                c = [round(v + (255 - v) * 0.16) for v in rgb]
            x, y = I.cellule(sid, m, k)
            box = (x * PX, y * PX, (x + 1) * PX - 1, (y + 1) * PX - 1)
            dc.rectangle(box, fill=tuple(c))
            r, me = FINITION[m]
            if sid in METALLIQUES and m in (0, 2):
                r, me = 0.35, 0.6
            dr.rectangle(box, fill=round(r * 255))
            dm.rectangle(box, fill=round(me * 255))
out = os.path.join(ROOT, "blender", "dragons_v3")
os.makedirs(out, exist_ok=True)
color.save(os.path.join(out, "Palette_Color.png"))
rough.save(os.path.join(out, "Palette_Roughness.png"))
metal.save(os.path.join(out, "Palette_Metalness.png"))
print("palette", N, "px,", len(I.IDS), "espèces")
