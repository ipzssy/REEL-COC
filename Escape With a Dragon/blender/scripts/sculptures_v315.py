# -*- coding: utf-8 -*-
"""
V315 (2026-12-19) — sculptures ORIGINALES pour la place et les bases (retours de contrôle qualité : « tête de dragon
trop cubique »). Deux modèles, chacun en plusieurs objets (= plusieurs MeshPart dans Roblox, matériaux réglés en jeu) :

  TeteDragon : « Tete » (pierre : crâne, museau, mâchoire ouverte, arcades, collerette, cou, écailles en relief),
               « Cornes » (ivoire : 2 grandes cornes courbes, 2 petites, crête, dents et crocs), « Yeux » (néon).
  Griffe     : « Griffe » (talon recourbé à facettes, ivoire) et « Socle » (pierre, doigts écailleux).

Avant du modèle = -Y de Blender (museau / pointe), haut = +Z. L'installation Studio recale le pivot (avant = -Z Roblox)
d'après la position des yeux (ou de la pointe) : aucune hypothèse sur les axes de l'export FBX.

Blender en arrière-plan uniquement :
  blender.exe -b --factory-startup -P sculptures_v315.py -- --sortie blender/sculptures
Produit TeteDragon.fbx, Griffe.fbx et un aperçu PNG de chacun (rendu Eevee, fond neutre).
"""
import bpy
import bmesh
import math
import os
import sys
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OPT = {"sortie": "."}
for i in range(0, len(argv) - 1, 2):
    OPT[argv[i].lstrip("-")] = argv[i + 1]
SORTIE = os.path.abspath(OPT["sortie"])
os.makedirs(SORTIE, exist_ok=True)


def vider():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def mat(nom, c, rough=0.8, em=None):
    m = bpy.data.materials.new(nom)
    m.use_nodes = True
    p = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    p.inputs["Base Color"].default_value = (*c, 1)
    p.inputs["Roughness"].default_value = rough
    if em:
        p.inputs["Emission Color"].default_value = (*em, 1)
        p.inputs["Emission Strength"].default_value = 4.0
    return m


def sphere(nom, loc, echelle, rot=(0, 0, 0), seg=32):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=seg // 2, location=loc, rotation=rot)
    o = bpy.context.active_object
    o.name = nom
    o.scale = echelle
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    return o


def cone(nom, base, pointe, r, seg=10, r2=0.0):
    """Cône de base -> pointe (dents, épines)."""
    b, p = Vector(base), Vector(pointe)
    d = p - b
    bpy.ops.mesh.primitive_cone_add(vertices=seg, radius1=r, radius2=r2, depth=d.length, location=(b + p) / 2)
    o = bpy.context.active_object
    o.name = nom
    o.rotation_mode = "QUATERNION"
    o.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(d.normalized())
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    return o


def corne(nom, points, r0, seg=12):
    """Corne courbe : courbe de Bézier épaissie, rayon décroissant jusqu'à la pointe, convertie en maillage."""
    cu = bpy.data.curves.new(nom, "CURVE")
    cu.dimensions = "3D"
    cu.bevel_depth = r0
    cu.bevel_resolution = 4
    cu.resolution_u = 10
    cu.use_fill_caps = True
    sp = cu.splines.new("BEZIER")
    sp.bezier_points.add(len(points) - 1)
    for k, pt in enumerate(points):
        bp = sp.bezier_points[k]
        bp.co = pt
        bp.handle_left_type = bp.handle_right_type = "AUTO"
        bp.radius = max(0.02, 1.0 - k / (len(points) - 1))
    o = bpy.data.objects.new(nom, cu)
    bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o
    o.select_set(True)
    bpy.ops.object.convert(target="MESH")
    return bpy.context.active_object


def joindre(nom, objets):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objets:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objets[0]
    bpy.ops.object.join()
    o = bpy.context.active_object
    o.name = nom
    return o


def remailler(o, voxel, adoucir=True):
    m = o.modifiers.new("Remesh", "REMESH")
    m.mode = "VOXEL"
    m.voxel_size = voxel
    m.use_smooth_shade = True
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.modifier_apply(modifier="Remesh")
    if adoucir:
        s = o.modifiers.new("Lisse", "SMOOTH")
        s.factor = 0.6
        s.iterations = 4
        bpy.ops.object.modifier_apply(modifier="Lisse")


