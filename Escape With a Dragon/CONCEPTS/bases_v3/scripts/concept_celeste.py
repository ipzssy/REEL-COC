# Concept 3 — ROYAUME CÉLESTE : jardin de marbre blanc et d'or bordé de nuages, tanières-pavillons sur terrasses surélevées,
# astrolabe solaire (collecteur), autel du soleil (incubateur), arène des vents (station de Force), îlots flottants au loin.
# "C:/Program Files/Blender Foundation/Blender 4.5/blender.exe" -b -P concept_celeste.py -- 6 ../rendus
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib_bases as B
from lib_bases import P, mat, box, cyl, ico, uvs, torus, tube, rock, tree, bush, path, orb, parent, yaw_to, banner

SLOTS, OUT, FAST = B.args()
scene = B.reset()
R = B.rnd

M = dict(
    prairie=mat("Prairie", (0.2, 0.55, 0.14), 0.9, c2=(0.3, 0.66, 0.18), scale=0.03, bump=0.1),
    herbe=mat("HerbeClaire", (0.3, 0.7, 0.2), 0.9, c2=(0.55, 0.88, 0.32), scale=0.12, bump=0.1),
    marbre=mat("Marbre", (0.96, 0.94, 0.9), 0.35, c2=(0.82, 0.84, 0.92), scale=1.5, bump=0.1),
    marbre_b=mat("MarbreBleu", (0.62, 0.76, 0.96), 0.35, c2=(0.5, 0.64, 0.9), scale=1.5, bump=0.1),
    or_=mat("OrMartele", (1.0, 0.74, 0.2), 0.28, metal=1.0, c2=(0.92, 0.58, 0.12), scale=8, bump=0.3),
    nuage=mat("Nuage", (1.0, 1.0, 1.0), 0.95, c2=(0.86, 0.9, 1.0), scale=0.8, bump=0.0),
    coussin=mat("Coussin", (0.4, 0.62, 1.0), 0.8, c2=(0.3, 0.48, 0.92), scale=3),
    rose=mat("TissuRose", (1.0, 0.55, 0.75), 0.8),
    bleu=mat("TissuBleu", (0.2, 0.45, 0.95), 0.8),
    soleil=mat("LumiereSolaire", (1.0, 0.92, 0.6), 0.1, emit=(1.0, 0.85, 0.45), es=6),
    eau=mat("EauDoree", (1.0, 0.85, 0.45), 0.05, emit=(1.0, 0.8, 0.35), es=1.0),
    cristal=mat("CristalCiel", (0.55, 0.85, 1.0), 0.05, emit=(0.4, 0.8, 1.0), es=3),
    faisceau=mat("Faisceau", (1.0, 0.92, 0.65), 0.1, emit=(1.0, 0.88, 0.55), es=2.0, alpha=0.25),
    orbe_o=mat("OrbeOr", (1.0, 0.78, 0.25), 0.1, emit=(1.0, 0.72, 0.2), es=5),
    orbe_c=mat("OrbeCiel", (0.45, 0.85, 1.0), 0.1, emit=(0.35, 0.8, 1.0), es=5),
    orbe_r=mat("OrbeRose", (1.0, 0.55, 0.85), 0.1, emit=(1.0, 0.45, 0.8), es=5),
    oeuf=mat("OeufCeleste", (0.65, 0.85, 1.0), 0.3, c2=(1.0, 0.95, 0.75), scale=5, bump=0.2),
    roc=mat("RocIlot", (0.55, 0.45, 0.42), 0.9, c2=(0.4, 0.32, 0.3), scale=1, bump=0.4),
    feuille=mat("Feuillage", (0.2, 0.6, 0.18), 0.8, c2=(0.35, 0.75, 0.2), scale=1.0),
    rose_arbre=mat("FleursCerisier", (1.0, 0.6, 0.78), 0.8, c2=(1.0, 0.78, 0.88), scale=1.0),
    ecorce=mat("Ecorce", (0.45, 0.3, 0.2), 0.9, c2=(0.3, 0.2, 0.14), scale=3, bump=0.5),
    cascade=mat("Cascade", (0.6, 0.88, 1.0), 0.1, emit=(0.5, 0.8, 1.0), es=0.6, alpha=0.75),
    fl_b=mat("FleurBleue", (0.35, 0.6, 1.0), 0.6),
    fl_j=mat("FleurJaune", (1.0, 0.85, 0.2), 0.6),
    fl_r=mat("FleurRose", (1.0, 0.5, 0.75), 0.6),
    fl_w=mat("FleurBlanche", (1.0, 1.0, 1.0), 0.6),
)

