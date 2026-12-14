"""Agrège les CSV par graine de CAPTURES/refonte_v2_phase1_cq/economie/sim/ (analyse_cq_eco.luau).
Écrit AGREGAT.csv et AGREGAT.md (médiane, P10, P90 par modèle, profil et point de temps)."""
import csv, glob, os, statistics, sys
from collections import defaultdict
D = os.path.join(os.path.dirname(__file__), "..", "CAPTURES", "refonte_v2_phase1_cq", "economie", "sim")
COLS = ["renaissances", "biome_vole", "dragons", "revenu_min", "emplacements", "ameliorations", "stagnation_max_min", "nb_stagnations"]
ORDRE = ["1 min", "5 min", "10 min", "15 min", "30 min", "1 h", "2 h", "5 h", "10 h", "25 h", "50 h"]
data = defaultdict(lambda: defaultdict(list))
graines = defaultdict(set)
for f in glob.glob(os.path.join(D, "*.csv")):
    if f.endswith("_resume.csv") or os.path.basename(f).startswith("AGREGAT"):
        continue
    with open(f, encoding="utf-8") as fh:
        for r in csv.DictReader(fh):
            k = (r["config"], r["profil"], r["point"])
            graines[(r["config"], r["profil"])].add(r["graine"])
            for c in COLS:
                try:
                    data[k][c].append(float(r[c]))
                except (KeyError, ValueError):
                    pass
def q(v, p):
    v = sorted(v)
    return v[min(len(v) - 1, int(round(p * (len(v) - 1))))]
def fmt(x):
    for s, u in ((1e12, " T"), (1e9, " B"), (1e6, " M"), (1e3, " K")):
        if abs(x) >= s:
            return f"{x / s:.3g}{u}"
    return f"{x:.3g}"
rows = []
for (m, p, pt), d in data.items():
    row = {"modele": m, "profil": p, "point": pt, "graines": len(graines[(m, p)])}
    for c in COLS:
        if d[c]:
            row[c + "_p10"], row[c + "_med"], row[c + "_p90"] = q(d[c], .1), statistics.median(d[c]), q(d[c], .9)
    rows.append(row)
rows.sort(key=lambda r: (r["modele"], r["profil"], ORDRE.index(r["point"]) if r["point"] in ORDRE else 99))
with open(os.path.join(D, "AGREGAT.csv"), "w", newline="", encoding="utf-8") as fh:
    w = csv.DictWriter(fh, fieldnames=list(rows[0].keys()) if rows else ["vide"])
    w.writeheader()
    for r in rows:
        w.writerow(r)
out = ["# Agrégat des simulations économiques (médiane [P10–P90])", ""]
cur = None
for r in rows:
    if (r["modele"], r["profil"]) != cur:
        cur = (r["modele"], r["profil"])
        out += ["", f"## {cur[0]} · {cur[1]} ({r['graines']} graines)", "",
                "| temps | Renaissances | biome volé | dragons | revenu/min | emplacements | plus longue attente (min) |", "|---|---|---|---|---|---|---|"]
    def cell(c, f=lambda x: f"{x:g}"):
        return f"{f(r[c + '_med'])} [{f(r[c + '_p10'])}–{f(r[c + '_p90'])}]" if c + "_med" in r else "—"
    out.append(f"| {r['point']} | {cell('renaissances')} | {cell('biome_vole')} | {cell('dragons')} | {cell('revenu_min', fmt)} | {cell('emplacements')} | {cell('stagnation_max_min', lambda x: f'{x:.0f}')} |")
open(os.path.join(D, "AGREGAT.md"), "w", encoding="utf-8").write("\n".join(out) + "\n")
print(len(rows), "lignes ;", {k: len(v) for k, v in graines.items()})
