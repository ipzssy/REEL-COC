# Maquettes phase 9 : bibliothèque commune (matériaux à couleurs par face, décors à facettes, rendu).
# Repère : Roblox (x, y haut, z) -> Blender (x, -z, y). Les biomes vont vers -Z Roblox = +Y Blender.
import bpy, bmesh, math, random
from mathutils import Vector as V, Matrix, noise

ROOT = __file__.replace("\\", "/").rsplit("/blender/", 1)[0]
BL = ROOT + "/blender/"

def rb(x, y, z):
    return V((x, -z, y))

RESET_HOOKS = []
MATS = {}

def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    MATS.clear()
    for f in RESET_HOOKS:
        f()
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    p = bpy.context.preferences.addons["cycles"].preferences
    for t in ("OPTIX", "CUDA"):
        try:
            p.compute_device_type = t
            p.get_devices()
            for d in p.devices:
                d.use = d.type != "CPU"
            sc.cycles.device = "GPU"
            break
        except Exception:
            pass
    sc.cycles.samples = 64
    sc.cycles.use_denoising = True
    sc.cycles.max_bounces = 4
    sc.cycles.diffuse_bounces = 2
    sc.cycles.glossy_bounces = 2
    sc.cycles.transparent_max_bounces = 8
    sc.view_settings.view_transform = "AgX"
    sc.view_settings.look = "AgX - Punchy"
    sc.render.film_transparent = False
    return sc

def coll(name, hide=False):
    c = bpy.data.collections.get(name)
    if c is None:
        c = bpy.data.collections.new(name)
        bpy.context.scene.collection.children.link(c)
    if hide:
        c.hide_render = True
        c.hide_viewport = True
    return c

def link(o, c=None):
    (c or bpy.context.scene.collection).objects.link(o)
    return o

# ---------------- matériaux ----------------
MATS = {}

def _attr(nt, name="Col"):
    a = nt.nodes.new("ShaderNodeAttribute")
    a.attribute_name = name
    return a

