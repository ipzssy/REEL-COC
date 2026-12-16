# -*- coding: utf-8 -*-
"""
Colisée des Blasons — MAQUETTE ARTISTIQUE PROVISOIRE (préparation de l'arène, rien n'est intégré au jeu).

Blender en arrière-plan UNIQUEMENT :
  "C:/Program Files/Blender Foundation/Blender 4.5/blender.exe" -b --factory-startup -P arene_colisee.py -- \
      --sortie <dossier> [--vues aerienne,entree,piste,loge,depuis_loge] [--res 1600x900] [--echantillons 64] \
      [--blend <fichier.blend>]

Échelle : 1 unité Blender = 1 stud. Origine = centre de la piste ; +Y = nord (= +Z de Roblox), +X = est.
Position proposée dans le monde Roblox : (0, 0, 380). Emprise : x ±75, y -95 … +95 (150 × 190 studs).
Style : low-poly à facettes (ombrage plat), cohérent avec blender/scripts/lib_facette.py et les dragons de la phase 3.
Les deux combattants et les statues réutilisent les VRAIS modèles de la phase 3 (fichiers .blend lus, jamais modifiés).
"""
import bpy
import bmesh
import math
import os
import random
import sys
from mathutils import Vector, Matrix, Euler

# ------------------------------------------------------------------------------------------------ arguments
argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OPT = {"sortie": None, "vues": "aerienne,entree,piste,loge,depuis_loge", "res": "800x450", "echantillons": "24",
       "blend": None}
for i in range(0, len(argv) - 1, 2):
    OPT[argv[i].lstrip("-")] = argv[i + 1]
RES = tuple(int(v) for v in OPT["res"].split("x"))
ICI = os.path.dirname(os.path.abspath(__file__))
PROJET = os.path.abspath(os.path.join(ICI, "..", ".."))
DRAGONS = os.path.join(PROJET, "blender", "dragons_v3")
rng = random.Random(380)

# ------------------------------------------------------------------------------------------------ scène vide
bpy.ops.wm.read_factory_settings(use_empty=True)
SC = bpy.context.scene
COL = SC.collection


def materiau(nom, couleur, rough=0.85, metal=0.0, emission=None, force=0.0, alpha=1.0):
    m = bpy.data.materials.new(nom)
    m.use_nodes = True
    p = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    p.inputs["Base Color"].default_value = (*couleur, 1.0)
    p.inputs["Roughness"].default_value = rough
    p.inputs["Metallic"].default_value = metal
    if emission:
        p.inputs["Emission Color"].default_value = (*emission, 1.0)
        p.inputs["Emission Strength"].default_value = force
    if alpha < 1.0:
        p.inputs["Alpha"].default_value = alpha
        try:
            m.surface_render_method = "BLENDED"
        except Exception:
            m.blend_method = "BLEND"
    m.diffuse_color = (*couleur, 1.0)
    return m


M = {
    "pierre": materiau("PierreOcre", (0.62, 0.47, 0.32)),
    "pierre2": materiau("PierreOcreClaire", (0.74, 0.60, 0.42)),
    "pierre_sombre": materiau("PierreSombre", (0.24, 0.20, 0.19)),
    "creux": materiau("CreuxArcades", (0.05, 0.035, 0.03)),
    "dalle": materiau("Dallage", (0.50, 0.45, 0.40)),
    "sable": materiau("SablePiste", (0.80, 0.66, 0.44), rough=0.95),
    "bronze": materiau("Bronze", (0.50, 0.30, 0.12), rough=0.35, metal=0.9),
    "or": materiau("Or", (0.95, 0.68, 0.22), rough=0.25, metal=1.0),
    "tuile": materiau("TuileRouge", (0.52, 0.10, 0.07), rough=0.6),
    "rouge": materiau("Banniere", (0.62, 0.04, 0.05), rough=0.7),
    "bleu": materiau("BanniereNuit", (0.06, 0.12, 0.42), rough=0.7),
    "ivoire": materiau("Ivoire", (0.88, 0.82, 0.68), rough=0.5),
    "bois": materiau("Bois", (0.30, 0.17, 0.08)),
    "fer": materiau("Fer", (0.12, 0.12, 0.13), rough=0.4, metal=0.8),
    "herbe": materiau("Herbe", (0.20, 0.42, 0.14), rough=1.0),
    "herbe2": materiau("HerbeSombre", (0.11, 0.30, 0.10), rough=1.0),
    "roc": materiau("Roc", (0.38, 0.36, 0.40)),
    "neige": materiau("Neige", (0.92, 0.94, 0.98)),
    "pin": materiau("Pin", (0.06, 0.24, 0.12)),
    "feu": materiau("Feu", (1.0, 0.45, 0.08), emission=(1.0, 0.42, 0.06), force=30.0),
    "braise": materiau("Braise", (1.0, 0.25, 0.03), emission=(1.0, 0.22, 0.02), force=12.0),
    "oeil": materiau("OeilBraise", (1.0, 0.35, 0.0), emission=(1.0, 0.30, 0.0), force=45.0),
    "rune": materiau("Rune", (0.25, 0.85, 1.0), emission=(0.20, 0.80, 1.0), force=14.0),
    "rune_or": materiau("RuneOr", (1.0, 0.75, 0.25), emission=(1.0, 0.70, 0.20), force=12.0),
    "rune_rouge": materiau("Telegraphe", (1.0, 0.1, 0.05), emission=(1.0, 0.08, 0.03), force=16.0),
    "reflet": materiau("MarqueReflet", (0.55, 0.95, 1.0), emission=(0.45, 0.95, 1.0), force=20.0),
    "fenetre": materiau("FenetreChaude", (1.0, 0.6, 0.25), emission=(1.0, 0.55, 0.2), force=8.0),
    "lune": materiau("RuneLune", (0.5, 0.6, 1.0), emission=(0.45, 0.55, 1.0), force=14.0),
    "barriere": materiau("BarriereRunique", (0.3, 0.85, 1.0), emission=(0.3, 0.85, 1.0), force=1.5, alpha=0.07),
}
TISSUS = [materiau("Tissu%d" % i, c, rough=0.9) for i, c in enumerate(
    [(0.70, 0.06, 0.06), (0.90, 0.62, 0.10), (0.10, 0.25, 0.70), (0.12, 0.50, 0.18), (0.45, 0.12, 0.55),
     (0.85, 0.85, 0.80), (0.08, 0.55, 0.60), (0.85, 0.35, 0.08)])]
PEAUX = [materiau("Tete%d" % i, c, rough=0.8) for i, c in enumerate(
    [(0.98, 0.80, 0.30), (0.85, 0.62, 0.45), (0.55, 0.38, 0.25), (0.95, 0.85, 0.70)])]


