"""Validation conditionnelle phase 1 : tableau compact des variantes V1-V7 contre la référence M7.
Usage : PYTHONIOENCODING=utf-8 python tools/agrege_phase2.py <dossier sim> > tableau.md"""
import csv, glob, os, sys, statistics as st
from collections import defaultdict
dossier = sys.argv[1]
d = defaultdict(list)
for f in glob.glob(os.path.join(dossier, "*.csv")):
    if f.endswith("_resume.csv"):
        continue
    with open(f, encoding="utf-8", errors="replace") as h:
        for r in csv.DictReader(h):
            d[(r["config"], r["profil"], r["point"])].append(r)
def q(v, p):
    v = sorted(v); i = (len(v) - 1) * p; a = int(i); b = min(a + 1, len(v) - 1)
    return v[a] + (v[b] - v[a]) * (i - a)
def med(c, p, t, k):
    v = [float(r[k]) for r in d.get((c, p, t), [])]
    return v
def m(v, n=0):
    return "–" if not v else (f"{st.median(v):.{n}f}".replace(".", ","))
ORDRE = ["M7_objectifs", "V1_toutes_tailles", "V2_force_adoucie", "V3_deux_dragons", "V4a_niveaux_x1_25",
         "V4b_niveaux_x1_30", "V5_niveaux_progressifs", "V6_combinee", "V7_combinee_rebirth", "V8_sans_niveaux"]
profils = ["base", "prudent", "occasionnel", "explorateur"]
print("# Variantes économiques : médianes par profil (simulation, aucune valeur du jeu modifiée)\n")
print("Rb = Renaissances (stades) atteintes. « Attente max » = plus longue période sans progrès (min), médiane [P90].\n")
for p in profils:
    print(f"## Profil « {p} »\n")
    print("| Variante | parties | Rb 30 min | Rb 1 h | Rb 5 h | Rb 10 h | Rb 25 h | Rb 50 h | R12 atteint à 50 h | Attente max 50 h | Stagnations 50 h | Revenu/min 10 h |")
    print("|---|---|---|---|---|---|---|---|---|---|---|---|")
    for c in ORDRE:
        rows50 = d.get((c, p, "50 h"), [])
        if not rows50:
            continue
        rb = lambda t: m(med(c, p, t, "renaissances"))
        r12 = sum(1 for r in rows50 if float(r["renaissances"]) >= 12) / len(rows50) * 100
        att = med(c, p, "50 h", "stagnation_max_min")
        rev = med(c, p, "10 h", "revenu_min")
        print(f"| {c} | {len(rows50)} | {rb('30 min')} | {rb('1 h')} | {rb('5 h')} | {rb('10 h')} | {rb('25 h')} | {rb('50 h')} | {r12:.0f} % | "
              f"{m(att)} [{q(att, .9):.0f}] | {m(med(c, p, '50 h', 'nb_stagnations'))} | {st.median(rev):.3g} |")
    print()
# objectif bloquant pendant les stagnations (profil base, 50 h)
print("## Objectif en cours au point « 50 h » (profil base) : part des parties\n")
print("| Variante | Force | Vitesse | Renaissance | Niveau de dragon | autre |")
print("|---|---|---|---|---|---|")
for c in ORDRE:
    rows = d.get((c, "base", "50 h"), [])
    if not rows:
        continue
    n = len(rows)
    cnt = defaultdict(int)
    for r in rows:
        o = r["objectif"]
        k = "Force" if o.startswith("Strength") else "Vitesse" if o.startswith("Speed") else "Renaissance" if o.startswith("Renaissance") else "Niveau" if o.startswith("Level") else "autre"
        cnt[k] += 1
    print(f"| {c} | " + " | ".join(f"{cnt[k] / n * 100:.0f} %" for k in ["Force", "Vitesse", "Renaissance", "Niveau", "autre"]) + " |")
