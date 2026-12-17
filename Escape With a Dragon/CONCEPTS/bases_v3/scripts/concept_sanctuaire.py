# Concept 1 — SANCTUAIRE ENCHANTÉ : clairière sacrée ceinte d'arbres, tanières-grottes moussues en couronne autour d'un
# puits de lune (collecteur magique), nid de racines (incubateur), cercle de menhirs (station de Force).
# "C:/Program Files/Blender Foundation/Blender 4.5/blender.exe" -b -P concept_sanctuaire.py -- 6 ../rendus
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib_bases as B
from lib_bases import P, mat, box, cyl, ico, uvs, torus, tube, rock, tree, bush, path, orb, parent, yaw_to

SLOTS, OUT, FAST = B.args()
scene = B.reset()
R = B.rnd

M = dict(
    herbe=mat("Herbe", (0.16, 0.5, 0.08), 0.9, c2=(0.32, 0.7, 0.12), scale=0.06, bump=0.1),
    prairie=mat("Prairie", (0.14, 0.42, 0.08), 0.9, c2=(0.25, 0.55, 0.1), scale=0.03, bump=0.1),
    mousse=mat("Mousse", (0.1, 0.42, 0.1), 0.9, c2=(0.3, 0.62, 0.12), scale=1.2),
    pierre=mat("PierreMousse", (0.42, 0.42, 0.5), 0.85, c2=(0.3, 0.45, 0.3), scale=0.8, bump=0.4),
    pierre_c=mat("PierreClaire", (0.55, 0.52, 0.5), 0.8, c2=(0.42, 0.4, 0.4), scale=1.5, bump=0.3),
    dalle=mat("DalleChemin", (0.56, 0.48, 0.4), 0.8, c2=(0.42, 0.36, 0.3), scale=2, bump=0.3),
    ecorce=mat("Ecorce", (0.32, 0.17, 0.08), 0.9, c2=(0.2, 0.1, 0.05), scale=3, bump=0.5),
    feuille=mat("Feuillage", (0.12, 0.48, 0.1), 0.8, c2=(0.3, 0.68, 0.12), scale=1.0),
    feuille2=mat("FeuillageSombre", (0.05, 0.3, 0.12), 0.8, c2=(0.12, 0.45, 0.2), scale=1.0),
    rose=mat("FleursCerisier", (1.0, 0.34, 0.6), 0.8, c2=(1.0, 0.6, 0.78), scale=1.0),
    paille=mat("Paille", (0.85, 0.62, 0.22), 0.9, c2=(0.6, 0.4, 0.12), scale=4, bump=0.5),
    eau=mat("EauDeLune", (0.3, 0.9, 1.0), 0.05, emit=(0.2, 0.8, 1.0), es=0.7),
    rune=mat("RuneCyan", (0.3, 0.95, 1.0), 0.2, emit=(0.25, 0.9, 1.0), es=6),
    runeor=mat("RuneOr", (1.0, 0.75, 0.2), 0.2, emit=(1.0, 0.65, 0.15), es=5),
    cristal=mat("CristalViolet", (0.6, 0.25, 1.0), 0.1, emit=(0.55, 0.2, 1.0), es=4),
    orbe_v=mat("OrbeViolet", (0.7, 0.35, 1.0), 0.1, emit=(0.6, 0.3, 1.0), es=5),
    orbe_c=mat("OrbeCyan", (0.3, 0.9, 1.0), 0.1, emit=(0.2, 0.85, 1.0), es=5),
    orbe_o=mat("OrbeOr", (1.0, 0.75, 0.2), 0.1, emit=(1.0, 0.7, 0.15), es=5),
    champi=mat("ChampiLumi", (0.35, 0.95, 0.9), 0.3, emit=(0.2, 0.9, 0.85), es=3),
    champi_r=mat("ChampiRouge", (0.9, 0.12, 0.1), 0.5),
    blanc=mat("Blanc", (0.95, 0.93, 0.88), 0.6),
    bois=mat("Bois", (0.5, 0.28, 0.1), 0.7, c2=(0.35, 0.18, 0.06), scale=4),
    oeuf=mat("OeufBraise", (1.0, 0.5, 0.12), 0.35, c2=(0.9, 0.2, 0.08), scale=5, bump=0.2),
    lanterne=mat("Lanterne", (1.0, 0.8, 0.4), 0.3, emit=(1.0, 0.7, 0.3), es=8),
    fl_j=mat("FleurJaune", (1.0, 0.82, 0.1), 0.6),
    fl_v=mat("FleurViolette", (0.62, 0.25, 1.0), 0.6),
    fl_b=mat("FleurBleue", (0.25, 0.6, 1.0), 0.6),
    fl_r=mat("FleurRose", (1.0, 0.4, 0.65), 0.6),
)

