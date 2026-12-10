"""Bus des compliments, style Banque du Temps (b3). usage: runb.py anim_b3.py <b1,b2|all> [samples]"""
import sys, os, shutil, glob, math
sys.path.insert(0, "/tmp/claude-0/s/047975074569/scratchpad/r2bl")
import anim_v3 as V
from anim_v3 import *
import anim as A, anim3 as A3
import b3cuts as BC
from anim2 import RED, GOLD, CYAN
CUR = {"name": None}
def nfB(_=None): return BC.nf_of(CUR["name"])
PFX = os.environ.get("B3PFX", "b3_")
def goB(_name, _nf=None): A.go(PFX + CUR["name"], nfB())
_face0 = V.face
def _faceW(name, ch, rot, d=5.0, **k): return _face0(name, ch, rot, d=d * 1.8, **k)   # tetes ~50% largeur (ref)
V.face = _faceW
V.nf_of = nfB; V.go = goB
A3.nfr = lambda ids: nfB(); A3.go_group = lambda name, ids: goB(name)
def shotB(l0, t0, l1, t1, lens=32, fstop=2.8, focus=None, ease="EASE_IN_OUT", roll=0):
    nf = nfB(); c = cam(l0, t0, lens=lens, fstop=fstop, focus=focus or t0, roll=roll)
    camkeys(c, [(1, l0, t0, lens), (nf, l1, t1, lens)], ease=ease); goB(None)
def faceB(ch, rot, **k): V.face(CUR["name"], ch, rot, **k)
def darken(sun=.3, expo=-.7):
    for o in bpy.data.objects:
        if o.type == "LIGHT" and o.data.type == "SUN": o.data.energy *= sun
    bpy.context.scene.view_settings.exposure = expo

# ------------------------------------------------------------------ inserts in the Banque grammar
def b0():   # village aerial = Banque shot a0, reused as is
    if os.environ.get("TEST") or os.environ.get("NORENDER"): print("BUILT b0 (copy a0)"); return
    d = f"{OUT}/anim/{PFX}b0"; os.makedirs(d, exist_ok=True)
    src = sorted(glob.glob(f"{OUT}/anim/a0/f_*.png"))
    for j in range(nfB()): shutil.copy(src[min(j, len(src) - 1)], f"{d}/f_{j + 1:04d}.png")
    print("COPIED b0", nfB())

def money_macro():   # « pas avec de l'argent » : billets + pièces, croix rouge
    box("tb", (40, 40, 1), (0, 0, -.5), mat("tbm", hexc("#3a3f46"), rough=.6), 0)
    for k in range(5): box(f"bill{k}", (2.0, 1.0, .02), (-1.2 + k * .55, .2 + (k % 2) * .5, .03 + k * .02), core.img_mat("billtex", tex_bill("50 €", R3 + "/b50.png")), .01, rot=(0, 0, -20 + k * 11))
    for k in range(7): cyl(f"coin{k}", .32, .08, (1.6 - k * .45, -1.0 + (k % 3) * .3, .05 + (k % 2) * .08), mat("coin", hexc("#d8b04a"), rough=.25, metal=1), 24)
    nf = nfB(); RX = mat("xr", hexc("#ff2020"), emit=hexc("#ff2020"), estr=4)
    x1 = box("x1", (3.0, .3, .1), (0, -.2, .9), RX, .05, rot=(0, 0, 38)); x2 = box("x2", (3.0, .3, .1), (0, -.2, .92), RX, .05, rot=(0, 0, -38))
    for o in (x1, x2): vis(o, (int(nf * .45), nf))
    light("k", "AREA", (2, -4, 6), 900, hexc("#ffffff"), 6); env(); bpy.context.scene.view_settings.exposure = -.2
    shotB((2.2, -7.6, 5.4), (0, 0, 0), (1.8, -6.6, 4.8), (0, 0, 0), lens=34, fstop=2.8, roll=-14)

