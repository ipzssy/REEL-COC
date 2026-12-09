"""Baron Pistache (ref3) shots. usage: runb.py anim_r3.py <scene,scene|all> [samples]"""
import sys, shutil, glob
sys.path.insert(0, "/tmp/claude-0/s/047975074569/scratchpad/r2bl")
from r3kit import *
from anim3 import checker_mat, headpos, indoor, key_light, sparks, cheer, wc as _wc
import anim3 as A3
_rnd = random

def go3(name, ids):
    nf = nfr3(ids); go(name, nf)
    if os.environ.get("TEST") or os.environ.get("NORENDER"): return
    src = sorted(glob.glob(f"{OUT}/anim/{name}/f_*.png")); k = 0
    for i in ids:
        d = f"{OUT}/anim/r3_{i}"; shutil.rmtree(d, ignore_errors=True); os.makedirs(d)
        for j in range(dur3(i)): shutil.copy(src[k + j], f"{d}/f_{j + 1:04d}.png")
        k += dur3(i)
    print("SPLIT", name, ids, flush=True)

def camk(c, nf, l0, t0, l1, t1, lens0, lens1=None, ease="EASE_IN_OUT"):
    camkeys(c, [(1, l0, t0, lens0), (nf, l1, t1, lens1 or lens0)], ease=ease)

def shot(name, ids, l0, t0, l1, t1, lens=32, fstop=2.8, focus=None, ease="EASE_IN_OUT"):
    nf = nfr3(ids); c = cam(l0, t0, lens=lens, fstop=fstop, focus=focus or t0); camk(c, nf, l0, t0, l1, t1, lens, ease=ease); go3(name, ids)

def face(name, ids, ch, d=4.4, dx=.5, dz=.05, lens=50, push=.6, dzt=-.15):
    hp = headpos(ch); l0 = (hp.x + dx, hp.y - d, hp.z + dz); l1 = (hp.x + dx * .8, hp.y - d + push, hp.z + dz)
    shot(name, ids, l0, (hp.x, hp.y, hp.z + dzt), l1, (hp.x, hp.y, hp.z + dzt), lens=lens, fstop=2.0, focus=tuple(hp))

def town(n=10):
    ground(); road(-22, -400, -22, 400, 18); walkway(-9.5, -400, -9.5, 400, 7)
    for i in range(n): RH.house(f"hs{i}", (1, -40 + i * 21, 0), -90, 20, 11, 2, ("#f6e4bd", "#f8ead0", "#f3ddb3")[i % 3], seed=i + 3, door_side=.4)
    street_props(-12.5, -40, 200, 28, 1)
    for i in range(14): sphere(f"hg{i}", 1.6, (-3.2, -20 + i * 9, 1.4), M("#4caa36", .7), scale=(1.2, 1, .9), seg=14)
    red_roofs()

# ================================================================== 0-4 intro
def r0():
    town(); L = limo("limo", -24, 10, 90, length=26); nf = nfr3([0])
    L.location.y = 60; L.keyframe_insert("location", frame=1); L.location.y = 20; L.keyframe_insert("location", frame=nf)
    env(); shot("r0", [0], (-14, -30, 12), (-18, 30, 3), (-15, -24, 10), (-18, 30, 3), lens=28)

def r1():
    ground(); rng = _rnd.Random(2)
    for k, a in enumerate(["12 300 €", "40 000 €", "3 400 €", "8 900 €", "20 000 €", "65 000 €", "1 250 €"]):
        p = tex_bill(a, R3 + f"/bill{k}.png"); o = plane(f"bill{k}", 3.5, 2.0, (rng.uniform(-3, 3), rng.uniform(-3, 3), .05 + k * .02), core.img_mat(f"billm{k}", p), rot=(0, 0, rng.uniform(-40, 40)))
    env(); shot("r1", [1], (4.5, -11, 8), (0, 0, 0), (3.8, -9.5, 7.2), (0, 0, 0), lens=34, fstop=5)

def r2():
    arena(players=0); indoor(-0.3, world=.8, sun=.0)
    shot("r2", [2], (0, -62, 30), (0, 0, 0), (0, -55, 27), (0, 0, 0), lens=26, fstop=8)

def r3():
    corrugated("wall", (60, .4, 40), (0, 4, 20)); box("fl", (80, 80, .2), (0, 0, -.1), M("#7a7a76", .6), 0)
    core.card("sign", 9, 6, (0, 3.6, 10), core.img_mat("j100", tex_card("JOUEURS\n100", R3 + "/joueurs.png", w=900, h=700, size=170), emit=1.5))
    rng = _rnd.Random(4); nf = nfr3([3]); cols = ["#e43a2a", "#f2b51e", "#3fb24a", "#2f7fe0", "#ff7ad0"]
    for k in range(60):
        o = box(f"cf{k}", (.25, .02, .14), (rng.uniform(-8, 8), rng.uniform(-2, 1), 20), mat("cf" + cols[k % 5], hexc(cols[k % 5]), rough=.5), 0)
        z0 = rng.uniform(14, 22); sp = rng.uniform(4, 8)
        for f in range(1, nf + 1, 3): o.location.z = z0 - sp * f / 30; o.rotation_euler = (f * .2, f * .13 + k, 0); o.keyframe_insert("location", frame=f); o.keyframe_insert("rotation_euler", frame=f)
    indoor(-0.3, world=.8); light("k3", "AREA", (0, -12, 14), 2500, hexc("#ffffff"), 8)
    shot("r3", [3], (3, -30, 10), (0, 3, 10), (2.5, -27, 10), (0, 3, 10), lens=34, fstop=6)

