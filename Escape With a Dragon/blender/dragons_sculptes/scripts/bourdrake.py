# BOURDRAKE sculpté — « Bourdon-dragon rayé, ailes d'insecte » (Nature, Commun, famille Amphiptere).
# PROPOSITION, rien n'est installé. Usage : blender -b --factory-startup -P bourdrake.py -- <dossier_sortie>
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.dont_write_bytecode = True
from sculpteur import *

SORTIE = os.path.abspath(sys.argv[sys.argv.index("--") + 1])
PAS = float(os.environ.get("PAS", "0.045"))
NOM = "Bourdrake"
L.reset()

# couleurs du catalogue, plus franches : jaune pollen, miel, crème du duvet, brun chocolat, ailes bleu glacé
JAUNE, MIEL, CREME, BRUN, NOIR = "FFC62E", "F29A1F", "FFF3CF", "5E3B20", "2E1A10"
AILE, NERV, ROSE = "D6EEFF", "6FA9D8", "FF8F73"

# ---------------------------------------------------------------- squelette (directions de la famille Amphiptère)
sq = Squelette("Amphiptere", K={"Bassin": 0.82, "Ventre": 0.8, "Torse": 0.8, "Cou1": 0.6, "Cou2": 0.5, "Tete": 1.0, "Queue1": 0.78, "Queue2": 0.72,
                                "Queue3": 0.62, "Queue4": 0.52, "Queue5": 0.42, "AileBras": 0.8, "AileAvantBras": 0.8, "Doigt": 0.8},
               decalages={"Bassin": (0.18, 0, 0)})
H, T, M = sq.H, sq.T, sq.M
E = 1.38                                       # échelle de la tête
O = H("Tete")
f, s, u = repere(sq.D("Tete"))
tete = lambda a, b, c: O + (f * a + s * b + u * c) * E
gauche = lambda P: np.stack([np.abs(P[:, 0]), P[:, 1], P[:, 2]], 1)
loin = lambda P, c: np.linalg.norm(gauche(P) - c, axis=1)

# ---------------------------------------------------------------- corps dodu, queue ronde de bourdon
ch = Champ((-2.9, -4.6, 0.1), (2.9, 9.0, 8.0), PAS)
AXE = [T("Queue5"), H("Queue5"), H("Queue4"), H("Queue3"), H("Queue2"), H("Queue1"), H("Ventre"), H("Torse"), H("Cou1"), H("Cou2"), O]
ch.plus(fuseau(AXE, [0.24, 0.46, 0.68, 0.88, 1.06, 1.22, 1.36, 1.34, 1.14, 0.96, 0.94], 60), 0.05)
ch.plus(ellipsoide(M("Torse", 0.2) + A(0, -0.16, -0.2), (1.28, 1.26, 1.26)), 0.45)
ch.plus(ellipsoide(H("AileBras.L") + A(0.16, 0.02, -0.04), (0.46, 0.56, 0.42)), 0.35, sym=True)     # épaules
AVANT = lambda ax: unit(A(0, -1, 0) - ax * np.dot(A(0, -1, 0), ax))
# collerette de fourrure tout autour du cou, puis bavette
for (b_, q_), r0, r1, lg, r_, angles in ((("Cou2", 0.3), 0.66, 1.34, 0.55, 0.36, (0, 36, 72, 108, 144, 180)), (("Cou1", 0.35), 0.78, 1.66, 0.72, 0.42, (18, 54, 90, 126, 162)),
                                         (("Torse", 0.7), 0.95, 1.62, 0.92, 0.46, (0, 42, 84))):
    ax = sq.D(b_)
    for g_ in angles:
        rad = AVANT(ax) * math.cos(math.radians(g_)) + X1 * math.sin(math.radians(g_))
        c_ = M(b_, q_)
        bout = c_ + rad * r1 - ax * lg
        if ch.depasse(bout, 0.18):
            ch.plus(touffe(c_ + rad * r0 + ax * 0.16, bout, r_, 0.62, 0.1, rad), 0.09, sym=0 < g_ < 180, marque="duvet")
