# Bibliothèque commune des concepts de bases V4 (copie améliorée de bases_v3) (Escape With a Dragon) — CONCEPTS SEULEMENT, rien n'est exporté vers Roblox.
# Lancement (toujours sans fenêtre) :
#   "C:/Program Files/Blender Foundation/Blender 4.5/blender.exe" -b -P concept_<nom>.py -- <emplacements 4|6|8> <dossier_sortie> [rapide]
# Repère : coordonnées LOCALES Roblox d'une base (x droite, y haut, -z = devant, vers la place), converties en Blender
# par P(x, y, z) = (x, -z, y), comme blender/scripts/base_kit.py. Parcelle réelle : 110 × 110 (x et z de -55 à 55) +
# bande libre de 33 devant (z de -55 à -88, `Layout.FrontReserve`) où se trouve la station de Force (-34, 0, -72).
import bpy, bmesh, math, random, os, sys, json
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
PROJ = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
DRAGON = os.path.join(PROJ, "blender", "dragons_v2", "braisillon", "Braisillon.blend")
LEZARD = os.path.join(PROJ, "blender", "lezard", "Lezard_Transporteur.blend")
rnd = random.Random(7)
LAST_OBJS = []
# Groupes d'objets (V4) : chaque objet créé est rangé dans le groupe courant, pour montrer/cacher au rendu
# les habitats fermés, les dragons, les silhouettes, les chemins de vol… selon la configuration (2/4/6/8).
GROUPS = {}
CUR = [None]


class grp:
    def __init__(self, name):
        self.name = name

    def __enter__(self):
        self.prev = CUR[0]
        CUR[0] = self.name
        GROUPS.setdefault(self.name, [])

    def __exit__(self, *a):
        CUR[0] = self.prev


def _reg(o):
    if CUR[0]:
        GROUPS.setdefault(CUR[0], []).append(o)


def show(name, vis):
    for o in GROUPS.get(name, []):
        o.hide_render = not vis
        o.hide_viewport = not vis


def args():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    slots = int(a[0]) if a else 6
    out = os.path.abspath(a[1]) if len(a) > 1 else os.path.join(HERE, "..", "rendus")
    fast = len(a) > 2 and a[2] == "rapide"
    os.makedirs(out, exist_ok=True)
    return slots, out, fast


def P(x, y, z):
    return Vector((x, -z, y))


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    s.unit_settings.system = "NONE"
    return s


# ---------------------------------------------------------------- matériaux
_mats = {}


def mat(name, color, rough=0.6, metal=0.0, emit=None, es=0.0, c2=None, scale=3.0, bump=0.25, alpha=1.0):
    """Matériau stylisé : couleur franche, variation de teinte par bruit (c2) et léger relief, émission éventuelle."""
    if name in _mats:
        return _mats[name]
    # couleurs données en sRGB (comme un sélecteur de couleur), converties en linéaire pour le moteur
    lin = lambda c: tuple(x ** 2.2 for x in c) if c else c
    color, c2, emit = lin(color), lin(c2), lin(emit)
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    n, l = nt.nodes, nt.links
    b = next(x for x in n if x.type == "BSDF_PRINCIPLED")
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if c2:
        tc = n.new("ShaderNodeTexCoord")
        nz = n.new("ShaderNodeTexNoise")
        nz.inputs["Scale"].default_value = scale
        nz.inputs["Detail"].default_value = 4
        l.new(tc.outputs["Object"], nz.inputs["Vector"])
        rp = n.new("ShaderNodeValToRGB")
        rp.color_ramp.elements[0].position = 0.35
        rp.color_ramp.elements[1].position = 0.7
        rp.color_ramp.elements[0].color = (*color, 1)
        rp.color_ramp.elements[1].color = (*c2, 1)
        l.new(nz.outputs["Fac"], rp.inputs[0])
        l.new(rp.outputs[0], b.inputs["Base Color"])
        if bump:
            bp = n.new("ShaderNodeBump")
            bp.inputs["Strength"].default_value = bump
            l.new(nz.outputs["Fac"], bp.inputs["Height"])
            l.new(bp.outputs[0], b.inputs["Normal"])
    else:
        b.inputs["Base Color"].default_value = (*color, 1)
    if emit:
        b.inputs["Emission Color"].default_value = (*emit, 1)
        b.inputs["Emission Strength"].default_value = es
    if alpha < 1:
        b.inputs["Alpha"].default_value = alpha
        try:
            m.surface_render_method = "BLENDED"
        except Exception:
            m.blend_method = "BLEND"
    m.diffuse_color = (*color, 1)
    _mats[name] = m
    return m


# ---------------------------------------------------------------- objets (bmesh : rapide, facettes nettes)
def _obj(name, bm, mat_, loc, rot=(0, 0, 0), scale=(1, 1, 1), smooth=False):
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    if smooth:
        for p in me.polygons:
            p.use_smooth = True
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    if mat_:
        me.materials.append(mat_)
    o.location = loc
    o.rotation_euler = rot
    o.scale = scale
    _reg(o)
    return o


def bevel(o, w=0.25, seg=2):
    m = o.modifiers.new("Biseau", "BEVEL")
    m.width = w
    m.segments = seg
    m.limit_method = "ANGLE"
    return o


def box(name, size, loc, m, rot=(0, 0, 0), bev=0.0):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    o = _obj(name, bm, m, loc, rot, size)
    if bev:
        bevel(o, bev)
    return o


