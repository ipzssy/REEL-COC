# Concept 2 V4 — FORTERESSE DRACONIQUE : 8 habitats tous différents intégrés aux remparts et au donjon, débloqués
# progressivement (fermés = herse, portes, bâches, toits de planches), dragons à leur taille de jeu, personnage R15.
# "C:/Program Files/Blender Foundation/Blender 4.5/blender.exe" -b -P concept_forteresse.py -- 0 ../rendus [rapide]
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib_bases as B
from lib_bases import P, mat, box, cyl, ico, uvs, torus, tube, rock, tree, bush, path, orb, parent, yaw_to, banner, grp

_, OUT, FAST = B.args()
scene = B.reset()
R = B.rnd

M = dict(
    prairie=mat("Prairie", (0.14, 0.42, 0.08), 0.9, c2=(0.25, 0.55, 0.1), scale=0.03, bump=0.1),
    herbe=mat("Herbe", (0.16, 0.5, 0.08), 0.9, c2=(0.3, 0.62, 0.12), scale=0.3, bump=0.1),
    cour=mat("PavesCour", (0.5, 0.42, 0.37), 0.85, c2=(0.36, 0.29, 0.27), scale=0.6, bump=0.5),
    mur=mat("PierreRempart", (0.78, 0.56, 0.38), 0.85, c2=(0.6, 0.4, 0.26), scale=0.9, bump=0.5),
    mur_s=mat("PierreSombre", (0.32, 0.27, 0.27), 0.85, c2=(0.22, 0.18, 0.2), scale=1.2, bump=0.4),
    dalle=mat("DalleTaillee", (0.82, 0.68, 0.52), 0.8, c2=(0.64, 0.52, 0.4), scale=2, bump=0.3),
    toit=mat("TuileRouge", (0.75, 0.12, 0.06), 0.7, c2=(0.5, 0.06, 0.04), scale=3, bump=0.3),
    rouge=mat("TissuRouge", (0.8, 0.07, 0.05), 0.8),
    jaune=mat("TissuJaune", (1.0, 0.72, 0.12), 0.8),
    bache=mat("Bache", (0.55, 0.45, 0.32), 0.95, c2=(0.42, 0.34, 0.24), scale=2, bump=0.3),
    or_=mat("OrMartele", (1.0, 0.66, 0.16), 0.3, metal=1.0, c2=(0.85, 0.5, 0.1), scale=8, bump=0.3),
    fer=mat("FerForge", (0.12, 0.11, 0.13), 0.45, metal=0.85),
    bois=mat("Bois", (0.48, 0.26, 0.1), 0.7, c2=(0.3, 0.15, 0.05), scale=4),
    planche=mat("Planches", (0.55, 0.36, 0.18), 0.8, c2=(0.38, 0.24, 0.1), scale=1.5, bump=0.4),
    paille=mat("Paille", (0.88, 0.64, 0.22), 0.9, c2=(0.6, 0.4, 0.12), scale=4, bump=0.5),
    feu=mat("Feu", (1.0, 0.5, 0.1), 0.3, emit=(1.0, 0.42, 0.06), es=9),
    cendre=mat("Cendre", (0.2, 0.18, 0.18), 0.9),
    braise=mat("Braises", (1.0, 0.3, 0.05), 0.5, emit=(1.0, 0.28, 0.04), es=3, c2=(0.25, 0.05, 0.02), scale=6),
    fonte=mat("OrFondu", (1.0, 0.62, 0.15), 0.2, emit=(1.0, 0.5, 0.1), es=3),
    orbe_o=mat("OrbeOr", (1.0, 0.75, 0.2), 0.1, emit=(1.0, 0.7, 0.15), es=5),
    orbe_r=mat("OrbeRouge", (1.0, 0.3, 0.15), 0.1, emit=(1.0, 0.25, 0.1), es=5),
    orbe_v=mat("OrbeViolet", (0.7, 0.35, 1.0), 0.1, emit=(0.6, 0.3, 1.0), es=5),
    trace=mat("TraceVol", (1.0, 0.85, 0.4), 0.2, emit=(1.0, 0.75, 0.3), es=4),
    oeuf=mat("OeufBraise", (0.95, 0.35, 0.1), 0.35, c2=(0.5, 0.08, 0.05), scale=5, bump=0.2),
    feuille=mat("Feuillage", (0.12, 0.45, 0.1), 0.8, c2=(0.28, 0.62, 0.12), scale=1.0),
    lierre=mat("Lierre", (0.1, 0.36, 0.08), 0.85, c2=(0.2, 0.5, 0.1), scale=2.0),
    ecorce=mat("Ecorce", (0.32, 0.17, 0.08), 0.9, c2=(0.2, 0.1, 0.05), scale=3, bump=0.5),
    sable=mat("Sable", (0.86, 0.72, 0.48), 0.95, c2=(0.75, 0.6, 0.38), scale=2),
    fl_r=mat("FleurRouge", (0.95, 0.12, 0.1), 0.6),
    fl_j=mat("FleurJaune", (1.0, 0.8, 0.1), 0.6),
    txt=mat("TexteBlanc", (1.0, 0.96, 0.85), 0.5, emit=(1.0, 0.9, 0.7), es=0.6),
    regle1=mat("RegleRouge", (0.85, 0.1, 0.08), 0.6),
    regle2=mat("RegleBlanche", (0.95, 0.95, 0.92), 0.6),
)
OM = [M["orbe_o"], M["orbe_r"], M["orbe_v"]]

C = (0.0, 2.0)          # creuset-brasier (collecteur)
INCUB = (-14.0, -40.0)
VENTE = (14.0, -40.0)
STATION = (-34.0, -72.0)  # Layout.Local.Entrainement (inchangé)
E = 52.0
plan = dict(habitats=[], elements=[])

B.ground(M["prairie"], M["cour"], "carre", 0.3)


