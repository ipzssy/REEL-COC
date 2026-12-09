"""Baron Pistache (ref3) kit: textures, characters, sets. Imported by anim_r3.py (inside Blender)."""
import os, math, random
from anim import *
import anim as A
from rbx import cast as CAST
from PIL import Image, ImageDraw, ImageFont, ImageFilter

R3 = "/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/r3tex"; os.makedirs(R3, exist_ok=True)
FONT = "/tmp/claude-0/s/047975074569/scratchpad/bl/mont800.ttf"
FONT9 = "/root/.fonts/mont900.ttf" if os.path.exists("/root/.fonts/mont900.ttf") else FONT
YEL = "#e8b02a"; GREEN_SUIT = "#7fc24a"; PINK = "#e0479a"; JELLY = "#d01a2a"
CUTS3 = json.load(open("/tmp/claude-0/s/047975074569/scratchpad/ref3/cuts.json"))
def dur3(i): return CUTS3[i + 1] - CUTS3[i]
def nfr3(ids): return sum(dur3(i) for i in ids)

# ------------------------------------------------------------------ textures
def ftt(sz, bold=True): return ImageFont.truetype(FONT9 if bold else FONT, sz)

def tex_smiley(p=R3 + "/smiley.png", size=512, bg=(0, 0, 0, 0)):
    if os.path.exists(p): return p
    im = Image.new("RGBA", (size, size), bg); d = ImageDraw.Draw(im); c = size / 2
    d.ellipse((8, 8, size - 8, size - 8), fill=(236, 172, 40, 255), outline=(170, 110, 20, 255), width=14)
    d.ellipse((c - 120, c - 110, c - 60, c - 20), fill=(40, 22, 6, 255)); d.ellipse((c + 60, c - 110, c + 120, c - 20), fill=(40, 22, 6, 255))
    d.arc((c - 150, c - 120, c + 150, c + 150), 25, 155, fill=(40, 22, 6, 255), width=30)
    im.save(p); return p

def tex_card(txt, p, w=900, h=560, bg=(18, 16, 14), fg=(242, 190, 50), border=(242, 190, 50), size=230):
    if os.path.exists(p): return p
    im = Image.new("RGB", (w, h), bg); d = ImageDraw.Draw(im)
    d.rectangle((14, 14, w - 14, h - 14), outline=border, width=16)
    d.text((w / 2, h / 2), txt, font=ftt(size), fill=fg, anchor="mm"); im.save(p); return p

def tex_bill(amount, p):
    if os.path.exists(p): return p
    im = Image.new("RGB", (700, 400), (250, 250, 247)); d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 700, 90), fill=(214, 32, 40)); d.text((350, 45), "À PAYER", font=ftt(60), fill="white", anchor="mm")
    d.text((350, 230), amount, font=ftt(110), fill=(30, 30, 30), anchor="mm")
    for k in range(4): d.line((60, 310 + k * 18, 640, 310 + k * 18), fill=(200, 200, 200), width=6)
    im.save(p); return p

