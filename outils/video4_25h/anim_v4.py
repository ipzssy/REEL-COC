"""Vidéo 4 « La 25e heure » : plans. usage: runb.py anim_v4.py <w0,w1|all> [samples]
Découpage calculé sur les durées réelles de la narration (v4/timing.json) ; sinon estimation par nombre de mots."""
import sys, math
sys.path.insert(0, "/tmp/claude-0/s/047975074569/scratchpad/r2bl")
from v4kit import *
from mathutils import Vector
from rbx import acting as ACT
from anim3 import sink
from anim import vis
import anim as A
def ex(ch, t, name): ACT.face(ch, t, expr=name)
import random as _rnd
from v4cuts import SHOTS, TAIL, timing, make_cuts
CUTS = make_cuts(); IDX = {n: i for i, (n, _, _) in enumerate(SHOTS)}
def nf_of(name): i = IDX[name]; return CUTS[i + 1] - CUTS[i]

def shot(name, l0, t0, l1, t1, lens=32, fstop=2.8, focus=None, ease="EASE_IN_OUT", lens1=None):
    nf = nf_of(name); c = cam(l0, t0, lens=lens, fstop=fstop, focus=focus or t0)
    camkeys(c, [(1, l0, t0, lens), (nf, l1, t1, lens1 or lens)], ease=ease); go("v4_" + name, nf)

def face(name, ch, rot, d=5.0, side=.5, dz=.05, lens=46, push=.7, dzt=-.4):
    hp = headpos(ch); r = math.radians(rot); fx, fy = math.sin(r), -math.cos(r); sx, sy = math.cos(r), math.sin(r)
    l0 = (hp.x + fx * d + sx * side, hp.y + fy * d + sy * side, hp.z + dz)
    l1 = (hp.x + fx * (d - push) + sx * side * .8, hp.y + fy * (d - push) + sy * side * .8, hp.z + dz)
    t = (hp.x, hp.y, hp.z + dzt); shot(name, l0, t, l1, t, lens=lens, fstop=2.0, focus=tuple(hp))

def person(n, x, y, rot, seed, expr="content", z=0.0):
    rng = _rnd.Random(seed); role = rng.choice(["dad", "mom", "bestie", "crush", "host", "grandpa", "grandma"])
    top = rng.choice(["#d84a3a", "#3a8a4a", "#e8a23a", "#5a4ab0", "#2a8ab0", "#b04a8a", "#8a6a3a", "#f2f0e8"])
    return actor(n, role, x, y, rot, top=top, bot=rng.choice(["#2f3a5a", "#3a3a3a", "#5a4a3a"]), expr=expr, counter=False, z=z,
                 hide=("gm_needle", "gm_knit", "gm_yarn", "mayor_sash", "mayor_gold", "mayor_steel", "mayor_hat"))

def lie(ch, x, y, z, blanket="#5a4ab0", cover=True):
    """Lay a character (built at the origin, yaw 0) on its back, feet at (x,y), head toward +Y."""
    e = core.empty(ch.name + "_lie", (x, y, z), rot=(-90, 0, 0)); ch.root.parent = e
    if cover: box(ch.name + "_blk", (3.6, 3.8, .5), (x, y + 1.9, z + 1.05), mat("blk" + blanket, hexc(blanket), rough=.85), .22)
    return e

def age_hair(ch, nf, c0="#3a2a1e", c1="#d8d8d8", f0=None, f1=None):
    """Animate the hair colour from dark to white (people aged in their sleep)."""
    f0 = f0 or int(nf * .3); f1 = f1 or int(nf * .8); done = set()
    for o in ch.coll.all_objects:
        if o.type != "MESH": continue
        for sl in o.material_slots:
            m = sl.material
            if not m or not ("hair" in m.name.lower() or m.name.startswith("hr_")) or m.name in done: continue
            m = m.copy(); sl.material = m; done.add(m.name)
            nt = m.node_tree; bs = next((nd for nd in nt.nodes if nd.type == "BSDF_PRINCIPLED"), None)
            if not bs: continue
            inp = bs.inputs["Base Color"]; mx = nt.nodes.new("ShaderNodeMix"); mx.data_type = "RGBA"
            if inp.is_linked:
                src = inp.links[0].from_socket; nt.links.remove(inp.links[0]); nt.links.new(src, mx.inputs[6])
            else: mx.inputs[6].default_value = inp.default_value[:]
            mx.inputs[7].default_value = (*hexc(c1)[:3], 1); nt.links.new(mx.outputs[2], inp)
            for f, v in ((f0, 0.0), (f1, 1.0)):
                mx.inputs[0].default_value = v; mx.inputs[0].keyframe_insert("default_value", frame=f)

