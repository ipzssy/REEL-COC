# Lézards transporteurs v4 (contrôle qualité du 2026-12-10, référence REFERENCES/lezards_style/) — modèles ORIGINAUX.
# Corps compact et arrondi, grosse tête attachante, yeux intégrés (paupières qui clignent), regard expressif,
# grandes écailles rondes, pattes à coude/genou et doigts, queue expressive, matériaux colorés.
# 4 MORPHOLOGIES réellement différentes (pas seulement des couleurs) :
#   gecko      commun     très rond, tête énorme, doigts à coussinets, queue courte enroulée, aucune épine
#   varan      rare       plus long et bas, museau allongé, queue épaisse, langue fourchue, rangée de bosses
#   basilic    épique     voile sur la tête et sur le dos, pattes arrière plus longues, queue fine
#   collerette légendaire collerette autour du cou, cornes, épines dorsales
# Usage : blender -b --factory-startup -P lizard_v4.py -- <morpho> <couleur> <dossier_sortie>
#   couleurs : onyx nacre jade braise azur rose  (voir COULEURS)
# Sorties : Lezard_<Morpho>_<Couleur>.fbx/.blend (maillage + os), textures, rendus, et animations via export_anims.py
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector, Quaternion
import lib_creature as L

args = [a for a in sys.argv if not a.endswith(".py")]
MORPHO, COULEUR, OUT = (args[-3], args[-2], os.path.abspath(args[-1])) if len(args) >= 3 else ("gecko", "jade", "out")
os.makedirs(OUT, exist_ok=True)
V = Vector
X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)

COULEURS = {
    # écaille, joint, ventre, accent (épines/voile/doigts), iris, langue/joues
    "onyx": ((0.04, 0.045, 0.07), (0.3, 0.36, 0.55), (0.12, 0.12, 0.18), (0.08, 0.1, 0.2), (0.05, 0.45, 1.0), (0.3, 0.7, 1.0)),
    "nacre": ((0.95, 0.94, 0.96), (0.6, 0.62, 0.72), (1.0, 0.96, 0.92), (0.85, 0.88, 0.98), (0.9, 0.05, 0.08), (0.95, 0.35, 0.45)),
    "jade": ((0.2, 0.75, 0.25), (0.05, 0.35, 0.12), (0.95, 0.95, 0.5), (1.0, 0.55, 0.1), (1.0, 0.7, 0.05), (1.0, 0.45, 0.6)),
    "braise": ((1.0, 0.35, 0.08), (0.45, 0.06, 0.02), (1.0, 0.85, 0.45), (0.35, 0.08, 0.04), (1.0, 0.9, 0.15), (1.0, 0.4, 0.6)),
    "azur": ((0.15, 0.5, 1.0), (0.04, 0.15, 0.45), (0.75, 0.95, 1.0), (1.0, 0.85, 0.2), (0.15, 0.95, 0.75), (1.0, 0.45, 0.65)),
    "rose": ((1.0, 0.5, 0.75), (0.55, 0.15, 0.4), (1.0, 0.9, 0.95), (0.6, 0.3, 0.95), (0.4, 0.15, 0.85), (1.0, 0.3, 0.5)),
}
SC, RIM, BELLY, ACC, IRIS, TONGUE = COULEURS[COULEUR]

