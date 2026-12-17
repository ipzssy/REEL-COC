# Planches de comparaison : planche_comparaison.png (3 concepts côte à côte + plans 4/6/8) et planche_<concept>.png
# (vues 3/4 et plans légendés des 3 configurations). Python + Pillow, sans Blender.
import os
from PIL import Image, ImageDraw
import plans_annotes as PA

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, ".."))
REN = os.path.join(ROOT, "rendus")
PLANS = os.path.join(ROOT, "plans")
ACTUEL = os.path.abspath(os.path.join(ROOT, "..", "..", "SUIVI_VISUEL", "2026-12-17_corrections_reel", "apres_bases_vue_haute.jpg"))
FOND, CADRE, OR, SOMBRE = (30, 20, 54), (44, 30, 80), (230, 172, 60), PA.SOMBRE
f = PA.font

RESUME = {
    "sanctuaire": ["Clairière sacrée ceinte d'arbres, arche de racines",
                   "Tanières : grottes moussues en couronne",
                   "Collecteur : puits de lune et menhirs runiques",
                   "Incubateur : nid de racines · Force : menhirs"],
    "forteresse": ["Cour pavée, remparts bas, tours et porte fortifiée",
                   "Tanières : alcôves voûtées dans les murs",
                   "Collecteur : creuset d'or sur pattes de dragon",
                   "Incubateur : couveuse de forge · Force : cour d'armes"],
    "celeste": ["Jardin de marbre et d'or bordé de nuages",
                "Tanières : pavillons sur terrasses surélevées",
                "Collecteur : astrolabe solaire au-dessus d'une vasque",
                "Incubateur : autel du soleil · Force : arène des vents"],
}


def cadre(img, w, h):
    im = Image.open(img).convert("RGB") if isinstance(img, str) else img.convert("RGB")
    im = im.resize((w, int(im.height * w / im.width)), Image.LANCZOS)
    if im.height > h:
        top = (im.height - h) // 2
        im = im.crop((0, top, w, top + h))
    return im


def titre(g, x, y, txt, sz=40, coul=(255, 214, 90), anchor="la"):
    g.text((x, y), txt, fill=coul, font=f(sz), stroke_width=max(2, sz // 12), stroke_fill=SOMBRE, anchor=anchor)


def comparaison():
    W, colw, gut = 2460, 780, 30
    H = 1250
    P = Image.new("RGB", (W, H), FOND)
    g = ImageDraw.Draw(P)
    titre(g, 30, 22, "Bases V3 : 3 concepts de base compacte et vivante", 46)
    g.text((32, 86), "PROPOSITION non validée · rendus Blender (pas Roblox) · vue 3/4 avec 6 emplacements, plans 4 / 6 / 8 · "
                     "même emprise que la base actuelle (110 × 110 + bande libre de 33)", fill=(225, 220, 245), font=f(22, False))
    if os.path.exists(ACTUEL):
        a = cadre(ACTUEL, 300, 138)
        P.paste(a, (W - 330, 14))
        g.rectangle([W - 332, 12, W - 28, 154], outline=OR, width=3)
        g.text((W - 340, 140), "actuel : 21 emplacements", fill=(255, 255, 255), font=f(18), anchor="rs", stroke_width=2, stroke_fill=SOMBRE)
    for i, c in enumerate(("sanctuaire", "forteresse", "celeste")):
        x0 = 30 + i * (colw + gut)
        y0 = 170
        g.rounded_rectangle([x0 - 8, y0 - 8, x0 + colw + 8, H - 110], 18, fill=CADRE, outline=OR, width=4)
        titre(g, x0 + 14, y0 + 6, f"{i + 1}. {PA.NOMS[c]}", 34)
        hero = os.path.join(REN, f"{c}_6_34.jpg")
        if os.path.exists(hero):
            P.paste(cadre(hero, colw - 20, 430), (x0 + 10, y0 + 60))
        y1 = y0 + 505
        pw = (colw - 20 - 2 * 12) // 3
        for j, n in enumerate((4, 6, 8)):
            im = PA.annoter(c, n, legende=False)
            if im is None:
                continue
            px = x0 + 10 + j * (pw + 12)
            P.paste(cadre(im, pw, pw), (px, y1 + 34))
            titre(g, px + pw // 2, y1 + 2, f"{n} emplacements", 24, (255, 255, 255), "ma")
        y2 = y1 + 34 + pw + 18
        for k, t in enumerate(RESUME[c]):
            g.text((x0 + 16, y2 + k * 32), "• " + t, fill=(235, 232, 250), font=f(22, False))
    # légende commune
    yy = H - 70
    x = 40
    for t in ("taniere", "collecteur", "incubateur", "station", "vente", "entree"):
        lab = {"taniere": "#  tanières", "collecteur": "C  collecteur d'orbes", "incubateur": "I  incubateur",
               "station": "F  station de Force", "vente": "V  vente", "entree": "E  entrée"}[t]
        g.ellipse([x, yy - 14, x + 28, yy + 14], fill=PA.COUL[t], outline=SOMBRE, width=3)
        g.text((x + 38, yy), lab, fill="white", font=f(22), anchor="lm")
        x += 70 + int(g.textlength(lab, font=f(22)))
    g.text((x + 10, yy), "flèches : production (orange), lézards (jaune), arrivée (vert)", fill=(220, 220, 240), font=f(20, False), anchor="lm")
    out = os.path.join(ROOT, "planche_comparaison.png")
    P.save(out)
    print("planche :", out)


def par_concept(c):
    W, cw = 2440, 800
    H = 140 + 450 + 40 + 571 + 30
    P = Image.new("RGB", (W, H), FOND)
    g = ImageDraw.Draw(P)
    titre(g, 30, 24, f"{PA.NOMS[c]} : 4, 6 et 8 emplacements", 44)
    g.text((32, 86), "PROPOSITION non validée · rendus Blender · même emprise que la base actuelle", fill=(225, 220, 245), font=f(22, False))
    for j, n in enumerate((4, 6, 8)):
        x = 20 + j * (cw + 10)
        v = os.path.join(REN, f"{c}_{n}_34.jpg")
        if os.path.exists(v):
            P.paste(cadre(v, cw, 450), (x, 140))
            titre(g, x + 16, 150, f"{n} emplacements", 30, (255, 255, 255))
        im = PA.annoter(c, n)
        if im is not None:
            P.paste(cadre(im, cw, 571), (x, 140 + 450 + 30))
    out = os.path.join(ROOT, f"planche_{c}.png")
    P.save(out)
    print("planche :", out)


if __name__ == "__main__":
    comparaison()
    for c in ("sanctuaire", "forteresse", "celeste"):
        par_concept(c)
