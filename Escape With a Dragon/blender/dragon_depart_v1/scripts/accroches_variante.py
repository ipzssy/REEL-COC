# Points d'accroche des ornements de mutation pour la variante (même méthode que blender/scripts/accroches.py),
# écrits dans accroches_proposees.txt : à recopier dans Accroches.luau SEULEMENT si la variante est adoptée.
import bpy, os
from mathutils import Vector as V
from mathutils.bvhtree import BVHTree
o = bpy.data.objects["Brindeflamme"]; me = o.data
arm = next(x for x in bpy.data.objects if x.type == "ARMATURE")
uv = me.uv_layers[0].data
vs = [v.co.copy() for v in me.vertices]
fs = [tuple(p.vertices) for p in me.polygons if uv[p.loop_indices[0]].uv[0] < 0.25]  # peau seulement (pas les ailes)
grand = max(max(v[i] for v in vs) - min(v[i] for v in vs) for i in range(3))
bvh = BVHTree.FromPolygons(vs, fs)
e = []
for n in ["Bassin", "Ventre", "Torse", "Cou1", "Tete", "Queue1", "Queue2", "Queue3", "Queue4"]:
    b = arm.data.bones[n]
    a, m = b.head_local.copy(), b.head_local.lerp(b.tail_local, .5)
    h, _, _, _ = bvh.ray_cast(m, V((0, 0, 1)))
    if h is None or (h - m).length > grand * .16:
        h = m + V((0, 0, grand * .05))
    q = (h - a) / grand
    e.append("\t\t%s = { %.3f, %.3f, %.3f }," % (n, -q.x, q.z, q.y))
out = os.path.join(os.path.dirname(bpy.data.filepath), "accroches_proposees.txt")
open(out, "w", encoding="utf-8", newline="\n").write(
    "-- PROPOSITION (variante BraiseMalicieuse) : NE PAS recopier tant que la variante n'est pas adoptée.\n"
    "-- Même format que src/ReplicatedStorage/Shared/Config/Accroches.luau (entrée Brindeflamme).\n"
    "\tBrindeflamme = {\n" + "\n".join(e) + "\n\t},\n")
print("[accroches]", out)
