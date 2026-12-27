"""Lot 23 : pieds des décors des biomes posés sur le relief (audit : piles de roche, arbres et rochers dont le pied pendait
au-dessus du sol). Compare, hors Studio, les sommets de chaque pièce posée (World/Monde9Data) au relief de la maquette
(build/mailles, écrit par tools/apercu/mailles.py) et écrit World/PiedsBiomes.luau, lu par Monde9.apply :
  - pile de roche (strate) : allongée vers le bas jusqu'au sol, son sommet ne bouge pas ;
  - arbre, sapin, cactus : descendu, ou retiré quand la moitié du tronc est au-dessus du vide ;
  - rocher, congère, cristal... entièrement en l'air : descendu.
Lot 24 : la pente compte aussi. Un arbre ou un rocher posé sur une paroi ne tenait que par un bord : tronc coupé net dans le
vide, dalle de neige ou orgue de basalte en étagère. Il est retiré, ainsi que les piles de roche qui pendent encore après
allongement (posées de l'autre côté d'une frontière) et les rochers qui débordent sur le biome voisin.
Usage : python tools/pieds_monde9.py [liste]     (liste : affiche sans écrire)"""
import json, math, re, sys

LISTE = "liste" in sys.argv
VOISINS = {1: [], 2: [1], 3: [2], 4: [3, 9], 5: [4], 6: [5], 7: [6], 8: [7, 4], 9: [8]}  # biome précédent, variantes comprises
ARBRES = re.compile(r"^(arbre|cerisier|pin_foret|sapin|cactus|paletuvier|geant\d)")
VOLANTS = re.compile(r"^(nuage|roc_flottant|ile|aiguilles|corniche|arche|nenuphars|pic_neige|eclats|cotes)")
MASSIFS = re.compile(r"^(rocher|roc_[lm]|congere|basalte|orgue|obsidienne|geode_\w+_g$|aiguilles_givre_g)")
CRISTAUX = re.compile(r"^(cristal|geode)")  # poussent sur les parois : retirés seulement si la moitié du dessous est en l'air
PAROI, ABRUPT = 45, 52  # degrés
# cactus dans l'eau de l'oasis, cactus avalé par un rocher ; lot 25 : corniche de neige en travers de la cascade du biome 5,
# roseaux sous la patte levée du gardien (4 et 10), nuage qui bouchait la moitié du repaire (9 et 12), rochers en l'air de la
# forêt, cinq piles de roche posées devant l'entrée des repaires (2 : 343 et 345 ; 6 : 470 et 480 ; 8 et 11 : 829).
# Le relief ne le dit pas (rangs de Monde9Data)
CHOISIS = {
    2: (21, 197, 331, 343, 345),
    3: (5, 29, 121),
    4: (519,),
    5: (83,),
    6: (470, 480),
    8: (829,),
    9: (272,),
}
PAS = 1.0


def centre(b):
    return -200 - (b - 0.5) * 260


def lire(b):
    src = open("src/ServerScriptService/Server/World/Monde9Data/Biome%02d.luau" % b, encoding="utf-8").read()
    noms = re.findall(r'\{\s*"([^"]+)",\s*"[a-z]+"', src)
    parts = []
    for l in src[src.index("parts"):].split("\n"):
        q = l.split()
        if len(q) in (16, 17) and re.match(r"^\d+$", q[0]):
            parts.append(list(map(float, q)))
    return noms, parts


def pente(reliefs, cx, cz, rayon):
    """pente moyenne du relief sous un pied, en degrés : plan des moindres carrés dans le disque"""
    pts = []
    for ix in range(math.floor((cx - rayon) / PAS), math.ceil((cx + rayon) / PAS) + 1):
        for iz in range(math.floor((cz - rayon) / PAS), math.ceil((cz + rayon) / PAS) + 1):
            x, z = ix * PAS - cx, iz * PAS - cz
            h = next((H[(ix, iz)] for H in reliefs if (ix, iz) in H), None)
            if h is not None and x * x + z * z <= rayon * rayon:
                pts.append((x, z, h))
    if len(pts) < 4:
        return 0.0
    mx, mz, my = (sum(p[j] for p in pts) / len(pts) for j in range(3))
    a = sum((x - mx) ** 2 for x, _, _ in pts)
    b = sum((x - mx) * (z - mz) for x, z, _ in pts)
    c = sum((z - mz) ** 2 for _, z, _ in pts)
    d = sum((x - mx) * (y - my) for x, _, y in pts)
    e = sum((z - mz) * (y - my) for _, z, y in pts)
    det = a * c - b * b
    if det < 1e-6:
        return 0.0
    return math.degrees(math.atan(math.hypot((d * c - e * b) / det, (a * e - b * d) / det)))


