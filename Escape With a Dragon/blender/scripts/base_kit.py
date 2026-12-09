# Kit de décor de la base (maquettes 02 et 06) : modèles originaux, optimisés pour Roblox (< 20 000 triangles
# chacun), exportés en FBX ; puis scène assemblée d'une base complète aux positions réelles de Shared/Config/Layout
# (perchoirs, entonnoir, vortex, collecte, chemin des lézards, vente, incubateurs, Roll, panneau, clôture, végétation).
# Usage : python base_kit.py <dossier_sortie>   (attend blender/dragon/*.blend et blender/lezard/*.blend s'ils existent)
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy, bmesh
from mathutils import Vector, Matrix, Euler
import lib_creature as L

OUT = os.path.abspath(sys.argv[-1] if len(sys.argv) > 1 and not sys.argv[-1].endswith(".py") else "out")
os.makedirs(OUT, exist_ok=True)
FAST = os.environ.get("APERCU_RAPIDE") == "1"
HERE = os.path.dirname(os.path.abspath(__file__))
scene = L.reset()
V = Vector
rnd = random.Random(11)

# ---------------- matériaux ----------------
def noisy(name, c1, c2, scale=6.0, rough=0.7, bump=0.25, metal=0.0, kind="noise"):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    n, l = nt.nodes, nt.links
    b = n["Principled BSDF"]
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    tc = n.new("ShaderNodeTexCoord")
    if kind == "brick":
        tex = n.new("ShaderNodeTexBrick")
        tex.inputs["Scale"].default_value = scale
        tex.inputs["Color1"].default_value = (*c1, 1)
        tex.inputs["Color2"].default_value = (*c2, 1)
        tex.inputs["Mortar"].default_value = (0.16, 0.14, 0.2, 1)
        tex.inputs["Mortar Size"].default_value = 0.03
        tex.offset = 0.5
        l.new(tc.outputs["Object"], tex.inputs["Vector"])
        l.new(tex.outputs["Color"], b.inputs["Base Color"])
        bp = n.new("ShaderNodeBump")
        bp.inputs["Strength"].default_value = bump
        l.new(tex.outputs["Fac"], bp.inputs["Height"])
        l.new(bp.outputs[0], b.inputs["Normal"])
        return m
    if kind == "wood":
        tex = n.new("ShaderNodeTexWave")
        tex.wave_type = "RINGS"
        tex.inputs["Scale"].default_value = scale
        tex.inputs["Distortion"].default_value = 6
        out = tex.outputs["Fac"]
    elif kind == "cells":
        tex = n.new("ShaderNodeTexVoronoi")
        tex.inputs["Scale"].default_value = scale
        out = tex.outputs["Distance"]
    else:
        tex = n.new("ShaderNodeTexNoise")
        tex.inputs["Scale"].default_value = scale
        tex.inputs["Detail"].default_value = 6
        out = tex.outputs["Fac"]
    l.new(tc.outputs["Object"], tex.inputs["Vector"])
    ramp = n.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].color = (*c1, 1)
    ramp.color_ramp.elements[1].color = (*c2, 1)
    l.new(out, ramp.inputs[0])
    l.new(ramp.outputs[0], b.inputs["Base Color"])
    bp = n.new("ShaderNodeBump")
    bp.inputs["Strength"].default_value = bump
    l.new(out, bp.inputs["Height"])
    l.new(bp.outputs[0], b.inputs["Normal"])
    return m

