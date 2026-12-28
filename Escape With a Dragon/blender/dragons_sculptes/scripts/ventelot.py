# VENTELOT sculpté — « Cerf-volant vivant à longs rubans » (Vent, Commun, famille Raie). PROPOSITION, rien n'est installé.
# Usage : blender -b --factory-startup -P ventelot.py -- <dossier_sortie>     (brouillon : PAS=0.07 TEX=512 FBX=0)
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.dont_write_bytecode = True
from sculpteur import *

SORTIE = os.path.abspath(sys.argv[sys.argv.index("--") + 1])
PAS = float(os.environ.get("PAS", "0.045"))
NOM = "Ventelot"
L.reset()

# couleurs : bleu du vent, blanc de toile, or des baguettes (identité du catalogue, plus franche)
DOS, CORPS, CLAIR, BLANC = "2F93BD", "74D0E6", "BDF0F7", "FFFFFF"
OR, OR2, TRAIT, ROSE = "FFC83D", "E8952A", "17597F", "FF97A6"

# ---------------------------------------------------------------- squelette (directions de la famille Raie)
sq = Squelette("Raie", K={"Bassin": 0.85, "Ventre": 0.85, "Torse": 0.9, "Cou1": 0.75, "Cou2": 0.7, "Tete": 1.0, "Queue1": 0.95,
                          "Queue2": 0.9, "Queue3": 0.85, "Queue4": 0.8, "Queue5": 0.75, "AileBras": 0.95, "AileAvantBras": 0.95,
                          "Doigt": 0.95}, decalages={"Bassin": (0, -0.5, 0.1)})
H, T, M = sq.H, sq.T, sq.M
E = 1.14                                       # échelle de la tête
O = H("Tete")
f, s, u = repere(sq.D("Tete"))
tete = lambda a, b, c: O + (f * a + s * b + u * c) * E

# ---------------------------------------------------------------- corps : une goutte d'eau dodue
ch = Champ((-3.2, -5.6, 1.2), (3.2, 10.4, 5.9), PAS)
AXE = [T("Queue5"), H("Queue5"), H("Queue4"), H("Queue3"), H("Queue2"), H("Bassin"), H("Ventre"), H("Torse"), H("Cou1"), H("Cou2"), O]
ch.plus(fuseau(AXE, [0.07, 0.13, 0.21, 0.34, 0.56, (1.0, 0.88), (1.42, 1.12), (1.46, 1.16), (1.18, 1.04), (1.0, 0.96), (0.94, 0.92)], 60), 0.05)
ch.plus(ellipsoide(M("Torse", 0.3) + A(0, 0, -0.18), (1.35, 1.28, 1.02)), 0.4)
ch.plus(ellipsoide(H("Torse") + A(1.05, 0.55, -0.02), (0.75, 1.9, 0.36), (X1, A(0, 1, 0), UP)), 0.55, sym=True)      # naissance des voiles
# tête ronde, museau court
ch.plus(ellipsoide(tete(0.3, 0, 0.34), (1.12, 1.14, 1.02), (f, s, u)), 0.35)
ch.plus(ellipsoide(tete(1.02, 0, -0.1), (0.76, 0.76, 0.5), (f, s, u)), 0.42)
ch.plus(ellipsoide(tete(1.48, 0, 0.1), (0.3, 0.4, 0.25), (f, s, u)), 0.3)
ch.plus(ellipsoide(tete(0.74, 0.62, -0.15), (0.52, 0.46, 0.46), (f, s, u)), 0.3, sym=True)
ch.plus(ellipsoide(tete(1.16, 0, -0.4), (0.52, 0.56, 0.24), (f, s, u)), 0.22)                # menton : une vraie mâchoire du bas
ch.plus(fuseau([tete(0.45, 1.0, 0.58), tete(0.86, 0.84, 0.96), tete(1.14, 0.42, 1.03)], [0.05, 0.1, 0.05]), 0.34, sym=True)     # arcades
# yeux
REGARD = unit(f * 0.74 + X1 * 0.66 + u * 0.08)
VERS = unit(f * 0.83 + X1 * 0.54 + u * 0.06)
R = 0.53 * E
hit = ch.impact(tete(0.9, 0.62, 0.44) + REGARD * 3, -REGARD)
OEIL = hit - REGARD * R * 0.52
ch.marques["plein"] = ch.D.copy()               # la tête avant les orbites : profondeur pour la bouche
ch.moins(ellipsoide(OEIL, R * 1.04), 0.08, sym=True)
# narines
NEZ = ch.impact(tete(3, 0.17, 0.2), -f)
ch.moins(ellipsoide(NEZ + f * 0.01, (0.07, 0.075, 0.05), (f, s, u)), 0.03, sym=True)


