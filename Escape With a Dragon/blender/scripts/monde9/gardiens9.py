# -*- coding: utf-8 -*-
"""Phase 9 V2 : 12 gardiens exclusifs, procéduraux et à facettes (aucune génération payante).

Chaque gardien = squelette paramétrique (torse, cou, tête, pattes, ailes, queue) + attributs propres
(bois, coiffe, têtes multiples, tentacules, halo, anneaux...). Face vers -Y. Poses : repos, rugissement, sommeil.
Les silhouettes sont volontairement différentes des dragons ordinaires (taille 2 à 3 fois supérieure, attributs uniques).
"""
import math, random
from mathutils import Vector as V, Matrix
import lib9 as L
import archi9 as A

H = L.hexc

def _rot_to(d):
    """Matrice qui envoie -Y local sur la direction d (sans roulis)."""
    d = V(d).normalized()
    return (-d).to_track_quat("Y", "Z").to_matrix().to_4x4()

def blob_chain(m, pts, radii, col, sq=(1.0, 1.0, 1.0), mat=None, n=8):
    for k, (a, b) in enumerate(zip(pts, pts[1:])):
        m.cyl(a, b, radii[k], radii[k + 1], col, n, mat)
    for k, p in enumerate(pts):
        m.ico(p, radii[k] * 1.02, col, 1, sq, 0.05, k, mat)

def head(G, pose):
    """Tête à l'origine, museau vers -Y."""
    m = L.Mesh()
    s = G["head"]
    c, belly, acc, glow = G["c"], G["belly"], G["acc"], G["glow"]
    gm = L.mat_emit("Yeux" + G["id"], glow, 12)
    m.ico((0, 0, 0), 1.0 * s, c, 1, (1.0, 1.15, 0.85), 0.05, 1)  # crâne
    m.ico((0, -1.3 * s, -0.15 * s), 0.7 * s, c, 1, (0.85, 1.4, 0.6), 0.05, 2)  # museau
    jaw = 0.55 if pose == "rugissement" else 0.05
    jm = L.Mesh()
    jm.ico((0, -1.1 * s, 0), 0.6 * s, belly, 1, (0.8, 1.5, 0.35), 0.05, 3)
    for k in range(4):
        for sd in (-1, 1):
            jm.shard((sd * 0.35 * s, -1.4 * s - k * 0.3 * s, 0.1 * s), (sd * 0.35 * s, -1.4 * s - k * 0.3 * s, 0.45 * s), 0.08 * s, H("fff8e8"), 4)
    A._merge(m, jm, Matrix.Translation((0, 0.2 * s, -0.45 * s)) @ Matrix.Rotation(jaw, 4, "X"))
    for sd in (-1, 1):
        m.ico((sd * 0.62 * s, -0.55 * s, 0.25 * s), 0.17 * s, glow, 1, (1, 0.7, 0.6), 0, 4, gm)
        m.box((sd * 0.6 * s, -0.5 * s, 0.45 * s), (0.5 * s, 0.6 * s, 0.12 * s), L.shade(c, 0.7), 0, None, (0.0, -sd * 0.3))  # arcade
    if pose == "rugissement":
        m.ico((0, -1.25 * s, -0.4 * s), 0.35 * s, glow, 1, (1, 1, 0.6), 0, 5, L.mat_emit("Gueule" + G["id"], glow, 8))
    for f in G.get("head_fx", []):
        f(m, s, G)
    return m

def wing(G, spread):
    """Aile droite à l'origine (épaule), s'étend vers +X."""
    m = L.Mesh()
    s = G["wing"]
    kind = G.get("wing_kind", "membrane")
    c, mem, acc = G["c"], G["mem"], G["acc"]
    up = 0.35 + 0.65 * spread
    elbow = V((5 * s * (0.4 + 0.6 * spread), 1.5 * s, 3 * s * up))
    wrist = elbow + V((5 * s * (0.3 + 0.7 * spread), 2.5 * s, 2 * s * up))
    blob_chain(m, [V((0, 0, 0)), elbow, wrist], [0.55 * s, 0.4 * s, 0.3 * s], c)
    tips = []
    for k in range(4):
        a = -0.5 + k * 0.55
        tip = wrist + V((math.cos(a) * 7 * s * (0.4 + 0.6 * spread), 3.5 * s + k * 1.8 * s, math.sin(a) * 4 * s - 2 * s - k * 1.2 * s))
        tips.append(tip)
        if kind == "membrane":
            m.cyl(wrist, tip, 0.22 * s, 0.08 * s, c, 5)
    root_back = V((0, 9 * s, -0.5 * s))
    if kind == "membrane":
        mm = L.mat_vc("Membrane" + G["id"], 0.6, 0.15, 0, 0.3)
        ring = [V((0, 0, 0)), elbow, wrist] + tips + [root_back]
        A.poly(m, [V((0, 0, 0)), elbow, wrist, tips[0]], mem, mm)
        for a, b in zip(tips, tips[1:]):
            A.poly(m, [wrist, a, b], L.shade(mem, 0.92), mm)
        A.poly(m, [wrist, tips[-1], root_back, V((0, 0, 0))], mem, mm)
    elif kind == "plumes":
        for k in range(14):
            t = k / 13
            base = V((0, 0, 0)).lerp(wrist, t) if t < 0.6 else wrist.lerp(tips[1], (t - 0.6) / 0.4)
            ln = (5 + 4 * math.sin(t * math.pi)) * s
            m.box(base + V((0, ln / 2, -0.3 * s)), (1.2 * s, ln, 0.18 * s), L.shade(mem, 0.9 + 0.2 * (k % 2)), 0, None, (0.15, 0))
            m.box(base + V((0.4 * s, ln * 0.35, -0.1 * s)), (0.9 * s, ln * 0.7, 0.16 * s), acc, 0, None, (0.15, 0))
    elif kind == "cristal":
        gm = L.mat_emit("AileCr" + G["id"], G["glow"], 3, 0.8)
        for k, tip in enumerate(tips):
            m.shard(wrist, tip, 1.1 * s, mem, 5, gm)
            m.shard(elbow, elbow.lerp(tip, 0.7), 0.8 * s, mem, 5, gm)
    elif kind == "energie":
        gm = L.mat_emit("AileEn" + G["id"], G["glow"], 5, 0.55)
        for k, tip in enumerate(tips):
            m.cyl(wrist, tip, 0.18 * s, 0.05 * s, G["glow"], 5, L.mat_emit("AileEnB" + G["id"], G["glow"], 10))
        A.poly(m, [V((0, 0, 0)), elbow, wrist, tips[0]], G["glow"], gm)
        for a, b in zip(tips, tips[1:]):
            A.poly(m, [wrist, a, b], G["glow"], gm)
    return m

