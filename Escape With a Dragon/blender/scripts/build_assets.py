"""Génération procédurale des premiers assets (Blender 5.x, exécutable sans interface).

    python blender/scripts/build_assets.py            # avec le module bpy (pip install bpy)
    blender -b -P blender/scripts/build_assets.py     # avec Blender installé

Produit pour chaque asset : exports/<Nom>.fbx (import Roblox Studio, 3D Importer) et previews/<Nom>.png.
Conventions Roblox : 1 unité Blender = 1 stud, Y-up à l'export FBX, origine au sol, faces avant -Y Blender
(= -Z Roblox). Matériaux simples (couleur de base) : la couleur finale est pilotée par SurfaceAppearance/Color
dans Roblox pour permettre les mutations sans dupliquer les maillages.
"""
import math
import pathlib
import bpy
import bmesh
from mathutils import Vector, Matrix

ROOT = pathlib.Path(__file__).resolve().parents[1]
EXPORTS = ROOT / "exports"
PREVIEWS = ROOT / "previews"
EXPORTS.mkdir(exist_ok=True)
PREVIEWS.mkdir(exist_ok=True)


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def mat(name, rgb, emission=0.0, rough=0.45, metal=0.0):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = m.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*rgb, 1)
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    if emission > 0:
        bsdf.inputs["Emission Color"].default_value = (*rgb, 1)
        bsdf.inputs["Emission Strength"].default_value = emission
    return m


def shade(obj, m, subdiv=2):
    obj.data.materials.append(m)
    for p in obj.data.polygons:
        p.use_smooth = True
    if subdiv:
        mod = obj.modifiers.new("Subd", "SUBSURF")
        mod.levels = subdiv
        mod.render_levels = subdiv
    return obj


def sphere(name, loc, scale, m, subdiv=1, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, location=loc, rotation=rot)
    o = bpy.context.active_object
    o.name = name
    o.scale = scale
    return shade(o, m, subdiv)


def cone(name, loc, r1, r2, depth, m, rot=(0, 0, 0), verts=12):
    bpy.ops.mesh.primitive_cone_add(vertices=verts, radius1=r1, radius2=r2, depth=depth, location=loc, rotation=rot)
    o = bpy.context.active_object
    o.name = name
    return shade(o, m, 1)


def wing(name, side, m, span=3.2):
    """Aile membraneuse : 4 doigts + membrane, légèrement cambrée."""
    bm = bmesh.new()
    root = Vector((side * 0.6, 0.1, 1.7))
    tips = [Vector((side * span * 0.9, -0.2, 4.6)), Vector((side * span, 0.8, 3.6)),
            Vector((side * span * 0.85, 1.7, 2.6)), Vector((side * span * 0.5, 2.0, 1.9))]
    vr = bm.verts.new(root)
    vt = [bm.verts.new(t) for t in tips]
    # creux de membrane entre les doigts
    vm = [bm.verts.new((tips[i] + tips[i + 1]) / 2 + Vector((-side * 0.35, 0.15, -0.25))) for i in range(3)]
    for i in range(3):
        bm.faces.new((vr, vt[i], vm[i]))
        bm.faces.new((vr, vm[i], vt[i + 1]))
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(o)
    sol = o.modifiers.new("Epaisseur", "SOLIDIFY")
    sol.thickness = 0.06
    return shade(o, m, 1)


def join(objs, name):
    for o in bpy.context.selected_objects:
        o.select_set(False)
    for o in objs:
        o.select_set(True)
        bpy.context.view_layer.objects.active = o
        for mod in list(o.modifiers):
            bpy.ops.object.modifier_apply(modifier=mod.name)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    o = bpy.context.active_object
    o.name = name
    bpy.ops.object.origin_set(type="ORIGIN_CURSOR")
    return o


def stats(o):
    return len(o.data.polygons)


def export(o, name):
    for x in bpy.context.selected_objects:
        x.select_set(False)
    o.select_set(True)
    bpy.ops.export_scene.fbx(filepath=str(EXPORTS / f"{name}.fbx"), use_selection=True, axis_forward="-Z",
                             axis_up="Y", apply_unit_scale=True, mesh_smooth_type="FACE", add_leaf_bones=False)


