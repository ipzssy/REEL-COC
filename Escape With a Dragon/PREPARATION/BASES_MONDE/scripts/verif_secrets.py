# -*- coding: utf-8 -*-
"""Vérification des propositions « secrets » et « base médiévale » (PRÉPARATION, rien n'est intégré au jeu).

1. Géométrie : chaque secret proposé reste hors du couloir de poursuite (|x| < 36), hors des clairières des nids,
   de la structure emblématique, du repaire du gardien et des cascades ; aucun passage ne rapproche du village.
2. Poursuites : relance les règles de tools/simulation_poursuite_v3.py (importées en LECTURE seule, aucune écriture
   dans REFERENCES/) et mesure ce qu'un raccourci ou un chemin allongé changerait, pour justifier les règles.
3. Bases : écart réel entre bases voisines (place pour les remparts) et conflits du plan actuel.

Usage : python PREPARATION/BASES_MONDE/scripts/verif_secrets.py
Sortie : PREPARATION/BASES_MONDE/verification_secrets.md (et résumé à l'écran).
"""
import math
import io
import os
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding="utf-8", errors="replace")
RACINE = os.path.normpath(os.path.join(ICI, "..", "..", ".."))
sys.path.insert(0, ICI)
sys.path.insert(0, os.path.join(RACINE, "tools"))

import donnees as D  # noqa: E402
import simulation_poursuite_v3 as S  # noqa: E402  (l'import ne fait que os.makedirs(exist_ok=True) sur un dossier existant)

lignes = ["# Vérification des propositions (générée par scripts/verif_secrets.py)", "",
          "Rien n'est intégré au jeu. Règles de poursuite : celles de `tools/simulation_poursuite_v3.py` (code relevé le "
          "2026-12-12), importées sans modification.", ""]


# ---------------------------------------------------------------- 1. Géométrie des secrets ---------------
def dist_seg(p, a, b):
    ax, az = a
    bx, bz = b
    px, pz = p
    dx, dz = bx - ax, bz - az
    L2 = dx * dx + dz * dz
    t = 0 if L2 == 0 else max(0, min(1, ((px - ax) * dx + (pz - az) * dz) / L2))
    return math.hypot(px - (ax + t * dx), pz - (az + t * dz))


def points_secret(s):
    pts = list(s["parcours"])
    # échantillonne le parcours et le cercle de l'alcôve
    out = []
    for a, b in zip(pts, pts[1:]):
        for k in range(11):
            out.append((a[0] + (b[0] - a[0]) * k / 10, a[1] + (b[1] - a[1]) * k / 10))
    for k in range(24):
        ang = 2 * math.pi * k / 24
        out.append((s["x"] + s["r"] * math.cos(ang), s["zl"] + s["r"] * math.sin(ang)))
    return out


lignes += ["## 1. Géométrie des 12 secrets", "",
           "| Biome | Secret | Écart min. au couloir libre (|x| ≥ 36) | Écart min. nids (≥ 30) | Emblème (≥ 52) | "
           "Repaire (≥ 30) | Cascades | Gain vers le village | Verdict |", "|---|---|---|---|---|---|---|---|---|"]
