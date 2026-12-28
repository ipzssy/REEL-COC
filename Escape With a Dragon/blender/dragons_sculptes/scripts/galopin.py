# GALOPIN DES BRISES sculpté — « Petit coureur aux ailes de plumes courtes » (Vent, Commun, famille Wyverne).
# PROPOSITION, rien n'est installé. Usage : blender -b --factory-startup -P galopin.py -- <dossier_sortie>
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.dont_write_bytecode = True
from sculpteur import *

SORTIE = os.path.abspath(sys.argv[sys.argv.index("--") + 1])
PAS = float(os.environ.get("PAS", "0.045"))
NOM = "GalopinDesBrises"
L.reset()

# couleurs du catalogue, un peu plus franches : menthe, blanc duvet, or des plumes et des pattes, sarcelle des cornes
MENTHE, CLAIR, BLANC, SARC, FONCE = "7FDCC2", "C2F5E6", "FFFFFF", "3FAE98", "23786F"
OR, OR2, CORNE, ROSE = "FFC744", "F0912B", "2F6F6B", "FF9FA8"

# ---------------------------------------------------------------- squelette (directions de la famille Wyverne)
sq = Squelette("Wyverne", K={"Bassin": 0.88, "Ventre": 0.76, "Torse": 0.8, "Cou1": 0.66, "Cou2": 0.56, "Tete": 1.0, "Queue1": 0.8, "Queue2": 0.75,
                             "Queue3": 0.7, "Queue4": 0.65, "Queue5": 0.5, "AileBras": 0.74, "AileAvantBras": 0.64, "Doigt": 0.56, "Cuisse": 1.08,
                             "Tibia": 1.12, "Pied": 1.2})
H, T, M = sq.H, sq.T, sq.M
E = 1.38                                       # échelle de la tête
O = H("Tete")
f, s, u = repere(sq.D("Tete"))
tete = lambda a, b, c: O + (f * a + s * b + u * c) * E
gauche = lambda P: np.stack([np.abs(P[:, 0]), P[:, 1], P[:, 2]], 1)
loin = lambda P, c: np.linalg.norm(gauche(P) - c, axis=1)

# ---------------------------------------------------------------- corps en œuf, poitrail bombé, queue fine
ch = Champ((-2.8, -5.6, 0.8), (2.8, 9.2, 8.4), PAS)
AXE = [T("Queue5"), H("Queue5"), H("Queue4"), H("Queue3"), H("Queue2"), H("Bassin"), H("Ventre"), H("Torse"), H("Cou1"), H("Cou2"), O]
ch.plus(fuseau(AXE, [0.1, 0.17, 0.24, 0.34, 0.52, (0.98, 0.95), (1.24, 1.2), (1.2, 1.2), (0.92, 0.94), (0.82, 0.84), (0.86, 0.86)], 60), 0.05)
ch.plus(ellipsoide(M("Torse", 0.25) + A(0, -0.28, -0.3), (1.14, 1.16, 1.2)), 0.45)
EPAULE = H("AileBras.L")
ch.plus(ellipsoide(EPAULE + A(0.3, 0.02, 0.0), (0.5, 0.56, 0.42)), 0.35, sym=True)
# collerette de duvet : trois rangs de mèches sculptées, la pointe vers le bas
for q_, r0, r1, lg, r_, angles in ((("Cou2", 0.35), 0.62, 1.22, 0.62, 0.32, (0, 38, 76, 114, 150)), (("Cou1", 0.45), 0.72, 1.5, 0.8, 0.38, (20, 60, 100, 138)),
                                   (("Torse", 0.8), 0.86, 1.42, 0.95, 0.44, (0, 42, 82)), (("Torse", 0.35), 0.9, 1.36, 0.95, 0.44, (21, 60))):
    ax_ = sq.D(q_[0])
    av = unit(A(0, -1, 0) - ax_ * np.dot(A(0, -1, 0), ax_))
    for g_ in angles:
        t_ = math.radians(g_)
        rad = av * math.cos(t_) + X1 * math.sin(t_)
        c_ = M(*q_)
        bout = c_ + rad * r1 - ax_ * lg
        if ch.depasse(bout, 0.18):
            ch.plus(touffe(c_ + rad * r0 + ax_ * 0.18, bout, r_, 0.62, 0.12, rad), 0.09, sym=g_ > 0, marque="duvet")
