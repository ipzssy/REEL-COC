# Chantier 3 « Premier dragon » : concepts du dragon de départ (Brindeflamme, Draconet de feu, Commun).
# Concept seulement : aucun fichier du jeu n'est modifié, rien n'est exporté vers Roblox.
# Réutilise blender/scripts/lib_creature.py (lecture seule) : maillage par modificateur Skin, squelette, pondération,
# Poser (rotations en axes du personnage : X droite, Y arrière, Z haut ; la tête regarde vers -Y).
#
# Usage (sans fenêtre, un seul Blender à la fois) :
#   blender -b -P dragon_depart.py -- <mode> <variante> <dossier_sortie>
#   mode     : planche | expressions | anim | test
#   variante : braise | protecteur | eclaireur
#   anim     : variable d'environnement ANIMS="repos,battement,decollage,plane,atterrissage" (toutes par défaut)
import sys, os, math, random
HERE = os.path.dirname(os.path.abspath(__file__))
PROJET = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, os.path.join(PROJET, "blender", "scripts"))
sys.dont_write_bytecode = True
import bpy, bmesh
from mathutils import Vector, Matrix, Quaternion
import lib_creature as L

V = Vector
argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
MODE = argv[0] if len(argv) > 0 else "test"
VAR = argv[1] if len(argv) > 1 else "braise"
OUT = argv[2] if len(argv) > 2 else os.path.join(HERE, "..", "rendus_test")
os.makedirs(OUT, exist_ok=True)

# ------------------------------------------------------------------ variantes (même espèce, partis pris différents)
VARIANTES = {
    "braise": dict(
        nom="Braise malicieuse",
        dos=(0.86, 0.16, 0.035), ventre=(1.0, 0.74, 0.24), ecaille_var=0.10,
        memb=(1.0, 0.42, 0.06), memb_bord=(0.55, 0.08, 0.02), corne=(1.0, 0.88, 0.62), corne_bout=(0.55, 0.22, 0.08),
        iris=(0.25, 0.95, 0.35), iris_bord=(0.02, 0.35, 0.1), accent=(1.0, 0.8, 0.12),
        tete=1.12, corps=1.0, ailes=0.92, oeil=1.12,
        cornes="courbe", crete="flammes", queue="flamme", toupet=True, plastron=False),
    "protecteur": dict(
        nom="Petit protecteur",
        dos=(0.62, 0.07, 0.03), ventre=(1.0, 0.66, 0.2), ecaille_var=0.08,
        memb=(0.92, 0.3, 0.05), memb_bord=(0.4, 0.05, 0.02), corne=(0.95, 0.8, 0.5), corne_bout=(0.45, 0.25, 0.1),
        iris=(1.0, 0.72, 0.08), iris_bord=(0.5, 0.18, 0.0), accent=(1.0, 0.75, 0.2),
        tete=1.05, corps=1.12, ailes=0.82, oeil=1.0,
        cornes="belier", crete="plaques", queue="masse", toupet=False, plastron=True),
    "eclaireur": dict(
        nom="Éclaireur des vents",
        dos=(0.95, 0.3, 0.08), ventre=(1.0, 0.86, 0.45), ecaille_var=0.10,
        memb=(1.0, 0.5, 0.1), memb_bord=(0.7, 0.14, 0.04), corne=(1.0, 0.95, 0.82), corne_bout=(0.6, 0.35, 0.15),
        iris=(0.2, 0.75, 1.0), iris_bord=(0.02, 0.2, 0.5), accent=(1.0, 0.92, 0.5),
        tete=1.0, corps=0.9, ailes=1.18, oeil=1.05,
        cornes="balayee", crete="aileron", queue="plume", toupet=False, plastron=False),
}
CFG = VARIANTES[VAR]

# ------------------------------------------------------------------ expressions (paramètres de géométrie du visage)
# c : fermeture paupière haute (0 ouvert, 1 fermé, <0 écarquillé) ; bas : remontée paupière basse (sourire des yeux)
# incl : inclinaison paupière (+ coin intérieur bas = colère/détermination, − = tristesse/fatigue)
# sourcil : (angle, hauteur) ; pupille : échelle ; gueule : ouverture (°) ; tete : (tangage, roulis, lacet) en degrés
EXPRESSIONS = {
    "neutre":    dict(c=0.12, bas=0.0, incl=0, sourcil=(0, 0.0), pupille=1.0, gueule=4, tete=(0, 0, 0)),
    "content":   dict(c=0.34, bas=0.55, incl=-8, sourcil=(-10, 0.08), pupille=1.05, gueule=14, tete=(-4, 8, 6)),
    "curieux":   dict(c=-0.05, bas=0.0, incl=0, sourcil=(-16, 0.16), pupille=1.35, gueule=5, tete=(-4, 18, 10)),
    "determine": dict(c=0.45, bas=0.15, incl=24, sourcil=(32, -0.06), pupille=0.8, gueule=8, tete=(5, 0, 4)),
    "fatigue":   dict(c=0.48, bas=0.12, incl=-18, sourcil=(-22, -0.02), pupille=1.0, gueule=3, tete=(9, -8, 0)),
    "endormi":   dict(c=1.0, bas=0.3, incl=-8, sourcil=(-12, -0.03), pupille=1.0, gueule=0, tete=(12, -12, -4)),
    "effraye":   dict(c=-0.22, bas=0.0, incl=-16, sourcil=(-26, 0.2), pupille=0.5, gueule=15, tete=(-6, -4, -10)),
}

# ------------------------------------------------------------------ matériaux
def bsdf_of(m):
    return next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")

def mat_simple(name, color, rough=0.5, metal=0.0, emit=None, es=0.0, spec=0.5):
    m = L.principled(name, color, rough, metal, emit, es)
    try:
        bsdf_of(m).inputs["Specular IOR Level"].default_value = spec
    except KeyError:
        pass
    return m

def mat_peau(name, dos, ventre, cell_scale=7.0, var=0.1, bump=0.55):
    """Peau à écailles lisibles : cellules de Voronoï en relief, joints sombres, teinte variant par écaille,
    dos plus soutenu, ventre clair à plaques (bandes)."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    n, l = nt.nodes, nt.links
    b = bsdf_of(m)
    b.inputs["Roughness"].default_value = 0.42
    tc = n.new("ShaderNodeTexCoord")
    vor = n.new("ShaderNodeTexVoronoi"); vor.feature = "DISTANCE_TO_EDGE"
    vor.inputs["Scale"].default_value = cell_scale
    l.new(tc.outputs["Object"], vor.inputs["Vector"])
    vorc = n.new("ShaderNodeTexVoronoi")  # couleur aléatoire par cellule (F1)
    vorc.inputs["Scale"].default_value = cell_scale
    l.new(tc.outputs["Object"], vorc.inputs["Vector"])
    edge = n.new("ShaderNodeMapRange")
    edge.inputs["From Min"].default_value = 0.0; edge.inputs["From Max"].default_value = 0.07
    l.new(vor.outputs["Distance"], edge.inputs["Value"])
    geo = n.new("ShaderNodeNewGeometry")
    sep = n.new("ShaderNodeSeparateXYZ")
    l.new(geo.outputs["Normal"], sep.inputs["Vector"])
    mr = n.new("ShaderNodeMapRange")
    mr.inputs["From Min"].default_value = -0.05; mr.inputs["From Max"].default_value = -0.5
    l.new(sep.outputs["Z"], mr.inputs["Value"])
    mix = n.new("ShaderNodeMix"); mix.data_type = "RGBA"
    mix.inputs[6].default_value = (*dos, 1); mix.inputs[7].default_value = (*ventre, 1)
    l.new(mr.outputs["Result"], mix.inputs["Factor"])
    # variation par écaille : éclaircit/assombrit légèrement
    sepc = n.new("ShaderNodeSeparateColor")
    l.new(vorc.outputs["Color"], sepc.inputs["Color"])
    vr = n.new("ShaderNodeMapRange")
    vr.inputs["To Min"].default_value = 1 - var; vr.inputs["To Max"].default_value = 1 + var
    l.new(sepc.outputs[0], vr.inputs["Value"])
    mulv = n.new("ShaderNodeMix"); mulv.data_type = "RGBA"; mulv.blend_type = "MULTIPLY"
    mulv.inputs["Factor"].default_value = 1.0
    l.new(mix.outputs[2], mulv.inputs[6])
    cv = n.new("ShaderNodeCombineColor")
    for k in range(3):
        l.new(vr.outputs["Result"], cv.inputs[k])
    l.new(cv.outputs["Color"], mulv.inputs[7])
    # joints sombres
    dark = n.new("ShaderNodeMix"); dark.data_type = "RGBA"; dark.blend_type = "MULTIPLY"
    l.new(mulv.outputs[2], dark.inputs[6])
    dark.inputs[7].default_value = (0.62, 0.45, 0.4, 1)
    inv = n.new("ShaderNodeMath"); inv.operation = "SUBTRACT"; inv.inputs[0].default_value = 1.0
    l.new(edge.outputs["Result"], inv.inputs[1])
    l.new(inv.outputs[0], dark.inputs["Factor"])
    l.new(dark.outputs[2], b.inputs["Base Color"])
    # relief : écailles bombées sur le dos, bandes ventrales sous le ventre
    wave = n.new("ShaderNodeTexWave"); wave.wave_type = "BANDS"; wave.bands_direction = "Y"
    wave.inputs["Scale"].default_value = 1.6
    l.new(tc.outputs["Object"], wave.inputs["Vector"])
    hm = n.new("ShaderNodeMix"); hm.data_type = "FLOAT"
    l.new(mr.outputs["Result"], hm.inputs["Factor"])
    sq = n.new("ShaderNodeMath"); sq.operation = "SQRT"
    l.new(edge.outputs["Result"], sq.inputs[0])
    l.new(sq.outputs[0], hm.inputs[2]); l.new(wave.outputs["Fac"], hm.inputs[3])
    bp = n.new("ShaderNodeBump"); bp.inputs["Strength"].default_value = bump; bp.inputs["Distance"].default_value = 0.05
    l.new(hm.outputs[0], bp.inputs["Height"])
    l.new(bp.outputs["Normal"], b.inputs["Normal"])
    return m

def mat_membrane(name, col, bord):
    """Membrane translucide : nervures (cellules), bord plus sombre, lumière qui la traverse en contre-jour."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    n, l = nt.nodes, nt.links
    b = bsdf_of(m)
    out = next(x for x in n if x.type == "OUTPUT_MATERIAL")
    b.inputs["Roughness"].default_value = 0.5
    tc = n.new("ShaderNodeTexCoord")
    vor = n.new("ShaderNodeTexVoronoi"); vor.feature = "DISTANCE_TO_EDGE"
    vor.inputs["Scale"].default_value = 2.2
    l.new(tc.outputs["Object"], vor.inputs["Vector"])
    vr = n.new("ShaderNodeMapRange")
    vr.inputs["From Min"].default_value = 0.0; vr.inputs["From Max"].default_value = 0.05
    l.new(vor.outputs["Distance"], vr.inputs["Value"])
    mix = n.new("ShaderNodeMix"); mix.data_type = "RGBA"
    mix.inputs[6].default_value = (*bord, 1); mix.inputs[7].default_value = (*col, 1)
    l.new(vr.outputs["Result"], mix.inputs["Factor"])
    l.new(mix.outputs[2], b.inputs["Base Color"])
    tr = n.new("ShaderNodeBsdfTranslucent")
    l.new(mix.outputs[2], tr.inputs["Color"])
    ms = n.new("ShaderNodeMixShader")
    ms.inputs[0].default_value = 0.4
    l.new(b.outputs[0], ms.inputs[1]); l.new(tr.outputs[0], ms.inputs[2])
    l.new(ms.outputs[0], out.inputs["Surface"])
    return m

