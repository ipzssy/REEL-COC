# Décors originaux à facettes (style du jeu) : arbres, rochers, cristaux, ruines, structures élémentaires.
# Chaque fonction construit un modèle à l'origine (sol = z 0) dans un Mesh de lib9.
import math, random
from mathutils import Vector as V, Matrix
from lib9 import Mesh, mat_vc, mat_emit, mat_water, mat_lava, shade, lerp3, hexc

def leafy(m, at, r, col, rnd, n=4, sq=0.85):
    for k in range(n):
        a = rnd.uniform(0, math.tau)
        d = r * rnd.uniform(0.2, 0.6)
        c = shade(col, rnd.uniform(0.82, 1.15))
        m.ico(V(at) + V((math.cos(a) * d, math.sin(a) * d, rnd.uniform(-0.2, 0.5) * r)), r * rnd.uniform(0.55, 0.8), c, 1, (1, 1, sq), 0.15, rnd.randint(0, 999))

def tree_round(m, rnd, h=14, crown=(0.25, 0.62, 0.18), trunk=(0.35, 0.22, 0.12), r=6.0, blossoms=None):
    top = V((rnd.uniform(-1, 1), rnd.uniform(-1, 1), h))
    m.cyl((0, 0, 0), top, 1.1, 0.55, trunk, 6)
    for k in range(3):  # branches
        a = k / 3 * math.tau + rnd.uniform(0, 1)
        b = top * 0.7 + V((math.cos(a) * r * 0.5, math.sin(a) * r * 0.5, r * 0.25))
        m.cyl(top * 0.62, b, 0.45, 0.25, trunk, 5)
        leafy(m, b, r * 0.65, crown, rnd, 2)
    leafy(m, top + V((0, 0, r * 0.3)), r, crown, rnd, 4)
    if blossoms:
        for k in range(10):
            a = rnd.uniform(0, math.tau)
            p = top + V((math.cos(a) * r * 0.9, math.sin(a) * r * 0.9, rnd.uniform(-r * 0.3, r * 0.8)))
            m.ico(p, r * 0.16, blossoms, 0, (1, 1, 1), 0.1)

def tree_pine(m, rnd, h=22, col=(0.06, 0.28, 0.16), snow=None, trunk=(0.25, 0.15, 0.08)):
    m.cyl((0, 0, 0), (0, 0, h * 0.3), 0.9, 0.7, trunk, 6)
    layers = 5
    for i in range(layers):
        z = h * (0.2 + i * 0.16)
        r = (h * 0.32) * (1 - i / (layers + 0.6))
        m.cyl((0, 0, z), (0, 0, z + h * 0.26), r, 0.2, shade(col, 1 + i * 0.05), 7)
        if snow:
            m.cyl((0, 0, z + h * 0.13), (0, 0, z + h * 0.24), r * 0.55, 0.1, snow, 7)

def tree_giant(m, rnd, h=46, bark=(0.32, 0.2, 0.12), crown=(0.12, 0.45, 0.14), moss=(0.2, 0.5, 0.15), vines=True):
    """Arbre ancestral : tronc énorme, racines en arc, couronne étagée, lianes."""
    top = V((0, 0, h))
    m.cyl((0, 0, -1), top, 5.2, 2.6, bark, 8)
    for k in range(7):
        a = k / 7 * math.tau + rnd.uniform(-0.2, 0.2)
        far = V((math.cos(a) * 11, math.sin(a) * 11, -0.5))
        mid = V((math.cos(a) * 6, math.sin(a) * 6, 4.5))
        m.cyl(far, mid, 0.9, 1.8, bark, 6)
        m.cyl(mid, V((math.cos(a) * 2, math.sin(a) * 2, 9)), 1.8, 2.2, bark, 6)
    for k in range(5):
        a = k / 5 * math.tau + 0.4
        b = V((math.cos(a) * 13, math.sin(a) * 13, h * 0.78 + rnd.uniform(-3, 4)))
        m.cyl(V((0, 0, h * 0.62)), b, 1.3, 0.6, bark, 6)
        leafy(m, b, 9, crown, rnd, 3, 0.65)
        if vines:
            for j in range(2):
                p = b + V((rnd.uniform(-4, 4), rnd.uniform(-4, 4), -3))
                m.cyl(p, p - V((0, 0, rnd.uniform(9, 17))), 0.18, 0.12, moss, 4)
    leafy(m, top + V((0, 0, 5)), 13, crown, rnd, 5, 0.6)
    leafy(m, top + V((0, 0, 13)), 8, shade(crown, 1.15), rnd, 3, 0.7)

