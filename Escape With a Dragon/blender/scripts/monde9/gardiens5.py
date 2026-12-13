# -*- coding: utf-8 -*-
"""Phase 9, lot 3 (V5, contrôle qualité « gardiens V3 » du 2026-12-12) : 12 gardiens-boss sculptés, procéduraux.

Différences avec gardiens9 (V2/V4, conservé pour revenir en arrière) :
- formes continues (« loft » le long d'une colonne : corps, cou, queue, pattes, crâne, mâchoire) au lieu de sphères et
  de cylindres juxtaposés ; muscles, carène dorsale, ventre plat à écailles annelées ;
- tête sculptée : crâne, arcades, orbites, yeux à pupille fendue, naseaux, crocs, joues, mâchoire séparée ;
- pattes digitigrades (arrière) et plantigrades (avant), doigts, griffes courbes, plaques de coude ;
- ailes à doigts et membrane festonnée, à plumes étagées (rémiges, couvertures), cristallines ou d'énergie ;
- pièces animables séparées : Corps, Tete(n), Machoire(n), AileG/AileD, PatteAVG/AVD/ARG/ARD, Queue1/Queue2, Anneaux.
Face vers -Y, sol à z = 0. Aucune génération payante.
"""
import math, random, zlib
import bmesh
from mathutils import Vector as V, Matrix
import lib9 as L

H = L.hexc
TAU = math.tau


# ------------------------------------------------------------------ outils
def sh(c, k):
    return L.shade(c, k)


def mix(a, b, t):
    return tuple(x + (y - x) * t for x, y in zip(a, b))


def catmull(pts, k):
    """Rééchantillonne une polyligne en k points (Catmull-Rom)."""
    pts = [V(p) for p in pts]
    if len(pts) == 2:
        return [pts[0].lerp(pts[1], i / (k - 1)) for i in range(k)]
    ext = [pts[0] * 2 - pts[1]] + pts + [pts[-1] * 2 - pts[-2]]
    out = []
    segs = len(pts) - 1
    for i in range(k):
        u = i / (k - 1) * segs
        s = min(int(u), segs - 1)
        t = u - s
        p0, p1, p2, p3 = ext[s], ext[s + 1], ext[s + 2], ext[s + 3]
        t2, t3 = t * t, t * t * t
        out.append(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t3))
    return out


def interp(vals, k):
    return [x.x for x in catmull([V((v, 0, 0)) for v in vals], k)]


def rot_to(d, up=V((0, 0, 1))):
    """Matrice qui envoie -Y local sur d (sans roulis)."""
    d = V(d).normalized()
    return (-d).to_track_quat("Y", "Z").to_matrix().to_4x4()


def merge(dst, src, M=None):
    """Fusionne src dans dst (couleurs et matériaux conservés)."""
    M = M or Matrix.Identity(4)
    vm = {v: dst.bm.verts.new(M @ v.co) for v in src.bm.verts}
    for f in src.bm.faces:
        try:
            nf = dst.bm.faces.new([vm[v] for v in f.verts])
        except ValueError:
            continue
        for a, b in zip(f.loops, nf.loops):
            b[dst.col] = a[src.col]
        k = f.material_index
        if k > 0 and k - 1 < len(src.matlist):
            mat = src.matlist[k - 1]
            if mat.name not in dst.mats:
                dst.mats[mat.name] = len(dst.matlist)
                dst.matlist.append(mat)
            nf.material_index = dst.mats[mat.name] + 1
    src.bm.free()


