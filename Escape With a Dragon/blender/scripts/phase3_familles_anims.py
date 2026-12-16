# Phase 3 — animations de comportement pour les 5 autres jeux d'animations (Wyverne, Serpentin, Hydre, Amphiptère,
# Raie), adaptées à chaque morphologie. Les actions existantes ne sont PAS modifiées : on ajoute de nouvelles Actions
# et on enregistre une COPIE du .blend.
#
# Principe : chaque nouvelle pose = décalages (rotations en axes du personnage, comme lib_creature.Poser) appliqués
# PAR-DESSUS une pose de base échantillonnée dans une action existante :
#   * gestes au sol / au perchoir : « Repos » à l'image 0 (début et fin proches du Repos → fondus de 0,25 s doux) ;
#   * Collecte et Dépôt (joués EN VOL, poids 0,65 sur la boucle de vol) : « Plane » (ou « Nage » pour le serpentin)
#     échantillonné en boucle, pour que les ailes / le corps ne soient pas tirés vers une pose de sol en plein vol.
#
# Usage (Blender en arrière-plan uniquement) :
#   blender -b <jeu.blend> -P phase3_familles_anims.py -- <Jeu> <sortie.blend> <dossier_images_planche>
#     Jeu ∈ Wyverne | Serpentin | Hydre | Amphiptere | Raie
#   puis : blender -b <sortie.blend> -P export_anims.py -- <dossier_export>
#   planche (Python système + Pillow) : python phase3_familles_anims.py planche <dossier_images> <prefixe_sortie>
import sys, os, math

try:
    import bpy
    from mathutils import Vector, Quaternion
except ImportError:  # mode « planche » hors de Blender
    bpy = None

X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)
S, C = math.sin, math.cos
PI2 = 2 * math.pi
TEMPS = (0.0, 0.25, 0.5, 0.75)
VUES = (-50, -90)  # trois quarts avant, profil


def clamp(x, a=0.0, b=1.0):
    return max(a, min(b, x))


def env(t, monte=0.3, descend=0.25):
    """0 → 1 → 0 : montée douce, palier, retour doux (vaut 0 à t=0 et à t=1)."""
    if t <= 0 or t >= 1:
        return 0.0
    if t < monte:
        return S(t / monte * math.pi / 2) ** 2
    if t > 1 - descend:
        return S((1 - t) / descend * math.pi / 2) ** 2
    return 1.0


def bosse(t, a, b):
    """Impulsion douce entre a et b (0 ailleurs)."""
    if t <= a or t >= b:
        return 0.0
    return S((t - a) / (b - a) * math.pi) ** 2


def decal(t, d, span=0.8):
    """Temps décalé (têtes de l'hydre désynchronisées) : 0 à t=0, 1 à t=1 pour tout d dans [0, 1-span]."""
    return clamp((t - d) / span)


def M(*ds):
    out = {}
    for d in ds:
        for k, v in d.items():
            if k == "__root":
                o = out.get(k, (0.0, 0.0, 0.0))
                out[k] = (o[0] + v[0], o[1] + v[1], o[2] + v[2])
            else:
                out[k] = out.get(k, []) + list(v)
    return out


def R(x=0.0, y=0.0, z=0.0):
    """Translation de l'os racine, en axes MONDE (Z = haut, -Y = avant)."""
    return {"__root": (x, y, z)}


# ---------------------------------------------------------------- briques communes (squelettes « standard »)
def cou(px=0.0, yz=0.0, ry=0.0, w=(0.4, 0.3, 0.3)):
    """Cou + tête : px > 0 baisse le museau, yz tourne, ry penche la tête."""
    return {"Cou1": [(X, px * w[0]), (Z, yz * w[0])], "Cou2": [(X, px * w[1]), (Z, yz * w[1])],
            "Tete": [(X, px * w[2]), (Z, yz * w[2]), (Y, ry)]}


def gueule(a):
    return {"Machoire": [(X, -a)]}


def ail(up=0.0, sweep=0.0, fore=0.0, fingers=0.0, spread=0.0, fold=0.0, cotes=(".L", ".R")):
    """Décalage des ailes (même convention que wings() du prototype, mais RELATIF à la pose de base)."""
    p = {}
    for c in cotes:
        g = 1 if c == ".L" else -1
        p["AileBras" + c] = [(Y, -g * up), (Z, g * sweep)]
        p["AileAvantBras" + c] = [(Y, -g * fore), (Z, -g * fold)]
        for i in range(4):
            p[f"Doigt{i + 1}{c}"] = [(Y, -g * fingers), (Z, g * (spread * (i - 1.5) + fold * (0.95 + 0.02 * i)))]
    return p


def onde_aile(ph, a, cotes=(".L", ".R"), dec=1.0):
    """Ondulation de raie : la vague court de l'épaule au bout de l'aile."""
    p = {}
    for c in cotes:
        g = 1 if c == ".L" else -1
        p["AileBras" + c] = [(Y, -g * a * S(ph))]
        p["AileAvantBras" + c] = [(Y, -g * a * 1.1 * S(ph - dec))]
        p["Doigt1" + c] = [(Y, -g * a * 1.2 * S(ph - 2 * dec))]
    return p


def queue(ph, amp=8.0, pitch=0.0, pas=0.7, n=5):
    return {f"Queue{i + 1}": [(Z, amp * S(ph - i * pas)), (X, pitch)] for i in range(n)}


def queue_courbe(z=0.0, x=0.0, croissant=0.0):
    return {f"Queue{i + 1}": [(Z, z + croissant * i), (X, x)] for i in range(5)}


def jambes4(ph, amp, lift):
    """Quadrupède, allure diagonale. Une cuisse qui tourne en X positif recule : le pied se lève pendant que la
    patte revient vers l'avant (cos < 0), il est posé pendant la poussée."""
    d = {}
    for s, dec in ((".L", 0.0), (".R", math.pi)):
        a = ph + dec
        b = ph + dec + math.pi
        d["Cuisse" + s] = [(X, amp * S(a))]
        d["Tibia" + s] = [(X, lift * max(0.0, -C(a)))]
        d["Pied" + s] = [(X, -0.5 * lift * max(0.0, -C(a)))]
        d["Epaule" + s] = [(X, amp * S(b))]
        d["AvantBras" + s] = [(X, -lift * max(0.0, -C(b)))]
        d["Main" + s] = [(X, 0.6 * lift * max(0.0, -C(b)))]
    return d


def jambes2(ph, amp, lift):
    """Bipède (wyverne) : pattes arrière en opposition."""
    d = {}
    for s, dec in ((".L", 0.0), (".R", math.pi)):
        a = ph + dec
        d["Cuisse" + s] = [(X, amp * S(a))]
        d["Tibia" + s] = [(X, lift * max(0.0, -C(a)))]
        d["Pied" + s] = [(X, -0.5 * lift * max(0.0, -C(a)))]
    return d


def couche4():
    d = {}
    for s in (".L", ".R"):
        d["Cuisse" + s] = [(X, 50)]; d["Tibia" + s] = [(X, 70)]; d["Pied" + s] = [(X, -60)]
        d["Epaule" + s] = [(X, -40)]; d["AvantBras" + s] = [(X, -60)]; d["Main" + s] = [(X, 70)]
    return d


