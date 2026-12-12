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

# 12 stades visuels de Rebirth, alignés sur VortexStages (R0..R11). Un même stade = même apparence pour tous.
STG = [
 dict(n="Améthyste", f1=H("5fbf3f"), f2=H("6fcf4a"), rim=H("8d8a96"), path=H("c9c3b6"), post=H("8a5a32"), cap=H("6d4428"), wall=H("b07a44"), glow=H("b07aff")),
 dict(n="Azur", f1=H("5cba48"), f2=H("68c652"), rim=H("c9cfdc"), path=H("dfe4ec"), post=H("bfc6d4"), cap=H("3a6bc4"), wall=H("d4d9e4"), glow=H("4ab8ff")),
 dict(n="Solaire", f1=H("8cc04a"), f2=H("9ccc54"), rim=H("e8c98a"), path=H("f0dcae"), post=H("e6c27a"), cap=H("ffcf4a"), wall=H("efd8a2"), glow=H("ffcf4a")),
 dict(n="Émeraude", f1=H("3fae5a"), f2=H("4abd66"), rim=H("6a8a5a"), path=H("c8d8b0"), post=H("5a7a4a"), cap=H("2fd07a"), wall=H("7a9a6a"), glow=H("38f08a")),
 dict(n="Écarlate", f1=H("6aa83e"), f2=H("78b648"), rim=H("5a2a2a"), path=H("c8a898"), post=H("7a2a2a"), cap=H("ffb030"), wall=H("8a3a30"), glow=H("ff4a3a")),
 dict(n="Glacier", f1=H("cfe6f2"), f2=H("dff0fa"), rim=H("9ad8f0"), path=H("f2fbff"), post=H("b8e6f8"), cap=H("e8fbff"), wall=H("cdeefa"), glow=H("8ff0ff")),
 dict(n="Abysses", f1=H("2a6a6a"), f2=H("32787a"), rim=H("1a3a4a"), path=H("4a8a8a"), post=H("1e4a5a"), cap=H("3affd8"), wall=H("24505e"), glow=H("3affd8")),
 dict(n="Aurore", f1=H("6ac0a8"), f2=H("78ccb8"), rim=H("d8c8f0"), path=H("f0e8ff"), post=H("e6dcff"), cap=H("ff9ae0"), wall=H("efe6ff"), glow=H("7affc8")),
 dict(n="Tempête", f1=H("4a5a7a"), f2=H("546684"), rim=H("2a3048"), path=H("8a94b0"), post=H("343c5a"), cap=H("ffe84a"), wall=H("3c4664"), glow=H("8ac8ff")),
 dict(n="Céleste", f1=H("f4f0ff"), f2=H("fffaf0"), rim=H("ffd36a"), path=H("fff6dd"), post=H("fbf6ec"), cap=H("ffd36a"), wall=H("fffaf0"), glow=H("ffe27a")),
 dict(n="Néant", f1=H("1a1430"), f2=H("221a3c"), rim=H("0e0a1c"), path=H("3a2a5a"), post=H("181030"), cap=H("c050ff"), wall=H("1e1638"), glow=H("c050ff")),
 dict(n="Cosmique", f1=H("20184a"), f2=H("2a2058"), rim=H("ffd36a"), path=H("4a3a8a"), post=H("2a2060"), cap=H("ffd36a"), wall=H("30266a"), glow=H("ff7ae6")),
]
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
    S = STG[r]
    g1, g2 = (S["f1"], S["f2"]) if not NOEL else (H("eef4ff"), H("dfe8f8"))
    for ix in range(11):
        for iz in range(11):
            col = g1 if (ix + iz) % 2 else g2
            m.box(lb(-50 + ix * 10, 0.25, -50 + iz * 10), (9.9, 9.9, 0.7), L.shade(col, rnd.uniform(0.95, 1.05)))
    rim = S["rim"]
    for s in (-1, 1):
        m.box(lb(0, 0.5, s * 56), (114, 2.4, 1.2), rim)
        m.box(lb(s * 56, 0.5, 0), (2.4, 114, 1.2), rim)
    # allée de dalles : portail -> collecteur -> entonnoir ; aire de production pavée
    path = S["path"]
    for z in range(-54, -6, 6):
        m.box(lb(0, 0.7, z), (12, 5.4, 0.3), L.shade(path, rnd.uniform(0.92, 1.04)))
    m.disc(lb(0, 0.66, 21), 30, L.shade(path, 0.9), 28)
    if t >= 2:  # cercle runique lumineux sous le vortex
        m.torus(lb(0, 0.8, 22), 27, 0.45, S["glow"], 40, 4, L.mat_emit("RuneR%d" % r, S["glow"], 5))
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
                m.box(p + V((0, 0, 3.4)), (2.2, 2.2, 6.8), S["post"])
                m.box(p + V((0, 0, 7.0)), (2.8, 2.8, 0.7), S["cap"])
                if t >= 2:
                    m.shard(p + V((0, 0, 7.3)), p + V((0, 0, 11.5)), 0.8, S["glow"], 5, L.mat_emit("CristalR%d" % r, S["glow"], 6))
            if q < n:
                p2 = a.lerp(b, (q + 1) / n)
                d = p2 - p
                rot = math.atan2(d.y, d.x)
                mid = (p + p2) / 2
                if t == 0:
                    for hh in (1.8, 3.8):
                        m.box(mid + V((0, 0, hh)), (d.length, 0.5, 0.6), H("b07a44"), rot)
                else:
                    m.box(mid + V((0, 0, 1.8)), (d.length, 1.4, 3.6), S["wall"], rot)
                    if t >= 2:
                        m.box(mid + V((0, 0, 3.75)), (d.length, 1.6, 0.35), S["cap"], rot)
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
    hg = 14 + r * 1.4
    m.box(lb(0, hg - 0.4, -56.4), (2 * G + 8, 2.4, 3.2), S["cap"] if r else H("6d4428"))
    o = m.obj(f"Plateau{k}", c=c)
    o.parent = e
    tx = B.text3d(f"BASE {k}", lb(0, hg + 1.4, -58.2) , 3.4, (1, 0.97, 0.9), extrude=0.3, glow=2.0, c=c)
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
    rebirth_v2(k, r, e, c, rnd, W, S, acc)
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
        noel_base(k, e, c, rnd, r)
    return e

