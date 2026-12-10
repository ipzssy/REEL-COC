"""Vidéo 5 « La maison qui rétrécit » : plans. usage: runb.py anim_v5.py <h0,h1|all> [samples]
Découpage calculé sur les durées réelles de la narration (v5/timing.json) ; sinon estimation par nombre de mots."""
import sys, math
sys.path.insert(0, "/tmp/claude-0/s/047975074569/scratchpad/r2bl")
from v5kit import *
from mathutils import Vector
from rbx import acting as ACT
from anim3 import cheer
import anim as A
import random as _rnd
from v5cuts import SHOTS, make_cuts
CUTS = make_cuts(); IDX = {n: i for i, (n, _, _) in enumerate(SHOTS)}
def nf_of(name): i = IDX[name]; return CUTS[i + 1] - CUTS[i]
def ex(ch, t, name): ACT.face(ch, t, expr=name)

def shot(name, l0, t0, l1, t1, lens=32, fstop=2.8, focus=None, ease="EASE_IN_OUT", lens1=None):
    nf = nf_of(name); c = cam(l0, t0, lens=lens, fstop=fstop, focus=focus or t0)
    camkeys(c, [(1, l0, t0, lens), (nf, l1, t1, lens1 or lens)], ease=ease); go("v5_" + name, nf)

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

def crowd(xs, ys, rot, seed=0, expr="content", every=1):
    out = []; k = 0
    for y in ys:
        for x in xs:
            k += 1
            if k % every: continue
            out.append(person(f"cr{k}", x + _rnd.Random(seed + k).uniform(-.6, .6), y, rot + _rnd.Random(seed * 3 + k).uniform(-15, 15), seed + k, expr=expr))
    return out

def dusk(expo=-0.5):
    env(sun_az=-80); bpy.context.scene.view_settings.exposure = expo
    light("dusk_fill", "SUN", (0, 0, 50), 1.4, hexc(DUSK), 0, rot=(70, 0, -60))

def keylight(n, loc, tgt, power):
    light(n, "AREA", loc, power, hexc("#fff0dc"), 3, target=tgt)

LY = STREET_Y0 + 3 * 22         # Léo's house y on the street (front faces -X at x=1)

# ================================================================== 0-2  la règle
def h0():
    lies_street(); env()
    shot("h0", (-70, -70, 46), (0, 40, 8), (-56, -48, 40), (0, 46, 8), lens=30, fstop=11)

def h1():
    lies_street(mansion=False); env(); nf = nf_of("h1")
    h = scaled_house("liar_h", (1, -100, 0), -90, .9, tint="#e8c9a0", seed=12)
    keyscale(h, [(1, .9), (int(nf * .45), .9), (int(nf * .62), .84), (nf, .84)])
    m = person("liar", -3.5, -90, -90, 7, expr="smug"); m.pose(0, armR=(30, 0)); m.pose(nf / FPS * .4, armR=(70, -10))
    ex(m, nf / FPS * .55, "shock")
    shot("h1", (-30, -112, 10), (0, -92, 8), (-28, -108, 9.5), (0, -92, 8), lens=28, fstop=5.6)

def h2():
    lies_street(mansion=False); env(); nf = nf_of("h2")
    core.card("ruler", 1.4, 8.2, (-.05, -96, 6.0), core.img_mat("rulm", tex_ruler(), emit=.1), facing="-X")
    mk = box("mark", (.1, 2.4, .18), (-.15, -96, 9.6), mat("markr", hexc("#e8282a"), emit=hexc("#e8282a"), estr=1.5), .02)
    for f, z in ((1, 9.6), (int(nf * .4), 9.6), (int(nf * .6), 9.12), (nf, 9.12)):
        mk.location.z = z; mk.keyframe_insert("location", frame=f)
    shot("h2", (-6.5, -96, 9.4), (0, -96, 9.3), (-5.8, -96, 9.3), (0, -96, 9.2), lens=50, fstop=4)

