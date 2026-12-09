"""Boulangerie set pieces: blue storefront (sign, striped awning, display window) and checkered interior with counter."""
import math, random, bpy
from rbx.core import box, cyl, sphere, mat, hexc, empty, text, light

def _m(c, r=.5, **k): return mat("bk_" + c + str(r) + str(sorted(k.items())), hexc(c), rough=r, **k)

def pastry(n, kind, loc, parent=None, s=1.0):
    x, y, z = loc
    if kind == "croissant":
        C = _m("#c47a32", .55)
        for k, (dx, sc) in enumerate(((-.55, .55), (0, .75), (.55, .55))):
            sphere(f"{n}_{k}", .5 * s, (x + dx * s, y, z + .28 * s), C, scale=(1.1, .75, .62 * sc / .75), seg=12, parent=parent)
    elif kind == "bun":
        sphere(n, .55 * s, (x, y, z + .3 * s), _m("#c9843e", .5), scale=(1, 1, .6), seg=14, parent=parent)
    elif kind == "pie":
        cyl(n, .9 * s, .3 * s, (x, y, z + .15 * s), _m("#b0652a", .55), 24, parent=parent)
        cyl(n + "t", .78 * s, .06 * s, (x, y, z + .32 * s), _m("#e2a64a", .4), 24, parent=parent)
    else:  # baguette
        cyl(n, .22 * s, 2.6 * s, (x, y, z + .22 * s), _m("#d08c40", .5), 12, rot=(0, 90, 20), parent=parent)

def storefront(n="shop", loc=(0, 0, 0), rot=0, w=22.0, sign="BOULANGERIE", awning=True, shutters=True, rnd_seed=1, scale=0.6):
    rnd = random.Random(rnd_seed)
    r = empty(n, loc, rot=(0, 0, rot))
    NAVY = _m("#1c2d7a", .45); WHITE = _m("#f4f4f0", .5); GLASS = mat("bk_glass", hexc("#1a2433"), rough=.06, metal=.2, spec=.9)
    CREAM = _m("#efe4cc", .7)
    box(n + "_up", (w, 6, 12), (0, 3, 17), CREAM, .05, parent=r)                       # upper floor
    box(n + "_gf", (w, 6, 11), (0, 3, 5.5), NAVY, .05, parent=r)                        # ground-floor shopfront
    box(n + "_cor", (w + .6, 7, .8), (0, 2.8, 11.3), WHITE, .06, parent=r)
    box(n + "_sb", (w - 2, .5, 2.6), (0, -.2, 9.6), NAVY, .05, parent=r)               # sign band
    text(n + "_sign", sign, (0, -.55, 9.0), 1.65, mat("bk_signw", hexc("#ffffff"), rough=.4, emit=hexc("#ffffff"), estr=.4), extrude=.06, parent=r)
    # display window + door
    box(n + "_win", (w * .55, .3, 6.4), (-w * .14, -.1, 4.6), GLASS, .03, parent=r)
    box(n + "_winf", (w * .55 + .6, .4, .5), (-w * .14, -.2, 1.25), WHITE, .03, parent=r)
    box(n + "_door", (3.6, .3, 7.4), (w * .32, -.1, 3.9), GLASS, .03, parent=r)
    box(n + "_doorf", (4.2, .2, 7.9), (w * .32, 0, 3.95), WHITE, .03, parent=r)
    # pastries in the window: tiered stand + shelves
    wx = -w * .14
    for t, (rad, z) in enumerate(((2.2, 2.0), (1.6, 3.9), (1.0, 5.6))):
        cyl(f"{n}_tier{t}", rad, .15, (wx, .9, z), WHITE, 28, parent=r)
        for k in range(int(rad * 3)):
            a = k / int(rad * 3) * 2 * math.pi
            pastry(f"{n}_p{t}_{k}", rnd.choice(["croissant", "bun", "bun"]), (wx + rad * .7 * math.cos(a), .9 + rad * .5 * math.sin(a), z + .1), r, .55)
    cyl(n + "_tpole", .12, 4.2, (wx, .9, 3.9), WHITE, 10, parent=r)
    for sx in (-1, 1):
        box(f"{n}_sh{sx}", (4.4, 1.4, .2), (wx + sx * 4.8, .9, 3.0), WHITE, .03, parent=r)
        for k in range(3): pastry(f"{n}_sp{sx}{k}", "pie" if k == 1 else "croissant", (wx + sx * 4.8 + (k - 1) * 1.4, .9, 3.1), r, .55)
    if awning:
        nst = int(w / 1.6)
        for k in range(nst):
            x = -w / 2 + (k + .5) * w / nst
            o = box(f"{n}_aw{k}", (w / nst + .02, 3.6, .18), (x, -1.6, 8.0), NAVY if k % 2 == 0 else WHITE, 0, rot=(-28, 0, 0), parent=r)
            box(f"{n}_awv{k}", (w / nst + .02, .16, .9), (x, -3.2, 6.9), NAVY if k % 2 == 0 else WHITE, 0, parent=r)
    # upper windows with green shutters
    for k, x in enumerate((-w / 3, 0, w / 3)):
        box(f"{n}_uw{k}", (3.0, .3, 4.4), (x, -.1, 17), GLASS, .03, parent=r)
        box(f"{n}_uwf{k}", (3.5, .35, 4.9), (x, 0, 17), WHITE, .03, parent=r)
        if shutters:
            for sx in (-1, 1): box(f"{n}_shu{k}{sx}", (1.6, .35, 4.6), (x + sx * 2.6, -.15, 17), _m("#2f7a4a", .55), .04, parent=r)
    box(n + "_roof", (w + 1, 7.5, .8), (0, 3, 23.4), _m("#3a3f4a", .6), .05, parent=r)
    r.scale = (scale, scale, scale)
    return r

