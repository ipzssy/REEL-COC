# Outils communs pour les créatures (dragon, lézard) : maillage organique par modificateur Skin, squelette,
# pondération par segments d'os, animation par rotations en axes « monde », cuisson de textures, rendu, export.
# Exécuter avec Blender ≥ 4.2 (testé 5.3.1, module bpy) : voir dragon_final.py / lizard_final.py.
import math, os, bpy, bmesh
from mathutils import Vector, Quaternion, Matrix

# ---------- scène ----------
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    s.render.fps = 24
    return s

def link(obj):
    bpy.context.scene.collection.objects.link(obj)
    return obj

# ---------- matériaux ----------
def principled(name, color, rough=0.5, metal=0.0, emit=None, emit_strength=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*color, 1)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if emit:
        b.inputs["Emission Color"].default_value = (*emit, 1)
        b.inputs["Emission Strength"].default_value = emit_strength
    return m

def scaled_skin(name, top, belly, scale=18.0, bump=0.35, rough=0.45, belly_bands=True, belly_axis="Z", zwin=None):
    """Peau à écailles : cellules de Voronoï (couleur + relief), ventre plus clair à bandes selon la normale."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    n, l = nt.nodes, nt.links
    bsdf = n["Principled BSDF"]
    bsdf.inputs["Roughness"].default_value = rough
    tc = n.new("ShaderNodeTexCoord")
    vor = n.new("ShaderNodeTexVoronoi")
    vor.feature = "DISTANCE_TO_EDGE"
    vor.inputs["Scale"].default_value = scale
    l.new(tc.outputs["Object"], vor.inputs["Vector"])
    edge = n.new("ShaderNodeMapRange")
    edge.inputs["From Min"].default_value = 0.0
    edge.inputs["From Max"].default_value = 0.08
    l.new(vor.outputs["Distance"], edge.inputs["Value"])
    # Masque ventre : normale vers le bas
    geo = n.new("ShaderNodeNewGeometry")
    sep = n.new("ShaderNodeSeparateXYZ")
    l.new(geo.outputs["Normal"], sep.inputs["Vector"])
    bm = n.new("ShaderNodeMapRange")
    bm.inputs["From Min"].default_value = -0.15
    bm.inputs["From Max"].default_value = -0.55
    l.new(sep.outputs[belly_axis], bm.inputs["Value"])
    mask = bm.outputs["Result"]
    if zwin:
        # Fenêtre verticale (coordonnées objet) : ventre limité au torse pour les bipèdes
        sepo = n.new("ShaderNodeSeparateXYZ")
        l.new(tc.outputs["Object"], sepo.inputs["Vector"])
        lo = n.new("ShaderNodeMath"); lo.operation = "GREATER_THAN"; lo.inputs[1].default_value = zwin[0]
        hi = n.new("ShaderNodeMath"); hi.operation = "LESS_THAN"; hi.inputs[1].default_value = zwin[1]
        l.new(sepo.outputs["Z"], lo.inputs[0]); l.new(sepo.outputs["Z"], hi.inputs[0])
        m1 = n.new("ShaderNodeMath"); m1.operation = "MULTIPLY"
        l.new(lo.outputs[0], m1.inputs[0]); l.new(hi.outputs[0], m1.inputs[1])
        m2 = n.new("ShaderNodeMath"); m2.operation = "MULTIPLY"
        l.new(mask, m2.inputs[0]); l.new(m1.outputs[0], m2.inputs[1])
        mask = m2.outputs[0]
    mixc = n.new("ShaderNodeMix")
    mixc.data_type = "RGBA"
    mixc.inputs[6].default_value = (*top, 1)
    mixc.inputs[7].default_value = (*belly, 1)
    l.new(mask, mixc.inputs["Factor"])
    # Assombrir les joints d'écailles
    dark = n.new("ShaderNodeMix")
    dark.data_type = "RGBA"
    dark.blend_type = "MULTIPLY"
    l.new(mixc.outputs[2], dark.inputs[6])
    dark.inputs[7].default_value = (0.55, 0.5, 0.5, 1)
    inv = n.new("ShaderNodeMath")
    inv.operation = "SUBTRACT"
    inv.inputs[0].default_value = 1.0
    l.new(edge.outputs["Result"], inv.inputs[1])
    l.new(inv.outputs[0], dark.inputs["Factor"])
    l.new(dark.outputs[2], bsdf.inputs["Base Color"])
    bp = n.new("ShaderNodeBump")
    bp.inputs["Strength"].default_value = bump
    bp.inputs["Distance"].default_value = 0.02
    if belly_bands:
        # Bandes ventrales (plaques) : sinus sur Y local, actives seulement sous le ventre
        wave = n.new("ShaderNodeTexWave")
        wave.wave_type = "BANDS"
        wave.bands_direction = "Y"
        wave.inputs["Scale"].default_value = 2.2
        l.new(tc.outputs["Object"], wave.inputs["Vector"])
        h = n.new("ShaderNodeMix")
        h.data_type = "FLOAT"
        l.new(mask, h.inputs["Factor"])
        l.new(edge.outputs["Result"], h.inputs[2])
        l.new(wave.outputs["Fac"], h.inputs[3])
        l.new(h.outputs[0], bp.inputs["Height"])
    else:
        l.new(edge.outputs["Result"], bp.inputs["Height"])
    l.new(bp.outputs["Normal"], bsdf.inputs["Normal"])
    return m

# ---------- maillage organique ----------
def skin_mesh(name, verts, edges, radii, subdiv=2, root=0, mat=None):
    """verts: liste de Vector ; radii: (rx, ry) ou r par sommet. Retourne l'objet avec modificateurs APPLIQUÉS."""
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(v) for v in verts], edges, [])
    obj = link(bpy.data.objects.new(name, me))
    mod = obj.modifiers.new("Skin", "SKIN")
    mod.use_smooth_shade = True
    for i, r in enumerate(radii):
        rr = r if isinstance(r, tuple) else (r, r)
        me.skin_vertices[0].data[i].radius = rr
    me.skin_vertices[0].data[root].use_root = True
    if subdiv:
        sm = obj.modifiers.new("Sub", "SUBSURF")
        sm.levels = subdiv
        sm.render_levels = subdiv
    apply_all(obj)
    if mat:
        obj.data.materials.append(mat)
    return obj

