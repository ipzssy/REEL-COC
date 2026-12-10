"""Vidéo 5 (originale) « La maison qui rétrécit » : décors, accessoires, personnages. Importé par anim_v5.py dans Blender."""
import os, math, random
from v4kit import *            # v3kit + r3kit + anim helpers, plaza, car, bed, nightlook, ...
from PIL import Image, ImageDraw

V5 = "/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/v5tex"; os.makedirs(V5, exist_ok=True)
DUSK = "#ffb27a"

# ------------------------------------------------------------------ textures
def tex_ruler(p=None):
    p = p or f"{V5}/ruler.png"
    if os.path.exists(p): return p
    W, H = 240, 1400; im = Image.new("RGB", (W, H), (246, 214, 60)); d = ImageDraw.Draw(im)
    for k in range(0, 141):
        y = H - 20 - k * 9.6; L = 120 if k % 10 == 0 else (70 if k % 5 == 0 else 40)
        d.line((0, y, L, y), fill=(30, 30, 30), width=5 if k % 10 == 0 else 3)
        if k % 10 == 0 and k: d.text((150, y), str(k), font=ftt(54), fill=(30, 30, 30), anchor="lm")
    im.save(p); return p

def tex_sign(txt, p=None, w=900, h=360, bg=(250, 246, 236), fg=(30, 30, 30), size=120, border=(30, 30, 30)):
    p = p or f"{V5}/sign_{''.join(c for c in txt if c.isalnum())}.png"
    if os.path.exists(p): return p
    im = Image.new("RGB", (w, h), bg); d = ImageDraw.Draw(im); d.rectangle((10, 10, w - 10, h - 10), outline=border, width=14)
    s = size
    while ftt(s).getlength(txt) > w - 80 and s > 40: s -= 6
    d.text((w / 2, h / 2), txt, font=ftt(s), fill=fg, anchor="mm"); im.save(p); return p

def tex_cardboard(p=None, w=1024, h=1024, seed=1):
    p = p or f"{V5}/carton{seed}.png"
    if os.path.exists(p): return p
    rng = random.Random(seed); im = Image.new("RGB", (w, h), (176, 132, 84)); d = ImageDraw.Draw(im)
    for x in range(0, w, 18): d.line((x, 0, x, h), fill=(160, 118, 72), width=6)          # corrugation
    for k in range(60):
        x = rng.randint(0, w); y = rng.randint(0, h); d.line((x, y, x + rng.randint(-60, 60), y + rng.randint(-8, 8)), fill=(140, 100, 60), width=2)
    d.rectangle((0, 0, w, 24), fill=(150, 108, 64)); im.save(p); return p

def tex_painted_window(p=None):
    """Plaster wall with a window PAINTED on it, a torn corner showing cardboard underneath."""
    p = p or f"{V5}/fauxwin.png"
    if os.path.exists(p): return p
    W, H = 1000, 1000; im = Image.new("RGB", (W, H), (236, 214, 176)); d = ImageDraw.Draw(im)
    rng = random.Random(3)
    for k in range(400):                                                         # brush strokes on the plaster
        x = rng.randint(0, W); y = rng.randint(0, H); c = 226 + rng.randint(-10, 10)
        d.line((x, y, x + rng.randint(20, 70), y + rng.randint(-4, 4)), fill=(c, c - 22, c - 60), width=3)
    d.rectangle((300, 180, 700, 780), fill=(246, 246, 240))                        # frame
    d.rectangle((330, 210, 670, 750), fill=(70, 120, 190))                         # flat painted glass
    d.line((500, 210, 500, 750), fill=(246, 246, 240), width=22); d.line((330, 470, 670, 470), fill=(246, 246, 240), width=22)
    d.polygon([(340, 220), (420, 220), (340, 330)], fill=(150, 190, 235))          # painted reflection
    d.rectangle((280, 780, 720, 820), fill=(200, 190, 170))                        # sill
    d.polygon([(700, 640), (1000, 560), (1000, 1000), (760, 1000)], fill=(176, 132, 84))  # torn corner
    for x in range(720, 1000, 18): d.line((x, 600, x, 1000), fill=(156, 114, 70), width=6)
    d.line([(700, 640), (1000, 560)], fill=(250, 240, 220), width=10); d.line([(700, 640), (760, 1000)], fill=(250, 240, 220), width=10)
    im.save(p); return p

