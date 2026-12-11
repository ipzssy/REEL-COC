# Maquettes phase 9 : village central, 4 bases (décor selon le Rebirth), piste d'entraînement, zones d'événements,
# avatars et décor de Noël. Positions reprises de src/ReplicatedStorage/Shared/Config/Layout.luau.
import bpy, math, random, os, sys
from mathutils import Vector as V, Matrix
import lib9 as L
import props9 as P
import biomes9 as B

H = L.hexc
NOEL = False
KIT_DIR = L.BL + "base/fbx/"

# ---------------- kit de base (FBX du jeu, textures rebranchées) ----------------
KIT = {}
L.RESET_HOOKS.append(KIT.clear)

def kit(name):
    if name in KIT:
        return KIT[name]
    before = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=KIT_DIR + name + ".fbx")
    new = [o for o in bpy.data.objects if o not in before and o.type == "MESH"]
    o = new[0]
    m = bpy.data.materials.new("Kit_" + name)
    m.use_nodes = True
    nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    for suf, inp in (("_Color", "Base Color"), ("_Roughness", "Roughness"), ("_Normal", None)):
        f = KIT_DIR + name + suf + ".png"
        if not os.path.exists(f):
            continue
        t = nt.nodes.new("ShaderNodeTexImage")
        t.image = bpy.data.images.load(f, check_existing=True)
        if suf != "_Color":
            t.image.colorspace_settings.name = "Non-Color"
        if inp:
            nt.links.new(t.outputs["Color"], b.inputs[inp])
        else:
            nm = nt.nodes.new("ShaderNodeNormalMap")
            nt.links.new(t.outputs["Color"], nm.inputs["Color"])
            nt.links.new(nm.outputs["Normal"], b.inputs["Normal"])
    o.data.materials.clear()
    o.data.materials.append(m)
    for cc in list(o.users_collection):
        cc.objects.unlink(o)
    L.link(o, L.coll("Kit", hide=True))
    o.location = (0, 0, 0)
    KIT[name] = o
    return o

def put(name, loc, rot=0.0, s=1.0, parent=None, c=None):
    """Instance d'un élément du kit (posé sur son point le plus bas)."""
    src = kit(name)
    zmin = min((src.matrix_world @ V(cc)).z for cc in src.bound_box)
    o = L.inst(src, (loc[0], loc[1], loc[2] - zmin * s), rot, s, c)
    if parent:
        o.parent = parent
    return o

# ---------------- créatures ----------------
def fit(arm, length):
    bpy.context.view_layer.update()
    def pts():
        out = []
        for ch in arm.children_recursive:
            if ch.type == "MESH":
                out += [ch.matrix_world @ V(cc) for cc in ch.bound_box]
        return out
    p = pts()
    if not p:
        return arm
    cur = max(max(q.x for q in p) - min(q.x for q in p), max(q.y for q in p) - min(q.y for q in p))
    target_z = arm.matrix_world.translation.z
    arm.scale = arm.scale * (length / max(cur, 0.01))
    bpy.context.view_layer.update()
    zmin = min(q.z for q in pts())
    arm.location.z += target_z - zmin
    return arm

def creature(name, loc, rot, length, c=None, parent=None, lift=0.0):
    a = L.import_creature(name, loc, rot, 1.0, c)
    if not a:
        return None
    if parent:
        a.parent = parent
    fit(a, length)
    a.location.z += lift
    return a

# ---------------- avatar Roblox stylisé (joueur, cavalier) ----------------
def avatar(m, at=(0, 0, 0), pose="debout", shirt=H("3a7bff"), pants=H("23263a"), skin=H("ffcc66"), hair=H("3a2416"), s=1.0):
    """Avatar en blocs (≈ 5,5 studs). Face vers -Y local. pose : debout, course, assis."""
    x, y, z = at
    k = s
    def b(c, sz, col, tilt=(0, 0)):
        m.box((x + c[0] * k, y + c[1] * k, z + c[2] * k), tuple(v * k for v in sz), col, tilt=tilt)
    if pose == "assis":
        b((-0.5, -0.9, 0.5), (0.95, 2.0, 0.95), pants)
        b((0.5, -0.9, 0.5), (0.95, 2.0, 0.95), pants)
        base = 1.0
    elif pose == "course":
        b((-0.5, -0.45, 1.0), (0.95, 0.95, 2.0), pants, (0.55, 0))
        b((0.5, 0.45, 1.0), (0.95, 0.95, 2.0), pants, (-0.55, 0))
        base = 2.0
    else:
        b((-0.5, 0, 1.0), (0.95, 0.95, 2.0), pants)
        b((0.5, 0, 1.0), (0.95, 0.95, 2.0), pants)
        base = 2.0
    b((0, 0, base + 1.0), (2.0, 1.0, 2.0), shirt)
    arm_t = (-0.7, 0) if pose == "course" else (0, 0)
    b((-1.5, 0, base + 1.0), (0.95, 0.95, 2.0), skin, arm_t)
    b((1.5, 0, base + 1.0), (0.95, 0.95, 2.0), skin, (-arm_t[0], 0))
    b((0, 0, base + 2.75), (1.25, 1.2, 1.2), skin)
    b((0, 0.08, base + 3.42), (1.32, 1.3, 0.35), hair)
    b((-0.25, -0.61, base + 2.85), (0.16, 0.05, 0.22), (0.05, 0.04, 0.05))
    b((0.25, -0.61, base + 2.85), (0.16, 0.05, 0.22), (0.05, 0.04, 0.05))

def avatar_obj(name, loc, rot, pose="debout", c=None, **kw):
    m = L.Mesh()
    avatar(m, pose=pose, **kw)
    o = m.obj(name, c=c)
    o.location = V(loc)
    o.rotation_euler = (0, 0, rot)
    return o

