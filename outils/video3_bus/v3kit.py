"""Vidéo 3 (originale) « Le bus des compliments » : décors, accessoires, personnages. Importé par anim_v3.py dans Blender."""
import os, math, random
from r3kit import *          # anim helpers + tex_card, card_mat, corrugated, chair, ...
from rbx import aiworld as AW
from PIL import Image, ImageDraw

V3 = "/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/v3tex"; os.makedirs(V3, exist_ok=True)
BUS_Y = "#f2c21e"

# ------------------------------------------------------------------ textures
def tex_borne(state="idle", p=None):
    p = p or f"{V3}/borne_{state}.png"
    if os.path.exists(p): return p
    col = {"green": (40, 220, 90), "red": (235, 40, 40), "idle": (40, 60, 80)}[state]
    im = Image.new("RGB", (400, 700), (28, 30, 36)); d = ImageDraw.Draw(im)
    d.rounded_rectangle((30, 30, 370, 140), 18, fill=(15, 15, 18)); d.text((200, 85), "COMPLIMENT", font=ftt(50), fill=(242, 190, 50), anchor="mm")
    d.ellipse((90, 220, 310, 440), fill=col); d.ellipse((120, 250, 280, 410), fill=tuple(min(255, c + 60) for c in col))
    for k in range(6): d.rounded_rectangle((110, 500 + k * 28, 290, 512 + k * 28), 6, fill=(12, 12, 14))
    im.save(p); return p

def tex_panel(txt, p, bg=(20, 40, 90), fg=(255, 255, 255), w=1000, h=400, size=150):
    if os.path.exists(p): return p
    im = Image.new("RGB", (w, h), bg); d = ImageDraw.Draw(im); d.rectangle((8, 8, w - 8, h - 8), outline=(242, 190, 50), width=10)
    d.multiline_text((w / 2, h / 2), txt, font=ftt(size), fill=fg, anchor="mm", align="center"); im.save(p); return p

# ------------------------------------------------------------------ bus
def bus(n, x, y, rot=0, col=BUS_Y, length=24, door_open=0.0):
    """City bus, length along local X; door on local -Y side near the front (+X)."""
    r = core.empty(n, (x, y, 0), rot=(0, 0, rot))
    B = mat("bus" + col, hexc(col), rough=.3, coat=.6); G = mat("busg", hexc("#203040"), rough=.05); K = mat("busk", hexc("#141414"), rough=.6)
    W = mat("busw", hexc("#f4f2ec"), rough=.4); C = mat("chrome", hexc("#d8d8dc"), rough=.15, metal=1)
    box(n + "_body", (length, 7, 8), (0, 0, 5.2), B, .8, parent=r)
    box(n + "_stripe", (length + .05, 7.05, .7), (0, 0, 3.0), W, .1, parent=r)
    for sy in (-1, 1):
        for k in range(5): box(f"{n}_win{sy}{k}", (3.4, .1, 2.6), (-length / 2 + 3 + k * 3.9, sy * 3.52, 6.6), G, .15, parent=r)
        for wx in (-length * .32, length * .3):
            cyl(f"{n}_t{sy}{wx}", 1.4, 1.0, (wx, sy * 3.3, 1.4), K, 24, rot=(90, 0, 0), parent=r)
            cyl(f"{n}_h{sy}{wx}", .7, 1.05, (wx, sy * 3.33, 1.4), C, 24, rot=(90, 0, 0), parent=r)
    box(n + "_wind", (.1, 6.2, 4.0), (length / 2 + .02, 0, 6.2), G, .2, parent=r)
    box(n + "_sign", (.12, 5.0, .9), (length / 2 + .05, 0, 8.6), mat("bsign", hexc("#111111"), emit=hexc("#ffb020"), estr=3), .05, parent=r)
    for sy in (-1, 1): sphere(f"{n}_hl{sy}", .45, (length / 2 + .05, sy * 2.5, 2.4), mat("hl", hexc("#fff6d8"), emit=hexc("#fff0c0"), estr=6), parent=r)
    dp = core.empty(n + "_dpv", (length / 2 - 2.2, -3.55, 0), parent=r)
    box(n + "_door", (2.6, .15, 6.4), (-1.3, 0, 4.0), G, .1, parent=dp)
    dp.rotation_euler.z = math.radians(-100 * door_open)
    return r, dp

