# -*- coding: utf-8 -*-
"""
V324 — EntreeCrane v2 (2026-12-19). Exécuté DANS v324_modeles.py (exec) : utilise ses aides (PASSAGE, dans_arche,
hauteur_arche, mat, boite, rune, GLYPHES, coller, lisse_poly, tris, vider, studio, lumieres, photo, personnage, moteur).

v1 refusée (« ressemble trop à un rocher » : ellipsoïdes fondues par remaillage voxel). v2 = crâne de dragon
LOW POLY À FACETTES NETTES, construit par sections (lofts) sans remaillage : museau allongé vers −Y avec arête nasale,
naseaux creusés, marche frontale, arcades sourcilières en surplomb, deux orbites tournées vers l'avant, mâchoire
supérieure évasée dont la lèvre encadre la gueule, mâchoire inférieure (branches au sol + menton plat sous le seuil),
colonnes de charnière, arcs zygomatiques, fosses temporales, crête sagittale ; cornes annelées à facettes.

  blender.exe -b --factory-startup -P blender/scripts/v324_modeles.py -- --modele entree         (modèle v2)
  blender.exe -b --factory-startup -P blender/scripts/v324_modeles.py -- --modele rendus_crane   (rendus crane_v2_*)
"""
import bpy
import bmesh
import json
import math
import os
import random
from mathutils import Vector, Matrix, Quaternion


# ------------------------------------------------------------------------------------------------- outils de maillage
def bm_objet(nom, bm):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(nom)
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(nom, me)
    bpy.context.collection.objects.link(o)
    return o


def loft(bm, anneaux, fermer=True):
    """Relie des anneaux (listes de Vector de même taille) en facettes ; ferme les deux bouts."""
    vs = [[bm.verts.new(Vector(p)) for p in a] for a in anneaux]
    n = len(anneaux[0])
    for i in range(len(vs) - 1):
        for k in range(n):
            bm.faces.new((vs[i][k], vs[i][(k + 1) % n], vs[i + 1][(k + 1) % n], vs[i + 1][k]))
    if fermer:
        bm.faces.new(list(reversed(vs[0])))
        bm.faces.new(vs[-1])
    return vs


def anneau_y(y, demi):
    """Demi-profil (x>=0, du bas au sommet, x=0 aux deux bouts) -> anneau complet symétrique dans le plan y."""
    pts = [Vector((x, y, z)) for (x, z) in demi]
    miroir = [Vector((-x, y, z)) for (x, z) in reversed(demi[1:-1])]
    return pts + miroir


def section_crane(y, w, wb, zb, zl, zt, crete=0.0):
    """Coupe du crâne (mâchoire supérieure + boîte crânienne) : palais plat, lèvre évasée, flanc, joue haute, arête."""
    zm = zb + 0.42 * (zt - zb)
    demi = [(0.0, zb), (0.5 * wb, zb - 0.1), (wb, zl), (w, zm), (0.8 * w, zm + 0.55 * (zt - zm)),
            (0.34 * w, zt - 0.55 - crete), (0.0, zt)]
    return anneau_y(y, demi)


def tube(bm, points, rayons, cotes=6, n_lisse=4, tordre=0.0):
    """Tube à facettes le long d'une courbe lisse (repère par transport parallèle). rayons : fonction t -> r."""
    pts = lisse_poly(points, n_lisse) if n_lisse > 1 else [Vector(p) for p in points]
    pts = [Vector(p) for p in pts]
    tang = []
    for i in range(len(pts)):
        a = pts[max(0, i - 1)]
        b = pts[min(len(pts) - 1, i + 1)]
        tang.append((b - a).normalized())
    ref = Vector((0, 0, 1)) if abs(tang[0].z) < 0.9 else Vector((1, 0, 0))
    nrm = (ref - tang[0] * ref.dot(tang[0])).normalized()
    anneaux = []
    for i, p in enumerate(pts):
        if i:
            nrm = tang[i - 1].rotation_difference(tang[i]) @ nrm
        bi = tang[i].cross(nrm).normalized()
        t = i / (len(pts) - 1)
        r = rayons(t, i)
        a0 = tordre * t
        anneaux.append([p + (nrm * math.cos(a0 + 2 * math.pi * k / cotes) + bi * math.sin(a0 + 2 * math.pi * k / cotes)) * r
                        for k in range(cotes)])
    loft(bm, anneaux)
    return pts


def pointe(bm, base, sommet, r, cotes=4, tour=0.0, aplati=1.0):
    """Cône à facettes (dent, épine) : base polygonale + pointe."""
    b, s = Vector(base), Vector(sommet)
    d = (s - b).normalized()
    ref = Vector((0, 0, 1)) if abs(d.z) < 0.9 else Vector((1, 0, 0))
    u = (ref - d * ref.dot(d)).normalized()
    v = d.cross(u).normalized()
    vb = [bm.verts.new(b + (u * math.cos(tour + 2 * math.pi * k / cotes) * aplati
                            + v * math.sin(tour + 2 * math.pi * k / cotes)) * r) for k in range(cotes)]
    vs = bm.verts.new(s)
    for k in range(cotes):
        bm.faces.new((vb[k], vb[(k + 1) % cotes], vs))
    bm.faces.new(list(reversed(vb)))