def mat_vc(name="VC", rough=0.78, glow=0.0, metal=0.0, spec=0.35, coat=0.0):
    """Couleur lue dans l'attribut Col (une couleur par face) ; glow > 0 : émission de la même couleur."""
    key = (name, rough, glow, metal)
    if key in MATS:
        return MATS[key]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    a = _attr(nt)
    nt.links.new(a.outputs["Color"], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    b.inputs["Specular IOR Level"].default_value = spec
    if coat:
        b.inputs["Coat Weight"].default_value = coat
    if glow:
        nt.links.new(a.outputs["Color"], b.inputs["Emission Color"])
        b.inputs["Emission Strength"].default_value = glow
    MATS[key] = m
    return m

def mat_ground(name="Sol"):
    """Sol : couleur par sommet (Col) modulée par un bruit (taches d'herbe / de sable) + relief fin."""
    if name in MATS:
        return MATS[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    a = _attr(nt)
    nz = nt.nodes.new("ShaderNodeTexNoise")
    nz.inputs["Scale"].default_value = 0.045
    nz.inputs["Detail"].default_value = 6
    tc = nt.nodes.new("ShaderNodeTexCoord")
    nt.links.new(tc.outputs["Object"], nz.inputs["Vector"])
    ramp = nt.nodes.new("ShaderNodeMapRange")
    ramp.inputs["From Min"].default_value = 0.3
    ramp.inputs["From Max"].default_value = 0.7
    ramp.inputs["To Min"].default_value = 0.78
    ramp.inputs["To Max"].default_value = 1.18
    nt.links.new(nz.outputs["Fac"], ramp.inputs["Value"])
    mul = nt.nodes.new("ShaderNodeMix")
    mul.data_type = "RGBA"
    mul.blend_type = "MULTIPLY"
    mul.inputs["Factor"].default_value = 1.0
    nt.links.new(a.outputs["Color"], mul.inputs[6])
    nt.links.new(ramp.outputs["Result"], mul.inputs[7])
    nt.links.new(mul.outputs[2], b.inputs["Base Color"])
    b.inputs["Roughness"].default_value = 0.92
    b.inputs["Specular IOR Level"].default_value = 0.2
    bump = nt.nodes.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = 0.25
    nz2 = nt.nodes.new("ShaderNodeTexNoise")
    nz2.inputs["Scale"].default_value = 0.6
    nt.links.new(tc.outputs["Object"], nz2.inputs["Vector"])
    nt.links.new(nz2.outputs["Fac"], bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], b.inputs["Normal"])
    MATS[name] = m
    return m

def mat_emit(name, col, strength=6.0, alpha=1.0):
    key = (name, tuple(col), strength, alpha)
    if key in MATS:
        return MATS[key]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    for n in list(nt.nodes):
        nt.nodes.remove(n)
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs[0].default_value = (*col, 1)
    em.inputs[1].default_value = strength
    if alpha < 1:
        tr = nt.nodes.new("ShaderNodeBsdfTransparent")
        mix = nt.nodes.new("ShaderNodeMixShader")
        mix.inputs[0].default_value = alpha
        nt.links.new(tr.outputs[0], mix.inputs[1])
        nt.links.new(em.outputs[0], mix.inputs[2])
        nt.links.new(mix.outputs[0], out.inputs[0])
    else:
        nt.links.new(em.outputs[0], out.inputs[0])
    MATS[key] = m
    return m

def mat_water(name, col=(0.1, 0.45, 0.8), foam=0.0, emit=0.0):
    key = (name, tuple(col), foam, emit)
    if key in MATS:
        return MATS[key]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*col, 1)
    b.inputs["Roughness"].default_value = 0.06
    b.inputs["Coat Weight"].default_value = 0.4
    if emit:
        b.inputs["Emission Color"].default_value = (*col, 1)
        b.inputs["Emission Strength"].default_value = emit
    # vaguelettes
    tc = nt.nodes.new("ShaderNodeTexCoord")
    w = nt.nodes.new("ShaderNodeTexWave")
    w.inputs["Scale"].default_value = 0.08
    w.inputs["Distortion"].default_value = 6
    nt.links.new(tc.outputs["Object"], w.inputs["Vector"])
    bump = nt.nodes.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = 0.15
    nt.links.new(w.outputs["Fac"], bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], b.inputs["Normal"])
    MATS[key] = m
    return m

def mat_lava(name="Lave", c1=(1.0, 0.25, 0.02), c2=(1.0, 0.75, 0.15), dark=(0.08, 0.03, 0.02), strength=9.0):
    key = (name, c1, c2)
    if key in MATS:
        return MATS[key]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    tc = nt.nodes.new("ShaderNodeTexCoord")
    vo = nt.nodes.new("ShaderNodeTexVoronoi")
    vo.feature = "DISTANCE_TO_EDGE"
    vo.inputs["Scale"].default_value = 0.12
    nt.links.new(tc.outputs["Object"], vo.inputs["Vector"])
    cr = nt.nodes.new("ShaderNodeValToRGB")
    cr.color_ramp.elements[0].position = 0.0
    cr.color_ramp.elements[0].color = (*c2, 1)
    cr.color_ramp.elements[1].position = 0.12
    cr.color_ramp.elements[1].color = (*c1, 1)
    e = cr.color_ramp.elements.new(0.3)
    e.color = (*dark, 1)
    nt.links.new(vo.outputs["Distance"], cr.inputs["Fac"])
    nt.links.new(cr.outputs["Color"], b.inputs["Base Color"])
    nt.links.new(cr.outputs["Color"], b.inputs["Emission Color"])
    b.inputs["Emission Strength"].default_value = strength
    b.inputs["Roughness"].default_value = 0.6
    MATS[key] = m
    return m

