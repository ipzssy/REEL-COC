"""Ref2 shots as real 30fps animations. usage: runb.py anim.py <shot list|all> [samples]"""
import sys, os, math, time, json
sys.path.insert(0, "/tmp/claude-0/s/047975074569/scratchpad/r2bl")
import shots as S
from shots import *
import rhouse as RH
import rbank as RB
from rbx import motion as mo
argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]
SEL = argv[0] if argv else "all"; SAMP = int(argv[1]) if len(argv) > 1 else 10
S.SAMP = SAMP
CUTS = json.load(open("/tmp/claude-0/s/047975074569/scratchpad/ref2/cuts.json"))
FPS = 30
def dur(i): return CUTS[i + 1] - CUTS[i]

TOP = {"host": ["_shirt", "harry_jacket", "harry_cream", "harry_rib"], "mayor": ["mayor_coat", "mayor_lapel", "_shirt"],
       "bestie": ["_shirt", "ty_navy", "ty_navy2", "ty_roll"], "crush": ["_shirt", "luna_shirt", "luna_denim"],
       "mom": ["_shirt", "mom_teal", "mom_teal2"], "dad": ["_shirt", "plaid_dad_flannel", "dad_cuff"],
       "grandpa": ["_shirt", "gp_shirt", "gp_vest"], "grandma": ["gm_dress", "gm_lav", "gm_lav2", "_shirt"]}
BOT = {"crush": ["_pants", "luna_skirt", "luna_pleat"], "grandma": ["_pants"]}
HIDE = {"dad": ["apron"], "crush": ["luna_tie", "luna_clip"], "mayor": ["mayor_sash", "mayor_gold"]}

import random as _rnd
_CTR = {}
def ctr_tex(txt, col=(60, 230, 255)):
    key = (txt, col)
    if key in _CTR: return _CTR[key]
    p = OUT + "/wctr_" + txt.replace(":", "").replace(" ", "_") + "_%d%d%d.png" % col
    from PIL import Image, ImageDraw, ImageFont, ImageFilter
    import numpy as np
    W, H = 640, 260
    im = Image.new("RGB", (W, H), (4, 30, 38)); g = Image.new("RGB", (W, H), (0, 0, 0)); gd = ImageDraw.Draw(g)
    f = ImageFont.truetype("/tmp/claude-0/s/047975074569/scratchpad/bl/mont800.ttf", 150)
    f = ImageFont.truetype("/tmp/claude-0/s/047975074569/scratchpad/bl/mont800.ttf", 150 if len(txt) <= 8 else 120)
    gd.text((W / 2, H / 2), txt, font=f, fill=col, anchor="mm"); g = g.filter(ImageFilter.GaussianBlur(10))
    im = Image.fromarray(np.clip(np.asarray(im, float) + np.asarray(g, float), 0, 255).astype("uint8"))
    ImageDraw.Draw(im).text((W / 2, H / 2), txt, font=f, fill=(220, 255, 255), anchor="mm"); im.save(p)
    _CTR[key] = core.img_mat("wc_" + txt + str(col), p, emit=3.0); return _CTR[key]

def wrist_counter(ch, txt=None, arm="armL", col=(60, 230, 255)):
    txt = txt or "%02d:%02d:%02d" % (_rnd.randint(0, 23), _rnd.randint(0, 59), _rnd.randint(0, 59))
    pv = ch.piv(arm); n = ch.name + "_wc"
    BAND = mat("wcband", hexc("#14262c"), rough=.3, metal=.3, emit=hexc("#25d8ff"), estr=0.6)
    box(n + "_b", (1.16, 1.16, .62), (0, 0, -1.18), BAND, .08, parent=pv)
    side = 1 if arm == "armL" else -1
    for k, (loc, fc) in enumerate((((0, -.6, -1.18), "-Y"), ((0, .6, -1.18), "+Y"), ((.6, 0, -1.18), "+X"), ((-.6, 0, -1.18), "-X"))):
        core.card(n + f"_s{k}", 1.0, .46, loc, ctr_tex(txt, col), facing=fc, parent=pv)
    return txt