EGGC = [H("ff9fd8"), H("7dff8a"), H("ffcf5a"), H("8fe6ff"), H("ff6a2a"), H("c99bff")]

# ---------------- Noël ----------------
def noel_base(k, e, c, rnd, r=0):
    """Noël dans une base. L'habillage festif évolue avec le stade : sapins (R0), guirlandes de la couleur du stade (R3+),
    boules géantes autour du vortex (R6+), étoile monumentale et aurore festive au-dessus du vortex (R9+)."""
    m = L.Mesh()
    S = STG[r]
    if r >= 3:
        for q in range(10):
            a = q / 10 * math.tau
            p = lb(math.cos(a) * 34, 0.6, 22 + math.sin(a) * 34)
            m.cyl(p, p + V((0, 0, 9)), 0.4, 0.4, H("ffffff") if q % 2 else H("e02030"), 6)
            a2 = (q + 1) / 10 * math.tau
            P.string_lights(m, rnd, p + V((0, 0, 9)), lb(math.cos(a2) * 34, 9.6, 22 + math.sin(a2) * 34), 1.5, 8, cols=[S["glow"], H("ffe27a"), H("ff3040")])
    if r >= 6:
        for q in range(6):
            a = q / 6 * math.tau + 0.3
            p = lb(math.cos(a) * 26, 3.2, 22 + math.sin(a) * 26)
            m.ico(p, 2.8, [H("e02030"), H("ffd36a"), S["glow"]][q % 3], 2, mat=L.mat_vc("BouleNoel", 0.1, 0.2, 0.7))
            m.cyl(p + V((0, 0, 2.6)), p + V((0, 0, 3.6)), 0.6, 0.6, H("ffd36a"), 8)
    if r >= 9:
        star = L.mat_emit("EtoileBase", H("ffe27a"), 14)
        top = lb(0, 62, 22)
        for q in range(5):
            a = q / 5 * math.tau + math.pi / 2
            m.shard(top, top + V((math.cos(a) * 7, 0, math.sin(a) * 7)), 2.0, H("ffe27a"), 4, star)
        m.ico(top, 2.6, H("ffe27a"), 1, mat=star)
    mo = m.obj("NoelStade", c=c)
    mo.parent = e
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
    noel_emblem(i, c, rnd)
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
        ao.location = (0, 72, 0)
        alm = L.Mesh()
        P.string_lights(alm, rnd, (-20, 72, 20), (0, 72, 30), 1.5, 12)
        P.string_lights(alm, rnd, (0, 72, 30), (20, 72, 20), 1.5, 12)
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
        if 92 < y < 124:
            continue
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
        if q % 2 == 0:  # cascade qui tombe de l'île et se dissout en embruns
            sub = L.Mesh()
            A.waterfall2(sub, rnd, h=60, w=7, pool=False, frozen=NOEL)
            A._merge(im, sub, Matrix.Translation((0, -(26 + 6 * (q % 2)) * 0.9, -58)))
        io_ = im.obj("IleFlottante", c=c)
        io_.location = (x, y, z)
    village_v2(c, rnd)
    if extras:
        training_v2(c, rnd, "A", with_dragon=True)
        event_zones(c, rnd, falling=False)
    if bases:
        for k in range(1, 5):
            base(k, r_stages[k - 1], dragons, lizards)
    if NOEL:
        snowfall(c)
    return ter

# ======================================================================== V2 : village fantastique
import archi9 as A
shade = L.shade

def _obj(m, name, loc, rot, c):
    o = m.obj(name, c=c)
    o.location = V(loc)
    o.rotation_euler = (0, 0, rot)
    return o

def village_v2(c, rnd):
    """Maisons à colombages, tours, ruisseau et pont, cascades des collines, îles à cascades, entrée monumentale."""
    # maisons le long de l'allée nord (pignons sur rue) et autour de la place
    spots = []
    for y in (62, 82, 140, 158):
        for s in (-1, 1):
            spots.append(((s * 33, y), -s * math.pi / 2 if s > 0 else math.pi / 2))
    for s in (-1, 1):
        spots.append(((s * 102, 4), -s * math.pi / 2 if s > 0 else math.pi / 2))
        for y in (-82, -108, -134):
            spots.append(((s * 26, y), -s * math.pi / 2 if s > 0 else math.pi / 2))
    signs = [H("ffd84a"), H("ff7ae6"), H("7fe7ff"), None, None, H("a45cf2")]
    for q, ((x, y), rot) in enumerate(spots):
        m = L.Mesh()
        A.house(m, rnd, w=rnd.choice((12, 13, 14)), d=10, floors=rnd.choice((2, 2, 3)), shop=(q % 3 == 0), sign=signs[q % 6])
        if NOEL:
            _snow_roof(m, rnd)
            _house_garland(c, rnd, x, y, rot)
        _obj(m, "Maison", (x, y, 0.2), rot, c)
        L.point((x, y, 6), 800, A.WARM, 3, c)
    # tours de guet et tour du mage
    for (x, y, h, roof, ban) in ((70, 45, 34, H("4a5fa8"), H("a45cf2")), (-70, 45, 34, H("4a5fa8"), H("3fd2ff")), (-118, 62, 46, H("8a4ab0"), H("ffd84a"))):
        m = L.Mesh()
        A.tower(m, rnd, r=6 if h < 40 else 7.5, h=h, roof=roof, banner=ban)
        if NOEL:
            _snow_roof(m, rnd, 8, 0.3)
        _obj(m, "Tour", (x, y, 0), 0, c)
    # ruisseau d'est en ouest, bassins, pont de pierre sur l'allée nord
    m = L.Mesh()
    pts = [V((x, 108 + 5 * math.sin(x / 23), 0.25)) for x in range(-118, 122, 12)]
    A.river(m, pts, 10, rnd=rnd, col=H("4ab8ff") if not NOEL else H("cfefff"), mat=None if not NOEL else L.mat_vc("GlaceRuisseau", 0.05, 0.15, 0, 0.8, 1.0))
    for x in (-124, 128):
        m.disc((x, 108, 0.28), 16, H("4ab8ff"), 24, A.mat_pool(H("4ab8ff"), NOEL))
    _obj(m, "Ruisseau", (0, 0, 0), 0, c)
    m = L.Mesh()
    A.bridge(m, rnd, length=30, width=24, h=4.0, stone=H("cfc6d6"), arches=1)
    _obj(m, "Pont", (0, 108, 0), 0, c)
    # cascades des collines (gorges) et des îles flottantes
    for (axis, s, u, w) in B.VFALLS:
        m = L.Mesh()
        if axis == "x":
            base = B.ground_z(s * 290, u)
            h = B.ground_z(s * 306, u) - base
            A.waterfall2(m, rnd, h=max(24, h), w=w, tiers=2 if w > 14 else 1, frozen=NOEL)
            _obj(m, "CascadeVillage", (s * 305, u, base), -s * math.pi / 2, c)
        else:
            base = B.ground_z(u, -262)
            h = B.ground_z(u, -276) - base
            A.waterfall2(m, rnd, h=max(24, h), w=w, frozen=NOEL)
            _obj(m, "CascadeVillage", (u, -275, base), math.pi, c)
    wild_gate(c, rnd)

