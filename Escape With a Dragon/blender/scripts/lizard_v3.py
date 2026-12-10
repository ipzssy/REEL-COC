# Lézards transporteurs v3 — style demandé le 2026-12-10 (REFERENCES/lezards_style/NOTES.md), modèles ORIGINAUX :
# corps long, bas et plat ; écailles rondes en tuiles bien visibles ; très grands yeux brillants à gros reflet ;
# museau court et rond ; crête d'épines de la nuque au bout de la queue ; petite langue fourchue colorée.
# Usage : blender -b --factory-startup -P lizard_v3.py -- <onyx|nacre|jade|braise> <dossier_sortie>
# Sorties : Lezard5_<Nom>.fbx (maillage + squelette, sans animation), _Color/_Normal/_Roughness.png, rendus.
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector
import lib_creature as L

args = [a for a in sys.argv if not a.endswith(".py")]
VARIANT = args[-2] if len(args) >= 2 else "onyx"
OUT = os.path.abspath(args[-1] if len(args) >= 2 else "out")
os.makedirs(OUT, exist_ok=True)
V = Vector

PAL = {
    # écailles, joints d'écailles, ventre, épines, iris, langue
    "onyx": dict(scale=(0.035, 0.038, 0.05), rim=(0.16, 0.18, 0.24), belly=(0.09, 0.09, 0.12),
                 spike=(0.02, 0.02, 0.03), iris=(0.05, 0.35, 1.0), tongue=(0.25, 0.65, 1.0), nom="Onyx"),
    "nacre": dict(scale=(0.93, 0.93, 0.95), rim=(0.62, 0.64, 0.7), belly=(1.0, 0.97, 0.95),
                  spike=(0.97, 0.97, 1.0), iris=(0.85, 0.04, 0.06), tongue=(0.95, 0.25, 0.35), nom="Nacre"),
    "jade": dict(scale=(0.12, 0.55, 0.22), rim=(0.04, 0.22, 0.08), belly=(0.75, 0.9, 0.45),
                 spike=(0.95, 0.75, 0.15), iris=(1.0, 0.62, 0.05), tongue=(0.95, 0.35, 0.55), nom="Jade"),
    "braise": dict(scale=(0.85, 0.22, 0.05), rim=(0.35, 0.05, 0.02), belly=(1.0, 0.75, 0.35),
                   spike=(0.15, 0.06, 0.04), iris=(1.0, 0.85, 0.1), tongue=(1.0, 0.45, 0.6), nom="Braise"),
}[VARIANT]
NAME = "Lezard5_" + PAL["nom"]


