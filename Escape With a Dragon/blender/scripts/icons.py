# Icônes originales de l'interface (remplacent les emojis) : rendus 3D style jeu mobile, contour noir épais
# (Freestyle), fond transparent, 512 px. À importer dans Roblox (Asset Manager) puis reporter les ids dans
# src/ReplicatedStorage/Shared/Config/Icons.luau.  Usage : python icons.py <dossier_sortie>
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy, bmesh
from mathutils import Vector
import lib_creature as L

ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]  # blender -b -P icons.py -- <dossier> [noms]
OUT = os.path.abspath(ARGS[0]) if ARGS else "icons"
os.makedirs(OUT, exist_ok=True)
HERE = os.path.dirname(os.path.abspath(__file__))
V = Vector

def mat(name, col, rough=0.35, metal=0.0, emit=None, es=0.0):
    return L.principled(name, col, rough=rough, metal=metal, emit=emit, emit_strength=es)

def setup():
    scene = L.reset()
    L.studio(scene, sky=(0.8, 0.85, 1.0), strength=0.45)
    scene.render.film_transparent = True
    scene.cycles.samples = 48
    scene.render.use_freestyle = False  # contour ajouté ensuite depuis l'alpha (outline_png)
    scene.render.line_thickness_mode = "ABSOLUTE"
    scene.render.line_thickness = 7.0
    ls = scene.view_layers[0].freestyle_settings.linesets[0]
    ls.select_by_visibility = True
    ls.select_silhouette = True
    ls.select_border = True
    ls.select_crease = False
    if ls.linestyle is None:
        ls.linestyle = bpy.data.linestyles.new("Contour")
    ls.linestyle.color = (0.08, 0.05, 0.15)
    ls.linestyle.thickness = 7.0
    return scene

def cyl(r, d, loc, m, verts=48, rot=(0, 0, 0), r2=None):
    if r2 is None:
        bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r, depth=d, location=loc, rotation=rot)
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=verts, radius1=r, radius2=r2, depth=d, location=loc, rotation=rot)
    o = bpy.context.active_object
    o.data.materials.append(m)
    bev = o.modifiers.new("b", "BEVEL"); bev.width = min(0.08, d * 0.2); bev.segments = 3
    for p in o.data.polygons:
        p.use_smooth = True
    return o

def cube(size, loc, m, rot=(0, 0, 0), bevel=0.12):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc, rotation=rot)
    o = bpy.context.active_object
    o.scale = size
    L.bake_transform(o)
    b = o.modifiers.new("b", "BEVEL"); b.width = bevel; b.segments = 4
    o.data.materials.append(m)
    for p in o.data.polygons:
        p.use_smooth = True
    return o

def sphere(loc, s, m):
    return L.uv_sphere("S", loc, s if isinstance(s, tuple) else (s, s, s), m, 32, 18)

GOLD = lambda: mat("Or", (1.0, 0.68, 0.12), 0.25, 1.0)

def i_coin():
    g = GOLD()
    cyl(1.0, 0.25, (0, 0, 0), g, rot=(math.pi / 2, 0, 0))
    cyl(0.78, 0.3, (0, 0, 0), mat("OrClair", (1.0, 0.82, 0.3), 0.3, 1.0), rot=(math.pi / 2, 0, 0))
    # étoile en relief
    pts = []
    for k in range(10):
        a = k / 10 * math.pi * 2 + math.pi / 2
        r = 0.5 if k % 2 == 0 else 0.22
        pts.append((math.cos(a) * r, math.sin(a) * r))
    bm = bmesh.new()
    vs = [bm.verts.new((x, -0.17, y)) for x, y in pts]
    f = bm.faces.new(vs)
    bmesh.ops.extrude_face_region(bm, geom=[f])
    me = bpy.data.meshes.new("Etoile"); bm.to_mesh(me); bm.free()
    o = L.link(bpy.data.objects.new("Etoile", me))
    for v in o.data.vertices:
        if abs(v.co.y + 0.17) < 1e-4:
            continue
    o.data.materials.append(g)
    return (0, -4, 1.0), (0, 0, 0), 30

