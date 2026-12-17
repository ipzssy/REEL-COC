# Brindeflamme « Braise malicieuse » — version JOUABLE v1 (PROPOSITION, PROVISOIRE).
# Construit le maillage léger (< 8 000 triangles), le squelette Draconet (mêmes noms et MÊMES DIRECTIONS d'os que la
# famille « Dragon_Quadrupede » / Braisillon : les animations existantes s'appliquent telles quelles), la texture
# palette (dégradé du corps + cases de couleurs), les pistes d'animation, puis exporte le FBX et le .blend.
#
# Usage (Blender en arrière-plan uniquement) :
#   blender -b -P construire.py -- <dossier_sortie>
# Sorties : Brindeflamme_BraiseMalicieuse.fbx (os + « Brindeflamme » + « Brindeflamme_Neon »),
#           textures/BraiseMalicieuse_Color.png + _Roughness.png, Brindeflamme_BraiseMalicieuse.blend (toutes les pistes),
#           Anims_BraiseMalicieuse.blend (pistes refaites seulement, pour export_anims.py), stats.json
import sys, os, math, json, random
import bpy, bmesh
from mathutils import Vector as V, Quaternion, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
PROJET = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, os.path.join(PROJET, "blender", "scripts"))
import lib_creature as L

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = os.path.abspath(argv[0] if argv else os.path.join(HERE, ".."))
os.makedirs(os.path.join(OUT, "textures"), exist_ok=True)
FAMILLE_BLEND = os.path.join(PROJET, "blender", "dragons_v3", "prototype", "Braisillon_Phase3_lot2.blend")
UP = V((0, 0, 1))

# ================================================================ squelette
# Os de la famille (Braisillon, dragons_v3/prototype) : (tête, queue, parent). On ne garde que leurs DIRECTIONS.
FAM = {
    "Racine": ((0, 0.6, 0), (0, 0.6, 1.0), None),
    "Bassin": ((0, 2.1, 2.75), (0, 0.6, 2.95), "Racine"), "Ventre": ((0, 0.6, 2.95), (0, -0.9, 3.15), "Bassin"),
    "Torse": ((0, -0.9, 3.15), (0, -1.9, 3.65), "Ventre"), "Cou1": ((0, -1.9, 3.65), (0, -2.6, 4.45), "Torse"),
    "Cou2": ((0, -2.6, 4.45), (0, -3.25, 5.6), "Cou1"), "Tete": ((0, -3.25, 5.6), (0, -5.15, 5.92), "Cou2"),
    "Machoire": ((0, -3.65, 5.65), (0, -5.2, 5.48), "Tete"),
    "AileBras.L": ((0.55, -0.8, 3.95), (2.4, -0.2, 5.0), "Torse"), "AileAvantBras.L": ((2.4, -0.2, 5.0), (3.9, -0.6, 5.8), "AileBras.L"),
    "Doigt1.L": ((3.9, -0.6, 5.8), (6.8, 0.05, 6.2), "AileAvantBras.L"), "Doigt2.L": ((3.9, -0.6, 5.8), (6.5, 1.8, 5.0), "AileAvantBras.L"),
    "Doigt3.L": ((3.9, -0.6, 5.8), (5.3, 3.0, 4.0), "AileAvantBras.L"), "Doigt4.L": ((3.9, -0.6, 5.8), (3.7, 3.45, 3.4), "AileAvantBras.L"),
    "Epaule.L": ((0.82, -1.0, 2.6), (1.05, -0.8, 1.45), "Torse"), "AvantBras.L": ((1.05, -0.8, 1.45), (0.95, -1.25, 0.5), "Epaule.L"),
    "Main.L": ((0.95, -1.25, 0.5), (0.95, -1.7, 0.22), "AvantBras.L"),
    "Queue1": ((0, 2.1, 2.75), (0, 3.5, 2.5), "Bassin"), "Queue2": ((0, 3.5, 2.5), (0, 5.0, 2.2), "Queue1"),
    "Queue3": ((0, 5.0, 2.2), (0, 6.6, 2.0), "Queue2"), "Queue4": ((0, 6.6, 2.0), (0, 8.1, 2.05), "Queue3"),
    "Queue5": ((0, 8.1, 2.05), (0, 10.9, 2.5), "Queue4"),
    "Cuisse.L": ((0.95, 2.0, 2.4), (1.2, 1.2, 1.45), "Bassin"), "Tibia.L": ((1.2, 1.2, 1.45), (1.1, 2.0, 0.62), "Cuisse.L"),
    "Pied.L": ((1.1, 2.0, 0.62), (1.1, 1.45, 0.22), "Tibia.L"),
}
# proportions « bébé » (longueurs d'os) : PROVISOIRE
K = {"Bassin": 0.72, "Ventre": 0.72, "Torse": 0.72, "Cou1": 0.42, "Cou2": 0.42, "Tete": 1.28, "Machoire": 1.12,
     "Queue1": 0.66, "Queue2": 0.66, "Queue3": 0.66, "Queue4": 0.66, "Queue5": 0.6,
     "AileBras": 0.7, "AileAvantBras": 0.7, "Doigt": 0.72}
JAMBE_AR = 0.76  # longueur des pattes arrière (les avant sont calculées pour toucher le sol)
SOL = 0.24


def d(n):
    h, t, _ = FAM[n]
    return V(t) - V(h)


