# -*- coding: utf-8 -*-
"""
Arène — expériences du réglage v2 (2026-12-16, après la validation conditionnelle). PROVISOIRE.

Corrige les déséquilibres relevés par experiences.py (catalogue réel, v1) : Hydre 37,8 %, Astral 62,5 %, Raie 60,3 %,
élément Néant 32,5 %, et mesure la NORMALISATION DU MODE CLASSÉ (aucune statistique liée à la rareté, à la mutation,
au niveau ni à l'espèce : seul le kit famille + élément compte).

Utilisation :  python experiences_v2.py           (complet, quelques minutes)
               python experiences_v2.py rapide    (moins de duels, pour régler)
Sorties : ../resultats/v2/*.csv et ../resultats/v2/RESULTATS_V2.md (GÉNÉRÉ, ne pas éditer à la main).
Graines fixes : relancer redonne les mêmes chiffres. Ne modifie ni experiences.py ni ses résultats v1.
"""
from __future__ import annotations

import os
import statistics
import sys
import time

import combat_arene as C
import experiences as E

ICI = os.path.dirname(os.path.abspath(__file__))
SORTIE = os.path.join(ICI, "..", "resultats", "v2")
RAPIDE = len(sys.argv) > 1 and sys.argv[1] == "rapide"
E.SORTIE = SORTIE
E.RAPIDE = RAPIDE
LIGNES: list[str] = []
ALPHA_AMICAL = 0.02


def md(s=""):
    LIGNES.append(s)
    print(s, flush=True)


pct = E.pct


def fiches(familles, classe, alpha=ALPHA_AMICAL, div_vit=C.DIV_VIT_V2, div_def=C.DIV_DEF_V2):
    return [C.fiche_combat(d, E.MUTATIONS["Normal"], E.FORCE_MOY, familles, alpha, 1, "propose",
                           div_vit=div_vit, div_def=div_def, classe=classe) for d in E.DRAGONS]


def tableau(titre, taux, bas, haut):
    md(f"| {titre} | Taux de victoire | Manches | Alerte |")
    md("|---|---|---|---|")
    alertes = []
    for k, (v, n) in sorted(taux.items(), key=lambda kv: -kv[1][0]):
        al = "**HORS PLAGE**" if (v > haut or v < bas) else ""
        if al:
            alertes.append(f"{k} {pct(v)}")
        md(f"| {k} | {pct(v)} | {n} | {al} |")
    md()
    return alertes


def kits_purs(familles, ultimes, etiquette):
    E.KIT_ULT = ultimes
    fs = []
    for fn, fd in familles.items():
        for el in ultimes:
            fs.append(C.Fiche(fn + "/" + el, "X", fn, el, "Normal", C.PV_BASE * fd["pv"], C.ATQ_BASE * fd["atq"],
                              C.DEF_BASE * fd["df"], fd["vit"], 100))
    pas = 6 if RAPIDE else 2
    idx = {id(f): i for i, f in enumerate(fs)}
    sc, nb, _ = E.tournoi(fs, familles, graines=1, filtre=lambda a, b: (idx[id(a)] + idx[id(b)]) % pas == 0)
    tf = E.taux_par(lambda f: f.famille, fs, sc, nb)
    te = E.taux_par(lambda f: f.element, fs, sc, nb)
    md(f"### Kits purs {etiquette} (12 familles × 14 éléments, statistiques de base identiques, {sum(nb)//2} manches)")
    md()
    a = tableau("Famille", tf, 0.45, 0.55)
    b = tableau("Élément", te, 0.45, 0.55)
    E.ecrire_csv(f"kits_{etiquette}.csv", ["cle", "taux", "manches"], [[k, v, n] for k, (v, n) in list(tf.items()) + list(te.items())])
    return a + b