M = {
    "stone": noisy("Pierre", (0.3, 0.27, 0.38), (0.48, 0.44, 0.56), 4, 0.8, 0.35),
    "stone_dark": noisy("PierreSombre", (0.22, 0.2, 0.3), (0.36, 0.33, 0.45), 5, 0.8, 0.3),
    "wood": noisy("Bois", (0.28, 0.12, 0.04), (0.45, 0.24, 0.09), 3, 0.65, 0.2, kind="wood"),
    "wood_dark": noisy("BoisSombre", (0.12, 0.05, 0.02), (0.22, 0.1, 0.04), 3, 0.7, 0.2, kind="wood"),
    "gold": L.principled("Or", (1.0, 0.6, 0.12), rough=0.22, metal=1.0),
    "metal": L.principled("Fer", (0.08, 0.07, 0.1), rough=0.4, metal=0.8),
    "red": L.principled("TissuRouge", (0.75, 0.04, 0.04), rough=0.8),
    "white": L.principled("TissuBlanc", (0.9, 0.88, 0.85), rough=0.8),
    "glow": L.principled("Lumiere", (1, 0.75, 0.35), rough=0.2, emit=(1.0, 0.62, 0.22), emit_strength=8),
    "blossom": noisy("Fleurs", (0.95, 0.42, 0.68), (1.0, 0.72, 0.86), 9, 0.7, 0.5, kind="cells"),
    "leaf": noisy("Feuilles", (0.08, 0.3, 0.05), (0.22, 0.55, 0.1), 9, 0.7, 0.5, kind="cells"),
    "bark": noisy("Ecorce", (0.18, 0.08, 0.06), (0.34, 0.18, 0.12), 12, 0.9, 0.6),
    "crystal": L.principled("Cristal", (0.55, 0.2, 1.0), rough=0.05, emit=(0.5, 0.15, 1.0), emit_strength=1.5),
    "grass": noisy("Herbe", (0.12, 0.36, 0.06), (0.3, 0.62, 0.12), 0.08, 0.9, 0.1),
    "cobble": noisy("Paves", (0.32, 0.3, 0.4), (0.58, 0.55, 0.66), 0.9, 0.85, 0.6, kind="cells"),
    "tile": noisy("Dalle", (0.46, 0.42, 0.58), (0.62, 0.58, 0.74), 0.11, 0.75, 0.6, kind="brick"),
    "cyan": L.principled("Rune", (0.2, 0.8, 1.0), rough=0.2, emit=(0.15, 0.7, 1.0), emit_strength=4),
    "glass": L.principled("Verre", (0.8, 0.95, 1.0), rough=0.02),
    "flower_y": L.principled("FleurJaune", (1.0, 0.75, 0.05), rough=0.6),
    "flower_p": L.principled("FleurViolette", (0.5, 0.15, 0.9), rough=0.6),
}
M["glass"].node_tree.nodes["Principled BSDF"].inputs["Transmission Weight"].default_value = 0.9

# ---------------- primitives ----------------
def box(name, size, loc, mat, bevel=0.08, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc, rotation=rot)
    o = bpy.context.active_object
    o.name = name
    o.scale = size
    L.bake_transform(o)
    if bevel:
        b = o.modifiers.new("Biseau", "BEVEL")
        b.width = bevel
        b.segments = 2
        L.apply_all(o)
    o.data.materials.append(mat)
    return o

def cyl(name, r, depth, loc, mat, verts=16, r2=None, rot=(0, 0, 0), bevel=0.0):
    if r2 is None:
        bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r, depth=depth, location=loc, rotation=rot)
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=verts, radius1=r, radius2=r2, depth=depth, location=loc, rotation=rot)
    o = bpy.context.active_object
    o.name = name
    if bevel:
        b = o.modifiers.new("Biseau", "BEVEL")
        b.width = bevel
        b.segments = 2
        L.apply_all(o)
    o.data.materials.append(mat)
    for p in o.data.polygons:
        p.use_smooth = verts >= 12
    return o

def lathe(name, profile, mat, steps=32, loc=(0, 0, 0)):
    """profile : liste (rayon, hauteur) ; surface de révolution."""
    bm = bmesh.new()
    rings = []
    for r, z in profile:
        ring = [bm.verts.new((math.cos(a) * r, math.sin(a) * r, z)) for a in [i / steps * math.pi * 2 for i in range(steps)]]
        rings.append(ring)
    for a, b in zip(rings, rings[1:]):
        for i in range(steps):
            j = (i + 1) % steps
            bm.faces.new((a[i], a[j], b[j], b[i]))
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = L.link(bpy.data.objects.new(name, me))
    o.location = loc
    for p in o.data.polygons:
        p.use_smooth = True
    o.data.materials.append(mat)
    L.bake_transform(o)
    return o

