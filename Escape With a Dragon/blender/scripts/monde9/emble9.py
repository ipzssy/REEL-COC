# Structures emblématiques des 12 biomes (V2) et seuils de transition tous différents.
# Chaque structure est construite face à -y (vers le chemin après rotation) puis posée dans une clairière creusée
# dans la falaise (zones EMBLEM de biomes9). Aucune ne touche le chemin central (|x| < 36) ni les nids.
import math, random, bpy
from mathutils import Vector as V, Matrix
import lib9 as L
import props9 as P
import archi9 as A
from lib9 import shade, hexc as H

RX = lambda a: Matrix.Rotation(a, 3, "X")

def put(m, name, at, rot, c):
    o = m.obj(name, c=c)
    o.location = V(at)
    o.rotation_euler = (0, 0, rot)
    return o

def lights(pts, energy, col, c, r=4):
    for p in pts:
        L.point(p, energy, col, r, c)

# ---------------------------------------------------------------- 1. Prairie : Sanctuaire des Saisons
def e1(at, rot, c, rnd):
    m = L.Mesh()
    pond = A.mat_pool(H("4ab8ff"))
    m.disc((0, -6, 0.25), 26, H("4ab8ff"), 32, pond)
    for k in range(26):
        a = k / 26 * math.tau
        m.ico((math.cos(a) * 27, -6 + math.sin(a) * 27, 0.5), rnd.uniform(1.4, 2.6), shade(H("b8afc4"), rnd.uniform(0.85, 1.1)), 1, (1.2, 1, 0.6), 0.2, k)
    # pavillon des saisons : 8 colonnes, coupole rose, cloche
    for k in range(8):
        a = k / 8 * math.tau
        p = V((math.cos(a) * 9, 14 + math.sin(a) * 9, 0))
        m.cyl(p + V((0, 0, 2)), p + V((0, 0, 15)), 0.9, 0.8, H("f4eee6"), 10)
        m.box(p + V((0, 0, 1.4)), (2.4, 2.4, 1.0), H("d9cfe0"))
        m.box(p + V((0, 0, 15.4)), (2.2, 2.2, 0.9), H("ffd84a"))
    m.cyl((0, 14, 0), (0, 14, 2), 12, 12.5, H("e6dced"), 20)
    for k in range(4):
        m.box((0, 14 - 12.5 - k * 1.4, 0.4 + k * 0.45), (8, 1.6, 0.9), H("e6dced"))
    m.cyl((0, 14, 15.8), (0, 14, 17.4), 11, 11.4, H("ffd84a"), 20)
    m.ico((0, 14, 17), 10.5, H("ff9ccf"), 2, (1, 1, 0.62))
    m.cyl((0, 14, 23), (0, 14, 29), 0.5, 0.1, H("ffd84a"), 6)
    m.ico((0, 14, 29.6), 1.2, H("ffe7a0"), 1, mat=L.mat_emit("Etoile", H("ffe7a0"), 8))
    m.ico((0, 14, 12.5), 1.4, H("ffd84a"), 1, (1, 1, 1.3), mat=L.mat_vc("Or", 0.25, 0, 0.9))
    # pont de pierre à une arche au-dessus du ruisseau de sortie
    sub = L.Mesh()
    A.bridge(sub, rnd, length=22, width=7, h=4.5, stone=H("cfc6d6"), arches=1)
    A._merge(m, sub, Matrix.Translation((-30, -6, 0)) @ Matrix.Rotation(math.pi / 2, 4, "Z"))
    # massifs de fleurs et cerisiers
    for k in range(14):
        a = rnd.uniform(0, math.tau)
        r = rnd.uniform(30, 40)
        for j in range(6):
            m.ico((math.cos(a) * r + rnd.uniform(-2, 2), -6 + math.sin(a) * r + rnd.uniform(-2, 2), 0.6), rnd.uniform(0.5, 0.9), rnd.choice([H("ff6fae"), H("ffd84a"), H("ffffff"), H("b88aff"), H("ff8a5a")]), 0)
    for k, (x, y) in enumerate(((20, 30), (-22, 26), (28, -24), (-14, 38))):
        sub = L.Mesh()
        A.tree_rich(sub, rnd, h=12 + k, crown=H("f7a6d4"), blossoms=H("ffe0f2"), r=8)
        A._merge(m, sub, Matrix.Translation((x, y, 0)))
    o = put(m, "Sanctuaire", at, rot, c)
    lights([o.matrix_world @ V((0, 14, 12))], 3000, H("ffd6ee"), c, 6)