C = (0.0, 4.0)  # puits de lune
RING = 32.0
ANG = {4: [25, 68, 112, 155], 6: [8, 41, 73, 107, 139, 172], 8: [-14, 14, 42, 70, 110, 138, 166, 194]}[SLOTS]
RD = {4: 9.0, 6: 7.5, 8: 6.6}[SLOTS]
DSC = {4: 0.82, 6: 0.72, 8: 0.64}[SLOTS]
DENS = [(C[0] + RING * math.cos(math.radians(a)), C[1] + RING * math.sin(math.radians(a))) for a in ANG]
INCUB = (-31.0, -30.0)
STATION = (-34.0, -72.0)  # Layout.Local.Entrainement
VENTE = (27.0, -36.0)
items = []

B.ground(M["prairie"], M["herbe"], "rond", 0.3)


# ---------------------------------------------------------------- tanière-grotte moussue
def taniere(i, x, z):
    o = []
    rd = RD
    o.append(cyl("lit", rd, 0.6, (0, 0, 0.2), M["mousse"], seg=12))
    o.append(torus("nid", rd * 0.62, 0.75, (0, 0, 0.9), M["paille"], seg=18, sseg=6, smooth=False))
    for k in range(9):  # fer à cheval de rochers à l'arrière (avant = +Y)
        a = math.radians(195 + k * 150 / 8)
        rr = rd * 1.05
        h = 2.0 + 2.6 * math.sin(math.radians(k * 180 / 8))
        o.append(rock("roc", (math.cos(a) * rr, math.sin(a) * rr, 0.8), rd * 0.34, M["pierre"], sq=h / (rd * 0.34)))
        if 2 <= k <= 6:
            o.append(rock("roc2", (math.cos(a) * rr * 0.95, math.sin(a) * rr * 0.95, h * 1.45), rd * 0.24, M["pierre"], sq=0.9))
    # arche de racines au-dessus de l'entrée, mousse et lierre
    arc = B.arc_pts((0, -rd * 0.15, 0.3), 0.0, math.pi, rd * 0.98, 14)
    o.append(tube("racine", arc, 0.65, M["ecorce"], r_end=0.45))
    for k in (3, 7, 11):
        o.append(ico("lierre", 1.0, tuple(arc[k] + B.Vector((0, 0, 0.4))), M["feuille"], sub=1, jitter=0.2))
    o.append(ico("toitmousse", rd * 0.55, (0, -rd * 0.85, rd * 0.62), M["mousse"], sub=1, scale=(1.4, 0.7, 0.45), jitter=0.15))
    for sgn in (-1, 1):  # champignons lumineux
        for k in range(3):
            px, py = sgn * (rd * 0.8 + k * 0.6), rd * 0.35 - k * 0.9
            hh = 1.2 - k * 0.3
            o.append(cyl("pied", 0.18, hh, (px, py, 0.5), M["blanc"], seg=6))
            o.append(ico("chapeau", 0.6 - k * 0.12, (px, py, 0.5 + hh), M["champi"], sub=1, scale=(1, 1, 0.45)))
    o.append(ico("eclat", 0.6, (rd * 0.7, -rd * 0.55, 1.6), M["cristal"], sub=0, scale=(0.8, 0.8, 2.6), rot=(0.2, 0.3, 0)))
    o.append(ico("eclat", 0.45, (rd * 0.85, -rd * 0.35, 1.2), M["cristal"], sub=0, scale=(0.8, 0.8, 2.2), rot=(-0.3, 0.2, 0)))
    parent(o, f"Taniere{i}", P(x, 0.3, z), yaw_to((x, z), C))
    B.dragon_at(x, z, 1.3, C, DSC, "Repos", (i * 9) % 30)
    items.append(dict(type="taniere", n=i, x=x, z=z, r=rd))


for i, (x, z) in enumerate(DENS, 1):
    taniere(i, x, z)