# tête ronde, museau court, joues pleines
ch.plus(ellipsoide(tete(0.26, 0, 0.32), (1.06, 1.12, 1.02), (f, s, u)), 0.2)
ch.plus(ellipsoide(tete(0.98, 0, -0.1), (0.7, 0.65, 0.47), (f, s, u)), 0.38)
ch.plus(ellipsoide(tete(1.42, 0, 0.05), (0.28, 0.36, 0.25), (f, s, u)), 0.26)
ch.plus(ellipsoide(tete(0.66, 0.62, -0.2), (0.5, 0.46, 0.44), (f, s, u)), 0.3, sym=True)
ch.plus(ellipsoide(tete(1.1, 0, -0.38), (0.55, 0.52, 0.25), (f, s, u)), 0.22)                # menton : une vraie mâchoire du bas
ch.plus(fuseau([tete(0.45, 1.0, 0.64), tete(0.84, 0.82, 0.97), tete(1.1, 0.42, 0.97)], [0.06, 0.13, 0.06]), 0.34, sym=True)     # arcades
for k, (a_, b_, c_, lg) in enumerate(((0.18, 0.95, -0.1, 0.5), (0.16, 0.85, -0.42, 0.46))):       # favoris de duvet
    p_ = tete(a_, b_, c_)
    v_ = unit(-f * 0.85 + s * 0.38 - u * (0.12 + 0.35 * k))
    ch.plus(touffe(p_ - v_ * 0.2, p_ + v_ * lg * E, 0.29, 0.6, 0.1, s), 0.08, sym=True)
# yeux
REGARD = unit(f * 0.74 + X1 * 0.66 + u * 0.06)
VERS = unit(f * 0.85 + X1 * 0.52 + u * 0.05)
R = 0.51 * E
hit = ch.impact(tete(0.84, 0.66, 0.42) + REGARD * 3, -REGARD)
OEIL = hit - REGARD * R * 0.52
ch.marques["plein"] = ch.D.copy()               # la tête avant les orbites : profondeur pour la bouche
ch.moins(ellipsoide(OEIL, R * 1.04), 0.08, sym=True)
NEZ = ch.impact(tete(3, 0.16, 0.16), -f)
ch.moins(ellipsoide(NEZ + f * 0.01, (0.08, 0.08, 0.055), (f, s, u)), 0.03, sym=True)


def ligne(a, b):                               # sourire
    k = np.maximum((a - 1.1) / 0.55, -1.06)
    return -0.25 + np.where(k < 0, 0.2, 0.04) * k * k + 0.08 * b * b


q = unit(f * 0.8 + X1 * 0.6)                    # crocs au bord de la lèvre du haut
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
alleger(corps, 5200, ch, lambda P: (1 + 0.8 * est_visage(P) + 0.45 * lisse((P - O) @ f / E, 0.9, 1.3)) * np.choose(classe(P), [1.0, 0.5, 0.35]))
mach = gueule.mailler("Machoire")
garder_morceau_principal(mach)
alleger(mach, 560, gueule, lambda P: np.choose(classe(P), [1.0, 0.5, 1.0]))

# ---------------------------------------------------------------- pattes : cuisses en culotte de plumes, tarses et doigts dorés
HA, GE, CH_, PI = H("Cuisse.L"), T("Cuisse.L"), T("Tibia.L"), T("Pied.L")
cp = Champ((-2.5, -0.9, -0.6), (2.5, 3.3, 3.7), PAS)
cp.plus(fuseau([HA + A(-0.06, 0.12, 0.12), (HA + GE) / 2 + A(0.02, 0.05, 0.02), GE + A(0, 0.06, 0.04)], [(0.62, 0.8), (0.6, 0.74), (0.34, 0.38)], 12), 0.05, sym=True)
for b_, v_, lg, r_ in ((0.45, A(0.1, 0.8, -0.5), 0.8, 0.34), (0.72, A(0.14, 0.7, -0.75), 0.72, 0.3), (0.72, A(0.45, 0.1, -0.85), 0.55, 0.28), (0.8, A(-0.1, -0.35, -0.9), 0.42, 0.26)):
    p_ = HA + (GE - HA) * b_ + unit(v_) * 0.12
    cp.plus(touffe(p_, p_ + unit(v_) * lg, r_, 0.7, 0.1, v_), 0.1, sym=True)