def _snow_roof(m, rnd, minz=3.0, k=0.45):
    """Neige : toutes les faces orientées vers le ciel au-dessus de minz deviennent blanches (géométrie inchangée)."""
    snow = (0.95, 0.97, 1.0, 1.0)
    for f in m.bm.faces:
        f.normal_update()
        if f.normal.z > k and f.calc_center_median().z > minz:
            for lp in f.loops:
                lp[m.col] = snow

def _house_garland(c, rnd, x, y, rot, w=13):
    """Guirlande lumineuse sous l'avant-toit et couronne sur la porte (maison tournée de rot)."""
    lm = L.Mesh()
    Rm = Matrix.Rotation(rot, 3, "Z")
    a = V((x, y, 0)) + Rm @ V((-w / 2, -5.6, 12.8))
    b = V((x, y, 0)) + Rm @ V((w / 2, -5.6, 12.8))
    P.string_lights(lm, rnd, a, b, 1.2, 10, cols=[H("ff3040"), H("ffe27a"), H("40ff80"), H("4ab8ff")])
    door = V((x, y, 0)) + Rm @ V((0, -5.4, 6.2))
    lm.torus(door, 1.2, 0.4, H("1f7a3a"), 16, 5, rot=Rm @ Matrix.Rotation(math.pi / 2, 3, "X"))
    lm.box(door - V((0, 0, 1.2)), (0.9, 0.4, 0.6), H("e02030"))
    lm.obj("GuirlandeMaison", c=c)

def wild_gate(c, rnd):
    """Entrée monumentale des zones sauvages : deux tours, corps de garde à créneaux, grande arche, herse levée,
    dragon d'or au sommet, bannières et braseros."""
    y = 176
    m = L.Mesh()
    stone = H("b9b0c6")
    for s in (-1, 1):
        sub = L.Mesh()
        A.tower(sub, rnd, r=8, h=44, stone=stone, roof=H("8a4ab0"), banner=H("ffd84a"))
        A._merge(m, sub, Matrix.Translation((s * 30, 0, 0)))
    A.stone_wall(m, rnd, V((-24, 0, 0)), V((-15, 0, 0)), 34, 8, stone)
    A.stone_wall(m, rnd, V((15, 0, 0)), V((24, 0, 0)), 34, 8, stone)
    m.box((0, 0, 30), (32, 8, 8), shade(stone, 0.95))
    A.ring_blocks(m, (0, -4.2, 18), 13, 2.2, 1.6, shade(stone, 1.15), 0, math.pi, 15, "y", rnd)
    A.ring_blocks(m, (0, 4.2, 18), 13, 2.2, 1.6, shade(stone, 1.15), 0, math.pi, 15, "y", rnd)
    for s in (-1, 1):
        m.box((s * 14, 0, 9), (3, 8, 18), shade(stone, 1.0))
    for k in range(9):  # créneaux
        m.box((-16 + k * 4, -3, 36), (2.2, 2.2, 3), stone)
        m.box((-16 + k * 4, 3, 36), (2.2, 2.2, 3), stone)
    for k in range(9):  # herse levée
        m.box((-12 + k * 3, 0, 28), (0.4, 0.6, 8), H("2a2430"))
    m.box((0, -4.6, 30), (26, 0.6, 5.2), H("2a1f4a"))
    m.box((0, -4.3, 30), (27.6, 0.5, 6.4), H("ffd84a"), mat=L.mat_emit("CadreEntree", H("ffd84a"), 2.5))
    gold = L.mat_vc("Or", 0.25, 0, 0.9)
    m.ico((0, 0, 44), 3.4, H("ffcf4a"), 1, (1.6, 1, 1), mat=gold)  # dragon d'or stylisé
    m.ico((0, -4, 47), 1.8, H("ffcf4a"), 1, (1, 1.4, 1), mat=gold)
    for s in (-1, 1):
        m.box((s * 6, 0, 47), (9, 0.6, 5), H("ffcf4a"), 0, gold, (0, s * 0.5))
        m.cyl((s * 18, -9, 0), (s * 18, -9, 4), 1.2, 1.6, H("2a2430"), 8)
        m.ico((s * 18, -9, 5), 1.4, H("ffb030"), 1, mat=L.mat_emit("Brasero", H("ffb030"), 14))
        for k in range(2):
            bm = L.Mesh()
            P.banner(bm, rnd, 24, H("ffd36a"), [H("a45cf2"), H("3fd2ff")][k], H("ffd36a"))
            A._merge(m, bm, Matrix.Translation((s * (40 + k * 6), -6, 0)))
    if NOEL:  # créneaux enneigés, couronne géante et guirlandes sur l'entrée monumentale
        _snow_roof(m, rnd, 20, 0.5)
        m.torus((0, -5.6, 38.5), 5, 1.4, H("1f7a3a"), 24, 6, rot=Matrix.Rotation(math.pi / 2, 3, "X"))
        for q in range(8):
            a = q / 8 * math.tau
            m.ico((math.cos(a) * 5, -6.6, 38.5 + math.sin(a) * 5), 0.7, H("e02030"), 0, mat=L.mat_emit("Baie", H("ff2030"), 4))
        m.box((0, -6.4, 32.8), (3, 0.6, 2), H("e02030"))
        P.string_lights(m, rnd, V((-30, -9, 36)), V((0, -9, 27)), 2.5, 14, cols=[H("ff3040"), H("ffe27a"), H("40ff80")])
        P.string_lights(m, rnd, V((0, -9, 27)), V((30, -9, 36)), 2.5, 14, cols=[H("ff3040"), H("ffe27a"), H("40ff80")])
    o = _obj(m, "EntreeMonumentale", (0, y, 0), 0, c)
    B.text3d("ZONES SAUVAGES", (0, y - 5.2, 28.8), 3.0, (1, 0.97, 0.9), extrude=0.2, glow=2.0, c=c)
    L.point((0, y - 14, 20), 6000, H("ffd84a"), 8, c)
    for s in (-1, 1):
        L.point((s * 18, y - 9, 8), 1500, H("ffb030"), 2, c)