MAILLES = {b: json.load(open("build/mailles/biome%d.json" % b)) for b in range(1, 10)}
DONNEES = {b: lire(b) for b in range(1, 10)}


def relief(b, dz=0.0):
    """hauteurs du relief du biome b, décalé de dz, par case d'un stud"""
    H = {}
    noms, parts = DONNEES[b]
    for q in parts:
        n = noms[int(q[0]) - 1]
        if not n.startswith("U_Terrain"):
            continue
        m = MAILLES[b][n]
        v, f = m["v"], m["f"]
        X, Y, Z = v[0::3], v[1::3], v[2::3]
        c = [(max(a) + min(a)) / 2 for a in (X, Y, Z)]
        ez = 260.4 / (max(Z) - min(Z))  # étiré par Monde9.apply
        P = [(x - c[0] + q[1], y - c[1] + q[2], (z - c[2]) * ez + centre(b) + dz) for x, y, z in zip(X, Y, Z)]
        for i in range(0, len(f), 3):
            A, B, C = P[f[i] - 1], P[f[i + 1] - 1], P[f[i + 2] - 1]
            if max(abs(A[0]), abs(B[0]), abs(C[0])) > 235:
                continue
            d = (B[2] - C[2]) * (A[0] - C[0]) + (C[0] - B[0]) * (A[2] - C[2])
            if abs(d) < 1e-6:
                continue
            for ix in range(math.ceil(min(A[0], B[0], C[0]) / PAS), math.floor(max(A[0], B[0], C[0]) / PAS) + 1):
                for iz in range(math.ceil(min(A[2], B[2], C[2]) / PAS), math.floor(max(A[2], B[2], C[2]) / PAS) + 1):
                    x, z = ix * PAS, iz * PAS
                    u = ((B[2] - C[2]) * (x - C[0]) + (C[0] - B[0]) * (z - C[2])) / d
                    w = ((C[2] - A[2]) * (x - C[0]) + (A[0] - C[0]) * (z - C[2])) / d
                    if u >= -1e-6 and w >= -1e-6 and u + w <= 1 + 1e-6:
                        y = u * A[1] + w * B[1] + (1 - u - w) * C[1]
                        if H.get((ix, iz), -1e9) < y:
                            H[(ix, iz)] = y
    return H