def blob(name, loc, radius, mat, noise=0.25, subdiv=2, squash=1.0, seed=0):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=subdiv, radius=radius)
    r = random.Random(seed)
    for v in bm.verts:
        v.co *= 1 + r.uniform(-noise, noise)
        v.co.z *= squash
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = L.link(bpy.data.objects.new(name, me))
    o.location = loc
    for p in o.data.polygons:
        p.use_smooth = True
    o.data.materials.append(mat)
    L.bake_transform(o)
    return o

def text_mesh(name, txt, size, loc, mat, extrude=0.08, rot=(math.pi / 2, 0, 0)):
    cu = bpy.data.curves.new(name, "FONT")
    cu.body = txt
    cu.size = size
    cu.extrude = extrude
    cu.align_x = "CENTER"
    cu.align_y = "CENTER"
    o = L.link(bpy.data.objects.new(name, cu))
    o.location = loc
    o.rotation_euler = rot
    o.data.materials.append(mat)
    bpy.context.view_layer.objects.active = o
    for ob in bpy.context.view_layer.objects:
        ob.select_set(ob == o)
    bpy.ops.object.convert(target="MESH")
    L.bake_transform(o)
    return o

ASSETS = {}
def asset(name):
    def deco(fn):
        def run():
            before = set(bpy.data.objects)
            fn()
            new = [o for o in bpy.data.objects if o not in before and o.type == "MESH"]
            for n_ in new:  # origine commune au sol (0,0,0) : sinon le modèle hérite du repère d'un cylindre
                L.bake_transform(n_)
            o = L.join(new, name)
            ASSETS[name] = o
            return o
        ASSETS[name] = run
        return run
    return deco

# ---------------- modèles (origine au sol, avant = -Y Blender... = +Z Roblox après export) ----------------
@asset("Perchoir")
def _():
    cyl("Socle", 3.6, 0.8, (0, 0, 0.4), M["stone_dark"], 8, bevel=0.12)
    cyl("Fut", 2.6, 2.0, (0, 0, 1.8), M["stone"], 8, r2=2.9, bevel=0.1)
    cyl("Bague", 3.05, 0.35, (0, 0, 2.95), M["gold"], 24)
    cyl("Plateau", 3.3, 0.5, (0, 0, 3.35), M["stone"], 24, bevel=0.1)
    cyl("Coussin", 2.4, 0.25, (0, 0, 3.7), M["stone_dark"], 24, bevel=0.1)
    lathe("RuneSocle", [(2.55, 3.62), (2.75, 3.62), (2.75, 3.68), (2.55, 3.68)], M["cyan"], 32)
    for k in range(4):
        a = k * math.pi / 2 + math.pi / 4
        cyl("Gemme", 0.32, 0.5, (math.cos(a) * 2.95, math.sin(a) * 2.95, 2.95), M["crystal"], 6, rot=(0, math.pi / 2, a))

@asset("Entonnoir")
def _():
    lathe("Coupe", [(1.6, 0), (2.0, 0.6), (3.2, 2.2), (5.4, 4.0), (8.6, 5.6), (9.6, 6.1), (9.9, 6.5), (9.3, 6.55),
                    (8.2, 5.9), (5.0, 4.4), (2.6, 2.9), (1.3, 1.0), (1.3, 0)], M["gold"], 40, (0, 0, 7))
    lathe("Bandeau", [(5.6, 4.15), (5.9, 4.3), (5.9, 4.7), (5.6, 4.85)], M["crystal"], 40, (0, 0, 7))
    lathe("Pied", [(1.5, 0), (1.5, 7.2)], M["gold"], 20)
    lathe("Base", [(4.5, 0), (4.5, 0.9), (3.6, 1.6), (2.2, 2.2), (1.6, 2.6), (0, 2.6)], M["stone"], 24)
    for k in range(6):
        a = k / 6 * math.pi * 2
        cyl("Ornement", 0.35, 1.0, (math.cos(a) * 9.75, math.sin(a) * 9.75, 13.6), M["crystal"], 6)

