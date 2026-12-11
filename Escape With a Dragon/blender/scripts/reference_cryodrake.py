# Référence visuelle haute qualité du Cryodrake Souverain, destinée à Tripo (image -> 3D). Aucune limite de polygones :
# ce modèle n'entre jamais dans le jeu. Il garde les directions d'os de la famille Quadrupède (dragon_especes.py), donc
# la pose, les sept animations et l'assise de selle restent valables.
# Usage : blender -b -P blender/scripts/reference_cryodrake.py -- <dossier> [vue ...]   (RES=1536 SAMPLES=64)
import sys, os, math
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import bpy
from mathutils import Vector as V, Matrix
import lib_creature as L
import dragon_identites as I
import dragon_especes as D
from dragon_especes import CORPS, VENTRE, PLAQUE, ACC, ACC2, CORNE, MEMB, DENT, GUEULE, SOMBRE, UP

OR, IRIS, BLANC, LANGUE = 10, 11, 12, 13
SID = "CryodrakeSouverain"
COULEURS = {CORPS: "5FB2EA", VENTRE: "EAF8FF", PLAQUE: "2F78CC", ACC: "A9E2FB", ACC2: "2450A8", CORNE: "F4FBFF", MEMB: "8AD6F8",
            DENT: "FFFDF4", GUEULE: "B83A58", SOMBRE: "12183A", OR: "F5B82E", IRIS: "28D8FF", BLANC: "FFFFFF", LANGUE: "F07890"}
LEVE = float(os.environ.get("LEVE", "36"))  # ailes relevées pour l'image : leur surface doit être visible ; remises au repos après
VUES = {"trois_quarts": (-60, 0.13), "tq40": (-42, 0.22), "tq62": (-62, 0.16), "face": (0, 0.10), "gauche": (-90, 0.06), "droite": (90, 0.06), "dos": (180, 0.22)}