def cyl(name, r, h, loc, m, seg=12, r2=None, rot=(0, 0, 0), smooth=False):
    """Cylindre/cône posé : `loc` = centre de la base."""
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=seg, radius1=r,
                          radius2=r if r2 is None else r2, depth=h)
    bmesh.ops.translate(bm, verts=bm.verts, vec=(0, 0, h / 2))
    return _obj(name, bm, m, loc, rot, smooth=smooth)


def ico(name, r, loc, m, sub=2, scale=(1, 1, 1), jitter=0.0, rot=(0, 0, 0), smooth=False):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r)
    if jitter:
        for v in bm.verts:
            v.co *= 1.0 + rnd.uniform(-jitter, jitter)
    return _obj(name, bm, m, loc, rot, scale, smooth)


def uvs(name, r, loc, m, scale=(1, 1, 1), seg=16, rings=10, smooth=True):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=rings, radius=r)
    return _obj(name, bm, m, loc, (0, 0, 0), scale, smooth)


def torus(name, R, r, loc, m, rot=(0, 0, 0), seg=24, sseg=8, arc=1.0, smooth=True):
    bm = bmesh.new()
    rings = []
    n = seg if arc >= 1 else seg + 1
    for i in range(n):
        a = 2 * math.pi * arc * i / seg
        c, s = math.cos(a), math.sin(a)
        ring = []
        for j in range(sseg):
            b = 2 * math.pi * j / sseg
            ring.append(bm.verts.new(((R + r * math.cos(b)) * c, (R + r * math.cos(b)) * s, r * math.sin(b))))
        rings.append(ring)
    last = n if arc >= 1 else n - 1
    for i in range(last):
        a, b2 = rings[i], rings[(i + 1) % n]
        for j in range(sseg):
            bm.faces.new((a[j], a[(j + 1) % sseg], b2[(j + 1) % sseg], b2[j]))
    return _obj(name, bm, m, loc, rot, smooth=smooth)


def tube(name, pts, r, m, seg=8, r_end=None):
    """Tube le long d'une polyligne (racines, chaînes, arcs)."""
    pts = [Vector(p) for p in pts]
    bm = bmesh.new()
    rings = []
    for i, p in enumerate(pts):
        t = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        up = Vector((0, 0, 1)) if abs(t.z) < 0.9 else Vector((1, 0, 0))
        u = t.cross(up).normalized()
        v = t.cross(u).normalized()
        rr = r if r_end is None else r + (r_end - r) * i / (len(pts) - 1)
        rings.append([bm.verts.new(p + rr * (math.cos(2 * math.pi * j / seg) * u + math.sin(2 * math.pi * j / seg) * v))
                      for j in range(seg)])
    for a, b2 in zip(rings, rings[1:]):
        for j in range(seg):
            bm.faces.new((a[j], a[(j + 1) % seg], b2[(j + 1) % seg], b2[j]))
    return _obj(name, bm, m, (0, 0, 0), smooth=True)


def arc_pts(c, a0, a1, R, n=12, axis="x"):
    """Points d'un arc vertical (plan de la face avant d'un objet), centre c (Blender)."""
    out = []
    for i in range(n + 1):
        a = a0 + (a1 - a0) * i / n
        if axis == "x":
            out.append(Vector(c) + Vector((R * math.cos(a), 0, R * math.sin(a))))
        else:
            out.append(Vector(c) + Vector((0, R * math.cos(a), R * math.sin(a))))
    return out


def parent(objs, name, loc, yaw=0.0):
    """Regroupe des objets construits autour de l'origine sous un vide, puis place et oriente le groupe."""
    e = bpy.data.objects.new(name, None)
    bpy.context.scene.collection.objects.link(e)
    _reg(e)
    for o in objs:
        o.parent = e
    e.location = loc
    e.rotation_euler = (0, 0, yaw)
    return e


def yaw_to(src, dst):
    """Lacet pour qu'un groupe dont l'avant est +Y (Blender) regarde de `src` vers `dst` (coordonnées locales x, z)."""
    dx, dy = dst[0] - src[0], -(dst[1] - src[1])
    return math.atan2(dy, dx) - math.pi / 2


# ---------------------------------------------------------------- éléments communs
def rock(name, loc, r, m, sq=0.7, rot=None):
    return ico(name, r, loc, m, sub=1, scale=(1, rnd.uniform(0.8, 1.2), sq), jitter=0.22,
               rot=rot or (0, 0, rnd.uniform(0, 6.28)))


def tree(name, loc, h, m_trunk, m_leaf, kind="rond", r=None):
    x, y, z = loc
    r = r or h * 0.45
    objs = [cyl(name + "_tronc", h * 0.09, h * 0.6, (x, y, z), m_trunk, seg=7, r2=h * 0.06)]
    if kind == "sapin":
        for k in range(3):
            objs.append(cyl(name + f"_c{k}", r * (1 - k * 0.25), h * 0.38, (x, y, z + h * (0.3 + k * 0.22)), m_leaf, seg=8, r2=0.1))
    else:
        objs.append(ico(name + "_f", r, (x, y, z + h * 0.72), m_leaf, sub=2, scale=(1, 1, 0.82), jitter=0.12))
        for k in range(3):
            a = rnd.uniform(0, 6.28)
            objs.append(ico(name + f"_f{k}", r * 0.62, (x + math.cos(a) * r * 0.7, y + math.sin(a) * r * 0.7, z + h * 0.6),
                            m_leaf, sub=1, jitter=0.15))
    return objs