# ---- paramètres de morphologie ----
M = {
    "gecko": dict(head=(0.72, 0.6, 0.56), snout=0.42, body=[(0.52, 0.45), (0.58, 0.5), (0.52, 0.45), (0.42, 0.36)],
                  blen=1.1, tail=1.8, tail_r=0.38, curl=0.8, leg=0.9, rear=1.0, spikes=0, pads=True, tongue=False,
                  sail_head=False, sail_back=False, frill=False, horns=False, bumps=False, eye=0.28, cells=5.5),
    "varan": dict(head=(0.55, 0.42, 0.44), snout=0.75, body=[(0.46, 0.36), (0.52, 0.4), (0.5, 0.38), (0.42, 0.32)],
                  blen=1.7, tail=2.4, tail_r=0.34, curl=0.25, leg=1.0, rear=1.05, spikes=0, pads=False, tongue=True,
                  sail_head=False, sail_back=False, frill=False, horns=False, bumps=True, eye=0.21, cells=6.5),
    "basilic": dict(head=(0.6, 0.5, 0.5), snout=0.5, body=[(0.44, 0.4), (0.5, 0.44), (0.46, 0.4), (0.36, 0.32)],
                    blen=1.3, tail=2.3, tail_r=0.26, curl=0.5, leg=1.0, rear=1.35, spikes=0, pads=False, tongue=False,
                    sail_head=True, sail_back=True, frill=False, horns=False, bumps=False, eye=0.25, cells=6.0),
    "collerette": dict(head=(0.62, 0.5, 0.5), snout=0.5, body=[(0.48, 0.4), (0.55, 0.45), (0.5, 0.42), (0.4, 0.34)],
                       blen=1.35, tail=2.0, tail_r=0.3, curl=0.6, leg=1.0, rear=1.1, spikes=12, pads=False,
                       tongue=False, sail_head=False, sail_back=False, frill=True, horns=True, bumps=False, eye=0.25,
                       cells=6.0),
}[MORPHO]
NAME = f"Lezard_{MORPHO.capitalize()}_{COULEUR.capitalize()}"


