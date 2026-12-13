# -*- coding: utf-8 -*-
"""CQ V5 (2026-12-13) : F4 retenue comme variante EXPÉRIMENTALE. SIMULATION de poursuite (géométrie réelle des nids,
tools/simulation_poursuite_v3.py) ; ce n'est pas une validation, des essais réels restent nécessaires.

Contenu :
  1. 12 biomes × 3 nids × 5 tailles : niveau requis (vitesse L, force 1,7 L) pour réussir au moins 2 nids sur 3,
     avec chaque bonus gratuit pris séparément puis tous ensemble ;
  2. VITESSE SEULE (force 0) et FORCE SEULE (vitesse 0) : niveau requis, « — » si impossible ;
  3. profils débutant, occasionnel, intermédiaire, avancé (+ monture, explorateurs, entraînement, tous les bonus) :
     œufs réussis biome par biome ;
  4. coûts en pièces (vraies formules de prix de GameConfig) des niveaux requis et des bonus.
Les temps de progression viennent du simulateur économique : tools/compare_f4_progression.luau.
Sorties : REFERENCES/maquettes_phase9/v3_simulations/equilibrage_F4_profils.md (+ .png)
"""
import os, sys, math
sys.path.insert(0, os.path.dirname(__file__))
import simulation_poursuite_v3 as S
import equilibrage_F as EF
from PIL import Image, ImageDraw, ImageFont

NOM, VG, MINI, MODE = EF.VARIANTES[4]  # F4
assert NOM.startswith("F4")
S.gardien = lambda b, F=None: (VG(b), 28 + 1.5 * (b - 1))
F = dict(EF.V2)
NOMS = EF.NOMS
KG = dict(EF.OEUFS)
BONUS = EF.BONUS
LMAX, FMAX = 30, 50

# prix réels (GameConfig.Upgrades, Training, Explorers ; PROVISOIRES)
def prix_vit(n):
    return sum(250 * 1.6 ** i for i in range(n))
def prix_force(n):
    return sum(250 * 1.55 ** i for i in range(n))
def prix_entr(paliers):
    return sum(1500 * 1.6 ** i for i in range(paliers))
def prix_explo(b):
    # 2 explorateurs de rareté moyenne (rang 2) au niveau min(20, 2b) : 2e emplacement + niveaux des deux
    niv = min(20, 2 * b)
    lv = sum(400 * (1 + 0.35 * 2) * 1.45 ** i for i in range(niv))
    return 25_000 + 2 * lv


def ok(b, kg, vit, force, bonus, o):
    s = EF.stats(vit, force, bonus, b, F)
    return EF.reussis(b, kg, s, F, MINI[o], MODE)[0]


def requis_couple(b, o, bonus):
    for L in range(LMAX + 1):
        if ok(b, KG[o], L, round(1.7 * L), bonus, o) >= 2:
            return L
    return None


def requis_seul(b, o, bonus, quoi):
    top = LMAX if quoi == "vit" else FMAX
    for n in range(top + 1):
        v, f = (n, 0) if quoi == "vit" else (0, n)
        if ok(b, KG[o], v, f, bonus, o) >= 2:
            return n
    return None


PROFILS = {"Débutant": 0.5, "Occasionnel": 1.0, "Intermédiaire": 1.6, "Avancé": 2.2}


# CQ V6 : arrondi classique (round() de Python arrondit au pair : 0,5 → 0, 2,5 → 2, d'où un débutant plus faible au
# biome 2 qu'au biome 1 dans la version précédente) et niveau de départ propre au profil (avant : tous à 0 au biome 1,
# donc un joueur « avancé » échouait au gros œuf du biome 1, ce qui contredisait le reste du rapport).
DEPART = {"Débutant": 0, "Occasionnel": 1, "Intermédiaire": 2, "Avancé": 4}


def niveau(profil, b):
    return min(LMAX, DEPART[profil] + math.floor(PROFILS[profil] * (b - 1) + 0.5))


def cout(v, f):
    return prix_vit(v) + prix_force(f)