# ---------------------------------------------------------------- puits de lune (collecteur d'orbes)
def puits():
    o = [cyl("socle", 10.5, 0.5, (0, 0, 0), M["pierre_c"], seg=20),
         cyl("margelle", 6.8, 2.0, (0, 0, 0.3), M["pierre"], seg=16),
         cyl("eau", 6.0, 2.05, (0, 0, 0.35), M["eau"], seg=16),
         torus("rebord", 6.6, 0.6, (0, 0, 2.3), M["pierre_c"], seg=20, sseg=6, smooth=False)]
    for k in range(7):  # menhirs runiques, ouverts vers l'avant
        a = math.radians(-90 + 25 + k * (360 - 50) / 6)
        px, py = math.cos(a) * 9.4, math.sin(a) * 9.4
        h = 5.5 + (k % 2) * 1.6
        st = box("menhir", (1.8, 1.2, h), (px, py, h / 2), M["pierre_c"], rot=(0, 0, a + math.pi / 2), bev=0.25)
        o.append(st)
        o.append(box("rune", (0.6, 0.12, h * 0.55), (px * 0.93, py * 0.93, h * 0.5), M["rune"], rot=(0, 0, a + math.pi / 2)))
        o.append(ico("mousse", 0.9, (px, py, h), M["mousse"], sub=1, scale=(1.2, 1, 0.5)))
    o.append(ico("cristal", 1.4, (0, 0, 10.5), M["cristal"], sub=0, scale=(1, 1, 2.6)))
    o.append(ico("cristal2", 0.7, (2.8, 1.2, 8.4), M["cristal"], sub=0, scale=(1, 1, 2.2), rot=(0.4, 0, 0)))
    o.append(ico("cristal3", 0.6, (-2.4, -1.8, 13.4), M["cristal"], sub=0, scale=(1, 1, 2.2), rot=(-0.4, 0.3, 0)))
    o.append(torus("halo", 3.4, 0.12, (0, 0, 10.5), M["rune"], rot=(0.35, 0.2, 0), seg=28, sseg=5))
    om = [M["orbe_v"], M["orbe_c"], M["orbe_o"]]
    for k in range(7):  # orbes recueillies, qui flottent sur l'eau
        a = k * 2.4
        o.append(orb((math.cos(a) * (1.2 + k * 0.5), math.sin(a) * (1.2 + k * 0.5), 2.9 + (k % 3) * 0.3), 0.75, om[k % 3]))
    for k in range(4):
        a = k * 1.6 + 0.5
        o.append(orb((math.cos(a) * 4.5, math.sin(a) * 4.5, 6 + k * 1.5), 0.55, om[k % 3]))
    parent(o, "PuitsDeLune", P(C[0], 0.3, C[1]), 0)
    items.append(dict(type="collecteur", x=C[0], z=C[1], r=10.5))


puits()


# ---------------------------------------------------------------- nid de racines (incubateur)
def incubateur():
    x, z = INCUB
    o = [cyl("socle", 4.2, 1.0, (0, 0, 0), M["pierre_c"], seg=10),
         torus("rune", 3.7, 0.12, (0, 0, 1.05), M["runeor"], seg=24, sseg=4),
         torus("nid", 2.2, 0.8, (0, 0, 1.6), M["paille"], seg=16, sseg=6, smooth=False),
         uvs("oeuf", 1.0, (0, 0, 3.0), M["oeuf"], scale=(1.35, 1.35, 1.8))]
    for a0 in (0.0, math.pi / 2):
        pts = [(math.cos(a0) * 3.6 * math.cos(t), math.sin(a0) * 3.6 * math.cos(t), 1.0 + 6.2 * math.sin(t))
               for t in [math.pi * k / 12 for k in range(13)]]
        o.append(tube("arche", pts, 0.45, M["ecorce"], r_end=0.3))
    o.append(cyl("chaine", 0.06, 1.2, (0, 0, 5.8), M["ecorce"], seg=4))
    o.append(cyl("lant", 0.55, 1.0, (0, 0, 4.9), M["lanterne"], seg=6, r2=0.35))
    o.append(ico("feuilles", 1.6, (0, 0, 7.4), M["feuille"], sub=1, scale=(1.3, 1.3, 0.6), jitter=0.2))
    for k in range(4):
        a = k * 1.57 + 0.6
        o.append(ico("chapeau", 0.5, (math.cos(a) * 4.6, math.sin(a) * 4.6, 0.9), M["champi"], sub=1, scale=(1, 1, 0.5)))
    parent(o, "NidDeRacines", P(x, 0.3, z), yaw_to(INCUB, (0, -40)))
    items.append(dict(type="incubateur", x=x, z=z, r=4.5))


incubateur()


