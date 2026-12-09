# Premier lézard « qualité finale » : lézard transporteur chibi (maquette 06) — bipède, grosse tête, grands yeux,
# ventre jaune, sacoche, orbe portée à deux mains. Modèle original.
# Usage : python lizard_final.py <dossier_sortie>  (module bpy)
# Sorties : Lezard_Transporteur.fbx (maillage + squelette + 5 animations), textures cuites, rendus, séquences.
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector
import lib_creature as L

OUT = sys.argv[-1] if len(sys.argv) > 1 and not sys.argv[-1].endswith(".py") else "out"
os.makedirs(OUT, exist_ok=True)
FAST = os.environ.get("APERCU_RAPIDE") == "1"
VIEWS_ONLY = os.environ.get("VUES_SEULES") == "1"
scene = L.reset()
V = Vector

skin = L.scaled_skin("Peau", top=(0.20, 0.07, 0.56), belly=(1.0, 0.66, 0.06), scale=34, bump=0.25,
                     belly_bands=False, belly_axis="Y", zwin=(0.45, 2.05))
eye_white = L.principled("OeilBlanc", (0.95, 0.95, 0.95), rough=0.1)
iris = L.principled("Iris", (0.05, 0.03, 0.12), rough=0.05)
iris_ring = L.principled("IrisAnneau", (0.15, 0.45, 1.0), rough=0.05, emit=(0.1, 0.35, 1.0), emit_strength=0.4)
glint = L.principled("Reflet", (1, 1, 1), rough=0, emit=(1, 1, 1), emit_strength=5)
mouth = L.principled("Bouche", (0.12, 0.02, 0.06), rough=0.5)
cheek = L.principled("Joues", (0.9, 0.35, 0.55), rough=0.6)
nub = L.principled("Cornes", (1.0, 0.72, 0.12), rough=0.35)
leather = L.principled("Sacoche", (0.30, 0.10, 0.62), rough=0.7)
strap = L.principled("Sangle", (0.12, 0.05, 0.3), rough=0.7)
buckle = L.principled("Boucle", (1.0, 0.72, 0.15), rough=0.25, metal=0.9)
claw = L.principled("Griffes", (0.95, 0.9, 0.8), rough=0.3)

parts = []
def add(obj, tag):
    L.tag_part(obj, tag)
    parts.append(obj)
    return obj

# Tags : 0 corps/tête, 1/2 jambe G/D, 3/4 bras G/D, 5 queue, 6 sacoche (suit le bassin), 7 tête seule
# ---- corps + tête (une seule chaîne lisse) ----
add(L.chain([V((0, 0.12, 0.78)), V((0, 0.05, 1.15)), V((0, 0.0, 1.55)), V((0, -0.03, 1.9)), V((0, -0.05, 2.12))],
            [0.46, 0.55, 0.52, 0.4, 0.3], "Corps", skin, 2), 0)
head = L.chain([V((0, 0.12, 2.5)), V((0, -0.25, 2.62)), V((0, -0.68, 2.55)), V((0, -1.0, 2.42))],
               [(0.62, 0.6), (0.66, 0.62), (0.52, 0.5), (0.34, 0.32)], "Tete", skin, 2)
add(head, 7)
# Yeux chibis (très grands, haut placés, regard vers l'avant)
for s in (-1, 1):
    add(L.uv_sphere("Oeil", (s * 0.29, -0.74, 2.8), (0.23, 0.22, 0.27), eye_white), 7)
    add(L.uv_sphere("IrisAnneau", (s * 0.33, -0.92, 2.8), (0.16, 0.07, 0.2), iris_ring), 7)
    add(L.uv_sphere("Iris", (s * 0.335, -0.955, 2.8), (0.12, 0.05, 0.16), iris), 7)
    add(L.uv_sphere("Reflet", (s * 0.3, -0.99, 2.9), (0.05, 0.02, 0.06), glint), 7)
    add(L.uv_sphere("RefletPetit", (s * 0.39, -0.98, 2.72), (0.025, 0.015, 0.03), glint), 7)
    add(L.uv_sphere("Joue", (s * 0.42, -0.86, 2.48), (0.12, 0.05, 0.08), cheek), 7)
    # Petites cornes et collerette (silhouette reconnaissable)
    add(L.cone("Corne", (s * 0.22, 0.05, 3.05), (s * 0.3, 0.35, 3.45), 0.11, nub, 8), 7)
    add(L.cone("Collerette", (s * 0.52, 0.12, 2.55), (s * 0.92, 0.35, 2.7), 0.12, nub, 8), 7)
