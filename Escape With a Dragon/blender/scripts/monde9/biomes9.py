# Relief continu de la carte (village + 12 biomes collés) et habillage de chaque biome.
# Dimensions réelles (Layout.luau) : biome 260 (long) × 200 (large), chemin 70, nids à x ±62.
import math, random, zlib, bpy
from mathutils import Vector as V, noise
import lib9 as L
import props9 as P
import archi9 as A

BLEN, Y0 = 260.0, 200.0  # le biome 1 commence à y Blender 200 (z Roblox -200)

def biome_y(i):
    return Y0 + BLEN * (i - 1), Y0 + BLEN * i

def biome_at(y):
    if y < Y0:
        return 0
    return min(12, int((y - Y0) // BLEN) + 1)

H = L.hexc
# palette : sol A, sol B, chemin, falaise, sommet des falaises, relief (amplitude), hauteur des falaises
BIOMES = {
    1: dict(nom="Prairie enchantée", g1=H("5fc23e"), g2=H("93dc4f"), path=H("e8c486"), cliff=H("9c8fa3"), top=H("62b84a"), amp=3.0, ch=70, terr=10),
    2: dict(nom="Forêt ancestrale", g1=H("2f7a33"), g2=H("4e9a3c"), path=H("8c6a45"), cliff=H("6e6b58"), top=H("2f6e2c"), amp=4.0, ch=95, terr=12),
    3: dict(nom="Désert oublié", g1=H("e7bd72"), g2=H("f3d494"), path=H("c49559"), cliff=H("c97f4b"), top=H("e6b56a"), amp=7.0, ch=80, terr=9),
    4: dict(nom="Marais mystérieux", g1=H("3d5a30"), g2=H("526c38"), path=H("7a6040"), cliff=H("5a5650"), top=H("4d7038"), amp=1.6, ch=60, terr=14),
    5: dict(nom="Royaume glacé", g1=H("e8f2ff"), g2=H("cfe6fb"), path=H("9fd2ef"), cliff=H("86bfe6"), top=H("f5faff"), amp=2.5, ch=105, terr=10),
    6: dict(nom="Terres volcaniques", g1=H("5a3a30"), g2=H("7a4a34"), path=H("8a5a3a"), cliff=H("3d2a26"), top=H("6a3a2c"), amp=4.0, ch=100, terr=8),
    7: dict(nom="Vallée électrique", g1=H("4a5290"), g2=H("5f6ab0"), path=H("8a92b8"), cliff=H("3a4070"), top=H("5c74c8"), amp=3.0, ch=90, terr=11),
    8: dict(nom="Grottes de cristal", g1=H("5b4690"), g2=H("7a5cb8"), path=H("b4a2e0"), cliff=H("45356a"), top=H("6e56a8"), amp=2.5, ch=130, terr=13),
    9: dict(nom="Royaume céleste", g1=H("fbf6ff"), g2=H("efe6ff"), path=H("f2cf6e"), cliff=H("f6f0ff"), top=H("ffffff"), amp=2.0, ch=40, terr=20),
    10: dict(nom="Terres corrompues", g1=H("3f2347"), g2=H("562a5c"), path=H("5a3a58"), cliff=H("2a1630"), top=H("6a2470"), amp=3.5, ch=95, terr=9),
    11: dict(nom="Royaume du néant", g1=H("231a3a"), g2=H("33265a"), path=H("57478a"), cliff=H("17112a"), top=H("3d2d70"), amp=2.0, ch=110, terr=16),
    12: dict(nom="Dimension primordiale", g1=H("2b2570"), g2=H("3c3296"), path=H("8a7ff0"), cliff=H("1f1a55"), top=H("5040b0"), amp=2.5, ch=120, terr=15),
}
VILLAGE = dict(nom="Village", g1=H("6dc74a"), g2=H("8ad65a"), path=H("b6aec4"), cliff=H("7f9a6c"), top=H("6ab84f"), amp=0.0, ch=55, terr=9)

def params(y):
    """Paramètres du relief en y, fondus sur ±30 studs autour de chaque frontière (transitions douces)."""
    b = biome_at(y)
    P0 = BIOMES.get(b, VILLAGE)
    if b == 0:
        edge = Y0 - y
        if edge < 30:
            return mix(BIOMES[1], VILLAGE, 0.5 + edge / 60), 0
        return VILLAGE, 0
    y0, y1 = biome_y(b)
    if y - y0 < 45:
        prev = BIOMES.get(b - 1, VILLAGE)
        return mix(prev, P0, 0.5 + (y - y0) / 90), b
    if y1 - y < 45 and b < 12:
        return mix(BIOMES[b + 1], P0, 0.5 + (y1 - y) / 90), b
    return P0, b

def mix(a, b, t):
    t = max(0.0, min(1.0, t))
    out = {}
    for k in a:
        va, vb = a[k], b[k]
        if isinstance(va, tuple):
            out[k] = L.lerp3(va, vb, t)
        elif isinstance(va, (int, float)):
            out[k] = va + (vb - va) * t
        else:
            out[k] = vb if t > 0.5 else va
    return out

def sstep(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)

# V2 : clairière de la structure emblématique (côté +x, à yc - 75) et gorges des cascades
EMB_R = 52
def emblem_spot(i):
    y0, y1 = biome_y(i)
    yc = (y0 + y1) / 2
    if i == 12:
        return (0.0, yc)
    return (122.0, yc - 75)

# cascades : (côté, décalage depuis le centre du biome, largeur, paliers, sorte)
FALLS = {1: [(-1, -12, 16, 3, "eau"), (1, 30, 9, 1, "eau")], 2: [(-1, 18, 14, 2, "eau"), (1, 40, 10, 1, "eau")],
         4: [(1, 95, 9, 1, "eau")], 5: [(-1, 18, 14, 1, "gel"), (-1, -82, 10, 2, "gel")], 6: [(-1, 28, 10, 1, "lave")], 8: [(1, 90, 8, 1, "cristal")],
         10: [(-1, -22, 9, 1, "poison")], 12: [(-1, -40, 10, 2, "prisme"), (1, -105, 10, 2, "prisme")]}

def falls_of(i):
    y0, y1 = biome_y(i)
    yc = (y0 + y1) / 2
    return [(s, yc + dy, w, t, k) for s, dy, w, t, k in FALLS.get(i, [])]

VFALLS = [("x", -1, 70, 16), ("x", 1, -10, 14), ("y", -1, 120, 14), ("y", -1, -130, 12)]

def height(x, y, pr):
    hh = _height(x, y, pr)
    b = biome_at(y)
    if 1 <= b <= 12 and b != 12:
        cx, cy = emblem_spot(b)
        d = math.hypot(x - cx, y - cy)
        if d < EMB_R + 30:
            k = sstep(EMB_R + 30, EMB_R, d)
            hh = hh * (1 - k) + pr["amp"] * 0.6 * k
    return hh

def _cliff_k(x, y, ax):
    b = biome_at(y)
    if 1 <= b <= 12:
        for s, fy, w, t, kind in falls_of(b):
            if s * x > 0 and abs(y - fy) < w / 2 + 10:
                g = sstep(w / 2 + 10, w / 2 + 2, abs(y - fy))
                return sstep(102, 150, ax) * (1 - g) + sstep(124, 131, ax) * g
    return sstep(102, 150, ax)

def _height(x, y, pr):
    ax = abs(x)
    n = noise.noise(V((x * 0.02, y * 0.02, 0.3)))
    n2 = noise.noise(V((x * 0.006, y * 0.006, 4.1)))
    if y < Y0:  # village : plat, collines au-delà de 290 / derrière
        d = max(ax - 285, -(y + 255), 0)
        k = sstep(0, 70, d)
        for (axis, s, u, w) in VFALLS:  # gorges des cascades du village (paroi presque verticale)
            if axis == "x" and s * x > 0 and abs(y - u) < w / 2 + 10:
                g = sstep(w / 2 + 10, w / 2 + 2, abs(y - u))
                k = k * (1 - g) + sstep(12, 19, ax - 285) * g
            elif axis == "y" and abs(x - u) < w / 2 + 10 and y < -235:
                g = sstep(w / 2 + 10, w / 2 + 2, abs(x - u))
                k = k * (1 - g) + sstep(12, 19, -(y + 255)) * g
        hh = k * (pr["ch"] + 25 * n2) + 0.0
        return hh + (n * 2.5 * sstep(0, 20, d))
    meadow = sstep(36, 60, ax) * pr["amp"] * (1.2 + n) * 1.2
    cliff = _cliff_k(x, y, ax) * pr["ch"] * (0.75 + 0.5 * (n2 + 0.5))
    if cliff > 6:  # strates (falaises en terrasses)
        t = pr["terr"]
        cliff = math.floor(cliff / t) * t + (cliff % t) * 0.25
    hh = meadow + cliff
    if y > Y0 + BLEN * 12 - 20:  # mur de fin
        hh += sstep(0, 60, y - (Y0 + BLEN * 12 - 20)) * 140
    return hh

NOEL = False

def ground_color(x, y, z, pr, rnd):
    c = _ground_color(x, y, z, pr, rnd)
    if NOEL and y < Y0 - 4:  # village enneigé (les biomes gardent leur identité)
        n = noise.noise(V((x * 0.04, y * 0.04, 3.3)))
        c = L.lerp3(c, (0.86, 0.9, 0.98), 0.72 + 0.12 * n)
    return c

GROUND_VAR = {4: (H("3e3424"), 0.85), 5: (H("a9d4f2"), 0.45), 6: (H("2a2020"), 0.7), 7: (H("2c3260"), 0.5),
              8: (H("3a2a60"), 0.5), 9: (H("ffe9b8"), 0.35)}

def _ground_color(x, y, z, pr, rnd):
    ax = abs(x)
    n = noise.noise(V((x * 0.05, y * 0.05, 1.7)))
    if ax < 37 and y >= Y0 - 2:
        n2 = noise.noise(V((x * 0.17, y * 0.17, 6.1)))  # CQ V10 : grain plus fin, chemin moins uniforme
        c = L.shade(pr["path"], 0.88 + 0.14 * n + 0.08 * n2)
        return L.lerp3(c, pr["g1"], sstep(31, 38, ax))
    base = L.lerp3(pr["g1"], pr["g2"], 0.5 + 0.5 * n)
    bb = biome_at(y)
    if 37 < ax < 112 and bb in GROUND_VAR:  # CQ V8 : variations du sol propres au biome (vase, neige, cendres)
        col, k = GROUND_VAR[bb]
        w = sstep(-0.15, 0.35, noise.noise(V((x * 0.03, y * 0.03, 4.4)))) * k * sstep(37, 46, ax)
        base = L.lerp3(base, col, w)
    if y >= Y0 and z < -0.05 and ax < 108:  # CQ V10 : fond et berges des creux (eau du marais, lit de lave)
        base = L.lerp3(base, H("1f2318") if bb == 4 else H("1a1210"), min(1.0, -z / 1.4))
    if z > 5 and ax > 96:
        t = pr["terr"]
        band = 0.82 + 0.22 * ((int(z / t * 2)) % 3) / 2
        rockc = L.shade(pr["cliff"], band)
        k = sstep(5, 14, z)
        c = L.lerp3(base, rockc, k)
        if ax > 150 and noise.noise(V((x * 0.03, y * 0.03, 9))) > 0.1:
            c = L.lerp3(c, pr["top"], 0.6)
        return c
    return base

def build_terrain(y_from, y_to, x_half=300, step=4.0, name="Terrain", c=None):
    """Maille du relief entre y_from et y_to (couleur par sommet Col + densité de dispersion `dens`)."""
    import bmesh
    rnd = random.Random(int(y_from))
    nx = int(2 * x_half / step) + 1
    ny = int((y_to - y_from) / step) + 1
    me = bpy.data.meshes.new(name)
    verts, faces, cols, dens, edge, roc, pathd = [], [], [], [], [], [], []
    for j in range(ny):
        y = y_from + j * step
        for i in range(nx):
            x = -x_half + i * step
            pr, b = params(y)
            jx = x + (noise.noise(V((x * 0.1, y * 0.1, 2))) * 1.4 if abs(x) > 40 else 0)
            z = height(jx, y, pr)
            verts.append((jx, y, z))
            cols.append(ground_color(jx, y, z, pr, rnd))
            ax = abs(x)
            d = 0.0
            if y >= Y0:
                d = sstep(40, 56, ax) * (1 - sstep(96, 112, ax))
            else:
                d = sstep(275, 290, ax) * 0.6 + sstep(-250, -262, y) * 0.6
            dens.append(d)
            edge.append(sstep(32, 36, ax) * (1 - sstep(38, 44, ax)) if y >= Y0 else 0.0)
            pathd.append((1 - sstep(26, 32, ax)) if y >= Y0 else 0.0)
            roc.append(sstep(104, 125, ax) * (1 - sstep(200, 240, ax)) if y >= Y0 else sstep(290, 320, ax))
    for j in range(ny - 1):
        for i in range(nx - 1):
            a = j * nx + i
            faces.append((a, a + 1, a + nx + 1, a + nx))
    me.from_pydata(verts, [], faces)
    me.update()
    ca = me.color_attributes.new("Col", "FLOAT_COLOR", "POINT")
    for k, cc in enumerate(cols):
        v = me.vertices[k]
        if v.co.z > 6 and abs(v.co.x) > 100 and v.normal.z > 0.86:
            pr, b = params(v.co.y)
            cc = L.lerp3(cc, L.shade(pr["top"], 0.9 + 0.2 * noise.noise(V((v.co.x * 0.05, v.co.y * 0.05, 3)))), 0.85)
        ca.data[k].color = (*cc, 1)
    da = me.attributes.new("dens", "FLOAT", "POINT")
    da.data.foreach_set("value", dens)
    ea = me.attributes.new("edge", "FLOAT", "POINT")
    ea.data.foreach_set("value", edge)
    ra = me.attributes.new("roc", "FLOAT", "POINT")
    ra.data.foreach_set("value", roc)
    pa = me.attributes.new("pathd", "FLOAT", "POINT")
    pa.data.foreach_set("value", pathd)
    me.materials.append(L.mat_ground())
    for p in me.polygons:
        p.use_smooth = False
    o = bpy.data.objects.new(name, me)
    return L.link(o, c)

def ground_z(x, y):
    pr, b = params(y)
    return height(x, y, pr)

# ---------------- modèles par biome ----------------
TPL = {}
L.RESET_HOOKS.append(TPL.clear)

def tpl(key, fn, **kw):
    """Modèle mis en cache dans une collection cachée (instancié ensuite)."""
    if key in TPL:
        return TPL[key]
    m = L.Mesh()
    fn(m, random.Random(zlib.crc32(key.encode()) % 9999), **kw)  # CQ V10 lot 2 : graine stable (hash() change à chaque lancement)
    o = m.obj(key, c=L.coll("Modeles", hide=True))
    TPL[key] = o
    return o

def place(key, x, y, rot=None, s=1.0, dz=0.0, rnd=None, c=None, tilt=(0, 0)):
    o = TPL[key]
    rot = rot if rot is not None else (rnd.uniform(0, math.tau) if rnd else 0)
    return L.inst(o, (x, y, ground_z(x, y) + dz), rot, s, c, tilt)

def free_spot(rnd, y0, y1, xmin=48, xmax=98, avoid=()):
    for _ in range(40):
        x = rnd.choice((-1, 1)) * rnd.uniform(xmin, xmax)
        y = rnd.uniform(y0 + 10, y1 - 10)
        if all((V((x, y)) - V(a)).length > r for a, r in avoid):
            return x, y
    return x, y

def nests_of(i):
    y0, y1 = biome_y(i)
    yc = (y0 + y1) / 2
    out = []
    for n in (1, 2, 3):
        side = 1 if n % 2 == 0 else -1
        out.append((side * 62, yc - (n - 2) * 70))
    return out

def scatter_small(ter, i, kind, c):
    """Herbes, fleurs, cailloux dispersés par nœuds géométriques sur la maille du biome."""
    pr = BIOMES[i] if i else VILLAGE
    rnd = random.Random(i * 7)
    small = []
    def mk(key, fn, **kw):
        small.append(tpl(key, fn, **kw))
    if kind in ("prairie", "foret", "village"):
        g = pr["g2"]
        for k in range(3):
            mk(f"herbe{i}_{k}", P.grass_tuft, col=L.shade(g, 0.8 + 0.15 * k), h=2.2 + k * 0.6)
        cols = [(1, 0.45, 0.7), (1, 0.9, 0.3), (1, 1, 1), (0.6, 0.5, 1)] if kind != "foret" else [(1, 1, 0.8), (0.9, 0.5, 1)]
        mk(f"fleurs{i}", P.flower_patch, cols=cols)
    elif kind == "desert":
        mk(f"galets{i}", P.pebble, col=L.shade(pr["cliff"], 1.1), r=1.2)
        mk(f"herbe_seche{i}", P.grass_tuft, col=H("b89a4a"), h=1.6)
    elif kind == "marais":
        mk(f"roseaux{i}", P.reeds)
        mk(f"herbe{i}", P.grass_tuft, col=H("4f6b2e"), h=2.6)
    elif kind == "glace":
        mk(f"glacons{i}", P.pebble, col=H("dff1ff"), r=1.1)
        mk(f"herbe_givre{i}", P.grass_tuft, col=H("c9e6f6"), h=1.5)
    elif kind == "volcan":
        mk(f"scories{i}", P.pebble, col=H("2a1d1b"), r=1.3)
    elif kind == "foudre":
        mk(f"ferraille{i}", P.pebble, col=H("6b7090"), r=1.0)
        mk(f"herbe_bleue{i}", P.grass_tuft, col=H("5b6fb3"), h=1.8)
    elif kind == "cristal":
        mk(f"eclats{i}", P.crystal_cluster, h=3, col=H("ff8fe0"), base=H("3a2d55"), glow=3, n=4)
        mk(f"eclats_b{i}", P.crystal_cluster, h=2.5, col=H("7fe7ff"), base=H("3a2d55"), glow=3, n=3)
    elif kind == "celeste":
        mk(f"nuage_bas{i}", P.cloud, r=2.5, n=4)
        mk(f"fleur_or{i}", P.flower_patch, cols=[(1, 0.85, 0.35), (1, 1, 1)])
    elif kind == "corrompu":
        mk(f"epines{i}", P.crystal_cluster, h=3.5, col=H("5a1f60"), base=H("1d1220"), glow=0, n=4)
        mk(f"herbe_morte{i}", P.grass_tuft, col=H("4a2a4f"), h=2)
    elif kind == "neant":
        mk(f"debris{i}", P.pebble, col=H("2a2140"), r=1.0)
    elif kind == "cosmos":
        mk(f"poussiere{i}", P.crystal_cluster, h=2.2, col=H("fff0a0"), base=H("1d1847"), glow=6, n=3)
    if small:
        L.scatter(ter, small, 0.05 if kind not in ("cristal", "cosmos") else 0.012, seed=i, scale=(0.7, 1.5), name=f"Disp{i}")
    # CQ V10 lot 2 : Céleste, cailloux du chemin blanc-or pâle et deux fois moins nombreux (étaient orange vif sur le pavage)
    dcol = H("f4ead2") if i == 9 else pr["path"]
    dalle = [tpl(f"dalle{i}_{k}", P.pebble, col=L.shade(dcol, 0.95 + 0.1 * k), r=2.6) for k in range(2)]
    L.scatter(ter, dalle, 0.0025 if i == 9 else 0.005, seed=i + 60, scale=(0.7, 1.4), name=f"Dalle{i}", attr="pathd")
    # bordure du chemin (pierres) et rochers accrochés aux parois
    bord = [tpl(f"bord{i}_{k}", P.pebble, col=L.shade(H("e8dcc0") if i == 9 else pr["path"], 0.75 + 0.1 * k), r=1.6) for k in range(2)]  # CQ V10 lot 2 : Céleste sans pierres orange
    L.scatter(ter, bord, 0.22, seed=i + 50, scale=(0.8, 1.6), name=f"Bord{i}", attr="edge")
    paroi = [tpl(f"paroi{i}_{k}", P.rock, r=5, col=L.shade(pr["cliff"], 0.85 + 0.15 * k), sq=0.8, n=2) for k in range(2)]
    L.scatter(ter, paroi, 0.0016, seed=i + 80, scale=(0.5, 1.4), name=f"Paroi{i}", attr="roc")

# ---------------- portes d'entrée nommées (transitions) ----------------
GATE = {
    1: dict(col=H("e9dcc4"), key=H("ff8fd0")), 2: dict(col=H("7a6a4c"), key=H("7dff9a")), 3: dict(col=H("d29a5c"), key=H("ffc23a")),
    4: dict(col=H("4c5a40"), key=H("a8ff5a")), 5: dict(col=H("bfe4ff"), key=H("7ee0ff")), 6: dict(col=H("2b2020"), key=H("ff6a1a")),
    7: dict(col=H("5a6080"), key=H("6ad0ff")), 8: dict(col=H("5b4686"), key=H("ff7ae6")), 9: dict(col=H("fff4d6"), key=H("ffd84a")),
    10: dict(col=H("3a1f3f"), key=H("c43cff")), 11: dict(col=H("1d1630"), key=H("9a5cff")), 12: dict(col=H("2b2366"), key=H("9ff2ff")),
}

def text3d(txt, loc, size, col, rot=(math.pi / 2, 0, 0), extrude=0.6, glow=0.0, c=None):
    cu = bpy.data.curves.new("Txt", "FONT")
    cu.body = txt
    cu.align_x = "CENTER"
    cu.size = size
    cu.extrude = extrude
    o = bpy.data.objects.new("Txt", cu)
    o.location = V(loc)
    o.rotation_euler = rot
    mat = L.mat_emit("Texte", col, glow) if glow else L.mat_vc("TexteVC")
    if not glow:
        m = bpy.data.materials.new("TexteCol")
        m.use_nodes = True
        b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        b.inputs["Base Color"].default_value = (*col, 1)
        b.inputs["Roughness"].default_value = 0.4
        mat = m
    cu.materials.append(mat)
    return L.link(o, c)

def gate(i, c):
    """Porte d'entrée du biome i : deux piliers thématiques reliés par une arche + nom du biome."""
    y0, _ = biome_y(i)
    g = GATE[i]
    m = L.Mesh()
    rnd = random.Random(i)
    span = 84
    P.arch(m, rnd, span=span, h=40, col=g["col"], thick=6, keystone=g["key"], n=18, glow=True)
    gm = L.mat_emit("Porte", g["key"], 7)
    for s in (-1, 1):
        m.shard((s * span / 2, 0, 18), (s * span / 2, 0, 52), 2.6, g["key"], 6, gm)
        m.torus((s * span / 2, 0, 28), 4.8, 0.45, g["key"], 20, 4, gm)
    o = m.obj(f"Porte{i}", c=c)
    o.location = (0, y0, 0)
    # panneau du nom (face au joueur qui arrive)
    pm = L.Mesh()
    pm.box((0, 0, 0), (48, 1.5, 8.4), (0.035, 0.03, 0.05))
    pm.box((0, 0.3, 0), (50, 1.0, 9.6), g["key"], mat=L.mat_emit("Cadre", g["key"], 2.5))
    p = pm.obj(f"Panneau{i}", c=c)
    p.location = (0, y0 - 1.2, 36.5)
    text3d(f"{i}. {BIOMES[i]['nom'].upper()}", (0, y0 - 2.2, 35.0), 4.0, (1, 0.97, 0.9), extrude=0.25, glow=1.6, c=c)
    L.point((0, y0 - 8, 30), 4000, g["key"], 8, c)

# ---------------- habillage des biomes ----------------
GUARDIANS = {1: "SeigneurDesSaisons", 2: "RoiDesRonces", 3: "SphinxDraconique", 4: "HydreDesTourbieres", 5: "CryodrakeSouverain",
             6: "Infernus", 7: "Fulgurion", 8: "GeodeImperiale", 9: "Solaris", 10: "Corrupteur", 11: "VoidlingAncien", 12: "OmegaDraconis"}
EGG = {1: H("ff9fd8"), 2: H("7dff8a"), 3: H("ffcf5a"), 4: H("b6ff5a"), 5: H("8fe6ff"), 6: H("ff6a2a"), 7: H("6ad0ff"), 8: H("ff7ae6"),
       9: H("fff0a0"), 10: H("c43cff"), 11: H("9a5cff"), 12: H("a8f6ff")}

def lair(i, c, side=1, with_dragon=True):
    """Repaire du gardien : grotte creusée dans la falaise, lueur, ossements et trésor, gardien endormi devant."""
    y0, y1 = biome_y(i)
    pr = BIOMES[i]
    yl = y1 - 55
    x = side * 112
    rnd = random.Random(100 + i)
    m = L.Mesh()
    rockc = L.shade(pr["cliff"], 0.85)
    # bouche de la grotte : arc de gros rochers
    for k in range(13):
        a = math.pi * k / 12
        m.ico((0, math.cos(a) * 22, 4 + math.sin(a) * 26), rnd.uniform(6, 9), L.shade(rockc, rnd.uniform(0.8, 1.15)), 1, (1.1, 1, 1), 0.25, k)
    m.box((6, 0, 14), (10, 40, 32), (0.02, 0.015, 0.03))  # obscurité
    glow = EGG[i]
    gm = L.mat_emit("Repaire", glow, 4)
    for k in range(6):
        m.ico((-2 + rnd.uniform(-3, 3), rnd.uniform(-14, 14), 0.8), rnd.uniform(1, 2.2), (1.0, 0.78, 0.25), 0, mat=L.mat_vc("Tresor", 0.3, 0.6, 0.9))
    for k in range(5):
        m.shard((-4 + rnd.uniform(-4, 2), rnd.uniform(-16, 16), 0), (-6 + rnd.uniform(-4, 2), rnd.uniform(-16, 16), rnd.uniform(3, 7)), 0.6, (0.92, 0.9, 0.82), 4)
    for k in range(4):
        m.shard((0, (k - 1.5) * 9, 26), (-3, (k - 1.5) * 9, 18), 1.5, glow, 5, gm)
    o = m.obj(f"Repaire{i}", c=c)
    o.location = (x, yl, ground_z(x, yl) - 1)
    o.rotation_euler = (0, 0, 0 if side > 0 else math.pi)
    L.point((x - side * 10, yl, ground_z(x, yl) + 12), 9000, glow, 10, c)
    if with_dragon:
        return (x - side * 26, yl, ground_z(x - side * 26, yl))
    return None

def nests(i, c, eggs=True):
    import gardiens9 as GD
    for k, (x, y) in enumerate(nests_of(i)):
        o = GD.nest9(i, EGG[i], random.Random(i * 10 + k)).obj(f"Nid{i}_{k}", c=c)
        o.location = (x, y, ground_z(x, y) - 0.3)
        o.rotation_euler.z = k * 1.3
        o.scale = (1.25, 1.25, 1.25)
        L.point((x, y, ground_z(x, y) + 6), 600, EGG[i], 3, c)

PROPKEYS = {}
L.RESET_HOOKS.append(PROPKEYS.clear)

def in_emblem(i, x, y, margin=10):
    if i == 12 or not (1 <= i <= 12):
        return False
    cx, cy = emblem_spot(i)
    return math.hypot(x - cx, y - cy) < EMB_R + margin

def ring_props(rnd, i, keys, n, c, xmin=50, xmax=98, smin=0.8, smax=1.4, avoid=()):
    y0, y1 = biome_y(i)
    PROPKEYS.setdefault(i, [])
    PROPKEYS[i] += [k for k in keys if k not in PROPKEYS[i]]
    if i != 12:
        avoid = tuple(avoid) + ((emblem_spot(i), EMB_R + 8), ((62, emblem_spot(i)[1]), 30))
    for k in range(n):
        x, y = free_spot(rnd, y0, y1, xmin, xmax, avoid)
        place(rnd.choice(keys), x, y, s=rnd.uniform(smin, smax), rnd=rnd, c=c)

def cliff_props(rnd, i, keys, n, c, smin=1.0, smax=1.8):
    """Décors sur les hauteurs des falaises (silhouette de l'horizon)."""
    y0, y1 = biome_y(i)
    for k in range(int(n * 1.5)):
        x = rnd.choice((-1, 1)) * rnd.uniform(118, 380)
        y = rnd.uniform(y0, y1)
        if in_emblem(i, x, y, 25):
            continue
        place(rnd.choice(keys), x, y, s=rnd.uniform(smin, smax), rnd=rnd, c=c)

def dress(i, c, detail=1.0):
    """Habille le biome i. detail < 1 : moins d'objets (vue d'ensemble)."""
    y0, y1 = biome_y(i)
    yc = (y0 + y1) / 2
    rnd = random.Random(i * 31)
    nav = [((x, y), 16) for x, y in nests_of(i)]
    side = 1 if i % 2 else -1
    nav.append(((side * 95, y1 - 55), 38))
    if i != 12:  # clairière de la structure emblématique + couloir de vue depuis le chemin
        ex, ey = emblem_spot(i)
        nav += [((ex, ey), EMB_R + 10), ((62, ey), 30), ((62, ey - 40), 24), ((62, ey + 40), 24)]
    n = lambda k: max(1, int(k * detail))
    if i == 1:
        tpl("cerisier", P.tree_round, h=13, crown=H("f7a6d4"), r=6.5, blossoms=H("ffd6ee"))
        tpl("arbre_vert", P.tree_round, h=14, crown=H("4fb63a"), r=6)
        tpl("arbre_clair", P.tree_round, h=11, crown=H("8bd64a"), r=5, blossoms=H("fff38a"))
        tpl("rocher_mousse", P.rock, r=4, col=H("a89cae"), moss=H("6dbd4a"))
        tpl("cerisier_geant", P.tree_round, h=34, crown=H("ff9ccf"), r=15, blossoms=H("ffe0f2"))
        ring_props(rnd, i, ["cerisier", "arbre_vert", "arbre_clair", "cerisier"], n(70), c, avoid=nav)
        ring_props(rnd, i, ["rocher_mousse"], n(14), c, avoid=nav)
        cliff_props(rnd, i, ["cerisier", "arbre_vert", "arbre_clair"], n(80), c)
        place("cerisier_geant", -80, yc + 20, 0.4, 1.0, c=c)
        # cercle de pierres du vent
        tpl("menhir", P.column, h=12, col=H("cfc7d9"), broken=False, gold=H("7fe3ff"))
        for k in range(7):
            a = k / 7 * math.tau
            place("menhir", 78 + math.cos(a) * 13, yc - 10 + math.sin(a) * 13, a, 0.8, c=c)
    elif i == 2:
        tpl("geant", P.tree_giant, h=48)
        tpl("geant2", P.tree_giant, h=40, crown=H("2b7d3a"), bark=H("5a3d26"))
        tpl("pin_foret", P.tree_pine, h=26, col=H("1f5a2e"))
        tpl("champi_rouge", P.mushroom, h=5, cap=H("e23a3a"))
        tpl("champi_geant", P.mushroom, h=16, cap=H("ff4a4a"), r=12)
        tpl("ruine", P.column, h=18, col=H("9a9a86"), broken=True)
        tpl("rocher_foret", P.rock, r=5, col=H("7a786a"), moss=H("3f8a33"))
        for k in range(n(16)):
            x, y = free_spot(rnd, y0, y1, 62, 100, nav)
            place(rnd.choice(["geant", "geant2"]), x, y, s=rnd.uniform(0.8, 1.15), rnd=rnd, c=c)
        ring_props(rnd, i, ["pin_foret", "champi_rouge", "ruine", "rocher_foret", "champi_rouge"], n(55), c, 44, 98, avoid=nav)
        cliff_props(rnd, i, ["pin_foret", "geant2"], n(70), c, 1.0, 1.6)
        place("champi_geant", 70, yc + 60, 0.3, 1.0, c=c)
    elif i == 3:
        tpl("cactus", P.cactus, h=12)
        tpl("cactus2", P.cactus, h=8, col=H("3c7a2e"), flower=H("ffd23a"))
        tpl("arche_gres", P.arch, span=30, h=30, col=H("cf8a52"), thick=6)
        tpl("cotes", P.ribcage, L_=34)
        tpl("colonne_sable", P.column, h=20, col=H("e3c58e"), broken=True)
        tpl("obelisque", P.monolith, h=34, col=H("d6ae72"), rune=H("ffcf3a"))
        tpl("rocher_rouge", P.rock, r=6, col=H("c97f4b"), sq=0.9)
        ring_props(rnd, i, ["cactus", "cactus2", "cactus", "rocher_rouge", "colonne_sable"], n(60), c, avoid=nav)
        place("arche_gres", -78, yc + 40, 0.3, 1.2, c=c)
        place("cotes", 72, yc + 40, 0.9, 1.0, c=c)
        place("obelisque", -84, yc - 50, 0.7, 1.0, c=c)
        cliff_props(rnd, i, ["rocher_rouge", "cactus"], n(40), c, 1.2, 2.2)
        oasis = L.Mesh(); oasis.disc((0, 0, 0.4), 16, H("3fb4d8"), 24, L.mat_water("Oasis", H("2fa0d0"))); o = oasis.obj("Oasis", c=c); o.location = (-70, yc - 95, ground_z(-70, yc - 95))
        tpl("palme", P.tree_round, h=16, crown=H("3fa83a"), r=5)
        for k in range(5):
            a = k / 5 * math.tau
            place("palme", -70 + math.cos(a) * 19, yc - 95 + math.sin(a) * 19, a, 1.0, c=c)
    elif i == 4:
        tpl("arbre_mort", P.tree_dead, h=18, col=H("2e2a26"), glow=H("b6ff5a"))
        tpl("champi_lumi", P.mushroom, h=6, cap=H("2fe0c8"), stem=H("c9f5ea"), glow=H("2fe0c8"))
        tpl("champi_violet", P.mushroom, h=4, cap=H("b45aff"), stem=H("e6d0ff"), glow=H("b45aff"))
        tpl("rocher_marais", P.rock, r=4, col=H("4d4a44"), moss=H("5a7a2e"))
        ring_props(rnd, i, ["arbre_mort", "champi_violet", "rocher_marais", "arbre_mort"], n(34), c, avoid=nav)  # CQ V8 : moins de champignons identiques
        cliff_props(rnd, i, ["arbre_mort", "rocher_marais"], n(50), c)
    elif i == 5:
        tpl("sapin_neige", P.tree_pine, h=24, col=H("1c5a4a"), snow=H("f2f8ff"))
        # CQ V10 : verre à facettes en plusieurs tons (bleu, blanc, cyan) au lieu d'un Néon uni sans facettes
        ice = [H("8fe6ff"), H("dff6ff"), H("b8e6ff"), H("ffffff"), H("6fcdf5")]
        tpl("cristal_glace", P.crystal_cluster, h=16, col=H("8fe6ff"), base=H("d8ecff"), glow=0, tones=ice)
        tpl("cristal_glace_g", P.crystal_cluster, h=40, col=H("a8eeff"), base=H("e6f3ff"), glow=0, n=11, tones=ice)
        tpl("arche_glace", P.arch, span=34, h=32, col=H("bfe6ff"), thick=6, keystone=H("7ee0ff"))
        tpl("rocher_glace", P.rock, r=5, col=H("b9d8ef"), moss=H("f4f9ff"))
        ring_props(rnd, i, ["sapin_neige", "sapin_neige", "cristal_glace", "rocher_glace"], n(65), c, avoid=nav)
        cliff_props(rnd, i, ["sapin_neige", "cristal_glace"], n(70), c, 1.0, 1.8)
        place("cristal_glace_g", 84, yc + 30, 0.2, 1.0, c=c)
        place("cristal_glace_g", -88, yc - 80, 1.2, 0.8, c=c)
        place("arche_glace", -74, yc + 70, 0.4, 1.2, c=c)
        lake = L.Mesh(); lake.disc((0, 0, 0.3), 26, H("bfe9ff"), 28, L.mat_vc("GlaceLac", 0.05, 0.15, 0, 0.8, 1.0)); o = lake.obj("LacGele", c=c); o.location = (-82, yc, ground_z(-82, yc))
    elif i == 6:
        tpl("basalte", P.basalt)
        tpl("rocher_lave", P.rock, r=6, col=H("2a1f1e"))
        tpl("arbre_calcine", P.tree_dead, h=14, col=H("1a1212"), glow=H("ff6a1a"))
        ring_props(rnd, i, ["basalte", "rocher_lave", "arbre_calcine", "basalte"], n(55), c, avoid=nav)
        cliff_props(rnd, i, ["basalte", "rocher_lave"], n(60), c, 1.4, 2.4)
        v = L.Mesh(); P.volcano(v, rnd, r=70, h=95); o = v.obj("Volcan", c=c); o.location = (-190, yc + 40, 60)
        v2 = L.Mesh(); P.volcano(v2, rnd, r=45, h=60); o = v2.obj("Volcan2", c=c); o.location = (200, yc - 70, 70)
    elif i == 7:
        tpl("pylone", P.pylon, h=36)
        tpl("roc_metal", P.rock, r=5, col=H("5a5f7a"), sq=0.9)
        tpl("cristal_bleu", P.crystal_cluster, h=12, col=H("6ad0ff"), base=H("2f3352"), glow=6)
        poles = []
        for k in range(8):
            side = -1 if k % 2 else 1
            x, y = side * rnd.uniform(52, 90), y0 + 20 + k * 30
            if in_emblem(i, x, y, 12):
                x = -x
            place("pylone", x, y, rnd.uniform(0, 1), 1.0, c=c)
            poles.append(V((x, y, ground_z(x, y) + 38)))
        lm = L.Mesh()
        for ch in (poles[::2], poles[1::2]):  # arcs entre pylônes d'un même côté (jamais au-dessus du chemin)
            for a, b in zip(ch, ch[1:]):
                P.lightning(lm, rnd, a, b, H("9fe8ff"), 0.25, 3.0, 10)
        lm.obj("ArcsPylones", c=c)  # CQ V8 : arcs permanents (palpitent côté client)
        lm = L.Mesh()  # éclairs du ciel : apparitions brèves et occasionnelles (Monde9Fx), jamais de flash d'écran
        for k in range(6):
            p = V((rnd.uniform(-220, 220), rnd.uniform(y0, y1), 140))
            P.lightning(lm, rnd, p, p + V((rnd.uniform(-30, 30), rnd.uniform(-30, 30), -rnd.uniform(60, 120))), H("c9f2ff"), 0.6, 9, 12)
        lm.obj("Eclairs", c=c)
        ring_props(rnd, i, ["roc_metal", "cristal_bleu", "roc_metal"], n(45), c, avoid=nav)
        cliff_props(rnd, i, ["roc_metal", "cristal_bleu"], n(50), c, 1.4, 2.4)
        tc = L.Mesh()
        for k in range(3):
            P.pylon(tc, rnd, 60, H("4a4f66"), H("ffe96a"))
        o = tc.obj("Tour_tesla", c=c); o.location = (-88, yc + 80, ground_z(-88, yc + 80))
        # CQ V10 : les nuages débordaient de 40 studs sur le Volcan et devenaient de grandes dalles sombres
        tpl("nuage_orage", P.cloud, r=26, col=H("626b96"), n=11, flat=0.7)
        for k in range(n(22)):
            L.inst(TPL["nuage_orage"], (rnd.choice((-1, 1)) * rnd.uniform(60, 280), rnd.uniform(y0 + 30, y1 - 30), rnd.uniform(160, 200)), rnd.uniform(0, 6), rnd.uniform(1.3, 2.2), c)
    elif i == 8:
        tpl("geode_rose", P.crystal_cluster, h=26, col=H("ff7ae6"), base=H("3a2d55"), glow=4, n=9)
        tpl("geode_cyan", P.crystal_cluster, h=20, col=H("7fe7ff"), base=H("3a2d55"), glow=4, n=8)
        tpl("geode_or", P.crystal_cluster, h=14, col=H("ffd36a"), base=H("3a2d55"), glow=5, n=6)
        tpl("cristal_titan", P.crystal_cluster, h=70, col=H("c49aff"), base=H("2a2045"), glow=3.5, n=11)
        ring_props(rnd, i, ["geode_rose", "geode_cyan", "geode_or"], n(55), c, avoid=nav)
        cliff_props(rnd, i, ["geode_rose", "geode_cyan"], n(50), c, 1.5, 2.6)
        place("cristal_titan", -82, yc + 10, 0, 1.0, c=c)
        # côtes de la grotte au-dessus du chemin
        for k in range(5):
            rbm = L.Mesh()
            sp, hh = 230 + (k % 3 - 1) * 26, 150 + ((k * 2) % 3 - 1) * 18  # CQ V10 : côtes de tailles variées
            P.arch(rbm, rnd, span=sp, h=hh, col=L.shade(H("3a2d55"), 0.9 + 0.1 * (k % 2)), thick=12 + 2 * (k % 3), n=22)
            cc = [H("ff7ae6"), H("7fe7ff"), H("c49aff")]
            for kk in range(rnd.randint(7, 12)):
                a = math.pi * (kk + 0.5) / 11 + rnd.uniform(-0.05, 0.05)
                col = cc[(kk + k) % 3]
                r0 = sp / 2
                rbm.shard((math.cos(a) * r0, 0, math.sin(a) * hh * 0.8 + 18), (math.cos(a) * (r0 - rnd.uniform(6, 16)), 0, math.sin(a) * hh * 0.8 + 18 - rnd.uniform(8, 18)), rnd.uniform(2, 3.6), col, 5, L.mat_emit("Stalactite", col, 5))
            o = rbm.obj("CoteGrotte", c=c); o.location = (0, y0 + 30 + k * 50, 0)
    elif i == 9:
        tpl("nuage", P.cloud, r=14)
        tpl("colonne_or", P.column, h=26, col=H("fff4e0"), gold=H("ffcf4a"))
        tpl("colonne_or_b", P.column, h=20, col=H("fff4e0"), broken=True)
        tpl("ile", P.float_island, r=20, top=H("bcd9a4"), rock_=H("ece4ff"), crown=H("ffd84a"))  # CQ V10 : vert doux
        ring_props(rnd, i, ["nuage", "nuage", "colonne_or", "colonne_or_b"], n(50), c, avoid=nav)
        for k in range(n(10)):
            x = rnd.choice((-1, 1)) * rnd.uniform(110, 260)
            y = rnd.uniform(y0, y1)
            L.inst(TPL["ile"], (x, y, rnd.uniform(40, 120)), rnd.uniform(0, 6), rnd.uniform(0.6, 1.4), c)
        tp = L.Mesh()
        for k in range(10):
            a = k / 10 * math.tau
            tp.cyl((math.cos(a) * 16, math.sin(a) * 16, 0), (math.cos(a) * 16, math.sin(a) * 16, 28), 1.4, 1.3, H("fff4e0"), 10)
        tp.cyl((0, 0, 28), (0, 0, 31), 19, 19, H("ffcf4a"), 20)
        tp.ico((0, 0, 31), 14, H("fff4e0"), 2, (1, 1, 0.55))
        tp.cyl((0, 0, 0), (0, 0, 2), 20, 21, H("f0e6ff"), 20)
        tp.ico((0, 0, 10), 3, H("ffe7a0"), 2, mat=L.mat_emit("Soleil", H("ffe7a0"), 12))
        o = tp.obj("Temple", c=c); o.location = (86, yc + 20, ground_z(86, yc + 20))
        L.point((86, yc + 20, 12), 12000, H("ffe7a0"), 6, c)
        for k in range(n(36)):
            L.inst(TPL["nuage"], (rnd.choice((-1, 1)) * rnd.uniform(100, 280), rnd.uniform(y0, y1), rnd.uniform(-10, 30)), rnd.uniform(0, 6), rnd.uniform(2.0, 3.5), c)
    elif i == 10:
        tpl("monolithe", P.monolith, h=28)
        tpl("arbre_corrompu", P.tree_dead, h=20, col=H("1a0f1d"), glow=H("ff3ad0"))
        tpl("ronces", P.crystal_cluster, h=12, col=H("4a1550"), base=H("1d1220"), glow=0, n=9)
        tpl("roc_corrompu", P.rock, r=5, col=H("2a1a2e"), moss=H("6a1f70"))
        ring_props(rnd, i, ["monolithe", "arbre_corrompu", "ronces", "roc_corrompu", "arbre_corrompu"], n(55), c, avoid=nav)
        cliff_props(rnd, i, ["arbre_corrompu", "monolithe", "ronces"], n(55), c, 1.2, 2.0)
        for k in range(n(7)):
            x, y = free_spot(rnd, y0, y1, 45, 96, nav)
            pool = L.Mesh(); pool.disc((0, 0, 0.5), rnd.uniform(8, 14), H("c43cff"), 18, L.mat_water("Poison", H("9a2fd0"), emit=1.4)); o = pool.obj("Poison", c=c); o.location = (x, y, ground_z(x, y))
    elif i == 11:
        tpl("fragment", P.fragment, r=7)
        tpl("fragment_g", P.fragment, r=16)
        tpl("roc_neant", P.rock, r=5, col=H("1a1426"))
        ring_props(rnd, i, ["roc_neant", "fragment"], n(35), c, avoid=nav)
        for k in range(n(60)):
            x = rnd.choice((-1, 1)) * rnd.uniform(40, 280)
            y = rnd.uniform(y0, y1)
            L.inst(TPL["fragment_g" if k % 3 == 0 else "fragment"], (x, y, rnd.uniform(25, 150)), rnd.uniform(0, 6), rnd.uniform(0.6, 1.6), c, (rnd.uniform(-0.4, 0.4), rnd.uniform(-0.4, 0.4)))
        rift = L.Mesh()
        for k in range(3):
            rift.torus((0, 0, 0), 18 - k * 4, 1.2 - k * 0.3, H("9a5cff"), 40, 6, L.mat_emit("Faille", H("b07aff") if k else H("6a2cff"), 10 - k * 2), rot=__import__("mathutils").Matrix.Rotation(math.pi / 2, 3, "X"))
        rift.disc((0, 0, 0), 15, (0.01, 0, 0.02), 30, L.mat_emit("Vide", H("2a0a5a"), 2.0))
        o = rift.obj("Faille", c=c); o.location = (-80, yc + 40, 45); o.rotation_euler = (math.pi / 2, 0, 0.5)
        o2 = L.inst(o, (90, yc - 70, 60), 2.0, 0.8, c)
        o2.rotation_euler = (math.pi / 2, 0, 2.3)
        # fissures lumineuses au sol
        cr = L.Mesh()
        for k in range(n(30)):
            x, y = rnd.uniform(-95, 95), rnd.uniform(y0, y1)
            if abs(x) < 36:
                continue
            a = rnd.uniform(0, math.tau)
            cr.box((x, y, ground_z(x, y) + 0.15), (rnd.uniform(8, 20), 0.8, 0.3), H("9a5cff"), a, L.mat_emit("Fissure", H("9a5cff"), 8))
        cr.obj("Fissures", c=c)
    elif i == 12:
        tpl("etoile_cristal", P.crystal_cluster, h=20, col=H("fff0a0"), base=H("2b2366"), glow=8, n=8)
        tpl("cristal_cosmos", P.crystal_cluster, h=16, col=H("8ff2ff"), base=H("2b2366"), glow=6, n=7)
        tpl("roc_cosmos", P.rock, r=6, col=H("2b2366"), moss=H("6a5fc4"))
        ring_props(rnd, i, ["etoile_cristal", "cristal_cosmos", "roc_cosmos"], n(50), c, avoid=nav)
        cliff_props(rnd, i, ["cristal_cosmos", "etoile_cristal"], n(45), c, 1.4, 2.6)
        pl = L.Mesh()
        for k, (pos, r, col) in enumerate((((-150, yc + 60, 150), 34, H("ff8a5a")), ((170, yc - 40, 190), 22, H("7a9aff")), ((40, y1 + 140, 240), 55, H("c07aff")))):
            pl.ico(pos, r, col, 3, mat=L.mat_vc("Planete", 0.6, 0.5))
            pl.torus(pos, r * 1.7, r * 0.12, L.shade(col, 1.3), 48, 4, L.mat_emit("Anneau", L.shade(col, 1.2), 4, 0.8), rot=__import__("mathutils").Matrix.Rotation(0.4 + k * 0.3, 3, "X"))
        pl.obj("Planetes", c=c)
        # porte primordiale (mur de fin)
        fin = L.Mesh()
        P.arch(fin, rnd, span=150, h=130, col=H("3b2f8c"), thick=16, keystone=H("fff0a0"), n=24, glow=True)
        for k in range(3):
            fin.torus((0, 0, 70), 52 - k * 10, 2.0, H("8ff2ff"), 60, 6, L.mat_emit("Porte", H("8ff2ff") if k % 2 else H("fff0a0"), 9), rot=__import__("mathutils").Matrix.Rotation(math.pi / 2, 3, "X"))
        fin.disc((0, 0, 0), 42, H("6a5fc4"), 40, L.mat_emit("Voile", H("9a7aff"), 3, 0.6))
        o = fin.obj("PortePrimordiale", c=c); o.location = (0, y1 - 25, ground_z(0, y1 - 25))
        L.point((0, y1 - 40, 70), 60000, H("b8a0ff"), 20, c)
    if 4 <= i <= 9:  # CQ V8 : corrections 4-6, construction 7-9 (cq8.py)
        import cq8
        cq8.DRESS[i](i, c, random.Random(i * 811), n)
    if i <= 9:  # CQ V10 : sols de chemin propres au biome, palais céleste agrandi (cq10.py)
        import cq10
        cq10.dress(i, c)
    # ambiance de chaque biome : lumière d'appoint colorée
    nests(i, c)

KIND = {1: "prairie", 2: "foret", 3: "desert", 4: "marais", 5: "glace", 6: "volcan", 7: "foudre", 8: "cristal", 9: "celeste", 10: "corrompu", 11: "neant", 12: "cosmos"}

def build_biome(i, c=None, detail=1.0, scatter=True, step=4.0):
    y0, y1 = biome_y(i)
    c = c or L.coll(f"Biome{i}")
    ter = build_terrain(y0, y1, 420, step, f"Terrain{i}", c)
    if scatter:
        scatter_small(ter, i, KIND[i], c)
    dress(i, c, detail)
    v2_extras(i, c, detail)
    if i <= 9:  # CQ V10 lot 2 : retouches APRÈS la structure emblématique (le palais n'existait pas encore dans dress)
        import cq10
        cq10.post(i, c)
    import emble9 as E
    E.threshold(i, y0, c, random.Random(i * 5), f"{i}. {BIOMES[i]['nom'].upper()}", text3d, GATE[i]["key"])
    if i - 1 in PROPKEYS:
        bleed(i - 1, i, c)
    return c

MOTES = {1: [H("ffd6ee"), H("ffffff"), H("ff9ccf")], 2: [H("c8ff9a"), H("fff38a")], 3: [H("ffe2a0"), H("ffcf5a")], 4: [H("b6ff5a"), H("2fe0c8")],
         5: [H("ffffff"), H("dff4ff")], 6: [H("ff8a2a"), H("ffc040")], 7: [H("9fe8ff"), H("fff06a")], 8: [H("ff7ae6"), H("7fe7ff")],
         9: [H("fff0a0"), H("ffffff")], 10: [H("ff3ad0"), H("c43cff")], 11: [H("9a5cff"), H("ff5ae0")], 12: [H("ff5a8a"), H("6ad0ff"), H("fff06a"), H("6aff9a")]}

def v2_extras(i, c, detail=1.0):
    """V2 : structure emblématique, cascades dans leurs gorges, falaises en strates, particules d'ambiance."""
    import emble9 as E
    y0, y1 = biome_y(i)
    pr = BIOMES[i]
    rnd = random.Random(i * 97)
    cx, cy = emblem_spot(i)
    if i == 12:
        E.EMBLEMS[12]((0, cy, ground_z(0, cy)), 0.0, c, rnd)
    else:
        E.EMBLEMS[i]((cx, cy, ground_z(cx, cy)), -math.pi / 2, c, rnd)
        boost = {2: 5.0, 4: 4.0, 6: 7.0, 8: 2.0, 10: 2.5, 11: 3.0}.get(i, 1.2)
        for (dx, dy, dz) in ((-30, -30, 40), (-30, 30, 40), (10, 0, 70)):
            L.point((cx + dx, cy + dy, ground_z(cx, cy) + dz), 9000 * boost, L.lerp3(MOTES[i][0], (1, 1, 1), 0.5), 25, c)
    for s, fy, w, tiers, kind in falls_of(i):
        base = ground_z(s * 108, fy)
        h = ground_z(s * 134, fy) - base
        m = L.Mesh()
        kw = dict(h=max(20, h), w=w, tiers=tiers)
        if kind == "gel":
            kw["frozen"] = True
        elif kind == "lave":
            kw.update(col=(1, 0.4, 0.1), mat=L.mat_lava(), lava=True)
        elif kind == "cristal":
            kw.update(col=H("7fe7ff"), mat=A.mat_cascade("CascadeCristal", H("7fe7ff"), H("ffd6ff")))
        elif kind == "poison":
            kw.update(col=H("c43cff"), mat=L.mat_water("PoisonChute", H("9a2fd0"), emit=1.4))
        elif kind == "prisme":
            kw.update(col=H("b07aff"), mat=A.mat_cascade("CascadePrisme", H("9a7aff"), H("ffd6ff")))
        A.waterfall2(m, rnd, lip=L.shade(pr["cliff"], 0.9), **kw)
        o = m.obj(f"Cascade{i}", c=c)
        o.location = (s * 131, fy, base)
        o.rotation_euler = (0, 0, -s * math.pi / 2)
    # falaises en strates (rompent les pentes lisses, lecture « roche » de près comme de loin)
    for k in range(3):
        tpl(f"strate{i}_{k}", A.cliff_slab, w=26 + k * 4, h=pr["ch"] * (0.45 + 0.1 * k), d=10, col=L.shade(pr["cliff"], 0.95 + 0.06 * k), top=pr["top"])
    side_lair = 1 if i % 2 else -1
    for s in (-1, 1):
        y = y0 + 14
        while y < y1 - 14:
            ok = not (s > 0 and in_emblem(i, 120, y, 18))
            ok = ok and not (s == side_lair and abs(y - (y1 - 55)) < 38)
            ok = ok and all(not (ss == s and abs(y - fy) < w / 2 + 16) for ss, fy, w, t_, k_ in falls_of(i))
            if ok:
                x = s * rnd.uniform(106, 114)
                place(f"strate{i}_{rnd.randint(0, 2)}", x, y, -s * math.pi / 2 + rnd.uniform(-0.15, 0.15), rnd.uniform(0.85, 1.2), -2.5, c=c)
            y += rnd.uniform(22, 30)
    if i != 12:  # paroi de la clairière : strates en arc derrière la structure
        for k in range(9):
            a = -1.25 + k * 2.5 / 8
            x, y = cx + math.cos(a) * (EMB_R + 12), cy + math.sin(a) * (EMB_R + 12)
            place(f"strate{i}_{k % 3}", x, y, a + math.pi / 2, rnd.uniform(1.0, 1.3), -3, c=c)
    motes(i, c, detail)

def motes(i, c, detail=1.0):
    """Particules d'ambiance (pétales, spores, braises, flocons...) qui débordent de 45 studs sur les voisins."""
    y0, y1 = biome_y(i)
    rnd = random.Random(i * 13)
    cols = MOTES[i]
    m = L.Mesh()
    mats = [L.mat_emit(f"Particule{i}_{k}", col, 5 if i not in (5, 9) else 2.5) for k, col in enumerate(cols)]
    for k in range(int(420 * detail)):
        y = rnd.uniform(y0 - 45, y1 + 45)
        w = sstep(y0 - 45, y0 + 45, y) * (1 - sstep(y1 - 45, y1 + 45, y))
        if rnd.random() > w:
            continue
        x = rnd.uniform(-140, 140)
        z = ground_z(x, y) + rnd.uniform(1, 40 if i in (5, 9, 11, 12) else 24)
        j = rnd.randrange(len(cols))
        if i in (1, 5):
            m.box((x, y, z), (0.7, 0.5, 0.12), cols[j], rnd.uniform(0, 6), mats[j], (rnd.uniform(0, 1), rnd.uniform(0, 1)))
        else:
            m.ico((x, y, z), rnd.uniform(0.18, 0.42), cols[j], 0, mat=mats[j])
    m.obj(f"Particules{i}", c=c)

def bleed(a, b, c):
    """Fondu de transition : quelques modèles de chaque biome débordent chez le voisin, de moins en moins loin."""
    rnd = random.Random(a * 101)
    ya = biome_y(b)[0]
    for (src, sign) in ((a, 1), (b, -1)):
        keys = [k for k in PROPKEYS.get(src, []) if k in TPL and not k.startswith("nuage")]
        if not keys:
            continue
        for k in range(18):
            d = (rnd.random() ** 1.8) * 50
            y = ya + sign * d
            x = rnd.choice((-1, 1)) * rnd.uniform(44, 100)
            if any((V((x, y)) - V(n)).length < 16 for n in nests_of(biome_at(y) or 1)):
                continue
            place(rnd.choice(keys), x, y, s=rnd.uniform(0.6, 1.0) * (1 - d / 140), rnd=rnd, c=c)

# ambiance (ciel / lumière / brume) par biome pour les vues individuelles
def ambiance(sc, i):
    """Ciel stylisé (dégradé), soleil, brume colorée. Les biomes sombres restent lisibles (ambiance colorée forte)."""
    S = {
        0: ("2f7bff", "bfe8ff", 1.1, 4.6, (1.0, 0.93, 0.82), 42, (0.62, 0.8, 1.0), 0.0, None),
        1: ("2f7bff", "c6ecff", 1.1, 4.6, (1.0, 0.93, 0.82), 40, (0.62, 0.8, 1.0), 0.0, None),
        2: ("2a6fd8", "b8f0d0", 1.0, 4.0, (1.0, 0.92, 0.75), 46, (0.55, 0.78, 0.7), 0.0, None),
        3: ("2c86ff", "ffe2b0", 1.1, 5.0, (1.0, 0.88, 0.7), 50, (1.0, 0.86, 0.66), 0.0, None),
        4: ("2a6a5a", "b8f0b0", 1.3, 3.4, (0.9, 1.0, 0.75), 30, (0.55, 0.75, 0.55), 0.0, None),
        5: ("3a6ad8", "ffd9e8", 1.1, 3.8, (1.0, 0.86, 0.78), 16, (0.78, 0.86, 1.0), 0.15, None),
        6: ("3a0d08", "ff7a2a", 1.5, 3.4, (1.0, 0.6, 0.35), 28, (0.7, 0.28, 0.1), 0.0, None),
        7: ("0e1440", "5a6ad8", 1.6, 2.6, (0.75, 0.85, 1.0), 40, (0.25, 0.3, 0.6), 0.5, None),
        8: ("1a0d38", "8a4ad0", 1.7, 1.8, (0.95, 0.8, 1.0), 60, (0.35, 0.2, 0.55), 0.4, "6a2ab0"),
        9: ("ffb3d9", "fff0c8", 1.1, 4.4, (1.0, 0.85, 0.65), 14, (1.0, 0.9, 0.86), 0.0, None),
        10: ("3a0c3a", "e0509a", 1.7, 2.8, (1.0, 0.55, 0.8), 30, (0.55, 0.18, 0.42), 0.3, "5a0a4a"),
        11: ("030110", "3a1a7a", 1.7, 1.5, (0.8, 0.65, 1.0), 50, (0.12, 0.06, 0.28), 1.2, "5a1ac0"),
        12: ("06031f", "4a2ab0", 1.7, 1.9, (0.88, 0.82, 1.0), 50, (0.2, 0.12, 0.45), 1.6, "a02ac0"),
    }[i]
    top, hor, st, sun, sunc, elev, mist_col, stars, neb = S
    L.gradient_sky(sc, L.hexc(top), L.hexc(hor), st, stars=stars, nebula=L.hexc(neb) if neb else None)
    L.add_sun(sun, sunc, elev, -35)
    return dict(mist_col=mist_col, mist=0.3 if i not in (4,) else 0.4, mist_start=200, mist_depth=1400)