def tex_clock(p=R3 + "/clock.png", label=None):
    if label: p = p.replace(".png", "_" + label + ".png")
    if os.path.exists(p): return p
    S = 1024; im = Image.new("RGB", (S, S), (243, 228, 196)); d = ImageDraw.Draw(im); c = S / 2
    d.ellipse((10, 10, S - 10, S - 10), outline=(190, 140, 50), width=26)
    rom = ["XII", "I", "II", "III", "IIII", "V", "VI", "VII", "VIII", "IX", "X", "XI"]
    for k, r in enumerate(rom):
        a = math.radians(k * 30 - 90); x = c + math.cos(a) * 390; y = c + math.sin(a) * 390
        d.text((x, y), r, font=ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf", 96) if os.path.exists("/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf") else ftt(90), fill=(30, 22, 12), anchor="mm")
    if label: d.text((c, c - 200), label, font=ftt(80), fill=(30, 22, 12), anchor="mm")
    im.save(p); return p

DEBTORS = ["NGUYEN", "MERCIER", "DIALLO", "PETIT", "BERNARD", "MARTIN", "LEROY", "GARCIA", "ROUX", "FAURE", "BLANC", "MOREAU", "SIMON", "LAURENT",
           "DUBOIS", "LEFEVRE", "MICHEL", "DAVID", "BERTRAND", "ROBERT", "RICHARD", "DURAND", "BONNET", "FRANCOIS", "MALIK", "ODETTE"]
def tex_debt_wall(p=R3 + "/debtwall.png"):
    if os.path.exists(p): return p
    W, H = 2048, 2048; rng = random.Random(3)
    im = Image.new("RGB", (W, H), (150, 104, 64)); d = ImageDraw.Draw(im)
    for k in range(6000): x, y = rng.randrange(W), rng.randrange(H); d.point((x, y), fill=(120 + rng.randrange(40), 84 + rng.randrange(30), 50))
    pins = []
    for row in range(7):
        for col in range(6):
            x = 60 + col * 330 + rng.randint(-20, 20); y = 360 + row * 240 + rng.randint(-15, 15)
            d.rectangle((x, y, x + 280, y + 200), fill=(246, 242, 232), outline=(200, 190, 170), width=3)
            d.text((x + 140, y + 40), "DETTE", font=ftt(40), fill=(200, 30, 30), anchor="mm")
            d.text((x + 140, y + 95), rng.choice(DEBTORS), font=ftt(38), fill=(30, 30, 30), anchor="mm")
            d.text((x + 140, y + 155), f"{rng.randint(8, 95)} 000 €", font=ftt(42), fill=(30, 30, 30), anchor="mm")
            pins.append((x + 140, y + 12)); d.ellipse((x + 130, y + 2, x + 150, y + 22), fill=(210, 20, 20))
    # the Baron's card on top
    d.rectangle((520, 40, 1530, 300), fill=(250, 246, 236), outline=(210, 20, 20), width=10)
    d.text((1025, 105), "BARON PISTACHE", font=ftt(78), fill=(210, 20, 20), anchor="mm")
    d.text((1025, 215), "300 000 000 €", font=ftt(110), fill=(20, 20, 20), anchor="mm")
    for (x, y) in pins: d.line((1025, 290, x, y), fill=(205, 20, 25), width=5)
    im.save(p); return p

def tex_number(n, p=None):
    p = p or R3 + f"/num_{n}.png"
    if os.path.exists(p): return p
    im = Image.new("RGB", (420, 300), (246, 244, 238)); d = ImageDraw.Draw(im)
    d.rounded_rectangle((10, 10, 410, 290), 40, outline=(20, 20, 20), width=18)
    d.text((210, 150), n, font=ftt(190), fill=(20, 20, 20), anchor="mm"); im.save(p); return p

def tex_neon(txt, p, col=(255, 80, 190)):
    if os.path.exists(p): return p
    W, H = 1600, 700; im = Image.new("RGB", (W, H), (230, 120, 190)); g = Image.new("RGB", (W, H), (0, 0, 0)); gd = ImageDraw.Draw(g)
    lines = txt.split("\n"); fs = [ftt(150), ftt(210)]
    for k, l in enumerate(lines): gd.text((W / 2, 200 + k * 260), l, font=fs[min(k, 1)], fill=(255, 255, 255), anchor="mm")
    g2 = g.filter(ImageFilter.GaussianBlur(14)); import numpy as np
    out = np.clip(np.asarray(im, float) * .9 + np.asarray(g2, float) * .8 + np.asarray(g, float) * .6, 0, 255).astype("uint8")
    Image.fromarray(out).save(p); return p

def card_mat(name, path, emit=0.0):
    return core.img_mat(name, path, emit=emit) if emit else core.img_mat(name, path)

# ------------------------------------------------------------------ characters
def afro(ch, col="#151010"):
    H = mat("afro" + col, hexc(col), rough=.75); rng = random.Random(len(ch.name))
    for k in range(26):
        a = rng.uniform(0, 2 * math.pi); b = rng.uniform(.15, 1.25)
        x = math.cos(a) * .62 * math.sin(b); y = math.sin(a) * .62 * math.sin(b); z = .58 + .42 * math.cos(b)
        sphere(f"{ch.name}_af{k}", rng.uniform(.2, .27), (x, y + .05, z), H, seg=10, parent=ch.head)

def malik(n, x, y, rot, outfit="red", expr="content", num="044", z=0.0):
    if outfit == "red": ch = actor(n, "host", x, y, rot, top="#d81e28", bot="#25262e", hair="#151010", expr=expr, counter=False, z=z, skin="#8a5232")
    else: ch = actor(n, "host", x, y, rot, top=YEL, bot=YEL, hair="#151010", expr=expr, counter=False, z=z, skin="#8a5232")
    afro(ch)
    if outfit != "red": numbers(ch, num)
    return ch

def player(n, x, y, rot, num, role="dad", skin=None, expr="worried", hair="#2a1d12", z=0.0):
    ch = actor(n, role, x, y, rot, top=YEL, bot=YEL, hair=hair, expr=expr, counter=False, skin=skin, z=z,
               hide=("gm_needle", "gm_knit", "gm_yarn", "gm_pearl", "apron", "mayor_sash", "mayor_gold", "luna_tie", "luna_clip"))
    numbers(ch, num); return ch

def numbers(ch, num):
    m = card_mat("num" + num, tex_number(num))
    core.card(ch.name + "_nb", 1.0, .72, (0, .64, -1.95), m, facing="+Y", parent=ch.head)
    core.card(ch.name + "_nf", .42, .3, (.28, -.62, -1.25), m, facing="-Y", parent=ch.head)

def odette(n, x, y, rot, outfit="yellow", expr="smug", z=0.0):
    top = YEL if outfit == "yellow" else "#c0141e"
    ch = actor(n, "grandma", x, y, rot, top=top, bot=top, hair="#c9c6c0", expr=expr, counter=False, z=z,
               hide=("gm_needle", "gm_knit", "gm_yarn", "gm_pearl"))
    if outfit == "yellow": numbers(ch, "001")
    return ch

def baron(n, x, y, rot, mask=True, expr="grin", z=0.0, suit=GREEN_SUIT):
    ch = actor(n, "mayor", x, y, rot, top=suit, bot=suit, hair="#4a2c16", expr=expr, counter=False, z=z, skin="#a8683e",
               hide=("mayor_hat", "mayor_stache", "mayor_sash", "mayor_gold", "mayor_steel"))
    box(n + "_tie", (.16, .05, .9), (0, -.6, -1.35), mat("btie", hexc("#c0141e"), rough=.5), .02, parent=ch.head)
    if mask:
        sm = core.img_mat("smiley_m", tex_smiley(), emit=1.2)
        core.card(n + "_mask", 1.18, 1.18, (0, -.62, 0.0), sm, facing="-Y", parent=ch.head)
        light(n + "_mglow", "POINT", (0, -1.4, 0), 60, hexc("#ffc040"), .3, parent=ch.head) if "parent" in light.__code__.co_varnames else None
    return ch

def guard(n, x, y, rot, expr="smug"):
    ch = actor(n, "dad", x, y, rot, top=PINK, bot=PINK, hair="#151010", expr=expr, counter=False, skin="#8a5232")
    box(n + "_sg", (1.0, .1, .22), (0, -.62, .12), mat("sungl", hexc("#0a0a0a"), rough=.1), .05, parent=ch.head)
    return ch

# ------------------------------------------------------------------ props
def limo(n, x, y, rot=0, col=PINK, gold=False, length=30):
    r = core.empty(n, (x, y, 0), rot=(0, 0, rot))
    B = mat("limo" + col, hexc(col), rough=.18, metal=.5 if gold else .0, coat=.8)
    G = mat("limog", hexc("#1a1c22"), rough=.05); W = mat("wheel", hexc("#151515"), rough=.6); C = mat("chrome", hexc("#d8d8dc"), rough=.15, metal=1)
    box(n + "_b", (length, 6.4, 3.0), (0, 0, 2.6), B, 1.0, parent=r)
    box(n + "_c", (length * .62, 5.8, 2.4), (-length * .06, 0, 4.9), B, .9, parent=r)
    for sx in (-1, 1):
        box(f"{n}_w{sx}", (length * .58, .1, 1.6), (-length * .06, sx * 2.93, 5.0), G, .3, parent=r)
        for wx in (-length * .36, length * .34):
            cyl(f"{n}_t{sx}{wx}", 1.3, .9, (wx, sx * 3.05, 1.3), W, 24, rot=(90, 0, 0), parent=r)
            cyl(f"{n}_h{sx}{wx}", .75, .95, (wx, sx * 3.08, 1.3), C, 24, rot=(90, 0, 0), parent=r)
    box(n + "_bp", (.6, 6.6, .8), (length / 2, 0, 1.6), C, .2, parent=r); box(n + "_bp2", (.6, 6.6, .8), (-length / 2, 0, 1.6), C, .2, parent=r)
    for sy in (-1, 1): sphere(f"{n}_hl{sy}", .45, (length / 2 + .05, sy * 2.2, 2.9), mat("hl", hexc("#fff6d8"), emit=hexc("#fff0c0"), estr=6), parent=r)
    return r

def scooter(n, x, y, rot=0, col="#2fb24a"):
    r = core.empty(n, (x, y, 0), rot=(0, 0, rot)); B = mat("sc" + col, hexc(col), rough=.3, coat=.5); K = mat("blk", hexc("#141414"), rough=.6)
    box(n + "_b", (1.6, 4.4, 1.2), (0, 0, 1.6), B, .5, parent=r); box(n + "_f", (1.3, .9, 3.0), (0, -2.2, 2.6), B, .4, parent=r)
    cyl(n + "_hb", .12, 2.6, (0, -2.4, 4.3), K, 8, rot=(0, 90, 0), parent=r)
    for wy in (-2.4, 2.0): cyl(f"{n}_w{wy}", .9, .6, (0, wy, .9), K, 20, rot=(0, 90, 0), parent=r)
    box(n + "_pz", (2.0, 2.0, 1.6), (0, 2.0, 3.0), mat("pzb", hexc("#d61e28"), rough=.5), .1, parent=r)
    text(n + "_pzt", "PIZZA", (0, 3.02, 3.0), .42, mat("pzt", hexc("#ffffff")), rot=(90, 0, 180), parent=r) if "parent" in text.__code__.co_varnames else None
    sphere(n + "_lamp", .3, (0, -2.7, 3.2), mat("hl", hexc("#fff6d8"), emit=hexc("#fff0c0"), estr=6), parent=r)
    return r

def bunting(n, x0, x1, y, z, k=14):
    cols = ["#e43a2a", "#f2b51e", "#3fb24a", "#2f7fe0", "#9a4fd0", "#ff7a2a"]
    for i in range(k):
        u = i / (k - 1); x = x0 + (x1 - x0) * u; zz = z - 1.2 * math.sin(u * math.pi)
        core.poly_extrude(f"{n}{i}", [(-.6, 0), (.6, 0), (0, -1.1)], .05, (x, y, zz), mat("bn" + cols[i % 6], hexc(cols[i % 6]), rough=.6), rot=(90, 0, 0))

def corrugated(n, size, loc, rot=(0, 0, 0), col="#4a4e56"):
    m = mat("corr" + col, hexc(col), rough=.55, metal=.3); nt = m.node_tree; b = next(x for x in nt.nodes if x.type == "BSDF_PRINCIPLED")
    wv = nt.nodes.new("ShaderNodeTexWave"); wv.inputs["Scale"].default_value = 18; tc = nt.nodes.new("ShaderNodeTexCoord")
    nt.links.new(tc.outputs["Object"], wv.inputs["Vector"]); bm = nt.nodes.new("ShaderNodeBump"); bm.inputs["Strength"].default_value = .5
    nt.links.new(wv.outputs["Fac"], bm.inputs["Height"]); nt.links.new(bm.outputs["Normal"], b.inputs["Normal"])
    return box(n, size, loc, m, 0, rot=rot)

def arena(n="ar", R=22, players=0, chairs=0, seed=1):
    """Hangar with a rainbow ring, smiley floor, bunting; optional players/chairs around the ring."""
    fl = mat("hfloor", hexc("#8e8e8a"), rough=.6); box(n + "_fl", (160, 160, .2), (0, 0, -.1), fl, 0)
    disc = cyl(n + "_disc", R, .12, (0, 0, .06), mat("ardisc", hexc("#efe8d6"), rough=.5), 64)
    cyl(n + "_line", R * .82, .13, (0, 0, .07), mat("arline", hexc("#d42a2a"), rough=.5), 64)
    cyl(n + "_in", R * .78, .14, (0, 0, .08), mat("ardisc", hexc("#efe8d6"), rough=.5), 64)
    plane(n + "_sm", R * 1.1, R * 1.1, (0, 0, .16), core.img_mat("smf", tex_smiley(), alpha=True))
    cols = ["#e43a2a", "#ff7a2a", "#f2b51e", "#3fb24a", "#2f7fe0", "#9a4fd0"]
    for k in range(48):
        a = 2 * math.pi * k / 48
        box(f"{n}_rg{k}", (R * 2 * math.pi / 48 * 1.02, 1.0, 1.6), (math.cos(a) * (R + .5), math.sin(a) * (R + .5), .8),
            mat("rg" + cols[k % 6], hexc(cols[k % 6]), rough=.45), .1, rot=(0, 0, math.degrees(a) + 90))
    for sx in (-1, 1): corrugated(f"{n}_wall{sx}", (.4, 160, 40), (sx * 60, 0, 20))
    corrugated(n + "_back", (160, .4, 40), (0, 60, 20))
    box(n + "_roof", (160, 160, .4), (0, 0, 40), mat("hroof", hexc("#2a2d33"), rough=.7), 0)
    for k in range(4): bunting(f"{n}_bt{k}", -50, 50, -30 + k * 22, 30)
    for k in range(6): light(f"{n}_l{k}", "AREA", (-30 + (k % 3) * 30, -20 + (k // 3) * 40, 36), 9000, hexc("#fff1d8"), 10)
    rnd = random.Random(seed); out = []
    for k in range(players):
        a = 2 * math.pi * k / players + rnd.uniform(-.05, .05); rr = R + 4 + rnd.uniform(0, 3)
        out.append(player(f"{n}_p{k}", math.cos(a) * rr, math.sin(a) * rr, math.degrees(a) + 90, "%03d" % rnd.randint(2, 99),
                          role=rnd.choice(["dad", "bestie", "host", "mom", "crush"]), expr=rnd.choice(["worried", "neutral", "scared"])))
    for k in range(chairs):
        a = 2 * math.pi * k / chairs; chair(f"{n}_ch{k}", math.cos(a) * R * .55, math.sin(a) * R * .55, math.degrees(a) - 90, cols[k % 6])
    return out

def chair(n, x, y, rot, col):
    r = core.empty(n, (x, y, 0), rot=(0, 0, rot)); M_ = mat("chr" + col, hexc(col), rough=.4)
    box(n + "_s", (2.4, 2.4, .35), (0, 0, 2.2), M_, .08, parent=r); box(n + "_bk", (2.4, .3, 2.6), (0, 1.1, 3.6), M_, .08, parent=r)
    for sx in (-1, 1):
        for sy in (-1, 1): box(f"{n}_l{sx}{sy}", (.22, .22, 2.1), (sx * 1.0, sy * 1.0, 1.05), mat("chleg", hexc("#2a2a2a"), rough=.4, metal=.5), .03, parent=r)
    return r

def booth(n="bo"):
    """Baron's dark booth: red curtains, gold arch, desk."""
    box(n + "_fl", (60, 60, .2), (0, 0, -.1), mat("bofl", hexc("#2a0c0c"), rough=.5), 0)
    for k in range(14): cyl(f"{n}_cur{k}", .9, 24, (-12 + k * 1.8, 8, 12), mat("curt", hexc("#8a1218"), rough=.7), 12)
    bpy.ops.mesh.primitive_torus_add(major_radius=7.5, minor_radius=.35, location=(0, 6, 7.5), rotation=(math.radians(90), 0, 0))
    o = bpy.context.active_object; o.data.materials.append(mat("goldarch", hexc("#e0a83a"), rough=.25, metal=1, emit=hexc("#ffb840"), estr=1.5))
    box(n + "_desk", (9, 3, 3.4), (0, -1.5, 1.7), mat("desk", hexc("#1a0e08"), rough=.4), .1)
    box(n + "_dtop", (9.4, 3.4, .25), (0, -1.5, 3.5), mat("goldarch", hexc("#e0a83a"), rough=.25, metal=1), .05)
    light(n + "_key", "AREA", (0, -10, 10), 1500, hexc("#ffd59a"), 6); light(n + "_back", "POINT", (0, 7, 8), 900, hexc("#ffb050"), 1)
