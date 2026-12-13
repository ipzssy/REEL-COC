# CQ V10 (2026-12-13) : corrections graphiques des biomes 1 à 9 (et sols des biomes 10 à 12).
# Appelé par biomes9.dress() APRÈS l'habillage V2 et cq8. Règles inchangées : décor VISUEL seulement, aucune collision,
# chemin |x| < 36 sans obstacle (sols : plaques plates de 0,03 à 0,16 stud d'épaisseur, jamais plus hautes que la
# cheville), nids et gardien dégagés, distances du jeu inchangées.
#  - sol_chemin(i) : un sol propre à chaque biome (taches, pierres, racines, pavage...) en UNE pièce par biome
#    (quelques milliers de triangles, couleurs par sommet, aucune texture).
#  - creuse(x, y) : creux réel du relief sous l'eau du marais (biome 4) et sous les rivières de lave (biome 6),
#    appliqué par export_monde9 (l'eau et la lave ne sont plus « relevées » côté Roblox).
import math, random
from mathutils import Vector as V, Matrix, noise
import lib9 as L

H = L.hexc


def _B():
    import biomes9 as B
    return B


# ------------------------------------------------------------------ creusement du relief
MARSH_DEPTH = 2.2   # creux sous l'eau du marais (eau à cq8.MARSH_Z)
LAVA_DEPTH = 1.6    # lit des rivières de lave
LAVA_HALF = 5.5     # demi-largeur du lit (rivière 7-9 studs)
BANK = 4.0          # pente des berges


def lava_paths(i):
    """Tracé des rivières de lave du biome 6, identique à cq8.dress6 (déterministe : aucune graine)."""
    import cq8
    B = _B()
    y0, y1 = B.biome_y(i)
    yc = (y0 + y1) / 2
    out = []
    for s in (-1, 1):
        start = yc + (70 if s < 0 else -20)
        pts = []
        for t in range(26):
            y = start - 60 + t * 6.5
            x = s * (54 + 16 * math.sin(t * 0.33 + s) + 6 * math.sin(t * 0.9))
            if not cq8.clear_of(i, x, y, nest_r=14):
                x = s * 92
            pts.append(V((x, y, 0)))
        out.append(pts)
    return out


_LAVA = {}


def _seg_dist(p, a, b):
    ab = b - a
    t = max(0.0, min(1.0, (p - a).dot(ab) / max(ab.length_squared, 1e-6)))
    return (a + ab * t - p).length


def creuse(x, y):
    """Profondeur (négative) à ajouter au relief en (x, y) Blender. 0 hors des biomes 4 et 6."""
    B = _B()
    b = B.biome_at(y)
    if b == 4:
        import cq8
        if abs(x) < 38 or abs(x) > 106:
            return 0.0
        k = 0.0
        for dx, dy in ((0, 0), (3, 0), (-3, 0), (0, 3), (0, -3), (2.5, 2.5), (-2.5, -2.5), (2.5, -2.5), (-2.5, 2.5)):
            k += 1.0 if cq8.marsh_wet(4, x + dx, y + dy) else 0.0
        return -MARSH_DEPTH * (k / 9) ** 0.8
    if b == 6:
        if 6 not in _LAVA:
            _LAVA[6] = lava_paths(6)
        p = V((x, y, 0))
        d = 1e9
        for pts in _LAVA[6]:
            for a, c in zip(pts, pts[1:]):
                d = min(d, _seg_dist(p, a, c))
            d = min(d, (p - pts[-1]).length - 6.0)  # lac de lave (rayon 11) au bout de la coulée
        if d >= LAVA_HALF + BANK:
            return 0.0
        return -LAVA_DEPTH * (1 - B.sstep(LAVA_HALF, LAVA_HALF + BANK, d))
    return 0.0


# ------------------------------------------------------------------ sols de chemin
def _patch(m, x, y, r, col, z=0.04, n=7, sq=(1.0, 1.0), rot=0.0, rnd=None, mat=None):
    """Plaque plate irrégulière (n côtés) : tache de terre, de neige, dalle... 2 faces (dessus + dessous)."""
    rnd = rnd or random
    vs = []
    for k in range(n):
        a = k / n * math.tau + rot
        rr = r * rnd.uniform(0.72, 1.08)
        vs.append(m.bm.verts.new((x + math.cos(a) * rr * sq[0], y + math.sin(a) * rr * sq[1], z)))
    f = m.bm.faces.new(vs)
    m._paint([f], col, mat)
    return f


