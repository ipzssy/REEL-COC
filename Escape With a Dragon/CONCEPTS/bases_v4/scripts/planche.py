# Planches V4 (Python + Pillow, sans Blender) : plans légendés 2/4/6/8, planche par concept, planche d'échelle,
# planche de comparaison. Entrées : ../rendus/<concept>_*.jpg et <concept>_plan.json produits par concept_<nom>.py.
import json, os
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, ".."))
REN = os.path.join(ROOT, "rendus")
PLANS = os.path.join(ROOT, "plans")
os.makedirs(PLANS, exist_ok=True)
FOND, CADRE, OR, SOMBRE, CLAIR = (30, 20, 54), (44, 30, 80), (230, 172, 60), (26, 11, 4), (232, 228, 248)
NOMS = {"sanctuaire": "Sanctuaire enchanté", "forteresse": "Forteresse draconique", "celeste": "Royaume céleste"}
CONCEPTS = ("sanctuaire", "forteresse", "celeste")
LETTRE = {"collecteur": "C", "incubateur": "I", "station": "F", "vente": "V", "entree": "E"}
COUL = {"collecteur": (160, 90, 255), "incubateur": (255, 70, 90), "station": (40, 170, 255), "vente": (255, 210, 40),
        "entree": (60, 220, 120)}


def font(sz, bold=True):
    for n in (("segoeuib.ttf" if bold else "segoeui.ttf"), ("arialbd.ttf" if bold else "arial.ttf")):
        try:
            return ImageFont.truetype("C:/Windows/Fonts/" + n, sz)
        except OSError:
            pass
    return ImageFont.load_default()


