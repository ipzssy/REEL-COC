"""CQ V6 lot 2 : correction d'orientation des FBX groupés pour l'import Roblox (Open Cloud).
ATTENTION (2026-12-22) : ce miroir X est INCOMPLET. L'import Roblox de nos FBX (axis_forward=-Z, axis_up=Y) fait un
demi-tour (X et Z inversés) : avec le seul miroir X, chaque pièce reste retournée avant/arrière et ses faces regardent
vers l'intérieur. Les maillages en service ont été réparés dans Studio (tools/studio/install_monde9_endroit.luau) :
après tout nouvel import par ce script, relancer cette réparation sur les seules pièces importées.
Entrée : blender/exports/monde9/biome<i>/Biome<ii>_Tout.fbx ; sortie : Biome<ii>_Tout_RBX.fbx (l'original est conservé).
Second constat : le sol des maillages « U_Terrain* » (relief en grille) a ses faces tournées vers le bas une fois dans
Roblox (visible seulement par en dessous) ; on inverse donc aussi l'ordre de leurs faces.
Usage : blender -b -P blender/scripts/monde9/miroir_fbx_roblox.py -- 1 2 3"""
import os
import sys

import bmesh
import bpy
from mathutils import Matrix

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else ["1", "2", "3"]
for a in args:
    i = int(a)
    d = os.path.join(ROOT, "blender", "exports", "monde9", f"biome{i}")
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=os.path.join(d, f"Biome{i:02d}_Tout.fbx"), axis_forward="-Z", axis_up="Y")
    obs = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    for o in obs:
        o.data.transform(Matrix.Scale(-1, 4, (1, 0, 0)))  # miroir X des sommets, indices inchangés
        if o.name.startswith("U_Terrain"):
            bm = bmesh.new()
            bm.from_mesh(o.data)
            bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
            bm.to_mesh(o.data)
            bm.free()
        o.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]
    out = os.path.join(d, f"Biome{i:02d}_Tout_RBX.fbx")
    bpy.ops.export_scene.fbx(
        filepath=out, use_selection=True, object_types={"MESH"}, apply_unit_scale=True, global_scale=1.0,
        axis_forward="-Z", axis_up="Y", mesh_smooth_type="FACE", colors_type="SRGB", path_mode="STRIP",
        embed_textures=False, use_mesh_modifiers=True, bake_anim=False,
    )
    print(f"MIROIR biome {i} : {len(obs)} maillages, {sorted(o.name for o in obs)[:3]}... -> {out}")
