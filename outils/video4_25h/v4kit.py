"""Vidéo 4 (originale) « La 25e heure » : décors, accessoires, personnages. Importé par anim_v4.py dans Blender."""
import os, math, random
from v3kit import *           # r3kit + anim helpers, bus, town3, rainy, ...
from anim3 import hourglass_obj, indoor, headpos, checker_mat, cheer
from rbx import town as TW
from PIL import Image, ImageDraw

V4 = "/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/v4tex"; os.makedirs(V4, exist_ok=True)
NIGHT_BLUE = "#9db4ff"

# ------------------------------------------------------------------ textures
def tex_clockface(h=0, m=0, label=None, p=None, roman=True, glow=(255, 236, 190)):
    p = p or f"{V4}/clock_{h:02d}{m:02d}{'_' + label if label else ''}.png"
    if os.path.exists(p): return p
    S = 1024; im = Image.new("RGB", (S, S), (24, 18, 12)); d = ImageDraw.Draw(im); c = S / 2
    d.ellipse((20, 20, S - 20, S - 20), fill=(60, 40, 18)); d.ellipse((50, 50, S - 50, S - 50), fill=glow)
    nums = ["XII", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI"] if roman else [str(k or 12) for k in range(12)]
    for k in range(12):
        a = math.radians(k * 30 - 90); d.text((c + math.cos(a) * 385, c + math.sin(a) * 385), nums[k], font=ftt(70), fill=(40, 26, 10), anchor="mm")
    for k in range(60):
        a = math.radians(k * 6 - 90); r0 = 445 if k % 5 else 425
        d.line((c + math.cos(a) * r0, c + math.sin(a) * r0, c + math.cos(a) * 460, c + math.sin(a) * 460), fill=(40, 26, 10), width=4 if k % 5 else 9)
    if label: d.text((c, c + 170), label, font=ftt(90), fill=(170, 30, 20), anchor="mm")
    am = math.radians(m * 6 - 90); ah = math.radians((h % 12) * 30 + m * .5 - 90)
    d.line((c, c, c + math.cos(ah) * 230, c + math.sin(ah) * 230), fill=(20, 14, 8), width=26)
    d.line((c, c, c + math.cos(am) * 340, c + math.sin(am) * 340), fill=(20, 14, 8), width=14)
    d.ellipse((c - 30, c - 30, c + 30, c + 30), fill=(20, 14, 8)); im.save(p); return p

def tex_tag(txt, p=None, w=700, h=260, size=110, bg=(246, 236, 210), fg=(40, 26, 12)):
    p = p or f"{V4}/tag_{txt.replace(' ', '_').replace('.', '')}.png"
    if os.path.exists(p): return p
    im = Image.new("RGB", (w, h), bg); d = ImageDraw.Draw(im); d.rectangle((6, 6, w - 6, h - 6), outline=(120, 80, 30), width=8)
    s = size
    while ftt(s).getlength(txt) > w - 60 and s > 40: s -= 6
    d.text((w / 2, h / 2), txt, font=ftt(s), fill=fg, anchor="mm"); im.save(p); return p

def tex_calendar(p=None):
    p = p or f"{V4}/cal_29fev.png"
    if os.path.exists(p): return p
    im = Image.new("RGB", (600, 700), (250, 248, 242)); d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 600, 190), fill=(200, 40, 40)); d.text((300, 95), "FÉVRIER", font=ftt(100), fill=(255, 255, 255), anchor="mm")
    d.text((300, 440), "29", font=ftt(330), fill=(30, 30, 30), anchor="mm"); im.save(p); return p

def tex_notebook(p=None):
    p = p or f"{V4}/cahier.png"
    if os.path.exists(p): return p
    im = Image.new("RGB", (800, 560), (250, 250, 244)); d = ImageDraw.Draw(im)
    for y in range(60, 560, 34): d.line((0, y, 800, y), fill=(150, 190, 230), width=2)
    d.line((90, 0, 90, 560), fill=(230, 90, 90), width=3)
    for k, t in enumerate(["12 + 7 = 19", "8 x 4 = 32", "45 - 18 = 27", "Devoirs finis !"]):
        d.text((120, 70 + k * 68), t, font=ftt(46, bold=False), fill=(40, 60, 150))
    im.save(p); return p