def tile_skin(name, scale_col, rim_col, belly_col, cells=7.0):
    """Écailles rondes en tuiles : cellules de Voronoï (distance au bord) en dôme, joints contrastés, ventre clair."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    n, l = m.node_tree.nodes, m.node_tree.links
    bsdf = n["Principled BSDF"]
    bsdf.inputs["Roughness"].default_value = 0.32
    tc = n.new("ShaderNodeTexCoord")
    # écailles un peu allongées vers l'arrière (Y), comme des tuiles
    mp = n.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = (1.0, 0.8, 1.0)
    l.new(tc.outputs["Object"], mp.inputs["Vector"])
    vor = n.new("ShaderNodeTexVoronoi")
    vor.feature = "DISTANCE_TO_EDGE"
    vor.inputs["Scale"].default_value = cells
    vor.inputs["Randomness"].default_value = 0.2
    l.new(mp.outputs["Vector"], vor.inputs["Vector"])
    # dôme : 0 sur le joint, 1 vers le centre de l'écaille
    dome = n.new("ShaderNodeMapRange")
    dome.interpolation_type = "SMOOTHSTEP"
    dome.inputs["From Min"].default_value = 0.0
    dome.inputs["From Max"].default_value = 0.2
    l.new(vor.outputs["Distance"], dome.inputs["Value"])
    geo = n.new("ShaderNodeNewGeometry")
    sep = n.new("ShaderNodeSeparateXYZ")
    l.new(geo.outputs["Normal"], sep.inputs["Vector"])
    bm = n.new("ShaderNodeMapRange")
    bm.inputs["From Min"].default_value = -0.2
    bm.inputs["From Max"].default_value = -0.6
    l.new(sep.outputs["Z"], bm.inputs["Value"])
    body = n.new("ShaderNodeMix")
    body.data_type = "RGBA"
    body.inputs[6].default_value = (*scale_col, 1)
    body.inputs[7].default_value = (*belly_col, 1)
    l.new(bm.outputs["Result"], body.inputs["Factor"])
    col = n.new("ShaderNodeMix")
    col.data_type = "RGBA"
    col.inputs[6].default_value = (*rim_col, 1)
    l.new(body.outputs[2], col.inputs[7])
    l.new(dome.outputs["Result"], col.inputs["Factor"])
    l.new(col.outputs[2], bsdf.inputs["Base Color"])
    bp = n.new("ShaderNodeBump")
    bp.inputs["Strength"].default_value = 0.8
    bp.inputs["Distance"].default_value = 0.03
    l.new(dome.outputs["Result"], bp.inputs["Height"])
    l.new(bp.outputs["Normal"], bsdf.inputs["Normal"])
    return m


scene = L.reset()
skin = tile_skin("Ecailles", PAL["scale"], PAL["rim"], PAL["belly"])
iris = L.principled("Iris", PAL["iris"], rough=0.05)
iris_deep = L.principled("IrisFond", tuple(c * 0.45 for c in PAL["iris"]), rough=0.05)
pupil = L.principled("Pupille", (0.01, 0.01, 0.015), rough=0.05)
glint = L.principled("Reflet", (1, 1, 1), rough=0, emit=(1, 1, 1), emit_strength=4)
mouth = L.principled("Bouche", (0.06, 0.02, 0.03), rough=0.5)
tongue = L.principled("Langue", PAL["tongue"], rough=0.25, emit=PAL["tongue"], emit_strength=0.4)
spike = L.principled("Epines", PAL["spike"], rough=0.35)
claw = L.principled("Griffes", (0.9, 0.88, 0.82), rough=0.3)

parts = []
def add(obj, tag):
    L.tag_part(obj, tag)
    parts.append(obj)
    return obj

# Repère : avant = -Y, haut = +Z. Tags : 0 corps (tête et queue comprises), 1-4 pattes (AG, AD, ArG, ArD), 7 tête
# tête ronde + corps long et plat + queue en S : UNE seule chaîne (pas de coutures entre segments)
tail = [V((0, 1.0, 0.36)), V((0.12, 1.6, 0.3)), V((0.3, 2.2, 0.24)), V((0.2, 2.8, 0.18)), V((-0.1, 3.3, 0.14)),
        V((-0.3, 3.7, 0.12))]
axis = [V((0, -2.05, 0.46)), V((0, -1.9, 0.52)), V((0, -1.6, 0.6)), V((0, -1.25, 0.6)), V((0, -0.9, 0.52)),
        V((0, -0.55, 0.46)), V((0, -0.1, 0.44)), V((0, 0.4, 0.43))] + tail
radii = [(0.24, 0.17), (0.42, 0.3), (0.56, 0.4), (0.58, 0.42), (0.44, 0.33), (0.5, 0.34), (0.54, 0.36), (0.5, 0.33),
         0.3, 0.24, 0.18, 0.12, 0.07, 0.025]
head = add(L.chain(axis, radii, "Corps", skin, 2), 0)

# très grands yeux brillants sur les côtés de la tête, regard vers l'avant
for s in (-1, 1):
    c = V((s * 0.38, -1.58, 0.8))
    look = V((s * 0.45, -0.86, 0.2)).normalized()
    add(L.uv_sphere("Paupiere", c - look * 0.06, (0.3, 0.3, 0.3), skin, 24, 14), 7)
    add(L.uv_sphere("Oeil", c + look * 0.04, (0.28, 0.28, 0.28), iris_deep, 24, 14), 7)
    add(L.uv_sphere("Iris", c + look * 0.12, (0.22, 0.22, 0.22), iris, 24, 14), 7)
    add(L.uv_sphere("Pupille", c + look * 0.22, (0.09, 0.09, 0.17), pupil, 16, 10), 7)
    up = V((0, 0, 1))
    side = look.cross(up).normalized()
    add(L.uv_sphere("Reflet", c + look * 0.27 + up * 0.1 - side * s * 0.06, (0.07, 0.07, 0.07), glint, 12, 8), 7)
    add(L.uv_sphere("Reflet2", c + look * 0.28 - up * 0.08 + side * s * 0.05, (0.035, 0.035, 0.035), glint, 10, 6), 7)

# bouche (trait) et langue fourchue qui sort du museau
front = min((v.co.y for v in head.data.vertices if abs(v.co.x) < 0.06 and abs(v.co.z - 0.42) < 0.08), default=-2.2)
add(L.uv_sphere("Bouche", (0, front + 0.05, 0.4), (0.2, 0.05, 0.03), mouth), 7)
t0 = V((0, front + 0.02, 0.39))
t1 = V((0, front - 0.22, 0.33))
add(L.chain([t0, t1], [0.045, 0.04], "Langue", tongue, 1), 7)
for s in (-1, 1):
    add(L.cone("Fourche", t1, t1 + V((s * 0.09, -0.16, -0.04)), 0.035, tongue, 8), 7)

# narines
for s in (-1, 1):
    add(L.uv_sphere("Narine", (s * 0.1, front + 0.1, 0.56), (0.03, 0.02, 0.02), mouth), 7)

# crête d'épines : nuque -> bout de la queue (taille décroissante)
spine = [V((0, -1.25, 1.0)), V((0, -0.85, 0.83)), V((0, -0.45, 0.8)), V((0, 0.0, 0.8)), V((0, 0.45, 0.77)),
         V((0, 0.9, 0.7))] + [t + V((0, 0, r * 0.95)) for t, r in zip(tail[1:], (0.24, 0.18, 0.12, 0.07, 0.03))]
pts = []
for a, b in zip(spine[:-1], spine[1:]):
    for k in range(3):
        pts.append(a.lerp(b, k / 3))
for i, p in enumerate(pts):
    f = i / max(1, len(pts) - 1)
    h = 0.13 * (1 - f) + 0.045
    tag = 7 if p.y < -0.9 else (0 if p.y < 1.0 else 5)
    add(L.cone("Epine", p - V((0, 0, 0.04)), p + V((0, 0.06, h)), 0.06 * (1 - f) + 0.02, spike, 6), tag)

# pattes courtes, très écartées, pieds à 3 doigts
LEGS = {
    1: [V((0.4, -0.6, 0.42)), V((0.72, -0.68, 0.3)), V((0.82, -0.8, 0.07))],
    2: [V((-0.4, -0.6, 0.42)), V((-0.72, -0.68, 0.3)), V((-0.82, -0.8, 0.07))],
    3: [V((0.38, 0.7, 0.38)), V((0.72, 0.8, 0.28)), V((0.84, 0.7, 0.07))],
    4: [V((-0.38, 0.7, 0.38)), V((-0.72, 0.8, 0.28)), V((-0.84, 0.7, 0.07))],
}
for tag, lp in LEGS.items():
    add(L.chain(lp, [0.17, 0.13, 0.1], "Patte", skin, 2), tag)
    f = lp[-1]
    sx = 1 if f.x > 0 else -1
    for k in (-1, 0, 1):
        d = V((sx * 0.12 + k * 0.1, -0.2, 0)).normalized()
        tip = f + d * 0.24 + V((0, 0, -0.03))
        add(L.chain([f, tip], [0.055, 0.04], "Doigt", skin, 1), tag)
        add(L.cone("Griffe", tip, tip + d * 0.07, 0.025, claw, 6), tag)

liz = L.join(parts, NAME)
print(f"[{NAME}] triangles : {L.tri_count(liz)} -> {L.decimate_to(liz, 8000)}")

bones = [
    ("Racine", (0, 0, 0), (0, 0, 0.3), None, False),
    ("Bassin", (0, 0.85, 0.4), (0, -0.1, 0.44), "Racine", False),
    ("Torse", (0, -0.1, 0.44), (0, -0.85, 0.5), "Bassin", True),
    ("Tete", (0, -0.85, 0.52), (0, -2.05, 0.5), "Torse", True),
    ("Queue1", tuple(tail[0]), tuple(tail[2]), "Bassin", False),
    ("Queue2", tuple(tail[2]), tuple(tail[4]), "Queue1", True),
    ("Queue3", tuple(tail[4]), tuple(tail[5]), "Queue2", True),
]
for tag, (sd, parent, nm) in {1: (".L", "Torse", "Avant"), 2: (".R", "Torse", "Avant"),
                              3: (".L", "Bassin", "Arriere"), 4: (".R", "Bassin", "Arriere")}.items():
    lp = LEGS[tag]
    bones += [(nm + "Haut" + sd, tuple(lp[0]), tuple(lp[1]), parent, False),
              (nm + "Bas" + sd, tuple(lp[1]), tuple(lp[2]), nm + "Haut" + sd, True)]
arm = L.armature("Squelette", bones)

def allowed(co, tag):
    if tag == 0:
        if co.y < -0.85:
            return ["Tete", "Torse"]
        if co.y > 1.0:
            return ["Bassin", "Queue1", "Queue2", "Queue3"]
        return ["Bassin", "Torse"]
    if tag == 7:
        return ["Tete", "Torse"]
    if tag == 5:
        return ["Bassin", "Queue1", "Queue2", "Queue3"]
    sd = ".L" if tag in (1, 3) else ".R"
    nm = "Avant" if tag in (1, 2) else "Arriere"
    return ["Torse" if nm == "Avant" else "Bassin", nm + "Haut" + sd, nm + "Bas" + sd]

if os.environ.get("RENDU_SEUL") != "1":
    tex = L.bake_textures(liz, OUT, NAME, size=1024)
    L.weight_by_segments(liz, arm, allowed)
    fbx = os.path.join(OUT, NAME + ".fbx")
    L.export_fbx(fbx, [arm, liz], actions=False)
    print(f"[{NAME}] export :", fbx, tex)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, NAME + ".blend"))
if os.environ.get("SANS_RENDU") == "1":
    sys.exit(0)

L.studio(scene)
scene.cycles.samples = 32
L.ground_disc(L.principled("Herbe", (0.22, 0.5, 0.14), rough=0.9), 10)
for name, (loc, tgt) in {"face_34": ((-3.4, -5.6, 2.6), (0, -0.6, 0.45)),
                         "profil": ((-7.5, 0.6, 1.6), (0, 0.6, 0.4)),
                         "dessus": ((0.01, 0.8, 9.5), (0, 0.8, 0.0))}.items():
    L.camera(scene, loc, tgt, 45)
    L.render(scene, os.path.join(OUT, f"{NAME}_{name}.png"), (700, 700))
print(f"[{NAME}] terminé")
