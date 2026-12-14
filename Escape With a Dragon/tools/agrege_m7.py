"""CQ final phase 1 : regroupe les simulations M0 / M6 / M7 / M7b (graines par tranches de 25) en vraies médianes
P10-P90 sur toutes les graines. Usage : python tools/agrege_m7.py <dossier sim> > tableau.md"""
import csv, glob, os, sys, statistics as st
from collections import defaultdict
dossier = sys.argv[1]
POINTS = ["1 h", "5 h", "10 h", "25 h", "50 h"]
CHAMPS = [("biome", "Biome atteint"), ("renaissances", "Renaissances"), ("revenu_min", "Revenu/min"),
          ("stagnation_max_min", "Attente max (min)"), ("nb_stagnations", "Stagnations")]
d = defaultdict(list)
graines = defaultdict(set)
for f in glob.glob(os.path.join(dossier, "*.csv")):
    if f.endswith("_resume.csv"):
        continue
    with open(f, encoding="utf-8", errors="replace") as h:
        for r in csv.DictReader(h):
            graines[(r["config"], r["profil"])].add(r["graine"])
            if r["point"] in POINTS:
                d[(r["config"], r["profil"], r["point"])].append(r)
res = defaultdict(lambda: defaultdict(list))
for f in glob.glob(os.path.join(dossier, "*_resume.csv")):
    with open(f, encoding="utf-8", errors="replace") as h:
        for r in csv.DictReader(h):
            if r["temps_de_jeu"] in POINTS:
                for k in ("colComplete_med", "fusions_med", "mutations_med"):
                    res[(r["config"], r["profil"], r["temps_de_jeu"])][k].append(float(r[k]))
def q(v, p):
    v = sorted(v); i = (len(v) - 1) * p; a = int(i); b = min(a + 1, len(v) - 1)
    return v[a] + (v[b] - v[a]) * (i - a)
def fmt(x):
    return f"{x:.3g}" if abs(x) < 1e4 else f"{x:.2e}"
configs = sorted({k[0] for k in d}); profils = sorted({k[1] for k in d})
print("# Simulations M0 / M6 / M7 / M7b : médiane [P10 – P90]\n")
for p in profils:
    print(f"## Profil « {p} »\n")
    for c in configs:
        print(f"**{c}** ({len(graines[(c, p)])} graines)\n")
        print("| Temps | " + " | ".join(n for _, n in CHAMPS) + " | Collections (méd.) | Fusions (méd.) | Mutations (méd.) |")
        print("|---" * (len(CHAMPS) + 4) + "|")
        for t in POINTS:
            rows = d.get((c, p, t), [])
            if not rows:
                continue
            cells = []
            for k, _ in CHAMPS:
                v = [float(r[k]) for r in rows]
                cells.append(f"{fmt(st.median(v))} [{fmt(q(v, .1))} – {fmt(q(v, .9))}]")
            e = res.get((c, p, t), {})
            for k in ("colComplete_med", "fusions_med", "mutations_med"):
                cells.append(fmt(st.mean(e[k])) if e.get(k) else "–")
            print(f"| {t} | " + " | ".join(cells) + " |")
        print()