# ------------------------------------------------------------------ characters
def nina(n, x, y, rot, expr="content", z=0.0, pyjama=True):
    return actor(n, "crush", x, y, rot, top="#9a7ad8" if pyjama else "#e0567a", bot="#6a5ab0" if pyjama else "#2f3a5a",
                 hair="#3a2014", expr=expr, counter=False, z=z, skin="#e8b48c")

def grey_man(n, x, y, rot, expr="smug", z=0.0, hat=True, case=True):
    ch = actor(n, "host", x, y, rot, top="#6b6f78", bot="#4a4d55", hair="#8a8a8a", expr=expr, counter=False, z=z, skin="#d9c6b4")
    G = mat("gm_coat", hexc("#5f636c"), rough=.75); K = mat("gm_hat", hexc("#2a2c31"), rough=.6)
    box(n + "_coat", (2.3, 1.5, 3.2), (0, 0, -3.4), G, .2, parent=ch.head)    # long coat skirt under the torso
    if hat:
        cyl(n + "_brim", 1.25, .1, (0, 0, .95), K, 24, parent=ch.head)
        cyl(n + "_crown", .82, .9, (0, 0, 1.4), K, 24, parent=ch.head)
    return ch

def suitcase(n, parent=None, loc=(0, -.4, -2.6)):
    B = mat("case_b", hexc("#3a2a1e"), rough=.55); M_ = mat("case_m", hexc("#c9a043"), rough=.3, metal=.8)
    r = core.empty(n, loc, parent=parent)
    box(n + "_b", (1.6, .45, 1.15), (0, 0, 0), B, .08, parent=r); box(n + "_h", (.5, .1, .12), (0, 0, .65), M_, .03, parent=r)
    return r

def mom_sleep(n, x, y, z, rot=0, hair="#2a1a12", grey3=False):
    ch = actor(n, "mom", x, y, rot, top="#d8c8e8", bot="#d8c8e8", hair=hair, expr="sleepy", counter=False, z=z, skin="#e8b48c")
    if grey3:
        W = mat("whitehair", hexc("#ffffff"), rough=.4, emit=hexc("#ffffff"), estr=1.2)
        for k in range(3): box(f"{n}_wh{k}", (.13, 1.1, .13), (-.35 + k * .35, -.2, .85 + .04 * k), W, .02, rot=(0, 0, -20 + k * 20), parent=ch.head)
    return ch

# ------------------------------------------------------------------ props
def bed(n, x, y, rot=0, blanket="#3a4a8a"):
    return TW.bed(n, (x, y, 0), rot, blanket=blanket)

def frozen_drops(center=(0, 0, 0), size=(30, 30), h=16, k=260, seed=4, r=.06, L=.7):
    rng = random.Random(seed); W = mat("drop", hexc("#cfe6ff"), rough=.05, emit=hexc("#cfe6ff"), estr=.8, alpha=.7)
    cx, cy, cz = center; objs = []
    for i in range(k):
        objs.append(sphere(f"drop{i}", r, (cx + rng.uniform(-size[0] / 2, size[0] / 2), cy + rng.uniform(-size[1] / 2, size[1] / 2), cz + rng.uniform(.3, h)), W, scale=(1, 1, L / r / 2), seg=8))
    return objs

def bird(n, loc, rot=0, col="#2a2a30", wing=35):
    r = core.empty(n, loc, rot=(0, 0, rot)); B = mat("bird" + col, hexc(col), rough=.6); Y = mat("beak", hexc("#f2a81e"), rough=.5)
    sphere(n + "_b", .45, (0, 0, 0), B, scale=(1.6, 1, 1), parent=r); sphere(n + "_h", .3, (.7, 0, .25), B, parent=r)
    cyl(n + "_k", .08, .3, (1.05, 0, .22), Y, 8, rot=(0, 90, 0), parent=r)
    for s in (-1, 1): box(f"{n}_w{s}", (.9, 1.4, .06), (-.1, s * .8, .2), B, .03, rot=(s * wing, 0, 0), parent=r)
    box(n + "_t", (.6, .5, .05), (-.8, 0, .05), B, .02, rot=(0, -15, 0), parent=r)
    return r

