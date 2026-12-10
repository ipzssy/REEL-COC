"""Vidéo 6 (originale) « La lettre de mes 80 ans » : décors, accessoires, personnages. Importé par anim_v6.py dans Blender."""
import os, math, random, bpy
from v5kit import *            # v4kit + v3kit + r3kit helpers, home_room, schoolyard, kid, ...
from v3kit import bus, BUS_Y
from PIL import Image, ImageDraw, ImageFont

V6 = "/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/v6tex"; os.makedirs(V6, exist_ok=True)
HAND = "/tmp/claude-0/s/047975074569/scratchpad/bl/caveat.ttf"
def fh(sz):
    f = ImageFont.truetype(HAND, sz)
    try: f.set_variation_by_axes([600])
    except Exception: pass
    return f

PAPER = (246, 240, 224)

def _wrap(d, txt, font, width):
    out, line = [], ""
    for w in txt.split():
        t = (line + " " + w).strip()
        if d.textlength(t, font=font) > width and line: out.append(line); line = w
        else: line = t
    return out + [line]

# ------------------------------------------------------------------ textures
def tex_letter(lines, p, size=64, ink=(40, 50, 110), w=800, h=1100, header=None, page=None):
    """Handwritten page: header line, wrapped text, optional page number."""
    if os.path.exists(p): return p
    im = Image.new("RGB", (w, h), PAPER); d = ImageDraw.Draw(im); y = 70
    for yy in range(140, h, 58): d.line((40, yy, w - 40, yy), fill=(214, 220, 232), width=2)
    if header: d.text((60, y), header, font=fh(size + 6), fill=ink); y += 110
    for para in lines:
        for ln in _wrap(d, para, fh(size), w - 120): d.text((60, y), ln, font=fh(size), fill=ink); y += size + 10
        y += 24
    if page: d.text((w - 90, h - 90), page, font=fh(56), fill=ink)
    im.save(p); return p

def tex_blank(p=None):
    p = p or f"{V6}/blank.png"
    if os.path.exists(p): return p
    im = Image.new("RGB", (800, 1100), PAPER); d = ImageDraw.Draw(im)
    for yy in range(140, 1100, 58): d.line((40, yy, 760, yy), fill=(214, 220, 232), width=2)
    im.save(p); return p

LEMON_TXT = "Ne monte pas dans le bus du 14 juin."
def tex_lemon(p=None, sig=True, aged=False):
    """The blank sheet once heated: brown lemon-juice writing, signed by grandpa."""
    p = p or f"{V6}/lemon{'_sig' if sig else ''}{'_old' if aged else ''}.png"
    if os.path.exists(p): return p
    bg = (226, 208, 160) if aged else PAPER
    im = Image.new("RGB", (800, 1100), bg); d = ImageDraw.Draw(im)
    for yy in range(140, 1100, 58): d.line((40, yy, 760, yy), fill=(214, 220, 232) if not aged else (200, 186, 150), width=2)
    ink = (150, 86, 30); y = 360
    for ln in _wrap(d, LEMON_TXT, fh(96), 680): d.text((400, y), ln, font=fh(96), fill=ink, anchor="mm"); y += 120
    if sig:
        d.text((470, 760), "Grand-père", font=fh(90), fill=ink, anchor="mm")
        d.line((330, 815, 640, 800), fill=ink, width=5)
    if aged:
        for k in range(40):
            rng = random.Random(k); x, yy = rng.randint(0, 800), rng.randint(0, 1100)
            d.ellipse((x, yy, x + rng.randint(10, 60), yy + rng.randint(10, 60)), fill=(210, 188, 140))
        d.text((640, 1030), "1996", font=fh(56), fill=(120, 90, 50), anchor="mm")
    im.save(p); return p

def tex_ines_pages():
    return [tex_letter(["Chère Inès,", "Deviens vétérinaire.", "Adopte un chien qui s'appelle Biscuit."], f"{V6}/ines1.png", header=None, page="1/3"),
            tex_letter(["Biscuit aimera les chaussettes. Laisse-le faire."], f"{V6}/ines2.png", page="2/3"),
            tex_letter(["Et surtout,", "ne vends jamais la maison.", "", "Inès, 80 ans"], f"{V6}/ines3.png", page="3/3")]

def tex_env_label(txt, p, sub="À OUVRIR LE JOUR DE TES 12 ANS"):
    if os.path.exists(p): return p
    im = Image.new("RGB", (900, 560), (239, 230, 207)); d = ImageDraw.Draw(im)
    d.rectangle((640, 40, 840, 230), outline=(200, 40, 40), width=8); d.text((740, 135), "80", font=ftt(110), fill=(200, 40, 40), anchor="mm")
    d.text((80, 300), txt, font=fh(110), fill=(40, 50, 110))
    d.text((450, 470), sub, font=ftt(34), fill=(90, 80, 70), anchor="mm"); im.save(p); return p