def ligne(a, b):                               # sourire
    k = np.maximum((a - 1.12) / 0.55, -1.1)     # bornée : derrière le coin, la découpe reste sous le crâne
    return -0.25 + np.where(k < 0, 0.2, 0.05) * k * k + 0.08 * b * b


# crocs : au bord de la lèvre du haut, un peu vers l'avant
q = unit(f * 0.8 + X1 * 0.6)
CROC = ch.impact(tete(1.0, 0, float(ligne(np.float64(1.4), 0.4)) + 0.05) + q * 4, -q) - q * 0.05
PALAIS = palais_ferme(ch, tete, O, f, E, ligne, 0.56, 0.48, 0.2, 0.08)
gueule = fendre_gueule(ch, O, (f, s, u), E, ligne, coin=0.56, fente=0.01, levre=0.04, retrait=0.025, palais=PALAIS, orbites=(OEIL, R * 1.04))
COUPE = sous_levres(O, (f, s, u), E, ligne)
dire("champ du corps", ch.D.shape)

gauche = lambda P: np.stack([np.abs(P[:, 0]), P[:, 1], P[:, 2]], 1)
loin = lambda P, c: np.linalg.norm(gauche(P) - c, axis=1)


def classe(P):
    """1 = bouche, 2 = fond de l'orbite (jamais vus de près : moins de mailles, moins de place dans l'atlas)."""
    q = (P - O) / E
    bouche = (loin(P, OEIL) > R * 1.07) & (-ch.lire(P, "gueule") > 0.11) & (np.abs(q @ u) < 0.75) & (q @ f > 0.2)
    orbite = (loin(P, OEIL) < R * 1.05) & ((gauche(P) - OEIL) @ REGARD < -0.05 * R)
    return np.where(orbite, 2, np.where(bouche, 1, 0))


visage = lambda P: (1 + 0.75 * lisse(-P[:, 1], 2.2, 3.0) + 0.5 * lisse(-P[:, 1], 3.7, 4.3)) * np.choose(classe(P), [1.0, 0.5, 0.35])
corps = ch.mailler("Corps")
garder_morceau_principal(corps)
alleger(corps, 4600, ch, visage)
mach = gueule.mailler("Machoire")
garder_morceau_principal(mach)
alleger(mach, 640, gueule, lambda P: np.choose(classe(P), [1.0, 0.5, 1.0]))
dire("maillages :", L.tri_count(corps), L.tri_count(mach))

# ---------------------------------------------------------------- atlas : toiles, rubans, yeux
at = Atlas(768)
E0, E1, E2, E3 = H("AileBras.L"), T("AileBras.L"), T("AileAvantBras.L"), T("Doigt1.L")
XR, XB = 0.95, E3[0]
bord_av = lambda v: 1.95 * (1 - v ** 1.7) + 0.02
bord_ar = lambda v: 3.05 * (1 - v) ** 1.15 - 0.3 * np.abs(np.sin(3 * math.pi * v)) * (1 - 0.6 * v) * (v < 0.999) + 0.02