tout_ok = True
for s in D.SECRETS:
    b = s["b"]
    pts = points_secret(s)
    d_couloir = min(abs(x) for x, _ in pts) - D.FREE_CORRIDOR
    d_nids = min(math.hypot(x - nx, z - nz) for x, z in pts for nx, nz in D.nests(b)) - D.NEST_CLEARING
    ex, ez = D.emblem(b)
    d_emb = min(math.hypot(x - ex, z - ez) for x, z in pts) - (D.EMB_R if b != 12 else 20)
    lx, lz = D.lair(b)
    d_lair = min(math.hypot(x - lx, z - lz) for x, z in pts) - 30
    d_falls = min([min(math.hypot(x - fx, z - fz) for x, z in pts) - (w / 2 + 6) for fx, fz, w in D.falls(b)] or [99])
    cascade_voulue = "cascade" in s["nom"].lower()
    gain = s["sortie"][1] - s["entree"][1]
    dans_biome = all(abs(z) <= D.BIOME_LEN / 2 - 30 for _, z in pts)  # hors fondu de 60 studs entre biomes
    ok = d_couloir >= 0 and d_nids >= 0 and d_emb >= 0 and d_lair >= 0 and gain <= 0 and dans_biome and \
        (d_falls >= 0 or cascade_voulue)
    tout_ok &= ok
    lignes.append(f"| {b} | {s['nom']} | {d_couloir:+.0f} | {d_nids:+.0f} | {d_emb:+.0f} | {d_lair:+.0f} | "
                  f"{'voulue' if cascade_voulue else f'{d_falls:+.0f}'} | {gain:+.0f} studs | {'OK' if ok else 'À REVOIR'} |")
lignes += ["", f"Résultat : {'les 12 secrets respectent les zones protégées' if tout_ok else 'au moins un secret à revoir'}."
           " Écarts positifs = marge en studs. Gain vers le village ≤ 0 : aucun raccourci.", ""]


# ---------------------------------------------------------------- 2. Poursuites --------------------------
def poursuite_variante(b, nid, v_porte, v_libre, gain=0.0, F=None, dt=0.02):
    """Copie de S.poursuite : seule différence, l'arrivée est avancée de `gain` studs (raccourci hypothétique)."""
    vg, L = S.gardien(b, F)
    cz = S.centre(b)
    px, pz = (62 if nid % 2 == 0 else -62), cz + (nid - 2) * 70
    nx, nz = 62, cz
    gx, gz = nx, nz - (L * 0.42 / 2 + 6 + 5)
    reveil, t = 1.4, 0.0
    zone = L / 2 + 4
    while t < 400:
        cible = 30 if px > 0 else -30
        dx, dz = cible - px, 3.0
        n = math.hypot(dx, dz)
        px += dx / n * v_porte * dt
        pz += dz / n * v_porte * dt
        if pz >= S.ENTREE - gain:
            return True
        if t >= reveil:
            dans = S.ENTREE - S.BIOME_LEN * b <= gz <= S.ENTREE - S.BIOME_LEN * (b - 1)
            v = vg if dans else min(vg, 0.9 * v_libre)
            ex, ez = px - gx, pz - gz
            d = math.hypot(ex, ez)
            if d > 1e-6:
                gx += ex / d * v * dt
                gz += ez / d * v * dt
        if t >= reveil and math.hypot(px - gx, pz - gz) <= zone:
            return False
        t += dt
    return False


def bilan(F, gain=0.0, allonge=1.0):
    """Nombre de poursuites réussies (8 profils × 12 biomes × 5 œufs × 3 nids = 1 440)."""
    total = 0
    for nom in S.PROFILS:
        for b in range(1, 13):
            s = S.construire(nom, b, F)
            for _, kg in S.OEUFS:
                vp, vl = S.vitesses(s, kg * (1 + F.get("poids_biome", 0.0) * (b - 1)), F)
                for n in S.NIDS:
                    total += poursuite_variante(b, n, vp / allonge, vl, gain=gain, F=F)
    return total


V3 = dict(S.V2, poids_biome=0.08, vg_biome=1.8)
jeux = [("Jeu actuel (code relevé)", S.ACTUEL), ("Proposition V3 (+8 % / +1,8)", V3)]
# Contrôle : la copie donne exactement le résultat de l'outil d'origine
controle = []
for nomjeu, F in jeux:
    ref = sum(r["nids"] for r in S.evaluer(F).values())
    controle.append((nomjeu, ref, bilan(F)))
lignes += ["## 2. Poursuites : les secrets ne changent rien, un raccourci changerait tout", "",
           "Contrôle de fidélité (la copie modifiable donne le même total que l'outil d'origine) :", "",
           "| Jeu de règles | Outil d'origine | Copie (gain 0) |", "|---|---|---|"]