def tex_cal_day(day, month, p, col=(200, 40, 40)):
    if os.path.exists(p): return p
    im = Image.new("RGB", (600, 700), (250, 248, 242)); d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 600, 190), fill=col); d.text((300, 95), month, font=ftt(100), fill=(255, 255, 255), anchor="mm")
    d.text((300, 440), str(day), font=ftt(330), fill=(30, 30, 30), anchor="mm"); im.save(p); return p

def tex_photo(p=None):
    """Framed portrait of grandpa (painted look) with a black ribbon corner."""
    p = p or f"{V6}/photo_gp.png"
    if os.path.exists(p): return p
    im = Image.new("RGB", (600, 760), (214, 196, 160)); d = ImageDraw.Draw(im)
    d.rectangle((150, 420, 450, 760), fill=(90, 70, 60))                        # jacket
    d.rounded_rectangle((180, 150, 420, 420), 30, fill=(236, 196, 160))         # blocky head
    d.rectangle((170, 130, 430, 190), fill=(230, 230, 230))                     # white hair
    d.ellipse((235, 250, 265, 280), fill=(30, 30, 30)); d.ellipse((335, 250, 365, 280), fill=(30, 30, 30))
    d.arc((240, 300, 360, 370), 20, 160, fill=(60, 30, 20), width=8)
    d.rectangle((230, 330, 370, 350), fill=(240, 240, 240))                     # moustache
    d.polygon([(0, 0), (140, 0), (0, 140)], fill=(20, 20, 20)); im.save(p); return p

# ------------------------------------------------------------------ characters
def sam(n, x, y, rot, expr="content", z=0.0, bag=False):
    ch = actor(n, "bestie", x, y, rot, top="#e0702a", bot="#2b2f3a", hair="#3a2414", expr=expr, counter=False, z=z, skin="#e8b48c")
    if bag: box(n + "_bag", (1.2, .6, 1.4), (0, .8, -1.6), mat("sbag", hexc("#2a6ad8"), rough=.6), .15, parent=ch.head)
    return ch

def ines6(n, x, y, rot, expr="content", z=0.0):
    return actor(n, "crush", x, y, rot, top="#8a4ad8", bot="#2b2f3a", hair="#3a2414", expr=expr, counter=False, z=z, skin="#e8b48c")

def mom6(n, x, y, rot, expr="smile", z=0.0):
    return actor(n, "mom", x, y, rot, top="#2a8a6a", bot="#3a3a5a", hair="#3a2414", expr=expr, counter=False, z=z, skin="#e8b48c")

def dad6(n, x, y, rot, expr="content", z=0.0):
    return actor(n, "dad", x, y, rot, top="#3a5aa8", bot="#2f2f3a", hair="#2a1d12", expr=expr, counter=False, z=z, skin="#e8b48c")

def postman(n, x, y, rot, expr="content", z=0.0):
    ch = actor(n, "dad", x, y, rot, top="#2a4a9a", bot="#1e2a50", hair="#5a3a22", expr=expr, counter=False, z=z, skin="#c68a5c")
    C = mat("pcap", hexc("#1e2a50"), rough=.5); Y = mat("pyel", hexc("#f2c12e"), rough=.5)
    box(n + "_cap", (1.75, 1.65, .45), (0, 0, .95), C, .15, parent=ch.head); box(n + "_visor", (1.3, .7, .1), (0, -1.0, .78), C, .04, parent=ch.head)
    box(n + "_capb", (1.78, 1.68, .14), (0, 0, .78), Y, .04, parent=ch.head)
    box(n + "_badge", (.45, .05, .45), (.45, -.68, -1.3), Y, .02, parent=ch.head)
    box(n + "_sack", (1.1, .7, 1.3), (1.25, .95, -2.4), mat("psack", hexc("#8a5a2a"), rough=.7), .18, parent=ch.head)
    return ch

def postiere(n, x, y, rot, expr="smile", z=0.0):
    ch = actor(n, "grandma", x, y, rot, top="#2a4a9a", bot="#1e2a50", expr=expr, counter=False, z=z,
               hide=("gm_needle", "gm_knit", "gm_yarn"))
    return ch

