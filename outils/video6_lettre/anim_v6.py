"""Vidéo 6 « La lettre de mes 80 ans » : plans. usage: runb.py anim_v5.py <h0,h1|all> [samples]
Découpage calculé sur les durées réelles de la narration (v6/timing.json) ; sinon estimation par nombre de mots."""
import sys, math
sys.path.insert(0, "/tmp/claude-0/s/047975074569/scratchpad/r2bl")
from v6kit import *
from mathutils import Vector
from rbx import acting as ACT
from anim3 import cheer
import anim as A
import random as _rnd
from v6cuts import SHOTS, make_cuts
CUTS = make_cuts(); IDX = {n: i for i, (n, _, _) in enumerate(SHOTS)}
def nf_of(name): i = IDX[name]; return CUTS[i + 1] - CUTS[i]
def ex(ch, t, name): ACT.face(ch, t, expr=name)

def shot(name, l0, t0, l1, t1, lens=32, fstop=2.8, focus=None, ease="EASE_IN_OUT", lens1=None):
    if any(o.name.endswith("_back") for o in bpy.data.objects):     # indoors: rim lights sit near the back wall -> hot spots
        for o in bpy.data.objects:
            if o.type == "LIGHT" and o.name.endswith("_rim"): o.location.y = min(o.location.y, 1.5); o.data.energy *= .6
    nf = nf_of(name); c = cam(l0, t0, lens=lens, fstop=fstop, focus=focus or t0)
    camkeys(c, [(1, l0, t0, lens), (nf, l1, t1, lens1 or lens)], ease=ease); go("v6_" + name, nf)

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
    o = light(n, "AREA", loc, power, hexc("#fff0dc"), 3, target=tgt)
    bpy.data.lights[n].specular_factor = 0.0      # no hot-spot reflection on the walls
    return o

LY = STREET_Y0 + 3 * 22


def lie(ch, x, y, z, blanket="#5a4ab0", cover=True):
    e = core.empty(ch.name + "_lie", (x, y, z), rot=(-90, 0, 0)); ch.root.parent = e
    if cover: box(ch.name + "_blk", (3.6, 3.8, .5), (x, y + 1.9, z + 1.05), mat("blk" + blanket, hexc(blanket), rough=.85), .22)
    return e

MOM, DAD, INES, SAM = (-1.6, 6.6, 0), (1.6, 6.6, 0), (4.6, 3.0, -90), (-4.6, 3.0, 90)

def hr(n="kt"):
    home_room(n, tiny=False, table=False)
    for o in list(bpy.data.objects):
        if o.name in (n + "_ll",): bpy.data.objects.remove(o, do_unlink=True)

def gp_photo():
    """Sepia studio portrait of grandpa rendered once in 3D; shipped as a texture for the framed photo."""
    p = f"{V6}/photo_gp3d.png"
    if os.path.exists(p): return p
    core.reset(); env(); bpy.context.scene.view_settings.exposure = -0.1
    box("bg", (30, .4, 30), (0, 6, 8), mat("pbg", hexc("#b89a70"), rough=.9), 0)
    g = grandpa6("gp", 0, 2, 0, expr="smile"); light("pk", "AREA", (-4, -6, 9), 900, hexc("#fff0dc"), 4, target=(0, 2, 4.6))
    sc = bpy.context.scene; c = cam((0, -6, 4.9), (0, 2, 4.4), lens=60); sc.camera = c
    sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = 600, 760, 100
    raw = f"{V6}/photo_gp3d_raw.png"; sc.render.filepath = raw; bpy.ops.render.render(write_still=True)
    im = Image.open(raw).convert("L"); im = Image.merge("RGB", [im.point(lambda v: min(255, int(v * 1.07 + 8))), im.point(lambda v: int(v * .95 + 4)), im.point(lambda v: int(v * .78))])
    im.save(p); core.reset(); return p

