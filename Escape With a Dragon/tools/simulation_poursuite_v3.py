# -*- coding: utf-8 -*-
"""Simulation complète des poursuites (phase 9, lot 1). Aucune valeur du jeu n'est modifiée.

Reproduit en 2D les vraies règles relevées dans le code (2026-12-12) :
- Layout : biome de 260 studs, entrée du village à z = -200, nids à x = ±62 et z = -70/0/+70 du centre du biome ;
- EggService : gardien posé à côté du nid du milieu, côté profond ; réveil 1,4 s ; capture à 4 studs de la boîte du corps
  (longueur 28 + 1,5/biome, la face avant est à longueur/2 du centre) ; poursuite jusqu'à l'entrée du village ;
- GuardianChase : vitesse 14 + 1,6 × (biome − 1) dans son biome, sinon min(celle-ci, 0,9 × vitesse du joueur SANS œuf) ;
- Session / Economy : vitesse = 18 + 0,6 × niv. + 18 × (Index + compagnons) ; force = 5 + 2 × niv. ;
  facteur de portage = max(0,45 ; 1 − 0,035 × max(0, kg − force/2)) ; monture : bonus × 0,2 avec un œuf, plafond 60.
Les bonus V2 (explorateurs, entraînement) sont ceux PROPOSÉS dans DECISIONS.md (PROVISOIRES), testés ici.

Sortie : tableaux Markdown + carte de chaleur PNG dans REFERENCES/maquettes_phase9/v3_simulations/.
"""
import math, os, json, sys

ICI = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(ICI, "..", "REFERENCES", "maquettes_phase9", "v3_simulations")
os.makedirs(OUT, exist_ok=True)

BIOME_LEN, ENTREE = 260.0, -200.0
OEUFS = [("Petit", 2), ("Moyen", 4), ("Demi-grand", 7), ("Grand", 11), ("Gros", 16)]
NIDS = [1, 2, 3]


def centre(b):
    return ENTREE - BIOME_LEN * (b - 0.5)


def gardien(b, F=None):
    vb = (F or {}).get("vg_biome", 1.6)  # CQ gardiens V3 : +1,8 stud/s par biome à tester (PROVISOIRE)
    return 14 + vb * (b - 1), 28 + 1.5 * (b - 1)


# ---------- Profils types (hypothèses PROVISOIRES : joueurs types, pas des règles du jeu) ----------
PROFILS = ["Débutant", "Gratuit occasionnel", "Gratuit intermédiaire", "Gratuit avancé", "Occasionnel + explorateurs",
           "Occasionnel + entraînement", "Occasionnel + monture", "Avancé + tout (gratuit)"]


