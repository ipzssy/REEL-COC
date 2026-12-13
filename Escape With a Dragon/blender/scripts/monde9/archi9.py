# Architecture et éléments détaillés (V2) : maisons à colombages, tours, ponts en arches, cascades à écume,
# rivières, ruines, falaises en strates, arbres riches. Modèles construits à l'origine (sol = z 0), instanciables.
# Pensé pour Roblox : formes à facettes, une couleur par face (un seul matériau + quelques émissifs partagés).
import math, random, bpy
from mathutils import Vector as V, Matrix
import lib9 as L
from lib9 import shade, lerp3, hexc as H

WARM = (1.0, 0.72, 0.36)

def win_mat():
    return L.mat_emit("Fenetre", WARM, 4.5)

# ---------------- primitives supplémentaires ----------------
def poly(m, pts, col, mat=None):
    vs = [m.bm.verts.new(V(p)) for p in pts]
    f = m.bm.faces.new(vs)
    m._paint([f], col, mat)
    return [f]

def prism_xz(m, pts, y0, y1, col, mat=None, off=(0, 0, 0)):
    """Prisme : contour `pts` (x, z) extrudé de y0 à y1 (pignons, créneaux, frontons)."""
    o = V(off)
    a = [m.bm.verts.new(o + V((x, y0, z))) for x, z in pts]
    b = [m.bm.verts.new(o + V((x, y1, z))) for x, z in pts]
    fs = [m.bm.faces.new(list(reversed(a))), m.bm.faces.new(b)]
    n = len(pts)
    for i in range(n):
        j = (i + 1) % n
        fs.append(m.bm.faces.new((a[i], a[j], b[j], b[i])))
    m._paint(fs, col, mat)
    return fs

def ring_blocks(m, center, R, thick, depth, col, a0=0.0, a1=math.pi, n=12, axis="x", rnd=None, mat=None):
    """Arc de voussoirs dans le plan (y, z) (axis x) ou (x, z) (axis y)."""
    c = V(center)
    for k in range(n):
        a = a0 + (a1 - a0) * (k + 0.5) / n
        seg = (a1 - a0) / n * R * 1.04
        cc = shade(col, (rnd.uniform(0.88, 1.1) if rnd else 1.0))
        if axis == "x":
            p = c + V((0, math.cos(a) * R, math.sin(a) * R))
            m.box(p, (depth, seg, thick), cc, 0, mat, (a + math.pi / 2, 0))
        else:
            p = c + V((math.cos(a) * R, 0, math.sin(a) * R))
            m.box(p, (seg, depth, thick), cc, 0, mat, (0, -(a + math.pi / 2)))

def stone_wall(m, rnd, a, b, h, thick, col, course=1.6, jitter=0.25):
    """Mur en moellons : rangées de blocs décalés (lecture « pierre » même de loin)."""
    a, b = V(a), V(b)
    d = b - a
    Lw = d.length
    ang = math.atan2(d.y, d.x)
    rows = max(1, int(h / course))
    for r in range(rows):
        z = (r + 0.5) * h / rows
        x = -((r % 2) * 1.2)
        while x < Lw:
            bl = rnd.uniform(2.0, 3.6)
            x1 = min(Lw, x + bl)
            if x1 - max(0, x) > 0.4:
                mid = (max(0, x) + x1) / 2
                p = a + d.normalized() * mid
                m.box((p.x, p.y, a.z + z), (x1 - max(0, x) - 0.12, thick + rnd.uniform(-jitter, jitter), h / rows - 0.1), shade(col, rnd.uniform(0.82, 1.12)), ang)
            x = x1

# ---------------- toits ----------------
def gable_roof(m, rnd, w, d, z, h, col, over=1.0, ridge=None, rows=6):
    """Toit à deux pans (faîtage selon x) couvert de rangées de tuiles."""
    hw = d / 2 + over
    ang = math.atan2(h, hw)
    slope = math.hypot(h, hw)
    for s in (-1, 1):
        for r in range(rows):
            t0, t1 = r / rows, (r + 1) / rows
            tm = (t0 + t1) / 2
            y = s * hw * (1 - tm)
            zz = z + h * tm
            cc = shade(col, 0.86 + 0.08 * (r % 2) + rnd.uniform(-0.04, 0.04))
            m.box((0, y + s * 0.15, zz + 0.2), (w + 2 * over, slope / rows * 1.12, 0.55), cc, 0, None, (-s * ang, 0))
    m.cyl((-w / 2 - over, 0, z + h + 0.25), (w / 2 + over, 0, z + h + 0.25), 0.55, 0.55, ridge or shade(col, 0.7), 6)

