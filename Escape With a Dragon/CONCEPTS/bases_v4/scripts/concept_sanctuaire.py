# Concept 1 V4 — SANCTUAIRE ENCHANTÉ : clairière sacrée, 8 habitats naturels tous différents (grotte, racines, terrier,
# cascade, cristaux, saule, arbre-mère) débloqués progressivement (fermés = lierre, ronces, rocher, brume, cristal éteint).
# "C:/Program Files/Blender Foundation/Blender 4.5/blender.exe" -b -P concept_sanctuaire.py -- 0 ../rendus [rapide]
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib_bases as B
from lib_bases import P, mat, box, cyl, ico, uvs, torus, tube, rock, tree, bush, path, orb, parent, yaw_to, grp

_, OUT, FAST = B.args()
scene = B.reset()
R = B.rnd

M = dict(
    herbe=mat("Herbe", (0.16, 0.5, 0.08), 0.9, c2=(0.32, 0.7, 0.12), scale=0.06, bump=0.1),
    prairie=mat("Prairie", (0.14, 0.42, 0.08), 0.9, c2=(0.25, 0.55, 0.1), scale=0.03, bump=0.1),
    mousse=mat("Mousse", (0.1, 0.42, 0.1), 0.9, c2=(0.3, 0.62, 0.12), scale=1.2),
    pierre=mat("PierreMousse", (0.46, 0.45, 0.52), 0.85, c2=(0.3, 0.45, 0.3), scale=0.8, bump=0.4),
    pierre_c=mat("PierreClaire", (0.6, 0.57, 0.54), 0.8, c2=(0.45, 0.42, 0.42), scale=1.5, bump=0.3),
    dalle=mat("DalleChemin", (0.6, 0.52, 0.42), 0.8, c2=(0.44, 0.38, 0.3), scale=2, bump=0.3),
    ecorce=mat("Ecorce", (0.36, 0.2, 0.09), 0.9, c2=(0.22, 0.11, 0.05), scale=3, bump=0.5),
    creux=mat("CreuxSombre", (0.12, 0.07, 0.04), 0.95),
    feuille=mat("Feuillage", (0.12, 0.48, 0.1), 0.8, c2=(0.3, 0.68, 0.12), scale=1.0),
    feuille2=mat("FeuillageSombre", (0.05, 0.3, 0.12), 0.8, c2=(0.12, 0.45, 0.2), scale=1.0),
    saule=mat("Saule", (0.35, 0.62, 0.18), 0.8, c2=(0.5, 0.75, 0.25), scale=1.5),
    lierre=mat("Lierre", (0.07, 0.34, 0.08), 0.85, c2=(0.16, 0.5, 0.1), scale=2.0),
    ronce=mat("Ronces", (0.22, 0.12, 0.1), 0.8, c2=(0.12, 0.2, 0.06), scale=3),
    rose=mat("FleursCerisier", (1.0, 0.34, 0.6), 0.8, c2=(1.0, 0.6, 0.78), scale=1.0),
    paille=mat("Paille", (0.85, 0.62, 0.22), 0.9, c2=(0.6, 0.4, 0.12), scale=4, bump=0.5),
    eau=mat("EauDeLune", (0.3, 0.9, 1.0), 0.05, emit=(0.2, 0.8, 1.0), es=0.7),
    cascade=mat("Cascade", (0.6, 0.9, 1.0), 0.1, emit=(0.5, 0.85, 1.0), es=0.8, alpha=0.7),
    brume=mat("Brume", (0.92, 0.95, 1.0), 0.9, emit=(0.8, 0.85, 0.95), es=0.25, alpha=0.6),
    rune=mat("RuneCyan", (0.3, 0.95, 1.0), 0.2, emit=(0.25, 0.9, 1.0), es=6),
    runeor=mat("RuneOr", (1.0, 0.75, 0.2), 0.2, emit=(1.0, 0.65, 0.15), es=5),
    cristal=mat("CristalViolet", (0.6, 0.25, 1.0), 0.1, emit=(0.55, 0.2, 1.0), es=4),
    cristal_off=mat("CristalEteint", (0.32, 0.22, 0.45), 0.2),
    orbe_v=mat("OrbeViolet", (0.7, 0.35, 1.0), 0.1, emit=(0.6, 0.3, 1.0), es=5),
    orbe_c=mat("OrbeCyan", (0.3, 0.9, 1.0), 0.1, emit=(0.2, 0.85, 1.0), es=5),
    orbe_o=mat("OrbeOr", (1.0, 0.75, 0.2), 0.1, emit=(1.0, 0.7, 0.15), es=5),
    champi=mat("ChampiLumi", (0.35, 0.95, 0.9), 0.3, emit=(0.2, 0.9, 0.85), es=3),
    champi_r=mat("ChampiRouge", (0.9, 0.12, 0.1), 0.5),
    blanc=mat("Blanc", (0.95, 0.93, 0.88), 0.6),
    bois=mat("Bois", (0.5, 0.28, 0.1), 0.7, c2=(0.35, 0.18, 0.06), scale=4),
    oeuf=mat("OeufBraise", (1.0, 0.5, 0.12), 0.35, c2=(0.9, 0.2, 0.08), scale=5, bump=0.2),
    lanterne=mat("Lanterne", (1.0, 0.8, 0.4), 0.3, emit=(1.0, 0.7, 0.3), es=8),
    trace=mat("TraceVol", (0.6, 1.0, 0.95), 0.2, emit=(0.4, 1.0, 0.9), es=4),
    fl_j=mat("FleurJaune", (1.0, 0.82, 0.1), 0.6),
    fl_v=mat("FleurViolette", (0.62, 0.25, 1.0), 0.6),
    fl_b=mat("FleurBleue", (0.25, 0.6, 1.0), 0.6),
    fl_r=mat("FleurRose", (1.0, 0.4, 0.65), 0.6),
    txt=mat("TexteBlanc", (1.0, 0.96, 0.85), 0.5, emit=(1.0, 0.9, 0.7), es=0.6),
    regle1=mat("RegleRouge", (0.85, 0.1, 0.08), 0.6),
    regle2=mat("RegleBlanche", (0.95, 0.95, 0.92), 0.6),
)
OM = [M["orbe_v"], M["orbe_c"], M["orbe_o"]]
FLM = [M["fl_j"], M["fl_v"], M["fl_b"], M["fl_r"]]
C = (0.0, 2.0)
INCUB = (-14.0, -40.0)
VENTE = (14.0, -40.0)
STATION = (-34.0, -72.0)
plan = dict(habitats=[], elements=[])

