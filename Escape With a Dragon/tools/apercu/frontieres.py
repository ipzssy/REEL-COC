"""Écart de couleur du sol de part et d'autre de chaque frontière de biome (ΔE CIELAB, teinte de la pièce comprise).

  SORTIE=build/tout.json lune run tools/apercu/biomes 1 2 3 4 5 6 7 8 9 10 11 12 coutures
  python tools/apercu/frontieres.py build/tout.json

Une frontière franche se voit à partir de 10 environ. Avant le lot 26 : 6 à 45 sur huit frontières ; après : 0 à 2.
Les biomes absents de l'aperçu sont sautés."""
import collections
import json
import sys

import numpy as np

d = json.load(open(sys.argv[1], encoding="utf-8"))
RELIEF = {}
for p in d["pieces"]:
    if "Terrain" in p["n"]:
        m = d["mailles"][p["maille"]]
        sommets = np.array(m["v"], float).reshape(-1, 3) * np.array(p["s"]) + np.array(p["cf"][:3])
        faces = np.array(m["f"], int).reshape(-1, 3)
        couleurs = np.array(m["p"], float)[np.array(m["c"], int)].reshape(-1, 3, 3) * np.array(p["c"])
        RELIEF[int(p["g"][5:])] = (sommets, faces, couleurs)


def bord(biome, z):
    """x -> (hauteur, couleur) le long d'une rangée du relief ; la plus haute quand deux points sont superposés"""
    sommets, faces, couleurs = RELIEF[biome]
    vus = collections.defaultdict(list)
    for face, c in zip(faces, couleurs):
        for k in range(3):
            x, y, zz = sommets[face[k]]
            if abs(zz - z) < 2.5:
                vus[(round(x), round(y, 1))].append(c[k])
    r = {}
    for (x, y), l in vus.items():
        if x not in r or y > r[x][0]:
            r[x] = (y, np.mean(l, 0))
    return r


def lab(c):
    c = np.clip(c, 0, 1)
    lin = np.where(c > 0.04045, ((c + 0.055) / 1.055) ** 2.4, c / 12.92)
    xyz = np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]]) @ lin
    xyz = xyz / np.array([0.9505, 1, 1.089])
    g = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
    return np.array([116 * g[1] - 16, 500 * (g[0] - g[1]), 200 * (g[1] - g[2])])


for b in range(1, 12):
    if b not in RELIEF or b + 1 not in RELIEF:
        continue
    z = -200 - b * 260
    a, c = bord(b, z + 1), bord(b + 1, z - 1)
    for cote, nom in ((1, "est"), (-1, "ouest")):
        ecarts = []
        for x in a:
            voisin = min(c, key=lambda q: abs(q - x))
            # hors du chemin, et au même niveau des deux côtés (ailleurs une falaise sépare les deux sols)
            if 40 < x * cote <= 126 and abs(voisin - x) < 4 and abs(a[x][0] - c[voisin][0]) < 1.5:
                ecarts.append(np.linalg.norm(lab(a[x][1]) - lab(c[voisin][1])))
        if ecarts:
            print("%2d-%-2d %-5s écart moyen %4.0f  maxi %3.0f  (%d points)" % (b, b + 1, nom, np.mean(ecarts), max(ecarts), len(ecarts)))
