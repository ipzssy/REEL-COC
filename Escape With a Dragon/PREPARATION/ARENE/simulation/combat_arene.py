# -*- coding: utf-8 -*-
"""
Arène d'Escape With a Dragon — modèle de combat PROVISOIRE (préparation de la phase 6, rien n'est intégré au jeu).

Ce module contient UNIQUEMENT la formule de combat et un duel simulé pas à pas (0,1 s). Il est la référence
dont s'inspirera la future logique pure `Shared/Logic/ArenaCombat.luau` (mêmes règles, mêmes constantes).

Données lues : DRAGON_DATABASE.json et MUTATIONS.json (racine du projet), jamais modifiées.
Aléatoire : uniquement pour SIMULER les décisions des joueurs (réflexes, esquives) ; le combat lui-même n'a
aucun coup critique ni tirage (dégâts déterministes). Chaque duel reçoit une graine fixe => résultats reproductibles.
"""
from __future__ import annotations

import json
import math
import os
import random
from dataclasses import dataclass, field

RACINE = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))

# ----------------------------------------------------------------------------------------------------------
# Constantes (toutes PROVISOIRES)
# ----------------------------------------------------------------------------------------------------------
PAS = 0.1                 # pas de simulation (s)
DUREE_MAX = 75.0          # durée maximale d'une manche (s) ; au-delà : victoire au % de PV restant
PV_BASE = 1200.0
ATQ_BASE = 60.0
DEF_BASE = 40.0
CADENCE_BASE = 1.0        # s entre deux attaques automatiques à vitesse 1
ESQUIVE_RECHARGE = 4.0    # s (divisé par la vitesse de combat)
ESQUIVE_FENETRE = 0.5     # s d'invulnérabilité
CAPACITE_RECHARGE = 7.0   # s
CAPACITE_PREPARATION = 0.6  # s de préparation visible (télégraphe) => esquivable
ULTIME_PREPARATION = 1.0
JAUGE_ULTIME = 100.0
JAUGE_COUP_DONNE = 7.0
JAUGE_CAPACITE_DONNEE = 10.0
JAUGE_COUP_RECU = 5.0
AFFINITE_FORTE = 1.15     # attaquant avantagé par la roue des éléments
AFFINITE_FAIBLE = 0.90    # attaquant désavantagé
NIVEAU_PAR_RANG = 0.001   # +0,1 % par niveau individuel (niveau 30 => +2,9 %) ; 0,4 % testé en v0 (voir E4)
MUTATION_DIVISEUR = 500.0  # mode « proposé » : P x (1 + powerBonus / 500) au lieu de P + powerBonus

# Roue des éléments : chaque élément domine le SUIVANT (1 force, 1 faiblesse, lisible pour un enfant).
ROUE = ["Eau", "Feu", "Glace", "Nature", "Terre", "Foudre", "Metal", "Cristal",
        "Poison", "Vent", "Lumiere", "Tenebres", "Cosmos", "Neant"]

# Profils de famille (archétypes de DRAGON_DATABASE.json) : multiplicateurs PV, ATQ, DEF, VIT + capacité spéciale.
# Version « v0 » = première proposition ; « v1 » = après un réglage guidé par la simulation (voir README).
FAMILLES_V0 = {
    "Draconet":   dict(pv=1.00, atq=0.95, df=1.00, vit=1.10, cap="Bond ardent",          mult=1.6, effet="jauge"),
    "Wyverne":    dict(pv=0.95, atq=1.10, df=0.90, vit=1.05, cap="Piqué foudroyant",     mult=2.2, effet=None),
    "Quadrupede": dict(pv=1.05, atq=1.00, df=1.05, vit=1.00, cap="Griffes croisées",     mult=1.9, effet=None),
    "Serpentin":  dict(pv=0.95, atq=0.95, df=0.95, vit=1.15, cap="Étreinte céleste",     mult=1.4, effet="etourdit"),
    "Amphiptere": dict(pv=0.90, atq=1.05, df=0.90, vit=1.20, cap="Tourbillon",           mult=1.5, effet="esquive"),
    "Behemoth":   dict(pv=1.25, atq=0.95, df=1.20, vit=0.80, cap="Charge cuirassée",     mult=1.6, effet="bouclier"),
    "Raie":       dict(pv=0.95, atq=1.00, df=0.95, vit=1.15, cap="Vol plané",            mult=1.4, effet="autoesquive"),
    "Hydre":      dict(pv=1.10, atq=1.05, df=1.00, vit=0.85, cap="Triple morsure",       mult=2.4, effet=None),
    "Plume":      dict(pv=0.95, atq=1.00, df=0.95, vit=1.05, cap="Plumes de renouveau",  mult=1.0, effet="soin"),
    "Cristallin": dict(pv=1.00, atq=1.00, df=1.15, vit=0.95, cap="Miroir de cristal",    mult=1.3, effet="renvoi"),
    "Spectral":   dict(pv=0.85, atq=1.10, df=0.85, vit=1.10, cap="Traversée spectrale",  mult=1.7, effet="perce"),
    "Astral":     dict(pv=0.95, atq=1.05, df=0.95, vit=1.00, cap="Pluie d'étoiles",      mult=2.0, effet=None),
}