def i_egg():
    sphere((0, 0, 0), (0.78, 0.78, 1.0), mat("Coquille", (0.55, 0.85, 0.45), 0.35))
    sp = mat("Tache", (0.2, 0.55, 0.15), 0.4)
    for k, (a, z, r) in enumerate(((0.3, 0.3, 0.16), (1.2, -0.2, 0.2), (-0.6, 0.55, 0.12), (-1.1, -0.35, 0.15), (0.0, -0.6, 0.13))):
        sphere((math.sin(a) * 0.72, -math.cos(a) * 0.72, z), (r * 1.3, r * 0.35, r * 1.3), sp)
    return (0, -4.2, 0.8), (0, 0, 0.05), 32

def i_orb():
    sphere((0, 0, 0), 0.85, mat("Orbe", (0.1, 0.6, 1.0), 0.1, 0, (0.05, 0.45, 1.0), 0.9))
    sphere((-0.3, -0.55, 0.35), 0.18, mat("Reflet", (1, 1, 1), 0.1, 0, (1, 1, 1), 4))
    return (0, -4, 0.6), (0, 0, 0), 32

def i_upgrade():
    m = mat("Vert", (0.2, 0.8, 0.2), 0.35)
    shape = [(-0.3, -1.0), (0.3, -1.0), (0.3, 0.0), (0.8, 0.0), (0.0, 1.0), (-0.8, 0.0), (-0.3, 0.0)]
    bm = bmesh.new()
    f = bm.faces.new([bm.verts.new((x, 0.2, z)) for x, z in shape])
    r = bmesh.ops.extrude_face_region(bm, geom=[f])
    for v in [e for e in r["geom"] if isinstance(e, bmesh.types.BMVert)]:
        v.co.y -= 0.4
    me = bpy.data.meshes.new("Fleche"); bm.to_mesh(me); bm.free()
    o = L.link(bpy.data.objects.new("Fleche", me))
    b = o.modifiers.new("b", "BEVEL"); b.width = 0.08; b.segments = 3
    o.data.materials.append(m)
    return (1.0, -4, 0.6), (0, 0, 0), 32

def i_rebirth():
    m = mat("Violet", (0.6, 0.3, 1.0), 0.3, 0, (0.4, 0.15, 0.9), 0.6)
    for half in (0, 1):
        pts = [V((math.cos(a) * 0.75, 0, math.sin(a) * 0.75)) for a in [half * math.pi + 0.35 + t / 10 * (math.pi - 0.9) for t in range(11)]]
        L.chain(pts, [0.17] * 11, "Arc", m, 2)
        tip = pts[-1]
        tang = (pts[-1] - pts[-2]).normalized()
        L.cone("Pointe", tuple(tip - tang * 0.05), tuple(tip + tang * 0.45), 0.36, m, 24)
    return (0, -4.2, 0.3), (0, 0, 0), 30

def i_book():
    cube((1.3, 0.35, 1.6), (0, 0, 0), mat("Cuir", (0.55, 0.15, 0.6), 0.5))
    cube((1.2, 0.3, 1.5), (0.07, 0, 0), mat("Pages", (1, 0.96, 0.85), 0.6), bevel=0.05)
    g = GOLD()
    for x in (-0.55, 0.55):
        for z in (-0.7, 0.7):
            cube((0.25, 0.4, 0.25), (x, 0, z), g, bevel=0.06)
    sphere((0, -0.2, 0.05), (0.3, 0.1, 0.3), mat("Gemme", (0.2, 0.9, 1.0), 0.05, 0, (0.1, 0.6, 1), 1.5))
    return (1.4, -3.6, 1.0), (0, 0, 0), 30

