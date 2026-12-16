# -*- coding: utf-8 -*-
"""
Arène — 8 emblèmes de rang ORIGINAUX (maquette PROVISOIRE, rien n'est intégré au jeu).

Blender en arrière-plan uniquement :
  blender.exe -b --factory-startup -P arene_emblemes.py -- --sortie <dossier> [--res 900] [--echantillons 32]
Produit emblème_1_bronze.png … emblème_8_maitre_primordial.png (fond transparent), assemblés ensuite en planche
par PREPARATION/ARENE/v2/planche_emblemes.py.

Progression lisible : la matière monte (bronze → argent → or → émeraude → saphir → rubis → obsidienne et or →
prisme primordial) et chaque palier AJOUTE un élément (ailes, cornes, gemme, couronne, flammes, crâne, halo runique).
Style à facettes (ombrage plat + chanfrein léger), formes dessinées ici, aucune ressource externe.
"""
import bpy
import bmesh
import math
import os
import sys
from mathutils import Vector, Matrix, Euler

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OPT = {"sortie": ".", "res": "900", "echantillons": "32", "seul": ""}
for i in range(0, len(argv) - 1, 2):
    OPT[argv[i].lstrip("-")] = argv[i + 1]

bpy.ops.wm.read_factory_settings(use_empty=True)
SC = bpy.context.scene


def mat(nom, c, rough=0.3, metal=1.0, em=None, force=0.0, transm=0.0):
    m = bpy.data.materials.new(nom)
    m.use_nodes = True
    p = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    p.inputs["Base Color"].default_value = (*c, 1)
    p.inputs["Roughness"].default_value = rough
    p.inputs["Metallic"].default_value = metal
    if transm:
        p.inputs["Transmission Weight"].default_value = transm
    if em:
        p.inputs["Emission Color"].default_value = (*em, 1)
        p.inputs["Emission Strength"].default_value = force
    return m


MT = {
    "bronze": mat("Bronze", (0.62, 0.34, 0.14), 0.32),
    "bronze_s": mat("BronzeSombre", (0.30, 0.15, 0.06), 0.45),
    "argent": mat("Argent", (0.86, 0.88, 0.92), 0.2),
    "or": mat("Or", (1.0, 0.72, 0.25), 0.18),
    "or_s": mat("OrSombre", (0.62, 0.40, 0.10), 0.3),
    "obsidienne": mat("Obsidienne", (0.03, 0.025, 0.04), 0.12, 0.3),
    "prisme": mat("Prisme", (0.55, 0.30, 0.95), 0.15, 0.9),
    "email_brun": mat("EmailBrun", (0.30, 0.12, 0.05), 0.5, 0.0),
    "email_bleu": mat("EmailBleu", (0.06, 0.18, 0.55), 0.45, 0.0),
    "email_rouge": mat("EmailRouge", (0.60, 0.04, 0.05), 0.45, 0.0),
    "email_vert": mat("EmailVert", (0.03, 0.32, 0.14), 0.45, 0.0),
    "email_nuit": mat("EmailNuit", (0.03, 0.05, 0.22), 0.4, 0.0),
    "email_sang": mat("EmailSang", (0.20, 0.01, 0.02), 0.4, 0.0),
    "email_cosmos": mat("EmailCosmos", (0.08, 0.02, 0.18), 0.35, 0.0, em=(0.25, 0.05, 0.5), force=0.6),
    "emeraude": mat("Emeraude", (0.05, 0.85, 0.35), 0.05, 0.0, em=(0.05, 0.8, 0.3), force=0.8),
    "saphir": mat("Saphir", (0.08, 0.30, 1.0), 0.05, 0.0, em=(0.1, 0.3, 1.0), force=0.9),
    "rubis": mat("Rubis", (1.0, 0.04, 0.10), 0.05, 0.0, em=(1.0, 0.05, 0.1), force=0.9),
    "flamme": mat("Flamme", (1.0, 0.22, 0.0), 0.5, 0.0, em=(1.0, 0.20, 0.0), force=1.3),
    "braise": mat("Braise", (1.0, 0.2, 0.02), 0.5, 0.0, em=(1.0, 0.18, 0.02), force=6.0),
    "rune": mat("RuneCyan", (0.05, 0.75, 1.0), 0.4, 0.0, em=(0.0, 0.65, 1.0), force=4.0),
    "oeil": mat("OeilPrimordial", (1.0, 0.85, 0.4), 0.3, 0.0, em=(1.0, 0.8, 0.35), force=10.0),
    "etoile": mat("Etoile", (1.0, 0.95, 0.8), 0.3, 0.0, em=(1.0, 0.95, 0.8), force=7.0),
}