# ------------------------------------------------------------------------------------------------ constructeur
class B:
    """Accumule la géométrie d'un groupe dans un seul bmesh (peu d'objets = rendu et import Roblox légers)."""

    def __init__(self, nom):
        self.nom, self.bm, self.mats, self.idx = nom, bmesh.new(), [], {}

    def mi(self, m):
        if m.name not in self.idx:
            self.idx[m.name] = len(self.mats)
            self.mats.append(m)
        return self.idx[m.name]

    def _tag(self, verts, m):
        i = self.mi(m)
        for f in {f for v in verts for f in v.link_faces}:
            f.material_index = i

    def cube(self, m, c, t, rot=(0, 0, 0)):
        r = bmesh.ops.create_cube(self.bm, size=1.0, matrix=Matrix.LocRotScale(Vector(c), Euler(rot), Vector(t)))
        self._tag(r["verts"], m)

    def cone(self, m, c, r1, r2, h, seg=8, rot=(0, 0, 0), echelle=(1, 1, 1)):
        mat = Matrix.LocRotScale(Vector(c), Euler(rot), Vector(echelle))
        r = bmesh.ops.create_cone(self.bm, cap_ends=True, cap_tris=False, segments=seg, radius1=r1, radius2=r2,
                                  depth=h, matrix=mat)
        self._tag(r["verts"], m)

    def ico(self, m, c, r, sub=1, echelle=(1, 1, 1), rot=(0, 0, 0)):
        mat = Matrix.LocRotScale(Vector(c), Euler(rot), Vector(echelle))
        res = bmesh.ops.create_icosphere(self.bm, subdivisions=sub, radius=r, matrix=mat)
        self._tag(res["verts"], m)

    def loft(self, m, sections, caps=True):
        i = self.mi(m)
        anneaux = [[self.bm.verts.new(p) for p in s] for s in sections]
        n = len(sections[0])
        for a, b in zip(anneaux, anneaux[1:]):
            for k in range(n):
                f = self.bm.faces.new([a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]])
                f.material_index = i
        if caps:
            for ring in (list(reversed(anneaux[0])), anneaux[-1]):
                try:
                    self.bm.faces.new(ring).material_index = i
                except ValueError:
                    pass

    def prisme(self, m, pts, mat, ep):
        """Polygone 2D (u, v) dans le plan local XZ, extrudé de `ep` selon Y local, puis placé par `mat`."""
        av = [mat @ Vector((u, -ep / 2, v)) for u, v in pts]
        ar = [mat @ Vector((u, ep / 2, v)) for u, v in pts]
        self.loft(m, [av, ar])

    def secteur(self, m, r0, r1, z0, z1, a0, a1, seg):
        sec = []
        for k in range(seg + 1):
            a = a0 + (a1 - a0) * k / seg
            c, s = math.cos(a), math.sin(a)
            sec.append([Vector((r0 * c, r0 * s, z0)), Vector((r1 * c, r1 * s, z0)),
                        Vector((r1 * c, r1 * s, z1)), Vector((r0 * c, r0 * s, z1))])
        self.loft(m, sec)

    def tube(self, m, pts, rayons, seg=6):
        pts = [Vector(p) for p in pts]
        sections = []
        for k, p in enumerate(pts):
            d = (pts[min(k + 1, len(pts) - 1)] - pts[max(k - 1, 0)]).normalized()
            ref = Vector((0, 0, 1)) if abs(d.z) < 0.9 else Vector((1, 0, 0))
            u = d.cross(ref).normalized()
            v = d.cross(u).normalized()
            r = max(rayons[k], 0.04)
            sections.append([p + r * (math.cos(2 * math.pi * j / seg) * u + math.sin(2 * math.pi * j / seg) * v)
                             for j in range(seg)])
        self.loft(m, sections)

    def fin(self):
        bmesh.ops.recalc_face_normals(self.bm, faces=self.bm.faces[:])
        me = bpy.data.meshes.new(self.nom)
        self.bm.to_mesh(me)
        self.bm.free()
        for m in self.mats:
            me.materials.append(m)
        ob = bpy.data.objects.new(self.nom, me)
        COL.objects.link(ob)
        return ob


def lumiere(nom, pos, couleur=(1.0, 0.55, 0.2), energie=3000.0, rayon=1.0):
    l = bpy.data.lights.new(nom, "POINT")
    l.color, l.energy, l.shadow_soft_size = couleur, energie, rayon
    o = bpy.data.objects.new(nom, l)
    o.location = pos
    COL.objects.link(o)
    return o


def polaire(r, a, z=0.0):
    return Vector((r * math.cos(a), r * math.sin(a), z))


def tangent(a):
    """Matrice qui place le plan local XZ tangent au cercle à l'angle a (Y local = vers l'extérieur)."""
    return Matrix.Rotation(a - math.pi / 2, 4, "Z")


# ------------------------------------------------------------------------------------------------ dimensions
R_PISTE = 36.0
R_PODIUM = 38.0
H_PODIUM = 4.0
RANGS = 7
PROF_RANG, H_RANG = 4.0, 2.4
R_MUR_INT, R_MUR_EXT, H_MUR = 66.0, 70.0, 30.0
SUD, NORD, EST, OUEST = -math.pi / 2, math.pi / 2, 0.0, math.pi
z_rang = lambda k: H_PODIUM + H_RANG * (k + 1)


def ouvertures(r, k):
    """Intervalles angulaires libres (portes et loge) pour un rang de rayon r."""
    ouv = [(SUD, math.asin(11.0 / r) + 0.01), (EST, math.asin(8.0 / r) + 0.01), (OUEST, math.asin(8.0 / r) + 0.01)]
    if k >= 3:
        ouv.append((NORD, math.asin(15.0 / r) + 0.01))
    return ouv


def intervalles_pleins(r, k):
    ouv = sorted(((c - h) % (2 * math.pi), (c + h) % (2 * math.pi)) for c, h in ouvertures(r, k))
    pleins = []
    for (d0, f0), (d1, f1) in zip(ouv, ouv[1:] + [(ouv[0][0] + 2 * math.pi, 0)]):
        pleins.append((f0, d1))
    return pleins


# ------------------------------------------------------------------------------------------------ sol et paysage
def paysage():
    b = B("Paysage")
    b.cone(M["herbe"], (0, 0, -0.6), 700, 700, 1.0, seg=40)
    # parvis (60 × 30) et allée monumentale vers le village (sud)
    b.cube(M["dalle"], (0, -110, -0.05), (64, 34, 0.3))
    b.cube(M["dalle"], (0, -200, -0.08), (26, 150, 0.3))
    for y in range(-270, -126, 12):
        b.cube(M["pierre_sombre"], (13.6, y, 0.1), (1.2, 11.5, 0.5))
        b.cube(M["pierre_sombre"], (-13.6, y, 0.1), (1.2, 11.5, 0.5))
    # relief : collines et montagnes à facettes (fond), forêt de pins
    for k in range(26):
        a = rng.uniform(0.15, math.pi - 0.15) if k < 18 else rng.uniform(-0.6, 0.6) + (0 if k % 2 else math.pi)
        r = rng.uniform(330, 520)
        h = rng.uniform(70, 190)
        c = polaire(r, a, h / 2 - 5)
        b.cone(M["roc"], c, rng.uniform(70, 130), 0, h, seg=rng.choice([5, 6, 7]), rot=(0, 0, rng.uniform(0, 6)))
        if h > 130:
            b.cone(M["neige"], c + Vector((0, 0, h * 0.32)), rng.uniform(70, 130) * 0.36 * 0.9, 0, h * 0.36,
                   seg=6, rot=(0, 0, rng.uniform(0, 6)))
    for k in range(260):
        a = rng.uniform(0, 2 * math.pi)
        r = rng.uniform(95, 300)
        p = polaire(r, a)
        if abs(p.x) < 40 and p.y < -80:
            continue  # garder l'allée et le parvis dégagés
        h = rng.uniform(9, 20)
        b.cube(M["bois"], (p.x, p.y, 1), (1, 1, 2))
        b.cone(M["pin"] if k % 3 else M["herbe2"], (p.x, p.y, 1.5 + h / 2), h * 0.32, 0, h, seg=5,
               rot=(0, 0, rng.uniform(0, 3)))
    b.fin()


