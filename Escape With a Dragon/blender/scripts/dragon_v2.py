# Dragons de référence v2 — style « facetté à néons » (REFERENCES/DIRECTION_ARTISTIQUE_V2.md, videos_v2/ANALYSE.md).
# Usage : python dragon_v2.py <modele> <dossier_sortie>      modele = braisillon | orageante
#   braisillon : dragon COMMUN de départ, famille quadrupède classique, feu (corps anthracite, fissures de braise).
#   orageante  : dragon LÉGENDAIRE élémentaire, famille wyverne (ailes = bras), orage (plaques marine, éclairs cyan).
# Le cosmique serpentin est dans serpent_v2.py (squelette différent).
# Sorties : <Nom>.fbx (corps facetté + squelette + animations), <Nom>_Neon.fbx (veines lumineuses, même squelette,
#           à poser en MeshPart Material=Neon dans Roblox), .blend, rendus vitrine (angles, tête, poses).
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy, bmesh
from mathutils import Vector
import lib_creature as L
import lib_facette as F

args = [a for a in sys.argv[1:] if not a.endswith(".py") and a != "--"]
MODEL = args[0] if args else "braisillon"
OUT = args[1] if len(args) > 1 else "out_" + MODEL
os.makedirs(OUT, exist_ok=True)
FAST = os.environ.get("APERCU_RAPIDE") == "1"
VIEWS_ONLY = os.environ.get("VUES_SEULES") == "1"
scene = L.reset()
V = Vector
rnd = random.Random(7)

# ---------------- palettes par modèle ----------------
CFG = {
    "braisillon": dict(
        nom="Braisillon", wyvern=False,
        corps=(0.07, 0.035, 0.03), ventre=(0.32, 0.11, 0.04), plaque=(0.16, 0.05, 0.04), eclat=(1.0, 0.22, 0.02),
        eclat2=(0.45, 0.03, 0.02), corne=(0.16, 0.10, 0.09), neon=(1.0, 0.42, 0.06), neon2=(1.0, 0.75, 0.2),
        membrane=(0.10, 0.02, 0.018), glow=(1.0, 0.35, 0.08), rim2=(1.0, 0.65, 0.25),
        es=0.9, veines=30, criniere=44, echelle=1.15,
    ),
    "orageante": dict(
        nom="Orageante", wyvern=True,
        corps=(0.035, 0.05, 0.12), ventre=(0.10, 0.16, 0.30), plaque=(0.06, 0.09, 0.22), eclat=(0.10, 0.45, 1.0),
        eclat2=(0.12, 0.25, 0.70), corne=(0.85, 0.88, 0.95), neon=(0.25, 0.9, 1.0), neon2=(0.85, 0.95, 1.0),
        membrane=(0.02, 0.04, 0.12), glow=(0.25, 0.55, 1.0), rim2=(0.65, 0.35, 1.0),
        es=0.3, veines=42, criniere=56, echelle=1.35,
    ),
}[MODEL]
NOM = CFG["nom"]

# ---------------- matériaux (ombrage plat, peu de rugosité : facettes lisibles) ----------------
m_corps = F.mat_facette("Corps", CFG["corps"], rough=0.38, metal=0.1)
m_ventre = F.mat_facette("Ventre", CFG["ventre"], rough=0.42)
m_plaque = F.mat_facette("Plaque", CFG["plaque"], rough=0.25, metal=0.35)
m_eclat = F.mat_facette("Eclat", CFG["eclat"], rough=0.3, emit=CFG["eclat"], es=CFG["es"])
m_eclat2 = F.mat_facette("Eclat2", CFG["eclat2"], rough=0.35)
m_corne = F.mat_facette("Corne", CFG["corne"], rough=0.3, metal=0.2)
m_dent = F.mat_facette("Dents", (0.97, 0.95, 0.9), rough=0.2)
m_gueule = F.mat_facette("Gueule", (0.45, 0.05, 0.06), rough=0.5, emit=CFG["neon"], es=0.4)
m_membrane = F.mat_facette("Membrane", CFG["membrane"], rough=0.5)
mb = m_membrane.node_tree.nodes["Principled BSDF"]
mb.inputs["Emission Color"].default_value = (*CFG["neon"], 1)
mb.inputs["Emission Strength"].default_value = 0.025
mb.inputs["Specular IOR Level"].default_value = 0.2
m_neon = F.mat_neon("Neon", CFG["neon"], 7.0)
m_oeil = F.mat_neon("Oeil", CFG["neon2"], 12.0)