def build(G, pose="repos"):
    """Construit le gardien G ; renvoie le Mesh (origine au sol, sous le torse)."""
    m = L.Mesh()
    s = G["size"]
    c, belly, acc, glow = G["c"], G["belly"], G["acc"], G["glow"]
    rnd = random.Random(G["seed"])
    sleep = pose == "sommeil"
    roar = pose == "rugissement"
    legs = G.get("legs", 4)
    leg_h = (0 if sleep else G.get("leg_h", 5.0)) * s
    br = G.get("body_r", 3.4) * s
    blen = G.get("body_len", 9.0) * s
    H0 = leg_h + br * 0.9
    if legs == 0:
        H0 = br + (0.5 if sleep else 6.0) * s
    chest = V((0, -blen / 2, H0 + (0.6 * s if roar else 0)))
    hips = V((0, blen / 2, H0 - (0.4 * s if roar else 0)))
    # torse et ventre
    spine = [chest.lerp(hips, t) for t in (0, 0.33, 0.66, 1.0)]
    blob_chain(m, spine, [br * 1.0, br * 1.08, br * 1.0, br * 0.85], c, (1.0, 1.0, 0.92))
    for p in spine[:3]:
        m.ico(p + V((0, 0, -br * 0.35)), br * 0.85, belly, 1, (0.9, 1.1, 0.75), 0.04)
    # cou et tête
    nl = G.get("neck", 6.0) * s
    heads = G.get("heads", 1)
    for hk in range(heads):
        side = (hk - (heads - 1) / 2) * 2.4 * s
        if sleep:
            pts = [chest, chest + V((side * 0.6, -nl * 0.4, -H0 * 0.3)), chest + V((side * 1.2, -nl * 0.8, -H0 * 0.55)), V((side * 1.6, chest.y - nl * 1.15, G["head"] * 0.7))]
            hdir = V((0.15 * side, -1, -0.15))
        else:
            lift = 1.0 if roar else 0.65
            pts = [chest + V((0, -br * 0.2, br * 0.3)), chest + V((side * 0.5, -nl * 0.35, nl * 0.45 * lift)), chest + V((side * 1.0, -nl * 0.55, nl * 0.85 * lift)), chest + V((side * 1.3, -nl * 0.75 - (0 if roar else 0.8 * s), nl * 1.15 * lift))]
            hdir = V((0.1 * side, -1, 0.55 if roar else -0.1))
        rr = G.get("neck_r", 1.6) * s
        blob_chain(m, pts, [br * 0.7, rr * 1.2, rr, rr * 0.9], c)
        for k in range(len(pts) - 1):  # crête dorsale
            p = pts[k].lerp(pts[k + 1], 0.5)
            m.shard(p + V((0, 0, rr * 0.7)), p + V((0, 0.6 * s, rr * 0.7 + 1.4 * s)), 0.35 * s, acc, 4)
        hm = head(G, "repos" if sleep else pose)
        A._merge(m, hm, Matrix.Translation(pts[-1] + V((0, -0.4 * s, 0.4 * s))) @ _rot_to(hdir))
    # pattes
    if legs:
        for (y, k) in ((chest.y + 1.0 * s, 0), (hips.y - 1.0 * s, 1)) if legs == 4 else ((chest.y + 1.0 * s, 0),):
            for sd in (-1, 1):
                top = V((sd * br * 0.75, y, H0 - br * 0.2))
                if sleep:
                    knee = V((sd * (br + 1.0 * s), y - 2.0 * s, 1.2 * s))
                    foot = V((sd * (br + 0.8 * s), y - 4.5 * s, 0.6 * s))
                else:
                    stride = (0.8 if k == 0 else -0.6) * s * (1.5 if roar and k == 0 else 1)
                    knee = V((sd * (br * 0.9), y - stride, leg_h * 0.5 + 0.4 * s))
                    foot = V((sd * (br * 0.95), y - stride * 1.4, 0.7 * s))
                lr = G.get("leg_r", 1.3) * s
                blob_chain(m, [top, knee, foot], [lr * 1.3, lr, lr * 0.9], c)
                m.ico(foot + V((0, -0.4 * s, -0.2 * s)), lr * 1.15, L.shade(c, 0.85), 1, (1.1, 1.3, 0.6))
                for q in range(3):
                    cx = foot + V(((q - 1) * 0.5 * s, -lr * 1.3, -0.4 * s))
                    m.shard(cx, cx + V((0, -0.9 * s, -0.3 * s)), 0.18 * s, H("f4ecd8"), 4)
    # queue
    tl = G.get("tail", 12.0) * s
    tp = [hips]
    for q in range(1, 7):
        t = q / 6
        if sleep:
            a = t * math.pi * 1.2
            tp.append(hips + V((math.sin(a) * tl * 0.45, math.cos(a) * tl * 0.2 + tl * 0.1 * t, -(H0 - 0.8 * s) * min(1, t * 2))))
        else:
            tp.append(hips + V((math.sin(t * 2.4) * tl * 0.12, t * tl, -H0 * 0.7 * t + math.sin(t * 3) * 1.2 * s)))
    blob_chain(m, tp, [br * 0.8 * (1 - q / 7.5) + 0.25 * s for q in range(7)], c)
    for f in G.get("tail_fx", []):
        f(m, tp, s, G, rnd)
    # crête dorsale / plaques
    for q, p in enumerate(spine + tp[1:4]):
        hh = G.get("spikes", 1.8) * s * (1.2 - 0.12 * q)
        m.shard(p + V((0, 0, br * 0.85 - (0.3 * q if q > 3 else 0) * s)), p + V((0, 0.8 * s, br * 0.85 + hh)), 0.6 * s, acc, 4, G.get("spike_mat"))
    # ailes
    if G.get("wing_kind"):
        spread = 0.15 if sleep else (1.0 if roar else 0.55)
        pairs = G.get("wing_pairs", 1)
        for wp in range(pairs):
            root = chest + V((0, 1.2 * s + wp * 2.4 * s, br * 0.75 - wp * 0.6 * s))
            for sd in (-1, 1):
                rot = Matrix.Rotation(-0.25 * wp, 4, "Y") if sd > 0 else Matrix.Rotation(0.25 * wp, 4, "Y")
                M = Matrix.Translation(root + V((sd * br * 0.5, 0, 0))) @ rot @ Matrix.Diagonal((sd, 1, 1, 1))
                A._merge(m, wing(G, spread * (1 - 0.12 * wp)), M)
    for f in G.get("body_fx", []):
        f(m, chest, hips, br, s, G, rnd, pose)
    return m

# ---------------- attributs propres ----------------
def fx_antlers(m, s, G):  # bois fleuris (Seigneur des Saisons)
    for sd in (-1, 1):
        base = V((sd * 0.5 * s, 0.2 * s, 0.7 * s))
        pts = [base, base + V((sd * 0.8 * s, 0.4 * s, 1.4 * s)), base + V((sd * 1.8 * s, 0.9 * s, 2.6 * s)), base + V((sd * 2.2 * s, 0.6 * s, 3.8 * s))]
        m.tube(pts, 0.16 * s, H("8a6a4a"), 5)
        for k in (1, 2):
            tip = pts[k] + V((sd * 0.9 * s, -0.6 * s, 0.9 * s))
            m.cyl(pts[k], tip, 0.12 * s, 0.06 * s, H("8a6a4a"), 5)
            m.ico(tip, 0.32 * s, H("ffb3e0"), 1, mat=L.mat_emit("Fleur", H("ffb3e0"), 1.5))
        m.ico(pts[-1], 0.4 * s, H("ffe27a"), 1, mat=L.mat_emit("FleurOr", H("ffe27a"), 2))