# Ultimes par élément : multiplicateur + effet (budget comparable).
ULTIMES = {
    "Feu":      dict(nom="Brasier royal",        mult=3.0, effet="brulure"),
    "Poison":   dict(nom="Brume venimeuse",      mult=3.0, effet="brulure"),
    "Glace":    dict(nom="Hiver éternel",        mult=3.0, effet="ralentit"),
    "Foudre":   dict(nom="Orage captif",         mult=3.0, effet="etourdit"),
    "Lumiere":  dict(nom="Aube aveuglante",      mult=3.0, effet="etourdit"),
    "Nature":   dict(nom="Sève ancestrale",      mult=2.6, effet="soin"),
    "Eau":      dict(nom="Marée montante",       mult=2.6, effet="soin"),
    "Terre":    dict(nom="Rempart de roche",     mult=3.0, effet="bouclier"),
    "Cristal":  dict(nom="Prisme",               mult=3.0, effet="bouclier"),
    "Metal":    dict(nom="Armure forgée",        mult=3.0, effet="bouclier"),
    "Tenebres": dict(nom="Éclipse",              mult=3.2, effet="perce"),
    "Cosmos":   dict(nom="Supernova",            mult=3.2, effet="perce"),
    "Vent":     dict(nom="Ouragan",              mult=3.2, effet="inesquivable"),
    "Neant":    dict(nom="Gouffre du néant",     mult=3.2, effet="inesquivable"),
}


def charger_donnees():
    with open(os.path.join(RACINE, "DRAGON_DATABASE.json"), encoding="utf-8") as f:
        db = json.load(f)
    with open(os.path.join(RACINE, "MUTATIONS.json"), encoding="utf-8") as f:
        mu = json.load(f)
    rangs = {r["id"]: r["order"] for r in db["rarities"]}
    noms_rarete = {r["id"]: r["name"] for r in db["rarities"]}
    mutations = {m["id"]: m for m in mu["mutations"]}
    # force moyenne par rareté (pour la variation d'espèce de la défense)
    force_moy = {}
    for r in rangs:
        v = [d["baseStats"]["strength"] for d in db["dragons"] if d["rarity"] == r]
        force_moy[r] = sum(v) / len(v)
    return db["dragons"], rangs, noms_rarete, mutations, force_moy


# Roue active (v1 par défaut ; la v2 est activée par `utiliser_roue(ROUE_V2)` dans experiences_v2.py).
ROUE_ACTIVE = ROUE


def utiliser_roue(roue):
    global ROUE_ACTIVE
    ROUE_ACTIVE = roue


def affinite(elem_att: str, elem_def: str) -> float:
    roue = ROUE_ACTIVE
    if elem_att not in roue or elem_def not in roue:
        return 1.0
    i, j = roue.index(elem_att), roue.index(elem_def)
    if (i + 1) % len(roue) == j:
        return AFFINITE_FORTE
    if (j + 1) % len(roue) == i:
        return AFFINITE_FAIBLE
    return 1.0


@dataclass
class Fiche:
    """Statistiques de combat calculées (ce que montrerait l'écran de sélection)."""
    nom: str
    rarete: str
    famille: str
    element: str
    mutation: str
    pv: float
    atq: float
    df: float
    vit: float
    indice: float  # indice de combat affiché (lisible) — sert aussi au matchmaking


