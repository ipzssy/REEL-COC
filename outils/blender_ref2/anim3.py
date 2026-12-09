"""Ref2 block 3 (shots 22-99) as 30fps animations. usage: runb.py anim3.py <scene,scene|all> [samples]
A scene may cover several consecutive reference shots (continuous move); frames are then split into a<i> folders."""
import sys, shutil, glob, random as _rnd
sys.path.insert(0, "/tmp/claude-0/s/047975074569/scratchpad/r2bl")
from anim import *
import anim as A
import rbakery as BK
from anim2 import grey_out, RED, GOLD, CYAN
from rbx import cast as CAST

def nfr(ids): return sum(dur(i) for i in ids)

def go_group(name, ids):
    nf = nfr(ids); go(name, nf)
    if os.environ.get("TEST"): return
    src = sorted(glob.glob(f"{OUT}/anim/{name}/f_*.png")); k = 0
    for i in ids:
        d = f"{OUT}/anim/a{i}"
        if os.path.abspath(d) != os.path.abspath(f"{OUT}/anim/{name}"):
            shutil.rmtree(d, ignore_errors=True); os.makedirs(d)
            for j in range(dur(i)): shutil.copy(src[k + j], f"{d}/f_{j + 1:04d}.png")
        k += dur(i)
    print("SPLIT", name, ids, flush=True)

def checker_mat(n, scale=.12, c1=(.86, .84, .8), c2=(.03, .03, .035), rough=.35):
    m = mat(n, hexc("#ffffff"), rough=rough); nt = m.node_tree; b = next(x for x in nt.nodes if x.type == "BSDF_PRINCIPLED")
    ck = nt.nodes.new("ShaderNodeTexChecker"); ck.inputs["Scale"].default_value = scale
    ck.inputs["Color1"].default_value = (*c1, 1); ck.inputs["Color2"].default_value = (*c2, 1)
    tc = nt.nodes.new("ShaderNodeTexCoord"); nt.links.new(tc.outputs["Object"], ck.inputs["Vector"]); nt.links.new(ck.outputs["Color"], b.inputs["Base Color"])
    return m

def headpos(ch):
    bpy.context.view_layer.update(); return ch.head.matrix_world.translation.copy()

def indoor(expo=-0.6, world=.12, sun=0.0):
    env(); bpy.context.scene.view_settings.exposure = expo
    w = bpy.context.scene.world
    for nd in w.node_tree.nodes:
        if nd.type == "BACKGROUND": nd.inputs[1].default_value *= world
    for o in bpy.data.objects:
        if o.type == "LIGHT" and o.data.type == "SUN": o.data.energy *= sun

def key_light(e_frames, ob, path="energy"):
    for f, v in e_frames: setattr(ob.data, path, v); ob.data.keyframe_insert(path, frame=f)

def sparks(n, p0, p1, nf, count=7, col="#40e8ff", arc=.7, speed=1.4, r=.16):
    GL = mat("spk" + col, hexc("#9ff8ff"), emit=hexc(col), estr=14)
    for k in range(count):
        s_ = sphere(f"{n}{k}", r, p0, GL, seg=10)
        for f in range(1, nf + 1, 2):
            u = ((f / nf) * speed + k / count) % 1.0
            s_.location = tuple(p0[a] + (p1[a] - p0[a]) * u for a in range(3))
            s_.location.z += arc * math.sin(u * math.pi); s_.keyframe_insert("location", frame=f)

def wc(name, ids, vals, col, sleeve="#e9b98f", cuff=None, floor="#9a9a9e", roll=-20, cam_from=(5.0, -17.5, 4.2), cam_to=(4.3, -15.6, 3.8), expo=-0.3, light_k=1.0):
    """Wrist screen close-up (shot-1 rig). floor: hex colour, 'checker', 'grass', 'dark'."""
    sk = mat("sl_" + sleeve, hexc(sleeve), rough=0.55)
    box("arm", (30, 4.4, 4.4), (4, 0, 0), sk, 0.6)
    if cuff: box("cuff", (1.2, 4.7, 4.7), (-3.6, 0, 0), mat("cf_" + cuff, hexc(cuff), rough=.5), 0.3)
    box("hand", (6, 4.0, 4.0), (-7, 0, 0), mat("skin1", hexc("#e9b98f"), rough=0.45), 0.6)
    box("band", (8.4, 5.4, 5.4), (0, 0, 0), mat("bandm", hexc("#1b2a30"), rough=0.3, metal=0.4), 0.5)
    hx = "#%02x%02x%02x" % col
    box("bez", (7.0, 0.6, 2.9), (0, -2.6, 0.6), mat("bez" + hx, hexc("#0f2228"), rough=0.2, metal=0.3, emit=hexc(hx), estr=3.0), 0.25)
    if floor == "checker": gm = checker_mat("ckf", .1)
    elif floor == "grass": gm = mat("gr_cl", hexc("#4fc22a"), rough=.8)
    elif floor == "dark": gm = mat("dk_cl", hexc("#2a1a10"), rough=.5)
    else: gm = mat("tbl" + floor, hexc(floor), rough=0.6)
    box("table", (160, 120, 1), (0, 10, -4.5), gm, 0)
    light("rim", "AREA", (-6, -8, 8), 1400 * light_k, hexc("#ffffff"), 6); light("top", "AREA", (2, 6, 14), 3000 * light_k, hexc("#ffffff"), 14)
    nf = nfr(ids); n = len(vals)
    for j, v in enumerate(vals):
        p = OUT + f"/ctr_{v.replace(':', '').replace(' ', '_')}_{col[0]}{col[1]}{col[2]}.png"; counter_png(v, p, col)
        o = core.card(f"scr{j}", 6.3, 2.15, (0, -2.93, 0.6), core.img_mat(f"scrm{j}{v}{col}", p, emit=2.2))
        f0 = 1 + j * nf // n; f1 = (j + 1) * nf // n if j < n - 1 else nf
        vis(o, (f0, f1))
    env(); bpy.context.scene.view_settings.exposure = expo
    if floor == "dark":
        for o in bpy.data.objects:
            if o.type == "LIGHT" and o.data.type == "SUN": o.data.energy *= .1
    c = cam(cam_from, (-0.6, -2.5, 0.4), lens=30, fstop=2.2, focus=(0, -2.9, 0.6), roll=roll)
    c.keyframe_insert("location", frame=1); c.location = cam_to; c.keyframe_insert("location", frame=nf)
    go_group(name, ids)

# ---------------------------------------------------------------- characters
def oldman(n, x, y, rot, suit="#6b4428", pants="#5a3a22", ctxt="00:00:03", ccol=RED, expr="sad_tear", z=0.0, carm="armL"):
    return actor(n, "grandpa", x, y, rot, top=suit, bot=pants, expr=expr, ctxt=ctxt, ccol=ccol, z=z, carm=carm)

def ines(n, x, y, rot, expr="content", ctxt="90 ANS", ccol=GOLD, carm="armR", z=0.0):
    return actor(n, "host", x, y, rot, top="#f2b632", bot="#3a5a9a", hair="#1d1612", expr=expr, ctxt=ctxt, ccol=ccol, carm=carm, z=z)

