# Dragon de référence v2 n°3 — EXCEPTIONNEL cosmique, famille « serpentins célestes » : Astréon.
# Corps en spirale ascendante à facettes « nébuleuse » (violet/indigo/rose), plaques dorsales sombres bordées d'or,
# ventre en écailles dorées, nageoires et crinière cyan, ramure de bois, barbillons, constellations néon + étoiles.
# Usage : python serpent_v2.py <dossier_sortie>      (module bpy)
# Sorties : Astreon.fbx (corps + squelette en chaîne + animations), Astreon_Neon.fbx, Astreon_Color.png (couleurs des
#           facettes cuites pour SurfaceAppearance), .blend, rendus vitrine.
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector
import lib_creature as L
import lib_facette as F

args = [a for a in sys.argv[1:] if not a.endswith(".py") and a != "--"]
OUT = args[0] if args else "out_astreon"
os.makedirs(OUT, exist_ok=True)
FAST = os.environ.get("APERCU_RAPIDE") == "1"
scene = L.reset()
V = Vector
rnd = random.Random(11)
NOM = "Astreon"

# ---------------- matériaux ----------------
NEB = [(0.09, 0.04, 0.30), (0.20, 0.06, 0.42), (0.05, 0.08, 0.32), (0.42, 0.10, 0.45), (0.13, 0.03, 0.22)]
m_neb = [F.mat_facette(f"Nebuleuse{i}", c, rough=0.3, metal=0.15, emit=c, es=0.25) for i, c in enumerate(NEB)]
m_or = F.mat_facette("Or", (1.0, 0.72, 0.25), rough=0.22, metal=0.9)
m_plaque = F.mat_facette("PlaqueNuit", (0.04, 0.04, 0.16), rough=0.25, metal=0.4)
m_ventre = F.mat_facette("VentreOr", (0.85, 0.6, 0.28), rough=0.3, metal=0.5)
m_nageoire = F.mat_facette("Nageoire", (0.2, 0.85, 1.0), rough=0.3, emit=(0.15, 0.8, 1.0), es=0.8)
m_nageoire2 = F.mat_facette("Nageoire2", (0.45, 0.35, 1.0), rough=0.3, emit=(0.4, 0.3, 1.0), es=0.5)
m_bois = F.mat_facette("Bois", (0.95, 0.85, 0.6), rough=0.3, metal=0.3)
m_dent = F.mat_facette("Dents", (0.97, 0.95, 0.9), rough=0.2)
m_gueule = F.mat_facette("Gueule", (0.4, 0.05, 0.25), rough=0.5, emit=(0.3, 0.8, 1.0), es=0.4)
m_neon = F.mat_neon("Neon", (0.3, 0.9, 1.0), 7.0)
m_etoile = F.mat_neon("Etoile", (1.0, 0.95, 0.8), 14.0)
m_oeil = F.mat_neon("Oeil", (0.85, 1.0, 1.0), 14.0)

parts, neons = [], []

def add(obj, tag):
    for p in obj.data.polygons:
        p.use_smooth = False
    L.tag_part(obj, tag)
    parts.append(obj)
    return obj

def neon(obj, tag):
    L.tag_part(obj, tag)
    neons.append(obj)
    return obj

# ---------------- trajectoire du corps : spirale montante (queue en bas) puis cou vers l'avant (-Y) ----------------
N = 22
spine = []
for i in range(N):
    t = i / (N - 1)
    if t < 0.8:
        u = t / 0.8
        a = math.radians(-200 + 470 * u)
        R = 3.6 - 1.6 * u
        p = V((R * math.sin(a), R * math.cos(a), 0.7 + 6.0 * u ** 1.15))
    else:
        u = (t - 0.8) / 0.2
        last = spine[-1][0]
        p = last + V((0.15 * u, -1.0 - 1.1 * u, 0.55 - 0.45 * u)) * (1 if u > 0 else 0)
    r = 0.12 + 0.7 * math.sin(math.pi * min(1.0, t * 1.15)) ** 0.6
    if t > 0.85:
        r = max(r, 0.55)
    spine.append((p, r))
# lissage léger pour un cou continu
for i in range(N - 4, N):
    spine[i] = (spine[i - 1][0] + (spine[i][0] - spine[i - 1][0]).normalized() * 1.05, spine[i][1])