# ------------------------------------------------------------------------------------------------ piste et runes
def piste():
    b = B("Piste")
    b.cone(M["sable"], (0, 0, -0.25), R_PISTE, R_PISTE, 0.5, seg=48)
    # podium (mur de piste) + chaperon de bronze, interrompu aux portes
    for a0, a1 in intervalles_pleins(R_PODIUM, 0):
        n = max(2, int((a1 - a0) / 0.08))
        b.secteur(M["pierre_sombre"], R_PISTE, R_PODIUM, 0, H_PODIUM, a0, a1, n)
        b.secteur(M["bronze"], R_PISTE - 0.3, R_PODIUM + 0.2, H_PODIUM, H_PODIUM + 0.5, a0, a1, n)
    b.fin()

    r = B("Runes")
    for rr, larg, m in ((28.0, 0.9, M["rune"]), (12.0, 0.7, M["rune_or"])):
        r.secteur(m, rr - larg / 2, rr + larg / 2, 0.02, 0.12, 0, 2 * math.pi, 64)
        r.secteur(m, rr + 2.2, rr + 2.6, 0.02, 0.10, 0, 2 * math.pi, 64)
    # glyphes runiques originaux entre les deux cercles extérieurs
    formes = [
        [(-0.5, 0), (0.5, 0), (0.5, 0.25), (0.15, 0.25), (0.15, 1.6), (-0.15, 1.6), (-0.15, 0.25), (-0.5, 0.25)],
        [(0, 0), (0.7, 0.8), (0, 1.6), (-0.7, 0.8)],
        [(-0.6, 0), (-0.3, 0), (0, 0.9), (0.3, 0), (0.6, 0), (0.1, 1.6), (-0.1, 1.6)],
        [(-0.5, 0), (0.5, 0), (0.5, 0.3), (-0.2, 0.3), (0.5, 1.3), (0.5, 1.6), (-0.5, 1.6), (-0.5, 1.3), (0.2, 1.3), (-0.5, 0.3)],
    ]
    for k in range(36):
        a = 2 * math.pi * k / 36
        mat = Matrix.Translation(polaire(29.2, a, 0.08)) @ Matrix.Rotation(a - math.pi / 2, 4, "Z") \
            @ Matrix.Rotation(-math.pi / 2, 4, "X") @ Matrix.Translation((0, 0, -0.8))
        r.prisme(M["rune"], formes[k % 4], mat, 0.1)
    # blason central : écu à chevron et tête de dragon stylisée
    ecu = [(-4.5, 3.5), (4.5, 3.5), (4.5, -0.5), (0, -5.5), (-4.5, -0.5)]
    r.prisme(M["rune_or"], [(x, y) for x, y in ecu], Matrix.Rotation(math.pi / 2, 4, "X") @ Matrix.Translation((0, 0.06, 0)), 0.12)
    tete = [(-2.2, -1.5), (0, -3.4), (2.2, -1.5), (2.8, 1.8), (1.2, 0.6), (0, 1.4), (-1.2, 0.6), (-2.8, 1.8)]
    r.prisme(M["braise"], tete, Matrix.Translation((0, 0, 0.14)) @ Matrix.Rotation(math.pi / 2, 4, "X"), 0.1)
    # plots de départ : Aube (est, soleil d'or) et Crépuscule (ouest, lune bleue)
    for x, m in ((18.0, M["rune_or"]), (-18.0, M["lune"])):
        b2 = (x, 0, 0.3)
        r.cone(M["pierre2"], b2, 5.2, 4.6, 0.6, seg=8)
        r.secteur(m, 3.6, 4.2, 0.62, 0.72, 0, 2 * math.pi, 16)
        for k in range(8):
            a = 2 * math.pi * k / 8
            r.prisme(m, [(-0.35, 0), (0.35, 0), (0, 1.3)], Matrix.Translation(polaire(1.2, a, 0.7) + Vector((x, 0, 0)))
                     @ Matrix.Rotation(a - math.pi / 2, 4, "Z") @ Matrix.Rotation(-math.pi / 2, 4, "X"), 0.08)
    r.fin()

    # barrière runique translucide (pendant un duel)
    br = B("BarriereRunique")
    br.secteur(M["barriere"], R_PISTE - 0.2, R_PISTE, 4.5, 26, 0, 2 * math.pi, 48)
    br.fin()


# ------------------------------------------------------------------------------------------------ gradins et public
def gradins():
    g = B("Gradins")
    for k in range(RANGS):
        r0, r1 = R_PODIUM + PROF_RANG * k, R_PODIUM + PROF_RANG * (k + 1)
        for a0, a1 in intervalles_pleins((r0 + r1) / 2, k):
            n = max(2, int((a1 - a0) / 0.07))
            g.secteur(M["pierre2"] if k % 2 else M["pierre"], r0, r1, 0, z_rang(k), a0, a1, n)
            g.secteur(M["pierre_sombre"], r0, r0 + 0.5, z_rang(k), z_rang(k) + 0.25, a0, a1, n)
    # escaliers rayonnants (repères) tous les 30°
    for k in range(12):
        a = math.radians(15 + 30 * k)
        if any(abs(((a - c + math.pi) % (2 * math.pi)) - math.pi) < h + 0.05 for c, h in ouvertures(50, 6)):
            continue
        for j in range(RANGS):
            r = R_PODIUM + PROF_RANG * (j + 0.5)
            g.cube(M["pierre_sombre"], polaire(r, a, z_rang(j) + 0.15), (PROF_RANG, 1.6, 0.3), rot=(0, 0, a))
    g.fin()

    p = B("Spectateurs")
    nb = 0
    for k in range(RANGS):
        r = R_PODIUM + PROF_RANG * k + 2.2
        z = z_rang(k)
        n = int(2 * math.pi * r / 2.3)
        pleins = intervalles_pleins(r, k)
        for j in range(n):
            a = 2 * math.pi * j / n + (0.5 * k)
            a %= 2 * math.pi
            if not any(a0 <= a <= a1 or a0 <= a + 2 * math.pi <= a1 for a0, a1 in pleins):
                continue
            if rng.random() < 0.18:
                continue
            nb += 1
            base = polaire(r + rng.uniform(-0.3, 0.3), a, z)
            tissu = rng.choice(TISSUS)
            p.cone(tissu, base + Vector((0, 0, 1.15)), 0.8, 0.42, 2.3, seg=6, rot=(0, 0, a))
            p.ico(rng.choice(PEAUX), base + Vector((0, 0, 2.75)), 0.58, sub=1)
            vers = Vector((-math.cos(a), -math.sin(a), 0))  # vers la piste
            if rng.random() < 0.35:  # bras levés (acclamation)
                for s in (-1, 1):
                    lat = Vector((-math.sin(a), math.cos(a), 0)) * 0.55 * s
                    p.tube(tissu, [base + lat + Vector((0, 0, 2.0)), base + lat * 1.5 + vers * 0.3 + Vector((0, 0, 3.4))],
                           [0.2, 0.15], seg=4)
            if rng.random() < 0.07:  # fanion agité
                hampe = base + vers * 0.6 + Vector((0, 0, 2.4))
                p.tube(M["bois"], [hampe, hampe + Vector((0, 0, 2.6))], [0.06, 0.05], seg=4)
                p.prisme(rng.choice([M["rouge"], TISSUS[1]]), [(0, 0), (1.6, 0.4), (0, 1.0)],
                         Matrix.Translation(hampe + Vector((0, 0, 1.5))) @ Matrix.Rotation(a + rng.uniform(-1, 1), 4, "Z"), 0.05)
    p.fin()
    print("SPECTATEURS", nb)