def render(name, target=Vector((0, 0, 1.4)), dist=11, height=4.5, size=(900, 700)):
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 48
    scene.cycles.device = "CPU"
    scene.render.resolution_x, scene.render.resolution_y = size
    scene.render.film_transparent = False
    scene.view_settings.view_transform = "Standard"  # couleurs saturées type Roblox
    world = bpy.data.worlds.new("Ciel")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs[0].default_value = (0.55, 0.75, 1.0, 1)
    world.node_tree.nodes["Background"].inputs[1].default_value = 0.9
    scene.world = world
    bpy.ops.object.light_add(type="SUN", location=(4, -6, 10))
    sun = bpy.context.active_object
    sun.data.energy = 3.5
    sun.rotation_euler = (math.radians(50), 0, math.radians(30))
    bpy.ops.mesh.primitive_plane_add(size=60, location=(0, 0, 0))
    ground = bpy.context.active_object
    ground.data.materials.append(mat("Sol", (0.45, 0.8, 0.35), rough=0.9))
    cam_loc = target + Vector((dist * 0.6, -dist, height))
    bpy.ops.object.camera_add(location=cam_loc)
    cam = bpy.context.active_object
    direction = target - cam_loc
    cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    scene.camera = cam
    scene.render.filepath = str(PREVIEWS / f"{name}.png")
    bpy.ops.render.render(write_still=True)


# ---------------------------------------------------------------- Dragon quadrupède (rig de base)
def build_dragon_quadrupede(name="Dragon_Quadrupede", body_rgb=(0.95, 0.35, 0.12), belly_rgb=(1.0, 0.82, 0.45),
                            wing_rgb=(0.75, 0.18, 0.08), horn_rgb=(1.0, 0.95, 0.8)):
    reset()
    bpy.context.scene.cursor.location = (0, 0, 0)
    mb, mv, mw, mh = mat("Corps", body_rgb), mat("Ventre", belly_rgb), mat("Ailes", wing_rgb), mat("Cornes", horn_rgb, rough=0.3)
    eye_w, eye_p = mat("OeilBlanc", (1, 1, 1), emission=0.3), mat("Pupille", (0.05, 0.03, 0.1))
    parts = []
    # Corps (avant = -Y)
    parts.append(sphere("Torse", (0, 0.2, 1.5), (0.95, 1.55, 0.85), mb, 1))
    parts.append(sphere("Ventre", (0, 0.1, 1.15), (0.7, 1.25, 0.55), mv, 1))
    # Cou + tête chibi (grosse tête = lisibilité Roblox)
    parts.append(cone("Cou", (0, -1.2, 2.2), 0.55, 0.38, 1.4, mb, rot=(math.radians(-50), 0, 0)))
    parts.append(sphere("Tete", (0, -1.85, 2.95), (0.78, 0.85, 0.7), mb, 1))
    parts.append(sphere("Museau", (0, -2.55, 2.75), (0.5, 0.5, 0.38), mv, 1))
    for s in (-1, 1):
        parts.append(sphere(f"Narine{s}", (s * 0.18, -2.98, 2.88), (0.07, 0.05, 0.05), eye_p, 0))
        parts.append(sphere(f"Oeil{s}", (s * 0.36, -2.38, 3.18), (0.22, 0.16, 0.24), eye_w, 1))
        parts.append(sphere(f"Pupille{s}", (s * 0.4, -2.52, 3.2), (0.11, 0.06, 0.14), eye_p, 1))
        # Cornes courbes vers l'arrière
        parts.append(cone(f"Corne{s}", (s * 0.35, -1.55, 3.6), 0.16, 0.02, 0.9, mh, rot=(math.radians(-35), s * math.radians(12), 0)))
        parts.append(cone(f"Oreille{s}", (s * 0.62, -1.6, 3.2), 0.12, 0.01, 0.5, mw, rot=(math.radians(-20), s * math.radians(55), 0)))
        # Pattes (4) avec griffes
        for y in (-0.7, 1.1):
            parts.append(sphere(f"Cuisse{s}{y}", (s * 0.75, y, 0.95), (0.33, 0.38, 0.5), mb, 1))
            parts.append(cone(f"Patte{s}{y}", (s * 0.8, y - 0.05, 0.45), 0.26, 0.2, 0.7, mb))
            parts.append(sphere(f"Pied{s}{y}", (s * 0.8, y - 0.15, 0.12), (0.3, 0.38, 0.14), mv, 1))
        parts.append(wing(f"Aile{s}", s, mw))
    # Queue : chaîne de segments décroissants + pointe en flèche
    for i in range(7):
        t = i / 6
        parts.append(sphere(f"Queue{i}", (math.sin(t * 2.2) * 0.5, 1.6 + i * 0.55, 1.2 - t * 0.7), (0.45 - t * 0.32,) * 3, mb, 1))
    parts.append(cone("PointeQueue", (math.sin(2.2) * 0.5, 5.35, 0.5), 0.35, 0.0, 0.7, mh, rot=(math.radians(-95), 0, 0), verts=4))
    # Épines dorsales
    for i in range(6):
        parts.append(cone(f"Epine{i}", (0, -0.6 + i * 0.5, 2.3 - abs(i - 2) * 0.05), 0.22, 0.0, 0.7, mw, rot=(math.radians(15), 0, 0), verts=6))
    o = join(parts, name)
    bpy.ops.object.modifier_add(type="TRIANGULATE")
    bpy.ops.object.modifier_apply(modifier="Triangulate")
    # Budget Roblox : 20 000 triangles max par maillage ; cible 9 000 pour 84 dragons simultanés (+ LOD)
    dec = o.modifiers.new("Budget", "DECIMATE")
    dec.ratio = min(1.0, 9000 / max(1, stats(o)))
    bpy.ops.object.modifier_apply(modifier="Budget")
    print(f"STATS {name}: {stats(o)} triangles (limite Roblox 20 000)")
    export(o, name)
    render(name, target=Vector((0, 0.6, 2.0)), dist=10, height=4.5)
    return o