def cone_roof(m, rnd, at, r, h, col, layers=6, finial=None):
    at = V(at)
    for k in range(layers):
        t0 = k / layers
        rr = r * (1 - t0) + 0.6
        m.cyl(at + V((0, 0, h * t0)), at + V((0, 0, h * t0 + h / layers * 1.35)), rr, rr * 0.72, shade(col, 0.84 + 0.1 * (k % 2)), 12)
    m.cyl(at + V((0, 0, h * 0.85)), at + V((0, 0, h + 3)), 0.9, 0.1, finial or (1, 0.8, 0.3), 6)

# ---------------- maison à colombages ----------------
PLASTERS = [H("f3e6cc"), H("efe0d0"), H("e9dcc0"), H("f6ecd8"), H("e8d6e6")]
ROOFS = [H("b9463a"), H("4a5fa8"), H("5f8a3c"), H("8a4ab0"), H("c06a32"), H("3a8a8a")]

def house(m, rnd, w=14, d=11, h1=6.5, h2=6.0, plaster=None, roof=None, stone=H("9a8f9c"), timber=H("5a3a24"), floors=2, shop=False, sign=None):
    plaster = plaster or rnd.choice(PLASTERS)
    roof = roof or rnd.choice(ROOFS)
    wm = win_mat()
    # socle et rez-de-chaussée en pierre
    m.box((0, 0, 0.5), (w + 1.2, d + 1.2, 1.0), shade(stone, 0.75))
    for s in (-1, 1):
        stone_wall(m, rnd, V((-w / 2, s * d / 2, 1)), V((w / 2, s * d / 2, 1)), h1 - 1, 0.9, stone)
        stone_wall(m, rnd, V((s * w / 2, -d / 2, 1)), V((s * w / 2, d / 2, 1)), h1 - 1, 0.9, stone)
    m.box((0, 0, h1 / 2 + 0.5), (w - 0.6, d - 0.6, h1 - 1), shade(stone, 0.6))
    for sx in (-1, 1):  # pierres d'angle
        for sy in (-1, 1):
            for k in range(int(h1 / 1.6)):
                m.box((sx * (w / 2 + 0.1), sy * (d / 2 + 0.1), 1.4 + k * 1.6), (1.6 if k % 2 else 1.0, 1.0 if k % 2 else 1.6, 1.45), shade(stone, 1.15))
    # porte en arc + lanterne
    dx = rnd.uniform(-w * 0.2, w * 0.2)
    m.box((dx, -d / 2 - 0.35, 1 + 2.1), (2.8, 0.5, 4.2), H("6b4226"))
    ring_blocks(m, (dx, -d / 2 - 0.45, 5.0), 1.75, 0.6, 0.8, shade(stone, 1.2), 0, math.pi, 7, "y", rnd)
    m.box((dx, -d / 2 - 0.6, 5.0), (2.4, 0.3, 0.8), H("4a2c18"))
    m.ico((dx + 2.6, -d / 2 - 1.2, 5.2), 0.55, WARM, 1, mat=wm)
    m.box((dx + 2.6, -d / 2 - 0.7, 5.9), (0.15, 1.2, 0.15), H("2a2228"))
    # fenêtres du rez-de-chaussée (ou vitrine)
    for s in (-1, 1):
        x = dx + s * (w * 0.32 + 0.4)
        if abs(x) < w / 2 - 1.2:
            ww = 3.4 if shop else 2.0
            m.box((x, -d / 2 - 0.42, 3.6), (ww + 0.6, 0.5, 2.8), timber)
            m.box((x, -d / 2 - 0.55, 3.6), (ww, 0.4, 2.2), WARM, mat=wm)
            m.box((x, -d / 2 - 0.9, 2.0), (ww + 0.6, 0.9, 0.6), timber)
            for k in range(4):
                m.ico((x - ww / 2 + 0.4 + k * ww / 3.4, -d / 2 - 1.0, 2.55), 0.45, rnd.choice([H("ff6fae"), H("ffd84a"), H("ff4a4a"), H("b88aff")]), 0)
    z1 = h1
    for f in range(floors - 1):
        zf = z1 + f * h2
        ow, od = w + 1.4 + f * 0.6, d + 1.4 + f * 0.6
        m.box((0, 0, zf + h2 / 2), (ow, od, h2), plaster)
        # colombages : poteaux, sablières, croix de saint André
        for (ax, ay, L_, ang) in ((0, -od / 2, ow, 0), (0, od / 2, ow, 0), (-ow / 2, 0, od, math.pi / 2), (ow / 2, 0, od, math.pi / 2)):
            nx = max(2, int(L_ / 3.2))
            for k in range(nx + 1):
                t = -L_ / 2 + k * L_ / nx
                p = V((ax, ay, 0)) + V((math.cos(ang) * t, math.sin(ang) * t, 0))
                m.box((p.x, p.y, zf + h2 / 2), (0.55, 0.55, h2), timber, ang)
            for zz in (zf + 0.3, zf + h2 - 0.3, zf + h2 * 0.45):
                m.box((ax, ay, zz), (L_ + 0.4, 0.6, 0.45), timber, ang)
            for k in range(nx):
                t0 = -L_ / 2 + k * L_ / nx
                t1 = t0 + L_ / nx
                if k % 2 == 0 and rnd.random() < 0.6:
                    for sgn in (1, -1):
                        pa = V((ax, ay, zf + h2 * 0.45)) + V((math.cos(ang), math.sin(ang), 0)) * (t0 if sgn > 0 else t1)
                        pb = V((ax, ay, zf + h2 - 0.3)) + V((math.cos(ang), math.sin(ang), 0)) * (t1 if sgn > 0 else t0)
                        m.cyl(pa, pb, 0.25, 0.25, timber, 4)
                else:  # fenêtre à meneaux + volets
                    tc = (t0 + t1) / 2
                    p = V((ax, ay, zf + h2 * 0.72)) + V((math.cos(ang), math.sin(ang), 0)) * tc
                    nrm = V((math.sin(ang), -math.cos(ang), 0)) * (1 if (ay < 0 or ax > 0) else -1)
                    if ax < 0:
                        nrm = V((-1, 0, 0))
                    m.box(p + nrm * 0.35, (1.9, 0.4, 2.2), timber, ang)
                    m.box(p + nrm * 0.5, (1.5, 0.3, 1.8), WARM, ang, wm)
                    m.box(p + nrm * 0.62, (0.18, 0.2, 1.8), timber, ang)
                    for sh in (-1, 1):
                        q = p + V((math.cos(ang), math.sin(ang), 0)) * sh * 1.45 + nrm * 0.45
                        m.box(q, (0.9, 0.25, 2.1), shade(roof, 1.1), ang)
        z1 = zf + h2 if f == floors - 2 else z1
    top = h1 + (floors - 1) * h2
    rw, rd = w + 1.4 + (floors - 2) * 0.6, d + 1.4 + (floors - 2) * 0.6
    hr = rd * 0.55
    prism_xz(m, [(-rw / 2, top), (rw / 2, top), (0, top + hr)], -rd / 2, -rd / 2 + 0.6, plaster)
    prism_xz(m, [(-rw / 2, top), (rw / 2, top), (0, top + hr)], rd / 2 - 0.6, rd / 2, plaster)
    # le toit court selon y (pignon face à la rue) : on construit selon x puis on tourne le bloc
    sub = L.Mesh()
    gable_roof(sub, rnd, rd + 0.4, rw, 0, hr, roof, 1.1)
    _merge(m, sub, Matrix.Translation((0, 0, top)) @ Matrix.Rotation(math.pi / 2, 4, "Z"))
    # cheminée
    cx = rnd.choice((-1, 1)) * rw * 0.25
    m.box((cx, rd * 0.18, top + hr * 0.7), (1.8, 1.8, hr * 1.1), shade(stone, 0.9))
    m.box((cx, rd * 0.18, top + hr * 1.27), (2.3, 2.3, 0.5), shade(stone, 0.7))
    # œil-de-bœuf du pignon
    m.torus((0, -rd / 2 - 0.1, top + hr * 0.4), 1.0, 0.25, timber, 12, 4, rot=Matrix.Rotation(math.pi / 2, 3, "X"))
    m.disc((0, -rd / 2 - 0.15, top + hr * 0.4), 0.9, WARM, 12, wm)
    if sign:
        m.box((dx - 3.4, -d / 2 - 1.9, 6.4), (0.2, 2.6, 0.2), H("2a2228"))
        m.box((dx - 3.4, -d / 2 - 2.9, 5.4), (0.25, 2.0, 1.6), sign)
    return top + hr

