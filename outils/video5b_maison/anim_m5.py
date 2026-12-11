"""La maison qui rétrécit, style Banque du Temps (m5). usage: runb.py anim_m5.py <m1,m2|all> [samples]
Réutilise les plans h* de anim_v5 (visages reculés) + inserts dynamiques façon Banque."""
import sys, os, shutil, glob, math
sys.path.insert(0, "/tmp/claude-0/s/047975074569/scratchpad/r2bl")
import anim_v5 as W
from anim_v5 import *
import anim as A
import m5cuts as CC
CUR = {"name": None}
PFX = os.environ.get("M5PFX", "m5_")
def nfC(_=None): return CC.nf_of(CUR["name"])
def goC(_name=None, _nf=None): A.go(PFX + CUR["name"], nfC())
DZ = {"h5": 1.6, "h9": 1.5, "h11": 1.6, "h15": 1.4, "h30": 1.6, "h31": 1.2, "h18": 1.6, "h41": 1.4}
def _away(l, t, k): return tuple(t[i] + (l[i] - t[i]) * k for i in range(3))
def shotC(name, l0, t0, l1, t1, lens=32, fstop=2.8, focus=None, ease="EASE_IN_OUT", lens1=None):
    k = DZ.get(CC.SRC.get(CUR["name"], ""), 1.0)
    if k != 1.0: l0 = _away(l0, t0, k); l1 = _away(l1, t1, k)
    nf = nfC(); c = cam(l0, t0, lens=lens, fstop=fstop, focus=focus or t0)
    camkeys(c, [(1, l0, t0, lens), (nf, l1, t1, lens1 or lens)], ease=ease); goC()
W.nf_of = nfC; W.shot = shotC; W.go = goC
def F(ch, rot, d=9.0, **kw): W.face("", ch, rot, d=d, **kw)
def S(l0, t0, l1, t1, **kw): shotC("", l0, t0, l1, t1, **kw)

def a0():
    if os.environ.get("TEST") or os.environ.get("NORENDER"): print("BUILT m0 (copy a0)"); return
    d = f"/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/anim/{PFX}m0"; os.makedirs(d, exist_ok=True)
    src = sorted(glob.glob("/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/anim/a0/f_*.png"))
    for j in range(nfC()): shutil.copy(src[min(j, len(src) - 1)], f"{d}/f_{j + 1:04d}.png")
    print("COPIED m0", nfC())

def liar_face():
    lies_street(mansion=False); env(); nf = nfC()
    h = scaled_house("liar_h", (1, -100, 0), -90, .9, tint="#e8c9a0", seed=12)
    m = person("liar", -3.5, -90, -90, 7, expr="smug"); ex(m, nf / FPS * .35, "shock")
    F(m, -90, d=8.5, lens=44)

def truth_crowd():
    cr = square_crowd("happy"); nf = nfC()
    for k, c in enumerate(cr): cheer(c, nf, ph=k * .6)
    S((-2, -17, 6.5), (1, 10, 4.4), (-1, -13.5, 5.8), (1, 10, 4.4), lens=30, fstop=4)

def bread_macro():
    import rbakery as RB
    RB.interior("bk"); indoor(-0.1, world=.3)
    for k in range(5): RB.pastry(f"pain{k}", "baguette" if k % 2 else "croissant", (-.4, 5 + k * 1.4, 2.9))
    core.card("dhier", 2.8, 1.1, (-.3, 6.4, 3.7), core.img_mat("dhierm", tex_sign("PAIN D'HIER", bg=(255, 248, 220), fg=(200, 40, 30), size=110), emit=.3), facing="-X")
    keylight("bmk", (-6, 4, 6), (-.3, 6.4, 3.5), 260)
    S((-4.6, 4.9, 4.3), (-.3, 6.4, 3.5), (-3.3, 5.8, 3.9), (-.3, 6.4, 3.5), lens=40, fstop=2.6)

