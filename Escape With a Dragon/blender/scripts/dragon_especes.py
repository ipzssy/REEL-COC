# Générateur des dragons du catalogue (phase 7) : un maillage PROPRE à chaque espèce (dragon_identites.py).
# Usage : blender -b -P dragon_especes.py -- <dossier> <Espece ...|Famille ...|tous>
#   PACK=<n> : <dossier>/packs/Lot_XX.fbx, n dragons par fichier (envoi Open Cloud groupé, voir install_dragons.luau)
#   variables : RENDU=0 (pas d'aperçu), FBX=0 (pas d'export), RES=420, BLEND=1 (enregistre le .blend, animations comprises)
# Sorties : <dossier>/<Espece>.fbx (os + maillages « Corps » et « Neon »), <dossier>/apercus/<Espece>.png
# Squelettes : les familles à pattes gardent EXACTEMENT les directions d'os de Braisillon / Orageante / Astreon : leurs
# animations (rotations locales) sont donc réutilisables ; Hydre, Amphiptère et Raie ont leurs propres animations.
import sys, os, math, random, json
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import bpy, bmesh
from mathutils import Vector, Matrix
import lib_creature as L
import dragon_identites as I

V = Vector
UP, FWD = V((0, 0, 1)), V((0, -1, 0))
CORPS, VENTRE, PLAQUE, ACC, ACC2, CORNE, MEMB, DENT, GUEULE, SOMBRE = range(10)
ROOT = os.path.join(HERE, "..", "..")
CATALOGUE = {d["id"]: d for d in json.load(open(os.path.join(ROOT, "DRAGON_DATABASE.json"), encoding="utf-8"))["dragons"]}

# proportions par famille (multipliées par celles de l'espèce)
FAMILLE = {
    "Draconet": dict(corps=0.95, tete=1.5, cou_l=0.6, queue_l=0.6, pattes_l=0.75, pattes_r=1.0, aile=0.9),
    "Wyverne": dict(aile=1.3),
    "Quadrupede": dict(),
    "Behemoth": dict(corps=1.5, tete=1.25, cou_l=0.55, queue_l=0.65, pattes_l=0.85, pattes_r=1.5, aile=0.8),
    "Plume": dict(corps=0.85, tete=1.0, cou_l=1.1, queue_l=0.8, pattes_l=1.05, pattes_r=0.72, aile=1.1),
    "Cristallin": dict(corps=0.95, tete=1.0, pattes_r=0.85, aile=0.95),
    "Astral": dict(corps=0.78, tete=0.98, cou_l=1.25, queue_l=1.2, pattes_l=1.25, pattes_r=0.7, aile=1.15),
    "Spectral": dict(corps=0.78, tete=1.15, cou_l=1.0, queue_l=1.25, aile=1.2),
    "Hydre": dict(corps=1.15, tete=0.92, cou_l=1.15, queue_l=0.9, pattes_l=0.95, pattes_r=1.2, aile=0.8),
    "Serpentin": dict(),
    "Amphiptere": dict(corps=0.85, aile=1.05),
    "Raie": dict(),
}
AILE_W = {"Wyverne", "Spectral"}  # épaules hautes, sans pattes avant


# ================================================================ maillage accumulé
class Mailleur:
    def __init__(self, rnd):
        self.v, self.f, self.mat, self.nu, self.tag, self.rnd = [], [], [], [], [], rnd

    def add(self, vs, fs, mat, tag, nu=None):
        o = len(self.v)
        self.v += [V(p) for p in vs]
        self.tag += [tag] * len(vs)
        for k, f in enumerate(fs):
            self.f.append(tuple(i + o for i in f))
            m = mat(k) if callable(mat) else mat
            n = None
            if isinstance(m, tuple):
                m, n = m
            self.mat.append(m)
            self.nu.append(n if n is not None else nu if nu is not None else self.rnd.choices((0, 1, 2), (3, 5, 3))[0])

    # --- formes élémentaires
    def cone(self, a, b, r, mat, tag, n=4, flat=1.0, large=None):
        """Pointe ; flat < 1 aplatit dans la direction `large` (perpendiculaire)."""
        a, b = V(a), V(b)
        d = (b - a).normalized()
        x = V(large) if large else d.cross(UP)
        x = x - d * x.dot(d)
        if x.length < 1e-3:
            x = d.orthogonal()
        x.normalize()
        y = d.cross(x)
        ring = [a + x * math.cos(t) * r + y * math.sin(t) * r * flat for t in (2 * math.pi * k / n for k in range(n))]
        self.add(ring + [b, a - d * r * 0.3], [(k, (k + 1) % n, n) for k in range(n)] + [((k + 1) % n, k, n + 1) for k in range(n)], mat, tag)

    def corne(self, pts, r, mat, tag, n=5):
        """Corne courbe effilée passant par `pts`."""
        m = len(pts)
        self.tube(pts, [r * (1 - 0.92 * i / (m - 1)) for i in range(m)], n, mat, tag, sub=2, jit=0)

    def lame(self, a, b, w, ep, mat, tag, large=None, ventre=0.42):
        """Losange allongé (plume, feuille, lame) : 8 facettes."""
        a, b = V(a), V(b)
        d = (b - a).normalized()
        x = V(large) if large else d.cross(UP)
        x = x - d * x.dot(d)
        if x.length < 1e-3:
            x = d.orthogonal()
        x.normalize()
        y = d.cross(x)
        m = a.lerp(b, ventre)
        vs = [a, m + x * w, m + y * ep, m - x * w, m - y * ep, b]
        fs = [(0, 2, 1), (0, 3, 2), (0, 4, 3), (0, 1, 4), (5, 1, 2), (5, 2, 3), (5, 3, 4), (5, 4, 1)]
        self.add(vs, fs, mat, tag)

    def cristal(self, a, b, r, mat, tag, n=5):
        a, b = V(a), V(b)
        d = (b - a).normalized()
        x = d.orthogonal().normalized()
        y = d.cross(x)
        r1 = [a + (x * math.cos(t) + y * math.sin(t)) * r * 0.75 for t in (2 * math.pi * k / n for k in range(n))]
        r2 = [a.lerp(b, 0.68) + (x * math.cos(t) + y * math.sin(t)) * r for t in (2 * math.pi * k / n for k in range(n))]
        fs = [(k, (k + 1) % n, n + (k + 1) % n, n + k) for k in range(n)] + [(n + k, n + (k + 1) % n, 2 * n) for k in range(n)]
        self.add(r1 + r2 + [b], fs + [tuple(reversed(range(n)))], mat, tag)

    def plaque(self, c, nrm, size, mat, tag, along, ep=0.12, bord=0.75):
        n = V(nrm).normalized()
        a = V(along)
        a = (a - n * a.dot(n)).normalized()
        b = n.cross(a)
        c = V(c)
        sx, sy = size[0] / 2, size[1] / 2
        q = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
        bas = [c + a * i * sx + b * j * sy - n * ep for i, j in q]
        haut = [c + a * i * sx * bord + b * j * sy * bord + n * ep for i, j in q]
        self.add(bas + haut, [(4, 5, 6, 7), (3, 2, 1, 0)] + [(k, (k + 1) % 4, 4 + (k + 1) % 4, 4 + k) for k in range(4)], mat, tag)

    def bloc(self, c, s, mat, tag, rot=0.0):
        self.plaque(c, UP, (s * 1.1, s * 1.1), mat, tag, (math.cos(rot), math.sin(rot), 0), ep=s / 2, bord=1.0)

    def boule(self, c, r, mat, tag, n=7, m=4, jit=0.0):
        c = V(c)
        r = r if isinstance(r, tuple) else (r, r, r)
        vs = [c + V((0, 0, r[2]))]
        for j in range(1, m):
            ph = math.pi * j / m
            for k in range(n):
                t = 2 * math.pi * (k + 0.5 * (j % 2)) / n
                w = 1 + self.rnd.uniform(-jit, jit)
                vs.append(c + V((math.sin(ph) * math.cos(t) * r[0] * w, math.sin(ph) * math.sin(t) * r[1] * w, math.cos(ph) * r[2] * w)))
        vs.append(c - V((0, 0, r[2])))
        fs = [(0, 1 + k, 1 + (k + 1) % n) for k in range(n)]
        for j in range(m - 2):
            a, b = 1 + j * n, 1 + (j + 1) * n
            for k in range(n):
                k2 = (k + 1) % n
                if j % 2 == 0:
                    fs += [(a + k, b + k, b + k2), (a + k, b + k2, a + k2)] if False else [(a + k, b + k, a + k2), (a + k2, b + k, b + k2)]
                else:
                    fs += [(a + k, b + k, b + k2), (a + k, b + k2, a + k2)]
        e, z = len(vs) - 1, 1 + (m - 2) * n
        fs += [(z + (k + 1) % n, z + k, e) for k in range(n)]
        self.add(vs, fs, mat, tag)

    def tube(self, pts, radii, n, mat, tag, sub=2, jit=0.03, ref=None, fixe=False):
        """Loft à facettes le long d'une courbe lissée. mat(t, angle) ou indice. Retourne (anneaux, rayons, repères)."""
        P, R = lisser([V(p) for p in pts], [r if isinstance(r, tuple) else (r, r) for r in radii], sub)
        K = len(P)
        up = V(ref) if ref else (UP if abs((P[1] - P[0]).normalized().z) < 0.8 else V((0, 1, 0)))
        vs, cadres = [], []
        for i in range(K):
            t = (P[min(i + 1, K - 1)] - P[max(i - 1, 0)]).normalized()
            base = UP if fixe else up
            u = (base - t * base.dot(t)).normalized()
            s = t.cross(u).normalized()
            up = u
            cadres.append((P[i], t, u, s, R[i]))
            dec = 0.5 * (i % 2)
            for k in range(n):
                a = 2 * math.pi * (k + dec) / n
                j = V([self.rnd.uniform(-1, 1) for _ in range(3)]) * jit * max(R[i])
                vs.append(P[i] + s * math.sin(a) * R[i][0] + u * math.cos(a) * R[i][1] + j)
        fs, info = [], []
        for i in range(K - 1):
            for k in range(n):
                k2 = (k + 1) % n
                a, b, c, d = i * n + k, i * n + k2, (i + 1) * n + k, (i + 1) * n + k2
                fs += [(a, c, b), (b, c, d)] if i % 2 == 0 else [(a, c, d), (a, d, b)]
                an = (k + 0.5) / n * 360 + (180 / n if i % 2 else 0)
                info += [(i / (K - 1), an % 360)] * 2
        vs += [P[0], P[-1]]
        fs += [(k, (k + 1) % n, K * n) for k in range(n)] + [((K - 1) * n + (k + 1) % n, (K - 1) * n + k, K * n + 1) for k in range(n)]
        info += [(0.0, 0.0)] * n + [(1.0, 0.0)] * n
        self.add(vs, fs, (lambda k: mat(*info[k])) if callable(mat) else mat, tag)
        return cadres

    def anneau(self, c, nrm, R, r, mat, tag, n=20, plat=1.0):
        nz = V(nrm).normalized()
        x = nz.orthogonal().normalized()
        y = nz.cross(x)
        vs, fs = [], []
        for k in range(n):
            a = 2 * math.pi * k / n
            d = x * math.cos(a) + y * math.sin(a)
            vs += [V(c) + d * (R + r), V(c) + d * R + nz * r * plat, V(c) + d * (R - r), V(c) + d * R - nz * r * plat]
            for q in range(4):
                fs.append((4 * k + q, 4 * k + (q + 1) % 4, 4 * ((k + 1) % n) + (q + 1) % 4, 4 * ((k + 1) % n) + q))
        self.add(vs, fs, mat, tag)

    def feuille(self, vs, fs, ep, mat, tag):
        """Nappe épaissie (membranes) : deux faces + tranche."""
        vs = [V(p) for p in vs]
        nr = [V((0, 0, 0)) for _ in vs]
        for f in fs:
            n = (vs[f[1]] - vs[f[0]]).cross(vs[f[2]] - vs[f[0]])
            for i in f:
                nr[i] += n
        nr = [n.normalized() if n.length > 1e-9 else UP for n in nr]
        N = len(vs)
        ar = {}
        for f in fs:
            for a, b in zip(f, f[1:] + f[:1]):
                ar[(a, b)] = 1
        bords = [(a, b) for (a, b) in ar if (b, a) not in ar]
        allf = [tuple(f) for f in fs] + [tuple(i + N for i in reversed(f)) for f in fs] + [(b, a, a + N, b + N) for a, b in bords]
        nf = len(fs)
        fm = (lambda k: (mat(k) if k < nf else mat(k - nf) if k < 2 * nf else ACC)) if callable(mat) else mat
        self.add([p + n * ep / 2 for p, n in zip(vs, nr)] + [p - n * ep / 2 for p, n in zip(vs, nr)], allf, fm, tag)

    def objet(self, nom):
        me = bpy.data.meshes.new(nom)
        me.from_pydata([tuple(p) for p in self.v], [], self.f)
        at = me.attributes.new("part", "INT", "POINT")
        at.data.foreach_set("value", self.tag)
        me.materials.append(None)
        bm = bmesh.new()
        bm.from_mesh(me)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(me)
        bm.free()
        for p in me.polygons:
            p.use_smooth = False
        return L.link(bpy.data.objects.new(nom, me))


