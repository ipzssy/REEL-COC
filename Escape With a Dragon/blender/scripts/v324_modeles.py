# -*- coding: utf-8 -*-
"""
V324 (2026-12-19) — deux modèles ORIGINAUX, construits entièrement par script Blender (aucun Tripo, aucun outil payant).

A) « Fulguraile » : dragon de départ exclusif RARE (PROPOSITION, nom à confirmer). Réutilise la construction du
   dragon de départ v2 (blender/dragon_depart_v2/scripts/construire.py, NON modifié) : même squelette quadrupède
   (37 os de la famille Dragon_Quadrupede + 6 os de v2, mêmes noms) + 1 os ajouté « Selle » (point d'attache du
   cavalier, enfant de Ventre). Nouvelle identité : écailles bleu électrique, ventre et accents dorés, cornes dorées
   annelées + couronne, membranes bleu nuit -> cyan à liseré doré, YEUX LUMINEUX (iris dans le maillage _Neon, pupille
   fendue sombre), lame de queue dorée + éclairs lumineux. Pistes : Repos, Vol, Plane, Accueil, ECLOSION (nouvelle :
   roulé en boule -> se déplie -> rugit -> déploie les ailes) + 19 pistes de la famille adaptées (Decollage,
   Atterrissage, Rugissement, ...).

B) « EntreeCrane » : entrée de base en crâne de dragon dont la gueule ouverte sert de porte, aux cotes de construction
   de la base V312 (unités = studs « bruts », réduits ensuite par EchelleBase 0,8 comme le reste de la base).
   Pièces séparées (= MeshPart distinctes) : Crane, Cornes, Dents, Yeux (néon), Runes (néon), Plaque (nom du
   propriétaire) + variantes de Renaissance à activer : Variante1_CornesOr, Variante2_Runes (néon),
   Variante3_Couronne, Variante3_Gemme (néon).

Blender en arrière-plan uniquement (aucune fenêtre) :
  blender.exe -b --factory-startup -P blender/scripts/v324_modeles.py -- --modele dragon
  blender.exe -b --factory-startup -P blender/scripts/v324_modeles.py -- --modele entree
  blender.exe -b --factory-startup -P blender/scripts/v324_modeles.py -- --modele rendus
  (puis : blender -b blender/v324/dragon_fulguraile/Anims_Fulguraile.blend -P blender/scripts/export_anims.py --
   blender/v324/dragon_fulguraile/anims)
"""
import bpy
import bmesh
import json
import math
import os
import random
import sys
from mathutils import Vector, Matrix

ICI = os.path.dirname(os.path.abspath(__file__))
PROJET = os.path.abspath(os.path.join(ICI, "..", ".."))
V324 = os.path.join(PROJET, "blender", "v324")
CAPT = os.path.join(PROJET, "CAPTURES", "v324", "blender")
argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OPT = {"modele": "dragon"}
for i in range(0, len(argv) - 1, 2):
    OPT[argv[i].lstrip("-")] = argv[i + 1]


# =====================================================================================================================
# A) DRAGON « FULGURAILE »
# =====================================================================================================================
CONSTRUIRE = os.path.join(PROJET, "blender", "dragon_depart_v2", "scripts", "construire.py")


def entre(src, debut, fin, nouveau):
    """Remplace le texte de `debut` (inclus) jusqu'à `fin` (exclu)."""
    a = src.index(debut)
    b = src.index(fin, a)
    return src[:a] + nouveau + src[b:]


def remplace(src, ancien, nouveau):
    assert ancien in src, "motif introuvable : " + ancien[:60]
    return src.replace(ancien, nouveau)


STRIPS_F = '''STRIPS = {  # Fulguraile : or, bleu électrique, cyan
    "CORNE": ["7A4E10", "C8962E", "EBC25A", "FFE49A", "FFF6D6"],
    "EPINE": ["0E2766", "1A56C0", "3FA8FF", "9FE6FF", "F4D26A"],
    "FLAMME": ["1A56C0", "3FA8FF", "8FE0FF", "E8FAFF"],
    "GRIFFE": ["F4E6B0", "F4D26A", "D9A93A", "7A4E10"],
    "PAUP_H": ["163C94", "1A56C0", "2479E0", "2070D8", "0A1430"],
    "PAUP_B": ["F2CF6A", "E0B040", "3FA0F0", "2479E0", "0A1A4A"],
    "COLLERETTE": ["163C94", "2479E0", "6FC8FF", "F4D26A"],
    "OS_AILE": ["0E2766", "163C94", "2470D0", "E0B040"],
}
'''
COUL_F = '''COUL = {"BLANC": "F4F8FF", "SOMBRE": "060A18", "GUEULE": "2A1440", "LANGUE": "7A5AD0", "DENT": "FFF7E6",
        "NARINE": "0A1030", "OR": "F2C14E", "OS_AILE_F": "163C94", "NEON": "7FE6FF", "CREME": "F6E2A8"}
'''
GRAD_F = '''GRAD = [(0.0, "FBE6A2"), (0.2, "F2CF6A"), (0.33, "E0B040"), (0.45, "3FA0F0"), (0.6, "2479E0"), (0.75, "1A56C0"),
        (0.88, "163C94"), (1.0, "0E2766")]'''

CORNES_F = '''        pts = [b + (p - b) * 0.98 for p in pts]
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
'''

PUPILLE_F = '''        calotte("Iris" + c, centre, g, h, u, R * 1.022, IRIS_ANG, 4, 16, "NEON", ["Tete"])   # Fulguraile : œil LUMINEUX
        sphere("Pupille" + c, centre + g * R * 1.03, 0, ("CASE", "SOMBRE"), ["Tete"], 8, 4, axes=(g, h, u, (0.018, 0.06, R * 0.62)))
'''

