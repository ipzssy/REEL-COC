# Concept 3 V4 — ROYAUME CÉLESTE : jardin de marbre et d'or, 8 habitats tous différents (coupole, nid de nuage, belvédère,
# temple, îlots flottants, anneau solaire) débloqués progressivement (fermés = nuages, rideaux de soie, treillis d'or).
# "C:/Program Files/Blender Foundation/Blender 4.5/blender.exe" -b -P concept_celeste.py -- 0 ../rendus [rapide]
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib_bases as B
from lib_bases import P, mat, box, cyl, ico, uvs, torus, tube, rock, tree, bush, path, orb, parent, yaw_to, banner, grp

_, OUT, FAST = B.args()
scene = B.reset()
R = B.rnd

M = dict(
    prairie=mat("Prairie", (0.2, 0.55, 0.14), 0.9, c2=(0.3, 0.66, 0.18), scale=0.03, bump=0.1),
    herbe=mat("HerbeClaire", (0.3, 0.7, 0.2), 0.9, c2=(0.5, 0.85, 0.3), scale=0.12, bump=0.1),
    marbre=mat("Marbre", (0.96, 0.94, 0.9), 0.35, c2=(0.82, 0.84, 0.92), scale=1.5, bump=0.1),
    marbre_b=mat("MarbreBleu", (0.55, 0.72, 0.96), 0.35, c2=(0.45, 0.6, 0.9), scale=1.5, bump=0.1),
    or_=mat("OrMartele", (1.0, 0.74, 0.2), 0.28, metal=1.0, c2=(0.92, 0.58, 0.12), scale=8, bump=0.3),
    nuage=mat("Nuage", (1.0, 1.0, 1.0), 0.95, c2=(0.86, 0.9, 1.0), scale=0.8, bump=0.0),
    nuage_f=mat("NuageFerme", (0.86, 0.88, 0.98), 0.95, c2=(0.72, 0.76, 0.9), scale=0.8, bump=0.0),
    coussin=mat("Coussin", (0.4, 0.62, 1.0), 0.8, c2=(0.3, 0.48, 0.92), scale=3),
    soie=mat("SoieBleue", (0.22, 0.42, 0.95), 0.6, c2=(0.35, 0.55, 1.0), scale=2),
    rose=mat("TissuRose", (1.0, 0.55, 0.75), 0.8),
    soleil=mat("LumiereSolaire", (1.0, 0.92, 0.6), 0.1, emit=(1.0, 0.85, 0.45), es=6),
    eau=mat("EauDoree", (1.0, 0.85, 0.45), 0.05, emit=(1.0, 0.8, 0.35), es=1.0),
    cristal=mat("CristalCiel", (0.55, 0.85, 1.0), 0.05, emit=(0.4, 0.8, 1.0), es=3),
    cristal_off=mat("CristalEteint", (0.55, 0.62, 0.72), 0.3),
    faisceau=mat("Faisceau", (1.0, 0.92, 0.65), 0.1, emit=(1.0, 0.88, 0.55), es=2.0, alpha=0.25),
    cascade=mat("Cascade", (0.6, 0.88, 1.0), 0.1, emit=(0.5, 0.8, 1.0), es=0.6, alpha=0.75),
    orbe_o=mat("OrbeOr", (1.0, 0.78, 0.25), 0.1, emit=(1.0, 0.72, 0.2), es=5),
    orbe_c=mat("OrbeCiel", (0.45, 0.85, 1.0), 0.1, emit=(0.35, 0.8, 1.0), es=5),
    orbe_r=mat("OrbeRose", (1.0, 0.55, 0.85), 0.1, emit=(1.0, 0.45, 0.8), es=5),
    oeuf=mat("OeufCeleste", (0.65, 0.85, 1.0), 0.3, c2=(1.0, 0.95, 0.75), scale=5, bump=0.2),
    roc=mat("RocIlot", (0.6, 0.5, 0.46), 0.9, c2=(0.45, 0.36, 0.32), scale=1, bump=0.4),
    feuille=mat("Feuillage", (0.2, 0.6, 0.18), 0.8, c2=(0.35, 0.75, 0.2), scale=1.0),
    rose_arbre=mat("FleursCerisier", (1.0, 0.6, 0.78), 0.8, c2=(1.0, 0.78, 0.88), scale=1.0),
    ecorce=mat("Ecorce", (0.45, 0.3, 0.2), 0.9, c2=(0.3, 0.2, 0.14), scale=3, bump=0.5),
    bois=mat("BoisClair", (0.75, 0.6, 0.42), 0.7),
    trace=mat("TraceVol", (1.0, 0.9, 0.55), 0.2, emit=(1.0, 0.85, 0.45), es=4),
    fl_b=mat("FleurBleue", (0.35, 0.6, 1.0), 0.6),
    fl_j=mat("FleurJaune", (1.0, 0.85, 0.2), 0.6),
    fl_r=mat("FleurRose", (1.0, 0.5, 0.75), 0.6),
    fl_w=mat("FleurBlanche", (1.0, 1.0, 1.0), 0.6),
    txt=mat("TexteBleu", (0.15, 0.3, 0.75), 0.5),
    regle1=mat("RegleRouge", (0.85, 0.1, 0.08), 0.6),
    regle2=mat("RegleBlanche", (0.95, 0.95, 0.92), 0.6),
)
M["txt_b"] = mat("TexteBlanc", (1.0, 0.96, 0.85), 0.5, emit=(1.0, 0.9, 0.7), es=0.6)
OM = [M["orbe_o"], M["orbe_c"], M["orbe_r"]]
FLM = [M["fl_b"], M["fl_j"], M["fl_r"], M["fl_w"]]
C = (0.0, 2.0)
INCUB = (-14.0, -40.0)
VENTE = (14.0, -40.0)
STATION = (-34.0, -72.0)
plan = dict(habitats=[], elements=[])

