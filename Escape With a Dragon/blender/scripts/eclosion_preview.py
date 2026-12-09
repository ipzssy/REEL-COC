# Aperçu Blender de la cinématique d'éclosion (même découpage que HatchReveal.luau, client Roblox) :
# 1 œuf sur socle magique · 2 caméra · 3 rotation/vacillement · 4 runes · 5 charge d'énergie · 6 fissures ·
# 7 ouverture · 8 explosion · 9 apparition du dragon · 10 présentation (action « Presentation ») · (11 fiche = interface
# Roblox, non rendue ici). Usage : python eclosion_preview.py <Dragon.blend> <dossier_sortie> [couleur_rareté hex]
# Ceci est un APERÇU de mise en scène : la version jouable est la cinématique Roblox (à tester en Studio).
import sys, os, math, random, subprocess
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector
import lib_creature as L
import lib_facette as F

args = [a for a in sys.argv[1:] if not a.endswith(".py") and a != "--"]
SRC, OUT = args[0], args[1]
HEX = args[2] if len(args) > 2 else "FFB627"
os.makedirs(OUT, exist_ok=True)
FAST = os.environ.get("APERCU_RAPIDE") == "1"
RC = tuple(int(HEX[i:i + 2], 16) / 255 for i in (0, 2, 4))
scene = L.reset()
scene.frame_start, scene.frame_end = 0, 176
V = Vector
rnd = random.Random(2)

def vis(o, frames):
    """frames : liste (image, visible)."""
    for f, v in frames:
        o.hide_render = not v
        o.hide_viewport = not v
        o.keyframe_insert("hide_render", frame=f)
        o.keyframe_insert("hide_viewport", frame=f)

def key(o, f, loc=None, rot=None, scale=None):
    if loc is not None:
        o.location = loc
        o.keyframe_insert("location", frame=f)
    if rot is not None:
        o.rotation_euler = rot
        o.keyframe_insert("rotation_euler", frame=f)
    if scale is not None:
        o.scale = scale if hasattr(scale, "__len__") else (scale,) * 3
        o.keyframe_insert("scale", frame=f)

F.vitrine(scene, glow=RC, rim2=(0.5, 0.3, 1.0), radius=7.5)

# ---------- œuf (facetté, coquille crème dorée) + réseau de fissures (néon, révélé par groupes) ----------
m_coq = F.mat_facette("Coquille", (0.95, 0.86, 0.62), rough=0.35, metal=0.1)
m_fis = F.mat_neon("Fissure", (1.0, 0.75, 0.25), 9.0)
egg = L.uv_sphere("Oeuf", (0, 0, 0), (1.6, 1.6, 2.1), m_coq, 16, 10)
F.facette(egg, 320, 0.03, seed=4, remesh=0.12)
egg.location = (0, 0, 2.3)
cracks = []
for g in range(5):  # 5 vagues de fissures
    c = F.veines(egg, m_fis, n=4 + 2 * g, steps=5, radius=0.035, offset=0.02, seed=10 + g, name=f"Fissure{g}")
    c.parent = egg
    c.matrix_parent_inverse = egg.matrix_world.inverted()
    cracks.append(c)
# animation de l'œuf : montée, rotations, vacillements, flottement chargé
key(egg, 0, loc=(0, 0, -1.5), rot=(0, 0, 0), scale=0.2)
key(egg, 18, loc=(0, 0, 2.3), rot=(0, 0, 0), scale=1.0)
for i, f in enumerate(range(22, 46, 6)):
    a = 0.22 if i % 2 == 0 else -0.22
    key(egg, f, rot=(0, a, math.radians(60 * (i + 1))))
key(egg, 50, loc=(0, 0, 2.3), rot=(0, 0, math.radians(240)))
key(egg, 84, loc=(0, 0, 2.9), rot=(0, 0, math.radians(300)))
for f in range(86, 100, 2):  # tremblement pendant les fissures
    key(egg, f, rot=(rnd.uniform(-0.08, 0.08), rnd.uniform(-0.08, 0.08), math.radians(300)))
