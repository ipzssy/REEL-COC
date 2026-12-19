# V312 (2026-12-19) : VUE AÉRIENNE CALCULÉE (pas une capture du jeu) à partir de build/vue_dessus.json, exporté du vrai
# WorldBuilder par tools/vue_dessus_v312.luau. Pièces construites par le client (panneaux, autels du Roll, lézards,
# dragons) dessinées en pointillés d'après leurs positions dans le code. Usage : python tools/vue_dessus_v312.py
import json
import math
import os

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "CAPTURES", "2026-12-19_reorganisation")
D = json.load(open(os.path.join(ROOT, "build", "vue_dessus.json"), encoding="utf-8"))
E = 0.8  # Layout.Echelle
try:
    POLICE = ImageFont.truetype("arialbd.ttf", 15)
    PETITE = ImageFont.truetype("arial.ttf", 12)
    TITRE = ImageFont.truetype("arialbd.ttf", 22)
except OSError:
    POLICE = PETITE = TITRE = ImageFont.load_default()


def empreinte(x):
    px, _, pz = x["p"]
    sx, sy, sz = x["s"]
    ax, ay, az = x["ax"], x["ay"], x["az"]
    if x["f"] in ("Cylinder",) and math.hypot(*ax) < 0.3:
        r = max(sy, sz) / 2
        return ("cercle", (px, pz, r))
    if x["f"] == "Ball":
        return ("cercle", (px, pz, max(sx, sz) / 2))
    pts = []
    for a in (-1, 1):
        for b in (-1, 1):
            for c in (-1, 1):
                pts.append(
                    (
                        px + a * ax[0] * sx / 2 + b * ay[0] * sy / 2 + c * az[0] * sz / 2,
                        pz + a * ax[1] * sx / 2 + b * ay[1] * sy / 2 + c * az[1] * sz / 2,
                    )
                )
    return ("poly", enveloppe(pts))


def enveloppe(pts):
    pts = sorted(set(pts))
    if len(pts) <= 2:
        return pts

    def cross(o, a, b):
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])

    bas, haut = [], []
    for p in pts:
        while len(bas) >= 2 and cross(bas[-2], bas[-1], p) <= 0:
            bas.pop()
        bas.append(p)
    for p in reversed(pts):
        while len(haut) >= 2 and cross(haut[-2], haut[-1], p) <= 0:
            haut.pop()
        haut.append(p)
    return bas[:-1] + haut[:-1]


def rendu(pieces, centre, rot, demi, ech, titre, notes, fichier):
    """centre (x,z) monde ; rot : CFrame simplifiée (angle pour mettre l'avant de la base en bas) ; demi en studs."""
    W = int(2 * demi * ech)
    img = Image.new("RGB", (W, W + 70), (34, 40, 30))
    d = ImageDraw.Draw(img, "RGBA")
    ca, sa = math.cos(rot), math.sin(rot)

    def ecran(x, z):
        rx, rz = x - centre[0], z - centre[1]
        u = rx * ca - rz * sa
        v = rx * sa + rz * ca
        return (W / 2 + u * ech, 70 + W / 2 - v * ech)

    def haut(x):  # sommet réel : demi-hauteur projetée sur la verticale de chacun des trois axes
        def v(axe):
            return math.sqrt(max(0.0, 1 - axe[0] ** 2 - axe[1] ** 2))

        sx, sy, sz = x["s"]
        return x["p"][1] + (v(x["ax"]) * sx + v(x["ay"]) * sy + v(x["az"]) * sz) / 2

    for x in sorted(pieces, key=haut):
        if x["n"] in ("ReserveColisee",):
            continue
        r, g, b = [int(255 * c) for c in x["c"]]
        lum = max(0.55, min(1.15, 0.7 + haut(x) / 60))
        col = (min(255, int(r * lum)), min(255, int(g * lum)), min(255, int(b * lum)), int(255 * (1 - x["t"])))
        kind, geo = empreinte(x)
        if kind == "cercle":
            cx, cz, rr = geo
            sx, sy = ecran(cx, cz)
            d.ellipse([sx - rr * ech, sy - rr * ech, sx + rr * ech, sy + rr * ech], fill=col)
        else:
            d.polygon([ecran(*p) for p in geo], fill=col)
    for (x, z, w, h, texte, couleur) in notes:
        if w < 0:
            sx0, sy0 = ecran(x, z)
            rr = -w * ech
            d.ellipse([sx0 - rr, sy0 - rr, sx0 + rr, sy0 + rr], outline=couleur, width=2)
        if w > 0:
            pts = []
            for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                pts.append(ecran(x + a * w / 2, z + b * h / 2))
            d.line(pts + [pts[0]], fill=couleur, width=2)
        sx, sy = ecran(x, z)
        tw = d.textlength(texte, font=POLICE)
        d.rectangle([sx - tw / 2 - 4, sy - 10, sx + tw / 2 + 4, sy + 9], fill=(20, 16, 10, 190))
        d.text((sx - tw / 2, sy - 9), texte, font=POLICE, fill=couleur)
    d.rectangle([0, 0, W, 64], fill=(18, 14, 10))
    d.text((14, 8), titre, font=TITRE, fill=(255, 214, 120))
    d.text(
        (14, 40),
        "VUE AÉRIENNE CALCULÉE à partir du vrai WorldBuilder (hors Studio) — ce n'est pas une capture du jeu.",
        font=PETITE,
        fill=(220, 210, 190),
    )
    img.save(os.path.join(OUT, fichier))
    return img