def bus_interior(n="bi"):
    """Bus aisle seen from the back: seats, poles, windshield, driver seat at the front (+Y)."""
    box(n + "_fl", (8, 40, .3), (0, 0, -.15), mat("bfl", hexc("#3a3a40"), rough=.7), 0)
    box(n + "_ceil", (8, 40, .3), (0, 0, 8.5), mat("bceil", hexc("#e8e6e0"), rough=.6), 0)
    for sx in (-1, 1):
        box(f"{n}_wall{sx}", (.3, 40, 8.5), (sx * 4, 0, 4.25), mat("bwall", hexc("#d8d4c8"), rough=.6), 0)
        for k in range(6):
            box(f"{n}_win{sx}{k}", (.1, 4.2, 2.8), (sx * 3.85, -14 + k * 5.4, 5.4), mat("bwin", hexc("#9ec4e0"), emit=hexc("#c8e0f4"), estr=1.2), .1)
            box(f"{n}_seat{sx}{k}", (2.4, 2.0, .5), (sx * 2.4, -14 + k * 5.4, 2.0), mat("bseat", hexc("#2a5ab0"), rough=.6), .15)
            box(f"{n}_back{sx}{k}", (2.4, .4, 2.4), (sx * 2.4, -14.9 + k * 5.4, 3.2), mat("bseat", hexc("#2a5ab0"), rough=.6), .15)
            if k < 4: cyl(f"{n}_pole{sx}{k}", .1, 8.5, (sx * 1.1, -12 + k * 5.4, 4.25), mat("chrome", hexc("#d8d8dc"), rough=.15, metal=1), 8)
    box(n + "_wind", (7.6, .1, 4), (0, 19.9, 5.4), mat("bwin", hexc("#9ec4e0"), emit=hexc("#c8e0f4"), estr=1.2), .1)
    light(n + "_l", "AREA", (0, 0, 8.2), 2500, hexc("#fff4e0"), 14)

def borne(n, x, y, z=0, rot=0, state="idle", cam=False):
    """Compliment machine on a pole; state idle/green/red; optional camera aimed at the driver."""
    r = core.empty(n, (x, y, z), rot=(0, 0, rot))
    cyl(n + "_pole", .12, 3.0, (0, 0, 1.5), mat("bpole", hexc("#9a9aa0"), rough=.3, metal=.8), 10, parent=r)
    box(n + "_box", (1.0, .5, 1.7), (0, 0, 3.6), mat("bbox", hexc("#22252c"), rough=.4), .08, parent=r)
    core.card(n + "_face", .9, 1.58, (0, -.26, 3.6), core.img_mat(f"borne_{state}", tex_borne(state), emit=1.5), parent=r)
    if state != "idle":
        light(n + "_glow", "POINT", (x, y - 1.0, z + 3.6), 120, hexc("#30ff70" if state == "green" else "#ff2020"), .4)
    if cam:
        box(n + "_cam", (.35, .5, .3), (0, -.1, 4.7), mat("bcam", hexc("#0c0c0e"), rough=.2), .05, parent=r)
        sphere(n + "_lens", .12, (0, -.38, 4.7), mat("blens", hexc("#3050ff"), emit=hexc("#3050ff"), estr=4), parent=r)
    return r

# ------------------------------------------------------------------ characters
def leo(n, x, y, rot, expr="worried", z=0.0, bag=True):
    ch = actor(n, "bestie", x, y, rot, top="#3a7bd5", bot="#2b2f3a", hair="#5a3a1e", expr=expr, counter=False, z=z, skin="#f0c9a4")
    if bag: box(n + "_bag", (1.2, .6, 1.4), (0, .8, -1.6), mat("lbag", hexc("#d83a2a"), rough=.6), .15, parent=ch.head)
    return ch

def rosa(n, x, y, rot, expr="content", z=0.0):
    return actor(n, "mom", x, y, rot, top="#2a3a6a", bot="#2a3a6a", hair="#2a1a12", expr=expr, counter=False, z=z, skin="#c68a5c")