def drops_here(c, size=(26, 26), k=240, seed=4, h=14):
    return frozen_drops(c, size, h, k, seed)

TOWER = (0, 40)          # clock tower on the plaza, face toward -Y at z=22
FTN = (0, 8)             # fountain

def plaza_set(h=0, m=0, label="25", glow=1.4, fountain=True):
    plaza(); clock_tower("ct", TOWER[0], TOWER[1], h, m, label, glow=glow)
    if fountain: fountain_frozen("fn", *FTN)

# ================================================================== 0-1  la ville, l'horloge
def w0():
    plaza_set(0, 0, None); nightlook()
    shot("w0", (-46, -74, 48), (0, 40, 18), (-30, -46, 34), (0, 40, 20), lens=30, fstop=11)

def w1():
    plaza_set(0, 0, "25", glow=1.8); nightlook()
    shot("w1", (0, 12, 22), (0, 40, 22), (0, 17, 22.1), (0, 40, 22), lens=42, fstop=5.6)

# ================================================================== 2-5  tout s'arrête
def w2():
    town3(10); car("car", -22, 6, 90); car("car2", -26, -24, -90, col="#2f6fd0"); drops_here((-16, 4, 0), (24, 30), 320)
    nightlook(expo=-0.45)
    shot("w2", (-12, -16, 3.6), (-21, 12, 2.4), (-13.5, -8, 3.4), (-21, 14, 2.2), lens=28, fstop=4)

def w3():
    town3(8); bird("bird", (-15, 0, 8.2), rot=-30, wing=40); bird("bird2", (-19, 6, 10.5), rot=-10, wing=-20)
    drops_here((-14, 2, 2), (14, 14), 140, seed=7); nightlook(expo=-0.45)
    light("w3k", "AREA", (-9, -6, 12), 420, hexc("#cfe0ff"), 5, target=(-16, 3, 9))
    shot("w3", (-8.5, -9, 9.4), (-16.5, 2.5, 9.2), (-9.5, -9.5, 9.2), (-16.5, 2.5, 9.2), lens=36, fstop=4)

def w4():
    bedroom4(lamp=False); m = mom_sleep("mom", 0, 0, 0); lie(m, -5, 4.6, 2.7)
    d = actor("dad", "dad", 0, 0, 0, top="#9aa6b8", bot="#9aa6b8", hair="#2a1d12", expr="sleepy", counter=False, skin="#d9a27c")
    lie(d, -2.0, 4.6, 2.7, cover=False); box("bed2", (6, 10, 2.6), (-2.0, 6, 1.3), mat("bed2m", hexc("#9a6a40"), rough=.6), .1)
    box("blk_d", (3.6, 3.8, .5), (-2.0, 6.5, 3.75), mat("blkd", hexc("#3a4a8a"), rough=.85), .22)
    light("w4k", "AREA", (4, -4, 9), 220, hexc(NIGHT_BLUE), 6, target=(-3.5, 7, 3)); indoor(-0.55, world=.08)
    a, b = headpos(m), headpos(d); t = ((a.x + b.x) / 2, (a.y + b.y) / 2 - .6, (a.z + b.z) / 2)
    t = (t[0], t[1] + 1.4, t[2])
    shot("w4", (t[0] + 1.4, t[1] - 4.4, t[2] + 8.5), t, (t[0] + 1.0, t[1] - 3.6, t[2] + 7.5), t, lens=30, fstop=2.8)

def w5():
    bedroom4(); n = nina("nina", 0, 0, 0, expr="lookup"); lie(n, -5, 4.6, 2.7)
    light("w5k", "AREA", (-5, 6, 12), 120, hexc(NIGHT_BLUE), 3, target=(-5, 9, 3)); indoor(-0.55, world=.08)
    hp = headpos(n); shot("w5", (hp.x + .2, hp.y - 1.2, hp.z + 4.6), tuple(hp), (hp.x + .1, hp.y - .9, hp.z + 3.4), tuple(hp), lens=50, fstop=2.0)

# ================================================================== 6-8  Nina
def w6():
    bedroom4(); n = nina("nina", 2, 2, 0, expr="content")
    for k in range(0, nf_of("w6") + 1, 10): n.pose(k / FPS, armR=(15 + 6 * math.sin(k / 6), 0))
    light("w6k", "AREA", (3, -6, 8), 260, hexc("#ffd8a0"), 5, target=(2, 2, 4)); indoor(-0.45, world=.1)
    face("w6", n, 0, d=6.0, lens=42)

