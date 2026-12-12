# -*- coding: utf-8 -*-
"""Phase 9, lot 3 : export des 12 gardiens V2 (validés) vers Roblox.

Usage : blender.exe -b -P blender/scripts/monde9/export_gardiens.py -- [numéros...]
Pour chaque gardien : parties rigides animables (Corps, AileG, AileD, Lueur_*), texture de couleur cuite (1024 px),
FBX + PNG dans blender/exports/gardiens9/, et gardiens9.json (charnières des ailes, tailles, triangles).
Animation en jeu : procédurale (GuardianFx), aucune armature. Couleurs par face -> texture (Roblox n'affiche pas
les couleurs de sommet de façon fiable). Faces émissives -> MeshParts Neon séparées (Lueur_<hex>).
"""
import sys, os, json, math
sys.path.insert(0, os.path.dirname(__file__))
import bpy, bmesh
from mathutils import Matrix, Vector as V
import lib9 as L
import archi9 as A
import gardiens9 as G9

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
WHICH = [int(a) for a in argv] or list(range(1, 13))
OUT = L.BL + "exports/gardiens9/"
os.makedirs(OUT, exist_ok=True)
MAX_TRIS = 18000

# ---- interception des ailes pendant build() : elles deviennent des maillages à part, côté par côté ----
_wing0 = G9.wing
_merge00 = A._merge


def _merge0(m, sub, M):
    """archi9._merge remet tous les matériaux à 0 (les yeux perdaient leur lueur) : on les conserve."""
    idx = [f.material_index for f in sub.bm.faces]
    before = set(m.bm.faces)
    _merge00(m, sub, M)
    new = [f for f in m.bm.faces if f not in before]
    if len(new) != len(idx):
        return
    for f, k in zip(new, idx):
        if k > 0 and k - 1 < len(sub.matlist):
            mat = sub.matlist[k - 1]
            if mat.name not in m.mats:
                m.mats[mat.name] = len(m.matlist)
                m.matlist.append(mat)
            f.material_index = m.mats[mat.name] + 1
CAP = {}


def _wing(G, spread):
    m = _wing0(G, spread)
    m._aile = True
    return m


_head0 = G9.head
HEAD = {"in": False}


def _head(G, pose):
    """La tête devient une pièce « Tete » et sa mâchoire une pièce « Machoire » (articulées en jeu)."""
    HEAD["in"] = True
    HEAD["jaw"] = None
    try:
        m = _head0(G, pose)
    finally:
        HEAD["in"] = False
    m._tete = True
    m._jaw = HEAD["jaw"]
    return m


def _merge(m, sub, M):
    if HEAD["in"] and HEAD.get("jaw") is None:
        HEAD["jaw"] = (sub, M.copy())  # première fusion dans head() : la mâchoire
        return
    if getattr(sub, "_tete", False):
        _merge0(CAP.setdefault("Tete", L.Mesh()), sub, M)
        if sub._jaw:
            jm, JM = sub._jaw
            _merge0(CAP.setdefault("Machoire", L.Mesh()), jm, M @ JM)
        return
    if getattr(sub, "_aile", False):
        side = "AileG" if M[0][0] < 0 else "AileD"
        tgt = CAP.setdefault(side, L.Mesh())
        CAP.setdefault("hinge_" + side, tuple(M.translation))
        _merge0(tgt, sub, M)
        return
    _merge0(m, sub, M)


G9.wing = _wing
G9.head = _head
A._merge = _merge


def emissive(mat):
    if not mat or not mat.use_nodes:
        return None
    for n in mat.node_tree.nodes:
        if n.type == "EMISSION":
            col = n.inputs["Color"].default_value
            if n.inputs["Strength"].default_value > 0.5:
                return tuple(col[:3])
        if n.type == "BSDF_PRINCIPLED":
            s = n.inputs.get("Emission Strength")
            if s and s.default_value > 0.5:
                return tuple(n.inputs["Emission Color"].default_value[:3])
    return None


def hexof(c):
    return "".join(f"{int(max(0, min(1, x)) ** (1 / 2.2) * 255):02x}" for x in c)


def split_emissive(o, prefix="Lueur"):
    """Sépare les faces à matériau émissif en objets Lueur_<hex> (Neon en jeu)."""
    out = []
    groups = {}
    for i, m in enumerate(o.data.materials):
        e = emissive(m)
        if e:
            groups.setdefault(hexof(e), []).append(i)
    for hx, idx in groups.items():
        bpy.ops.object.select_all(action="DESELECT")
        o.select_set(True)
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="DESELECT")
        bpy.ops.object.mode_set(mode="OBJECT")
        n = 0
        for p in o.data.polygons:
            p.select = p.material_index in idx
            n += p.select
        if n == 0:
            continue
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.separate(type="SELECTED")
        bpy.ops.object.mode_set(mode="OBJECT")
        new = [x for x in bpy.context.selected_objects if x != o][0]
        new.name = f"{prefix}_{hx}"
        out.append(new)
    return out


