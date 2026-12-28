# Outils communs des dragons SCULPTÉS (0 €, aucun modèle généré par IA) : sculpture par champ de distance (formes
# fondues), maillage allégé, dépliage, peinture par pixel, relief et ombre douce lus sur la forme fine, os, contrôles.
# Un script par dragon (ventelot.py, galopin.py, bourdrake.py) décrit sa forme et ses couleurs, puis appelle assembler().
#
# Règle du jeu respectée : mêmes noms d'os, mêmes parents et mêmes DIRECTIONS de repos que la famille (familles.json,
# lu dans blender/dragons_v3/phase3_familles/*.blend) : toutes les animations de la famille s'appliquent. Seules les
# longueurs changent. Os ajoutés (facultatifs) : Paupiere.L/.R, PaupiereBas.L/.R, Oreille.L/.R sous Tete.
import sys, os, math, json, time
from concurrent.futures import ThreadPoolExecutor
import bpy, bmesh
import numpy as np
import openvdb as vdb
from mathutils import Vector as V, Quaternion, Matrix

ICI = os.path.dirname(os.path.abspath(__file__))
PROJET = os.path.abspath(os.path.join(ICI, "..", "..", ".."))
sys.path.insert(0, os.path.join(PROJET, "blender", "scripts"))
sys.dont_write_bytecode = True
import lib_creature as L

SS = int(os.environ.get("SS", "2" if os.environ.get("TEX", "1024") == "1024" else "1"))    # mesures par pixel, en largeur et en hauteur
TEX = int(os.environ.get("TEX", "1024"))      # côté de l'atlas (pixels) ; TEX=512 pour un brouillon rapide
T0 = time.time()
UP, X1 = np.array((0.0, 0.0, 1.0)), np.array((1.0, 0.0, 0.0))


def dire(*a):
    print(f"[{time.time() - T0:5.1f} s]", *a, flush=True)


def A(*v):
    return np.array(v[0] if len(v) == 1 else v, dtype=np.float64)


def unit(v):
    v = A(v)
    return v / max(np.linalg.norm(v), 1e-9)


def repere(avant, haut=UP):
    """(avant, côté gauche +X, haut) orthonormés."""
    f = unit(avant)
    s = np.cross(haut, f)
    if np.linalg.norm(s) < 1e-5:
        s = np.cross(X1, f)
    s = unit(s)
    return f, s, np.cross(f, s)


def hexc(h):
    h = h.lstrip("#")
    return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])