B.ground(M["prairie"], M["herbe"], "rond", 0.3)
cyl("Esplanade", 17, 0.4, P(C[0], 0.05, C[1]), M["marbre"], seg=24)
torus("EsplanadeOr", 17, 0.35, P(C[0], 0.45, C[1]), M["or_"], seg=32, sseg=5)


def nuages(r, n, z0, h, m=None, sc=(1.3, 1.3, 0.75)):
    return [ico("nuage", r * R.uniform(0.45, 0.7), (math.cos(k * 2.4) * r * R.uniform(0.4, 0.8), math.sin(k * 2.4) * r * R.uniform(0.4, 0.8),
                                                     z0 + R.uniform(0, h)), m or M["nuage_f"], sub=2, scale=sc, smooth=True) for k in range(n)]


def socle_nuages(r, z=0.6, n=7):
    return [ico("nuage", r * 0.34, (math.cos(k * 6.28 / n) * r, math.sin(k * 6.28 / n) * r, z), M["nuage"], sub=2, scale=(1.2, 1, 0.6), smooth=True)
            for k in range(n)]


def rideaux(W, H, y, z0=0.0):
    o = []
    for j in range(int(W / 1.2)):
        x = -W / 2 + 0.6 + j * 1.2
        o.append(box("pli", (1.0, 0.35, H), (x, y + (0.2 if j % 2 else 0), z0 + H / 2), M["soie"]))
    o.append(box("embrasse", (W, 0.5, 0.6), (0, y + 0.4, z0 + H - 0.3), M["or_"]))
    return o


# ---------------------------------------------------------------- 8 habitats célestes
def h_coupole(k):
    """1 — Pavillon à coupole sur une terrasse basse (1,5) : colonnade, dôme ajouré d'or, coussin bleu."""
    rd, h = 7.5, 1.5
    o = [cyl("terrasse", rd + 0.6, h, (0, 0, 0), M["marbre"], seg=16),
         torus("rebord", rd + 0.6, 0.3, (0, 0, h), M["or_"], seg=24, sseg=5),
         uvs("coussin", 4.8, (0, -0.5, h + 0.2), M["coussin"], scale=(1, 1.1, 0.2), seg=16, rings=8)]
    for j in range(8):
        a = j * 2 * math.pi / 8 + math.pi / 8
        px, py = math.cos(a) * rd, math.sin(a) * rd
        o.append(cyl("colonne", 0.5, 9, (px, py, h), M["marbre"], seg=8))
        o.append(box("chapiteau", (1.3, 1.3, 0.5), (px, py, h + 9), M["or_"]))
        pts = [(rd * math.cos(a) * math.cos(t), rd * math.sin(a) * math.cos(t), h + 9.3 + 5 * math.sin(t)) for t in [math.pi / 2 * i / 8 for i in range(9)]]
        o.append(tube("nervure", pts, 0.25, M["or_"], seg=6))
    o.append(torus("ceinture", rd, 0.35, (0, 0, h + 9.4), M["or_"], seg=24, sseg=5))
    o.append(ico("fleuron", 0.9, (0, 0, h + 15.4), M["cristal"], sub=0, scale=(1, 1, 2.2)))
    for j in range(3):
        o.append(box("marche", (5, 1.2, h * (3 - j) / 3), (0, rd + 1.2 + j * 1.2, h * (3 - j) / 6), M["marbre"]))
    o += socle_nuages(rd + 0.6)
    with grp(f"ferme{k}"):
        o += nuages(rd + 1, 16, h + 0.5, 8)
        o.append(uvs("dome_ferme", rd + 0.3, (0, 0, h + 9.3), M["nuage_f"], scale=(1, 1, 0.7), seg=16, rings=8))
    return o, rd + 1.0, h