def _strip(m, x, y, length, w, col, ang, z=0.05, mat=None):
    """Bande fine posée à plat (fissure, veine, trace, liseré doré)."""
    return m.box((x, y, z), (length, w, 0.06), col, ang, mat)


def _pebble(m, x, y, r, col, seed):
    return m.ico((x, y, 0.0), r, col, 0, (1.3, 1.0, 0.32), 0.25, seed)


def _along(rnd, y0, y1, n, xmin=-33, xmax=33):
    return [(rnd.uniform(xmin, xmax), rnd.uniform(y0 + 4, y1 - 4)) for _ in range(n)]


def _edges(rnd, y0, y1, n, a=27, b=37):
    return [(rnd.choice((-1, 1)) * rnd.uniform(a, b), rnd.uniform(y0 + 4, y1 - 4)) for _ in range(n)]


def sol1(m, rnd, y0, y1):  # Prairie : terre naturelle, herbe des bordures, fleurs, petits cailloux
    for x, y in _along(rnd, y0, y1, 70):
        _patch(m, x, y, rnd.uniform(2.5, 6), L.shade(H("c99d62"), rnd.uniform(0.85, 1.12)), 0.03, 8, (1.4, 1), rnd.uniform(0, 3), rnd)
    for x, y in _along(rnd, y0, y1, 40):
        _patch(m, x, y, rnd.uniform(1.5, 3.5), L.shade(H("a8814f"), rnd.uniform(0.9, 1.1)), 0.05, 6, (1.2, 1), rnd.uniform(0, 3), rnd)
    for x, y in _edges(rnd, y0, y1, 140):  # touffes d'herbe qui débordent sur le chemin
        for k in range(3):
            bx, by = x + rnd.uniform(-1, 1), y + rnd.uniform(-1, 1)
            m.shard((bx, by, 0), (bx + rnd.uniform(-0.4, 0.4), by + rnd.uniform(-0.4, 0.4), rnd.uniform(0.7, 1.4)), 0.22, L.shade(H("6ac447"), rnd.uniform(0.8, 1.15)), 3)
    fl = [H("ffd6ee"), H("fff38a"), H("ffffff"), H("c9a6ff")]
    for x, y in _edges(rnd, y0, y1, 90, 25, 36):
        m.ico((x, y, 0.35), rnd.uniform(0.25, 0.4), rnd.choice(fl), 0, (1, 1, 0.6), 0.1, 1)
    for x, y in _along(rnd, y0, y1, 90):
        _pebble(m, x, y, rnd.uniform(0.25, 0.6), L.shade(H("b8b0a8"), rnd.uniform(0.85, 1.1)), rnd.randint(0, 99))


def sol2(m, rnd, y0, y1):  # Forêt : terre sombre, racines, mousse, feuilles
    for x, y in _along(rnd, y0, y1, 60):
        _patch(m, x, y, rnd.uniform(3, 7), L.shade(H("5b412a"), rnd.uniform(0.8, 1.1)), 0.03, 8, (1.5, 1), rnd.uniform(0, 3), rnd)
    for x, y in _along(rnd, y0, y1, 45):
        _patch(m, x, y, rnd.uniform(1.5, 4), L.shade(H("4f7a2c"), rnd.uniform(0.85, 1.15)), 0.05, 7, (1.3, 1), rnd.uniform(0, 3), rnd)
    for k in range(int((y1 - y0) / 16)):  # racines qui traversent le chemin, très basses (aucun obstacle)
        s = rnd.choice((-1, 1))
        y = y0 + 8 + k * 16 + rnd.uniform(-4, 4)
        pts = [V((s * 38, y, 0.0))]
        for j in range(5):
            p = pts[-1]
            pts.append(V((p.x - s * rnd.uniform(4, 7), p.y + rnd.uniform(-2.5, 2.5), 0.0)))
        for a, b in zip(pts, pts[1:]):
            m.cyl(a, b, 0.55, 0.45, L.shade(H("4a3424"), rnd.uniform(0.85, 1.1)), 5)
    leaf = [H("c8742a"), H("a85a22"), H("d9a23a"), H("6a8a2e")]
    for x, y in _along(rnd, y0, y1, 260):
        _patch(m, x, y, rnd.uniform(0.3, 0.55), rnd.choice(leaf), 0.07, 4, (1.6, 0.8), rnd.uniform(0, 6), rnd)