QUEUE_F = '''    # Fulguraile : lame de queue dorée + éclairs LUMINEUX (maillage « Neon »)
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
'''

SELLE_F = '''def details():
    # Fulguraile : os « Selle » (point d'attache du cavalier) posé sur le dos, au-dessus de l'os Ventre
    ps_, _ = surf(SELLE + UP * 5, -UP, SELLE + UP * 0.5)
    OS_AJOUTES.append(("Selle", ps_, ps_ + UP * 0.6, "Ventre", None))
'''

ECLOSION_F = '''    # Eclosion (4 s, non bouclée) : roulé en boule dans la coquille -> se déplie -> RUGIT -> DÉPLOIE ses ailes -> pose fière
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
'''


def dragon():
    src = open(CONSTRUIRE, encoding="utf-8").read()
    src = remplace(src, 'NOM = "BraiseMalicieuseV2"', 'NOM = "Fulguraile"')
    src = entre(src, "STRIPS = {", "STRIP_Y =", STRIPS_F)
    src = entre(src, "COUL = {", "RUG = {", COUL_F)
    src = entre(src, "GRAD = [", "\n\n\ndef peindre_corps", GRAD_F)
    src = remplace(src, 'joint_dos = hexc("5A1609")', 'joint_dos = hexc("071A48")')
    src = remplace(src, 'col = np.zeros((TEX, TEX, 3)) + hexc("E07030")', 'col = np.zeros((TEX, TEX, 3)) + hexc("2060D0")')
    src = remplace(src, '[(0.0, "C8501C"), (0.3, "F08C30"), (0.62, "F7B04A"), (0.84, "F6BE5C"), (0.9, "E3782C"),\n'
                        '                                 (1.0, "B33A16")]',
                   '[(0.0, "0E2766"), (0.3, "1A56C0"), (0.62, "2E86F0"), (0.84, "5FB8FF"), (0.92, "A8E6FF"),\n'
                   '                                 (1.0, "E0B040")]')
    src = remplace(src, 'cm = cm * (1 - 0.3 * veine[..., None]) + hexc("B8441A") * 0.3 * veine[..., None]',
                   'cm = cm * (1 - 0.6 * veine[..., None]) + hexc("F0C850") * 0.6 * veine[..., None]')
    src = remplace(src, '        tube("Corne" + c, pts, [0.34, 0.29, 0.22, 0.15, 0.085, 0.03], 8, ("STRIP", "CORNE"), ["Tete"])\n',
                   CORNES_F)
    src = remplace(src, '        calotte("Iris" + c, centre, g, h, u, R * 1.022, IRIS_ANG, 4, 16, ("IRIS", centre, g, h, u, R * 1.022 * math.sin(IRIS_ANG)), ["Tete"])\n',
                   PUPILLE_F)
    src = entre(src, "    # braise de queue", "\n\n# ----------------------------------------------------------------"
                                             " GRANDES ailes", QUEUE_F)
    src = remplace(src, "def details():\n", SELLE_F)
    src = remplace(src, '    piste("Repos", 48, 2, repos)\n', ECLOSION_F)
    src = remplace(src, 'nb.inputs["Base Color"].default_value = (1.0, 0.42, 0.06, 1)',
                   'nb.inputs["Base Color"].default_value = (0.45, 0.88, 1.0, 1)')
    src = remplace(src, 'nb.inputs["Emission Color"].default_value = (1.0, 0.45, 0.08, 1)',
                   'nb.inputs["Emission Color"].default_value = (0.45, 0.88, 1.0, 1)')
    src = src.replace("Anims_BraiseMalicieuseV2", "Anims_Fulguraile")
    src = src.replace("Brindeflamme_BraiseMalicieuseV2", "Fulguraile")
    src = src.replace("Brindeflamme", "Fulguraile")
    src = src.replace('"os_famille": 37,', '"os_famille": 37, "os_v2": 6, "os_selle": "Selle",')
    sortie = os.path.join(V324, "dragon_fulguraile")
    os.makedirs(sortie, exist_ok=True)
    open(os.path.join(sortie, "construire_genere.py"), "w", encoding="utf-8").write(
        "# GÉNÉRÉ par blender/scripts/v324_modeles.py à partir de dragon_depart_v2/scripts/construire.py : ne pas éditer.\n" + src)
    sys.argv = [sys.argv[0], "--", sortie]
    exec(compile(src, CONSTRUIRE, "exec"), {"__file__": CONSTRUIRE, "__name__": "__main__"})


# =====================================================================================================================
# B) ENTRÉE EN CRÂNE DE DRAGON
# =====================================================================================================================
# Repère : 1 unité = 1 stud BRUT de la base V312 (réduit par EchelleBase 0,8 en jeu). Origine = sol, au centre de
# l'ouverture actuelle de la porte (axe du rempart avant, z local = -M). -Y = dehors (vers la place), +Z = haut.
# Porte actuelle (WorldBuilder.buildBaseV312) : ouverture 18 × 10,1 (PORTE = 9, dessous du linteau à 10,1), piliers à
# ±10,8, emprise ±13,3. Le crâne garde l'emprise au sol (±14,5) et laisse un passage PLUS haut que l'actuel.
# Gueule = ARCHE elliptique : demi-largeur 10,5 au sol, hauteur 11 au centre (porte actuelle : rectangle 18 × 10,1).
PASSAGE = {"demi_largeur": 10.5, "hauteur": 11.0, "y": (-16.5, 9.0), "seuil": 1.0}


def dans_arche(x, y, z, marge=0.0):
    a, h = PASSAGE["demi_largeur"] - marge, PASSAGE["hauteur"] - marge
    return (PASSAGE["y"][0] < y < PASSAGE["y"][1] and z > PASSAGE["seuil"] and abs(x) < a
            and (x / a) ** 2 + (z / h) ** 2 < 1.0)


