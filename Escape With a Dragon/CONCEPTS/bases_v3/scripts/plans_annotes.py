# Légende les vues de dessus Blender (rendus/<concept>_<n>_dessus.jpg + _plan.json) : repères, chemins, emprise, échelle.
# Sortie : CONCEPTS/bases_v3/plans/<concept>_<n>_plan.png (1400 × 1000). Python + Pillow, sans Blender.
import json, os, math
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
REN = os.environ.get("RENDUS", os.path.join(HERE, "..", "rendus"))
OUT = os.path.join(HERE, "..", "plans")
os.makedirs(OUT, exist_ok=True)
F = "C:/Windows/Fonts/"


def font(sz, bold=True):
    for n in (("segoeuib.ttf" if bold else "segoeui.ttf"), ("arialbd.ttf" if bold else "arial.ttf")):
        try:
            return ImageFont.truetype(F + n, sz)
        except OSError:
            pass
    return ImageFont.load_default()


NOMS = {"sanctuaire": "Sanctuaire enchanté", "forteresse": "Forteresse draconique", "celeste": "Royaume céleste"}
ELEM = {"sanctuaire": {"taniere": "Grotte moussue", "collecteur": "Puits de lune", "incubateur": "Nid de racines",
                       "station": "Cercle des menhirs (Force)", "vente": "Comptoir-champignon", "entree": "Arche de racines"},
        "forteresse": {"taniere": "Alcôve voûtée", "collecteur": "Creuset-brasier", "incubateur": "Couveuse de forge",
                       "station": "Cour d'armes (Force)", "vente": "Comptoir du marché", "entree": "Porte fortifiée"},
        "celeste": {"taniere": "Pavillon sur terrasse", "collecteur": "Astrolabe solaire", "incubateur": "Autel du soleil",
                    "station": "Arène des vents (Force)", "vente": "Kiosque", "entree": "Arche céleste"}}
COUL = {"taniere": (255, 140, 30), "collecteur": (160, 90, 255), "incubateur": (255, 70, 90), "station": (40, 170, 255),
        "vente": (255, 210, 40), "entree": (60, 220, 120)}
LETTRE = {"collecteur": "C", "incubateur": "I", "station": "F", "vente": "V", "entree": "E"}
SOMBRE = (26, 11, 4)