def actor(n, role, x, y, rot, top=None, bot=None, hair=None, expr=None, counter=True, ctxt=None, carm="armL", ccol=(60, 230, 255), skin=None, hide=(), z=0.0):
    from rbx import cast
    kw = dict(loc=(x, y, z), rot=rot, name=n, prop=False)
    if expr: kw["expr"] = expr
    ch = cast.make(role, 0, 1, **kw)
    for o in list(ch.coll.all_objects):
        if o.type != "MESH": continue
        for sl in o.material_slots:
            m = sl.material
            if not m: continue
            nm = m.name
            if any(h in nm for h in list(HIDE.get(role, [])) + list(hide)): o.hide_render = True
            if skin and ("skin" in nm.lower() or nm.endswith("_head")): sl.material = mat("sk_" + skin, hexc(skin), rough=.5)
            if top and any(k in nm for k in TOP.get(role, ["_shirt"])): sl.material = mat("tp_" + top, hexc(top), rough=.6)
            elif bot and any(k in nm for k in BOT.get(role, ["_pants"])): sl.material = mat("bt_" + bot, hexc(bot), rough=.6)
            elif hair and "cast_hair" in nm: sl.material = mat("hr_" + hair, hexc(hair), rough=.45)
    if counter: wrist_counter(ch, ctxt, carm, ccol)
    return ch

def camkeys(c, keys, ease="EASE_IN_OUT"):
    """keys: list of (frame, loc, target, lens)"""
    for f, loc, tgt, lens in keys:
        c.location = loc; d = Vector(tgt) - Vector(loc)
        roll = c.rotation_euler.copy()
        c.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
        c.data.lens = lens
        c.keyframe_insert("location", frame=f); c.keyframe_insert("rotation_euler", frame=f); c.data.keyframe_insert("lens", frame=f)
    for fc in (c.animation_data.action.fcurves if hasattr(c.animation_data.action, "fcurves") else []):
        for kp in fc.keyframe_points:
            if ease == "LINEAR": kp.interpolation = "LINEAR"
            else: kp.interpolation = "SINE"; kp.easing = ease

def vis(ob, frames_on):
    """frames_on: (f0, f1) visible range, hidden elsewhere."""
    for f, v in ((1, False), (frames_on[0], True), (frames_on[1] + 1, False)):
        ob.hide_render = not v; ob.keyframe_insert("hide_render", frame=f)

def go(name, nf):
    sc = bpy.context.scene; sc.frame_start, sc.frame_end = 1, nf
    if os.environ.get("TEST"): sc.frame_start = sc.frame_end = max(1, nf - 2)
    if os.environ.get("TESTPCT"): sc.render.resolution_percentage = int(os.environ["TESTPCT"])
    if os.environ.get("NORENDER"): print("BUILT", name, nf, flush=True); return
    d = f"{OUT}/anim/{name}"; os.makedirs(d, exist_ok=True)
    sc.render.filepath = d + "/f_"; sc.render.use_overwrite = False; sc.render.use_placeholder = True; t = time.time()
    bpy.ops.render.render(animation=True); print("ANIM", name, nf, round((time.time() - t) / nf, 1), "s/f", flush=True)

def street_props(x, y0, y1, step=30, side=1):
    for k, yy in enumerate(range(int(y0), int(y1), step)):
        T.street_lamp(f"lp{x}_{k}", (x, yy, .35), 90 * side)
        box(f"pl{x}_{k}", (2.2, 2.2, 1.2), (x + side * 1.6, yy + 3, .95), M("#5a5f66", .6), .1)
        sphere(f"plb{x}_{k}", 1.3, (x + side * 1.6, yy + 3, 2.2), M("#3f8f32", .8), seg=12)