# ---------------- géométrie à facettes ----------------
class Mesh:
    """Accumulateur bmesh : chaque ajout reçoit une couleur (attribut Col par coin)."""
    def __init__(self):
        self.bm = bmesh.new()
        self.col = self.bm.loops.layers.color.new("Col")
        self.mats = {}
        self.matlist = []

    def _paint(self, faces, col, mat=None):
        c = (*col, 1.0) if len(col) == 3 else col
        mi = 0
        if mat is not None:
            if mat.name not in self.mats:
                self.mats[mat.name] = len(self.matlist)
                self.matlist.append(mat)
            mi = self.mats[mat.name] + 1
        for f in faces:
            f.material_index = mi
            for l in f.loops:
                l[self.col] = c

    def add(self, geom_faces, col, mat=None):
        self._paint(geom_faces, col, mat)

    def ico(self, center, r, col, sub=1, sq=(1, 1, 1), jitter=0.12, seed=0, mat=None, rot=0.0):
        g = bmesh.ops.create_icosphere(self.bm, subdivisions=sub, radius=1.0)
        vs = g["verts"]
        rnd = random.Random(seed)
        for v in vs:
            v.co = V((v.co.x * sq[0], v.co.y * sq[1], v.co.z * sq[2])) * r * (1 + rnd.uniform(-jitter, jitter))
            if rot:
                v.co.rotate(Matrix.Rotation(rot, 3, "Z"))
            v.co += V(center)
        faces = list({f for v in vs for f in v.link_faces})
        self._paint(faces, col, mat)
        return faces

    def cyl(self, a, b, r1, r2, col, n=6, mat=None, cap=True):
        a, b = V(a), V(b)
        d = b - a
        L_ = d.length
        g = bmesh.ops.create_cone(self.bm, cap_ends=cap, cap_tris=False, segments=n, radius1=r1, radius2=max(r2, 0.0001), depth=L_)
        q = d.to_track_quat("Z", "Y")
        M = Matrix.Translation((a + b) / 2) @ q.to_matrix().to_4x4()
        bmesh.ops.transform(self.bm, matrix=M, verts=g["verts"])
        faces = list({f for v in g["verts"] for f in v.link_faces})
        self._paint(faces, col, mat)
        return faces

    def box(self, center, size, col, rot=0.0, mat=None, tilt=(0, 0)):
        g = bmesh.ops.create_cube(self.bm, size=1.0)
        M = Matrix.Translation(V(center)) @ Matrix.Rotation(rot, 4, "Z") @ Matrix.Rotation(tilt[0], 4, "X") @ Matrix.Rotation(tilt[1], 4, "Y") @ Matrix.Diagonal((*size, 1))
        bmesh.ops.transform(self.bm, matrix=M, verts=g["verts"])
        faces = list({f for v in g["verts"] for f in v.link_faces})
        self._paint(faces, col, mat)
        return faces

    def shard(self, base, tip, r, col, n=5, mat=None, twist=0.0):
        """Éclat (prisme pointu) : cristal, épine, corne."""
        base, tip = V(base), V(tip)
        d = tip - base
        q = d.to_track_quat("Z", "Y").to_matrix()
        ring = []
        for i in range(n):
            a = i / n * math.tau + twist
            ring.append(self.bm.verts.new(base + q @ V((math.cos(a) * r, math.sin(a) * r, 0))))
        mid = [self.bm.verts.new(base + q @ V((math.cos(i / n * math.tau + twist) * r * 0.9, math.sin(i / n * math.tau + twist) * r * 0.9, d.length * 0.72))) for i in range(n)]
        t = self.bm.verts.new(tip)
        faces = []
        for i in range(n):
            j = (i + 1) % n
            faces.append(self.bm.faces.new((ring[i], ring[j], mid[j], mid[i])))
            faces.append(self.bm.faces.new((mid[i], mid[j], t)))
        faces.append(self.bm.faces.new(list(reversed(ring))))
        self._paint(faces, col, mat)
        return faces

    def tube(self, pts, r, col, n=5, mat=None):
        out = []
        for a, b in zip(pts, pts[1:]):
            out += self.cyl(a, b, r, r, col, n, mat)
            r *= 0.97
        return out

    def disc(self, center, r, col, n=24, mat=None, z=0.0):
        g = bmesh.ops.create_circle(self.bm, cap_ends=True, segments=n, radius=r)
        bmesh.ops.translate(self.bm, verts=g["verts"], vec=V(center) + V((0, 0, z)))
        faces = list({f for v in g["verts"] for f in v.link_faces})
        self._paint(faces, col, mat)
        return faces

    def torus(self, center, R, r, col, n=24, m=6, mat=None, arc=1.0, rot=None):
        verts = []
        steps = n if arc >= 1 else n + 1
        for i in range(steps):
            a = i / n * math.tau * arc
            ring = []
            for j in range(m):
                b = j / m * math.tau
                p = V(((R + r * math.cos(b)) * math.cos(a), (R + r * math.cos(b)) * math.sin(a), r * math.sin(b)))
                if rot is not None:
                    p = rot @ p
                ring.append(self.bm.verts.new(V(center) + p))
            verts.append(ring)
        faces = []
        for i in range(n if arc >= 1 else n):
            r1, r2 = verts[i], verts[(i + 1) % len(verts)]
            for j in range(m):
                k = (j + 1) % m
                faces.append(self.bm.faces.new((r1[j], r2[j], r2[k], r1[k])))
        self._paint(faces, col, mat)
        return faces

    def obj(self, name, mat=None, c=None, smooth=False):
        me = bpy.data.meshes.new(name)
        self.bm.normal_update()
        self.bm.to_mesh(me)
        self.bm.free()
        me.materials.append(mat or mat_vc())
        for mm in self.matlist:
            me.materials.append(mm)
        for p in me.polygons:
            p.use_smooth = smooth
        o = bpy.data.objects.new(name, me)
        return link(o, c)