# ---------------------------------------------------------------- remparts (avec trous là où les habitats s'intègrent)
def wall(x1, z1, x2, z2, h=7.0, th=3.0):
    L = math.hypot(x2 - x1, z2 - z1)
    if L < 1:
        return
    yaw = math.atan2(-(z2 - z1), x2 - x1)
    cx, cz = (x1 + x2) / 2, (z1 + z2) / 2
    o = [box("mur", (L, th, h), (0, 0, h / 2), M["mur"], bev=0.15),
         box("socle", (L, th + 0.8, 1.2), (0, 0, 0.6), M["mur_s"])]
    n = int(L / 3.2)
    for k in range(n):
        if k % 2 == 0:
            o.append(box("merlon", (1.9, th + 0.2, 1.6), (-L / 2 + 1.3 + k * (L - 2.6) / max(n - 1, 1), 0, h + 0.8), M["mur"], bev=0.12))
    parent(o, "Rempart", P(cx, 0.3, cz), yaw)


def tour(x, z, h=15.0, r=4.5):
    o = [cyl("tour", r, h, (0, 0, 0), M["mur"], seg=12),
         cyl("anneau", r + 0.6, 1.0, (0, 0, h - 1.0), M["mur_s"], seg=12),
         cyl("toit", r + 1.2, 7.5, (0, 0, h), M["toit"], seg=12, r2=0.2),
         ico("pointe", 0.6, (0, 0, h + 7.8), M["or_"], sub=1)]
    parent(o, "Tour", P(x, 0.3, z), 0)
    banner("Banniere", P(x, 0.3, z), h + 10, M["fer"], M["rouge"], M["or_"], 0.4)


wall(-E, E, -16, E)
wall(16, E, E, E)
wall(-E, -E, -E, E)
wall(E, -E, E, E)
wall(-E, -E, -26, -E)
wall(26, -E, E, -E)
for x in (-50.5, 50.5):
    for z in (-50.5, 50.5):
        tour(x, z)