def double_side(o, t=0.06):
    mod = o.modifiers.new("Epaisseur", "SOLIDIFY")
    mod.thickness = t
    mod.offset = 0
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.modifier_apply(modifier=mod.name)


def tris(o):
    return sum(len(p.vertices) - 2 for p in o.data.polygons)


def limit(o):
    t = tris(o)
    if t > MAX_TRIS:
        mod = o.modifiers.new("Reduc", "DECIMATE")
        mod.ratio = MAX_TRIS / t * 0.97
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.modifier_apply(modifier=mod.name)
    return tris(o)


def bake(objs, name, size=1024):
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.samples = 4
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
        for uv in list(o.data.uv_layers):
            o.data.uv_layers.remove(uv)
        o.data.uv_layers.new(name="UV").active = True
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.003)
    bpy.ops.object.mode_set(mode="OBJECT")
    img = bpy.data.images.new(name + "_Couleur", size, size, alpha=False)
    img.colorspace_settings.name = "sRGB"
    for o in objs:
        for m in o.data.materials:
            nt = m.node_tree
            node = nt.nodes.get("BakeTarget") or nt.nodes.new("ShaderNodeTexImage")
            node.name = "BakeTarget"
            node.image = img
            nt.nodes.active = node
    b = sc.render.bake
    b.use_pass_direct = False
    b.use_pass_indirect = False
    b.use_pass_color = True
    b.margin = 4
    bpy.ops.object.bake(type="DIFFUSE")
    path = OUT + name + "_Couleur.png"
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    return path


def export(i):
    L.reset()
    CAP.clear()
    G = G9.get(i)
    m = G9.build(G, "repos")
    parts = [m.obj("Corps")]
    for side in ("AileG", "AileD"):
        if side in CAP:
            w = CAP[side].obj(side)
            double_side(w, 0.05 * G["size"])
            parts.append(w)
    for k in ("Tete", "Machoire"):
        if k in CAP:
            parts.append(CAP[k].obj(k))
    glow = []
    for p in list(parts):
        # les lueurs de la tête (yeux) la suivent : préfixe LueurTete / LueurMachoire
        glow += split_emissive(p, "Lueur" if p.name == "Corps" else "Lueur" + p.name)
    for p in parts + glow:
        bpy.context.view_layer.objects.active = p
        p.select_set(True)
    info = {"id": i, "nom": G["nom"], "parts": {}, "hinges": {}}
    for p in parts + glow:
        info["parts"][p.name] = limit(p)
    tex = bake(parts, f"Gardien{i}")
    # repère Roblox (x, y haut, z) <- Blender (x, -z?, y) : Blender (x, y, z) -> Roblox (x, z, -y)
    for side in ("AileG", "AileD"):
        h = CAP.get("hinge_" + side)
        if h:
            info["hinges"][side] = [h[0], h[2], -h[1]]
    for p in glow:
        info["parts"][p.name + "_couleur"] = p.name.split("_")[1][:6]
    # boîte englobante du corps (longueur avant-arrière = axe Y Blender)
    import itertools
    pts = [p.matrix_world @ v.co for p in parts for v in p.data.vertices]
    mn = [min(q[k] for q in pts) for k in range(3)]
    mx = [max(q[k] for q in pts) for k in range(3)]
    info["bbox_roblox"] = {"x": mx[0] - mn[0], "y": mx[2] - mn[2], "z": mx[1] - mn[1]}
    bpy.ops.object.select_all(action="DESELECT")
    for p in parts + glow:
        p.select_set(True)
    bpy.ops.export_scene.fbx(
        filepath=OUT + f"Gardien{i}.fbx",
        use_selection=True,
        object_types={"MESH"},
        apply_unit_scale=True,
        global_scale=0.25,  # aucune pièce > 2048 unités à l'import (sinon réduite seule)
        axis_forward="-Z",
        axis_up="Y",
        mesh_smooth_type="FACE",
        colors_type="NONE",  # Roblox multiplie la texture par les couleurs de sommets : sans cela, modèles 3 à 5 fois trop sombres
        path_mode="STRIP",
        embed_textures=False,
        bake_anim=False,
    )
    info["texture"] = os.path.basename(tex)
    info["corps_roblox_import"] = [round(x * 25, 1) for x in parts[0].dimensions]
    return info


res = {}
path = OUT + "gardiens9.json"
if os.path.exists(path):
    res = json.load(open(path, encoding="utf-8"))
for i in WHICH:
    res[str(i)] = export(i)
    print("GARDIEN", i, res[str(i)]["parts"])
json.dump(res, open(path, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("FINI")