def sol3(m, rnd, y0, y1):  # Désert : sable, rides d'érosion, fragments de ruines
    for x, y in _along(rnd, y0, y1, 50):
        _patch(m, x, y, rnd.uniform(4, 8), L.shade(H("e2b877"), rnd.uniform(0.92, 1.08)), 0.03, 9, (1.8, 1), rnd.uniform(-0.3, 0.3), rnd)
    for k in range(70):  # rides du vent (bandes claires parallèles, légèrement courbes)
        x, y = rnd.uniform(-32, 32), rnd.uniform(y0 + 4, y1 - 4)
        for j in range(3):
            _strip(m, x + j * 0.4, y + j * 1.4, rnd.uniform(4, 9), 0.35, L.shade(H("f3d79a"), rnd.uniform(0.95, 1.05)), rnd.uniform(-0.25, 0.25), 0.04)
    for k in range(45):  # fissures d'érosion
        x, y = rnd.uniform(-32, 32), rnd.uniform(y0 + 4, y1 - 4)
        a = rnd.uniform(0, math.tau)
        for j in range(rnd.randint(2, 4)):
            a += rnd.uniform(-0.7, 0.7)
            l = rnd.uniform(1.2, 2.8)
            _strip(m, x, y, l, 0.16, H("9a6a3c"), a, 0.05)
            x, y = x + math.cos(a) * l, y + math.sin(a) * l
    for x, y in _edges(rnd, y0, y1, 40, 18, 35):  # dalles de grès brisées, à plat
        m.box((x, y, 0.08), (rnd.uniform(1.5, 3.2), rnd.uniform(1.2, 2.5), 0.16), L.shade(H("d9a66a"), rnd.uniform(0.85, 1.05)), rnd.uniform(0, 3))


def sol4(m, rnd, y0, y1):  # Marais : vase, pierres humides (le bois est la passerelle de cq8)
    for x, y in _along(rnd, y0, y1, 70):
        _patch(m, x, y, rnd.uniform(2.5, 6), L.shade(H("3b3122"), rnd.uniform(0.85, 1.1)), 0.03, 8, (1.4, 1), rnd.uniform(0, 3), rnd)
    for x, y in _along(rnd, y0, y1, 35):  # flaques de vase brillante
        _patch(m, x, y, rnd.uniform(1.2, 2.8), H("2a3326"), 0.05, 7, (1.5, 1), rnd.uniform(0, 3), rnd, L.mat_vc("VaseHumide", 0.08, 0, 0, 0.9, 1.0))
    for x, y in _edges(rnd, y0, y1, 60, 22, 37):
        _pebble(m, x, y, rnd.uniform(0.5, 1.1), L.shade(H("5d6457"), rnd.uniform(0.85, 1.1)), rnd.randint(0, 99))


def sol5(m, rnd, y0, y1):  # Glace : neige, givre, fissures gelées
    for x, y in _along(rnd, y0, y1, 70):
        _patch(m, x, y, rnd.uniform(3, 7), L.shade(H("f4f9ff"), rnd.uniform(0.97, 1.02)), 0.03, 9, (1.5, 1), rnd.uniform(0, 3), rnd)
    for x, y in _along(rnd, y0, y1, 50):  # plaques de givre bleuté
        _patch(m, x, y, rnd.uniform(1.5, 4), L.shade(H("bfe3f7"), rnd.uniform(0.95, 1.05)), 0.05, 6, (1.3, 1), rnd.uniform(0, 3), rnd)
    for k in range(55):  # fissures gelées ramifiées
        x, y = rnd.uniform(-32, 32), rnd.uniform(y0 + 4, y1 - 4)
        a = rnd.uniform(0, math.tau)
        for j in range(rnd.randint(3, 5)):
            a += rnd.uniform(-0.9, 0.9)
            l = rnd.uniform(1.0, 2.6)
            _strip(m, x, y, l, 0.14, H("6fb8e6"), a, 0.07)
            x, y = x + math.cos(a) * l, y + math.sin(a) * l


def sol6(m, rnd, y0, y1):  # Volcan : roche sombre, cendres, fissures
    # CQ V10 lot 2 : dalles plus CLAIRES que le chemin (les dalles sombres faisaient des « trous » et brouillaient la lecture)
    for x, y in _along(rnd, y0, y1, 60):  # dalles de basalte polygonales
        _patch(m, x, y, rnd.uniform(1.4, 2.6), L.shade(H("9a6a4c"), rnd.uniform(0.9, 1.1)), 0.04, 6, (1, 1), rnd.uniform(0, 1), rnd)
    for x, y in _along(rnd, y0, y1, 45):  # cendres claires
        _patch(m, x, y, rnd.uniform(3, 6), L.shade(H("a89a90"), rnd.uniform(0.92, 1.06)), 0.03, 9, (1.6, 1), rnd.uniform(0, 3), rnd)
    for k in range(40):  # fissures sombres (les fissures lumineuses restent hors du chemin)
        x, y = rnd.uniform(-32, 32), rnd.uniform(y0 + 4, y1 - 4)
        a = rnd.uniform(0, math.tau)
        for j in range(rnd.randint(2, 4)):
            a += rnd.uniform(-0.8, 0.8)
            l = rnd.uniform(1.2, 3)
            _strip(m, x, y, l, 0.14, H("3a2620"), a, 0.06)
            x, y = x + math.cos(a) * l, y + math.sin(a) * l


