# Premier dragon « qualité finale » : Brindeflamme (feu, dragon de départ). Modèle original d'après la direction
# artistique des maquettes (silhouette élancée, cornes rabattues, crête de pics, ventre doré, grandes ailes à doigts).
# Usage : python dragon_final.py <dossier_sortie>   (module bpy)   ou   blender -b -P dragon_final.py -- <dossier>
# Sorties : Dragon_Brindeflamme.fbx (maillage + squelette + 5 animations), textures cuites (Color/Normal/Roughness),
#           rendus (angles, gros plan, poses d'animation) et vidéos des cycles.
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector
import lib_creature as L

OUT = sys.argv[-1] if len(sys.argv) > 1 and not sys.argv[-1].endswith(".py") else "out"
os.makedirs(OUT, exist_ok=True)
FAST = os.environ.get("APERCU_RAPIDE") == "1"
VIEWS_ONLY = os.environ.get("VUES_SEULES") == "1"  # itération : pas de cuisson ni de séquences
scene = L.reset()
V = Vector

# ---------------- matériaux ----------------
skin = L.scaled_skin("Peau", top=(0.40, 0.03, 0.018), belly=(0.95, 0.40, 0.05), scale=22, bump=0.45)
membrane = L.principled("Membrane", (0.50, 0.06, 0.025), rough=0.55)
mb = membrane.node_tree.nodes["Principled BSDF"]
mb.inputs["Subsurface Weight"].default_value = 0.25
mb.inputs["Subsurface Radius"].default_value = (0.6, 0.15, 0.05)
horn = L.principled("Corne", (0.86, 0.74, 0.50), rough=0.35)
spike = L.principled("Pics", (0.95, 0.62, 0.12), rough=0.35, metal=0.15)
eye_white = L.principled("OeilBlanc", (0.92, 0.9, 0.84), rough=0.15)
iris = L.principled("Iris", (1.0, 0.55, 0.03), rough=0.1, emit=(1.0, 0.45, 0.02), emit_strength=0.6)
pupil = L.principled("Pupille", (0.01, 0.005, 0.005), rough=0.05)
glint = L.principled("Reflet", (1, 1, 1), rough=0.0, emit=(1, 1, 1), emit_strength=4.0)
tooth = L.principled("Dents", (0.97, 0.95, 0.88), rough=0.25)
mouth = L.principled("Gueule", (0.35, 0.03, 0.04), rough=0.6)

parts = []

def add(obj, tag):
    L.tag_part(obj, tag)
    parts.append(obj)
    return obj

# ---------------- corps : queue → museau ----------------
spine = [
    (V((0, 9.2, 2.3)), 0.07), (V((0, 8.0, 2.05)), 0.2), (V((0, 6.5, 2.0)), 0.34), (V((0, 5.0, 2.2)), 0.5),
    (V((0, 3.5, 2.5)), 0.7), (V((0, 2.1, 2.75)), 0.98), (V((0, 0.6, 2.95)), 1.15), (V((0, -0.9, 3.1)), 1.12),
    (V((0, -1.9, 3.6)), 0.95), (V((0, -2.6, 4.45)), 0.76), (V((0, -3.05, 5.3)), 0.64), (V((0, -3.45, 5.95)), 0.62),
    (V((0, -4.05, 6.15)), 0.56), (V((0, -4.6, 6.05)), 0.43), (V((0, -5.05, 5.92)), 0.31),
]
pts = [p for p, _ in spine]
body = L.skin_mesh("Corps", pts, [(i, i + 1) for i in range(len(pts) - 1)],
                   [(r * 1.05, r * 0.95) for _, r in spine], subdiv=2, root=6, mat=skin)
add(body, 0)

# Mâchoire inférieure (os Machoire) + intérieur de la gueule + dents
jaw = L.chain([V((0, -3.7, 5.78)), V((0, -4.3, 5.62)), V((0, -4.95, 5.6))], [0.36, 0.28, 0.17], "Machoire", skin, 2)
add(jaw, 8)
add(L.uv_sphere("Gueule", (0, -4.35, 5.78), (0.3, 0.55, 0.1), mouth), 8)
for side in (-1, 1):
    for k in range(3):
        y = -4.45 - k * 0.2
        add(L.cone(f"DentHaut{side}{k}", (side * 0.2, y, 5.86), (side * 0.2, y, 5.68), 0.045, tooth, 6), 7)
        add(L.cone(f"DentBas{side}{k}", (side * 0.17, y + 0.1, 5.68), (side * 0.17, y + 0.1, 5.83), 0.04, tooth, 6), 8)