# Sourire
# Bouche posée sur la surface réelle du museau (mesurée sur le maillage subdivisé)
front = min((v.co.y for v in head.data.vertices if abs(v.co.x) < 0.08 and abs(v.co.z - 2.3) < 0.08), default=-0.9)
add(L.uv_sphere("Bouche", (0, front + 0.025, 2.3), (0.2, 0.05, 0.035), mouth), 7)
# Crête dorsale (petites écailles dorées)
for i, (y, z) in enumerate(((0.55, 2.95), (0.62, 2.5), (0.52, 1.9), (0.55, 1.35))):
    add(L.cone("Crete", (0, y - 0.1, z), (0, y + 0.18, z + 0.18), 0.09, nub, 6), 0 if i > 0 else 7)

# ---- queue (recourbée vers le haut) ----
add(L.chain([V((0, 0.35, 0.82)), V((0, 0.85, 0.62)), V((0, 1.35, 0.52)), V((0, 1.75, 0.66)), V((0, 1.95, 0.95))],
            [0.36, 0.27, 0.19, 0.12, 0.05], "Queue", skin, 2), 5)

# ---- jambes ----
LEG = [V((0.3, 0.08, 0.85)), V((0.34, -0.06, 0.5)), V((0.33, 0.06, 0.2))]
for s, tag in ((1, 1), (-1, 2)):
    p = [V((v.x * s, v.y, v.z)) for v in LEG]
    add(L.chain(p, [0.27, 0.2, 0.17], "Jambe", skin, 2), tag)
    add(L.uv_sphere("Pied", (s * 0.34, -0.12, 0.1), (0.2, 0.3, 0.12), skin), tag)
    for k in (-1, 0, 1):
        b = V((s * 0.34 + k * 0.1, -0.36, 0.08))
        add(L.cone("Griffe", b, b + V((0, -0.12, -0.02)), 0.04, claw, 6), tag)

# ---- bras (mains ouvertes pour porter l'orbe) ----
ARM = [V((0.4, -0.02, 1.82)), V((0.58, -0.1, 1.5)), V((0.55, -0.3, 1.28))]
for s, tag in ((1, 3), (-1, 4)):
    p = [V((v.x * s, v.y, v.z)) for v in ARM]
    add(L.chain(p, [0.15, 0.12, 0.1], "Bras", skin, 2), tag)
    add(L.uv_sphere("Main", (s * 0.55, -0.38, 1.22), (0.13, 0.13, 0.11), skin), tag)
    for k in (-1, 0, 1):
        b = V((s * 0.55 + k * 0.06, -0.48, 1.18))
        add(L.cone("Doigt", b, b + V((0, -0.08, -0.06)), 0.035, claw, 6), tag)

# ---- sacoche en bandoulière (épaule gauche → hanche droite) ----
add(L.chain([V((0.38, -0.2, 1.95)), V((0.15, -0.5, 1.6)), V((-0.2, -0.5, 1.25)), V((-0.5, -0.1, 0.95))],
            [0.045, 0.045, 0.045, 0.045], "Sangle", strap, 1), 6)
bag = L.uv_sphere("Sacoche", (-0.62, 0.05, 0.85), (0.16, 0.32, 0.27), leather)
add(bag, 6)
add(L.uv_sphere("Rabat", (-0.72, 0.0, 0.98), (0.08, 0.3, 0.16), leather), 6)
add(L.uv_sphere("Boucle", (-0.8, -0.04, 0.9), (0.03, 0.07, 0.07), buckle), 6)

liz = L.join(parts, "Lezard_Transporteur")
print(f"[lezard] triangles : {L.tri_count(liz)} -> {L.decimate_to(liz, 7000)}")

# ---- squelette ----
CENTER = {"Racine", "Bassin", "Torse", "Cou", "Tete"}
bones = [
    ("Racine", (0, 0, 0), (0, 0, 0.5), None, False),
    ("Bassin", (0, 0.1, 0.8), (0, 0.02, 1.35), "Racine", False),
    ("Torse", (0, 0.02, 1.35), (0, -0.03, 1.9), "Bassin", True),
    ("Cou", (0, -0.03, 1.9), (0, -0.05, 2.25), "Torse", True),
    ("Tete", (0, -0.05, 2.25), (0, -0.2, 3.1), "Cou", True),
    ("Queue1", (0, 0.35, 0.82), (0, 0.85, 0.62), "Bassin", False),
    ("Queue2", (0, 0.85, 0.62), (0, 1.35, 0.52), "Queue1", True),
    ("Queue3", (0, 1.35, 0.52), (0, 1.95, 0.95), "Queue2", True),
]
limbs = [
    ("Cuisse", tuple(LEG[0]), tuple(LEG[1]), "Bassin", False),
    ("Tibia", tuple(LEG[1]), tuple(LEG[2]), "Cuisse", True),
    ("Pied", tuple(LEG[2]), (LEG[2].x, -0.35, 0.08), "Tibia", True),
    ("Bras", tuple(ARM[0]), tuple(ARM[1]), "Torse", False),
    ("AvantBras", tuple(ARM[1]), tuple(ARM[2]), "Bras", True),
    ("Main", tuple(ARM[2]), (ARM[2].x, -0.5, 1.15), "AvantBras", True),
]
def mirror(bs):
    out = []
    for n, h, t, p, c in bs:
        out.append((n + ".L", h, t, p if p in CENTER else p + ".L", c))
        out.append((n + ".R", (-h[0], h[1], h[2]), (-t[0], t[1], t[2]), p if p in CENTER else p + ".R", c))
    return out