def tree_dead(m, rnd, h=16, col=(0.18, 0.14, 0.16), glow=None):
    p0 = V((0, 0, 0))
    pts = [p0]
    for i in range(4):
        pts.append(pts[-1] + V((rnd.uniform(-1.5, 1.5), rnd.uniform(-1.5, 1.5), h / 4)))
    m.tube(pts, 1.2, col, 5)
    for k in range(5):
        base = pts[rnd.randint(1, 3)]
        a = rnd.uniform(0, math.tau)
        tip = base + V((math.cos(a) * h * 0.35, math.sin(a) * h * 0.35, rnd.uniform(1, h * 0.3)))
        mid = base.lerp(tip, 0.5) + V((0, 0, 1.5))
        m.tube([base, mid, tip], 0.45, col, 4)
        if glow and rnd.random() < 0.6:
            m.ico(tip, 0.6, glow, 0, mat=mat_emit("Lueur", glow, 8))

def mushroom(m, rnd, h=6, cap=(0.85, 0.12, 0.15), stem=(0.95, 0.9, 0.8), spots=(1, 1, 1), glow=None, r=None):
    r = r or h * 0.75
    m.cyl((0, 0, 0), (0, 0, h), h * 0.16, h * 0.12, stem, 7)
    gm = mat_emit("Champi", glow, 6) if glow else None
    m.ico((0, 0, h), r, cap, 1, (1, 1, 0.48), 0.05, mat=gm)
    for k in range(6):
        a = rnd.uniform(0, math.tau)
        m.ico((math.cos(a) * r * 0.55, math.sin(a) * r * 0.55, h + r * 0.32), r * 0.13, spots, 0, mat=gm and mat_emit("Spot", spots, 4))

def cactus(m, rnd, h=12, col=(0.22, 0.5, 0.2), flower=(1.0, 0.35, 0.55)):
    m.cyl((0, 0, 0), (0, 0, h), 1.4, 1.1, col, 8)
    m.ico((0, 0, h), 1.15, col, 1, (1, 1, 0.8))
    for s in (-1, 1):
        z = h * rnd.uniform(0.35, 0.6)
        e = V((s * 3.2, 0, z))
        m.cyl((0, 0, z), e, 0.75, 0.75, col, 6)
        m.cyl(e, e + V((0, 0, h * 0.35)), 0.85, 0.7, col, 6)
        m.ico(e + V((0, 0, h * 0.35)), 0.72, flower if rnd.random() < 0.5 else col, 1)
    m.ico((0, 0, h + 1.0), 0.6, flower, 0)

def rock(m, rnd, r=5, col=(0.5, 0.48, 0.5), sq=0.7, moss=None, n=3):
    for k in range(n):
        a = rnd.uniform(0, math.tau)
        d = r * 0.45 * (k > 0)
        m.ico((math.cos(a) * d, math.sin(a) * d, r * 0.2), r * rnd.uniform(0.6, 1.0), shade(col, rnd.uniform(0.85, 1.1)), 1, (1, rnd.uniform(0.8, 1.1), sq), 0.25, rnd.randint(0, 999))
    if moss:
        m.ico((0, 0, r * 0.6), r * 0.6, moss, 1, (1, 1, 0.3), 0.2)

