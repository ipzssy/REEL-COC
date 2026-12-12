# -*- coding: utf-8 -*-
"""Variantes de la proposition F (CQ V4 phase 9, 2026-12-12). SIMULATION : aucune valeur du jeu n'est modifiée.

Choix de l'utilisateur : F comme base de travail (ralentissement minimal par taille d'œuf, que la force n'efface pas),
valeurs NON définitives. Exigences : la force réduit le poids ressenti sans supprimer la différence entre les tailles ;
aucun biome inaccessible sans Robux ; petits œufs accessibles avec une progression raisonnable ; gros œufs = défi ;
aucun gardien adaptatif (un joueur avancé constate ses progrès dans les premiers biomes).

Balayage : 12 biomes × 3 nids × 5 œufs ; niveaux de vitesse 0-30 et de force 0-50 (échelle couplée + grille libre) ;
bonus pris séparément (aucun, monture, explorateurs, entraînement, tous) ; rythmes débutant / intermédiaire / régulier /
avancé ; stades de Rebirth R0, R3, R6, R9 (le Rebirth multiplie les revenus, donc accélère la progression : hypothèse).
Sorties : REFERENCES/maquettes_phase9/v3_simulations/equilibrage_F.md + equilibrage_F.png + equilibrage_F_grille.png
"""
import os, sys, math
sys.path.insert(0, os.path.dirname(__file__))
import simulation_poursuite_v3 as S
from PIL import Image, ImageDraw, ImageFont

V2 = dict(S.V2)
OEUFS = S.OEUFS
NOMS = [o for o, _ in OEUFS]
LMAX = 30

# (nom, vitesse gardien(b), plancher par œuf, mode du plancher)
#   mode "fixe" : ralentissement minimal constant ; "force" : le plancher baisse avec la force, jamais sous la moitié
VARIANTES = [
    ("F0. F telle que proposée (+1,6 ; 0/4/8/13/18 %)", lambda b: 14 + 1.6 * (b - 1),
     dict(zip(NOMS, (0, .04, .08, .13, .18))), "fixe"),
    ("F1. Plancher adouci (+1,6 ; 0/3/6/10/14 %)", lambda b: 14 + 1.6 * (b - 1),
     dict(zip(NOMS, (0, .03, .06, .10, .14))), "fixe"),
    ("F2. La force réduit le plancher, jamais sous 50 % (+1,6 ; 0/4/8/13/18 %)", lambda b: 14 + 1.6 * (b - 1),
     dict(zip(NOMS, (0, .04, .08, .13, .18))), "force"),
    ("F3. Fin moins raide (+1,5 ; 0/4/8/13/18 %)", lambda b: 14 + 1.5 * (b - 1),
     dict(zip(NOMS, (0, .04, .08, .13, .18))), "fixe"),
    ("F4. F2 + fin moins raide (+1,5 ; force → plancher ≥ 50 %)", lambda b: 14 + 1.5 * (b - 1),
     dict(zip(NOMS, (0, .04, .08, .13, .18))), "force"),
    ("F5. F4 avec plancher adouci (+1,5 ; 0/3/6/10/14 %, force → ≥ 50 %)", lambda b: 14 + 1.5 * (b - 1),
     dict(zip(NOMS, (0, .03, .06, .10, .14))), "force"),
]

BONUS = {
    "aucun": dict(selle=False, explo=False, entr=False),
    "monture": dict(selle=True, explo=False, entr=False),
    "explorateurs": dict(selle=False, explo=True, entr=False),
    "entraînement": dict(selle=False, explo=False, entr=True),
    "tous": dict(selle=True, explo=True, entr=True),
}


def stats(vit, force, bonus, b, F):
    s = dict(vit=min(30, vit), force=min(50, force), index=0.0, comp=0.0, explo=0.0, entr=0.0, selle=None)
    if bonus["explo"]:
        niv = min(F["explo_niv_max"], 2 * b)
        s["explo"] = min(F["explo_plafond"], 2 * (F["explo_base"] + F["explo_rar"] * 2 + F["explo_niv"] * niv))
    if bonus["entr"]:
        s["entr"] = min(F["entr_plafond"], F["entr_palier"] * b)
    if bonus["selle"]:
        s["selle"] = (0.20, 0.05)
    return s


def plancher(mini, mode, force):
    if mode == "force":
        return mini * (1 - 0.5 * min(50, force) / 50)
    return mini


def reussis(b, kg, s, F, mini, mode):
    vp, vl = S.vitesses(s, kg, F)
    vp = min(vp, vl * (1 - plancher(mini, mode, s["force"])))
    return sum(1 for n in S.NIDS if S.poursuite(b, n, vp, vl, F=F)[0]), vp, vl


def requis(b, o, kg, bonus, F, mini, mode):
    for L in range(0, LMAX + 1):
        if reussis(b, kg, stats(L, round(1.7 * L), bonus, b, F), F, mini, mode)[0] >= 2:
            return L
    return None