C = (0.0, 2.0)  # astrolabe
DENS = {4: [(-33, 38, 3.0), (-11, 40, 3.5), (11, 40, 3.5), (33, 38, 3.0)],
        6: [(-33, 40, 4.0), (-11, 42, 4.5), (11, 42, 4.5), (33, 40, 4.0), (-42, 10, 2.5), (42, 10, 2.5)],
        8: [(-33, 42, 5.0), (-11, 44, 5.5), (11, 44, 5.5), (33, 42, 5.0), (-43, 18, 3.5), (43, 18, 3.5),
            (-43, -6, 2.0), (43, -6, 2.0)]}[SLOTS]
RD = {4: 8.5, 6: 8.0, 8: 7.2}[SLOTS]
DSC = {4: 0.82, 6: 0.76, 8: 0.68}[SLOTS]
INCUB = (-28.0, -30.0)
STATION = (-34.0, -72.0)  # Layout.Local.Entrainement
VENTE = (27.0, -34.0)
items = []

B.ground(M["prairie"], M["herbe"], "rond", 0.3)
cyl("Esplanade", 17, 0.4, P(C[0], 0.05, C[1]), M["marbre"], seg=24)
torus("EsplanadeOr", 17, 0.35, P(C[0], 0.45, C[1]), M["or_"], seg=32, sseg=5)


def nuage(x, y, z, r, n=5):
    for k in range(n):
        ico("nuage", r * R.uniform(0.6, 1.0), P(x + R.uniform(-r, r) * 0.9, y + R.uniform(0, r * 0.4), z + R.uniform(-r, r) * 0.5),
            M["nuage"], sub=2, scale=(1, 1, 0.7), smooth=True)


# ---------------------------------------------------------------- tanière-pavillon sur terrasse
def taniere(i, x, z, h):
    rd = RD
    face = (C[0] + (x - C[0]) * 0.2, C[1] + (z - C[1]) * 0.2)
    o = [cyl("terrasse", rd, h, (0, 0, 0), M["marbre"], seg=16),
         torus("rebord", rd, 0.35, (0, 0, h), M["or_"], seg=24, sseg=5),
         cyl("bandeau", rd + 0.15, 0.6, (0, 0, h * 0.45), M["marbre_b"], seg=16),
         uvs("coussin", rd * 0.62, (0, 0, h + 0.2), M["coussin"], scale=(1, 1, 0.22), seg=16, rings=8)]
    for k in range(5):  # colonnade à l'arrière (avant = +Y)
        a = math.radians(200 + k * 35)
        px, py = math.cos(a) * (rd - 0.9), math.sin(a) * (rd - 0.9)
        o.append(cyl("colonne", 0.5, rd * 1.25, (px, py, h), M["marbre"], seg=8))
        o.append(box("chapiteau", (1.4, 1.4, 0.5), (px, py, h + rd * 1.25), M["or_"]))
    for k in range(5):  # nervures dorées du dôme ouvert
        a = math.radians(200 + k * 35)
        pts = [((rd - 0.9) * math.cos(a) * math.cos(t), (rd - 0.9) * math.sin(a) * math.cos(t), h + rd * 1.25 + (rd * 0.7) * math.sin(t))
               for t in [math.pi / 2 * j / 8 for j in range(9)]]
        o.append(tube("nervure", pts, 0.22, M["or_"], seg=6))
    o.append(ico("fleuron", 0.9, (0, 0, h + rd * 1.95 + 0.9), M["cristal"], sub=0, scale=(1, 1, 2.2)))
    for k in range(4):  # escalier vers le jardin
        st = h * (1 - (k + 1) / 5)
        o.append(box("marche", (4.5, 1.4, st + 0.01), (0, rd + 0.6 + k * 1.4, st / 2), M["marbre"]))
    for k in range(6):  # nuages sous la terrasse
        a = k * 1.05
        o.append(ico("nuage", rd * 0.32, (math.cos(a) * rd, math.sin(a) * rd, 0.6), M["nuage"], sub=2, scale=(1, 1, 0.6), smooth=True))
    parent(o, f"Taniere{i}", P(x, 0.3, z), yaw_to((x, z), face))
    B.dragon_at(x, z, h + 0.9, face, DSC, "Repos", (i * 7) % 30)
    items.append(dict(type="taniere", n=i, x=x, z=z, r=rd))