# ---------------- repère d'une base ----------------
BASES = [(-170, 60), (170, 60), (-170, 180), (170, 180)]  # Roblox (x, z)
ACCENT = [H("a45cf2"), H("3fd2ff"), H("ffb627"), H("5bd15b")]

def base_frame(k):
    x, z = BASES[k - 1]
    Lk = V((-x, 0, z * 0.2 - z)).normalized()
    R = V((-Lk.z, 0, Lk.x))
    yaw = math.atan2(-R.z, R.x)
    e = bpy.data.objects.new(f"Base{k}", None)
    e.location = L.rb(x, 0, z)
    e.rotation_euler = (0, 0, yaw)
    L.link(e, L.coll(f"Base{k}"))
    return e

def lb(lx, ly, lz):
    """Position locale Roblox d'une base -> repère Blender local (avant = vers la place = +Y local)."""
    return V((lx, -lz, ly))

def slot_local(i):
    row, col = (i - 1) // 7, (i - 1) % 7
    return ((col - 3) * 12.5, 2 + row * 3, 30 + row * 12 - abs(col - 3) * 2)

VX = None
def vortex(r, at):
    global VX
    if VX is None:
        argv = sys.argv
        sys.argv = ["vortex", os.path.join(os.environ.get("TEMP", "."), "vortex_tmp")]
        sys.path.insert(0, L.BL + "scripts")
        import vortex_preview as vp
        sys.argv = argv
        VX = vp
    before = set(bpy.data.objects)
    VX.build(r, at, funnel=False)
    c = L.coll("Vortex")
    for o in bpy.data.objects:
        if o not in before:
            for cc in list(o.users_collection):
                cc.objects.unlink(o)
            c.objects.link(o)

TIERS = ["Pierre et bois", "Bannières", "Cristaux", "Couronne céleste"]
def tier_of(r):
    return 0 if r < 3 else 1 if r < 7 else 2 if r < 11 else 3

DRAGONS_BASE = [["Brindeflamme", "Clapotin", "Sylvecroc", "Blizzardion", "Solaris", "Nebulor", "Kaleidra"],
                ["Infernus", "Fulgurion", "Bourdrake", "CheneAncien", "Zenith", "Pulsar", "Tempestas"],
                ["PhenixDraconique", "Aurelion", "Yggdrake", "Glitch", "ArcTonnerre", "Abyssea", "Cendrillon"],
                ["CryodrakeSouverain", "ArchangeEcaille", "LeviathanGele", "TrouNoir", "AlphaDraconis", "Dunerodeur", "SphinxDraconique"]]
LEZ_BASE = ["AnolisRose", "AnolisRubis", "BasilicAstral"]

