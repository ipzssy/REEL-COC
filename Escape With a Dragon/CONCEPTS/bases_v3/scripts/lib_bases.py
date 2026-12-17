# Bibliothèque commune des concepts de bases V3 (Escape With a Dragon) — CONCEPTS SEULEMENT, rien n'est exporté vers Roblox.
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
    print("[bases_v3] rendu :", path)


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