for i, (x, z, h) in enumerate(DENS, 1):
    taniere(i, x, z, h)


# ---------------------------------------------------------------- astrolabe solaire (collecteur d'orbes)
def astrolabe():
    o = [cyl("vasque", 7.5, 1.6, (0, 0, 0.3), M["marbre"], seg=16),
         cyl("eau", 6.6, 1.65, (0, 0, 0.35), M["eau"], seg=16),
         torus("levre", 7.4, 0.45, (0, 0, 1.95), M["or_"], seg=24, sseg=5)]
    for k in range(4):  # quatre colonnes ailées soutiennent l'astrolabe
        a = math.pi / 4 + k * math.pi / 2
        px, py = math.cos(a) * 8.6, math.sin(a) * 8.6
        o.append(cyl("colonne", 0.7, 9.0, (px, py, 0.3), M["marbre"], seg=8))
        o.append(box("chapiteau", (2, 2, 0.6), (px, py, 9.3), M["or_"]))
        for s in (-1, 1):
            o.append(ico("aile", 1.4, (px + math.cos(a + s * 1.2) * 1.4, py + math.sin(a + s * 1.2) * 1.4, 10.6), M["marbre"],
                         sub=1, scale=(1.6, 0.35, 0.9), rot=(0, s * 0.5, a + s * 1.2)))
        pts = [(px, py, 9.6), (px * 0.75, py * 0.75, 12.4), (px * 0.45, py * 0.45, 13.4)]
        o.append(tube("bras", pts, 0.22, M["or_"], seg=6))
    o.append(torus("cercle1", 5.0, 0.28, (0, 0, 13.5), M["or_"], rot=(math.pi / 2, 0, 0.3), seg=32, sseg=6))
    o.append(torus("cercle2", 4.4, 0.25, (0, 0, 13.5), M["or_"], rot=(math.pi / 2, 0, 1.9), seg=32, sseg=6))
    o.append(torus("ecliptique", 4.0, 0.22, (0, 0, 13.5), M["or_"], rot=(0.4, 0, 0), seg=32, sseg=6))
    o.append(uvs("coeur", 2.0, (0, 0, 13.5), M["soleil"], seg=16, rings=10))
    o.append(cyl("faisceau", 1.2, 11.0, (0, 0, 2.0), M["faisceau"], seg=12, r2=1.8))
    om = [M["orbe_o"], M["orbe_c"], M["orbe_r"]]
    for k in range(7):
        a = k * 2.4
        o.append(orb((math.cos(a) * (1.4 + k * 0.6), math.sin(a) * (1.4 + k * 0.6), 2.4 + (k % 2) * 0.3), 0.75, om[k % 3]))
    for k in range(5):
        a = k * 1.25
        o.append(orb((math.cos(a) * 3.0, math.sin(a) * 3.0, 5 + k * 1.4), 0.55, om[k % 3]))
    parent(o, "Astrolabe", P(C[0], 0.4, C[1]), 0)
    items.append(dict(type="collecteur", x=C[0], z=C[1], r=9.5))


astrolabe()