def mat_corne(name, base, bout):
    """Corne : dégradé de la base claire vers la pointe sombre (coordonnées Z objet de la pièce avant jonction :
    on utilise la couleur d'attribut « cornet » posée par sommet)."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    n, l = nt.nodes, nt.links
    b = bsdf_of(m)
    b.inputs["Roughness"].default_value = 0.32
    at = n.new("ShaderNodeAttribute"); at.attribute_name = "grad"; at.attribute_type = "GEOMETRY"
    mix = n.new("ShaderNodeMix"); mix.data_type = "RGBA"
    mix.inputs[6].default_value = (*base, 1); mix.inputs[7].default_value = (*bout, 1)
    l.new(at.outputs["Fac"], mix.inputs["Factor"])
    l.new(mix.outputs[2], b.inputs["Base Color"])
    return m

def mat_contour():
    m = bpy.data.materials.new("Contour")
    m.use_nodes = True
    nt = m.node_tree
    for x in list(nt.nodes):
        if x.type == "BSDF_PRINCIPLED":
            nt.nodes.remove(x)
    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs["Color"].default_value = (0.1, 0.035, 0.012, 1)  # #1a0b04 de la DA des icônes
    em.inputs["Strength"].default_value = 1.0
    out = next(x for x in nt.nodes if x.type == "OUTPUT_MATERIAL")
    nt.links.new(em.outputs[0], out.inputs["Surface"])
    m.use_backface_culling = True
    try:
        m.use_backface_culling_shadow = True
    except AttributeError:
        pass
    return m

def make_mats():
    global PEAU, PEAU_CLAIRE, MEMB, CORNE, GRIFFE, BLANC, IRIS, IRIS_BORD, PUPILLE, REFLET, GUEULE, LANGUE, DENT, FLAMME, FLAMME_COEUR, OR, ACCENT, CONTOUR, SOURCIL
    PEAU = mat_peau("Peau", CFG["dos"], CFG["ventre"], cell_scale=4.4, var=CFG["ecaille_var"])
    PEAU_CLAIRE = mat_peau("PeauClaire", CFG["ventre"], CFG["ventre"], cell_scale=6, var=0.05, bump=0.3)
    MEMB = mat_membrane("Membrane", CFG["memb"], CFG["memb_bord"])
    CORNE = mat_corne("Corne", CFG["corne"], CFG["corne_bout"])
    GRIFFE = mat_simple("Griffe", (0.98, 0.93, 0.8), 0.3)
    BLANC = mat_simple("OeilBlanc", (0.97, 0.96, 0.92), 0.12, spec=0.8)
    IRIS = mat_simple("Iris", CFG["iris"], 0.15, emit=CFG["iris"], es=0.35)
    IRIS_BORD = mat_simple("IrisBord", CFG["iris_bord"], 0.2)
    PUPILLE = mat_simple("Pupille", (0.01, 0.006, 0.01), 0.05)
    REFLET = mat_simple("Reflet", (1, 1, 1), 0.0, emit=(1, 1, 1), es=6.0)
    GUEULE = mat_simple("Gueule", (0.45, 0.04, 0.06), 0.55)
    LANGUE = mat_simple("Langue", (0.95, 0.35, 0.4), 0.45)
    DENT = mat_simple("Dent", (1.0, 0.98, 0.92), 0.25)
    FLAMME = mat_simple("Flamme", (1.0, 0.45, 0.05), 0.4, emit=(1.0, 0.38, 0.03), es=2.2)
    FLAMME_COEUR = mat_simple("FlammeCoeur", (1.0, 0.85, 0.3), 0.3, emit=(1.0, 0.8, 0.25), es=3.5)
    OR = mat_simple("Or", (1.0, 0.72, 0.22), 0.28, metal=0.85)
    ACCENT = mat_simple("Accent", CFG["accent"], 0.35, metal=0.1)
    CONTOUR = mat_contour()
    SOURCIL = mat_simple("Sourcil", tuple(c * 0.72 for c in CFG["dos"]), 0.4)

# ------------------------------------------------------------------ primitives orientées
def frame_from(n, up=V((0, 0, 1))):
    n = V(n).normalized()
    a = up.cross(n)
    if a.length < 1e-4:
        a = V((1, 0, 0))
    a.normalize()
    u = n.cross(a).normalized()
    return a, u, n

def ell(name, c, axes, radii, mat, seg=20, rings=12, keep=None, rot_local=None):
    """Ellipsoïde dans le repère (a, u, n) ; keep(x, y, z) filtre les sommets locaux (coquilles, paupières) ;
    rot_local : Matrix 3x3 appliquée en coordonnées locales avant la mise à l'échelle des rayons."""
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=rings, radius=1.0)
    if keep:
        bmesh.ops.delete(bm, geom=[v for v in bm.verts if not keep(*v.co)], context="VERTS")
    a, u, n = axes
    c = V(c)
    for v in bm.verts:
        p = v.co.copy()
        p = V((p.x * radii[0], p.y * radii[1], p.z * radii[2]))
        if rot_local is not None:
            p = rot_local @ p
        v.co = c + a * p.x + u * p.y + n * p.z
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = L.link(bpy.data.objects.new(name, me))
    for p in o.data.polygons:
        p.use_smooth = True
    o.data.materials.append(mat)
    return o

AXES0 = (V((1, 0, 0)), V((0, 1, 0)), V((0, 0, 1)))

def sphere(name, c, r, mat, seg=20, rings=12):
    r = r if isinstance(r, (tuple, list)) else (r, r, r)
    return ell(name, c, AXES0, r, mat, seg, rings)

def cone(name, base, tip, r, mat, seg=10, flat=1.0, side=None):
    """Cône ; flat < 1 aplatit le cône dans la direction « side » (lames, ailerons)."""
    o = L.cone(name, tuple(base), tuple(tip), r, mat, seg)
    if flat != 1.0:
        d = (V(tip) - V(base)).normalized()
        s = V(side) if side else V((1, 0, 0))
        s = (s - d * s.dot(d)).normalized()
        for v in o.data.vertices:
            rel = v.co - V(base)
            v.co = v.co - s * rel.dot(s) * (1 - flat)
    for p in o.data.polygons:
        p.use_smooth = seg > 6
    return o