cp.plus(fuseau([GE, (GE + CH_) / 2, CH_], [0.27, 0.19, 0.17], 10), 0.14, sym=True)
cp.plus(fuseau([CH_, PI], [0.18, 0.19]), 0.08, sym=True)
DOIGTS = [(unit(A(0.05, -1, 0)), 0.72), (unit(A(0.62, -0.85, 0)), 0.6), (unit(A(-0.52, -0.85, 0)), 0.6), (unit(A(-0.05, 1, 0)), 0.42)]
SOL = PI + A(0, 0.06, -0.02)
for d, lg in DOIGTS:
    cp.plus(fuseau([SOL, SOL + d * lg * 0.55 + UP * 0.02, SOL + d * lg], [0.17, 0.15, 0.14], 8), 0.08, sym=True)
pattes = cp.mailler("Pattes")
alleger(pattes, 1800, cp, lambda P: 1 + 0.35 * lisse(-P[:, 2], -0.4, 0.0))
dire("maillages :", L.tri_count(corps), L.tri_count(mach), L.tri_count(pattes))

# ---------------------------------------------------------------- atlas
at = Atlas(768)


def barbes(U, W, n=15):                        # relief des plumes : barbes en chevron
    x = np.abs(U - 0.5) * 2
    return 0.5 + 0.5 * np.sin((W * n + x * 1.6) * 2 * math.pi) * lisse(x, 0.04, 0.2)


def plume_peinte(base, milieu, fonce, bout, seuil=0.78, lisere=None, rachis="FFFFFF"):
    def p(U, W):
        x = np.abs(U - 0.5) * 2
        c = degrade(W, [(0.0, base), (0.42, milieu), (seuil - 0.02, fonce)])
        bord = seuil + 0.05 * np.cos(x * math.pi)            # bout arrondi, dessiné en ogive
        c = mel(c, hexc(bout), lisse(W, bord - 0.015, bord + 0.015))
        c = mel(c, hexc(lisere or fonce) * 0.92, 0.75 * lisse(x, 0.84, 0.96))
        c = mel(c, hexc(rachis), 0.85 * (1 - lisse(x, 0.05, 0.1)) * (1 - lisse(W, 0.86, 0.94)))
        c = c * (0.965 + 0.045 * barbes(U, W))[..., None] * (0.82 + 0.18 * lisse(W, 0.0, 0.22))[..., None]
        return c, np.full(U.shape, 0.72), barbes(U, W)
    return p


def paupiere_peinte(U, W):
    c = degrade(W, [(0, SARC), (0.55, "66CBB4"), (0.85, "93E4CF"), (1, "93E4CF")])
    return mel(c, hexc("123F3C"), lisse(W, 0.91, 0.95)), np.full(U.shape, 0.55), None


def paupiere_bas(U, W):
    c = degrade(W, [(0, "B4F0E2"), (1, "9FE9D7")])
    return mel(c, hexc("2F8878"), lisse(W, 0.95, 0.98)), np.full(U.shape, 0.55), None


def bras_peint(U, W):                          # petites plumes couchées le long du bras
    t, i, *_ = tuiles((W * 9).ravel(), (U * 2).ravel(), 1.0, 0.8)
    t, i = t.reshape(U.shape), i.reshape(U.shape)
    c = mel(degrade(W, [(0, "6FD3B9"), (1, MENTHE)]), hexc(SARC), 0.6 * (1 - lisse(t, 0.0, 0.25)))
    return c * (1 + 0.08 * (i - 0.5))[..., None], np.full(U.shape, 0.7), t


