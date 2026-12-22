# CQ V8 (2026-12-13) : corrections des biomes 4 à 6 et construction des biomes 7 à 9.
# Appelé par biomes9.dress() pour chaque biome i de 4 à 9 (après l'habillage V2 conservé).
# Règles : décor VISUEL seulement (sol et collisions de jeu inchangés) ; chemin |x| < 36 dégagé ; nids à x ±62 dégagés
# sur 16 studs ; repaire (x 112, y1-55) et structure emblématique (x 122, yc-75) dégagés ; tout élément au-dessus du
# chemin à 30 studs ou plus. Effets animés (aurore, éclairs, cendres, brume) : côté client (Monde9Fx), réductibles.
import math, random
from mathutils import Vector as V, Matrix, noise
import lib9 as L
import props9 as P
import archi9 as A

H = L.hexc
RX = lambda a: Matrix.Rotation(a, 3, "X")


def _B():
    import biomes9 as B
    return B


# ------------------------------------------------------------------ outils communs
def clear_of(i, x, y, nest_r=17, extra=()):
    """Vrai si (x, y) laisse libres le chemin, les nids, le repaire et la clairière de la structure emblématique."""
    B = _B()
    if abs(x) < 38:
        return False
    for nx, ny in B.nests_of(i):
        if math.hypot(x - nx, y - ny) < nest_r:
            return False
    y0, y1 = B.biome_y(i)
    if math.hypot(x - 100, y - (y1 - 55)) < 34:  # accès du repaire
        return False
    ex, ey = B.emblem_spot(i)
    if math.hypot(x - ex, y - ey) < B.EMB_R + 12:
        return False
    for (px, py), r in extra:
        if math.hypot(x - px, y - py) < r:
            return False
    return True


def spots(rnd, i, n, xmin=42, xmax=100, margin=14, cond=None, tries=60):
    """n positions libres dans les bandes latérales (les deux côtés)."""
    B = _B()
    y0, y1 = B.biome_y(i)
    out = []
    for _ in range(n):
        for _t in range(tries):
            x = rnd.choice((-1, 1)) * rnd.uniform(xmin, xmax)
            y = rnd.uniform(y0 + margin, y1 - margin)
            if clear_of(i, x, y) and (cond is None or cond(x, y)) and all(math.hypot(x - a, y - b) > 6 for a, b in out):
                out.append((x, y))
                break
    return out


def high_props(rnd, i, keys, n, c, smin=1.0, smax=2.0, xmin=118, xmax=360):
    """Décor des hauteurs (silhouette lointaine), hors clairière de la structure emblématique."""
    B = _B()
    y0, y1 = B.biome_y(i)
    for _ in range(n):
        x = rnd.choice((-1, 1)) * rnd.uniform(xmin, xmax)
        y = rnd.uniform(y0, y1)
        if B.in_emblem(i, x, y, 25):
            continue
        B.place(rnd.choice(keys), x, y, s=rnd.uniform(smin, smax), rnd=rnd, c=c)


def arc_pts(a, b, h, n=8, wob=0.0, rnd=None):
    a, b = V(a), V(b)
    pts = []
    for k in range(n + 1):
        t = k / n
        p = a.lerp(b, t) + V((0, 0, math.sin(t * math.pi) * h))
        if wob and rnd and 0 < k < n:
            p += V((rnd.uniform(-wob, wob), rnd.uniform(-wob, wob), rnd.uniform(-wob, wob) * 0.5))
        pts.append(p)
    return pts


