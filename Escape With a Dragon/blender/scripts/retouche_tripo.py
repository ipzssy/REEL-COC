# Retouche Blender du Cryodrake brut de Tripo (test comparatif n° 1, voir TRIPO_BLENDER_PIPELINE.md).
# Usage : blender -b -P blender/scripts/retouche_tripo.py -- <brut.glb> <dossier_sortie> [budget_triangles]
# Sorties : Cryodrake_tripo.blend, textures _Color/_Normal. Repère final : tête vers -Y, Z haut, hauteur ~8,6.
import bpy, bmesh, sys, os, math, random, json
import numpy as np
from mathutils import Vector as V, Matrix

a = sys.argv[sys.argv.index("--") + 1:]
BRUT, OUT = os.path.abspath(a[0]), os.path.abspath(a[1])
BUDGET = int(a[2]) if len(a) > 2 else 7000
os.makedirs(OUT, exist_ok=True)
random.seed(7)
ICE, CLAIR, PROFOND, NEON = (0.61, 0.82, 0.94), (0.93, 0.98, 1.0), (0.23, 0.41, 0.72), (0.56, 0.94, 1.0)


def actif(o):
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True)
    bpy.context.view_layer.objects.active = o


def materiau(nom, image=None, couleur=None, force=1.0):
    """Matériau émissif : sert à la cuisson de la couleur pure."""
    m = bpy.data.materials.new(nom)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    s, e = nt.nodes.new("ShaderNodeOutputMaterial"), nt.nodes.new("ShaderNodeEmission")
    nt.links.new(e.outputs[0], s.inputs[0])
    if image:
        t = nt.nodes.new("ShaderNodeTexImage")
        t.image = image
        nt.links.new(t.outputs[0], e.inputs[0])
    elif couleur:
        e.inputs[0].default_value = (*[c ** 2.2 for c in couleur], 1)
    else:
        t = nt.nodes.new("ShaderNodeVertexColor")
        t.layer_name = "Cristal"
        nt.links.new(t.outputs[0], e.inputs[0])
    return m


# ---------------------------------------------------------------- import et nettoyage
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=BRUT)
haut = next(o for o in bpy.data.objects if o.type == "MESH")
mw = haut.matrix_world.copy()
haut.parent = None
haut.matrix_world = Matrix.Scale(10, 4) @ Matrix.Rotation(-math.pi / 2, 4, "Z") @ mw
actif(haut)
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
for o in list(bpy.data.objects):
    if o != haut:
        bpy.data.objects.remove(o)
haut.name = "Haut"
img = next(n for n in haut.data.materials[0].node_tree.nodes if n.type == "TEX_IMAGE").image

# ---------------------------------------------------------------- texture : taches grises et bleu roi -> glace
w, h = img.size
px = np.empty(w * h * 4, np.float32)
img.pixels.foreach_get(px)
px = px.reshape(-1, 4)
rgb = px[:, :3].copy()
mx, mn = rgb.max(1), rgb.min(1)
sat = (mx - mn) / np.maximum(mx, 1e-4)
lum = rgb @ np.array([0.3, 0.55, 0.15], np.float32)
gris = np.clip((0.16 - sat) / 0.08, 0, 1) * np.clip((0.82 - lum) / 0.1, 0, 1) * np.clip((lum - 0.12) / 0.1, 0, 1)
glace = np.array(ICE, np.float32) * np.clip(0.55 + lum * 0.75, 0, 1.08)[:, None]
rgb = rgb * (1 - gris[:, None]) + glace * gris[:, None]
bleu = np.clip((rgb[:, 2] - rgb[:, 0] - 0.25) / 0.25, 0, 1) * np.clip((rgb[:, 2] - rgb[:, 1] - 0.12) / 0.2, 0, 1)
lum = rgb @ np.array([0.3, 0.55, 0.15], np.float32)
cible = np.array(PROFOND, np.float32) * 0.62 + np.array(ICE, np.float32) * np.clip(lum * 0.95, 0, 0.7)[:, None]
rgb = rgb * (1 - 0.72 * bleu[:, None]) + cible * 0.72 * bleu[:, None]
px[:, :3] = np.clip(rgb, 0, 1)
propre = bpy.data.images.new("Propre", w, h)
propre.pixels.foreach_set(px.ravel())
propre.update()
haut.data.materials.clear()
haut.data.materials.append(materiau("MatHaut", propre))
haut.data.materials.append(materiau("MatBouchon", couleur=(0.40, 0.60, 0.86)))
haut.data.materials.append(materiau("MatCristal"))

