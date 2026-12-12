"""Balayage demandé le 2026-12-12 : poids des œufs +5/8/10/12/15 % par biome x progressions de vitesse des gardiens.
Réutilise la poursuite 2D de simulation_poursuite_v3.py (vraie géométrie). Ajoute un profil « Gratuit intermédiaire ».
Critères (consigne utilisateur) :
  A. occasionnel gratuit : progresse sans payer (au moins le petit œuf réussi dans les 12 biomes) ;
  B. intermédiaire : les gros œufs (Grand 11 kg, Gros 16 kg) ne sont PAS systématiquement impossibles ;
  C. chaque amélioration est perceptible : explorateurs, entraînement, monture ajoutent des réussites à l'occasionnel ;
  D. l'avancé ressent son avantage, mais la difficulté ne disparaît pas trop tôt (gros œuf non garanti avant le biome 4).
Sorties : REFERENCES/maquettes_phase9/v3_simulations/balayage_vitesse.md + .png"""
import os, sys, json
sys.path.insert(0, os.path.dirname(__file__))
import simulation_poursuite_v3 as S
from PIL import Image, ImageDraw, ImageFont

POIDS = [0.0, 0.05, 0.08, 0.10, 0.12, 0.15]
# progressions de vitesse du gardien : (nom, fonction biome -> vitesse)
GARDIENS = [
    ("+1,6/biome (actuel)", lambda b: 14 + 1.6 * (b - 1)),
    ("+1,8/biome", lambda b: 14 + 1.8 * (b - 1)),
    ("+2,0/biome", lambda b: 14 + 2.0 * (b - 1)),
    ("+1,6 puis +2,4 dès le 7", lambda b: 14 + 1.6 * (b - 1) + 0.8 * max(0, b - 6)),
]
V2 = dict(S.V2)
INTER = "Gratuit intermédiaire"
PROFILS = ["Débutant", "Gratuit occasionnel", INTER, "Intermédiaire + explorateurs + entraînement",
           "Gratuit avancé", "Occasionnel + explorateurs", "Occasionnel + entraînement", "Occasionnel + monture",
           "Avancé + tout (gratuit)"]
_construire = S.construire