# rythme : niveau L atteint en arrivant au biome b, selon le profil et le stade de Rebirth (hypothèse PROVISOIRE :
# revenus × (1 + 0,5 R), progression ∝ racine des revenus, car les prix des niveaux montent)
def rythme(base, R):
    return lambda b: min(LMAX, round(base * (b - 1) * math.sqrt(1 + 0.5 * R)))


PROFILS = {
    "Débutant": 0.0,
    "Intermédiaire": 1.2,
    "Régulier": 1.6,
    "Avancé": 2.2,
}
REBIRTHS = [0, 3, 6, 9]


def run():
    res = {}
    for nom, vg, mini, mode in VARIANTES:
        S.gardien = (lambda f: (lambda b, F=None: (f(b), 28 + 1.5 * (b - 1))))(vg)
        F = dict(V2)
        t = {}
        for bn, bonus in BONUS.items():
            for b in range(1, 13):
                for o, kg in OEUFS:
                    t[(bn, b, o)] = requis(b, o, kg, bonus, F, mini[o], mode)
        imposs = {bn: [(b, o) for b in range(1, 13) for o in NOMS if t[(bn, b, o)] is None] for bn in BONUS}
        prof = {}
        for pn, base in PROFILS.items():
            for R in REBIRTHS:
                f = rythme(base, R)
                for bn in ("aucun", "tous"):
                    ok = sum(1 for b in range(1, 13) for o in NOMS if t[(bn, b, o)] is not None and t[(bn, b, o)] <= f(b))
                    petit = sum(1 for b in range(1, 13) if t[(bn, b, "Petit")] is not None and t[(bn, b, "Petit")] <= f(b))
                    gros = sum(1 for b in range(1, 13) if t[(bn, b, "Gros")] is not None and t[(bn, b, "Gros")] <= f(b))
                    prof[(pn, R, bn)] = (ok, petit, gros)
        # progrès visible : joueur de fin de partie (vitesse 30, force 50, tous bonus) dans les biomes 1-4
        fin = stats(30, 50, BONUS["tous"], 12, F)
        marges = {}
        for o, kg in (OEUFS[0], OEUFS[-1]):
            ms = []
            for b in range(1, 5):
                _, vp, vl = reussis(b, kg, fin, F, mini[o], mode)
                ms.append(round(min(S.poursuite(b, n, vp, vl, F=F)[1] for n in S.NIDS), 1))
            marges[o] = ms
        # écart petit / gros au maximum : la force ne doit pas l'effacer
        vp_p, _ = S.vitesses(fin, 2, F)
        vp_g, vl = S.vitesses(fin, 16, F)
        vp_g = min(vp_g, vl * (1 - plancher(mini["Gros"], mode, 50)))
        ecart = round(100 * (1 - vp_g / vp_p), 1)
        res[nom] = dict(t=t, imposs=imposs, prof=prof, marges=marges, ecart=ecart, vg=[round(vg(b), 1) for b in range(1, 13)],
                        mini=mini, mode=mode)
        print(nom, "| impossibles sans bonus", len(imposs["aucun"]), "tous bonus", len(imposs["tous"]), "| écart", ecart)
    return res


def grille(res_nom, vg, mini, mode, chemin):
    """Grille libre vitesse × force (biomes 6 et 12, petit et gros œuf, bonus gratuits) pour une variante."""
    S.gardien = (lambda f: (lambda b, F=None: (f(b), 28 + 1.5 * (b - 1))))(vg)
    F = dict(V2)
    f = ImageFont.truetype("arial.ttf", 12)
    fb = ImageFont.truetype("arialbd.ttf", 14)
    cs = 11
    panels = [(6, "Petit"), (6, "Gros"), (12, "Petit"), (12, "Gros")]
    W, H = 40 + len(panels) * (31 * cs + 40), 90 + 26 * cs + 40
    im = Image.new("RGB", (W, H), "white")
    d = ImageDraw.Draw(im)
    d.text((10, 8), "Grille vitesse (0-30, horizontal) × force (0-50 par pas de 2, vertical) — " + res_nom, fill="black", font=fb)
    d.text((10, 28), "bonus gratuits (monture + 2 explorateurs + entraînement) · vert = 3 nids, jaune = 2, orange = 1, rouge = 0",
           fill="black", font=f)
    kg_of = dict(OEUFS)
    for k, (b, o) in enumerate(panels):
        x0, y0 = 40 + k * (31 * cs + 40), 70
        d.text((x0, y0 - 18), f"Biome {b} · œuf {o}", fill="black", font=fb)
        for fi, force in enumerate(range(0, 51, 2)):
            for vit in range(0, 31):
                n = reussis(b, kg_of[o], stats(vit, force, BONUS["tous"], b, F), F, mini[o], mode)[0]
                c = [(220, 70, 60), (240, 150, 60), (235, 205, 60), (80, 180, 90)][n]
                yy = y0 + (25 - fi) * cs
                d.rectangle([x0 + vit * cs, yy, x0 + vit * cs + cs - 2, yy + cs - 2], fill=c)
    im.save(chemin)