def crystal_cluster(m, rnd, h=14, col=(0.4, 0.8, 1.0), base=(0.3, 0.3, 0.4), glow=5.0, n=7, tones=None):
    # CQ V10 : tones = verre à facettes multicolore (classe « verre » à l'export : couleurs par sommet + Glass)
    gm = mat_emit("Cristal", col, glow, 0.85) if glow else mat_vc("VerreVC" if tones else "Verre", 0.05, 0, 0, 0.8, 1.0)
    m.ico((0, 0, 0), h * 0.22, base, 1, (1, 1, 0.45))
    for k in range(n):
        a = k / n * math.tau + rnd.uniform(-0.3, 0.3)
        lean = 0 if k == 0 else rnd.uniform(0.25, 0.6)
        hh = h * (1.0 if k == 0 else rnd.uniform(0.35, 0.75))
        tip = V((math.cos(a) * lean * hh, math.sin(a) * lean * hh, hh))
        cc = rnd.choice(tones) if tones else shade(col, rnd.uniform(0.8, 1.2))
        nn = rnd.choice((5, 6, 7)) if tones else 6
        m.shard((math.cos(a) * h * 0.06 * (k > 0), math.sin(a) * h * 0.06 * (k > 0), 0), tip, h * (0.12 if k == 0 else 0.08) * (rnd.uniform(0.8, 1.25) if tones else 1), cc, nn, gm, rnd.uniform(0, 1))

def column(m, rnd, h=16, col=(0.85, 0.78, 0.62), broken=False, gold=None):
    hh = h * (rnd.uniform(0.4, 0.75) if broken else 1)
    m.cyl((0, 0, 0), (0, 0, 1.2), 2.4, 2.4, shade(col, 0.9), 8)
    m.cyl((0, 0, 1.2), (0, 0, hh), 1.6, 1.45, col, 10)
    if not broken:
        m.cyl((0, 0, hh), (0, 0, hh + 1.3), 2.5, 2.5, gold or shade(col, 0.9), 8)
    else:
        for k in range(3):
            m.ico((rnd.uniform(-4, 4), rnd.uniform(-4, 4), 0.6), 1.2, col, 0, (1.2, 1, 0.6))

def arch(m, rnd, span=26, h=24, col=(0.82, 0.62, 0.4), thick=4.5, keystone=None, n=14, glow=None):
    """Arche en blocs (grès, glace, temple, rune...)."""
    R = span / 2
    for i in range(n):
        a0, a1 = math.pi * i / n, math.pi * (i + 1) / n
        p0 = V((math.cos(a0) * R, 0, math.sin(a0) * (h - R * 0.4) + R * 0.4 * (1 if True else 0)))
        p1 = V((math.cos(a1) * R, 0, math.sin(a1) * (h - R * 0.4) + R * 0.4))
        c = shade(col, 0.9 + 0.2 * ((i * 7) % 3) / 2)
        m.cyl(p0, p1, thick * 0.55, thick * 0.55, c, 4)
    for s in (-1, 1):
        m.box((s * R, 0, R * 0.2), (thick, thick, R * 0.45 + 1), shade(col, 0.85))
        m.box((s * R, 0, 0.6), (thick + 2, thick + 2, 1.4), shade(col, 0.7))
    if keystone:
        m.box((0, 0, h + 0.4), (thick * 0.9, thick * 1.2, thick), keystone, mat=mat_emit("Clef", keystone, 5) if glow else None)

def ribcage(m, rnd, L_=30, col=(0.93, 0.9, 0.8)):
    m.tube([V((0, -L_ / 2, 1)), V((0, 0, 3)), V((0, L_ / 2, 1.5))], 1.1, col, 6)
    for i in range(7):
        y = -L_ / 2 + 3 + i * (L_ - 6) / 6
        hh = 10 + 5 * math.sin(i / 6 * math.pi)
        for s in (-1, 1):
            m.tube([V((0, y, 2.5)), V((s * hh * 0.55, y, hh * 0.75)), V((s * hh * 0.5, y + 1, hh * 1.05)), V((s * hh * 0.2, y + 2, hh * 1.25))], 0.7, col, 5)
    m.ico((0, L_ / 2 + 3, 3), 4, col, 1, (1, 1.4, 0.8))  # crâne
    m.shard((2, L_ / 2 + 5, 5), (4, L_ / 2 + 9, 11), 0.7, col)
    m.shard((-2, L_ / 2 + 5, 5), (-4, L_ / 2 + 9, 11), 0.7, col)

