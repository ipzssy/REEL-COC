# Exporte les animations (actions) d'un .blend en fichiers d'animation Roblox (.rbxmx : KeyframeSequence),
# uploadables par Open Cloud (assetType "Animation") — l'import FBX par Open Cloud ne conserve PAS les animations.
# Usage : blender -b <fichier.blend> -P export_anims.py -- <dossier_sortie> [racine=Corps] [pas=2]
#
# Conventions :
#  * Roblox anime les os (Bone) d'un MeshPart avec Bone.Transform, appliqué dans le repère local de l'os, comme
#    pose_bone.matrix_basis dans Blender (l'export FBX garde l'orientation des os, axe principal Y).
#  * Les translations sont exprimées en unités FBX (cm -> ×100) : le modèle importé est à l'échelle ×100 puis réduit
#    par Model:ScaleTo, qui met aussi à l'échelle les animations jouées par l'Animator.
#  * Hiérarchie des Pose : <racine = MeshPart> > os racine > ... (même arborescence que les Bone importés).
import sys, os, json, math
import bpy
from xml.sax.saxutils import escape

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = os.path.abspath(argv[0] if argv else "anims")
ROOT_PART = argv[1] if len(argv) > 1 else "Corps"
STEP = int(argv[2]) if len(argv) > 2 else 2
UNIT = 100.0
os.makedirs(OUT, exist_ok=True)

arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
mesh_name = next((o.name for o in bpy.data.objects if o.type == "MESH" and o.parent == arm), arm.name)
fps = bpy.context.scene.render.fps / bpy.context.scene.render.fps_base
ref = [0]

def nid():
    ref[0] += 1
    return "RBX%08X" % ref[0]

def cf_xml(name, m):
    p = m.to_translation() * UNIT
    r = m.to_3x3().normalized()
    vals = [p.x, p.y, p.z, r[0][0], r[0][1], r[0][2], r[1][0], r[1][1], r[1][2], r[2][0], r[2][1], r[2][2]]
    tags = ["X", "Y", "Z", "R00", "R01", "R02", "R10", "R11", "R12", "R20", "R21", "R22"]
    inner = "".join(f"<{t}>{v:.6f}</{t}>" for t, v in zip(tags, vals))
    return f'<CoordinateFrame name="{name}">{inner}</CoordinateFrame>'

def pose_xml(name, matrix, children, weight=1.0):
    from mathutils import Matrix
    inner = "".join(children)
    return (f'<Item class="Pose" referent="{nid()}"><Properties>'
            f'<string name="Name">{escape(name)}</string>{cf_xml("CFrame", matrix)}'
            f'<token name="EasingDirection">0</token><token name="EasingStyle">0</token>'
            f'<float name="Weight">{weight}</float></Properties>{inner}</Item>')

# Repère d'os Roblox = repère d'os Blender tourné de 180° autour de Y (mesuré dans Studio le 2026-12-10 :
# CFrame relatif d'un os importé = F · (relatif Blender) · F avec F = diag(-1, 1, -1)).
from mathutils import Matrix as _M
FLIP = _M.Diagonal((-1.0, 1.0, -1.0, 1.0))

def bone_tree(pb):
    kids = [bone_tree(c) for c in pb.children]
    return pose_xml(pb.name, FLIP @ pb.matrix_basis @ FLIP, kids)

report = {}
for act in bpy.data.actions:
    arm.animation_data_create()
    arm.animation_data.action = act
    f0, f1 = int(act.frame_range[0]), int(act.frame_range[1])
    loop = act.name in ("Repos", "Vol", "Plane", "Nage", "Marche", "Course", "Transport", "Respiration", "Sommeil")
    frames = list(range(f0, f1 + 1, STEP))
    if frames[-1] != f1:
        frames.append(f1)
    keyframes = []
    from mathutils import Matrix
    for f in frames:
        bpy.context.scene.frame_set(f)
        roots = [bone_tree(pb) for pb in arm.pose.bones if pb.parent is None]
        root = pose_xml(ROOT_PART, Matrix.Identity(4), roots, 0.0)
        keyframes.append(
            f'<Item class="Keyframe" referent="{nid()}"><Properties><string name="Name">Keyframe</string>'
            f'<float name="Time">{(f - f0) / fps:.4f}</float></Properties>{root}</Item>')
    xml = ('<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" version="4">'
           f'<Item class="KeyframeSequence" referent="{nid()}"><Properties>'
           f'<string name="Name">{escape(act.name)}</string><bool name="Loop">{"true" if loop else "false"}</bool>'
           f'<token name="Priority">{2 if loop else 3}</token></Properties>{"".join(keyframes)}</Item></roblox>')
    path = os.path.join(OUT, f"{act.name}.rbxmx")
    with open(path, "w", encoding="utf-8") as fh:
        fh.write(xml)
    report[act.name] = {"frames": len(frames), "duree": round((f1 - f0) / fps, 3), "boucle": loop}
with open(os.path.join(OUT, "anims.json"), "w", encoding="utf-8") as fh:
    json.dump({"maillage": mesh_name, "fps": fps, "animations": report}, fh, indent=1, ensure_ascii=False)
print("[anims]", OUT, report)
