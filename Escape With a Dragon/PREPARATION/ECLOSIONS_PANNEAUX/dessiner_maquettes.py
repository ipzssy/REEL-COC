# -*- coding: utf-8 -*-
"""Maquettes 2D (PROPOSITIONS, non intégrées au jeu) : éclosions spectaculaires et panneaux physiques.

Usage : python dessiner_maquettes.py   (PIL seulement ; écrit les PNG à côté de ce script)
Style : fantasy médiéval draconique original (pierre sombre, or, runes, néons d'élément). Aucune image tierce.
"""
import math
import os
import random

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ICI = os.path.dirname(os.path.abspath(__file__))
FONTS = "C:/Windows/Fonts/"


def police(nom, taille):
    for n in (nom, "georgia.ttf", "arial.ttf"):
        try:
            return ImageFont.truetype(FONTS + n, taille)
        except OSError:
            continue
    return ImageFont.load_default()


TITRE = lambda t: police("georgiab.ttf", t)
TEXTE = lambda t: police("segoeui.ttf", t)
GRAS = lambda t: police("segoeuib.ttf", t)
ITAL = lambda t: police("georgiai.ttf", t)

OR = (255, 200, 90)
OR_PALE = (255, 232, 170)
PIERRE = (38, 34, 50)
PIERRE_C = (70, 64, 88)
NUIT = (12, 10, 20)
PARCH = (236, 222, 188)
ENCRE = (60, 40, 25)


def hexc(h):
    h = h.lstrip("#")
    return tuple(int(h[i : i + 2], 16) for i in (0, 2, 4))


# ---------------------------------------------------------------- utilitaires de lumière
def lueur(img, dessin, rayon=12, force=1.0):
    """dessin(draw) sur un calque noir, flouté puis ajouté (mode écran approché)."""
    from PIL import ImageChops

    cal = Image.new("RGB", img.size, (0, 0, 0))
    dessin(ImageDraw.Draw(cal))
    flou = cal.filter(ImageFilter.GaussianBlur(rayon))
    out = img
    for _ in range(max(1, int(force))):
        out = ImageChops.add(out, flou)
    out = ImageChops.add(out, cal)  # le trait net par-dessus son halo
    img.paste(out)


def degrade_vertical(w, h, haut, bas):
    im = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(im)
    for y in range(h):
        k = y / max(1, h - 1)
        d.line([(0, y), (w, y)], fill=tuple(int(haut[i] + (bas[i] - haut[i]) * k) for i in range(3)))
    return im


def radial(img, cx, cy, r, couleur, alpha=0.6):
    cal = Image.new("RGB", img.size, (0, 0, 0))
    d = ImageDraw.Draw(cal)
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=couleur)
    cal = cal.filter(ImageFilter.GaussianBlur(r * 0.45))
    from PIL import ImageChops

    img.paste(ImageChops.add(img, Image.blend(Image.new("RGB", img.size), cal, alpha)))


def octogone(cx, cy, rx, ry, rot=math.pi / 8):
    return [(cx + rx * math.cos(rot + i * math.pi / 4), cy + ry * math.sin(rot + i * math.pi / 4)) for i in range(8)]


def socle(d, cx, cy, rx, liseré):
    # deux étages octogonaux vus en légère plongée
    for k, (ex, couleur) in enumerate([(1.15, (18, 15, 28)), (1.0, PIERRE)]):
        pts = octogone(cx, cy + 14 - k * 14, rx * ex, rx * ex * 0.32)
        bas = [(x, y + 18) for x, y in pts]
        for i in range(8):
            a, b = pts[i], pts[(i + 1) % 8]
            if a[1] > cy - 4 or b[1] > cy - 4:
                d.polygon([a, b, bas[(i + 1) % 8], bas[i]], fill=tuple(max(0, c - 8) for c in couleur))
        d.polygon(pts, fill=couleur)
    top = octogone(cx, cy, rx, rx * 0.32)
    d.polygon(top, outline=liseré, width=3)
    inner = octogone(cx, cy, rx * 0.6, rx * 0.6 * 0.32)
    d.polygon(inner, outline=tuple(int(c * 0.7) for c in liseré), width=2)


def oeuf(d, cx, cy, h, coque, liseré=None):
    w = h * 0.74
    d.ellipse([cx - w / 2, cy - h * 0.58, cx + w / 2, cy + h * 0.42], fill=coque)
    # reflets et motifs de coquille (écailles)
    for i in range(5):
        yy = cy - h * 0.3 + i * h * 0.15
        d.arc([cx - w * 0.42, yy - 10, cx + w * 0.42, yy + 10], 200, 340, fill=tuple(min(255, c + 30) for c in coque), width=2)
    d.ellipse([cx - w * 0.28, cy - h * 0.45, cx - w * 0.12, cy - h * 0.2], fill=tuple(min(255, c + 60) for c in coque))
    if liseré:
        d.ellipse([cx - w / 2, cy - h * 0.58, cx + w / 2, cy + h * 0.42], outline=liseré, width=2)


def fissures(d, cx, cy, h, couleur, n, rnd, larg=3):
    w = h * 0.74
    for _ in range(n):
        x, y = cx + rnd.uniform(-w * 0.3, w * 0.3), cy + rnd.uniform(-h * 0.4, h * 0.3)
        pts = [(x, y)]
        for _ in range(rnd.randint(3, 6)):
            x += rnd.uniform(-w * 0.14, w * 0.14)
            y += rnd.uniform(-h * 0.12, h * 0.12)
            dx, dy = (x - cx) / (w / 2), (y - (cy - h * 0.08)) / (h / 2)
            if dx * dx + dy * dy > 0.85:
                break
            pts.append((x, y))
        if len(pts) > 1:
            d.line(pts, fill=couleur, width=larg, joint="curve")


def glyphe(d, x, y, s, couleur, variante):
    """rune originale : losange + barres, 4 variantes."""
    d.polygon([(x, y - s), (x + s * 0.6, y), (x, y + s), (x - s * 0.6, y)], outline=couleur, width=2)
    if variante % 4 == 0:
        d.line([(x, y - s * 1.4), (x, y + s * 1.4)], fill=couleur, width=2)
    elif variante % 4 == 1:
        d.line([(x - s * 0.9, y - s * 0.5), (x + s * 0.9, y + s * 0.5)], fill=couleur, width=2)
    elif variante % 4 == 2:
        d.ellipse([x - s * 0.25, y - s * 0.25, x + s * 0.25, y + s * 0.25], fill=couleur)
    else:
        d.line([(x - s * 0.6, y - s * 1.2), (x, y - s), (x + s * 0.6, y - s * 1.2)], fill=couleur, width=2)