def mere(n, x, y, rot, expr="smile", ctxt="09:12:30", ccol=CYAN, carm="armL"):
    return actor(n, "mom", x, y, rot, top="#f4f4f2", bot="#2a2a30", hair="#151515", expr=expr, ctxt=ctxt, ccol=ccol, carm=carm)

def valcourt(n, x, y, rot, expr="smug", ctxt="1000 ANS", ccol=GOLD, top="#3a1f4a", z=0.0, glasses=True, carm="armL"):
    ch = actor(n, "mayor", x, y, rot, top=top, bot="#2c1838", expr=expr, ctxt=ctxt, ccol=ccol, z=z, carm=carm)
    if glasses: CAST._glasses(ch, n + "_gl", mat("vgl", hexc("#1a1a1a"), rough=.3), "round", lens_z=0.05, w=0.17)
    return ch

def police(n, x, y, rot, expr="determined", ctxt=None):
    ch = actor(n, "dad", x, y, rot, top="#1c2233", bot="#1c2233", hair="#151212", expr=expr, ctxt=ctxt)
    CAP = mat("pcap", hexc("#151a26"), rough=.4); G = mat("pgold", hexc("#d8a93a"), rough=.3, metal=1)
    hd = ch.head
    box(n + "_cap", (1.36, 1.36, .42), (0, 0.02, .74), CAP, .08, parent=hd)
    box(n + "_capt", (1.5, 1.5, .14), (0, 0.02, .98), CAP, .06, parent=hd)
    box(n + "_vis", (1.3, .55, .08), (0, -.8, .55), mat("pvis", hexc("#0b0d12"), rough=.15), .03, parent=hd)
    box(n + "_badge", (.3, .06, .3), (0, -.71, .8), G, .03, parent=hd)
    box(n + "_band", (1.39, 1.39, .12), (0, 0.02, .6), mat("pband", hexc("#e8e8e8"), rough=.5), .02, parent=hd)
    return ch

def crowd_member(n, role, x, y, rot, top, bot="#2f4f9a", hair=None, expr="joy", ctxt=None, ccol=CYAN):
    return actor(n, role, x, y, rot, top=top, bot=bot, hair=hair, expr=expr, ctxt=ctxt, ccol=ccol)

def cheer(ch, nf, ph=0.0):
    for f in range(0, nf + 1, 4):
        t = f / FPS; a = 160 + 14 * math.sin(t * 9 + ph)
        ch.pose(t, armL=(a, 25 + 10 * math.sin(t * 7 + ph)), armR=(a - 6, 25 + 10 * math.cos(t * 7 + ph)))

def face_shot(name, ids, build, d=4.2, dx=0.6, dz=0.1, lens=55, push=0.6, roll=0, expo=None, dy_tgt=0.0):
    ch = build(); hp = headpos(ch); nf = nfr(ids)
    l0 = (hp.x + dx, hp.y - d, hp.z + dz); l1 = (hp.x + dx * .8, hp.y - d + push, hp.z + dz)
    tgt = (hp.x, hp.y + dy_tgt, hp.z - .15)
    c = cam(l0, tgt, lens=lens, fstop=2.0, focus=hp, roll=roll)
    camkeys(c, [(1, l0, tgt, lens), (nf, l1, tgt, lens)])
    if expo is not None: bpy.context.scene.view_settings.exposure = expo
    go_group(name, ids)

# ---------------------------------------------------------------- 22-24 red 00:00:03 over the bakery checker floor
def s22(): wc("s22", [22, 23, 24], ["00:00:03"], RED, sleeve="#6b4428", floor="checker", roll=-28, cam_from=(4.6, -16.5, 4.0), cam_to=(3.9, -14.6, 3.6))

# ---------------------------------------------------------------- 25: old man comes to the counter
def s25():
    BK.interior("bin"); nf = nfr([25]); t = nf / FPS
    om = oldman("vieux", -4.2, 24, 0); mo.walk(om, 0.0, t * .8, [(-4.2, 24, 0), (-4.2, 17, 0)])
    m = mere("mere", 3.6, 15, -90, expr="smile"); m.pose(0, armL=(20, 0)); m.pose(t, armL=(40, 0))
    indoor(-0.95, world=.3, sun=.2)
    c = cam((0.8, 2.0, 4.8), (-2.5, 17, 4.0), lens=30, fstop=2.6, focus=(-4, 17, 4))
    camkeys(c, [(1, (0.8, 2.0, 4.8), (-2.5, 17, 4.0), 30), (nf, (0.6, 4.0, 4.7), (-2.8, 17, 4.0), 31)])
    go_group("s25", [25])

# ---------------------------------------------------------------- 26-27: at the counter, ring pad, Inès on the right
def s26():
    BK.interior("bin"); ids = [26, 27]; nf = nfr(ids); t = nf / FPS
    om = oldman("vieux", -3.4, 13.6, 90, expr="sad_tear", carm="armR")
    om.pose(0, armR=(40, 0)); om.pose(.5, armR=(78, 0)); om.pose(t, armR=(80, 0))
    i_ = ines("ines", -3.2, 17.2, 90, expr="worried", ctxt="18:59:20", ccol=CYAN)
    pad = box("pad", (1.6, 1.6, .16), (.6, 13.6, 3.18), mat("padm", hexc("#0d1a1e"), rough=.3), .05)
    bpy.ops.mesh.primitive_torus_add(major_radius=.55, minor_radius=.07, location=(.6, 13.6, 3.3))
    o = bpy.context.active_object; o.data.materials.append(mat("ringc", hexc("#30e8ff"), emit=hexc("#30e8ff"), estr=8))
    indoor(-0.95, world=.3, sun=.2)
    c = cam((9.5, 13.2, 6.0), (-3.4, 14.6, 4.6), lens=34, fstop=2.4, focus=(-3.4, 13.6, 4.6))
    camkeys(c, [(1, (9.5, 13.2, 6.0), (-3.4, 14.6, 4.6), 34), (nf, (8.6, 13.4, 5.9), (-3.4, 14.6, 4.6), 35)])
    go_group("s26", ids)

# ---------------------------------------------------------------- 28: the mother gives him a croissant
def s28():
    BK.interior("bin"); ids = [28]; nf = nfr(ids); t = nf / FPS
    m = mere("mere", -6, 29.2, 0, expr="content")
    m.pose(0, armR=(30, 0)); m.pose(.6, armR=(82, -5)); m.pose(t, armR=(84, -5))
    BK.pastry("cro", "croissant", (0, -.4, -2.5), m.piv("armR"), .7)
    box("cnt2", (14, 3, 2.9), (-6, 25.6, 1.45), mat("cnt2m", hexc("#1d2b4f"), rough=.5), .06)
    box("cnt2t", (14.4, 3.4, .3), (-6, 25.6, 3.0), mat("bk_marble2", hexc("#f5f3ef"), rough=.15), .06)
    BK.pastry("cp1", "croissant", (-8, 25.2, 3.2), None, 1.0); BK.pastry("cp2", "pie", (-3.5, 25.0, 3.2), None, 1.0)
    indoor(-0.95, world=.3, sun=.2)
    hp = headpos(m)
    c = cam((hp.x - .6, hp.y - 9.5, hp.z - .3), (hp.x, hp.y, hp.z - 1.7), lens=34, fstop=2.2, focus=hp)
    camkeys(c, [(1, (hp.x - .6, hp.y - 9.5, hp.z - .3), (hp.x, hp.y, hp.z - 1.7), 34), (nf, (hp.x - .5, hp.y - 8.6, hp.z - .3), (hp.x, hp.y, hp.z - 1.7), 35)])
    go_group("s28", ids)