def moins_cher(b, o, bonus):
    """Combinaison (vitesse, force) la moins chère qui réussit 2 nids sur 3 (la force est cherchée par dichotomie)."""
    best = None
    for v in range(LMAX + 1):
        if ok(b, KG[o], v, FMAX, bonus, o) < 2:
            continue
        lo, hi = 0, FMAX
        while lo < hi:
            m = (lo + hi) // 2
            if ok(b, KG[o], v, m, bonus, o) >= 2:
                hi = m
            else:
                lo = m + 1
        c = cout(v, lo)
        if best is None or c < best[0]:
            best = (c, v, lo)
    return best


def run():
    md = ["# Équilibrage F4 (EXPÉRIMENTAL) — profils, force et vitesse séparées, coûts — SIMULATION", "",
          "Gardiens 14 + 1,5 × (biome − 1) ; ralentissement minimal 0/4/8/13/18 % (Petit → Gros), réduit par la force "
          "jusqu'à la moitié au plus. Réussite = au moins 2 nids sur 3 (poursuite sur la vraie géométrie). "
          "Niveau L = vitesse L et force 1,7 L. Ceci n'est pas une validation : essais réels nécessaires.", ""]
    # 1. niveau requis par bonus
    req = {}
    for bn, bonus in BONUS.items():
        for b in range(1, 13):
            for o in NOMS:
                req[(bn, b, o)] = requis_couple(b, o, bonus)
    md += ["## 1. Niveau requis (vitesse L, force 1,7 L) et coût en pièces", ""]
    for bn in BONUS:
        md += [f"### Bonus : {bn}", "", "| Biome | " + " | ".join(NOMS) + " | coût du Gros (pièces) |",
               "|---|" + "---|" * (len(NOMS) + 1)]
        for b in range(1, 13):
            cells = []
            for o in NOMS:
                L = req[(bn, b, o)]
                cells.append("impossible" if L is None else str(L))
            Lg = req[(bn, b, "Gros")]
            cout = "—" if Lg is None else f"{prix_vit(Lg) + prix_force(round(1.7 * Lg)):,.0f}".replace(",", " ")
            md.append(f"| B{b} | " + " | ".join(cells) + f" | {cout} |")
        imposs = [(b, o) for b in range(1, 13) for o in NOMS if req[(bn, b, o)] is None]
        md += ["", f"Situations impossibles : **{len(imposs)}** " + (", ".join(f"B{b} {o}" for b, o in imposs) or "—"), ""]
    # 2. vitesse seule / force seule (sans bonus et avec tous les bonus gratuits)
    md += ["## 2. Vitesse seule (force 0) et force seule (vitesse 0)", "",
           "Niveau requis ; « — » = impossible avec une seule des deux améliorations.", ""]
    seul = {}
    for bn in ("aucun", "tous"):
        md += [f"### Bonus : {bn}", "", "| Biome | " + " | ".join(f"{o} vit / force" for o in NOMS) + " |",
               "|---|" + "---|" * len(NOMS)]
        for b in range(1, 13):
            cells = []
            for o in NOMS:
                v = requis_seul(b, o, BONUS[bn], "vit")
                f = requis_seul(b, o, BONUS[bn], "force")
                seul[(bn, b, o)] = (v, f)
                cells.append(f"{'—' if v is None else v} / {'—' if f is None else f}")
            md.append(f"| B{b} | " + " | ".join(cells) + " |")
        md.append("")
    # 3. profils
    md += ["## 3. Profils : œufs réussis par biome (sur 5 tailles)", "",
           "Rythme (hypothèse PROVISOIRE) : niveau L à l'arrivée au biome b = départ + facteur × (b − 1), arrondi "
           "classique ; débutant 0 + 0,5, occasionnel 1 + 1,0, intermédiaire 2 + 1,6, avancé 4 + 2,2. "
           "Chaque total est la somme de sa ligne (vérifié par le script).", "",
           "| Profil | " + " | ".join(f"B{b}" for b in range(1, 13)) + " |", "|---|" + "---|" * 12]
    for pn in PROFILS:
        md.append(f"| niveau L {pn} | " + " | ".join(str(niveau(pn, b)) for b in range(1, 13)) + " |")
    md.append("")
    prof = {}
    for pn in PROFILS:
        for bn, bonus in BONUS.items():
            row = []
            for b in range(1, 13):
                L = niveau(pn, b)
                row.append(sum(1 for o in NOMS if ok(b, KG[o], L, round(1.7 * L), bonus, o) >= 2))
            prof[(pn, bn)] = row
            assert len(row) == 12 and all(0 <= x <= 5 for x in row)
    md += ["| Profil | Bonus | " + " | ".join(f"B{b}" for b in range(1, 13)) + " | total /60 |",
           "|---|---|" + "---|" * 13]
    for pn in PROFILS:
        for bn in BONUS:
            r = prof[(pn, bn)]
            md.append(f"| {pn} | {bn} | " + " | ".join(str(x) for x in r) + f" | {sum(r)} |")
    md += ["", "## 4. Coût des bonus gratuits (pièces du jeu, valeurs PROVISOIRES)", "",
           "| Biome | entraînement (paliers payés) | explorateurs (2e place + niveaux de 2 explorateurs) |", "|---|---|---|"]
    for b in range(1, 13):
        md.append(f"| B{b} | {prix_entr(min(12, b)):,.0f} ({min(12, b)} paliers) | {prix_explo(b):,.0f} |".replace(",", " "))
    md += ["", "Monture : un dragon déjà possédé + une selle (prix de GameConfig.Saddles) ; aucun Robux.", ""]
    md += ["## 5. Chemin le moins cher (vitesse et force choisies librement)", "",
           "Section 1 impose force = 1,7 × vitesse : c'est ce couplage qui produit le coût de 108 milliards (la force 44 "
           "coûte 1 000 fois plus que la vitesse 26). Ici, la combinaison la moins chère qui réussit 2 nids sur 3.", ""]
    for bn in ("aucun", "tous"):
        md += [f"### Bonus : {bn}", "", "| Biome | " + " | ".join(NOMS) + " |", "|---|" + "---|" * len(NOMS)]
        for b in range(1, 13):
            cells = []
            for o in NOMS:
                m = moins_cher(b, o, BONUS[bn])
                cells.append("impossible" if m is None else f"{m[0]:,.0f} (v{m[1]} f{m[2]})".replace(",", " "))
            md.append(f"| B{b} | " + " | ".join(cells) + " |")
        md.append("")
    path = os.path.join(S.OUT, "equilibrage_F4_profils.md")
    open(path, "w", encoding="utf-8").write("\n".join(md) + "\n")
    image(prof, req, os.path.join(S.OUT, "equilibrage_F4_profils.png"))
    tot = {bn: sum(1 for b in range(1, 13) for o in NOMS if req[(bn, b, o)] is None) for bn in BONUS}
    print("impossibles :", tot)
    for pn in PROFILS:
        print(pn, {bn: sum(prof[(pn, bn)]) for bn in BONUS})