# ---------------------------------------------------------------- autel du soleil (incubateur)
def incubateur():
    x, z = INCUB
    o = [cyl("marche1", 5.2, 0.6, (0, 0, 0), M["marbre"], seg=12),
         cyl("marche2", 4.0, 0.6, (0, 0, 0.6), M["marbre_b"], seg=12),
         cyl("autel", 2.2, 2.2, (0, 0, 1.2), M["marbre"], seg=10, r2=1.7),
         torus("berceau", 1.9, 0.22, (0, 0, 4.2), M["or_"], seg=24, sseg=6),
         torus("berceau2", 1.9, 0.18, (0, 0, 4.2), M["or_"], rot=(math.pi / 2, 0, 0.6), seg=24, sseg=6),
         uvs("oeuf", 1.05, (0, 0, 4.4), M["oeuf"], scale=(1.3, 1.3, 1.75)),
         cyl("disque", 4.2, 0.4, (0, -3.2, 7.2), M["or_"], seg=20, rot=(math.pi / 2, 0, 0)),
         cyl("disque_l", 3.0, 0.45, (0, -3.0, 7.2), M["soleil"], seg=20, rot=(math.pi / 2, 0, 0))]
    for k in range(12):  # rayons
        a = k * math.pi / 6
        o.append(cyl("rayon", 0.55, 2.4, (math.cos(a) * 4.0, -3.25, 7.2 + math.sin(a) * 4.0), M["or_"], seg=4, r2=0.05,
                     rot=(0, math.pi / 2 - a, 0)))
    o.append(box("pilier", (1.2, 1.2, 6), (0, -3.4, 3.0), M["marbre"]))
    for k in range(3):
        o.append(ico("nuage", 1.3, (math.cos(k * 2.1) * 3.6, math.sin(k * 2.1) * 3.6, 0.9), M["nuage"], sub=2, scale=(1, 1, 0.6), smooth=True))
    parent(o, "AutelDuSoleil", P(x, 0.3, z), yaw_to(INCUB, (0, -40)))
    items.append(dict(type="incubateur", x=x, z=z, r=5))


incubateur()


# ---------------------------------------------------------------- arène des vents (station de Force, existante)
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
    for k, rr in enumerate((1.4, 1.1, 0.8)):  # boules de marbre cerclées d'or (poids)
        px, py = -2.4 + k * 2.2, 2.6
        o.append(uvs("boule", rr, (px, py, 0.6 + rr), M["marbre"], seg=12, rings=8))
        o.append(torus("cercle", rr, 0.12, (px, py, 0.6 + rr), M["or_"], seg=16, sseg=4))
    parent(o, "AreneDesVents", P(x, 0.0, z), yaw_to(STATION, (0, -45)))
    banner("BanniereVent", P(x + 7.5, 0.0, z + 2), 9, M["or_"], M["bleu"], M["or_"], 0.5)
    items.append(dict(type="station", x=x, z=z, r=7))


station()


# ---------------------------------------------------------------- kiosque de vente
def vente():
    x, z = VENTE
    o = [cyl("socle", 4.6, 0.5, (0, 0, 0), M["marbre"], seg=12),
         box("comptoir", (5.5, 2.0, 2.4), (0, 1.0, 1.7), M["marbre"], bev=0.15),
         box("plateau", (5.9, 2.4, 0.3), (0, 1.0, 3.0), M["or_"])]
    for k in range(4):
        a = math.pi / 4 + k * math.pi / 2
        o.append(cyl("colonne", 0.35, 6.5, (math.cos(a) * 3.6, math.sin(a) * 3.6, 0.5), M["marbre"], seg=8))
    o.append(cyl("corniche", 4.4, 0.6, (0, 0, 7.0), M["or_"], seg=12))
    o.append(uvs("dome", 4.2, (0, 0, 7.5), M["bleu"], scale=(1, 1, 0.75), seg=12, rings=8, smooth=False))
    o.append(ico("fleuron", 0.6, (0, 0, 11.0), M["or_"], sub=1, scale=(1, 1, 1.6)))
    for k in range(3):
        o.append(orb((-1.6 + k * 1.6, 1.0, 3.7), 0.55, [M["orbe_o"], M["orbe_c"], M["orbe_r"]][k]))
    parent(o, "KiosqueVente", P(x, 0.3, z), yaw_to(VENTE, (0, -60)))
    items.append(dict(type="vente", x=x, z=z, r=4.6))


vente()


# ---------------------------------------------------------------- entrée : arche céleste entre deux colonnes ailées
def entree():
    o = []
    for s in (-1, 1):
        o += [box("socle", (5, 5, 2), (s * 24, 0, 1), M["marbre"], bev=0.2),
              cyl("colonne", 1.5, 14, (s * 24, 0, 2), M["marbre"], seg=10),
              box("chapiteau", (4, 4, 1), (s * 24, 0, 16.5), M["or_"])]
        for w in (-1, 1):
            o.append(ico("aile", 2.6, (s * 24 + w * 2.6, 0, 19.5), M["marbre"], sub=1, scale=(1.5, 0.3, 0.85), rot=(0, -w * 0.55, 0)))
            o.append(ico("aile2", 1.9, (s * 24 + w * 3.6, 0, 21.5), M["marbre"], sub=1, scale=(1.4, 0.25, 0.7), rot=(0, -w * 0.8, 0)))
        o.append(uvs("orbe", 1.4, (s * 24, 0, 19), M["soleil"]))
    o.append(torus("arche", 24, 0.7, (0, 0, 17), M["or_"], rot=(math.pi / 2, 0, 0), seg=40, sseg=6, arc=0.5))
    for k in range(5):
        t = math.pi * (k + 1) / 6
        o.append(ico("etoile", 0.9, (24 * math.cos(t), 0, 17 + 24 * math.sin(t)), M["cristal"], sub=0, scale=(1, 0.6, 1.4)))
    parent(o, "ArcheCeleste", P(0, 0.3, -53), 0)
    items.append(dict(type="entree", x=0, z=-55, r=22))