def grad_attr(o, base, tip):
    """Attribut « grad » 0 (base) → 1 (pointe) pour le dégradé des cornes."""
    a = o.data.attributes.new("grad", "FLOAT", "POINT")
    d = V(tip) - V(base)
    ll = d.length_squared
    for i, v in enumerate(o.data.vertices):
        a.data[i].value = max(0.0, min(1.0, (v.co - V(base)).dot(d) / ll)) ** 1.4

parts = []
SKIP = [x for x in os.environ.get("SKIP", "").split(",") if x]
def add(o, tag):
    if any(o.name.startswith(k) for k in SKIP):
        bpy.data.objects.remove(o)
        return None
    L.tag_part(o, tag)
    # poids du contour : 0 pour l'intérieur de l'œil (sinon la coque dépasse des paupières fermées), réduit sur le blanc
    w = 0.0 if o.name.startswith(("Iris", "Pupille", "Reflet")) else (0.35 if o.name.startswith("Oeil") else 1.0)
    a = o.data.attributes.new("contour", "FLOAT", "POINT")
    for i in range(len(o.data.vertices)):
        a.data[i].value = w
    parts.append(o)
    return o

# ------------------------------------------------------------------ construction
def build(expr):
    make_mats()
    E = EXPRESSIONS[expr]
    hs, cs, ws = CFG["tete"], CFG["corps"], CFG["ailes"]
    parts.clear()

    # --- corps : queue → cou (bébé : torse rond, cou court, queue souple)
    SP = [(V((0, 6.25, 1.45)), 0.07), (V((0, 5.25, 1.35)), 0.17), (V((0, 4.25, 1.38)), 0.27),
          (V((0, 3.25, 1.55)), 0.39), (V((0, 2.2, 1.85)), 0.56), (V((0, 1.15, 2.08)), 0.8),
          (V((0, 0.1, 2.18)), 0.86), (V((0, -0.62, 2.48)), 0.62), (V((0, -0.98, 2.98)), 0.46),
          (V((0, -1.18, 3.42)), 0.42)]
    SP = [(V((p.x, p.y, p.z)), r * (cs if 3 <= i <= 8 else 1.0)) for i, (p, r) in enumerate(SP)]
    pts = [p for p, _ in SP]
    # le modificateur Skin fait des « boîtes » quand le rayon dépasse la longueur des segments : torse fin ici,
    # le volume du torse vient des ellipsoïdes (poitrail, ventre, hanches)
    rsk = [r * (0.55 if 4 <= i <= 7 else 1.0) for i, (_, r) in enumerate(SP)]
    body = L.skin_mesh("Corps", pts, [(i, i + 1) for i in range(len(pts) - 1)],
                       [(r, r) for r in rsk], subdiv=2, root=6, mat=PEAU)
    add(body, 0)
    # volumes arrondis (le modificateur Skin donne un torse anguleux) : poitrail, ventre, hanches
    add(ell("Poitrail", V((0, -0.3, 2.28)), AXES0, (0.74 * cs, 0.78, 0.8 * cs), PEAU), 0)
    add(ell("VentreRond", V((0, 0.75, 2.02)), AXES0, (0.92 * cs, 1.25, 0.86 * cs), PEAU), 0)
    add(ell("Hanches", V((0, 1.95, 1.88)), AXES0, (0.7 * cs, 0.85, 0.64 * cs), PEAU), 0)
    H0 = V((0, -1.22, 3.52))
    h = lambda x, y, z: H0 + V((x, y, z)) * hs

    # --- tête : crâne rond, museau court, joues
    add(ell("Crane", h(0, -0.38, 0.5), AXES0, (0.84 * hs, 0.82 * hs, 0.74 * hs), PEAU), 7)
    add(ell("Museau", h(0, -1.08, 0.3), AXES0, (0.52 * hs, 0.62 * hs, 0.4 * hs), PEAU), 7)
    add(ell("Nez", h(0, -1.55, 0.33), AXES0, (0.36 * hs, 0.28 * hs, 0.3 * hs), PEAU), 7)
    for s in (-1, 1):
        add(ell("Joue", h(s * 0.5, -0.62, 0.16), AXES0, (0.34 * hs, 0.38 * hs, 0.3 * hs), PEAU_CLAIRE), 7)
        add(sphere("Narine", h(s * 0.15, -1.78, 0.42), 0.055 * hs, PUPILLE, 10, 6), 7)
        # petites oreilles-collerettes (membrane)
        add(cone("Oreille", h(s * 0.66, 0.0, 0.62), h(s * 1.08, 0.42, 0.78), 0.2 * hs, MEMB, 8, flat=0.3,
                 side=(0, 0, 1)), 7)
    # gueule (ouverture selon l'expression, autour de la charnière)
    ja = math.radians(E["gueule"])
    piv = h(0, -0.35, 0.12)
    Rj = Matrix.Rotation(ja, 3, "X")  # rotation +X : l'avant de la mâchoire descend (tête vers -Y)
    def jaw_pt(p):
        return piv + Rj @ (V(p) - piv)
    jaw_axes = tuple(Rj @ x for x in AXES0)
    add(ell("Machoire", jaw_pt(h(0, -0.95, -0.02)), jaw_axes, (0.44 * hs, 0.6 * hs, 0.17 * hs), PEAU_CLAIRE), 8)
    add(ell("Gueule", h(0, -0.92, 0.1), AXES0, (0.38 * hs, 0.55 * hs, 0.12 * hs), GUEULE), 7)
    if E["gueule"] > 8:
        add(ell("Langue", jaw_pt(h(0, -0.9, 0.08)), jaw_axes, (0.24 * hs, 0.38 * hs, 0.07 * hs), LANGUE), 8)
    for s in (-1, 1):
        add(cone("Croc", h(s * 0.27, -1.36, 0.16), h(s * 0.26, -1.4, -0.06), 0.06 * hs, DENT, 8), 7)
        b = jaw_pt(h(s * 0.24, -1.2, 0.05))
        add(cone("CrocBas", b, b + (Rj @ V((0, 0, 0.14))) * hs, 0.05 * hs, DENT, 8), 8)

    # --- yeux : blanc, iris bombé à liseré, pupille fendue, 2 reflets, paupières (os), sourcils
    re = 0.3 * hs * CFG["oeil"]
    eyes = {}
    for s in (-1, 1):
        Ec = h(s * 0.43, -0.8, 0.62)
        n = V((s * 0.62, -0.74, 0.1)).normalized()
        a, u, n = frame_from(n)
        eyes[s] = (Ec, a, u, n)
        add(ell("Oeil", Ec, (a, u, n), (re, re * 1.05, re), BLANC, 24, 16), 7)
        ferme = E["c"] >= 0.95  # œil fermé : rien de l'intérieur ne doit traverser la paupière
        if not ferme:
            add(ell("IrisBord", Ec + n * re * 0.86, (a, u, n), (re * 0.6, re * 0.64, re * 0.15), IRIS_BORD, 24, 10), 7)
            add(ell("Iris", Ec + n * re * 0.89, (a, u, n), (re * 0.53, re * 0.57, re * 0.15), IRIS, 24, 10), 7)
        pk = E["pupille"]
        # pupille fendue et reflets : un grand en haut, un petit en bas (même lumière pour les deux yeux)
        if not ferme:
            add(ell("Pupille", Ec + n * re * 0.97, (a, u, n), (re * 0.15 * pk, re * 0.44 * min(1.15, pk ** 0.5), re * 0.11),
                    PUPILLE, 16, 8), 7)
            add(sphere("Reflet", Ec + n * re * 0.97 + u * re * 0.28 + V((-0.1, 0, 0)) * re, re * 0.13, REFLET, 10, 6), 7)
            add(sphere("Reflet2", Ec + n * re * 0.99 - u * re * 0.26 + V((0.14, 0, 0)) * re, re * 0.06, REFLET, 8, 5), 7)
        # paupières : coquilles hémisphériques (haut : os Paupiere ; bas : tête)
        inner = -s
        k = 1 if a.x * inner > 0 else -1
        th = math.radians(-80 + E["c"] * 170)
        tilt = math.radians(-k * E["incl"])
        R = Matrix.Rotation(tilt, 3, "Z") @ Matrix.Rotation(th, 3, "X")
        lid = ell("Paupiere", Ec, (a, u, n), (1, 1, 1), PEAU, 24, 14, keep=lambda x, y, z: y >= -0.02,
                  rot_local=R @ Matrix.Diagonal((re * 1.17, re * 1.19, re * 1.17)))
        sol = lid.modifiers.new("Ep", "SOLIDIFY"); sol.thickness = 0.03 * hs; L.apply_all(lid)
        add(lid, 9 if s > 0 else 10)
        thb = math.radians(80 - E["bas"] * 95)
        Rb = Matrix.Rotation(-tilt * 0.4, 3, "Z") @ Matrix.Rotation(thb, 3, "X")
        low = ell("PaupiereBas", Ec, (a, u, n), (1, 1, 1), PEAU_CLAIRE, 24, 14, keep=lambda x, y, z: y <= 0.02,
                  rot_local=Rb @ Matrix.Diagonal((re * 1.08, re * 1.1, re * 1.08)))
        sol = low.modifiers.new("Ep", "SOLIDIFY"); sol.thickness = 0.03 * hs; L.apply_all(low)
        add(low, 7)
        # sourcil (arcade écailleuse)
        ang, hb = E["sourcil"]
        Rs = Matrix.Rotation(math.radians(-k * ang), 3, "Z")
        add(ell("Sourcil", Ec + u * re * (1.12 + hb * 2) + n * re * 0.3, (a, u, n),
                (1, 1, 1), SOURCIL, 16, 8, rot_local=Rs @ Matrix.Diagonal((re * 0.8, re * 0.19, re * 0.3))), 7)

    # --- cornes (dégradé, anneaux de croissance)
    def corne(pts_, radii):
        pts_ = [V(p) for p in pts_]
        o = L.chain(pts_, radii, "Corne", CORNE, 2)
        grad_attr(o, pts_[0], pts_[-1])
        add(o, 7)
        for t in (0.22, 0.42):
            i = min(len(pts_) - 2, int(t * (len(pts_) - 1)))
            q = t * (len(pts_) - 1) - i
            c = pts_[i].lerp(pts_[i + 1], q)
            d = (pts_[i + 1] - pts_[i]).normalized()
            r = radii[i] + (radii[i + 1] - radii[i]) * q
            ax = frame_from(d, V((0, 0, 1)) if abs(d.z) < 0.9 else V((0, 1, 0)))
            ring = ell("Anneau", c, ax, (r * 1.12, r * 1.12, r * 0.28), CORNE, 16, 6)
            a2 = ring.data.attributes.new("grad", "FLOAT", "POINT")
            for j in range(len(ring.data.vertices)):
                a2.data[j].value = 0.75
            add(ring, 7)
    for s in (-1, 1):
        if CFG["cornes"] == "courbe":
            corne([h(s * 0.36, -0.05, 1.0), h(s * 0.52, 0.32, 1.42), h(s * 0.6, 0.82, 1.62), h(s * 0.58, 1.22, 1.52)],
                  [0.17 * hs, 0.13 * hs, 0.08 * hs, 0.02 * hs])
            corne([h(s * 0.7, -0.2, 0.62), h(s * 0.95, 0.05, 0.75), h(s * 1.12, 0.28, 0.82)],
                  [0.08 * hs, 0.05 * hs, 0.015 * hs])
        elif CFG["cornes"] == "belier":
            corne([h(s * 0.42, -0.12, 0.98), h(s * 0.78, 0.18, 1.28), h(s * 1.05, 0.55, 1.1), h(s * 1.06, 0.62, 0.68),
                   h(s * 0.9, 0.3, 0.5)], [0.21 * hs, 0.18 * hs, 0.14 * hs, 0.1 * hs, 0.035 * hs])
        else:
            corne([h(s * 0.34, 0.0, 1.0), h(s * 0.5, 0.6, 1.36), h(s * 0.58, 1.38, 1.52), h(s * 0.6, 2.1, 1.48)],
                  [0.15 * hs, 0.11 * hs, 0.06 * hs, 0.015 * hs])
            corne([h(s * 0.66, 0.05, 0.7), h(s * 0.9, 0.62, 0.82), h(s * 0.98, 1.05, 0.8)],
                  [0.08 * hs, 0.05 * hs, 0.012 * hs])
    if CFG["toupet"]:  # toupet de flammes sur le crâne
        for dx, dy, hh, r in ((0, 0.05, 0.95, 0.2), (-0.2, 0.2, 0.7, 0.14), (0.2, 0.2, 0.7, 0.14)):
            b = h(dx, dy - 0.1, 1.05)
            add(cone("Toupet", b, b + V((dx * 0.6, 0.55, hh)) * hs, r * hs, FLAMME, 10), 7)
            add(cone("ToupetCoeur", b + V((0, -0.02, 0.05)), b + V((dx * 0.5, 0.4, hh * 0.62)) * hs, r * 0.55 * hs,
                     FLAMME_COEUR, 8), 7)

    # --- crête dorsale (cou → queue) + bout de queue
    crest = []
    for i in range(1, len(SP) - 1):
        (p0, r0), (p1, r1) = SP[i], SP[i + 1]
        for t in (0.0, 0.5):
            crest.append((p0.lerp(p1, t), r0 + (r1 - r0) * t))
    crest = [c for c in crest if c[0].y > -1.0]
    for p, r in crest:
        base = p + V((0, 0, r * 0.88))
        hh = 0.22 + r * 0.5
        if CFG["crete"] == "flammes":
            add(cone("Pic", base, base + V((0, hh * 0.8, hh)), 0.1 + r * 0.14, FLAMME, 8, flat=0.55), 0)
            add(cone("PicCoeur", base, base + V((0, hh * 0.5, hh * 0.62)), 0.05 + r * 0.08, FLAMME_COEUR, 6, flat=0.6), 0)
        elif CFG["crete"] == "plaques":
            # plaques en écu (cônes aplatis) d'or martelé
            add(cone("Plaque", base - V((0, 0.05, 0.05)), base + V((0, hh * 0.55, hh * 0.95)), 0.12 + r * 0.26, OR, 4,
                     flat=0.3), 0)
        else:
            add(cone("Aileron", base, base + V((0, hh * 1.0, hh * 1.25)), 0.16 + r * 0.22, MEMB, 10, flat=0.18), 0)
    tail = SP[0][0]
    if CFG["queue"] == "flamme":
        for dx, l_, r in ((0, 1.0, 0.32), (-0.25, 0.7, 0.2), (0.25, 0.7, 0.2)):
            add(cone("FlammeQueue", tail + V((0, -0.1, 0)), tail + V((dx, l_, 0.35 + abs(dx))), r, FLAMME, 10), 0)
        add(cone("FlammeQueueCoeur", tail, tail + V((0, 0.62, 0.25)), 0.18, FLAMME_COEUR, 8), 0)
    elif CFG["queue"] == "masse":
        add(ell("MasseQueue", tail + V((0, 0.25, 0.02)), AXES0, (0.22, 0.42, 0.3), OR, 16, 10), 0)
        for s in (-1, 1):
            add(cone("PicQueue", tail + V((s * 0.15, 0.3, 0.05)), tail + V((s * 0.5, 0.45, 0.12)), 0.09, CORNE, 6), 0)
    else:
        for dx, l_ in ((0, 1.1), (-0.32, 0.85), (0.32, 0.85)):
            add(cone("PlumeQueue", tail, tail + V((dx, l_, 0.1)), 0.24, MEMB, 10, flat=0.15, side=(0, 0, 1)), 0)

    # --- plastron (Petit protecteur) : plaques ventrales dorées et rivets
    if CFG["plastron"]:
        for (y, z, w, nrm) in ((-1.0, 1.95, 0.45, (0, -0.85, -0.5)), (-0.72, 1.52, 0.52, (0, -0.5, -0.86)),
                               (-0.2, 1.17, 0.56, (0, -0.15, -1.0)), (0.45, 1.05, 0.56, (0, 0.05, -1.0))):
            ax = frame_from(V(nrm), V((0, 0, 1)) if abs(nrm[2]) < 0.95 else V((0, 1, 0)))
            ax = (V((1, 0, 0)), ax[2].cross(V((1, 0, 0))).normalized(), ax[2])
            c = V((0, y, z))
            add(ell("Plastron", c, ax, (w * cs, 0.27, 0.09), OR, 18, 8), 0)
            for s in (-1, 1):
                add(sphere("Rivet", c + ax[0] * s * w * cs * 0.68 + ax[2] * 0.06, 0.055, ACCENT, 8, 5), 0)

    # --- écailles en relief : tuiles sur épaules et cuisses
    def tuiles(center, nrm, count, size, tag):
        a, u, nn = frame_from(nrm)
        for i in range(count):
            off = (i - (count - 1) / 2) * size * 1.25
            add(ell("Tuile", center + a * off + nn * 0.02, (a, u, nn), (size * 0.65, size * 0.55, size * 0.18),
                    PEAU, 10, 6), tag)

    # --- pattes potelées (3 doigts griffus)
    LEGS = {1: [V((0.55, -0.25, 2.0)), V((0.72, -0.18, 1.15)), V((0.7, -0.45, 0.36)), V((0.7, -0.68, 0.17))],
            3: [V((0.62, 1.95, 1.92)), V((0.88, 1.4, 1.12)), V((0.82, 2.08, 0.45)), V((0.82, 1.7, 0.17))]}
    LEG_R = {1: [0.4, 0.27, 0.2, 0.2], 3: [0.62, 0.4, 0.22, 0.22]}
    for tag, P_ in LEGS.items():
        for side, t in ((1, tag), (-1, tag + 1)):
            p = [V((v.x * side * cs, v.y, v.z)) for v in P_]
            add(L.chain(p, [r * cs for r in LEG_R[tag]], "Patte", PEAU, 2), t)
            m = p[0].lerp(p[1], 0.35)
            r0 = LEG_R[tag][0] * cs
            add(ell("Muscle", m + V((side * 0.05, 0, 0.05)), AXES0, (r0 * 0.85, r0 * 0.95, r0 * 1.2), PEAU), t)
            tuiles(m + V((side * r0 * 0.8, 0, r0 * 0.4)), V((side, 0, 0.5)), 3, 0.2, t)
            foot = p[-1]
            add(ell("Pied", foot + V((0, -0.1, -0.02)), AXES0, (0.27, 0.34, 0.15), PEAU), t)
            for k in (-1, 0, 1):
                bb = foot + V((k * 0.14, -0.36, -0.02))
                add(cone("Griffe", bb, bb + V((k * 0.04, -0.2, -0.08)), 0.06, GRIFFE, 8), t)

    # --- ailes : bras, 4 doigts, membrane festonnée (secteurs), pouce griffu
    S = V((0.42, -0.1, 2.78))
    REL = dict(E=V((1.25, 0.45, 0.85)), W=V((2.3, 0.25, 1.35)),
               T=[V((4.2, 0.7, 1.75)), V((4.0, 1.85, 0.95)), V((3.25, 2.65, 0.3)), V((2.15, 2.85, -0.12))])
    ATT = V((0.5, 1.75, 2.35))
    Ew, Ww = S + REL["E"] * ws, S + REL["W"] * ws
    TIPS = [S + t * ws for t in REL["T"]]
    def wing(side):
        sx = lambda v: V((v.x * side, v.y, v.z))
        tag = 5 if side > 0 else 6
        s, e, w = sx(S), sx(Ew), sx(Ww)
        tips = [sx(t) for t in TIPS]
        add(L.chain([s, e, w], [0.2, 0.15, 0.12], "AileBras", PEAU, 2), tag)
        for t in tips:
            add(L.chain([w, w.lerp(t, 0.5), t], [0.09, 0.06, 0.022], "Doigt", PEAU, 1), tag)
        add(cone("Pouce", w, w + V((side * 0.08, -0.4, 0.3)), 0.075, GRIFFE, 8), tag)
        bm = bmesh.new()
        def sector(apex, edge_pts, rings=5):
            grid = []
            for r in range(rings + 1):
                f = r / rings
                grid.append([bm.verts.new(apex.lerp(p, f)) if r else None for p in edge_pts])
            ap = bm.verts.new(apex)
            for j in range(len(edge_pts) - 1):
                bm.faces.new((ap, grid[1][j], grid[1][j + 1]))
                for r in range(1, rings):
                    bm.faces.new((grid[r][j], grid[r + 1][j], grid[r + 1][j + 1], grid[r][j + 1]))
        def arc(a_, b_, n_=7, bow=0.2):
            mid = (a_ + b_) / 2
            inward = (w - mid).normalized()
            return [a_.lerp(b_, k / n_) + inward * (a_ - b_).length * bow * 4 * (k / n_) * (1 - k / n_)
                    for k in range(n_ + 1)]
        for i in range(3):
            sector(w, arc(tips[i], tips[i + 1]))
        ba = sx(ATT)
        sector(w, arc(tips[3], ba, 8, 0.14) + [ba.lerp(s, k / 4) for k in range(1, 5)])
        sector(e, [s, w], 2)
        me = bpy.data.meshes.new("Membrane")
        bm.normal_update()
        bm.to_mesh(me)
        bm.free()
        o = L.link(bpy.data.objects.new("Membrane", me))
        o.data.materials.append(MEMB)
        sol = o.modifiers.new("Ep", "SOLIDIFY"); sol.thickness = 0.03; sol.offset = 0
        L.apply_all(o)
        for p in o.data.polygons:
            p.use_smooth = True
        add(o, tag)
    wing(1)
    wing(-1)

    # --- jonction, contour épais (coque inversée), squelette
    dragon = L.join(list(parts), "Brindeflamme_" + VAR)
    tris = L.tri_count(dragon)
    print(f"[concept] {VAR} / {expr} : {tris} triangles (avant optimisation)")
    dragon.data.materials.append(CONTOUR)

    CENTER = {"Racine", "Bassin", "Ventre", "Torse", "Cou1", "Cou2", "Tete"}
    def mirror(bones):
        out = []
        for nm, hd, tl, par, con in bones:
            out.append((nm + ".L", hd, tl, (par + ".L") if par and par not in CENTER else par, con))
            out.append((nm + ".R", (-hd[0], hd[1], hd[2]), (-tl[0], tl[1], tl[2]),
                        (par + ".R") if par and par not in CENTER else par, con))
        return out
    sp = [p for p, _ in SP]
    tip = sp[0] + V((0, 0.8, 0.15))
    bones = [
        ("Racine", (0, 0.8, 0), (0, 0.8, 1.0), None, False),
        ("Bassin", tuple(sp[4]), tuple(sp[5]), "Racine", False),
        ("Ventre", tuple(sp[5]), tuple(sp[6]), "Bassin", True),
        ("Torse", tuple(sp[6]), tuple(sp[7]), "Ventre", True),
        ("Cou1", tuple(sp[7]), tuple(sp[8]), "Torse", True),
        ("Cou2", tuple(sp[8]), tuple(H0), "Cou1", True),
        ("Tete", tuple(H0), tuple(h(0, -1.6, 0.3)), "Cou2", True),
        ("Machoire", tuple(piv), tuple(h(0, -1.5, -0.05)), "Tete", False),
        ("Queue1", tuple(sp[4]), tuple(sp[3]), "Bassin", False),
        ("Queue2", tuple(sp[3]), tuple(sp[2]), "Queue1", True),
        ("Queue3", tuple(sp[2]), tuple(sp[1]), "Queue2", True),
        ("Queue4", tuple(sp[1]), tuple(sp[0]), "Queue3", True),
        ("Queue5", tuple(sp[0]), tuple(tip), "Queue4", True),
    ]
    for s, sfx in ((1, ".L"), (-1, ".R")):
        Ec, a, u, n = eyes[s]
        bones.append(("Paupiere" + sfx, tuple(Ec), tuple(Ec + a * 0.3), "Tete", False))
    Lg = {k: [V((v.x * cs, v.y, v.z)) for v in P_] for k, P_ in LEGS.items()}
    limbs = [
        ("Epaule", tuple(Lg[1][0]), tuple(Lg[1][1]), "Torse", False),
        ("AvantBras", tuple(Lg[1][1]), tuple(Lg[1][2]), "Epaule", True),
        ("Main", tuple(Lg[1][2]), tuple(Lg[1][3]), "AvantBras", True),
        ("Cuisse", tuple(Lg[3][0]), tuple(Lg[3][1]), "Bassin", False),
        ("Tibia", tuple(Lg[3][1]), tuple(Lg[3][2]), "Cuisse", True),
        ("Pied", tuple(Lg[3][2]), tuple(Lg[3][3]), "Tibia", True),
        ("AileBras", tuple(S), tuple(Ew), "Torse", False),
        ("AileAvantBras", tuple(Ew), tuple(Ww), "AileBras", True),
    ] + [(f"Doigt{i + 1}", tuple(Ww), tuple(t), "AileAvantBras", False) for i, t in enumerate(TIPS)]
    arm = L.armature("Squelette", bones + mirror(limbs))
    SPINE = ["Bassin", "Ventre", "Torse", "Cou1", "Cou2", "Queue1", "Queue2", "Queue3", "Queue4", "Queue5"]
    def allowed(co, tag):
        if tag == 0:
            return SPINE
        if tag == 7:
            return ["Tete"]
        if tag == 8:
            return ["Machoire"]
        if tag == 9:
            return ["Paupiere.L"]
        if tag == 10:
            return ["Paupiere.R"]
        side = ".L" if tag in (1, 3, 5) else ".R"
        if tag in (1, 2):
            return ["Torse"] + [x + side for x in ("Epaule", "AvantBras", "Main")]
        if tag in (3, 4):
            return ["Bassin"] + [x + side for x in ("Cuisse", "Tibia", "Pied")]
        return ["Torse", "Ventre"] + [x + side for x in ("AileBras", "AileAvantBras", "Doigt1", "Doigt2", "Doigt3", "Doigt4")]
    L.weight_by_segments(dragon, arm, allowed)
    # le cou suit la tête doucement : la pondération du tronc (tag 0) inclut Cou1/Cou2 ; la tête (tag 7) est rigide
    vgc = dragon.vertex_groups.new(name="ContourPoids")
    ca = dragon.data.attributes.get("contour")
    for i, d in enumerate(ca.data):
        if d.value > 0:
            vgc.add([i], d.value, "REPLACE")
    sol = dragon.modifiers.new("Contour", "SOLIDIFY")
    sol.vertex_group = "ContourPoids"
    sol.thickness_vertex_group = 0.0
    sol.show_render = sol.show_viewport = os.environ.get("NOCONTOUR") != "1"
    sol.thickness = 0.065
    sol.offset = 1.0
    sol.use_flip_normals = True
    sol.use_rim = False
    sol.material_offset = 64
    # pivot de vol au centre du corps (roulis, montée) : parent de l'armature
    piv_o = L.link(bpy.data.objects.new("Pivot", None))
    piv_o.location = (0, 0.8, 2.1)
    arm.parent = piv_o
    arm.matrix_parent_inverse = Matrix.Translation(piv_o.location).inverted()
    return dict(dragon=dragon, arm=arm, pivot=piv_o, eyes=eyes, H0=H0, h=h, hs=hs, tris=tris)

