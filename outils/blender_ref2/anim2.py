"""Ref2 block 2 (shots 6-21) as 30fps animations. usage: runb.py anim2.py <a6,a7,...|all> [samples]"""
import sys
sys.path.insert(0, "/tmp/claude-0/s/047975074569/scratchpad/r2bl")
from anim import *
import anim as A
import rbakery as BK

RED = (255, 60, 60); GOLD = (255, 200, 70); CYAN = (60, 230, 255)

def grey_out(ch, keys):
    """keys: [(frame, sat, val)] animated on every material of the character (s'éteindre = colours drain)."""
    seen = set()
    for o in ch.coll.all_objects:
        if o.type != "MESH": continue
        for sl in o.material_slots:
            m = sl.material
            if not m or m.name in seen or not m.use_nodes: continue
            seen.add(m.name)
            nt = m.node_tree; b = next((x for x in nt.nodes if x.type == "BSDF_PRINCIPLED"), None)
            if b is None: continue
            inp = b.inputs["Base Color"]; hs = nt.nodes.new("ShaderNodeHueSaturation")
            if inp.is_linked:
                src = inp.links[0].from_socket; nt.links.new(src, hs.inputs["Color"])
            else:
                hs.inputs["Color"].default_value = inp.default_value
            nt.links.new(hs.outputs[0], inp)
            for f, s_, v_ in keys:
                hs.inputs["Saturation"].default_value = s_; hs.inputs["Value"].default_value = v_
                hs.inputs["Saturation"].keyframe_insert("default_value", frame=f); hs.inputs["Value"].keyframe_insert("default_value", frame=f)

def wrist_closeup(name, i, vals, col, sleeve="#e9b98f", cuff=None, bg="#3a3f46", grass=False, roll=-20, cam_from=(5.0, -17.5, 4.2), cam_to=(4.3, -15.6, 3.8)):
    """Extreme close-up of the wrist screen (same rig as shot 1), any colour/sleeve/background."""
    sk = mat("sl_" + sleeve, hexc(sleeve), rough=0.55)
    box("arm", (30, 4.4, 4.4), (4, 0, 0), sk, 0.6)
    if cuff: box("cuff", (1.2, 4.7, 4.7), (-3.6, 0, 0), mat("cf_" + cuff, hexc(cuff), rough=.5), 0.3)
    sk2 = mat("skin1", hexc("#e9b98f"), rough=0.45); box("hand", (6, 4.0, 4.0), (-7, 0, 0), sk2, 0.6)
    box("band", (8.4, 5.4, 5.4), (0, 0, 0), mat("bandm", hexc("#1b2a30"), rough=0.3, metal=0.4), 0.5)
    hexcol = "#%02x%02x%02x" % col
    box("bez", (7.0, 0.6, 2.9), (0, -2.6, 0.6), mat("bez" + hexcol, hexc("#0f2228"), rough=0.2, metal=0.3, emit=hexc(hexcol), estr=3.0), 0.25)
    gm = mat("gr_cl", hexc("#4fc22a"), rough=.8) if grass else mat("tbl", hexc(bg), rough=0.6)
    box("table", (120, 90, 1), (0, 10, -4.5), gm, 0)
    light("rim", "AREA", (-6, -8, 8), 1400, hexc("#ffffff"), 6); light("top", "AREA", (2, 6, 14), 3000, hexc("#ffffff"), 14)
    nf = dur(i); n = len(vals)
    for j, v in enumerate(vals):
        p = OUT + f"/ctr_{v.replace(':', '').replace(' ', '_')}_{col[0]}{col[1]}{col[2]}.png"; counter_png(v, p, col)
        o = core.card(f"scr{j}", 6.3, 2.15, (0, -2.93, 0.6), core.img_mat(f"scrm{j}{v}{col}", p, emit=2.2))
        f0 = 1 + j * nf // n; f1 = (j + 1) * nf // n if j < n - 1 else nf
        vis(o, (f0, f1))
    env(); bpy.context.scene.view_settings.exposure = -0.3
    c = cam(cam_from, (-0.6, -2.5, 0.4), lens=30, fstop=2.2, focus=(0, -2.9, 0.6), roll=roll)
    c.keyframe_insert("location", frame=1); c.location = cam_to; c.keyframe_insert("location", frame=nf)
    go(name, nf)

# ---------------------------------------------------------------- 6: counter falls to zero (red)
def a6(): wrist_closeup("a6", 6, ["00:00:02", "00:00:01", "00:00:00"], RED, bg="#9a9a9e")

