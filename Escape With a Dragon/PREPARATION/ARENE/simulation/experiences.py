# -*- coding: utf-8 -*-
"""
Expériences d'équilibrage de l'arène (PROVISOIRE). Reproductible : graines fixes, aucune donnée externe hormis
DRAGON_DATABASE.json et MUTATIONS.json.

Utilisation :  python experiences.py            (tout, ~3-6 min)
               python experiences.py rapide     (moins de graines, pour vérifier que tout tourne)
Sorties : ../resultats/*.csv et ../resultats/RESULTATS.md (généré, ne pas éditer à la main).
"""
from __future__ import annotations

import csv
import itertools
import math
import os
import random
import statistics
import sys
import time

import combat_arene as C

ICI = os.path.dirname(os.path.abspath(__file__))
SORTIE = os.path.join(ICI, "..", "resultats")
RAPIDE = len(sys.argv) > 1 and sys.argv[1] == "rapide"

DRAGONS, RANGS, NOMS_RARETE, MUTATIONS, FORCE_MOY = C.charger_donnees()
ORDRE_RARETES = sorted(RANGS, key=lambda r: RANGS[r])
LIGNES_MD: list[str] = []
KIT_ULT = None  # ultimes du kit actif (None = v0)


def md(s=""):
    LIGNES_MD.append(s)
    print(s)