def ellipsoide(nom, c, r, rot=None, sub=1):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=sub, radius=1.0, location=(0, 0, 0))
    o = bpy.context.active_object
    o.name = nom
    m = Matrix.Diagonal((*r, 1.0))
    if rot is not None:
        m = rot.to_matrix().to_4x4() @ m
    o.data.transform(m)
    o.data.transform(Matrix.Translation(Vector(c)))
    return o


def vers(d):
    """Quaternion qui tourne +Y local vers la direction d (pour orienter orbites et yeux)."""
    return Vector((0, 1, 0)).rotation_difference(Vector(d).normalized())


def booleen(o, outil, op):
    b = o.modifiers.new("B", "BOOLEAN")
    b.operation = op
    b.object = outil
    b.solver = "EXACT"
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.modifier_apply(modifier="B")
    bpy.data.objects.remove(outil, do_unlink=True)


def triangler_plat(o):
    bm = bmesh.new()
    bm.from_mesh(o.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.002)
    bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=0.002)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(o.data)
    bm.free()
    for p in o.data.polygons:
        p.use_smooth = False
    return tris(o)


def occlusion(o, bvh, rayons=28, portee=7.0, force=0.8):
    """Ombre portée dans les creux, cuite en couleur de sommet « Col » (exportée dans le FBX)."""
    random.seed(5)
    dirs = []
    while len(dirs) < rayons:
        d = Vector((random.uniform(-1, 1), random.uniform(-1, 1), random.uniform(-1, 1)))
        if 0.1 < d.length <= 1:
            dirs.append(d.normalized())
    me = o.data
    col = me.color_attributes.new("Col", "BYTE_COLOR", "POINT")
    nrm = [Vector((0, 0, 0)) for _ in me.vertices]
    for p in me.polygons:
        for vi in p.vertices:
            nrm[vi] += p.normal * p.area
    for v in me.vertices:
        n = nrm[v.index].normalized() if nrm[v.index].length > 1e-9 else Vector((0, 0, 1))
        o_ = o.matrix_world @ v.co + n * 0.06
        h = 0
        tot = 0
        for d in dirs:
            if d.dot(n) <= 0.05:
                d = -d
            if d.dot(n) <= 0.05:
                continue
            tot += 1
            loc, _, _, dist = bvh.ray_cast(o_, d, portee)
            if loc is not None:
                h += 1 - dist / portee
        a = 1.0 - force * (h / max(1, tot))
        a = max(0.2, min(1.0, a)) ** 1.2
        col.data[v.index].color = (a, a, a, 1.0)


def mat_os(nom, c, rough=0.75):
    """Couleur de base × couleur de sommet « Col » (ombres des creux)."""
    m = mat(nom, c, rough)
    nt = m.node_tree
    p = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    at = nt.nodes.new("ShaderNodeVertexColor")
    at.layer_name = "Col"
    mu = nt.nodes.new("ShaderNodeMix")
    mu.data_type = "RGBA"
    mu.blend_type = "MULTIPLY"
    mu.inputs[0].default_value = 1.0
    mu.inputs[6].default_value = (*c, 1)
    nt.links.new(at.outputs["Color"], mu.inputs[7])
    nt.links.new(mu.outputs[2], p.inputs["Base Color"])
    return m


# ------------------------------------------------------------------------------------------------- crâne v2
# Coupes du crâne, de la pointe du museau (−Y) vers l'arrière : (y, demi-largeur, demi-largeur de lèvre, palais z,
# lèvre z, sommet z, crête). La lèvre (wb, zl) descend vers les côtés pour encadrer l'arche ; elle reste au-dessus.
COUPES = [
    (-21.6, 2.4, 2.8, 13.4, 13.2, 15.4, 0.0),
    (-20.4, 3.7, 4.4, 12.6, 12.3, 16.6, 0.3),
    (-17.6, 4.9, 6.6, 12.1, 11.4, 17.1, 0.5),
    (-13.6, 5.9, 8.8, 11.9, 10.2, 17.5, 0.6),
    (-9.4, 7.0, 9.9, 12.0, 9.4, 18.1, 0.6),
    (-6.6, 8.2, 10.2, 12.2, 9.5, 19.2, 0.5),
    (-5.0, 9.8, 10.3, 12.5, 10.2, 23.4, 0.2),
    (-1.8, 10.8, 10.2, 13.0, 11.2, 25.0, 0.0),
    (2.4, 10.5, 9.6, 13.6, 12.6, 24.8, 0.0),
    (6.6, 9.1, 8.0, 14.3, 13.8, 23.2, 0.0),
    (10.2, 6.6, 5.6, 15.2, 15.0, 20.8, 0.0),
    (12.4, 3.6, 3.0, 16.4, 16.2, 19.0, 0.0),
]


def coupe_a(y):
    """Interpolation linéaire des coupes (pour placer dents, plaque...)."""
    for a, b in zip(COUPES, COUPES[1:]):
        if a[0] <= y <= b[0]:
            t = (y - a[0]) / (b[0] - a[0])
            return [a[i] + (b[i] - a[i]) * t for i in range(7)]
    return list(COUPES[0] if y < COUPES[0][0] else COUPES[-1])