# --- 1) gros plan d'une base (base 1), avant de la base (porte) en bas de l'image ---
b1 = [x for x in D if x["g"] == "Base1"]
sol = next(x for x in b1 if x["n"] == "Sol")
ox, _, oz = sol["p"]
avant = sol["az"]  # -LookVector : l'avant de la base (-Z local) pointe vers la place
# az = -LookVector = +Z local (vers le fond de la base) ; rotation choisie pour mettre la porte en bas de l'image
zloc = (avant[0], avant[1])
rot = math.atan2(-zloc[0], -zloc[1])
xloc = (sol["ax"][0], sol["ax"][1])


def L(x, z):  # repère local de la base (déjà réduit) -> monde
    return (ox + x * xloc[0] + z * zloc[0], oz + x * xloc[1] + z * zloc[1])


OR = (255, 214, 90)
BLEU = (140, 220, 255)
notes = []


def note(x, z, w, h, t, c=OR):
    wx, wz = L(x, z)
    notes.append((wx, wz, w, h, t, c))


# contours des éléments construits ailleurs que dans WorldBuilder (positions du code, en studs de jeu)
for i in range(5):
    note(34 * E, (10 - i * 10) * E, -3.4, 0, "", BLEU)
note(0, 9 * E, -6.7, 0, "", OR)  # piste (PisteService : RayonCourse 4,6 + 2,1)


note(0, -41 * E, 0, 0, "Porte draconique (nom gravé)")
note(0, -32 * E + 3, 0, 0, "Apparition")
# V318 : panneaux muraux (Pupitres.POSES) contre le rempart avant, largeur 13,5 (base 1 tournée : axes monde échangés) ; vortex derrière le rempart du fond
note(-18, -31.3, 0.8, 13.5, "Panneau 1 mural (client)", BLEU)
note(18, -31.3, 0.8, 13.5, "Panneau 2 mural (client)", BLEU)
note(0, 62 * E, -3, 0, "", BLEU)
note(0, 66 * E, -9, 0, "Vortex (V318, hors remparts)", BLEU)
note(0, -7.5 * E - 5.5, 0, 0, "Collecteur magique")
note(16.5 * E, -7.5 * E + 5.5, 0, 0, "Vente")
note(-16.5 * E, -7.5 * E + 5.5, 0, 0, "Cour des lézards")
note(-34 * E, 8 * E, 0, 0, "Nids d'incubation x3")
note(34 * E - 2, 12 * E, 0, 0, "Socles du Roll x5 (client)", BLEU)
note(0, 9 * E, 0, 0, "Piste")
note(0, 32 * E, 0, 0, "Habitats en arc (2 ouverts, 6 scellés)")
note(-30 * E, -31 * E, 0, 0, "Fusion")
rendu(b1, (ox, oz), rot, 62, 9, "V318 — base compacte (base 1) : panneaux muraux, vortex derrière la base", notes, "V318_base_vue_dessus.png")

# --- 2) village : 4 bases, place centrale, classements, entrée de l'arène ---
vill = [x for x in D if x["g"] in ("Village", "Base1", "Base2", "Base3", "Base4", "Colisee")]
n2 = [
    (0, -45, 0, 0, "Place : fontaine + classements", OR),
    (0, 62, 0, 0, "Entrée monumentale de l'arène", OR),
    (0, 175, 0, 0, "Colisée", OR),
]
rendu(vill, (0, 0), math.pi, 210, 2.6, "V312 — village : bases compactes, classements au centre, entrée de l'arène", n2, "V312_village_vue_dessus.png")
print("ok")
