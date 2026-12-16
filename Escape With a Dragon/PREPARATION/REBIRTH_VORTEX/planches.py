"""Planches de PRÉPARATION Rebirth / vortex (2026-12-16) — dessins 2D originaux, NON STUDIO.

Produit dans ce dossier :
  planche_1_douze_stades.png      — les 12 identités de stade (vortex + Calice draconique + palette + bonus)
  planche_2_storyboard_rebirth.png — story-board plan par plan de la cinématique (exemple : stade 5)
  planche_3_calice_pieces.png      — vue éclatée du dispositif magique (pièces Blender à modéliser)
Usage : python PREPARATION/REBIRTH_VORTEX/planches.py   (Pillow seul)
Rien ici n'est un rendu du jeu : ce sont des intentions visuelles à valider.
"""
import math
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ICI = Path(__file__).parent
F = "C:/Windows/Fonts/"


def police(nom: str, t: int) -> ImageFont.FreeTypeFont:
    try:
        return ImageFont.truetype(F + nom, t)
    except OSError:
        return ImageFont.truetype(F + "arialbd.ttf", t)


TITRE = lambda t: police("GeorgiaPro-Black.ttf", t)  # noqa: E731
SOUS = lambda t: police("GeorgiaPro-Bold.ttf", t)  # noqa: E731
TXT = lambda t: police("segoeui.ttf", t)  # noqa: E731
TXTB = lambda t: police("segoeuib.ttf", t)  # noqa: E731

OR = (238, 196, 92)
OR_SOMBRE = (150, 108, 40)
PIERRE = (92, 84, 110)
PIERRE_C = (140, 130, 160)
NUIT = (18, 14, 34)

# ---------------------------------------------------------------- données des stades (README §1)
# n, nom du vortex, titre du stade, biome conquis, cœur, bord, étincelles, signature, bonus affiché
STADES = [
    (1, "Émeraude", "Sylve-Racine", "Forêt ancestrale", (40, 230, 140), (20, 140, 70), (215, 255, 190), "feuilles", "Titre « Éveillé » · ×1,5"),
    (2, "Solaire", "Sable d'Or", "Désert oublié", (255, 190, 40), (255, 110, 30), (255, 245, 200), "sable", "Bannière de base · ×2"),
    (3, "Feu-follet", "Brume-Lune", "Marais mystérieux", (120, 255, 120), (150, 60, 220), (225, 255, 205), "follets", "+1 lézard actif · ×2,5"),
    (4, "Glacier", "Couronne de givre", "Royaume glacé", (170, 235, 255), (80, 150, 255), (255, 255, 255), "glace", "+1 couveuse · ×3"),
    (5, "Écarlate", "Cœur de forge", "Terres volcaniques", (255, 70, 40), (255, 170, 40), (255, 230, 160), "braises", "+1 % vol · ×3,5"),
    (6, "Tempête", "Œil de l'orage", "Vallée électrique", (255, 240, 80), (60, 140, 255), (255, 255, 220), "eclairs", "+1 lézard actif · ×4"),
    (7, "Prisme", "Cathédrale de cristal", "Grottes de cristal", (120, 240, 255), (255, 120, 230), (255, 255, 255), "prismes", "Perchoirs de cristal · ×4,5"),
    (8, "Céleste", "Halo des nues", "Royaume céleste", (255, 185, 70), (255, 115, 170), (255, 225, 160), "plumes", "+1 couveuse · ×5"),
    (9, "Abysses", "Spirale corrompue", "Terres corrompues", (90, 60, 255), (255, 60, 200), (170, 255, 70), "epines", "+1 lézard actif · ×5,5"),
    (10, "Néant", "Puits du néant", "Royaume du néant", (60, 20, 110), (170, 60, 255), (255, 255, 255), "fragments", "+1 % vol · ×6"),
    (11, "Cosmique", "Nébuleuse primordiale", "Dimension primordiale", (255, 90, 200), (90, 200, 255), (255, 255, 255), "etoiles", "Aura de monture · ×6,5"),
    (12, "Couronne", "Couronne du Dragon-Roi", "Maîtrise (1re étoile)", (255, 215, 110), (255, 90, 200), (120, 210, 255), "couronne", "Étoile de maîtrise · ×7"),
]