# ------------------------------------------------------------------ poses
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
            out[k] = out.get(k, []) + v
    return out

def tail_wave(ph, amp=8.0, pitch=0.0):
    return {f"Queue{i + 1}": [(Z, amp * math.sin(ph - i * 0.7)), (X, pitch)] for i in range(5)}

def legs_tucked(k=1.0):
    """Vol : pattes arrière traînées vers l'arrière, pattes avant repliées sous le poitrail."""
    d = {}
    for s in (".L", ".R"):
        d["Cuisse" + s] = [(X, 45 * k)]
        d["Tibia" + s] = [(X, 35 * k)]
        d["Pied" + s] = [(X, 40 * k)]
        d["Epaule" + s] = [(X, 30 * k)]
        d["AvantBras" + s] = [(X, -80 * k)]
        d["Main" + s] = [(X, -30 * k)]
    return d

def legs_reach(k=1.0):
    """Atterrissage : pattes tendues vers l'avant et le bas."""
    d = {}
    for s in (".L", ".R"):
        d["Cuisse" + s] = [(X, -18 * k)]
        d["Tibia" + s] = [(X, 10 * k)]
        d["Epaule" + s] = [(X, -22 * k)]
        d["AvantBras" + s] = [(X, 8 * k)]
    return d

def crouch(k=1.0):
    d = {}
    for s in (".L", ".R"):
        d["Cuisse" + s] = [(X, -22 * k)]
        d["Tibia" + s] = [(X, 38 * k)]
        d["Pied" + s] = [(X, -16 * k)]
        d["Epaule" + s] = [(X, -18 * k)]
        d["AvantBras" + s] = [(X, 30 * k)]
        d["Main" + s] = [(X, -12 * k)]
    return d