# ------------------------------------------------------------------------------------------------ banniere
def banniere(b, m, haut, larg, long, mat, embleme=True):
    """Bannière à queue d'aronde, légère ondulation, emblème doré (losange + crocs)."""
    sections = []
    n = 6
    for i in range(n + 1):
        v = -long * i / n
        ond = 0.35 * math.sin(i * 1.3)
        sections.append([mat @ Vector((-larg / 2, ond, v)), mat @ Vector((larg / 2, ond, v))])
    i_m = b.mi(m)
    vs = [[b.bm.verts.new(p) for p in s] for s in sections]
    for a, c in zip(vs, vs[1:]):
        b.bm.faces.new([a[0], a[1], c[1], c[0]]).material_index = i_m
    bout = b.bm.verts.new(mat @ Vector((0, 0.35 * math.sin(n * 1.3), -long * 0.82)))
    b.bm.faces.new([vs[-1][0], vs[-1][1], bout]).material_index = i_m
    b.tube(M["or"], [mat @ Vector((-larg / 2 - 0.4, 0, 0.2)), mat @ Vector((larg / 2 + 0.4, 0, 0.2))], [0.18, 0.18], seg=5)
    if embleme:
        y = 0.35 * math.sin(2 * 1.3) - 0.12
        c = -long * 0.38
        e = larg * 0.28
        b.prisme(M["or"], [(0, c - e * 1.2), (e, c), (0, c + e * 1.2), (-e, c)], mat @ Matrix.Translation((0, y, 0)), 0.1)
        b.prisme(M["or"], [(-e * 0.9, c + e * 1.5), (-e * 0.2, c + e * 0.9), (-e * 0.5, c + e * 2.2)], mat @ Matrix.Translation((0, y, 0)), 0.1)
        b.prisme(M["or"], [(e * 0.9, c + e * 1.5), (e * 0.2, c + e * 0.9), (e * 0.5, c + e * 2.2)], mat @ Matrix.Translation((0, y, 0)), 0.1)


def brasero(b, pos, taille=1.0, lum=True, energie=2500.0):
    x, y, z = pos
    s = taille
    for k in range(3):
        a = 2 * math.pi * k / 3
        b.tube(M["fer"], [(x + 1.3 * s * math.cos(a), y + 1.3 * s * math.sin(a), z),
                          (x + 0.6 * s * math.cos(a), y + 0.6 * s * math.sin(a), z + 2.6 * s)], [0.15 * s, 0.12 * s], seg=4)
    b.cone(M["bronze"], (x, y, z + 3.0 * s), 0.6 * s, 1.7 * s, 1.0 * s, seg=8)
    b.cone(M["braise"], (x, y, z + 3.45 * s), 1.5 * s, 1.5 * s, 0.1, seg=8)
    for k in range(5):
        a = 2 * math.pi * k / 5 + rng.uniform(0, 1)
        h = rng.uniform(1.6, 3.0) * s
        b.cone(M["feu"], (x + 0.55 * s * math.cos(a), y + 0.55 * s * math.sin(a), z + 3.5 * s + h / 2),
               0.55 * s, 0, h, seg=4, rot=(rng.uniform(-0.2, 0.2), rng.uniform(-0.2, 0.2), a))
    b.cone(M["feu"], (x, y, z + 3.5 * s + 2.2 * s), 0.8 * s, 0, 4.4 * s, seg=5)
    if lum:
        lumiere("Feu", (x, y, z + 5.5 * s), energie=energie * s, rayon=1.0)


# ------------------------------------------------------------------------------------------------ mur extérieur
def mur():
    b = B("MurExterieur")
    ban = B("Bannieres")
    pleins = intervalles_pleins(R_MUR_INT + 1, 6)
    seg_mur = 56
    # fond sombre des arcades + mur intérieur
    for a0, a1 in [(0, 2 * math.pi)]:
        b.secteur(M["creux"], R_MUR_INT + 1.5, R_MUR_EXT - 1.0, 0, H_MUR - 2, a0, a1, seg_mur)
    for a0, a1 in intervalles_pleins(R_MUR_INT, 6):
        n = max(2, int((a1 - a0) / 0.06))
        b.secteur(M["pierre"], R_MUR_INT, R_MUR_INT + 1.5, z_rang(6) - 0.5, H_MUR, a0, a1, n)
    # bandeaux horizontaux
    for z0, z1, m in ((0, 1.6, M["pierre_sombre"]), (13.2, 15.4, M["pierre2"]), (H_MUR - 3, H_MUR, M["pierre2"])):
        b.secteur(m, R_MUR_EXT - 1.2, R_MUR_EXT + 0.6, z0, z1, 0, 2 * math.pi, seg_mur)
    # frise d'écailles de bronze sur le bandeau médian
    for k in range(seg_mur * 3):
        a = 2 * math.pi * (k + 0.5) / (seg_mur * 3)
        b.prisme(M["bronze"], [(-0.9, 0), (0.9, 0), (0, -1.6)],
                 Matrix.Translation(polaire(R_MUR_EXT + 0.7, a, 13.4)) @ tangent(a), 0.25)
    # arcades : piliers + écoinçons en arc brisé sur deux niveaux
    n_arc = seg_mur
    for k in range(n_arc):
        a = 2 * math.pi * k / n_arc
        da = 2 * math.pi / n_arc
        b.cube(M["pierre"], polaire(R_MUR_EXT - 0.2, a, H_MUR / 2), (2.6, 2.4, H_MUR), rot=(0, 0, a))
        larg = 2 * R_MUR_EXT * math.sin(da / 2) - 2.6
        for z0, z1 in ((1.6, 13.2), (15.4, H_MUR - 3)):
            ressaut = z0 + (z1 - z0) * 0.55
            pts = [(-larg / 2, ressaut)]
            for j in range(1, 8):
                t = j / 8
                ang = math.pi * t
                pts.append((-larg / 2 * math.cos(ang), ressaut + (z1 - ressaut - 0.8) * math.sin(ang) ** 0.7))
            pts += [(larg / 2, ressaut), (larg / 2, z1), (-larg / 2, z1)]
            b.prisme(M["pierre"], pts, Matrix.Translation(polaire(R_MUR_EXT - 0.4, a + da / 2)) @ tangent(a + da / 2), 1.4)
        if k % 4 == 2:
            banniere(ban, M["rouge"] if k % 8 == 2 else M["bleu"], 0, 4.5, 11.5,
                     Matrix.Translation(polaire(R_MUR_EXT + 1.3, a + da / 2, H_MUR - 3.2)) @ tangent(a + da / 2))
    # merlons (créneaux)
    for k in range(n_arc * 2):
        a = 2 * math.pi * (k + 0.25) / (n_arc * 2)
        b.cube(M["pierre2"], polaire(R_MUR_EXT - 1.0, a, H_MUR + 1.2), (2.4, 2.0, 2.4), rot=(0, 0, a))
    b.secteur(M["pierre_sombre"], R_MUR_INT, R_MUR_EXT + 0.6, H_MUR - 0.2, H_MUR, 0, 2 * math.pi, seg_mur)
    # bannières intérieures au-dessus du dernier rang
    for k in range(16):
        a = 2 * math.pi * (k + 0.5) / 16
        if any(abs(((a - c + math.pi) % (2 * math.pi)) - math.pi) < h + 0.1 for c, h in ouvertures(66, 6)):
            continue
        banniere(ban, M["rouge"] if k % 2 else TISSUS[1], 0, 4.0, 7.5,
                 Matrix.Translation(polaire(R_MUR_INT - 0.4, a, H_MUR - 0.5)) @ tangent(a + math.pi))
    b.fin()
    ban.fin()