# ---------------------------------------------------------------- shot 0: aerial push toward bank
def a0():
    _rnd.seed(7); ground()
    for P in range(-2, 6):
        road(-400, P * 80 - 13, 400, P * 80 - 13, 12)
    for b in range(-4, 5):
        road(b * 92 + 47, -400, b * 92 + 47, 600, 12)
    k = 0
    for P in range(-2, 6):
        for b in range(-4, 5):
            for dx in (-26, 0, 26):
                x = b * 92 + dx
                for y, rot in ((P * 80, 0), (P * 80 + 26, 180)):
                    if abs(x - 21) < 30 and -140 < y < 52: continue
                    if _rnd.random() < 0.12:
                        T.tree(f"tg{k}", (x + _rnd.uniform(-4, 4), y + (6 if rot == 0 else -6), 0), _rnd.uniform(.8, 1.2), seed=k); k += 1; continue
                    x += _rnd.uniform(-2.5, 2.5)
                    RH.house(f"h{k}", (x, y, 0), rot, 20, 11, 2, ("#f6e4bd", "#f8ead0", "#f3ddb3", "#fbf0da")[k % 4], seed=k,
                             chimney=(k % 2 == 0), roof=("#b8341a", "#b02e18", "#c04222", "#b8341a", "#6f8193")[k % 5]); k += 1
    RB.bank(21, 24, 0)
    for i, (px, py) in enumerate([(52, 2), (58, 8), (50, 12), (60, -2)]):
        parasol(f"p{i}", px, py, s=0.55)
    T.facade("tim", (12, -112, 0), 0, 22, 12, 2, "timber", None, None, shop=False, roof="pitched", display=False, blade=False)
    for i in range(8): T.tree(f"t{i}", (-60 + (i % 4) * 40, -28 + (i // 4) * 80, 0), 1.0, seed=i)
    _rnd.seed(3)
    red_roofs(); env()
    RH.house("hfg", (34, -112, 0), 0, 18, 11, 2, "#f6e4bd", seed=91, roof="#c8421f")
    for i, (tx, ty) in enumerate([(-2, -60), (44, -70), (0, -20), (46, -30), (30, -85)]): T.tree(f"tf{i}", (tx, ty, 0), 1.1, seed=40 + i)
    # opening move: high & far -> down to rooftop level, village rushing toward the camera, slight lateral drift
    c = cam((34, -300, 95), (21, 24, 0), lens=30)
    nf = dur(0); camkeys(c, [(1, (34, -300, 95), (21, 24, 0), 30), (nf, (12, -168, 38), (21, 24, 13), 30)], ease="EASE_OUT")
    go("a0", nf)

def bt():
    ground(); RB.bank(0, 0, 0); env()
    c = cam((30, -110, 30), (0, 4, 26), lens=33); go("bt", 3)

# ---------------------------------------------------------------- shot 1: wrist counter ticking
def a1():
    sk = mat("skin1", hexc("#e9b98f"), rough=0.45)
    box("arm", (30, 4.4, 4.4), (0, 0, 0), sk, 0.6)
    box("band", (8.4, 5.4, 5.4), (0, 0, 0), mat("bandm", hexc("#1b2a30"), rough=0.3, metal=0.4), 0.5)
    box("bez", (7.0, 0.6, 2.9), (0, -2.6, 0.6), mat("bezm", hexc("#0f3f48"), rough=0.2, metal=0.3, emit=hexc("#2fd8ff"), estr=3.5), 0.25)
    box("table", (80, 60, 1), (0, 10, -3.5), mat("tbl", hexc("#3a3f46"), rough=0.6), 0)
    light("rim", "AREA", (-6, -8, 8), 1400, hexc("#cfefff"), 6); light("top", "AREA", (2, 6, 14), 3000, hexc("#ffffff"), 14)
    nf = dur(1); vals = ["03:27:08", "03:27:07", "03:27:06", "03:27:05"]
    for j, v in enumerate(vals):
        p = OUT + f"/ctr_{v.replace(':', '')}.png"; counter_png(v, p)
        o = core.card(f"scr{j}", 6.3, 2.15, (0, -2.93, 0.6), core.img_mat(f"scrm{j}", p, emit=2.2))
        f0 = 1 + j * nf // 4; f1 = (j + 1) * nf // 4 if j < 3 else nf
        vis(o, (f0, f1))
    env(); bpy.context.scene.view_settings.exposure = 0.1
    c = cam((5.0, -17.5, 4.2), (-0.6, -2.5, 0.4), lens=30, fstop=2.2, focus=(0, -2.9, 0.6), roll=-20)
    c.rotation_euler.rotate_axis("Z", 0)
    l0 = Vector((5.0, -17.5, 4.2)); l1 = Vector((4.3, -15.6, 3.8))
    c.keyframe_insert("location", frame=1); c.location = l1; c.keyframe_insert("location", frame=nf)
    go("a1", nf)

# ---------------------------------------------------------------- shot 2: street, walker toward camera
def street_scene(y0=-60, n=14, walker=True):
    ground(); road(-22, -400, -22, 400, 18); walkway(-9.5, -400, -9.5, 400, 7)
    box("curb", (0.6, 800, 0.5), (-13.2, 0, .25), M("#d9d6cf", .6), .05)
    for i in range(n):
        RH.house(f"hs{i}", (1, y0 + i * 21, 0), -90, 20, 11, 2, ("#f6e4bd", "#f8ead0", "#f3ddb3")[i % 3], seed=i + 3, door_side=.4)
    street_props(-12.5, -40, 260, 28, 1)
    for i in range(18): sphere(f"hg{i}", 1.6, (-3.2, -20 + i * 9, 1.4), M("#4caa36", .7), scale=(1.2, 1, .9), seg=14)
    for i in range(6):
        cyl(f"mbp{i}", .15, 3.6, (-4.5, 2 + i * 21, 1.8), M("#2a2a2a", .5), 10); box(f"mb{i}", (1.2, .9, 1.0), (-4.5, 2 + i * 21, 3.9), M("#f2b51e", .45), .1)
        box(f"bin{i}", (1.8, 1.8, 2.8), (-2.5, 9 + i * 21, 1.75), M("#6a6f76", .5), .12)

def a2():
    street_scene()
    w = actor("walker", "crush", -9.5, 18, 165, top="#5a3ad0", bot="#2f4f9a", hair="#b8562a")
    w2 = actor("far", "bestie", -10, 95, 180, top="#2f6fd8", bot="#2a3a6a")
    nf = dur(2); t = nf / FPS
    mo.walk(w, 0.0, t, [(-9.5, 18, .35), (-9.5, 10, .35)])
    for fr in range(0, nf + 1): w.pose(fr / FPS, armL=(75, -20))
    mo.walk(w2, 0.0, t, [(-10, 95, .35), (-10, 87, .35)])
    car = box("redcar", (6, 12, 5), (-24, -2, 3), M("#c8261e", .4), .8)
    red_roofs(); env(sun_az=145)
    c = cam((-20, -14, 4.8), (-1, 40, 7.0), lens=24, fstop=2.8, focus=(-9.5, 13, 5))
    camkeys(c, [(1, (-20, -14, 4.8), (-1, 40, 7.0), 24), (nf, (-19.5, -11, 4.8), (-1, 40, 7.0), 25)])
    go("a2", nf)

# ---------------------------------------------------------------- shot 3: cafe terrace
def a3():
    ground(); road(-300, 34, 300, 34, 14)
    for i in range(6): RH.house(f"hc{i}", (-60 + i * 22, 62, 0), 0, 21, 11, 2, ("#ead6ae", "#efdcb8")[i % 2], seed=i)
    parasol("pa", 0, 0, s=1.1); table_chairs("tc", 0, 0)
    parasol("pb", -6, 16, s=1.0); parasol("pc", 14, 22, s=1.0); table_chairs("td", 14, 22)
    T.tree("tr0", (-20, 18, 0), 1.1, 1); T.tree("tr1", (30, 28, 0), 1.0, 2)
    for i in range(8): box(f"fence{i}", (.4, .4, 3), (-30 + i * 8, 28, 1.5), M("#f2efe8", .5), .05)
    box("fencer", (60, .3, .4), (-2, 28, 2.6), M("#f2efe8", .5), .05)
    cl = actor("client", "dad", -2.8, -1.6, 90, top="#f2b632", bot="#2f3a5a", hair="#151212", carm="armR")
    sv = actor("serveur", "host", 3.2, -2.4, -90, top="#1e1e22", bot="#1e1e22", hair="#151212")
    nf = dur(3); t = nf / FPS
    cl.pose(0, armR=(85, 5)); cl.pose(t, armR=(88, 5))
    sv.pose(0, armL=(40, 0)); sv.pose(0.4, armL=(85, -10)); sv.pose(t, armL=(85, -10))
    box("scanner", (.9, .5, 1.6), (0, 0, 0), M("#111111", .3), .1)
    red_roofs(); env()
    c = cam((-3.5, -18.5, 7.2), (0.5, 0, 5.6), lens=24, fstop=2.8, focus=(0, -2, 5))
    camkeys(c, [(1, (-3.5, -18.5, 7.2), (0.5, 0, 5.6), 24), (nf, (-3.0, -16.5, 7.0), (0.5, 0, 5.6), 24)])
    go("a3", nf)

# ---------------------------------------------------------------- shot 4: bus ticket kiosk
def a4():
    ground(); road(-300, 22, 300, 22, 16); walkway(-300, 10, 300, 10, 8)
    for i in range(6): RH.house(f"hk{i}", (-50 + i * 21, 44, 0), 0, 20, 11, 2, seed=i + 7)
    for i in range(10): sphere(f"hh{i}", 1.7, (-30 + i * 5, 16, 1.5), M("#3f8f32", .8), seg=14)
    box("kiosk", (2.6, 2.0, 7), (0, 0, 3.5), M("#e9e9ea", .4), 0.15)
    box("kscr", (1.8, 0.1, 1.3), (0, -1.05, 5.4), M("#13161c", .3), 0.05)
    text("ktxt", "TICKET\n1 H", (0, -1.12, 5.55), 0.36, mat("ktw", hexc("#ffffff"), emit=hexc("#ffffff"), estr=3.0))
    nf = dur(4)
    for j, (col, rng) in enumerate((("#3fe0e8", (1, nf // 2)), ("#ff3030", (nf // 2 + 1, nf)))):
        bpy.ops.mesh.primitive_torus_add(major_radius=0.5, minor_radius=0.07, location=(0, -1.05, 3.4), rotation=(math.radians(90), 0, 0))
        o = bpy.context.active_object; o.data.materials.append(mat(f"ring{j}", hexc(col), emit=hexc(col), estr=3)); vis(o, rng)
    box("shel_post", (0.5, 0.5, 11), (-5, 4, 5.5), M("#22262b", .4), 0.05); box("shel_roof", (8, 5, 0.5), (-8, 4, 11), M("#22262b", .4), 0.05)
    b = actor("blue", "bestie", 3.3, -2.6, -80, top="#2f6fd8", bot="#2a3a6a", hair="#e8c060")
    t = nf / FPS; b.pose(0, armL=(60, 20)); b.pose(.35, armL=(92, 28)); b.pose(t, armL=(92, 28))
    red_roofs(); env()
    c = cam((6.4, -11, 6.4), (1.4, 0, 5.3), lens=26, fstop=2.0, focus=(0, -1, 5))
    camkeys(c, [(1, (6.4, -11, 6.4), (1.4, 0, 5.3), 26), (nf, (5.8, -9.6, 6.3), (1.3, 0, 5.3), 27)])
    go("a4", nf)

# ---------------------------------------------------------------- shot 5: rent collector scans wrist
def a5():
    ground(); walkway(-200, -9, 200, -9, 5)
    RH.house("hw", (-4, -2, 0), 0, 22, 11, 2, "#ead6ae", seed=4, yard=True, number=29, door_side=-.5)
    RH.house("hw2", (18, -2, 0), 0, 20, 11, 2, "#efdcb8", seed=5)
    m = actor("collect", "dad", -2.4, -15.5, 40, top="#25262c", bot="#25262c", hair="#3a3f46")
    f = actor("femme", "mom", 2.2, -16.5, -40, top="#5a3ad0", bot="#2f4f9a", hair="#b8562a")
    nf = dur(5); t = nf / FPS
    f.pose(0, armR=(50, 0)); f.pose(.3, armR=(80, 10)); f.pose(t, armR=(80, 10))
    m.pose(0, armL=(30, 0)); m.pose(.4, armL=(80, -15)); m.pose(t, armL=(82, -15))
    red_roofs(); env()
    c = cam((-6, -34, 6.0), (0.3, -15, 5.0), lens=32, fstop=2.2, focus=(0.3, -16.5, 5.0))
    camkeys(c, [(1, (-6, -34, 6.0), (0.3, -15, 5.0), 32), (nf, (-5.4, -31.5, 5.9), (0.3, -15, 5.0), 33)])
    go("a5", nf)

SH = {"bt": bt, "a0": a0, "a1": a1, "a2": a2, "a3": a3, "a4": a4, "a5": a5}
if __name__ == "__main__":
    for k in (SH if SEL == "all" else SEL.split(",")):
        core.reset(); _CTR.clear(); SH[k]()