parts, neons = [], []

def add(obj, tag, faces=None, jitter=0.0, remesh=None):
    if faces:
        F.facette(obj, faces, jitter, seed=rnd.randint(0, 9999), remesh=remesh)
    else:
        for p in obj.data.polygons:
            p.use_smooth = False
    L.tag_part(obj, tag)
    parts.append(obj)
    return obj

def neon(obj, tag):
    L.tag_part(obj, tag)
    neons.append(obj)
    return obj

def veins_on(obj, tag, n, steps=8, filtre=None, radius=0.04):
    if n <= 0:
        return
    v = F.veines(obj, m_neon, n=n, steps=steps, radius=radius, offset=0.03, seed=rnd.randint(0, 9999), filtre=filtre)
    neon(v, tag)

W = CFG["wyvern"]
# ---------------- corps : queue → museau (repris de Brindeflamme v1, plus massif au poitrail) ----------------
spine = [
    (V((0, 9.4, 2.3)), 0.08), (V((0, 8.1, 2.05)), 0.24), (V((0, 6.6, 2.0)), 0.38), (V((0, 5.0, 2.2)), 0.55),
    (V((0, 3.5, 2.5)), 0.78), (V((0, 2.1, 2.75)), 1.05), (V((0, 0.6, 2.95)), 1.2), (V((0, -0.9, 3.15)), 1.25),
    (V((0, -1.9, 3.65)), 1.05), (V((0, -2.6, 4.45)), 0.8), (V((0, -3.05, 5.3)), 0.68), (V((0, -3.45, 5.95)), 0.66),
    (V((0, -4.05, 6.15)), 0.6), (V((0, -4.65, 6.05)), 0.48), (V((0, -5.15, 5.92)), 0.36),
]
if W:  # wyverne : pas de pattes avant, poitrail haut, posture redressée
    spine = [(p + V((0, 0, 0.9 * max(0.0, min(1.0, (1.5 - p.y) / 4.0)))), r) for p, r in spine]
pts = [p for p, _ in spine]
body = L.skin_mesh("Corps", pts, [(i, i + 1) for i in range(len(pts) - 1)],
                   [(r * 1.08, r * 0.95) for _, r in spine], subdiv=1, root=6, mat=m_corps)
L.apply_all(body)
add(body, 0, faces=700, jitter=0.05, remesh=0.09)
veins_on(body, 0, CFG["veines"], steps=7, radius=0.028, filtre=lambda c: c.z > 1.8 and c.y > -3.6)
HEAD = spine[11][0]  # repère de la tête
dz = HEAD.z - 5.95

# museau carré + mâchoire inférieure (os Machoire)
add(L.chain([V((0, -3.6, 6.05 + dz)), V((0, -4.6, 5.95 + dz)), V((0, -5.45, 5.85 + dz))], [0.5, 0.44, 0.34],
            "Museau", m_corps, 1), 7, faces=90, jitter=0.02)
veins_on(parts[-1], 7, 5, steps=5, radius=0.022)
jaw = L.chain([V((0, -3.65, 5.65 + dz)), V((0, -4.4, 5.5 + dz)), V((0, -5.2, 5.48 + dz))], [0.38, 0.3, 0.2],
              "Machoire", m_corps, 1)
