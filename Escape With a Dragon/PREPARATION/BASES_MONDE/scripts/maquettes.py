# -*- coding: utf-8 -*-
"""Maquettes PNG de la préparation « Bases et monde » (PIL seulement, dessins originaux, PROPOSITIONS PROVISOIRES).

Usage : python PREPARATION/BASES_MONDE/scripts/maquettes.py
Sorties (PREPARATION/BASES_MONDE/maquettes/) :
  01_base_medievale_vue_dessus.png   plan coté d'une base, 21 emplacements à leurs positions réelles (Layout.luau)
  02_base_medievale_elevations.png   élévation depuis la place + coupe latérale (hauteurs réelles des perchoirs)
  03_planche_9_themes.png            même structure modulaire habillée par les 9 thèmes
  04_carte_passages_secrets.png      12 biomes en enfilade + village et Grotte du Dragon oublié
"""
import math
import os
import sys

from PIL import Image, ImageDraw, ImageFont, ImageFilter

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
import donnees as D  # noqa: E402

OUT = os.path.join(ICI, "..", "maquettes")
os.makedirs(OUT, exist_ok=True)


def police(nom, t):
    try:
        return ImageFont.truetype(nom, t)
    except OSError:
        return ImageFont.load_default()


F = {k: police(n, t) for k, (n, t) in {
    "titre": ("georgiab.ttf", 40), "sous": ("georgia.ttf", 22), "h": ("georgiab.ttf", 24), "hs": ("georgiab.ttf", 19),
    "t": ("segoeui.ttf", 17), "tb": ("segoeuib.ttf", 17), "p": ("segoeui.ttf", 14), "pb": ("segoeuib.ttf", 14),
    "pp": ("segoeui.ttf", 12), "num": ("segoeuib.ttf", 13)}.items()}

PARCH = (244, 232, 204)
ENCRE = (58, 40, 30)
OR = (214, 162, 52)
NUIT = (26, 22, 40)