vis(egg, [(0, True), (100, False)])
for g, c in enumerate(cracks):
    vis(c, [(0, False), (78 + g * 4, True), (100, False)])

# ---------- runes : 8 pierres, glyphes en baguettes lumineuses, allumage en cercle ----------
m_pierre = F.mat_facette("Pierre", (0.08, 0.07, 0.11), rough=0.5)
m_rune = F.mat_neon("Rune", RC, 8.0)
for i in range(8):
    a = i / 8 * 2 * math.pi
    p = V((math.cos(a) * 6.0, math.sin(a) * 6.0, 0.9))
    stone = F.eclat(f"Pierre{i}", p - V((0, 0, 0.9)), p + V((0, 0, 1.6)), 0.95, m_pierre, 4, flat=0.75)
    F.facette(stone, 40, 0.03, seed=i)
    n = -p.normalized()
    n.z = 0
    n.normalize()
    t = V((-n.y, n.x, 0))
    face = p + n * 0.55 + V((0, 0, 0.15))
    strokes = [(V((0, 0, -0.45)), V((0, 0, 0.45))), (V((0, 0, 0.1)), t * 0.3 + V((0, 0, 0.4))),
               (V((0, 0, -0.1)), -t * 0.3 + V((0, 0, -0.35)) if i % 2 else t * 0.3 + V((0, 0, -0.05)))]
    glyph = [F.eclat(f"Glyphe{i}", face + a_, face + b_, 0.08, m_rune, 4) for a_, b_ in strokes]
    for gobj in glyph:
        vis(gobj, [(0, False), (36 + i * 3, True)])

# ---------- charge : étincelles aspirées vers l'œuf ----------
m_et = F.mat_neon("Etincelle", (1.0, 0.9, 0.6), 10.0)
m_et2 = F.mat_neon("EtincelleRarete", RC, 10.0)
for i in range(60):
    d = V((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-0.3, 1))).normalized()
    s = L.uv_sphere("Charge", (0, 0, 0), (0.07, 0.07, 0.07), m_et if i % 2 else m_et2, 6, 3)
    f0 = 54 + rnd.randint(0, 24)
    key(s, f0, loc=V((0, 0, 2.8)) + d * rnd.uniform(5, 8))
    key(s, f0 + 8, loc=V((0, 0, 2.8)) + d * 1.4)
    vis(s, [(0, False), (f0, True), (f0 + 8, False)])

# ---------- ouverture : éclats de coquille, gerbe d'étincelles, onde de choc, flash ----------
for i in range(14):
    d = V((math.cos(i * 2.4), math.sin(i * 2.4), rnd.uniform(-0.2, 1.0))).normalized()
    sh = F.eclat("Eclat", V((0, 0, 0)), d * 0.9, 0.45, m_coq, 3, flat=0.3)
    key(sh, 100, loc=V((0, 0, 2.9)) + d * 1.2, rot=(0, 0, 0))
    key(sh, 118, loc=V((0, 0, 2.9)) + d * 9 + V((0, 0, -2)), rot=(rnd.uniform(-4, 4), rnd.uniform(-4, 4), rnd.uniform(-4, 4)))
    vis(sh, [(0, False), (100, True), (120, False)])
for i in range(110):
    d = V((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-0.2, 1.2))).normalized()
    s = L.uv_sphere("Gerbe", (0, 0, 0), (0.06,) * 3, m_et if i % 3 else m_et2, 6, 3)
    sp = rnd.uniform(6, 14)
    key(s, 100, loc=(0, 0, 2.9))
    key(s, 106, loc=V((0, 0, 2.9)) + d * sp * 0.6)
    key(s, 120, loc=V((0, 0, 2.9)) + d * sp + V((0, 0, -3)))
    vis(s, [(0, False), (100, True), (120 + rnd.randint(-4, 4), False)])