add(jaw, 8, faces=60, jitter=0.02)
add(L.uv_sphere("Gueule", (0, -4.45, 5.72 + dz), (0.3, 0.6, 0.12), m_gueule, 8, 4), 8)
for side in (-1, 1):
    s = side
    # crocs blancs bien visibles (débordent de la mâchoire)
    add(F.eclat("Croc", (s * 0.3, -5.0, 5.85 + dz), (s * 0.32, -5.05, 5.35 + dz), 0.08, m_dent, 4), 7)
    add(F.eclat("Croc", (s * 0.34, -4.55, 5.85 + dz), (s * 0.35, -4.6, 5.55 + dz), 0.06, m_dent, 4), 7)
    add(F.eclat("CrocBas", (s * 0.22, -5.15, 5.5 + dz), (s * 0.24, -5.2, 5.85 + dz), 0.05, m_dent, 4), 8)
    # yeux : losanges lumineux en amande, inclinés (regard déterminé)
    e = V((s * 0.47, -4.12, 6.38 + dz))
    eye = F.eclat("Oeil", e + V((s * 0.02, 0.22, 0.08)), e + V((s * 0.04, -0.3, -0.05)), 0.11, m_oeil, 4, flat=0.45)
    neon(eye, 7)
    # arcade sourcilière en plaque saillante
    add(F.plaque("Arcade", (s * 0.42, -4.0, 6.58 + dz), (s * 0.5, -0.2, 1.0), (0.42, 0.22), m_plaque,
                 along=(s * -0.2, -1, -0.25), thick=0.1, bevel=0.03), 7)
    # cornes : éclats longs rabattus vers l'arrière, en 2 segments
    if MODEL == "braisillon":
        a, b, c = V((s * 0.36, -3.75, 6.75 + dz)), V((s * 0.62, -3.0, 7.35 + dz)), V((s * 0.75, -2.05, 7.5 + dz))
        add(F.eclat("Corne", a, b, 0.18, m_corne, 5), 7)
        add(F.eclat("Corne", b - (b - a) * 0.15, c, 0.12, m_corne, 5), 7)
    else:  # orageante : couronne de 3 cornes blanches en éventail + cornes de joue
        for k, (dx, dy, dzz) in enumerate(((0.55, 1.6, 1.3), (0.95, 1.35, 0.75), (1.1, 0.9, 0.15))):
            base = V((s * 0.38, -3.7 - 0.05 * k, 6.7 + dz - 0.12 * k))
            add(F.eclat("Corne", base, base + V((s * dx, dy, dzz)), 0.15 - 0.03 * k, m_corne, 5), 7)
    add(F.eclat("CorneJoue", V((s * 0.45, -3.6, 6.0 + dz)), V((s * 1.05, -2.9, 6.15 + dz)), 0.1, m_corne, 4), 7)
    add(F.eclat("Narine", V((s * 0.16, -5.3, 6.2 + dz)), V((s * 0.2, -5.0, 6.48 + dz)), 0.07, m_corne, 4), 7)

# crinière d'éclats : couronne autour de la nuque et du cou, orientée vers l'arrière et vers l'extérieur
for i in range(CFG["criniere"]):
    t = i / max(1, CFG["criniere"] - 1)
    ang = math.radians(-110 + 220 * ((i * 0.618) % 1.0))  # autour du cou (0 = dessus)
    k = rnd.uniform(0.0, 1.0)
    c = spine[11][0].lerp(spine[9][0], k)  # nuque → bas du cou
    r = 0.55 + 0.25 * k
    out = V((math.sin(ang), 0.0, math.cos(ang)))
    base = c + out * r * 0.8
    length = rnd.uniform(1.2, 2.4) * (1.15 - 0.4 * abs(math.sin(ang))) * CFG["echelle"]
    d = (out * 0.75 + V((0, 0.85, 0.25))).normalized()
    mat = m_eclat if rnd.random() < 0.55 else m_eclat2
    add(F.eclat("Criniere", base, base + d * length, rnd.uniform(0.13, 0.22), mat, 4, flat=0.5), 7 if k < 0.35 else 0)

# crête dorsale d'éclats (cou → bout de queue), alternée gauche/droite pour un relief irrégulier
for i in range(1, 9):
    (p0, r0), (p1, r1) = spine[i], spine[i + 1]
    for t in (0.0, 0.5):
        p = p0.lerp(p1, t)
        r = r0 + (r1 - r0) * t
        h = (0.4 + r * 0.9) * CFG["echelle"]
        lat = 0.12 if (i * 2 + int(t * 2)) % 2 else -0.12
        base = p + V((lat * r, 0, r * 0.82))
        add(F.eclat("Crete", base, base + V((lat * 0.6, h * 0.65, h)), 0.14 + r * 0.14,
                    m_eclat if i % 2 else m_eclat2, 4, flat=0.4), 0)

# plaques d'armure : épaules, flancs, ventre segmenté
for i in range(3, 9):
    p, r = spine[i]
    add(F.plaque("Ventre", p + V((0, 0, -r * 0.88)), (0, 0, -1), (r * 1.1, 0.7), m_ventre, along=(1, 0, 0),
                 thick=0.14, bevel=0.04), 0)