# bout de la queue : pompon clair du bourdon, autour du dard
qd = sq.D("Queue5")
qs, qu = [np.array(v) for v in repere(qd)[1:]]
for (q_, r0, r1, lg, r_, n_, dec) in ((-0.6, 0.36, 0.86, 0.66, 0.36, 8, 0.0), (0.3, 0.2, 0.6, 0.72, 0.32, 6, 0.5)):
    for k in range(n_):
        g_ = 2 * math.pi * (k + dec) / n_
        rad = qu * math.cos(g_) + qs * math.sin(g_)
        c_ = M("Queue5", q_)
        bout = c_ + rad * r1 + qd * lg
        if ch.depasse(bout, 0.3):
            ch.plus(touffe(c_ + rad * r0 - qd * 0.14, bout, r_, 0.66, 0.1, rad), 0.08, marque="pompon")
# tête ronde, petit museau
ch.plus(ellipsoide(tete(0.28, 0, 0.32), (1.08, 1.14, 1.03), (f, s, u)), 0.2)
ch.plus(ellipsoide(tete(0.94, 0, -0.11), (0.68, 0.61, 0.5), (f, s, u)), 0.38)
ch.plus(ellipsoide(tete(1.38, 0, 0.1), (0.28, 0.35, 0.25), (f, s, u)), 0.28)
ch.plus(ellipsoide(tete(0.66, 0.62, -0.2), (0.52, 0.5, 0.49), (f, s, u)), 0.28, sym=True)
ch.plus(ellipsoide(tete(1.06, 0, -0.4), (0.55, 0.52, 0.26), (f, s, u)), 0.22)                # menton : une vraie mâchoire du bas
ch.plus(fuseau([tete(0.45, 1.0, 0.64), tete(0.86, 0.84, 0.98), tete(1.14, 0.42, 0.98)], [0.06, 0.13, 0.06]), 0.34, sym=True)     # arcades
for k, (a_, b_, c_, lg) in enumerate(((0.18, 0.96, -0.1, 0.48), (0.16, 0.86, -0.42, 0.44))):
    p_ = tete(a_, b_, c_)
    v_ = unit(-f * 0.85 + s * 0.38 - u * (0.12 + 0.35 * k))
    ch.plus(touffe(p_ - v_ * 0.2, p_ + v_ * lg * E, 0.29, 0.6, 0.1, s), 0.08, sym=True)
# yeux
REGARD = unit(f * 0.73 + X1 * 0.68 + u * 0.07)
VERS = unit(f * 0.84 + X1 * 0.53 + u * 0.05)
R = 0.5 * E
hit = ch.impact(tete(0.86, 0.68, 0.43) + REGARD * 3, -REGARD)
OEIL = hit - REGARD * R * 0.52
ch.marques["plein"] = ch.D.copy()               # la tête avant les orbites : profondeur pour la bouche
ch.moins(ellipsoide(OEIL, R * 1.04), 0.08, sym=True)
NEZ = ch.impact(tete(3, 0.17, 0.22), -f)
ch.moins(ellipsoide(NEZ + f * 0.01, (0.07, 0.08, 0.055), (f, s, u)), 0.03, sym=True)


def ligne(a, b):                               # sourire
    k = np.maximum((a - 1.1) / 0.55, -1.06)
    return -0.26 + np.where(k < 0, 0.21, 0.05) * k * k + 0.08 * b * b


q = unit(f * 0.8 + X1 * 0.6)
CROC = ch.impact(tete(1.0, 0, float(ligne(np.float64(1.36), 0.4)) + 0.05) + q * 4, -q) - q * 0.05
PALAIS = palais_ferme(ch, tete, O, f, E, ligne, 0.56)
gueule = fendre_gueule(ch, O, (f, s, u), E, ligne, coin=0.56, fente=0.01, levre=0.04, retrait=0.025, palais=PALAIS, orbites=(OEIL, R * 1.04))
COUPE = sous_levres(O, (f, s, u), E, ligne)


def classe(P):
    """1 = bouche, 2 = fond de l'orbite (jamais vus de près : moins de mailles, moins de place dans l'atlas)."""
    q = (P - O) / E
    bouche = (loin(P, OEIL) > R * 1.07) & (-ch.lire(P, "gueule") > 0.1) & (np.abs(q @ u) < 0.75) & (q @ f > 0.3)
    orbite = (loin(P, OEIL) < R * 1.05) & ((gauche(P) - OEIL) @ REGARD < -0.05 * R)
    return np.where(orbite, 2, np.where(bouche, 1, 0))


