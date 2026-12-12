# -*- coding: utf-8 -*-
"""Aperçu de travail des gardiens V5 (rendu Cycles sans fenêtre) : vue de trois quarts, de face et de profil.

Usage : blender.exe -b -P blender/scripts/monde9/apercu_gardiens5.py -- [numéros...] [--vues]
Sortie : REFERENCES/captures_phase9/gardiens_v5_blender/G<n>_<vue>.png (aperçus internes ; les preuves sont les
captures Roblox Studio).
"""
import sys, os, math
sys.path.insert(0, os.path.dirname(__file__))
import bpy
from mathutils import Vector as V
import lib9 as L
import gardiens5 as G5

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
VUES = "--vues" in argv
WHICH = [int(a) for a in argv if a.isdigit()] or list(range(1, 13))
OUT = L.ROOT + "/REFERENCES/captures_phase9/gardiens_v5_blender/"
os.makedirs(OUT, exist_ok=True)

for i in WHICH:
    sc = L.reset()
    G = G5.get(i)
    P = G5.build(G)
    mat = G5.mat_scales("Ecailles%d" % i, 3.2 / G["size"])
    objs = []
    for name, m in P.p.items():
        o = m.obj(name, mat=mat)
        objs.append(o)
    pts = [o.matrix_world @ v.co for o in objs for v in o.data.vertices]
    lo = V([min(p[k] for p in pts) for k in range(3)])
    hi = V([max(p[k] for p in pts) for k in range(3)])
    ctr = (lo + hi) / 2
    size = (hi - lo).length
    # sol, avatar d'échelle (5 unités ≈ un avatar de 5 studs à l'échelle d'un gardien de 28 studs : indicatif)
    g = L.Mesh()
    g.disc((0, 0, 0), size * 3, (0.42, 0.5, 0.36), 48)
    g.obj("Sol")
    L.gradient_sky(sc, (0.32, 0.5, 0.85), (0.85, 0.9, 0.95), 1.0)
    L.add_sun(4.0, (1, 0.96, 0.9), 42, -40)
    sc.cycles.samples = 20
    vues = {"34": V((1.0, -1.25, 0.55))}
    if VUES:
        vues.update({"face": V((0, -1, 0.18)), "profil": V((1, 0, 0.12))})
    for nom, d in vues.items():
        cam_at = ctr + d.normalized() * size * 1.15
        L.camera(sc, cam_at, ctr + V((0, 0, -size * 0.05)), 40)
        L.render(sc, OUT + "G%d_%s.png" % (i, nom), (960, 720))
    tri = sum(len(p.vertices) - 2 for o in objs for p in o.data.polygons)
    print("APERCU", i, "pieces", sorted(P.p.keys()), "triangles", tri, "taille", tuple(round(x, 1) for x in (hi - lo)))
print("FINI")