def h_nid_nuage(k):
    """2 — Nid de nuage : coupe de nuages sur trépied d'or, grand anneau-halo vertical derrière."""
    h = 4.0
    o = [cyl("pied", 1.2, h, (0, 0, 0), M["marbre"], seg=10, r2=0.8)]
    for j in range(3):
        a = j * 2.09 + 0.5
        o.append(tube("trepied", [(math.cos(a) * 5, math.sin(a) * 5, 0.2), (math.cos(a) * 3.5, math.sin(a) * 3.5, h * 0.6), (math.cos(a) * 2, math.sin(a) * 2, h)],
                      0.35, M["or_"], seg=6))
    o.append(cyl("coupe", 6.5, 1.4, (0, 0, h - 0.6), M["marbre"], seg=16, r2=7.2))
    for j in range(12):
        a = j * 2 * math.pi / 12
        o.append(ico("nuage", 2.2, (math.cos(a) * 6.8, math.sin(a) * 6.8, h + 0.8), M["nuage"], sub=2, scale=(1.2, 1, 0.7), smooth=True))
    o.append(uvs("coussin", 4.6, (0, 0, h + 0.8), M["coussin"], scale=(1, 1, 0.2), seg=16, rings=8))
    o.append(torus("halo", 8.5, 0.5, (0, -6.5, h + 5.5), M["or_"], rot=(math.pi / 2, 0, 0), seg=40, sseg=6))
    for j in range(8):
        a = j * math.pi / 4
        o.append(ico("etoile", 0.7, (math.cos(a) * 8.5, -6.5, h + 5.5 + math.sin(a) * 8.5), M["cristal"], sub=0, scale=(1, 0.6, 1.4)))
    for j in range(4):
        st = h * (j + 1) / 5
        o.append(ico("marche_nuage", 1.6, (2.5 - j * 0.3, 7.5 - j * 1.5, st - 0.5), M["nuage"], sub=2, scale=(1.3, 1, 0.45), smooth=True))
    with grp(f"ferme{k}"):
        o.append(uvs("bulle", 7.0, (0, 0, h + 1.0), M["nuage_f"], scale=(1, 1, 0.75), seg=16, rings=8))
        o += nuages(7, 10, h + 1, 5)
    return o, 2.5, h + 0.6


def h_belvedere(k):
    """3 — Belvédère : fine tour de marbre bleu, grande plate-forme ronde à 9 studs, balustrade d'or, escalier en spirale."""
    h, rp = 9.0, 7.5
    o = [cyl("fut", 2.6, h, (0, 0, 0), M["marbre_b"], seg=12, r2=2.0),
         cyl("plateforme", rp, 0.9, (0, 0, h - 0.9), M["marbre"], seg=20),
         cyl("cone", rp, 2.5, (0, 0, h - 3.4), M["marbre"], seg=20, r2=2.2),
         torus("balustrade", rp - 0.2, 0.22, (0, 0, h + 1.2), M["or_"], seg=32, sseg=5),
         uvs("coussin", 4.6, (0, -0.3, h + 0.1), M["coussin"], scale=(1, 1.1, 0.2), seg=16, rings=8)]
    for j in range(16):
        a = j * 2 * math.pi / 16
        if math.sin(a) > 0.8:
            continue
        o.append(cyl("balustre", 0.15, 1.2, (math.cos(a) * (rp - 0.2), math.sin(a) * (rp - 0.2), h), M["or_"], seg=5))
    for j in range(14):  # escalier en spirale autour du fût
        a = math.radians(-60 - j * 22)
        st = (h - 1) * (j + 1) / 14
        o.append(box("marche", (2.6, 1.3, 0.4), (math.cos(a) * 3.9, math.sin(a) * 3.9, st), M["marbre"], rot=(0, 0, a)))
    o += socle_nuages(4.5, 0.4, 6)
    with grp(f"ferme{k}"):
        o.append(uvs("treillis", rp, (0, 0, h), M["nuage_f"], scale=(1, 1, 0.6), seg=16, rings=8))
        for j in range(6):
            a = j * math.pi / 6
            o.append(torus("arceau", rp, 0.2, (0, 0, h), M["or_"], rot=(math.pi / 2, 0, a), seg=24, sseg=4, arc=0.5))
    return o, 2.0, h