# ---------------------------------------------------------------- 7-10: the man who goes out like a bulb
def man(name, i, gk, expo=None, cam_y=-20.5, lens=34, expr="blank"):
    ground(); walkway(-200, -6, 200, -6, 7)
    RH.house("h23", (-3, 2, 0), 0, 22, 11, 2, "#f3ddb3", seed=11, number=23, door_side=.35)
    RH.house("h25", (19, 2, 0), 0, 20, 11, 2, "#f6e4bd", seed=12)
    T.street_lamp("lamp", (5.2, -3.0, .35), 0)
    ch = actor("man", "grandma", 0, -6.5, 0, top="#26282d", bot="#1d1e22", hair="#151515", expr=expr, ctxt="00:00:00", ccol=RED,
               hide=("gm_needle", "gm_knit", "gm_yarn", "gm_frames", "gm_pearl"))
    nf = dur(i); t = nf / FPS
    ch.pose(0, armL=(8, -4), armR=(8, -4)); ch.pose(t, armL=(10, -4), armR=(10, -4))
    grey_out(ch, gk(nf))
    red_roofs(); env()
    if expo:
        bpy.context.scene.view_settings.exposure = expo(nf)[0][1]
    c = cam((0.6, cam_y, 4.2), (0, -6.5, 3.3), lens=lens, fstop=2.4, focus=(0, -6.5, 4))
    camkeys(c, [(1, (0.6, cam_y, 4.2), (0, -6.5, 3.3), lens), (nf, (0.5, cam_y + .6, 4.2), (0, -6.5, 3.3), lens)])
    go(name, nf)

def a7(): man("a7", 7, lambda nf: [(1, 1, 1), (nf, 1, 1)], expr="blank")
def a8(): man("a8", 8, lambda nf: [(1, .7, .75), (nf, .5, .6)], expo=lambda nf: [(1, -1.6), (nf, -1.2)], expr="blank")
def a9(): man("a9", 9, lambda nf: [(1, .25, .55), (nf, .1, .5)], expr="blank")
def a10(): man("a10", 10, lambda nf: [(1, .05, .45), (nf, 0, .42)], cam_y=-19.0, expr="sad_tear")

# ---------------------------------------------------------------- 11: the rich (gift box, safe)
def a11():
    ground(); walkway(-200, -8, 200, -8, 5)
    RH.house("hr", (0, 3, 0), 0, 24, 11, 2, "#f6e4bd", seed=21, door_side=-.6)
    box("safe", (4.2, .8, 4.2), (4.5, 2.2, 6.5), M("#8a8e94", .3), .15); cyl("safed", 1.1, .3, (4.5, 1.7, 6.5), M("#5a5e64", .25), 24, rot=(90, 0, 0))
    box("alarm", (1.0, .4, .6), (9, 2.4, 10.8), M("#e8e6e0", .4), .05); sphere("alarml", .25, (9, 2.1, 10.8), mat("alr", hexc("#ff2020"), emit=hexc("#ff2020"), estr=6))
    ch = actor("riche", "crush", -.5, -5, 15, top="#e0262e", bot="#e0262e", hair="#f2c84a", expr="smug", ctxt="300 ANS", ccol=GOLD)
    nf = dur(11); t = nf / FPS
    ch.pose(0, armR=(70, 0), armL=(30, -10)); ch.pose(.5, armR=(85, 0), armL=(60, -20)); ch.pose(t, armR=(85, 0), armL=(62, -20))
    gift = box("gift", (1.6, 1.4, 1.4), (0, -.4, -2.6), M("#c81e2a", .35), .1, parent=ch.piv("armR"))
    box("ribbon", (1.65, .3, 1.45), (0, -.4, -2.6), M("#f2d23a", .3), .02, parent=ch.piv("armR"))
    cyl("pole", .12, 7, (5.5, -9.5, 3.5), M("#2a2a2a", .5), 10)
    red_roofs(); env()
    c = cam((-1.4, -19, 4.4), (0, -5, 3.4), lens=34, fstop=2.4, focus=(-.5, -5, 4))
    camkeys(c, [(1, (-1.4, -19, 4.4), (0, -5, 3.4), 34), (nf, (-1.2, -18.2, 4.4), (0, -5, 3.4), 35)])
    go("a11", nf)