entree()

# ---------------------------------------------------------------- bordure de nuages, îlots flottants, jardin
n = 34
for i in range(n):
    a = 2 * math.pi * i / n
    c, s = math.cos(a), math.sin(a)
    rr = 1.0 / ((abs(c) ** 4 + abs(s) ** 4) ** 0.25)
    x, z = c * 52 * rr, s * 52 * rr
    if z < -40 and abs(x) < 28:
        continue
    nuage(x, 0.5, z, R.uniform(2.8, 4.0), 3)
for x, y, z in ((-70, 34, 40), (75, 40, 20), (-60, 46, -30), (95, 36, -20), (10, 52, 85), (-35, 38, 80)):
    rr = R.uniform(7, 10)
    o = [ico("ilot", rr, (0, 0, -rr * 0.55), M["roc"], sub=1, scale=(1, 1, 1.1), jitter=0.18),
         ico("pointe", rr * 0.55, (0, 0, -rr * 1.5), M["roc"], sub=1, scale=(1, 1, 1.4), jitter=0.2),
         cyl("herbe", rr * 1.05, 0.9, (0, 0, -0.2), M["herbe"], seg=10)]
    for k in range(3):
        o.append(ico("nuage", rr * 0.4, (math.cos(k * 2.1) * rr, math.sin(k * 2.1) * rr, -rr * 0.6), M["nuage"], sub=2, scale=(1.3, 1, 0.6), smooth=True))
    parent(o, "Ilot", P(x, y, z), R.uniform(0, 6))
    tree("ilot_arbre", P(x, y + 0.6, z), 9, M["ecorce"], R.choice([M["rose_arbre"], M["feuille"]]))
for x, z in ((-46, -42), (46, -42), (-20, 22), (22, 22), (-28, -6), (30, -6)):
    tree("arbre", P(x, 0.3, z), R.uniform(9, 12), M["ecorce"], M["rose_arbre"] if (x > 0) == (z > 0) else M["feuille"], r=4)
path([(0, -56), (0, -16)], 6, M["marbre"], sz=(1.0, 1.4))
path([(0, -88), (0, -56)], 6, M["marbre"], sz=(1.0, 1.4))
path([(-6, -42), (-24, -33)], 3, M["marbre"])
path([(-8, -58), (-29, -67)], 3, M["marbre"])
path([(6, -36), (22, -35)], 3, M["marbre"])
for x, z, h in DENS:
    d = B.Vector((x - C[0], z - C[1])).normalized()
    path([(C[0] + d.x * 17.5, C[1] + d.y * 17.5), (x - d.x * (RD + 6.2), z - d.y * (RD + 6.2))], 3, M["marbre"])
flm = [M["fl_b"], M["fl_j"], M["fl_r"], M["fl_w"]]
for k in range(30):
    a, d = R.uniform(0, 6.28), R.uniform(19, 48)
    x, z = C[0] + math.cos(a) * d, C[1] + math.sin(a) * d
    if min(math.hypot(x - dx, z - dz) for dx, dz, _ in DENS) > RD + 4 and abs(x) > 5:
        B.flowers(x, z, 2.5, 8, flm, 0.3)
B.lizard_at(3.5, -22, VENTE, M["orbe_o"])
B.lizard_at(-3.5, -18, C)

B.sky_and_sun(scene, warm=0.9, sky=(0.36, 0.62, 1.0))
B.standard_renders(scene, "celeste", SLOTS, OUT, FAST, items, P(62, 60, -118), P(-4, 0, -10))
print("[bases_v3] royaume céleste terminé", SLOTS)