def _merge(m, sub, M):
    """Fusionne le Mesh `sub` dans `m` après transformation M (couleurs conservées)."""
    me = bpy.data.meshes.new("tmp")
    sub.bm.to_mesh(me)
    sub.bm.free()
    me.transform(M)
    import bmesh
    before = set(m.bm.faces)
    m.bm.from_mesh(me)
    bpy.data.meshes.remove(me)
    # from_mesh recrée la couche de couleur : on recopie depuis l'attribut Col
    m.col = m.bm.loops.layers.color.get("Col") or m.col
    for f in m.bm.faces:
        if f not in before:
            f.material_index = 0

# ---------------- tour ----------------
def tower(m, rnd, r=6, h=34, stone=H("b0a6bb"), roof=H("4a5fa8"), glow=WARM, banner=None, crenel=False):
    wm = L.mat_emit("Fente", glow, 5)
    m.cyl((0, 0, 0), (0, 0, 2), r + 1.2, r + 0.9, shade(stone, 0.7), 14)
    n = int(h / 2.2)
    for k in range(n):
        z = 2 + k * (h - 2) / n
        rr = r * (1 - 0.06 * k / n)
        m.cyl((0, 0, z), (0, 0, z + (h - 2) / n + 0.05), rr, rr, shade(stone, 0.9 + 0.12 * ((k * 5) % 3) / 2), 14)
        if k % 5 == 4:
            m.cyl((0, 0, z), (0, 0, z + 0.6), rr + 0.45, rr + 0.45, shade(stone, 0.75), 14)
    for k in range(3):  # fenêtres en arc
        for j in range(4):
            a = j / 4 * math.tau + k * 0.7
            z = h * (0.35 + 0.22 * k)
            rr = r * (1 - 0.06 * z / h)
            p = V((math.cos(a) * rr, math.sin(a) * rr, z))
            m.box(p, (0.7, 1.1, 2.6), glow, a, wm)
            m.box(p + V((math.cos(a) * 0.2, math.sin(a) * 0.2, 1.5)), (0.9, 1.7, 0.5), shade(stone, 1.2), a)
    # mâchicoulis + créneaux ou toit conique
    m.cyl((0, 0, h), (0, 0, h + 1.6), r * 0.95, r + 1.3, shade(stone, 0.8), 14)
    for k in range(14):
        a = k / 14 * math.tau
        m.box((math.cos(a) * (r + 0.7), math.sin(a) * (r + 0.7), h - 0.6), (0.6, 0.8, 1.4), shade(stone, 0.7), a)
    if crenel:
        for k in range(12):
            a = k / 12 * math.tau
            m.box((math.cos(a) * (r + 0.7), math.sin(a) * (r + 0.7), h + 2.6), (1.2, 2.0, 2.2), stone, a)
    else:
        cone_roof(m, rnd, (0, 0, h + 1.4), r + 1.8, r * 2.3, roof, 7)
    if banner:
        m.cyl((0, 0, h + r * 2.3 + 2), (0, 0, h + r * 2.3 + 9), 0.15, 0.15, H("2a2228"), 4)
        poly(m, [(0, 0, h + r * 2.3 + 9), (4.5, 0, h + r * 2.3 + 7.8), (0, 0, h + r * 2.3 + 6.4)], banner)