est_visage = lambda P: lisse((P - O) @ f / E, -0.5, 0.2)
corps = ch.mailler("Corps")
garder_morceau_principal(corps)
alleger(corps, 6000, ch, lambda P: (1 + 0.8 * est_visage(P) + 0.45 * lisse((P - O) @ f / E, 0.9, 1.3)) * np.choose(classe(P), [1.0, 0.5, 0.35]))
mach = gueule.mailler("Machoire")
garder_morceau_principal(mach)
alleger(mach, 580, gueule, lambda P: np.choose(classe(P), [1.0, 0.5, 1.0]))
dire("maillages :", L.tri_count(corps), L.tri_count(mach))

# ---------------------------------------------------------------- atlas
at = Atlas(768)


def aile_peinte(U, W):
    """Aile d'insecte : U = de l'épaule au bout, W = du bord d'attaque au bord de fuite. Verre bleuté nacré, nervures en
    éventail, tache de miel."""
    c = degrade(0.7 * U + 0.3 * W, [(0, "C4E4F8"), (0.3, AILE), (0.62, "F4FBFF"), (0.85, "DDEBFF"), (1, "CFDCFF")])
    c = mel(c, hexc("EBD9FF"), 0.5 * lisse(W, 0.55, 1.0) * lisse(U, 0.3, 0.9))
    veines = [0.15 + 0.1 * U, 0.2 + 0.34 * U, 0.26 + 0.86 * U ** 1.35, 0.33 + 1.6 * U ** 1.4]
    pentes = [0.1, 0.34, 1.16, 2.2]
    d = np.full(U.shape, 9.0)
    for v_, p_ in zip(veines, pentes):
        d = np.minimum(d, np.abs(W - v_) / np.sqrt(1 + (p_ * 0.4) ** 2))
    bande = sum((W > v_).astype(int) for v_ in veines)
    for k, xs in enumerate(((0.55, 0.9), (0.3, 0.5, 0.7, 0.88), (0.36, 0.56, 0.76, 0.92), (0.3, 0.52), ())):
        for x_ in xs:
            e = np.abs(U - x_ + 0.1 * (W - 0.4) * (1 if k % 2 else -1)) * 2.4
            d = np.where(bande == k, np.minimum(d, e), d)
    nacre = lisse(np.mod(U * 1.3 + W * 0.55 + 0.2, 1), 0.66, 0.78) * (1 - lisse(np.mod(U * 1.3 + W * 0.55 + 0.2, 1), 0.84, 0.96))
    c = mel(c, hexc("FFFFFF"), 0.6 * nacre)
    c = mel(c, hexc(NERV), 0.8 * (1 - lisse(d, 0.008, 0.018)))
    miel = np.sqrt(((U - 0.76) / 0.085) ** 2 + ((W - 0.09) / 0.1) ** 2)
    c = mel(c, hexc(MIEL), 0.95 * (1 - lisse(miel, 0.85, 1.05)))
    c = mel(c, hexc(NERV), 0.85 * (1 - lisse(np.minimum(1 - W, 1 - U), 0.02, 0.034)))
    c = mel(c, hexc(BRUN), 1 - lisse(W, 0.03, 0.045))
    c = mel(c, hexc(MIEL), 0.7 * (1 - lisse(U, 0.03, 0.2)))
    return c, np.full(U.shape, 0.28), None


def paupiere_peinte(U, W):
    c = degrade(W, [(0, MIEL), (0.55, JAUNE), (0.9, "FFDC6E"), (1, "FFDC6E")])
    return mel(c, hexc(NOIR), lisse(W, 0.91, 0.95)), np.full(U.shape, 0.55), None


def paupiere_bas(U, W):
    c = degrade(W, [(0, "FBC94A"), (1, "FFDF85")])
    return mel(c, hexc("B8742A"), lisse(W, 0.94, 0.975)), np.full(U.shape, 0.55), None


def aileron_peint(U, W):
    c = mel(hexc(BRUN), hexc(MIEL), lisse(W, 0.05, 0.6))
    c = mel(c, hexc(JAUNE), lisse(W, 0.45, 0.95))
    return mel(c, hexc(BRUN), 1 - lisse(np.minimum(U, 1 - U), 0.09, 0.15)), np.full(U.shape, 0.6), None


