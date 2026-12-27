"""Cherche les trous du décor aux onze frontières des biomes : rayons tirés depuis les positions jouables, qui sortent du
monde sous le haut des parois. L'aperçu doit contenir les murs de raccord :
  SORTIE=build/tout.json lune run tools/apercu/biomes 1 2 3 4 5 6 7 8 9 10 11 12 coutures
  blender -b -noaudio -P tools/apercu/trous.py -- <sortie.json> build/tout.json
Résultat du 26-12-2026 : 10 rayons sur 5 241 984 (arêtes entre deux facettes), donc aucun trou."""
import json, math, re, sys, time
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
a = sys.argv[sys.argv.index("--") + 1:]
t0 = time.time()
FERME = re.compile(r"Terrain|strate|Cascade|Cote|SolChemin|Couture|Repaire|Paroi|paroi|falaise|Falaise|rideau|Sentinel")
V, F = [], []
n0 = 0
CUBE = np.array([(x, y, z) for x in (-.5, .5) for y in (-.5, .5) for z in (-.5, .5)])
FC = np.array([(0, 1, 3), (0, 3, 2), (4, 6, 7), (4, 7, 5), (0, 4, 5), (0, 5, 1), (2, 3, 7), (2, 7, 6), (0, 2, 6), (0, 6, 4), (1, 5, 7), (1, 7, 3)])
for f in a[1:]:
    d = json.load(open(f, encoding="utf-8"))
    mm = {k: (np.array(m["v"], float).reshape(-1, 3), np.array(m["f"], int).reshape(-1, 3)) for k, m in d["mailles"].items()}
    for p in d["pieces"]:
        if p["t"] > 0.5 or not FERME.search(p["n"]):
            continue
        v, t = mm[p["maille"]] if p.get("maille") else (CUBE, FC)
        c = p["cf"]; R = np.array(c[3:12]).reshape(3, 3)
        w = (v * np.array(p["s"])) @ R.T + np.array(c[:3])
        V.append(w); F.append(t + n0); n0 += len(w)
V = np.concatenate(V); F = np.concatenate(F)
print("triangles", len(F), "%.1f s" % (time.time() - t0))
arbre = BVHTree.FromPolygons(V.tolist(), F.tolist(), all_triangles=True)
print("arbre %.1f s" % (time.time() - t0))
trous = []
n = 0
D = []
for k in range(0, 360, 2):
    az = math.radians(k)
    if abs(math.sin(az)) < 0.3:
        continue
    for e in range(-30, 3, 2):
        el = math.radians(e)
        D.append((Vector((math.cos(el) * math.sin(az), math.sin(el), math.cos(el) * math.cos(az))), k, e))
for b in range(1, 12):
    zf = -200 - b * 260
    for dz in (-90, -60, -35, -15, 15, 35, 60, 90):
        for x in (-90, -60, -25, 25, 60, 90):
            for y in (6, 20, 40, 60):
                o = Vector((x, y, zf + dz))
                for u, az, el in D:
                    n += 1
                    h = arbre.ray_cast(o, u, 900)
                    if h[0] is None:
                        s = (math.copysign(175, u.x) - x) / u.x
                        yy, zz = y + u.y * s, zf + dz + u.z * s
                        if yy < 38 and -3300 < zz < -205:
                            trous.append((x, y, zf + dz, az, el, round(yy, 1), round(zz, 1), b))
print("rayons", n, "trous", len(trous), "%.1f s" % (time.time() - t0))
json.dump(trous, open(a[0], "w"))
