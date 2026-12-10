# Planche-contact des aperçus : python tools/planche_dragons.py <sortie.jpg> <colonnes> <Espece|Famille|Rareté ...>
import sys, os, json, io
sys.dont_write_bytecode = True
from PIL import Image, ImageDraw, ImageFont
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
D = json.load(io.open(os.path.join(ROOT, "DRAGON_DATABASE.json"), encoding="utf-8"))["dragons"]
out, cols, sel = sys.argv[1], int(sys.argv[2]), sys.argv[3:]
src = os.environ.get("SRC", os.path.join(ROOT, "blender", "dragons_v3", "apercus"))
it = [d for d in D if d["id"] in sel or d["archetype"] in sel or d["rarity"] in sel or "tous" in sel]
it = [d for d in it if os.path.exists(os.path.join(src, d["id"] + ".png"))]
T = int(os.environ.get("TAILLE", "400"))
lig = (len(it) + cols - 1) // cols
img = Image.new("RGB", (cols * T, lig * (T + 26)), (24, 22, 34))
dr = ImageDraw.Draw(img)
f = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", 17)
for k, d in enumerate(it):
    x, y = k % cols * T, k // cols * (T + 26)
    img.paste(Image.open(os.path.join(src, d["id"] + ".png")).convert("RGB").resize((T, T)), (x, y))
    dr.text((x + 8, y + T + 3), f"{d['name']} · {d['rarity']} · {d['archetype']}", fill=(255, 255, 255), font=f)
img.save(out, quality=88)
print(len(it), img.size)