uni = lambda a, b, r: (lambda U, W: (degrade(W, [(0, a), (1, b)]), np.full(U.shape, r), None))
at.case("AILE", 384, 224, aile_peinte)
at.case("IRIS", 192, 192, peindre_iris("CDB6FF", "7A55E8", "331A86", "160A36", 0.46, 0.54))
at.case("BLANC", 64, 64, peindre_blanc("CBBFE0"))
at.case("PAUPIERE", 64, 128, paupiere_peinte)
at.case("PAUPBAS", 32, 96, paupiere_bas)
at.case("AILERON", 64, 96, aileron_peint)
at.case("BRUN", 32, 64, uni(BRUN, "8A5A2E", 0.5))
at.case("CORNE", 32, 64, lambda U, W: (mel(degrade(W, [(0, NOIR), (0.55, BRUN), (1, "B9803F")]), hexc(NOIR), 0.6 * (1 - lisse(np.abs(np.mod(W * 4, 1) - 0.5), 0.06, 0.16)) * (W < 0.7)),
                                       np.full(U.shape, 0.35), None))
at.case("DARD", 64, 96, lambda U, W: (mel(degrade(W, [(0, NOIR), (0.5, "4A2C1A"), (1, "8A5A34")]), hexc("C99A6B"), 0.55 * (1 - lisse(np.abs(U - 0.3), 0.05, 0.14)) * lisse(W, 0.05, 0.3)),
                                      np.full(U.shape, 0.18), None))
at.case("OR", 32, 32, uni(MIEL, JAUNE, 0.35))
at.case("LANGUE", 32, 32, uni("E8707C", "F58E96", 0.35))
at.case("DENT", 32, 32, uni("FFFFFF", "FFF7E6", 0.25))

# ---------------------------------------------------------------- yeux
oeil(sq, at, OEIL, REGARD, R, u, "IRIS", "BLANC", "PAUPIERE", vers=VERS, ouverture=28, iris=58, inclin=-6, bas=126, roulis=7, case_bas="PAUPBAS", masse=lambda Q: -ch.lire(Q, "gueule"))

# ---------------------------------------------------------------- quatre ailes d'insecte
S0, S1, S2, S3 = H("AileBras.L"), T("AileBras.L"), T("AileAvantBras.L"), T("Doigt1.L")
CORDE = unit((T("Doigt3.L") + T("Doigt4.L")) / 2 - S2)


def aile(nom, racine, axe, corde, lg, larg, joints, nu=6, nv=12, cambre=0.12, ep=0.05):
    a = unit(axe)
    c = unit(corde - a * np.dot(corde, a))
    n = np.cross(a, c)
    n = n if n[2] > 0 else -n
    G = np.zeros((nu + 1, nv + 1, 3))
    prof = lambda v: larg * (0.1 + 0.9 * v ** 0.75) * math.sqrt(max(0.0, 1 - v ** 3.4)) if v < 1 else 0.0
    av = lambda v: -0.2 * larg * math.sin(math.pi * v ** 0.9) + 0.42 * larg * v ** 5
    for j in range(nv + 1):
        v = 1 - (1 - j / nv) ** 1.7                # mailles plus serrées au bout, qui reste rond
        w = prof(v) if j < nv else 0.02
        for i in range(nu + 1):
            x = i / nu
            G[i, j] = racine + a * lg * v + c * (av(v) + w * x) + n * (cambre * larg * math.sin(math.pi * min(1, x * 1.15)) * (1 - 0.5 * v) + 0.05 * lg * v * v)
    nappe(nom, G, lambda x, v: ep, "AILE", joints, at, lambda x, v: (v, x), sym=True)
    tige("Nervure" + nom, [G[0, round(nv * k / 6)] + n * 0.01 for k in range(7)], [0.13, 0.115, 0.1, 0.085, 0.07, 0.05, 0.03], 6, "BRUN", joints, at, 11, base=True, sym=True)
    return G


axe = unit(S2 - S0) * 0.7 + unit(S3 - S0) * 0.3
PORTE = souple("AileBras.L", "AileAvantBras.L", S0[0] + 0.6, 6.5, 0.3)
aile("AileHaut.L", S0 + unit(axe) * 0.22 + CORDE * 0.04, axe, CORDE, 6.0, 2.35, PORTE)
aile("AileBas.L", S0 + unit(axe) * 0.1 + CORDE * 0.42 - UP * 0.16, unit(axe) * 0.82 + CORDE * 0.57, CORDE - unit(axe) * 0.3, 4.1, 1.75, PORTE, 5, 10)