def catalogue(familles, ultimes, classe, etiquette, meme_rarete, div=(C.DIV_VIT_V2, C.DIV_DEF_V2)):
    """Catalogue réel (93 dragons). En classé, la rareté ne change plus rien : on joue TOUTES les paires.
    En amical, on garde la mesure de la v1 (duels entre dragons de même rareté) pour comparer."""
    E.KIT_ULT = ultimes
    fs = fiches(familles, classe, div_vit=div[0], div_def=div[1])
    filtre = (lambda a, b: a.rarete == b.rarete) if meme_rarete else None
    graines = 3 if (meme_rarete and not RAPIDE) else 1
    sc, nb, durees = E.tournoi(fs, familles, graines=graines, filtre=filtre)
    tf = E.taux_par(lambda f: f.famille, fs, sc, nb)
    te = E.taux_par(lambda f: f.element, fs, sc, nb)
    tr = E.taux_par(lambda f: f.rarete, fs, sc, nb)
    md(f"### Catalogue réel — {etiquette} ({sum(nb)//2} manches, durée moyenne {statistics.mean(durees):.1f} s)")
    md()
    a = tableau("Famille", tf, 0.44, 0.56)
    b = tableau("Élément", te, 0.42, 0.58)
    if not meme_rarete:
        md("| Rareté | Taux de victoire | Manches |")
        md("|---|---|---|")
        for r in E.ORDRE_RARETES:
            md(f"| {E.NOMS_RARETE[r]} | {pct(tr[r][0])} | {tr[r][1]} |")
        md()
    E.ecrire_csv(f"catalogue_{etiquette}.csv", ["groupe", "cle", "taux", "manches"],
                 [["famille", k, v, n] for k, (v, n) in tf.items()] + [["element", k, v, n] for k, (v, n) in te.items()]
                 + [["rarete", k, v, n] for k, (v, n) in tr.items()])
    return a + b, tf, te, tr, fs, sc, nb


def acces_payant(fs, sc, nb):
    """En classé normalisé, un dragon de rareté haute (souvent obtenu plus vite en payant) garde-t-il un avantage ?"""
    bas = {"Commun", "PeuCommun", "Rare"}
    haut = {"Mythique", "Divin", "Cosmique", "Celeste", "Transcendant", "Secret", "Primordial"}
    def tx(groupe):
        s = sum(x for f, x, n in zip(fs, sc, nb) if f.rarete in groupe)
        n = sum(n for f, x, n in zip(fs, sc, nb) if f.rarete in groupe)
        return s / n
    return tx(bas), tx(haut)


def competence_classe(familles, ultimes):
    """Compétence contre collection en classé : chaque dragon Commun contre chaque Primordial."""
    E.KIT_ULT = ultimes
    fs = fiches(familles, True)
    com = [f for f in fs if f.rarete == "Commun"]
    pri = [f for f in fs if f.rarete == "Primordial"]
    n = 8 if RAPIDE else 30
    lignes = []
    md("| Compétence du joueur au Commun | contre Primordial piloté à 0,5 |")
    md("|---|---|")
    for c in (0.1, 0.3, 0.5, 0.7, 0.9):
        v = E.moyenne_croisee(com, pri, familles, c, 0.5, n)
        lignes.append([c, v])
        md(f"| {c} | {pct(v)} |")
    md()
    E.ecrire_csv("competence_classe.csv", ["competence_commun", "taux_contre_primordial_0_5"], lignes)