def squelette():
    P = {}  # nom -> (tête, queue)
    def pose(n, head, k):
        P[n] = (V(head), V(head) + d(n) * k)
    def lon(n):
        b = n.split(".")[0]
        return K.get(b, K["Doigt"] if b.startswith("Doigt") else 1.0)
    # bassin : hauteur réglée pour que les pieds arrière touchent le sol
    corps_k = K["Bassin"]
    hanche = (V(FAM["Cuisse.L"][0]) - V(FAM["Bassin"][0])) * corps_k
    chute_ar = (d("Cuisse.L") + d("Tibia.L") + d("Pied.L")).z * JAMBE_AR
    z0 = SOL - hanche.z - chute_ar
    pose("Racine", FAM["Racine"][0], 1.0)
    pose("Bassin", (0, 1.55, z0), lon("Bassin"))
    for n in ("Ventre", "Torse", "Cou1", "Cou2", "Tete"):
        pose(n, P[FAM[n][2]][1], lon(n))
    th = P["Tete"][0]
    pose("Machoire", th + (V(FAM["Machoire"][0]) - V(FAM["Tete"][0])) * K["Tete"], lon("Machoire"))
    pose("Queue1", P["Bassin"][0], lon("Queue1"))
    for i in range(2, 6):
        pose(f"Queue{i}", P[f"Queue{i - 1}"][1], lon(f"Queue{i}"))
    # membres (côté gauche, puis miroir)
    tor, bas = P["Torse"][0], P["Bassin"][0]
    ep = tor + (V(FAM["Epaule.L"][0]) - V(FAM["Torse"][0])) * corps_k
    chute_av = (d("Epaule.L") + d("AvantBras.L") + d("Main.L")).z
    k_av = (SOL - ep.z) / chute_av
    pose("Epaule.L", ep, k_av)
    pose("AvantBras.L", P["Epaule.L"][1], k_av)
    pose("Main.L", P["AvantBras.L"][1], k_av)
    pose("Cuisse.L", bas + hanche, JAMBE_AR)
    pose("Tibia.L", P["Cuisse.L"][1], JAMBE_AR)
    pose("Pied.L", P["Tibia.L"][1], JAMBE_AR)
    ab = tor + (V(FAM["AileBras.L"][0]) - V(FAM["Torse"][0])) * corps_k
    pose("AileBras.L", ab, K["AileBras"])
    pose("AileAvantBras.L", P["AileBras.L"][1], K["AileAvantBras"])
    for i in range(1, 5):
        pose(f"Doigt{i}.L", P["AileAvantBras.L"][1], K["Doigt"])
    for n in list(P):
        if n.endswith(".L"):
            h, t = P[n]
            P[n[:-2] + ".R"] = (V((-h.x, h.y, h.z)), V((-t.x, t.y, t.z)))
    os_ = []
    for n, (h, t) in P.items():
        base = n[:-2] if n.endswith((".L", ".R")) else n
        par = FAM[base + ".L" if base + ".L" in FAM else base][2]
        if par and n.endswith(".R") and par + ".L" in FAM:
            par = par[:-2] + ".R" if par.endswith(".L") else par
        if par and par.endswith(".L") and n.endswith(".R"):
            par = par[:-2] + ".R"
        os_.append((n, tuple(h), tuple(t), par, False))
    ordre = list(FAM.keys()) + [k[:-2] + ".R" for k in FAM if k.endswith(".L")]
    os_.sort(key=lambda b: ordre.index(b[0]))
    return P, os_, k_av


P, OS, K_AV = squelette()
H = lambda n: P[n][0].copy()
T = lambda n: P[n][1].copy()
MID = lambda n, q=0.5: P[n][0].lerp(P[n][1], q)

# ================================================================ palette (texture 256 × 256)
# colonne 0 (x 0..63) : dégradé du corps (v = 0 ventre crème -> v = 1 dos braise) ; 3 × 4 cases de 64 px à droite.
CASES = ["CORNE", "CORNE_ANNEAU", "MEMBRANE", "OS_AILE", "BLANC", "SOMBRE", "IRIS", "IRIS_BORD", "GRIFFE",
         "FLAMME", "FLAMME_CLAIRE", "MEMBRANE_BORD"]
COUL = {"CORNE": "EEDDBB", "CORNE_ANNEAU": "B88E5C", "MEMBRANE": "F39A3C", "OS_AILE": "C9441F", "BLANC": "FBF7EE",
        "SOMBRE": "20110A", "IRIS": "2FC46E", "IRIS_BORD": "0F6B3A", "GRIFFE": "F4E7CC", "FLAMME": "FFAA22",
        "FLAMME_CLAIRE": "FFD95A", "MEMBRANE_BORD": "D9652A"}
RUG = {"CORNE": 0.55, "CORNE_ANNEAU": 0.6, "MEMBRANE": 0.72, "OS_AILE": 0.7, "BLANC": 0.28, "SOMBRE": 0.25,
       "IRIS": 0.22, "IRIS_BORD": 0.3, "GRIFFE": 0.45, "FLAMME": 0.6, "FLAMME_CLAIRE": 0.6, "MEMBRANE_BORD": 0.72}
GRAD = [(0.0, "FBE3B0"), (0.18, "F8D398"), (0.32, "F5A060"), (0.46, "EE7434"), (0.7, "E8622A"), (0.86, "D44E22"), (1.0, "B83A1A")]
TEX = 256


def hexc(h, lin=False):
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return [x ** 2.2 for x in c] if lin else c


def grad_col(v):
    for (a, ca), (b, cb) in zip(GRAD, GRAD[1:]):
        if v <= b:
            q = (v - a) / (b - a)
            q = q * q * (3 - 2 * q)
            A, B = hexc(ca), hexc(cb)
            return [A[i] + (B[i] - A[i]) * q for i in range(3)]
    return hexc(GRAD[-1][1])


def case_uv(nom):
    i = CASES.index(nom)
    cx, cy = i % 3, i // 3
    return ((64 + cx * 64 + 32) / TEX, 1 - (cy * 64 + 32) / TEX)


def textures():
    col = bpy.data.images.new("BraiseMalicieuse_Color", TEX, TEX, alpha=False)
    rug = bpy.data.images.new("BraiseMalicieuse_Roughness", TEX, TEX, alpha=False)
    pc, pr = [0.0] * (TEX * TEX * 4), [0.0] * (TEX * TEX * 4)
    for y in range(TEX):          # y = 0 : bas de l'image (v = 0)
        for x in range(TEX):
            k = (y * TEX + x) * 4
            if x < 64:
                c, r = grad_col(y / (TEX - 1)), 0.74
            else:
                cx, cy = (x - 64) // 64, (TEX - 1 - y) // 64
                nom = CASES[cy * 3 + cx]
                c, r = hexc(COUL[nom]), RUG[nom]
            pc[k:k + 4] = [c[0], c[1], c[2], 1.0]
            pr[k:k + 4] = [r, r, r, 1.0]
    col.pixels[:] = pc
    rug.pixels[:] = pr
    for im, nom in ((col, "BraiseMalicieuse_Color.png"), (rug, "BraiseMalicieuse_Roughness.png")):
        im.filepath_raw = os.path.join(OUT, "textures", nom)
        im.file_format = "PNG"
        im.save()
    return col, rug