def image(res, chemin):
    f = ImageFont.truetype("arial.ttf", 13)
    fb = ImageFont.truetype("arialbd.ttf", 15)
    cw, ch = 34, 18
    bloc = 5 * cw + 30
    W = 150 + 2 * bloc + 40
    H = 70 + len(res) * (12 * ch + 80)
    im = Image.new("RGB", (W, H), "white")
    d = ImageDraw.Draw(im)
    d.text((10, 8), "Variantes de F : niveau L requis (vitesse L, force 1,7 L) pour 2 nids sur 3", fill="black", font=fb)
    d.text((10, 30), "vert ≤ 6 · jaune ≤ 14 · orange ≤ 22 · rouge ≤ 30 · noir = impossible", fill="black", font=f)

    def col(L):
        if L is None:
            return (40, 40, 40)
        return (80, 180, 90) if L <= 6 else (235, 205, 60) if L <= 14 else (240, 150, 60) if L <= 22 else (220, 70, 60)

    y = 60
    for nom, r in res.items():
        d.text((10, y), nom, fill="black", font=fb)
        d.text((10, y + 18), f"écart petit/gros au maximum : {r['ecart']} %", fill=(90, 90, 90), font=f)
        for k, bn in enumerate(("aucun", "tous")):
            x0 = 150 + k * bloc
            d.text((x0, y + 36), "sans bonus" if bn == "aucun" else "monture + explo + entraînement", fill="black", font=f)
            for o, on in enumerate(NOMS):
                d.text((x0 + o * cw + 2, y + 54), on[:5], fill="black", font=f)
            for b in range(1, 13):
                if k == 0:
                    d.text((110, y + 72 + (b - 1) * ch), f"B{b}", fill="black", font=f)
                for o, on in enumerate(NOMS):
                    L = r["t"][(bn, b, on)]
                    xx, yy = x0 + o * cw, y + 72 + (b - 1) * ch
                    d.rectangle([xx, yy, xx + cw - 3, yy + ch - 3], fill=col(L))
                    d.text((xx + 8, yy + 1), "—" if L is None else str(L), fill="white" if L is None or L > 14 else "black", font=f)
        y += 12 * ch + 80
    im.save(chemin)


if __name__ == "__main__":
    res = run()
    md = ["# Variantes de la proposition F — SIMULATION (tools/equilibrage_F.py), aucune valeur appliquée", "",
          "Base choisie par l'utilisateur : F (ralentissement minimal par taille d'œuf, que la force n'efface pas). "
          "Niveau L = vitesse L et force 1,7 L (plafonds 30 / 50). Réussite = au moins 2 nids sur 3.",
          "Bonus gratuits : monture courante (+20 %), 2 explorateurs de rareté moyenne, entraînement (+0,25/biome, plafond 3).",
          "Rythmes (hypothèse PROVISOIRE) : L atteint au biome b = base × (b − 1) × √(1 + 0,5 R) ; base débutant 0, "
          "intermédiaire 1,2, régulier 1,6, avancé 2,2.", ""]
    for nom, r in res.items():
        md += [f"## {nom}", "Vitesse des gardiens : " + " · ".join(str(v) for v in r["vg"]),
               f"Écart de vitesse petit / gros œuf pour un joueur au maximum : **{r['ecart']} %** (0 % = la force efface tout).", ""]
        md.append("| Bonus | situations impossibles (œufs × biomes, sur 60) | lesquelles |")
        md.append("|---|---|---|")
        for bn, l in r["imposs"].items():
            md.append(f"| {bn} | {len(l)} | {', '.join(f'B{b} {o}' for b, o in l) or '—'} |")
        md.append("")
        md.append("| Profil | R | œufs réussis sans bonus / avec (sur 60) | petit œuf : biomes réussis sans / avec (sur 12) | gros œuf : sans / avec (sur 12) |")
        md.append("|---|---|---|---|---|")
        for pn in PROFILS:
            for R in REBIRTHS:
                a = r["prof"][(pn, R, "aucun")]
                t = r["prof"][(pn, R, "tous")]
                md.append(f"| {pn} | {R} | {a[0]} / {t[0]} | {a[1]} / {t[1]} | {a[2]} / {t[2]} |")
        md.append("")
        md.append(f"Joueur au maximum revenu aux biomes 1-4, marge minimale (studs) : petit œuf {r['marges']['Petit']} · "
                  f"gros œuf {r['marges']['Gros']}")
        md.append("")
    out = S.OUT
    open(os.path.join(out, "equilibrage_F.md"), "w", encoding="utf-8").write("\n".join(md) + "\n")
    image(res, os.path.join(out, "equilibrage_F.png"))
    v = VARIANTES[4]
    grille(v[0], v[1], v[2], v[3], os.path.join(out, "equilibrage_F_grille.png"))
    print("ok")