# ================================================================== 3-4  tout le monde dit la vérité
def h3():
    import rbakery as RB
    RB.interior("bk"); indoor(-0.1, world=.3)
    b = actor("baker", "dad", 3.0, 8, -90, top="#f6f6f6", bot="#f6f6f6", hair="#2a1d12", expr="worried", counter=False, skin="#e8b48c")
    for k in range(5): RB.pastry(f"pain{k}", "baguette" if k % 2 else "croissant", (-.4, 5 + k * 1.4, 2.9))
    core.card("dhier", 2.8, 1.1, (-.3, 6.4, 3.7), core.img_mat("dhierm", tex_sign("PAIN D'HIER", bg=(255, 248, 220), fg=(200, 40, 30), size=110), emit=.3), facing="-X")
    b.pose(0, armL=(60, 10)); b.pose(nf_of("h3") / FPS, armL=(80, 10))
    keylight("h3k", (-8, 4, 7), (3, 9, 4.6), 260)
    shot("h3", (-12, 5.5, 6.2), (1.0, 7.4, 4.3), (-10.5, 5.8, 6.0), (1.0, 7.4, 4.3), lens=28, fstop=3.2)

def h4():
    home_room("hk", tiny=False, table=False); indoor(-0.15, world=.25); nf = nf_of("h4")
    V = mat("vase", hexc("#3a7ad8"), rough=.2, coat=.6)
    for k in range(7): box(f"shard{k}", (.7, .5, .12), (-1 + (k % 4) * .7, -.5 + (k // 4) * .8, .1), V, .05, rot=(0, 0, k * 37))
    ks = [kid("k1", -2.6, 2, 0, 3, expr="worried"), kid("k2", 0, 2.4, 0, 8, expr="sad_tear"), kid("k3", 2.6, 2, 0, 15, expr="worried")]
    ks[1].pose(0, armR=(40, 0)); ks[1].pose(nf / FPS * .35, armR=(170, 10)); ks[1].pose(nf / FPS, armR=(170, 10))
    keylight("h4k", (0, -10, 7), (0, 2, 4), 300)
    shot("h4", (0, -17, 5.0), (0, 1.5, 3.0), (0, -15, 4.8), (0, 1.5, 3.0), lens=30, fstop=3.2)

# ================================================================== 5-8  Léo et sa minuscule maison
def h5():
    lies_street(mansion=False); env(); l = malo("leo", -6, LY, -90, expr="sad")
    face("h5", l, -90, d=6.0, lens=44)

def h6():
    lies_street(mansion=False); env(); l = malo("leo", -5, LY - 9.5, -55, expr="sad")
    shot("h6", (-17, LY - 19, 5.0), (-1.5, LY - 2, 3.2), (-15.8, LY - 18, 4.9), (-1.5, LY - 2, 3.2), lens=30, fstop=5.6)

def h7():
    lies_street(mansion=False); env(); nf = nf_of("h7"); l = malo("leo", -5.0, LY + 1.4, 90, expr="worried")
    l.pose(0, loc=(-5.0, LY + 1.4, 0), torso=(0, 0, 0), head=(0, 0, 0))
    l.pose(nf / FPS * .5, loc=(-2.6, LY + 1.4, 0), torso=(0, 45, 0), head=(0, -20, 0), hipz=-1.2)
    l.pose(nf / FPS, loc=(-1.6, LY + 1.4, 0), torso=(0, 60, 0), head=(0, -25, 0), hipz=-1.8)
    shot("h7", (-15, LY - 9, 5.2), (-1, LY + 1, 2.6), (-14, LY - 8, 5.0), (-1, LY + 1, 2.4), lens=28, fstop=4)

def h8():
    home_room("hr", tiny=True); indoor(-0.15, world=.2)
    m = maman("mom", 1.7, 3.6, -90, expr="smile"); l = malo("leo", -1.7, 3.6, 90, expr="smile")
    keylight("h8k", (0, -8, 5), (0, 3.4, 4.2), 250)
    shot("h8", (-6, -13, 4.6), (0, 3.4, 3.8), (-5.4, -11.8, 4.5), (0, 3.4, 3.8), lens=30, fstop=3.2)

# ================================================================== 9-11  le mensonge
def h9():
    home_room("hr", tiny=True); indoor(-0.15, world=.2); nf = nf_of("h9")
    l = malo("leo", -1.7, 3.6, -90, expr="toothy"); l.pose(0, armR=(30, 0)); l.pose(nf / FPS * .4, armR=(110, -20, 90))
    m = maman("mom", 1.7, 3.6, 90, expr="happy")
    keylight("h9k", (-6, 1, 5), (-1.7, 3.6, 4.6), 220)
    face("h9", l, -90, d=5.4, side=-1.0, lens=42)

def h10():
    schoolyard(); env(); nf = nf_of("h10")
    l = malo("leo", -14, -2, 180, expr="sad", z=.0); l.pose(0, hipz=-1.4, legL=(80, 0), legR=(80, 0))
    for k, (x, y) in enumerate([(-4, 12), (-1.5, 13.5), (0, 11), (-3, 9.5), (1.5, 14)]):
        kid(f"g{k}", x, y, 160 + k * 25, 20 + k, expr="happy")
    shot("h10", (-18, -15, 5.5), (-9, 4, 3.4), (-17.4, -13.5, 5.4), (-8.6, 4, 3.4), lens=28, fstop=5.6)

def h11():
    schoolyard(); env(); l = malo("leo", -14, -2, 180, expr="sad_tear"); l.pose(0, hipz=-1.4, legL=(80, 0), legR=(80, 0), head=(0, 15, 0))
    face("h11", l, 180, d=5.6, lens=46)

# ================================================================== 12-13  la maison du maire
def h12():
    lies_street(); env()
    shot("h12", (-46, 96, 5), (1, 128, 24), (-42, 102, 5), (1, 128, 26), lens=22, fstop=8)

def h13():
    lies_street(); env()
    shot("h13", (-24, 104, 2.2), (1, 128, 40), (-23, 110, 2.0), (1, 128, 44), lens=22, fstop=8)

# ================================================================== 14-16  le serment
def h14():
    ground(); podium(); env(); nf = nf_of("h14")
    m = le_maire("mayor", 0, 5.6, 0, expr="grin", z=1.6); m.pose(0, armR=(40, 0)); m.pose(nf / FPS * .3, armR=(150, 10)); m.pose(nf / FPS, armR=(150, 10))
    crowd([-8, -4, 0, 4, 8], [-8, -12, -16], 0, seed=3, expr="content")
    shot("h14", (-3, -26, 10.5), (0, 6, 7.0), (-2, -22, 10.2), (0, 6, 7.0), lens=30, fstop=4)

def h15():
    ground(); podium(); env(); m = le_maire("mayor", 0, 5.6, 0, expr="smug_up", z=1.6)
    face("h15", m, 25, d=7.0, side=1.2, lens=40, dzt=0.0)

def h16():
    lies_street(); env()
    core.card("ruler", 3, 40, (-.1, 136, 20), core.img_mat("rulm2", tex_ruler(), emit=.1), facing="-X")
    shot("h16", (-46, 92, 30), (1, 128, 30), (-44, 96, 30), (1, 128, 30), lens=28, fstop=8)

# ================================================================== 17-19  la fenêtre peinte
def h17():
    lies_street(); dusk(); nf = nf_of("h17"); l = malo("leo", -9.5, 104, 0, expr="neutral", bag=True)
    mo.walk(l, 0, nf / FPS, [(-9.5, 104, 0), (-9.5, 114, 0)])
    shot("h17", (-4, 92, 5), (-9.5, 112, 4), (-4, 98, 5), (-9.5, 118, 4), lens=30, fstop=4)

def h18():
    lies_street(); dusk(); l = malo("leo", -9.5, 120, -70, expr="lookup", bag=True); l.pose(0, head=(0, -25, 0))
    hp = headpos(l); shot("h18", (hp.x - 4, hp.y - 3.5, hp.z - .6), (hp.x + 2, hp.y + 1.5, hp.z + 2.4), (hp.x - 3.4, hp.y - 3.0, hp.z - .6), (hp.x + 2, hp.y + 1.5, hp.z + 2.6), lens=40, fstop=2.4)

def h19():
    lies_street(); dusk()
    core.card("fauxwin", 6, 6, (-.05, 122, 56.5), core.img_mat("fwm", tex_painted_window(), emit=.15), facing="-X")
    shot("h19", (-14, 116, 52), (0, 122.6, 56.2), (-10, 119, 54.5), (0, 122.6, 56.2), lens=40, fstop=5.6)

# ================================================================== 20-22  du carton
def h20():
    lies_street(); dusk(); nf = nf_of("h20")
    core.card("patch", 4, 4, (-.05, 124, 4.2), core.img_mat("ptm", tex_facade_patch(), emit=.1), facing="-X")
    l = malo("leo", -3.4, 124, -90, expr="confused", bag=True); l.pose(0, armR=(30, 0)); l.pose(nf / FPS * .5, armR=(90, -5)); l.pose(nf / FPS, armR=(92, -5))
    shot("h20", (-6, 117.5, 5.2), (0, 124, 4.0), (-5, 118.5, 5.0), (0, 124, 4.0), lens=36, fstop=2.8)

def h21():
    lies_street(); dusk()
    shot("h21", (26, 98, 12), (6, 126, 6), (24, 101, 11), (6, 127, 5), lens=26, fstop=5.6)

def h22():
    lies_street(); dusk(); nf = nf_of("h22")
    l = malo("leo", 3.4, 115, 30, expr="pop_shock", bag=True)
    shot("h22", (3.6, 104, 6.2), (8, 128, 2.2), (4.0, 106.5, 6.0), (8, 128, 2.0), lens=26, fstop=3.2)

# ================================================================== 23-24  trente ans de mensonges
def h23():
    lies_street(); nightlook(expo=0.0); m = le_maire("mayor", 5.2, 126.4, -15, expr="laugh_smug")
    light("h23k", "AREA", (3.2, 121, 6), 160, hexc("#ffc070"), 2, target=(5.2, 126.4, 4))
    shot("h23", (3.0, 116.5, 4.6), (5.4, 127, 4.0), (3.1, 118, 4.5), (5.4, 127, 4.0), lens=34, fstop=2.4)

def h24():
    lies_street(); nightlook(expo=0.1)
    shot("h24", (26, 98, 12), (6, 126, 6), (24, 101, 11), (6, 127, 5), lens=26, fstop=5.6)

# ================================================================== 25-27  personne ne le croit
def square_crowd(expr="laugh_smug"):
    plaza(trees=True); env()
    return crowd([-9, -5, -1, 3, 7, 11], [8, 12], 0, seed=11, expr=expr)

def h25():
    square_crowd("neutral"); nf = nf_of("h25"); l = malo("leo", 0, 0, 160, expr="determined", bag=True)
    l.pose(0, armR=(40, 0)); l.pose(nf / FPS * .3, armR=(95, -10)); l.pose(nf / FPS * .6, armR=(80, 10)); l.pose(nf / FPS, armR=(95, -10))
    shot("h25", (7, -10, 6), (1.5, 3, 4.4), (6.4, -9, 5.8), (1.5, 3, 4.4), lens=30, fstop=4)

def h26():
    cr = square_crowd("laugh_smug"); l = malo("leo", -1.5, 0, 180, expr="sad", bag=True)
    for k, c in enumerate(cr[:6]): cheer(c, nf_of("h26"), ph=k * .7)
    shot("h26", (2.5, -9, 7.0), (1, 10, 4.4), (2.2, -7.5, 6.8), (1, 10, 4.4), lens=28, fstop=4)

def h27():
    lies_street(mansion=True); env(); nf = nf_of("h27"); l = malo("leo", -6, LY - 6, 0, expr="sad", bag=True)
    mo.walk(l, 0, nf / FPS, [(-6, LY - 6, 0), (-6, LY - 1, 0)])
    shot("h27", (-7.5, LY - 18, 5.5), (-5, LY + 4, 4.2), (-7.4, LY - 16, 5.4), (-5, LY + 6, 4.4), lens=26, fstop=8)

# ================================================================== 28-29  dire la vérité
def h28():
    lies_street(mansion=False); nightlook(expo=-0.3); nf = nf_of("h28"); l = malo("leo", -9.5, LY - 14, 0, expr="determined", bag=True)
    mo.walk(l, 0, nf / FPS, [(-9.5, LY - 14, 0), (-9.5, LY - 4, 0)])
    shot("h28", (-16, LY + 6, 4.2), (-9.5, LY - 8, 3.8), (-15.5, LY + 5, 4.2), (-9.5, LY - 4, 3.8), lens=32, fstop=3.2)

def h29():
    home_room("hr", tiny=True); indoor(-0.15, world=.18)
    m = maman("mom", 1.8, 3.6, -90, expr="worried"); l = malo("leo", -1.6, 2.0, 70, expr="determined")
    keylight("h29k", (-4, -6, 5), (0, 3, 4.4), 260)
    shot("h29", (-6.5, -9, 4.8), (0, 3, 3.8), (-5.8, -8, 4.7), (0, 3, 3.8), lens=30, fstop=3.2)

# ================================================================== 30-32  la vérité
def h30():
    home_room("hr", tiny=True); indoor(-0.15, world=.18); l = malo("leo", -1.6, 2.0, -60, expr="sad_tear")
    keylight("h30k", (-6, -2, 5.2), (-1.6, 2, 4.6), 220)
    face("h30", l, -60, d=5.6, lens=46)

def h31():
    home_room("hr", tiny=True); indoor(-0.15, world=.18); m = maman("mom", 1.8, 3.6, 90, expr="sad_tear")
    keylight("h31k", (6, 1, 5.2), (1.8, 3.6, 4.6), 220)
    face("h31", m, 90, d=5.8, lens=46)

def h32():
    home_room("hr", tiny=True); indoor(-0.15, world=.18); nf = nf_of("h32")
    m = maman("mom", .9, 2.6, -90, expr="sad_tear"); l = malo("leo", -.9, 2.6, 90, expr="relief")
    for ch in (m, l): ch.pose(0, armL=(80, 20), armR=(80, -20))
    keylight("h32k", (0, -7, 5), (0, 2.6, 4.4), 260)
    shot("h32", (-4, -12, 4.4), (0, 2.6, 3.8), (-3.6, -10.6, 4.3), (0, 2.6, 3.8), lens=30, fstop=2.8)

# ================================================================== 33-35  la maison grandit
def growing_street(nf, s0=.2, s1=.95):
    hs = lies_street(mansion=False); keyscale(hs["leo"], [(1, s0), (int(nf * .15), s0), (nf, s1)])
    for k in range(6):
        box(f"dust{k}", (1, 1, 1), (2 + k % 3 * 3, LY - 6 + k * 2, .5), mat("dust", hexc("#d8cfc0"), rough=.9, alpha=.6), .4)
    return hs

def h33():
    nf = nf_of("h33"); growing_street(nf, .2, .55); nightlook(expo=-0.2)
    light("h33k", "AREA", (-16, LY, 18), 900, hexc("#ffe0b0"), 10, target=(4, LY, 6))
    shot("h33", (-34, LY - 18, 7), (3, LY, 7), (-32, LY - 15, 7.5), (3, LY, 9), lens=26, fstop=8)

def h34():
    nf = nf_of("h34"); growing_street(nf, .55, .95); nightlook(expo=-0.1)
    light("h34k", "AREA", (-16, LY, 18), 900, hexc("#ffe0b0"), 10, target=(4, LY, 6))
    shot("h34", (-36, LY - 26, 4), (3, LY, 10), (-34, LY - 24, 4), (3, LY, 13), lens=24, fstop=8)

def h35():
    lies_street(mansion=False, leo_s=.95); nightlook(expo=-0.1)
    light("h35k", "AREA", (-4, LY - 10, 10), 600, hexc("#ffe0b0"), 8, target=(-15, LY + 2, 4))
    for k, x in enumerate([-14, -16, -18, -15.5]):
        person(f"nb{k}", x, LY - 8 + k * 4.5, 90, 40 + k, expr="pop_shock")
    shot("h35", (-3, LY - 12, 5.4), (-16, LY + 3, 4.6), (-3.4, LY - 11, 5.4), (-16, LY + 3, 4.6), lens=34, fstop=4)

# ================================================================== 36-37  la façade
def h36():
    lies_street(); dusk(); nf = nf_of("h36")
    for k in range(6):
        p = person(f"nb{k}", -16 - k % 2 * 3, 96 + k * 2.5, 0, 50 + k, expr="angry")
        mo.walk(p, 0, nf / FPS, [(-16 - k % 2 * 3, 96 + k * 2.5, 0), (-12 - k % 2 * 3, 106 + k * 2.5, 0)])
    shot("h36", (-30, 84, 6), (-10, 110, 5), (-30, 88, 6), (-8, 114, 6), lens=28, fstop=5.6)

def h37():
    ROPE = mat("rope", hexc("#c8a060"), rough=.8); nf = nf_of("h37")
    lies_street(mansion=False); dusk(); piv = mansion_facade()
    for f, a in ((1, 0), (nf, -6)): piv.rotation_euler.y = math.radians(a); piv.keyframe_insert("rotation_euler", frame=f)
    cyl("rope", .15, 36, (-14, 124, 12), ROPE, 8, rot=(0, -70, 0))
    for k in range(5):
        p = person(f"pl{k}", -24 - k * 3.2, 124 + (k % 2) * .8, -90, 60 + k, expr="determined")
        for t in range(0, nf + 1, 12): p.pose(t / FPS, armL=(95, 5), armR=(95, -5), torso=(0, -15 - 8 * (t // 12 % 2), 0))
    shot("h37", (-40, 100, 9), (-10, 124, 14), (-38, 102, 9), (-10, 124, 16), lens=26, fstop=5.6)

# ================================================================== 38-39  le carton tombe
def h38():
    lies_street(mansion=False); dusk(); nf = nf_of("h38"); piv = mansion_facade()
    for f, a in ((1, -6), (int(nf * .75), -88), (nf, -86)): piv.rotation_euler.y = math.radians(a); piv.keyframe_insert("rotation_euler", frame=f)
    shot("h38", (-44, 74, 14), (-2, 128, 16), (-44, 76, 14), (-6, 128, 8), lens=24, fstop=8)

def h39():
    lies_street(mansion=False); dusk(); mansion_facade(fallen=1.0, show_back=False)
    shoebox_house("shoe", 3.4, 127.2, -90)
    m = le_maire("mayor", 4.2, 129.0, -90, expr="pop_shock"); m.pose(0, hipz=-1.8, legL=(90, 0), legR=(90, 0))
    keylight("h39k", (-4, 122, 5), (4, 127, 2.5), 300)
    shot("h39", (-6, 123, 3.4), (3.8, 128, 1.8), (-5.2, 123.6, 3.3), (3.8, 128, 1.8), lens=28, fstop=4)

# ================================================================== 40-41  élections
def h40():
    ground(); podium(banner="ÉLECTIONS"); env(); nf = nf_of("h40")
    m = maman("mom", 0, 5.6, 0, expr="joy", sash=True, z=1.6); m.pose(0, armR=(150, 10), armL=(150, -10))
    cr = crowd([-8, -4, 0, 4, 8], [-8, -12], 0, seed=5, expr="happy")
    for k, c in enumerate(cr): cheer(c, nf, ph=k * .5)
    shot("h40", (3, -15, 10.0), (0, 6, 7.8), (2.4, -12, 9.8), (0, 6, 7.8), lens=32, fstop=4)

def h41():
    ground(); podium(); env(); m = maman("mom", 0, 5.6, 0, expr="relief", sash=True, z=1.6)
    face("h41", m, -25, d=6.6, side=-1.2, lens=42, dzt=-.3)

# ================================================================== 42-43  des amis
def h42():
    lies_street(mansion=False, leo_s=.95); env(); nf = nf_of("h42")
    for k in range(3):
        p = kid(f"f{k}", -12 - k * 2.5, LY - 6 + k * 1.5, 90, 70 + k, expr="happy")
        mo.walk(p, 0, nf / FPS, [(-12 - k * 2.5, LY - 6 + k * 1.5, 0), (-6 - k * 2.5, LY - 3 + k * 1.5, 0)])
    l = malo("leo", -1.5, LY + 1, -90, expr="joy"); l.pose(0, armR=(150, 10))
    shot("h42", (-22, LY + 16, 6.5), (-4, LY - 1, 4.2), (-21, LY + 14.5, 6.3), (-4, LY - 1, 4.2), lens=28, fstop=5.6)

def h43():
    home_room("hb", tiny=False, table=False); indoor(-0.35, world=.2); nf = nf_of("h43")
    l = malo("leo", 0, 3, 0, expr="toothy")
    ks = [kid("f0", -3, 2, 30, 70, expr="laugh_smug"), kid("f1", 3, 2.2, -30, 71, expr="joy"), kid("f2", 1.5, 5, 180, 72, expr="happy")]
    for k, c in enumerate([l] + ks): cheer(c, nf, ph=k * .6)
    shot("h43", (0, -12, 6.5), (0, 3, 4.0), (0, -10.5, 6.2), (0, 3, 4.0), lens=32, fstop=3.2)

# ================================================================== 44-45  la coupe de cheveux
def h44():
    lies_street(mansion=False, leo_s=.95); env()
    m = maman("mom", -6, LY - 1.8, 180, expr="smile", haircut=True, sash=True); l = malo("leo", -6, LY + 2.2, 0, expr="toothy")
    l.pose(0, armR=(100, -20, 90))
    shot("h44", (-15, LY + 8, 6.6), (-6, LY - 1, 5.8), (-14.2, LY + 7.4, 6.5), (-6, LY - 1, 5.8), lens=30, fstop=2.8)

def h45():
    nf = nf_of("h45"); hs = lies_street(mansion=False, leo_s=.95); env()
    keyscale(hs["leo"], [(1, .95), (int(nf * .45), .95), (int(nf * .55), .93), (nf, .93)])
    core.card("ruler", 1.4, 8.2, (-.05, LY + 6, 6.0), core.img_mat("rulm", tex_ruler(), emit=.1), facing="-X")
    l = malo("leo", -6, LY + 2.6, -90, expr="toothy")
    ex(l, nf / FPS * .55, "worried_dart")
    shot("h45", (-22, LY - 8, 6), (0, LY + 2, 8), (-20, LY - 7, 6), (0, LY + 2, 8), lens=28, fstop=5.6)

SH5 = {k: v for k, v in globals().items() if k[0] == "h" and k[1:].isdigit() and callable(v)}
if __name__ == "__main__":
    for k in (sorted(SH5, key=lambda s: int(s[1:])) if A.SEL == "all" else A.SEL.split(",")):
        core.reset(); A._CTR.clear(); SH5[k]()