def sol7(m, rnd, y0, y1):  # Électrique : roche conductrice, motifs énergétiques
    for x, y in _along(rnd, y0, y1, 70):  # dalles hexagonales de roche conductrice
        _patch(m, x, y, rnd.uniform(1.8, 3.0), L.shade(H("454b78"), rnd.uniform(0.85, 1.12)), 0.04, 6, (1, 1), 0, rnd)
    glow = L.mat_emit("Circuit", H("7fe0ff"), 3.0)
    for k in range(int((y1 - y0) / 22)):  # circuits : lignes coudées fines (lueur douce, jamais de flash)
        x, y = rnd.uniform(-30, 30), y0 + 8 + k * 22 + rnd.uniform(-5, 5)
        a = rnd.choice((0, math.pi / 2, math.pi, -math.pi / 2))
        for j in range(rnd.randint(3, 6)):
            l = rnd.uniform(2.5, 6)
            nx, ny = x + math.cos(a) * l, y + math.sin(a) * l
            if abs(nx) > 33:
                a += math.pi
                continue
            _strip(m, (x + nx) / 2, (y + ny) / 2, l + 0.2, 0.18, H("7fe0ff"), a, 0.06, glow)
            x, y = nx, ny
            a += rnd.choice((math.pi / 2, -math.pi / 2))
        m.disc((x, y, 0.07), 0.45, H("bff2ff"), 8, glow)  # nœud du circuit


def sol8(m, rnd, y0, y1):  # Cristal : fragments minéraux, variations violettes
    # CQ V10 lot 2 : dalles plus claires que le chemin (les violets sombres faisaient des trous)
    for x, y in _along(rnd, y0, y1, 45):
        _patch(m, x, y, rnd.uniform(1.8, 4), L.shade(rnd.choice((H("cdbdf2"), H("d9c6f5"), H("c3c9f4"))), rnd.uniform(0.95, 1.04)), 0.03, 7, (1.4, 1), rnd.uniform(0, 3), rnd)
    cols = [H("ff9cf0"), H("9cefff"), H("d4b4ff"), H("ffffff")]
    for x, y in _along(rnd, y0, y1, 160):  # éclats couchés à plat (facettes)
        m.shard((x, y, 0.02), (x + rnd.uniform(-0.9, 0.9), y + rnd.uniform(-0.9, 0.9), 0.22), rnd.uniform(0.15, 0.3), rnd.choice(cols), 4)


def sol9(m, rnd, y0, y1):  # Céleste : pavage blanc, dorures, motifs anciens
    gold = L.mat_vc("Or", 0.25, 0, 0.9)
    y = y0 + 3
    row = 0
    while y < y1 - 3:  # dalles en quinconce (joints dorés lus de loin)
        off = 3.5 if row % 2 else 0
        x = -32 + off
        while x < 32:
            w = rnd.uniform(6.0, 7.5)
            m.box((x + w / 2, y + 2.6, 0.04), (w - 0.35, 5.0, 0.08), L.shade(H("fbf7ee"), rnd.uniform(0.94, 1.02)), 0)
            x += w
        y += 5.4
        row += 1
    for k in range(int((y1 - y0) / 40)):  # rosaces solaires incrustées au centre du chemin
        cy = y0 + 20 + k * 40
        m.torus((0, cy, 0.1), 6, 0.25, H("ffcf4a"), 32, 4, gold)
        m.torus((0, cy, 0.1), 3.5, 0.18, H("ffd96a"), 24, 4, gold)
        for j in range(8):
            a = j / 8 * math.tau
            _strip(m, math.cos(a) * 4.8, cy + math.sin(a) * 4.8, 2.0, 0.22, H("ffcf4a"), a, 0.1, gold)
    for s in (-1, 1):  # liserés dorés des bords
        _strip(m, s * 33, (y0 + y1) / 2, 0.35, y1 - y0 - 6, H("ffcf4a"), 0, 0.09, gold)