def pylon(m, rnd, h=34, metal=(0.35, 0.37, 0.45), glow=(0.35, 0.8, 1.0)):
    gm = mat_emit("Arc", glow, 14)
    for s in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
        m.cyl((s[0] * 4, s[1] * 4, 0), (s[0] * 1, s[1] * 1, h), 0.45, 0.35, metal, 4)
    for k in range(5):
        z = h * k / 5
        w = 4 - 3 * k / 5
        for a, b in (((-w, -w), (w, w)), ((w, -w), (-w, w))):
            m.cyl((a[0], a[1], z), (b[0], b[1], z + h / 5), 0.2, 0.2, metal, 4)
    m.box((0, 0, h * 0.75), (11, 0.8, 0.8), metal)
    for s in (-1, 1):
        m.cyl((s * 5.5, 0, h * 0.75), (s * 5.5, 0, h * 0.75 - 2.5), 0.5, 0.5, (0.9, 0.9, 0.9), 6)
    m.ico((0, 0, h + 2), 2.2, glow, 1, mat=gm)
    m.torus((0, 0, h + 2), 3.4, 0.25, glow, 18, 4, gm)

def lightning(m, rnd, a, b, glow=(0.6, 0.9, 1.0), r=0.32, jag=3.0, n=9):
    a, b = V(a), V(b)
    pts = [a.lerp(b, i / (n - 1)) + (V((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-1, 1))) * jag if 0 < i < n - 1 else V()) for i in range(n)]
    m.tube(pts, r, glow, 4, mat_emit("Eclair", glow, 22))

def cloud(m, rnd, r=12, col=(0.97, 0.97, 1.0), n=7, flat=0.55):
    for k in range(n):
        a = rnd.uniform(0, math.tau)
        d = r * rnd.uniform(0.0, 0.9)
        m.ico((math.cos(a) * d, math.sin(a) * d * 0.6, rnd.uniform(0, r * 0.35)), r * rnd.uniform(0.45, 0.75), shade(col, rnd.uniform(0.92, 1.03)), 1, (1, 1, flat), 0.1, rnd.randint(0, 99))

def float_island(m, rnd, r=22, top=(0.3, 0.65, 0.2), rock_=(0.45, 0.38, 0.4), trees=True, fall=True, crown=(0.95, 0.6, 0.8)):
    m.cyl((0, 0, -r * 1.3), (0, 0, 0), 1.5, r, rock_, 9)
    for k in range(5):
        a = rnd.uniform(0, math.tau)
        m.shard((math.cos(a) * r * 0.5, math.sin(a) * r * 0.5, -r * 0.2), (math.cos(a) * r * 0.25, math.sin(a) * r * 0.25, -r * rnd.uniform(0.9, 1.5)), r * 0.2, shade(rock_, 0.85), 5)
    m.cyl((0, 0, 0), (0, 0, 2), r * 1.02, r * 0.97, top, 12)
    if trees:
        for k in range(3):
            a = k / 3 * math.tau + rnd.uniform(0, 1)
            sub = Mesh.__new__(Mesh)
            p = V((math.cos(a) * r * 0.5, math.sin(a) * r * 0.5, 2))
            m.cyl(p, p + V((0, 0, 7)), 0.7, 0.4, (0.35, 0.22, 0.14), 5)
            leafy(m, p + V((0, 0, 9)), 4.5, crown if k % 2 else top, rnd, 3)
    if fall:
        a = rnd.uniform(0, math.tau)
        p = V((math.cos(a) * r * 0.95, math.sin(a) * r * 0.95, 1.5))
        wm = mat_water("Chute", (0.55, 0.85, 1.0), emit=0.6)
        m.box(p + V((0, 0, -r * 1.5)), (7, 2.5, r * 3), (0.6, 0.85, 1.0), math.atan2(p.y, p.x) + math.pi / 2, wm)  # CQ V10 : rideau plus large
        for k in range(4):
            m.ico(p + V((rnd.uniform(-2.5, 2.5), rnd.uniform(-1, 1), 0.6)), rnd.uniform(1.2, 2.0), (1, 1, 1), 1, (1, 1, 0.6), 0.2, k)

def waterfall(m, rnd, h=40, w=12, col=(0.55, 0.85, 1.0)):
    """Cascade : rideau d'eau en marches + écume + bassin."""
    wm = mat_water("Cascade", col, emit=0.5)
    steps = 5
    for i in range(steps):
        z0 = h * (1 - i / steps)
        z1 = h * (1 - (i + 1) / steps)
        m.box((0, -i * 1.2, (z0 + z1) / 2), (w * (1 - i * 0.03), 1.2, z0 - z1 + 0.4), col, 0, wm)
    foam = mat_emit("Ecume", (0.95, 0.98, 1.0), 2.2, 0.85)
    for k in range(9):
        m.ico((rnd.uniform(-w / 2, w / 2), -steps * 1.2 - rnd.uniform(0, 4), rnd.uniform(0, 2)), rnd.uniform(1.4, 2.6), (1, 1, 1), 1, (1, 1, 0.6), 0.2, k, foam)
    m.disc((0, -steps * 1.2 - 9, 0.15), w * 0.9, col, 20, wm)