# ---------------------------------------------------------------- 29-31: Inès takes his hand -> counter bursts
def s29():
    BK.interior("bin"); ids = [29, 30, 31]; nf = nfr(ids); t = nf / FPS
    i_ = ines("ines", -7.4, 25.0, 180, expr="pop_shock", ctxt="90 ANS", carm="armR")
    om = oldman("vieux", -6.2, 28.4, 0, expr="smile", ctxt="00:00:03", carm="armR")
    i_.pose(0, armR=(40, 0)); i_.pose(.5, armR=(80, -20)); i_.pose(t, armR=(82, -20))
    om.pose(0, armR=(40, 0)); om.pose(.5, armR=(80, 20)); om.pose(t, armR=(82, 20))
    bl = sphere("burst", .5, (-6.8, 26.7, 4.0), mat("burstm", hexc("#fff3c0"), emit=hexc("#ffb43a"), estr=25), seg=16)
    f0 = int(nf * .7)
    bl.scale = (0.01,) * 3; bl.keyframe_insert("scale", frame=1); bl.keyframe_insert("scale", frame=f0)
    bl.scale = (1.6,) * 3; bl.keyframe_insert("scale", frame=f0 + 4); bl.scale = (1.0,) * 3; bl.keyframe_insert("scale", frame=nf)
    L = light("burstl", "POINT", (-6.8, 26.0, 4.2), 0, hexc("#ffb43a"), .5)
    key_light([(1, 0), (f0, 0), (f0 + 4, 6000), (nf, 3500)], L)
    indoor(-0.95, world=.3, sun=.2)
    c = cam((-17.5, 24.0, 5.0), (-6.8, 26.7, 4.0), lens=30, fstop=2.6, focus=(-6.8, 26.7, 4.2))
    camkeys(c, [(1, (-17.5, 24.0, 5.0), (-6.8, 26.7, 4.0), 30), (nf, (-16.3, 24.3, 4.9), (-6.8, 26.7, 4.0), 32)])
    go_group("s29", ids)

def s32(): wc("s32", [32, 33, 34], ["90 ANS"], GOLD, sleeve="#f2b632", floor="checker", roll=-30, cam_from=(4.4, -15.6, 3.8), cam_to=(3.7, -13.8, 3.4))

def s35(): face_shot("s35", [35, 36], lambda: (BK.interior("bin"), oldman("vieux", -6, 28, 0, expr="determined"), indoor(-0.95, world=.3, sun=.2))[1], d=4.4, lens=50)

# ---------------------------------------------------------------- 37: outside the bakery, old man and Inès (90 ANS)
def s37():
    ground(); walkway(-200, -8, 200, -8, 10); BK.storefront("shop", (0, 1, 0), 0, 24, scale=.72)
    ids = [37]; nf = nfr(ids); t = nf / FPS
    om = oldman("vieux", -3.2, -4.2, -25, expr="determined", ctxt="00:00:03")
    i_ = ines("ines", 2.6, -4.6, 25, expr="worried")
    om.pose(0, armL=(20, 0)); om.pose(.6, armL=(60, -20)); om.pose(t, armL=(62, -20))
    i_.pose(0, armR=(30, 0)); i_.pose(t, armR=(50, 10))
    env()
    c = cam((-.6, -21, 4.0), (-.2, -3.8, 3.4), lens=30, fstop=2.6, focus=(0, -4.4, 4.0))
    camkeys(c, [(1, (-.6, -21, 4.0), (-.2, -3.8, 3.4), 30), (nf, (-.4, -19.8, 4.0), (-.2, -3.8, 3.4), 31)])
    go_group("s37", ids)

# ---------------------------------------------------------------- 38-40: LE LENDEMAIN, the time police
def police_street():
    ground(); walkway(-200, -8, 200, -8, 10); road(-200, -20, 200, -20, 14)
    for i in range(5): RH.house(f"hp{i}", (-40 + i * 21, 6, 0), 0, 20, 11, 2, ("#f6e4bd", "#f8ead0", "#f3ddb3")[i % 3], seed=30 + i)
    car = box("pcar", (12, 5.6, 3.6), (-12, -19, 2.4), M("#f4f4f4", .3), .9)
    box("pcar_t", (6.5, 5.2, 2.4), (-12.5, -19, 5.2), M("#f4f4f4", .3), .6)
    box("pcar_s", (12.1, 5.7, .9), (-12, -19, 2.6), M("#1a3a8a", .35), .1)
    text("pcar_txt", "POLICE", (-11.5, -21.95, 2.45), 1.0, mat("ptxt", hexc("#ffffff"), rough=.4))
    for sx in (-1, 1): box(f"pcar_l{sx}", (1.0, 1.2, .5), (-12.5 + sx * .8, -19, 6.6), mat(f"siren{sx}", hexc("#ff2020" if sx < 0 else "#2050ff"), emit=hexc("#ff2020" if sx < 0 else "#2050ff"), estr=8), .1)
    red_roofs()

def s38():
    police_street(); ids = [38, 39, 40]; nf = nfr(ids); t = nf / FPS
    ps = [police("p0", 0, -5, 0, expr="determined"), police("p1", -3.6, -3.6, 10, expr="bored"), police("p2", 3.6, -3.6, -10, expr="determined")]
    for k, p in enumerate(ps): p.pose(0, armL=(10, -5), armR=(10, -5)); p.pose(t, armL=(12, -5), armR=(12, -5))
    env(sun_az=145)
    c = cam((.4, -21, 4.8), (0, -4.5, 5.0), lens=36, fstop=2.6, focus=(0, -5, 5))
    camkeys(c, [(1, (.4, -21, 4.8), (0, -4.5, 5.0), 36), (nf, (.3, -17.5, 4.9), (0, -4.5, 5.0), 38)])
    go_group("s38", ids)

def s41(): face_shot("s41", [41], lambda: (police_street(), police("p0", 0, -5, 0, expr="angry"), env(sun_az=145))[1], d=5.6, dx=.3, lens=50, push=.8)