def fx_horns(col, n=2, length=2.6, curl=0.8):
    def f(m, s, G):
        for sd in (-1, 1):
            for k in range(n):
                base = V((sd * (0.45 + 0.2 * k) * s, (0.4 + 0.3 * k) * s, 0.6 * s))
                mid = base + V((sd * 0.5 * s, length * 0.5 * s, length * 0.5 * s))
                tip = mid + V((sd * curl * s, length * 0.5 * s, -0.2 * s * k))
                m.cyl(base, mid, 0.32 * s, 0.2 * s, col, 6)
                m.cyl(mid, tip, 0.2 * s, 0.03 * s, col, 6)
    return f

def fx_crown(col, glow=None, n=7, h=1.6):
    def f(m, s, G):
        for k in range(n):
            a = math.pi * (0.15 + 0.7 * k / (n - 1))
            base = V((math.cos(a) * 0.9 * s, 0.25 * s, 0.55 * s + math.sin(a) * 0.15 * s))
            m.shard(base, base + V((math.cos(a) * 0.5 * s, 0.4 * s, (h + 0.5 * (k % 2)) * s)), 0.22 * s, col, 5,
                    L.mat_emit("Couronne" + G["id"], glow, 6) if glow else None)
    return f

def fx_nemes(m, s, G):  # coiffe dorée du sphinx
    gold = L.mat_vc("OrSph", 0.25, 0, 0.9)
    for sd in (-1, 1):
        m.box((sd * 1.0 * s, 0.4 * s, -0.4 * s), (0.25 * s, 1.6 * s, 2.4 * s), H("ffcf4a"), 0, gold, (0, sd * 0.15))
        for k in range(4):
            m.box((sd * 1.06 * s, 0.4 * s, 0.4 * s - k * 0.55 * s), (0.27 * s, 1.62 * s, 0.18 * s), H("2a5ac8"), 0, None, (0, sd * 0.15))
    m.box((0, 0.35 * s, 0.95 * s), (2.0 * s, 1.6 * s, 0.25 * s), H("ffcf4a"), 0, gold)
    m.shard((0, -0.4 * s, 0.9 * s), (0, -0.7 * s, 1.8 * s), 0.25 * s, H("ffcf4a"), 4, gold)  # uræus

def fx_halo(col, r=2.2):
    def f(m, s, G):
        m.torus((0, 0.6 * s, 2.2 * s), r * s, 0.12 * s, col, 32, 4, L.mat_emit("Halo" + G["id"], col, 10), rot=Matrix.Rotation(1.25, 3, "X"))
    return f

def fx_tail_blade(col, mat=None):
    def f(m, tp, s, G, rnd):
        m.shard(tp[-1], tp[-1] + (tp[-1] - tp[-2]).normalized() * 3 * s, 1.0 * s, col, 4, mat)
        m.box(tp[-1], (2.6 * s, 1.2 * s, 0.2 * s), col, 0, mat)
    return f

def fx_tail_leaves(m, tp, s, G, rnd):
    for p in tp[2:]:
        for k in range(3):
            m.ico(p + V((rnd.uniform(-1, 1) * s, rnd.uniform(-1, 1) * s, 0.8 * s)), 0.6 * s, rnd.choice((H("6fd04a"), H("ffb3e0"), H("ffe27a"))), 0)

def fx_flowers_back(m, chest, hips, br, s, G, rnd, pose):
    for q in range(26):
        p = chest.lerp(hips, rnd.random()) + V((rnd.uniform(-br, br) * 0.7, 0, br * 0.9))
        m.ico(p, rnd.uniform(0.35, 0.6) * s, rnd.choice((H("ffb3e0"), H("ffffff"), H("ffe27a"), H("6fd04a"))), 0)
    for q in range(6):  # pétales en suspension
        m.box(chest + V((rnd.uniform(-12, 12) * s, rnd.uniform(-10, 14) * s, rnd.uniform(2, 12) * s)), (0.5 * s, 0.3 * s, 0.05 * s), H("ffb3e0"), rnd.uniform(0, 3), L.mat_emit("Petale", H("ffb3e0"), 1.5))

def fx_bark_tree(m, chest, hips, br, s, G, rnd, pose):  # Roi des Ronces : arbre sur le dos, ronces
    top = chest.lerp(hips, 0.55) + V((0, 0, br * 0.9))
    m.cyl(top, top + V((0, 0, 6 * s)), 0.9 * s, 0.6 * s, H("5a3a24"), 7)
    for k in range(7):
        a = k / 7 * math.tau
        m.ico(top + V((math.cos(a) * 2.2 * s, math.sin(a) * 2.2 * s, 6.5 * s + (k % 2) * s)), 2.0 * s, H("2f7a2a"), 1, (1, 1, 0.8))
    for k in range(3):
        m.ico(top + V((0, 0, 8.5 * s)), 2.4 * s, H("3a8a2f"), 1, (1, 1, 0.8), 0.1, k)
    for q in range(30):
        p = chest.lerp(hips, rnd.random()) + V((rnd.uniform(-1, 1) * br, 0, rnd.uniform(0, 0.9) * br))
        d = (p - chest.lerp(hips, 0.5)).normalized()
        m.shard(p, p + d * 1.4 * s, 0.15 * s, H("3a2a1a"), 4)
    for q in range(10):
        p = chest.lerp(hips, rnd.random()) + V((rnd.choice((-1, 1)) * br * 0.9, 0, rnd.uniform(-0.2, 0.6) * br))
        m.ico(p, 0.3 * s, H("9cff6a"), 0, mat=L.mat_emit("Spore", H("9cff6a"), 5))

def fx_mushrooms(m, chest, hips, br, s, G, rnd, pose):  # Hydre : champignons et vase
    for q in range(12):
        p = chest.lerp(hips, rnd.random()) + V((rnd.uniform(-0.8, 0.8) * br, 0, br * 0.85))
        m.cyl(p, p + V((0, 0, 0.9 * s)), 0.15 * s, 0.12 * s, H("e8e0c8"), 5)
        m.ico(p + V((0, 0, 1.0 * s)), 0.5 * s, H("b6ff5a"), 1, (1, 1, 0.45), mat=L.mat_emit("Champi", H("b6ff5a"), 3))
    for q in range(8):
        p = chest.lerp(hips, rnd.random()) + V((rnd.choice((-1, 1)) * br, 0, -br * 0.2))
        m.cyl(p, p + V((0, 0, -br * 0.8)), 0.25 * s, 0.05 * s, H("5a6a2a"), 4)