def tex_facade_patch(p=None):
    """Plaster wall with a hand-sized peeled patch showing cardboard (touch close-up)."""
    p = p or f"{V5}/patch.png"
    if os.path.exists(p): return p
    W, H = 1000, 1000; rng = random.Random(5)
    def plaster():
        im = Image.new("RGB", (W, H), (236, 214, 176)); d = ImageDraw.Draw(im)
        for k in range(500):
            x = rng.randint(0, W); y = rng.randint(0, H); c = 226 + rng.randint(-10, 10)
            d.line((x, y, x + rng.randint(20, 70), y + rng.randint(-4, 4)), fill=(c, c - 22, c - 60), width=3)
        return im
    wall = plaster(); card = Image.new("RGB", (W, H), (176, 132, 84)); dc = ImageDraw.Draw(card)
    for x in range(0, W, 18): dc.line((x, 0, x, H), fill=(156, 114, 70), width=6)
    poly = [(380, 330), (640, 300), (700, 560), (520, 700), (340, 600)]
    m = Image.new("L", (W, H), 0); ImageDraw.Draw(m).polygon(poly, fill=255)
    wall.paste(card, (0, 0), m); ImageDraw.Draw(wall).line(poly + [poly[0]], fill=(250, 240, 220), width=12)
    wall.save(p); return p

# ------------------------------------------------------------------ characters
def malo(n, x, y, rot, expr="worried", z=0.0, bag=False):
    """Léo, the boy of this story (blue hoodie, orange cap of hair)."""
    ch = actor(n, "bestie", x, y, rot, top="#2a9a8a", bot="#2b2f3a", hair="#c86a2a", expr=expr, counter=False, z=z, skin="#f0c9a4")
    if bag: box(n + "_bag", (1.2, .6, 1.4), (0, .8, -1.6), mat("mbag", hexc("#f2b51e"), rough=.6), .15, parent=ch.head)
    return ch

def maman(n, x, y, rot, expr="content", z=0.0, haircut=False, sash=False):
    ch = actor(n, "mom", x, y, rot, top="#e0567a", bot="#3a3a5a", hair="#5a2a14", expr=expr, counter=False, z=z, skin="#f0c9a4")
    if haircut:                                    # the new, very bold haircut: tall orange block
        H = mat("cut_or", hexc("#ff7a1a"), rough=.5)
        box(n + "_cut", (2.2, 2.0, 2.4), (0, 0, 1.9), H, .35, parent=ch.head)
        box(n + "_cut2", (1.2, 1.2, 1.2), (.4, 0, 3.4), H, .3, rot=(0, 20, 0), parent=ch.head)
    if sash: tricolor_sash(n, ch)
    return ch

def tricolor_sash(n, ch):
    for k, c in enumerate(("#2a4aa8", "#f4f4f4", "#d8282a")):
        box(f"{n}_sash{k}", (.42, .08, 3.6), (-.42 + k * .42, -.92, -2.6), mat("sash" + c, hexc(c), rough=.5), .02, rot=(0, 38, 0), parent=ch.head)

def le_maire(n, x, y, rot, expr="grin", z=0.0):
    return actor(n, "mayor", x, y, rot, top="#1e2230", bot="#1e2230", expr=expr, counter=False, z=z, hide=("mayor_steel",))

def kid(n, x, y, rot, seed, expr="content", z=0.0):
    rng = random.Random(seed)
    return actor(n, rng.choice(["bestie", "crush"]), x, y, rot, top=rng.choice(["#d84a3a", "#3a8a4a", "#e8a23a", "#5a4ab0", "#2a8ab0", "#b04a8a"]),
                 bot=rng.choice(["#2f3a5a", "#3a3a3a", "#5a4a3a"]), hair=rng.choice(["#2a1a12", "#c88a3a", "#151010", "#8a3a1a"]),
                 expr=expr, counter=False, z=z, skin=rng.choice(["#f0c9a4", "#c68a5c", "#8a5a3a", "#e8b48c"]))

# ------------------------------------------------------------------ houses
STREET_Y0 = -40
LEO = (1, 26)              # Léo's tiny house position (street, door toward -X)

def scaled_house(n, loc, rot, s, w=20, d=11, floors=2, tint="#f6e4bd", seed=0):
    r = RH.house(n, loc, rot, w, d, floors, tint, seed=seed, door_side=.4); r.scale = (s, s, s); return r