def lisser(P, R, sub):
    if sub <= 1 or len(P) < 3:
        return P, R
    Q, S = [], []
    for i in range(len(P) - 1):
        p0, p1, p2, p3 = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, len(P) - 1)]
        for k in range(sub):
            t = k / sub
            Q.append(0.5 * (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (3 * p1 - p0 - 3 * p2 + p3) * t ** 3))
            S.append(tuple(a + (b - a) * t for a, b in zip(R[i], R[i + 1])))
    return Q + [P[-1]], S + [R[-1]]


# ================================================================ un dragon
class Dragon:
    def __init__(self, sid):
        self.id, self.e = sid, I.ESPECES[sid]
        self.fam = CATALOGUE[sid]["archetype"]
        self.rnd = random.Random(sid)
        self.c, self.n = Mailleur(self.rnd), Mailleur(self.rnd)
        base = dict(corps=1.0, tete=1.0, cou_l=1.0, queue_l=1.0, pattes_l=1.0, pattes_r=1.0, aile=1.0)
        self.k = {a: b * FAMILLE[self.fam].get(a, 1.0) * self.e.get(a, 1.0) for a, b in base.items()}
        self.ex = set(self.e.get("extra", []))
        self.limbs, self.bones, self.lacets = [], [], []
        self.W = self.fam in AILE_W
        self.serp = self.fam == "Serpentin"
        self.cotes = 5 if self.fam == "Cristallin" else 10
        {"Serpentin": self.plan_serpent, "Raie": self.plan_raie, "Amphiptere": self.plan_amphiptere}.get(self.fam, self.plan_pattes)()
        self.crete()
        self.accessoires()

    def veut(self, x):
        return x in self.ex

    # ---------------- motif des écailles du corps
    def peau(self, t, a):
        """t 0 = queue, 1 = tête ; a angle (0 dessus, 180 dessous)."""
        dos = min(a, 360 - a)
        if dos > 142:
            return VENTRE
        m = self.e.get("motif", "uni")
        r = self.rnd.random()
        if m == "rayures" and int(t * 26) % 4 == 0 and dos < 120:
            return ACC if self.e.get("cornes") != "nemes" else ACC2
        if m == "taches" and r < 0.2 and dos < 125:
            return ACC if r < 0.13 else ACC2
        if m == "nebuleuse":
            return (CORPS, ACC, ACC2, PLAQUE)[self.rnd.choices(range(4), (5, 2.2, 1.2, 1.6))[0]]
        if m == "degrade":
            q = dos / 142 + self.rnd.uniform(-0.2, 0.2)
            if q < 0.32 or t < 0.12 + 0.1 * r:
                return ACC
            if q > 0.92:
                return VENTRE
        return (CORPS, 0) if dos > 105 else CORPS

    # ================ plans de corps
    def _corps(self, pts, radii, cou=11):
        """Corps de la queue à la nuque ; garde les repères pour la crête, les veines et les accessoires."""
        cad = self.c.tube(pts[: cou + 1], radii[: cou + 1], self.cotes, self.peau, 0, sub=2,
                          jit=0.02 if self.fam == "Cristallin" else 0.05, fixe=True)
        self.cadres = cad
        self.veines(cad, self.e.get("veines", 12 if not self.veut("fissures") else 24))

    def veines(self, cad, n):
        """Lignes brisées lumineuses posées sur les flancs."""
        r = self.rnd
        for _ in range(n):
            i = r.randrange(2, len(cad) - 2)
            a = math.radians(r.choice((-1, 1)) * r.uniform(25, 115))
            pts = []
            for _s in range(r.randint(3, 5)):
                p, t, u, s, R = cad[i]
                pts.append(p + (s * math.sin(a) * R[0] + u * math.cos(a) * R[1]) * 1.03)
                if r.random() < 0.6:
                    i = max(1, min(len(cad) - 2, i + r.choice((1, 1, -1))))
                a += math.radians(r.uniform(-28, 28))
            for p, q in zip(pts, pts[1:]):
                if (q - p).length > 0.05:
                    self.n.tube([p, q], [0.028, 0.028], 3, 0, 0, sub=1, jit=0)

    def plan_pattes(self):
        k, W = self.k, self.W
        B = [V(p) for p in ((0, 9.4, 2.3), (0, 8.1, 2.05), (0, 6.6, 2.0), (0, 5.0, 2.2), (0, 3.5, 2.5), (0, 2.1, 2.75), (0, 0.6, 2.95),
                            (0, -0.9, 3.15), (0, -1.9, 3.65), (0, -2.6, 4.45), (0, -3.05, 5.3), (0, -3.45, 5.95))]
        R = [0.08, 0.24, 0.38, 0.55, 0.78, 1.05, 1.2, 1.25, 1.05, 0.8, 0.68, 0.62]
        if W:
            B = [p + V((0, 0, 0.9 * max(0.0, min(1.0, (1.5 - p.y) / 4.0)))) for p in B]
        P = list(B)
        for i in range(5, -1, -1):
            P[i] = P[i + 1] + (B[i] - B[i + 1]) * (k["queue_l"] if i < 4 else 1)
        for i in range(7, 12):
            P[i] = P[i - 1] + (B[i] - B[i - 1]) * (k["cou_l"] if i > 8 else 1)
        R = [r * (k["corps"] if 3 < i < 9 else k["corps"] ** 0.6 * (k["tete"] ** 0.3 if i > 9 else 1)) for i, r in enumerate(R)]
        if self.fam == "Spectral":
            R = [r * (0.75 if i < 6 else 1) for i, r in enumerate(R)]
        # hauteur : les pattes gardent leurs directions, le corps monte ou descend pour toucher le sol
        LG = {1: [V((0.82, -1.0, 2.6)), V((1.05, -0.8, 1.45)), V((0.95, -1.25, 0.5)), V((0.95, -1.7, 0.22))],
              3: [V((0.95, 2.0, 2.4)), V((1.2, 1.2, 1.45)), V((1.1, 2.0, 0.62)), V((1.1, 1.45, 0.22))]}
        RL = {1: [0.62, 0.42, 0.3, 0.27], 3: [0.95, 0.58, 0.34, 0.3]}
        if self.fam == "Wyverne":
            LG = {3: [V((1.05, 1.6, 2.5)), V((1.35, 0.5, 1.5)), V((1.2, 1.4, 0.62)), V((1.2, 0.8, 0.22))]}
            RL = {3: [1.05, 0.62, 0.38, 0.33]}
        elif self.fam == "Spectral":
            LG, RL = {}, {}
        dz = 2.2 * (k["pattes_l"] - 1)
        P = [p + UP * dz for p in P]
        for t, q in LG.items():
            h = q[0] + UP * (2.2 * (k["pattes_l"] - 1))
            h.x *= 0.45 + 0.55 * k["corps"]
            LG[t] = [h] + [h + (p - q[0]) * k["pattes_l"] for p in q[1:]]
        self.P, self.R = P, R
        self.lat = 1.12
        self._corps(P, [(r * self.lat, r) for r in R])
        bas = V((0, 0, 0))
        # plaques ventrales et épaulettes
        for i in range(4, 9):
            p, r = P[i], R[i]
            self.c.plaque(p - UP * r * 0.93, -UP, (r * 1.0, 0.75), VENTRE, 0, (1, 0, 0), 0.07)
        self.tete_de(P[11], FWD, UP, k["tete"], 7, 8)
        self.colliers(P[11], P[9], R[9], 0)
        if self.fam == "Hydre":
            self.cous_lateraux()
        self.pattes(LG, RL)
        s = V((0.55, -0.8, 3.95)) if not W else V((0.6, -1.3, 4.6))
        s = V((s.x * (0.4 + 0.6 * k["corps"]), s.y, s.z + dz))
        self.ailes(s, V((0.75, 1.9, 3.1 + dz)), k["aile"])
        self.queue_bout(P[0], (P[0] - P[1]).normalized())
        # os : mêmes noms et directions que dragon_v2.py
        sp = P
        h0 = sp[10] + V((0, -0.2, 0.3)) * k["tete"]
        self.bones = [
            ("Racine", (0, 0.6, 0), (0, 0.6, 1.0), None), ("Bassin", sp[5], sp[6], "Racine"), ("Ventre", sp[6], sp[7], "Bassin"),
            ("Torse", sp[7], sp[8], "Ventre"), ("Cou1", sp[8], sp[9], "Torse"), ("Cou2", sp[9], h0, "Cou1"),
            ("Tete", h0, h0 + V((0, -1.9, 0.32)) * k["tete"], "Cou2"), ("Machoire", self.mach[0], self.mach[1], "Tete"),
            ("Queue1", sp[5], sp[4], "Bassin"), ("Queue2", sp[4], sp[3], "Queue1"), ("Queue3", sp[3], sp[2], "Queue2"),
            ("Queue4", sp[2], sp[1], "Queue3"), ("Queue5", sp[1], sp[0] + V((0, 1.5, 0.2)) * k["queue_l"], "Queue4")]
        for t, h, a, b in ((1, "Torse", ("Epaule", "AvantBras", "Main"), LG.get(1)), (3, "Bassin", ("Cuisse", "Tibia", "Pied"), LG.get(3))):
            if b:
                self.limbs += [(a[0], b[0], b[1], h), (a[1], b[1], b[2], a[0]), (a[2], b[2], b[3], a[1])]
        self.poitrail = (P[8] + V((0, -0.95, -0.25)) * R[8], V((0, -1, -0.15)), 0)
        self.centre, self.dessus = P[7], P[6] + UP * R[6]

    def pattes(self, LG, RL):
        c, kr = self.c, self.k["pattes_r"]
        oiseau = self.fam == "Plume"
        for tag, q in LG.items():
            for sd, t in ((1, tag), (-1, tag + 1)):
                p = [V((v.x * sd, v.y, v.z)) for v in q]
                r = [x * kr for x in RL[tag]]
                mat = (lambda u, a: CORPS if u < 0.55 else (ACC2 if oiseau else PLAQUE))
                c.tube(p, r, 5 if self.fam == "Cristallin" else 7, mat, t, sub=2, jit=0.05)
                m = p[0].lerp(p[1], 0.25)
                c.boule(m, (r[0] * 0.9, r[0] * 1.1, r[0] * 1.25), CORPS, t, jit=0.06)
                if self.e["dos"] in ("plaques", "engrenages", "carapace") or self.fam == "Behemoth":
                    nn = V((sd, 0, 0.35))
                    q0 = r[0] if self.fam != "Behemoth" else r[0] * 0.72
                    for z, g in ((0.45, 0.8), (-0.15, 1.0)):  # deux écailles d'armure superposées
                        c.plaque(m + nn.normalized() * r[0] * 0.95 + UP * z * q0, nn + UP * z * 0.5, (q0 * 0.95 * g, q0 * 0.8 * g), PLAQUE, t, (0, 1, 0), 0.07, 0.6)
                elif self.e["dos"] in ("cristaux", "givre"):
                    c.cristal(m + V((sd * 0.5, 0, 0.1)) * r[0], m + V((sd * 1.4, 0.5, 1.1)) * r[0], r[0] * 0.28, ACC, t)
                f = p[-1]
                if self.fam == "Behemoth":  # pied d'éléphant
                    c.boule(f + V((0, 0, 0.05)), (0.5 * kr ** 0.7, 0.55 * kr ** 0.7, 0.28), PLAQUE, t)
                else:
                    c.boule(f + V((0, -0.12, -0.02)), (0.33 * kr ** 0.5, 0.42, 0.19), PLAQUE if not oiseau else ACC2, t)
                g = 0.55 if oiseau else 0.36
                for j in (-1, 0, 1):
                    b = f + V((j * 0.18 * kr ** 0.7, -0.38, 0.0))
                    c.cone(b, b + V((j * 0.1, -g, -0.13)), 0.085, CORNE, t)
                if oiseau:
                    c.cone(f + V((0, 0.2, 0)), f + V((0, 0.65, -0.1)), 0.08, CORNE, t)

    def plan_serpent(self):
        N, k = 22, self.k
        P, R = [], []
        for i in range(N):
            t = i / (N - 1)
            if t < 0.8:
                u = t / 0.8
                a = math.radians(-200 + 470 * u)
                rr = 3.6 - 1.6 * u
                p = V((rr * math.sin(a), rr * math.cos(a), 0.7 + 6.0 * u ** 1.15))
            else:
                u = (t - 0.8) / 0.2
                p = P[-1] + V((0.15 * u, -1.0 - 1.1 * u, 0.55 - 0.45 * u)) * (1 if u > 0 else 0)
            r = 0.12 + 0.7 * math.sin(math.pi * min(1.0, t * 1.15)) ** 0.6
            P.append(p)
            R.append((max(r, 0.55) if t > 0.85 else r) * k["corps"])
        for i in range(N - 4, N):
            P[i] = P[i - 1] + (P[i] - P[i - 1]).normalized() * 1.05
        self.P, self.R, self.lat = P, R, 1.0
        self._corps(P, [(r, r * 0.95) for r in R], cou=N - 1)
        H = P[-1]
        f = (P[-1] - P[-2]).normalized()
        self.tete_de(H, f, UP, 1.0 * k["tete"], 7, 8)
        self.colliers(H, P[-3], R[-3], 0)
        self.queue_bout(P[0], (P[0] - P[1]).normalized())
        for i in (N - 7, 7):  # petites pattes griffues
            a = P[i]
            t = (P[i + 1] - P[i - 1]).normalized()
            s = t.cross(UP).normalized()
            for sd in (-1, 1):
                q = [a + s * sd * R[i] * 0.7 - UP * R[i] * 0.3, a + s * sd * (R[i] + 0.5) - UP * 0.75, a + s * sd * (R[i] + 0.4) - UP * 1.2 + t * 0.3]
                self.c.tube(q, [0.24, 0.16, 0.14], 5, PLAQUE, 0, sub=1)
                for j in (-1, 0, 1):
                    self.c.cone(q[2], q[2] + t * 0.4 + s * 0.14 * j - UP * 0.15, 0.07, CORNE, 0)
        self.bones = [("Racine", (0, 0, 0), (0, 0, 1.0), None)]
        prev, self.chaine = "Racine", []
        for j, i in enumerate(range(0, N - 1, 2)):
            n = f"Corps{j + 1}"
            self.bones.append((n, P[i], P[min(i + 2, N - 1)], prev))
            self.chaine.append(n)
            prev = n
        self.bones += [("Tete", H, H + f * 2.1 - UP * 0.08, prev), ("Machoire", H - UP * 0.34, H + f * 1.9 - UP * 0.42, "Tete")]
        q = P[17]
        self.poitrail = (P[19] - UP * R[19] * 0.95, f - UP * 0.6, 0)
        self.centre, self.dessus = P[14], q + UP * R[17]

    def plan_amphiptere(self):
        k = self.k
        P = [V(p) for p in ((0.3, 11.0, 1.2), (1.5, 9.3, 0.9), (1.4, 7.5, 0.9), (-0.4, 5.9, 1.1), (-1.5, 4.2, 1.5), (-1.0, 2.6, 2.0),
                            (0, 1.0, 2.7), (0, -0.5, 3.5), (0, -1.4, 4.4), (0, -1.9, 5.3), (0, -2.4, 6.0), (0, -3.1, 6.45))]
        R = [0.1, 0.28, 0.48, 0.68, 0.85, 0.98, 1.05, 1.08, 0.95, 0.78, 0.68, 0.62]
        R = [r * k["corps"] for r in R]
        self.P, self.R, self.lat = P, R, 1.05
        self._corps(P, [(r * 1.05, r) for r in R])
        for i in range(3, 10):
            t = (P[i + 1] - P[i - 1]).normalized()
            d = (-UP + t * UP.dot(t)).normalized()
            self.c.plaque(P[i] + d * R[i] * 0.93, d, (R[i] * 1.1, 0.8), VENTRE, 0, t.cross(UP), 0.07)
        self.tete_de(P[11], FWD, UP, 1.05 * k["tete"], 7, 8)
        self.colliers(P[11], P[9], R[9], 0)
        self.ailes(V((0.6, -0.9, 4.3)), V((0.8, 1.9, 2.8)), k["aile"] * 1.15)
        self.queue_bout(P[0], (P[0] - P[1]).normalized())
        self.bones_tronc(P)
        self.poitrail = (P[8] + V((0, -0.97, -0.3)) * R[8], V((0, -1, -0.3)), 0)
        self.centre, self.dessus = P[7], P[6] + UP * R[6]

    def bones_tronc(self, sp):
        h0 = sp[10] + (sp[11] - sp[10]) * 0.5
        self.bones = [
            ("Racine", (0, 0.6, 0), (0, 0.6, 1.0), None), ("Bassin", sp[5], sp[6], "Racine"), ("Ventre", sp[6], sp[7], "Bassin"),
            ("Torse", sp[7], sp[8], "Ventre"), ("Cou1", sp[8], sp[9], "Torse"), ("Cou2", sp[9], h0, "Cou1"),
            ("Tete", h0, h0 + V((0, -2.0, 0.2)), "Cou2"), ("Machoire", self.mach[0], self.mach[1], "Tete"),
            ("Queue1", sp[5], sp[4], "Bassin"), ("Queue2", sp[4], sp[3], "Queue1"), ("Queue3", sp[3], sp[2], "Queue2"),
            ("Queue4", sp[2], sp[1], "Queue3"), ("Queue5", sp[1], sp[0], "Queue4")]

    def plan_raie(self):
        k, c = self.k, self.c
        P = [V(p) for p in ((0, 10.6, 3.5), (0, 9.0, 3.15), (0, 7.3, 2.95), (0, 5.7, 2.9), (0, 4.2, 2.95), (0, 2.7, 3.0), (0, 1.2, 3.1),
                            (0, -0.3, 3.2), (0, -1.5, 3.3), (0, -2.2, 3.4), (0, -2.7, 3.5), (0, -3.1, 3.55))]
        RX = [0.06, 0.14, 0.2, 0.28, 0.5, 1.05, 1.5, 1.65, 1.4, 1.05, 0.85, 0.7]
        RZ = [0.06, 0.14, 0.2, 0.26, 0.4, 0.62, 0.8, 0.85, 0.75, 0.66, 0.6, 0.52]
        K = k["corps"]
        self.P, self.R, self.lat = P, [z * K for z in RZ], 1.9
        self._corps(P, [(x * K, z * K) for x, z in zip(RX, RZ)])
        self.tete_de(P[11], FWD, UP, 1.0 * k["tete"], 7, 8)
        # ailes : grande nappe bombée cousue aux flancs
        forme = self.e["ailes"].replace("raie_", "")
        env = 7.2 * k["aile"]
        nu, nv = (5, 3) if forme == "cristal" else (10, 4)
        def bord(u):
            if forme == "pointue":
                return -1.9 + 3.6 * u ** 1.4, 2.9 - 0.9 * u + 0.3 * math.sin(u * math.pi)
            if forme == "ronde":
                return -1.9 + 1.9 * (1 - math.sqrt(max(0, 1 - u * u))), 3.2 - 3.0 * (1 - math.sqrt(max(0, 1 - u * u)))
            if forme == "papillon":
                return -1.9 - 1.6 * math.sin(u * math.pi * 0.8), 3.0 + 1.7 * abs(math.sin(u * math.pi * 1.6)) - 1.2 * u
            if forme == "voile":
                return -1.9 + 2.2 * u ** 1.6, 3.2 + 1.5 * u + 0.8 * math.sin(u * 9)
            return -2.0 + 1.8 * u, 3.0 - 0.4 * u + (0.9 if int(u * 5) % 2 else 0)
        self.env = env
        for sd, tag in ((1, 5), (-1, 6)):
            vs, fs, mats = [], [], []
            for face in (1, -1):
                o = len(vs)
                for i in range(nu + 1):
                    u = i / nu
                    a, b = bord(u)
                    for j in range(nv + 1):
                        v = j / nv
                        ep = face * (0.42 * (1 - u) ** 1.2 * math.sin(math.pi * min(1, v * 1.05)) + 0.03) * K
                        z = 3.1 + 0.9 * u * u + 0.28 * math.sin(v * 3 + u * 6) * u + ep
                        jx = self.rnd.uniform(-0.12, 0.12) if forme == "cristal" and 0 < i < nu else 0
                        vs.append(V((sd * (0.75 * K + u * env + jx), a + (b - a) * v, z)))
                for i in range(nu):
                    for j in range(nv):
                        q = [o + i * (nv + 1) + j, o + (i + 1) * (nv + 1) + j, o + (i + 1) * (nv + 1) + j + 1, o + i * (nv + 1) + j + 1]
                        tri = [(q[0], q[1], q[2]), (q[0], q[2], q[3])] if (i + j) % 2 else [(q[0], q[1], q[3]), (q[1], q[2], q[3])]
                        for t in tri:
                            fs.append(t)
                            if face < 0:
                                m = VENTRE
                            elif j in (0, nv - 1) and nv > 2:
                                m = ACC
                            elif i >= nu - 2 and self.e["motif"] != "uni":
                                m = ACC2 if i == nu - 1 else MEMB
                            else:
                                m = (MEMB, CORPS, ACC, MEMB)[self.rnd.randrange(4)] if self.e["motif"] in ("nebuleuse", "taches") else \
                                    (ACC if self.e["motif"] == "rayures" and i % 3 == 1 else CORPS if i < nu * 0.4 else MEMB)
                            mats.append(m)
            c.add(vs, fs, lambda q: mats[q], tag)
            # nervures lumineuses et finitions du bord de fuite
            for q in range(1, 5):
                u = q / 5
                a, b = bord(u)
                a0, b0 = bord(u * 0.45)
                z = 3.1 + 0.9 * u * u + 0.14
                self.n.cone((sd * (0.75 * K + u * 0.45 * env), a0 + (b0 - a0) * 0.35, 3.25 + 0.3 * K), (sd * (0.75 * K + u * env), a + (b - a) * (0.3 + 0.1 * q), z + 0.06), 0.05, 0, tag, 3)
                p = V((sd * (0.75 * K + u * env), b - 0.25, 3.1 + 0.9 * u * u + 0.28 * math.sin(3 + u * 6) * u))
                if forme == "voile":
                    for w in (0, 1):
                        q0 = p + V((sd * 0.25 * w, 0, 0))
                        c.lame(q0, q0 + V((sd * 0.4, 2.2 + 0.6 * self.rnd.random(), -0.5 - 0.5 * w)), 0.22, 0.04, ACC if w else ACC2, tag, (1, 0, 0))
                elif forme == "cristal":
                    c.cristal(p - V((0, 0.4, 0)), p + V((sd * 0.5, 1.3, 0.1)), 0.26, (ACC, ACC2, PLAQUE, MEMB)[q - 1], tag)
                elif forme == "ronde":
                    self.n.boule(p + V((0, -0.9, 0.22)), 0.16, 0, tag, 5, 3)
                elif forme == "pointue" and q > 2:
                    c.lame(p, p + V((sd * 0.5, 2.6, -0.2)), 0.12, 0.04, ACC, tag, (1, 0, 0))
                elif forme == "papillon":
                    c.boule(p + V((0, -1.2, 0.3)), (0.5, 0.5, 0.1), ACC2, tag, 7, 3)
                    self.n.boule(p + V((0, -1.2, 0.38)), (0.25, 0.25, 0.08), 0, tag, 6, 3)
            # cornes céphaliques (marque des raies manta)
            h = P[11]
            c.corne([h + V((sd * 0.5, -0.1, -0.15)), h + V((sd * 0.95, -0.9, -0.2)), h + V((sd * 0.75, -1.7, -0.3))], 0.24, MEMB, 7)
        self.queue_bout(P[0], (P[0] - P[1]).normalized())
        self.bones_tronc(P)
        s, e, w, t = V((0.75, 0.2, 3.15)), V((0.75 + env * 0.38, 0.4, 3.25)), V((0.75 + env * 0.7, 0.7, 3.55)), V((0.75 + env, 1.2, 4.0))
        self.limbs += [("AileBras", s, e, "Torse"), ("AileAvantBras", e, w, "AileBras"), ("Doigt1", w, t, "AileAvantBras")]
        self.poitrail = (P[8] - UP * RZ[8] * K * 0.95 + V((0, -0.5, 0)), V((0, -0.4, -1)), 0)
        self.centre, self.dessus = P[7], P[6] + UP * RZ[6] * K

    def cous_lateraux(self):
        k, P = self.k, self.P
        for sd, tn, th, tm in ((1, 9, 10, 11), (-1, 12, 13, 14)):
            b = P[8] + V((sd * 0.55 * k["corps"], 0.15, 0.1))
            q = [b, b + V((sd * 0.95, -0.75, 0.95)), b + V((sd * 1.55, -1.35, 1.75)), b + V((sd * 1.8, -2.15, 2.1))]
            r = self.R[9]
            cad = self.c.tube(q, [r * 1.0, r * 0.82, r * 0.72, 0.5 * k["tete"]], self.cotes - 2, self.peau, tn, sub=3, jit=0.04, fixe=True)
            self.crete_sur(cad[2:-1:2], tn, 0.7)
            f = V((sd * 0.35, -1, -0.05)).normalized()
            m = self.mach
            self.tete_de(q[3], f, UP, k["tete"] * 0.86, th, tm)
            ml, self.mach = self.mach, m
            self.colliers(q[3], q[1], r * 0.8, tn)
            if sd > 0:
                self.limbs += [("CouA", q[0], q[1], "Torse"), ("CouB", q[1], q[2], "CouA"), ("TeteL", q[2], q[3] + f * 1.8 * k["tete"], "CouB"),
                               ("MachoireL", ml[0], ml[1], "TeteL")]

    # ================ tête
    def tete_de(self, O, f, up, s, tag, tagm):
        c, n, e = self.c, self.n, self.e
        f = V(f).normalized()
        sd_ = f.cross(up).normalized()      # +X pour f = -Y
        sd_ = sd_ if sd_.x >= 0 or abs(sd_.x) < 0.5 else -sd_
        u = sd_.cross(f).normalized()
        u = u if u.z > 0 else -u
        mus = e["museau"]
        lg = {"normal": 1.0, "court": 0.66, "long": 1.4, "bec": 0.8, "crane": 1.05, "large": 0.95}[mus]
        la = {"normal": 1.0, "court": 1.05, "long": 0.85, "bec": 0.85, "crane": 0.95, "large": 1.35}[mus]
        os_ = mus == "crane"
        peau = DENT if os_ else CORPS
        def h(a, b, d):
            """a avant, b côté, d haut (repère de la tête, échelle s)."""
            return O + (f * a + sd_ * b + u * d) * s
        self.h, self.htag, self.hs = h, tag, s
        arr = 0.68 if mus != "large" else 0.74
        ph = lambda t, a: (peau if min(a, 360 - a) < 125 else (VENTRE if not os_ else PLAQUE))
        # crâne + museau
        c.tube([h(-0.55, 0, 0.0), h(0.0, 0, 0.12), h(0.55, 0, 0.12), h(0.55 + 0.75 * lg, 0, -0.02), h(0.55 + 1.45 * lg, 0, -0.1)],
               [(0.45 * s, 0.45 * s), (arr * s, 0.66 * s), (arr * 0.92 * la ** 0.5 * s, 0.56 * s), (0.46 * la * s, 0.36 * s), (0.34 * la * s, 0.24 * s)],
               6 if self.fam == "Cristallin" else 8, ph, tag, sub=2, jit=0.03, ref=u)
        bout = 0.55 + 1.45 * lg
        # mâchoire articulée
        jw = 0.3 * la
        c.tube([h(0.1, 0, -0.38), h(0.55 + 0.4 * lg, 0, -0.5), h(bout - 0.15, 0, -0.44)], [(0.42 * s, 0.2 * s), (jw * s, 0.17 * s), (jw * 0.7 * s, 0.1 * s)],
               6, (lambda t, a: VENTRE if not os_ else DENT), tagm, sub=2, jit=0.02, ref=u)
        c.boule(h(0.6 + 0.35 * lg, 0, -0.32), (jw * 0.8 * s, 0.5 * lg * s if abs(f.y) > 0.7 else jw * s, 0.08 * s), GUEULE, tagm, 6, 3)
        self.mach = (h(0.1, 0, -0.34), h(bout - 0.1, 0, -0.44))
        if mus == "bec":
            c.tube([h(0.8, 0, 0.12), h(1.45, 0, 0.14), h(1.95, 0, -0.1), h(2.1, 0, -0.5)], [(0.4 * s, 0.34 * s), (0.28 * s, 0.26 * s), (0.17 * s, 0.17 * s), 0.02],
                   6, CORNE, tag, sub=2, jit=0.0, ref=u)
            c.cone(h(0.9, 0, -0.48), h(1.75, 0, -0.42), 0.2 * s, CORNE, tagm, 5)
        cr = {"crane": 1.15, "long": 1.1, "court": 0.6, "bec": 0.0}.get(mus, 1.0) * (1.9 if self.veut("defenses") else 1)
        for sg in (-1, 1):
            if cr:
                for q, (a, l) in enumerate(((0.97, 0.42), (0.78, 0.26), (0.6, 0.2))):
                    x = 0.55 + 1.45 * lg * a - 0.05
                    b = 0.3 * la * (1.25 - 0.3 * a)
                    if q == 0 or not self.veut("defenses"):
                        c.cone(h(x, sg * b, -0.2), h(x + 0.04, sg * b * 1.05, -0.2 - l * cr), 0.085 * s, DENT, tag)
            if self.veut("defenses"):  # défenses de mâchoire recourbées vers le haut
                c.corne([h(bout - 0.45, sg * 0.36 * la, -0.4), h(bout - 0.1, sg * 0.72 * la, -0.35), h(bout + 0.2, sg * 0.75 * la, 0.35)], 0.13 * s, DENT, tagm)
            # yeux : amande lumineuse dans une orbite sombre, arcade
            o = h(0.42, sg * arr * 0.86, 0.26)
            c.boule(o, 0.21 * s, SOMBRE, tag, 6, 3)
            o2 = o + (sd_ * sg * 0.1 + f * 0.05) * s
            g = 1.35 if self.fam == "Draconet" or mus == "court" else 1.0
            n.lame(o2 - f * 0.22 * s * g + u * 0.07 * s, o2 + f * 0.25 * s * g - u * 0.05 * s, 0.12 * s * g, 0.09 * s, 0, tag, u, 0.5)
            c.lame(h(0.02, sg * arr * 0.85, 0.5), h(0.78, sg * arr * 0.72, 0.42), 0.16 * s, 0.1 * s, PLAQUE if not os_ else DENT, tag, sd_ * sg + u * 0.4)
            # narine
            if mus != "bec":
                c.cone(h(bout - 0.35, sg * 0.17 * la, 0.1), h(bout - 0.15, sg * 0.2 * la, 0.24), 0.08 * s, PLAQUE, tag)
        self.cornes(h, s, f, u, sd_, tag)
        if e.get("pousse"):
            c.tube([h(0.1, 0, 0.7), h(0.05, 0, 1.2), h(0.15, 0, 1.6)], [0.07 * s, 0.05 * s, 0.04 * s], 5, CORNE, tag, sub=1)
            for sg in (-1, 1):
                c.lame(h(0.15, 0, 1.55), h(0.1, sg * 1.0, 2.0), 0.3 * s, 0.06 * s, ACC, tag, f)
        ex = self.veut
        if ex("trois_yeux"):
            n.lame(h(0.75, 0, 0.45), h(0.35, 0, 0.82), 0.16 * s, 0.1 * s, 0, tag, sd_, 0.5)
        if ex("barbillons"):
            for sg in (-1, 1):
                b = [h(bout - 0.3 - 0.35 * q * 0.9, sg * (0.34 + 0.95 * math.sin(q / 5 * 2.3)), -0.05 - 0.05 * q * q) for q in range(6)]
                c.tube(b, [0.07 * s * (1 - q / 6.5) for q in range(6)], 4, ACC, tag, sub=1, jit=0)
                n.boule(b[-1], 0.09 * s, 0, tag, 5, 3)
        if ex("masque"):
            c.plaque(h(1.0, 0, 0.42), u * 0.9 + f * 0.6, (1.5 * s, 1.15 * s), CORNE, tag, f, 0.07 * s, 0.7)
            for sg in (-1, 1):
                c.lame(h(0.5, sg * 0.3, 0.75), h(-0.1, sg * 0.6, 1.5), 0.2 * s, 0.07 * s, CORNE, tag, sd_)
            n.lame(h(1.25, 0, 0.52), h(0.6, 0, 0.82), 0.07 * s, 0.06 * s, 0, tag, sd_, 0.5)
        if ex("nemes"):
            for q in range(5):  # bandes du némès, alternées accent / accent2
                a = -0.1 - 0.16 * q
                for sg in (-1, 1):
                    c.plaque(h(a, sg * (0.62 + 0.07 * q), 0.25 - 0.34 * q), sd_ * sg + u * 0.35 - f * 0.1, (0.62 * s, 0.36 * s), ACC if q % 2 else ACC2, tag, f, 0.07 * s, 0.9)
                c.plaque(h(0.35 - 0.26 * q, 0, 0.78 - 0.02 * q * q), u, (0.3 * s, 1.15 * s), ACC2 if q % 2 else ACC, tag, f, 0.06 * s, 0.9)
            c.corne([h(0.5, 0, 0.75), h(0.8, 0, 1.1), h(0.65, 0, 1.45), h(0.9, 0, 1.55)], 0.11 * s, CORNE, tag)
        if ex("couronne_or"):
            for q in range(7):
                a = 2 * math.pi * q / 7
                b = h(-0.1 + 0.42 * math.cos(a), 0.5 * math.sin(a), 0.72)
                c.lame(b - u * 0.1 * s, b + (u * 0.65 + f * 0.14 * math.cos(a) + sd_ * 0.14 * math.sin(a)) * s, 0.14 * s, 0.06 * s, CORNE, tag, None, 0.35)
                n.boule(b + u * 0.12 * s + (f * math.cos(a) + sd_ * math.sin(a)) * 0.08 * s, 0.07 * s, 0, tag, 5, 3)
        if ex("halo") and tag == 7:
            c_ = h(-0.5, 0, 1.75 if e["cornes"] in ("aucune", "oreilles", "lame", "antennes") else 2.15)
            n.anneau(c_, u * 0.9 + f * -0.45, 0.95 * s, 0.09 * s, 0, tag, 18)
            for q in range(6):
                a = math.pi * 2 * q / 6
                d = (sd_ * math.cos(a) + (u * 0.45 - f * -0.9).normalized() * math.sin(a))
                n.cone(c_ + d * 1.05 * s, c_ + d * 1.4 * s, 0.07 * s, 0, tag, 4)
        if ex("disque") and tag == 7:
            c_ = h(-0.75, 0, 0.55)
            c.anneau(c_, f, 1.35 * s, 0.13 * s, CORNE, tag, 18, 0.6)
            for q in range(12):
                a = math.pi * 2 * q / 12
                d = sd_ * math.cos(a) + u * math.sin(a)
                if d.dot(u) > -0.55:
                    (n if q % 2 else c).lame(c_ + d * 1.45 * s, c_ + d * (2.35 if q % 2 == 0 else 2.0) * s, 0.16 * s, 0.06 * s, 0 if q % 2 else ACC, tag, f.cross(d))
        if ex("coeur") and tag != 7:
            pass

    def cornes(self, h, s, f, u, sd, tag):
        c, t = self.c, self.e["cornes"]
        m = CORNE
        for sg in (-1, 1):
            if t == "courbes":
                c.corne([h(0.05, sg * 0.4, 0.55), h(-0.5, sg * 0.75, 1.05), h(-1.15, sg * 0.85, 1.15), h(-1.6, sg * 0.7, 0.95)], 0.2 * s, m, tag)
            elif t == "droites":
                c.cone(h(0.0, sg * 0.36, 0.5), h(-0.75, sg * 0.75, 1.75), 0.2 * s, m, tag, 5)
                c.cone(h(-0.2, sg * 0.5, 0.2), h(-0.95, sg * 1.05, 0.55), 0.13 * s, m, tag, 5)
            elif t == "couronne":
                for q, (a, b, d) in enumerate(((-0.35, 0.25, 1.5), (-0.6, 0.65, 1.2), (-0.75, 1.0, 0.75))):
                    c.cone(h(0.05 - 0.1 * q, sg * (0.2 + 0.16 * q), 0.6 - 0.1 * q), h(a, sg * b, d + 0.35), (0.17 - 0.02 * q) * s, m, tag, 5)
            elif t == "ramure":
                a, b, d = h(-0.05, sg * 0.3, 0.55), h(-0.55, sg * 0.85, 1.4), h(-0.9, sg * 1.15, 2.3)
                c.corne([a, b, d], 0.15 * s, m, tag)
                for q0, q1 in ((0.45, (0.35, 0.75, 1.75)), (0.8, (-0.05, 1.5, 2.0)), (1.2, (-0.6, 0.55, 2.35)), (1.5, (-1.45, 1.5, 2.3))):
                    p = a.lerp(b, q0) if q0 < 1 else b.lerp(d, q0 - 1)
                    c.cone(p, h(q1[0], sg * q1[1], q1[2]), 0.08 * s, m, tag, 4)
            elif t == "belier":
                q = [h(0.0 - 0.62 * math.sin(a) * (1 - 0.08 * i), sg * (0.5 + 0.13 * i), 0.15 + 0.62 * math.cos(a) * (1 - 0.08 * i))
                     for i, a in enumerate(math.radians(-10 + 52 * i) for i in range(7))]
                c.corne(q, 0.25 * s, m, tag, 6)
            elif t == "multiples":
                for q in range(4):
                    c.cone(h(0.1 - 0.3 * q, sg * (0.28 + 0.12 * q), 0.6 - 0.14 * q), h(-0.8 - 0.35 * q, sg * (0.5 + 0.3 * q), 1.75 - 0.42 * q), (0.17 - 0.02 * q) * s, m, tag, 5)
            elif t == "antennes":
                p = [h(0.25, sg * 0.25, 0.55), h(0.35, sg * 0.5, 1.2), h(0.75, sg * 0.85, 1.6)]
                c.tube(p, [0.07 * s, 0.05 * s, 0.04 * s], 5, m, tag, sub=2, jit=0)
                self.n.boule(p[-1], 0.16 * s, 0, tag, 6, 4)
            elif t == "croissant":
                c.corne([h(-0.1, sg * 0.3, 0.5), h(-0.25, sg * 1.0, 0.95), h(-0.2, sg * 1.1, 1.65), h(-0.1, sg * 0.6, 2.2)], 0.2 * s, m, tag)
            elif t == "oreilles":
                c.lame(h(-0.1, sg * 0.42, 0.45), h(-0.35, sg * 0.95, 1.6), 0.36 * s, 0.1 * s, CORPS, tag, f)
                c.lame(h(-0.02, sg * 0.46, 0.5), h(-0.25, sg * 0.92, 1.35), 0.22 * s, 0.1 * s, ACC2, tag, f)
        if t == "lame":
            c.lame(h(1.0, 0, 0.2), h(0.1, 0, 1.9), 0.3 * s, 0.1 * s, m, tag, f)
            c.lame(h(0.3, 0, 0.5), h(-0.9, 0, 1.35), 0.22 * s, 0.08 * s, m, tag, f)

    def colliers(self, haut, bas, r, tag):
        """Crinière / collerette autour du cou."""
        t, c, rnd, s = self.e.get("cou", "aucune"), self.c, self.rnd, self.k["tete"] ** 0.5
        if t == "aucune":
            return
        ax = (haut - bas).normalized()
        av = -ax if not self.serp else -ax
        sdv = ax.cross(UP)
        sdv = sdv.normalized() if sdv.length > 0.2 else V((1, 0, 0))
        dv = sdv.cross(ax).normalized()
        dv = dv if dv.z > 0 or dv.y > 0 else -dv
        n = {"fourrure": 46, "plumes": 40, "eclats": 30, "flammes": 28, "feuilles": 30, "petales": 18}[t]
        if tag:
            n = int(n * 0.6)
        for i in range(n):
            if t == "petales":
                rg, nb = divmod(i, 9)
                a, q = 2 * math.pi * (nb + rg * 0.5) / 9, 0.25 + 0.25 * rg
            else:
                a, q = math.radians(-155 + 310 * ((i * 0.618) % 1)), rnd.random()
            o = sdv * math.sin(a) + dv * math.cos(a)
            b = haut.lerp(bas, q) + o * (0.42 + 0.2 * q) * s + o * max(0, r - 0.75) * q
            l = rnd.uniform(0.8, 1.2) * s
            d = (o * 0.7 + av * 0.75).normalized()
            m = ACC if rnd.random() < 0.6 else ACC2
            if t == "eclats":
                c.cone(b, b + d * l * 1.6, 0.17, m, tag, 4, 0.5)
            elif t == "flammes":
                (self.n if i % 4 == 0 else c).cone(b, b + (d + UP * 0.35) * l * 1.5, 0.2, 0 if i % 4 == 0 else m, tag, 4, 0.6)
            elif t == "plumes":
                c.lame(b, b + (d * 0.9 + av * 0.35) * l * 1.15, 0.22, 0.05, m if q > 0.35 else MEMB, tag)
            elif t == "feuilles":
                c.lame(b, b + d * l * 1.1, 0.3, 0.04, ACC if i % 3 else PLAQUE, tag)
            elif t == "fourrure":
                c.cone(b, b + (d * 0.8 + av * 0.2) * l * 0.95, 0.2, (VENTRE, ACC, VENTRE)[i % 3], tag, 4, 0.7)
            else:
                c.lame(b, b + (o * 1.1 + av * 0.15) * l * 1.35, 0.42, 0.05, ACC if rg else ACC2, tag)

    # ================ ailes
    def ailes(self, S, attache, ech):
        t = self.e.get("ailes", "aucune")
        if t == "aucune":
            # moignons : petites nageoires d'épaule, pour garder une silhouette lisible
            return
        O = V((0.55, -0.8, 3.95))
        E, W = S + (V((2.4, -0.2, 5.0)) - O) * ech, S + (V((3.9, -0.6, 5.8)) - O) * ech
        T = [S + (V(p) - O) * ech for p in ((6.8, 0.05, 6.2), (6.5, 1.8, 5.0), (5.3, 3.0, 4.0), (3.7, 3.45, 3.4))]
        self.limbs += [("AileBras", S, E, "Torse"), ("AileAvantBras", E, W, "AileBras")] + \
                      [(f"Doigt{i + 1}", W, p, "AileAvantBras") for i, p in enumerate(T)]
        for sd, tag in ((1, 5), (-1, 6)):
            mx = lambda p: V((p.x * sd, p.y, p.z))
            self.aile(t, mx(S), mx(E), mx(W), [mx(p) for p in T], mx(attache), sd, tag, ech)
            if self.e.get("double"):
                # seconde paire, plus petite, en arrière et plus bas, portée par les mêmes os
                dec = V((sd * 0.0, 1.3, -0.35))
                q = lambda p: mx(S) + (mx(p) - mx(S)) * 0.68 + dec + V((0, 0, -0.9 * ech * ((p.x - S.x) / (6.3 * ech))))
                self.aile(t, q(S), q(E), q(W), [q(p) for p in T], mx(attache) + V((0, 0.6, -0.2)), sd, tag, ech * 0.68)

    def aile(self, t, s, e, w, T, ba, sd, tag, k):
        c, n = self.c, self.n
        bras = {"lames": PLAQUE, "cristal": ACC, "energie": PLAQUE}.get(t, CORPS)
        c.tube([s, e, w], [0.27 * k ** 0.5, 0.2 * k ** 0.5, 0.13 * k ** 0.5], 6, bras, tag, sub=2, jit=0.03)
        haut = lambda p, q: p.lerp(q, 0.5) + UP * 0.2
        c.plaque(haut(s, e), V((0, 0.1, 1)), ((e - s).length * 0.5, 0.36), PLAQUE, tag, e - s, 0.07)
        N = V((0, 0, 1))
        def arc(a, b, m=4, creux=0.22):
            mid = (a + b) / 2
            inw = (w - mid).normalized()
            return [a.lerp(b, q / m) + inw * (a - b).length * creux * 4 * (q / m) * (1 - q / m) for q in range(m + 1)]
        def secteur(ap, bord, mat, anneaux=2):
            vs, fs = [ap], []
            for r in range(anneaux):
                vs += [ap.lerp(p, (r + 1) / anneaux) for p in bord]
            m = len(bord)
            for j in range(m - 1):
                fs.append((0, 1 + j, 2 + j))
                for r in range(anneaux - 1):
                    a = 1 + r * m + j
                    fs += [(a, a + m, a + m + 1), (a, a + m + 1, a + 1)]
            c.feuille(vs, fs, 0.05, mat, tag)
        def eventail():
            """Directions des rémiges : de la pointe (T0) au corps."""
            return T

        if t in ("membrane", "dechiquetee", "nageoires"):
            cr = {"membrane": 0.2, "dechiquetee": 0.42, "nageoires": 0.1}[t]
            for i, p in enumerate(T):
                c.cone(w, p, 0.11 * k ** 0.5, CORNE if t != "nageoires" else ACC2, tag, 4)
                if t != "dechiquetee" or i % 2 == 0:
                    n.cone(w.lerp(p, 0.08) + UP * 0.07, w.lerp(p, 0.95) + UP * 0.04, 0.04, 0, tag, 3)
            for i in range(3):
                secteur(w, arc(T[i], T[i + 1], 5 if t == "dechiquetee" else 4, cr), (lambda q: MEMB) if t != "nageoires" else (lambda q: (MEMB, ACC)[q % 2]))
            secteur(w, arc(T[3], ba, 5, cr * 0.7) + [ba.lerp(s, q / 3) for q in (1, 2, 3)], MEMB)
            secteur(e, [s, w], MEMB, 1)
            c.cone(w, w + V((sd * 0.15, -0.6, 0.5)) * k ** 0.5, 0.12, CORNE, tag, 4)
            if t == "dechiquetee":  # lambeaux
                for i in range(3):
                    p = T[i].lerp(T[i + 1], 0.3)
                    p = p.lerp(w, 0.12)
                    c.lame(p, p + V((sd * 0.1, 0.9, -0.5)) * k, 0.12, 0.03, MEMB, tag, (1, 0, 0))
        elif t in ("plumes", "feuilles"):
            fe = t == "feuilles"
            lg, nb = (0.5, 7) if fe else (0.36, 11)
            for i in range(nb):  # rémiges primaires (main)
                u = i / (nb - 1) * 3
                j = min(2, int(u))
                p = T[j].lerp(T[j + 1], u - j)
                m = (ACC if i % 2 else MEMB) if fe else (MEMB if i > 1 else ACC)
                if self.id == "SeigneurDesSaisons":
                    m = (ACC, PLAQUE, ACC2, MEMB)[i * 4 // nb]
                c.lame(w.lerp(p, 0.02), p, lg * k, 0.05, m, tag, None, 0.6)
            pts = [w.lerp(e, q / 4) for q in range(1, 5)] + [e.lerp(s, q / 4) for q in range(1, 5)]
            for i, p in enumerate(pts):  # secondaires (bras)
                l = (3.1 - 0.16 * i) * k * (0.85 if fe else 1)
                c.lame(p, p + V((sd * (0.55 - 0.06 * i), 1, -0.42)).normalized() * l, lg * k * 1.05, 0.05, (ACC if i % 2 else MEMB), tag, None, 0.6)
            cov = [w.lerp(T[0], 0.18), w, w.lerp(e, 0.35), w.lerp(e, 0.7), e, e.lerp(s, 0.35), e.lerp(s, 0.7)]
            for i, p in enumerate(cov):  # couvertures
                c.lame(p + UP * 0.1, p + V((sd * (0.5 - 0.07 * i), 1, -0.32)).normalized() * 1.5 * k + UP * 0.12, lg * k * 1.1, 0.06, ACC2 if not fe else PLAQUE, tag, None, 0.55)
            if not fe:
                n.cone(w + UP * 0.12, T[0] * 0.92 + w * 0.08 + UP * 0.06, 0.05, 0, tag, 3)
            else:
                for i in (0, 2):
                    n.cone(w + UP * 0.1, w.lerp(T[i], 0.85) + UP * 0.07, 0.04, 0, tag, 3)
        elif t == "energie":
            for i in range(6):
                u = i / 5 * 3
                j = min(2, int(u))
                p = T[j].lerp(T[j + 1], u - j)
                a = w.lerp(p, 0.16)
                n.lame(a, p, 0.3 * k, 0.05, 0, tag, None, 0.55)
                c.lame(w, w.lerp(p, 0.6) + UP * 0.1, 0.2 * k, 0.07, ACC if i % 2 else ACC2, tag, None, 0.35)
            for i, q in enumerate((0.2, 0.55, 0.9)):
                a = w.lerp(e, q) if i < 2 else e.lerp(s, 0.3)
                d = V((sd * (0.45 - 0.12 * i), 1, -0.45)).normalized()
                n.lame(a + d * 0.45 * k, a + d * (2.7 - 0.3 * i) * k, 0.26 * k, 0.05, 0, tag, None, 0.5)
                c.boule(a, 0.2 * k, PLAQUE, tag, 6, 3)
        elif t == "cristal":
            for i in range(8):
                u = i / 7 * 3
                j = min(2, int(u))
                p = T[j].lerp(T[j + 1], u - j)
                c.cristal(w, w.lerp(p, 1.0 if i % 2 == 0 else 0.78), (0.3 if i % 2 == 0 else 0.22) * k, (MEMB, ACC, VENTRE, MEMB)[i % 4], tag, 4)
            for i, q in enumerate((0.35, 0.8, 1.3, 1.7)):
                a = w.lerp(e, q) if q < 1 else e.lerp(s, q - 1)
                c.cristal(a, a + V((sd * (0.5 - 0.1 * i), 1, -0.4)).normalized() * (2.6 - 0.25 * i) * k, 0.26 * k, ACC if i % 2 else MEMB, tag, 4)
            n.cone(w + UP * 0.2, w.lerp(T[0], 0.9) + UP * 0.12, 0.05, 0, tag, 3)
            n.cone(w + UP * 0.15, w.lerp(T[2], 0.85) + UP * 0.12, 0.05, 0, tag, 3)
        elif t == "papillon":
            ctr = e.lerp(w, 0.5)
            lobe1 = [w, T[0] + UP * 0.6 * k, T[0].lerp(T[1], 0.45) + V((sd * 0.5, 0, 0.1)) * k, T[1], T[1].lerp(T[2], 0.6)]
            lobe2 = [T[2].lerp(T[1], 0.15), T[2] + V((sd * 0.3, 0.5, -0.3)) * k, T[3] + V((0, 0.4, -0.2)) * k, ba.lerp(T[3], 0.55), ba]
            for lb, m in ((lobe1, MEMB), (lobe2, ACC)):
                P, _ = lisser(lb, [(0, 0)] * len(lb), 2)
                secteur(ctr, P, (lambda m: lambda q: m if q % 7 else ACC2)(m), 3)
                g = sum(lb, V((0, 0, 0))) / len(lb)
                n.boule(g + UP * 0.12, (0.42 * k, 0.42 * k, 0.07), 0, tag, 7, 3)
            secteur(e, [s, w], MEMB, 1)
            for p in (T[0] + UP * 0.6 * k, T[1], T[2]):
                c.cone(ctr, ctr.lerp(p, 0.95), 0.07, PLAQUE, tag, 4)
        elif t == "lames":
            for i in range(5):
                u = i / 4 * 3
                j = min(2, int(u))
                p = T[j].lerp(T[j + 1], u - j)
                c.lame(w, p, 0.34 * k, 0.07, (PLAQUE, MEMB)[i % 2], tag, None, 0.72)
                n.cone(w.lerp(p, 0.15) + UP * 0.1, w.lerp(p, 0.72) + UP * 0.1, 0.035, 0, tag, 3)
            for i, q in enumerate((0.4, 0.9, 1.5)):
                a = w.lerp(e, q) if q < 1 else e.lerp(s, q - 1)
                c.lame(a, a + V((sd * (0.5 - 0.1 * i), 1, -0.4)).normalized() * (2.8 - 0.3 * i) * k, 0.32 * k, 0.07, (MEMB, PLAQUE)[i % 2], tag, None, 0.7)
            for p in (e, w):
                c.boule(p, 0.28 * k, ACC, tag, 6, 4)

    # ================ queue
    def queue_bout(self, p, d):
        c, n, t, k = self.c, self.n, self.e["queue"], (0.75 + 0.25 * self.k["corps"])
        s = d.cross(UP).normalized()
        u = s.cross(d).normalized()
        u = u if u.z > 0 else -u
        q = lambda a, b, h: p + (d * a + s * b + u * h) * k
        if t == "pointe":
            c.lame(q(-0.3, 0, 0), q(1.6, 0, 0.1), 0.55, 0.16, ACC, 0, s, 0.35)
        elif t == "massue":
            c.boule(q(0.35, 0, 0), 0.72 * k, PLAQUE, 0, 8, 5, 0.08)
            for i in range(9):
                a, b = 2.4 * i, math.acos(1 - 2 * (i + 0.5) / 9)
                v = d * math.cos(b) + (s * math.cos(a) + u * math.sin(a)) * math.sin(b)
                c.cone(q(0.35, 0, 0) + v * 0.6 * k, q(0.35, 0, 0) + v * 1.15 * k, 0.16 * k, CORNE, 0, 4)
        elif t == "eventail":
            for i in range(-3, 4):
                c.lame(q(-0.2, 0, 0), q(2.1 - 0.12 * abs(i), i * 0.55, 0.15), 0.3, 0.05, ACC if i % 2 else ACC2, 0, s, 0.65)
                if i % 2 == 0:
                    n.boule(q(1.45 - 0.08 * abs(i), i * 0.39, 0.2), (0.13, 0.13, 0.08), 0, 0, 5, 3)
        elif t == "flamme":
            for i in range(9):
                a = i * 2.4
                o = s * math.cos(a) + u * math.sin(a)
                b = q(-0.2, 0, 0) + o * 0.2
                (n if i % 3 == 0 else c).lame(b, b + (d * 1.2 + o * 0.45 + UP * 0.5) * (1.0 + 0.35 * (i % 3)) * k, 0.3, 0.14, 0 if i % 3 == 0 else (ACC, ACC2)[i % 2], 0)
        elif t == "lame":
            c.lame(q(-0.2, 0, 0), q(2.3, 0, 0.5), 0.5, 0.09, CORNE, 0, u, 0.4)
            n.cone(q(0.2, 0.0, 0.0) + s * 0.1, q(1.9, 0, 0.4) + s * 0.04, 0.05, 0, 0, 3)
        elif t == "double":
            for sg in (-1, 1):
                c.corne([q(-0.4, 0, 0), q(0.6, sg * 0.55, 0.15), q(1.7, sg * 0.75, 0.1)], 0.24 * k, CORPS, 0)
                c.lame(q(1.3, sg * 0.72, 0.1), q(2.2, sg * 0.85, 0.1), 0.26, 0.1, ACC, 0, s)
        elif t == "plumet":
            for i in range(14):
                a = i * 2.4
                o = s * math.cos(a) + u * math.sin(a)
                b = q(-0.7 + 0.05 * i, 0, 0)
                c.lame(b, b + (d * 1.5 + o * 0.6) * k, 0.24, 0.07, (ACC, ACC2, VENTRE)[i % 3], 0)
        elif t == "cristal":
            for i in range(6):
                a = i * 2.4
                o = s * math.cos(a) + u * math.sin(a)
                c.cristal(q(-0.3, 0, 0), q(-0.3, 0, 0) + (d * (1.7 if i == 0 else 1.0) + o * (0 if i == 0 else 0.75)) * k, 0.22 * k, (ACC, ACC2)[i % 2], 0)
        elif t == "feuille":
            for a, b in ((2.0, 0), (1.2, 0.95), (1.2, -0.95)):
                c.lame(q(0, 0, 0), q(a, b, 0.15), 0.5, 0.07, ACC, 0, s, 0.55)
            n.cone(q(0, 0, 0.1), q(1.8, 0, 0.22), 0.045, 0, 0, 3)
        elif t == "faux":
            pts = [q(-0.3, 0, -0.1), q(0.5, 0, 0.8), q(0.2, 0, 1.8), q(-0.9, 0, 2.3)]
            c.tube(pts, [(0.07, 0.35), (0.07, 0.5), (0.06, 0.36), (0.02, 0.03)], 4, CORNE, 0, sub=3, jit=0, ref=(0, 1, 0))
            n.tube([a + s * 0.0 + d * 0.0 for a in pts], [0.045, 0.06, 0.05, 0.02], 3, 0, 0, sub=3, jit=0)
        elif t == "boucle":
            c.anneau(q(1.0, 0, 0.1), s, 0.85 * k, 0.2 * k, ACC, 0, 14)
            n.boule(q(1.0, 0, 0.1), 0.34 * k, 0, 0, 7, 4)

    # ================ dos
    def crete(self):
        i0, i1 = 2, len(self.cadres) - (4 if self.serp else 3)
        cad = self.cadres[i0:i1]
        # creux de selle : la crête s'interrompt sous le cavalier (espèces montables)
        self.assise = min(self.cadres, key=lambda x: (x[0] - self.P[12 if self.serp else 6]).length)
        if not CATALOGUE[self.id]["saddleCompatible"] or self.e["dos"] in ("arbre", "carapace", "lisse"):
            self.crete_sur(cad, 0, 1.0, True)
            return
        creux = [i for i, x in enumerate(cad) if (x[0] - self.assise[0]).length < 1.55 * max(1.0, self.assise[4][1])]
        rmax = max(x[4][1] for x in cad)
        for bout in (cad[: creux[0]], cad[creux[-1] + 1:]):
            if len(bout) > 1:
                self.crete_sur(bout, 0, 1.0, True, rmax)

    def crete_sur(self, cad, tag, k, principal=False, rmax=None):
        c, n, t, rnd = self.c, self.n, self.e["dos"], self.rnd
        L_ = len(cad)
        rmax = rmax or max(x[4][1] for x in cad)
        for i, (p, tg, u, s, (rx, rz)) in enumerate(cad):
            q = rz / rmax
            b = p + u * rz * 0.88
            ar = -tg  # vers la queue
            if t == "plaques":
                c.plaque(b + u * 0.05, u, (rx * 1.25, rz * 0.95), PLAQUE, tag, s, 0.08)
                c.lame(b, b + (u * 0.9 + ar * 0.5) * (0.35 + 0.5 * q) * k, 0.2, 0.08, ACC, tag, tg)
            elif t == "epines":
                c.cone(b, b + (u + ar * 0.65) * (0.45 + 0.95 * q) * k, 0.13 + 0.13 * q, ACC if i % 2 else CORNE, tag, 4, 0.45, tg)
            elif t in ("cristaux", "givre"):
                for j in range(2 if q > 0.4 else 1):
                    o = (u + s * rnd.uniform(-0.6, 0.6) + ar * rnd.uniform(0, 0.7)).normalized()
                    f = rnd.uniform(0.6, 1.5) * (0.35 + q) * k
                    if t == "cristaux":
                        c.cristal(b, b + o * f, 0.12 + 0.16 * q, (ACC, ACC2, VENTRE)[rnd.randrange(3)], tag)
                    else:
                        c.cone(b, b + o * f * 1.1, 0.12 + 0.18 * q, (ACC, VENTRE, MEMB)[rnd.randrange(3)], tag, 4)
            elif t == "rochers":
                if q > 0.3 or i % 2 == 0:
                    c.boule(b + s * rnd.uniform(-0.4, 0.4) * rx, (0.2 + 0.42 * q * rnd.uniform(0.7, 1.1),) * 2 + (0.15 + 0.32 * q,), (PLAQUE, ACC, PLAQUE)[i % 3], tag, 6, 4, 0.18)
                    if self.veut("fissures"):
                        n.boule(b + s * rnd.uniform(-0.5, 0.5) * rx + u * 0.02, (0.3 * q + 0.05,) * 2 + (0.12,), 0, tag, 5, 3)
            elif t == "feuilles":
                for sg in (-1, 0, 1):
                    c.lame(b, b + (u * 0.8 + ar * 0.7 + s * sg * 0.75) * (0.4 + 0.75 * q) * k, 0.2 + 0.12 * q, 0.04, ACC if sg else PLAQUE, tag)
            elif t == "flammes":
                m = i % 3
                (n if m == 0 else c).lame(b - u * 0.1, b + (u * 1.0 + ar * 0.75) * (0.5 + 1.0 * q) * (1.15 if m else 0.85) * k, 0.18 + 0.12 * q, 0.1, 0 if m == 0 else (ACC, ACC2)[m - 1], tag, tg)
            elif t == "fleurs":
                if i % 2 == 0:
                    ct = b + u * 0.12
                    for j in range(6):
                        a = 2 * math.pi * j / 6
                        o = s * math.cos(a) + tg * math.sin(a)
                        c.lame(ct, ct + (o + u * 0.45) * (0.35 + 0.4 * q) * k, 0.17 + 0.1 * q, 0.04, ACC2 if self.id == "Yggdrake" else ACC, tag, o.cross(u))
                    n.boule(ct + u * 0.14, 0.13 + 0.06 * q, 0, tag, 5, 3)
                else:
                    for sg in (-1, 1):
                        c.lame(b, b + (s * sg + u * 0.3 + ar * 0.3) * (0.4 + 0.4 * q), 0.2, 0.04, MEMB, tag)
            elif t == "bulles":
                r = (0.14 + 0.3 * q) * rnd.uniform(0.7, 1.1)
                o = s * rnd.uniform(-0.55, 0.55) * rx
                (n if i % 3 == 0 else c).boule(b + o, r * (0.75 if i % 3 == 0 else 1), 0 if i % 3 == 0 else (ACC, ACC2)[i % 2], tag, 7, 4)
            elif t == "champignons":
                if i % 2 == 0 or q > 0.6:
                    o = b + s * rnd.uniform(-0.5, 0.5) * rx
                    h = (0.25 + 0.65 * q) * rnd.uniform(0.7, 1.15) * k
                    c.tube([o - u * 0.1, o + u * h], [0.1 + 0.07 * q, 0.07 + 0.05 * q], 5, ACC2, tag, sub=1, jit=0)
                    r = 0.22 + 0.36 * q * rnd.uniform(0.7, 1.1)
                    c.boule(o + u * h, (r, r, r * 0.62), ACC, tag, 8, 4)
                    for j in range(4):
                        a = j * 1.7 + i
                        c.boule(o + u * (h + r * 0.42) + (s * math.cos(a) + tg * math.sin(a)) * r * 0.55, r * 0.15, ACC2, tag, 5, 3)
            elif t == "engrenages":
                if i % 2 == 0 and q > 0.25:
                    r = 0.28 + 0.5 * q
                    ct = b + u * r * 0.4
                    c.anneau(ct, s, r, 0.11, ACC if i % 4 else ACC2, tag, 12, 1.2)
                    for j in range(8):
                        a = 2 * math.pi * j / 8
                        o = u * math.cos(a) + tg * math.sin(a)
                        c.plaque(ct + o * (r + 0.14), o, (0.17, 0.2), ACC if i % 4 else ACC2, tag, s, 0.08, 0.85)
                    n.boule(ct, r * 0.3, 0, tag, 6, 3)
                else:
                    c.plaque(b + u * 0.03, u, (rx * 1.0, rz * 0.6), PLAQUE, tag, s, 0.06)
        if not principal:
            return
        milieu = cad[int(L_ * (0.36 if not self.serp else 0.7))]  # arbre sur la croupe, derrière la selle
        if t == "voile":
            P = [x for x in cad]
            vs, fs = [], []
            for i, (p, tg, u, s, (rx, rz)) in enumerate(P):
                h = (0.35 + 1.75 * (rz / rmax) ** 1.2) * (1.0 if i % 2 == 0 else 0.78) * k
                vs += [p + u * rz * 0.85, p + u * (rz * 0.85 + h) - tg * h * 0.35]
                c.cone(vs[-2], vs[-1] + u * 0.15, 0.08, CORNE, 0, 4)
            for i in range(len(P) - 1):
                fs += [(2 * i, 2 * i + 2, 2 * i + 1), (2 * i + 1, 2 * i + 2, 2 * i + 3)]
            c.feuille(vs, fs, 0.05, lambda q: (ACC, MEMB, ACC2, ACC)[q % 4], 0)
            for i in range(1, len(P) - 1, 2):
                n.cone(vs[2 * i] + P[i][3] * 0.06, vs[2 * i].lerp(vs[2 * i + 1], 0.85) + P[i][3] * 0.06, 0.04, 0, 0, 3)
        elif t == "arbre":
            p, tg, u, s, (rx, rz) = milieu
            b = p + u * rz * 0.8
            h = 2.1 if self.fam == "Behemoth" else 1.3
            tr = [b, b + V((0.15, 0.1, 0.45)) * h, b + V((-0.1, 0.25, 0.9)) * h, b + V((0.1, 0.3, 1.25)) * h]
            c.tube(tr, [0.42, 0.3, 0.24, 0.16], 6, CORNE, 0, sub=2, jit=0.06)
            for sg, a in ((1, 0.2), (-1, 0.6), (1, 1.0)):
                c.cone(tr[1].lerp(tr[2], a), tr[2] + V((sg * 0.9, 0.2 * sg, 0.5)) * h * 0.8, 0.13, CORNE, 0, 5)
            for i, (x, y, z, r) in enumerate(((0, 0.3, 1.6, 0.75), (0.75, 0.1, 1.25, 0.55), (-0.75, 0.4, 1.3, 0.58), (0.15, 1.0, 1.3, 0.5), (-0.1, -0.45, 1.35, 0.5))):
                c.boule(b + V((x, y, z)) * h, (r * h * 0.75, r * h * 0.75, r * h * 0.6), (ACC, ACC2, PLAQUE, ACC, ACC2)[i] if self.id == "SeigneurDesSaisons" else (ACC, ACC2, ACC)[i % 3], 0, 7, 5, 0.16)
            for i in range(7):
                a = i * 2.4
                n.boule(b + V((math.cos(a) * 0.95, math.sin(a) * 0.8 + 0.3, 1.2 + 0.12 * i)) * h, 0.1, 0, 0, 5, 3)
            for x in cad[2::2]:
                if (x[0] - self.assise[0]).length < 1.6:
                    continue
                c.lame(x[0] + x[2] * x[4][1] * 0.85, x[0] + x[2] * (x[4][1] + 0.5) - x[1] * 0.5, 0.2, 0.04, ACC, 0)
        elif t == "carapace":
            m = [x for x in cad if x[4][1] > 0.62 * rmax]
            for i, (p, tg, u, s, (rx, rz)) in enumerate(m):
                for sg in (-1, 1):
                    for a in (28, 68):
                        o = (u * math.cos(math.radians(a)) + s * sg * math.sin(math.radians(a))).normalized()
                        c.plaque(p + V((0, 0, 0)) + u * math.cos(math.radians(a)) * rz * 1.1 + s * sg * math.sin(math.radians(a)) * rx * 1.1, o,
                                 (rz * 0.85, rx * 0.72), (PLAQUE, ACC)[(i + a // 40) % 2] if self.id != "LOrigineFelee" else CORPS, 0, tg, 0.1, 0.82)
                if i < len(m) - 1:
                    a, b = p + u * rz * 1.17, m[i + 1][0] + m[i + 1][2] * m[i + 1][4][1] * 1.17
                    n.tube([a, b], [0.06, 0.06], 4, 0, 0, sub=1, jit=0)

    # ================ accessoires de corps
    def accessoires(self):
        c, n, ex, rnd = self.c, self.n, self.veut, self.rnd
        p, d, tag = self.poitrail
        d = V(d).normalized()
        K = self.k["corps"]
        if ex("coeur"):
            a = d.orthogonal().normalized()
            b = d.cross(a)
            r = 0.34 * (0.7 + 0.3 * K)
            n.add([p + d * r * 0.9] + [p + (a * math.cos(t) + b * math.sin(t)) * r for t in (math.pi / 3 * q for q in range(6))] + [p - d * 0.1],
                  [(0, 1 + q, 1 + (q + 1) % 6) for q in range(6)] + [(7, 1 + (q + 1) % 6, 1 + q) for q in range(6)], 0, 0)
            c.anneau(p, d, r * 1.25, r * 0.22, CORNE, 0, 12)
        R = (2.4 + 0.5 * K) * (1.15 if self.serp or self.fam == "Raie" else 1)
        if ex("anneaux"):
            for q, (nv, rr) in enumerate(((V((0.2, 0.22, 1)), R * 1.05), (V((-0.28, -0.12, 1)), R * 1.28))):
                n.anneau(self.centre, nv, rr, 0.07, 0, 15, 26, 0.6)
                c.anneau(self.centre, nv, rr + 0.22, 0.09, ACC if q == 0 else ACC2, 15, 26, 0.4)
        if ex("planetes"):
            for q in range(4):
                a = math.radians(40 + 90 * q)
                o = self.centre + V((math.cos(a) * R * 1.1, math.sin(a) * R * 0.95, 1.0 + 0.55 * math.sin(a * 2)))
                r = (0.3, 0.2, 0.26, 0.17)[q]
                (n if q % 2 else c).boule(o, r, 0 if q % 2 else ACC2, 15, 7, 5)
                if q == 0:
                    c.anneau(o, (0.3, 0.2, 1), r * 1.8, 0.05, ACC, 15, 14, 0.4)
        if ex("brume"):
            for q in range(10):
                a = q * 2.4
                i = rnd.randrange(1, max(3, len(self.cadres) // 2))
                x = self.cadres[i]
                o = x[0] - UP * x[4][1] + V((math.cos(a) * 0.5, math.sin(a) * 0.4, 0))
                c.cone(o, o + V((math.cos(a) * 0.5, 0.9, -0.7 - 0.4 * rnd.random())), 0.22, MEMB if q % 2 else ACC, 0, 4, 0.6)
        if ex("cotes"):
            for x in self.cadres[len(self.cadres) // 2 - 1: -6]:
                q, tg, u, s, (rx, rz) = x
                for sg in (-1, 1):
                    pts = [q + (s * sg * math.sin(a) * rx * 1.12 + u * math.cos(a) * rz * 1.12) for a in (math.radians(b) for b in (15, 60, 105, 145))]
                    c.tube(pts, [0.12, 0.11, 0.1, 0.05], 5, DENT, 0, sub=1, jit=0)
                c.boule(q + u * rz * 1.08, 0.18, DENT, 0, 6, 3)
        if ex("cape"):
            x = self.cadres[-5]
            vs, fs = [], []
            for i in range(5):
                for j in range(7):
                    a = math.radians(-75 + 25 * j)
                    l = i / 4
                    vs.append(x[0] + V((math.sin(a) * (1.0 + 0.5 * l), 0.5 + 3.4 * l, math.cos(a) * 0.9 - 1.5 * l * l - (0.35 if i == 4 and j % 2 else 0))))
            for i in range(4):
                for j in range(6):
                    q = i * 7 + j
                    fs += [(q, q + 1, q + 8), (q, q + 8, q + 7)]
            c.feuille(vs, fs, 0.06, lambda q: (MEMB, ACC)[(q // 3) % 2], 0)
        if ex("chaines"):
            for i in range(5, len(self.cadres) - 3, 4):
                q, tg, u, s, (rx, rz) = self.cadres[i]
                for j in range(8):
                    a = 2 * math.pi * j / 8
                    c.anneau(q + s * math.sin(a) * rx * 1.1 + u * math.cos(a) * rz * 1.1, tg if j % 2 else u, 0.17, 0.045, CORNE, 0, 6)
        if ex("enclume"):
            x = self.cadres[9]  # enclume sur la croupe, derrière la selle
            o = x[0] + UP * (x[4][1] + 0.1)
            c.plaque(o + UP * 0.1, UP, (1.0, 1.0), ACC2, 0, (1, 0, 0), 0.16, 0.7)
            c.plaque(o + UP * 0.42, UP, (0.7, 0.6), PLAQUE, 0, (1, 0, 0), 0.2, 1.0)
            c.plaque(o + UP * 0.78, UP, (0.95, 1.9), CORNE, 0, (1, 0, 0), 0.18, 0.95)
            c.cone(o + V((0, -0.9, 0.82)), o + V((0, -1.9, 0.88)), 0.34, CORNE, 0, 6)
            n.boule(o + V((0, 0.2, 0.98)), (0.3, 0.5, 0.07), 0, 0, 7, 3)
        if ex("glitch"):
            for q in range(26):
                x = rnd.choice(self.cadres[3:-2])
                a = rnd.uniform(0, 6.28)
                f = rnd.uniform(1.05, 1.9)
                o = x[0] + x[3] * math.sin(a) * x[4][0] * f + x[2] * math.cos(a) * x[4][1] * f
                (n if q % 5 == 0 else c).bloc(o, rnd.uniform(0.12, 0.36), 0 if q % 5 == 0 else (CORPS, ACC, ACC2, PLAQUE)[q % 4], 0)
        if ex("aiguilles"):  # cadran d'horloge porté au-dessus du dos
            o = self.centre + UP * 2.2
            nv = V((-0.35, -0.9, 0.12)).normalized()
            x, y = nv.cross(UP).normalized(), UP
            c.anneau(o, nv, 1.7, 0.13, CORNE, 15, 24, 0.7)
            for q in range(12):
                a = math.pi * 2 * q / 12
                v = x * math.cos(a) + y * math.sin(a)
                (n if q % 3 == 0 else c).cone(o + v * 1.52, o + v * (1.1 if q % 3 == 0 else 1.28), 0.08, 0 if q % 3 == 0 else ACC, 15, 4)
            n.lame(o, o + y * 1.15, 0.12, 0.05, 0, 15, x)
            c.lame(o, o + x * 0.8 + y * 0.25, 0.14, 0.06, ACC, 15, y)
            c.boule(o, 0.16, CORNE, 15, 6, 4)

    # ================ assemblage
    def os_permis(self, tag):
        if self.serp:
            return {7: ["Tete"], 8: ["Machoire"], 15: ["Corps6"]}.get(tag, self.chaine)
        noms = {b[0] for b in self.squelette}
        ax = ["Bassin", "Ventre", "Torse", "Cou1", "Cou2", "Tete", "Queue1", "Queue2", "Queue3", "Queue4", "Queue5"]
        if tag == 0:
            return ax
        if tag in (7, 8, 15):
            return [{7: "Tete", 8: "Machoire", 15: "Torse"}[tag]]
        if tag in (9, 10, 11, 12, 13, 14):
            cote = ".L" if tag < 12 else ".R"
            return {0: ["Torse", "CouA" + cote, "CouB" + cote, "TeteL" + cote], 1: ["TeteL" + cote], 2: ["MachoireL" + cote]}[(tag - 9) % 3]
        cote = ".L" if tag % 2 else ".R"
        l = {1: ["Torse", "Epaule", "AvantBras", "Main"], 3: ["Bassin", "Cuisse", "Tibia", "Pied"],
             5: ["Torse", "AileBras", "AileAvantBras", "Doigt1", "Doigt2", "Doigt3", "Doigt4"]}[tag if tag % 2 else tag - 1]
        return [q if q in noms else q + cote for q in l if q in noms or q + cote in noms]

    def construire(self):
        dans = {b[0] for b in self.bones}
        sq = [(n, tuple(a), tuple(b), p, False) for n, a, b, p in self.bones]
        for n, a, b, p in self.limbs:
            for cote, sg in ((".L", 1), (".R", -1)):
                sq.append((n + cote, (a[0] * sg, a[1], a[2]), (b[0] * sg, b[1], b[2]), p if p in dans else p + cote, False))
        self.squelette = sq
        arm = L.armature("Squelette", sq)
        corps, neon = self.c.objet("Corps"), self.n.objet("Neon")
        uv = corps.data.uv_layers.new(name="UVMap")
        g = I.GRILLE
        for poly, m, q in zip(corps.data.polygons, self.c.mat, self.c.nu):
            x, y = I.cellule(self.id, m, q)
            for li in poly.loop_indices:
                # petit triangle au centre de la cellule (un point unique donnerait des tangentes nulles)
                j = li - poly.loop_start
                uv.data[li].uv = ((x + 0.5 + 0.12 * math.cos(j * 2.1)) / g, 1 - (y + 0.5 + 0.12 * math.sin(j * 2.1)) / g)
        neon.data.uv_layers.new(name="UVMap")
        corps.data.materials[0] = materiau_palette()
        neon.data.materials[0] = materiau_neon(I.neon(self.id))
        for o in (corps, neon):
            L.weight_by_segments(o, arm, lambda co, t: self.os_permis(t))
        tri = [L.tri_count(o) for o in (corps, neon)]
        return arm, corps, neon, tri


def materiau_palette():
    m = bpy.data.materials.new("Palette")
    m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    t = m.node_tree.nodes.new("ShaderNodeTexImage")
    t.image = bpy.data.images.load(os.path.join(ROOT, "blender", "dragons_v3", "Palette_Color.png"), check_existing=True)
    t.interpolation = "Closest"
    m.node_tree.links.new(t.outputs[0], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = 0.5
    return m

def materiau_neon(hx):
    col = [((int(hx[i:i + 2], 16) / 255) ** 2.2) for i in (0, 2, 4)]
    m = bpy.data.materials.new("Neon")
    m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*col, 1)
    b.inputs["Emission Color"].default_value = (*col, 1)
    b.inputs["Emission Strength"].default_value = 1.6
    return m


# ================================================================ animations (Hydre, Amphiptère, Raie)
X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)

def animer(arm, fam, seulement=None):
    P0 = L.Poser(arm)
    noms = {b.name for b in arm.data.bones}
    raie, amphi = fam == "Raie", fam == "Amphiptere"
    act = {}

    def cle(f, *ds):
        out = {}
        for d in ds:
            for k, v in d.items():
                if k == "__root_loc":
                    out[k] = v
                elif k in noms:
                    out[k] = out.get(k, []) + v
        P0.key(f, out)

    def ailes(up=0, sweep=0, fore=0, fingers=0, spread=0, fold=0):
        p = {}
        for c, g in ((".L", 1), (".R", -1)):
            p["AileBras" + c] = [(Y, -g * up), (Z, g * sweep)]
            p["AileAvantBras" + c] = [(Y, -g * fore), (Z, -g * fold)]
            for i in range(4):
                p[f"Doigt{i + 1}{c}"] = [(Y, -g * fingers), (Z, g * (spread * (i - 1.5) + fold * (0.95 + 0.02 * i)))]
        return p

    def queue(ph, a=8.0, pas=0.7, x=0.0):
        return {f"Queue{i + 1}": [(Z, a * math.sin(ph - i * pas)), (X, x)] for i in range(5)}

    def tetes(ph, a=1.0, gueule=0.0, recul=0.0):
        """Les trois têtes de l'hydre vivent décalées l'une de l'autre."""
        d = {}
        for c, g, dec in ((".L", 1, 1.7), (".R", -1, 3.6)):
            d["CouA" + c] = [(X, a * 5 * math.sin(ph + dec) + recul), (Z, a * g * 6 * math.sin(ph * 1 + dec * 0.6))]
            d["CouB" + c] = [(X, a * 4 * math.sin(ph + dec + 0.8)), (Z, a * g * 5 * math.sin(ph + dec))]
            d["TeteL" + c] = [(X, -a * 5 * math.sin(ph + dec)), (Z, a * 8 * math.sin(ph + dec + 1))]
            d["MachoireL" + c] = [(X, -max(gueule, 7 * max(0, math.sin(ph * 2 + dec)) ** 6))]
        return d

    def replie():
        d = {}
        for c in (".L", ".R"):
            d.update({"Cuisse" + c: [(X, 55)], "Tibia" + c: [(X, 25)], "Pied" + c: [(X, 40)], "Epaule" + c: [(X, 45)],
                      "AvantBras" + c: [(X, -75)], "Main" + c: [(X, 40)]})
        return d

    repos_ailes = dict(up=12, fore=-6) if raie else dict(up=20, sweep=62, fold=95, fingers=-6, spread=-1) if amphi else \
        dict(up=28, sweep=78, fold=150, fingers=-8, spread=-1)
    pi2 = 2 * math.pi

    def boucle(nom, fin, pas, f):
        if seulement and nom not in seulement:
            return
        a = L.new_action(arm, nom)
        for i in range(0, fin + 1, pas):
            f(i, i / fin * pi2)
        act[nom] = a

    if raie:
        boucle("Repos", 48, 4, lambda i, ph: cle(i, ailes(up=9 * math.sin(ph), fore=9 * math.sin(ph - 1), fingers=9 * math.sin(ph - 2)), queue(ph, 6), {"Tete": [(Z, 6 * math.sin(ph))], "__root_loc": (0, 0, 0.3 * math.sin(ph + 2))}))
        boucle("Vol", 32, 2, lambda i, ph: cle(i, ailes(up=26 * math.cos(ph), fore=24 * math.cos(ph - 1), fingers=26 * math.cos(ph - 1.9)), queue(ph, 10), {"Torse": [(X, 4 * math.sin(ph))], "Tete": [(X, -4 * math.sin(ph))], "__root_loc": (0, 0, 0.35 * math.sin(ph))}))
        boucle("Plane", 48, 6, lambda i, ph: cle(i, ailes(up=12 + 3 * math.sin(ph), fore=-5, fingers=8 * math.sin(ph)), queue(ph, 5), {"Racine": [(Y, 12 * math.sin(ph))]}))
    elif amphi:
        boucle("Repos", 48, 4, lambda i, ph: cle(i, ailes(**repos_ailes), queue(ph, 5), {"Cou1": [(X, 4 * math.sin(ph))], "Cou2": [(Z, 4 * math.sin(ph))], "Tete": [(X, -4 * math.sin(ph)), (Z, 6 * math.sin(ph))]}))
        boucle("Vol", 24, 2, lambda i, ph: cle(i, ailes(up=40 * math.cos(ph), sweep=6 * math.sin(ph), fore=22 * math.cos(ph - 0.9), fingers=16 * math.cos(ph - 1.5), spread=4), queue(ph, 13, 0.9), {"Bassin": [(X, 14)], "Cou1": [(X, 14)], "Tete": [(X, -26)], "__root_loc": (0, 0, 0.35 * math.sin(ph))}))
        boucle("Plane", 48, 6, lambda i, ph: cle(i, ailes(up=10 + 4 * math.sin(ph), fore=-4, fingers=6, spread=3), queue(ph, 9, 0.9), {"Bassin": [(X, 14)], "Racine": [(Y, 9 * math.sin(ph))], "Cou1": [(X, 14)], "Tete": [(X, -26)]}))
    else:
        boucle("Repos", 48, 4, lambda i, ph: cle(i, ailes(**repos_ailes), queue(ph, 7, x=4), tetes(ph), {"Cou1": [(X, 3 * math.sin(ph))], "Tete": [(X, -2 * math.sin(ph)), (Z, 6 * math.sin(ph))]}))
        boucle("Vol", 24, 2, lambda i, ph: cle(i, ailes(up=42 * math.cos(ph), sweep=6 * math.sin(ph), fore=22 * math.cos(ph - 0.9), fingers=16 * math.cos(ph - 1.5), spread=4), replie(), queue(ph, 9, x=4), tetes(ph, 0.8, recul=12), {"Cou1": [(X, 22)], "Tete": [(X, -22)], "__root_loc": (0, 0, 0.35 * math.sin(ph))}))
        boucle("Plane", 48, 6, lambda i, ph: cle(i, ailes(up=10 + 4 * math.sin(ph), fore=-4, fingers=6, spread=3), replie(), queue(ph, 5, x=3), tetes(ph, 0.8, recul=10), {"Racine": [(Y, 9 * math.sin(ph))], "Cou1": [(X, 20)], "Tete": [(X, -20)]}))
    if not seulement:
        a = L.new_action(arm, "Rugissement")
        for f, g, t in ((0, 0, 0), (10, 8, -14), (16, 32, 12), (30, 32, 14), (40, 0, 0)):
            cle(f, ailes(**(repos_ailes if f in (0, 40) else dict(up=45, sweep=20, fold=30) if not raie else dict(up=28, fore=14, fingers=10))), queue(f / 5, 10),
                tetes(f / 6, 1.2, g * 0.9, t), {"Cou1": [(X, t * 0.6)], "Cou2": [(X, t * 0.4)], "Machoire": [(X, -g)]})
        act["Rugissement"] = a
        a = L.new_action(arm, "Presentation")
        for f, up, ouv, g, tour, z in ((0, 0, 0, 0, 0, 0), (14, 20, 0.5, 0, 0, -0.1), (26, 38, 1, 8, 0, 0.1), (38, 32, 1, 34, 15, 0.15), (52, 30, 1, 30, -12, 0.15), (72, 34, 1, 0, 0, 0.05)):
            w = dict(repos_ailes) if f == 0 else dict(up=up, sweep=-8 * ouv if ouv == 1 else 30, fore=10, fingers=8, spread=4) if not raie else dict(up=up, fore=12, fingers=10)
            cle(f, ailes(**w), queue(f / 6, 9), tetes(f / 7, 1.2, g * 0.9, -6 * ouv), {"Cou1": [(X, -6 * ouv)], "Tete": [(Z, tour)], "Machoire": [(X, -g)], "__root_loc": (0, 0, z)})
        act["Presentation"] = a
    for a in act.values():
        L.cyclic_ease(a)
    return act


def scene_apercu(scene, objs, chemin, res):
    for o in list(bpy.data.objects):
        if o.type in ("LIGHT", "CAMERA") or o.name.startswith("SolAp"):
            bpy.data.objects.remove(o, do_unlink=True)
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = int(os.environ.get("SAMPLES", "20"))
    scene.cycles.use_denoising = True
    scene.view_settings.view_transform = "Standard"
    w = scene.world or bpy.data.worlds.new("Ciel")
    scene.world = w
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value = (0.32, 0.40, 0.55, 1)
    bg.inputs[1].default_value = 0.75
    sun = bpy.data.lights.new("Soleil", "SUN")
    sun.energy = 2.6
    so = L.link(bpy.data.objects.new("Soleil", sun))
    so.rotation_euler = (math.radians(42), 0, math.radians(-38))
    lo, hi = V((1e9,) * 3), V((-1e9,) * 3)
    dg = bpy.context.evaluated_depsgraph_get()
    for o in objs:
        ev = o.evaluated_get(dg)
        for co in ev.bound_box:
            q = o.matrix_world @ V(co)
            lo, hi = V(map(min, lo, q)), V(map(max, hi, q))
    c, r = (lo + hi) / 2, (hi - lo).length / 2
    ang = float(os.environ.get("ANGLE", "-38"))
    d = V((math.sin(math.radians(ang)), -math.cos(math.radians(ang)), 0.38)).normalized()
    L.camera(scene, c + d * r * 2.75 , c, 62)
    L.render(scene, chemin, (res, res))


def assise(d, corps):
    """Hauteur du dos au-dessus de l'os de selle et demi-largeur du corps, en fraction de la plus grande dimension."""
    vs = [v.co for v in corps.data.vertices]
    grand = max(max(v[i] for v in vs) - min(v[i] for v in vs) for i in range(3))
    rx, rz = d.assise[4]
    haut = rz * {"carapace": 1.25, "plaques": 1.05}.get(d.e["dos"], 0.98)
    return haut / grand, rx / grand


def ecrire_assises(a):
    """Config lue par MountFx (une ligne par espèce montable)."""
    chemin = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "src", "ReplicatedStorage", "Shared", "Config", "Assises.luau")
    li = ["--!strict", "-- GÉNÉRÉ par blender/scripts/dragon_especes.py (PACK) : ne pas modifier à la main.",
          "-- Assise du cavalier par espèce, en fraction de la plus grande dimension du corps :",
          "-- up = dos au-dessus de l'os de selle, large = demi-largeur du corps.", "",
          "local Assises: { [string]: { up: number, large: number } } = {"]
    li += [f"	{s} = {{ up = {u:.4f}, large = {w:.4f} }}," for s, (u, w) in sorted(a.items()) if CATALOGUE[s]["saddleCompatible"]]
    with open(chemin, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(li + ["}", "", "return Assises", ""]))


def main():
    a = sys.argv[sys.argv.index("--") + 1:]
    out = os.path.abspath(a[0])
    os.makedirs(os.path.join(out, "apercus"), exist_ok=True)
    ids = [i for i in I.IDS if "tous" in a or i in a[1:] or CATALOGUE[i]["archetype"] in a[1:]]
    res = int(os.environ.get("RES", "420"))
    bilan = {}
    pack = int(os.environ.get("PACK", "0"))
    if pack:
        assises = {}
        os.makedirs(os.path.join(out, "packs"), exist_ok=True)
        ids = [i for i in ids if not I.ESPECES[i].get("reference")]
        for k in range(0, len(ids), pack):
            L.reset()
            objs = []
            # tous à l'origine : un écartement décale les os de liaison à l'import Roblox
            for sid in ids[k:k + pack]:
                d = Dragon(sid)
                arm, corps, neon, tri = d.construire()
                arm.name, corps.name, neon.name = "Os_" + sid, sid, sid + "_Neon"
                objs += [arm, corps, neon]
                assises[sid] = assise(d, corps)
            L.export_fbx(os.path.join(out, "packs", f"Lot_{k // pack + 1:02d}.fbx"), objs, actions=False)
            print("[lot]", k // pack + 1, ids[k:k + pack], flush=True)
        ecrire_assises(assises)
        return
    for sid in ids:
        scene = L.reset()
        d = Dragon(sid)
        arm, corps, neon, tri = d.construire()
        assert max(tri) < 20000, (sid, tri)
        bilan[sid] = tri
        print(f"[dragon] {sid} {d.fam} triangles {tri[0]}+{tri[1]} os {len(arm.data.bones)}", flush=True)
        if os.environ.get("FBX") != "0":
            L.export_fbx(os.path.join(out, sid + ".fbx"), [arm, corps, neon], actions=False)
        special = d.fam in ("Hydre", "Amphiptere", "Raie")
        if os.environ.get("BLEND") == "1" and special:
            acts = animer(arm, d.fam)
            arm.animation_data.action = acts["Repos"]
            bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out, f"Anims_{d.fam}.blend"))
        if os.environ.get("RENDU") != "0":
            scene_apercu(scene, [corps, neon], os.path.join(out, "apercus", sid + ".png"), res)
    json.dump(bilan, open(os.path.join(out, "apercus", "triangles.json" if "tous" in a else "triangles_lot.json"), "w"), indent=1)


if __name__ == "__main__":
    main()