def hauteur_arche(x):
    a, h = PASSAGE["demi_largeur"], PASSAGE["hauteur"]
    return h * math.sqrt(max(0.0, 1 - (x / a) ** 2))


def vider():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def mat(nom, c, rough=0.8, em=None, metal=0.0):
    m = bpy.data.materials.new(nom)
    m.use_nodes = True
    p = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    p.inputs["Base Color"].default_value = (*c, 1)
    p.inputs["Roughness"].default_value = rough
    p.inputs["Metallic"].default_value = metal
    if em:
        p.inputs["Emission Color"].default_value = (*em, 1)
        p.inputs["Emission Strength"].default_value = 6.0
    return m


def ell(nom, c, r, rot=(0, 0, 0), seg=40):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=seg // 2, location=c, rotation=rot)
    o = bpy.context.active_object
    o.name = nom
    o.scale = r
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    return o


def capsule(nom, a, b, r, seg=24):
    a, b = Vector(a), Vector(b)
    d = b - a
    bpy.ops.mesh.primitive_cylinder_add(vertices=seg, radius=r, depth=d.length, location=(a + b) / 2)
    o = bpy.context.active_object
    o.rotation_mode = "QUATERNION"
    o.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(d.normalized())
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    morceaux = [o, ell(nom + "A", a, (r, r, r), seg=seg), ell(nom + "B", b, (r, r, r), seg=seg)]
    return morceaux


def cone(nom, base, pointe, r, seg=10, r2=0.0):
    b, p = Vector(base), Vector(pointe)
    d = p - b
    bpy.ops.mesh.primitive_cone_add(vertices=seg, radius1=r, radius2=r2, depth=d.length, location=(b + p) / 2)
    o = bpy.context.active_object
    o.name = nom
    o.rotation_mode = "QUATERNION"
    o.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(d.normalized())
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    return o


def corne(nom, points, r0, bevel_res=4):
    cu = bpy.data.curves.new(nom, "CURVE")
    cu.dimensions = "3D"
    cu.bevel_depth = r0
    cu.bevel_resolution = bevel_res
    cu.resolution_u = 10
    cu.use_fill_caps = True
    sp = cu.splines.new("POLY")
    pts = lisse_poly(points, 6)
    sp.points.add(len(pts) - 1)
    for k, pt in enumerate(pts):
        sp.points[k].co = (*pt, 1)
        sp.points[k].radius = max(0.03, 1.0 - k / (len(pts) - 1)) ** 0.85
    o = bpy.data.objects.new(nom, cu)
    bpy.context.collection.objects.link(o)
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = o
    o.select_set(True)
    bpy.ops.object.convert(target="MESH")
    return bpy.context.active_object, pts


def lisse_poly(points, n):
    """Catmull-Rom : polyligne lisse passant par les points (même courbe pour la corne et ses gaines dorées)."""
    P = [Vector(p) for p in points]
    P = [P[0] * 2 - P[1]] + P + [P[-1] * 2 - P[-2]]
    out = []
    for i in range(1, len(P) - 2):
        p0, p1, p2, p3 = P[i - 1], P[i], P[i + 1], P[i + 2]
        for k in range(n):
            t = k / n
            out.append(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t
                              + (-p0 + 3 * p1 - 3 * p2 + p3) * t * t * t))
    out.append(P[-2])
    return out


def joindre(nom, objets):
    objets = [o for o in objets if o is not None]
    bpy.ops.object.select_all(action="DESELECT")
    for o in objets:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objets[0]
    if len(objets) > 1:
        bpy.ops.object.join()
    o = bpy.context.active_object
    o.name = nom
    o.data.name = nom
    return o


def remailler(o, voxel, adoucir=4):
    m = o.modifiers.new("Remesh", "REMESH")
    m.mode = "VOXEL"
    m.voxel_size = voxel
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.modifier_apply(modifier="Remesh")
    if adoucir:
        s = o.modifiers.new("Lisse", "SMOOTH")
        s.factor = 0.6
        s.iterations = adoucir
        bpy.ops.object.modifier_apply(modifier="Lisse")


def ecailles(o, force, taille):
    t = bpy.data.textures.new(o.name + "_Ecailles", "VORONOI")
    t.distance_metric = "DISTANCE"
    t.color_mode = "INTENSITY"
    t.noise_scale = taille
    d = o.modifiers.new("Ecailles", "DISPLACE")
    d.texture = t
    d.texture_coords = "LOCAL"
    d.strength = force
    d.mid_level = 0.5
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.modifier_apply(modifier="Ecailles")


def soustraire(o, outils):
    for t in outils:
        b = o.modifiers.new("Diff", "BOOLEAN")
        b.operation = "DIFFERENCE"
        b.object = t
        b.solver = "EXACT"
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.modifier_apply(modifier="Diff")
        bpy.data.objects.remove(t, do_unlink=True)


def tris(o):
    return sum(len(p.vertices) - 2 for p in o.data.polygons)


def alleger(o, cible):
    n = tris(o)
    if n > cible:
        d = o.modifiers.new("Allege", "DECIMATE")
        d.ratio = cible / n
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.modifier_apply(modifier="Allege")
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bm.to_mesh(o.data)
    bm.free()
    for p in o.data.polygons:
        p.use_smooth = True
    try:
        o.data.set_sharp_from_angle(angle=math.radians(50))
    except Exception:
        pass
    return tris(o)


def boite(bm, c, ax, ay, az, sx, sy, sz):
    """Pavé orienté (axes ax, ay, az, demi-tailles sx, sy, sz) ajouté à un bmesh."""
    vs = []
    for i in (-1, 1):
        for j in (-1, 1):
            for k in (-1, 1):
                vs.append(bm.verts.new(c + ax * sx * i + ay * sy * j + az * sz * k))
    f = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    for q in f:
        bm.faces.new([vs[i] for i in q])