def obj_from(builder, name, c=None, **kw):
    m = Mesh()
    builder(m, **kw)
    return m.obj(name, c=c)

def inst(src, loc, rot=0.0, scale=1.0, c=None, tilt=(0.0, 0.0)):
    o = bpy.data.objects.new(src.name + "_i", src.data)
    o.location = V(loc)
    o.rotation_euler = (tilt[0], tilt[1], rot)
    o.scale = (scale,) * 3 if isinstance(scale, (int, float)) else scale
    return link(o, c)

def lerp3(a, b, t):
    return tuple(x + (y - x) * t for x, y in zip(a, b))

def shade(c, k):
    return tuple(min(1.0, x * k) for x in c)

def hexc(h):
    h = h.lstrip("#")
    return tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4))

# ---------------- dispersion par nœuds géométriques ----------------
def scatter(target, templates, density, seed=0, scale=(0.7, 1.4), name="Disp", attr="dens", align=False, zoff=0.0):
    """Disperse les objets modèles (collection cachée) sur `target`, densité = attribut de sommet `attr` × density."""
    cname = name + "_src"
    c = bpy.data.collections.get(cname) or bpy.data.collections.new(cname)
    for t in templates:
        if t.name not in c.objects:
            c.objects.link(t)
    ng = bpy.data.node_groups.new(name, "GeometryNodeTree")
    ng.interface.new_socket("Geometry", in_out="INPUT", socket_type="NodeSocketGeometry")
    ng.interface.new_socket("Geometry", in_out="OUTPUT", socket_type="NodeSocketGeometry")
    N, Lk = ng.nodes, ng.links
    gi = N.new("NodeGroupInput")
    go = N.new("NodeGroupOutput")
    dist = N.new("GeometryNodeDistributePointsOnFaces")
    dist.inputs["Seed"].default_value = seed
    na = N.new("GeometryNodeInputNamedAttribute")
    na.data_type = "FLOAT"
    na.inputs["Name"].default_value = attr
    mul = N.new("ShaderNodeMath")
    mul.operation = "MULTIPLY"
    mul.inputs[1].default_value = density
    Lk.new(na.outputs["Attribute"], mul.inputs[0])
    Lk.new(gi.outputs[0], dist.inputs["Mesh"])
    Lk.new(mul.outputs[0], dist.inputs["Density"])
    ci = N.new("GeometryNodeCollectionInfo")
    ci.inputs["Collection"].default_value = c
    ci.inputs["Separate Children"].default_value = True
    ci.inputs["Reset Children"].default_value = True
    iop = N.new("GeometryNodeInstanceOnPoints")
    iop.inputs["Pick Instance"].default_value = True
    Lk.new(dist.outputs["Points"], iop.inputs["Points"])
    Lk.new(ci.outputs[0], iop.inputs["Instance"])
    rv = N.new("FunctionNodeRandomValue")
    rv.data_type = "INT"
    rv.inputs[4].default_value = 0
    rv.inputs[5].default_value = len(templates) - 1
    rv.inputs["Seed"].default_value = seed + 1
    Lk.new(rv.outputs[2], iop.inputs["Instance Index"])
    rr = N.new("FunctionNodeRandomValue")
    rr.data_type = "FLOAT_VECTOR"
    rr.inputs[0].default_value = (0, 0, 0)
    rr.inputs[1].default_value = (0, 0, 6.283)
    rr.inputs["Seed"].default_value = seed + 2
    if align:
        al = N.new("FunctionNodeAlignEulerToVector")
        al.axis = "Z"
        Lk.new(dist.outputs["Normal"], al.inputs["Vector"])
        Lk.new(al.outputs[0], iop.inputs["Rotation"])
    else:
        Lk.new(rr.outputs[0], iop.inputs["Rotation"])
    rs = N.new("FunctionNodeRandomValue")
    rs.data_type = "FLOAT"
    rs.inputs[2].default_value = scale[0]
    rs.inputs[3].default_value = scale[1]
    rs.inputs["Seed"].default_value = seed + 3
    Lk.new(rs.outputs[1], iop.inputs["Scale"])
    out_geo = iop.outputs[0]
    if zoff:
        tr = N.new("GeometryNodeTranslateInstances")
        tr.inputs["Translation"].default_value = (0, 0, zoff)
        Lk.new(iop.outputs[0], tr.inputs["Instances"])
        out_geo = tr.outputs[0]
    j = N.new("GeometryNodeJoinGeometry")
    Lk.new(gi.outputs[0], j.inputs[0])
    Lk.new(out_geo, j.inputs[0])
    Lk.new(j.outputs[0], go.inputs[0])
    mod = target.modifiers.new(name, "NODES")
    mod.node_group = ng
    return mod

