"""Lot 23 : pieds des décors des biomes posés sur le relief (audit : piles de roche, arbres et rochers dont le pied pendait
au-dessus du sol). Compare, hors Studio, les sommets de chaque pièce posée (World/Monde9Data) au relief de la maquette
(build/mailles, écrit par tools/apercu/mailles.py) et écrit World/PiedsBiomes.luau, lu par Monde9.apply :
  - pile de roche (strate) : allongée vers le bas jusqu'au sol, son sommet ne bouge pas ;
  - arbre, sapin, cactus : descendu, ou retiré quand la moitié du tronc est au-dessus du vide ;
  - rocher, congère, cristal... entièrement en l'air : descendu.
Usage : python tools/pieds_monde9.py [liste]     (liste : affiche sans écrire)"""
import json, math, re, sys

LISTE = "liste" in sys.argv
VOISINS = {1: [], 2: [1], 3: [2], 4: [3, 9], 5: [4], 6: [5], 7: [6], 8: [7, 4], 9: [8]}  # biome précédent, variantes comprises
ARBRES = re.compile(r"^(arbre|cerisier|pin_foret|sapin|cactus|paletuvier)")
VOLANTS = re.compile(r"^(nuage|roc_flottant|ile|aiguilles|corniche|arche|nenuphars|pic_neige|geant|eclats|cotes)")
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
        if ref not in classes or VOLANTS.match(modele):
            continue
        m = MAILLES[b][ref]
        v = m["v"]
        X, Y, Z = v[0::3], v[1::3], v[2::3]
        c = [(max(a) + min(a)) / 2 for a in (X, Y, Z)]
        t = [max(1e-6, max(a) - min(a)) for a in (X, Y, Z)]
        pieds = [(x - c[0], y - c[1], z - c[2]) for x, y, z in zip(X, Y, Z) if y - min(Y) < t[1] * (0.07 if ARBRES.match(modele) else 0.12)]
        for k, i in enumerate(classes[ref]):
            q = parts[i - 1]
            r = q[4:13]
            e = [q[13 + j] / t[j] for j in range(3)]
            mini, maxi = 1e9, -1e9
            for x, y, z in pieds:
                lx, ly, lz = x * e[0], y * e[1], z * e[2]
                wx = q[1] + r[0] * lx + r[1] * ly + r[2] * lz
                wy = q[2] + r[3] * lx + r[4] * ly + r[5] * lz
                wz = q[3] + r[6] * lx + r[7] * ly + r[8] * lz
                case = (round(wx / PAS), round(wz / PAS))
                hs = [ici[case]] if case in ici else [h[case] for h in autour if case in h]
                for h in hs:
                    mini, maxi = min(mini, wy - h), max(maxi, wy - h)
            if maxi < -1e8:
                continue
            action = None
            if modele.startswith("strate"):
                if maxi > 0.8 and abs(q[1]) < 200:
                    action = ("e", min(maxi + 0.6, q[14] * 0.5))
            elif ARBRES.match(modele):
                if maxi > 12:
                    action = ("x", 0)
                elif maxi > 1.2:
                    action = ("d", maxi - 0.3)
            elif mini > 0.45:
                action = ("d", min(maxi, mini + 3))
            if action:
                bilan.append((modele, q[1], q[3] - centre(b), mini, maxi, action))
                for lignes in classes.values():
                    if len(lignes) == len(classes[ref]):
                        sortie.setdefault(b, {})[lignes[k]] = action
                    else:
                        print("ATTENTION", b, modele, "nombre d'objets différent selon la matière")
    print("== biome %d : %d objets corrigés" % (b, len(bilan)))
    if LISTE:
        for x in sorted(bilan, key=lambda a: (a[5][0], a[0], -a[4])):
            print("   %-22s %5.0f/%-5.0f vide %5.1f à %5.1f  -> %s %.1f" % (x[0], x[1], x[2], x[3], x[4], x[5][0], x[5][1]))
if not LISTE:
    with open("src/ServerScriptService/Server/World/PiedsBiomes.luau", "w", encoding="utf-8", newline="\n") as f:
        f.write("-- GÉNÉRÉ par tools/pieds_monde9.py : ne pas modifier.\n")
        f.write("-- Pieds des décors posés sur le relief. Pour chaque biome de maquette, « numéro de pièce, action, valeur » (ordre de\n")
        f.write("-- Monde9Data) : e = pile de roche allongée vers le bas ; d = pièce descendue ; x = pièce retirée (au-dessus du vide).\n")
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