# ---------------------------------------------------------------- 2. Forêt : Arbre-Mère
def e2(at, rot, c, rnd):
    m = L.Mesh()
    bark, moss = H("6a4a30"), H("4f8a35")
    # tronc colossal en couches tordues, porte creuse lumineuse
    for k in range(14):
        z0, z1 = k * 6, (k + 1) * 6
        tw = k * 0.18
        r0, r1 = 15 - k * 0.6, 15 - (k + 1) * 0.6
        m.cyl((math.sin(tw) * 2, math.cos(tw) * 1.5, z0), (math.sin(tw + 0.18) * 2, math.cos(tw + 0.18) * 1.5, z1), r0, r1, shade(bark, 0.88 + 0.1 * (k % 2)), 11)
    for k in range(10):  # racines-arches
        a = k / 10 * math.tau + 0.15
        p0 = V((math.cos(a) * 32, math.sin(a) * 32, -1))
        p1 = V((math.cos(a) * 22, math.sin(a) * 22, 9))
        p2 = V((math.cos(a) * 12, math.sin(a) * 12, 14))
        m.cyl(p0, p1, 1.6, 3.2, shade(bark, 0.9), 7)
        m.cyl(p1, p2, 3.2, 4.2, bark, 7)
        for j in range(3):
            m.ico(p1 + V((rnd.uniform(-2, 2), rnd.uniform(-2, 2), 3)), 1.6, shade(moss, rnd.uniform(0.9, 1.2)), 0, (1, 1, 0.5))
    m.box((0, -14.6, 9), (9, 2, 16), (0.03, 0.02, 0.02))
    A.ring_blocks(m, (0, -14.8, 15.5), 4.6, 1.2, 1.6, H("8a8a78"), 0, math.pi, 9, "y", rnd)
    for k in range(5):  # perron plein, la marche haute contre la porte (audit F83 : il montait à l'envers)
        h = 3.3 - k * 0.6
        m.box((0, -16 - k * 2.2, (h - 1) / 2), (10 + k * 0.6, 2.2, h + 1), shade(H("8a8a78"), rnd.uniform(0.85, 1.05)))
    m.box((0, -13.5, 9), (8, 0.6, 14), H("7dff9a"), 0, L.mat_emit("Seve", H("7dff9a"), 3, 0.85))
    # branches maîtresses et canopée étagée
    for k in range(7):
        a = k / 7 * math.tau
        b = V((math.cos(a) * 36, math.sin(a) * 36, 74 + rnd.uniform(-6, 8)))
        m.cyl(V((0, 0, 62)), b, 4, 1.6, bark, 7)
        for j in range(5):
            m.ico(b + V((rnd.uniform(-9, 9), rnd.uniform(-9, 9), rnd.uniform(-2, 8))), rnd.uniform(8, 12), shade(H("2f7a33"), rnd.uniform(0.85, 1.25)), 1, (1, 1, 0.7), 0.15, j + k * 9)
        for j in range(3):  # lianes et lanternes-fées
            p = b + V((rnd.uniform(-6, 6), rnd.uniform(-6, 6), -4))
            m.cyl(p, p - V((0, 0, rnd.uniform(18, 34))), 0.3, 0.2, moss, 4)
            m.ico(p - V((0, 0, rnd.uniform(10, 18))), 0.8, H("c8ff9a"), 1, mat=L.mat_emit("Fee", H("c8ff9a"), 10))
    for k in range(6):
        m.ico((rnd.uniform(-20, 20), rnd.uniform(-20, 20), 90 + rnd.uniform(0, 10)), 14, shade(H("3f8a33"), rnd.uniform(0.95, 1.25)), 1, (1, 1, 0.6), 0.15, k + 70)
    # ruines enlacées et champignons géants lumineux
    for k, (x, y, r) in enumerate(((-30, -18, 0.6), (32, -10, 2.4), (-26, 22, 1.2))):
        sub = L.Mesh()
        A.ruin_wall(sub, rnd, 16, 11, H("9a9a86"), moss)
        A._merge(m, sub, Matrix.Translation((x, y, 0)) @ Matrix.Rotation(r, 4, "Z"))
    for k, (x, y, h) in enumerate(((-22, -28, 13), (24, -26, 9), (36, 14, 16))):
        m.cyl((x, y, 0), (x, y, h), 1.6, 1.2, H("e6f5ea"), 8)
        m.ico((x, y, h), h * 0.55, H("2fe0c8"), 1, (1, 1, 0.42), mat=L.mat_vc("ChampiLumi", 0.5, 1.8))
        for j in range(5):
            a = j / 5 * math.tau
            m.ico((x + math.cos(a) * h * 0.3, y + math.sin(a) * h * 0.3, h + h * 0.18), h * 0.06, (1, 1, 1), 0)
    o = put(m, "ArbreMere", at, rot, c)
    lights([o.matrix_world @ V((0, -18, 8)), o.matrix_world @ V((0, -30, 30))], 6000, H("7dff9a"), c, 8)

# ---------------------------------------------------------------- 3. Désert : Temple du Sphinx
def e3(at, rot, c, rnd):
    m = L.Mesh()
    sand, stone, gold = H("e3c58e"), H("d6ae72"), H("ffcf3a")
    for k in range(6):  # ziggourat
        s = 50 - k * 7
        m.box((0, 20, 2.5 + k * 5), (s, s * 0.8, 5), shade(stone, 0.9 + 0.08 * (k % 2)))
        for j in range(int(s / 3)):
            m.box((-s / 2 + 1.5 + j * 3, 20 - s * 0.4 - 0.2, 4.6 + k * 5), (2.6, 0.5, 0.6), shade(stone, 1.15))
    m.box((0, 20, 33), (12, 10, 6), shade(stone, 1.05))
    m.box((0, 20, 37), (14, 12, 1.6), gold, mat=L.mat_vc("Or", 0.25, 0, 0.9))
    m.ico((0, 20, 41), 2.4, gold, 1, mat=L.mat_emit("Soleil", gold, 8))
    for k in range(10):  # escalier monumental plein, du sol au sanctuaire (audit F83 : marches à l'envers, sans appui)
        h = 30.1 - k * 3
        m.box((0, 12.6 - k * 2.8, (h - 0.7) / 2), (12, 2.8, h + 0.7), shade(stone, 1.08))
    m.box((0, 14.9, 32.7), (4.4, 0.4, 5.2), (0.04, 0.03, 0.02))  # porte, contre le sanctuaire du sommet
    # colonnade d'accès + sphinx draconique gardien de l'entrée
    for s in (-1, 1):
        for k in range(5):
            x, y = s * 13, -12 - k * 8
            m.box((x, y, 0.6), (3.6, 3.6, 1.2), shade(stone, 0.85))
            m.cyl((x, y, 1.2), (x, y, 14), 1.4, 1.25, shade(sand, 1.05), 10)
            m.box((x, y, 14.6), (3.4, 3.4, 1.2), shade(stone, 1.1))
        m.box((s * 13, -28, 15.8), (3.6, 34, 1.4), shade(stone, 0.95))
        # sphinx
        sx, sy = s * 26, -40
        m.box((sx, sy, 3), (8, 18, 6), shade(stone, 1.0))
        for f in (-1, 1):
            m.box((sx + f * 2.6, sy - 9.5, 1.6), (2.6, 7, 3.2), shade(stone, 1.05))
        m.box((sx, sy - 6, 9), (6, 6, 8), shade(stone, 1.05))
        m.box((sx, sy - 8.6, 11), (4.6, 4.2, 5), shade(stone, 1.15))
        m.box((sx, sy - 6, 13.5), (7.2, 5.6, 1.4), H("3a6aff"))
        for k in range(4):
            m.box((sx, sy - 6 + (k - 1.5) * 1.4, 10), (7.4, 0.6, 6), H("3a6aff") if k % 2 else gold)
        m.box((sx, sy - 6, 14.8), (3, 3, 1.6), gold, 0, L.mat_vc("Or", 0.25, 0, 0.9))
        for f in (-1, 1):
            m.ico((sx + f * 1.4, sy - 10.8, 12), 0.5, H("ff4a2a"), 0, mat=L.mat_emit("OeilRouge", H("ff4a2a"), 10))
        m.cyl((sx, sy + 9, 2), (sx + s * 4, sy + 16, 1.5), 1.2, 0.5, shade(stone, 0.95), 6)
    # obélisques et dunes
    for x, y in ((-34, 10), (34, 10)):
        m.box((x, y, 1), (5, 5, 2), shade(stone, 0.8))
        m.cyl((x, y, 2), (x, y, 30), 2.2, 1.4, sand, 4)
        m.cyl((x, y, 30), (x, y, 34), 1.4, 0.1, gold, 4)
    for k in range(7):
        m.ico((rnd.uniform(-60, 60), rnd.uniform(30, 60), -3), rnd.uniform(10, 18), shade(H("efcf8e"), rnd.uniform(0.95, 1.08)), 2, (1.8, 1.1, 0.42), 0.05, k)
    o = put(m, "TempleSphinx", at, rot, c)
    lights([o.matrix_world @ V((0, 20, 44))], 9000, gold, c, 6)