# ---------------- tête : yeux, arcades, cornes, joues ----------------
for side in (-1, 1):
    s = side
    add(L.uv_sphere("Oeil", (s * 0.4, -4.0, 6.36), (0.2, 0.22, 0.22), eye_white), 7)
    add(L.uv_sphere("Iris", (s * 0.53, -4.08, 6.38), (0.09, 0.15, 0.16), iris), 7)
    add(L.uv_sphere("Pupille", (s * 0.585, -4.1, 6.38), (0.04, 0.05, 0.12), pupil), 7)
    add(L.uv_sphere("Reflet", (s * 0.6, -4.16, 6.46), (0.025, 0.035, 0.035), glint), 7)
    add(L.uv_sphere("Arcade", (s * 0.34, -3.95, 6.54), (0.24, 0.3, 0.09), skin, rot=(0.2, 0, -s * 0.4)), 7)
    add(L.chain([V((s * 0.3, -3.7, 6.62)), V((s * 0.42, -3.2, 7.0)), V((s * 0.5, -2.55, 7.2)), V((s * 0.55, -1.9, 7.12))],
                [0.17, 0.13, 0.08, 0.025], "Corne", horn, 2), 7)
    add(L.chain([V((s * 0.46, -3.55, 6.25)), V((s * 0.72, -3.1, 6.4)), V((s * 0.86, -2.7, 6.42))],
                [0.09, 0.06, 0.02], "CorneJoue", horn, 2), 7)
    add(L.cone("Narine", (s * 0.14, -5.12, 6.08), (s * 0.16, -5.02, 6.26), 0.05, horn, 6), 7)

# ---------------- crête de pics (cou → queue) + pointe de queue ----------------
crest = []
for i in range(1, len(spine) - 4):
    (p0, r0), (p1, r1) = spine[i], spine[i + 1]
    for t in (0.0, 0.5):
        p = p0.lerp(p1, t)
        r = r0 + (r1 - r0) * t
        crest.append((p, r))
for p, r in crest:
    h = 0.25 + r * 0.55
    base = p + V((0, 0, r * 0.86))
    add(L.cone("Pic", base, base + V((0, h * 0.75, h)), 0.12 + r * 0.12, spike, 8), 0)
add(L.cone("PointeQueue", V((0, 8.9, 2.25)), V((0, 10.1, 2.45)), 0.42, spike, 4), 0)
for side in (-1, 1):
    add(L.cone("PointeQueueAile", V((0, 9.2, 2.3)), V((side * 0.55, 9.8, 2.35)), 0.16, spike, 6), 0)

# ---------------- pattes (4) avec griffes ----------------
LEGS = {
    1: [V((0.78, -1.0, 2.6)), V((1.0, -0.8, 1.45)), V((0.92, -1.25, 0.5)), V((0.92, -1.7, 0.22))],
    3: [V((0.9, 2.0, 2.4)), V((1.15, 1.2, 1.45)), V((1.05, 2.0, 0.62)), V((1.05, 1.45, 0.22))],
}
LEG_R = {1: [0.58, 0.38, 0.26, 0.24], 3: [0.88, 0.52, 0.31, 0.27]}
for tag, ptsL in LEGS.items():
    for side, t in ((1, tag), (-1, tag + 1)):
        p = [V((v.x * side, v.y, v.z)) for v in ptsL]
        add(L.chain(p, LEG_R[tag], "Patte", skin, 2), t)
        # masse musculaire : cuisse / épaule
        m = p[0].lerp(p[1], 0.3)
        r0 = LEG_R[tag][0]
        add(L.uv_sphere("Muscle", tuple(m + V((side * 0.04, 0, 0.05))), (r0 * 0.8, r0 * 0.95, r0 * 1.3), skin), t)
        foot = p[-1]
        add(L.uv_sphere("Patte", tuple(foot + V((0, -0.12, -0.02))), (0.3, 0.38, 0.17), skin), t)
        for k in (-1, 0, 1):
            b = foot + V((k * 0.15, -0.38, -0.02))
            add(L.cone("Griffe", b, b + V((k * 0.05, -0.32, -0.08)), 0.06, horn, 6), t)