# ---------------------------------------------------------------- géométrie : branche de queue parasite
bm = bmesh.new()
bm.from_mesh(haut.data)
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
P, N = V((0.4, 1.35, 0)), V((-0.82, 0.57, 0)).normalized()
zone = [f for f in bm.faces if f.calc_center_median().y > 0.0 and f.calc_center_median().z < 3.6]
geo = set(zone)
for f in zone:
    geo.update(f.edges)
    geo.update(f.verts)
bmesh.ops.bisect_plane(bm, geom=list(geo), plane_co=P, plane_no=N, dist=1e-4)
bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.y > 0.0 and v.co.z < 3.6 and (v.co - P).dot(N) > 1e-3], context="VERTS")
bords = [e for e in bm.edges if e.is_boundary]
r = bmesh.ops.holes_fill(bm, edges=bords, sides=0)
for f in r["faces"]:
    f.material_index = 1
if r["faces"]:
    bmesh.ops.triangulate(bm, faces=r["faces"])
print("bouchons", len(r["faces"]), "ouvertes", sum(e.is_boundary for e in bm.edges))

# redressement : l'axe de la queue est ramené sur x = 0
def axe(y):
    pts = [v.co for v in bm.verts if abs(v.co.y - y) < 0.12 and v.co.z < 3.4 and abs(v.co.x) < 3.2]
    return ((min(p.x for p in pts) + max(p.x for p in pts)) / 2, sum(p.z for p in pts) / len(pts)) if pts else None
fin = max(v.co.y for v in bm.verts if v.co.z < 3.4 and abs(v.co.x) < 3.2)
ys = np.arange(-0.6, fin, 0.2)
ax = [axe(y) for y in ys]
ok = [(y, p) for y, p in zip(ys, ax) if p]
Yk, Xk = np.array([o[0] for o in ok]), np.array([o[1][0] for o in ok])
Xk = np.convolve(np.pad(Xk, 2, mode="edge"), np.ones(5) / 5, mode="valid")
print("axe", [(round(float(y), 1), round(float(x), 2)) for y, x in zip(Yk, Xk)], "fin", round(fin, 2))
for v in bm.verts:
    if v.co.y > -0.6 and v.co.z < 3.4 and abs(v.co.x) < 3.2:
        t = min(1, (v.co.y + 0.6) / 1.0)
        v.co.x -= float(np.interp(v.co.y, Yk, Xk)) * t * t * (3 - 2 * t)
        if v.co.y > 0.6:  # queue allongée
            v.co.y += (v.co.y - 0.6) * 0.55
bm.to_mesh(haut.data)
bm.free()
haut.data.update()


# ---------------------------------------------------------------- cristaux modélisés dans Blender
def cristal(bm, base, dir, longueur, rayon, cote=6):
    d = V(dir).normalized()
    u = d.orthogonal().normalized()
    w_ = d.cross(u)
    dec = random.random() * 6
    cerc = []
    for t, r in ((-0.12, 0.6), (0.55, 1.0)):
        cerc.append([bm.verts.new(V(base) + d * longueur * t + (u * math.cos(dec + i * 2 * math.pi / cote) + w_ * math.sin(dec + i * 2 * math.pi / cote)) * rayon * r) for i in range(cote)])
    p = bm.verts.new(V(base) + d * longueur)
    for i in range(cote):
        j = (i + 1) % cote
        bm.faces.new((cerc[0][i], cerc[0][j], cerc[1][j], cerc[1][i]))
        bm.faces.new((cerc[1][i], cerc[1][j], p))
    bm.faces.new(list(reversed(cerc[0])))