def entree_v2():
    from mathutils.bvhtree import BVHTree
    vider()
    sortie = os.path.join(V324, "entree_crane")
    os.makedirs(sortie, exist_ok=True)
    OS_ = mat_os("Os", (0.88, 0.78, 0.58), 0.7)
    IVOIRE = mat_os("Ivoire", (0.66, 0.54, 0.38), 0.5)
    DENT = mat("Dent", (0.96, 0.93, 0.84), 0.35)
    PLAQUE = mat("PierrePlaque", (0.62, 0.60, 0.56), 0.85)
    NEON = mat("Neon", (0.45, 0.88, 1.0), 0.3, em=(0.25, 0.8, 1.0))
    next(n for n in NEON.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Emission Strength"].default_value = 2.5
    OR = mat("Or", (1.0, 0.76, 0.3), 0.3, metal=1.0)

    # ---------------------------------------------------------------- volumes osseux (lofts facettés, réunis)
    vol = []

    bm = bmesh.new()                                                   # mâchoire supérieure + boîte crânienne
    loft(bm, [section_crane(*c[:6], crete=c[6]) for c in COUPES])
    vol.append(bm_objet("Crane", bm))

    bm = bmesh.new()                                                   # arête nasale (chanfrein) jusqu'au front
    an = []
    for y, h, l in ((-21.0, 0.2, 0.5), (-19.0, 0.8, 1.0), (-14.0, 1.0, 1.2), (-9.0, 0.9, 1.3), (-7.2, 0.5, 1.4)):
        zt = coupe_a(y)[5]
        an.append([Vector((0, y, zt + h)), Vector((l, y, zt - 0.7)), Vector((-l, y, zt - 0.7))])
    loft(bm, an)
    vol.append(bm_objet("Arete", bm))

    bm = bmesh.new()                                                   # crête sagittale
    an = []
    for y, h, l in ((-3.5, 0.2, 0.9), (0.0, 1.6, 1.2), (4.0, 2.0, 1.2), (8.0, 1.6, 1.1), (11.6, 0.6, 0.8)):
        zt = coupe_a(y)[5]
        an.append([Vector((0, y, zt + h)), Vector((l, y + 0.4, zt - 0.8)), Vector((-l, y + 0.4, zt - 0.8))])
    loft(bm, an)
    vol.append(bm_objet("Crete", bm))

    for sx in (-1, 1):
        bm = bmesh.new()                                               # arcade sourcilière en surplomb de l'orbite
        an = []
        for x, y, z, e in ((4.7, -6.4, 22.3, 0.6), (6.4, -7.0, 22.4, 1.15), (8.8, -5.8, 22.0, 1.1), (11.0, -3.0, 21.2, 0.8)):
            an.append([Vector((sx * x, y - 1.5 * e, z + 0.1)), Vector((sx * x, y + 1.8, z + 1.3 * e)),
                       Vector((sx * x, y + 1.4, z - 1.1 * e))])
        loft(bm, an)
        vol.append(bm_objet("Arcade", bm))

        bm = bmesh.new()                                               # arc zygomatique : sous l'orbite -> charnière
        tube(bm, [(sx * 8.6, -5.6, 16.4), (sx * 10.9, -1.0, 15.0), (sx * 12.6, 3.6, 13.6)],
             lambda t, i: 1.7 - 0.35 * t, cotes=5, n_lisse=3)
        vol.append(bm_objet("Zygoma", bm))

        bm = bmesh.new()                                               # bourrelet de la lèvre (gencive) où sortent les dents
        lev = []
        for c in COUPES[:7]:
            if c[0] > -4.5:
                break
            lev.append((sx * (c[2] + 0.15), c[0], c[4] + 0.45))
        tube(bm, lev, lambda t, i: 0.75 - 0.15 * t, cotes=5, n_lisse=3)
        vol.append(bm_objet("Levre", bm))

        bm = bmesh.new()                                               # crête maxillaire : naseau -> orbite
        tube(bm, [(sx * 2.6, -20.2, 15.6), (sx * 4.9, -15.0, 16.0), (sx * 6.4, -10.0, 16.8), (sx * 7.4, -7.2, 18.0)],
             lambda t, i: 0.55, cotes=4, n_lisse=3)
        vol.append(bm_objet("CreteMax", bm))

        vol.append(ellipsoide("Charniere", (sx * 12.7, 4.0, 12.6), (2.1, 2.6, 2.2)))

        bm = bmesh.new()                                               # colonne (branche montante) : charnière -> sol
        an = []
        for z, xi, xo, y0, y1 in ((12.4, 10.9, 14.4, 1.6, 6.2), (8.5, 10.8, 14.0, 1.2, 6.0), (4.0, 10.7, 14.3, 0.4, 6.6),
                                  (0.0, 10.7, 14.8, -0.6, 7.4)):
            xm = (xi + xo) / 2
            an.append([Vector((sx * xi, y0 + 0.8, z)), Vector((sx * xm, y0 - 0.2, z)), Vector((sx * xo, y0 + 0.8, z)),
                       Vector((sx * (xo + 0.2), (y0 + y1) / 2, z)), Vector((sx * xo, y1, z)), Vector((sx * xi, y1, z))])
        if sx < 0:
            an = [list(reversed(a)) for a in an]
        loft(bm, an)
        vol.append(bm_objet("Colonne", bm))

        bm = bmesh.new()                                               # branche de la mâchoire inférieure, au sol
        an = []
        for y, h, xi, xo in ((6.6, 4.2, 10.8, 14.6), (2.0, 3.4, 10.7, 14.4), (-5.0, 2.7, 10.7, 14.0),
                             (-12.0, 2.5, 10.7, 13.7), (-16.6, 2.9, 10.6, 13.4), (-19.0, 3.4, 10.6, 13.0),
                             (-20.2, 2.2, 10.8, 12.6)):
            demi = [(xi, 0.0), (xo, 0.0), (xo + 0.35, 0.5 * h), (xo - 0.5, h), (xi + 0.6, h), (xi - 0.05, 0.55 * h)]
            r = [Vector((sx * x, y, z)) for (x, z) in demi]
            an.append(r if sx > 0 else list(reversed(r)))
        loft(bm, an)
        vol.append(bm_objet("Branche", bm))

    bm = bmesh.new()                                                   # menton (symphyse) plat, sous le seuil
    an = []
    for y, z in ((-21.4, 0.25), (-20.6, 0.85), (-17.4, 0.85), (-16.8, 0.3)):
        an.append([Vector((-12.0, y, 0.0)), Vector((12.0, y, 0.0)), Vector((12.0, y, z)), Vector((-12.0, y, z))])
    loft(bm, an)
    vol.append(bm_objet("Menton", bm))

    crane = vol[0]
    for o in vol[1:]:
        triangler_plat(o)
    triangler_plat(crane)
    for o in vol[1:]:
        booleen(crane, o, "UNION")

    # creux : orbites (tournées vers l'avant et l'extérieur), naseaux, fosses temporales, gueule (arche)
    ORB = {}
    for sx in (-1, 1):
        d = Vector((sx * 0.55, -1.0, 0.12)).normalized()
        c = Vector((sx * 7.0, -5.6, 19.9))
        ORB[sx] = (c, d)
        booleen(crane, ellipsoide("Orbite", c, (2.5, 2.6, 2.05), rot=vers(d)), "DIFFERENCE")
        booleen(crane, ellipsoide("Naseau", (sx * 1.55, -21.0, 15.1), (0.75, 1.6, 0.55),
                                  rot=vers((sx * 0.25, -1, 0.5))), "DIFFERENCE")
        booleen(crane, ellipsoide("Tempe", (sx * 10.2, 4.6, 19.6), (2.2, 2.9, 2.3)), "DIFFERENCE")
    bpy.ops.mesh.primitive_cylinder_add(vertices=40, radius=1.0, depth=PASSAGE["y"][1] - PASSAGE["y"][0] + 1.0,
                                        location=(0, (PASSAGE["y"][0] + PASSAGE["y"][1]) / 2, 0), rotation=(math.pi / 2, 0, 0))
    arche = bpy.context.active_object
    arche.scale = (PASSAGE["demi_largeur"] + 0.06, PASSAGE["hauteur"] + 0.06, 1.0)
    bpy.ops.object.transform_apply(rotation=True, scale=True)
    for v in arche.data.vertices:
        v.co.z = max(v.co.z, PASSAGE["seuil"])
    booleen(crane, arche, "DIFFERENCE")
    nC = triangler_plat(crane)
    crane.data.materials.append(OS_)
    bmv = bmesh.new()
    bmv.from_mesh(crane.data)
    bvh = BVHTree.FromBMesh(bmv)

    # ---------------------------------------------------------------- cornes annelées à facettes
    bmc = bmesh.new()
    COURBES = []

    def annele(r0, pas=3, bague=1.16):
        return lambda t, i: r0 * max(0.04, (1 - t)) ** 0.8 * (bague if (i % pas == 1 and t < 0.86) else 1.0)

    for sx in (-1, 1):
        grande = [(sx * 5.4, 1.0, 23.4), (sx * 9.8, 3.4, 26.8), (sx * 14.2, 7.0, 28.8), (sx * 17.2, 11.4, 30.6),
                  (sx * 18.4, 15.0, 34.0), (sx * 18.0, 16.4, 38.2)]
        COURBES.append((grande, 2.15, 7, 4))
        tube(bmc, grande, annele(2.15), cotes=7, n_lisse=4)
        arriere = [(sx * 8.6, 7.8, 19.6), (sx * 12.4, 11.6, 21.0), (sx * 15.0, 15.4, 20.4), (sx * 16.2, 18.4, 18.2)]
        COURBES.append((arriere, 1.25, 6, 4))
        tube(bmc, arriere, annele(1.25), cotes=6, n_lisse=4)
        joue = [(sx * 12.9, 4.6, 13.4), (sx * 15.8, 7.6, 14.2), (sx * 18.0, 10.8, 13.4), (sx * 19.0, 13.8, 11.2)]
        COURBES.append((joue, 1.3, 6, 4))
        tube(bmc, joue, annele(1.3), cotes=6, n_lisse=4)
        sourcil = [(sx * 9.8, -3.6, 22.4), (sx * 11.4, -1.2, 24.0), (sx * 12.4, 1.6, 25.2)]
        COURBES.append((sourcil, 0.8, 5, 3))
        tube(bmc, sourcil, annele(0.8, pas=2), cotes=5, n_lisse=3)
    for k in range(6):                                                 # épines de la crête sagittale
        y = -1.0 + k * 2.3
        p, n = coller(bvh, (0, y, 45), (0, 0, -1))
        if p:
            h = 2.6 - 0.25 * k
            pointe(bmc, p - Vector((0, 0, 0.5)), p + Vector((0, 1.3, h)), 0.9 - 0.07 * k, cotes=4, tour=math.pi / 4, aplati=0.45)
    for k in range(4):                                                 # épines du chanfrein
        y = -18.0 + k * 3.0
        p, n = coller(bvh, (0, y, 45), (0, 0, -1))
        if p:
            pointe(bmc, p - Vector((0, 0, 0.3)), p + Vector((0, 0.7, 1.0 + 0.15 * k)), 0.5, cotes=4, tour=math.pi / 4, aplati=0.45)
    for sx in (-1, 1):                                                 # épines des joues (sous l'orbite)
        for k, (y, z) in enumerate(((-9.0, 14.2), (-5.4, 14.6))):
            p, n = coller(bvh, (sx * 30, y, z), (-sx, 0, 0))
            if p:
                pointe(bmc, p - n * 0.3, p + n * 1.2 + Vector((0, 1.6, 0.3)), 0.55, cotes=4)
    cg = bm_objet("Cornes", bmc)
    nCo = triangler_plat(cg)
    cg.data.materials.append(IVOIRE)

    # ---------------------------------------------------------------- dents et crocs (pointes HORS de l'arche)
    bmd = bmesh.new()
    marge = 0.35

    def plus_bas_autorise(x, y):
        return hauteur_arche(x) + marge if abs(x) < PASSAGE["demi_largeur"] else 0.0

    def dent_haut(x, y, longueur, r):
        hit, _ = coller(bvh, (x, y, 2.0), (0, 0, 1))
        if hit is None or hit.z > 16:
            return
        z0 = hit.z + 0.4
        tip = max(z0 - longueur, plus_bas_autorise(x * 0.97, y))
        if z0 - tip < 0.6:
            return
        pointe(bmd, (x, y, z0), (x * 0.97, y - 0.25, tip), r, cotes=4, tour=math.pi / 4)

    for sx in (-1, 1):
        for k in range(15):                                            # rangée supérieure, le long de la lèvre
            y = -20.6 + k * 1.25
            c = coupe_a(y)
            x = sx * max(1.0, c[2] * 0.86)
            q = k / 14
            dent_haut(x, y, 1.4 + 3.6 * q, 0.42 + 0.22 * q)
        for y, r in ((-14.4, 0.95), (-8.4, 1.05)):                     # grands crocs
            c = coupe_a(y)
            dent_haut(sx * c[2] * 0.9, y, 9.0, r)
        for k in range(4):                                             # incisives de la pointe
            x = sx * (0.6 + 0.75 * k)
            dent_haut(x, -21.0 + 0.25 * k, 1.5, 0.34)
        for k in range(9):                                             # rangée inférieure sur la branche, vers le haut
            y = -18.4 + k * 2.3
            x = sx * 11.5
            hit, _ = coller(bvh, (x, y, 20), (0, 0, -1))
            if hit is None:
                continue
            haut = 1.4 + 0.9 * math.sin(k * 1.7) ** 2
            pointe(bmd, (x, y, hit.z - 0.3), (sx * 11.25, y + 0.2, hit.z + haut), 0.48, cotes=4, tour=math.pi / 4)
        for y, haut in ((-17.6, 5.2), (-10.2, 3.8)):                   # crocs inférieurs
            hit, _ = coller(bvh, (sx * 11.6, y, 20), (0, 0, -1))
            if hit:
                pointe(bmd, (sx * 11.6, y, hit.z - 0.3), (sx * 11.0, y + 0.5, hit.z + haut), 0.85, cotes=5)
    de = bm_objet("Dents", bmd)
    nD = triangler_plat(de)
    de.data.materials.append(DENT)

    # ---------------------------------------------------------------- yeux néon au fond des orbites (amande + pupille)
    bmy = bmesh.new()
    for sx in (-1, 1):
        c, d = ORB[sx]
        q = vers(d)
        u = Vector((0, 0, 1)).cross(d).normalized() * -sx * -1          # horizontale de l'œil
        if u.x * sx < 0:
            u = -u
        w = d.cross(u).normalized()
        if w.z < 0:
            w = -w
        # l'orbite est tournée vers d (avant-extérieur) : l'œil est enfoncé de 0,9 vers l'intérieur du crâne
        fond = c - d * 0.9
        # amande en deux moitiés gauche/droite séparées par une fente verticale (pupille de reptile)
        for cote in (-1, 1):
            anneau = []
            for k in range(9):
                a = -math.pi / 2 + math.pi * k / 8
                uu = cote * (0.17 + math.cos(a) * 1.75)
                vv = math.sin(a) * 1.05 * (1 - 0.3 * math.cos(a)) - 0.35 * (uu * sx) / 1.9
                anneau.append(fond + u * uu + w * vv)
            sommet = fond + u * cote * 0.75 + d * 0.75
            anneau = anneau if cote * sx > 0 else list(reversed(anneau))
            vb = [bmy.verts.new(p) for p in anneau]
            vs_ = bmy.verts.new(sommet)
            arr = bmy.verts.new(fond + u * cote * 0.6 - d * 0.6)
            for k in range(len(vb) - 1):
                bmy.faces.new((vb[k], vb[k + 1], vs_))
                bmy.faces.new((vb[k + 1], vb[k], arr))
            bmy.faces.new((vb[-1], vb[0], vs_))
            bmy.faces.new((vb[0], vb[-1], arr))
    ye = bm_objet("Yeux", bmy)
    nY = triangler_plat(ye)
    ye.data.materials.append(NEON)

    # ---------------------------------------------------------------- plaque du nom : sur la marche frontale
    incl = math.radians(16)
    nrm = Vector((0, -math.cos(incl), math.sin(incl)))
    zc = 21.9
    p, _ = coller(bvh, (0, -40, zc), (0, 1, 0))
    centre_plaque = (p if p else Vector((0, -5.6, zc))) + nrm * 0.12
    bm = bmesh.new()
    ax = Vector((1, 0, 0))
    ay = nrm.cross(ax).normalized() * -1
    boite(bm, centre_plaque + (-nrm) * 0.45, ax, ay, nrm, 4.3, 1.15, 0.45)
    me = bpy.data.meshes.new("Plaque")
    bm.to_mesh(me)
    bm.free()
    pl = bpy.data.objects.new("Plaque", me)
    bpy.context.collection.objects.link(pl)
    b = pl.modifiers.new("Biseau", "BEVEL")
    b.width = 0.12
    b.segments = 1
    bpy.context.view_layer.objects.active = pl
    bpy.ops.object.modifier_apply(modifier="Biseau")
    nP = triangler_plat(pl)
    pl.data.materials.append(PLAQUE)

    # ---------------------------------------------------------------- runes (néon)
    def bande_runes(nom, points_dirs, taille, graine):
        random.seed(graine)
        bm = bmesh.new()
        for (o_, d_) in points_dirs:
            hit, hn = coller(bvh, o_, d_)
            if hit is None:
                continue
            rune(bm, hit + hn * 0.03, hn, taille, random.randrange(len(GLYPHES)))
        me = bpy.data.meshes.new(nom)
        bm.to_mesh(me)
        bm.free()
        o = bpy.data.objects.new(nom, me)
        bpy.context.collection.objects.link(o)
        o.data.materials.append(NEON)
        return o

    base = []
    for sx in (-1, 1):
        for k in range(4):                                             # colonnes de la gueule (face avant)
            base.append(((sx * 12.6, -40, 2.4 + 2.4 * k), (0, 1, 0)))
        for k in range(2):                                             # flancs du front, sous les arcades
            base.append(((sx * (9.6 + 0.0 * k), -40, 17.0 + 2.2 * k), (0, 1, 0)))
    ru = bande_runes("Runes", base, 0.8, 7)
    v2 = []
    for sx in (-1, 1):
        for k in range(5):                                             # dessus du museau
            v2.append(((sx * 3.4, -18.0 + 2.6 * k, 45), (0, 0, -1)))
        for k in range(4):                                             # flancs extérieurs des colonnes
            v2.append(((sx * 40, 3.6, 2.4 + 2.5 * k), (-sx, 0, 0)))
        for k in range(3):                                             # branches de la mâchoire (flanc)
            v2.append(((sx * 40, -14.0 + 4.5 * k, 1.5), (-sx, 0, 0)))
    ru2 = bande_runes("Variante2_Runes", v2, 0.72, 11)
    nR, nR2 = triangler_plat(ru), triangler_plat(ru2)

    # ---------------------------------------------------------------- variante 1 : gaines d'or sur les pointes
    bmo = bmesh.new()
    for pts, r0, cotes, nl in COURBES:
        lis = [Vector(p) for p in lisse_poly(pts, nl)]
        n_ = len(lis)
        k0 = int(n_ * 0.58)
        sous = lis[k0 - 1:]

        def rr(t, i, k0=k0, n_=n_, r0=r0):
            tt = (k0 - 1 + i) / (n_ - 1)
            return r0 * max(0.04, (1 - tt)) ** 0.8 * 1.22 + 0.04
        tube(bmo, sous, rr, cotes=cotes, n_lisse=1)
    v1 = bm_objet("Variante1_CornesOr", bmo)
    nV1 = triangler_plat(v1)
    v1.data.materials.append(OR)

    # ---------------------------------------------------------------- variante 3 : couronne d'or + gemme frontale
    bmk = bmesh.new()
    for x, h in ((-5.0, 2.6), (-2.6, 3.8), (0.0, 5.0), (2.6, 3.8), (5.0, 2.6)):
        p, n = coller(bvh, (x, 0.2, 45), (0, 0, -1))
        if p:
            pointe(bmk, p - Vector((0, 0, 0.4)), p + Vector((x * 0.15, 0.5, h)), 0.8, cotes=4, tour=math.pi / 4)
    pt = centre_plaque + Vector((0, 0, 1.15 + 1.6))
    pg, ng = coller(bvh, (0, -40, pt.z), (0, 1, 0))
    pg = pg if pg else pt
    for k in range(8):                                                 # sertissure : couronne de 8 griffes autour de la gemme
        a_ = k * math.pi / 4
        o_ = pg + Vector((math.cos(a_) * 1.55, -0.1, math.sin(a_) * 1.35))
        pointe(bmk, o_ + Vector((0, 0.5, 0)), o_ + Vector((math.cos(a_) * 0.55, -0.9, math.sin(a_) * 0.55)), 0.32, cotes=4)
    v3 = bm_objet("Variante3_Couronne", bmk)
    nV3 = triangler_plat(v3)
    v3.data.materials.append(OR)
    gm = ellipsoide("Variante3_Gemme", pg + Vector((0, -0.35, 0)), (1.15, 0.8, 1.35), sub=1)
    gm.data.name = "Variante3_Gemme"
    nG = triangler_plat(gm)
    gm.data.materials.append(NEON)

    # ---------------------------------------------------------------- ombres des creux (couleur de sommet)
    occlusion(crane, bvh)
    bmc2 = bmesh.new()
    bmc2.from_mesh(crane.data)
    bmc2.from_mesh(cg.data)
    bvh2 = BVHTree.FromBMesh(bmc2)
    occlusion(cg, bvh2, force=0.6)

    # ---------------------------------------------------------------- contrôle du passage et mesures
    pieces = [crane, cg, de, ye, pl, ru, ru2, v1, v3, gm]
    hw, (y0, y1), hz, seuil = PASSAGE["demi_largeur"], PASSAGE["y"], PASSAGE["hauteur"], PASSAGE["seuil"]
    intrus = {}
    for o in pieces:
        intrus[o.name] = sum(1 for v in o.data.vertices if dans_arche(*(o.matrix_world @ v.co), 0.05))
    # contrôle plus strict : échantillonnage des FACES (pas seulement les sommets)
    faces_intrus = {}
    for o in pieces:
        c_ = 0
        for poly in o.data.polygons:
            vv = [o.matrix_world @ o.data.vertices[i].co for i in poly.vertices]
            for (a, b_) in ((1 / 3, 1 / 3), (0.5, 0.25), (0.25, 0.5), (0.25, 0.25)):
                pnt = vv[0] + (vv[1] - vv[0]) * a + (vv[2] - vv[0]) * b_
                if dans_arche(pnt.x, pnt.y, pnt.z, 0.05):
                    c_ += 1
                    break
        faces_intrus[o.name] = c_
    vs = [o.matrix_world @ v.co for o in pieces for v in o.data.vertices]
    lo = [round(min(v[i] for v in vs), 3) for i in range(3)]
    hi = [round(max(v[i] for v in vs), 3) for i in range(3)]
    base_p = [crane, cg, de, ye, pl, ru]
    vb_ = [o.matrix_world @ v.co for o in base_p for v in o.data.vertices]
    sol = [v for v in (crane.matrix_world @ w.co for w in crane.data.vertices) if v.z < 0.6]
    stats = {
        "version": "v2 (2026-12-19) — low poly à facettes, sections lofts + booléens exacts, sans remaillage",
        "unites": "studs BRUTS de la base V312 (x 0,8 = EchelleBase -> studs en jeu)",
        "largeur_totale_x": round(hi[0] - lo[0], 3),
        "largeur_totale_x_sans_variante": round(max(v.x for v in vb_) - min(v.x for v in vb_), 3),
        "triangles": {"Crane": nC, "Cornes": nCo, "Dents": nD, "Yeux": nY, "Plaque": nP, "Runes": nR,
                      "Variante1_CornesOr": nV1, "Variante2_Runes": nR2, "Variante3_Couronne": nV3, "Variante3_Gemme": nG},
        "boite": [lo, hi],
        "emprise_sol_x": [round(min(v.x for v in sol), 2), round(max(v.x for v in sol), 2)] if sol else None,
        "passage_libre": {"forme": "arche elliptique", "largeur_au_sol": 2 * hw, "hauteur_centre": hz,
                          "largeur_a_6_25_bruts": round(2 * hw * math.sqrt(1 - (6.25 / hz) ** 2), 2), "seuil": seuil,
                          "y": [y0, y1], "sommets_dans_le_passage": intrus, "faces_dans_le_passage": faces_intrus},
        "plaque": {"centre": [round(x, 3) for x in centre_plaque], "normale": [round(x, 3) for x in nrm],
                   "taille": [8.6 + 0.24, 2.3 + 0.24], "inclinaison_depuis_verticale_deg": 16},
        "ombres": "couleur de sommet « Col » (occlusion cuite) sur Crane et Cornes ; une seule couleur par MeshPart sinon",
    }
    stats["triangles"]["total_base"] = nC + nCo + nD + nY + nP + nR
    stats["triangles"]["total_toutes_variantes"] = sum(v for k, v in stats["triangles"].items() if not k.startswith("total"))
    json.dump(stats, open(os.path.join(sortie, "stats.json"), "w", encoding="utf-8"), indent=1, ensure_ascii=False)
    print("[entree_v2]", json.dumps(stats, ensure_ascii=False), flush=True)
    bpy.ops.object.select_all(action="DESELECT")
    for o in pieces:
        o.select_set(True)
    bpy.ops.export_scene.fbx(filepath=os.path.join(sortie, "EntreeCrane.fbx"), use_selection=True, apply_unit_scale=True,
                             mesh_smooth_type="FACE", object_types={"MESH"}, axis_forward="-Z", axis_up="Y",
                             colors_type="SRGB")
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(sortie, "EntreeCrane.blend"))