def monolith(m, rnd, h=24, col=(0.12, 0.08, 0.16), rune=(0.85, 0.2, 1.0)):
    gm = mat_emit("Rune", rune, 10)
    m.cyl((0, 0, 0), (0, 0, h), 3.4, 1.6, col, 4)
    m.shard((0, 0, h - 1), (0, 0, h + 5), 1.6, col, 4)
    for k in range(5):
        z = h * (0.15 + k * 0.15)
        m.box((0, -2.65 + z * 0.05, z), (1.6 - z * 0.02, 0.3, 0.5), rune, mat=gm)
    m.torus((0, 0, h * 0.55), 6, 0.2, rune, 20, 4, gm)

def fragment(m, rnd, r=6, col=(0.1, 0.07, 0.16), edge=(0.65, 0.25, 1.0)):
    m.ico((0, 0, 0), r, col, 1, (1, 1, 0.55), 0.35, rnd.randint(0, 99))
    m.shard((0, 0, -r * 0.2), (rnd.uniform(-1, 1), rnd.uniform(-1, 1), -r * 1.8), r * 0.5, col, 5)
    gm = mat_emit("Faille", edge, 9)
    for k in range(3):
        a = rnd.uniform(0, math.tau)
        m.shard((math.cos(a) * r * 0.4, math.sin(a) * r * 0.4, r * 0.3), (math.cos(a) * r * 0.5, math.sin(a) * r * 0.5, r * 1.1), r * 0.12, edge, 4, gm)

def volcano(m, rnd, r=60, h=55, col=(0.16, 0.11, 0.1), lava=True):
    m.cyl((0, 0, 0), (0, 0, h), r, r * 0.28, col, 14)
    for k in range(10):
        a = k / 10 * math.tau
        m.cyl((math.cos(a) * r * 0.85, math.sin(a) * r * 0.85, 0), (math.cos(a) * r * 0.3, math.sin(a) * r * 0.3, h * rnd.uniform(0.55, 0.9)), r * 0.25, r * 0.08, shade(col, rnd.uniform(0.8, 1.2)), 6)
    if lava:
        lm = mat_lava()
        m.cyl((0, 0, h - 0.5), (0, 0, h + 0.3), r * 0.25, r * 0.25, (1, 0.4, 0.1), 12, lm)
        for k in range(4):
            a = rnd.uniform(0, math.tau)
            pts = [V((math.cos(a) * r * 0.26, math.sin(a) * r * 0.26, h)), V((math.cos(a) * r * 0.55, math.sin(a) * r * 0.55, h * 0.55)), V((math.cos(a + 0.2) * r * 0.95, math.sin(a + 0.2) * r * 0.95, 0.5))]
            m.tube(pts, 2.6, (1, 0.4, 0.1), 5, lm)
        smoke = mat_vc("Fumee", 1.0)
        for k in range(7):
            m.ico((rnd.uniform(-6, 6), rnd.uniform(-6, 6), h + 8 + k * 7), 7 + k * 1.5, (0.25, 0.22, 0.24), 1, (1, 1, 0.7), 0.2, k, smoke)

def basalt(m, rnd, n=9, col=(0.13, 0.12, 0.14), lava=(1.0, 0.35, 0.05)):
    for k in range(n):
        a = rnd.uniform(0, math.tau)
        d = rnd.uniform(0, 5)
        h = rnd.uniform(3, 14)
        p = V((math.cos(a) * d, math.sin(a) * d, 0))
        m.cyl(p, p + V((0, 0, h)), 1.6, 1.6, shade(col, rnd.uniform(0.8, 1.2)), 6)
        if rnd.random() < 0.15:
            m.cyl(p + V((0, 0, h)), p + V((0, 0, h + 0.3)), 1.3, 1.3, lava, 6, mat_lava())

