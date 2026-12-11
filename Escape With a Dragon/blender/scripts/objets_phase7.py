# Objets 3D de la phase 7 : cinq selles, station de fusion, ornements des mutations.
# Usage : blender -b -P blender/scripts/objets_phase7.py -- <dossier> [apercu]
# Sorties : <dossier>/Objets.fbx (un maillage par objet), Objets.json (centre et taille de chaque maillage, en studs),
#           Palette_Color/Roughness/Metalness.png (une cellule par matière et nuance), apercus/*.png
# Repère : avant = -Y, haut = Z, 1 unité = 1 stud. Selle : origine = sommet du dos, au centre du cavalier.
# Harnais : modelé autour d'un corps de demi-largeur 1 et demi-hauteur 1 ; étiré dans Roblox selon l'espèce.
import sys, os, math, random, json
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import bpy
from mathutils import Vector as V
import lib_creature as L
from dragon_especes import Mailleur, UP

MAT = {  # nom : couleur, rugosité, métal
    "cuir": ("7E4827", .62, 0), "cuir_clair": ("BD7C42", .6, 0), "cuir_fonce": ("482612", .65, 0), "acier": ("B9C2CF", .3, .9),
    "or": ("F5B52E", .25, .95), "bleu": ("2E78DC", .5, 0), "blanc": ("F3F6FB", .45, 0), "nuit": ("1B2C62", .5, 0),
    "turquoise": ("16A79C", .35, .1), "nacre": ("EDFBF7", .15, .25), "corail": ("FF7A66", .5, 0), "rouge": ("D62833", .35, .1),
    "noir": ("1D1E26", .4, .2), "violet": ("5A28A6", .75, 0), "lilas": ("935BE2", .6, 0), "rubis": ("FF2F7C", .08, .2),
    "pierre": ("8B84A6", .85, 0), "pierre_f": ("544D72", .85, 0), "pierre_c": ("C6C0DA", .8, 0), "cristal": ("7DE9FF", .08, .2),
    "jaune": ("FFD84A", .5, 0), "toile": ("E9D5AA", .85, 0), "saphir": ("2A6BFF", .08, .2), "emeraude": ("25D880", .08, .2),
}
NOMS = list(MAT)
G = 16  # cellules par côté
def M(n): return NOMS.index(n)
sin, cos, pi = math.sin, math.cos, math.pi


class Objet(Mailleur):
    def __init__(self, nom):
        super().__init__(random.Random(nom))
        self.nom = nom
    def add(self, vs, fs, mat, tag=0, nu=None):
        super().add(vs, fs, M(mat) if isinstance(mat, str) else mat, 0, nu)
    def boite(self, c, s, mat, rz=0.0, bord=0.9):
        """Boîte aux arêtes chanfreinées."""
        c, (a, b, h) = V(c), [x / 2 for x in s]
        ch = min(a, b, h) * (1 - bord) * 2 + 0.015
        an = []
        for z, k in ((-h, ch), (-h + ch, 0), (h - ch, 0), (h, ch)):
            p = [(-a + k, -b + k), (a - k, -b + k), (a - k, b - k), (-a + k, b - k)]
            an += [c + V((x * cos(rz) - y * sin(rz), x * sin(rz) + y * cos(rz), z)) for x, y in p]
        fs = [(3, 2, 1, 0), (12, 13, 14, 15)]
        for j in range(3):
            fs += [(4 * j + k, 4 * j + (k + 1) % 4, 4 * j + 4 + (k + 1) % 4, 4 * j + 4 + k) for k in range(4)]
        self.add(an, fs, mat)
    def nappe(self, f, nu_, nv, ep, mat):
        """Surface paramétrique épaisse : f(u, v) -> point ; mat(u, v) ou nom."""
        vs = [V(f(i / nu_, j / nv)) for i in range(nu_ + 1) for j in range(nv + 1)]
        fs = [(i * (nv + 1) + j, (i + 1) * (nv + 1) + j, (i + 1) * (nv + 1) + j + 1, i * (nv + 1) + j + 1) for i in range(nu_) for j in range(nv)]
        nr = [V((0, 0, 0)) for _ in vs]
        for q in fs:
            n = (vs[q[1]] - vs[q[0]]).cross(vs[q[2]] - vs[q[0]])
            for i in q: nr[i] += n
        nr = [n.normalized() if n.length > 1e-9 else UP for n in nr]
        N = len(vs)
        ar = {(a, b) for q in fs for a, b in zip(q, q[1:] + q[:1])}
        bo = [(a, b) for a, b in ar if (b, a) not in ar]
        for k, q in enumerate(fs):
            i, j = divmod(k, nv)
            m = mat((i + .5) / nu_, (j + .5) / nv) if callable(mat) else mat
            self.add([vs[x] + nr[x] * ep / 2 for x in q] + [vs[x] - nr[x] * ep / 2 for x in q], [(0, 1, 2, 3), (7, 6, 5, 4)], m)
        for a, b in bo:
            m = mat(.5, .5) if callable(mat) else mat
            self.add([vs[a] + nr[a] * ep / 2, vs[b] + nr[b] * ep / 2, vs[b] - nr[b] * ep / 2, vs[a] - nr[a] * ep / 2], [(0, 1, 2, 3), (3, 2, 1, 0)], m, 0, 0)
    def gemme(self, c, d, r, mat, n=6):
        c, d = V(c), V(d).normalized()
        x = d.orthogonal().normalized(); y = d.cross(x)
        an = lambda R, h, dec: [c + d * h + (x * cos(2 * pi * (k + dec) / n) + y * sin(2 * pi * (k + dec) / n)) * R for k in range(n)]
        vs = an(r, 0, 0) + an(r * .58, r * .42, .5) + [c + d * r * .46, c - d * r * .5]
        fs = []
        for k in range(n):
            j = (k + 1) % n
            fs += [(k, j, n + k), (j, n + j, n + k), (n + k, n + j, 2 * n), (j, k, 2 * n + 1)]
        self.add(vs, fs, mat)
    def tore(self, c, nrm, R, r, mat, n=28): self.anneau(c, nrm, R, r, M(mat), 0, n)