for side in (-1, 1):
    for i, sc in ((6, 0.9), (7, 1.0), (5, 0.8)):
        p, r = spine[i]
        n = V((side * 0.9, 0, 0.55)).normalized()
        add(F.plaque("Flanc", p + n * r * 0.95, n, (0.95 * sc, 0.65 * sc), m_plaque, along=(0, 1, -0.1),
                     thick=0.12, bevel=0.05), 0)

# queue : pointe en fer de lance d'éclats + 2 ailerons
tail = spine[0][0]
add(F.eclat("PointeQueue", tail + V((0, -0.3, 0)), tail + V((0, 1.5, 0.2)), 0.5, m_eclat, 4, flat=0.35), 0)
for side in (-1, 1):
    add(F.eclat("AileronQueue", tail + V((0, -0.2, 0)), tail + V((side * 0.9, 0.6, 0.35)), 0.25, m_eclat2, 4, flat=0.4), 0)

# ---------------- pattes : avant (quadrupède seulement) et arrière, griffes claires ----------------
LEGS = {
    1: [V((0.82, -1.0, 2.6)), V((1.05, -0.8, 1.45)), V((0.95, -1.25, 0.5)), V((0.95, -1.7, 0.22))],
    3: [V((0.95, 2.0, 2.4)), V((1.2, 1.2, 1.45)), V((1.1, 2.0, 0.62)), V((1.1, 1.45, 0.22))],
}
LEG_R = {1: [0.62, 0.42, 0.3, 0.27], 3: [0.95, 0.58, 0.34, 0.3]}
if W:
    LEGS = {3: [V((1.05, 1.6, 2.5)), V((1.35, 0.5, 1.5)), V((1.2, 1.4, 0.62)), V((1.2, 0.8, 0.22))]}
    LEG_R = {3: [1.05, 0.62, 0.38, 0.33]}
for tag, ptsL in LEGS.items():
    for side, t in ((1, tag), (-1, tag + 1)):
        p = [V((v.x * side, v.y, v.z)) for v in ptsL]
        leg = L.chain(p, LEG_R[tag], "Patte", m_corps, 1)
        L.apply_all(leg)
        add(leg, t, faces=140, jitter=0.03, remesh=0.07)
        veins_on(leg, t, 4, steps=5, radius=0.025, filtre=lambda c: c.z > 0.6)
        r0 = LEG_R[tag][0]
        m = p[0].lerp(p[1], 0.3)
        mus = L.uv_sphere("Muscle", tuple(m + V((side * 0.05, 0, 0.05))), (r0 * 0.85, r0 * 1.0, r0 * 1.3), m_corps, 8, 5)
        add(mus, t, jitter=0.02)
        n = V((side, 0, 0.3)).normalized()
        add(F.plaque("Epaulette", m + n * r0 * 0.95 + V((0, 0, 0.2)), n, (r0 * 1.3, r0 * 1.1), m_plaque,
                     along=(0, 1, 0), thick=0.12, bevel=0.05), t)
        foot = p[-1]
        add(L.uv_sphere("Pied", tuple(foot + V((0, -0.15, -0.02))), (0.34, 0.42, 0.18), m_corps, 6, 4), t)
        for k in (-1, 0, 1):
            b = foot + V((k * 0.17, -0.45, 0.0))
            add(F.eclat("Griffe", b, b + V((k * 0.06, -0.38, -0.14)), 0.08, m_dent, 4), t)

# ---------------- ailes : bras-doigts en éclats, membrane facettée, nervures néon ----------------
S, E, Wr = V((0.55, -0.8, 3.95)), V((2.4, -0.2, 5.0)), V((3.9, -0.6, 5.8))
TIPS = [V((6.8, 0.05, 6.2)), V((6.5, 1.8, 5.0)), V((5.3, 3.0, 4.0)), V((3.7, 3.45, 3.4))]
BODY_ATTACH = V((0.65, 1.8, 3.25))
if W:  # wyverne : ailes plus grandes, attachées plus haut, la main porte une griffe (marche sur les ailes)
    sc = 1.3
    S = V((0.6, -1.3, 4.6))
    E, Wr = S + (E - V((0.55, -0.8, 3.95))) * sc, S + (Wr - V((0.55, -0.8, 3.95))) * sc
    TIPS = [S + (t - V((0.55, -0.8, 3.95))) * sc for t in TIPS]
    BODY_ATTACH = V((0.75, 2.2, 3.0))