def pierre_rune(d, x, y, s, allumee, couleur, v):
    d.polygon([(x - s * 0.5, y + s), (x - s * 0.55, y - s * 0.6), (x, y - s * 1.05), (x + s * 0.55, y - s * 0.6), (x + s * 0.5, y + s)], fill=(30, 26, 42), outline=(60, 54, 80))
    if allumee:
        glyphe(d, x, y - s * 0.05, s * 0.32, couleur, v)


# silhouette de dragon (originale, quadrupède ailé), coordonnées normalisées, tournée vers la droite
AILE = [(0.45, 0.45), (0.28, 0.04), (0.40, 0.17), (0.48, 0.0), (0.55, 0.19), (0.66, 0.06), (0.62, 0.28), (0.70, 0.30), (0.60, 0.44)]
COU = [(0.60, 0.50), (0.66, 0.40), (0.73, 0.27), (0.79, 0.24), (0.77, 0.36), (0.69, 0.55)]
TETE = [(0.73, 0.21), (0.85, 0.18), (0.96, 0.25), (0.88, 0.27), (0.94, 0.30), (0.84, 0.32), (0.76, 0.31)]
CORNE = [(0.76, 0.21), (0.70, 0.07), (0.73, 0.06), (0.81, 0.19)]
CORNE2 = [(0.79, 0.20), (0.77, 0.10), (0.84, 0.19)]
QUEUE = [(0.33, 0.54), (0.20, 0.60), (0.08, 0.56), (0.0, 0.45), (0.04, 0.47), (0.10, 0.52), (0.21, 0.52), (0.32, 0.45)]
PIQUES = [(0.38 + i * 0.05, 0.43 - (0.03 if i % 2 else 0.0)) for i in range(5)]


def dragon(d, x0, y0, w, h, corps, rim=None, oeil=(255, 230, 120), aile=None):
    def P(pts, dx=0, dy=0):
        return [(x0 + px * w + dx, y0 + py * h + dy) for px, py in pts]

    couches = []
    if rim:
        couches.append((rim, 3, -3))
    couches.append((corps, 0, 0))
    for col, dx, dy in couches:
        d.polygon(P(AILE, dx, dy), fill=aile if (aile and col == corps) else col)
        d.polygon(P(QUEUE, dx, dy), fill=col)
        d.ellipse([x0 + 0.30 * w + dx, y0 + 0.41 * h + dy, x0 + 0.69 * w + dx, y0 + 0.67 * h + dy], fill=col)
        d.polygon(P(COU, dx, dy), fill=col)
        d.polygon(P(TETE, dx, dy), fill=col)
        d.polygon(P(CORNE, dx, dy), fill=col)
        d.polygon(P(CORNE2, dx, dy), fill=col)
        for lx in (0.36, 0.44, 0.57, 0.63):
            d.polygon(P([(lx, 0.58), (lx + 0.05, 0.58), (lx + 0.045, 0.82), (lx + 0.07, 0.86), (lx - 0.01, 0.86), (lx + 0.005, 0.82)], dx, dy), fill=col)
        for px, py in PIQUES:
            d.polygon(P([(px - 0.018, py + 0.02), (px, py - 0.04), (px + 0.018, py + 0.02)], dx, dy), fill=col)
    # nervures d'aile
    if aile:
        for a, b in [((0.45, 0.45), (0.40, 0.17)), ((0.45, 0.45), (0.55, 0.19)), ((0.47, 0.45), (0.62, 0.28))]:
            d.line(P([a, b]), fill=tuple(max(0, c - 25) for c in corps), width=3)
    ex, ey = x0 + 0.855 * w, y0 + 0.235 * h
    d.ellipse([ex - w * 0.012, ey - w * 0.008, ex + w * 0.012, ey + w * 0.008], fill=oeil)


def texte_centre(d, x, y, t, f, couleur):
    bb = d.textbbox((0, 0), t, font=f)
    d.text((x - (bb[2] - bb[0]) / 2, y - (bb[3] - bb[1]) / 2), t, font=f, fill=couleur)


def cadre_orne(d, box, couleur=OR, w=3):
    x0, y0, x1, y1 = box
    d.rectangle(box, outline=couleur, width=w)
    d.rectangle([x0 + 6, y0 + 6, x1 - 6, y1 - 6], outline=tuple(int(c * 0.55) for c in couleur), width=1)
    for cx, cy in [(x0, y0), (x1, y0), (x0, y1), (x1, y1)]:
        d.polygon([(cx, cy - 9), (cx + 9, cy), (cx, cy + 9), (cx - 9, cy)], fill=couleur)