# ---------------------------------------------------------------- selles
def siege(o, mat, bord, larg=.82, av=.62, arr=.8, prof=.16):
    """Assise creusée : remonte vers le pommeau (avant) et le troussequin (arrière), tombe sur les côtés."""
    def f(u, v):
        x, y = (u * 2 - 1), (v * 2 - 1)
        w = larg * (1 - .32 * max(0, -y) ** 2)
        z = .42 + (av - .25) * max(0, -y - .35) ** 1.5 * 1.5 + (arr - .2) * max(0, y - .35) ** 1.4 * 1.5 - prof * (1 - y * y) * (1 - x * x) - .42 * abs(x) ** 2.6
        return (x * w, y * 1.18, z)
    o.nappe(f, 10, 14, .16, lambda u, v: bord if u < .1 or u > .9 or v < .08 or v > .92 else mat)
    o.boite((0, 0, .1), (larg * 1.25, 2.0, .26), bord)
    for s in (-1, 1):  # coutures
        for k in range(9):
            y = -.85 + k * .21
            o.boite((s * larg * .7, y, f(.5 + s * .35, (y / 1.18 + 1) / 2)[2] + .09), (.035, .12, .03), "toile" if mat != "blanc" else "nuit")

def arc(a, y=0.0, e=1.0): return V((sin(a) * e, y, cos(a) * e - 1))