@asset("StandVente")
def _():
    box("Comptoir", (12, 3, 3.4), (0, 0, 1.7), M["wood"])
    box("Plateau", (12.6, 3.6, 0.35), (0, 0, 3.55), M["wood_dark"])
    for x in (-5.8, 5.8):
        for y in (-1.3, 1.3):
            cyl("Poteau", 0.28, 8.6, (x, y, 4.3), M["wood_dark"], 8)
    # auvent rayé festonné
    for i in range(10):
        x = -6.3 + i * 1.4 + 0.7
        box("Bande", (1.4, 5.2, 0.18), (x, -0.7, 8.9), M["red"] if i % 2 == 0 else M["white"], 0.03, rot=(math.radians(-14), 0, 0))
        cyl("Feston", 0.7, 0.18, (x, -3.25, 8.25), M["red"] if i % 2 == 0 else M["white"], 12, rot=(math.radians(76), 0, 0))
    box("Enseigne", (7.5, 0.35, 1.9), (0, -1.9, 10.3), M["wood_dark"])
    box("CadreEnseigne", (7.9, 0.25, 2.3), (0, -1.8, 10.3), M["gold"], 0.04)
    text_mesh("Texte", "VENTE", 1.5, (0, -2.12, 10.3), M["white"], 0.06)
    # piles de pièces sur le comptoir
    for k, (x, n) in enumerate(((-3.5, 5), (-2.2, 3), (3.0, 4))):
        for j in range(n):
            cyl("Piece", 0.55, 0.16, (x + j * 0.03, -0.6, 3.82 + j * 0.17), M["gold"], 14)
    for k in range(5):
        L.uv_sphere("Orbe", (1.0 + k * 0.6, 0.3, 3.95), (0.32, 0.32, 0.32), M["cyan"], 12, 8)

@asset("Cloture")
def _():
    for x in (-3, 3):
        box("Poteau", (0.7, 0.7, 4.0), (x, 0, 2.0), M["wood_dark"], 0.08)
        cyl("Chapeau", 0.5, 0.6, (x, 0, 4.3), M["wood_dark"], 4, r2=0.0, rot=(0, 0, math.pi / 4))
    for z in (1.6, 3.0):
        box("Lisse", (6.2, 0.35, 0.55), (0, 0, z), M["wood"], 0.06, rot=(0, math.radians(rnd.uniform(-1.5, 1.5)), 0))

@asset("Lanterne")
def _():
    box("Socle", (1.6, 1.6, 0.8), (0, 0, 0.4), M["stone"], 0.12)
    cyl("Poteau", 0.22, 7.0, (0, 0, 4.2), M["metal"], 8)
    box("Cage", (1.3, 1.3, 1.6), (0, 0, 8.4), M["metal"], 0.05)
    box("Verre", (1.1, 1.1, 1.4), (0, 0, 8.4), M["glow"], 0.04)
    cyl("Toit", 1.1, 0.9, (0, 0, 9.6), M["gold"], 4, r2=0.15, rot=(0, 0, math.pi / 4))
    cyl("Bague", 0.4, 0.3, (0, 0, 7.5), M["gold"], 8)

@asset("Cerisier")
def _():
    pts = [V((0, 0, 0)), V((0.3, 0.1, 3)), V((0.2, 0.4, 6)), V((-0.6, 0.2, 8.5))]
    trunk = L.chain(pts, [1.1, 0.8, 0.6, 0.4], "Tronc", M["bark"], 1)
    for k, (d, h) in enumerate(((V((3.5, 1, 2.5)), 5.5), (V((-3, -1.5, 2)), 6.3), (V((0.5, -3.2, 2.2)), 7.0), (V((-1, 3, 2.8)), 7.5))):
        b = V((0.2, 0.3, h))
        L.chain([b, b + d * 0.55, b + d], [0.42, 0.28, 0.16], "Branche", M["bark"], 1)
    for k in range(9):
        a = k / 9 * math.pi * 2
        r = rnd.uniform(2.2, 3.6)
        c = V((math.cos(a) * r, math.sin(a) * r, rnd.uniform(8.0, 10.5)))
        blob("Fleurs", c, rnd.uniform(2.0, 2.7), M["blossom"], 0.18, 2, 0.8, k)
    blob("Fleurs", (0, 0, 11.2), 3.0, M["blossom"], 0.18, 2, 0.8, 99)
    for k in range(10):
        blob("Petales", (rnd.uniform(-3, 3), rnd.uniform(-3, 3), 0.05), 0.35, M["blossom"], 0.3, 1, 0.12, k + 50)