def srgb_lin(c):
    c = np.asarray(c, float)
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def lisse(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def mel(a, b, t):
    t = np.asarray(t, float)
    if t.ndim and (np.ndim(a) > t.ndim or np.ndim(b) > t.ndim or np.shape(b) == (3,) or np.shape(a) == (3,)):
        t = t[..., None]
    return a * (1 - t) + b * t


def degrade(t, arrets):
    """Dégradé [(position, 'RRGGBB'), ...] évalué sur un tableau quelconque -> (..., 3)."""
    t = np.clip(np.asarray(t, float), 0, 1)
    xs = [s[0] for s in arrets]
    cs = [hexc(s[1]) for s in arrets]
    return np.stack([np.interp(t, xs, [c[k] for c in cs]) for k in range(3)], -1)


def courbe(pts, n):
    """Courbe de Catmull-Rom passant par pts (k, d) -> (n + 1, d)."""
    P = np.array([np.atleast_1d(p) for p in pts], float)
    k = len(P)
    Q = np.vstack([2 * P[0] - P[1], P, 2 * P[-1] - P[-2]])
    t = np.linspace(0, k - 1, n + 1)
    i = np.minimum(t.astype(int), k - 2)
    f = (t - i)[:, None]
    p0, p1, p2, p3 = Q[i], Q[i + 1], Q[i + 2], Q[i + 3]
    return 0.5 * (2 * p1 + (p2 - p0) * f + (2 * p0 - 5 * p1 + 4 * p2 - p3) * f ** 2 + (-p0 + 3 * p1 - 3 * p2 + p3) * f ** 3)


# ================================================================ bruit et motifs
def hash3(c, k):
    v = np.sin(c[:, 0] * (127.1 + k * 13.7) + c[:, 1] * (311.7 + k * 7.1) + c[:, 2] * (74.7 + k * 3.3)) * 43758.5453
    return v - np.floor(v)


def bruit(P, echelle=1.0, octaves=2, graine=0):
    """Bruit doux 0..1 (valeurs aux nœuds d'une grille, interpolées)."""
    out, amp, tot = np.zeros(len(P)), 1.0, 0.0
    for o in range(octaves):
        q = P * (2.0 ** o) / echelle + 17.3 * (o + 1) + graine * 3.7
        b = np.floor(q)
        f = q - b
        f = f * f * (3 - 2 * f)
        acc = np.zeros(len(P))
        for i in (0, 1):
            for j in (0, 1):
                for k in (0, 1):
                    w = (f[:, 0] if i else 1 - f[:, 0]) * (f[:, 1] if j else 1 - f[:, 1]) * (f[:, 2] if k else 1 - f[:, 2])
                    acc += w * hash3(b + A(i, j, k), graine)
        out += amp * acc
        tot += amp
        amp *= 0.5
    return out / tot


def voronoi(P, taille, graine=0):
    """Cellules : (distance au centre, distance au 2e centre, numéro 0..1, vecteur vers le centre), en unités de cellule."""
    q = P / (taille[:, None] if np.ndim(taille) else taille)
    base = np.floor(q)
    f = q - base
    b1, b2, idh, vec = np.full(len(P), 9.0), np.full(len(P), 9.0), np.zeros(len(P)), np.zeros_like(P)
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            for dz in (-1, 0, 1):
                off = A(dx, dy, dz)
                cell = base + off
                jit = np.stack([hash3(cell, graine), hash3(cell, graine + 1), hash3(cell, graine + 2)], 1)
                dv = off + 0.1 + 0.8 * jit - f
                dist = np.sqrt((dv * dv).sum(1))
                m1 = dist < b1
                m2 = (~m1) & (dist < b2)
                b2 = np.where(m1, b1, np.where(m2, dist, b2))
                idh = np.where(m1, hash3(cell, graine + 5), idh)
                vec = np.where(m1[:, None], dv, vec)
                b1 = np.where(m1, dist, b1)
    return b1, b2, idh, vec


def tuiles(s, t, pas_s, pas_t):
    """Écailles en tuiles : s = abscisse (croît vers la QUEUE), t = position en travers. -> (bord 0..1, numéro, k le long,
    s et t du centre de l'écaille : pour décider écaille par écaille). bord = 0 sur le liseré arrondi, 1 au centre."""
    best = np.full(len(s), 9.0)
    ident = np.zeros(len(s))
    haut = np.zeros(len(s))
    sc, tc = np.zeros(len(s)), np.zeros(len(s))
    prof = np.full(len(s), -1e9)
    r0 = np.floor(s / pas_s)
    for dr in (1, 0, -1):                       # la rangée la plus proche de la tête recouvre la suivante
        r = r0 + dr
        dec = np.where(np.mod(r, 2) > 0.5, 0.5, 0.0)
        c = np.round(t / pas_t - dec) + dec
        x = (t / pas_t - c) * 2                 # -1..1 en travers
        y = s / pas_s - r                       # 0 = racine de la rangée r
        d = np.sqrt(x * x + np.maximum(y - 0.35, 0) ** 2 * 1.35)      # bout arrondi vers la queue
        dedans = (d < 1.0) & (y > -0.6)
        p = -r
        m = dedans & (p > prof)
        best = np.where(m, d, best)
        ident = np.where(m, np.mod(np.sin(r * 12.9898 + c * 78.233) * 43758.5453, 1.0), ident)
        haut = np.where(m, y, haut)
        sc, tc = np.where(m, (r + 0.4) * pas_s, sc), np.where(m, c * pas_t, tc)
        prof = np.where(m, p, prof)
    return np.clip(1 - np.minimum(best, 1.0), 0, 1), ident, haut, sc, tc


# ================================================================ sculpture : formes de base et champ de distance
def smin(a, b, k):
    if k <= 0:
        return np.minimum(a, b)
    h = np.maximum(k - np.abs(a - b), 0) / k
    return np.minimum(a, b) - h * h * k * 0.25


def smax(a, b, k):
    return -smin(-a, -b, k)


class Forme:
    def __init__(self, lo, hi, f, miroir):
        self.lo, self.hi, self.f, self.miroir = A(lo), A(hi), f, miroir


def fendre_gueule(ch, O, axes, ech, ligne, coin, fente=0.02, levre=0.05, retrait=0.035, pente=-0.45, palais=None, arriere=0.35, bords=None,
                  orbites=None, mur=0.1, menton=0.8):
    """Sépare la mâchoire du bas. Repère de la tête : a vers l'avant, b vers le côté, c vers le haut, en unités `ech`.
    ligne(a, b) = hauteur c de la fente des lèvres ; coin = a du coin de la bouche ; pente < 0 : la coupe
    part en arrière sous le coin, la mâchoire emporte tout le bas (sinon la gorge fait une deuxième lèvre, gueule ouverte).
    palais = (a, demi-longueur, demi-largeur, creux haut, creux bas). bords = demi-largeur de la mâchoire (bec : les joues
    restent à la tête). orbites = (centre, rayon) : le palais laisse un mur sous les yeux. menton : la mâchoire ne
    descend pas plus bas (sinon elle emporte un morceau du poitrail). Rend le Champ de la mâchoire."""
    f, s, u = axes
    O = A(O)
    r = ech * 4.0
    sl = ch.tranche(O - r, O + r)
    x, y, z = ch.coords(sl)
    x, y, z = x - O[0], y - O[1], z - O[2]
    a = (x * f[0] + y * f[1] + z * f[2]) / ech
    b = (x * s[0] + y * s[1] + z * s[2]) / ech
    c = (x * u[0] + y * u[1] + z * u[2]) / ech
    plein = ch.D[sl].copy()
    profond = ch.marques.pop("plein", ch.D)[sl].copy()     # profondeur sous la peau, orbites non comptées
    g = (c - ligne(a, b)) * ech
    w = ((coin - a) + pente * (ligne(np.float32(coin), np.float32(0)) - c)) * ech / math.sqrt(1 + pente * pente)
    zone = smax(smax(g, w, 0.1), (-menton - c) * ech, 0.1)
    if bords:
        zone = smax(zone, (np.abs(b) - bords) * ech, 0.08)
    haut = smax(plein, fente / 2 - zone, levre)
    bas = smax(plein + retrait, zone + fente / 2, levre)
    if orbites:                              # plancher sous les yeux : la bouche ne s'ouvre jamais dans l'orbite
        haut = smin(haut, smax(smax(profond + 0.03, fente / 2 - zone, levre), zone - 1.4 * mur, 0.03), 0.02)
    cache = smax(smax(plein + 0.2 * ech, g + 0.05 * ech, 0.05), ((coin - arriere) - a) * ech, 0.1)
    if bords:
        cache = smax(cache, (np.abs(b) - bords * 0.8) * ech, 0.08)
    bas = smin(bas, cache, 0.02)
    if palais:
        pa, pl, pw, ph, pb = palais
        cc = c - ligne(a, b)
        for creux, signe in ((ph, 1), (pb, -1)):
            k0 = np.sqrt(((a - pa) / pl) ** 2 + (b / pw) ** 2 + (cc / creux) ** 2)
            e = (k0 - 1) * creux * ech
            if signe > 0:
                if orbites:
                    q = A(orbites[0]) - O
                    e = smax(e, mur + orbites[1] - np.sqrt((np.abs(x + O[0]) - abs(q[0] + O[0])) ** 2 + (y - q[1]) ** 2 + (z - q[2]) ** 2), 0.04)
                haut = smax(haut, -e, 0.04)
            else:
                bas = smax(bas, -e, 0.04)
    M = ch.marques.setdefault("gueule", np.full(ch.n, 9.0, np.float32))
    M[:] = 9.0
    M[sl] = profond
    ch.D[sl] = haut
    m = Champ.__new__(Champ)
    m.lo, m.pas = ch.lo + np.array([q.start for q in sl]) * ch.pas, ch.pas
    m.n = np.array(plein.shape)
    m.D = bas.astype(np.float32)
    for q in range(3):                       # la boîte est toujours fermée
        i = [slice(None)] * 3
        for e in (0, -1):
            i[q] = e
            m.D[tuple(i)] = np.maximum(m.D[tuple(i)], ch.pas)
    m.axes = [ch.axes[i][sl[i]] for i in range(3)]
    m.marques = {"gueule": profond}
    return m


def palais_ferme(ch, tete, O, f, ech, ligne, coin, larg=0.42, haut=0.17, bas=0.07, levres=0.14):
    """Creux de la gueule arrêté derrière des lèvres pleines : la bouche est vraiment fermée au repos."""
    avant = float((ch.impact(tete(3, 0, float(ligne(np.float64(1.4), 0.0))), -f) - O) @ f) / ech - levres
    return (avant + coin - 0.02) / 2, (avant - coin + 0.02) / 2, larg, haut, bas


def levres(a, b, c, prof, ligne, coin, ech, pente=-0.45, couvert=None, orbite=None):
    """Peinture de la bouche : (trait sombre du sourire, intérieur rouge). Le rouge commence derrière le bord des lèvres
    (plus loin encore sous la joue) : rien ne dépasse au repos, tout l'intérieur est rouge quand la gueule s'ouvre.
    couvert(k) = `cachee` aux points k : sous la ligne des lèvres, la paroi du fond n'est rouge que si la mâchoire la cache au repos.
    orbite = (distance à l'œil / rayon, `dehors`) : le creux de l'œil reste couleur de peau, son revers côté bouche est rouge."""
    devant = a - (coin + pente * (ligne(np.float64(coin), 0.0) - c))
    trait = (1 - lisse(np.abs(c - ligne(a, b)) * ech, 0.012, 0.032)) * lisse(a, coin - 0.02, coin + 0.06)
    bord = 0.075 + 0.045 * (1 - lisse(devant, 0.0, 0.1))
    if couvert is None:
        dedans = lisse(prof, bord, bord + 0.05)
    else:
        fond = lisse(ligne(a, b) - c, -0.02, 0.06)
        k = np.where((fond > 0) & (prof > 0.11))[0]
        cou = np.zeros(len(prof))
        if len(k):
            cou[k] = couvert(k)
        dedans = lisse(prof, bord, bord + 0.05) * (1 - fond) + cou * fond * lisse(prof, 0.11, 0.16)
    if orbite is not None:
        dedans = dedans * np.maximum(lisse(orbite[0], 1.055, 1.095), lisse(orbite[1], -0.1, 0.2))
    return trait, dedans


def sous_levres(O, axes, ech, ligne):
    """Fonction qui dit si des points de la peau sont plus bas que la ligne des lèvres (là où la mâchoire se détache du cou)."""
    def test(Q):
        v = (Q - O) / ech
        return (v @ axes[2] - ligne(v @ axes[0], v @ axes[1])) * ech < -0.11
    return test


def cachee(P, N, tete, machoire, coupe, rayons=40, portee=1.0):
    """1 : surface invisible gueule fermée. De chaque point, sous la peau, partent des rayons vers l'extérieur ; s'il n'en sort
    aucun entre la tête et la mâchoire par la `coupe` (voir `sous_levres` ; la fente des lèvres et l'orbite, bouchée par
    l'œil, ne comptent pas), elle ne se verra qu'à l'ouverture et peut être rouge.
    0 : on la voit au repos, par-dessous ou de côté, elle reste de peau."""
    vus = np.zeros(len(P))
    for i in range(rayons):                  # directions réparties sur la sphère, ramenées du côté de la normale
        z = 1 - (2 * i + 1) / rayons
        r, t_ = math.sqrt(1 - z * z), i * 2.39996323
        d = A(r * math.cos(t_), r * math.sin(t_), z)
        D_ = np.where((N @ d)[:, None] < 0, -1.0, 1.0) * d + N * 0.35
        D_ /= np.linalg.norm(D_, axis=1)[:, None]
        vif, t, sous = np.arange(len(P)), np.full(len(P), 0.03), np.ones(len(P), bool)
        while len(vif):
            q = P[vif] + D_[vif] * t[vif][:, None]
            e = np.minimum(tete.lire(q), machoire.lire(q))
            ok = e > -0.006                                   # sinon la matière arrête le rayon
            perce = np.nonzero(ok & sous[vif])[0]
            perce = perce[tete.lire(q[perce], "gueule") > 0]  # le rayon vient de traverser la peau
            sous[vif[perce]] = False
            ok[perce] &= coupe(q[perce])
            vif, e = vif[ok], e[ok]
            t[vif] += np.clip(e, 0.03, 0.12)
            sorti = t[vif] > portee
            vus[vif[sorti & ~sous[vif]]] += 1                 # resté sous la peau : il n'a fait que traverser la bouche
            vif = vif[~sorti]
    return 1 - lisse(vus / rayons, 0.0, 0.03)


def dehors(P, N, centre):
    """1 : la surface tourne le dos au centre de l'œil (ou à son miroir) ; -1 : elle lui fait face."""
    m = np.where(P[:, :1] < 0, -1.0, 1.0) * np.array([[1.0, 0, 0]]) + np.array([[0, 1.0, 1.0]])
    d = P * m - A(centre)
    return (N * m * d).sum(1) / (np.linalg.norm(d, axis=1) + 1e-6)


def chair(prof):
    """Intérieur de la gueule : rouge au bord des lèvres, presque noir au fond."""
    return degrade(lisse(prof, 0.08, 0.75), [(0, "B23A4E"), (0.45, "7E2036"), (1, "3E0C1C")])


MX = np.array((-1.0, 1.0, 1.0))


def ellipsoide(c, r, axes=None):
    """axes = (avant, côté, haut) et r = (r_avant, r_côté, r_haut) ; r seul = boule."""
    c = A(c)
    r = np.full(3, float(r)) if np.ndim(r) == 0 else A(r)
    M = np.eye(3) if axes is None else np.array([unit(a) for a in axes])
    ext = np.sqrt(((M * r[:, None]) ** 2).sum(0))

    def f(x, y, z, marge):
        dx, dy, dz = x - c[0], y - c[1], z - c[2]
        k0 = k1 = 0.0
        for i in range(3):
            q = dx * M[i, 0] + dy * M[i, 1] + dz * M[i, 2]
            k0 = k0 + (q / r[i]) ** 2
            k1 = k1 + (q / r[i] ** 2) ** 2
        k0 = np.sqrt(k0)
        return k0 * (k0 - 1) / (np.sqrt(k1) + 1e-6)
    return Forme(c - ext, c + ext, f, lambda: ellipsoide(c * MX, r, M * MX))


def fuseau(pts, rayons, n=None, haut=UP):
    """Volume lisse le long d'une courbe. rayons : r ou (r_côté, r_haut) par point."""
    pts = np.array([A(p) for p in pts])
    ray = np.array([(r, r) if np.ndim(r) == 0 else tuple(r) for r in rayons], float)
    n = n or max(6, 5 * (len(pts) - 1))
    if len(pts) == 2:
        t = np.linspace(0, 1, n + 1)[:, None]
        Q, R = pts[0] * (1 - t) + pts[1] * t, ray[0] * (1 - t) + ray[1] * t
    else:
        Q, R = courbe(pts, n), np.maximum(courbe(ray, n), 0.01)
    rm = R.max()

    def f(x, y, z, marge):
        T = np.full((x.size, y.size, z.size), 9.0, np.float32)
        axes = (x.ravel(), y.ravel(), z.ravel())
        for i in range(len(Q) - 1):
            a, b = Q[i], Q[i + 1]
            m = max(R[i].max(), R[i + 1].max()) + marge
            sl = []
            for k in range(3):
                i0 = np.searchsorted(axes[k], min(a[k], b[k]) - m)
                i1 = np.searchsorted(axes[k], max(a[k], b[k]) + m)
                sl.append(slice(i0, i1))
            if any(s.stop <= s.start for s in sl):
                continue
            px = axes[0][sl[0]][:, None, None] - a[0]
            py = axes[1][sl[1]][None, :, None] - a[1]
            pz = axes[2][sl[2]][None, None, :] - a[2]
            d = b - a
            ll = max(np.linalg.norm(d), 1e-6)
            fd, sd, ud = repere(d / ll, haut)
            q = px * fd[0] + py * fd[1] + pz * fd[2]
            h = np.clip(q / ll, 0, 1)
            pf = q - h * ll
            ps = px * sd[0] + py * sd[1] + pz * sd[2]
            pu = px * ud[0] + py * ud[1] + pz * ud[2]
            rs = R[i, 0] + (R[i + 1, 0] - R[i, 0]) * h
            ru = R[i, 1] + (R[i + 1, 1] - R[i, 1]) * h
            rf = np.minimum(rs, ru)
            k0 = np.sqrt((ps / rs) ** 2 + (pu / ru) ** 2 + (pf / rf) ** 2)
            k1 = np.sqrt((ps / rs ** 2) ** 2 + (pu / ru ** 2) ** 2 + (pf / rf ** 2) ** 2) + 1e-6
            T[tuple(sl)] = np.minimum(T[tuple(sl)], k0 * (k0 - 1) / k1)
        return T
    return Forme(Q.min(0) - rm, Q.max(0) + rm, f, lambda: fuseau(pts * MX, ray, n, A(haut) * MX))


def touffe(base, bout, r, plat=0.6, courbure=0.0, haut=UP):
    """Mèche de duvet : grosse à la base, en pointe douce ; courbure > 0 : la pointe se relève. À fondre dans un Champ."""
    base, bout = A(base), A(bout)
    lg = np.linalg.norm(bout - base)
    mil = (base + bout) / 2 - unit(haut) * courbure * lg
    return fuseau([base, mil, bout], [(r, r * plat), (r * 0.84, r * 0.72 * plat), (0.03, 0.03)], 9, haut)


class Champ:
    """Champ de distance signée sur une grille (négatif à l'intérieur)."""

    def __init__(self, lo, hi, pas):
        self.lo, self.pas = np.floor(A(lo) / pas) * pas, float(pas)      # x = 0 tombe sur un nœud : maillage symétrique
        self.n = np.ceil((A(hi) - self.lo) / pas).astype(int) + 1
        self.D = np.full(self.n, 9.0, np.float32)
        self.axes = [(self.lo[i] + np.arange(self.n[i]) * pas).astype(np.float32) for i in range(3)]
        self.marques = {}

    def tranche(self, lo, hi):
        a = np.clip(np.floor((A(lo) - self.lo) / self.pas).astype(int), 0, self.n)
        b = np.clip(np.ceil((A(hi) - self.lo) / self.pas).astype(int) + 1, 0, self.n)
        return tuple(slice(i, j) for i, j in zip(a, b))

    def coords(self, sl):
        return self.axes[0][sl[0]][:, None, None], self.axes[1][sl[1]][None, :, None], self.axes[2][sl[2]][None, None, :]

    def _faire(self, forme, k, sym, marque, op):
        for fo in ([forme, forme.miroir()] if sym else [forme]):
            m = k + 4 * self.pas
            sl = self.tranche(fo.lo - m, fo.hi + m)
            if any(s.stop <= s.start for s in sl):
                continue
            d = np.broadcast_to(fo.f(*self.coords(sl), m), [s.stop - s.start for s in sl]).astype(np.float32)
            if op == "+":
                self.D[sl] = smin(self.D[sl], d, k)
            elif op == "-":
                self.D[sl] = smax(self.D[sl], -d, k)
            if marque:
                M = self.marques.setdefault(marque, np.full(self.n, 9.0, np.float32))
                M[sl] = np.minimum(M[sl], d)
        return self

    def plus(self, forme, k=0.15, sym=False, marque=None):
        return self._faire(forme, k, sym, marque, "+")

    def moins(self, forme, k=0.05, sym=False, marque=None):
        return self._faire(forme, k, sym, marque, "-")

    def marquer(self, nom, forme, sym=False):
        return self._faire(forme, 0.3, sym, nom, "=")

    def depasse(self, bout, seuil=0.12):
        """Le bout d'une mèche sort-il assez du corps ? Presque noyée, elle ne ferait qu'une bosse."""
        d = float(self.lire(A(bout)[None])[0])
        if d < seuil:
            dire(f"  mèche noyée, retirée ({d:.2f})", np.round(bout, 2))
        return d >= seuil

    def lire(self, P, G=None):
        """Lecture interpolée en des points (N, 3)."""
        G = self.D if G is None else (self.marques[G] if isinstance(G, str) else G)
        q = (P - self.lo) / self.pas
        i = np.clip(np.floor(q).astype(np.int64), 0, self.n - 2)
        f = np.clip(q - i, 0, 1)
        g = G.reshape(-1)
        sx, sy = self.n[1] * self.n[2], self.n[2]
        b = i[:, 0] * sx + i[:, 1] * sy + i[:, 2]
        fx, fy, fz = f[:, 0], f[:, 1], f[:, 2]
        c00 = g[b] * (1 - fz) + g[b + 1] * fz
        c01 = g[b + sy] * (1 - fz) + g[b + sy + 1] * fz
        c10 = g[b + sx] * (1 - fz) + g[b + sx + 1] * fz
        c11 = g[b + sx + sy] * (1 - fz) + g[b + sx + sy + 1] * fz
        return (c00 * (1 - fy) + c01 * fy) * (1 - fx) + (c10 * (1 - fy) + c11 * fy) * fx

    def normale(self, P, e=None):
        e = e or self.pas
        g = np.stack([self.lire(P + d) - self.lire(P - d) for d in np.eye(3) * e], 1)
        return g / np.maximum(np.linalg.norm(g, axis=1, keepdims=True), 1e-6)

    def courbure(self, P, e):
        """> 0 sur une bosse, < 0 dans un creux (environ 1 / rayon)."""
        return (sum(self.lire(P + d) + self.lire(P - d) for d in np.eye(3) * e) - 6 * self.lire(P)) / (e * e) * 0.5

    def ombre(self, P, N, portee=1.2, rayons=14):
        """Ombre douce des creux (1 = dégagé) : lecture du champ dans l'hémisphère autour de la normale."""
        t = np.where(np.abs(N[:, 2:3]) < 0.9, UP[None, :], X1[None, :])
        a = np.cross(N, t)
        a /= np.maximum(np.linalg.norm(a, axis=1, keepdims=True), 1e-6)
        b = np.cross(N, a)
        tot, poids = np.zeros(len(P)), 0.0
        for k in range(rayons):
            z = 1 - (k + 0.5) / rayons * 0.9
            ph = k * 2.399963
            r = math.sqrt(1 - z * z)
            d = N * z + a * (r * math.cos(ph)) + b * (r * math.sin(ph))
            libre = np.ones(len(P))
            for q in (0.12, 0.28, 0.55, 1.0):
                h = q * portee
                libre = np.minimum(libre, np.clip(self.lire(P + d * h) / (h * 0.6) + 0.15 + q * 0.25, 0, 1))
            tot += libre * z
            poids += z
        return tot / poids

    def impact(self, o, d, tmax=12.0):
        """Premier point de la surface depuis o dans la direction d (ou None)."""
        o, d = A(o), unit(d)
        t = np.arange(0, tmax, self.pas * 0.5)
        v = self.lire(o[None] + d[None] * t[:, None])
        s = np.nonzero((v[:-1] > 0) != (v[1:] > 0))[0]
        if not len(s):
            return None
        i = s[0]
        q = v[i] / (v[i] - v[i + 1])
        return o + d * (t[i] + q * (t[i + 1] - t[i]))

    def mailler(self, nom):
        g = vdb.FloatGrid(9.0)
        g.copyFromArray(self.D)
        pts, tri, quad = g.convertToPolygons(0.0, 0.0)
        pts = pts.astype(np.float64) * self.pas + self.lo
        fac = [quad[:, ::-1]] if len(quad) else []
        me = bpy.data.meshes.new(nom)
        F = np.concatenate(fac) if fac else np.zeros((0, 4), int)
        me.vertices.add(len(pts))
        me.vertices.foreach_set("co", pts.astype(np.float32).ravel())
        me.loops.add(F.size)
        me.loops.foreach_set("vertex_index", F.astype(np.int32).ravel())
        me.polygons.add(len(F))
        me.polygons.foreach_set("loop_start", np.arange(0, F.size, 4, dtype=np.int32))
        me.update(calc_edges=True)
        me.validate()
        o = L.link(bpy.data.objects.new(nom, me))
        # sens des faces : la normale doit suivre le champ
        n = np.zeros(len(me.polygons) * 3, np.float32)
        me.polygons.foreach_get("normal", n)
        c = np.zeros(len(me.polygons) * 3, np.float32)
        me.polygons.foreach_get("center", c)
        n, c = n.reshape(-1, 3), c.reshape(-1, 3).astype(np.float64)
        if ((n * self.normale(c)).sum(1)).mean() < 0:
            me.flip_normals()
        return o


def garder_morceau_principal(o, minimum=0.02):
    """Retire les miettes détachées (moins de `minimum` du plus grand morceau). Retourne le nombre retiré."""
    bm = bmesh.new()
    bm.from_mesh(o.data)
    vus, groupes = set(), []
    for v in bm.verts:
        if v.index in vus:
            continue
        pile, g = [v], []
        vus.add(v.index)
        while pile:
            a = pile.pop()
            g.append(a)
            for e in a.link_edges:
                b = e.other_vert(a)
                if b.index not in vus:
                    vus.add(b.index)
                    pile.append(b)
        groupes.append(g)
    groupes.sort(key=len, reverse=True)
    n = 0
    for g in groupes[1:]:
        if len(g) < len(groupes[0]) * minimum:
            bmesh.ops.delete(bm, geom=g, context="VERTS")
            n += 1
    bm.to_mesh(o.data)
    bm.free()
    return n


def alleger(o, cible, champ, finesse=None, sym=True):
    """Réduit le maillage à `cible` triangles : mailles régulières, plus serrées là où la forme tourne vite.
    finesse(P) = multiplicateur de densité (1 = corps, 1,5 à 2,5 = visage)."""
    me = o.data
    P = np.zeros(len(me.vertices) * 3, np.float32)
    me.vertices.foreach_get("co", P)
    P = P.reshape(-1, 3).astype(np.float64)
    d = 0.6 + 0.4 * np.minimum(np.abs(champ.courbure(P, 0.12)), 4.0)
    if finesse is not None:
        d = d * finesse(P)
    # Blender : coût d'une arête = longueur x (2 - somme des poids) -> poids faible = zone gardée fine
    w = 1 - d / d.max()
    g = o.vertex_groups.new(name="densite")
    q = np.round(w * 60).astype(int)
    for k in range(61):
        idx = np.nonzero(q == k)[0]
        if len(idx):
            g.add(idx.tolist(), max(k / 60, 0.004), "REPLACE")
    m = o.modifiers.new("Alleger", "DECIMATE")
    m.ratio = min(1.0, cible / max(L.tri_count(o), 1))
    m.use_symmetry = sym
    m.symmetry_axis = "X"
    m.vertex_group = "densite"
    m.vertex_group_factor = 1.0
    L.apply_all(o)
    o.vertex_groups.clear()
    # détend les mailles puis les recale sur la forme fine
    me = o.data
    n = len(me.vertices)
    P = np.zeros(n * 3, np.float32)
    me.vertices.foreach_get("co", P)
    P = P.reshape(-1, 3).astype(np.float64)
    E = np.zeros(len(me.edges) * 2, np.int32)
    me.edges.foreach_get("vertices", E)
    E = E.reshape(-1, 2)
    deg = np.maximum(np.bincount(E.ravel(), minlength=n), 1)[:, None]
    for _ in range(3):
        S = np.zeros_like(P)
        np.add.at(S, E[:, 0], P[E[:, 1]])
        np.add.at(S, E[:, 1], P[E[:, 0]])
        P += 0.35 * (S / deg - P)
        for _ in range(2):
            P -= champ.normale(P) * np.clip(champ.lire(P), -0.1, 0.1)[:, None]
    me.vertices.foreach_set("co", P.astype(np.float32).ravel())
    me.update()
    return o


# ================================================================ squelette
class Squelette:
    def __init__(self, famille, K=None, decalages=None, k_attache=None):
        """K : longueur de chaque os (× famille). decalages : déplacement ajouté à la tête d'un os.
        k_attache : facteur sur la distance entre l'os et son parent (hanches, épaules)."""
        K, dec, ka = K or {}, decalages or {}, k_attache or {}
        FAM = json.load(open(os.path.join(ICI, "familles.json"), encoding="utf-8"))[famille]
        self.famille, self.ref = famille, {n: (p, A(h), A(t)) for n, p, h, t in FAM}
        self.ordre = [b[0] for b in FAM]
        self.P, self.ajouts = {}, []
        base = lambda n: n[:-2] if n.endswith((".L", ".R")) else n
        for n in self.ordre:
            p, h, t = self.ref[n]
            d = t - h
            kl = K.get(n, K.get(base(n), K.get("Doigt", 1.0) if base(n).startswith("Doigt") else 1.0))
            if p is None:
                nh = h.copy()
            else:
                ph, pt = self.ref[p][1], self.ref[p][2]
                if np.linalg.norm(h - pt) < 1e-3:
                    nh = self.P[p][1].copy()
                else:
                    nh = self.P[p][0] + (h - ph) * ka.get(base(n), 1.0)
            e = dec.get(n, dec.get(base(n)))
            if e is not None:
                e = A(e)
                nh = nh + (e * MX if n.endswith(".R") else e)
            self.P[n] = (nh, nh + d * kl)

    def H(self, n):
        return self.P[n][0].copy()

    def T(self, n):
        return self.P[n][1].copy()

    def M(self, n, q=0.5):
        return self.P[n][0] * (1 - q) + self.P[n][1] * q

    def D(self, n):
        return unit(self.P[n][1] - self.P[n][0])

    def ajouter(self, nom, tete, queue, parent, axe_z=None):
        self.ajouts.append((nom, A(tete), A(queue), parent, axe_z))
        self.P[nom] = (A(tete), A(queue))

    def armature(self, nom):
        os_ = [(n, tuple(self.P[n][0]), tuple(self.P[n][1]), self.ref[n][0], False) for n in self.ordre]
        arm = L.armature(nom, os_ + [(n, tuple(h), tuple(t), p, False) for n, h, t, p, _ in self.ajouts])
        bpy.context.view_layer.objects.active = arm
        bpy.ops.object.mode_set(mode="EDIT")
        for n, h, t, p, z in self.ajouts:
            if z is not None:
                arm.data.edit_bones[n].align_roll(V(z))
        bpy.ops.object.mode_set(mode="OBJECT")
        return arm


# ================================================================ atlas : cases peintes des pièces rapportées
class Atlas:
    """Corps : carré [0, cote]² en bas à gauche. Le reste (colonne de droite et bande du haut) reçoit les cases."""

    def __init__(self, cote=768):
        cote = cote * TEX // 1024                # toutes les tailles sont données pour un atlas de 1024
        self.cote, self.cases = cote, {}
        self.etageres = [[cote, 0, TEX, TEX, cote, 0], [0, cote, cote, TEX, 0, cote]]    # x0, y0, x1, y1, curseur x, curseur y
        self.h_ligne = [0, 0]

    def case(self, nom, l, h, peintre, relief=0.0):
        """peintre(U, V) -> (couleur, rugosité, hauteur ou None) ; U en travers, V le long, 0..1."""
        l, h = l * TEX // 1024, h * TEX // 1024
        for k, e in enumerate(self.etageres):
            x0, y0, x1, y1, cx, cy = e
            if cx + l > x1:
                cx, cy = x0, cy + self.h_ligne[k]
                if cy + h > y1:
                    continue
                self.h_ligne[k] = 0
            if cy + h <= y1 and cx + l <= x1:
                e[4], e[5] = cx + l, cy
                self.h_ligne[k] = max(self.h_ligne[k], h)
                self.cases[nom] = (cx, cy, l, h, peintre, relief)
                return nom
        raise RuntimeError(f"Atlas plein : {nom} {l} x {h}")

    def uv(self, nom, U, W, marge=1.5):
        marge = max(marge * TEX / 1024, 0.75)
        x, y, l, h, _, _ = self.cases[nom]
        return (x + marge + np.clip(U, 0, 1) * (l - 2 * marge)) / TEX, (y + marge + np.clip(W, 0, 1) * (h - 2 * marge)) / TEX


# ================================================================ pièces rapportées (plumes, ailes, griffes, yeux...)
PIECES = []       # (objet, permis, neon)


def piece(nom, verts, faces, uvs, case, permis, atlas, neon=False, sym=False, nom_miroir=None, ferme=True):
    """uvs : un (u, v) par sommet, ou un par coin de face (liste de listes). sym : ajoute aussi la pièce miroir (.L -> .R)."""
    out = []
    for cote in ((1, -1) if sym else (1,)):
        P = np.array(verts, float) * (MX if cote < 0 else 1.0)
        F = [tuple(reversed(f)) for f in faces] if cote < 0 else [tuple(f) for f in faces]
        n = nom if cote > 0 else (nom_miroir or nom.replace(".L", ".R"))
        me = bpy.data.meshes.new(n)
        me.from_pydata([tuple(p) for p in P], [], F)
        uvl = me.uv_layers.new(name="UVMap")
        par_coin = isinstance(uvs[0][0], (tuple, list, np.ndarray))
        k = 0
        for i, f in enumerate(faces):
            coins = [uvs[i][j] for j in range(len(f))] if par_coin else [uvs[v] for v in f]
            if cote < 0:
                coins = coins[::-1]
            for u, w in coins:
                uvl.data[k].uv = atlas.uv(case, u, w) if case else (0.0, 0.0)
                k += 1
        me.polygons.foreach_set("use_smooth", np.ones(len(me.polygons), bool))
        if ferme:                            # volume fermé : normales vers l'extérieur
            bm = bmesh.new()
            bm.from_mesh(me)
            bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
            bm.to_mesh(me)
            bm.free()
        me.update()
        o = L.link(bpy.data.objects.new(n, me))
        pm = permis
        if cote < 0:
            mir = lambda l: [b.replace(".L", ".R") for b in l]
            pm = dict(permis, os=mir(permis["os"])) if isinstance(permis, dict) else mir(permis)
        PIECES.append((o, pm, neon))
        out.append(o)
    return out


def tige(nom, pts, rayons, n, case, permis, atlas, seg=None, haut=UP, plat=1.0, bout="pointe", base=False, neon=False,
         sym=False, v0=0.0, v1=1.0):
    """Tube fin le long d'une courbe : u fait le tour, v va de la base au bout."""
    seg = seg or 3 * (len(pts) - 1)
    Q = courbe(pts, seg) if len(pts) > 2 else np.linspace(A(pts[0]), A(pts[1]), seg + 1)
    ray = np.interp(np.linspace(0, 1, seg + 1), np.linspace(0, 1, len(rayons)), rayons)
    vs, fs, uv = [], [], []
    for i in range(seg + 1):
        d = Q[min(i + 1, seg)] - Q[max(i - 1, 0)]
        f, s, u = repere(d, haut)
        for j in range(n):
            a = 2 * math.pi * j / n
            vs.append(Q[i] + (s * math.cos(a) + u * math.sin(a) * plat) * ray[i])
            uv.append((abs(1 - 2 * j / n), v0 + (v1 - v0) * i / seg))
    for i in range(seg):
        for j in range(n):
            k = (j + 1) % n
            fs.append((i * n + j, i * n + k, (i + 1) * n + k, (i + 1) * n + j))
    if bout:
        vs.append(Q[-1] + unit(Q[-1] - Q[-2]) * (ray[-1] * (1.6 if bout == "pointe" else 0.7)))
        uv.append((0.5, v1))
        c = len(vs) - 1
        fs += [(seg * n + j, seg * n + (j + 1) % n, c) for j in range(n)]
    if base:
        vs.append(Q[0] - unit(Q[1] - Q[0]) * ray[0] * 0.7)
        uv.append((0.5, v0))
        c = len(vs) - 1
        fs += [((j + 1) % n, j, c) for j in range(n)]
    return piece(nom, vs, fs, uv, case, permis, atlas, neon, sym)


def feuille(nom, pts, largeurs, normale, case, permis, atlas, seg=4, ep=0.05, creux=0.0, colonnes=2, neon=False, sym=False,
            v0=0.0, v1=1.0, dessous=None):
    """Lame souple (plume, ruban, pétale) : pts = nervure centrale, largeurs = demi-largeur le long, normale = dessus.
    creux > 0 : les bords descendent (gouttière). Volume fermé, bords fins."""
    Q = courbe(pts, seg) if len(pts) > 2 else np.linspace(A(pts[0]), A(pts[1]), seg + 1)
    lar = np.maximum(courbe([[w] for w in largeurs], seg)[:, 0], 0.0)
    normales = [normale] * (seg + 1) if np.ndim(normale) == 1 else [unit(x) for x in courbe(normale, seg)]
    nc = colonnes
    vs, fs, uv, idx = [], [], [], {}

    def som(i, j, face):
        cle = (i, j, 0 if j in (0, nc) else face)
        if cle not in idx:
            d = Q[min(i + 1, seg)] - Q[max(i - 1, 0)]
            f = unit(d)
            c = unit(np.cross(normales[i], f))
            u = np.cross(f, c)
            x = -1 + 2 * j / nc
            e = ep * (1 - x * x) * min(1.0, 4 * (1 - i / seg) + 0.25)
            vs.append(Q[i] + c * x * lar[i] - u * creux * lar[i] * x * x + u * (e * face))
            uv.append((0.5 + 0.5 * x, v0 + (v1 - v0) * i / seg))
            idx[cle] = len(vs) - 1
        return idx[cle]
    for i in range(seg):
        for j in range(nc):
            fs.append((som(i, j, 1), som(i + 1, j, 1), som(i + 1, j + 1, 1), som(i, j + 1, 1)))
            fs.append((som(i, j + 1, -1), som(i + 1, j + 1, -1), som(i + 1, j, -1), som(i, j, -1)))
    return piece(nom, vs, fs, uv, case, permis, atlas, neon, sym)


def plume(nom, base, direction, dessus, lg, lr, case, permis, atlas, cambre=0.1, balaie=0.0, seg=4, ep=0.045, creux=0.18, colonnes=2,
          pointe=0.3, sym=False):
    """Plume arrondie : base, direction, normale du dessus, longueur, demi-largeur. cambre > 0 : bombée, la pointe redescend ;
    < 0 : la pointe se relève. balaie : courbure de côté (vers dessus x direction)."""
    d = unit(direction)
    n = unit(A(dessus) - d * np.dot(dessus, d))
    c = np.cross(n, d)
    b = A(base)
    pts = [b + d * lg * t + n * lg * cambre * (4 * t * (1 - t) - 0.55 * t * t) + c * lg * balaie * t * t for t in (0, 0.3, 0.62, 0.89, 1.0)]
    return feuille(nom, pts, [lr * 0.45, lr * 0.88, lr, lr * 0.76, lr * pointe], n, case, permis, atlas, seg, ep, creux, colonnes, False, sym)


def nappe(nom, G, ep, case, permis, atlas, uv=None, neon=False, sym=False):
    """Voile fermée : G (nu + 1, nv + 1, 3) = surface moyenne, ep(u, v) = demi-épaisseur (0 au bord : dessus et dessous cousus).
    uv(u, v) -> (u, v) de la case (par défaut : identité, même dessin dessus et dessous)."""
    G = np.asarray(G, float)
    nu, nv = G.shape[0] - 1, G.shape[1] - 1
    du, dv = np.gradient(G, axis=0), np.gradient(G, axis=1)
    N = np.cross(du, dv)
    N /= np.maximum(np.linalg.norm(N, axis=2, keepdims=True), 1e-9)
    vs, w, idx, fs = [], [], {}, []

    def som(i, j, face):
        bord = i in (0, nu) or j in (0, nv)
        cle = (i, j, 0 if bord else face)
        if cle not in idx:
            u, v = i / nu, j / nv
            vs.append(G[i, j] + (0 if bord else N[i, j] * ep(u, v) * face))
            w.append((u, v) if uv is None else uv(u, v))
            idx[cle] = len(vs) - 1
        return idx[cle]
    for i in range(nu):
        for j in range(nv):
            fs.append((som(i, j, 1), som(i + 1, j, 1), som(i + 1, j + 1, 1), som(i, j + 1, 1)))
            fs.append((som(i, j + 1, -1), som(i + 1, j + 1, -1), som(i + 1, j, -1), som(i, j, -1)))
    return piece(nom, vs, fs, w, case, permis, atlas, neon, sym)


def fanion(nom, avant, arriere, pointe, case, permis, atlas, ep=0.05, bombe=0.14, creuse=0.3, gonfle=0.0, ni=3, nj=4, neon=False,
           sym=False):
    """Petite voile triangulaire : pied avant -> arriere, sommet pointe ; bord d'attaque bombé, bord de fuite creusé.
    Case : U = 0 au bord d'attaque, 1 au bord de fuite ; V = 0 au pied, 1 à la pointe."""
    a, b, p = A(avant), A(arriere), A(pointe)
    pied = b - a
    n = unit(np.cross(pied, p - a))
    lg = np.linalg.norm(p - a)
    c1 = (a + p) / 2 - unit(pied) * lg * bombe + unit(p - a) * lg * 0.06
    p2 = p + pied * 0.06
    c2 = (b + p2) / 2 - unit(pied) * np.linalg.norm(p2 - b) * creuse
    G = np.zeros((ni + 1, nj + 1, 3))
    for j in range(nj + 1):
        t = j / nj
        e = a * (1 - t) ** 2 + c1 * 2 * t * (1 - t) + p * t * t
        q = b * (1 - t) ** 2 + c2 * 2 * t * (1 - t) + p2 * t * t
        for i in range(ni + 1):
            x = i / ni
            G[i, j] = e * (1 - x) + q * x + n * gonfle * math.sin(math.pi * x) * math.sin(math.pi * (0.15 + 0.85 * t))
    return nappe(nom, G, lambda u, v: ep * (1 - 0.6 * v), case, permis, atlas, None, neon, sym)


def bille(nom, c, r, axes, case, permis, atlas, seg=10, anneaux=6, neon=False, sym=False, uv=None, coupe=1.0):
    """Ellipsoïde : axes = (avant, côté, haut), r = nombre ou (avant, côté, haut) ; pôle vers l'avant. coupe < 1 : calotte."""
    c = A(c)
    r = np.full(3, float(r)) if np.ndim(r) == 0 else A(r)
    f, s, u = [unit(a) for a in axes]
    vs, fs, w = [c + f * r[0]], [], [(0.5, 0.5) if uv is None else uv(0.0, 0.0)]
    for i in range(1, anneaux + (0 if coupe >= 1 else 1)):
        a = math.pi * coupe * i / anneaux
        for j in range(seg):
            b = 2 * math.pi * j / seg
            vs.append(c + f * r[0] * math.cos(a) + (s * r[1] * math.cos(b) + u * r[2] * math.sin(b)) * math.sin(a))
            w.append((0.5 + 0.5 * math.cos(b) * min(1, a / (math.pi * coupe)), 0.5 + 0.5 * math.sin(b) * min(1, a / (math.pi * coupe)))
                     if uv is None else uv(a, b))
    nb = anneaux - (1 if coupe >= 1 else 0)
    fs += [(0, 1 + j, 1 + (j + 1) % seg) for j in range(seg)]
    for i in range(nb - 1):
        for j in range(seg):
            k = (j + 1) % seg
            fs.append((1 + i * seg + j, 1 + (i + 1) * seg + j, 1 + (i + 1) * seg + k, 1 + i * seg + k))
    if coupe >= 1:
        vs.append(c - f * r[0])
        w.append((0.5, 0.5) if uv is None else uv(math.pi, 0.0))
        n = len(vs) - 1
        fs += [(n, 1 + (nb - 1) * seg + (j + 1) % seg, 1 + (nb - 1) * seg + j) for j in range(seg)]
    if np.dot(np.cross(s, u), f) < 0:
        fs = [tuple(reversed(x)) for x in fs]
    return piece(nom, vs, fs, w, case, permis, atlas, neon, sym, ferme=coupe >= 1)


# ================================================================ yeux : globe, iris peint, paupières articulées
def oeil(sq, atlas, centre, regard, R, haut_tete, case_iris, case_blanc, case_paupiere, vers=None, ouverture=30, iris=54, inclin=8,
         bas=128, seg=16, roulis=0, case_bas=None, nb=13, masse=None):
    """Œil gauche (+X) et son miroir. regard = axe du globe et des paupières ; vers = direction de l'iris (plus vers l'avant).
    Paupières = coques sphériques pondérées aux os Paupiere / PaupiereBas (clignement du jeu :
    CFrame.Angles(0, 0, 1,8 × fermeture)). Angles en degrés depuis le haut : bord du haut `ouverture`, bord du bas `bas`.
    roulis > 0 : coin de l'œil côté museau relevé (air doux) ; < 0 : air fâché.
    inclin < 0 : la paupière du haut remonte côté museau (œil plus rond, plus doux).
    masse(P) = profondeur sous la peau : la partie enfouie de la paupière du bas, fixe, est retirée (elle ressortirait dans le palais).
    Fermeture complète : le jeu tourne la paupière du haut de 103°, y compris au coin relevé."""
    assert ouverture + 103 + min(0, inclin) * 0.4 >= bas, "l'œil ne se fermerait pas complètement"
    g = unit(regard)
    gi = g if vers is None else unit(vers)
    u = unit(haut_tete - g * np.dot(haut_tete, g))
    h = np.cross(u, g)                       # vers l'extérieur de la tête pour l'œil gauche
    if h[0] < 0:
        h = -h
    ro = math.radians(roulis)
    u, h = u * math.cos(ro) + h * math.sin(ro), h * math.cos(ro) - u * math.sin(ro)
    for cote, c in ((1, ".L"), (-1, ".R")):
        m = MX if cote < 0 else np.ones(3)
        ce, gg, uu, hh, ii = A(centre) * m, g * m, u * m, h * m, gi * m
        bille("Globe" + c, ce, R, (gg, hh, uu), case_blanc, ["Tete"], atlas, seg, 6, coupe=0.5,
              uv=lambda a, b: (0.5 + 0.5 * math.sin(a) * math.cos(b), 0.5 + 0.5 * math.sin(a) * math.sin(b)))
        # iris : même orientation des reflets pour les deux yeux (axe horizontal = X du monde)
        ax = unit(X1 - ii * np.dot(X1, ii))
        ay = np.cross(ii, ax)
        ay = ay if np.dot(ay, uu) > 0 else -ay
        ia = math.radians(iris)

        def uvi(a, b, ax=ax, ay=ay, ia=ia):
            k = min(1.0, a / ia) * 0.5
            return 0.5 + k * math.cos(b), 0.5 + k * math.sin(b)
        bille("Iris" + c, ce, R * 1.02, (ii, ax, ay), case_iris, ["Tete"], atlas, 20, 4, uv=uvi, coupe=iris / 180.0)
        for nom, r0, r1, p0, p1, nphi, bmax, bord_haut in (("Paupiere", 1.045, 1.12, -128, ouverture, 7, (89, 84), False),
                                                           ("PaupiereBas", 1.035, 1.09, bas, 162, 3, (86, 80), True)):
            coque(nom + "Peau" + c, ce, gg, uu, hh, R * r0, R * r1, p0, p1, inclin, nphi, nb, bmax,
                  (case_bas or case_paupiere) if bord_haut else case_paupiere, [nom + c], atlas, bord_haut,
                  (lambda Q: masse(Q) < 0.12) if bord_haut and masse else None)
            sq.ajouter(nom + c, ce, ce + uu * R * (0.75 if nom == "Paupiere" else -0.65), "Tete", np.cross(gg, uu))


def coque(nom, c, g, u, h, rin, rout, phi0, phi1, inclin, nphi, nb, bmax, case, permis, atlas, bord_haut, garder=None):
    """Peau de paupière : calotte sphérique autour de l'axe h, avec une tranche au bord libre et sur les côtés (la face
    intérieure, plaquée sur le globe, ne se voit jamais : elle n'existe pas). phi mesuré du haut (u) vers le regard (g)."""
    phi0, phi1, inclin, b0, b1 = [math.radians(x) for x in (phi0, phi1, inclin, -bmax[0], bmax[1])]     # côté museau, côté tempe
    vs, uv, fs = [], [], []

    def som(i, j, R_, bourrelet=0.0):
        b = b0 + (b1 - b0) * j / nb
        q = i / nphi
        dedans = -math.sin(b)                # > 0 côté museau
        a0 = phi0 + (inclin * dedans * 0.6 if bord_haut else 0)
        a1 = phi1 + (0 if bord_haut else inclin * dedans)
        ph = a0 + (a1 - a0) * q
        rr = R_ * (1 + bourrelet)
        vs.append(c + (h * math.sin(b) + (u * math.cos(ph) + g * math.sin(ph)) * math.cos(b)) * rr)
        uv.append((j / nb, (1 - q) if bord_haut else q))
        return len(vs) - 1
    libre = 0 if bord_haut else nphi
    E = [[som(i, j, rout, 0.035 if i == libre else 0.0) for j in range(nb + 1)] for i in range(nphi + 1)]
    T = [som(libre, j, rin) for j in range(nb + 1)]
    for i in range(nphi):
        for j in range(nb):
            fs.append((E[i][j], E[i + 1][j], E[i + 1][j + 1], E[i][j + 1]))
    P = np.array(vs)
    f = fs[0]
    n = np.cross(P[f[1]] - P[f[0]], P[f[2]] - P[f[0]])
    if np.dot(n, P[f[0]] - c) < 0:
        fs = [tuple(reversed(x)) for x in fs]
    # tranche du bord libre, tournée vers l'ouverture de l'œil
    for j in range(nb):
        q = (E[libre][j], E[libre][j + 1], T[j + 1], T[j])
        n = np.cross(P[q[1]] - P[q[0]], P[q[2]] - P[q[0]])
        ph = phi0 if bord_haut else phi1
        vers = (g * math.cos(ph) - u * math.sin(ph)) * (-1 if bord_haut else 1)
        fs.append(q if np.dot(n, vers) > 0 else tuple(reversed(q)))
    if garder is not None:
        g_ = garder(P)
        fs = [x for x in fs if any(g_[k] for k in x)]
        utiles = sorted({k for x in fs for k in x})
        num = {k: i for i, k in enumerate(utiles)}
        vs, uv, fs = [vs[k] for k in utiles], [uv[k] for k in utiles], [tuple(num[k] for k in x) for x in fs]
    return piece(nom, vs, fs, uv, case, permis, atlas, ferme=False)


def peindre_iris(clair, milieu, sombre, pupille="120A0E", largeur=0.42, hauteur=0.5, blanc="FFFFFF"):
    """Case d'iris : anneau sombre, dégradé (sombre en haut, clair en bas), rayons doux, pupille, trois reflets."""
    def f(U, W):
        x, y = U * 2 - 1, W * 2 - 1
        r = np.sqrt(x * x + y * y)
        a = np.arctan2(y, x)
        t = np.clip(0.5 - 0.62 * y + 0.12 * np.sin(a * 22 + 1.7 * np.sin(a * 5)) * lisse(r, 0.35, 0.6), 0, 1)
        c = degrade(t, [(0.0, sombre), (0.45, milieu), (1.0, clair)])
        c = mel(c, hexc(clair), 0.35 * np.exp(-((r - 0.62) / 0.12) ** 2) * lisse(-y, -0.1, 0.6))
        c = mel(c, hexc(sombre) * 0.45, lisse(r, 0.8, 0.97))
        p = np.sqrt((x / largeur) ** 2 + (y / hauteur) ** 2)
        c = mel(c, hexc(sombre) * 0.6, (1 - lisse(p, 1.0, 1.25)) * 0.6)
        c = mel(c, hexc(pupille), 1 - lisse(p, 0.93, 1.04))
        for cx, cy, rr, k in ((-0.32, 0.4, 0.25, 1.0), (0.34, -0.38, 0.12, 0.9), (0.12, 0.62, 0.07, 0.75)):
            q = np.sqrt(((x - cx)) ** 2 + ((y - cy) * 1.05) ** 2)
            c = mel(c, hexc(blanc), (1 - lisse(q, rr * 0.86, rr * 1.06)) * k)
        return c, np.full(U.shape, 0.12), None
    return f


def peindre_blanc(haut="B9C9DA", milieu="FBFDFF"):
    """Blanc de l'œil : ombre de la paupière en haut, et tout autour."""
    def f(U, W):
        r = np.sqrt((U * 2 - 1) ** 2 + (W * 2 - 1) ** 2)
        t = np.maximum(lisse(W, 0.6, 1.0), 0.75 * lisse(r, 0.7, 1.0))
        return mel(np.zeros(U.shape + (3,)) + hexc(milieu), hexc(haut), t), np.full(U.shape, 0.14), None
    return f


# ================================================================ peinture par pixel du corps
class Pixels:
    """Tout ce qu'il faut pour peindre : position P, normale N de la forme fine, ombre, courbure, sur les pixels du corps."""


def rasteriser(me, faces, taille):
    """Position, normale et tangente du maillage léger pour chaque pixel des faces choisies."""
    me.calc_tangents(uvmap="UVMap")
    nl = len(me.loops)
    uv = np.zeros(nl * 2, np.float32)
    me.uv_layers["UVMap"].data.foreach_get("uv", uv)
    vi = np.zeros(nl, np.int32)
    me.loops.foreach_get("vertex_index", vi)
    nr, tg, bs = np.zeros(nl * 3, np.float32), np.zeros(nl * 3, np.float32), np.zeros(nl, np.float32)
    me.loops.foreach_get("normal", nr)
    me.loops.foreach_get("tangent", tg)
    me.loops.foreach_get("bitangent_sign", bs)
    co = np.zeros(len(me.vertices) * 3, np.float32)
    me.vertices.foreach_get("co", co)
    uv, nr, tg, co = uv.reshape(-1, 2) * taille - 0.5, nr.reshape(-1, 3), tg.reshape(-1, 3), co.reshape(-1, 3)
    BUF = np.zeros((taille, taille, 10), np.float32)
    ID = np.full((taille, taille), -1, np.int32)
    for fi in faces:
        p = me.polygons[fi]
        a = p.loop_start
        T3 = uv[a:a + 3].astype(np.float64)
        x0, y0 = np.maximum(np.floor(T3.min(0)).astype(int), 0)
        x1, y1 = np.minimum(np.ceil(T3.max(0)).astype(int), taille - 1)
        if x1 < x0 or y1 < y0:
            continue
        (ax, ay), (bx, by), (cx, cy) = T3
        den = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
        if abs(den) < 1e-9:
            continue
        xs, ys = np.meshgrid(np.arange(x0, x1 + 1), np.arange(y0, y1 + 1))
        w0 = ((by - cy) * (xs - cx) + (cx - bx) * (ys - cy)) / den
        w1 = ((cy - ay) * (xs - cx) + (ax - cx) * (ys - cy)) / den
        w2 = 1 - w0 - w1
        tol = 0.75 / max(math.sqrt(abs(den)), 1.0)
        m = (w0 >= -tol) & (w1 >= -tol) & (w2 >= -tol)
        if not m.any():
            continue
        W = np.stack([w0[m], w1[m], w2[m]], 1)
        W = np.clip(W, 0, None)
        W /= W.sum(1, keepdims=True)
        yy, xx = ys[m], xs[m]
        libre = (ID[yy, xx] < 0) | ((w0[m] >= 0) & (w1[m] >= 0) & (w2[m] >= 0))
        yy, xx, W = yy[libre], xx[libre], W[libre]
        BUF[yy, xx, 0:3] = W @ co[vi[a:a + 3]]
        BUF[yy, xx, 3:6] = W @ nr[a:a + 3]
        BUF[yy, xx, 6:9] = W @ tg[a:a + 3]
        BUF[yy, xx, 9] = bs[a]
        ID[yy, xx] = fi
    me.free_tangents()
    return BUF, ID


def reduire(img, msk, ss):
    """Moyenne des ss × ss mesures de chaque pixel (celles qui tombent sur une face) : bords d'écailles sans dents de scie."""
    h, l = msk.shape[0] // ss, msk.shape[1] // ss
    m = msk.reshape(h, ss, l, ss)
    n = np.maximum(m.sum((1, 3)), 1)
    if img.ndim == 3:
        return (img.reshape(h, ss, l, ss, -1) * m[..., None]).sum((1, 3)) / n[..., None]
    return (img.reshape(h, ss, l, ss) * m).sum((1, 3)) / n


def dilater(img, msk, n):
    img, msk = img.copy(), msk.copy()
    for _ in range(n):
        acc, cnt = np.zeros_like(img), np.zeros(msk.shape, np.float32)
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, -1), (1, -1), (-1, 1)):
            sm = np.roll(np.roll(msk, dy, 0), dx, 1)
            si = np.roll(np.roll(img, dy, 0), dx, 1)
            acc[sm] += si[sm]
            cnt[sm] += 1
        neuf = (~msk) & (cnt > 0)
        img[neuf] = acc[neuf] / (cnt[neuf][:, None] if img.ndim == 3 else cnt[neuf])
        msk |= neuf
    return img