def bush(name, loc, r, m):
    x, y, z = loc
    return [ico(name + f"_{k}", r * rnd.uniform(0.6, 1.0), (x + rnd.uniform(-r, r) * 0.6, y + rnd.uniform(-r, r) * 0.6, z + r * 0.4),
                m, sub=1, jitter=0.15) for k in range(3)]


def flowers(cx, cz, rad, n, mats_, y=0.25):
    for k in range(n):
        a, d = rnd.uniform(0, 6.28), rad * math.sqrt(rnd.random())
        ico("fleur", rnd.uniform(0.35, 0.6), P(cx + math.cos(a) * d, y + 0.3, cz + math.sin(a) * d), rnd.choice(mats_), sub=1)


def path(points, width, m, y=0.12, step=1.6, sz=(0.9, 1.25), border=None):
    """Chemin de dalles irrégulières le long d'une polyligne en coordonnées locales (x, z)."""
    for (ax, az), (bx, bz) in zip(points, points[1:]):
        L = math.hypot(bx - ax, bz - az)
        n = max(1, int(L / step))
        for i in range(n + 1):
            t = i / n
            cx, cz = ax + (bx - ax) * t, az + (bz - az) * t
            nx, nz = -(bz - az) / L, (bx - ax) / L
            k = int(width / (step * 1.1)) + 1
            for j in range(k):
                off = (j - (k - 1) / 2) * step * 1.1 + rnd.uniform(-0.3, 0.3)
                s = rnd.uniform(*sz)
                cyl("dalle", s, 0.35, P(cx + nx * off + rnd.uniform(-0.3, 0.3), y, cz + nz * off + rnd.uniform(-0.3, 0.3)),
                    m, seg=rnd.choice((5, 6, 7)), rot=(0, 0, rnd.uniform(0, 6.28)))


def orb(loc, r, m):
    return uvs("orbe", r, loc, m, seg=14, rings=8)


def lantern(name, loc, m_post, m_glow, h=7.0):
    x, y, z = loc
    return [cyl(name + "_p", 0.25, h, (x, y, z), m_post, seg=6),
            box(name + "_b", (0.7, 0.7, 0.4), (x + 0.8, y, z + h - 0.2), m_post),
            cyl(name + "_l", 0.45, 1.1, (x + 1.2, y, z + h - 1.6), m_glow, seg=6, r2=0.3)]


def banner(name, loc, h, m_pole, m_cloth, m_trim, yaw=0.0):
    x, y, z = loc
    objs = [cyl(name + "_m", 0.25, h, (0, 0, 0), m_pole, seg=6),
            ico(name + "_pom", 0.5, (0, 0, h + 0.3), m_trim, sub=1),
            box(name + "_t", (3.2, 0.15, 5.5), (1.8, 0, h - 3.6), m_cloth),
            box(name + "_l", (3.4, 0.2, 0.35), (1.8, 0, h - 0.8), m_trim),
            box(name + "_q", (1.6, 0.16, 1.6), (1.8, 0, h - 6.3), m_cloth, rot=(0, math.pi / 4, 0))]
    return parent(objs, name, (x, y, z), yaw)


# ---------------------------------------------------------------- créatures existantes (dragon de référence V2, lézard)
def _fcurves(act):
    try:
        return list(act.fcurves)
    except AttributeError:
        return [fc for ly in act.layers for st in ly.strips for cb in st.channelbags for fc in cb.fcurves]


def creature(blend, action, frame, loc, yaw, scale):
    if not os.path.exists(blend):
        return None
    with bpy.data.libraries.load(blend) as (src, dst):
        dst.objects = [n for n in src.objects]
        dst.actions = list(src.actions)
    objs = [o for o in dst.objects if o]
    for o in objs:
        bpy.context.scene.collection.objects.link(o)
        _reg(o)
    global LAST_OBJS
    LAST_OBJS = objs
    arm = next(o for o in objs if o.type == "ARMATURE")
    if arm.animation_data:
        arm.animation_data.action = None
    arm.location, arm.rotation_euler, arm.scale = loc, (0, 0, yaw), (scale,) * 3
    act = next((a for a in dst.actions if a and a.name.split(".")[0] == action), None)
    if act:
        for fc in _fcurves(act):
            p = fc.data_path
            if '"' not in p:
                continue
            pb = arm.pose.bones.get(p.split('"')[1])
            prop = p.split(".")[-1]
            if pb is None:
                continue
            if prop == "rotation_quaternion":
                pb.rotation_mode = "QUATERNION"
            try:
                getattr(pb, prop)[fc.array_index] = fc.evaluate(frame)
            except Exception:
                pass
    return arm


def dragon_at(x, z, y, face_xz, scale=0.8, action="Repos", frame=0):
    """Dragon de référence posé en (x, y, z), tourné vers face_xz (son avant est -Y en Blender)."""
    yaw = yaw_to((x, z), face_xz) + math.pi
    return creature(DRAGON, action, frame, P(x, y, z), yaw, scale)