B.ground(M["prairie"], M["herbe"], "rond", 0.3)


# ---------------------------------------------------------------- fermetures
def rideau_lierre(W, H, y, z0=0.0, dense=1.0):
    o = []
    n = int(W / 0.9 * dense)
    for k in range(n):
        x = -W / 2 + W * (k + 0.5) / n
        top = z0 + H
        bot = z0 + R.uniform(0.0, 1.2)
        o.append(tube("liane", [(x, y, top), (x + R.uniform(-0.3, 0.3), y + 0.2, (top + bot) / 2), (x, y, bot)], 0.16, M["ecorce"], seg=4))
        for j in range(4):
            o.append(ico("feuilles", R.uniform(0.7, 1.1), (x + R.uniform(-0.3, 0.3), y + 0.25, bot + (top - bot) * (j + 0.5) / 4),
                         M["lierre"], sub=1, jitter=0.25, scale=(1, 0.6, 1.1)))
    return o


def brume(r, h, n=10, z0=0.0):
    return [ico("brume", r * R.uniform(0.45, 0.7), (math.cos(k * 2.4) * r * 0.6, math.sin(k * 2.4) * r * 0.6, z0 + R.uniform(0.5, h)),
                M["brume"], sub=2, scale=(1.3, 1.3, 0.7), smooth=True) for k in range(n)]


def champignons(cx, cy, n=3, sc=1.0):
    o = []
    for k in range(n):
        px, py, hh = cx + k * 0.7 * sc, cy - k * 0.6 * sc, (1.3 - k * 0.3) * sc
        o.append(cyl("pied", 0.18 * sc, hh, (px, py, 0.3), M["blanc"], seg=6))
        o.append(ico("chapeau", (0.65 - k * 0.12) * sc, (px, py, 0.3 + hh), M["champi"], sub=1, scale=(1, 1, 0.45)))
    return o