uni = lambda a, b, r: (lambda U, W: (degrade(W, [(0, a), (1, b)]), np.full(U.shape, r), None))
at.case("REMIGE", 96, 256, plume_peinte("D5FBF0", "8FE3CC", SARC, OR), 0.6)
at.case("COUV", 96, 192, plume_peinte("4FBFA6", "6BD0B8", MENTHE, "D8FFF4", 0.8, SARC, "B5F2E2"), 0.6)
at.case("HOUPPE", 96, 192, plume_peinte("69CFB7", CLAIR, BLANC, OR, 0.8, SARC), 0.6)
at.case("BRAS", 64, 192, bras_peint, 1.4)
at.case("IRIS", 192, 192, peindre_iris("FFE680", "FFAA22", "B4480E", "2A0E0A", 0.46, 0.54))
at.case("BLANC", 64, 64, peindre_blanc("A8CFC6"))
at.case("PAUPIERE", 64, 128, paupiere_peinte)
at.case("PAUPBAS", 32, 96, paupiere_bas)
at.case("CORNE", 32, 64, lambda U, W: (mel(degrade(W, [(0, CORNE), (0.6, "4C9A92"), (1, "A6E0D3")]), hexc("1C4F4C"),
                                         0.6 * (1 - lisse(np.abs(np.mod(W * 5, 1) - 0.5), 0.06, 0.16)) * (W < 0.7)), np.full(U.shape, 0.4), None))
at.case("DENT", 32, 32, uni("FFFFFF", "FFF7E6", 0.25))
at.case("GRIFFE", 32, 32, uni("8A5A20", "FFF3D2", 0.35))
at.case("OR", 32, 32, uni(OR2, OR, 0.35))
at.case("LANGUE", 32, 32, uni("E8707C", "F58E96", 0.35))
at.case("AILERON", 64, 96, lambda U, W: (mel(mel(mel(hexc("4DBBA4"), hexc(CLAIR), lisse(W, 0.0, 0.8)), hexc(SARC), 1 - lisse(np.minimum(U, 1 - U), 0.1, 0.18)), hexc(OR),
                                               lisse(W, 0.8, 0.86)), np.full(U.shape, 0.65), None))

# ---------------------------------------------------------------- yeux
oeil(sq, at, OEIL, REGARD, R, u, "IRIS", "BLANC", "PAUPIERE", vers=VERS, ouverture=28, iris=59, inclin=-6, bas=126, roulis=7, case_bas="PAUPBAS", masse=lambda Q: -ch.lire(Q, "gueule"))

# ---------------------------------------------------------------- ailes de plumes courtes
S0, S1, S2 = H("AileBras.L"), T("AileBras.L"), T("AileAvantBras.L")
D = [sq.D(f"Doigt{i}.L") for i in (1, 2, 3, 4)]
NW = unit(np.cross(D[0], D[3]))
NW = NW if NW[2] > 0 else -NW


def eventail(t):                               # t = 0 (premier doigt) à 3 (quatrième) : direction et os porteurs
    i = min(int(t), 2)
    k = t - i
    return unit(D[i] * (1 - k) + D[i + 1] * k), {"os": [f"Doigt{i + 1}.L", f"Doigt{i + 2}.L"], "fixe": [max(1 - k, 0.001), max(k, 0.001)]}


tige("Bras.L", [S0 + (S1 - S0) * 0.02, S0 + (S1 - S0) * 0.3, S1, S2, S2 + D[0] * 0.8], [0.26, 0.38, 0.3, 0.21, 0.07], 8, "BRAS",
     ["AileBras.L", "AileAvantBras.L", "Doigt1.L"], at, 10, NW, 0.8, base=True, sym=True)
for k in range(7):                             # rémiges : grande plume dorée au bout
    d, os_ = eventail(k / 6 * 3)
    plume(f"Remige{k}.L", S2 + d * 0.05 - NW * 0.02 * k, d, NW, 2.55 - 0.08 * k, 0.36, "REMIGE", os_, at, 0.07, 0.04, sym=True)
for k in range(5):                             # plumes de l'avant-bras
    p = S2 + (S1 - S2) * (k + 0.55) / 5
    plume(f"Seconde{k}.L", p - NW * 0.05, unit(D[3] - X1 * 0.05 * k), NW, 2.05 - 0.06 * k, 0.36, "REMIGE", ["AileAvantBras.L"], at, 0.08, 0.0, sym=True)
for k in range(4):                             # plumes du bras
    p = S1 + (S0 - S1) * (k + 0.4) / 4
    plume(f"Tierce{k}.L", p - NW * 0.05, unit(D[3] - X1 * (0.25 + 0.03 * k)), NW, 1.7 - 0.14 * k, 0.36, "REMIGE", ["AileBras.L"], at, 0.09, 0.0, sym=True)
