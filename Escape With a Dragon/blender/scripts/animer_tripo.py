# Squelette bipède ailé + animations du Cryodrake Tripo (test comparatif). Mêmes noms d'os que les dragons du jeu.
# Usage : blender -b <Cryodrake_tripo.blend> -P blender/scripts/animer_tripo.py -- <dossier_sortie>
import bpy, sys, os, math, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib_creature as L
from mathutils import Vector as V

OUT = os.path.abspath(sys.argv[sys.argv.index("--") + 1])
corps, neon = bpy.data.objects["Cryodrake"], bpy.data.objects["Cryodrake_Neon"]
B = [("Racine", (0, -1.9, 2.3), (0, -1.9, 2.9), None),
     ("Bassin", (0, -2.0, 2.4), (0, -2.2, 3.5), "Racine"),
     ("Torse", (0, -2.2, 3.5), (0, -2.4, 4.9), "Bassin"),
     ("Cou1", (0, -2.4, 4.9), (0, -2.5, 5.4), "Torse"),
     ("Cou2", (0, -2.5, 5.4), (0, -2.6, 5.8), "Cou1"),
     ("Tete", (0, -2.6, 5.8), (0, -2.7, 7.6), "Cou2")]
q = [(-0.6, 2.0), (0.3, 1.75), (1.2, 1.55), (2.0, 1.5), (2.8, 1.6), (4.6, 1.8)]
for i in range(5):
    B.append((f"Queue{i + 1}", (0, *q[i]), (0, *q[i + 1]), f"Queue{i}" if i else "Bassin"))
for c, g in ((".L", 1), (".R", -1)):
    W = (g * 2.2, -0.95, 6.5)
    B += [("Cuisse" + c, (g * 0.85, -2.0, 2.4), (g * 1.25, -2.7, 1.5), "Bassin"),
          ("Tibia" + c, (g * 1.25, -2.7, 1.5), (g * 1.35, -1.7, 0.6), "Cuisse" + c),
          ("Pied" + c, (g * 1.35, -1.7, 0.6), (g * 1.4, -3.1, 0.2), "Tibia" + c),
          ("Epaule" + c, (g * 1.1, -2.4, 4.6), (g * 1.6, -2.4, 3.5), "Torse"),
          ("AvantBras" + c, (g * 1.6, -2.4, 3.5), (g * 1.75, -3.0, 2.8), "Epaule" + c),
          ("Main" + c, (g * 1.75, -3.0, 2.8), (g * 1.75, -3.2, 2.3), "AvantBras" + c),
          ("AileBras" + c, (g * 0.5, -1.2, 4.6), W, "Torse"),
          ("AileAvantBras" + c, W, (g * 3.3, -1.2, 7.3), "AileBras" + c),
          ("Doigt1" + c, (g * 3.3, -1.2, 7.3), (g * 4.6, -1.5, 8.0), "AileAvantBras" + c),
          ("Doigt2" + c, W, (g * 4.5, -1.2, 5.4), "AileAvantBras" + c),
          ("Doigt3" + c, W, (g * 4.1, -1.1, 2.6), "AileAvantBras" + c),
          ("Doigt4" + c, W, (g * 2.5, -1.0, 3.2), "AileAvantBras" + c)]
arm = L.armature("Os_Cryodrake", [(*b, False) for b in B])
arm.name = "Os_Cryodrake"

TRONC, AILE = ["Bassin", "Torse", "Cou1", "Cou2", "Tete", "Queue1"], ["AileBras", "AileAvantBras", "Doigt1", "Doigt2", "Doigt3", "Doigt4"]

# Ponderation automatique par diffusion, puis verrous anatomiques (l'aile ne tire pas le bras, la tete reste rigide)
bpy.ops.object.select_all(action="DESELECT")
corps.select_set(True)
arm.select_set(True)
bpy.context.view_layer.objects.active = arm
bpy.ops.object.parent_set(type="ARMATURE_AUTO")


def poids(v, ob):
    noms = {g.index: g.name for g in ob.vertex_groups}
    return {noms[g.group]: g.weight for g in v.groups if g.weight > 0.01}


