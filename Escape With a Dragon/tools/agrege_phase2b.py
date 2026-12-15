"""Préparation phase 2, deuxième campagne : tableau des configurations P2_* et analyse des stagnations.
Usage : PYTHONIOENCODING=utf-8 python tools/agrege_phase2b.py <dossier sim2> > tableau.md"""
import csv, glob, os, re, sys, statistics as st
from collections import defaultdict
dossier = sys.argv[1]
ORDRE = ["P2_R0_M7", "P2_A_V123", "P2_B_V123_rb_plein", "P2_C_V123_rb_reduit", "P2_D_V123_rb_minimal",
         "P2_E_V123_rb_reduit_etoiles2", "P2_F_V123_niveaux_20", "P2_G_V123_niveaux_composes", "P2_H_C_horsligne_4h", "P2_I_C_horsligne_8h_30", "P2_J_C_incub_pause_horsligne"]
PROFILS = ["base", "prudent", "occasionnel", "explorateur"]
d = defaultdict(list)
for f in glob.glob(os.path.join(dossier, "P2_*.csv")):
    if f.endswith("_resume.csv"):
        continue
    with open(f, encoding="utf-8", errors="replace") as h:
        for r in csv.DictReader(h):
            d[(r["config"], r["profil"], r["point"])].append(r)
def q(v, p):
    v = sorted(v); i = (len(v) - 1) * p; a = int(i); b = min(a + 1, len(v) - 1)
    return v[a] + (v[b] - v[a]) * (i - a)
def col(c, p, t, k):
    return [float(r[k]) for r in d.get((c, p, t), [])]
def med(v):
    return "–" if not v else f"{st.median(v):.0f}"
print("# Deuxième campagne : V1+V2+V3, bonus de Rebirth réduits, rentabilité des niveaux (100 graines × 4 profils)\n")
print("Toutes les configurations : achat rapide (correction de l'anomalie « occasionnel »). Rb = Renaissances. La Renaissance n exige le biome n+1 :")
print("les 12 biomes sont terminés à la 11e (« 12 biomes ») ; la 12e est la 1re étoile de maîtrise. Attente max = plus longue période sans progrès (min), médiane [P90]. Simulation seulement.\n")
for p in PROFILS:
    print(f"## Profil « {p} »\n")
    print("| Configuration | parties | Rb 1 h | Rb 5 h | Rb 10 h | Rb 25 h | Rb 50 h | 12 biomes à 25 h | 12 biomes à 50 h | 1re étoile à 25 h | 1re étoile à 50 h | Attente max | Stagnations |")
    print("|---|---|---|---|---|---|---|---|---|---|---|---|---|")
    for c in ORDRE:
        r50 = d.get((c, p, "50 h"), [])
        if not r50:
            continue
        r25 = d.get((c, p, "25 h"), [])
        pc = lambda rr, n: sum(float(r["renaissances"]) >= n for r in rr) / max(1, len(rr)) * 100
        b25, b50, p25, p50 = pc(r25, 11), pc(r50, 11), pc(r25, 12), pc(r50, 12)
        att = col(c, p, "50 h", "stagnation_max_min")
        rb = lambda t: med(col(c, p, t, "renaissances"))
        print(f"| {c} | {len(r50)} | {rb('1 h')} | {rb('5 h')} | {rb('10 h')} | {rb('25 h')} | {rb('50 h')} | {b25:.0f} % | {b50:.0f} % | {p25:.0f} % | {p50:.0f} % | "
              f"{med(att)} [{q(att, .9):.0f}] | {med(col(c, p, '50 h', 'nb_stagnations'))} |")
    print()
# ---- stagnations détaillées
S = defaultdict(list)
for f in glob.glob(os.path.join(dossier, "stag_P2_*.csv")):
    with open(f, encoding="utf-8", errors="replace") as h:
        for r in csv.DictReader(h):
            S[(r["config"], r["profil"])].append(r)
def famille(g):
    g = g.strip('"')
    if g.startswith("Strength"): return "Force"
    if g.startswith("Speed dragon"): return "Vitesse d'un dragon"
    if g.startswith("Speed"): return "Vitesse"
    if g.startswith("Level"): return "Niveau d'un dragon"
    if g.startswith("Renaissance"): return "Économiser pour la Renaissance"
    if "maîtrise" in g: return "Maîtrise (étoiles)"
    if "dragons du biome" in g or g.startswith("biome"): return "Objectif de biome"
    if g.startswith("emplacement"): return "Emplacements"
    if g.startswith("lézard"): return "Lézards"
    return "Autre (" + re.sub(r"\d+", "#", g)[:30] + ")"
def tranche(rb):
    rb = int(rb)
    return "stades 0–3" if rb <= 3 else "stades 4–7" if rb <= 7 else "stades 8–11" if rb <= 11 else "après 12 (étoiles)"
print("# Analyse des longues périodes sans progrès (> 10 min de jeu)\n")
print("Minutes de stagnation par partie (moyenne sur les parties), réparties par stade et par objectif bloquant.\n")
for p in ["base", "occasionnel"]:
    print(f"## Profil « {p} »\n")
    print("| Configuration | min / partie | stades 0–3 | 4–7 | 8–11 | après 12 | 1er objectif bloquant (part) | 2e |")
    print("|---|---|---|---|---|---|---|---|")
    for c in ORDRE:
        rows = S.get((c, p), [])
        n = len({r["graine"] for r in d.get((c, p, "50 h"), [])}) or 1
        if not d.get((c, p, "50 h")):
            continue
        tot = sum(float(r["minutes"]) for r in rows)
        par_t = defaultdict(float); par_g = defaultdict(float)
        for r in rows:
            par_t[tranche(r["stade"])] += float(r["minutes"]); par_g[famille(r["objectif"])] += float(r["minutes"])
        top = sorted(par_g.items(), key=lambda x: -x[1])
        f = lambda k: f"{par_t[k] / tot * 100:.0f} %" if tot else "–"
        g = lambda i: f"{top[i][0]} ({top[i][1] / tot * 100:.0f} %)" if tot and len(top) > i else "–"
        print(f"| {c} | {tot / n:.0f} | {f('stades 0–3')} | {f('stades 4–7')} | {f('stades 8–11')} | {f('après 12 (étoiles)')} | {g(0)} | {g(1)} |")
    print()
# ---- les plus longues attentes (> 60 min) de la référence et de la meilleure candidate
print("## Attentes de plus de 60 min (profil base) : quand et pourquoi\n")
print("| Configuration | nombre / partie | début médian (h de jeu) | stade médian | objectif le plus fréquent |")
print("|---|---|---|---|---|")
for c in ORDRE:
    rows = [r for r in S.get((c, "base"), []) if float(r["minutes"]) > 60]
    n = len({r["graine"] for r in d.get((c, "base", "50 h"), [])}) or 1
    if not d.get((c, "base", "50 h")):
        continue
    if not rows:
        print(f"| {c} | 0 | – | – | – |"); continue
    fam = defaultdict(int)
    for r in rows: fam[famille(r["objectif"])] += 1
    top = max(fam.items(), key=lambda x: x[1])
    print(f"| {c} | {len(rows) / n:.1f} | {st.median(float(r['debut_h']) for r in rows):.1f} | {st.median(int(r['stade']) for r in rows):.0f} | {top[0]} ({top[1] / len(rows) * 100:.0f} %) |")