# Glyphes originaux (traits dans le plan : x à droite, y en haut, unités de la taille du glyphe)
# Lot 24 (F464) : les signes 5 et 7 avaient une hampe et deux bras levés, rune reprise par des groupes extrémistes. Leurs deux
# bras sont du même côté ; les maillages déjà importés sont repris par tools/studio/install_signes_crane.luau.
GLYPHES = [
    [((0, -1), (0, 1)), ((0, 0.5), (0.6, 1)), ((0, 0), (0.6, 0.5))],
    [((0, -1), (0, 1)), ((-0.6, 0.4), (0.6, -0.2))],
    [((-0.5, -1), (-0.5, 1)), ((0.5, -1), (0.5, 1)), ((-0.5, 0.6), (0.5, -0.1))],
    [((0, -1), (0, 1)), ((0, 1), (0.6, 0.4)), ((0, -0.1), (0.6, -0.7))],
    [((0, -1), (0.55, 0)), ((0.55, 0), (0, 1)), ((0, 1), (-0.55, 0)), ((-0.55, 0), (0, -1))],
    [((0, -1), (0, 1)), ((0, -0.1), (0.6, 0.5)), ((0.6, 1), (0, 0.4))],
    [((-0.6, -1), (0.6, 1)), ((0.6, -1), (-0.6, 1))],
    [((0, -1), (0, 1)), ((0, 0.2), (0.6, 0.8)), ((0, -0.3), (0.6, 0.3)), ((-0.4, -0.5), (0.4, -0.5))],
]


def rune(bm, centre, n, taille, motif, larg=0.11, ep=0.09):
    n = Vector(n).normalized()
    haut = Vector((0, 0, 1))
    if abs(n.dot(haut)) > 0.9:
        haut = Vector((0, 1, 0))
    y_ = (haut - n * haut.dot(n)).normalized()
    x_ = y_.cross(n).normalized()
    for (a, b) in GLYPHES[motif % len(GLYPHES)]:
        pa = centre + (x_ * a[0] + y_ * a[1]) * taille
        pb = centre + (x_ * b[0] + y_ * b[1]) * taille
        d = pb - pa
        ax = d.normalized()
        boite(bm, (pa + pb) / 2, ax, ax.cross(n).normalized(), n, d.length / 2 + larg * taille * 0.5,
              larg * taille, ep)


def coller(bvh, origine, direction):
    loc, nrm, _, _ = bvh.ray_cast(Vector(origine), Vector(direction).normalized(), 200)
    return loc, nrm