def i_gear():
    m = mat("Acier", (0.62, 0.66, 0.75), 0.3, 0.9)
    cyl(0.75, 0.35, (0, 0, 0), m, rot=(math.pi / 2, 0, 0))
    for k in range(8):
        a = k / 8 * math.pi * 2
        cube((0.32, 0.33, 0.34), (math.cos(a) * 0.85, 0, math.sin(a) * 0.85), m, rot=(0, -a, 0), bevel=0.06)
    cyl(0.28, 0.5, (0, 0, 0), mat("Trou", (0.15, 0.15, 0.22), 0.6), rot=(math.pi / 2, 0, 0))
    return (0.8, -4, 0.9), (0, 0, 0), 30

def i_stats():
    for k, (h, c) in enumerate(((0.8, (0.3, 0.75, 1.0)), (1.3, (1.0, 0.75, 0.2)), (1.9, (0.4, 0.9, 0.4)))):
        cube((0.45, 0.45, h), ((k - 1) * 0.6, 0, -0.9 + h / 2), mat("Barre", c, 0.35), bevel=0.08)
    return (1.4, -4, 0.8), (0, 0, 0.0), 30

def i_backpack():
    m = mat("Toile", (0.85, 0.45, 0.15), 0.6)
    cube((1.3, 0.8, 1.5), (0, 0, -0.1), m, bevel=0.3)
    cube((1.34, 0.85, 0.6), (0, -0.05, 0.55), mat("Rabat", (0.65, 0.3, 0.1), 0.6), bevel=0.25)
    cube((0.8, 0.25, 0.6), (0, -0.45, -0.35), mat("Poche", (0.7, 0.35, 0.12), 0.6), bevel=0.12)
    cube((0.2, 0.08, 0.2), (0, -0.48, 0.3), GOLD(), bevel=0.04)
    pts = [V((math.cos(a) * 0.4, 0.1, 0.8 + math.sin(a) * 0.3)) for a in [t / 8 * math.pi for t in range(9)]]
    L.chain(pts, [0.07] * 9, "Poignee", mat("Sangle", (0.45, 0.2, 0.07), 0.6), 1)
    return (1.4, -4, 0.8), (0, 0, 0), 32

def i_sun():
    m = mat("Soleil", (1.0, 0.8, 0.15), 0.3, 0, (1.0, 0.6, 0.05), 1.2)
    sphere((0, 0, 0), 0.6, m)
    for k in range(10):
        a = k / 10 * math.pi * 2
        d = V((math.cos(a), 0, math.sin(a)))
        L.cone("Rayon", tuple(d * 0.72), tuple(d * 1.15), 0.16, m, 16)
    return (0, -4, 0), (0, 0, 0), 32

def i_moon():
    m = mat("Lune", (1.0, 0.85, 0.3), 0.4, 0, (0.7, 0.5, 0.1), 0.5)
    pts, rs = [], []
    for k in range(13):
        t = k / 12
        a = math.radians(-130 + 260 * t)
        pts.append(V((math.cos(a + math.pi) * 0.85 + 0.15, 0, math.sin(a) * 0.85)))
        rs.append(0.05 + 0.33 * math.sin(t * math.pi))
    L.chain(pts, rs, "Croissant", m, 2)
    sphere((0.75, -0.2, 0.55), 0.1, mat("Etoile", (1, 1, 0.8), 0.3, 0, (1, 0.9, 0.5), 2))
    return (0, -4, 0), (0, 0, 0), 32

def i_home():
    cube((1.3, 1.1, 0.9), (0, 0, -0.4), mat("Mur", (1.0, 0.92, 0.75), 0.6), bevel=0.06)
    cyl(1.15, 0.85, (0, 0, 0.45), mat("Toit", (0.85, 0.2, 0.2), 0.5), verts=4, r2=0.0, rot=(0, 0, math.pi / 4))
    cube((0.35, 0.1, 0.55), (0, -0.56, -0.57), mat("Porte", (0.5, 0.28, 0.12), 0.6), bevel=0.04)
    cube((0.28, 0.08, 0.28), (0.4, -0.56, -0.3), mat("Fenetre", (0.4, 0.8, 1.0), 0.1, 0, (0.3, 0.6, 1), 0.5), bevel=0.03)
    return (1.6, -4, 1.2), (0, 0, -0.05), 30