def fiche_combat(d, mutation, force_moy, familles, alpha, niveau=1, mode_mutation="propose",
                 div_vit=60.0, div_def=40.0, classe=False):
    """Formule PROVISOIRE.

    P_eff  = puissance de l'espèce (baseStats.power) modifiée par la mutation
             - « actuel »  : P + powerBonus (règle de MutationStats.power, bonus PLAT)
             - « propose » : P x (1 + powerBonus / 500)
    R      = (P_eff / 10) ^ alpha x (1 + 0,004 x (niveau - 1))      <- alpha = « harmonisation »
    PV     = 1200 x R x famille.pv
    ATQ    = 60 x R x famille.atq
    DEF    = 40 x R x famille.def x (1 + (force - force moyenne de la rareté) / 40)
    VIT    = famille.vit x (1 + (vitesse - 16,5) / 60)

    v2 : `div_vit` / `div_def` règlent l'effet de l'espèce (v1 : 60 et 40 ; v2 amical : 120 et 80).
    `classe=True` = NORMALISATION DU MODE CLASSÉ (v2) : R = 1 (ni rareté, ni mutation, ni niveau) et aucune variation
    d'espèce ; il ne reste que le kit famille + élément. Aucun achat ne peut donc changer une statistique de combat.
    """
    if classe:
        f = familles[d["archetype"]]
        indice = round(100 * (f["pv"] * f["atq"] * f["df"] * f["vit"]) ** 0.25)
        return Fiche(d["name"], d["rarity"], d["archetype"], d["element"], "Normal", PV_BASE * f["pv"],
                     ATQ_BASE * f["atq"], DEF_BASE * f["df"], f["vit"], indice)
    st = d["baseStats"]
    bonus = mutation.get("powerBonus", 0) or 0
    if mode_mutation == "actuel":
        p_eff = st["power"] + bonus
    else:
        p_eff = st["power"] * (1 + bonus / MUTATION_DIVISEUR)
    R = (p_eff / 10.0) ** alpha * (1 + NIVEAU_PAR_RANG * (niveau - 1))
    f = familles[d["archetype"]]
    var_def = 1 + (st["strength"] - force_moy[d["rarity"]]) / div_def
    var_vit = 1 + (st["speed"] - 16.5) / div_vit
    pv = PV_BASE * R * f["pv"]
    atq = ATQ_BASE * R * f["atq"]
    df = DEF_BASE * R * f["df"] * var_def
    vit = f["vit"] * var_vit
    indice = round(100 * R * (f["pv"] * f["atq"] * f["df"] * vit) ** 0.25)
    return Fiche(d["name"], d["rarity"], d["archetype"], d["element"], mutation["id"], pv, atq, df, vit, indice)


@dataclass
class Etat:
    fiche: Fiche
    famille: dict
    ultime: dict
    competence: float  # 0 = débutant, 1 = expert (simulation du joueur, pas une statistique du dragon)
    pv: float = 0.0
    t_attaque: float = 0.0
    rc_capacite: float = 3.0     # première capacité après 3 s
    rc_esquive: float = 0.0
    jauge: float = 0.0
    prep: str | None = None      # "capacite" | "ultime"
    t_prep: float = 0.0
    esquive_prevue: bool = False
    t_esquive: float = 0.0
    t_etourdi: float = 0.0
    t_ralenti: float = 0.0
    t_bouclier: float = 0.0
    val_bouclier: float = 0.0
    t_renvoi: float = 0.0
    autoesquive: bool = False
    t_autoesquive: float = 0.0
    brulure: list = field(default_factory=list)  # [dps, temps restant]
    mode_malin: bool | None = None
    attente: float = 0.0
    degats_infliges: float = 0.0
    esquives_reussies: int = 0


def _degats(att: Etat, dfn: Etat, mult: float, perce: bool = False) -> float:
    aff = affinite(att.fiche.element, dfn.fiche.element)
    df = 0.0 if perce else dfn.fiche.df
    d = att.fiche.atq * mult * aff * 100.0 / (100.0 + df)
    if dfn.t_bouclier > 0:
        d *= (1 - dfn.val_bouclier)
    return d