# ================================================================ pièces
PIECES = []  # (objet, couleur, os_permis)


def obj_bm(nom, bm):
    me = bpy.data.meshes.new(nom)
    bm.to_mesh(me)
    bm.free()
    return L.link(bpy.data.objects.new(nom, me))


def repere(dirv, haut=UP):
    f = V(dirv).normalized()
    s = f.cross(haut)
    if s.length < 1e-4:
        s = f.cross(V((1, 0, 0)))
    s.normalize()
    u = s.cross(f).normalized()
    return f, s, u


def tube(nom, pts, rayons, n=6, couleur="OS_AILE", permis=None, bout=True, plat=1.0):
    """Tube lisse le long de points (rayon interpolé), bout fermé en pointe."""
    bm = bmesh.new()
    pts = [V(p) for p in pts]
    anneaux = []
    ref = None
    for i, p in enumerate(pts):
        tg = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        if ref is None:
            f, s, u = repere(tg)
        else:
            s = (ref - tg * ref.dot(tg)).normalized()
            u = s.cross(tg).normalized() * -1
            f = tg
        ref = s
        r = rayons[i]
        ring = [bm.verts.new(p + (s * math.cos(a) * r + u * math.sin(a) * r * plat))
                for a in [2 * math.pi * j / n for j in range(n)]]
        anneaux.append(ring)
    for a, b in zip(anneaux, anneaux[1:]):
        for j in range(n):
            bm.faces.new((a[j], a[(j + 1) % n], b[(j + 1) % n], b[j]))
    if bout:
        tip = bm.verts.new(pts[-1] + (pts[-1] - pts[-2]).normalized() * rayons[-1] * 0.6)
        for j in range(n):
            bm.faces.new((anneaux[-1][j], anneaux[-1][(j + 1) % n], tip))
    base = bm.verts.new(pts[0] - (pts[1] - pts[0]).normalized() * rayons[0] * 0.3)
    for j in range(n):
        bm.faces.new((anneaux[0][(j + 1) % n], anneaux[0][j], base))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = obj_bm(nom, bm)
    PIECES.append((o, couleur, permis))
    return o


def sphere(nom, c, r, couleur, permis, seg=10, anneaux=6, axes=None, coupe=None):
    """Sphère (ellipsoïde si axes = (f, s, u, (rf, rs, ru))) ; coupe = (normale, d) garde le côté n·x > d."""
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=anneaux, radius=1.0)
    if coupe:
        nrm, dd = coupe
        tuer = [v for v in bm.verts if V(v.co).dot(nrm) < dd]
        bmesh.ops.delete(bm, geom=tuer, context="VERTS")
    for v in bm.verts:
        p = V(v.co)
        if axes:
            f, s, u, (rf, rs, ru) = axes
            p = f * p.y * rf + s * p.x * rs + u * p.z * ru
        else:
            p = p * r
        v.co = V(c) + p
    o = obj_bm(nom, bm)
    PIECES.append((o, couleur, permis))
    return o


def lame(nom, a, b, larg, ep, couleur, permis, cote=V((1, 0, 0)), courbe=0.0, segs=3):
    """Flamme / épine aplatie : losange épais de a (base) à b (pointe), légèrement courbée."""
    a, b = V(a), V(b)
    f = (b - a)
    L_ = f.length
    f.normalize()
    s = (V(cote) - f * V(cote).dot(f)).normalized()
    u = f.cross(s).normalized()
    bm = bmesh.new()
    ann = []
    for i in range(segs + 1):
        q = i / segs
        w = larg * math.sin(math.pi * (0.15 + 0.85 * q) * 0.5 + 0.0) * (1 - q) ** 0.8 if i < segs else 0
        w = larg * (1 - q) ** 0.9 * (0.75 + 0.25 * math.sin(math.pi * q))
        c = a + f * L_ * q + u * courbe * L_ * q * q
        e = ep * (1 - q)
        ann.append([bm.verts.new(c + s * w), bm.verts.new(c + u * e), bm.verts.new(c - s * w), bm.verts.new(c - u * e)])
    for x, y in zip(ann, ann[1:]):
        for j in range(4):
            bm.faces.new((x[j], x[(j + 1) % 4], y[(j + 1) % 4], y[j]))
    bm.faces.new(list(reversed(ann[0])))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = obj_bm(nom, bm)
    PIECES.append((o, couleur, permis))
    return o


# ---------------------------------------------------------------- corps (métaballes -> maillage)
def metaballs(nom, elements, resolution=0.13):
    mb = bpy.data.metaballs.new(nom)
    mb.resolution = resolution
    mb.render_resolution = resolution
    mb.threshold = 0.6
    o = L.link(bpy.data.objects.new(nom, mb))
    for typ, co, r, taille, rot in elements:
        e = mb.elements.new(type=typ)
        e.co, e.radius = V(co), r
        if typ == "CAPSULE":
            e.size_x = taille
        elif typ == "ELLIPSOID":
            e.size_x, e.size_y, e.size_z = taille
        if rot is not None:
            e.rotation = rot
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(o.evaluated_get(dg))
    bpy.data.objects.remove(o, do_unlink=True)
    m = L.link(bpy.data.objects.new(nom, me))
    return m


def cap(a, b, r):
    a, b = V(a), V(b)
    q = V((1, 0, 0)).rotation_difference((b - a).normalized())
    return ("CAPSULE", (a + b) / 2, r, (b - a).length / 2, q)


def ell(c, r, sx, sy, sz, rot=None):
    return ("ELLIPSOID", V(c), r, (sx, sy, sz), rot)


def boule(c, r):
    return ("BALL", V(c), r, None, None)


