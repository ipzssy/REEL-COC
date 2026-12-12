# -*- coding: utf-8 -*-
"""Équilibrage complet (validation provisoire des gardiens V5.1, 2026-12-12). SIMULATION : aucune valeur du jeu n'est
modifiée. Réutilise la poursuite 2D de simulation_poursuite_v3.py (règles relevées dans le code).

Questions de l'utilisateur :
  - 12 biomes, 36 nids, 5 tailles d'œufs ; niveaux de force et de vitesse ; montures ; explorateurs ; entraînement ; Rebirth ;
  - le joueur gratuit atteint tout le jeu avec sa progression normale ;
  - petits œufs accessibles aux débutants, gros œufs = plus de progression et de maîtrise ;
  - un joueur avancé ne doit pas supprimer complètement la difficulté dès les premiers biomes.

Méthode : une ÉCHELLE DE PROGRESSION (niveau L = niveau de vitesse L, niveau de force 1,7 L, plafonds du jeu 30 / 50) ;
pour chaque biome et chaque œuf : niveau minimal L qui réussit au moins 2 nids sur 3, sans bonus puis avec monture +
2 explorateurs + entraînement. Le Rebirth ne change pas les formules de vitesse : il multiplie les revenus, donc fait
monter L plus vite (ligne « niveau atteint » des profils, hypothèse PROVISOIRE de rythme).
Sorties : REFERENCES/maquettes_phase9/v3_simulations/equilibrage_complet.md + .png
"""
import os, sys
sys.path.insert(0, os.path.dirname(__file__))
import simulation_poursuite_v3 as S
from PIL import Image, ImageDraw, ImageFont

V2 = dict(S.V2)
OEUFS = S.OEUFS  # Petit 2, Moyen 4, Demi-grand 7, Grand 11, Gros 16 kg

# ---- propositions (vitesse du gardien par biome ; poids par biome selon la taille de l'œuf) ----
PROPOSITIONS = [
    ("A. Actuel", lambda b: 14 + 1.6 * (b - 1), {o: 0.0 for o, _ in OEUFS}),
    ("B. Recommandation précédente (+1,8 ; +8 %)", lambda b: 14 + 1.8 * (b - 1), {o: 0.08 for o, _ in OEUFS}),
    ("C. Œufs différenciés (+1,6 ; 0/3/6/9/12 %)", lambda b: 14 + 1.6 * (b - 1),
     {"Petit": 0.0, "Moyen": 0.03, "Demi-grand": 0.06, "Grand": 0.09, "Gros": 0.12}),
    ("D. Différenciés + fin plus dure (+1,6 puis +2,2 dès le 7)", lambda b: 14 + 1.6 * (b - 1) + 0.6 * max(0, b - 6),
     {"Petit": 0.0, "Moyen": 0.03, "Demi-grand": 0.06, "Grand": 0.09, "Gros": 0.12}),
    ("E. Gros œufs exigeants (+1,7 ; 0/2/6/12/18 %)", lambda b: 14 + 1.7 * (b - 1),
     {"Petit": 0.0, "Moyen": 0.02, "Demi-grand": 0.06, "Grand": 0.12, "Gros": 0.18}),
    # NOUVEAU levier (réglage, pas une nouvelle mécanique) : ralentissement minimal par taille d'œuf, que la force
    # n'efface pas (aujourd'hui une force ≥ 2 × poids annule tout ralentissement)
    ("F. Charge incompressible (+1,6 ; ralentissement mini 0/4/8/13/18 %)", lambda b: 14 + 1.6 * (b - 1),
     {o: 0.0 for o, _ in OEUFS}, {"Petit": 0.0, "Moyen": 0.04, "Demi-grand": 0.08, "Grand": 0.13, "Gros": 0.18}),
    ("G. Charge incompressible + progression douce (+1,7 ; 0/0/3/6/9 % ; mini 0/4/8/13/18 %)", lambda b: 14 + 1.7 * (b - 1),
     {"Petit": 0.0, "Moyen": 0.0, "Demi-grand": 0.03, "Grand": 0.06, "Gros": 0.09},
     {"Petit": 0.0, "Moyen": 0.04, "Demi-grand": 0.08, "Grand": 0.13, "Gros": 0.18}),
]
PLANCHER = {}  # proposition -> ralentissement minimal par œuf (0 par défaut)

LMAX = 30