def wing(side):
    sx = lambda v: V((v.x * side, v.y, v.z))
    tag = 5 if side > 0 else 6
    s, e, w = sx(S), sx(E), sx(Wr)
    tips = [sx(t) for t in TIPS]
    arm_ = L.chain([s, e, w], [0.26, 0.2, 0.15], "AileBras", m_corps, 1)
    L.apply_all(arm_)
    add(arm_, tag, faces=120, jitter=0.02)
    add(F.plaque("AilePlaque", s.lerp(e, 0.5) + V((0, 0, 0.18)), V((0, 0.1, 1)), (0.9, 0.35), m_plaque,
                 along=(e - s), thick=0.1, bevel=0.04), tag)
    for t in tips:
        add(F.eclat("Doigt", w, t, 0.12, m_corne if W else m_corps, 4), tag)
        # nervure lumineuse le long du doigt (dessus de la membrane)
        neon(F.eclat("Nervure", w.lerp(t, 0.06) + V((0, 0, 0.06)), w.lerp(t, 0.97) + V((0, 0, 0.04)), 0.045, m_neon, 4),
             tag)
    add(F.eclat("Pouce", w, w + V((side * 0.15, -0.65, 0.5)), 0.12, m_dent if W else m_corne, 4), tag)
    # membrane : secteurs entre doigts, bord festonné, 2 anneaux seulement (grandes facettes)
    bm = bmesh.new()
    def sector(apex, edge_pts, rings=2):
        grid = [[bm.verts.new(apex.lerp(p, (r + 1) / rings)) for p in edge_pts] for r in range(rings)]
        a = bm.verts.new(apex)
        for j in range(len(edge_pts) - 1):
            bm.faces.new((a, grid[0][j], grid[0][j + 1]))
            for r in range(rings - 1):
                bm.faces.new((grid[r][j], grid[r + 1][j], grid[r + 1][j + 1], grid[r][j + 1]))
    def arc(a, b, n=4, bow=0.22):
        mid = (a + b) / 2
        inward = (w - mid).normalized()
        return [a.lerp(b, k / n) + inward * (a - b).length * bow * 4 * (k / n) * (1 - k / n) for k in range(n + 1)]
    for i in range(3):
        sector(w, arc(tips[i], tips[i + 1]))
    ba = sx(BODY_ATTACH)
    sector(w, arc(tips[3], ba, 5, 0.16) + [ba.lerp(s, k / 3) for k in range(1, 4)])
    sector(e, [s, w], 1)
    me = bpy.data.meshes.new("Membrane")
    bm.normal_update()
    bm.to_mesh(me)
    bm.free()
    o = L.link(bpy.data.objects.new("Membrane", me))
    o.data.materials.append(m_membrane)
    sol = o.modifiers.new("Epaisseur", "SOLIDIFY")
    sol.thickness = 0.05
    sol.offset = 0
    L.apply_all(o)
    add(o, tag, jitter=0.0)
    # griffes du bord d'attaque (pointes au poignet)
    for k in range(2):
        b = w + V((side * 0.05 * k, 0.1 * k, 0.1))
        add(F.eclat("PicPoignet", b, b + V((side * 0.25, -0.2 + 0.3 * k, 0.55 - 0.15 * k)), 0.08, m_eclat, 4), tag)

wing(1)
wing(-1)

dragon = L.join(parts, NOM)
tris = L.tri_count(dragon)
neon_obj = L.join(neons, NOM + "_Neon")
print(f"[{NOM}] triangles corps : {tris} · néons : {L.tri_count(neon_obj)} (limite Roblox 20 000 par MeshPart)")
assert tris < 20000 and L.tri_count(neon_obj) < 20000

# ---------------- squelette (même nomenclature que Brindeflamme v1 : animations et code Roblox réutilisables) ----------------
CENTER = {"Racine", "Bassin", "Ventre", "Torse", "Cou1", "Cou2", "Tete"}
def mirror(bones):
    out = []
    for n, h, t, p, c in bones:
        out.append((n + ".L", h, t, (p + ".L") if p and p not in CENTER else p, c))
        out.append((n + ".R", (-h[0], h[1], h[2]), (-t[0], t[1], t[2]), (p + ".R") if p and p not in CENTER else p, c))
    return out