# ---------------------------------------------------------------- dard, ailerons ronds
p = T("Queue5")
tige("Dard", [p - qd * 0.1, p + qd * 0.45, p + qd * 0.85 + UP * 0.03, p + qd * 1.2 + UP * 0.12], [0.24, 0.23, 0.15, 0.03], 9, "DARD", ["Queue5"], at, 6)
for k, (b, q_, t) in enumerate((("Torse", 0.1, 0.62), ("Ventre", 0.15, 0.78), ("Bassin", 0.2, 0.8), ("Queue1", 0.55, 0.72), ("Queue2", 0.55, 0.62), ("Queue3", 0.5, 0.5))):
    c = M(b, q_)
    ar = sq.D(b) if b.startswith("Queue") else -sq.D(b)
    n = unit(UP - ar * np.dot(UP, ar))
    a_, b_ = ch.impact(c - ar * 0.5 * t + n * 4, -n), ch.impact(c + ar * 0.5 * t + n * 4, -n)
    fanion(f"Aileron{k}", a_ - n * 0.08, b_ - n * 0.08, b_ + ar * 0.26 * t + n * 0.62 * t, "AILERON", [b], at, 0.09, 0.26, 0.0, ni=2, nj=4)

# ---------------------------------------------------------------- tête : antennes lumineuses, cornes, joyau alvéole, crocs
CRANE = tete(0.0, 0, 0.36)                     # en arrière des orbites, dans le plein
sur = lambda d, e=0.0: ch.impact(CRANE, unit(d)) - unit(d) * e
p = sur(f * 0.42 + X1 * 0.3 + u * 0.86, 0.06)
v = unit(f * 0.25 + X1 * 0.3 + u)
b_ = [p, p + v * 0.5, p + v * 0.92 + f * 0.1 + X1 * 0.1, p + v * 1.1 + f * 0.44 + X1 * 0.22]
sq.ajouter("Oreille.L", p, p + v * 0.9, "Tete")
sq.ajouter("Oreille.R", p * MX, (p + v * 0.9) * MX, "Tete")
tige("Antenne.L", b_, [0.08, 0.062, 0.052, 0.048], 6, "BRUN", ["Oreille.L"], at, 7, sym=True)
bille("Pollen.L", b_[-1] + unit(b_[-1] - b_[-2]) * 0.12, 0.2, (f, X1, u), None, ["Oreille.L"], at, 10, 6, neon=True, sym=True)
p = sur(-f * 0.14 + X1 * 0.62 + u * 0.78, 0.1)
v = unit(X1 * 0.45 + u * 0.8 - f * 0.35)
tige("Corne.L", [p, p + v * 0.3, p + v * 0.56 - f * 0.14, p + v * 0.7 - f * 0.4], [0.24, 0.21, 0.14, 0.05], 8, "CORNE", ["Tete"], at, 5, bout="rond", sym=True)
d = unit(f * 0.74 + u * 0.67)
p = ch.impact(tete(0.28, 0, 0.32) + d * 4, -d)
bille("Chaton", p, (0.09, 0.25, 0.25), (d, X1, np.cross(d, X1)), "CORNE", ["Tete"], at, 6, 3)
bille("Joyau", p + d * 0.05, (0.1, 0.17, 0.17), (d, X1, np.cross(d, X1)), None, ["Tete"], at, 6, 3, neon=True)
tige("Croc.L", [CROC, CROC - u * 0.09 + f * 0.01, CROC - u * 0.17], [0.06, 0.05, 0.014], 5, "DENT", ["Tete"], at, 2, sym=True)
bille("Langue", tete(PALAIS[0], 0, float(ligne(np.float64(PALAIS[0]), 0.0)) - 0.03), (PALAIS[1] * 0.74 * E, 0.23, 0.075), (f, s, u), "LANGUE", ["Machoire"], at, 10, 5)

# ---------------------------------------------------------------- peinture
LONG = [T("Queue5"), H("Queue5"), H("Queue4"), H("Queue3"), H("Queue2"), H("Queue1"), H("Ventre"), H("Torse"), H("Cou1"), H("Cou2"), O, tete(1.0, 0, 0.1)]
DOUX = adouci(LONG, 1.6)                         # abscisse des rayures : le corps ondule, elles ne doivent pas se pincer


def le_long(P):
    _, phi, r = autour(P, LONG)
    return autour(P, DOUX)[0], phi, r


QN, QT, Q5 = [le_long(p_[None])[0][0] for p_ in (O, H("Cou1"), H("Queue5"))]
QC = Q5 + 0.25 + 1.12 * (math.floor((QT - 0.6 - Q5 - 0.25) / 1.12 - 0.475) + 0.475)     # fin de la dernière bande brune avant le cou