def annoter(concept, n, legende=True):
    js = os.path.join(REN, f"{concept}_{n}_plan.json")
    im = os.path.join(REN, f"{concept}_{n}_dessus.jpg")
    if not (os.path.exists(js) and os.path.exists(im)):
        return None
    d = json.load(open(js, encoding="utf-8"))
    base = Image.open(im).convert("RGBA")
    W, H = base.size
    cx, cz = d["centre"]
    S = d["cote"]

    def px(x, z):  # caméra de dessus tournée de 180° : entrée en bas, +x local à gauche (vue depuis la place)
        return ((0.5 - (x - cx) / S) * W, (0.5 - (z - cz) / S) * H)

    k = W / S
    ov = Image.new("RGBA", base.size, (0, 0, 0, 0))
    g = ImageDraw.Draw(ov)
    # emprise : parcelle 110 × 110 et bande libre de 33
    a, b = px(55, 55), px(-55, -55)
    g.rectangle([a[0], a[1], b[0], b[1]], outline=(255, 255, 255, 200), width=3)
    c1, c2 = px(55, -55), px(-55, -88)
    for xx in range(int(c1[0]), int(c2[0]), 18):
        g.line([(xx, c1[1]), (xx + 9, c1[1])], fill=(255, 255, 255, 170), width=2)
        g.line([(xx, c2[1]), (xx + 9, c2[1])], fill=(255, 255, 255, 170), width=2)
    for yy in range(int(c1[1]), int(c2[1]), 18):
        g.line([(c1[0], yy), (c1[0], yy + 9)], fill=(255, 255, 255, 170), width=2)
        g.line([(c2[0], yy), (c2[0], yy + 9)], fill=(255, 255, 255, 170), width=2)
    els = d["elements"]
    col = next(e for e in els if e["type"] == "collecteur")
    ven = next(e for e in els if e["type"] == "vente")

    def fleche(p, q, coul, w=5, tiret=False):
        (x1, y1), (x2, y2) = p, q
        L = math.hypot(x2 - x1, y2 - y1)
        if L < 1:
            return
        ux, uy = (x2 - x1) / L, (y2 - y1) / L
        if tiret:
            t = 0
            while t < L - 22:
                g.line([(x1 + ux * t, y1 + uy * t), (x1 + ux * min(t + 14, L - 22), y1 + uy * min(t + 14, L - 22))], fill=coul, width=w)
                t += 24
        else:
            g.line([(x1, y1), (x2 - ux * 18, y2 - uy * 18)], fill=coul, width=w)
        g.polygon([(x2, y2), (x2 - ux * 22 - uy * 11, y2 - uy * 22 + ux * 11), (x2 - ux * 22 + uy * 11, y2 - uy * 22 - ux * 11)], fill=coul)

    # chemins de jeu : production (tanière → collecteur), lézards (collecteur → vente), joueur (entrée → collecteur)
    for e in els:
        if e["type"] == "taniere":
            dx, dz = col["x"] - e["x"], col["z"] - e["z"]
            L = math.hypot(dx, dz)
            p = px(e["x"] + dx / L * e["r"], e["z"] + dz / L * e["r"])
            q = px(col["x"] - dx / L * (col["r"] + 1), col["z"] - dz / L * (col["r"] + 1))
            fleche(p, q, (255, 150, 40, 230), 4, True)
    fleche(px(col["x"] + 4, col["z"] - col["r"]), px(ven["x"] - ven["r"] * 0.4, ven["z"] + ven["r"]), (255, 215, 50, 240), 5, True)
    fleche(px(0, -86), px(0, -60), (90, 230, 130, 230), 6)
    # repères
    fb, fp = font(int(22 * k / 6.1)), font(int(16 * k / 6.1))
    for e in els:
        x, y = px(e["x"], e["z"])
        r = max(e["r"] * k, 16)
        coul = COUL[e["type"]]
        if e["type"] == "entree":
            g.line([px(-22, -55), px(22, -55)], fill=(*coul, 255), width=7)
        else:
            g.ellipse([x - r, y - r, x + r, y + r], outline=(*coul, 255), width=4)
        lab = str(e.get("n")) if e["type"] == "taniere" else LETTRE[e["type"]]
        rr = 17 * k / 6.1
        ty = y if e["type"] != "entree" else y + 4 * k
        g.ellipse([x - rr, ty - rr, x + rr, ty + rr], fill=(*coul, 255), outline=(*SOMBRE, 255), width=4)
        g.text((x, ty), lab, fill=(255, 255, 255, 255), font=fb, anchor="mm", stroke_width=3, stroke_fill=SOMBRE)
    # échelle 20 studs
    sx, sy = 30, H - 40
    g.rectangle([sx - 8, sy - 34, sx + 20 * k + 50, sy + 14], fill=(0, 0, 0, 120))
    g.line([(sx, sy), (sx + 20 * k, sy)], fill=(255, 255, 255, 255), width=5)
    g.text((sx + 20 * k + 8, sy), "20 studs", fill="white", font=fp, anchor="lm")
    g.text((sx, sy - 22), "vu de dessus, depuis la place", fill="white", font=fp, anchor="lm")
    img = Image.alpha_composite(base, ov)
    if not legende:
        return img
    # panneau de légende
    P_ = Image.new("RGBA", (W + 420, H), (34, 22, 60, 255))
    P_.paste(img, (0, 0))
    g = ImageDraw.Draw(P_)
    g.rectangle([W, 0, W + 420, H], fill=(40, 26, 72, 255))
    g.rectangle([W + 6, 6, W + 414, H - 6], outline=(214, 160, 50, 255), width=4)
    g.text((W + 30, 40), NOMS[concept], fill=(255, 214, 90), font=font(34), stroke_width=3, stroke_fill=SOMBRE)
    g.text((W + 30, 88), f"{n} emplacements de dragons", fill="white", font=font(26), stroke_width=2, stroke_fill=SOMBRE)
    yy = 150
    noms = ELEM[concept]
    for t in ("taniere", "collecteur", "incubateur", "station", "vente", "entree"):
        coul = COUL[t]
        g.ellipse([W + 30, yy - 16, W + 62, yy + 16], fill=coul, outline=SOMBRE, width=3)
        lab = "1-" + str(n) if t == "taniere" else LETTRE[t]
        g.text((W + 46, yy), lab if len(lab) == 1 else "#", fill="white", font=font(18), anchor="mm", stroke_width=2, stroke_fill=SOMBRE)
        txt = noms[t] + (f" ×{n}" if t == "taniere" else "")
        g.text((W + 76, yy), txt, fill="white", font=font(22, False), anchor="lm")
        yy += 50
    yy += 10
    for coul, txt, tir in (((255, 150, 40), "production : tanière → collecteur", True),
                           ((255, 215, 50), "lézards : collecteur → vente", True),
                           ((90, 230, 130), "arrivée du joueur (place)", False)):
        if tir:
            for xx in range(W + 30, W + 66, 14):
                g.line([(xx, yy), (xx + 8, yy)], fill=coul, width=5)
        else:
            g.line([(W + 30, yy), (W + 66, yy)], fill=coul, width=6)
        g.text((W + 76, yy), txt, fill="white", font=font(20, False), anchor="lm")
        yy += 42
    yy += 10
    g.text((W + 30, yy), "Trait blanc : parcelle 110 × 110\nPointillés : bande libre de 33\n(station de Force existante)",
           fill=(220, 220, 240), font=font(19, False), spacing=6)
    return P_


if __name__ == "__main__":
    for c in ("sanctuaire", "forteresse", "celeste"):
        for n in (4, 6, 8):
            im = annoter(c, n)
            if im:
                p = os.path.join(OUT, f"{c}_{n}_plan.png")
                im.convert("RGB").save(p)
                print("plan :", p)
