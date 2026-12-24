"""Lot 23 : images des bases, du village et du Colisée calculées par Blender, sans fenêtre, à partir de build/apercu.json.
Ce ne sont PAS des captures du jeu : elles servent à contrôler les formes, les positions et les proportions.
Usage : "C:/Program Files/Blender Foundation/Blender 4.5/blender.exe" -b -noaudio -P tools/apercu/rendre.py -- vues.json dossier
vues.json : [{"nom": "toits", "de": [x, y, z], "vers": [x, y, z], "champ": 60, "rayon": 120}, ...] en coordonnées du jeu."""
import bpy, json, math, os, sys
from mathutils import Matrix, Vector

args = sys.argv[sys.argv.index("--") + 1:]
vues = json.load(open(args[0], encoding="utf-8"))
dossier = args[1]
donnees = json.load(open(args[2] if len(args) > 2 else "build/apercu.json", encoding="utf-8"))
os.makedirs(dossier, exist_ok=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
VERS_BLENDER = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))  # (x, y, z) du jeu -> (x, -z, y)


def maille(nom, v, f, lisse=False):
    m = bpy.data.meshes.new(nom)
    m.from_pydata(v, [], f)
    m.update()
    for p in m.polygons:
        p.use_smooth = lisse
    return m


B = [(x, y, z) for x in (-0.5, 0.5) for y in (-0.5, 0.5) for z in (-0.5, 0.5)]
CUBE = maille("cube", B, [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)])
# coin de Roblox : pente qui monte de l'avant (-Z, bas) vers l'arrière (+Z, haut)
COIN = maille("coin", [(-0.5, -0.5, -0.5), (0.5, -0.5, -0.5), (-0.5, -0.5, 0.5), (0.5, -0.5, 0.5), (-0.5, 0.5, 0.5), (0.5, 0.5, 0.5)],
              [(0, 1, 3, 2), (2, 3, 5, 4), (0, 4, 5, 1), (0, 2, 4), (1, 5, 3)])
N = 28


def cylindre():
    v, f = [], []
    for x in (-0.5, 0.5):
        for i in range(N):
            a = i / N * 2 * math.pi
            v.append((x, math.cos(a) * 0.5, math.sin(a) * 0.5))
    f.append(tuple(range(N))[::-1]); f.append(tuple(range(N, 2 * N)))
    for i in range(N):
        j = (i + 1) % N
        f.append((i, j, N + j, N + i))
    return maille("cyl", v, f)


def boule():
    v, f, R = [], [], 10
    for r in range(R + 1):
        t = r / R * math.pi
        for i in range(20):
            a = i / 20 * 2 * math.pi
            v.append((math.sin(t) * math.cos(a) * 0.5, math.cos(t) * 0.5, math.sin(t) * math.sin(a) * 0.5))
    for r in range(R):
        for i in range(20):
            j = (i + 1) % 20
            f.append((r * 20 + i, r * 20 + j, (r + 1) * 20 + j, (r + 1) * 20 + i))
    return maille("boule", v, f, True)


CYL, BOULE = cylindre(), boule()
FORMES = {}
for nom, d in donnees["formes"].items():
    m = maille("forme_" + nom, d["v"], [tuple(i - 1 for i in x[:3]) for x in d["f"]])
    col = m.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
    k = 0
    for x in d["f"]:
        for ci in x[4]:
            c = d["c"][ci - 1]
            col.data[k].color = (c[0] ** 2.2, c[1] ** 2.2, c[2] ** 2.2, 1)
            k += 1
    # recentrée comme dans le jeu : la taille de la pièce est l'encombrement
    mn = [min(p[i] for p in d["v"]) for i in range(3)]
    mx = [max(p[i] for p in d["v"]) for i in range(3)]
    for s in m.vertices:
        s.co = [(s.co[i] - (mn[i] + mx[i]) / 2) / max(1e-6, mx[i] - mn[i]) for i in range(3)]
    FORMES[nom] = m

# maillages des biomes (tools/apercu/biomes.luau) : coordonnées ramenées à la taille 1, une couleur par coin
for nom, d in donnees.get("mailles", {}).items():
    v, f = d["v"], d["f"]
    m = maille("maille_" + nom, [v[i:i + 3] for i in range(0, len(v), 3)], [f[i:i + 3] for i in range(0, len(f), 3)])
    col = m.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
    pal = [(c[0] ** 2.2, c[1] ** 2.2, c[2] ** 2.2, 1) for c in d["p"]]
    if len(col.data) == len(d["c"]):
        col.data.foreach_set("color", [x for i in d["c"] for x in pal[i]])
    else:
        print("ATTENTION maille", nom, len(col.data), len(d["c"]))
    FORMES["maille" + nom] = m

MATS = {}