def fx_ice(m, chest, hips, br, s, G, rnd, pose):
    gm = L.mat_vc("GlaceG", 0.05, 0.3, 0, 0.8, 1.0)
    for q in range(16):
        p = chest.lerp(hips, rnd.random()) + V((rnd.uniform(-1, 1) * br * 0.8, 0, br * 0.6))
        m.shard(p, p + V((rnd.uniform(-1, 1) * s, rnd.uniform(-1, 1) * s, rnd.uniform(2, 4) * s)), 0.5 * s, H("cfefff"), 5, gm)
    for q in range(20):
        m.ico(chest + V((rnd.uniform(-14, 14) * s, rnd.uniform(-12, 14) * s, rnd.uniform(0, 14) * s)), 0.15 * s, H("ffffff"), 0, mat=L.mat_emit("Givre", H("dff8ff"), 6))

def fx_magma(m, chest, hips, br, s, G, rnd, pose):
    lava = L.mat_emit("LaveG", H("ff6a1a"), 14)
    for q in range(40):  # fissures de lave entre les plaques
        p = chest.lerp(hips, rnd.random()) + V((rnd.choice((-1, 1)) * br * rnd.uniform(0.85, 1.05), 0, rnd.uniform(-0.5, 0.9) * br))
        m.box(p, (0.5 * s, rnd.uniform(2, 4) * s, 0.45 * s), H("ff8a2a"), rnd.uniform(-0.6, 0.6), lava, (rnd.uniform(-0.5, 0.5), 0))
    m.ico(chest + V((0, -br * 0.6, -br * 0.1)), br * 0.5, H("ff8a2a"), 1, (1, 0.6, 1), mat=lava)  # cœur de magma
    for q in range(10):  # plaques rocheuses
        p = chest.lerp(hips, rnd.random()) + V((rnd.uniform(-1, 1) * br * 0.7, 0, br * 0.75))
        m.ico(p, rnd.uniform(1.2, 2.0) * s, H("2a2224"), 0, (1.2, 1.2, 0.5), 0.15, q)
    for q in range(18):  # braises
        m.ico(chest + V((rnd.uniform(-10, 10) * s, rnd.uniform(-8, 14) * s, rnd.uniform(2, 16) * s)), 0.15 * s, H("ffb040"), 0, mat=L.mat_emit("BraiseG", H("ffb040"), 10))

def fx_lightning(m, chest, hips, br, s, G, rnd, pose):
    gm = L.mat_emit("EclairG", H("dff4ff"), 14)
    for q in range(5):
        p = chest + V((rnd.uniform(-6, 6) * s, rnd.uniform(-4, 10) * s, rnd.uniform(2, 8) * s))
        prev = p
        for k in range(6):
            nx = prev + V((rnd.uniform(-1.5, 1.5) * s, rnd.uniform(-1.5, 1.5) * s, rnd.uniform(-1.8, 0.4) * s))
            m.cyl(prev, nx, 0.12 * s, 0.12 * s, H("dff4ff"), 4, gm)
            prev = nx
    for q in range(8):  # ailerons électriques
        p = chest.lerp(hips, q / 7) + V((0, 0, br * 0.9))
        m.shard(p, p + V((0, 1.0 * s, 2.2 * s)), 0.5 * s, H("6ad0ff"), 4, L.mat_emit("Aileron", H("6ad0ff"), 6))

def fx_crystal_body(m, chest, hips, br, s, G, rnd, pose):
    gm = L.mat_emit("CristalCorps", H("ff7ae6"), 4, 0.9)
    for q in range(28):
        p = chest.lerp(hips, rnd.random()) + V((rnd.uniform(-1, 1) * br * 0.9, 0, rnd.uniform(0, 1) * br * 0.9))
        d = (p - chest.lerp(hips, 0.5) + V((0, 0, br))).normalized()
        m.shard(p, p + d * rnd.uniform(2, 4.5) * s, rnd.uniform(0.4, 0.8) * s, rnd.choice((H("ff9ae6"), H("c99bff"), H("8fe6ff"))), 5, gm)

def fx_sun(m, chest, hips, br, s, G, rnd, pose):
    gm = L.mat_emit("RayonSol", H("fff2b0"), 6, 0.7)
    c0 = chest + V((0, 3 * s, br + 6 * s))
    for k in range(16):
        a = k / 16 * math.tau
        m.shard(c0 + V((math.cos(a) * 4 * s, 0, math.sin(a) * 4 * s)), c0 + V((math.cos(a) * 7.5 * s, 0, math.sin(a) * 7.5 * s)), 0.35 * s, H("fff2b0"), 4, gm)
    m.torus(c0, 4 * s, 0.2 * s, H("ffe27a"), 40, 4, L.mat_emit("DisqueSol", H("ffe27a"), 8), rot=Matrix.Rotation(math.pi / 2, 3, "X"))

def fx_tentacles(m, chest, hips, br, s, G, rnd, pose):
    gm = L.mat_emit("OeilCor", H("ff3ad8"), 10)
    for q in range(8):
        a = q / 8 * math.tau
        base = chest.lerp(hips, 0.6) + V((math.cos(a) * br * 0.8, 0, math.sin(a) * br * 0.6 + br * 0.2))
        pts = [base]
        for k in range(1, 6):
            pts.append(pts[-1] + V((math.cos(a) * 1.6 * s, 0.8 * s + math.sin(k + q) * 0.8 * s, (1.2 if math.sin(a) > -0.3 else -0.6) * s + math.cos(k * 1.3 + q) * 0.8 * s)))
        m.tube(pts, 0.6 * s, H("4a1a5a"), 6)
        for p in pts[1::2]:
            m.ico(p, 0.25 * s, H("ff3ad8"), 0, mat=gm)
    for q in range(6):  # yeux multiples sur le flanc
        p = chest.lerp(hips, rnd.random() * 0.6) + V((rnd.choice((-1, 1)) * br * 0.95, 0, rnd.uniform(0, 0.6) * br))
        m.ico(p, 0.45 * s, H("ff3ad8"), 1, mat=gm)