# ================================================================ WYVERNE (Orageante ; aussi la famille Spectral)
# Bipède : pattes arrière seulement, ailes-bras qui servent d'appui. Caractère : fier, vif, très « oiseau de proie ».
def wyverne():
    A = {}

    def collecte(f):  # en vol : pique, serres en avant, gueule qui claque sur l'orbe
        t = f / 36
        k = env(t, 0.35, 0.3)
        serre = bosse(t, 0.15, 0.75)
        gu = 30 * bosse(t, 0.2, 0.5) + 5 * env(t, 0.5, 0.3) * (t > 0.45)
        return M(cou(42 * k), gueule(gu), ail(up=14 * k, fore=-10 * k, fingers=6 * k),
                 {"Torse": [(X, 8 * k)], "Bassin": [(X, -6 * k)]},
                 {f"Cuisse{s}": [(X, -38 * serre)] for s in (".L", ".R")},
                 {f"Tibia{s}": [(X, -22 * serre)] for s in (".L", ".R")},
                 {f"Pied{s}": [(X, -30 * bosse(t, 0.15, 0.45) + 18 * bosse(t, 0.4, 0.8))] for s in (".L", ".R")},
                 queue(t * 6, 5 * k, -8 * k))
    A["Collecte"] = (36, collecte, "vol", 1)

    def depot(f):  # en vol : freine (ailes relevées), pattes tendues, desserre la gueule, petit hochement
        t = f / 36
        k = env(t, 0.35, 0.35)
        lache = 24 * bosse(t, 0.3, 0.6)
        hoche = 9 * bosse(t, 0.62, 0.92)
        return M(cou(30 * k + hoche), gueule(4 * k + lache), ail(up=22 * k, fore=-14 * k, fingers=10 * k, spread=3 * k),
                 {f"Cuisse{s}": [(X, -28 * k)] for s in (".L", ".R")},
                 {f"Pied{s}": [(X, -15 * k)] for s in (".L", ".R")}, queue(t * 5, 6 * k, -10 * k))
    A["Depot"] = (36, depot, "vol", 1)

    def regard(f):  # tête de rapace : tourne par saccades, l'aile du côté regardé frémit
        t = f / 72
        tour = 42 * S(t * PI2) * env(t, 0.1, 0.1)
        sac = 6 * S(t * 6 * PI2) * env(t, 0.1, 0.1)
        return M(cou(-6 * abs(S(t * PI2)), tour + sac, 8 * S(t * PI2)), {"Torse": [(Z, 0.15 * tour)]},
                 ail(up=6 * max(0, S(t * PI2)), cotes=(".L",)), ail(up=6 * max(0, -S(t * PI2)), cotes=(".R",)),
                 queue(t * 4, 6, 0))
    A["Regard"] = (72, regard, "repos", 2)

    def secoue(f):
        t = f / 36
        e = S(t * math.pi) ** 2
        v = 14 * e * S(t * 7 * PI2)
        return M({"Cou1": [(Y, v)], "Cou2": [(Y, v * 0.5)], "Tete": [(Y, -v * 0.9)], "Torse": [(Y, v * 0.45)],
                  "Bassin": [(Y, -v * 0.25)]}, ail(up=16 * e, fold=-30 * e, fingers=8 * e * S(t * 14 * math.pi)),
                 {f"Queue{i + 1}": [(Z, v * (0.6 + 0.25 * i))] for i in range(5)})
    A["Secoue"] = (36, secoue, "repos", 1)

    def toilettage(f):  # relève l'aile gauche, se retourne et la lisse du bec
        t = f / 72
        k = env(t, 0.28, 0.25)
        croc = 9 * max(0.0, S(t * 10 * math.pi)) * bosse(t, 0.25, 0.78)
        lisse = 10 * S(t * 3 * PI2) * bosse(t, 0.25, 0.78)
        return M(cou(10 * k, 105 * k + lisse, 10 * k), gueule(croc), {"Torse": [(Z, 12 * k)], "Ventre": [(Z, 6 * k)]},
                 ail(up=22 * k, sweep=-18 * k, fold=-20 * k, cotes=(".L",)), queue(t * 4, 5, 0))
    A["Toilettage"] = (72, toilettage, "repos", 2)

    def etirement(f):  # se penche sur ses poignets, ailes grandes ouvertes vers le ciel, cou tendu
        t = f / 60
        k = env(t, 0.4, 0.3)
        return M(ail(up=38 * k, sweep=-25 * k, fold=-110 * k, fore=10 * k, fingers=16 * k, spread=6 * k),
                 cou(-22 * k, w=(0.2, 0.4, 0.4)), gueule(12 * k), {"Torse": [(X, 10 * k)], "Bassin": [(X, -4 * k)]},
                 {f"Cuisse{s}": [(X, 8 * k)] for s in (".L", ".R")}, queue_courbe(x=4 * k), R(z=-0.12 * k))
    A["Etirement"] = (60, etirement, "repos", 2)

    def baillement(f):
        t = f / 48
        k = env(t, 0.45, 0.3)
        return M(cou(-24 * k, 0, 6 * k), gueule(42 * k), ail(up=8 * k, fold=-12 * k), queue(t * 3, 4, 2 * k))
    A["Baillement"] = (48, baillement, "repos", 2)

    def sommeil(f):  # accroupi, ailes refermées en manteau, tête posée sur le flanc, queue enroulée
        ph = f / 96 * PI2
        r = S(ph)
        return M({f"Cuisse{s}": [(X, -40)] for s in (".L", ".R")}, {f"Tibia{s}": [(X, 62)] for s in (".L", ".R")},
                 {f"Pied{s}": [(X, -22)] for s in (".L", ".R")},
                 cou(40, 70, 18, w=(0.35, 0.35, 0.3)), {"Tete": [(X, 1.5 * r)]},
                 {"Ventre": [(X, 2.5 * r)], "Torse": [(X, 1.5 * r)]}, ail(up=-10 + 2 * r, sweep=6, fold=12),
                 queue_courbe(z=20, x=2, croissant=4), {"Queue5": [(Z, 2 * S(ph - 1))]}, R(z=-0.55))
    A["Sommeil"] = (96, sommeil, "repos", 4)

    def content(f):  # sautille, ouvre les ailes, cri joyeux
        t = f / 36
        saut = bosse(t, 0.05, 0.5)
        sec = 0.5 * bosse(t, 0.5, 0.85)
        h = saut + sec
        return M(ail(up=30 * h, fold=-60 * h, fingers=10 * h, spread=3 * h), queue(t * 16, 16 * env(t, 0.1, 0.2), -4),
                 cou(-14 * h, 0, 10 * S(t * 4 * math.pi) * env(t, 0.1, 0.2)), gueule(14 * bosse(t, 0.1, 0.4)),
                 {f"Cuisse{s}": [(X, -18 * h)] for s in (".L", ".R")}, {f"Tibia{s}": [(X, 30 * h)] for s in (".L", ".R")},
                 R(z=0.45 * h))
    A["Content"] = (36, content, "repos", 1)

    def salut(f):  # se dresse, penche la tête, deux battements d'ailes larges
        t = f / 48
        k = env(t, 0.2, 0.3)
        bat = bosse(t, 0.12, 0.32) + bosse(t, 0.32, 0.52)
        return M(ail(up=32 * bat, fold=-80 * bat, fingers=12 * bat, spread=4 * bat), queue(t * 18, 14 * k, -6 * k),
                 cou(-16 * k, 0, 18 * k * S(t * math.pi)), gueule(10 * bosse(t, 0.15, 0.45)),
                 {"Torse": [(X, -8 * k)], "Bassin": [(X, -4 * k)]}, R(z=0.06 * bat))
    A["Salut"] = (48, salut, "repos", 1)

    def caresse(f):  # tend la tête, la frotte contre la main, ailes détendues, queue qui ondule lentement
        t = f / 72
        k = env(t, 0.25, 0.25)
        fr = 11 * k * S(t * 3 * PI2)
        return M(cou(18 * k, 14 * k, 20 * k + fr), gueule(3 * k), ail(up=-6 * k, fold=8 * k),
                 queue(t * 12, 6 + 10 * k, -2 * k), {"Torse": [(X, 5 * k), (Z, 5 * k)]})
    A["Caresse"] = (72, caresse, "repos", 2)

    def flaire(f):  # penché sur ses poignets, museau au sol, petits coups de nez
        t = f / 48
        k = env(t, 0.25, 0.25)
        cote = 16 * k * S(t * PI2)
        ren = 3 * k * S(t * 16 * math.pi)
        return M(cou(48 * k + ren, cote), {"Torse": [(X, 10 * k)]}, ail(up=-4 * k, sweep=6 * k),
                 queue(t * 5, 5, 6 * k), R(z=-0.08 * k))
    A["Flaire"] = (48, flaire, "repos", 1)

    def gratte(f):  # gratte le sol de la patte arrière droite, trois fois, comme un oiseau
        t = f / 48
        k = env(t, 0.2, 0.25)
        coup = max(0.0, S(t * 3 * PI2)) * k
        return M({"Cuisse.R": [(X, -18 * k + 40 * coup)], "Tibia.R": [(X, 25 * k - 20 * coup)], "Pied.R": [(X, 30 * coup)],
                  "Cuisse.L": [(X, -6 * k)], "Torse": [(Y, -5 * k)], "Bassin": [(Y, -4 * k)]},
                 cou(26 * k, -40 * k, 8 * k), ail(up=6 * k, cotes=(".R",)), queue(t * 6, 6, 4 * k))
    A["Gratte"] = (48, gratte, "repos", 1)

    def marche(f):  # bipède, poignets des ailes en appui alterné (diagonale avec la patte opposée)
        ph = f / 48 * PI2
        return M(jambes2(ph, 24, 40), {"AileBras.L": [(X, 12 * S(ph + math.pi))], "AileBras.R": [(X, 12 * S(ph))]},
                 {"Torse": [(Z, 5 * S(ph)), (Y, 3 * S(ph))], "Bassin": [(Y, -3 * S(ph))]},
                 cou(4 * S(2 * ph), -4 * S(ph)), queue(ph, 10, 2), R(z=0.06 * abs(S(ph)) - 0.03))
    A["Marche"] = (48, marche, "repos", 2)

    def course(f):  # buste penché, ailes à demi ouvertes pour l'équilibre
        ph = f / 24 * PI2
        return M(jambes2(ph, 40, 60), ail(up=16 + 8 * S(ph), fold=-45, fingers=4),
                 {"Torse": [(X, 8 + 3 * S(2 * ph))], "Bassin": [(X, 6)]}, cou(-6, 0, 0),
                 queue(ph, 12, 2), R(z=0.14 * abs(S(ph)) - 0.05))
    A["Course"] = (24, course, "repos", 1)
    return A