def car(n, x, y, rot=0, col="#c8382e", lights=True):
    r = core.empty(n, (x, y, 0), rot=(0, 0, rot)); Bm = mat("car" + col, hexc(col), rough=.3, coat=.6)
    Gm = mat("carg", hexc("#1c2a38"), rough=.05); Km = mat("cark", hexc("#121316"), rough=.7)
    box(n + "_body", (7.2, 3.4, 1.4), (0, 0, 1.15), Bm, .3, parent=r); box(n + "_cab", (3.8, 3.0, 1.3), (-.3, 0, 2.4), Bm, .3, parent=r)
    box(n + "_ws", (.1, 2.7, 1.0), (1.55, 0, 2.4), Gm, .02, rot=(0, -25, 0), parent=r)
    for s in (-1, 1): box(f"{n}_win{s}", (3.2, .1, .9), (-.3, s * 1.5, 2.45), Gm, .02, parent=r)
    for sx in (-2.3, 2.3):
        for s in (-1, 1): cyl(f"{n}_t{sx}{s}", .62, .5, (sx, s * 1.55, .62), Km, 18, rot=(90, 0, 0), parent=r)
    if lights:
        E = mat("headl", hexc("#fff4d0"), emit=hexc("#fff4d0"), estr=6)
        for s in (-1, 1): box(f"{n}_hl{s}", (.1, .6, .3), (3.62, s * 1.1, 1.3), E, .02, parent=r)
    return r

def clock_tower(n="ct", x=0, y=30, h=0, m=0, label=None, glow=1.4, face_scale=1.0):
    """Stone clock tower on a square; face toward -Y at height ~22."""
    S_ = mat("ct_stone", hexc("#c9b99a"), rough=.8); D = mat("ct_dark", hexc("#6a5a46"), rough=.7); R = mat("ct_roof", hexc("#3a4a6a"), rough=.5)
    box(n + "_base", (12, 12, 14), (x, y, 7), S_, .2); box(n + "_mid", (10, 10, 16), (x, y, 22), S_, .2)
    box(n + "_cor", (11, 11, 1.2), (x, y, 14.6), D, .1); box(n + "_cor2", (11, 11, 1.2), (x, y, 30.6), D, .1)
    bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=8.2, depth=9, location=(x, y, 35.6), rotation=(0, 0, math.radians(45)))
    o = bpy.context.active_object; o.name = n + "_roof"; o.data.materials.append(R)
    box(n + "_door", (4, .4, 6), (x, y - 6.05, 3), mat("ct_door", hexc("#4a2c16"), rough=.6), .1)
    cyl(n + "_ring", 4.4 * face_scale, .6, (x, y - 5.05, 22), mat("ct_ring", hexc("#c9a043"), rough=.3, metal=.8), 48, rot=(90, 0, 0))
    face = core.card(n + "_face", 7.6 * face_scale, 7.6 * face_scale, (x, y - 5.4, 22), core.img_mat(n + f"_fm{h}{m}{label}", tex_clockface(h, m, label), emit=glow))
    light(n + "_glow", "POINT", (x, y - 8, 22), 900 * glow, hexc("#ffd690"), 2)
    return face

def plaza(n="pz", lamps=True, trees=True):
    ground("#3c5a2e")
    box(n + "_pave", (90, 90, .2), (0, 10, .02), checker_mat("pzck", .25, c1=(.62, .58, .52), c2=(.5, .46, .42), rough=.8), 0)
    cols = ["#e8c9a0", "#d9a07a", "#f0dcb4", "#c98a6a", "#e2d0b0"]
    for i, (bx, by, rt) in enumerate([(-34, 20, 90), (-34, 0, 90), (34, 20, -90), (34, 0, -90), (-20, 52, 180), (20, 52, 180)]):
        RH.house(f"{n}h{i}", (bx, by, 0), rt, 18, 12, 2, cols[i % 5], seed=i + 11, door_side=.4)
    if lamps:
        for i, (lx, ly) in enumerate([(-14, -6), (14, -6), (-14, 22), (14, 22)]):
            TW.street_lamp(f"{n}lp{i}", (lx, ly, .2), 0, on=True, power=900)
    if trees:
        for i, (tx, ty) in enumerate([(-24, -18), (24, -18)]): TW.tree(f"{n}tr{i}", (tx, ty, 0), 1.1, seed=i)