FOLDED = dict(up=26, sweep=74, fold=150, fingers=-8, spread=-1)
HALF = dict(up=30, sweep=38, fold=70, fingers=-4, spread=0)

def lid_pose(G, deg):
    out = {}
    for s, sfx in ((1, ".L"), (-1, ".R")):
        Ec, a, u, n = G["eyes"][s]
        out["Paupiere" + sfx] = [(tuple(a), deg)]
    return out

def head_pose(pitch=0, roll=0, yaw=0):
    return {"Tete": [(X, pitch), (Y, roll), (Z, yaw)]}

# ------------------------------------------------------------------ scène
def engine_eevee(scene, samples=24):
    for e in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
        try:
            scene.render.engine = e
            break
        except TypeError:
            continue
    try:
        scene.eevee.taa_render_samples = samples
    except AttributeError:
        pass
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    scene.render.film_transparent = False
    scene.render.image_settings.file_format = "PNG"

def world_gradient(scene, top, horizon, bottom, strength=1.0):
    w = bpy.data.worlds.new("Ciel")
    scene.world = w
    w.use_nodes = True
    nt = w.node_tree
    n, l = nt.nodes, nt.links
    bg = n["Background"]
    tc = n.new("ShaderNodeTexCoord")
    sep = n.new("ShaderNodeSeparateXYZ")
    l.new(tc.outputs["Generated"], sep.inputs["Vector"])
    ramp = n.new("ShaderNodeValToRGB")
    mr = n.new("ShaderNodeMapRange")
    mr.inputs["From Min"].default_value = -1; mr.inputs["From Max"].default_value = 1
    l.new(sep.outputs["Z"], mr.inputs["Value"])
    l.new(mr.outputs["Result"], ramp.inputs["Fac"])
    e = ramp.color_ramp.elements
    e[0].position = 0.35; e[0].color = (*bottom, 1)
    e[1].position = 0.85; e[1].color = (*top, 1)
    mid = e.new(0.52); mid.color = (*horizon, 1)
    l.new(ramp.outputs["Color"], bg.inputs["Color"])
    bg.inputs["Strength"].default_value = strength