def lustre(n, x, y, rot, expr="grin", z=0.0, wet=False):
    ch = actor(n, "mayor", x, y, rot, top="#f4f2ec" if not wet else "#c8c6c0", bot="#f4f2ec" if not wet else "#c8c6c0", expr=expr, counter=False, z=z,
               hide=("mayor_steel",))
    return ch

def tongs_man(n, x, y, rot, expr="angry"):
    ch = actor(n, "dad", x, y, rot, top="#ff8a3a", bot="#3a6ab0", hair="#2a1d12", expr=expr, counter=False)
    return ch

def umbrella(n, ch, inside_out=False, col="#1a1a1a"):
    pv = core.empty(n, (0, 0, 0), parent=ch.piv("armR"))
    cyl(n + "_st", .06, 4.0, (0, -.3, -.6), mat("umst", hexc("#2a2a2a"), metal=.5), 8, parent=pv)
    bpy.ops.mesh.primitive_cone_add(vertices=12, radius1=2.6, depth=1.2, location=(0, 0, 0)); c = bpy.context.active_object
    c.name = n + "_can"; c.data.materials.append(mat("umb" + col, hexc(col), rough=.5)); c.parent = pv; c.location = (0, -.3, 1.6)
    if inside_out: c.rotation_euler.x = math.pi; c.location.z = 2.2; c.scale = (1.1, .8, 1.4)
    return pv

def envelope(n, loc, parent=None):
    e = box(n, (1.4, .06, .9), loc, mat("env", hexc("#efe6cf"), rough=.7), .02, parent=parent)
    for k in range(3): box(f"{n}_bill{k}", (1.0, .04, .5), (loc[0] - .1 + k * .1, loc[1] - .01, loc[2] + .45 + k * .05), mat("bill", hexc("#8ac07a"), rough=.6), .01, parent=parent)
    return e

def stage(n="stg"):
    """Town-hall square: stage with gold arch, microphone, flags, banner 'COMPLIMENT D'OR'."""
    box(n + "_pl", (18, 10, 2), (0, 6, 1), mat("stg", hexc("#8a1218"), rough=.6), .1)
    for sx in (-1, 1): cyl(f"{n}_col{sx}", .5, 12, (sx * 8.5, 9, 8), mat("gold", hexc("#d4a73f"), rough=.25, metal=1), 16)
    core.card(n + "_ban", 16, 3.2, (0, 9.2, 12.5), core.img_mat("cdor", tex_panel("COMPLIMENT D'OR", V3 + "/cdor.png", bg=(120, 14, 20), fg=(255, 214, 90), size=120), emit=.6))
    cyl(n + "_mic", .08, 4, (0, 3.2, 4), mat("mic", hexc("#1a1a1a"), rough=.3, metal=.6), 8); sphere(n + "_mich", .3, (0, 3.2, 6.1), mat("micg", hexc("#3a3a3a"), rough=.4, metal=.7), scale=(1, 1, 1.3))
    RH.house("mairie", (0, 26, 0), 0, 34, 14, 3, "#f3ddb3", seed=9, door_side=0)
    core.card(n + "_cnt", 7, 2.8, (9, 18.6, 9), core.img_mat("cnt10k", tex_panel("10 000", V3 + "/c10k.png", size=170), emit=.8))

def depot(n="dp"):
    corrugated(n + "_w", (60, .4, 24), (0, 14, 12)); box(n + "_fl", (80, 80, .2), (0, 0, -.1), mat("dpfl", hexc("#3a3c40"), rough=.6), 0)
    for k in range(4): light(f"{n}_l{k}", "SPOT", (-12 + k * 8, 0, 18), 1800, hexc("#ffd8a0"), .3)

def town3(n=10, wet=False):
    ground(); road(-22, -400, -22, 400, 18); walkway(-9.5, -400, -9.5, 400, 7)
    for i in range(n): RH.house(f"hs{i}", (1, -40 + i * 21, 0), -90, 20, 11, 2, ("#f6e4bd", "#f8ead0", "#f3ddb3")[i % 3], seed=i + 3, door_side=.4)
    street_props(-12.5, -40, 200, 28, 1); red_roofs()

def rainy(center=(0, 0, 0), size=(40, 40), nf=60):
    AW.rain(center, size, 0, nf / FPS + 1, n=380, height=18)
    bpy.context.scene.view_settings.exposure = -0.4
