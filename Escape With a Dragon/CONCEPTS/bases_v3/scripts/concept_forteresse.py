# Concept 2 — FORTERESSE DRACONIQUE : cour pavée ceinte de remparts bas, tanières voûtées creusées dans les murs, creuset-brasier
# sur pattes de dragon (collecteur), couveuse de forge (incubateur), cour d'armes (station de Force).
# "C:/Program Files/Blender Foundation/Blender 4.5/blender.exe" -b -P concept_forteresse.py -- 6 ../rendus
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib_bases as B
from lib_bases import P, mat, box, cyl, ico, uvs, torus, tube, rock, tree, bush, path, orb, parent, yaw_to, banner

SLOTS, OUT, FAST = B.args()
scene = B.reset()
R = B.rnd

M = dict(
    prairie=mat("Prairie", (0.14, 0.42, 0.08), 0.9, c2=(0.25, 0.55, 0.1), scale=0.03, bump=0.1),
    herbe=mat("Herbe", (0.16, 0.5, 0.08), 0.9, c2=(0.3, 0.62, 0.12), scale=0.3, bump=0.1),
    cour=mat("PavesCour", (0.46, 0.38, 0.34), 0.85, c2=(0.34, 0.27, 0.25), scale=0.6, bump=0.5),
    mur=mat("PierreRempart", (0.76, 0.54, 0.36), 0.85, c2=(0.6, 0.4, 0.26), scale=0.9, bump=0.5),
    mur_s=mat("PierreSombre", (0.32, 0.27, 0.27), 0.85, c2=(0.22, 0.18, 0.2), scale=1.2, bump=0.4),
    dalle=mat("DalleTaillee", (0.8, 0.66, 0.5), 0.8, c2=(0.64, 0.52, 0.4), scale=2, bump=0.3),
    toit=mat("TuileRouge", (0.72, 0.1, 0.06), 0.7, c2=(0.5, 0.06, 0.04), scale=3, bump=0.3),
    rouge=mat("TissuRouge", (0.78, 0.06, 0.05), 0.8),
    or_=mat("OrMartele", (1.0, 0.66, 0.16), 0.3, metal=1.0, c2=(0.85, 0.5, 0.1), scale=8, bump=0.3),
    fer=mat("FerForge", (0.12, 0.11, 0.13), 0.45, metal=0.85),
    bois=mat("Bois", (0.45, 0.24, 0.09), 0.7, c2=(0.3, 0.15, 0.05), scale=4),
    paille=mat("Paille", (0.85, 0.62, 0.22), 0.9, c2=(0.6, 0.4, 0.12), scale=4, bump=0.5),
    feu=mat("Feu", (1.0, 0.5, 0.1), 0.3, emit=(1.0, 0.42, 0.06), es=9),
    braise=mat("Braises", (1.0, 0.3, 0.05), 0.5, emit=(1.0, 0.28, 0.04), es=3, c2=(0.25, 0.05, 0.02), scale=6),
    fonte=mat("OrFondu", (1.0, 0.62, 0.15), 0.2, emit=(1.0, 0.5, 0.1), es=3),
    orbe_o=mat("OrbeOr", (1.0, 0.75, 0.2), 0.1, emit=(1.0, 0.7, 0.15), es=5),
    orbe_r=mat("OrbeRouge", (1.0, 0.3, 0.15), 0.1, emit=(1.0, 0.25, 0.1), es=5),
    orbe_v=mat("OrbeViolet", (0.7, 0.35, 1.0), 0.1, emit=(0.6, 0.3, 1.0), es=5),
    oeuf=mat("OeufBraise", (0.95, 0.35, 0.1), 0.35, c2=(0.5, 0.08, 0.05), scale=5, bump=0.2),
    feuille=mat("Feuillage", (0.12, 0.45, 0.1), 0.8, c2=(0.28, 0.62, 0.12), scale=1.0),
    ecorce=mat("Ecorce", (0.32, 0.17, 0.08), 0.9, c2=(0.2, 0.1, 0.05), scale=3, bump=0.5),
    sable=mat("Sable", (0.86, 0.72, 0.48), 0.95, c2=(0.75, 0.6, 0.38), scale=2),
    fl_r=mat("FleurRouge", (0.95, 0.12, 0.1), 0.6),
    fl_j=mat("FleurJaune", (1.0, 0.8, 0.1), 0.6),
)