def apply_all(obj):
    bpy.context.view_layer.objects.active = obj
    for o in bpy.context.view_layer.objects:
        o.select_set(o == obj)
    for m in list(obj.modifiers):
        bpy.ops.object.modifier_apply(modifier=m.name)

def chain(points, radii, name, mat, subdiv=2):
    edges = [(i, i + 1) for i in range(len(points) - 1)]
    return skin_mesh(name, points, edges, radii, subdiv, 0, mat)

def uv_sphere(name, center, scale, mat, seg=20, rings=12, rot=None):
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=rings, radius=1.0)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    obj = link(bpy.data.objects.new(name, me))
    obj.scale = scale
    obj.location = center
    if rot:
        obj.rotation_euler = rot
    for p in obj.data.polygons:
        p.use_smooth = True
    obj.data.materials.append(mat)
    bake_transform(obj)
    return obj

def cone(name, base, tip, r, mat, seg=10):
    """Cône orienté de base vers tip."""
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r, radius2=0.0, depth=1.0)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    obj = link(bpy.data.objects.new(name, me))
    d = Vector(tip) - Vector(base)
    obj.scale = (1, 1, d.length)
    obj.rotation_mode = "QUATERNION"
    obj.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(d.normalized())
    obj.location = Vector(base) + d * 0.5
    obj.data.materials.append(mat)
    bake_transform(obj)
    return obj

def bake_transform(obj):
    bpy.context.view_layer.objects.active = obj
    for o in bpy.context.view_layer.objects:
        o.select_set(o == obj)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

def mirror_x(obj, name=None):
    """Copie miroir (X → -X), normales recalculées."""
    me = obj.data.copy()
    me.transform(Matrix.Scale(-1, 4, (1, 0, 0)))
    me.flip_normals()
    o = link(bpy.data.objects.new(name or obj.name + ".R", me))
    for k, v in obj.items():
        o[k] = v
    return o

def join(objs, name):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.join()
    o = bpy.context.active_object
    o.name = name
    o.data.name = name
    return o

def tri_count(obj):
    return sum(len(p.vertices) - 2 for p in obj.data.polygons)

