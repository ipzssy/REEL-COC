"""Liste centrale des défauts (audit avant lancement).

Source : tools/audit/defauts.json. Produit AUDIT_AVANT_LANCEMENT.md à la racine du projet.
    python tools/audit/liste_defauts.py                          -> régénère le document
    python tools/audit/liste_defauts.py etat F10 PSTV "preuve"   -> change l'état (et la preuve) puis régénère
États : O ouvert, A accord du propriétaire requis, E écarté (pas un défaut), ou une suite de lettres parmi
P (programmé) S (synchronisé dans la place privée) T (testé automatiquement) V (réellement vu en jeu).
"""

import json
import pathlib
import sys

ICI = pathlib.Path(__file__).resolve().parent
RACINE = ICI.parent.parent
SOURCE = ICI / "defauts.json"
SORTIE = RACINE / "AUDIT_AVANT_LANCEMENT.md"
NOMS = {"P": "programmé", "S": "synchronisé", "T": "testé automatiquement", "V": "vu en jeu"}
GRAVITES = {
    "P0": "perte de données, faille majeure ou jeu bloqué",
    "P1": "problème important de jeu, de progression ou de performance",
    "P2": "défaut secondaire visuel, ergonomique ou fonctionnel",
    "P3": "finition, facultatif",
}


def libelle(etat: str) -> str:
    if etat == "O":
        return "OUVERT"
    if etat == "A":
        return "ACCORD REQUIS"
    if etat == "E":
        return "ÉCARTÉ (pas un défaut)"
    return " · ".join(NOMS[c] for c in "PSTV" if c in etat)


def clos(etat: str) -> bool:
    return etat == "E" or "V" in etat or etat in ("PST", "PT")


def rang(x: dict) -> tuple:
    return (x["g"], x["id"][0], int(x["id"][1:]))


def ecrire(donnees: dict) -> None:
    d = sorted(donnees["defauts"], key=rang)
    l = ["# AUDIT AVANT LANCEMENT", ""]
    l += donnees["intro"] + [""]
    l += ["## Où on en est", "", "| Gravité | Total | Réglés | Restants |", "|---|---|---|---|"]
    for g, sens in GRAVITES.items():
        du = [x for x in d if x["g"] == g]
        ok = sum(clos(x["etat"]) for x in du)
        l.append(f"| {g} ({sens}) | {len(du)} | {ok} | {len(du) - ok} |")
    l += ["", "« Réglé » = vu en jeu, ou prouvé par un test automatique quand le défaut ne se voit pas à l'écran.", ""]
    restants = [x for x in d if not clos(x["etat"])]
    graves = [x["id"] for x in restants if x["g"] in ("P0", "P1")]
    l += ["## Conditions du lancement", "", "| Condition | Remplie | Où on en est |", "|---|---|---|"]
    l.append(f"| Aucun défaut P0 ou P1 ouvert | {'NON' if graves else 'OUI'} | {', '.join(graves) or 'aucun'} |")
    l += [f"| {c} | {e} | {detail} |" for c, e, detail in donnees["conditions"]] + [""]
    l += ["## Défauts restants", ""]
    if restants:
        l += ["| Id | Gravité | Défaut | État |", "|---|---|---|---|"]
        l += [f"| {x['id']} | {x['g']} | {x['titre']} | {libelle(x['etat'])} |" for x in restants]
    else:
        l.append("Aucun.")
    for g in GRAVITES:
        l += ["", f"## Fiches {g}", ""]
        for x in d:
            if x["g"] != g:
                continue
            l += [f"### {x['id']} · {x['titre']}", ""]
            l.append(f"- **Emplacement** : {x['lieu']}")
            l.append(f"- **Reproduction** : {x['repro']}")
            l.append(f"- **Cause** : {x['cause']}")
            l.append(f"- **Correction** : {x['fix']}")
            l.append(f"- **Statut** : {libelle(x['etat'])}")
            l.append(f"- **Preuve** : {x.get('preuve') or 'à venir'}")
            l.append("")
    SORTIE.write_text("\n".join(l).rstrip() + "\n", encoding="utf-8", newline="\n")
    print(f"{SORTIE.name} : {len(d)} défauts, {len(restants)} restants")


def principal() -> None:
    donnees = json.loads(SOURCE.read_text(encoding="utf-8"))
    a = sys.argv[1:]
    if a and a[0] == "etat":
        fiche = next(x for x in donnees["defauts"] if x["id"] == a[1])
        if a[2] not in ("O", "A", "E") and not set(a[2]) <= set("PSTV"):
            raise SystemExit(f"état inconnu : {a[2]}")
        fiche["etat"] = a[2]
        if len(a) > 3:
            fiche["preuve"] = a[3]
        SOURCE.write_text(json.dumps(donnees, ensure_ascii=False, indent=1) + "\n", encoding="utf-8", newline="\n")
    ecrire(donnees)


principal()