arm = L.armature("Squelette", bones + mirror(limbs))

def allowed(co, tag):
    if tag == 0:
        return ["Bassin", "Torse", "Cou"]
    if tag == 7:
        return ["Tete"]
    if tag == 5:
        return ["Bassin", "Queue1", "Queue2", "Queue3"]
    if tag == 6:
        return ["Bassin", "Torse"]
    side = ".L" if tag in (1, 3) else ".R"
    if tag in (1, 2):
        return ["Bassin"] + [n + side for n in ("Cuisse", "Tibia", "Pied")]
    return ["Torse"] + [n + side for n in ("Bras", "AvantBras", "Main")]

tex = {} if VIEWS_ONLY else L.bake_textures(liz, OUT, "Lezard_Transporteur", size=512)
L.weight_by_segments(liz, arm, allowed)

# ---- animations ----
P = L.Poser(arm)
X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)
def merge(*ds):
    out = {}
    for d in ds:
        for k, v in d.items():
            out[k] = v if k == "__root_loc" else out.get(k, []) + v
    return out

def walk(ph, stride=30, carry=False):
    d = {}
    for side, off in ((".L", 0.0), (".R", math.pi)):
        a = ph + off
        swing = math.sin(a)                      # >0 : jambe vers l'arrière
        lift = max(0.0, -math.cos(a))            # genou plié pendant le retour de la jambe
        d["Cuisse" + side] = [(X, stride * swing - 10 * lift)]
        d["Tibia" + side] = [(X, 45 * lift)]
        d["Pied" + side] = [(X, -20 * lift + 8 * swing)]
        if not carry:
            d["Bras" + side] = [(X, -22 * swing), (Y, (8 if side == ".L" else -8))]
            d["AvantBras" + side] = [(X, -15 - 8 * math.cos(a))]
    bob = 0.07 * abs(math.cos(ph))
    d["Torse"] = [(Z, 5 * math.sin(ph)), (X, (-6 if carry else 4))]
    d["Tete"] = [(Z, -4 * math.sin(ph)), (X, (10 if carry else -3))]
    for i in range(3):
        d[f"Queue{i + 1}"] = [(Z, 14 * math.sin(ph - 0.8 - i * 0.7))]
    d["__root_loc"] = (0, 0, bob)
    return d

def carry_arms():
    """Bras ramenés devant la poitrine, mains face à face autour de l'orbe."""
    d = {}
    for side, sgn in ((".L", 1), (".R", -1)):
        d["Bras" + side] = [(X, -15), (Z, -sgn * 22)]
        d["AvantBras" + side] = [(X, -62), (Z, -sgn * 42)]
        d["Main" + side] = [(Z, -sgn * 25)]
    return d

ACTIONS = {}
act = L.new_action(arm, "Marche")
for f in range(0, 25, 2):
    P.key(f, walk(f / 24 * 2 * math.pi))
ACTIONS["Marche"] = (act, 0, 24)

act = L.new_action(arm, "Transport")
for f in range(0, 25, 2):
    ph = f / 24 * 2 * math.pi
    P.key(f, merge(walk(ph, 24, carry=True), carry_arms()))
ACTIONS["Transport"] = (act, 0, 24)

act = L.new_action(arm, "Repos")
for f in range(0, 49, 4):
    ph = f / 48 * 2 * math.pi
    P.key(f, {"Torse": [(X, 2 * math.sin(ph))], "Tete": [(Z, 10 * math.sin(ph * 0.5)), (Y, 5 * math.sin(ph))],
              "Queue1": [(Z, 18 * math.sin(ph))], "Queue2": [(Z, 18 * math.sin(ph - 0.7))],
              "Queue3": [(Z, 20 * math.sin(ph - 1.4))],
              "Bras.L": [(Y, 6)], "Bras.R": [(Y, -6)], "__root_loc": (0, 0, 0.02 * math.sin(ph))})