# ------------------------------------------------------------------------------------------------- rendus v2
def scene_crane(fichier):
    bpy.ops.wm.open_mainfile(filepath=fichier)
    sc = bpy.context.scene
    moteur(sc)
    studio(sc, fond=(0.16, 0.2, 0.3))
    for off, e, coul in (((0.55, -1.0, 0.75), 2.4, (1.0, 0.93, 0.82)), ((-1.0, 0.3, 0.45), 0.7, (0.55, 0.7, 1.0)),
                         ((0.1, 1.0, 0.8), 1.4, (1.0, 0.8, 0.55))):
        l = bpy.data.objects.new("L", bpy.data.lights.new("L", "SUN"))
        l.data.energy = e
        l.data.color = coul
        l.data.angle = math.radians(3)
        l.rotation_mode = "QUATERNION"
        l.rotation_quaternion = (-Vector(off)).to_track_quat("-Z", "Y")
        sc.collection.objects.link(l)
    mp = mat("Rempart", (0.45, 0.43, 0.4), 0.9)
    for sx in (-1, 1):
        bpy.ops.mesh.primitive_cube_add(location=(sx * 25.5, 2, 2.5))
        o = bpy.context.active_object
        o.scale = (14.5, 1.1, 2.5)
        o.data.materials.append(mp)
    personnage(0, -10, 0.45, 6.25)
    personnage(4.5, -4, 0.45, 6.25)
    sc.camera = None
    return sc