def base(k, r=0, dragons=3, lizards=2, detail=1.0):
    """Base k (1..4) au stade de Rebirth r : plateau, clôture, 21 perchoirs, entonnoir, vortex (stade r), collecteur,
    incubateurs, stations Roll, panneau, stand de vente, décor selon le palier de Rebirth, dragons et lézards."""
    c = L.coll(f"Base{k}")
    e = base_frame(k)
    t = tier_of(r)
    acc = ACCENT[k - 1]
    rnd = random.Random(k * 7 + r)
    m = L.Mesh()
    # plateau : dalles d'herbe en damier + bordure selon le palier
    g1, g2 = (H("5fbf3f"), H("6fcf4a")) if not NOEL else (H("eef4ff"), H("dfe8f8"))
    for ix in range(11):
        for iz in range(11):
            col = g1 if (ix + iz) % 2 else g2
            m.box(lb(-50 + ix * 10, 0.25, -50 + iz * 10), (9.9, 9.9, 0.7), L.shade(col, rnd.uniform(0.95, 1.05)))
    rim = [H("8d8a96"), H("d9d2c4"), H("6d58a8"), H("f4f0ff")][t]
    for s in (-1, 1):
        m.box(lb(0, 0.5, s * 56), (114, 2.4, 1.2), rim)
        m.box(lb(s * 56, 0.5, 0), (2.4, 114, 1.2), rim)
    # allée de dalles : portail -> collecteur -> entonnoir ; aire de production pavée
    path = [H("c9c3b6"), H("e3dccb"), H("b9a6e6"), H("fff6dd")][t]
    for z in range(-54, -6, 6):
        m.box(lb(0, 0.7, z), (12, 5.4, 0.3), L.shade(path, rnd.uniform(0.92, 1.04)))
    m.disc(lb(0, 0.66, 21), 30, L.shade(path, 0.9), 28)
    if t >= 2:  # cercle runique lumineux sous le vortex
        m.torus(lb(0, 0.8, 22), 27, 0.45, acc, 40, 4, L.mat_emit("Rune", acc, 5))
    if t >= 3:
        m.torus(lb(0, 0.8, 22), 31, 0.6, H("ffd76a"), 48, 4, L.mat_emit("Or_lum", H("ffd76a"), 6))
    # clôture : bois (palier 0), muret de pierre + piliers (1), piliers à cristaux (2), or et marbre (3)
    def fence(a, b):
        a, b = V(a), V(b)
        n = max(1, int((b - a).length / 8))
        for q in range(n + 1):
            p = a.lerp(b, q / n)
            if t == 0:
                m.box(p + V((0, 0, 2.6)), (1.0, 1.0, 5.2), H("8a5a32"))
            else:
                m.box(p + V((0, 0, 3.4)), (2.2, 2.2, 6.8), [None, H("bdb6aa"), H("5d4b8c"), H("f6f2ea")][t])
                m.box(p + V((0, 0, 7.0)), (2.8, 2.8, 0.7), [None, H("9a948a"), H("3f3260"), H("ffd36a")][t])
                if t >= 2:
                    m.shard(p + V((0, 0, 7.3)), p + V((0, 0, 11.5)), 0.8, acc, 5, L.mat_emit("CristalBase", acc, 6))
            if q < n:
                p2 = a.lerp(b, (q + 1) / n)
                d = p2 - p
                rot = math.atan2(d.y, d.x)
                mid = (p + p2) / 2
                if t == 0:
                    for hh in (1.8, 3.8):
                        m.box(mid + V((0, 0, hh)), (d.length, 0.5, 0.6), H("b07a44"), rot)
                else:
                    m.box(mid + V((0, 0, 1.8)), (d.length, 1.4, 3.6), [None, H("cfc8bb"), H("6e5ca0"), H("fffaf0")][t], rot)
                    if t == 3:
                        m.box(mid + V((0, 0, 3.75)), (d.length, 1.6, 0.35), H("ffd36a"), rot)
    G = 22
    fence(lb(-55, 0, 55), lb(55, 0, 55))
    fence(lb(-55, 0, -55), lb(-55, 0, 55))
    fence(lb(55, 0, -55), lb(55, 0, 55))
    fence(lb(-55, 0, -55), lb(-G, 0, -55))
    fence(lb(G, 0, -55), lb(55, 0, -55))
    # collecteur (orbes) et réceptacle
    m.cyl(lb(0, 0.6, -10), lb(0, 3.2, -10), 6, 5.2, H("5b5f78"), 10)
    m.cyl(lb(0, 3.2, -10), lb(0, 3.8, -10), 5.6, 5.6, acc, 10, L.mat_emit("Collecteur", acc, 3))
    om = L.mat_emit("Orbe", H("b07aff"), 7)
    for q in range(9):
        a = q / 9 * math.tau
        m.ico(lb(math.cos(a) * 2.6, 4.9 + (q % 3) * 0.6, -10 + math.sin(a) * 2.6), 0.9, H("c99bff"), 1, mat=om)
    # portique « BASE k »
    for s in (-1, 1):
        m.box(lb(s * (G + 1), 7, -56), (2.6, 2.6, 14), [H("8a5a32"), H("bdb6aa"), H("5d4b8c"), H("f6f2ea")][t])
    m.box(lb(0, 13.8, -56), (2 * G + 6, 2.4, 3.2), [H("6d4428"), H("9a948a"), H("3f3260"), H("ffd36a")][t])
    o = m.obj(f"Plateau{k}", c=c)
    o.parent = e
    tx = B.text3d(f"BASE {k}", lb(0, 15.6, -57.8) , 3.4, (1, 0.97, 0.9), extrude=0.3, glow=2.0, c=c)
    tx.rotation_euler = (math.pi / 2, 0, math.pi)
    tx.parent = e
    # bannières (palier ≥ 1)
    if t >= 1:
        bm_ = L.Mesh()
        for s in (-1, 1):
            for zz in (-55, 0, 55) if t >= 2 else (-55,):
                xx = s * 55 if zz != -55 else s * (G + 5)
                bmm = L.Mesh()
                P.banner(bmm, rnd, 18, H("ffd36a") if t == 3 else H("c8c8d0"), acc, H("ffd36a"))
                bo = bmm.obj(f"Banniere{k}", c=c)
                bo.location = lb(xx, 0, zz)
                bo.parent = e
    if t >= 3:  # cristaux flottants autour du vortex
        fm = L.Mesh()
        for q in range(10):
            a = q / 10 * math.tau
            p = lb(math.cos(a) * 36, 26 + 6 * math.sin(a * 3), 22 + math.sin(a) * 36)
            fm.shard(p, p + V((0, 0, 7)), 1.6, H("fff2b0"), 6, L.mat_emit("CristalOr", H("ffe27a"), 8))
            fm.shard(p, p - V((0, 0, 3)), 1.6, H("fff2b0"), 6, L.mat_emit("CristalOr", H("ffe27a"), 8))
        fo = fm.obj(f"Couronne{k}", c=c)
        fo.parent = e
    # éléments du kit
    for i in range(1, 22):
        put("Perchoir", lb(*slot_local(i)) - V((0, 0, 2)), 0, 1.0, e, c)
    put("Entonnoir", lb(0, 7, 18), 0, 1.0, e, c)
    put("StandVente", lb(0, 0.6, -44), math.pi, 1.0, e, c)
    put("PanneauAmeliorations", lb(-30, 0.6, -42), math.pi, 1.0, e, c)
    for i in range(1, 5):
        put("Incubateur", lb(-42, 0.6, 12 - (i - 1) * 11), 0, 1.0, e, c)
        em = L.Mesh()
        em.ico((0, 0, 0), 1.6, EGGC[(k + i) % len(EGGC)], 2, (1, 1, 1.3), 0.0, i, mat=L.mat_vc("Oeuf", 0.35, 0.25, 0, 0.5, 0.6))
        eo = em.obj("OeufIncub", c=c)
        eo.location = lb(-42, 4.4, 12 - (i - 1) * 11)
        eo.parent = e
    for i in range(1, 4):
        put("StationRoll", lb(42, 0.6, 12 - (i - 1) * 11), 0, 1.0, e, c)
    for s in (-1, 1):
        for zz in (-50, 50):
            put("Lanterne", lb(s * 50, 0.6, zz), 0, 1.0, e, c)
    bpy.context.view_layer.update()
    W = lambda lx, ly, lz: e.matrix_world @ lb(lx, ly, lz)
    for s in (-1, 1):
        for zz in (-50, 50):
            L.point(W(s * 50, 10, zz), 900, H("ffc070"), 2, c)
    L.point(W(0, 8, -10), 1500, acc, 4, c)
    vortex(r, W(0, 0, 26))
    # dragons sur les perchoirs, lézards porteurs d'orbes
    names = DRAGONS_BASE[k - 1]
    slots = [11, 4, 18, 9, 13, 2, 20][:dragons]
    for q, sl in enumerate(slots):
        loc = W(*slot_local(sl)) + V((0, 0, 1.6))
        creature(names[q], loc, e.rotation_euler.z + math.pi / 2, 16 + 3 * (q % 3), c)
    for q in range(lizards):
        loc = W(-6 + 12 * q, 0.7, -24 - 6 * q)
        creature(LEZ_BASE[(k + q) % 3], loc, e.rotation_euler.z + (math.pi / 2 if q else -math.pi / 2), 7.5, c)
    if NOEL:
        noel_base(k, e, c, rnd)
    return e