# ------------------------------------------------------------------ modèles (instanciés)
def giant_root(m, rnd, span=24, h=11, r=1.8, col=H("3b3026"), moss=H("4f6a2c")):
    """Racines géantes en arches qui plongent dans l'eau (silhouette du marais)."""
    for k in range(3):
        a = k / 3 * math.pi + rnd.uniform(-0.3, 0.3)
        d = V((math.cos(a), math.sin(a), 0))
        s = span * rnd.uniform(0.7, 1.1)
        pts = arc_pts(-d * s / 2 + V((0, 0, -1.2)), d * s / 2 + V((0, 0, -1.2)), h * rnd.uniform(0.6, 1.1), 7, 1.0, rnd)
        m.tube(pts, r * rnd.uniform(0.8, 1.15), L.shade(col, rnd.uniform(0.85, 1.15)), 6)
        top = pts[len(pts) // 2]
        m.ico(top + V((0, 0, r * 0.7)), r * 1.2, moss, 1, (1.3, 1.3, 0.35), 0.2, k)
    for k in range(5):  # radicelles
        a = rnd.uniform(0, math.tau)
        p = V((math.cos(a) * span * 0.3, math.sin(a) * span * 0.3, 0))
        m.tube(arc_pts(p, p * 1.5, rnd.uniform(1.5, 3), 4), 0.45, col, 4)


def mangrove(m, rnd, h=22, col=H("3a2e24"), crown=H("3d5a2a"), moss=H("8a9a6a")):
    """Palétuvier sur échasses : racines aériennes, couronne plate, mousse pendante."""
    z0 = 6
    m.cyl((0, 0, z0), (rnd.uniform(-1, 1), rnd.uniform(-1, 1), h), 1.9, 1.3, col, 7)
    for k in range(7):
        a = k / 7 * math.tau + rnd.uniform(-0.2, 0.2)
        foot = V((math.cos(a) * rnd.uniform(6, 9), math.sin(a) * rnd.uniform(6, 9), -1))
        m.tube([V((0, 0, z0 + rnd.uniform(0, 3))), V((foot.x * 0.5, foot.y * 0.5, z0 + 1.5)), foot], 0.55, L.shade(col, rnd.uniform(0.9, 1.15)), 5)
    for k in range(5):
        a = k / 5 * math.tau
        p = V((math.cos(a) * 5, math.sin(a) * 5, h + rnd.uniform(-1, 2)))
        m.ico(p, rnd.uniform(5, 7), L.shade(crown, rnd.uniform(0.85, 1.15)), 1, (1, 1, 0.45), 0.2, k)
    for k in range(14):  # mousse pendante
        a = rnd.uniform(0, math.tau)
        p = V((math.cos(a) * rnd.uniform(4, 9), math.sin(a) * rnd.uniform(4, 9), h - 1.5))
        m.cyl(p, p - V((0, 0, rnd.uniform(4, 9))), 0.22, 0.05, moss, 3)


def lily_cluster(m, rnd, n=7):
    for k in range(n):
        p = V((rnd.uniform(-5, 5), rnd.uniform(-5, 5), 0))
        r = rnd.uniform(0.9, 2.0)
        m.disc(p, r, L.shade(H("4f8a34"), rnd.uniform(0.8, 1.2)), 9)
        if k % 3 == 0:
            col = rnd.choice([H("ffd0ec"), H("ffffff"), H("f6b6ff")])
            for j in range(5):
                a = j / 5 * math.tau
                m.shard(p + V((0, 0, 0.1)), p + V((math.cos(a) * 0.9, math.sin(a) * 0.9, 0.8)), 0.35, col, 3)
            m.ico(p + V((0, 0, 0.5)), 0.3, H("ffe27a"), 0)


def reed_bank(m, rnd, n=26, w=8):
    for k in range(n):
        p = V((rnd.uniform(-w, w), rnd.uniform(-w * 0.4, w * 0.4), -0.5))
        h = rnd.uniform(3, 7.5)
        tip = p + V((rnd.uniform(-0.8, 0.8), rnd.uniform(-0.8, 0.8), h))
        m.cyl(p, tip, 0.14, 0.05, L.shade(H("6a7a30"), rnd.uniform(0.8, 1.25)), 3)
        if k % 3 == 0:  # massettes
            m.cyl(tip - V((0, 0, 1.6)), tip - V((0, 0, 0.3)), 0.32, 0.3, H("5a3a22"), 5)
    for k in range(6):  # feuilles larges (plantes aquatiques)
        a = rnd.uniform(0, math.tau)
        p = V((rnd.uniform(-w, w) * 0.7, rnd.uniform(-w, w) * 0.3, -0.3))
        m.shard(p, p + V((math.cos(a) * 2.5, math.sin(a) * 2.5, rnd.uniform(2.5, 4))), 0.6, H("5f9a3a"), 3)


def glow_shrooms(m, rnd, n=9, big=1.0):
    """Champignons lumineux de tailles très variées (petits, moyens, un grand)."""
    cols = [H("2fe0c8"), H("b45aff"), H("7dff9a")]
    for k in range(n):
        p = V((rnd.uniform(-4, 4) * big, rnd.uniform(-4, 4) * big, 0))
        h = (rnd.uniform(1.2, 3) if k > 1 else rnd.uniform(5, 9)) * big
        col = cols[k % 3]
        m.cyl(p, p + V((rnd.uniform(-0.5, 0.5), rnd.uniform(-0.5, 0.5), h)), h * 0.12, h * 0.09, H("d8efe6"), 6)
        m.ico(p + V((0, 0, h)), h * 0.55, col, 1, (1, 1, 0.42), 0.05, k, L.mat_emit("ChampiMarais", col, 5))


def giant_shroom(m, rnd, h=20, cap=H("2fe0c8")):
    m.tube([V((0, 0, 0)), V((1.2, 0.4, h * 0.5)), V((0.4, -0.3, h))], 1.6, H("cfe9df"), 8)
    m.ico((0.4, -0.3, h), h * 0.42, cap, 2, (1, 1, 0.38), 0.04, 3, L.mat_emit("ChampiGeant", cap, 4))
    for k in range(10):  # lamelles sombres sous le chapeau
        a = k / 10 * math.tau
        m.box((0.4 + math.cos(a) * h * 0.2, -0.3 + math.sin(a) * h * 0.2, h - 1.4), (h * 0.36, 0.25, 0.6), H("1e5a50"), a)
    for k in range(6):
        a = rnd.uniform(0, math.tau)
        p = V((math.cos(a) * 4, math.sin(a) * 4, 0))
        hh = rnd.uniform(1.5, 3.5)
        m.cyl(p, p + V((0, 0, hh)), 0.3, 0.25, H("d8efe6"), 5)
        m.ico(p + V((0, 0, hh)), hh * 0.5, H("b45aff"), 1, (1, 1, 0.42), 0.05, k, L.mat_emit("ChampiMarais", H("b45aff"), 5))


def ice_spires(m, rnd, h=18):
    """Aiguilles de givre en éventail (formation de glace propre au biome)."""
    ice = [H("dff4ff"), H("b9e4ff"), H("9ad6fb"), H("e9f8ff")]
    m.ico((0, 0, 0), h * 0.3, H("f4f9ff"), 1, (1.3, 1, 0.3), 0.2)
    for k in range(9):
        a = k / 9 * math.pi * 1.4 - 0.7 + rnd.uniform(-0.1, 0.1)
        lean = rnd.uniform(0.15, 0.55)
        hh = h * rnd.uniform(0.45, 1.0)
        tip = V((math.sin(a) * lean * hh, math.cos(a) * lean * hh * 0.4, hh))
        m.shard((rnd.uniform(-1, 1), rnd.uniform(-1, 1), 0), tip, h * rnd.uniform(0.06, 0.11), rnd.choice(ice), 4, None, rnd.uniform(0, 1))


def frozen_wave(m, rnd, L_=30, h=16):
    """Vague gelée : déferlante figée avec glaçons sous la crête."""
    for k in range(9):
        y = (k - 4) / 4 * L_ / 2
        hh = h * (1 - abs(k - 4) / 6)
        pts = [V((-6, y, 0)), V((-3, y, hh * 0.55)), V((1, y, hh)), V((5, y, hh * 0.9)), V((6.5, y, hh * 0.65))]
        m.tube(pts, 2.3 - abs(k - 4) * 0.15, L.shade(H("a8dcff"), rnd.uniform(0.9, 1.1)), 6)
        for j in range(2):
            p = V((5 + rnd.uniform(-0.5, 0.8), y + rnd.uniform(-1.5, 1.5), hh * 0.85))
            m.shard(p, p - V((0, 0, rnd.uniform(3, 6))), 0.5, H("e9f8ff"), 4)
    m.ico((0, 0, 0), L_ * 0.35, H("f4f9ff"), 1, (0.6, 1.4, 0.18), 0.2)


def icicle_ledge(m, rnd, w=26):
    """Corniche de neige et stalactites (posée sur les pentes, glaçons tournés vers le chemin, -x local)."""
    m.box((0, 0, 0), (8, w, 3), H("f2f8ff"), 0, None, (0, 0.12))
    for k in range(5):
        m.ico((rnd.uniform(-3, 3), (k - 2) / 2 * w / 2, 1.5), rnd.uniform(2.5, 4), H("f8fbff"), 1, (1.2, 1.3, 0.5), 0.2, k)
    for k in range(14):
        y = -w / 2 + (k + 0.5) / 14 * w
        p = V((-4 + rnd.uniform(-0.4, 0.4), y, -1.2))
        m.shard(p, p - V((rnd.uniform(-0.5, 0.5), 0, rnd.uniform(3, 9))), rnd.uniform(0.35, 0.8), rnd.choice([H("dff4ff"), H("b9e4ff")]), 4)


def snow_drift(m, rnd, r=8):
    for k in range(4):
        a = rnd.uniform(0, math.tau)
        d = r * 0.4 * (k > 0)
        m.ico((math.cos(a) * d, math.sin(a) * d, -r * 0.1), r * rnd.uniform(0.5, 0.9), L.shade(H("f4f9ff"), rnd.uniform(0.95, 1.03)), 1, (1.4, 1, 0.32), 0.15, k)


def snow_peak(m, rnd, r=30, h=70):
    m.cyl((0, 0, 0), (0, 0, h * 0.62), r, r * 0.42, H("5f7ea8"), 7)
    m.cyl((0, 0, h * 0.62), (0, 0, h), r * 0.42, 0.5, H("f6fbff"), 7)
    for k in range(5):  # contreforts enneigés
        a = k / 5 * math.tau + 0.3
        m.cyl((math.cos(a) * r * 0.8, math.sin(a) * r * 0.8, 0), (math.cos(a) * r * 0.3, math.sin(a) * r * 0.3, h * 0.5), r * 0.3, r * 0.08, L.shade(H("6f8eb8"), rnd.uniform(0.9, 1.1)), 5)
        m.ico((math.cos(a) * r * 0.45, math.sin(a) * r * 0.45, h * 0.42), r * 0.18, H("f6fbff"), 1, (1, 1, 0.5), 0.2, k)


def obsidian(m, rnd, h=10):
    """Obsidienne : éclats noirs vitreux à reflets violets."""
    cols = [H("1b1622"), H("2a2036"), H("120e18"), H("3a2a4a")]
    gl = L.mat_vc("Obsidienne", 0.08, 0, 0.2, 1.0, 1.0)
    m.ico((0, 0, 0), h * 0.35, H("201a24"), 1, (1.3, 1.1, 0.35), 0.25)
    for k in range(7):
        a = rnd.uniform(0, math.tau)
        lean = rnd.uniform(0.1, 0.6)
        hh = h * rnd.uniform(0.4, 1.0)
        p = V((math.cos(a) * h * 0.2, math.sin(a) * h * 0.2, 0))
        m.shard(p, p + V((math.cos(a) * lean * hh, math.sin(a) * lean * hh, hh)), h * rnd.uniform(0.08, 0.14), rnd.choice(cols), 4, gl, rnd.uniform(0, 1))


def fumarole(m, rnd, r=6, h=7):
    lava = L.mat_lava()
    m.cyl((0, 0, 0), (0, 0, h), r, r * 0.45, H("2a1f1e"), 8)
    m.cyl((0, 0, h - 0.4), (0, 0, h + 0.1), r * 0.36, r * 0.36, (1, 0.45, 0.1), 8, lava)
    for k in range(6):
        a = k / 6 * math.tau
        m.ico((math.cos(a) * r * 0.9, math.sin(a) * r * 0.9, 0.5), rnd.uniform(1.5, 2.6), H("3a2a26"), 0, seed=k)


def lava_rock(m, rnd, r=5):
    """Bloc de roche craquelé de lave (veines incandescentes)."""
    m.ico((0, 0, r * 0.4), r, H("2b201e"), 1, (1.2, 1, 0.7), 0.3, rnd.randint(0, 99))
    lava = L.mat_lava()
    for k in range(4):
        a = rnd.uniform(0, math.tau)
        z = rnd.uniform(0.2, 0.9) * r
        m.box((math.cos(a) * r * 0.9, math.sin(a) * r * 0.9, z), (0.4, r * 0.9, 0.35), (1, 0.4, 0.1), a, lava, (rnd.uniform(-0.5, 0.5), 0))


def conductor(m, rnd, h=24, glow=H("6ad0ff")):
    """Cristal conducteur : prisme cerclé de cuivre, pointe lumineuse."""
    gm = L.mat_emit("Conducteur", glow, 6)
    m.cyl((0, 0, 0), (0, 0, 2), 4, 4.4, H("3a3f5a"), 8)
    m.shard((0, 0, 1), (rnd.uniform(-1, 1), rnd.uniform(-1, 1), h), 2.2, H("9fe0ff"), 6, L.mat_emit("CristalCond", H("9fe0ff"), 2.5, 0.9))
    for k in range(4):
        z = 4 + k * h * 0.17
        m.torus((0, 0, z), 2.6 - k * 0.25, 0.32, H("d08a3a"), 16, 4, L.mat_vc("Cuivre", 0.3, 0, 0.9))
    m.ico((0, 0, h + 0.5), 1.1, glow, 1, mat=gm)
    for k in range(3):
        a = k / 3 * math.tau
        m.shard((math.cos(a) * 3, math.sin(a) * 3, 0.5), (math.cos(a) * 5, math.sin(a) * 5, h * 0.35), 1.0, H("7fcfff"), 5, L.mat_emit("CristalCond", H("9fe0ff"), 2.5, 0.9))


def magnetite_organ(m, rnd, n=11):
    """Orgues de magnétite : colonnes métalliques hexagonales en éventail, liserés lumineux."""
    gm = L.mat_emit("Veine", H("6ad0ff"), 5)
    for k in range(n):
        a = (k - n / 2) * 0.09
        x = (k - n / 2) * 2.2
        h = 8 + 14 * math.sin(k / (n - 1) * math.pi) + rnd.uniform(-2, 2)
        top = V((x + math.sin(a) * h * 0.4, 0, h))
        m.cyl((x, 0, 0), top, 1.15, 1.0, L.shade(H("4a5070"), rnd.uniform(0.85, 1.2)), 6)
        if k % 2 == 0:
            m.cyl(top, top + V((0, 0, 0.35)), 1.0, 1.0, H("6ad0ff"), 6, gm)


def floating_rock(m, rnd, r=7, glow=H("6ad0ff")):
    """Roche flottante : dessus plat, dessous en pointe, veines lumineuses (décor, hors de portée)."""
    m.ico((0, 0, 0), r, H("4a4f6a"), 1, (1.2, 1.1, 0.45), 0.25, rnd.randint(0, 99))
    m.cyl((0, 0, -0.5), (0, 0, -r * 1.6), r * 0.8, 0.4, H("3a3f5a"), 6)
    gm = L.mat_emit("Veine", glow, 5)
    for k in range(3):
        a = rnd.uniform(0, math.tau)
        m.shard((math.cos(a) * r * 0.5, math.sin(a) * r * 0.5, r * 0.3), (math.cos(a) * r * 0.6, math.sin(a) * r * 0.6, r * 0.3 + rnd.uniform(2, 5)), 0.7, glow, 5, gm)


def amethyst_geode(m, rnd, r=10):
    """Géode d'améthyste ouverte : coquille de roche, cristaux violets tournés vers l'intérieur."""
    shell = H("4a3c5a")
    for k in range(14):
        a = k / 14 * math.tau * 0.75 + math.pi * 0.62
        m.ico((math.cos(a) * r, math.sin(a) * r, r * 0.35), r * 0.42, L.shade(shell, rnd.uniform(0.85, 1.15)), 1, (1, 1, 1.1), 0.25, k)
    am = [H("9a5cff"), H("b47aff"), H("7a3ae0"), H("d6b0ff")]
    for k in range(16):
        a = k / 16 * math.tau * 0.7 + math.pi * 0.68
        base = V((math.cos(a) * r * 0.85, math.sin(a) * r * 0.85, rnd.uniform(0, r * 0.7)))
        tip = base * 0.45 + V((0, 0, base.z * 0.6 + 2))
        col = rnd.choice(am)
        m.shard(base, tip, rnd.uniform(0.5, 1.0), col, 6, L.mat_emit("Amethyste", col, 2.2, 0.9))


def hex_prisms(m, rnd, h=14, cols=(H("ff7ae6"), H("7fe7ff"), H("c49aff"))):
    """Prismes hexagonaux à facettes plates (cristal, différent des aiguilles de glace)."""
    for k in range(6):
        a = rnd.uniform(0, math.tau)
        d = rnd.uniform(0, 3) * (k > 0)
        hh = h * (1 if k == 0 else rnd.uniform(0.3, 0.7))
        base = V((math.cos(a) * d, math.sin(a) * d, 0))
        tip = base + V((math.cos(a) * hh * 0.25 * (k > 0), math.sin(a) * hh * 0.25 * (k > 0), hh))
        col = cols[k % len(cols)]
        r = h * (0.12 if k == 0 else 0.08)
        m.cyl(base, base.lerp(tip, 0.8), r, r, col, 6, L.mat_emit("Prisme", col, 2.0, 0.9))
        m.cyl(base.lerp(tip, 0.8), tip, r, 0.05, L.shade(col, 1.2), 6, L.mat_emit("Prisme", col, 2.0, 0.9))


def crystal_chips(m, rnd):
    for k in range(5):
        a = rnd.uniform(0, math.tau)
        p = V((rnd.uniform(-2, 2), rnd.uniform(-2, 2), 0))
        col = rnd.choice([H("ff7ae6"), H("7fe7ff"), H("b47aff"), H("ffd36a")])
        m.shard(p, p + V((math.cos(a) * 0.6, math.sin(a) * 0.6, rnd.uniform(0.8, 2.2))), 0.3, col, 5, L.mat_emit("Eclat", col, 3))


def ruin_celestial(m, rnd):
    """Ruine céleste : dallage blanc, colonnes brisées cerclées d'or, fronton tombé."""
    marble, gold = H("fff6e8"), H("ffcf4a")
    gm = L.mat_vc("Or", 0.25, 0, 0.9)
    m.box((0, 0, 0.3), (20, 14, 0.8), H("f2ead8"))
    for k in range(6):
        x = -8 + (k % 3) * 8
        y = -5 if k < 3 else 5
        hh = rnd.choice([16, 11, 6, 14, 3, 9])
        m.cyl((x, y, 0.7), (x, y, 0.7 + hh), 1.2, 1.1, marble, 10)
        m.torus((x, y, 1.3), 1.4, 0.25, gold, 12, 4, gm)
        if hh > 12:
            m.box((x, y, hh + 1.2), (3, 3, 1), gold, 0, gm)
    m.box((4, 0, 1.6), (14, 3.4, 1.8), marble, 0.4, None, (0.2, 0))
    m.box((4, 0, 2.6), (14, 0.5, 0.4), gold, 0.4, gm)


def monument_column(m, rnd, h=56):
    marble, gold = H("fff6e8"), H("ffcf4a")
    gm = L.mat_vc("Or", 0.25, 0, 0.9)
    m.box((0, 0, 1.5), (9, 9, 3), H("f2ead8"))
    m.cyl((0, 0, 3), (0, 0, h), 2.8, 2.4, marble, 12)
    for k in range(4):
        m.torus((0, 0, 6 + k * (h - 10) / 3), 2.9, 0.35, gold, 16, 4, gm)
    m.box((0, 0, h + 1), (7, 7, 2), gold, 0, gm)
    m.ico((0, 0, h + 4.5), 2.2, H("fff0a0"), 1, mat=L.mat_emit("Orbe", H("fff0a0"), 6))


def cloud_bank(m, rnd, r=10):
    for k in range(6):
        m.ico((rnd.uniform(-r, r), rnd.uniform(-r * 0.6, r * 0.6), rnd.uniform(0, 3)), rnd.uniform(r * 0.4, r * 0.7), (1, 1, 1), 1, (1.4, 1.1, 0.55), 0.15, k)


# ------------------------------------------------------------------ 4. Marais
MARSH_Z = 0.35  # niveau de l'eau (le sol de jeu reste à 0 : eau à la cheville). CQ V10 : relief creusé dessous (cq10.creuse)


def mat_marsh():
    m = L.mat_water("EauMarais", H("3f8a74"))  # CQ V10 lot 2 : teinte plus présente
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Alpha"].default_value = 0.6  # classe « eau » à l'export : verre semi-transparent côté Roblox
    return m


def marsh_wet(i, x, y):
    """Masque des étendues d'eau : bandes latérales, rive irrégulière, îlots, nids et repaire au sec."""
    B = _B()
    ax = abs(x)
    y0, y1 = B.biome_y(i)
    if not (y0 + 30 < y < y1 - 30):
        return False
    n = noise.noise(V((x * 0.045, y * 0.045, 7.7)))
    if ax < 37 + 4 * (n + 0.5) or ax > 101 - 4 * n:  # CQ V10 lot 2 : eau jusqu'au bord du chemin (était 42)
        return False
    if noise.noise(V((x * 0.07, y * 0.07, 2.2))) > 0.42:  # îlots de vase
        return False
    return clear_of(i, x, y, nest_r=19)


def marsh_water(i, c):
    """Étendues d'eau marécageuse en une maille par côté (rive organique, ~3 000 triangles)."""
    B = _B()
    y0, y1 = B.biome_y(i)
    st = 3.0
    for s in (-1, 1):
        m = L.Mesh()
        bm = m.bm
        vs = {}

        def vert(ix, iy):
            if (ix, iy) not in vs:
                x, y = s * (40 + ix * st), y0 + 28 + iy * st
                j = noise.noise(V((x * 0.2, y * 0.2, 5.0))) * 1.1
                vs[(ix, iy)] = bm.verts.new((x + j, y - j, MARSH_Z))
            return vs[(ix, iy)]

        faces = []
        nx, ny = int(64 / st), int((BLEN_() - 56) / st)
        for ix in range(nx):
            for iy in range(ny):
                x, y = s * (40 + (ix + 0.5) * st), y0 + 28 + (iy + 0.5) * st
                if marsh_wet(i, x, y):
                    q = [vert(ix, iy), vert(ix + 1, iy), vert(ix + 1, iy + 1), vert(ix, iy + 1)]
                    if s < 0:
                        q.reverse()
                    faces.append(bm.faces.new(q))
        m._paint(faces, H("3f8a74"), mat_marsh())
        m.obj(f"EauMarais{'G' if s < 0 else 'D'}", c=c)


def BLEN_():
    return _B().BLEN


def boardwalk(i, c, rnd):
    """Passerelle en tronçons : planches claires et variées, longerons, pieux, réparations, mousse, lanternes."""
    B = _B()
    y0, y1 = B.biome_y(i)
    m = L.Mesh()
    wood = [H("9a7650"), H("8a6844"), H("a8845a"), H("7a5c3c"), H("b08c60")]
    lant = L.mat_emit("LanternePasserelle", H("ffd27a"), 7)
    y = y0 + 8
    seg = 0
    while y < y1 - 14:
        Lg = rnd.uniform(30, 46)
        y_end = min(y + Lg, y1 - 8)
        off = rnd.uniform(-3.5, 3.5)
        rot = rnd.uniform(-0.05, 0.05)
        w = rnd.uniform(24, 31)
        # longerons sous le tablier
        for sx in (-1, 1):
            m.box((off + sx * (w / 2 - 2), (y + y_end) / 2, -0.35), (1.0, y_end - y, 0.7), H("4a3826"), rot)
        k = 0
        yy = y
        while yy < y_end - 2:
            pw = rnd.uniform(2.6, 3.6)
            if rnd.random() > 0.04:  # quelques planches manquantes
                ww = w + rnd.uniform(-2.5, 2.5)
                col = rnd.choice(wood) if rnd.random() > 0.08 else H("c8a070")  # planches de réparation
                m.box((off + rnd.uniform(-1, 1) + (yy - y) * math.sin(rot) * 0, yy + pw / 2, 0.25 + rnd.uniform(-0.05, 0.08)),
                      (ww, pw - 0.45, 0.8), L.shade(col, rnd.uniform(0.85, 1.15)), rot + rnd.uniform(-0.03, 0.03), None, (rnd.uniform(-0.03, 0.03), 0))
                if rnd.random() < 0.12:  # mousse sur les planches
                    m.ico((off + rnd.uniform(-w / 2.5, w / 2.5), yy + pw / 2, 0.38), rnd.uniform(0.8, 1.6), H("5a7a30"), 0, (1.4, 1, 0.25))
            yy += pw
            k += 1
        # pieux aux angles et au milieu (supports visibles dans l'eau et la vase)
        for py in (y + 1, (y + y_end) / 2, y_end - 1):
            for sx in (-1, 1):
                px = off + sx * (w / 2 + 0.6)
                ph = rnd.uniform(1.6, 3.2)
                m.cyl((px, py, -2.5), (px, py, ph), 0.75, 0.6, H("4f3b28"), 7)
                m.ico((px, py, ph + 0.1), 0.8, H("5a7a30"), 0, (1, 1, 0.4))
                if seg % 2 == 0 and py == (y + y_end) / 2:
                    m.cyl((px, py, ph), (px, py, ph + 1.4), 0.12, 0.12, H("2a2220"), 4)
                    m.ico((px, py, ph + 1.9), 0.55, H("ffd27a"), 1, mat=lant)
        # passage entre deux tronçons : pierres de gué dans la vase
        gap = rnd.uniform(4, 6)
        for g in range(3):  # pierres de gué basses, seulement dans l'intervalle entre deux tronçons
            m.ico((off + rnd.uniform(-w / 3, w / 3), y_end + gap / 2 + rnd.uniform(-0.6, 0.6), -0.45), rnd.uniform(1.1, 1.6), H("6a6258"), 0, (1.3, 1, 0.35))
        y = y_end + gap
        seg += 1
    m.obj("Passerelle", c=c)


def dress4(i, c, rnd, n):
    B = _B()
    y0, y1 = B.biome_y(i)
    yc = (y0 + y1) / 2
    marsh_water(i, c)
    boardwalk(i, c, rnd)
    B.tpl("racine_geante", giant_root)
    B.tpl("racine_geante_b", giant_root, span=32, h=15, r=2.3)
    B.tpl("paletuvier", mangrove)
    B.tpl("paletuvier_b", mangrove, h=28)
    B.tpl("nenuphars", lily_cluster)
    B.tpl("roseliere", reed_bank)
    B.tpl("champis_lumi", glow_shrooms)
    B.tpl("champis_lumi_b", glow_shrooms, n=12, big=1.4)
    B.tpl("champi_geant", giant_shroom)
    B.tpl("champi_geant_b", giant_shroom, h=14, cap=H("b45aff"))
    wet = lambda x, y: marsh_wet(i, x, y)
    dry = lambda x, y: not marsh_wet(i, x, y)
    for x, y in spots(rnd, i, n(40), 39, 98, cond=wet):  # CQ V10 lot 2 : plus de végétation aquatique, près du chemin
        B.place("nenuphars", x, y, s=rnd.uniform(0.8, 1.4), dz=MARSH_Z + 0.04, rnd=rnd, c=c)
    for x, y in spots(rnd, i, n(10), 55, 98, cond=wet):
        B.place(rnd.choice(["racine_geante", "racine_geante_b"]), x, y, s=rnd.uniform(0.8, 1.2), rnd=rnd, c=c)
    for x, y in spots(rnd, i, n(18), 42, 100):  # roselières le long des rives
        B.place("roseliere", x, y, s=rnd.uniform(0.7, 1.2), rnd=rnd, c=c)
    for x, y in spots(rnd, i, n(9), 62, 100):
        B.place(rnd.choice(["paletuvier", "paletuvier_b"]), x, y, s=rnd.uniform(0.85, 1.15), rnd=rnd, c=c)
    for x, y in spots(rnd, i, n(16), 44, 98, cond=dry):
        B.place(rnd.choice(["champis_lumi", "champis_lumi_b"]), x, y, s=rnd.uniform(0.7, 1.3), rnd=rnd, c=c)
    for x, y in spots(rnd, i, n(4), 70, 100, cond=dry):
        B.place(rnd.choice(["champi_geant", "champi_geant_b"]), x, y, s=rnd.uniform(0.9, 1.3), rnd=rnd, c=c)
    high_props(rnd, i, ["paletuvier_b", "racine_geante", "champi_geant"], n(24), c, 1.2, 2.2)
    # nids : îlot de vase cerné de racines basses côté falaise, champignons, roseaux (approche côté chemin dégagée)
    for k, (nx, ny) in enumerate(B.nests_of(i)):
        s = 1 if nx > 0 else -1
        m = L.Mesh()
        m.ico((0, 0, -0.6), 15, H("4a3d2a"), 1, (1, 1, 0.06), 0.1, k)
        for j in range(4):
            a = (j - 1.5) * 0.5
            p0 = V((s * 11, 0, -0.6)).copy()
            p0.rotate(Matrix.Rotation(a, 3, "Z"))
            p1 = V((s * 14, 0, -0.6))
            p1.rotate(Matrix.Rotation(a + 0.4, 3, "Z"))
            m.tube(arc_pts(p0, p1, rnd.uniform(2, 3.5), 5), 0.8, H("3b3026"), 5)
        sub = L.Mesh()
        glow_shrooms(sub, rnd, 7, 0.8)
        A._merge(m, sub, Matrix.Translation((s * 12, rnd.uniform(-6, 6), 0)))
        sub = L.Mesh()
        reed_bank(sub, rnd, 14, 5)
        A._merge(m, sub, Matrix.Translation((s * 13, -s * 9, 0)) @ Matrix.Rotation(1.2, 4, "Z"))
        o = m.obj(f"IlotNid{i}_{k}", c=c)
        o.location = (nx, ny, 0)
    # repaire du gardien : racines géantes qui encadrent la bouche, mousse pendante, champignons
    lx, ly = 112, y1 - 55
    m = L.Mesh()
    for s in (-1, 1):
        m.tube(arc_pts((-8, s * 30, -1), (14, s * 22, 30), 6, 7, 1.2, rnd), 2.6, H("33291f"), 7)
        m.tube(arc_pts((-14, s * 26, -1), (6, s * 34, 18), 4, 6, 1.0, rnd), 1.6, H("3b3026"), 6)
    for k in range(18):
        p = V((rnd.uniform(-4, 4), rnd.uniform(-24, 24), rnd.uniform(26, 32)))
        m.cyl(p, p - V((0, 0, rnd.uniform(5, 12))), 0.25, 0.05, H("8a9a6a"), 3)
    sub = L.Mesh()
    giant_shroom(sub, rnd, 16)
    A._merge(m, sub, Matrix.Translation((-10, 30, 0)))
    o = m.obj(f"RepaireRacines{i}", c=c)
    o.location = (lx, ly, 0)
    L.point((lx - 20, ly, 10), 5000, H("2fe0c8"), 10, c)


# ------------------------------------------------------------------ 5. Glace
def aurora(i, c):
    """Plusieurs voiles d'aurore : rideaux de bandes étroites séparées (jamais de grande surface plate).
    Un objet par voile (Aurore0..3) : le client anime transparence et ondulation (Monde9Fx)."""
    B = _B()
    y0, y1 = B.biome_y(i)
    yc = (y0 + y1) / 2
    cols = [H("6affc8"), H("7fe8ff"), H("b07aff"), H("6affc8")]
    for k in range(4):
        m = L.Mesh()
        mt = L.mat_emit(f"Aurore{k}", cols[k], 2.2, 0.3)
        x = -230.0
        while x < 230:
            w = 5.5
            y = yc - 70 + k * 48 + 28 * math.sin(x * 0.013 + k * 1.3)
            top = 182 + k * 10 + 12 * math.sin(x * 0.021 + k * 1.7)
            h = 22 + 18 * (0.5 + 0.5 * math.sin(x * 0.043 + k * 2.1))
            slope = 28 * 0.013 * math.cos(x * 0.013 + k * 1.3)
            m.box((x, y, top - h / 2), (w, 0.35, h), cols[k], math.atan(slope), mt)
            # frange inférieure plus courte et décalée (dégradé lu de loin)
            m.box((x + 2.5, y + 1.2, top - h - 5), (3.0, 0.3, 9), L.shade(cols[k], 0.85), math.atan(slope), mt)
            x += w + 2.8
        m.obj(f"Aurore{k}", c=c)


def dress5(i, c, rnd, n):
    B = _B()
    y0, y1 = B.biome_y(i)
    aurora(i, c)
    B.tpl("aiguilles_givre", ice_spires)
    B.tpl("aiguilles_givre_g", ice_spires, h=30)
    B.tpl("vague_gelee", frozen_wave)
    B.tpl("corniche_glacons", icicle_ledge)
    B.tpl("congere", snow_drift)
    B.tpl("congere_b", snow_drift, r=13)
    B.tpl("pic_neige", snow_peak)
    B.tpl("pic_neige_b", snow_peak, r=22, h=95)
    for x, y in spots(rnd, i, n(10), 50, 98):
        B.place(rnd.choice(["aiguilles_givre", "aiguilles_givre", "aiguilles_givre_g"]), x, y, s=rnd.uniform(0.7, 1.2), rnd=rnd, c=c)
    for x, y in spots(rnd, i, n(3), 70, 98):
        B.place("vague_gelee", x, y, rot=(0 if x > 0 else math.pi) + rnd.uniform(-0.3, 0.3), s=rnd.uniform(0.9, 1.2), c=c)
    for x, y in spots(rnd, i, n(22), 42, 100):
        B.place(rnd.choice(["congere", "congere_b"]), x, y, s=rnd.uniform(0.6, 1.2), rnd=rnd, c=c)
    # corniches à stalactites sur les pentes des falaises, glaçons tournés vers le chemin
    for s in (-1, 1):
        y = y0 + 25
        while y < y1 - 25:
            if not B.in_emblem(i, s * 126, y, 20) and not (s > 0 and abs(y - (y1 - 55)) < 40):
                B.place("corniche_glacons", s * rnd.uniform(122, 132), y, rot=0 if s > 0 else math.pi, s=rnd.uniform(0.8, 1.2), c=c)
            y += rnd.uniform(34, 52)
    high_props(rnd, i, ["pic_neige", "pic_neige_b"], n(14), c, 1.0, 1.6, 170, 380)
    high_props(rnd, i, ["congere_b", "aiguilles_givre_g"], n(26), c, 1.2, 2.2, 118, 200)
    # nids : creux de neige entourés de cristaux de givre côté falaise
    for k, (nx, ny) in enumerate(B.nests_of(i)):
        s = 1 if nx > 0 else -1
        m = L.Mesh()
        for j in range(5):
            a = (j - 2) * 0.42
            p = V((s * 13, 0, 0))
            p.rotate(Matrix.Rotation(a, 3, "Z"))
            m.ico(p, rnd.uniform(2.5, 3.8), H("f4f9ff"), 1, (1.2, 1.2, 0.5), 0.2, j)
            m.shard(p, p + V((s * 1.5, 0, rnd.uniform(4, 7))), 0.8, rnd.choice([H("b9e4ff"), H("dff4ff")]), 5)
        o = m.obj(f"CreuxNid{i}_{k}", c=c)
        o.location = (nx, ny, 0)
    # repaire : arche de glace et stalactites au-dessus de la bouche
    lx, ly = 112, y1 - 55
    m = L.Mesh()
    for k in range(18):
        p = V((-3 + rnd.uniform(-1, 1), -26 + k * 3, 30 + 2 * math.sin(k)))
        m.shard(p, p - V((0, 0, rnd.uniform(4, 10))), rnd.uniform(0.6, 1.1), rnd.choice([H("dff4ff"), H("b9e4ff")]), 4)
    for s in (-1, 1):
        sub = L.Mesh()
        ice_spires(sub, rnd, 26)
        A._merge(m, sub, Matrix.Translation((-6, s * 32, 0)))
    o = m.obj(f"RepaireGlace{i}", c=c)
    o.location = (lx, ly, 0)


# ------------------------------------------------------------------ 6. Volcan
def lava_river(m, pts, w, rnd):
    lava = L.mat_lava()
    for a, b in zip(pts, pts[1:]):
        ang = math.atan2(b.y - a.y, b.x - a.x) - math.pi / 2
        m.box((a + b) / 2, (w, (b - a).length + 1.2, 0.6), (1, 0.42, 0.1), ang, lava)
        for s in (-1, 1):  # croûte refroidie des berges
            d = V((math.cos(ang), math.sin(ang), 0)) * s * (w / 2 + 0.8)
            m.ico((a + b) / 2 + d + V((0, 0, max(0.0, 0.3 - a.z))), rnd.uniform(1.1, 1.9), L.shade(H("2a1f1e"), rnd.uniform(0.8, 1.2)), 0, (1.3, 1.3, 0.45), 0.3, rnd.randint(0, 999))


def dress6(i, c, rnd, n):
    B = _B()
    y0, y1 = B.biome_y(i)
    yc = (y0 + y1) / 2
    # rivières de lave sinueuses (une par côté), descendues des falaises vers un lac de lave, jamais sur le chemin
    rv = L.Mesh()
    for s in (-1, 1):
        start = yc + (70 if s < 0 else -20)
        pts = []
        for t in range(26):
            y = start - 60 + t * 6.5 * (1 if s < 0 else 1)
            if y > y1 - 12:  # audit F82 : la coulée ouest débordait de 54 studs dans le biome suivant
                break
            x = s * (54 + 16 * math.sin(t * 0.33 + s) + 6 * math.sin(t * 0.9))
            if not clear_of(i, x, y, nest_r=14):
                x = s * 92
            pts.append(V((x, y, -0.05)))  # CQ V10 : lit creusé (cq10.creuse), surface de la lave à +0,1
        lava_river(rv, pts, rnd.uniform(7, 9), rnd)
        lx, ly = pts[-1].x, pts[-1].y
        rv.disc((lx, ly, 0.1), 11, (1, 0.42, 0.1), 16, L.mat_lava())  # lac de lave au bout de la coulée
    rv.obj("RiviereLave", c=c)
    for s in (-1, 1):
        L.point((s * 70, yc + (40 if s < 0 else -50), 6), 3500, (1, 0.4, 0.1), 10, c)
    # fissures incandescentes au sol (bandes latérales et pied des falaises)
    cr = L.Mesh()
    lava = L.mat_lava()
    for k in range(n(34)):
        for _ in range(20):
            x, y = rnd.choice((-1, 1)) * rnd.uniform(40, 104), rnd.uniform(y0 + 10, y1 - 10)
            if clear_of(i, x, y, nest_r=13):
                break
        a = rnd.uniform(0, math.tau)
        p = V((x, y, 0.12))
        for j in range(rnd.randint(3, 6)):  # zigzag ramifié
            a += rnd.uniform(-0.8, 0.8)
            q = p + V((math.cos(a), math.sin(a), 0)) * rnd.uniform(3, 7)
            cr.box((p + q) / 2, ((q - p).length + 0.3, rnd.uniform(0.35, 0.8), 0.3), (1, 0.4, 0.1), a, lava)
            p = q
    cr.obj("Fissures", c=c)
    B.tpl("obsidienne", obsidian)
    B.tpl("obsidienne_g", obsidian, h=24)
    B.tpl("fumerolle", fumarole)
    B.tpl("roc_lave", lava_rock)
    B.tpl("roc_lave_g", lava_rock, r=9)
    for x, y in spots(rnd, i, n(14), 46, 100):
        B.place(rnd.choice(["obsidienne", "obsidienne", "obsidienne_g"]), x, y, s=rnd.uniform(0.7, 1.3), rnd=rnd, c=c)
    for x, y in spots(rnd, i, n(6), 50, 100):
        B.place("fumerolle", x, y, s=rnd.uniform(0.8, 1.3), rnd=rnd, c=c)
    for x, y in spots(rnd, i, n(10), 46, 100):
        B.place(rnd.choice(["roc_lave", "roc_lave_g"]), x, y, s=rnd.uniform(0.7, 1.2), rnd=rnd, c=c)
    high_props(rnd, i, ["obsidienne_g", "roc_lave_g", "fumerolle"], n(40), c, 1.4, 2.6)
    # nids dans des formations rocheuses : couronne de basalte et d'obsidienne ouverte vers le chemin
    for k, (nx, ny) in enumerate(B.nests_of(i)):
        s = 1 if nx > 0 else -1
        m = L.Mesh()
        for j in range(9):
            a = (j - 4) * 0.3
            p = V((s * 12.5, 0, 0))
            p.rotate(Matrix.Rotation(a, 3, "Z"))
            hh = rnd.uniform(4, 9) * (1.2 - abs(j - 4) / 8)
            m.cyl(p, p + V((s * rnd.uniform(0, 1), 0, hh)), 1.7, 1.5, L.shade(H("241c1e"), rnd.uniform(0.8, 1.2)), 6)
            if j % 3 == 1:
                m.shard(p + V((-s * 1.5, 0, 0)), p + V((-s * 0.5, rnd.uniform(-1, 1), hh + 3)), 0.9, H("1b1622"), 4, L.mat_vc("Obsidienne", 0.08, 0, 0.2, 1.0, 1.0))
        o = m.obj(f"RocheNid{i}_{k}", c=c)
        o.location = (nx, ny, 0)
    # repaire : flèches d'obsidienne de part et d'autre, coulées de lave sur la paroi
    lx, ly = 112, y1 - 55
    m = L.Mesh()
    for s in (-1, 1):
        sub = L.Mesh()
        obsidian(sub, rnd, 30)
        A._merge(m, sub, Matrix.Translation((-8, s * 32, 0)))
        lava_river(m, [V((4, s * 18, 34)), V((0, s * 20, 22)), V((-4, s * 22, 10)), V((-10, s * 22, 0.4))], 2.6, rnd)
    o = m.obj(f"RepaireLave{i}", c=c)
    o.location = (lx, ly, 0)
    L.point((lx - 14, ly, 6), 6000, (1, 0.45, 0.12), 12, c)


# ------------------------------------------------------------------ 7. Électrique
def _arc_libre(i, a, b, r=20):
    """CQ V10 : un arc ne passe jamais au-dessus d'un nid ni du gardien (œufs et gardien toujours lisibles)."""
    B = _B()
    y0, y1 = B.biome_y(i)
    yc = (y0 + y1) / 2
    pa, pb = V((a[0], a[1], 0)), V((b[0], b[1], 0))
    for nx, ny in list(B.nests_of(i)) + [(62, yc + 19), (62, yc - 19), (-62, yc + 19), (-62, yc - 19)]:
        p = V((nx, ny, 0))
        ab = pb - pa
        t = max(0.0, min(1.0, (p - pa).dot(ab) / max(ab.length_squared, 1e-6)))
        if (pa + ab * t - p).length < r:
            return False
    return True


def dress7(i, c, rnd, n):
    B = _B()
    y0, y1 = B.biome_y(i)
    yc = (y0 + y1) / 2
    B.tpl("conducteur", conductor)
    B.tpl("conducteur_g", conductor, h=40)
    B.tpl("orgue_magnetite", magnetite_organ)
    B.tpl("roc_flottant", floating_rock)
    B.tpl("roc_flottant_g", floating_rock, r=13)
    cond = spots(rnd, i, n(10), 50, 98)
    for x, y in cond:
        B.place(rnd.choice(["conducteur", "conducteur", "conducteur_g"]), x, y, s=rnd.uniform(0.8, 1.2), rnd=rnd, c=c)
    # arcs électriques entre conducteurs voisins d'un même côté (statiques ; le client les fait palpiter)
    arcs = L.Mesh()
    for s in (-1, 1):
        side = sorted([p for p in cond if p[0] * s > 0], key=lambda p: p[1])
        for a, b in zip(side, side[1:]):
            if abs(a[1] - b[1]) < 60 and _arc_libre(i, a, b):
                P.lightning(arcs, rnd, V((a[0], a[1], 22)), V((b[0], b[1], 22)), H("c9f2ff"), 0.22, 2.5, 9)
    # CQ V10 : sources électriques intégrées au décor (socle de roche conductrice, câble de cuivre au sol)
    sk = L.Mesh()
    for x, y in cond:
        for k in range(5):
            a = k / 5 * math.tau + rnd.uniform(-0.3, 0.3)
            sk.ico((x + math.cos(a) * 3.2, y + math.sin(a) * 3.2, 0.2), rnd.uniform(1.4, 2.4), L.shade(H("3c4268"), rnd.uniform(0.85, 1.15)), 0, (1.2, 1.2, 0.6), 0.25, k)
        sk.disc((x, y, 0.06), 5.5, H("2c3156"), 12)
    for s in (-1, 1):
        side = sorted([p for p in cond if p[0] * s > 0], key=lambda p: p[1])
        for a, b in zip(side, side[1:]):
            if abs(a[1] - b[1]) < 60:
                sk.cyl((a[0], a[1], 0.15), (b[0], b[1], 0.15), 0.28, 0.28, H("b8743a"), 5, L.mat_vc("Cuivre", 0.3, 0, 0.9))
    sk.obj("SoclesConducteurs", c=c)
    arcs.obj("ArcsConducteurs", c=c)
    for x, y in spots(rnd, i, n(5), 60, 100):
        B.place("orgue_magnetite", x, y, s=rnd.uniform(0.9, 1.3), rnd=rnd, c=c)
    # roches flottantes décoratives : au-dessus des bandes latérales et des falaises, jamais à moins de 30 du sol jouable
    for k in range(n(22)):
        x = rnd.choice((-1, 1)) * rnd.uniform(60, 300)
        y = rnd.uniform(y0, y1)
        z = (rnd.uniform(34, 70) if abs(x) < 110 else B.ground_z(x, y) + rnd.uniform(25, 60))
        L.inst(B.TPL["roc_flottant_g" if k % 3 == 0 else "roc_flottant"], (x, y, z), rnd.uniform(0, 6), rnd.uniform(0.7, 1.4), c)
    high_props(rnd, i, ["conducteur_g", "orgue_magnetite"], n(30), c, 1.3, 2.4)
    # entrée monumentale : deux tours conductrices de 62 studs, anneaux, roche suspendue au-dessus du passage (z ≥ 48)
    m = L.Mesh()
    for s in (-1, 1):
        sub = L.Mesh()
        conductor(sub, rnd, 62)
        A._merge(m, sub, Matrix.Translation((s * 56, 6, 0)) @ Matrix.Diagonal((1.6, 1.6, 1.0, 1)))
        for k in range(3):
            m.torus((s * 56, 6, 20 + k * 14), 7 - k, 0.6, H("d08a3a"), 24, 5, L.mat_vc("Cuivre", 0.3, 0, 0.9))
    sub = L.Mesh()
    floating_rock(sub, rnd, 14)
    A._merge(m, sub, Matrix.Translation((0, 10, 70)))
    P.lightning(m, rnd, V((-56, 6, 63)), V((0, 10, 64)), H("c9f2ff"), 0.4, 3, 10)
    P.lightning(m, rnd, V((56, 6, 63)), V((0, 10, 64)), H("c9f2ff"), 0.4, 3, 10)
    o = m.obj(f"PorteTesla{i}", c=c)
    o.location = (0, y0, 0)
    L.point((0, y0 + 10, 60), 9000, H("9fe8ff"), 16, c)
    # nids : socle de cuivre et petits conducteurs côté falaise
    for k, (nx, ny) in enumerate(B.nests_of(i)):
        s = 1 if nx > 0 else -1
        m = L.Mesh()
        m.torus((0, 0, 0.3), 12, 0.7, H("d08a3a"), 32, 5, L.mat_vc("Cuivre", 0.3, 0, 0.9))
        for j in range(3):
            a = (j - 1) * 0.6
            p = V((s * 13, 0, 0))
            p.rotate(Matrix.Rotation(a, 3, "Z"))
            sub = L.Mesh()
            conductor(sub, rnd, rnd.uniform(9, 13))
            A._merge(m, sub, Matrix.Translation(p) @ Matrix.Diagonal((0.5, 0.5, 1.0, 1)))
        o = m.obj(f"SocleNid{i}_{k}", c=c)
        o.location = (nx, ny, 0)


# ------------------------------------------------------------------ 8. Cristal (améthyste, prismes : pas la glace)
def dress8(i, c, rnd, n):
    B = _B()
    y0, y1 = B.biome_y(i)
    yc = (y0 + y1) / 2
    B.tpl("geode_amethyste", amethyst_geode)
    B.tpl("geode_amethyste_g", amethyst_geode, r=16)
    B.tpl("prismes", hex_prisms)
    B.tpl("prismes_g", hex_prisms, h=30)
    B.tpl("eclats_sol", crystal_chips)
    for x, y in spots(rnd, i, n(8), 60, 100):
        B.place(rnd.choice(["geode_amethyste", "geode_amethyste_g"]), x, y, rot=(math.pi if x > 0 else 0) + rnd.uniform(-0.4, 0.4), s=rnd.uniform(0.8, 1.2), c=c)
    for x, y in spots(rnd, i, n(12), 44, 100):
        B.place(rnd.choice(["prismes", "prismes", "prismes_g"]), x, y, s=rnd.uniform(0.7, 1.3), rnd=rnd, c=c)
    for x, y in spots(rnd, i, n(60), 39, 104, margin=8):  # petits cristaux au sol
        B.place("eclats_sol", x, y, s=rnd.uniform(0.7, 1.4), rnd=rnd, c=c)
    high_props(rnd, i, ["prismes_g", "geode_amethyste_g"], n(36), c, 1.4, 2.6)
    # arches cristallines au-dessus du chemin (dégagement ≥ 34) : prismes enchaînés, alternance rose / cyan / violet
    cols = [H("ff7ae6"), H("7fe7ff"), H("b47aff")]
    for k, yy in enumerate((yc - 30, yc + 40)):
        m = L.Mesh()
        R_, H_ = (52, 30) if k == 0 else (47, 40)  # CQ V10 : deux arches de proportions différentes
        cols = [H("ff7ae6"), H("7fe7ff"), H("b47aff")] if k == 0 else [H("b47aff"), H("ffb0f0"), H("7fe7ff")]
        pts = [V((math.cos(math.pi * j / 16) * R_, 0, (math.sin(math.pi * j / 16) * H_ + 34) if 0 < j < 16 else 0)) for j in range(17)]
        pts[0].z = pts[16].z = 0
        pts.insert(1, V((R_, 0, 34)))
        pts.insert(len(pts) - 1, V((-R_, 0, 34)))
        for j, (a_, b_) in enumerate(zip(pts, pts[1:])):  # prismes hexagonaux jointifs (arche continue)
            col = cols[j % 3]
            m.cyl(a_, b_, 3.0, 2.6, col, 6, L.mat_emit("Prisme", col, 2.0, 0.9))
        for j in range(1, 16):
            a = math.pi * j / 16
            q = V((math.cos(a) * R_, 0, math.sin(a) * H_ + 34))
            if k == 1 and j % 3 == 0:
                continue  # rythme irrégulier des éclats sur la seconde arche
            col = cols[(j + 1) % 3]
            m.shard(q, q + V((math.cos(a) * 6, rnd.uniform(-2, 2), math.sin(a) * 7 + 2)), 1.8, col, 6, L.mat_emit("Prisme", col, 2.0, 0.9))
            if j % 2:
                m.ico(q + V((0, 0, -2.5)), 2.6, H("4a3c5a"), 1, (1, 1, 1), 0.2, j)
        for s_ in (-1, 1):  # socles de géode aux pieds
            m.ico((s_ * R_, 0, 1), 5 + k, H("4a3c5a"), 1, (1, 1, 0.6), 0.25, k)
        o = m.obj(f"ArcheCristal{i}_{k}", c=c)
        o.location = (0, yy, 0)
    # bassins-miroirs aux reflets colorés
    for k, (x, y) in enumerate(spots(rnd, i, n(4), 55, 95)):
        m = L.Mesh()
        m.disc((0, 0, 0.25), 7, H("6a3ab0"), 18, L.mat_vc("MiroirCristal", 0.02, 0.0, 0.6, 1.0, 1.0))
        for j in range(8):
            a = j / 8 * math.tau
            m.shard((math.cos(a) * 7.5, math.sin(a) * 7.5, 0), (math.cos(a) * 8.5, math.sin(a) * 8.5, rnd.uniform(1.5, 4)), 0.7, cols[j % 3], 5, L.mat_emit("Eclat", cols[j % 3], 3))
        o = m.obj(f"Miroir{i}_{k}", c=c)
        o.location = (x, y, 0)
    # grottes décoratives dans les parois : bouches de géode illuminées
    for k, s in enumerate((-1, 1, -1)):
        y = yc - 90 + k * 85
        if s > 0 and (B.in_emblem(i, 120, y, 18) or abs(y - (y1 - 55)) < 40):
            y = yc + 10
        sub = L.Mesh()
        amethyst_geode(sub, rnd, 18)
        o = sub.obj(f"GrotteGeode{i}_{k}", c=c)
        o.location = (s * 112, y, B.ground_z(s * 112, y) - 2)
        o.rotation_euler.z = 0 if s > 0 else math.pi
        L.point((s * 104, y, 8), 4000, H("b47aff"), 10, c)
    # nids : coupes de géode ouvertes vers le chemin
    for k, (nx, ny) in enumerate(B.nests_of(i)):
        s = 1 if nx > 0 else -1
        sub = L.Mesh()
        amethyst_geode(sub, rnd, 13)
        o = sub.obj(f"GeodeNid{i}_{k}", c=c)
        o.location = (nx + s * 1, ny, -3.5)
        o.rotation_euler.z = 0 if s > 0 else math.pi


# ------------------------------------------------------------------ 9. Céleste
def dress9(i, c, rnd, n):
    B = _B()
    y0, y1 = B.biome_y(i)
    yc = (y0 + y1) / 2
    B.tpl("ruine_celeste", ruin_celestial)
    B.tpl("colonne_monumentale", monument_column)
    B.tpl("colonne_monumentale_b", monument_column, h=40)
    B.tpl("banc_nuages", cloud_bank)
    for x, y in spots(rnd, i, n(7), 58, 100):
        B.place("ruine_celeste", x, y, s=rnd.uniform(0.8, 1.2), rnd=rnd, c=c)
    # allée de colonnes monumentales le long du chemin (rythme croissant vers le palais)
    for k in range(6):
        y = y0 + 30 + k * 38
        for s in (-1, 1):
            x = s * rnd.uniform(44, 48)
            if clear_of(i, x, y, nest_r=18):
                B.place("colonne_monumentale" if k % 2 else "colonne_monumentale_b", x, y, s=0.9 + k * 0.06, rot=0, c=c)
    for x, y in spots(rnd, i, n(8), 50, 100):
        B.place("banc_nuages", x, y, s=rnd.uniform(0.6, 1.1), dz=-1.5, rnd=rnd, c=c)
    high_props(rnd, i, ["colonne_monumentale", "ruine_celeste"], n(24), c, 1.2, 2.0)
    # îles flottantes à cascades aériennes, plus grandes et plus hautes vers le fond du biome (montée en puissance)
    B.tpl("ile_grande", P.float_island, r=30, top=H("bcd9a4"), rock_=H("ece4ff"), crown=H("ffd84a"))  # CQ V10 : vert doux
    for k in range(n(8)):
        t = k / 7
        x = rnd.choice((-1, 1)) * rnd.uniform(70, 220)
        y = y0 + 20 + t * (BLEN_() - 40)
        L.inst(B.TPL["ile_grande"], (x, y, 60 + 50 * t + rnd.uniform(-8, 8)), rnd.uniform(0, 6), 0.7 + 0.6 * t, c)
    # entrée : anneau d'or suspendu au-dessus du passage (z 46 à 74) entre deux colonnes
    m = L.Mesh()
    gm = L.mat_vc("Or", 0.25, 0, 0.9)
    m.torus((0, 6, 60), 14, 1.4, H("ffcf4a"), 48, 6, gm, rot=RX(math.pi / 2))
    m.torus((0, 6, 60), 10, 0.5, H("fff0a0"), 40, 4, L.mat_emit("Halo", H("fff0a0"), 5, 0.8), rot=RX(math.pi / 2))
    for s in (-1, 1):
        sub = L.Mesh()
        monument_column(sub, rnd, 64)
        A._merge(m, sub, Matrix.Translation((s * 54, 6, 0)))
    o = m.obj(f"PorteSolaire{i}", c=c)
    o.location = (0, y0, 0)
    L.point((0, y0 + 6, 60), 8000, H("ffe7a0"), 14, c)
    # nids : plateformes de marbre cerclées d'or sur un coussin de nuages
    for k, (nx, ny) in enumerate(B.nests_of(i)):
        m = L.Mesh()
        m.cyl((0, 0, -0.6), (0, 0, 0.2), 12, 12.5, H("f2ead8"), 20)
        m.torus((0, 0, 0.25), 12.2, 0.4, H("ffcf4a"), 40, 4, gm)
        for j in range(5):
            a = j / 5 * math.tau
            m.ico((math.cos(a) * 14, math.sin(a) * 14, 0), rnd.uniform(3, 4.5), (1, 1, 1), 1, (1.4, 1.1, 0.5), 0.15, j)
        o = m.obj(f"SocleNid{i}_{k}", c=c)
        o.location = (nx, ny, 0)


DRESS = {4: dress4, 5: dress5, 6: dress6, 7: dress7, 8: dress8, 9: dress9}