def entree():
    from mathutils.bvhtree import BVHTree
    vider()
    sortie = os.path.join(V324, "entree_crane")
    os.makedirs(sortie, exist_ok=True)
    OS_ = mat("Os", (0.60, 0.53, 0.42), 0.8)
    IVOIRE = mat("Ivoire", (0.86, 0.80, 0.66), 0.45)
    PLAQUE = mat("PierrePlaque", (0.62, 0.60, 0.56), 0.85)
    NEON = mat("Neon", (0.45, 0.88, 1.0), 0.3, em=(0.45, 0.88, 1.0))
    OR = mat("Or", (1.0, 0.76, 0.3), 0.3, metal=1.0)

    # ---------------------------------------------------------------- crâne (volumes fondus par remaillage voxel)
    M = []
    M.append(ell("Crane", (0, 2.5, 19.2), (11.2, 8.8, 6.8)))                 # boîte crânienne
    M.append(ell("Occiput", (0, 8.0, 18.0), (9.0, 3.6, 6.2)))
    M.append(ell("Front", (0, -4.0, 19.8), (8.6, 5.2, 4.6)))
    M.append(ell("Museau", (0, -9.5, 15.0), (8.8, 6.8, 3.4)))               # mâchoire supérieure (palais à z ≈ 12,5)
    M.append(ell("MuseauBout", (0, -14.6, 15.6), (5.0, 2.6, 2.5)))
    M.append(ell("Chanfrein", (0, -9.0, 17.6), (3.4, 6.5, 1.6)))             # arête du nez
    for sx in (-1, 1):
        M.append(ell("Joue", (sx * 12.2, 1.2, 7.4), (2.7, 3.4, 7.6)))        # colonne de la commissure (côté de la porte)
        M.append(ell("Charniere", (sx * 12.6, 3.2, 13.6), (2.8, 3.0, 2.8)))
        M += capsule("Zygoma", (sx * 8.2, -6.0, 17.6), (sx * 12.2, 2.4, 14.4), 1.2)
        M += capsule("Arcade", (sx * 2.8, -7.0, 22.6), (sx * 9.6, -2.2, 22.0), 1.25)
        M.append(ell("Levre", (sx * 8.0, -8.5, 12.8), (2.6, 7.0, 2.2)))          # lèvre supérieure (bord de la gueule)
        M += capsule("Branche", (sx * 12.0, 2.0, 0.9), (sx * 10.9, -12.4, 0.6), 1.15)   # mâchoire inférieure, au sol
        M.append(ell("Pied", (sx * 12.4, 1.6, 0.4), (3.4, 4.2, 1.2)))        # empattement au sol
        M += capsule("Sourcil", (sx * 9.8, -2.4, 22.0), (sx * 11.8, 3.5, 24.4), 1.1)
    M.append(ell("Menton", (0, -12.9, 0.2), (9.6, 1.9, 0.42)))              # lèvre au ras du sol (seuil 0,45)
    crane = joindre("Crane", M)
    remailler(crane, 0.16)
    trous = []
    for sx in (-1, 1):
        trous.append(ell("Orbite", (sx * 6.3, -4.9, 20.2), (2.5, 2.6, 2.3)))
        trous.append(ell("Naseau", (sx * 2.1, -16.6, 16.6), (0.95, 1.4, 0.8)))
        trous.append(ell("Tempe", (sx * 9.0, 4.5, 19.0), (1.6, 2.6, 2.4)))   # fosses temporales (crâne « osseux »)
    # dégager le passage : rien du crâne ne doit entrer dans la porte
    bpy.ops.mesh.primitive_cylinder_add(vertices=64, radius=1.0, depth=PASSAGE["y"][1] - PASSAGE["y"][0] + 4,
                                        location=(0, (PASSAGE["y"][0] + PASSAGE["y"][1]) / 2 - 2, 0), rotation=(math.pi / 2, 0, 0))
    arche = bpy.context.active_object
    arche.scale = (PASSAGE["demi_largeur"], PASSAGE["hauteur"], 1.0)
    bpy.ops.object.transform_apply(rotation=True, scale=True)
    for v in arche.data.vertices:        # ne rien creuser sous le seuil (mâchoire inférieure au sol conservée)
        v.co.z = max(v.co.z, PASSAGE["seuil"])
    trous.append(arche)
    soustraire(crane, trous)
    remailler(crane, 0.13, adoucir=2)
    ecailles(crane, 0.22, 0.9)
    nC = alleger(crane, 9500)
    crane.data.materials.append(OS_)
    bmv = bmesh.new()
    bmv.from_mesh(crane.data)
    bmv.transform(crane.matrix_world)
    bvh = BVHTree.FromBMesh(bmv)   # depuis le maillage FINAL (le graphe évalué peut être en retard)

    # ---------------------------------------------------------------- cornes (ivoire) + bagues sculptées
    cornes, gaines = [], []
    COURBES = {}
    for sx in (-1, 1):
        g = [(sx * 6.8, 3.2, 23.6), (sx * 10.2, 6.8, 27.4), (sx * 14.0, 11.2, 29.6), (sx * 17.0, 15.2, 30.8), (sx * 18.8, 17.0, 33.6)]
        o, pts = corne("CorneGrande", g, 1.75)
        cornes.append(o)
        COURBES[("G", sx)] = (pts, 1.75)
        for k in range(3, len(pts) - 6, 3):                    # anneaux sculptés le long de la corne
            t = Vector(pts[k + 1]) - Vector(pts[k - 1])
            r = 1.75 * max(0.03, 1 - k / (len(pts) - 1)) ** 0.85
            bpy.ops.mesh.primitive_torus_add(major_radius=r * 1.0, minor_radius=r * 0.13, major_segments=16, minor_segments=5,
                                             location=pts[k])
            to = bpy.context.active_object
            to.rotation_mode = "QUATERNION"
            to.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(t.normalized())
            cornes.append(to)
        j = [(sx * 12.8, 4.4, 14.6), (sx * 15.6, 7.6, 15.6), (sx * 18.0, 10.6, 14.6), (sx * 19.2, 12.8, 12.2)]
        o, pts = corne("CorneJoue", j, 1.0)
        cornes.append(o)
        COURBES[("J", sx)] = (pts, 1.0)
        s_ = [(sx * 8.4, -3.0, 23.2), (sx * 9.6, -1.4, 25.6), (sx * 10.2, 0.6, 27.2)]
        o, pts = corne("CorneSourcil", s_, 0.6)
        cornes.append(o)
        COURBES[("S", sx)] = (pts, 0.6)
    for k in range(5):                                         # crête sagittale
        y = -1.0 + k * 2.3
        p, n = coller(bvh, (0, y, 40), (0, 0, -1))
        if p:
            cornes.append(cone("Crete", p - n * 0.4, p + Vector((0, 0.9, 1.9 - 0.2 * k)), 0.85 - 0.08 * k, seg=7))
    for k in range(3):                                         # épines du chanfrein
        p, n = coller(bvh, (0, -14.0 + k * 2.2, 40), (0, 0, -1))
        if p:
            cornes.append(cone("EpineNez", p - n * 0.25, p + Vector((0, 0.4, 0.9)), 0.42, seg=6))
    cg = joindre("Cornes", cornes)
    nCo = alleger(cg, 9000)
    cg.data.materials.append(IVOIRE)

    # ---------------------------------------------------------------- dents (ivoire), toutes HORS du passage
    dents = []
    H = PASSAGE["hauteur"] + PASSAGE["seuil"]
    for sx in (-1, 1):
        for k in range(7):
            q = k / 6
            x = sx * (3.0 + 6.4 * q + (1.2 if k == 6 else 0))
            y = -14.4 + 13.0 * q ** 1.3
            haut, _ = coller(bvh, (x, y, 5.5), (0, 0, 1))
            z0 = haut.z + 0.5 if haut else 12.8
            long_ = 1.2 + 4.0 * q * q + (1.5 if k == 6 else 0)   # crocs de plus en plus longs vers les côtés
            pointe_z = max(z0 - long_, hauteur_arche(x) + 0.25) # la pointe reste HORS de l'arche
            dents.append(cone("Dent", (x, y, z0), (x * 0.98, y - 0.15, pointe_z), 0.55 + 0.2 * q, seg=7))
        for k in range(5):                                     # dents du bas sur les branches, vers le haut
            q = k / 4
            y = -11.0 + 10.5 * q
            x = sx * (11.0 + 1.0 * q)
            dents.append(cone("DentBas", (x, y, 1.0), (x * 1.01, y + 0.1, 3.0 + 1.4 * q), 0.5, seg=7))
        dents.append(cone("CrocBas", (sx * 11.1, -12.0, 0.9), (sx * 11.0, -12.4, 5.2), 0.75, seg=8))
    de = joindre("Dents", dents)
    nD = alleger(de, 4000)
    de.data.materials.append(IVOIRE)

    # ---------------------------------------------------------------- yeux (néon) au fond des orbites
    yeux = []
    for sx in (-1, 1):
        yeux.append(ell("Oeil", (sx * 6.3, -3.6, 20.1), (1.55, 1.0, 1.25), rot=(0, 0, math.radians(-22 * sx)), seg=20))
        yeux.append(ell("Pupille", (sx * 6.55, -4.45, 20.1), (0.22, 0.4, 1.0), rot=(0, 0, math.radians(-22 * sx)), seg=12))
    ye = joindre("Yeux", yeux)
    nY = alleger(ye, 1200)
    ye.data.materials.append(NEON)

    # ---------------------------------------------------------------- plaque du nom (face plane, orientée vers la place)
    p, n = coller(bvh, (0, -40, 20.6), (0, 1, 0))
    nrm = Vector((0, -math.cos(math.radians(32)), math.sin(math.radians(32))))
    centre_plaque = (p if p else Vector((0, -8.6, 20.6))) + nrm * 0.15
    bm = bmesh.new()
    ax = Vector((1, 0, 0))
    ay = nrm.cross(ax).normalized() * -1
    boite(bm, centre_plaque, ax, ay, nrm, 4.3, 1.15, 0.28)
    me = bpy.data.meshes.new("Plaque")
    bm.to_mesh(me)
    bm.free()
    pl = bpy.data.objects.new("Plaque", me)
    bpy.context.collection.objects.link(pl)
    b = pl.modifiers.new("Biseau", "BEVEL")
    b.width = 0.12
    b.segments = 2
    bpy.context.view_layer.objects.active = pl
    bpy.ops.object.modifier_apply(modifier="Biseau")
    nP = tris(pl)
    pl.data.materials.append(PLAQUE)

    # ---------------------------------------------------------------- runes (néon) : de base + variante 2
    def bande_runes(nom, points_dirs, taille, graine):
        random.seed(graine)
        bm = bmesh.new()
        for (o_, d_) in points_dirs:
            hit, hn = coller(bvh, o_, d_)
            if hit is None:
                continue
            rune(bm, hit + hn * 0.02, hn, taille, random.randrange(len(GLYPHES)))
        me = bpy.data.meshes.new(nom)
        bm.to_mesh(me)
        bm.free()
        o = bpy.data.objects.new(nom, me)
        bpy.context.collection.objects.link(o)
        o.data.materials.append(NEON)
        return o

    base = []
    for sx in (-1, 1):
        for k in range(3):                                     # front, de part et d'autre de la plaque
            base.append(((sx * (6.8 + 1.9 * k), -40, 21.6 + 0.5 * k), (0, 1, 0)))
        for k in range(4):                                     # colonnes des commissures (face avant)
            base.append(((sx * 12.2, -40, 2.6 + 2.6 * k), (0, 1, 0)))
    ru = bande_runes("Runes", base, 0.85, 7)
    v2 = []
    for sx in (-1, 1):
        for k in range(5):                                     # le long du museau (dessus)
            v2.append(((sx * 4.2, -15.0 + 2.2 * k, 40), (0, 0, -1)))
        for k in range(4):                                     # flancs extérieurs des joues
            v2.append(((sx * 40, 0.6, 3.0 + 2.6 * k), (-sx, 0, 0)))
        for k in range(3):                                     # branches de la mâchoire
            v2.append(((sx * 10.4, -11.0 + 3.6 * k, 10), (0, 0, -1)))
    ru2 = bande_runes("Variante2_Runes", v2, 0.75, 11)
    nR, nR2 = tris(ru), tris(ru2)

    # ---------------------------------------------------------------- variante 1 : gaines d'or sur les pointes des cornes
    or1 = []
    for (typ, sx), (pts, r0) in COURBES.items():
        n_ = len(pts)
        k0 = int(n_ * (0.55 if typ != "S" else 0.4))
        cu = bpy.data.curves.new("Gaine", "CURVE")
        cu.dimensions = "3D"
        cu.bevel_depth = r0 * 1.07
        cu.bevel_resolution = 3
        cu.use_fill_caps = True
        sp = cu.splines.new("POLY")
        sous = pts[k0:]
        sp.points.add(len(sous) - 1)
        for k, pt in enumerate(sous):
            sp.points[k].co = (*pt, 1)
            sp.points[k].radius = max(0.03, 1.0 - (k0 + k) / (n_ - 1)) ** 0.85 * 1.0 + 0.02
        o = bpy.data.objects.new("Gaine", cu)
        bpy.context.collection.objects.link(o)
        bpy.ops.object.select_all(action="DESELECT")
        bpy.context.view_layer.objects.active = o
        o.select_set(True)
        bpy.ops.object.convert(target="MESH")
        or1.append(bpy.context.active_object)
    v1 = joindre("Variante1_CornesOr", or1)
    nV1 = alleger(v1, 4000)
    v1.data.materials.append(OR)

    # ---------------------------------------------------------------- variante 3 : couronne d'or + gemme frontale
    cour = []
    for k, (x, h) in enumerate(((-4.2, 3.0), (-2.1, 4.2), (0.0, 5.4), (2.1, 4.2), (4.2, 3.0))):
        p, n = coller(bvh, (x, 1.0, 40), (0, 0, -1))
        if p:
            cour.append(cone("Fleuron", p - n * 0.3, p + Vector((x * 0.12, 0.6, h)), 0.75, seg=6))
            cour.append(ell("Perle", p + Vector((x * 0.12, 0.6, h)) * 1.0 + Vector((0, 0, 0.25)), (0.32, 0.32, 0.32), seg=10))
    pg, ng = coller(bvh, (0, -40, centre_plaque.z + 2.6), (0, 1, 0))
    pg = pg if pg else centre_plaque + Vector((0, 0.9, 2.6))
    cour.append(ell("Chaton", pg - ng * 0.1, (1.9, 1.9, 1.9), seg=16))   # sertissure d'or de la gemme
    cour[-1].scale = (1.0, 0.35, 1.15)
    bpy.context.view_layer.objects.active = cour[-1]
    bpy.ops.object.transform_apply(scale=True)
    for k in range(6):
        a_ = k * math.pi / 3
        cour.append(cone("Griffe", pg + Vector((math.cos(a_) * 1.9, -0.2, math.sin(a_) * 2.2)),
                         pg + Vector((math.cos(a_) * 1.2, -0.9, math.sin(a_) * 1.4)), 0.3, seg=5))
    v3 = joindre("Variante3_Couronne", cour)
    nV3 = alleger(v3, 3000)
    v3.data.materials.append(OR)
    gm = ell("Variante3_Gemme", pg - ng * 0.55, (1.25, 1.25, 1.5), seg=8)
    gm.rotation_mode = "QUATERNION"
    nG = tris(gm)
    gm.data.materials.append(NEON)
    gm.data.name = "Variante3_Gemme"

    # ---------------------------------------------------------------- contrôle du passage et mesures
    pieces = [crane, cg, de, ye, pl, ru, ru2, v1, v3, gm]
    hw, (y0, y1), hz, seuil = PASSAGE["demi_largeur"], PASSAGE["y"], PASSAGE["hauteur"], PASSAGE["seuil"]
    intrus = {}
    for o in pieces:
        c_ = 0
        for v in o.data.vertices:
            w = o.matrix_world @ v.co
            if dans_arche(w.x, w.y, w.z, 0.05):
                c_ += 1
        intrus[o.name] = c_
    vs = [o.matrix_world @ v.co for o in pieces for v in o.data.vertices]
    lo = [round(min(v[i] for v in vs), 2) for i in range(3)]
    hi = [round(max(v[i] for v in vs), 2) for i in range(3)]
    sol = [o.matrix_world @ v.co for o in (crane,) for v in o.data.vertices if (o.matrix_world @ v.co).z < 0.6]
    stats = {
        "unites": "studs BRUTS de la base V312 (x 0,8 = EchelleBase -> studs en jeu)",
        "triangles": {"Crane": nC, "Cornes": nCo, "Dents": nD, "Yeux": nY, "Plaque": nP, "Runes": nR,
                      "Variante1_CornesOr": nV1, "Variante2_Runes": nR2, "Variante3_Couronne": nV3, "Variante3_Gemme": nG},
        "boite": [lo, hi],
        "emprise_sol_x": [round(min(v.x for v in sol), 2), round(max(v.x for v in sol), 2)] if sol else None,
        "passage_libre": {"forme": "arche elliptique", "largeur_au_sol": 2 * hw, "hauteur_centre": hz, "largeur_a_6_25_bruts": round(2 * hw * math.sqrt(1 - (6.25 / hz) ** 2), 2), "seuil": seuil, "y": [y0, y1],
                          "sommets_dans_le_passage": intrus},
        "plaque": {"centre": [round(x, 3) for x in centre_plaque], "normale": [round(x, 3) for x in nrm],
                   "taille": [8.6 + 0.24, 2.3 + 0.24]},
    }
    stats["triangles"]["total_base"] = nC + nCo + nD + nY + nP + nR
    stats["triangles"]["total_toutes_variantes"] = sum(v for k, v in stats["triangles"].items() if not k.startswith("total"))
    json.dump(stats, open(os.path.join(sortie, "stats.json"), "w", encoding="utf-8"), indent=1, ensure_ascii=False)
    print("[entree]", json.dumps(stats, ensure_ascii=False), flush=True)
    bpy.ops.object.select_all(action="DESELECT")
    for o in pieces:
        o.select_set(True)
    bpy.ops.export_scene.fbx(filepath=os.path.join(sortie, "EntreeCrane.fbx"), use_selection=True, apply_unit_scale=True,
                             mesh_smooth_type="FACE", object_types={"MESH"}, axis_forward="-Z", axis_up="Y")
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(sortie, "EntreeCrane.blend"))