def lights(scene, key=3.6, rim=3.0):
    k = L.link(bpy.data.objects.new("Soleil", bpy.data.lights.new("Soleil", "SUN")))
    k.data.energy = key; k.data.color = (1.0, 0.93, 0.84); k.data.angle = math.radians(6)
    k.rotation_euler = (math.radians(50), math.radians(10), math.radians(-38))
    r = L.link(bpy.data.objects.new("Contre", bpy.data.lights.new("Contre", "SUN")))
    r.data.energy = rim; r.data.color = (0.75, 0.85, 1.0)
    r.rotation_euler = (math.radians(65), 0, math.radians(165))
    f = L.link(bpy.data.objects.new("Remplissage", bpy.data.lights.new("Remplissage", "SUN")))
    f.data.energy = 0.8; f.data.color = (1.0, 0.75, 0.6)
    f.rotation_euler = (math.radians(100), 0, math.radians(40))

def glare(scene):
    try:
        scene.use_nodes = True
        nt = scene.node_tree
        rl = next(x for x in nt.nodes if x.type == "R_LAYERS")
        comp = next(x for x in nt.nodes if x.type == "COMPOSITE")
        g = nt.nodes.new("CompositorNodeGlare")
        g.glare_type = "FOG_GLOW"
        try:
            g.threshold = 1.2; g.size = 7; g.mix = -0.6
        except AttributeError:
            pass
        nt.links.new(rl.outputs["Image"], g.inputs["Image"])
        nt.links.new(g.outputs["Image"], comp.inputs["Image"])
    except Exception as ex:  # le rendu reste valable sans halo
        print("[concept] halo indisponible :", ex)

def socle():
    """Socle octogonal de pierre à liseré doré (vitrine de la DA V2)."""
    bpy.ops.mesh.primitive_cylinder_add(vertices=8, radius=4.6, depth=0.5, location=(0, 1.6, -0.25))
    s = bpy.context.active_object
    s.data.materials.append(mat_simple("Pierre", (0.2, 0.18, 0.24), 0.85, spec=0.2))
    bpy.ops.mesh.primitive_cylinder_add(vertices=8, radius=4.72, depth=0.1, location=(0, 1.6, -0.18))
    r = bpy.context.active_object
    r.data.materials.append(mat_simple("Liseré", (1.0, 0.7, 0.2), 0.3, metal=0.9, emit=(1.0, 0.55, 0.1), es=0.3))

def vitrine(scene):
    engine_eevee(scene, 32)
    world_gradient(scene, (0.09, 0.07, 0.2), (0.24, 0.13, 0.22), (0.05, 0.04, 0.08), 1.0)
    lights(scene)
    glare(scene)
    socle()

def ciel(scene):
    engine_eevee(scene, 16)
    world_gradient(scene, (0.22, 0.45, 0.95), (0.85, 0.82, 0.78), (0.45, 0.55, 0.65), 1.0)
    lights(scene, 3.8, 2.2)
    glare(scene)

def look(G, frame=None):
    if frame is not None:
        bpy.context.scene.frame_set(frame)
    bpy.context.view_layer.update()

def pose_now(G, pose):
    P = L.Poser(G["arm"])
    act = L.new_action(G["arm"], "Pose")
    P.key(0, pose)
    bpy.context.scene.frame_set(0)

def render(scene, path, res):
    L.render(scene, path, res)