def tile_skin(name, cells):
    """Grandes écailles rondes en tuiles (Voronoï distance au bord -> dôme), joints colorés, ventre clair."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    n, l = m.node_tree.nodes, m.node_tree.links
    bsdf = n["Principled BSDF"]
    bsdf.inputs["Roughness"].default_value = 0.3
    bsdf.inputs["Coat Weight"].default_value = 0.4
    tc = n.new("ShaderNodeTexCoord")
    mp = n.new("ShaderNodeMapping")
    mp.inputs["Scale"].default_value = (1.0, 0.75, 1.0)
    l.new(tc.outputs["Object"], mp.inputs["Vector"])
    vor = n.new("ShaderNodeTexVoronoi")
    vor.feature = "DISTANCE_TO_EDGE"
    vor.inputs["Scale"].default_value = cells
    vor.inputs["Randomness"].default_value = 0.45
    l.new(mp.outputs["Vector"], vor.inputs["Vector"])
    dome = n.new("ShaderNodeMapRange")
    dome.interpolation_type = "SMOOTHSTEP"
    dome.inputs["From Min"].default_value = 0.0
    dome.inputs["From Max"].default_value = 0.22
    l.new(vor.outputs["Distance"], dome.inputs["Value"])
    # reflet clair au sommet de chaque écaille (aspect brillant de la référence)
    top = n.new("ShaderNodeMapRange")
    top.inputs["From Min"].default_value = 0.3
    top.inputs["From Max"].default_value = 0.45
    l.new(vor.outputs["Distance"], top.inputs["Value"])
    geo = n.new("ShaderNodeNewGeometry")
    sep = n.new("ShaderNodeSeparateXYZ")
    l.new(geo.outputs["Normal"], sep.inputs["Vector"])
    bm = n.new("ShaderNodeMapRange")
    bm.inputs["From Min"].default_value = -0.25
    bm.inputs["From Max"].default_value = -0.65
    l.new(sep.outputs["Z"], bm.inputs["Value"])
    body = n.new("ShaderNodeMix")
    body.data_type = "RGBA"
    body.inputs[6].default_value = (*SC, 1)
    body.inputs[7].default_value = (*BELLY, 1)
    l.new(bm.outputs["Result"], body.inputs["Factor"])
    shine = n.new("ShaderNodeMix")
    shine.data_type = "RGBA"
    shine.blend_type = "SCREEN"
    l.new(body.outputs[2], shine.inputs[6])
    shine.inputs[7].default_value = (*(min(1, c * 0.6 + 0.12) for c in RIM), 1)
    l.new(top.outputs["Result"], shine.inputs["Factor"])
    col = n.new("ShaderNodeMix")
    col.data_type = "RGBA"
    col.inputs[6].default_value = (*RIM, 1)
    l.new(shine.outputs[2], col.inputs[7])
    l.new(dome.outputs["Result"], col.inputs["Factor"])
    l.new(col.outputs[2], bsdf.inputs["Base Color"])
    bp = n.new("ShaderNodeBump")
    bp.inputs["Strength"].default_value = 0.9
    bp.inputs["Distance"].default_value = 0.04
    l.new(dome.outputs["Result"], bp.inputs["Height"])
    l.new(bp.outputs["Normal"], bsdf.inputs["Normal"])
    return m


scene = L.reset()
skin = tile_skin("Ecailles", M["cells"])
lidmat = L.principled("Paupiere", tuple(c * 0.75 for c in RIM), rough=0.35)
iris_out = L.principled("IrisBord", tuple(c * 0.35 for c in IRIS), rough=0.05)
iris = L.principled("Iris", IRIS, rough=0.05)
iris_in = L.principled("IrisCoeur", tuple(min(1, c * 0.6 + 0.4) for c in IRIS), rough=0.05)
pupil = L.principled("Pupille", (0.01, 0.01, 0.015), rough=0.05)
glint = L.principled("Reflet", (1, 1, 1), rough=0, emit=(1, 1, 1), emit_strength=3)
mouth = L.principled("Bouche", (0.07, 0.02, 0.03), rough=0.5)
tongue = L.principled("Langue", TONGUE, rough=0.3)
blush = L.principled("Joues", TONGUE, rough=0.6)
accent = L.principled("Accent", ACC, rough=0.35)
claw = L.principled("Griffes", (0.95, 0.92, 0.85), rough=0.3)

parts = []
def add(obj, tag):
    L.tag_part(obj, tag)
    parts.append(obj)
    return obj

# Repère : avant = -Y, haut = +Z. Tags : 0 tronc, 1-4 pattes (AG AD ArG ArD), 5 queue, 7 tête, 8/9 paupières G/D
hw, hh, hl = M["head"]        # demi-largeur, demi-hauteur, demi-longueur du crâne
blen = M["blen"]
y_neck = -blen / 2
hc = V((0, y_neck - hl * 0.95, 0.62 + hh * 0.35))      # centre du crâne
snout_tip = hc + V((0, -hl - M["snout"] * 0.55, -hh * 0.35))

# tronc : chaîne nuque -> bassin (compact), tête : chaîne crâne -> museau ; recouvrement pour fondre la jonction
br = M["body"]
add(L.chain([V((0, y_neck - 0.35, 0.64)), V((0, y_neck + blen * 0.3, 0.58)), V((0, y_neck + blen * 0.7, 0.55)),
             V((0, blen / 2 + 0.1, 0.5))], br, "Tronc", skin, 2), 0)
add(L.chain([hc + V((0, hl * 0.9, -hh * 0.25)), hc, hc + V((0, -hl * 0.6, -hh * 0.12)), snout_tip],
            [(hw * 0.85, hh * 0.85), (hw, hh), (hw * 0.86, hh * 0.8), (hw * 0.45, hh * 0.42)], "Tete", skin, 2), 7)

# queue expressive : enroulement vers le haut/côté selon la morphologie
tail = []
n_t = 7
for i in range(n_t):
    f = i / (n_t - 1)
    ang = f * f * M["curl"] * 2.4
    y = blen / 2 + 0.05 + M["tail"] * f
    tail.append(V((0.9 * (1 - math.cos(ang)) * M["curl"], y - 0.6 * math.sin(ang) * M["curl"] * f,
                   0.5 - 0.38 * f + 0.25 * math.sin(ang) * M["curl"] * f)))
tail_r = [max(0.03, M["tail_r"] * (1 - f) ** 1.2) for f in [i / (n_t - 1) for i in range(n_t)]]
add(L.chain(tail, tail_r, "Queue", skin, 2), 5)

# yeux intégrés : globe en partie dans le crâne, paupière supérieure (os qui cligne), iris en 3 tons, 2 reflets
ER = M["eye"]
EYES = {}
for s, tag in ((-1, 8), (1, 9)):
    c = hc + V((s * hw * 0.62, -hl * 0.42, hh * 0.35))
    look = V((s * 0.42, -0.9, 0.05)).normalized()
    EYES[s] = (c, look)
    add(L.uv_sphere("Globe", c, (ER, ER, ER), iris_out, 24, 14), 7)
    add(L.uv_sphere("Iris", c + look * ER * 0.22, (ER * 0.9,) * 3, iris, 24, 14), 7)
    add(L.uv_sphere("IrisCoeur", c + look * ER * 0.58, (ER * 0.58,) * 3, iris_in, 20, 12), 7)
    add(L.uv_sphere("Pupille", c + look * ER * 0.86, (ER * 0.36, ER * 0.36, ER * 0.46), pupil, 16, 10), 7)
    up = V((0, 0, 1))
    side = look.cross(up).normalized()
    add(L.uv_sphere("Reflet", c + look * ER * 1.08 + up * ER * 0.3 - side * s * ER * 0.2, (ER * 0.24,) * 3, glint, 12, 8), 7)
    add(L.uv_sphere("Reflet2", c + look * ER * 1.12 - up * ER * 0.22 + side * s * ER * 0.18, (ER * 0.1,) * 3, glint, 8, 6), 7)
    # paupière supérieure : calotte légèrement plus grande que le globe, ouverte au repos (tournée vers le haut/arrière)
    lid = L.uv_sphere("Paupiere", c, (ER * 1.1, ER * 1.1, ER * 1.1), lidmat, 24, 12)
    me = lid.data
    import bmesh
    bm_ = bmesh.new()
    bm_.from_mesh(me)
    # garde la calotte haute-arrière (coordonnées locales de l'objet = monde, la sphère est cuite à sa place)
    kill = [v for v in bm_.verts if (v.co - c).normalized().dot(V((0, 0.45, 0.89)).normalized()) < 0.05]
    bmesh.ops.delete(bm_, geom=kill, context="VERTS")
    bm_.to_mesh(me)
    bm_.free()
    add(lid, tag)
    # sourcil (bosse d'écailles) pour l'expression
    add(L.uv_sphere("Sourcil", c + V((s * 0.02, 0.06, ER * 1.02)), (ER * 0.9, ER * 0.55, ER * 0.28), skin, 16, 8), 7)

# bouche souriante (arc de petites sphères), joues roses, narines
smile = []
for k in range(9):
    t = (k / 8 - 0.5) * 2
    smile.append(snout_tip + V((t * hw * 0.55, 0.05 + abs(t) ** 1.6 * hl * 0.55, -hh * 0.12 + abs(t) * hh * 0.18)))
add(L.chain(smile, [0.022] * len(smile), "Bouche", mouth, 1), 7)
for s in (-1, 1):
    add(L.uv_sphere("Joue", snout_tip + V((s * hw * 0.55, hl * 0.55, hh * 0.05)), (0.1, 0.05, 0.06), blush), 7)
    add(L.uv_sphere("Narine", snout_tip + V((s * 0.08, 0.02, hh * 0.25)), (0.03, 0.02, 0.02), mouth), 7)
if M["tongue"]:
    t0 = snout_tip + V((0, 0.02, -hh * 0.12))
    t1 = t0 + V((0, -0.28, -0.05))
    add(L.chain([t0, t1], [0.045, 0.04], "Langue", tongue, 1), 7)
    for s in (-1, 1):
        add(L.cone("Fourche", t1, t1 + V((s * 0.09, -0.15, -0.03)), 0.035, tongue, 8), 7)

# ornements par morphologie
if M["sail_head"]:
    for k in range(5):
        p = hc + V((0, hl * 0.2 + k * 0.12, hh * 0.85 - k * 0.05))
        add(L.cone("VoileTete", p, p + V((0, 0.18, 0.55 - k * 0.06)), 0.09, accent, 8), 7)
if M["sail_back"]:
    for k in range(9):
        y = y_neck + 0.15 + k * blen / 9
        h = 0.55 * math.sin((k + 1) / 10 * math.pi)
        add(L.cone("Voile", V((0, y, 0.95)), V((0, y + 0.08, 0.95 + h)), 0.1, accent, 8), 0)
if M["frill"]:
    for k in range(11):
        a = (k / 10 - 0.5) * math.pi * 1.25
        base = V((math.sin(a) * hw * 0.85, y_neck - 0.2, 0.62 + math.cos(a) * hh * 0.85))
        tip = base + V((math.sin(a) * 0.55, 0.12, math.cos(a) * 0.55))
        add(L.cone("Collerette", base, tip, 0.16, accent, 8), 7)
if M["horns"]:
    for s in (-1, 1):
        b = hc + V((s * hw * 0.45, hl * 0.25, hh * 0.8))
        add(L.cone("Corne", b, b + V((s * 0.18, 0.35, 0.3)), 0.08, accent, 8), 7)
if M["spikes"]:
    sp = [V((0, y_neck + k * blen / 6, 0.98 - k * 0.03)) for k in range(6)] + \
         [t + V((0, 0, r * 0.9)) for t, r in zip(tail[1:5], tail_r[1:5])]
    for i, p in enumerate(sp):
        h = 0.18 * (1 - i / len(sp)) + 0.05
        add(L.cone("Epine", p - V((0, 0, 0.04)), p + V((0, 0.06, h)), 0.06, accent, 6), 0 if p.y < blen / 2 else 5)
if M["bumps"]:
    for k in range(8):
        p = V((0, y_neck + k * (blen + 0.6) / 8, 0.95 - max(0, k - 5) * 0.12))
        add(L.uv_sphere("Bosse", p, (0.07, 0.09, 0.06), accent, 10, 6), 0 if p.y < blen / 2 else 5)

# pattes : épaule/hanche -> coude/genou (vers l'extérieur et le haut) -> poignet/cheville -> doigts
LEGS = {}
for tag, (sx, front) in {1: (1, True), 2: (-1, True), 3: (1, False), 4: (-1, False)}.items():
    k = M["leg"] * (1.0 if front else M["rear"])
    y0 = y_neck + 0.25 if front else blen / 2 - 0.1
    sh = V((sx * br[1][0] * 0.75, y0, 0.52))
    el = sh + V((sx * 0.32 * k, (-0.08 if front else 0.12) * k, 0.02))
    wr = V((el.x + sx * 0.06, el.y + (-0.1 if front else 0.0), 0.1))
    LEGS[tag] = [sh, el, wr]
    add(L.chain([sh, el, wr], [0.17 * k, 0.13 * k, 0.1 * k], "Patte", skin, 2), tag)
    for j in range(4 if M["pads"] else 3):
        a = math.radians(-35 + j * (70 / (3 if M["pads"] else 2))) * (1 if sx > 0 else -1)
        d = V((math.sin(a) * sx * 0.7 + sx * 0.3, -math.cos(a), 0)).normalized()
        tip = wr + d * 0.22 * k + V((0, 0, -0.06))
        add(L.chain([wr, tip], [0.06 * k, 0.045 * k], "Doigt", skin, 1), tag)
        if M["pads"]:
            add(L.uv_sphere("Coussinet", tip + d * 0.03, (0.06 * k,) * 3, accent, 10, 6), tag)
        else:
            add(L.cone("Griffe", tip, tip + d * 0.07, 0.025, claw, 6), tag)

liz = L.join(parts, NAME)

# ---- squelette ----
tc = [tuple(t) for t in tail]
bones = [
    ("Racine", (0, 0, 0), (0, 0, 0.3), None, False),
    ("Bassin", (0, blen / 2, 0.5), (0, 0.0, 0.56), "Racine", False),
    ("Torse", (0, 0.0, 0.56), (0, y_neck, 0.62), "Bassin", True),
    ("Cou", (0, y_neck, 0.62), tuple(hc + V((0, hl * 0.6, -hh * 0.2))), "Torse", True),
    ("Tete", tuple(hc + V((0, hl * 0.6, -hh * 0.2))), tuple(snout_tip), "Cou", True),
    ("Queue1", tc[0], tc[2], "Bassin", False),
    ("Queue2", tc[2], tc[4], "Queue1", True),
    ("Queue3", tc[4], tc[6], "Queue2", True),
]
for s, sd in ((-1, ".R"), (1, ".L")):
    c, look = EYES[s]
    bones.append(("Paupiere" + sd, tuple(c), tuple(c + V((s * 0.3, 0, 0))), "Tete", False))
for tag, (sd, parent, nm) in {1: (".L", "Torse", "Avant"), 2: (".R", "Torse", "Avant"),
                              3: (".L", "Bassin", "Arriere"), 4: (".R", "Bassin", "Arriere")}.items():
    lp = LEGS[tag]
    bones += [(nm + "Haut" + sd, tuple(lp[0]), tuple(lp[1]), parent, False),
              (nm + "Bas" + sd, tuple(lp[1]), tuple(lp[2]), nm + "Haut" + sd, True)]
arm = L.armature("Squelette", bones)

def allowed(co, tag):
    if tag == 0:
        return ["Bassin", "Torse", "Cou"]
    if tag == 7:
        return ["Tete", "Cou"] if co.y > hc.y + hl * 0.4 else ["Tete"]
    if tag == 8:
        return ["Paupiere.R"]
    if tag == 9:
        return ["Paupiere.L"]
    if tag == 5:
        return ["Bassin", "Queue1", "Queue2", "Queue3"]
    sd = ".L" if tag in (1, 3) else ".R"
    nm = "Avant" if tag in (1, 2) else "Arriere"
    return ["Torse" if nm == "Avant" else "Bassin", nm + "Haut" + sd, nm + "Bas" + sd]

# réduction AVANT la pondération : decimate_to applique TOUS les modificateurs (dont Armature, ce qui
# supprimerait le skinning à l'export). L'attribut entier « part » doit survivre à la réduction.
print(f"[{NAME}] triangles : {L.tri_count(liz)} -> {L.decimate_to(liz, 9000)}")
assert liz.data.attributes.get("part"), "attribut part perdu"
L.weight_by_segments(liz, arm, allowed)
used = {g.name for g in liz.vertex_groups if any(g.index in [x.group for x in v.groups if x.weight > 0.01] for v in liz.data.vertices)}
print(f"[{NAME}] os pondérés : {len(used)}/{len(arm.data.bones)}", sorted(set(b.name for b in arm.data.bones) - used))

# ---- animations (os en axes du personnage : X droite, Y arrière, Z haut) ----
P = L.Poser(arm)

def merge(*ds):
    out = {}
    for d in ds:
        for k, v in d.items():
            out[k] = (out.get(k, []) + v) if k != "__root_loc" else v
    return out

def blink(closed):
    # paupière ouverte = 0 ; fermée = rotation vers l'avant/bas autour de l'axe latéral
    a = 115 * closed
    return {"Paupiere.L": [(X, -a)], "Paupiere.R": [(X, -a)]}

def tail_wave(ph, amp, lift=0.0):
    return {f"Queue{i + 1}": [(Z, amp * math.sin(ph - i * 0.9)), (X, lift)] for i in range(3)}

def gait(ph, stride, lift, spine):
    """Marche diagonale de lézard : pattes opposées ensemble, colonne en S."""
    d = {}
    for nm, sd, off in (("Avant", ".L", 0), ("Arriere", ".R", 0), ("Avant", ".R", math.pi), ("Arriere", ".L", math.pi)):
        s = math.sin(ph + off)
        c = max(0.0, math.cos(ph + off))
        sgn = 1 if sd == ".L" else -1
        d[nm + "Haut" + sd] = [(Z, -sgn * stride * s), (Y, sgn * lift * c)]
        d[nm + "Bas" + sd] = [(Y, -sgn * lift * 0.6 * c)]
    d["Torse"] = [(Z, spine * math.sin(ph))]
    d["Bassin"] = [(Z, -spine * 0.6 * math.sin(ph))]
    return d

def eyes_open_with_blink(f, at, length=4):
    x = abs(f - at)
    return blink(max(0.0, 1 - x / (length / 2))) if x < length / 2 else blink(0)

ANIMS = {}
# Repos (respiration, regard, queue, clignement) — 72 images
L.new_action(arm, "Repos")
for f in range(0, 73, 3):
    ph = f / 72 * math.pi * 2
    P.key(f, merge({"Torse": [(X, 2.5 * math.sin(ph * 2))], "Cou": [(Z, 10 * math.sin(ph)), (X, -3 * math.sin(ph * 2))],
                    "Tete": [(Z, 6 * math.sin(ph + 0.6))]},
                   tail_wave(ph, 9, 4), eyes_open_with_blink(f, 45)))
# Marche — 24 images
L.new_action(arm, "Marche")
for f in range(0, 25, 2):
    ph = f / 24 * math.pi * 2
    P.key(f, merge(gait(ph, 28, 22, 9), tail_wave(ph + 1.2, 16), {"Tete": [(Z, -5 * math.sin(ph))]},
                   {"__root_loc": (0, 0, 0.03 * abs(math.sin(ph)))}))
# Course — 14 images
L.new_action(arm, "Course")
for f in range(0, 15, 1):
    ph = f / 14 * math.pi * 2
    P.key(f, merge(gait(ph, 42, 35, 15), tail_wave(ph + 1.5, 22, 6), {"Tete": [(Z, -8 * math.sin(ph)), (X, -6)]},
                   {"__root_loc": (0, 0, 0.08 * abs(math.sin(ph)))}))
# Transport (orbe sur le dos : marche plus raide, tête haute, fier) — 24 images
L.new_action(arm, "Transport")
for f in range(0, 25, 2):
    ph = f / 24 * math.pi * 2
    P.key(f, merge(gait(ph, 22, 18, 5), tail_wave(ph + 1.2, 10, 8), {"Cou": [(X, -12)], "Tete": [(X, -6)]},
                   eyes_open_with_blink(f, 16)))
# Récolte (tête vers le sol, attrape l'orbe, relève la tête) — 36 images
L.new_action(arm, "Recolte")
for f, (dn, tail_up) in {0: (0, 0), 8: (30, 6), 14: (38, 10), 18: (30, 10), 26: (-14, 4), 36: (0, 0)}.items():
    P.key(f, merge({"Cou": [(X, dn * 0.6)], "Tete": [(X, dn * 0.5)],
                    "AvantHaut.L": [(Y, -dn * 0.25)], "AvantHaut.R": [(Y, dn * 0.25)]},
                   tail_wave(f / 6, 8, tail_up), blink(0.8 if f == 14 else 0)))
# Vente (se dresse, lance l'orbe vers le stand, petit saut de joie) — 36 images
L.new_action(arm, "Vente")
for f, (rear, toss, hop) in {0: (0, 0, 0), 8: (-18, -10, 0), 14: (-26, 25, 0.06), 20: (-8, 10, 0.18),
                            28: (0, 0, 0), 36: (0, 0, 0)}.items():
    P.key(f, merge({"Bassin": [(X, rear * 0.4)], "Torse": [(X, rear)], "Cou": [(X, toss)], "Tete": [(X, toss * 0.4)],
                    "AvantHaut.L": [(Y, rear * 0.8)], "AvantHaut.R": [(Y, -rear * 0.8)]},
                   tail_wave(f / 4, 14, 10), blink(1 if f == 20 else 0), {"__root_loc": (0, 0, hop)}))
for a in bpy.data.actions:
    L.cyclic_ease(a)

if os.environ.get("RENDU_SEUL") != "1":
    tex = L.bake_textures(liz, OUT, NAME, size=1024)
    L.export_fbx(os.path.join(OUT, NAME + ".fbx"), [arm, liz], actions=False)
    print(f"[{NAME}] export :", tex)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, NAME + ".blend"))
if os.environ.get("SANS_RENDU") == "1":
    sys.exit(0)

arm.animation_data.action = bpy.data.actions["Repos"]
scene.frame_set(0)
L.studio(scene)
scene.cycles.samples = 32
L.ground_disc(L.principled("Herbe", (0.25, 0.55, 0.16), rough=0.9), 10)
size = blen + M["tail"] + hl * 2 + M["snout"]
for name, (loc, tgt) in {"face_34": ((-1.6 - size * 0.25, -2.2 - size * 0.45, 1.7), (0, -0.5, 0.55)),
                         "profil": ((-3.4 - size * 0.45, 0.3, 1.1), (0, 0.3, 0.5))}.items():
    L.camera(scene, loc, tgt, 45)
    L.render(scene, os.path.join(OUT, f"{NAME}_{name}.png"), (640, 640))
print(f"[{NAME}] terminé")
