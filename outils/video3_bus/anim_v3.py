"""Vidéo 3 « Le bus des compliments » : plans. usage: runb.py anim_v3.py <v0,v1|all> [samples]
Le découpage (cuts) est calculé à partir des durées réelles de la narration (v3/timing.json) ; sans narration, estimation par nombre de mots."""
import sys, shutil, glob, json
sys.path.insert(0, "/tmp/claude-0/s/047975074569/scratchpad/r2bl")
from v3kit import *
from anim3 import checker_mat, headpos, indoor, key_light, cheer
_rnd = random
V3D = "/tmp/claude-0/s/047975074569/scratchpad/v3"

from v3cuts import SHOTS, TAIL, timing, make_cuts
CUTS = make_cuts(); IDX = {n: i for i, (n, _, _) in enumerate(SHOTS)}
def nf_of(name): i = IDX[name]; return CUTS[i + 1] - CUTS[i]

def gov(name, c_unused=None):
    nf = nf_of(name); go("v3_" + name, nf); return nf

def shot(name, l0, t0, l1, t1, lens=32, fstop=2.8, focus=None, ease="EASE_IN_OUT", lens1=None):
    nf = nf_of(name); c = cam(l0, t0, lens=lens, fstop=fstop, focus=focus or t0)
    camkeys(c, [(1, l0, t0, lens), (nf, l1, t1, lens1 or lens)], ease=ease); go("v3_" + name, nf)

def face(name, ch, rot, d=5.0, side=.5, dz=.05, lens=46, push=.7, dzt=-.4):
    """Camera in front of a character whose body yaw is `rot` (0 faces -Y, 90 faces +X)."""
    hp = headpos(ch); r = math.radians(rot); fx, fy = math.sin(r), -math.cos(r); sx, sy = math.cos(r), math.sin(r)
    l0 = (hp.x + fx * d + sx * side, hp.y + fy * d + sy * side, hp.z + dz)
    l1 = (hp.x + fx * (d - push) + sx * side * .8, hp.y + fy * (d - push) + sy * side * .8, hp.z + dz)
    t = (hp.x, hp.y, hp.z + dzt); shot(name, l0, t, l1, t, lens=lens, fstop=2.0, focus=tuple(hp))

def person(n, x, y, rot, seed, expr="content", z=0.0):
    rng = _rnd.Random(seed); role = rng.choice(["dad", "mom", "bestie", "crush", "host", "grandpa", "grandma"])
    top = rng.choice(["#d84a3a", "#3a8a4a", "#e8a23a", "#5a4ab0", "#2a8ab0", "#b04a8a", "#8a6a3a", "#f2f0e8"])
    return actor(n, role, x, y, rot, top=top, bot=rng.choice(["#2f3a5a", "#3a3a3a", "#5a4a3a"]), expr=expr, counter=False, z=z,
                 hide=("gm_needle", "gm_knit", "gm_yarn", "mayor_sash", "mayor_gold", "mayor_steel", "mayor_hat"))