def _appliquer(att: Etat, dfn: Etat, dmg: float):
    dfn.pv -= dmg
    att.degats_infliges += dmg
    if dfn.t_renvoi > 0:  # Miroir de cristal : 40 % renvoyés
        att.pv -= 0.4 * dmg
        dfn.degats_infliges += 0.4 * dmg
    dfn.jauge = min(JAUGE_ULTIME, dfn.jauge + JAUGE_COUP_RECU)


def _lancer_preparation(att: Etat, dfn: Etat, kind: str, rng: random.Random):
    att.prep = kind
    att.t_prep = CAPACITE_PREPARATION if kind == "capacite" else ULTIME_PREPARATION
    # Le défenseur voit le télégraphe (cercle au sol + son) : il esquive si son esquive est prête et s'il réagit.
    chance = dfn.competence
    if kind == "ultime" and att.ultime["effet"] == "inesquivable":
        chance *= att.ultime.get("valeur", 0.5)  # zone large : plus dure à éviter (pas impossible)
    dfn.esquive_prevue = (dfn.rc_esquive <= 0 and dfn.t_etourdi <= 0 and rng.random() < chance)
    if dfn.esquive_prevue:
        dfn.rc_esquive = ESQUIVE_RECHARGE / dfn.fiche.vit


def _resoudre(att: Etat, dfn: Etat, kind: str):
    if dfn.esquive_prevue or dfn.t_esquive > 0 or dfn.autoesquive:
        if dfn.autoesquive and not dfn.esquive_prevue:
            dfn.autoesquive = False
        dfn.esquive_prevue = False
        dfn.esquives_reussies += 1
        return
    if kind == "capacite":
        f = att.famille
        e = f["effet"]
        _appliquer(att, dfn, _degats(att, dfn, f["mult"], perce=(e == "perce")))
        att.jauge = min(JAUGE_ULTIME, att.jauge + JAUGE_CAPACITE_DONNEE + (15 if e == "jauge" else 0))
        if e == "etourdit":
            dfn.t_etourdi = f.get("duree", 1.0)
        elif e == "esquive":
            att.rc_esquive = 0.0
        elif e == "bouclier":
            att.t_bouclier, att.val_bouclier = 4.0, f.get("valeur", 0.25)
        elif e == "autoesquive":
            att.autoesquive = True
            att.t_autoesquive = f.get("duree", 999.0)
        elif e == "soin":
            att.pv = min(att.fiche.pv, att.pv + f.get("valeur", 0.10) * att.fiche.pv)
        elif e == "renvoi":
            att.t_renvoi = f.get("duree", 3.0)
    else:
        u = att.ultime
        e = u["effet"]
        _appliquer(att, dfn, _degats(att, dfn, u["mult"], perce=(e == "perce")))
        if e == "brulure":
            dfn.brulure.append([u.get("valeur", 0.25) * att.fiche.atq, 4.0])  # dégâts/s x 4 s, ignore la défense
        elif e == "ralentit":
            dfn.t_ralenti = u.get("duree", 4.0)
        elif e == "etourdit":
            dfn.t_etourdi = u.get("duree", 1.5)
        elif e == "soin":
            att.pv = min(att.fiche.pv, att.pv + u.get("valeur", 0.12) * att.fiche.pv)
        elif e == "bouclier":
            att.t_bouclier, att.val_bouclier = u.get("duree", 5.0), u.get("valeur", 0.35)