pts = [p for p, _ in spine]
body = L.skin_mesh("Corps", pts, [(i, i + 1) for i in range(N - 1)], [(r, r * 0.92) for _, r in spine], 1, N // 2, m_neb[0])
L.apply_all(body)
F.facette(body, 1300, 0.04, seed=3, remesh=0.08)
for m in m_neb[1:]:
    body.data.materials.append(m)
for p in body.data.polygons:  # facettes nébuleuse : mélange de teintes, plus claires en spirale le long du corps
    p.material_index = rnd.choices(range(len(NEB)), weights=(4, 3, 3, 1, 2))[0]
add(body, 0)
# constellations (courtes lignes) + étoiles ponctuelles sur le dos
neon(F.veines(body, m_neon, n=26, steps=4, radius=0.022, offset=0.025, seed=5), 0)
stars = []
for v in rnd.sample(list(body.data.vertices), 70):
    c = v.co + v.normal * 0.03
    s = rnd.uniform(0.035, 0.07)
    stars.append(L.uv_sphere("Etoile", tuple(c), (s, s, s), m_etoile, 4, 2))
for s in stars:
    neon(s, 0)

def frame(i):
    """Repère local au segment i : tangente, « dessus » (vers l'extérieur de la spirale + haut), côté."""
    a, b = pts[max(0, i - 1)], pts[min(N - 1, i + 1)]
    tng = (b - a).normalized()
    up = V((0, 0, 1))
    up = (up - tng * up.dot(tng)).normalized()
    side = tng.cross(up).normalized()
    return tng, up, side

# plaques dorsales sombres bordées d'or, écailles ventrales dorées, nageoires cyan
for i in range(1, N - 3):
    tng, up, side = frame(i)
    p, r = spine[i]
    if r < 0.2:
        continue
    for k, (mat, sz, th) in enumerate(((m_or, 1.0, 0.07), (m_plaque, 0.82, 0.11))):
        add(F.plaque("Dos", p + up * (r * 0.86 + 0.02 * k), up, (r * 1.1 * sz, r * 1.2 * sz), mat, along=tng,
                     thick=th, bevel=0.03), 0)
    add(F.plaque("Ventre", p - up * r * 0.85, -up, (r * 1.0, r * 0.75), m_ventre, along=side, thick=0.09, bevel=0.03), 0)
    if i < N - 4:
        base = p + up * r * 0.95
        h = (0.6 + r * 1.6) * (1.0 if i % 2 == 0 else 0.7)
        add(F.eclat("Nageoire", base, base + up * h - tng * h * 0.7, 0.3 + r * 0.15,
                    m_nageoire if i % 4 == 0 else m_nageoire2, 4, flat=0.25), 0)
        for sgn in ((-1, 1) if i % 2 == 0 else ()):
            b2 = p + side * sgn * r * 0.8
            add(F.eclat("Aileron", b2, b2 + side * sgn * h * 0.55 - tng * h * 0.6, 0.12, m_nageoire2, 4, flat=0.25), 0)

# éventail de queue
tng, up, side = frame(0)
for k in range(-2, 3):
    d = (-tng * 1.0 + side * k * 0.35 + up * 0.2).normalized()
    add(F.eclat("EventailQueue", pts[0], pts[0] + d * (1.6 - 0.2 * abs(k)), 0.18, m_nageoire if k % 2 else m_nageoire2, 4,
                flat=0.3), 0)

# petites pattes griffues (deux paires) collées au corps
for i in (N - 7, 7):
    tng, up, side = frame(i)
    p, r = spine[i]
    for sgn in (-1, 1):
        a = p + side * sgn * r * 0.8 - up * r * 0.3
        b = a + side * sgn * 0.6 - up * 0.5 - tng * 0.2
        c = b - up * 0.25 + tng * 0.3
        leg = L.chain([a, b, c], [0.2, 0.14, 0.12], "Patte", m_neb[1], 1)
        add(leg, 0)
        for k in (-1, 0, 1):
            add(F.eclat("Griffe", c, c + tng * 0.28 + side * sgn * 0.08 * k - up * 0.12, 0.05, m_or, 4), 0)

# ---------------- tête ----------------
H = pts[-1]
hdir = (pts[-1] - pts[-2]).normalized()   # vers l'avant
hup = V((0, 0, 1))
hside = hdir.cross(hup).normalized()
def hp(f, s, u):
    return H + hdir * f + hside * s + hup * u
skull = L.chain([hp(-0.3, 0, 0.12), hp(0.6, 0, 0.1), hp(1.4, 0, 0.0), hp(2.1, 0, -0.08)], [0.56, 0.44, 0.33, 0.26], "Crane", m_neb[1], 1)
L.apply_all(skull)
F.facette(skull, 140, 0.02, seed=4)
add(skull, 7)
jaw = L.chain([hp(0.0, 0, -0.34), hp(0.9, 0, -0.44), hp(1.9, 0, -0.42)], [0.36, 0.26, 0.16], "Machoire", m_neb[4], 1)
L.apply_all(jaw)
F.facette(jaw, 70, 0.02, seed=5)
add(jaw, 8)
add(L.uv_sphere("Gueule", tuple(hp(0.8, 0, -0.28)), (0.3, 0.3, 0.1), m_gueule, 8, 4), 8)
for sgn in (-1, 1):
    add(F.eclat("Croc", hp(1.85, sgn * 0.2, -0.12), hp(1.88, sgn * 0.22, -0.6), 0.07, m_dent, 4), 7)
    add(F.eclat("Croc", hp(1.3, sgn * 0.3, -0.1), hp(1.32, sgn * 0.31, -0.42), 0.05, m_dent, 4), 7)
    e = hp(0.45, sgn * 0.5, 0.32)
    neon(F.eclat("Oeil", e - hdir * 0.25 + hup * 0.08, e + hdir * 0.3 - hup * 0.04, 0.12, m_oeil, 4, flat=0.45), 7)
    add(F.plaque("Arcade", hp(0.45, sgn * 0.45, 0.55), hup + hside * sgn * 0.5, (0.45, 0.22), m_or, along=hdir,
                 thick=0.08, bevel=0.03), 7)
    # ramure de bois : tige principale vers l'arrière-haut + 2 andouillers
    a = hp(0.05, sgn * 0.35, 0.55)
    b = a - hdir * 0.9 + hup * 1.2 + hside * sgn * 0.45
    c = b - hdir * 1.0 + hup * 0.6 + hside * sgn * 0.2
    add(F.eclat("Bois", a, b, 0.13, m_bois, 5), 7)
    add(F.eclat("Bois", b - (b - a) * 0.1, c, 0.09, m_bois, 5), 7)
    for f, d in ((0.5, hup * 0.7 + hdir * 0.35), (0.9, hside * sgn * 0.5 + hup * 0.5)):
        q = a.lerp(b, f) if f < 0.8 else b
        add(F.eclat("Andouiller", q, q + d, 0.06, m_bois, 4), 7)
    # barbillons lumineux (longs, tombants)
    w0 = hp(1.9, sgn * 0.22, 0.05)
    wp = [w0 + hside * sgn * (0.9 * math.sin(k / 7 * 2.2)) - hdir * (0.35 * k) - hup * (0.08 * k * k / 7)
          for k in range(8)]
    neon(L.chain(wp, [0.035 - 0.004 * k for k in range(8)], "Barbillon", m_neon, 1), 7)
# crinière cyan derrière la tête (vers l'arrière)
for i in range(30):
    ang = math.radians(-120 + 240 * ((i * 0.618) % 1.0))
    o = hup * math.cos(ang) + hside * math.sin(ang)
    k = rnd.uniform(0, 1)
    base = H - hdir * (0.2 + 1.2 * k) + o * 0.55
    d = (o * 0.6 - hdir * 1.0).normalized()
    add(F.eclat("Criniere", base, base + d * rnd.uniform(1.0, 2.0), rnd.uniform(0.1, 0.18),
                m_nageoire if rnd.random() < 0.6 else m_nageoire2, 4, flat=0.4), 7 if k < 0.3 else 0)

serp = L.join(parts, NOM)
neon_obj = L.join(neons, NOM + "_Neon")
print(f"[{NOM}] triangles corps : {L.tri_count(serp)} · néons : {L.tri_count(neon_obj)}")
assert L.tri_count(serp) < 20000 and L.tri_count(neon_obj) < 20000

# ---------------- squelette en chaîne ----------------
bones = [("Racine", (0, 0, 0), (0, 0, 1.0), None, False)]
prev = "Racine"
CH = list(range(0, N - 1, 2))  # un os tous les 2 points
names = []
for j, i in enumerate(CH):
    a, b = pts[i], pts[min(i + 2, N - 1)]
    n = f"Corps{j + 1}"
    bones.append((n, tuple(a), tuple(b), prev, prev != "Racine"))
    names.append(n)
    prev = n
bones.append(("Tete", tuple(pts[-1]), tuple(hp(2.1, 0, -0.08)), prev, False))
bones.append(("Machoire", tuple(hp(0.0, 0, -0.34)), tuple(hp(1.9, 0, -0.42)), "Tete", False))
arm = L.armature("Squelette", bones)

def allowed(co, tag):
    if tag == 7:
        return ["Tete"]
    if tag == 8:
        return ["Machoire"]
    return names + ["Tete"]

L.weight_by_segments(serp, arm, allowed)
L.weight_by_segments(neon_obj, arm, allowed)

# ---------------- animations (rotations en axes du personnage) ----------------
P = L.Poser(arm)
X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)
NB = len(names)