for k in range(6):                             # couvertures, par-dessus
    d, os_ = eventail(k / 5 * 3)
    plume(f"Couv{k}.L", S2 + d * 0.0 + NW * (0.1 - 0.008 * k), d, NW, 1.35, 0.34, "COUV", os_, at, 0.1, 0.03, sym=True)
for k in range(5):
    p = S2 + (S1 - S2) * (k + 0.5) / 5
    plume(f"CouvS{k}.L", p + NW * 0.08, D[3], NW, 1.12, 0.33, "COUV", ["AileAvantBras.L"], at, 0.12, 0.0, sym=True)
for k in range(4):
    p = S1 + (S0 - S1) * (k + 0.4) / 4
    plume(f"CouvT{k}.L", p + NW * 0.08, unit(D[3] - X1 * 0.2), NW, 1.0 - 0.05 * k, 0.33, "COUV", ["AileBras.L"], at, 0.12, 0.0, sym=True)
tige("Pouce.L", [S2 + A(0, 0.02, 0), S2 + A(0.1, -0.3, 0.12), S2 + A(0.12, -0.5, 0.03)], [0.13, 0.085, 0.015], 6, "GRIFFE", ["AileAvantBras.L"], at, 4, sym=True)

# ---------------------------------------------------------------- éventail de la queue
q0, qd = T("Queue5"), sq.D("Queue5")
qs, qn = X1, unit(np.cross(X1, qd))
qn = qn if qn[2] > 0 else -qn
for k, a in enumerate((0, 27, -27, 54, -54)):
    r_ = math.radians(a)
    d = unit(qd * math.cos(r_) + qs * math.sin(r_) + qn * 0.12)
    lg = 2.0 - 0.0042 * abs(a) * 2
    plume(f"Eventail{k}", q0 - qd * 0.12 + qn * (0.05 - 0.02 * k), d, qn, lg, 0.42, "REMIGE", ["Queue5"], at, 0.08, 0.0, 5, 0.05)
    if abs(a) < 50:
        bille(f"Goutte{k}", q0 - qd * 0.12 + d * lg * 0.66 + qn * 0.17, (0.2, 0.11, 0.075), (d, np.cross(qn, d), qn), None, ["Queue5"], at, 5, 3, neon=True)

# ---------------------------------------------------------------- tête : houppe au vent, plumes d'oreille, cornes, joyau
CRANE = tete(0.02, 0, 0.36)                    # en arrière des orbites, dans le plein
sur = lambda d, e=0.0: ch.impact(CRANE, unit(d)) - unit(d) * e
for k, (d0, vers, lg, lr, x) in enumerate(((f * 0.85 + u * 0.65, -f * 0.35 + u * 0.95, 0.85, 0.27, -0.1), (f * 0.5 + u, -f * 0.75 + u * 0.8, 1.55, 0.36, 0.15),
                                           (f * 0.14 + u, -f * 0.92 + u * 0.62, 2.1, 0.42, -0.14), (-f * 0.32 + u, -f + u * 0.4, 2.1, 0.4, 0.14),
                                           (-f * 0.78 + u * 0.8, -f + u * 0.1, 1.7, 0.36, -0.06))):
    plume(f"Houppe{k}", sur(d0 + X1 * x * 0.6, 0.1), vers + X1 * x, f * 0.6 + u, lg, lr, "HOUPPE", ["Tete"], at, 0.06, 0.0, 5, 0.06, 0.25)