def fx_void(m, chest, hips, br, s, G, rnd, pose):
    c0 = chest.lerp(hips, 0.3) + V((0, 0, 0))
    m.ico(c0 + V((0, -br * 0.9, 0)), br * 0.45, H("000000"), 2, mat=L.mat_vc("Vide", 1.0, 0, 0, 0))
    m.torus(c0 + V((0, -br * 0.9, 0)), br * 0.6, 0.15 * s, H("c050ff"), 32, 4, L.mat_emit("BordVide", H("c050ff"), 12), rot=Matrix.Rotation(math.pi / 2, 3, "X"))
    for q in range(3):
        m.torus(chest.lerp(hips, 0.5) + V((0, 0, br * 0.4)), br * (2.4 + q * 0.7), 0.12 * s, H("9a5cff"), 48, 4, L.mat_emit("AnneauVide%d" % q, H("9a5cff"), 7), rot=Matrix.Rotation(0.4 * (q - 1), 3, "Y") @ Matrix.Rotation(0.3, 3, "X"))
    for q in range(16):
        p = chest + V((rnd.uniform(-14, 14) * s, rnd.uniform(-8, 16) * s, rnd.uniform(0, 14) * s))
        m.ico(p, rnd.uniform(0.4, 1.0) * s, H("1a1030"), 0, (1, 1, 0.6), 0.3, q)
    for q in range(30):
        p = chest.lerp(hips, rnd.random()) + V((rnd.uniform(-1, 1) * br, 0, rnd.uniform(-0.5, 1) * br))
        m.ico(p, 0.12 * s, H("ffffff"), 0, mat=L.mat_emit("EtoileCorps", H("e8d8ff"), 12))

def fx_primordial(m, chest, hips, br, s, G, rnd, pose):
    cols = [H("ff7ae6"), H("7fe7ff"), H("ffe27a"), H("8aff9a")]
    for q in range(3):
        m.torus(chest.lerp(hips, 0.4) + V((0, 0, br * 0.3)), br * (1.8 + q * 0.5), 0.16 * s, cols[q], 48, 4, L.mat_emit("RunePrim%d" % q, cols[q], 8), rot=Matrix.Rotation(math.pi / 2 - 0.2 * q, 3, "X"))
    for q in range(14):
        p = chest.lerp(hips, q / 13) + V((0, 0, br * 0.9))
        m.shard(p, p + V((0, 0.6 * s, 3.2 * s - abs(q - 6) * 0.2 * s)), 0.5 * s, cols[q % 4], 5, L.mat_emit("PicPrim%d" % (q % 4), cols[q % 4], 5))

GOLD = None
def _defs():
    sp = lambda col: L.mat_emit("Pic" + str(col), col, 4)
    return {
        1: dict(id="G1", nom="Seigneur des Saisons", size=1.6, c=H("7fc96a"), belly=H("f4e8c8"), acc=H("ffb3e0"), glow=H("ffe27a"), mem=H("ffd0ea"),
                head=1.5, neck=6.5, wing=0, wing_kind=None, legs=4, leg_h=6.5, body_len=9, tail=11, spikes=0.6, seed=1,
                head_fx=[fx_antlers], tail_fx=[fx_tail_leaves], body_fx=[fx_flowers_back]),
        2: dict(id="G2", nom="Roi des Ronces", size=1.9, c=H("7a6440"), belly=H("a89a6a"), acc=H("2f6a2a"), glow=H("9cff6a"), mem=H("3a5a2a"),
                head=1.7, neck=4.0, neck_r=2.0, wing=0, wing_kind=None, legs=4, leg_h=4.5, leg_r=1.8, body_r=4.2, body_len=10, tail=8, spikes=1.2, seed=2,
                head_fx=[fx_horns(H("3a2a1a"), 3, 3.2, 1.2)], body_fx=[fx_bark_tree]),
        3: dict(id="G3", nom="Sphinx draconique", size=1.7, c=H("e8b86a"), belly=H("f6dcaa"), acc=H("ffcf4a"), glow=H("4ab8ff"), mem=H("ffe6a8"),
                head=1.6, neck=4.0, wing=1.2, wing_kind="plumes", legs=4, leg_h=5.5, body_len=9.5, tail=9, spikes=0.5, seed=3,
                head_fx=[fx_nemes], tail_fx=[fx_tail_blade(H("ffcf4a"), L.mat_vc("OrSph", 0.25, 0, 0.9))]),
        4: dict(id="G4", nom="Hydre des tourbières", size=1.6, c=H("5f8a4a"), belly=H("c0d090"), acc=H("2a3a2a"), glow=H("b6ff5a"), mem=H("5a6a4a"),
                head=1.3, neck=7.5, neck_r=1.2, heads=3, wing=0, wing_kind=None, legs=4, leg_h=3.5, body_r=3.8, body_len=10, tail=13, spikes=1.0, seed=4,
                head_fx=[fx_horns(H("d8d0b0"), 1, 1.6, 0.4)], body_fx=[fx_mushrooms]),
        5: dict(id="G5", nom="Cryodrake souverain", size=1.6, c=H("8ec8ee"), belly=H("e8f6ff"), acc=H("cfefff"), glow=H("8ff0ff"), mem=H("bfe8ff"),
                head=1.4, neck=7.0, wing=1.5, wing_kind="membrane", legs=4, leg_h=5.5, body_len=9, tail=14, spikes=2.0, seed=5,
                head_fx=[fx_crown(H("cfefff"), H("8ff0ff"), 7, 2.0)], tail_fx=[fx_tail_blade(H("cfefff"), L.mat_vc("GlaceG", 0.05, 0.3, 0, 0.8, 1.0))], body_fx=[fx_ice]),
        6: dict(id="G6", nom="Titan de magma", size=2.0, c=H("4a3a36"), belly=H("6a4434"), acc=H("1a1414"), glow=H("ff6a1a"), mem=H("5a2a1a"),
                head=1.6, neck=3.0, neck_r=2.2, wing=1.0, wing_kind="membrane", legs=4, leg_h=5.0, leg_r=2.0, body_r=4.4, body_len=9, tail=9, spikes=2.6, seed=6,
                head_fx=[fx_horns(H("1a1414"), 2, 3.6, 1.4)], body_fx=[fx_magma]),
        7: dict(id="G7", nom="Wyrm de foudre", size=1.5, c=H("2a3a6a"), belly=H("8ab8ff"), acc=H("ffe84a"), glow=H("6ad0ff"), mem=H("4a6aaa"),
                head=1.4, neck=8.0, neck_r=1.4, wing=1.3, wing_kind="energie", legs=0, body_r=2.4, body_len=14, tail=22, spikes=1.6, seed=7,
                head_fx=[fx_horns(H("ffe84a"), 2, 3.0, 0.6)], body_fx=[fx_lightning]),
        8: dict(id="G8", nom="Colosse de cristal", size=1.7, c=H("b88ae0"), belly=H("e8d8ff"), acc=H("ff9ae6"), glow=H("ff7ae6"), mem=H("ffb8f0"),
                head=1.5, neck=5.0, wing=1.4, wing_kind="cristal", legs=4, leg_h=6, leg_r=1.6, body_r=3.8, body_len=9, tail=10, spikes=2.4, seed=8,
                head_fx=[fx_crown(H("ff9ae6"), H("ff7ae6"), 5, 2.4)], body_fx=[fx_crystal_body]),
        9: dict(id="G9", nom="Séraphin solaire", size=1.6, c=H("fff4dc"), belly=H("ffe8b0"), acc=H("ffcf4a"), glow=H("fff2b0"), mem=H("fff8e8"),
                head=1.4, neck=6.5, wing=1.3, wing_kind="plumes", wing_pairs=3, legs=4, leg_h=6, body_len=9, tail=12, spikes=0.8, seed=9,
                head_fx=[fx_halo(H("ffe27a")), fx_crown(H("ffcf4a"), H("ffe27a"), 5, 1.2)], body_fx=[fx_sun]),
        10: dict(id="G10", nom="Béhémoth corrompu", size=1.9, c=H("5a2a6e"), belly=H("8a4a9a"), acc=H("c43cff"), glow=H("ff3ad8"), mem=H("4a2a5a"),
                 head=1.7, neck=3.5, neck_r=2.0, wing=1.1, wing_kind="membrane", legs=4, leg_h=4.5, leg_r=1.9, body_r=4.4, body_len=10, tail=9, spikes=2.2, seed=10,
                 head_fx=[fx_horns(H("c43cff"), 3, 2.8, 1.0)], body_fx=[fx_tentacles]),
        11: dict(id="G11", nom="Dévoreur du néant", size=1.7, c=H("140e24"), belly=H("2a1a4a"), acc=H("9a5cff"), glow=H("c050ff"), mem=H("2a1a4a"),
                 head=1.5, neck=6.0, wing=1.6, wing_kind="energie", legs=4, leg_h=6, body_len=9, tail=13, spikes=2.0, seed=11,
                 head_fx=[fx_horns(H("9a5cff"), 2, 3.4, 1.6), fx_halo(H("c050ff"), 1.6)], body_fx=[fx_void]),
        12: dict(id="G12", nom="Omega primordial", size=2.0, c=H("f4f0ff"), belly=H("dfe8ff"), acc=H("ffe27a"), glow=H("a8f6ff"), mem=H("e8dcff"),
                 head=1.6, neck=7.0, wing=1.5, wing_kind="cristal", wing_pairs=2, legs=4, leg_h=6.5, body_len=10, tail=14, spikes=1.6, seed=12,
                 head_fx=[fx_crown(H("ffe27a"), H("ffe27a"), 9, 2.6), fx_horns(H("a8f6ff"), 1, 3.0, 0.8)], body_fx=[fx_primordial]),
    }