def vase_macro():
    home_room("hk", tiny=False, table=False); indoor(-0.15, world=.25)
    V = mat("vase", hexc("#3a7ad8"), rough=.2, coat=.6)
    for k in range(7): box(f"shard{k}", (.7, .5, .12), (-1 + (k % 4) * .7, -.5 + (k // 4) * .8, .1), V, .05, rot=(0, 0, k * 37))
    kid("k1", -2.6, 2, 0, 3, expr="worried"); kid("k2", 0, 2.4, 0, 8, expr="sad_tear"); kid("k3", 2.6, 2, 0, 15, expr="worried")
    keylight("vmk", (0, -8, 5), (0, 0, .5), 300)
    S((-1.4, -3.2, 3.6), (0, 0, .1), (-.8, -2.2, 2.6), (0, 0, .1), lens=34, fstop=2.8)

def tiny_night():
    lies_street(mansion=False); nightlook(expo=-0.15)
    light("tnk", "AREA", (-8, LY - 4, 6), 260, hexc("#ffd090"), 4, target=(1, LY, 1))
    S((-20, LY - 5, 4.5), (1, LY, 1.5), (-16, LY - 4, 3.8), (1, LY, 1.4), lens=32, fstop=4)

def mansion_tilt():
    lies_street(); env()
    S((-30, 110, 2.5), (1, 128, 6), (-29, 112, 2.5), (1, 128, 46), lens=24, fstop=8)

def mm_macro():
    lies_street(); env(); nf = nfC()
    core.card("rulmm", 1.4, 8.2, (-.3, 116, 6.0), core.img_mat("rulm", tex_ruler(), emit=.1), facing="-X")
    box("markmm", (.1, 2.4, .18), (-.4, 116, 9.6), mat("markr", hexc("#e8282a"), emit=hexc("#e8282a"), estr=1.5), .02)
    S((-6.6, 116, 9.5), (0, 116, 9.3), (-5.6, 116, 9.35), (0, 116, 9.3), lens=50, fstop=4)

def window_macro():
    lies_street(); dusk()
    core.card("fauxwin", 6, 6, (-.05, 122, 56.5), core.img_mat("fwm", tex_painted_window(), emit=.15), facing="-X")
    S((-8.5, 120.4, 57.0), (0, 122.6, 56.3), (-4.8, 122.2, 56.5), (0, 122.6, 56.3), lens=40, fstop=4)

def carton_macro():
    lies_street(); dusk()
    core.card("patch", 4, 4, (-.05, 124, 4.2), core.img_mat("ptm", tex_facade_patch(), emit=.1), facing="-X")
    keylight("cmk", (-5, 121, 6), (0, 124, 4.2), 200)
    S((-3.4, 122.6, 4.8), (0, 124, 4.2), (-2.1, 123.4, 4.4), (0, 124, 4.2), lens=40, fstop=2.8)

def cabin_macro():
    lies_street(mansion=True); dusk()
    S((15, 117, 3.2), (8, 128, 1.6), (13.2, 120, 2.7), (8, 128, 1.6), lens=32, fstop=3.2)

def mom_worried():
    home_room("hr", tiny=True); indoor(-0.15, world=.18); m = maman("mom", 1.8, 3.6, 90, expr="worried")
    keylight("mwk", (6, 1, 5.2), (1.8, 3.6, 4.6), 220)
    F(m, 90, d=6.8, lens=40)

def grow_macro():
    nf = nfC(); growing_street(nf, .3, .62); nightlook(expo=-0.2)
    light("gmk", "AREA", (-16, LY, 18), 900, hexc("#ffe0b0"), 10, target=(4, LY, 6))
    S((-19, LY - 9, 2.6), (1, LY, 3.5), (-18, LY - 8, 2.6), (1, LY, 7), lens=28, fstop=5.6)

def neighbors_out():
    lies_street(mansion=False, leo_s=.95); dusk(); nf = nfC()
    for k in range(6):
        y = STREET_Y0 + (k % 3) * 22 + (k // 3) * 66 + 4; x0 = -3.5 - (k % 2) * 1.5
        p = person(f"no{k}", x0, y, 90, 80 + k, expr="pop_shock")
        mo.walk(p, 0, nf / FPS, [(x0, y, 0), (x0 - 7, y + 2, 0)])
    S((-26, LY - 34, 5.5), (-8, LY - 12, 3), (-25, LY - 31, 5.3), (-8, LY - 10, 3), lens=28, fstop=5.6)

def neighbor_face():
    lies_street(); dusk(); p = person("nbf", -14, 100, 0, 52, expr="determined")
    F(p, 0, d=9.0, lens=44)

def _mayor_set():
    lies_street(mansion=False); dusk(); mansion_facade(fallen=1.0, show_back=False)
    shoebox_house("shoe", 3.4, 127.2, -90)
    m = le_maire("mayor", 4.2, 129.0, -90, expr="pop_shock"); m.pose(0, hipz=-1.8, legL=(90, 0), legR=(90, 0))
    keylight("msk", (-4, 122, 5), (4, 127, 2.5), 300); return m

def mayor_face():
    m = _mayor_set(); F(m, -90, d=8.5, lens=44)

def shoebox_macro():
    _mayor_set()
    S((15, 120.5, 4.2), (4.0, 127.8, 1.2), (13, 121.8, 3.6), (4.0, 127.8, 1.2), lens=30, fstop=4)

def _mom_street():
    lies_street(mansion=False, leo_s=.95); env()
    return maman("mom", -6, LY - 1.8, 180, expr="smile", haircut=True, sash=True)

def mom_mayor_face():
    m = _mom_street(); F(m, 180, d=13.0, lens=42, dzt=.5)

def haircut_macro():
    m = _mom_street(); hp = headpos(m); t = (hp.x, hp.y, hp.z + 2.2)
    S((hp.x + 3.0, hp.y + 14, hp.z + 1.0), (hp.x, hp.y, hp.z + 1.2), (hp.x + 2.0, hp.y + 11.5, hp.z + 1.2), (hp.x, hp.y, hp.z + 1.4), lens=40, fstop=2.8)

def leo_oui():
    lies_street(mansion=False, leo_s=.95); env(); l = malo("leo", -6, LY + 2.2, 0, expr="toothy")
    F(l, 0, d=9.0, lens=44)

def leo_joy():
    home_room("hb", tiny=False, table=False); indoor(-0.35, world=.2); nf = nfC(); l = malo("leo", 0, 3, 0, expr="joy")
    for k, c in enumerate([kid("f0", -3, 2, 30, 70, expr="laugh_smug"), kid("f1", 3, 2.2, -30, 71, expr="joy")]): cheer(c, nf, ph=k * .6)
    F(l, 0, d=9.0, lens=44)

def ruler_leo():
    lies_street(mansion=False, leo_s=.95); env(); nf = nfC()
    core.card("rull", 1.4, 8.2, (-.05, LY + 4, 6.0), core.img_mat("rulm", tex_ruler(), emit=.1), facing="-X")
    mk = box("markl", (.1, 2.4, .18), (-.15, LY + 4, 9.6), mat("markr", hexc("#e8282a"), emit=hexc("#e8282a"), estr=1.5), .02)
    for f, z in ((1, 9.6), (int(nf * .22), 9.6), (int(nf * .38), 9.12), (nf, 9.12)):
        mk.location.z = z; mk.keyframe_insert("location", frame=f)
    S((-6.5, LY + 4, 9.4), (0, LY + 4, 9.3), (-5.8, LY + 4, 9.3), (0, LY + 4, 9.2), lens=50, fstop=4)

INS = {k: v for k, v in globals().items() if callable(v) and k in {x[3] for x in CC.SHOTS} and not (k[0] == "h" and k[1:].isdigit())}
def build(name):
    CUR["name"] = name; s = CC.SRC[name]
    if s in INS: INS[s]()
    else: W.SH5[s]()
if __name__ == "__main__":
    names = [n for n, *_ in CC.SHOTS] if A.SEL == "all" else A.SEL.split(",")
    for k in names:
        core.reset(); A._CTR.clear(); build(k)