EGGC = [H("ff9fd8"), H("7dff8a"), H("ffcf5a"), H("8fe6ff"), H("ff6a2a"), H("c99bff")]

# ---------------- Noël ----------------
def noel_base(k, e, c, rnd):
    m = L.Mesh()
    for s in (-1, 1):
        for zz in (-48, 48):
            tm = L.Mesh()
            P.xmas_tree(tm, rnd, 14)
            to = tm.obj("SapinBase", c=c)
            to.location = lb(s * 48, 0.6, zz)
            to.parent = e
    for q in range(6):
        gm = L.Mesh()
        P.gift(gm, rnd, rnd.uniform(1.6, 2.8), [H("e0303a"), H("2a9d4a"), H("3a6bff"), H("ffd04a")][q % 4])
        go = gm.obj("Cadeau", c=c)
        go.location = lb(rnd.uniform(-18, 18), 0.6, rnd.uniform(-52, -40))
        go.rotation_euler.z = rnd.uniform(0, 3)
        go.parent = e
    lm = L.Mesh()
    pts = [lb(-55, 6.5, 55), lb(55, 6.5, 55), lb(55, 6.5, -55), lb(22, 6.5, -55)]
    for a, b in zip(pts, pts[1:]):
        P.string_lights(lm, rnd, a, b, 2.2, 22)
    P.string_lights(lm, rnd, lb(-22, 13, -56), lb(22, 13, -56), 2.0, 14)
    lo = lm.obj("Guirlandes", c=c)
    lo.parent = e
    sm = L.Mesh()
    P.snowman(sm, rnd)
    so = sm.obj("Bonhomme", c=c)
    so.location = lb(-14, 0.6, -50)
    so.rotation_euler.z = math.pi
    so.parent = e

def snowfall(c, area=(-300, 300, -330, 260), n=900, zr=(4, 120), seed=5):
    rnd = random.Random(seed)
    m = L.Mesh()
    mat = L.mat_emit("Neige", (1, 1, 1), 1.2)
    for q in range(n):
        m.ico((rnd.uniform(area[0], area[1]), rnd.uniform(area[2], area[3]), rnd.uniform(*zr)), rnd.uniform(0.25, 0.55), (1, 1, 1), 0, mat=mat)
    m.obj("Flocons", c=c)

def noel_biome(i, c):
    """Biome en Noël : identité élémentaire gardée ; guirlandes et couronne sur la porte, cadeaux près des nids,
    lanternes festives aux couleurs du biome."""
    rnd = random.Random(900 + i)
    y0, y1 = B.biome_y(i)
    key = B.GATE[i]["key"]
    m = L.Mesh()
    cols = [key, H("ff3040"), H("ffe27a"), H("40ff80")]
    for yg in ((y0, y1) if i < 12 else (y0,)):
        P.string_lights(m, rnd, (-42, yg - 1.5, 30), (0, yg - 1.5, 44), 3, 14, cols=cols)
        P.string_lights(m, rnd, (0, yg - 1.5, 44), (42, yg - 1.5, 30), 3, 14, cols=cols)
        m.torus((0, yg - 3, 47), 4.2, 1.2, H("1f7a3a"), 20, 6, rot=Matrix.Rotation(math.pi / 2, 3, "X"))
        m.box((0, yg - 4.2, 43.6), (2.4, 0.8, 1.6), H("e02030"))
    # guirlandes le long du chemin, entre des poteaux en sucre d'orge
    for s in (-1, 1):
        prev = None
        for q in range(12):
            y = y0 + 12 + q * 21
            x = s * 38
            p = V((x, y, B.ground_z(x, y) + 6))
            m.cyl(p - V((0, 0, 6)), p, 0.35, 0.35, H("ffffff") if q % 2 else H("e02030"), 6)
            if prev is not None:
                P.string_lights(m, rnd, prev, p, 1.4, 8, cols=cols)
            prev = p
    m.obj(f"NoelPorte{i}", c=c)
    for (x, y) in B.nests_of(i):
        gm = L.Mesh()
        P.gift(gm, rnd, 2.4, [H("e0303a"), H("2a9d4a"), H("ffd04a")][i % 3])
        go = gm.obj("CadeauNid", c=c)
        go.location = (x + 9, y + 4, B.ground_z(x + 9, y + 4))
    for q in range(10):
        x = rnd.choice((-1, 1)) * rnd.uniform(38, 46)
        y = y0 + 20 + q * 24
        lm = L.Mesh()
        P.lantern(lm, rnd, 8, (0.1, 0.08, 0.1), L.lerp3(key, (1, 0.8, 0.5), 0.5))
        lo = lm.obj("LanterneNoel", c=c)
        lo.location = (x, y, B.ground_z(x, y))
        L.point((x, y, B.ground_z(x, y) + 9), 500, L.lerp3(key, (1, 0.7, 0.4), 0.5), 1.5, c)