def relief_case(H, force):
    """Carte normale d'une case plate à partir d'une hauteur (0..1)."""
    gy, gx = np.gradient(H)
    n = np.stack([-gx * force, -gy * force, np.ones_like(H)], -1)
    return n / np.linalg.norm(n, axis=-1, keepdims=True) * 0.5 + 0.5


# ================================================================ pondération des os
def dist_segment(P, a, b):
    ab = b - a
    t = np.clip(((P - a) @ ab) / max(ab @ ab, 1e-9), 0, 1)
    return np.linalg.norm(a + t[:, None] * ab - P, axis=1)


def ponderer(o, arm, sq, permis, adoucir=0, puissance=4):
    """1 / distance^puissance sur les os permis (liste, ou fonction P -> matrice de coût), 4 os au plus, puis lissage."""
    me = o.data
    n = len(me.vertices)
    P = np.zeros(n * 3, np.float32)
    me.vertices.foreach_get("co", P)
    P = P.reshape(-1, 3).astype(np.float64)
    noms = list(permis["os"]) if isinstance(permis, dict) else list(permis)
    if len(noms) == 1:
        W = np.ones((n, 1))
    elif isinstance(permis, dict) and "fixe" in permis:      # pièce rigide portée par deux os (plume entre deux doigts)
        W = np.tile(np.array(permis["fixe"], float) / sum(permis["fixe"]), (n, 1))
    else:
        D = np.stack([dist_segment(P, sq.P[b][0], sq.P[b][1]) for b in noms], 1)
        if isinstance(permis, dict) and "cout" in permis:
            D = permis["cout"](P, noms, D, sq)
        W = 1.0 / np.maximum(D, 0.03) ** (permis.get("puissance", puissance) if isinstance(permis, dict) else puissance)
        W /= W.sum(1, keepdims=True)
        if adoucir:
            E = np.zeros(len(me.edges) * 2, np.int32)
            me.edges.foreach_get("vertices", E)
            E = E.reshape(-1, 2)
            deg = np.bincount(E.ravel(), minlength=n)[:, None]
            for _ in range(adoucir):
                S = np.zeros_like(W)
                np.add.at(S, E[:, 0], W[E[:, 1]])
                np.add.at(S, E[:, 1], W[E[:, 0]])
                W = 0.5 * W + 0.5 * S / np.maximum(deg, 1)
        if W.shape[1] > 4:
            seuil = np.sort(W, 1)[:, -4][:, None]
            W = np.where(W >= seuil, W, 0)
        W = np.where(W < 0.015, 0, W)
        W /= W.sum(1, keepdims=True)
    for b in list(sq.P):
        o.vertex_groups.new(name=b)
    for k, b in enumerate(noms):
        g = o.vertex_groups[b]
        for i in np.nonzero(W[:, k] > 0)[0]:
            g.add([int(i)], float(W[i, k]), "REPLACE")
    mod = o.modifiers.new("Armature", "ARMATURE")
    mod.object = arm
    o.parent = arm