def teacher(n, x, y, rot, expr="smile", z=0.0):
    ch = actor(n, "mom", x, y, rot, top="#c84a4a", bot="#3a3a4a", hair="#8a8a8a", expr=expr, counter=False, z=z, skin="#f0c9a4")
    G = mat("tglass", hexc("#1a1a1a"), rough=.3)
    for sx in (-1, 1):
        cx = sx * .3
        box(f"{n}_glt{sx}", (.44, .05, .05), (cx, -.68, .27), G, .01, parent=ch.head); box(f"{n}_glb{sx}", (.44, .05, .05), (cx, -.68, -.07), G, .01, parent=ch.head)
        box(f"{n}_gll{sx}", (.05, .05, .38), (cx - .2, -.68, .1), G, .01, parent=ch.head); box(f"{n}_glr{sx}", (.05, .05, .38), (cx + .2, -.68, .1), G, .01, parent=ch.head)
    box(f"{n}_glbr", (.2, .05, .04), (0, -.68, .2), G, .01, parent=ch.head)
    return ch

def grandpa6(n, x, y, rot, expr="smile", z=0.0):
    return actor(n, "grandpa", x, y, rot, top="#6a4a3a", bot="#4a3a2a", expr=expr, counter=False, z=z)

# ------------------------------------------------------------------ props
def sheet(n, loc, tex, w=2.0, rot=(90, 0, 0), emit=.05, parent=None):
    """A sheet of paper (thin card with an image)."""
    o = core.card(n, w, w * 1.375, loc, core.img_mat(n + "_m", tex, emit=emit), facing="-Y")
    o.rotation_euler = tuple(math.radians(a) for a in rot)
    if parent: o.parent = parent
    return o

def bicycle(n, x, y, rot=0, col="#2a4a9a"):
    r = core.empty(n, (x, y, 0), rot=(0, 0, rot))
    F = mat("bikef" + col, hexc(col), rough=.3, metal=.3); K = mat("bikek", hexc("#141414"), rough=.6); C = mat("chrome6", hexc("#d8d8dc"), rough=.15, metal=1)
    for k, xx in enumerate((-2.2, 2.2)):
        t = cyl(f"{n}_w{k}", 1.3, .25, (xx, 0, 1.3), K, 24, rot=(90, 0, 0)); t.parent = r
        h = cyl(f"{n}_h{k}", .25, .3, (xx, 0, 1.3), C, 12, rot=(90, 0, 0)); h.parent = r
    for (a, b) in (((-2.2, 1.3), (0, 2.8)), ((0, 2.8), (2.2, 1.3)), ((0, 2.8), (1.6, 3.2)), ((-.4, 1.4), (0, 2.8))):
        dx, dz = b[0] - a[0], b[1] - a[1]; L = math.hypot(dx, dz)
        o = cyl(f"{n}_f{a}{b}", .12, L, ((a[0] + b[0]) / 2, 0, (a[1] + b[1]) / 2), F, 8, rot=(0, math.degrees(math.atan2(dx, dz)), 0)); o.parent = r
    box(n + "_seat", (.9, .5, .2), (-.2, 0, 3.0), K, .08, parent=r); box(n + "_bar", (.2, 1.6, .15), (1.7, 0, 3.4), K, .05, parent=r)
    bell = sphere(n + "_bell", .22, (1.7, .55, 3.5), C, scale=(1, 1, .6)); bell.parent = r
    box(n + "_basket", (1.0, 1.0, .7), (2.5, 0, 2.8), mat("bikebsk", hexc("#a07a4a"), rough=.8), .1, parent=r)
    return r

def cup(n, loc, col="#f6f6f6"):
    o = cyl(n, .35, .55, loc, mat("cup" + col, hexc(col), rough=.2, coat=.5), 16)
    h = box(n + "_h", (.12, .1, .35), (loc[0] + .42, loc[1], loc[2]), mat("cup" + col, hexc(col), rough=.2), .05); h.parent = o; h.location = (.42, 0, 0)
    return o

def shards(n, center, k=7, col="#f6f6f6", spread=1.2, seed=1):
    rng = random.Random(seed); out = []
    for i in range(k):
        out.append(box(f"{n}{i}", (rng.uniform(.15, .35), rng.uniform(.15, .3), .06), (center[0] + rng.uniform(-spread, spread), center[1] + rng.uniform(-spread, spread), center[2]),
                       mat("cup" + col, hexc(col), rough=.2), .02, rot=(0, 0, rng.uniform(0, 180))))
    return out