def h_temple(k):
    """4 — Petit temple à fronton bleu (rez-de-chaussée) : 6 colonnes, marches, frise d'or."""
    W, D, H = 13.0, 12.0, 10.0
    o = [box("podium", (W + 2, D + 2, 1.2), (0, 0, 0.6), M["marbre"], bev=0.1),
         uvs("coussin", 4.8, (0, -1, 1.4), M["coussin"], scale=(1, 1.2, 0.2), seg=16, rings=8),
         box("mur_fond", (W, 1.0, H), (0, -D / 2 + 0.5, H / 2 + 1.2), M["marbre"]),
         box("entablement", (W + 2, D + 2, 1.4), (0, 0, H + 1.9), M["marbre"]),
         box("frise", (W + 2.1, D + 2.1, 0.5), (0, 0, H + 1.5), M["or_"])]
    for sx in (-1, 1):
        o.append(box("mur", (1.0, D, H), (sx * (W / 2 - 0.5), 0, H / 2 + 1.2), M["marbre"]))
    for j in range(4):
        x = -W / 2 + 1 + j * (W - 2) / 3
        o.append(cyl("colonne", 0.65, H, (x, D / 2, 1.2), M["marbre"], seg=10))
        o.append(box("chapiteau", (1.6, 1.6, 0.4), (x, D / 2, H + 1.2), M["or_"]))
    for s in (-1, 1):
        o.append(box("fronton", (W / 2 + 1.8, D + 2.4, 0.6), (s * (W / 4 + 0.4), 0, H + 4.2), M["marbre_b"], rot=(0, s * 0.38, 0)))
    o.append(ico("acrotere", 1.0, (0, D / 2 + 1, H + 5.6), M["or_"], sub=1, scale=(1, 0.4, 1.4)))
    for j in range(3):
        o.append(box("marche", (W - 3, 1.0, 1.2 * (3 - j) / 3), (0, D / 2 + 1.5 + j, 0.6 * (3 - j) / 3), M["marbre"]))
    with grp(f"ferme{k}"):
        o += rideaux(W - 2.2, H, D / 2 - 0.6, 1.2)
    with grp(f"ouvert{k}"):
        for s in (-1, 1):
            o.append(box("rideau_noue", (1.2, 0.5, H - 1), (s * (W / 2 - 1.6), D / 2 - 0.6, 1.2 + (H - 1) / 2), M["soie"]))
    return o, D / 2 + 1.0, 1.2


def ilot(rr, depth=1.0):
    o = [ico("ilot", rr, (0, 0, -rr * 0.55 * depth), M["roc"], sub=2, scale=(1, 1, 0.9 * depth), jitter=0.15),
         ico("pointe", rr * 0.5, (0, 0, -rr * 1.3 * depth), M["roc"], sub=1, scale=(1, 1, 1.4), jitter=0.2),
         cyl("herbe", rr * 1.02, 0.7, (0, 0, -0.4), M["herbe"], seg=14)]
    for j in range(5):
        a = j * 1.26
        o.append(ico("nuage", rr * 0.35, (math.cos(a) * rr * 0.9, math.sin(a) * rr * 0.9, -rr * 0.5), M["nuage"], sub=2, scale=(1.3, 1, 0.6), smooth=True))
    return o