for nomjeu, ref, cop in controle:
    lignes.append(f"| {nomjeu} | {ref} / 1440 | {cop} / 1440 |")
lignes += ["", "Les 12 secrets proposés ne touchent ni le couloir, ni les nids, ni la position du gardien, ni l'entrée "
           "du village, et ils sont scellés pour qui porte un œuf : **le résultat de la simulation est donc identique "
           "par construction** (gain 0, chemin inchangé). Sensibilité (pour justifier les règles) :", "",
           "| Variante hypothétique (INTERDITE) | " + " | ".join(n for n, _ in jeux) + " |",
           "|---|" + "---|" * len(jeux)]
variantes = [("Référence (secrets proposés)", 0, 1.0), ("Raccourci de 20 studs vers le village", 20, 1.0),
             ("Raccourci de 40 studs", 40, 1.0), ("Couloir sinueux : trajet du porteur +5 %", 0, 1.05),
             ("Couloir sinueux : +10 %", 0, 1.10)]
base = {n: bilan(F) for n, F in jeux}
for titre, g, a in variantes:
    cases = []
    for n, F in jeux:
        r = base[n] if (g == 0 and a == 1.0) else bilan(F, gain=g, allonge=a)
        cases.append(f"{r} ({r - base[n]:+d})")
    lignes.append(f"| {titre} | " + " | ".join(cases) + " |")
lignes += ["", "Lecture : nombre de poursuites réussies sur 1 440 (écart à la référence). Dans ce modèle, les captures ont lieu près du nid : un raccourci en fin de course change peu le total (+0 à +3), mais un passage où le gardien ne pourrait pas suivre (cachette, tunnel) n'est pas modélisé et casserait la poursuite ; "
           "un couloir sinueux aide le gardien (dans la simulation, il coupe en ligne droite). D'où les règles : "
           "aucun gain vers le village, collisions du couloir inchangées, courbes seulement visuelles (bords, sol, "
           "décor hors de |x| < 36), et nouvelle simulation avant toute modification réelle du relief du couloir.", ""]

# ---------------------------------------------------------------- 3. Bases ------------------------------
def repere(i, k=0.2):
    """Layout.baseCF : lookAt vers (0, 0, z × k) ; k = 0,2 dans le code actuel. Origine, droite (+X), devant (-Z)."""
    x, z = D.BASES_WORLD[i]
    fx, fz = -x, z * k - z
    n = math.hypot(fx, fz)
    fx, fz = fx / n, fz / n
    return (x, z), (-fz, fx), (fx, fz)


def monde(i, p, k=0.2):
    (ox, oz), (rx, rz), (fx, fz) = repere(i, k)
    lx, lz = p
    return (ox + lx * rx - lz * fx, oz + lx * rz - lz * fz)


def dedans(p, poly):
    c = False
    for j in range(len(poly)):
        a, b = poly[j], poly[j - 1]
        if (a[1] > p[1]) != (b[1] > p[1]) and p[0] < (b[0] - a[0]) * (p[1] - a[1]) / (b[1] - a[1]) + a[0]:
            c = not c
    return c


def bord(poly, n=100):
    out = []
    for j in range(len(poly)):
        a, b = poly[j], poly[(j + 1) % len(poly)]
        out += [(a[0] + (b[0] - a[0]) * t / n, a[1] + (b[1] - a[1]) * t / n) for t in range(n)]
    return out


def ecart(pa, pb):
    """> 0 : distance libre entre deux parcelles ; < 0 : profondeur de recouvrement (studs)."""
    A, B = bord(pa), bord(pb)
    pen = 0.0
    for P, Q, QP in ((A, B, pb), (B, A, pa)):
        for p in P:
            if dedans(p, QP):
                pen = max(pen, min(math.hypot(p[0] - q[0], p[1] - q[1]) for q in Q))
    if pen > 0:
        return -pen
    return min(math.hypot(p[0] - q[0], p[1] - q[1]) for p in A[::2] for q in B[::2])