def porte():
    o = []
    for s in (-1, 1):
        o += [box("tourporte", (6, 6, 14), (s * 25, 0, 7), M["mur"], bev=0.2),
              box("couronne", (7, 7, 1.4), (s * 25, 0, 14.4), M["mur_s"], bev=0.1),
              cyl("corne", 0.9, 4.5, (s * 25 + s * 1.5, -1.5, 15), M["or_"], seg=8, r2=0.1, rot=(0.5, -s * 0.5, 0))]
        for k in range(4):
            o.append(box("merlon", (1.4, 1.4, 1.4), (s * 25 + (k % 2 - 0.5) * 4.5, (k // 2 - 0.5) * 4.5, 15.8), M["mur"]))
        o.append(box("etendard", (3.6, 0.3, 8.5), (s * 25, -3.2, 8.2), M["rouge"]))
        o.append(box("liseré", (3.8, 0.35, 0.5), (s * 25, -3.3, 12.2), M["or_"]))
        o.append(box("pointe", (2.0, 0.3, 2.0), (s * 25, -3.2, 3.9), M["rouge"], rot=(0, math.pi / 4, 0)))
    # V4 : plus de poutre haute (elle se lisait comme une barrière) ; deux braseros d'accueil
    for s in (-1, 1):
        o.append(cyl("trepied", 0.3, 3.4, (s * 20, -4, 0), M["fer"], seg=6))
        o.append(cyl("coupe", 1.4, 1.1, (s * 20, -4, 3.4), M["fer"], seg=8, r2=0.7, rot=(math.pi, 0, 0)))
        o.append(ico("flamme", 1.0, (s * 20, -4, 4.1), M["feu"], sub=1, scale=(1, 1, 1.7)))
    parent(o, "Porte", P(0, 0.3, -52), 0)


porte()
for x, z, yw in ((-E + 2, -44, -math.pi / 2), (E - 2, -44, math.pi / 2), (-E + 2, 40, -math.pi / 2), (E - 2, 40, math.pi / 2)):
    o = [box("support", (0.4, 1.2, 0.4), (0, 0.6, 0), M["fer"]),
         cyl("torche", 0.35, 1.6, (0, 1.2, 0), M["bois"], seg=6, r2=0.5),
         ico("flamme", 0.6, (0, 1.2, 2.0), M["feu"], sub=1, scale=(1, 1, 1.6))]
    parent(o, "Torche", P(x, 6, z), yw)


# ---------------------------------------------------------------- éléments communs des habitats
def brasero(x, y, k, lit):
    o = [cyl("trepied", 0.22, 3.0, (x, y, 0), M["fer"], seg=5),
         cyl("coupe", 1.1, 0.9, (x, y, 3.0), M["fer"], seg=8, r2=0.6, rot=(math.pi, 0, 0))]
    with grp(f"ouvert{k}"):
        o.append(ico("flamme", 0.8, (x, y, 3.6), M["feu"], sub=1, scale=(1, 1, 1.7)))
    with grp(f"ferme{k}"):
        o.append(cyl("cendre", 0.85, 0.2, (x, y, 3.0), M["cendre"], seg=8))
    return o


def herse(W, H, y, z0=0.0):
    """Herse de fer + planches clouées en croix : habitat fermé."""
    o = []
    for k in range(int(W / 1.4) + 1):
        o.append(box("barreau", (0.25, 0.25, H), (-W / 2 + k * 1.4, y, z0 + H / 2), M["fer"]))
    for k in range(int(H / 1.8) + 1):
        o.append(box("traverse", (W, 0.3, 0.25), (0, y, z0 + 0.5 + k * 1.8), M["fer"]))
    for s in (-1, 1):
        o.append(box("planche", (W * 1.1, 0.35, 1.1), (0, y + 0.35, z0 + H * 0.45), M["planche"], rot=(0, s * math.atan(H / W) * 0.8, 0)))
    o.append(tube("chaine", [(-W / 2, y + 0.6, z0 + H * 0.7), (0, y + 0.8, z0 + H * 0.45), (W / 2, y + 0.6, z0 + H * 0.7)], 0.16, M["fer"], seg=5))
    for s in (-1, 1):
        o.append(ico("lierre", 1.3, (s * W * 0.42, y + 0.4, z0 + H * 0.9), M["lierre"], sub=1, jitter=0.25, scale=(1.2, 0.6, 1)))
    return o


def toit2pans(W, D, H, z_):
    o = []
    for s in (-1, 1):
        o.append(box("toit", (W / 2 + 1.6, D + 2.0, 0.7), (s * (W / 4 + 0.2), -0.4, H + 2.4 + z_), M["toit"], rot=(0, s * 0.42, 0)))
        o.append(cyl("corne", 0.7, 3.6, (s * (W / 2 + 0.4), D / 2, H + 1.4 + z_), M["or_"], seg=7, r2=0.08, rot=(-0.5, s * 0.7, 0)))
    return o


# ---------------------------------------------------------------- 8 habitats, tous différents
def h_alcove(k):
    """1 — Alcôve voûtée creusée dans le rempart (rez-de-chaussée)."""
    W, D, H = 11.5, 11.0, 10.0
    o = [box("estrade", (W - 1, D, 0.8), (0, -0.5, 0.4), M["dalle"], bev=0.15),
         ico("litpaille", 4.6, (0, -1.0, 0.9), M["paille"], sub=2, scale=(1.2, 1.3, 0.2), jitter=0.1)]
    for s in (-1, 1):
        o.append(box("jambage", (2.2, D, H), (s * (W / 2), -0.5, H / 2), M["mur"], bev=0.15))
        o.append(box("contrefort", (3.0, 3.0, H * 0.7), (s * (W / 2 + 0.6), D / 2 - 1.0, H * 0.35), M["mur_s"], bev=0.2))
        o += brasero(s * (W / 2 + 1.5), D / 2 + 1.8, k, True)
    o.append(box("fond", (W + 2, 2.0, H + 1), (0, -D / 2 - 0.5, (H + 1) / 2), M["mur_s"]))
    o.append(tube("arc", B.arc_pts((0, D / 2 - 0.4, H - W / 2 + 0.8), 0, math.pi, W / 2 - 0.6, 14), 0.9, M["mur"], seg=6))
    o.append(box("voute", (W + 3, D + 0.5, 1.6), (0, -0.4, H + 0.9), M["mur"], bev=0.15))
    for j in range(5):
        o.append(box("merlon", (1.6, 2.0, 1.4), (-W / 2 - 0.5 + j * (W + 1) / 4, D / 2 - 0.6, H + 2.4), M["mur"], bev=0.1))
    o.append(cyl("bouclier", 1.8, 0.4, (0, D / 2 + 0.6, H + 0.6), M["rouge"], seg=6, rot=(math.pi / 2, 0, 0)))
    o.append(torus("bordb", 1.8, 0.22, (0, D / 2 + 0.8, H + 0.6), M["or_"], rot=(math.pi / 2, 0, 0), seg=6, sseg=4, smooth=False))
    with grp(f"ferme{k}"):
        o += herse(W - 2.4, H - 2.0, D / 2 - 0.2)
    return o, D / 2 + 1.0, 1.2


def h_forge(k):
    """2 — Écurie de forge à colombages adossée au rempart (appentis, cheminée, enclume, abreuvoir)."""
    W, D = 14.0, 12.0
    o = [box("sol", (W, D, 0.5), (0, 0, 0.25), M["planche"]),
         ico("litpaille", 4.5, (0, -0.5, 0.6), M["paille"], sub=2, scale=(1.3, 1.2, 0.22), jitter=0.1),
         box("mur_fond", (W + 1, 1.5, 9), (0, -D / 2, 4.5), M["mur"], bev=0.15),
         box("toit", (W + 3, D + 3, 0.7), (0, 0.4, 8.9), M["toit"], rot=(-0.28, 0, 0)),
         box("cheminee", (3, 3, 13), (W / 2 - 1.5, -D / 2 + 0.5, 6.5), M["mur_s"], bev=0.15),
         box("hotte", (3.8, 3.8, 0.8), (W / 2 - 1.5, -D / 2 + 0.5, 13.2), M["mur"]),
         box("enclume", (2.2, 1.0, 1.0), (-W / 2 - 2.5, D / 2 - 1, 1.7), M["fer"], bev=0.1),
         box("billot", (1.4, 1.4, 1.2), (-W / 2 - 2.5, D / 2 - 1, 0.6), M["bois"]),
         box("abreuvoir", (5, 1.8, 1.4), (W / 2 + 2.2, D / 2 - 3, 0.7), M["bois"], bev=0.1),
         box("eau", (4.6, 1.4, 0.1), (W / 2 + 2.2, D / 2 - 3, 1.35), mat("EauForge", (0.2, 0.5, 0.8), 0.05))]
    for sx in (-1, 1):
        for sy in (-1, 1):
            o.append(box("poteau", (0.9, 0.9, 9 if sy < 0 else 7.2), (sx * (W / 2), sy * (D / 2 - 0.5), (9 if sy < 0 else 7.2) / 2), M["bois"]))
        o.append(box("jambe_force", (0.5, 0.5, 4), (sx * (W / 2 - 1.2), D / 2 - 0.5, 5.8), M["bois"], rot=(0, sx * 0.7, 0)))
    o.append(box("sabliere", (W + 1, 0.8, 0.8), (0, D / 2 - 0.5, 7.3), M["bois"]))
    for j in range(4):
        o.append(box("anneau", (0.2, 0.6, 0.6), (-W / 2 + 2 + j * 3.3, -D / 2 + 0.8, 3.5), M["fer"]))
    o.append(box("enseigne", (3.5, 0.3, 2.2), (0, D / 2 - 0.2, 8.6), M["planche"]))
    o.append(ico("fer_cheval", 0.8, (0, D / 2 + 0.05, 8.6), M["or_"], sub=0, scale=(1, 0.3, 1)))
    with grp(f"ouvert{k}"):
        o.append(box("braises", (2.4, 2.4, 0.4), (W / 2 - 1.5, -D / 2 + 2.5, 0.8), M["braise"]))
        o.append(ico("flamme", 0.9, (W / 2 - 1.5, -D / 2 + 2.5, 1.6), M["feu"], sub=1, scale=(1, 1, 1.5)))
    with grp(f"ferme{k}"):
        o.append(box("bache", (W - 0.5, 0.4, 6.8), (0, D / 2 - 0.2, 3.6), M["bache"], bev=0.1))
        for s in (-1, 1):
            o.append(box("planche", (W * 0.95, 0.4, 1.0), (0, D / 2 + 0.3, 3.4), M["planche"], rot=(0, s * 0.4, 0)))
        o.append(tube("corde", [(-W / 2, D / 2 + 0.6, 5.5), (0, D / 2 + 0.8, 4.4), (W / 2, D / 2 + 0.6, 5.5)], 0.15, M["paille"], seg=5))
    return o, D / 2 + 1.0, 0.6


def h_tour(k):
    """3 — Tour-nid : tour ronde basse, le dragon vit sur la plate-forme crénelée (hauteur 8), escalier extérieur."""
    r, h = 7.5, 8.0
    o = [cyl("tour", r, h, (0, 0, 0), M["mur"], seg=16),
         cyl("anneau", r + 0.5, 0.9, (0, 0, h - 0.9), M["mur_s"], seg=16),
         cyl("plateforme", r - 0.3, 0.3, (0, 0, h), M["dalle"], seg=16),
         ico("nid", 4.2, (0, -0.5, h + 0.3), M["paille"], sub=2, scale=(1.2, 1.3, 0.22), jitter=0.12)]
    for j in range(10):
        a = j * 2 * math.pi / 10 + 0.3
        if abs(math.sin(a) - 1) < 0.25:
            continue  # ouverture vers l'avant (envol)
        o.append(box("merlon", (1.8, 1.4, 1.6), (math.cos(a) * (r - 0.4), math.sin(a) * (r - 0.4), h + 0.8), M["mur"], rot=(0, 0, a + math.pi / 2)))
    for j in range(9):  # escalier extérieur en colimaçon sur le flanc avant-gauche
        a = math.radians(-40 + j * 16)
        st = 0.9 * (j + 1)
        o.append(box("marche", (3.0, 1.8, 0.5), (math.cos(a) * (r + 1.3), math.sin(a) * (r + 1.3), st), M["dalle"], rot=(0, 0, a)))
        o.append(box("appui", (0.6, 0.6, st), (math.cos(a) * (r + 2.6), math.sin(a) * (r + 2.6), st / 2), M["mur_s"], rot=(0, 0, a)))
    o.append(box("meurtriere", (0.5, 0.3, 2.2), (0, r, 4.0), M["fer"]))
    for s in (-1, 1):
        bx, by = s * 3.6, r - 1.4
        o += [cyl("trepied", 0.2, 1.4, (bx, by, h), M["fer"], seg=5),
              cyl("coupe", 0.9, 0.7, (bx, by, h + 1.4), M["fer"], seg=8, r2=0.5, rot=(math.pi, 0, 0))]
        with grp(f"ouvert{k}"):
            o.append(ico("flamme", 0.7, (bx, by, h + 1.9), M["feu"], sub=1, scale=(1, 1, 1.7)))
    with grp(f"ferme{k}"):  # toit de planches cloué sur la plate-forme + bâche
        o.append(cyl("toit_planches", r + 0.6, 4.5, (0, 0, h + 0.2), M["planche"], seg=10, r2=1.0))
        o.append(cyl("bache", r + 0.8, 1.6, (0, 0, h + 0.1), M["bache"], seg=10))
        for j in range(4):
            a = j * math.pi / 2 + 0.4
            o.append(tube("chaine", [(math.cos(a) * (r + 0.9), math.sin(a) * (r + 0.9), h + 1.6),
                                     (math.cos(a) * (r + 0.6), math.sin(a) * (r + 0.6), h - 2)], 0.15, M["fer"], seg=5))
    return o, 2.0, h + 0.4


def h_tente(k):
    """4 — Pavillon de joute : grande tente ronde rayée rouge et or, rabats ouverts vers la cour."""
    r, h = 7.5, 7.0
    o = [cyl("plancher", r + 0.5, 0.4, (0, 0, 0), M["planche"], seg=16),
         ico("litpaille", 4.2, (0, -0.5, 0.5), M["paille"], sub=2, scale=(1.2, 1.3, 0.22), jitter=0.1),
         cyl("mat", 0.35, h + 9, (0, -1.0, 0), M["bois"], seg=6),
         cyl("toit", r + 1.2, 6.5, (0, 0, h), M["rouge"], seg=16, r2=0.4),
         torus("liseré", r + 1.1, 0.3, (0, 0, h + 0.1), M["or_"], seg=16, sseg=4, smooth=False)]
    for j in range(16):  # pans rayés (ouverts sur l'avant : +Y)
        a = j * 2 * math.pi / 16
        if math.sin(a) > 0.55:
            continue
        o.append(box("pan", (2.95, 0.25, h), (math.cos(a) * r, math.sin(a) * r, h / 2), M["rouge"] if j % 2 else M["jaune"],
                     rot=(0, 0, a + math.pi / 2)))
    for j in range(8):  # festons
        a = j * 2 * math.pi / 8
        o.append(box("feston", (5.5, 0.2, 1.2), (math.cos(a) * (r + 1.0), math.sin(a) * (r + 1.0), h - 0.4),
                     M["jaune"] if j % 2 else M["rouge"], rot=(0, 0, a + math.pi / 2)))
    o.append(box("fanion", (3.0, 0.15, 1.6), (1.5, -1.0, h + 8.3), M["jaune"]))
    for s in (-1, 1):  # rabats relevés
        o.append(box("rabat", (2.6, 0.25, h - 0.6), (s * 3.2, r * 0.85, h / 2), M["jaune"], rot=(0, 0, s * 0.9)))
        o.append(box("ratelier", (3, 0.5, 0.4), (s * (r + 2.2), 3.0, 2.6), M["bois"]))
        for j in range(3):
            o.append(cyl("lance", 0.12, 5, (s * (r + 2.2) - 1 + j, 2.8, 0.2), M["bois"], seg=5))
    with grp(f"ferme{k}"):
        for j in range(3):
            a = math.pi / 2 + (j - 1) * 0.4
            o.append(box("pan_ferme", (3.1, 0.3, h), (math.cos(a) * r, math.sin(a) * r, h / 2), M["rouge"] if j % 2 else M["jaune"],
                         rot=(0, 0, a + math.pi / 2)))
        o.append(tube("corde", [(-3, r + 0.4, 3.5), (0, r + 0.8, 3.0), (3, r + 0.4, 3.5)], 0.15, M["paille"], seg=5))
        o.append(box("barriere", (8, 0.4, 0.4), (0, r + 2.0, 1.2), M["planche"]))
        for s in (-1, 0, 1):
            o.append(box("piquet", (0.4, 0.4, 1.8), (s * 3.6, r + 2.0, 0.9), M["planche"]))
    return o, 2.2, 0.6


def h_salle(k):
    """5 — Salle voûtée d'angle (la plus grande) : arche géante, contreforts, tourelle, crâne de dragon d'or au fronton."""
    W, D, H = 17.0, 15.0, 14.0
    o = [box("estrade", (W - 1, D, 1.0), (0, -0.5, 0.5), M["dalle"], bev=0.15),
         ico("litpaille", 5.5, (0, -1.5, 1.1), M["paille"], sub=2, scale=(1.3, 1.3, 0.2), jitter=0.1),
         box("fond", (W + 3, 2.5, H + 3), (0, -D / 2 - 0.5, (H + 3) / 2), M["mur_s"])]
    for s in (-1, 1):
        o.append(box("jambage", (3.0, D, H + 3), (s * (W / 2 + 0.5), -0.5, (H + 3) / 2), M["mur"], bev=0.2))
        o.append(box("contrefort", (3.4, 4.0, H), (s * (W / 2 + 2.2), D / 2 - 1.5, H / 2), M["mur_s"], bev=0.2, rot=(0.12 * 0, 0, 0)))
        o += brasero(s * (W / 2 + 3.6), D / 2 + 2.6, k, True)
    o.append(tube("arc", B.arc_pts((0, D / 2 - 0.4, H - W / 2 + 1.2), 0, math.pi, W / 2 - 0.8, 16), 1.1, M["mur"], seg=6))
    o.append(box("couronne", (W + 6, D + 1, 1.8), (0, -0.5, H + 3.5), M["mur"], bev=0.15))
    for j in range(7):
        o.append(box("merlon", (1.8, 2.2, 1.6), (-W / 2 - 2 + j * (W + 4) / 6, D / 2 - 0.6, H + 5.2), M["mur"], bev=0.1))
    o.append(cyl("tourelle", 2.6, 8, (W / 2 + 1, -D / 2 + 1, H + 4.4), M["mur"], seg=10))
    o.append(cyl("toit_t", 3.3, 5, (W / 2 + 1, -D / 2 + 1, H + 12.4), M["toit"], seg=10, r2=0.2))
    o.append(ico("crane", 1.8, (0, D / 2 + 0.2, H + 1.6), M["or_"], sub=1, scale=(1.3, 0.8, 1.0)))
    for s in (-1, 1):
        o.append(cyl("corne", 0.6, 3.8, (s * 1.4, D / 2 + 0.2, H + 2.6), M["or_"], seg=7, r2=0.06, rot=(-0.3, s * 0.8, 0)))
        o.append(box("etendard", (2.8, 0.3, 7), (s * (W / 2 + 0.5), D / 2 + 0.4, H - 2), M["rouge"]))
    with grp(f"ferme{k}"):  # grande porte de bois à deux battants cerclée de fer
        for s in (-1, 1):
            o.append(box("battant", ((W - 2) / 2, 0.6, H - 2.5), (s * (W - 2) / 4, D / 2 - 0.3, (H - 2.5) / 2 + 1), M["planche"]))
        for j in range(3):
            o.append(box("ferrure", (W - 2, 0.8, 0.4), (0, D / 2 - 0.2, 2.5 + j * 3.5), M["fer"]))
        o.append(box("poutre", (W - 1, 1.0, 1.0), (0, D / 2 + 0.3, 6.2), M["bois"]))
        for s in (-1, 1):
            o.append(ico("lierre", 1.6, (s * (W / 2 - 1.5), D / 2 + 0.2, H - 1.5), M["lierre"], sub=1, jitter=0.25, scale=(1.2, 0.6, 1.4)))
    return o, D / 2 + 1.0, 1.5


def h_balcon(k):
    """6 — Balcon sur le chemin de ronde : plate-forme de bois sur jambes de force à 6 studs, auvent rayé, escalier."""
    W, D, h = 14.0, 13.0, 6.0
    o = [box("plateforme", (W, D, 0.8), (0, 0, h), M["planche"], bev=0.1),
         ico("nid", 4.5, (0, -0.5, h + 0.5), M["paille"], sub=2, scale=(1.2, 1.3, 0.22), jitter=0.1),
         box("mur_fond", (W + 2, 2.0, h + 9), (0, -D / 2 - 0.5, (h + 9) / 2), M["mur"], bev=0.15)]
    for sx in (-1, 1):
        o.append(box("pilier", (1.0, 1.0, h), (sx * (W / 2 - 0.6), D / 2 - 0.6, h / 2), M["bois"]))
        o.append(box("jambe", (0.6, 0.6, 6), (sx * (W / 2 - 0.6), D / 2 - 3.0, h * 0.55), M["bois"], rot=(0.65, 0, 0)))
        o.append(box("poteau", (0.6, 0.6, 7), (sx * (W / 2 - 0.6), D / 2 - 0.6, h + 3.5), M["bois"]))
        o.append(box("garde", (0.4, D - 1, 1.6), (sx * (W / 2 - 0.3), 0, h + 1.2), M["bois"]))
    for j in range(4):  # écus accrochés à la balustrade avant
        x = -W / 2 + 2.2 + j * (W - 4.4) / 3
        if abs(x) < 3:
            continue
        o.append(cyl("ecu", 1.1, 0.3, (x, D / 2 - 0.3, h + 1.4), M["rouge"] if j % 2 else M["jaune"], seg=6, rot=(math.pi / 2, 0, 0)))
    for j in range(6):  # auvent rayé
        o.append(box("auvent", (W / 6 + 0.05, D + 1, 0.25), (-W / 2 + W / 12 + j * W / 6, 0.5, h + 7.5), M["rouge"] if j % 2 else M["jaune"],
                     rot=(-0.18, 0, 0)))
    for j in range(7):  # escalier latéral
        st = h * (j + 1) / 7
        o.append(box("marche", (3.0, 1.4, 0.5), (W / 2 + 2.0, D / 2 - 1.0 - j * 1.4 + 9, st), M["planche"]))
        o.append(box("limon", (0.5, 0.5, st), (W / 2 + 3.4, D / 2 - 1.0 - j * 1.4 + 9, st / 2), M["bois"]))
    with grp(f"ferme{k}"):
        o.append(box("bache", (W + 0.6, D + 0.6, 0.4), (0, 0, h + 4.0), M["bache"], bev=0.1))
        for s in (-1, 1):
            o.append(box("bache_cote", (0.4, D + 0.6, 3.6), (s * (W / 2 + 0.3), 0, h + 2.2), M["bache"]))
        o.append(box("bache_av", (W + 0.6, 0.4, 3.6), (0, D / 2 + 0.3, h + 2.2), M["bache"]))
        o.append(tube("chaine", [(W / 2 + 0.8, D / 2 + 9.5, 1.5), (W / 2 + 2, D / 2 + 9.8, 0.6), (W / 2 + 3.2, D / 2 + 9.5, 1.5)], 0.15, M["fer"], seg=5))
    return o, 1.5, h + 0.9


def donjon():
    """Donjon au fond : il porte les habitats 7 (grand portail) et 8 (terrasse haute) — le repère de la forteresse."""
    o = [box("donjon", (30, 9, 24), (0, 0, 12), M["mur"], bev=0.2),
         box("couronne", (32, 11, 1.6), (0, 0, 24.5), M["mur_s"], bev=0.1)]
    for j in range(9):
        o.append(box("merlon", (1.9, 1.6, 1.8), (-14 + j * 3.5, 4.8, 26.2), M["mur"], bev=0.1))
    for s in (-1, 1):
        o.append(cyl("tour", 4.2, 28, (s * 15.5, 0, 0), M["mur"], seg=12))
        o.append(cyl("toit", 5.2, 9, (s * 15.5, 0, 28), M["toit"], seg=12, r2=0.2))
        o.append(ico("pointe", 0.7, (s * 15.5, 0, 37.3), M["or_"], sub=1))
    o.append(box("blason", (6, 0.6, 7), (0, 4.8, 19.5), M["rouge"]))
    o.append(ico("blason_or", 2.0, (0, 5.2, 19.5), M["or_"], sub=0, scale=(1, 0.3, 1.3)))
    for s in (-1, 1):
        o.append(cyl("corne", 0.9, 5, (s * 3.8, 4.8, 22.5), M["or_"], seg=8, r2=0.1, rot=(-0.4, s * 0.7, 0)))
        o.append(box("fenetre", (1.4, 0.4, 3), (s * 9, 4.6, 18), M["fer"]))
    parent(o, "Donjon", P(0, 0.3, 49.5), 0)
    banner("BanniereDonjon", P(-15.5, 0.3, 49.5), 44, M["fer"], M["rouge"], M["or_"], 0.3)


def h_portail(k):
    """7 — Grand portail au pied du donjon (gauche) : niche profonde, herse dorée relevée, dragon de prestige."""
    W, D, H = 13.0, 10.0, 13.0
    o = [box("estrade", (W, D, 0.8), (0, 0, 0.4), M["dalle"], bev=0.1),
         ico("litpaille", 4.6, (0, -0.5, 0.9), M["paille"], sub=2, scale=(1.2, 1.3, 0.22), jitter=0.1),
         box("fond", (W + 2, 1.5, H + 4), (0, -D / 2 - 0.3, (H + 4) / 2), M["mur_s"])]
    for s in (-1, 1):
        o.append(box("jambage", (2.4, D, H + 4), (s * (W / 2 + 0.4), 0, (H + 4) / 2), M["mur"], bev=0.15))
        o.append(cyl("colonne", 0.9, H, (s * (W / 2 - 1.2), D / 2 - 0.3, 0), M["or_"], seg=10))
    o.append(tube("arc", B.arc_pts((0, D / 2 - 0.2, H - W / 2 + 1.2), 0, math.pi, W / 2 - 0.6, 16), 1.0, M["or_"], seg=6))
    o.append(box("linteau", (W + 4, D, 2.4), (0, 0, H + 3), M["mur"], bev=0.1))
    with grp(f"ouvert{k}"):
        for j in range(int((W - 2) / 1.4)):
            o.append(box("herse_or", (0.2, 0.2, 2.4), (-W / 2 + 1.6 + j * 1.4, D / 2 - 0.4, H + 0.6), M["or_"]))
    with grp(f"ferme{k}"):
        o += herse(W - 1.6, H - 0.6, D / 2 - 0.1)
    return o, D / 2 + 0.5, 1.2


def h_terrasse(k):
    """8 — Terrasse haute du donjon (droite, hauteur 11) : le perchoir le plus haut, vue sur toute la cour."""
    W, D, h = 13.0, 11.0, 11.0
    o = [box("socle", (W, D, h), (0, 0, h / 2), M["mur"], bev=0.15),
         box("dalle", (W - 0.6, D - 0.6, 0.3), (0, 0, h + 0.1), M["dalle"]),
         ico("nid", 4.4, (0, -0.5, h + 0.4), M["paille"], sub=2, scale=(1.2, 1.3, 0.22), jitter=0.1),
         box("porte", (3.5, 0.4, 5.5), (0, D / 2 + 0.05, 2.75), M["planche"]),
         tube("arcp", B.arc_pts((0, D / 2 + 0.1, 5.5), 0, math.pi, 1.75, 8), 0.3, M["mur_s"], seg=5)]
    for j in range(8):
        a = j * 2 * math.pi / 8
        x, y = math.cos(a) * (W / 2 - 0.5), math.sin(a) * (D / 2 - 0.5)
        if y > 3:
            continue
        o.append(box("merlon", (1.6, 1.6, 1.8), (x, y, h + 1.0), M["mur"], bev=0.1))
    for j in range(10):  # escalier droit accolé (côté donjon)
        st = h * (j + 1) / 10
        o.append(box("marche", (3, 1.6, 0.5), (W / 2 + 1.6, D / 2 - 1 - j * 0.95, st), M["dalle"]))
    o.append(box("limon", (3, D, 0.6), (W / 2 + 1.6, -0.4, h * 0.45), M["mur_s"], rot=(0.85, 0, 0)))
    with grp(f"ferme{k}"):
        o.append(cyl("toit_planches", W * 0.62, 4.0, (0, 0, h + 0.3), M["planche"], seg=8, r2=0.8))
        o.append(cyl("bache", W * 0.66, 1.4, (0, 0, h + 0.2), M["bache"], seg=8))
        for s in (-1, 1):
            o.append(ico("lierre", 1.5, (s * (W / 2 - 1), D / 2, h - 1.5), M["lierre"], sub=1, jitter=0.25, scale=(1.2, 0.6, 1.5)))
    return o, 1.0, h + 0.5


donjon()

# (numéro, x, z, point visé, constructeur, taille du dragon, nom)
HABS = [
    (1, -44.5, -30.0, (0, -30), h_alcove, "Moyen", "Alcôve du rempart"),
    (2, 44.0, -30.0, (0, -30), h_forge, "Petit", "Écurie de forge"),
    (3, -42.0, 2.0, (0, 2), h_tour, "Grand", "Tour-nid"),
    (4, 41.5, 2.0, (0, 2), h_tente, "Moyen", "Pavillon de joute"),
    (5, -35.0, 34.0, (0, 6), h_salle, "Gros", "Salle voûtée"),
    (6, 37.0, 37.0, (6, 10), h_balcon, "Moyen", "Balcon du chemin de ronde"),
    (7, -7.0, 39.5, (-4, 0), h_portail, "Grand", "Portail du donjon"),
    (8, 9.0, 39.5, (4, 0), h_terrasse, "DemiGrand", "Terrasse du donjon"),
]
FRONT = B.poser_habitats(HABS, OM, plan, M["fer"], M["bois"], M["txt"], M["or_"])
B.allees(FRONT, C, 12, M["dalle"])


# ---------------------------------------------------------------- creuset-brasier (collecteur d'orbes)
def creuset():
    o = [cyl("marche1", 10, 0.6, (0, 0, 0), M["mur_s"], seg=8),
         cyl("marche2", 8.4, 0.6, (0, 0, 0.6), M["dalle"], seg=8),
         cyl("braises", 5.5, 0.3, (0, 0, 1.2), M["braise"], seg=8)]
    for k in range(4):
        a = math.pi / 4 + k * math.pi / 2
        c, s = math.cos(a), math.sin(a)
        pts = [(c * 6.5, s * 6.5, 1.2), (c * 6.8, s * 6.8, 3.0), (c * 5.6, s * 5.6, 5.0), (c * 4.2, s * 4.2, 6.2)]
        o.append(tube("patte", pts, 0.9, M["or_"], r_end=0.55))
        for g in (-0.35, 0, 0.35):
            o.append(cyl("griffe", 0.35, 1.4, (math.cos(a + g) * 7.4, math.sin(a + g) * 7.4, 1.2), M["fer"], seg=5, r2=0.05,
                         rot=(math.sin(a + g) * -1.0, math.cos(a + g) * 1.0, 0)))
    o.append(uvs("coupe", 5.0, (0, 0, 8.6), M["or_"], scale=(1, 1, 0.62), seg=16, rings=10, smooth=False))
    o.append(torus("levre", 5.0, 0.5, (0, 0, 9.3), M["or_"], seg=16, sseg=6, smooth=False))
    o.append(cyl("fonte", 4.6, 0.3, (0, 0, 9.0), M["fonte"], seg=16))
    for k in range(8):
        a = k * 2.2
        o.append(orb((math.cos(a) * (0.6 + k * 0.4), math.sin(a) * (0.6 + k * 0.4), 9.8 + (k % 3) * 0.5), 0.8, OM[k % 3]))
    for k in range(5):
        o.append(ico("flamme", 0.7, (R.uniform(-3, 3), R.uniform(-3, 3), 10.4 + R.uniform(0, 1.5)), M["feu"], sub=1, scale=(1, 1, 1.8)))
    parent(o, "Creuset", P(C[0], 0.3, C[1]), 0)


creuset()


def incubateur():
    x, z = INCUB
    o = [box("foyer", (8, 6, 1.6), (0, 0, 0.8), M["mur"], bev=0.2),
         box("braises", (6.4, 4.4, 0.3), (0, 0, 1.65), M["braise"]),
         uvs("oeuf", 1.1, (0, 0, 3.4), M["oeuf"], scale=(1.3, 1.3, 1.75))]
    for k in range(6):
        a = k * math.pi / 6
        pts = [(2.9 * math.cos(a) * math.cos(t), 2.9 * math.sin(a) * math.cos(t), 1.8 + 4.4 * math.sin(t))
               for t in [math.pi * j / 12 for j in range(13)]]
        o.append(tube("barreau", pts, 0.14, M["fer"], seg=5))
    o.append(torus("cerclage", 2.9, 0.2, (0, 0, 1.9), M["or_"], seg=16, sseg=5))
    o.append(box("hotte", (4, 4, 0.6), (0, -1.6, 8.4), M["fer"]))
    o.append(cyl("cheminee", 0.9, 4.0, (0, -1.6, 8.6), M["mur_s"], seg=8))
    for s in (-1, 1):
        o.append(box("montant", (0.6, 0.6, 8.4), (s * 1.8, -3.0, 4.2), M["bois"]))
    parent(o, "CouveuseForge", P(x, 0.3, z), yaw_to(INCUB, (0, -40)))


with grp("decor_av"):
    incubateur()


def station():
    x, z = STATION
    o = [box("estrade", (12, 10, 0.5), (0, 0, 0.25), M["dalle"], bev=0.15),
         box("sable", (10, 8, 0.52), (0, 0, 0.27), M["sable"])]
    for s in (-1, 1):
        o.append(box("montant", (0.9, 0.9, 6.5), (s * 4, 2.6, 3.25), M["bois"], bev=0.08))
        o.append(cyl("disque", 1.4, 0.7, (s * 2.6, 2.6, 5.2), M["fer"], seg=12, rot=(0, math.pi / 2, 0)))
    o.append(cyl("barre", 0.22, 9.4, (-4.7, 2.6, 5.2), M["fer"], seg=6, rot=(0, math.pi / 2, 0)))
    o.append(cyl("mannequin", 0.25, 4.0, (-3.5, -2.5, 0.5), M["bois"], seg=6))
    o.append(uvs("sac", 0.9, (-3.5, -2.5, 3.2), M["paille"], scale=(1, 1, 1.5)))
    parent(o, "CourDArmes", P(x, 0.0, z), yaw_to(STATION, (0, -45)))
    banner("BanniereForce", P(x + 6.5, 0.0, z + 3), 9, M["fer"], M["rouge"], M["or_"], 0.6)


station()


def vente():
    x, z = VENTE
    o = [box("comptoir", (7, 2.4, 2.6), (0, 0, 1.3), M["bois"], bev=0.2),
         box("plateau", (7.4, 2.8, 0.3), (0, 0, 2.7), M["or_"])]
    for s in (-1, 1):
        o.append(box("poteau", (0.5, 0.5, 6.5), (s * 3.4, -1.0, 3.25), M["bois"]))
    o.append(box("auvent", (8.4, 4.2, 0.4), (0, 0.2, 6.6), M["rouge"], rot=(0.3, 0, 0)))
    for k in range(3):
        o.append(orb((-2.4 + k * 1.6, 0.3, 3.4), 0.6, OM[k]))
    parent(o, "ComptoirVente", P(x, 0.3, z), yaw_to(VENTE, (0, -60)))


with grp("decor_av"):
    vente()
plan["elements"] = [dict(type="collecteur", x=C[0], z=C[1], r=10, nom="Creuset-brasier"),
                    dict(type="incubateur", x=INCUB[0], z=INCUB[1], r=5, nom="Couveuse de forge"),
                    dict(type="vente", x=VENTE[0], z=VENTE[1], r=4, nom="Comptoir"),
                    dict(type="station", x=STATION[0], z=STATION[1], r=6.5, nom="Cour d'armes (Force)"),
                    dict(type="entree", x=0, z=-55, r=22, nom="Porte fortifiée")]

# ---------------------------------------------------------------- chemins, jardinières, vie
path([(0, -56), (0, -9)], 7, M["dalle"], sz=(1.1, 1.5))
path([(0, -88), (0, -56)], 6, M["dalle"], sz=(1.1, 1.5))
path([(-6, -45), (-11, -41)], 3, M["dalle"])
path([(-8, -58), (-29, -67)], 3, M["dalle"])
path([(6, -45), (11, -41)], 3, M["dalle"])
for x, z in ((-30, -46), (30, -46)):
    box("jardiniere", (6, 2.4, 1.4), P(x, 0.7, z), M["mur"], bev=0.15)
    box("terre", (5.4, 1.8, 0.2), P(x, 1.4, z), M["herbe"])
    for k in range(6):
        ico("fleur", 0.55, P(x - 2.3 + k * 0.9, 1.9, z + R.uniform(-0.4, 0.4)), R.choice([M["fl_r"], M["fl_j"]]), sub=1)
for x, z, rr in ((-20, -14, 5), (21, -14, 5)):
    cyl("pelouse", rr, 0.35, P(x, 0.05, z), M["herbe"], seg=10)
    B.flowers(x, z, rr * 0.8, 6, [M["fl_r"], M["fl_j"]], 0.3)
for x, z in ((-75, -20), (78, -30), (-82, 40), (82, 35), (-70, -95), (72, -100), (0, 82), (-40, 80), (45, 82), (-78, -60), (80, -62)):
    tree("vill", P(x, 0, z), R.uniform(12, 17), M["ecorce"], M["feuille"])
with grp("lezard"):
    B.lizard_at(4.0, -24, VENTE, M["orbe_o"])

# ---------------------------------------------------------------- vol, personnages, échelle, rendus
B.vols(FRONT, C, 13.0, M["trace"], 3, "Grand", OM)
ECH_CAM, ECH_LENS = B.echelle((-27.0, -22.0), (2.0, -36.0), M)
B.sky_and_sun(scene, warm=1.0)
B.write_plan4(os.path.join(OUT, "forteresse_plan.json"), "forteresse", plan)
B.vues_standard("forteresse", OUT, FAST, FRONT, (P(64, 64, -112), P(-3, 2, -2), 26), [(1, (10.0, -2.5)), (5, (11.0, -6.0))], 3,
                (P(18, 16, -36), P(-18, 13, 4), 24),
                dict(n=1, cam=ECH_CAM, lens=ECH_LENS, cache=["dr1", "decor_av", "lezard"]))
print("[bases_v4] forteresse terminée")