# =====================================================================================================================
# RENDUS LOCAUX (Eevee, arrière-plan) -> CAPTURES/v324/blender
# =====================================================================================================================
def moteur(sc):
    for m in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE", "BLENDER_WORKBENCH"):
        try:
            sc.render.engine = m
            return m
        except TypeError:
            continue


def studio(sc, fond=(0.07, 0.09, 0.16), sol_z=0.0, taille_sol=200):
    w = bpy.data.worlds.new("Monde")
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs["Color"].default_value = (*fond, 1)
    bg.inputs["Strength"].default_value = 1.0
    sc.world = w
    try:
        sc.eevee.use_bloom = True
    except Exception:
        pass
    try:
        sc.view_settings.view_transform = "AgX"
    except Exception:
        pass
    bpy.ops.mesh.primitive_plane_add(size=taille_sol, location=(0, 0, sol_z))
    s = bpy.context.active_object
    s.data.materials.append(mat("Sol", (0.16, 0.17, 0.2), 0.9))


def lumieres(sc, cible, d):
    c = Vector(cible)
    for off, e, coul in (((0.6, -1.0, 0.9), 3.2, (1.0, 0.95, 0.88)), ((-1.0, 0.4, 0.5), 1.2, (0.55, 0.7, 1.0)),
                         ((0.2, 1.0, 0.7), 2.0, (1.0, 0.85, 0.6))):
        l = bpy.data.objects.new("L", bpy.data.lights.new("L", "SUN"))
        l.data.energy = e
        l.data.color = coul
        l.rotation_mode = "QUATERNION"
        l.rotation_quaternion = (-Vector(off)).to_track_quat("-Z", "Y")
        sc.collection.objects.link(l)