def lizard_at(x, z, face_xz, carry_mat=None):
    yaw = yaw_to((x, z), face_xz) + math.pi
    a = creature(LEZARD, "Transport", 6, P(x, 0.3, z), yaw, 2.2)
    if carry_mat:
        d = Vector((face_xz[0] - x, face_xz[1] - z)).normalized()
        orb(P(x + d.x * 1.6, 4.4, z + d.y * 1.6), 0.8, carry_mat)
    return a


# ---------------------------------------------------------------- sol, ciel, caméras, rendu
def ground(m_out, m_plot, shape="rond", plot_y=0.3, m_band=None):
    """Prairie du village + parcelle (forme organique ou rectangulaire) + bande libre devant."""
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, x_segments=48, y_segments=48, size=1)
    k = 180.0 / max(abs(v.co.x) for v in bm.verts)
    for v in bm.verts:
        v.co.x *= k
        v.co.y *= k
        d = max(abs(v.co.x), abs(v.co.y + 15))
        if d > 95:
            v.co.z = (d - 95) * 0.35 + rnd.uniform(0, 1.5)
    _obj("Prairie", bm, m_out, P(0, 0, -15))
    bm = bmesh.new()
    if shape == "rond":
        n = 40
        vs = []
        for i in range(n):
            a = 2 * math.pi * i / n
            # superellipse (carré très arrondi) dans 110 × 110
            c, s = math.cos(a), math.sin(a)
            ex = 4.0
            r = 1.0 / ((abs(c) ** ex + abs(s) ** ex) ** (1 / ex))
            rr = 54.5 * r + rnd.uniform(-1.2, 0.4)
            vs.append(bm.verts.new((c * rr, s * rr, -0.5)))
        bot = bm.faces.new(vs)
        ext = bmesh.ops.extrude_face_region(bm, geom=[bot])
        up = [e for e in ext["geom"] if isinstance(e, bmesh.types.BMVert)]
        bmesh.ops.translate(bm, verts=up, vec=(0, 0, plot_y + 0.5))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    else:
        bmesh.ops.create_cube(bm, size=1)
        bmesh.ops.scale(bm, vec=(110, 110, plot_y + 0.5), verts=bm.verts)
        bmesh.ops.translate(bm, verts=bm.verts, vec=(0, 0, (plot_y - 0.5) / 2))
    _obj("Parcelle", bm, m_plot, (0, 0, 0))
    if m_band:
        box("BandeLibre", (110, 33, 0.2), P(0, 0.05, -71.5), m_band)