# ------------------------------------------------------------------ modes
def mode_planche():
    scene = L.reset()
    G = build("neutre")
    vitrine(scene)
    hc = G["h"](0, -0.5, 0.5)
    pres = merge(wings(**HALF), tail_wave(1.2, 9, 3), head_pose(-4, 6, 10), lid_pose(G, 0))
    pose_now(G, pres)
    views = {
        "34": ((-9.0, -11.5, 6.6), (0, 0.9, 2.9), 56, (800, 800)),
        "face": ((0, -14.0, 4.2), (0, 0.2, 2.9), 66, (500, 500)),
        "profil": ((-15.5, 1.4, 3.3), (0, 1.9, 2.6), 46, (900, 500)),
    }
    for name, (loc, tgt, lens, res) in views.items():
        L.camera(scene, loc, tgt, lens)
        render(scene, os.path.join(OUT, f"{VAR}_{name}.png"), res)
    # gros plans (même pose)
    Ec = G["eyes"][-1][0]
    n = G["eyes"][-1][3]
    L.camera(scene, tuple(Ec + n * 2.6 + V((0, 0, 0.25))), tuple(Ec), 60)
    render(scene, os.path.join(OUT, f"{VAR}_oeil.png"), (420, 420))
    L.camera(scene, tuple(G["h"](-2.4, -1.4, 2.4)), tuple(G["h"](-0.2, 0.4, 1.1)), 48)
    render(scene, os.path.join(OUT, f"{VAR}_cornes.png"), (420, 420))
    L.camera(scene, (-4.6, 0.2, 2.9), (-0.6, 1.0, 1.9), 55)
    render(scene, os.path.join(OUT, f"{VAR}_ecailles.png"), (420, 420))
    # dos ailes ouvertes (+ gros plan membrane en contre-jour)
    pose_now(G, merge(wings(up=14, sweep=-4, fore=-4, fingers=4, spread=4), tail_wave(0.6, 6, 2), head_pose(-8, 0, -12)))
    L.camera(scene, (6.5, 13.5, 8.5), (0, 0.8, 3.2), 44)
    render(scene, os.path.join(OUT, f"{VAR}_dos.png"), (800, 800))
    L.camera(scene, (-7.0, -2.5, 1.6), (-3.0, 1.3, 4.0), 45)
    render(scene, os.path.join(OUT, f"{VAR}_membrane.png"), (420, 420))
    print("[concept] planche :", VAR, G["tris"], "triangles")
    with open(os.path.join(OUT, f"{VAR}_infos.txt"), "w", encoding="utf-8") as f:
        f.write(f"{CFG['nom']}\ntriangles={G['tris']}\n")

def mode_expressions():
    for ex in ("content", "curieux", "determine", "fatigue", "endormi", "effraye"):
        scene = L.reset()
        G = build(ex)
        vitrine(scene)
        E = EXPRESSIONS[ex]
        pose_now(G, merge(wings(**FOLDED), head_pose(*E["tete"]), tail_wave(0.5, 6, 2)))
        hc = G["h"](0, -0.7, 0.55)
        arm = G["arm"]
        pb = arm.pose.bones["Tete"]
        bpy.context.view_layer.update()
        hc = arm.matrix_world @ (pb.matrix @ pb.bone.matrix_local.inverted()) @ hc
        L.camera(scene, tuple(hc + V((-1.9, -6.6, 0.9))), tuple(hc + V((0, 0, -0.2))), 52)
        render(scene, os.path.join(OUT, f"{VAR}_expr_{ex}.png"), (520, 520))

def keyall(P, frames, fn):
    for f in frames:
        P.key(f, fn(f))

def key_obj(o, f, loc=None, rot=None):
    if loc is not None:
        o.location = loc
        o.keyframe_insert("location", frame=f)
    if rot is not None:
        o.rotation_euler = [math.radians(x) for x in rot]
        o.keyframe_insert("rotation_euler", frame=f)

def nuages(n=22, seed=3, z0=-3, z1=10, span=60, speed=0.0, frames=96, lateral=None, cam=(0, 0, 0)):
    """Nuages (boules blanches groupées) qui défilent vers +Y : impression de vitesse en vol."""
    rnd = random.Random(seed)
    m = mat_simple("Nuage", (1, 1, 1), 0.9, emit=(0.95, 0.95, 1.0), es=0.25)
    objs = []
    for i in range(n):
        c = V((rnd.uniform(-30, 30), rnd.uniform(-span, span * 0.3), rnd.uniform(z0, z1)))
        # couloir libre (vue en coupe X/Z) : axe caméra → dragon, que les nuages ne traversent jamais
        tries = 0
        while tries < 40 and (math.hypot(c.x - cam[0], c.z - cam[2]) < 11 or math.hypot(c.x, c.z - 4.2) < 9):
            c = V((rnd.uniform(-34, 34), c.y, rnd.uniform(z0 - 8, z1)))
            tries += 1
        e = L.link(bpy.data.objects.new("Nuage", None))
        e.location = c
        for k in range(5):
            s = sphere("NuageBoule", (rnd.uniform(-2, 2), rnd.uniform(-1, 1), rnd.uniform(-0.5, 0.6)),
                       rnd.uniform(1.0, 2.2), m, 12, 8)
            s.parent = e
        objs.append(e)
        if speed:
            for f in range(0, frames + 1, 4):
                dx = lateral(f) if lateral else 0.0
                e.location = c + V((dx, speed * f, 0))
                e.keyframe_insert("location", frame=f)
    return objs

def trainees(n=14, seed=5, speed=1.6, frames=96):
    """Traînées de vent : fines lames lumineuses qui filent le long du corps (proposition de particules)."""
    rnd = random.Random(seed)
    m = mat_simple("Vent", (1, 1, 1), 0.2, emit=(0.9, 0.95, 1.0), es=1.6)
    for i in range(n):
        x = rnd.choice((-1, 1)) * rnd.uniform(3.0, 7.0)
        z = rnd.uniform(0.5, 5.5)
        L_ = rnd.uniform(1.5, 3.2)
        o = cone("Trainee", (x, 0, z), (x, L_, z), 0.03, m, 6)
        y0 = rnd.uniform(-30, 0)
        period = 40
        for f in range(0, frames + 1, 2):
            ph = ((f + i * 7) % period) / period
            o.location = (0, -26 + ph * 52, 0)
            o.keyframe_insert("location", frame=f)
        for fc in iter_fcurves(o):
            for kp in fc.keyframe_points:
                kp.interpolation = "CONSTANT"

def iter_fcurves(o):
    ad = o.animation_data
    if not ad or not ad.action:
        return []
    act = ad.action
    try:
        fcs = list(act.fcurves)
        if fcs:
            return fcs
    except AttributeError:
        pass
    return [fc for layer in act.layers for strip in layer.strips for cb in strip.channelbags for fc in cb.fcurves]

def poussiere(f0, center=(0, 1.0, 0.05), n=12, seed=2):
    """Bouffées de poussière (décollage, atterrissage) : proposition de particules au sol."""
    rnd = random.Random(seed)
    m = mat_simple("Poussiere", (0.85, 0.72, 0.55), 0.9)
    for i in range(n):
        a = i / n * 2 * math.pi + rnd.uniform(-0.2, 0.2)
        d = V((math.cos(a), math.sin(a), 0))
        s = sphere("Poussiere", (0, 0, 0), 0.5, m, 12, 8)
        c = V(center)
        s.scale = (0.01,) * 3; s.location = c + d * 1.5
        s.keyframe_insert("scale", frame=f0 - 1); s.keyframe_insert("location", frame=f0 - 1)
        s.scale = (0.6,) * 3; s.location = c + d * 3.2 + V((0, 0, 0.4))
        s.keyframe_insert("scale", frame=f0 + 6); s.keyframe_insert("location", frame=f0 + 6)
        s.scale = (0.01,) * 3; s.location = c + d * 4.6 + V((0, 0, 0.9))
        s.keyframe_insert("scale", frame=f0 + 22); s.keyframe_insert("location", frame=f0 + 22)

def sol_herbe(r=40):
    m = mat_simple("Herbe", (0.33, 0.62, 0.18), 0.9)
    L.ground_disc(m, r)

def render_seq(scene, name, f0, f1, res=(960, 540)):
    d = os.path.join(OUT, f"{VAR}_{name}")
    os.makedirs(d, exist_ok=True)
    scene.frame_start, scene.frame_end = f0, f1
    scene.render.resolution_x, scene.render.resolution_y = res
    scene.render.filepath = os.path.join(d, "f_")
    bpy.ops.render.render(animation=True)

def anim_repos():
    scene = L.reset()
    G = build("neutre")
    vitrine(scene)
    P = L.Poser(G["arm"]); L.new_action(G["arm"], "Repos")
    N = 96
    def pose(f):
        ph = f / N * 2 * math.pi
        blink = 0.0
        for b in (30, 74):
            if b - 2 <= f <= b + 3:
                blink = 150 * max(0.0, 1 - abs(f - b) / 3.0)
        tw = max(0.0, math.sin((f - 52) / 14 * math.pi)) if 52 <= f <= 66 else 0.0
        w = dict(FOLDED); w["up"] += 10 * tw; w["fold"] -= 25 * tw
        return merge(wings(**w), tail_wave(ph, 10, 2),
                     {"Ventre": [(X, 2.0 * math.sin(ph * 2))], "Torse": [(X, -1.5 * math.sin(ph * 2))],
                      "Cou1": [(X, 3 * math.sin(ph))]},
                     head_pose(-3 * math.sin(ph), 7 * math.sin(ph + 1), 16 * math.sin(ph)),
                     {"Machoire": [(X, 6 * max(0, math.sin(ph * 3)) ** 6)]}, lid_pose(G, blink))
    frames = sorted(set(list(range(0, N + 1, 4)) + [27, 28, 30, 32, 33, 71, 72, 74, 76, 77]))
    keyall(P, frames, pose)
    L.camera(scene, (-8.5, -11.0, 5.6), (0, 0.6, 2.6), 36)
    render_seq(scene, "repos", 0, N - 1)