def photo(sc, chemin, pos, cible, lens=40, res=(1280, 900)):
    cam = sc.camera
    if cam is None:
        cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
        sc.collection.objects.link(cam)
        sc.camera = cam
    cam.data.lens = lens
    cam.data.clip_end = 1000
    cam.location = Vector(pos)
    cam.rotation_mode = "QUATERNION"
    cam.rotation_quaternion = (Vector(cible) - cam.location).to_track_quat("-Z", "Y")
    sc.render.resolution_x, sc.render.resolution_y = res
    sc.render.image_settings.file_format = "PNG"
    sc.render.filepath = chemin
    bpy.ops.render.render(write_still=True)
    print("[rendu]", chemin, flush=True)


def personnage(x, y, z=0.0, h=5.0):
    """Silhouette Roblox de 5 studs (échelle)."""
    m = mat("Perso", (0.9, 0.35, 0.3), 0.6)
    k = h / 5.0
    for nom, c, t in (("Jambes", (0, 0, 1.0), (1.0, 0.5, 1.0)), ("Torse", (0, 0, 3.0), (1.0, 0.5, 1.0)),
                      ("TeteP", (0, 0, 4.5), (0.6, 0.6, 0.5))):
        bpy.ops.mesh.primitive_cube_add(location=(x + c[0] * k, y + c[1] * k, z + c[2] * k))
        o = bpy.context.active_object
        o.scale = (t[0] * k, t[1] * k, t[2] * k)
        o.data.materials.append(m)


