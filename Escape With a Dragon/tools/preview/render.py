# Aperçu de fidélité : reconstruit les pièces Roblox exportées et rend des vues comparables aux maquettes.
# Reproduit les règles Roblox : Ball = sphère de diamètre min(taille), Cylinder = axe X, diamètre min(Y, Z).
import json, sys, math, bpy, mathutils
src, outdir = sys.argv[-2], sys.argv[-1]
parts = json.load(open(src))
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
mats = {}
def mat(c, t, m):
    key = (round(c[0], 3), round(c[1], 3), round(c[2], 3), round(t, 2), m)
    if key in mats: return mats[key]
    mt = bpy.data.materials.new(str(len(mats)))
    mt.use_nodes = True
    b = mt.node_tree.nodes["Principled BSDF"]
    lin = [x ** 2.2 for x in c]
    b.inputs["Base Color"].default_value = (*lin, 1)
    b.inputs["Roughness"].default_value = 0.35 if m in ("Foil", "Metal", "Glass", "Marble") else 0.8
    if m in ("Foil", "Metal"): b.inputs["Metallic"].default_value = 0.6
    if m == "Neon":
        b.inputs["Emission Color"].default_value = (*lin, 1)
        b.inputs["Emission Strength"].default_value = 3.0
    if t > 0.01:
        b.inputs["Alpha"].default_value = 1 - t
        mt.blend_method = "BLEND" if hasattr(mt, "blend_method") else None
    mats[key] = mt
    return mt
P = mathutils.Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0)))
protos = {}
def proto(kind):
    if kind in protos: return protos[kind]
    if kind == "Ball":
        bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=12, radius=0.5)
    elif kind == "Cylinder":
        bpy.ops.mesh.primitive_cylinder_add(vertices=24, radius=0.5, depth=1)
        bpy.context.active_object.data.transform(mathutils.Matrix.Rotation(math.pi / 2, 4, "Y"))
    elif kind == "Wedge":
        mesh = bpy.data.meshes.new("w")
        v = [(-.5, -.5, -.5), (.5, -.5, -.5), (-.5, .5, -.5), (.5, .5, -.5), (-.5, .5, .5), (.5, .5, .5)]
        # Roblox : pente montant vers -Z (avant). Repère local Roblox, converti plus bas.
        v = [(-.5, -.5, .5), (.5, -.5, .5), (-.5, -.5, -.5), (.5, -.5, -.5), (-.5, .5, .5), (.5, .5, .5)]
        f = [(0, 1, 3, 2), (0, 4, 5, 1), (2, 3, 5, 4), (0, 2, 4), (1, 5, 3)]
        mesh.from_pydata(v, [], f)
        o = bpy.data.objects.new("w", mesh)
        bpy.context.collection.objects.link(o)
    else:
        bpy.ops.mesh.primitive_cube_add(size=1)
    o = bpy.context.active_object if kind != "Wedge" else bpy.data.objects["w"]
    protos[kind] = o.data
    bpy.data.objects.remove(o)
    return protos[kind]
for i, p in enumerate(parts):
    kind = p["s"]
    sx, sy, sz = p["sz"]
    if kind == "Ball":
        d = min(sx, sy, sz); sx = sy = sz = d
    elif kind == "Cylinder":
        d = min(sy, sz); sy = sz = d
    if kind not in ("Ball", "Cylinder", "Wedge"): kind = "Block"
    o = bpy.data.objects.new(p["n"], proto(kind))
    bpy.context.collection.objects.link(o)
    R = mathutils.Matrix((p["r"][0:3], p["r"][3:6], p["r"][6:9]))
    Rb = P @ R @ P.transposed()
    x, y, z = p["p"]
    M = mathutils.Matrix.Translation((x, -z, y)) @ Rb.to_4x4() @ (P.to_4x4() @ mathutils.Matrix.Diagonal((sx, sy, sz, 1)) @ P.transposed().to_4x4())
    o.matrix_world = M
    o.data.materials.clear() if False else None
    o.active_material = None
    if o.data.users > 1:
        o.material_slots and None
    o.data.materials.append(mat(p["c"], p["t"], p["m"])) if not o.data.materials else None
    # matériau par objet (le maillage est partagé)
    o.material_slots[0].link = "OBJECT"
    o.material_slots[0].material = mat(p["c"], p["t"], p["m"])
world = bpy.data.worlds.new("W"); scene.world = world; world.use_nodes = True
bg = world.node_tree.nodes["Background"]; bg.inputs[0].default_value = (0.45, 0.65, 1.0, 1); bg.inputs[1].default_value = 1.0
sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN")); scene.collection.objects.link(sun)
sun.data.energy = 3.5; sun.rotation_euler = (math.radians(50), math.radians(10), math.radians(-30))
scene.render.engine = "CYCLES"; scene.cycles.samples = 24; scene.cycles.use_denoising = True
scene.view_settings.view_transform = "Standard"
scene.render.resolution_x, scene.render.resolution_y = 1280, 720
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); scene.collection.objects.link(cam); scene.camera = cam
cam.data.lens = 24; cam.data.clip_end = 5000
def shot(name, eye_rb, target_rb):
    e = mathutils.Vector((eye_rb[0], -eye_rb[2], eye_rb[1])); t = mathutils.Vector((target_rb[0], -target_rb[2], target_rb[1]))
    cam.location = e
    cam.rotation_euler = (t - e).to_track_quat("-Z", "Y").to_euler()
    scene.render.filepath = f"{outdir}/{name}.png"
    bpy.ops.render.render(write_still=True)
for spec in sys.argv[sys.argv.index("--") + 1:-2]:
    n, ex, ey, ez, tx, ty, tz = spec.split(",")
    shot(n, (float(ex), float(ey), float(ez)), (float(tx), float(ty), float(tz)))
