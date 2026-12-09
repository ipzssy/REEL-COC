"""Banque du Temps: neoclassical temple front, gold hourglass emblem, gold lettering, teal dome."""
import math, bpy
from rbx.core import box, cyl, sphere, mat, hexc, empty, poly_extrude, text

def bank(x, y, rot=0, name="bank"):
    r = empty(name, (x, y, 0), rot=(0, 0, rot))
    W = mat("bk_white", hexc("#f2efe8"), rough=.45); W2 = mat("bk_white2", hexc("#e4e0d6"), rough=.5)
    GOLD = mat("bk_gold", hexc("#d4a83a"), rough=.25, metal=1.0); WOOD = mat("bk_wood", hexc("#6b3f22"), rough=.55)
    DOME = mat("bk_dome", hexc("#2f9a7a"), rough=.18, coat=.6); GLASS = mat("bk_glass", hexc("#2a3440"), rough=.1, metal=.2)
    n = name; FW = 44; COLH = 22; Z0 = 4.0
    for i in range(4):   # steps
        box(f"{n}_st{i}", (FW + 6 - i * 1.6, 14 - i * 1.6, 1.0), (0, -9 + i * .8, .5 + i * 1.0), W2, .05, parent=r)
    box(f"{n}_body", (FW - 2, 28, COLH + 4), (0, 10, Z0 + (COLH + 4) / 2), W, .1, parent=r)
    for sx in (-1, 1):
        box(f"{n}_wn{sx}", (3.4, .5, 8), (sx * 12, -4.0, Z0 + 9), GLASS, .05, parent=r)
        box(f"{n}_wnh{sx}", (4.4, .9, .8), (sx * 12, -4.3, Z0 + 13.6), W2, .05, parent=r)
    # doors
    box(f"{n}_dfr", (9.4, .8, 15), (0, -3.9, Z0 + 7.5), W2, .05, parent=r)
    for sx in (-1, 1):
        box(f"{n}_dr{sx}", (4.1, .6, 14), (sx * 2.15, -4.25, Z0 + 7), WOOD, .04, parent=r)
        for j in range(3):
            box(f"{n}_dp{sx}{j}", (2.8, .3, 3.4), (sx * 2.15, -4.6, Z0 + 2.6 + j * 4.3), mat("bk_wood2", hexc("#5a331b"), rough=.5), .05, parent=r)
        cyl(f"{n}_kn{sx}", .22, .4, (sx * .6, -4.7, Z0 + 7), GOLD, 12, rot=(90, 0, 0), parent=r)
    # columns
    xs = [-18, -11, -4, 4, 11, 18]
    for i, cx in enumerate(xs):
        box(f"{n}_cb{i}", (3.6, 3.6, .8), (cx, -10, Z0 + .4), W2, .08, parent=r)
        cyl(f"{n}_cb2{i}", 1.6, .6, (cx, -10, Z0 + 1.1), W, 24, parent=r)
        cyl(f"{n}_cs{i}", 1.35, COLH - 2.6, (cx, -10, Z0 + 1.4 + (COLH - 2.6) / 2), W, 24, parent=r)
        for f in range(10):
            a = f / 10 * 2 * math.pi
            box(f"{n}_fl{i}_{f}", (.18, .18, COLH - 3.4), (cx + 1.33 * math.cos(a), -10 + 1.33 * math.sin(a), Z0 + 1.4 + (COLH - 2.6) / 2),
                W2, 0, rot=(0, 0, math.degrees(a)), parent=r)
        cyl(f"{n}_cc{i}", 1.7, .6, (cx, -10, Z0 + COLH - .9), W, 24, parent=r)
        box(f"{n}_ca{i}", (3.8, 3.8, .7), (cx, -10, Z0 + COLH - .35), W2, .08, parent=r)
    ZE = Z0 + COLH
    box(f"{n}_arch", (FW + 1, 6, 1.4), (0, -9.4, ZE + .7), W, .05, parent=r)
    box(f"{n}_friz", (FW + 1, 5.6, 3.2), (0, -9.2, ZE + 3.0), W, .05, parent=r)
    box(f"{n}_corn", (FW + 3, 7.2, 1.0), (0, -9.6, ZE + 5.0), W2, .08, parent=r)
    t = text(f"{n}_txt", "BANQUE DU TEMPS", (0, -12.15, ZE + 2.2), 2.5, GOLD, extrude=.08, parent=r)
    # pediment
    PH = 8.5; ZP = ZE + 5.5
    poly_extrude(f"{n}_ped", [(-FW / 2 - 1, 0), (FW / 2 + 1, 0), (0, PH)], 6.4, (0, -6.2, ZP), W, rot=(90, 0, 0), parent=r)
    L = math.hypot(FW / 2 + 2.5, PH); a = math.degrees(math.atan2(PH, FW / 2 + 2.5))
    for s in (-1, 1):
        box(f"{n}_rk{s}", (L, 7.6, .9), (s * (FW / 4 + .6), -9.6, ZP + PH / 2 + .3), W2, .06, rot=(0, s * a, 0), parent=r)
    # emblem: gold ring + hourglass
    bpy.ops.mesh.primitive_torus_add(major_radius=3.0, minor_radius=.5, location=(0, -12.9, ZP + 3.9), rotation=(math.radians(90), 0, 0))
    o = bpy.context.active_object; o.name = f"{n}_ring"; o.data.materials.append(GOLD); o.parent = r
    cyl(f"{n}_disc", 2.7, .4, (0, -12.75, ZP + 3.9), mat("bk_cream", hexc("#efe6cf"), rough=.5), 32, rot=(90, 0, 0), parent=r)
    for s in (-1, 1):
        bpy.ops.mesh.primitive_cone_add(vertices=16, radius1=1.15, radius2=.14, depth=1.7, location=(0, -13.15, ZP + 3.9 + s * .85),
                                        rotation=(0, math.radians(0 if s < 0 else 180), 0))
        o = bpy.context.active_object; o.name = f"{n}_hg{s}"; o.data.materials.append(GOLD); o.parent = r
        box(f"{n}_hgp{s}", (2.7, .5, .3), (0, -13.15, ZP + 3.9 + s * 1.8), GOLD, .05, parent=r)
    # dome
    cyl(f"{n}_drum", 9, 8, (0, 14, ZE + 9), W, 48, parent=r)
    cyl(f"{n}_drumc", 9.6, .7, (0, 14, ZE + 13.2), W2, 48, parent=r)
    sphere(f"{n}_dome", 9, (0, 14, ZE + 13.4), DOME, scale=(1, 1, .82), seg=48, parent=r)
    cyl(f"{n}_lan", 1.6, 3.2, (0, 14, ZE + 22.4), W, 24, parent=r)
    bpy.ops.mesh.primitive_cone_add(vertices=16, radius1=1.3, radius2=0, depth=3.4, location=(0, 14, ZE + 25.7))
    o = bpy.context.active_object; o.name = f"{n}_fin"; o.data.materials.append(GOLD)
    o.parent = r; o.location = (0, 14, ZE + 25.7)
    return r