# ---------------------------------------------------------------- 12: Valcourt on the bank steps
def a12():
    ground(); RB.bank(0, 8, 0)
    ch = actor("valcourt", "mayor", 2.5, 2.4, 0, top="#3a1f4a", bot="#2c1838", expr="smug", ctxt="1000 ANS", ccol=GOLD, z=4.0)
    nf = dur(12); t = nf / FPS
    ch.pose(0, armL=(20, -10)); ch.pose(.5, armL=(80, -25)); ch.pose(t, armL=(82, -25))
    env()
    c = cam((0.8, -11.5, 8.4), (2.5, 2.4, 7.6), lens=32, fstop=2.8, focus=(2.5, 2.4, 7.5))
    camkeys(c, [(1, (0.8, -11.5, 8.4), (2.5, 2.4, 7.6), 32), (nf, (0.9, -10.8, 8.4), (2.5, 2.4, 7.6), 33)])
    go("a12", nf)

# ---------------------------------------------------------------- 13-15: "1000 ANS" close-ups on purple sleeve over grass
def a13(): wrist_closeup("a13", 13, ["1000 ANS"], GOLD, sleeve="#3a1f4a", cuff="#f2f2f2", grass=True, roll=-55)
def a14(): wrist_closeup("a14", 14, ["1000 ANS"], GOLD, sleeve="#3a1f4a", cuff="#f2f2f2", grass=True, roll=-55, cam_from=(4.4, -15.4, 3.8), cam_to=(4.2, -15.0, 3.7))
def a15(): wrist_closeup("a15", 15, ["1000 ANS"], GOLD, sleeve="#3a1f4a", cuff="#f2f2f2", grass=True, roll=-55, cam_from=(4.2, -15.0, 3.7), cam_to=(3.6, -13.6, 3.4))

# ---------------------------------------------------------------- 16: croissants paid with weeks
def a16():
    BK.interior("bin")
    v = actor("valcourt", "mayor", 2.6, 13.0, 180, top="#3a1f4a", bot="#2c1838", expr="smug", ctxt="1000 ANS", ccol=GOLD, carm="armR")
    mo_ = actor("mere", "mom", -3.0, 10.5, 90, top="#f4f4f2", bot="#2a2a30", hair="#151515", expr="smile")
    box("pad", (1.4, 1.0, .2), (.9, 12.0, 3.15), mat("padm", hexc("#0f2a30"), emit=hexc("#30e0ff"), estr=2.5), .05)
    nf = dur(16); t = nf / FPS
    v.pose(0, armR=(40, 0)); v.pose(.5, armR=(70, -10)); v.pose(t, armR=(72, -10))
    mo_.pose(0, armL=(30, 0)); mo_.pose(t, armL=(40, 0))
    txt = text("sem", "2 SEMAINES", (0, 24, 9.5), 1.3, mat("semw", hexc("#ffd24a"), emit=hexc("#ffc23a"), estr=5), extrude=.05)
    env(); bpy.context.scene.view_settings.exposure = -0.6
    c = cam((-.6, -3, 4.6), (0, 14, 4.0), lens=24, fstop=2.4, focus=(0, 11, 4))
    camkeys(c, [(1, (-.6, -3, 4.6), (0, 14, 4.0), 24), (nf, (-.5, -2, 4.5), (0, 14, 4.0), 25)])
    go("a16", nf)

# ---------------------------------------------------------------- 17: Inès in front of the bakery
def a17():
    ground(); walkway(-200, -8, 200, -8, 10)
    BK.storefront("shop", (0, 1, 0), 0, 24, scale=.72)
    ch = actor("ines", "host", -1.2, -3.5, 0, top="#f2b632", bot="#3a5a9a", hair="#1d1612", expr="content", ctxt="18:59:41", carm="armR")
    nf = dur(17); t = nf / FPS
    ch.pose(0, armL=(150, 30), armR=(30, 0)); ch.pose(.4, armL=(160, 40), armR=(70, 10)); ch.pose(t, armL=(150, 30), armR=(72, 10))
    box("price", (1.6, .1, 1.0), (3.6, -1.2, 4.6), M("#ffffff", .4), .03)
    text("pricet", "4 MIN", (3.6, -1.3, 4.45), .38, mat("prt", hexc("#222222"), rough=.5))
    env()
    c = cam((-.5, -16.5, 4.9), (-.6, -3.5, 5.0), lens=34, fstop=2.2, focus=(-1.2, -3.5, 4.5))
    camkeys(c, [(1, (-.5, -16.5, 4.9), (-.6, -3.5, 5.0), 34), (nf, (-.4, -15.8, 4.9), (-.6, -3.5, 5.0), 35)])
    go("a17", nf)

def a18(): wrist_closeup("a18", 18, ["18:59:40", "18:59:39"], CYAN, sleeve="#f2b632", bg="#1c2d7a", roll=-35)