def main():
    os.makedirs(SORTIE, exist_ok=True)
    t0 = time.time()
    md("# Arène — résultats du réglage v2 (PROVISOIRE)")
    md()
    md("Fichier GÉNÉRÉ par `simulation/experiences_v2.py` (ne pas éditer). Mode : "
       + ("RAPIDE" if RAPIDE else "complet") + ". Graines fixes. Données : DRAGON_DATABASE.json, MUTATIONS.json.")
    md()
    # 0. Rappel v1 recalculé avec la nouvelle fonction (contrôle de non-régression : mêmes chiffres que RESULTATS.md)
    C.utiliser_roue(C.ROUE)
    md("## 1. Contrôle : v1 recalculée (doit redonner les chiffres de RESULTATS.md, §E2b_v1)")
    md()
    E.KIT_ULT = C.ULTIMES_V1
    fs = fiches(C.FAMILLES_V1, False, div_vit=60.0, div_def=40.0)
    sc, nb, _ = E.tournoi(fs, C.FAMILLES_V1, graines=3 if not RAPIDE else 1, filtre=lambda a, b: a.rarete == b.rarete)
    tf = E.taux_par(lambda f: f.famille, fs, sc, nb)
    te = E.taux_par(lambda f: f.element, fs, sc, nb)
    md("v1 : " + ", ".join(f"{k} {pct(tf[k][0])}" for k in ("Hydre", "Astral", "Raie")) + f", Néant {pct(te['Neant'][0])}.")
    md()

    C.utiliser_roue(C.ROUE_V2)
    md("## 2. Réglage v2 — kits purs (équilibre intrinsèque des familles et des éléments)")
    md()
    al_k = kits_purs(C.FAMILLES_V2, C.ULTIMES_V2, "v2")
    md("Hors de 45-55 % : " + (", ".join(al_k) if al_k else "aucun."))
    md()

    md("## 3. Mode CLASSÉ normalisé (v2) — catalogue réel, toutes les paires")
    md()
    md("Statistiques = kit famille + élément seulement (R = 1, mutation, niveau et espèce ignorés).")
    md()
    al_c, tf, te, tr, fs, sc, nb = catalogue(C.FAMILLES_V2, C.ULTIMES_V2, True, "classe_v2", meme_rarete=False)
    md("Alertes (familles 44-56 %, éléments 42-58 %) : " + (", ".join(al_c) if al_c else "aucune."))
    md()
    b, h = acces_payant(fs, sc, nb)
    md(f"Dragons Commun/Peu commun/Rare : **{pct(b)}** ; dragons Mythique et au-dessus : **{pct(h)}** "
       "(écart dû uniquement à la répartition des familles et des éléments dans le catalogue).")
    md()
    competence_classe(C.FAMILLES_V2, C.ULTIMES_V2)

    md("## 4. Mode AMICAL (v2 : alpha 0,02, sans variation d'espèce) — toutes les paires")
    md()
    al_a, *_ = catalogue(C.FAMILLES_V2, C.ULTIMES_V2, False, "amical_v2_toutes", meme_rarete=False)
    md("Alertes (familles 44-56 %, éléments 42-58 %) : " + (", ".join(al_a) if al_a else "aucune."))
    md()
    md("## 5. Mode AMICAL v2 — même mesure que la v1 (duels entre dragons de MÊME rareté seulement)")
    md()
    md("Mesure pessimiste : elle fait surtout jouer des dragons rares entre eux (Astral : 6 dragons, Néant : 6) ; "
       "l'élément Néant y rencontre surtout Cosmos (Cosmique : 4 Cosmos pour 1 Néant ; Primordial : Alpha Draconis "
       "Cosmos contre Omega Draconis Néant).")
    md()
    al_m, *_ = catalogue(C.FAMILLES_V2, C.ULTIMES_V2, False, "amical_v2_meme_rarete", meme_rarete=True)
    md("Alertes (familles 44-56 %, éléments 42-58 %) : " + (", ".join(al_m) if al_m else "aucune."))
    md()
    # essai intermédiaire documenté : effet d'espèce seulement divisé par deux
    md("## 6. Essai écarté : variation d'espèce divisée par deux (/120 et /80) au lieu de supprimée")
    md()
    al_e, *_ = catalogue(C.FAMILLES_V2, C.ULTIMES_V2, False, "amical_essai_demi_espece_meme_rarete", meme_rarete=True,
                         div=(120.0, 80.0))
    md("Alertes : " + (", ".join(al_e) if al_e else "aucune."))
    md()
    md(f"_Durée de calcul : {time.time() - t0:.0f} s._")
    with open(os.path.join(SORTIE, "RESULTATS_V2.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(LIGNES) + "\n")


if __name__ == "__main__":
    main()