b0 = sur(-f * 0.3 + X1 * 0.95 + u * 0.3, 0.1)
sq.ajouter("Oreille.L", b0, b0 + (-f * 0.7 + X1 * 0.6 + u * 0.35) * 0.9, "Tete")
sq.ajouter("Oreille.R", b0 * MX, (b0 + (-f * 0.7 + X1 * 0.6 + u * 0.35) * 0.9) * MX, "Tete")
plume("OreilleA.L", b0, -f * 0.5 + X1 * 0.86 + u * 0.5, f * 0.9 + u * 0.45, 1.85, 0.46, "HOUPPE", ["Oreille.L"], at, -0.08, 0.0, 5, 0.06, 0.25, sym=True)
plume("OreilleB.L", b0 - u * 0.22 - f * 0.06, -f * 0.62 + X1 * 0.8 + u * 0.02, f * 0.8 + u * 0.6, 1.4, 0.38, "HOUPPE", ["Oreille.L"], at, -0.06, 0.0, 4, 0.055, 0.25, sym=True)
d = f * 0.12 + X1 * 0.56 + u * 0.8
p = sur(d, 0.1)
v = unit(X1 * 0.3 + u * 0.85 - f * 0.35)
tige("Corne.L", [p, p + v * 0.45, p + v * 0.84 - f * 0.22, p + v * 1.08 - f * 0.62], [0.2, 0.17, 0.11, 0.035], 8, "CORNE", ["Tete"], at, 6, sym=True)
d = unit(f * 0.74 + u * 0.67)
p = ch.impact(tete(0.26, 0, 0.32) + d * 4, -d)
bille("Chaton", p, (0.08, 0.18, 0.27), (d, X1, np.cross(d, X1)), "OR", ["Tete"], at, 8, 3)
bille("Joyau", p + d * 0.04, (0.1, 0.12, 0.2), (d, X1, np.cross(d, X1)), None, ["Tete"], at, 6, 3, neon=True)
tige("Croc.L", [CROC + u * 0.1, CROC - u * 0.13], [0.065, 0.02], 5, "DENT", ["Tete"], at, 2, sym=True)
bille("Langue", tete(PALAIS[0], 0, float(ligne(np.float64(PALAIS[0]), 0.0)) - 0.03), (PALAIS[1] * 0.74 * E, 0.22, 0.075), (f, s, u), "LANGUE", ["Machoire"], at, 10, 5)

# ---------------------------------------------------------------- petits ailerons du dos, griffes
for k, (b, q, t) in enumerate((("Cou1", 0.1, 0.55), ("Torse", 0.1, 0.72), ("Ventre", 0.1, 0.76), ("Bassin", 0.2, 0.68), ("Queue1", 0.55, 0.58), ("Queue2", 0.5, 0.48),
                               ("Queue3", 0.45, 0.4))):
    c = M(b, q)
    ar = sq.D(b) if b.startswith("Queue") else -sq.D(b)
    n = unit(UP - ar * np.dot(UP, ar))
    a_, b_ = ch.impact(c - ar * 0.45 * t + n * 4, -n), ch.impact(c + ar * 0.45 * t + n * 4, -n)
    fanion(f"Aileron{k}", a_ - n * 0.07, b_ - n * 0.07, b_ + ar * 0.3 * t + n * 0.62 * t, "AILERON", [b], at, 0.07, 0.24, 0.02, ni=2, nj=4)
for k, (d, lg) in enumerate(DOIGTS):
    e = SOL + d * lg
    tige(f"Griffe{k}.L", [e - d * 0.02 + UP * 0.05, e + d * 0.18 + UP * 0.06, e + d * 0.32 - UP * 0.06], [0.1, 0.075, 0.015], 6, "GRIFFE", ["Pied.L"], at, 3, sym=True)

# ---------------------------------------------------------------- peinture
LONG = [T("Queue5"), H("Queue5"), H("Queue4"), H("Queue3"), H("Queue2"), H("Bassin"), H("Ventre"), H("Torse"), H("Cou1"), H("Cou2"), O, tete(1.0, 0, 0.1)]
QN = autour(O[None], LONG)[0][0]
QB = autour(H("Bassin")[None], LONG)[0][0]


def ecailles(q, phi):
    """Plumes couchées du dos : (bord, numéro, présente)."""
    t, i, _, sc, tc = tuiles(-q, phi * 1.35, 0.4, 0.4236)
    return t, i, (np.cos(tc / 1.35) > 0.02 + 0.16 * (i - 0.5)) & (-sc < QN - 0.25 + 0.35 * (i - 0.5))


def relief(P):
    q, phi, r = autour(P, LONG)
    t, _, dos = ecailles(q, phi)
    return 0.035 * lisse(t, 0.0, 0.3) * dos


def tuiles_patte(P):
    """Écussons dorés des tarses et des doigts : anneaux le long de la patte."""
    Q = gauche(P)
    return np.minimum.reduce([np.abs(np.mod(Q[:, 2] / 0.17, 1) - 0.5) * 2 + 9.0 * (Q[:, 2] < SOL[2] + 0.24),
                              np.abs(np.mod(np.linalg.norm(Q - SOL, axis=1) / 0.17, 1) - 0.5) * 2 + 9.0 * (Q[:, 2] >= SOL[2] + 0.24)])