def harnais(o, tapis, lisere, sangle, boucle, long=1.05, bas=74, motif=None, frange=None):
    R = math.radians
    def f(u, v):
        a = R(-bas + 2 * bas * u)
        y = (v * 2 - 1) * long * (1 - .12 * abs(u * 2 - 1))
        return arc(a, y, 1.05)
    def m(u, v):
        if u < .05 or u > .95 or v < .07 or v > .93: return lisere
        return motif(u, v) if motif else tapis
    o.nappe(f, 20, 14, .045, m)
    for y, w in ((-.42, .14), (.42, .14)):  # deux sangles complètes sous le ventre
        o.nappe(lambda u, v: arc(R(bas * .5 + (360 - bas) * u), y + (v - .5) * w, 1.085), 26, 1, .04, sangle)
        for s in (-1, 1):
            p = arc(s * R(bas + 12), y, 1.12)
            o.boite(p, (.05, .26, .2), boucle)
    for s in (-1, 1):
        # quartier + étrivière + étrier
        o.nappe(lambda u, v: arc(s * R(18 + 48 * u), (v - .5) * (1.0 - .35 * u * u), 1.12), 8, 4, .06, lambda u, v: sangle if v < .15 or v > .85 or u > .9 else lisere if motif is None else sangle)
        h = arc(s * R(66), -.1, 1.17)
        for k in range(4):
            o.boite(h + V((s * .03, 0, -.12 * k)), (.04, .09, .14), sangle)
        b = h + V((s * .05, 0, -.62))
        for k in range(10):
            a0, a1 = pi * 2 * k / 10, pi * 2 * (k + 1) / 10
            p, q = [b + V((s * cos(a) * .0, cos(a) * .17, sin(a) * .17)) for a in (a0, a1)]
            o.tube([p, p.lerp(q, .5), q], [.03] * 3, 5, M(boucle), 0, sub=1, jit=0)
        o.boite(b - V((0, 0, .17)), (.2, .3, .05), boucle)
    if frange:
        for s in (-1, 1):
            for k in range(13):
                y = (k / 6 - 1) * long * .86
                p = arc(s * R(bas), y, 1.06)
                o.cone(p, p - V((0, 0, .17)), .045, M(frange), 0, 5)
                if k % 2 == 0: o.boule(p, .045, M(frange), 0, 6, 4)

def selle_cuir():
    o = Objet("Selle_Cuir"); siege(o, "cuir", "cuir_fonce", prof=.18)
    o.tube([(0, -1.02, .5), (0, -1.12, .85), (0, -1.16, 1.06)], [.17, .12, .1], 8, M("cuir_fonce"), 0, sub=2, jit=0)
    o.boule((0, -1.17, 1.12), (.24, .22, .13), M("cuir_clair"), 0, 10, 6)
    o.tube([(-.95, 1.45, .5), (0, 1.5, .56), (.95, 1.45, .5)], [.26, .28, .26], 10, M("toile"), 0, sub=3, jit=0)  # couverture roulée
    for x in (-.55, .55): o.tore((x, 1.48, .54), (1, 0, 0), .29, .045, "cuir_fonce", 14)
    for s in (-1, 1):  # sacoches à rabat
        o.boite((s * 1.16, 1.1, -.12), (.42, .85, .78), "cuir", bord=.7)
        o.boite((s * 1.2, 1.1, .16), (.46, .9, .34), "cuir_clair", bord=.7)
        o.boite((s * 1.44, 1.1, -.02), (.05, .16, .22), "acier")
        for y in (.85, 1.35): o.boite((s * 1.4, y, -.15), (.04, .08, .6), "cuir_fonce")
        for y in (-.9, .9): o.gemme((s * .78, y, .3), (s, 0, .4), .08, "acier", 8)
    h = Objet("Harnais_Cuir"); harnais(h, "toile", "cuir_fonce", "cuir", "acier", motif=lambda u, v: "cuir_clair" if int(v * 9) % 3 == 0 else "toile")
    return [o, h]

def selle_voltige():
    o = Objet("Selle_Voltige"); siege(o, "bleu", "blanc", larg=.74, av=.5, arr=.62, prof=.14)
    for s in (-1, 1):  # ailerons à plumes étagées et poignées de voltige
        for k in range(5):
            a = V((s * (.62 + .05 * k), .35 + .2 * k, .25))
            b = a + V((s * (1.35 - .16 * k), .75 + .1 * k, .75 - .05 * k))
            o.lame(a, b, .2, .05, M(("blanc", "bleu", "blanc", "nuit", "blanc")[k]), 0, (0, 1, .25), .55)
        o.boule((s * .68, .5, .28), .2, M("or"), 0, 8, 5)
        o.tube([(s * .25, -1.0, .62), (s * .5, -1.2, .98), (s * .3, -1.32, 1.2)], [.07, .06, .06], 7, M("nuit"), 0, sub=3, jit=0)
        o.boule((s * .3, -1.33, 1.2), .1, M("or"), 0, 7, 5)
    o.lame((0, 1.0, .5), (0, 1.75, 1.45), .3, .07, M("bleu"), 0, (1, 0, 0), .5)
    o.gemme((0, -1.16, .72), (0, -1, .3), .2, "saphir")
    h = Objet("Harnais_Voltige")
    harnais(h, "nuit", "blanc", "bleu", "or", long=.95, bas=62, motif=lambda u, v: "blanc" if abs(abs(u - .5) * 1.4 + v - .95) < .07 or abs(abs(u - .5) * 1.4 + v - .7) < .05 else "nuit")
    return [o, h]