def ecailles(o, force, taille):
    """Écailles en relief : texture de Voronoi (distance au bord) en déplacement le long des normales."""
    t = bpy.data.textures.new(o.name + "_Ecailles", "VORONOI")
    t.distance_metric = "DISTANCE"
    t.color_mode = "INTENSITY"
    t.noise_scale = taille
    t.noise_intensity = 1.0
    d = o.modifiers.new("Ecailles", "DISPLACE")
    d.texture = t
    d.texture_coords = "LOCAL"
    d.strength = force
    d.mid_level = 0.5
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.modifier_apply(modifier="Ecailles")


def alleger(o, triangles):
    n = sum(len(p.vertices) - 2 for p in o.data.polygons)
    if n > triangles:
        d = o.modifiers.new("Allege", "DECIMATE")
        d.ratio = triangles / n
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.modifier_apply(modifier="Allege")
    bpy.ops.object.shade_smooth()
    return sum(len(p.vertices) - 2 for p in o.data.polygons)


def exporter(nom, objets):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objets:
        o.select_set(True)
    chemin = os.path.join(SORTIE, nom + ".fbx")
    bpy.ops.export_scene.fbx(filepath=chemin, use_selection=True, apply_unit_scale=True, mesh_smooth_type="FACE")
    return chemin


def apercu(nom, cible, distance, hauteur):
    sc = bpy.context.scene
    for moteur in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE", "BLENDER_WORKBENCH"):
        try:
            sc.render.engine = moteur
            break
        except TypeError:
            continue
    sc.render.resolution_x, sc.render.resolution_y = 900, 700
    sc.render.film_transparent = False
    w = bpy.data.worlds.new("Monde")
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs["Color"].default_value = (0.32, 0.36, 0.42, 1)
    sc.world = w
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    sc.collection.objects.link(cam)
    cam.location = Vector(cible) + Vector((distance * 0.75, -distance, hauteur))
    cam.rotation_mode = "QUATERNION"
    cam.rotation_quaternion = (Vector(cible) - cam.location).to_track_quat("-Z", "Y")
    sc.camera = cam
    for loc, e in (((4, -6, 8), 900), ((-6, 2, 4), 300)):
        l = bpy.data.objects.new("L", bpy.data.lights.new("L", "POINT"))
        l.data.energy = e
        l.location = loc
        sc.collection.objects.link(l)
    sc.render.filepath = os.path.join(SORTIE, nom + "_apercu.png")
    bpy.ops.render.render(write_still=True)


PIERRE = mat("Pierre", (0.42, 0.40, 0.38))
IVOIRE = mat("Ivoire", (0.86, 0.80, 0.66), 0.5)
NEON = mat("Yeux", (1.0, 0.55, 0.1), 0.3, em=(1.0, 0.55, 0.1))