# ---------------------------------------------------------------- 4. Marais : Sanctuaire englouti
def e4(at, rot, c, rnd):
    m = L.Mesh()
    # audit F81 : l'étang est posé par le jeu (Monde9.luau, etang), en eau translucide ; exporté, il devenait opaque
    stone, wood = H("6a7a6a"), H("6b5238")
    # temple englouti : base incliné, dôme effondré, colonnes penchées
    m.box((0, 14, 2), (30, 22, 6), shade(stone, 0.9), 0.05, None, (0.04, 0))
    for k in range(6):
        a = k / 6 * math.pi
        m.cyl((math.cos(a) * 11, 14 + math.sin(a) * 6, 4), (math.cos(a) * 11 + rnd.uniform(-1, 1), 14 + math.sin(a) * 6, 4 + rnd.uniform(10, 18)), 1.3, 1.2, shade(stone, rnd.uniform(0.9, 1.1)), 9)
    m.ico((4, 18, 16), 9, shade(stone, 1.0), 2, (1, 1, 0.6))
    m.box((4, 13, 16), (12, 12, 14), shade(stone, 1.0), 0.3)  # brèche (masque une partie du dôme)
    m.box((0, 2.6, 8), (5, 0.5, 7), H("b6ff5a"), 0, L.mat_emit("Rune", H("b6ff5a"), 4))
    # cabanes sur pilotis + passerelles
    for k, (x, y) in enumerate(((-26, -12), (24, -18), (-30, 22))):
        for sx in (-1, 1):
            for sy in (-1, 1):
                m.cyl((x + sx * 4, y + sy * 4, -1), (x + sx * 4, y + sy * 4, 7), 0.45, 0.4, wood, 5)
        m.box((x, y, 7.3), (10, 10, 0.6), shade(wood, 1.1))
        m.box((x, y, 10.2), (8, 8, 5.4), H("7a6a4a"))
        sub = L.Mesh()
        A.gable_roof(sub, rnd, 9, 9, 0, 4.2, H("5f7a3a"), 1.2)
        A._merge(m, sub, Matrix.Translation((x, y, 12.9)))
        m.box((x, y - 4.1, 10), (1.6, 0.4, 2.2), A.WARM, 0, A.win_mat())
        m.ico((x + 5, y - 5, 9), 0.6, H("b6ff5a"), 1, mat=L.mat_emit("Luciole", H("b6ff5a"), 9))
    for (a, b) in (((-26, -12), (0, 3)), ((24, -18), (0, 3)), ((-30, 22), (-10, 14))):
        a, b = V((*a, 6.5)), V((*b, 6.5))
        d = b - a
        for k in range(int(d.length / 2)):
            p = a + d * (k / max(1, int(d.length / 2)))
            m.box(p, (3.2, 1.6, 0.4), shade(wood, rnd.uniform(0.85, 1.15)), math.atan2(d.y, d.x) + math.pi / 2)
    # palétuviers tortueux (racines en arc)
    for k in range(6):
        x, y = rnd.uniform(-38, 38), rnd.uniform(-36, 36)
        if abs(x) < 14 and y > 0:
            continue
        top = V((x, y, rnd.uniform(14, 22)))
        for j in range(5):
            a = j / 5 * math.tau
            r0 = V((x + math.cos(a) * 6, y + math.sin(a) * 6, 0))
            m.cyl(r0, V((x + math.cos(a) * 2, y + math.sin(a) * 2, 6)), 0.5, 0.9, H("3a3028"), 5)
        m.cyl((x, y, 5), top, 1.1, 0.5, H("3a3028"), 6)
        for j in range(4):
            m.ico(top + V((rnd.uniform(-5, 5), rnd.uniform(-5, 5), rnd.uniform(0, 3))), rnd.uniform(3, 5), shade(H("4f6b2e"), rnd.uniform(0.85, 1.2)), 1, (1, 1, 0.55))
            p = top + V((rnd.uniform(-5, 5), rnd.uniform(-5, 5), -1))
            m.cyl(p, p - V((0, 0, rnd.uniform(5, 9))), 0.18, 0.1, H("7a8a4a"), 3)
    o = put(m, "SanctuaireEngloutit", at, rot, c)
    lights([o.matrix_world @ V((0, 6, 6)), o.matrix_world @ V((-26, -12, 9))], 3500, H("b6ff5a"), c, 6)