# ---------------------------------------------------------------- 8 habitats naturels
def h_grotte(k):
    """1 — Grotte dans un rocher moussu : bouche de caverne, nid de paille, champignons lumineux."""
    o = [cyl("sol", 7.5, 0.4, (0, 0, 0), M["mousse"], seg=12),
         ico("nid", 4.4, (0, -0.5, 0.5), M["paille"], sub=2, scale=(1.2, 1.3, 0.22), jitter=0.1),
         ico("creux", 5.5, (0, -3.0, 4.0), M["creux"], sub=2, scale=(1.0, 0.9, 0.85))]
    for j in range(11):  # masse rocheuse en arc
        a = math.radians(-10 + j * 200 / 10)
        rr = 7.2
        o.append(rock("roc", (math.cos(a) * rr, -math.sin(a) * rr * 0.6 - 2.0, 2.5 + 2.5 * math.sin(math.radians(j * 18))),
                      3.4, M["pierre"], sq=1.4))
    o.append(rock("voute", (0, -1.5, 9.0), 6.0, M["pierre"], sq=0.6))
    o.append(rock("voute2", (-2.5, -3.5, 11.5), 4.0, M["pierre"], sq=0.6))
    o.append(ico("mousse", 5.5, (0, -2.0, 11.6), M["mousse"], sub=1, scale=(1.3, 1.1, 0.4), jitter=0.15))
    o.append(tube("racine", B.arc_pts((0, 3.2, 0.4), 0.15, math.pi - 0.15, 6.0, 12), 0.6, M["ecorce"], r_end=0.4))
    o += champignons(5.8, 3.5) + champignons(-6.5, 3.0, 2, 0.8)
    with grp(f"ferme{k}"):
        o += rideau_lierre(10.5, 7.0, 3.6)
        o.append(box("rune_eteinte", (1.4, 0.5, 2.6), (5.2, 4.2, 1.3), M["pierre_c"], bev=0.2))
    with grp(f"ouvert{k}"):
        o.append(box("rune", (1.4, 0.5, 2.6), (5.2, 4.2, 1.3), M["pierre_c"], bev=0.2))
        o.append(box("rune_l", (0.4, 0.2, 1.6), (5.2, 4.5, 1.4), M["rune"]))
    return o, 3.6, 0.6


def h_racines(k):
    """2 — Nid entre les racines géantes d'un vieux chêne : le dragon dort dans la cuvette formée par les racines."""
    o = [cyl("tronc", 3.4, 14, (0, -5.0, 0), M["ecorce"], seg=10, r2=2.6)]
    with grp("canopee"):
        o += [ico("houppier", 9.5, (0, -5.5, 18), M["feuille"], sub=2, scale=(1, 1, 0.7), jitter=0.12),
              ico("houppier2", 6.5, (5, -2, 16), M["feuille2"], sub=1, jitter=0.15),
              ico("houppier3", 6.0, (-5.5, -3, 15.5), M["feuille"], sub=1, jitter=0.15)]
    o += [cyl("cuvette", 6.0, 0.4, (0, 0, 0), M["mousse"], seg=12),
         ico("nid", 4.4, (0, 0, 0.5), M["paille"], sub=2, scale=(1.2, 1.2, 0.25), jitter=0.1)]
    for j in range(7):  # racines en arche autour de la cuvette
        a = math.radians(-20 + j * 220 / 6)
        tip = (math.cos(a) * 7.5, math.sin(a) * 7.5 - 0.5, 0.2)
        o.append(tube("racine", [(math.cos(a) * 2.5, math.sin(a) * 2.5 - 5.0, 5.0), (math.cos(a) * 5.5, math.sin(a) * 5.5 - 2.5, 3.6), tip],
                      0.95, M["ecorce"], r_end=0.35))
    o.append(cyl("lanterne", 0.55, 1.0, (4.5, 1.5, 6.0), M["lanterne"], seg=6, r2=0.35))
    o.append(cyl("fil", 0.05, 3.0, (4.5, 1.5, 7.0), M["ecorce"], seg=4))
    o += champignons(-6.0, 4.5)
    with grp(f"ferme{k}"):
        for j in range(9):  # ronces enroulées qui ferment la cuvette
            a = math.radians(j * 40)
            pts = [(math.cos(a + t) * (5.5 - t * 0.6), math.sin(a + t) * (5.5 - t * 0.6), 0.5 + t * 1.6) for t in [i * 0.35 for i in range(9)]]
            o.append(tube("ronce", pts, 0.22, M["ronce"], seg=5))
        for j in range(12):
            a = j * 0.53
            o.append(ico("epine", 0.9, (math.cos(a) * 4.5, math.sin(a) * 4.5, 1.2 + (j % 3)), M["lierre"], sub=1, jitter=0.3))
    return o, 4.0, 0.6