def h_ilot_bas(k):
    """5 — Îlot flottant bas (5 studs) relié par un escalier de nuages : grotte-arche de roc fleurie."""
    h, rr = 5.0, 8.0
    o = [x for x in ilot(rr)]
    for x_ in o:
        x_.location.z += h
    o += [uvs("coussin", 4.8, (0, -0.5, h + 0.3), M["coussin"], scale=(1, 1.1, 0.2), seg=16, rings=8)]
    o.append(tube("arche", B.arc_pts((0, -3.0, h + 0.2), 0.0, math.pi, 6.0, 14), 1.4, M["roc"], seg=8))
    o += tree("ar", (-5.5, -4.5, h + 0.2), 7, M["ecorce"], M["rose_arbre"], r=2.8)
    for j in range(6):
        st = h * (j + 1) / 6
        o.append(ico("marche_nuage", 1.7, (3.5, rr + 6.5 - j * 1.4, st - 0.6), M["nuage"], sub=2, scale=(1.3, 1, 0.45), smooth=True))
    o.append(box("cascade", (2.2, 0.4, h + 1), (-4.0, rr - 0.6, (h - 1) / 2 + 0.6), M["cascade"]))
    with grp(f"ferme{k}"):
        o += [x for x in nuages(rr + 1, 16, h - 1, 7)]
    return o, 3.0, h


def h_anneau(k):
    """6 — Sanctuaire de l'anneau solaire : terrasse octogonale (3), anneau d'or géant vertical, rayons, coussin."""
    h = 3.0
    o = [cyl("terrasse", 8.0, h, (0, 0, 0), M["marbre"], seg=8),
         cyl("bandeau", 8.15, 0.6, (0, 0, h * 0.5), M["marbre_b"], seg=8),
         torus("rebord", 8.0, 0.3, (0, 0, h), M["or_"], seg=8, sseg=4, smooth=False),
         uvs("coussin", 4.8, (0, 0.5, h + 0.2), M["coussin"], scale=(1, 1.1, 0.2), seg=16, rings=8),
         torus("anneau", 7.5, 0.7, (0, -3.0, h + 7.5), M["or_"], rot=(math.pi / 2, 0, 0), seg=40, sseg=8)]
    for j in range(12):
        a = j * math.pi / 6
        o.append(cyl("rayon", 0.45, 2.2, (math.cos(a) * 8.6, -3.0, h + 7.5 + math.sin(a) * 8.6), M["or_"], seg=4, r2=0.05,
                     rot=(0, math.pi / 2 - a, 0)))
    for j in range(4):
        st = h * (j + 1) / 4
        o.append(box("marche", (5, 1.3, st), (0, 8.6 + 1.3 * (3 - j), st / 2), M["marbre"]))
    o += socle_nuages(8.2, 0.6, 8)
    with grp(f"ouvert{k}"):
        o.append(cyl("disque", 6.6, 0.3, (0, -3.2, h + 7.5), M["soleil"], seg=32, rot=(math.pi / 2, 0, 0)))
    with grp(f"ferme{k}"):
        o.append(cyl("disque_eteint", 6.6, 0.3, (0, -3.2, h + 7.5), M["cristal_off"], seg=32, rot=(math.pi / 2, 0, 0)))
        o += nuages(8, 12, h, 5)
    return o, 3.5, h


def h_ilot_haut(k, h, rr, side):
    o = ilot(rr, 1.2)
    for x_ in o:
        x_.location.z += h
    o += [uvs("coussin", 4.6, (0, -0.5, h + 0.3), M["coussin"], scale=(1, 1.1, 0.2), seg=16, rings=8)]
    for j in range(4):
        a = math.radians(200 + j * 45)
        o.append(cyl("colonne", 0.45, 6, (math.cos(a) * (rr - 1), math.sin(a) * (rr - 1), h), M["marbre"], seg=8))
    o.append(torus("couronne", rr - 1, 0.3, (0, 0, h + 6.2), M["or_"], seg=24, sseg=5, arc=0.5, rot=(0, 0, math.radians(180))))
    o.append(box("cascade", (2.6, 0.4, h + 2), (side * 3.0, -rr + 0.8, (h + 2) / 2 - 1.5), M["cascade"]))
    with grp(f"ferme{k}"):
        o += nuages(rr + 1.5, 18, h - 2, 9)
    return o