# ---------------- station d'entraînement V2 : le dragon vole sur place (3 concepts)
def _rider_on(d, c, shirt=H("ff5a3a")):
    bpy.context.view_layer.update()
    pts = [ch.matrix_world @ V(cc) for ch in d.children_recursive if ch.type == "MESH" for cc in ch.bound_box]
    if not pts:
        return
    top = max(q.z for q in pts)
    ctr = sum(pts, V()) / len(pts)
    av = avatar_obj("Cavalier", (ctr.x, ctr.y, top - 3.4), d.rotation_euler.z + math.pi / 2, "assis", c, shirt=shirt)
    sm = L.Mesh()
    sm.box((0, 0, 0), (3.4, 4.2, 0.8), H("7a3a1a"))
    sm.box((0, 1.8, 0.9), (3.0, 0.6, 1.6), H("ffd36a"))
    so = sm.obj("Selle", c=c)
    so.location = (ctr.x, ctr.y, top - 3.6)
    so.rotation_euler.z = av.rotation_euler.z

def _hud_panel(c, at, rot, title, lines, pct, col):
    """Indicateur de progression holographique (barre + objectifs)."""
    m = L.Mesh()
    m.box((0, 0, 0), (26, 0.6, 15), H("120c26"), 0, L.mat_emit("Holo", H("1a1240"), 1.0, 0.85))
    m.box((0, -0.1, 0), (27, 0.4, 16), col, 0, L.mat_emit("HoloCadre", col, 3))
    m.box((-12 + 24 * pct / 2, -0.5, -5.4), (24 * pct, 0.3, 1.6), col, 0, L.mat_emit("HoloBarre", col, 5))
    m.box((0, -0.4, -5.4), (24.4, 0.2, 2.0), H("2a2450"))
    o = _obj(m, "PanneauProgres", at, rot, c)
    M = o.matrix_world.copy()
    def tx(s, lz, size, colr):
        t = B.text3d(s, M @ V((0, -0.8, lz)), size, colr, extrude=0.08, glow=2.4, c=c)
        t.rotation_euler = (math.pi / 2, 0, rot)
    tx(title, 5.2, 1.8, (1, 1, 1))
    for q, s in enumerate(lines):
        tx(s, 2.2 - q * 2.4, 1.3, (0.75, 0.95, 1.0))
    tx(f"{int(pct * 100)} %", -7.6, 1.4, col)