def alveoles(x, y, pas):
    """Nid d'abeilles : (distance au bord 0..1, numéro de la cellule, centre y)."""
    h = pas * math.sqrt(3)
    best, ident, yc = np.full(x.shape, 9.0), np.zeros(x.shape), np.zeros(x.shape)
    for o in (0.0, 0.5):
        i, j = np.round(x / pas - o), np.round(y / h - o)
        dx, dy = np.abs(x - (i + o) * pas), np.abs(y - (j + o) * h)
        d = np.maximum(dx, dx * 0.5 + dy * math.sqrt(3) / 2) / (pas / 2)
        m = d < best
        best = np.where(m, d, best)
        ident = np.where(m, hash3(np.stack([i, j, np.full(x.shape, o * 2)], 1), 0), ident)
        yc = np.where(m, (j + o) * h, yc)
    return 1 - best, ident, yc


def rayure(q, phi):
    """1 = bande brune. Bords en petites mèches."""
    m = 0.05 * (np.abs(np.mod(phi * 9 / math.pi, 2) - 1) - 0.5)
    k = np.mod((q + m - Q5 - 0.25) / 1.12, 1)
    return lisse(k, 0.0, 0.035) * (1 - lisse(k, 0.44, 0.475)) * (q < QT + 0.1) * (q > Q5)


def relief(P):
    q, phi, r = le_long(P)
    t, i, yc = alveoles(q, phi * 1.0, 0.36)
    dos = lisse(np.cos(phi), 0.1, 0.3) * (1 - lisse(q, QT - 0.2, QT)) * lisse(q, Q5, Q5 + 0.3)
    return 0.028 * lisse(t, 0.0, 0.3) * dos * (1 - rayure(q, phi))


def ombrer(col, px, teinte="7A4A18", force=0.55):
    creux = np.clip(1 - px.ao, 0, 1)
    col = col * (1 - force * creux)[:, None] + hexc(teinte) * (0.17 * creux)[:, None]
    return col * (1 + np.clip(px.c2 * 0.05, -0.08, 0.06))[:, None] * (0.94 + 0.07 * px.N[:, 2])[:, None], creux


ROUSSEUR = [((0.92, 0.95, 0.02), 0.05), ((0.8, 1.02, -0.08), 0.042), ((0.98, 0.9, -0.1), 0.038)]