# ---------------------------------------------------------------- 42-46: they empty the mother's arm at the bakery door
def s42():
    ground(); walkway(-200, -8, 200, -8, 10); BK.storefront("shop", (6, 2, 0), 0, 24, scale=.72)
    ids = [42, 43, 44, 45, 46]; nf = nfr(ids); t = nf / FPS
    m = mere("mere", 5.0, -3.2, -60, expr="scared", ctxt="00:10:59", ccol=RED)
    p = police("pol", .2, -5.0, -110 + 180, expr="determined")
    m.pose(0, armL=(40, 0)); m.pose(.4, armL=(75, 10)); m.pose(t, armL=(76, 10))
    p.pose(0, armR=(40, 0)); p.pose(.5, armR=(78, -10)); p.pose(t, armR=(80, -10))
    box("scan", (.7, .3, 1.2), (0, -.3, -2.7), M("#111111", .3), .08, parent=p.piv("armR"))
    i_ = ines("ines", -3.5, -9.5, 160, expr="worried", ctxt="90 ANS")
    sparks("sp", (3.6, -4.0, 4.6), (1.4, -4.6, 4.6), nf, count=8, col="#ff5a5a")
    box("bin", (2.6, 2.6, 3.4), (-6.5, -13, 2.0), M("#f2c21e", .45), .15)
    env()
    c = cam((-6.5, -17, 5.0), (2.4, -4, 4.2), lens=30, fstop=3.2, focus=(2.4, -4.5, 4.5))
    camkeys(c, [(1, (-6.5, -17, 5.0), (2.4, -4, 4.2), 30), (nf, (-5.6, -16, 5.0), (2.5, -4, 4.2), 31)])
    go_group("s42", ids)

def s47():
    ground(); walkway(-200, -8, 200, -8, 10); BK.storefront("shop", (6, 2, 0), 0, 24, scale=.72)
    ids = [47]; nf = nfr(ids); t = nf / FPS
    m = mere("mere", 5.0, -3.2, -20, expr="scared", ctxt="00:10:59", ccol=RED)
    m.pose(0, armL=(70, 10)); m.pose(t, armL=(74, 10))
    sparks("sp", (4.0, -5.0, 4.6), (1.0, -7.5, 5.0), nf, count=8, col="#ff5a5a", speed=1.0)
    env(); hp = headpos(m)
    c = cam((hp.x - 2.2, hp.y - 6.5, hp.z - .2), (hp.x - .4, hp.y, hp.z - .8), lens=40, fstop=2.2, focus=hp)
    camkeys(c, [(1, (hp.x - 2.2, hp.y - 6.5, hp.z - .2), (hp.x - .4, hp.y, hp.z - .8), 40), (nf, (hp.x - 2.0, hp.y - 6.0, hp.z - .2), (hp.x - .4, hp.y, hp.z - .8), 41)])
    go_group("s47", ids)

def s48(): wc("s48", [48, 49, 50], ["00:10:59", "00:10:58"], RED, sleeve="#f4f4f2", floor="#c9c9cc", roll=-30)

# ---------------------------------------------------------------- 51: Inès runs to the bank
def s51():
    street_scene(); ids = [51]; nf = nfr(ids); t = nf / FPS
    i_ = ines("ines", -9.5, 30, 180 + 180, expr="determined", ctxt="90 ANS")
    mo.walk(i_, 0.0, t, [(-9.5, 30, .35), (-9.5, 19, .35)])
    red_roofs(); env(sun_az=145)
    c = cam((-10.5, 8, 5.2), (-9.5, 26, 4.4), lens=34, fstop=2.6, focus=(-9.5, 24, 4.4))
    camkeys(c, [(1, (-10.5, 8, 5.2), (-9.5, 26, 4.4), 34), (nf, (-10.3, 3, 5.0), (-9.5, 21, 4.4), 34)], ease="LINEAR")
    go_group("s51", ids)

def s52():
    ground(); RB.bank(0, 8, 0); ids = [52]; nf = nfr(ids); t = nf / FPS
    i_ = ines("ines", 2, -16, 180, expr="determined"); mo.walk(i_, 0.0, t, [(2, -16, 0), (2, -11, 0)])
    env()
    c = cam((-3, -34, 3.0), (0, 4, 15), lens=26, fstop=5, focus=(0, -6, 10))
    camkeys(c, [(1, (-3, -34, 3.0), (0, 4, 15), 26), (nf, (-2.6, -32, 3.2), (0, 4, 15.2), 26)])
    go_group("s52", ids)

# ---------------------------------------------------------------- the vault of hourglasses
L_V = 150
def hourglass_obj(n, s=1.0, glass="#f4dca0", sand="#ff9a2a", frame="#6a3a1c"):
    G = mat("hg_glass" + glass, hexc(glass), rough=.08, coat=.6, emit=hexc("#ffcf80"), estr=.25)
    S_ = mat("hg_sand" + sand, hexc(sand), rough=.6, emit=hexc(sand), estr=1.6)
    F = mat("hg_frame" + frame, hexc(frame), rough=.4, metal=.3)
    parts = []
    def cone(r1, r2, d, z, m):
        bpy.ops.mesh.primitive_cone_add(vertices=14, radius1=r1 * s, radius2=r2 * s, depth=d * s, location=(0, 0, z * s))
        o = bpy.context.active_object; o.data.materials.append(m); parts.append(o)
    def disc(r, d, z, m):
        bpy.ops.mesh.primitive_cylinder_add(vertices=14, radius=r * s, depth=d * s, location=(0, 0, z * s))
        o = bpy.context.active_object; o.data.materials.append(m); parts.append(o)
    disc(.5, .1, .05, F); cone(.42, .06, .55, .38, G); cone(.06, .42, .55, .93, G); disc(.5, .1, 1.25, F)
    cone(.36, .05, .26, .23, S_); cone(.05, .2, .16, .86, S_)
    bpy.ops.object.select_all(action="DESELECT")
    for o in parts: o.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]; bpy.ops.object.join()
    o = bpy.context.active_object; o.name = n; return o

def vault(n="v", L=L_V, tiers=10, machine=True):
    fl = checker_mat("vck", .35, c1=(.55, .42, .3), c2=(.06, .04, .03), rough=.25)
    box(n + "_floor", (16, L + 40, .2), (0, L / 2, -.1), fl, 0)
    WD = mat("vwood", hexc("#3a2210"), rough=.5); BK_ = mat("vback", hexc("#1e1208"), rough=.7)
    box(n + "_ceil", (16, L + 40, .4), (0, L / 2, 18.5), mat("vceil", hexc("#140c06"), rough=.8), 0)
    base = hourglass_obj(n + "_hg", 1.05)
    for sx in (-1, 1):
        box(f"{n}_back{sx}", (.4, L + 40, 19), (sx * 6.9, L / 2, 9.5), BK_, 0)
        for k in range(tiers):
            z = .2 + k * 1.75
            box(f"{n}_sh{sx}_{k}", (1.6, L + 40, .14), (sx * 6.0, L / 2, z), WD, .02)
            o = base.copy(); bpy.context.scene.collection.objects.link(o); o.location = (sx * 5.95, -18, z + .07)
            md = o.modifiers.new("arr", "ARRAY"); md.count = int((L + 36) / 1.2); md.use_relative_offset = False
            md.use_constant_offset = True; md.constant_offset_displace = (0, 1.2, 0)
            box(f"{n}_rail{sx}_{k}", (.12, L + 40, .12), (sx * 5.2, L / 2, z + .9), mat("vgoldr", hexc("#b8862e"), rough=.3, metal=1), 0)
    base.hide_render = True; base.hide_viewport = True
    LB = mat("vbulb", hexc("#ffe2a8"), emit=hexc("#ffc870"), estr=10)
    for k in range(int((L + 30) / 7)):
        y = -12 + k * 7
        sphere(f"{n}_lb{k}", .35, (0, y, 17.6), LB, seg=10)
        cyl(f"{n}_lw{k}", .04, .8, (0, y, 18.1), mat("vwire", hexc("#111111")), 6)
    for k in range(9): light(f"{n}_pl{k}", "POINT", (0, -6 + k * (L / 8), 15.5), 2600, hexc("#ffcf8a"), 1.0)
    if machine: build_machine(n + "_m", (0, L - 2, 0))