def decimate_to(obj, budget):
    t = tri_count(obj)
    if t > budget:
        m = obj.modifiers.new("Dec", "DECIMATE")
        m.ratio = budget / t
        apply_all(obj)
    return tri_count(obj)

# ---------- squelette ----------
def armature(name, bones):
    """bones: liste (nom, tête, queue, parent|None, connecté)."""
    arm = bpy.data.armatures.new(name)
    obj = link(bpy.data.objects.new(name, arm))
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.mode_set(mode="EDIT")
    for n, h, t, parent, conn in bones:
        eb = arm.edit_bones.new(n)
        eb.head, eb.tail = Vector(h), Vector(t)
        eb.roll = 0
        if parent:
            eb.parent = arm.edit_bones[parent]
            eb.use_connect = conn
    bpy.ops.object.mode_set(mode="OBJECT")
    return obj

def seg_dist(p, a, b):
    ab = b - a
    t = max(0.0, min(1.0, (p - a).dot(ab) / max(ab.length_squared, 1e-9)))
    return (a + ab * t - p).length

def weight_by_segments(mesh_obj, arm_obj, groups_of):
    """groups_of(vertex_co, island_tag) -> liste des os autorisés. Pondération 1/d^4 sur les 3 os les plus proches."""
    me = mesh_obj.data
    bones = {b.name: (b.head_local.copy(), b.tail_local.copy()) for b in arm_obj.data.bones}
    # lire les étiquettes AVANT de créer les groupes : créer un groupe de sommets réalloue les données du maillage
    # et une référence d'attribut prise avant/après peut alors lire des zéros (bug corrigé le 2026-12-10)
    attr = me.attributes.get("part")
    tags = [d.value for d in attr.data] if attr is not None else [0] * len(me.vertices)
    vg = {n: mesh_obj.vertex_groups.new(name=n) for n in bones}
    for v in me.vertices:
        allowed = groups_of(v.co, tags[v.index])
        ds = sorted(((seg_dist(v.co, *bones[n]), n) for n in allowed))[:3]
        ws = [(1.0 / max(d, 0.02) ** 4, n) for d, n in ds]
        tot = sum(w for w, _ in ws)
        for w, n in ws:
            if w / tot > 0.02:
                vg[n].add([v.index], w / tot, "REPLACE")
    mod = mesh_obj.modifiers.new("Armature", "ARMATURE")
    mod.object = arm_obj
    mesh_obj.parent = arm_obj

def tag_part(obj, value):
    a = obj.data.attributes.new("part", "INT", "POINT")
    for i in range(len(obj.data.vertices)):
        a.data[i].value = value

# ---------- animation ----------
class Poser:
    """Rotations exprimées en axes du repère du personnage (X droite, Y arrière, Z haut), converties en local d'os."""
    def __init__(self, arm_obj):
        self.arm = arm_obj
        for pb in arm_obj.pose.bones:
            pb.rotation_mode = "QUATERNION"

    def rot(self, bone, axis, deg):
        b = self.arm.data.bones[bone]
        ax = b.matrix_local.to_3x3().inverted() @ Vector(axis)
        return Quaternion(ax.normalized(), math.radians(deg))

    def key(self, frame, pose):
        """pose: {os: [(axe, degrés), ...]} ; les os absents reviennent au repos."""
        for pb in self.arm.pose.bones:
            q = Quaternion()
            for axis, deg in pose.get(pb.name, []):
                q = self.rot(pb.name, axis, deg) @ q
            pb.rotation_quaternion = q
            pb.keyframe_insert("rotation_quaternion", frame=frame)
        loc = pose.get("__root_loc")
        rb = self.arm.pose.bones[self.arm.data.bones[0].name]
        rb.location = Vector(loc) if loc else Vector()
        rb.keyframe_insert("location", frame=frame)

def new_action(arm_obj, name):
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    if not arm_obj.animation_data:
        arm_obj.animation_data_create()
    arm_obj.animation_data.action = act
    return act

def cyclic_ease(act):
    try:
        curves = act.fcurves
    except AttributeError:  # Blender 5 : actions en couches
        curves = [fc for layer in act.layers for strip in layer.strips for cb in strip.channelbags for fc in cb.fcurves]
    for fc in curves:
        for kp in fc.keyframe_points:
            kp.interpolation = "BEZIER"
            kp.handle_left_type = kp.handle_right_type = "AUTO_CLAMPED"