def orient(dirv):
    """Quaternion qui envoie l'axe Y local sur dirv (X local restant horizontal)."""
    f, s, u = repere(dirv)
    return Matrix((s, f, u)).transposed().to_quaternion()


def decimer(o, cible):
    n = L.tri_count(o)
    if n > cible:
        m = o.modifiers.new("Dec", "DECIMATE")
        m.ratio = cible / n
        m.use_collapse_triangulate = True
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.modifier_apply(modifier=m.name)


tf, ts, tu = repere(d("Tete"))          # repère de la tête (avant = museau)
TH = H("Tete")


def tete_pt(av, cote, haut):
    """Point dans le repère de la tête : av le long du crâne, cote vers la gauche (+X), haut."""
    return TH + tf * av + V((1, 0, 0)) * cote + tu * haut


BVH = [None]


def surf(origine, direction, defaut=None, dmax=50.0):
    """Point de la surface du corps touché par un rayon (pose les détails SUR la peau, pas dans le vide)."""
    loc, nrm, _, _ = BVH[0].ray_cast(V(origine), V(direction).normalized(), dmax)
    if loc is None:
        return (V(defaut) if defaut is not None else V(origine)), V(direction).normalized() * -1
    return loc, nrm


def corps():
    E = []
    # tronc : bassin, ventre rond, poitrail
    E.append(ell(MID("Bassin"), 1.2, 1.08, 1.0, 0.95, orient(d("Bassin"))))
    E.append(ell(MID("Ventre") - UP * 0.15, 1.42, 1.08, 1.05, 1.0, orient(d("Ventre"))))
    E.append(ell(MID("Torse", 0.35), 1.24, 1.0, 1.0, 1.0, orient(d("Torse"))))
    E.append(cap(H("Cou1"), T("Cou2"), 0.86))
    # tête (Draconet : grosse tête de bébé) : crâne rond, museau court et rond, joues, arcades
    E.append(boule(tete_pt(0.55, 0, 0.3), 1.62))
    E.append(ell(tete_pt(1.6, 0, -0.12), 1.15, 0.95, 1.1, 0.78, orient(tf)))
    for sg in (-1, 1):
        E.append(boule(tete_pt(1.0, sg * 0.72, -0.28), 0.78))
        E.append(ell(tete_pt(1.05, sg * 0.58, 0.88), 0.5, 1.1, 0.8, 0.5, orient(tf + V((sg * 0.6, 0, 0)))))
    # queue effilée
    rq = [0.9, 0.72, 0.55, 0.42, 0.3]
    for i in range(5):
        n = f"Queue{i + 1}"
        b = T(n) if i < 4 else H(n).lerp(T(n), 0.7)
        E.append(cap(H(n), b, rq[i]))
    # pattes : cuisses rondes, pattes courtes et dodues, gros pieds
    for c in (".L", ".R"):
        E.append(ell(MID("Cuisse" + c, 0.3), 1.0, 0.85, 1.05, 1.1, orient(d("Cuisse.L"))))
        E.append(cap(H("Cuisse" + c), T("Cuisse" + c), 0.6))
        E.append(cap(H("Tibia" + c), T("Tibia" + c), 0.46))
        E.append(ell(MID("Pied" + c, 0.5) + UP * 0.04, 0.58, 0.95, 1.25, 0.6, orient(V((0, -1, 0)))))
        E.append(boule(MID("Epaule" + c, 0.2), 0.78))
        E.append(cap(H("Epaule" + c), T("Epaule" + c), 0.5))
        E.append(cap(H("AvantBras" + c), T("AvantBras" + c), 0.4))
        E.append(ell(MID("Main" + c, 0.5) + UP * 0.04, 0.52, 0.95, 1.25, 0.6, orient(V((0, -1, 0)))))
    o = metaballs("CorpsMB", E, 0.11)
    decimer(o, 3050)
    bm = bmesh.new()
    bm.from_mesh(o.data)
    for _ in range(3):
        bmesh.ops.smooth_vert(bm, verts=bm.verts, factor=0.5, use_axis_x=True, use_axis_y=True, use_axis_z=True)
    bm.to_mesh(o.data)
    bm.free()
    PIECES.append((o, "GRAD", "corps"))
    from mathutils.bvhtree import BVHTree
    BVH[0] = BVHTree.FromObject(o, bpy.context.evaluated_depsgraph_get())
    # mâchoire inférieure (pièce séparée : la ligne de bouche reste nette et l'os Machoire peut l'ouvrir)
    mh, mt = H("Machoire"), T("Machoire")
    j = metaballs("MachoireMB", [ell(mh.lerp(mt, 0.45) - UP * 0.05, 0.92, 0.85, 1.2, 0.5, orient(mt - mh)),
                                 boule(mh.lerp(mt, 0.1) - UP * 0.05, 0.75)], 0.11)
    decimer(j, 320)
    PIECES.append((j, "GRAD_BAS", ["Machoire"]))