def wave(ph, amp_z, amp_x, k=0.8, extra=None):
    d = {n: [(Z, amp_z * math.sin(ph - j * k)), (X, amp_x * math.sin(ph * 0.5 - j * k * 0.6))] for j, n in enumerate(names)}
    for kk, v in (extra or {}).items():
        d[kk] = d.get(kk, []) + v if kk != "__root_loc" else v
    return d

ACTIONS = {}
act = L.new_action(arm, "Repos")  # flotte en ondulant doucement, tête qui scrute
for f in range(0, 73, 4):
    ph = f / 72 * 2 * math.pi
    P.key(f, wave(ph, 3.0, 2.0, extra={"Tete": [(Z, 8 * math.sin(ph)), (X, 4 * math.sin(2 * ph))],
                                       "Machoire": [(X, -5 * max(0, math.sin(2 * ph)) ** 4)],
                                       "__root_loc": (0, 0, 0.25 * math.sin(ph))}))
ACTIONS["Repos"] = (act, 0, 72)
act = L.new_action(arm, "Nage")  # déplacement aérien : onde qui parcourt le corps (équivalent « Vol »)
for f in range(0, 37, 2):
    ph = f / 36 * 2 * math.pi
    P.key(f, wave(ph, 9.0, 4.0, 0.9, {"Tete": [(Z, -6 * math.sin(ph - NB * 0.9))]}))