def mix(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def sombre(c, k=0.7):
    return tuple(int(v * k) for v in c[:3])


def clair(c, k=0.35):
    return mix(c, (255, 255, 255), k)


def texte(d, xy, s, f="t", fill=ENCRE, anchor="la", contour=None):
    if contour:
        d.text(xy, s, font=F[f], fill=fill, anchor=anchor, stroke_width=2, stroke_fill=contour)
    else:
        d.text(xy, s, font=F[f], fill=fill, anchor=anchor)


def parchemin(w, h):
    im = Image.new("RGB", (w, h), PARCH)
    d = ImageDraw.Draw(im)
    for k in range(0, 60, 3):  # vignettage chaud des bords
        c = mix(PARCH, (196, 160, 110), (60 - k) / 60 * 0.55)
        d.rectangle([k, k, w - 1 - k, h - 1 - k], outline=c, width=3)
    return im


def cadre_titre(d, w, titre, sous):
    d.rectangle([18, 14, w - 18, 96], fill=NUIT, outline=OR, width=3)
    texte(d, (40, 22), titre, "titre", (255, 228, 160))
    texte(d, (42, 68), sous, "p", (214, 200, 230))


def tirets(d, a, b, fill, w=2, on=8, off=6):
    (x0, y0), (x1, y1) = a, b
    L = math.hypot(x1 - x0, y1 - y0)
    if L == 0:
        return
    k = 0.0
    while k < L:
        e = min(L, k + on)
        d.line([(x0 + (x1 - x0) * k / L, y0 + (y1 - y0) * k / L), (x0 + (x1 - x0) * e / L, y0 + (y1 - y0) * e / L)],
               fill=fill, width=w)
        k += on + off


def cercle_tirets(d, c, r, fill, w=2):
    n = max(12, int(r / 3))
    for k in range(0, n, 2):
        a0, a1 = 2 * math.pi * k / n, 2 * math.pi * (k + 1) / n
        d.line([(c[0] + r * math.cos(a0), c[1] + r * math.sin(a0)), (c[0] + r * math.cos(a1), c[1] + r * math.sin(a1))],
               fill=fill, width=w)


def etoile(d, c, r, fill, outline=None, n=5):
    pts = []
    for k in range(2 * n):
        rr = r if k % 2 == 0 else r * 0.45
        a = -math.pi / 2 + math.pi * k / n
        pts.append((c[0] + rr * math.cos(a), c[1] + rr * math.sin(a)))
    d.polygon(pts, fill=fill, outline=outline)


# =========================================================================================================
# 01 — Vue de dessus
# =========================================================================================================
def vue_dessus():
    S = 8.0
    X0, X1, Z0, Z1 = -72, 72, -74, 84
    W, H = int((X1 - X0) * S) + 640, int((Z1 - Z0) * S) + 150
    im = parchemin(W, H)
    d = ImageDraw.Draw(im)
    ox, oy = 30, 120

    def P(x, z):
        return (ox + (x - X0) * S, oy + (Z1 - z) * S)

    def rect(x0, z0, x1, z1, **k):
        a, b = P(x0, z1), P(x1, z0)
        d.rectangle([a[0], a[1], b[0], b[1]], **k)

    def disque(x, z, r, **k):
        cx, cy = P(x, z)
        d.ellipse([cx - r * S, cy - r * S, cx + r * S, cy + r * S], **k)

    cadre_titre(d, W, "Aire des Dragonniers — plan d'une base (vue de dessus)",
                "PROPOSITION PROVISOIRE · positions fonctionnelles reprises telles quelles de Layout.luau · 1 case = 10 studs"
                " · le devant (-Z) regarde la place centrale")
    # herbe et cour
    rect(X0, Z0, X1, Z1, fill=(118, 170, 92))
    for gx in range(X0, X1, 10):
        a, b = P(gx, Z0), P(gx, Z1)
        d.line([a, b], fill=(108, 158, 84), width=1)
    for gz in range(Z0 - Z0 % 10, Z1, 10):
        a, b = P(X0, gz), P(X1, gz)
        d.line([a, b], fill=(108, 158, 84), width=1)
    rect(-55, -55, 55, 64, fill=(196, 182, 160))  # cour pavée (parcelle prolongée à l'arrière jusqu'à +64)
    for gx in range(-55, 55, 5):
        for gz in range(-55, 64, 5):
            if (gx // 5 + gz // 5) % 2:
                rect(gx, gz, gx + 5, gz + 5, fill=(188, 173, 150))
    # ancienne parcelle (repère)
    a, b = P(-55, 55), P(55, -55)
    for (p, q) in [((a[0], a[1]), (b[0], a[1])), ((b[0], a[1]), (b[0], b[1])), ((b[0], b[1]), (a[0], b[1])),
                   ((a[0], b[1]), (a[0], a[1]))]:
        tirets(d, p, q, (120, 110, 150), 1, 5, 5)
    # chemin d'entrée et chemin des porteurs
    rect(-9, -55, 9, -12, fill=(214, 196, 160))
    rect(-4, -44, 4, -10, fill=(236, 214, 150))
    for z in (-38, -31, -24, -17):
        cx, cy = P(0, z)
        d.polygon([(cx - 10, cy + 6), (cx + 10, cy + 6), (cx, cy - 8)], fill=(255, 214, 90), outline=(160, 110, 30))
    # remparts (collision) : côtés et arrière, tours d'angle, porte
    murc, murb = (132, 118, 104), (92, 80, 70)
    rect(-55, -55, -51, 64, fill=murc, outline=murb, width=2)
    rect(51, -55, 55, 64, fill=murc, outline=murb, width=2)
    rect(-55, 60, 55, 64, fill=murc, outline=murb, width=2)
    rect(-55, -55, -GATE - 5, -51, fill=murc, outline=murb, width=2)
    rect(GATE + 5, -55, 55, -51, fill=murc, outline=murb, width=2)
    for x in range(-53, 54, 4):  # créneaux arrière
        rect(x, 62.5, x + 2, 64, fill=murb)
    for (x, z) in ((-50, -50), (50, -50), (-50, 59), (50, 59)):
        disque(x, z, 6, fill=(150, 134, 118), outline=murb, width=3)
        disque(x, z, 3.2, fill=(154, 59, 46))
    for x in (-GATE - 4.5, GATE + 4.5):  # tours de la porte
        disque(x, -53, 5, fill=(150, 134, 118), outline=murb, width=3)
        disque(x, -53, 2.6, fill=(154, 59, 46))
    # ouverture de la porte : cotation
    a, b = P(-GATE, -60), P(GATE, -60)
    d.line([a, b], fill=(160, 30, 30), width=2)
    for p in (a, b):
        d.line([(p[0], p[1] - 6), (p[0], p[1] + 6)], fill=(160, 30, 30), width=2)
    texte(d, ((a[0] + b[0]) / 2, a[1] + 4), "ouverture conservée : ±22 (44 studs), hauteur libre ≥ 18", "pb",
          (160, 30, 30), "ma")
    # gradins des perchoirs (hémicycle)
    for row, coul in ((2, (170, 156, 140)), (1, (182, 168, 150)), (0, (194, 180, 160))):
        pts = []
        for k in range(0, 61):
            x = -44 + 88 * k / 60
            z = 30 + row * 12 - abs(x / 12.5) * 2 - 6
            pts.append(P(x, z))
        for k in range(60, -1, -1):
            x = -44 + 88 * k / 60
            z = 30 + row * 12 - abs(x / 12.5) * 2 + 6
            pts.append(P(x, z))
        d.polygon(pts, fill=coul, outline=(120, 106, 92))
    for x in (-46.5, 46.5):  # escaliers latéraux
        rect(x - 2.5, 20, x + 2.5, 46, fill=(206, 192, 170), outline=(120, 106, 92))
        for z in range(21, 46, 2):
            a, b = P(x - 2.5, z), P(x + 2.5, z)
            d.line([a, b], fill=(150, 136, 120), width=1)
    # 21 perchoirs à leurs positions exactes
    for i in range(1, D.MAX_SLOTS + 1):
        x, y, z = D.slot_local(i)
        disque(x, z, 3.5, fill=(112, 104, 128), outline=(60, 50, 70), width=2)
        cx, cy = P(x, z)
        for k in range(4):  # 4 griffes de pierre
            a = math.pi / 4 + k * math.pi / 2
            d.polygon([(cx + 2.2 * S * math.cos(a), cy + 2.2 * S * math.sin(a)),
                       (cx + 4.6 * S * math.cos(a + 0.18), cy + 4.6 * S * math.sin(a + 0.18)),
                       (cx + 2.8 * S * math.cos(a + 0.5), cy + 2.8 * S * math.sin(a + 0.5))], fill=(84, 76, 96))
        texte(d, (cx, cy), str(i), "num", (255, 240, 200), "mm")
    # statue du gardien de l'aire (arrière, hors parcelle d'origine)
    disque(0, 70, 7, fill=(160, 150, 170), outline=(80, 70, 90), width=3)
    texte(d, P(0, 70), "S1", "pb", (40, 30, 50), "mm")
    # calice runique (entonnoir), vortex (inchangé), aqueduc, bassin
    disque(0, 18, 11, fill=(236, 200, 110), outline=(150, 110, 30), width=3)
    disque(0, 18, 7, fill=(120, 80, 200), outline=(255, 230, 150), width=2)
    for r in (13, 15.5):
        cercle_tirets(d, P(0, 18), r * S, (130, 90, 220), 2)
    cercle_tirets(d, P(0, 26), 4 * S, (200, 40, 160), 2)
    texte(d, P(0, 26.5), "V", "pb", (200, 40, 160), "mm")
    rect(-2, -4, 2, 7, fill=(140, 200, 255), outline=(110, 90, 70), width=2)
    disque(0, -10, 7, fill=(124, 112, 100), outline=(80, 70, 60), width=2)
    disque(0, -10, 5, fill=(150, 210, 255))
    # incubateurs (3 actifs + 2 réservés) sous la halle des couvées, autels d'invocation (Roll)
    rect(-51, -16, -24, 17, fill=(160, 120, 84), outline=(100, 70, 40), width=2)  # halle ouverte (toit vu de dessus)
    for z in range(-14, 17, 4):
        a, b = P(-51, z), P(-24, z)
        d.line([a, b], fill=(140, 100, 66), width=1)
    for i in range(1, D.MAX_INCUBATORS + 1):
        x, _, z = D.incubator_local(i)
        disque(x, z, 4, fill=(110, 90, 80), outline=(60, 40, 30), width=2)
        disque(x, z, 2.2, fill=(255, 150, 60))
        texte(d, P(x, z), f"I{i}", "num", (40, 20, 10), "mm")
    for k, z in enumerate((12, 1)):
        cercle_tirets(d, P(-30, z), 4 * S, (60, 30, 10), 3)
        texte(d, P(-30, z), f"I{4 + k}", "num", (60, 30, 10), "mm")
    for i in range(1, D.MAX_ROLL + 1):
        x, _, z = D.roll_local(i)
        disque(x, z, 4.2, fill=(120, 150, 190), outline=(50, 60, 90), width=2)
        for k in range(3):
            a = math.pi * 2 * k / 3 + 0.4
            disque(x + 5.2 * math.cos(a), z + 5.2 * math.sin(a), 1.0, fill=(96, 92, 110))
        texte(d, P(x, z), f"R{i}", "num", (20, 30, 60), "mm")
    # fusion, panneau, vitrine, stand, apparition, statues de la porte, braseros, lanternes
    fx, _, fz = D.FUSION
    rect(fx - 2.5, fz - 6, fx + 4, fz + 6, fill=(150, 90, 170), outline=(80, 40, 90), width=2)
    texte(d, P(fx + 0.7, fz), "Fu", "num", (255, 240, 255), "mm")
    px, _, pz = D.LOCAL["UpgradePanel"]
    rect(px - 8, pz - 1.5, px + 8, pz + 1.5, fill=(70, 60, 120), outline=(30, 20, 60), width=2)
    texte(d, P(px, pz - 4.5), "zone des panneaux (autre lot)", "pp", (50, 40, 90), "mm")
    sx, _, sz = D.LOCAL["Showcase"]
    rect(sx - 6, sz - 3, sx + 6, sz + 3, fill=(230, 200, 120), outline=(140, 100, 30), width=2)
    rect(-8, -48, 8, -40, fill=(170, 60, 50), outline=(100, 30, 20), width=2)
    for k in range(-8, 8, 2):
        rect(k, -48, k + 1, -40, fill=(245, 240, 230))
    texte(d, P(0, -44), "VENTE", "pb", (90, 20, 10), "mm")
    disque(0, -36, 2, fill=(255, 255, 255), outline=(60, 60, 60), width=2)
    for x in (-GATE - 4.5, GATE + 4.5):
        texte(d, P(x, -45), "S2 (au sommet)", "num", (40, 30, 50), "mm")
    for (x, z) in ((-14, -50), (14, -50), (-30, 54), (30, 54), (-48, -30), (48, -40), (-20, 8), (20, 8)):
        disque(x, z, 1.3, fill=(255, 140, 40), outline=(120, 50, 10), width=1)
    for (x, z) in ((-12, -30), (12, -30), (-12, -16), (12, -16), (-25, 0), (25, 0)):
        disque(x, z, 0.8, fill=(255, 220, 120), outline=(120, 90, 30), width=1)
    # bannière d'identité
    for x in (-GATE - 4.5, GATE + 4.5):
        cx, cy = P(x, -53)
        d.rectangle([cx - 4, cy - 30, cx + 4, cy - 14], fill=D.BASE_IDENTITE[0], outline=OR)
    # flèche vers la place
    cx, cy = P(0, -70)
    d.polygon([(cx - 14, cy - 10), (cx + 14, cy - 10), (cx, cy + 10)], fill=NUIT)
    texte(d, (cx + 22, cy - 6), "vers la place centrale (-Z)", "pb", NUIT)
    # légende
    lx = ox + (X1 - X0) * S + 26
    ly = 128
    texte(d, (lx, ly), "Légende (repère local, studs)", "h")
    items = [
        ("1-21", "Perchoirs à griffes sur gradins (3 rangées de 7, positions de Layout.slotLocal, sommet à y 2 / 5 / 8)"),
        ("V", "Vortex (0, 78, 26) : INCHANGÉ, stade de Rebirth seulement"),
        ("Calice", "Calice runique = entonnoir (0, 14, 18), anneaux runiques flottants (tirets)"),
        ("Aqueduc", "Rivière de lumière : sortie (0, 3, 6) → bassin des orbes (0, 1, -10)"),
        ("Flèches", "Chemin des porteurs (lézards) bassin → vente, runes dorées au sol"),
        ("VENTE", "Comptoir du marchand (0, 1, -44), ±8 ; passages libres de 14 de chaque côté"),
        ("I1-I3", "Couveuses à braise (x -42, z 12 / 1 / -10) sous la halle ouverte des couvées"),
        ("I4-I5", "Places réservées PROPOSÉES (-30 ; 12) et (-30 ; 1) : Layout actuel les mettrait sur la fusion"),
        ("R1-R5", "Autels d'invocation (Roll) x 42, z 12 → -32, 3 menhirs chacun"),
        ("Fu", "Station de fusion (-44,5 ; -27) inchangée"),
        ("Panneaux", "Zone réservée aux panneaux physiques d'amélioration (lot séparé)"),
        ("Vitrine", "Galerie des trophées (30, 0, -38)"),
        ("S1 / S2", "Statue du gardien de l'aire (arrière, hors cour) / dragons de garde au sommet des tours de porte"),
        ("Remparts", "Collision : murs latéraux et arrière, 4 tours d'angle, 2 tours de porte"),
        ("Points", "Braseros (orange, 8 lumières max.) et lanternes (jaune)"),
        ("Tirets gris", "Ancienne parcelle 110 × 110 ; arrière prolongé jusqu'à z = +64"),
    ]
    y = ly + 40
    for k, v in items:
        texte(d, (lx, y), k, "pb", (120, 40, 30))
        lignes_txt = []
        mots, cur = v.split(), ""
        for m in mots:
            if d.textlength(cur + " " + m, font=F["p"]) > 470:
                lignes_txt.append(cur)
                cur = m
            else:
                cur = (cur + " " + m).strip()
        lignes_txt.append(cur)
        for t in lignes_txt:
            texte(d, (lx + 92, y), t, "p")
            y += 19
        y += 8
    y += 10
    d.rectangle([lx, y, lx + 560, y + 256], outline=(160, 30, 30), width=2)
    texte(d, (lx + 12, y + 10), "Contraintes respectées / mesurées", "hs", (160, 30, 30))
    contraintes = ["21 emplacements, mêmes positions, même hauteur de dépose des dragons",
                   "aucun bâtiment pour ouvrir un menu (halle ouverte, autels, comptoir)",
                   "ouverture avant ±22, couloir central et chemin des lézards libres",
                   "MESURÉ : la clôture arrière actuelle (z 54) traverse le perchoir 18",
                   "  → rempart reculé à z 60-64 (côté extérieur du village, place libre)",
                   "CALCULÉ : parcelles 1-3 et 2-4 recouvertes de ~12 studs (bases non",
                   "  parallèles) → orientation à décider avant les remparts (README §1.6)",
                   "le calice (y 10-18) surplombe le perchoir 4 (y 2), comme aujourd'hui",
                   "vortex et ses couleurs jamais modifiés par un thème"]
    for k, t in enumerate(contraintes):
        texte(d, (lx + 14, y + 44 + k * 22), "• " + t, "p")
    im.save(os.path.join(OUT, "01_base_medievale_vue_dessus.png"))


GATE = D.GATE_HALF


# =========================================================================================================
# 02 — Élévations
# =========================================================================================================
def tour(d, cx, base, w, h, pierre, toit, accent, S, orn=None):
    """Tour ronde vue de face (cx, base en pixels) ; w, h en studs."""
    x0, x1 = cx - w / 2 * S, cx + w / 2 * S
    top = base - h * S
    d.rectangle([x0, top, x1, base], fill=pierre, outline=sombre(pierre, 0.6), width=2)
    for k in range(1, int(h / 3)):
        yy = base - k * 3 * S
        d.line([(x0, yy), (x1, yy)], fill=sombre(pierre, 0.85), width=1)
    for k in range(3):  # créneaux
        cw = w * S / 5
        d.rectangle([x0 + (2 * k) * cw, top - 1.6 * S, x0 + (2 * k + 1) * cw, top], fill=pierre,
                    outline=sombre(pierre, 0.6))
    d.polygon([(x0 - 0.6 * S, top - 1.6 * S), (x1 + 0.6 * S, top - 1.6 * S), (cx, top - 1.6 * S - w * 1.1 * S)],
              fill=toit, outline=sombre(toit, 0.6))
    d.rectangle([cx - 0.6 * S, top + 3 * S, cx + 0.6 * S, top + 5.5 * S], fill=accent)
    return top - 1.6 * S - w * 1.1 * S


def elevations():
    W, H = 2000, 1180
    im = parchemin(W, H)
    d = ImageDraw.Draw(im)
    cadre_titre(d, W, "Aire des Dragonniers — élévation depuis la place et coupe latérale",
                "PROPOSITION PROVISOIRE · hauteurs réelles : perchoirs y 2 / 5 / 8, entonnoir y 14, vortex y 78 "
                "(inchangé) · thème « Bourg des Dragonniers »")
    th = D.THEMES[0]
    # ---- élévation avant (X horizontal)
    S = 6.6
    ox, base = 70, 1060
    texte(d, (ox, 118), "Élévation avant (vue depuis la place, -Z vers le spectateur)", "h")

    def PX(x):
        return ox + (x + 72) * S

    def PY(y):
        return base - y * S

    d.rectangle([PX(-72), PY(0), PX(72), PY(0) + 14], fill=(110, 150, 84))
    # vortex (rappel, inchangé)
    for k in range(10):
        y = 20 + k * 6.2
        r = 2 + k * 1.3
        d.arc([PX(-r), PY(y) - 8, PX(r), PY(y) + 8], 0, 360, fill=mix((150, 70, 255), (255, 255, 255), k / 14), width=3)
    texte(d, (PX(14), PY(78)), "Vortex (0, 78, 26) : stade de Rebirth, inchangé", "pb", (110, 40, 160))
    # statue arrière
    d.polygon([(PX(-6), PY(4)), (PX(6), PY(4)), (PX(4), PY(26)), (PX(0), PY(32)), (PX(-4), PY(26))],
              fill=(170, 160, 182), outline=(90, 80, 100))
    d.polygon([(PX(-4), PY(24)), (PX(-14), PY(32)), (PX(-6), PY(20))], fill=(160, 150, 172), outline=(90, 80, 100))
    d.polygon([(PX(4), PY(24)), (PX(14), PY(32)), (PX(6), PY(20))], fill=(160, 150, 172), outline=(90, 80, 100))
    d.rectangle([PX(-8), PY(4), PX(8), PY(0)], fill=(140, 130, 150))
    # mur arrière + tours d'angle arrière
    d.rectangle([PX(-55), PY(7), PX(55), PY(0)], fill=sombre(th["pierre"], 0.85), outline=sombre(th["pierre"], 0.5))
    for x in (-50, 50):
        tour(d, PX(x), PY(0), 12, 24, sombre(th["pierre"], 0.9), th["toit"], th["accent"], S)
    # gradins + perchoirs (rangée 3 au fond -> rangée 1 devant)
    for row in (2, 1, 0):
        h = 2 + row * 3 - 1.2
        d.rectangle([PX(-44), PY(h), PX(44), PY(0)], fill=mix((196, 182, 160), (150, 136, 120), row / 3),
                    outline=(110, 96, 84))
        for col in range(7):
            i = row * 7 + col + 1
            x, y, _ = D.slot_local(i)
            d.rectangle([PX(x - 3.5), PY(y), PX(x + 3.5), PY(y - 1.2)], fill=(112, 104, 128), outline=(60, 50, 70))
            for g in (-2.6, 2.6):
                d.polygon([(PX(x + g), PY(y)), (PX(x + g * 1.25), PY(y + 2.6)), (PX(x + g * 0.55), PY(y))],
                          fill=(84, 76, 96))
            texte(d, (PX(x), PY(y) - 30), str(i), "num", (60, 40, 30), "mm")
    # calice runique
    cy = 14
    d.polygon([(PX(-11), PY(cy + 4)), (PX(11), PY(cy + 4)), (PX(3), PY(cy - 4)), (PX(-3), PY(cy - 4))],
              fill=(236, 200, 110), outline=(150, 110, 30))
    d.rectangle([PX(-1.6), PY(cy - 4), PX(1.6), PY(3)], fill=(196, 160, 80), outline=(140, 100, 30))
    for k, (rr, yy) in enumerate(((13, cy + 7), (10, cy + 10), (7, cy + 13))):
        d.arc([PX(-rr), PY(yy) - 9, PX(rr), PY(yy) + 9], 0, 360, fill=(140, 100, 230), width=3)
    texte(d, (PX(-15), PY(cy + 1)), "Calice runique (0, 14, 18)", "pb", (120, 60, 20), "rm")
    # bassin des orbes + aqueduc
    d.rectangle([PX(-7), PY(3), PX(7), PY(0)], fill=(124, 112, 100), outline=(80, 70, 60))
    d.ellipse([PX(-2), PY(5), PX(2), PY(3)], fill=(150, 210, 255))
    # halle des couvées (gauche) et autels (droite)
    d.polygon([(PX(-55), PY(12)), (PX(-34), PY(12)), (PX(-31), PY(9)), (PX(-55), PY(9))], fill=th["toit"],
              outline=sombre(th["toit"], 0.6))
    for x in (-50, -38):
        d.rectangle([PX(x - 0.6), PY(9), PX(x + 0.6), PY(0)], fill=th["bois"])
    d.ellipse([PX(-46), PY(3.5), PX(-38), PY(0)], fill=(255, 150, 60), outline=(110, 60, 20))
    for x in (38, 42, 46):
        d.polygon([(PX(x - 1), PY(0)), (PX(x + 1), PY(0)), (PX(x + 0.6), PY(6)), (PX(x - 0.6), PY(6.6))],
                  fill=(112, 108, 126), outline=(60, 56, 70))
    # remparts avant et porte : dessinés en transparence (45 %) pour laisser voir les gradins
    calque = Image.new("RGBA", im.size, (0, 0, 0, 0))
    dd = d
    d = ImageDraw.Draw(calque)
    for xa, xb in ((-55, -GATE - 4), (GATE + 4, 55)):
        d.rectangle([PX(xa), PY(6), PX(xb), PY(0)], fill=th["pierre"], outline=sombre(th["pierre"], 0.55), width=2)
        for x in range(int(xa), int(xb) - 1, 4):
            d.rectangle([PX(x), PY(7.4), PX(x + 2), PY(6)], fill=th["pierre"], outline=sombre(th["pierre"], 0.55))
    for x in (-55, 55):
        tour(d, PX(x * 0.91), PY(0), 12, 24, th["pierre"], th["toit"], th["accent"], S)
    for x in (-GATE - 4.5, GATE + 4.5):
        tour(d, PX(x), PY(0), 10, 26, th["pierre"], th["toit"], th["accent"], S)
        d.rectangle([PX(x - 1.2), PY(22), PX(x + 1.2), PY(14)], fill=D.BASE_IDENTITE[0], outline=OR)
    # arche de la porte (sans collision au-dessus de 18)
    d.arc([PX(-GATE), PY(30), PX(GATE), PY(14)], 180, 360, fill=th["pierre"], width=int(2.4 * S))
    d.arc([PX(-GATE), PY(30), PX(GATE), PY(14)], 180, 360, fill=sombre(th["pierre"], 0.6), width=2)
    d.polygon([(PX(-5), PY(24.5)), (PX(5), PY(24.5)), (PX(4), PY(20)), (PX(-4), PY(20))], fill=(230, 190, 90),
              outline=(140, 100, 30))
    texte(d, (PX(0), PY(22.3)), "BASE 1", "pb", (70, 40, 20), "mm")
    alpha = calque.getchannel("A").point(lambda v: int(v * 0.45))
    calque.putalpha(alpha)
    im.paste(calque, (0, 0), calque)
    d = dd
    texte(d, (PX(0), PY(31.5)), "porte, tours et remparts avant en transparence", "pp", (90, 60, 40), "mm")
    # comptoir de vente
    d.rectangle([PX(-8), PY(4), PX(8), PY(0)], fill=(140, 96, 60), outline=(80, 50, 30))
    for k in range(8):
        d.polygon([(PX(-8 + 2 * k), PY(9)), (PX(-6 + 2 * k), PY(9)), (PX(-6 + 2 * k), PY(7)), (PX(-8 + 2 * k), PY(7.6))],
                  fill=(190, 50, 40) if k % 2 == 0 else (245, 240, 230))
    # dragons de garde
    for x in (-GATE - 4.5, GATE + 4.5):
        pass
    # cotes
    for y, lab in ((18, "hauteur libre 18"), (8, "rangée 3 : y 8"), (5, "rangée 2 : y 5"), (2, "rangée 1 : y 2")):
        tirets(d, (PX(-72), PY(y)), (PX(-56), PY(y)), (160, 30, 30), 2)
        texte(d, (PX(-72), PY(y) - 18), lab, "pp", (160, 30, 30))
    d.line([(PX(-GATE), PY(-1.5)), (PX(GATE), PY(-1.5))], fill=(160, 30, 30), width=2)
    texte(d, (PX(0), PY(-1.5) + 4), "ouverture ±22", "pb", (160, 30, 30), "ma")
    # ---- coupe latérale (Z horizontal)
    S2 = 4.6
    ox2, base2 = 1090, 760
    texte(d, (ox2, 118), "Coupe latérale (axe Z ; place à gauche, arrière à droite)", "h")

    def QX(z):
        return ox2 + (z + 74) * S2

    def QY(y):
        return base2 - y * S2

    d.rectangle([QX(-74), QY(0), QX(84), QY(0) + 10], fill=(110, 150, 84))
    for y in range(0, 91, 10):
        d.line([(QX(-74), QY(y)), (QX(-72), QY(y))], fill=ENCRE)
        texte(d, (QX(-74) - 4, QY(y)), str(y), "pp", ENCRE, "rm")
    # éléments
    d.rectangle([QX(-55), QY(26), QX(-51), QY(0)], fill=th["pierre"], outline=sombre(th["pierre"], 0.55))
    texte(d, (QX(-53), QY(30)), "porte", "pp", ENCRE, "mm")
    d.rectangle([QX(-48), QY(4), QX(-40), QY(0)], fill=(140, 96, 60))
    texte(d, (QX(-44), QY(10)), "vente", "pp", ENCRE, "mm")
    d.ellipse([QX(-37), QY(4), QX(-35), QY(0)], fill=(255, 255, 255), outline=ENCRE)
    d.rectangle([QX(-17), QY(3), QX(-3), QY(0)], fill=(124, 112, 100))
    texte(d, (QX(-10), QY(7)), "bassin", "pp", ENCRE, "mm")
    d.polygon([(QX(-4), QY(2)), (QX(8), QY(4)), (QX(8), QY(5.5)), (QX(-4), QY(3.5))], fill=(140, 200, 255),
              outline=(80, 70, 60))
    texte(d, (QX(4), QY(9)), "aqueduc", "pp", ENCRE, "mm")
    d.polygon([(QX(7), QY(18)), (QX(29), QY(18)), (QX(21), QY(10)), (QX(15), QY(10))], fill=(236, 200, 110),
              outline=(150, 110, 30))
    d.rectangle([QX(16.4), QY(10), QX(19.6), QY(3)], fill=(196, 160, 80))
    texte(d, (QX(18), QY(22)), "calice", "pp", ENCRE, "mm")
    for k in range(12):
        y = 22 + k * 5
        r = 1.5 + k * 1.1
        d.ellipse([QX(26 - r), QY(y) - 3, QX(26 + r), QY(y) + 3], outline=mix((150, 70, 255), (255, 255, 255), k / 16),
                  width=2)
    texte(d, (QX(40), QY(78)), "vortex (inchangé)", "pb", (110, 40, 160))
    for row in range(3):
        y = 2 + row * 3
        z = 30 + row * 12
        d.rectangle([QX(z - 6), QY(y - 1.2), QX(z + 6), QY(0)], fill=mix((196, 182, 160), (150, 136, 120), row / 3),
                    outline=(110, 96, 84))
        d.rectangle([QX(z - 3.5), QY(y), QX(z + 3.5), QY(y - 1.2)], fill=(112, 104, 128))
        # silhouette de dragon posé
        d.polygon([(QX(z - 3), QY(y)), (QX(z + 3), QY(y)), (QX(z + 2), QY(y + 4)), (QX(z - 1), QY(y + 5)),
                   (QX(z - 3.5), QY(y + 7))], fill=(120, 70, 60))
        texte(d, (QX(z), QY(y + 10)), f"rangée {row + 1}", "pp", ENCRE, "mm")
    d.rectangle([QX(60), QY(7), QX(64), QY(0)], fill=th["pierre"], outline=sombre(th["pierre"], 0.55))
    d.rectangle([QX(64), QY(4), QX(76), QY(0)], fill=(140, 130, 150))
    d.polygon([(QX(65), QY(4)), (QX(75), QY(4)), (QX(73), QY(26)), (QX(70), QY(32)), (QX(67), QY(26))],
              fill=(170, 160, 182), outline=(90, 80, 100))
    texte(d, (QX(70), QY(36)), "statue S1", "pp", ENCRE, "mm")
    tirets(d, (QX(54), QY(0)), (QX(54), QY(44)), (160, 30, 30), 2)
    texte(d, (QX(54), QY(46)), "ancienne clôture z 54", "pp", (160, 30, 30), "mm")
    for z in (-60, -40, -20, 0, 20, 40, 60, 80):
        texte(d, (QX(z), QY(0) + 14), str(z), "pp", ENCRE, "ma")
    # encadré explicatif
    bx, by = 1090, 820
    d.rectangle([bx, by, W - 40, by + 320], fill=(250, 242, 222), outline=OR, width=3)
    texte(d, (bx + 16, by + 12), "Principes de lecture et de collision", "hs", (120, 40, 30))
    notes = ["Gradins : chaque rangée de perchoirs est posée sur une terrasse en arc ; le sommet du perchoir reste",
             "exactement à y = 2 / 5 / 8 (hauteur de dépose actuelle des dragons, mesurée dans WorldBuilder).",
             "Collisions : remparts, tours, gradins (boîtes simples) ; ornements, toits, bannières, arche au-dessus",
             "de 18 studs : CanCollide = false. Aucune collision dans l'ouverture ±22 ni sur le chemin des lézards.",
             "Silhouette : tours et statue en couronne autour du vortex, qui reste le point focal de chaque base.",
             "Hauteurs : remparts 6-7 (la caméra passe au-dessus), tours 24-26, statue arrière 32.",
             "Éclairage : 8 braseros (PointLight) au plus par base ; le reste en matériaux lumineux.",
             "Le vortex, sa taille et ses couleurs restent pilotés par VortexStages (Rebirth) : aucun thème n'y touche."]
    for k, t in enumerate(notes):
        texte(d, (bx + 18, by + 48 + k * 32), t, "p")
    im.save(os.path.join(OUT, "02_base_medievale_elevations.png"))


# =========================================================================================================
# 03 — Planche des 9 thèmes
# =========================================================================================================
def vignette(th, w, h, ident):
    im = Image.new("RGB", (w, h), th["ciel"])
    d = ImageDraw.Draw(im)
    for k in range(h):  # ciel dégradé
        d.line([(0, k), (w, k)], fill=mix(clair(th["ciel"], 0.25), sombre(th["ciel"], 0.8), k / h))
    sol = 0.80 * h
    S = w / 150.0

    def PX(x):
        return w / 2 + x * S

    def PY(y):
        return sol - y * S

    o = th["orn"]
    # sol
    solc = {"glace": (230, 244, 252), "feu": (60, 40, 38), "cosmos": (36, 34, 70), "primordial": (90, 76, 64),
            "ciel": (250, 250, 255), "divin": (240, 228, 200), "foret": (90, 140, 70), "cristal": (220, 210, 236)}.get(
        o, (110, 160, 84))
    d.rectangle([0, sol, w, h], fill=solc)
    if o == "ciel":
        for k in range(9):
            cx = (k * 37) % w
            d.ellipse([cx - 40, sol - 10, cx + 40, sol + 22], fill=(255, 255, 255))
    if o == "cosmos":
        for k in range(60):
            x, y = (k * 97) % w, (k * 53) % int(sol)
            d.point((x, y), fill=(255, 255, 255))
            if k % 7 == 0:
                d.ellipse([x - 1.5, y - 1.5, x + 1.5, y + 1.5], fill=(200, 220, 255))
        d.ellipse([w - 90, 20, w - 30, 80], fill=(140, 90, 200), outline=(200, 160, 255))
        d.arc([w - 110, 40, w - 10, 62], 160, 380, fill=(240, 200, 255), width=2)
    if o == "primordial":
        d.ellipse([20, 18, 80, 78], fill=(255, 210, 150))
    # vortex (identique pour tous : rappel)
    for k in range(7):
        y, r = 18 + k * 7, 2 + k * 1.4
        d.arc([PX(-r), PY(y) - 4, PX(r), PY(y) + 4], 0, 360, fill=mix((150, 70, 255), (255, 255, 255), k / 9), width=2)
    # statue arrière
    st = th["pierre"] if o not in ("divin", "primordial") else ((240, 220, 150) if o == "divin" else (230, 211, 163))
    d.polygon([(PX(-5), PY(4)), (PX(5), PY(4)), (PX(3), PY(24)), (PX(0), PY(30)), (PX(-3), PY(24))], fill=st,
              outline=sombre(st, 0.6))
    for sgn in (-1, 1):
        d.polygon([(PX(3 * sgn), PY(22)), (PX(13 * sgn), PY(30)), (PX(5 * sgn), PY(18))], fill=st, outline=sombre(st, 0.6))
    # gradins et perchoirs
    for row in (2, 1, 0):
        hh = 1 + row * 3
        d.rectangle([PX(-44), PY(hh), PX(44), PY(0)], fill=mix(th["pierre"], sombre(th["pierre"], 0.75), row / 3),
                    outline=sombre(th["pierre"], 0.55))
        for col in range(7):
            x = (col - 3) * 12.5
            d.rectangle([PX(x - 3.2), PY(hh + 1.2), PX(x + 3.2), PY(hh)], fill=sombre(th["pierre"], 0.7))
    # calice
    d.polygon([(PX(-10), PY(17)), (PX(10), PY(17)), (PX(3), PY(10)), (PX(-3), PY(10))], fill=th["accent"],
              outline=sombre(th["accent"], 0.55))
    d.rectangle([PX(-1.4), PY(10), PX(1.4), PY(2)], fill=sombre(th["accent"], 0.8))
    # remparts, tours, porte
    for xa, xb in ((-55, -26), (26, 55)):
        d.rectangle([PX(xa), PY(6), PX(xb), PY(0)], fill=th["pierre"], outline=sombre(th["pierre"], 0.55))
        for x in range(int(xa), int(xb) - 1, 4):
            d.rectangle([PX(x), PY(7.4), PX(x + 2), PY(6)], fill=th["pierre"])
    tops = []
    for x, tw, tht in ((-52, 11, 22), (52, 11, 22), (-26.5, 9, 26), (26.5, 9, 26)):
        tops.append((x, tour(d, PX(x), PY(0), tw, tht, th["pierre"], th["toit"], th["accent"], S), tw, tht))
        if abs(x) < 30:
            d.rectangle([PX(x - 1.1), PY(21), PX(x + 1.1), PY(14)], fill=ident, outline=OR)
    d.arc([PX(-22), PY(30), PX(22), PY(14)], 180, 360, fill=th["pierre"], width=max(3, int(2.2 * S)))
    # ornements propres au thème
    if o == "bannieres":
        for x in (-40, -12, 12, 40):
            d.line([(PX(x), PY(6)), (PX(x), PY(13))], fill=th["bois"], width=2)
            d.polygon([(PX(x), PY(13)), (PX(x + 4), PY(12)), (PX(x), PY(10))], fill=(110, 47, 127))
    elif o == "foret":
        for x, top, tw, tht in tops:
            for k in range(4):
                yy = tht * (0.2 + 0.2 * k)
                d.arc([PX(x - tw / 2 - 1), PY(yy + 3), PX(x + tw / 2 + 1), PY(yy - 3)], 20, 200, fill=(96, 70, 40),
                      width=3)
            d.ellipse([PX(x) - 16, top - 8, PX(x) + 16, top + 16], fill=(70, 160, 80), outline=(40, 110, 50))
        for x in (-46, -18, 18, 46):
            d.ellipse([PX(x - 2), PY(3), PX(x + 2), PY(0)], fill=(255, 120, 160))
            d.rectangle([PX(x - 0.4), PY(1.5), PX(x + 0.4), PY(0)], fill=(240, 240, 220))
        for k in range(14):
            d.ellipse([(k * 61) % w, (k * 37) % int(sol), (k * 61) % w + 4, (k * 37) % int(sol) + 4],
                      fill=th["lum"])
    elif o == "glace":
        for x, top, tw, tht in tops:
            for k in (-1, 0, 1):
                d.polygon([(PX(x + k * 3), PY(tht + 1)), (PX(x + k * 3 + 1.4), PY(tht + 1)),
                           (PX(x + k * 3 + 0.7), PY(tht - 4))], fill=(230, 250, 255))
        for x in range(-54, 55, 7):
            d.polygon([(PX(x), PY(7.4)), (PX(x + 2.5), PY(7.4)), (PX(x + 1.2), PY(4.5))], fill=(240, 252, 255))
        for x in (-62, 62, -36, 36):
            d.polygon([(PX(x - 2), PY(0)), (PX(x + 2), PY(0)), (PX(x), PY(14))], fill=(170, 230, 255),
                      outline=(120, 190, 230))
    elif o == "feu":
        for x, top, tw, tht in tops:
            for sgn in (-1, 1):
                d.polygon([(PX(x + sgn * tw / 2), PY(tht - 2)), (PX(x + sgn * (tw / 2 + 4)), PY(tht + 4)),
                           (PX(x + sgn * tw / 2), PY(tht - 5))], fill=(230, 220, 200))
        for x in (-40, -12, 12, 40):
            d.line([(PX(x), PY(5.8)), (PX(x + 1.5), PY(0))], fill=th["accent"], width=3)
        for x in (-34, 34):
            d.polygon([(PX(x - 2), PY(8)), (PX(x + 2), PY(8)), (PX(x), PY(13))], fill=(255, 180, 60))
        d.rectangle([0, sol, w, sol + 4], fill=(255, 106, 31))
    elif o == "cristal":
        for x, top, tw, tht in tops:
            for k in (-2, 0, 2):
                d.polygon([(PX(x + k * 1.6 - 1), PY(tht + 2)), (PX(x + k * 1.6 + 1), PY(tht + 2)),
                           (PX(x + k * 1.6), PY(tht + 10 - abs(k) * 2))], fill=(220, 190, 255), outline=(160, 120, 230))
        for x in (-62, 62):
            for k in range(3):
                d.polygon([(PX(x + k * 2 - 3), PY(0)), (PX(x + k * 2 - 1), PY(0)), (PX(x + k * 2 - 2), PY(8 + k * 3))],
                          fill=(230, 180, 255), outline=(170, 110, 230))
    elif o == "ciel":
        for x, top, tw, tht in tops:
            for sgn in (-1, 1):
                d.polygon([(PX(x + sgn * tw / 2), PY(tht - 3)), (PX(x + sgn * (tw / 2 + 7)), PY(tht + 2)),
                           (PX(x + sgn * (tw / 2 + 5)), PY(tht - 1)), (PX(x + sgn * (tw / 2 + 6)), PY(tht - 4)),
                           (PX(x + sgn * tw / 2), PY(tht - 6))], fill=(255, 214, 107), outline=(190, 150, 50))
    elif o == "divin":
        for x, top, tw, tht in tops:
            d.ellipse([PX(x) - 14, top - 14, PX(x) + 14, top - 4], outline=(255, 236, 150), width=3)
        for k in range(9):
            a = math.pi * (0.15 + 0.7 * k / 8)
            d.line([(PX(0), PY(36)), (PX(0) + math.cos(a) * w, PY(36) - math.sin(a) * h * 0.3)],
                   fill=mix(th["ciel"], (255, 255, 230), 0.5), width=2)
        for x in (-40, -14, 14, 40):
            d.rectangle([PX(x - 1), PY(10), PX(x + 1), PY(0)], fill=(250, 244, 230), outline=(200, 180, 140))
    elif o == "cosmos":
        for x, top, tw, tht in tops:
            d.arc([PX(x) - 22, top - 2, PX(x) + 22, top + 12], 160, 380, fill=th["accent"], width=2)
            d.ellipse([PX(x) - 3, top - 8, PX(x) + 3, top - 2], fill=(255, 122, 217))
        for x in range(-50, 51, 10):
            d.point((PX(x), PY(3)), fill=th["accent"])
            d.ellipse([PX(x) - 1.5, PY(3) - 1.5, PX(x) + 1.5, PY(3) + 1.5], fill=th["accent"])
    elif o == "primordial":
        for sgn in (-1, 1):
            for k in range(5):
                d.arc([PX(sgn * 64) - 30 + k * 6 * sgn, PY(26 - k * 3), PX(sgn * 64) + 30 + k * 6 * sgn, PY(4 - k * 3)],
                      200 if sgn < 0 else 250, 290 if sgn < 0 else 340, fill=(236, 220, 180), width=4)
        for x in (-40, 40):
            d.polygon([(PX(x - 2), PY(16)), (PX(x + 2), PY(16)), (PX(x + 1.5), PY(26)), (PX(x - 1.5), PY(25))],
                      fill=(80, 70, 66), outline=th["accent"])
        for x in (-20, 0, 20):
            d.ellipse([PX(x) - 3, PY(2) - 3, PX(x) + 3, PY(2) + 3], fill=th["accent"])
    # lumière (halo léger)
    halo = Image.new("RGB", (w, h), (0, 0, 0))
    hd = ImageDraw.Draw(halo)
    for x, top, tw, tht in tops:
        hd.ellipse([PX(x) - 18, PY(tht * 0.6) - 18, PX(x) + 18, PY(tht * 0.6) + 18], fill=sombre(th["lum"], 0.35))
    halo = halo.filter(ImageFilter.GaussianBlur(10))
    im = Image.blend(im, Image.eval(Image.merge("RGB", [Image.eval(c, lambda v: v) for c in im.split()]), lambda v: v),
                     0)
    im = Image.fromarray(None) if False else im
    from PIL import ImageChops
    im = ImageChops.add(im, halo)
    return im


def planche_themes():
    TW, TH = 600, 360
    W, H = 3 * TW + 4 * 30, 120 + 3 * (TH + 190) + 70
    im = parchemin(W, H)
    d = ImageDraw.Draw(im)
    cadre_titre(d, W, "Apparences de base — 9 thèmes sur la même structure modulaire",
                "PROPOSITION PROVISOIRE · seuls matériaux, toits, ornements, couleurs, lumière et particules changent · "
                "positions, collisions et vortex identiques · aucun avantage de jeu · aucun prix fixé")
    for k, th in enumerate(D.THEMES):
        c, r = k % 3, k // 3
        x0, y0 = 30 + c * (TW + 30), 120 + r * (TH + 190)
        v = vignette(th, TW, TH, D.BASE_IDENTITE[k % 4])
        im.paste(v, (x0, y0))
        d.rectangle([x0 - 3, y0 - 3, x0 + TW + 3, y0 + TH + 3], outline=OR, width=4)
        d.rectangle([x0, y0 + TH + 6, x0 + TW, y0 + TH + 182], fill=(250, 242, 222), outline=(200, 170, 110))
        texte(d, (x0 + 14, y0 + TH + 12), f"{k + 1}. {th['nom']}", "h", (110, 40, 30))
        texte(d, (x0 + TW - 14, y0 + TH + 18), th["sous"], "pb", (120, 100, 80), "ra")
        # échantillons de couleurs
        for j, key in enumerate(("pierre", "toit", "bois", "accent", "lum")):
            d.rectangle([x0 + 14 + j * 34, y0 + TH + 48, x0 + 42 + j * 34, y0 + TH + 72], fill=th[key],
                        outline=ENCRE)
        texte(d, (x0 + 190, y0 + TH + 52), "pierre · toit · bois/métal · accent · lumière", "pp", (110, 90, 70))
        mots, cur, ly = th["materiaux"].split(), "", y0 + TH + 82
        for m in mots:
            if d.textlength(cur + " " + m, font=F["p"]) > TW - 30:
                texte(d, (x0 + 14, ly), cur, "p")
                ly += 19
                cur = m
            else:
                cur = (cur + " " + m).strip()
        texte(d, (x0 + 14, ly), cur, "p")
        texte(d, (x0 + 14, y0 + TH + 150), "Gratuit : " + th["obtention"], "pb", (30, 110, 60))
    texte(d, (30, H - 52), "Le vortex est dessiné identique sur les 9 vignettes : il dépend uniquement du stade de "
          "Rebirth (VortexStages), jamais du thème. Bannières des tours = couleur d'identité de la base (1 violet, 2 cyan,"
          " 3 or, 4 vert), conservée dans tous les thèmes.", "p", (110, 40, 30))
    im.save(os.path.join(OUT, "03_planche_9_themes.png"))


# =========================================================================================================
# 04 — Carte des passages secrets
# =========================================================================================================
def carte_secrets():
    s = 1.45
    TW, TH = int(260 * s), int(340 * s)
    marge = 26
    W = 30 + 6 * (TW + marge) + 10
    H = 120 + 2 * (TH + 80) + 560
    im = parchemin(W, H)
    d = ImageDraw.Draw(im)
    cadre_titre(d, W, "Passages secrets, ruines et chemins secondaires — les 12 biomes en enfilade",
                "PROPOSITION PROVISOIRE · positions relevées dans Layout.luau et biomes9.py · couloir de poursuite |x| < 36"
                " intouché · aucun secret ne rapproche du village · scellés pour qui porte un œuf")
    sec = {x["b"]: x for x in D.SECRETS}
    for i in range(1, 13):
        r, c = (i - 1) // 6, (i - 1) % 6
        x0, y0 = 30 + c * (TW + marge), 150 + r * (TH + 80)
        nom, sol, fal, vg = D.BIOMES[i - 1]

        def P(x, zl):  # zl = +130 (côté village) à gauche ; +x (droite du joueur) en bas
            return (x0 + (130 - zl) * s, y0 + (x + 170) * s)

        d.rectangle([x0, y0, x0 + TW, y0 + TH], fill=sombre(fal, 0.9))
        a, b = P(-100, 130), P(100, -130)
        d.rectangle([a[0], a[1], b[0], b[1]], fill=sol)
        for k in range(0, TW, 9):  # hachures des falaises
            d.line([(x0 + k, y0), (x0 + k - 20, y0 + 30)], fill=sombre(fal, 0.75), width=1)
            d.line([(x0 + k, y0 + TH), (x0 + k + 20, y0 + TH - 30)], fill=sombre(fal, 0.75), width=1)
        a, b = P(-36, 130), P(36, -130)
        d.rectangle([a[0], a[1], b[0], b[1]], fill=mix(sol, (236, 220, 180), 0.55))
        for xx in (-100, 100):
            d.line([P(xx, 130), P(xx, -130)], fill=(60, 40, 30), width=3)
        # fondus entre biomes
        for zz in (100, -100):
            tirets(d, P(-100, zz), P(100, zz), sombre(sol, 0.6), 1, 4, 5)
        # nids et clairières
        for nx, nz in D.nests(i):
            cercle_tirets(d, P(nx, nz), D.NEST_CLEARING * s, (120, 80, 40), 1)
            cx, cy = P(nx, nz)
            d.ellipse([cx - 6, cy - 6, cx + 6, cy + 6], fill=(255, 236, 200), outline=(120, 80, 40), width=2)
        # emblème, repaire, cascades
        ex, ez = D.emblem(i)
        if i != 12:
            cercle_tirets(d, P(ex, ez), D.EMB_R * s, (90, 60, 140), 2)
            texte(d, P(ex, ez), "emblème", "pp", (90, 60, 140), "mm")
        lx, lz = D.lair(i)
        cx, cy = P(lx, lz)
        d.pieslice([cx - 16, cy - 16, cx + 16, cy + 16], 0 if lx > 0 else 180, 180 if lx > 0 else 360,
                   fill=(50, 30, 30))
        texte(d, (cx, cy + (24 if lx > 0 else -24)), "repaire", "pp", (60, 20, 20), "mm")
        for fx, fz, fw in D.falls(i):
            a, b = P(fx - 4, fz + fw / 2), P(fx + 4, fz - fw / 2)
            d.rectangle([a[0], min(a[1], b[1]), b[0], max(a[1], b[1])], fill=(110, 180, 255))
        # secret
        sc = sec[i]
        pts = [P(x, z) for x, z in sc["parcours"]]
        for p, q in zip(pts, pts[1:]):
            tirets(d, p, q, (200, 30, 120), 3, 7, 4)
        cercle_tirets(d, P(sc["x"], sc["zl"]), sc["r"] * s, (200, 30, 120), 2)
        etoile(d, P(sc["x"], sc["zl"]), 14, (255, 214, 60), (120, 60, 0))
        ex_, ey_ = P(*sc["entree"])
        d.rectangle([ex_ - 7, ey_ - 4, ex_ + 7, ey_ + 4], fill=(200, 30, 120))
        # en-tête
        d.rectangle([x0, y0 - 40, x0 + TW, y0 - 4], fill=NUIT)
        texte(d, (x0 + 10, y0 - 36), f"{i}. {nom}", "tb", (255, 228, 160))
        texte(d, (x0 + TW - 8, y0 - 33), f"gardien {vg:g}".replace(".", ","), "pp", (200, 190, 220), "ra")
        texte(d, (x0 + 6, y0 + TH + 6), sc["nom"], "pb", (150, 20, 90))
        texte(d, (x0 + 6, y0 + TH + 26), sc["type"], "pp", (90, 60, 50))
        texte(d, (x0 + 6, y0 + 4), "← village", "pp", (60, 40, 30))
        texte(d, (x0 + TW - 6, y0 + 4), "profondeur →", "pp", (60, 40, 30), "ra")
        if c < 5:
            ax = x0 + TW + 3
            d.polygon([(ax, y0 + TH / 2 - 9), (ax + marge - 6, y0 + TH / 2), (ax, y0 + TH / 2 + 9)], fill=OR)
    # ---- village et Grotte du Dragon oublié
    vy = 150 + 2 * (TH + 80) + 40
    sv = 0.78
    vx0 = 30

    def V(x, z):  # vue de dessus du village : -Z (zone sauvage) en bas, +X à droite
        return (vx0 + (x + 380) * sv, vy + (290 - z) * sv)

    a, b = V(-380, 290), V(320, -230)
    d.rectangle([a[0], a[1], b[0], b[1]], fill=(140, 170, 110))
    a, b = V(-280, 260), V(280, -200)
    d.rectangle([a[0], a[1], b[0], b[1]], fill=(170, 196, 126), outline=(60, 40, 30), width=3)
    texte(d, (V(-380, 290)[0] + 6, V(-380, 290)[1] - 22), "Village (560 × 460), murs invisibles à |x| = 280 · vue de dessus", "pb", (40, 50, 30))
    cx, cy = V(0, 0)
    d.ellipse([cx - 46 * sv, cy - 46 * sv, cx + 46 * sv, cy + 46 * sv], fill=(186, 167, 180), outline=(120, 100, 110))
    texte(d, (cx, cy), "place", "pp", ENCRE, "mm")
    for k, (bx, bz) in enumerate(D.BASES_WORLD):  # rotation réelle de Layout.baseCF (lookAt vers (0, 0, z × 0,2))
        fx, fz = -bx, bz * 0.2 - bz
        nn = math.hypot(fx, fz)
        fx, fz = fx / nn, fz / nn
        rx, rz = -fz, fx
        coinsb = [V(bx + lx * rx - lz * fx, bz + lx * rz - lz * fz) for lx, lz in ((-55, -55), (55, -55), (55, 55), (-55, 55))]
        d.polygon(coinsb, fill=(196, 182, 160), outline=D.BASE_IDENTITE[k], width=3)
        texte(d, V(bx, bz), f"Base {k + 1}", "pb", ENCRE, "mm")
    texte(d, V(-170, 128), "recouvrement calculé", "pp", (160, 30, 30), "mm")
    texte(d, V(170, 128), "recouvrement calculé", "pp", (160, 30, 30), "mm")
    a, b = V(-6, -46), V(6, -200)
    d.rectangle([a[0], a[1], b[0], b[1]], fill=(214, 196, 160))
    d.line([V(-280, -108), V(280, -108)], fill=(110, 180, 255), width=5)
    texte(d, V(30, -118), "ruisseau et pont", "pp", (30, 70, 140))
    d.line([V(-280, -200), V(280, -200)], fill=(120, 40, 30), width=4)
    texte(d, V(0, -214), "entrée sauvage (z -200) → biome 1", "pb", (120, 40, 30), "mm")
    for fx, fz, fw in D.VILLAGE_FALLS:
        cxf, cyf = V(fx, fz)
        d.rectangle([cxf - 6, cyf - fw * sv / 2 - 4, cxf + 6, cyf + fw * sv / 2 + 4], fill=(110, 180, 255),
                    outline=(40, 90, 160))
    G = D.GROTTE
    pts = [V(x, z) for x, z in G["tunnel"]] + [V(*G["sanctuaire"])]
    for p, q in zip(pts, pts[1:]):
        tirets(d, p, q, (200, 30, 120), 4, 8, 5)
    cxs, cys = V(*G["sanctuaire"])
    d.ellipse([cxs - 24, cys - 24, cxs + 24, cys + 24], fill=(60, 40, 70), outline=(255, 214, 60), width=3)
    etoile(d, (cxs, cys), 15, (255, 214, 60), (120, 60, 0))
    texte(d, (cxs - 10, cys + 30), "Sanctuaire du Dragon oublié", "pb", (150, 20, 90))
    cxe, cye = V(*G["entree"])
    texte(d, (cxe + 14, cye + 2), "cascade ouest : entrée", "pb", (150, 20, 90))
    for k, (nomf, (fx, fz), ou) in enumerate(G["fragments"]):
        cxf, cyf = V(fx, fz)
        d.polygon([(cxf, cyf - 10), (cxf + 8, cyf), (cxf, cyf + 10), (cxf - 8, cyf)], fill=(240, 230, 200),
                  outline=(120, 80, 30))
        texte(d, (cxf + 12, cyf - 8), f"D{k + 1}", "pb", (120, 80, 30))
    # coupe de la grotte (séquence)
    gx0, gy0 = int(V(320, 0)[0]) + 40, vy
    gw, gh = W - gx0 - 30, 420
    d.rectangle([gx0, gy0, gx0 + gw, gy0 + gh], fill=(250, 242, 222), outline=OR, width=3)
    texte(d, (gx0 + 16, gy0 + 10), "Grotte du Dragon oublié — séquence (coupe, sans échelle)", "h", (110, 40, 30))
    sy = gy0 + 200
    d.rectangle([gx0 + 20, sy - 150, gx0 + gw - 20, sy + 90], fill=(96, 84, 78))
    etapes = [("Cascade", "eau qui tombe ; en s'approchant, des runes pâles brillent derrière (indice)"),
              ("Tunnel", "les runes s'allument une à une sous les pas du joueur"),
              ("Porte scellée", "3 creux en forme de dent : la clé ancestrale (3 dents de pierre D1-D3)"),
              ("Sanctuaire", "dragon de pierre endormi, coffre, fresque ; la statue s'éveille (révélation)"),
              ("Récompense", "dragon secret exclusif « Dragon oublié » (gratuit, une fois par joueur)")]
    n = len(etapes)
    for k, (t, desc) in enumerate(etapes):
        cx = gx0 + 130 + k * (gw - 260) / (n - 1)
        if k == 0:
            for j in range(10):
                d.line([(cx - 30 + j * 6, sy - 140), (cx - 30 + j * 6, sy + 80)], fill=(120, 190, 255), width=3)
        elif k == 1:
            d.ellipse([cx - 60, sy - 60, cx + 60, sy + 70], fill=(50, 40, 44))
            for j in range(5):
                rx0 = cx - 44 + j * 20
                d.line([(rx0, sy - 12), (rx0, sy + 10)], fill=(255, 210, 120), width=2)
                d.line([(rx0, sy - 12), (rx0 + 8, sy - 4), (rx0, sy + 2), (rx0 + 8, sy + 10)], fill=(255, 210, 120), width=2)
        elif k == 2:
            d.rectangle([cx - 40, sy - 90, cx + 40, sy + 80], fill=(70, 60, 64), outline=(255, 214, 60), width=3)
            for j in (-20, 0, 20):
                d.polygon([(cx + j - 6, sy - 10), (cx + j + 6, sy - 10), (cx + j, sy + 10)], fill=(240, 230, 200))
        elif k == 3:
            d.ellipse([cx - 80, sy - 130, cx + 80, sy + 80], fill=(40, 30, 50))
            d.polygon([(cx - 40, sy + 60), (cx + 40, sy + 60), (cx + 20, sy - 10), (cx - 10, sy - 40), (cx - 30, sy)],
                      fill=(150, 140, 160))
            d.rectangle([cx + 30, sy + 40, cx + 60, sy + 60], fill=(150, 100, 40), outline=(255, 214, 60))
        else:
            etoile(d, (cx, sy - 20), 40, (255, 214, 60), (120, 60, 0), 8)
        texte(d, (cx, sy + 100), t, "tb", (110, 40, 30), "ma")
        mots, cur, ly = desc.split(), "", sy + 124
        for m in mots:
            if d.textlength(cur + " " + m, font=F["pp"]) > 230:
                texte(d, (cx, ly), cur, "pp", ENCRE, "ma")
                ly += 16
                cur = m
            else:
                cur = (cur + " " + m).strip()
        texte(d, (cx, ly), cur, "pp", ENCRE, "ma")
        if k < n - 1:
            ax = cx + (gw - 260) / (n - 1) / 2
            d.polygon([(ax - 8, sy - 160), (ax + 8, sy - 152), (ax - 8, sy - 144)], fill=OR)
    # légende
    ly = gy0 + gh + 16 if gy0 + gh + 16 < H - 40 else H - 40
    texte(d, (30, H - 34), "Légende : étoile = secret · tirets roses = parcours (entrée rose dans le mur) · cercles marron = "
          "clairières des nids (30) · cercle violet = emblème (52) · demi-disque = repaire du gardien · bleu = cascades "
          "· bande claire = couloir libre |x| < 36 · D1-D3 = dents de pierre (clé ancestrale)", "p", ENCRE)
    im.save(os.path.join(OUT, "04_carte_passages_secrets.png"))


if __name__ == "__main__":
    vue_dessus()
    elevations()
    planche_themes()
    carte_secrets()
    print("Maquettes écrites dans", os.path.normpath(OUT))
