# Lézards transporteurs QUADRUPÈDES (demande QC du 2026-12-10 : remplacer le lézard bipède).
# Style chibi cohérent avec lizard_final.py : grosse tête, grands yeux, ventre clair, crête, sacoche dorsale
# qui porte les orbes. Trois variantes (couleurs + crête) : gecko, varan, basilic. Modèles originaux.
# Usage : python lizard_quadruped.py <gecko|varan|basilic> <dossier_sortie>   (module bpy ou blender -b -P)
# Sorties : Lezard4_<Variante>.fbx (maillage + squelette), _Color/_Normal/_Roughness.png, rendus profil/face_34.
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector
import lib_creature as L

args = [a for a in sys.argv if not a.endswith(".py")]
VARIANT = args[-2] if len(args) >= 2 else "gecko"
OUT = os.path.abspath(args[-1] if len(args) >= 2 else "out")
os.makedirs(OUT, exist_ok=True)
V = Vector

PAL = {
    # dos, ventre, crête/cornes, sacoche, crête haute ?
    "gecko": dict(top=(0.16, 0.55, 0.12), belly=(0.95, 0.85, 0.30), nub=(1.0, 0.45, 0.10),
                  bag=(0.45, 0.22, 0.08), crest=0.18, frill=False, nom="Gecko"),
    "varan": dict(top=(0.62, 0.24, 0.05), belly=(1.0, 0.78, 0.35), nub=(0.25, 0.12, 0.05),
                  bag=(0.18, 0.30, 0.55), crest=0.12, frill=False, nom="Varan"),
    "basilic": dict(top=(0.08, 0.35, 0.75), belly=(0.70, 0.95, 1.0), nub=(1.0, 0.82, 0.15),
                    bag=(0.55, 0.15, 0.35), crest=0.32, frill=True, nom="Basilic"),
}[VARIANT]
NAME = "Lezard4_" + PAL["nom"]

scene = L.reset()
skin = L.scaled_skin("Peau", top=PAL["top"], belly=PAL["belly"], scale=30, bump=0.25, belly_bands=True)
eye_white = L.principled("OeilBlanc", (0.95, 0.95, 0.95), rough=0.1)
iris = L.principled("Iris", (0.05, 0.03, 0.12), rough=0.05)
iris_ring = L.principled("IrisAnneau", (0.95, 0.65, 0.1), rough=0.05)
glint = L.principled("Reflet", (1, 1, 1), rough=0, emit=(1, 1, 1), emit_strength=5)
mouth = L.principled("Bouche", (0.12, 0.02, 0.06), rough=0.5)
cheek = L.principled("Joues", (0.95, 0.45, 0.55), rough=0.6)
nub = L.principled("Cornes", PAL["nub"], rough=0.35)
leather = L.principled("Sacoche", PAL["bag"], rough=0.7)
strap = L.principled("Sangle", (0.12, 0.06, 0.04), rough=0.7)
buckle = L.principled("Boucle", (1.0, 0.72, 0.15), rough=0.25, metal=0.9)
claw = L.principled("Griffes", (0.95, 0.9, 0.8), rough=0.3)

parts = []
def add(obj, tag):
    L.tag_part(obj, tag)
    parts.append(obj)
    return obj

# Repère Blender : avant = -Y, haut = +Z. Tags : 0 corps, 1-4 pattes (AG, AD, ArG, ArD), 5 queue, 6 sacoche, 7 tête
add(L.chain([V((0, 0.95, 0.6)), V((0, 0.6, 0.64)), V((0, 0.2, 0.68)), V((0, -0.25, 0.7)), V((0, -0.65, 0.7)), V((0, -1.0, 0.8))],
            [(0.26, 0.24), (0.38, 0.33), (0.45, 0.39), (0.46, 0.4), (0.38, 0.34), (0.3, 0.27)], "Corps", skin, 2), 0)