# ---------------------------------------------------------------- 5. Glacé : Palais de glace
def e5(at, rot, c, rnd):
    m = L.Mesh()
    ice = L.mat_vc("GlaceTranslucide", 0.05, 0.25, 0.0, 0.9, 1.0)
    icec, deep, snow = H("bfe6ff"), H("7ec8f0"), H("f5faff")
    m.box((0, 16, 3), (56, 40, 6), shade(snow, 0.95))
    for k in range(12):  # perron plein, la marche haute affleure la terrasse (audit F83 : il montait à l'envers)
        h = 6.2 - k * 0.5
        m.box((0, -4 - k * 1.8, (h - 1) / 2), (16, 1.8, h + 1), shade(icec, 1.05), 0, ice)
    # donjon central : tours de cristal à flèches
    for (x, y, r, h) in ((0, 20, 9, 46), (-18, 10, 5.5, 32), (18, 10, 5.5, 32), (-22, 30, 5, 28), (22, 30, 5, 28)):
        for k in range(int(h / 4)):
            rr = r * (1 - 0.04 * k)
            m.cyl((x, y, 6 + k * 4), (x, y, 6 + (k + 1) * 4 + 0.05), rr, rr * 0.98, shade(icec if k % 2 else deep, 1.0), 10, ice)
        m.shard((x, y, 6 + h), (x, y, 6 + h + r * 3.2), r * 1.1, shade(icec, 1.1), 8, ice)
        for j in range(4):
            a = j / 4 * math.tau + 0.4
            m.box((x + math.cos(a) * r, y + math.sin(a) * r, 6 + h * 0.6), (0.6, 1.4, 3.0), H("8fe6ff"), a, L.mat_emit("LumGlace", H("8fe6ff"), 6))
    # remparts à merlons + porte en ogive
    for s in (-1, 1):
        m.box((s * 18, -2, 10), (16, 4, 8), shade(icec, 0.95), 0, ice)
        for k in range(5):
            m.box((s * 18 - 6 + k * 3, -2, 15), (1.8, 4, 2.2), shade(snow, 1.0))
    A.ring_blocks(m, (0, -2, 10), 5.5, 1.6, 4.4, shade(icec, 1.1), 0, math.pi, 9, "y", rnd, ice)
    # glacier + cascade gelée + stalactites sous une arche
    sub = L.Mesh()
    A.waterfall2(sub, rnd, h=40, w=14, frozen=True, pool=True, lip=H("d8ecff"))
    A._merge(m, sub, Matrix.Translation((-40, 34, 0)))
    for k in range(9):
        m.shard((rnd.uniform(-60, 60), rnd.uniform(38, 60), 0), (rnd.uniform(-60, 60), rnd.uniform(38, 60), rnd.uniform(18, 36)), rnd.uniform(5, 9), shade(icec, rnd.uniform(0.9, 1.1)), 6, ice)
    sub = L.Mesh()
    P.arch(sub, rnd, span=30, h=28, col=icec, thick=5, keystone=H("7ee0ff"), glow=True)
    for k in range(10):
        x = -13 + k * 2.9
        sub.shard((x, 0, 26 + 2 * math.cos(x / 10)), (x, 0, 18 + rnd.uniform(-3, 2)), 0.9, H("dff4ff"), 5)
    A._merge(m, sub, Matrix.Translation((36, -24, 0)) @ Matrix.Rotation(0.5, 4, "Z"))
    o = put(m, "PalaisGlace", at, rot, c)
    lights([o.matrix_world @ V((0, 10, 30)), o.matrix_world @ V((0, -10, 8))], 7000, H("8fe6ff"), c, 8)

# ---------------------------------------------------------------- 6. Volcan : Forteresse d'obsidienne
def e6(at, rot, c, rnd):
    m = L.Mesh()
    obs, lava = H("231a1e"), L.mat_lava()
    m.disc((0, 10, 0.4), 44, (1, 0.4, 0.1), 32, lava)  # douves de lave
    m.box((0, 14, 3), (48, 36, 8), shade(obs, 1.1))
    for (x, y) in ((-20, -2), (20, -2), (-20, 30), (20, 30)):
        sub = L.Mesh()
        A.tower(sub, rnd, r=6, h=30, stone=H("2e2528"), glow=H("ff6a1a"), crenel=True)
        A._merge(m, sub, Matrix.Translation((x, y, 6)))
    for s in (-1, 1):
        A.stone_wall(m, rnd, V((-20, s * 16 + 14, 6)), V((20, s * 16 + 14, 6)), 16, 3.2, H("2e2528"))
        A.stone_wall(m, rnd, V((s * 20, -2, 6)), V((s * 20, 30, 6)), 16, 3.2, H("2e2528"))
    # donjon à pointes + braseros
    m.box((0, 16, 22), (16, 14, 28), H("2a2024"))
    for k in range(8):
        a = k / 8 * math.tau
        m.shard((math.cos(a) * 7, 16 + math.sin(a) * 6, 36), (math.cos(a) * 10, 16 + math.sin(a) * 9, 48), 1.4, H("3a2a2a"), 5)
    m.box((0, 8.8, 22), (4, 0.6, 10), H("ff6a1a"), 0, L.mat_emit("Forge", H("ff6a1a"), 9))
    m.box((0, -2.2, 10), (8, 3, 9), (0.03, 0.02, 0.02))
    A.ring_blocks(m, (0, -2.4, 14), 4.2, 1.3, 3.4, H("3a2a2a"), 0, math.pi, 9, "y", rnd)
    m.box((0, -14, 6.4), (7, 22, 1.0), H("3a2a2a"))  # pont-levis au-dessus de la lave
    for k in range(4):
        for s in (-1, 1):
            x, y = s * 5, -22 + k * 6
            m.cyl((x, y, 6.9), (x, y, 9), 0.6, 0.9, H("2a2024"), 6)
            m.ico((x, y, 9.6), 0.9, H("ffb030"), 1, mat=L.mat_emit("Brasero", H("ffb030"), 14))
    # chute de lave depuis la falaise
    sub = L.Mesh()
    A.waterfall2(sub, rnd, h=46, w=10, col=(1, 0.4, 0.1), mat=lava, lip=H("2a1d1b"))
    A._merge(m, sub, Matrix.Translation((36, 50, 0)))
    for k in range(18):
        m.ico((rnd.uniform(-50, 50), rnd.uniform(-30, 60), rnd.uniform(8, 50)), rnd.uniform(0.3, 0.7), (1, 0.6, 0.2), 0, mat=L.mat_emit("Braise", (1, 0.5, 0.15), 18))
    o = put(m, "Forteresse", at, rot, c)
    lights([o.matrix_world @ V((0, -6, 10)), o.matrix_world @ V((0, 16, 40))], 9000, H("ff6a1a"), c, 8)

# ---------------------------------------------------------------- 7. Vallée électrique : Citadelle de Tesla
def e7(at, rot, c, rnd):
    m = L.Mesh()
    metal, dark, glow = H("5a6080"), H("2f3352"), H("6ad0ff")
    gm = L.mat_emit("Arc", glow, 9)
    m.cyl((0, 12, 0), (0, 12, 4), 26, 27, dark, 16)
    for k in range(8):  # contreforts
        a = k / 8 * math.tau
        m.box((math.cos(a) * 18, 12 + math.sin(a) * 18, 14), (3, 6, 22), metal, a, None, (0, -0.18))
    for k in range(12):  # bobine géante
        z = 6 + k * 5
        r = 12 - k * 0.55
        m.cyl((0, 12, z), (0, 12, z + 3.4), r, r, shade(metal, 1.1 if k % 2 else 0.9), 14)
        m.torus((0, 12, z + 4.2), r + 0.8, 0.5, H("d6a24a"), 24, 4)
    m.torus((0, 12, 72), 14, 4, H("c8d0e8"), 32, 10, L.mat_vc("Chrome", 0.15, 0, 1.0))
    m.ico((0, 12, 72), 4, glow, 2, mat=gm)
    for k in range(6):  # cristaux conducteurs flottants
        a = k / 6 * math.tau
        p = V((math.cos(a) * 30, 12 + math.sin(a) * 30, 40 + 8 * math.sin(a * 2)))
        m.shard(p - V((0, 0, 5)), p + V((0, 0, 6)), 2.2, glow, 6, L.mat_emit("CristalElec", glow, 6))
        P.lightning(m, rnd, V((0, 12, 72)), p, H("c9f2ff"), 0.35, 4, 10)
        P.lightning(m, rnd, p, V((math.cos(a) * 34, 12 + math.sin(a) * 34, 0)), H("9fe8ff"), 0.25, 3, 8)
    for s in (-1, 1):  # bobines secondaires
        sub = L.Mesh()
        P.pylon(sub, rnd, 40, H("4a4f66"), H("ffe96a"))
        A._merge(m, sub, Matrix.Translation((s * 38, -10, 0)))
    for k in range(6):  # plateformes chargées
        a = k / 6 * math.tau + 0.3
        m.cyl((math.cos(a) * 30, 12 + math.sin(a) * 30, 0), (math.cos(a) * 30, 12 + math.sin(a) * 30, 1.6), 5, 5, dark, 8)
        m.torus((math.cos(a) * 30, 12 + math.sin(a) * 30, 1.8), 4, 0.3, glow, 16, 3, gm)
    o = put(m, "CitadelleTesla", at, rot, c)
    lights([o.matrix_world @ V((0, 12, 72)), o.matrix_world @ V((0, 0, 10))], 20000, glow, c, 6)