# ================================================================ HYDRE : quadrupède à trois têtes désynchronisées
def lat(c, px=0.0, yz=0.0, ry=0.0, g=0.0):
    """Cou latéral de l'hydre (c = « .L » ou « .R ») ; yz > 0 : vers l'extérieur pour .L (vers +X)."""
    return {"CouA" + c: [(X, px * 0.4), (Z, yz * 0.4)], "CouB" + c: [(X, px * 0.3), (Z, yz * 0.3)],
            "TeteL" + c: [(X, px * 0.3), (Z, yz * 0.3), (Y, ry)], "MachoireL" + c: [(X, -g)]}


def hydre():
    A = {}

    def trois(t, fn, dl=(0.0, 0.1, 0.18)):
        """fn(tt, qui) -> (px, yz, ry, g) ; qui = 'C', 'L', 'R' ; chaque tête à son propre temps."""
        out = {}
        span = 1.0 - max(dl)
        for qui, d in zip(("C", "L", "R"), dl):
            px, yz, ry, g = fn(decal(t, d, span), qui)
            if qui == "C":
                out = M(out, cou(px, yz, ry), gueule(g))
            else:
                out = M(out, lat("." + qui, px, yz, ry, g))
        return out

    def collecte(f):  # en vol : les trois têtes plongent, la centrale saisit l'orbe, les autres claquent dans le vide
        t = f / 36
        k = env(t, 0.35, 0.3)
        tetes = trois(t, lambda tt, q: (40 * env(tt, 0.35, 0.3), {"C": 0, "L": -12, "R": 12}[q] * env(tt, 0.3, 0.3), 0,
                                         28 * bosse(tt, 0.2, 0.5)), (0.0, 0.06, 0.14))
        return M(tetes, ail(up=10 * k, fore=-8 * k), {f"Epaule{s}": [(X, -45 * bosse(t, 0.1, 0.8))] for s in (".L", ".R")},
                 {f"AvantBras{s}": [(X, 40 * bosse(t, 0.1, 0.8))] for s in (".L", ".R")}, queue(t * 6, 5 * k, -6 * k))
    A["Collecte"] = (36, collecte, "vol", 1)

    def depot(f):
        t = f / 36
        k = env(t, 0.35, 0.35)
        tetes = trois(t, lambda tt, q: (28 * env(tt, 0.3, 0.35) + 8 * bosse(tt, 0.6, 0.9),
                                         {"C": 0, "L": 20, "R": 20}[q] * env(tt, 0.3, 0.3), 0,
                                         (24 if q == "C" else 8) * bosse(tt, 0.3, 0.6)), (0.0, 0.12, 0.05))
        return M(tetes, ail(up=18 * k, fore=-12 * k, fingers=8 * k),
                 {f"Epaule{s}": [(X, -30 * k)] for s in (".L", ".R")}, {f"Cuisse{s}": [(X, -25 * k)] for s in (".L", ".R")},
                 queue(t * 5, 6 * k, -8 * k))
    A["Depot"] = (36, depot, "vol", 1)

    def regard(f):  # chaque tête guette une direction différente, à son rythme
        t = f / 72
        def fn(tt, q):
            e = env(tt, 0.15, 0.15)
            if q == "C":
                return (-6 * e, 38 * S(tt * PI2) * e, 6 * S(tt * PI2) * e, 0)
            if q == "L":
                return (-10 * e, 40 * S(tt * 1.5 * PI2 + 1) * e, 0, 0)
            return (-12 * e * S(tt * math.pi), -35 * S(tt * PI2 + 0.7) * e, 0, 6 * bosse(tt, 0.6, 0.75))
        return M(trois(t, fn, (0.0, 0.05, 0.15)), queue(t * 4, 6, 2), {"Torse": [(Z, 4 * S(t * PI2))]})
    A["Regard"] = (72, regard, "repos", 2)

    def secoue(f):  # s'ébroue comme un chien ; les trois cous fouettent avec un retard chacun
        t = f / 36
        e = S(t * math.pi) ** 2
        def fn(tt, q):
            ee = S(tt * math.pi) ** 2
            return (0, 22 * ee * S(tt * 7 * PI2), 12 * ee * S(tt * 7 * PI2 + 1), 0)
        v = 12 * e * S(t * 7 * PI2)
        return M(trois(t, fn, (0.0, 0.04, 0.08)), {"Torse": [(Y, v * 0.6)], "Ventre": [(Y, -v * 0.3)], "Bassin": [(Y, -v * 0.5)]},
                 ail(up=14 * e, fold=-25 * e), {f"Queue{i + 1}": [(Z, v * (0.5 + 0.25 * i))] for i in range(5)})
    A["Secoue"] = (36, secoue, "repos", 1)

    def toilettage(f):  # la tête centrale lisse l'aile gauche, la gauche se gratte l'épaule, la droite fait le guet
        t = f / 72
        k = env(t, 0.28, 0.25)
        nib = 9 * max(0.0, S(t * 10 * math.pi)) * bosse(t, 0.25, 0.78)
        def fn(tt, q):
            kk = env(tt, 0.28, 0.25)
            if q == "C":
                return (12 * kk, 90 * kk, 10 * kk, nib)
            if q == "L":
                return (35 * kk, -50 * kk, 15 * kk, nib * 0.6)
            return (-10 * kk, -30 * S(tt * PI2) * kk, 0, 0)
        return M(trois(t, fn, (0.0, 0.08, 0.12)), {"Torse": [(Z, 8 * k)]},
                 ail(up=16 * k, sweep=-12 * k, fold=-15 * k, cotes=(".L",)), queue(t * 4, 5, 2))
    A["Toilettage"] = (72, toilettage, "repos", 2)

    def etirement(f):  # révérence : pattes avant tendues, croupe haute, trois cous allongés, ailes vers le ciel
        t = f / 60
        k = env(t, 0.4, 0.3)
        return M(trois(t, lambda tt, q: (-14 * env(tt, 0.4, 0.3), {"C": 0, "L": 10, "R": 10}[q] * env(tt, 0.4, 0.3), 0,
                                           12 * env(tt, 0.4, 0.3)), (0.0, 0.05, 0.1)),
                 ail(up=30 * k, sweep=-30 * k, fold=-100 * k, fingers=14 * k, spread=5 * k),
                 {f"Epaule{s}": [(X, -32 * k)] for s in (".L", ".R")}, {f"AvantBras{s}": [(X, 22 * k)] for s in (".L", ".R")},
                 {"Torse": [(X, 12 * k)]}, queue_courbe(x=4 * k), R(z=-0.12 * k))
    A["Etirement"] = (60, etirement, "repos", 2)

    def baillement(f):  # bâillement contagieux : une tête, puis la suivante, puis la dernière
        t = f / 72
        def fn(tt, q):
            k = env(tt, 0.45, 0.35)
            return (-22 * k, {"C": 0, "L": 12, "R": 12}[q] * k, 0, 40 * k)
        return M(trois(t, fn, (0.0, 0.17, 0.33)), queue(t * 3, 4, 2))
    A["Baillement"] = (72, baillement, "repos", 2)

    def sommeil(f):  # couché, les trois têtes posées en éventail, respiration lente
        ph = f / 96 * PI2
        r = S(ph)
        return M(couche4(), cou(34, -10, -8), {"Tete": [(X, 1.5 * r)]},
                 lat(".L", 45, 30, 15), lat(".R", 40, 22, -10), {"TeteL.R": [(X, 2 * S(ph + 2))]},
                 {"Ventre": [(X, 2.5 * r)], "Torse": [(X, 1.5 * r)]}, ail(up=-6, fold=8),
                 queue_courbe(z=18, x=2, croissant=3), R(z=-0.62))
    A["Sommeil"] = (96, sommeil, "repos", 4)

    def content(f):  # petit bond, les têtes dodelinent l'une après l'autre
        t = f / 36
        saut = bosse(t, 0.05, 0.5)
        tetes = trois(t, lambda tt, q: (-12 * bosse(tt, 0.05, 0.6), 0, 14 * S(tt * 4 * math.pi) * env(tt, 0.1, 0.2),
                                         12 * bosse(tt, 0.1, 0.4)), (0.0, 0.07, 0.14))
        return M(tetes, ail(up=22 * saut, fold=-50 * saut, fingers=6 * saut), queue(t * 16, 16 * env(t, 0.1, 0.2), -4),
                 {f"Cuisse{s}": [(X, -15 * saut)] for s in (".L", ".R")}, {f"Epaule{s}": [(X, -12 * saut)] for s in (".L", ".R")},
                 R(z=0.32 * saut))
    A["Content"] = (36, content, "repos", 1)

    def salut(f):  # les têtes se lèvent en vague (gauche, centre, droite) et se penchent vers le joueur
        t = f / 48
        bat = bosse(t, 0.15, 0.35) + bosse(t, 0.35, 0.55)
        tetes = trois(t, lambda tt, q: (-18 * env(tt, 0.25, 0.3), {"C": 0, "L": -14, "R": -14}[q] * env(tt, 0.25, 0.3),
                                         {"C": 16, "L": 12, "R": -12}[q] * S(tt * math.pi), 10 * bosse(tt, 0.2, 0.5)),
                      (0.08, 0.0, 0.16))
        return M(tetes, ail(up=24 * bat, fold=-60 * bat, fingers=8 * bat), queue(t * 18, 14 * env(t, 0.2, 0.3), -5),
                 R(z=0.05 * bat))
    A["Salut"] = (48, salut, "repos", 1)

    def caresse(f):  # la tête centrale se laisse caresser, les deux autres viennent réclamer leur part
        t = f / 72
        k = env(t, 0.25, 0.25)
        def fn(tt, q):
            kk = env(tt, 0.25, 0.25)
            fr = 10 * kk * S(tt * 3 * PI2)
            if q == "C":
                return (18 * kk, 0, 18 * kk + fr, 3 * kk)
            return (10 * kk, -30 * kk, (-1 if q == "L" else 1) * 14 * kk + fr * 0.6, 0)
        return M(trois(t, fn, (0.0, 0.1, 0.16)), ail(up=-5 * k, fold=6 * k), queue(t * 12, 6 + 10 * k, -2 * k),
                 {"Epaule.L": [(X, -10 * k * max(0.0, S(t * 4 * PI2)))]})
    A["Caresse"] = (72, caresse, "repos", 2)

    def flaire(f):  # les trois museaux au sol, chacun fouille son coin
        t = f / 48
        k = env(t, 0.25, 0.25)
        def fn(tt, q):
            kk = env(tt, 0.25, 0.25)
            cote = {"C": 14, "L": 18, "R": -18}[q] * kk * S(tt * PI2 + {"C": 0, "L": 1.2, "R": 2.4}[q])
            return (46 * kk + 3 * kk * S(tt * 16 * math.pi), cote, 0, 0)
        return M(trois(t, fn, (0.0, 0.08, 0.15)), {f"Epaule{s}": [(X, -6 * k)] for s in (".L", ".R")},
                 queue(t * 5, 5, 3), R(z=-0.06 * k))
    A["Flaire"] = (48, flaire, "repos", 1)

    def gratte(f):  # gratte le sol de la patte avant droite, les trois têtes regardent le trou
        t = f / 48
        k = env(t, 0.2, 0.25)
        coup = max(0.0, S(t * 3 * PI2)) * k
        tetes = trois(t, lambda tt, q: (26 * env(tt, 0.2, 0.25), {"C": -10, "L": -20, "R": 10}[q] * env(tt, 0.2, 0.25), 0, 0))
        return M(tetes, {"Epaule.R": [(X, -35 * coup + 10 * k)], "AvantBras.R": [(X, -45 * coup)], "Main.R": [(X, 30 * coup)],
                         "Torse": [(Z, -3 * k)]}, queue(t * 6, 6, 2))
    A["Gratte"] = (48, gratte, "repos", 1)

    def marche(f):
        ph = f / 48 * PI2
        tetes = trois(0.5, lambda tt, q: (0, 0, 0, 0))
        hoche = {}
        for q, dec in (("C", 0.0), ("L", 1.3), ("R", 2.6)):
            v = 4 * S(2 * ph + dec)
            hoche = M(hoche, cou(v, -3 * S(ph)) if q == "C" else lat("." + q, v, 4 * S(ph + dec)))
        return M(tetes, hoche, jambes4(ph, 22, 30), queue(ph, 10, 2), {"Torse": [(Z, 4 * S(ph))]},
                 R(z=0.04 * abs(S(ph)) - 0.02))
    A["Marche"] = (48, marche, "repos", 2)

    def course(f):
        ph = f / 24 * PI2
        hoche = {}
        for q, dec in (("C", 0.0), ("L", 1.0), ("R", 2.0)):
            v = 6 * S(2 * ph + dec)
            hoche = M(hoche, cou(-8 + v) if q == "C" else lat("." + q, -4 + v, 6))
        return M(hoche, jambes4(ph, 36, 46), ail(up=14 + 6 * S(ph), fold=-40, fingers=4), queue(ph, 14, 1),
                 {"Torse": [(X, 4 * S(2 * ph))]}, R(z=0.1 * abs(S(ph)) - 0.03))
    A["Course"] = (24, course, "repos", 1)
    return A


