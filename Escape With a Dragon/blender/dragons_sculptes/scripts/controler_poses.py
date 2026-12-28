# Contrôle chiffré d'un dragon dans TOUTES les animations de sa famille : étirements, pièces qui entrent dans le corps, sol.
# Usage : blender -b <fichier.blend> -P controler_poses.py -- <sortie.json> [pas d'images = 4]
# Sert aussi sur le modèle actuel du jeu, pour comparer avant et après avec la même mesure.
import sys, json
import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

a = sys.argv[sys.argv.index("--") + 1:]
SORTIE, PAS = a[0], int(a[1]) if len(a) > 1 else 4
sc = bpy.context.scene
arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
NOM = arm.name[3:]
corps = bpy.data.objects[NOM]
for pb in arm.pose.bones:
    pb.rotation_mode = "QUATERNION"

me = corps.data
n = len(me.vertices)
E = np.zeros(len(me.edges) * 2, np.int32)
me.edges.foreach_get("vertices", E)
E = E.reshape(-1, 2)
F = [tuple(p.vertices) for p in me.polygons]
# pièces : composantes reliées par les arêtes (sommets confondus d'abord, le modèle actuel est en facettes séparées)
co = np.zeros(n * 3, np.float32)
me.vertices.foreach_get("co", co)
co = co.reshape(-1, 3)
_, lien = np.unique(np.round(co / 1e-3).astype(np.int64), axis=0, return_inverse=True)
lien = lien.ravel()
num = np.arange(lien.max() + 1)
for _ in range(400):
    x, y = num[lien[E[:, 0]]], num[lien[E[:, 1]]]
    m = np.minimum(x, y)
    neuf = num.copy()
    np.minimum.at(neuf, lien[E[:, 0]], m)
    np.minimum.at(neuf, lien[E[:, 1]], m)
    neuf = neuf[neuf]
    if (neuf == num).all():
        break
    num = neuf
piece = num[lien]
val, nb = np.unique(piece, return_counts=True)
gros = val[nb.argmax()]
du_corps = piece == gros
os_ = [g.name for g in corps.vertex_groups]
porte = [os_[max(v.groups, key=lambda g: g.weight).group] if v.groups else "" for v in me.vertices]
faces_corps = [f for f in F if du_corps[f[0]]]


def etat():
    ev = corps.evaluated_get(bpy.context.evaluated_depsgraph_get())
    m = ev.to_mesh()
    p = np.zeros(len(m.vertices) * 3, np.float32)
    m.vertices.foreach_get("co", p)
    ev.to_mesh_clear()
    return p.reshape(-1, 3)


def profondeur(P, ids):
    """Distance signée au corps (négatif = dedans)."""
    arbre = BVHTree.FromPolygons([Vector(q) for q in P], faces_corps)
    out = np.full(len(ids), 9.0)
    for k, i in enumerate(ids):
        loc, nor, _, d = arbre.find_nearest(Vector(P[i]), 3.0)
        if loc is not None:
            out[k] = d if (Vector(P[i]) - loc).dot(nor) >= 0 else -d
    return out


def poser(nom, image):
    act = bpy.data.actions.get(nom) if nom else None
    arm.animation_data_create()
    arm.animation_data.action = act
    if act and getattr(act, "slots", None) and len(act.slots):
        arm.animation_data.action_slot = act.slots[0]
    if not act:
        for pb in arm.pose.bones:
            pb.rotation_quaternion, pb.location, pb.scale = (1, 0, 0, 0), (0, 0, 0), (1, 1, 1)
    sc.frame_set(image)
    bpy.context.view_layer.update()


poser(None, 0)
P0 = etat()
L0 = np.linalg.norm(P0[E[:, 0]] - P0[E[:, 1]], axis=1)
long_ = L0 > 0.08                              # les toutes petites arêtes ne disent rien
hors = [i for i in np.nonzero(~du_corps)[0]]
d0 = profondeur(P0, hors)
suivis = [i for i, d in zip(hors, d0) if d > 0.08]
poser("Repos", 0)
SOL = float(etat()[:, 2].min())
res = {"modele": NOM, "sol": round(SOL, 3), "sommets_suivis": len(suivis), "pistes": {}}
for act in sorted(x.name for x in bpy.data.actions):
    fin = int(bpy.data.actions[act].frame_range[1])
    pire = {"etirement": 0.0, "aretes_etirees": 0, "dedans": 0, "image": 0, "sol": 9.0, "par_os": {}}
    for i in range(0, fin + 1, PAS):
        poser(act, i)
        P = etat()
        k = np.linalg.norm(P[E[:, 0]] - P[E[:, 1]], axis=1)[long_] / L0[long_]
        pire["etirement"] = max(pire["etirement"], round(float(np.percentile(k, 99.9)), 2))
        pire["aretes_etirees"] = max(pire["aretes_etirees"], int((k > 1.8).sum()))
        pire["sol"] = min(pire["sol"], round(float(P[:, 2].min()) - SOL, 2))
        d = profondeur(P, suivis)
        q = [suivis[j] for j in np.nonzero(d < -0.12)[0]]
        if len(q) > pire["dedans"]:
            compte = {}
            for j in q:
                compte[porte[j]] = compte.get(porte[j], 0) + 1
            pire["dedans"], pire["image"], pire["par_os"] = len(q), i, dict(sorted(compte.items(), key=lambda t: -t[1])[:5])
    res["pistes"][act] = pire
json.dump(res, open(SORTIE, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("[poses]", NOM, "sommets suivis", len(suivis))
for act, p in res["pistes"].items():
    print("[poses] %-13s étirement %.2f (%d arêtes > 1,8) | dans le corps %4d (image %d) %s | sol %.2f" % (act, p["etirement"], p["aretes_etirees"], p["dedans"], p["image"], p["par_os"], p["sol"]))