def _tick(a: Etat, b: Etat, rng: random.Random):
    # minuteries
    for e in (a,):
        e.rc_capacite -= PAS
        e.rc_esquive -= PAS
        e.t_esquive -= PAS
        e.t_ralenti -= PAS
        e.t_bouclier -= PAS
        e.t_renvoi -= PAS
        e.t_autoesquive -= PAS
        if e.t_autoesquive <= 0:
            e.autoesquive = False
        for br in e.brulure:
            e.pv -= br[0] * PAS
            br[1] -= PAS
        e.brulure = [br for br in e.brulure if br[1] > 0]
    if a.t_etourdi > 0:
        a.t_etourdi -= PAS
        if a.prep:  # étourdi pendant une préparation : action annulée (capacité rechargée à moitié)
            a.prep = None
            b.esquive_prevue = False
        return
    # esquive gaspillée (joueur qui appuie au hasard)
    if a.rc_esquive <= 0 and rng.random() < (1 - a.competence) * 0.02:
        a.t_esquive = ESQUIVE_FENETRE
        a.rc_esquive = ESQUIVE_RECHARGE / a.fiche.vit
    if a.prep:
        a.t_prep -= PAS
        if a.t_prep <= 0:
            kind = a.prep
            a.prep = None
            _resoudre(a, b, kind)
        return
    # ultime
    if a.jauge >= JAUGE_ULTIME or a.rc_capacite <= 0:
        kind = "ultime" if a.jauge >= JAUGE_ULTIME else "capacite"
        if a.mode_malin is None:
            a.mode_malin = rng.random() < a.competence
            a.attente = 0.0
        a.attente += PAS
        if (not a.mode_malin) or b.rc_esquive > 0.6 or a.attente > 3.0:
            a.mode_malin = None
            if kind == "ultime":
                a.jauge = 0.0
            else:
                a.rc_capacite = CAPACITE_RECHARGE
            _lancer_preparation(a, b, kind, rng)
            return
    # attaque automatique
    a.t_attaque -= PAS
    if a.t_attaque <= 0:
        cad = CADENCE_BASE / a.fiche.vit * (1.5 if a.t_ralenti > 0 else 1.0)
        a.t_attaque += cad
        if b.t_esquive > 0:
            b.esquives_reussies += 1
        else:
            _appliquer(a, b, _degats(a, b, 1.0))
            a.jauge = min(JAUGE_ULTIME, a.jauge + JAUGE_COUP_DONNE)


def duel(f1: Fiche, f2: Fiche, familles, c1=0.5, c2=0.5, graine=0, ultimes=None):
    """Une manche. Retourne (score de f1 : 1 victoire, 0,5 nul, 0 défaite, durée en s, détails)."""
    ult = ultimes or ULTIMES
    rng = random.Random(graine)
    a = Etat(f1, familles[f1.famille], ult[f1.element], c1, pv=f1.pv)
    b = Etat(f2, familles[f2.famille], ult[f2.element], c2, pv=f2.pv)
    a.t_attaque = 0.5
    b.t_attaque = 0.5
    t = 0.0
    while t < DUREE_MAX:
        # ordre alterné à chaque pas pour ne favoriser personne
        if int(t / PAS) % 2 == 0:
            _tick(a, b, rng); _tick(b, a, rng)
        else:
            _tick(b, a, rng); _tick(a, b, rng)
        t += PAS
        if a.pv <= 0 or b.pv <= 0:
            break
    if a.pv <= 0 and b.pv <= 0:
        s = 0.5
    elif b.pv <= 0:
        s = 1.0
    elif a.pv <= 0:
        s = 0.0
    else:
        ra, rb = a.pv / f1.pv, b.pv / f2.pv
        s = 1.0 if ra > rb + 1e-9 else (0.0 if rb > ra + 1e-9 else 0.5)
    return s, t, (a, b)


# ----------------------------------------------------------------------------------------------------------
# Réglage v1 (après lecture des résultats v0 ; chaque changement est justifié dans le README, §Équilibrage)
# ----------------------------------------------------------------------------------------------------------
import copy as _copy

FAMILLES_V1 = _copy.deepcopy(FAMILLES_V0)
FAMILLES_V1["Raie"].update(mult=1.3, duree=2.5)           # l'esquive automatique durait jusqu'à la prochaine attaque
FAMILLES_V1["Plume"].update(mult=1.0, valeur=0.08)        # soin 10 % -> 8 %
FAMILLES_V1["Serpentin"].update(duree=0.7)                # étourdissement 1 s -> 0,7 s
FAMILLES_V1["Hydre"].update(vit=0.88, mult=2.3)
FAMILLES_V1["Spectral"].update(pv=0.92, df=0.92, mult=1.65)
FAMILLES_V1["Cristallin"].update(mult=1.5, duree=4.0)
FAMILLES_V1["Draconet"].update(pv=1.05, mult=2.0)
FAMILLES_V1["Quadrupede"].update(mult=2.1)
FAMILLES_V1["Astral"].update(mult=2.6, vit=1.05)
FAMILLES_V1["Amphiptere"].update(mult=1.8)