# ================================================================ AMPHIPTÈRE : serpent ailé sans pattes
# Caractère : gracieux, ondulant, curieux (cou en S, corps qui se love).
def amphiptere():
    A = {}

    def corps(ph, a, pas=0.8):
        """Onde latérale du tronc jusqu'au bout de la queue."""
        d = {"Bassin": [(Z, a * 0.4 * S(ph))], "Ventre": [(Z, a * 0.5 * S(ph - pas))]}
        return M(d, queue(ph - 2 * pas, a, 0, pas))

    def collecte(f):  # frappe de serpent : le cou se ramasse en S puis détend la tête sur l'orbe
        t = f / 36
        arme = bosse(t, 0.0, 0.35)
        frappe = bosse(t, 0.25, 0.75)
        return M({"Cou1": [(X, -20 * arme + 30 * frappe)], "Cou2": [(X, 25 * arme + 10 * frappe)],
                  "Tete": [(X, -15 * arme + 15 * frappe)]}, gueule(30 * bosse(t, 0.25, 0.5) + 4 * bosse(t, 0.5, 0.95)),
                 ail(up=10 * frappe, fore=-8 * frappe), corps(t * 2 * PI2, 8 * env(t, 0.2, 0.3)), {"Torse": [(X, 6 * frappe)]})
    A["Collecte"] = (36, collecte, "vol", 1)

    def depot(f):
        t = f / 36
        k = env(t, 0.35, 0.35)
        return M(cou(32 * k + 8 * bosse(t, 0.62, 0.92)), gueule(4 * k + 24 * bosse(t, 0.3, 0.6)),
                 ail(up=16 * k, fore=-10 * k, fingers=8 * k), corps(t * 2 * PI2, 8 * k), {"Torse": [(X, 5 * k)]})
    A["Depot"] = (36, depot, "vol", 1)

    def regard(f):  # cou en S : la tête reste à niveau pendant que le cou se balance
        t = f / 72
        e = env(t, 0.12, 0.12)
        tour = 45 * S(t * PI2) * e
        return M({"Cou1": [(Z, 0.6 * tour), (X, -6 * e)], "Cou2": [(Z, -0.1 * tour)], "Tete": [(Z, 0.5 * tour), (Y, 10 * S(t * PI2) * e)]},
                 corps(t * 1.5 * PI2, 5), ail(up=5 * S(t * PI2) * e, cotes=(".L",)))
    A["Regard"] = (72, regard, "repos", 2)

    def secoue(f):  # vague de frisson de la tête au bout de la queue
        t = f / 48
        e = S(t * math.pi) ** 2
        ph = t * 6 * PI2
        d = {"Cou1": [(Y, 14 * e * S(ph))], "Tete": [(Y, -12 * e * S(ph))], "Torse": [(Y, 10 * e * S(ph - 0.6))],
             "Ventre": [(Y, -8 * e * S(ph - 1.2))], "Bassin": [(Y, 8 * e * S(ph - 1.8))]}
        return M(d, {f"Queue{i + 1}": [(Z, 14 * e * S(ph - 2.4 - 0.6 * i))] for i in range(5)},
                 ail(up=14 * e, fold=-30 * e, fingers=10 * e * S(ph * 2)))
    A["Secoue"] = (48, secoue, "repos", 1)

    def toilettage(f):  # le long cou se retourne jusqu'à l'aile gauche et la lisse
        t = f / 72
        k = env(t, 0.28, 0.25)
        nib = 9 * max(0.0, S(t * 10 * math.pi)) * bosse(t, 0.25, 0.78)
        return M({"Cou1": [(Z, 45 * k), (X, 6 * k)], "Cou2": [(Z, 45 * k)], "Tete": [(Z, 30 * k), (X, 14 * k + nib * 0.3)]},
                 gueule(nib), {"Torse": [(Z, 14 * k)], "Ventre": [(Z, 6 * k)]},
                 ail(up=18 * k, sweep=-14 * k, fold=-20 * k, cotes=(".L",)), corps(t * PI2, 4))
    A["Toilettage"] = (72, toilettage, "repos", 2)

    def etirement(f):  # s'allonge de tout son long, ailes déployées, queue tendue
        t = f / 60
        k = env(t, 0.4, 0.3)
        return M(ail(up=34 * k, sweep=-20 * k, fold=-85 * k, fingers=14 * k, spread=5 * k), cou(-20 * k, w=(0.2, 0.4, 0.4)),
                 gueule(12 * k), queue_courbe(x=4 * k), {f"Queue{i + 1}": [(Z, -6 * k * S(i))] for i in range(5)},
                 {"Torse": [(X, -6 * k)], "Bassin": [(X, 5 * k)]})
    A["Etirement"] = (60, etirement, "repos", 2)

    def baillement(f):
        t = f / 48
        k = env(t, 0.45, 0.3)
        return M(cou(-24 * k, 0, 8 * k), gueule(44 * k), ail(up=8 * k, fold=-10 * k), corps(t * PI2, 4))
    A["Baillement"] = (48, baillement, "repos", 2)

    def sommeil(f):  # se love : queue enroulée en anneau, tête posée sur les anneaux, ailes en couverture
        ph = f / 96 * PI2
        r = S(ph)
        return M({f"Queue{i + 1}": [(Z, 20 + 4 * i + 1.5 * S(ph - i * 0.5)), (X, 1)] for i in range(5)},
                 {"Ventre": [(Z, 8), (X, 2.5 * r)], "Torse": [(Z, 8), (X, 1.5 * r)]},
                 cou(30, 45, 15), {"Tete": [(X, 1.5 * r)]}, ail(up=-14 + 2 * r, fold=14), R(z=-0.3))
    A["Sommeil"] = (96, sommeil, "repos", 4)

    def content(f):  # tire-bouchon joyeux : le corps ondule vite, frétillement des ailes
        t = f / 36
        e = env(t, 0.15, 0.25)
        h = bosse(t, 0.05, 0.55)
        return M(corps(t * 3 * PI2, 16 * e), ail(up=26 * h, fold=-50 * h, fingers=10 * h),
                 cou(-12 * h, 0, 12 * S(t * 4 * math.pi) * e), gueule(12 * bosse(t, 0.1, 0.4)), R(z=0.35 * h))
    A["Content"] = (36, content, "repos", 1)

    def salut(f):  # s'élève, cou en point d'interrogation, deux battements, tête penchée
        t = f / 48
        k = env(t, 0.2, 0.3)
        bat = bosse(t, 0.12, 0.32) + bosse(t, 0.32, 0.52)
        return M({"Cou1": [(X, -22 * k)], "Cou2": [(X, 12 * k)], "Tete": [(X, -8 * k), (Y, 18 * k * S(t * math.pi))]},
                 gueule(10 * bosse(t, 0.15, 0.45)), ail(up=30 * bat, fold=-70 * bat, fingers=12 * bat),
                 corps(t * 2 * PI2, 10 * k), R(z=0.12 * k))
    A["Salut"] = (48, salut, "repos", 1)

    def caresse(f):  # tend la tête, se frotte, la queue s'enroule de plaisir
        t = f / 72
        k = env(t, 0.25, 0.25)
        fr = 11 * k * S(t * 3 * PI2)
        return M(cou(20 * k, 10 * k, 18 * k + fr), gueule(3 * k), ail(up=-6 * k, fold=8 * k),
                 {f"Queue{i + 1}": [(Z, 8 * k + 6 * k * S(t * 2 * PI2 - i * 0.7))] for i in range(5)})
    A["Caresse"] = (72, caresse, "repos", 2)

    def flaire(f):
        t = f / 48
        k = env(t, 0.25, 0.25)
        cote = 16 * k * S(t * PI2)
        return M(cou(44 * k + 3 * k * S(t * 16 * math.pi), cote), {"Torse": [(X, 8 * k)]}, corps(t * PI2, 4), R(z=-0.1 * k))
    A["Flaire"] = (48, flaire, "repos", 1)

    def gratte(f):  # sans pattes : fouette de la queue (trois coups), la tête se retourne pour regarder
        t = f / 48
        k = env(t, 0.2, 0.25)
        ph = t * 3 * PI2
        return M({f"Queue{i + 1}": [(Z, (10 + 6 * i) * k * S(ph - 0.55 * i)), (X, 2 * k)] for i in range(5)},
                 {"Bassin": [(Z, 5 * k * S(ph + 0.6))]}, cou(6 * k, 40 * k, 0), {"Torse": [(Z, 8 * k)]})
    A["Gratte"] = (48, gratte, "repos", 1)
    return A