def h_ilot7(k):
    """7 — Îlot haut gauche (9 studs) : colonnade en hémicycle, cascade, pont d'or vers l'îlot 8."""
    o = h_ilot_haut(k, 9.0, 7.0, 1)
    for j in range(9):  # escalier de nuages depuis le jardin
        st = 9.0 * (j + 1) / 9
        o.append(ico("marche_nuage", 1.6, (-5.0 + j * 0.2, 7.5 + 9 - j * 1.3, st - 0.6), M["nuage"], sub=2, scale=(1.3, 1, 0.45), smooth=True))
    return o, 2.0, 9.0


def h_ilot8(k):
    """8 — Îlot le plus haut (14 studs) : le perchoir de prestige, relié à l'îlot 7 par un pont d'or en arc."""
    o = h_ilot_haut(k, 14.0, 7.0, -1)
    return o, 2.0, 14.0


HABS = [
    (1, -40.0, -27.0, (-10, -8), h_coupole, "Moyen", "Pavillon à coupole"),
    (2, 40.0, -27.0, (10, -8), h_nid_nuage, "Petit", "Nid de nuage"),
    (3, -43.0, 5.0, (0, 3), h_belvedere, "Grand", "Belvédère"),
    (4, 42.0, 5.0, (0, 3), h_temple, "Moyen", "Temple à fronton"),
    (5, -32.0, 35.0, (0, 6), h_ilot_bas, "Gros", "Îlot flottant bas"),
    (6, 33.0, 35.0, (0, 6), h_anneau, "Moyen", "Anneau solaire"),
    (7, -11.0, 44.0, (-6, 0), h_ilot7, "Grand", "Îlot haut"),
    (8, 11.0, 47.0, (6, 0), h_ilot8, "DemiGrand", "Îlot sommital"),
]
FRONT = B.poser_habitats(HABS, OM, plan, M["or_"], M["marbre"], M["txt"], M["or_"], lamp_e=500, panier=True)
B.allees(FRONT, C, 17.5, M["marbre"], 3)
# pont d'or en arc entre les îlots 7 et 8
pts = [P(-11 + 22 * t, 9.3 + 5 * t + 4 * math.sin(math.pi * t), 44 + 3 * t) for t in [i / 16 for i in range(17)]]
tube("pont", pts, 0.5, M["or_"], seg=6)
for p_ in pts[1:-1:2]:
    box("planche_pont", (1.0, 2.6, 0.25), p_ + B.Vector((0, 0, 0.2)), M["marbre"])


# ---------------------------------------------------------------- astrolabe solaire (collecteur)
def astrolabe():
    o = [cyl("vasque", 7.5, 1.6, (0, 0, 0.3), M["marbre"], seg=16),
         cyl("eau", 6.6, 1.65, (0, 0, 0.35), M["eau"], seg=16),
         torus("levre", 7.4, 0.45, (0, 0, 1.95), M["or_"], seg=24, sseg=5)]
    for k in range(4):
        a = math.pi / 4 + k * math.pi / 2
        px, py = math.cos(a) * 8.6, math.sin(a) * 8.6
        o.append(cyl("colonne", 0.7, 9.0, (px, py, 0.3), M["marbre"], seg=8))
        o.append(box("chapiteau", (2, 2, 0.6), (px, py, 9.3), M["or_"]))
        pts = [(px, py, 9.6), (px * 0.75, py * 0.75, 12.4), (px * 0.45, py * 0.45, 13.4)]
        o.append(tube("bras", pts, 0.22, M["or_"], seg=6))
    o.append(torus("cercle1", 5.0, 0.28, (0, 0, 13.5), M["or_"], rot=(math.pi / 2, 0, 0.3), seg=32, sseg=6))
    o.append(torus("cercle2", 4.4, 0.25, (0, 0, 13.5), M["or_"], rot=(math.pi / 2, 0, 1.9), seg=32, sseg=6))
    o.append(torus("ecliptique", 4.0, 0.22, (0, 0, 13.5), M["or_"], rot=(0.4, 0, 0), seg=32, sseg=6))
    o.append(uvs("coeur", 2.0, (0, 0, 13.5), M["soleil"], seg=16, rings=10))
    o.append(cyl("faisceau", 1.2, 11.0, (0, 0, 2.0), M["faisceau"], seg=12, r2=1.8))
    for k in range(7):
        a = k * 2.4
        o.append(orb((math.cos(a) * (1.4 + k * 0.6), math.sin(a) * (1.4 + k * 0.6), 2.4 + (k % 2) * 0.3), 0.75, OM[k % 3]))
    parent(o, "Astrolabe", P(C[0], 0.4, C[1]), 0)