def voile_peinte(U, W):
    x = XR + (XB - XR) * U
    av, ar = bord_av(U), bord_ar(U)
    y = -av + (av + ar) * W
    # devant la baguette : bleu ; derrière : toile blanche, panneau du milieu plus clair
    c = mel(hexc(CORPS), hexc("49B2D4"), lisse(-y, 0.0, 1.9))
    c = mel(c, hexc("A9E9F4"), 0.4 * lisse(U, 0.1, 0.9))
    baie = np.clip((U * 3).astype(int), 0, 2)
    arr = np.where((baie == 1)[..., None], hexc("CFF3F9"), hexc(BLANC))
    arr = mel(arr, hexc(CLAIR), 0.55 * lisse(W, 0.6, 1.0))
    c = np.where((y > 0)[..., None], arr, c)
    vent = np.maximum(spirale(x - 2.05, y - 1.12, 0.8, 1.8, 0.14, 1, 0.6), spirale(x - 4.1, y - 0.85, 0.5, 1.6, 0.16, 1, 0.9))
    c = mel(c, hexc("55BEDB"), vent * (y > 0.12))
    d_ar, d_av = ar - y, y + av
    bout = lisse(U, 0.9, 0.97)
    c = mel(c, hexc(DOS), (1 - lisse(d_ar, 0.14, 0.17)) * (1 - bout))
    c = mel(c, hexc(DOS), (1 - lisse(d_av, 0.14, 0.17)) * (1 - bout))
    for d in (d_ar - 0.25, d_av - 0.25):       # points de couture
        c = mel(c, hexc(OR), (1 - lisse(np.abs(d), 0.02, 0.036)) * (np.mod(x * 4.2, 1) < 0.58) * (1 - bout))
    for k in (1 / 3, 2 / 3):
        c = mel(c, hexc(OR), (1 - lisse(np.abs(x - (XR + (XB - XR) * k)), 0.05, 0.075)) * (y > 0))
    c = mel(c, hexc(OR), 1 - lisse(np.abs(y), 0.07, 0.1))
    c = mel(c, hexc(OR), bout)
    ombre = 1 - 0.16 * np.exp(-((y / 0.3) ** 2)) * (1 - bout) - 0.14 * np.exp(-((U / 0.05) ** 2))
    return c * ombre[..., None], np.full(U.shape, 0.75), None


def losange_peint(U, W):
    croix = np.minimum(np.abs(U - W), np.abs(U + W - 1))
    bord = np.minimum(np.minimum(U, 1 - U), np.minimum(W, 1 - W))
    c = np.where(((U > W) == (U + W > 1))[..., None], hexc(BLANC), hexc(CORPS))
    c = mel(c, hexc(OR), 1 - lisse(croix, 0.025, 0.04))
    return mel(c, hexc(DOS), 1 - lisse(bord, 0.07, 0.09)), np.full(U.shape, 0.7), None


def fanion_peint(U, W):                        # U = 0 au bord d'attaque (baguette dorée), W = 1 à la pointe
    c = mel(mel(hexc("4DB6D6"), hexc(BLANC), lisse(W, 0.0, 0.5)), hexc(CLAIR), 0.6 * lisse(U, 0.5, 1.0))
    c = mel(c, hexc(DOS), 1 - lisse(1 - U, 0.09, 0.13))
    c = mel(c, hexc(OR), 1 - lisse(U, 0.13, 0.17))
    c = mel(c, hexc(OR2), (1 - lisse(U, 0.13, 0.17)) * (1 - lisse(W, 0.0, 0.5)) * 0.6)
    return mel(c, hexc(OR), lisse(W, 0.84, 0.9)), np.full(U.shape, 0.65), None


def oreille_peinte(U, W):
    c = mel(mel(hexc("4DB6D6"), hexc(CLAIR), lisse(W, 0.02, 0.45)), hexc(BLANC), 0.8 * lisse(W, 0.35, 0.75))
    d = np.minimum(U, 1 - U)
    c = mel(c, hexc(OR), (1 - lisse(np.abs(U - 0.5), 0.045, 0.075)) * lisse(W, 0.03, 0.1))
    c = mel(c, hexc(DOS), 1 - lisse(d, 0.08, 0.12))
    return mel(c, hexc(OR), lisse(W, 0.82, 0.87)), np.full(U.shape, 0.65), None


def ruban_peint(U, W):
    c = mel(hexc(CORPS), hexc(BLANC), lisse(W, 0.0, 0.4))
    c = mel(c, hexc(DOS), 1 - lisse(np.minimum(U, 1 - U), 0.1, 0.16))
    return mel(c, hexc(OR), lisse(W, 0.82, 0.86)), np.full(U.shape, 0.7), None