# ---------------- ailes (bras, 4 doigts, membrane festonnée) ----------------
S, E, W = V((0.5, -0.8, 3.85)), V((2.25, -0.2, 4.85)), V((3.65, -0.6, 5.65))
TIPS = [V((6.4, 0.05, 6.05)), V((6.15, 1.7, 4.95)), V((5.0, 2.85, 3.95)), V((3.5, 3.3, 3.35))]
BODY_ATTACH = V((0.62, 1.7, 3.2))

def wing(side):
    sx = lambda v: V((v.x * side, v.y, v.z))
    tag = 5 if side > 0 else 6
    s, e, w = sx(S), sx(E), sx(W)
    tips = [sx(t) for t in TIPS]
    add(L.chain([s, e, w], [0.22, 0.17, 0.13], "AileBras", skin, 2), tag)
    for t in tips:
        add(L.chain([w, w.lerp(t, 0.5), t], [0.1, 0.065, 0.025], "Doigt", skin, 1), tag)
    add(L.cone("Pouce", w, w + V((side * 0.1, -0.45, 0.35)), 0.08, horn, 6), tag)
    # membrane : secteurs entre doigts, bord festonné tiré vers le poignet, maillage en anneaux
    import bmesh
    bm = bmesh.new()
    def sector(apex, edge_pts, rings=5):
        grid = []
        for r in range(rings + 1):
            f = r / rings
            grid.append([bm.verts.new(apex.lerp(p, f)) if r else None for p in edge_pts])
        a = bm.verts.new(apex)
        for j in range(len(edge_pts) - 1):
            bm.faces.new((a, grid[1][j], grid[1][j + 1]))
            for r in range(1, rings):
                bm.faces.new((grid[r][j], grid[r + 1][j], grid[r + 1][j + 1], grid[r][j + 1]))
    def arc(a, b, n=7, bow=0.2):
        mid = (a + b) / 2
        inward = (w - mid).normalized()
        return [a.lerp(b, k / n) + inward * (a - b).length * bow * 4 * (k / n) * (1 - k / n) for k in range(n + 1)]
    for i in range(3):
        sector(w, arc(tips[i], tips[i + 1]))
    ba = sx(BODY_ATTACH)
    sector(w, arc(tips[3], ba, 8, 0.14) + [ba.lerp(s, k / 4) for k in range(1, 5)])
    sector(e, [s.lerp(e, 0.0), w], 2)  # propatagium (bord d'attaque)
    import bpy as _b
    me = _b.data.meshes.new("Membrane")
    bm.normal_update()
    bm.to_mesh(me)
    bm.free()
    o = L.link(_b.data.objects.new("Membrane", me))
    o.data.materials.append(membrane)
    sol = o.modifiers.new("Epaisseur", "SOLIDIFY")
    sol.thickness = 0.035
    sol.offset = 0
    L.apply_all(o)
    for p in o.data.polygons:
        p.use_smooth = True
    add(o, tag)

wing(1)
wing(-1)

dragon = L.join(parts, "Dragon_Brindeflamme")
tris_before = L.tri_count(dragon)
tris = L.decimate_to(dragon, 14000)
print(f"[dragon] triangles : {tris_before} -> {tris} (limite Roblox 20 000 par MeshPart)")

# ---------------- squelette ----------------
def mirror(bones):
    out = []
    for n, h, t, p, c in bones:
        out.append((n + ".L", h, t, (p + ".L") if p and p not in CENTER else p, c))
        out.append((n + ".R", (-h[0], h[1], h[2]), (-t[0], t[1], t[2]), (p + ".R") if p and p not in CENTER else p, c))
    return out