def selle_ondine():
    o = Objet("Selle_Ondine"); siege(o, "turquoise", "nacre", larg=.8, av=.5, arr=.5)
    # dossier en coquille : côtes rayonnantes
    c = V((0, 1.02, .42)); n = 11
    for k in range(n):
        a0 = math.radians(-82 + 164 * k / n); a1 = math.radians(-82 + 164 * (k + 1) / n); am = (a0 + a1) / 2
        r = 1.28 * (1 - .12 * abs(am))
        pt = lambda a, q, d: c + V((sin(a) * q * .92, .18 * q + d, cos(a) * q))
        vs = [pt(am, .1, 0), pt(a0, r * .9, .02), pt(am, r, -.12), pt(a1, r * .9, .02), pt(am, .1, .12), pt(am, r * .97, .12)]
        o.add(vs, [(0, 1, 2), (0, 2, 3), (4, 5, 1), (4, 3, 5), (1, 5, 2), (2, 5, 3), (0, 4, 1), (0, 3, 4)], ("nacre", "turquoise")[k % 2])
        o.boule(pt(am, r * 1.03, 0), .075, M("nacre"), 0, 7, 5)
    o.boule(c + V((0, -.08, .1)), .19, M("corail"), 0, 9, 6)
    # pommeau de corail branchu avec perle
    for dx, dy, dz in ((0, -.1, .62), (.28, -.02, .42), (-.28, -.02, .42), (.16, -.22, .5), (-.16, -.22, .5)):
        b = V((0, -1.04, .6)); e = b + V((dx, dy, dz)); o.tube([b, b.lerp(e, .5) + V((dx * .2, 0, 0)), e], [.1, .075, .05], 6, M("corail"), 0, sub=2, jit=0)
        o.boule(e, .06, M("corail"), 0, 6, 4)
    o.boule((0, -1.12, .78), .17, M("nacre"), 0, 10, 7)
    for s in (-1, 1):
        for k in range(8):
            t = k / 7; o.boule((s * (.84 - .1 * t), -.8 + 1.6 * t, .2 - .12 * sin(pi * t)), .07, M("nacre"), 0, 7, 5)
    h = Objet("Harnais_Ondine")
    harnais(h, "turquoise", "nacre", "nuit", "nacre", long=1.05, bas=72, motif=lambda u, v: ("turquoise", "cristal", "turquoise", "nuit")[(int(u * 20) + 2 * int(v * 14)) % 4], frange="nacre")
    return [o, h]

def selle_course():
    o = Objet("Selle_Course"); siege(o, "rouge", "noir", larg=.66, av=.34, arr=.5, prof=.1)
    for s in (-1, 1):
        o.tube([(s * .62, -.75, .2), (s * .78, .3, .16), (s * .74, 1.45, .42)], [.13, .16, .13], 9, M("acier"), 0, sub=3, jit=0)  # tuyères latérales
        o.cone((s * .74, 1.4, .41), (s * .74, 1.72, .5), .2, M("noir"), 0, 9)
        o.boite((s * .5, 1.25, .85), (.08, .34, .62), "noir")
        o.boite((s * .98, 1.4, 1.2), (.06, .6, .34), "rouge")
        o.tube([(s * .2, -1.0, .5), (s * .5, -1.18, .72), (s * .62, -1.12, .74)], [.06] * 3, 7, M("noir"), 0, sub=2, jit=0)
    o.boite((0, 1.4, 1.17), (2.0, .52, .09), "rouge")  # aileron
    o.boite((0, 1.62, 1.22), (2.0, .1, .13), "blanc")
    o.lame((0, -.6, .42), (0, -1.75, .36), .42, .16, M("rouge"), 0, (1, 0, 0), .4)  # nez profilé
    o.lame((0, -.75, .53), (0, -1.55, .46), .12, .1, M("blanc"), 0, (1, 0, 0), .4)
    o.boite((0, -1.2, .62), (.3, .06, .22), "jaune")
    h = Objet("Harnais_Course")
    harnais(h, "noir", "rouge", "noir", "acier", long=.92, bas=66, motif=lambda u, v: ("blanc", "noir")[(int(u * 20) + int(v * 14)) % 2] if u < .28 or u > .72 else "rouge")
    return [o, h]