# ---------------------------------------------------------------- tête : yeux, cornes, toupet, dents, narines
def tete():
    X1 = V((1, 0, 0))
    for sg, c in ((1, ".L"), (-1, ".R")):
        regard = (tf * 0.8 + X1 * sg * 0.6 + tu * 0.08).normalized()
        f, s, u = repere(regard)
        R = 0.56
        nid = tete_pt(1.0, sg * 0.62, 0.48)
        hit, _ = surf(nid + regard * 4, -regard, nid)
        centre = hit - regard * R * 0.42
        sphere("Oeil" + c, centre, R, "BLANC", ["Tete"], 12, 8)
        sphere("IrisBord" + c, centre + f * R * 0.74, 0, "IRIS_BORD", ["Tete"], 14, 6, axes=(f, s, u, (0.2 * R, 0.66 * R, 0.72 * R)))
        sphere("Iris" + c, centre + f * R * 0.8, 0, "IRIS", ["Tete"], 14, 6, axes=(f, s, u, (0.25 * R, 0.58 * R, 0.64 * R)))
        sphere("Pupille" + c, centre + f * R * 0.99, 0, "SOMBRE", ["Tete"], 8, 5, axes=(f, s, u, (0.12 * R, 0.15 * R, 0.46 * R)))
        sphere("Reflet" + c, centre + f * R * 1.04 + u * R * 0.3 - s * sg * R * 0.2, 0.09, "BLANC", ["Tete"], 6, 4)
        # paupière haute inclinée vers le museau : regard « malicieux »
        incl = (u * 1.0 - f * 0.1 + s * sg * 0.45).normalized()
        sphere("Paupiere" + c, centre, R * 1.08, "GRAD_HAUT", ["Tete"], 12, 8, coupe=(incl, 0.22))
        # cornes courtes, recourbées vers l'arrière, cerclées
        b, nb = surf(tete_pt(0.3, sg * 0.62, 0) + UP * 5, -UP, tete_pt(0.3, sg * 0.62, 1.3), 6.0)
        b = b - UP * 0.12
        pts = [b, b + V((sg * 0.22, 0.25, 0.55)), b + V((sg * 0.38, 0.75, 0.88)), b + V((sg * 0.42, 1.35, 0.85))]
        tube("Corne" + c, pts, [0.32, 0.25, 0.15, 0.05], 8, "CORNE", ["Tete"])
        for q, rr in ((0.35, 0.29), (0.75, 0.25)):
            p0 = pts[0].lerp(pts[1], q)
            dirv = (pts[1] - pts[0]).normalized()
            tube("Anneau" + c + str(q), [p0 - dirv * 0.05, p0 + dirv * 0.05], [rr, rr], 8, "CORNE_ANNEAU", ["Tete"], bout=False)
        # narine (sur le bout du museau) et petit croc qui dépasse de la lèvre
        n_, nn = surf(tete_pt(6, sg * 0.3, 0.12), -tf, tete_pt(2.4, sg * 0.3, 0.12))
        sphere("Narine" + c, n_ - nn * 0.02, 0, "SOMBRE", ["Tete"], 6, 4, axes=(nn, X1, UP, (0.05, 0.1, 0.075)))
        cr, cn = surf(tete_pt(6, sg * 0.5, -0.55), -tf, tete_pt(2.2, sg * 0.5, -0.55))
        cr = cr - tf * 0.12
        lame("Croc" + c, cr, cr - UP * 0.3 + tf * 0.04, 0.08, 0.06, "BLANC", ["Tete"], tf)
        # petites oreilles-nageoires
        o_, on = surf(tete_pt(0.0, sg * 5, 0.5), V((-sg, 0, 0)), tete_pt(0.0, sg * 1.2, 0.5))
        lame("Oreille" + c, o_ - V((sg * 0.1, 0, 0)), o_ + V((sg * 0.55, 0.6, 0.35)), 0.26, 0.05, "MEMBRANE_BORD", ["Tete"], tu, 0.15)
    # toupet de flammes (non lumineux) entre les cornes, penché vers l'arrière
    for k, (av, cote, L_, col) in enumerate(((0.95, 0.0, 1.1, "FLAMME"), (0.55, 0.3, 0.85, "FLAMME_CLAIRE"),
                                            (0.55, -0.3, 0.85, "FLAMME_CLAIRE"), (0.25, 0.0, 1.0, "FLAMME"))):
        a, an = surf(tete_pt(av, cote, 0) + UP * 5, -UP, tete_pt(av, cote, 1.5), 6.0)
        a = a - UP * 0.12
        b = a + (UP * 1.0 + V((0, 0.55, 0)) + V((cote * 0.9, 0, 0))).normalized() * L_
        lame(f"Toupet{k}", a, b, 0.3, 0.1, col, ["Tete"], V((1, 0, 0)), 0.3)


# ---------------------------------------------------------------- crête dorsale, griffes, braise de queue
def details():
    chaine = [("Cou2", 0.3), ("Cou1", 0.5), ("Torse", 0.4), ("Ventre", 0.1), ("Ventre", 0.6), ("Bassin", 0.2), ("Bassin", 0.75),
              ("Queue1", 0.5), ("Queue2", 0.2), ("Queue2", 0.8), ("Queue3", 0.4), ("Queue4", 0.1), ("Queue4", 0.7)]
    for n, (b, q) in enumerate(chaine):
        p, nrm = surf(MID(b, q) + UP * 5, -UP, MID(b, q) + UP)
        arriere = V((0, 1, 0.0))
        k = 1.0 if not b.startswith("Queue") else max(0.45, 1 - 0.13 * int(b[-1]))
        h = 0.55 * k
        lame(f"Crete{n}", p - UP * 0.1, p + UP * h + arriere * h * 0.6, 0.26 * k + 0.03, 0.08,
             "FLAMME" if n % 2 else "FLAMME_CLAIRE", "axe", V((0, 1, 0)), 0.0, 2)
    for c, sg in ((".L", 1), (".R", -1)):
        for b in ("Main", "Pied"):
            pied = MID(b + c, 0.5)
            for j in (-1, 0, 1):
                o = V((pied.x + j * 0.22, pied.y - 1.3, pied.z + 0.02))   # rayon court : ne pas toucher l'autre patte
                base, nrm = surf(o, V((0, 1, 0)), V((pied.x + j * 0.22, pied.y - 0.3, pied.z)), 1.4)
                base = base + V((0, 0.1, -0.04))
                lame(f"Griffe{b}{c}{j}", base, base + V((j * 0.06, -0.26, -0.1)), 0.08, 0.07, "GRIFFE", [b + c], UP, -0.25, 2)
    # braise de queue : seule surface lumineuse (maillage « Neon » séparé)
    q5h, q5t = H("Queue5"), T("Queue5")
    bout = q5h.lerp(q5t, 0.72)
    for k, (dv, L_) in enumerate(((V((0, 0.55, 0.85)), 1.0), (V((0.5, 0.6, 0.5)), 0.72), (V((-0.5, 0.6, 0.5)), 0.72),
                                  (V((0, 1.0, 0.25)), 0.7))):
        lame(f"Braise{k}", bout - V((0, 0.1, 0.05)), bout + dv.normalized() * L_, 0.24, 0.12, "NEON", ["Queue5"],
             V((1, 0, 0)) if k != 3 else UP, 0.25, 3)
    sphere("BraiseCoeur", bout, 0.3, "NEON", ["Queue5"], 8, 5)