# ================================================================ RAIE : grandes ailes qui ondulent, vol stationnaire
# Caractère : paisible, aérienne ; tout passe par des vagues dans les ailes.
def raie():
    A = {}

    def collecte(f):  # pique du nez, la gueule s'ouvre, les ailes « ramassent » l'orbe d'une vague vers l'avant
        t = f / 36
        k = env(t, 0.35, 0.3)
        return M(onde_aile(t * 2 * PI2, 14 * k), {"Bassin": [(X, 10 * k)]}, cou(16 * k), gueule(26 * bosse(t, 0.2, 0.55)),
                 queue(t * 6, 6 * k, -4 * k))
    A["Collecte"] = (36, collecte, "vol", 1)

    def depot(f):  # se cabre pour freiner, ailes relevées, lâche l'orbe
        t = f / 36
        k = env(t, 0.35, 0.35)
        return M(ail(up=14 * k, fore=10 * k), {"Doigt1.L": [(Y, -14 * k)], "Doigt1.R": [(Y, 14 * k)]},
                 {"Bassin": [(X, -8 * k + 10 * bosse(t, 0.3, 0.65))]}, cou(10 * k + 8 * bosse(t, 0.62, 0.92)),
                 gueule(4 * k + 22 * bosse(t, 0.3, 0.6)), queue(t * 5, 6 * k, 4 * k))
    A["Depot"] = (36, depot, "vol", 1)

    def regard(f):  # s'incline (une aile monte, l'autre descend) et tourne la tête
        t = f / 72
        e = env(t, 0.15, 0.15)
        s = S(t * PI2) * e
        return M({"Bassin": [(Y, 10 * s), (Z, 12 * s)]}, cou(-4 * abs(s), 30 * s), onde_aile(t * 3 * PI2, 5),
                 queue(t * 4, 8, 0))
    A["Regard"] = (72, regard, "repos", 2)

    def secoue(f):  # frisson : vagues rapides le long des ailes, la queue claque
        t = f / 36
        e = S(t * math.pi) ** 2
        return M(onde_aile(t * 8 * PI2, 16 * e, dec=0.9), {"Bassin": [(Y, 6 * e * S(t * 6 * PI2))]},
                 {f"Queue{i + 1}": [(Z, 16 * e * S(t * 6 * PI2 - 0.8 * i))] for i in range(5)},
                 cou(0, 8 * e * S(t * 6 * PI2)))
    A["Secoue"] = (36, secoue, "repos", 1)

    def toilettage(f):  # replie la pointe de l'aile gauche vers sa tête et la lisse
        t = f / 72
        k = env(t, 0.28, 0.25)
        nib = 9 * max(0.0, S(t * 10 * math.pi)) * bosse(t, 0.25, 0.78)
        return M({"AileBras.L": [(Y, -14 * k)], "AileAvantBras.L": [(Y, -40 * k), (Z, -12 * k)], "Doigt1.L": [(Y, -55 * k)]},
                 cou(6 * k, 55 * k, 10 * k), gueule(nib), {"Bassin": [(Y, -8 * k)]}, onde_aile(t * 2 * PI2, 4, (".R",)),
                 queue(t * 4, 6, 0))
    A["Toilettage"] = (72, toilettage, "repos", 2)

    def etirement(f):  # envergure maximale, puis les pointes se recourbent vers le ciel, queue tendue
        t = f / 60
        k = env(t, 0.35, 0.3)
        b = bosse(t, 0.35, 0.8)
        return M(ail(up=-6 * k, fore=-8 * k), {"Doigt1.L": [(Y, -30 * b)], "Doigt1.R": [(Y, 30 * b)]},
                 {"AileAvantBras.L": [(Y, -12 * b)], "AileAvantBras.R": [(Y, 12 * b)]}, cou(-16 * k), gueule(10 * k),
                 {f"Queue{i + 1}": [(X, 2 * k)] for i in range(5)}, {"Bassin": [(X, -5 * k)]})
    A["Etirement"] = (60, etirement, "repos", 2)

    def baillement(f):
        t = f / 48
        k = env(t, 0.45, 0.3)
        return M(cou(-18 * k), gueule(38 * k), ail(up=10 * k), {"Bassin": [(X, -4 * k)]}, queue(t * 3, 5, 0))
    A["Baillement"] = (48, baillement, "repos", 2)

    def sommeil(f):  # se pose plus bas, ailes qui retombent en voile, ondulation très lente, queue enroulée
        ph = f / 96 * PI2
        return M(ail(up=-14, fore=-6), onde_aile(ph, 3), {"Doigt1.L": [(Y, 8)], "Doigt1.R": [(Y, -8)]},
                 cou(14, 0, 0), {"Tete": [(X, 1.5 * S(ph))]}, queue_courbe(z=18, x=-3, croissant=4),
                 {"Bassin": [(X, 2 * S(ph))]}, R(z=-0.7 + 0.08 * S(ph)))
    A["Sommeil"] = (96, sommeil, "repos", 4)

    def content(f):  # roulis joyeux d'un côté puis de l'autre, battements rapides, petit bond
        t = f / 36
        e = env(t, 0.15, 0.2)
        h = bosse(t, 0.05, 0.6)
        return M({"Bassin": [(Y, 22 * S(t * 2 * PI2) * e)]}, onde_aile(t * 3 * PI2, 18 * e),
                 queue(t * 10, 16 * e, 0), cou(-8 * h, 0, 0), gueule(10 * bosse(t, 0.1, 0.4)), R(z=0.6 * h))
    A["Content"] = (36, content, "repos", 1)

    def salut(f):  # monte un peu et salue de l'aile gauche (deux vagues)
        t = f / 48
        k = env(t, 0.2, 0.3)
        v = bosse(t, 0.15, 0.45) + bosse(t, 0.45, 0.75)
        return M({"AileBras.L": [(Y, -22 * v)], "AileAvantBras.L": [(Y, -18 * S(t * 4 * PI2) * v)], "Doigt1.L": [(Y, -24 * S(t * 4 * PI2 - 1) * v)]},
                 {"Bassin": [(Y, -8 * k)]}, cou(-10 * k, 0, 12 * k * S(t * math.pi)), gueule(8 * bosse(t, 0.15, 0.45)),
                 onde_aile(t * 2 * PI2, 4, (".R",)), R(z=0.25 * k))
    A["Salut"] = (48, salut, "repos", 1)

    def caresse(f):  # incline l'avant vers la main, frémissement des pointes d'ailes
        t = f / 72
        k = env(t, 0.25, 0.25)
        fr = 8 * k * S(t * 3 * PI2)
        fris = 10 * k * S(t * 8 * PI2)
        return M({"Bassin": [(X, 8 * k), (Y, 6 * k)]}, cou(10 * k, 0, 12 * k + fr), gueule(3 * k),
                 {"Doigt1.L": [(Y, -fris)], "Doigt1.R": [(Y, fris)]}, ail(up=-5 * k), queue(t * 10, 6 + 8 * k, 0), R(z=-0.2 * k))
    A["Caresse"] = (72, caresse, "repos", 2)

    def flaire(f):  # rase le sol du museau, glisse d'un côté à l'autre
        t = f / 48
        k = env(t, 0.25, 0.25)
        s = S(t * PI2) * k
        return M({"Bassin": [(X, 12 * k), (Z, 8 * s)]}, cou(20 * k + 3 * k * S(t * 16 * math.pi), 14 * s),
                 onde_aile(t * 2 * PI2, 5), queue(t * 5, 6, -6 * k), R(z=-0.35 * k))
    A["Flaire"] = (48, flaire, "repos", 1)

    def gratte(f):  # sans pattes : fouette de la queue (trois coups secs)
        t = f / 48
        k = env(t, 0.2, 0.25)
        ph = t * 3 * PI2
        return M({f"Queue{i + 1}": [(Z, (10 + 5 * i) * k * S(ph - 0.55 * i)), (X, 4 * k * S(ph * 0.5))] for i in range(5)},
                 {"Bassin": [(Z, -4 * k * S(ph))]}, cou(0, -20 * k), onde_aile(ph, 4 * k))
    A["Gratte"] = (48, gratte, "repos", 1)
    return A