def bois_peint(U, W):
    c = degrade(W, [(0, OR2), (0.4, OR), (1, "FFE59A")])
    c = mel(c, hexc("B06B1E"), 0.55 * (1 - lisse(np.abs(np.mod(W * 8, 1) - 0.5), 0.04, 0.09)))
    return c * (0.84 + 0.16 * U)[..., None], np.full(U.shape, 0.45), None


def noeud(fonce, moyen, clair):
    def p(U, W):
        c = degrade(W, [(0, fonce), (0.4, moyen), (1, clair)])
        return mel(c, hexc(fonce), 1 - lisse(np.minimum(U, 1 - U), 0.07, 0.15)), np.full(U.shape, 0.55), None
    return p


def paupiere_peinte(U, W):                     # W = 1 au bord libre : trait de cils
    c = degrade(W, [(0, DOS), (0.55, "45ABCD"), (0.85, "6CCBE2"), (1, "6CCBE2")])
    return mel(c, hexc(TRAIT) * 0.75, lisse(W, 0.88, 0.94)), np.full(U.shape, 0.5), None


uni = lambda a, b, r: (lambda U, W: (degrade(W, [(0, a), (1, b)]), np.full(U.shape, r), None))
at.case("VOILE", 512, 256, voile_peinte)
at.case("FANION", 128, 192, fanion_peint)
at.case("OREILLE", 128, 256, oreille_peinte)
at.case("RUBAN", 64, 256, ruban_peint)
at.case("BOIS", 32, 256, bois_peint)
at.case("IRIS", 192, 192, peindre_iris("A6FFF4", "2CC0E0", "14548F", "0A152C", 0.46, 0.54))
at.case("LOSANGE", 128, 128, losange_peint)
at.case("BLANC", 64, 64, peindre_blanc("A9CBDD"))
at.case("PAUPIERE", 64, 128, paupiere_peinte)
at.case("NOEUD_OR", 64, 64, noeud(OR2, OR, "FFE49A"))
at.case("NOEUD_BLEU", 64, 64, noeud(DOS, "55BEDB", CLAIR))
at.case("OR", 32, 32, uni(OR2, OR, 0.4))
at.case("CORNE", 32, 64, lambda U, W: (mel(degrade(W, [(0, "D8A24A"), (0.5, "FBE3A8"), (1, "FFF6DC")]), hexc("C98A3A"),
                                         0.5 * (1 - lisse(np.abs(np.mod(W * 5, 1) - 0.5), 0.06, 0.16)) * (W < 0.75)), np.full(U.shape, 0.4), None))
at.case("LANGUE", 32, 32, uni("E8707C", "F58E96", 0.35))
at.case("DENT", 32, 32, uni("FFFFFF", "FFF7E6", 0.25))

# ---------------------------------------------------------------- yeux
oeil(sq, at, OEIL, REGARD, R, u, "IRIS", "BLANC", "PAUPIERE", vers=VERS, ouverture=28, iris=56, inclin=-6, bas=127, roulis=13, masse=lambda Q: -ch.lire(Q, "gueule"))

# ---------------------------------------------------------------- voiles, baguettes, rubans
OS_AILE = envergure([("AileBras.L", -9, E1[0]), ("AileAvantBras.L", E1[0], E2[0]), ("Doigt1.L", E2[0], 99)])


def longeron(x):
    pts = np.array([E0, E1, E2, E3])
    return np.array([np.interp(x, pts[:, 0], pts[:, k]) for k in (1, 2)])


NU, NV = 8, 12
G = np.zeros((NU + 1, NV + 1, 3))


def corde(i, v):                               # 3 mailles devant la baguette, 5 derrière : elle tombe sur une rangée
    av, ar = float(bord_av(np.float64(v))), float(bord_ar(np.float64(v)))
    return (-av * (1 - i / 3) if i <= 3 else ar * (i - 3) / 5), av, ar


for j in range(NV + 1):
    v = j / NV
    x = XR + (XB - XR) * v
    ys, zs = longeron(x)
    for i in range(NU + 1):
        y, av, ar = corde(i, v)
        w = (y + av) / max(av + ar, 1e-6)
        gonfle = (0.2 * math.sin(math.pi * i / 3) * av / 1.95 if i <= 3 else
                  0.36 * math.sin(math.pi * (i - 3) / 5) * ar / 3.05 * (0.65 + 0.35 * abs(math.sin(3 * math.pi * v))))
        G[i, j] = (x, ys + y, zs + gonfle + 0.22 * math.sin(math.pi * w) * (1 - v) - 0.1 * (1 - v) * max(y, 0) / 3)