def i_wild():
    m = mat("Sapin", (0.15, 0.6, 0.25), 0.6)
    for k, (r, z) in enumerate(((0.95, -0.35), (0.75, 0.2), (0.52, 0.7))):
        cyl(r, 0.75, (0, 0, z), m, verts=24, r2=0.05)
    cyl(0.18, 0.5, (0, 0, -0.95), mat("Tronc", (0.45, 0.25, 0.1), 0.7), verts=12)
    return (1.2, -4, 0.6), (0, 0, 0), 30

def i_dice():
    cube((1.2, 1.2, 1.2), (0, 0, 0), mat("De", (1, 1, 1), 0.3), bevel=0.22)
    pip = mat("Point", (0.75, 0.2, 0.9), 0.4)
    for x, z in ((-0.3, 0.3), (0, 0), (0.3, -0.3)):
        sphere((x, -0.6, z), (0.11, 0.05, 0.11), pip)
    for x, y in ((-0.3, -0.3), (0.3, 0.3), (-0.3, 0.3), (0.3, -0.3)):
        sphere((x, y, 0.6), (0.11, 0.11, 0.05), pip)
    return (1.6, -3.4, 1.8), (0, 0, 0), 32

def i_strength():
    m = mat("Haltere", (0.35, 0.35, 0.45), 0.3, 0.9)
    cyl(0.12, 2.0, (0, 0, 0), m, rot=(0, math.pi / 2, 0))
    r = mat("Poids", (0.9, 0.25, 0.25), 0.4)
    for x in (-0.75, 0.75):
        cyl(0.55, 0.32, (x, 0, 0), r, rot=(0, math.pi / 2, 0))
        cyl(0.42, 0.22, (x * 1.32, 0, 0), r, rot=(0, math.pi / 2, 0))
    return (0.8, -4, 1.6), (0, 0, 0), 32

def i_speed():
    m = mat("Eclair", (1.0, 0.85, 0.1), 0.3, 0, (1.0, 0.6, 0.0), 0.8)
    shape = [(0.15, 1.1), (-0.55, -0.05), (-0.05, -0.05), (-0.25, -1.1), (0.55, 0.15), (0.05, 0.15), (0.3, 1.1)]
    bm = bmesh.new()
    f = bm.faces.new([bm.verts.new((x, 0.15, z)) for x, z in shape])
    r = bmesh.ops.extrude_face_region(bm, geom=[f])
    for v in [e for e in r["geom"] if isinstance(e, bmesh.types.BMVert)]:
        v.co.y -= 0.3
    me = bpy.data.meshes.new("Eclair"); bm.to_mesh(me); bm.free()
    o = L.link(bpy.data.objects.new("Eclair", me))
    b = o.modifiers.new("b", "BEVEL"); b.width = 0.05; b.segments = 3
    o.data.materials.append(m)
    return (0.6, -4, 0.4), (0, 0, 0), 32

def i_friends():
    for x, c, s_ in ((-0.45, (0.3, 0.7, 1.0), 0.9), (0.45, (1.0, 0.55, 0.3), 1.0)):
        mm = mat("Ami", c, 0.4)
        sphere((x, 0.2 * (x > 0), 0.35 * s_), 0.36 * s_, mm)
        sphere((x, 0.2 * (x > 0), -0.45), (0.55 * s_, 0.4 * s_, 0.42 * s_), mm)
    return (0, -4, 0.5), (0, 0, 0), 32