def selle_royale():
    o = Objet("Selle_Royale"); siege(o, "lilas", "or", larg=.86, av=.6, arr=.5)
    # dossier de trône capitonné, encadré d'or, fleuron et couronne
    def dos(u, v):
        x = u * 2 - 1; return (x * (.82 - .1 * v), 1.1 + .28 * v - .12 * (1 - x * x), .42 + v * (1.5 + .32 * (1 - x * x)))
    o.nappe(dos, 8, 10, .16, lambda u, v: "or" if u < .13 or u > .87 or v > .9 else "violet")
    for i in range(3):
        for j in range(4):
            p = V(dos(.28 + .22 * i + (.11 if j % 2 else 0) - (.0), .2 + .17 * j)); o.gemme(p - V((0, .1, 0)), (0, -1, .15), .06, "or", 6)
    top = V(dos(.5, 1))
    for k in range(5):
        a = (k - 2) * .34; b = top + V((sin(a) * .5, 0, -.12 * abs(k - 2) - .05))
        o.lame(b, b + V((sin(a) * .4, .05, .62 - .1 * abs(k - 2))), .13, .06, M("or"), 0, (1, 0, 0), .35)
        o.boule(b + V((sin(a) * .4, .05, .66 - .1 * abs(k - 2))), .07, M(("rubis", "saphir")[k % 2]), 0, 7, 5)
    o.gemme(top + V((0, -.1, -.14)), (0, -1, .1), .22, "rubis", 8)
    for s in (-1, 1):  # accoudoirs à tête de volute
        o.tube([(s * .86, 1.1, .8), (s * .98, .55, .84), (s * .98, .05, .74)], [.11, .12, .14], 8, M("or"), 0, sub=3, jit=0)
        o.boule((s * .98, 0, .74), .19, M("or"), 0, 9, 6); o.gemme((s * 1.14, 0, .74), (s, 0, 0), .12, "saphir")
        o.tube([(s * .98, .3, .7), (s * .9, .3, .2)], [.07, .09], 7, M("or"), 0, sub=1, jit=0)
        o.boule((s * .82, 1.4, 1.95), .12, M("or"), 0, 8, 6)
    o.tube([(0, -1.0, .6), (0, -1.16, .9), (0, -1.1, 1.14)], [.18, .13, .1], 9, M("or"), 0, sub=3, jit=0)
    o.gemme((0, -1.1, 1.22), (0, -.2, 1), .22, "rubis", 8)
    h = Objet("Harnais_Royale")
    harnais(h, "violet", "or", "violet", "or", long=1.35, bas=88, frange="or",
            motif=lambda u, v: "or" if (int(u * 20) + int(v * 14)) % 7 == 0 else "violet" if (int(u * 10) + int(v * 7)) % 2 else "lilas")
    for s in (-1, 1):
        for y in (-.9, 0.0, .9): h.gemme(arc(s * math.radians(72), y, 1.1), (s, 0, .2), .1, ("rubis", "saphir", "rubis")[int(y + 1)], 8)
    return [o, h]