# ---------------- import des créatures (lots FBX des dragons et lézards) ----------------
_LOTS = None

def creature_index():
    global _LOTS
    import json, os
    f = BL + "scripts/monde9/creatures_lots.json"
    if _LOTS is None:
        _LOTS = json.load(open(f, encoding="utf-8")) if os.path.exists(f) else {}
    return _LOTS

_NEON = None

def _neon(name):
    global _NEON
    if _NEON is None:
        import json
        _NEON = {}
        for f, key in (("DRAGON_DATABASE.json", "dragons"), ("LIZARD_DATABASE.json", "lizards")):
            try:
                d = json.load(open(ROOT + "/" + f, encoding="utf-8"))
                for x in d.get(key, []):
                    if x.get("neonColor"):
                        _NEON[x["id"]] = x["neonColor"]
            except Exception as e:
                print("[monde9] base", f, e)
    c = _NEON.get(name)
    if isinstance(c, (list, tuple)):
        return tuple((v / 255) ** 2.2 if max(c) > 1 else v for v in c[:3])
    if isinstance(c, str):
        return hexc(c)
    return (0.6, 0.9, 1.0)

def _fix_textures(name, objs):
    """Les lots FBX pointent vers un dossier .fbm absent : on rebranche la palette (dragons) ou la texture du lézard."""
    import os
    for o in objs:
        if o.type != "MESH":
            continue
        for m in o.data.materials:
            if not m or not m.use_nodes:
                continue
            nt = m.node_tree
            if "Neon" in m.name or o.name.endswith("_Neon"):
                b = next((n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"), None)
                if b:
                    col = _neon(name)
                    b.inputs["Base Color"].default_value = (*col, 1)
                    b.inputs["Emission Color"].default_value = (*col, 1)
                    b.inputs["Emission Strength"].default_value = 8.0
                continue
            lz = BL + "lezards_v7/textures/" + name + ".png"
            if not any(n.type == "TEX_IMAGE" for n in nt.nodes) and os.path.exists(lz):
                b = next((n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"), None)
                if b:
                    tx = nt.nodes.new("ShaderNodeTexImage")
                    tx.image = bpy.data.images.load(lz, check_existing=True)
                    nt.links.new(tx.outputs["Color"], b.inputs["Base Color"])
                continue
            for n in nt.nodes:
                if n.type == "TEX_IMAGE" and n.image and not os.path.exists(bpy.path.abspath(n.image.filepath)):
                    base = os.path.basename(n.image.filepath)
                    for cand in (BL + "dragons_v3/" + base, BL + "lezards_v7/textures/" + name + ".png", BL + "lezards_v7/textures/" + base):
                        if os.path.exists(cand):
                            n.image = bpy.data.images.load(cand, check_existing=True)
                            break

def purge():
    """Libère les données orphelines des imports (mémoire vive limitée). Les matériaux en cache sont gardés."""
    keep = set(MATS.values())
    for coll_ in (bpy.data.meshes, bpy.data.armatures, bpy.data.actions, bpy.data.images, bpy.data.materials):
        for d in list(coll_):
            if d.users == 0 and d not in keep:
                coll_.remove(d)

def import_creature(name, loc, rot=0.0, scale=1.0, c=None, pose=None):
    """Importe une créature (dragon ou lézard) depuis son lot FBX, ne garde que ses objets, la place."""
    idx = creature_index()
    lot = idx.get(name)
    if lot is None:
        print("[monde9] créature inconnue", name)
        return None
    before = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=BL + lot, automatic_bone_orientation=False)
    new = [o for o in bpy.data.objects if o not in before]
    keep, drop = [], []
    names = {name, "Os_" + name, name + "_Neon"}
    for o in new:
        root = o
        while root.parent:
            root = root.parent
        (keep if (o.name.split(".")[0] in names or root.name.split(".")[0] in names) else drop).append(o)
    for o in drop:
        bpy.data.objects.remove(o, do_unlink=True)
    purge()
    arm = next((o for o in keep if o.type == "ARMATURE"), None) or (keep[0] if keep else None)
    if arm is None:
        return None
    for o in keep:
        for cc in list(o.users_collection):
            cc.objects.unlink(o)
        link(o, c)
    bpy.context.view_layer.update()
    for o in keep:
        if o is not arm and o.parent is None:
            mw = o.matrix_world.copy()
            o.parent = arm
            o.matrix_parent_inverse = arm.matrix_world.inverted()
    _fix_textures(name, keep)
    arm.animation_data_clear() if arm.animation_data else None
    arm.location = V(loc)
    arm.rotation_euler = (arm.rotation_euler.x, arm.rotation_euler.y, rot)
    arm.scale = arm.scale * scale
    if pose:
        pose(arm)
    return arm

# ---------------- ciel, lumière, brume, rendu ----------------
def sky(scene, sun_elev=38, sun_rot=-35, strength=1.0, tint=None, sun_energy=3.6, sun_col=(1.0, 0.94, 0.84), air=1.0, dust=1.0, ozone=1.0):
    w = bpy.data.worlds.new("Ciel")
    scene.world = w
    w.use_nodes = True
    nt = w.node_tree
    bg = nt.nodes["Background"]
    st = nt.nodes.new("ShaderNodeTexSky")
    try:
        st.sky_type = "NISHITA"
    except Exception:
        pass
    st.sun_elevation = math.radians(sun_elev)
    st.sun_rotation = math.radians(sun_rot)
    st.air_density = air
    st.dust_density = dust
    st.ozone_density = ozone
    st.sun_disc = False
    if tint:
        mx = nt.nodes.new("ShaderNodeMix")
        mx.data_type = "RGBA"
        mx.blend_type = "MULTIPLY"
        mx.inputs["Factor"].default_value = 1.0
        mx.inputs[7].default_value = (*tint, 1)
        nt.links.new(st.outputs[0], mx.inputs[6])
        nt.links.new(mx.outputs[2], bg.inputs[0])
    else:
        nt.links.new(st.outputs[0], bg.inputs[0])
    bg.inputs[1].default_value = strength
    sun = link(bpy.data.objects.new("Soleil", bpy.data.lights.new("Soleil", "SUN")))
    sun.data.energy = sun_energy
    sun.data.color = sun_col
    sun.data.angle = math.radians(3)
    sun.rotation_euler = (math.radians(90 - sun_elev), 0, math.radians(sun_rot + 90))
    return sun

def gradient_sky(scene, top, horizon, strength=1.0, stars=0.0, nebula=None):
    """Ciel stylisé (dégradé + étoiles + nébuleuse) pour les biomes sombres et cosmiques."""
    w = bpy.data.worlds.new("CielStyle")
    scene.world = w
    w.use_nodes = True
    nt = w.node_tree
    bg = nt.nodes["Background"]
    tc = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(tc.outputs["Generated"], sep.inputs[0])
    sep.location = (0, 0)
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].position = 0.0
    ramp.color_ramp.elements[0].color = (*horizon, 1)
    ramp.color_ramp.elements[1].position = 0.42
    ramp.color_ramp.elements[1].color = (*top, 1)
    nt.links.new(sep.outputs["Z"], ramp.inputs[0])
    col = ramp.outputs[0]
    if nebula:
        nz = nt.nodes.new("ShaderNodeTexNoise")
        nz.inputs["Scale"].default_value = 2.2
        nz.inputs["Detail"].default_value = 8
        nz.inputs["Distortion"].default_value = 1.2
        nt.links.new(tc.outputs["Generated"], nz.inputs["Vector"])
        cr = nt.nodes.new("ShaderNodeValToRGB")
        cr.color_ramp.elements[0].position = 0.5
        cr.color_ramp.elements[0].color = (0, 0, 0, 1)
        cr.color_ramp.elements[1].position = 0.78
        cr.color_ramp.elements[1].color = (*nebula, 1)
        nt.links.new(nz.outputs["Fac"], cr.inputs[0])
        ad = nt.nodes.new("ShaderNodeMix")
        ad.data_type = "RGBA"
        ad.blend_type = "ADD"
        ad.inputs["Factor"].default_value = 1.0
        nt.links.new(col, ad.inputs[6])
        nt.links.new(cr.outputs[0], ad.inputs[7])
        col = ad.outputs[2]
    if stars:
        vo = nt.nodes.new("ShaderNodeTexVoronoi")
        vo.inputs["Scale"].default_value = 420
        nt.links.new(tc.outputs["Generated"], vo.inputs["Vector"])
        cr2 = nt.nodes.new("ShaderNodeMapRange")
        cr2.inputs["From Min"].default_value = 0.0
        cr2.inputs["From Max"].default_value = 0.06
        cr2.inputs["To Min"].default_value = stars
        cr2.inputs["To Max"].default_value = 0.0
        cr2.clamp = True
        nt.links.new(vo.outputs["Distance"], cr2.inputs["Value"])
        ad2 = nt.nodes.new("ShaderNodeMix")
        ad2.data_type = "RGBA"
        ad2.blend_type = "ADD"
        ad2.inputs["Factor"].default_value = 1.0
        nt.links.new(col, ad2.inputs[6])
        nt.links.new(cr2.outputs["Result"], ad2.inputs[7])
        col = ad2.outputs[2]
    nt.links.new(col, bg.inputs[0])
    bg.inputs[1].default_value = strength

def add_sun(energy, col, elev, rot, name="Soleil"):
    sun = link(bpy.data.objects.new(name, bpy.data.lights.new(name, "SUN")))
    sun.data.energy = energy
    sun.data.color = col
    sun.data.angle = math.radians(4)
    sun.rotation_euler = (math.radians(90 - elev), 0, math.radians(rot + 90))
    return sun

def point(loc, energy, col, radius=2.0, c=None):
    l = link(bpy.data.objects.new("Lum", bpy.data.lights.new("Lum", "POINT")), c)
    l.data.energy = energy
    l.data.color = col
    l.data.shadow_soft_size = radius
    l.location = V(loc)
    return l

def compositor(scene, mist_col=(0.62, 0.78, 1.0), mist=0.22, mist_start=220, mist_depth=1600, glare=0.75, threshold=1.2):
    """Brume de profondeur (passe Mist) + halo (Glare)."""
    vl = scene.view_layers[0]
    vl.use_pass_mist = True
    w = scene.world
    w.mist_settings.start = mist_start
    w.mist_settings.depth = mist_depth
    w.mist_settings.falloff = "QUADRATIC"
    try:
        if hasattr(scene.render, "compositor_device"):
            scene.render.compositor_device = "CPU"
        if hasattr(scene, "compositing_node_group"):
            ng = bpy.data.node_groups.new("Compo", "CompositorNodeTree")
            scene.compositing_node_group = ng
            out = ng.nodes.new("NodeGroupOutput")
            ng.interface.new_socket("Image", in_out="OUTPUT", socket_type="NodeSocketColor")
        else:
            scene.use_nodes = True
            ng = scene.node_tree
            for n in list(ng.nodes):
                ng.nodes.remove(n)
            out = ng.nodes.new("CompositorNodeComposite")
        N, Lk = ng.nodes, ng.links
        rl = N.new("CompositorNodeRLayers")
        mx = N.new("CompositorNodeMixRGB")
        mx.blend_type = "MIX"
        mm = N.new("CompositorNodeMath")
        mm.operation = "MULTIPLY"
        mm.inputs[1].default_value = mist
        Lk.new(rl.outputs["Mist"], mm.inputs[0])
        Lk.new(mm.outputs[0], mx.inputs[0])
        Lk.new(rl.outputs["Image"], mx.inputs[1])
        mx.inputs[2].default_value = (*mist_col, 1)
        gl = N.new("CompositorNodeGlare")
        try:
            gl.glare_type = "FOG_GLOW"
        except Exception:
            pass
        for attr, val in (("quality", "HIGH"), ("mix", glare - 1), ("threshold", threshold), ("size", 8)):
            try:
                setattr(gl, attr, val)
            except Exception:
                pass
        for nm, val in (("Strength", glare), ("Threshold", threshold), ("Size", 0.6)):
            if nm in gl.inputs:
                try:
                    gl.inputs[nm].default_value = val
                except Exception:
                    pass
        Lk.new(mx.outputs[0], gl.inputs[0])
        Lk.new(gl.outputs[0], out.inputs[0])
    except Exception as e:
        print("[monde9] compositeur ignoré :", e)

def camera(scene, loc, target, lens=35, ortho=None):
    cam = scene.camera
    if not cam:
        cam = link(bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")))
        scene.camera = cam
    cam.data.clip_start = 0.5
    cam.data.clip_end = 20000
    if ortho:
        cam.data.type = "ORTHO"
        cam.data.ortho_scale = ortho
    else:
        cam.data.type = "PERSP"
        cam.data.lens = lens
    cam.location = V(loc)
    cam.rotation_euler = (V(target) - V(loc)).to_track_quat("-Z", "Y").to_euler()
    return cam

def render(scene, path, res=(1920, 1080), samples=None):
    if samples:
        scene.cycles.samples = samples
    scene.render.resolution_x, scene.render.resolution_y = res
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    print("[monde9] rendu", path)
