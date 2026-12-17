# Corrections du propriétaire (2026-12-16) : collisions des berges des biomes 1 à 9.
# Le relief VISUEL exporté de Blender (export_monde9 : relief aplati sous |x| = 92, remontant jusqu'à |x| = 106)
# n'a pas de collision : entre |x| = 92 et la falaise (|x| = 100), le joueur s'enfonçait de 1 à 8 studs dans la pente
# visuelle (les décors posés sur cette pente semblaient « flotter » au-dessus du sol de collision, à y = 0).
# Ce script mesure la hauteur visuelle à |x| = 100 par tronçons de 10 studs et écrit
# src/ServerScriptService/Server/World/BergesBiomes.luau (rampes de collision invisibles posées par WorldBuilder).
# Usage : "C:/Program Files/Blender Foundation/Blender 4.5/blender.exe" -b --factory-startup -P tools/berges_monde9.py
import os, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "blender", "scripts", "monde9"))
import biomes9 as B  # noqa: E402
import cq10  # noqa: E402

_h = B.height


def flat(x, y, pr):  # identique à export_monde9._flat_height
    h = _h(x, y, pr)
    if y >= B.Y0:
        h *= B.sstep(92.0, 106.0, abs(x))
        h += cq10.creuse(x, y)
    return h


B.height = flat
SEG = 10
X_HAUT = 100.0
lines = [
    "--!strict",
    "-- GÉNÉRÉ par tools/berges_monde9.py (Blender -b) : ne pas modifier à la main.",
    "-- Hauteur du relief visuel (Monde9) à |x| = 100, par tronçons de 10 studs depuis l'entrée du biome (z décroissant).",
    "-- [biome] = { gauche = { h1, h2, ... }, droite = { ... } } ; gauche = x < 0.",
    "return {",
]
for i in range(1, 10):
    y0, y1 = B.biome_y(i)
    out = {}
    for side, key in ((-1, "gauche"), (1, "droite")):
        hs = []
        for k in range(int((y1 - y0) // SEG)):
            ys = [y0 + k * SEG + d for d in (1, 3.5, 5, 6.5, 9)]
            v = sum(B.ground_z(side * X_HAUT, y) for y in ys) / len(ys)
            hs.append(max(0.0, round(v, 1)))
        out[key] = hs
    lines.append(f"\t[{i}] = {{")
    for key in ("gauche", "droite"):
        lines.append(f"\t\t{key} = {{ " + ", ".join(f"{v:g}" for v in out[key]) + " },")
    lines.append("\t},")
lines.append("}")
dst = os.path.join(ROOT, "src", "ServerScriptService", "Server", "World", "BergesBiomes.luau")
with open(dst, "w", encoding="utf-8", newline="\n") as f:
    f.write("\n".join(lines) + "\n")
print("BERGES ECRITES", dst)