# ================================================================ SERPENTIN (Astreon) : long corps enroulé, sans ailes
# Chaîne : Corps1 (bout de la queue, en bas) → Corps11 (cou) → Tete. Caractère : majestueux, souple.
NC = 11


def haut(px=0.0, yz=0.0, ry=0.0):
    """Cou du serpentin : Corps9 à Corps11 + Tete. px > 0 baisse la tête."""
    w = (0.2, 0.25, 0.25, 0.3)
    d = {}
    for b, wi in zip(("Corps9", "Corps10", "Corps11", "Tete"), w):
        d[b] = [(X, px * wi), (Z, yz * wi)]
    d["Tete"] = d["Tete"] + [(Y, ry)]
    return d


def ondule(ph, a, pas=0.75, de=3, a_=8):
    """Onde le long du corps (lacet), amplitude croissante vers le haut (le bas porte tout le reste)."""
    d = {}
    for i in range(de, a_ + 1):
        d[f"Corps{i}"] = [(Z, a * (0.35 + 0.1 * (i - de)) * S(ph - pas * i))]
    return d


def respire(ph, a=1.5):
    return {f"Corps{i}": [(X, a * S(ph))] for i in (5, 6, 7)}


def serpentin():
    A = {}

    def collecte(f):
        t = f / 36
        k = env(t, 0.35, 0.3)
        return M(haut(45 * k), gueule(30 * bosse(t, 0.2, 0.5) + 4 * bosse(t, 0.5, 0.95)), ondule(t * 2 * PI2, 6 * k))
    A["Collecte"] = (36, collecte, "vol", 1)

    def depot(f):
        t = f / 36
        k = env(t, 0.35, 0.35)
        return M(haut(34 * k + 8 * bosse(t, 0.62, 0.92)), gueule(4 * k + 24 * bosse(t, 0.3, 0.6)), ondule(t * 2 * PI2, 5 * k))
    A["Depot"] = (36, depot, "vol", 1)

    def regard(f):
        t = f / 72
        e = env(t, 0.12, 0.12)
        tour = 50 * S(t * PI2) * e
        return M(haut(-6 * e, tour, 8 * S(t * PI2) * e), {"Corps8": [(Z, 0.1 * tour)]}, respire(t * PI2))
    A["Regard"] = (72, regard, "repos", 2)

    def secoue(f):  # frisson qui remonte du bout de la queue jusqu'à la tête
        t = f / 48
        ph = t * 6 * PI2
        d = {}
        for i in range(2, NC + 1):
            e = bosse(t, 0.02 * i, 0.55 + 0.04 * i)
            d[f"Corps{i}"] = [(Y, (2 + 0.6 * i) * e * S(ph - 0.7 * i))]
        e = bosse(t, 0.4, 0.98)
        return M(d, {"Tete": [(Y, -10 * e * S(ph))]}, gueule(6 * e))
    A["Secoue"] = (48, secoue, "repos", 1)

    def toilettage(f):  # la tête redescend le long des anneaux et les mordille
        t = f / 72
        k = env(t, 0.28, 0.25)
        nib = 9 * max(0.0, S(t * 10 * math.pi)) * bosse(t, 0.25, 0.78)
        lisse = 8 * S(t * 3 * PI2) * bosse(t, 0.25, 0.78)
        return M(haut(55 * k, 70 * k + lisse, 15 * k), gueule(nib), respire(t * PI2))
    A["Toilettage"] = (72, toilettage, "repos", 2)

    def etirement(f):  # se dresse de tout son long, cou tendu vers le ciel, gueule entrouverte
        t = f / 60
        k = env(t, 0.4, 0.3)
        return M(haut(-30 * k), gueule(14 * k), {f"Corps{i}": [(X, -3 * k)] for i in range(5, 9)}, R(z=0.35 * k))
    A["Etirement"] = (60, etirement, "repos", 2)

    def baillement(f):
        t = f / 48
        k = env(t, 0.45, 0.3)
        return M(haut(-26 * k, 0, 8 * k), gueule(44 * k), respire(t * PI2, 2))
    A["Baillement"] = (48, baillement, "repos", 2)

    def sommeil(f):  # anneaux tassés, tête posée sur les anneaux, respiration lente
        ph = f / 96 * PI2
        return M(haut(70, 30, 10), {"Tete": [(X, 2 * S(ph))]}, {f"Corps{i}": [(X, 4 + 2 * S(ph))] for i in (6, 7, 8)},
                 R(z=-0.35))
    A["Sommeil"] = (96, sommeil, "repos", 4)

    def content(f):  # danse en spirale : vagues rapides, tête qui dodeline, petit bond
        t = f / 36
        e = env(t, 0.15, 0.2)
        h = bosse(t, 0.05, 0.6)
        return M(ondule(t * 3 * PI2, 10 * e), haut(-14 * h, 0, 12 * S(t * 4 * math.pi) * e), gueule(12 * bosse(t, 0.1, 0.4)),
                 R(z=0.4 * h))
    A["Content"] = (36, content, "repos", 1)

    def salut(f):  # se redresse puis s'incline (révérence), tête penchée
        t = f / 48
        leve = bosse(t, 0.0, 0.45)
        rev = bosse(t, 0.35, 0.95)
        return M(haut(-20 * leve + 40 * rev, 0, 14 * leve), gueule(10 * bosse(t, 0.1, 0.4)), ondule(t * 2 * PI2, 5 * env(t, 0.2, 0.3)),
                 R(z=0.25 * leve))
    A["Salut"] = (48, salut, "repos", 1)

    def caresse(f):  # tend la tête vers la main, se frotte, frisson de plaisir le long du corps
        t = f / 72
        k = env(t, 0.25, 0.25)
        fr = 11 * k * S(t * 3 * PI2)
        return M(haut(30 * k, 0, 16 * k + fr), gueule(3 * k), ondule(t * 2 * PI2, 5 * k))
    A["Caresse"] = (72, caresse, "repos", 2)

    def flaire(f):  # la tête descend jusqu'au sol et renifle d'un côté puis de l'autre
        t = f / 48
        k = env(t, 0.25, 0.25)
        cote = 18 * k * S(t * PI2)
        return M(haut(70 * k + 3 * k * S(t * 16 * math.pi), cote), {"Corps8": [(X, 8 * k)]}, R(z=-0.1 * k))
    A["Flaire"] = (48, flaire, "repos", 1)

    def gratte(f):  # sans pattes : le bout de la queue (Corps1) fouette trois fois ; le reste du corps ne bouge pas
        t = f / 48
        k = env(t, 0.2, 0.25)
        a = 22 * k * S(t * 3 * PI2)
        return M({"Corps1": [(Z, a)], "Corps2": [(Z, -a)]}, haut(14 * k, -25 * k, 0))
    A["Gratte"] = (48, gratte, "repos", 1, ("Corps2", ("Corps1", "Corps2")))  # os à maintenir en place
    return A