# ---------------------------------------------------------------- 1. story-board de l'éclosion
def vignette(n, rnd):
    W, H = 1200, 680  # dessinée en 2x puis réduite
    fam_glow = (255, 170, 60)  # famille Feu pour l'exemple
    rare = hexc("FFB627")  # Légendaire
    img = degrade_vertical(W, H, (16, 12, 30), (6, 5, 12))
    d = ImageDraw.Draw(img)
    cx, cy = W // 2, int(H * 0.72)
    rnd2 = random.Random(n * 7)

    def scene_socle(r=300, lis=rare, eclaire=True):
        if eclaire:
            radial(img, cx, cy - 80, 360, (60, 40, 90), 0.7)
        socle(ImageDraw.Draw(img), cx, cy, r, lis)

    if n == 1:  # établissement : l'œuf descend sur le socle
        for i in range(40):
            x, y = rnd2.randint(0, W), rnd2.randint(0, H)
            d.point((x, y), fill=(120, 110, 160))
        scene_socle()
        d = ImageDraw.Draw(img)
        for k in range(6):
            d.ellipse([cx - 40 + k * 2, cy - 420 + k * 30, cx + 40 - k * 2, cy - 380 + k * 30], outline=(90, 70, 50))
        oeuf(d, cx, cy - 170, 190, (125, 45, 25), (200, 90, 40))
        lueur(img, lambda g: g.polygon(octogone(cx, cy, 300, 96), outline=rare, width=4), 10)
    elif n == 2:  # gros plan : vacillement
        radial(img, cx, cy - 200, 380, (70, 40, 40), 0.6)
        d = ImageDraw.Draw(img)
        socle(d, cx, cy + 180, 520, rare)
        oeuf(d, cx, cy - 170, 420, (125, 45, 25), (200, 90, 40))
        for s in (-1, 1):
            for k in range(3):
                d.arc([cx + s * 180 - 40 + s * k * 22, cy - 380, cx + s * 180 + 40 + s * k * 22, cy - 120], 300 if s > 0 else 120, 60 if s > 0 else 240, fill=(230, 210, 180), width=3)
    elif n == 3:  # plongée : les runes s'allument en cercle
        radial(img, cx, H // 2, 420, (50, 35, 80), 0.7)
        d = ImageDraw.Draw(img)
        d.ellipse([cx - 330, H // 2 - 240, cx + 330, H // 2 + 240], fill=PIERRE, outline=rare, width=4)
        d.ellipse([cx - 210, H // 2 - 150, cx + 210, H // 2 + 150], outline=(120, 90, 50), width=2)
        for i in range(8):
            a = -math.pi / 2 + i * math.pi / 4
            x, y = cx + math.cos(a) * 290, H // 2 + math.sin(a) * 210
            pierre_rune(d, x, y, 34, i < 5, fam_glow, i)
        lueur(img, lambda g: [glyphe(g, cx + math.cos(-math.pi / 2 + i * math.pi / 4) * 290, H // 2 + math.sin(-math.pi / 2 + i * math.pi / 4) * 210, 11, fam_glow, i) for i in range(5)], 8)
        d = ImageDraw.Draw(img)
        d.ellipse([cx - 70, H // 2 - 90, cx + 70, H // 2 + 60], fill=(125, 45, 25))
        d.arc([cx - 380, H // 2 - 290, cx + 380, H // 2 + 290], 200, 330, fill=(255, 255, 255), width=3)
        d.polygon([(cx + 330, H // 2 - 170), (cx + 350, H // 2 - 200), (cx + 360, H // 2 - 160)], fill=(255, 255, 255))
    elif n == 4:  # charge : liens runes -> œuf, particules aspirées, contre-plongée
        scene_socle(320)
        d = ImageDraw.Draw(img)
        ox, oy = cx, cy - 230
        pts = [(cx + math.cos(a) * 330, cy + math.sin(a) * 100) for a in [i * math.pi / 4 + 0.2 for i in range(8)]]

        def liens(g):
            for x, y in pts:
                g.line([(x, y - 40), ((x + ox) / 2 + rnd2.uniform(-40, 40), (y + oy) / 2 - 60), (ox, oy)], fill=fam_glow, width=4, joint="curve")
            for _ in range(90):
                a, r = rnd2.uniform(0, 6.28), rnd2.uniform(60, 260)
                x, y = ox + math.cos(a) * r, oy + math.sin(a) * r * 0.8
                g.line([(x, y), (x + (ox - x) * 0.12, y + (oy - y) * 0.12)], fill=OR_PALE, width=3)

        for x, y in pts:
            pierre_rune(d, x, y - 10, 32, True, fam_glow, int(x))
        lueur(img, liens, 9)
        d = ImageDraw.Draw(img)
        oeuf(d, ox, oy, 230, (140, 55, 28), fam_glow)
        radial(img, ox, oy, 180, fam_glow, 0.45)
    elif n == 5:  # très gros plan : fissures lumineuses
        radial(img, cx, H // 2, 500, (70, 30, 15), 0.8)
        d = ImageDraw.Draw(img)
        oeuf(d, cx, H // 2 + 60, 760, (110, 38, 20))
        lueur(img, lambda g: fissures(g, cx, H // 2 + 60, 760, fam_glow, 14, random.Random(5), 6), 12, 2)
    elif n == 6:  # éclatement : flash, onde, éclats
        img = degrade_vertical(W, H, (90, 60, 40), (30, 18, 20))
        radial(img, cx, cy - 200, 420, (255, 220, 160), 1.0)
        scene_socle(320, eclaire=False)
        d = ImageDraw.Draw(img)
        lueur(img, lambda g: g.ellipse([cx - 480, cy - 70, cx + 480, cy + 70], outline=fam_glow, width=8), 10)
        d = ImageDraw.Draw(img)
        for i in range(26):
            a = rnd2.uniform(0, 6.28)
            r = rnd2.uniform(120, 420)
            x, y = cx + math.cos(a) * r, cy - 220 + math.sin(a) * r * 0.7
            s = rnd2.uniform(14, 34)
            d.polygon([(x, y - s), (x + s * 0.6, y + s * 0.4), (x - s * 0.5, y + s * 0.6)], fill=(140, 55, 28), outline=(220, 110, 50))
        lueur(img, lambda g: [g.line([(cx, cy - 220), (cx + math.cos(a) * 560, cy - 220 + math.sin(a) * 400)], fill=OR_PALE, width=3) for a in [i * 0.39 for i in range(16)]], 6)
    elif n == 7:  # révélation : silhouette à contre-jour
        radial(img, cx, cy - 250, 460, fam_glow, 0.9)
        radial(img, cx, cy - 250, 220, (255, 240, 210), 0.8)
        scene_socle(320, eclaire=False)
        d = ImageDraw.Draw(img)
        dragon(d, cx - 280, cy - 440, 560, 500, (8, 6, 12), rim=(255, 200, 120))
        lueur(img, lambda g: g.ellipse([cx - 280 + 0.855 * 560 - 9, cy - 440 + 0.235 * 500 - 6, cx - 280 + 0.855 * 560 + 9, cy - 440 + 0.235 * 500 + 6], fill=(255, 220, 120)), 6)
    elif n == 8:  # présentation : dragon éclairé, orbite caméra
        radial(img, cx, cy - 250, 460, (60, 40, 90), 0.8)
        scene_socle(320)
        d = ImageDraw.Draw(img)
        dragon(d, cx - 280, cy - 440, 560, 500, (175, 70, 40), rim=(255, 190, 110), aile=(120, 40, 35))
        lueur(img, lambda g: [g.line([(cx - 280 + px * 560, cy - 440 + py * 500), (cx - 280 + (px + 0.05) * 560, cy - 440 + (py + 0.04) * 500)], fill=fam_glow, width=4) for px, py in [(0.36, 0.5), (0.45, 0.47), (0.55, 0.5), (0.62, 0.55), (0.40, 0.56)]], 6)
        for i in range(60):
            a = rnd2.uniform(0, 6.28)
            r = rnd2.uniform(280, 420)
            ImageDraw.Draw(img).point((cx + math.cos(a) * r, cy - 120 + math.sin(a) * r * 0.25), fill=OR_PALE)
        d = ImageDraw.Draw(img)
        d.arc([cx - 520, cy - 180, cx + 520, cy + 120], 10, 170, fill=(255, 255, 255), width=3)
        d.polygon([(cx - 500, cy - 40), (cx - 530, cy - 60), (cx - 520, cy - 20)], fill=(255, 255, 255))
    elif n == 9:  # fiche
        radial(img, W * 0.33, cy - 250, 380, (60, 40, 90), 0.8)
        socle(ImageDraw.Draw(img), int(W * 0.3), cy, 250, rare)
        d = ImageDraw.Draw(img)
        dragon(d, int(W * 0.3) - 230, cy - 365, 460, 420, (175, 70, 40), rim=(255, 190, 110), aile=(120, 40, 35))
        x0, y0, x1, y1 = int(W * 0.6), 70, W - 60, H - 70
        d.rectangle([x0, y0, x1, y1], fill=(30, 24, 20))
        cadre_orne(d, (x0, y0, x1, y1), rare, 4)
        d.text((x0 + 30, y0 + 24), "Nouveau dragon !", font=TITRE(40), fill=OR_PALE)
        d.text((x0 + 30, y0 + 84), "Nom d'espèce", font=TITRE(50), fill=(255, 255, 255))
        d.rounded_rectangle([x0 + 30, y0 + 160, x0 + 260, y0 + 206], 10, fill=rare)
        d.text((x0 + 46, y0 + 164), "LÉGENDAIRE", font=GRAS(30), fill=(40, 25, 0))
        d.text((x0 + 30, y0 + 216), "Grand · mutation Or", font=GRAS(30), fill=OR)
        for i, (k, v) in enumerate([("Puissance", "412"), ("Valeur d'une orbe", "1 280"), ("Vitesse de vol", "21")]):
            d.text((x0 + 30, y0 + 270 + i * 50), k, font=TEXTE(28), fill=(220, 210, 190))
            d.text((x1 - 120, y0 + 270 + i * 50), v, font=GRAS(28), fill=(255, 255, 255))
        d.rounded_rectangle([x0 + 30, y1 - 100, x1 - 30, y1 - 30], 14, fill=(60, 140, 70), outline=OR, width=3)
        texte_centre(d, (x0 + x1) / 2, y1 - 68, "Poser sur un perchoir", GRAS(34), (255, 255, 255))
    # bouton Passer (sauf fiche)
    d = ImageDraw.Draw(img)
    if n < 9:
        d.rounded_rectangle([W - 230, 30, W - 30, 90], 12, fill=(0, 0, 0), outline=(200, 190, 170), width=2)
        texte_centre(d, W - 130, 58, "Passer  >>", GRAS(28), (230, 220, 200))
    # bandes cinéma
    d.rectangle([0, 0, W, 18], fill=(0, 0, 0))
    d.rectangle([0, H - 18, W, H], fill=(0, 0, 0))
    return img.resize((W // 2, H // 2), Image.LANCZOS)


STORY = [
    ("P1 · Établissement", "Plan large fixe, FOV 50. L'œuf descend sur le socle, brume basse.", "Son : souffle grave", "C 0,4 s · L 0,8 s · P 1,2 s"),
    ("P2 · Vacillement", "Gros plan, léger travelling avant. L'œuf tourne et vacille (3 à-coups).", "Son : coquille qui gratte", "C 0,4 s · L 0,7 s · P 0,9 s"),
    ("P3 · Runes", "Plongée à 60°. Les 8 pierres s'allument en cercle (couleur de la famille d'œuf).", "Son : 8 notes montantes", "C — · L 0,8 s · P 1,2 s"),
    ("P4 · Charge", "Contre-plongée. Liens lumineux runes → œuf, particules aspirées, l'œuf lévite.", "Son : charge (existant)", "C 0,6 s · L 1,2 s · P 1,8 s"),
    ("P5 · Fissures", "Très gros plan. Fissures lumineuses progressives, micro-secousses.", "Son : fissure (existant)", "C 0,5 s · L 0,9 s · P 1,3 s"),
    ("P6 · Éclatement", "Plan large, flash teinté (jamais blanc pur), onde au sol, éclats de coquille.", "Son : éclat (existant)", "C 0,3 s · L 0,5 s · P 0,8 s"),
    ("P7 · Révélation", "Même axe. Silhouette à contre-jour, puis la lumière de face s'allume.", "Son : rugissement de l'espèce", "C 0,4 s · L 0,8 s · P 1,5 s"),
    ("P8 · Présentation", "Orbite lente de 50°. Animation « Presentation » de la famille, veines qui pulsent.", "Son : thème de rareté", "C 0,8 s · L 1,8 s · P 3,0 s"),
    ("P9 · Fiche", "Plan 3/4 fixe, dragon à gauche, fiche à droite. Bouton « Poser sur un perchoir ».", "Son : carillon de fiche", "attente du joueur (max 25 s)"),
]


def storyboard():
    VW, VH = 600, 340
    M, CAP = 34, 132
    W = 3 * VW + 4 * M
    H = 150 + 3 * (VH + CAP + M) + 70
    img = degrade_vertical(W, H, (34, 28, 24), (20, 16, 14))
    d = ImageDraw.Draw(img)
    d.text((M, 26), "Éclosion spectaculaire : story-board (exemple : œuf Feu, dragon Légendaire)", font=TITRE(42), fill=OR_PALE)
    d.text((M, 86), "PROPOSITION PROVISOIRE, non intégrée. Durées à vitesse normale : C = Commun, L = Légendaire, P = Primordial. Le profil Téléphone accélère ×1,5 (existant).", font=ITAL(22), fill=(200, 185, 160))
    rnd = random.Random(3)
    for i, (titre, desc, son, dur) in enumerate(STORY):
        r, c = divmod(i, 3)
        x = M + c * (VW + M)
        y = 150 + r * (VH + CAP + M)
        img.paste(vignette(i + 1, rnd), (x, y))
        d = ImageDraw.Draw(img)
        cadre_orne(d, (x - 4, y - 4, x + VW + 4, y + VH + 4), OR, 3)
        d.rectangle([x - 4, y + VH + 8, x + VW + 4, y + VH + CAP], fill=PARCH)
        d.text((x + 10, y + VH + 12), titre, font=TITRE(26), fill=ENCRE)
        d.text((x + VW - 10 - d.textlength(dur, font=GRAS(17)), y + VH + 18), dur, font=GRAS(17), fill=(130, 60, 20))
        # retour à la ligne simple
        mots, ligne, yy = desc.split(), "", y + VH + 50
        for m in mots:
            if d.textlength(ligne + " " + m, font=TEXTE(19)) > VW - 20:
                d.text((x + 10, yy), ligne.strip(), font=TEXTE(19), fill=ENCRE)
                ligne, yy = "", yy + 24
            ligne += " " + m
        d.text((x + 10, yy), ligne.strip(), font=TEXTE(19), fill=ENCRE)
        d.text((x + 10, y + VH + CAP - 28), son, font=ITAL(18), fill=(90, 70, 50))
    d.text((M, H - 52), "Totaux proposés (hors fiche) : Commun ≈ 3,4 s · Légendaire ≈ 7,5 s · Primordial ≈ 11,7 s ; « Passer » disponible dès 0,5 s. Existant (calculé, non chronométré) : 7,9 à 9,4 s. Valeurs de la fiche : exemple.", font=TEXTE(20), fill=(220, 205, 180))
    img.save(os.path.join(ICI, "storyboard_eclosion.png"))


# ---------------------------------------------------------------- 2. plan de la base
EXISTANT_STYLE = (140, 132, 120)
PANNEAUX = [
    # n, nom court, objet, position locale (x, z), statut
    (1, "Valeur des orbes", "Balance de l'Orfèvre", (20, -48), "existe"),
    (2, "Dragons producteurs", "Stèle des Perchoirs", (-49, 36), "existe"),
    (3, "Production (à arbitrer)", "Autel du Vortex", (-13, 12), "nouveau"),
    (4, "Lézards actifs", "Terrier de pierre", (13, -18), "existe"),
    (5, "Vitesse des lézards", "Sablier de cuivre", (13, -28), "existe"),
    (6, "Capacité de transport", "Râtelier de hottes", (-13, -24), "nouveau"),
    (7, "Force", "Pierre de l'Épreuve", (-46, -38), "existe"),
    (8, "Vitesse du joueur", "Stèle des Vents", (-44, -49), "existe"),
    (9, "Sac (15 validé !)", "Malle du Voyageur", (-34, -33), "conflit"),
    (10, "Incubation", "Athanor runique", (-31, 2), "nouveau"),
    (11, "Chance de Roll", "Astrolabe draconique", (31, 4), "existe"),
    (12, "Stations de Roll", "Lutrin du Dresseur", (31, -22), "existe"),
    (13, "Montures", "Râtelier des Selles", (49, 36), "nouveau"),
    (14, "Toutes (alternative)", "Grand Pupitre de la Forge", (-30, -44), "existe"),
]
COUL_STATUT = {"existe": (255, 200, 90), "nouveau": (110, 210, 255), "conflit": (255, 110, 110)}


def plan_base():
    S = 11  # px par stud
    MX, MY = 70, 170
    L = 110 * S
    W = MX * 2 + L + 640
    H = MY + L + 120
    img = degrade_vertical(W, H, (34, 28, 24), (20, 16, 14))
    d = ImageDraw.Draw(img)
    d.text((MX, 28), "Base : emplacement proposé des panneaux physiques d'amélioration (vue de dessus)", font=TITRE(40), fill=OR_PALE)
    d.text((MX, 84), "Repère : Layout.Local (studs). Devant (vers la place) en bas. Gris = existant mesuré dans le code ; médaillons = proposition PROVISOIRE,", font=ITAL(21), fill=(200, 185, 160))
    d.text((MX, 112), "positions à vérifier contre le décor réel (dressBase, Monde9) dans Studio avant toute intégration.", font=ITAL(21), fill=(200, 185, 160))

    def P(x, z):
        return (MX + (x + 55) * S, MY + (55 - z) * S)

    # sol
    d.rectangle([*P(-55, 55), *P(55, -55)], fill=(58, 54, 62))
    rnd = random.Random(1)
    for _ in range(420):  # dallage
        x, z = rnd.uniform(-54, 52), rnd.uniform(-54, 52)
        a, b = P(x, z)
        d.rectangle([a, b, a + rnd.randint(14, 30), b + rnd.randint(10, 22)], outline=(70, 66, 76))
    # clôture / remparts avec ouverture de 22 de part et d'autre
    for seg in [((-55, 55), (55, 55)), ((-55, 55), (-55, -55)), ((55, 55), (55, -55)), ((-55, -55), (-22, -55)), ((22, -55), (55, -55))]:
        d.line([P(*seg[0]), P(*seg[1])], fill=(150, 140, 120), width=10)
    ga, gb = P(-22, -55)
    gc, _ = P(22, -55)
    d.rectangle([ga, gb - 8, gc, gb + 8], fill=(20, 16, 14))  # ouverture réelle de la clôture
    for x in (-55, -22, 22, 55):
        a, b = P(x, -55)
        d.rectangle([a - 12, b - 12, a + 12, b + 12], fill=(120, 110, 95), outline=OR)
    texte_centre(d, *P(0, -60), "Entrée (vers la place)  ·  GateHalf = 22", GRAS(20), (230, 220, 200))
    # perchoirs (formule Layout.slotLocal)
    for i in range(1, 22):
        row, col = (i - 1) // 7, (i - 1) % 7
        x, z = (col - 3) * 12.5, 30 + row * 12 - abs(col - 3) * 2
        a, b = P(x, z)
        d.rectangle([a - 26, b - 26, a + 26, b + 26], outline=EXISTANT_STYLE, width=2, fill=(66, 62, 70))
        texte_centre(d, a, b, str(i), TEXTE(16), EXISTANT_STYLE)
    texte_centre(d, *P(0, 50), "21 perchoirs (3 rangées de 7)", GRAS(18), EXISTANT_STYLE)
    # vortex / entonnoir / collecte / vente
    a, b = P(0, 26)
    d.ellipse([a - 60, b - 60, a + 60, b + 60], outline=(170, 120, 230), width=3)
    texte_centre(d, a, b - 78, "Vortex (y = 78)", TEXTE(16), (190, 150, 240))
    a, b = P(0, 18)
    d.ellipse([a - 40, b - 40, a + 40, b + 40], outline=EXISTANT_STYLE, width=3)
    texte_centre(d, a, b, "Entonnoir", TEXTE(16), EXISTANT_STYLE)
    a, b = P(0, -10)
    d.rectangle([a - 50, b - 30, a + 50, b + 30], outline=EXISTANT_STYLE, width=3)
    texte_centre(d, a, b, "Collecte", TEXTE(17), EXISTANT_STYLE)
    a, b = P(-23, -37)
    c, e = P(23, -41)
    d.rectangle([a, b, c, e], outline=EXISTANT_STYLE, width=3)
    texte_centre(d, *P(0, -46), "Vente (comptoir 46 × 4)", TEXTE(17), EXISTANT_STYLE)
    a, b = P(0, -36)
    d.ellipse([a - 8, b - 8, a + 8, b + 8], fill=(120, 200, 120))
    d.text((a + 12, b - 30), "Apparition", font=TEXTE(15), fill=(140, 210, 140))
    # chemin des lézards
    for k in range(14):
        z0 = -14 - k * 2.2
        d.line([P(5, z0), P(5, z0 - 1.1)], fill=(120, 200, 120), width=4)
    d.text((P(6, -16)[0], P(6, -16)[1]), "lézards", font=ITAL(15), fill=(140, 210, 140))
    # incubateurs, roll, fusion, vitrine
    for i in range(1, 4):
        a, b = P(-42, 12 - (i - 1) * 11)
        d.ellipse([a - 44, b - 44, a + 44, b + 44], outline=(255, 160, 80), width=3)
        texte_centre(d, a, b, f"Incub. {i}", TEXTE(15), (255, 180, 110))
    for i in range(1, 6):
        a, b = P(42, 12 - (i - 1) * 11)
        d.rectangle([a - 32, b - 32, a + 32, b + 32], outline=EXISTANT_STYLE, width=2)
        texte_centre(d, a, b, f"Roll {i}", TEXTE(15), EXISTANT_STYLE)
    a, b = P(-44.5, -27)
    d.rectangle([a - 26, b - 46, a + 26, b + 46], outline=(200, 140, 230), width=2)
    texte_centre(d, a, b, "Fusion", TEXTE(15), (210, 160, 240))
    a, b = P(30, -38)
    d.rectangle([a - 40, b - 26, a + 40, b + 26], outline=EXISTANT_STYLE, width=2)
    texte_centre(d, a, b, "Vitrine", TEXTE(15), EXISTANT_STYLE)
    # zones
    for (x0, z0, x1, z1, nom) in [(-55, -55, -26, -28, "Cour de la Forge"), (-55, 30, -45, 54, ""), (8, -30, 18, -14, "")]:
        pass
    a, b = P(-52, -29)
    d.text((a, b), "COUR DE LA FORGE (joueur)", font=GRAS(17), fill=OR)
    a, b = P(18, -12)
    d.text((a, b), "ALLÉE DES LÉZARDS", font=GRAS(17), fill=OR)
    # médaillons
    for n, nom, obj, (x, z), st in PANNEAUX:
        a, b = P(x, z)
        col = COUL_STATUT[st]
        lueur(img, lambda g, a=a, b=b, col=col: g.ellipse([a - 22, b - 22, a + 22, b + 22], fill=col), 8)
        d = ImageDraw.Draw(img)
        r = 26 if n == 14 else 21
        d.ellipse([a - r, b - r, a + r, b + r], fill=(40, 28, 18), outline=col, width=4)
        texte_centre(d, a, b - 1, str(n), GRAS(22), col)
    # légende
    lx = MX + L + 50
    d.rectangle([lx - 20, MY - 10, W - 30, MY + L + 10], fill=PARCH)
    cadre_orne(d, (lx - 20, MY - 10, W - 30, MY + L + 10), (150, 100, 40), 3)
    d.text((lx, MY + 6), "Légende", font=TITRE(32), fill=ENCRE)
    yy = MY + 56
    for st, lib in [("existe", "amélioration existante (GameConfig.Upgrades)"), ("nouveau", "amélioration nouvelle (§9 V2) : à simuler"), ("conflit", "contredit une valeur validée : à arbitrer")]:
        d.ellipse([lx, yy + 2, lx + 22, yy + 24], fill=COUL_STATUT[st], outline=ENCRE)
        d.text((lx + 32, yy), lib, font=TEXTE(19), fill=ENCRE)
        yy += 32
    yy += 14
    for n, nom, obj, (x, z), st in PANNEAUX:
        d.ellipse([lx, yy + 2, lx + 30, yy + 32], fill=(40, 28, 18), outline=COUL_STATUT[st], width=3)
        texte_centre(d, lx + 15, yy + 16, str(n), GRAS(17), COUL_STATUT[st])
        d.text((lx + 42, yy - 2), nom, font=GRAS(20), fill=ENCRE)
        d.text((lx + 42, yy + 22), f"{obj}  ({x}, {z})", font=TEXTE(17), fill=(90, 70, 50))
        yy += 56
    d.text((lx, yy + 6), "Chaque objet : ProximityPrompt « Améliorer »", font=ITAL(18), fill=ENCRE)
    d.text((lx, yy + 30), "(maintien 0,35 s) + invite « Détails » ; plaque", font=ITAL(18), fill=ENCRE)
    d.text((lx, yy + 54), "lisible ≤ 14 studs. Le menu reste l'alternative.", font=ITAL(18), fill=ENCRE)
    # échelle
    a, b = P(-55, -55)
    d.line([(a, b + 60), (a + 10 * S, b + 60)], fill=(230, 220, 200), width=4)
    d.text((a, b + 68), "10 studs", font=TEXTE(16), fill=(230, 220, 200))
    img.save(os.path.join(ICI, "plan_base_panneaux.png"))


# ---------------------------------------------------------------- 3. croquis d'objets
def fond_croquis(w, h, titre, sous):
    img = degrade_vertical(w, h, (26, 22, 34), (12, 10, 18))
    d = ImageDraw.Draw(img)
    radial(img, w // 2, int(h * 0.55), int(w * 0.45), (55, 45, 75), 0.8)
    d = ImageDraw.Draw(img)
    d.text((24, 18), titre, font=TITRE(30), fill=OR_PALE)
    d.text((24, 58), sous, font=ITAL(18), fill=(200, 185, 160))
    return img


def annot(d, x, y, tx, ty, t):
    d.line([(x, y), (tx, ty)], fill=(230, 220, 200), width=1)
    d.ellipse([x - 3, y - 3, x + 3, y + 3], fill=(230, 220, 200))
    f = TEXTE(16)
    lignes, cur = [], ""
    for m in t.split():  # retour à la ligne à 170 px
        if cur and d.textlength(cur + " " + m, font=f) > 170:
            lignes.append(cur)
            cur = m
        else:
            cur = (cur + " " + m).strip()
    lignes.append(cur)
    larg = max(d.textlength(l, font=f) for l in lignes)
    lx = tx + 6 if tx >= x else tx - 6 - larg
    lx = min(max(lx, 10), 610 - larg)
    for k, l in enumerate(lignes):
        d.text((lx, ty - 10 + k * 19), l, font=f, fill=(235, 225, 205))


def balance():
    w, h = 620, 760
    img = fond_croquis(w, h, "Balance de l'Orfèvre", "Valeur des orbes · près du comptoir de vente")
    d = ImageDraw.Draw(img)
    cx, base = w // 2, 640
    socle(d, cx, base, 160, OR)
    d.rectangle([cx - 18, 260, cx + 18, base - 10], fill=PIERRE_C, outline=(20, 16, 26))
    # tête de dragon au sommet du pilier
    d.polygon([(cx - 30, 260), (cx + 30, 260), (cx + 55, 225), (cx + 20, 215), (cx, 190), (cx - 20, 215), (cx - 55, 225)], fill=(150, 110, 40), outline=OR)
    lueur(img, lambda g: g.ellipse([cx - 8, 225, cx + 8, 237], fill=(255, 90, 40)), 5)
    d = ImageDraw.Draw(img)
    # fléau incliné
    d.line([(cx - 190, 250), (cx + 190, 222)], fill=OR, width=8)
    for sx, sy in [(cx - 190, 250), (cx + 190, 222)]:
        d.line([(sx, sy), (sx - 60, sy + 120)], fill=(200, 170, 90), width=2)
        d.line([(sx, sy), (sx + 60, sy + 120)], fill=(200, 170, 90), width=2)
        d.chord([sx - 75, sy + 90, sx + 75, sy + 160], 0, 180, fill=(170, 120, 40), outline=OR)
    # orbes sur le plateau gauche, pièces sur le droit
    for k in range(5):
        x = cx - 240 + k * 22
        lueur(img, lambda g, x=x: g.ellipse([x, 330, x + 22, 352], fill=(110, 200, 255)), 6)
    d = ImageDraw.Draw(img)
    for k in range(6):
        d.ellipse([cx + 150 + (k % 3) * 18, 312 - (k // 3) * 8, cx + 178 + (k % 3) * 18, 322 - (k // 3) * 8], fill=(255, 210, 80), outline=(150, 100, 20))
    # anneau de runes au sol : 1 rune par palier de 10 % (4 paliers)
    for i in range(8):
        a = i * math.pi / 4
        x, y = cx + math.cos(a) * 120, base + math.sin(a) * 36
        (lambda i=i, x=x, y=y: lueur(img, lambda g: glyphe(g, x, y, 8, (255, 200, 90) if i < 5 else (90, 80, 70), i), 4))()
    d = ImageDraw.Draw(img)
    annot(d, cx + 55, 225, cx + 150, 170, "tête de dragon, yeux = palier atteint")
    annot(d, cx - 220, 340, cx - 260, 430, "orbes qui roulent à l'achat")
    annot(d, cx + 170, 312, cx + 210, 420, "pluie de pièces (retour)")
    annot(d, cx + 110, base + 10, cx + 150, base + 80, "1 rune allumée tous les 5 niveaux")
    return img


def pierre_epreuve():
    w, h = 620, 760
    img = fond_croquis(w, h, "Pierre de l'Épreuve", "Force · cour de la forge")
    d = ImageDraw.Draw(img)
    cx, base = w // 2, 640
    d.ellipse([cx - 230, base - 40, cx + 230, base + 40], fill=(48, 42, 40))
    # rocher facetté
    roc = [(cx - 170, base - 10), (cx - 190, base - 130), (cx - 120, base - 250), (cx - 10, base - 300), (cx + 120, base - 260), (cx + 185, base - 150), (cx + 160, base - 10)]
    d.polygon(roc, fill=(84, 78, 92), outline=(30, 26, 36))
    for a, b in [((cx - 120, base - 250), (cx - 40, base - 150)), ((cx - 40, base - 150), (cx + 120, base - 260)), ((cx - 40, base - 150), (cx - 170, base - 10)), ((cx - 40, base - 150), (cx + 60, base - 10))]:
        d.line([a, b], fill=(60, 56, 70), width=3)
    # griffures de dragon lumineuses = niveau
    lueur(img, lambda g: [g.line([(cx + 20 + k * 26, base - 220), (cx - 20 + k * 26, base - 100)], fill=(255, 120, 60), width=6) for k in range(3)], 8)
    d = ImageDraw.Draw(img)
    # anneau de fer + chaînes
    d.ellipse([cx - 40, base - 345, cx + 40, base - 290], outline=(150, 150, 160), width=10)
    for side in (-1, 1):
        for k in range(6):
            x, y = cx + side * (60 + k * 26), base - 300 + k * 40
            d.ellipse([x - 12, y - 18, x + 12, y + 18], outline=(130, 130, 140), width=5)
    # piquets
    for side in (-1, 1):
        d.polygon([(cx + side * 215, base + 30), (cx + side * 205, base - 40), (cx + side * 225, base - 40)], fill=(100, 70, 40))
    annot(d, cx, base - 318, cx + 120, base - 420, "le joueur saisit l'anneau (anim. d'effort)")
    annot(d, cx + 40, base - 160, cx + 170, base - 200, "griffures qui s'allument par palier")
    annot(d, cx + 205, base - 20, cx + 150, base + 70, "secousse + poussière à l'achat")
    return img


def athanor():
    w, h = 620, 760
    img = fond_croquis(w, h, "Athanor runique", "Incubation · face aux 3 incubateurs")
    d = ImageDraw.Draw(img)
    cx, base = w // 2, 650
    socle(d, cx, base, 150, (255, 160, 80))
    # four en tour, coupole
    d.polygon([(cx - 110, base - 20), (cx - 90, base - 330), (cx + 90, base - 330), (cx + 110, base - 20)], fill=(70, 50, 44), outline=(30, 20, 18))
    for k in range(7):
        y = base - 40 - k * 42
        d.line([(cx - 105 + k * 3, y), (cx + 105 - k * 3, y)], fill=(50, 36, 30), width=2)
    d.pieslice([cx - 100, base - 420, cx + 100, base - 240], 180, 360, fill=(150, 100, 40), outline=OR)
    d.polygon([(cx - 12, base - 420), (cx, base - 470), (cx + 12, base - 420)], fill=OR)
    # gueule de feu
    d.chord([cx - 60, base - 190, cx + 60, base - 70], 180, 360, fill=(20, 10, 8))
    d.rectangle([cx - 60, base - 130, cx + 60, base - 70], fill=(20, 10, 8))
    lueur(img, lambda g: [g.ellipse([cx - 45 + k * 18, base - 110 - (k % 2) * 16, cx - 25 + k * 18, base - 80], fill=(255, 140, 40)) for k in range(5)], 10, 2)
    d = ImageDraw.Draw(img)
    # tubes vers les incubateurs
    for side in (-1, 1):
        d.line([(cx + side * 95, base - 260), (cx + side * 230, base - 230), (cx + side * 250, base - 120)], fill=(170, 120, 60), width=12, joint="curve")
        lueur(img, lambda g, side=side: g.ellipse([cx + side * 250 - 26, base - 150, cx + side * 250 + 26, base - 98], fill=(255, 170, 70)), 10)
        d = ImageDraw.Draw(img)
    # cadran de runes (sablier)
    lueur(img, lambda g: [glyphe(g, cx - 54 + k * 27, base - 290, 9, (255, 170, 80) if k < 3 else (80, 60, 50), k) for k in range(5)], 4)
    d = ImageDraw.Draw(img)
    annot(d, cx, base - 100, cx - 150, base - 30, "braises plus vives à chaque niveau")
    annot(d, cx + 250, base - 124, cx + 140, base - 520, "conduits vers les incubateurs (lueur)")
    annot(d, cx - 54, base - 290, cx - 200, base - 380, "cadran : niveau en runes")
    return img


def plaque():
    w, h = 1900, 420
    img = degrade_vertical(w, h, (34, 28, 24), (20, 16, 14))
    d = ImageDraw.Draw(img)
    d.text((24, 16), "Plaque d'information commune (SurfaceGui sur l'objet, lisible ≤ 14 studs ; BillboardGui compact au-delà, masquée au-delà de 40 studs)", font=TITRE(26), fill=OR_PALE)
    for k, (titre, niv, val, prix, etat) in enumerate([
        ("Valeur des orbes", "Niv. 12 → 13", "+120 % → +130 %", "4 210", "ok"),
        ("Force", "Niv. 49 → 50", "+98 → +100", "1,2 M", "cher"),
        ("Stations de Roll", "Niv. 4 · MAX", "5 stations", "—", "max"),
    ]):
        x0, y0 = 30 + k * 620, 70
        x1, y1 = x0 + 590, y0 + 320
        d.rectangle([x0, y0, x1, y1], fill=(46, 36, 28))
        cadre_orne(d, (x0, y0, x1, y1), OR, 3)
        d.rectangle([x0 + 14, y0 + 14, x1 - 14, y0 + 66], fill=(70, 50, 30))
        texte_centre(d, (x0 + x1) / 2, y0 + 40, titre, TITRE(32), OR_PALE)
        d.text((x0 + 30, y0 + 86), niv, font=GRAS(30), fill=(255, 255, 255))
        d.text((x0 + 30, y0 + 132), val, font=TEXTE(30), fill=(150, 230, 150) if etat != "max" else (200, 200, 200))
        d.text((x0 + 30, y0 + 182), "Prix", font=TEXTE(24), fill=(200, 185, 160))
        d.ellipse([x0 + 100, y0 + 186, x0 + 126, y0 + 212], fill=(255, 210, 80), outline=(150, 100, 20))
        d.text((x0 + 136, y0 + 180), prix, font=GRAS(28), fill=(255, 120, 110) if etat == "cher" else (255, 230, 150))
        bcol = {"ok": (60, 140, 70), "cher": (90, 80, 70), "max": (70, 60, 90)}[etat]
        d.rounded_rectangle([x0 + 30, y1 - 80, x1 - 30, y1 - 24], 12, fill=bcol, outline=OR, width=2)
        lib = {"ok": "[E] / [X] / toucher  ·  Améliorer", "cher": "Pas assez d'or (il manque 312 k)", "max": "Niveau maximal atteint"}[etat]
        texte_centre(d, (x0 + x1) / 2, y1 - 52, lib, GRAS(22), (255, 255, 255))
    return img


def croquis():
    a, b, c = balance(), pierre_epreuve(), athanor()
    p = plaque()
    W = 1930
    H = 90 + 760 + 30 + 420 + 20
    img = degrade_vertical(W, H, (34, 28, 24), (20, 16, 14))
    d = ImageDraw.Draw(img)
    d.text((30, 20), "Croquis d'objets d'amélioration physiques (propositions originales, PROVISOIRES)", font=TITRE(40), fill=OR_PALE)
    for k, im in enumerate((a, b, c)):
        x = 30 + k * 630
        img.paste(im, (x, 90))
        cadre_orne(ImageDraw.Draw(img), (x, 90, x + 620, 850), OR, 3)
    img.paste(p, (0, 880))
    img.save(os.path.join(ICI, "croquis_objets_amelioration.png"))


# ---------------------------------------------------------------- 4. frise des 12 raretés
RARETES = [
    ("Commun", "B8C2CC", 3.4, "socle, fissures, éclats ; P3 sauté"),
    ("Peu commun", "5BD15B", 4.0, "+ runes (rapides)"),
    ("Rare", "3FA9F5", 4.8, "+ liens d'énergie, brume colorée"),
    ("Épique", "A45CF2", 5.8, "+ anneau runique flottant, double fissuration"),
    ("Légendaire", "FFB627", 7.5, "+ secousse, rayons, contre-jour, thème de rareté"),
    ("Mythique", "FF4D6D", 8.2, "+ éclats incandescents, onde double"),
    ("Divin", "FFF3A3", 8.8, "+ colonne de lumière, plumes/étincelles dorées"),
    ("Cosmique", "4B3BFF", 9.6, "+ voûte étoilée (fond), teinte d'écran"),
    ("Céleste", "7FF3FF", 10.2, "+ aurores au plafond, l'œuf s'élève plus haut"),
    ("Transcendant", "FF7BF2", 10.8, "+ socle qui s'ouvre en pétales de pierre"),
    ("Secret", "1A1A1A", 11.3, "faux départ « Commun », puis noir total et yeux"),
    ("Primordial", "FF2A00", 11.7, "+ séisme, fissures dans le sol, couronne de flammes"),
]


def frise():
    W, H = 1900, 120 + 12 * 62 + 90
    img = degrade_vertical(W, H, (34, 28, 24), (20, 16, 14))
    d = ImageDraw.Draw(img)
    d.text((30, 20), "Durée et effets ajoutés par rareté (proposition PROVISOIRE, vitesse normale, hors fiche)", font=TITRE(36), fill=OR_PALE)
    d.text((30, 70), "Effets cumulatifs. Profil Téléphone : durées ÷ 1,5 et particules × 0,35 (réglages existants de GraphicsProfile). Espèce déjà connue et rareté ≤ Rare : version express 2 s.", font=ITAL(20), fill=(200, 185, 160))
    x0, xs = 300, 62
    for s in range(0, 13):
        x = x0 + s * xs
        d.line([(x, 110), (x, H - 60)], fill=(60, 52, 46))
        d.text((x - 6, H - 52), f"{s}", font=TEXTE(16), fill=(170, 160, 140))
    d.text((x0 + 13 * xs + 10, H - 52), "s", font=TEXTE(16), fill=(170, 160, 140))
    for i, (nom, col, dur, fx) in enumerate(RARETES):
        y = 120 + i * 62
        c = hexc(col)
        if nom == "Secret":
            c = (60, 60, 70)
        d.text((30, y + 8), f"{i + 1:>2}. {nom}", font=GRAS(24), fill=c if nom != "Secret" else (200, 200, 210))
        d.rounded_rectangle([x0, y + 6, x0 + dur * xs, y + 44], 8, fill=c, outline=OR if i >= 4 else None, width=2)
        d.text((x0 + dur * xs + 16, y + 12), fx, font=TEXTE(20), fill=(230, 220, 200))
    d.line([(x0 + 7.9 * xs, 110), (x0 + 7.9 * xs, H - 60)], fill=(255, 110, 110), width=2)
    d.text((x0 + 7.9 * xs + 6, 96), "existant ≈ 7,9 à 9,4 s (calculé, PC)", font=TEXTE(16), fill=(255, 140, 140))
    img.save(os.path.join(ICI, "frise_raretes_eclosion.png"))


if __name__ == "__main__":
    storyboard()
    plan_base()
    croquis()
    frise()
    print("ok :", [f for f in os.listdir(ICI) if f.endswith(".png")])