# ---------------- pont en arches ----------------
def bridge(m, rnd, length=40, width=12, h=10, stone=H("b6aab8"), arches=2, deck=None, lantern=True):
    """Pont de pierre selon y : voûtes, piles, tympans, parapet à balustres, lanternes."""
    span = length / arches
    R = span * 0.42
    for k in range(arches + 1):
        y = -length / 2 + k * span
        m.box((0, y, h / 2 - 1), (width + 1, span - 2 * R + 0.5, h + 2), shade(stone, 0.85))
        m.box((0, y, -0.5), (width + 3, span - 2 * R + 3, 2), shade(stone, 0.7))
    for k in range(arches):
        yc = -length / 2 + (k + 0.5) * span
        ring_blocks(m, (0, yc, h - R - 0.6), R, 1.4, width + 0.6, shade(stone, 1.1), 0, math.pi, 13, "x", rnd)
        for s in (-1, 1):  # tympans : remplissage entre voûte et tablier
            for j in range(6):
                yy = yc + s * R * (0.2 + 0.16 * j)
                zc = h - R - 0.6 + math.sqrt(max(0, R * R - (yy - yc) ** 2))
                m.box((0, yy, (zc + h) / 2), (width, R * 0.17, max(0.2, h - zc)), shade(stone, rnd.uniform(0.85, 1.05)))
    m.box((0, 0, h + 0.4), (width + 1.6, length + 2, 1.4), deck or shade(stone, 1.15))
    for s in (-1, 1):  # parapets
        m.box((s * (width / 2 + 0.3), 0, h + 1.4), (1.0, length + 2, 0.7), shade(stone, 1.1))
        m.box((s * (width / 2 + 0.3), 0, h + 3.4), (1.2, length + 2, 0.6), shade(stone, 1.2))
        for k in range(int(length / 1.8)):
            y = -length / 2 + k * 1.8 + 0.9
            m.cyl((s * (width / 2 + 0.3), y, h + 1.7), (s * (width / 2 + 0.3), y, h + 3.1), 0.35, 0.28, shade(stone, 1.25), 6)
        if lantern:
            for y in (-length / 2 - 0.5, length / 2 + 0.5):
                m.box((s * (width / 2 + 0.3), y, h + 3), (1.8, 1.8, 6), shade(stone, 0.9))
                m.ico((s * (width / 2 + 0.3), y, h + 7.2), 0.9, WARM, 1, mat=win_mat())
                m.cyl((s * (width / 2 + 0.3), y, h + 6), (s * (width / 2 + 0.3), y, h + 6.4), 1.4, 1.4, H("2a2228"), 8)
                cone_roof(m, rnd, (s * (width / 2 + 0.3), y, h + 8.2), 1.6, 1.8, H("2a2228"), 2, H("ffd84a"))

