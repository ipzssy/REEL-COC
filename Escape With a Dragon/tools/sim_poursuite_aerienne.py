# -*- coding: utf-8 -*-
"""Simulation des poursuites au sol et dans les airs (corrections du propriétaire §0.5, 2026-12-16 nuit).

Aucune valeur du jeu n'est modifiée par ce script : il compare des RÈGLES candidates pour le gardien volant avant
d'en fixer une dans `Config/Vol.luau` (PROVISOIRE). Lancer : `python tools/sim_poursuite_aerienne.py` (≈ 1 min).

Règles du jeu reprises du code (2026-12-16) :
- Layout : biomes de 260 studs, entrée du village à z = -200, nids à (n - 2) × 70 studs du centre du biome ;
- Gardien : vitesse 14 + 1,5 × (biome - 1) (profil F4), corps 28 + 1,5 × (biome - 1) studs, capture à 4 studs du
  corps, réveil 1,4 s ; hors de son biome : min(sa vitesse ; 1,2 × vitesse réelle du porteur) (règle « porte ») ;
- Porteur : vitesse 18 + 0,6 × niveau de Vitesse ; monture : bonus de selle × 0,2 avec un œuf, plafond 60 ;
  force = (5 + 2 × niveau de Force) × (1 + force de la selle) ; facteur de portage
  = min(max(0,45 ; 1 - 0,035 × max(0, kg - force / 2)) ; 1 - plancher F4 × (1 - 0,5 × niveau / 50)).
- Vol (proposé, Config/Vol.luau) : vitesse de vol = vitesse montée avec l'œuf × coefficient de vol de la selle
  × élan avec œuf × facteur de portage ^ exposant de poids, plafonnée à 80 ; décollage 0,7 s.

Hasard (tirages reproductibles, graine fixe) : détours du gardien au sol (chemin recalculé) 0 à 15 % ; obstacles
du joueur au sol 0 à 10 % ; vol en rase-mottes : obstacles 5 à 20 % ; réaction du joueur au réveil 0 à 0,6 s.
Ce n'est PAS une mesure en jeu : seules les tendances et les écarts entre règles sont à retenir.
"""
import math
import random

BIOME_LEN = 260.0
TAILLES = [("Petit", 2, 0.0, 40), ("Moyen", 4, 0.04, 30), ("DemiGrand", 7, 0.08, 17), ("Grand", 11, 0.13, 9),
           ("Gros", 16, 0.18, 4)]  # id, kg, plancher F4, fréquence %
SELLES = {  # bonus de vitesse et de force (GameConfig.Saddles) + statistiques de vol (Config/Vol.luau)
    "Cuir": dict(speed=0.15, strength=0.05, vol=1.15, elan=1.30),
    "Voltige": dict(speed=0.20, strength=0.0, vol=1.35, elan=1.40),
    "Ondine": dict(speed=0.18, strength=0.10, vol=1.25, elan=1.35),
    "Course": dict(speed=0.30, strength=0.0, vol=1.25, elan=1.40),
    "Royale": dict(speed=0.35, strength=0.15, vol=1.40, elan=1.45),
}
PROFILS = {  # joueurs types (hypothèses, pas des règles du jeu)
    "Débutant monté": dict(vit=0, force=0, selle="Cuir"),
    "Intermédiaire": dict(vit=15, force=25, selle="Course"),
    "Avancé": dict(vit=30, force=50, selle="Royale"),
}
VOL_MAX = 80.0
DECOLLAGE_JOUEUR = 0.7
ALTITUDE_VOL = 25.0  # altitude de croisière du porteur (studs au-dessus du sol)
ALTITUDE_RASE = 8.0  # rase-mottes
PORTEE_SOL = 12.0  # altitude maximale qu'un gardien au sol atteint (hauteur du corps + distance de capture)