astrolabe()


def incubateur():
    x, z = INCUB
    o = [cyl("marche1", 5.2, 0.6, (0, 0, 0), M["marbre"], seg=12),
         cyl("marche2", 4.0, 0.6, (0, 0, 0.6), M["marbre_b"], seg=12),
         cyl("autel", 2.2, 2.2, (0, 0, 1.2), M["marbre"], seg=10, r2=1.7),
         torus("berceau", 1.9, 0.22, (0, 0, 4.2), M["or_"], seg=24, sseg=6),
         uvs("oeuf", 1.05, (0, 0, 4.4), M["oeuf"], scale=(1.3, 1.3, 1.75)),
         cyl("disque", 4.2, 0.4, (0, -3.2, 7.2), M["or_"], seg=20, rot=(math.pi / 2, 0, 0)),
         cyl("disque_l", 3.0, 0.45, (0, -3.0, 7.2), M["soleil"], seg=20, rot=(math.pi / 2, 0, 0)),
         box("pilier", (1.2, 1.2, 6), (0, -3.4, 3.0), M["marbre"])]
    parent(o, "AutelDuSoleil", P(x, 0.3, z), yaw_to(INCUB, (0, -40)))


def vente():
    x, z = VENTE
    o = [cyl("socle", 4.6, 0.5, (0, 0, 0), M["marbre"], seg=12),
         box("comptoir", (5.5, 2.0, 2.4), (0, 1.0, 1.7), M["marbre"], bev=0.15),
         box("plateau", (5.9, 2.4, 0.3), (0, 1.0, 3.0), M["or_"])]
    for k in range(4):
        a = math.pi / 4 + k * math.pi / 2
        o.append(cyl("colonne", 0.35, 6.5, (math.cos(a) * 3.6, math.sin(a) * 3.6, 0.5), M["marbre"], seg=8))
    o.append(cyl("corniche", 4.4, 0.6, (0, 0, 7.0), M["or_"], seg=12))
    o.append(uvs("dome", 4.2, (0, 0, 7.5), M["soie"], scale=(1, 1, 0.75), seg=12, rings=8, smooth=False))
    for k in range(3):
        o.append(orb((-1.6 + k * 1.6, 1.0, 3.7), 0.55, OM[k]))
    parent(o, "KiosqueVente", P(x, 0.3, z), yaw_to(VENTE, (0, -60)))


def station():
    x, z = STATION
    o = [cyl("arene", 7, 0.6, (0, 0, 0), M["marbre"], seg=16),
         cyl("centre", 4.8, 0.65, (0, 0, 0), M["marbre_b"], seg=16),
         torus("liseré", 7, 0.25, (0, 0, 0.6), M["or_"], seg=32, sseg=5)]
    for k in range(6):
        a = math.radians(30 + k * 60)
        if abs(math.degrees(a) - 90) < 1:
            continue
        o.append(cyl("colonne", 0.55, 4.5, (math.cos(a) * 6.2, math.sin(a) * 6.2, 0.6), M["marbre"], seg=8))
        o.append(ico("pierre_flottante", 0.9, (math.cos(a) * 6.2, math.sin(a) * 6.2, 6.4 + (k % 2)), M["cristal"], sub=0, scale=(1, 1, 1.5)))
    for k, rr in enumerate((1.4, 1.1, 0.8)):
        px, py = -2.4 + k * 2.2, 2.6
        o.append(uvs("boule", rr, (px, py, 0.6 + rr), M["marbre"], seg=12, rings=8))
    parent(o, "AreneDesVents", P(x, 0.0, z), yaw_to(STATION, (0, -45)))


with grp("decor_av"):
    incubateur()
    vente()
station()


