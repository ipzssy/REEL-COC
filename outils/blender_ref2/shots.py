"""Ref2 shots 0-5 as stills (Blox kit). usage: runb.py shots.py -- <shot,shot|all> [samples]"""
import os, sys, math, time
KIT = "/tmp/claude-0/s/047975074569/scratchpad/kitw"; sys.path.insert(0, KIT); os.chdir(KIT)
import bpy
from mathutils import Vector
from rbx import core, town as T, look, chars, pbr, acting
acting.install()
from rbx.core import box, cyl, mat, hexc, light, sphere, plane, text
OUT = "/tmp/claude-0/s/047975074569/scratchpad/r2bl/out"; os.makedirs(OUT, exist_ok=True)
argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
SEL = argv[0] if argv else "all"; SAMP = int(argv[1]) if len(argv) > 1 else 16
RES = (576, 1024)

def M(h, r=0.6, **k): return mat("m" + h + str(r), hexc(h), rough=r, **k)
RED_ROOF = None
def red_roofs():
    m = mat("redroof", hexc("#c9502f"), rough=0.75)
    for o in bpy.data.objects:
        if o.name.split("_")[-1] in ("rf-1", "rf1") and o.type == "MESH":
            o.data.materials.clear(); o.data.materials.append(m)
            a = -o.rotation_euler.x; a = math.copysign(math.radians(35.8), a); o.rotation_euler.x = a
            o.scale = (1.0, 1.14, 2.2)
            n = o.rotation_euler.to_matrix() @ Vector((0, 0, 1)); o.location += n * 0.45

def house(n, x, y, rot=0, w=16, fl=2, tint="#ecd9b4", seed=0):
    return T.facade(n, (x, y, 0), rot, w, 12, fl, "plaster", tint, None, shop=False, roof="pitched", seed=seed,
                    door_color="#7a4a2a", shutters=None, display=False, blade=False)

def ground(c="#4fc22a", s=2000):
    plane("grass", s, s, (0, 0, -0.02), M(c, 0.9))