def w7():
    bedroom4(); light("w7k", "AREA", (-5, 2, 9), 160, hexc("#ffd8a0"), 3, target=(-11.7, 2, 7.5)); indoor(-0.45, world=.1)
    core.card("w7clk", 1.6, 1.6, (-11.7, 5.2, 7.6), core.img_mat("w7cm", tex_clockface(0, 0, None), emit=.6), facing="+X")
    shot("w7", (6.0, 3.4, 7.6), (-11.75, 3.4, 7.5), (4.5, 3.35, 7.6), (-11.75, 3.35, 7.5), lens=40, fstop=5.6)

def w8():
    bedroom4(); n = nina("nina", 5, 8.2, 180, expr="content")
    n.pose(0, head=(0, -10, 0)); n.pose(nf_of("w8") / FPS, head=(10, -12, 0))
    light("w8k", "AREA", (5, 9.5, 9), 200, hexc(NIGHT_BLUE), 4, target=(5, 6, 4)); indoor(-0.5, world=.08)
    shot("w8", (3.5, -3, 6.5), (5, 10, 5.5), (4, -1, 6.3), (5, 10.5, 6), lens=32)

# ================================================================== 9-11  les bêtises
def w9():
    bedroom4(); D = mat("desk", hexc("#c08a5a"), rough=.5)
    box("desk", (6, 3, .3), (7, 4, 3.4), D, .05); box("deskl", (5.6, 2.6, 3.3), (7, 4.2, 1.65), D, .05)
    plane("cahier", 2.6, 1.8, (6.6, 3.6, 3.56), core.img_mat("cahm", tex_notebook(), emit=.15))
    AW.desk_lamp("dl", (8.8, 4.6, 3.55)); n = nina("nina", 6.6, 1.6, 0, expr="determined", z=-.6)
    for k in range(0, nf_of("w9") + 1, 4): n.pose(k / FPS, armR=(70 + 6 * math.sin(k * 1.3), -10), head=(0, 22, 0))
    core.card("w9clk", 1.6, 1.6, (11.7, 6, 8), core.img_mat("w9cm", tex_clockface(0, 0, "25"), emit=.8), facing="-X")
    indoor(-0.45, world=.1); shot("w9", (4, -1.5, 7.5), (6.8, 3.8, 3.4), (4.6, -.8, 7), (6.8, 3.8, 3.4), lens=34, fstop=2.8)

def w10():
    Wl = mat("kt_wall", hexc("#f0d6b0"), rough=.8); box("kfl", (30, 30, .4), (0, 0, -.2), mat("ktf", hexc("#b8b0a8"), rough=.5), 0)
    box("kbk", (30, .4, 14), (0, 10, 7), Wl, 0); box("ktab", (8, 5, .3), (0, 3, 3.4), mat("ktab", hexc("#a06a40"), rough=.5), .05)
    box("ktabl", (7.4, 4.4, 3.3), (0, 3, 1.65), mat("ktab", hexc("#a06a40"), rough=.5), .05)
    C = mat("cake", hexc("#f4e0f0"), rough=.6); Cr = mat("cream", hexc("#ff6a9a"), rough=.5)
    cyl("cake", 1.5, 1.2, (0, 3.4, 4.15), C, 40); cyl("cakec", 1.55, .2, (0, 3.4, 4.8), Cr, 40)
    box("cut", (1.6, 1.6, 1.6), (.9, 2.5, 4.2), mat("cutm", hexc("#f0d6b0"), rough=.8), 0)      # missing slice (wall colour gap)
    for k in range(5):
        a = k * math.tau / 5; cyl(f"cd{k}", .07, .6, (math.cos(a) * .9, 3.4 + math.sin(a) * .9, 5.2), mat("cdl", hexc("#4ab0ff"), rough=.4), 8)
        sphere(f"fl{k}", .1, (math.cos(a) * .9, 3.4 + math.sin(a) * .9, 5.6), mat("flm", hexc("#ffb040"), emit=hexc("#ffb040"), estr=8), scale=(1, 1, 1.6), seg=8)
    n = nina("nina", 2.6, .6, 30, expr="joy")
    for k in range(0, nf_of("w10") + 1, 6): n.pose(k / FPS, armR=(95 + 25 * math.sin(k / 4), 10))
    sphere("plate", .7, (1.8, 1.6, 3.6), mat("plt", hexc("#ffffff"), rough=.3), scale=(1, 1, .08))
    light("w10k", "AREA", (3, -5, 9), 280, hexc("#ffd8a0"), 5, target=(1, 2, 4)); indoor(-0.45, world=.1)
    shot("w10", (5.5, -5, 7.2), (1.2, 2.2, 4.6), (4.5, -4, 6.6), (1.3, 2.4, 4.6), lens=32)