# ---------------------------------------------------------------- 19: the mother runs the bakery
def a19():
    ground(); walkway(-200, -8, 200, -8, 10)
    BK.storefront("shop", (0, 1, 0), 0, 24, scale=.72)
    ch = actor("mere", "mom", 1.0, -3.2, -8, top="#f4f4f2", bot="#2a2a30", hair="#151515", expr="smile", ctxt="09:12:38", carm="armL")
    nf = dur(19); t = nf / FPS
    ch.pose(0, armR=(70, 0), armL=(60, -10)); ch.pose(t, armR=(75, 0), armL=(62, -10))
    bag = box("bag", (1.5, 1.0, 2.0), (0, -.3, -2.8), M("#efe2c8", .7), .05, parent=ch.piv("armR"))
    env()
    c = cam((-1, -17, 5.0), (1, -3, 5.3), lens=32, fstop=2.8, focus=(1, -3.2, 4.5))
    camkeys(c, [(1, (-1, -17, 5.0), (1, -3, 5.3), 32), (nf, (-.8, -16.3, 5.0), (1, -3, 5.3), 33)])
    go("a19", nf)

# ---------------------------------------------------------------- 20: she gives a minute to a client
def a20():
    BK.interior("bin")
    mo_ = actor("mere", "mom", 3.8, 10, -90, top="#f4f4f2", bot="#2a2a30", hair="#151515", expr="smile", ctxt="09:12:30")
    cl = actor("client", "bestie", -3.8, 10, 90, top="#2f6fd8", bot="#2a3a6a", hair="#c85a28", expr="happy", ctxt="00:01:00", carm="armR")
    nf = dur(20); t = nf / FPS
    mo_.pose(0, armL=(40, 0)); mo_.pose(.4, armL=(80, 0)); mo_.pose(t, armL=(82, 0))
    cl.pose(0, armR=(40, 0)); cl.pose(.4, armR=(80, 0)); cl.pose(t, armR=(82, 0))
    GL = mat("spark", hexc("#7ff4ff"), emit=hexc("#40e8ff"), estr=12)
    for k in range(6):
        s_ = sphere(f"sp{k}", .18, (2, 10, 6), GL, seg=10)
        for f in range(1, nf + 1, 2):
            u = ((f / nf) * 1.6 + k / 6) % 1.0
            s_.location = (2.2 - 4.4 * u, 10, 4.2 + .6 * math.sin(u * math.pi)); s_.keyframe_insert("location", frame=f)
    env(); bpy.context.scene.view_settings.exposure = -0.6
    c = cam((-10.5, 5.5, 6.2), (3.8, 10.5, 4.2), lens=26, fstop=2.6, focus=(3.8, 10, 4))
    camkeys(c, [(1, (-10.5, 5.5, 6.2), (3.8, 10.5, 4.2), 26), (nf, (-9.8, 5.8, 6.1), (3.8, 10.5, 4.2), 27)])
    go("a20", nf)

# ---------------------------------------------------------------- 21: HIER, an old man walks past the bakery
def a21():
    ground(); walkway(-200, -8, 200, -8, 10)
    BK.storefront("shop", (0, 1, 0), 0, 24, scale=.72)
    box("bench", (5, 1.6, .4), (6, -3, 1.3), M("#8a5a36", .6), .05)
    for sx in (-1, 1): box(f"benchl{sx}", (.3, 1.4, 1.3), (6 + sx * 2.2, -3, .65), M("#2a2a2a", .5), .03)
    ch = actor("vieux", "grandpa", -7, -5.5, 270, top="#6b4428", bot="#5a3a22", expr="sad_tear", ctxt="00:00:03", ccol=RED)
    nf = dur(21); t = nf / FPS
    mo.walk(ch, 0.0, t, [(-7, -5.5, .2), (-1.5, -5.5, .2)])
    env()
    c = cam((-2, -20, 5.4), (-1.5, 0, 5.6), lens=28, fstop=4, focus=(-3, -5.5, 4))
    camkeys(c, [(1, (-2, -20, 5.4), (-1.5, 0, 5.6), 28), (nf, (-1.7, -19.4, 5.4), (-1.5, 0, 5.6), 28)])
    go("a21", nf)

SH2 = {f"a{i}": globals()[f"a{i}"] for i in range(6, 22)}
if __name__ == "__main__":
    for k in (SH2 if A.SEL == "all" else A.SEL.split(",")):
        core.reset(); A._CTR.clear(); SH2[k]()