# ---------------- village ----------------
def road(m, a, b, w=16, col=H("cbc3b4"), rnd=None):
    a, b = V(a), V(b)
    d = b - a
    n = max(1, int(d.length / 5))
    rot = math.atan2(d.y, d.x)
    for q in range(n):
        p = a.lerp(b, (q + 0.5) / n)
        for s in (-1, 0, 1):
            off = V((-math.sin(rot), math.cos(rot), 0)) * s * (w / 3)
            m.box(p + off + V((0, 0, 0.15)), (d.length / n * 0.96, w / 3 * 0.94, 0.3), L.shade(col, rnd.uniform(0.9, 1.06) if rnd else 1), rot)
    for s in (-1, 1):
        off = V((-math.sin(rot), math.cos(rot), 0)) * s * (w / 2 + 0.8)
        m.box((a + b) / 2 + off + V((0, 0, 0.35)), (d.length, 1.4, 0.7), L.shade(col, 0.72), rot)

BOARDS = [("MEILLEURS RÉCOLTEURS", H("ffb627"), ["Joueur A   2,84 T", "Joueur B   2,31 T", "Joueur C   1,98 T"]),
          ("TEMPS DE JEU", H("3fd2ff"), ["Joueur D   4 582 h", "Joueur E   3 977 h", "Joueur F   3 210 h"]),
          ("BIOME LE PLUS LOIN", H("a45cf2"), ["Joueur G   biome 12", "Joueur H   biome 12", "Joueur I   biome 11"])]

def leaderboards(c, rnd):
    for q, (title, col, rows) in enumerate(BOARDS):
        x = (q - 1) * 46
        y = 78 if q != 1 else 86
        m = L.Mesh()
        m.box((0, 0, 14), (38, 2.2, 22), H("2a1f4a"))
        m.box((0, 0.4, 14), (40, 1.6, 24), col, mat=L.mat_emit("CadreBoard", col, 2.5))
        for s in (-1, 1):
            m.cyl((s * 17, 0, 0), (s * 17, 0, 4), 2.2, 1.8, H("6b5a8a"), 8)
        m.box((0, -1.4, 23), (30, 0.6, 3.6), col)
        o = m.obj("Classement", c=c)
        o.location = (x, y, 0)
        B.text3d(title, (x, y - 1.9, 22.1), 2.0, (0.1, 0.06, 0.18), extrude=0.15, c=c)
        for rr, row in enumerate(rows):
            B.text3d(f"{rr + 1}. {row}", (x, y - 1.5, 17.5 - rr * 4.4), 2.1, (1, 0.96, 0.88), extrude=0.12, glow=1.2, c=c)
        L.point((x, y - 12, 18), 1600, col, 6, c)

