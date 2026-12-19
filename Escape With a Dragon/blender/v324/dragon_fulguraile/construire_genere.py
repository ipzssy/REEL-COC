# GÉNÉRÉ par blender/scripts/v324_modeles.py à partir de dragon_depart_v2/scripts/construire.py : ne pas éditer.
# Fulguraile « Braise malicieuse » — version v2 « jeune héros » (PROPOSITION, PROVISOIRE).
# Repart de blender/dragon_depart_v1/scripts/construire.py (v1 conservée, non modifiée).
#
# Changements v2 : silhouette héroïque (poitrail, cou plus long, pattes solides), GRANDES ailes festonnées à nervures,
# écailles peintes dans la texture (plaques ventrales, écailles du dos plus foncées, carte normale), cornes balayées
# + cornes de joue, collerettes (oreilles) mobiles, yeux à iris peint, PAUPIÈRES articulées (clignement, joie,
# curiosité), gueule avec intérieur, langue et crocs. Squelette : les 37 os de la famille « Dragon_Quadrupede »
# (mêmes noms, mêmes directions, même hiérarchie) + 6 os AJOUTÉS, enfants de Tete :
#   Paupiere.L/.R (paupière haute ; le jeu la ferme : CFrame.Angles(0, 0, a.z / 100 * 1.8)),
#   PaupiereBas.L/.R (paupière basse, facultative : sourire des yeux), Oreille.L/.R (collerettes, facultatives).
#
# Usage (Blender en arrière-plan uniquement) :
#   blender -b -P construire.py -- <dossier_sortie>
# Sorties : Fulguraile.fbx, textures/BraiseMalicieuseV2_{Color,Roughness,Normal}.png,
#           Fulguraile.blend (toutes les pistes), Anims_Fulguraile.blend, stats.json
import sys, os, math, json
import bpy, bmesh
import numpy as np
from mathutils import Vector as V, Quaternion, Matrix
from mathutils.bvhtree import BVHTree

HERE = os.path.dirname(os.path.abspath(__file__))
PROJET = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, os.path.join(PROJET, "blender", "scripts"))
import lib_creature as L

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = os.path.abspath(argv[0] if argv else os.path.join(HERE, ".."))
os.makedirs(os.path.join(OUT, "textures"), exist_ok=True)
FAMILLE_BLEND = os.path.join(PROJET, "blender", "dragons_v3", "prototype", "Braisillon_Phase3_lot2.blend")
UP = V((0, 0, 1))
X1 = V((1, 0, 0))
NOM = "Fulguraile"

# ================================================================ squelette (directions de la famille, inchangées)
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
# proportions v2 « jeune héros » (longueurs d'os) : PROVISOIRE
K = {"Bassin": 0.82, "Ventre": 0.9, "Torse": 0.9, "Cou1": 0.66, "Cou2": 0.66, "Tete": 1.06, "Machoire": 0.98,
     "Queue1": 0.74, "Queue2": 0.74, "Queue3": 0.74, "Queue4": 0.74, "Queue5": 0.7,
     "AileBras": 1.12, "AileAvantBras": 1.12, "Doigt": 1.42}
JAMBE_AR = 0.84
SOL = 0.24


def d(n):
    h, t, _ = FAM[n]
    return V(t) - V(h)


def squelette():
    P = {}

    def pose(n, head, k):
        P[n] = (V(head), V(head) + d(n) * k)

    def lon(n):
        b = n.split(".")[0]
        return K.get(b, K["Doigt"] if b.startswith("Doigt") else 1.0)
    corps_k = 0.86
    hanche = (V(FAM["Cuisse.L"][0]) - V(FAM["Bassin"][0])) * corps_k
    chute_ar = (d("Cuisse.L") + d("Tibia.L") + d("Pied.L")).z * JAMBE_AR
    z0 = SOL - hanche.z - chute_ar
    pose("Racine", FAM["Racine"][0], 1.0)
    pose("Bassin", (0, 1.75, z0), lon("Bassin"))
    for n in ("Ventre", "Torse", "Cou1", "Cou2", "Tete"):
        pose(n, P[FAM[n][2]][1], lon(n))
    th = P["Tete"][0]
    pose("Machoire", th + (V(FAM["Machoire"][0]) - V(FAM["Tete"][0])) * K["Tete"], lon("Machoire"))
    pose("Queue1", P["Bassin"][0], lon("Queue1"))
    for i in range(2, 6):
        pose(f"Queue{i}", P[f"Queue{i - 1}"][1], lon(f"Queue{i}"))
    tor, bas = P["Torse"][0], P["Bassin"][0]
    ep = tor + (V(FAM["Epaule.L"][0]) - V(FAM["Torse"][0])) * corps_k + V((0.12, 0, 0))
    chute_av = (d("Epaule.L") + d("AvantBras.L") + d("Main.L")).z
    k_av = (SOL - ep.z) / chute_av
    pose("Epaule.L", ep, k_av)
    pose("AvantBras.L", P["Epaule.L"][1], k_av)
    pose("Main.L", P["AvantBras.L"][1], k_av)
    pose("Cuisse.L", bas + hanche + V((0.1, 0, 0)), JAMBE_AR)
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
OS_AJOUTES = []      # (nom, tête, queue, parent, axe Z local voulu) : paupières, collerettes
SELLE = H("Ventre")  # l'os d'assise du jeu (MountFx : DEFAULT_SEAT.bone = "Ventre")


def repere(dirv, haut=UP):
    f = V(dirv).normalized()
    s = f.cross(haut)
    if s.length < 1e-4:
        s = f.cross(V((1, 0, 0)))
    s.normalize()
    u = s.cross(f).normalized()
    return f, s, u


tf, ts, tu = repere(d("Tete"))
TH = H("Tete")


def tete_pt(av, cote, haut):
    return TH + tf * av + X1 * cote + tu * haut


# ================================================================ atlas 512 × 512 (pixels, y = 0 en bas)
TEX = 512
R_CORPS = (0, 128, 384, 512)          # x0, y0, x1, y1 : écailles peintes (rasterisation du maillage)
R_MEMB = (384, 128, 512, 512)         # 4 pans × 96 px
R_IRIS = (0, 0, 128, 128)
STRIPS = {  # Fulguraile : or, bleu électrique, cyan
    "CORNE": ["7A4E10", "C8962E", "EBC25A", "FFE49A", "FFF6D6"],
    "EPINE": ["0E2766", "1A56C0", "3FA8FF", "9FE6FF", "F4D26A"],
    "FLAMME": ["1A56C0", "3FA8FF", "8FE0FF", "E8FAFF"],
    "GRIFFE": ["F4E6B0", "F4D26A", "D9A93A", "7A4E10"],
    "PAUP_H": ["163C94", "1A56C0", "2479E0", "2070D8", "0A1430"],
    "PAUP_B": ["F2CF6A", "E0B040", "3FA0F0", "2479E0", "0A1A4A"],
    "COLLERETTE": ["163C94", "2479E0", "6FC8FF", "F4D26A"],
    "OS_AILE": ["0E2766", "163C94", "2470D0", "E0B040"],
}
STRIP_Y = {n: 64 + 8 * i for i, n in enumerate(STRIPS)}
CASES = ["BLANC", "SOMBRE", "GUEULE", "LANGUE", "DENT", "NARINE", "OR", "OS_AILE_F", "NEON", "CREME"]
COUL = {"BLANC": "F4F8FF", "SOMBRE": "060A18", "GUEULE": "2A1440", "LANGUE": "7A5AD0", "DENT": "FFF7E6",
        "NARINE": "0A1030", "OR": "F2C14E", "OS_AILE_F": "163C94", "NEON": "7FE6FF", "CREME": "F6E2A8"}
RUG = {"BLANC": 0.16, "SOMBRE": 0.3, "GUEULE": 0.45, "LANGUE": 0.35, "DENT": 0.3, "NARINE": 0.6, "OR": 0.32,
       "OS_AILE_F": 0.6, "NEON": 0.5, "CREME": 0.6}
RUG_STRIP = {"CORNE": 0.34, "EPINE": 0.45, "FLAMME": 0.5, "GRIFFE": 0.3, "PAUP_H": 0.55, "PAUP_B": 0.55,
             "COLLERETTE": 0.6, "OS_AILE": 0.55}


def hexc(h):
    return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])


def srgb_lin(c):
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def uv_strip(nom, t):
    t = max(0.0, min(1.0, t))
    return ((128 + 1.5 + t * 380) / TEX, (STRIP_Y[nom] + 4) / TEX)


def uv_case(nom, jit=0.0):
    i = CASES.index(nom)
    x0, y0 = 128 + (i % 12) * 32, (i // 12) * 32
    return ((x0 + 16 + jit) / TEX, (y0 + 16) / TEX)


def uv_memb(panneau, a, b):
    x0, y0, x1, y1 = R_MEMB
    return ((x0 + 4 + a * 120) / TEX, (y0 + panneau * 96 + 5 + b * 86) / TEX)


# ================================================================ pièces
PIECES = []  # (objet, type_uv, os_permis)


def nouveau_bm():
    bm = bmesh.new()
    bm.verts.layers.float.new("ta")
    bm.verts.layers.float.new("tb")
    return bm


def vtx(bm, co, ta=0.0, tb=0.0):
    v = bm.verts.new(co)
    v[bm.verts.layers.float["ta"]] = ta
    v[bm.verts.layers.float["tb"]] = tb
    return v


def obj_bm(nom, bm):
    me = bpy.data.meshes.new(nom)
    bm.to_mesh(me)
    bm.free()
    return L.link(bpy.data.objects.new(nom, me))


def ajoute(o, uvt, permis):
    PIECES.append((o, uvt, permis))
    return o


def tube(nom, pts, rayons, n=6, uvt=("STRIP", "OS_AILE"), permis=None, bout=True, plat=1.0, haut=UP):
    bm = nouveau_bm()
    pts = [V(p) for p in pts]
    anneaux = []
    ref = None
    for i, p in enumerate(pts):
        tg = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        if ref is None:
            f, s, u = repere(tg, haut)
        else:
            s = (ref - tg * ref.dot(tg)).normalized()
            u = s.cross(tg).normalized() * -1
        ref = s
        r = rayons[i]
        t = i / (len(pts) - 1) * (0.92 if bout else 1.0)
        ring = [vtx(bm, p + (s * math.cos(a) * r + u * math.sin(a) * r * plat), t)
                for a in [2 * math.pi * j / n for j in range(n)]]
        anneaux.append(ring)
    for a, b in zip(anneaux, anneaux[1:]):
        for j in range(n):
            bm.faces.new((a[j], a[(j + 1) % n], b[(j + 1) % n], b[j]))
    if bout:
        tip = vtx(bm, pts[-1] + (pts[-1] - pts[-2]).normalized() * rayons[-1] * 0.8, 1.0)
        for j in range(n):
            bm.faces.new((anneaux[-1][j], anneaux[-1][(j + 1) % n], tip))
    base = vtx(bm, pts[0] - (pts[1] - pts[0]).normalized() * rayons[0] * 0.3, 0.0)
    for j in range(n):
        bm.faces.new((anneaux[0][(j + 1) % n], anneaux[0][j], base))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return ajoute(obj_bm(nom, bm), uvt, permis)


def sphere(nom, c, r, uvt, permis, seg=10, anneaux=6, axes=None):
    bm = nouveau_bm()
    bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=anneaux, radius=1.0)
    for v in bm.verts:
        p = V(v.co)
        if axes:
            f, s, u, (rf, rs, ru) = axes
            p = f * p.y * rf + s * p.x * rs + u * p.z * ru
        else:
            p = p * r
        v.co = V(c) + p
    return ajoute(obj_bm(nom, bm), uvt, permis)