def i_sparkle():
    m = mat("Etincelle", (1.0, 0.9, 0.35), 0.3, 0, (1.0, 0.75, 0.1), 1.0)
    for (cx, cz, s_) in ((0, 0, 1.0), (0.75, 0.7, 0.4), (-0.7, -0.65, 0.3)):
        pts = []
        for k in range(8):
            a = k / 8 * math.pi * 2 + math.pi / 2
            r = s_ if k % 2 == 0 else s_ * 0.28
            pts.append((cx + math.cos(a) * r, cz + math.sin(a) * r))
        bm = bmesh.new()
        f = bm.faces.new([bm.verts.new((x, 0.1, z)) for x, z in pts])
        rr = bmesh.ops.extrude_face_region(bm, geom=[f])
        for v in [e for e in rr["geom"] if isinstance(e, bmesh.types.BMVert)]:
            v.co.y -= 0.2
        me = bpy.data.meshes.new("Et"); bm.to_mesh(me); bm.free()
        o = L.link(bpy.data.objects.new("Et", me))
        b = o.modifiers.new("b", "BEVEL"); b.width = 0.04; b.segments = 2
        o.data.materials.append(m)
    return (0, -4, 0.3), (0, 0, 0), 32

def creature_head(blend, target, cam_off, lens):
    with bpy.data.libraries.load(blend) as (src, dst):
        dst.objects = [n for n in src.objects if n not in ("Cam", "Soleil", "Contre", "Sol")]
    for o in dst.objects:
        if o:
            L.link(o)
            if o.type == "ARMATURE" and o.animation_data:
                o.animation_data.action = None
    t = V(target)
    return tuple(t + V(cam_off)), tuple(t), lens

def i_dragon():
    # tête du dragon final (vue de 3/4, gros plan)
    return creature_head(os.path.join(HERE, "..", "dragon", "Dragon_Brindeflamme.blend"), DRAGON_HEAD, (-3.0, -4.6, 0.6), 50)

def i_lizard():
    return creature_head(os.path.join(HERE, "..", "lezard", "Lezard_Transporteur.blend"), LIZARD_HEAD, (-1.9, -4.6, 0.3), 62)

DRAGON_HEAD = (0, -4.3, 6.2)
LIZARD_HEAD = (0, -0.2, 2.6)

def i_mount():
    """Selle de dragon : assise creusée, pommeau et troussequin dorés, quartier, étrier."""
    cuir, fonce, or_ = mat("Cuir", (0.42, 0.1, 0.02)), mat("Quartier", (0.12, 0.03, 0.01)), mat("Or", (1.0, 0.55, 0.04), rough=0.25, metal=0.3)
    prof = [(-1.25, 1.02), (-1.05, 0.72), (-0.7, 0.28), (-0.25, 0.05), (0.25, 0.04), (0.65, 0.25), (0.92, 0.72), (1.0, 1.2)]
    vs, fs, n = [], [], 9
    for k, (x, z) in enumerate(prof):
        w = (0.62, 0.72, 0.8, 0.78, 0.72, 0.6, 0.42, 0.28)[k]
        for q in range(n):
            t = -1 + 2 * q / (n - 1)
            vs.append((x, t * w, z - 0.55 * abs(t) ** 2.4))
    for k in range(len(prof) - 1):
        for q in range(n - 1):
            a = k * n + q
            fs.append((a, a + 1, a + n + 1, a + n))
    me = bpy.data.meshes.new("Assise")
    me.from_pydata(vs, [], fs)
    o = bpy.data.objects.new("Assise", me)
    bpy.context.scene.collection.objects.link(o)
    me.materials.append(cuir)
    m = o.modifiers.new("e", "SOLIDIFY"); m.thickness = 0.2
    m = o.modifiers.new("s", "SUBSURF"); m.levels = m.render_levels = 2
    for f in me.polygons:
        f.use_smooth = True
    sphere((1.02, 0, 1.3), (0.23, 0.23, 0.23), or_)
    cube((0.16, 1.2, 0.2), (-1.28, 0, 0.98), or_, bevel=0.08)
    cube((1.15, 0.16, 0.95), (-0.05, -0.78, -0.55), fonce, bevel=0.18)
    cube((0.17, 0.12, 0.8), (-0.05, -0.92, -0.75), cuir, bevel=0.05)
    bpy.ops.mesh.primitive_torus_add(location=(-0.05, -0.92, -1.28), rotation=(math.radians(90), 0, 0), major_radius=0.27, minor_radius=0.09)
    bpy.context.active_object.data.materials.append(or_)
    return (-2.6, -6.4, 3.0), (-0.1, 0, -0.05), 62