def image(prof, req, chemin):
    cw, ch = 34, 22
    rows = [(pn, bn) for pn in PROFILS for bn in BONUS]
    W = 280 + 13 * cw + 40
    H = 70 + len(rows) * ch + 30
    img = Image.new("RGB", (W, H), "white")
    d = ImageDraw.Draw(img)
    try:
        f = ImageFont.truetype("arial.ttf", 13)
        fb = ImageFont.truetype("arialbd.ttf", 14)
    except OSError:
        f = fb = ImageFont.load_default()
    d.text((10, 8), "F4 (expérimental) : œufs réussis par biome (sur 5 tailles), SIMULATION", fill="black", font=fb)
    d.text((10, 28), "vert = 5 · jaune = 3-4 · orange = 1-2 · rouge = 0", fill=(90, 90, 90), font=f)
    for b in range(12):
        d.text((280 + b * cw + 8, 48), f"B{b + 1}", fill="black", font=f)
    d.text((280 + 12 * cw + 6, 48), "total", fill="black", font=f)
    for i, (pn, bn) in enumerate(rows):
        y = 70 + i * ch
        d.text((10, y + 3), f"{pn} · {bn}", fill="black", font=f)
        d.text((280 + 12 * cw + 10, y + 3), f"{sum(prof[(pn, bn)])}/60", fill="black", font=fb)
        for b, n in enumerate(prof[(pn, bn)]):
            c = (76, 175, 80) if n == 5 else (240, 200, 60) if n >= 3 else (240, 150, 50) if n >= 1 else (220, 70, 60)
            d.rectangle([280 + b * cw, y, 280 + b * cw + cw - 2, y + ch - 2], fill=c)
            d.text((280 + b * cw + 12, y + 3), str(n), fill="black", font=f)
    img.save(chemin)


if __name__ == "__main__":
    run()