def tours():
    b = B("Tours")
    ban = B("BannieresTours")
    for k in range(4):
        a = math.radians(45 + 90 * k)
        c = polaire(R_MUR_EXT - 1, a)
        b.cone(M["pierre"], c + Vector((0, 0, 22)), 9.5, 8.6, 44, seg=8, rot=(0, 0, a))
        for z in (1, 15, 30, 43.5):
            b.cone(M["pierre2"], c + Vector((0, 0, z)), 10.2, 10.2, 1.6, seg=8, rot=(0, 0, a))
        for j in range(8):  # merlons
            aj = 2 * math.pi * j / 8 + a
            b.cube(M["pierre2"], c + polaire(9.6, aj, 45.2), (2.2, 1.6, 2.4), rot=(0, 0, aj))
        b.cone(M["tuile"], c + Vector((0, 0, 54)), 10.5, 0, 18, seg=8, rot=(0, 0, a + math.pi / 8))
        b.cone(M["or"], c + Vector((0, 0, 65)), 0.7, 0, 6, seg=6)
        b.ico(M["or"], c + Vector((0, 0, 63.2)), 0.9, sub=1)
        # fenêtres-meurtrières éclairées
        for z in (8, 22, 36):
            for j in range(4):
                aj = a + math.pi / 4 * (2 * j + 1) / 2
                b.cube(M["fenetre"], c + polaire(8.9, aj, z), (0.9, 0.5, 3.2), rot=(0, 0, aj))
        # fanion au sommet
        hampe = c + Vector((0, 0, 67))
        b.tube(M["fer"], [hampe, hampe + Vector((0, 0, 7))], [0.15, 0.1], seg=4)
        ban.prisme(M["rouge"], [(0, 0), (6.5, -0.6), (4.5, -1.4), (6.8, -2.6), (0, -2.6)],
                   Matrix.Translation(hampe + Vector((0, 0, 6.8))) @ Matrix.Rotation(a + 2.0, 4, "Z"), 0.08)
        # grande bannière sur la face extérieure
        banniere(ban, M["rouge"], 0, 6, 20, Matrix.Translation(c + polaire(9.4, a, 41)) @ tangent(a))
        brasero(b, tuple(c + polaire(6.5, a + math.pi, 44.4)), 0.9, energie=2500)
    b.fin()
    ban.fin()


# ------------------------------------------------------------------------------------------------ la gueule (porte d'Honneur)
def gueule():
    """Entrée sud : tête de dragon de pierre gueule ouverte ; la langue = tapis rouge de l'allée."""
    g = B("Gueule")
    y0 = -R_MUR_EXT + 2  # façade
    def sec(y, l, zb, zt, bec=0.0):
        """Section octogonale aplatie (largeur l, de zb à zt) à la profondeur y."""
        h = zt - zb
        return [Vector((x, y, z)) for x, z in (
            (-l * 0.30, zb), (l * 0.30, zb), (l * 0.5, zb + h * 0.28), (l * 0.5, zb + h * 0.62),
            (l * 0.28 + bec, zt), (-l * 0.28 - bec, zt), (-l * 0.5, zb + h * 0.62), (-l * 0.5, zb + h * 0.28))]
    # crâne (derrière les yeux) et museau supérieur qui s'avance au-dessus de l'entrée
    g.loft(M["pierre"], [sec(y0 + 8, 44, 17, 46), sec(y0 - 2, 42, 17, 47), sec(y0 - 10, 36, 17.5, 41),
                         sec(y0 - 20, 27, 18.5, 33), sec(y0 - 27, 21, 19, 29), sec(y0 - 30, 15, 20, 26)])
    # mâchoire inférieure = plateforme d'entrée (rampe), bords relevés
    g.loft(M["pierre_sombre"], [sec(y0 + 4, 40, -0.5, 4), sec(y0 - 12, 34, -0.5, 4.5), sec(y0 - 24, 25, -0.5, 4),
                                sec(y0 - 29, 17, -0.5, 3)])
    # joues / charnière de la mâchoire
    for s in (-1, 1):
        g.loft(M["pierre"], [[Vector((s * x, y, z)) for x, y, z in ((19, y0 + 6, 2), (23, y0 + 6, 2), (23, y0 + 6, 24),
                                                                     (19, y0 + 6, 24))],
                              [Vector((s * x, y, z)) for x, y, z in ((16, y0 - 8, 3), (20, y0 - 8, 3), (20, y0 - 8, 20),
                                                                     (16, y0 - 8, 20))]])
    # crocs supérieurs et inférieurs (ivoire)
    for k, x in enumerate((-12.5, -9.5, -6, 6, 9.5, 12.5)):
        y = y0 - 14 - abs(x) * 0.6
        g.cone(M["ivoire"], (x, y, 15.5), 1.3, 0, 6 if abs(x) > 7 else 8, seg=5, rot=(math.pi, 0, 0))
    for x in (-14.5, -11, 11, 14.5):
        g.cone(M["ivoire"], (x, y0 - 10 - abs(x) * 0.5, 7.0), 1.1, 0, 6, seg=5)
    for k in range(5):  # crocs du devant du museau
        x = -6 + 3 * k
        g.cone(M["ivoire"], (x, y0 - 27.5, 17.5), 0.8, 0, 4, seg=4, rot=(math.pi, 0, 0))
    # arcades sourcilières et yeux de braise
    for s in (-1, 1):
        g.loft(M["pierre_sombre"], [[Vector((s * x, y, z)) for x, y, z in ((7, y0 - 12, 37), (20, y0 - 6, 41),
                                                                            (20, y0 - 6, 44), (7, y0 - 12, 40))],
                                     [Vector((s * x, y, z)) for x, y, z in ((7, y0 - 9, 37), (20, y0 - 3, 41),
                                                                            (20, y0 - 3, 44), (7, y0 - 9, 40))]])
        g.prisme(M["oeil"], [(-4, 0), (3.5, 1.2), (4.5, 2.6), (-2.5, 1.7)],
                 Matrix.Translation((s * 13, y0 - 11.6, 35)) @ Matrix.Rotation(-s * 0.35, 4, "Z") @ Matrix.Scale(s, 4, (1, 0, 0)), 0.6)
        # naseaux fumants (braises)
        g.cone(M["pierre_sombre"], (s * 4, y0 - 29.0, 25.5), 1.6, 1.2, 1.5, seg=6, rot=(math.pi / 2, 0, 0))
        g.cone(M["braise"], (s * 4, y0 - 29.8, 25.5), 1.0, 1.0, 0.3, seg=6, rot=(math.pi / 2, 0, 0))
        # cornes principales (ivoire, recourbées vers l'arrière)
        pts = [(s * 14, y0 - 2, 44), (s * 19, y0 + 4, 52), (s * 23, y0 + 12, 58), (s * 25, y0 + 22, 61), (s * 24, y0 + 30, 60)]
        g.tube(M["ivoire"], pts, [3.2, 2.6, 1.9, 1.1, 0.1], seg=6)
        pts = [(s * 20, y0 + 2, 36), (s * 27, y0 + 8, 40), (s * 31, y0 + 15, 41), (s * 33, y0 + 21, 40)]
        g.tube(M["ivoire"], pts, [2.0, 1.4, 0.8, 0.1], seg=5)
        # collerette d'écailles (nageoires latérales)
        for j in range(4):
            g.prisme(M["bronze"], [(0, 0), (6 - j, 3 + j), (1.5, 9 - j)],
                     Matrix.Translation((s * 22, y0 + 4 + 2 * j, 22 + 5 * j)) @ Matrix.Rotation(s * (1.2 + 0.1 * j), 4, "Z"), 0.5)
    # crête dorsale qui file sur le mur
    for j in range(7):
        g.prisme(M["bronze"], [(-2.2, 0), (2.2, 0), (0, 6 - j * 0.5)], Matrix.Translation((0, y0 - 18 + 5.5 * j, 33 + (14 if j > 1 else j * 7) - j * 0.6))
                 @ Matrix.Rotation(math.pi / 2, 4, "Z"), 0.8)
    # gorge : tunnel sombre, herse relevée, lueur intérieure
    g.cube(M["creux"], (0, y0 + 3, 9), (18, 14, 18))
    for x in range(-8, 9, 2):
        g.cone(M["fer"], (x, y0 - 3, 15.5), 0.25, 0, 4, seg=4, rot=(math.pi, 0, 0))
    g.cube(M["fer"], (0, y0 - 3, 18), (18, 0.6, 1.2))
    lumiere("Gorge", (0, y0 - 2, 10), couleur=(1.0, 0.5, 0.2), energie=9000, rayon=4)
    lumiere("Yeux", (0, y0 - 18, 36), couleur=(1.0, 0.35, 0.05), energie=6000, rayon=3)
    g.fin()
    # la langue : tapis rouge fendu à son extrémité
    t = B("TapisLangue")
    t.prisme(M["rouge"], [(-5, 0), (5, 0), (5, 70), (1.5, 76), (0, 72), (-1.5, 76), (-5, 70)],
             Matrix.Translation((0, y0 + 6, 0.1)) @ Matrix.Rotation(math.pi / 2, 4, "X") @ Matrix.Scale(-1, 4, (0, 0, 1)) @ Matrix.Rotation(math.pi, 4, "Z"), 0.15)
    t.fin()