def build_egg(name="Oeuf_Base", rgb=(0.95, 0.85, 0.35), spot=(0.85, 0.4, 0.95)):
    reset()
    me, ms = mat("Coquille", rgb, rough=0.35), mat("Taches", spot, emission=0.6)
    parts = [sphere("Coquille", (0, 0, 1.3), (1.0, 1.0, 1.32), me, 2)]
    for i in range(7):
        a = i * 2.4
        z = 0.7 + (i % 3) * 0.55
        r = math.sqrt(max(0.05, 1 - ((z - 1.3) / 1.32) ** 2))
        parts.append(sphere(f"Tache{i}", (math.cos(a) * r * 0.98, math.sin(a) * r * 0.98, z), (0.18, 0.18, 0.14), ms, 1))
    o = join(parts, name)
    export(o, name)
    render(name, target=Vector((0, 0, 1.2)), dist=5, height=2.2, size=(600, 600))


def build_funnel(name="Entonnoir"):
    reset()
    mg, mc = mat("Or", (1.0, 0.75, 0.2), rough=0.25, metal=0.8), mat("Cristal", (0.6, 0.4, 1.0), emission=2.0)
    parts = [cone("Cuve", (0, 0, 4), 4.2, 0.9, 3.2, mg, rot=(math.pi, 0, 0), verts=24),
             cone("Bec", (0, 0, 1.6), 0.9, 0.7, 1.8, mg, verts=16)]
    bpy.ops.mesh.primitive_torus_add(major_radius=4.2, minor_radius=0.28, location=(0, 0, 5.6))
    rim = bpy.context.active_object
    parts.append(shade(rim, mg, 1))
    for i in range(6):
        a = i * math.tau / 6
        parts.append(cone(f"Cristal{i}", (math.cos(a) * 4.2, math.sin(a) * 4.2, 6.2), 0.35, 0.0, 1.2, mc, verts=6))
    o = join(parts, name)
    export(o, name)
    render(name, target=Vector((0, 0, 3)), dist=14, height=8, size=(700, 600))


def build_orb(name="Orbe"):
    reset()
    m = mat("Energie", (1.0, 0.55, 0.15), emission=4.0)
    o = sphere("Orbe", (0, 0, 1), (0.7, 0.7, 0.7), m, 1)
    o.name = name
    export(o, name)


if __name__ == "__main__":
    build_dragon_quadrupede()
    build_egg()
    build_funnel()
    build_orb()
    print("OK : exports ->", EXPORTS)