# ---------------------------------------------------------------- station de fusion (rayon ~9 studs)
def station():
    o, lu, co, an = Objet("Station"), Objet("Station_Lueur"), Objet("Station_Coeur"), Objet("Station_Anneau")
    def disque(c, r0, r1, z0, z1, mat, n=16, dec=0):
        c = V(c)
        p = lambda r, z: [c + V((cos(2 * pi * (k + dec) / n) * r, sin(2 * pi * (k + dec) / n) * r, z)) for k in range(n)]
        o.add(p(r0, z0) + p(r1, z1) + [c + V((0, 0, z1))], [(k, (k + 1) % n, n + (k + 1) % n, n + k) for k in range(n)] + [(n + k, n + (k + 1) % n, 2 * n) for k in range(n)], mat)
    disque((0, 0, 0), 5.1, 4.8, 0, .5, "pierre_f"); disque((0, 0, 0), 4.3, 4.0, .5, 1.0, "pierre"); disque((0, 0, 0), 2.4, 2.0, 1.0, 1.7, "pierre_c", 8, .5)
    for sx in (-1, 1):  # deux autels où se posent les dragons
        c = (sx * 8.6, 0, 0)
        disque(c, 4.3, 4.0, 0, .55, "pierre_f"); disque(c, 3.6, 3.35, .55, 1.0, "pierre")
        lu.anneau(V(c) + V((0, 0, 1.02)), UP, 2.7, .1, 0, 0, 32, .5)
        for k in range(8):
            a = 2 * pi * k / 8; q = V(c) + V((cos(a) * 3.0, sin(a) * 3.0, 1.03)); t = V((-sin(a), cos(a), 0)); r = V((cos(a), sin(a), 0))
            lu.add([q - t * .16, q + r * .22, q + t * .16, q - r * .22], [(0, 1, 2, 3), (3, 2, 1, 0)], 0)
            if k % 2: 
                b = V(c) + V((cos(a) * 3.85, sin(a) * 3.85, .4)); o.cristal(b, b + V((cos(a) * .5, sin(a) * .5, 1.3)), .28, M("cristal"), 0, 6); o.cristal(b + t * .35, b + t * .5 + V((cos(a) * .3, sin(a) * .3, .75)), .17, M("lilas"), 0, 5)
        # rigole lumineuse vers le cœur
        for k in range(5):
            x = sx * (5.0 - .62 * k); z = 1.04 if abs(x) < 4 else .6
            lu.boite((x, 0, z), (.42, .34, .07), 0)
        # grandes griffes de pierre et d'or qui se rejoignent au-dessus du cœur
        for sy in (-1, 1):
            P = [(sx * 3.0, sy * 3.0, .6), (sx * 4.1, sy * 3.9, 3.2), (sx * 3.6, sy * 3.4, 6.2), (sx * 1.7, sy * 1.6, 8.4)]
            o.tube(P, [.95, .78, .55, .12], 7, lambda t, a: M(("pierre_f", "pierre", "pierre_f", "pierre")[int(t * 3.99)]), 0, sub=4, jit=.05)
            for t, r in ((1, .86), (2, .66)): o.tore(P[t], V(P[min(t + 1, 3)]) - V(P[t - 1]), r, .13, "or", 14)
            m = V(P[1]); lu.cristal(m + V((-sx * .5, -sy * .5, -.5)), m + V((-sx * .75, -sy * .75, .9)), .26, 0, 0, 6)
            o.boite((sx * 3.0, sy * 3.0, .75), (2.0, 2.0, .9), "pierre_f", pi / 4, .75)
    for k in range(6):  # support du cœur
        a = 2 * pi * k / 6; b = V((cos(a) * 1.5, sin(a) * 1.5, 1.6)); o.corne([b, b + V((cos(a) * .55, sin(a) * .55, .9)), b + V((cos(a) * .1, sin(a) * .1, 1.75))], .28, M("or"), 0, 6)
    lu.anneau((0, 0, 1.04), UP, 3.3, .12, 0, 0, 36, .5)
    for k in range(12):
        a = 2 * pi * k / 12; q = V((cos(a) * 3.72, sin(a) * 3.72, 1.03)); t, r = V((-sin(a), cos(a), 0)), V((cos(a), sin(a), 0))
        lu.add([q - t * .14 - r * .16, q + r * .2, q + t * .14 - r * .16], [(0, 1, 2), (2, 1, 0)], 0)
    co.cristal((0, 0, 2.2), (0, 0, 5.6), .95, 0, 0, 7); co.cristal((0, 0, 3.4), (0, 0, 2.0), .7, 0, 0, 7)
    an.tore((0, 0, 4), UP, 2.35, .16, "or", 40)
    for k in range(8):
        a = 2 * pi * k / 8; an.gemme((cos(a) * 2.52, sin(a) * 2.52, 4), (cos(a), sin(a), 0), .24, ("cristal", "rubis")[k % 2])
        an.lame((cos(a + .39) * 2.35, sin(a + .39) * 2.35, 4), (cos(a + .39) * 3.0, sin(a + .39) * 3.0, 4), .16, .07, M("or"), 0)
    return [o, lu, co, an]