# ---------------------------------------------------------------- cercle des menhirs (station de Force, existante)
def station():
    x, z = STATION
    o = [cyl("dalle", 6.5, 0.5, (0, 0, 0), M["pierre_c"], seg=14),
         torus("anneau", 5.8, 0.14, (0, 0, 0.55), M["runeor"], seg=28, sseg=4),
         cyl("sable", 4.8, 0.55, (0, 0, 0.02), M["dalle"], seg=14)]
    for s in (-1, 1):
        o.append(box("menhir", (1.6, 1.4, 7.5), (s * 4.0, 1.8, 3.75), M["pierre"], bev=0.25))
        o.append(box("rune", (0.12, 0.5, 4), (s * 3.15, 1.8, 3.8), M["runeor"]))
    o.append(cyl("tronc", 0.75, 9.2, (-4.6, 1.8, 5.6), M["ecorce"], seg=8, rot=(0, math.pi / 2, 0)))
    for k, rr in enumerate((1.6, 1.15, 0.8)):  # pierres de levage de trois tailles
        o.append(rock("poids", (-7.5 + k * 0.2, -2.5 + k * 2.2, rr * 0.6), rr, M["pierre"], sq=0.75))
    o.append(box("panneau", (2.6, 0.25, 1.6), (5.0, -4.2, 1.9), M["bois"], rot=(0.25, 0, 0)))
    o.append(cyl("piquet", 0.15, 1.6, (5.0, -4.0, 0), M["bois"], seg=5))
    parent(o, "CercleDesMenhirs", P(x, 0.0, z), yaw_to(STATION, (0, -45)))
    items.append(dict(type="station", x=x, z=z, r=6.5))


station()


# ---------------------------------------------------------------- comptoir de vente (champignon géant)
def vente():
    x, z = VENTE
    o = [box("comptoir", (6.5, 2.4, 2.6), (0, 0, 1.3), M["bois"], bev=0.2),
         cyl("pied", 0.9, 7, (0, -1.6, 0), M["blanc"], seg=10),
         ico("chapeau", 5.2, (0, -1.6, 7.0), M["champi_r"], sub=2, scale=(1, 1, 0.42))]
    for k in range(7):
        a = k * 0.9
        o.append(ico("point", 0.55, (math.cos(a) * 3.3, -1.6 + math.sin(a) * 3.3, 8.6), M["blanc"], sub=1, scale=(1, 1, 0.4)))
    for k in range(3):
        o.append(orb((-2 + k * 2, 0.3, 2.9), 0.6, [M["orbe_v"], M["orbe_c"], M["orbe_o"]][k]))
    o.append(box("caisse", (1.6, 1.6, 1.6), (4.3, 0.5, 0.8), M["bois"], bev=0.1))
    parent(o, "ComptoirVente", P(x, 0.3, z), yaw_to(VENTE, (0, -60)))
    items.append(dict(type="vente", x=x, z=z, r=4))


vente()


# ---------------------------------------------------------------- entrée : arche de racines, lisière d'arbres
def entree():
    o = []
    for s in (-1, 1):
        o.append(rock("pilier", (s * 23.5, 0, 2.5), 3.2, M["pierre"], sq=2.2))
        o.append(rock("pilier2", (s * 23.0, 0, 8.0), 2.4, M["pierre"], sq=1.6))
        o.append(ico("mousse", 2.2, (s * 23.0, 0, 11), M["mousse"], sub=1, scale=(1.2, 1.2, 0.5)))
    for dz, rr in ((0, 0.9), (0.6, 0.6)):
        pts = [(23 * math.cos(t), dz, 9 + 9 * math.sin(t)) for t in [math.pi * k / 20 for k in range(21)]]
        o.append(tube("racine", pts, rr, M["ecorce"]))
    for k in range(9):
        t = math.pi * (k + 0.5) / 9
        px, pz = 23 * math.cos(t), 9 + 9 * math.sin(t)
        o.append(ico("feuilles", 1.8, (px, 0, pz + 0.8), R.choice([M["feuille"], M["rose"]]), sub=1, jitter=0.2))
        if k in (2, 4, 6):
            o.append(cyl("fil", 0.05, 2.5, (px, 0, pz - 2.6), M["ecorce"], seg=4))
            o.append(cyl("lant", 0.6, 1.1, (px, 0, pz - 3.4), M["lanterne"], seg=6, r2=0.35))
    parent(o, "ArcheRacines", P(0, 0.3, -53), 0)
    items.append(dict(type="entree", x=0, z=-55, r=22))


entree()