# ============================== TÊTE DE DRAGON ==============================
def tete():
    vider()
    global PIERRE, IVOIRE, NEON
    PIERRE = mat("Pierre", (0.42, 0.40, 0.38))
    IVOIRE = mat("Ivoire", (0.86, 0.80, 0.66), 0.5)
    NEON = mat("Yeux", (1.0, 0.55, 0.1), 0.3, em=(1.0, 0.55, 0.1))
    morceaux = [
        sphere("Crane", (0, 0.55, 0.35), (1.25, 1.45, 1.05)),
        sphere("MuseauMilieu", (0, -0.85, 0.22), (0.86, 1.25, 0.66)),
        sphere("MuseauBout", (0, -2.05, 0.12), (0.62, 0.78, 0.5)),
        sphere("Naseaux", (0, -2.55, 0.28), (0.55, 0.32, 0.3)),
        sphere("Machoire", (0, -1.0, -0.62), (0.72, 1.65, 0.3), rot=(math.radians(14), 0, 0)),
        sphere("Menton", (0, -2.45, -0.98), (0.45, 0.5, 0.26), rot=(math.radians(14), 0, 0)),
        sphere("Cou", (0, 2.1, -0.55), (1.0, 1.5, 1.05), rot=(math.radians(25), 0, 0)),
        sphere("CouBas", (0, 3.1, -1.5), (0.95, 1.1, 1.0)),
    ]
    for sx in (-1, 1):
        morceaux += [
            sphere("Arcade", (0.62 * sx, -0.25, 0.92), (0.38, 0.95, 0.26), rot=(math.radians(-10), 0, math.radians(-18 * sx))),
            sphere("Joue", (0.95 * sx, 0.45, -0.15), (0.45, 0.85, 0.6)),
            sphere("Pommette", (0.7 * sx, -1.25, 0.15), (0.3, 0.9, 0.3), rot=(0, 0, math.radians(-10 * sx))),
        ]
        # collerette : 4 lames de pierre en éventail derrière la joue
        for k in range(4):
            a = math.radians(-30 + k * 25)
            base = Vector((1.15 * sx, 1.2 + 0.25 * k, 0.1 + 0.25 * k))
            bout = base + Vector((0.85 * sx * math.cos(a), 0.9, 0.7 * math.sin(a) + 0.2))
            c = cone("Collerette", base, bout, 0.28, seg=6)
            c.scale = (1, 1, 1)
            morceaux.append(c)
    t = joindre("Tete", morceaux)
    remailler(t, 0.045)
    ecailles(t, 0.11, 0.16)
    remailler(t, 0.03, adoucir=False)
    nT = alleger(t, 16000)
    t.data.materials.append(PIERRE)

    os_ = []
    for sx in (-1, 1):
        os_.append(corne("CorneGrande", [(0.62 * sx, 0.75, 1.05), (0.95 * sx, 1.7, 1.75), (1.15 * sx, 2.9, 2.05), (1.0 * sx, 4.0, 1.6), (0.75 * sx, 4.6, 0.9)], 0.36))
        os_.append(corne("CornePetite", [(1.05 * sx, 1.1, 0.3), (1.6 * sx, 1.9, 0.5), (1.95 * sx, 2.6, 0.3)], 0.2))
        # dents du haut (vers le bas) et du bas (vers le haut), crocs à l'avant
        for k in range(6):
            y = -2.45 + k * 0.33
            zb = -0.78 - (y + 2.45) * -0.12
            x = (0.38 + 0.05 * k) * sx
            os_.append(cone("Dent", (x, y, -0.22), (x, y, -0.5 - (0.2 if k == 0 else 0.0)), 0.075, seg=6))
            os_.append(cone("DentBas", (x * 0.95, y + 0.1, zb - 0.1), (x * 0.95, y + 0.1, zb + 0.22), 0.06, seg=6))
        os_.append(cone("Croc", (0.46 * sx, -2.2, -0.15), (0.5 * sx, -2.28, -0.85), 0.12, seg=8))
        os_.append(cone("CorneNez", (0.22 * sx, -2.2, 0.55), (0.3 * sx, -1.95, 1.05), 0.12, seg=6))
        os_.append(cone("Sourcil", (0.75 * sx, 0.1, 1.0), (1.05 * sx, 0.75, 1.45), 0.13, seg=6))
    for k in range(6):  # crête dorsale du crâne vers le cou
        y = 0.4 + k * 0.55
        z = 1.35 - k * 0.22
        os_.append(cone("Crete", (0, y, z - 0.25), (0, y + 0.35, z + 0.45 - k * 0.05), 0.2, seg=6))
    c = joindre("Cornes", os_)
    nC = alleger(c, 6000)
    c.data.materials.append(IVOIRE)

    yeux = [sphere("Oeil", (0.7 * sx, -0.5, 0.6), (0.17, 0.32, 0.11), rot=(0, 0, math.radians(-25 * sx)), seg=16) for sx in (-1, 1)]
    y = joindre("Yeux", yeux)
    y.data.materials.append(NEON)
    exporter("TeteDragon", [t, c, y])
    print("TETE triangles", nT, nC)
    apercu("TeteDragon", (0, 0.4, 0.4), 7.5, 3.0)


# ============================== GRIFFE ==============================
def griffe():
    vider()
    pierre = mat("Pierre", (0.42, 0.40, 0.38))
    ivoire = mat("Ivoire", (0.86, 0.80, 0.66), 0.5)
    # talon recourbé vers -Y : courbe épaissie à facettes
    g = corne("Griffe", [(0, 0.2, 0.6), (0, 0.15, 1.8), (0, -0.35, 2.8), (0, -1.15, 3.3), (0, -1.75, 3.05)], 0.42, seg=6)
    cu_n = alleger(g, 2500)
    g.data.materials.append(ivoire)
    doigt = [
        sphere("Doigt", (0, 0.25, 0.35), (0.62, 0.85, 0.5)),
        sphere("Phalange", (0, 0.95, 0.2), (0.5, 0.7, 0.38)),
        sphere("Base", (0, 0.6, 0.05), (0.85, 1.25, 0.22)),
    ]
    s = joindre("Socle", doigt)
    remailler(s, 0.04)
    ecailles(s, 0.035, 0.16)
    nS = alleger(s, 4000)
    s.data.materials.append(pierre)
    exporter("Griffe", [g, s])
    print("GRIFFE triangles", cu_n, nS)
    apercu("Griffe", (0, -0.3, 1.6), 5.0, 1.5)


tete()
griffe()
print("FIN", SORTIE)