# ------------------------------------------------------------------------------------------------ portes de l'Aube et du Crépuscule
def portes_laterales():
    b = B("PortesAubeCrepuscule")
    for ang, m in ((EST, M["rune_or"]), (OUEST, M["lune"])):
        s = 1 if ang == EST else -1
        for dy in (-9.5, 9.5):
            b.cube(M["pierre_sombre"], (s * 41, dy, 11), (8, 3, 22))
            b.cone(M["bronze"], (s * 41, dy, 23), 2.2, 0, 4, seg=4)
        b.cube(M["pierre"], (s * 41, 0, 19.5), (8, 22, 5))
        # pont des gradins au-dessus du passage
        b.cube(M["pierre2"], (s * 52, 0, 21.2), (26, 20, 2))
        # herse en mâchoires (barreaux à pointes)
        for k in range(-7, 8):
            b.cube(M["fer"], (s * 38.2, k * 1.1, 9), (0.4, 0.35, 14))
            b.cone(M["fer"], (s * 38.2, k * 1.1, 1.4), 0.35, 0, 1.6, seg=4, rot=(math.pi, 0, 0))
        b.cube(M["fer"], (s * 38.2, 0, 15.5), (0.6, 16, 1.0))
        b.cube(M["creux"], (s * 46, 0, 8), (10, 15.5, 16))
        # emblème soleil / lune
        cx = s * 37.2
        if ang == EST:
            b.cone(m, (cx, 0, 19.5), 2.2, 2.2, 0.4, seg=12, rot=(0, math.pi / 2, 0))
            for k in range(10):
                a = 2 * math.pi * k / 10
                b.prisme(m, [(-0.5, 2.5), (0.5, 2.5), (0, 4.2)], Matrix.Translation((cx, 0, 19.5)) @ Matrix.Rotation(math.pi / 2, 4, "Z") @ Matrix.Rotation(a, 4, "Y"), 0.3)
        else:
            b.prisme(m, [(math.cos(t) * 3, math.sin(t) * 3) for t in [i * math.pi / 8 + 0.5 for i in range(12)]]
                     + [(math.cos(t) * 2.1 + 0.9, math.sin(t) * 2.1) for t in [5.0 - i * 0.36 for i in range(12)]],
                     Matrix.Translation((cx, 0, 19.5)) @ Matrix.Rotation(math.pi / 2, 4, "Z"), 0.3)
        lumiere("Porte", (s * 37, 0, 8), couleur=(1.0, 0.7, 0.3) if ang == EST else (0.4, 0.5, 1.0), energie=4000, rayon=2)
    b.fin()