class Reference(D.Dragon):
    def __init__(self):
        I.ESPECES[SID].update(tete=1.42, cou_l=0.95, corps=1.12, pattes_r=1.2, pattes_l=1.12, aile=1.24, queue_l=0.92, veines=0, extra=[], cou="aucune")
        super().__init__(SID)
        self.mache_ouverte(13)
        self.lever_ailes(LEVE)

    # ---- écailles
    def ecaille(self, p, n, d, w, l, mat, tag, ep=0.05):
        n = V(n).normalized()
        d = (V(d) - n * V(d).dot(n)).normalized()
        s = d.cross(n)
        p = V(p)
        a, b = p - d * l * 0.35, p + d * l * 0.65 + n * ep * 1.6
        g, r, m = p - s * w / 2 + n * ep * 0.3, p + s * w / 2 + n * ep * 0.3, p + d * l * 0.12 + n * ep * 2.1
        z = p - n * ep * 2
        self.c.add([a, g, b, r, m, z], [(0, 4, 1), (1, 4, 2), (2, 4, 3), (3, 4, 0), (0, 1, 5), (1, 2, 5), (2, 3, 5), (3, 0, 5)], mat, tag)

    def teinte(self, dos, i):
        if dos < 38:
            return PLAQUE if i % 3 else ACC2
        if dos < 78:
            return CORPS if i % 4 else PLAQUE
        return CORPS if i % 3 else MEMB

    def _corps(self, pts, radii, cou=11):
        self.cotes = 14
        self.cadres = self.c.tube(pts[: cou + 1], radii[: cou + 1], 14, lambda t, a: VENTRE if min(a, 360 - a) > 138 else CORPS if min(a, 360 - a) > 60 else PLAQUE,
                                  0, sub=2, jit=0.012, fixe=True)
        P, R = D.lisser([V(p) for p in pts[: cou + 1]], list(radii[: cou + 1]), 7)
        K = len(P)
        for i in range(3, K - 2):
            t = (P[i + 1] - P[i - 1]).normalized()
            u = (UP - t * UP.dot(t)).normalized()
            s = t.cross(u)
            rx, rz = R[i]
            n = max(5, int(rx * 13))
            for k in range(n):
                a = -132 + 264 * (k + 0.5 * (i % 2)) / n
                if abs(a) > 132:
                    continue
                r = math.radians(a)
                o = s * math.sin(r) * rx + u * math.cos(r) * rz
                nn = (s * math.sin(r) / rx + u * math.cos(r) / rz).normalized()
                w = 264 / n / 57.3 * (rx + rz) / 2 * 1.12
                self.ecaille(P[i] + o * 1.005, nn, -t, w, 0.42 + 0.14 * rx, self.teinte(abs(a), i * 7 + k * 3), 0, 0.028 + 0.016 * rx)
        # plastron : larges plaques claires emboîtées
        for i in range(10, K - 4, 3):
            t = (P[i + 1] - P[i - 1]).normalized()
            d = (-UP + t * UP.dot(t)).normalized()
            rx, rz = R[i]
            self.c.plaque(P[i] + d * rz * 0.98, d + t * 0.12, (rx * 1.5, 0.52 + 0.1 * rx), VENTRE if i % 2 else BLANC, 0, t.cross(UP), 0.06 + 0.03 * rx, 0.82)

    # ---- tête expressive
    def tete_de(self, O, f, up, s, tag, tagm):
        super().tete_de(O, f, up, s, tag, tagm)
        c, h = self.c, self.h
        u, sd = UP, V((1, 0, 0))
        for sg in (-1, 1):
            # grand œil cartoon : blanc, iris turquoise, pupille fendue, reflet
            o = h(0.5, sg * 0.56, 0.2)
            e = V((sg * 0.86, -0.5, 0.1)).normalized()
            av = V((-sg * 0.5, -0.86, 0)).normalized()
            def disque(r, av_, mat, rx=1.0, dec=V((0, 0, 0)), n=14):
                ct = o + dec + e * av_
                pts = [ct + (av * math.cos(q) * r * rx + u * math.sin(q) * r) * s for q in (2 * math.pi * k / n for k in range(n))]
                c.add(pts + [ct + e * 0.05 * s, ct - e * 0.3 * s], [(k, (k + 1) % n, n) for k in range(n)] + [((k + 1) % n, k, n + 1) for k in range(n)], mat, tag, 1)
            disque(0.31, 0.08 * s, SOMBRE, 1.12)
            disque(0.265, 0.13 * s, BLANC, 1.12)
            disque(0.22, 0.17 * s, IRIS, 0.95, av * 0.03)
            disque(0.15, 0.21 * s, SOMBRE, 0.5, av * 0.04)
            disque(0.06, 0.25 * s, BLANC, 1.0, av * 0.08 * s + u * 0.09 * s, 8)
            # arcade sourcilière sévère et joues hérissées
            c.lame(h(1.02, sg * 0.36, 0.34), h(-0.28, sg * 0.82, 0.78), 0.2 * s, 0.13 * s, PLAQUE, tag, (sg * 0.7, 0, 0.7), 0.5)
            c.lame(h(0.7, sg * 0.44, 0.48), h(-0.5, sg * 0.75, 0.98), 0.12 * s, 0.1 * s, ACC, tag, (sg * 0.7, 0, 0.7), 0.5)
            for q, (a, b, d, l) in enumerate(((0.0, 0.62, 0.02, 0.95), (-0.1, 0.6, -0.22, 0.8), (0.1, 0.52, -0.42, 0.6))):
                p = h(a, sg * b, d)
                c.cristal(p, p + V((sg * (0.62 - 0.1 * q), 0.78, 0.3 - 0.32 * q)).normalized() * l * s, (0.15 - 0.02 * q) * s, (MEMB, ACC, CORPS)[q], tag)
            # écailles du museau et du front
            for q in range(5):
                self.ecaille(h(1.75 - 0.2 * q, sg * (0.2 + 0.035 * q), 0.16 + 0.07 * q), V((sg * 0.5, -0.1, 1)), V((0, 1, 0)), 0.3 * s, 0.36 * s, (CORPS, PLAQUE)[q % 2], tag, 0.035 * s)
            # crocs
            for q, (a, l) in enumerate(((1.8, 0.24), (1.58, 0.19), (1.38, 0.18), (1.14, 0.15))):
                c.cone(h(a, sg * (0.27 + 0.035 * q), -0.2), h(a + 0.02, sg * (0.28 + 0.035 * q), -0.2 - l), 0.075 * s, DENT, tag, 5)
                if q:
                    c.cone(h(a - 0.1, sg * (0.2 + 0.03 * q), -0.42), h(a - 0.1, sg * (0.21 + 0.03 * q), -0.42 + l * 0.9), 0.06 * s, DENT, tagm, 5)
        for q in range(6):
            self.ecaille(h(1.7 - 0.28 * q, 0, 0.2 + 0.1 * min(q, 4)), V((0, -0.2, 1)), V((0, 1, 0)), 0.3 * s, 0.44 * s, (PLAQUE, ACC2)[q % 2], tag, 0.05 * s)
        c.boule(h(1.1, 0, -0.31), (0.17 * s, 0.62 * s, 0.06 * s), LANGUE, tagm, 8, 4)
        for q in range(3):  # bouc de glace
            p = h(1.3 - 0.35 * q, 0, -0.58)
            c.cristal(p, p + V((0, 0.35, -1)).normalized() * (0.55 - 0.1 * q) * s, 0.1 * s, (ACC, MEMB, CORPS)[q], tagm, 5)

    def cornes(self, h, s, f, u, sd, tag):
        """Couronne royale : bandeau d'or, sept flèches d'or et de glace ; deux grandes cornes de glace derrière."""
        c = self.c
        ct, nz = h(-0.12, 0, 0.66), (UP + V((0, 0.22, 0))).normalized()
        x = V((1, 0, 0))
        y = nz.cross(x)
        N = 24
        def anneau(r0, r1, z0, z1, mat):
            vs, fs = [], []
            for k in range(N):
                d = x * math.cos(2 * math.pi * k / N) + y * math.sin(2 * math.pi * k / N) * 0.92
                vs += [ct + (d * r1 + nz * z0) * s, ct + (d * r1 * 1.05 + nz * z1) * s, ct + (d * r0 * 1.05 + nz * z1) * s, ct + (d * r0 + nz * z0) * s]
                j = 4 * ((k + 1) % N)
                fs += [(4 * k + q, j + q, j + (q + 1) % 4, 4 * k + (q + 1) % 4) for q in range(4)]
            c.add(vs, fs, mat, tag, 1)
        anneau(0.44, 0.6, -0.12, 0.2, OR)
        anneau(0.5, 0.66, -0.16, -0.06, OR)
        anneau(0.5, 0.67, 0.16, 0.25, OR)
        for k in range(10):
            a = -math.pi / 2 + 2 * math.pi * k / 10
            d = x * math.cos(a) + y * math.sin(a) * 0.92
            avant = max(0.0, -d.y)
            b = ct + (d * 0.58 + nz * 0.18) * s
            t = d.cross(nz)
            if k % 2 == 0:
                c.lame(b, b + (nz * (0.95 + 0.55 * avant) + d * 0.3) * s, 0.23 * s, 0.1 * s, OR, tag, t, 0.3)
                c.cristal(b + d * 0.08 * s - nz * 0.16 * s, b + d * 0.17 * s + nz * 0.16 * s, 0.1 * s, IRIS, tag, 6)
            else:
                c.cristal(b - nz * 0.1 * s, b + (nz * 0.9 + d * 0.34) * s, 0.15 * s, (MEMB, ACC)[k // 2 % 2], tag, 6)
        c.cristal(ct, ct + nz * 1.5 * s, 0.22 * s, ACC, tag, 6)
        for sg in (-1, 1):
            c.corne([h(-0.3, sg * 0.5, 0.45), h(-0.85, sg * 0.95, 0.75), h(-1.5, sg * 1.15, 1.25), h(-1.85, sg * 1.0, 1.95)], 0.27 * s, CORNE, tag, 7)
            c.corne([h(-0.35, sg * 0.6, 0.12), h(-0.9, sg * 1.0, 0.15), h(-1.4, sg * 1.15, 0.45)], 0.17 * s, ACC, tag, 6)

    # ---- pattes puissantes, écaillées
    def pattes(self, LG, RL):
        c, kr = self.c, self.k["pattes_r"]
        for tag, q in LG.items():
            for sd, t in ((1, tag), (-1, tag + 1)):
                p = [V((v.x * sd, v.y, v.z)) for v in q]
                r = [x * kr * g for x, g in zip(RL[tag], (1.0, 1.0, 1.12, 1.2))]
                c.tube(p, r, 10, lambda u, a: CORPS if u < 0.6 else PLAQUE, t, sub=3, jit=0.01)
                m = p[0].lerp(p[1], 0.22)
                c.boule(m, (r[0] * 0.92, r[0] * 1.12, r[0] * 1.3), CORPS, t, 12, 8)
                P, R = D.lisser(p, [(x, x) for x in r], 4)
                for i in range(len(P) - 3):
                    d = (P[i + 1] - P[i]).normalized()
                    x = d.cross(V((0, 1, 0))).normalized()
                    y = x.cross(d).normalized()
                    n = 8
                    for k in range(n):
                        a = 2 * math.pi * (k + 0.5 * (i % 2)) / n
                        o = x * math.cos(a) + y * math.sin(a)
                        if o.x * sd < -0.45:
                            continue
                        k0 = 1.12 if i < 4 else 1.0
                        self.ecaille(P[i] + o * R[i][0] * k0, o, d, R[i][0] * 0.95, 0.5, (PLAQUE if i % 2 else CORPS) if i < 6 else ACC2, t, 0.04)
                # épaulière de cristal
                for k in range(4):
                    a = m + V((sd * r[0] * 0.75, (k - 1.5) * 0.3 * r[0], r[0] * 0.55))
                    c.cristal(a, a + V((sd * 0.62, 0.35 + 0.1 * k, 0.8)).normalized() * (0.95 - 0.16 * abs(k - 1)) * kr * 0.8, 0.16, (MEMB, ACC, CORPS, MEMB)[k], t)
                for z, mt in ((0.5, OR),):  # bracelet d'or
                    pt = p[2].lerp(p[1], 0.28)
                    c.anneau(pt, p[2] - p[1], r[2] * 1.2, 0.085, mt, t, 16, 1.6)
                fo = p[-1]
                c.boule(fo + V((0, -0.14, 0.02)), (0.42 * kr ** 0.5, 0.5 * kr ** 0.5, 0.25), PLAQUE, t, 12, 7)
                for j in (-1, 0, 1):
                    b = fo + V((j * 0.27, -0.46, 0.0))
                    c.boule(b + V((0, 0.02, 0.02)), (0.16, 0.24, 0.17), CORPS, t, 8, 5)
                    c.corne([b + V((0, -0.12, 0.05)), b + V((j * 0.05, -0.4, 0.02)), b + V((j * 0.07, -0.58, -0.17))], 0.12, CORNE, t, 6)

    # ---- ailes : quatre doigts de glace et panneaux de cristal facettés
    def aile(self, t, s, e, w, T, ba, sd, tag, k):
        c = self.c
        self.epaule = getattr(self, "epaule", {})
        self.epaule[tag] = V(s)
        c.tube([s, e, w], [0.36, 0.28, 0.2], 8, PLAQUE, tag, sub=3, jit=0.01)
        c.boule(e, 0.36, ACC2, tag, 8, 6)
        c.cristal(e, e + V((sd * 0.1, -0.5, 0.95)), 0.17, ACC, tag, 6)
        c.cristal(w, w + V((sd * 0.2, -0.75, 0.85)), 0.2, CORNE, tag, 6)
        for i, p in enumerate(T):
            c.tube([w, w.lerp(p, 0.5) + UP * 0.12, p], [0.17, 0.12, 0.04], 6, (PLAQUE, ACC2)[i % 2], tag, sub=3, jit=0)
            c.cristal(w.lerp(p, 0.9), p + (p - w).normalized() * 0.5, 0.15, CORNE, tag, 5)
        def panneau(a, p, q, nb, ep=0.1):
            """Triangle (a, p, q) découpé en éclats de cristal épais, pointes vers le bord de fuite."""
            nn = (p - a).cross(q - a).normalized()
            nn = nn if nn.z > 0 else -nn
            for i in range(nb):
                u0, u1 = i / nb, (i + 1) / nb
                l0, l1 = p.lerp(q, u0), p.lerp(q, u1)
                mi = p.lerp(q, (u0 + u1) / 2)
                creux = 1 - 0.3 * math.sin(math.pi * (u0 + u1) / 2)
                for j, (r0, r1) in enumerate(((0.06, 0.45), (0.42, 0.74), (0.7, 1.0))):
                    f = creux if j == 2 else 1 - (1 - creux) * 0.5 * j
                    A, B = a.lerp(l0, r0), a.lerp(l1, r0)
                    Cc, Dd = a.lerp(l0, r1 * f), a.lerp(l1, r1 * f)
                    tip = a.lerp(mi, (r1 + 0.12) * f)
                    ct = (A + B + Cc + Dd) / 4 + nn * ep * 1.5
                    cb = ct - nn * ep * 3
                    vs = [A, B, Dd, tip, Cc, ct, cb]
                    fs = [(x, (x + 1) % 5, 5) for x in range(5)] + [((x + 1) % 5, x, 6) for x in range(5)]
                    mt = ((CORPS, PLAQUE), (MEMB, CORPS), (ACC, MEMB))[j][(i + j) % 2]
                    c.add(vs, fs, mt, tag)
        for i in range(3):
            panneau(w, T[i], T[i + 1], 2)
        panneau(w, T[3], ba.lerp(T[3], 0.35), 2)
        panneau(e, ba.lerp(T[3], 0.45), ba, 3)
        panneau(e, w.lerp(T[3], 0.55), ba.lerp(T[3], 0.5), 2)

    def queue_bout(self, p, d):
        c = self.c
        s = d.cross(UP).normalized()
        u = s.cross(d).normalized()
        c.boule(p - d * 0.15, 0.3, ACC2, 0, 8, 6)
        c.cristal(p - d * 0.2, p + d * 2.1, 0.36, ACC, 0, 6)
        for i in range(8):
            a = 2 * math.pi * i / 8
            o = s * math.cos(a) + u * math.sin(a)
            b = p - d * (0.1 + 0.35 * (i % 2))
            c.cristal(b, b + (d * (0.85 + 0.2 * (i % 2)) + o * 0.8) * 1.15, 0.2, (MEMB, CORPS, ACC, PLAQUE)[i % 4], 0, 6)

    def crete_sur(self, cad, tag, k, principal=False, rmax=None):
        c = self.c
        rmax = rmax or max(x[4][1] for x in cad)
        for i, (p, tg, u, s, (rx, rz)) in enumerate(cad):
            q = rz / rmax
            b = p + u * rz * 0.85
            l = 0.55 + 1.15 * q
            c.cristal(b, b + (u - tg * 0.55).normalized() * l, 0.13 + 0.15 * q, (ACC, MEMB)[i % 2], tag, 6)
            for sg in (-1, 1):
                c.cristal(b + s * sg * rx * 0.28, b + s * sg * rx * 0.28 + (u - tg * 0.6 + s * sg * 0.6).normalized() * l * 0.6, 0.08 + 0.1 * q, (CORPS, ACC, PLAQUE)[i % 3], tag, 5)

    def accessoires(self):
        c = self.c
        p, d, tag = self.poitrail
        d = V(d).normalized()
        x = d.orthogonal().normalized()
        c.anneau(p + d * 0.12, d, 0.42, 0.11, OR, 0, 6, 1.4)
        c.cristal(p, p + d * 0.42, 0.36, IRIS, 0, 6)
        P = self.P  # collerette d'éclats derrière la tête
        ax = (P[11] - P[9]).normalized()
        s = V((1, 0, 0))
        for rg, (pos, l, n) in enumerate(((0.62, 1.15, 13), (0.2, 1.35, 15))):
            b0, r = P[9].lerp(P[11], pos), self.R[9] * (1.02 + 0.16 * (1 - pos))
            v = s.cross(ax).normalized()
            for k in range(n):
                a = math.radians(-145 + 290 * k / (n - 1))
                o = s * math.sin(a) + (v if v.y > 0 else -v) * math.cos(a)
                b = b0 + o * r * 0.95
                c.cristal(b, b + (o * 0.62 - ax * 0.95).normalized() * l * (1 if k % 2 else 0.78), 0.17, (ACC, PLAQUE, MEMB, CORPS)[(k + rg) % 4], 0, 5)

    def lever_ailes(self, deg):
        for i, t in enumerate(self.c.tag):
            if t in (5, 6):
                sg = 1 if t == 5 else -1
                R = Matrix.Rotation(math.radians(-sg * deg), 3, "Y") @ Matrix.Rotation(math.radians(sg * 12), 3, "Z")
                self.c.v[i] = self.epaule[t] + R @ (self.c.v[i] - self.epaule[t])

    def mache_ouverte(self, deg):
        pv, R = V(self.mach[0]), Matrix.Rotation(math.radians(deg), 3, "X")
        self.c.v = [pv + R @ (p - pv) if t == 8 else p for p, t in zip(self.c.v, self.c.tag)]


def objet(ref):
    o = ref.c.objet("Reference")
    me = o.data
    at = me.color_attributes.new("Couleur", "FLOAT_COLOR", "CORNER")
    lin = lambda h: [((int(h[i:i + 2], 16) / 255) ** 2.2) for i in (0, 2, 4)]
    base = {m: lin(h) for m, h in COULEURS.items()}
    for p, m, n in zip(me.polygons, ref.c.mat, ref.c.nu):
        g = (0.8, 1.0, 1.16)[n]
        c = [min(1, x * g) for x in base[m]]
        for li in p.loop_indices:
            at.data[li].color = (*c, 1)
    mt = bpy.data.materials.new("Reference")
    mt.use_nodes = True
    b = next(n for n in mt.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    a = mt.node_tree.nodes.new("ShaderNodeVertexColor")
    a.layer_name = "Couleur"
    mt.node_tree.links.new(a.outputs[0], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = 0.42
    me.materials[0] = mt
    return o


def main():
    a = sys.argv[sys.argv.index("--") + 1:]
    out = os.path.abspath(a[0])
    os.makedirs(out, exist_ok=True)
    sc = L.reset()
    ref = Reference()
    o = objet(ref)
    print("[reference] triangles", L.tri_count(o), flush=True)
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = int(os.environ.get("SAMPLES", "32"))
    sc.cycles.use_denoising = True
    sc.view_settings.view_transform = "Standard"
    w = sc.world or bpy.data.worlds.new("Fond")
    sc.world = w
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value = (0.82, 0.84, 0.87, 1)
    bg.inputs[1].default_value = 0.62
    res = int(os.environ.get("RES", "900"))
    pts = [v.co for v in o.data.vertices]
    lo, hi = V([min(p[i] for p in pts) for i in range(3)]), V([max(p[i] for p in pts) for i in range(3)])
    ct = (lo + hi) / 2
    cam = bpy.data.cameras.new("Cam")
    co = L.link(bpy.data.objects.new("Cam", cam))
    sc.camera = co
    cam.lens = 85
    for nom in (a[1:] or ["trois_quarts"]):
        an, ht = VUES[nom]
        d = V((math.sin(math.radians(an)), -math.cos(math.radians(an)), ht)).normalized()
        for x in [x for x in bpy.data.objects if x.type == "LIGHT"]:
            bpy.data.objects.remove(x)
        for nrg, rz, rx in ((2.1, an - 35, 48), (0.9, an + 60, 62)):
            l = bpy.data.lights.new("S", "SUN")
            l.energy, l.angle = nrg, math.radians(12)
            q = L.link(bpy.data.objects.new("S", l))
            q.rotation_euler = (math.radians(rx), 0, math.radians(rz))
        # cadrage serré sur la silhouette
        co.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
        M = co.rotation_euler.to_matrix().transposed()
        pr = [M @ (p - ct) for p in pts]
        mx, my = [(min(p[i] for p in pr) + max(p[i] for p in pr)) / 2 for i in (0, 1)]
        dem = max(max(abs(p[0] - mx), abs(p[1] - my)) + 0.0 * p[2] for p in pr)
        co.location = ct + M.transposed() @ V((mx, my, 0)) + d * (dem * 1.17 / (18 / 85) + 3)
        sc.render.resolution_x = sc.render.resolution_y = res
        sc.render.filepath = os.path.join(out, f"reference_{nom}.png")
        bpy.ops.render.render(write_still=True)
    if os.environ.get("BLEND") == "1":
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out, "reference.blend"))


if __name__ == "__main__":
    main()