# --------------------------------------------------------------------------------------------- géométrie
class G:
    def __init__(self, nom, coll):
        self.nom, self.coll, self.bm, self.mats, self.idx = nom, coll, bmesh.new(), [], {}

    def mi(self, m):
        if m.name not in self.idx:
            self.idx[m.name] = len(self.mats)
            self.mats.append(m)
        return self.idx[m.name]

    def prisme(self, m, pts, y=0.0, ep=0.4, x0=0.0, z0=0.0, s=1.0, miroir=False, rot=0.0):
        """Polygone (u, v) dans le plan XZ (face à la caméra), épaisseur ep, avant à y - ep/2."""
        i = self.mi(m)
        c, sn = math.cos(rot), math.sin(rot)
        pp = [(u * c - v * sn, u * sn + v * c) for u, v in pts]
        if miroir:
            pp = [(-u, v) for u, v in reversed(pp)]
        av = [self.bm.verts.new((x0 + s * u, y - ep / 2, z0 + s * v)) for u, v in pp]
        ar = [self.bm.verts.new((x0 + s * u, y + ep / 2, z0 + s * v)) for u, v in pp]
        n = len(pp)
        self.bm.faces.new(list(reversed(av))).material_index = i
        self.bm.faces.new(ar).material_index = i
        for k in range(n):
            self.bm.faces.new([av[k], av[(k + 1) % n], ar[(k + 1) % n], ar[k]]).material_index = i

    def gemme(self, m, x, z, r, y=-0.6, seg=8, h=None):
        i = self.mi(m)
        h = h or r * 0.9
        top = self.bm.verts.new((x, y - h, z))
        bas = self.bm.verts.new((x, y + 0.2, z))
        ring = [self.bm.verts.new((x + r * math.cos(2 * math.pi * k / seg + math.pi / seg), y - h * 0.35,
                                   z + r * math.sin(2 * math.pi * k / seg + math.pi / seg))) for k in range(seg)]
        table = [self.bm.verts.new((x + r * 0.55 * math.cos(2 * math.pi * k / seg), y - h,
                                    z + r * 0.55 * math.sin(2 * math.pi * k / seg))) for k in range(seg)]
        for k in range(seg):
            self.bm.faces.new([ring[k], ring[(k + 1) % seg], bas]).material_index = i
            self.bm.faces.new([ring[(k + 1) % seg], ring[k], table[k], table[(k + 1) % seg]]).material_index = i
        self.bm.faces.new(table).material_index = i
        self.bm.verts.remove(top)

    def tube(self, m, pts, rayons, seg=6):
        i = self.mi(m)
        pts = [Vector(p) for p in pts]
        anneaux = []
        for k, p in enumerate(pts):
            d = (pts[min(k + 1, len(pts) - 1)] - pts[max(k - 1, 0)]).normalized()
            ref = Vector((0, 1, 0)) if abs(d.y) < 0.9 else Vector((1, 0, 0))
            u = d.cross(ref).normalized()
            v = d.cross(u).normalized()
            r = max(rayons[k], 0.02)
            anneaux.append([self.bm.verts.new(p + r * (math.cos(2 * math.pi * j / seg) * u + math.sin(2 * math.pi * j / seg) * v))
                            for j in range(seg)])
        for a, b in zip(anneaux, anneaux[1:]):
            for j in range(seg):
                self.bm.faces.new([a[j], a[(j + 1) % seg], b[(j + 1) % seg], b[j]]).material_index = i
        self.bm.faces.new(list(reversed(anneaux[0]))).material_index = i
        self.bm.faces.new(anneaux[-1]).material_index = i

    def fin(self, chanfrein=0.06):
        bmesh.ops.recalc_face_normals(self.bm, faces=self.bm.faces[:])
        me = bpy.data.meshes.new(self.nom)
        self.bm.to_mesh(me)
        self.bm.free()
        for m in self.mats:
            me.materials.append(m)
        o = bpy.data.objects.new(self.nom, me)
        self.coll.objects.link(o)
        if chanfrein:
            b = o.modifiers.new("Chanfrein", "BEVEL")
            b.width, b.segments, b.limit_method = chanfrein, 1, "ANGLE"
        return o