def rendus():
    os.makedirs(CAPT, exist_ok=True)
    # ---- dragon
    bpy.ops.wm.open_mainfile(filepath=os.path.join(V324, "dragon_fulguraile", "Fulguraile.blend"))
    sc = bpy.context.scene
    moteur(sc)
    arm = bpy.data.objects["Os_Fulguraile"]
    for o in list(bpy.data.objects):
        if o.type in ("LIGHT", "CAMERA"):
            bpy.data.objects.remove(o, do_unlink=True)
    vs = [v.co for v in bpy.data.objects["Fulguraile"].data.vertices]
    studio(sc, sol_z=min(v.z for v in vs))
    lumieres(sc, (0, 0, 3), 20)
    sc.camera = None
    cible = (0, 1.5, 3.2)
    arm.animation_data.action = bpy.data.actions.get("Repos")
    sc.frame_set(0)
    photo(sc, os.path.join(CAPT, "fulguraile_trois_quarts.png"), (-13, -15, 8.5), cible)
    photo(sc, os.path.join(CAPT, "fulguraile_profil.png"), (-22, 1.5, 4.5), cible, lens=38)
    photo(sc, os.path.join(CAPT, "fulguraile_tete.png"), (-4.5, -9.0, 7.2), (0, -3.6, 5.6), lens=55)
    ecl = bpy.data.actions.get("Eclosion")
    if ecl:
        arm.animation_data.action = ecl
        if getattr(ecl, "slots", None) and len(ecl.slots):
            arm.animation_data.action_slot = ecl.slots[0]
        sc.frame_set(56)
        photo(sc, os.path.join(CAPT, "fulguraile_eclosion_rugissement.png"), (-10, -17, 6), (0, 0.5, 4), lens=32)
        sc.frame_set(96)
        photo(sc, os.path.join(CAPT, "fulguraile_eclosion_ailes_deployees.png"), (6, -19, 10), (0, 0.5, 5), lens=30)
        sc.frame_set(0)
        photo(sc, os.path.join(CAPT, "fulguraile_eclosion_debut.png"), (-8, -12, 6), (0, 0.5, 2.0), lens=40)
    # ---- entrée
    bpy.ops.wm.open_mainfile(filepath=os.path.join(V324, "entree_crane", "EntreeCrane.blend"))
    sc = bpy.context.scene
    moteur(sc)
    studio(sc, fond=(0.35, 0.45, 0.62))
    lumieres(sc, (0, 0, 12), 60)
    # rempart actuel (repère d'échelle) et personnage de 5 studs EN JEU (= 6,25 bruts)
    mp = mat("Rempart", (0.45, 0.43, 0.4), 0.9)
    for sx in (-1, 1):
        bpy.ops.mesh.primitive_cube_add(location=(sx * 25.5, 2, 2.5))
        o = bpy.context.active_object
        o.scale = (14.5, 1.1, 2.5)
        o.data.materials.append(mp)
    personnage(0, -10, 0.45, 6.25)
    personnage(4.5, -4, 0.45, 6.25)
    sc.camera = None
    photo(sc, os.path.join(CAPT, "entree_crane_face.png"), (0, -62, 12), (0, 0, 13), lens=38)
    photo(sc, os.path.join(CAPT, "entree_crane_trois_quarts.png"), (-38, -46, 22), (0, 0, 12), lens=35)
    photo(sc, os.path.join(CAPT, "entree_crane_profil.png"), (-62, 2, 12), (0, 0, 13), lens=38)
    # variantes allumées
    for o in bpy.data.objects:
        if o.name.startswith("Variante"):
            o.hide_render = True
    photo(sc, os.path.join(CAPT, "entree_crane_base_sans_variante.png"), (-24, -40, 16), (0, -2, 15), lens=40)
    for o in bpy.data.objects:
        if o.name.startswith("Variante"):
            o.hide_render = False
    photo(sc, os.path.join(CAPT, "entree_crane_toutes_variantes.png"), (-24, -40, 16), (0, -2, 15), lens=40)


exec(compile(open(os.path.join(ICI, "v324_crane_v2.py"), encoding="utf-8").read(), os.path.join(ICI, "v324_crane_v2.py"), "exec"))


if OPT["modele"] == "dragon":
    dragon()
elif OPT["modele"] == "entree":
    entree_v2()          # v2 (2026-12-19) : crâne low poly à facettes ; l'ancienne version reste dans entree()
elif OPT["modele"] == "entree_v1":
    entree()
elif OPT["modele"] == "rendus_crane":
    rendus_crane()
elif OPT["modele"] == "rendus":
    rendus()
print("[v324] fini", OPT["modele"], flush=True)