def fountain_frozen(n="fn", x=0, y=0):
    St = mat("fn_stone", hexc("#c9c4b8"), rough=.8); Wt = mat("fn_water", hexc("#7fd0ff"), rough=.05, emit=hexc("#9fdcff"), estr=.4)
    cyl(n + "_b", 3.6, 1.2, (x, y, .6), St, 32, bev=.1); cyl(n + "_w", 3.2, .1, (x, y, 1.15), Wt, 32)
    cyl(n + "_c", .5, 2.6, (x, y, 2.4), St, 16); cyl(n + "_t", 1.4, .4, (x, y, 3.7), St, 24, bev=.08)
    J = mat("fn_jet", hexc("#cfeeff"), rough=.05, emit=hexc("#cfeeff"), estr=.9, alpha=.7)
    cyl(n + "_j", .22, 1.6, (x, y, 4.7), J, 12)
    rng = random.Random(9)
    for k in range(40):                  # frozen droplets around the jet
        a = rng.uniform(0, math.tau); rr = rng.uniform(.4, 2.6); sphere(f"{n}_d{k}", .07, (x + math.cos(a) * rr, y + math.sin(a) * rr, 1.4 + rng.uniform(0, 3.8 - rr)), J, seg=8)

def tag_hourglass(n, txt, loc, s=1.0, empty=False, emit_tag=.35):
    hg = hourglass_obj(n, s=s, sand="#3a3a3a" if empty else "#ff9a2a")
    hg.location = loc
    if empty:                             # hide the sand: re-use a fully clear glass look
        for sl in hg.material_slots:
            if "hg_sand" in sl.material.name: sl.material = mat("hg_empty", hexc("#cfe4f0"), rough=.05, alpha=.12)
    t = core.card(n + "_tag", .95 * s, .35 * s, (loc[0], loc[1] - .52 * s, loc[2] + .62 * s), core.img_mat(n + "_tm", tex_tag(txt), emit=emit_tag))
    return hg, t

def bedroom4(win_view=True, lamp=True):
    """Nina's bedroom: walls, bed, window with the town at night, small night lamp. Bed head at +Y."""
    Wl = mat("br4_wall", hexc("#c8b8e8"), rough=.85); Fl = mat("br4_floor", hexc("#8a5a3a"), rough=.6)
    box("br4_floor", (30, 30, .4), (0, 0, -.2), Fl, 0); box("br4_back", (30, .4, 14), (0, 12, 7), Wl, 0)
    box("br4_left", (.4, 30, 14), (-12, 0, 7), Wl, 0); box("br4_right", (.4, 30, 14), (12, 0, 7), Wl, 0)
    bed("br4_bed", -5, 6, 0, blanket="#5a4ab0")
    box("br4_ns", (2.4, 2.2, 2.6), (-.6, 9.6, 1.3), mat("br4_wood", hexc("#b07a4a"), rough=.5), .1)
    if lamp:
        cyl("br4_lamp", .5, 1.4, (-.6, 9.6, 3.3), mat("br4_lampm", hexc("#ffe2a0"), emit=hexc("#ffd080"), estr=4), 16)
        light("br4_lampl", "POINT", (-.6, 9.2, 4.0), 160, hexc("#ffc070"), .6)
    if win_view:
        box("br4_winf", (7, .5, 6), (5, 11.9, 7.5), mat("br4_wf", hexc("#f2f2f2"), rough=.4), .1)
        core.card("br4_win", 6.2, 5.2, (5, 11.6, 7.5), mat("br4_sky", hexc("#1a2850"), emit=hexc("#2a3a78"), estr=1.2))
        light("br4_moon", "AREA", (5, 9, 9), 260, hexc(NIGHT_BLUE), 5, rot=(70, 0, 180))
    tex = tex_calendar(); core.card("br4_cal", 2.4, 2.8, (-11.75, 2, 7.5), core.img_mat("calm", tex, emit=.15), facing="+X")

def nightlook(expo=-0.55, world=.10, moon=1.2):
    indoor(expo, world=world, sun=0.0)
    s = TW.sun(moon, NIGHT_BLUE, 38, 150); s.data.use_shadow = True