# ---------------------------------------------------------------- ornements des mutations (unité ~1, origine au point d'accroche)
def ornements():
    r = []
    c = Objet("Orn_Couronne")  # Or
    c.tore((0, 0, .08), UP, .5, .09, "or", 20)
    for k in range(8):
        a = 2 * pi * k / 8; d = V((cos(a), sin(a), 0)); c.lame(d * .5 + V((0, 0, .08)), d * .6 + V((0, 0, .75 if k % 2 else .5)), .14, .05, M("or"), 0, (-sin(a), cos(a), 0), .3)
        c.gemme(d * .58 + V((0, 0, .1)), d, .09, "rubis" if k % 2 else "saphir")
    r.append(c)
    p = Objet("Orn_Lingot")  # Or : plaque dorsale
    p.lame((0, -.15, -.1), (0, .55, .8), .3, .13, M("or"), 0, (1, 0, 0), .4); p.gemme((0, -.06, .3), (0, -1, .4), .12, "rubis"); r.append(p)
    g = Objet("Orn_Diamants")
    for i, (x, y, z, q) in enumerate(((0, .25, 1.15, .24), (.32, .2, .75, .17), (-.32, .2, .78, .17), (.14, -.2, .55, .13), (-.16, -.18, .5, .13))): g.cristal((x * .3, y * .2 - .05, -.15), (x, y, z), q, 0, 0, 6)
    r.append(g)
    f = Objet("Orn_Plume")  # Arc-en-ciel : plume de crête
    for s, q in ((0, 1), (-1, .75), (1, .75)): f.lame((s * .04, 0, -.1), (s * .4, .45, 1.25 * q), .17, .05, 0, 0, (0, 1, 0) if s else (1, 0, 0), .6)
    r.append(f)
    u = Objet("Orn_Cloques")  # Radioactif
    for x, y, z, q in ((0, 0, .1, .3), (.3, .15, .03, .19), (-.27, .2, .04, .22), (.1, -.3, .02, .16), (-.2, -.22, 0, .13)): u.boule((x, y, z), q, 0, 0, 9, 6)
    r.append(u)
    e = Objet("Orn_Etoile")  # Galactique
    e.cristal((0, 0, 0), (0, 0, .7), .12, 0, 0, 4); e.cristal((0, 0, 0), (0, 0, -.7), .12, 0, 0, 4); e.cristal((0, 0, 0), (.5, 0, 0), .1, 0, 0, 4); e.cristal((0, 0, 0), (-.5, 0, 0), .1, 0, 0, 4); e.boule((0, 0, 0), .17, 0, 0, 8, 6); r.append(e)
    pl = Objet("Orn_Planete"); pl.boule((0, 0, 0), .42, M("lilas"), 0, 12, 8); pl.anneau((0, 0, 0), V((.35, .1, 1)), .74, .12, M("jaune"), 0, 28, .25); r.append(pl)
    fl = Objet("Orn_Flamme")  # Spectral : flamme fantôme
    for s, q, y in ((0, 1.2, .5), (-1, .8, .35), (1, .8, .35), (0, .6, .05)): fl.corne([(s * .1, 0, -.1), (s * .26, y * .35, q * .45), (s * .08, y, q * .8), (s * .2, y * 1.35, q * 1.1)], .2, 0, 0, 6)
    r.append(fl)
    ch = Objet("Orn_Chaine")  # Spectral : maillons brisés
    for k in range(5): ch.anneau((0, 0, -.3 * k), V((1, 0, 0)) if k % 2 else V((0, 1, 0)), .17, .05, M("acier"), 0, 12)
    r.append(ch)
    ha = Objet("Orn_Halo")  # Astral : soleil derrière la nuque
    ha.tore((0, 0, 0), (0, 1, 0), .95, .07, "or", 32); ha.tore((0, 0, 0), (0, 1, 0), .74, .035, "blanc", 28)
    for k in range(12):
        a = 2 * pi * k / 12; d = V((cos(a), 0, sin(a))); ha.lame(d * .98, d * (1.5 if k % 2 == 0 else 1.22), .1, .04, M("or"), 0, (-sin(a), 0, cos(a)), .3)
        if k % 3 == 0: ha.gemme(d * .95 - V((0, .06, 0)), (0, -1, 0), .1, "saphir")
    r.append(ha)
    return r


def materiau(dossier):
    m = bpy.data.materials.new("Palette"); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    for nom, prise in (("Color", "Base Color"), ("Roughness", "Roughness"), ("Metalness", "Metallic")):
        t = m.node_tree.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(os.path.join(dossier, f"Palette_{nom}.png")); t.interpolation = "Closest"
        if nom != "Color": t.image.colorspace_settings.name = "Non-Color"
        m.node_tree.links.new(t.outputs[0], b.inputs[prise])
    return m