def road(x0, y0, x1, y1, w=14):
    L = math.hypot(x1 - x0, y1 - y0); a = math.degrees(math.atan2(y1 - y0, x1 - x0))
    box("road%d_%d" % (x0, y0), (L, w, 0.1), ((x0 + x1) / 2, (y0 + y1) / 2, 0.02), M("#3c3f44", 0.8), 0, rot=(0, 0, a))
    for i in range(int(L // 8)):
        t = (i + .5) * 8 / L
        box("dash%d_%d_%d" % (x0, y0, i), (3.0, 0.35, 0.02), (x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, 0.08), M("#f2f2f2", .5), 0, rot=(0, 0, a))

def walkway(x0, y0, x1, y1, w=5):
    L = math.hypot(x1 - x0, y1 - y0); a = math.degrees(math.atan2(y1 - y0, x1 - x0))
    box("walk%d_%d" % (x0, y0), (L, w, 0.35), ((x0 + x1) / 2, (y0 + y1) / 2, 0.17), M("#cfccc4", 0.7), 0.05, rot=(0, 0, a))

def bank(x, y, rot=0):
    r = core.empty("bank", (x, y, 0), rot=(0, 0, rot))
    W = M("#f3efe6", 0.5)
    box("bk_base", (40, 26, 2), (0, 0, 1), W, 0.1, parent=r)
    box("bk_body", (36, 22, 16), (0, 3, 10), W, 0.1, parent=r)
    for i in range(8):
        cyl("bk_col%d" % i, 0.9, 13, (-15.75 + i * 4.5, -10, 8.5), W, 24, parent=r)
    box("bk_ent", (38, 6, 1.6), (0, -9, 15.8), W, 0.1, parent=r)
    core.poly_extrude("bk_ped", [(-19, 0), (19, 0), (0, 5)], 6, (0, -12, 16.6), W, rot=(90, 0, 0), parent=r)
    cyl("bk_drum", 6, 3, (0, 4, 19.5), W, 40, parent=r)
    sphere("bk_dome", 6, (0, 4, 21), M("#3f8f6a", 0.4), scale=(1, 1, 0.8), parent=r)
    box("bk_door", (5, 0.3, 8), (0, -8.6, 6), M("#5a3a20", .5), 0.05, parent=r)
    for i in (-1, 1):
        for j in range(2):
            box("bk_win%d%d" % (i, j), (3, 0.3, 4.5), (i * (6 + j * 7), -8.1, 9), M("#2b3a48", .2), 0.05, parent=r)
    return r

def parasol(n, x, y, c="#d8312a", s=1.0):
    cyl(n + "_pole", 0.18 * s, 9 * s, (x, y, 4.5 * s), M("#222222", .4), 12)
    core.poly_extrude(n + "_top", [(-5 * s, 0), (5 * s, 0), (0, 1.8 * s)], 0.01, (x, y, 8.4 * s), M(c, .6), rot=(90, 0, 0))
    cyl(n + "_canopy", 5.2 * s, 0.25, (x, y, 8.5 * s), M(c, .6), 8)
    from rbx.core import _obj
    bpy.ops.mesh.primitive_cone_add(vertices=8, radius1=5.4 * s, radius2=0.2, depth=1.8 * s, location=(x, y, 9.4 * s))
    o = bpy.context.active_object; o.name = n + "_cone"; o.data.materials.append(M(c, .6))

def table_chairs(n, x, y):
    cyl(n + "_tt", 2.2, 0.2, (x, y, 3.6), M("#f4f4f4", .4), 32); cyl(n + "_tl", 0.15, 3.6, (x, y, 1.8), M("#222222", .4), 12)
    for k, a in enumerate((0, 90, 180, 270)):
        cx, cy = x + 3.6 * math.cos(math.radians(a)), y + 3.6 * math.sin(math.radians(a))
        r = core.empty(f"{n}_ch{k}", (cx, cy, 0), rot=(0, 0, a + 90)); r.scale = (.75, .75, .75)
        Mw = M("#6b4428", .6)
        box(n + "_cs%d" % k, (2.2, 2.2, 0.25), (0, 0, 2.4), Mw, .03, parent=r)
        box(n + "_cb%d" % k, (2.2, 0.25, 2.6), (0, 1.0, 3.8), Mw, .03, parent=r)
        for lx in (-0.9, 0.9):
            for ly in (-0.9, 0.9):
                box(n + "_cl%d%d%d" % (k, lx > 0, ly > 0), (0.18, 0.18, 2.4), (lx, ly, 1.2), Mw, 0, parent=r)

def person(n, x, y, rot, shirt=None, pants=None, role="host", expr=None, **pose):
    from rbx import cast
    kw = dict(loc=(x, y, 0), rot=rot, name=n, prop=False)
    if expr: kw["expr"] = expr
    ch = cast.make(role, 0, 1, **kw)
    objs = [o for o in ch.coll.all_objects] if hasattr(ch, "coll") else []
    for o in objs:
        if o.type != "MESH": continue
        for sl in o.material_slots:
            m = sl.material
            if not m: continue
            nm = m.name.lower()
            if shirt and any(k in nm for k in ("_shirt", "jacket", "hoodie", "_tee", "sleeve", "cardigan", "blouse", "flannel", "plaid")):
                sl.material = mat("sh_" + shirt, hexc(shirt), rough=0.6)
            elif pants and any(k in nm for k in ("_pants", "jeans", "trouser", "skirt")):
                sl.material = mat("pa_" + pants, hexc(pants), rough=0.6)
    if pose: ch.pose(0.0, **pose)
    return ch

def hedge(n, x, y, w=4):
    box(n, (w, 1.8, 1.8), (x, y, 0.9), M("#3f8f32", .8), 0.5)

def cam(loc, tgt, lens=35, fstop=None, focus=None, roll=0):
    sc = bpy.context.scene
    cd = bpy.data.cameras.new("cam"); cd.lens = lens; cd.clip_end = 4000; cd.clip_start = 0.1; cd.sensor_width = 36; cd.sensor_fit = "VERTICAL"
    c = bpy.data.objects.new("cam", cd); sc.collection.objects.link(c); sc.camera = c
    c.location = loc; d = Vector(tgt) - Vector(loc)
    c.rotation_euler = d.to_track_quat("-Z", "Y").to_euler(); c.rotation_euler.rotate_axis("Z", math.radians(roll))
    if fstop:
        cd.dof.use_dof = True; cd.dof.aperture_fstop = fstop
        cd.dof.focus_distance = (Vector(focus or tgt) - Vector(loc)).length
    return c

def bright_sky(w):
    """Camera sees a pale TikTok-style sky (light blue -> near white at horizon, faint clouds); lighting keeps the HDRI."""
    nt = w.node_tree; bg = next(n for n in nt.nodes if n.type == "BACKGROUND"); out = next(n for n in nt.nodes if n.type == "OUTPUT_WORLD")
    hdr = bg.inputs[0].links[0].from_socket if bg.inputs[0].is_linked else None
    lp = nt.nodes.new("ShaderNodeLightPath"); tc = nt.nodes.new("ShaderNodeTexCoord"); sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(tc.outputs["Generated"], sep.inputs[0])
    cr = nt.nodes.new("ShaderNodeValToRGB"); e0, e1 = cr.color_ramp.elements
    e0.position = .47; e0.color = (.55, .72, .93, 1); e1.position = .75; e1.color = (.30, .52, .88, 1)
    nt.links.new(sep.outputs["Z"], cr.inputs[0])
    mx = nt.nodes.new("ShaderNodeMix"); mx.data_type = "RGBA"; mx.blend_type = "MIX"; mx.inputs[0].default_value = .12
    nt.links.new(cr.outputs[0], mx.inputs[6])
    if hdr: nt.links.new(hdr, mx.inputs[7])
    bgc = nt.nodes.new("ShaderNodeBackground"); bgc.inputs[1].default_value = 1.0; nt.links.new(mx.outputs[2], bgc.inputs[0])
    ms = nt.nodes.new("ShaderNodeMixShader"); nt.links.new(lp.outputs["Is Camera Ray"], ms.inputs[0])
    nt.links.new(bg.outputs[0], ms.inputs[1]); nt.links.new(bgc.outputs[0], ms.inputs[2]); nt.links.new(ms.outputs[0], out.inputs[0])

def env(look_name="ref_day", sun_az=-35):
    w = T.sky("day", strength=1.4); bright_sky(w)
    T.sun(4.6, "#fff0d8", 52, sun_az)
    f = T.sun(1.6, "#dfe8ff", 30, 145); f.data.use_shadow = False
    p = dict(look.PRESETS[look_name]); p.update(sat=1.22, desat=0.0, contrast=1.0, gain=1.0, lift=0.0, roll=0.92, vignette=0.05,
        haze=(0.78, 0.86, 0.96), haze_amt=0.05, mist=(120.0, 600.0), exposure=-0.2, bloom=0.04, view_look="AgX - Medium High Contrast")
    look.PRESETS["ref_bright"] = p
    p = T.look_preset("ref_bright")
    core.setup_render(1, 1, res=RES, samples=SAMP, blur=False)
    look.grade(p); vs = bpy.context.scene.view_settings
    vs.view_transform = "Standard"; vs.look = "None"; vs.exposure = -0.35   # saturated toy look, no AgX highlight desat

def render(name):
    sc = bpy.context.scene; sc.render.filepath = f"{OUT}/{name}.png"
    t = time.time(); bpy.ops.render.render(write_still=True); print("STILL", name, round(time.time() - t, 1), flush=True)

# ------------------------------------------------------------------ shots
def town_rows(xs, ys, skip=()):
    k = 0
    for yi, y in enumerate(ys):
        for xi, x in enumerate(xs):
            if (xi, yi) in skip: continue
            house(f"h{k}", x, y, 0 if yi % 2 == 0 else 180, w=16 + (k % 3) * 2, tint=("#ecd9b4", "#f0e2c4", "#e6d0a8")[k % 3], seed=k); k += 1

def s0():   # aerial over red-roof town, bank in middle
    ground(); road(-200, -20, 200, -20); road(10, -200, 10, 200); road(-200, 70, 200, 70)
    xs = [-160, -138, -116, -94, -72, -50, -28, 60, 82, 104, 126, 148]
    town_rows(xs, [-64, -40, 4, 28, 96, 120, 160, 184, 224, 248, 288, 312])
    town_rows([-6, 16, 38], [96, 120, 160, 184, 224, 248])
    bank(40, 30, 0)
    for i, (px, py) in enumerate([(66, -6), (74, -2), (60, 0)]): parasol(f"p{i}", px, py, s=0.6)
    house("hf1", -20, -48, 0, 20); house("hf2", 30, -52, 0, 22); house("hf3", -2, -90, 0, 22)
    for i in range(6): T.tree(f"t{i}", (-30 + i * 14, 50, 0), 1.0, seed=i)
    red_roofs(); env()
    cam((-30, -120, 62), (20, 40, 2), lens=28); render("s0_aerial")

def s2():   # street level, houses left, char walking on sidewalk
    ground(); road(-20, -300, -20, 300, 16); walkway(-8, -300, -8, 300, 6)
    for i in range(12): house(f"hs{i}", 4, -40 + i * 23, -90, 19, tint=("#ecd9b4", "#f0e2c4", "#e6d0a8")[i % 3], seed=i)
    for i in range(5): T.street_lamp(f"lp{i}", (-11, -10 + i * 30, 0.35), 90)
    for i in range(8): hedge(f"hg{i}", -2.5, -4 + i * 12, 4)
    ch = person("walker", -8, 14, 15, "#5a3ad0", "#2f3a8a", role="mom",
                armL=(30, 5), armR=(-30, 5), legL=(-25, 0), legR=(25, 0))
    red_roofs(); env()
    cam((-17, -4, 4.6), (-3, 40, 7.5), lens=22, fstop=2.8, focus=(-8, 14, 5)); render("s2_street")

def s3():   # cafe terrace on grass, red parasol, two chars
    ground()
    for i in range(5): house(f"hc{i}", -44 + i * 24, 62, 0, 20, tint=("#ecd9b4", "#f0e2c4")[i % 2], seed=i)
    parasol("pa", 0, 0, s=1.1); table_chairs("tc", 0, 0)
    parasol("pb", 18, 16, s=1.0); table_chairs("td", 18, 16)
    T.tree("tr0", (-22, 20, 0), 1.0, 1); T.tree("tr1", (30, 30, 0), 1.0, 2)
    person("client", -2.6, -1.8, 90, "#f2b632", "#3a3a3a", role="dad", armR=(80, 0), armL=(10, 0))
    person("serveur", 3.0, -2.6, -90, "#1e1e22", "#1e1e22", role="host", armL=(70, -10))
    red_roofs(); env()
    cam((-3.0, -17.5, 7.2), (0.5, 0, 5.8), lens=24, fstop=2.8, focus=(0, -2, 5)); render("s3_cafe")

def s4():   # bus ticket kiosk
    ground(); road(-200, 30, 200, 30, 16); walkway(-200, 18, 200, 18, 8)
    for i in range(6): house(f"hk{i}", -60 + i * 22, 60, 0, 20, seed=i)
    for i in range(6): hedge(f"hh{i}", -30 + i * 8, 24, 5)
    k = box("kiosk", (2.6, 2.0, 7), (0, 0, 3.5), M("#e9e9ea", .4), 0.15)
    box("kscr", (1.8, 0.1, 1.3), (0, -1.05, 5.4), M("#13161c", .3, emit=hexc("#13161c"), estr=0.2), 0.05)
    text("ktxt", "TICKET\n1 H", (0, -1.12, 5.55), 0.36, mat("ktw", hexc("#ffffff"), emit=hexc("#ffffff"), estr=3.0), align="CENTER") if True else None
    bpy.ops.mesh.primitive_torus_add(major_radius=0.5, minor_radius=0.07, location=(0, -1.05, 3.4), rotation=(math.radians(90), 0, 0))
    o = bpy.context.active_object; o.data.materials.append(mat("ring", hexc("#e0342a"), emit=hexc("#e0342a"), estr=2))
    box("shel_post", (0.5, 0.5, 11), (-6, 6, 5.5), M("#22262b", .4), 0.05); box("shel_roof", (8, 5, 0.5), (-9, 6, 11), M("#22262b", .4), 0.05)
    person("blue", 3.4, -2.4, -80, "#2f6fd8", "#2a3a6a", role="bestie", armL=(80, 25), head=(-20, 10, 0))
    red_roofs(); env()
    cam((6.5, -11, 6.4), (1.4, 0, 5.3), lens=26, fstop=2.0, focus=(0, -1, 5)); render("s4_kiosk")

def s5():   # two chars by house wall
    ground(); walkway(-100, -6, 100, -6, 8)
    house("hw", 0, -7, 0, 26, tint="#ecd9b4"); house("hw2", 28, -7, 0, 22, tint="#f0e2c4")
    box("wall_low", (16, 1.2, 2.0), (-16, -11, 1.0), M("#d8d2c4", .7), 0.1)
    person("costume", -2.2, -16, 40, "#25262c", "#25262c", role="dad", armR=(60, 0))
    person("femme", 2.4, -17, -40, "#6a3ad8", "#2a3a6a", role="crush", armL=(70, 0))
    red_roofs(); env()
    cam((-6, -34, 6.0), (0.3, -15, 5.0), lens=32, fstop=2.2, focus=(0.3, -16.5, 5.0)); render("s5_loyer")

def counter_png(txt, path, col=(80, 240, 255)):
    from PIL import Image, ImageDraw, ImageFont, ImageFilter
    W, H = 1600, 520
    im = Image.new("RGB", (W, H), (6, 28, 34)); d = ImageDraw.Draw(im)
    f = ImageFont.truetype("/tmp/claude-0/s/047975074569/scratchpad/bl/mont800.ttf", 330)
    g = Image.new("RGB", (W, H), (0, 0, 0)); gd = ImageDraw.Draw(g)
    gd.text((W / 2, H / 2), txt, font=f, fill=col, anchor="mm"); g = g.filter(ImageFilter.GaussianBlur(18))
    im = Image.fromarray(__import__("numpy").clip(__import__("numpy").asarray(im, dtype=float) + __import__("numpy").asarray(g, dtype=float) * 0.9, 0, 255).astype("uint8"))
    d = ImageDraw.Draw(im); d.text((W / 2, H / 2), txt, font=f, fill=(225, 255, 255), anchor="mm")
    im.save(path)

def s1():   # wrist counter extreme close-up, tilted
    p = OUT + "/ctr_032707.png"; counter_png("03:27:07", p)
    sk = mat("skin1", hexc("#e9b98f"), rough=0.45)
    box("arm", (30, 4.4, 4.4), (0, 0, 0), sk, 0.6)
    box("band", (7.4, 5.0, 5.0), (0, 0, 0), mat("bandm", hexc("#1b2a30"), rough=0.3, metal=0.4), 0.5)
    box("bez", (6.9, 0.6, 2.8), (0, -2.6, 0.6), mat("bezm", hexc("#0f3f48"), rough=0.2, metal=0.3, emit=hexc("#2fd8ff"), estr=1.2), 0.25)
    m = core.img_mat("scr", p, emit=2.2)
    core.card("screen", 6.2, 2.1, (0, -2.93, 0.6), m)
    box("table", (80, 60, 1), (0, 10, -3.5), mat("tbl", hexc("#3a3f46"), rough=0.6), 0)
    light("rim", "AREA", (-6, -8, 8), 900, hexc("#cfefff"), 6)
    env(); bpy.context.scene.view_settings.exposure = -0.4
    cam((3.0, -13.5, 3.2), (0.4, -2.5, 0.2), lens=34, fstop=2.0, focus=(0, -2.9, 0.6), roll=-22); render("s1_counter")

SHOTS = {"s0": s0, "s1": s1, "s2": s2, "s3": s3, "s4": s4, "s5": s5}
if __name__ == "__main__":
  for k in ([] if SEL in ("tchar","tcast") else (SHOTS if SEL == "all" else SEL.split(","))):
    core.reset(); SHOTS[k]()

def tchar():
    ground()
    person("a", -3, 0, 0, "#6a3ad8", "#2a3a6a", role="crush")
    person("b", 3, 0, 0, "#25262c", "#25262c", role="dad")
    env(); cam((0, -16, 5), (0, 0, 4.5), lens=40); render("tchar")
SHOTS["tchar"] = tchar
if __name__ == "__main__" and SEL == "tchar": core.reset(); tchar()

def tcast():
    from rbx import cast
    ground()
    roles = ["host", "mayor", "bestie", "crush", "mom", "dad", "grandpa", "grandma"]
    for i, r in enumerate(roles):
        cast.make(r, 0, 1, loc=(-21 + i * 6, 0, 0), rot=0)
    env(); bpy.context.scene.render.resolution_x, bpy.context.scene.render.resolution_y = 1600, 600
    cam((0, -60, 5), (0, 0, 4.5), lens=40); render("tcast")
if __name__ == "__main__" and SEL == "tcast": core.reset(); tcast()