# ---------------- eau : cascade animable, bassin, rivière ----------------
def mat_cascade(name="CascadeV2", col=(0.55, 0.88, 1.0), foam=(0.95, 0.99, 1.0), speed_axis="z"):
    """Rideau d'eau : stries verticales (bruit étiré), transparence et écume claire. Animé en jeu par défilement de texture."""
    key = ("casc", name, col)
    if key in L.MATS:
        return L.MATS[key]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    tc = nt.nodes.new("ShaderNodeTexCoord")
    mp = nt.nodes.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = (0.9, 0.9, 0.05)
    nz = nt.nodes.new("ShaderNodeTexNoise")
    nz.inputs["Scale"].default_value = 6.0
    nz.inputs["Detail"].default_value = 6.0
    cr = nt.nodes.new("ShaderNodeValToRGB")
    cr.color_ramp.elements[0].position = 0.42
    cr.color_ramp.elements[0].color = (*col, 1)
    cr.color_ramp.elements[1].position = 0.68
    cr.color_ramp.elements[1].color = (*foam, 1)
    nt.links.new(tc.outputs["Object"], mp.inputs["Vector"])
    nt.links.new(mp.outputs["Vector"], nz.inputs["Vector"])
    nt.links.new(nz.outputs["Fac"], cr.inputs["Fac"])
    nt.links.new(cr.outputs["Color"], b.inputs["Base Color"])
    nt.links.new(cr.outputs["Color"], b.inputs["Emission Color"])
    b.inputs["Emission Strength"].default_value = 0.55
    b.inputs["Roughness"].default_value = 0.15
    mr = nt.nodes.new("ShaderNodeMapRange")
    mr.inputs["To Min"].default_value = 0.62
    mr.inputs["To Max"].default_value = 0.97
    nt.links.new(nz.outputs["Fac"], mr.inputs["Value"])
    nt.links.new(mr.outputs["Result"], b.inputs["Alpha"])
    L.MATS[key] = m
    return m

def foam_mat():
    return L.mat_emit("EcumeV2", (0.95, 0.98, 1.0), 1.6, 0.9)

def mist_mat():
    return L.mat_emit("Embrun", (0.92, 0.96, 1.0), 0.8, 0.28)