def lueur():
    m = bpy.data.materials.new("Lueur"); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = b.inputs["Emission Color"].default_value = (.35, .12, 1, 1); b.inputs["Emission Strength"].default_value = 1.4
    return m

def apercus(dossier, groupes):
    sc = bpy.context.scene; L.studio(sc)
    s = bpy.data.lights.new("S", "SUN"); s.energy = 2.6; so = L.link(bpy.data.objects.new("S", s)); so.rotation_euler = (.75, 0, -.65)
    for nom, objs in groupes.items():
        for o in bpy.data.objects:
            if o.type == "MESH": o.hide_render = o not in objs
        ps = [v.co for o in objs for v in o.data.vertices]
        lo, hi = [V([f(p[i] for p in ps) for i in range(3)]) for f in (min, max)]
        c, r = (lo + hi) / 2, (hi - lo).length / 2
        for k, d in (("", V((-.75, -1, .55))), ("_arr", V((.8, 1, .5)))):
            L.camera(sc, c + d.normalized() * r * 3.1, c, 60); L.render(sc, os.path.join(dossier, "apercus", nom + k + ".png"), (640, 640))

def main():
    a = sys.argv[sys.argv.index("--") + 1:]; out = os.path.abspath(a[0]); os.makedirs(os.path.join(out, "apercus"), exist_ok=True)
    sc = L.reset()
    P = 8  # pixels par cellule
    for nom in ("Color", "Roughness", "Metalness"):
        im = bpy.data.images.new("P" + nom, G * P, G * P); px = [0, 0, 0, 1] * (G * P) ** 2
        for k, (hx, ro, me) in enumerate(MAT.values()):
            for n, g in enumerate((.78, 1, 1.18)):
                i = k * 3 + n; x, y = i % G, G - 1 - i // G
                col = [min(1, int(hx[j:j + 2], 16) / 255 * g) for j in (0, 2, 4)] if nom == "Color" else [ro if nom == "Roughness" else me] * 3
                for yy in range(P):
                    for xx in range(P):
                        q = 4 * ((y * P + yy) * G * P + x * P + xx); px[q:q + 3] = col
        im.pixels = px; im.filepath_raw = os.path.join(out, f"Palette_{nom}.png"); im.file_format = "PNG"; im.save()
    mp, ml = materiau(out), lueur()
    info, objs, groupes = {}, [], {}
    for nom, l in [("Selle_" + f.__name__[6:].capitalize(), f()) for f in (selle_cuir, selle_voltige, selle_ondine, selle_course, selle_royale)] + [("Station", station()), ("Ornements", ornements())]:
        g = []
        for m in l:
            o = m.objet(m.nom); uv = o.data.uv_layers.new(name="UVMap")
            for poly, mt, n in zip(o.data.polygons, m.mat, m.nu):
                i = mt * 3 + n; x, y = i % G, i // G
                for li in poly.loop_indices:
                    j = li - poly.loop_start; uv.data[li].uv = ((x + .5 + .15 * cos(j * 2.1)) / G, 1 - (y + .5 + .15 * sin(j * 2.1)) / G)
            o.data.materials[0] = ml if "_Lueur" in m.nom or "Coeur" in m.nom else mp
            ps = [v.co for v in o.data.vertices]; lo, hi = [V([f(p[i] for p in ps) for i in range(3)]) for f in (min, max)]; c, t = (lo + hi) / 2, hi - lo
            info[m.nom] = dict(centre=[round(x, 4) for x in (-c.x, c.z, c.y)], taille=[round(x, 4) for x in (t.x, t.z, t.y)], triangles=L.tri_count(o))
            g.append(o); objs.append(o)
        groupes[nom] = g
    json.dump(info, open(os.path.join(out, "Objets.json"), "w"), indent=1)
    print({k: v["triangles"] for k, v in info.items()})
    if "apercu" in a:
        for k, o in enumerate(groupes["Ornements"]):
            for v in o.data.vertices: v.co.x += (k % 5) * 2.6; v.co.z -= (k // 5) * 2.8
        apercus(out, groupes)
    else: L.export_fbx(os.path.join(out, "Objets.fbx"), objs, actions=False)

if __name__ == "__main__": main()
