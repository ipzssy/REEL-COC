# Corrections du propriétaire (2026-12-16) : plan du village vu de dessus, AVANT / APRÈS, calculé à partir des
# positions réelles de Layout.luau (ancienne version : SUIVI_VISUEL/2026-12-16_corrections_village/Layout_avant.luau.txt,
# nouvelle : src/ReplicatedStorage/Shared/Config/Layout.luau). PLAN CALCULÉ, pas une capture du jeu.
# Usage : python tools/plan_village.py  (Pillow seulement). Écrit plan_avant.png, plan_apres.png,
# plan_comparaison.png et distances.md dans SUIVI_VISUEL/2026-12-16_corrections_village/.
import math
import os
import sys

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "SUIVI_VISUEL", "2026-12-16_corrections_village")

WILD_Z = -200  # Layout.WildEntranceZ (inchangé)
PATH_W = 70  # Layout.PathWidth (inchangé)
BIOME_W = 200  # Layout.BiomeWidth (inchangé)
BASE = 110  # Layout.BaseSize
GATE_Z = -58  # entrée de base (repère local, utilisé par le village et le tutoriel)
SPAWN_Z = -36  # Layout.Local.Spawn
FORCE = (-34, -72)  # Layout.Local.Entrainement (station de Force, chantier « Force »)


def look_at(pos, target):
    fx, fz = target[0] - pos[0], target[1] - pos[1]
    n = math.hypot(fx, fz)
    fx, fz = fx / n, fz / n
    return {"pos": pos, "f": (fx, fz), "r": (-fz, fx)}


def to_world(b, lx, lz):
    # local -Z = avant (f), +X = droite (r) ; point = pos + r*lx - f*lz
    px, pz = b["pos"]
    return (px + b["r"][0] * lx - b["f"][0] * lz, pz + b["r"][1] * lx - b["f"][1] * lz)


def rect(b, x0, x1, z0, z1):
    return [to_world(b, x, z) for x, z in ((x0, z0), (x1, z0), (x1, z1), (x0, z1))]


# ---------------------------------------------------------------- les deux plans
def plan_avant():
    bases = [look_at((x, z), (0, z * 0.2)) for x, z in ((-170, 60), (170, 60), (-170, 180), (170, 180))]
    return {
        "titre": "AVANT (Layout du 2026-12-16, place v233)",
        "village": (-280, 280, -200, 260),
        "plaza": ((0, 0), 46),
        "bases": bases,
        "front": 0,
        "train": (80, -120),
        "boards": [((-76, -16), 0), ((-76, 16), 0), ((76, -16), 0), ((76, 16), 0)],
        "allee": (-200, 0),
        "colisee": None,
        "avenue": None,
    }


def plan_apres():
    pz = -45
    bases = [look_at((x, z), (0, z)) for x, z in ((-140, pz - 60), (140, pz - 60), (-140, pz + 60), (140, pz + 60))]
    return {
        "titre": "APRÈS (village compact)",
        "village": (-210, 210, -200, 80),
        "plaza": ((0, pz), 40),
        "bases": bases,
        "front": 33,
        "train": (62, -178),
        "boards": [((-24, pz + 40 + 26), 1), ((-24, pz + 40 + 52), 1), ((24, pz + 40 + 26), 1), ((24, pz + 40 + 52), 1)],
        "allee": (-200, pz),
        "colisee": (0, 180, 150, 197),
        "avenue": 16,
    }


# ---------------------------------------------------------------- mesures
def sat_overlap(a, b):
    """Profondeur de recouvrement de deux rectangles convexes (0 si disjoints), axe séparateur."""
    best = float("inf")
    for poly in (a, b):
        for i in range(4):
            x1, z1 = poly[i]
            x2, z2 = poly[(i + 1) % 4]
            ax, az = -(z2 - z1), x2 - x1
            n = math.hypot(ax, az)
            ax, az = ax / n, az / n
            pa = [x * ax + z * az for x, z in a]
            pb = [x * ax + z * az for x, z in b]
            o = min(max(pa), max(pb)) - max(min(pa), min(pb))
            if o <= 0:
                return 0.0
            best = min(best, o)
    return best