# ---------------------------------------------------------------- ailes : bras, 4 doigts, membrane festonnée
def ailes():
    for c, sg in ((".L", 1), (".R", -1)):
        permis = ["Torse", "AileBras" + c, "AileAvantBras" + c] + [f"Doigt{i}{c}" for i in range(1, 5)]
        S_, E_, W_ = H("AileBras" + c), T("AileBras" + c), T("AileAvantBras" + c)
        tips = [T(f"Doigt{i}{c}") for i in range(1, 5)]
        tube("AileBras" + c, [S_ + V((-sg * 0.2, 0, -0.1)), S_.lerp(E_, 0.5), E_, E_.lerp(W_, 0.5), W_],
             [0.3, 0.23, 0.19, 0.16, 0.14], 7, "OS_AILE", permis, bout=False)
        sphere("Poignet" + c, W_, 0.17, "OS_AILE", permis, 7, 5)
        lame("Pouce" + c, W_ + V((0, -0.1, 0.05)), W_ + V((sg * 0.1, -0.45, 0.25)), 0.08, 0.06, "GRIFFE", permis, UP, 0.2, 2)
        for i, t in enumerate(tips):
            tube(f"Doigt{i + 1}{c}", [W_, W_.lerp(t, 0.5), t], [0.11, 0.075, 0.035], 5, "OS_AILE", permis)
        # membrane : surfaces entre doigts (bord de fuite creusé), plus le dernier pan rattaché au flanc
        attache, _ = surf(MID("Ventre", 0.3) + V((sg * 5, 0, 0.75)), V((-sg, 0, 0)), MID("Ventre", 0.3) + V((sg * 1.1, 0, 0.75)))
        bords = [(tips[0], tips[1]), (tips[1], tips[2]), (tips[2], tips[3]), (tips[3], attache)]
        bm = bmesh.new()
        Nm = 6   # segments le long du bord
        Ar = 3   # anneaux du poignet vers le bord
        for k, (a, b) in enumerate(bords):
            mil = (a + b) / 2
            creux = 0.2 if k < 3 else 0.12
            bord = []
            for q in range(Nm + 1):
                t = q / Nm
                p = a.lerp(b, t)
                p = p + (W_ - mil).normalized() * (a - b).length * creux * 4 * t * (1 - t)
                bord.append(p)
            grille = [[W_.lerp(p, (r + 1) / Ar) for p in bord] for r in range(Ar)]
            for face_sg in (1, -1):
                off = V((0, 0, 0.025 * face_sg))
                vw = bm.verts.new(W_ + off)
                vs = [[bm.verts.new(p + off) for p in ligne] for ligne in grille]
                for j in range(Nm):
                    f = (vw, vs[0][j], vs[0][j + 1])
                    bm.faces.new(f if face_sg * sg > 0 else tuple(reversed(f)))
                    for r in range(Ar - 1):
                        quad = (vs[r][j], vs[r + 1][j], vs[r + 1][j + 1], vs[r][j + 1])
                        bm.faces.new(quad if face_sg * sg > 0 else tuple(reversed(quad)))
        o = obj_bm("Membrane" + c, bm)
        PIECES.append((o, "MEMBRANE_UV", permis))


# ================================================================ assemblage
def os_permis(sel):
    ax = ["Bassin", "Ventre", "Torse", "Cou1", "Cou2", "Tete", "Queue1", "Queue2", "Queue3", "Queue4", "Queue5"]
    if sel == "axe":
        return lambda co, t: ax
    if sel == "corps":
        def f(co, t):
            l = list(ax)
            # la tête (crâne, museau) ne suit que Tete / Cou2 : sinon le bas des joues suivrait la mâchoire
            if (co - TH).dot(tf) > -0.3 and co.z > TH.z - 1.2:
                return ["Tete", "Cou2"]
            cote = ".L" if co.x > 0 else ".R"
            if abs(co.x) > 0.35:
                l += [b + cote for b in ("Epaule", "AvantBras", "Main", "Cuisse", "Tibia", "Pied")]
            l.remove("Tete")
            return l
        return f
    return lambda co, t: sel


def uv_et_couleurs(o, couleur):
    me = o.data
    uv = me.uv_layers.new(name="UVMap")
    for poly in me.polygons:
        for j, li in enumerate(poly.loop_indices):
            vi = me.loops[li].vertex_index
            co, nrm = me.vertices[vi].co, me.vertices[vi].normal
            if couleur.startswith("GRAD"):
                v = 0.5 + 0.5 * nrm.z
                if couleur == "GRAD_BAS":
                    v = 0.1 + 0.25 * max(0.0, nrm.z)
                elif couleur == "GRAD_HAUT":
                    v = 0.8
                else:
                    rel = co - TH
                    if rel.dot(tf) > 1.05 and rel.dot(tu) < 0.15:  # museau crème
                        v = min(v, 0.14 + 0.3 * max(0.0, nrm.z))
                    if co.z < 1.1 and abs(co.x) > 0.45:            # pattes : pas de crème sous les pieds
                        v = max(v, 0.46)
                v = max(0.02, min(0.98, v))
                uv.data[li].uv = ((32 + 10 * math.cos(j * 2.1)) / TEX, v)
            elif couleur == "MEMBRANE_UV":
                cu = case_uv("MEMBRANE")
                uv.data[li].uv = (cu[0] + 0.03 * math.cos(j * 2.1), cu[1] + 0.03 * math.sin(j * 2.1))
            elif couleur == "NEON":
                uv.data[li].uv = (0.5 + 0.01 * math.cos(j * 2.1), 0.5 + 0.01 * math.sin(j * 2.1))
            else:
                cu = case_uv(couleur)
                uv.data[li].uv = (cu[0] + 0.03 * math.cos(j * 2.1), cu[1] + 0.03 * math.sin(j * 2.1))