def w11():
    town3(10); nf = nf_of("w11"); n = nina("nina", -9.5, -4, 180, expr="joy")
    mo.walk(n, 0, nf / FPS, [(-9.5, -4, 0), (-9.5, 6, 0)]); drops_here((-10, 4, 0), (16, 30), 360, seed=11, h=12)
    car("car", -22, 14, 90); nightlook(expo=-0.45)
    light("w11k", "AREA", (-8.5, 12, 7), 320, hexc("#ffe2b0"), 4, target=(-9.5, 5, 3.8))
    shot("w11", (-8.5, 14, 4.8), (-9.5, 0, 3.8), (-8.6, 15, 4.8), (-9.5, 5, 3.8), lens=34, fstop=2.8)

# ================================================================== 12-14  aider
def w12():
    box("kbk", (30, .4, 14), (0, 6, 7), mat("bth", hexc("#d0e8f0"), rough=.7), 0); sink(0, 3)
    M_ = mat("tap", hexc("#d8dade"), rough=.15, metal=.9); cyl("tapb", .18, 1.4, (0, 4.4, 3.9), M_, 12)
    tap = box("tapa", (.3, 1.6, .25), (0, 3.7, 4.6), M_, .05); box("taph", (.9, .2, .2), (0, 4.4, 4.8), M_, .04)
    J = mat("tapw", hexc("#cfeeff"), rough=.05, emit=hexc("#cfeeff"), estr=.8, alpha=.7); wtr = cyl("tapj", .12, 1.4, (0, 3.0, 3.85), J, 12)
    nf = nf_of("w12"); vis(wtr, range(1, int(nf * .62)))
    n = nina("nina", 1.2, -1.2, 20, expr="smile")
    n.pose(0, armR=(30, 0)); n.pose(nf / FPS * .45, armR=(100, -25)); n.pose(nf / FPS * .65, armR=(100, -40)); n.pose(nf / FPS, armR=(60, -10))
    light("w12k", "AREA", (3, -3, 9), 240, hexc("#ffe8c8"), 4, target=(0, 3, 4)); indoor(-0.45, world=.1)
    shot("w12", (2.6, -2.6, 6.6), (0, 3.2, 4.2), (2.2, -2, 6.2), (0, 3.2, 4.2), lens=36, fstop=2.4)

def w13():
    town3(8); nf = nf_of("w13"); b = TW.bike("bike", (-12.5, 4, 0), 90, color="#2fa84a")
    b.rotation_euler.y = math.radians(38); b.keyframe_insert("rotation_euler", frame=1); b.keyframe_insert("rotation_euler", frame=int(nf * .35))
    b.rotation_euler.y = 0; b.keyframe_insert("rotation_euler", frame=int(nf * .75))
    n = nina("nina", -14.5, 3, -70, expr="determined")
    n.pose(0, armR=(40, 0), armL=(40, 0)); n.pose(nf / FPS * .4, armR=(85, 10), armL=(85, -10)); n.pose(nf / FPS, armR=(60, 10), armL=(60, -10))
    drops_here((-13, 4, 0), (12, 12), 120, seed=13, h=10); nightlook(expo=-0.45)
    light("w13k", "AREA", (-18, -2, 8), 300, hexc("#ffe2b0"), 4, target=(-13.5, 3.5, 2.5))
    shot("w13", (-19.5, -4.5, 5.2), (-13.4, 3.6, 2.4), (-19, -3.5, 5.0), (-13.4, 3.6, 2.4), lens=30, fstop=4)

def w14():
    town3(10); nf = nf_of("w14"); n = nina("nina", -9.5, 0, 180, expr="smile"); mo.walk(n, 0, nf / FPS, [(-9.5, 0, 0), (-9.5, 9, 0)])
    p = person("frz", -11.5, 16, 0, 21, expr="neutral"); p.pose(0, legL=(30, 0), legR=(-25, 0), armL=(-25, 0), armR=(30, 0))
    p2 = person("frz2", -7.5, 22, 0, 33, expr="talk"); p2.pose(0, armR=(70, -10))
    drops_here((-10, 10, 0), (16, 30), 300, seed=14, h=12); nightlook(expo=-0.45)
    shot("w14", (-7, -12, 5.5), (-9.5, 8, 3), (-7.5, -9, 5.2), (-9.5, 12, 3), lens=30, fstop=4)

# ================================================================== 15-16  des pas
def w15():
    plaza_set(0, 0, "25"); n = nina("nina", 4, -2, 20, expr="content"); nf = nf_of("w15")
    n.pose(0, head=(0, 0, 0)); n.pose(nf / FPS * .35, head=(0, 0, 0)); n.pose(nf / FPS * .55, head=(-40, 0, 0))
    ex(n, 0, "content"); ex(n, nf / FPS * .45, "shock")
    nightlook(); face("w15", n, 20, d=6.0, lens=40)