def h_terrier(k):
    """3 — Terrier sous une colline fleurie : entrée ronde cerclée de pierres taillées, porte de rondins ouverte."""
    o = [ico("colline", 10.0, (0, -4.5, 0), M["herbe"], sub=3, scale=(1.15, 1.0, 0.62), jitter=0.05, smooth=True),
         cyl("seuil", 5.0, 0.4, (0, 3.5, 0), M["dalle"], seg=10),
         ico("nid", 4.0, (0, 2.8, 0.5), M["paille"], sub=2, scale=(1.2, 1.2, 0.22), jitter=0.1),
         cyl("trou", 4.0, 3.0, (0, 3.4, 4.0), M["creux"], seg=16, rot=(math.pi / 2, 0, 0))]
    for j in range(12):
        a = j * math.pi / 11
        o.append(box("claveau", (1.4, 1.4, 1.2), (math.cos(a) * 4.6, 4.2, 4.0 + math.sin(a) * 4.6), M["pierre_c"], rot=(0, -a, 0), bev=0.15))
    for s in (-1, 1):
        o.append(box("piedroit", (1.4, 1.4, 4.0), (s * 4.6, 4.2, 2.0), M["pierre_c"], bev=0.15))
    for j in range(16):  # fleurs sur la colline
        a, d = R.uniform(0, 6.28), R.uniform(2, 8)
        o.append(ico("fleur", 0.5, (math.cos(a) * d, -4.5 + math.sin(a) * d * 0.8, 5.6 - d * 0.35), R.choice(FLM), sub=1))
    o.append(box("cheminee", (1.2, 1.2, 3.0), (3.0, -6.0, 7.0), M["pierre_c"]))
    with grp(f"ouvert{k}"):
        o.append(box("porte_ouverte", (0.5, 4.0, 6.0), (5.8, 6.4, 3.0), M["bois"], rot=(0, 0, 0.4)))
    with grp(f"ferme{k}"):
        o.append(cyl("porte", 4.1, 0.6, (0, 4.9, 4.0), M["bois"], seg=16, rot=(math.pi / 2, 0, 0)))
        for j in range(3):
            o.append(box("planche", (8.0, 0.2, 0.5), (0, 5.3, 2.4 + j * 1.6), M["ecorce"]))
        o += rideau_lierre(7.0, 4.0, 5.5, 4.2, 0.6)
    return o, 5.5, 0.6


def h_cascade(k):
    """4 — Rocher-plateau à la cascade (hauteur 6) : le dragon domine un bassin ; escalier de pierres plates."""
    h = 6.0
    o = [cyl("plateau", 7.0, h, (0, -1.0, 0), M["pierre"], seg=9, r2=6.2),
         cyl("dessus", 6.4, 0.5, (0, -1.0, h), M["mousse"], seg=9),
         ico("nid", 4.0, (0, -1.0, h + 0.5), M["paille"], sub=2, scale=(1.2, 1.2, 0.22), jitter=0.1),
         rock("pic", (-2.5, -6.0, h + 3), 3.5, M["pierre"], sq=1.8),
         box("cascade", (3.0, 0.6, h + 5), (-2.5, -3.0, (h + 5) / 2), M["cascade"]),
         cyl("bassin", 5.0, 0.6, (-6.5, 2.5, 0), M["eau"], seg=12)]
    for j in range(9):
        o.append(rock("bord", (-6.5 + math.cos(j * 0.7) * 5.2, 2.5 + math.sin(j * 0.7) * 5.2, 0.4), R.uniform(0.7, 1.2), M["pierre"]))
    for j in range(6):  # marches de pierres plates
        st = h * (j + 1) / 6
        o.append(cyl("marche", 1.6, 0.6, (6.0 - j * 0.3, 4.5 - j * 1.4, st - 0.6), M["pierre_c"], seg=6))
    for s in (-1, 1):
        o.append(ico("buisson", 2.0, (s * 6.0, -4.0, h + 0.6), M["feuille"], sub=1, jitter=0.2))
    with grp(f"ferme{k}"):
        o += brume(7.5, 5.0, 12, h - 0.5)
        o += rideau_lierre(9.0, h, 6.0, 0.2, 0.5)
    return o, 2.5, h + 0.2


def h_cristal(k):
    """5 — Grotte de cristal : arche de grands cristaux violets autour d'un lit de mousse ; lumière violette."""
    o = [cyl("sol", 8.0, 0.4, (0, 0, 0), M["mousse"], seg=12),
         ico("nid", 4.6, (0, -0.5, 0.5), M["paille"], sub=2, scale=(1.2, 1.3, 0.22), jitter=0.1),
         ico("creux", 6.0, (0, -4.0, 4.0), M["creux"], sub=2, scale=(1.0, 0.8, 0.85))]
    for j in range(9):
        a = math.radians(-15 + j * 210 / 8)
        o.append(rock("roc", (math.cos(a) * 8.0, -math.sin(a) * 4.5 - 2.5, 2.8), 3.6, M["pierre"], sq=1.5))
    o.append(rock("voute", (0, -2.5, 9.0), 6.5, M["pierre"], sq=0.55))
    with grp(f"ouvert{k}"):
        for j, (x, y, hh, t) in enumerate(((-7, 3, 6, 0.3), (-8.5, 0, 8, 0.15), (7, 3, 7, -0.3), (8.5, 0.5, 9, -0.15), (-3, -6, 9, 0.1), (3.5, -5.5, 10, -0.1))):
            o.append(ico("cristal", 1.2, (x, y, hh / 2), M["cristal"], sub=0, scale=(1, 1, hh / 2.4), rot=(0, t, 0)))
    with grp(f"ferme{k}"):
        for j, (x, y, hh, t) in enumerate(((-7, 3, 6, 0.3), (-8.5, 0, 8, 0.15), (7, 3, 7, -0.3), (8.5, 0.5, 9, -0.15), (-3, -6, 9, 0.1), (3.5, -5.5, 10, -0.1))):
            o.append(ico("cristal", 1.2, (x, y, hh / 2), M["cristal_off"], sub=0, scale=(1, 1, hh / 2.4), rot=(0, t, 0)))
        for j in range(7):  # mur de cristaux éteints qui scelle l'entrée
            x = -5.4 + j * 1.8
            o.append(ico("sceau", 1.1, (x, 4.0, 2.6 + (j % 2)), M["cristal_off"], sub=0, scale=(1, 1, 2.6), rot=(0, (j - 3) * 0.08, 0)))
    return o, 4.0, 0.6