def uv_voile(a, b):
    y, av, ar = corde(a * NU, b)
    return b, (y + av) / max(av + ar, 1e-6)


nappe("Voile.L", G, lambda a, b: 0.055, "VOILE", OS_AILE, at, uv_voile, sym=True)
haut_ = A(0, 0, 0.05)
tige("Longeron.L", [G[3, 0] + haut_, G[3, 4] + haut_, G[3, 8] + haut_, G[3, NV] + haut_], [0.12, 0.1, 0.085, 0.06], 6, "BOIS", OS_AILE, at, 10, sym=True)
v_ = unit(A(0, G[0, 0][1] + 0.5, H("Torse")[2]) - G[0, 0])
# le pied de la voile est déjà dans le corps : ne chercher la peau que s'il est dehors (sinon on traverse le dragon)
epaule = G[0, 0] if ch.lire(G[0, 0][None])[0] < 0 else ch.impact(G[0, 0], v_)
dire("bord d'attaque -> corps :", round(float(np.linalg.norm(epaule - G[0, 0])), 2), "rayon jusqu'à l'axe", round(float(np.linalg.norm(epaule * A(1, 0, 0))), 2))
OS_BORD = envergure([("Torse", -9, E0[0]), ("AileBras.L", E0[0], E1[0]), ("AileAvantBras.L", E1[0], E2[0]), ("Doigt1.L", E2[0], 99)])     # le bout caché reste dans l'épaule
tige("BordAvant.L", [epaule + v_ * 0.3] + [G[0, j] for j in (0, 3, 6, 9, 12)], [0.12, 0.13, 0.12, 0.1, 0.08, 0.05], 6, "BOIS", OS_BORD, at, 12, sym=True)
dire("épaule : x de l'articulation", round(float(E0[0]), 2), "x de la peau", round(float(epaule[0]), 2))
for j in (4, 8):
    tige(f"Latte{j}.L", [G[3, j] + haut_, G[5, j] + haut_ * 1.4, G[NU, j]], [0.065, 0.055, 0.04], 5, "BOIS", OS_AILE, at, 4, sym=True)
B0 = G[3, NV]
bille("Pomme.L", B0 + A(0.05, 0, 0), 0.17, (X1, A(0, 1, 0), UP), "OR", ["Doigt1.L"], at, 8, 5, sym=True)
bille("Lanterne.L", B0 + A(0.32, 0, 0), (0.26, 0.16, 0.16), (X1, A(0, 1, 0), UP), None, ["Doigt1.L"], at, 4, 2, neon=True, sym=True)
for k, (dx, lg, dz) in enumerate(((0.12, 3.4, 0.0), (-0.85, 2.5, -0.3))):
    pts = [B0 + A(dx * 0.1, 0.05, 0), B0 + A(dx * 0.3 + 0.07, 0.27 * lg, dz * 0.3 + 0.12), B0 + A(dx * 0.55 - 0.05, 0.53 * lg, dz * 0.6 - 0.03),
           B0 + A(dx * 0.8 + 0.06, 0.78 * lg, dz * 0.8 + 0.12), B0 + A(dx, lg, dz)]
    feuille(f"RubanAile{k}.L", pts, [0.1, 0.2, 0.22, 0.19, 0.03], A(0.1, 0, 1), "RUBAN", ["Doigt1.L"], at, 9, 0.03, sym=True)
# empennage : deux petites voiles à la naissance de la queue
p = M("Queue1", 0.55)
fanion("Derive.L", p + A(0.34, -0.62, 0.02), p + A(0.26, 0.78, 0.02), p + A(2.05, 1.5, 0.3), "FANION", ["Queue1"], at, 0.05, 0.1, 0.12, 0.14, sym=True)