head = L.chain([V((0, -0.88, 0.84)), V((0, -1.25, 0.92)), V((0, -1.55, 0.88)), V((0, -1.78, 0.8))],
               [(0.42, 0.38), (0.46, 0.4), (0.36, 0.3), (0.22, 0.18)], "Tete", skin, 2)
add(head, 7)
for s in (-1, 1):
    add(L.uv_sphere("Oeil", (s * 0.26, -1.42, 1.17), (0.17, 0.18, 0.19), eye_white), 7)
    add(L.uv_sphere("IrisAnneau", (s * 0.29, -1.56, 1.17), (0.12, 0.06, 0.14), iris_ring), 7)
    add(L.uv_sphere("Iris", (s * 0.295, -1.59, 1.17), (0.08, 0.04, 0.1), iris), 7)
    add(L.uv_sphere("Reflet", (s * 0.27, -1.62, 1.24), (0.035, 0.015, 0.04), glint), 7)
    add(L.uv_sphere("Joue", (s * 0.3, -1.6, 0.9), (0.08, 0.04, 0.06), cheek), 7)
    add(L.cone("Corne", (s * 0.15, -1.15, 1.22), (s * 0.22, -0.95, 1.45), 0.07, nub, 8), 7)
    if PAL["frill"]:
        add(L.cone("Collerette", (s * 0.36, -1.0, 0.95), (s * 0.7, -0.8, 1.1), 0.1, nub, 8), 7)
front = min((v.co.y for v in head.data.vertices if abs(v.co.x) < 0.06 and abs(v.co.z - 0.78) < 0.06), default=-1.8)
add(L.uv_sphere("Bouche", (0, front + 0.02, 0.78), (0.14, 0.04, 0.025), mouth), 7)
# crête dorsale (hauteur selon la variante), de la nuque à la queue
h = PAL["crest"]
for i, y in enumerate((-0.72, -0.45, 0.55, 0.8, 1.05, 1.3)):
    z = 1.05 if y < 0.6 else 0.95 - (y - 0.6) * 0.35
    add(L.cone("Crete", (0, y, z - 0.06), (0, y + 0.08, z + h), 0.07, nub, 6), 7 if i == 0 else (0 if y < 0.6 else 5))

# queue longue et effilée, légèrement relevée
add(L.chain([V((0, 0.7, 0.6)), V((0, 1.25, 0.52)), V((0, 1.7, 0.48)), V((0, 2.1, 0.55)), V((0, 2.4, 0.7))],
            [0.28, 0.21, 0.15, 0.09, 0.04], "Queue", skin, 2), 5)

# pattes écartées (posture de lézard), griffes vers l'avant
LEGS = {
    1: [V((0.32, -0.5, 0.6)), V((0.62, -0.55, 0.42)), V((0.66, -0.62, 0.14))],   # avant gauche (+X)
    2: [V((-0.32, -0.5, 0.6)), V((-0.62, -0.55, 0.42)), V((-0.66, -0.62, 0.14))],
    3: [V((0.32, 0.45, 0.58)), V((0.64, 0.5, 0.4)), V((0.68, 0.42, 0.14))],      # arrière gauche
    4: [V((-0.32, 0.45, 0.58)), V((-0.64, 0.5, 0.4)), V((-0.68, 0.42, 0.14))],
}
for tag, pts in LEGS.items():
    add(L.chain(pts, [0.17, 0.13, 0.11], "Patte", skin, 2), tag)
    f = pts[-1]
    add(L.uv_sphere("Pied", (f.x, f.y - 0.08, 0.07), (0.15, 0.2, 0.08), skin), tag)
    for k in (-1, 0, 1):
        b = V((f.x + k * 0.07, f.y - 0.26, 0.05))
        add(L.cone("Griffe", b, b + V((0, -0.09, -0.02)), 0.03, claw, 6), tag)

