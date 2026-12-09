# Aperçu Blender de la tornade (même géométrie que Client/Controllers/VortexFx.luau, mêmes stades que
# Shared/Config/VortexStages.luau, lus directement dans le fichier Luau). Approximation : les Beams Roblox sont
# des rubans face caméra et la texture de fumée défile ; ici des tubes émissifs semi-transparents.
# Usage : python vortex_preview.py <dossier_sortie> [stades séparés par des virgules]
import sys, os, re, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector
import lib_creature as L

OUT = sys.argv[1] if len(sys.argv) > 1 else "out"
STAGES = [int(x) for x in (sys.argv[2] if len(sys.argv) > 2 else "0,3,7,11").split(",")]
os.makedirs(OUT, exist_ok=True)
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
src = open(os.path.join(ROOT, "src/ReplicatedStorage/Shared/Config/VortexStages.luau"), encoding="utf-8").read()
rows = re.findall(r'\{ "([^"]+)", C\((\d+), (\d+), (\d+)\), C\((\d+), (\d+), (\d+)\), C\((\d+), (\d+), (\d+)\), (\d+), (\d+), (true|false), (\d+), (true|false), (true|false) \}', src)
assert len(rows) == 12, len(rows)

def stage(r):
    i = min(r, 11)
    d = rows[i]
    c = lambda a, b, cc: tuple((int(x) / 255) ** 2.2 for x in (a, b, cc))
    return dict(name=d[0], core=c(*d[1:4]), edge=c(*d[4:7]), spark=c(*d[7:10]), strands=int(d[10]),
                rate=int(d[11]), lightning=d[12] == "true", orbiters=int(d[13]), halo=d[14] == "true",
                rainbow=d[15] == "true", scale=1 + min(r, 30) * 0.035)

BOTTOM, TOP = 40, 78 + 8
def radius_at(t, sc):
    return (2.2 + 17 * t ** 1.6) * sc

def emissive(name, col, strength, alpha):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    for n in list(nt.nodes):
        nt.nodes.remove(n)
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs[0].default_value = (*col, 1)
    em.inputs[1].default_value = strength
    tr = nt.nodes.new("ShaderNodeBsdfTransparent")
    mix = nt.nodes.new("ShaderNodeMixShader")
    mix.inputs[0].default_value = alpha
    nt.links.new(tr.outputs[0], mix.inputs[1])
    nt.links.new(em.outputs[0], mix.inputs[2])
    nt.links.new(mix.outputs[0], out.inputs[0])
    return m

def tube(points, widths, mat, name="Filament"):
    cu = bpy.data.curves.new(name, "CURVE")
    cu.dimensions = "3D"
    cu.bevel_depth = 1.0
    cu.bevel_resolution = 3
    sp = cu.splines.new("NURBS")
    sp.points.add(len(points) - 1)
    for p, w, pt in zip(points, widths, sp.points):
        pt.co = (*p, 1)
        pt.radius = w
    sp.use_endpoint_u = True
    sp.order_u = 4
    o = L.link(bpy.data.objects.new(name, cu))
    o.data.materials.append(mat)
    return o

def hsv(h, s, v):
    import colorsys
    return tuple(x ** 2.2 for x in colorsys.hsv_to_rgb(h % 1, s, v))

def mix_col(a, b, t):
    return tuple(x * (1 - t) + y * t for x, y in zip(a, b))