def kitchen(expo=-0.15, people=("mom", "dad", "ines", "sam"), ex_={}):
    hr("kt"); family_table("ft"); indoor(expo, world=.22)
    keylight("ktk", (-8, -6, 10), (0, 4, 4), 380); keylight("ktf", (7, -5, 8), (0, 4, 4), 160)
    out = {}
    if "mom" in people: out["mom"] = mom6("mom", MOM[0], MOM[1], MOM[2], expr=ex_.get("mom", "smile"))
    if "dad" in people: out["dad"] = dad6("dad", DAD[0], DAD[1], DAD[2], expr=ex_.get("dad", "content"))
    if "ines" in people: out["ines"] = ines6("ines", INES[0], INES[1], INES[2], expr=ex_.get("ines", "content"))
    if "sam" in people: out["sam"] = sam("sam", SAM[0], SAM[1], SAM[2], expr=ex_.get("sam", "content"))
    return out

def env_label(): return tex_env_label("Sam", f"{V6}/env_sam.png")
def flat_env(n, loc, s=1.0, rotz=0):
    return flat(core.card(n, 3.0 * s, 1.9 * s, loc, core.img_mat("envm", env_label(), emit=.1)), rotz)

# ================================================================== 0  la règle
def flat(o, rz=0, tilt=0):
    o.rotation_euler = (math.radians(tilt), 0, math.radians(rz)); return o

def g0():
    lies_street(leo_s=.9, mansion=False); env()
    shot("g0", (-70, -70, 46), (0, 40, 8), (-56, -48, 40), (0, 46, 8), lens=30, fstop=11)

def g1():
    kitchen(people=()); flat_env("env", (0, 3, 3.22), 1.0, 8)
    shot("g1", (0, -3.5, 9.2), (0, 3, 3.2), (0, -2.6, 8.6), (0, 3, 3.2), lens=30, fstop=4)

def g2():
    hr("st"); indoor(-0.2, world=.15); nf = nf_of("g2")
    D = mat("desk6", hexc("#8a5a3a"), rough=.5); box("desk", (6, 3, .3), (0, 3.4, 3.0), D, .05)
    for sx in (-2.7, 2.7): box(f"dl{sx}", (.3, 2.6, 2.9), (sx, 3.4, 1.45), D, .02)
    g = grandpa6("old", 0, 5.6, 0, expr="smile"); g.pose(0, armR=(60, -10)); g.pose(nf / FPS * .5, armR=(66, -14)); g.pose(nf / FPS, armR=(60, -10))
    flat(core.card("wpage", 1.8, 2.4, (.3, 3.2, 3.5), core.img_mat("wpm", tex_letter(["Cher Sam,"], f"{V6}/chersam.png"), emit=.05)), -8, 30)
    desk_lamp("dlamp", (-2.2, 4.2, 3.15)); keylight("g2k", (5, -3, 8), (0, 4.6, 4.2), 260)
    shot("g2", (2.4, -1.6, 6.2), (0, 4.4, 4.2), (2.0, -1.0, 6.0), (0, 4.4, 4.2), lens=34, fstop=2.8)