def borne_macro(state="idle", lens=False, roll=-18):   # la machine, gros plan incliné façon compteur Banque
    interior("smile", state, cam_=lens); bpy.context.scene.view_settings.exposure = -0.45
    light("bmk", "AREA", (2.5, 15.5, 6), 500, hexc("#ffffff"), 2)
    shotB((2.4, 14.2, 4.9), (.1, 17.6, 3.9), (1.9, 15.0, 4.7), (.1, 17.6, 3.9), lens=38, fstop=2.2, roll=roll)

def tongs_macro():
    town3(8); m = tongs_man("tg", -6.2, 2, 0, expr="angry"); tongs(m); env()
    shotB((-3.6, -12.5, 4.2), (-6.2, 2, 2.4), (-4.0, -10.0, 3.4), (-6.2, 2, 1.6), lens=36, fstop=4)

def leo_face(expr, where="street"):
    if where == "street": town3(8); l = leo("leo", -9.5, 4, 0, expr=expr); env()
    elif where == "bus": interior("smile"); l = leo("leo", 0, 13.6, 0, expr=expr)
    elif where == "ceremony": ceremony(nfB()); l = bpy.data.objects  # unused
    faceB(l, 0, d=4.8, push=.6, dzt=-.45)

def mairie_wide():
    ground(); stage(); lu = lustre("lustre", 0, 4.5, 0, expr="grin", z=2.0); nf = nfB()
    for f in range(0, nf + 1, 5): lu.pose(f / FPS, armR=(150 + 10 * math.sin(f / 3), 25))
    red_roofs(); env(); shotB((-8, -30, 9), (0, 12, 8), (-6, -26, 8.5), (0, 12, 8), lens=26, fstop=6)

def lustre_face(expr="grin", stage_=True, wet=False):
    if stage_:
        ground(); stage(); lu = lustre("lustre", 0, 4.5, 0, expr=expr, z=2.0); env()
        for nm in ("stg_mic", "stg_mich"): bpy.data.objects[nm].hide_render = True
    else:
        town3(8); lu = lustre("lustre", -9.5, 2, 0, expr=expr, wet=wet); rainy((-10, 0, 0), (30, 40), nfB()); env(); darken()
    faceB(lu, 0, d=4.8, push=.6, dzt=-.45)

def counter(vals, col, sleeve="#f4f2ec", floor="#9a9a9e"):
    A3.wc(CUR["name"], [0], vals, col, sleeve=sleeve, floor=floor, roll=-22)

def bag_macro():   # le sac oublié, bus vide la nuit
    bus_interior(); box("bag", (1.4, .9, 1.5), (1.2, -3.6, 4.9), mat("lbag", hexc("#d83a2a"), rough=.6), .2)
    box("bagstrap", (.25, .95, 1.2), (1.2, -3.6, 5.9), mat("lbag2", hexc("#a82a1e"), rough=.6), .1)
    indoor(-1.0, world=.05); bpy.data.objects["bi_l"].data.energy = 300
    light("moon", "SPOT", (-3, -8, 7), 1200, hexc("#9ab0ff"), .5); light("bk", "AREA", (3.5, -6, 6), 400, hexc("#ffd8a0"), 2)
    shotB((-1.2, -8.5, 6.4), (1.2, -3.6, 4.9), (-.6, -7.2, 6.0), (1.2, -3.6, 4.9), lens=34, fstop=2.2)

def bills_macro():   # « Dedans, des billets »
    box("tb", (20, 20, 1), (0, 0, -.5), mat("dpfl", hexc("#2a2c30"), rough=.6), 0)
    for k in range(7): box(f"bill{k}", (1.0, .5, .02), (-.3 + k * .1, k * .04, .03 + k * .02), core.img_mat("billtex", tex_bill("50 €", R3 + "/b50.png")), .005, rot=(0, 0, -30 + k * 10))
    box("env", (1.4, .9, .06), (.6, -.5, .02), mat("env", hexc("#efe6cf"), rough=.7), .02, rot=(0, 0, 12))
    light("ek", "SPOT", (.5, -1.5, 5), 900, hexc("#ffcf6a"), .25); night(-0.4, .05)
    shotB((.3, -2.4, 1.9), (0, .1, 0), (.2, -1.9, 1.5), (0, .1, 0), lens=42, fstop=2.0, roll=12)