def anim_battement():
    scene = L.reset()
    G = build("neutre")
    ciel(scene)
    nuages(speed=0.9, frames=48, cam=(-10.5, -12.5, 4.6))
    P = L.Poser(G["arm"]); L.new_action(G["arm"], "Battement")
    C = 16  # bébé : battement rapide (0,67 s)
    def pose(f):
        ph = f / C * 2 * math.pi
        return merge(wings(up=48 * math.cos(ph), sweep=8 * math.sin(ph), fore=26 * math.cos(ph - 0.9),
                           fingers=18 * math.cos(ph - 1.5), spread=4),
                     legs_tucked(), tail_wave(ph * 0.5, 8, 4),
                     {"Cou1": [(X, 14)], "Cou2": [(X, 6)]}, head_pose(-12 + 4 * math.sin(ph), 0, 0))
    keyall(P, range(0, 49, 2), pose)
    for f in range(0, 49, 2):
        ph = f / C * 2 * math.pi
        key_obj(G["pivot"], f, loc=(0, 0.8, 4.2 + 0.28 * math.sin(ph - 0.6)), rot=(-4, 0, 0))
    L.camera(scene, (-10.5, -12.5, 4.6), (0, 0.6, 4.6), 36)
    render_seq(scene, "battement", 0, 47)

def anim_decollage():
    scene = L.reset()
    G = build("neutre")
    vitrine(scene)
    poussiere(22)
    P = L.Poser(G["arm"]); L.new_action(G["arm"], "Decollage")
    keys = [  # image, ailes, posture, (hauteur, tangage)
        (0, FOLDED, {}, (0.0, 0)),
        (10, dict(up=38, sweep=30, fold=50, fingers=-4), crouch(1.0), (-0.35, 6)),
        (16, dict(up=78, sweep=-6, fore=26, fingers=22, spread=3), crouch(1.15), (-0.45, 8)),
        (22, dict(up=-42, sweep=6, fore=-12, fingers=-14, spread=4), legs_reach(0.6), (1.3, -10)),
        (28, dict(up=52, fore=26, fingers=18, spread=4), legs_tucked(0.6), (2.4, -8)),
        (34, dict(up=-40, fore=-12, fingers=-12, spread=4), legs_tucked(0.8), (3.6, -6)),
        (40, dict(up=50, fore=24, fingers=16, spread=4), legs_tucked(1.0), (4.4, -5)),
        (46, dict(up=-38, fore=-10, fingers=-12, spread=4), legs_tucked(1.0), (5.3, -4)),
        (52, dict(up=48, fore=22, fingers=16, spread=4), legs_tucked(1.0), (5.9, -4)),
        (59, dict(up=-30, fore=-8, fingers=-10, spread=4), legs_tucked(1.0), (6.6, -4)),
    ]
    for f, w, post, (z, pit) in keys:
        P.key(f, merge(wings(**w), post, tail_wave(f / 7, 8, 0), head_pose(-6 if f < 20 else -12, 0, 0),
                       {"Cou1": [(X, -8 if f < 20 else 10)]}))
        key_obj(G["pivot"], f, loc=(0, 0.8, 2.1 + z), rot=(pit, 0, 0))
    cam_follow(scene, [(0, (-13.5, -14.5, 5.5), (0, 0.6, 3.0)), (20, (-13.5, -14.5, 5.8), (0, 0.6, 3.4)),
                       (40, (-13.5, -14.5, 7.6), (0, 0.6, 5.6)), (59, (-13.5, -14.5, 9.0), (0, 0.6, 7.4))], 33)
    render_seq(scene, "decollage", 0, 59)

def anim_plane():
    scene = L.reset()
    G = build("neutre")
    ciel(scene)
    N = 96
    bank = lambda f: 26 * math.sin(f / N * 2 * math.pi)  # virage à droite puis à gauche
    nuages(speed=1.3, frames=N, lateral=lambda f: -0.06 * sum(bank(k) for k in range(0, f, 4)), cam=(6.5, 14.5, 7.0))
    trainees(frames=N)
    P = L.Poser(G["arm"]); L.new_action(G["arm"], "Plane")
    def pose(f):
        b = bank(f)
        ph = f / N * 2 * math.pi
        return merge(wings(up=9 + 2 * math.sin(ph * 3), fore=-4, fingers=6 + 2 * math.sin(ph * 3), spread=4),
                     legs_tucked(), {f"Queue{i + 1}": [(Z, -b * 0.35), (X, 3)] for i in range(5)},
                     {"Cou1": [(X, 14), (Z, b * 0.25)], "Cou2": [(X, 6)]}, head_pose(-12, -b * 0.55, b * 0.4))
    keyall(P, range(0, N + 1, 4), pose)
    for f in range(0, N + 1, 4):
        b = bank(f)
        key_obj(G["pivot"], f, loc=(0, 0.8, 4.2 + 0.15 * math.sin(f / 12)), rot=(-5, b, -b * 0.35))
    L.camera(scene, (6.5, 14.5, 7.0), (0, 0.4, 4.4), 34)
    render_seq(scene, "plane_virage", 0, N - 1)

def anim_atterrissage():
    scene = L.reset()
    G = build("neutre")
    vitrine(scene)
    poussiere(40)
    P = L.Poser(G["arm"]); L.new_action(G["arm"], "Atterrissage")
    keys = [  # image, ailes, posture, (y, hauteur, tangage), tête
        (0, dict(up=10, fore=-4, fingers=6, spread=4), legs_tucked(1.0), (5.0, 5.2, -6), -12),
        (12, dict(up=46, sweep=-10, fore=20, fingers=14, spread=5), legs_reach(0.6), (2.6, 3.4, -22), -2),
        (18, dict(up=-20, sweep=-16, fore=-10, fingers=-16, spread=6), legs_reach(1.0), (1.4, 2.4, -28), 0),
        (24, dict(up=44, sweep=-12, fore=18, fingers=12, spread=5), legs_reach(1.0), (0.7, 1.5, -24), 0),
        (30, dict(up=-18, sweep=-14, fore=-8, fingers=-14, spread=6), legs_reach(1.0), (0.25, 0.7, -16), 0),
        (38, dict(up=40, sweep=-8, fore=14, fingers=10, spread=4), legs_reach(0.6), (0.0, 0.05, -4), 2),
        (41, dict(up=46, sweep=10, fold=30, fingers=6), crouch(0.9), (0.0, -0.32, 4), 10),
        (46, dict(up=34, sweep=30, fold=60, fingers=0), crouch(0.35), (0.0, 0.06, -2), -6),
        (51, dict(up=30, sweep=60, fold=120, fingers=-6), {}, (0.0, -0.04, 0), 0),
        (59, FOLDED, {}, (0.0, 0.0, 0), -3),
    ]
    for f, w, post, (y, z, pit), hp in keys:
        P.key(f, merge(wings(**w), post, tail_wave(f / 7, 7, -4 if f < 38 else 0), head_pose(hp, 0, 0),
                       {"Cou1": [(X, 8 if f < 38 else 0)]}))
        key_obj(G["pivot"], f, loc=(0, 0.8 + y, 2.1 + z), rot=(pit, 0, 0))
    cam_follow(scene, [(0, (-14.0, -12.5, 8.6), (0, 4.4, 6.6)), (18, (-14.0, -12.5, 6.6), (0, 2.6, 4.2)),
                       (38, (-14.0, -12.5, 5.6), (0, 1.6, 2.8)), (59, (-14.0, -12.5, 5.6), (0, 1.4, 2.8))], 33)
    render_seq(scene, "atterrissage", 0, 59)

def cam_follow(scene, keys, lens):
    """Caméra qui suit en douceur : keys = [(image, position, cible)]."""
    for f, loc, tgt in keys:
        cam = L.camera(scene, loc, tgt, lens)
        cam.keyframe_insert("location", frame=f)
        cam.keyframe_insert("rotation_euler", frame=f)

def mode_anim():
    todo = os.environ.get("ANIMS", "repos,battement,decollage,plane,atterrissage").split(",")
    for a in todo:
        {"repos": anim_repos, "battement": anim_battement, "decollage": anim_decollage,
         "plane": anim_plane, "atterrissage": anim_atterrissage}[a.strip()]()

def mode_test():
    scene = L.reset()
    G = build(os.environ.get("EXPR", "neutre"))
    vitrine(scene)
    pz = os.environ.get("POSE", "half")
    pose = {"half": wings(**HALF), "folded": wings(**FOLDED), "rest": {}}[pz]
    pose_now(G, merge(pose, lid_pose(G, 0)))
    L.camera(scene, (-9.0, -11.5, 6.6), (0, 0.9, 2.5), 36)
    render(scene, os.path.join(OUT, f"test_{VAR}_{pz}.png"), (560, 560))
    L.camera(scene, (-15.5, 1.0, 3.3), (0, 1.6, 2.4), 33)
    render(scene, os.path.join(OUT, f"test_{VAR}_{pz}_dos.png"), (560, 560))

{"planche": mode_planche, "expressions": mode_expressions, "anim": mode_anim, "test": mode_test}[MODE]()
print("[concept] terminé :", MODE, VAR)
