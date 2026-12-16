# -*- coding: utf-8 -*-
"""Duels de RÉFÉRENCE déterministes du réglage v2 en MODE CLASSÉ NORMALISÉ (compétence 1,0 des deux côtés : aucune
décision tirée au hasard). Fichier d'or du futur test Lune `arenacombat.spec.luau` si la v2 est validée.
Roue v2, FAMILLES_V2, ULTIMES_V2, statistiques normalisées (classe=True). PROVISOIRE."""
import csv, os
import combat_arene as C

ICI = os.path.dirname(os.path.abspath(__file__))
dragons, rangs, noms, mutations, force_moy = C.charger_donnees()
C.utiliser_roue(C.ROUE_V2)
# Les ultimes « zone large » (Vent, Néant) gardent une part de hasard même à compétence 1 (esquive réussie 1 fois
# sur 2) : ces dragons sont exclus du fichier d'or (ils seront testés à part, avec une graine explicite).
ZONE = {"Vent", "Neant"}
candidats = [(i, (i * 37 + 11) % 93) for i in range(93)]
paires = [(i, j) for i, j in candidats if i != j and dragons[i]["element"] not in ZONE and dragons[j]["element"] not in ZONE][:20]
os.makedirs(os.path.join(ICI, "..", "resultats", "v2"), exist_ok=True)
with open(os.path.join(ICI, "..", "resultats", "v2", "reference_duels_deterministes_v2_classe.csv"), "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f, delimiter=";")
    w.writerow(["dragon_A", "dragon_B", "score_A", "duree_s", "pv_A", "pv_B"])
    for i, j in paires:
        a = C.fiche_combat(dragons[i], mutations["Normal"], force_moy, C.FAMILLES_V2, 0.0, classe=True)
        b = C.fiche_combat(dragons[j], mutations["Normal"], force_moy, C.FAMILLES_V2, 0.0, classe=True)
        s, t, (ea, eb) = C.duel(a, b, C.FAMILLES_V2, 1.0, 1.0, graine=0, ultimes=C.ULTIMES_V2)
        s2, t2, (ea2, eb2) = C.duel(a, b, C.FAMILLES_V2, 1.0, 1.0, graine=12345, ultimes=C.ULTIMES_V2)
        assert (s, round(t, 1), round(ea.pv, 3)) == (s2, round(t2, 1), round(ea2.pv, 3)), "non déterministe"
        w.writerow([dragons[i]["id"], dragons[j]["id"], s, round(t, 1), round(ea.pv, 1), round(eb.pv, 1)])
print("reference_duels_deterministes_v2_classe.csv écrit (20 duels, graine sans effet vérifiée)")