DEFS = None
def _clear():
    global DEFS
    DEFS = None
L.RESET_HOOKS.append(_clear)

def get(i):
    global DEFS
    if DEFS is None:
        DEFS = _defs()
    return DEFS[i]

def spawn(i, loc, rot, pose="repos", c=None, scale=1.0):
    G = get(i)
    m = build(G, pose)
    o = m.obj(f"Gardien{i}_{pose}", c=c)
    o.location = V(loc)
    o.rotation_euler = (0, 0, rot)
    o.scale = (scale, scale, scale)
    return o


# ---------------- nids propres à chaque biome (œufs bien visibles, aucun décor bloquant : rayon ≤ 9 studs)
def nest9(i, egg, rnd=None):
    rnd = rnd or random.Random(i)
    m = L.Mesh()
    gm = lambda n, col, st=5: L.mat_emit(n + str(i), col, st)
    def ring(col, n=18, r=6.0, th=1.0, z=0.8, mat=None, kind="tige"):
        for k in range(n):
            a = k / n * math.tau + rnd.uniform(-0.1, 0.1)
            p = V((math.cos(a) * r, math.sin(a) * r, z + rnd.uniform(-0.3, 0.3)))
            if kind == "tige":
                d = V((-math.sin(a), math.cos(a), 0)) * rnd.uniform(3, 5)
                m.cyl(p - d / 2, p + d / 2 + V((0, 0, rnd.uniform(-0.5, 0.5))), th * 0.35, th * 0.3, L.shade(col, rnd.uniform(0.8, 1.15)), 5, mat)
            elif kind == "roche":
                m.ico(p, th * rnd.uniform(0.9, 1.4), L.shade(col, rnd.uniform(0.85, 1.1)), 1, (1, 1, 0.7), 0.2, k, mat)
            elif kind == "eclat":
                m.shard(p - V((0, 0, 0.5)), p + V((math.cos(a) * 1.5, math.sin(a) * 1.5, rnd.uniform(2.5, 4.5))), th * 0.5, col, 5, mat)
    m.cyl((0, 0, 0), (0, 0, 0.7), 6.2, 5.6, L.shade(egg, 0.35), 16)
    if i == 1:  # brindilles fleuries
        ring(H("a07a4a"), 22, 5.8); ring(H("8a6a3a"), 18, 5.0, z=1.6)
        for k in range(14):
            a = k / 14 * math.tau
            m.ico((math.cos(a) * 6.3, math.sin(a) * 6.3, 1.8), 0.5, rnd.choice((H("ffb3e0"), H("ffe27a"), H("ffffff"))), 0)
    elif i == 2:  # racines entrelacées et mousse
        for k in range(9):
            a = k / 9 * math.tau
            m.tube([V((math.cos(a) * 9, math.sin(a) * 9, 0)), V((math.cos(a + 0.4) * 6.5, math.sin(a + 0.4) * 6.5, 2.4)), V((math.cos(a + 0.9) * 4.5, math.sin(a + 0.9) * 4.5, 1.4))], 0.8, H("6a4a2a"), 6)
        ring(H("3a8a2f"), 14, 5.6, 1.2, 0.9, kind="roche")
        for k in range(5):
            m.ico((rnd.uniform(-6, 6), rnd.uniform(-6, 6), 2.6), 0.25, H("9cff6a"), 0, mat=gm("Luciole", H("9cff6a"), 8))
    elif i == 3:  # pierres de grès et tissu doré
        ring(H("d29a5c"), 12, 6.0, 1.6, 0.9, kind="roche")
        m.torus((0, 0, 1.0), 5.0, 0.6, H("ffcf4a"), 24, 5, L.mat_vc("OrNid", 0.25, 0, 0.9))
        for s in (-1, 1):
            m.box((s * 7.5, 0, 2.5), (1.2, 1.2, 5), H("e8c486")); m.shard((s * 7.5, 0, 5), (s * 7.5, 0, 6.6), 0.8, H("ffcf4a"), 4)
    elif i == 4:  # roseaux, boue, nénuphars
        ring(H("6a5a2a"), 20, 5.6, 1.2, kind="tige")
        for k in range(16):
            a = k / 16 * math.tau
            p = V((math.cos(a) * 7.2, math.sin(a) * 7.2, 0))
            m.cyl(p, p + V((0, 0, rnd.uniform(4, 7))), 0.15, 0.1, H("7a9a3a"), 4)
            m.ico(p + V((0, 0, 6)), 0.35, H("6a4a2a"), 0, (1, 1, 2.5))
        m.disc((0, 0, 0.75), 4.6, H("4a5a2a"), 16)
    elif i == 5:  # glace
        ring(H("cfefff"), 14, 5.6, 1.4, kind="eclat", mat=L.mat_vc("GlaceNid", 0.05, 0.3, 0, 0.8, 1.0))
        m.disc((0, 0, 0.75), 5, H("e8f8ff"), 16)
    elif i == 6:  # obsidienne et lave
        ring(H("2a2224"), 12, 6.0, 1.6, kind="roche")
        m.torus((0, 0, 0.6), 6.8, 0.45, H("ff6a1a"), 32, 4, gm("LaveNid", H("ff6a1a"), 12))
        ring(H("1a1416"), 8, 6.3, 1.4, kind="eclat")
    elif i == 7:  # anneau métallique et arcs électriques
        m.torus((0, 0, 1.2), 5.8, 0.9, H("5a6a8a"), 32, 6, L.mat_vc("MetalNid", 0.3, 0, 0.9))
        for k in range(6):
            a = k / 6 * math.tau
            p = V((math.cos(a) * 6.4, math.sin(a) * 6.4, 0))
            m.cyl(p, p + V((0, 0, 5)), 0.35, 0.25, H("3a4a6a"), 6)
            m.ico(p + V((0, 0, 5.3)), 0.6, H("6ad0ff"), 1, mat=gm("BobineNid", H("6ad0ff"), 10))
        prev = V((6.4, 0, 5.3))
        for k in range(1, 13):
            a = k / 12 * math.tau
            nx = V((math.cos(a) * 6.4, math.sin(a) * 6.4, 5.3 + rnd.uniform(-0.8, 0.8)))
            m.cyl(prev, nx, 0.08, 0.08, H("dff4ff"), 4, gm("ArcNid", H("dff4ff"), 14)); prev = nx
    elif i == 8:  # géode de cristaux
        ring(H("c99bff"), 18, 5.8, 1.6, kind="eclat", mat=gm("GeodeNid", H("ff9ae6"), 3))
        ring(H("6a4a8a"), 10, 6.6, 1.4, kind="roche")
    elif i == 9:  # nuage et plumes d'or
        for k in range(12):
            a = k / 12 * math.tau
            m.ico((math.cos(a) * 6, math.sin(a) * 6, 1.2), rnd.uniform(1.8, 2.4), H("ffffff"), 1, (1, 1, 0.6), 0.15, k)
        for k in range(10):
            a = k / 10 * math.tau
            m.box((math.cos(a) * 7.2, math.sin(a) * 7.2, 2.4), (0.6, 3.2, 0.15), H("ffcf4a"), a, L.mat_vc("OrNid", 0.25, 0, 0.9), (0.5, 0))
        m.torus((0, 0, 7), 3, 0.15, H("ffe27a"), 32, 4, gm("HaloNid", H("ffe27a"), 8))
    elif i == 10:  # ronces corrompues
        for k in range(10):
            a = k / 10 * math.tau
            m.tube([V((math.cos(a) * 8, math.sin(a) * 8, 0)), V((math.cos(a + 0.5) * 6.5, math.sin(a + 0.5) * 6.5, 3.5)), V((math.cos(a + 0.9) * 5, math.sin(a + 0.9) * 5, 5))], 0.5, H("3a1a4a"), 5)
            m.shard(V((math.cos(a + 0.5) * 6.5, math.sin(a + 0.5) * 6.5, 3.5)), V((math.cos(a + 0.5) * 8, math.sin(a + 0.5) * 8, 4.5)), 0.2, H("c43cff"), 4)
        m.disc((0, 0, 0.75), 5, H("5a1a6a"), 16, gm("VaseCor", H("c43cff"), 1.5))
    elif i == 11:  # fragments en lévitation du vide
        for k in range(14):
            a = k / 14 * math.tau
            m.ico((math.cos(a) * 6.2, math.sin(a) * 6.2, 1.5 + (k % 3) * 1.4), rnd.uniform(0.8, 1.4), H("1a1030"), 0, (1, 1, 0.6), 0.3, k)
        m.torus((0, 0, 0.9), 6.5, 0.2, H("c050ff"), 40, 4, gm("BordVideNid", H("c050ff"), 10))
        m.disc((0, 0, 0.75), 5.5, H("05030a"), 16)
    elif i == 12:  # énergie cosmique prismatique
        cols = [H("ff7ae6"), H("7fe7ff"), H("ffe27a"), H("8aff9a")]
        for k in range(12):
            a = k / 12 * math.tau
            m.shard((math.cos(a) * 6.2, math.sin(a) * 6.2, 0.5), (math.cos(a) * 7.5, math.sin(a) * 7.5, 5 + (k % 2) * 2), 0.6, cols[k % 4], 6, gm("Prisme%d" % (k % 4), cols[k % 4], 6))
        for q in range(2):
            m.torus((0, 0, 3 + q * 2.5), 7.2 - q, 0.15, cols[q], 40, 4, gm("RuneNid%d" % q, cols[q], 9))
    # œufs bien visibles : coquille brillante + halo
    em = L.mat_vc("OeufNid" + str(i), 0.3, 0.35, 0, 0.6, 0.7)
    for k, (x, y) in enumerate(((0, 0), (-2.4, 1.2), (2.2, 1.6))[: 1 + (i % 3)]):
        m.ico((x, y, 3.0), 1.9 - 0.2 * k, egg, 2, (1, 1, 1.3), 0.0, k, em)
    m.torus((0, 0, 0.9), 4.0, 0.12, egg, 32, 4, gm("HaloOeuf", egg, 6))
    return m