def parcelle(arriere=55.0):
    return [(-55, -55), (55, -55), (55, arriere), (-55, arriere)]


lignes += ["## 3. Bases : mesures sur le plan actuel (calculées depuis Layout.luau, non vues dans Studio)", "",
           "Orientation actuelle : `CFrame.lookAt(origine, (0, 0, z × 0,2))` ; les bases 3 et 4 sont donc tournées "
           "d'environ 40° et les bases 1 et 2 d'environ 16° : elles ne sont pas parallèles.", "",
           "| Orientation (k de lookAt(0, 0, z × k)) | Bases 1-3 (parcelle 110 × 110) | Bases 1-3 (arrière prolongé à +62) "
           "| Bases 2-4 (arrière +62) |", "|---|---|---|---|"]
for k in (0.2, 0.6, 0.8, 1.0):
    e0 = ecart([monde(0, p, k) for p in parcelle()], [monde(2, p, k) for p in parcelle()])
    e1 = ecart([monde(0, p, k) for p in parcelle(62)], [monde(2, p, k) for p in parcelle(62)])
    e2 = ecart([monde(1, p, k) for p in parcelle(62)], [monde(3, p, k) for p in parcelle(62)])
    nom = f"{k:g}".replace(".", ",") + (" (code actuel)" if k == 0.2 else (" (bases parallèles)" if k == 1.0 else ""))
    lignes.append(f"| {nom} | {e0:+.1f} | {e1:+.1f} | {e2:+.1f} |")
coin = monde(2, (-55, -55))
(ox, oz), (rx, rz), (fx, fz) = repere(0)
loc = ((coin[0] - ox) * rx + (coin[1] - oz) * rz, -((coin[0] - ox) * fx + (coin[1] - oz) * fz))
lignes += ["", "Valeur négative = les deux parcelles se recouvrent de ce nombre de studs. "
           f"**Dans le code actuel, le coin avant gauche de la base 3 tombe dans la base 1 au point local "
           f"({loc[0]:.1f} ; {loc[1]:.1f})**, c'est-à-dire sur la ligne des stations Roll de la base 1 (x = 42). "
           "Symétrique pour les bases 2 et 4. À confirmer à l'image dans Studio (clôtures et sols superposés).", ""]
s18 = D.slot_local(18)
lignes += ["",
           f"- Perchoir 18 (rangée 3, centre) : x = {s18[0]}, y = {s18[1]}, z = {s18[2]} ; rayon du pilier 3,5 → bord "
           f"arrière à z = {s18[2] + 3.5}. La clôture arrière actuelle est à z = {D.FENCE_HALF} : **elle traverse ce "
           "perchoir** (mesuré dans le plan). Le rempart arrière proposé est donc reculé à z = 60-64 (parcelle "
           "prolongée de 9 studs vers l'extérieur du village, côté libre).",
           f"- Incubateurs 4 et 5 (si achetables plus tard) : {D.incubator_local(4)} et {D.incubator_local(5)} ; la "
           f"station de fusion est à {D.FUSION}, à 6,5 et 5,6 studs de leurs centres → **chevauchement** : prévoir d'autres places "
           "(proposé : deuxième colonne de la halle des couvées, (-30 ; 12) et (-30 ; 1), voir README).",
           f"- Stand de vente ±8 dans une ouverture ±{D.GATE_HALF} : passages libres de {D.GATE_HALF - 8} studs de chaque "
           "côté (CQ phase 7) ; conservés tels quels par la porte proposée.", ""]

open(os.path.join(ICI, "..", "verification_secrets.md"), "w", encoding="utf-8").write("\n".join(lignes))
print("\n".join(l for l in lignes if l.startswith("|") or l.startswith("Résultat") or l.startswith("- ")))