@asset("ArbreVert")
def _():
    L.chain([V((0, 0, 0)), V((0, 0.2, 4)), V((0, 0, 7))], [0.9, 0.6, 0.4], "Tronc", M["bark"], 1)
    for k in range(6):
        a = k / 6 * math.pi * 2
        blob("Feuillage", (math.cos(a) * 2.2, math.sin(a) * 2.2, rnd.uniform(6.5, 8.5)), rnd.uniform(2.2, 2.8), M["leaf"], 0.2, 2, 0.85, k)
    blob("Feuillage", (0, 0, 9.4), 2.9, M["leaf"], 0.2, 2, 0.85, 42)

@asset("Buisson")
def _():
    for k in range(4):
        blob("Buisson", (rnd.uniform(-1, 1), rnd.uniform(-1, 1), 0.9), rnd.uniform(1.1, 1.5), M["leaf"], 0.2, 2, 0.8, k)
    for k in range(8):
        a = rnd.uniform(0, 6.28)
        L.uv_sphere("Fleur", (math.cos(a) * 1.4, math.sin(a) * 1.4, rnd.uniform(1.0, 1.9)), (0.22,) * 3,
                    M["flower_y"] if k % 2 else M["flower_p"], 8, 6)

@asset("Cristaux")
def _():
    for k in range(6):
        a = k / 6 * math.pi * 2
        h = rnd.uniform(1.8, 3.8) if k else 5.0
        base = V((math.cos(a) * 0.9, math.sin(a) * 0.9, 0)) if k else V((0, 0, 0))
        tip = base + V((math.cos(a) * 0.8, math.sin(a) * 0.8, h)) if k else V((0, 0, h))
        L.cone("Cristal", base, tip, rnd.uniform(0.4, 0.6) if k else 0.9, M["crystal"], 6)
    blob("Roche", (0, 0, 0.2), 1.4, M["stone_dark"], 0.3, 1, 0.4, 7)

@asset("Rocher")
def _():
    blob("Rocher", (0, 0, 0.8), 2.2, M["stone"], 0.28, 2, 0.65, 3)
    blob("Rocher", (1.8, 0.6, 0.4), 1.1, M["stone"], 0.3, 1, 0.7, 4)

@asset("Incubateur")
def _():
    lathe("Socle", [(2.8, 0), (2.8, 0.6), (2.4, 1.0), (2.4, 1.4), (2.7, 1.6), (0, 1.6)], M["gold"], 32)
    lathe("Anneau", [(2.45, 1.4), (2.5, 1.9), (2.35, 1.9)], M["crystal"], 32)
    if os.environ.get("CUIRE") != "1":
        # dôme de verre et œuf : seulement pour les rendus ; dans Roblox, l'œuf réel est affiché par le jeu
        # et le dôme est une pièce Glass transparente ajoutée par DecorKit (un MeshPart unique ne peut pas
        # être à moitié transparent)
        lathe("Dome", [(2.2, 1.6)] + [(2.2 * math.cos(t), 1.6 + 3.2 * math.sin(t)) for t in [i / 10 * math.pi / 2 for i in range(1, 11)]], M["glass"], 32)
        L.uv_sphere("Oeuf", (0, 0, 3.0), (1.05, 1.05, 1.4), L.principled("OeufCoquille", (0.95, 0.6, 0.85), rough=0.3), 24, 14)

@asset("StationRoll")
def _():
    cyl("Socle", 3.6, 1.0, (0, 0, 0.5), M["stone_dark"], 8, bevel=0.12)
    cyl("Plateau", 3.1, 0.6, (0, 0, 1.3), M["stone"], 32, bevel=0.1)
    lathe("Rune", [(2.5, 1.62), (2.85, 1.62), (2.85, 1.7), (2.5, 1.7)], M["cyan"], 32)
    for k in range(3):
        a = k / 3 * math.pi * 2
        L.cone("Pointe", (math.cos(a) * 3.2, math.sin(a) * 3.2, 1.0), (math.cos(a) * 3.4, math.sin(a) * 3.4, 3.4), 0.35, M["crystal"], 6)
    # dé magique flottant : identifie la station Roll au premier coup d'œil
    box("De", (2.2, 2.2, 2.2), (0, 0, 5.2), M["white"], 0.4, rot=(math.radians(35), math.radians(30), math.radians(20)))
    pip = L.principled("PointDe", (0.55, 0.15, 0.85), rough=0.4)
    for dx, dz in ((-0.5, 0.5), (0, 0), (0.5, -0.5)):
        o = L.uv_sphere("Point", (dx, -1.12, 5.2 + dz), (0.22, 0.08, 0.22), pip, 10, 6)
        o.rotation_euler = (math.radians(35), math.radians(30), math.radians(20))
    cyl("Faisceau", 0.6, 3.0, (0, 0, 2.6), M["cyan"], 16, r2=1.1)

