# -*- coding: utf-8 -*-
"""CQ V6, lot 2 (carte) : export des biomes des maquettes V2 (biomes9.py) vers Roblox.

Usage : blender.exe -b -P blender/scripts/monde9/export_monde9.py -- 1 2 3
Sortie : blender/exports/monde9/biome<i>/ : un FBX par modèle répété (exporté UNE fois, placé N fois) et par pièce
unique (relief, structure emblématique, arches...), + biome<i>.json (placements en repère Roblox).

Règles (CQ V6) :
- Décor VISUEL seulement : le sol et les collisions de jeu restent ceux de WorldBuilder (aucune trajectoire changée).
  Pour que les pieds restent au sol, le relief de la maquette est APLATI à y = 0 dans la zone jouable
  (|x| < 92, largeur du biome 200) puis remonte en douceur vers les falaises.
- Couleurs par sommet (attribut Col, sRGB) sans texture : aucun coût de texture, style à facettes conservé.
- Faces lumineuses (matériaux émissifs) séparées : Néon côté Roblox ; eau séparée : verre semi-transparent.
- Maillage <= 18 000 triangles par pièce (limite Roblox 20 000) : découpe sans couper de face.
- Herbes et fleurs dispersées par nœuds géométriques NON exportées (trop de triangles) : remplacées côté Roblox.
"""
import sys, os, json, math
sys.path.insert(0, os.path.dirname(__file__))
import bpy, bmesh
from mathutils import Vector as V, Matrix
import lib9 as L
import biomes9 as B
import cq10

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
WHICH = [int(a) for a in argv if a.isdigit()] or [1, 2, 3]
OUT = L.BL + "exports/monde9/"
MAX_TRIS = 18000
# CQ V7 (optimisation, mesures dans TESTS.md) : relief à grille de 6 (au lieu de 4 : 27 300 triangles par biome) et
# version allégée « L_… » des modèles répétés coûteux, affichée de loin par Monde9Lod (client).
TERRAIN_STEP = 6.0
LOD_MIN_TRIS = 120  # modèles répétés plus légers : pas de version allégée (masqués de loin, niveau 3)
LOD_RATIO = 0.3
FLAT_IN, FLAT_OUT = 92.0, 106.0
P = Matrix(((1, 0, 0), (0, 0, 1), (0, -1, 0)))  # Blender -> Roblox (x, z, -y)
PI = P.inverted()

# ---------- relief aplati dans la zone jouable ----------
_orig_height = B.height


def _flat_height(x, y, pr):
    h = _orig_height(x, y, pr)
    if y >= B.Y0:
        h *= B.sstep(FLAT_IN, FLAT_OUT, abs(x))
        h += cq10.creuse(x, y)  # CQ V10 : creux réels sous l'eau du marais et les rivières de lave
    return h


B.height = _flat_height  # height() inclut le plateau de la structure emblématique


# ---------- classes de matériau ----------
def mat_class(m):
    """'vc' (couleur par sommet), ('glow', hex) ou ('water', hex, alpha).
    Attention (audit F80) : la transparence d'une matière lumineuse n'est PAS exportée ; elle se règle dans le jeu, table
    VOILES de World/Monde9.luau, d'après le nom de la pièce. Une matière d'émission faible (≤ 0,5) sort opaque."""
    if not m or not m.use_nodes:
        return ("vc",)
    if m.name.startswith("VerreVC"):  # CQ V10 : verre à facettes multicolore (couleurs par sommet conservées)
        return ("verre",)
    if m.name.startswith("Lave"):  # CQ V8 : lave lumineuse (Néon) ; l'émission liée à une texture n'était pas reconnue
        return ("glow", "ff5a14")
    for n in m.node_tree.nodes:
        if n.type == "EMISSION" and n.inputs["Strength"].default_value > 0.5:
            return ("glow", hexof(n.inputs["Color"].default_value[:3]))
        if n.type == "BSDF_PRINCIPLED":
            s = n.inputs.get("Emission Strength")
            if s and s.default_value > 0.5 and not n.inputs["Emission Color"].is_linked:
                return ("glow", hexof(n.inputs["Emission Color"].default_value[:3]))
            tr = n.inputs.get("Transmission Weight")
            al = n.inputs.get("Alpha")
            if (tr and tr.default_value > 0.3) or (al and al.default_value < 0.95 and not al.is_linked):
                col = n.inputs["Base Color"].default_value[:3]
                return ("water", hexof(col), round(al.default_value if al else 0.5, 2))
    return ("vc",)