# Règles candidates du gardien volant
REGLES = {
    # decl : déclenchement du décollage du gardien ; fair : vitesse en l'air = fair × vitesse au sol du gardien ;
    # porte : hors de son biome, en l'air, min(vitesse ; porte × vitesse de vol du porteur) ; endu : endurance (s) ;
    # coef : vitesse de vol AVEC œuf = vitesse montée avec l'œuf × coef × facteur de portage ^ expo
    "R0 aucun vol du gardien (actuel)": dict(decl="jamais", seuil=0, fair=0, porte=0, endu=None, coef=1.54, expo=1.0),
    "R1 hauteur>10 m, ×1,0, vol libre": dict(decl="hauteur", seuil=10, fair=1.0, porte=1.2, endu=None, coef=1.54,
                                           expo=1.0),
    "R2 vol>0,8 s, ×1,15, vol libre": dict(decl="duree", seuil=0.8, fair=1.15, porte=1.3, endu=None, coef=1.54,
                                         expo=1.0),
    "R3 vol>0,8 s, ×1,15, coef 1,10, poids^2": dict(decl="duree", seuil=0.8, fair=1.15, porte=1.3, endu=None,
                                                  coef=1.10, expo=2.0),
    "R4 vol>0,8 s, ×1,10, coef 1,10, poids^2": dict(decl="duree", seuil=0.8, fair=1.10, porte=1.25, endu=None,
                                                  coef=1.10, expo=2.0),
    "R5 vol>0,8 s, ×1,10, coef 1,15, poids^2": dict(decl="duree", seuil=0.8, fair=1.10, porte=1.25, endu=None,
                                                  coef=1.15, expo=2.0),
    "R6 R5 + endurance 25 s": dict(decl="duree", seuil=0.8, fair=1.10, porte=1.25, endu=25, coef=1.15, expo=2.0),
}
DECOLLAGE_GARDIEN = 1.2  # s, sur place (ailes déployées)
MONTEE_GARDIEN = 22.0  # studs/s
DT = 0.05


def facteur_portage(kg, force, plancher, niveau_force):
    base = max(0.45, 1 - 0.035 * max(0.0, kg - force * 0.5))
    return min(base, 1 - plancher * (1 - 0.5 * min(1, niveau_force / 50)))


def stats(profil, taille):
    p = PROFILS[profil]
    s = SELLES[p["selle"]]
    base = 18 + 0.6 * p["vit"]
    monte_oeuf = max(base, min(base * (1 + s["speed"] * 0.2), 60))
    force = (5 + 2 * p["force"]) * (1 + s["strength"])
    _, kg, plancher, _ = taille
    f = facteur_portage(kg, force, plancher, p["force"])
    return monte_oeuf, f, s


def course(biome, nid, profil, taille, strategie, regle, rng):
    """Une poursuite. Renvoie (évadé, durée en s)."""
    monte, f, s = stats(profil, taille)
    r = REGLES[regle]
    sol = monte * f  # vitesse de portage au sol
    air = min(VOL_MAX, monte * r["coef"] * f ** r["expo"])
    g = 14 + 1.5 * (biome - 1)
    corps = 28 + 1.5 * (biome - 1)
    distance = BIOME_LEN * (biome - 0.5) - (nid - 2) * 70  # du nid à l'entrée du village
    limite_biome = BIOME_LEN * (biome - 1)  # en deçà (côté village), le gardien est hors de son biome
    detour = 1 - rng.uniform(0.0, 0.15)
    obstacles = 1 - rng.uniform(0.0, 0.10)
    reaction = rng.uniform(0.0, 0.6)
    joueur, gardien = distance, distance + corps / 2 + 10  # positions = distance restante jusqu'au village
    alt_j, alt_g = 0.0, 0.0
    t, vole_depuis, g_etat, g_t, g_air_t = 0.0, None, "sol", 0.0, 0.0
    vole = strategie in ("air", "rase")
    cible_alt = ALTITUDE_VOL if strategie == "air" else ALTITUDE_RASE
    if strategie == "rase":
        obstacles = 1 - rng.uniform(0.05, 0.20)
    while joueur > 0:
        t += DT
        # joueur
        if t > reaction:
            if vole:
                if t - reaction < DECOLLAGE_JOUEUR:
                    v = sol * 0.5
                    alt_j = min(cible_alt, alt_j + 26 * DT)
                else:
                    v = air * (obstacles if strategie == "rase" else 1)
                    alt_j = min(cible_alt, alt_j + 18 * DT)
                    vole_depuis = vole_depuis if vole_depuis is not None else t
            else:
                v = sol * obstacles
            joueur -= v * DT
        if joueur <= 0:
            break
        # gardien (réveil)
        if t < 1.4:
            continue
        hors = gardien < limite_biome
        if g_etat == "sol":
            decolle = False
            if r["decl"] == "hauteur":
                decolle = alt_j > r["seuil"]
            elif r["decl"] == "duree":
                decolle = vole_depuis is not None and t - vole_depuis > r["seuil"]
            if decolle and (r["endu"] is None or g_air_t < r["endu"]):
                g_etat, g_t = "decollage", 0.0
            vg = g if not hors else min(g, 1.2 * sol)
            if vole and alt_j > PORTEE_SOL:
                # cible en l'air, gardien au sol : il suit sous elle sans pouvoir l'attraper
                vg = g if not hors else min(g, 1.2 * air)
            gardien -= vg * detour * DT
        elif g_etat == "decollage":
            g_t += DT
            alt_g = min(alt_j, alt_g + MONTEE_GARDIEN * DT)
            gardien -= g * 0.3 * DT
            if g_t >= DECOLLAGE_GARDIEN:
                g_etat = "air"
        else:
            g_air_t += DT
            alt_g += max(-MONTEE_GARDIEN * DT, min(MONTEE_GARDIEN * DT, alt_j - alt_g))
            ga = g * r["fair"]
            vg = ga if not hors else min(ga, r["porte"] * air)
            gardien -= vg * DT
            if r["endu"] is not None and g_air_t >= r["endu"]:
                g_etat = "epuise"  # se pose et abandonne la poursuite aérienne
        if g_etat == "epuise":
            return True, t
        # capture : au sol, le corps du gardien (≈ 8 studs de haut) + 4 studs atteint une cible jusqu'à 12 studs ;
        # en l'air, écart vertical d'au plus 8 studs
        atteint = alt_j <= PORTEE_SOL if g_etat != "air" else abs(alt_j - alt_g) <= 8
        if gardien - joueur <= corps / 2 + 4 and atteint:
            return False, t
    return True, t