def waterfall2(m, rnd, h=40, w=12, col=(0.55, 0.88, 1.0), tiers=1, pool=True, lip=H("8f8798"), frozen=False, mat=None, lava=False):
    """Cascade : lèvre rocheuse, rideau courbe en bandes, voile d'embrun, écume, bassin à ondes, rochers.
    tiers > 1 : chutes en paliers avec vasques intermédiaires."""
    wm = mat or mat_cascade("CascadeGel" if frozen else "CascadeV2", H("bfeaff") if frozen else col)
    fm, mm = foam_mat(), mist_mat()
    if lava:  # CQ V8 : coulée de lave sans écume ni embrun blancs, bassin de lave
        frozen_fx = True
    else:
        frozen_fx = frozen
    th = h / tiers
    out = 0.0
    for t in range(tiers):
        ztop = h - t * th
        zbot = ztop - th
        y0 = -out
        # lèvre rocheuse
        for k in range(7):
            x = (k - 3) / 3 * (w / 2 + 2)
            m.ico((x, y0 + 0.8, ztop + 0.6), rnd.uniform(1.6, 2.6), shade(lip, rnd.uniform(0.85, 1.1)), 1, (1.2, 1, 0.7), 0.25, k)
        # rideau : 8 bandes qui s'écartent en tombant (parabole)
        nb = 8
        for k in range(nb):
            z0 = ztop - k * th / nb
            z1 = z0 - th / nb
            yy0 = y0 - (k / nb) ** 2 * th * 0.18
            yy1 = y0 - ((k + 1) / nb) ** 2 * th * 0.18
            ww = w * (1 + 0.12 * k / nb)
            m.box((0, (yy0 + yy1) / 2 - 0.6, (z0 + z1) / 2), (ww, 1.0, z0 - z1 + 0.3), col, 0, wm, (math.atan2(yy0 - yy1, z0 - z1), 0))
            if not frozen_fx and k % 2:
                for j in range(3):  # filets d'écume sur le rideau
                    m.box((rnd.uniform(-ww / 2.4, ww / 2.4), (yy0 + yy1) / 2 - 1.3, (z0 + z1) / 2), (rnd.uniform(0.6, 1.4), 0.3, th / nb * 1.2), (1, 1, 1), 0, fm)
        out += th * 0.18 + 1
        yb = -out
        if t < tiers - 1:  # vasque intermédiaire
            m.cyl((0, yb - 3, zbot - 2.5), (0, yb - 3, zbot + 0.4), w * 0.75, w * 0.8, shade(lip, 0.9), 12)
            m.disc((0, yb - 3, zbot + 0.45), w * 0.7, col, 16, wm if lava else mat_pool(col))
            out += 4
        if not frozen_fx:
            for k in range(12):  # écume au pied
                m.ico((rnd.uniform(-w / 2, w / 2), yb - rnd.uniform(0, 4), zbot + rnd.uniform(0, 1.6)), rnd.uniform(1.0, 2.4), (1, 1, 1), 1, (1, 1, 0.55), 0.2, k + t * 20, fm)
            for k in range(5):  # embrun
                m.ico((rnd.uniform(-w / 2.5, w / 2.5), yb - 2 - rnd.uniform(0, 3), zbot + rnd.uniform(2, 6)), rnd.uniform(2.5, 4.5), (1, 1, 1), 1, (1.3, 1, 1), 0.2, k + 50, mm)
    if pool:
        yb = -out - w * 0.6
        m.disc((0, yb, 0.2), w * 1.05, col, 28, wm if lava else mat_pool(col, frozen))
        for k in range(3 if not lava else 0):
            m.torus((0, yb + w * 0.4, 0.3), w * (0.35 + 0.22 * k), 0.12, (1, 1, 1), 28, 3, L.mat_emit("Onde", (0.9, 0.97, 1.0), 1.2, 0.5))
        for k in range(14):
            a = k / 14 * math.tau
            m.ico((math.cos(a) * w * 1.1, yb + math.sin(a) * w * 1.1, 0.5), rnd.uniform(1.4, 2.6), shade(lip, rnd.uniform(0.8, 1.1)), 1, (1, 1, 0.6), 0.25, k + 80)
    return out

def mat_pool(col=(0.25, 0.65, 0.95), frozen=False):
    if frozen:
        return L.mat_vc("GlaceBassin", 0.05, 0.12, 0, 0.8, 1.0)
    return L.mat_water("BassinV2", shade(col, 0.6), emit=0.15)

