# -*- coding: utf-8 -*-
"""
Maquettes statiques de l'arène (PROVISOIRES, non intégrées, non testées dans Roblox Studio).
Dessinées entièrement en Python/PIL : formes, emblèmes et dragons originaux (aucune ressource externe).

    python dessiner_maquettes.py      -> 5 PNG dans ce dossier
Les chiffres affichés (PV, indices, rangs, médailles) sont des EXEMPLES cohérents avec la formule provisoire,
pas des valeurs validées.
"""
from __future__ import annotations

import math
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ICI = os.path.dirname(os.path.abspath(__file__))
FONTS = "C:/Windows/Fonts/"
SS = 2  # sur-échantillonnage (anticrénelage)


def police(taille, genre="ui"):
    fichier = {"titre": "georgiab.ttf", "ui": "segoeuib.ttf", "texte": "seguisb.ttf", "fin": "segoeui.ttf"}[genre]
    try:
        return ImageFont.truetype(FONTS + fichier, int(taille * SS))
    except OSError:
        return ImageFont.load_default()


OR = (238, 190, 74)
OR_FONCE = (150, 98, 28)
ROUGE = (122, 22, 28)
ROUGE_FONCE = (64, 10, 16)
PIERRE = (118, 110, 104)
PIERRE_CLAIRE = (168, 158, 146)
PIERRE_FONCE = (70, 64, 62)
CREME = (246, 234, 206)
NOIR = (18, 12, 14)


def S(v):
    return int(round(v * SS))


def P(*pts):
    return [(S(x), S(y)) for x, y in pts]


class Toile:
    def __init__(self, l, h, fond=(20, 14, 18)):
        self.l, self.h = l, h
        self.im = Image.new("RGB", (S(l), S(h)), fond)
        self.d = ImageDraw.Draw(self.im, "RGBA")

    def degrade(self, box, haut, bas):
        x0, y0, x1, y1 = [S(v) for v in box]
        for y in range(y0, y1):
            t = (y - y0) / max(1, y1 - y0 - 1)
            c = tuple(int(haut[i] + (bas[i] - haut[i]) * t) for i in range(3))
            self.d.line([(x0, y), (x1, y)], fill=c)

    def rect(self, box, fill=None, outline=None, w=1, r=0):
        b = [S(v) for v in box]
        self.d.rounded_rectangle(b, radius=S(r), fill=fill, outline=outline, width=S(w))

    def ell(self, box, fill=None, outline=None, w=1):
        self.d.ellipse([S(v) for v in box], fill=fill, outline=outline, width=S(w))

    def poly(self, pts, fill=None, outline=None, w=1):
        self.d.polygon(P(*pts), fill=fill, outline=outline, width=S(w) if outline else 0)

    def ligne(self, pts, fill, w=1):
        self.d.line(P(*pts), fill=fill, width=S(w), joint="curve")

    def texte(self, xy, s, taille=20, genre="ui", fill=CREME, ancre="la", contour=0, couleur_contour=NOIR):
        self.d.text((S(xy[0]), S(xy[1])), s, font=police(taille, genre), fill=fill, anchor=ancre,
                    stroke_width=S(contour), stroke_fill=couleur_contour)

    def lueur(self, centre, rayon, couleur, force=160):
        calque = Image.new("RGBA", self.im.size, (0, 0, 0, 0))
        dd = ImageDraw.Draw(calque)
        cx, cy = S(centre[0]), S(centre[1])
        r = S(rayon)
        dd.ellipse([cx - r, cy - r, cx + r, cy + r], fill=couleur + (force,))
        calque = calque.filter(ImageFilter.GaussianBlur(S(rayon) * 0.45))
        self.im.paste(calque, (0, 0), calque)
        self.d = ImageDraw.Draw(self.im, "RGBA")

    def cadre(self, box, fond=ROUGE, r=18):
        x0, y0, x1, y1 = box
        self.rect((x0 - 6, y0 - 6, x1 + 6, y1 + 6), fill=OR_FONCE, r=r + 4)
        self.rect((x0 - 3, y0 - 3, x1 + 3, y1 + 3), fill=OR, r=r + 2)
        self.rect(box, fill=fond, r=r)
        self.rect((x0 + 6, y0 + 6, x1 - 6, y1 - 6), outline=OR_FONCE + (160,), w=2, r=max(2, r - 5))

    def ruban(self, cx, y, l, s, taille=34):
        h = taille * 1.6
        self.poly([(cx - l / 2 - 30, y + 6), (cx - l / 2, y + 6), (cx - l / 2, y + h + 6), (cx - l / 2 - 30, y + h + 6), (cx - l / 2 - 14, y + h / 2 + 6)], fill=ROUGE_FONCE)
        self.poly([(cx + l / 2 + 30, y + 6), (cx + l / 2, y + 6), (cx + l / 2, y + h + 6), (cx + l / 2 + 30, y + h + 6), (cx + l / 2 + 14, y + h / 2 + 6)], fill=ROUGE_FONCE)
        self.rect((cx - l / 2, y, cx + l / 2, y + h), fill=ROUGE, outline=OR, w=4, r=10)
        self.texte((cx, y + h / 2), s, taille, "titre", CREME, "mm", contour=3)

    def sauver(self, nom, l=None):
        im = self.im.resize((self.l, self.h), Image.LANCZOS)
        im.save(os.path.join(ICI, nom), optimize=True)
        print("écrit", nom)


