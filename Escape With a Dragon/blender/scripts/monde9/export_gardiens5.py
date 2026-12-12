# -*- coding: utf-8 -*-
"""Phase 9, lot 3 (V5) : export des 12 gardiens-boss sculptés (gardiens5.py) vers Roblox.

Usage : blender.exe -b -P blender/scripts/monde9/export_gardiens5.py -- [numéros...]
Sortie : blender/exports/gardiens5/Gardien<n>.fbx + Gardien<n>_Couleur.png + gardiens5.json.
Les V4 (exports/gardiens9, gardiens9.py) restent intactes pour revenir en arrière.

Pièces animées (GuardianFx) : Corps, Tete(2,3), Machoire(2,3), AileG/AileD, PatteAVG/AVD/ARG/ARD, Queue1/Queue2,
Anneaux ; lueurs Neon Lueur<Piece>_<hex>. Texture : couleur par face × écailles (Voronoï), cuite puis remise en sRGB. FBX sans couleurs de sommets (Roblox les multiplie par la texture).
"""
import sys, os, json, math
sys.path.insert(0, os.path.dirname(__file__))
import bpy
import lib9 as L
import gardiens5 as G5

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
WHICH = [int(a) for a in argv if a.isdigit()] or list(range(1, 13))
OUT = L.BL + "exports/gardiens5/"
os.makedirs(OUT, exist_ok=True)
MAX_TRIS = 18000  # limite Roblox : 20 000 triangles par MeshPart


def emissive(mat):
    if not mat or not mat.use_nodes:
        return None
    for n in mat.node_tree.nodes:
        if n.type == "EMISSION" and n.inputs["Strength"].default_value > 0.5:
            return tuple(n.inputs["Color"].default_value[:3])
        if n.type == "BSDF_PRINCIPLED":
            s = n.inputs.get("Emission Strength")
            if s and s.default_value > 0.5 and not n.inputs["Emission Color"].is_linked:
                return tuple(n.inputs["Emission Color"].default_value[:3])
    return None


def hexof(c):
    return "".join(f"{int(max(0, min(1, x)) ** (1 / 2.2) * 255):02x}" for x in c)


def select_only(objs):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]


def split_emissive(o, prefix):
    groups = {}
    for i, m in enumerate(o.data.materials):
        e = emissive(m)
        if e:
            groups.setdefault(hexof(e), []).append(i)
    out = []
    for hx, idx in groups.items():
        sel = [p.material_index in idx for p in o.data.polygons]
        if not any(sel):
            continue
        if all(sel):  # pièce entièrement lumineuse : on la garde, renommée
            o.name = f"{prefix}_{hx}"
            out.append(o)
            return out
        select_only([o])
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="DESELECT")
        bpy.ops.object.mode_set(mode="OBJECT")
        for p, s in zip(o.data.polygons, sel):
            p.select = s
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.separate(type="SELECTED")
        bpy.ops.object.mode_set(mode="OBJECT")
        new = [x for x in bpy.context.selected_objects if x != o][0]
        new.name = f"{prefix}_{hx}"
        out.append(new)
    return out


def solidify(o, t):
    mod = o.modifiers.new("Epaisseur", "SOLIDIFY")
    mod.thickness = t
    mod.offset = 0
    select_only([o])
    bpy.ops.object.modifier_apply(modifier=mod.name)


def tris(o):
    return sum(len(p.vertices) - 2 for p in o.data.polygons)


def limit(o):
    t = tris(o)
    if t > MAX_TRIS:
        mod = o.modifiers.new("Reduc", "DECIMATE")
        mod.ratio = MAX_TRIS / t * 0.97
        select_only([o])
        bpy.ops.object.modifier_apply(modifier=mod.name)
    return tris(o)


