# -*- coding: utf-8 -*-
"""CQ V6 lot 2 : convertit blender/exports/monde9/biome<i>/biome<i>.json en module Luau COMPACT
(src/ServerScriptService/Server/World/Monde9Data/Biome<ii>.luau), décodé par World/Monde9.
Format : names = { {nom, classe...} } ; parts = lignes « index x y z R00..R22 sx sy sz [lod] » (lod : Monde9Lod) ; lights = « x y z hex énergie ».
Usage : python tools/monde9_to_luau.py 1 2 3"""
import json, os, sys

ICI = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(ICI)
OUT = os.path.join(ROOT, "src", "ServerScriptService", "Server", "World", "Monde9Data")


def n(x, d):
    s = f"{x:.{d}f}".rstrip("0").rstrip(".")
    return "0" if s in ("-0", "", "-") else s


def main(which):
    os.makedirs(OUT, exist_ok=True)
    for i in which:
        d = json.load(open(os.path.join(ROOT, "blender", "exports", "monde9", f"biome{i}", f"biome{i}.json"), encoding="utf-8"))
        names, idx = [], {}
        def ix(name, cls):
            if name not in idx:
                idx[name] = len(names) + 1
                names.append((name, cls))
            return idx[name]
        rows = []
        for p in d["placements"]:
            k = ix(p["t"], d["templates"][p["t"]]["class"])
            rows.append((k, p["cf"], p["size"], p.get("lod", 0)))
        for u in d["uniques"]:
            # CQ V7 : structures uniques masquées de très loin (niveau 4) ; le relief reste toujours visible (horizon)
            rows.append((ix(u["t"], u["class"]), u["cf"], u["size"], 0 if u["t"].startswith("U_Terrain") else 4))
        def line(k, cf, sz, lod):
            return " ".join([str(k)] + [n(x, 2) for x in cf[:3]] + [n(x, 4) for x in cf[3:]] + [n(x, 2) for x in sz]
                            + ([str(lod)] if lod else []))
        L = [f"-- GÉNÉRÉ par tools/monde9_to_luau.py (blender/exports/monde9/biome{i}/biome{i}.json) : ne pas modifier.",
             f"-- {d['stats']}", "return {", "\tnames = {"]
        for name, cls in names:
            c = ", ".join(f'"{x}"' if isinstance(x, str) else f'"{n(x, 2)}"' for x in cls)  # tout en texte (types Luau homogènes)
            L.append(f'\t\t{{ "{name}", {c} }},')
        L.append("\t},")
        L.append("\tparts = [[")
        L += [line(*r) for r in rows]
        L.append("]],")
        L.append("\tlights = [[")
        L += [" ".join([n(x, 2) for x in l["pos"]] + [l["color"], n(l["energy"], 1)]) for l in d["lights"]]
        L.append("]],")
        L.append("}")
        open(os.path.join(OUT, f"Biome{i:02d}.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(L) + "\n")
        print(f"Biome{i:02d}.luau : {len(rows)} pièces, {len(names)} maillages, {len(d['lights'])} lumières")


if __name__ == "__main__":
    main([int(a) for a in sys.argv[1:]] or [1, 2, 3])