# ---------------------------------------------------------------- 8. Grottes : Cathédrale de cristal
def e8(at, rot, c, rnd):
    m = L.Mesh()
    pink, cyan, base = H("ff7ae6"), H("7fe7ff"), H("3a2d55")
    pm, cm = L.mat_emit("CristalRose", pink, 4), L.mat_emit("CristalCyan", cyan, 4)
    m.box((0, 16, 1), (40, 60, 2), shade(base, 1.1))
    pool = L.mat_vc("Miroir", 0.02, 0.0, 0.6, 1.0, 1.0)
    m.box((0, 0, 2.05), (10, 34, 0.2), H("2a1f40"), 0, pool)
    for k in range(6):  # nef : ogives en éclats
        y = -10 + k * 9
        for s in (-1, 1):
            col, mt = (pink, pm) if (k + (s > 0)) % 2 else (cyan, cm)
            m.shard((s * 14, y, 2), (s * 9, y, 40 - k * 1.5), 2.4, col, 6, mt)
            m.shard((s * 9, y, 38 - k * 1.5), (0, y, 50 - k * 1.5), 1.6, col, 6, mt)
            m.shard((s * 16, y, 2), (s * 17, y, 18), 1.8, shade(base, 1.6), 5)
    # rosace du chevet
    m.torus((0, 50, 30), 11, 1.4, H("ffd36a"), 32, 6, L.mat_emit("Rosace", H("ffd36a"), 4), rot=RX(math.pi / 2))
    for k in range(12):
        a = k / 12 * math.tau
        m.shard((0, 50, 30), (math.cos(a) * 10, 50, 30 + math.sin(a) * 10), 0.9, pink if k % 2 else cyan, 4, pm if k % 2 else cm)
    m.disc((0, 50.2, 30), 9.5, H("6a2ab0"), 24, L.mat_emit("Vitrail", H("b07aff"), 2.5, 0.85))
    # cristaux monumentaux autour
    for k in range(12):
        x = rnd.choice((-1, 1)) * rnd.uniform(24, 52)
        y = rnd.uniform(12, 64)
        col, mt = (pink, pm) if k % 2 else (cyan, cm)
        h = rnd.uniform(18, 44)
        m.shard((x, y, 0), (x + rnd.uniform(-6, 6), y + rnd.uniform(-6, 6), h), h * 0.14, col, 6, mt)
    o = put(m, "Cathedrale", at, rot, c)
    lights([o.matrix_world @ V((0, 20, 25)), o.matrix_world @ V((0, 48, 30))], 9000, H("d07aff"), c, 10)

# ---------------------------------------------------------------- 9. Céleste : Palais solaire
def e9(at, rot, c, rnd):
    m = L.Mesh()
    marble, gold = H("fff4e0"), H("ffcf4a")
    gmat = L.mat_vc("Or", 0.25, 0, 0.9)
    # île flottante portant le palais
    m.cyl((0, 20, 20), (0, 20, 26), 34, 36, H("f0e6ff"), 18)
    for k in range(14):
        a = k / 14 * math.tau
        m.shard((math.cos(a) * 22, 20 + math.sin(a) * 22, 21), (math.cos(a) * 10, 20 + math.sin(a) * 10, rnd.uniform(-20, 4)), rnd.uniform(5, 9), shade(H("e8dcff"), rnd.uniform(0.85, 1.05)), 6)
    m.cyl((0, 20, 26), (0, 20, 27.5), 30, 30, H("bcd9a4"), 18)  # CQ V10 : vert doux
    # palais : colonnade circulaire, tambour, coupole d'or, lanternon
    for k in range(16):
        a = k / 16 * math.tau
        p = V((math.cos(a) * 18, 20 + math.sin(a) * 18, 27.5))
        m.cyl(p, p + V((0, 0, 18)), 1.1, 1.0, marble, 10)
        m.box(p + V((0, 0, 18.4)), (2.4, 2.4, 0.8), gold, 0, gmat)
    m.cyl((0, 20, 46), (0, 20, 50), 20, 20, marble, 20)
    m.cyl((0, 20, 50), (0, 20, 51.5), 21, 21, gold, 20, gmat)
    m.ico((0, 20, 51), 16, gold, 2, (1, 1, 0.8), mat=gmat)
    m.cyl((0, 20, 63), (0, 20, 70), 3, 3, marble, 12)
    m.ico((0, 20, 72), 3, H("ffe7a0"), 2, mat=L.mat_emit("SoleilPalais", H("ffe7a0"), 14))
    for k in range(3):  # anneaux solaires
        m.torus((0, 20, 72), 8 + k * 4, 0.35, H("ffe7a0"), 40, 4, L.mat_emit("Halo", H("ffe7a0"), 6, 0.8), rot=RX(0.3 + k * 0.5))
    # escalier de marches flottantes jusqu'au sol
    for k in range(14):
        t = k / 13
        m.box((0, -28 + t * 24, 2 + t * 24), (9, 3.2, 1.0), marble if k % 2 else shade(marble, 0.92))
        m.box((0, -28 + t * 24, 1.3 + t * 24), (7, 2.4, 0.5), gold, 0, gmat)
    # chutes d'eau qui tombent de l'île dans la mer de nuages
    for k, a in enumerate((2.0, 3.6, 5.0)):
        sub = L.Mesh()
        A.waterfall2(sub, rnd, h=24, w=7, pool=False, lip=H("e8dcff"))
        A._merge(m, sub, Matrix.Translation((math.cos(a) * 34, 20 + math.sin(a) * 34, 2)) @ Matrix.Rotation(a + math.pi / 2, 4, "Z"))
    for k in range(10):  # mer de nuages
        m.ico((rnd.uniform(-50, 50), rnd.uniform(-20, 60), rnd.uniform(-2, 4)), rnd.uniform(8, 14), (1, 1, 1), 1, (1.4, 1.2, 0.5), 0.15, k)
    for k in range(6):  # rayons divins
        a = k / 6 * math.tau
        m.cyl((math.cos(a) * 6, 20 + math.sin(a) * 6, 140), (math.cos(a) * 18, 20 + math.sin(a) * 18, 30), 2, 5, H("fff2c0"), 6, L.mat_emit("Rayon", H("fff2c0"), 1.6, 0.12))
    o = put(m, "PalaisSolaire", at, rot, c)
    lights([o.matrix_world @ V((0, 20, 60)), o.matrix_world @ V((0, -10, 20))], 15000, H("ffe7a0"), c, 10)