# ---------- cuisson (textures pour SurfaceAppearance Roblox) ----------
def bake_textures(obj, out_dir, base, size=1024):
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 8
    bpy.context.view_layer.objects.active = obj
    for o in bpy.context.view_layer.objects:
        o.select_set(o == obj)
    if not obj.data.uv_layers or obj.data.uv_layers.active is None:
        # maillage joint de pièces sans UV : nouvelle couche active, dépliage automatique
        for uv in list(obj.data.uv_layers):
            obj.data.uv_layers.remove(uv)
        obj.data.uv_layers.new(name="BakeUV").active = True
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.004)
        bpy.ops.object.mode_set(mode="OBJECT")
    out = {}
    for kind, btype in (("Color", "DIFFUSE"), ("Normal", "NORMAL"), ("Roughness", "ROUGHNESS")):
        img = bpy.data.images.new(f"{base}_{kind}", size, size, alpha=False)
        img.colorspace_settings.name = "sRGB" if kind == "Color" else "Non-Color"
        for m in obj.data.materials:
            nt = m.node_tree
            node = nt.nodes.get("BakeTarget") or nt.nodes.new("ShaderNodeTexImage")
            node.name = "BakeTarget"
            node.image = img
            nt.nodes.active = node
        if btype == "DIFFUSE":
            scene.render.bake.use_pass_direct = False
            scene.render.bake.use_pass_indirect = False
            scene.render.bake.use_pass_color = True
        scene.render.bake.margin = 6
        bpy.ops.object.bake(type=btype)
        path = os.path.join(out_dir, f"{base}_{kind}.png")
        img.filepath_raw = path
        img.file_format = "PNG"
        img.save()
        out[kind] = path
    for m in obj.data.materials:
        n = m.node_tree.nodes.get("BakeTarget")
        if n:
            m.node_tree.nodes.remove(n)
    return out

# ---------- rendu ----------
def studio(scene, sky=(0.55, 0.72, 1.0), strength=0.9):
    w = bpy.data.worlds.new("Ciel")
    scene.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (*sky, 1)
    bg.inputs[1].default_value = strength
    key = link(bpy.data.objects.new("Soleil", bpy.data.lights.new("Soleil", "SUN")))
    key.data.energy = 3.2
    key.data.angle = math.radians(8)
    key.rotation_euler = (math.radians(48), math.radians(12), math.radians(-35))
    rim = link(bpy.data.objects.new("Contre", bpy.data.lights.new("Contre", "SUN")))
    rim.data.energy = 1.6
    rim.data.color = (1.0, 0.85, 0.95)
    rim.rotation_euler = (math.radians(60), 0, math.radians(160))
    scene.render.engine = "CYCLES"
    scene.cycles.samples = 32
    scene.cycles.use_denoising = True
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    scene.render.film_transparent = False

def camera(scene, loc, target, lens=50):
    cam = scene.camera
    if not cam:
        cam = link(bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")))
        scene.camera = cam
    cam.data.lens = lens
    cam.location = Vector(loc)
    cam.rotation_euler = (Vector(target) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
    return cam

def ground_disc(mat, radius=8, z=0.0):
    bm = bmesh.new()
    bmesh.ops.create_circle(bm, cap_ends=True, segments=64, radius=radius)
    me = bpy.data.meshes.new("Sol")
    bm.to_mesh(me)
    bm.free()
    o = link(bpy.data.objects.new("Sol", me))
    o.location.z = z
    o.data.materials.append(mat)
    return o

def render(scene, path, res=(1024, 1024)):
    scene.render.resolution_x, scene.render.resolution_y = res
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)

def export_fbx(path, objs, actions=True):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.ops.export_scene.fbx(
        filepath=path,
        use_selection=True,
        object_types={"ARMATURE", "MESH"},
        add_leaf_bones=False,
        bake_anim=actions,
        bake_anim_use_all_actions=actions,
        bake_anim_use_nla_strips=False,
        bake_anim_force_startend_keying=True,
        apply_unit_scale=True,
        axis_forward="-Z",
        axis_up="Y",
        mesh_smooth_type="FACE",
        path_mode="COPY",
        embed_textures=False,
    )