# ------------------------------------------------------------------------------------------------------------
# Éléments graphiques originaux
# ------------------------------------------------------------------------------------------------------------
def blason(t: Toile, cx, cy, w, metal, gemme, rang=0, ailes=False, couronne=False, etoiles=0):
    h = w * 1.18
    if ailes:
        for sgn in (-1, 1):
            t.poly([(cx + sgn * w * 0.40, cy - h * 0.25), (cx + sgn * w * 1.05, cy - h * 0.55), (cx + sgn * w * 0.90, cy - h * 0.20),
                    (cx + sgn * w * 1.00, cy - h * 0.05), (cx + sgn * w * 0.78, cy + h * 0.02), (cx + sgn * w * 0.84, cy + h * 0.18),
                    (cx + sgn * w * 0.45, cy + h * 0.10)], fill=tuple(int(c * 0.75) for c in metal), outline=NOIR, w=2)
    ombre = tuple(int(c * 0.55) for c in metal)
    clair = tuple(min(255, int(c * 1.25)) for c in metal)
    pts = [(cx - w / 2, cy - h / 2), (cx + w / 2, cy - h / 2), (cx + w / 2, cy + h * 0.05), (cx, cy + h / 2), (cx - w / 2, cy + h * 0.05)]
    t.poly([(x + 3, y + 4) for x, y in pts], fill=(0, 0, 0, 120))
    t.poly(pts, fill=metal, outline=NOIR, w=3)
    t.poly([(cx - w / 2, cy - h / 2), (cx, cy - h / 2), (cx, cy + h / 2), (cx - w / 2, cy + h * 0.05)], fill=clair + (90,))
    i = w * 0.14
    t.poly([(cx - w / 2 + i, cy - h / 2 + i), (cx + w / 2 - i, cy - h / 2 + i), (cx + w / 2 - i, cy + h * 0.02), (cx, cy + h / 2 - i * 1.3),
            (cx - w / 2 + i, cy + h * 0.02)], fill=ombre)
    # chevrons de rang
    for k in range(min(rang, 3)):
        y = cy + h * 0.05 + k * w * 0.11
        t.ligne([(cx - w * 0.26, y - w * 0.06), (cx, y + w * 0.06), (cx + w * 0.26, y - w * 0.06)], clair, w=max(3, w * 0.05))
    # gemme centrale (tête de dragon stylisée en losange)
    g = w * 0.17
    gy = cy - h * 0.14
    t.lueur((cx, gy), g * 1.4, gemme, 110)
    t.poly([(cx, gy - g), (cx + g * 0.8, gy), (cx, gy + g), (cx - g * 0.8, gy)], fill=gemme, outline=NOIR, w=2)
    t.poly([(cx, gy - g), (cx + g * 0.8, gy), (cx, gy)], fill=(255, 255, 255, 90))
    if couronne:
        y0 = cy - h / 2
        t.poly([(cx - w * 0.32, y0 + 4), (cx - w * 0.36, y0 - w * 0.28), (cx - w * 0.16, y0 - w * 0.12), (cx, y0 - w * 0.36),
                (cx + w * 0.16, y0 - w * 0.12), (cx + w * 0.36, y0 - w * 0.28), (cx + w * 0.32, y0 + 4)], fill=OR, outline=NOIR, w=2)
    for k in range(etoiles):
        sx = cx + (k - (etoiles - 1) / 2) * w * 0.22
        etoile(t, sx, cy + h / 2 + w * 0.16, w * 0.08, OR)


def etoile(t, cx, cy, r, c):
    pts = []
    for k in range(10):
        a = -math.pi / 2 + k * math.pi / 5
        rr = r if k % 2 == 0 else r * 0.45
        pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    t.poly(pts, fill=c, outline=NOIR, w=1)


def dragon(t: Toile, x, y, e, sens, corps, ventre, accent, lueur_c, type_="quadrupede"):
    """Silhouette à facettes originale, vue de profil (sens = 1 regarde à droite, -1 à gauche)."""
    def Q(*pts):
        return [(x + sens * px * e, y + py * e) for px, py in pts]
    sombre = tuple(int(c * 0.6) for c in corps)
    # aile arrière
    t.poly(Q((-10, -40), (-70, -150), (-20, -120), (10, -150), (20, -95), (40, -60)), fill=sombre, outline=NOIR, w=2)
    # queue
    if type_ == "hydre":
        t.poly(Q((-60, 0), (-130, 30), (-190, 10), (-150, 40), (-70, 40)), fill=corps, outline=NOIR, w=2)
    else:
        t.poly(Q((-60, -5), (-120, 25), (-175, 5), (-200, -25), (-165, 25), (-110, 45), (-55, 30)), fill=corps, outline=NOIR, w=2)
        t.poly(Q((-200, -25), (-220, -45), (-190, -5)), fill=accent, outline=NOIR, w=2)
    # pattes arrière
    t.poly(Q((-50, 20), (-60, 70), (-40, 72), (-35, 75), (-25, 70), (-30, 25)), fill=sombre, outline=NOIR, w=2)
    # corps
    t.poly(Q((-70, -10), (-40, -45), (20, -55), (60, -35), (70, 10), (40, 40), (-30, 42), (-72, 20)), fill=corps, outline=NOIR, w=3)
    t.poly(Q((-40, 30), (40, 30), (55, 8), (-50, 12)), fill=ventre)
    # facettes
    t.poly(Q((-40, -45), (20, -55), (0, -15)), fill=(255, 255, 255, 40))
    t.poly(Q((20, -55), (60, -35), (35, -10)), fill=(0, 0, 0, 40))
    # plaques dorsales
    for k in range(5):
        bx = -50 + k * 22
        t.poly(Q((bx, -42 - k * 2), (bx + 8, -62 - k * 3), (bx + 15, -44 - k * 2)), fill=accent, outline=NOIR, w=1)
    # pattes avant
    t.poly(Q((30, 25), (35, 72), (52, 74), (58, 77), (62, 70), (48, 25)), fill=sombre, outline=NOIR, w=2)
    # cou + têtes
    tetes = [(0, 0)] if type_ != "hydre" else [(-14, 18), (0, 0), (14, -18)]
    for dx, dy in tetes:
        t.poly(Q((45, -30), (85 + dx, -85 + dy), (105 + dx, -80 + dy), (70, -10)), fill=corps, outline=NOIR, w=2)
        hx, hy = 100 + dx, -95 + dy
        t.poly(Q((hx - 15, hy - 5), (hx + 10, hy - 22), (hx + 50, hy - 8), (hx + 58, hy + 6), (hx + 30, hy + 14), (hx - 8, hy + 18)), fill=corps, outline=NOIR, w=2)
        t.poly(Q((hx + 20, hy + 8), (hx + 56, hy + 6), (hx + 30, hy + 16)), fill=ventre)
        t.poly(Q((hx - 5, hy - 12), (hx - 35, hy - 45), (hx + 8, hy - 20)), fill=accent, outline=NOIR, w=2)
        t.poly(Q((hx + 6, hy - 18), (hx - 12, hy - 52), (hx + 18, hy - 22)), fill=accent, outline=NOIR, w=2)
        ox, oy = x + sens * (hx + 22) * e, y + (hy - 6) * e
        t.lueur((ox, oy), 9 * e, lueur_c, 200)
        t.ell((ox - 4 * e, oy - 3 * e, ox + 4 * e, oy + 3 * e), fill=(255, 250, 220))
    # aile avant
    t.poly(Q((0, -40), (-40, -175), (-5, -140), (30, -185), (40, -120), (75, -140), (60, -70), (40, -40)), fill=corps, outline=NOIR, w=3)
    t.poly(Q((0, -40), (-40, -175), (-5, -140), (20, -45)), fill=(255, 255, 255, 30))
    for a, b in (((5, -45), (-40, -175)), ((20, -45), (30, -185)), ((35, -45), (75, -140))):
        t.ligne(Q(a, b), accent, w=max(2, 3 * e))
    # veines lumineuses
    t.ligne(Q((-55, 5), (-20, -5), (15, 8), (50, -5)), lueur_c + (230,), w=max(2, 4 * e))