def w16():
    plaza_set(0, 0, "25"); nf = nf_of("w16"); g = grey_man("gm", 10, -14, 0); suitcase("case", parent=g.piv("armR"))
    mo.walk(g, 0, nf / FPS, [(10, -16, 0), (10, -8, 0)]); nightlook()
    shot("w16", (8.2, 3, .9), (10, -12, 1.4), (8.2, 4, .9), (10, -8, 1.6), lens=28, fstop=2.8)

# ================================================================== 17-19  la fontaine, l'homme gris
def w17():
    plaza_set(0, 0, "25"); n = nina("nina", FTN[0] + .8, FTN[1] + 4.6, 10, expr="scared", z=-1.4)
    g = grey_man("gm", 7, -1, -40); suitcase("case", parent=g.piv("armR")); nightlook()
    light("w17k", "AREA", (4, -8, 8), 500, hexc("#ffd690"), 5, target=(7, -1, 3))
    shot("w17", (FTN[0] + 2.6, FTN[1] + 10, 4.6), (4, 1, 2.8), (FTN[0] + 2.2, FTN[1] + 9, 4.4), (5, 0, 2.8), lens=30, fstop=4)

def w18():
    plaza_set(0, 0, "25"); nf = nf_of("w18"); g = grey_man("gm", 18, -6, 0); suitcase("case", parent=g.piv("armR"))
    mo.walk(g, 0, nf / FPS, [(18, -6, 0), (8, -2, 0)]); nightlook()
    shot("w18", (-6, -22, 6), (12, -4, 3.5), (-5, -20, 6), (9, -2, 3.5), lens=34, fstop=4)

def w19():
    plaza_set(0, 0, "25"); g = grey_man("gm", 6, -2, 60, expr="smug"); suitcase("case", parent=g.piv("armR")); nightlook()
    light("w19k", "SPOT", (2, -8, 9), 900, hexc("#ffd690"), .4, target=tuple(headpos(g)), spot=30)
    face("w19", g, 60, d=4.4, lens=50, push=.8, dz=-.4, dzt=-.1)

# ================================================================== 20-22  dans les maisons
def w20():
    town3(6); nf = nf_of("w20"); g = grey_man("gm", -9.5, 0, 90); suitcase("case", parent=g.piv("armR"))
    mo.walk(g, 0, nf / FPS, [(-9.5, 0, 0), (-1.5, 1.6, 0)]); nightlook(expo=-0.45)
    light("w20d", "POINT", (-.5, 1.6, 4), 120, hexc("#ffc070"), 1)
    shot("w20", (-17, -8, 5), (-3, 1, 3.5), (-16, -6, 5), (-2, 1.5, 3.5), lens=32)

def w21():
    bedroom4(lamp=False); nf = nf_of("w21"); d = actor("old", "dad", 0, 0, 0, top="#9aa6b8", bot="#9aa6b8", hair="#2a1d12", expr="sleepy", counter=False, skin="#d9a27c")
    lie(d, -5, 4.6, 2.7, blanket="#3a4a8a"); age_hair(d, nf, "#2a1d12", "#e8e8e8")
    g = grey_man("gm", -1.5, 7.6, -90, expr="smug"); hg = hourglass_obj("hgw21", s=.7); hg.parent = g.piv("armL"); hg.location = (0, -.4, -2.4)
    g.pose(0, armL=(40, 0)); g.pose(nf / FPS, armL=(80, -20))
    light("w21k", "AREA", (3, -4, 9), 240, hexc(NIGHT_BLUE), 5, target=(-4, 8, 3)); indoor(-0.55, world=.08)
    hp = headpos(d); t = (hp.x + 2.0, hp.y - .6, hp.z + 1.2)
    shot("w21", (hp.x - 3.5, hp.y - 9.5, hp.z + 9.5), t, (hp.x - 3.0, hp.y - 8.2, hp.z + 8.4), t, lens=30, fstop=3.2)

def w22():
    town3(6); nf = nf_of("w22"); g = grey_man("gm", -1.5, 1.6, -90, expr="smug"); suitcase("case", parent=g.piv("armR"))
    mo.walk(g, 0, nf / FPS, [(-1.5, 1.6, 0), (-9.5, 4, 0)])
    light("w22k", "AREA", (-14, 12, 9), 600, hexc("#ffd690"), 6, target=(-6, 3, 3))
    hg = hourglass_obj("hgw22", s=.6); hg.parent = g.piv("armL"); hg.location = (0, -.4, -2.4); nightlook(expo=-0.45)
    shot("w22", (-24, 16, 6), (-5, 2.5, 3.5), (-23, 14.5, 6), (-7, 3, 3.5), lens=32, fstop=4)