def keyscale(ob, frames_vals):
    for f, s in frames_vals:
        ob.scale = (s, s, s); ob.keyframe_insert("scale", frame=f)

def lies_street(leo_s=.2, mansion=True, n=7, wide=True):
    """The street: houses of very different sizes (lies), Léo's tiny one, the mayor's 6-storey mansion at the end (+Y)."""
    ground(); road(-22, -400, -22, 400, 18); walkway(-9.5, -400, -9.5, 400, 7)
    box("curb", (0.6, 800, 0.5), (-13.2, 0, .25), mat("curbm", hexc("#d9d6cf"), rough=.6), .05)
    sizes = [.92, .7, .82, None, .55, .78, .64]
    tints = ["#f6e4bd", "#f3ddb3", "#e8c9a0", "#f8ead0", "#d9a07a", "#f0dcb4", "#e2d0b0"]
    houses = {}
    for i in range(n):
        y = STREET_Y0 + i * 22
        if i == 3: houses["leo"] = scaled_house("leo_h", (LEO[0], y, 0), -90, leo_s, tint="#9ad0e8", seed=31); continue
        houses[i] = scaled_house(f"hs{i}", (1, y, 0), -90, sizes[i % len(sizes)], tint=tints[i % len(tints)], seed=i + 3)
    if mansion: houses["mansion"] = mansion_facade()
    street_props(-12.5, -40, 200, 28, 1); red_roofs()
    return houses

MANSION = (1, 128)
def mansion_facade(n="mn", fallen=0.0, show_back=True):
    """6-storey 'house' that is only a cardboard facade on wooden props, with a doghouse-size cabin behind."""
    x, y = MANSION
    piv = core.empty(n + "_piv", (x - .6, y, 0))                       # hinge at the base of the street side
    fac = RH.house(n + "_f", (0, 0, 0), -90, 24, 1.2, 6, "#f3ddb3", seed=77, door_side=0, chimney=False)
    fac.parent = piv; fac.location = (.6, 0, 0)
    piv.rotation_euler.y = math.radians(-fallen * 88)
    if show_back:
        W = mat("mn_wood", hexc("#9a6a3a"), rough=.7)
        for k in range(5):                                             # diagonal props holding the facade
            yy = y - 10 + k * 5
            box(f"{n}_pr{k}", (.5, .5, 44), (x + 9, yy, 21), W, .05, rot=(0, -26, 0))
            box(f"{n}_ft{k}", (1.6, 1.6, .6), (x + 18.5, yy, .3), W, .05)
        cabin(n + "_cab", x + 7, y)
    return piv

def cabin(n, x, y, s=1.0, light_on=True):
    W = mat("cab_w", hexc("#b07a4a"), rough=.7); R = mat("cab_r", hexc("#7a3a2a"), rough=.6)
    r = core.empty(n, (x, y, 0)); r.scale = (s, s, s)
    box(n + "_b", (3.4, 3.0, 2.6), (0, 0, 1.3), W, .1, parent=r)
    bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=2.8, depth=1.6, location=(0, 0, 3.4), rotation=(0, 0, math.radians(45)))
    o = bpy.context.active_object; o.name = n + "_roof"; o.data.materials.append(R); o.parent = r; o.scale = (1.0, .9, 1)
    box(n + "_door", (.1, 1.0, 1.4), (-1.72, 0, .7), mat("cab_d", hexc("#3a2414"), rough=.6), .02, parent=r)
    if light_on:
        box(n + "_win", (.1, .8, .6), (-1.72, -1.0, 1.7), mat("cab_wl", hexc("#ffd890"), emit=hexc("#ffd890"), estr=5), .02, parent=r)
        light(n + "_l", "POINT", (x - 2.4, y - 1.0, 1.8), 40, hexc("#ffc070"), .3)
    return r

def shoebox_house(n, x, y, rot=0):
    """The mayor's real home: a house the size of a shoebox (a bit taller than his knees)."""
    return scaled_house(n, (x, y, 0), rot, .12, w=20, d=11, floors=1, tint="#f3ddb3", seed=91)