def build_machine(n, loc, lever_keys=None):
    x, y, z = loc
    D = mat("mch", hexc("#16161a"), rough=.35, metal=.6); GD = mat("mgold", hexc("#c9952e"), rough=.3, metal=1)
    box(n + "_body", (7, 4, 8.5), (x, y, 4.25), D, .4)
    box(n + "_top", (5, 3.4, 2.2), (x, y, 9.5), D, .4)
    cyl(n + "_pipe", .7, 9, (x, y, 15), GD, 16)
    CY = mat("mcy", hexc("#7ff4ff"), emit=hexc("#30e8ff"), estr=9)
    for k in range(7): sphere(f"{n}_d{k}", .22, (x - 2.4 + k * .8, y - 2.05, 6.6), CY, seg=10)
    for k, dx in enumerate((-2, 0, 2)):
        cyl(f"{n}_dial{k}", .75, .2, (x + dx, y - 2.05, 4.6), GD, 24, rot=(90, 0, 0))
        cyl(f"{n}_dialf{k}", .62, .22, (x + dx, y - 2.07, 4.6), mat("mdial", hexc("#f2e8d0"), rough=.4), 24, rot=(90, 0, 0))
    plate = box(n + "_plate", (2.2, .2, 1.4), (x, y - 2.1, 2.6), mat("mplate", hexc("#0d2024"), emit=hexc("#30e8ff"), estr=2.5), .1)
    pv = core.empty(n + "_lpiv", (x + 3.8, y - .5, 5.0))
    box(n + "_lev", (.3, .3, 3.2), (0, 0, 1.6), GD, .1, parent=pv)
    sphere(n + "_knob", .45, (0, 0, 3.3), mat("mknob", hexc("#d0141e"), rough=.25), parent=pv)
    box(n + "_lbase", (.8, .8, 1.0), (x + 3.8, y - .5, 4.6), D, .1)
    if lever_keys:
        for f, a in lever_keys: pv.rotation_euler = (math.radians(a), 0, 0); pv.keyframe_insert("rotation_euler", frame=f)
    else: pv.rotation_euler = (math.radians(-25), 0, 0)
    return plate, pv

def s53():
    vault(); ids = [53]; nf = nfr(ids); t = nf / FPS
    i_ = ines("ines", -1.2, 6, 180, expr="determined"); mo.walk(i_, 0.0, t, [(-1.2, 6, 0), (-1.2, 12, 0)])
    indoor(-0.4, world=.05)
    c = cam((-2.6, -6, 6.8), (0, L_V, 4.5), lens=26, fstop=4, focus=(-1.2, 8, 4))
    camkeys(c, [(1, (-2.6, -6, 6.8), (0, L_V, 4.5), 26), (nf, (-2.4, -1, 6.6), (0, L_V, 4.5), 26)], ease="LINEAR")
    go_group("s53", ids)

def s54():
    vault(); ids = [54, 55, 56, 57, 58]; nf = nfr(ids)
    i_ = ines("ines", -.6, 112, 180, expr="determined")
    indoor(-0.4, world=.05)
    c = cam((0, 10, 5.5), (0, L_V, 5.0), lens=24, fstop=5, focus=(0, 80, 5))
    camkeys(c, [(1, (0, 10, 5.5), (0, L_V, 5.0), 24), (nf, (0, 55, 5.2), (0, L_V, 5.0), 24)], ease="LINEAR")
    go_group("s54", ids)

def s59():
    ids = [59]; nf = nfr(ids)
    vault(machine=False)
    for k, (nm, x) in enumerate((("INÈS M.", -1.4), ("NADIA M.", 1.4))):
        h = hourglass_obj(f"big{k}", 2.2); h.location = (x, 20, 2.2)
        box(f"lab{k}", (2.3, .1, .8), (x, 18.7, 2.6), mat("labm", hexc("#f4efe2"), rough=.6), .04)
        text(f"labt{k}", nm, (x, 18.62, 2.43), .42, mat("labt", hexc("#2a1a0c"), rough=.5))
    box("shelf_big", (6.5, 3.2, .3), (0, 20, 2.05), mat("vwood", hexc("#3a2210"), rough=.5), .03)
    indoor(-0.3, world=.05); light("key59", "AREA", (0, 12, 8), 900, hexc("#ffd59a"), 6)
    c = cam((-.6, 7.5, 4.4), (0, 20, 3.8), lens=30, fstop=2.4, focus=(0, 18.7, 3.2))
    camkeys(c, [(1, (-.6, 7.5, 4.4), (0, 20, 3.8), 30), (nf, (-.3, 9.0, 4.3), (0, 20, 3.7), 31)])
    go_group("s59", ids)

def s60():
    vault(); ids = [60]; nf = nfr(ids)
    indoor(-0.4, world=.05); light("key60", "AREA", (0, L_V - 12, 9), 700, hexc("#a8f0ff"), 5)
    c = cam((1.2, L_V - 26, 6.5), (0, L_V - 2, 6.5), lens=30, fstop=3.2, focus=(0, L_V - 4, 6))
    camkeys(c, [(1, (1.2, L_V - 26, 6.5), (0, L_V - 2, 6.5), 30), (nf, (.8, L_V - 22.5, 6.5), (0, L_V - 2, 6.5), 31)])
    go_group("s60", ids)

def s61():
    vault(); ids = [61, 62]; nf = nfr(ids)
    GR = mat("grain", hexc("#fff0c0"), emit=hexc("#ffc060"), estr=18); rnd = _rnd.Random(5)
    for k in range(70):
        sx = rnd.choice((-1, 1)); y0 = rnd.uniform(5, L_V - 10); z0 = .3 + rnd.randint(0, 9) * 1.75 + .9
        s_ = sphere(f"gr{k}", .09, (sx * 5.6, y0, z0), GR, seg=8); ph = rnd.random()
        for f in range(1, nf + 1, 2):
            u = ((f / nf) * 1.3 + ph) % 1.0
            s_.location = (sx * 5.6 * (1 - u), y0 + u * (L_V - 2 - y0) * .6, z0 + (15 - z0) * u ** 1.5); s_.keyframe_insert("location", frame=f)
    indoor(-0.4, world=.05)
    c = cam((-3.5, 6, 3.0), (2, 60, 9), lens=22, fstop=5, focus=(0, 30, 6))
    camkeys(c, [(1, (-3.5, 6, 3.0), (2, 60, 9), 22), (nf, (-2.0, 16, 3.6), (1, 70, 10), 22)])
    go_group("s61", ids)