CENTER = {"Racine", "Bassin", "Ventre", "Torse", "Cou1", "Cou2", "Tete"}
bones = [
    ("Racine", (0, 0.6, 0), (0, 0.6, 1.0), None, False),
    ("Bassin", (0, 2.1, 2.75), (0, 0.6, 2.95), "Racine", False),
    ("Ventre", (0, 0.6, 2.95), (0, -0.9, 3.1), "Bassin", True),
    ("Torse", (0, -0.9, 3.1), (0, -1.9, 3.6), "Ventre", True),
    ("Cou1", (0, -1.9, 3.6), (0, -2.6, 4.45), "Torse", True),
    ("Cou2", (0, -2.6, 4.45), (0, -3.25, 5.6), "Cou1", True),
    ("Tete", (0, -3.25, 5.6), (0, -5.05, 6.0), "Cou2", True),
    ("Machoire", (0, -3.65, 5.8), (0, -4.95, 5.6), "Tete", False),
    ("Queue1", (0, 2.1, 2.75), (0, 3.5, 2.5), "Bassin", False),
    ("Queue2", (0, 3.5, 2.5), (0, 5.0, 2.2), "Queue1", True),
    ("Queue3", (0, 5.0, 2.2), (0, 6.5, 2.0), "Queue2", True),
    ("Queue4", (0, 6.5, 2.0), (0, 8.0, 2.05), "Queue3", True),
    ("Queue5", (0, 8.0, 2.05), (0, 10.1, 2.45), "Queue4", True),
]
limbs = [
    ("Epaule", tuple(LEGS[1][0]), tuple(LEGS[1][1]), "Torse", False),
    ("AvantBras", tuple(LEGS[1][1]), tuple(LEGS[1][2]), "Epaule", True),
    ("Main", tuple(LEGS[1][2]), tuple(LEGS[1][3]), "AvantBras", True),
    ("Cuisse", tuple(LEGS[3][0]), tuple(LEGS[3][1]), "Bassin", False),
    ("Tibia", tuple(LEGS[3][1]), tuple(LEGS[3][2]), "Cuisse", True),
    ("Pied", tuple(LEGS[3][2]), tuple(LEGS[3][3]), "Tibia", True),
    ("AileBras", tuple(S), tuple(E), "Torse", False),
    ("AileAvantBras", tuple(E), tuple(W), "AileBras", True),
] + [(f"Doigt{i + 1}", tuple(W), tuple(t), "AileAvantBras", False) for i, t in enumerate(TIPS)]
arm = L.armature("Squelette", bones + mirror(limbs))

SPINE = ["Bassin", "Ventre", "Torse", "Cou1", "Cou2", "Tete", "Queue1", "Queue2", "Queue3", "Queue4", "Queue5"]
def allowed(co, tag):
    if tag == 0:
        return SPINE
    if tag == 7:
        return ["Tete"]
    if tag == 8:
        return ["Machoire"]
    side = ".L" if tag in (1, 3, 5) else ".R"
    if tag in (1, 2):
        return ["Torse"] + [n + side for n in ("Epaule", "AvantBras", "Main")]
    if tag in (3, 4):
        return ["Bassin"] + [n + side for n in ("Cuisse", "Tibia", "Pied")]
    return ["Torse", "Ventre"] + [n + side for n in ("AileBras", "AileAvantBras", "Doigt1", "Doigt2", "Doigt3", "Doigt4")]

# ---------------- textures cuites (avant la pondération : pose de repos) ----------------
tex = {} if VIEWS_ONLY else L.bake_textures(dragon, OUT, "Dragon_Brindeflamme", size=512 if FAST else 1024)
L.weight_by_segments(dragon, arm, allowed)

# ---------------- animations ----------------
P = L.Poser(arm)
X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)

def wings(up, sweep=0.0, fore=0.0, fingers=0.0, spread=0.0, fold=0.0):
    """up : élévation (°) ; sweep : vers l'arrière ; fore : pliage de l'avant-bras ; fingers : retard des doigts ;
    spread : écartement des doigts. Symétrique gauche/droite."""
    p = {}
    for side, sgn in ((".L", 1), (".R", -1)):
        p["AileBras" + side] = [(Y, -sgn * up), (Z, sgn * sweep)]
        p["AileAvantBras" + side] = [(Y, -sgn * fore), (Z, -sgn * fold)]
        for i in range(4):
            p[f"Doigt{i + 1}" + side] = [(Y, -sgn * fingers), (Z, sgn * (spread * (i - 1.5) + fold * (0.95 + 0.02 * i)))]
    return p

def merge(*ds):
    out = {}
    for d in ds:
        for k, v in d.items():
            out[k] = out.get(k, []) + v if k != "__root_loc" else v
    return out

def tail_wave(ph, amp=8.0, pitch=0.0):
    return {f"Queue{i + 1}": [(Z, amp * math.sin(ph - i * 0.7)), (X, pitch)] for i in range(5)}

def legs_tucked():
    d = {}
    for s in (".L", ".R"):
        d["Cuisse" + s] = [(X, 55)]
        d["Tibia" + s] = [(X, 25)]
        d["Pied" + s] = [(X, 40)]
        d["Epaule" + s] = [(X, 45)]
        d["AvantBras" + s] = [(X, -75)]
        d["Main" + s] = [(X, 40)]
    return d

ACTIONS = {}