def surface(x, y, z0=9.0):
    """Point le plus haut du dos à (x, y), sous la tête et hors des ailes."""
    r, loc, n, _ = haut.ray_cast(V((x, y, z0)), V((0, 0, -1)))
    return (loc, n) if r else (None, None)


def arriere(z):
    """Point du dos à la hauteur z, en venant de derrière."""
    r, loc, n, _ = haut.ray_cast(V((0, 8, z)), V((0, -1, 0)))
    return (loc, n) if r else (None, None)


def objet(nom, remplir, mat):
    b = bmesh.new()
    remplir(b)
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    me = bpy.data.meshes.new(nom)
    b.to_mesh(me)
    b.free()
    o = bpy.data.objects.new(nom, me)
    bpy.context.scene.collection.objects.link(o)
    if mat:
        me.materials.append(mat)
    return o


fin = max(v.co.y for v in haut.data.vertices)
bout = [v.co for v in haut.data.vertices if v.co.y > fin - 0.5]
Q = V((0, fin - 0.35, sum(p.z for p in bout) / len(bout)))
print("bout de queue", [round(c, 2) for c in Q])


def cristaux_mats(b):
    for i in range(9):  # bouquet de queue
        g = i / 9 * 2 * math.pi
        e = 0.75 if i % 3 else 0.35
        cristal(b, Q + V((math.cos(g) * 0.18, 0, math.sin(g) * 0.18)), (math.cos(g) * e, 0.85, max(-0.25, math.sin(g) * e) + 0.15), 1.25 + 0.5 * (i % 3 == 0), 0.2)
    for y in np.arange(0.1, fin - 0.7, 0.62):  # crête de queue
        p, n = surface(0, y, 3.2)
        if p:
            cristal(b, p, (0, 0.55, 1), 0.85 - 0.06 * y, 0.17)
    for z in (5.2, 4.55, 3.9, 3.3):  # crête dorsale
        p, n = arriere(z)
        if p:
            cristal(b, p, (0, 1, 0.75), 0.95, 0.2)


def cristaux_neon(b):
    cristal(b, Q, (0, 1, 0.28), 2.15, 0.24)
    for c in (1, -1):
        cristal(b, Q + V((c * 0.1, 0.05, 0.05)), (c * 0.55, 1, 0.45), 1.5, 0.15)
    for y in np.arange(0.41, fin - 0.7, 0.62):
        p, n = surface(0, y, 3.2)
        if p:
            for c in (1, -1):
                cristal(b, p + V((c * 0.2, 0, -0.05)), (c * 0.45, 0.5, 1), 0.5, 0.09)
    for z in (4.85, 4.2, 3.6):
        p, n = arriere(z)
        if p:
            for c in (1, -1):
                cristal(b, p + V((c * 0.2, -0.04, 0)), (c * 0.5, 1, 0.8), 0.6, 0.1)


mats = objet("Cristaux", cristaux_mats, None)
neon = objet("Cryodrake_Neon", cristaux_neon, materiau("Neon", couleur=NEON))
# dégradé base -> pointe, par facette
vc = mats.data.color_attributes.new("Cristal", "BYTE_COLOR", "CORNER")
for p in mats.data.polygons:
    for li in p.loop_indices:
        t = 1.0 if len(p.vertices) == 3 else 0.35
        k = random.uniform(0.85, 1.05)
        c = [min(1, (PROFOND[i] * (1 - t) * 0.6 + ICE[i] * (0.4 + t * 0.3) + CLAIR[i] * t * 0.35) * k) for i in range(3)]
        vc.data[li].color = (*[x ** 2.2 for x in c], 1)

