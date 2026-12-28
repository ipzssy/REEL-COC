# Planche-contact d'un dossier de rendus (Python système + Pillow).
# Usage : python planche.py <sortie.jpg> <colonnes> <image> [<image> ...]   (une image « a=b.jpg » reçoit l'étiquette « a »)
import sys, os
from PIL import Image, ImageDraw, ImageFont

sortie, col = sys.argv[1], int(sys.argv[2])
L = []
for x in sys.argv[3:]:
    nom, ch = x.split("=", 1) if "=" in x else (os.path.splitext(os.path.basename(x))[0], x)
    if os.path.exists(ch):
        L.append((nom, Image.open(ch).convert("RGB")))
w = max(i.width for _, i in L)
h = max(i.height for _, i in L)
lig = (len(L) + col - 1) // col
P = Image.new("RGB", (col * (w + 6) + 6, lig * (h + 6) + 6), (24, 24, 30))
d = ImageDraw.Draw(P)
f = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", 18)
for k, (nom, im) in enumerate(L):
    x, y = 6 + (k % col) * (w + 6), 6 + (k // col) * (h + 6)
    P.paste(im, (x, y))
    b = d.textbbox((x + 8, y + 6), nom, font=f)
    d.rectangle((b[0] - 5, b[1] - 4, b[2] + 5, b[3] + 4), fill=(0, 0, 0))
    d.text((x + 8, y + 6), nom, font=f, fill=(255, 255, 255))
P.save(sortie, quality=90)
print(sortie, P.size)
