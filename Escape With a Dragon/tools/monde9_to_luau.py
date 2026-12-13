# -*- coding: utf-8 -*-
"""CQ V6 lot 2 : convertit blender/exports/monde9/biome<i>/biome<i>.json en module Luau de placements
(src/ServerScriptService/Server/World/Monde9Data/Biome<ii>.luau). Usage : python tools/monde9_to_luau.py 1 2 3"""
import json, os, sys

ICI = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(ICI)
OUT = os.path.join(ROOT, "src", "ServerScriptService", "Server", "World", "Monde9Data")


def num(x):
    s = f"{x:.4f}".rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


def cls(c):
    return "{" + ", ".join(f'"{x}"' if isinstance(x, str) else num(x) for x in c) + "}"


def main(which):
    os.makedirs(OUT, exist_ok=True)
    for i in which:
        d = json.load(open(os.path.join(ROOT, "blender", "exports", "monde9", f"biome{i}", f"biome{i}.json"), encoding="utf-8"))
        L = [f"-- GÉNÉRÉ par tools/monde9_to_luau.py depuis blender/exports/monde9/biome{i}/biome{i}.json : ne pas modifier.",
             f"-- {d['stats']}", "return {", "\ttemplates = {"]
        for n, t in sorted(d["templates"].items()):
            L.append(f'\t\t["{n}"] = {{ class = {cls(t["class"])}, tris = {t["tris"]} }},')
        L.append("\t},")
        L.append("\tplacements = {")
        for p in d["placements"]:
            L.append(f'\t\t{{ t = "{p["t"]}", cf = {{ {", ".join(num(x) for x in p["cf"])} }}, size = {{ {", ".join(num(x) for x in p["size"])} }} }},')
        L.append("\t},")
        L.append("\tuniques = {")
        for u in d["uniques"]:
            L.append(f'\t\t{{ t = "{u["t"]}", class = {cls(u["class"])}, cf = {{ {", ".join(num(x) for x in u["cf"])} }}, size = {{ {", ".join(num(x) for x in u["size"])} }} }},')
        L.append("\t},")
        L.append("\tlights = {")
        for l in d["lights"]:
            L.append(f'\t\t{{ pos = {{ {", ".join(num(x) for x in l["pos"])} }}, color = "{l["color"]}", energy = {num(l["energy"])} }},')
        L.append("\t},")
        L.append("}")
        open(os.path.join(OUT, f"Biome{i:02d}.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(L) + "\n")
        print(f"Biome{i:02d}.luau : {len(d['placements'])} placements, {len(d['uniques'])} pièces uniques, {len(d['lights'])} lumières")


if __name__ == "__main__":
    main([int(a) for a in sys.argv[1:]] or [1, 2, 3])