def est_aile(p):
    # les ailes forment une nappe mince derrière le corps (mesuré : l'aile gauche est plus en avant que la droite)
    x = abs(p.x)
    if x > (2.9 if p.y < -1.85 else 2.3) and p.z > 1.8:
        return True
    if x > 1.05:
        return p.z > 1.9 and p.y > (-1.7 if p.x > 0 else -1.45) + (0.0 if p.z > 3.2 else 0.2)
    return p.z > 4.2 and x > 0.5 and p.y > -1.3


def poids_aile(p, c):
    """Répartition lisse sur la nappe : 1/d³ vers chaque os, avec fondu vers le torse à l'emplanture."""
    w = {}
    for n in AILE:
        b = arm.data.bones[n + c]
        w[n + c] = 1 / max(L.seg_dist(V((p.x, -1.2, p.z)), V((b.head_local.x, -1.2, b.head_local.z)), V((b.tail_local.x, -1.2, b.tail_local.z))), 0.12) ** 3
    w = dict(sorted(w.items(), key=lambda t: -t[1])[:3])
    t, k = sum(w.values()), min(1, max(0, (1.5 - abs(p.x)) / 1.0))
    w = {n: x / t * (1 - k) for n, x in w.items()}
    if k > 0:
        w["Torse"] = k
    return w


sans = 0
for v in corps.data.vertices:
    p, c = v.co, ".L" if v.co.x >= 0 else ".R"
    w = poids(v, corps)
    if p.z > 6.15 and not est_aile(p):
        w = {"Tete": 1.0}
    elif est_aile(p):
        w = poids_aile(p, c)
    else:
        w = {n: x for n, x in w.items() if not (n[:-2] in AILE and n != "AileBras" + c)}
        if p.y > 0.2:
            w = {n: x for n, x in w.items() if n.startswith("Queue") or n == "Bassin"}
        if p.z > 2.0 and abs(p.x) < 0.9:
            w = {n: x for n, x in w.items() if n[:-2] not in ("Epaule", "AvantBras", "Main", "Tibia", "Pied")}
    if not w:
        sans += 1
        noms = [b[0] for b in B if b[0] != "Racine" and b[0][:-2] not in AILE and (b[0][-2:] not in (".L", ".R") or b[0].endswith(c))]
        w = {min(noms, key=lambda n: L.seg_dist(p, arm.data.bones[n].head_local, arm.data.bones[n].tail_local)): 1.0}
    w = dict(sorted(w.items(), key=lambda t: -t[1])[:4])
    tot = sum(w.values())
    for g in corps.vertex_groups:
        g.remove([v.index])
    for n, x in w.items():
        (corps.vertex_groups.get(n) or corps.vertex_groups.new(name=n)).add([v.index], x / tot, "REPLACE")
print("sommets sans poids automatique", sans)


def rigide(ob, ilots_seulement=False, ref=None):
    """Chaque cristal suit un seul os (ses sommets ne se deforment pas)."""
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    vu = set()
    for v in bm.verts:
        if v.index in vu:
            continue
        pile, ilot = [v], [v.index]
        vu.add(v.index)
        while pile:
            for e in pile.pop().link_edges:
                for u in e.verts:
                    if u.index not in vu:
                        vu.add(u.index)
                        ilot.append(u.index)
                        pile.append(u)
        if ilots_seulement and len(ilot) > 60:
            continue
        ce = sum((ob.data.vertices[i].co for i in ilot), V()) / len(ilot)
        noms = ["Queue1", "Queue2", "Queue3", "Queue4", "Queue5"] if ce.y > -0.4 and ce.z < 3.2 else ["Bassin", "Torse"]
        n = min(noms, key=lambda n: L.seg_dist(ce, arm.data.bones[n].head_local, arm.data.bones[n].tail_local))
        for g in ob.vertex_groups:
            g.remove(ilot)
        (ob.vertex_groups.get(n) or ob.vertex_groups.new(name=n)).add(ilot, 1.0, "REPLACE")
    bm.free()


rigide(corps, ilots_seulement=True)
rigide(neon)
m = neon.modifiers.new("Armature", "ARMATURE")
m.object = arm
neon.parent = arm

# ---------------------------------------------------------------- animations
X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)
P = L.Poser(arm)