def gap(a, b):
    """Plus petite distance entre deux rectangles disjoints (échantillonnage des bords)."""
    def pts(p):
        out = []
        for i in range(4):
            x1, z1 = p[i]
            x2, z2 = p[(i + 1) % 4]
            for k in range(41):
                t = k / 40
                out.append((x1 + (x2 - x1) * t, z1 + (z2 - z1) * t))
        return out
    pa, pb = pts(a), pts(b)
    return min(math.hypot(x1 - x2, z1 - z2) for x1, z1 in pa for x2, z2 in pb)


def mesures(P):
    plots = [rect(b, -55, 55, -55, 55) for b in P["bases"]]
    ent = [to_world(b, 0, GATE_Z) for b in P["bases"]]
    spawn = [to_world(b, 0, SPAWN_Z) for b in P["bases"]]
    arche = (0, WILD_Z)
    pc = P["plaza"][0]
    d = lambda a, b: math.hypot(a[0] - b[0], a[1] - b[1])
    m = {}
    m["recouvrement_1_3"] = sat_overlap(plots[0], plots[2])
    m["recouvrement_2_4"] = sat_overlap(plots[1], plots[3])
    m["ecart_1_3"] = 0.0 if m["recouvrement_1_3"] > 0 else gap(plots[0], plots[2])
    m["spawn_arche"] = [d(s, arche) for s in spawn]
    m["entree_arche"] = [d(e, arche) for e in ent]
    m["entree_place"] = [d(e, pc) - P["plaza"][1] for e in ent]
    m["entree_1_2"] = d(ent[0], ent[1])
    m["entree_1_3"] = d(ent[0], ent[2])
    m["entree_1_4"] = d(ent[0], ent[3])
    m["centre_1_2"] = d(P["bases"][0]["pos"], P["bases"][1]["pos"])
    m["centre_1_3"] = d(P["bases"][0]["pos"], P["bases"][2]["pos"])
    x0, x1, z0, z1 = P["village"]
    m["surface"] = (x1 - x0) * (z1 - z0)
    m["taille"] = (x1 - x0, z1 - z0)
    m["station_vol_base"] = min(d(P["train"], e) for e in ent)
    m["station_vol_arche"] = d(P["train"], arche)
    return m


# ---------------------------------------------------------------- dessin
SCALE = 1.25
W, H = 900, 1080
COL = {
    "fond": (28, 34, 44),
    "village": (96, 168, 86),
    "biome": (120, 104, 84),
    "plot": (198, 190, 225),
    "plot_bord": (90, 70, 140),
    "front": (255, 214, 120),
    "plaza": (170, 160, 150),
    "allee": (205, 190, 160),
    "train": (90, 200, 255),
    "force": (255, 120, 80),
    "board": (150, 80, 230),
    "colisee": (230, 90, 90),
    "mur": (255, 255, 255),
    "texte": (245, 245, 245),
    "rouge": (255, 70, 70),
}


def font(size):
    for f in ("arial.ttf", "segoeui.ttf", "ArialNova.ttf", "DejaVuSans.ttf"):
        try:
            return ImageFont.truetype(f, size)
        except OSError:
            continue
    return ImageFont.load_default()