def training_v2(c, rnd, concept="A", at=(0, -215), with_dragon=True):
    cx, cy = at
    gm = lambda n, col, s=7: L.mat_emit(n, col, s)
    m = L.Mesh()
    stone = H("d9d2c4") if not NOEL else H("eef2f8")
    if concept == "A":  # Tourbillon des vents : plateforme, anneau porté par 4 piliers, couloir de vent
        m.cyl((cx, cy, 0), (cx, cy, 1.6), 34, 35, stone, 32)
        m.cyl((cx, cy, 1.6), (cx, cy, 2.2), 30, 30, H("b9a6e6"), 32)
        m.torus((cx, cy, 2.3), 24, 0.5, H("3de0ff"), 48, 4, gm("Socle", H("3de0ff"), 5))
        for q in range(4):
            a = q / 4 * math.tau + math.pi / 4
            p = V((cx + math.cos(a) * 28, cy + math.sin(a) * 28, 0))
            m.cyl(p, p + V((0, 0, 30)), 2.2, 1.8, shade(stone, 0.95), 10)
            m.shard(p + V((0, 0, 30)), p + V((0, 0, 38)), 1.6, H("3de0ff"), 6, gm("CristalVent", H("3de0ff"), 6))
        m.torus((cx, cy, 32), 28, 1.4, H("ffd36a"), 48, 6, L.mat_vc("Or", 0.25, 0, 0.9))
        for q in range(3):  # rubans de vent en spirale
            pts = [V((cx + math.cos(t * 0.35 + q * 2.1) * 15, cy + 44 - t * 2.4, 15 + math.sin(t * 0.35 + q * 2.1) * 9)) for t in range(34)]
            for p0, p1 in zip(pts, pts[1:]):
                m.cyl(p0, p1, 0.35, 0.35, H("dff8ff"), 4, gm("Vent", H("dff8ff"), 2.5))
        for q in range(4):  # anneaux magiques qui défilent vers le dragon
            ring_c = [H("3de0ff"), H("ff7ae6"), H("ffd84a"), H("7dff9a")][q]
            m.torus((cx, cy + 20 + q * 22, 14 + q * 1.5), 7 - q * 0.6, 0.6, ring_c, 32, 5, gm("Anneau%d" % q, ring_c, 8), rot=Matrix.Rotation(math.pi / 2, 3, "X"))
        for q in range(40):  # lignes de vitesse
            x, z = rnd.uniform(-16, 16), rnd.uniform(4, 26)
            y = cy + rnd.uniform(-30, 60)
            m.box((cx + x, y, z), (0.15, rnd.uniform(4, 10), 0.15), (1, 1, 1), 0, gm("Vitesse", H("ffffff"), 3))
        m.box((cx + 30, cy - 30, 1.5), (8, 8, 3), shade(stone, 0.9))
        m.box((cx + 30, cy - 30, 3.2), (6.5, 6.5, 0.4), H("ffd84a"), 0, gm("Monture", H("ffd84a"), 4))
        dpos, drot = V((cx, cy, 12)), math.pi
        panel = ((cx - 40, cy - 6, 14), math.pi / 2 - 0.4)
    elif concept == "B":  # Envol captif : pylône central, longe lumineuse, cercle d'anneaux
        m.cyl((cx, cy, 0), (cx, cy, 1.2), 46, 47, stone, 40)
        for q in range(12):
            a = q / 12 * math.tau
            ring_c = [H("3de0ff"), H("ff7ae6"), H("ffd84a")][q % 3]
            m.torus((cx + math.cos(a) * 30, cy + math.sin(a) * 30, 15), 6, 0.5, ring_c, 28, 4, gm("AnneauB%d" % (q % 3), ring_c, 8), rot=Matrix.Rotation(a, 3, "Z") @ Matrix.Rotation(math.pi / 2, 3, "Y"))
        for q in range(8):
            m.cyl((cx, cy, q * 5), (cx, cy, q * 5 + 4.6), 4 - q * 0.3, 3.8 - q * 0.3, shade(stone, 1 - 0.05 * (q % 2)), 12)
            m.torus((cx, cy, q * 5 + 4.8), 4.2 - q * 0.3, 0.3, H("ffd84a"), 20, 4)
        m.ico((cx, cy, 42), 3, H("3de0ff"), 2, mat=gm("CoeurPylone", H("3de0ff"), 9))
        dpos, drot = V((cx + 30, cy, 12)), 0.0
        m.cyl((cx, cy, 40), dpos + V((0, 0, 6)), 0.25, 0.25, H("bff6ff"), 4, gm("Longe", H("bff6ff"), 6))
        panel = ((cx - 30, cy - 30, 10), 0.8)
    else:  # C : Île des courants : île flottante face à une turbine de cristal
        P.float_island(m, rnd, 28, H("9be06a"), H("e8dcff"), trees=False, fall=False)
        for v in m.bm.verts:
            v.co += V((cx, cy, 30))
        m.cyl((cx, cy + 46, 0), (cx, cy + 46, 48), 3, 2.4, H("6a5fc4"), 10)
        for q in range(6):
            a = q / 6 * math.tau
            m.shard((cx, cy + 46, 40), (cx + math.cos(a) * 18, cy + 46, 40 + math.sin(a) * 18), 2.4, H("7fe7ff"), 5, gm("Pale", H("7fe7ff"), 5))
        m.torus((cx, cy + 46, 40), 20, 0.8, H("ffd84a"), 48, 5, gm("Turbine", H("ffd84a"), 6), rot=Matrix.Rotation(math.pi / 2, 3, "X"))
        for q in range(5):
            ox, oz = (q - 2) * 4.5, ((q * 3) % 5 - 2) * 3.5
            pts = [V((cx + ox + math.sin(t * 0.6 + q) * 1.5, cy + 42 - t * 3.2, 44 + oz + math.cos(t * 0.6 + q) * 1.5)) for t in range(12)]
            for p0, p1 in zip(pts, pts[1:]):
                m.cyl(p0, p1, 0.3, 0.3, H("dff8ff"), 4, gm("Vent", H("dff8ff"), 2.5))
        for q in range(8):
            m.ico((cx + rnd.uniform(-40, 40), cy + rnd.uniform(-30, 30), rnd.uniform(4, 20)), rnd.uniform(6, 10), (1, 1, 1), 1, (1.4, 1.2, 0.6))
        dpos, drot = V((cx, cy + 6, 44)), math.pi
        panel = ((cx - 34, cy + 10, 40), math.pi / 2 - 0.3)
    _obj(m, "StationEntrainement" + concept, (0, 0, 0), 0, c)
    L.point((cx, cy, 30), 9000, H("bff6ff"), 10, c)
    titles = {"A": "TOURBILLON DES VENTS", "B": "ENVOL CAPTIF", "C": "ÎLE DES COURANTS"}
    _hud_panel(c, panel[0], panel[1], titles[concept], ["Objectif : 5 anneaux en 30 s", "Vitesse permanente +2", "Arrêt et reprise libres"], 0.62, H("3de0ff"))
    if with_dragon:
        d = creature("PhenixDraconique", dpos, drot, 26, c)
        if d:
            d.location.z = dpos.z
            _rider_on(d, c)


# ---------------- V2 : habillage propre à chacun des 12 stades de Rebirth
def rebirth_v2(k, r, e, c, rnd, W, S, acc):
    """Socles de perchoirs, entrée, décor signature et effets du stade r. Les capacités restent identiques."""
    gm = lambda n, col, s=6: L.mat_emit(n, col, s)
    m = L.Mesh()
    glow = S["glow"]
    # socles des 21 perchoirs : dalle (R0), pierre taillée (R1+), anneau lumineux (R3+), cristal suspendu (R6+)
    for i in range(1, 22):
        p = lb(*slot_local(i)) - V((0, 0, 2.2))
        m.cyl(p, p + V((0, 0, 0.8)), 4.2, 4.0, S["post"] if r else H("9a8a70"), 10)
        if r >= 1:
            m.cyl(p + V((0, 0, 0.8)), p + V((0, 0, 1.1)), 4.4, 4.4, S["cap"], 10)
        if r >= 3:
            m.torus(p + V((0, 0, 1.2)), 3.6, 0.18, glow, 24, 4, gm("SocleR%d" % r, glow, 5))
        if r >= 6:
            m.shard(p + V((-3.6, 0, 1)), p + V((-3.6, 0, 5 + r * 0.3)), 0.6, glow, 5, gm("SocleCr%d" % r, glow, 7))
    # entrée : arche du stade (hauteur et ornement croissants)
    h = 14 + r * 1.4
    for s in (-1, 1):
        base = lb(s * 24, 0, -57)
        m.box(base + V((0, 0, h / 2)), (4.4, 4.4, h), S["post"])
        m.box(base + V((0, 0, h + 0.6)), (5.6, 5.6, 1.2), S["cap"])
        if r >= 2:
            m.cyl(base + V((0, 0, h + 1.2)), base + V((0, 0, h + 6 + r * 0.4)), 2.4, 0.2, S["cap"], 8)
        if r >= 4:
            m.ico(base + V((0, 0, h + 7 + r * 0.4)), 1.3, glow, 1, mat=gm("Fanal%d" % r, glow, 10))
    if r >= 5:
        A.ring_blocks(m, lb(0, h - 2, -57), 24, 2.0, 3.0, S["cap"], 0, math.pi, 16, "y", rnd)
    # décor signature
    sig = SIG[r]
    sig(m, rnd, S, gm, r)
    o = m.obj(f"Rebirth{k}_R{r}", c=c)
    o.parent = e
    L.point(W(0, 30, 22), 3000 + r * 500, glow, 12, c)

