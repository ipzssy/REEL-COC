# Planche-contact des lézards : python tools/planche_lezards.py <sortie.jpg> <colonnes> <Espece|Morphologie|tous ...>
import sys, os
sys.dont_write_bytecode = True
from PIL import Image, ImageDraw, ImageFont
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
sys.path.insert(0, os.path.join(ROOT, "blender", "scripts"))
import lezard_identites as I
out, cols, sel = sys.argv[1], int(sys.argv[2]), sys.argv[3:]
src = os.path.join(ROOT, "blender", "lezards_v7", "apercus")
it = [i for i in I.IDS if (i in sel or I.ESPECES[i]["morpho"] in sel or "tous" in sel) and os.path.exists(os.path.join(src, i + ".png"))]
T = int(os.environ.get("TAILLE", "400"))
img = Image.new("RGB", (cols * T, (len(it) + cols - 1) // cols * (T + 26)), (24, 22, 34))
dr, f = ImageDraw.Draw(img), ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", 16)
for k, i in enumerate(it):
    x, y = k % cols * T, k // cols * (T + 26)
    img.paste(Image.open(os.path.join(src, i + ".png")).convert("RGB").resize((T, T)), (x, y))
    dr.text((x + 8, y + T + 3), f"{i} · {I.ESPECES[i]['morpho']}", fill=(255, 255, 255), font=f)
img.save(out, quality=88)
print(len(it), img.size)