# ---------------- Noël : gardien événementiel, dragons, lézards et œufs festifs
def fx_scarf(col=H("e02030"), col2=H("ffffff")):
    def f(m, chest, hips, br, s, G, rnd, pose):
        c0 = chest + V((0, -br * 0.3, br * 0.55))
        for q in range(12):
            a = q / 12 * math.tau
            m.box(c0 + V((math.cos(a) * br * 0.95, math.sin(a) * br * 0.5, 0)), (br * 0.6, br * 0.4, br * 0.45), col if q % 2 else col2, a)
        for q in range(4):
            m.box(c0 + V((br * 0.6, -br * 0.5 - q * 0.2 * s, -q * br * 0.35)), (br * 0.45, 0.2 * s, br * 0.4), col if q % 2 else col2, 0, None, (0.2, 0))
    return f

def fx_bonnet(m, s, G):
    m.cyl((0, 0.1 * s, 0.75 * s), (0, 0.1 * s, 1.0 * s), 1.05 * s, 1.05 * s, H("ffffff"), 12)
    m.cyl((0, 0.1 * s, 1.0 * s), (0, 0.9 * s, 2.8 * s), 0.95 * s, 0.15 * s, H("e02030"), 10)
    m.ico((0, 0.95 * s, 2.9 * s), 0.35 * s, H("ffffff"), 1)

def fx_body_lights(m, chest, hips, br, s, G, rnd, pose):
    cols = [H("ff3040"), H("ffe27a"), H("40ff80"), H("4ab8ff")]
    for q in range(26):
        t = q / 25
        p = chest.lerp(hips, t) + V((math.sin(t * 9) * br * 0.95, 0, math.cos(t * 9) * br * 0.7 + br * 0.2))
        cc = cols[q % 4]
        m.ico(p, 0.28 * s, cc, 0, mat=L.mat_emit("LumCorps%d" % (q % 4), cc, 10))