def envergure(joints):
    """Poids d'une voile ou d'une aile rigide dans le sens de la corde : seul compte |x|. joints = [(os, x0, x1), ...]."""
    def cout(P, noms, D, sq):
        x = np.abs(P[:, 0])
        return np.stack([np.maximum(np.maximum(a - x, x - b), 0) + 0.3 for _, a, b in joints], 1)
    return {"os": [j[0] for j in joints], "cout": cout, "puissance": 3}


def souple(os1, os2, x0, x1, part):
    """Pièce presque rigide portée par os1 (aile d'insecte) : os2 prend peu à peu `part` du poids, de |x| = x0 à x1."""
    def cout(P, noms, D, sq):
        w = part * lisse(np.abs(P[:, 0]), x0, x1)
        return np.stack([np.ones(len(P)), (1 - w) / np.maximum(w, 1e-4)], 1)
    return {"os": [os1, os2], "cout": cout, "puissance": 1}


# ================================================================ assemblage
def image(nom, arr, chemin, couleur):
    im = bpy.data.images.new(nom, arr.shape[1], arr.shape[0], alpha=False)
    if not couleur:
        im.colorspace_settings.name = "Non-Color"
    a = arr if arr.ndim == 3 else np.repeat(arr[..., None], 3, -1)
    px = np.concatenate([np.clip(a, 0, 1), np.ones(a.shape[:2] + (1,))], -1).astype(np.float32)
    im.pixels.foreach_set(px.ravel())
    im.filepath_raw = chemin
    im.file_format = "PNG"
    im.save()
    return im