sortie = {}
for b in range(1, 10):
    noms, parts = DONNEES[b]
    ici = relief(b)
    # le biome d'avant (z plus grand) : une pile à cheval sur la frontière pend au-dessus de lui
    autour = [relief(v, centre(b) + 260 - centre(v)) for v in VOISINS[b]]
    # et le biome d'après, pour les pièces qui dépassent de l'autre côté
    apres = [relief(b + 1, centre(b) - 260 - centre(b + 1))] if b < 9 else []

    def sol(x, z):
        case = (round(x / PAS), round(z / PAS))
        return next((h[case] for h in [ici] + autour + apres if case in h), None)

    # l'export range, par modèle, une ligne par objet et par matière, toujours dans le même ordre
    objets = {}
    for i, q in enumerate(parts, 1):
        n = noms[int(q[0]) - 1]
        g = re.match(r"^([ML])_(.+?)_(vc|verre|glow_[0-9a-f]+)$", n)
        if g:
            objets.setdefault(g[2], {}).setdefault(n, []).append(i)
    bilan = []
    for modele, classes in objets.items():
        ref = "M_%s_vc" % modele
        if ref not in classes:
            continue
        if VOLANTS.match(modele) and not MASSIFS.match(modele):
            for k, i in enumerate(classes[ref]):  # ceux-là ne touchent pas le sol : seulement les retraits choisis à la main
                if i in CHOISIS.get(b, ()):
                    sortie.setdefault(b, {}).update((lignes[k], ("x", 0)) for lignes in classes.values())
            continue
        m = MAILLES[b][ref]
        v = m["v"]
        X, Y, Z = v[0::3], v[1::3], v[2::3]
        c = [(max(a) + min(a)) / 2 for a in (X, Y, Z)]
        t = [max(1e-6, max(a) - min(a)) for a in (X, Y, Z)]
        pieds = [(x - c[0], y - c[1], z - c[2]) for x, y, z in zip(X, Y, Z) if y - min(Y) < t[1] * (0.07 if ARBRES.match(modele) else 0.12)]
        corps = [(x - c[0], y - c[1], z - c[2]) for x, y, z in zip(X, Y, Z)]
        for k, i in enumerate(classes[ref]):
            q = parts[i - 1]
            r = q[4:13]
            e = [q[13 + j] / t[j] for j in range(3)]

            def monde(p):
                lx, ly, lz = p[0] * e[0], p[1] * e[1], p[2] * e[2]
                return tuple(q[1 + j] + r[3 * j] * lx + r[3 * j + 1] * ly + r[3 * j + 2] * lz for j in range(3))

            mini, maxi, vides, nb, centres = 1e9, -1e9, 0, 0, []
            for p in pieds:
                wx, wy, wz = monde(p)
                centres.append((wx, wz))
                case = (round(wx / PAS), round(wz / PAS))
                hs = [ici[case]] if case in ici else [h[case] for h in autour if case in h]
                for h in hs:
                    mini, maxi = min(mini, wy - h), max(maxi, wy - h)
                if hs:
                    nb, vides = nb + 1, vides + (wy - max(hs) > 1)
            if maxi < -1e8:
                continue
            fx, fz = (sum(p[j] for p in centres) / len(centres) for j in range(2))
            rayon = max(math.hypot(x - fx, z - fz) for x, z in centres)
            raide = pente([ici] + autour, fx, fz, max(2.5, min(rayon, 8)))
            # dessous : moitié basse de la pièce ; part à plus de 2 studs du sol (l'avant d'un rocher peut pendre alors que
            # son point le plus bas est dans la paroi), et débord au-delà de la frontière du biome
            tout = [monde(p) for p in corps]
            milieu = (min(p[1] for p in tout) + max(p[1] for p in tout)) / 2
            sous = [p[1] - h for p in tout if p[1] <= milieu for h in [sol(p[0], p[2])] if h is not None]
            pend = sum(1 for g in sous if g > 2) / max(1, len(sous))
            debord = max(abs(p[2] - centre(b)) for p in tout) - 130
            action = None
            if i in CHOISIS.get(b, ()):
                action = ("x", 0)
            elif modele.startswith("strate"):
                if maxi > 0.8 and abs(q[1]) < 200:
                    allonge = min(maxi + 0.6, q[14] * 0.5)
                    action = ("e", allonge) if maxi - allonge < 8 else ("x", 0)
            elif ARBRES.match(modele):
                # au-dessus de 52 degrés, la moitié du tronc sort toujours de la paroi
                if maxi > 12 or raide > ABRUPT or (raide > PAROI and vides >= nb / 3):
                    action = ("x", 0)
                elif maxi > 1.2:
                    action = ("d", maxi - 0.3)
            elif raide > PAROI and pend >= (0.5 if CRISTAUX.match(modele) and not MASSIFS.match(modele) else 0.3) and (
                MASSIFS.match(modele) or CRISTAUX.match(modele)
            ):
                action = ("x", 0)
            elif MASSIFS.match(modele) and debord > 12 and pend > 0.5:
                action = ("x", 0)
            elif mini > 0.45 and not VOLANTS.match(modele):
                action = ("d", min(maxi, mini + 3))
            if action:
                bilan.append((modele, q[1], q[3] - centre(b), mini, maxi, action, raide, pend, i))
                for lignes in classes.values():
                    if len(lignes) == len(classes[ref]):
                        sortie.setdefault(b, {})[lignes[k]] = action
                    else:
                        print("ATTENTION", b, modele, "nombre d'objets différent selon la matière")
    print("== biome %d : %d objets corrigés" % (b, len(bilan)))
    if LISTE:
        for x in sorted(bilan, key=lambda a: (a[5][0], a[0], -a[4])):
            print(
                "   %4d %-22s %5.0f/%-5.0f pente %2.0f dessous %.2f vide %5.1f à %5.1f  -> %s %.1f"
                % (x[8], x[0], x[1], x[2], x[6], x[7], x[3], x[4], x[5][0], x[5][1])
            )
if not LISTE:
    with open("src/ServerScriptService/Server/World/PiedsBiomes.luau", "w", encoding="utf-8", newline="\n") as f:
        f.write("-- GÉNÉRÉ par tools/pieds_monde9.py : ne pas modifier.\n")
        f.write("-- Pieds des décors posés sur le relief. Pour chaque biome de maquette, « numéro de pièce, action, valeur » (ordre de\n")
        f.write("-- Monde9Data) : e = pile de roche allongée vers le bas ; d = pièce descendue ; x = pièce retirée (pend dans le vide).\n")
        f.write("return {\n")
        for b in sorted(sortie):
            mots = ["%d%s%s" % (i, a[0], ("%.1f" % a[1]) if a[0] != "x" else "") for i, a in sorted(sortie[b].items())]
            f.write("\t[%d] = [[\n" % b)
            ligne = ""
            for mot in mots:
                if len(ligne) + len(mot) > 116:
                    f.write(ligne.rstrip() + "\n")
                    ligne = ""
                ligne += mot + " "
            f.write(ligne.rstrip() + "\n]],\n")
        f.write("}\n")