def fx_candy(m, chest, hips, br, s, G, rnd, pose):
    for q in range(9):
        p = chest.lerp(hips, q / 8)
        m.torus(p, br * 1.02, 0.35 * s, H("ffffff") if q % 2 else H("e02030"), 20, 4, rot=Matrix.Rotation(math.pi / 2, 3, "X"))

def fx_antler_lights(m, s, G):
    fx_antlers(m, s, G)
    cols = [H("ff3040"), H("ffe27a"), H("40ff80")]
    for sd in (-1, 1):
        for k in range(5):
            m.ico((sd * (0.6 + 0.35 * k) * s, (0.3 + 0.15 * k) * s, (1.0 + 0.6 * k) * s), 0.16 * s, cols[k % 3], 0, mat=L.mat_emit("LumBois%d" % (k % 3), cols[k % 3], 12))
    m.ico((0, -1.95 * s, -0.05 * s), 0.3 * s, H("ff2030"), 1, mat=L.mat_emit("NezRouge", H("ff2030"), 10))

def _noel_defs():
    return {
        "gardien": dict(id="GN", nom="Renne-drake du Solstice", size=1.7, c=H("f4f0ea"), belly=H("ffffff"), acc=H("e02030"), glow=H("ffe27a"), mem=H("e02030"),
                        head=1.5, neck=6.5, wing=1.4, wing_kind="membrane", legs=4, leg_h=6.5, body_len=9, tail=11, spikes=1.0, seed=31,
                        head_fx=[fx_antler_lights, fx_crown(H("ffd36a"), H("ffe27a"), 5, 1.0)], body_fx=[fx_scarf(), fx_body_lights]),
        "sucre": dict(id="DN1", nom="Dragon sucre d'orge", size=0.75, c=H("fff4f0"), belly=H("ffffff"), acc=H("e02030"), glow=H("ff4a5a"), mem=H("ff8a9a"),
                      head=1.5, neck=5, wing=1.3, wing_kind="membrane", legs=4, leg_h=5, body_len=8, tail=11, spikes=1.2, seed=32,
                      head_fx=[fx_bonnet], body_fx=[fx_candy]),
        "sapin": dict(id="DN2", nom="Dragon des sapins", size=0.75, c=H("2a8a4a"), belly=H("bfe8c0"), acc=H("ffd36a"), glow=H("ffe27a"), mem=H("3aa060"),
                      head=1.5, neck=5, wing=1.3, wing_kind="plumes", legs=4, leg_h=5, body_len=8, tail=10, spikes=1.6, seed=33,
                      head_fx=[fx_crown(H("ffd36a"), H("ffe27a"), 5, 1.2)], body_fx=[fx_body_lights, fx_scarf(H("ffd36a"), H("e02030"))]),
        "etoile": dict(id="DN3", nom="Dragon étoile d'or", size=0.75, c=H("ffd36a"), belly=H("fff4c8"), acc=H("ffffff"), glow=H("fff2b0"), mem=H("fff2b0"),
                       head=1.5, neck=5, wing=1.3, wing_kind="cristal", legs=4, leg_h=5, body_len=8, tail=10, spikes=1.0, seed=34,
                       head_fx=[fx_halo(H("fff2b0"), 1.4)], body_fx=[fx_scarf(H("3a6bff"), H("ffffff"))]),
        "lezard1": dict(id="LN1", nom="Lézard lutin", size=0.4, c=H("4aba5a"), belly=H("dff0c0"), acc=H("e02030"), glow=H("ffe27a"), mem=H("4aba5a"),
                        head=1.4, neck=2, legs=4, leg_h=2.5, body_r=2.6, body_len=8, tail=12, spikes=0.3, seed=35, wing_kind=None,
                        head_fx=[fx_bonnet], body_fx=[fx_scarf()]),
        "lezard2": dict(id="LN2", nom="Lézard flocon", size=0.4, c=H("bfe8ff"), belly=H("ffffff"), acc=H("4ab8ff"), glow=H("8ff0ff"), mem=H("bfe8ff"),
                        head=1.4, neck=2, legs=4, leg_h=2.5, body_r=2.6, body_len=8, tail=12, spikes=0.6, seed=36, wing_kind=None,
                        head_fx=[fx_crown(H("ffffff"), H("8ff0ff"), 5, 0.8)], body_fx=[fx_scarf(H("3a6bff"), H("ffffff"))]),
    }

NDEFS = None
def _nclear():
    global NDEFS
    NDEFS = None
L.RESET_HOOKS.append(_nclear)

def spawn_noel(key, loc, rot, pose="repos", c=None):
    global NDEFS
    if NDEFS is None:
        NDEFS = _noel_defs()
    o = build(NDEFS[key], pose).obj("Noel_" + key, c=c)
    o.location = V(loc)
    o.rotation_euler = (0, 0, rot)
    return o

def egg_noel(m, at, kind, r=2.4):
    at = V(at)
    if kind == 0:  # sucre d'orge
        m.ico(at, r, H("ffffff"), 2, (1, 1, 1.3), 0, 1)
        for q in range(5):
            m.torus(at + V((0, 0, (q - 2) * r * 0.45)), r * (1 - abs(q - 2) * 0.2) * 1.0, 0.18 * r, H("e02030"), 20, 4)
    elif kind == 1:  # cadeau
        m.ico(at, r, H("2a9d4a"), 2, (1, 1, 1.3), 0, 1)
        m.torus(at, r * 1.01, 0.15 * r, H("ffd36a"), 24, 4, rot=Matrix.Rotation(math.pi / 2, 3, "X"))
        m.torus(at, r * 1.01, 0.15 * r, H("ffd36a"), 24, 4, rot=Matrix.Rotation(math.pi / 2, 3, "Y"))
        m.ico(at + V((0, 0, r * 1.3)), 0.4 * r, H("ffd36a"), 1, (1.6, 0.6, 0.8))
    elif kind == 2:  # boule de sapin
        m.ico(at, r, H("e02030"), 2, (1, 1, 1.3), 0, 1, mat=L.mat_vc("BouleOeuf", 0.08, 0.2, 0.8))
        m.cyl(at + V((0, 0, r * 1.2)), at + V((0, 0, r * 1.55)), 0.35 * r, 0.35 * r, H("ffd36a"), 8)
    else:  # givré lumineux
        m.ico(at, r, H("bfe8ff"), 2, (1, 1, 1.3), 0, 1, mat=L.mat_emit("OeufGivre", H("bfe8ff"), 1.2))
        for q in range(6):
            a = q / 6 * math.tau
            m.shard(at + V((math.cos(a) * r * 0.9, math.sin(a) * r * 0.9, 0)), at + V((math.cos(a) * r * 1.5, math.sin(a) * r * 1.5, 0.3 * r)), 0.15 * r, H("ffffff"), 4)