def lame(nom, a, b, larg, ep, uvt, permis, cote=V((1, 0, 0)), courbe=0.0, segs=3, ventre=0.0):
    """Lame / épine / flamme : losange épais de a (base) à b (pointe), courbée ; t (ta) de 0 à 1 vers la pointe."""
    a, b = V(a), V(b)
    f = (b - a)
    L_ = f.length
    f.normalize()
    s = (V(cote) - f * V(cote).dot(f)).normalized()
    u = f.cross(s).normalized()
    bm = nouveau_bm()
    ann = []
    for i in range(segs + 1):
        q = i / segs
        w = larg * (1 - q) ** 0.9 * (0.75 + 0.25 * math.sin(math.pi * q)) * (1 + ventre * math.sin(math.pi * q))
        c = a + f * L_ * q + u * courbe * L_ * q * q
        e = ep * (1 - q)
        ann.append([vtx(bm, c + s * w, q), vtx(bm, c + u * e, q), vtx(bm, c - s * w, q), vtx(bm, c - u * e, q)])
    for x, y in zip(ann, ann[1:]):
        for j in range(4):
            bm.faces.new((x[j], x[(j + 1) % 4], y[(j + 1) % 4], y[j]))
    bm.faces.new(list(reversed(ann[0])))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return ajoute(obj_bm(nom, bm), uvt, permis)


# ---------------------------------------------------------------- métaballes -> maillage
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
    return L.link(bpy.data.objects.new(nom, me))


def cap(a, b, r):
    a, b = V(a), V(b)
    q = V((1, 0, 0)).rotation_difference((b - a).normalized())
    return ("CAPSULE", (a + b) / 2, r, (b - a).length / 2, q)


def ell(c, r, sx, sy, sz, rot=None):
    return ("ELLIPSOID", V(c), r, (sx, sy, sz), rot)


def boule(c, r):
    return ("BALL", V(c), r, None, None)


def orient(dirv):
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


BVH = [None]


def surf(origine, direction, defaut=None, dmax=50.0):
    loc, nrm, _, _ = BVH[0].ray_cast(V(origine), V(direction).normalized(), dmax)
    if loc is None:
        return (V(defaut) if defaut is not None else V(origine)), V(direction).normalized() * -1
    return loc, nrm


def lisser(o, n=3, f=0.5):
    bm = bmesh.new()
    bm.from_mesh(o.data)
    for _ in range(n):
        bmesh.ops.smooth_vert(bm, verts=bm.verts, factor=f, use_axis_x=True, use_axis_y=True, use_axis_z=True)
    bm.to_mesh(o.data)
    bm.free()


def corps():
    E = []
    av = V((0, -1, 0))
    # tronc : bassin musclé, taille plus fine, POITRAIL marqué (jeune héros)
    E.append(ell(MID("Bassin", 0.45), 1.12, 1.05, 1.05, 0.95, orient(d("Bassin"))))
    E.append(ell(MID("Ventre", 0.5) - UP * 0.1, 1.2, 0.98, 1.12, 0.98, orient(d("Ventre"))))
    E.append(ell(MID("Torse", 0.2) - UP * 0.05, 1.3, 1.0, 1.05, 1.08, orient(d("Torse"))))
    E.append(ell(MID("Torse", 0.75) + av * 0.25 - UP * 0.25, 0.95, 1.05, 0.9, 1.05, orient(d("Torse"))))  # poitrail
    E.append(cap(H("Cou1") - UP * 0.1, T("Cou1"), 0.88))
    E.append(cap(H("Cou2"), T("Cou2") - tf * 0.1, 0.72))
    # tête : crâne, museau plus long, joues, arcades (sourcils), bosses des narines
    E.append(boule(tete_pt(0.5, 0, 0.18), 1.3))
    E.append(ell(tete_pt(1.55, 0, -0.12), 0.98, 1.25, 0.95, 0.72, orient(tf)))
    E.append(ell(tete_pt(2.3, 0, -0.05), 0.55, 1.0, 1.1, 0.8, orient(tf)))
    for sg in (-1, 1):
        E.append(boule(tete_pt(0.85, sg * 0.66, -0.35), 0.72))                  # joue
        E.append(ell(tete_pt(1.0, sg * 0.55, 0.78), 0.44, 1.35, 0.75, 0.45, orient(tf + V((sg * 0.35, 0, 0.1)))))  # arcade
        E.append(boule(tete_pt(2.45, sg * 0.28, 0.25), 0.26))                   # narine
    # queue longue et effilée
    rq = [0.82, 0.62, 0.46, 0.34, 0.22]
    for i in range(5):
        n = f"Queue{i + 1}"
        b = T(n) if i < 4 else H(n).lerp(T(n), 0.8)
        E.append(cap(H(n), b, rq[i]))
    # pattes solides : grosses cuisses, épaules musclées, pieds larges
    for c in (".L", ".R"):
        sg = 1 if c == ".L" else -1
        E.append(ell(MID("Cuisse" + c, 0.3) + X1 * sg * 0.05, 1.12, 0.85, 1.1, 1.2, orient(d("Cuisse.L"))))
        E.append(cap(H("Cuisse" + c), T("Cuisse" + c), 0.66))
        E.append(cap(H("Tibia" + c), T("Tibia" + c), 0.5))
        E.append(ell(MID("Pied" + c, 0.5) + UP * 0.04, 0.62, 1.0, 1.35, 0.58, orient(V((0, -1, 0)))))
        E.append(ell(MID("Epaule" + c, 0.15), 0.9, 0.95, 1.05, 1.15, orient(d("Epaule.L"))))
        E.append(cap(H("Epaule" + c), T("Epaule" + c), 0.56))
        E.append(cap(H("AvantBras" + c), T("AvantBras" + c), 0.46))
        E.append(ell(MID("Main" + c, 0.5) + UP * 0.04, 0.58, 1.0, 1.3, 0.58, orient(V((0, -1, 0)))))
    o = metaballs("CorpsMB", E, 0.1)
    decimer(o, 4300)
    lisser(o, 3, 0.5)
    ajoute(o, "CORPS", "corps")
    BVH[0] = BVHTree.FromObject(o, bpy.context.evaluated_depsgraph_get())
    # mâchoire inférieure (pièce séparée, os Machoire)
    mh, mt = H("Machoire"), T("Machoire")
    j = metaballs("MachoireMB", [ell(mh.lerp(mt, 0.5) - UP * 0.08, 0.82, 0.9, 1.3, 0.45, orient(mt - mh)),
                                 boule(mh.lerp(mt, 0.12) - UP * 0.05, 0.66)], 0.1)
    decimer(j, 360)
    lisser(j, 2, 0.5)
    ajoute(j, "CORPS", ["Machoire"])
    # intérieur de la gueule (visible gueule ouverte) et langue
    sphere("Gueule", mh.lerp(mt, 0.45) + UP * 0.12, 0, ("CASE", "GUEULE"), ["Tete"], 8, 5,
           axes=(tf, X1, UP, (1.05, 0.5, 0.2)))
    sphere("Langue", mh.lerp(mt, 0.45) + UP * 0.02, 0, ("CASE", "LANGUE"), ["Machoire"], 8, 4,
           axes=((mt - mh).normalized(), X1, UP, (0.75, 0.32, 0.08)))