def hexof(c):
    return "".join(f"{int(max(0, min(1, x)) ** (1 / 2.2) * 255):02x}" for x in c)


def key_of(cls):
    return "_".join(str(x) for x in cls)


def tris_of(me):
    return sum(len(p.vertices) - 2 for p in me.polygons)


# ---------- découpe d'un maillage par classe et par taille ----------
def mesh_subsets(me, world=None):
    """Renvoie [(cls, bmesh)] : une copie par classe de matériau, transformée par `world` si donné."""
    classes = {}
    for idx, m in enumerate(me.materials):
        classes.setdefault(key_of(mat_class(m)), (mat_class(m), []))[1].append(idx)
    if not classes:
        classes = {"vc": (("vc",), [0])}
    out = []
    for k, (cls, idxs) in classes.items():
        bm = bmesh.new()
        bm.from_mesh(me)
        if world is not None:
            bm.transform(world)
        keep = set(idxs)
        dead = [f for f in bm.faces if f.material_index not in keep]
        if len(me.materials) == 0:
            dead = []
        bmesh.ops.delete(bm, geom=dead, context="FACES")
        if len(bm.faces) == 0:
            bm.free()
            continue
        out.append((cls, bm))
    return out


def split_bm(bm, limit=MAX_TRIS):
    """Coupe un bmesh en morceaux de moins de `limit` triangles (faces entières, axe le plus long)."""
    t = sum(len(f.verts) - 2 for f in bm.faces)
    if t <= limit:
        return [bm]
    cs = [f.calc_center_median() for f in bm.faces]
    mn = V((min(c.x for c in cs), min(c.y for c in cs), min(c.z for c in cs)))
    mx = V((max(c.x for c in cs), max(c.y for c in cs), max(c.z for c in cs)))
    ax = max(range(3), key=lambda k: mx[k] - mn[k])
    vals = sorted(c[ax] for c in cs)
    cut = vals[len(vals) // 2]
    halves = []
    for side in (0, 1):
        b2 = bm.copy()
        dead = [f for f in b2.faces if (f.calc_center_median()[ax] < cut) == (side == 0)]
        bmesh.ops.delete(b2, geom=dead, context="FACES")
        halves.append(b2)
    bm.free()
    return [p for h in halves for p in split_bm(h, limit)]


def bm_bbox(bm):
    xs = [v.co for v in bm.verts]
    mn = V((min(c.x for c in xs), min(c.y for c in xs), min(c.z for c in xs)))
    mx = V((max(c.x for c in xs), max(c.y for c in xs), max(c.z for c in xs)))
    return mn, mx


def write_fbx(bm, path, name):
    """Écrit le bmesh, recentré sur sa boîte, en FBX (couleurs sRGB). Renvoie (centre Blender, taille Blender, tris)."""
    mn, mx = bm_bbox(bm)
    c = (mn + mx) / 2
    bm.transform(Matrix.Translation(-c))
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    if "Col" in me.color_attributes:
        me.color_attributes.active_color = me.color_attributes["Col"]
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True)
    bpy.context.view_layer.objects.active = o
    bpy.ops.export_scene.fbx(
        filepath=path, use_selection=True, object_types={"MESH"}, apply_unit_scale=True, global_scale=1.0,
        axis_forward="-Z", axis_up="Y", mesh_smooth_type="FACE", colors_type="SRGB", path_mode="STRIP",
        embed_textures=False, use_mesh_modifiers=True, bake_anim=False,
    )
    t = tris_of(me)
    KEEP.append(o)  # gardé pour le FBX groupé du biome (un seul téléversement Roblox par biome)
    return c, mx - mn, t