def statue(c):
    m = L.Mesh()
    m.cyl((0, 0, 0), (0, 0, 1.2), 24, 24, H("cfc6b8"), 24)
    m.cyl((0, 0, 1.2), (0, 0, 2.4), 22.6, 22.6, H("bfb5a6"), 24)
    m.disc((0, 0, 2.0), 21.5, H("3aa8e8"), 24, mat=L.mat_water("Fontaine", (0.1, 0.5, 0.85), 0.2))
    m.cyl((0, 0, 1.2), (0, 0, 9), 7, 5.5, H("e9e2d2"), 10)
    m.cyl((0, 0, 9), (0, 0, 10.5), 7.5, 7.5, H("ffd36a"), 10, L.mat_vc("OrStatue", 0.25, 0, 1.0, 0.5))
    m.obj("Fontaine", c=c)
    a = creature("Aurelion", (0, 0, 10.5), -math.pi / 2, 22, c)
    if a:
        gold = L.mat_vc("OrStatue", 0.25, 0, 1.0, 0.5)
        mg = bpy.data.materials.new("OrDragon")
        mg.use_nodes = True
        bb = next(n for n in mg.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        bb.inputs["Base Color"].default_value = (1.0, 0.66, 0.18, 1)
        bb.inputs["Metallic"].default_value = 1.0
        bb.inputs["Roughness"].default_value = 0.28
        for ch in a.children_recursive:
            if ch.type == "MESH" and not ch.name.endswith("_Neon"):
                ch.data.materials.clear()
                ch.data.materials.append(mg)
    for q in range(4):
        L.point((math.cos(q * 1.57) * 16, math.sin(q * 1.57) * 16, 4), 700, H("bfe8ff"), 2, c)

def training(c, rnd, with_dragon=True):
    """Piste d'entraînement de vitesse : anneau ovale, arches à anneaux lumineux, chronomètre, dragon et cavalier."""
    cx, cy, rx, ry = 0, -215, 78, 36
    m = L.Mesh()
    N = 64
    for q in range(N):
        a0, a1 = q / N * math.tau, (q + 1) / N * math.tau
        p0 = V((cx + math.cos(a0) * rx, cy + math.sin(a0) * ry, 0.3))
        p1 = V((cx + math.cos(a1) * rx, cy + math.sin(a1) * ry, 0.3))
        d = p1 - p0
        col = H("e8563a") if q % 2 else H("f4efe6")
        m.box((p0 + p1) / 2, (d.length * 1.02, 12, 0.5), col if not NOEL else (H("e02030") if q % 2 else H("ffffff")), math.atan2(d.y, d.x))
    m.disc((cx, cy, 0.25), 1, H("63c24a"), 4)
    for q in range(6):
        a = q / 6 * math.tau + 0.3
        p = V((cx + math.cos(a) * rx, cy + math.sin(a) * ry, 0))
        ring_c = [H("3de0ff"), H("ff7ae6"), H("ffd84a")][q % 3]
        rot = Matrix.Rotation(math.atan2(math.cos(a) * ry, -math.sin(a) * rx), 3, "Z") @ Matrix.Rotation(math.pi / 2, 3, "Y")
        m.torus(p + V((0, 0, 16)), 9, 0.8, ring_c, 32, 5, L.mat_emit("Anneau", ring_c, 8), rot=Matrix.Rotation(math.atan2(math.cos(a) * ry, -math.sin(a) * rx) + math.pi / 2, 3, "Z") @ Matrix.Rotation(math.pi / 2, 3, "X"))
        for s in (-1, 1):
            off = V((math.cos(a), math.sin(a), 0)) * s * 9.5
            m.cyl(p + off, p + off + V((0, 0, 16)), 0.8, 0.6, H("d9d2c4"), 6)
    # chronomètre et tribune
    m.box((cx, cy - ry - 22, 8), (30, 2, 12), H("2a1f4a"))
    m.box((cx, cy - ry - 21.4, 8), (31.5, 1.4, 13.5), H("3de0ff"), mat=L.mat_emit("Chrono", H("3de0ff"), 2.5))
    for s in (-1, 1):
        m.cyl((cx + s * 13, cy - ry - 22, 0), (cx + s * 13, cy - ry - 22, 2), 1.5, 1.5, H("6b5a8a"), 8)
    for row in range(3):
        m.box((cx, cy + ry + 16 + row * 4, 1 + row * 1.6), (70, 3.6, 2 + row * 3.2), H("b9a6e6") if row % 2 else H("d9d2c4"))
    m.obj("Piste", c=c)
    B.text3d("ENTRAÎNEMENT DE VITESSE", (cx, cy - ry - 20.6, 11), 2.2, (1, 1, 1), extrude=0.15, glow=1.5, c=c).rotation_euler = (math.pi / 2, 0, math.pi)
    B.text3d("00:41.27", (cx, cy - ry - 20.6, 5.6), 3.6, (0.6, 1, 1), extrude=0.15, glow=4, c=c).rotation_euler = (math.pi / 2, 0, math.pi)
    if with_dragon:
        a = 0.3 + 0.5 / 6 * math.tau * 0
        p = V((cx + math.cos(0.3) * rx, cy + math.sin(0.3) * ry, 13))
        d = creature("PhenixDraconique", p, math.atan2(math.cos(0.3) * ry, -math.sin(0.3) * rx) - math.pi / 2, 26, c, lift=0)
        if d:
            d.location.z = 11
            bpy.context.view_layer.update()
            pts = [ch.matrix_world @ V(cc) for ch in d.children_recursive if ch.type == "MESH" for cc in ch.bound_box]
            top = max(q.z for q in pts)
            ctr = sum(pts, V()) / len(pts)
            av = avatar_obj("Cavalier", (ctr.x, ctr.y, top - 3.2), d.rotation_euler.z + math.pi / 2, "assis", c, shirt=H("ff5a3a"))
            sm = L.Mesh()
            sm.box((0, 0, 0), (3.4, 4.2, 0.8), H("7a3a1a"))
            sm.box((0, 1.8, 0.9), (3.0, 0.6, 1.6), H("ffd36a"))
            so = sm.obj("Selle", c=c)
            so.location = (ctr.x, ctr.y, top - 3.4)
            so.rotation_euler.z = av.rotation_euler.z
            # traînée de vitesse
            tm = L.Mesh()
            for q in range(5):
                aa = 0.3 - 0.06 * (q + 1)
                pp = V((cx + math.cos(aa) * rx, cy + math.sin(aa) * ry, 15 + q * 0.2))
                tm.ico(pp, 1.4 - q * 0.2, H("ffb040"), 1, mat=L.mat_emit("Trainee", H("ffb040"), 6 - q))
            tm.obj("Trainee", c=c)

def event_zones(c, rnd, falling=True):
    """Zones réservées aux événements : place des événements (scène, compte à rebours) et site d'atterrissage de la
    Chute Céleste (cratère, balise)."""
    # place des événements (ouest)
    ex, ey = -175, 120
    m = L.Mesh()
    m.cyl((ex, ey, 0), (ex, ey, 0.8), 46, 46, H("d9d2c4"), 32)
    for q in range(8):
        a = q / 8 * math.tau
        m.box((ex + math.cos(a) * 28, ey + math.sin(a) * 28, 0.9), (10, 10, 0.2), H("b9a6e6") if q % 2 else H("ffd36a"), a)
    m.box((ex, ey + 30, 3), (40, 14, 6), H("6d58a8"))
    m.box((ex, ey + 37, 14), (40, 1.5, 20), H("2a1f4a"))
    m.box((ex, ey + 36.4, 14), (42, 1, 22), H("ff7ae6"), mat=L.mat_emit("Scene", H("ff7ae6"), 2.5))
    for s in (-1, 1):
        bm = L.Mesh()
        P.banner(bm, rnd, 22, H("ffd36a"), H("a45cf2"), H("ffd36a"))
        bo = bm.obj("BanniereEv", c=c)
        bo.location = (ex + s * 24, ey + 30, 6)
    m.obj("PlaceEvenements", c=c)
    B.text3d("PLACE DES ÉVÉNEMENTS", (ex, ey + 35.6, 21), 2.4, (1, 1, 1), extrude=0.15, glow=1.6, c=c).rotation_euler = (math.pi / 2, 0, 0)
    B.text3d("PROCHAIN : 12:41", (ex, ey + 35.6, 12), 3.4, H("ffe27a"), extrude=0.15, glow=3, c=c).rotation_euler = (math.pi / 2, 0, 0)
    L.point((ex, ey + 20, 16), 5000, H("ff7ae6"), 8, c)
    # site d'atterrissage de la Chute Céleste (est)
    sx, sy = 175, 120
    m2 = L.Mesh()
    for q in range(16):
        a = q / 16 * math.tau
        m2.ico((sx + math.cos(a) * 22, sy + math.sin(a) * 22, 0), rnd.uniform(4, 6), H("a59a8c"), 1, (1, 1, 0.5), 0.2, q)
    m2.disc((sx, sy, 0.4), 20, H("4a3d6a"), 24)
    m2.torus((sx, sy, 0.8), 16, 0.5, H("ffe27a"), 40, 4, L.mat_emit("Balise", H("ffe27a"), 7))
    m2.torus((sx, sy, 0.8), 10, 0.4, H("7fe7ff"), 32, 4, L.mat_emit("Balise2", H("7fe7ff"), 7))
    for q in range(4):
        a = q / 4 * math.tau + 0.4
        m2.shard((sx + math.cos(a) * 30, sy + math.sin(a) * 30, 0), (sx + math.cos(a) * 30, sy + math.sin(a) * 30, 14), 1.6, H("fff2b0"), 6, L.mat_emit("CristalOr", H("ffe27a"), 8))
    m2.obj("SiteChuteCeleste", c=c)
    B.text3d("CHUTE CÉLESTE", (sx, sy - 34, 3), 3.0, H("ffe27a"), extrude=0.2, glow=3, c=c).rotation_euler = (math.pi / 2, 0, 0)
    if falling:
        star(c, (sx, sy, 4))

def star(c, land, trail_from=None):
    """Œuf céleste en train de tomber : étoile, traînée lumineuse, onde au sol."""
    land = V(land)
    top = land + V((-160, 120, 220)) if trail_from is None else V(trail_from)
    m = L.Mesh()
    n = 26
    for q in range(n):
        t = q / (n - 1)
        p = top.lerp(land + V((0, 0, 40)), t)
        m.ico(p, 0.6 + 3.4 * t, H("fff2b0"), 1, mat=L.mat_emit("Traine", L.lerp3(H("7fe7ff"), H("ffe27a"), t), 3 + 10 * t))
    egg = land + V((0, 0, 40))
    m.ico(egg, 4.4, H("fff6d0"), 2, (1, 1, 1.3), 0, 1, mat=L.mat_emit("OeufCeleste", H("fff2b0"), 14))
    for q in range(10):
        a = q / 10 * math.tau
        m.shard(egg, egg + V((math.cos(a) * 12, math.sin(a) * 12, math.sin(a * 2) * 4)), 0.5, H("ffffff"), 4, L.mat_emit("Rayon", H("fff2b0"), 9))
    m.torus(land + V((0, 0, 1)), 26, 0.7, H("ffffff"), 48, 4, L.mat_emit("Onde", H("bff6ff"), 6))
    m.obj("ChuteCeleste", c=c)
    L.point(egg, 60000, H("fff0c0"), 12, c)

def village(r_stages=(0, 3, 7, 11), dragons=2, lizards=1, detail=1.0, bases=True, extras=True):
    c = L.coll("Village")
    rnd = random.Random(42)
    ter = B.build_terrain(-360, B.Y0, 360, 5, "Village", c)
    m = L.Mesh()
    # place centrale pavée
    for ring in range(6):
        rr = 46 - ring * 7
        m.cyl((0, 0, 0), (0, 0, 0.35 + ring * 0.02), rr, rr, [H("e8e1d2"), H("cdbfa8"), H("e8e1d2"), H("b9a6e6"), H("e8e1d2"), H("cdbfa8")][ring], 40)
    rc = H("d6cdbd") if not NOEL else H("e8e4dc")
    # routes : place -> portails des bases, place -> entrée sauvage
    for k in range(1, 5):
        x, z = BASES[k - 1]
        gate = L.rb(x, 0, z) + (V((0, 0, 0)) - L.rb(x, 0, z)).normalized() * 58
        road(m, V((0, 0, 0)) + (gate - V((0, 0, 0))).normalized() * 40, gate, 16, rc, rnd)
    road(m, (0, 44, 0), (0, B.Y0 + 6, 0), 22, rc, rnd)
    road(m, (0, -44, 0), (0, -176, 0), 14, rc, rnd)
    road(m, (-44, 0, 0), (-150, 96, 0), 12, rc, rnd)
    road(m, (44, 0, 0), (150, 96, 0), 12, rc, rnd)
    m.obj("Routes", c=c)
    if extras:
        leaderboards(c, rnd)
    if NOEL:
        tm = L.Mesh()
        P.xmas_tree(tm, rnd, 70)
        tm.obj("GrandSapin", c=c)
        L.point((0, 0, 75), 30000, H("ffe9a0"), 8, c)
        for q in range(14):
            gm = L.Mesh()
            a = q / 14 * math.tau
            P.gift(gm, rnd, rnd.uniform(2.5, 4.5), [H("e0303a"), H("2a9d4a"), H("3a6bff"), H("ffd04a"), H("ff7ae6")][q % 5])
            go = gm.obj("Cadeau", c=c)
            go.location = (math.cos(a) * rnd.uniform(15, 22), math.sin(a) * rnd.uniform(15, 22), 0.4)
            go.rotation_euler.z = rnd.uniform(0, 3)
        for q, (x, y) in enumerate(((-60, 30), (60, 30), (-30, -60), (34, -62), (-120, 150), (110, 150))):
            sm = L.Mesh()
            P.snowman(sm, rnd, [H("e02030"), H("2a9d4a"), H("3a6bff")][q % 3])
            so = sm.obj("Bonhomme", c=c)
            so.location = (x, y, 0.3)
            so.rotation_euler.z = rnd.uniform(-0.5, 0.5) + math.pi
        lm = L.Mesh()
        for q in range(16):
            a0, a1 = q / 16 * math.tau, (q + 1) / 16 * math.tau
            P.string_lights(lm, rnd, (math.cos(a0) * 48, math.sin(a0) * 48, 9), (math.cos(a1) * 48, math.sin(a1) * 48, 9), 2, 8)
        for q in range(16):
            a = q / 16 * math.tau
            P.string_lights(lm, rnd, (0, 0, 66), (math.cos(a) * 22, math.sin(a) * 22, 4), 3, 18)
        lm.obj("GuirlandesPlace", c=c)
        for q in range(12):
            cm = L.Mesh()
            P.candy_cane(cm, rnd, 9)
            co = cm.obj("SucreOrge", c=c)
            co.location = ((-1) ** q * 14, 60 + q * 11, 0.3)
        # arche de Noël sur la route de l'entrée sauvage
        am = L.Mesh()
        P.arch(am, rnd, span=40, h=28, col=H("e02030"), thick=3.5, keystone=H("ffd36a"), n=16, glow=None)
        ao = am.obj("ArcheNoel", c=c)
        ao.location = (0, 150, 0)
        alm = L.Mesh()
        P.string_lights(alm, rnd, (-20, 150, 20), (0, 150, 30), 1.5, 12)
        P.string_lights(alm, rnd, (0, 150, 30), (20, 150, 20), 1.5, 12)
        alm.obj("ArcheLumieres", c=c)
    else:
        statue(c)
    # décor : cerisiers, arbres, lanternes, fleurs, cristaux le long des routes et autour de la place
    for q in range(26):
        a = q / 26 * math.tau
        if abs(math.sin(a)) > 0.93 or abs(math.cos(a)) > 0.93 and False:
            continue
        x, y = math.cos(a) * 58, math.sin(a) * 58
        if abs(x) < 16 and y > 0 or abs(x) < 10:
            continue
        put("Lanterne" if q % 2 else "Buisson", (x, y, 0.3), a, 1.0, None, c)
    for q in range(60):
        for _ in range(20):
            x, y = rnd.uniform(-280, 280), rnd.uniform(-300, 190)
            ok = math.hypot(x, y) > 64 and abs(x) > 18 and all(math.hypot(x - L.rb(bx, 0, bz).x, y - L.rb(bx, 0, bz).y) > 72 for bx, bz in BASES)
            ok = ok and not (abs(x) < 95 and -265 < y < -165) and not (abs(abs(x) - 175) < 52 and abs(y - 120) < 52) and not (abs(x) < 70 and 60 < y < 100)
            if ok:
                break
        if not ok:
            continue
        kind = rnd.random()
        if kind < 0.45:
            put("Cerisier", (x, y, 0.2), rnd.uniform(0, 6), rnd.uniform(0.9, 1.4), None, c)
        elif kind < 0.8:
            put("ArbreVert", (x, y, 0.2), rnd.uniform(0, 6), rnd.uniform(0.9, 1.5), None, c)
        else:
            put("Cristaux", (x, y, 0.2), rnd.uniform(0, 6), rnd.uniform(1.2, 2.2), None, c)
    tpl_f = B.tpl("fleurs_village", P.flower_patch, cols=[H("ff8fd0"), H("ffe27a"), H("ffffff"), H("b98bff")])
    for q in range(140):
        x, y = rnd.uniform(-270, 270), rnd.uniform(-300, 190)
        if math.hypot(x, y) > 52 and abs(x) > 14 and all(math.hypot(x - L.rb(bx, 0, bz).x, y - L.rb(bx, 0, bz).y) > 66 for bx, bz in BASES):
            if not NOEL:
                L.inst(tpl_f, (x, y, 0.2), rnd.uniform(0, 6), rnd.uniform(1.0, 2.0), c)
    for y in range(60, int(B.Y0), 22):
        for s in (-1, 1):
            put("Lanterne", (s * 15, y, 0.3), 0, 1.0, None, c)
            L.point((s * 15, y, 9), 500, H("ffc070"), 1.5, c)
    # collines : cascades et îles flottantes (comme la référence)
    # collines : forêt de pins et cerisiers, rochers
    pine = B.tpl("pin_village", P.tree_pine, h=24, col=H("1f6b3a"), snow=(0.95, 0.97, 1.0) if NOEL else None)
    for q in range(170):
        x = rnd.choice((-1, 1)) * rnd.uniform(292, 355)
        y = rnd.uniform(-350, 190)
        if q % 3 == 0:
            x, y = rnd.uniform(-330, 330), rnd.uniform(-355, -262)
        L.inst(pine, (x, y, B.ground_z(x, y) - 0.5), rnd.uniform(0, 6), rnd.uniform(0.8, 1.5), c)
    for q, (x, y, z) in enumerate(((-230, 40, 150), (250, -120, 170), (-120, -280, 190), (180, 200, 160))):
        im = L.Mesh()
        P.float_island(im, rnd, 26 + 6 * (q % 2), fall=False)
        io_ = im.obj("IleFlottante", c=c)
        io_.location = (x, y, z)
    if extras:
        training(c, rnd, with_dragon=True)
        event_zones(c, rnd, falling=False)
    if bases:
        for k in range(1, 5):
            base(k, r_stages[k - 1], dragons, lizards)
    if NOEL:
        snowfall(c)
    return ter