def tableau(regle, strategie, n=3, graine=7):
    rng = random.Random(graine)
    res = {}
    for profil in PROFILS:
        ev, tot, durees = 0.0, 0.0, 0.0
        for biome in range(1, 13):
            for nid in (1, 2, 3):
                for taille in TAILLES:
                    poids = taille[3]
                    for _ in range(n):
                        ok, d = course(biome, nid, profil, taille, strategie, regle, rng)
                        ev += poids * (1 if ok else 0)
                        tot += poids
                        durees += poids * d
        res[profil] = (100 * ev / tot, durees / tot)
    return res


def par_taille(regle, profil, n=4, graine=11):
    rng = random.Random(graine)
    lignes = []
    for taille in TAILLES:
        row = []
        for strat in ("sol", "air", "rase"):
            ev = 0
            tot = 0
            for biome in range(1, 13):
                for nid in (1, 2, 3):
                    for _ in range(n):
                        ok, _d = course(biome, nid, profil, taille, strat, regle, rng)
                        ev += 1 if ok else 0
                        tot += 1
            row.append(100 * ev / tot)
        lignes.append((taille[0], row))
    return lignes


CHOIX = "R5 vol>0,8 s, ×1,10, coef 1,15, poids^2"


def main():
    print("# Simulation des poursuites sol / air (taux d'évasion pondéré par la fréquence des tailles d'œufs)\n")
    for regle in REGLES:
        print(f"## {regle}\n")
        print("| Profil | Sol : évasion % (durée s) | Vol haut | Rase-mottes |")
        print("|---|---|---|---|")
        tabs = {s: tableau(regle, s) for s in ("sol", "air", "rase")}
        for profil in PROFILS:
            cells = [f"{tabs[s][profil][0]:.0f} % ({tabs[s][profil][1]:.0f} s)" for s in ("sol", "air", "rase")]
            print(f"| {profil} | " + " | ".join(cells) + " |")
        print()
    if True:  # détail de la règle retenue
        for regle in (CHOIX,):
            for profil in PROFILS:
                print(f"### Détail par taille d'œuf — {regle} — {profil}\n")
                print("| Œuf | Sol | Vol haut | Rase-mottes |")
                print("|---|---|---|---|")
                for nom, row in par_taille(regle, profil):
                    print(f"| {nom} | " + " | ".join(f"{x:.0f} %" for x in row) + " |")
                print()
    # vitesses de référence (aucun hasard)
    r = REGLES[CHOIX]
    print(f"### Vitesses de référence (studs/s), règle {CHOIX}\n")
    print("| Profil | Œuf | Sol avec œuf | Vol avec œuf | Vol sans œuf (aller au nid) | Sol monté sans œuf |")
    print("|---|---|---|---|---|---|")
    for profil in PROFILS:
        p = PROFILS[profil]
        sel = SELLES[p["selle"]]
        base = 18 + 0.6 * p["vit"]
        libre = max(base, min(base * (1 + sel["speed"]), 60))
        for taille in (TAILLES[0], TAILLES[2], TAILLES[4]):
            monte, f, _s = stats(profil, taille)
            sol = monte * f
            air = min(VOL_MAX, monte * r["coef"] * f ** r["expo"])
            print(f"| {profil} | {taille[0]} | {sol:.1f} | {air:.1f} | {min(VOL_MAX, libre * sel['vol']):.1f} | "
                  f"{libre:.1f} |")
    g = [14 + 1.5 * (b - 1) for b in (1, 6, 12)]
    print(f"\nGardiens au sol (biomes 1 / 6 / 12) : {g[0]:.1f} / {g[1]:.1f} / {g[2]:.1f} ; en l'air × {r['fair']} : "
          + " / ".join(f"{x * r['fair']:.1f}" for x in g))


if __name__ == "__main__":
    main()