def choisir(o, sel):
    """Sélectionne exactement ces faces (mode « faces » : sinon Blender repart des sommets et prend tout)."""
    me = o.data
    bpy.context.scene.tool_settings.mesh_select_mode = (False, False, True)
    me.vertices.foreach_set("select", np.zeros(len(me.vertices), bool))
    me.edges.foreach_set("select", np.zeros(len(me.edges), bool))
    me.polygons.foreach_set("select", sel)
    me.update()


def deplier(o, zone, cote, finesse=None, classe=None):
    """Dépliage des faces sculptées (zone > 0) dans le carré [0, cote]² : morceaux choisis par orientation lissée, miettes
    rattachées à leur plus proche voisin, coutures aux limites, puis rangement serré. finesse(P) -> agrandissement (visage),
    classe(P) -> numéro de matière : l'intérieur de la bouche et les orbites forment des morceaux à part (donc réductibles)."""
    me = o.data
    sel = zone > 0
    n = len(me.polygons)
    co = np.zeros(len(me.vertices) * 3, np.float32)
    me.vertices.foreach_get("co", co)
    co = co.reshape(-1, 3).astype(np.float64)
    vi = np.zeros(len(me.loops), np.int32)
    me.loops.foreach_get("vertex_index", vi)
    F = vi.reshape(-1, 3)
    nr = np.cross(co[F[:, 1]] - co[F[:, 0]], co[F[:, 2]] - co[F[:, 0]])
    aire = np.linalg.norm(nr, axis=1) / 2
    centre = co[F].mean(1)
    # voisinage par arête
    ar = np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), 1)
    fa = np.tile(np.arange(n), 3)
    cle = ar[:, 0].astype(np.int64) * len(co) + ar[:, 1]
    ordre = np.argsort(cle, kind="stable")
    cle, fa = cle[ordre], fa[ordre]
    pareil = np.nonzero(cle[1:] == cle[:-1])[0]
    A1, A2 = fa[pareil], fa[pareil + 1]
    garde_ = sel[A1] & sel[A2] & (zone[A1] == zone[A2])
    A1, A2, CLE = A1[garde_], A2[garde_], cle[pareil][garde_]
    lon = np.linalg.norm(co[CLE // len(co)] - co[CLE % len(co)], axis=1)
    m = nr.copy()                                # orientation lissée (pondérée par l'aire)
    for _ in range(7):
        q = m.copy()
        np.add.at(q, A1, m[A2])
        np.add.at(q, A2, m[A1])
        m = q / np.maximum(np.linalg.norm(q, axis=1, keepdims=True), 1e-9) * aire[:, None]
    dirs = np.array([(1, 0, 0), (-1, 0, 0), (0, 0, 1), (0, 0, -1), (0, 1, 0), (0, -1, 0)], float)
    lab = np.argmax((m @ dirs.T) * A(1, 1, 1, 1, 0.8, 0.8), 1)
    if classe is not None:
        lab = lab + 6 * np.asarray(classe(centre)).astype(int)
    # morceaux = faces voisines de même étiquette
    comp = np.arange(n)
    meme = lab[A1] == lab[A2]
    a1, a2 = A1[meme], A2[meme]
    while True:
        v = comp.copy()
        np.minimum.at(v, a1, comp[a2])
        np.minimum.at(v, a2, comp[a1])
        v = v[v]
        if (v == comp).all():
            break
        comp = v
    surf = np.bincount(comp, weights=aire * sel, minlength=n)
    seuil, isoles = surf.sum() * 0.004, set()
    genre = lab // 6                             # une miette de joue ne rejoint jamais l'orbite ni la bouche (peintes gros)
    while True:                                  # chaque miette rejoint le voisin avec qui elle partage le plus long bord
        petits = [c for c in np.nonzero((surf > 0) & (surf < seuil))[0] if c not in isoles]
        if not petits:
            break
        c = min(petits, key=lambda x: surf[x])
        c1, c2 = comp[A1], comp[A2]
        fr = (c1 == c) != (c2 == c)
        if not fr.any():
            isoles.add(c)
            continue
        autre = np.where(c1[fr] == c, c2[fr], c1[fr])
        bon = genre[autre] == genre[c]
        if not bon.any() and genre[c] == 0:
            isoles.add(c)
            continue
        k = int(np.argmax(np.bincount(autre, weights=lon[fr] * np.where(bon, 1.0, 1e-3), minlength=n)))
        comp[comp == c] = k
        surf[k] += surf[c]
        surf[c] = 0
    coutures = set(CLE[comp[A1] != comp[A2]].tolist())
    for e in me.edges:
        a, b = sorted(e.vertices)
        e.use_seam = (a * len(co) + b) in coutures
    garde = np.zeros(len(me.loops) * 2, np.float32)
    me.uv_layers["UVMap"].data.foreach_get("uv", garde)
    bpy.context.view_layer.objects.active = o
    for x in bpy.context.view_layer.objects:
        x.select_set(x == o)
    bpy.context.scene.tool_settings.use_uv_select_sync = True
    choisir(o, sel)
    bpy.ops.object.mode_set(mode="EDIT")
    dire("  découpe faite")
    bpy.ops.uv.unwrap(method="ANGLE_BASED", fill_holes=True, margin=0.0)
    bpy.ops.object.mode_set(mode="OBJECT")
    me = o.data                                  # morceau que Blender n'a pas su mettre à plat : projection de face
    uv = np.zeros(len(me.loops) * 2, np.float32)
    me.uv_layers["UVMap"].data.foreach_get("uv", uv)
    uv = uv.reshape(-1, 2)
    T3 = uv.reshape(-1, 3, 2).astype(np.float64)
    plat = np.abs(np.cross(T3[:, 1] - T3[:, 0], T3[:, 2] - T3[:, 0])) / 2
    repris = 0
    for c in np.unique(comp[sel]):
        fc = comp == c
        if plat[fc].sum() > 1e-9 and (plat[fc] > 1e-12).mean() > 0.9:
            continue
        g = unit(nr[fc].sum(0))
        e1 = unit(np.cross(g, UP if abs(g[2]) < 0.9 else X1))
        e2 = np.cross(g, e1)
        q = co[F[fc]].reshape(-1, 3)
        uv[np.repeat(fc, 3)] = np.stack([q @ e1, q @ e2], 1) * 0.01
        repris += 1
    me.uv_layers["UVMap"].data.foreach_set("uv", uv.ravel())
    choisir(o, sel)
    bpy.ops.object.mode_set(mode="EDIT")
    dire("  mise à plat,", repris, "morceau(x) repris par projection")
    bpy.ops.uv.average_islands_scale()
    if finesse is not None:                      # le visage reçoit plus de pixels
        bpy.ops.object.mode_set(mode="OBJECT")
        me = o.data
        uv = np.zeros(len(me.loops) * 2, np.float32)
        me.uv_layers["UVMap"].data.foreach_get("uv", uv)
        uv = uv.reshape(-1, 2)
        k = finesse(centre)
        for c in np.unique(comp[sel]):
            fc = comp == c
            uv[np.repeat(fc, 3)] *= float((k[fc] * aire[fc]).sum() / aire[fc].sum())
        me.uv_layers["UVMap"].data.foreach_set("uv", uv.ravel())
        choisir(o, sel)
        bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.uv.pack_islands(udim_source="CLOSEST_UDIM", rotate=True, rotate_method="ANY", scale=True, margin_method="SCALED",
                            margin=0.006, shape_method="CONCAVE")
    bpy.ops.object.mode_set(mode="OBJECT")
    me = o.data
    uv = np.zeros(len(me.loops) * 2, np.float32)
    me.uv_layers["UVMap"].data.foreach_get("uv", uv)
    uv, garde = uv.reshape(-1, 2), garde.reshape(-1, 2)
    zl = np.repeat(sel, 3)
    lo, hi = uv[zl].min(0), uv[zl].max(0)
    ech = (cote - 8) / TEX / max((hi - lo).max(), 1e-6)
    uv = np.where(zl[:, None], (uv - lo) * ech + 4 / TEX, garde)
    me.uv_layers["UVMap"].data.foreach_set("uv", uv.astype(np.float32).ravel())
    me.update()
    dire("dépliage :", len(np.unique(comp[sel])), "morceaux")


def assembler(nom, sq, corps, atlas, peindre, neon_hex, sortie, relief=1.0, finesse_uv=None, classe_uv=None, angle_vif=50):
    """corps : liste de (objet léger, Champ, permis, adoucir). peindre(px, objet) -> (couleur, rugosité, relief 3D ou None).
    Rend (armature, maillage, néon, statistiques)."""
    os.makedirs(os.path.join(sortie, "textures"), exist_ok=True)
    arm = sq.armature("Os_" + nom)
    objs = []
    for k, (o, champ, permis, doux) in enumerate(corps):
        o.data.uv_layers.new(name="UVMap")
        a = o.data.attributes.new("zone", "INT", "FACE")
        a.data.foreach_set("value", np.full(len(o.data.polygons), k + 1, np.int32))
        o.data.polygons.foreach_set("use_smooth", np.ones(len(o.data.polygons), bool))
        ponderer(o, arm, sq, permis, doux)
        objs.append(o)
    neons = []
    for o, permis, neon in PIECES:
        a = o.data.attributes.new("zone", "INT", "FACE")
        ponderer(o, arm, sq, permis)
        (neons if neon else objs).append(o)
    mail = L.join(objs, nom)
    lum = L.join(neons, nom + "_Neon") if neons else None
    for o in (mail, lum):
        if o is None:
            continue
        bm = bmesh.new()
        bm.from_mesh(o.data)
        bmesh.ops.triangulate(bm, faces=bm.faces)
        bmesh.ops.dissolve_degenerate(bm, dist=1e-5, edges=bm.edges)
        bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 3])
        bm.to_mesh(o.data)
        bm.free()
        o.data.set_sharp_from_angle(angle=math.radians(angle_vif))
    me = mail.data
    # aucune arête vive sur le corps sculpté : le relief fin s'en charge
    zone = np.zeros(len(me.polygons), np.int32)
    me.attributes["zone"].data.foreach_get("value", zone)
    vifs = me.attributes.get("sharp_edge")
    if vifs:
        du_corps = np.zeros(len(me.vertices), bool)
        pv = np.zeros(len(me.loops), np.int32)
        me.loops.foreach_get("vertex_index", pv)
        du_corps[pv.reshape(-1, 3)[zone > 0].ravel()] = True
        E = np.zeros(len(me.edges) * 2, np.int32)
        me.edges.foreach_get("vertices", E)
        s = np.zeros(len(me.edges), bool)
        vifs.data.foreach_get("value", s)
        s &= ~du_corps[E.reshape(-1, 2)[:, 0]]
        vifs.data.foreach_set("value", s)
    me.update()
    dire("pièces assemblées :", L.tri_count(mail), "triangles +", L.tri_count(lum) if lum else 0, "néon")
    deplier(mail, zone, atlas.cote, finesse_uv, classe_uv)
    me = mail.data
    # peinture du corps, mesurée SS × SS fois par pixel
    G = TEX * SS
    COL = np.zeros((G, G, 3), np.float32) + 0.5
    RUG = np.full((G, G), 0.6, np.float32)
    NOR = np.zeros((G, G, 3), np.float32) + A(0.0, 0.0, 1.0)
    BUF, ID = rasteriser(me, np.nonzero(zone > 0)[0], G)
    MSK = ID >= 0
    uv_ = np.zeros(len(me.loops) * 2, np.float32)
    me.uv_layers["UVMap"].data.foreach_get("uv", uv_)
    T3 = uv_.reshape(-1, 3, 2)[zone > 0].astype(np.float64)
    au = np.abs(np.cross(T3[:, 1] - T3[:, 0], T3[:, 2] - T3[:, 0])) / 2 * TEX * TEX
    mail["uv_recouvrement"] = round(float(1 - MSK.sum() / SS ** 2 / au.sum()), 3)
    mail["uv_faces_sans_pixel"] = int((au < 0.25).sum())
    dire("pixels du corps :", int(MSK.sum() / SS ** 2), f"= {100 * MSK.sum() / SS ** 2 / atlas.cote ** 2:.0f} % du carré, recouvrement", mail["uv_recouvrement"],
         ", faces de moins d'un quart de pixel :", mail["uv_faces_sans_pixel"])

    def tranche(k, champ, idx):
        B = BUF[idx].astype(np.float64)
        px = Pixels()
        px.zone, px.champ = k, champ
        Nl = B[:, 3:6] / np.maximum(np.linalg.norm(B[:, 3:6], axis=1, keepdims=True), 1e-6)
        P = B[:, 0:3].copy()
        for _ in range(3):
            P -= champ.normale(P) * np.clip(champ.lire(P), -0.15, 0.15)[:, None]
        px.P = P
        px.N = champ.normale(P, champ.pas * 0.9)
        px.ao = champ.ombre(P + px.N * champ.pas * 0.6, px.N)
        px.c1 = champ.courbure(P, 0.09)
        px.c2 = champ.courbure(P, 0.22)
        c, r, haut = peindre(px)
        N = px.N
        if haut is not None:            # relief : gradient de surface de la hauteur (fonction de P), ajouté à la normale
            e = 0.012
            t = np.where(np.abs(N[:, 2:3]) < 0.9, UP[None], X1[None])
            a = np.cross(N, t)
            a /= np.linalg.norm(a, axis=1, keepdims=True)
            b = np.cross(N, a)
            da = (haut(P + a * e) - haut(P - a * e)) / (2 * e)
            db = (haut(P + b * e) - haut(P - b * e)) / (2 * e)
            N = N - (a * da[:, None] + b * db[:, None]) * relief
            N /= np.linalg.norm(N, axis=1, keepdims=True)
        T_ = B[:, 6:9] - Nl * (B[:, 6:9] * Nl).sum(1, keepdims=True)
        T_ /= np.maximum(np.linalg.norm(T_, axis=1, keepdims=True), 1e-6)
        Bt = np.cross(Nl, T_) * B[:, 9:10]
        nt = np.stack([(N * T_).sum(1), (N * Bt).sum(1), np.maximum((N * Nl).sum(1), 0.15)], 1)
        nt /= np.linalg.norm(nt, axis=1, keepdims=True)
        COL[idx], RUG[idx], NOR[idx] = np.clip(c, 0, 1), np.clip(r, 0.04, 1), nt

    travaux = []
    for k, (_, champ, _, _) in enumerate(corps):
        y_, x_ = np.nonzero(MSK & (zone[np.maximum(ID, 0)] == k + 1))
        travaux += [(k, champ, (y_[i:i + 90000], x_[i:i + 90000])) for i in range(0, len(y_), 90000)]
    with ThreadPoolExecutor(3) as equipe:
        for t in [equipe.submit(tranche, *t) for t in travaux]:
            t.result()
    if SS > 1:
        COL, RUG, NOR = (reduire(i, MSK, SS) for i in (COL, RUG, NOR))
        MSK = MSK.reshape(TEX, SS, TEX, SS).any((1, 3))
    COL[~MSK], RUG[~MSK] = COL[MSK].mean(0), RUG[MSK].mean()  # fond de la couleur moyenne : pas de couture sombre vue de loin
    NOR = NOR / np.maximum(np.linalg.norm(NOR, axis=2, keepdims=True), 1e-6)
    NOR = np.where(MSK[..., None], NOR, A(0.0, 0.0, 1.0)) * 0.5 + 0.5
    dire("corps peint")
    COL, RUG, NOR = dilater(COL, MSK, 7), dilater(RUG, MSK, 7), dilater(NOR, MSK, 7)
    for nc, (x, y, l, h, peintre, rel) in atlas.cases.items():
        U, W = np.meshgrid((np.arange(l) + 0.5 - 1.5) / (l - 3), (np.arange(h) + 0.5 - 1.5) / (h - 3))
        c, r, haut = peintre(np.clip(U, 0, 1), np.clip(W, 0, 1))
        COL[y:y + h, x:x + l] = np.clip(c, 0, 1)
        RUG[y:y + h, x:x + l] = r
        NOR[y:y + h, x:x + l] = relief_case(haut, rel) if (haut is not None and rel) else A(0.5, 0.5, 1.0)
    base = os.path.join(sortie, "textures", nom)
    ic = image(nom + "_Color", COL, base + "_Color.png", True)
    ir = image(nom + "_Roughness", RUG, base + "_Roughness.png", False)
    io = image(nom + "_Normal", NOR, base + "_Normal.png", False)
    m = bpy.data.materials.new(nom)
    m.use_nodes = True
    nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    for im, e in ((ic, "Base Color"), (ir, "Roughness")):
        t = nt.nodes.new("ShaderNodeTexImage")
        t.image = im
        nt.links.new(t.outputs[0], b.inputs[e])
    t = nt.nodes.new("ShaderNodeTexImage")
    t.image = io
    nm = nt.nodes.new("ShaderNodeNormalMap")
    nm.uv_map = "UVMap"
    nt.links.new(t.outputs[0], nm.inputs["Color"])
    nt.links.new(nm.outputs[0], b.inputs["Normal"])
    b.inputs["Specular IOR Level"].default_value = 0.35
    m.use_backface_culling = True            # Roblox n'affiche que l'endroit des faces : un trou se verrait ici aussi
    me.materials.clear()
    me.materials.append(m)
    if lum:
        mn = bpy.data.materials.new("Neon")
        mn.use_nodes = True
        nb = next(n for n in mn.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        cn = srgb_lin(hexc(neon_hex))
        nb.inputs["Base Color"].default_value = (*cn, 1)
        nb.inputs["Emission Color"].default_value = (*cn, 1)
        nb.inputs["Emission Strength"].default_value = 1.6
        lum.data.materials.clear()
        lum.data.materials.append(mn)
    for o in (mail, lum):
        if o is not None:
            a = o.data.attributes.get("zone")
            if a:
                o.data.attributes.remove(a)
    dire("texture peinte")
    return arm, mail, lum


# ================================================================ contrôles et sorties
def jumelles(me):
    """Faces qui partagent leurs trois sommets avec une autre : l'envers, à la pointe des pièces minces."""
    v = np.zeros(len(me.polygons) * 3, np.int32)
    me.polygons.foreach_get("vertices", v)
    _, premiere = np.unique(np.sort(v.reshape(-1, 3), axis=1), axis=0, return_index=True)
    return np.setdiff1d(np.arange(len(me.polygons)), premiere)


def separer_jumelles(o):
    """Un importateur FBX jette une des deux faces jumelles (la pointe disparaît d'un côté) : l'envers reçoit ses propres sommets."""
    ids = jumelles(o.data)
    if len(ids):
        bm = bmesh.new()
        bm.from_mesh(o.data)
        bm.faces.ensure_lookup_table()
        bmesh.ops.split(bm, geom=[bm.faces[i] for i in ids])
        bm.to_mesh(o.data)
        bm.free()
    return len(ids)


def controler(nom, sq, arm, mail, lum, atlas):
    """Vérifications techniques : chaque ligne doit être vraie pour que le modèle soit proposable."""
    r = {"modele": nom, "famille": sq.famille}
    tri = {o.name: L.tri_count(o) for o in (mail, lum) if o is not None}
    r["triangles"] = tri
    r["triangles_total"] = sum(tri.values())
    r["sommets"] = {o.name: len(o.data.vertices) for o in (mail, lum) if o is not None}
    pire, manquants = 0.0, []
    for n, (p, h, t) in sq.ref.items():
        b = arm.data.bones.get(n)
        if b is None or (b.parent.name if b.parent else None) != p:
            manquants.append(n)
            continue
        d = unit(A(b.tail_local) - A(b.head_local))
        pire = max(pire, math.degrees(math.acos(min(1.0, float(np.dot(d, unit(t - h)))))))
    r["os"] = len(arm.data.bones)
    r["os_famille"] = len(sq.ref)
    r["os_ajoutes"] = [a[0] for a in sq.ajouts]
    r["os_manquants_ou_mal_rattaches"] = manquants
    r["ecart_direction_os_deg"] = round(pire, 4)
    sans, trop = 0, 0
    for o in (mail, lum):
        if o is None:
            continue
        for v in o.data.vertices:
            k = [g.weight for g in v.groups if g.weight > 1e-4]
            sans += not k
            trop += len(k) > 4
    r["sommets_sans_os"], r["sommets_plus_de_4_os"] = sans, trop
    me = mail.data
    uv = np.zeros(len(me.loops) * 2, np.float32)
    me.uv_layers["UVMap"].data.foreach_get("uv", uv)
    r["uv_hors_atlas"] = int(((uv < 0) | (uv > 1)).sum())
    ar = np.zeros(len(me.polygons), np.float32)
    me.polygons.foreach_get("area", ar)
    r["triangles_nuls"] = int((ar < 1e-7).sum())
    r["faces_jumelles"] = sum(len(jumelles(o.data)) for o in (mail, lum) if o is not None)
    r["uv_recouvrement"], r["uv_faces_sans_pixel"] = mail.get("uv_recouvrement"), mail.get("uv_faces_sans_pixel")
    co = np.array([v.co for o in (mail, lum) if o is not None for v in o.data.vertices])
    r["boite"] = {"min": [round(float(x), 3) for x in co.min(0)], "max": [round(float(x), 3) for x in co.max(0)]}
    r["dimensions"] = [round(float(x), 3) for x in co.max(0) - co.min(0)]
    r["texture"] = TEX
    return r


def pistes_famille(famille):
    ch = os.path.join(PROJET, "blender", "dragons_v3", "phase3_familles", famille + "_phase3.blend")
    with bpy.data.libraries.load(ch, link=False) as (src, dst):
        dst.actions = list(src.actions)
    for a in dst.actions:
        a.use_fake_user = True
    dire("pistes de la famille :", len(dst.actions), "; courbes de mâchoire remises à l'endroit :", redresser_machoire(dst.actions))
    return sorted(a.name for a in dst.actions)


def redresser_machoire(actions):
    """Défaut F516 du jeu : dans les pistes de toutes les familles, la mâchoire tourne à l'envers (elle monte dans le crâne au
    lieu de s'ouvrir). Rotation inverse pour chaque clé ; les autres os ne changent pas."""
    n = 0
    for a in actions:
        for fc in a.fcurves:
            if fc.data_path.startswith('pose.bones["Machoire') and (fc.data_path.endswith("rotation_euler") or (
                    fc.data_path.endswith("rotation_quaternion") and fc.array_index > 0)):
                for k in fc.keyframe_points:
                    g, d = k.handle_left.y, k.handle_right.y
                    k.co.y, k.handle_left.y, k.handle_right.y = -k.co.y, -g, -d
                fc.update()
                n += 1
    return n


def sans_chemins():
    """Dépôt public : aucun chemin de ce PC dans le .blend (images rangées dans le fichier, explorateurs de l'interface).
    Chaque texte est d'abord recouvert : Blender garde sinon la fin de l'ancien derrière le nouveau, plus court."""
    def poser(objet, champ, valeur):
        setattr(objet, champ, valeur[:0] + (b"-" if isinstance(valeur, bytes) else "-") * 400)
        setattr(objet, champ, valeur)
    for im in bpy.data.images:
        if im.filepath_raw:
            chemin = "//textures/" + os.path.basename(im.filepath_raw)
            if not im.packed_file:
                im.pack()
            poser(im, "filepath_raw", chemin)
            for p in im.packed_files:
                poser(p, "filepath", chemin)
    for e in bpy.data.screens:
        for z in e.areas:
            for sp in z.spaces:
                if sp.type == "FILE_BROWSER" and sp.params:
                    poser(sp.params, "directory", b"//")


def sortir(nom, arm, mail, lum, sortie):
    """Écrit le .fbx (sauf FBX=0) et le .blend."""
    if os.environ.get("FBX", "1") == "1":
        # sans les nœuds de matière : un FBX garde sinon le chemin complet des images sur ce PC (dépôt public)
        mats = [m for m in bpy.data.materials if m.use_nodes]
        for m in mats:
            m.use_nodes = False
        L.export_fbx(os.path.join(sortie, nom + ".fbx"), [o for o in (arm, mail, lum) if o is not None], actions=False)
        for m in mats:
            m.use_nodes = True
        ouvert = bpy.data.filepath.encode()
        if ouvert:                       # l'export note le .blend ouvert (ApplicationNativeFile) : texte recouvert, même longueur
            fbx = os.path.join(sortie, nom + ".fbx")
            octets = open(fbx, "rb").read()
            open(fbx, "wb").write(octets.replace(ouvert, b"-" * len(ouvert)))
    sans_chemins()
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(sortie, nom + ".blend"), compress=True, relative_remap=False)