def matiere(c, m, t, forme):
    forme = bool(forme)  # la matière ne dépend pas de la forme : seules comptent les couleurs par sommet
    cle = (tuple(round(x, 2) for x in c), m, round(t, 1), forme)
    if cle in MATS:
        return MATS[cle]
    mat = bpy.data.materials.new("m%d" % len(MATS))
    mat.use_nodes = True
    n = mat.node_tree
    b = next(x for x in n.nodes if x.type == "BSDF_PRINCIPLED")
    lin = tuple(x ** 2.2 for x in c) + (1,)
    b.inputs["Base Color"].default_value = lin
    b.inputs["Roughness"].default_value = {"Glass": 0.1, "Metal": 0.35, "Foil": 0.3, "Marble": 0.4, "Ice": 0.2}.get(m, 0.85)
    b.inputs["Metallic"].default_value = 0.8 if m in ("Metal", "Foil") else 0
    if forme:
        a = n.nodes.new("ShaderNodeVertexColor"); a.layer_name = "Col"
        x = n.nodes.new("ShaderNodeMixRGB"); x.blend_type = "MULTIPLY"; x.inputs[0].default_value = 1
        x.inputs[2].default_value = lin
        n.links.new(a.outputs[0], x.inputs[1]); n.links.new(x.outputs[0], b.inputs["Base Color"])
    if m == "Neon":
        # loi mesurée du néon de Roblox (Shared/Util/Neon.luau) : environ 19 fois le carré de la couleur, sans l'air ni le halo
        b.inputs["Emission Color"].default_value = tuple(min(1, 19 * x * x) for x in lin[:3]) + (1,)
        b.inputs["Base Color"].default_value = (0, 0, 0, 1)
        if forme:
            for l in list(b.inputs["Base Color"].links):
                n.links.remove(l)
            for gain in (None, (19, 19, 19, 1)):
                y = n.nodes.new("ShaderNodeMixRGB"); y.blend_type = "MULTIPLY"; y.inputs[0].default_value = 1
                n.links.new(x.outputs[0], y.inputs[1])
                if gain:
                    y.inputs[2].default_value, y.use_clamp = gain, True
                else:
                    n.links.new(x.outputs[0], y.inputs[2])
                x = y
            n.links.new(x.outputs[0], b.inputs["Emission Color"])
        b.inputs["Emission Strength"].default_value = 1
    if t > 0.02:
        b.inputs["Alpha"].default_value = 1 - t
        mat.surface_render_method = "BLENDED"
    MATS[cle] = mat
    return mat


objets = []
for p in donnees["pieces"]:
    f = p.get("forme") or ("maille" + p["maille"] if p.get("maille") else None)
    if f and f in FORMES:
        base = FORMES[f]
    elif p["k"] == "WedgePart":
        base = COIN
    elif p["k"] == "Part" and (p["f"] == "Cylinder" or p.get("sm") == "Cylinder"):
        base = CYL
    elif p["k"] == "Part" and (p["f"] == "Ball" or p.get("sm") == "Sphere"):
        base = BOULE
    else:
        base = CUBE
    s, c = p["s"], p["cf"]
    if base is CYL and p.get("sm") != "Cylinder":
        d = min(s[1], s[2]); s = [s[0], d, d]
    if base is BOULE and p.get("sm") != "Sphere":
        d = min(s); s = [d, d, d]
    o = bpy.data.objects.new(p["n"], base)
    if len(base.materials) == 0:
        base.materials.append(None)
    M = Matrix(((c[3], c[4], c[5], c[0]), (c[6], c[7], c[8], c[1]), (c[9], c[10], c[11], c[2]), (0, 0, 0, 1)))
    o.matrix_world = VERS_BLENDER @ M @ Matrix.Diagonal((max(s[0], 0.01), max(s[1], 0.01), max(s[2], 0.01), 1))
    o.visible_shadow = p.get("o", True)
    o.material_slots[0].link = "OBJECT"
    o.material_slots[0].material = matiere(p["c"], p["m"], p["t"], f if f in FORMES else None)
    sc.collection.objects.link(o)
    objets.append((o, Vector(o.matrix_world.translation), max(s)))

soleil = bpy.data.lights.new("soleil", "SUN"); soleil.energy = 3.2; soleil.angle = 0.02
so = bpy.data.objects.new("soleil", soleil); so.rotation_euler = (math.radians(48), math.radians(12), math.radians(35))
sc.collection.objects.link(so)
w = bpy.data.worlds.new("ciel"); sc.world = w; w.use_nodes = True
fond = next(x for x in w.node_tree.nodes if x.type == "BACKGROUND")
fond.inputs[0].default_value = (0.42, 0.62, 0.95, 1); fond.inputs[1].default_value = 0.75
cam = bpy.data.cameras.new("cam"); co = bpy.data.objects.new("cam", cam); sc.collection.objects.link(co); sc.camera = co
cam.clip_end = 3000
for e in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
    try:
        sc.render.engine = e; break
    except TypeError:
        pass
try:
    sc.eevee.taa_render_samples = 12
except AttributeError:
    pass
sc.view_settings.view_transform = "Standard"
sc.render.image_settings.file_format = "JPEG"; sc.render.image_settings.quality = 88
for v in vues:
    sc.render.resolution_x, sc.render.resolution_y = v.get("taille", [960, 540])
    de = VERS_BLENDER @ Vector(v["de"]); vers = VERS_BLENDER @ Vector(v["vers"])
    co.location = de
    co.rotation_euler = (vers - de).to_track_quat("-Z", "Y").to_euler()
    cam.angle = math.radians(v.get("champ", 70))
    r = v.get("rayon", 400)
    for o, c, t in objets:
        o.hide_render = (c - vers).length - t > r
    sc.render.filepath = os.path.abspath(os.path.join(dossier, v["nom"] + ".jpg"))
    bpy.ops.render.render(write_still=True)
    print("IMAGE", v["nom"])