# --------------------------------------------------------------------------------------------- motifs
def ecu_pts():
    """Écu « heater » à épaules relevées et encoche centrale : flancs droits puis courbe jusqu'à la pointe."""
    droite = [(0, 4.0), (2.0, 4.7), (4.0, 4.3), (4.25, 1.6), (4.0, -0.8), (3.3, -2.9), (2.2, -4.5), (1.0, -5.6), (0, -6.4)]
    gauche = [(-x, z) for x, z in reversed(droite[1:-1])]
    return droite + gauche


def mise_echelle(pts, s, dz=0.0):
    return [(u * s, v * s + dz) for u, v in pts]


def ecu(g, cadre, champ, s=1.0, dz=0.0):
    base = ecu_pts()
    g.prisme(cadre, mise_echelle(base, 1.12 * s, dz), y=0.25, ep=0.7)
    g.prisme(champ, mise_echelle(base, 0.98 * s, dz), y=-0.15, ep=0.3)


def aile(g, m, n, envergure, z=1.5, y=0.6, pointe=None, ouverture=1.0):
    """Aile en éventail de n plumes-lames, symétrique."""
    for s in (False, True):
        for k in range(n):
            t = k / max(n - 1, 1)
            ang = math.radians(-12 + 70 * t * ouverture)
            L = envergure * (1.0 - 0.45 * t)
            w = 0.55 + 0.25 * (1 - t)
            pts = [(0, -w), (L * 0.55, -w * 1.2), (L, 0), (L * 0.55, w), (0, w * 0.8)]
            g.prisme(pointe if (pointe and k == 0) else m, pts, y=y + 0.05 * k, ep=0.35, x0=(-3.9 if s else 3.9), z0=z + 0.6,
                     rot=ang if not s else math.pi - ang, miroir=False)
        # os de l'aile
        sx = -1 if s else 1
        g.tube(m, [(sx * 3.0, y - 0.2, z), (sx * (3.0 + envergure * 0.35), y - 0.2, z + envergure * 0.55),
                   (sx * (3.0 + envergure * 0.55), y - 0.2, z + envergure * 0.75)], [0.45, 0.3, 0.12], seg=5)


def cornes(g, m, haut=5.3, ecart=2.2, taille=1.0):
    for s in (-1, 1):
        g.tube(m, [(s * ecart, -0.2, haut), (s * (ecart + 1.2 * taille), -0.2, haut + 1.6 * taille),
                   (s * (ecart + 1.4 * taille), -0.2, haut + 3.2 * taille), (s * (ecart + 0.9 * taille), -0.2, haut + 4.4 * taille)],
               [0.65 * taille, 0.5 * taille, 0.3 * taille, 0.03], seg=6)