def construire():
    L.reset()
    col, rug = textures()
    arm = L.armature("Squelette", OS)
    corps()
    tete()
    details()
    ailes()
    mat = bpy.data.materials.new("BraiseMalicieuse")
    mat.use_nodes = True
    b = next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    t = mat.node_tree.nodes.new("ShaderNodeTexImage")
    t.image = col
    mat.node_tree.links.new(t.outputs[0], b.inputs["Base Color"])
    tr = mat.node_tree.nodes.new("ShaderNodeTexImage")
    tr.image = rug
    tr.image.colorspace_settings.name = "Non-Color"
    mat.node_tree.links.new(tr.outputs[0], b.inputs["Roughness"])
    b.inputs["Specular IOR Level"].default_value = 0.35
    neonmat = bpy.data.materials.new("Neon")
    neonmat.use_nodes = True
    nb = next(n for n in neonmat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    nb.inputs["Base Color"].default_value = (1.0, 0.42, 0.06, 1)
    nb.inputs["Emission Color"].default_value = (1.0, 0.45, 0.08, 1)
    nb.inputs["Emission Strength"].default_value = 2.0
    corps_l, neon_l = [], []
    for o, couleur, permis in PIECES:
        if L.tri_count(o) == 0:
            continue
        uv_et_couleurs(o, couleur)
        o.data.materials.clear()
        o.data.materials.append(neonmat if couleur == "NEON" else mat)
        for p in o.data.polygons:
            p.use_smooth = True
        L.weight_by_segments(o, arm, os_permis(permis))
        (neon_l if couleur == "NEON" else corps_l).append(o)
    corps_o = L.join(corps_l, "Brindeflamme")
    neon_o = L.join(neon_l, "Brindeflamme_Neon")
    for o in (corps_o, neon_o):
        bm = bmesh.new()
        bm.from_mesh(o.data)
        bmesh.ops.triangulate(bm, faces=bm.faces)
        bm.to_mesh(o.data)
        bm.free()
        try:
            o.data.set_sharp_from_angle(angle=math.radians(70))
        except Exception:
            pass
    return arm, corps_o, neon_o


# ================================================================ pistes d'animation
def importer_famille():
    with bpy.data.libraries.load(FAMILLE_BLEND, link=False) as (src, dst):
        dst.actions = list(src.actions)
    return {a.name: a for a in dst.actions}


X_, Y_, Z_ = (1, 0, 0), (0, 1, 0), (0, 0, 1)
S, C = math.sin, math.cos


def ailes_pose(up=0.0, sweep=0.0, fore=0.0, fingers=0.0, spread=0.0, fold=0.0):
    p = {}
    for c, g in ((".L", 1), (".R", -1)):
        p["AileBras" + c] = [(Y_, -g * up), (Z_, g * sweep)]
        p["AileAvantBras" + c] = [(Y_, -g * fore), (Z_, -g * fold)]
        for i in range(4):
            p[f"Doigt{i + 1}{c}"] = [(Y_, -g * fingers), (Z_, g * (spread * (i - 1.5) + fold * (0.95 + 0.02 * i)))]
    return p


def fusion(*ds):
    out = {}
    for dd in ds:
        for k, v in dd.items():
            out[k] = v if k == "__root_loc" else out.get(k, []) + v
    return out


def queue(ph, amp, x=0.0, pas=0.75):
    return {f"Queue{i + 1}": [(Z_, amp * S(ph - i * pas)), (X_, x)] for i in range(5)}


REPLI = dict(up=28, sweep=78, fold=150, fingers=-8, spread=-1)   # ailes repliées de la famille


def pistes_refaites(arm):
    """Repos, Vol et Plane refaits pour ce modèle : le corps, la tête, la queue, les pattes ET les ailes bougent."""
    Pz = L.Poser(arm)
    acts = {}

    def piste(nom, fin, pas, fn):
        a = L.new_action(arm, nom)
        for i in range(0, fin + 1, pas):
            Pz.key(i, fn(i / fin * 2 * math.pi))
        L.cyclic_ease(a)
        acts[nom] = a
        return a

    # Repos (2 s) : respiration visible (poitrail qui gonfle), regard, ailes qui frémissent, queue qui balance
    def repos(ph):
        resp = S(ph)
        return fusion(
            ailes_pose(up=REPLI["up"] + 3 * S(ph * 2), sweep=REPLI["sweep"], fold=REPLI["fold"] - 6 * max(0, S(ph * 2)),
                       fingers=REPLI["fingers"], spread=REPLI["spread"]),
            {"Torse": [(X_, -2.5 * resp)], "Ventre": [(X_, 1.5 * resp)], "Bassin": [(X_, 0.6 * resp)],
             "Cou1": [(X_, 3 * resp), (Z_, 4 * S(ph))], "Cou2": [(X_, -2 * resp)],
             "Tete": [(X_, -2 * resp), (Z_, 10 * S(ph + 0.6)), (Y_, 5 * S(ph * 2))],
             "Machoire": [(X_, -2 * max(0, S(ph * 2 - 1)))]},
            queue(ph, 9, 3),
            {"Epaule.L": [(X_, 1.5 * resp)], "Epaule.R": [(X_, 1.5 * resp)], "Main.L": [(X_, 3 * max(0, S(ph * 2)))]},
            {"__root_loc": (0, 0, 0.04 * resp)})

    # Vol (1 s ; le jeu le joue à cadence 1,2 pour un Draconet) : battements amples, corps qui monte au coup bas,
    # tête qui compense, pattes pendantes qui balancent, queue en onde
    def vol(ph):
        bat = C(ph)
        return fusion(
            ailes_pose(up=55 * bat + 8, sweep=10 * S(ph), fore=28 * C(ph - 0.9), fingers=22 * C(ph - 1.5), spread=5),
            {"Torse": [(X_, -6 * S(ph))], "Ventre": [(X_, 3 * S(ph))], "Bassin": [(X_, 4 * S(ph - 0.5))],
             "Cou1": [(X_, 14 + 6 * S(ph))], "Cou2": [(X_, 2)], "Tete": [(X_, -18 - 7 * S(ph))]},
            queue(ph, 10, 5),
            {"Cuisse.L": [(X_, 40 + 10 * S(ph - 0.8))], "Cuisse.R": [(X_, 40 + 10 * S(ph - 0.8))],
             "Tibia.L": [(X_, 30 + 12 * S(ph - 1.4))], "Tibia.R": [(X_, 30 + 12 * S(ph - 1.4))],
             "Pied.L": [(X_, 35)], "Pied.R": [(X_, 35)],
             "Epaule.L": [(X_, 35 + 8 * S(ph - 0.8))], "Epaule.R": [(X_, 35 + 8 * S(ph - 0.8))],
             "AvantBras.L": [(X_, -60)], "AvantBras.R": [(X_, -60)], "Main.L": [(X_, 35)], "Main.R": [(X_, 35)]},
            {"__root_loc": (0, 0, 0.32 * S(ph))})

    # Plane (2 s) : ailes tendues qui ajustent, roulis doux du corps, tête qui regarde, queue gouvernail
    def plane(ph):
        roul = 8 * S(ph)
        return fusion(
            ailes_pose(up=12 + 5 * S(ph), fore=-4, fingers=6 + 4 * S(ph * 2), spread=3),
            {"AileBras.L": [(Y_, -4 * S(ph))], "AileBras.R": [(Y_, -4 * S(ph))],
             "Racine": [(Y_, roul)], "Torse": [(X_, -3 * S(ph * 2))],
             "Cou1": [(X_, 12), (Z_, -0.6 * roul)], "Tete": [(X_, -14), (Z_, 9 * S(ph + 0.8)), (Y_, -0.55 * roul)]},
            queue(ph, 7, 4),
            {"Queue1": [(Z_, -0.35 * roul)]},
            {"Cuisse.L": [(X_, 45)], "Cuisse.R": [(X_, 45)], "Tibia.L": [(X_, 35 + 6 * S(ph))], "Tibia.R": [(X_, 35 + 6 * S(ph + 1))],
             "Pied.L": [(X_, 35)], "Pied.R": [(X_, 35)], "Epaule.L": [(X_, 40)], "Epaule.R": [(X_, 40)],
             "AvantBras.L": [(X_, -65)], "AvantBras.R": [(X_, -65)], "Main.L": [(X_, 35)], "Main.R": [(X_, 35)]},
            {"__root_loc": (0, 0, 0.12 * S(ph))})

    piste("Repos", 48, 2, repos)
    piste("Vol", 24, 1, vol)
    piste("Plane", 48, 2, plane)
    return acts


def mesurer(arm, actions):
    G = {"ailes": ["AileBras.L", "AileAvantBras.L", "Doigt1.L", "Doigt3.L"],
         "pattes": ["Cuisse.L", "Tibia.L", "Epaule.L", "AvantBras.L", "Pied.L", "Main.L"],
         "tete": ["Tete", "Cou1", "Cou2", "Machoire"], "queue": ["Queue1", "Queue3", "Queue5"], "corps": ["Bassin", "Ventre", "Torse", "Racine"]}
    arm.animation_data_create()
    res = {}
    for nom, a in sorted(actions.items()):
        arm.animation_data.action = a
        if getattr(a, "slots", None) and len(a.slots):
            arm.animation_data.action_slot = a.slots[0]
        f0, f1 = map(int, a.frame_range)
        out = {}
        for g, bs in G.items():
            m = 0.0
            for b in bs:
                pb = arm.pose.bones[b]
                qs = []
                for f in range(f0, f1 + 1, 2):
                    bpy.context.scene.frame_set(f)
                    qs.append(pb.rotation_quaternion.copy())
                m = max(m, max(q1.rotation_difference(q2).angle for q1 in qs for q2 in qs))
            out[g] = round(math.degrees(m))
        locs = []
        for f in range(f0, f1 + 1, 2):
            bpy.context.scene.frame_set(f)
            locs.append(arm.pose.bones["Racine"].location.copy())
        out["deplacement_racine"] = round(max((a_ - b_).length for a_ in locs for b_ in locs), 2)
        out["duree_s"] = round((f1 - f0) / 24, 2)
        res[nom] = out
    arm.animation_data.action = None
    return res


def main():
    arm, corps_o, neon_o = construire()
    tri = {"Corps": L.tri_count(corps_o), "Neon": L.tri_count(neon_o)}
    vs = [corps_o.matrix_world @ v.co for v in corps_o.data.vertices]
    lo = [min(v[i] for v in vs) for i in range(3)]
    hi = [max(v[i] for v in vs) for i in range(3)]
    print("[braise] triangles", tri, "boite", [round(x, 2) for x in lo], [round(x, 2) for x in hi], "k_av", round(K_AV, 3), flush=True)
    # export FBX (sans animation : l'import Open Cloud ne garde pas les pistes)
    arm.name = "Os_Brindeflamme"
    L.export_fbx(os.path.join(OUT, "Brindeflamme_BraiseMalicieuse.fbx"), [arm, corps_o, neon_o], actions=False)
    # pistes : famille (toutes) + refaites
    fam = importer_famille()
    for a in fam.values():
        a.name = a.name + "_famille"
        a.use_fake_user = True
    refaites = pistes_refaites(arm)
    for a in refaites.values():
        a.use_fake_user = True
    toutes = {a.name: a for a in bpy.data.actions}
    mesures = mesurer(arm, toutes)
    arm.animation_data.action = refaites["Repos"]
    bpy.context.scene.render.fps = 24
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "Brindeflamme_BraiseMalicieuse.blend"))
    stats = {"triangles": tri, "total": tri["Corps"] + tri["Neon"], "os": len(arm.data.bones),
             "noms_os": [b.name for b in arm.data.bones], "boite_blender": [lo, hi],
             "longueur_max": round(max(h - l for h, l in zip(hi, lo)), 3), "pistes": mesures}
    json.dump(stats, open(os.path.join(OUT, "stats.json"), "w", encoding="utf-8"), indent=1, ensure_ascii=False)
    # fichier réduit aux pistes refaites, pour export_anims.py (.rbxmx)
    for a in list(bpy.data.actions):
        if a.name.endswith("_famille"):
            bpy.data.actions.remove(a)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "Anims_BraiseMalicieuse.blend"))
    print("[braise] fini", stats["total"], "triangles", flush=True)


main()