def crowd(n, x0, x1, y0, y1, rot, k, seed, expr="content", nf=0, cheer_=False):
    rng = _rnd.Random(seed); out = []
    for i in range(k):
        x = x0 + (x1 - x0) * ((i % 6) + rng.uniform(-.3, .3)) / 5; y = y0 + (y1 - y0) * ((i // 6) + rng.uniform(-.2, .2)) / max(1, (k - 1) // 6)
        p = person(f"{n}{i}", x, y, rot + rng.uniform(-12, 12), seed * 31 + i, expr=expr if isinstance(expr, str) else rng.choice(expr))
        if cheer_ and nf: cheer(p, nf, ph=i)
        out.append(p)
    return out

def night(expo=-1.1, world=.06):
    indoor(expo, world=world, sun=.0)

def driver_seat():
    box("dseat", (2.4, 2.2, .5), (-2.2, 17.2, 2.0), mat("dsk", hexc("#1a1a1e"), rough=.6), .15)
    box("dback", (.4, 2.4, 3.0), (-3.4, 17.2, 3.4), mat("dsk", hexc("#1a1a1e"), rough=.6), .15)
    cyl("wheel", 1.0, .2, (-2.2, 19.0, 4.4), mat("dwh", hexc("#141414"), rough=.4), 24, rot=(60, 0, 0))

def tongs(ch):
    """Bare feet + flip-flops on a character (static shots)."""
    bpy.context.view_layer.update(); skin = mat("sk_tg", hexc("#e8b98f"), rough=.5)
    for o in list(ch.coll.all_objects):
        if o.type == "MESH" and any(sl.material and "shoe" in sl.material.name.lower() for sl in o.material_slots):
            for sl in o.material_slots: sl.material = skin
            bb = [o.matrix_world @ Vector(c) for c in o.bound_box]; cx = sum(v.x for v in bb) / 8; cy = sum(v.y for v in bb) / 8; mz = min(v.z for v in bb)
            box(o.name + "_tong", (max(v.x for v in bb) - min(v.x for v in bb) + .25, max(v.y for v in bb) - min(v.y for v in bb) + .35, .14), (cx, cy, mz + .02), mat("tong", hexc("#2a9ae0"), rough=.4), .04)
            box(o.name + "_strap", (.08, .5, .3), (cx, cy - .1, mz + .25), mat("tong", hexc("#2a9ae0"), rough=.4), .02)
from mathutils import Vector

# ================================================================== 0-1  la ville, le bus
def v0():
    town3(14); nf = nf_of("v0"); b, _ = bus("bus", -18, 0, 90)
    b.location.y = -30; b.keyframe_insert("location", frame=1); b.location.y = 20; b.keyframe_insert("location", frame=nf)
    env(); shot("v0", (-60, -70, 70), (-18, 10, 0), (-52, -58, 62), (-18, 18, 0), lens=30, fstop=11)

def v1():
    town3(8); nf = nf_of("v1"); b, dp = bus("bus", -18, 6, 90)
    for f, a in ((1, 0), (int(nf * .35), 0), (int(nf * .6), -100), (nf, -100)): dp.rotation_euler.z = math.radians(a); dp.keyframe_insert("rotation_euler", frame=f)
    p = person("pax", -10, 18, 180, 3, expr="smile"); mo.walk(p, 0, nf / FPS, [(-10, 18, 0), (-12.5, 16.2, 0)])
    env(); shot("v1", (-2, -12, 6), (-15, 12, 4), (-3, -9, 5.6), (-15, 14, 4), lens=30)

# ================================================================== 2-5  la machine
def interior(rosa_expr="content", borne_state="idle", cam_=False, lights=True):
    bus_interior(); driver_seat(); r = rosa("rosa", -2.2, 17.0, 90, expr=rosa_expr, z=.9)
    r.pose(0, armL=(70, 0), armR=(70, 0)); bn = borne("borne", .2, 17.8, 0, 0, borne_state, cam=cam_)
    if lights: indoor(-0.3, world=.6)
    return r, bn

def v2():
    r, _ = interior("smile"); p = person("pax", 2.0, 15.6, -90, 3, expr="smile"); nf = nf_of("v2"); t = nf / FPS
    p.pose(0, armR=(20, 0)); p.pose(t * .4, armR=(70, -20)); p.pose(t, armR=(40, -10))
    shot("v2", (.8, 6.5, 6.2), (-.4, 16.5, 4.6), (.7, 8.2, 6.0), (-.4, 16.5, 4.6), lens=28)

def v3():
    interior("smile", "green"); shot("v3", (.2, 13.8, 3.9), (.2, 17.5, 3.6), (.2, 14.6, 3.8), (.2, 17.5, 3.6), lens=40, fstop=2.4)

def v4():
    r, _ = interior("angry", "red"); p = person("pax2", 2.0, 15.6, -90, 7, expr="pop_shock")
    L = light("siren", "POINT", (0, 15, 7.5), 0, hexc("#ff2020"), .5); nf = nf_of("v4")
    key_light([(f, 900 if (f // 6) % 2 else 80) for f in range(1, nf + 1, 3)], L)
    shot("v4", (.8, 6.5, 6.2), (-.2, 16.4, 4.6), (.7, 8.2, 6.0), (-.2, 16.4, 4.6), lens=28)

def v5():
    town3(8); b, dp = bus("bus", -18, 6, 90, door_open=1.0); nf = nf_of("v5")
    p = person("pax2", -14.2, 15.8, 90, 7, expr="pop_shock"); root = p.root
    for f, (x, z, ry) in ((1, (-14.2, 1.5, 0)), (int(nf * .45), (-11.5, 2.4, 25)), (int(nf * .8), (-9.8, .0, 70)), (nf, (-9.6, .0, 80))):
        root.location.x, root.location.z = x, z; root.rotation_euler.y = math.radians(ry)
        root.keyframe_insert("location", frame=f); root.keyframe_insert("rotation_euler", frame=f)
    p.pose(0, armL=(150, 30), armR=(150, -30))
    env(); shot("v5", (-6.5, 1, 4.2), (-12, 15.5, 2.6), (-6.8, 3, 4.1), (-11, 15.5, 2.2), lens=30)

# ================================================================== 6-10  Léo
def v6():
    town3(8); l = leo("leo", -9.5, 4, 0, expr="smile"); env(); face("v6", l, 0, d=6.0, push=.8, dzt=-.7)

def v7():
    town3(8); nf = nf_of("v7"); l = leo("leo", -9, 2, 90, expr="toothy"); m = tongs_man("tg", -6.2, 2, -90, expr="angry")
    tongs(m); l.pose(0, armR=(30, 0)); l.pose(nf / FPS * .5, armR=(80, 20))
    env(); shot("v7", (-4.5, -9, 1.6), (-7.0, 2, 1.0), (-4.8, -7.5, 2.6), (-7.0, 2, 2.0), lens=30, fstop=3.2)

def v8():
    town3(8); m = tongs_man("tg", -6.2, 2, 0, expr="angry"); tongs(m); env(); face("v8", m, 0, d=6.5, push=.6, dzt=-.8)

def v9():
    town3(12); nf = nf_of("v9"); l = leo("leo", -9.5, -6, 180, expr="sad"); mo.walk(l, 0, nf / FPS, [(-9.5, -6, 0), (-9.5, 4, 0)])
    rainy((-10, 0, 0), (30, 40), nf); env(); bpy.context.scene.view_settings.exposure = -0.7
    for o in bpy.data.objects:
        if o.type == "LIGHT" and o.data.type == "SUN": o.data.energy *= .35
    shot("v9", (-7, 16, 4.5), (-9.5, 0, 3.4), (-7.2, 13, 4.5), (-9.5, 4, 3.4), lens=30)

def v10():
    town3(12); nf = nf_of("v10"); l = leo("leo", -9.0, -2, 180, expr="sad"); mo.walk(l, 0, nf / FPS, [(-9.0, -4, 0), (-9.0, 3, 0)])
    b, _ = bus("bus", -18, -40, 90); b.keyframe_insert("location", frame=1); b.location.y = 30; b.keyframe_insert("location", frame=nf)
    for k in range(5): cyl(f"pud{k}", 1.2 + k * .2, .03, (-9.4 + (k % 2) * .8, -6 + k * 3, .02), mat("pud", hexc("#5a6a80"), rough=.02, metal=.2), 24)
    rainy((-12, 0, 0), (30, 40), nf); env(); bpy.context.scene.view_settings.exposure = -0.7
    for o in bpy.data.objects:
        if o.type == "LIGHT" and o.data.type == "SUN": o.data.energy *= .35
    shot("v10", (-30, -14, 3.2), (-9, 2, 3.2), (-30, -10, 3.2), (-9, 4, 3.2), lens=32)

# ================================================================== 11-15  Monsieur Lustre
def v11():
    town3(8); b, dp = bus("bus", -18, 6, 90, door_open=1.0); nf = nf_of("v11")
    lu = lustre("lustre", -9.5, 16.2, -90, expr="grin"); mo.walk(lu, 0, nf / FPS, [(-9.5, 16.2, 0), (-13.2, 16.2, 0)])
    lu.pose(0, armR=(30, 0)); lu.pose(nf / FPS * .5, armR=(140, 30)); lu.pose(nf / FPS, armR=(150, 30))
    env(); shot("v11", (-4.5, 4, 5.0), (-11.5, 16, 4.6), (-5, 6, 4.9), (-12.5, 16, 4.6), lens=30)

def v12():
    interior("smile", "green"); shot("v12", (-.6, 13.6, 4.4), (.2, 17.5, 3.6), (-.2, 14.6, 4.1), (.2, 17.5, 3.6), lens=40, fstop=2.4)

def v13():
    r, _ = interior("smile", "green"); lu = lustre("lustre", 0, 13.6, 0, expr="grin"); face("v13", lu, 0, d=6.0, push=.7, dzt=-.6)

def v14():
    ground(); stage(); env(); bpy.data.objects["stg_cnt"].location = (0, 18.6, 9.5)
    shot("v14", (0, -4, 10), (0, 18.6, 9.5), (0, -1, 9.8), (0, 18.6, 9.5), lens=34, fstop=4)

def v15():
    ground(); stage(); nf = nf_of("v15"); lu = lustre("lustre", 0, 4.5, 0, expr="grin", z=2.0)
    for f in range(0, nf + 1, 5): lu.pose(f / FPS, armR=(160 + 12 * math.sin(f / 3), 25))
    crowd("cr", -12, 12, -6, -14, 180, 18, 4, expr=["joy", "smile", "grin"], nf=nf, cheer_=True)
    env(); shot("v15", (5, -26, 13), (0, 4, 7), (4.4, -23, 12.4), (0, 4, 7), lens=30, fstop=5)

# ================================================================== 16-22  le grand jour
def v16():
    town3(8); nf = nf_of("v16"); l = leo("leo", -9.8, 2, -90, expr="sad")
    box("abri", (3, 6, .2), (-7.5, 2, 7), mat("abri", hexc("#6a7a8a"), rough=.3), .05)
    b, dp = bus("bus", -18, -2, 90); b.location.y = -30; b.keyframe_insert("location", frame=1); b.location.y = -4; b.keyframe_insert("location", frame=nf)
    rainy((-12, 0, 0), (30, 30), nf); env(); bpy.context.scene.view_settings.exposure = -0.8
    for o in bpy.data.objects:
        if o.type == "LIGHT" and o.data.type == "SUN": o.data.energy *= .3
    shot("v16", (-2, -10, 4.6), (-10, 3, 3.6), (-2.6, -8.6, 4.4), (-10, 3, 3.6), lens=32)

def v17():
    r, _ = interior("neutral"); l = leo("leo", 0, 13.6, 0, expr="scared"); face("v17", l, 0, d=5.4, side=-.6, push=.8, dzt=-.6)

def v18():
    r, _ = interior("neutral"); l = leo("leo", 0, 13.6, 0, expr="toothy"); face("v18", l, 0, d=4.6, side=-.4, push=.4, dzt=-.4)

def v19():
    r, _ = interior("blank"); face("v19", r, 90, d=5.0, push=.3, dzt=-.4)

def v20():
    interior("blank", "green"); shot("v20", (.2, 15.0, 3.7), (.2, 17.5, 3.6), (.2, 15.6, 3.65), (.2, 17.5, 3.6), lens=40, fstop=2.4)

def v21():
    r, _ = interior("joy", "green"); nf = nf_of("v21")
    for f in range(0, nf + 1, 4): r.pose(f / FPS, armL=(70 + 10 * math.sin(f / 2), 0), armR=(120, -10))
    face("v21", r, 90, d=5.6, push=.8, dzt=-.5)

def v22():
    town3(8); l = leo("leo", -9.5, 4, 0, expr="grin"); nf = nf_of("v22")
    l.pose(0, armR=(30, 0)); l.pose(.5, armR=(150, -20)); l.pose(nf / FPS, armR=(150, -20))
    env(); face("v22", l, 0, d=8.0, push=1.0, dzt=-1.4)

# ================================================================== 23-29  le dépôt
def depot_ext(n="dx"):
    corrugated(n + "_w", (60, .4, 24), (0, 0, 12)); box(n + "_fl", (80, 80, .2), (0, 0, -.1), mat("asph", hexc("#2a2c30"), rough=.7), 0)
    box(n + "_hole", (5, .5, 8), (0, 0, 4), mat("dkin", hexc("#000000"), rough=1), 0)
    bpy.ops.mesh.primitive_plane_add(size=1, location=(-.6, .2, 4), rotation=(math.radians(90), 0, 0)); gl = bpy.context.active_object
    gl.scale = (1.4, 7.8, 1); gl.data.materials.append(mat("doorlight", hexc("#ffd080"), emit=hexc("#ffb040"), estr=10))
    pv = core.empty(n + "_dpv", (2.5, -.3, 0)); box(n + "_door", (5, .3, 8), (-2.5, 0, 4), mat("ddoor", hexc("#4a4e56"), rough=.5, metal=.3), .05, parent=pv)
    pv.rotation_euler.z = math.radians(-28)
    core.card(n + "_sign", 10, 2, (0, -.25, 10), core.img_mat("depsign", tex_panel("DÉPÔT DES BUS", V3 + "/depot.png", bg=(30, 30, 34), fg=(242, 190, 50), size=110), emit=.8))
    light(n + "_lamp", "SPOT", (0, -6, 12), 1500, hexc("#ffcf8a"), .4); light(n + "_in", "POINT", (0, 2, 4), 900, hexc("#ffb040"), .5)

def v23():
    depot_ext(); night(-0.5, .18); light("v23k", "AREA", (-6, -14, 10), 2500, hexc("#9ab0ff"), 10); shot("v23", (-8, -24, 5), (0, 0, 5), (-6, -20, 5), (0, 0, 5), lens=30)

def v24():
    depot_ext(); nf = nf_of("v24"); l = leo("leo", -6, -10, 30, expr="worried"); mo.walk(l, 0, nf / FPS, [(-6, -10, 0), (-2.5, -3.5, 0)])
    night(-0.5, .18); light("v24k", "AREA", (-8, -14, 10), 2500, hexc("#9ab0ff"), 10); shot("v24", (-12, -18, 4), (-3, -4, 3.6), (-10, -15, 4), (-2, -2, 3.6), lens=32)

def depot_in():
    depot(); b, _ = bus("bus", -8, 6, 0); night(-0.9, .05); light("dpk", "AREA", (4, -6, 12), 2500, hexc("#ffcf8a"), 8)

def v25():
    depot_in(); nf = nf_of("v25"); t = nf / FPS
    lu = lustre("lustre", 1.6, -2, 90, expr="smug"); r = rosa("rosa", 5.2, -2, -90, expr="worried")
    lu.pose(0, armL=(20, 0)); lu.pose(t * .4, armL=(85, 0)); lu.pose(t, armL=(86, 0))
    envelope("env", (0, -.6, -2.7), parent=lu.piv("armL")); r.pose(0, armR=(20, 0)); r.pose(t * .7, armR=(60, 0)); r.pose(t, armR=(70, 0))
    shot("v25", (3.4, -21, 5.6), (3.4, -2, 4.2), (3.4, -18.5, 5.4), (3.4, -2, 4.2), lens=34)

def v26():
    box("tb", (20, 20, 1), (0, 0, -.5), mat("dpfl", hexc("#3a3c40"), rough=.6), 0)
    box("env", (1.4, .9, .06), (0, 0, .03), mat("env", hexc("#efe6cf"), rough=.7), .02)
    for k in range(4): box(f"bill{k}", (1.0, .5, .02), (-.05 + k * .04, .42 + k * .05, .075 + k * .022), core.img_mat("billtex", tex_bill("50 €", R3 + "/b50.png")), .005, rot=(0, 0, -6 + k * 5))
    light("ek", "AREA", (1, -4, 4), 600, hexc("#ffd8a0"), 3); night(-0.6, .1)
    shot("v26", (.4, -2.6, 2.8), (0, .3, 0), (.3, -2.0, 2.3), (0, .3, 0), lens=40, fstop=2.6)

def v27():
    depot_in(); l = leo("leo", -2, -6, 0, expr="pop_shock"); face("v27", l, 0, d=5.0, push=.6, dzt=-.5)

def v28():
    interior("smile", "green", cam_=True); bpy.context.scene.view_settings.exposure = -0.5
    shot("v28", (1.6, 15.2, 4.9), (.2, 17.6, 4.4), (1.2, 15.9, 4.8), (.2, 17.6, 4.5), lens=40, fstop=2.2)

def v29():
    r, _ = interior("grin", "green", cam_=True); face("v29", r, 90, d=4.6, push=.5, dzt=-.4)

# ================================================================== 30-37  la cérémonie
def ceremony(nf, lustre_expr="grin", rosa_expr="smile", state="idle", crowd_expr=("content", "smile", "joy")):
    ground(); stage(); lu = lustre("lustre", 0, 4.5, 0, expr=lustre_expr, z=2.0); r = rosa("rosa", 5.5, 5.5, -25, expr=rosa_expr, z=2.0)
    borne("bornest", -3.5, 4.0, 2.0, 0, state)
    cr = crowd("cr", -13, 13, -6, -16, 180, 24, 9, expr=list(crowd_expr))
    l = leo("leo", 2.5, -4.6, 180, expr="worried"); return lu, r, l, cr

def v30():
    nf = nf_of("v30"); ceremony(nf); env(); shot("v30", (-14, -34, 14), (0, 4, 6), (-11, -30, 12), (0, 4, 6), lens=28, fstop=6)

def v31():
    nf = nf_of("v31"); lu, r, l, cr = ceremony(nf); t = nf / FPS; lu.pose(0, armR=(30, 0)); lu.pose(t * .5, armR=(85, 10)); lu.pose(t, armR=(86, 10))
    env(); shot("v31", (2, -10, 6.4), (0, 4.5, 6.0), (1.6, -8, 6.3), (0, 4.5, 6.0), lens=34)

def v32():
    nf = nf_of("v32"); lu, r, l, cr = ceremony(nf); lu.pose(0, armR=(86, 10), armL=(40, 30)); env()
    face("v32", lu, 0, d=5.0, side=-.6, push=.5, dzt=-.5)

def v33():
    nf = nf_of("v33"); lu, r, l, cr = ceremony(nf, rosa_expr="blank"); env(); face("v33", r, -25, d=5.0, push=.6, dzt=-.5)

def v34():
    nf = nf_of("v34"); lu, r, l, cr = ceremony(nf); env()
    hp = headpos(l); shot("v34", (hp.x - 1.2, hp.y + 5.5, hp.z + .4), (hp.x, hp.y, hp.z - .3), (hp.x - 1.0, hp.y + 4.8, hp.z + .4), (hp.x, hp.y, hp.z - .3), lens=40, fstop=2.2)

def v35():
    nf = nf_of("v35"); lu, r, l, cr = ceremony(nf, lustre_expr="pop_shock", rosa_expr="blank", state="red")
    o = bpy.data.objects["bornest"]; o.scale = (1.6, 1.6, 1.6)
    L = light("sirst", "POINT", (-3.5, 2.6, 10), 0, hexc("#ff2020"), 1); key_light([(f, 6000 if (f // 6) % 2 else 300) for f in range(1, nf + 1, 3)], L)
    env(); bpy.context.scene.view_settings.exposure = -0.6
    shot("v35", (-5.5, -4, 7.2), (-3.5, 4, 7.6), (-5, -2.4, 7.4), (-3.5, 4, 7.6), lens=36)

def v36():
    nf = nf_of("v36"); lu, r, l, cr = ceremony(nf, lustre_expr="pop_shock", rosa_expr="blank", state="red", crowd_expr=("pop_shock", "shock", "scared"))
    L = light("sirst", "POINT", (-3.5, 2.6, 10), 0, hexc("#ff2020"), 1); key_light([(f, 6000 if (f // 6) % 2 else 300) for f in range(1, nf + 1, 3)], L)
    env(); bpy.context.scene.view_settings.exposure = -0.4
    shot("v36", (2.8, 2.6, 7.6), (0, -10, 3.4), (2.6, 2.2, 7.4), (0, -10, 3.4), lens=28, fstop=5)

def v37():
    ground(); stage(); nf = nf_of("v37"); env()
    c0 = bpy.data.objects["stg_cnt"]; c0.location = (0, 18.6, 9.5)
    z = core.card("cnt0", 7, 2.8, (0, 18.55, 9.5), core.img_mat("cnt0", tex_panel("0", V3 + "/c0.png", bg=(120, 14, 20), size=200), emit=.9))
    x1 = box("cross1", (7.4, .1, .35), (0, 18.5, 9.5), mat("xr", hexc("#ff2020"), emit=hexc("#ff2020"), estr=3), .02, rot=(0, 18, 0))
    half = int(nf * .45)
    for ob, on in ((z, [(1, False), (half, True)]), (x1, [(1, True), (half, False)])):
        for f, v in on: ob.hide_render = not v; ob.keyframe_insert("hide_render", frame=f)
    c0.hide_render = False; c0.keyframe_insert("hide_render", frame=1); c0.hide_render = True; c0.keyframe_insert("hide_render", frame=half)
    shot("v37", (0, 6, 9.6), (0, 18.6, 9.5), (0, 8, 9.6), (0, 18.6, 9.5), lens=34, fstop=4)

# ================================================================== 38-43  aujourd'hui, hier
def v38():
    town3(10); nf = nf_of("v38"); lu = lustre("lustre", -9.5, -4, 180, expr="sad", wet=True); mo.walk(lu, 0, nf / FPS, [(-9.5, -4, 0), (-9.5, 3, 0)])
    lu.pose(0, armR=(150, 0)); lu.pose(nf / FPS, armR=(150, 0)); umbrella("um", lu, inside_out=True)
    rainy((-10, 0, 0), (30, 40), nf); env(); bpy.context.scene.view_settings.exposure = -0.8
    for o in bpy.data.objects:
        if o.type == "LIGHT" and o.data.type == "SUN": o.data.energy *= .3
    shot("v38", (-6.5, 15, 5.0), (-9.5, 0, 4.2), (-6.8, 13, 5.0), (-9.5, 2, 4.2), lens=30)

def v39():
    r, _ = interior("smile"); l = leo("leo", -2.4, 13.4, 180, expr="joy", z=.9, bag=False)
    shot("v39", (2.6, 19.2, 5.8), (-2.0, 13.8, 4.4), (2.2, 18.6, 5.6), (-2.0, 13.8, 4.4), lens=30)

def v40():
    interior("neutral"); nf = nf_of("v40"); l = leo("leo", 2.0, 11.0, 0, expr="content")
    mo.walk(l, 0, nf / FPS, [(2.0, 11.0, 0), (2.0, 15.2, 0)])
    shot("v40", (-.8, 4.5, 6.4), (1.0, 15, 4.4), (-.6, 6.5, 6.2), (1.0, 15.5, 4.4), lens=34)

def v41():
    r, _ = interior("smile"); nf = nf_of("v41")
    face("v41", r, 90, d=5.0, push=.9, dzt=-.4)

def v42():
    interior("smile", "green"); shot("v42", (.2, 14.2, 3.8), (.2, 17.5, 3.6), (.2, 15.4, 3.7), (.2, 17.5, 3.6), lens=40, fstop=2.2)

def v43():
    r, _ = interior("smile", "green"); l = leo("leo", 2.0, 15.4, -90, expr="smile"); nf = nf_of("v43")
    shot("v43", (2.8, 6, 6.2), (.8, 16.2, 4.6), (2.4, 8.5, 5.9), (.8, 16.2, 4.6), lens=30)

SH = {n: globals()[n] for n, _, _ in SHOTS}
if __name__ == "__main__":
    for k in ([n for n, _, _ in SHOTS] if A.SEL == "all" else A.SEL.split(",")):
        core.reset(); A._CTR.clear(); SH[k]()