PATTE = [HA + A(0, 0, 0.3), GE, CH_, SOL, SOL + DOIGTS[0][0] * 0.7]
QG = np.linalg.norm(GE - PATTE[0])


def culotte(P):
    """> 0 : cuisse emplumée ; < 0 : tarse doré. Bord en pointes de duvet."""
    q, phi, r = autour(gauche(P), PATTE)
    return QG + 0.36 + 0.13 * np.abs(np.mod(phi * 5 / math.pi, 2) - 1) - q


def plumes_cuisse(P):
    q, phi, r = autour(gauche(P), PATTE)
    t, i, *_ = tuiles(q, phi * 0.85, 0.4, 0.445)
    return 1 - (1 - t) * lisse(culotte(P), 0.16, 0.42), i        # plus d'écailles au genou, où elles se resserrent


def relief_patte(P):
    return np.where(culotte(P) > 0, 0.03 * lisse(plumes_cuisse(P)[0], 0.0, 0.3), 0.028 * lisse(tuiles_patte(P), 0.0, 0.35))


def ombrer(col, px, teinte="1F6E64", force=0.58):
    creux = np.clip(1 - px.ao, 0, 1)
    col = col * (1 - force * creux)[:, None] + hexc(teinte) * (0.15 * creux)[:, None]
    return col * (1 + np.clip(px.c2 * 0.05, -0.08, 0.06))[:, None] * (0.94 + 0.07 * px.N[:, 2])[:, None], creux