sp = [p for p, _ in spine]
bones = [
    ("Racine", (0, 0.6, 0), (0, 0.6, 1.0), None, False),
    ("Bassin", tuple(sp[5]), tuple(sp[6]), "Racine", False),
    ("Ventre", tuple(sp[6]), tuple(sp[7]), "Bassin", True),
    ("Torse", tuple(sp[7]), tuple(sp[8]), "Ventre", True),
    ("Cou1", tuple(sp[8]), tuple(sp[9]), "Torse", True),
    ("Cou2", tuple(sp[9]), tuple(sp[10] + V((0, -0.2, 0.3))), "Cou1", True),
    ("Tete", tuple(sp[10] + V((0, -0.2, 0.3))), tuple(sp[14]), "Cou2", True),
    ("Machoire", (0, -3.65, 5.65 + dz), (0, -5.2, 5.48 + dz), "Tete", False),
    ("Queue1", tuple(sp[5]), tuple(sp[4]), "Bassin", False),
    ("Queue2", tuple(sp[4]), tuple(sp[3]), "Queue1", True),
    ("Queue3", tuple(sp[3]), tuple(sp[2]), "Queue2", True),
    ("Queue4", tuple(sp[2]), tuple(sp[1]), "Queue3", True),
    ("Queue5", tuple(sp[1]), tuple(sp[0] + V((0, 1.5, 0.2))), "Queue4", True),
]
limbs = [
    ("AileBras", tuple(S), tuple(E), "Torse", False),
    ("AileAvantBras", tuple(E), tuple(Wr), "AileBras", True),
] + [(f"Doigt{i + 1}", tuple(Wr), tuple(t), "AileAvantBras", False) for i, t in enumerate(TIPS)]
if 1 in LEGS:
    limbs += [
        ("Epaule", tuple(LEGS[1][0]), tuple(LEGS[1][1]), "Torse", False),
        ("AvantBras", tuple(LEGS[1][1]), tuple(LEGS[1][2]), "Epaule", True),
        ("Main", tuple(LEGS[1][2]), tuple(LEGS[1][3]), "AvantBras", True),
    ]
limbs += [
    ("Cuisse", tuple(LEGS[3][0]), tuple(LEGS[3][1]), "Bassin", False),
    ("Tibia", tuple(LEGS[3][1]), tuple(LEGS[3][2]), "Cuisse", True),
    ("Pied", tuple(LEGS[3][2]), tuple(LEGS[3][3]), "Tibia", True),
]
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

# couleurs des facettes cuites (Roblox : une MeshPart = un matériau → SurfaceAppearance.ColorMap)
if os.environ.get("SANS_CUISSON") != "1":
    print(f"[{NOM}] textures :", L.bake_textures(dragon, OUT, NOM, size=512 if FAST else 1024))
L.weight_by_segments(dragon, arm, allowed)
L.weight_by_segments(neon_obj, arm, allowed)

# ---------------- animations ----------------
P = L.Poser(arm)
X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)

def wings(up, sweep=0.0, fore=0.0, fingers=0.0, spread=0.0, fold=0.0):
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
        if 1 in LEGS:
            d["Epaule" + s] = [(X, 45)]
            d["AvantBras" + s] = [(X, -75)]
            d["Main" + s] = [(X, 40)]
    return d

# wyverne au repos : ailes à demi repliées servant d'appui avant
REST_W = dict(up=-8, sweep=55, fold=120, fingers=-10, spread=-1) if W else dict(up=28, sweep=78, fold=150, fingers=-8, spread=-1)
ACTIONS = {}

act = L.new_action(arm, "Repos")
for f in range(0, 49, 4):
    ph = f / 48 * 2 * math.pi
    P.key(f, merge(
        wings(**REST_W), tail_wave(ph, 7, 4),
        {"Cou1": [(X, 3 * math.sin(ph))], "Tete": [(X, -2 * math.sin(ph)), (Z, 6 * math.sin(ph * 0.5))],
         "Ventre": [(X, 1.5 * math.sin(ph))], "Machoire": [(X, -4 * max(0, math.sin(ph * 2)) ** 4)]},
    ))
ACTIONS["Repos"] = (act, 0, 48)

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