def river(m, pts, width, col=(0.25, 0.62, 0.95), bank=H("8f8798"), rnd=None, mat=None, glow=0.0):
    """Ruban d'eau suivant une polyligne (x, y, z), berges en galets."""
    rnd = rnd or random.Random(3)
    wm = mat or L.mat_water("Riviere", col, emit=glow)
    for a, b in zip(pts, pts[1:]):
        a, b = V(a), V(b)
        d = b - a
        ang = math.atan2(d.y, d.x)
        m.box((a + b) / 2, (d.length + width * 0.25, width, 0.5), col, ang, wm)
        n = V((-math.sin(ang), math.cos(ang), 0))
        for s in (-1, 1):
            for k in range(int(d.length / 3) + 1):
                p = a + d * (k / max(1, int(d.length / 3))) + n * s * (width / 2 + rnd.uniform(0, 1.5))
                m.ico(p, rnd.uniform(0.8, 1.8), shade(bank, rnd.uniform(0.8, 1.15)), 0, (1.3, 1, 0.6))

# ---------------- ruines ----------------
def ruin_wall(m, rnd, length=18, h=12, stone=H("a49c90"), ivy=H("4f8a35"), window=True):
    """Pan de mur effondré : profil irrégulier, baie en arc, blocs tombés, lierre."""
    x = -length / 2
    while x < length / 2:
        bl = rnd.uniform(1.8, 3.2)
        top = h * (0.35 + 0.65 * abs(math.sin((x / length + 0.3) * 2.6))) * rnd.uniform(0.8, 1.05)
        rows = max(1, int(top / 1.5))
        for r in range(rows):
            if window and abs(x) < 3 and 3 < r * 1.5 < 9:
                continue
            m.box((x + bl / 2 + (r % 2) * 0.6, 0, r * 1.5 + 0.75), (bl - 0.1, 2.2 + rnd.uniform(-0.2, 0.2), 1.42), shade(stone, rnd.uniform(0.8, 1.12)))
        x += bl
    if window:
        ring_blocks(m, (0, 0, 9), 3.2, 0.9, 2.4, shade(stone, 1.1), 0, math.pi, 9, "y", rnd)
    for k in range(7):
        m.box((rnd.uniform(-length / 2, length / 2), rnd.uniform(-5, 5), 0.6), (rnd.uniform(1.5, 3), rnd.uniform(1.2, 2.2), 1.2), shade(stone, rnd.uniform(0.75, 1.05)), rnd.uniform(0, 3), None, (rnd.uniform(-0.3, 0.3), rnd.uniform(-0.3, 0.3)))
    if ivy:
        for k in range(9):
            xx = rnd.uniform(-length / 2, length / 2)
            for j in range(rnd.randint(2, 5)):
                m.ico((xx + rnd.uniform(-0.8, 0.8), -1.25 * rnd.choice((-1, 1)), 1 + j * 1.4 + rnd.uniform(0, 1)), rnd.uniform(0.6, 1.1), shade(ivy, rnd.uniform(0.8, 1.2)), 0, (1, 0.5, 1))

def broken_columns(m, rnd, n=5, r=1.4, stone=H("d8cfc0"), spacing=6):
    for k in range(n):
        h = rnd.uniform(4, 14)
        x = (k - n / 2) * spacing
        m.box((x, 0, 0.6), (r * 2.6, r * 2.6, 1.2), shade(stone, 0.8))
        segs = int(h / 2.5) + 1
        for s in range(segs):
            m.cyl((x, 0, 1.2 + s * 2.5), (x, 0, 1.2 + min(h, (s + 1) * 2.5)), r, r * 0.97, shade(stone, rnd.uniform(0.9, 1.08)), 10)
        if h > 11:
            m.box((x, 0, h + 1.6), (r * 2.8, r * 2.8, 1.0), shade(stone, 1.1))