JEUX = {"Wyverne": (wyverne, "Plane"), "Hydre": (hydre, "Plane"), "Amphiptere": (amphiptere, "Plane"),
        "Raie": (raie, "Plane"), "Serpentin": (serpentin, "Nage")}


# ---------------------------------------------------------------- moteur Blender
BOUCLES = {"Sommeil", "Marche", "Course"}


def bord(t, l=0.1):
    """1 au milieu, 0 aux extrémités (rampe lissée sur 10 % de chaque côté)."""
    x = clamp(min(t, 1 - t) / l)
    return x * x * (3 - 2 * x)


def attenue(pose, m):
    out = {}
    for k, v in pose.items():
        out[k] = tuple(c * m for c in v) if k == "__root" else [(ax, deg * m) for ax, deg in v]
    return out

def echantillon(arm, act, frame):
    arm.animation_data.action = act
    bpy.context.scene.frame_set(frame)
    return {pb.name: (pb.matrix_basis.to_quaternion(), pb.matrix_basis.to_translation()) for pb in arm.pose.bones}


def main_blender():
    argv = sys.argv[sys.argv.index("--") + 1:]
    jeu, sortie, images = argv[0], os.path.abspath(argv[1]), os.path.abspath(argv[2])
    fabrique, vol_nom = JEUX[jeu]
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    arm.animation_data_create()
    sc = bpy.context.scene
    existantes = {a.name for a in bpy.data.actions}
    rest = {b.name: b.matrix_local.to_3x3() for b in arm.data.bones}
    racine = arm.data.bones[0].name
    base_repos = echantillon(arm, bpy.data.actions["Repos"], 0)
    act_vol = bpy.data.actions[vol_nom]
    nvol = int(act_vol.frame_range[1])
    base_vol = [echantillon(arm, act_vol, i) for i in range(nvol)]
    for pb in arm.pose.bones:
        pb.rotation_mode = "QUATERNION"

    def rotq(bone, axis, deg):
        ax = rest[bone].inverted() @ Vector(axis)
        return Quaternion(ax.normalized(), math.radians(deg))

    def poser(pose, base):
        inconnus = [k for k in pose if k != "__root" and k not in rest and not k.startswith("Doigt")]  # raie : 1 doigt
        assert not inconnus, ("os inconnus", inconnus)
        for pb in arm.pose.bones:
            qb, lb = base[pb.name]
            q = Quaternion()
            for axis, deg in pose.get(pb.name, []):
                q = rotq(pb.name, axis, deg) @ q
            pb.rotation_quaternion = q @ qb
            pb.location = lb.copy()
        root = pose.get("__root")
        if root:
            pb = arm.pose.bones[racine]
            pb.location = base[racine][1] + rest[racine].inverted() @ Vector(root)

    def maintenir(pose, base, fixe):
        """Garde la tête de l'os `fixe[0]` à sa place quand on retire les rotations des os `fixe[1]` (bout de queue)."""
        sans = {k: v for k, v in pose.items() if k not in fixe[1]}
        poser(sans, base)
        bpy.context.view_layer.update()
        h0 = arm.pose.bones[fixe[0]].head.copy()
        poser(pose, base)
        bpy.context.view_layer.update()
        h1 = arm.pose.bones[fixe[0]].head.copy()
        pb = arm.pose.bones[racine]
        pb.location = pb.location + rest[racine].inverted() @ (h0 - h1)

    nouvelles = {}
    for nom, spec in fabrique().items():
        assert nom not in existantes, nom
        fin, fn, quelle, pas = spec[:4]
        fixe = spec[4] if len(spec) > 4 else None
        act = bpy.data.actions.new(nom)
        act.use_fake_user = True
        arm.animation_data.action = act
        for f in list(range(0, fin, pas)) + [fin]:
            # en vol : exactement un cycle de la boucle de base sur la durée du geste (début = fin)
            base = base_repos if quelle == "repos" else base_vol[int(round(f * nvol / fin)) % nvol]
            pose = fn(f)
            if nom not in BOUCLES:  # geste ponctuel : début et fin exactement sur la pose de base (fondus propres)
                pose = attenue(pose, bord(f / fin))
            poser(pose, base)
            if fixe:
                maintenir(pose, base, fixe)
            for pb in arm.pose.bones:
                pb.keyframe_insert("rotation_quaternion", frame=f)
                pb.keyframe_insert("location", frame=f)
        try:
            curves = act.fcurves
        except AttributeError:
            curves = [fc for layer in act.layers for strip in layer.strips for cb in strip.channelbags for fc in cb.fcurves]
        for fc in curves:
            for kp in fc.keyframe_points:
                kp.interpolation = "BEZIER"
                kp.handle_left_type = kp.handle_right_type = "AUTO_CLAMPED"
        nouvelles[nom] = fin
    arm.animation_data.action = bpy.data.actions["Repos"]
    sc.frame_set(0)
    os.makedirs(os.path.dirname(sortie), exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=sortie, copy=True)
    print("[phase3 familles]", jeu, "nouvelles :", nouvelles, "->", sortie, flush=True)
    rendre_planche(arm, nouvelles, images, jeu)