@asset("PanneauAmeliorations")
def _():
    for x in (-3.6, 3.6):
        box("Pied", (0.6, 0.6, 9), (x, 0, 4.5), M["wood_dark"], 0.06)
    box("Tableau", (7.6, 0.5, 5.0), (0, 0, 6.5), M["wood"], 0.1)
    box("Cadre", (8.2, 0.4, 5.6), (0, 0.1, 6.5), M["gold"], 0.06)
    text_mesh("Texte", "AMÉLIORATIONS", 0.62, (0, -0.3, 8.2), M["gold"], 0.05)
    cyl("Fleche", 0.9, 1.4, (0, -0.3, 6.2), M["cyan"], 3, r2=0.0, rot=(math.pi / 2, 0, 0))

@asset("Orbe")
def _():
    L.uv_sphere("Orbe", (0, 0, 0), (0.8, 0.8, 0.8), M["cyan"], 24, 14)

# ---------------- construction + export de chaque modèle ----------------
built = {}
x = 0
exp_dir = os.path.join(OUT, "fbx")
os.makedirs(exp_dir, exist_ok=True)
report = []
for name in list(ASSETS):
    o = ASSETS[name]()
    tris = L.tri_count(o)
    if tris > 15000:
        tris = L.decimate_to(o, 15000)
    if os.environ.get("CUIRE") == "1":
        # Roblox fusionne les matériaux d'un FBX en un seul MeshPart sans couleur : on cuit les matériaux
        # (procéduraux compris) en textures Color/Normal/Roughness sur un dépliage UV neuf.
        for uv in list(o.data.uv_layers):
            o.data.uv_layers.remove(uv)
        # la passe « couleur » d'un métal ou d'un verre sort noire : on cuit la couleur de base seule
        for mat in o.data.materials:
            b = next((n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
            if b:
                b.inputs["Metallic"].default_value = 0.0
                b.inputs["Transmission Weight"].default_value = 0.0
        L.bake_textures(o, exp_dir, name, size=512)
    L.export_fbx(os.path.join(exp_dir, name + ".fbx"), [o], actions=False)
    built[name] = o
    report.append((name, tris))
    o.location.x = 4000 + x  # rangé hors scène ; instancié ensuite
    x += 40
print("[kit] triangles :", report)
if os.environ.get("EXPORT_SEUL") == "1":
    sys.exit(0)

def place(name, loc, rot_z=0.0, scale=1.0):
    src = built[name]
    o = L.link(bpy.data.objects.new(name, src.data))
    o.location = loc
    o.rotation_euler = (0, 0, rot_z)
    o.scale = (scale,) * 3
    return o

# ---------------- scène : base complète (repère Roblox local → Blender : (x, -z, y)) ----------------
def rb(x, y, z):
    return V((x, -z, y))

# terrain : parcelle plate + collines douces autour, chemins pavés
bpy.ops.mesh.primitive_grid_add(x_subdivisions=120, y_subdivisions=120, size=360, location=(0, 0, 0))
ground = bpy.context.active_object
for v in ground.data.vertices:
    d = max(abs(v.co.x), abs(v.co.y))
    if d > 62:
        k = min(1.0, (d - 62) / 60)
        v.co.z = k * k * (9 + 7 * math.sin(v.co.x * 0.05) * math.cos(v.co.y * 0.04)) + rnd.uniform(-0.3, 0.3) * k
for p in ground.data.polygons:
    p.use_smooth = True
ground.data.materials.append(M["grass"])
plot = box("Dalle", (96, 104, 0.5), (0, 0, 0.1), M["tile"], 0.2)
path = box("Chemin", (9, 40, 0.5), tuple(rb(0, 0.15, -27)), M["cobble"], 0.2)
front_path = box("Allee", (14, 80, 0.4), tuple(rb(0, 0.12, -95)), M["cobble"], 0.2)

for i in range(1, 22):
    row, col = (i - 1) // 7, (i - 1) % 7
    px, pz = (col - 3) * 12.5, 30 + row * 12 - abs(col - 3) * 2
    py = 2 + row * 3
    place("Perchoir", rb(px, 0, pz), 0, 1.0 + row * 0.35)
place("Entonnoir", rb(0, 0, 18))
place("StandVente", rb(0, 0, -50), math.pi)
place("PanneauAmeliorations", rb(-30, 0, -42), math.pi)
for i in range(3):
    place("Incubateur", rb(-42, 0, 12 - i * 11))
for i in range(5):
    place("StationRoll", rb(42, 0, 12 - i * 11))
# collecte : plateau lumineux
coll = cyl("Collecte", 5, 0.6, tuple(rb(0, 0.4, -10)), M["gold"], 32, bevel=0.1)
cyl("CollecteRune", 4.2, 0.65, tuple(rb(0, 0.45, -10)), M["cyan"], 32)
for k in range(4):  # orbes en attente
    place("Orbe", rb(rnd.uniform(-2.5, 2.5), 1.4, -10 + rnd.uniform(-2.5, 2.5)))
# flèches dorées du chemin des lézards
for k in range(4):
    a = cyl("Fleche", 1.4, 0.3, tuple(rb(2.8, 0.4, -16 - k * 8)), M["gold"], 3, r2=1.4, rot=(0, 0, -math.pi / 2))
# clôture
half = 54
for s in range(-8, 9):
    for (x0, z0, rz) in ((s * 6.2, half, 0), (-half, s * 6.2, math.pi / 2), (half, s * 6.2, math.pi / 2)):
        place("Cloture", rb(x0, 0, z0), rz)
    if abs(s * 6.2) > 12:
        place("Cloture", rb(s * 6.2, 0, -half), 0)
# lanternes, végétation, cristaux
for x0, z0 in ((-12, -54), (12, -54), (-50, -50), (50, -50), (-50, 50), (50, 50), (-20, 0), (20, 0)):
    place("Lanterne", rb(x0, 0, z0))
for k in range(14):
    a = k / 14 * math.pi * 2
    r = rnd.uniform(72, 95)
    place("Cerisier" if k % 3 else "ArbreVert", rb(math.cos(a) * r, 0, math.sin(a) * r), rnd.uniform(0, 6), rnd.uniform(1.0, 1.4))
for k in range(26):
    x0, z0 = rnd.uniform(-58, 58), rnd.choice((-1, 1)) * rnd.uniform(56, 62)
    if rnd.random() < 0.5:
        x0, z0 = z0, x0
    place("Buisson", rb(x0, 0, z0), rnd.uniform(0, 6), rnd.uniform(0.7, 1.1))
for x0, z0 in ((-44, -30), (44, 30), (-30, 44), (36, -40)):
    place("Cristaux", rb(x0, 0, z0), rnd.uniform(0, 6), 1.3)
for x0, z0 in ((-70, -20), (75, 10), (-65, 60), (68, -64)):
    place("Rocher", rb(x0, 0, z0), rnd.uniform(0, 6), 1.6)

# créatures (si leurs .blend existent)
def append_all(blend):
    if not os.path.exists(blend):
        return [], []
    with bpy.data.libraries.load(blend) as (src, dst):
        dst.objects = [n for n in src.objects if n not in ("Cam", "Soleil", "Contre", "Sol")]
        dst.actions = list(src.actions)
    objs = [o for o in dst.objects if o]
    for o in objs:
        L.link(o)
    return objs, [a for a in dst.actions if a]

DRAGON_BLEND = os.path.join(HERE, "..", "dragon", "Dragon_Brindeflamme.blend")
LIZARD_BLEND = os.path.join(HERE, "..", "lezard", "Lezard_Transporteur.blend")

def fcurves_of(act):
    try:
        return list(act.fcurves)
    except AttributeError:
        return [fc for layer in act.layers for strip in layer.strips for cb in strip.channelbags for fc in cb.fcurves]

def creature(blend, action, frame, loc, rot_z, scale):
    """Ajoute une créature et fige la pose de l'action `action` à l'image `frame` (évaluation directe des courbes)."""
    objs, acts = append_all(blend)
    if not objs:
        return None
    arm = next(o for o in objs if o.type == "ARMATURE")
    if arm.animation_data:
        arm.animation_data.action = None
    arm.location = loc
    arm.rotation_euler = (0, 0, rot_z)
    arm.scale = (scale,) * 3
    act = next((a for a in acts if a.name.split(".")[0] == action), None)
    if act:
        for fc in fcurves_of(act):
            path, idx = fc.data_path, fc.array_index
            if '"' not in path:
                continue
            bone, prop = path.split('"')[1], path.split(".")[-1]
            pb = arm.pose.bones.get(bone)
            if pb is None:
                continue
            if prop == "rotation_quaternion":
                pb.rotation_mode = "QUATERNION"
            try:
                getattr(pb, prop)[idx] = fc.evaluate(frame)
            except Exception:
                pass
    return arm

V2 = os.environ.get("DRAGONS_V2") == "1"  # aperçu des dragons de référence v2 dans la base
D2 = os.path.join(HERE, "..", "dragons_v2")
B_BRAI = os.path.join(D2, "braisillon", "Braisillon.blend")
B_ORAG = os.path.join(D2, "orageante", "Orageante.blend")
B_ASTR = os.path.join(D2, "astreon", "Astreon.blend")
perch = ((4, "Repos", 0), (10, "Repos", 20), (3, "Rugissement", 20), (12, "Repos", 36), (17, "Repos", 10))
perch_blend = [B_BRAI, B_ORAG, B_BRAI, B_ASTR, B_ORAG] if V2 else [DRAGON_BLEND] * 5
for (slot, act, fr), blend in zip(perch, perch_blend):
    row, col = (slot - 1) // 7, (slot - 1) % 7
    px, pz = (col - 3) * 12.5, 30 + row * 12 - abs(col - 3) * 2
    top = 3.85 * (1.0 + row * 0.35)
    creature(blend, act, fr, rb(px, top, pz), math.pi, 0.75 if blend == B_ASTR else 1.25)
fly = [(B_BRAI, "Vol"), (B_ORAG, "Plane")] if V2 else [(DRAGON_BLEND, "Vol"), (DRAGON_BLEND, "Plane")]
for (loc, fr), (blend, act) in zip(((rb(-16, 30, 6), 6), (rb(12, 56, 22), 10)), fly):
    creature(blend, act, fr, loc, math.pi * 0.8, 1.25)
for k, (z0, act, fr) in enumerate(((-18, "Transport", 3), (-30, "Transport", 15), (-40, "Marche", 8))):
    x0 = -1.2 if k % 2 else 1.2
    if creature(LIZARD_BLEND, act, fr, rb(x0, 0.5, z0), math.pi, 2.2) and act == "Transport":
        place("Orbe", rb(x0, 4.4, z0 - 1.5)).scale = (0.7,) * 3

# vortex (même construction que l'aperçu des stades ; l'entonnoir du kit est déjà posé)
import vortex_preview as VP
VP.build(0, tuple(rb(0, 0, 26)), funnel=False)

L.studio(scene, sky=(0.45, 0.65, 1.0), strength=0.9)
scene.cycles.samples = 16 if FAST else 64
res = (960, 540) if FAST else (1920, 1080)
L.camera(scene, tuple(rb(95, 70, -140)), tuple(rb(0, 30, 6)), 24)
SUF = "_v2" if V2 else ""
L.render(scene, os.path.join(OUT, f"Base_complete_34{SUF}.png"), res)
L.camera(scene, tuple(rb(0, 22, -98)), tuple(rb(0, 20, 10)), 24)
L.render(scene, os.path.join(OUT, f"Base_complete_face{SUF}.png"), res)
L.camera(scene, tuple(rb(-14, 9, -46)), tuple(rb(0, 10, 4)), 26)
L.render(scene, os.path.join(OUT, f"Base_vue_joueur{SUF}.png"), res)
print("[kit] terminé")