# ------------------------------------------------------------------------------------------------ loge des Champions (nord)
def loge():
    b = B("LogeChampions")
    ban = B("BannieresLoge")
    y0, y1 = 50.0, 66.0
    b.cube(M["pierre"], (0, (y0 + y1) / 2, 7), (30, y1 - y0, 14))
    b.cube(M["pierre2"], (0, y0 + 0.2, 13.6), (31, 1.2, 1.4))
    # arcades de façade
    for k in range(5):
        x = -12 + 6 * k
        b.cube(M["creux"], (x, y0 - 0.1, 6), (3.6, 0.6, 7))
        b.cone(M["creux"], (x, y0 - 0.1, 9.5), 1.8, 1.8, 0.6, seg=8, rot=(math.pi / 2, 0, 0))
    # balustrade dorée
    for k in range(13):
        b.cube(M["or"], (-13.5 + 2.25 * k, y0 + 0.6, 15.2), (0.4, 0.4, 2.0))
    b.cube(M["or"], (0, y0 + 0.6, 16.3), (29, 0.6, 0.4))
    # sièges et trônes
    for k in range(4):
        b.cube(M["rouge"], (-9 + 6 * k, y0 + 6, 15), (3.2, 3, 1.2))
        b.cube(M["rouge"], (-9 + 6 * k, y0 + 7.4, 17), (3.2, 0.6, 4))
    b.cube(M["or"], (0, y0 + 10, 16), (5, 4, 3))
    b.cube(M["or"], (0, y0 + 11.6, 20), (5, 0.8, 8))
    b.cone(M["or"], (0, y0 + 11.6, 25), 2.4, 0, 3, seg=4)
    # colonnes et dais en pointe
    for x in (-14, -5, 5, 14):
        b.cone(M["pierre2"], (x, y0 + 1, 21), 1.0, 0.9, 14, seg=8)
        b.cone(M["or"], (x, y0 + 1, 28.3), 1.4, 1.0, 1.2, seg=8)
    b.cube(M["tuile"], (0, y0 + 7, 29.4), (32, 16, 1.2))
    for s in (-1, 1):
        b.loft(M["tuile"], [[Vector((s * 16, y0 - 1, 30)), Vector((s * 16, y0 + 15, 30)), Vector((s * 16, y0 + 7, 38))],
                            [Vector((0, y0 - 1, 30)), Vector((0, y0 + 15, 30)), Vector((0, y0 + 7, 38))]])
    b.prisme(M["pierre2"], [(-16, 0), (16, 0), (0, 8)], Matrix.Translation((0, y0 - 1.1, 30)), 0.6)
    # blason du fronton
    b.prisme(M["or"], [(-2.5, 0), (2.5, 0), (2.5, 2.5), (0, 5), (-2.5, 2.5)], Matrix.Translation((0, y0 - 1.6, 31)), 0.4)
    b.prisme(M["rouge"], [(-1.6, 0.6), (1.6, 0.6), (1.6, 2.2), (0, 3.9), (-1.6, 2.2)], Matrix.Translation((0, y0 - 1.9, 31)), 0.2)
    # trophées de saison (coupes dorées) sur la balustrade
    for x in (-15.5, 15.5):
        b.cone(M["or"], (x, y0 + 0.5, 15.5), 0.6, 0.6, 2.4, seg=6)
        b.cone(M["or"], (x, y0 + 0.5, 17.6), 0.4, 1.4, 1.8, seg=8)
    for k, x in enumerate((-11, -5.5, 5.5, 11)):
        banniere(ban, M["rouge"] if k % 2 else TISSUS[1], 0, 3.6, 10, Matrix.Translation((x, y0 - 1.5, 28.6)))
    for x in (-9, 9):
        brasero(b, (x, y0 - 1.0, 14), 0.8, energie=2000)
    lumiere("Loge", (0, y0 + 6, 26), couleur=(1.0, 0.8, 0.5), energie=5000, rayon=4)
    b.fin()
    ban.fin()