def nest(m, rnd, r=6, twig=(0.45, 0.3, 0.16), egg=(0.7, 0.4, 1.0), eggs=3, glow=True):
    for k in range(26):
        a = k / 26 * math.tau
        p = V((math.cos(a) * r, math.sin(a) * r, 0.8 + 0.5 * math.sin(k * 3.1)))
        q = V((math.cos(a + 0.9) * r * 0.95, math.sin(a + 0.9) * r * 0.95, 0.6 + rnd.uniform(0, 1.4)))
        m.cyl(p, q, 0.32, 0.25, shade(twig, rnd.uniform(0.8, 1.2)), 4)
    m.disc((0, 0, 0.3), r * 0.92, shade(twig, 0.7), 16)
    for k in range(eggs):
        a = k / max(eggs, 1) * math.tau
        d = 0 if eggs == 1 else r * 0.38
        gm = mat_vc("OeufBrillant", 0.25, 1.2 if glow else 0, 0, 0.5, 0.6)
        m.ico((math.cos(a) * d, math.sin(a) * d, 2.6), 2.2, egg, 2, (0.82, 0.82, 1.1), 0.02, k, gm)

def lantern(m, rnd, h=9, metal=(0.12, 0.1, 0.14), light=(1.0, 0.75, 0.35)):
    m.cyl((0, 0, 0), (0, 0, h), 0.35, 0.3, metal, 6)
    m.box((0, 0, h + 0.9), (1.6, 1.6, 2), light, mat=mat_emit("Lanterne", light, 10))
    m.cyl((0, 0, h + 1.9), (0, 0, h + 3), 1.3, 0.1, metal, 4)

def banner(m, rnd, h=16, pole=(0.85, 0.65, 0.2), cloth=(0.45, 0.2, 0.75), trim=(1.0, 0.78, 0.25)):
    m.cyl((0, 0, 0), (0, 0, h), 0.35, 0.3, pole, 6)
    m.ico((0, 0, h + 0.5), 0.7, pole, 1)
    m.box((1.9, 0, h - 4.5), (3.6, 0.2, 8), cloth)
    m.box((1.9, 0, h - 8.6), (3.6, 0.25, 0.5), trim)
    m.shard((1.0, 0, h - 8.6), (1.0, 0, h - 10.5), 0.9, cloth, 3)
    m.shard((2.8, 0, h - 8.6), (2.8, 0, h - 10.5), 0.9, cloth, 3)

def flower_patch(m, rnd, cols):
    for k in range(7):
        a = rnd.uniform(0, math.tau)
        d = rnd.uniform(0, 2.2)
        p = V((math.cos(a) * d, math.sin(a) * d, 0))
        m.cyl(p, p + V((0, 0, 1.2)), 0.08, 0.08, (0.2, 0.5, 0.15), 3)
        m.ico(p + V((0, 0, 1.3)), 0.38, rnd.choice(cols), 0)

def grass_tuft(m, rnd, col=(0.25, 0.6, 0.15), h=2.0):
    for k in range(5):
        a = k / 5 * math.tau + rnd.uniform(0, 1)
        b = V((math.cos(a) * 0.4, math.sin(a) * 0.4, 0))
        m.shard(b, b + V((math.cos(a) * 0.7, math.sin(a) * 0.7, h * rnd.uniform(0.7, 1.2))), 0.22, shade(col, rnd.uniform(0.85, 1.2)), 3)

def pebble(m, rnd, col=(0.5, 0.5, 0.52), r=0.9):
    m.ico((0, 0, 0.1), r, shade(col, rnd.uniform(0.8, 1.15)), 0, (1, 0.8, 0.5), 0.3, rnd.randint(0, 99))

def reeds(m, rnd, col=(0.35, 0.45, 0.18), top=(0.35, 0.2, 0.1)):
    for k in range(6):
        p = V((rnd.uniform(-1, 1), rnd.uniform(-1, 1), 0))
        h = rnd.uniform(3, 6)
        m.cyl(p, p + V((rnd.uniform(-0.4, 0.4), rnd.uniform(-0.4, 0.4), h)), 0.1, 0.08, col, 3)
        if k % 2 == 0:
            m.cyl(p + V((0, 0, h - 1.2)), p + V((0, 0, h)), 0.25, 0.22, top, 5)