# ---------------------------------------------------------------- queue de cerf-volant : nœuds, losange, rubans
for k, (b, q, t, case) in enumerate((("Queue2", 0.8, 1.0, "NOEUD_OR"), ("Queue3", 0.8, 0.92, "NOEUD_BLEU"), ("Queue4", 0.7, 0.84, "NOEUD_OR"),
                                     ("Queue5", 0.5, 0.74, "NOEUD_BLEU"))):
    p = M(b, q)
    fd, sd, ud = repere(-sq.D(b))
    sens = unit(sd * 0.9 + ud * 0.35)
    feuille(f"Noeud{k}.L", [p, p + sens * 0.35 * t, p + sens * 0.8 * t, p + sens * 1.08 * t], [0.06, 0.2 * t, 0.44 * t, 0.38 * t], ud, case, [b], at, 4, 0.12 * t,
            sym=True)
    bille(f"Coeur{k}", p + ud * 0.05, 0.21 * t, (ud, sd, fd), "OR" if case == "NOEUD_BLEU" else "NOEUD_BLEU", [b], at, 8, 4)
q0, qd = T("Queue5"), sq.D("Queue5")
fd, sd, ud = repere(-qd)
g = np.zeros((5, 5, 3))
for i in range(5):
    for j in range(5):
        a, b = i / 4, j / 4
        g[i, j] = q0 - qd * 0.12 + qd * (a + b) * 0.85 + X1 * (a - b) * 0.85 + ud * (0.18 * math.sin(math.pi * a) * math.sin(math.pi * b))
nappe("Losange", g, lambda a, b: 0.09, "LOSANGE", ["Queue5"], at)
bille("Fanal", q0 + qd * 0.73 + ud * 0.24, (0.12, 0.17, 0.2), (ud, X1, qd), None, ["Queue5"], at, 4, 2, neon=True)
qb = q0 + qd * 1.52
for sg in (1, -1):
    pts = [qb, qb + qd * 0.6 + X1 * sg * 0.18 + UP * 0.12, qb + qd * 1.3 + X1 * sg * 0.3 - UP * 0.1, qb + qd * 2.0 + X1 * sg * 0.5 + UP * 0.12]
    feuille(f"RubanQueue{sg}", pts, [0.08, 0.18, 0.19, 0.03], A(-0.2 * sg, 0, 1), "RUBAN", ["Queue5"], at, 7, 0.03)

# ---------------------------------------------------------------- tête : oreilles en fanions, cornes, voile du front, joyau
CRANE = tete(0.3, 0, 0.35)
sur = lambda d, e=0.0: ch.impact(CRANE, unit(d)) - unit(d) * e
b0 = sur(-f * 0.42 + X1 * 0.86 + u * 0.38, 0.08)
sq.ajouter("Oreille.L", b0, b0 + A(0.62, 0.85, 0.5), "Tete")
sq.ajouter("Oreille.R", b0 * MX, (b0 + A(0.62, 0.85, 0.5)) * MX, "Tete")
feuille("Oreille.L", [b0, b0 + A(0.46, 0.4, 0.42), b0 + A(0.98, 1.05, 0.7), b0 + A(1.36, 1.8, 0.66), b0 + A(1.58, 2.5, 0.36)],
        [0.16, 0.44, 0.56, 0.4, 0.03], [A(-0.5, -0.45, 0.75), A(-0.45, -0.4, 0.8), A(-0.35, -0.2, 0.9), A(-0.2, 0.05, 1.0), A(-0.1, 0.3, 0.95)], "OREILLE",
        ["Oreille.L"], at, 8, 0.07, creux=0.32, colonnes=4, sym=True)
d = -f * 0.18 + X1 * 0.44 + u * 0.88
p = sur(d, 0.08)
tige("Corne.L", [p, p + unit(d) * 0.32 - f * 0.06, p + unit(d) * 0.6 - f * 0.3, p + unit(d) * 0.72 - f * 0.62], [0.17, 0.14, 0.085, 0.03], 7, "CORNE", ["Tete"], at,
     5, sym=True)