def melange(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def fond(w, h, haut=(34, 22, 64), bas=NUIT):
    im = Image.new("RGB", (w, h), bas)
    d = ImageDraw.Draw(im)
    for y in range(h):
        d.line([(0, y), (w, y)], fill=melange(haut, bas, y / h))
    return im


def lueur(calque: Image.Image, rayon: int) -> Image.Image:
    return Image.alpha_composite(calque.filter(ImageFilter.GaussianBlur(rayon)), calque)


# ---------------------------------------------------------------- Calice draconique (dispositif magique)
def calice(d: ImageDraw.ImageDraw, cx: float, by: float, s: float, accent, stade: int = 0):
    """Dessine le Calice vu de face : socle octogonal à runes, deux griffes-colonnes, anneau d'or, cristal-cœur."""
    # socle à deux gradins
    for k, (lw, hh, col) in enumerate(((70, 12, PIERRE), (56, 10, PIERRE_C))):
        y0 = by - (k + 1) * hh * s - k * 2 * s
        d.polygon([(cx - lw * s, y0 + hh * s), (cx + lw * s, y0 + hh * s), (cx + (lw - 8) * s, y0), (cx - (lw - 8) * s, y0)], fill=col, outline=(40, 34, 56))
    d.line([(cx - 60 * s, by - 13 * s), (cx + 60 * s, by - 13 * s)], fill=OR, width=max(1, int(2 * s)))
    # runes du socle (couleur du stade)
    for i in range(-3, 4):
        x = cx + i * 15 * s
        d.line([(x - 3 * s, by - 6 * s), (x, by - 10 * s), (x + 3 * s, by - 6 * s)], fill=accent, width=max(1, int(2 * s)))
    top = by - 34 * s
    # griffes-colonnes (pattes de dragon stylisées) qui tiennent l'anneau
    for sgn in (-1, 1):
        x0 = cx + sgn * 44 * s
        pts = [(x0 - 7 * s, top), (x0 + 7 * s, top), (x0 + sgn * 6 * s + 5 * s, top - 46 * s), (x0 + sgn * 14 * s, top - 70 * s),
               (x0 + sgn * 2 * s, top - 62 * s), (x0 + sgn * 2 * s - 6 * s, top - 44 * s)]
        d.polygon(pts, fill=(70, 62, 88), outline=(36, 30, 50))
        for j in range(3):  # serres dorées
            gx = x0 + sgn * (10 - j * 7) * s
            d.polygon([(gx, top - 64 * s), (gx - sgn * 8 * s, top - 80 * s), (gx - sgn * 2 * s, top - 64 * s)], fill=OR, outline=OR_SOMBRE)
    # anneau-collecteur (remplace l'entonnoir) : ellipse d'or + liseré de runes
    ry = top - 74 * s
    d.ellipse([cx - 56 * s, ry - 13 * s, cx + 56 * s, ry + 13 * s], outline=OR, width=max(2, int(5 * s)))
    d.ellipse([cx - 48 * s, ry - 9 * s, cx + 48 * s, ry + 9 * s], outline=accent, width=max(1, int(2 * s)))
    # gueule de dragon sculptée vers la goulotte (devant)
    d.polygon([(cx - 12 * s, top - 4 * s), (cx + 12 * s, top - 4 * s), (cx + 8 * s, top + 8 * s), (cx - 8 * s, top + 8 * s)], fill=OR_SOMBRE, outline=(60, 40, 10))
    d.ellipse([cx - 5 * s, top + 1 * s, cx + 5 * s, top + 7 * s], fill=accent)
    return ry


def cristal(d, cx, cy, s, coeur, bord):
    pts = [(cx, cy - 16 * s), (cx + 8 * s, cy - 2 * s), (cx, cy + 14 * s), (cx - 8 * s, cy - 2 * s)]
    d.polygon(pts, fill=coeur + (255,), outline=bord + (255,))
    d.line([(cx, cy - 16 * s), (cx, cy + 14 * s)], fill=(255, 255, 255, 160), width=1)


# ---------------------------------------------------------------- vortex procédural
def vortex(calque: Image.Image, cx, base_y, haut, larg, coeur, bord, etinc, signature, graine, inverse=False):
    d = ImageDraw.Draw(calque)
    rnd = random.Random(graine)
    n_fil = 7 if signature not in ("feuilles", "sable") else 6
    if signature == "fragments":  # puits du néant : centre sombre, bord lumineux
        for k in range(14, 0, -1):
            t = k / 14
            w = larg * (0.15 + 0.85 * t)
            d.ellipse([cx - w, base_y - haut * t - w * 0.18, cx + w, base_y - haut * t + w * 0.18], outline=bord + (int(40 + 150 * t),), width=3)
        d.ellipse([cx - larg * 0.5, base_y - haut * 0.72 - larg * 0.12, cx + larg * 0.5, base_y - haut * 0.72 + larg * 0.12], fill=(8, 2, 20, 255))
    # filaments en spirale qui s'évasent vers le haut
    for f in range(n_fil):
        ph = f / n_fil * math.tau
        pts = []
        for i in range(70):
            t = i / 69
            r = larg * (0.08 + 0.92 * t**1.5)
            a = ph + t * (5.5 if not inverse else -5.5)
            pts.append((cx + math.cos(a) * r, base_y - t * haut + math.sin(a) * r * 0.22))
        col = melange(coeur, bord, f / max(1, n_fil - 1))
        if signature == "etoiles":
            col = melange((255, 90, 200), (90, 200, 255), f / n_fil) if f % 2 else (255, 230, 120)
        d.line(pts, fill=col + (230,), width=4)
        d.line(pts, fill=(255, 255, 255, 90), width=1)
    # cœur lumineux
    for k in range(6, 0, -1):
        rr = 6 + k * 4
        d.ellipse([cx - rr, base_y - rr * 0.6, cx + rr, base_y + rr * 0.6], fill=coeur + (int(30 + 20 * (6 - k)),))
    # signature du stade
    for _ in range(26):
        t = rnd.random()
        a = rnd.random() * math.tau
        r = larg * (0.1 + 0.95 * t**1.5) * rnd.uniform(0.6, 1.15)
        x, y = cx + math.cos(a) * r, base_y - t * haut + math.sin(a) * r * 0.25
        z = rnd.uniform(3, 7)
        if signature == "feuilles":
            d.ellipse([x - z, y - z * 0.5, x + z, y + z * 0.5], fill=melange(coeur, (120, 200, 60), rnd.random()) + (230,))
        elif signature == "sable":
            d.ellipse([x - 1.6, y - 1.6, x + 1.6, y + 1.6], fill=etinc + (220,))
        elif signature == "follets":
            if rnd.random() < 0.35:
                d.ellipse([x - z, y - z, x + z, y + z], fill=etinc + (200,))
        elif signature == "glace":
            d.polygon([(x, y - z * 1.6), (x + z * 0.6, y), (x, y + z * 1.2), (x - z * 0.6, y)], fill=(230, 250, 255, 230), outline=bord + (255,))
        elif signature == "braises":
            d.ellipse([x - 2.5, y - 2.5, x + 2.5, y + 2.5], fill=rnd.choice([etinc, bord, coeur]) + (240,))
        elif signature == "eclairs":
            if rnd.random() < 0.25:
                p, q = [(x, y)], (x, y)
                for _ in range(4):
                    q = (q[0] + rnd.uniform(-12, 12), q[1] + rnd.uniform(6, 14))
                    p.append(q)
                d.line(p, fill=etinc + (255,), width=2)
        elif signature == "prismes":
            d.polygon([(x, y - z * 1.4), (x + z * 0.7, y + z * 0.6), (x - z * 0.7, y + z * 0.6)], fill=melange(coeur, bord, rnd.random()) + (210,), outline=(255, 255, 255, 220))
        elif signature == "plumes":
            d.line([(x - z, y + z * 0.3), (x + z, y - z * 0.3)], fill=etinc + (230,), width=3)
        elif signature == "epines":
            d.polygon([(x, y - z * 1.8), (x + z * 0.35, y), (x - z * 0.35, y)], fill=etinc + (220,))
        elif signature == "fragments":
            d.polygon([(x - z, y - z * 0.4), (x + z * 0.6, y - z * 0.9), (x + z, y + z * 0.5), (x - z * 0.3, y + z * 0.8)], fill=(70, 60, 90, 255), outline=bord + (255,))
        elif signature == "etoiles":
            d.ellipse([x - 1.8, y - 1.8, x + 1.8, y + 1.8], fill=(255, 255, 255, 240))
        elif signature == "couronne":
            d.ellipse([x - 2, y - 2, x + 2, y + 2], fill=rnd.choice([OR, etinc, bord]) + (240,))
    if signature == "couronne":  # couronne d'or au sommet + étoile
        yy = base_y - haut - 6
        for i in range(7):
            x = cx - larg * 0.7 + i * larg * 1.4 / 6
            d.polygon([(x - 8, yy + 10), (x, yy - 14), (x + 8, yy + 10)], fill=OR + (255,), outline=OR_SOMBRE + (255,))
        d.rectangle([cx - larg * 0.75, yy + 8, cx + larg * 0.75, yy + 16], fill=OR + (255,))
        etoile(d, cx, yy - 30, 12, (255, 245, 190, 255))
    if signature in ("plumes", "etoiles", "couronne", "prismes", "eclairs"):
        yy = base_y - haut
        d.ellipse([cx - larg * 0.9, yy - 10, cx + larg * 0.9, yy + 10], outline=etinc + (180,), width=3)


def etoile(d, cx, cy, r, col):
    pts = []
    for i in range(10):
        a = -math.pi / 2 + i * math.pi / 5
        rr = r if i % 2 == 0 else r * 0.45
        pts.append((cx + math.cos(a) * rr, cy + math.sin(a) * rr))
    d.polygon(pts, fill=col)


def texte_centre(d, cx, y, txt, fnt, col, ombre=True):
    w = d.textlength(txt, font=fnt)
    if ombre:
        d.text((cx - w / 2 + 2, y + 2), txt, font=fnt, fill=(0, 0, 0))
    d.text((cx - w / 2, y), txt, font=fnt, fill=col)


def cadre(d, box, accent, rayon=18):
    x0, y0, x1, y1 = box
    d.rounded_rectangle(box, rayon, fill=(28, 22, 46), outline=OR_SOMBRE, width=4)
    d.rounded_rectangle((x0 + 6, y0 + 6, x1 - 6, y1 - 6), rayon - 4, outline=accent, width=2)
    for (x, y) in ((x0, y0), (x1, y0), (x0, y1), (x1, y1)):
        d.polygon([(x, y - 12), (x + 12, y), (x, y + 12), (x - 12, y)], fill=OR, outline=OR_SOMBRE)


# ---------------------------------------------------------------- PLANCHE 1
def planche_1():
    W, H = 2400, 1640
    im = fond(W, H).convert("RGBA")
    d = ImageDraw.Draw(im)
    texte_centre(d, W / 2, 26, "Les douze stades de Renaissance", TITRE(62), OR)
    texte_centre(d, W / 2, 104, "Identité de chaque stade : vortex + Calice draconique + palette — identique pour tous les joueurs du même stade, jamais vendu", TXT(26), (225, 215, 245))
    cw, ch, gx, gy, x0, y0 = 560, 450, 26, 22, 56, 160
    for i, (n, nom, titre, biome, coeur, bord, etinc, sig, bonus) in enumerate(STADES):
        col, row = i % 4, i // 4
        bx, by = x0 + col * (cw + gx), y0 + row * (ch + gy)
        carte = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
        dc = ImageDraw.Draw(carte)
        cadre(dc, (8, 8, cw - 8, ch - 8), coeur)
        # ciel intérieur teinté
        ciel = Image.new("RGBA", (cw - 40, 272), (0, 0, 0, 0))
        dk = ImageDraw.Draw(ciel)
        for y in range(272):
            dk.line([(0, y), (cw - 40, y)], fill=melange(melange(coeur, NUIT, 0.78), NUIT, y / 272) + (255,))
        masque = Image.new("L", ciel.size, 0)
        ImageDraw.Draw(masque).rounded_rectangle((0, 0, ciel.size[0], ciel.size[1]), 12, fill=255)
        carte.paste(ciel, (20, 84), masque)
        # vortex (calque lumineux)
        cv = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
        vortex(cv, cw / 2, 266, 132, 100, coeur, bord, etinc, sig, graine=n * 17, inverse=(sig == "epines"))
        carte = Image.alpha_composite(carte, lueur(cv, 6))
        dc = ImageDraw.Draw(carte)
        # Calice
        calice(dc, cw / 2, 352, 0.82, coeur, n)
        cristal(dc, cw / 2, 270, 0.8, coeur, bord)
        # bandeau titre
        dc.ellipse([20, 14, 70, 64], fill=coeur, outline=OR, width=3)
        texte_centre(dc, 45, 20 if n < 10 else 24, str(n), TITRE(30 if n < 10 else 22), (20, 12, 30), ombre=False)
        dc.text((82, 14), f"{titre}", font=SOUS(30), fill=(255, 240, 210))
        dc.text((84, 50), f"vortex « {nom} » · {biome}", font=TXT(19), fill=(205, 195, 230))
        # palette
        for k, c in enumerate((coeur, bord, etinc)):
            dc.rounded_rectangle([24 + k * 42, 370, 58 + k * 42, 398], 6, fill=c, outline=(20, 16, 30), width=2)
        dc.text((156, 372), bonus, font=TXTB(20), fill=(255, 226, 150))
        dc.text((24, 406), "PROPOSITION — valeurs provisoires", font=TXT(15), fill=(150, 140, 175))
        im.alpha_composite(carte, (bx, by))
    d = ImageDraw.Draw(im)
    d.text((56, H - 70), "Stade 0 (avant toute Renaissance) : vortex « Améthyste » actuel conservé.  Au-delà du stade 12 : étoiles de maîtrise (intensification continue, même identité).",
           font=TXT(22), fill=(210, 200, 235))
    d.text((56, H - 38), "Planche de préparation — dessin 2D original, NON STUDIO, aucun rendu du jeu. Bonus : README §2 (×N = multiplicateur de vente actuel 1 + 0,5 r, inchangé).",
           font=TXT(19), fill=(150, 140, 175))
    im.convert("RGB").save(ICI / "planche_1_douze_stades.png", optimize=True)


# ---------------------------------------------------------------- PLANCHE 2 : story-board
PLANS = [
    ("P1", "0,0 – 0,8 s", "Le serment", "Épaule du joueur → recul lent", "Bandes cinéma, HUD estompé", "Grondement grave qui monte", "—"),
    ("P2", "0,8 – 2,2 s", "L'ancien vortex s'emballe", "Panoramique vers le haut, contre-plongée", "Rotation ×3, couleurs qui pâlissent", "Souffle ascendant", "—"),
    ("P3", "2,2 – 3,2 s", "Effondrement", "Plongée rapide sur le Calice", "Le vortex est aspiré dans l'anneau", "Aspiration + coupure nette", "« Pièces → 0 »"),
    ("P4", "3,2 – 4,2 s", "La rune du stade", "Gros plan du socle (immobile)", "Glyphe du biome gravé en lumière", "Une cloche profonde", "—"),
    ("P5", "4,2 – 6,4 s", "Renaissance", "Orbite large autour de la base", "Jaillissement + effet signature du stade", "Motif musical du stade", "—"),
    ("P6", "6,4 – 7,8 s", "Le salut des dragons", "Travelling le long des perchoirs", "Rugissement (animation existante)", "Cris des dragons", "—"),
    ("P7", "7,8 – 9,5 s", "Le titre", "Retour derrière le joueur", "Bannière + icônes des bonus", "Fanfare courte", "« Renaissance 5 · Cœur de forge »"),
]


def vignette(n_plan: int, w: int, h: int) -> Image.Image:
    _, _, _, _, coeur, bord, etinc, sig, _ = STADES[4]
    vieux = STADES[3]
    im = fond(w, h, (40, 26, 70), (16, 12, 28)).convert("RGBA")
    d = ImageDraw.Draw(im)
    sol = int(h * 0.82)
    d.polygon([(0, sol), (w, sol), (w, h), (0, h)], fill=(52, 46, 70))
    cv = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    if n_plan == 0:  # joueur de dos, base au loin
        calice(d, w * 0.62, sol, 0.55, vieux[4])
        vortex(cv, w * 0.62, sol - 75, 120, 60, vieux[4], vieux[5], vieux[6], vieux[7], 3)
        d.ellipse([w * 0.12, sol - 120, w * 0.3, sol + 30], fill=(30, 26, 40))  # épaule
        d.ellipse([w * 0.16, sol - 170, w * 0.27, sol - 100], fill=(36, 30, 48))
    elif n_plan == 1:
        vortex(cv, w / 2, sol - 10, h * 0.75, w * 0.32, melange(vieux[4], (200, 200, 220), 0.5), vieux[5], vieux[6], vieux[7], 4)
        for k in range(8):
            a = k / 8 * math.tau
            d.arc([w / 2 - 150, sol - 260, w / 2 + 150, sol - 120], math.degrees(a), math.degrees(a) + 20, fill=(255, 255, 255), width=3)
    elif n_plan == 2:
        calice(d, w / 2, sol + 20, 1.2, coeur)
        dd = ImageDraw.Draw(cv)
        for k in range(18):
            a = k / 18 * math.tau
            x1, y1 = w / 2 + math.cos(a) * w * 0.45, h * 0.15 + math.sin(a) * h * 0.12
            dd.line([(x1, y1), (w / 2, sol - 85)], fill=vieux[4] + (170,), width=3)
        dd.ellipse([w / 2 - 22, sol - 107, w / 2 + 22, sol - 63], fill=(255, 255, 255, 255))
    elif n_plan == 3:
        im = Image.new("RGBA", (w, h), (10, 8, 16, 255))
        d = ImageDraw.Draw(im)
        d.rectangle([0, h * 0.45, w, h], fill=(70, 62, 90))
        d.line([(0, h * 0.45), (w, h * 0.45)], fill=OR, width=6)
        dd = ImageDraw.Draw(cv)
        mx, my = w / 2, h * 0.68  # glyphe « volcan »
        dd.polygon([(mx - 70, my + 45), (mx, my - 55), (mx + 70, my + 45)], outline=coeur + (255,), width=7)
        dd.line([(mx - 22, my - 22), (mx, my - 5), (mx + 22, my - 22)], fill=etinc + (255,), width=5)
    elif n_plan == 4:
        for bx in (0.2, 0.8):
            d.rectangle([w * bx - 50, sol - 60, w * bx + 50, sol], fill=(80, 70, 100))
            d.polygon([(w * bx - 10, sol - 60), (w * bx - 10, sol - 140), (w * bx + 30, sol - 120), (w * bx - 10, sol - 100)], fill=coeur)
        calice(d, w / 2, sol, 0.6, coeur)
        vortex(cv, w / 2, sol - 84, h * 0.6, w * 0.25, coeur, bord, etinc, sig, 5)
    elif n_plan == 5:
        for k in range(5):
            x = w * (0.1 + k * 0.2)
            y = sol - 20 - k * 6
            d.rectangle([x - 26, y, x + 26, y + 18], fill=(90, 80, 110))
            d.polygon([(x - 20, y), (x + 4, y - 40), (x + 30, y - 70), (x + 18, y - 34), (x + 20, y)], fill=(170, 60, 40))
            d.polygon([(x + 30, y - 70), (x + 52, y - 80), (x + 34, y - 60)], fill=(200, 80, 50))
        vortex(cv, w * 0.5, h * 0.35, h * 0.3, w * 0.15, coeur, bord, etinc, sig, 6)
    else:
        calice(d, w * 0.75, sol, 0.4, coeur)
        vortex(cv, w * 0.75, sol - 55, 120, 50, coeur, bord, etinc, sig, 7)
        dd = ImageDraw.Draw(cv)
        dd.rounded_rectangle([w * 0.06, h * 0.12, w * 0.94, h * 0.42], 14, fill=(60, 20, 20, 230), outline=OR + (255,), width=4)
        texte_centre(dd, w / 2, h * 0.15, "RENAISSANCE 5", TITRE(34), OR)
        texte_centre(dd, w / 2, h * 0.27, "Cœur de forge · ×3,5 · +1 % vol", SOUS(22), (255, 235, 210))
    im = Image.alpha_composite(im, lueur(cv, 5))
    d = ImageDraw.Draw(im)
    bh = int(h * 0.07)  # bandes cinéma
    d.rectangle([0, 0, w, bh], fill=(0, 0, 0))
    d.rectangle([0, h - bh, w, h], fill=(0, 0, 0))
    if n_plan >= 1:
        d.rounded_rectangle([w - 132, h - bh - 46, w - 14, h - bh - 12], 8, fill=(30, 24, 40), outline=(200, 190, 220), width=2)
        d.text((w - 120, h - bh - 43), "Passer »", font=TXTB(20), fill=(240, 235, 250))
    return im


def planche_2():
    W, H = 2400, 1960
    im = fond(W, H).convert("RGBA")
    d = ImageDraw.Draw(im)
    texte_centre(d, W / 2, 24, "Cinématique de Renaissance — story-board (exemple : stade 5, Cœur de forge)", TITRE(50), OR)
    texte_centre(d, W / 2, 92, "Structure commune de 9,5 s · locale au joueur · passable dès 0,8 s · version courte 3 s après le premier visionnage du stade", TXT(26), (225, 215, 245))
    vw, vh = 540, 304
    pos = [(60 + i * 580, 150) for i in range(4)] + [(60 + 290 + i * 580, 780) for i in range(3)]
    for k, ((pid, dur, nom, cam, fx, son, txt), (x, y)) in enumerate(zip(PLANS, pos)):
        d.rounded_rectangle([x - 8, y - 8, x + vw + 8, y + vh + 300], 14, fill=(28, 22, 46), outline=OR_SOMBRE, width=3)
        im.alpha_composite(vignette(k, vw, vh), (x, y))
        d = ImageDraw.Draw(im)
        d.text((x + 4, y + vh + 10), f"{pid} · {dur}", font=TXTB(26), fill=OR)
        d.text((x + 4, y + vh + 44), nom, font=SOUS(28), fill=(255, 240, 215))
        for j, (lab, val) in enumerate((("Caméra", cam), ("Effets", fx), ("Son", son), ("Texte", txt))):
            d.text((x + 4, y + vh + 88 + j * 46), lab, font=TXTB(19), fill=(190, 175, 230))
            d.text((x + 86, y + vh + 88 + j * 46), val, font=TXT(19), fill=(235, 230, 245))
    # frise des durées
    ty = 1430
    d.text((60, ty - 44), "Frise (s)", font=TXTB(24), fill=OR)
    total = 9.5
    bornes = [0, 0.8, 2.2, 3.2, 4.2, 6.4, 7.8, 9.5]
    cols = [(120, 110, 150), (150, 140, 190), (200, 120, 90), (90, 80, 120), (255, 110, 50), (200, 90, 60), (238, 196, 92)]
    for i in range(7):
        xa = 60 + bornes[i] / total * (W - 120)
        xb = 60 + bornes[i + 1] / total * (W - 120)
        d.rectangle([xa, ty, xb - 3, ty + 46], fill=cols[i])
        d.text((xa + 8, ty + 10), PLANS[i][0], font=TXTB(22), fill=(20, 14, 30))
    for b in bornes:
        x = 60 + b / total * (W - 120)
        d.text((x - 14, ty + 52), f"{b:g}".replace(".", ","), font=TXT(18), fill=(210, 200, 235))
    d.text((60, ty + 92), "Version courte (stade déjà vu, ou option « cinématique courte ») : P3 condensé 0,8 s → P5 1,4 s → P7 0,8 s = 3 s.", font=TXT(24), fill=(235, 230, 245))
    d.text((60, ty + 130), "Ce qui change d'un stade à l'autre : couleurs (P2-P7), glyphe du biome (P4), effet signature et motif musical (P5), texte du titre (P7).", font=TXT(24), fill=(235, 230, 245))
    d.text((60, ty + 168), "Les autres joueurs ne voient qu'un effet dans le monde (implosion puis jaillissement du vortex de cette base, 4 s) et la notification : rien ne les bloque.", font=TXT(24), fill=(235, 230, 245))
    # bandeau signatures par stade (P5)
    sy = ty + 230
    d.text((60, sy), "Effet signature de P5 par stade :", font=TXTB(22), fill=OR)
    for i, s in enumerate(STADES):
        x = 60 + i * 190
        cv = Image.new("RGBA", (180, 150), (0, 0, 0, 0))
        vortex(cv, 90, 135, 100, 55, s[4], s[5], s[6], s[7], i + 50, inverse=(s[7] == "epines"))
        im.alpha_composite(lueur(cv, 3), (x, sy + 32))
        d = ImageDraw.Draw(im)
        texte_centre(d, x + 90, sy + 186, f"{s[0]}.", TXTB(15), OR, ombre=False)
        texte_centre(d, x + 90, sy + 206, s[2], TXT(14), (225, 215, 245), ombre=False)
    d.text((60, H - 36), "Planche de préparation — dessin 2D original, NON STUDIO. Durées PROPOSÉES, à mesurer en jeu.", font=TXT(19), fill=(150, 140, 175))
    im.convert("RGB").save(ICI / "planche_2_storyboard_rebirth.png", optimize=True)


# ---------------------------------------------------------------- PLANCHE 3 : vue éclatée du Calice
PIECES = [
    ("A", "Socle octogonal à 2 gradins", "runes gravées (canal Neon séparé)", "1 800 / 500", "commun"),
    ("B", "Griffes-colonnes ×2 (symétrie)", "pattes de dragon tenant l'anneau", "1 400 / 400", "commun"),
    ("C", "Anneau-collecteur", "remplace l'entonnoir ; liseré de runes Neon", "900 / 300", "commun"),
    ("D", "Gueule de dragon (bec verseur)", "relie l'anneau à la goulotte existante", "700 / 250", "commun"),
    ("E", "Cristal-cœur flottant", "pulse à chaque orbe ; couleur du stade", "120 / 60", "commun"),
    ("F", "Ornement du stade ×12", "posé sur l'anneau (feuilles, glyphes, glaçons…)", "≤ 1 200 / 300", "par stade"),
    ("G", "Dalles-runes au sol ×8", "s'allument en vague au dépôt", "8 × 40", "commun"),
]


def planche_3():
    W, H = 2400, 1400
    im = fond(W, H).convert("RGBA")
    d = ImageDraw.Draw(im)
    texte_centre(d, W / 2, 24, "Le Calice draconique — vue éclatée (pièces Blender à modéliser)", TITRE(52), OR)
    texte_centre(d, W / 2, 94, "Remplace l'entonnoir doré et la base de la tornade ; le vortex reste en Beams/particules au-dessus (VortexFx), branché sur le cristal-cœur", TXT(25), (225, 215, 245))
    coeur, bord = STADES[4][4], STADES[4][5]
    cx, sol = 620, 1180
    # éclaté : socle, colonnes, anneau, cristal, ornement, avec décalages verticaux
    calice(d, cx, sol, 2.6, coeur)
    for k in (-4, -3, 3, 4):  # dalles-runes au sol (G)
        x = cx + k * 62
        d.polygon([(x - 26, sol + 22), (x, sol + 10), (x + 26, sol + 22), (x, sol + 34)], fill=(70, 62, 90), outline=coeur)
        d.line([(x - 8, sol + 24), (x, sol + 18), (x + 8, sol + 24)], fill=coeur, width=2)
    cv = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    dc = ImageDraw.Draw(cv)
    cristal(dc, cx, sol - 2.6 * 108 - 130, 3.2, coeur, bord)
    for k in range(5):  # ornement du stade 5 (flammes de fer forgé) au-dessus de l'anneau
        x = cx - 120 + k * 60
        dc.polygon([(x - 14, sol - 330), (x, sol - 390 - (k % 2) * 30), (x + 14, sol - 330)], fill=(255, 120, 40, 255), outline=OR + (255,))
    vortex(cv, cx, sol - 470, 260, 160, coeur, bord, STADES[4][6], "braises", 9)
    im = Image.alpha_composite(im, lueur(cv, 6))
    d = ImageDraw.Draw(im)
    for lab, (x, y) in zip("ABCDEFG", [(cx + 200, sol - 30), (cx + 150, sol - 200), (cx + 170, sol - 290), (cx + 50, sol - 70),
                                         (cx + 60, sol - 420), (cx + 170, sol - 370), (cx - 300, sol + 60)]):
        d.ellipse([x - 20, y - 20, x + 20, y + 20], fill=OR, outline=OR_SOMBRE, width=3)
        texte_centre(d, x, y - 16, lab, TXTB(24), (30, 20, 10), ombre=False)
    # tableau des pièces
    tx, ty = 1180, 190
    d.text((tx, ty), "Pièce", font=TXTB(24), fill=OR)
    d.text((tx + 420, ty), "Rôle", font=TXTB(24), fill=OR)
    d.text((tx + 880, ty), "Triangles LOD0 / LOD1", font=TXTB(24), fill=OR)
    for i, (lab, nom, role, tri, port) in enumerate(PIECES):
        y = ty + 50 + i * 92
        d.rounded_rectangle([tx - 10, y - 8, W - 60, y + 78], 10, fill=(30, 24, 50), outline=(80, 66, 110), width=2)
        d.text((tx, y), f"{lab}. {nom}", font=TXTB(22), fill=(255, 240, 215))
        d.text((tx, y + 36), port, font=TXT(18), fill=(180, 170, 210))
        d.text((tx + 420, y + 4), role, font=TXT(20), fill=(235, 230, 245))
        d.text((tx + 880, y + 4), tri, font=TXT(22), fill=(255, 226, 150))
    y = ty + 50 + len(PIECES) * 92 + 10
    for j, ligne in enumerate([
        "Total visé du kit commun : ≈ 5 300 triangles (LOD0), ≈ 1 600 (LOD1) + 1 ornement ≤ 1 200 — PROPOSITION, non mesuré.",
        "Matières : pierre facettée (texture _Color cuite) + maillage _Neon séparé, comme la chaîne dragon_v2 (lib_facette).",
        "Couleur du stade : appliquée par script (Color du Neon, ParticleEmitter, Beam) : AUCUN maillage par stade sauf F.",
        "Collisions : socle seulement (boîte simple) ; anneau, griffes, cristal : CanCollide/CanQuery désactivés.",
    ]):
        d.text((tx - 10, y + j * 36), ligne, font=TXT(20), fill=(225, 215, 245))
    d.text((60, H - 36), "Planche de préparation — dessin 2D original, NON STUDIO. Budgets PROPOSÉS, à mesurer dans Studio (profil Téléphone en priorité).", font=TXT(19), fill=(150, 140, 175))
    im.convert("RGB").save(ICI / "planche_3_calice_pieces.png", optimize=True)


if __name__ == "__main__":
    planche_1()
    planche_2()
    planche_3()
    print("Planches écrites dans", ICI)