def lens_macro():   # la caméra de la machine regarde la chauffeuse
    interior("smile", "idle", cam_=True); bpy.context.scene.view_settings.exposure = -0.8
    light("lk", "AREA", (1.5, 16, 6), 200, hexc("#a0b8ff"), 1)
    shotB((.9, 16.9, 4.85), (.2, 17.55, 4.7), (.6, 17.1, 4.8), (.2, 17.55, 4.7), lens=50, fstop=1.8, roll=-10)

def crowd_cheer():
    nf = nfB(); lu, r, l, cr = ceremony(nf)
    for i, p in enumerate(cr): cheer(p, nf, ph=i)
    env(); shotB((0, -24, 5.2), (0, -10, 5.0), (0, -22, 5.2), (0, -10, 5.0), lens=26, fstop=4)

def rosa_stage_face():
    nf = nfB(); lu, r, l, cr = ceremony(nf, rosa_expr="blank"); env(); faceB(r, -25, d=4.2, push=.9, dzt=-.45)

def final_wide():   # le bus repart dans la ville
    town3(14); nf = nfB(); b, _ = bus("bus", -18, 0, 90)
    b.location.y = 0; b.keyframe_insert("location", frame=1); b.location.y = 60; b.keyframe_insert("location", frame=nf)
    env(); shotB((-34, -30, 8), (-18, 10, 4), (-48, -60, 40), (-18, 40, 0), lens=28, fstop=8)

B = {
 "b0": b0, "b1": money_macro, "b2": V.v0,
 "b3": V.v1, "b4": V.v2, "b5": lambda: borne_macro("idle", lens=True), "b6": lambda: borne_macro("green"), "b7": lambda: borne_macro("red", roll=16), "b8": V.v4, "b9": V.v5,
 "b10": V.v6, "b11": V.v22, "b12": tongs_macro, "b13": V.v7, "b14": V.v8, "b15": lambda: leo_face("sad"),
 "b16": V.v9, "b17": V.v10,
 "b18": mairie_wide, "b19": lambda: lustre_face("grin"), "b20": V.v11, "b21": V.v13, "b22": V.v12, "b23": lambda: counter(["30 ANS"], GOLD),
 "b24": V.v15, "b25": lambda: counter(["9 998", "9 999", "10 000"], GOLD), "b26": lambda: lustre_face("smug"),
 "b27": V.v16, "b28": V.v19, "b29": V.v17,
 "b30": V.v18, "b31": V.v19, "b32": lambda: borne_macro("idle", lens=True, roll=14), "b33": V.v20, "b34": V.v21, "b35": lambda: leo_face("joy", "bus"),
 "b36": bag_macro, "b37": V.v24, "b38": V.v23,
 "b39": V.v25, "b40": V.v26, "b41": bills_macro,
 "b42": V.v27, "b43": lens_macro, "b44": V.v28, "b45": V.v29, "b46": V.v25,
 "b47": V.v30, "b48": crowd_cheer, "b49": V.v31,
 "b50": V.v32, "b51": V.v33, "b52": V.v34, "b53": rosa_stage_face,
 "b54": V.v35, "b55": V.v36, "b56": lambda: counter(["10 000", "0"], RED),
 "b57": V.v38, "b58": lambda: lustre_face("sad", stage_=False, wet=True), "b59": V.v39,
 "b60": V.v40, "b61": lambda: leo_face("content", "bus"), "b62": V.v41,
 "b63": V.v42, "b64": V.v43, "b65": final_wide,
}
if __name__ == "__main__":
    for k in ([n for n, _, _ in BC.SHOTS] if A.SEL == "all" else A.SEL.split(",")):
        core.reset(); A._CTR.clear(); CUR["name"] = k; B[k]()