fanion("VoileFront", sur(f * 0.52 + u * 0.85, 0.06), sur(-f * 0.62 + u * 0.78, 0.08), tete(-0.98, 0, 2.02), "FANION", ["Tete"], at, 0.07, 0.2, 0.1)
# voiles dorsales, de plus en plus petites vers la queue
for k, (b, q, t) in enumerate((("Cou1", 0.1, 0.8), ("Torse", 0.0, 1.0), ("Ventre", -0.1, 0.92), ("Queue1", 0.35, 0.72), ("Queue2", 0.15, 0.52))):
    c = M(b, q)
    ar = sq.D(b) if b.startswith("Queue") else -sq.D(b)
    n = unit(UP - ar * np.dot(UP, ar))
    a_, b_ = ch.impact(c - ar * 0.5 * t + n * 4, -n), ch.impact(c + ar * 0.5 * t + n * 4, -n)
    fanion(f"Dorsale{k}", a_ - n * 0.07, b_ - n * 0.07, b_ + ar * 0.24 * t + n * 0.8 * t, "FANION", [b], at, 0.06, 0.16, 0.1)
d = unit(f * 0.86 + u * 0.62)
p = ch.impact(tete(0.35, 0, 0.35), d)
bille("Joyau", p, (0.1, 0.16, 0.24), (d, X1, np.cross(d, X1)), None, ["Tete"], at, 4, 2, neon=True)
bille("Langue", tete(PALAIS[0], 0, float(ligne(np.float64(PALAIS[0]), 0.0)) - 0.03), (PALAIS[1] * 0.74 * E, 0.26, 0.075), (f, s, u), "LANGUE", ["Machoire"], at, 10, 5)
tige("Croc.L", [CROC, CROC - u * 0.08 + f * 0.01, CROC - u * 0.15], [0.052, 0.044, 0.012], 5, "DENT", ["Tete"], at, 2, sym=True)

# ---------------------------------------------------------------- peinture du corps
LONG = [T("Queue5"), H("Queue5"), H("Queue4"), H("Queue3"), H("Queue2"), H("Bassin"), H("Ventre"), H("Torse"), H("Cou1"), H("Cou2"), O, tete(1.0, 0, 0.1)]
QN = autour(O[None], LONG)[0][0]              # abscisse de la nuque


def repere_tete(P):
    q = (P - O) / E
    return q @ f, q @ s, q @ u


def ecailles(q, phi):
    """(bord, numéro, présente) : une écaille entière est là ou n'y est pas, le bord de la zone suit leurs arrondis."""
    t, i, _, sc, tc = tuiles(-q, phi * 1.35, 0.42, 0.45)
    return t, i, (np.cos(tc / 1.35) > 0.06 + 0.16 * (i - 0.5)) & (-sc < QN - 0.3 + 0.35 * (i - 0.5))


def relief(P):
    q, phi, r = autour(P, LONG)
    a, b, c = repere_tete(P)
    t, _, dos = ecailles(q, phi)
    ventre = lisse(-np.cos(phi), 0.35, 0.5) * (1 - lisse(a, -0.2, 0.2))
    pl = np.mod(q / 0.42, 1)
    return 0.035 * lisse(t, 0.0, 0.3) * dos + 0.03 * lisse(np.minimum(pl, 1 - pl), 0.0, 0.16) * ventre


