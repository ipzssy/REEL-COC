"""Ref-2 style French town house (cream plaster, grey quoins, navy windows w/ slate hoods, flower boxes, red roof)."""
import math, random, bpy
from mathutils import Vector
from rbx.core import box, cyl, sphere, mat, hexc, empty, poly_extrude, text, plane
from rbx import pbr

def _m(h, r=0.6, **k): return mat("rh" + h + str(r), hexc(h), rough=r, **k)
STONE = lambda: pbr.get("concrete", tint="#d9d6cf")
def tile_roof(col):
    """Clean saturated tile roof: the PBR roof texture only modulates value (greyscale), colour comes from col."""
    import bpy, os
    nm = "rhtile" + col
    if nm in bpy.data.materials: return bpy.data.materials[nm]
    m = mat(nm, hexc(col), rough=.42); nt = m.node_tree; N = nt.nodes; b = next(n for n in N if n.type == "BSDF_PRINCIPLED")
    tc = N.new("ShaderNodeTexCoord"); mp = N.new("ShaderNodeMapping"); mp.inputs["Scale"].default_value = (1, 1, 1)
    nt.links.new(tc.outputs["Object"], mp.inputs[0])
    import colorsys
    c = hexc(col)[:3]
    br = N.new("ShaderNodeTexBrick"); nt.links.new(mp.outputs[0], br.inputs["Vector"])
    br.inputs["Color1"].default_value = (*c, 1); br.inputs["Color2"].default_value = (c[0] * .72, c[1] * .68, c[2] * .68, 1)
    br.inputs["Mortar"].default_value = (c[0] * .45, c[1] * .4, c[2] * .4, 1)
    br.inputs["Scale"].default_value = .7; br.inputs["Mortar Size"].default_value = .07
    br.inputs["Brick Width"].default_value = 1.3; br.inputs["Row Height"].default_value = .55
    nt.links.new(br.outputs["Color"], b.inputs["Base Color"])
    return m

def PLASTER(t): return pbr.get("plaster", tint=t)

def window(n, x, z, r, w=3.0, h=4.6, flower=False, rnd=None):
    NAV = _m("#1f2c44", .35); GL = mat("rhglass", hexc("#22334f"), rough=.08, metal=.2, spec=.9)
    box(n + "_rec", (w + .3, .5, h + .3), (x, .05, z), _m("#1a2333", .7), 0, parent=r)
    box(n + "_fr", (w, .5, h), (x, -.12, z), NAV, .04, parent=r)
    box(n + "_gl", (w - .5, .5, h - .5), (x, -.16, z), GL, 0, parent=r)
    box(n + "_mv", (.16, .6, h - .4), (x, -.2, z), NAV, 0, parent=r)
    for j in (1, 2): box(n + f"_mh{j}", (w - .4, .6, .14), (x, -.2, z - (h - .5) / 2 + j * (h - .5) / 3), NAV, 0, parent=r)
    box(n + "_hood", (w + 1.0, 1.1, .8), (x, -.45, z + h / 2 + .55), _m("#3a4352", .5), .08, parent=r)
    box(n + "_sill", (w + .7, .9, .35), (x, -.35, z - h / 2 - .2), STONE(), .05, parent=r)
    if flower:
        box(n + "_fb", (w * .85, 1.0, .8), (x, -.9, z - h / 2 + .25), _m("#c8562a", .6), .06, parent=r)
        rnd = rnd or random.Random(0)
        for k in range(6):
            c = rnd.choice(["#ff4a5a", "#ffd23a", "#ff8ad0", "#ffffff", "#ff7a2a"])
            sphere(n + f"_fl{k}", .32, (x - w * .35 + k * w * .14, -.9, z - h / 2 + .85), _m(c, .5), parent=r, seg=10)