# Repos (48 images, boucle) : ailes repliées, respiration, queue qui ondule, clignement de mâchoire
act = L.new_action(arm, "Repos")
for f in range(0, 49, 4):
    ph = f / 48 * 2 * math.pi
    P.key(f, merge(
        wings(up=28, sweep=78, fold=150, fingers=-8, spread=-1),
        tail_wave(ph, 7, 4),
        {"Cou1": [(X, 3 * math.sin(ph))], "Tete": [(X, -2 * math.sin(ph)), (Z, 6 * math.sin(ph * 0.5))],
         "Ventre": [(X, 1.5 * math.sin(ph))], "Machoire": [(X, -4 * max(0, math.sin(ph * 2)) ** 4)]},
    ))
ACTIONS["Repos"] = (act, 0, 48)

# Vol (24 images, boucle) : battement complet, corps qui monte au coup descendant, pattes repliées
act = L.new_action(arm, "Vol")
for f in range(0, 25, 2):
    ph = f / 24 * 2 * math.pi
    P.key(f, merge(
        wings(up=42 * math.cos(ph), sweep=6 * math.sin(ph), fore=22 * math.cos(ph - 0.9),
              fingers=16 * math.cos(ph - 1.5), spread=4),
        legs_tucked(), tail_wave(ph, 9, 4),
        {"Cou1": [(X, 22)], "Cou2": [(X, 8)], "Tete": [(X, -26 + 4 * math.sin(ph))], "__root_loc": (0, 0, 0.35 * math.sin(ph))},
    ))
ACTIONS["Vol"] = (act, 0, 24)

# Plane (48 images, boucle) : ailes déployées, légère inclinaison (sert à l'approche du vortex et de l'entonnoir)
act = L.new_action(arm, "Plane")
for f in range(0, 49, 6):
    ph = f / 48 * 2 * math.pi
    P.key(f, merge(
        wings(up=10 + 4 * math.sin(ph), fore=-4, fingers=6, spread=3),
        legs_tucked(), tail_wave(ph, 5, 3),
        {"Racine": [(Y, 9 * math.sin(ph))], "Cou1": [(X, 20)], "Tete": [(X, -20)]},
    ))
ACTIONS["Plane"] = (act, 0, 48)

# Decollage (36 images) : accroupi, ailes levées, grand coup d'aile, envol
act = L.new_action(arm, "Decollage")
keys = [
    (0, dict(up=28, sweep=78, fold=150, fingers=-8), 0.0, 0),
    (8, dict(up=40, sweep=40, fold=70, fingers=-5), -0.45, 1),
    (14, dict(up=72, sweep=-5, fore=25, fingers=20), -0.3, 1),
    (20, dict(up=-38, sweep=5, fore=-10, fingers=-12), 1.4, 2),
    (26, dict(up=45, fore=22, fingers=15), 2.6, 2),
    (32, dict(up=-35, fore=-12, fingers=-10), 3.8, 2),
    (36, dict(up=30, fore=18, fingers=12), 4.6, 2),
]
for f, w, z, stage in keys:
    crouch = {}
    if stage == 1:
        for s in (".L", ".R"):
            crouch["Cuisse" + s] = [(X, -25)]
            crouch["Tibia" + s] = [(X, 40)]
            crouch["Epaule" + s] = [(X, -20)]
            crouch["AvantBras" + s] = [(X, 30)]
    P.key(f, merge(wings(**w), crouch if stage == 1 else (legs_tucked() if stage == 2 else {}),
                   tail_wave(f / 6, 6, 0), {"Cou1": [(X, -10 if stage == 1 else 12)], "__root_loc": (0, 0, z)}))
ACTIONS["Decollage"] = (act, 0, 36)

# Rugissement (40 images) : tête levée, gueule ouverte (support de l'effet élémentaire de souffle)
act = L.new_action(arm, "Rugissement")
for f, jaw_a, head, wup in ((0, 0, 0, 38), (10, 8, -18, 50), (16, 32, 12, 60), (30, 32, 14, 58), (40, 0, 0, 38)):
    P.key(f, merge(wings(up=wup, sweep=60, fold=110, fingers=-6, spread=-1), tail_wave(f / 5, 10, -4),
                   {"Cou1": [(X, head * 0.6)], "Cou2": [(X, head * 0.4)], "Machoire": [(X, -jaw_a)]}))
ACTIONS["Rugissement"] = (act, 0, 40)

for a, _, _ in ACTIONS.values():
    L.cyclic_ease(a)