def peindre(px):
    P, N = px.P, px.N
    q, phi, r = autour(P, LONG)
    a, b, c = repere_tete(P)
    bb = np.abs(b)
    est_tete = lisse(a, -0.35, 0.05)
    haut = np.cos(phi)
    # dégradé : ventre blanc, flancs cyan, dos bleu
    t = haut + 0.18 * (bruit(P, 0.9, 2, 3) - 0.5)
    col = degrade(0.5 + 0.5 * t, [(0.0, CLAIR), (0.36, CORPS), (0.6, "58BFDC"), (0.84, "3BA5CC"), (1.0, DOS)])
    # chevrons du dos, de la nuque au bout de la queue
    on = np.mod(q / 0.95 + 0.42 * np.abs(phi), 1)
    chevron = lisse(on, 0.0, 0.05) * (1 - lisse(on, 0.3, 0.36)) * lisse(haut, 0.3, 0.45) * (1 - est_tete)
    col = mel(col, hexc("1F7BA8"), 0.72 * chevron)
    # écailles douces : liseré plus sombre, cœur plus clair
    tu_, idt, dos = ecailles(q, phi)
    col = col * (1 - (0.17 * (1 - lisse(tu_, 0.0, 0.22)) - 0.07 * lisse(tu_, 0.3, 0.8)) * dos)[:, None] * (1 + 0.08 * (idt - 0.5) * dos)[:, None]
    col = mel(col, hexc(CLAIR), 0.22 * dos * (idt > 0.86) * lisse(tu_, 0.05, 0.3))
    # ventre blanc au bord festonné
    bord = -0.3 + 0.07 * np.cos(q * 2 * math.pi / 0.84)
    pl = np.mod(q / 0.42, 1)
    ventre = mel(hexc(BLANC), hexc("BFE4EE"), 1 - lisse(np.minimum(pl, 1 - pl), 0.0, 0.1))
    col = mel(col, ventre, lisse(-haut, -bord - 0.05, -bord + 0.05) * (1 - est_tete))
    # visage : calotte bleue jusqu'au bout du nez, joues et mâchoire blanches
    front = degrade(lisse(c, -0.1, 1.3), [(0, "6CCBE2"), (0.45, "46AFD1"), (1.0, DOS)])
    col = mel(col, front, est_tete)
    et = np.sqrt((bb / (0.17 + 0.1 * lisse(a, 1.4, 0.6))) ** 2 + ((a - 1.02) / 0.8) ** 2)
    col = mel(col, hexc(CLAIR), (1 - lisse(et, 0.8, 1.02)) * est_tete * (c > 0.2) * 0.9)
    lim = 0.03 + 0.05 * lisse(a, 1.3, 1.7) - 0.12 * lisse(a, 1.1, 0.5) - 0.2 * lisse(bb, 0.8, 1.05)
    col = mel(col, hexc(BLANC), lisse(lim - c, -0.03, 0.03) * est_tete)
    col = mel(col, hexc(DOS) * 0.8, 0.55 * (1 - lisse(loin(P, OEIL) / R, 1.08, 1.34)) * lisse(c, 0.2, 0.7) * est_tete)
    joue = np.sqrt(((a - 0.98) / 0.24) ** 2 + ((bb - 0.9) / 0.26) ** 2 + ((c + 0.12) / 0.16) ** 2)
    col = mel(col, hexc(ROSE), 0.8 * (1 - lisse(joue, 0.45, 1.15)) * est_tete)
    # intérieur de la gueule
    prof = -px.champ.lire(P, "gueule")
    trait, dedans = levres(a, b, c, prof, ligne, 0.56, E, couvert=(lambda k: cachee(P[k], N[k], ch, gueule, COUPE)) if px.zone == 0 else None,
                           orbite=(loin(P, OEIL) / R, dehors(P, N, OEIL)))
    col = mel(col, hexc("1F6286"), 0.85 * trait * est_tete)
    col = mel(col, chair(prof), dedans)
    # modelé : creux assombris et bleutés, bosses éclaircies
    creux = np.clip(1 - px.ao, 0, 1)
    col = col * (1 - 0.6 * creux)[:, None] + hexc("2B6E93") * (0.16 * creux)[:, None]
    col = col * (1 + np.clip(px.c2 * 0.05, -0.08, 0.06))[:, None] * (0.94 + 0.07 * N[:, 2])[:, None]
    col = mel(col, hexc("123F58"), 1 - lisse(loin(P, NEZ), 0.065, 0.095))
    rug = np.where(dedans > 0.5, 0.35, 0.62 - 0.1 * dos - 0.12 * est_tete + 0.1 * creux)
    return col, rug, (relief if px.zone == 0 else None)


TRONC = ["Bassin", "Ventre", "Torse", "Cou1", "Cou2", "Tete"] + [f"Queue{i}" for i in range(1, 6)]
arm, mail, lum = assembler(NOM, sq, [(corps, ch, TRONC, 6), (mach, gueule, ["Machoire"], 0)], at, peindre, "9BF3FF", SORTIE,
                           finesse_uv=lambda P: (1 + 0.45 * lisse(-P[:, 1], 2.0, 2.9)) * np.choose(classe(P), [1.0, 0.42, 0.3]), classe_uv=classe)
enregistrer(NOM, sq, arm, mail, lum, at, SORTIE, {"proposition": True})
dire("fini")