def ailes(bat=0, av=0, bout=0, plie=0):
    d = {}
    for c, g in ((".L", 1), (".R", -1)):
        d["AileBras" + c] = [(Z, -g * bat), (Y, g * av)]
        d["AileAvantBras" + c] = [(Z, -g * bout), (Y, g * plie)]
        for i in range(1, 5):
            d[f"Doigt{i}" + c] = [(Z, -g * bout * 0.5)]
    return d


def queue(ph, amp, x=0):
    return {f"Queue{i + 1}": [(Z, amp * math.sin(ph - i * 0.7)), (X, x)] for i in range(5)}


def pose(f, *ds):
    out = {}
    for d in ds:
        for k, v in d.items():
            out[k] = v if k == "__root_loc" else out.get(k, []) + v
    P.key(f, out)


def boucle(nom, fin, pas, fn):
    a = L.new_action(arm, nom)
    for i in range(0, fin + 1, pas):
        pose(i, *fn(i / fin * 2 * math.pi))
    return a


acts = [
    boucle("Repos", 48, 4, lambda p: (ailes(10 + 5 * math.sin(p), 0, 3 * math.sin(p - 0.8)), queue(p, 6), {
        "Torse": [(X, 1.6 * math.sin(p))], "Cou1": [(X, 2 * math.sin(p - 0.5))], "Tete": [(X, -2.5 * math.sin(p - 0.5)), (Z, 5 * math.sin(p))],
        "Epaule.L": [(X, 4 * math.sin(p))], "Epaule.R": [(X, 4 * math.sin(p))], "__root_loc": (0, 0.04 * math.sin(p), 0)})),
    boucle("Vol", 24, 2, lambda p: (ailes(8 + 34 * math.cos(p), 5 * math.sin(p), 20 * math.cos(p - 1)), queue(p, 9, 4), {
        "Bassin": [(X, 20)], "Cou1": [(X, -8)], "Tete": [(X, -10)], "Cuisse.L": [(X, 28)], "Cuisse.R": [(X, 28)], "Pied.L": [(X, 30)], "Pied.R": [(X, 30)],
        "Epaule.L": [(X, 20)], "Epaule.R": [(X, 20)], "__root_loc": (0, 0.35 * math.sin(p), 0)})),
    boucle("Marche", 24, 2, lambda p: (ailes(12 + 3 * math.sin(2 * p)), queue(p, 8), {
        "Cuisse.L": [(X, 24 * math.sin(p))], "Cuisse.R": [(X, -24 * math.sin(p))], "Tibia.L": [(X, 18 * max(0, math.cos(p)))], "Tibia.R": [(X, 18 * max(0, -math.cos(p)))],
        "Pied.L": [(X, -10 * math.sin(p))], "Pied.R": [(X, 10 * math.sin(p))], "Epaule.L": [(X, -16 * math.sin(p))], "Epaule.R": [(X, 16 * math.sin(p))],
        "Bassin": [(Y, 3 * math.sin(p))], "Torse": [(Z, 4 * math.sin(p))], "__root_loc": (0, 0.1 * abs(math.cos(p)), 0)})),
]
a = L.new_action(arm, "Rugissement")
for f, t, w in ((0, 0, 10), (9, 10, 24), (16, -16, -22), (30, -18, -18), (40, 0, 10)):
    pose(f, ailes(w, 0, w * 0.4), queue(f / 5, 9), {"Torse": [(X, t * 0.4)], "Cou1": [(X, t * 0.5)], "Tete": [(X, t)], "Epaule.L": [(Y, -abs(t))], "Epaule.R": [(Y, abs(t))]})
acts.append(a)
for a in acts:
    L.cyclic_ease(a)
arm.animation_data.action = acts[0]
bpy.context.scene.render.fps = 24
bpy.context.scene.frame_set(0)
for im in bpy.data.images:
    if im.size[0]:
        im.pack()
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "Cryodrake_tripo_anime.blend"))
for pb in arm.pose.bones:
    pb.matrix_basis.identity()
arm.animation_data.action = None
L.export_fbx(os.path.join(OUT, "Cryodrake_tripo.fbx"), [arm, corps, neon], actions=False)
print("OS", len(arm.data.bones), "ACTIONS", [(a.name, tuple(a.frame_range)) for a in acts])