ULTIMES_V1 = _copy.deepcopy(ULTIMES)
for _e in ("Nature", "Eau"):
    ULTIMES_V1[_e].update(mult=2.8, valeur=0.06)          # soin 12 % -> 6 %
for _e in ("Foudre", "Lumiere"):
    ULTIMES_V1[_e].update(duree=0.9)                      # étourdissement 1,5 s -> 0,9 s
for _e in ("Terre", "Cristal", "Metal"):
    ULTIMES_V1[_e].update(mult=3.1, duree=5.0, valeur=0.33)
for _e in ("Vent", "Neant"):
    ULTIMES_V1[_e].update(mult=4.0)
for _e in ("Feu", "Poison"):
    ULTIMES_V1[_e].update(valeur=0.40)                    # brûlure 1,0 -> 1,6 x ATQ sur 4 s
ULTIMES_V1["Glace"].update(mult=3.5, duree=5.0)
for _e in ("Tenebres", "Cosmos"):
    ULTIMES_V1[_e].update(mult=3.3)

# Paliers de rang (points de rang = cote ; une défaite ne fait jamais redescendre sous le palier atteint). PROVISOIRE.
PALIERS = [("Bronze", 0), ("Argent", 1025), ("Or", 1075), ("Émeraude", 1125), ("Saphir", 1175),
           ("Rubis", 1225), ("Champion draconique", 1290), ("Maître primordial", 1360)]


# ----------------------------------------------------------------------------------------------------------
# Réglage v2 (2026-12-16, après la validation conditionnelle) — PROVISOIRE. Mesures : experiences_v2.py.
# ----------------------------------------------------------------------------------------------------------
# Roue v2 : UN seul déplacement (Nature passe entre Néant et Eau). Néant n'avait que 4 proies (Eau) pour 9 prédateurs
# (Cosmos) dans le catalogue ; il a maintenant 11 proies (Nature). Lecture enfant : « le Néant flétrit la Nature »,
# « la Nature boit l'Eau », « la Glace fend la Terre ».
ROUE_V2 = ["Eau", "Feu", "Glace", "Terre", "Foudre", "Metal", "Cristal", "Poison", "Vent",
           "Lumiere", "Tenebres", "Cosmos", "Neant", "Nature"]
# Variations d'espèce (vitesse, force) : SUPPRIMÉES en v2, y compris en amical. Essai intermédiaire mesuré (/120 et /80,
# effet divisé par deux) : Raie restait à 61,6 % et Néant à 39,3 % entre dragons de même rareté (RESULTATS_V2.md §5).
DIV_VIT_V2 = float("inf")
DIV_DEF_V2 = float("inf")

FAMILLES_V2 = _copy.deepcopy(FAMILLES_V1)
FAMILLES_V2["Serpentin"].update(mult=1.7)        # 44,4 % en kits purs ; 1,6 : 43,9 % entre dragons de même rareté
FAMILLES_V2["Behemoth"].update(pv=1.23)          # 56,3 % en classé ; 1,20 essayé : 43,6 % (trop)
FAMILLES_V2["Amphiptere"].update(mult=1.9)       # 45,8 % en classé
FAMILLES_V2["Plume"].update(valeur=0.09)         # 45,7 % en classé : soin 8 -> 9 %

ULTIMES_V2 = _copy.deepcopy(ULTIMES_V1)
ULTIMES_V2["Nature"].update(mult=3.2, valeur=0.07)   # 40,3 % en kits purs avec la roue v2 (3,0 : 43,8 % ; 3,1 : 44,8 %)
ULTIMES_V2["Metal"].update(mult=3.3)                 # 44,3 %
ULTIMES_V2["Tenebres"].update(mult=3.5)              # 44,9 %
ULTIMES_V2["Terre"].update(mult=2.7)                 # 56,8 % (2,9 : 55,6 % ; 2,8 : 55,9 %)
ULTIMES_V2["Cosmos"].update(mult=3.1)                # 56,8 %
ULTIMES_V2["Glace"].update(mult=3.7)                 # 46,2 % (3,6 : 44,8 %)