def h_saule(k):
    """6 — Sous le saule pleureur : dôme de lianes ouvert sur l'avant, tertre moussu, lucioles."""
    o = [cyl("tronc", 2.0, 9, (0, -4.0, 0), M["ecorce"], seg=8, r2=1.4)]
    with grp("canopee"):
        o.append(ico("houppier", 8.5, (0, -1.5, 12), M["saule"], sub=2, scale=(1.1, 1.1, 0.55), jitter=0.1))
    o += [ico("tertre", 6.0, (0, 0, 0), M["mousse"], sub=2, scale=(1.1, 1.1, 0.18), jitter=0.05),
         ico("nid", 4.0, (0, 0.5, 0.9), M["paille"], sub=2, scale=(1.2, 1.2, 0.22), jitter=0.1)]
    for j in range(22):  # lianes pendantes (sauf devant)
        a = j * 2 * math.pi / 22
        if math.sin(a) > 0.5:
            continue
        x, y = math.cos(a) * 8.5, math.sin(a) * 8.5 - 1.5
        o.append(tube("liane", [(x, y, 11.5), (x * 1.05, y * 1.05, 6), (x, y, 1.2)], 0.25, M["saule"], seg=4))
    with grp(f"ouvert{k}"):
        for j in range(10):
            a = R.uniform(0, 6.28)
            o.append(ico("luciole", 0.25, (math.cos(a) * R.uniform(2, 7), math.sin(a) * R.uniform(2, 7), R.uniform(2, 8)), M["lanterne"], sub=0))
    with grp(f"ferme{k}"):
        for j in range(9):
            a = math.pi / 2 + (j - 4) * 0.13
            x, y = math.cos(a) * 8.5, math.sin(a) * 8.5 - 1.5
            o.append(tube("liane", [(x, y, 11.5), (x * 1.05, y * 1.05, 6), (x, y, 1.2)], 0.35, M["saule"], seg=4))
            o.append(ico("feuilles", 1.4, (x, y + 0.3, 3 + (j % 3) * 2.5), M["saule"], sub=1, jitter=0.2, scale=(1, 0.6, 1.3)))
    return o, 5.0, 0.8


def arbre_mere():
    """Arbre-mère au fond : repère du sanctuaire ; il porte les habitats 7 (creux du tronc) et 8 (nid sur la branche haute)."""
    o = [cyl("tronc", 7.5, 24, (0, 0, 0), M["ecorce"], seg=14, r2=5.0)]
    with grp("canopee"):
        o += [ico("houppier", 17, (0, 0, 33), M["rose"], sub=2, scale=(1.15, 1, 0.62), jitter=0.1),
         ico("houppier2", 10, (12, -4, 28), M["rose"], sub=2, jitter=0.12),
         ico("houppier3", 10, (-13, -3, 27), M["feuille"], sub=2, jitter=0.12),
         ico("houppier4", 8, (0, 8, 26), M["rose"], sub=1, jitter=0.12)]
    for j in range(8):
        a = j * 2 * math.pi / 8 + 0.2
        o.append(tube("racine", [(math.cos(a) * 5, math.sin(a) * 5, 4), (math.cos(a) * 9, math.sin(a) * 9, 1.0),
                                 (math.cos(a) * 12, math.sin(a) * 12, 0.2)], 1.6, M["ecorce"], r_end=0.4))
    for j in range(5):
        o.append(cyl("lanterne", 0.6, 1.1, (math.cos(j * 1.3) * 9, math.sin(j * 1.3) * 9 - 2, 16 - j), M["lanterne"], seg=6, r2=0.35))
    parent(o, "ArbreMere", P(0, 0.3, 50), 0)