def desk_lamp(n, loc, on=True):
    B = mat("dl_b", hexc("#2a2a2a"), rough=.4, metal=.5)
    cyl(n + "_base", .6, .15, (loc[0], loc[1], loc[2] + .07), B, 16)
    cyl(n + "_arm", .07, 1.8, (loc[0], loc[1], loc[2] + 1.0), B, 8)
    sh = cyl(n + "_sh", .6, .7, (loc[0], loc[1] - .3, loc[2] + 1.9), mat("dl_s", hexc("#e8b830"), rough=.4), 16, rot=(60, 0, 0))
    if on:
        sphere(n + "_bulb", .22, (loc[0], loc[1] - .55, loc[2] + 1.6), mat("dl_l", hexc("#fff2c0"), emit=hexc("#ffe0a0"), estr=12))
        light(n + "_l", "POINT", (loc[0], loc[1] - .7, loc[2] + 1.4), 60, hexc("#ffc880"), .2)

def family_table(n="ft"):
    """Kitchen table with 4 chairs; family sits around it (table centre at (0, 3, 3))."""
    T = mat(n + "_tab", hexc("#b07a4a"), rough=.5)
    box(n + "_tt", (7, 4.4, .3), (0, 3, 3.0), T, .05)
    for sx in (-3, 3):
        for sy in (1.2, 4.8): box(f"{n}_tl{sx}{sy}", (.3, .3, 2.9), (sx, sy, 1.45), T, .02)
    box(n + "_cloth", (5, 3, .05), (0, 3, 3.18), mat(n + "_cl", hexc("#e8e2d0"), rough=.8), .01)

def bedroom6():
    bedroom4(win_view=True, lamp=False)

def post_office(n="po"):
    """Post-office interior: counter along +Y (reuses the bakery shell), yellow signs, metal shutter, 'ARCHIVES' door."""
    import rbakery as RB
    RB.interior(n)
    for o in list(bpy.data.objects):
        if o.name.startswith((n + "_cp", n + "_sb")): bpy.data.objects.remove(o, do_unlink=True)
    PK = mat("parcel", hexc("#b8894a"), rough=.8); TP = mat("ptape", hexc("#e8d8b0"), rough=.6)
    for k in range(3):
        for j in range(5):
            w = .9 + (j * 7 + k * 3) % 4 * .25
            box(f"{n}_pk{k}{j}", (w * 1.6, 1.1, w), (-12 + j * 2.8, 32.6, 6.15 + k * 3 + w / 2), PK, .05)
    for k in range(4):
        box(f"{n}_lt{k}", (.9, 1.3, .06), (.3 - k * .1, 2 + k * 5.5, 3.13), mat("lett", hexc("#f6f2e6"), rough=.6), .01)
        box(f"{n}_bx{k}", (1.4, 1.2, 1.0), (-.2, 4.5 + k * 5.5, 3.6), PK, .05)
    core.card(n + "_sign", 12, 2.2, (0, 33.6, 16.5), core.img_mat("po_sign", tex_sign("BUREAU DE POSTE", bg=(242, 193, 46), fg=(30, 40, 90), border=(30, 40, 90), size=110), emit=.3))
    for k in range(6): box(f"{n}_pb{k}", (.6, 1.2, .8), (12.6, 2 + k * 1.6, 9.5), mat("pob", hexc("#c8a060"), rough=.7), .05)
    door = box(n + "_door", (.3, 5, 9), (19.6, 22, 4.5), mat("po_door", hexc("#5a3a22"), rough=.6), .05)
    core.card(n + "_arch", 4.2, 1.6, (19.3, 22, 7.2), core.img_mat("po_arch", tex_sign("ARCHIVES", bg=(250, 246, 236), fg=(180, 30, 30), border=(180, 30, 30), size=120), emit=.3), facing="-X")
    core.card(n + "_arch2", 4.2, .9, (19.3, 22, 5.9), core.img_mat("po_arch2", tex_sign("INTERDIT AUX ENFANTS", w=1000, h=220, bg=(180, 30, 30), fg=(255, 255, 255), border=(180, 30, 30), size=80), emit=.3), facing="-X")
    return door

def shutter(n, x, y0, y1, z_top, z_open, z_closed, nf, f0, f1):
    """Corrugated metal shutter over the counter, coming down between frames f0 and f1."""
    S = mat(n + "_m", hexc("#9aa0a8"), rough=.35, metal=.8)
    r = core.empty(n, (x, (y0 + y1) / 2, z_open))
    for k in range(14): box(f"{n}_s{k}", (.25, y1 - y0, .55), (0, 0, k * .6), S, .05, parent=r)
    for f, z in ((1, z_open), (f0, z_open), (f1, z_closed), (nf, z_closed)):
        r.location.z = z; r.keyframe_insert("location", frame=f)
    return r