def aura_elementaire(t, cx, cy, r, c):
    for k in range(18):
        a = k * math.pi * 2 / 18
        rr = r * (0.8 + 0.25 * ((k * 7) % 5) / 5)
        x, y = cx + rr * math.cos(a), cy + rr * math.sin(a) * 0.45
        t.lueur((x, y), r * 0.08, c, 170)


# ------------------------------------------------------------------------------------------------------------
# 1. Vue d'ensemble du Colisée (plan + coupe)
# ------------------------------------------------------------------------------------------------------------
def maquette_colisee():
    t = Toile(1600, 1000, (28, 34, 30))
    t.degrade((0, 0, 1600, 1000), (40, 52, 44), (24, 30, 26))
    t.ruban(800, 18, 760, "Le Colisée des Blasons — plan de principe", 30)
    # échelle : 1 stud = 3,3 px ; centre du colisée
    k = 3.3
    cx, cy = 560, 520

    def st(v):
        return v * k
    # arbres et rochers autour (décor), boussole
    import random as _r
    g = _r.Random(7)
    for _ in range(70):
        a = g.uniform(0, 2 * math.pi); d = g.uniform(78, 120)
        x, y = cx + st(d) * math.cos(a), cy + st(d) * math.sin(a)
        if y > cy + st(60) and abs(x - cx) < st(40):
            continue
        if x > 1040 or y < 90 or x < 10 or (x < 540 and y < 250):
            continue
        rr = g.uniform(10, 20)
        t.ell((x - rr, y - rr, x + rr, y + rr), fill=(48 + g.randint(0, 20), 90 + g.randint(0, 30), 52), outline=(20, 40, 24), w=2)
    bx, by = 960, 150
    t.ell((bx - 40, by - 40, bx + 40, by + 40), fill=(40, 30, 30), outline=OR, w=3)
    t.poly([(bx, by - 34), (bx + 9, by), (bx, by + 34), (bx - 9, by)], fill=OR)
    t.texte((bx, by - 52), "N (z+)", 14, "ui", OR, "mm")
    # parvis + route vers le village (sud = bas de l'image = vers la place)
    t.rect((cx - st(14), cy + st(70), cx + st(14), 1000), fill=(150, 140, 120))
    t.rect((cx - st(30), cy + st(66), cx + st(30), cy + st(96)), fill=(160, 150, 130), outline=(110, 100, 90), w=2)
    for k2 in range(6):
        t.ligne([(cx - st(14), cy + st(100) + k2 * 30), (cx + st(14), cy + st(100) + k2 * 30)], (120, 112, 98), 2)
    # mur extérieur (Ø 140) et tours
    R_ext, R_grad, R_piste = 70, 64, 36
    t.ell((cx - st(R_ext + 3), cy - st(R_ext + 3), cx + st(R_ext + 3), cy + st(R_ext + 3)), fill=PIERRE_FONCE)
    t.ell((cx - st(R_ext), cy - st(R_ext), cx + st(R_ext), cy + st(R_ext)), fill=PIERRE)
    # gradins (anneaux)
    for i, r in enumerate(range(R_grad, R_piste + 4, -4)):
        c = PIERRE_CLAIRE if i % 2 == 0 else (150, 140, 130)
        t.ell((cx - st(r), cy - st(r), cx + st(r), cy + st(r)), fill=c, outline=(120, 110, 100), w=1)
    # loge royale nord
    t.rect((cx - st(14), cy - st(R_ext + 2), cx + st(14), cy - st(R_grad - 8)), fill=ROUGE, outline=OR, w=3, r=6)
    t.texte((cx, cy - st(R_ext - 3)), "LOGE DES CHAMPIONS", 13, "ui", CREME, "mm")
    # piste de combat
    t.ell((cx - st(R_piste + 2), cy - st(R_piste + 2), cx + st(R_piste + 2), cy + st(R_piste + 2)), fill=(90, 70, 50))
    t.ell((cx - st(R_piste), cy - st(R_piste), cx + st(R_piste), cy + st(R_piste)), fill=(196, 168, 120))
    t.ell((cx - st(28), cy - st(28), cx + st(28), cy + st(28)), outline=(120, 70, 30), w=3)
    t.ell((cx - st(12), cy - st(12), cx + st(12), cy + st(12)), outline=(120, 70, 30), w=3)
    for a in range(0, 360, 30):
        ra = math.radians(a)
        t.ligne([(cx + st(12) * math.cos(ra), cy + st(12) * math.sin(ra)), (cx + st(28) * math.cos(ra), cy + st(28) * math.sin(ra))], (120, 70, 30), 2)
    t.lueur((cx, cy), st(10), (255, 150, 60), 120)
    blason(t, cx, cy, 52, OR, (230, 40, 40))
    # plots de départ des deux dragons
    for sx, col in ((-20, (70, 140, 255)), (20, (255, 80, 60))):
        t.ell((cx + st(sx) - st(5), cy - st(5), cx + st(sx) + st(5), cy + st(5)), fill=col + (150,), outline=CREME, w=2)
    # 4 entrées (sud = joueurs, est/ouest = combattants, nord = loge)
    for ang, nom in ((90, "PORTE D'HONNEUR"), (0, "Porte de l'Aube"), (180, "Porte du Crépuscule")):
        ra = math.radians(ang)
        ex, ey = cx + st(R_ext) * math.cos(ra), cy + st(R_ext) * math.sin(ra)
        t.ell((ex - st(9), ey - st(9), ex + st(9), ey + st(9)), fill=(60, 44, 30), outline=OR, w=3)
    # 8 statues de dragons gardiens sur le pourtour de la piste
    for k2 in range(8):
        a = math.radians(22.5 + k2 * 45)
        sx, sy = cx + st(R_piste + 4) * math.cos(a), cy + st(R_piste + 4) * math.sin(a)
        t.ell((sx - 9, sy - 9, sx + 9, sy + 9), fill=(210, 200, 180), outline=NOIR, w=2)
        t.lueur((sx, sy), 10, (255, 140, 40), 150)
    # tours aux diagonales
    for k2 in range(4):
        a = math.radians(45 + k2 * 90)
        tx, ty = cx + st(R_ext) * math.cos(a), cy + st(R_ext) * math.sin(a)
        t.ell((tx - st(9), ty - st(9), tx + st(9), ty + st(9)), fill=PIERRE_FONCE, outline=NOIR, w=3)
        t.ell((tx - st(5), ty - st(5), tx + st(5), ty + st(5)), fill=ROUGE, outline=OR, w=2)
    # stèles de classement sur le parvis
    for sx in (-24, 24):
        t.rect((cx + st(sx) - 14, cy + st(80) - 10, cx + st(sx) + 14, cy + st(80) + 10), fill=(60, 60, 70), outline=OR, w=2)
    # cotes
    def cote(x0, y0, x1, y1, txt, decal=0):
        t.ligne([(x0, y0), (x1, y1)], CREME, 2)
        for (xx, yy) in ((x0, y0), (x1, y1)):
            t.ell((xx - 4, yy - 4, xx + 4, yy + 4), fill=CREME)
        t.texte(((x0 + x1) / 2, (y0 + y1) / 2 - 14 + decal), txt, 15, "ui", CREME, "mm", contour=3)
    cote(cx - st(R_ext), cy + st(R_ext) + 24, cx + st(R_ext), cy + st(R_ext) + 24, "Ø 140 studs (mur extérieur, hauteur 30)")
    cote(cx - st(R_piste), cy + st(14), cx + st(R_piste), cy + st(14), "piste Ø 72", 0)
    cote(cx + st(R_piste), cy - st(6), cx + st(R_grad), cy - st(6), "gradins 28", 0)
    t.texte((cx, 984), "vers la place du village (sud, z décroissant)  ▼", 15, "ui", CREME, "mm", contour=3)
    # boussole / légende
    lx = 1060
    t.cadre((lx, 110, 1570, 960), fond=(46, 30, 30))
    t.texte((lx + 24, 130), "Légende et dimensions (PROVISOIRES)", 22, "titre", OR)
    items = [
        ("Emplacement", "au nord du village, centre (0, 0, 380) ; accès par l'allée entre les bases 3 et 4"),
        ("Emprise", "150 × 190 studs avec le parvis ; hors du village actuel (z > 260) : terrain à étendre"),
        ("Piste de combat", "Ø 72 studs, sable damé, cercle de runes Ø 56 et Ø 24, blason central"),
        ("Gradins", "anneau de 28 studs, 7 rangs, PNJ spectateurs animés à bas coût (cartes imposteurs)"),
        ("Mur et tours", "mur 30 studs ; 4 tours de 44 studs, bannières rouges et or, braseros"),
        ("Portes", "Honneur (sud, joueurs) ; Aube et Crépuscule (est / ouest, sorties des dragons)"),
        ("Statues", "8 dragons gardiens de 18 studs, yeux de braise, une famille chacun"),
        ("Loge", "loge des Champions au nord : trophées de saison et blasons des Maîtres primordiaux"),
        ("Parvis", "2 stèles de classement (combattants), pupitre « Entrer dans l'arène », fontaine de feu"),
        ("Collisions", "piste fermée pendant un duel (barrière runique) ; spectateurs dans les gradins seulement"),
        ("Performances", "1 seul modèle instancié ; LOD des gradins ; effets désactivés hors de 250 studs"),
    ]
    y = 175
    for titre, desc in items:
        t.texte((lx + 24, y), titre, 16, "ui", OR)
        mots, lignes, cur = desc.split(" "), [], ""
        for m in mots:
            if len(cur + " " + m) > 58:
                lignes.append(cur); cur = m
            else:
                cur = (cur + " " + m).strip()
        lignes.append(cur)
        for k2, l in enumerate(lignes):
            t.texte((lx + 24, y + 21 + k2 * 19), l, 14, "texte", CREME)
        y += 26 + 19 * len(lignes)
    # petite coupe
    lx = 20
    y0 = 150
    t.cadre((lx, y0 - 40, lx + 500, y0 + 80), fond=(46, 30, 30), r=10)
    t.texte((lx + 24, y0 - 28), "Coupe nord-sud (schéma, hauteurs ×2)", 15, "ui", OR)
    base = y0 + 60
    t.ligne([(lx + 24, base), (lx + 486, base)], CREME, 2)
    t.poly([(lx + 40, base), (lx + 40, base - 27), (lx + 60, base - 27), (lx + 110, base - 6), (lx + 110, base)], fill=PIERRE)
    t.poly([(lx + 470, base), (lx + 470, base - 27), (lx + 450, base - 27), (lx + 400, base - 6), (lx + 400, base)], fill=PIERRE)
    t.rect((lx + 110, base - 4, lx + 400, base), fill=(196, 168, 120))
    t.rect((lx + 34, base - 40, lx + 50, base - 27), fill=ROUGE)
    t.texte((lx + 255, base - 18), "piste", 13, "ui", NOIR, "mm")
    t.texte((800, 18 + 60), "", 10)
    t.texte((1060, 985), "Maquette PROVISOIRE — préparation phase 6, non intégrée, non testée dans Studio", 12, "fin", (220, 210, 190), "lm")
    t.sauver("01_colisee_vue_ensemble.png")