# ---------------------------------------------------------------- 10. Corrompu : Citadelle déchue
def e10(at, rot, c, rnd):
    m = L.Mesh()
    stone, vio, mag = H("2a1a2e"), H("6a1f70"), H("ff3ad0")
    cm = L.mat_emit("Corruption", mag, 6)
    for (x, y, h) in ((-18, 0, 34), (18, -4, 22), (-10, 28, 26), (22, 24, 40)):
        sub = L.Mesh()
        A.tower(sub, rnd, r=5.5, h=h, stone=H("3a2a3e"), roof=H("2a1630"), glow=mag, crenel=(h < 30))
        A._merge(m, sub, Matrix.Translation((x, y, 0)) @ Matrix.Rotation(rnd.uniform(-0.06, 0.06), 4, "X"))
    for (a, b) in (((-18, 0), (18, -4)), ((-18, 0), (-10, 28)), ((22, 24), (18, -4))):
        sub = L.Mesh()
        A.ruin_wall(sub, rnd, V((*b, 0)).__sub__(V((*a, 0))).length, 14, H("3a2a3e"), H("5a1f60"), window=True)
        d = V((b[0] - a[0], b[1] - a[1], 0))
        A._merge(m, sub, Matrix.Translation(((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, 0)) @ Matrix.Rotation(math.atan2(d.y, d.x), 4, "Z"))
    for k in range(14):  # tentacules de corruption
        p0 = V((rnd.uniform(-30, 30), rnd.uniform(-10, 40), 0))
        pts = [p0]
        for j in range(5):
            pts.append(pts[-1] + V((rnd.uniform(-4, 4), rnd.uniform(-4, 4), rnd.uniform(4, 9))))
        m.tube(pts, rnd.uniform(0.6, 1.2), vio, 5)
        m.ico(pts[-1], 0.8, mag, 1, mat=cm)
    for k in range(16):  # fissures magiques au sol
        x, y = rnd.uniform(-45, 45), rnd.uniform(-30, 50)
        m.box((x, y, 0.25), (rnd.uniform(6, 16), 0.7, 0.3), mag, rnd.uniform(0, 3), cm)
    sub = L.Mesh()  # chute de poison
    A.waterfall2(sub, rnd, h=34, w=8, col=H("c43cff"), mat=L.mat_water("PoisonChute", H("9a2fd0"), emit=1.4), lip=H("2a1630"))
    A._merge(m, sub, Matrix.Translation((-38, 44, 0)))
    m.ico((0, 12, 46), 5, mag, 2, mat=L.mat_emit("CoeurCorrompu", mag, 10))
    for k in range(3):
        m.torus((0, 12, 46), 8 + k * 3, 0.4, H("c43cff"), 30, 4, cm, rot=RX(0.6 + k * 0.7))
    o = put(m, "CitadelleDechue", at, rot, c)
    lights([o.matrix_world @ V((0, 12, 46)), o.matrix_world @ V((0, -10, 8))], 9000, mag, c, 8)

# ---------------------------------------------------------------- 11. Néant : Observatoire brisé
def e11(at, rot, c, rnd):
    m = L.Mesh()
    rock, edge = H("1d1630"), H("9a5cff")
    em = L.mat_emit("BordNeant", edge, 7)
    m.ico((0, 18, 48), 11, (0.01, 0.0, 0.03), 3, mat=L.mat_vc("Vide", 0.9))
    for k in range(3):
        m.torus((0, 18, 48), 18 + k * 6, 0.6 + k * 0.4, H("b07aff") if k % 2 else H("ff5ae0"), 48, 4, L.mat_emit("Disque", H("b07aff") if k % 2 else H("ff5ae0"), 6, 0.8), rot=RX(1.2 + k * 0.08))
    # morceaux d'observatoire en orbite : arcs de coupole, colonnes, escaliers
    for k in range(9):
        a = k / 9 * math.tau
        r = rnd.uniform(30, 46)
        p = V((math.cos(a) * r, 18 + math.sin(a) * r, rnd.uniform(14, 70)))
        sub = L.Mesh()
        kind = k % 3
        if kind == 0:
            A.ring_blocks(sub, (0, 0, 0), 8, 1.6, 3, H("4a3d70"), 0, rnd.uniform(1.2, 2.4), 7, "x", rnd)
        elif kind == 1:
            sub.cyl((0, 0, -6), (0, 0, 6), 1.3, 1.3, H("5a4d80"), 10)
            sub.box((0, 0, 6.5), (3.4, 3.4, 1), H("6a5d90"))
        else:
            for j in range(5):
                sub.box((0, j * 2, j * 1.2), (6, 2, 0.8), H("4a3d70"))
        sub.ico((0, 0, -3), 3.6, rock, 1, (1.2, 1, 0.6), 0.3)
        sub.shard((0, 0, -4), (0, 0, -12), 2.4, rock, 5)
        sub.shard((2, 0, -2), (4, 0, -7), 0.8, edge, 4, em)
        A._merge(m, sub, Matrix.Translation(p) @ Matrix.Rotation(rnd.uniform(-0.5, 0.5), 4, "X") @ Matrix.Rotation(a, 4, "Z"))
    # anomalies : roche inversée, cubes « glitch », escalier vers nulle part
    m.ico((-30, -10, 30), 8, rock, 1, (1, 1, 0.6), 0.25)
    m.shard((-30, -10, 34), (-30, -10, 48), 5, rock, 6)
    for k in range(14):
        m.box((rnd.uniform(-40, 40), rnd.uniform(-20, 60), rnd.uniform(4, 60)), (rnd.uniform(0.8, 2.4),) * 3, H("ff5ae0") if k % 3 == 0 else edge, rnd.uniform(0, 3), em if k % 2 else None)
    for k in range(10):
        m.box((24, -14 + k * 2.4, 2 + k * 2.0), (6, 2.4, 0.8), shade(H("4a3d70"), 1 + 0.03 * k))
    o = put(m, "Observatoire", at, rot, c)
    lights([o.matrix_world @ V((0, 18, 48))], 16000, H("b07aff"), c, 12)

# ---------------------------------------------------------------- 12. Primordial : Trône primordial (axe du chemin)
def e12(at, rot, c, rnd):
    """Colosses gardiens de l'allée, piliers d'énergie multicolore, escalier monumental, anneaux de runes."""
    m = L.Mesh()
    stone, gold = H("3b2f8c"), H("fff0a0")
    cols = [H("ff5a8a"), H("ffb84a"), H("fff06a"), H("6aff9a"), H("6ad0ff"), H("b07aff")]
    for s in (-1, 1):  # piliers prismatiques le long du chemin
        for k in range(6):
            y = -110 + k * 32
            x = s * 46
            m.box((x, y, 1), (8, 8, 2), shade(stone, 0.8))
            for j in range(6):
                m.cyl((x, y, 2 + j * 8), (x, y, 2 + (j + 1) * 8), 2.6 - j * 0.15, 2.5 - j * 0.15, shade(stone, 1.0 + 0.06 * (j % 2)), 8)
                m.torus((x, y, 2 + (j + 1) * 8), 3.0 - j * 0.15, 0.35, cols[(j + k) % 6], 16, 4, L.mat_emit(f"Prisme{(j + k) % 6}", cols[(j + k) % 6], 7))
            m.shard((x, y, 50), (x, y, 62), 2.4, cols[k % 6], 6, L.mat_emit(f"Prisme{k % 6}", cols[k % 6], 7))
        # colosse draconique (statue) tenant une lance
        x = s * 86
        m.box((x, -10, 4), (18, 18, 8), shade(stone, 0.85))
        m.cyl((x, -10, 8), (x, -10, 40), 6, 4.5, shade(stone, 1.05), 8)
        m.ico((x, -10, 44), 5.5, shade(stone, 1.1), 1, (1, 1.3, 1))
        m.box((x, -16, 44), (4, 8, 3.4), shade(stone, 1.1))
        for f in (-1, 1):
            m.shard((x + f * 2.6, -8, 47), (x + f * 5, -4, 58), 1.0, gold, 5)
            m.ico((x + f * 1.6, -19.6, 45), 0.6, cols[4], 0, mat=L.mat_emit("YeuxColosse", cols[4], 10))
        for f in (-1, 1):  # ailes repliées
            m.box((x + f * 6, -6, 26), (1.6, 14, 26), shade(stone, 0.95), 0, None, (0, f * 0.25))
        m.cyl((x - s * 6, -18, 8), (x - s * 6, -18, 60), 0.6, 0.6, gold, 6, L.mat_vc("Or", 0.25, 0, 0.9))
        m.shard((x - s * 6, -18, 60), (x - s * 6, -18, 68), 1.4, cols[5], 4, L.mat_emit("Prisme5", cols[5], 7))
    # escalier monumental vers le trône du gardien final
    for k in range(16):
        m.box((0, 40 + k * 3, 0.9 + k * 1.6), (70 - k * 1.4, 3.2, 1.8), shade(stone, 0.95 + 0.06 * (k % 2)))
        m.box((0, 38.6 + k * 3, 1.8 + k * 1.6), (70 - k * 1.4, 0.4, 0.2), gold, 0, L.mat_emit("LiseréOr", gold, 3))
    m.cyl((0, 102, 26), (0, 102, 28), 26, 26, shade(stone, 1.1), 24)
    for k in range(4):  # anneaux de runes en lévitation
        m.torus((0, 102, 52 + k * 12), 22 - k * 3, 0.8, cols[k + 1], 48, 6, L.mat_emit(f"Rune{k}", cols[k + 1], 8), rot=RX(math.pi / 2 - 0.3 + k * 0.2))
    o = put(m, "TronePrimordial", at, rot, c)
    lights([o.matrix_world @ V((0, 100, 40)), o.matrix_world @ V((0, -60, 40))], 30000, H("c8a0ff"), c, 14)

EMBLEMS = {1: e1, 2: e2, 3: e3, 4: e4, 5: e5, 6: e6, 7: e7, 8: e8, 9: e9, 10: e10, 11: e11, 12: e12}

# ---------------------------------------------------------------- seuils (entrée de chaque biome)
def threshold(i, y0, c, rnd, name_txt, text3d, key):
    """Seuil propre à chaque biome, au-dessus du chemin (dégagement ≥ 30 studs) + nom lisible."""
    m = L.Mesh()
    span = 84
    if i == 1:  # arche de pierre fleurie
        P.arch(m, rnd, span=span, h=40, col=H("e9dcc4"), thick=6, keystone=H("ff8fd0"), n=18, glow=True)
        for k in range(40):
            a = math.pi * rnd.random()
            m.ico((math.cos(a) * 42 + rnd.uniform(-3, 3), rnd.uniform(-3, 3), math.sin(a) * 30 + 12), rnd.uniform(1, 2.2), rnd.choice([H("ff9ccf"), H("4fb63a"), H("ffd6ee"), H("6dbd4a")]), 0)
    elif i == 2:  # deux arbres géants entrelacés
        for s in (-1, 1):
            sub = L.Mesh()
            P.tree_giant(sub, rnd, h=46)
            A._merge(m, sub, Matrix.Translation((s * 50, 0, 0)))
            m.tube([V((s * 48, 0, 34)), V((s * 30, 0, 44)), V((s * 10, 0, 48)), V((-s * 6, 0, 46))], 2.2, H("5a3d26"), 6)
        for k in range(8):
            m.ico((rnd.uniform(-20, 20), rnd.uniform(-4, 4), 50 + rnd.uniform(-2, 4)), rnd.uniform(5, 8), shade(H("2f7a33"), rnd.uniform(0.9, 1.2)), 1, (1, 1, 0.6))
    elif i == 3:  # obélisques et linteau brisé
        for s in (-1, 1):
            m.box((s * 44, 0, 2), (10, 10, 4), H("c9965a"))
            m.cyl((s * 44, 0, 4), (s * 44, 0, 46), 4, 2.4, H("e3c58e"), 4)
            m.cyl((s * 44, 0, 46), (s * 44, 0, 52), 2.4, 0.1, H("ffcf3a"), 4)
        m.box((-18, 0, 40), (40, 6, 4), H("d6ae72"), 0, None, (0, 0.06))
        m.box((26, 0, 36), (14, 6, 4), H("d6ae72"), 0.1, None, (0, -0.4))
    elif i == 4:  # arche de racines tordues
        for s in (-1, 1):
            m.tube([V((s * 46, 0, 0)), V((s * 40, 2, 18)), V((s * 30, -2, 34)), V((s * 12, 0, 42)), V((0, 0, 41))], 3.0, H("3a3028"), 6)
        for k in range(12):
            p = V((rnd.uniform(-36, 36), rnd.uniform(-2, 2), 38))
            m.cyl(p, p - V((0, 0, rnd.uniform(6, 12))), 0.3, 0.15, H("7a8a4a"), 3)
            if k % 3 == 0:
                m.ico(p - V((0, 0, 8)), 0.8, H("b6ff5a"), 1, mat=L.mat_emit("LanterneMarais", H("b6ff5a"), 9))
    elif i == 5:  # arche de glace à stalactites
        ice = L.mat_vc("GlaceTranslucide", 0.05, 0.25, 0.0, 0.9, 1.0)
        P.arch(m, rnd, span=span, h=40, col=H("bfe6ff"), thick=7, keystone=H("7ee0ff"), n=18, glow=True)
        for k in range(16):
            x = -36 + k * 4.8
            m.shard((x, 0, 36 + 6 * math.cos(x / 30)), (x, 0, 30 + rnd.uniform(-4, 1)), 1.1, H("dff4ff"), 5, ice)
    elif i == 6:  # colonnes de basalte et braseros
        for s in (-1, 1):
            for k in range(4):
                h = 30 + k * 6
                m.cyl((s * (40 + k * 3), 0, 0), (s * (40 + k * 3), 0, h), 2.6, 2.6, H("2a1f22"), 6)
            m.ico((s * 40, 0, 32), 2, H("ffb030"), 1, mat=L.mat_emit("Brasero", H("ffb030"), 14))
        m.box((0, 0, 44), (100, 5, 3), H("2a1f22"))
    elif i == 7:  # pylônes jumeaux et arc permanent (haut au-dessus du chemin)
        for s in (-1, 1):
            sub = L.Mesh()
            P.pylon(sub, rnd, 46, H("4a4f66"), H("6ad0ff"))
            A._merge(m, sub, Matrix.Translation((s * 46, 0, 0)))
        P.lightning(m, rnd, V((-46, 0, 46)), V((46, 0, 46)), H("c9f2ff"), 0.4, 3, 14)
    elif i == 8:  # ogive de cristal
        for s in (-1, 1):
            m.shard((s * 44, 0, 0), (s * 14, 0, 52), 4, H("ff7ae6") if s > 0 else H("7fe7ff"), 6, L.mat_emit("Ogive", H("ff7ae6") if s > 0 else H("7fe7ff"), 4))
            for k in range(4):
                m.shard((s * (46 + k * 3), rnd.uniform(-3, 3), 0), (s * (48 + k * 4), 0, 16 + k * 6), 2, H("c49aff"), 5)
    elif i == 9:  # porte des nuées : ailes dorées
        for s in (-1, 1):
            m.cyl((s * 42, 0, 0), (s * 42, 0, 38), 2.4, 2.2, H("fff4e0"), 10)
            for k in range(6):
                m.box((s * (30 - k * 4), 0, 40 + k * 2.4), (12, 1.2, 3), H("ffcf4a"), 0, L.mat_vc("Or", 0.25, 0, 0.9), (0, s * 0.35))
        for k in range(8):
            m.ico((rnd.uniform(-50, 50), rnd.uniform(-4, 4), rnd.uniform(0, 6)), rnd.uniform(4, 7), (1, 1, 1), 1, (1.4, 1, 0.6))
    elif i == 10:  # porte brisée enchaînée
        for s in (-1, 1):
            m.box((s * 44, 0, 20), (8, 8, 40), H("2a1a2e"), 0, None, (0, s * 0.06))
            m.shard((s * 44, 0, 40), (s * 44, 0, 50), 3, H("4a1550"), 5)
        m.box((-14, 0, 42), (40, 5, 4), H("2a1a2e"), 0, None, (0, 0.1))
        for k in range(10):
            m.torus((-40 + k * 3.4, 0, 30 - 6 * math.sin(k / 9 * math.pi)), 1.1, 0.3, H("6a6070"), 8, 4, rot=RX(math.pi / 2 * (k % 2)))
    elif i == 11:  # anneau de fragments en lévitation
        for k in range(18):
            a = math.pi * k / 17
            p = V((math.cos(a) * 44, rnd.uniform(-3, 3), math.sin(a) * 36 + 8))
            m.ico(p, rnd.uniform(2.4, 4), H("1d1630"), 1, (1, 1, 0.7), 0.3)
            m.shard(p, p + V((rnd.uniform(-2, 2), 0, -rnd.uniform(3, 6))), 1.2, H("9a5cff"), 4, L.mat_emit("BordNeant", H("9a5cff"), 7))
    else:  # 12 : anneau de runes ouvert
        for k in range(3):
            m.torus((0, 0, 40), 44 - k * 4, 1.2, [H("ff5a8a"), H("6ad0ff"), H("fff06a")][k], 64, 6, L.mat_emit(f"Rune{k}", [H("ff5a8a"), H("6ad0ff"), H("fff06a")][k], 8), rot=RX(math.pi / 2), arc=0.5)
        for s in (-1, 1):
            m.cyl((s * 44, 0, 0), (s * 44, 0, 40), 3, 3, H("3b2f8c"), 8)
    o = m.obj(f"Seuil{i}", c=c)
    o.location = (0, y0, 0)
    # panneau du nom : planche ou plaque thématique, toujours lisible
    pm = L.Mesh()
    pm.box((0, 0, 0), (46, 1.5, 7.6), (0.035, 0.03, 0.05))
    pm.box((0, 0.3, 0), (48, 1.0, 8.8), key, mat=L.mat_emit("Cadre", key, 2.5))
    pm.box((0, 0.95, 0), (46, 0.4, 7.6), (0.035, 0.03, 0.05))  # dos sombre (vu en revenant vers le village)
    p = pm.obj(f"Panneau{i}", c=c)
    p.location = (0, y0 - 1.2, 31)
    text3d(name_txt, (0, y0 - 2.2, 29.6), 3.8, (1, 0.97, 0.9), extrude=0.25, glow=1.6, c=c)
    L.point((0, y0 - 8, 26), 3000, key, 8, c)