def _corner_pts(n=8, R=50):
    for q in range(n):
        a = q / n * math.tau + math.pi / n
        yield math.cos(a) * R, math.sin(a) * R + 0

def _sig0(m, rnd, S, gm, r):  # Améthyste : ferme de bois, bottes de foin, fleurs
    for (x, z) in ((-48, -30), (48, -30), (-48, 44), (48, 44)):
        m.box(lb(x, 1.4, z), (4, 2.8, 3), H("e8c95a"))
    for q in range(30):
        m.ico(lb(rnd.uniform(-52, 52), 0.8, rnd.choice((-1, 1)) * rnd.uniform(48, 53)), 0.6, rnd.choice((H("ff8fd0"), H("ffe27a"), H("c99bff"))), 0)
def _sig1(m, rnd, S, gm, r):  # Azur : fontaines et bannières bleues
    for s in (-1, 1):
        p = lb(s * 30, 0.6, -34)
        m.cyl(p, p + V((0, 0, 1.4)), 5, 5.2, S["post"], 16)
        m.disc(p + V((0, 0, 1.45)), 4.4, H("4ab8ff"), 16, A.mat_pool(H("4ab8ff")))
        m.cyl(p, p + V((0, 0, 5)), 0.8, 0.6, S["post"], 8)
        m.ico(p + V((0, 0, 5.6)), 1.2, H("bfefff"), 1, mat=A.foam_mat())
def _sig2(m, rnd, S, gm, r):  # Solaire : obélisques dorés et disques solaires
    for (x, z) in ((-50, -50), (50, -50), (-50, 50), (50, 50)):
        p = lb(x, 0, z)
        m.box(p + V((0, 0, 9)), (3.2, 3.2, 18), S["post"])
        m.cyl(p + V((0, 0, 18)), p + V((0, 0, 22)), 2.2, 0.1, S["cap"], 4)
        m.torus(p + V((0, 0, 24)), 3, 0.4, S["glow"], 20, 4, gm("Soleil", S["glow"], 7), rot=Matrix.Rotation(math.pi / 2, 3, "X"))
def _sig3(m, rnd, S, gm, r):  # Émeraude : jardin, haies et arbres fleuris
    for q in range(8):
        x = rnd.choice((-1, 1)) * rnd.uniform(46, 52); z = rnd.uniform(-40, 48)
        sub = L.Mesh(); A.tree_rich(sub, rnd, h=12, crown=H("3fbf5a"), r=6, blossoms=H("ffe27a"))
        A._merge(m, sub, Matrix.Translation(lb(x, 0, z)))
    for s in (-1, 1):
        m.box(lb(s * 38, 1.6, -52), (22, 3, 3.2), H("2f8a3a"))
def _sig4(m, rnd, S, gm, r):  # Écarlate : statues de dragon, braseros, bannières rouges
    for s in (-1, 1):
        p = lb(s * 30, 0, -52)
        m.box(p + V((0, 0, 2)), (6, 6, 4), S["wall"])
        m.ico(p + V((0, 0, 7)), 2.6, H("3a2020"), 1, (1, 1.6, 1.2))
        m.shard(p + V((0, -2, 8.5)), p + V((s * 3, -6, 12)), 0.9, H("3a2020"), 4)
        m.cyl(p + V((s * 6, 0, 0)), p + V((s * 6, 0, 5)), 1.0, 1.4, H("2a2020"), 8)
        m.ico(p + V((s * 6, 0, 6)), 1.4, H("ffb030"), 1, mat=gm("Brasier", H("ffb030"), 12))
def _sig5(m, rnd, S, gm, r):  # Glacier : flèches de glace et sol givré
    for q in range(16):
        a = q / 16 * math.tau
        p = lb(math.cos(a) * 56, 0, math.sin(a) * 56)
        m.shard(p, p + V((0, 0, rnd.uniform(8, 16))), 1.6, H("cfefff"), 5, L.mat_vc("GlaceBase", 0.05, 0.25, 0, 0.8, 1.0))
def _sig6(m, rnd, S, gm, r):  # Abysses : canaux lumineux et coraux
    for s in (-1, 1):
        m.box(lb(s * 44, 0.75, 0), (6, 100, 0.3), S["glow"], 0, gm("Canal", S["glow"], 2.5))
    for q in range(14):
        x = rnd.choice((-1, 1)) * rnd.uniform(48, 53); z = rnd.uniform(-50, 50)
        for b in range(4):
            m.shard(lb(x, 0, z), lb(x + rnd.uniform(-2, 2), 4 + b * 1.5, z + rnd.uniform(-2, 2)), 0.6, H("ff7ab0"), 4, gm("Corail", H("ff7ab0"), 3))
def _sig7(m, rnd, S, gm, r):  # Aurore : rubans d'aurore au-dessus de la base
    for q in range(3):
        cols = [H("7affc8"), H("ff9ae0"), H("8ab8ff")][q]
        mat = L.mat_emit("Aurore%d" % q, cols, 3, 0.35)
        prev = None
        for j in range(49):
            x = -60 + j * 2.5
            p = lb(x, 46 + q * 6 + 4 * math.sin(j * 0.25 + q), 30 + 14 * math.sin(j * 0.15 + q * 1.3))
            top = p + V((0, 0, 11 - 2 * q))
            if prev:
                A.poly(m, [prev[0], p, top, prev[1]], cols, mat)
            prev = (p, top)