def house(n, loc, rot=0, w=16.0, d=12.0, floors=2, tint="#ead6ae", seed=0, door_side=0.0, yard=False, number=None,
          chimney=True, roof="#c9502f"):
    rnd = random.Random(seed)
    r = empty(n, loc, rot=(0, 0, rot))
    FH = 10.5; H = floors * FH
    box(n + "_mass", (w, d, H), (0, d / 2, H / 2), PLASTER(tint), .05, parent=r)
    box(n + "_plinth", (w + .3, .6, 2.2), (0, -.1, 1.1), pbr.get("brick", tint="#cfcac0"), .03, parent=r)
    for f in range(1, floors):
        box(n + f"_band{f}", (w + .4, .8, .7), (0, -.1, f * FH + .2), STONE(), .05, parent=r)
    box(n + "_corn", (w + .8, 1.4, .9), (0, -.05, H - .2), STONE(), .08, parent=r)
    # quoins
    for sx in (-1, 1):
        zq = 2.2; k = 0
        while zq < H - .8:
            ww = 1.5 if k % 2 == 0 else 1.0
            box(n + f"_q{sx}_{k}", (ww, .6, 1.05), (sx * (w / 2 - ww / 2 + .05), -.12, zq + .55), STONE(), .07, parent=r)
            zq += 1.2; k += 1
    # windows
    nwin = max(1, int(w / 6.5))
    xs = [-w / 2 + (i + .5) * w / nwin for i in range(nwin)]
    door_i = min(range(nwin), key=lambda i: abs(xs[i] - door_side * w / 2))
    for f in range(floors):
        for i, x in enumerate(xs):
            if f == 0 and i == door_i:
                box(n + "_door", (3.2, .6, 7.0), (x, -.15, 3.5 + .5), _m("#1f2d4a", .45), .05, parent=r)
                box(n + "_drec", (3.6, .5, 7.4), (x, .05, 3.7), _m("#141c2a", .7), 0, parent=r)
                box(n + "_dhood", (4.6, 1.6, .7), (x, -.7, 8.0), _m("#3a4352", .5), .08, parent=r)
                cyl(n + "_knob", .15, .3, (x + 1.1, -.5, 3.9), _m("#d8c080", .3, metal=.8), 12, rot=(90, 0, 0), parent=r)
                if number:
                    box(n + "_np", (1.3, .2, 1.0), (x + 3.4, -.15, 7.2), _m("#1f3a8a", .4), .04, parent=r)
                    text(n + "_nt", str(number), (x + 3.4, -.28, 6.95), .55, mat("rhwhite", hexc("#ffffff"), rough=.4), parent=r)
            else:
                window(n + f"_w{f}{i}", x, f * FH + 5.6, r, flower=(f >= 1 and rnd.random() < .8), rnd=rnd)
    # roof (prism with overhang)
    ov = 1.0; rh = .62 * d
    RM = tile_roof(roof)
    a = math.atan2(rh, d / 2 + ov); L = math.hypot(d / 2 + ov, rh)
    for s in (-1, 1):
        o = box(n + f"_roof{s}", (w + 2 * ov, L, .7), (0, d / 2 + s * (d / 2 + ov) / 2, H + rh / 2 - .35 * math.cos(a) * 0), RM, .06,
                rot=(math.degrees(-s * a), 0, 0), parent=r)
    poly_extrude(n + "_gab", [(0, H), (d, H), (d / 2, H + rh * .98)], w - .1, (-(w - .1) / 2, 0, 0), PLASTER(tint), rot=(90, 0, 90), parent=r)
    box(n + "_fascia", (w + 2 * ov, .35, .5), (0, -ov + .1, H - .1), _m("#f2efe8", .5), .04, parent=r)
    if chimney:
        cx = rnd.choice([-1, 1]) * w * .28
        box(n + "_ch", (1.6, 1.6, 4.5), (cx, d * .55, H + rh * .7), STONE(), .08, parent=r)
        box(n + "_chc", (2.0, 2.0, .45), (cx, d * .55, H + rh * .7 + 2.4), _m("#5a5f66", .5), .05, parent=r)
    if yard:
        BR = pbr.get("brick", tint="#d6d2ca")
        box(n + "_yw", (w * .42, 1.2, 2.0), (-w * .3, -6.5, 1.0), BR, .06, parent=r)
        box(n + "_path", (4.5, 6.0, .12), (xs[door_i], -3.2, .06), _m("#2c3038", .8), 0, parent=r)
        cyl(n + "_mbp", .18, 4.2, (w * .32, -6.8, 2.1), _m("#2a2a2a", .5), 10, parent=r)
        box(n + "_mb", (1.4, 1.0, 1.1), (w * .32, -6.8, 4.5), _m("#f2b51e", .45), .12, parent=r)
        box(n + "_bin", (1.8, 1.8, 2.8), (w * .38 - 3, -4.0, 1.4), _m("#2e8a3a", .45), .12, parent=r)
        box(n + "_binl", (2.0, 2.0, .3), (w * .38 - 3, -4.0, 2.9), _m("#2a7a33", .45), .08, parent=r)
    return r