def sky_and_sun(scene, warm=1.0, sky=(0.42, 0.66, 1.0)):
    w = bpy.data.worlds.new("Ciel")
    scene.world = w
    w.use_nodes = True
    nt = w.node_tree
    bg = next(n for n in nt.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value = (*sky, 1)
    bg.inputs[1].default_value = 0.85
    sun = bpy.data.objects.new("Soleil", bpy.data.lights.new("Soleil", "SUN"))
    scene.collection.objects.link(sun)
    sun.data.energy = 3.3
    sun.data.color = (1.0, 0.9 * warm + 0.1, 0.74 * warm + 0.26)
    sun.data.angle = math.radians(4)
    sun.rotation_euler = (math.radians(42), math.radians(10), math.radians(-40))
    fill = bpy.data.objects.new("Contre", bpy.data.lights.new("Contre", "SUN"))
    scene.collection.objects.link(fill)
    fill.data.energy = 1.2
    fill.data.color = (0.75, 0.82, 1.0)
    fill.data.use_shadow = False
    fill.rotation_euler = (math.radians(60), 0, math.radians(150))


def setup_render(scene, fast=False, outline=False):
    for eng in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
        try:
            scene.render.engine = eng
            break
        except TypeError:
            pass
    ee = scene.eevee
    ee.taa_render_samples = 12 if fast else 48
    for attr, val in (("use_shadows", True), ("shadow_ray_count", 1), ("shadow_step_count", 6), ("use_raytracing", False),
                      ("use_gtao", True), ("gtao_distance", 2.0)):
        if hasattr(ee, attr):
            try:
                setattr(ee, attr, val)
            except Exception:
                pass
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    scene.view_settings.exposure = -0.15
    scene.render.film_transparent = False
    scene.render.use_freestyle = outline
    if outline:
        scene.render.line_thickness_mode = "ABSOLUTE"
        scene.render.line_thickness = 1.3
        vl = scene.view_layers[0]
        ls = vl.freestyle_settings.linesets[0] if vl.freestyle_settings.linesets else vl.freestyle_settings.linesets.new("L")
        ls.select_by_visibility = True
        ls.select_silhouette = True
        ls.select_border = True
        ls.select_crease = False
        ls.linestyle.color = (0.1, 0.04, 0.02)
        ls.linestyle.thickness = 1.4
    # halo des matières lumineuses (compositeur)
    scene.use_nodes = True
    nt = scene.node_tree
    for n in list(nt.nodes):
        nt.nodes.remove(n)
    rl = nt.nodes.new("CompositorNodeRLayers")
    gl = nt.nodes.new("CompositorNodeGlare")
    try:
        gl.glare_type = "BLOOM"
    except TypeError:
        gl.glare_type = "FOG_GLOW"
    for attr, val in (("threshold", 1.2), ("size", 7), ("mix", -0.55)):
        if hasattr(gl, attr):
            try:
                setattr(gl, attr, val)
            except Exception:
                pass
    for key, val in (("Threshold", 1.2), ("Strength", 0.45), ("Size", 0.5)):
        if key in gl.inputs:
            try:
                gl.inputs[key].default_value = val
            except Exception:
                pass
    co = nt.nodes.new("CompositorNodeComposite")
    nt.links.new(rl.outputs["Image"], gl.inputs["Image"])
    nt.links.new(gl.outputs["Image"], co.inputs["Image"])


def cam_persp(scene, loc, target, lens=26):
    cam = scene.camera
    if not cam:
        cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
        scene.collection.objects.link(cam)
        scene.camera = cam
    cam.data.type = "PERSP"
    cam.data.lens = lens
    cam.data.clip_end = 2000
    cam.location = Vector(loc)
    cam.rotation_euler = (Vector(target) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()


# Vue de dessus : orthographique, centrée sur (0, -16) local, 164 studs de côté (parcelle + bande libre + marges).
TOP_CENTER = (0.0, -16.0)
TOP_SIZE = 164.0


def cam_top(scene):
    cam = scene.camera
    if not cam:
        cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
        scene.collection.objects.link(cam)
        scene.camera = cam
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = TOP_SIZE
    cam.data.clip_end = 2000
    cam.location = P(TOP_CENTER[0], 300, TOP_CENTER[1])
    cam.rotation_euler = (0, 0, math.pi)  # entrée en bas de l'image, fond de la base en haut


def render(scene, path, res):
    scene.render.resolution_x, scene.render.resolution_y = res
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "JPEG"
    scene.render.image_settings.quality = 90
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    print("[bases_v4] rendu :", path)


def write_plan(path, concept, slots, items):
    """Positions locales (x, z) des éléments, lues par plans_annotes.py pour légender les vues de dessus."""
    with open(path, "w", encoding="utf-8") as f:
        json.dump({"concept": concept, "emplacements": slots, "centre": TOP_CENTER, "cote": TOP_SIZE,
                   "elements": items}, f, ensure_ascii=False, indent=1)


def standard_renders(scene, concept, slots, out, fast, items, cam34, target34):
    """Vue 3/4 (1600 × 900) + vue de dessus (1000 × 1000) + plan JSON."""
    base = os.path.join(out, f"{concept}_{slots}")
    write_plan(base + "_plan.json", concept, slots, items)
    setup_render(scene, fast, outline=False)
    cam_top(scene)
    render(scene, base + "_dessus.jpg", (500, 500) if fast else (1000, 1000))
    cam_persp(scene, cam34, target34, 27)
    render(scene, base + "_34.jpg", (800, 450) if fast else (1600, 900))


# ================================================================ V4 : échelle réelle, déblocage progressif, vol, vues joueur
# Dragon de référence Braisillon.blend mesuré à l'échelle 1 : 16,05 de long (museau-queue), 7,8 de haut, 7,2 de large.
DRAGON_LEN = 16.05
# Longueur hors tout proposée par taille (studs). PROVISOIRE : aujourd'hui le jeu n'agrandit PAS les dragons selon la
# taille (Catalog.Sizes n'a que powerMult/poids) ; tous sont à ≈ 12 (« dragon de production ≈ 12 », GameConfig).
TAILLES = {"Petit": 10.0, "Moyen": 12.0, "DemiGrand": 13.5, "Grand": 15.0, "Gros": 18.0}


def dscale(taille):
    return TAILLES[taille] / DRAGON_LEN


def dragon(x, z, y, face_xz, taille="Moyen", action="Repos", frame=0):
    """Dragon à sa taille de jeu ; l'origine est entre les pattes, la tête dépasse de 5,6 × s vers l'avant, la queue de 10,4 × s."""
    return dragon_at(x, z, y, face_xz, dscale(taille), action, frame)


def dragon_vol(pt, tangent, taille="Moyen", frame=8):
    """Dragon en vol (action « Vol ») au point Blender `pt`, orienté selon la tangente Blender."""
    yaw = math.atan2(tangent.x, -tangent.y)
    arm = creature(DRAGON, "Vol", frame, pt, yaw, dscale(taille))
    if arm:
        h = Vector((tangent.x, tangent.y, 0)).length
        arm.rotation_euler = (math.atan2(tangent.z, h) * 0.6, 0, yaw)
    return arm


def r15(x, z, face, y=0.3, shirt=(0.12, 0.42, 0.95), pants=(0.16, 0.16, 0.24), name="PersonnageR15"):
    """Silhouette d'un personnage Roblox R15 standard : 5,25 studs de haut (jambes 2, torse 2, tête 1,2), 4 de large bras compris."""
    m_sk = mat("PeauR15", (1.0, 0.8, 0.22), 0.6)
    m_sh = mat("ChemiseR15_%d" % int(shirt[0] * 100), shirt, 0.7)
    m_pa = mat("PantalonR15", pants, 0.7)
    m_ey = mat("YeuxR15", (0.03, 0.03, 0.05), 0.4)
    o = []
    for s in (-1, 1):
        o.append(box("jambe", (0.95, 1.0, 2.0), (s * 0.5, 0, 1.0), m_pa, bev=0.06))
        o.append(box("bras", (0.95, 1.0, 1.0), (s * 1.5, 0, 3.45), m_sh, bev=0.06))
        o.append(box("avantbras", (0.9, 0.95, 1.0), (s * 1.5, 0, 2.45), m_sk, bev=0.06))
        o.append(box("oeil", (0.18, 0.06, 0.32), (s * 0.24, 0.61, 4.7), m_ey))
    o.append(box("torse", (2.0, 1.0, 2.0), (0, 0, 3.0), m_sh, bev=0.08))
    o.append(box("tete", (1.2, 1.2, 1.2), (0, 0, 4.62), m_sk, bev=0.28))
    o.append(box("sourire", (0.5, 0.06, 0.08), (0, 0.61, 4.38), m_ey))
    return parent(o, name, P(x, y, z), yaw_to((x, z), face))


def label3d(txt, x, y, z, size, m, face_xz):
    """Texte 3D debout (numéro d'habitat), tourné vers le point local face_xz."""
    cu = bpy.data.curves.new("Texte", "FONT")
    cu.body = txt
    cu.size = size
    cu.align_x = "CENTER"
    cu.align_y = "CENTER"
    cu.extrude = size * 0.08
    o = bpy.data.objects.new("Texte", cu)
    bpy.context.scene.collection.objects.link(o)
    cu.materials.append(m)
    o.location = P(x, y, z)
    f = P(face_xz[0], 0, face_xz[1]) - P(x, 0, z)
    o.rotation_euler = (math.pi / 2, 0, math.atan2(f.y, f.x) + math.pi / 2)
    _reg(o)
    return o


def plaque(x, y, z, num, face_xz, m_board, m_txt, m_lock=None, size=2.2):
    """Écusson numéroté devant un habitat ; cadenas doré s'il est fermé."""
    f = Vector((face_xz[0] - x, face_xz[1] - z)).normalized()
    yaw = yaw_to((x, z), face_xz)
    o = [cyl("poteau", 0.22, y + size * 0.3, (0, 0, -y), m_board, seg=6),
         cyl("ecusson", size * 0.75, 0.3, (0, 0.2, size * 0.55), m_board, seg=6, rot=(math.pi / 2, 0, 0))]
    if m_lock:
        o.append(box("cadenas", (size * 0.55, 0.3, size * 0.42), (0, 0.55, -size * 0.25), m_lock, bev=0.06))
        o.append(torus("anse", size * 0.18, 0.08, (0, 0.55, -size * 0.02), m_lock, rot=(math.pi / 2, 0, 0), seg=12, sseg=4, arc=0.5))
    parent(o, "Plaque", P(x, y, z), yaw)
    label3d(str(num), x + f.x * 0.55, y + size * 0.55, z + f.y * 0.55, size * 0.9, m_txt, face_xz)


def bez(A, C, Bp, t):
    return A * (1 - t) ** 2 + C * 2 * (1 - t) * t + Bp * t * t


def flight_path(a_xz, a_y, b_xz, b_y, apex, m, side=0.0, n=34, r=0.3):
    """Chemin de vol courbe (Bézier) de l'habitat au collecteur : pointillés lumineux. Renvoie (A, C, B)."""
    A, Bp = P(a_xz[0], a_y, a_xz[1]), P(b_xz[0], b_y, b_xz[1])
    d = Bp - A
    lat = Vector((-d.y, d.x, 0)).normalized() * side
    C = (A + Bp) / 2 + lat + Vector((0, 0, apex))
    for i in range(1, n):
        if i % 2:
            continue
        uvs("trace", r, bez(A, C, Bp, i / n), m, seg=8, rings=5)
    return A, C, Bp


def orb_pile(x, z, y, n, mats_, r=0.7):
    """Réserve d'orbes accumulées près de l'habitat (le dragon les apporte au collecteur de temps en temps)."""
    for k in range(n):
        a = k * 2.4
        d = 0.3 + 0.55 * math.sqrt(k)
        orb(P(x + math.cos(a) * d, y + r + (k // 5) * r * 1.2, z + math.sin(a) * d), r, mats_[k % len(mats_)])


def cam_player(scene, char_xz, face_xz, y0=0.3, back=12.0, up=4.0, fov=70):
    """Caméra Roblox par défaut : derrière le personnage (12 studs), 4 au-dessus de la tête, visée sur la tête, FOV 70° vertical."""
    cam = scene.camera
    if not cam:
        cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
        scene.collection.objects.link(cam)
        scene.camera = cam
    d = Vector((face_xz[0] - char_xz[0], face_xz[1] - char_xz[1])).normalized()
    head = P(char_xz[0], y0 + 4.6, char_xz[1])
    loc = P(char_xz[0] - d.x * back, y0 + 4.6 + up, char_xz[1] - d.y * back)
    cam.data.type = "PERSP"
    cam.data.sensor_fit = "VERTICAL"
    cam.data.angle_y = math.radians(fov)
    cam.data.clip_start = 0.3
    cam.data.clip_end = 2000
    cam.location = loc
    cam.rotation_euler = (head - loc).to_track_quat("-Z", "Y").to_euler()


def cam_free(scene, loc, target, lens=27):
    cam_persp(scene, loc, target, lens)
    scene.camera.data.sensor_fit = "AUTO"
    scene.camera.data.lens = lens


def toise(x, z, face_xz, h=20, m1=None, m2=None, m_txt=None):
    """Règle graduée tous les 5 studs (planche d'échelle)."""
    o = []
    for k in range(int(h / 5)):
        o.append(box("seg", (0.6, 0.6, 5.0), (0, 0, 2.5 + 5 * k), m1 if k % 2 == 0 else m2))
    parent(o, "Toise", P(x, 0.3, z), yaw_to((x, z), face_xz))
    if m_txt:
        f = Vector((face_xz[0] - x, face_xz[1] - z)).normalized()
        for k in range(1, int(h / 5) + 1):
            label3d(str(5 * k), x + f.y * 1.6 + f.x * 0.4, 0.3 + 5 * k - 0.4, z - f.x * 1.6 + f.y * 0.4, 1.1, m_txt, face_xz)


def config(n, nmax=8):
    """Configuration n emplacements débloqués : habitats 1..n ouverts (dragon, orbes, feux), n+1..8 fermés."""
    for k in range(1, nmax + 1):
        show(f"ferme{k}", k > n)
        show(f"ouvert{k}", k <= n)
        show(f"dr{k}", k <= n)


def write_plan4(path, concept, data):
    with open(path, "w", encoding="utf-8") as f:
        json.dump(dict(concept=concept, centre=TOP_CENTER, cote=TOP_SIZE, **data), f, ensure_ascii=False, indent=1)


def render_v4(scene, concept, out, fast, views):
    """views : dicts {nom, n (emplacements débloqués), cam (fonction), vis (groupes optionnels montrés), cache, res}."""
    setup_render(scene, fast, outline=False)
    extras = [g for g in GROUPS if g.startswith(("perso", "echelle", "vol"))]
    caches = {g for v in views for g in v.get("cache", ())}
    for v in views:
        for g in caches:
            show(g, True)
        config(v["n"])
        for g in extras:
            show(g, g in v.get("vis", ()))
        for g in v.get("cache", ()):
            show(g, False)
        v["cam"](scene)
        rx, ry = v.get("res", (1600, 900))
        render(scene, os.path.join(out, f"{concept}_{v['nom']}.jpg"), (rx // 2, ry // 2) if fast else (rx, ry))


def lamp(x, y, z, energy=400, color=(1.0, 0.65, 0.3), radius=1.0):
    """Lumière ponctuelle (éclaire l'intérieur des habitats ouverts)."""
    L = bpy.data.lights.new("Lampe", "POINT")
    L.energy = energy
    L.color = color
    L.shadow_soft_size = radius
    o = bpy.data.objects.new("Lampe", L)
    bpy.context.scene.collection.objects.link(o)
    o.location = P(x, y, z)
    _reg(o)
    return o


def frame_hab(cx, cz, face):
    """Repère d'un habitat : renvoie (f, l) = avant et côté (coordonnées locales x, z) et une fonction W(av, cote) -> (x, z)."""
    f = Vector((face[0] - cx, face[1] - cz)).normalized()
    l = Vector((-f.y, f.x))
    return f, l, (lambda av, co: (cx + f.x * av + l.x * co, cz + f.y * av + l.y * co))


def echelle(T, cam_xz, M, dist=None, lens=21):
    """Planche d'échelle : personnage R15 + dragons Petit/Moyen/Grand/Gros alignés perpendiculairement à la caméra,
    en 3/4, avec une toise graduée tous les 5 studs et leur longueur écrite au-dessus. Renvoie (caméra, cible), objectif."""
    u = Vector((cam_xz[0] - T[0], cam_xz[1] - T[1]))
    dist = dist or u.length
    u.normalize()
    v = Vector((-u.y, u.x))
    camp = (T[0] + u.x * dist, T[1] + u.y * dist)
    row = [("perso", -21.0), ("Petit", -14.0), ("Moyen", -4.0), ("Grand", 8.0), ("Gros", 22.0)]
    with grp("echelle"):
        for nom, s in row:
            x, z = T[0] + v.x * s, T[1] + v.y * s
            if nom == "perso":
                r15(x, z, camp)
                toise(x - v.x * 3.0 - u.x * 0.5, z - v.y * 3.0 - u.y * 0.5, camp, 20, M["regle1"], M["regle2"], M["txt"])
                continue
            # tête tournée à 55° de la caméra (3/4) : on voit la hauteur ET la longueur
            a = math.atan2(u.y, u.x) + math.radians(-60)
            fx, fz = x + math.cos(a) * 10, z + math.sin(a) * 10
            dragon(x, z, 0.3, (fx, fz), nom, "Repos", 4)
            h = TAILLES[nom] / DRAGON_LEN * 7.8
            label3d(f"{nom} : {TAILLES[nom]:g}", x, h + 3.2, z, 1.5, M["txt"], camp)
    return (P(camp[0], 7.0, camp[1]), P(T[0], 4.5, T[1])), lens


FRAMES = {}


def poser_habitats(HABS, OM, plan, m_panier, m_plaque, m_txt, m_lock, lamp_e=900, panier=True, plaque_co=-6.5):
    """Construit et place les 8 habitats. HABS : (n, x, z, point visé, constructeur, taille, nom).
    Un constructeur renvoie (objets autour de l'origine, avant = +Y), distance de l'ouverture, hauteur du sol du dragon."""
    FRONT = {}
    for num, x, z, face, fn, taille, nom in HABS:
        with grp(f"hab{num}"):
            objs, avant, ydr = fn(num)
        parent(objs, f"Habitat{num}", P(x, 0.3, z), yaw_to((x, z), face))
        f, l, Wp = frame_hab(x, z, face)
        dx, dz = Wp(avant - 3.0, 0)
        with grp(f"dr{num}"):
            dragon(dx, dz, ydr + 0.3, (dx + f.x * 10, dz + f.y * 10), taille, "Repos", (num * 7) % 30)
        with grp(f"ouvert{num}"):
            if ydr < 3:
                ox, oz = Wp(avant + 1.5, 5.0)
                if panier:
                    cyl("panier", 1.6, 0.8, P(ox, 0.3, oz), m_panier, seg=8, r2=1.9)
                orb_pile(ox, oz, 1.0 if panier else 0.3, 7, OM, 0.6)
            else:
                px, pz = Wp(avant - 5.5, 4.2)
                orb_pile(px, pz, ydr + 0.3, 6, OM, 0.6)
            lx, lz = Wp(avant - 5, 0)
            lamp(lx, ydr + 6, lz, lamp_e if ydr < 3 else lamp_e / 3)
        sx, sz = Wp(avant + 3.5, plaque_co)
        with grp(f"ferme{num}"):
            plaque(sx, 3.2, sz, num, Wp(avant + 30, plaque_co), m_plaque, m_txt, m_lock)
        with grp(f"ouvert{num}"):
            plaque(sx, 3.2, sz, num, Wp(avant + 30, plaque_co), m_plaque, m_txt)
        FRONT[num] = (Wp(avant, 0), ydr)
        FRAMES[num] = (f, l)
        plan["habitats"].append(dict(n=num, x=x, z=z, nom=nom, taille=taille, hauteur=ydr))
    return FRONT


def allees(FRONT, C, rC, m, w=2.5):
    for num, ((fx, fz), ydr) in FRONT.items():
        d = Vector((fx - C[0], fz - C[1]))
        d.normalize()
        path([(C[0] + d.x * rC, C[1] + d.y * rC), (fx - d.x * 2, fz - d.y * 2)], w, m)


def vols(FRONT, C, top_y, m_trace, k_vol, taille, OM, side=8.0, apex=8.0, t=0.5, frame=8):
    """Chemin de vol courbe de chaque habitat vers le collecteur (groupe vol<k>) + dragon en vol sur celui de k_vol."""
    for num, ((fx, fz), ydr) in FRONT.items():
        with grp(f"vol{num}"):
            flight_path((fx, fz), ydr + 5, C, top_y, apex, m_trace, side=side if num % 2 else -side)
    (fx, fz), ydr = FRONT[k_vol]
    A = P(fx, ydr + 5, fz)
    Bp = P(C[0], top_y, C[1])
    d = Bp - A
    s_ = side if k_vol % 2 else -side
    Cc = (A + Bp) / 2 + Vector((-d.y, d.x, 0)).normalized() * s_ + Vector((0, 0, apex))
    pt = bez(A, Cc, Bp, t)
    tg = (bez(A, Cc, Bp, t + 0.02) - bez(A, Cc, Bp, t - 0.02)).normalized()
    with grp("voleur"):
        dragon_vol(pt, tg, taille, frame)
        orb(pt + Vector((0, 0, -2.4)), 0.9, OM[0])
        orb(pt + Vector((0.9, 0.3, -2.8)), 0.8, OM[1])
    return pt


def vues_standard(concept, OUT, FAST, FRONT, cam34, perso_hab, k_vol, cam_vol, ech, extra=()):
    """Vues V4 : dessus 2/4/6/8, aérienne 3/4 (6), joueur (arrivée + 2 habitats), vol, échelle."""
    with grp("perso_arrivee"):
        r15(0, -66, (0, 0))
    hv = []
    for k, (av, co) in perso_hab:  # personnage à `av` devant l'ouverture, décalé de `co` (côté opposé aux orbes)
        (hx, hz), ydr = FRONT[k]
        f, l = FRAMES[k]
        cx, cz = hx + f.x * av + l.x * co, hz + f.y * av + l.y * co
        with grp(f"perso_hab{k}"):
            r15(cx, cz, (hx, hz))
        hv.append(dict(nom=f"joueur_habitat{k}", n=6, vis=[f"perso_hab{k}"],
                       cam=(lambda a, b: (lambda sc: cam_player(sc, a, b)))((cx, cz), (hx, hz))))
    views = [dict(nom=f"dessus_{n}", n=n, cam=cam_top, res=(1000, 1000), cache=["canopee"]) for n in (2, 4, 6, 8)]
    views += [dict(nom="aerien_6", n=6, cam=lambda sc: cam_free(sc, cam34[0], cam34[1], cam34[2])),
              dict(nom="joueur_arrivee", n=6, cam=lambda sc: cam_player(sc, (0, -66), (0, 0)), vis=["perso_arrivee"])]
    views += hv
    views += [dict(nom="vol", n=6, cam=lambda sc: cam_free(sc, cam_vol[0], cam_vol[1], cam_vol[2]),
                   vis=[f"vol{k_vol}", "voleur"], cache=[f"dr{k_vol}", "lezard"]),
              dict(nom="echelle", n=ech["n"], cam=lambda sc: cam_free(sc, ech["cam"][0], ech["cam"][1], ech["lens"]),
                   vis=["echelle"], cache=ech["cache"])]
    views += list(extra)
    only = os.environ.get("VUES")
    if only:
        views = [v for v in views if v["nom"] in only.split(",")]
    render_v4(bpy.context.scene, concept, OUT, FAST, views)