def draw_plan(P, m):
    img = Image.new("RGB", (W, H), COL["fond"])
    g = ImageDraw.Draw(img, "RGBA")
    cx, cy = W / 2, 420  # z = 0 à cette hauteur ; +Z (nord) vers le haut

    def S(x, z):
        return (cx + x * SCALE, cy - z * SCALE)

    def poly(pts, fill, outline=None, width=1):
        g.polygon([S(*p) for p in pts], fill=fill, outline=outline, width=width)

    # zone sauvage (début du biome 1, inchangé)
    poly([(-BIOME_W / 2, WILD_Z), (BIOME_W / 2, WILD_Z), (BIOME_W / 2, -380), (-BIOME_W / 2, -380)], COL["biome"])
    g.text(S(-50, -240), "BIOME 1 (inchangé)", fill=COL["texte"], font=font(16))
    # réserve Colisée
    if P["colisee"]:
        x, z, w, h = P["colisee"]
        poly([(x - w / 2, z - 127), (x + w / 2, z - 127), (x + w / 2, z + 70), (x - w / 2, z + 70)], (230, 90, 90, 60), COL["colisee"], 2)
        g.text(S(-52, 190), "Réserve Colisée\n150 × 197 (future)", fill=COL["texte"], font=font(14))
    # village
    x0, x1, z0, z1 = P["village"]
    poly([(x0, z0), (x1, z0), (x1, z1), (x0, z1)], COL["village"], COL["mur"], 2)
    # allée
    a0, a1 = P["allee"]
    poly([(-PATH_W / 2, a0), (PATH_W / 2, a0), (PATH_W / 2, a1), (-PATH_W / 2, a1)], COL["allee"])
    if P["avenue"]:
        pz = P["plaza"][0][1]
        poly([(-P["avenue"], pz), (P["avenue"], pz), (P["avenue"], z1), (-P["avenue"], z1)], (205, 190, 160, 140))
    # place
    (px, pz), r = P["plaza"]
    g.ellipse([S(px - r, pz + r), S(px + r, pz - r)], fill=COL["plaza"], outline=(80, 70, 60), width=2)
    g.text(S(px - 18, pz + 6), "Place", fill=(40, 30, 20), font=font(14))
    # bases
    for i, b in enumerate(P["bases"]):
        if P["front"]:
            poly(rect(b, -55, 55, -55 - P["front"], -55), (255, 214, 120, 110), COL["front"])
        poly(rect(b, -55, 55, -55, 55), (198, 190, 225, 210), COL["plot_bord"], 2)
        bx, bz = b["pos"]
        g.text(S(bx - 18, bz + 10), f"Base {i + 1}", fill=(30, 20, 60), font=font(17))
        ex, ez = to_world(b, 0, GATE_Z)
        g.ellipse([S(ex - 3, ez + 3), S(ex + 3, ez - 3)], fill=(255, 255, 255))
        fx, fz = to_world(b, *FORCE)
        g.ellipse([S(fx - 4, fz + 4), S(fx + 4, fz - 4)], fill=COL["force"])
    # recouvrement des parcelles (AVANT)
    if m["recouvrement_1_3"] > 0:
        for i, j in ((0, 2), (1, 3)):
            bi, bj = P["bases"][i], P["bases"][j]
            mx, mz = (bi["pos"][0] + bj["pos"][0]) / 2, (bi["pos"][1] + bj["pos"][1]) / 2
            g.text(S(mx - 70, mz + 8), f"chevauchement {m['recouvrement_1_3']:.1f}", fill=COL["rouge"], font=font(15))
    # station de vol, classements
    tx, tz = P["train"]
    g.ellipse([S(tx - 13, tz + 13), S(tx + 13, tz - 13)], fill=COL["train"], outline=(20, 60, 90))
    for (bx, bz), axe in P["boards"]:
        if axe:
            poly([(bx - 2, bz - 12), (bx + 2, bz - 12), (bx + 2, bz + 12), (bx - 2, bz + 12)], COL["board"])
        else:
            poly([(bx - 12, bz - 2), (bx + 12, bz - 2), (bx + 12, bz + 2), (bx - 12, bz + 2)], COL["board"])
    # arche
    g.line([S(-PATH_W / 2 - 4, WILD_Z), S(PATH_W / 2 + 4, WILD_Z)], fill=(255, 215, 0), width=5)
    g.text(S(-200, WILD_Z + 14), "Arche (z = -200, inchangée)", fill=COL["texte"], font=font(14))
    # titres et légende
    g.text((20, 14), P["titre"], fill=COL["texte"], font=font(26))
    g.text((20, 48), "PLAN CALCULÉ, pas une capture du jeu", fill=(255, 200, 80), font=font(18))
    sx, sz = m["taille"]
    lignes = [
        f"Village : {sx:.0f} × {sz:.0f} studs ({m['surface'] / 1000:.0f} k studs²)",
        f"Entrée base → arche : {min(m['entree_arche']):.0f} à {max(m['entree_arche']):.0f} (moy. {sum(m['entree_arche']) / 4:.0f})",
        f"Apparition → arche : moy. {sum(m['spawn_arche']) / 4:.0f}",
        f"Entrée base → bord de la place : moy. {sum(m['entree_place']) / 4:.0f}",
        f"Entrées 1↔2 : {m['entree_1_2']:.0f}  1↔3 : {m['entree_1_3']:.0f}  1↔4 : {m['entree_1_4']:.0f}",
        f"Parcelles 1/3 : " + (f"chevauchement {m['recouvrement_1_3']:.1f}" if m["recouvrement_1_3"] > 0 else f"écart {m['ecart_1_3']:.1f}"),
    ]
    for k, t in enumerate(lignes):
        g.text((20, H - 175 + k * 24), t, fill=COL["texte"], font=font(16))
    leg = [
        (COL["plot"], "parcelle de base 110 × 110"),
        (COL["front"], "bande libre devant la base (33)"),
        (COL["force"], "station de Force (Local.Entrainement)"),
        (COL["train"], "station de vol (TrainingStation)"),
        (COL["board"], "panneaux de classement"),
        (COL["colisee"], "réserve du Colisée"),
    ]
    for k, (c, t) in enumerate(leg):
        y = H - 175 + k * 24
        g.rectangle([W - 300, y, W - 284, y + 14], fill=c)
        g.text((W - 278, y - 2), t, fill=COL["texte"], font=font(15))
    # échelle
    g.line([(20, H - 200), (20 + 100 * SCALE, H - 200)], fill=COL["texte"], width=3)
    g.text((24 + 100 * SCALE, H - 210), "100 studs", fill=COL["texte"], font=font(14))
    return img


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    os.makedirs(OUT, exist_ok=True)
    av, ap = plan_avant(), plan_apres()
    ma, mb = mesures(av), mesures(ap)
    ia, ib = draw_plan(av, ma), draw_plan(ap, mb)
    ia.save(os.path.join(OUT, "plan_avant.png"))
    ib.save(os.path.join(OUT, "plan_apres.png"))
    comp = Image.new("RGB", (W * 2 + 20, H), (10, 10, 14))
    comp.paste(ia, (0, 0))
    comp.paste(ib, (W + 20, 0))
    comp.save(os.path.join(OUT, "plan_comparaison.png"))
    moy = lambda v: sum(v) / len(v)
    rows = [
        ("Taille du village (X × Z)", f"{ma['taille'][0]:.0f} × {ma['taille'][1]:.0f}", f"{mb['taille'][0]:.0f} × {mb['taille'][1]:.0f}"),
        ("Surface du village (studs²)", f"{ma['surface']:.0f}", f"{mb['surface']:.0f}"),
        ("Entrée de base → arche (moyenne des 4)", f"{moy(ma['entree_arche']):.0f}", f"{moy(mb['entree_arche']):.0f}"),
        ("Entrée de base → arche (bases 1-2 / 3-4)", f"{ma['entree_arche'][0]:.0f} / {ma['entree_arche'][2]:.0f}", f"{mb['entree_arche'][0]:.0f} / {mb['entree_arche'][2]:.0f}"),
        ("Apparition → arche (moyenne)", f"{moy(ma['spawn_arche']):.0f}", f"{moy(mb['spawn_arche']):.0f}"),
        ("Entrée de base → bord de la place (moyenne)", f"{moy(ma['entree_place']):.0f}", f"{moy(mb['entree_place']):.0f}"),
        ("Entrée base 1 ↔ base 2 (en face)", f"{ma['entree_1_2']:.0f}", f"{mb['entree_1_2']:.0f}"),
        ("Entrée base 1 ↔ base 3 (même côté)", f"{ma['entree_1_3']:.0f}", f"{mb['entree_1_3']:.0f}"),
        ("Entrée base 1 ↔ base 4 (diagonale)", f"{ma['entree_1_4']:.0f}", f"{mb['entree_1_4']:.0f}"),
        ("Centres base 1 ↔ base 2", f"{ma['centre_1_2']:.0f}", f"{mb['centre_1_2']:.0f}"),
        ("Parcelles 1/3 et 2/4", f"chevauchement {ma['recouvrement_1_3']:.1f}", f"écart {mb['ecart_1_3']:.1f}"),
        ("Station de vol → entrée de base la plus proche", f"{ma['station_vol_base']:.0f}", f"{mb['station_vol_base']:.0f}"),
    ]
    with open(os.path.join(OUT, "distances.md"), "w", encoding="utf-8") as f:
        f.write("# Distances du village, avant / après (calculées par tools/plan_village.py)\n\n")
        f.write("Lignes droites en studs (sans contourner les clôtures). PLAN CALCULÉ, pas une mesure en jeu.\n\n")
        f.write("| Mesure | Avant | Après |\n|---|---|---|\n")
        for r in rows:
            f.write(f"| {r[0]} | {r[1]} | {r[2]} |\n")
    for r in rows:
        print(" | ".join(r))


if __name__ == "__main__":
    main()