def snowman(m, rnd, scarf=(0.85, 0.1, 0.12)):
    w = (0.96, 0.97, 1.0)
    m.ico((0, 0, 3), 3.2, w, 2)
    m.ico((0, 0, 7.3), 2.3, w, 2)
    m.ico((0, 0, 10.4), 1.6, w, 2)
    m.cyl((0, -1.5, 10.5), (0, -3.4, 10.3), 0.3, 0.02, (1, 0.45, 0.05), 6)
    m.torus((0, 0, 9.1), 1.7, 0.45, scarf, 14, 5)
    m.cyl((0, 0, 11.6), (0, 0, 13.4), 1.3, 1.2, (0.05, 0.05, 0.06), 10)
    m.cyl((0, 0, 11.6), (0, 0, 11.9), 2.1, 2.1, (0.05, 0.05, 0.06), 12)
    for s in (-1, 1):
        m.tube([V((s * 2, 0, 7.5)), V((s * 4, 0, 9)), V((s * 5, 0, 10.5))], 0.2, (0.3, 0.2, 0.1), 4)

def gift(m, rnd, size=3.0, col=(0.85, 0.12, 0.15), ribbon=(1.0, 0.8, 0.2)):
    m.box((0, 0, size / 2), (size, size, size), col)
    m.box((0, 0, size / 2 + 0.01), (size * 1.02, size * 0.22, size * 1.02), ribbon)
    m.box((0, 0, size / 2 + 0.02), (size * 0.22, size * 1.02, size * 1.02), ribbon)
    m.torus((0, 0, size + 0.4), size * 0.25, 0.15, ribbon, 10, 4, rot=Matrix.Rotation(math.pi / 2, 3, "X"))

def xmas_tree(m, rnd, h=60, col=(0.05, 0.3, 0.14), snow=(0.95, 0.97, 1.0)):
    tree_pine(m, rnd, h, col, snow)
    cols = [(1, 0.2, 0.2), (1, 0.85, 0.2), (0.3, 0.6, 1.0), (0.9, 0.3, 1.0)]
    for k in range(120):
        t = rnd.uniform(0.18, 0.92)
        z = h * t
        r = h * 0.33 * (1 - (t - 0.18) / 0.85) + 0.6
        a = rnd.uniform(0, math.tau)
        c = rnd.choice(cols)
        m.ico((math.cos(a) * r, math.sin(a) * r, z), 0.55 if k % 3 else 0.9, c, 0, mat=mat_emit("Guirlande", c, 9) if k % 2 else None)
    star = mat_emit("Etoile", (1, 0.85, 0.35), 14)
    for k in range(5):
        a = k / 5 * math.tau + math.pi / 2
        m.shard((0, 0, h + 3), (math.cos(a) * 3.4, 0, h + 3 + math.sin(a) * 3.4), 0.9, (1, 0.85, 0.3), 4, star)
    m.ico((0, 0, h + 3), 1.4, (1, 0.85, 0.3), 1, mat=star)

def candy_cane(m, rnd, h=8):
    pts = [V((0, 0, 0)), V((0, 0, h)), V((0.8, 0, h + 1.3)), V((2.0, 0, h + 1.1)), V((2.4, 0, h - 0.2))]
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        for k in range(4):
            m.cyl(a.lerp(b, k / 4), a.lerp(b, (k + 1) / 4), 0.45, 0.45, (0.9, 0.1, 0.12) if (i * 4 + k) % 2 else (0.98, 0.98, 0.98), 8)

def string_lights(m, rnd, a, b, sag=3, n=14, cols=None):
    cols = cols or [(1, 0.25, 0.2), (1, 0.85, 0.25), (0.35, 0.7, 1.0), (0.4, 1.0, 0.45)]
    a, b = V(a), V(b)
    prev = a
    for i in range(1, n + 1):
        t = i / n
        p = a.lerp(b, t) - V((0, 0, sag * 4 * t * (1 - t)))
        m.cyl(prev, p, 0.06, 0.06, (0.08, 0.1, 0.08), 3)
        c = cols[i % len(cols)]
        m.ico(p - V((0, 0, 0.35)), 0.3, c, 0, mat=mat_emit("Ampoule", c, 12))
        prev = p