def bake(objs, name, size=1024):
    """Couleur (diffuse) × occlusion ambiante, cuites dans une seule texture."""
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    select_only(objs)
    for o in objs:
        for uv in list(o.data.uv_layers):
            o.data.uv_layers.remove(uv)
        o.data.uv_layers.new(name="UV").active = True
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.002)
    bpy.ops.object.mode_set(mode="OBJECT")
    imgs = {}
    for kind in ("DIFFUSE",):
        img = bpy.data.images.new(f"{name}_{kind}", size, size, alpha=False)
        img.colorspace_settings.name = "sRGB" if kind == "DIFFUSE" else "Non-Color"
        for o in objs:
            for m in o.data.materials:
                nt = m.node_tree
                node = nt.nodes.get("BakeTarget") or nt.nodes.new("ShaderNodeTexImage")
                node.name = "BakeTarget"
                node.image = img
                nt.nodes.active = node
        b = sc.render.bake
        b.margin = 4
        if kind == "DIFFUSE":
            sc.cycles.samples = 4
            b.use_pass_direct = False
            b.use_pass_indirect = False
            b.use_pass_color = True
        else:
            sc.cycles.samples = 24
            sc.world = sc.world or bpy.data.worlds.new("Monde")
        bpy.ops.object.bake(type=kind)
        imgs[kind] = img
    paths = {}
    for kind, img in imgs.items():
        paths[kind] = OUT + f"_{name}_{kind}.png"
        img.filepath_raw = paths[kind]
        img.file_format = "PNG"
        img.save()
    return paths
    return path


def combine(paths, name):
    """Texture finale en sRGB (conversion hors de Blender)."""
    import subprocess
    out = OUT + name + "_Couleur.png"
    # la cuisson écrit des valeurs linéaires dans le PNG : on les remet en sRGB (sinon texture 2 à 3 fois trop sombre)
    code = ("from PIL import Image;import sys;d=Image.open(sys.argv[1]).convert('RGB');"
            "d.point(lambda v:int(255*(v/255)**(1/2.2)+0.5)).save(sys.argv[2])")
    subprocess.run(["python", "-c", code, paths["DIFFUSE"], out], check=True)
    if not os.environ.get('GARDER'):
        for p in paths.values():
            os.remove(p)
    return out


def export(i):
    L.reset()
    G = G5.get(i)
    P = G5.build(G)
    mat = G5.mat_scales("Ecailles%d" % i, 3.2 / G["size"])
    parts = []
    for name, m in P.p.items():
        o = m.obj(name, mat=mat)
        if name.startswith("Aile"):
            solidify(o, 0.05 * G["size"])
        parts.append(o)
    glow = []
    for p in list(parts):
        g = split_emissive(p, "Lueur" if p.name == "Corps" else "Lueur" + p.name)
        glow += [x for x in g if x is not p]
        if p in g:  # pièce entièrement lumineuse (rare)
            parts.remove(p)
            glow.append(p)
    info = {"id": i, "parts": {}}
    for p in parts + glow:
        info["parts"][p.name] = limit(p)
    paths = bake(parts, f"Gardien{i}")
    tex = combine(paths, f"Gardien{i}")
    pts = [p.matrix_world @ v.co for p in parts for v in p.data.vertices]
    mn = [min(q[k] for q in pts) for k in range(3)]
    mx = [max(q[k] for q in pts) for k in range(3)]
    info["bbox_blender"] = [round(mx[k] - mn[k], 2) for k in range(3)]
    info["triangles"] = sum(info["parts"].values())
    select_only(parts + glow)
    bpy.ops.export_scene.fbx(
        filepath=OUT + f"Gardien{i}.fbx",
        use_selection=True,
        object_types={"MESH"},
        apply_unit_scale=True,
        global_scale=0.25,
        axis_forward="-Z",
        axis_up="Y",
        mesh_smooth_type="FACE",
        colors_type="NONE",
        path_mode="STRIP",
        embed_textures=False,
        bake_anim=False,
    )
    info["texture"] = os.path.basename(tex)
    return info


res = {}
path = OUT + "gardiens5.json"
if os.path.exists(path):
    res = json.load(open(path, encoding="utf-8"))
for i in WHICH:
    res[str(i)] = export(i)
    print("GARDIEN", i, res[str(i)]["triangles"], sorted(res[str(i)]["parts"]))
    json.dump(res, open(path, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("FINI")
