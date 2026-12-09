# Style v2 « facetté à néons » (analyse REFERENCES/videos_v2/ANALYSE.md) : outils communs aux dragons de référence.
# - facette()  : maillage organique -> facettes cristallines (décimation + ombrage plat + léger désordre)
# - veines()   : chemins lumineux le long des arêtes, maillage séparé (deviendra une MeshPart en matériau Neon)
# - eclat()    : éclat allongé à facettes (crinières, crêtes, cristaux)
# - plaque()   : plaque d'armure biseautée posée sur la surface
# - vitrine()  : mise en scène sombre, socle octogonal à bord lumineux, contre-jours colorés, bloom
import math, random
import bpy, bmesh
from mathutils import Vector, Matrix
import lib_creature as L

V = Vector

def mat_facette(name, col, rough=0.45, metal=0.0, emit=None, es=0.0, spec=0.5):
    m = L.principled(name, col, rough=rough, metal=metal, emit=emit, emit_strength=es)
    m.node_tree.nodes["Principled BSDF"].inputs["Specular IOR Level"].default_value = spec
    return m

def mat_neon(name, col, strength=6.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    for n in list(nt.nodes):
        nt.nodes.remove(n)
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs[0].default_value = (*col, 1)
    em.inputs[1].default_value = strength
    nt.links.new(em.outputs[0], out.inputs[0])
    return m

def facette(obj, faces=1800, jitter=0.03, seed=1, remesh=None):
    """Décimation « collapse » jusqu'à ~faces, puis ombrage plat et léger désordre des sommets (aspect taillé).
    remesh=taille de voxel : remaillage préalable → triangles irréguliers (évite les anneaux réguliers du Skin)."""
    if remesh:
        r = obj.modifiers.new("Remesh", "REMESH")
        r.mode = "VOXEL"
        r.voxel_size = remesh
        L.apply_all(obj)
    n = len(obj.data.polygons)
    if n > faces:
        d = obj.modifiers.new("Facettes", "DECIMATE")
        d.ratio = faces / n
        d.use_collapse_triangulate = True
        L.apply_all(obj)
    rnd = random.Random(seed)
    if jitter:
        for v in obj.data.vertices:
            v.co += V((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-1, 1))) * jitter
    for p in obj.data.polygons:
        p.use_smooth = False
    return obj

def veines(src, mat, n=26, steps=9, radius=0.035, offset=0.02, seed=3, filtre=None, name="Neon"):
    """Marches aléatoires sur les arêtes de `src` (lignes brisées façon fissures/éclairs), converties en tubes fins.
    filtre(co) -> bool limite les départs à une zone (ex. dos, flancs)."""
    rnd = random.Random(seed)
    me = src.data
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.verts.ensure_lookup_table()
    bm.normal_update()
    mw = src.matrix_world
    starts = [v for v in bm.verts if (filtre is None or filtre(mw @ v.co)) and len(v.link_edges) >= 3]
    paths = []
    for _ in range(n):
        if not starts:
            break
        v = rnd.choice(starts)
        path = [v]
        prev = None
        for _ in range(steps):
            cands = [e.other_vert(v) for e in v.link_edges if e.other_vert(v) is not prev and e.other_vert(v) not in path]
            if not cands:
                break
            # préférence pour continuer tout droit (lignes lisibles), avec bifurcations occasionnelles
            if prev is not None and rnd.random() < 0.75:
                d0 = (v.co - prev.co).normalized()
                cands.sort(key=lambda c: -(c.co - v.co).normalized().dot(d0))
                nxt = cands[0]
            else:
                nxt = rnd.choice(cands)
            prev, v = v, nxt
            path.append(v)
        if len(path) >= 3:
            paths.append([mw @ (p.co + p.normal * offset) for p in path])
    bm.free()
    out = bmesh.new()
    for pts in paths:
        for a, b in zip(pts, pts[1:]):
            d = b - a
            if d.length < 1e-4:
                continue
            q = V((0, 0, 1)).rotation_difference(d.normalized())
            m = Matrix.Translation((a + b) / 2) @ q.to_matrix().to_4x4()
            bmesh.ops.create_cone(out, cap_ends=False, segments=4, radius1=radius, radius2=radius,
                                  depth=d.length + radius, matrix=m)
    mesh = bpy.data.meshes.new(name)
    out.to_mesh(mesh)
    out.free()
    o = L.link(bpy.data.objects.new(name, mesh))
    o.data.materials.append(mat)
    return o

def eclat(name, base, tip, r, mat, sides=4, twist=0.0, flat=1.0):
    """Éclat cristallin : pyramide allongée à peu de faces, ombrage plat ; flat < 1 l'aplatit (lame)."""
    o = L.cone(name, base, tip, r, mat, sides)
    d = (V(tip) - V(base)).normalized()
    if flat != 1.0:
        # aplatissement perpendiculaire à la direction, dans le plan horizontal
        side = d.cross(V((0, 0, 1)))
        if side.length < 1e-3:
            side = V((1, 0, 0))
        side.normalize()
        for v in o.data.vertices:
            rel = v.co - V(base)
            s = rel.dot(side)
            v.co -= side * s * (1 - flat)
    for p in o.data.polygons:
        p.use_smooth = False
    return o