def stats(L, bonus, b, F):
    s = dict(vit=min(30, L), force=min(50, round(1.7 * L)), index=0.0, comp=0.0, explo=0.0, entr=0.0, selle=None)
    if bonus:
        niv = min(F["explo_niv_max"], 2 * b)
        s["explo"] = min(F["explo_plafond"], 2 * (F["explo_base"] + F["explo_rar"] * 2 + F["explo_niv"] * niv))
        s["entr"] = min(F["entr_plafond"], F["entr_palier"] * b)
        s["selle"] = (0.20, 0.05)
    return s


def nids_ok(b, kg, s, F, mini=0.0):
    vp, vl = S.vitesses(s, kg, F)
    vp = min(vp, vl * (1 - mini))
    return sum(1 for n in S.NIDS if S.poursuite(b, n, vp, vl, F=F)[0]), vp


def niveau_requis(b, o, kg_eff, bonus, F, mini=0.0):
    for L in range(0, LMAX + 1):
        if nids_ok(b, kg_eff, stats(L, bonus, b, F), F, mini)[0] >= 2:
            return L
    return None  # impossible même au maximum


# profils de rythme (niveau L atteint en arrivant au biome b) : hypothèses PROVISOIRES
RYTHMES = {
    "Débutant (aucun achat)": lambda b: 0,
    "Gratuit occasionnel": lambda b: min(30, round(1.5 * (b - 1))),
    "Gratuit régulier (R0-R3)": lambda b: min(30, round(2.0 * b)),
    "Avancé (R6+, revenus × 4)": lambda b: min(30, round(2.6 * b)),
}


def run():
    resultats = {}
    for prop in PROPOSITIONS:
        nom, vg, poids = prop[0], prop[1], prop[2]
        mini = prop[3] if len(prop) > 3 else {o: 0.0 for o, _ in OEUFS}
        S.gardien = (lambda f: (lambda b, F=None: (f(b), 28 + 1.5 * (b - 1))))(vg)
        F = dict(V2)
        table = {}
        for b in range(1, 13):
            for o, kg in OEUFS:
                kg_eff = kg * (1 + poids[o] * (b - 1))
                table[(b, o, False)] = niveau_requis(b, o, kg_eff, False, F, mini[o])
                table[(b, o, True)] = niveau_requis(b, o, kg_eff, True, F, mini[o])
        # critères
        crit = {}
        for r, f in RYTHMES.items():
            ok = sum(1 for b in range(1, 13) for o, _ in OEUFS
                     if table[(b, o, False)] is not None and table[(b, o, False)] <= f(b))
            okb = sum(1 for b in range(1, 13) for o, _ in OEUFS
                      if table[(b, o, True)] is not None and table[(b, o, True)] <= f(b))
            petit12 = all(table[(b, "Petit", False)] is not None and table[(b, "Petit", False)] <= f(b) for b in range(1, 13))
            petit12b = all(table[(b, "Petit", True)] is not None and table[(b, "Petit", True)] <= f(b) for b in range(1, 13))
            gros_b = sum(1 for b in range(1, 13) if table[(b, "Gros", True)] is not None and table[(b, "Gros", True)] <= f(b))
            crit[r] = (ok, okb, petit12, petit12b, gros_b)
        # trivialisation : joueur de fin de partie (L = 30, tous bonus) dans les biomes 1 à 4 : marge sur le gros œuf
        s_fin = stats(30, True, 12, F)
        marges = []
        for b in range(1, 5):
            kg_eff = 16 * (1 + poids["Gros"] * (b - 1))
            vp, vl = S.vitesses(s_fin, kg_eff, F)
            vp = min(vp, vl * (1 - mini["Gros"]))
            marges.append(round(min(S.poursuite(b, n, vp, vl, F=F)[1] for n in S.NIDS), 1))
        # gros œuf impossible sans bonus ?
        imposs = [b for b in range(1, 13) if table[(b, "Gros", False)] is None]
        resultats[nom] = dict(table=table, crit=crit, marges_fin=marges, gros_impossible_sans_bonus=imposs,
                              vg=[round(vg(b), 1) for b in range(1, 13)])
    return resultats