C = (0.0, 4.0)  # creuset
RD = {4: 8.0, 6: 7.5, 8: 7.0}[SLOTS]
DSC = {4: 0.8, 6: 0.74, 8: 0.68}[SLOTS]
DENS = {4: [(-16, 42, "b"), (16, 42, "b"), (-42, 14, "g"), (42, 14, "d")],
        6: [(-20, 42, "b"), (20, 42, "b"), (-42, 24, "g"), (42, 24, "d"), (-42, 0, "g"), (42, 0, "d")],
        8: [(-33, 42, "b"), (-11, 42, "b"), (11, 42, "b"), (33, 42, "b"), (-42, 22, "g"), (42, 22, "d"),
            (-42, 0, "g"), (42, 0, "d")]}[SLOTS]
INCUB = (-27.0, -30.0)
STATION = (-34.0, -72.0)  # Layout.Local.Entrainement
VENTE = (27.0, -34.0)
items = []

B.ground(M["prairie"], M["cour"], "carre", 0.3)


# ---------------------------------------------------------------- remparts
def wall(x1, z1, x2, z2, h=7.0, th=3.0):
    L = math.hypot(x2 - x1, z2 - z1)
    yaw = math.atan2(-(z2 - z1), x2 - x1)
    cx, cz = (x1 + x2) / 2, (z1 + z2) / 2
    o = [box("mur", (L, th, h), (0, 0, h / 2), M["mur"], bev=0.15),
         box("socle", (L, th + 0.8, 1.2), (0, 0, 0.6), M["mur_s"])]
    n = int(L / 3.2)
    for k in range(n):
        if k % 2 == 0:
            o.append(box("merlon", (1.9, th + 0.2, 1.6), (-L / 2 + 1.3 + k * (L - 2.6) / max(n - 1, 1), 0, h + 0.8), M["mur"], bev=0.12))
    return parent(o, "Rempart", P(cx, 0.3, cz), yaw)


def tour(x, z, h=15.0, r=5.0):
    o = [cyl("tour", r, h, (0, 0, 0), M["mur"], seg=12),
         cyl("anneau", r + 0.6, 1.0, (0, 0, h - 1.0), M["mur_s"], seg=12),
         cyl("toit", r + 1.2, 7.5, (0, 0, h), M["toit"], seg=12, r2=0.2),
         ico("pointe", 0.6, (0, 0, h + 7.8), M["or_"], sub=1),
         box("fente", (0.5, 0.3, 2.2), (0, -r, h * 0.6), M["fer"])]
    parent(o, "Tour", P(x, 0.3, z), 0)
    banner("Banniere", P(x, 0.3, z), h + 10, M["fer"], M["rouge"], M["or_"], 0.4)