# ---------------- export ----------------
fbx = os.path.join(OUT, "Dragon_Brindeflamme.fbx")
arm.animation_data.action = ACTIONS["Repos"][0]
L.export_fbx(fbx, [arm, dragon], actions=True)
print("[dragon] export :", fbx, tex)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "Dragon_Brindeflamme.blend"))
if os.environ.get("SANS_RENDU") == "1":
    sys.exit(0)

# ---------------- rendus ----------------
L.studio(scene)
scene.cycles.samples = 12 if FAST else 40
grass = L.principled("Herbe", (0.18, 0.42, 0.1), rough=0.9)
L.ground_disc(grass, 14)

def pose(action, frame):
    a = ACTIONS[action][0]
    arm.animation_data.action = a
    scene.frame_set(frame)

def fire_breath(on):
    for o in [o for o in bpy.data.objects if o.name.startswith("Souffle")]:
        bpy.data.objects.remove(o)
    if not on:
        return
    cols = [  # coeur jaune → orange → rouge sombre en bout de jet
        L.principled("FeuCoeur", (1, 0.85, 0.3), emit=(1.0, 0.8, 0.25), emit_strength=3.0),
        L.principled("FeuOrange", (1, 0.4, 0.04), emit=(1.0, 0.32, 0.02), emit_strength=2.6),
        L.principled("FeuRouge", (0.8, 0.08, 0.02), emit=(0.9, 0.08, 0.01), emit_strength=2.0),
    ]
    import random
    rnd = random.Random(4)
    pb = arm.pose.bones["Tete"]
    head = arm.matrix_world @ pb.tail
    d = (arm.matrix_world @ pb.tail - arm.matrix_world @ pb.head).normalized()
    for i in range(140):
        t = rnd.random() ** 0.7
        p = head + d * (0.2 + t * 5.0) + Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-1, 1))) * (0.08 + t * 0.85)
        c = cols[0] if t < 0.3 else (cols[1] if t < 0.7 else cols[2])
        L.uv_sphere("Souffle", tuple(p), (0.05 + t * 0.2,) * 3, c, 8, 5)

views = {
    "face_34": ((-9.5, -13.0, 7.5), (0, -0.5, 3.6)),
    "profil": ((-17.5, 0.2, 4.2), (0, 0.8, 3.6)),
    "dos_34": ((10.5, 12.5, 9.0), (0, 0.5, 3.6)),
    "dessus": ((0.01, 1.0, 22.0), (0, 0.6, 2.0)),
}
pose("Repos", 0)
for name, (loc, tgt) in views.items():
    L.camera(scene, loc, tgt, 40)
    L.render(scene, os.path.join(OUT, f"Dragon_{name}.png"), (900, 900) if not FAST else (500, 500))
L.camera(scene, (-3.2, -8.8, 6.9), (0, -4.0, 6.1), 50)
L.render(scene, os.path.join(OUT, "Dragon_tete.png"), (900, 900) if not FAST else (500, 500))
# Vol déployé (vu de face-dessous comme sur la maquette 06) et souffle de feu
pose("Vol", 4)
arm.location.z = 3.0
L.camera(scene, (-11, -15, 9), (0, 0.5, 6.0), 35)
L.render(scene, os.path.join(OUT, "Dragon_vol.png"), (1200, 900) if not FAST else (600, 450))
arm.location.z = 0
pose("Rugissement", 20)
fire_breath(True)
L.camera(scene, (-12, -13, 7), (0, -4, 5.5), 35)
L.render(scene, os.path.join(OUT, "Dragon_souffle.png"), (1200, 900) if not FAST else (600, 450))
fire_breath(False)

if VIEWS_ONLY:
    sys.exit(0)
# Séquences d'animation (images) pour vidéos : Vol, Repos, Decollage
scene.cycles.samples = 8 if FAST else 16
for action, cam_loc, tgt, lift, step in (
    ("Vol", (-12, -14, 9), (0, 0.5, 5.5), 3.0, 1),
    ("Repos", (-10, -12, 7), (0, 0, 3.4), 0.0, 2),
    ("Decollage", (-15, -15, 7), (0, 0, 4.5), 0.0, 1),
):
    a, f0, f1 = ACTIONS[action]
    arm.animation_data.action = a
    arm.location.z = lift
    L.camera(scene, cam_loc, tgt, 35)
    d = os.path.join(OUT, "seq_" + action)
    os.makedirs(d, exist_ok=True)
    for i, f in enumerate(range(f0, f1, step)):
        scene.frame_set(f)
        L.render(scene, os.path.join(d, f"{i:03d}.png"), (480, 360))
    arm.location.z = 0
print("[dragon] terminé")