def construire(nom, b, F):
    """Statistiques du joueur type `nom` arrivé au biome b, avec les formules F."""
    occ = dict(vit=min(30, round(1.5 * (b - 1))), force=min(50, 3 * (b - 1)), index=0.0, comp=0.0)
    av = dict(vit=min(30, round(2.6 * b)), force=min(50, round(4.5 * b)), index=0.05 if b >= 3 else 0.0,
              comp=min(0.10, 0.03 * (b // 3)))
    deb = dict(vit=0, force=0, index=0.0, comp=0.0)
    mid = dict(vit=min(30, round(2.0 * b)), force=min(50, round(3.7 * b)), index=0.03 if b >= 3 else 0.0,
               comp=min(0.06, 0.02 * (b // 3)))
    s = {"Débutant": deb, "Gratuit occasionnel": occ, "Gratuit intermédiaire": mid, "Gratuit avancé": av}.get(nom)
    if s is None:
        s = dict(av if nom.startswith("Avancé") else occ)
    s = dict(s)
    s.setdefault("explo", 0.0)
    s.setdefault("entr", 0.0)
    s.setdefault("selle", None)
    if "explorateurs" in nom or "tout" in nom:
        # 2 explorateurs de rareté moyenne (rang 2), niveau qui suit la progression
        niv = min(F["explo_niv_max"], 2 * b)
        un = F["explo_base"] + F["explo_rar"] * 2 + F["explo_niv"] * niv
        s["explo"] = min(F["explo_plafond"], 2 * un)
    if "entraînement" in nom or "tout" in nom:
        s["entr"] = min(F["entr_plafond"], F["entr_palier"] * b)
    if "monture" in nom or "tout" in nom:
        s["selle"] = (0.20, 0.05) if b >= 2 else None  # selle courante
    return s


def vitesses(s, kg, F):
    flat = 0.6 * s["vit"] + s["entr"]
    pct = s["index"] + s["comp"]
    libre = 18 + flat + (18 + flat) * pct
    libre_avec = libre * (1 + s["explo"] * F["explo_avec_oeuf"])
    libre_sans = libre * (1 + s["explo"])
    force = (5 + 2 * s["force"]) * (1 + (s["selle"][1] if s["selle"] else 0))
    fac = max(0.45, 1 - 0.035 * max(0, kg - force * 0.5))
    if s["selle"]:
        libre_avec = max(libre_avec, min(libre_avec * (1 + s["selle"][0] * 0.2), 60))
        libre_sans = max(libre_sans, min(libre_sans * (1 + s["selle"][0]), 60))
    # Le gardien hors de son biome suit Session.freeSpeed(joueur) calculée PENDANT le portage (bonus de monture réduit).
    return libre_avec * fac, libre_avec


def poursuite(b, nid, v_porte, v_libre, dt=0.02, F=None):
    """Renvoie (échappé, écart_min_au_corps, secondes). Le joueur court vers le chemin puis vers le village."""
    vg, L = gardien(b, F)
    cz = centre(b)
    px, pz = (62 if nid % 2 == 0 else -62), cz + (nid - 2) * 70
    nx, nz = 62, cz  # nid du milieu
    gx, gz = nx, nz - (L * 0.42 / 2 + 6 + 5)
    reveil, t, ecart_min = 1.4, 0.0, 1e9
    zone = L / 2 + 4
    while t < 400:
        # joueur : reste de son côté et rejoint le bord du chemin (|x| = 30) en remontant vers le village
        cible = 30 if px > 0 else -30
        dx = cible - px
        dz = 3.0
        n = math.hypot(dx, dz)
        px += dx / n * v_porte * dt
        pz += dz / n * v_porte * dt
        if pz >= ENTREE:
            return True, ecart_min - zone, t
        if t >= reveil:
            dans = ENTREE - BIOME_LEN * b <= gz <= ENTREE - BIOME_LEN * (b - 1)
            v = vg if dans else min(vg, 0.9 * v_libre)
            ex, ez = px - gx, pz - gz
            d = math.hypot(ex, ez)
            if d > 1e-6:
                gx += ex / d * v * dt
                gz += ez / d * v * dt
        d = math.hypot(px - gx, pz - gz)
        if t >= reveil:  # EggService : ni déplacement ni capture pendant le rugissement de réveil
            ecart_min = min(ecart_min, d)
        if t >= reveil and d <= zone:
            return False, d - zone, t
        t += dt
    return False, 0, t


def evaluer(F, profils=PROFILS):
    res = {}
    for nom in profils:
        for b in range(1, 13):
            s = construire(nom, b, F)
            for o, kg in OEUFS:
                vp, vl = vitesses(s, kg * (1 + F.get("poids_biome", 0.0) * (b - 1)), F)
                fuites = [poursuite(b, n, vp, vl, F=F) for n in NIDS]
                ok = sum(1 for f in fuites if f[0])
                res[(nom, b, o)] = dict(nids=ok, vp=round(vp, 1), vl=round(vl, 1), vg=round(gardien(b, F)[0], 1),
                                        marge=round(min(f[1] for f in fuites), 1))
    return res


ACTUEL = dict(explo_base=0.0, explo_rar=0.0, explo_niv=0.0, explo_niv_max=0, explo_plafond=0.0, explo_avec_oeuf=0.5,
              entr_palier=0.0, entr_plafond=0.0)
V2 = dict(explo_base=0.01, explo_rar=0.0027, explo_niv=0.0015, explo_niv_max=20, explo_plafond=0.12,
          explo_avec_oeuf=0.5, entr_palier=0.25, entr_plafond=3.0)


def tableau(res, nom, titre):
    lignes = [f"### {titre} — {nom}", "", "| Biome | Gardien | " + " | ".join(o for o, _ in OEUFS) + " |",
              "|---|---|" + "---|" * len(OEUFS)]
    for b in range(1, 13):
        cases = []
        for o, _ in OEUFS:
            r = res[(nom, b, o)]
            sym = "✅" if r["nids"] == 3 else ("⚠️" if r["nids"] else "❌")
            cases.append(f"{sym} {r['nids']}/3 · {r['vp']}")
        lignes.append(f"| {b} | {res[(nom, b, OEUFS[0][0])]['vg']} | " + " | ".join(cases) + " |")
    return "\n".join(lignes)


def carte_chaleur(res_par_jeu, chemin):
    from PIL import Image, ImageDraw, ImageFont
    jeux = list(res_par_jeu.items())
    cw, ch, gauche, haut = 30, 22, 250, 90
    largeur = max(1180, gauche + len(jeux) * (len(OEUFS) * cw + 40) + 20)
    hauteur = haut + len(PROFILS) * (12 * ch + 50) + 30
    im = Image.new("RGB", (largeur, hauteur), (16, 19, 30))
    d = ImageDraw.Draw(im)
    try:
        f = ImageFont.truetype("segoeui.ttf", 15); fb = ImageFont.truetype("segoeuib.ttf", 20)
    except OSError:
        f = fb = ImageFont.load_default()
    d.text((20, 20), "Poursuites simulées : nids réussis sur 3 (vert 3, orange 1-2, rouge 0) · lignes = biomes 1 à 12",
           font=fb, fill=(235, 240, 255))
    d.text((20, 52), "colonnes = œufs Petit 2 kg · Moyen 4 · Demi-grand 7 · Grand 11 · Gros 16 kg", font=f,
           fill=(170, 180, 205))
    for j, (nomjeu, res) in enumerate(jeux):
        x0 = gauche + j * (len(OEUFS) * cw + 40)
        d.text((x0, haut - 22), nomjeu, font=f, fill=(120, 200, 255))
        for p, nom in enumerate(PROFILS):
            y0 = haut + p * (12 * ch + 50) + 10
            if j == 0:
                d.text((20, y0 + 5 * ch), nom, font=f, fill=(230, 230, 240))
            for b in range(1, 13):
                for k, (o, _) in enumerate(OEUFS):
                    n = res[(nom, b, o)]["nids"]
                    col = [(200, 60, 60), (230, 150, 50), (230, 150, 50), (60, 180, 100)][n]
                    d.rectangle([x0 + k * cw, y0 + (b - 1) * ch, x0 + k * cw + cw - 3, y0 + b * ch - 3], fill=col)
    im.save(chemin)


if __name__ == "__main__":
    V3 = dict(V2, poids_biome=0.08, vg_biome=1.8)  # valeurs provisoires du 2026-12-12 (+8 % / +1,8)
    jeux = {"Jeu actuel": evaluer(ACTUEL), "Propositions V2": evaluer(V2), "V2 + 8 % / +1,8": evaluer(V3)}
    if len(sys.argv) > 1:
        PROP = json.loads(sys.argv[1])
        jeux["Nouvelle proposition"] = evaluer(PROP)
    md = ["# Résultats des simulations de poursuite (générés par tools/simulation_poursuite_v3.py)", ""]
    for nomjeu, res in jeux.items():
        for nom in PROFILS:
            md.append(tableau(res, nom, nomjeu)); md.append("")
    open(os.path.join(OUT, "resultats_poursuites.md"), "w", encoding="utf-8").write("\n".join(md))
    json.dump({j: {f"{k[0]}|{k[1]}|{k[2]}": v for k, v in r.items()} for j, r in jeux.items()},
              open(os.path.join(OUT, "resultats_poursuites.json"), "w", encoding="utf-8"), ensure_ascii=False)
    carte_chaleur(jeux, os.path.join(OUT, "carte_chaleur_poursuites.png"))
    for nomjeu, res in jeux.items():
        print("==", nomjeu)
        for nom in PROFILS:
            print(f"  {nom:28s}", " ".join(
                "".join(str(res[(nom, b, o)]["nids"]) for o, _ in OEUFS) for b in range(1, 13)))