# ================================================================== 23  abonne-toi
def w23():
    plaza_set(0, 0, "25"); n = nina("nina", FTN[0] + 1, FTN[1] - 5.2, 0, expr="worried")
    n.pose(0, armR=(20, 0)); n.pose(.4, armR=(160, -35), head=(0, 4, 0))
    nightlook(); light("w23k", "AREA", (2, -4, 7), 200, hexc("#ffd8a0"), 4, target=tuple(headpos(n)))
    face("w23", n, 0, d=4.2, lens=46, push=.6)

# ================================================================== 24-26  l'horloge, la valise
def w24():
    plaza_set(0, 0, "25"); nf = nf_of("w24"); g = grey_man("gm", -4, 14, 180); suitcase("case", parent=g.piv("armR"))
    mo.walk(g, 0, nf / FPS, [(-4, 14, 0), (-1, 30, 0)]); n = nina("nina", -13, 4, 160, expr="scared")
    nightlook(); shot("w24", (-18, -6, 10), (-3, 22, 6), (-17.5, -4.5, 10), (-1.5, 27, 7), lens=28, fstop=5.6)

def open_case(x, y, k=24, seed=1):
    B = mat("case_b", hexc("#3a2a1e"), rough=.55); V = mat("velvet", hexc("#5a1020"), rough=.9)
    box("cs_bot", (4.6, 3.0, .7), (x, y, .35), B, .08); box("cs_in", (4.3, 2.7, .1), (x, y, .72), V, .02)
    box("cs_lid", (4.6, .7, 3.0), (x, y + 1.85, 1.9), B, .08, rot=(-15, 0, 0)); rng = _rnd.Random(seed)
    for i in range(k):
        h = hourglass_obj(f"hgc{i}", s=.45); h.location = (x - 1.8 + (i % 6) * .72, y - .95 + (i // 6) * .62, .78)

def w25():
    plaza_set(0, 0, "25"); open_case(0, 29); g = grey_man("gm", 3, 27, 120, expr="smug")
    g.pose(0, armL=(30, 0)); g.pose(nf_of("w25") / FPS, armL=(70, -10)); nightlook()
    light("w25k", "AREA", (0, 26, 7), 300, hexc("#ffcf80"), 3, target=(0, 29, .5))
    shot("w25", (-3.5, 21, 7), (0, 29, .8), (-2.5, 23.5, 5.4), (0, 29, .8), lens=34, fstop=3.2)

def w26():
    plaza_set(0, 0, "25"); open_case(0, 29); nightlook()
    light("w26k", "AREA", (0, 27, 5), 260, hexc("#ffcf80"), 3, target=(0, 29, .5))
    shot("w26", (-2.6, 27.4, 1.9), (-1, 29, .9), (2.4, 27.4, 1.9), (1, 29, .9), lens=45, fstop=2.0, ease="LINEAR")

# ================================================================== 27-29  les prénoms
def name_shot(name, txt, seed):
    box("bgv", (30, .4, 20), (0, 4, 5), mat("velbg", hexc("#2a0a10"), rough=.9), 0)
    box("tbl", (12, 8, .3), (0, 0, -.15), mat("velvet", hexc("#5a1020"), rough=.9), 0)
    tag_hourglass("hgn", txt, (0, 0, 0), s=2.0, emit_tag=.5)
    for k in range(4): h = hourglass_obj(f"hgb{k}", s=1.3); h.location = (-5 + k * 3.2 + (2.2 if k > 1 else 0), 2.5, 0)
    light(name + "k", "AREA", (-3, -5, 6), 420, hexc("#ffcf80"), 4, target=(0, 0, 1.5)); indoor(-0.5, world=.08)
    shot(name, (.6, -8.4, 2.3), (0, -1, 1.5), (.4, -7.2, 2.1), (0, -1, 1.5), lens=42, fstop=4)

def w27(): name_shot("w27", "BOULANGÈRE", 1)
def w28(): name_shot("w28", "MON PROF", 2)
def w29(): name_shot("w29", "MAMAN", 3)

# ================================================================== 30-31  il vole le temps
def w30():
    plaza_set(0, 0, "25"); nf = nf_of("w30"); g = grey_man("gm", 2.2, 31, 90, expr="smug")
    F = mat("funnel", hexc("#c9a043"), rough=.3, metal=.8)
    bpy.ops.mesh.primitive_cone_add(vertices=24, radius1=1.4, radius2=.2, depth=1.6, location=(0, 33.6, 5.0), rotation=(math.pi, 0, 0))
    o = bpy.context.active_object; o.data.materials.append(F); cyl("pipe", .2, 5, (0, 33.6, 1.8), F, 12)
    hg = hourglass_obj("hgp", s=.8); hg.location = (.4, 33.6, 7.6); hg.rotation_euler.y = math.radians(150)
    S_ = mat("sandstream", hexc("#ff9a2a"), emit=hexc("#ffb050"), estr=4); cyl("stream", .05, 1.6, (.1, 33.6, 6.5), S_, 8)
    g.pose(0, armL=(150, 10)); nightlook(); light("w30k", "POINT", (0, 32, 6), 260, hexc("#ffb050"), 1)
    shot("w30", (-4, 26, 6.8), (0, 33.6, 6), (-3.4, 27.4, 6.6), (0, 33.6, 6.2), lens=36, fstop=2.8)

def w31():
    box("tw_fl", (30, 30, .4), (0, 0, -.2), mat("twf", hexc("#4a3a2a"), rough=.8), 0)
    for s in (-1, 1): box(f"tw_w{s}", (.4, 30, 40), (s * 10, 0, 20), mat("tww", hexc("#7a6a52"), rough=.85), 0)
    box("tw_bk", (30, .4, 40), (0, 8, 20), mat("tww", hexc("#7a6a52"), rough=.85), 0)
    big = hourglass_obj("hgbig", s=9.0); big.location = (0, 0, 0)
    S_ = mat("sandstream", hexc("#ff9a2a"), emit=hexc("#ffb050"), estr=4); cyl("stream", .12, 6, (0, 0, 9.0), S_, 8)
    for k in range(10):
        g = core.empty(f"gear{k}", (0, 0, 0)); cyl(f"gr{k}", 1.4 + (k % 3), .4, (-7 + (k % 5) * 3.5, 7.6, 6 + (k // 5) * 12), mat("gold", hexc("#c9a043"), rough=.3, metal=.8), 12, rot=(90, 0, k * 13))
    light("w31k", "POINT", (0, -4, 8), 1600, hexc("#ffb050"), 2); indoor(-0.5, world=.05)
    shot("w31", (0, -24, 3), (0, 0, 5), (0, -20, 9), (0, 0, 10), lens=28, fstop=5.6)

# ================================================================== 32-33  la 25e heure
def w32():
    plaza_set(0, 0, "25", glow=3.0); nightlook()
    light("w32g", "AREA", (0, 30, 34), 3000, hexc("#ffc060"), 12, target=(0, 40, 20))
    shot("w32", (18, -40, 10), (0, 40, 20), (14, -34, 11), (0, 40, 21), lens=28, fstop=8)

def w33():
    plaza_set(0, 0, "25", glow=2.4); nightlook()
    shot("w33", (3, 10, 21), (0, 40, 22), (-.5, 13.5, 22), (0, 40, 22), lens=50, fstop=5.6)

# ================================================================== 34-35  face à face
def w34():
    plaza_set(0, 0, "25"); nf = nf_of("w34"); n = nina("nina", FTN[0] + 1, FTN[1] + 4.5, 180, expr="determined")
    mo.walk(n, 0, nf / FPS, [(FTN[0] + 1, FTN[1] + 4.5, 0), (FTN[0] + 4.8, FTN[1] + 9, 0)]); g = grey_man("gm", 4, 27, 0)
    nightlook(); shot("w34", (8, 2, 4.5), (3, 12, 3.4), (8.6, 3.5, 4.5), (4.5, 16, 3.4), lens=32)

def w35():
    plaza_set(0, 0, "25"); nf = nf_of("w35"); g = grey_man("gm", 4, 27, 180, expr="smug")
    g.pose(0, rot=180); g.pose(nf / FPS * .3, rot=0); ex(g, 0, "neutral"); ex(g, nf / FPS * .3, "smug"); ACT.talk(g, nf / FPS * .45, nf / FPS * .9)
    nightlook(); light("w35k", "SPOT", (4, 18, 9), 900, hexc("#ffd690"), .4, target=(4, 27, 4.5), spot=35)
    shot("w35", (4.4, 21.5, 4.6), (4, 27, 4.5), (4.3, 22.3, 4.6), (4, 27, 4.6), lens=48, fstop=2.2)

# ================================================================== 36-37  le sablier de Nina
def w36():
    plaza_set(0, 0, "25"); g = grey_man("gm", 4, 27, 0, expr="smug"); g.pose(0, armR=(85, 0))
    hp = headpos(g); tag_hourglass("hgnina", "NINA", (hp.x + .4, hp.y - 2.6, hp.z - 2.4), s=1.0, empty=True, emit_tag=.6)
    nightlook(); light("w36k", "AREA", (3, 20, 6), 260, hexc("#ffd690"), 3, target=(hp.x, hp.y - 2.6, hp.z - 2))
    t = (hp.x + .4, hp.y - 2.6, hp.z - 1.8); shot("w36", (t[0] + .6, t[1] - 4, t[2] + .5), t, (t[0] + .4, t[1] - 3.2, t[2] + .4), t, lens=45, fstop=2.0)

def w37():
    plaza_set(0, 0, "25"); n = nina("nina", 4.6, 14, 180, expr="shock"); nightlook()
    light("w37k", "AREA", (4, 20, 7), 200, hexc("#ffd690"), 3, target=tuple(headpos(n)))
    face("w37", n, 180, d=6.2, lens=44, push=.8)

# ================================================================== 38-39  « il faut la rembourser »
def w38():
    plaza_set(0, 0, "25", glow=2.0); nf = nf_of("w38"); g = grey_man("gm", 4, 20, 0, expr="talk")
    for k in range(0, nf + 1, 8): g.pose(k / FPS, armR=(40 + 15 * math.sin(k / 5), 10))
    ACT.talk(g, .1, nf / FPS - .2)
    nightlook(); hp = headpos(g)
    shot("w38", (hp.x + 1.4, hp.y - 4.6, 1.2), (hp.x, hp.y, hp.z + .3), (hp.x + 1.0, hp.y - 3.8, 1.4), (hp.x, hp.y, hp.z + .3), lens=24, fstop=3.2)

def w39():
    plaza_set(0, 0, "25"); n = nina("nina", 4.6, 14, 180, expr="terror"); nightlook()
    light("w39k", "AREA", (4, 20, 7), 200, hexc("#ffd690"), 3, target=tuple(headpos(n)))
    face("w39", n, 180, d=5.8, lens=46, push=.9)

# ================================================================== 40-42  une heure
def w40():
    town3(10); nf = nf_of("w40"); c = car("car", -22, -10, 90)
    c.location.y = -10; c.keyframe_insert("location", frame=1); c.location.y = 30; c.keyframe_insert("location", frame=nf)
    rainy((-16, 6, 0), (30, 40), nf); nightlook(expo=-0.45)
    core.card("w40clk", 3, 3, (-12.6, 20, 8), core.img_mat("w40cm", tex_clockface(1, 0, None), emit=1.2), facing="-X")
    shot("w40", (-6, -16, 5), (-18, 14, 4), (-7, -13, 5), (-18, 18, 4), lens=28, fstop=4)

def w41():
    plaza_set(1, 0, None); nf = nf_of("w41"); n = nina("nina", 4.6, 14, 180, expr="confused")
    n.pose(0, head=(-30, 0, 0)); n.pose(nf / FPS * .5, head=(35, 0, 0)); n.pose(nf / FPS, head=(0, 0, 0))
    rainy((2, 14, 0), (30, 30), nf); nightlook()
    shot("w41", (4.6, 34, 9), (4.6, 14, 3), (4.6, 32, 8.4), (4.6, 14, 3), lens=30, fstop=4)

def w42():
    bedroom4(lamp=False); m = mom_sleep("mom", 0, 0, 0, grey3=True); lie(m, -5, 4.6, 2.7)
    light("w42k", "AREA", (-3, 6, 10), 160, hexc(NIGHT_BLUE), 3, target=(-5, 9.5, 3)); indoor(-0.55, world=.08)
    hp = headpos(m); t = (hp.x, hp.y + .5, hp.z + .2)
    shot("w42", (t[0] + 2.4, t[1] - 3.6, t[2] + 4.4), t, (t[0] + 1.8, t[1] - 2.8, t[2] + 3.5), t, lens=42, fstop=2.4)

# ================================================================== 43-44  ce soir
def w43():
    plaza_set(11, 59, None, glow=1.6); nightlook()
    shot("w43", (0, 10, 22), (0, 40, 22), (0, 16, 22), (0, 40, 22), lens=45, fstop=5.6, ease="LINEAR")

def w44():
    bedroom4(); n = nina("nina", 0, 0, 0, expr="scared"); lie(n, -5, 4.6, 2.7)
    light("w44k", "AREA", (-3, 4, 11), 140, hexc(NIGHT_BLUE), 3, target=(-5, 9.5, 3)); indoor(-0.55, world=.08)
    hp = headpos(n); shot("w44", (hp.x + .4, hp.y - 3.2, hp.z + 4.8), tuple(hp), (hp.x + .2, hp.y - 1.4, hp.z + 2.6), tuple(hp), lens=46, fstop=2.0)

SH4 = {k: v for k, v in globals().items() if k[0] == "w" and k[1:].isdigit() and callable(v)}
if __name__ == "__main__":
    for k in (sorted(SH4, key=lambda s: int(s[1:])) if A.SEL == "all" else A.SEL.split(",")):
        core.reset(); A._CTR.clear(); SH4[k]()