def assembler(chemins, sortie):
    import numpy as np
    imgs = [bpy.data.images.load(c) for c in chemins]
    w, h = imgs[0].size
    arr = [np.array(i.pixels[:], dtype=np.float32).reshape(h, w, 4) for i in imgs]
    sep = np.ones((h, 12, 4), dtype=np.float32)
    tout = arr[0]
    for a in arr[1:]:
        tout = np.concatenate([tout, sep, a], axis=1)
    W = tout.shape[1]
    out = bpy.data.images.new("Assemblage", W, h, alpha=True)
    out.pixels[:] = tout.ravel()
    out.filepath_raw = sortie
    out.file_format = "PNG"
    out.save()


def rendus_crane():
    os.makedirs(CAPT, exist_ok=True)
    tmp = os.path.join(CAPT, "_tmp")
    os.makedirs(tmp, exist_ok=True)
    FACE = ((0, -46, 11), (0, 0, 16), 30)
    sc = scene_crane(os.path.join(V324, "entree_crane", "EntreeCrane_v1.blend"))
    for o in bpy.data.objects:
        if o.name.startswith("Variante"):
            o.hide_render = True
    photo(sc, os.path.join(tmp, "v1_face.png"), *FACE[:2], lens=FACE[2], res=(1000, 900))
    sc = scene_crane(os.path.join(V324, "entree_crane", "EntreeCrane.blend"))
    for o in bpy.data.objects:
        if o.name.startswith("Variante"):
            o.hide_render = True
    photo(sc, os.path.join(tmp, "v2_face.png"), *FACE[:2], lens=FACE[2], res=(1000, 900))
    photo(sc, os.path.join(CAPT, "crane_v2_face.png"), *FACE[:2], lens=FACE[2], res=(1280, 1000))
    photo(sc, os.path.join(CAPT, "crane_v2_trois_quarts.png"), (-31, -36, 14), (0, -3, 15), lens=30, res=(1280, 1000))
    photo(sc, os.path.join(CAPT, "crane_v2_profil.png"), (-50, -4, 12), (0, -2, 15), lens=32, res=(1280, 900))
    for o in bpy.data.objects:
        if o.name.startswith("Variante"):
            o.hide_render = False
    photo(sc, os.path.join(tmp, "var_a.png"), (-30, -34, 17), (0, -2, 17), lens=30, res=(1000, 900))
    photo(sc, os.path.join(tmp, "var_b.png"), (26, -30, 26), (0, -2, 17), lens=30, res=(1000, 900))
    assembler([os.path.join(tmp, "var_a.png"), os.path.join(tmp, "var_b.png")], os.path.join(CAPT, "crane_v2_variantes.png"))
    assembler([os.path.join(tmp, "v1_face.png"), os.path.join(tmp, "v2_face.png")],
              os.path.join(CAPT, "crane_v1_v2_comparaison.png"))