def entree():
    o = []
    for s in (-1, 1):
        o += [box("socle", (5, 5, 2), (s * 24, 0, 1), M["marbre"], bev=0.2),
              cyl("colonne", 1.5, 14, (s * 24, 0, 2), M["marbre"], seg=10),
              box("chapiteau", (4, 4, 1), (s * 24, 0, 16.5), M["or_"])]
        for w in (-1, 1):
            o.append(ico("aile", 2.6, (s * 24 + w * 2.6, 0, 19.5), M["marbre"], sub=1, scale=(1.5, 0.3, 0.85), rot=(0, -w * 0.55, 0)))
        o.append(uvs("orbe", 1.4, (s * 24, 0, 19), M["soleil"]))
    o.append(torus("arche", 24, 0.7, (0, 0, 17), M["or_"], rot=(math.pi / 2, 0, 0), seg=40, sseg=6, arc=0.5))
    parent(o, "ArcheCeleste", P(0, 0.3, -53), 0)


entree()
plan["elements"] = [dict(type="collecteur", x=C[0], z=C[1], r=9.5, nom="Astrolabe solaire"),
                    dict(type="incubateur", x=INCUB[0], z=INCUB[1], r=5, nom="Autel du soleil"),
                    dict(type="vente", x=VENTE[0], z=VENTE[1], r=4.6, nom="Kiosque"),
                    dict(type="station", x=STATION[0], z=STATION[1], r=7, nom="Arène des vents (Force)"),
                    dict(type="entree", x=0, z=-55, r=22, nom="Arche céleste")]

# ---------------------------------------------------------------- bordure de nuages, îlots lointains, jardin
HPOS = [(x, z) for _, x, z, *_ in HABS]
n = 36
for i in range(n):
    a = 2 * math.pi * i / n
    c, s = math.cos(a), math.sin(a)
    rr = 1.0 / ((abs(c) ** 4 + abs(s) ** 4) ** 0.25)
    x, z = c * 52 * rr, s * 52 * rr
    if z < -40 and abs(x) < 28:
        continue
    for k in range(3):
        ico("nuage", R.uniform(2.0, 3.4), P(x + R.uniform(-2.5, 2.5), 0.8 + R.uniform(0, 1.2), z + R.uniform(-1.5, 1.5)), M["nuage"], sub=2,
            scale=(1, 1, 0.7), smooth=True)
for x, y, z in ((-75, 34, 40), (80, 40, 20), (-70, 46, -30), (95, 36, -20), (10, 56, 90), (-40, 40, 85)):
    rr = R.uniform(7, 10)
    o = ilot(rr)
    parent(o, "IlotLointain", P(x, y, z), R.uniform(0, 6))
for x, z in ((-46, -44), (46, -44), (-24, -12), (24, -12)):
    tree("arbre", P(x, 0.3, z), R.uniform(8, 10), M["ecorce"], M["rose_arbre"] if x > 0 else M["feuille"], r=3.5)
path([(0, -56), (0, -16)], 6, M["marbre"], sz=(1.0, 1.4))
path([(0, -88), (0, -56)], 6, M["marbre"], sz=(1.0, 1.4))
path([(-5, -44), (-10, -41)], 3, M["marbre"])
path([(5, -44), (10, -41)], 3, M["marbre"])
path([(-8, -58), (-29, -67)], 3, M["marbre"])
for k in range(30):
    a, d = R.uniform(0, 6.28), R.uniform(19, 48)
    x, z = C[0] + math.cos(a) * d, C[1] + math.sin(a) * d
    if min(math.hypot(x - hx, z - hz) for hx, hz in HPOS) > 12 and abs(x) > 5 and z > -48:
        B.flowers(x, z, 2.5, 8, FLM, 0.3)
with grp("lezard"):
    B.lizard_at(4.0, -24, VENTE, M["orbe_o"])

# ---------------------------------------------------------------- vol, échelle, rendus
B.vols(FRONT, C, 14.0, M["trace"], 3, "Grand", OM)
ECH_CAM, ECH_LENS = B.echelle((-26.0, -20.0), (2.0, -36.0), dict(M, txt=M["txt_b"]))
B.sky_and_sun(scene, warm=0.9, sky=(0.36, 0.62, 1.0))
B.write_plan4(os.path.join(OUT, "celeste_plan.json"), "celeste", plan)
B.vues_standard("celeste", OUT, FAST, FRONT, (P(64, 64, -112), P(-3, 4, -2), 26), [(1, (11.0, -6.0)), (5, (11.0, -6.0))], 3,
                (P(18, 16, -36), P(-18, 13, 6), 24),
                dict(n=1, cam=ECH_CAM, lens=ECH_LENS, cache=["dr1", "decor_av", "lezard"]))
print("[bases_v4] royaume céleste terminé")
