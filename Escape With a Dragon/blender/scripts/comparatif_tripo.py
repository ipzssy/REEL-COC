# Banc de comparaison Tripo / Blender : mêmes angles, même lumière, même taille apparente pour chaque modèle.
# Usage : blender -b -P blender/scripts/comparatif_tripo.py -- <modele.fbx|glb|blend> <nom> <dossier_sortie> [rotation_z_degres]
# La tête doit regarder vers -Y après rotation. Aucun modèle du jeu n'est modifié.
import bpy, sys, os, math, json, time
from mathutils import Vector as V, Matrix

ANGLES = {"face34": (-38, 0.34), "profil": (-90, 0.10), "dos34": (142, 0.40), "face": (0, 0.12), "dessus": (-30, 2.2)}


def charger(chemin):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    ext = os.path.splitext(chemin)[1].lower()
    if ext == ".fbx":
        bpy.ops.import_scene.fbx(filepath=chemin)
    elif ext == ".glb":
        bpy.ops.import_scene.gltf(filepath=chemin)
    else:
        bpy.ops.wm.open_mainfile(filepath=chemin)
    return [o for o in bpy.data.objects if o.type == "MESH" and not o.hide_render]


def boite(objs):
    dg = bpy.context.evaluated_depsgraph_get()
    pts = [o.evaluated_get(dg).matrix_world @ V(c) for o in objs for c in o.evaluated_get(dg).bound_box]
    return V([min(p[i] for p in pts) for i in range(3)]), V([max(p[i] for p in pts) for i in range(3)])


def mesures(objs):
    dg = bpy.context.evaluated_depsgraph_get()
    tri = sommets = ouvertes = nm = 0
    for o in objs:
        m = o.evaluated_get(dg).to_mesh()
        m.calc_loop_triangles()
        tri += len(m.loop_triangles)
        sommets += len(m.vertices)
        n = {}
        for p in m.polygons:
            for k in p.edge_keys:
                n[k] = n.get(k, 0) + 1
        ouvertes += sum(v == 1 for v in n.values())
        nm += sum(v > 2 for v in n.values())
        o.evaluated_get(dg).to_mesh_clear()
    arm = [o for o in bpy.data.objects if o.type == "ARMATURE"]
    img = [(i.name, i.size[0], i.size[1]) for i in bpy.data.images if i.size[0] > 0 and i.name != "Render Result"]
    return dict(triangles=tri, sommets=sommets, aretes_ouvertes=ouvertes, aretes_non_manifold=nm, objets=len(objs),
                materiaux=len({s.material.name for o in objs for s in o.material_slots if s.material}),
                os=sum(len(a.data.bones) for a in arm), textures=img)


def studio(objs):
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = int(os.environ.get("SAMPLES", "32"))
    sc.cycles.use_denoising = True
    sc.view_settings.view_transform = "Standard"
    w = bpy.data.worlds.new("CielComparatif")
    sc.world = w
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value = (0.32, 0.40, 0.55, 1)
    bg.inputs[1].default_value = 0.75
    for nom, force, rot in (("Cle", 2.6, (42, 0, -38)), ("Contre", 1.2, (60, 0, 150))):
        d = bpy.data.lights.new(nom, "SUN")
        d.energy = force
        o = bpy.data.objects.new(nom, d)
        sc.collection.objects.link(o)
        o.rotation_euler = [math.radians(a) for a in rot]
    cam = bpy.data.cameras.new("CamComparatif")
    co = bpy.data.objects.new("CamComparatif", cam)
    sc.collection.objects.link(co)
    cam.lens = 62
    sc.camera = co
    return sc, co


def main(chemin, nom, out, rot=0.0, res=640):
    t0 = time.time()
    os.makedirs(out, exist_ok=True)
    objs = charger(os.path.abspath(chemin))
    if rot:
        R = Matrix.Rotation(math.radians(rot), 4, "Z")
        for o in [o for o in bpy.data.objects if o.parent is None]:
            o.matrix_world = R @ o.matrix_world
        bpy.context.view_layer.update()
    sc, cam = studio(objs)
    lo, hi = boite(objs)
    c, r = (lo + hi) / 2, (hi - lo).length / 2
    cam.data.clip_end = r * 20
    sc.render.resolution_x = sc.render.resolution_y = res
    for n, (a, h) in ANGLES.items():
        d = V((math.sin(math.radians(a)), -math.cos(math.radians(a)), h)).normalized()
        cam.location = c + d * r * 3.1
        cam.rotation_euler = (c - cam.location).to_track_quat("-Z", "Y").to_euler()
        sc.render.filepath = os.path.abspath(os.path.join(out, f"{nom}_{n}.png"))
        bpy.ops.render.render(write_still=True)
    m = mesures(objs)
    m["dimensions"] = [round(x, 3) for x in (hi - lo)]
    json.dump(m, open(os.path.join(out, nom + ".json"), "w"), indent=1)
    print("MESURES", nom, json.dumps(m), round(time.time() - t0, 1), "s")


if "--" in sys.argv:
    a = sys.argv[sys.argv.index("--") + 1:]
    main(a[0], a[1], a[2], float(a[3]) if len(a) > 3 else 0.0)