def podium(n="pod", banner="ÉLECTIONS"):
    box(n + "_pl", (16, 9, 1.6), (0, 6, .8), mat("pod", hexc("#1e3a8a"), rough=.6), .1)
    box(n + "_desk", (3.2, 1.6, 3.4), (0, 3.4, 3.3), mat("podd", hexc("#f4f4f4"), rough=.5), .1)
    core.card(n + "_ban", 15, 3.2, (0, 9.6, 9.5), core.img_mat("ban_" + banner, tex_sign(banner, bg=(30, 58, 138), fg=(255, 255, 255), border=(216, 40, 42), size=150), emit=.4))
    for sx in (-1, 1): cyl(f"{n}_pole{sx}", .18, 10, (sx * 7.5, 9.8, 5), mat("podp", hexc("#c9c9c9"), metal=.7, rough=.3), 10)
    cyl(n + "_mic", .06, 1.4, (0, 3.0, 5.6), mat("mic", hexc("#1a1a1a"), rough=.3, metal=.6), 8)
    sphere(n + "_mich", .22, (0, 3.0, 6.4), mat("micg", hexc("#3a3a3a"), rough=.4, metal=.7), scale=(1, 1, 1.3))
    for k, c in enumerate(("#2a4aa8", "#f4f4f4", "#d8282a")):
        box(f"{n}_fl{k}", (1.6, .05, 2.4), (-6.2 + k * 1.6, 9.7, 13.2), mat("fl" + c, hexc(c), rough=.6), .01)

def home_room(n="hr", tiny=True, table=True):
    """Léo's home inside: low ceiling when the house is tiny, kitchen table, warm lamp."""
    Wl = mat(n + "_wall", hexc("#f0d9b0"), rough=.85); Fl = mat(n + "_floor", hexc("#a0683a"), rough=.6)
    h = 7.0 if tiny else 14.0
    box(n + "_floor", (30, 30, .4), (0, 0, -.2), Fl, 0); box(n + "_back", (30, .4, h), (0, 10, h / 2), Wl, 0)
    box(n + "_left", (.4, 30, h), (-10, 0, h / 2), Wl, 0); box(n + "_right", (.4, 30, h), (10, 0, h / 2), Wl, 0)
    box(n + "_ceil", (30, 30, .4), (0, 0, h + .2), mat(n + "_c", hexc("#e8d2a8"), rough=.8), 0)
    if table:
        T = mat(n + "_tab", hexc("#b07a4a"), rough=.5)
        box(n + "_tt", (7, 4, .3), (0, 3, 3.0), T, .05)
        for sx in (-3, 3):
            for sy in (1.4, 4.6): box(f"{n}_tl{sx}{sy}", (.3, .3, 2.9), (sx, sy, 1.45), T, .02)
        cyl(n + "_plate1", .7, .08, (-1.6, 3, 3.2), mat("plate", hexc("#f6f6f6"), rough=.2), 24)
        cyl(n + "_plate2", .7, .08, (1.6, 3, 3.2), mat("plate", hexc("#f6f6f6"), rough=.2), 24)
    cyl(n + "_lamp", .8, .6, (0, 3, h - .6), mat(n + "_lm", hexc("#ffe2a0"), emit=hexc("#ffd080"), estr=4), 16)
    light(n + "_ll", "POINT", (0, 3, h - 1.2), 260, hexc("#ffc070"), .8)
    box(n + "_win", (5, .3, 3.4), (5, 9.8, h * .55), mat(n + "_wn", hexc("#1a2850"), emit=hexc("#2a3a78"), estr=1.0), .05)

def schoolyard(n="sy"):
    ground("#4fae3a")
    box(n + "_yard", (70, 50, .2), (0, 10, .02), mat("yard", hexc("#b8b0a2"), rough=.9), 0)
    RH.house(n + "_school", (0, 40, 0), 0, 50, 14, 2, "#f2e6c8", seed=41, door_side=0)
    core.card(n + "_sign", 14, 2.6, (0, 32.8, 17.5), core.img_mat("ecole", tex_sign("ÉCOLE", bg=(250, 246, 236), size=150), emit=.2))
    W = mat("bench", hexc("#7a4a2a"), rough=.6)
    box(n + "_bench", (6, 1.6, .4), (-14, -2, 2.0), W, .05); box(n + "_bl1", (.4, 1.4, 2), (-16.5, -2, 1), W, .02); box(n + "_bl2", (.4, 1.4, 2), (13.5 - 25, -2, 1), W, .02)
    TW.tree(n + "_tr", (-22, 6, 0), 1.2, seed=3)