def titre(g, x, y, txt, sz=40, coul=(255, 214, 90), anchor="la"):
    g.text((x, y), txt, fill=coul, font=font(sz), stroke_width=max(2, sz // 12), stroke_fill=SOMBRE, anchor=anchor)


def img(path, w, h):
    if not os.path.exists(path):
        im = Image.new("RGB", (w, h), (60, 60, 60))
        ImageDraw.Draw(im).text((10, 10), "manquant : " + os.path.basename(path), fill="white", font=font(18))
        return im
    im = Image.open(path).convert("RGB")
    r = max(w / im.width, h / im.height)
    im = im.resize((int(im.width * r + 0.5), int(im.height * r + 0.5)), Image.LANCZOS)
    l, t = (im.width - w) // 2, (im.height - h) // 2
    return im.crop((l, t, l + w, t + h))


def cadenas(g, x, y, s, coul=(255, 205, 70)):
    g.arc([x - s * 0.45, y - s * 1.05, x + s * 0.45, y - s * 0.15], 180, 360, fill=SOMBRE, width=max(3, int(s * 0.32)))
    g.arc([x - s * 0.45, y - s * 1.05, x + s * 0.45, y - s * 0.15], 180, 360, fill=coul, width=max(2, int(s * 0.2)))
    g.rounded_rectangle([x - s * 0.7, y - s * 0.55, x + s * 0.7, y + s * 0.55], int(s * 0.2), fill=coul, outline=SOMBRE, width=3)


def plan_annote(concept, n, size=760, legende=True):
    js = json.load(open(os.path.join(REN, f"{concept}_plan.json"), encoding="utf-8"))
    base = img(os.path.join(REN, f"{concept}_dessus_{n}.jpg"), 1000, 1000).convert("RGBA")
    W = base.width
    cx, cz = js["centre"]
    S = js["cote"]

    def px(x, z):  # caméra de dessus tournée de 180° : entrée en bas, +x local à gauche (vue depuis la place)
        return ((0.5 - (x - cx) / S) * W, (0.5 - (z - cz) / S) * W)

    ov = Image.new("RGBA", base.size, (0, 0, 0, 0))
    g = ImageDraw.Draw(ov)
    a, b = px(55, 55), px(-55, -55)
    for k in range(0, int(b[0] - a[0]), 22):  # emprise 110 × 110 en pointillés
        for (p0, p1) in (((a[0] + k, a[1]), (a[0] + k + 11, a[1])), ((a[0] + k, b[1]), (a[0] + k + 11, b[1])),
                         ((a[0], a[1] + k), (a[0], a[1] + k + 11)), ((b[0], a[1] + k), (b[0], a[1] + k + 11))):
            g.line([p0, p1], fill=(255, 255, 255, 220), width=3)
    for e in js["elements"]:
        x, y = px(e["x"], e["z"])
        r = 19
        g.ellipse([x - r, y - r, x + r, y + r], fill=COUL[e["type"]] + (235,), outline=SOMBRE, width=3)
        g.text((x, y), LETTRE[e["type"]], fill="white", font=font(24), anchor="mm", stroke_width=2, stroke_fill=SOMBRE)
    for h in js["habitats"]:
        x, y = px(h["x"], h["z"])
        ouvert = h["n"] <= n
        r = 27
        if ouvert:
            g.ellipse([x - r, y - r, x + r, y + r], fill=(255, 140, 30, 240), outline=(255, 255, 255, 255), width=4)
            g.text((x, y), str(h["n"]), fill="white", font=font(32), anchor="mm", stroke_width=3, stroke_fill=SOMBRE)
        else:
            g.ellipse([x - r, y - r, x + r, y + r], fill=(70, 70, 90, 215), outline=(180, 180, 200, 255), width=3)
            g.text((x - 7, y), str(h["n"]), fill=(220, 220, 230), font=font(28), anchor="mm", stroke_width=2, stroke_fill=SOMBRE)
            cadenas(g, x + 15, y + 12, 10)
    # échelle
    x0, y0 = 30, W - 40
    L = 20 / S * W
    g.rectangle([x0 - 8, y0 - 34, x0 + L + 110, y0 + 14], fill=(0, 0, 0, 120))
    g.line([(x0, y0), (x0 + L, y0)], fill="white", width=5)
    g.text((x0 + L + 10, y0), "20 studs", fill="white", font=font(22), anchor="lm")
    out = Image.alpha_composite(base, ov).convert("RGB")
    if legende:
        gg = ImageDraw.Draw(out)
        titre(gg, 22, 16, f"{n} emplacements", 40, (255, 255, 255))
    return out.resize((size, size), Image.LANCZOS)


def legende_plans(g, x, y, sz=22):
    items = [("orange", "habitat débloqué"), ("gris", "habitat visible mais fermé")] + \
            [(t, l) for t, l in (("collecteur", "C collecteur"), ("incubateur", "I incubateur"), ("vente", "V vente"),
                                 ("station", "F station de Force"), ("entree", "E entrée"))]
    for t, lab in items:
        if t == "orange":
            g.ellipse([x, y - 13, x + 26, y + 13], fill=(255, 140, 30), outline="white", width=3)
        elif t == "gris":
            g.ellipse([x, y - 13, x + 26, y + 13], fill=(70, 70, 90), outline=(180, 180, 200), width=3)
            cadenas(g, x + 20, y + 6, 7)
        else:
            g.ellipse([x, y - 13, x + 26, y + 13], fill=COUL[t], outline=SOMBRE, width=3)
        g.text((x + 34, y), lab, fill="white", font=font(sz, False), anchor="lm")
        x += 50 + int(g.textlength(lab, font=font(sz, False)))
    g.text((x + 6, y), "pointillés : parcelle réelle 110 × 110", fill=CLAIR, font=font(sz, False), anchor="lm")


def par_concept(c):
    js = json.load(open(os.path.join(REN, f"{c}_plan.json"), encoding="utf-8"))
    W, H = 2400, 2330
    P = Image.new("RGB", (W, H), FOND)
    g = ImageDraw.Draw(P)
    titre(g, 30, 20, f"{NOMS[c]} — bases V4 : 2 / 4 / 6 / 8 habitats, échelle réelle", 46)
    g.text((32, 84), "PROPOSITION non validée · rendus Blender (pas Roblox) · personnage R15 de 5,25 studs et dragons à leur taille "
                     "de jeu · parcelle réelle 110 × 110 + bande libre de 33", fill=CLAIR, font=font(24, False))
    y = 130
    P.paste(img(os.path.join(REN, f"{c}_aerien_6.jpg"), 1420, 800), (30, y))
    titre(g, 46, y + 10, "Vue aérienne 3/4 — 6 habitats débloqués, 7 et 8 fermés", 30, (255, 255, 255))
    P.paste(img(os.path.join(REN, f"{c}_vol.jpg"), 900, 506), (1470, y))
    titre(g, 1486, y + 10, "Rythme de production", 30, (255, 255, 255))
    g.multiline_text((1476, y + 520), "Le dragon accumule ses orbes près de son habitat,\n"
                                      "puis s'envole de temps en temps vers le collecteur\n"
                                      "le long d'une courbe dégagée (pointillés), dépose\n"
                                      "sa récolte et revient. Plus d'allers-retours\n"
                                      "incessants (proposition : un vol toutes les 30 à 60 s).",
                     fill=CLAIR, font=font(25, False), spacing=8)
    y += 820
    pw = 575
    for j, n in enumerate((2, 4, 6, 8)):
        P.paste(plan_annote(c, n, pw), (30 + j * (pw + 12), y))
    y += pw + 10
    legende_plans(g, 40, y + 18)
    y += 50
    vw = 776
    for j, (v, lab) in enumerate((("joueur_arrivee", "Hauteur du joueur : arrivée par l'entrée"),
                                  ("joueur_habitat1", "Hauteur du joueur : habitat 1 (dragon Moyen)"),
                                  ("joueur_habitat5", "Hauteur du joueur : habitat 5 (dragon Gros)"))):
        P.paste(img(os.path.join(REN, f"{c}_{v}.jpg"), vw, 437), (30 + j * (vw + 11), y))
        titre(g, 42 + j * (vw + 11), y + 8, lab, 25, (255, 255, 255))
    y += 450
    g.text((32, y), "Habitats dans l'ordre de déblocage :", fill=(255, 214, 90), font=font(24))
    hs = [f"{h['n']}. {h['nom']} ({h['taille']}{', perché à ' + str(int(h['hauteur'])) if h['hauteur'] > 3 else ''})"
          for h in js["habitats"]]
    g.text((32, y + 38), "    ".join(hs[:4]), fill=CLAIR, font=font(23, False))
    g.text((32, y + 72), "    ".join(hs[4:]), fill=CLAIR, font=font(23, False))
    P = P.crop((0, 0, W, y + 115))
    P.save(os.path.join(ROOT, f"planche_{c}.png"), optimize=True)
    print("planche :", c)


def echelle():
    W, H = 2400, 830
    P = Image.new("RGB", (W, H), FOND)
    g = ImageDraw.Draw(P)
    titre(g, 30, 20, "Échelle réelle : personnage R15 et dragons de production devant un habitat", 46)
    g.text((32, 84), "Toise graduée tous les 5 studs · personnage R15 standard 5,25 studs · longueurs museau-queue proposées "
                     "(PROVISOIRE) : Petit 10, Moyen 12, Grand 15, Gros 18 · le gardien de biome fait 28 de corps (×1,3 à l'écran)",
             fill=CLAIR, font=font(22, False))
    w = 776
    for j, c in enumerate(CONCEPTS):
        P.paste(img(os.path.join(REN, f"{c}_echelle.jpg"), w, 437), (30 + j * (w + 11), 140))
        titre(g, 42 + j * (w + 11), 148, NOMS[c], 28, (255, 255, 255))
    txt = ("Ce que montre la planche : à la taille de jeu, un dragon Moyen (12) n'est guère plus haut que le personnage (≈ 6 contre 5,25) ;\n"
           "un Gros (18) le dépasse nettement (≈ 8,7). Un habitat doit donc mesurer environ 12 à 17 de large et 10 à 15 de haut :\n"
           "c'est ce que font les 24 habitats V4. Le dragon de référence utilisé partout est Braisillon (dragons_v2), seul modèle animé\n"
           "disponible ; le dragon de départ du CHANTIER 3 le remplacera. Aujourd'hui le jeu n'agrandit PAS les dragons selon leur\n"
           "taille (seule la puissance change) : les tailles visuelles ci-dessus sont une proposition à valider.")
    g.multiline_text((32, 610), txt, fill=CLAIR, font=font(25, False), spacing=10)
    P.save(os.path.join(ROOT, "planche_echelle.png"), optimize=True)
    print("planche : echelle")


def comparaison():
    W = 2460
    colw, gut = 790, 25
    H = 2160
    P = Image.new("RGB", (W, H), FOND)
    g = ImageDraw.Draw(P)
    titre(g, 30, 18, "Bases V4 : 3 concepts × 2 / 4 / 6 / 8 habitats, à l'échelle réelle", 48)
    g.text((32, 84), "PROPOSITION non validée · rendus Blender (pas Roblox) · habitats tous différents, débloqués progressivement "
                     "(fermés mais visibles) · 6 = objectif principal, 8 = seulement si la qualité reste excellente",
           fill=CLAIR, font=font(23, False))
    for i, c in enumerate(CONCEPTS):
        x0, y0 = 30 + i * (colw + gut), 140
        g.rounded_rectangle([x0 - 8, y0 - 8, x0 + colw + 8, H - 80], 18, fill=CADRE, outline=OR, width=4)
        titre(g, x0 + 14, y0 + 2, f"{i + 1}. {NOMS[c]}", 36)
        y = y0 + 58
        P.paste(img(os.path.join(REN, f"{c}_aerien_6.jpg"), colw - 20, 445), (x0 + 10, y))
        y += 455
        pw = (colw - 20 - 10) // 2
        for j, n in enumerate((2, 4, 6, 8)):
            P.paste(plan_annote(c, n, pw), (x0 + 10 + (j % 2) * (pw + 10), y + (j // 2) * (pw + 10)))
        y += 2 * pw + 30
        for v, lab in (("joueur_arrivee", "Joueur : arrivée"), ("joueur_habitat1", "Joueur : devant l'habitat 1")):
            P.paste(img(os.path.join(REN, f"{c}_{v}.jpg"), colw - 20, 300), (x0 + 10, y))
            titre(g, x0 + 22, y + 6, lab, 24, (255, 255, 255))
            y += 310
    legende_plans(g, 40, H - 42, 21)
    P.save(os.path.join(ROOT, "planche_comparaison.png"), optimize=True)
    print("planche : comparaison")


if __name__ == "__main__":
    for c in CONCEPTS:
        for n in (2, 4, 6, 8):
            plan_annote(c, n, 1000).save(os.path.join(PLANS, f"{c}_plan_{n}.jpg"), quality=88)
        par_concept(c)
    echelle()
    comparaison()