ACTIONS["Nage"] = (act, 0, 36)
act = L.new_action(arm, "Rugissement")
for f, jaw_a, head in ((0, 0, 0), (10, 6, 12), (16, 34, -16), (30, 34, -18), (40, 0, 0)):
    P.key(f, wave(f / 6, 4, 2, extra={"Tete": [(X, head)], f"Corps{NB}": [(X, head * 0.5)], "Machoire": [(X, -jaw_a)]}))
ACTIONS["Rugissement"] = (act, 0, 40)
act = L.new_action(arm, "Presentation")  # se déroule, s'élève, rugit vers la caméra, reprend sa spirale
for f, amp, head, jaw_a, z in ((0, 2, 0, 0, -0.6), (18, 10, 10, 0, 0.2), (34, 6, -14, 30, 0.6), (50, 6, -12, 26, 0.6),
                               (72, 3, 0, 0, 0.3)):
    P.key(f, wave(f / 8, amp, amp * 0.4, extra={"Tete": [(X, head)], "Machoire": [(X, -jaw_a)], "__root_loc": (0, 0, z)}))
ACTIONS["Presentation"] = (act, 0, 72)
for a, _, _ in ACTIONS.values():
    L.cyclic_ease(a)

# ---------------- couleurs des facettes cuites (Roblox : un seul matériau par MeshPart) ----------------
if os.environ.get("SANS_CUISSON") != "1":
    arm.data.pose_position = "REST"
    tex = L.bake_textures(serp, OUT, NOM, size=512 if FAST else 1024)
    arm.data.pose_position = "POSE"
    print("[astreon] textures :", tex)

arm.animation_data.action = ACTIONS["Repos"][0]
L.export_fbx(os.path.join(OUT, f"{NOM}.fbx"), [arm, serp], actions=True)
L.export_fbx(os.path.join(OUT, f"{NOM}_Neon.fbx"), [arm, neon_obj], actions=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, f"{NOM}.blend"))
if os.environ.get("SANS_RENDU") == "1":
    sys.exit(0)

# ---------------- rendus ----------------
F.vitrine(scene, glow=(0.55, 0.3, 1.0), rim2=(0.2, 0.85, 1.0), radius=6.0)
# poussière d'étoiles en arrière-plan
for i in range(160):
    a = rnd.uniform(0, 2 * math.pi)
    d = rnd.uniform(25, 45)
    s = rnd.uniform(0.04, 0.12)
    L.uv_sphere("Fond", (d * math.sin(a), d * math.cos(a), rnd.uniform(2, 30)), (s, s, s), m_etoile, 4, 2)
scene.cycles.samples = 16 if FAST else 64
RES = (560, 700) if FAST else (1000, 1250)

def pose(action, frame):
    arm.animation_data.action = ACTIONS[action][0]
    scene.frame_set(frame)

pose("Repos", 0)
for name, (loc, tgt) in {"face_34": ((-13, -18, 9), (0, 0, 4.5)), "profil": ((-22, 2, 6), (0, 0, 4.5)),
                         "dos_34": ((14, 16, 11), (0, 0, 4.5))}.items():
    L.camera(scene, loc, tgt, 38)
    L.render(scene, os.path.join(OUT, f"{NOM}_{name}.png"), RES)
L.camera(scene, tuple(H + V((-9.0, -8.0, 2.5))), tuple(H + hdir * 0.9 - V((0, 0, 0.3))), 42)
L.render(scene, os.path.join(OUT, f"{NOM}_tete.png"), RES)
pose("Presentation", 40)
L.camera(scene, (-8, -19, 7), (0, 0, 5), 36)
L.render(scene, os.path.join(OUT, f"{NOM}_presentation.png"), RES)