def plaque(name, center, normal, size, mat, along=None, thick=0.12, bevel=0.05):
    """Plaque d'armure : boîte biseautée orientée par la normale de surface (et `along` pour la longueur)."""
    bpy.ops.mesh.primitive_cube_add(size=1)
    o = bpy.context.active_object
    o.name = name
    o.scale = (size[0], size[1], thick)
    L.bake_transform(o)
    b = o.modifiers.new("Biseau", "BEVEL")
    b.width = bevel
    b.segments = 1
    L.apply_all(o)
    n = V(normal).normalized()
    a = V(along).normalized() if along else n.orthogonal().normalized()
    a = (a - n * a.dot(n)).normalized()
    c = n.cross(a)
    rot = Matrix((a, c, n)).transposed().to_4x4()
    o.data.transform(rot)
    o.data.transform(Matrix.Translation(V(center)))
    o.data.materials.append(mat)
    for p in o.data.polygons:
        p.use_smooth = False
    return o

def vitrine(scene, glow=(0.6, 0.3, 1.0), rim2=(0.2, 0.7, 1.0), radius=7.0, sol=True):
    """Fond sombre, socle octogonal sombre à liseré lumineux, lumière clé chaude + deux contre-jours colorés, bloom."""
    w = bpy.data.worlds.new("Nuit")
    scene.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (glow[0] * 0.03, glow[1] * 0.03, glow[2] * 0.05 + 0.01, 1)
    bg.inputs[1].default_value = 1.0
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 48
    scene.cycles.use_denoising = True
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Punchy"
    def light(name, kind, energy, col, loc, rot=None, size=None):
        ld = bpy.data.lights.new(name, kind)
        ld.energy = energy
        ld.color = col
        if size is not None:
            ld.shadow_soft_size = size
        o = L.link(bpy.data.objects.new(name, ld))
        o.location = loc
        if rot:
            o.rotation_euler = rot
        return o
    light("Cle", "SUN", 0.9, (1.0, 0.93, 0.85), (0, 0, 0), (math.radians(50), 0, math.radians(-40)))
    light("Contre1", "AREA", 3500, glow, (6, 9, 8), None, 4)
    light("Contre2", "AREA", 2600, rim2, (-8, 7, 5), None, 4)
    light("Remplissage", "AREA", 250, (0.8, 0.85, 1.0), (-6, -10, 4), None, 6)
    for o in bpy.data.objects:
        if o.type == "LIGHT" and o.data.type == "AREA":
            d = V((0, 0, 3)) - o.location
            o.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
    if sol:
        dark = mat_facette("SocleSombre", (0.025, 0.022, 0.035), rough=0.3)
        bpy.ops.mesh.primitive_cylinder_add(vertices=8, radius=radius, depth=0.8, location=(0, 0, -0.4))
        s = bpy.context.active_object
        s.data.materials.append(dark)
        bpy.ops.mesh.primitive_cylinder_add(vertices=8, radius=radius * 1.04, depth=0.12, location=(0, 0, -0.62))
        r = bpy.context.active_object
        r.data.materials.append(mat_neon("Liseré", glow, 5.0))
        bpy.ops.mesh.primitive_cylinder_add(vertices=8, radius=radius * 1.12, depth=0.5, location=(0, 0, -0.95))
        bpy.context.active_object.data.materials.append(dark)
        bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 0, -1.2))
        bpy.context.active_object.data.materials.append(mat_facette("SolNuit", (0.004, 0.003, 0.007), rough=1.0, spec=0.0))
    bloom(scene)

def bloom(scene, size=7, threshold=0.9, mix=0.0):
    """Halo lumineux (nœud Glare du compositeur) ; ignoré si l'API du compositeur diffère."""
    try:
        if hasattr(scene.render, "compositor_device"):
            scene.render.compositor_device = "CPU"  # pas de GPU dans le conteneur : le compositeur GPU plante
        if hasattr(scene, "compositing_node_group"):
            ng = bpy.data.node_groups.new("Compo", "CompositorNodeTree")
            scene.compositing_node_group = ng
            nodes, links = ng.nodes, ng.links
            rl = nodes.new("CompositorNodeRLayers")
            gl = nodes.new("CompositorNodeGlare")
            out = nodes.new("NodeGroupOutput")
            ng.interface.new_socket("Image", in_out="OUTPUT", socket_type="NodeSocketColor")
            for k, v in (("Glare Type", "Bloom"), ("Type", "Bloom")):
                if k in gl.inputs:
                    gl.inputs[k].default_value = v
            if hasattr(gl, "glare_type"):
                gl.glare_type = "BLOOM"
            for k, v in (("Threshold", threshold), ("Size", 0.6), ("Strength", 0.8)):
                if k in gl.inputs:
                    try:
                        gl.inputs[k].default_value = v
                    except Exception:
                        pass
            links.new(rl.outputs["Image"], gl.inputs["Image"])
            links.new(gl.outputs["Image"], out.inputs[0])
        else:
            scene.use_nodes = True
            nt = scene.node_tree
            rl = nt.nodes["Render Layers"]
            comp = nt.nodes["Composite"]
            gl = nt.nodes.new("CompositorNodeGlare")
            gl.glare_type = "BLOOM"
            gl.threshold = threshold
            gl.size = size
            nt.links.new(rl.outputs["Image"], gl.inputs["Image"])
            nt.links.new(gl.outputs["Image"], comp.inputs["Image"])
        return True
    except Exception as e:
        print("[bloom] indisponible :", e)
        return False