def ecrire_csv(nom, entetes, lignes):
    with open(os.path.join(SORTIE, nom), "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f, delimiter=";")
        w.writerow(entetes)
        w.writerows(lignes)


def pct(x):
    return f"{100 * x:.1f} %"


def fiches(alpha, familles, mutation="Normal", mode="propose", niveau=1):
    return [C.fiche_combat(d, MUTATIONS[mutation], FORCE_MOY, familles, alpha, niveau, mode) for d in DRAGONS]


def tournoi(fs, familles, competence=0.5, graines=1, filtre=None):
    """Toutes les paires (i<j), chaque paire jouée `graines` fois DANS LES DEUX SENS. Retourne scores par index."""
    score = [0.0] * len(fs)
    nb = [0] * len(fs)
    durees = []
    for i, j in itertools.combinations(range(len(fs)), 2):
        if filtre and not filtre(fs[i], fs[j]):
            continue
        for g in range(graines):
            for (x, y) in ((i, j), (j, i)):
                s, t, _ = C.duel(fs[x], fs[y], familles, competence, competence, graine=hash((x, y, g)) & 0xFFFFFFF, ultimes=KIT_ULT)
                score[x] += s; score[y] += 1 - s
                nb[x] += 1; nb[y] += 1
                durees.append(t)
    return score, nb, durees


def taux_par(cle, fs, score, nb):
    agg = {}
    for f, s, n in zip(fs, score, nb):
        k = cle(f)
        a = agg.setdefault(k, [0.0, 0])
        a[0] += s; a[1] += n
    return {k: (v[0] / v[1] if v[1] else float("nan"), v[1]) for k, v in agg.items()}


def duels_paires(f1, f2, familles, c1, c2, n):
    return sum(C.duel(f1, f2, familles, c1, c2, graine=1000 + g, ultimes=KIT_ULT)[0] for g in range(n)) / n


def representants(fs, rarete):
    return [f for f in fs if f.rarete == rarete]


def moyenne_croisee(fs_a, fs_b, familles, c1, c2, n):
    tot, k = 0.0, 0
    for a in fs_a:
        for b in fs_b:
            tot += duels_paires(a, b, familles, c1, c2, n); k += 1
    return tot / k


# ------------------------------------------------------------------------------------------------------------
def e0_biais(familles):
    md("## E0. Contrôle : biais de position (même dragon contre lui-même)")
    n = 100 if RAPIDE else 400
    fs = fiches(0.0, familles)
    res = []
    for f in fs[::10]:
        res.append(duels_paires(f, f, familles, 0.5, 0.5, n))
    m = statistics.mean(res)
    md(f"Moyenne sur {len(res)} dragons × {n} manches : **{pct(m)}** pour le premier joueur (attendu ≈ 50 %).")
    md()
    return m


def e1_alpha(familles):
    md("## E1. Harmonisation des statistiques : balayage d'alpha")
    md("`R = (P_eff/10)^alpha` : alpha = 1 → statistiques brutes proportionnelles à la puissance du catalogue ;")
    md("alpha = 0 → toutes les raretés égales. Compétence égale (0,5) pour les colonnes « tournoi ».")
    md()
    alphas = [0.0, 0.01, 0.02, 0.03, 0.05, 0.07, 0.10, 0.25, 1.0]
    n = 6 if RAPIDE else 20
    lignes = []
    md("| alpha | Commun (tournoi) | Primordial (tournoi) | Primordial contre Commun, compétence égale | Commun EXPERT (0,85) contre Primordial DÉBUTANT (0,25) | Écart PV Primordial/Commun |")
    md("|---|---|---|---|---|---|")
    choix = None
    for a in alphas:
        fs = fiches(a, familles)
        # tournoi réduit : 2 dragons par rareté (le premier et le dernier de chaque rareté) pour la vitesse
        sel = []
        for r in ORDRE_RARETES:
            rep = representants(fs, r)
            sel += [rep[0], rep[-1]] if len(rep) > 1 else rep
        sc, nb, _ = tournoi(sel, familles, graines=2 if RAPIDE else 4)
        tx = taux_par(lambda f: f.rarete, sel, sc, nb)
        com, pri = representants(fs, "Commun"), representants(fs, "Primordial")
        p_vs_c = moyenne_croisee(pri, com[:5], familles, 0.5, 0.5, n)
        c_exp = moyenne_croisee(com[:5], pri, familles, 0.85, 0.25, n)
        ecart = statistics.mean(f.pv for f in pri) / statistics.mean(f.pv for f in com)
        lignes.append([a, tx["Commun"][0], tx["Primordial"][0], p_vs_c, c_exp, ecart] +
                      [tx[r][0] for r in ORDRE_RARETES])
        md(f"| {a} | {pct(tx['Commun'][0])} | {pct(tx['Primordial'][0])} | {pct(p_vs_c)} | {pct(c_exp)} | ×{ecart:.2f} |")
        # critère de choix : la rareté compte (Primordial >= 60 % à compétence égale) sans dominer (<= 75 %),
        # et un expert avec un Commun bat un débutant avec un Primordial au moins une fois sur deux.
        if 0.60 <= p_vs_c <= 0.75 and c_exp >= 0.50:
            choix = a
    ecrire_csv("e1_alpha.csv", ["alpha", "tournoi_Commun", "tournoi_Primordial", "Primordial_vs_Commun",
                                "CommunExpert_vs_PrimordialDebutant", "ecart_PV"] + ORDRE_RARETES, lignes)
    md()
    md(f"Critère automatique (Primordial contre Commun entre 60 et 75 % à compétence égale ET Commun expert ≥ 50 % "
       f"contre Primordial débutant) → **alpha retenu = {choix}** (plus grande valeur qui satisfait le critère).")
    md()
    return choix


def e2_raretes_familles(alpha, familles, etiquette):
    md(f"## E2{etiquette}. Tournoi complet des 93 dragons (alpha = {alpha}, compétence égale, familles {etiquette})")
    fs = fiches(alpha, familles)
    sc, nb, durees = tournoi(fs, familles, graines=1)
    tx_r = taux_par(lambda f: f.rarete, fs, sc, nb)
    md(f"{sum(nb)//2} manches. Durée moyenne d'une manche : **{statistics.mean(durees):.1f} s** "
       f"(médiane {statistics.median(durees):.1f} s, max {max(durees):.1f} s).")
    md()
    md("| Rareté | Taux de victoire | Manches |")
    md("|---|---|---|")
    for r in ORDRE_RARETES:
        md(f"| {NOMS_RARETE[r]} | {pct(tx_r[r][0])} | {tx_r[r][1]} |")
    # familles : uniquement les duels entre dragons de MÊME rareté (isole l'effet de la famille)
    sc2, nb2, _ = tournoi(fs, familles, graines=3 if not RAPIDE else 1, filtre=lambda a, b: a.rarete == b.rarete)
    tx_f = taux_par(lambda f: f.famille, fs, sc2, nb2)
    tx_e = taux_par(lambda f: f.element, fs, sc2, nb2)
    md()
    md("Familles et éléments : duels entre dragons **de même rareté** seulement (l'effet de la rareté est retiré).")
    md()
    md("| Famille | Taux de victoire | Manches | Alerte |")
    md("|---|---|---|---|")
    alertes = []
    for k, (v, n) in sorted(tx_f.items(), key=lambda kv: -kv[1][0]):
        al = "**DÉSÉQUILIBRE**" if (v > 0.56 or v < 0.44) else ""
        if al:
            alertes.append(f"famille {k} {pct(v)}")
        md(f"| {k} | {pct(v)} | {n} | {al} |")
    md()
    md("| Élément | Taux de victoire | Manches | Alerte |")
    md("|---|---|---|---|")
    for k, (v, n) in sorted(tx_e.items(), key=lambda kv: -kv[1][0]):
        al = "**DÉSÉQUILIBRE**" if (v > 0.58 or v < 0.42) else ""
        if al:
            alertes.append(f"élément {k} {pct(v)}")
        md(f"| {k} | {pct(v)} | {n} | {al} |")
    md()
    ecrire_csv(f"e2{etiquette}_raretes.csv", ["rarete", "taux", "manches"], [[r, tx_r[r][0], tx_r[r][1]] for r in ORDRE_RARETES])
    ecrire_csv(f"e2{etiquette}_familles.csv", ["famille", "taux_meme_rarete", "manches"], [[k, v, n] for k, (v, n) in tx_f.items()])
    ecrire_csv(f"e2{etiquette}_elements.csv", ["element", "taux_meme_rarete", "manches"], [[k, v, n] for k, (v, n) in tx_e.items()])
    # par dragon
    ecrire_csv(f"e2{etiquette}_dragons.csv", ["dragon", "rarete", "famille", "element", "indice", "PV", "ATQ", "DEF", "VIT", "taux_tournoi"],
               [[f.nom, f.rarete, f.famille, f.element, f.indice, round(f.pv), round(f.atq, 1), round(f.df, 1), round(f.vit, 3),
                 round(s / n, 4)] for f, s, n in zip(fs, sc, nb)])
    md("Alertes : " + (", ".join(alertes) if alertes else "aucune (familles entre 44 et 56 %, éléments entre 42 et 58 %)."))
    md()
    return tx_f, alertes


def e2c_kits(familles, ultimes, etiquette):
    """Kits PURS : 12 familles x 14 éléments avec des statistiques de base identiques (R = 1, espèce neutre).
    Supprime la corrélation famille/élément/rareté du catalogue réel."""
    global KIT_ULT
    ancien = KIT_ULT
    KIT_ULT = ultimes
    md(f"## E2c{etiquette}. Kits purs (12 familles × 14 éléments, statistiques identiques) — {etiquette}")
    fs = []
    for fn, fd in familles.items():
        for el in ultimes:
            fs.append(C.Fiche(fn + "/" + el, "X", fn, el, "Normal", C.PV_BASE * fd["pv"], C.ATQ_BASE * fd["atq"],
                              C.DEF_BASE * fd["df"], fd["vit"], 100))
    pas = 6 if RAPIDE else 2
    sc, nb, _ = tournoi(fs, familles, graines=1, filtre=lambda a, b: (fs.index(a) + fs.index(b)) % pas == 0)
    tf = taux_par(lambda f: f.famille, fs, sc, nb)
    te = taux_par(lambda f: f.element, fs, sc, nb)
    md(f"{sum(nb)//2} manches (une paire sur {pas}, deux sens).")
    md()
    md("| Famille | Taux | | Élément | Taux |")
    md("|---|---|---|---|---|")
    lf = sorted(tf.items(), key=lambda kv: -kv[1][0])
    le = sorted(te.items(), key=lambda kv: -kv[1][0])
    for k in range(max(len(lf), len(le))):
        a = f"| {lf[k][0]} | {pct(lf[k][1][0])} |" if k < len(lf) else "| | |"
        b = f" | {le[k][0]} | {pct(le[k][1][0])} |" if k < len(le) else " | | |"
        md(a + b)
    hors = [k for k, (v, n) in list(tf.items()) + list(te.items()) if v > 0.56 or v < 0.44]
    md()
    md("Hors de la plage 44-56 % : " + (", ".join(hors) if hors else "aucun."))
    md()
    ecrire_csv(f"e2c{etiquette}_kits.csv", ["cle", "taux", "manches"], [[k, v, n] for k, (v, n) in list(tf.items()) + list(te.items())])
    KIT_ULT = ancien
    return hors


def e3_mutations(alpha, familles):
    md(f"## E3. Influence des mutations (alpha = {alpha})")
    md("Chaque dragon muté affronte le MÊME dragon sans mutation (compétence égale). Deux règles comparées :")
    md("« actuelle » = bonus plat de `MutationStats.power` (P + powerBonus) ; « proposée » = P × (1 + powerBonus/500).")
    md()
    n = 4 if RAPIDE else 10
    base = {m: fiches(alpha, familles, "Normal", m) for m in ("actuel", "propose")}
    lignes = []
    md("| Mutation | powerBonus | Règle actuelle : muté contre normal | Règle proposée | Commun muté contre Primordial normal (règle actuelle, alpha = 1, stats brutes) |")
    md("|---|---|---|---|---|")
    brut_prim = [C.fiche_combat(d, MUTATIONS["Normal"], FORCE_MOY, familles, 1.0) for d in DRAGONS if d["rarity"] == "Primordial"]
    for mid, m in MUTATIONS.items():
        if mid == "Normal":
            continue
        res = {}
        for mode in ("actuel", "propose"):
            fm = fiches(alpha, familles, mid, mode)
            tot = 0.0
            sel = range(0, len(DRAGONS), 3)
            for i in sel:
                tot += duels_paires(fm[i], base[mode][i], familles, 0.5, 0.5, n)
            res[mode] = tot / len(sel)
        com = [C.fiche_combat(d, m, FORCE_MOY, familles, 1.0, 1, "actuel") for d in DRAGONS if d["rarity"] == "Commun"][:5]
        brut = moyenne_croisee(com, brut_prim, familles, 0.5, 0.5, 4)
        # rareté équivalente du Commun muté en statistiques brutes
        lignes.append([mid, m["powerBonus"], res["actuel"], res["propose"], brut])
        md(f"| {m['name']} | +{m['powerBonus']} | {pct(res['actuel'])} | {pct(res['propose'])} | {pct(brut)} |")
    md()
    # puissance équivalente d'un Commun Astral (règle actuelle)
    p = 9 + MUTATIONS["Astral"]["powerBonus"]
    eq = [r for r in ORDRE_RARETES if min(d["baseStats"]["power"] for d in DRAGONS if d["rarity"] == r) <= p]
    md(f"Remarque chiffrée (données) : un Commun de puissance 9 avec Astral (+50, règle actuelle) atteint 59 de puissance, "
       f"soit le niveau d'un **{NOMS_RARETE[eq[-1]]}** ; avec la règle proposée : {9 * 1.1:.1f}.")
    md()
    ecrire_csv("e3_mutations.csv", ["mutation", "powerBonus", "regle_actuelle_vs_normal", "regle_proposee_vs_normal",
                                    "commun_mute_vs_primordial_brut"], lignes)


def e4_competence(alpha, familles):
    md(f"## E4. Compétence contre rareté (alpha = {alpha})")
    md("Taux de victoire de la ligne (dragons de la rareté indiquée, compétence indiquée) contre un adversaire Légendaire "
       "de compétence 0,5. La compétence simule : réaction aux télégraphes, esquives non gaspillées, capacités placées "
       "quand l'esquive adverse est en recharge.")
    md()
    n = 3 if RAPIDE else 8
    fs = fiches(alpha, familles)
    leg = representants(fs, "Legendaire")[:5]
    comps = [0.1, 0.3, 0.5, 0.7, 0.9]
    md("| Rareté \\ compétence | " + " | ".join(str(c) for c in comps) + " |")
    md("|---|" + "---|" * len(comps))
    lignes = []
    for r in ["Commun", "Rare", "Legendaire", "Divin", "Celeste", "Primordial"]:
        rep = representants(fs, r)[:5]
        vals = [moyenne_croisee(rep, leg, familles, c, 0.5, n) for c in comps]
        lignes.append([r] + vals)
        md(f"| {NOMS_RARETE[r]} | " + " | ".join(pct(v) for v in vals) + " |")
    md()
    ecrire_csv("e4_competence.csv", ["rarete"] + [f"competence_{c}" for c in comps], lignes)
    # niveau individuel
    md("Niveau individuel (amélioration « Niveau » déjà existante) : même dragon niveau 30 contre niveau 1, compétence égale ; "
       "puis Commun niveau 30 contre Primordial niveau 1 :")
    md()
    md("| +% par niveau | niveau 30 contre niveau 1 (même dragon) | Commun niv. 30 contre Primordial niv. 1 |")
    md("|---|---|---|")
    ancien = C.NIVEAU_PAR_RANG
    for npr in (0.004, 0.002, 0.001):
        C.NIVEAU_PAR_RANG = npr
        f30 = fiches(alpha, familles, niveau=30)
        v = statistics.mean(duels_paires(f30[i], fs[i], familles, 0.5, 0.5, n) for i in range(0, len(fs), 4))
        c30 = [f for f in f30 if f.rarete == "Commun"][:5]
        v2 = moyenne_croisee(c30, representants(fs, "Primordial"), familles, 0.5, 0.5, n)
        md(f"| {100 * npr:.1f} % (niv. 30 = +{100 * npr * 29:.1f} %) | {pct(v)} | {pct(v2)} |")
    C.NIVEAU_PAR_RANG = ancien
    md()


def e5_matchmaking(alpha, familles):
    md(f"## E5. Saison simulée : matchmaking, rangs et avantage payant (alpha = {alpha})")
    rng = random.Random(2026)
    nj = 160 if RAPIDE else 400
    fs = fiches(alpha, familles)
    par_rarete = {r: [f for f in fs if f.rarete == r] for r in ORDRE_RARETES}
    joueurs = []
    for k in range(nj):
        comp = min(0.95, max(0.05, rng.gauss(0.5, 0.18)))
        # meilleure rareté possédée : progression gratuite (Commun..Céleste), payeurs (15 %) +2 raretés
        base = min(8, max(0, int(rng.triangular(0, 9, 3))))
        payeur = rng.random() < 0.15
        rmax = min(11, base + (2 if payeur else 0))
        equipe = []
        for _ in range(3):
            r = ORDRE_RARETES[max(0, rmax - rng.choice([0, 0, 1, 2]))]
            equipe.append(rng.choice(par_rarete[r]))
        activite = rng.choice([20, 40, 60, 90, 120])  # matchs joués dans la saison
        joueurs.append(dict(id=k, comp=comp, payeur=payeur, rmax=rmax, equipe=equipe, act=activite,
                            mmr=1000.0, prA=1000.0, prB=1000.0, plancherA=0, joues=0, v=0))
    PALIERS = C.PALIERS

    def palier(pr):
        nom = PALIERS[0][0]
        for n_, seuil in PALIERS:
            if pr >= seuil:
                nom = n_
        return nom

    def seuil_de(pr):
        s = 0
        for _, seuil in PALIERS:
            if pr >= seuil:
                s = seuil
        return s

    def manche(a, b, fa, fb, g):
        return C.duel(fa, fb, familles, a["comp"], b["comp"], graine=g, ultimes=KIT_ULT)[0]

    gid = 0
    tours = max(j["act"] for j in joueurs)
    attente_moy = []
    for t in range(tours):
        actifs = [j for j in joueurs if j["joues"] < j["act"]]
        rng.shuffle(actifs)
        actifs.sort(key=lambda j: j["mmr"] + rng.gauss(0, 15))
        for x in range(0, len(actifs) - 1, 2):
            a, b = actifs[x], actifs[x + 1]
            attente_moy.append(abs(a["mmr"] - b["mmr"]))
            # meilleur des 3 manches ; chaque joueur engage ses 3 dragons dans un ordre aléatoire
            oa, ob = a["equipe"][:], b["equipe"][:]
            rng.shuffle(oa); rng.shuffle(ob)
            sa = 0.0
            for m in range(3):
                gid += 1
                sa += manche(a, b, oa[m], ob[m], gid)
                if sa >= 2 or (m + 1 - sa) >= 2:
                    break
            gagne_a = sa >= 1.5 if sa != 1.5 else rng.random() < 0.5
            ea = 1 / (1 + 10 ** ((b["mmr"] - a["mmr"]) / 400))
            for j, g, e in ((a, gagne_a, ea), (b, not gagne_a, 1 - ea)):
                d = 32 * ((1 if g else 0) - e)
                j["mmr"] += d
                # Option A : points de rang = cote, défaite déduite mais plancher au palier atteint
                j["prA"] = max(j["plancherA"], j["prA"] + d)
                j["plancherA"] = max(j["plancherA"], seuil_de(j["prA"]))
                # Option B : une défaite ne retire jamais rien
                j["prB"] += max(0.0, d)
                j["joues"] += 1
                j["v"] += 1 if g else 0

    def spearman(xs, ys):
        def rangs(v):
            o = sorted(range(len(v)), key=lambda i: v[i])
            r = [0] * len(v)
            for k, i in enumerate(o):
                r[i] = k
            return r
        rx, ry = rangs(xs), rangs(ys)
        mx, my = statistics.mean(rx), statistics.mean(ry)
        num = sum((a - mx) * (b - my) for a, b in zip(rx, ry))
        den = math.sqrt(sum((a - mx) ** 2 for a in rx) * sum((b - my) ** 2 for b in ry))
        return num / den

    comp = [j["comp"] for j in joueurs]
    puis = [statistics.mean(f.indice for f in j["equipe"]) for j in joueurs]
    act = [j["act"] for j in joueurs]
    md(f"{nj} joueurs simulés (compétence ~ N(0,5 ; 0,18), 15 % de payeurs avec +2 raretés, activité 20 à 120 matchs), "
       f"appariement par cote la plus proche, meilleur des 3 manches, Elo K = 32. Écart de cote moyen entre adversaires : "
       f"{statistics.mean(attente_moy):.0f} points.")
    md()
    md("| Corrélation de Spearman avec … | compétence | indice moyen de l'équipe | nombre de matchs joués |")
    md("|---|---|---|---|")
    for nom, cle in (("cote cachée (matchmaking)", "mmr"), ("points de rang, option A (plancher)", "prA"),
                     ("points de rang, option B (aucune perte)", "prB")):
        v = [j[cle] for j in joueurs]
        md(f"| {nom} | {spearman(v, comp):.2f} | {spearman(v, puis):.2f} | {spearman(v, act):.2f} |")
    md()
    # payeurs vs non-payeurs à compétence comparable
    def moy(l):
        return statistics.mean(l) if l else float("nan")
    pay = [j for j in joueurs if j["payeur"]]
    non = [j for j in joueurs if not j["payeur"]]
    md(f"Payeurs (+2 raretés) : cote moyenne {moy([j['mmr'] for j in pay]):.0f}, taux de victoire {pct(moy([j['v']/j['joues'] for j in pay]))} ; "
       f"non-payeurs : {moy([j['mmr'] for j in non]):.0f}, {pct(moy([j['v']/j['joues'] for j in non]))}.")
    # régression simple : effet de +1 rareté max sur la cote, à compétence fixée (moindres carrés à 2 variables)
    X1 = [j["comp"] for j in joueurs]; X2 = [j["rmax"] for j in joueurs]; Y = [j["mmr"] for j in joueurs]
    m1, m2, my = moy(X1), moy(X2), moy(Y)
    s11 = sum((a - m1) ** 2 for a in X1); s22 = sum((b - m2) ** 2 for b in X2)
    s12 = sum((a - m1) * (b - m2) for a, b in zip(X1, X2))
    s1y = sum((a - m1) * (y - my) for a, y in zip(X1, Y)); s2y = sum((b - m2) * (y - my) for b, y in zip(X2, Y))
    det = s11 * s22 - s12 ** 2
    b1 = (s1y * s22 - s2y * s12) / det
    b2 = (s2y * s11 - s1y * s12) / det
    md(f"Régression de la cote : **+{b1 * 0.1:.0f} points par +0,1 de compétence**, **{b2:+.0f} points par rareté maximale "
       f"supplémentaire** (2 raretés payées ≈ {2 * b2:+.0f} points, soit l'équivalent de {2 * b2 / (b1 * 0.1) * 0.1:.2f} de compétence).")
    md()
    md("Répartition finale des rangs :")
    md()
    md("| Rang | Option A (plancher) | Option B (aucune perte) |")
    md("|---|---|---|")
    for n_, _ in PALIERS:
        ca = sum(1 for j in joueurs if palier(j["prA"]) == n_)
        cb = sum(1 for j in joueurs if palier(j["prB"]) == n_)
        md(f"| {n_} | {pct(ca / nj)} | {pct(cb / nj)} |")
    md()
    ecrire_csv("e5_saison.csv", ["joueur", "competence", "payeur", "rarete_max", "indice_equipe", "matchs", "victoires",
                                 "cote", "points_A", "rang_A", "points_B", "rang_B"],
               [[j["id"], round(j["comp"], 3), int(j["payeur"]), ORDRE_RARETES[j["rmax"]],
                 round(statistics.mean(f.indice for f in j["equipe"])), j["joues"], j["v"], round(j["mmr"]),
                 round(j["prA"]), palier(j["prA"]), round(j["prB"]), palier(j["prB"])] for j in joueurs])


def main():
    os.makedirs(SORTIE, exist_ok=True)
    t0 = time.time()
    md("# Résultats de simulation de l'arène — PROVISOIRE")
    md()
    md("Fichier GÉNÉRÉ par `simulation/experiences.py` (ne pas éditer). Données : DRAGON_DATABASE.json (93 dragons) et "
       "MUTATIONS.json. Graines fixes : relancer le script redonne les mêmes chiffres. Mode : "
       + ("RAPIDE (moins de graines)" if RAPIDE else "complet") + ".")
    md()
    e0_biais(C.FAMILLES_V0)
    alpha = e1_alpha(C.FAMILLES_V0)
    if alpha is None:
        alpha = 0.03
        md(f"Aucun alpha ne satisfait le critère : valeur de repli {alpha}.")
    global KIT_ULT
    e2_raretes_familles(alpha, C.FAMILLES_V0, "a_v0")
    e2c_kits(C.FAMILLES_V0, C.ULTIMES, "_v0")
    e2c_kits(C.FAMILLES_V1, C.ULTIMES_V1, "_v1")
    KIT_ULT = C.ULTIMES_V1
    e2_raretes_familles(alpha, C.FAMILLES_V1, "b_v1")
    fam = C.FAMILLES_V1
    e3_mutations(alpha, fam)
    e4_competence(alpha, fam)
    e5_matchmaking(alpha, fam)
    md(f"_Durée de calcul : {time.time() - t0:.0f} s._")
    with open(os.path.join(SORTIE, "RESULTATS.md"), "w", encoding="utf-8") as f:
        f.write("\n".join(LIGNES_MD) + "\n")


if __name__ == "__main__":
    main()