def enregistrer(nom, sq, arm, mail, lum, atlas, sortie, extra=None):
    for o in (mail, lum):
        if o is not None:
            separer_jumelles(o)
    st = controler(nom, sq, arm, mail, lum, atlas)
    st["pistes"] = pistes_famille(sq.famille)
    st.update(extra or {})
    json.dump(st, open(os.path.join(sortie, "stats.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    sortir(nom, arm, mail, lum, sortie)
    dire(json.dumps({k: st[k] for k in ("triangles", "sommets_sans_os", "ecart_direction_os_deg", "os_manquants_ou_mal_rattaches",
                                       "uv_hors_atlas", "triangles_nuls", "faces_jumelles", "dimensions")}, ensure_ascii=False))
    return st


# ================================================================ repères de peinture
def autour(P, pts, haut=UP, n=44):
    """Coordonnées autour d'un axe courbe : (abscisse depuis le 1er point, angle 0 = dos / ±pi = ventre, distance à l'axe)."""
    Q = courbe(pts, n)
    L_ = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(Q, axis=0), axis=1))])
    best, s_, phi, dist = np.full(len(P), 1e9), np.zeros(len(P)), np.zeros(len(P)), np.zeros(len(P))
    for i in range(n):
        a, b = Q[i], Q[i + 1]
        d = b - a
        ll = np.linalg.norm(d)
        f, s, u = repere(d, haut)
        q = P - a
        t = np.clip((q @ f) / ll, 0, 1)
        r = q - t[:, None] * d
        dd = np.linalg.norm(r, axis=1)
        m = dd < best
        best[m] = dd[m]
        s_[m] = L_[i] + t[m] * ll
        phi[m] = np.arctan2(r[m] @ s, r[m] @ u)
        dist[m] = dd[m]
    return s_, phi, dist