class Style:
    """Palette d'une pièce : dos, ventre, motif d'écailles, bande dorsale."""

    def __init__(self, c, belly=None, dorsal=None, scale_k=0.96, band=0.88, stripe=None, stripe_every=0):
        self.c, self.belly, self.dorsal = c, belly, dorsal or sh(c, 0.78)
        self.scale_k, self.band, self.stripe, self.stripe_every = scale_k, band, stripe, stripe_every

    def col(self, i, j, s, n):
        if self.belly is not None and s < -0.42:
            return sh(self.belly, 1.0 if i % 2 == 0 else self.band)
        if s > 0.82:
            return self.dorsal
        if self.stripe is not None and self.stripe_every and (i // 2) % self.stripe_every == 0 and s > 0.1:
            return self.stripe
        c = self.c if (i + j) % 2 == 0 else sh(self.c, self.scale_k)
        # ombre douce vers le ventre (lecture des volumes)
        return sh(c, 0.86 + 0.14 * (s + 1) / 2)


def loft(m, pts, rx, rz, style, n=12, k=None, ref=V((0, 0, 1)), ridge=0.0, flat=0.0, flat_top=0.0, jitter=0.035,
         cap0=True, cap1=True, tip0=0.0, tip1=0.0, seed=0, mat=None, twist=0.0):
    """Surface continue le long d'une colonne : pts (centres), rx/rz (demi-largeur/hauteur à chaque centre)."""
    k = k or max(4, len(pts) * 3)
    P = catmull(pts, k)
    RX, RZ = interp(rx, k), interp(rz, k)
    rnd = random.Random(seed)
    rings = []
    ref = V(ref)
    for i, p in enumerate(P):
        t = (P[min(i + 1, k - 1)] - P[max(i - 1, 0)]).normalized()
        sd = t.cross(ref)
        if sd.length < 1e-4:
            sd = t.cross(V((0, 1, 0)))
        sd.normalize()
        up = sd.cross(t).normalized()
        ring = []
        for j in range(n):
            a = j / n * TAU + twist
            ca, sa = math.cos(a), math.sin(a)
            x, z = ca * RX[i], sa * RZ[i]
            if sa > 0:
                z += RZ[i] * ridge * sa ** 6
                z *= 1 - flat_top * sa
            else:
                z *= 1 - flat * (-sa)
            r = 1 + rnd.uniform(-jitter, jitter)
            ring.append(m.bm.verts.new(p + (sd * x + up * z) * r))
        rings.append((ring, t))
    faces = []
    for i in range(k - 1):
        r0, r1 = rings[i][0], rings[i + 1][0]
        for j in range(n):
            j1 = (j + 1) % n
            f = m.bm.faces.new((r0[j], r0[j1], r1[j1], r1[j]))
            a = (j + 0.5) / n * TAU + twist
            m._paint([f], style.col(i, j, math.sin(a), n), mat)
            faces.append(f)
    for end, (cap, tip) in ((0, (cap0, tip0)), (k - 1, (cap1, tip1))):
        if not cap:
            continue
        ring, t = rings[end]
        c = P[end] + t * (tip * (1 if end else -1))
        cv = m.bm.verts.new(c)
        for j in range(n):
            j1 = (j + 1) % n
            f = m.bm.faces.new((ring[j], ring[j1], cv) if end else (ring[j1], ring[j], cv))
            m._paint([f], style.col(end, j, math.sin((j + 0.5) / n * TAU + twist), n), mat)
            faces.append(f)
    return P, faces


def claw(m, base, d, length, r, col, curl=0.5, mat=None):
    """Griffe / corne / croc courbe : 3 segments effilés."""
    d = V(d).normalized()
    side = d.cross(V((0, 0, 1)))
    if side.length < 1e-3:
        side = V((1, 0, 0))
    bend = side.cross(d).normalized()
    pts = [V(base)]
    dd = d.copy()
    for q in range(3):
        dd = (dd + bend * curl * 0.45).normalized()
        pts.append(pts[-1] + dd * length / 3)
    st = Style(col, scale_k=0.94)
    loft(m, pts, [r, r * 0.75, r * 0.45, r * 0.08], [r, r * 0.75, r * 0.45, r * 0.08], st, n=6, k=6, jitter=0.0,
         tip1=r * 0.3, ref=bend, mat=mat)


def horn(m, base, ctrl, r, col, n=7, mat=None, ridged=True):
    """Corne torsadée le long de points de contrôle (bagues de croissance)."""
    st = Style(col, scale_k=0.82 if ridged else 0.95)
    rr = [r * (1 - q / (len(ctrl))) + 0.02 for q in range(len(ctrl) + 1)]
    loft(m, [V(base)] + [V(c) for c in ctrl], rr, rr, st, n=n, k=10 + 2 * len(ctrl), jitter=0.02, tip1=r * 0.5,
         ref=V((1, 0, 0)), mat=mat)


def plate(m, center, normal, along, w, l, th, col, mat=None, bevel=0.5):
    """Plaque d'armure biseautée (dessus plus petit que la base)."""
    nrm, al = V(normal).normalized(), V(along).normalized()
    sd = al.cross(nrm).normalized()
    c = V(center)
    base = [c + sd * w * x + al * l * y for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    top = [c + nrm * th + sd * w * x * (1 - bevel) + al * l * (y * (1 - bevel) + 0.12) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    vb = [m.bm.verts.new(p) for p in base]
    vt = [m.bm.verts.new(p) for p in top]
    fs = [m.bm.faces.new(vt), m.bm.faces.new(list(reversed(vb)))]
    for q in range(4):
        q1 = (q + 1) % 4
        fs.append(m.bm.faces.new((vb[q], vb[q1], vt[q1], vt[q])))
    m._paint(fs[:1], sh(col, 1.08), mat)
    m._paint(fs[1:], sh(col, 0.8), mat)
    return fs


def leaf(m, base, tip, w, col, col2=None, mat=None, curve=0.25):
    """Feuille / plume / pétale : losange courbé à nervure."""
    base, tip = V(base), V(tip)
    d = tip - base
    sd = d.cross(V((0, 0, 1)))
    if sd.length < 1e-3:
        sd = V((1, 0, 0))
    sd = sd.normalized() * w
    up = sd.cross(d).normalized() * d.length * curve * 0.3
    mid = base + d * 0.45 + up
    pts = [base, mid + sd, tip, mid - sd]
    vs = [m.bm.verts.new(p) for p in pts]
    vc = m.bm.verts.new(mid + up * 0.6)
    f1 = m.bm.faces.new((vs[0], vs[1], vc))
    f2 = m.bm.faces.new((vs[1], vs[2], vc))
    f3 = m.bm.faces.new((vs[2], vs[3], vc))
    f4 = m.bm.faces.new((vs[3], vs[0], vc))
    m._paint([f1, f2], col, mat)
    m._paint([f3, f4], col2 or sh(col, 0.85), mat)
    return [f1, f2, f3, f4]


def gem(m, at, r, col, mat=None, h=1.6, n=6, d=V((0, 0, 1))):
    """Cristal bipyramidal."""
    at, d = V(at), V(d).normalized()
    m.shard(at - d * r * 0.4, at + d * r * h, r, col, n, mat)
    m.shard(at, at - d * r * 0.9, r * 0.95, sh(col, 0.8), n, mat)


# ------------------------------------------------------------------ matériaux
def mat_scales(name, scale=1.6, contrast=0.22, bump=0.0):
    """Couleur par face × motif d'écailles (Voronoï) : le motif est cuit dans la texture."""
    key = ("ECAILLES", name, scale, contrast)
    if key in L.MATS:
        return L.MATS[key]
    import bpy
    mt = bpy.data.materials.new(name)
    mt.use_nodes = True
    nt = mt.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    a = nt.nodes.new("ShaderNodeAttribute")
    a.attribute_name = "Col"
    tc = nt.nodes.new("ShaderNodeTexCoord")
    vo = nt.nodes.new("ShaderNodeTexVoronoi")
    vo.feature = "DISTANCE_TO_EDGE"
    vo.inputs["Scale"].default_value = scale
    nt.links.new(tc.outputs["Object"], vo.inputs["Vector"])
    mr = nt.nodes.new("ShaderNodeMapRange")
    mr.inputs["From Min"].default_value = 0.0
    mr.inputs["From Max"].default_value = 0.18
    mr.inputs["To Min"].default_value = 1 - contrast
    mr.inputs["To Max"].default_value = 1.04
    nt.links.new(vo.outputs["Distance"], mr.inputs["Value"])
    nz = nt.nodes.new("ShaderNodeTexNoise")
    nz.inputs["Scale"].default_value = scale * 0.35
    nt.links.new(tc.outputs["Object"], nz.inputs["Vector"])
    mr2 = nt.nodes.new("ShaderNodeMapRange")
    mr2.inputs["To Min"].default_value = 0.9
    mr2.inputs["To Max"].default_value = 1.1
    nt.links.new(nz.outputs["Fac"], mr2.inputs["Value"])
    m1 = nt.nodes.new("ShaderNodeMix")
    m1.data_type = "RGBA"
    m1.blend_type = "MULTIPLY"
    m1.inputs["Factor"].default_value = 1.0
    nt.links.new(a.outputs["Color"], m1.inputs[6])
    nt.links.new(mr.outputs["Result"], m1.inputs[7])
    m2 = nt.nodes.new("ShaderNodeMix")
    m2.data_type = "RGBA"
    m2.blend_type = "MULTIPLY"
    m2.inputs["Factor"].default_value = 1.0
    nt.links.new(m1.outputs[2], m2.inputs[6])
    nt.links.new(mr2.outputs["Result"], m2.inputs[7])
    nt.links.new(m2.outputs[2], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = 0.7
    L.MATS[key] = mt
    return mt


# ------------------------------------------------------------------ assemblage par pièces
class Parts:
    def __init__(self):
        self.p = {}

    def __call__(self, name):
        if name not in self.p:
            self.p[name] = L.Mesh()
        return self.p[name]


# ------------------------------------------------------------------ tête
def build_head(G, P, suffix="", M=Matrix.Identity(4)):
    """Tête sculptée (origine : arrière du crâne, museau vers -Y) -> pièces Tete<suffix> / Machoire<suffix>."""
    s = G["head"] * G["size"] * 0.85
    c, belly, acc, glow = G["c"], G["belly"], G["acc"], G["glow"]
    hm, jm = L.Mesh(), L.Mesh()
    hs = Style(c, belly=belly, dorsal=sh(c, 0.72), scale_k=0.88)
    long_ = G.get("snout", 1.0)
    # crâne + museau (une seule forme)
    pts = [(0, 0.55, 0.1), (0, -0.25, 0.32), (0, -1.0, 0.3), (0, -1.9 * long_, 0.08), (0, -2.75 * long_, -0.04)]
    loft(hm, [V(p) * s for p in pts], [x * s for x in (0.8, 1.0, 0.86, 0.6, 0.4)], [x * s for x in (0.72, 0.8, 0.62, 0.42, 0.3)],
         hs, n=12, k=16, ridge=0.35, flat=0.55, tip1=0.25 * s, seed=G["seed"])
    eye = L.mat_emit("Yeux" + G["id"], glow, 14)
    dark = H("120c10")
    for sd in (-1, 1):
        # arcade sourcilière : plaque inclinée, regard sévère
        plate(hm, V((sd * 0.55, -0.95, 0.52)) * s, V((sd * 0.45, -0.2, 1)), V((sd * 0.15, -1, -0.25)), 0.26 * s, 0.55 * s, 0.16 * s, sh(c, 0.68))
        # orbite, œil, pupille fendue
        hm.ico(V((sd * 0.66, -1.02, 0.3)) * s, 0.24 * s, sh(c, 0.45), 1, (0.7, 1.2, 0.8), 0.0, 3)
        hm.ico(V((sd * 0.74, -1.04, 0.31)) * s, 0.19 * s, glow, 2, (0.6, 1.1, 0.75), 0.0, 4, eye)
        hm.box(V((sd * 0.86, -1.04, 0.31)) * s, (0.03 * s, 0.07 * s, 0.24 * s), dark, 0, None, (0, sd * 0.4))
        # naseaux
        hm.ico(V((sd * 0.2, -2.62 * long_, 0.2)) * s, 0.09 * s, dark, 1, (1, 1.4, 0.7), 0.0)
        # joue / cartilage
        claw(hm, V((sd * 0.82, -0.25, -0.05)) * s, V((sd * 0.7, 1, -0.15)), 1.0 * s, 0.17 * s, sh(acc, 0.95), 0.25)
        # crocs supérieurs
        for q in range(5):
            y = -0.9 - q * 0.38 * long_
            x = sd * (0.5 - q * 0.05)
            hm.shard(V((x, y, -0.18)) * s, V((x * 1.02, y - 0.04, -0.5 + q * 0.04)) * s, (0.075 - q * 0.007) * s, H("fbf3dc"), 4)
    # dents avant
    hm.shard(V((0.12, -2.6 * long_, -0.15)) * s, V((0.12, -2.65 * long_, -0.42)) * s, 0.06 * s, H("fbf3dc"), 4)
    hm.shard(V((-0.12, -2.6 * long_, -0.15)) * s, V((-0.12, -2.65 * long_, -0.42)) * s, 0.06 * s, H("fbf3dc"), 4)
    # mâchoire inférieure
    js = Style(sh(c, 0.95), belly=belly, scale_k=0.9)
    jp = [(0, 0.3, -0.28), (0, -0.7, -0.42), (0, -1.7 * long_, -0.42), (0, -2.55 * long_, -0.36)]
    loft(jm, [V(p) * s for p in jp], [x * s for x in (0.7, 0.62, 0.48, 0.32)], [x * s for x in (0.26, 0.26, 0.2, 0.14)],
         js, n=10, k=12, flat_top=0.5, tip1=0.15 * s, seed=G["seed"] + 1)
    jm.ico(V((0, -1.1, -0.42)) * s, 0.42 * s, sh(G["mouth"], 1.0), 1, (1.0, 2.4, 0.35), 0.0, 2)  # langue / gorge
    for sd in (-1, 1):
        for q in range(5):
            y = -0.75 - q * 0.38 * long_
            x = sd * (0.44 - q * 0.05)
            jm.shard(V((x, y, -0.3)) * s, V((x, y + 0.03, 0.0 - q * 0.03)) * s, (0.07 - q * 0.006) * s, H("fbf3dc"), 4)
    claw(jm, V((0, -2.3 * long_, -0.5)) * s, V((0, -0.4, -1)), 0.5 * s, 0.12 * s, sh(acc, 0.9), 0.3)  # menton
    for f in G.get("head_fx", []):
        f(hm, s, G)
    merge(P("Tete" + suffix), hm, M)
    merge(P("Machoire" + suffix), jm, M)


# ------------------------------------------------------------------ pattes
def build_leg(G, P, name, top, front, sd, sleep=False):
    s = G["size"]
    c = G["c"]
    lr = G.get("leg_r", 1.3) * s
    lh = G.get("leg_h", 5.0) * s
    m = L.Mesh()
    st = Style(c, belly=sh(c, 0.8), dorsal=sh(c, 0.85), scale_k=0.86)
    out = sd * 0.35 * s
    if front:
        elbow = top + V((out, 0.6 * s, -lh * 0.45))
        wrist = top + V((out * 1.4, -0.4 * s, -lh * 0.85))
        foot = V((top.x + out * 1.5, top.y - 0.9 * s, 0.35 * s))
        pts = [top + V((0, 0, 0.6 * s)), elbow, wrist, foot]
        rx = [lr * 1.55, lr * 1.0, lr * 0.72, lr * 0.85]
    else:
        knee = top + V((out, -1.4 * s, -lh * 0.35))
        hock = top + V((out * 1.3, 1.2 * s, -lh * 0.72))
        foot = V((top.x + out * 1.4, top.y + 0.3 * s, 0.35 * s))
        pts = [top + V((0, 0, 0.6 * s)), knee, hock, foot]
        rx = [lr * 1.75, lr * 1.15, lr * 0.7, lr * 0.85]
    loft(m, pts, rx, [r * 1.08 for r in rx], st, n=10, k=14, ref=V((0, -1, 0)), seed=zlib.crc32(name.encode()) % 97, tip1=0.0)
    # plaque de coude / genou et ergot
    j = pts[1]
    claw(m, j + V((0, (0.9 if front else -0.9) * lr, 0.1 * s)), V((0, 1 if front else -1, 0.4)), lr * 1.1, lr * 0.22, sh(G["acc"], 0.85), 0.4)
    # pied : paume + 4 doigts griffus
    pf = pts[-1]
    m.ico(pf + V((0, -0.35 * s, -0.05 * s)), lr * 1.05, sh(c, 0.82), 1, (1.15, 1.35, 0.45), 0.05, 7)
    for q in range(4):
        a = (q - 1.5) * 0.38
        d = V((math.sin(a) + sd * 0.1, -math.cos(a), 0))
        b0 = pf + V((0, -0.4 * s, -0.12 * s)) + d * lr * 0.6
        b1 = b0 + d * lr * 0.95 + V((0, 0, -0.08 * s))
        loft(m, [b0, b1], [lr * 0.3, lr * 0.24], [lr * 0.26, lr * 0.2], st, n=6, k=3, cap0=False)
        claw(m, b1 + V((0, 0, 0.05 * s)), d + V((0, 0, -0.55)), lr * 0.9, lr * 0.17, G.get("claw", H("efe6d2")), 0.6)
    if G.get("leg_fx"):
        for f in G["leg_fx"]:
            f(m, pts, lr, s, G, sd, front)
    merge(P(name), m)


# ------------------------------------------------------------------ ailes
def build_wing(G, spread=0.6):
    """Aile droite (épaule à l'origine, s'étend vers +X). Renvoie un Mesh."""
    m = L.Mesh()
    s = G["wing"] * G["size"] * 0.78
    kind = G.get("wing_kind", "membrane")
    c, mem, acc = G["c"], G["mem"], G["acc"]
    bone = Style(sh(c, 0.92), belly=sh(c, 0.8), scale_k=0.9)
    up = 0.35 + 0.65 * spread
    sh0 = V((0, 0, 0))
    elbow = V((4.2 * s * (0.45 + 0.55 * spread), 1.6 * s, 3.4 * s * up))
    wrist = elbow + V((4.6 * s * (0.35 + 0.65 * spread), -1.2 * s, 1.6 * s * up))
    loft(m, [sh0, elbow], [0.75 * s, 0.45 * s], [0.75 * s, 0.45 * s], bone, n=8, k=6, ref=V((0, -1, 0)))
    loft(m, [elbow, wrist], [0.45 * s, 0.32 * s], [0.45 * s, 0.32 * s], bone, n=8, k=6, ref=V((0, -1, 0)))
    m.ico(elbow, 0.5 * s, sh(c, 0.85), 1)
    m.ico(wrist, 0.38 * s, sh(c, 0.85), 1)
    claw(m, wrist + V((0, -0.2 * s, 0.2 * s)), V((0.3, -1, 0.4)), 1.2 * s, 0.16 * s, G.get("claw", H("efe6d2")), 0.5)  # pouce
    n_f = 4
    tips = []
    for k in range(n_f):
        a = -0.35 + k * 0.5
        ln = (8.5 - k * 1.1) * s * (0.55 + 0.45 * spread)
        tip = wrist + V((math.cos(a) * ln, 1.8 * s + k * 2.4 * s, math.sin(a) * ln * 0.45 - 2.2 * s - k * 1.0 * s))
        tips.append(tip)
    root_back = V((0, 7.5 * s, -0.6 * s))
    if kind in ("membrane", "cristal", "energie", "dechire"):
        if kind == "energie":
            mm = L.mat_emit("AileEn" + G["id"], G["glow"], 4, 0.6)
            memc = G["glow"]
        elif kind == "cristal":
            mm = L.mat_vc("AileCr" + G["id"], 0.15, 0.25, 0.2, 0.8, 0.8)
            memc = mem
        else:
            mm = L.mat_vc("Membrane" + G["id"], 0.65, 0.12, 0, 0.3)
            memc = mem
        for k, tip in enumerate(tips):
            loft(m, [wrist, wrist.lerp(tip, 0.5), tip], [0.26 * s, 0.17 * s, 0.05 * s], [0.26 * s, 0.17 * s, 0.05 * s],
                 bone, n=6, k=6, ref=V((0, 0, 1)), tip1=0.4 * s)
        # membrane festonnée : panneaux entre doigts, bord de fuite creusé ; nervures plus sombres
        chain = [sh0, elbow, wrist]
        panels = [(wrist, tips[0], None)] + [(wrist, tips[q], tips[q + 1]) for q in range(n_f - 1)] + [(wrist, tips[-1], root_back)]
        def tri(a, b, cc, col):
            vs = [m.bm.verts.new(V(p)) for p in (a, b, cc)]
            f = m.bm.faces.new(vs)
            m._paint([f], col, mm)
        # bord d'attaque (épaule-coude-poignet-doigt 1)
        tri(sh0, elbow, tips[0], sh(memc, 1.05))
        tri(elbow, wrist, tips[0], sh(memc, 1.0))
        for q in range(n_f - 1):
            a, b = tips[q], tips[q + 1]
            mid = a.lerp(b, 0.5).lerp(wrist, 0.22 if kind != "dechire" else 0.4)
            col = sh(memc, 0.94 if q % 2 else 1.0)
            tri(wrist, a, mid, col)
            tri(wrist, mid, b, sh(col, 0.95))
            if kind == "cristal":
                for t in (0.35, 0.65):
                    p = wrist.lerp(mid, t)
                    m.shard(p, p + V((0, 0, 1.2 * s)), 0.35 * s, sh(acc, 1.0), 5, L.mat_emit("AileCrE" + G["id"], G["glow"], 3))
        last = tips[-1]
        mid = last.lerp(root_back, 0.5).lerp(wrist, 0.25)
        tri(wrist, last, mid, sh(memc, 0.9))
        tri(wrist, mid, root_back, sh(memc, 0.88))
        tri(sh0, wrist, root_back, sh(memc, 0.86))
        if kind == "cristal":
            for k, tip in enumerate(tips):
                gem(m, tip, 0.55 * s, sh(acc, 1.05), L.mat_emit("AileCrE" + G["id"], G["glow"], 3), 2.2, 5, tip - wrist)
    elif kind == "plumes":
        fc, fc2 = mem, G.get("feather2", acc)
        # trois rangs : rémiges primaires (main), secondaires (avant-bras), couvertures (bord d'attaque)
        for k in range(10):
            t = k / 9
            base = wrist.lerp(wrist + V((1.5 * s, 2.0 * s, -0.4 * s)), t)
            a = -0.3 + t * 1.5
            ln = (9.0 - 3.0 * t) * s * (0.55 + 0.45 * spread)
            tip = base + V((math.cos(a) * ln, math.sin(a) * ln * 0.9 + 1.5 * s, -1.8 * s - t * 1.2 * s))
            leaf(m, base, tip, 0.95 * s, sh(fc, 1.0 if k % 2 else 0.93), fc2, None, 0.2)
            leaf(m, base.lerp(tip, 0.55), tip + (tip - base).normalized() * 0.2 * s, 0.6 * s, fc2, sh(fc2, 0.85))  # pointe colorée
        for k in range(9):
            t = k / 8
            base = sh0.lerp(elbow, 0.3).lerp(wrist, t)
            tip = base + V((0.6 * s, 6.5 * s * (0.6 + 0.4 * spread), -1.5 * s))
            leaf(m, base, tip, 1.0 * s, sh(fc, 0.96 if k % 2 else 0.9), sh(fc, 0.8))
        for k in range(10):
            t = k / 9
            base = sh0.lerp(elbow, t) if t < 0.5 else elbow.lerp(wrist, (t - 0.5) * 2)
            tip = base + V((0.4 * s, 3.0 * s, -0.4 * s))
            leaf(m, base + V((0, 0, 0.25 * s)), tip, 0.75 * s, sh(acc, 1.0 if k % 2 else 0.9), sh(acc, 0.8))
    for f in G.get("wing_fx", []):
        f(m, sh0, elbow, wrist, tips, s, G)
    return m


# ------------------------------------------------------------------ corps complet
def build(G, pose="repos"):
    """Renvoie Parts (dictionnaire nom -> Mesh) ; origine au sol sous le torse, tête vers -Y."""
    P = Parts()
    s = G["size"]
    c, belly, acc, glow = G["c"], G["belly"], G["acc"], G["glow"]
    rnd = random.Random(G["seed"])
    legs = G.get("legs", 4)
    leg_h = G.get("leg_h", 5.0) * s
    br = G.get("body_r", 3.4) * s
    blen = G.get("body_len", 9.0) * s
    H0 = leg_h + br * 0.55 if legs else br + G.get("float_h", 5.0) * s
    body = P("Corps")
    bs = Style(c, belly=belly, dorsal=G.get("dorsal", sh(c, 0.72)), scale_k=0.96, stripe=G.get("stripe"), stripe_every=G.get("stripe_every", 0))
    chest = V((0, -blen / 2, H0 + 0.25 * s))
    hips = V((0, blen / 2, H0 - 0.1 * s))
    if legs == 0:  # wyrm : corps serpentin ondulé
        sp = [chest + V((0, -2 * s, 0.8 * s))]
        for q in range(1, 6):
            t = q / 5
            sp.append(chest.lerp(hips, t) + V((math.sin(t * 5) * 2.2 * s, 0, math.sin(t * 3.2) * 1.2 * s)))
        spine = sp
        R = [br * 0.8, br * 1.0, br * 0.95, br * 0.9, br * 0.82, br * 0.72]
    else:
        spine = [chest + V((0, -1.6 * s, 0.7 * s)), chest, chest.lerp(hips, 0.5) + V((0, 0, 0.2 * s)), hips, hips + V((0, 1.5 * s, -0.4 * s))]
        R = [br * 0.78, br * 1.02, br * G.get("waist", 0.9), br * 0.92, br * 0.6]
    loft(body, spine, R, [r * G.get("body_h", 0.95) for r in R], bs, n=14, k=22, ridge=0.18, flat=0.25, seed=G["seed"],
         tip0=0, tip1=0)
    # épaules et hanches musclées
    if legs:
        for sd in (-1, 1):
            body.ico(chest + V((sd * br * 0.72, 0.3 * s, -br * 0.15)), br * 0.58, sh(c, 0.95), 2, (0.75, 1.1, 1.0), 0.03, 11)
            body.ico(hips + V((sd * br * 0.7, -0.3 * s, -br * 0.1)), br * 0.62, sh(c, 0.95), 2, (0.75, 1.15, 1.0), 0.03, 12)
    # cou(s) et tête(s)
    heads = G.get("heads", 1)
    nl = G.get("neck", 6.0) * s
    rr = G.get("neck_r", 1.6) * s
    ns = Style(c, belly=belly, dorsal=G.get("dorsal", sh(c, 0.72)), scale_k=0.88)
    neck_lift = G.get("neck_lift", 0.8)
    for hk in range(heads):
        side = (hk - (heads - 1) / 2) * 2.6 * s
        n0 = spine[0] + V((side * 0.3, 0.4 * s, -0.2 * s))
        pts = [n0, n0 + V((side * 0.5, -nl * 0.3, nl * 0.4 * neck_lift)), n0 + V((side * 0.9, -nl * 0.62, nl * 0.78 * neck_lift)),
               n0 + V((side * 1.15, -nl * 0.92, nl * 0.98 * neck_lift))]
        npts, _ = loft(body, pts, [rr * 1.3, rr * 0.98, rr * 0.82, rr * 0.72], [rr * 1.35, rr * 1.02, rr * 0.86, rr * 0.75], ns, n=12, k=14,
                       ridge=0.25, flat=0.2, seed=G["seed"] + hk, cap1=False)
        for q in range(1, len(npts) - 1, 2):  # crête du cou
            p = npts[q]
            d = (npts[q + 1] - npts[q - 1]).normalized()
            claw(body, p + V((0, 0, rr * 0.85)), V((0, 0, 1)) - d * 0.6, G.get("spikes", 1.8) * s * 0.55, 0.28 * s, acc, -0.4,
                 G.get("spike_mat"))
        hdir = V((0.08 * side, -1, -0.22))
        end = npts[-1] + V((0, -0.2 * s, 0.25 * s))
        M = Matrix.Translation(end) @ rot_to(hdir)
        suffix = "" if (heads == 1 or hk == heads // 2) else str(2 if hk < heads // 2 else 3)
        build_head(G, P, suffix, M)
    # pattes
    if legs:
        for front, y in ((True, chest.y + 0.6 * s), (False, hips.y - 0.4 * s)):
            for sd in (-1, 1):
                top = V((sd * br * 0.72, y, H0 - br * 0.25))
                nm = ("PatteAV" if front else "PatteAR") + ("G" if sd < 0 else "D")
                build_leg(G, P, nm, top, front, sd)
    # queue en deux pièces
    tl = G.get("tail", 12.0) * s
    tp = [spine[-1]]
    for q in range(1, 9):
        t = q / 8
        tp.append(spine[-1] + V((math.sin(t * 2.2) * tl * 0.08, t * tl, -(spine[-1].z - 1.2 * s) * min(1, t * 1.25) * G.get("tail_drop", 0.8) + math.sin(t * 3.1) * 0.6 * s)))
    trs = [R[-1] * (1 - q / 9.5) + 0.12 * s for q in range(9)]
    ts = Style(c, belly=belly, dorsal=G.get("dorsal", sh(c, 0.72)), scale_k=0.88, stripe=G.get("stripe"), stripe_every=G.get("stripe_every", 0))
    loft(P("Queue1"), tp[:5], trs[:5], trs[:5], ts, n=12, k=12, ridge=0.2, flat=0.2, cap0=False, cap1=False, seed=G["seed"] + 5)
    loft(P("Queue2"), tp[4:], trs[4:], trs[4:], ts, n=12, k=12, ridge=0.2, flat=0.2, cap0=False, tip1=0.8 * s, seed=G["seed"] + 6)
    for q in range(1, 8):  # crête de la queue
        p = tp[q]
        d = (tp[q + 1] - tp[q - 1]).normalized()
        tgt = P("Queue1") if q < 4 else P("Queue2")
        h = G.get("spikes", 1.8) * s * (0.9 - 0.08 * q)
        claw(tgt, p + V((0, 0, trs[q] * 0.85)), V((0, 0, 1)) + d * 0.5, h, 0.3 * s * (1 - q / 10), acc, -0.4, G.get("spike_mat"))
    for f in G.get("tail_fx", []):
        f(P("Queue2"), tp, s, G, rnd)
    # crête dorsale et plaques d'armure
    sp_pts = catmull(spine, 12)
    for q in range(1, 11):
        p = sp_pts[q]
        d = (sp_pts[q + 1] - sp_pts[q - 1]).normalized()
        h = G.get("spikes", 1.8) * s * (1.0 + 0.25 * math.sin(q / 11 * math.pi))
        top = p + V((0, 0, br * G.get("body_h", 0.95) * 1.05))
        if G.get("plates", True):
            for sd in (-1, 1):
                plate(body, top + V((sd * br * 0.42, 0, -br * 0.12)), V((sd * 0.5, 0, 1)), d, br * 0.22, br * 0.24, 0.3 * s,
                      G.get("plate_col", sh(c, 0.82)))
        claw(body, top, V((0, 0, 1)) + d * 0.55, h, 0.42 * s, acc, -0.35, G.get("spike_mat"))
    # ailes
    if G.get("wing_kind"):
        pairs = G.get("wing_pairs", 1)
        for wp in range(pairs):
            root = chest + V((0, 0.9 * s + wp * 2.6 * s, br * 0.7 - wp * 0.5 * s))
            for sd in (-1, 1):
                w = build_wing(G, G.get("wing_spread", 0.62) * (1 - 0.1 * wp))
                rot = Matrix.Rotation(-0.22 * wp * sd, 4, "Y")
                M = Matrix.Translation(root + V((sd * br * 0.45, 0, 0))) @ rot @ Matrix.Diagonal((sd, 1, 1, 1))
                merge(P("AileG" if sd < 0 else "AileD"), w, M)
    for f in G.get("body_fx", []):
        f(P, body, chest, hips, br, s, G, rnd, spine)
    return P


# ------------------------------------------------------------------ identités élémentaires
def fx_antlers_bloom(m, s, G):
    """G1 : bois ramifiés fleuris (nature)."""
    wood = H("7a5a3a")
    pet = L.mat_emit("FleurG1", H("ffc0e6"), 1.2)
    for sd in (-1, 1):
        b = V((sd * 0.45, 0.15, 0.62)) * s
        ctrl = [b + V((sd * 0.6, 0.5, 1.2)) * s, b + V((sd * 1.4, 1.0, 2.3)) * s, b + V((sd * 1.9, 0.8, 3.5)) * s]
        horn(m, b, ctrl, 0.2 * s, wood, 6)
        for k, p in enumerate(ctrl[:-1]):
            tip = p + V((sd * 1.0, -0.5, 0.9)) * s
            horn(m, p, [p.lerp(tip, 0.5) + V((0, 0, 0.2 * s)), tip], 0.12 * s, wood, 5)
            for q in range(5):
                a = q / 5 * TAU
                leaf(m, tip, tip + V((math.cos(a) * 0.55, math.sin(a) * 0.55, 0.25)) * s, 0.22 * s, H("ffb3e0"), H("ff8fc8"), pet)
            m.ico(tip + V((0, 0, 0.12 * s)), 0.14 * s, H("ffe27a"), 1)
        for q in range(4):
            leaf(m, ctrl[-1], ctrl[-1] + V((sd * 0.6 * math.cos(q), 0.6 * math.sin(q), 0.5)) * s, 0.3 * s, H("6fd04a"), H("4aa83a"))
    # crinière de feuilles le long de la nuque
    for q in range(8):
        a = (q - 3.5) * 0.4
        b = V((math.sin(a) * 0.7, 0.4, 0.55)) * s
        leaf(m, b, b + V((math.sin(a) * 1.0, 1.4, 0.5)) * s, 0.35 * s, H("5fbf46") if q % 2 else H("8ad95a"), H("3f8f2e"))


def fx_flora_body(P, body, chest, hips, br, s, G, rnd, spine):
    """G1 : manteau de mousse, fleurs et feuillage sur le dos, pétales lumineux."""
    pet = L.mat_emit("FleurG1", H("ffc0e6"), 1.2)
    for q in range(46):
        t = rnd.random()
        p = chest.lerp(hips, t) + V((rnd.uniform(-0.65, 0.65) * br, 0, br * 0.9))
        d = V((rnd.uniform(-0.6, 0.6), rnd.uniform(-0.5, 0.5), 1)).normalized()
        leaf(body, p, p + d * rnd.uniform(1.0, 1.8) * s, 0.45 * s, rnd.choice((H("5fbf46"), H("7fd45a"), H("4aa83a"))), H("2f7a2a"))
    for q in range(14):
        p = chest.lerp(hips, rnd.random()) + V((rnd.uniform(-0.55, 0.55) * br, 0, br * 1.02))
        col = rnd.choice((H("ffb3e0"), H("ffffff"), H("ffe27a")))
        for k in range(5):
            a = k / 5 * TAU
            leaf(body, p, p + V((math.cos(a) * 0.6, math.sin(a) * 0.6, 0.3)) * s, 0.24 * s, col, sh(col, 0.85), pet if col != H("ffffff") else None)
        body.ico(p + V((0, 0, 0.15 * s)), 0.16 * s, H("ffd34a"), 1)
    for q in range(6):  # lianes pendantes
        p = chest.lerp(hips, rnd.random()) + V((rnd.choice((-1, 1)) * br * 0.95, 0, 0))
        pts = [p, p + V((0, 0.3 * s, -1.3 * s)), p + V((0, -0.2 * s, -2.6 * s))]
        L.Mesh.tube(body, pts, 0.1 * s, H("3f7a2a"), 4)
        leaf(body, pts[-1], pts[-1] + V((0, 0, -0.8 * s)), 0.3 * s, H("6fd04a"))


def fx_leaf_tail(m, tp, s, G, rnd):
    tip = tp[-1]
    d = (tp[-1] - tp[-2]).normalized()
    for k in range(7):
        a = (k - 3) * 0.45
        dd = (d + V((math.sin(a), 0, math.cos(a) * 0.4))).normalized()
        leaf(m, tip, tip + dd * 2.6 * s, 0.8 * s, H("6fd04a") if k % 2 else H("8ad95a"), H("3f8f2e"))
    for k in range(3):
        m.ico(tip + V((rnd.uniform(-1, 1), rnd.uniform(0, 1.5), rnd.uniform(0, 1))) * s, 0.35 * s, H("ffb3e0"), 1, mat=L.mat_emit("FleurG1", H("ffc0e6"), 1.2))


def fx_root_horns(m, s, G):
    """G2 : bois-racines noueux, barbe de lichen."""
    bark = H("4a3422")
    for sd in (-1, 1):
        for k in range(3):
            b = V((sd * (0.35 + 0.2 * k), 0.2 + 0.25 * k, 0.6)) * s
            ctrl = [b + V((sd * (0.9 + 0.3 * k), 0.6, 0.9 - 0.2 * k)) * s, b + V((sd * (1.7 + 0.5 * k), 1.4, 1.2 - 0.6 * k)) * s,
                    b + V((sd * (2.3 + 0.6 * k), 2.3, 0.6 - 0.9 * k)) * s]
            horn(m, b, ctrl, (0.3 - 0.05 * k) * s, sh(bark, 1 - 0.1 * k), 6)
    for q in range(9):  # barbe de mousse
        x = (q - 4) * 0.13
        m.cyl(V((x, -2.1, -0.4)) * s, V((x * 1.4, -2.0, -1.2 - 0.15 * (q % 3))) * s, 0.11 * s, 0.03 * s, H("5f8a3a"), 4)


def fx_titan_body(P, body, chest, hips, br, s, G, rnd, spine):
    """G2 : écorce en plaques, mousse, arbre ancien sur le dos, racines qui descendent des flancs, spores."""
    bark, moss = H("5a3e26"), H("4f8a36")
    for q in range(40):
        t = rnd.random()
        a = rnd.uniform(0.15, 1.0) * math.pi
        p = chest.lerp(hips, t) + V((math.cos(a) * br * 0.98, 0, math.sin(a) * br * 0.92))
        n = V((math.cos(a), 0, math.sin(a)))
        plate(body, p, n, V((0, 1, rnd.uniform(-0.3, 0.3))), rnd.uniform(0.5, 0.9) * s, rnd.uniform(0.7, 1.4) * s, rnd.uniform(0.25, 0.45) * s,
              sh(bark, rnd.uniform(0.85, 1.1)))
    for q in range(26):
        p = chest.lerp(hips, rnd.random()) + V((rnd.uniform(-0.7, 0.7) * br, 0, br * 0.95))
        body.ico(p, rnd.uniform(0.5, 0.9) * s, sh(moss, rnd.uniform(0.85, 1.1)), 1, (1.2, 1.2, 0.4), 0.15, q)
    # arbre ancien : tronc noueux, branches, couronne étagée
    top = chest.lerp(hips, 0.45) + V((0, 0, br * 0.95))
    trunk = [top, top + V((0.3 * s, 0.3 * s, 2.5 * s)), top + V((-0.2 * s, 0.1 * s, 5.0 * s)), top + V((0.1 * s, -0.2 * s, 7.0 * s))]
    loft(body, trunk, [1.2 * s, 0.9 * s, 0.75 * s, 0.6 * s], [1.2 * s, 0.9 * s, 0.75 * s, 0.6 * s], Style(H("5a3a24"), scale_k=0.8), n=9, k=10, ref=V((1, 0, 0)))
    for k in range(5):
        a = k / 5 * TAU + 0.3
        b0 = trunk[2] + V((0, 0, (k % 2) * 1.2 * s))
        b1 = b0 + V((math.cos(a) * 3.0 * s, math.sin(a) * 3.0 * s, 1.5 * s))
        horn(body, b0, [b0.lerp(b1, 0.5) + V((0, 0, 0.5 * s)), b1], 0.35 * s, H("5a3a24"), 5, ridged=False)
        for q in range(3):
            body.ico(b1 + V((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(0, 1))) * s, rnd.uniform(1.5, 2.1) * s,
                     rnd.choice((H("2f7a2a"), H("3a8a2f"), H("4a9a36"))), 1, (1, 1, 0.75), 0.12, q + k)
    for q in range(3):
        body.ico(trunk[-1] + V((0, 0, 1.4 * s + q * 0.9 * s)), (2.6 - q * 0.6) * s, sh(H("3a8a2f"), 1 + 0.06 * q), 1, (1, 1, 0.7), 0.1, q)
    spore = L.mat_emit("SporeG2", H("b8ff7a"), 6)
    for q in range(16):
        body.ico(top + V((rnd.uniform(-4, 4), rnd.uniform(-4, 4), rnd.uniform(4, 10))) * s, 0.16 * s, H("b8ff7a"), 0, mat=spore)


def fx_roots_legs(m, pts, lr, s, G, sd, front):
    """G2 : racines qui partent des pattes vers le sol."""
    foot = pts[-1]
    for k in range(3):
        a = k * 2.1 + (0.5 if front else 1.3)
        b = pts[2].lerp(foot, 0.4) + V((math.cos(a) * lr * 0.8, math.sin(a) * lr * 0.8, 0))
        e = V((foot.x + math.cos(a) * lr * 2.4, foot.y + math.sin(a) * lr * 2.4, 0.1 * s))
        horn(m, b, [b.lerp(e, 0.5) + V((0, 0, 0.3 * s)), e], 0.28 * s, H("4a3422"), 5)
    for k in range(4):
        m.ico(pts[1].lerp(pts[2], k / 4) + V((sd * lr * 0.8, 0, 0)), 0.35 * s, H("4f8a36"), 1, (1, 1, 0.5))


def fx_nemes(m, s, G):
    """G3 : coiffe de grès et d'or, uræus, scarabée frontal."""
    gold, lapis, sand = H("f2c14a"), H("2a5ac8"), H("d9a866")
    for sd in (-1, 1):
        for k in range(6):
            col = gold if k % 2 == 0 else lapis
            plate(m, V((sd * 0.95, 0.35 - k * 0.05, 0.55 - k * 0.42)) * s, V((sd, 0.2, 0.1)), V((0, 0, -1)), 0.55 * s, 0.22 * s, 0.12 * s, col)
    plate(m, V((0, 0.2, 0.95)) * s, V((0, 0, 1)), V((0, -1, 0)), 0.85 * s, 0.9 * s, 0.14 * s, gold)
    m.shard(V((0, -0.55, 0.9)) * s, V((0, -0.8, 1.9)) * s, 0.22 * s, gold, 5)
    m.ico(V((0, -0.72, 1.95)) * s, 0.2 * s, lapis, 1, mat=L.mat_emit("SaphirG3", H("4ab8ff"), 5))
    for sd in (-1, 1):  # cornes de bélier en grès
        b = V((sd * 0.7, 0.4, 0.6)) * s
        horn(m, b, [b + V((sd * 0.9, 0.7, 0.6)) * s, b + V((sd * 1.5, 0.2, -0.3)) * s, b + V((sd * 1.1, -0.4, -0.9)) * s], 0.32 * s, sand, 7)


def fx_sandstone_armor(P, body, chest, hips, br, s, G, rnd, spine):
    """G3 : armure de grès gravée, bandes d'or et de lapis, ankh sur le poitrail."""
    sand, gold, lapis = H("d9a866"), H("f2c14a"), H("2a5ac8")
    for q in range(7):
        t = q / 6
        p = chest.lerp(hips, t)
        for k in range(5):
            a = (0.25 + k * 0.125) * math.pi
            n = V((math.cos(a), 0, math.sin(a)))
            plate(body, p + n * br * 0.95, n, V((0, 1, 0)), 0.75 * s, 0.85 * s, 0.32 * s, sand if (q + k) % 3 else sh(sand, 0.86))
        body.torus(p + V((0, 0, br * 0.05)), br * 1.04, 0.14 * s, gold if q % 2 else lapis, 22, 4, rot=Matrix.Rotation(math.pi / 2, 3, "X"))
    c0 = chest + V((0, -br * 0.95, -br * 0.15))
    body.box(c0, (0.25 * s, 0.2 * s, 1.8 * s), gold)
    body.box(c0 + V((0, 0, 0.3 * s)), (1.2 * s, 0.2 * s, 0.25 * s), gold)
    body.torus(c0 + V((0, 0, 1.1 * s)), 0.4 * s, 0.12 * s, gold, 16, 4, rot=Matrix.Rotation(math.pi / 2, 3, "X"))


def fx_scarab_tail(m, tp, s, G, rnd):
    gold = H("f2c14a")
    d = (tp[-1] - tp[-2]).normalized()
    for k in range(3):
        a = (k - 1) * 0.6
        dd = (d + V((math.sin(a), 0, 0.3))).normalized()
        m.shard(tp[-1], tp[-1] + dd * 3.2 * s, 0.7 * s, gold if k != 1 else H("2a5ac8"), 4)


def fx_bog_heads(m, s, G):
    """G4 : barbillons, cornes d'os pâle, lueurs organiques."""
    for sd in (-1, 1):
        b = V((sd * 0.5, 0.3, 0.55)) * s
        horn(m, b, [b + V((sd * 0.4, 0.8, 0.5)) * s, b + V((sd * 0.5, 1.6, 0.2)) * s], 0.18 * s, H("d8d0b0"), 5)
        pts = [V((sd * 0.45, -2.3, -0.1)) * s, V((sd * 0.7, -2.4, -0.7)) * s, V((sd * 0.6, -2.2, -1.4)) * s]
        L.Mesh.tube(m, pts, 0.08 * s, H("4a6a3a"), 4)
        m.ico(pts[-1], 0.13 * s, H("c8ff6a"), 1, mat=L.mat_emit("LueurOrgG4", H("c8ff6a"), 6))
    for q in range(5):
        m.ico(V((math.sin(q) * 0.6, 0.1 - q * 0.3, 0.5)) * s, 0.09 * s, H("c8ff6a"), 0, mat=L.mat_emit("LueurOrgG4", H("c8ff6a"), 6))


def fx_bog_body(P, body, chest, hips, br, s, G, rnd, spine):
    """G4 : mousse pendante, roseaux, champignons lumineux, taches bioluminescentes."""
    glow = L.mat_emit("LueurOrgG4", H("c8ff6a"), 6)
    for q in range(30):
        p = chest.lerp(hips, rnd.random()) + V((rnd.uniform(-1, 1) * br * 0.9, 0, rnd.uniform(-0.2, 0.7) * br))
        body.ico(p, rnd.uniform(0.12, 0.22) * s, H("c8ff6a"), 0, mat=glow)
    for q in range(14):  # mousse pendante
        t = rnd.random()
        sd = rnd.choice((-1, 1))
        p = chest.lerp(hips, t) + V((sd * br * 0.92, 0, br * 0.2))
        ln = rnd.uniform(1.5, 3.2) * s
        body.cyl(p, p + V((sd * 0.3 * s, 0, -ln)), 0.35 * s, 0.05 * s, rnd.choice((H("5a6a2a"), H("6a7a3a"), H("4a5a24"))), 5)
    for q in range(12):  # roseaux
        p = chest.lerp(hips, rnd.random()) + V((rnd.uniform(-0.5, 0.5) * br, 0, br * 0.9))
        tip = p + V((rnd.uniform(-0.6, 0.6), rnd.uniform(-0.6, 0.6), rnd.uniform(2.5, 4))) * s
        body.cyl(p, tip, 0.08 * s, 0.05 * s, H("7a9a3a"), 4)
        body.ico(tip, 0.18 * s, H("6a4a2a"), 0, (1, 1, 2.4))
    for q in range(10):  # champignons
        p = chest.lerp(hips, rnd.random()) + V((rnd.uniform(-0.7, 0.7) * br, 0, br * 0.85))
        body.cyl(p, p + V((0, 0, 0.8 * s)), 0.14 * s, 0.11 * s, H("e8e0c8"), 5)
        body.ico(p + V((0, 0, 0.9 * s)), 0.5 * s, H("8aff5a"), 1, (1, 1, 0.45), mat=L.mat_emit("ChampiG4", H("8aff5a"), 3))


def fx_ice_crown(m, s, G):
    """G5 : couronne de glace, cornes cristallines, givre sur la mâchoire."""
    ice = L.mat_vc("GlaceG5", 0.08, 0.25, 0.1, 0.8, 1.0)
    for k in range(7):
        a = math.pi * (0.12 + 0.76 * k / 6)
        b = V((math.cos(a) * 0.85, 0.3 - math.sin(a) * 0.1, 0.55)) * s
        gem(m, b, 0.2 * s, H("cfefff"), ice, 5.0 + (2 if k == 3 else 0) - abs(k - 3) * 0.6, 5, V((math.cos(a) * 0.5, 0.5, 1)))
    for sd in (-1, 1):
        b = V((sd * 0.55, 0.45, 0.45)) * s
        horn(m, b, [b + V((sd * 0.6, 1.2, 0.6)) * s, b + V((sd * 0.9, 2.4, 0.5)) * s, b + V((sd * 0.8, 3.4, 0.1)) * s], 0.25 * s, H("e8f8ff"), 6)


def fx_frost_body(P, body, chest, hips, br, s, G, rnd, spine):
    """G5 : cristaux d'épaule, givre en plaques, pics de glace dorsaux, poitrail de glace lumineux."""
    ice = L.mat_vc("GlaceG5", 0.08, 0.25, 0.1, 0.8, 1.0)
    for sd in (-1, 1):
        for q in range(4):
            p = chest + V((sd * br * 0.85, (q - 1) * 0.8 * s, br * 0.5))
            gem(body, p, (0.45 - 0.07 * q) * s, H("cfefff"), ice, 3.2 - 0.4 * q, 5, V((sd * 0.8, 0.3, 1)))
    for q in range(26):
        t = rnd.random()
        a = rnd.uniform(0.1, 0.9) * math.pi
        p = chest.lerp(hips, t) + V((math.cos(a) * br, 0, math.sin(a) * br * 0.9))
        plate(body, p, V((math.cos(a), 0, math.sin(a))), V((0, 1, 0)), 0.5 * s, 0.6 * s, 0.12 * s, sh(H("e8f8ff"), rnd.uniform(0.92, 1.05)))
    body.ico(chest + V((0, -br * 0.8, -br * 0.2)), br * 0.2, H("bff4ff"), 2, (1, 0.6, 1.2), mat=L.mat_emit("CoeurGlace", H("9ff0ff"), 4))


def fx_ice_tail(m, tp, s, G, rnd):
    ice = L.mat_vc("GlaceG5", 0.08, 0.25, 0.1, 0.8, 1.0)
    d = (tp[-1] - tp[-2]).normalized()
    for k in range(5):
        a = (k - 2) * 0.5
        gem(m, tp[-1], 0.45 * s, H("cfefff"), ice, 4.0 - abs(k - 2), 5, d + V((math.sin(a), 0, math.cos(a) * 0.4)))


def fx_ice_wing(m, sh0, elbow, wrist, tips, s, G):
    ice = L.mat_vc("GlaceG5", 0.08, 0.25, 0.1, 0.8, 1.0)
    for t in (0.3, 0.7):
        gem(m, sh0.lerp(elbow, t) + V((0, 0, 0.5 * s)), 0.35 * s, H("cfefff"), ice, 3, 5, V((0, 0.3, 1)))
    for tip in tips:
        gem(m, tip, 0.4 * s, H("8fd2ff"), ice, 3, 5, tip - wrist)


def fx_magma_head(m, s, G):
    """G6 : cornes d'obsidienne, fissures de lave sur le crâne, gueule incandescente."""
    lava = L.mat_emit("LaveG6", H("ff6a1a"), 14)
    for sd in (-1, 1):
        for k in range(2):
            b = V((sd * (0.5 + 0.25 * k), 0.3 + 0.3 * k, 0.55 - 0.2 * k)) * s
            horn(m, b, [b + V((sd * 0.9, 0.9, 0.7 - 0.4 * k)) * s, b + V((sd * 1.4, 2.0, 0.3 - 0.6 * k)) * s, b + V((sd * 1.2, 2.9, -0.2 - 0.4 * k)) * s],
                 (0.33 - 0.06 * k) * s, H("1a1416"), 6)
    for q in range(6):
        m.box(V((math.sin(q * 1.7) * 0.5, -0.3 - q * 0.3, 0.75 - q * 0.05)) * s, (0.06 * s, 0.5 * s, 0.05 * s), H("ff8a2a"), q * 0.7, lava)


def fx_magma_body(P, body, chest, hips, br, s, G, rnd, spine):
    """G6 : plaques d'obsidienne séparées par des fissures de magma, cœur ardent, cheminées."""
    lava = L.mat_emit("LaveG6", H("ff6a1a"), 14)
    obs = H("4a3c44")
    # V5.2 : écailles d'obsidienne en rangées (petites, pointues, enfoncées dans le corps), plus de blocs sombres
    for row in range(7):
        a = (0.05 + row * 0.15) * math.pi
        n = V((math.cos(a), 0, math.sin(a)))
        for q in range(7):
            t = (q + 0.5 * (row % 2)) / 7
            p = chest.lerp(hips, t) + n * br * 0.9
            plate(body, p, n, V((0, 1, 0)), rnd.uniform(0.34, 0.46) * s, rnd.uniform(0.45, 0.6) * s, rnd.uniform(0.16, 0.22) * s,
                  sh(obs, rnd.uniform(1.15, 1.45)), bevel=0.8)
    for q in range(34):
        t = rnd.random()
        a = rnd.uniform(-0.2, 1.2) * math.pi
        n = V((math.cos(a), 0, math.sin(a)))
        p = chest.lerp(hips, t) + n * br * 1.0
        body.box(p, (0.16 * s, rnd.uniform(1.2, 2.6) * s, 0.16 * s), H("ff8a2a"), rnd.uniform(-1, 1), lava, (a, 0))
    body.ico(chest + V((0, -br * 0.72, -br * 0.15)), br * 0.3, H("ff8a2a"), 2, (1, 0.45, 1.0), mat=lava)
    for q in range(3):  # cheminées fumantes sur le dos
        p = chest.lerp(hips, 0.25 + q * 0.25) + V((0, 0, br * 1.0))
        body.cyl(p, p + V((0, 0.4 * s, 1.6 * s)), 0.6 * s, 0.4 * s, obs, 7)
        body.disc(p + V((0, 0.4 * s, 1.62 * s)), 0.38 * s, H("ff8a2a"), 7, lava)


def fx_magma_wing(m, sh0, elbow, wrist, tips, s, G):
    lava = L.mat_emit("LaveG6", H("ff6a1a"), 14)
    for tip in tips:  # veines de lave dans la membrane
        m.cyl(wrist.lerp(tip, 0.15) + V((0, 0, 0.1 * s)), wrist.lerp(tip, 0.85) + V((0, 0, 0.1 * s)), 0.09 * s, 0.04 * s, H("ff8a2a"), 4, lava)


def fx_volt_head(m, s, G):
    """G7 : cornes balayées vers l'arrière, crête en éclair."""
    volt = L.mat_emit("VoltG7", H("bfeeff"), 12)
    for sd in (-1, 1):
        b = V((sd * 0.45, 0.4, 0.55)) * s
        horn(m, b, [b + V((sd * 0.4, 1.4, 0.4)) * s, b + V((sd * 0.5, 3.0, 0.5)) * s, b + V((sd * 0.3, 4.4, 0.8)) * s], 0.22 * s, H("ffe84a"), 6)
    prev = V((0, -1.6, 0.55)) * s
    for k in range(6):
        nx = V((0.25 * (1 if k % 2 else -1), -1.2 + k * 0.55, 0.85 + 0.12 * k)) * s
        m.cyl(prev, nx, 0.09 * s, 0.09 * s, H("dff4ff"), 4, volt)
        prev = nx


def fx_volt_body(P, body, chest, hips, br, s, G, rnd, spine):
    """G7 : ailerons tranchants aérodynamiques, bandes conductrices lumineuses, arcs électriques figés."""
    volt = L.mat_emit("VoltG7", H("bfeeff"), 12)
    sp = catmull(spine, 14)
    for q in range(1, 13):
        p = sp[q]
        d = (sp[q + 1] - sp[q - 1]).normalized()
        for sd in (-1, 1):
            body.shard(p + V((sd * br * 0.8, 0, br * 0.2)), p + V((sd * br * 1.9, 0, br * 0.5)) + d * 1.8 * s, 0.35 * s, H("ffe84a"), 3)
        body.cyl(p + V((-br * 0.6, 0, br * 0.55)), p + V((br * 0.6, 0, br * 0.55)), 0.08 * s, 0.08 * s, H("6ad0ff"), 4, volt)
    for q in range(4):
        p = sp[2 + q * 3] + V((0, 0, br))
        prev = p
        for k in range(5):
            nx = prev + V((rnd.uniform(-1.2, 1.2), rnd.uniform(-1.2, 1.2), rnd.uniform(0.3, 1.2))) * s
            body.cyl(prev, nx, 0.08 * s, 0.08 * s, H("dff4ff"), 4, volt)
            prev = nx


def fx_crystal_head(m, s, G):
    """G8 : diadème de géodes, cristaux frontaux multicolores."""
    cols = (H("ff9ae6"), H("9a8aff"), H("8fe6ff"), H("ffe27a"))
    for k in range(9):
        a = math.pi * (0.1 + 0.8 * k / 8)
        b = V((math.cos(a) * 0.8, 0.3, 0.45 + math.sin(a) * 0.25)) * s
        gem(m, b, (0.2 + 0.05 * (k % 3)) * s, cols[k % 4], L.mat_emit("CristG8_%d" % (k % 4), cols[k % 4], 2.5), 3.4 - abs(k - 4) * 0.25, 6,
            V((math.cos(a) * 0.6, 0.6, 1)))


def fx_geode_body(P, body, chest, hips, br, s, G, rnd, spine):
    """G8 : dos de géode (roche sombre éclatée, amas de cristaux colorés), facettes réfléchissantes."""
    cols = (H("ff9ae6"), H("9a8aff"), H("8fe6ff"), H("ffe27a"))
    rock = H("5a4870")
    # V5.2 : croûte de géode en écailles facettées enfoncées (plus de plaques sombres)
    for row in range(4):
        a = (0.25 + row * 0.167) * math.pi
        n = V((math.cos(a), 0, math.sin(a)))
        for q in range(6):
            t = (q + 0.5 * (row % 2)) / 6
            plate(body, chest.lerp(hips, t) + n * br * 0.88, n, V((0, 1, 0)), 0.45 * s, 0.55 * s, 0.2 * s,
                  sh(rock, rnd.uniform(1.1, 1.35)), bevel=0.8)
    for q in range(9):  # amas
        t = 0.08 + q / 9 * 0.9
        a = rnd.uniform(0.3, 0.7) * math.pi
        base = chest.lerp(hips, t) + V((math.cos(a) * br * 0.8, 0, br * 0.85))
        col = cols[q % 4]
        for k in range(5):
            d = V((math.cos(a) * 0.5 + rnd.uniform(-0.4, 0.4), rnd.uniform(-0.4, 0.4), 1))
            gem(body, base + d * 0.3 * s, rnd.uniform(0.35, 0.6) * s, sh(col, rnd.uniform(0.9, 1.1)), L.mat_emit("CristG8_%d" % (q % 4), col, 2.5),
                rnd.uniform(3, 6), 6, d)


def fx_crystal_tail(m, tp, s, G, rnd):
    cols = (H("ff9ae6"), H("9a8aff"), H("8fe6ff"))
    d = (tp[-1] - tp[-2]).normalized()
    for k in range(6):
        gem(m, tp[-1], 0.5 * s, cols[k % 3], L.mat_emit("CristG8_%d" % (k % 3), cols[k % 3], 2.5), 4.5, 6,
            d + V((rnd.uniform(-0.6, 0.6), rnd.uniform(-0.3, 0.3), rnd.uniform(-0.2, 0.8))))


def fx_celestial_head(m, s, G):
    """G9 : heaume ivoire et or, cornes en lyre, halo."""
    gold = H("f2c14a")
    plate(m, V((0, -0.5, 0.75)) * s, V((0, -0.3, 1)), V((0, -1, 0)), 0.55 * s, 1.0 * s, 0.14 * s, H("fff4dc"))
    for sd in (-1, 1):
        plate(m, V((sd * 0.75, -0.6, 0.4)) * s, V((sd, -0.2, 0.4)), V((0, -1, 0)), 0.35 * s, 0.8 * s, 0.1 * s, gold)
        b = V((sd * 0.5, 0.35, 0.6)) * s
        horn(m, b, [b + V((sd * 0.7, 0.4, 1.2)) * s, b + V((sd * 1.1, 0.2, 2.4)) * s, b + V((sd * 0.8, -0.4, 3.1)) * s], 0.2 * s, gold, 7)
    m.torus(V((0, 0.9, 2.0)) * s, 1.3 * s, 0.13 * s, H("ffe27a"), 36, 5, L.mat_emit("HaloG9", H("ffe27a"), 6), rot=Matrix.Rotation(1.2, 3, "X"))


def fx_celestial_body(P, body, chest, hips, br, s, G, rnd, spine):
    """G9 : armure ivoire à liserés d'or, disque solaire dorsal, joyaux."""
    gold, ivory = H("f2c14a"), H("fff4dc")
    for q in range(8):
        t = q / 7
        p = chest.lerp(hips, t)
        for k in range(5):
            a = (0.2 + k * 0.15) * math.pi
            n = V((math.cos(a), 0, math.sin(a)))
            plate(body, p + n * br * 0.97, n, V((0, 1, 0)), 0.85 * s, 0.75 * s, 0.25 * s, ivory)
            plate(body, p + n * br * 1.0 + V((0, 0.62 * s, 0)), n, V((0, 1, 0)), 0.86 * s, 0.1 * s, 0.3 * s, gold)
    m = P("Anneaux")
    c0 = chest.lerp(hips, 0.15) + V((0, 1.0 * s, br + 3.4 * s))
    m.torus(c0, 3.0 * s, 0.32 * s, gold, 40, 6, rot=Matrix.Rotation(math.pi / 2 - 0.15, 3, "X"))
    m.torus(c0 + V((0, -0.3 * s, 0)), 2.5 * s, 0.12 * s, H("fff2b0"), 40, 4, L.mat_emit("DisqueG9", H("fff2b0"), 7), rot=Matrix.Rotation(math.pi / 2 - 0.15, 3, "X"))
    for k in range(12):
        a = k / 12 * TAU
        d = V((math.cos(a), 0, math.sin(a)))
        m.shard(c0 + d * 3.2 * s, c0 + d * (4.4 + 0.8 * (k % 2)) * s, 0.3 * s, gold, 4)
    body.ico(chest + V((0, -br * 0.95, 0)), 0.55 * s, H("ffe27a"), 2, mat=L.mat_emit("JoyauG9", H("fff2b0"), 6))


def fx_corrupt_head(m, s, G):
    """G10 : cornes asymétriques, yeux multiples, fissures d'énergie."""
    en = L.mat_emit("CorrG10", H("ff3ad8"), 10)
    b = V((0.55, 0.3, 0.6)) * s  # grande corne droite
    horn(m, b, [b + V((1.0, 0.8, 1.4)) * s, b + V((2.0, 1.8, 1.5)) * s, b + V((2.5, 2.4, 0.5)) * s], 0.38 * s, H("2a0f30"), 7)
    b = V((-0.55, 0.3, 0.6)) * s  # corne gauche brisée
    horn(m, b, [b + V((-0.7, 0.6, 0.7)) * s, b + V((-1.0, 1.0, 0.9)) * s], 0.32 * s, H("2a0f30"), 7)
    for k in range(4):
        m.ico(V((-0.5 + k * 0.08, -1.3 - k * 0.25, 0.42 - k * 0.02)) * s, 0.09 * s, H("ff3ad8"), 1, mat=en)
    for q in range(5):
        m.box(V((0.3 + math.sin(q) * 0.3, -0.4 - q * 0.35, 0.72)) * s, (0.05 * s, 0.4 * s, 0.05 * s), H("ff3ad8"), q * 0.9, en)


def fx_corrupt_body(P, body, chest, hips, br, s, G, rnd, spine):
    """G10 : silhouette asymétrique (épaule droite hypertrophiée), excroissances, tentacules, fissures lumineuses."""
    en = L.mat_emit("CorrG10", H("ff3ad8"), 10)
    dark = H("2a0f30")
    sh_ = chest + V((br * 0.9, 0.4 * s, br * 0.45))
    for k in range(7):
        d = V((0.8 + rnd.uniform(-0.3, 0.3), rnd.uniform(-0.6, 0.6), rnd.uniform(0.3, 1.0))).normalized()
        claw(body, sh_ + d * 0.6 * s, d, rnd.uniform(2.0, 3.6) * s, 0.5 * s, dark, 0.3)
    body.ico(sh_, br * 0.55, sh(G["c"], 0.85), 2, (1.2, 1.1, 1.0), 0.18, 21)
    for q in range(40):
        t = rnd.random()
        a = rnd.uniform(-0.2, 1.2) * math.pi
        n = V((math.cos(a), 0, math.sin(a)))
        body.box(chest.lerp(hips, t) + n * br * 1.0, (0.12 * s, rnd.uniform(0.8, 2.0) * s, 0.12 * s), H("ff3ad8"), rnd.uniform(-1.5, 1.5), en, (a, 0))
    for q in range(6):  # tentacules dorsaux
        a = (q / 6) * math.pi * 0.8 + 0.3
        base = chest.lerp(hips, 0.55 + 0.05 * q) + V((math.cos(a) * br * 0.7, 0, br * 0.7))
        pts = [base]
        for k in range(1, 5):
            pts.append(pts[-1] + V((math.cos(a) * 1.2 * s, 0.9 * s + math.sin(k + q) * 0.6 * s, 0.9 * s + math.cos(k * 1.3 + q) * 0.6 * s)))
        loft(body, pts, [0.55 * s, 0.42 * s, 0.3 * s, 0.18 * s, 0.06 * s], [0.55 * s, 0.42 * s, 0.3 * s, 0.18 * s, 0.06 * s],
             Style(H("4a1a5a"), scale_k=0.8), n=6, k=10, tip1=0.3 * s)
        body.ico(pts[-1], 0.25 * s, H("ff3ad8"), 1, mat=en)
    for q in range(8):  # yeux sur le flanc
        p = chest.lerp(hips, rnd.random() * 0.7) + V((rnd.choice((-1, 1)) * br * 0.98, 0, rnd.uniform(0, 0.6) * br))
        body.ico(p, 0.3 * s, H("ff3ad8"), 1, mat=en)


def fx_void_head(m, s, G):
    """G11 : cornes en croissant, couronne d'éclats flottants."""
    for sd in (-1, 1):
        b = V((sd * 0.55, 0.3, 0.55)) * s
        horn(m, b, [b + V((sd * 1.2, 0.6, 0.8)) * s, b + V((sd * 1.5, 1.4, 1.9)) * s, b + V((sd * 0.9, 1.6, 2.8)) * s], 0.28 * s, H("9a5cff"), 7)
    for k in range(6):
        a = k / 6 * TAU
        m.shard(V((math.cos(a) * 1.4, 0.6 + math.sin(a) * 0.3, 2.0 + math.sin(a) * 0.5)) * s, V((math.cos(a) * 1.5, 0.6, 2.8 + math.sin(a) * 0.5)) * s,
                0.18 * s, H("1a1030"), 4)


def fx_void_body(P, body, chest, hips, br, s, G, rnd, spine):
    """G11 : peau-cosmos (étoiles), brèche de vide au poitrail, fragments en orbite, anneaux."""
    star = L.mat_emit("EtoileG11", H("e8d8ff"), 12)
    for q in range(70):
        t = rnd.random()
        a = rnd.uniform(-0.3, 1.3) * math.pi
        body.ico(chest.lerp(hips, t) + V((math.cos(a) * br * 1.0, 0, math.sin(a) * br * 0.95)), rnd.uniform(0.06, 0.14) * s, H("ffffff"), 0, mat=star)
    c0 = chest + V((0, -br * 0.9, 0))
    body.ico(c0, br * 0.42, H("000000"), 2, mat=L.mat_vc("VideG11", 1.0, 0, 0, 0))
    body.torus(c0, br * 0.5, 0.14 * s, H("c050ff"), 32, 4, L.mat_emit("BordVideG11", H("c050ff"), 10), rot=Matrix.Rotation(math.pi / 2, 3, "X"))
    m = P("Anneaux")
    cc = chest.lerp(hips, 0.5) + V((0, 0, br * 0.4))
    for q in range(2):
        rot = Matrix.Rotation(0.35 * (1 if q else -1), 3, "Y") @ Matrix.Rotation(0.25, 3, "X")
        m.torus(cc, br * (2.1 + q * 0.6), 0.22 * s, H("2a1a4a"), 48, 5, rot=rot)
        m.torus(cc + rot @ V((0, 0, 0.24 * s)), br * (2.1 + q * 0.6), 0.1 * s, H("9a5cff"), 48, 4, L.mat_emit("AnneauG11", H("b07aff"), 7), rot=rot)
    for q in range(14):
        a = q / 14 * TAU
        p = cc + V((math.cos(a) * br * 2.4, math.sin(a) * br * 2.4, rnd.uniform(-1, 1) * s))
        m.ico(p, rnd.uniform(0.4, 0.8) * s, H("1a1030"), 0, (1, 1, 0.6), 0.3, q)


def fx_omega_head(m, s, G):
    """G12 : couronne d'or monumentale à gemmes, cornes célestes, diadème frontal."""
    gold = H("f2c14a")
    for k in range(11):
        a = math.pi * (0.05 + 0.9 * k / 10)
        b = V((math.cos(a) * 0.95, 0.35, 0.5 + math.sin(a) * 0.25)) * s
        h = (2.6 if k % 2 else 1.7) - abs(k - 5) * 0.12
        m.shard(b, b + V((math.cos(a) * 0.4, 0.5, h)) * s, 0.22 * s, gold, 4)
        if k % 2:
            gem(m, b + V((math.cos(a) * 0.4, 0.5, h + 0.2)) * s, 0.16 * s, H("a8f6ff"), L.mat_emit("GemOmega", H("a8f6ff"), 5), 2, 6)
    m.torus(V((0, 0.35, 0.6)) * s, 1.0 * s, 0.12 * s, gold, 28, 4)
    for sd in (-1, 1):
        b = V((sd * 0.55, 0.5, 0.45)) * s
        horn(m, b, [b + V((sd * 1.1, 1.2, 0.9)) * s, b + V((sd * 1.6, 2.6, 1.1)) * s, b + V((sd * 1.3, 3.8, 1.8)) * s], 0.3 * s, H("fff4dc"), 7)
        plate(m, V((sd * 0.72, -1.4, 0.3)) * s, V((sd, -0.2, 0.5)), V((0, -1, 0)), 0.28 * s, 0.7 * s, 0.1 * s, gold)
    gem(m, V((0, -1.2, 0.75)) * s, 0.22 * s, H("ff7ae6"), L.mat_emit("GemOmega2", H("ff9ae6"), 5), 2.0, 6, V((0, -0.6, 1)))


def fx_omega_body(P, body, chest, hips, br, s, G, rnd, spine):
    """G12 : armure céleste ivoire et or sur sous-couche bleu nuit étoilée, cristaux, anneaux d'énergie (pièce Anneaux)."""
    gold, ivory = H("f2c14a"), H("fff4dc")
    star = L.mat_emit("EtoileOmega", H("dfe8ff"), 10)
    for q in range(60):
        t = rnd.random()
        a = rnd.uniform(-0.5, 0.2) * math.pi
        body.ico(chest.lerp(hips, t) + V((math.cos(a) * br, 0, math.sin(a) * br * 0.9)), rnd.uniform(0.06, 0.12) * s, H("ffffff"), 0, mat=star)
    for q in range(9):
        t = q / 8
        p = chest.lerp(hips, t)
        for k in range(6):
            a = (0.12 + k * 0.152) * math.pi
            n = V((math.cos(a), 0, math.sin(a)))
            plate(body, p + n * br * 0.98, n, V((0, 1, 0)), br * 0.2, br * 0.16, 0.32 * s, ivory if k % 2 == 0 else sh(ivory, 0.94))
            if q % 2 == 0:
                plate(body, p + n * br * 1.0 + V((0, br * 0.15, 0)), n, V((0, 1, 0)), br * 0.2, 0.12 * s, 0.4 * s, gold)
    for sd in (-1, 1):  # épaulières
        c0 = chest + V((sd * br * 0.95, 0.2 * s, br * 0.45))
        for k in range(3):
            plate(body, c0 + V((0, k * 0.55 * s, -k * 0.35 * s)), V((sd, 0, 0.8)), V((0, 1, -0.3)), 1.2 * s, 0.6 * s, 0.35 * s, gold if k == 0 else ivory)
        gem(body, c0 + V((sd * 0.3 * s, 0, 0.9 * s)), 0.45 * s, H("a8f6ff"), L.mat_emit("GemOmega", H("a8f6ff"), 5), 3.5, 6, V((sd * 0.5, 0, 1)))
    for q in range(7):  # cristaux dorsaux prismatiques
        p = chest.lerp(hips, 0.1 + q * 0.13) + V((0, 0, br * 1.15))
        col = (H("a8f6ff"), H("ff9ae6"), H("ffe27a"))[q % 3]
        gem(body, p, (0.55 - abs(q - 3) * 0.05) * s, col, L.mat_emit("CristOmega%d" % (q % 3), col, 3), 5.5 - abs(q - 3) * 0.5, 6, V((0, 0.3, 1)))
    for k in range(5):  # plastron
        a = (-0.35 + k * 0.17) * math.pi
        n = V((math.sin(a) * 0.5, -1, math.cos(a) * 0.2 - 0.3)).normalized()
        for q in range(3):
            plate(body, chest + V((math.sin(a) * br * 0.6, -br * 0.85, -br * 0.1 - q * br * 0.25)), n, V((0, 0, -1)), br * 0.13, br * 0.12, 0.3 * s,
                  gold if q == 0 else (ivory if (k + q) % 2 else sh(ivory, 0.92)))
    body.ico(chest + V((0, -br * 0.95, 0)), 0.42 * s, H("a8f6ff"), 2, mat=L.mat_emit("CoeurOmega", H("bff8ff"), 7))
    m = P("Anneaux")
    cc = chest.lerp(hips, 0.4) + V((0, 0, br * 0.35))
    cols = (H("a8f6ff"), H("ffe27a"), H("ff9ae6"))
    for q in range(3):
        rot = Matrix.Rotation(math.pi / 2 - 0.25 * (q - 1), 3, "X") @ Matrix.Rotation(0.3 * (q - 1), 3, "Y")
        R = br * (1.75 + q * 0.42)
        m.torus(cc, R, 0.2 * s, gold, 56, 5, rot=rot)
        m.torus(cc + rot @ V((0, 0, 0.24 * s)), R, 0.1 * s, cols[q], 56, 4, L.mat_emit("AnneauOmega%d" % q, cols[q], 8), rot=rot)
        for k in range(8):  # runes sur l'anneau
            a = k / 8 * TAU + q
            p = cc + rot @ V((math.cos(a) * R, math.sin(a) * R, 0))
            m.ico(p, 0.28 * s, cols[q], 1, mat=L.mat_emit("AnneauOmega%d" % q, cols[q], 8))


def fx_omega_tail(m, tp, s, G, rnd):
    gold = H("f2c14a")
    d = (tp[-1] - tp[-2]).normalized()
    for k in range(5):
        a = (k - 2) * 0.45
        m.shard(tp[-1], tp[-1] + (d + V((math.sin(a), 0, math.cos(a) * 0.3))).normalized() * (3.5 - abs(k - 2) * 0.6) * s, 0.55 * s, gold if k % 2 else H("fff4dc"), 4)
    gem(m, tp[-1] + d * 0.6 * s, 0.6 * s, H("a8f6ff"), L.mat_emit("GemOmega", H("a8f6ff"), 5), 3, 6, d)


def fx_omega_wing(m, sh0, elbow, wrist, tips, s, G):
    gold = H("f2c14a")
    for a, b in ((sh0, elbow), (elbow, wrist)):
        for t in (0.25, 0.6):
            p = a.lerp(b, t)
            plate(m, p + V((0, 0, 0.35 * s)), V((0, 0, 1)), b - a, 0.4 * s, 0.6 * s, 0.15 * s, gold)
    for tip in tips:
        gem(m, tip, 0.45 * s, H("a8f6ff"), L.mat_emit("GemOmega", H("a8f6ff"), 5), 2.6, 6, tip - wrist)


# ------------------------------------------------------------------ définitions
def _defs():
    return {
        1: dict(id="G1", size=1.6, c=H("6fbf5a"), belly=H("efe2c0"), acc=H("8a6a4a"), glow=H("ffe27a"), mem=H("ffd0ea"), mouth=H("c0506a"),
                dorsal=H("4a9a3e"), head=1.45, snout=0.95, neck=6.0, legs=4, leg_h=6.4, leg_r=1.2, body_len=9.5, waist=0.82, tail=12, spikes=0.9,
                seed=101, plates=False, head_fx=[fx_antlers_bloom], tail_fx=[fx_leaf_tail], body_fx=[fx_flora_body]),
        2: dict(id="G2", size=2.0, c=H("7a6440"), belly=H("a8946a"), acc=H("3a2a1a"), glow=H("ffb84a"), mem=H("3a5a2a"), mouth=H("6a3a2a"),
                dorsal=H("5a4a2e"), head=1.6, snout=0.85, neck=3.6, neck_r=2.1, neck_lift=0.55, legs=4, leg_h=4.6, leg_r=1.9, body_r=4.3,
                body_len=10, body_h=0.9, tail=8, spikes=1.0, seed=102, plates=False, claw=H("3a2a1a"),
                head_fx=[fx_root_horns], body_fx=[fx_titan_body], leg_fx=[fx_roots_legs]),
        3: dict(id="G3", size=1.75, c=H("e0b070"), belly=H("f4dcaa"), acc=H("f2c14a"), glow=H("4ab8ff"), mem=H("f4e2b8"), mouth=H("a04a3a"),
                feather2=H("2a5ac8"), dorsal=H("c08a4a"), head=1.55, snout=0.9, neck=4.2, legs=4, leg_h=5.6, body_len=9.5, tail=10, spikes=0.6,
                wing=1.35, wing_kind="plumes", wing_spread=0.7, seed=103, plates=False, claw=H("f2c14a"),
                head_fx=[fx_nemes], tail_fx=[fx_scarab_tail], body_fx=[fx_sandstone_armor]),
        4: dict(id="G4", size=1.65, c=H("4f7a40"), belly=H("b8c890"), acc=H("2a3a24"), glow=H("c8ff6a"), mem=H("5a6a4a"), mouth=H("7a3a5a"),
                dorsal=H("3a5a2e"), stripe=H("6a8a3a"), stripe_every=3, head=1.25, snout=1.15, neck=7.2, neck_r=1.15, heads=3, legs=4, leg_h=3.6,
                leg_r=1.4, body_r=3.9, body_len=10, body_h=0.85, tail=13, spikes=0.9, seed=104,
                head_fx=[fx_bog_heads], body_fx=[fx_bog_body]),
        5: dict(id="G5", size=1.65, c=H("8ec8ee"), belly=H("eaf6ff"), acc=H("dff6ff"), glow=H("8ff0ff"), mem=H("bfe8ff"), mouth=H("4a6a9a"),
                dorsal=H("6aa6d6"), head=1.4, neck=6.8, legs=4, leg_h=5.6, body_len=9, tail=14, spikes=1.6, seed=105, wing=1.55, wing_kind="cristal",
                plate_col=H("dff2ff"), head_fx=[fx_ice_crown], tail_fx=[fx_ice_tail], body_fx=[fx_frost_body], wing_fx=[fx_ice_wing]),
        6: dict(id="G6", size=2.05, c=H("6a5248"), belly=H("7a4a36"), acc=H("120e0e"), glow=H("ff6a1a"), mem=H("4a2218"), mouth=H("ff6a1a"),
                dorsal=H("2e2422"), head=1.6, snout=0.85, neck=3.4, neck_r=2.2, neck_lift=0.6, legs=4, leg_h=5.0, leg_r=2.0, body_r=4.5, body_len=9.5,
                tail=9, spikes=2.2, seed=106, plates=False, wing=1.15, wing_kind="dechire", claw=H("120e0e"),
                head_fx=[fx_magma_head], body_fx=[fx_magma_body], wing_fx=[fx_magma_wing]),
        7: dict(id="G7", size=1.85, c=H("23315e"), belly=H("8ab8ff"), acc=H("ffe84a"), glow=H("6ad0ff"), mem=H("4a6aaa"), mouth=H("6ad0ff"),
                dorsal=H("1a2448"), head=1.4, snout=1.2, neck=6.5, neck_r=1.3, legs=0, float_h=6.5, body_r=2.8, body_len=14, tail=20, spikes=1.3,
                seed=107, wing=1.3, wing_kind="energie", plates=False, head_fx=[fx_volt_head], body_fx=[fx_volt_body]),
        8: dict(id="G8", size=1.75, c=H("8a6ab0"), belly=H("ddd0f4"), acc=H("ff9ae6"), glow=H("ff7ae6"), mem=H("ffb8f0"), mouth=H("6a2a6a"),
                dorsal=H("4a3a6a"), head=1.5, neck=5.0, legs=4, leg_h=6.0, leg_r=1.6, body_r=3.8, body_len=9, tail=10, spikes=1.4, seed=108,
                wing=1.45, wing_kind="cristal", plates=False, head_fx=[fx_crystal_head], tail_fx=[fx_crystal_tail], body_fx=[fx_geode_body]),
        9: dict(id="G9", size=1.65, c=H("fff0d8"), belly=H("ffe8b8"), acc=H("f2c14a"), glow=H("fff2b0"), mem=H("fffaf0"), mouth=H("c07a4a"),
                feather2=H("f2c14a"), dorsal=H("e8d4b0"), head=1.4, neck=6.4, legs=4, leg_h=6.0, body_len=9, tail=12, spikes=0.7, seed=109,
                wing=1.25, wing_kind="plumes", wing_pairs=3, wing_spread=0.75, plates=False, claw=H("f2c14a"),
                head_fx=[fx_celestial_head], body_fx=[fx_celestial_body]),
        10: dict(id="G10", size=1.95, c=H("5e2e72"), belly=H("8e5aa0"), acc=H("c43cff"), glow=H("ff3ad8"), mem=H("3a1a4a"), mouth=H("ff3ad8"),
                 dorsal=H("2a0f30"), head=1.65, snout=0.9, neck=3.6, neck_r=2.0, neck_lift=0.6, legs=4, leg_h=4.6, leg_r=1.9, body_r=4.4, body_len=10,
                 tail=9, spikes=1.8, seed=110, wing=1.1, wing_kind="dechire", claw=H("ff3ad8"),
                 head_fx=[fx_corrupt_head], body_fx=[fx_corrupt_body]),
        11: dict(id="G11", size=1.75, c=H("2a1e4a"), belly=H("3e2a6a"), acc=H("9a5cff"), glow=H("c050ff"), mem=H("2a1a4a"), mouth=H("c050ff"),
                 dorsal=H("160f2a"), head=1.5, neck=6.0, legs=4, leg_h=6.0, body_len=9, tail=13, spikes=1.6, seed=111, wing=1.6, wing_kind="energie",
                 plates=False, head_fx=[fx_void_head], body_fx=[fx_void_body]),
        12: dict(id="G12", size=2.3, c=H("2c3a86"), belly=H("4a5ab0"), acc=H("f2c14a"), glow=H("a8f6ff"), mem=H("3a2a7a"), mouth=H("a8f6ff"),
                 dorsal=H("1e2860"), head=1.65, neck=7.0, legs=4, leg_h=6.6, leg_r=1.45, body_len=10, tail=15, spikes=1.4, seed=112, wing=1.6,
                 wing_kind="membrane", wing_pairs=2, wing_spread=0.8, plates=False, claw=H("f2c14a"),
                 head_fx=[fx_omega_head], tail_fx=[fx_omega_tail], body_fx=[fx_omega_body], wing_fx=[fx_omega_wing]),
    }


DEFS = None


def _clear():
    global DEFS
    DEFS = None


L.RESET_HOOKS.append(_clear)


def get(i):
    global DEFS
    if DEFS is None:
        DEFS = _defs()
    return DEFS[i]