# ------------------------------------------------------------------------------------------------ braseros, parvis, allée
def decor():
    b = B("Braseros")
    for k in range(8):
        a = math.radians(22.5 + 45 * k)
        brasero(b, tuple(polaire(R_PISTE + 1, a, H_PODIUM + 0.5)), 0.9, energie=2200)
    # parvis : 2 stèles de classement, pupitre d'entrée, braseros de l'allée
    for s in (-1, 1):
        b.loft(M["pierre_sombre"], [[Vector((s * 24 + dx, -104 + dy, 0)) for dx, dy in ((-3.5, -1), (3.5, -1), (3.5, 1), (-3.5, 1))],
                                    [Vector((s * 24 + dx, -104 + dy, 15)) for dx, dy in ((-3, -0.8), (3, -0.8), (3, 0.8), (-3, 0.8))],
                                    [Vector((s * 24, -104, 18)) for _ in range(4)]], caps=True)
        for j in range(6):
            b.cube(M["rune_or"], (s * 24, -105.0, 3 + j * 1.9), (4.2 - (j == 0) * 0, 0.2, 0.5))
    b.cube(M["bois"], (6, -100, 2), (1.2, 1.2, 4))
    b.cube(M["or"], (6, -100.4, 4.2), (2.6, 2.0, 0.4), rot=(0.4, 0, 0))
    for y in range(-120, -261, -24):
        for s in (-1, 1):
            brasero(b, (s * 17, y, 0), 1.0, energie=2600)
    b.fin()
    ban = B("BannieresAllee")
    for y in range(-132, -261, -24):
        for s in (-1, 1):
            ban.tube(M["fer"], [(s * 17, y, 0), (s * 17, y, 17)], [0.3, 0.2], seg=5)
            ban.cone(M["or"], (s * 17, y, 17.8), 0.6, 0, 1.6, seg=5)
            banniere(ban, M["rouge"] if (y // 24) % 2 else M["bleu"], 0, 3.6, 10,
                     Matrix.Translation((s * 17, y, 16.2)) @ Matrix.Rotation(math.pi / 2, 4, "Z"))
    ban.fin()


# ------------------------------------------------------------------------------------------------ dragons de la phase 3
def charger(fichier):
    with bpy.data.libraries.load(os.path.join(DRAGONS, fichier), link=False) as (src, dst):
        dst.objects = src.objects
    objs = [o for o in dst.objects if o]
    for o in objs:
        COL.objects.link(o)
    arm = next(o for o in objs if o.type == "ARMATURE")
    return arm, [o for o in objs if o.type == "MESH"]


def figer(meshes, nom, mat_corps, mat_neon):
    """Mesh statique (pose de repos) avec matériaux remplacés : sert aux statues."""
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    res = []
    for o in meshes:
        oe = o.evaluated_get(dg)
        me = bpy.data.meshes.new_from_object(oe)
        me.transform(o.matrix_world)
        neon = "neon" in o.name.lower()
        me.materials.clear()
        me.materials.append(mat_neon if neon else mat_corps)
        for p in me.polygons:
            p.material_index = 0
        res.append(me)
    return res


def statue(meshes, pos, rot_z, echelle, socle_h=6.0, socle_r=9.0):
    for me in meshes:
        o = bpy.data.objects.new("Statue", me)
        o.location = Vector(pos) + Vector((0, 0, socle_h))
        o.rotation_euler = (0, 0, rot_z)
        o.scale = (echelle,) * 3
        COL.objects.link(o)
    s = B("Socle")
    s.cone(M["pierre_sombre"], Vector(pos) + Vector((0, 0, socle_h / 2)), socle_r, socle_r * 0.85, socle_h, seg=8)
    s.cone(M["bronze"], Vector(pos) + Vector((0, 0, socle_h - 0.3)), socle_r * 0.9, socle_r * 0.9, 0.6, seg=8)
    s.fin()


def dragons():
    pierre_statue = materiau("PierreStatue", (0.55, 0.50, 0.44), rough=0.7)
    bronze_statue = materiau("BronzeStatue", (0.36, 0.24, 0.12), rough=0.35, metal=0.9)
    # statues : Hydre (pierre) et Wyverne (bronze) figées en pose de repos
    arm_h, me_h = charger("phase3_familles/Hydre_phase3.blend")
    hydre = figer(me_h, "Hydre", pierre_statue, M["oeil"])
    arm_w, me_w = charger("phase3_familles/Wyverne_phase3.blend")
    wyv = figer(me_w, "Wyverne", bronze_statue, M["oeil"])
    for o in me_h + [arm_h]:
        bpy.data.objects.remove(o)
    # 2 colosses gardant la gueule (face à l'allée), 2 sur les portes latérales, 2 à la loge, 2 sur la crête nord
    statue(hydre, (-36, -84, 0), math.pi, 2.4, socle_h=7, socle_r=10)
    statue(hydre, (36, -84, 0), math.pi, 2.4, socle_h=7, socle_r=10)
    statue(wyv, (60, 0, 23), -math.pi / 2, 1.3, socle_h=1.5, socle_r=6)
    statue(wyv, (-60, 0, 23), math.pi / 2, 1.3, socle_h=1.5, socle_r=6)
    statue(hydre, (-21, 56, 14), 0, 0.9, socle_h=1.0, socle_r=4)
    statue(hydre, (21, 56, 14), 0, 0.9, socle_h=1.0, socle_r=4)
    for a in (math.radians(70), math.radians(110)):
        p = polaire(R_MUR_EXT - 2, a, H_MUR)
        statue(wyv, tuple(p), a - math.pi / 2, 1.2, socle_h=1.5, socle_r=5)
    # combattants : la vraie Wyverne (Orageante) contre Braisillon, en vol au-dessus des plots
    arm_w.location = (14, -3, 5)
    arm_w.rotation_euler = (0, 0, -math.pi / 2 - 0.25)
    arm_b, me_b = charger("prototype/Braisillon_Phase3_lot2.blend")
    arm_b.location = (-14, 3, 4)
    arm_b.rotation_euler = (0, 0, math.pi / 2 - 0.25)
    # repère « Reflet » (adversaire piloté par l'IA) : couronne de cristal cyan + anneau au sol
    r = B("MarqueReflet")
    r.secteur(M["reflet"], 7.0, 7.8, 0.15, 0.3, 0, 2 * math.pi, 32)
    for k in range(6):
        a = 2 * math.pi * k / 6
        r.cone(M["reflet"], (14 + 1.6 * math.cos(a), -3 + 1.6 * math.sin(a), 20.5), 0.45, 0, 2.4, seg=4)
    r.secteur(M["reflet"], 1.4, 2.0, 19.2, 19.5, 0, 2 * math.pi, 12)
    r.fin()
    # télégraphe d'une capacité de Braisillon (cercle rouge au sol sous la Wyverne) + trainée de feu
    t = B("Telegraphe")
    t.secteur(M["rune_rouge"], 5.0, 5.8, 0.16, 0.26, 0, 2 * math.pi, 32)
    t.secteur(M["rune_rouge"], 2.0, 2.3, 0.16, 0.26, 0, 2 * math.pi, 16)
    t.fin().location = (14, -3, 0)
    lumiere("Wyverne", (14, -3, 16), couleur=(0.4, 0.7, 1.0), energie=2500, rayon=3)
    lumiere("Braisillon", (-14, 3, 15), couleur=(1.0, 0.5, 0.2), energie=2500, rayon=3)


# ------------------------------------------------------------------------------------------------ ciel, lumière, rendu
def eclairage():
    w = bpy.data.worlds.new("Ciel")
    SC.world = w
    w.use_nodes = True
    nt = w.node_tree
    bg = next(n for n in nt.nodes if n.type == "BACKGROUND")
    try:
        sky = nt.nodes.new("ShaderNodeTexSky")
        sky.sky_type = "NISHITA"
        sky.sun_elevation = math.radians(16)
        sky.sun_rotation = math.radians(210)
        sky.air_density, sky.dust_density = 1.0, 2.5
        sky.sun_disc = False
        nt.links.new(sky.outputs[0], bg.inputs[0])
        bg.inputs[1].default_value = 0.22
    except Exception as e:
        print("CIEL repli", e)
        bg.inputs[0].default_value = (0.55, 0.65, 0.85, 1)
    sun = bpy.data.lights.new("Soleil", "SUN")
    sun.energy, sun.color, sun.angle = 4.2, (1.0, 0.80, 0.60), math.radians(2)
    so = bpy.data.objects.new("Soleil", sun)
    so.rotation_euler = (math.radians(68), 0, math.radians(-150))
    COL.objects.link(so)
    fill = bpy.data.lights.new("Ciel", "SUN")
    fill.energy, fill.color = 0.6, (0.55, 0.65, 1.0)
    fo = bpy.data.objects.new("Remplissage", fill)
    fo.rotation_euler = (math.radians(35), 0, math.radians(40))
    COL.objects.link(fo)


def rendu_config():
    for moteur in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
        try:
            SC.render.engine = moteur
            break
        except TypeError:
            continue
    ev = SC.eevee
    for attr, val in (("taa_render_samples", int(OPT["echantillons"])), ("use_shadows", True),
                      ("use_raytracing", True), ("use_gtao", True), ("shadow_ray_count", 2), ("shadow_step_count", 8),
                      ("use_bloom", True), ("bloom_intensity", 0.06)):
        try:
            setattr(ev, attr, val)
        except Exception:
            pass
    SC.render.resolution_x, SC.render.resolution_y = RES
    SC.render.resolution_percentage = 100
    SC.render.film_transparent = False
    try:
        SC.view_settings.view_transform = "AgX"
        SC.view_settings.look = "AgX - Punchy"
    except Exception:
        pass
    SC.view_settings.exposure = 0.0
    # halo des matériaux lumineux (compositeur)
    SC.use_nodes = True
    nt = SC.node_tree
    for n in list(nt.nodes):
        nt.nodes.remove(n)
    rl = nt.nodes.new("CompositorNodeRLayers")
    gl = nt.nodes.new("CompositorNodeGlare")
    co = nt.nodes.new("CompositorNodeComposite")
    for attr, val in (("glare_type", "BLOOM"), ("quality", "HIGH"), ("threshold", 1.2), ("mix", -0.55), ("size", 7)):
        try:
            setattr(gl, attr, val)
        except Exception:
            if attr == "glare_type":
                gl.glare_type = "FOG_GLOW"
    for nom, val in (("Threshold", 1.2), ("Strength", 0.45), ("Size", 0.6)):
        if nom in gl.inputs:
            try:
                gl.inputs[nom].default_value = val
            except Exception:
                pass
    nt.links.new(rl.outputs["Image"], gl.inputs["Image"])
    nt.links.new(gl.outputs["Image"], co.inputs["Image"])


VUES = {
    # nom : (position, cible, focale mm)
    "aerienne": ((175, -235, 150), (0, -12, 4), 30),
    "entree": ((10, -178, 7.5), (0, -78, 27), 22),
    "piste": ((-30, -24, 5.5), (16, 30, 14), 18),
    "loge": ((0, 6, 7), (0, 58, 21), 24),
    "depuis_loge": ((0, 50, 22), (0, -40, 6), 20),
}


def camera(nom):
    pos, cible, focale = VUES[nom]
    cam = bpy.data.cameras.new(nom)
    cam.lens = focale
    cam.clip_end = 3000
    o = bpy.data.objects.new("Cam_" + nom, cam)
    o.location = pos
    d = Vector(cible) - Vector(pos)
    o.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
    COL.objects.link(o)
    return o


# ------------------------------------------------------------------------------------------------ assemblage
paysage()
piste()
gradins()
mur()
tours()
gueule()
portes_laterales()
loge()
decor()
dragons()
eclairage()
rendu_config()

if OPT["blend"]:
    bpy.ops.wm.save_as_mainfile(filepath=OPT["blend"])
os.makedirs(OPT["sortie"], exist_ok=True)
for v in OPT["vues"].split(","):
    SC.camera = camera(v)
    SC.render.filepath = os.path.join(OPT["sortie"], f"colisee_{v}.png")
    bpy.ops.render.render(write_still=True)
    print("RENDU", SC.render.filepath)