# ---------------------------------------------------------------- modèle léger
bas = haut.copy()
bas.data = haut.data.copy()
bas.name = "Cryodrake"
bpy.context.scene.collection.objects.link(bas)
actif(bas)
d = bas.modifiers.new("Reduction", "DECIMATE")
d.ratio = BUDGET / sum(len(p.vertices) - 2 for p in bas.data.polygons)
bpy.ops.object.modifier_apply(modifier="Reduction")
bm = bmesh.new()  # voiles d'ailes trop peu maillées pour battre proprement
bm.from_mesh(bas.data)
for _ in range(2):
    longs = [e for e in bm.edges if e.calc_length() > 0.85 and abs((e.verts[0].co.x + e.verts[1].co.x) / 2) > 0.9]
    bmesh.ops.subdivide_edges(bm, edges=longs, cuts=1)
    bmesh.ops.triangulate(bm, faces=bm.faces)
bm.to_mesh(bas.data)
bm.free()

def fusionner(cible):
    c = mats.copy()
    c.data = mats.data.copy()
    bpy.context.scene.collection.objects.link(c)
    c.data.materials.clear()
    c.data.materials.append(bpy.data.materials["MatCristal"])
    actif(cible)
    c.select_set(True)
    bpy.ops.object.join()

fusionner(haut)
fusionner(bas)
bpy.data.objects.remove(mats)
bas.data.materials.clear()
for uv in list(bas.data.uv_layers):
    bas.data.uv_layers.remove(uv)
bas.data.uv_layers.new(name="UV")
actif(bas)
for p in bas.data.polygons:
    p.material_index = 0
    p.use_smooth = True
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.mesh.quads_convert_to_tris()
bpy.ops.uv.smart_project(angle_limit=math.radians(82), island_margin=0.003, area_weight=0.6)
bpy.ops.object.mode_set(mode="OBJECT")
bpy.ops.object.shade_smooth_by_angle(angle=math.radians(48))
# tête et yeux agrandis dans l'atlas serait un gain futur ; ici densité uniforme

# ---------------------------------------------------------------- cuisson haut -> bas
sc = bpy.context.scene
sc.render.engine = "CYCLES"
sc.cycles.device = "CPU"
sc.cycles.samples = 4
m = bpy.data.materials.new("Cryodrake")
m.use_nodes = True
nt = m.node_tree
bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
bsdf.inputs["Roughness"].default_value = 0.42
bas.data.materials.append(m)
res = {}
for nom, typ in (("Color", "EMIT"), ("Normal", "NORMAL")):
    im = bpy.data.images.new("Cryodrake_tripo_" + nom, 1024, 1024)
    if nom == "Normal":
        im.colorspace_settings.name = "Non-Color"
    n = nt.nodes.new("ShaderNodeTexImage")
    n.image = im
    nt.nodes.active = n
    actif(bas)
    haut.select_set(True)
    bpy.ops.object.bake(type=typ, use_selected_to_active=True, cage_extrusion=0.10, max_ray_distance=0.28, margin=8)
    im.filepath_raw = os.path.join(OUT, f"Cryodrake_tripo_{nom}.png")
    im.file_format = "PNG"
    im.save()
    res[nom] = n
nt.links.new(res["Color"].outputs[0], bsdf.inputs["Base Color"])
nm = nt.nodes.new("ShaderNodeNormalMap")
nt.links.new(res["Normal"].outputs[0], nm.inputs["Color"])
nt.links.new(nm.outputs[0], bsdf.inputs["Normal"])
bpy.data.objects.remove(haut)
tri = [sum(len(p.vertices) - 2 for p in o.data.polygons) for o in (bas, neon)]
b = bmesh.new(); b.from_mesh(bas.data)
print("RESULTAT triangles", tri, "ouvertes", sum(e.is_boundary for e in b.edges), "nm", sum(len(e.link_faces) > 2 for e in b.edges))
b.free()
for me in list(bpy.data.meshes):
    if not me.users: bpy.data.meshes.remove(me)
bpy.data.orphans_purge(do_recursive=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "Cryodrake_tripo.blend"))