def rendre_planche(arm, nouvelles, dossier, jeu):
    """Images de contrôle : chaque nouvelle action aux temps 0, 25, 50, 75 %, vue de trois quarts et de profil."""
    sc = bpy.context.scene
    os.makedirs(dossier, exist_ok=True)
    try:
        sc.render.engine = "BLENDER_WORKBENCH"
    except TypeError:
        sc.render.engine = "BLENDER_EEVEE_NEXT"
    sc.display.shading.light = "STUDIO"
    sc.display.shading.color_type = "OBJECT"
    sc.display.shading.show_cavity = True
    sc.display.shading.show_shadows = True
    if not sc.world:
        sc.world = bpy.data.worlds.new("Fond")
    sc.world.color = (0.62, 0.68, 0.76)
    maillages = [o for o in bpy.data.objects if o.type == "MESH"]
    for o in maillages:
        o.color = (0.86, 0.62, 0.38, 1) if "Neon" not in o.name else (0.3, 0.9, 1.0, 1)
    for o in list(bpy.data.objects):
        if o.type in ("CAMERA", "LIGHT"):
            bpy.data.objects.remove(o, do_unlink=True)
    bpy.ops.mesh.primitive_plane_add(size=60, location=(0, 0, 0))
    sol = bpy.context.active_object
    sol.color = (0.35, 0.42, 0.35, 1)
    cam = bpy.data.objects.new("CamPlanche", bpy.data.cameras.new("CamPlanche"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    arm.animation_data.action = bpy.data.actions["Repos"]
    sc.frame_set(0)
    dg = bpy.context.evaluated_depsgraph_get()
    lo, hi = Vector((1e9,) * 3), Vector((-1e9,) * 3)
    for o in maillages:
        ev = o.evaluated_get(dg)
        for co in ev.bound_box:
            q = o.matrix_world @ Vector(co)
            lo = Vector(map(min, lo, q)); hi = Vector(map(max, hi, q))
    c, r = (lo + hi) / 2, (hi - lo).length / 2
    c.z = max(c.z, r * 0.45)
    sc.render.resolution_x = sc.render.resolution_y = 260
    sc.render.image_settings.file_format = "PNG"
    for nom, fin in nouvelles.items():
        arm.animation_data.action = bpy.data.actions[nom]
        for i, t in enumerate(TEMPS):
            sc.frame_set(int(round(t * fin)))
            for v, ang in enumerate(VUES):
                d = Vector((math.sin(math.radians(ang)), -math.cos(math.radians(ang)), 0.3)).normalized()
                cam.location = c + d * r * 2.4
                cam.rotation_euler = (c - cam.location).to_track_quat("-Z", "Y").to_euler()
                cam.data.lens = 50
                sc.render.filepath = os.path.join(dossier, f"{nom}__{v}{i}.png")
                bpy.ops.render.render(write_still=True)
    print("[planche]", jeu, dossier, flush=True)


# ---------------------------------------------------------------- planche (Python système + Pillow)
def main_planche(dossier, prefixe, par_page=5):
    from PIL import Image, ImageDraw
    noms = sorted({f.split("__")[0] for f in os.listdir(dossier) if f.endswith(".png")})
    T, LAB = 200, 150
    for p in range(0, len(noms), par_page):
        lot = noms[p:p + par_page]
        im = Image.new("RGB", (LAB + 8 * T, 24 + len(lot) * T), "white")
        dr = ImageDraw.Draw(im)
        for j, (v, i) in enumerate([(v, i) for v in range(2) for i in range(4)]):
            dr.text((LAB + j * T + 6, 6), f"{'3/4' if v == 0 else 'profil'} {int(TEMPS[i] * 100)} %", fill="black")
        for r, nom in enumerate(lot):
            dr.text((8, 24 + r * T + T // 2), nom, fill="black")
            for j, (v, i) in enumerate([(v, i) for v in range(2) for i in range(4)]):
                chemin = os.path.join(dossier, f"{nom}__{v}{i}.png")
                if os.path.exists(chemin):
                    im.paste(Image.open(chemin).convert("RGB").resize((T, T)), (LAB + j * T, 24 + r * T))
        sortie = f"{prefixe}_{p // par_page + 1}.jpg"
        im.save(sortie, quality=88)
        print("[planche]", sortie, lot)


if bpy is not None:
    main_blender()
elif __name__ == "__main__" and len(sys.argv) > 3 and sys.argv[1] == "planche":
    main_planche(sys.argv[2], sys.argv[3])