# ---------------------------------------------------------------- yeux et paupières articulées
def paupiere(nom, c, g, u, h, sg, rin, rout, phi0, phi1, inclin, nphi, nbeta, bmax, strip, permis, bord_en_haut):
    """Coque sphérique épaisse autour de l'axe charnière h. phi mesuré de u (haut) vers g (regard).
    bord_en_haut : le bord libre (cils) est du côté phi0 (paupière basse) ; sinon du côté phi1 (paupière haute)."""
    bm = nouveau_bm()
    couches = []
    for R_ in (rout, rin):
        grille = []
        for i in range(nphi + 1):
            ligne = []
            for j in range(nbeta + 1):
                b = -bmax + 2 * bmax * j / nbeta
                q = i / nphi
                inner = -sg * math.sin(b)  # > 0 côté museau
                p0 = phi0 + (inclin * inner if bord_en_haut else 0.0)
                p1 = phi1 + (0.0 if bord_en_haut else inclin * inner)
                ph = p0 + (p1 - p0) * q
                rr = R_ * (1.0 + (0.045 if (q > 0.85 and not bord_en_haut) or (q < 0.15 and bord_en_haut) else 0.0)
                           * (1 if R_ == rout else 0))
                pt = c + (h * math.sin(b) + (u * math.cos(ph) + g * math.sin(ph)) * math.cos(b)) * rr
                t = (1 - q) if bord_en_haut else q
                ligne.append(vtx(bm, pt, t))
            grille.append(ligne)
        couches.append(grille)
    ext, intr = couches
    for i in range(nphi):
        for j in range(nbeta):
            bm.faces.new((ext[i][j], ext[i + 1][j], ext[i + 1][j + 1], ext[i][j + 1]))
            bm.faces.new((intr[i][j + 1], intr[i + 1][j + 1], intr[i + 1][j], intr[i][j]))
    for i in range(nphi):   # bords latéraux
        for j in (0, nbeta):
            bm.faces.new((ext[i][j], intr[i][j], intr[i + 1][j], ext[i + 1][j]))
    for i in (0, nphi):     # bords avant/arrière
        for j in range(nbeta):
            bm.faces.new((ext[i][j], ext[i][j + 1], intr[i][j + 1], intr[i][j]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return ajoute(obj_bm(nom, bm), ("STRIP", strip), permis)


def calotte(nom, c, g, h, u, R_, ang, nr, ns, uvt, permis):
    """Calotte sphérique (iris) autour de g, rayon R_, demi-angle ang."""
    bm = nouveau_bm()
    centre = vtx(bm, c + g * R_)
    anneaux = []
    for k in range(1, nr + 1):
        a = ang * k / nr
        anneaux.append([vtx(bm, c + (g * math.cos(a) + (h * math.cos(2 * math.pi * j / ns) + u * math.sin(2 * math.pi * j / ns)) * math.sin(a)) * R_)
                        for j in range(ns)])
    for j in range(ns):
        bm.faces.new((centre, anneaux[0][j], anneaux[0][(j + 1) % ns]))
    for a, b in zip(anneaux, anneaux[1:]):
        for j in range(ns):
            bm.faces.new((a[j], b[j], b[(j + 1) % ns], a[(j + 1) % ns]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return ajoute(obj_bm(nom, bm), uvt, permis)


YEUX = {}
CRANE = tete_pt(0.5, 0, 0.18)   # centre du crâne (origine des rayons « de l'intérieur »)


def tete():
    for sg, c in ((1, ".L"), (-1, ".R")):
        regard = (tf * 0.78 + X1 * sg * 0.6 + tu * 0.06).normalized()
        g = regard
        u = (tu - g * tu.dot(g)).normalized()
        h = u.cross(g).normalized()
        R = 0.47
        nid = tete_pt(0.98, sg * 0.6, 0.42)
        hit, _ = surf(nid + regard * 4, -regard, nid)
        centre = hit - regard * R * 0.58
        YEUX[c] = (centre, g, u, h, R)
        sphere("Oeil" + c, centre, R, ("CASE", "BLANC"), ["Tete"], 12, 8)
        IRIS_ANG = math.radians(42)
        calotte("Iris" + c, centre, g, h, u, R * 1.022, IRIS_ANG, 4, 16, "NEON", ["Tete"])   # Fulguraile : œil LUMINEUX
        sphere("Pupille" + c, centre + g * R * 1.03, 0, ("CASE", "SOMBRE"), ["Tete"], 8, 4, axes=(g, h, u, (0.018, 0.06, R * 0.62)))
        # paupière haute (os Paupiere) : ouverte, son bord couvre juste le haut de l'iris
        paupiere("PaupiereH" + c, centre, g, u, h, sg, R * 1.05, R * 1.1, math.radians(-100), math.radians(38),
                 math.radians(9), 6, 8, math.radians(78), "PAUP_H", ["Paupiere" + c], False)
        # paupière basse (os PaupiereBas) : bord qui affleure le bas de l'iris
        paupiere("PaupiereB" + c, centre, g, u, h, sg, R * 1.06, R * 1.11, math.radians(128), math.radians(215),
                 math.radians(-4), 3, 8, math.radians(74), "PAUP_B", ["PaupiereBas" + c], True)
        # os : tête au centre de l'œil, axe Z local = g × u  (Roblox CFrame.Angles(0,0,+a) <=> Blender Rz(-a) : ferme)
        OS_AJOUTES.append(("Paupiere" + c, centre, centre + u * 0.35, "Tete", g.cross(u)))
        OS_AJOUTES.append(("PaupiereBas" + c, centre, centre - u * 0.3, "Tete", g.cross(u)))
        # grandes cornes balayées vers l'arrière (base sur l'arrière du crâne)
        # rayon lancé de l'intérieur du crâne vers l'extérieur : la base touche toujours la peau
        dcorne = (-tf * 0.35 + X1 * sg * 0.5 + tu * 0.8).normalized()
        b, _ = surf(CRANE, dcorne, CRANE + dcorne * 1.2, 4.0)
        b = b - dcorne * 0.14
        arr = V((0, 1, 0))
        pts = [b, b + V((sg * 0.12, 0.3, 0.55)), b + V((sg * 0.25, 0.95, 0.95)), b + V((sg * 0.32, 1.75, 1.08)),
               b + V((sg * 0.34, 2.45, 0.98)), b + V((sg * 0.33, 2.95, 0.78))]
        pts = [b + (p - b) * 1.12 for p in pts]
        pts = [b + (p - b) * 0.98 for p in pts]
        dense = []
        for i_ in range(len(pts) - 1):
            for k_ in range(2):
                dense.append(pts[i_].lerp(pts[i_ + 1], k_ / 2))
        dense.append(pts[-1])
        prof = [0.33, 0.28, 0.22, 0.15, 0.085, 0.03]
        rr = []
        for i_ in range(len(dense)):
            x_ = i_ / (len(dense) - 1) * (len(prof) - 1)
            j_ = min(int(x_), len(prof) - 2)
            f_ = x_ - j_
            r_ = prof[j_] * (1 - f_) + prof[j_ + 1] * f_
            rr.append(r_ * (1.22 if (i_ % 2 == 0 and 0 < i_ < len(dense) - 2) else 1.0))   # anneaux sculptés
        tube("Corne" + c, dense, rr, 8, ("STRIP", "CORNE"), ["Tete"])
        # couronne : seconde corne dorée plus courte, dressée au-dessus de la grande
        b2 = dense[2]
        tube("Couronne" + c, [b2, b2 + V((sg * 0.28, 0.2, 0.5)), b2 + V((sg * 0.45, 0.6, 0.92)), b2 + V((sg * 0.5, 1.1, 1.1))],
             [0.17, 0.12, 0.07, 0.025], 6, ("STRIP", "CORNE"), ["Tete"])
        # petites cornes de joue (2 par côté), vers l'arrière
        for k, (av, ht, lg) in enumerate(((0.55, -0.35, 0.95), (0.25, -0.62, 0.7))):
            o_, on = surf(tete_pt(av, sg * 4, ht), V((-sg, 0, 0)), tete_pt(av, sg * 1.2, ht))
            o_ = o_ - V((sg * 0.12, 0, 0))
            tube(f"CorneJoue{k}" + c, [o_, o_ + V((sg * 0.25, 0.3 * lg, 0.06)), o_ + V((sg * 0.38, 0.85 * lg, 0.14))],
                 [0.15 * lg + 0.03, 0.09 * lg, 0.03], 6, ("STRIP", "CORNE"), ["Tete"])
        # narine et crocs
        n_, nn = surf(tete_pt(6, sg * 0.27, 0.22), -tf, tete_pt(2.6, sg * 0.27, 0.22))
        sphere("Narine" + c, n_ - nn * 0.035, 0, ("CASE", "NARINE"), ["Tete"], 6, 4, axes=(nn, X1, UP, (0.04, 0.075, 0.05)))
        cr, _ = surf(tete_pt(6, sg * 0.46, -0.5), -tf, tete_pt(2.1, sg * 0.46, -0.5))
        cr = cr - tf * 0.18
        lame("Croc" + c, cr + UP * 0.08, cr - UP * 0.3 + tf * 0.05, 0.075, 0.06, ("CASE", "DENT"), ["Tete"], tf)
        jb = H("Machoire").lerp(T("Machoire"), 0.78) + X1 * sg * 0.32 + UP * 0.05
        lame("CrocBas" + c, jb, jb + UP * 0.2 + tf * 0.02, 0.06, 0.05, ("CASE", "DENT"), ["Machoire"], tf)
        # collerette (os Oreille, facultatif) : éventail à 3 rayons + membrane festonnée
        base, _ = surf(tete_pt(0.05, sg * 4, 0.15), V((-sg, 0, 0)), tete_pt(0.05, sg * 1.2, 0.15))
        base = base - X1 * sg * 0.1
        dirs = [V((sg * 0.55, 0.6, 0.75)), V((sg * 0.75, 0.85, 0.2)), V((sg * 0.6, 0.85, -0.3))]
        lgs = [1.15, 1.25, 0.9]
        tips = [base + dd.normalized() * l for dd, l in zip(dirs, lgs)]
        OS_AJOUTES.append(("Oreille" + c, base, base + (tips[1] - base) * 0.6, "Tete", None))
        bm = nouveau_bm()
        for face_sg in (1, -1):
            nrm = (tips[0] - base).cross(tips[2] - base).normalized() * 0.03 * face_sg
            vb = vtx(bm, base + nrm, 0.0)
            ring = []
            for k in range(len(tips)):
                ring.append(vtx(bm, tips[k] + nrm, 1.0))
                if k < len(tips) - 1:
                    mid = (tips[k] + tips[k + 1]) / 2
                    mid = base + (mid - base) * 0.72
                    ring.append(vtx(bm, mid + nrm, 0.75))
            for k in range(len(ring) - 1):
                f = (vb, ring[k], ring[k + 1])
                bm.faces.new(f if face_sg * sg > 0 else tuple(reversed(f)))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        ajoute(obj_bm("Collerette" + c, bm), ("STRIP", "COLLERETTE"), ["Oreille" + c])
        for k, tp in enumerate(tips):
            tube(f"Rayon{k}" + c, [base, base.lerp(tp, 0.5), tp + (tp - base).normalized() * 0.12],
                 [0.07, 0.05, 0.02], 5, ("STRIP", "EPINE"), ["Oreille" + c])
    # petite corne de nez
    nz_, _ = surf(tete_pt(2.05, 0, -0.1), tu, tete_pt(2.05, 0, 0.5), 3.0)
    lame("CorneNez", nz_ - tu * 0.06, nz_ + tu * 0.32 + tf * -0.08, 0.13, 0.11, ("STRIP", "CORNE"), ["Tete"], X1, 0.1)
    # toupet de flammes (non lumineux) entre les cornes, couché vers l'arrière
    for k, (av, cote, L_) in enumerate(((0.75, 0.0, 0.85), (0.45, 0.22, 0.75), (0.45, -0.22, 0.75), (0.1, 0.0, 0.95))):
        dd_ = (tete_pt(av, cote, 1.5) - CRANE).normalized()
        a, _ = surf(CRANE, dd_, CRANE + dd_ * 1.2, 4.0)
        a = a - dd_ * 0.1
        b = a + (UP * 0.75 + V((0, 0.8, 0)) + V((cote * 0.8, 0, 0))).normalized() * L_
        lame(f"Toupet{k}", a, b, 0.24, 0.09, ("STRIP", "FLAMME"), ["Tete"], V((1, 0, 0)), 0.35)


# ---------------------------------------------------------------- épines dorsales, griffes, braise
def details():
    # Fulguraile : os « Selle » (point d'attache du cavalier) posé sur le dos, au-dessus de l'os Ventre
    ps_, _ = surf(SELLE + UP * 5, -UP, SELLE + UP * 0.5)
    OS_AJOUTES.append(("Selle", ps_, ps_ + UP * 0.6, "Ventre", None))
    # épines dorsales du cou au bout de la queue ; ZONE DE SELLE LIBRE autour de l'os Ventre (assise du jeu)
    chaine = [("Cou2", 0.75), ("Cou2", 0.3), ("Cou1", 0.65), ("Cou1", 0.2), ("Torse", 0.55),
              ("Bassin", 0.15), ("Queue1", 0.2), ("Queue1", 0.65), ("Queue2", 0.1), ("Queue2", 0.55), ("Queue3", 0.0),
              ("Queue3", 0.45), ("Queue3", 0.85), ("Queue4", 0.25), ("Queue4", 0.65), ("Queue5", 0.05), ("Queue5", 0.32)]
    for n, (b, q) in enumerate(chaine):
        p, nrm = surf(MID(b, q) + UP * 5, -UP, MID(b, q) + UP)
        if (p - SELLE).length < 1.25:
            continue
        k = {"Cou2": 0.7, "Cou1": 0.85, "Torse": 0.8, "Bassin": 1.0}.get(b, max(0.32, 1.05 - 0.14 * int(b[-1]) if b.startswith("Queue") else 1.0))
        if b.startswith("Queue"):
            k = max(0.3, 1.0 - 0.15 * (int(b[-1]) - 1) - 0.1 * q)
        h = 0.62 * k
        arriere = V((0, 1, 0))
        lame(f"Crete{n}", p - UP * 0.12, p + UP * h + arriere * h * 0.75, 0.3 * k + 0.04, 0.08,
             ("STRIP", "EPINE"), "axe", V((0, 1, 0)), -0.12, 2, ventre=0.25)
    # petites écailles-plaques plates de part et d'autre de la selle (bordure de selle naturelle)
    for sg in (-1, 1):
        for k, dy in enumerate((-0.9, 0.0, 0.9)):
            o = SELLE + V((sg * 0.5, dy, 3))
            p, nrm = surf(o, -UP, o - UP * 2)
            lame(f"Plaque{sg}{k}", p - nrm * 0.03, p + V((sg * 0.28, 0.32, 0.12)), 0.16, 0.04, ("STRIP", "EPINE"), "axe", nrm, 0.0, 2)
    # griffes dorées
    for c, sg in ((".L", 1), (".R", -1)):
        for b in ("Main", "Pied"):
            pied = MID(b + c, 0.5)
            for j in (-1, 0, 1):
                o = V((pied.x + j * 0.24, pied.y - 1.4, pied.z + 0.02))
                base, nrm = surf(o, V((0, 1, 0)), V((pied.x + j * 0.24, pied.y - 0.3, pied.z)), 1.5)
                base = base + V((0, 0.1, -0.03))
                lame(f"Griffe{b}{c}{j}", base, base + V((j * 0.07, -0.3, -0.11)), 0.09, 0.08, ("STRIP", "GRIFFE"), [b + c], UP, -0.25, 2)
    # Fulguraile : lame de queue dorée + éclairs LUMINEUX (maillage « Neon »)
    q5h, q5t = H("Queue5"), T("Queue5")
    bout = q5h.lerp(q5t, 0.72)
    lame("LameQueue", bout - V((0, 0.15, 0)), bout + V((0, 1.35, 0.2)), 0.5, 0.09, ("STRIP", "CORNE"), ["Queue5"], X1, 0.05, 3, ventre=0.35)
    for sgx in (1, -1):
        p0 = bout + V((sgx * 0.18, 0.05, 0.12))
        zig = [p0, p0 + V((sgx * 0.42, 0.45, 0.42)), p0 + V((sgx * 0.12, 0.85, 0.72)), p0 + V((sgx * 0.5, 1.35, 1.05))]
        for k in range(3):
            lame(f"Eclair{k}{'L' if sgx > 0 else 'R'}", zig[k], zig[k + 1] + (zig[k + 1] - zig[k]) * 0.12,
                 0.13 - 0.03 * k, 0.05, "NEON", ["Queue5"], UP, 0.0, 2)
    sphere("Etincelle", bout + V((0, 1.3, 0.22)), 0.16, "NEON", ["Queue5"], 6, 4)


# ---------------------------------------------------------------- GRANDES ailes : bras, 4 doigts, membrane festonnée
def ailes():
    for c, sg in ((".L", 1), (".R", -1)):
        permis = ["Torse", "AileBras" + c, "AileAvantBras" + c] + [f"Doigt{i}{c}" for i in range(1, 5)]
        S_, E_, W_ = H("AileBras" + c), T("AileBras" + c), T("AileAvantBras" + c)
        tips = [T(f"Doigt{i}{c}") for i in range(1, 5)]
        tube("AileBras" + c, [S_ + V((-sg * 0.25, 0, -0.15)), S_.lerp(E_, 0.5), E_, E_.lerp(W_, 0.5), W_],
             [0.34, 0.25, 0.21, 0.17, 0.15], 7, ("STRIP", "OS_AILE"), permis, bout=False)
        sphere("Coude" + c, E_, 0.21, ("STRIP", "OS_AILE"), permis, 7, 5)
        sphere("Poignet" + c, W_, 0.19, ("STRIP", "OS_AILE"), permis, 7, 5)
        lame("Pouce" + c, W_ + V((0, -0.1, 0.05)), W_ + V((sg * 0.12, -0.6, 0.3)), 0.1, 0.08, ("STRIP", "GRIFFE"), permis, UP, 0.25, 2)
        lame("Ergot" + c, E_ + V((0, 0.05, 0.1)), E_ + V((-sg * 0.1, 0.35, 0.38)), 0.08, 0.06, ("STRIP", "GRIFFE"), permis, UP, 0.0, 2)
        for i, t in enumerate(tips):
            tube(f"Doigt{i + 1}{c}", [W_, W_.lerp(t, 0.35), W_.lerp(t, 0.7), t], [0.12, 0.09, 0.065, 0.03], 5,
                 ("STRIP", "OS_AILE"), permis)
        attache, _ = surf(MID("Ventre", 0.15) + V((sg * 5, 0, 0.85)), V((-sg, 0, 0)), MID("Ventre", 0.15) + V((sg * 1.1, 0, 0.85)))
        bords = [(tips[0], tips[1]), (tips[1], tips[2]), (tips[2], tips[3]), (tips[3], attache)]
        bm = nouveau_bm()
        Nm, Ar = 7, 3
        ta_l = bm.verts.layers.float["ta"]
        for k, (a, b) in enumerate(bords):
            mil = (a + b) / 2
            creux = 0.24 if k < 3 else 0.14
            bord = []
            for q in range(Nm + 1):
                t = q / Nm
                p = a.lerp(b, t)
                p = p + (W_ - mil).normalized() * (a - b).length * creux * 4 * t * (1 - t)
                bord.append((p, t))
            for face_sg in (1, -1):
                off = V((0, 0, 0.022 * face_sg))
                vw = vtx(bm, W_ + off, 0.0, k + 0.5)
                vs = []
                for r in range(Ar):
                    rr = (r + 1) / Ar
                    ligne = []
                    for p, t in bord:
                        pt = W_.lerp(p, rr)
                        pt = pt - UP * 0.22 * math.sin(math.pi * t) * rr * (1 - 0.4 * rr)   # légère voilure
                        ligne.append(vtx(bm, pt + off, rr, k + min(0.999, max(0.0, t))))
                    vs.append(ligne)
                for j in range(Nm):
                    f = (vw, vs[0][j], vs[0][j + 1])
                    bm.faces.new(f if face_sg * sg > 0 else tuple(reversed(f)))
                    for r in range(Ar - 1):
                        quad = (vs[r][j], vs[r + 1][j], vs[r + 1][j + 1], vs[r][j + 1])
                        bm.faces.new(quad if face_sg * sg > 0 else tuple(reversed(quad)))
        ajoute(obj_bm("Membrane" + c, bm), "MEMB", permis)


# ================================================================ pondération, UV, texture peinte
def os_permis(sel):
    ax = ["Bassin", "Ventre", "Torse", "Cou1", "Cou2", "Tete", "Queue1", "Queue2", "Queue3", "Queue4", "Queue5"]
    if sel == "axe":
        return lambda co, t: [b for b in ax if b != "Tete"]
    if sel == "corps":
        def f(co, t):
            l = list(ax)
            if (co - TH).dot(tf) > -0.35 and co.z > TH.z - 1.25:
                return ["Tete", "Cou2"]
            cote = ".L" if co.x > 0 else ".R"
            if abs(co.x) > 0.35:
                l += [b + cote for b in ("Epaule", "AvantBras", "Main", "Cuisse", "Tibia", "Pied")]
            l.remove("Tete")
            return l
        return f
    return lambda co, t: sel


def uv_pieces(o, uvt):
    me = o.data
    uv = me.uv_layers.new(name="UVMap")
    ta = me.attributes.get("ta")
    tb = me.attributes.get("tb")
    TA = [x.value for x in ta.data] if ta else [0.0] * len(me.vertices)
    TB = [x.value for x in tb.data] if tb else [0.0] * len(me.vertices)
    for poly in me.polygons:
        for j, li in enumerate(poly.loop_indices):
            vi = me.loops[li].vertex_index
            co = me.vertices[vi].co
            if uvt == "CORPS":
                uv.data[li].uv = (0.0, 0.0)  # remplacé par le dépliage automatique
            elif uvt == "NEON":
                uv.data[li].uv = uv_case("NEON")
            elif uvt == "MEMB":
                k = int(TB[vi])
                uv.data[li].uv = uv_memb(min(3, k), TA[vi], TB[vi] - k)
            elif uvt[0] == "STRIP":
                uv.data[li].uv = uv_strip(uvt[1], TA[vi])
            elif uvt[0] == "CASE":
                uv.data[li].uv = uv_case(uvt[1], 3 * math.cos(j * 2.1))
            elif uvt[0] == "IRIS":
                _, c, g, h, u, r = uvt
                x, y = (co - c).dot(h) / r, (co - c).dot(u) / r
                uv.data[li].uv = ((64 + x * 60) / TEX, (64 + y * 60) / TEX)


# ---- géométrie de référence pour la peinture : polyligne de l'épine dorsale (bout de queue -> museau)
EPINE = [T("Queue5"), T("Queue4"), T("Queue3"), T("Queue2"), T("Queue1"), H("Bassin"), H("Ventre"), H("Torse"),
         H("Cou1"), H("Cou2"), H("Tete"), T("Tete")]


def epine_coord(Pp):
    """Abscisse le long de l'épine (0 = bout de queue) pour un tableau (N, 3)."""
    best = np.full(len(Pp), 1e9)
    s_out = np.zeros(len(Pp))
    acc = 0.0
    for a, b in zip(EPINE, EPINE[1:]):
        a, b = np.array(a), np.array(b)
        ab = b - a
        ll = np.linalg.norm(ab)
        t = np.clip(((Pp - a) @ ab) / (ll * ll), 0, 1)
        dd = np.linalg.norm(a + t[:, None] * ab - Pp, axis=1)
        m = dd < best
        best[m] = dd[m]
        s_out[m] = acc + t[m] * ll
        acc += ll
    return s_out, best


def hash3(c, k):
    v = np.sin(c[:, 0] * (127.1 + k * 13.7) + c[:, 1] * (311.7 + k * 7.1) + c[:, 2] * (74.7 + k * 3.3)) * 43758.5453
    return v - np.floor(v)


def voronoi(Pp, taille):
    q = Pp / taille[:, None]
    base = np.floor(q)
    f = q - base
    b1 = np.full(len(Pp), 9.0)
    b2 = np.full(len(Pp), 9.0)
    idh = np.zeros(len(Pp))
    vec = np.zeros_like(Pp)
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            for dz in (-1, 0, 1):
                off = np.array([dx, dy, dz], float)
                cell = base + off
                jit = np.stack([hash3(cell, 0), hash3(cell, 1), hash3(cell, 2)], 1)
                pt = off + 0.1 + 0.8 * jit
                dv = pt - f
                dist = np.linalg.norm(dv, axis=1)
                m1 = dist < b1
                m2 = (~m1) & (dist < b2)
                b2 = np.where(m1, b1, np.where(m2, dist, b2))
                idh = np.where(m1, hash3(cell, 5), idh)
                vec = np.where(m1[:, None], dv, vec)
                b1 = np.where(m1, dist, b1)
    return b1, b2, idh, vec


def lisse_np(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def degrade(t, stops):
    t = np.clip(t, 0, 1)
    out = np.zeros((len(t), 3))
    xs = [s[0] for s in stops]
    cs = [hexc(s[1]) for s in stops]
    for ch in range(3):
        out[:, ch] = np.interp(t, xs, [c[ch] for c in cs])
    return out


def rasteriser(obj, sel_faces):
    """Position et normale (repos) pour chaque pixel des îlots du corps."""
    me = obj.data
    me.calc_loop_triangles()
    uvl = me.uv_layers["UVMap"].data
    POS = np.zeros((TEX, TEX, 3))
    NRM = np.zeros((TEX, TEX, 3))
    MSK = np.zeros((TEX, TEX), bool)
    for lt in me.loop_triangles:
        if lt.polygon_index not in sel_faces:
            continue
        uvs = np.array([uvl[li].uv for li in lt.loops]) * TEX - 0.5
        cos = np.array([me.vertices[vi].co for vi in lt.vertices])
        nrs = np.array([me.vertices[vi].normal for vi in lt.vertices])
        x0, y0 = np.floor(uvs.min(0)).astype(int)
        x1, y1 = np.ceil(uvs.max(0)).astype(int)
        x0, y0, x1, y1 = max(x0, 0), max(y0, 0), min(x1, TEX - 1), min(y1, TEX - 1)
        if x1 < x0 or y1 < y0:
            continue
        xs, ys = np.meshgrid(np.arange(x0, x1 + 1), np.arange(y0, y1 + 1))
        (ax, ay), (bx, by), (cx, cy) = uvs
        den = (by - cy) * (ax - cx) + (cx - bx) * (ay - cy)
        if abs(den) < 1e-12:
            continue
        w0 = ((by - cy) * (xs - cx) + (cx - bx) * (ys - cy)) / den
        w1 = ((cy - ay) * (xs - cx) + (ax - cx) * (ys - cy)) / den
        w2 = 1 - w0 - w1
        m = (w0 >= -0.02) & (w1 >= -0.02) & (w2 >= -0.02)
        if not m.any():
            continue
        W = np.stack([w0[m], w1[m], w2[m]], 1)
        POS[ys[m], xs[m]] = W @ cos
        NRM[ys[m], xs[m]] = W @ nrs
        MSK[ys[m], xs[m]] = True
    return POS, NRM, MSK


def dilater(img, msk, n=6):
    img = img.copy()
    msk = msk.copy()
    for _ in range(n):
        acc = np.zeros_like(img)
        cnt = np.zeros(msk.shape)
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, -1), (1, -1), (-1, 1)):
            sh_m = np.roll(np.roll(msk, dy, 0), dx, 1)
            sh_i = np.roll(np.roll(img, dy, 0), dx, 1)
            acc[sh_m] += sh_i[sh_m]
            cnt[sh_m] += 1
        nouv = (~msk) & (cnt > 0)
        img[nouv] = acc[nouv] / cnt[nouv][..., None] if img.ndim == 3 else acc[nouv] / cnt[nouv]
        msk = msk | nouv
    return img, msk


GRAD = [(0.0, "FBE6A2"), (0.2, "F2CF6A"), (0.33, "E0B040"), (0.45, "3FA0F0"), (0.6, "2479E0"), (0.75, "1A56C0"),
        (0.88, "163C94"), (1.0, "0E2766")]


def peindre_corps(POS, NRM, MSK):
    idx = np.nonzero(MSK)
    Pp = POS[idx]
    Nn = NRM[idx]
    Nn = Nn / np.maximum(np.linalg.norm(Nn, axis=1, keepdims=True), 1e-6)
    nz = Nn[:, 2]
    s, dist_epine = epine_coord(Pp)
    rel = Pp - np.array(TH)
    av_tete = rel @ np.array(tf)
    tete = lisse_np(av_tete, -0.6, 0.0) * lisse_np(Pp[:, 2], TH.z - 1.4, TH.z - 0.8)
    patte = lisse_np(np.abs(Pp[:, 0]), 0.75, 1.05) * lisse_np(-Pp[:, 2], -2.3, -1.6)
    # ventre / gorge : direction « ventrale » qui pivote du bas (-Z) vers l'avant-bas pour le cou et le poitrail
    y = Pp[:, 1]
    cou = lisse_np(-y, -H("Torse").y + 0.2, -H("Cou1").y + 0.4)
    dirv = np.stack([np.zeros_like(y), -0.85 * cou, -(1 - cou) - 0.5 * cou], 1)
    dirv /= np.linalg.norm(dirv, axis=1, keepdims=True)
    ventral = np.einsum("ij,ij->i", Nn, dirv)
    plaques = lisse_np(ventral, 0.42, 0.62) * (1 - patte) * (1 - tete * 0.6)
    # dégradé de base (ventre crème -> flancs orange -> dos braise)
    t = 0.5 + 0.5 * nz
    t = np.where(plaques > 0.5, np.minimum(t, 0.2), t)
    museau = lisse_np(av_tete, 1.0, 1.5) * lisse_np(-(rel @ np.array(tu)), -0.1, 0.25)
    t = t * (1 - museau) + np.minimum(t, 0.18) * museau
    t = np.maximum(t, 0.48 * patte * lisse_np(-Pp[:, 2], -1.3, -0.6))
    base = degrade(t, GRAD)
    # écailles : voronoï 3D, plus grandes sur le dos, fines sur la tête et les pattes
    taille = 0.33 + 0.14 * lisse_np(nz, 0.35, 0.85) - 0.13 * tete - 0.1 * patte
    f1, f2, idh, vec = voronoi(Pp, taille)
    bordure = lisse_np(f2 - f1, 0.0, 0.16)         # 0 sur le joint, 1 au centre de l'écaille
    var = (idh - 0.5) * 0.08
    # ombre du chevauchement : l'écaille est plus sombre côté queue (+Y)
    recouvre = np.clip(-vec[:, 1] * 1.2, -0.5, 0.5)
    ecaille = base * (0.84 + 0.16 * bordure)[:, None] * (1 + var)[:, None] * (1 + 0.08 * recouvre)[:, None]
    dos = lisse_np(nz, 0.55, 0.95)
    joint_dos = hexc("071A48")
    ecaille = ecaille * (1 - (1 - bordure) * dos * 0.6)[:, None] + joint_dos * ((1 - bordure) * dos * 0.35)[:, None]
    # paillettes dorées sur les flancs (quelques écailles)
    paillette = ((idh > 0.93) & (nz > -0.2) & (nz < 0.55)).astype(float) * (1 - tete) * bordure
    ecaille = ecaille * (1 - 0.6 * paillette[:, None]) + hexc("F7BE48") * 0.6 * paillette[:, None]
    # plaques ventrales : bandes transversales le long de l'épine
    pas = 0.3
    fr = (s / pas) % 1.0
    joint_p = lisse_np(np.minimum(fr, 1 - fr), 0.0, 0.12)
    plaque_c = base * (0.82 + 0.18 * joint_p)[:, None] * (1 + 0.05 * np.sin(s * 9))[:, None]
    col = ecaille * (1 - plaques[:, None]) + plaque_c * plaques[:, None]
    # relief (carte de hauteur)
    doux = (0.3 + 0.7 * lisse_np(t, 0.3, 0.5)) * (1 - 0.45 * tete)
    bordure = 1 - (1 - bordure) * doux
    hgt = bordure * (0.55 + 0.45 * np.clip(0.5 + recouvre, 0, 1)) * (1 - plaques) + joint_p * (0.6 + 0.4 * np.sin(fr * math.pi)) * plaques
    rug = 0.7 - 0.18 * bordure * (1 - plaques) - 0.06 * plaques + 0.08 * (1 - bordure) * (1 - plaques)
    rug = rug - 0.1 * paillette
    C = np.zeros((TEX, TEX, 3))
    C[idx] = np.clip(col, 0, 1)
    Hh = np.zeros((TEX, TEX))
    Hh[idx] = hgt
    Rr = np.zeros((TEX, TEX))
    Rr[idx] = rug
    return C, Hh, Rr


def normale_depuis_hauteur(Hh, MSK, force=0.85):
    def dif(axis):
        a = np.roll(Hh, -1, axis)
        b = np.roll(Hh, 1, axis)
        ma = np.roll(MSK, -1, axis)
        mb = np.roll(MSK, 1, axis)
        g = np.where(ma & mb, (a - b) / 2, 0.0)
        return g
    gx, gy = dif(1), dif(0)
    n = np.stack([-gx * force, -gy * force, np.ones_like(Hh)], -1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    return n * 0.5 + 0.5


def peindre_atlas(C, Hh, Rr, MSK):
    col = np.zeros((TEX, TEX, 3)) + hexc("2060D0")
    rug = np.full((TEX, TEX), 0.7)
    # corps (îlots + marge)
    C2, m2 = dilater(C, MSK, 8)
    R2, _ = dilater(Rr, MSK, 8)
    NM = normale_depuis_hauteur(Hh, MSK)
    NM2, _ = dilater(NM, MSK, 8)
    nrm = np.zeros((TEX, TEX, 3)) + np.array([0.5, 0.5, 1.0])
    x0, y0, x1, y1 = R_CORPS
    reg = np.zeros((TEX, TEX), bool)
    reg[y0:y1, x0:x1] = True
    sel = m2 & reg
    col[sel], rug[sel], nrm[sel] = C2[sel], R2[sel], NM2[sel]
    # membrane : 4 pans (a = poignet -> bord, b = le long du bord)
    x0, y0, x1, y1 = R_MEMB
    for k in range(4):
        ys = np.arange(y0 + k * 96, y0 + k * 96 + 96)
        xs = np.arange(x0, x1)
        X, Y = np.meshgrid(xs, ys)
        a = np.clip((X - x0 - 4) / 120, 0, 1)
        b = np.clip((Y - y0 - k * 96 - 5) / 86, 0, 1)
        cm = degrade(a.ravel(), [(0.0, "0E2766"), (0.3, "1A56C0"), (0.62, "2E86F0"), (0.84, "5FB8FF"), (0.92, "A8E6FF"),
                                 (1.0, "E0B040")]).reshape(a.shape + (3,))
        pres_os = np.exp(-(np.minimum(b, 1 - b) / 0.08) ** 2)
        cm *= (1 - 0.22 * pres_os)[..., None]
        for vb in (0.34, 0.67):
            veine = np.exp(-((b - vb - 0.04 * np.sin(a * 6 + k)) / 0.022) ** 2) * lisse_np(1 - a, 0.05, 0.4)
            cm = cm * (1 - 0.6 * veine[..., None]) + hexc("F0C850") * 0.6 * veine[..., None]
        cell = 0.5 + 0.5 * np.sin(X * 0.9 + np.sin(Y * 0.7) * 2) * np.sin(Y * 0.8 + np.cos(X * 0.5))
        cm *= (0.95 + 0.05 * cell)[..., None]
        col[y0 + k * 96:y0 + k * 96 + 96, x0:x1] = cm
        rug[y0 + k * 96:y0 + k * 96 + 96, x0:x1] = 0.68
    # iris peint (dégradé radial, rayons, pupille ovale, reflets)
    X, Y = np.meshgrid(np.arange(128), np.arange(128))
    x, yv = (X + 0.5 - 64) / 60, (Y + 0.5 - 64) / 60
    r = np.sqrt(x * x + yv * yv)
    ang = np.arctan2(yv, x)
    ci = degrade(np.clip(r, 0, 1).ravel(), [(0.0, "D8FF9A"), (0.3, "9BEB6A"), (0.55, "2FC46E"), (0.8, "17985A"),
                                            (0.9, "0D5C3A"), (1.0, "082E1E")]).reshape(r.shape + (3,))
    ci *= (1 + 0.1 * np.sin(ang * 26 + np.sin(ang * 7) * 2) * lisse_np(r, 0.25, 0.5) * (1 - lisse_np(r, 0.85, 0.95)))[..., None]
    pup = 1 - lisse_np((x / 0.24) ** 2 + (yv / 0.46) ** 2, 0.85, 1.15)
    ci = ci * (1 - pup[..., None]) + hexc("150805") * pup[..., None]
    for (cx, cy, rr, k) in ((-0.34, 0.36, 0.2, 1.0), (0.3, -0.34, 0.08, 0.85)):
        hl = 1 - lisse_np(np.sqrt((x - cx) ** 2 + (yv - cy) ** 2), rr * 0.75, rr)
        ci = ci * (1 - k * hl[..., None]) + np.array([1.0, 1.0, 0.97]) * (k * hl[..., None])
    ci = np.where((r > 1.0)[..., None], hexc(COUL["BLANC"]), ci)
    col[0:128, 0:128] = ci
    rug[0:128, 0:128] = 0.1
    # dégradés (cornes, épines, flammes, griffes, paupières, collerette, os d'aile)
    xs = np.arange(128, 512)
    tt = np.clip((xs - 128 - 1.5) / 380, 0, 1)
    for nom, stops in STRIPS.items():
        st = [(i / (len(stops) - 1), c) for i, c in enumerate(stops)]
        if nom.startswith("PAUP"):
            st = [(0.0, stops[0]), (0.4, stops[1]), (0.75, stops[2]), (0.9, stops[3]), (0.97, stops[4]), (1.0, stops[4])]
        cs = degrade(tt, st)
        y = STRIP_Y[nom]
        col[y:y + 8, 128:512] = cs[None, :, :]
        rug[y:y + 8, 128:512] = RUG_STRIP[nom]
    for i, nom in enumerate(CASES):
        x0, y0 = 128 + (i % 12) * 32, (i // 12) * 32
        col[y0:y0 + 32, x0:x0 + 32] = hexc(COUL[nom])
        rug[y0:y0 + 32, x0:x0 + 32] = RUG[nom]
    return col, rug, nrm


def enregistrer(nom, arr, non_couleur):
    im = bpy.data.images.new(nom, TEX, TEX, alpha=False)
    if non_couleur:
        im.colorspace_settings.name = "Non-Color"
    a = arr if arr.ndim == 3 else np.repeat(arr[..., None], 3, -1)
    px = np.concatenate([a, np.ones((TEX, TEX, 1))], -1).astype(np.float32).ravel()
    im.pixels.foreach_set(px)
    im.filepath_raw = os.path.join(OUT, "textures", nom + ".png")
    im.file_format = "PNG"
    im.save()
    return im


# ================================================================ assemblage
def armature_complete():
    arm = L.armature("Squelette", OS + [(n, tuple(h), tuple(t), p, False) for n, h, t, p, _ in OS_AJOUTES])
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    for n, h, t, p, z in OS_AJOUTES:
        if z is not None:
            arm.data.edit_bones[n].align_roll(V(z))
    bpy.ops.object.mode_set(mode="OBJECT")
    return arm


def construire():
    L.reset()
    corps()
    tete()
    details()
    ailes()
    arm = armature_complete()
    corps_l, neon_l = [], []
    for o, uvt, permis in PIECES:
        if L.tri_count(o) == 0:
            continue
        uv_pieces(o, uvt)
        a = o.data.attributes.new("zone", "INT", "FACE")
        for p in o.data.polygons:
            a.data[p.index].value = 1 if uvt == "CORPS" else 0
            p.use_smooth = True
        L.weight_by_segments(o, arm, os_permis(permis))
        (neon_l if uvt == "NEON" else corps_l).append(o)
    corps_o = L.join(corps_l, "Fulguraile")
    neon_o = L.join(neon_l, "Fulguraile_Neon")
    for o in (corps_o, neon_o):
        bm = bmesh.new()
        bm.from_mesh(o.data)
        bmesh.ops.triangulate(bm, faces=bm.faces)
        bm.to_mesh(o.data)
        bm.free()
    # dépliage automatique des seules faces du corps et de la mâchoire, rangées dans la région écailles
    me = corps_o.data
    zone = [x.value for x in me.attributes["zone"].data]
    sel = {i for i, z in enumerate(zone) if z == 1}
    bpy.context.view_layer.objects.active = corps_o
    for o in bpy.context.view_layer.objects:
        o.select_set(o == corps_o)
    for p in me.polygons:
        p.select = p.index in sel
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.012, scale_to_bounds=False)
    bpy.ops.object.mode_set(mode="OBJECT")
    uvl = me.uv_layers["UVMap"].data
    x0, y0, x1, y1 = R_CORPS
    for p in me.polygons:
        if p.index in sel:
            for li in p.loop_indices:
                u, v = uvl[li].uv
                uvl[li].uv = ((x0 + 2 + u * (x1 - x0 - 4)) / TEX, (y0 + 2 + v * (y1 - y0 - 4)) / TEX)
    # peinture
    POS, NRM, MSK = rasteriser(corps_o, sel)
    C, Hh, Rr = peindre_corps(POS, NRM, MSK)
    col, rug, nrm = peindre_atlas(C, Hh, Rr, MSK)
    im_c = enregistrer(NOM + "_Color", srgb_lin(col) if False else col, False)
    im_r = enregistrer(NOM + "_Roughness", rug, True)
    im_n = enregistrer(NOM + "_Normal", nrm, True)
    for o in (corps_o, neon_o):
        try:
            o.data.set_sharp_from_angle(angle=math.radians(70))
        except Exception:
            pass
    mat = bpy.data.materials.new(NOM)
    mat.use_nodes = True
    nt = mat.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    for im, entree in ((im_c, "Base Color"), (im_r, "Roughness")):
        t = nt.nodes.new("ShaderNodeTexImage")
        t.image = im
        nt.links.new(t.outputs[0], b.inputs[entree])
    tn = nt.nodes.new("ShaderNodeTexImage")
    tn.image = im_n
    nm = nt.nodes.new("ShaderNodeNormalMap")
    nt.links.new(tn.outputs[0], nm.inputs["Color"])
    nt.links.new(nm.outputs[0], b.inputs["Normal"])
    b.inputs["Specular IOR Level"].default_value = 0.4
    corps_o.data.materials.clear()
    corps_o.data.materials.append(mat)
    neonmat = bpy.data.materials.new("Neon")
    neonmat.use_nodes = True
    nb = next(n for n in neonmat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    nb.inputs["Base Color"].default_value = (0.45, 0.88, 1.0, 1)
    nb.inputs["Emission Color"].default_value = (0.45, 0.88, 1.0, 1)
    nb.inputs["Emission Strength"].default_value = 2.0
    neon_o.data.materials.clear()
    neon_o.data.materials.append(neonmat)
    for o in (corps_o, neon_o):
        for nom in ("ta", "tb", "zone"):
            a = o.data.attributes.get(nom)
            if a:
                o.data.attributes.remove(a)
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
            if k == "__root_loc":
                out[k] = v
            elif k in ("__local", "__quat"):
                out[k] = {**out.get(k, {}), **v}
            else:
                out[k] = out.get(k, []) + v
    return out


def queue(ph, amp, x=0.0, pas=0.75):
    return {f"Queue{i + 1}": [(Z_, amp * S(ph - i * pas)), (X_, x)] for i in range(5)}


REPLI = dict(up=28, sweep=78, fold=150, fingers=-8, spread=-1)   # repli de la FAMILLE (éventail avec ces doigts)
# Repli v2 : directions visées (côté gauche, repère du dragon : X gauche, Y arrière, Z haut). Le bras part vers
# l'arrière le long du flanc, l'avant-bras revient vers l'avant (poignet à hauteur d'épaule, griffe du pouce en avant),
# les doigts se couchent contre le flanc vers la queue : l'aile se referme en cape, le DOS RESTE LIBRE pour la selle,
# rien ne traîne au sol.
REPLI_DIR = {"AileBras": (0.5, 0.82, -0.12), "AileAvantBras": (0.08, -0.92, 0.38), "Doigt1": (0.06, 0.96, -0.2),
             "Doigt2": (0.08, 0.94, -0.3), "Doigt3": (0.1, 0.9, -0.4), "Doigt4": (0.1, 0.82, -0.55)}
REPLI_Q = {}


def calcul_repli(arm):
    """Quaternions locaux du repli v2, résolus os par os (parent d'abord) dans le squelette au repos."""
    for pb in arm.pose.bones:
        pb.rotation_mode = "QUATERNION"
        pb.rotation_quaternion = Quaternion()
    for c, sg in ((".L", 1), (".R", -1)):
        for b in ("AileBras", "AileAvantBras", "Doigt1", "Doigt2", "Doigt3", "Doigt4"):
            bpy.context.view_layer.update()
            pb = arm.pose.bones[b + c]
            cur = (pb.tail - pb.head).normalized()
            dx, dy, dz = REPLI_DIR[b]
            tgt = V((dx * sg, dy, dz)).normalized()
            M = pb.matrix.copy()
            loc = M.translation.copy()
            Rm = cur.rotation_difference(tgt).to_matrix().to_4x4() @ M
            Rm.translation = loc
            pb.matrix = Rm
    bpy.context.view_layer.update()
    for c in (".L", ".R"):
        for b in ("AileBras", "AileAvantBras", "Doigt1", "Doigt2", "Doigt3", "Doigt4"):
            REPLI_Q[b + c] = arm.pose.bones[b + c].rotation_quaternion.copy()
    for pb in arm.pose.bones:
        pb.rotation_quaternion = Quaternion()
    bpy.context.view_layer.update()


def repli(w=1.0, souffle=0.0):
    """Ailes repliées v2 (poids w) ; souffle : léger frémissement du bras (degrés)."""
    out = {"__quat": {n: (q, w) for n, q in REPLI_Q.items()}}
    if souffle:
        out["AileBras.L"] = [(Y_, -souffle)]
        out["AileBras.R"] = [(Y_, souffle)]
    return out


def yeux_local(haut=0.0, bas=0.0, oreilles=0.0, oreille_g=None):
    """Rotations LOCALES (degrés autour de l'axe Z de l'os) : haut > 0 ferme la paupière haute (sens du jeu),
    bas > 0 remonte la paupière basse (sourire des yeux) ; oreilles > 0 redresse les collerettes."""
    loc = {}
    for c in (".L", ".R"):
        loc["Paupiere" + c] = [((0, 0, 1), -haut)]
        loc["PaupiereBas" + c] = [((0, 0, 1), bas)]
    og = oreilles if oreille_g is None else oreille_g
    return {"__local": loc, "Oreille.L": [(Y_, -og), (X_, -0.4 * og)], "Oreille.R": [(Y_, oreilles), (X_, -0.4 * oreilles)]}


class Poseur(L.Poser):
    def key(self, frame, pose):
        for pb in self.arm.pose.bones:
            q = Quaternion()
            for axis, deg in pose.get(pb.name, []):
                q = self.rot(pb.name, axis, deg) @ q
            for axis, deg in pose.get("__local", {}).get(pb.name, []):
                q = Quaternion(V(axis), math.radians(deg)) @ q
            if pb.name in pose.get("__quat", {}):
                qq, w = pose["__quat"][pb.name]
                q = q @ Quaternion().slerp(qq, w)
            pb.rotation_quaternion = q
            pb.keyframe_insert("rotation_quaternion", frame=frame)
        loc = pose.get("__root_loc")
        rb = self.arm.pose.bones["Racine"]
        rb.location = V(loc) if loc else V()
        rb.keyframe_insert("location", frame=frame)


def env(x, a, b):
    """0 avant a, 1 après b (lissé)."""
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


def lerpd(p, q, w):
    return {k: p.get(k, 0) * (1 - w) + q.get(k, 0) * w for k in set(p) | set(q)}


def pistes_refaites(arm):
    Pz = Poseur(arm)
    acts = {}

    def piste(nom, fin, pas, fn, boucle=True):
        a = L.new_action(arm, nom)
        for i in range(0, fin + 1, pas):
            Pz.key(i, fn(i / fin * 2 * math.pi) if boucle else fn(i))
        L.cyclic_ease(a)
        acts[nom] = a
        return a

    # Repos (2 s) : respiration du poitrail, regard fier, ailes qui frémissent, collerettes qui bougent
    def repos(ph):
        resp = S(ph)
        return fusion(
            repli(1.0, 3 * S(ph * 2)),
            {"Torse": [(X_, -2.5 * resp)], "Ventre": [(X_, 1.5 * resp)], "Bassin": [(X_, 0.6 * resp)],
             "Cou1": [(X_, 3 * resp), (Z_, 4 * S(ph))], "Cou2": [(X_, -2 * resp)],
             "Tete": [(X_, -2 * resp), (Z_, 9 * S(ph + 0.6)), (Y_, 4 * S(ph * 2))],
             "Machoire": [(X_, -2 * max(0, S(ph * 2 - 1)))]},
            queue(ph, 9, 3),
            yeux_local(oreilles=6 + 6 * S(ph * 2 + 1)),
            {"Epaule.L": [(X_, 1.5 * resp)], "Epaule.R": [(X_, 1.5 * resp)], "Main.L": [(X_, 3 * max(0, S(ph * 2)))]},
            {"__root_loc": (0, 0, 0.04 * resp)})

    # Vol (1 s) : battements PUISSANTS et amples, coup bas qui soulève le corps, pattes REPLIÉES sous le corps
    def vol(ph):
        bat = C(ph)
        return fusion(
            ailes_pose(up=62 * bat + 6, sweep=12 * S(ph), fore=30 * C(ph - 0.9), fingers=24 * C(ph - 1.5), spread=6),
            {"Torse": [(X_, -6 * S(ph))], "Ventre": [(X_, 3 * S(ph))], "Bassin": [(X_, 4 * S(ph - 0.5))],
             "Cou1": [(X_, 14 + 5 * S(ph))], "Cou2": [(X_, 2)], "Tete": [(X_, -17 - 6 * S(ph))]},
            queue(ph, 9, 4),
            yeux_local(haut=-6, oreilles=-30 + 6 * S(ph)),
            {"Cuisse.L": [(X_, 78)], "Cuisse.R": [(X_, 78)],
             "Tibia.L": [(X_, -40 + 4 * S(ph - 1.4))], "Tibia.R": [(X_, -40 + 4 * S(ph - 1.4))],
             "Pied.L": [(X_, 70)], "Pied.R": [(X_, 70)],
             "Epaule.L": [(X_, 62)], "Epaule.R": [(X_, 62)],
             "AvantBras.L": [(X_, -115)], "AvantBras.R": [(X_, -115)], "Main.L": [(X_, 60)], "Main.R": [(X_, 60)]},
            {"__root_loc": (0, 0, 0.36 * S(ph))})

    # Plane (2 s) : grandes ailes tendues qui ajustent, roulis doux, tête qui regarde, pattes repliées
    def plane(ph):
        roul = 8 * S(ph)
        return fusion(
            ailes_pose(up=10 + 4 * S(ph), fore=-4, fingers=6 + 4 * S(ph * 2), spread=4),
            {"AileBras.L": [(Y_, -4 * S(ph))], "AileBras.R": [(Y_, -4 * S(ph))],
             "Racine": [(Y_, roul)], "Torse": [(X_, -3 * S(ph * 2))],
             "Cou1": [(X_, 12), (Z_, -0.6 * roul)], "Tete": [(X_, -14), (Z_, 9 * S(ph + 0.8)), (Y_, -0.55 * roul)]},
            queue(ph, 7, 4),
            {"Queue1": [(Z_, -0.35 * roul)]},
            yeux_local(haut=-4, oreilles=-35),
            {"Cuisse.L": [(X_, 80)], "Cuisse.R": [(X_, 80)], "Tibia.L": [(X_, -38)], "Tibia.R": [(X_, -38)],
             "Pied.L": [(X_, 70)], "Pied.R": [(X_, 70)], "Epaule.L": [(X_, 64)], "Epaule.R": [(X_, 64)],
             "AvantBras.L": [(X_, -115)], "AvantBras.R": [(X_, -115)], "Main.L": [(X_, 60)], "Main.R": [(X_, 60)]},
            {"__root_loc": (0, 0, 0.12 * S(ph))})

    # Accueil (3 s, non bouclée) : première rencontre. Il s'accroupit, se redresse fièrement, OUVRE ses grandes ailes,
    # deux battements joyeux avec petit bond, tête penchée, yeux souriants, gueule ouverte, queue qui frétille, puis replie.
    def accueil(f):
        accr = env(f, 0, 10) * (1 - env(f, 12, 20))           # accroupi
        ouv = env(f, 14, 26) * (1 - env(f, 56, 70))           # ailes ouvertes
        joie = env(f, 16, 26) * (1 - env(f, 60, 72))
        bat = env(f, 28, 32) * (1 - env(f, 50, 56))
        ph = (f - 28) / 12 * 2 * math.pi
        bond = max(0.0, S(ph)) * bat
        bc = C(ph) * bat
        ailes = fusion(ailes_pose(up=ouv * (14 + 44 * bc), sweep=-8 * ouv, fore=ouv * 14 * bc, fingers=10 * ouv,
                                  spread=8 * ouv), repli(1 - ouv))
        return fusion(
            ailes,
            {"Racine": [(X_, -6 * accr + 8 * ouv - 5 * bond)], "Torse": [(X_, 6 * accr - 6 * ouv)],
             "Cou1": [(X_, 10 * accr - 12 * ouv)], "Cou2": [(X_, -4 * ouv)],
             "Tete": [(X_, -10 * accr + 6 * ouv), (Y_, 16 * joie * S(f / 72 * math.pi * 2.2)), (Z_, 6 * joie)],
             "Machoire": [(X_, -16 * joie)],
             "Cuisse.L": [(X_, 14 * accr)], "Cuisse.R": [(X_, 14 * accr)], "Tibia.L": [(X_, -18 * accr)],
             "Tibia.R": [(X_, -18 * accr)], "Epaule.L": [(X_, 10 * accr - 8 * ouv)], "Epaule.R": [(X_, 10 * accr - 8 * ouv)],
             "AvantBras.L": [(X_, -12 * accr)], "AvantBras.R": [(X_, -12 * accr)]},
            {f"Queue{i + 1}": [(Z_, 22 * joie * S(f / 6 - i * 0.7)), (X_, -6 * joie)] for i in range(5)},
            yeux_local(haut=14 * joie - 6 * ouv * (1 - joie), bas=42 * joie, oreilles=8 + 28 * joie),
            {"__root_loc": (0, 0, -0.35 * accr + 0.9 * bond)})

    # Eclosion (4 s, non bouclée) : roulé en boule dans la coquille -> se déplie -> RUGIT -> DÉPLOIE ses ailes -> pose fière
    def eclosion(f):
        roule = 1 - env(f, 12, 34)
        rug = env(f, 34, 42) * (1 - env(f, 62, 72))
        ouv = env(f, 44, 62)
        tremb = S(f * 2.3) * rug
        ail = fusion(ailes_pose(up=ouv * (34 + 6 * S(f / 6)), sweep=-10 * ouv, fore=-4 * ouv, fingers=14 * ouv, spread=10 * ouv),
                     repli(1 - ouv))
        return fusion(
            ail,
            {"Racine": [(X_, -8 * roule + 6 * rug)], "Torse": [(X_, 10 * roule - 8 * rug)],
             "Cou1": [(X_, 30 * roule - 20 * rug + 2 * tremb), (Z_, 25 * roule)], "Cou2": [(X_, 20 * roule - 10 * rug)],
             "Tete": [(X_, 25 * roule - 16 * rug), (Z_, 18 * roule), (Y_, 4 * tremb)],
             "Machoire": [(X_, -36 * rug)],
             "Cuisse.L": [(X_, 24 * roule)], "Cuisse.R": [(X_, 24 * roule)], "Tibia.L": [(X_, -30 * roule)],
             "Tibia.R": [(X_, -30 * roule)], "Epaule.L": [(X_, 20 * roule)], "Epaule.R": [(X_, 20 * roule)],
             "AvantBras.L": [(X_, -26 * roule)], "AvantBras.R": [(X_, -26 * roule)]},
            {f"Queue{i + 1}": [(Z_, -30 * roule + 10 * ouv * S(f / 8 - i * 0.7))] for i in range(5)},
            yeux_local(haut=60 * roule - 10 * rug, oreilles=-10 * roule + 35 * max(rug, ouv)),
            {"__root_loc": (0, 0, -0.55 * roule)})

    piste("Eclosion", 96, 2, eclosion, boucle=False)
    piste("Repos", 48, 2, repos)
    piste("Vol", 24, 1, vol)
    piste("Plane", 48, 2, plane)
    piste("Accueil", 72, 2, accueil, boucle=False)
    return acts


AILE = [b + c for c in (".L", ".R") for b in ("AileBras", "AileAvantBras", "Doigt1", "Doigt2", "Doigt3", "Doigt4")]


def adapter_famille(arm, fam):
    """Copie de chaque piste de la famille où le repli « éventail » des ailes est remplacé par le repli v2,
    en proportion du repliement de la famille (angle de AileAvantBras). Tout le reste est inchangé."""
    out = {}
    for act in sorted(fam.values(), key=lambda x: x.name):
        base = act.name[:-len("_famille")] if act.name.endswith("_famille") else act.name
        if base in ("Repos", "Vol", "Plane"):
            continue
        cb = {}
        for fc in act.fcurves:
            if fc.data_path.startswith('pose.bones["'):
                b = fc.data_path.split('"')[1]
                cb.setdefault(b, {}).setdefault(fc.data_path.rsplit(".", 1)[1], {})[fc.array_index] = fc
        f0, f1 = map(int, act.frame_range)
        na = L.new_action(arm, base)
        frames = list(range(f0, f1 + 1, 2))
        if frames[-1] != f1:
            frames.append(f1)
        for f in frames:
            def q_de(b):
                r = cb.get(b, {}).get("rotation_quaternion", {})
                return Quaternion([r[i].evaluate(f) if i in r else (1, 0, 0, 0)[i] for i in range(4)]).normalized()
            for c in (".L", ".R"):
                ang = math.degrees(q_de("AileAvantBras" + c).angle)
                w = max(0.0, min(1.0, (ang - 70) / 60))
                w = w * w * (3 - 2 * w)
                for b in ("AileBras", "AileAvantBras", "Doigt1", "Doigt2", "Doigt3", "Doigt4"):
                    pb = arm.pose.bones[b + c]
                    pb.rotation_quaternion = q_de(b + c).slerp(REPLI_Q[b + c], w)
                    pb.keyframe_insert("rotation_quaternion", frame=f - f0)
            for pb in arm.pose.bones:
                if pb.name in AILE:
                    continue
                pb.rotation_quaternion = q_de(pb.name)
                pb.keyframe_insert("rotation_quaternion", frame=f - f0)
            l = cb.get("Racine", {}).get("location", {})
            arm.pose.bones["Racine"].location = V([l[i].evaluate(f) if i in l else 0.0 for i in range(3)])
            arm.pose.bones["Racine"].keyframe_insert("location", frame=f - f0)
        out[base] = na
    return out


def mesurer(arm, actions):
    G = {"ailes": ["AileBras.L", "AileAvantBras.L", "Doigt1.L", "Doigt3.L"],
         "pattes": ["Cuisse.L", "Tibia.L", "Epaule.L", "AvantBras.L", "Pied.L", "Main.L"],
         "tete": ["Tete", "Cou1", "Cou2", "Machoire"], "queue": ["Queue1", "Queue3", "Queue5"],
         "corps": ["Bassin", "Ventre", "Torse", "Racine"], "paupieres": ["Paupiere.L", "PaupiereBas.L"]}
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


def selle(corps_o, maxdim):
    """Mesures d'assise (format de Shared/Config/Assises.luau : fractions de la plus grande dimension du corps)."""
    bvh = BVHTree.FromObject(corps_o, bpy.context.evaluated_depsgraph_get())
    haut, _, _, _ = bvh.ray_cast(SELLE + UP * 6, -UP, 20)
    cote, _, _, _ = bvh.ray_cast(SELLE + X1 * 6 - UP * 0.1, -X1, 20)   # à hauteur de l'os : vraie demi-largeur du tronc
    up = (haut.z - SELLE.z) if haut else 1.0
    large = cote.x if cote else 1.0
    return {"os": "Ventre", "dos_au_dessus_os": round(up, 3), "demi_largeur": round(large, 3),
            "up": round(up / maxdim, 4), "large": round(large / maxdim, 4)}


def main():
    arm, corps_o, neon_o = construire()
    tri = {"Corps": L.tri_count(corps_o), "Neon": L.tri_count(neon_o)}
    vs = [corps_o.matrix_world @ v.co for v in corps_o.data.vertices]
    lo = [min(v[i] for v in vs) for i in range(3)]
    hi = [max(v[i] for v in vs) for i in range(3)]
    maxdim = max(h - l for h, l in zip(hi, lo))
    print("[v2] triangles", tri, "boite", [round(x, 2) for x in lo], [round(x, 2) for x in hi], flush=True)
    arm.name = "Os_Fulguraile"
    L.export_fbx(os.path.join(OUT, "Fulguraile.fbx"), [arm, corps_o, neon_o], actions=False)
    fam = importer_famille()
    for a in fam.values():
        a.name = a.name + "_famille"
        a.use_fake_user = True
    calcul_repli(arm)
    refaites = pistes_refaites(arm)
    adaptees = adapter_famille(arm, fam)
    toutes = {a.name: a for a in bpy.data.actions}
    mesures = mesurer(arm, toutes)
    arm.animation_data.action = refaites["Repos"]
    bpy.context.scene.render.fps = 24
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "Fulguraile.blend"))
    envergure = (T("Doigt1.L").x - T("Doigt1.R").x)
    stats = {"triangles": tri, "total": tri["Corps"] + tri["Neon"], "os": len(arm.data.bones),
             "os_famille": 37, "os_v2": 6, "os_selle": "Selle", "os_ajoutes": [n for n, *_ in OS_AJOUTES],
             "noms_os": [b.name for b in arm.data.bones], "boite_blender": [lo, hi],
             "longueur_corps": round(hi[1] - lo[1], 3), "longueur_max": round(maxdim, 3),
             "envergure_ailes_ouvertes": round(envergure + 0.1, 3),
             "studs_par_unite_v1": round(9 / 10.955, 5),
             "assise": selle(corps_o, maxdim), "texture": {"taille": TEX, "cartes": ["Color", "Roughness", "Normal"]},
             "pistes_refaites": sorted(refaites), "pistes_famille_adaptees": sorted(adaptees),
             "pistes": mesures}
    json.dump(stats, open(os.path.join(OUT, "stats.json"), "w", encoding="utf-8"), indent=1, ensure_ascii=False)
    for a in list(bpy.data.actions):
        if a.name.endswith("_famille"):
            bpy.data.actions.remove(a)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "Anims_Fulguraile.blend"))
    print("[v2] fini", stats["total"], "triangles", "os", stats["os"], flush=True)


main()