# ================================================================== 1  le facteur
def rider(nf, y0, y1, x=-18):
    b = bicycle("bike", x, y0, 90); p = postman("post", x, y0 + .2, 180, expr="smile", z=.6)
    p.pose(0, legL=(45, 0), legR=(20, 0), armL=(70, 5), armR=(70, -5), hipz=0)
    for f, y in ((1, y0), (nf, y1)):
        b.location.y = y; b.keyframe_insert("location", frame=f)
    p.pose(0, loc=(x, y0 + .2, .6)); p.pose(nf / FPS, loc=(x, y1 + .2, .6))
    for k in range(0, nf + 1, 10): p.pose(k / FPS, legL=(45 if k // 10 % 2 else 15, 0), legR=(15 if k // 10 % 2 else 45, 0))
    return b, p

def g3():
    lies_street(leo_s=.9, mansion=False); env(); nf = nf_of("g3"); rider(nf, -14, 2)
    shot("g3", (-31, 14, 5.0), (-18, -2, 3.4), (-30, 12, 5.0), (-18, 2, 3.4), lens=30, fstop=4)

def g4():
    lies_street(leo_s=.9, mansion=False); env(); nf = nf_of("g4")
    b = bicycle("bike", -18, 0, 90); p = postman("post", -18, .2, 180, expr="smile", z=.6); p.pose(0, armR=(80, -10))
    bell = bpy.data.objects["bike_bell"]; bpy.context.view_layer.update(); bl = bell.matrix_world.translation.copy()
    for f in range(1, nf + 1, 3): bell.rotation_euler.z = math.radians(25 if f // 3 % 2 else -25); bell.keyframe_insert("rotation_euler", frame=f)
    tg = (bl.x, bl.y, bl.z + .8)
    shot("g4", (bl.x - 2.2, bl.y + 4.2, bl.z + 1.6), tg, (bl.x - 1.8, bl.y + 3.6, bl.z + 1.4), tg, lens=30, fstop=2.8)

def g5():
    ch = kitchen(ex_={"ines": "happy", "sam": "happy"}); flat_env("env", (0, 3, 3.22), 1.0, 8)
    shot("g5", (0, -13, 10.5), (0, 3.2, 3.6), (0, -12.2, 10.2), (0, 3.2, 3.6), lens=19, fstop=5.6)

# ================================================================== 2-3  la lettre d'Inès
def hold_pages(ch, texs, y_off=-1.6, z=4.2, w=1.5):
    hp = headpos(ch); out = []
    for k, t in enumerate(texs):
        o = core.card(f"pg{k}", w, w * 1.375, (hp.x - 1.0 + k * 1.0, hp.y + y_off - k * .02, z), core.img_mat(f"pgm{k}", t, emit=.08)); o.rotation_euler.z = math.radians(-10 + k * 10)
        out.append(o)
    ch.pose(0, armL=(80, 15), armR=(80, -15)); return out

def g6():
    hr("kt"); family_table("ft"); indoor(-0.15, world=.22)
    i = ines6("ines", 0, 6.4, 0, expr="happy"); hold_pages(i, tex_ines_pages(), y_off=-1.3, z=3.25, w=1.2)
    keylight("g6k", (-5, -3, 8), (0, 5, 4.5), 320)
    shot("g6", (1.2, -.2, 5.2), (0, 6.4, 4.1), (1.0, .4, 5.1), (0, 6.4, 4.1), lens=34, fstop=2.8)

def page_close(name, tex, drift=.3):
    hr("kt"); indoor(-0.1, world=.25)
    core.card("page", 4, 5.5, (0, 4, 5), core.img_mat("pagem", tex, emit=.12))
    keylight("pk", (-4, -3, 9), (0, 4, 5), 200)
    shot(name, (-drift, -4.4, 5.3), (0, 4, 5.0), (drift, -3.8, 5.1), (0, 4, 5.0), lens=24, fstop=5.6)

def g7(): page_close("g7", tex_ines_pages()[0])
def g8(): page_close("g8", tex_ines_pages()[2], drift=-.3)

def g9():
    hr("kt"); family_table("ft"); indoor(-0.15, world=.22)
    i = ines6("ines", 0, 6.4, 0, expr="sad_tear"); hold_pages(i, tex_ines_pages()[:1], y_off=-1.6, z=3.4)
    keylight("g9k", (-3, 1, 7), (0, 6.4, 4.6), 240); ex(i, nf_of("g9") / FPS * .5, "joy")
    face("g9", i, 0, d=5.2, lens=46)

def g10():
    ch = kitchen(ex_={"ines": "joy", "mom": "joy", "dad": "happy", "sam": "happy"}); nf = nf_of("g10")
    hold_pages(ch["ines"], tex_ines_pages(), y_off=-1.0, z=3.4, w=1.0)
    for k in ("mom", "dad", "sam"): cheer(ch[k], nf, ph=len(k) * .4)
    shot("g10", (0, -12, 10.0), (0, 3.4, 3.8), (0, -11, 9.6), (0, 3.4, 3.8), lens=19, fstop=5.6)

# ================================================================== 4  Sam, 12 ans
def cake(loc):
    C = mat("cake", hexc("#f2e2c8"), rough=.6); P = mat("cakep", hexc("#e86a9a"), rough=.5)
    cyl("cake", 1.2, .9, (loc[0], loc[1], loc[2] + .45), C, 24); cyl("cakeic", 1.22, .15, (loc[0], loc[1], loc[2] + .9), P, 24)
    for k, dx in enumerate((-.2, .2)):
        core.card(f"num{k}", .3, .4, (loc[0] + dx, loc[1] - .7, loc[2] + 1.2), core.img_mat(f"numm{k}", tex_sign("12"[k], w=200, h=280, bg=(80, 160, 230), fg=(255, 255, 255), border=(80, 160, 230), size=220), emit=.4))
    for k, dx in enumerate((-.95, .95)):
        cyl(f"cand{k}", .05, .4, (loc[0] + dx, loc[1], loc[2] + 1.17), mat("cand", hexc("#ffffff"), rough=.5), 8)
        sphere(f"fl{k}", .08, (loc[0] + dx, loc[1], loc[2] + 1.45), mat("flame", hexc("#ffb030"), emit=hexc("#ffb030"), estr=12), scale=(1, 1, 1.6))

def g11():
    hr("kt"); family_table("ft"); indoor(-0.15, world=.22)
    s = sam("sam", 0, 6.4, 0, expr="toothy"); cake((0, 4.4, 3.15)); keylight("g11k", (-4, 0, 8), (0, 6.4, 4.6), 260)
    shot("g11", (0, -3, 6.2), (0, 5.5, 4.3), (0, -2.2, 6.1), (0, 5.6, 4.35), lens=50, fstop=2.8)

def g12():
    lies_street(leo_s=.9, mansion=False); env(); nf = nf_of("g12")
    p = postman("post", -6.4, LY - 1, 90, expr="neutral"); s = sam("sam", -2.6, LY - 1, -90, expr="content")
    p.pose(0, armR=(30, 0), head=(0, 0, 0)); p.pose(nf / FPS * .35, armR=(85, -5), head=(0, 0, 0)); p.pose(nf / FPS * .6, armR=(85, -5), head=(-55, 5, 0)); p.pose(nf / FPS, armR=(85, -5), head=(-60, 8, 0))
    core.card("envh", 1.4, .9, (-4.5, LY - 1.5, 3.7), core.img_mat("envm", env_label(), emit=.1))
    shot("g12", (-4.5, LY - 14.5, 5.4), (-4.5, LY - 1, 4.0), (-4.5, LY - 13.0, 5.3), (-4.5, LY - 1, 4.0), lens=28, fstop=4)

# ================================================================== 5-7  la feuille blanche
def sam_opens(ch, z=3.4):
    hp = headpos(ch["sam"]); ch["sam"].pose(0, armL=(70, 15), armR=(70, -15))
    return core.card("blank", 1.3, 1.8, (hp.x + 1.1, hp.y - .7, z), core.img_mat("blankm", tex_blank(), emit=.1), facing="-Y", rot_extra=-30)

def g13():
    ch = kitchen(ex_={"ines": "content", "mom": "smile", "dad": "content", "sam": "worried"}); sam_opens(ch)
    shot("g13", (.4, -3.0, 6.0), (-4.2, 3, 4.2), (0, -2.4, 5.9), (-4.2, 3, 4.3), lens=30, fstop=3.2)

def g14():
    hr("kt"); indoor(-0.1, world=.25)
    core.card("page", 4, 5.5, (0, 4, 5), core.img_mat("blankm", tex_blank(), emit=.12))
    S = mat("skin6", hexc("#e8b48c"), rough=.5)
    for sx in (-1, 1): box(f"thumb{sx}", (.6, .3, 1.0), (sx * 1.9, 3.8, 4.2), S, .1)
    keylight("pk", (-4, -3, 9), (0, 4, 5), 200)
    shot("g14", (0, -4.6, 5.2), (0, 4, 5.0), (0, -4.0, 5.1), (0, 4, 5.0), lens=24, fstop=5.6)

def g15():
    ch = kitchen(ex_={"mom": "pop_shock", "dad": "shock", "ines": "shock", "sam": "worried"}); nf = nf_of("g15")
    m = ch["mom"]; m.pose(0, armR=(70, -10)); m.pose(nf / FPS * .2, armR=(70, -10)); m.pose(nf / FPS * .35, armR=(30, -20))
    c = cup("cup", (MOM[0] + .7, MOM[1] - 1.4, 3.9)); f0, f1 = int(nf * .22), int(nf * .5)
    for f, z, r in ((1, 3.9, 0), (f0, 3.9, 0), (f1, .3, 120)):
        c.location.z = z; c.rotation_euler.x = math.radians(r); c.keyframe_insert("location", frame=f); c.keyframe_insert("rotation_euler", frame=f)
    vis(c, (1, f1))
    for o in shards("shard", (MOM[0] + .7, MOM[1] - 1.8, .05), seed=3): vis(o, (f1 + 1, nf))
    shot("g15", (-1, -6, 5.2), (-1.4, 4.8, 2.8), (-1.2, -5, 4.4), (-1.3, 4.8, 1.8), lens=30, fstop=3.2)

def g16():
    ch = kitchen(ex_={"dad": "sad", "mom": "sad_tear", "ines": "worried", "sam": "sad"}); nf = nf_of("g16")
    mo.walk(ch["dad"], 0, nf / FPS, [(DAD[0], DAD[1], 0), (6.5, 7.5, 0), (8.5, 2, 0)])
    shot("g16", (-1, -12, 8.5), (2, 4, 4.2), (-.4, -11, 8.2), (4, 4, 4.2), lens=20, fstop=4)

def g17():
    ch = kitchen(expo=-0.5, people=("mom", "ines", "sam"), ex_={"mom": "sad_tear", "ines": "sad", "sam": "sad"})
    flat(core.card("blank_t", 1.6, 2.2, (-1, 2.4, 3.22), core.img_mat("blankm", tex_blank(), emit=.1)), 14)
    shot("g17", (0, -13, 10.5), (0, 3.2, 3.6), (0, -12.4, 10.3), (0, 3.2, 3.6), lens=19, fstop=5.6)

def g18():
    ch = kitchen(expo=-0.35, people=("sam",), ex_={"sam": "sad_tear"})
    face("g18", ch["sam"], 90, d=5.0, side=-.8, lens=46)

# ================================================================== 8-9  la nuit
def g19():
    bedroom4(lamp=True); indoor(-0.4, world=.12)
    s = sam("sam", 0, 0, 0, expr="sad"); lie(s, -5, 4.6, 2.7, blanket="#5a4ab0")
    i = ines6("ines", -2.9, 4.2, 45, expr="sad", z=1.9); i.pose(0, hipz=-1.8, legL=(90, 0), legR=(90, 0), armL=(20, 5), armR=(20, -5))
    for k, t in enumerate(tex_ines_pages()):
        flat(core.card(f"bp{k}", 1.1, 1.5, (-4.1 - k * .35, 5.2 + k * .5, 4.07 + k * .01), core.img_mat(f"bpm{k}", t, emit=.1)), -15 + k * 12)
    flat(core.card("bblank", 1.1, 1.5, (-5.6, 6.4, 4.1), core.img_mat("blankm", tex_blank(), emit=.12)), 8)
    keylight("g19k", (2, -2, 9), (-4, 5, 3.5), 320)
    shot("g19", (1.5, -1.0, 8.6), (-4.3, 5.6, 3.6), (1.1, -.4, 8.4), (-4.3, 5.6, 3.6), lens=28, fstop=3.2)

def g20():
    bedroom4(lamp=False); nightlook(expo=-0.25)
    s = sam("sam", 0, 0, 0, expr="worried"); lie(s, -5, 4.6, 2.7, blanket="#5a4ab0")
    ex(s, nf_of("g20") / FPS * .5, "worried_dart"); bpy.context.view_layer.update(); hp = headpos(s)
    shot("g20", (hp.x + 3.2, hp.y - 3.0, hp.z + 3.0), tuple(hp), (hp.x + 2.7, hp.y - 2.5, hp.z + 2.6), tuple(hp), lens=28, fstop=2.8)

def lamp_desk(page_tex_list=None, nf=None):
    bedroom4(lamp=False); nightlook(expo=-0.2)
    D = mat("desk6", hexc("#8a5a3a"), rough=.5); box("desk", (6, 3, .3), (5, 9.6, 3.0), D, .05)
    desk_lamp("dlamp", (6.6, 10.4, 3.15))
    S = mat("skin6", hexc("#e8b48c"), rough=.5)
    for sx in (-1, 1): box(f"thumb{sx}", (.3, .2, .5), (4.6 + sx * .95, 9.0, 3.9), S, .06)

def lemon_card(name, tex, loc=(4.6, 9.1, 4.45), w=1.9):
    o = core.card(name, w, w * 1.375, loc, core.img_mat(name + "_m", tex, emit=.15)); o.rotation_euler.x = math.radians(78); return o

def g21():
    lamp_desk(); nf = nf_of("g21"); c = lemon_card("blank", tex_blank())
    for f, x in ((1, 3.2), (nf, 4.6)): c.location.x = x; c.keyframe_insert("location", frame=f)
    shot("g21", (4.4, 2.8, 5.0), (4.8, 9.1, 4.4), (4.4, 3.3, 4.9), (4.8, 9.1, 4.4), lens=34, fstop=4)

def blend_tex(a, b, t, p):
    if os.path.exists(p): return p
    A = Image.open(a).convert("RGB"); B = Image.open(b).convert("RGB").resize(A.size)
    Image.blend(A, B, t).save(p); return p

def g22():
    lamp_desk(); nf = nf_of("g22"); steps = 6
    for k in range(steps + 1):
        t = k / steps; tx = blend_tex(tex_blank(), tex_lemon(sig=False), t, f"{V6}/reveal{k}.png")
        c = lemon_card(f"rv{k}", tx); f0 = 1 if k == 0 else int(nf * (.15 + .6 * k / steps)); f1 = nf if k == steps else int(nf * (.15 + .6 * (k + 1) / steps)) - 1
        vis(c, (f0, f1))
    light("g22w", "POINT", (5.4, 8.0, 5.0), 30, hexc("#ffb060"), .3)
    shot("g22", (4.6, 3.0, 4.8), (4.6, 9.1, 4.45), (4.6, 3.6, 4.7), (4.6, 9.1, 4.45), lens=34, fstop=4)

def g23():
    hr("kt"); family_table("ft"); indoor(-0.1, world=.25)
    g = grandpa6("gp", 1.8, 5.8, -20, expr="laugh_smug"); s = sam("sam", -1.8, 5.8, 20, expr="joy")
    sphere("lemon", .45, (0, 3.4, 3.6), mat("lemon", hexc("#f2d21e"), rough=.4), scale=(1, 1, .8))
    sphere("lemon2", .45, (.9, 2.6, 3.6), mat("lemon", hexc("#f2d21e"), rough=.4), scale=(1, 1, .8))
    cyl("bowl", .7, .4, (-1, 3, 3.35), mat("bowl", hexc("#f6f6f6"), rough=.2), 20)
    flat(core.card("lpage", 1.6, 2.2, (-1.2, 2.0, 3.4), core.img_mat("lpm", tex_lemon(sig=False), emit=.1)), 0, 35)
    g.pose(0, armR=(70, -10)); s.pose(0, armL=(70, 10))
    light("g23w", "AREA", (-6, -4, 9), 700, hexc("#ffd8a0"), 6, target=(0, 4, 4))
    shot("g23", (0, -6.5, 6.6), (0, 4.4, 4.0), (0, -5.6, 6.4), (0, 4.4, 4.0), lens=30, fstop=2.8)

def g24():
    lamp_desk(); lemon_card("lem", tex_lemon(sig=False)); light("g24w", "POINT", (5.4, 8.0, 5.0), 30, hexc("#ffb060"), .3)
    shot("g24", (4.6, 4.4, 5.2), (4.6, 9.1, 4.9), (4.6, 4.9, 5.1), (4.6, 9.1, 4.9), lens=34, fstop=4)

def g25():
    lamp_desk(); lemon_card("lem", tex_lemon(sig=True)); light("g25w", "POINT", (5.4, 8.0, 5.0), 30, hexc("#ffb060"), .3)
    shot("g25", (4.8, 5.4, 4.2), (4.8, 9.1, 3.9), (4.8, 5.8, 4.1), (4.8, 9.1, 3.9), lens=34, fstop=4)

def g26():
    ph = gp_photo()
    hr("hl"); indoor(-0.35, world=.15)
    F = mat("frame6", hexc("#6a4a2a"), rough=.4); box("frame", (4.4, .3, 5.4), (0, 9.7, 7), F, .1)
    core.card("photo", 3.6, 4.6, (0, 9.5, 7), core.img_mat("photom", ph, emit=.15))
    box("ribbon", (2.4, .08, .4), (1.45, 9.45, 9.05), mat("ribbon", hexc("#101010"), rough=.6), .02, rot=(0, 45, 0))
    box("shelf", (8, 2, .3), (0, 9, 3.6), F, .05)
    for k, dx in enumerate((-2.6, 2.6)):
        cyl(f"cndl{k}", .25, 1.2, (dx, 9, 4.35), mat("cndl", hexc("#f6f2e6"), rough=.5), 12)
        sphere(f"cfl{k}", .14, (dx, 9, 5.1), mat("flame", hexc("#ffb030"), emit=hexc("#ffb030"), estr=12), scale=(1, 1, 1.6))
        light(f"cl{k}", "POINT", (dx, 8.6, 5.3), 25, hexc("#ffb060"), .2)
    keylight("g26k", (-4, 1, 9), (0, 9.5, 7), 180)
    shot("g26", (0, -1.6, 6.6), (0, 9.5, 6.6), (0, -.6, 6.7), (0, 9.5, 6.7), lens=30, fstop=4)

# ================================================================== 13-14  la poste
def post(expr_p="smile", sam_x=-2.2, with_sam=True):
    door = post_office("po"); indoor(-0.1, world=.3)
    p = postiere("pst", 2.2, 8, -90, expr=expr_p); s = sam("sam", sam_x, 8, 90, expr="determined", bag=True) if with_sam else None
    keylight("pok", (-6, 0, 9), (0, 8, 4.5), 500)
    return p, s

def g27():
    p, s = post(sam_x=-10); nf = nf_of("g27")
    mo.walk(s, 0, nf / FPS, [(-12, -2, 0), (-2.2, 8, 0)])
    shot("g27", (-16, -14, 9), (0, 10, 4), (-15, -12.5, 8.6), (-1, 10, 4), lens=26, fstop=5.6)

def g28():
    p, s = post(); nf = nf_of("g28"); s.pose(0, armR=(40, 0)); s.pose(nf / FPS * .4, armR=(95, -5))
    for o in list(bpy.data.objects):
        if o.name in ("po_bx0", "po_lt0", "po_lt1", "po_bx1"): bpy.data.objects.remove(o, do_unlink=True)
    core.card("lsheet", 1.0, 1.4, (-.9, 7.4, 4.6), core.img_mat("lsm", tex_lemon(sig=True), emit=.1), facing="-Y", rot_extra=35)
    shot("g28", (0, 1.4, 6.8), (0, 8, 4.5), (0, 2.0, 6.6), (0, 8, 4.5), lens=18, fstop=4)

def g29():
    p, s = post(expr_p="smile", with_sam=False); ex(p, nf_of("g29") / FPS * .4, "neutral")
    face("g29", p, -90, d=5.6, lens=46)

def g30():
    p, s = post(expr_p="neutral"); nf = nf_of("g30")
    shutter("shut", 1.3, 2, 14, 14, 9.6, 3.1, nf, int(nf * .15), int(nf * .8))
    shot("g30", (-11, -3, 6.2), (1.2, 8, 5.0), (-10.2, -2.2, 6.0), (1.2, 8, 5.0), lens=26, fstop=4)

def g31():
    post_office("po"); indoor(-0.2, world=.25); s = sam("sam", 14, 19.5, 90, expr="lookup", bag=True)
    keylight("g31k", (10, 14, 9), (19.3, 22, 6.6), 300)
    shot("g31", (8, 14, 6.5), (18, 21.5, 6.0), (9, 15, 6.5), (18, 21.5, 6.0), lens=30, fstop=4)

# ================================================================== 15-17  le bus
def g32():
    bedroom4(lamp=True); indoor(-0.3, world=.15)
    for o in list(bpy.data.objects):
        if "cal" in o.name.lower() and o.type == "MESH" and o.location.x < -10: bpy.data.objects.remove(o, do_unlink=True)
    core.card("cal13", 4, 4.7, (-11.5, 2, 7.5), core.img_mat("cal13m", tex_cal_day(13, "JUIN", f"{V6}/cal13.png"), emit=.2), facing="+X")
    keylight("g32k", (-4, -2, 9), (-11.5, 2, 7.5), 250)
    shot("g32", (-2.5, 1.0, 7.4), (-11.5, 2, 7.5), (-3.4, 1.2, 7.5), (-11.5, 2, 7.5), lens=36, fstop=4)

def g33():
    schoolyard(); env(); bus("sbus", -2, 2, 0, col=BUS_Y, length=24)
    for k, x in enumerate((-12, -10, -8)): kid(f"k{k}", x, -5, 20 + k * 10, 30 + k, expr="happy")
    shot("g33", (-28, -22, 7), (-2, 4, 5), (-26, -20, 6.8), (-2, 4, 5), lens=28, fstop=5.6)

def class_room():
    schoolyard(); env()
    t = teacher("tch", 2.2, 2, -90, expr="smile"); s = sam("sam", -2.2, 2, 90, expr="determined", bag=True)
    return t, s

def g34():
    t, s = class_room(); nf = nf_of("g34"); s.pose(0, armR=(40, 0)); s.pose(nf / FPS * .5, armR=(95, -5))
    core.card("lsheet", 1.0, 1.4, (-.7, 1.6, 4.4), core.img_mat("lsm", tex_lemon(sig=True), emit=.1), facing="-Y", rot_extra=40)
    shot("g34", (0, -11, 5.4), (0, 2, 4.2), (0, -10, 5.3), (0, 2, 4.2), lens=24, fstop=4)

def g35():
    t, s = class_room(); ex(t, 0, "laugh_smug")
    face("g35", t, -90, d=5.4, side=2.5, lens=40)

def g36():
    t, s = class_room(); nf = nf_of("g36"); t.pose(0, armL=(85, 10), armR=(85, -10)); ex(t, nf / FPS * .55, "worried")
    core.card("lsheet", 1.3, 1.8, (1.0, 1.7, 3.7), core.img_mat("lsm", tex_lemon(sig=True), emit=.1), facing="-Y", rot_extra=-25)
    shot("g36", (0, -2.4, 5.4), (1.5, 2, 4.5), (.2, -1.9, 5.3), (1.5, 2, 4.5), lens=28, fstop=2.8)

def g37():
    t, s = class_room(); ex(t, 0, "pop_shock")
    face("g37", t, -90, d=4.8, side=2.2, lens=42, push=.9)

def g38():
    hr("kt"); indoor(-0.2, world=.2)
    core.card("old", 4, 5.5, (-1.2, 4, 5), core.img_mat("oldm", tex_lemon(sig=False, aged=True), emit=.12)).rotation_euler.y = math.radians(-6)
    core.card("new", 4, 5.5, (1.4, 3.9, 5), core.img_mat("newm", tex_lemon(sig=True), emit=.12)).rotation_euler.y = math.radians(5)
    keylight("pk", (-4, -3, 9), (0, 4, 5), 220)
    shot("g38", (0, -7.6, 5.2), (0, 4, 5.0), (0, -6.6, 5.1), (0, 4, 5.0), lens=24, fstop=5.6)

def g39():
    schoolyard(); env(); nf = nf_of("g39"); b, _ = bus("sbus", -2, 2, 0, col=BUS_Y, length=24)
    for f, x in ((1, -2), (int(nf * .15), -2), (nf, 16)): b.location.x = x; b.keyframe_insert("location", frame=f)
    s = sam("sam", -8, -8, 0, expr="worried", bag=True); t = teacher("tch", -5, -8.5, -20, expr="worried")
    shot("g39", (-14, -22, 5.6), (-2, -3, 4.6), (-13.4, -21, 5.6), (-1, -3, 4.6), lens=26, fstop=4)

SH6 = {k: v for k, v in globals().items() if k[0] == "g" and k[1:].isdigit() and callable(v)}
if __name__ == "__main__":
    for k in (sorted(SH6, key=lambda s: int(s[1:])) if A.SEL == "all" else A.SEL.split(",")):
        core.reset(); A._CTR.clear(); SH6[k]()