SOLS = {1: sol1, 2: sol2, 3: sol3, 4: sol4, 5: sol5, 6: sol6, 7: sol7, 8: sol8, 9: sol9}


def sol_chemin(i, c):
    if i not in SOLS:
        return
    B = _B()
    y0, y1 = B.biome_y(i)
    m = L.Mesh()
    SOLS[i](m, random.Random(i * 4243), y0, y1)
    m.obj(f"SolChemin{i}", c=c)


# ------------------------------------------------------------------ retouches par biome
def basalt_organs(m, rnd, h=12):
    """CQ V10 lot 2 : orgues basaltiques (colonnes hexagonales serrées, sommets plus clairs)."""
    for k in range(rnd.randint(8, 13)):
        a, r = rnd.uniform(0, math.tau), rnd.uniform(0, 3.2)
        p = (math.cos(a) * r, math.sin(a) * r, 0)
        hh = h * rnd.uniform(0.45, 1.0) * (1.15 - r / 5)
        m.cyl(p, (p[0], p[1], hh), 1.05, 1.0, L.shade(H("4a3a34"), rnd.uniform(0.85, 1.15)), 6)
        m.cyl((p[0], p[1], hh), (p[0], p[1], hh + 0.25), 1.0, 0.9, L.shade(H("7a5a48"), rnd.uniform(0.9, 1.1)), 6)


def strata_rock(m, rnd, r=6):
    """CQ V10 lot 2 : roche en strates (couches ocre, brun, rouille)."""
    cols = [H("6b4a3a"), H("4a3630"), H("8a5a3a"), H("5e3e30")]
    z = 0.0
    for k in range(rnd.randint(3, 5)):
        hh = r * rnd.uniform(0.25, 0.4)
        rr = r * (1 - k * 0.14) * rnd.uniform(0.9, 1.05)
        m.ico((rnd.uniform(-0.6, 0.6), rnd.uniform(-0.6, 0.6), z + hh / 2), rr, cols[k % 4], 1, (1.25, 1.0, hh / rr), 0.18, rnd.randint(0, 99))
        z += hh * 0.8


def fix6(i, c):
    """Volcan : formations rocheuses variées hors du chemin (orgues basaltiques, roches en strates)."""
    import cq8
    B = _B()
    B.tpl("orgues_basalte", basalt_organs)
    B.tpl("orgues_basalte_g", basalt_organs, h=20)
    B.tpl("roc_strates", strata_rock)
    B.tpl("roc_strates_g", strata_rock, r=10)
    rnd = random.Random(6 * 977)
    hors = lambda x, y: not B.in_emblem(i, x, y, 10)
    for x, y in cq8.spots(rnd, i, 9, 48, 100, cond=hors):
        B.place(rnd.choice(["orgues_basalte", "orgues_basalte_g"]), x, y, s=rnd.uniform(0.8, 1.2), rnd=rnd, c=c)
    for x, y in cq8.spots(rnd, i, 8, 50, 100, cond=hors):
        B.place(rnd.choice(["roc_strates", "roc_strates_g"]), x, y, s=rnd.uniform(0.8, 1.2), rnd=rnd, c=c)


def fix9(i, c):
    """Céleste : palais plus grand (×1,3) et plus majestueux : quatre flèches élancées à pointe dorée autour de lui."""
    import bpy
    gold = L.mat_vc("Or", 0.25, 0, 0.9)
    for o in list(bpy.data.objects):
        if o.name.startswith("PalaisSolaire") and o.parent is None:
            o.scale = (1.3, 1.3, 1.3)
            m = L.Mesh()
            for k in range(4):
                a = math.pi / 4 + k * math.pi / 2
                x, y = math.cos(a) * 36, math.sin(a) * 36
                m.cyl((x, y, 0), (x, y, 46), 2.6, 2.0, H("fbf7ee"), 12)
                for z in (14, 30):
                    m.torus((x, y, z), 2.5, 0.25, H("ffcf4a"), 16, 4, gold)
                m.cyl((x, y, 46), (x, y, 60), 2.4, 0.15, H("ffd96a"), 12, gold)
            t = m.obj("FlechesPalais", c=c)
            t.location = o.location.copy()


FIX = {6: fix6, 9: fix9}


def dress(i, c):
    sol_chemin(i, c)


def post(i, c):
    """Appelé après la structure emblématique (biomes9.build_biome)."""
    if i in FIX:
        FIX[i](i, c)