# ---------------- falaises en strates ----------------
def cliff_slab(m, rnd, w=30, h=40, d=14, col=H("9c8fa3"), top=None, layers=None):
    """Bloc de falaise stratifié : dalles empilées légèrement décalées, arêtes, éboulis au pied."""
    layers = layers or max(4, int(h / 5))
    z = 0.0
    for k in range(layers):
        lh = h / layers * rnd.uniform(0.8, 1.2)
        ww = w * rnd.uniform(0.78, 1.0) * (1 - 0.25 * k / layers)
        dd = d * rnd.uniform(0.8, 1.0) * (1 - 0.3 * k / layers)
        off = V((rnd.uniform(-2, 2), rnd.uniform(-1.5, 1.5), 0))
        cc = shade(col, 0.82 + 0.22 * ((k * 3) % 4) / 3)
        segs = max(1, int(ww / 16))
        for s in range(segs):
            x = -ww / 2 + (s + 0.5) * ww / segs
            p = off + V((x, rnd.uniform(-0.6, 0.6), z + lh / 2))
            m.ico(p, 1.0, shade(cc, rnd.uniform(0.92, 1.06)), 1, ((ww / segs) * 0.62, dd * 0.62, lh * 0.85), 0.14, rnd.randint(0, 9999), rot=rnd.uniform(-0.1, 0.1))
        z += lh
    if top:
        m.box((0, 0, z + 0.4), (w * 0.7, d * 0.6, 1.2), top)
        for k in range(4):
            m.ico((rnd.uniform(-w * 0.3, w * 0.3), rnd.uniform(-d * 0.2, d * 0.2), z + 1.5), rnd.uniform(1.5, 3), shade(top, rnd.uniform(0.9, 1.2)), 1, (1, 1, 0.6))
    for k in range(10):
        m.ico((rnd.uniform(-w / 2, w / 2), -d / 2 - rnd.uniform(1, 5), 0.6), rnd.uniform(0.8, 2.2), shade(col, rnd.uniform(0.7, 1.0)), 0, (1.2, 1, 0.7))
    return z

# ---------------- arbres riches ----------------
def tree_rich(m, rnd, h=13, trunk=H("8a5a34"), crown=H("4fb63a"), r=8.0, blossoms=None, roots=True, bend=0.1, clusters=13):
    """Tronc courbe, racines, branches, couronne de nombreux bouquets (dessus plus clair, dessous plus sombre)."""
    pts = []
    for k in range(6):
        t = k / 5
        pts.append(V((math.sin(t * 2.1) * h * bend, math.cos(t * 1.3) * h * bend * 0.4 - h * bend * 0.4, t * h)))
    for a, b, k in zip(pts, pts[1:], range(5)):
        m.cyl(a, b, 1.7 * (1 - k * 0.13), 1.7 * (1 - (k + 1) * 0.13), shade(trunk, 0.95 + 0.05 * (k % 2)), 7)
    if roots:
        for k in range(5):
            a = k / 5 * math.tau + rnd.uniform(-0.3, 0.3)
            m.cyl((math.cos(a) * 2.8, math.sin(a) * 2.8, -0.3), (math.cos(a) * 0.4, math.sin(a) * 0.4, 2.2), 0.45, 0.8, shade(trunk, 0.9), 5)
    top = pts[-1]
    for k in range(4):
        a = k / 4 * math.tau + rnd.uniform(0, 0.8)
        b = top + V((math.cos(a) * r * 0.7, math.sin(a) * r * 0.7, r * rnd.uniform(-0.1, 0.35)))
        m.cyl(top - V((0, 0, h * 0.18)), b, 0.55, 0.25, trunk, 5)
    for k in range(clusters):
        a = rnd.uniform(0, math.tau)
        rr = r * math.sqrt(rnd.uniform(0.05, 1.0)) * 0.85
        z = rnd.uniform(-0.35, 0.55) * r
        light = 0.78 + 0.32 * (z / r + 0.35)
        m.ico(top + V((math.cos(a) * rr, math.sin(a) * rr, z + r * 0.45)), r * rnd.uniform(0.45, 0.62), shade(crown, light * rnd.uniform(0.94, 1.06)), 1, (1, 1, 0.82), 0.16, rnd.randint(0, 999))
    if blossoms:
        for k in range(18):
            a = rnd.uniform(0, math.tau)
            p = top + V((math.cos(a) * r * rnd.uniform(0.6, 1.0), math.sin(a) * r * rnd.uniform(0.6, 1.0), rnd.uniform(-r * 0.2, r * 0.85)))
            m.ico(p, r * rnd.uniform(0.1, 0.17), shade(blossoms, rnd.uniform(0.95, 1.1)), 0)

def lamp_post(m, rnd, h=8, metal=H("2a2430"), light=WARM):
    m.cyl((0, 0, 0), (0, 0, 0.8), 0.8, 0.7, metal, 8)
    m.cyl((0, 0, 0.8), (0, 0, h), 0.28, 0.22, metal, 6)
    m.cyl((0, 0, h - 0.3), (1.6, 0, h + 0.4), 0.14, 0.14, metal, 4)
    m.box((1.8, 0, h - 1.0), (1.2, 1.2, 1.6), light, 0, L.mat_emit("Lanterne", light, 6))
    m.cyl((1.8, 0, h - 0.1), (1.8, 0, h + 0.8), 1.0, 0.1, metal, 4)
