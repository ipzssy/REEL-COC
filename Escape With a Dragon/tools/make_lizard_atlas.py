# Regroupe les textures cuites des lézards par 4 (1024 px) : python tools/make_lizard_atlas.py
# Ordre = IDS de lezard_identites.py ; quart = index % 4 (haut gauche, haut droite, bas gauche, bas droite).
import sys, os
sys.dont_write_bytecode = True
from PIL import Image
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
sys.path.insert(0, os.path.join(ROOT, "blender", "scripts"))
import lezard_identites as I
D = os.path.join(ROOT, "blender", "lezards_v7")
os.makedirs(os.path.join(D, "atlas"), exist_ok=True)
for k in range(0, len(I.IDS), 4):
    im = Image.new("RGB", (1024, 1024))
    for q, sid in enumerate(I.IDS[k:k + 4]):
        im.paste(Image.open(os.path.join(D, "textures", sid + ".png")).convert("RGB"), (q % 2 * 512, q // 2 * 512))
    im.save(os.path.join(D, "atlas", f"Lezards_{k // 4 + 1:02d}.png"), optimize=True)
print("atlas", (len(I.IDS) + 3) // 4)