def h_creux(k):
    """7 — Creux au pied de l'arbre-mère (gauche) : grande arche d'écorce, lit de pétales."""
    o = [cyl("sol", 6.5, 0.4, (0, 0, 0), M["mousse"], seg=12),
         ico("nid", 4.4, (0, -0.5, 0.5), M["rose"], sub=2, scale=(1.2, 1.3, 0.18), jitter=0.1),
         box("fond", (12, 2, 12), (0, -5.5, 6), M["creux"])]
    for s in (-1, 1):
        o.append(tube("pilier", [(s * 6.0, 0, 0.2), (s * 6.4, -1.5, 5), (s * 5.0, -2.5, 10.5)], 1.6, M["ecorce"], r_end=1.0))
    o.append(tube("arche", B.arc_pts((0, 0.2, 5.5), 0.1, math.pi - 0.1, 6.0, 14), 1.3, M["ecorce"], seg=8))
    o.append(box("joues", (14, 6, 13), (0, -3.8, 6.5), M["ecorce"]))
    with grp(f"ferme{k}"):
        o += rideau_lierre(10.5, 10.0, 1.0)
        o.append(box("ecorce_fermee", (10.5, 0.6, 9.5), (0, -0.6, 4.8), M["ecorce"]))
    return o, 3.5, 0.6


def h_branche(k):
    """8 — Nid sur la branche haute de l'arbre-mère (droite, hauteur 12) : plate-forme de branches tressées, escalier de racines."""
    h = 12.0
    o = [cyl("nid_base", 7.0, 1.2, (0, 0, h - 1.0), M["ecorce"], seg=12, r2=7.6),
         torus("bord", 6.8, 0.9, (0, 0, h + 0.3), M["ecorce"], seg=16, sseg=6, smooth=False),
         ico("nid", 4.8, (0, 0, h + 0.4), M["paille"], sub=2, scale=(1.2, 1.2, 0.2), jitter=0.1),
         tube("branche", [(-9, -6, h + 6), (-4, -3, h + 1), (2, 0, h - 1.5)], 2.0, M["ecorce"], r_end=1.4),
         tube("etai", [(-6, -4, 0.3), (-3, -1, h * 0.5), (1, 0, h - 1.0)], 1.2, M["ecorce"], r_end=0.8)]
    for j in range(12):  # marches de champignons-étagères autour de l'étai
        st = h * (j + 1) / 12
        a = j * 0.5
        o.append(cyl("etagere", 1.6, 0.4, (-5 + math.cos(a) * 2.5 + j * 0.4, -2.5 + math.sin(a) * 2.5, st - 0.3), M["champi_r"], seg=8))
    with grp(f"ouvert{k}"):
        for j in range(3):
            o.append(cyl("lanterne", 0.5, 1.0, (math.cos(j * 2) * 6, math.sin(j * 2) * 6, h + 2.5), M["lanterne"], seg=6, r2=0.3))
    with grp(f"ferme{k}"):  # cocon de feuilles et de lianes sur le nid
        o.append(ico("cocon", 6.6, (0, 0, h + 1.0), M["lierre"], sub=2, scale=(1, 1, 0.55), jitter=0.12))
        o += [tube("liane", [(math.cos(a) * 6.8, math.sin(a) * 6.8, h + 3.5), (math.cos(a) * 7.4, math.sin(a) * 7.4, h - 3)], 0.2, M["ecorce"], seg=4)
              for a in [j * 0.9 for j in range(7)]]
    return o, 1.5, h + 0.2


arbre_mere()
HABS = [
    (1, -41.0, -27.0, (-10, -8), h_grotte, "Moyen", "Grotte du rocher"),
    (2, 41.0, -27.0, (10, -8), h_racines, "Petit", "Nid des racines"),
    (3, -44.0, 6.0, (0, 4), h_terrier, "Grand", "Terrier de la colline"),
    (4, 43.0, 6.0, (0, 4), h_cascade, "Moyen", "Rocher de la cascade"),
    (5, -33.0, 34.0, (0, 6), h_cristal, "Gros", "Grotte de cristal"),
    (6, 33.0, 35.0, (0, 6), h_saule, "Moyen", "Saule pleureur"),
    (7, -10.0, 41.0, (-6, 0), h_creux, "Grand", "Creux de l'arbre-mère"),
    (8, 12.0, 42.0, (8, 0), h_branche, "DemiGrand", "Branche haute de l'arbre-mère"),
]
FRONT = B.poser_habitats(HABS, OM, plan, M["pierre_c"], M["bois"], M["txt"], M["runeor"], lamp_e=700, panier=False)
B.allees(FRONT, C, 12, M["dalle"])