def peindre(px):
    P, N = px.P, px.N
    if px.zone == 2:                           # pattes
        cu = culotte(P)
        Q = gauche(P)
        tarse = mel(hexc(OR), hexc(OR2), 0.55 * (1 - lisse(tuiles_patte(P), 0.0, 0.3)))
        tarse = mel(tarse, hexc(OR2), 0.4 * lisse(-N[:, 2], 0.0, 0.8))
        cuisse = degrade(0.5 + 0.5 * N[:, 2] + 0.12 * (bruit(P, 0.6, 2, 5) - 0.5), [(0, "A9EEDB"), (0.5, MENTHE), (1, "58C4AB")])
        t_, i_ = plumes_cuisse(P)
        cuisse = cuisse * (1 - 0.15 * (1 - lisse(t_, 0.0, 0.22)) + 0.06 * lisse(t_, 0.3, 0.8))[:, None] * (1 + 0.08 * (i_ - 0.5))[:, None]
        c0 = (HA + GE) / 2 + A(0, 0.1, 0.02)     # volute de vent sur la cuisse
        v = spirale(-(Q[:, 1] - c0[1]), Q[:, 2] - c0[2], 0.5, 1.75, 0.17, 1, 0.5) * lisse(N[:, 0] * np.sign(P[:, 0]), 0.25, 0.45)
        cuisse = mel(cuisse, hexc(BLANC), v)
        cuisse = mel(cuisse, hexc(BLANC), (1 - lisse(cu, 0.12, 0.17)) * 0.9)
        col, creux = ombrer(mel(tarse, cuisse, lisse(cu, -0.012, 0.012)), px, "2C6F60")
        return col, np.where(cu > 0, 0.7, 0.42), relief_patte
    q, phi, r = autour(P, LONG)
    v = (P - O) / E
    a, b, c = v @ f, v @ s, v @ u
    bb = np.abs(b)
    est_tete = lisse(a, -0.4, -0.05)
    haut = np.cos(phi)
    t = haut + 0.16 * (bruit(P, 0.9, 2, 3) - 0.5)
    col = degrade(0.5 + 0.5 * t, [(0.0, CLAIR), (0.35, "A5EBD8"), (0.6, MENTHE), (0.85, "5CC9B0"), (1.0, SARC)])
    # anneaux de la queue
    an = np.mod(q / 0.62 + 0.1, 1)
    col = mel(col, hexc(FONCE), 0.55 * lisse(an, 0.0, 0.06) * (1 - lisse(an, 0.34, 0.4)) * lisse(haut, -0.05, 0.1) * (q < QB - 0.9))
    tu_, idt, dos = ecailles(q, phi)
    col = col * (1 - (0.17 * (1 - lisse(tu_, 0.0, 0.22)) - 0.07 * lisse(tu_, 0.3, 0.8)) * dos)[:, None] * (1 + 0.09 * (idt - 0.5) * dos)[:, None]
    col = mel(col, hexc(CLAIR), 0.3 * dos * (idt > 0.84) * lisse(tu_, 0.05, 0.3))
    # ventre et poitrail blancs, bord en pointes de duvet
    bord = 0.18 + 0.12 * (np.abs(np.mod(q / 0.34, 2) - 1) - 0.5) - 0.35 * lisse(q, QB, QN - 0.8)
    col = mel(col, mel(hexc(BLANC), hexc("DDF6EE"), 0.6 * bruit(P, 0.35, 2, 9)), lisse(-haut, bord - 0.04, bord + 0.04) * (1 - est_tete))
    duv = 1 - lisse(ch.lire(P, "duvet"), 0.02, 0.07)
    col = mel(col, mel(hexc(BLANC), hexc("D3F2E8"), lisse(bruit(P, 0.3, 2, 11), 0.45, 0.8) * 0.6), duv * (1 - est_tete))
    # tête : menthe, joues et menton blancs, raie claire du front au nez
    front = degrade(lisse(c, -0.3, 1.3), [(0, "A6ECD9"), (0.4, MENTHE), (1.0, "4DB9A1")])
    front = mel(front, hexc(SARC), 0.55 * (1 - lisse(loin(P, OEIL) / R, 1.05, 1.42)) * lisse(c, 0.1, 0.5))
    liste = np.sqrt((bb / (0.15 + 0.12 * lisse(a, 1.35, 0.6))) ** 2 + ((a - 1.0) / 0.78) ** 2)      # raie claire du front au nez
    front = mel(front, hexc(CLAIR), 0.9 * (1 - lisse(liste, 0.8, 1.02)) * (c > 0.1))
    col = mel(col, front, est_tete)
    lim = -0.02 - 0.5 * lisse(0.75 - a, 0.0, 0.9) + 0.06 * (np.abs(np.mod(bb * 6.0 + a * 4.0, 2) - 1) - 0.5) * lisse(0.55 - a, 0.0, 0.2)
    col = mel(col, hexc(BLANC), lisse(lim - c, -0.03, 0.03) * est_tete)
    joue = np.sqrt(((a - 0.84) / 0.22) ** 2 + ((bb - 0.9) / 0.26) ** 2 + ((c + 0.02) / 0.13) ** 2)
    col = mel(col, hexc(ROSE), 0.85 * (1 - lisse(joue, 0.4, 1.15)) * est_tete)
    prof = -px.champ.lire(P, "gueule")
    trait, dedans = levres(a, b, c, prof, ligne, 0.56, E, couvert=(lambda k: cachee(P[k], N[k], ch, gueule, COUPE)) if px.zone == 0 else None,
                           orbite=(loin(P, OEIL) / R, dehors(P, N, OEIL)))
    col = mel(col, hexc("2A7568"), 0.85 * trait * est_tete)
    col = mel(col, chair(prof), dedans)
    col, creux = ombrer(col, px)
    nar = np.sqrt((((gauche(P) - NEZ) @ f) / 0.13) ** 2 + (((gauche(P) - NEZ) @ s) / 0.085) ** 2 + (((gauche(P) - NEZ) @ u) / 0.06) ** 2)
    col = mel(col, hexc("1D5A52"), 1 - lisse(nar, 0.8, 1.15))
    rug = np.where(dedans > 0.5, 0.35, 0.68 + 0.08 * creux)
    return col, rug, (relief if px.zone == 0 else None)


TRONC = ["Bassin", "Ventre", "Torse", "Cou1", "Cou2", "Tete"] + [f"Queue{i}" for i in range(1, 6)]
PATTES = [n + c for c in (".L", ".R") for n in ("Cuisse", "Tibia", "Pied")]
arm, mail, lum = assembler(NOM, sq, [(corps, ch, TRONC, 6), (mach, gueule, ["Machoire"], 0), (pattes, cp, PATTES, 2)], at, peindre, "B8FFF0", SORTIE,
                           finesse_uv=lambda P: (1 + 0.45 * est_visage(P)) * np.choose(classe(P), [1.0, 0.42, 0.3]), classe_uv=classe)
enregistrer(NOM, sq, arm, mail, lum, at, SORTIE, {"proposition": True})
dire("fini")