def peindre(px):
    P, N = px.P, px.N
    q, phi, r = le_long(P)
    v = (P - O) / E
    a, b, c = v @ f, v @ s, v @ u
    bb = np.abs(b)
    est_tete = lisse(a, -0.4, -0.05)
    haut = np.cos(phi)
    t = haut + 0.16 * (bruit(P, 0.9, 2, 3) - 0.5)
    col = degrade(0.5 + 0.5 * t, [(0.0, "FFE07A"), (0.45, JAUNE), (0.8, "FBB321"), (1.0, MIEL)])
    # nid d'abeilles sur les bandes jaunes du dos, quelques alvéoles pleines de miel
    tu_, idt, yc = alveoles(q, phi * 1.0, 0.36)
    dos = lisse(haut, 0.1, 0.3) * (1 - lisse(q, QT - 0.2, QT)) * lisse(q, Q5, Q5 + 0.3)
    col = mel(col, hexc("D97E12"), 0.55 * (1 - lisse(tu_, 0.05, 0.2)) * dos)
    col = mel(col, hexc("F08A12"), 0.6 * lisse(tu_, 0.12, 0.22) * (idt > 0.74) * dos)
    col = mel(col, hexc("FFE58E"), 0.45 * lisse(tu_, 0.3, 0.6) * (idt < 0.3) * dos)
    # rayures brunes, puis ventre crème à plaques
    ray = rayure(q, phi)
    brun = degrade(0.5 + 0.5 * haut, [(0, "7A4E2A"), (0.6, BRUN), (1, "46291A")]) * (0.94 + 0.12 * bruit(P, 0.22, 2, 7))[:, None]
    col = mel(col, brun, ray)
    ventre = lisse(-haut, 0.42, 0.5) * (1 - est_tete)
    pl = np.mod((q - Q5 - 0.25) / 0.56, 1)
    plaque = mel(hexc(CREME), hexc("FFE29A"), 0.6 * lisse(-haut, 0.9, 0.45))
    plaque = mel(plaque, hexc("E3A94C"), 0.75 * (1 - lisse(np.minimum(pl, 1 - pl), 0.025, 0.07)))
    col = mel(col, plaque, ventre)
    # fourrure crème du cou et pompon de la queue
    frange = 0.07 * (np.abs(np.mod(phi * 8 / math.pi, 2) - 1) - 0.5)
    # la collerette va jusqu'à la première bande brune : pas de reste de jaune entre les deux, et le pli du cou est d'une couleur
    duv = np.maximum(1 - lisse(ch.lire(P, "duvet"), 0.03, 0.05), lisse(q + frange, QC - 0.08, QC - 0.04))
    pom = np.maximum(1 - lisse(ch.lire(P, "pompon"), 0.03, 0.05), 1 - lisse(q + frange, Q5 + 0.16, Q5 + 0.2))
    poil = mel(hexc(CREME), hexc("FFDF93"), 0.75 * lisse(bruit(P, 0.3, 2, 11), 0.42, 0.8))
    col = mel(col, poil, np.maximum(duv, pom) * (1 - est_tete))
    # tête jaune, capuche brune en feston, museau et joues crème
    front = degrade(lisse(c, -0.3, 1.3), [(0, "FFDE74"), (0.45, JAUNE), (1.0, "F9AE22")])
    front = mel(front, hexc(BRUN), 0.5 * (1 - lisse(loin(P, OEIL) / R, 1.05, 1.36)) * lisse(c, 0.15, 0.5))
    lim = 0.1 - 0.55 * lisse(0.9 - c, 0.0, 1.3) + 0.09 * np.abs(np.cos(b * 5.2)) * lisse(c, 0.2, 0.7)
    front = mel(front, hexc(BRUN), lisse(lim - a, -0.025, 0.025))
    front = mel(front, hexc(BRUN), (1 - lisse(bb / 0.12 + np.abs(a - 0.36) / 0.5, 0.9, 1.05)) * lisse(c, 0.7, 0.9))
    col = mel(col, front, est_tete)
    lm = 0.0 - 0.5 * lisse(0.7 - a, 0.0, 0.9) + 0.06 * (np.abs(np.mod(bb * 6.0 + a * 4.0, 2) - 1) - 0.5) * lisse(0.55 - a, 0.0, 0.2)
    col = mel(col, hexc(CREME), lisse(lm - c, -0.03, 0.03) * est_tete)
    joue = np.sqrt(((a - 0.86) / 0.22) ** 2 + ((bb - 0.92) / 0.26) ** 2 + ((c + 0.02) / 0.13) ** 2)
    col = mel(col, hexc(ROSE), 0.8 * (1 - lisse(joue, 0.4, 1.15)) * est_tete)
    prof = -px.champ.lire(P, "gueule")
    trait, dedans = levres(a, b, c, prof, ligne, 0.56, E, couvert=(lambda k: cachee(P[k], N[k], ch, gueule, COUPE)) if px.zone == 0 else None,
                           orbite=(loin(P, OEIL) / R, dehors(P, N, OEIL)))
    col = mel(col, hexc("6B3F1E"), 0.85 * trait * est_tete)
    col = mel(col, chair(prof), dedans)
    col, creux = ombrer(col, px)
    nar = np.sqrt((((gauche(P) - NEZ) @ f) / 0.13) ** 2 + (((gauche(P) - NEZ) @ s) / 0.085) ** 2 + (((gauche(P) - NEZ) @ u) / 0.06) ** 2)
    col = mel(col, hexc(BRUN), 1 - lisse(nar, 0.8, 1.15))
    rug = np.where(dedans > 0.5, 0.35, 0.66 + 0.12 * np.maximum(duv, pom) + 0.08 * creux)
    return col, rug, (relief if px.zone == 0 else None)


TRONC = ["Bassin", "Ventre", "Torse", "Cou1", "Cou2", "Tete"] + [f"Queue{i}" for i in range(1, 6)]
arm, mail, lum = assembler(NOM, sq, [(corps, ch, TRONC, 6), (mach, gueule, ["Machoire"], 0)], at, peindre, "FFE27A", SORTIE,
                           finesse_uv=lambda P: (1 + 0.45 * est_visage(P)) * np.choose(classe(P), [1.0, 0.42, 0.3]), classe_uv=classe)
enregistrer(NOM, sq, arm, mail, lum, at, SORTIE, {"proposition": True})
dire("fini")