# ---------------------------------------------------------------- giant hourglass of Valcourt
def giant_room(top_keys=None, bot_keys=None):
    fl = checker_mat("gck", .2, c1=(.55, .42, .3), c2=(.06, .04, .03), rough=.25)
    box("g_floor", (90, 90, .2), (0, 0, -.1), fl, 0)
    for sx in (-1, 1): box(f"g_wall{sx}", (.5, 90, 50), (sx * 30, 0, 25), mat("gw", hexc("#1e1208"), rough=.7), 0)
    box("g_back", (90, .5, 50), (0, 30, 25), mat("gw", hexc("#1e1208"), rough=.7), 0)
    box("g_ceil", (90, 90, .5), (0, 0, 44), mat("gc", hexc("#140c06"), rough=.8), 0)
    hg = hourglass_obj("giant_frame", 18, sand="#ffa830"); hg.location = (0, 10, 0)
    # animated sand inside (top cone empties, bottom fill)
    S_ = mat("gsand", hexc("#ffa830"), rough=.6, emit=hexc("#ff9a2a"), estr=2.2)
    bpy.ops.mesh.primitive_cone_add(vertices=32, radius1=6.6, radius2=.9, depth=5.0, location=(0, 10, 2.7)); bot = bpy.context.active_object; bot.data.materials.append(S_)
    if bot_keys:
        for f, sz in bot_keys: bot.scale = (sz, sz, sz); bot.keyframe_insert("scale", frame=f)
    box("g_plinth", (24, 24, 1.2), (0, 10, -.4), mat("gpl", hexc("#2a1a0c"), rough=.4), .2)
    pl = box("g_plate", (13, .4, 2.6), (0, -2.4, 1.6), mat("gplate", hexc("#120a05"), rough=.3), .1)
    text("g_txt", "VALCOURT", (0, -2.65, 1.0), 1.7, mat("gtxt", hexc("#f0b340"), rough=.25, metal=1, emit=hexc("#d89a30"), estr=1.5), extrude=.08)
    light("g_tl", "AREA", (0, -8, 4), 700, hexc("#ffd59a"), 4)
    for k in range(6): light(f"g_l{k}", "POINT", (-18 + (k % 3) * 18, -6 + (k // 3) * 22, 30), 9000, hexc("#ffcf8a"), 2)
    light("g_in", "POINT", (0, 10, 10), 4000, hexc("#ffb050"), 3)
    return bot

def s63():
    giant_room(); ids = [63]; nf = nfr(ids)
    indoor(-0.3, world=.05)
    c = cam((-4, -44, 6), (0, 10, 12), lens=26, fstop=6, focus=(0, 8, 12))
    camkeys(c, [(1, (-4, -44, 6), (0, 10, 12), 26), (nf, (-3, -38, 7), (0, 10, 12.5), 27)])
    go_group("s63", ids)

def s64():
    giant_room(); ids = [64]; nf = nfr(ids)
    indoor(-0.3, world=.05)
    c = cam((-5, -9, 1.8), (-1, -2.6, 1.2), lens=40, fstop=2.2, focus=(-1, -2.6, 1.2))
    camkeys(c, [(1, (-5, -9, 1.8), (-1.5, -2.6, 1.2), 40), (nf, (2.5, -9, 1.8), (1.5, -2.6, 1.2), 40)], ease="LINEAR")
    go_group("s64", ids)

def s74():
    ids = [74]; nf = nfr(ids)
    bot = giant_room(bot_keys=[(1, 1.0), (8, .98), (int(nf * .7), .15), (nf, .05)])
    GR = mat("grain2", hexc("#fff0c0"), emit=hexc("#ffc060"), estr=16); rnd = _rnd.Random(9)
    for k in range(90):
        a = rnd.uniform(0, 2 * math.pi); r = rnd.uniform(4, 22); zz = rnd.uniform(4, 30); ph = rnd.uniform(0, .4)
        s_ = sphere(f"fly{k}", .16, (0, 10, 2), GR, seg=8)
        for f in range(1, nf + 1, 2):
            u = max(0.0, min(1.0, (f / nf - ph) * 1.8))
            s_.location = (math.cos(a) * r * u, 10 + math.sin(a) * r * u, 2 + zz * u); s_.keyframe_insert("location", frame=f)
    indoor(-0.3, world=.05)
    c = cam((-3, -34, 9), (0, 10, 12), lens=26, fstop=6, focus=(0, 8, 12))
    camkeys(c, [(1, (-3, -34, 9), (0, 10, 12), 26), (nf, (-1.5, -29, 9.5), (0, 10, 12.5), 27)])
    go_group("s74", ids)

# ---------------------------------------------------------------- Valcourt catches Inès at the machine
def s65():
    vault(); ids = [65, 66]; nf = nfr(ids); t = nf / FPS
    y = L_V - 8
    v = valcourt("val", -2.8, y, -30, expr="angry")
    i_ = ines("ines", 2.0, y - 1.6, 30, expr="scared", carm="armR")
    v.pose(0, armR=(40, 0)); v.pose(.3, armR=(85, 30)); v.pose(t, armR=(86, 30))
    indoor(-0.35, world=.05); light("k65", "AREA", (0, y - 10, 9), 1200, hexc("#ffd59a"), 5)
    c = cam((-.4, y - 10.5, 5.0), (0, y, 4.3), lens=30, fstop=2.8, focus=(0, y - .5, 4.6))
    camkeys(c, [(1, (-.4, y - 10.5, 5.0), (0, y, 4.3), 30), (nf, (-.3, y - 9.6, 5.0), (0, y, 4.3), 31)])
    go_group("s65", ids)

def s67(): face_shot("s67", [67, 68], lambda: (vault(), valcourt("val", 0, L_V - 10, 0, expr="determined"), indoor(-0.35, world=.05),
                                                light("k67", "AREA", (1, L_V - 16, 8), 900, hexc("#ffd59a"), 4))[1], d=4.6, lens=50, push=.9)

def s69(): wc("s69", [69], ["90 ANS"], GOLD, sleeve="#f2b632", floor="dark", roll=-50, expo=-0.6, light_k=.5)

def s70():
    ids = [70, 71]; nf = nfr(ids); f1 = dur(70)
    plate, pv = build_machine("m", (0, 0, 0))
    m = plate.active_material; em = next(x for x in m.node_tree.nodes if x.type == "EMISSION" or x.type == "BSDF_PRINCIPLED")
    box("wall", (40, 1, 30), (0, 3, 10), mat("vback", hexc("#1e1208"), rough=.7), 0)
    sk = mat("sl_ines", hexc("#f2b632"), rough=.55)
    box("arm", (2.0, 10, 2.0), (0, -7.2, 2.7), sk, .3); box("hand", (1.9, 2.2, 1.6), (0, -2.7, 2.7), mat("skin1", hexc("#e9b98f"), rough=.45), .3)
    box("band", (2.4, 2.4, 2.4), (0, -4.4, 2.7), mat("bandm", hexc("#1b2a30"), rough=0.3, metal=0.4), .2)
    Lg = light("plL", "POINT", (0, -3.2, 2.8), 0, hexc("#40ff70"), .4)
    key_light([(1, 900), (f1, 1400)], Lg)
    Lg.data.color = hexc("#40ff70"); Lg.data.keyframe_insert("color", frame=f1)
    Lg.data.color = hexc("#ffa020"); Lg.data.keyframe_insert("color", frame=f1 + 1)
    gl = sphere("plglow", .9, (0, -2.4, 2.6), mat("glG", hexc("#40ff70"), emit=hexc("#40ff70"), estr=10), scale=(1.4, .2, .9))
    go_ = sphere("plglow2", .9, (0, -2.4, 2.6), mat("glO", hexc("#ffa020"), emit=hexc("#ffa020"), estr=12), scale=(1.4, .2, .9))
    vis(gl, (1, f1)); vis(go_, (f1 + 1, nf))
    indoor(-0.2, world=.05); light("k70", "AREA", (4, -9, 7), 1500, hexc("#ffd59a"), 5)
    c = cam((4.2, -9.5, 4.6), (0, -3.5, 2.8), lens=32, fstop=2.2, focus=(0, -3.4, 2.7))
    camkeys(c, [(1, (4.2, -9.5, 4.6), (0, -3.5, 2.8), 32), (nf, (3.6, -8.6, 4.4), (0, -3.5, 2.8), 34)])
    go_group("s70", ids)

def s72():
    ids = [72, 73]; nf = nfr(ids)
    plate, pv = build_machine("m", (0, 0, 0), lever_keys=[(1, -30), (10, -30), (22, 60), (nf, 62)])
    box("wall", (40, 1, 30), (0, 3, 10), mat("vback", hexc("#1e1208"), rough=.7), 0)
    sk = mat("sl_ines", hexc("#f2b632"), rough=.55)
    hand = box("hand", (1.4, 1.4, 1.4), (0, -.2, 3.3), mat("skin1", hexc("#e9b98f"), rough=.45), .3, parent=pv)
    box("arml", (1.6, 1.6, 6), (0, -.2, 6.6), sk, .3, parent=pv)
    light("k72", "AREA", (6, -9, 9), 2500, hexc("#ffd59a"), 5); light("k72c", "POINT", (1, -4, 4.6), 900, hexc("#30e8ff"), .5)
    indoor(-0.2, world=.05)
    c = cam((11, -10, 7.0), (2.8, -1, 6.0), lens=30, fstop=2.6, focus=(3.8, -.5, 6))
    camkeys(c, [(1, (11, -10, 7.0), (2.8, -1, 6.0), 30), (nf, (10.2, -9.2, 6.6), (2.8, -1, 5.8), 31)])
    go_group("s72", ids)

# ---------------------------------------------------------------- the whole town lights up again
def crowd_street(n=6, seed=0):
    ground(); walkway(-200, -8, 200, -8, 12)
    for i in range(5): RH.house(f"hc{i}", (-40 + i * 21, 8, 0), 0, 20, 11, 2, ("#f6e4bd", "#f8ead0", "#f3ddb3")[i % 3], seed=50 + i)
    T.street_lamp("lampc", (6, -2.5, .35), 0); red_roofs()

def s75():
    crowd_street(); ids = [75, 76, 77]; nf = nfr(ids)
    P = [("bestie", "#f4f4f2", "#1d1d22", "#151212", -4.2, -6.6, 15), ("crush", "#5a3ad0", "#2f4f9a", "#b8562a", 0.2, -7.4, 0),
         ("dad", "#c8302a", "#2a2a30", "#3a2a1a", 4.4, -6.0, -15), ("mom", "#2a9d8f", "#2f4f9a", "#151515", -7.6, -3.0, 20),
         ("host", "#2fae5a", "#2f4f9a", "#c88a3a", 7.6, -3.0, -20)]
    for k, (r, tp, bt, hr, x, y, rot) in enumerate(P):
        ch = crowd_member(f"c{k}", r, x * .62, y, rot, tp, bt, hr, expr=("joy", "toothy", "grin")[k % 3], ctxt="%02d ANS" % (20 + k * 7))
        cheer(ch, nf, ph=k * 1.3)
    env()
    c = cam((-1.2, -25, 5.2), (0, -5, 4.6), lens=30, fstop=3.2, focus=(0, -7, 5))
    camkeys(c, [(1, (-1.2, -25, 5.2), (0, -5, 4.6), 30), (nf, (-.8, -23.4, 5.2), (0, -5, 4.7), 31)])
    go_group("s75", ids)

def s78(): wc("s78", [78, 79], ["30 ANS"], GOLD, sleeve="#f4f4f2", floor="#e8d9c4", roll=-40)

def s80():
    crowd_street(); ids = [80, 81]; nf = nfr(ids)
    P = [("dad", "#2fae5a", "#2f4f9a", "#c88a3a", -2.4, -6.4, 10), ("crush", "#e0266a", "#2f4f9a", "#3a2a1a", 1.6, -6.6, -10),
         ("bestie", "#f2b632", "#2a3a6a", "#151212", -5.8, -3.4, 15), ("mom", "#5a3ad0", "#2a2a30", "#151515", 5.2, -3.6, -15)]
    for k, (r, tp, bt, hr, x, y, rot) in enumerate(P):
        ch = crowd_member(f"c{k}", r, x, y, rot, tp, bt, hr, expr=("toothy", "joy")[k % 2], ctxt="%02d ANS" % (40 + k * 9))
        cheer(ch, nf, ph=k * .9)
    box("crate", (2.4, 2.4, 2.4), (3.6, -12, 1.2), M("#f2c21e", .45), .12)
    env()
    c = cam((-.4, -17.5, 7.2), (0, -5, 5.6), lens=32, fstop=2.8, focus=(0, -6.5, 5.5))
    camkeys(c, [(1, (-.4, -17.5, 7.2), (0, -5, 5.6), 32), (nf, (-.2, -16.6, 7.0), (0, -5, 5.6), 33)])
    go_group("s80", ids)

def s82(): face_shot("s82", [82], lambda: (vault(), valcourt("val", 0, L_V - 10, 0, expr="worried", ctxt="00:03:59", ccol=RED), indoor(-0.35, world=.05),
                                            light("k82", "AREA", (1, L_V - 16, 8), 900, hexc("#ffd59a"), 4))[1], d=4.4, lens=50, push=.5)

def s83(): wc("s83", [83, 84, 85], ["00:03:59", "00:03:58"], RED, sleeve="#3a1f4a", cuff="#f2f2f2", floor="checker", roll=-28)

def s86(): face_shot("s86", [86], lambda: (crowd_street(), valcourt("val", 0, -5, 0, expr="worried", ctxt="00:03:58", ccol=RED), env())[1], d=4.6, lens=46, push=.6)

# ---------------------------------------------------------------- AUJOURD'HUI: Valcourt does the washing-up
def sink(x, y):
    box("sink", (5, 3.4, 3.2), (x, y, 1.6), mat("sinkm", hexc("#d8dade"), rough=.25, metal=.6), .1)
    box("water", (4.4, 2.8, .2), (x, y, 3.05), mat("water", hexc("#9fc4d6"), rough=.05), .05)
    for k in range(9):
        cyl(f"plate{k}", .55, .08, (x - 1.6 + (k % 5) * .8, y - .5 + (k // 5) * .9, 3.15 + (k % 2) * .05), mat("platem", hexc("#f4f4f2"), rough=.3), 20, rot=(0, 15 * (k % 3 - 1), 0))
    for k in range(6): cyl(f"stack{k}", .62, .1, (x + 3.6, y, 3.25 + k * .14), mat("platem", hexc("#f4f4f2"), rough=.3), 20)
    box("sink_side", (2, 3, 3.2), (x + 3.6, y, 1.6), mat("sinkm", hexc("#d8dade"), rough=.25, metal=.6), .1)

def s87():
    BK.interior("bin"); ids = [87, 88]; nf = nfr(ids); t = nf / FPS
    sink(-12, 24.6)
    v = valcourt("val", -12, 27.8, 0, expr="sad", ctxt="00:03:30", ccol=RED, top="#f4f4f2")
    for f in range(0, nf + 1, 6):
        tt = f / FPS; v.pose(tt, armL=(55 + 8 * math.sin(tt * 8), 5), armR=(55 + 8 * math.cos(tt * 8), -5))
    indoor(-0.95, world=.3, sun=.2)
    c = cam((-9.0, 15.5, 8.2), (-12, 26.5, 4.0), lens=30, fstop=2.6, focus=(-12, 26, 4))
    camkeys(c, [(1, (-9.0, 15.5, 8.2), (-12, 26.5, 4.0), 30), (nf, (-9.4, 16.6, 8.0), (-12, 26.5, 4.0), 31)])
    go_group("s87", ids)

def s89():
    BK.interior("bin"); ids = [89]; nf = nfr(ids); t = nf / FPS
    sink(-12, 30.6)
    v = valcourt("val", -12.5, 27.0, 120, expr="relief", ctxt="00:03:30", ccol=RED, top="#f4f4f2", carm="armL")
    m = mere("mere", -7.4, 25.4, -70, expr="smile")
    m.pose(0, armL=(40, 0)); m.pose(.4, armL=(80, 0)); m.pose(t, armL=(82, 0))
    v.pose(0, armL=(40, 0)); v.pose(.4, armL=(78, 0)); v.pose(t, armL=(80, 0))
    sparks("sp89", (-8.8, 25.6, 4.4), (-11.6, 26.2, 4.4), nf, count=7)
    indoor(-0.95, world=.3, sun=.2)
    c = cam((-6.0, 17.5, 6.4), (-10, 26.4, 4.6), lens=32, fstop=2.6, focus=(-10, 26, 4.5))
    camkeys(c, [(1, (-6.0, 17.5, 6.4), (-10, 26.4, 4.6), 32), (nf, (-6.4, 18.6, 6.2), (-10, 26.4, 4.6), 33)])
    go_group("s89", ids)

# ---------------------------------------------------------------- CE MATIN: the old man, new suit, bank key, 1000 ANS
def key_on_chest(ch, s=1.0):
    bpy.context.view_layer.update(); hp = ch.head.matrix_world.translation
    G = mat("keyg", hexc("#d8a23a"), rough=.22, metal=1)
    x, y, z = hp.x, hp.y - .75, hp.z - 1.85
    bpy.ops.mesh.primitive_torus_add(major_radius=.32 * s, minor_radius=.07 * s, location=(x, y, z), rotation=(math.radians(90), 0, 0))
    o = bpy.context.active_object; o.data.materials.append(G)
    box("keysh", (.1 * s, .1 * s, .75 * s), (x, y, z - .55 * s), G, .03); box("keyb", (.28 * s, .1 * s, .1 * s), (x + .12, y, z - .82 * s), G, .02)
    box("keyb2", (.2 * s, .1 * s, .1 * s), (x + .08, y, z - .66 * s), G, .02)
    bpy.ops.mesh.primitive_torus_add(major_radius=.62, minor_radius=.05, location=(hp.x, hp.y, hp.z - .72))
    o = bpy.context.active_object; o.data.materials.append(G)
    box("tie", (.2, .05, 1.0), (hp.x, hp.y - .72, hp.z - 1.3), mat("tie", hexc("#c8141e"), rough=.4), .03)

def rich_oldman(n, x, y, rot, expr="laugh_smug", z=0.0):
    ch = oldman(n, x, y, rot, suit="#18181c", pants="#18181c", ctxt="1000 ANS", ccol=GOLD, expr=expr, z=z)
    key_on_chest(ch); return ch

def s90():
    ground(); RB.bank(0, 8, 0); ids = [90]; nf = nfr(ids)
    om = rich_oldman("vieux", 0, -1.0, 0, expr="smug", z=4.0)
    env()
    c = cam((-.8, -22, 7.6), (0, -1, 7.8), lens=32, fstop=3.5, focus=(0, -1, 8))
    camkeys(c, [(1, (-.8, -22, 7.6), (0, -1, 7.8), 32), (nf, (-.6, -19, 7.8), (0, -1, 7.9), 34)])
    go_group("s90", ids)

def suit_close(name, ids, z_from, z_to, d=3.4, lens=46):
    ground(); RB.bank(0, 8, 0); nf = nfr(ids)
    om = rich_oldman("vieux", 0, -1.0, 0, z=4.0); env(); hp = headpos(om)
    l0 = (hp.x + .3, hp.y - d, hp.z + z_from); l1 = (hp.x + .25, hp.y - d + .3, hp.z + z_to)
    c = cam(l0, (hp.x, hp.y, hp.z + z_from), lens=lens, fstop=2.0, focus=(hp.x, hp.y - .7, hp.z + z_from))
    camkeys(c, [(1, l0, (hp.x, hp.y, hp.z + z_from), lens), (nf, l1, (hp.x, hp.y, hp.z + z_to), lens)])
    go_group(name, ids)

def s91(): suit_close("s91", [91, 92], -3.0, -1.6)
def s93(): suit_close("s93", [93, 94, 95], -2.25, -2.05, d=3.0, lens=46)
def s96(): wc("s96", [96], ["1000 ANS"], GOLD, sleeve="#18181c", cuff="#f2f2f2", floor="grass", roll=-55)
def s97(): face_shot("s97", [97, 98, 99], lambda: (ground(), RB.bank(0, 8, 0), rich_oldman("vieux", 0, -1.0, 0, expr="laugh_smug", z=4.0), env())[2],
                     d=4.4, lens=46, push=.7, dz=-.3)

SH3 = {k: v for k, v in globals().items() if k[0] == "s" and k[1:].isdigit() and callable(v)}
if __name__ == "__main__":
    for k in (sorted(SH3, key=lambda s: int(s[1:])) if A.SEL == "all" else A.SEL.split(",")):
        core.reset(); A._CTR.clear(); SH3[k]()