def image(res, chemin):
    f = ImageFont.truetype("arial.ttf", 13)
    fb = ImageFont.truetype("arialbd.ttf", 15)
    cw, ch = 34, 18
    bloc = 5 * cw + 30
    W = 150 + 2 * bloc + 40
    H = 70 + len(res) * (12 * ch + 60)
    im = Image.new("RGB", (W, H), "white")
    d = ImageDraw.Draw(im)
    d.text((10, 8), "Niveau de progression requis (vitesse L, force 1,7 L) pour réussir 2 nids sur 3", fill="black", font=fb)
    d.text((10, 30), "vert ≤ 6 · jaune ≤ 14 · orange ≤ 22 · rouge ≤ 30 · noir = impossible", fill="black", font=f)
    def col(L):
        if L is None:
            return (40, 40, 40)
        return (80, 180, 90) if L <= 6 else (235, 205, 60) if L <= 14 else (240, 150, 60) if L <= 22 else (220, 70, 60)
    y = 60
    for nom, r in res.items():
        d.text((10, y), nom, fill="black", font=fb)
        for k, bonus in enumerate((False, True)):
            x0 = 150 + k * bloc
            d.text((x0, y + 20), "avec monture + explo + entr." if bonus else "sans bonus", fill="black", font=f)
            for o, (on, _) in enumerate(OEUFS):
                d.text((x0 + o * cw + 2, y + 38), on[:5], fill="black", font=f)
            for b in range(1, 13):
                if k == 0:
                    d.text((110, y + 56 + (b - 1) * ch), f"B{b}", fill="black", font=f)
                for o, (on, _) in enumerate(OEUFS):
                    L = r["table"][(b, on, bonus)]
                    xx, yy = x0 + o * cw, y + 56 + (b - 1) * ch
                    d.rectangle([xx, yy, xx + cw - 3, yy + ch - 3], fill=col(L))
                    d.text((xx + 8, yy + 1), "—" if L is None else str(L), fill="white" if L is None or L > 14 else "black", font=f)
        y += 12 * ch + 60
    im.save(chemin)


if __name__ == "__main__":
    res = run()
    md = ["# Équilibrage complet — SIMULATION (tools/equilibrage_complet.py), aucune valeur appliquée", "",
          "Échelle : niveau L = niveau de vitesse L et de force 1,7 L (plafonds 30 / 50). Réussite = au moins 2 nids sur 3.",
          "Bonus = monture courante (+20 %), 2 explorateurs de rareté moyenne (formules V2), entraînement (+0,25/biome, plafond 3).",
          "Le Rebirth agit sur les revenus (multiplicateur 1 + 0,5 × R), donc sur le rythme L atteint (profils ci-dessous, hypothèses).",
          ""]
    for nom, r in res.items():
        md.append(f"## {nom}")
        md.append("Vitesse des gardiens : " + " · ".join(str(v) for v in r["vg"]))
        md.append("")
        md.append("| Biome | " + " | ".join(o for o, _ in OEUFS) + " | (avec bonus) " + " | ".join(o for o, _ in OEUFS) + " |")
        md.append("|---|" + "---|" * 10)
        for b in range(1, 13):
            sans = [str(r["table"][(b, o, False)]) if r["table"][(b, o, False)] is not None else "impossible" for o, _ in OEUFS]
            avec = [str(r["table"][(b, o, True)]) if r["table"][(b, o, True)] is not None else "impossible" for o, _ in OEUFS]
            md.append(f"| {b} | " + " | ".join(sans) + " | | " + " | ".join(avec) + " |")
        md.append("")
        md.append("| Rythme | œufs réussis sans bonus (/60) | avec bonus gratuits (/60) | petit œuf 12 biomes sans / avec bonus | gros œuf avec bonus (biomes /12) |")
        md.append("|---|---|---|---|---|")
        for rn, (a, bb, p, pb, gb) in r["crit"].items():
            md.append(f"| {rn} | {a} | {bb} | {'oui' if p else 'NON'} / {'oui' if pb else 'NON'} | {gb} |")
        md.append("")
        md.append(f"Joueur de fin de partie (L 30, tous bonus) revenu aux biomes 1-4, marge minimale sur le gros œuf (studs) : "
                  f"{r['marges_fin']}  · gros œuf impossible sans bonus aux biomes : {r['gros_impossible_sans_bonus'] or 'aucun'}")
        md.append("")
        print(nom, {k: v for k, v in r["crit"].items()}, "marges fin", r["marges_fin"], "gros impossible", r["gros_impossible_sans_bonus"])
    open(os.path.join(S.OUT, "equilibrage_complet.md"), "w", encoding="utf-8").write("\n".join(md) + "\n")
    image(res, os.path.join(S.OUT, "equilibrage_complet.png"))