def interior(n="bin", counter_len=26, client_side=True):
    """Checkered floor, cream/white tiled walls, long marble counter running along +Y, pendant lamps."""
    import bpy
    fl = mat("bk_check", hexc("#f2f2ee"), rough=.35)
    nt = fl.node_tree; b = next(x for x in nt.nodes if x.type == "BSDF_PRINCIPLED")
    ck = nt.nodes.new("ShaderNodeTexChecker"); ck.inputs["Scale"].default_value = 18
    ck.inputs["Color1"].default_value = (.85, .85, .83, 1); ck.inputs["Color2"].default_value = (.025, .025, .028, 1)
    tc = nt.nodes.new("ShaderNodeTexCoord"); nt.links.new(tc.outputs["UV"], ck.inputs["Vector"]); nt.links.new(ck.outputs["Color"], b.inputs["Base Color"])
    box(n + "_floor", (60, 60, .2), (0, 10, -.1), fl, 0)
    TILE = mat("bk_wtile", hexc("#f1efe9"), rough=.3); WARM = _m("#e8d7b8", .7)
    box(n + "_bw", (60, .5, 9), (0, 34, 4.5), TILE, 0); box(n + "_bw2", (60, .5, 12), (0, 34, 15), WARM, 0)
    box(n + "_lw", (.5, 60, 9), (-20, 10, 4.5), TILE, 0); box(n + "_lw2", (.5, 60, 12), (-20, 10, 15), WARM, 0)
    box(n + "_rw", (.5, 60, 21), (20, 10, 10.5), WARM, 0)
    box(n + "_ceil", (60, 60, .4), (0, 10, 21), _m("#5a3a22", .7), 0)
    for k in range(5): box(f"{n}_beam{k}", (60, 1.0, 1.0), (0, -8 + k * 9, 20.4), _m("#4a2e1a", .7), .05)
    # counter along +Y
    MAR = mat("bk_marble", hexc("#f5f3ef"), rough=.15, coat=.4); WOOD = _m("#5b3a24", .55)
    box(n + "_cb", (3.6, counter_len, 2.7), (0, 8, 1.35), WOOD, .08)
    box(n + "_ct", (4.4, counter_len + .6, .4), (0, 8, 2.9), MAR, .1)
    rnd = random.Random(3)
    for k in range(int(counter_len / 2.2)):
        y = -4 + k * 2.2
        pastry(f"{n}_cp{k}", rnd.choice(["croissant", "bun", "pie", "croissant"]), (rnd.uniform(-1.1, 1.1), y, 3.1), None, .8)
    # shelves on back wall with bread
    for k in range(3):
        box(f"{n}_sh{k}", (16, 2, .3), (-6, 32.8, 6 + k * 3), WOOD, .03)
        for j in range(6): pastry(f"{n}_sb{k}{j}", "baguette" if k == 2 else "bun", (-13 + j * 2.6, 32.8, 6.15 + k * 3), None, .9)
    for k, y in enumerate((-2, 8, 18)):
        cyl(f"{n}_lc{k}", .08, 5, (0, y, 18), _m("#1a1a1a", .5), 8)
        bpy.ops.mesh.primitive_cone_add(vertices=24, radius1=1.4, radius2=.3, depth=1.2, location=(0, y, 15.2))
        o = bpy.context.active_object; o.data.materials.append(_m("#1d1d1f", .4))
        sphere(f"{n}_lb{k}", .45, (0, y, 14.6), mat("bk_bulb", hexc("#ffe1a8"), emit=hexc("#ffd28a"), estr=8))
        light(f"{n}_ll{k}", "POINT", (0, y, 14.0), 900, hexc("#ffd9a0"), 1.5)