def adouci(pts, sigma, n=44, k=23):
    """Axe aux virages arrondis (moyenne glissante de largeur sigma, bouts en place) : des rayures tracées le long de cet axe
    ne se pincent plus dans le creux des virages."""
    Q = courbe(pts, n)
    L_ = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(Q, axis=0), axis=1))])
    R = []
    for l in np.linspace(0, L_[-1], k):
        w = np.exp(-0.5 * ((L_ - l) / max(min(sigma, l, L_[-1] - l), 1e-3)) ** 2)
        R.append((Q * w[:, None]).sum(0) / w.sum())
    return R


def spirale(x, y, r, tours=1.7, trait=0.16, sens=1, queue=0.0):
    """Volute de vent dessinée dans le plan (x, y) : 1 sur le trait. r = rayon extérieur."""
    rho = np.sqrt(x * x + y * y) / r
    a = np.mod(np.arctan2(y * sens, x) + queue, 2 * math.pi) / (2 * math.pi)
    best = np.full(np.shape(x), 9.0)
    for k in range(-1, int(tours) + 2):
        q = a + k
        ok = (q >= 0.12) & (q <= tours)
        d = np.abs(rho - q / tours) / 1.0
        larg = trait * (0.35 + 0.65 * np.clip(q / tours, 0, 1))
        best = np.where(ok, np.minimum(best, d / larg), best)
    return 1 - lisse(best, 0.75, 1.1)