def _sig8(m, rnd, S, gm, r):  # Tempête : pylônes et arcs électriques
    pts = [(-52, -52), (52, -52), (-52, 52), (52, 52)]
    for (x, z) in pts:
        p = lb(x, 0, z)
        m.cyl(p, p + V((0, 0, 22)), 1.2, 0.6, S["post"], 6)
        m.ico(p + V((0, 0, 23)), 1.8, S["glow"], 1, mat=gm("Pyl", S["glow"], 10))
    for a, b in ((0, 1), (2, 3)):
        p0 = lb(pts[a][0], 23, pts[a][1]); p1 = lb(pts[b][0], 23, pts[b][1])
        prev = p0
        for q in range(1, 12):
            nx = p0.lerp(p1, q / 11) + V((0, rnd.uniform(-2, 2), rnd.uniform(-2, 2)))
            m.cyl(prev, nx, 0.25, 0.25, H("dff4ff"), 4, gm("Arc", H("dff4ff"), 12)); prev = nx
def _sig9(m, rnd, S, gm, r):  # Céleste : îlots flottants et colonnes de marbre
    for q in range(4):
        a = q / 4 * math.tau + 0.4
        sub = L.Mesh(); P.float_island(sub, rnd, 7, fall=False, trees=True)
        A._merge(m, sub, Matrix.Translation(lb(math.cos(a) * 62, 30 + q * 3, 20 + math.sin(a) * 62)))
    for (x, z) in ((-50, -20), (50, -20), (-50, 30), (50, 30)):
        m.cyl(lb(x, 0, z), lb(x, 16, z), 1.8, 1.8, S["post"], 12)
        m.box(lb(x, 16.5, z), (4.6, 4.6, 1), S["cap"])
def _sig10(m, rnd, S, gm, r):  # Néant : fragments en lévitation et étoiles au sol
    for q in range(26):
        p = lb(rnd.uniform(-60, 60), rnd.uniform(14, 40), rnd.uniform(-60, 60))
        m.ico(p, rnd.uniform(1, 3), H("2a2040"), 0, (1, 1, 0.6), 0.3, q)
    for q in range(80):
        m.ico(lb(rnd.uniform(-55, 55), 0.8, rnd.uniform(-55, 55)), 0.25, H("ffffff"), 0, mat=gm("EtoileSol", H("e8d8ff"), 8))
def _sig11(m, rnd, S, gm, r):  # Cosmique : anneaux planétaires, nébuleuse, couronne de cristaux
    for q in range(3):
        m.torus(lb(0, 50, 22), 44 + q * 6, 0.5, [H("ffd36a"), H("ff7ae6"), H("7fe7ff")][q], 64, 4, gm("AnneauCos%d" % q, [H("ffd36a"), H("ff7ae6"), H("7fe7ff")][q], 6), rot=Matrix.Rotation(0.3 * (q - 1), 3, "X"))
    for q in range(12):
        a = q / 12 * math.tau
        p = lb(math.cos(a) * 58, 0, math.sin(a) * 58 + 0)
        m.shard(p, p + V((0, 0, 14 + 6 * (q % 2))), 1.8, H("fff2b0"), 6, gm("CouronneCos", H("ffe27a"), 8))
    m.ico(lb(-46, 46, 60), 8, H("8a5aff"), 2, mat=gm("Planete", H("8a5aff"), 1.5))
SIG = [_sig0, _sig1, _sig2, _sig3, _sig4, _sig5, _sig6, _sig7, _sig8, _sig9, _sig10, _sig11]

# ---------------- V2 : cinématique de la Chute Céleste (storyboard en 5 plans)
RARETE = {"Commun": H("cfd6e0"), "Rare": H("4ab8ff"), "Épique": H("c050ff"), "Légendaire": H("ffcf4a"), "Mythique": H("ff4ad8")}