# ---------------------------------------------------------------- puits de lune (collecteur)
def puits():
    o = [cyl("socle", 10.5, 0.5, (0, 0, 0), M["pierre_c"], seg=20),
         cyl("margelle", 6.8, 2.0, (0, 0, 0.3), M["pierre"], seg=16),
         cyl("eau", 6.0, 2.05, (0, 0, 0.35), M["eau"], seg=16),
         torus("rebord", 6.6, 0.6, (0, 0, 2.3), M["pierre_c"], seg=20, sseg=6, smooth=False)]
    for k in range(7):
        a = math.radians(-90 + 25 + k * (360 - 50) / 6)
        px, py = math.cos(a) * 9.4, math.sin(a) * 9.4
        h = 5.5 + (k % 2) * 1.6
        o.append(box("menhir", (1.8, 1.2, h), (px, py, h / 2), M["pierre_c"], rot=(0, 0, a + math.pi / 2), bev=0.25))
        o.append(box("rune", (0.6, 0.12, h * 0.55), (px * 0.93, py * 0.93, h * 0.5), M["rune"], rot=(0, 0, a + math.pi / 2)))
        o.append(ico("mousse", 0.9, (px, py, h), M["mousse"], sub=1, scale=(1.2, 1, 0.5)))
    o.append(ico("cristal", 1.4, (0, 0, 10.5), M["cristal"], sub=0, scale=(1, 1, 2.6)))
    o.append(ico("cristal2", 0.7, (2.8, 1.2, 8.4), M["cristal"], sub=0, scale=(1, 1, 2.2), rot=(0.4, 0, 0)))
    o.append(torus("halo", 3.4, 0.12, (0, 0, 10.5), M["rune"], rot=(0.35, 0.2, 0), seg=28, sseg=5))
    for k in range(7):
        a = k * 2.4
        o.append(orb((math.cos(a) * (1.2 + k * 0.5), math.sin(a) * (1.2 + k * 0.5), 2.9 + (k % 3) * 0.3), 0.75, OM[k % 3]))
    parent(o, "PuitsDeLune", P(C[0], 0.3, C[1]), 0)


puits()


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
    o.append(cyl("lant", 0.55, 1.0, (0, 0, 4.9), M["lanterne"], seg=6, r2=0.35))
    o.append(ico("feuilles", 1.6, (0, 0, 7.4), M["feuille"], sub=1, scale=(1.3, 1.3, 0.6), jitter=0.2))
    parent(o, "NidDeRacines", P(x, 0.3, z), yaw_to(INCUB, (0, -40)))


def station():
    x, z = STATION
    o = [cyl("dalle", 6.5, 0.5, (0, 0, 0), M["pierre_c"], seg=14),
         torus("anneau", 5.8, 0.14, (0, 0, 0.55), M["runeor"], seg=28, sseg=4),
         cyl("sable", 4.8, 0.55, (0, 0, 0.02), M["dalle"], seg=14)]
    for s in (-1, 1):
        o.append(box("menhir", (1.6, 1.4, 7.5), (s * 4.0, 1.8, 3.75), M["pierre"], bev=0.25))
        o.append(box("rune", (0.12, 0.5, 4), (s * 3.15, 1.8, 3.8), M["runeor"]))
    o.append(cyl("tronc", 0.75, 9.2, (-4.6, 1.8, 5.6), M["ecorce"], seg=8, rot=(0, math.pi / 2, 0)))
    for k, rr in enumerate((1.6, 1.15, 0.8)):
        o.append(rock("poids", (-7.5 + k * 0.2, -2.5 + k * 2.2, rr * 0.6), rr, M["pierre"], sq=0.75))
    parent(o, "CercleDesMenhirs", P(x, 0.0, z), yaw_to(STATION, (0, -45)))


def vente():
    x, z = VENTE
    o = [box("comptoir", (6.5, 2.4, 2.6), (0, 0, 1.3), M["bois"], bev=0.2),
         cyl("pied", 0.9, 7, (0, -1.6, 0), M["blanc"], seg=10),
         ico("chapeau", 5.2, (0, -1.6, 7.0), M["champi_r"], sub=2, scale=(1, 1, 0.42))]
    for k in range(7):
        a = k * 0.9
        o.append(ico("point", 0.55, (math.cos(a) * 3.3, -1.6 + math.sin(a) * 3.3, 8.6), M["blanc"], sub=1, scale=(1, 1, 0.4)))
    for k in range(3):
        o.append(orb((-2 + k * 2, 0.3, 2.9), 0.6, OM[k]))
    parent(o, "ComptoirVente", P(x, 0.3, z), yaw_to(VENTE, (0, -60)))


with grp("decor_av"):
    incubateur()
    vente()