bpy.ops.mesh.primitive_torus_add(major_radius=1.0, minor_radius=0.04, location=(0, 0, 0.3))
ring = bpy.context.active_object
ring.data.materials.append(F.mat_neon("Onde", RC, 8.0))
key(ring, 100, scale=0.5)
key(ring, 116, scale=16)
vis(ring, [(0, False), (100, True), (117, False)])
flash = L.uv_sphere("Flash", (0, 0, 2.9), (1, 1, 1), F.mat_neon("FlashBlanc", (1, 0.95, 0.85), 12.0), 12, 6)
key(flash, 99, scale=0.1)
key(flash, 101, scale=2.0)
key(flash, 104, scale=0.1)
vis(flash, [(0, False), (99, True), (105, False)])

# ---------- dragon : ajout depuis son .blend (maillages + squelette + actions), grandit, joue « Presentation » ----------
with bpy.data.libraries.load(SRC, link=False) as (src, dst):
    dst.objects = [n for n in src.objects]
    dst.actions = [n for n in src.actions]
arm = None
for o in dst.objects:
    if o is None:
        continue
    if o.type == "ARMATURE":
        arm = o
    scene.collection.objects.link(o)
assert arm is not None, "squelette introuvable"
pres = next(a for a in dst.actions if a and a.name.startswith("Presentation"))
arm.animation_data_create()
arm.animation_data.action = None
tr = arm.animation_data.nla_tracks.new()
strip = tr.strips.new("Presentation", 108, pres)
strip.extrapolation = "HOLD"
key(arm, 0, loc=(0, 0, 0), rot=(0, 0, math.radians(-25)), scale=0.05)
key(arm, 104, scale=0.05)
key(arm, 118, scale=1.08)
key(arm, 124, scale=1.0)
key(arm, 176, rot=(0, 0, math.radians(10)))
vis_objs = [arm] + [o for o in scene.objects if o.parent == arm]
for o in vis_objs:
    vis(o, [(0, False), (102, True)])

# ---------- caméra ----------
cam = L.camera(scene, (0, -32, 10), (0, 0, 2.5), 40)
cam.rotation_mode = "XYZ"
def cam_key(f, loc, tgt, lens):
    cam.location = V(loc)
    cam.rotation_euler = (V(tgt) - V(loc)).to_track_quat("-Z", "Y").to_euler()
    cam.data.lens = lens
    cam.keyframe_insert("location", frame=f)
    cam.keyframe_insert("rotation_euler", frame=f)
    cam.data.keyframe_insert("lens", frame=f)
cam_key(0, (0, -32, 10), (0, 0, 2.5), 40)
cam_key(30, (-4, -14, 5), (0, 0, 2.6), 45)
cam_key(96, (-3, -11, 4.2), (0, 0, 2.8), 45)
cam_key(100, (-3.3, -11.3, 4.3), (0, 0, 2.8), 45)
cam_key(124, (-9, -19, 7), (0, 0, 4.0), 38)
cam_key(176, (-15, -14, 8), (0, 0, 4.2), 38)

# ---------- rendu ----------
scene.cycles.samples = 8 if FAST else 12
scene.render.resolution_x, scene.render.resolution_y = (480, 480) if FAST else (600, 600)
scene.render.image_settings.file_format = "PNG"
frames_dir = os.path.join(OUT, "images")
os.makedirs(frames_dir, exist_ok=True)
scene.render.filepath = os.path.join(frames_dir, "f_")
step = 2 if FAST else 1
scene.frame_step = step
scene.render.use_overwrite = False  # reprise après interruption : images déjà rendues conservées
bpy.ops.render.render(animation=True)
name = os.path.splitext(os.path.basename(SRC))[0]
mp4 = os.path.join(OUT, f"Eclosion_{name}.mp4")
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", str(24 // step), "-pattern_type", "glob", "-i",
                os.path.join(frames_dir, "f_*.png"), "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "20", mp4], check=True)
for f in (0, 30, 60, 90, 100, 104, 124, 160):
    src = os.path.join(frames_dir, f"f_{f:04d}.png")
    if os.path.exists(src):
        os.replace(src, os.path.join(OUT, f"Eclosion_{name}_{f:03d}.png"))
print("[eclosion] vidéo :", mp4)