# sacoche dorsale (porte les orbes) + sangle ventrale
add(L.uv_sphere("Sacoche", (0, 0.1, 1.12), (0.36, 0.42, 0.2), leather), 6)
add(L.uv_sphere("Rabat", (0, -0.05, 1.27), (0.3, 0.22, 0.06), leather), 6)
add(L.uv_sphere("Boucle", (0, -0.28, 1.24), (0.06, 0.03, 0.06), buckle), 6)
for s in (-1, 1):
    add(L.chain([V((s * 0.34, 0.1, 1.1)), V((s * 0.46, 0.1, 0.75)), V((s * 0.3, 0.1, 0.38))],
                [0.035, 0.035, 0.035], "Sangle", strap, 1), 6)

liz = L.join(parts, NAME)
print(f"[{NAME}] triangles : {L.tri_count(liz)} -> {L.decimate_to(liz, 6000)}")

CENTER = {"Racine", "Bassin", "Torse", "Cou", "Tete"}
bones = [
    ("Racine", (0, 0, 0), (0, 0, 0.4), None, False),
    ("Bassin", (0, 0.6, 0.64), (0, 0.0, 0.7), "Racine", False),
    ("Torse", (0, 0.0, 0.7), (0, -0.7, 0.72), "Bassin", True),
    ("Cou", (0, -0.7, 0.72), (0, -0.95, 0.86), "Torse", True),
    ("Tete", (0, -0.95, 0.86), (0, -1.75, 0.9), "Cou", True),
    ("Queue1", (0, 0.8, 0.6), (0, 1.25, 0.52), "Bassin", False),
    ("Queue2", (0, 1.25, 0.52), (0, 1.7, 0.48), "Queue1", True),
    ("Queue3", (0, 1.7, 0.48), (0, 2.4, 0.7), "Queue2", True),
]
for tag, (side, parent, nm) in {1: (".L", "Torse", "Avant"), 2: (".R", "Torse", "Avant"),
                                 3: (".L", "Bassin", "Arriere"), 4: (".R", "Bassin", "Arriere")}.items():
    p = LEGS[tag]
    bones += [
        (nm + "Haut" + side, tuple(p[0]), tuple(p[1]), parent, False),
        (nm + "Bas" + side, tuple(p[1]), tuple(p[2]), nm + "Haut" + side, True),
    ]
arm = L.armature("Squelette", bones)

def allowed(co, tag):
    if tag == 0:
        return ["Bassin", "Torse", "Cou"]
    if tag == 7:
        return ["Tete", "Cou"]
    if tag == 5:
        return ["Bassin", "Queue1", "Queue2", "Queue3"]
    if tag == 6:
        return ["Torse", "Bassin"]
    side = ".L" if tag in (1, 3) else ".R"
    nm = "Avant" if tag in (1, 2) else "Arriere"
    return ["Torse" if nm == "Avant" else "Bassin", nm + "Haut" + side, nm + "Bas" + side]

tex = L.bake_textures(liz, OUT, NAME, size=512)
L.weight_by_segments(liz, arm, allowed)
fbx = os.path.join(OUT, NAME + ".fbx")
L.export_fbx(fbx, [arm, liz], actions=False)
print(f"[{NAME}] export :", fbx, tex)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, NAME + ".blend"))
if os.environ.get("SANS_RENDU") == "1":
    sys.exit(0)

L.studio(scene)
scene.cycles.samples = 24
L.ground_disc(L.principled("Herbe", (0.18, 0.42, 0.1), rough=0.9), 8)
for name, (loc, tgt) in {"profil": ((-6.0, -0.3, 1.3), (0, -0.1, 0.7)),
                         "face_34": ((-3.6, -5.0, 2.4), (0, -0.4, 0.7))}.items():
    L.camera(scene, loc, tgt, 45)
    L.render(scene, os.path.join(OUT, f"{NAME}_{name}.png"), (700, 700))
print(f"[{NAME}] terminé")