def build(r, at, funnel=True):
    """Tornade : nombreux filaments fins (couleur cœur -> bord selon la hauteur), voile en cône, nuage tournoyant
    au sommet, flux vers l'entonnoir, étincelles, orbiteurs, couronne et éclairs selon le stade."""
    st = stage(r)
    sc = st["scale"]
    h = (TOP - BOTTOM) * sc
    base = Vector(at) + Vector((0, 0, BOTTOM))
    rnd = random.Random(r)
    n = st["strands"] * 4
    for s in range(n):
        inner = s % 3 == 0
        phase = s / n * math.pi * 2 + rnd.uniform(-0.2, 0.2)
        turns = rnd.uniform(1.3, 1.9) * (-1 if inner else 1)
        pts, ws = [], []
        for k in range(48):
            t = k / 47
            rr = radius_at(t, sc) * (0.55 if inner else rnd.uniform(0.92, 1.05))
            a = phase + t * math.pi * 2 * turns
            pts.append(base + Vector((math.cos(a) * rr, math.sin(a) * rr, t * h)))
            ws.append((0.12 + 0.75 * t) * sc)
        if st["rainbow"]:
            c = hsv(s / n, 0.55, 1)
        else:
            c = mix_col(st["core"], st["edge"], 0.25 + 0.6 * (s % 4) / 3)
        tube(pts, ws, emissive("F", c, 2.2 if not inner else 3.0, 0.45 if not inner else 0.6))
    # voile en cône (cœur lumineux)
    veil = [base + Vector((0, 0, t * h)) for t in (0, 0.25, 0.5, 0.75, 1)]
    tube(veil, [radius_at(t, sc) * 0.7 for t in (0, 0.25, 0.5, 0.75, 1)], emissive("Voile", st["core"], 1.2, 0.12), "Voile")
    # nuage tournoyant au sommet (masque le bord net du cône)
    cloud = emissive("Nuage", mix_col(st["edge"], (1, 1, 1), 0.3), 0.9, 0.35)
    for k in range(28):
        a = k / 28 * math.pi * 2
        rr = radius_at(1, sc) * rnd.uniform(0.75, 1.1)
        L.uv_sphere("Nuage", tuple(base + Vector((math.cos(a) * rr, math.sin(a) * rr, h + rnd.uniform(-2, 3)))),
                    (rnd.uniform(4, 6) * sc, rnd.uniform(4, 6) * sc, rnd.uniform(2, 3) * sc), cloud, 12, 8)
    # flux vers l'entonnoir
    funnel_top = Vector(at) + Vector((0, 0, 18))
    tube([funnel_top, funnel_top.lerp(base, 0.5), base], [0.25, 0.35, 0.8], emissive("Flux", mix_col(st["core"], st["spark"], 0.4), 1.6, 0.35), "Flux")
    spark = emissive("Etincelle", st["spark"], 8, 1.0)
    for k in range(st["rate"] * 3):
        t = rnd.random()
        a = rnd.random() * math.pi * 2 + t * 5
        rr = radius_at(t, sc) * rnd.uniform(0.9, 1.3)
        L.uv_sphere("Et", tuple(base + Vector((math.cos(a) * rr, math.sin(a) * rr, t * h))), (0.28 * sc,) * 3, spark, 8, 5)
    for k in range(st["orbiters"]):
        ph = k / st["orbiters"] * math.pi * 2
        hh = (0.35 + 0.25 * math.sin(ph)) * h
        rr = radius_at(hh / h, sc) + 3
        col = hsv(k / max(1, st["orbiters"]), 0.6, 1) if st["rainbow"] else st["spark"]
        L.uv_sphere("Orbiteur", tuple(base + Vector((math.cos(ph) * rr, math.sin(ph) * rr, hh))), (0.8 * sc,) * 3, emissive("O", col, 6, 1), 12, 8)
    if st["halo"]:
        rr = radius_at(1, sc) * 1.15
        ring = [base + Vector((math.cos(a) * rr, math.sin(a) * rr, h + 4)) for a in [i / 32 * math.pi * 2 for i in range(33)]]
        tube(ring, [0.3] * 33, emissive("Couronne", st["spark"], 6, 0.9), "Couronne")
    if st["lightning"]:
        for _ in range(3):
            p0 = base + Vector((rnd.uniform(-6, 6), rnd.uniform(-6, 6), rnd.uniform(0.3, 0.9) * h))
            p1 = p0 + Vector((rnd.uniform(-14, 14), rnd.uniform(-14, 14), rnd.uniform(-8, 8)))
            pts = [p0.lerp(p1, i / 6) + (Vector((rnd.random() - .5, rnd.random() - .5, rnd.random() - .5)) * 4 if 0 < i < 6 else Vector()) for i in range(7)]
            cu = tube(pts, [0.18] * 7, emissive("Eclair", mix_col(st["spark"], (1, 1, 1), 0.6), 10, 1), "Eclair")
            cu.data.splines[0].order_u = 2
    if funnel:
        gold = L.principled("Or", (1.0, 0.62, 0.1), rough=0.25, metal=1.0)
        prof = [(1.3, 0), (1.6, 0.6), (3.0, 2.2), (5.4, 4.0), (8.6, 5.6), (9.6, 6.1), (9.9, 6.5), (9.3, 6.55), (8.2, 5.9), (5.0, 4.4), (2.6, 2.9), (1.1, 1.0)]
        import bmesh
        bm = bmesh.new()
        steps = 40
        rings = [[bm.verts.new((math.cos(i / steps * 6.2832) * r_, math.sin(i / steps * 6.2832) * r_, z)) for i in range(steps)] for r_, z in prof]
        for a_, b_ in zip(rings, rings[1:]):
            for i in range(steps):
                bm.faces.new((a_[i], a_[(i + 1) % steps], b_[(i + 1) % steps], b_[i]))
        me = bpy.data.meshes.new("Coupe")
        bm.to_mesh(me)
        bm.free()
        o = L.link(bpy.data.objects.new("Coupe", me))
        o.location = Vector(at) + Vector((0, 0, 9))
        for pl in me.polygons:
            pl.use_smooth = True
        me.materials.append(gold)
        bpy.ops.mesh.primitive_cylinder_add(vertices=16, radius=1.2, depth=9, location=tuple(Vector(at) + Vector((0, 0, 4.5))))
        bpy.context.active_object.data.materials.append(gold)
    return st["name"]

if __name__ == "__main__":
    tiles = []
    for r in STAGES:
        scene = L.reset()
        L.studio(scene, sky=(0.32, 0.45, 0.8), strength=0.55)
        scene.cycles.samples = 48
        grass = L.principled("Herbe", (0.18, 0.4, 0.1), rough=0.9)
        bpy.ops.mesh.primitive_plane_add(size=600)
        bpy.context.active_object.data.materials.append(grass)
        name = build(r, (0, 0, 0))
        L.camera(scene, (0, -150, 30), (0, 0, 62), 30)
        f = os.path.join(OUT, f"Vortex_stade{r:02d}.png")
        L.render(scene, f, (600, 900))
        tiles.append((r, name, f))
    print("[vortex] stades :", [(r, n) for r, n, _ in tiles])