def remparts():
    E = 52.0
    wall(-E, E, E, E)
    wall(-E, -E, -E, E)
    wall(E, -E, E, E)
    wall(-E, -E, -26, -E)
    wall(26, -E, E, -E)
    for x in (-50.5, 50.5):  # tours d'angle contenues dans la parcelle (bord à 55)
        for z in (-50.5, 50.5):
            tour(x, z, r=4.5)
    # porte : deux tours carrées et un portique haut (ouverture 44 conservée, `Layout.GateHalf` = 22)
    o = []
    for s in (-1, 1):
        o += [box("tourporte", (6, 6, 14), (s * 25, 0, 7), M["mur"], bev=0.2),
              box("couronne", (7, 7, 1.4), (s * 25, 0, 14.4), M["mur_s"], bev=0.1),
              cyl("corne", 0.9, 4.5, (s * 25 + s * 1.5, -1.5, 15), M["or_"], seg=8, r2=0.1, rot=(0.5, -s * 0.5, 0))]
        for k in range(4):
            o.append(box("merlon", (1.4, 1.4, 1.4), (s * 25 + (k % 2 - 0.5) * 4.5, (k // 2 - 0.5) * 4.5, 15.8), M["mur"]))
    o.append(box("poutre", (46, 1.6, 1.8), (0, 0, 17.5), M["bois"], bev=0.1))
    o.append(tube("chaine", [(-22 + k * 2.2, -0.9, 16.6 - 1.4 * math.sin(math.pi * k / 20)) for k in range(21)], 0.18, M["fer"], seg=5))
    o.append(cyl("bouclier", 3.2, 0.6, (0, -1.0, 17.5), M["rouge"], seg=6, rot=(math.pi / 2, 0, 0)))
    o.append(torus("bord", 3.2, 0.3, (0, -1.4, 17.5), M["or_"], rot=(math.pi / 2, 0, 0), seg=6, sseg=4, smooth=False))
    o.append(ico("embleme", 1.3, (0, -1.6, 17.5), M["or_"], sub=0, scale=(1, 0.4, 1.4)))
    for s in (-1, 1):
        o.append(box("etendard", (3.5, 0.2, 9), (s * 10, -1.2, 12), M["rouge"]))
        o.append(box("liseré", (3.7, 0.25, 0.5), (s * 10, -1.3, 16.3), M["or_"]))
        o.append(box("pointe", (2.0, 0.2, 2.0), (s * 10, -1.2, 7.4), M["rouge"], rot=(0, math.pi / 4, 0)))
    parent(o, "Porte", P(0, 0.3, -52), 0)
    items.append(dict(type="entree", x=0, z=-55, r=22))
    for x, z, yw in ((-E + 2, -20, -math.pi / 2), (E - 2, -20, math.pi / 2), (-E + 2, 36, -math.pi / 2), (E - 2, 36, math.pi / 2)):
        o = [box("support", (0.4, 1.2, 0.4), (0, 0.6, 0), M["fer"]),
             cyl("torche", 0.35, 1.6, (0, 1.2, 0), M["bois"], seg=6, r2=0.5),
             ico("flamme", 0.6, (0, 1.2, 2.0), M["feu"], sub=1, scale=(1, 1, 1.6))]
        parent(o, "Torche", P(x, 6, z), yw)


remparts()


# ---------------------------------------------------------------- tanière voûtée dans le rempart
def taniere(i, x, z, side):
    W, D, H = RD * 2 + 2, RD * 1.5 + 2, RD * 1.35 + 3
    o = [box("estrade", (W - 1, D, 0.9), (0, -0.5, 0.45), M["dalle"], bev=0.15),
         ico("litpaille", RD * 0.72, (0, 0, 1.0), M["paille"], sub=2, scale=(1.1, 0.9, 0.22), jitter=0.1)]
    for s in (-1, 1):
        o.append(box("jambage", (1.8, D, H), (s * (W / 2), -0.5, H / 2), M["mur"], bev=0.15))
        # brasero de fer devant chaque jambage
        bx, by = s * (W / 2 + 0.6), D / 2 + 1.4
        o.append(cyl("trepied", 0.2, 3.0, (bx, by, 0), M["fer"], seg=5))
        o.append(cyl("coupe", 1.1, 0.9, (bx, by, 3.0), M["fer"], seg=8, r2=0.6, rot=(math.pi, 0, 0)))
        o.append(ico("flamme", 0.8, (bx, by, 3.6), M["feu"], sub=1, scale=(1, 1, 1.7)))
    o.append(box("fond", (W, 1.6, H), (0, -D / 2 - 0.3, H / 2), M["mur_s"]))
    arc = B.arc_pts((0, D / 2 - 0.4, H - W / 2 + 0.6), 0, math.pi, W / 2, 14)
    o.append(tube("arc", arc, 0.85, M["mur"], seg=6))
    o.append(box("voute", (W + 1.5, D + 0.5, 1.4), (0, -0.4, H + 0.9), M["mur"], bev=0.15))
    for s in (-1, 1):  # toit à deux pans et cornes dorées
        o.append(box("toit", (W / 2 + 1.6, D + 2.0, 0.7), (s * (W / 4 + 0.2), -0.4, H + 2.4), M["toit"], rot=(0, s * 0.42, 0)))
        o.append(cyl("corne", 0.7, 3.6, (s * (W / 2 + 0.4), D / 2, H + 1.4), M["or_"], seg=7, r2=0.08, rot=(-0.5, s * 0.7, 0)))
    o.append(ico("cle", 0.9, (0, D / 2 - 0.2, H + 0.6), M["or_"], sub=0, scale=(0.8, 0.5, 1.2)))
    o.append(cyl("bouclier", 1.8, 0.4, (0, D / 2 + 1.3, H + 2.2), M["rouge"], seg=6, rot=(math.pi / 2, 0, 0)))
    o.append(torus("bordb", 1.8, 0.22, (0, D / 2 + 1.5, H + 2.2), M["or_"], rot=(math.pi / 2, 0, 0), seg=6, sseg=4, smooth=False))
    o.append(box("grille", (W - 2, 0.2, 0.6), (0, D / 2 - 0.5, H - W / 2 + 0.2), M["fer"]))
    face = {"b": (x, z - 10), "g": (x + 10, z), "d": (x - 10, z)}[side]
    parent(o, f"Taniere{i}", P(x, 0.3, z), yaw_to((x, z), face))
    B.dragon_at(x, z, 1.4, face if side != "b" else (x * 0.6, 0), DSC, "Repos", (i * 11) % 30)
    items.append(dict(type="taniere", n=i, x=x, z=z, r=RD))


for i, (x, z, sd) in enumerate(DENS, 1):
    taniere(i, x, z, sd)


# ---------------------------------------------------------------- creuset-brasier (collecteur d'orbes)
def creuset():
    o = [cyl("marche1", 10, 0.6, (0, 0, 0), M["mur_s"], seg=8),
         cyl("marche2", 8.4, 0.6, (0, 0, 0.6), M["dalle"], seg=8),
         cyl("braises", 5.5, 0.3, (0, 0, 1.2), M["braise"], seg=8)]
    for k in range(4):  # pattes de dragon en or martelé
        a = math.pi / 4 + k * math.pi / 2
        c, s = math.cos(a), math.sin(a)
        pts = [(c * 6.5, s * 6.5, 1.2), (c * 6.8, s * 6.8, 3.0), (c * 5.6, s * 5.6, 5.0), (c * 4.2, s * 4.2, 6.2)]
        o.append(tube("patte", pts, 0.9, M["or_"], r_end=0.55))
        for g in (-0.35, 0, 0.35):
            o.append(cyl("griffe", 0.35, 1.4, (math.cos(a + g) * 7.4, math.sin(a + g) * 7.4, 1.2), M["fer"], seg=5, r2=0.05,
                         rot=(math.sin(a + g) * -1.0, math.cos(a + g) * 1.0, 0)))
    bowl = uvs("coupe", 5.0, (0, 0, 8.6), M["or_"], scale=(1, 1, 0.62), seg=16, rings=10, smooth=False)
    o.append(bowl)
    o.append(torus("levre", 5.0, 0.5, (0, 0, 9.3), M["or_"], seg=16, sseg=6, smooth=False))
    o.append(cyl("fonte", 4.6, 0.3, (0, 0, 9.0), M["fonte"], seg=16))
    om = [M["orbe_o"], M["orbe_r"], M["orbe_v"]]
    for k in range(8):
        a = k * 2.2
        o.append(orb((math.cos(a) * (0.6 + k * 0.4), math.sin(a) * (0.6 + k * 0.4), 9.8 + (k % 3) * 0.5), 0.8, om[k % 3]))
    for k in range(5):
        o.append(ico("flamme", 0.7, (R.uniform(-3, 3), R.uniform(-3, 3), 10.4 + R.uniform(0, 1.5)), M["feu"], sub=1, scale=(1, 1, 1.8)))
    for k in range(4):  # poteaux et chaînes
        a = k * math.pi / 2
        px, py = math.cos(a) * 9.2, math.sin(a) * 9.2
        o.append(box("poteau", (1.0, 1.0, 9), (px, py, 4.5), M["fer"]))
        o.append(ico("tete", 0.7, (px, py, 9.3), M["or_"], sub=0))
        o.append(tube("chaine", [(px, py, 8.8), (px * 0.8, py * 0.8, 8.2), (px * 0.58, py * 0.58, 9.2)], 0.14, M["fer"], seg=5))
    parent(o, "Creuset", P(C[0], 0.3, C[1]), 0)
    items.append(dict(type="collecteur", x=C[0], z=C[1], r=10))


creuset()


# ---------------------------------------------------------------- couveuse de forge (incubateur)
def incubateur():
    x, z = INCUB
    o = [box("foyer", (8, 6, 1.6), (0, 0, 0.8), M["mur"], bev=0.2),
         box("braises", (6.4, 4.4, 0.3), (0, 0, 1.65), M["braise"]),
         uvs("oeuf", 1.1, (0, 0, 3.4), M["oeuf"], scale=(1.3, 1.3, 1.75))]
    for k in range(6):  # cage de fer forgé en dôme
        a = k * math.pi / 6
        pts = [(2.9 * math.cos(a) * math.cos(t), 2.9 * math.sin(a) * math.cos(t), 1.8 + 4.4 * math.sin(t))
               for t in [math.pi * j / 12 for j in range(13)]]
        o.append(tube("barreau", pts, 0.14, M["fer"], seg=5))
    o.append(torus("cerclage", 2.9, 0.2, (0, 0, 1.9), M["or_"], seg=16, sseg=5))
    o.append(ico("pommeau", 0.5, (0, 0, 6.3), M["or_"], sub=1))
    o.append(box("hotte", (4, 4, 0.6), (0, -1.6, 8.4), M["fer"]))
    o.append(cyl("cheminee", 0.9, 4.0, (0, -1.6, 8.6), M["mur_s"], seg=8))
    for s in (-1, 1):
        o.append(box("montant", (0.6, 0.6, 8.4), (s * 1.8, -3.0, 4.2), M["bois"]))
    o.append(box("enclume", (2.2, 1.0, 1.0), (5.6, 1.5, 1.8), M["fer"], bev=0.1))
    o.append(box("billot", (1.4, 1.4, 1.3), (5.6, 1.5, 0.65), M["bois"]))
    o.append(box("soufflet", (1.8, 2.6, 0.7), (-5.5, 0.5, 0.6), M["bois"], rot=(0, 0.2, 0)))
    parent(o, "CouveuseForge", P(x, 0.3, z), yaw_to(INCUB, (0, -40)))
    items.append(dict(type="incubateur", x=x, z=z, r=5))


incubateur()


# ---------------------------------------------------------------- cour d'armes (station de Force, existante)
def station():
    x, z = STATION
    o = [box("estrade", (12, 10, 0.5), (0, 0, 0.25), M["dalle"], bev=0.15),
         box("sable", (10, 8, 0.52), (0, 0, 0.27), M["sable"])]
    for s in (-1, 1):
        o.append(box("montant", (0.9, 0.9, 6.5), (s * 4, 2.6, 3.25), M["bois"], bev=0.08))
        o.append(cyl("disque", 1.4, 0.7, (s * 2.6, 2.6, 5.2), M["fer"], seg=12, rot=(0, math.pi / 2, 0)))
        o.append(cyl("disque2", 1.0, 0.6, (s * 1.9, 2.6, 5.2), M["fer"], seg=12, rot=(0, math.pi / 2, 0)))
    o.append(cyl("barre", 0.22, 9.4, (-4.7, 2.6, 5.2), M["fer"], seg=6, rot=(0, math.pi / 2, 0)))
    o.append(cyl("mannequin", 0.25, 4.0, (-3.5, -2.5, 0.5), M["bois"], seg=6))
    o.append(box("bras", (3.2, 0.4, 0.4), (-3.5, -2.5, 3.6), M["bois"]))
    o.append(uvs("sac", 0.9, (-3.5, -2.5, 3.2), M["paille"], scale=(1, 1, 1.5)))
    for k in range(3):
        o.append(cyl("poids", 0.9 - k * 0.2, 0.7, (3.5 - k * 1.3, -3.0, 0.5), M["fer"], seg=10))
    parent(o, "CourDArmes", P(x, 0.0, z), yaw_to(STATION, (0, -45)))
    banner("BanniereForce", P(x + 6.5, 0.0, z + 3), 9, M["fer"], M["rouge"], M["or_"], 0.6)
    items.append(dict(type="station", x=x, z=z, r=6.5))


station()


# ---------------------------------------------------------------- comptoir de vente
def vente():
    x, z = VENTE
    o = [box("comptoir", (7, 2.4, 2.6), (0, 0, 1.3), M["bois"], bev=0.2),
         box("plateau", (7.4, 2.8, 0.3), (0, 0, 2.7), M["or_"])]
    for s in (-1, 1):
        o.append(box("poteau", (0.5, 0.5, 6.5), (s * 3.4, -1.0, 3.25), M["bois"]))
    o.append(box("auvent", (8.4, 4.2, 0.4), (0, 0.2, 6.6), M["rouge"], rot=(0.3, 0, 0)))
    o.append(box("frange", (8.4, 0.2, 0.6), (0, 2.2, 5.9), M["or_"], rot=(0.3, 0, 0)))
    o.append(cyl("balance", 0.15, 2.0, (2, 0, 2.85), M["or_"], seg=5))
    o.append(box("fleau", (2.4, 0.15, 0.15), (2, 0, 4.8), M["or_"]))
    for k in range(3):
        o.append(orb((-2.4 + k * 1.6, 0.3, 3.4), 0.6, [M["orbe_o"], M["orbe_r"], M["orbe_v"]][k]))
    o.append(box("caisse", (1.8, 1.8, 1.8), (4.6, 0.6, 0.9), M["bois"], bev=0.1))
    o.append(box("caisse2", (1.4, 1.4, 1.4), (4.4, 0.4, 2.5), M["bois"], bev=0.1, rot=(0, 0, 0.4)))
    parent(o, "ComptoirVente", P(x, 0.3, z), yaw_to(VENTE, (0, -60)))
    items.append(dict(type="vente", x=x, z=z, r=4))


vente()

# ---------------------------------------------------------------- statue, chemins, jardinières, vie
if SLOTS < 8:
    o = [box("socle", (7, 6, 3), (0, 0, 1.5), M["mur"], bev=0.2), box("plinthe", (7.6, 6.6, 0.6), (0, 0, 3.2), M["or_"])]
    parent(o, "SocleStatue", P(0, 0.3, 45), 0)
    st = B.dragon_at(0, 45, 3.8, (0, 0), 0.95, "Rugissement", 18)
    if st:
        or_mat = M["or_"]
        for ch in B.LAST_OBJS:
            if ch.type == "MESH":
                ch.data.materials.clear()
                ch.data.materials.append(or_mat)
path([(0, -56), (0, -8)], 7, M["dalle"], sz=(1.1, 1.5))
path([(0, -88), (0, -56)], 6, M["dalle"], sz=(1.1, 1.5))
path([(-6, -42), (-23, -33)], 3, M["dalle"])
path([(-8, -58), (-29, -67)], 3, M["dalle"])
path([(6, -36), (22, -35)], 3, M["dalle"])
for x, z, sd in DENS:
    d = B.Vector((x - C[0], z - C[1])).normalized()
    path([(C[0] + d.x * 11.5, C[1] + d.y * 11.5), (x - d.x * (RD + 3), z - d.y * (RD + 3))], 2.5, M["dalle"])
for x, z in ((-44, -40), (44, -40), (-20, -46), (20, -46)):  # jardinières de pierre fleuries
    box("jardiniere", (6, 2.4, 1.4), P(x, 0.7, z), M["mur"], bev=0.15)
    box("terre", (5.4, 1.8, 0.2), P(x, 1.4, z), M["herbe"])
    for k in range(6):
        ico("fleur", 0.55, P(x - 2.3 + k * 0.9, 1.9, z + R.uniform(-0.4, 0.4)), R.choice([M["fl_r"], M["fl_j"]]), sub=1)
for x, z in ((-75, -20), (78, -30), (-82, 40), (82, 35), (-70, -95), (72, -100), (0, 80), (-40, 80), (45, 82), (-78, -60), (80, -62)):
    tree("vill", P(x, 0, z), R.uniform(12, 17), M["ecorce"], M["feuille"])
for x, z, rr in ((-20, -14, 5), (22, -12, 6), (-30, 34, 4), (30, 34, 4)):  # pelouses dans la cour
    cyl("pelouse", rr, 0.35, P(x, 0.05, z), M["herbe"], seg=10)
    B.flowers(x, z, rr * 0.8, 6, [M["fl_r"], M["fl_j"]], 0.3)
for x, z in ((-14, -26), (17, -22), (-38, -14), (38, -16)):  # tonneaux et caisses
    for k in range(3):
        cyl("tonneau", 0.9, 1.8, P(x + k * 1.9, 0.3, z + (k % 2) * 1.2), M["bois"], seg=10)
    box("caisse", (1.6, 1.6, 1.6), P(x + 1, 1.1, z - 1.8), M["bois"], bev=0.1)
for x in (-12, 12):  # râteliers d'armes près du creuset
    box("ratelier", (4, 0.6, 0.4), P(x, 3.0, -10), M["bois"])
    for k in range(4):
        cyl("lance", 0.12, 5, P(x - 1.5 + k, 0.3, -10.3), M["bois"], seg=5)
        cyl("fer", 0.3, 0.9, P(x - 1.5 + k, 5.3, -10.3), M["fer"], seg=4, r2=0.02)
B.lizard_at(3.5, -22, VENTE, M["orbe_o"])
B.lizard_at(-3.5, -14, C)

B.sky_and_sun(scene, warm=1.0)
B.standard_renders(scene, "forteresse", SLOTS, OUT, FAST, items, P(62, 60, -118), P(-4, 0, -10))
print("[bases_v3] forteresse terminée", SLOTS)