def construire(nom, b, F):
    if nom.startswith("Gratuit intermédiaire") or nom.startswith("Intermédiaire"):
        s = dict(vit=min(30, round(2.0 * b)), force=min(50, round(3.6 * b)), index=0.03 if b >= 3 else 0.0,
                 comp=min(0.06, 0.02 * (b // 3)), explo=0.0, entr=0.0, selle=None)
        if "explorateurs" in nom:
            niv = min(F["explo_niv_max"], 2 * b)
            s["explo"] = min(F["explo_plafond"], 2 * (F["explo_base"] + F["explo_rar"] * 2 + F["explo_niv"] * niv))
            s["entr"] = min(F["entr_plafond"], F["entr_palier"] * b)
        return s
    return _construire(nom, b, F)


S.construire = construire
GROS = ("Grand", "Gros")


def criteres(res):
    occ = all(res[("Gratuit occasionnel", b, "Petit")]["nids"] > 0 for b in range(1, 13))
    occ_moy = sum(res[("Gratuit occasionnel", b, "Moyen")]["nids"] > 0 for b in range(1, 13))
    inter_gros = sum(res[(INTER, b, o)]["nids"] for b in range(1, 13) for o in GROS)
    inter_gros_biomes = sum(any(res[(INTER, b, o)]["nids"] > 0 for o in GROS) for b in range(1, 13))
    base = sum(res[("Gratuit occasionnel", b, o)]["nids"] for b in range(1, 13) for o, _ in S.OEUFS)
    gains = {k: sum(res[(f"Occasionnel + {k}", b, o)]["nids"] for b in range(1, 13) for o, _ in S.OEUFS) - base
             for k in ("explorateurs", "entraînement", "monture")}
    av = sum(res[("Gratuit avancé", b, o)]["nids"] for b in range(1, 13) for o, _ in S.OEUFS)
    av_tot = 12 * 5 * 3
    av_gros_tot = [b for b in range(1, 13) if res[("Gratuit avancé", b, "Gros")]["nids"] == 3]
    marges_av = [res[("Gratuit avancé", b, "Gros")]["marge"] for b in range(7, 13)]
    return dict(occ_petit_12=occ, occ_moyen_biomes=occ_moy, inter_gros_nids=inter_gros,
                inter_gros_biomes=inter_gros_biomes, gains=gains, avance=f"{av}/{av_tot}",
                avance_gros_garanti_des=(min(av_gros_tot) if av_gros_tot else None),
                avance_marge_gros_7_12=(min(marges_av), max(marges_av)))


def run():
    lignes, toutes = [], {}
    for gn, gf in GARDIENS:
        S.gardien = (lambda f: (lambda b: (f(b), 28 + 1.5 * (b - 1))))(gf)
        for p in POIDS:
            F = dict(V2, poids_biome=p)
            res = S.evaluer(F, PROFILS)
            c = criteres(res)
            toutes[(gn, p)] = res
            ok = c["occ_petit_12"] and c["inter_gros_biomes"] >= 4 and min(c["gains"].values()) > 0 \
                and (c["avance_gros_garanti_des"] or 99) >= 3
            lignes.append((gn, p, c, ok))
    return lignes, toutes


def image(lignes, toutes, chemin):
    f = ImageFont.truetype("arial.ttf", 13); fb = ImageFont.truetype("arialbd.ttf", 15)
    prof = [INTER, "Gratuit occasionnel", "Gratuit avancé"]
    cw, ch = 9, 7
    blocW = 5 * cw + 14
    W = 260 + len(POIDS) * (len(prof) * blocW + 18)
    H = 60 + len(GARDIENS) * (12 * ch + 44)
    im = Image.new("RGB", (W, H), "white"); d = ImageDraw.Draw(im)
    d.text((10, 8), "Nids réussis sur 3 (blanc 0 · rouge 1 · orange 2 · vert 3) — colonnes : poids +x %/biome ; "
                    "par case : intermédiaire | occasionnel | avancé ; lignes = biomes 1→12, œufs 2→16 kg", fill="black", font=fb)
    col = {0: (240, 240, 240), 1: (230, 80, 70), 2: (245, 170, 60), 3: (70, 180, 90)}
    for gi, (gn, _) in enumerate(GARDIENS):
        y0 = 50 + gi * (12 * ch + 44)
        d.text((10, y0 + 30), "Gardien " + gn, fill="black", font=fb)
        for pi, p in enumerate(POIDS):
            x0 = 260 + pi * (len(prof) * blocW + 18)
            if gi == 0:
                d.text((x0, 32), f"poids +{int(p*100)} %", fill="black", font=f)
            res = toutes[(gn, p)]
            for k, nom in enumerate(prof):
                for b in range(1, 13):
                    for o, (on, _) in enumerate(S.OEUFS):
                        n = res[(nom, b, on)]["nids"]
                        xx = x0 + k * blocW + o * cw; yy = y0 + 4 + (b - 1) * ch
                        d.rectangle([xx, yy, xx + cw - 2, yy + ch - 2], fill=col[n])
    im.save(chemin)


if __name__ == "__main__":
    lignes, toutes = run()
    md = ["# Balayage poids des œufs × vitesse des gardiens (tools/balayage_vitesse.py)", "",
          "Formules des explorateurs et de l'entraînement : V2 validées en principe. Hypothèses de profils : voir le script.", "",
          "| Gardien | Poids/biome | A. Occ. petit œuf 12 biomes | Occ. moyen (biomes) | B. Intermédiaire gros œufs (biomes / nids) "
          "| C. Gains occ. explo / entr. / monture (nids) | Avancé réussi | Avancé gros garanti dès | Marge avancé gros b7-12 | Tous critères |",
          "|---|---|---|---|---|---|---|---|---|---|"]
    for gn, p, c, ok in lignes:
        g = c["gains"]
        md.append(f"| {gn} | +{int(p*100)} % | {'oui' if c['occ_petit_12'] else 'NON'} | {c['occ_moyen_biomes']}/12 | "
                  f"{c['inter_gros_biomes']}/12 · {c['inter_gros_nids']} | {g['explorateurs']} / {g['entraînement']} / {g['monture']} | "
                  f"{c['avance']} | {c['avance_gros_garanti_des'] or '—'} | {c['avance_marge_gros_7_12'][0]} à {c['avance_marge_gros_7_12'][1]} | {'✔' if ok else '—'} |")
        print(f"{gn:26s} +{int(p*100):2d}%  occ12={c['occ_petit_12']!s:5} occMoy={c['occ_moyen_biomes']:2d} interGros={c['inter_gros_biomes']:2d}/{c['inter_gros_nids']:3d} "
              f"gains={g} av={c['avance']} avGros={c['avance_gros_garanti_des']} marge={c['avance_marge_gros_7_12']} {'OK' if ok else ''}")
    out = S.OUT
    open(os.path.join(out, "balayage_vitesse.md"), "w", encoding="utf-8").write("\n".join(md) + "\n")
    image(lignes, toutes, os.path.join(out, "balayage_vitesse.png"))