def decimated(bm, ratio):
    """Copie allégée d'un bmesh (modificateur Decimate, couleurs par sommet interpolées)."""
    me = bpy.data.meshes.new("_lod_tmp")
    bm.to_mesh(me)
    o = bpy.data.objects.new("_lod_tmp", me)
    bpy.context.scene.collection.objects.link(o)
    mod = o.modifiers.new("dec", "DECIMATE")
    mod.ratio = ratio
    mod.use_collapse_triangulate = True
    me2 = bpy.data.meshes.new_from_object(o.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    out = bmesh.new()
    out.from_mesh(me2)
    bpy.data.objects.remove(o)
    bpy.data.meshes.remove(me)
    bpy.data.meshes.remove(me2)
    return out


def roblox_cf(center_b, rot_b):
    """CFrame Roblox [x, y, z, R00..R22] depuis un centre et une rotation Blender."""
    p = P @ center_b
    r = P @ rot_b @ PI
    return [round(p.x, 3), round(p.y, 3), round(p.z, 3)] + [round(r[i][j], 5) for i in range(3) for j in range(3)]


def roblox_size(size_b, scale_b=(1, 1, 1)):
    s = V((size_b.x * scale_b[0], size_b.y * scale_b[1], size_b.z * scale_b[2]))
    return [round(abs(s.x), 3), round(abs(s.z), 3), round(abs(s.y), 3)]


KEEP = []


def export_all(path):
    """Un FBX par biome contenant toutes les pièces (chacune centrée sur l'origine, nommée comme son FBX seul)."""
    bpy.ops.object.select_all(action="DESELECT")
    for o in KEEP:
        o.select_set(True)
    bpy.context.view_layer.objects.active = KEEP[0]
    bpy.ops.export_scene.fbx(
        filepath=path, use_selection=True, object_types={"MESH"}, apply_unit_scale=True, global_scale=1.0,
        axis_forward="-Z", axis_up="Y", mesh_smooth_type="FACE", colors_type="SRGB", path_mode="STRIP",
        embed_textures=False, use_mesh_modifiers=True, bake_anim=False,
    )
    for o in KEEP:
        me = o.data
        bpy.data.objects.remove(o)
        bpy.data.meshes.remove(me)
    KEEP.clear()


# ---------- export d'un biome ----------
def export_biome(i):
    L.reset()
    c = B.build_biome(i, scatter=False, detail=1.0, step=TERRAIN_STEP)
    # repaire du gardien creusé dans la falaise, SANS gardien figé (un seul gardien physique par biome)
    B.lair(i, c, side=1, with_dragon=False)
    d = OUT + f"biome{i}/"
    os.makedirs(d, exist_ok=True)
    for f in os.listdir(d):
        os.remove(d + f)
    dg = bpy.context.evaluated_depsgraph_get()
    hidden = {o.name for o in bpy.data.collections["Modeles"].all_objects} if "Modeles" in bpy.data.collections else set()
    groups = {}  # données de maillage partagées -> liste de matrices
    uniques = []
    for inst in dg.object_instances:
        ob = inst.object
        if ob.type != "MESH":
            continue
        src = inst.instance_object.original if inst.is_instance else ob.original
        if not inst.is_instance and src.name in hidden:
            continue
        if src.name.startswith("Particules"):
            continue  # poussières lumineuses : ParticleEmitter côté Roblox (WorldAmbience), pas de maillage
        me = src.data if src.type == "MESH" else None
        shared = me is not None and (inst.is_instance or me.users > 1 or src.name.endswith("_i"))
        if shared:
            groups.setdefault(me.name, (me, []))[1].append(inst.matrix_world.copy())
        else:
            # maillage évalué (modificateurs, textes 3D convertis) copié tant que le graphe est valide
            me2 = bpy.data.meshes.new_from_object(ob)
            uniques.append((src.name, me2, inst.matrix_world.copy()))
    info = {"biome": i, "templates": {}, "placements": [], "uniques": [], "flatZone": [FLAT_IN, FLAT_OUT]}
    total_tris, n_parts = 0, 0
    # modèles répétés : un FBX par classe de matériau, placés N fois
    for mname, (me, mats) in sorted(groups.items()):
        safe = "".join(ch if ch.isalnum() else "_" for ch in mname)
        for cls, bm in mesh_subsets(me):
            parts = split_bm(bm)
            for k, part in enumerate(parts):
                tname = f"M_{safe}_{key_of(cls)}" + (f"_{k}" if len(parts) > 1 else "")
                full_tris = sum(len(f.verts) - 2 for f in part.faces)
                low = decimated(part, max(LOD_RATIO, 40 / full_tris)) if full_tris >= LOD_MIN_TRIS else None
                cb, sb, t = write_fbx(part, d + tname + ".fbx", tname)
                info["templates"][tname] = {"fbx": tname + ".fbx", "tris": t, "class": list(cls), "count": len(mats)}
                variants = [(tname, cb, sb, 1 if low else 3)]
                if low:
                    lname = "L_" + tname[2:]
                    lcb, lsb, lt = write_fbx(low, d + lname + ".fbx", lname)
                    info["templates"][lname] = {"fbx": lname + ".fbx", "tris": lt, "class": list(cls), "count": len(mats), "lodOf": tname}
                    variants.append((lname, lcb, lsb, 2))
                for M in mats:
                    loc, rot, sca = M.decompose()
                    R = rot.to_matrix()
                    for vname, vcb, vsb, lvl in variants:
                        info["placements"].append({"t": vname, "cf": roblox_cf(M @ vcb, R), "size": roblox_size(vsb, sca), "lod": lvl})
                    total_tris += t
                    n_parts += 1
    # pièces uniques (relief, structures) : transformées dans le monde puis découpées
    for k0, (sname, sme, M) in enumerate(uniques):
        safe = "".join(ch if ch.isalnum() else "_" for ch in sname)
        for cls, bm in mesh_subsets(sme, M):
            parts = split_bm(bm)
            for k, part in enumerate(parts):
                uname = f"U_{safe}_{key_of(cls)}" + (f"_{k}" if len(parts) > 1 else "")
                cb, sb, t = write_fbx(part, d + uname + ".fbx", uname)
                info["uniques"].append({"t": uname, "fbx": uname + ".fbx", "tris": t, "class": list(cls),
                                        "cf": roblox_cf(cb, Matrix.Identity(3)), "size": roblox_size(sb)})
                total_tris += t
                n_parts += 1
    # lumières ponctuelles de la maquette -> PointLight Roblox (position, couleur, énergie)
    info["lights"] = []
    for o in bpy.data.objects:
        if o.type == "LIGHT" and o.data.type == "POINT":
            p = P @ o.matrix_world.translation
            info["lights"].append({"pos": [round(p.x, 2), round(p.y, 2), round(p.z, 2)],
                                   "color": hexof(o.data.color), "energy": round(o.data.energy, 1)})
    export_all(d + f"Biome{i:02d}_Tout.fbx")
    info["stats"] = {"triangles_affiches": total_tris, "pieces": n_parts, "fbx": len(info["templates"]) + len(info["uniques"])}
    # contrôle : hauteur du relief sur le chemin et aux nids (doit rester 0 dans la zone jouable)
    y0, y1 = B.biome_y(i)
    chk = [B.ground_z(x, y) for x in (-90, -62, -30, 0, 30, 62, 90) for y in range(int(y0), int(y1), 10)]
    info["stats"]["relief_zone_jouable_max"] = round(max(abs(h) for h in chk), 3)
    json.dump(info, open(d + f"biome{i}.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print(f"BIOME {i} : {info['stats']}")


for i in WHICH:
    export_biome(i)