act = L.new_action(arm, "Plane")
for f in range(0, 49, 6):
    ph = f / 48 * 2 * math.pi
    P.key(f, merge(
        wings(up=10 + 4 * math.sin(ph), fore=-4, fingers=6, spread=3),
        legs_tucked(), tail_wave(ph, 5, 3),
        {"Racine": [(Y, 9 * math.sin(ph))], "Cou1": [(X, 20)], "Tete": [(X, -20)]},
    ))
ACTIONS["Plane"] = (act, 0, 48)

act = L.new_action(arm, "Rugissement")
for f, jaw_a, head, wup in ((0, 0, 0, 38), (10, 8, -18, 50), (16, 32, 12, 64), (30, 32, 14, 60), (40, 0, 0, 38)):
    P.key(f, merge(wings(up=wup if not W else wup - 20, sweep=40, fold=60, fingers=-6, spread=2), tail_wave(f / 5, 10, -4),
                   {"Cou1": [(X, head * 0.6)], "Cou2": [(X, head * 0.4)], "Machoire": [(X, -jaw_a)]}))
ACTIONS["Rugissement"] = (act, 0, 40)

# Presentation (72 images) : sert à la révélation d'éclosion — se redresse, déploie les ailes, regarde la caméra,
# rugit, puis pose fière ailes ouvertes.
act = L.new_action(arm, "Presentation")
seq = [
    (0, dict(**REST_W), 0, 0, 0, 0.0),
    (14, dict(up=20, sweep=50, fold=90, fingers=-4), -10, 0, 0, -0.15),
    (26, dict(up=38, sweep=-8, fore=16, fingers=14, spread=4), 12, 8, 0, 0.1),
    (38, dict(up=32, sweep=-10, fore=8, fingers=8, spread=5), 18, 34, 15, 0.1),
    (52, dict(up=30, sweep=-10, fore=6, fingers=6, spread=5), 16, 30, -12, 0.1),
    (72, dict(up=36, sweep=8, fore=6, fingers=4, spread=4), 6, 0, 0, 0.05),
]
for f, w, neck, jaw_a, turn, z in seq:
    P.key(f, merge(wings(**w), tail_wave(f / 6, 9, -2),
                   {"Cou1": [(X, -neck * 0.5)], "Cou2": [(X, -neck * 0.3)], "Tete": [(Z, turn), (X, neck * 0.3)],
                    "Machoire": [(X, -jaw_a)], "__root_loc": (0, 0, z)}))
ACTIONS["Presentation"] = (act, 0, 72)

for a, _, _ in ACTIONS.values():
    L.cyclic_ease(a)

# ---------------- export ----------------
arm.animation_data.action = ACTIONS["Repos"][0]
L.export_fbx(os.path.join(OUT, f"{NOM}.fbx"), [arm, dragon], actions=True)
L.export_fbx(os.path.join(OUT, f"{NOM}_Neon.fbx"), [arm, neon_obj], actions=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, f"{NOM}.blend"))
if os.environ.get("SANS_RENDU") == "1":
    sys.exit(0)

# ---------------- rendus en vitrine ----------------
F.vitrine(scene, glow=CFG["glow"], rim2=CFG["rim2"], radius=7.5)
scene.cycles.samples = 16 if FAST else 64
RES = (560, 560) if FAST else (1000, 1000)

def pose(action, frame):
    arm.animation_data.action = ACTIONS[action][0]
    scene.frame_set(frame)

views = {
    "face_34": ((-11.5, -15.5, 8.5), (0, -0.5, 4.0)),
    "profil": ((-20.0, 0.2, 5.0), (0, 0.6, 4.0)),
    "dos_34": ((12.0, 14.5, 10.0), (0, 0.5, 4.0)),
}
pose("Repos", 0)
for name, (loc, tgt) in views.items():
    L.camera(scene, loc, tgt, 40)
    L.render(scene, os.path.join(OUT, f"{NOM}_{name}.png"), RES)
L.camera(scene, (-4.0, -10.5, 7.8 + dz), (0, -4.2, 6.2 + dz), 50)
L.render(scene, os.path.join(OUT, f"{NOM}_tete.png"), RES)
pose("Presentation", 44)
L.camera(scene, (-5.0, -20.0, 8.0), (0, -0.5, 5.0), 34)
L.render(scene, os.path.join(OUT, f"{NOM}_presentation.png"), RES)