def couronne(g, m, n, z=4.6, larg=3.6, haut=2.2, gemmes=None):
    pts = [(-larg, 0), (larg, 0)]
    for k in range(n * 2 + 1):
        t = 1 - k / (n * 2)
        x = -larg + 2 * larg * (1 - t)
        pts.append((x, haut * (1.0 if k % 2 == 0 else 0.45) * (1.15 if k == n else 1.0)))
    pts = [(-larg, 0), (larg, 0)] + [(larg - 2 * larg * k / (n * 2), haut * (1.0 if k % 2 == 0 else 0.45) * (1.2 if k == n else 1.0))
                                     for k in range(n * 2 + 1)]
    g.prisme(m, pts, y=-0.2, ep=0.6, z0=z)
    for k in range(n + 1):
        x = larg - 2 * larg * k / n
        g.gemme(gemmes[k % len(gemmes)] if gemmes else m, x, z + haut * (1.2 if k == n // 2 else 1.0) + 0.3, 0.38, y=-0.4)


def tete_dragon(g, m, z=0.6, s=1.0, yeux=None):
    pts = [(0, -2.6), (0.9, -1.6), (1.3, -0.3), (2.3, 0.6), (2.9, 2.3), (1.6, 1.4), (0.8, 2.0), (0, 1.3),
           (-0.8, 2.0), (-1.6, 1.4), (-2.9, 2.3), (-2.3, 0.6), (-1.3, -0.3), (-0.9, -1.6)]
    g.prisme(m, [(u * s, v * s) for u, v in pts], y=-0.45, ep=0.5, z0=z)
    if yeux:
        for sx in (-1, 1):
            g.prisme(yeux, [(0, 0), (0.75 * s, 0.28 * s), (0.6 * s, 0.6 * s)], y=-0.75, ep=0.2, x0=sx * 0.55 * s,
                     z0=z + 0.25 * s, miroir=(sx < 0))


def flammes(g, m, n=7, z=1.0, larg=5.0, haut=6.0, y=1.0):
    """Langues de feu dressées derrière le haut de l'écu (inclinées vers l'extérieur)."""
    for k in range(n):
        t = k / (n - 1) * 2 - 1
        h = haut * (1.0 - 0.45 * abs(t)) * (0.85 if k % 2 else 1.0)
        pts = [(-1.0, 0), (1.0, 0), (0.7, h * 0.45), (0.15, h * 0.8), (0.35, h), (-0.3, h * 0.7), (-0.6, h * 0.4)]
        g.prisme(m, pts, y=y + 0.05 * abs(t), ep=0.3, x0=t * larg, z0=z - abs(t) * 2.5, rot=-t * 0.55)


def etoile(g, m, x, z, r, y=-0.7):
    pts = []
    for k in range(8):
        rr = r if k % 2 == 0 else r * 0.35
        a = math.pi / 2 + k * math.pi / 4
        pts.append((rr * math.cos(a), rr * math.sin(a)))
    g.prisme(m, pts, y=y, ep=0.2, x0=x, z0=z)


def ecailles(g, m, z=0.0, rangs=3, y=-0.4):
    for r in range(rangs):
        n = 3 - (r % 2) if rangs > 1 else 1
        for k in range(n):
            x = (k - (n - 1) / 2) * 1.6
            pts = [(-0.8, 0.6)] + [(-0.8 * math.cos(t * math.pi), 0.6 - 1.2 * math.sin(t * math.pi) ** 0.8) for t in
                                    [i / 6 for i in range(1, 6)]] + [(0.8, 0.6)]
            g.prisme(m, pts, y=y - 0.02 * r, ep=0.25, x0=x, z0=z - r * 1.0)


def halo(g, m_anneau, m_rune, r=7.6, z=0.6, y=1.4):
    n = 48
    ext = [(r * math.cos(2 * math.pi * k / n), r * math.sin(2 * math.pi * k / n)) for k in range(n)]
    # anneau = deux prismes en arc (polygone en C refermé)
    for moitie in (0, 1):
        a0 = math.pi * moitie
        arc = [((r) * math.cos(a0 + math.pi * k / 24), (r) * math.sin(a0 + math.pi * k / 24)) for k in range(25)]
        arc += [((r - 0.7) * math.cos(a0 + math.pi * k / 24), (r - 0.7) * math.sin(a0 + math.pi * k / 24)) for k in range(24, -1, -1)]
        g.prisme(m_anneau, arc, y=y, ep=0.3, z0=z)
    for k in range(16):
        a = 2 * math.pi * k / 16
        glyphe = [[(-0.2, -0.4), (0.2, -0.4), (0.2, 0.4), (-0.2, 0.4)],
                  [(0, -0.45), (0.4, 0), (0, 0.45), (-0.4, 0)],
                  [(-0.35, -0.4), (0.35, -0.4), (0, 0.45)]][k % 3]
        g.prisme(m_rune, glyphe, y=y - 0.3, ep=0.15, x0=(r + 0.9) * math.cos(a), z0=z + (r + 0.9) * math.sin(a), rot=a)


def rivets(g, m, pts, y=-0.4):
    for x, z in pts:
        g.gemme(m, x, z, 0.28, y=y, seg=6, h=0.25)


def lauriers(g, m, z=-1.0, r=6.6):
    """Deux branches de laurier qui embrassent le bas de l'écu."""
    for s in (-1, 1):
        for k in range(8):
            a = math.radians(-95 + 11 * k) if s > 0 else math.radians(-85 - 11 * k)
            x, zz = r * math.cos(a), z + r * math.sin(a)
            tang = a + (math.pi / 2 if s > 0 else -math.pi / 2)
            for d in (-1, 1):
                g.prisme(m, [(0, -0.3), (1.5, 0), (0, 0.3), (-0.2, 0)], y=0.5, ep=0.25, x0=x, z0=zz, rot=tang + d * 0.7)
        g.tube(m, [(0.6 * s, 0.5, z - r), (r * 0.75 * s, 0.5, z - r * 0.62), (r * s, 0.5, z), (r * 0.9 * s, 0.5, z + r * 0.35)],
               [0.25, 0.22, 0.18, 0.05], seg=5)


# --------------------------------------------------------------------------------------------- les 8 emblèmes
RANGS = ["1_bronze", "2_argent", "3_or", "4_emeraude", "5_saphir", "6_rubis", "7_champion_draconique",
         "8_maitre_primordial"]


def construire(k, coll):
    g = G("Embleme" + RANGS[k], coll)
    if k == 0:  # Bronze : écu simple, trois écailles, rivets
        ecu(g, MT["bronze"], MT["email_brun"])
        ecailles(g, MT["bronze"], z=2.2, rangs=4)
        rivets(g, MT["bronze_s"], [(-3.5, 3.6), (3.5, 3.6), (0, -5.0), (-3.4, -1.6), (3.4, -1.6)])
    elif k == 1:  # Argent : petites ailes, griffe à trois serres
        aile(g, MT["argent"], 3, 4.2)
        ecu(g, MT["argent"], MT["email_bleu"])
        for sx in (-1, 1):  # deux crocs de dragon croisés
            g.tube(MT["argent"], [(sx * 2.4, -0.6, 3.0), (sx * 1.2, -0.7, 0.8), (-sx * 0.3, -0.8, -1.4), (-sx * 1.6, -0.9, -3.0)],
                   [0.75, 0.6, 0.35, 0.04], seg=6)
        g.gemme(MT["argent"], 0, -0.2, 0.6, y=-1.0, seg=6)
        rivets(g, MT["argent"], [(-3.6, 3.0), (3.6, 3.0)])
    elif k == 2:  # Or : ailes 4 plumes, tête de dragon, rubis
        aile(g, MT["or"], 4, 5.0)
        ecu(g, MT["or"], MT["email_rouge"])
        tete_dragon(g, MT["or"], z=0.2, s=1.05, yeux=MT["braise"])
        g.gemme(MT["rubis"], 0, 4.4, 0.7)
    elif k == 3:  # Émeraude : cornes, émeraude centrale, écailles
        aile(g, MT["or"], 5, 5.6, pointe=MT["emeraude"])
        cornes(g, MT["or_s"], haut=3.6, ecart=2.4, taille=0.9)
        ecu(g, MT["or"], MT["email_vert"])
        ecailles(g, MT["or_s"], z=-1.6, rangs=2)
        g.gemme(MT["emeraude"], 0, 1.4, 1.7, h=1.3)
        rivets(g, MT["emeraude"], [(-3.6, 3.0), (3.6, 3.0)])
    elif k == 4:  # Saphir : couronne à 3 pointes, saphir, étoiles
        aile(g, MT["argent"], 5, 6.0, pointe=MT["saphir"])
        ecu(g, MT["argent"], MT["email_nuit"])
        couronne(g, MT["argent"], 2, z=3.9, larg=2.8, haut=2.0, gemmes=[MT["saphir"]])
        g.gemme(MT["saphir"], 0, 0.6, 1.9, h=1.4)
        etoile(g, MT["etoile"], -2.2, -2.4, 0.8)
        etoile(g, MT["etoile"], 2.2, -2.4, 0.8)
        tete_dragon(g, MT["argent"], z=-3.2, s=0.45)
    elif k == 5:  # Rubis : flammes, couronne à 5 pointes, grand rubis
        flammes(g, MT["flamme"], n=7, z=2.0, larg=4.2, haut=6.5)
        aile(g, MT["or_s"], 6, 6.4, pointe=MT["rubis"])
        ecu(g, MT["or"], MT["email_sang"])
        couronne(g, MT["or"], 4, z=3.9, larg=3.4, haut=2.2, gemmes=[MT["rubis"]])
        g.gemme(MT["rubis"], 0, 0.6, 2.1, h=1.5)
        tete_dragon(g, MT["or"], z=-3.0, s=0.5, yeux=MT["braise"])
    elif k == 6:  # Champion draconique : crâne cornu, épées croisées, lauriers, grandes ailes d'obsidienne
        for s in (-1, 1):
            g.prisme(MT["argent"], [(-0.35, -7.5), (0.35, -7.5), (0.35, 6.0), (0, 7.2), (-0.35, 6.0)], y=1.6, ep=0.3,
                     rot=s * 0.6)
            g.prisme(MT["or"], [(-1.4, -0.3), (1.4, -0.3), (1.4, 0.3), (-1.4, 0.3)], y=1.4, ep=0.5,
                     x0=-s * 4.2, z0=-4.6, rot=s * 0.6)
        flammes(g, MT["flamme"], n=9, z=1.5, larg=5.5, haut=8.0)
        aile(g, MT["obsidienne"], 7, 7.4, pointe=MT["or"], ouverture=1.1)
        lauriers(g, MT["or"])
        ecu(g, MT["or"], MT["obsidienne"])
        tete_dragon(g, MT["or"], z=0.2, s=1.25, yeux=MT["flamme"])
        cornes(g, MT["or"], haut=4.4, ecart=1.6, taille=1.25)
        g.gemme(MT["rubis"], 0, -3.4, 0.9)
        rivets(g, MT["rubis"], [(-3.6, 3.0), (3.6, 3.0)])
    elif k == 7:  # Maître primordial : halo runique, double paire d'ailes, œil primordial, couronne aux 5 gemmes
        halo(g, MT["or"], MT["rune"], r=8.2, z=0.6)
        aile(g, MT["prisme"], 6, 7.8, z=2.6, pointe=MT["rune"], ouverture=1.05)
        aile(g, MT["or"], 4, 5.4, z=-2.2, y=0.4, ouverture=0.7)
        ecu(g, MT["or"], MT["email_cosmos"])
        couronne(g, MT["or"], 4, z=4.0, larg=3.5, haut=2.6,
                 gemmes=[MT["emeraude"], MT["saphir"], MT["rubis"], MT["saphir"], MT["emeraude"]])
        g.prisme(MT["or"], [(math.cos(t) * 2.6, math.sin(t) * 1.4) for t in [i * math.pi / 10 for i in range(20)]],
                 y=-0.45, ep=0.4, z0=0.8)
        g.prisme(MT["oeil"], [(math.cos(t) * 2.0, math.sin(t) * 1.0) for t in [i * math.pi / 10 for i in range(20)]],
                 y=-0.65, ep=0.2, z0=0.8)
        g.prisme(MT["obsidienne"], [(0, -0.95), (0.42, 0), (0, 0.95), (-0.42, 0)], y=-0.8, ep=0.15, z0=0.8)
        for x, z, r in ((-6.0, 6.4, 0.7), (6.3, 6.0, 0.6), (-7.2, -3.0, 0.5), (7.0, -3.4, 0.55), (0, -7.6, 0.6)):
            etoile(g, MT["etoile"], x, z, r, y=0.0)
        tete_dragon(g, MT["or"], z=-3.0, s=0.55, yeux=MT["rune"])
    return g.fin()


# --------------------------------------------------------------------------------------------- rendu
def config():
    for moteur in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
        try:
            SC.render.engine = moteur
            break
        except TypeError:
            continue
    try:
        SC.eevee.taa_render_samples = int(OPT["echantillons"])
        SC.eevee.use_raytracing = True
    except Exception:
        pass
    r = int(OPT["res"])
    SC.render.resolution_x = SC.render.resolution_y = r
    SC.render.film_transparent = True
    SC.view_settings.view_transform = "AgX"
    try:
        SC.view_settings.look = "AgX - Punchy"
    except Exception:
        pass
    w = bpy.data.worlds.new("Studio")
    SC.world = w
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value = (0.35, 0.33, 0.38, 1)
    bg.inputs[1].default_value = 0.6
    for nom, rot, e, c in (("Cle", (55, 0, -35), 4.0, (1.0, 0.93, 0.85)), ("Contre", (115, 0, 160), 3.0, (0.6, 0.75, 1.0)),
                           ("Rasante", (80, 0, 60), 1.5, (1.0, 0.8, 0.6))):
        l = bpy.data.lights.new(nom, "SUN")
        l.energy, l.color = e, c
        o = bpy.data.objects.new(nom, l)
        o.rotation_euler = tuple(math.radians(v) for v in rot)
        SC.collection.objects.link(o)
    cam = bpy.data.cameras.new("Cam")
    cam.type = "ORTHO"
    cam.ortho_scale = 22.5
    co = bpy.data.objects.new("Cam", cam)
    co.location = (0, -40, 0.2)
    co.rotation_euler = (math.radians(90), 0, 0)
    SC.collection.objects.link(co)
    SC.camera = co
    SC.use_nodes = True
    nt = SC.node_tree
    for n in list(nt.nodes):
        nt.nodes.remove(n)
    rl, gl, cp = nt.nodes.new("CompositorNodeRLayers"), nt.nodes.new("CompositorNodeGlare"), nt.nodes.new("CompositorNodeComposite")
    try:
        gl.glare_type = "BLOOM"
    except Exception:
        gl.glare_type = "FOG_GLOW"
    for attr, val in (("threshold", 1.5), ("mix", -0.6), ("size", 6)):
        try:
            setattr(gl, attr, val)
        except Exception:
            pass
    for nom, val in (("Threshold", 1.5), ("Strength", 0.35)):
        if nom in gl.inputs:
            gl.inputs[nom].default_value = val
    nt.links.new(rl.outputs["Image"], gl.inputs["Image"])
    nt.links.new(gl.outputs["Image"], cp.inputs["Image"])
    try:
        nt.links.new(rl.outputs["Alpha"], cp.inputs["Alpha"])
    except Exception:
        pass


config()
os.makedirs(OPT["sortie"], exist_ok=True)
for k in range(8):
    if OPT["seul"] and str(k + 1) not in OPT["seul"].split(","):
        continue
    coll = bpy.data.collections.new("R%d" % k)
    SC.collection.children.link(coll)
    o = construire(k, coll)
    o.rotation_euler = (0, 0, math.radians(-12))  # léger trois-quarts : on voit l'épaisseur et les facettes
    SC.render.filepath = os.path.join(OPT["sortie"], "embleme_%s.png" % RANGS[k])
    bpy.ops.render.render(write_still=True)
    print("RENDU", SC.render.filepath)
    coll.hide_render = True
