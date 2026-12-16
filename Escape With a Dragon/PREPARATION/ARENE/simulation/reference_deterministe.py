# -*- coding: utf-8 -*-
"""Duels de RÉFÉRENCE entièrement déterministes (compétence 1,0 des deux côtés : aucune décision tirée au hasard).
Sert de « fichier d'or » au futur test Lune `arenacombat.spec.luau` : le portage Luau doit retrouver exactement
le vainqueur, la durée (au pas de 0,1 s près) et les PV restants (à 0,5 PV près). Réglage v1, alpha = 0,02."""
import csv, os
import combat_arene as C

ICI = os.path.dirname(os.path.abspath(__file__))
dragons, rangs, noms, mutations, force_moy = C.charger_donnees()
ALPHA = 0.02
paires = [(0, 92), (0, 1), (5, 40), (10, 60), (20, 21), (30, 85), (45, 46), (50, 70), (66, 77), (88, 91),
          (12, 34), (3, 57), (8, 80), (25, 26), (61, 62), (14, 79), (2, 44), (37, 73), (19, 90), (55, 56)]
with open(os.path.join(ICI, "..", "resultats", "reference_duels_deterministes.csv"), "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f, delimiter=";")
    w.writerow(["dragon_A", "dragon_B", "score_A", "duree_s", "pv_A", "pv_B"])
    for i, j in paires:
        a = C.fiche_combat(dragons[i], mutations["Normal"], force_moy, C.FAMILLES_V1, ALPHA)
        b = C.fiche_combat(dragons[j], mutations["Normal"], force_moy, C.FAMILLES_V1, ALPHA)
        s, t, (ea, eb) = C.duel(a, b, C.FAMILLES_V1, 1.0, 1.0, graine=0, ultimes=C.ULTIMES_V1)
        s2, t2, (ea2, eb2) = C.duel(a, b, C.FAMILLES_V1, 1.0, 1.0, graine=12345, ultimes=C.ULTIMES_V1)
        assert (s, round(t, 1), round(ea.pv, 3)) == (s2, round(t2, 1), round(ea2.pv, 3)), "non déterministe"
        w.writerow([dragons[i]["id"], dragons[j]["id"], s, round(t, 1), round(ea.pv, 1), round(eb.pv, 1)])
print("reference_duels_deterministes.csv écrit (20 duels, graine sans effet vérifiée)")
