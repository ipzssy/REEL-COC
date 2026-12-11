"""Baron Pistache, style Banque du Temps (z7). usage: runb.py anim_z7.py <z1,z2|all> [samples]
Réutilise les scènes r* de anim_r3 avec des durées calées sur les mots et des visages moins serrés."""
import sys, os, shutil, glob
sys.path.insert(0, "/tmp/claude-0/s/047975074569/scratchpad/r2bl")
import anim_r3 as W
import r3kit as RK
import anim as A
import z7cuts as CC
from anim_r3 import *
CUR = {"name": None}
PFX = os.environ.get("Z7PFX", "z7_")
FK = float(os.environ.get("Z7FK", "1.45"))       # recul des visages (style Banque : visage ~45-50 % de la largeur)
DZ = {"r8": 1.7}                               # recul caméra par scène source
def nfC(_=None): return CC.nf_of(CUR["name"])
def goC(_name=None, _ids=None): A.go(PFX + CUR["name"], nfC())
def _away(l, t, k): return tuple(t[i] + (l[i] - t[i]) * k for i in range(3))
_face = W.face
def faceC(name, ids, ch, d=4.4, **kw): _face(name, ids, ch, d=d * FK, **kw)
def shotC(name, ids, l0, t0, l1, t1, lens=32, fstop=2.8, focus=None, ease="EASE_IN_OUT"):
    k = DZ.get(CC.SRC.get(CUR["name"], ""), 1.0)
    if k != 1.0: l0 = _away(l0, t0, k); l1 = _away(l1, t1, k)
    nf = nfC(); c = cam(l0, t0, lens=lens, fstop=fstop, focus=focus or t0); W.camk(c, nf, l0, t0, l1, t1, lens, ease=ease); goC()
W.nfr3 = nfC; RK.nfr3 = nfC; W.go3 = goC; W.shot = shotC; W.face = faceC

def a0():
    if os.environ.get("TEST") or os.environ.get("NORENDER"): print("BUILT z0 (copy a0)"); return
    d = f"/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/anim/{PFX}z0"; os.makedirs(d, exist_ok=True)
    src = sorted(glob.glob("/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/anim/a0/f_*.png"))
    for j in range(nfC()): shutil.copy(src[min(j, len(src) - 1)], f"{d}/f_{j + 1:04d}.png")
    print("COPIED z0", nfC())

# --- corrections livraison : plans illisibles (épingle, armoire, baron)
_r39 = W.SH3["r39"]
def r39b():
    _shot = W.shot
    def wide(name, ids, l0, t0, l1, t1, **kw): _shot(name, ids, (.4, -15, 2.2), (1.3, 0, .2), (.4, -13.5, 2.0), (1.3, 0, .2), lens=40, fstop=5)
    W.shot = wide
    try: _r39()
    finally: W.shot = _shot
def r50b():
    _shot = W.shot
    def lit(name, ids, l0, t0, l1, t1, **kw):
        d = bpy.data.objects["wd_sdoor"]; d.animation_data_clear(); nf = nfC()
        d.location.x = 0; d.keyframe_insert("location", frame=1); d.location.x = 2.6; d.keyframe_insert("location", frame=int(nf * .45))
        for c in [o for o in bpy.data.objects if o.name.startswith("wd_coat") and abs(o.location.x) < 1.5]:
            x0 = c.location.x; c.keyframe_insert("location", frame=1); c.location.x = x0 + (1.6 if x0 > 0 else -1.6); c.keyframe_insert("location", frame=int(nf * .35))
        light("wd_fill", "POINT", (0, -2.5, 8), 1800, hexc("#ffe0b0"), .6); bpy.context.scene.view_settings.exposure = 0.0
        Fm = mat("sdframe", hexc("#f2e6c8"), rough=.4)
        for x in (-1.3, 1.3): box(f"sdf{x}", (.25, .3, 7.4), (x, 2.55, 4.3), Fm, .03)
        box("sdft", (2.85, .3, .3), (0, 2.55, 8.0), Fm, .03)
        Dp = mat("sdpanel", hexc("#6a4a2a"), rough=.5); pv = core.empty("sdpv", (-1.15, 2.5, 0))
        box("sdp", (2.3, .15, 7.2), (1.15, 0, 4.3), Dp, .03, parent=pv); sphere("sdk", .18, (2.0, -.2, 4.2), mat("sdknob", hexc("#e0b040"), metal=.8, rough=.3), parent=pv)
        pv.rotation_euler.z = math.radians(-35)
        light("sdglow", "POINT", (0, 3.6, 4.5), 3000, hexc("#ffc060"), .4)
        _shot(name, ids, (.8, -7.5, 6.2), (0, 2.5, 5.2), (.4, -5.5, 5.8), (0, 2.5, 5.0), lens=30, fstop=4)
    W.shot = lit
    try: W.SH3["_r50"]()
    finally: W.shot = _shot
def r63b():
    box("rm", (40, .4, 30), (0, 4, 15), mat("hwall", hexc("#5a1418"), rough=.6), 0); box("fl", (40, 40, .2), (0, 0, -.1), checker_mat("hck", .15), 0)
    wardrobe(); nf = nfC(); b = baron("baron", -3, -8, 150, mask=True)
    b.walk(0, nf / FPS, (-3, -8, 0), (-1.2, -4.8, 0), rate=1.4)
    indoor(0.1, world=.2); light("k63", "AREA", (-6, -14, 10), 6000, hexc("#ffd8a8"), 6, target=(-2, -6, 4))
    shotC("r63", [63], (-9, -16, 6.4), (-1.6, -5, 5), (-8, -14.5, 6.2), (-1.4, -4.6, 5), lens=32, fstop=4)
W.SH3["_r50"] = W.SH3["r50"]; W.SH3["r39"] = r39b; W.SH3["r50"] = r50b; W.SH3["r63"] = r63b

def build(name):
    CUR["name"] = name; s = CC.SRC[name]
    if s == "a0": a0()
    else: W.SH3[s]()
if __name__ == "__main__":
    names = [n for n, *_ in CC.SHOTS] if A.SEL == "all" else A.SEL.split(",")
    for k in names:
        core.reset(); A._CTR.clear(); build(k)