station()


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


entree()
plan["elements"] = [dict(type="collecteur", x=C[0], z=C[1], r=10.5, nom="Puits de lune"),
                    dict(type="incubateur", x=INCUB[0], z=INCUB[1], r=4.5, nom="Nid de racines"),
                    dict(type="vente", x=VENTE[0], z=VENTE[1], r=4, nom="Comptoir-champignon"),
                    dict(type="station", x=STATION[0], z=STATION[1], r=6.5, nom="Cercle des menhirs (Force)"),
                    dict(type="entree", x=0, z=-55, r=22, nom="Arche de racines")]

# ---------------------------------------------------------------- lisière (s'écarte des habitats), chemins, vie
HPOS = [(x, z) for _, x, z, *_ in HABS]
n = 34
for i in range(n):
    a = 2 * math.pi * i / n
    c, s = math.cos(a), math.sin(a)
    rr = 1.0 / ((abs(c) ** 4 + abs(s) ** 4) ** 0.25)
    x, z = c * 52 * rr, s * 52 * rr
    if z < -38 and abs(x) < 30:
        continue
    if min(math.hypot(x - hx, z - hz) for hx, hz in HPOS) < 11 or math.hypot(x, z - 50) < 20:
        bush("buisson", P(x, 0.3, z), 2.2, M["feuille2"])
        continue
    if z < 0:  # moitié avant : arbustes fleuris bas (les habitats restent visibles depuis la place)
        tree("arbuste", P(x, 0.3, z), R.uniform(6, 8), M["ecorce"], M["rose"] if i % 2 else M["feuille"], r=3.2)
        bush("buisson", P(x * 0.95, 0.3, z * 0.95), 2.0, M["feuille2"])
        continue
    h = R.uniform(12, 17)
    tree("arbre", P(x + R.uniform(-1, 1), 0.3, z + R.uniform(-1, 1)), h, M["ecorce"],
         M["rose"] if i % 3 == 0 else R.choice([M["feuille"], M["feuille2"]]), r=h * 0.4)
for x, z in ((-75, -20), (75, -30), (-80, 40), (82, 35), (-70, -95), (72, -100), (-40, 82), (45, 82)):
    tree("vill", P(x, 0, z), R.uniform(12, 17), M["ecorce"], R.choice([M["rose"], M["feuille"]]))
path([(0, -56), (0, -9)], 6, M["dalle"])
path([(0, -88), (0, -56)], 6, M["dalle"])
path([(-5, -44), (-10, -41)], 3, M["dalle"])
path([(5, -44), (10, -41)], 3, M["dalle"])
path([(-8, -58), (-30, -67)], 3, M["dalle"])
for s_ in (-1, 1):
    for k in range(7):
        x = s_ * (30 + k * 3.8)
        bush("haie", P(x, 0.3, -52 + R.uniform(-0.8, 0.8)), 2.0, R.choice([M["feuille"], M["feuille2"]]))
        B.flowers(x, -49.5, 1.6, 4, FLM, 0.3)
for k in range(30):
    a, d = R.uniform(0, 6.28), R.uniform(13, 46)
    x, z = C[0] + math.cos(a) * d, C[1] + math.sin(a) * d
    if min(math.hypot(x - hx, z - hz) for hx, hz in HPOS) > 12 and abs(x) > 5 and math.hypot(x, z - 50) > 16 and z > -48:
        B.flowers(x, z, 2.5, 8, FLM, 0.3)
for k in range(20):
    a, d = R.uniform(0, 6.28), R.uniform(8, 46)
    ico("luciole", 0.22, P(math.cos(a) * d, R.uniform(3, 9), math.sin(a) * d), M["lanterne"], sub=0)
with grp("lezard"):
    B.lizard_at(4.0, -24, VENTE, M["orbe_v"])

# ---------------------------------------------------------------- vol, échelle, rendus
B.vols(FRONT, C, 12.0, M["trace"], 3, "Grand", OM)
ECH_CAM, ECH_LENS = B.echelle((-26.0, -20.0), (2.0, -36.0), M)
B.sky_and_sun(scene, warm=1.0)
B.write_plan4(os.path.join(OUT, "sanctuaire_plan.json"), "sanctuaire", plan)
B.vues_standard("sanctuaire", OUT, FAST, FRONT, (P(64, 64, -112), P(-3, 2, -2), 26), [(1, (11.0, -6.0)), (5, (11.0, -6.0))], 3,
                (P(18, 16, -36), P(-18, 12, 6), 24),
                dict(n=1, cam=ECH_CAM, lens=ECH_LENS, cache=["dr1", "decor_av", "lezard"]))
print("[bases_v4] sanctuaire terminé")