# ------------------------------------------------------------------------------------------------------------
# 2/3. Écran de combat PC et téléphone
# ------------------------------------------------------------------------------------------------------------
def fond_arene(t, l, h):
    t.degrade((0, 0, l, h * 0.55), (40, 30, 70), (200, 110, 70))
    # gradins en arc
    for i in range(6):
        y = h * 0.18 + i * h * 0.055
        c = (90 - i * 6, 78 - i * 6, 74 - i * 6)
        t.ell((-l * 0.2, y, l * 1.2, y + h * 0.9), fill=c)
        # spectateurs (points colorés)
        for k in range(0, int(l), 18):
            yy = y + 6 + (math.sin(k * 0.3 + i) * 3)
            if yy < h * 0.55:
                col = [(200, 60, 60), (60, 120, 200), (230, 190, 80), (80, 170, 90)][(k // 18 + i) % 4]
                t.ell((k, yy, k + 8, yy + 8), fill=col + (150,))
    # bannières
    for bx in (0.12, 0.32, 0.68, 0.88):
        x = l * bx
        t.rect((x - 16, h * 0.08, x + 16, h * 0.30), fill=ROUGE, outline=OR, w=2)
        t.poly([(x - 16, h * 0.30), (x + 16, h * 0.30), (x, h * 0.34)], fill=ROUGE)
        blason(t, x, h * 0.17, 20, OR, (230, 60, 60))
    # sol
    t.ell((-l * 0.3, h * 0.48, l * 1.3, h * 1.6), fill=(186, 150, 104))
    t.ell((l * 0.12, h * 0.56, l * 0.88, h * 1.05), outline=(140, 90, 50), w=5)
    t.ell((l * 0.30, h * 0.66, l * 0.70, h * 0.92), outline=(140, 90, 50), w=4)
    for bx in (0.04, 0.96):
        t.rect((l * bx - 12, h * 0.42, l * bx + 12, h * 0.62), fill=PIERRE_FONCE)
        t.lueur((l * bx, h * 0.41), 30, (255, 140, 40), 220)


def barre_vie(t, x, y, l, h, frac, couleur, droite=False):
    t.rect((x - 3, y - 3, x + l + 3, y + h + 3), fill=NOIR, r=h / 2 + 3)
    t.rect((x, y, x + l, y + h), fill=(60, 20, 24), r=h / 2)
    w = l * frac
    if droite:
        t.rect((x + l - w, y, x + l, y + h), fill=couleur, r=h / 2)
    else:
        t.rect((x, y, x + w, y + h), fill=couleur, r=h / 2)
    t.rect((x + 4, y + 2, x + l - 4, y + h * 0.4), fill=(255, 255, 255, 50), r=h / 4)


def carte_combattant(t, x, y, l, nom, rarete, coul_rar, famille, element, coul_el, pv, pvmax, jauge, droite, echelle=1.0):
    e = echelle
    t.cadre((x, y, x + l, y + 118 * e), fond=(40, 20, 26), r=14)
    ax = x + l - 70 * e if droite else x + 14 * e
    blason(t, ax + 28 * e, y + 52 * e, 46 * e, coul_rar, coul_el)
    tx = x + 20 * e if droite else x + 86 * e
    anc = "la"
    t.texte((tx, y + 14 * e), nom, 24 * e, "titre", CREME, anc, contour=2)
    t.texte((tx, y + 46 * e), f"{rarete} · {famille} · {element}", 15 * e, "ui", coul_rar, anc)
    bx = x + 20 * e if droite else x + 86 * e
    bl = l - 106 * e
    barre_vie(t, bx, y + 72 * e, bl, 18 * e, pv / pvmax, (90, 220, 110) if pv / pvmax > 0.4 else (240, 170, 60), droite)
    t.texte((bx + bl / 2, y + 81 * e), f"{pv} / {pvmax} PV", 13 * e, "ui", CREME, "mm", contour=2)
    # jauge d'ultime
    jx = bx
    t.rect((jx, y + 97 * e, jx + bl, y + 106 * e), fill=(30, 20, 40), r=4)
    t.rect((jx, y + 97 * e, jx + bl * jauge, y + 106 * e), fill=(180, 110, 255), r=4)


def bouton_action(t, cx, cy, r, titre, touche, couleur, recharge=0.0, pret=True, echelle=1.0, sous=None):
    t.ell((cx - r - 6, cy - r - 6, cx + r + 6, cy + r + 6), fill=OR_FONCE)
    t.ell((cx - r - 3, cy - r - 3, cx + r + 3, cy + r + 3), fill=OR)
    t.ell((cx - r, cy - r, cx + r, cy + r), fill=couleur)
    t.ell((cx - r * 0.8, cy - r * 0.85, cx + r * 0.8, cy - r * 0.1), fill=(255, 255, 255, 50))
    if recharge > 0:
        t.d.pieslice([S(cx - r), S(cy - r), S(cx + r), S(cy + r)], -90, -90 + 360 * recharge, fill=(0, 0, 0, 140))
    if pret:
        t.lueur((cx, cy), r * 1.05, couleur, 70)
    t.texte((cx, cy - r * 0.08), titre, 17 * echelle, "ui", CREME, "mm", contour=2)
    if touche:
        demi = max(26, 5 + 4.2 * len(touche)) * echelle
        t.rect((cx - demi, cy + r * 0.32, cx + demi, cy + r * 0.32 + 22 * echelle), fill=(20, 14, 16, 200), outline=OR, w=1, r=5)
        t.texte((cx, cy + r * 0.32 + 11 * echelle), touche, 13 * echelle, "ui", OR, "mm")
    if sous:
        t.texte((cx, cy + r + 18 * echelle), sous, 13 * echelle, "texte", CREME, "mm", contour=2)


def scene_duel(t, l, h, e=1.0):
    fond_arene(t, l, h)
    # télégraphe de capacité adverse (cercle rouge au sol sous le dragon du joueur)
    gx, gy = l * 0.33, h * 0.78
    t.ell((gx - 150 * e, gy - 40 * e, gx + 150 * e, gy + 40 * e), fill=(255, 40, 40, 70), outline=(255, 90, 90), w=4)
    t.ell((gx - 90 * e, gy - 24 * e, gx + 90 * e, gy + 24 * e), outline=(255, 140, 140, 200), w=3)
    # dragons
    aura_elementaire(t, l * 0.32, h * 0.74, 120 * e, (90, 170, 255))
    dragon(t, l * 0.32, h * 0.70, 1.05 * e, 1, (60, 120, 200), (170, 210, 240), (230, 240, 255), (120, 220, 255))
    aura_elementaire(t, l * 0.69, h * 0.72, 130 * e, (255, 110, 40))
    dragon(t, l * 0.69, h * 0.68, 1.0 * e, -1, (170, 50, 40), (240, 170, 110), (60, 30, 30), (255, 170, 60), "hydre")
    # souffle de feu en préparation (lueurs)
    for k in range(7):
        t.lueur((l * 0.55 - k * 22 * e, h * 0.43 + k * 6 * e), (26 - k * 2) * e, (255, 150 - k * 10, 40), 150)


def maquette_combat_pc():
    l, h = 1600, 900
    t = Toile(l, h)
    scene_duel(t, l, h)
    carte_combattant(t, 24, 20, 520, "Givrécaille", "Épique", (190, 120, 255), "Quadrupède", "Glace", (120, 220, 255), 1340, 1820, 0.72, False)
    carte_combattant(t, l - 544, 20, 520, "Pyrohydre", "Légendaire", (255, 190, 60), "Hydre", "Feu", (255, 120, 40), 980, 1950, 0.35, True)
    # chrono + manches
    t.cadre((l / 2 - 90, 18, l / 2 + 90, 128), fond=(40, 20, 26), r=14)
    t.texte((l / 2, 58), "0:41", 40, "titre", CREME, "mm", contour=3)
    t.texte((l / 2, 98), "MANCHE 2 / 3", 14, "ui", OR, "mm")
    for k, c in enumerate([(80, 200, 110), (120, 110, 100), (120, 110, 100)]):
        t.ell((l / 2 - 40 + k * 32 - 9, 110, l / 2 - 40 + k * 32 + 9, 128), fill=c, outline=OR, w=2)
    # avantage élémentaire
    t.rect((l / 2 - 175, 140, l / 2 + 175, 176), fill=(20, 40, 60, 200), outline=(120, 220, 255), w=2, r=10)
    t.texte((l / 2, 158), "Glace bat Nature  ·  ta faiblesse : Feu (×0,90)", 15, "ui", CREME, "mm")
    # alerte télégraphe
    t.rect((l * 0.20, 210, l * 0.46, 252), fill=(140, 20, 20, 210), outline=(255, 140, 140), w=2, r=10)
    t.texte((l * 0.33, 231), "! Triple morsure dans 0,4 s — ESQUIVE !", 17, "ui", CREME, "mm")
    # boutons d'action (bas centre-droit, ordre identique sur tous les appareils)
    by = h - 110
    bouton_action(t, l - 470, by, 62, "ESQUIVE", "Espace", (60, 130, 200), sous="prête")
    bouton_action(t, l - 320, by - 20, 70, "CAPACITÉ", "Q / clic G", (200, 110, 40), recharge=0.35, pret=False, sous="Griffes croisées · 2,4 s")
    bouton_action(t, l - 160, by - 40, 80, "ULTIME", "E / clic D", (130, 70, 220), recharge=0.28, pret=False, sous="Hiver éternel · 72 %")
    # rappel commandes
    t.cadre((24, h - 170, 520, h - 44), fond=(30, 16, 22), r=12)
    t.texte((44, h - 156), "Commandes (identiques partout)", 17, "ui", OR)
    lignes = ["L'attaque de base est automatique.", "Ordinateur : Espace · Q · E (ou clics)", "Manette : B esquive · X capacité · Y ultime",
              "Téléphone : 3 gros boutons à droite"]
    for k, s in enumerate(lignes):
        t.texte((44, h - 128 + k * 21), s, 15, "texte", CREME)
    t.texte((l / 2, h - 12), "Maquette PROVISOIRE — écran de combat ordinateur 1600 × 900 — non intégrée", 12, "fin", (240, 230, 210), "mm", contour=2)
    t.sauver("02_combat_ordinateur.png")


def maquette_combat_mobile():
    l, h = 844 * 2, 390 * 2  # téléphone paysage à l'échelle 2
    t = Toile(l, h)
    scene_duel(t, l, h, 0.95)
    # zones sûres : encoche à gauche (60 px), barre système en bas
    carte_combattant(t, 80, 16, 560, "Givrécaille", "Épique", (190, 120, 255), "Quadrupède", "Glace", (120, 220, 255), 1340, 1820, 0.72, False, 1.0)
    carte_combattant(t, l - 640, 16, 560, "Pyrohydre", "Légendaire", (255, 190, 60), "Hydre", "Feu", (255, 120, 40), 980, 1950, 0.35, True, 1.0)
    t.cadre((l / 2 - 80, 16, l / 2 + 80, 110), fond=(40, 20, 26), r=14)
    t.texte((l / 2, 52), "0:41", 38, "titre", CREME, "mm", contour=3)
    t.texte((l / 2, 90), "MANCHE 2 / 3", 15, "ui", OR, "mm")
    t.rect((l * 0.12, 180, l * 0.50, 236), fill=(140, 20, 20, 220), outline=(255, 140, 140), w=3, r=12)
    t.texte((l * 0.31, 208), "! ESQUIVE MAINTENANT !", 26, "ui", CREME, "mm")
    # 3 gros boutons (≥ 88 px réels = 176 à l'échelle 2) en arc, pouce droit
    bouton_action(t, l - 520, h - 120, 82, "ESQUIVE", None, (60, 130, 200), echelle=1.5)
    bouton_action(t, l - 330, h - 190, 92, "CAPACITÉ", None, (200, 110, 40), recharge=0.35, pret=False, echelle=1.6)
    bouton_action(t, l - 140, h - 280, 102, "ULTIME", None, (130, 70, 220), recharge=0.28, pret=False, echelle=1.7)
    # bouton abandon discret (gauche, loin des actions)
    t.rect((80, h - 92, 280, h - 32), fill=(30, 16, 22, 220), outline=OR, w=2, r=12)
    t.texte((180, h - 62), "Quitter (sans perte)", 18, "ui", CREME, "mm")
    t.texte((l / 2, h - 12), "Maquette PROVISOIRE — téléphone 844 × 390 (rendu ×2) — boutons ≥ 88 px réels, encoche évitée", 14, "fin", (240, 230, 210), "mm", contour=2)
    t.sauver("03_combat_telephone.png")


# ------------------------------------------------------------------------------------------------------------
# 4. Écran des rangs, médailles et classements
# ------------------------------------------------------------------------------------------------------------
RANGS = [
    ("Bronze", (176, 112, 64), (230, 120, 60), 0, False, False, 0),
    ("Argent", (190, 196, 206), (90, 170, 255), 1, False, False, 0),
    ("Or", (236, 186, 70), (230, 50, 60), 2, False, False, 0),
    ("Émeraude", (70, 190, 120), (230, 255, 200), 2, True, False, 0),
    ("Saphir", (60, 110, 220), (200, 230, 255), 3, True, False, 0),
    ("Rubis", (200, 40, 60), (255, 210, 120), 3, True, False, 1),
    ("Champion draconique", (120, 60, 180), (255, 200, 80), 3, True, True, 2),
    ("Maître primordial", (40, 30, 40), (255, 70, 20), 3, True, True, 3),
]


def maquette_rangs():
    l, h = 1600, 900
    t = Toile(l, h)
    t.degrade((0, 0, l, h), (70, 18, 24), (30, 8, 12))
    t.ruban(l / 2, 14, 560, "Arène des blasons — Rangs", 30)
    # bandeau des 8 rangs
    t.cadre((30, 100, l - 30, 360), fond=(56, 16, 22), r=16)
    for i, (nom, metal, gemme, chev, ailes, cour, etoiles) in enumerate(RANGS):
        cx = 120 + i * 194
        actif = i == 4
        if actif:
            t.lueur((cx, 210), 90, (255, 220, 120), 120)
            t.rect((cx - 92, 116, cx + 92, 346), outline=OR, w=3, r=14)
        blason(t, cx, 205, 84, metal, gemme, chev, ailes, cour, etoiles)
        t.texte((cx, 300), nom, 17 if len(nom) < 14 else 14, "ui", OR if actif else CREME, "mm", contour=2)
        sous = ["0", "1 025", "1 075", "1 125", "1 175", "1 225", "1 290", "1 360"][i]
        t.texte((cx, 324), f"dès {sous} pts", 13, "texte", (220, 200, 180), "mm")
    # profil du joueur
    t.cadre((30, 390, 520, 870), fond=(46, 14, 20), r=16)
    blason(t, 140, 490, 110, (60, 110, 220), (200, 230, 255), 3, True)
    t.texte((220, 440), "Saphir", 34, "titre", CREME, "la", contour=3)
    t.texte((222, 486), "1 198 points de rang", 18, "ui", OR)
    barre_vie(t, 222, 516, 270, 18, 0.46, (90, 170, 255))
    t.texte((222, 545), "prochain : Rubis (1 225)", 14, "texte", CREME)
    stats = [("Victoires / défaites", "37 / 29"), ("Meilleure série", "6"), ("Dragon favori", "Givrécaille"),
             ("Médailles draconiques", "1 140"), ("Médailles cette semaine", "260 / 600")]
    for k, (a, b) in enumerate(stats):
        y = 600 + k * 44
        t.rect((50, y, 500, y + 36), fill=(0, 0, 0, 70), r=8)
        t.texte((64, y + 18), a, 16, "texte", CREME, "lm")
        t.texte((486, y + 18), b, 17, "ui", OR, "rm")
    t.texte((64, 830), "Une défaite ne fait jamais descendre de palier.", 14, "texte", (200, 230, 190))
    t.texte((64, 850), "Aucun dragon, objet ni pièce n'est jamais perdu.", 14, "texte", (200, 230, 190))
    # récompenses déterminées
    t.cadre((550, 390, 1060, 870), fond=(46, 14, 20), r=16)
    t.texte((570, 404), "Récompenses déterminées (aucun hasard)", 20, "titre", OR)
    recs = [("Bannière de Saphir", "atteindre Saphir", True), ("Titre « Briseur d'écailles »", "50 victoires", False),
            ("Traînée d'arène bleue", "300 médailles", True), ("Socle de perchoir en blason", "800 médailles", True),
            ("Selle de parade d'arène", "1 500 médailles", False), ("Statue de ton dragon au Colisée", "Maître primordial en fin de saison", False)]
    for k, (a, b, ok) in enumerate(recs):
        y = 450 + k * 66
        t.rect((570, y, 1040, y + 56), fill=(0, 0, 0, 80), outline=(OR if ok else (110, 90, 80)), w=2, r=10)
        blason(t, 600, y + 28, 30, OR if ok else (120, 110, 100), (230, 60, 60))
        t.texte((630, y + 18), a, 16, "ui", CREME, "lm")
        t.texte((630, y + 40), b, 13, "texte", (220, 200, 180), "lm")
        t.texte((1026, y + 28), "OBTENU" if ok else "à gagner", 14, "ui", (120, 230, 130) if ok else (230, 200, 150), "rm")
    t.texte((570, 852), "Rien n'est vendu ; uniquement cosmétique ou honorifique.", 13, "texte", (200, 230, 190))
    # classement global
    t.cadre((1090, 390, l - 30, 870), fond=(46, 14, 20), r=16)
    t.texte((1110, 404), "Classement des combattants", 20, "titre", OR)
    t.texte((1110, 436), "Saison 1 · mondial · rafraîchi toutes les 5 min", 13, "texte", (220, 200, 180))
    for k in range(9):
        y = 466 + k * 40
        moi = k == 8
        t.rect((1106, y, l - 46, y + 34), fill=((60, 110, 220, 120) if moi else (0, 0, 0, 70)), r=8)
        place = [1, 2, 3, 4, 5, 6, 7, 8, 1834][k]
        t.texte((1130, y + 17), f"{place}", 16, "ui", OR if place <= 3 else CREME, "mm")
        nom = "Toi" if moi else f"Joueur exemple {k + 1}"
        t.texte((1160, y + 17), nom, 15, "ui", CREME, "lm")
        pts = [1612, 1590, 1561, 1540, 1522, 1498, 1475, 1460, 1198][k]
        t.texte((l - 60, y + 17), f"{pts}", 15, "ui", OR, "rm")
    t.texte((1110, 838), "Noms fictifs. Aucun classement de dépenses.", 13, "texte", (200, 230, 190))
    t.texte((l / 2, h - 10), "Maquette PROVISOIRE — rangs, médailles et classement — non intégrée", 12, "fin", (240, 230, 210), "mm", contour=2)
    t.sauver("04_rangs_et_classement.png")


# ------------------------------------------------------------------------------------------------------------
# 5. Planche des capacités et de la roue des éléments
# ------------------------------------------------------------------------------------------------------------
def maquette_roue():
    l, h = 1600, 900
    t = Toile(l, h)
    t.degrade((0, 0, l, h), (30, 22, 40), (14, 10, 20))
    t.ruban(l / 2, 14, 640, "Roue des éléments et capacités", 28)
    roue = ["Eau", "Feu", "Glace", "Nature", "Terre", "Foudre", "Metal", "Cristal", "Poison", "Vent", "Lumiere", "Tenebres", "Cosmos", "Neant"]
    noms = {"Metal": "Métal", "Lumiere": "Lumière", "Tenebres": "Ténèbres", "Neant": "Néant"}
    couls = [(60, 140, 230), (240, 90, 40), (150, 220, 255), (80, 190, 80), (150, 110, 60), (250, 220, 60), (170, 175, 185),
             (230, 130, 240), (140, 200, 60), (190, 240, 220), (255, 240, 170), (90, 60, 120), (80, 70, 220), (40, 30, 40)]
    cx, cy, R = 430, 480, 300
    t.ell((cx - R - 40, cy - R - 40, cx + R + 40, cy + R + 40), outline=OR_FONCE, w=4)
    pos = []
    for k, e in enumerate(roue):
        a = -math.pi / 2 + k * 2 * math.pi / len(roue)
        pos.append((cx + R * math.cos(a), cy + R * math.sin(a)))
    for k in range(len(roue)):
        (x0, y0), (x1, y1) = pos[k], pos[(k + 1) % len(roue)]
        mx, my = x0 + (x1 - x0) * 0.62, y0 + (y1 - y0) * 0.62
        t.ligne([(x0, y0), (mx, my)], OR, 4)
        ang = math.atan2(y1 - y0, x1 - x0)
        t.poly([(mx + 14 * math.cos(ang), my + 14 * math.sin(ang)), (mx + 10 * math.cos(ang + 2.4), my + 10 * math.sin(ang + 2.4)),
                (mx + 10 * math.cos(ang - 2.4), my + 10 * math.sin(ang - 2.4))], fill=OR)
    for k, e in enumerate(roue):
        x, y = pos[k]
        t.lueur((x, y), 40, couls[k], 120)
        t.ell((x - 36, y - 36, x + 36, y + 36), fill=couls[k], outline=OR, w=3)
        t.texte((x, y), noms.get(e, e), 14, "ui", CREME, "mm", contour=3)
    t.texte((cx, cy - 20), "Chaque élément", 20, "titre", CREME, "mm")
    t.texte((cx, cy + 10), "domine le SUIVANT", 20, "titre", OR, "mm")
    t.texte((cx, cy + 44), "×1,15 donnés · ×0,90 subis", 16, "ui", CREME, "mm")
    # capacités par famille
    t.cadre((820, 90, l - 30, 870), fond=(40, 20, 30), r=16)
    t.texte((840, 104), "Capacité spéciale (famille) — recharge 7 s, préparation 0,6 s", 18, "titre", OR)
    import sys
    sys.path.insert(0, os.path.join(ICI, "..", "simulation"))
    import combat_arene as C
    fam = getattr(C, "FAMILLES_V1", C.FAMILLES_V0)
    def eff_f(f):
        e = f["effet"]
        return {"jauge": "+15 jauge d'ultime", "etourdit": f"étourdit {f.get('duree', 1.0):g} s", "esquive": "recharge l'esquive",
                "bouclier": f"bouclier {round(100 * f.get('valeur', 0.25))} % 4 s",
                "autoesquive": f"évite la prochaine attaque ({f.get('duree', 0):g} s)" if f.get("duree") else "évite la prochaine attaque",
                "soin": f"soigne {round(100 * f.get('valeur', 0.10))} % des PV", "renvoi": f"renvoie 40 % pendant {f.get('duree', 3.0):g} s",
                "perce": "ignore la défense", None: "dégâts purs"}[e]
    y = 140
    for nomf, f in fam.items():
        t.rect((840, y, l - 50, y + 34), fill=(0, 0, 0, 70), r=8)
        t.texte((856, y + 17), nomf, 15, "ui", OR, "lm")
        t.texte((990, y + 17), f["cap"], 15, "ui", CREME, "lm")
        t.texte((1230, y + 17), f"×{f['mult']:g} · {eff_f(f)}", 14, "texte", (220, 210, 190), "lm")
        y += 38
    t.texte((840, y + 10), "Ultime (élément) — jauge à 100, préparation 1 s", 18, "titre", OR)
    y += 44
    def eff_u(u):
        e = u["effet"]
        return {"brulure": f"brûlure {round(400 * u.get('valeur', 0.25)) / 100:g}×ATQ / 4 s", "ralentit": f"ralentit {u.get('duree', 4.0):g} s",
                "etourdit": f"étourdit {u.get('duree', 1.5):g} s", "soin": f"soigne {round(100 * u.get('valeur', 0.12))} %",
                "bouclier": f"bouclier {round(100 * u.get('valeur', 0.35))} % {u.get('duree', 5.0):g} s",
                "perce": "ignore la défense", "inesquivable": "esquive difficile"}[e]
    items = list(getattr(C, "ULTIMES_V1", C.ULTIMES).items())
    for k, (el, u) in enumerate(items):
        col = k % 2
        row = k // 2
        x = 840 + col * 360
        yy = y + row * 30
        t.texte((x, yy), f"{noms.get(el, el)} : {u['nom']}", 14, "ui", CREME)
        t.texte((x + 196, yy + 1), f"×{u['mult']:g} · {eff_u(u)}", 12, "texte", (220, 210, 190))
    t.texte((l / 2, h - 10), "Planche PROVISOIRE — réglage v1 de simulation/combat_arene.py — non intégrée", 12, "fin", (240, 230, 210), "mm", contour=2)
    t.sauver("05_roue_elements_capacites.png")


if __name__ == "__main__":
    maquette_colisee()
    maquette_combat_pc()
    maquette_combat_mobile()
    maquette_rangs()
    maquette_roue()