def chute_frame(c, k, land=(175, 120, 0.5), rare="Légendaire", noel=False):
    """Crée les objets du plan k (1..5). Renvoie la liste à supprimer après le rendu."""
    land = V(land)
    rc = RARETE[rare]
    objs = []
    m = L.Mesh()
    gm = lambda n, col, s=8, a=1.0: L.mat_emit(n, col, s, a)
    start = land + V((-260, 220, 300))
    path = lambda t: start.lerp(land + V((0, 0, 4)), t) + V((0, 0, math.sin(t * math.pi) * 30))
    head_t = {1: 0.12, 2: 0.7, 3: 1.0, 4: 1.0, 5: 1.0}[k]
    if k <= 2:  # étoile filante : tête brillante, traînée en dégradé, étincelles
        n = 40
        for q in range(n):
            t = head_t - q * 0.012
            if t < 0:
                break
            p = path(t)
            f = 1 - q / n
            col = L.lerp3(H("7fe7ff"), rc, f)
            m.ico(p, 0.4 + 4.2 * f, col, 1, mat=gm("TraineV2_%d" % (q // 8), col, 2 + 12 * f, 0.25 + 0.75 * f))
        hp = path(head_t)
        egg_col = H("fff6d0") if not noel else H("e02030")
        m.ico(hp, 5.5, egg_col, 2, (1, 1, 1.3), 0, 1, mat=gm("OeufChute", H("fff2b0"), 16))
        rnd = random.Random(k)
        for q in range(40):
            d = V((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-1, 1))).normalized()
            m.shard(hp + d * 6, hp + d * rnd.uniform(9, 16), 0.15, H("ffffff"), 4, gm("Etincelle", H("fff8e0"), 12))
        if noel:
            for q in range(30):
                t = head_t - rnd.uniform(0.02, 0.3)
                if t > 0:
                    m.shard(path(t), path(t) + V((0, 0, 1.6)), 0.5, H("ffffff"), 6, gm("FloconChute", H("ffffff"), 6))
        objs.append(L.point(hp, 200000, rc, 20, c))
    if k == 3:  # impact : onde de choc, poussière, colonne d'éclat
        for q, (r, w) in enumerate(((18, 1.4), (34, 0.9), (52, 0.5))):
            m.torus(land + V((0, 0, 1 + q * 0.5)), r, w, rc, 64, 4, gm("Onde%d" % q, rc, 10 - q * 3, 0.9 - q * 0.25))
        rnd = random.Random(3)
        for q in range(36):
            a = q / 36 * math.tau
            r = rnd.uniform(14, 30)
            m.ico(land + V((math.cos(a) * r, math.sin(a) * r, rnd.uniform(1, 6))), rnd.uniform(2, 4.5), H("e8dcc8"), 1, (1, 1, 0.7), 0.2, q)
        m.cyl(land, land + V((0, 0, 160)), 7, 2, H("ffffff"), 16, gm("Eclat", H("fff8e8"), 20, 0.7))
        m.ico(land + V((0, 0, 5)), 6, H("fff6d0"), 2, (1, 1, 1.3), 0, 1, mat=gm("OeufChute", H("fff2b0"), 20))
        objs.append(L.point(land + V((0, 0, 12)), 400000, rc, 25, c))
    if k >= 4:  # œuf dans le cratère, colonne de rareté, étiquette
        egg = land + V((0, 0, 5.5))
        m.ico(egg, 5, rc if not noel else H("e02030"), 2, (1, 1, 1.3), 0, 1, mat=L.mat_vc("OeufCelesteV2", 0.25, 0.6, 0.2, 0.6, 0.8))
        if noel:
            m.torus(egg, 5.05, 0.5, H("ffd36a"), 32, 4, rot=Matrix.Rotation(math.pi / 2, 3, "Y"))
            m.torus(egg, 5.05, 0.5, H("ffd36a"), 32, 4, rot=Matrix.Rotation(math.pi / 2, 3, "X"))
        m.cyl(land + V((0, 0, 12)), land + V((0, 0, 140)), 2.4, 3.4, rc, 24, gm("ColonneRarete", rc, 3, 0.18))
        for q in range(3):
            m.torus(land + V((0, 0, 14 + q * 10)), 8 - q, 0.25, rc, 32, 4, gm("AnneauRar", rc, 8))
        objs.append(L.point(egg + V((0, 0, 8)), 60000, rc, 10, c))
    if k == 4:
        t1 = B.text3d(rare.upper(), egg + V((0, -2, 16)), 4.0, rc, extrude=0.3, glow=4, c=c)
        t1.rotation_euler = (math.pi / 2, 0, -0.35)
        objs.append(t1)
        t2 = B.text3d("ŒUF CÉLESTE" if not noel else "ŒUF CÉLESTE DE NOËL", egg + V((0, -2, 11.5)), 2.2, (1, 1, 1), extrude=0.2, glow=2, c=c)
        t2.rotation_euler = (math.pi / 2, 0, -0.35)
        objs.append(t2)
    if k == 5:  # récupération par le joueur
        av = avatar_obj("Joueur", land + V((-9, -8, 0)), -0.9, "debout", c, shirt=H("3a7bff"))
        objs.append(av)
        for q in range(14):
            a = q / 14 * math.tau
            m.ico(land + V((math.cos(a) * 7, math.sin(a) * 7, 2 + q * 0.6)), 0.5, rc, 0, mat=gm("Aspiration", rc, 10))
        t3 = B.text3d("+1 ŒUF CÉLESTE dans ta réserve", land + V((0, -10, 15)), 2.0, H("e8ffe8"), extrude=0.1, glow=2.5, c=c)
        t3.rotation_euler = (math.pi / 2, 0, -0.35)
        objs.append(t3)
    objs.append(m.obj(f"ChutePlan{k}", c=c))
    return objs


# ---------------- V2 : Noël propre à chaque biome (l'identité élémentaire est conservée)
NOEL_TREE = {  # (couleur des branches, neige, guirlandes) — un sapin festif « à la manière du biome »
    1: (H("2a8a3a"), H("ffd0ea"), None), 2: (H("1f5a2a"), None, None), 3: (H("5a9a3a"), H("f0dcae"), None),
    4: (H("3a6a3a"), None, None), 5: (H("2a6a5a"), H("f4fbff"), None), 6: (H("2a2224"), H("ff6a1a"), None),
    7: (H("2a3a6a"), H("bfe8ff"), None), 8: (H("8a5ac0"), H("ffd0f4"), None), 9: (H("f4f0ff"), H("ffe27a"), None),
    10: (H("3a1a4a"), H("c43cff"), None), 11: (H("140e24"), H("9a5cff"), None), 12: (H("e8e0ff"), H("a8f6ff"), None)}

def noel_emblem(i, c, rnd):
    """Grand sapin du biome dans la clairière de la structure emblématique, boules géantes aux couleurs du biome,
    pile de cadeaux. Les couleurs de Noël s'ajoutent aux couleurs du biome au lieu de les remplacer."""
    try:
        ex, ey = B.emblem_spot(i)
    except Exception:
        return
    key = B.GATE[i]["key"]
    col, snow, _ = NOEL_TREE[i]
    tx, ty = (ex - 40, ey - 30) if i != 12 else (60, ey - 60)
    tm = L.Mesh()
    P.xmas_tree(tm, rnd, 34, col, snow or (0.95, 0.97, 1.0))
    to = tm.obj(f"SapinBiome{i}", c=c)
    to.location = (tx, ty, B.ground_z(tx, ty) - 0.5)
    L.point((tx, ty, B.ground_z(tx, ty) + 40), 9000, H("ffe9a0"), 6, c)
    m = L.Mesh()
    for q in range(7):
        a = q / 7 * math.tau
        x, y = tx + math.cos(a) * 16, ty + math.sin(a) * 16
        z = B.ground_z(x, y)
        cc = [H("e02030"), H("ffd36a"), key, H("2a9d4a")][q % 4]
        m.ico((x, y, z + 2.8), 2.8, cc, 2, mat=L.mat_vc("BouleBiome%d" % (q % 4), 0.1, 0.25, 0.7))
        m.cyl((x, y, z + 5.4), (x, y, z + 6.4), 0.6, 0.6, H("ffd36a"), 8)
    m.obj(f"BoulesBiome{i}", c=c)
    for q in range(5):
        gm = L.Mesh()
        P.gift(gm, rnd, rnd.uniform(2, 3.4), [H("e0303a"), key, H("ffd04a"), H("2a9d4a")][q % 4])
        go = gm.obj("CadeauBiome", c=c)
        x, y = tx + rnd.uniform(-7, 7), ty + rnd.uniform(-7, 7)
        go.location = (x, y, B.ground_z(x, y))
        go.rotation_euler.z = rnd.uniform(0, 3)