def i_lock():
    """Cadenas doré fermé."""
    or_, acier, noir = mat("Or", (1.0, 0.66, 0.08), rough=0.28), mat("Acier", (0.62, 0.7, 0.8), rough=0.2, metal=0.5), mat("Trou", (0.1, 0.05, 0.12))
    cube((1.7, 0.7, 1.35), (0, 0, -0.35), or_, bevel=0.2)
    bpy.ops.mesh.primitive_torus_add(location=(0, 0, 0.5), rotation=(math.radians(90), 0, 0), major_radius=0.56, minor_radius=0.15)
    bpy.context.active_object.data.materials.append(acier)
    cyl(0.2, 0.12, (0, -0.37, -0.2), noir, rot=(math.radians(90), 0, 0))
    cube((0.17, 0.12, 0.42), (0, -0.37, -0.5), noir, bevel=0.04)
    return (-1.6, -6.2, 1.7), (0, 0, 0.05), 66

def i_fusion():
    """Deux orbes, feu et glace, qui se rejoignent dans une étoile."""
    feu, glace = mat("Feu", (1.0, 0.25, 0.06), emit=(1, 0.2, 0.02), es=0.3), mat("Glace", (0.1, 0.5, 1.0), emit=(0.05, 0.4, 1), es=0.3)
    sphere((-0.72, 0, -0.25), (0.68, 0.68, 0.68), feu)
    sphere((0.72, 0, -0.25), (0.68, 0.68, 0.68), glace)
    et = mat("Etoile", (1.0, 0.85, 0.2), emit=(1, 0.8, 0.1), es=0.6)
    for k in range(4):
        a = math.pi / 2 * k
        cyl(0.24, 0.85, (0.4 * math.cos(a), -0.6, 0.45 + 0.4 * math.sin(a)), et, verts=4, rot=(0, math.pi / 2 - a, 0), r2=0.0)
    return (0, -6.4, 1.2), (0, 0, 0.0), 66

ICONS = {
    "mount": i_mount, "lock": i_lock, "fusion": i_fusion,
    "coin": i_coin, "egg": i_egg, "orb": i_orb, "upgrade": i_upgrade, "rebirth": i_rebirth, "index": i_book,
    "settings": i_gear, "stats": i_stats, "backpack": i_backpack, "day": i_sun, "night": i_moon, "home": i_home,
    "wild": i_wild, "roll": i_dice, "strength": i_strength, "speed": i_speed, "friends": i_friends, "sparkle": i_sparkle, "dragon": i_dragon, "lizard": i_lizard,
}

def outline_png(path, px=14, col=(28, 16, 48)):
    """Contour épais façon jeu mobile : dilatation de l'alpha, peint derrière l'icône (numpy, sans PIL)."""
    import numpy as np
    img = bpy.data.images.load(path)
    w, h = img.size
    a = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)
    m = np.pad((a[..., 3] > 0.35).astype(np.float32), px)
    d = np.zeros((h, w), dtype=np.float32)
    for dy in range(-px, px + 1):
        for dx in range(-px, px + 1):
            if dx * dx + dy * dy <= px * px:
                d = np.maximum(d, m[px + dy:px + dy + h, px + dx:px + dx + w])
    bg = np.zeros_like(a)
    bg[..., 0], bg[..., 1], bg[..., 2] = [c / 255 for c in col]
    bg[..., 3] = d
    al = a[..., 3:4]
    out = a * al + bg * (1 - al)
    out[..., 3] = np.maximum(a[..., 3], d)
    img.pixels[:] = out.ravel()
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()

only = ARGS[1].split(",") if len(ARGS) > 1 else list(ICONS)
for name in only:
    scene = setup()
    cam_loc, target, lens = ICONS[name]()
    L.camera(scene, cam_loc, target, lens)
    f = os.path.join(OUT, f"icon_{name}.png")
    scene.render.film_transparent = True
    scene.render.image_settings.color_mode = "RGBA"
    L.render(scene, f, (512, 512))
    outline_png(f)
print("[icones]", only)