def r4():
    arena(players=0); g = guard("guard", 0, -20, 0)
    ps = [player(f"pl{k}", -4 + (k % 4) * 2.6, -14 + (k // 4) * 3, 0, "%03d" % (10 + k * 7)) for k in range(8)]
    nf = nfr3([4]); t = nf / FPS; mo.walk(g, 0, t, [(0, -14, 0), (0, -22, 0)])
    for k, p in enumerate(ps): mo.walk(p, 0, t, [(p.root.location.x if hasattr(p, "root") else -4 + (k % 4) * 2.6, -8 + (k // 4) * 3, 0), (-4 + (k % 4) * 2.6, -16 + (k // 4) * 3, 0)])
    indoor(-0.3, world=.8)
    shot("r4", [4], (1, -36, 5), (0, -18, 4.5), (1, -33, 5), (0, -20, 4.5), lens=32)

# ================================================================== the Baron
def r5():
    booth(); b = baron("baron", 0, 1, 0, z=1.4); b.pose(0, armL=(60, 10), armR=(60, -10))
    indoor(-0.4, world=.05); face("r5", [5, 6], b, d=16, dz=.4, lens=40, push=1.5, dzt=-2.2)

def r7():
    hall(); b = baron("baron", 0, 10, 0, z=3.0); nf = nfr3([7]); t = nf / FPS
    b.pose(0, armL=(20, 30), armR=(20, -30)); b.pose(t, armL=(80, 60), armR=(80, -60))
    indoor(-0.3, world=.05)
    shot("r7", [7], (0, -12, 6.5), (0, 10, 7.5), (0, -8, 7), (0, 10, 7.5), lens=32, fstop=4)

def r8():
    booth(); b = baron("baron", 0, 1, 0, z=1.4); indoor(-0.3, world=.05)
    face("r8", [8, 9, 10], b, d=5.2, dz=.0, lens=50, push=1.0, dzt=-.45)

def hall(n="hl"):
    """Manor hall: checker floor, red-carpet staircase, chandelier."""
    box(n + "_fl", (80, 80, .2), (0, 0, -.1), checker_mat("hck", .15), 0)
    for k in range(10):
        box(f"{n}_st{k}", (18 - k * .2, 2.0, .6), (0, 14 + k * 2.0, .3 + k * .6), mat("stw", hexc("#e8e2d6"), rough=.4), .05)
        box(f"{n}_cp{k}", (7, 2.02, .62), (0, 14 + k * 2.0, .31 + k * .6), mat("carp", hexc("#a0141e"), rough=.7), .02)
    box(n + "_bw", (80, .5, 40), (0, 36, 20), mat("hwall", hexc("#5a1418"), rough=.6), 0)
    for sx in (-1, 1): box(f"{n}_sw{sx}", (.5, 80, 40), (sx * 26, 0, 20), mat("hwall", hexc("#5a1418"), rough=.6), 0)
    box(n + "_ceil", (80, 80, .4), (0, 0, 30), mat("hceil", hexc("#2a0c0c"), rough=.7), 0)
    for k in range(5): sphere(f"{n}_ch{k}", .5, (-4 + k * 2, 10, 24), mat("chand", hexc("#fff1c8"), emit=hexc("#ffd27a"), estr=10))
    light(n + "_l1", "POINT", (0, 8, 22), 6000, hexc("#ffcf8a"), 2); light(n + "_l2", "AREA", (0, -14, 16), 3500, hexc("#ffd8a8"), 10)

# ================================================================== Malik
def r11():
    town(); nf = nfr3([11]); s = scooter("sc", -24, 30, 0); m = malik("malik", -24, 30.4, 0, expr="content", z=1.2)
    m.root.parent = s; m.root.location = (0, .4, 1.2)
    for f in (1, nf): m.root.keyframe_insert("location", frame=f)
    s.location.y = 40; s.keyframe_insert("location", frame=1); s.location.y = 22; s.keyframe_insert("location", frame=nf)
    env(); shot("r11", [11], (-19, 8, 5), (-24, 30, 4), (-19.5, 4, 5), (-24, 24, 4), lens=30, ease="LINEAR")

def r12():
    ground(); walkway(-200, -8, 200, -8, 6); RH.house("hm", (0, 3, 0), 0, 22, 11, 2, "#f3ddb3", seed=5, door_side=-.4, number=44)
    for k in range(3): sphere(f"bu{k}", 1.7, (-1 + k * 3.2, -5.5, 1.4), M("#3fa83a", .7), seg=14)
    m = malik("malik", -4.6, -6.8, 0, expr="content"); nf = nfr3([12]); t = nf / FPS
    m.pose(0, armR=(30, 0)); m.pose(.5, armR=(90, 10)); m.pose(t, armR=(92, 10))
    BK_ = box("pzbox", (1.8, 1.8, .4), (0, -.5, -2.6), mat("pzb", hexc("#d61e28"), rough=.5), .05, parent=m.piv("armR"))
    env(); shot("r12", [12], (-2, -18, 4.5), (-3.5, -6.8, 4.0), (-2.2, -16.5, 4.4), (-3.5, -6.8, 4.0), lens=34)

def r13():
    ground(); walkway(-200, -8, 200, -8, 6); RH.house("hm", (0, 3, 0), 0, 22, 11, 2, "#f3ddb3", seed=5, door_side=-.4, number=44)
    m = malik("malik", 0, -6.5, 0, expr="worried"); env()
    face("r13", [13, 14], m, d=7.0, lens=46, push=.9, dzt=-.6)

def r15():
    town(); limo("limo", -20, 10, 90, length=26); env()
    shot("r15", [15], (-32, -6, 3), (-20, 14, 3), (-31, -2, 3.2), (-20, 16, 3.2), lens=28)

def r16():
    town(); limo("limo", -15, -4, 90, length=26); env()
    shot("r16", [16], (-36, -20, 9), (-14, 2, 3), (-35, -17, 9), (-14, 3, 3), lens=30)

def r17():
    town(); limo("limo", -21, 12, 90, length=26)
    m = malik("malik", -12, 2, -120, expr="worried"); g = guard("guard", -15.5, 0, 60)
    nf = nfr3([17]); t = nf / FPS; g.pose(0, armL=(30, 0)); g.pose(.6, armL=(85, 0)); g.pose(t, armL=(86, 0))
    box("card", (.9, .05, .6), (0, -.6, -2.6), card_mat("jouecm", tex_card("JOUE.", R3 + "/joue.png")), .02, parent=g.piv("armL"))
    env(); shot("r17", [17], (-2, -16, 6), (-13.5, 2, 4.4), (-3, -14, 6), (-13.5, 2, 4.4), lens=32)

def r18():
    box("tbl", (40, 40, 1), (0, 0, -.5), M("#2a2030", .5), 0)
    core.card("jc", 6, 3.7, (0, 0, 2), card_mat("jouecard", tex_card("JOUE.", R3 + "/joue.png"), emit=.6))
    light("k18", "AREA", (2, -8, 6), 900, hexc("#ffe8c0"), 5); indoor(-0.2, world=.3)
    shot("r18", [18, 19], (3, -19, 3.8), (0, 0, 2), (1.6, -15, 3.2), (0, 0, 2), lens=40, fstop=4)

# ================================================================== hangar / game 1
def r20():
    arena(players=34, seed=2); indoor(-0.3, world=.8)
    shot("r20", [20], (0, -40, 34), (0, 0, 0), (0, -36, 32), (0, 0, 0), lens=30, fstop=8)

def back_numbers(name, ids, num_main, num2, focus_main=True):
    arena(players=0); p1 = player("p1", -2.2, 0, 0, num2, role="bestie"); p2 = malik("malik", 2.2, -.5, 0, outfit="yellow", num=num_main)
    for p in (p1, p2):
        for f in range(0, 60, 15): p.pose(f / 30, armL=(5, 0), armR=(5, 0))
    indoor(-0.3, world=.8); hp = headpos(p2 if focus_main else p1)
    shot(name, ids, (hp.x + .3, hp.y + 8.0, hp.z - .6), (hp.x, hp.y, hp.z - 2.0), (hp.x + .2, hp.y + 6.8, hp.z - .7), (hp.x, hp.y, hp.z - 2.0), lens=40, fstop=2.4)
def r21(): back_numbers("r21", [21, 22], "044", "023", focus_main=False)
def r23(): back_numbers("r23", [23], "044", "023", focus_main=True)

def r24():
    arena(players=22, chairs=12, seed=3)
    core.card("jeu1", 8, 3, (0, -20, 24), card_mat("jeu1m", tex_card("JEU 1", R3 + "/jeu1.png", w=900, h=340, size=200, bg=(250, 240, 210), fg=(30, 20, 10), border=(242, 190, 50)), emit=.4))
    indoor(-0.3, world=.8)
    shot("r24", [24], (0, -44, 30), (0, 0, 2), (0, -40, 27), (0, 0, 2), lens=30, fstop=8)

def r25():
    arena(players=0, chairs=10, seed=4); rng = _rnd.Random(5); nf = nfr3([25]); t = nf / FPS
    for k in range(10):
        a0 = 2 * math.pi * k / 10; p = player(f"rp{k}", 0, 0, 0, "%03d" % rng.randint(2, 99), role=rng.choice(["dad", "bestie", "mom", "host"]), expr="pop_shock")
        pts = [(math.cos(a0 + u) * 16, math.sin(a0 + u) * 16, 0) for u in (0, .5, 1.0)]
        mo.walk(p, 0, t, pts)
    indoor(-0.3, world=.8)
    shot("r25", [25], (-6, -30, 8), (0, 0, 3), (-3, -28, 8), (0, 0, 3), lens=28, fstop=5)

def r26():
    booth(); b = baron("baron", 0, 1, 0, z=1.4); nf = nfr3([26]); t = nf / FPS
    b.pose(0, armR=(30, -10)); b.pose(.4, armR=(170, -10)); b.pose(t, armR=(172, -10))
    indoor(-0.4, world=.05); face("r26", [26], b, d=12, dz=-.3, lens=38, push=.8, dzt=-1.0)

def r27():
    arena(players=0, chairs=0, seed=4); chair("dch", -1.6, -8.4, 90, "#2f7fe0"); m = malik("malik", -6, -10, 60, outfit="yellow", expr="pop_shock"); nf = nfr3([27]); t = nf / FPS
    m.pose(0, armL=(170, 0), armR=(170, 0))
    for f, (x, y, z, rx) in enumerate([(-6, -10, 0, 0), (-4.5, -9.2, 1.6, -40), (-3, -8.5, .6, -80)]):
        pass
    r = m.coll.objects[0] if False else None
    root = next(o for o in bpy.data.objects if o.name.startswith("malik") and o.parent is None and o.type == "EMPTY")
    for f, (x, y, z, rx) in ((1, (-8, -10, 0, 0)), (nf // 2, (-8.2, -9.6, 1.8, 50)), (nf, (-7.6, -9.4, 2.6, 80))):
        root.location = (x, y, z); root.rotation_euler.x = math.radians(rx); root.keyframe_insert("location", frame=f); root.keyframe_insert("rotation_euler", frame=f)
    indoor(-0.3, world=.8)
    shot("r27", [27], (-5.5, -27, 4.6), (-5.5, -9, 2.4), (-5.0, -25.5, 4.4), (-4.6, -8.8, 2.4), lens=30)

def r28():
    arena(players=0, chairs=10, seed=4); o = odette("odette", 0, -8, 0, expr="smug"); indoor(-0.3, world=.8)
    face("r28", [28], o, d=6.2, lens=46, push=.7, dzt=-.6)

def sit(ch, z):
    e = core.empty(ch.name + "_sit", (0, 0, z)); ch.root.parent = e; return e

def r29():
    arena(players=0, chairs=0, seed=4); cols = ["#e43a2a", "#ff7a2a", "#f2b51e", "#3fb24a", "#2f7fe0", "#9a4fd0"]; rng = _rnd.Random(6)
    for k in range(6):
        chair(f"c{k}", -10 + k * 4, 0, 180, cols[k]); p = player(f"sp{k}", -10 + k * 4, .2, 180, "%03d" % rng.randint(2, 99), role=rng.choice(["dad", "bestie", "mom"]), expr="content")
    indoor(-0.3, world=.8)
    shot("r29", [29], (-12, -14, 6), (-2, 0, 3), (-10, -13, 6), (-1, 0, 3), lens=28, fstop=5)

def r30():
    arena(players=0, chairs=0, seed=4); chair("ch", 0, 0, 0, "#2f7fe0")
    o = odette("odette", 0, .1, 0, expr="smug"); m = malik("malik", 0, -1.2, 0, outfit="yellow", expr="pop_shock")
    sit(o, -0.4); sit(m, 1.2); m.pose(0, armL=(120, 30), armR=(120, -30))
    indoor(-0.3, world=.8)
    shot("r30", [30, 31], (5, -11, 5), (0, -.5, 3.6), (4.4, -10, 5), (0, -.5, 3.6), lens=34)

def r32():
    booth(); b = baron("baron", 0, 1, 0, z=1.4); b.pose(0, armL=(70, 20), armR=(70, -20)); indoor(-0.4, world=.05)
    face("r32", [32, 33], b, d=13, dz=-.2, lens=38, push=.6, dzt=-1.0)

def r34():
    arena(players=0, seed=4); m = malik("malik", 0, -6, 0, outfit="yellow", expr="smile"); indoor(-0.3, world=.8)
    face("r34", [34], m, d=7.5, lens=40, push=1.0, dzt=-.7)

# ================================================================== game 2: pillow fight over jelly
def jelly_set():
    box("pool", (40, 30, .4), (0, 0, -1), mat("jelly", hexc(JELLY), rough=.08, coat=1.0), .3)
    rng = _rnd.Random(8)
    for k in range(40): sphere(f"jb{k}", rng.uniform(.3, .9), (rng.uniform(-18, 18), rng.uniform(-13, 13), -.8), mat("jelly2", hexc("#e0283a"), rough=.05, coat=1), scale=(1, 1, .5), seg=12)
    for k in range(14): sphere(f"str{k}", .45, (rng.uniform(-16, 16), rng.uniform(-12, 12), -.4), mat("strw", hexc("#d4141e"), rough=.3), scale=(1, 1, 1.2), seg=12)
    box("beam", (40, 1.6, 1.2), (0, 0, 6), mat("beamw", hexc("#f4f0e8"), rough=.4), .1)
    for sx in (-1, 1): box(f"bp{sx}", (1.2, 1.2, 7), (sx * 18, 0, 2.5), mat("beamw", hexc("#f4f0e8"), rough=.4), .1)
    corrugated("wall", (80, .4, 40), (0, 18, 20)); box("fl", (120, 120, .2), (0, 0, -1.4), M("#5a5a58", .6), 0)
    core.card("neon", 18, 8, (0, 17.6, 18), card_mat("neon2", tex_neon("JEU 2\nBATAILLE DE POLOCHON", R3 + "/neon2.png"), emit=2.5))
    light("kj", "AREA", (0, -16, 20), 6000, hexc("#fff0e0"), 14); light("kp", "POINT", (0, 14, 16), 2500, hexc("#ff60c0"), 3)

def pillow(ch, arm="armR"):
    return box(ch.name + "_pil", (1.8, .9, 1.2), (0, -.4, -2.9), mat("pillow", hexc("#f6f2ea"), rough=.7), .4, parent=ch.piv(arm))

def r35():
    jelly_set(); indoor(-0.3, world=.6)
    shot("r35", [35, 36], (-6, -22, 12), (0, 10, 12), (-2, -20, 9), (0, 0, 6), lens=28, fstop=6)

def r37():
    jelly_set(); indoor(-0.3, world=.6)
    shot("r37", [37], (-4, -8, 4), (0, 2, -.6), (4, -8, 3.6), (0, 2, -.6), lens=30, fstop=3, ease="LINEAR")

def r38():
    jelly_set(); o = odette("odette", 0, 0, 0, expr="smug", z=6.6); indoor(-0.3, world=.6)
    face("r38", [38], o, d=6.2, lens=46, push=.6, dzt=-.6)

def r39():
    box("bg", (40, 1, 40), (0, 6, 0), mat("dkbg", hexc("#2a2228"), rough=.6), 0)
    G = mat("pin", hexc("#e8e8ee"), rough=.1, metal=1); nf = nfr3([39, 40])
    pv = core.empty("pinr", (0, 0, 0))
    cyl("pin1", .06, 5, (0, 0, 0), G, 12, rot=(0, 90, 0), parent=pv); cyl("pin2", .06, 4.6, (-.2, 0, .45), G, 12, rot=(0, 85, 0), parent=pv)
    sphere("pinh", .35, (2.6, 0, .2), mat("pinhead", hexc("#f2c21e"), rough=.3, metal=.6), parent=pv)
    pv.rotation_euler = (0, 0, math.radians(-25)); pv.keyframe_insert("rotation_euler", frame=1); pv.rotation_euler = (0, 0, math.radians(5)); pv.keyframe_insert("rotation_euler", frame=nf)
    light("glint", "POINT", (-2.4, -1, .6), 1500, hexc("#ffffff"), .2); light("k39", "AREA", (2, -6, 5), 4000, hexc("#ffe0c0"), 4); light("k39b", "AREA", (-3, -4, -2), 1500, hexc("#c8d8ff"), 4)
    indoor(0.2, world=.6)
    shot("r39", [39, 40], (0, -7, 1.5), (0, 0, .2), (0, -6, 1.3), (0, 0, .2), lens=40, fstop=2.2)

def r41():
    jelly_set(); nf = nfr3([41, 42]); t = nf / FPS; rng = _rnd.Random(9)
    team = []
    for k in range(3):
        p = player(f"tm{k}", 4 + k * 2.6, 0, 90, "%03d" % rng.randint(2, 99), role=rng.choice(["dad", "bestie"]), z=6.6, expr="angry"); pillow(p); team.append(p)
        p.pose(0, armR=(60, 0)); p.pose(t * .4, armR=(150, 0)); p.pose(t, armR=(80, 0))
    o = odette("odette", -2.4, 0, -90, expr="smug", z=6.6); m = malik("malik", -5, 0, -90, outfit="yellow", z=6.6, expr="content"); pillow(m)
    o.pose(0, armL=(80, 0)); o.pose(t, armL=(85, 0))
    F = mat("feather", hexc("#ffffff"), rough=.6); f0 = int(nf * .35)
    for k in range(70):
        s_ = box(f"fe{k}", (.35, .05, .15), (4, 0, 9), F, 0); a = rng.uniform(0, 2 * math.pi); r = rng.uniform(2, 9); zz = rng.uniform(-2, 6)
        for f in range(1, nf + 1, 3):
            u = max(0, (f - f0) / (nf - f0))
            s_.location = (5 + math.cos(a) * r * u, math.sin(a) * r * u * .6, 9 + zz * u - 3 * u * u); s_.rotation_euler = (f * .3 + k, f * .2, k)
            s_.keyframe_insert("location", frame=f); s_.keyframe_insert("rotation_euler", frame=f)
    indoor(-0.3, world=.6)
    shot("r41", [41, 42], (-3, -15, 10), (2, 0, 9), (-2, -13, 10), (2.5, 0, 9), lens=30, fstop=4)

def r43():
    jelly_set(); nf = nfr3([43]); t = nf / FPS; rng = _rnd.Random(10)
    for k in range(3):
        p = player(f"tm{k}", 4 + k * 2.6, 0, 90, "%03d" % rng.randint(2, 99), role=rng.choice(["dad", "bestie"]), z=6.6, expr="pop_shock")
        root = sit(p, 6.6)
        for f, (z, ry) in ((1, (6.6, 0)), (int(nf * .3), (6.8, 30)), (nf, (-1.5, 90))):
            root.location.z = z; root.keyframe_insert("location", frame=f)
        p.pose(0, armL=(150, 20), armR=(150, -20))
    indoor(-0.3, world=.6)
    shot("r43", [43], (-2, -16, 8), (6, 0, 5), (-1, -14, 7), (6, 0, 3), lens=30, fstop=4)

# ================================================================== game 3: hide and seek in the manor
def r44():
    hall(); nf = nfr3([44]); t = nf / FPS; rng = _rnd.Random(11)
    for k in range(7):
        p = player(f"hp{k}", -8 + k * 2.6, -4, 0, "%03d" % rng.randint(2, 99), role=rng.choice(["dad", "bestie", "mom", "host"]), expr="scared")
        x = -8 + k * 2.6; mo.walk(p, 0, t, [(x, -6, 0), (x + rng.uniform(-6, 6), 8 + rng.uniform(0, 4), 0)])
    core.card("jeu3", 6, 2.2, (0, 35.6, 20), card_mat("jeu3m", tex_card("JEU 3", R3 + "/jeu3.png", w=900, h=340, size=200, bg=(250, 240, 210), fg=(30, 20, 10)), emit=.5))
    indoor(-0.3, world=.05)
    light("k44", "AREA", (0, -10, 14), 6000, hexc("#ffd8a8"), 14)
    shot("r44", [44], (0, -16, 6.5), (0, 8, 6.5), (0, -13, 6.5), (0, 8, 6.5), lens=28, fstop=5)

def r45():
    hall(); b = baron("baron", 0, 4, 0); b.pose(0, armL=(60, 20)); indoor(-0.3, world=.05)
    face("r45", [45], b, d=9, dz=-.5, lens=36, push=.8, dzt=-1.4)

def clock_set(label=None):
    box("cw", (40, 1, 40), (0, 2, 0), mat("cwall", hexc("#3a1208"), rough=.6), 0)
    cyl("clockrim", 5.4, .6, (0, 0, 0), mat("crim", hexc("#c9952e"), rough=.25, metal=1), 64, rot=(90, 0, 0))
    core.card("cface", 9.6, 9.6, (0, -.35, 0), core.img_mat("cfm" + str(label), tex_clock(label=label)))
    G = mat("hands", hexc("#1a1208"), rough=.3)
    hpv = core.empty("hpv", (0, -.5, 0)); box("hh", (.28, .05, 2.6), (0, 0, 1.2), G, .02, parent=hpv)
    mpv = core.empty("mpv", (0, -.55, 0)); box("mh", (.18, .05, 3.8), (0, 0, 1.8), G, .02, parent=mpv)
    light("kc", "AREA", (2, -9, 4), 1400, hexc("#ffd8a0"), 6)
    return hpv, mpv

def r46():
    hpv, mpv = clock_set(); nf = nfr3([46, 47, 48])
    hpv.rotation_euler.y = math.radians(-8); mpv.rotation_euler.y = math.radians(-35)
    mpv.keyframe_insert("rotation_euler", frame=1); mpv.rotation_euler.y = math.radians(-25); mpv.keyframe_insert("rotation_euler", frame=nf)
    indoor(-0.3, world=.1)
    shot("r46", [46, 47, 48], (-3, -14, 2), (0, 0, 1), (-1.5, -11, 1.5), (0, 0, 1.5), lens=36, fstop=3)

def r62():
    hpv, mpv = clock_set("23H59"); hpv.rotation_euler.y = math.radians(-2); mpv.rotation_euler.y = math.radians(-6); indoor(-0.3, world=.1)
    shot("r62", [62], (0, -10, 0), (0, 0, 0), (0, -8.6, .3), (0, 0, .4), lens=40, fstop=4)

def r63():
    box("blk", (10, 10, .1), (0, 0, 0), M("#000000", 1), 0); indoor(-8, world=0, sun=0)
    shot("r63", [63], (0, -10, 2), (0, 0, 0), (0, -10, 2), (0, 0, 0), lens=40)

def wardrobe(n="wd", open_keys=None):
    W = mat("wdw", hexc("#4a2412"), rough=.5)
    box(n + "_back", (8, .4, 12), (0, 3, 6), W, .05); box(n + "_top", (8.4, 4.4, .5), (0, 1, 12.2), W, .1)
    for sx in (-1, 1): box(f"{n}_side{sx}", (.4, 4.4, 12), (sx * 4, 1, 6), W, .05)
    box(n + "_bot", (8, 4.4, .4), (0, 1, .2), W, .05); cyl(n + "_rod", .1, 7.6, (0, 1, 10.5), mat("rod", hexc("#c9952e"), metal=1, rough=.3), 8, rot=(0, 90, 0))
    cols = ["#7a1418", "#1e3f2a", "#2a2a5a", "#5a3a1a", "#7a1418", "#1e3f2a"]
    for k, x in enumerate((-3, -2.1, 2.1, 3.0, -1.2, 1.2)): box(f"{n}_coat{k}", (.8, 3, 6), (x, 1, 7.2), mat("coat" + cols[k], hexc(cols[k]), rough=.8), .3)
    door = box(n + "_sdoor", (2.4, .2, 7), (0, 2.75, 4.2), mat("sdoor", hexc("#2a140a"), rough=.5), .05)
    bpy.ops.mesh.primitive_plane_add(size=1, location=(0, 2.9, 4.2), rotation=(math.radians(90), 0, 0)); gl = bpy.context.active_object
    gl.scale = (2.3, 6.8, 1); gl.data.materials.append(mat("doorlight", hexc("#ffd080"), emit=hexc("#ffb040"), estr=8))
    pv = core.empty(n + "_dpv", (-4, -1.2, 0))
    box(n + "_door", (4, .3, 12), (2, 0, 6), W, .05, parent=pv)
    if open_keys:
        for f, a in open_keys: pv.rotation_euler.z = math.radians(a); pv.keyframe_insert("rotation_euler", frame=f)
    return door

def r49():
    box("rm", (40, .4, 30), (0, 4, 15), mat("hwall", hexc("#5a1418"), rough=.6), 0); box("fl", (40, 40, .2), (0, 0, -.1), checker_mat("hck", .15), 0)
    wardrobe(open_keys=[(1, -100), (nfr3([49]), -100)])
    m = malik("malik", 0, 1.5, 0, outfit="yellow", expr="worried"); indoor(-0.4, world=.05); light("k49", "AREA", (3, -10, 9), 5000, hexc("#ffd8a8"), 6)
    shot("r49", [49], (2, -11, 6.5), (0, 1, 5.5), (1.5, -9.5, 6.2), (0, 1, 5.5), lens=32)

def r50():
    box("fl", (40, 40, .2), (0, 0, -.1), checker_mat("hck", .15), 0); nf = nfr3([50, 51, 52])
    door = wardrobe(open_keys=[(1, -100)]); door.location.x = 0; door.keyframe_insert("location", frame=1); door.keyframe_insert("location", frame=int(nf * .3))
    door.location.x = 2.6; door.keyframe_insert("location", frame=nf)
    L = light("bl", "POINT", (0, 3.6, 5), 0, hexc("#ffb040"), .5); key_light([(1, 0), (int(nf * .3), 0), (nf, 2500)], L)
    indoor(-0.6, world=.05); light("k50", "AREA", (2, -8, 8), 2500, hexc("#ffd8a8"), 5)
    shot("r50", [50, 51, 52], (1, -5, 6), (0, 2.5, 5.5), (.5, -2, 5.6), (0, 2.5, 5.2), lens=30)

def office():
    box("ofl", (40, 40, .2), (0, 0, -.1), checker_mat("ock", .2, c1=(.25, .1, .06), c2=(.08, .03, .02)), 0)
    core.card("dwall", 20, 20, (0, 6, 10), core.img_mat("dwm", tex_debt_wall()))
    box("ow", (40, .4, 30), (0, 6.3, 15), mat("owall", hexc("#2a1208"), rough=.6), 0)
    box("odesk", (8, 3.6, 3.4), (0, 0, 1.7), mat("odesk", hexc("#1e4a26"), rough=.35), .1)
    for k in range(4): box(f"bk{k}", (2.2, 1.6, .5), (-2.4, .2, 3.65 + k * .5), mat("book" + str(k), hexc(["#c9a06a", "#e0d4b0", "#8a5a2a", "#d8c8a0"][k]), rough=.6), .05)
    cyl("mics", .12, 1.8, (1.6, 0, 4.3), mat("mic", hexc("#1a1a1a"), rough=.3, metal=.6), 10); sphere("mich", .4, (1.6, 0, 5.3), mat("micg", hexc("#3a3a3a"), rough=.4, metal=.7), scale=(1, 1, 1.3))
    light("ol", "AREA", (0, -10, 14), 2500, hexc("#ffd8a8"), 10); light("ol2", "POINT", (0, -2, 8), 600, hexc("#ffb060"), 1)

def r53():
    office(); indoor(-0.3, world=.05)
    shot("r53", [53], (-6, -16, 7), (0, 3, 6), (-5, -13, 7), (0, 3, 6), lens=28, fstop=4)

def r54():
    office(); indoor(-0.3, world=.05)
    shot("r54", [54], (-4, -2, 6), (-4, 6, 6), (4, -2, 9), (4, 6, 9), lens=34, fstop=4, ease="LINEAR")

def r55():
    office(); indoor(-0.3, world=.05); L = light("red", "POINT", (0, 3, 18), 0, hexc("#ff2020"), 1); nf = nfr3([55, 56, 57]); key_light([(1, 200), (nf, 1500)], L)
    shot("r55", [55, 56, 57], (0, -12, 17.0), (0, 6, 17.0), (0, -10, 16.8), (0, 6, 16.8), lens=24, fstop=5)

def r58():
    hall(); b = baron("baron", 0, 4, 0, mask=True); nf = nfr3([58]); t = nf / FPS
    b.pose(0, armL=(20, 0), armR=(20, 0)); b.pose(t * .5, armL=(90, 50), armR=(90, -50)); b.pose(t, armL=(90, 50), armR=(90, -50))
    indoor(-0.3, world=.05); face("r58", [58], b, d=8, dz=-.4, lens=36, push=.5, dzt=-1.3)

def r59():
    office(); m = malik("malik", 0, -4, 0, outfit="yellow", expr="pop_shock"); indoor(-0.3, world=.05)
    face("r59", [59, 60], m, d=4.0, lens=46, push=.7, dzt=-.5)

def r61():
    hall(); nf = nfr3([61]); t = nf / FPS; rng = _rnd.Random(12)
    for k in range(3):
        p = player(f"wk{k}", -6 + k * 6, -4 + k * 2, 0, "%03d" % rng.randint(2, 99), role=rng.choice(["dad", "bestie"]), expr="sad")
        root = sit(p, -1.4)
        for f in range(0, nf + 1, 6): p.pose(f / 30, armR=(60 + 20 * math.sin(f / 4 + k), 0))
        box(f"bucket{k}", (1.2, 1.2, 1.2), (-6 + k * 6 + 2, -6 + k * 2, .6), M("#3a6ab0", .4), .1)
    indoor(-0.3, world=.05)
    shot("r61", [61], (-10, -18, 12), (0, 0, 1), (-8, -16, 11), (0, 0, 1), lens=28, fstop=5)

def r64():
    box("dk", (40, 40, .2), (0, 0, -.1), M("#0a0606", .8), 0); wardrobe(open_keys=[(1, 0), (nfr3([64]), -70)])
    b = baron("baron", 0, -4, 0, mask=False, expr="smug"); indoor(-1.2, world=.02); light("crack", "AREA", (0, -9, 6), 300, hexc("#ffb060"), 3)
    face("r64", [64], b, d=3.6, lens=40, push=.3)

def r65():
    hall(); b = baron("baron", 0, 4, 0, mask=True); indoor(-0.3, world=.05)
    face("r65", [65, 66], b, d=5.6, lens=50, push=.6, dzt=-.6)

def r67():
    hall(); nf = nfr3([67, 68]); t = nf / FPS
    b = baron("baron", 2.2, 4, 90 + 180 - 180 - 90 + 90, mask=True); m = malik("malik", -2.2, 4, -90, outfit="yellow", expr="smug")
    m.pose(0, armL=(30, 0)); m.pose(.5, armL=(85, 0)); m.pose(t, armL=(86, 0))
    box("dossier", (1.4, .1, 1.8), (0, -.4, -2.7), mat("doss", hexc("#e8d8a0"), rough=.6), .02, parent=m.piv("armL"))
    indoor(-0.3, world=.05)
    shot("r67", [67, 68], (-2, -17, 6), (0, 4, 4.4), (-1.6, -15, 6), (0, 4, 4.4), lens=32)

def r69():
    hall(); m = malik("malik", 0, 4, 0, outfit="yellow", expr="smile"); indoor(-0.3, world=.05)
    face("r69", [69, 70], m, d=4.0, lens=46, push=.6, dzt=-.5)

def r71():
    office(); m = malik("malik", -3, -3, 20, outfit="yellow", expr="smug"); indoor(-0.3, world=.05)
    face("r71", [71], m, d=4.2, dx=-1.2, lens=44, push=.5, dzt=-.3)

def r72():
    office(); indoor(-0.4, world=.05)
    shot("r72", [72, 73], (5.2, -7.5, 6.4), (1.6, 0, 4.9), (4.6, -6.5, 6.2), (1.6, 0, 4.9), lens=40, fstop=2.8)

def r74():
    hall(); rng = _rnd.Random(13)
    for k in range(16):
        x = -14 + (k % 8) * 4; y = 16 + (k // 8) * 4; z = .6 * ((y - 14) / 2) + .3
        player(f"lp{k}", x, y, 0, "%03d" % rng.randint(2, 99), role=rng.choice(["dad", "bestie", "mom", "host"]), z=z, expr="pop_shock")
    indoor(-0.3, world=.05)
    shot("r74", [74, 75], (0, 3, 6), (0, 22, 8), (0, 5, 6.3), (0, 22, 8), lens=28, fstop=5)

def r76():
    hall(); b = baron("baron", 0, 4, 0, mask=False, expr="pop_shock"); indoor(-0.3, world=.05)
    m_ = core.card("maskfall", 1.18, 1.18, (0, 2.4, 3.5), core.img_mat("smiley_m", tex_smiley(), emit=1.2))
    nf = nfr3([76, 77]); m_.keyframe_insert("location", frame=1); m_.location.z = .2; m_.rotation_euler.x = math.radians(170); m_.keyframe_insert("location", frame=nf); m_.keyframe_insert("rotation_euler", frame=nf)
    face("r76", [76, 77], b, d=4.0, lens=44, push=.4)

def r78():
    town(); L = limo("limo", -16, 0, 90, length=26)
    core.card("saisi", 6, 2, (-16 - 3.25, 2, 4.8), card_mat("saisim", tex_card("SAISI", R3 + "/saisi.png", w=900, h=300, size=200, bg=(20, 4, 6), fg=(255, 40, 40), border=(255, 40, 40)), emit=3), facing="-X")
    env(); shot("r78", [78, 79], (-30, -4, 4), (-16, 0, 3.6), (-29, -3, 4), (-16, 1, 3.6), lens=30)

def r80():
    arena(players=0, seed=5); rng = _rnd.Random(14); nf = nfr3([80, 81])
    for k in range(18):
        p = player(f"cp{k}", -12 + (k % 6) * 4.6, -6 + (k // 6) * 4, 0, "%03d" % rng.randint(2, 99), role=rng.choice(["dad", "bestie", "mom", "host", "crush"]), expr=rng.choice(["joy", "toothy", "grin"]))
        cheer(p, nf, ph=k)
    GL = mat("conf", hexc("#ffffff"), emit=hexc("#ffd040"), estr=3)
    indoor(-0.3, world=.8)
    shot("r80", [80, 81], (0, -22, 9), (0, 0, 4), (0, -20, 8.5), (0, 0, 4), lens=28, fstop=5)

def r82():
    arena(players=0, seed=5); m = malik("malik", 0, -6, 0, outfit="yellow", expr="joy"); cheer(m, nfr3([82, 83])); indoor(-0.3, world=.8)
    face("r82", [82, 83], m, d=7, lens=36, push=.5, dzt=-.8)

def r84():
    town(); nf = nfr3([84]); s = scooter("sc", -24, 30, 180); b = baron("baron", -24, 29.6, 180, mask=False, expr="sad", suit="#d81e28", z=1.2)
    root = next(x for x in bpy.data.objects if x.name.startswith("baron") and x.parent is None and x.type == "EMPTY")
    for o in (s, root):
        o.location.y = 10 + (o.location.y - 30); o.keyframe_insert("location", frame=1); o.location.y += 14; o.keyframe_insert("location", frame=nf)
    env(); shot("r84", [84], (-18, 2, 5), (-24, 14, 4), (-18.5, 4, 5), (-24, 22, 4), lens=30, ease="LINEAR")

def r85():
    town(); s = scooter("sc", -10, 6, 180); b = baron("baron", -10, 5.6, 180, mask=False, expr="sad", suit="#d81e28", z=1.2)
    m = malik("malik", -6.5, 2, -150, outfit="red", expr="smug"); env()
    shot("r85", [85], (-2, -12, 5), (-8.5, 4, 4.4), (-2.4, -10.5, 5), (-8.5, 4, 4.4), lens=32)

def r86():
    town(); limo("limo", -24, 10, 90, col="#e0b03a", gold=True, length=26); env()
    shot("r86", [86], (-44, -16, 5), (-24, 10, 3), (-43, -13, 5), (-24, 12, 3), lens=28)

def r87():
    town(); limo("limo", -18, 4, 90, col="#e0b03a", gold=True, length=26)
    o = odette("odette", -18, 4, 90 - 180, outfit="red", expr="content", z=3.6); nf = nfr3([87]); t = nf / FPS
    for f in range(0, nf + 1, 5): o.pose(f / 30, armR=(160 + 15 * math.sin(f / 3), 20))
    env(); shot("r87", [87], (-29, 0, 7.5), (-18, 4, 7.5), (-27.6, .5, 7.5), (-18, 4, 7.5), lens=38)

def r88():
    town(); o = odette("odette", -18, 4, 0, outfit="red", expr="wink", z=0.0); env()
    face("r88", [88, 89], o, d=3.8, lens=46, push=.5)

def r90():
    town(); limo("limo", -18, 4, 90, col="#e0b03a", gold=True, length=26)
    core.card("doorsmile", 1.6, 1.6, (-21.32, 4, 3.0), core.img_mat("smiley_d", tex_smiley(), emit=.15), facing="-X"); env()
    shot("r90", [90, 91], (-29, -3, 3.6), (-21.3, 4, 3.0), (-27.6, -1.8, 3.5), (-21.3, 4, 3.0), lens=40, fstop=3.5)

def r92():
    box("seat", (20, 10, 2), (0, 0, -1), mat("seat", hexc("#b01420"), rough=.45, coat=.3), .6)
    for k in range(9):
        o = plane(f"jc{k}", 2.2, 1.37, (k * .06, k * .04, .02 + k * .012), core.img_mat("jcardp", tex_card("JOUE.", R3 + "/joue.png")), rot=(0, 0, 18 + k * 5))
    light("k92", "AREA", (3, -4, 7), 700, hexc("#ffe0b0"), 4); indoor(-0.2, world=.3)
    shot("r92", [92, 93], (1.5, -5, 6), (.2, 0, 0), (1.0, -3.8, 4.6), (.2, 0, 0), lens=36, fstop=3.2)

def r94():
    box("bgw", (40, .4, 30), (0, 3, 10), mat("bgw", hexc("#f3e8d4"), rough=.6), 0)
    core.card("jcb", 8, 5, (0, 0, 5), card_mat("jouecard2", tex_card("JOUE.", R3 + "/joue.png"), emit=.4))
    light("k94", "AREA", (0, -10, 8), 1500, hexc("#ffffff"), 8); env()
    shot("r94", [94, 95], (0, -26, 5), (0, 0, 5), (0, -22, 5), (0, 0, 5), lens=34, fstop=5)

SH3 = {k: v for k, v in globals().items() if k[0] == "r" and k[1:].isdigit() and callable(v)}
if __name__ == "__main__":
    for k in (sorted(SH3, key=lambda s: int(s[1:])) if A.SEL == "all" else A.SEL.split(",")):
        core.reset(); A._CTR.clear(); SH3[k]()