def lisiere():
    n = 30
    for i in range(n):
        a = 2 * math.pi * i / n
        c, s = math.cos(a), math.sin(a)
        rr = 1.0 / ((abs(c) ** 4 + abs(s) ** 4) ** 0.25)
        x, z = c * 51 * rr, s * 51 * rr
        if z < -38 and abs(x) < 30:
            continue  # ouverture de l'entrée (GateHalf = 22) et dégagement
        h = R.uniform(13, 19)
        kind = "rose" if i % 3 == 0 else "vert"
        tree("arbre", P(x + R.uniform(-1.5, 1.5), 0.3, z + R.uniform(-1.5, 1.5)), h, M["ecorce"],
             M["rose"] if kind == "rose" else R.choice([M["feuille"], M["feuille2"]]), r=h * 0.42)
        bush("buisson", P(x * 0.93, 0.3, z * 0.93 + R.uniform(-3, 3)), 2.2, M["feuille"])
        if i % 2:
            rock("roc", P(x * 0.9 + R.uniform(-2, 2), 0.6, z * 0.9), R.uniform(1.2, 2.2), M["pierre"])
    # arbre-mère à l'arrière (repère visuel du sanctuaire)
    tree("ArbreMere", P(0, 0.3, 47), 30, M["ecorce"], M["rose"], r=12)
    for k in range(6):
        a = k * 1.05
        tube("racine", [P(math.cos(a) * 1.5, 1.5, 47 + math.sin(a) * 1.5), P(math.cos(a) * 5, 0.6, 47 + math.sin(a) * 5),
                        P(math.cos(a) * 7.5, 0.2, 47 + math.sin(a) * 7.5)], 0.9, M["ecorce"], r_end=0.3)
    # arbres du village hors parcelle (contexte)
    for x, z in ((-75, -20), (75, -30), (-80, 40), (82, 35), (-70, -95), (72, -100), (0, 78), (-40, 80), (45, 82)):
        tree("vill", P(x, 0, z), R.uniform(12, 17), M["ecorce"], R.choice([M["rose"], M["feuille"]]))


lisiere()

# ---------------------------------------------------------------- chemins et vie
flm = [M["fl_j"], M["fl_v"], M["fl_b"], M["fl_r"]]
path([(0, -56), (0, -9)], 6, M["dalle"])
path([(0, -88), (0, -56)], 6, M["dalle"])
path([(-6, -44), (-27, -33)], 3, M["dalle"])
path([(-8, -58), (-30, -67)], 3, M["dalle"])
path([(5, -36), (22, -36)], 3, M["dalle"])
for x, z in DENS:
    d = B.Vector((x - C[0], z - C[1])).normalized()
    path([(C[0] + d.x * 12, C[1] + d.y * 12), (x - d.x * (RD + 0.5), z - d.y * (RD + 0.5))], 2.5, M["dalle"])
for k in range(26):
    a, d = R.uniform(0, 6.28), R.uniform(14, 46)
    x, z = C[0] + math.cos(a) * d, C[1] + math.sin(a) * d
    if min(math.hypot(x - dx, z - dz) for dx, dz in DENS) > RD + 3 and abs(x) > 5:
        B.flowers(x, z, 2.5, 9, flm, 0.3)
# haie fleurie le long du bord avant (de part et d'autre de l'entrée)
for s_ in (-1, 1):
    for k in range(7):
        x = s_ * (30 + k * 3.8)
        bush("haie", P(x, 0.3, -52 + R.uniform(-0.8, 0.8)), 2.0, R.choice([M["feuille"], M["feuille2"]]))
        B.flowers(x, -49.5, 1.6, 4, flm, 0.3)
# bassin aux nénuphars et lucioles (vie de la clairière)
cyl("bassin", 6.5, 0.45, P(24, 0.0, -20), M["pierre_c"], seg=12)
cyl("bassin_eau", 5.6, 0.5, P(24, 0.05, -20), M["eau"], seg=12)
for k in range(4):
    a = k * 1.7
    cyl("nenuphar", 1.0, 0.12, P(24 + math.cos(a) * 3, 0.58, -20 + math.sin(a) * 3), M["feuille"], seg=7)
    ico("lotus", 0.35, P(24 + math.cos(a) * 3, 0.85, -20 + math.sin(a) * 3), M["fl_r"], sub=1)
for k in range(9):
    rock("bord", P(24 + math.cos(k * 0.7) * 6.6, 0.4, -20 + math.sin(k * 0.7) * 6.6), R.uniform(0.6, 1.1), M["pierre"])
for k in range(24):
    a, d = R.uniform(0, 6.28), R.uniform(8, 48)
    ico("luciole", 0.22, P(math.cos(a) * d, R.uniform(3, 9), math.sin(a) * d), M["lanterne"], sub=0)
B.lizard_at(3.5, -22, VENTE, M["orbe_v"])
B.lizard_at(-3.5, -14, C)

# lumière dorée de fin de matinée
B.sky_and_sun(scene, warm=1.0)
B.standard_renders(scene, "sanctuaire", SLOTS, OUT, FAST, items, P(62, 60, -118), P(-4, 0, -10))
print("[bases_v3] sanctuaire terminé", SLOTS)