ACTIONS["Repos"] = (act, 0, 48)

act = L.new_action(arm, "Ramasser")
for f, k in ((0, 0.0), (8, 1.0), (14, 1.0), (24, 0.0)):
    d = {}
    for side in (".L", ".R"):
        d["Cuisse" + side] = [(X, -45 * k)]
        d["Tibia" + side] = [(X, 70 * k)]
        d["Pied" + side] = [(X, -25 * k)]
    d = merge(d, {"Torse": [(X, 25 * k)], "Tete": [(X, 10 * k)], "__root_loc": (0, 0, -0.32 * k)},
              carry_arms() if k > 0.5 or f == 24 else {})
    P.key(f, d)
ACTIONS["Ramasser"] = (act, 0, 24)

act = L.new_action(arm, "Deposer")
for f, k in ((0, 0.0), (8, 1.0), (14, 1.0), (24, 0.0)):
    d = {}
    for side in (".L", ".R"):
        d["Cuisse" + side] = [(X, -30 * k)]
        d["Tibia" + side] = [(X, 50 * k)]
    d = merge(d, {"Torse": [(X, 20 * k)], "__root_loc": (0, 0, -0.22 * k)}, carry_arms() if f < 14 else {})
    P.key(f, d)
ACTIONS["Deposer"] = (act, 0, 24)
for a, _, _ in ACTIONS.values():
    L.cyclic_ease(a)

fbx = os.path.join(OUT, "Lezard_Transporteur.fbx")
arm.animation_data.action = ACTIONS["Repos"][0]
L.export_fbx(fbx, [arm, liz], actions=True)
print("[lezard] export :", fbx, tex)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "Lezard_Transporteur.blend"))
if os.environ.get("SANS_RENDU") == "1":
    sys.exit(0)

# ---- rendus ----
L.studio(scene)
scene.cycles.samples = 12 if FAST else 40
L.ground_disc(L.principled("Herbe", (0.18, 0.42, 0.1), rough=0.9), 8)
orb_mat = L.principled("Orbe", (0.3, 0.7, 1.0), rough=0.05, emit=(0.25, 0.65, 1.0), emit_strength=1.6)
orb = L.uv_sphere("OrbeRendu", (0, 0, 0), (0.3, 0.3, 0.3), orb_mat, 24, 14)
orb.hide_render = True

def place_orb():
    a = arm.matrix_world @ arm.pose.bones["Main.L"].tail
    b = arm.matrix_world @ arm.pose.bones["Main.R"].tail
    orb.location = (a + b) / 2 + Vector((0, -0.22, 0.0))

def pose(name, f):
    arm.animation_data.action = ACTIONS[name][0]
    scene.frame_set(f)

pose("Repos", 0)
size = (500, 500) if FAST else (900, 900)
for name, (loc, tgt) in {
    "face_34": ((-3.6, -5.6, 2.9), (0, 0, 1.5)), "profil": ((-6.6, 0.1, 1.9), (0, 0.2, 1.5)),
    "dos_34": ((4.0, 5.2, 3.0), (0, 0.2, 1.4)), "face": ((0, -6.4, 2.0), (0, 0, 1.6)),
}.items():
    L.camera(scene, loc, tgt, 45)
    L.render(scene, os.path.join(OUT, f"Lezard_{name}.png"), size)
pose("Transport", 6)
orb.hide_render = False
place_orb()
L.camera(scene, (-3.8, -5.4, 2.6), (0, -0.2, 1.4), 45)
L.render(scene, os.path.join(OUT, "Lezard_transport.png"), size)
if VIEWS_ONLY:
    sys.exit(0)
scene.cycles.samples = 8 if FAST else 16
for name, with_orb in (("Marche", False), ("Transport", True), ("Ramasser", True)):
    a, f0, f1 = ACTIONS[name]
    arm.animation_data.action = a
    orb.hide_render = not with_orb
    L.camera(scene, (-4.4, -5.0, 2.4), (0, 0, 1.3), 45)
    d = os.path.join(OUT, "seq_" + name)
    os.makedirs(d, exist_ok=True)
    for i, f in enumerate(range(f0, f1)):
        scene.frame_set(f)
        if with_orb:
            place_orb()
            orb.hide_render = name == "Ramasser" and f < 8
        L.render(scene, os.path.join(d, f"{i:03d}.png"), (420, 420))
print("[lezard] terminé")
