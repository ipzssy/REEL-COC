"""La lettre de mes 80 ans, style Banque du Temps (l6). usage: runb.py anim_l6.py <l1,l2|all> [samples]
Réutilise les plans g* de anim_v6 (visages reculés) + inserts dynamiques façon Banque."""
import sys, os, shutil, glob, math
sys.path.insert(0, "/tmp/claude-0/s/047975074569/scratchpad/r2bl")
import anim_v6 as W
from anim_v6 import *
import anim as A
import l6cuts as CC
CUR = {"name": None}
PFX = os.environ.get("L6PFX", "l6_")
def nfC(_=None): return CC.nf_of(CUR["name"])
def goC(_name=None, _nf=None): A.go(PFX + CUR["name"], nfC())
DZ = {"g9": 1.6, "g18": 1.7, "g29": 1.6, "g35": 1.4, "g37": 1.7}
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
    if os.environ.get("TEST") or os.environ.get("NORENDER"): print("BUILT l0 (copy a0)"); return
    d = f"/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/anim/{PFX}l0"; os.makedirs(d, exist_ok=True)
    src = sorted(glob.glob("/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/anim/a0/f_*.png"))
    for j in range(nfC()): shutil.copy(src[min(j, len(src) - 1)], f"{d}/f_{j + 1:04d}.png")
    print("COPIED l0", nfC())


def chersam_macro():
    hr("kt"); indoor(-0.1, world=.25)
    core.card("page", 4, 5.5, (0, 4, 5), core.img_mat("cs80", tex_letter(["Cher Sam,", "C'est toi,", "à 80 ans."], f"{V6}/chersam80.png"), emit=.12))
    keylight("pk", (-4, -3, 9), (0, 4, 5), 200)
    S((-.4, -4.6, 5.4), (0, 4, 5.0), (.3, -3.4, 5.1), (0, 4, 5.0), lens=24, fstop=5.6)

def pages_fan():
    hr("kt"); family_table("ft"); indoor(-0.15, world=.22); keylight("pfk", (-4, -2, 10), (0, 3.2, 3.2), 300)
    for k, t in enumerate(tex_ines_pages()):
        flat(core.card(f"fp{k}", 1.6, 2.2, (-1.5 + k * 1.5, 3.2, 3.23 + k * .01), core.img_mat(f"fpm{k}", t, emit=.1)), -12 + k * 12)
    S((0, 1.0, 9.4), (0, 3.2, 3.2), (0, 1.9, 8.0), (0, 3.2, 3.2), lens=30, fstop=4)

def house_front():
    lies_street(leo_s=.9, mansion=False); env()
    S((-24, LY - 16, 6), (1, LY, 6), (-20, LY - 12, 5.5), (1, LY, 6), lens=28, fstop=8)

def sam_face():
    ch = kitchen(people=("sam", "mom"), ex_={"sam": "smile"}); F(ch["sam"], 90, d=9.0, lens=44)
def ines_joy():
    ch = kitchen(people=("ines", "dad"), ex_={"ines": "joy"}); F(ch["ines"], -90, d=9.0, lens=44)
def sam_shock():
    ch = kitchen(people=("sam", "mom"), ex_={"sam": "pop_shock"}); F(ch["sam"], 90, d=9.0, lens=44)
def dad_face():
    ch = kitchen(ex_={"dad": "sad", "mom": "sad_tear"}); F(ch["dad"], 0, d=9.0, lens=44)

def postman_face():
    lies_street(leo_s=.9, mansion=False); env(); p = postman("post", -6.4, LY - 1, -90, expr="neutral"); p.pose(0, head=(60, 8, 0))
    F(p, -90, d=9.0, lens=44)

def env_macro():
    kitchen(people=()); flat_env("env", (0, 3, 3.22), 1.0, 8)
    S((0, -.2, 6.6), (0, 3, 3.2), (0, .9, 5.4), (0, 3, 3.2), lens=34, fstop=4)

def pages_blank():
    bedroom4(lamp=True); indoor(-0.4, world=.12)
    for k, t in enumerate(tex_ines_pages()):
        flat(core.card(f"bp{k}", 1.1, 1.5, (-4.1 - k * .35, 5.2 + k * .5, 4.07 + k * .01), core.img_mat(f"bpm{k}", t, emit=.1)), -15 + k * 12)
    flat(core.card("bblank", 1.1, 1.5, (-5.6, 6.4, 4.1), core.img_mat("blankm", tex_blank(), emit=.12)), 8)
    box("bed_top", (5, 5, .3), (-4.8, 5.6, 3.85), mat("blk#5a4ab0", hexc("#5a4ab0"), rough=.85), .1)
    keylight("pbk", (-2, 2, 9), (-4.8, 5.7, 4.1), 260)
    S((-4.4, 2.6, 7.6), (-4.8, 5.8, 4.1), (-4.6, 3.6, 6.4), (-4.8, 5.8, 4.1), lens=32, fstop=3.2)

def ines_face():
    bedroom4(lamp=True); indoor(-0.4, world=.12)
    i = ines6("ines", -2.9, 4.2, 45, expr="sad", z=1.9); i.pose(0, hipz=-1.8, legL=(90, 0), legR=(90, 0), armL=(20, 5), armR=(20, -5))
    keylight("ifk", (2, -2, 9), (-2.9, 4.2, 4.5), 300); F(i, 45, d=9.0, lens=44)

def lemon_macro():
    hr("kt"); family_table("ft"); indoor(-0.1, world=.25)
    L = mat("lemon", hexc("#f2d21e"), rough=.4); P = mat("lemonp", hexc("#fff2a0"), rough=.6)
    sphere("lemon", .45, (.6, 3.4, 3.6), L, scale=(1, 1, .8)); cyl("half", .42, .2, (-.3, 2.9, 3.35), P, 20)
    flat(core.card("lpage", 1.6, 2.2, (-.4, 3.6, 3.23), core.img_mat("lpm", tex_lemon(sig=False), emit=.1)), 10)
    light("lmk", "AREA", (-4, -2, 8), 500, hexc("#ffd8a0"), 4, target=(0, 3.2, 3.3))
    S((-1.4, -.6, 5.6), (0, 3.2, 3.3), (-.9, .6, 4.8), (0, 3.2, 3.3), lens=40, fstop=2.4)

def bus_card():
    schoolyard(); env(); bus("sbus", -2, 2, 0, col=BUS_Y, length=24)
    S((28, -16, 6.5), (2, 2, 3.5), (23, -12.5, 5.8), (2, 2, 3.5), lens=28, fstop=5.6)

def cal14():
    bedroom4(lamp=True); indoor(-0.3, world=.15)
    for o in list(bpy.data.objects):
        if "cal" in o.name.lower() and o.type == "MESH" and o.location.x < -10: bpy.data.objects.remove(o, do_unlink=True)
    core.card("cal14", 4, 4.7, (-11.5, 2, 7.5), core.img_mat("cal14m", tex_cal_day(14, "JUIN", f"{V6}/cal14.png"), emit=.2), facing="+X")
    keylight("c14k", (-4, -2, 9), (-11.5, 2, 7.5), 250)
    S((-3.0, .8, 7.6), (-11.5, 2, 7.5), (-5.2, 1.4, 7.5), (-11.5, 2, 7.5), lens=36, fstop=4)

def gp_face():
    hr("kt"); family_table("ft"); indoor(-0.1, world=.25); g = grandpa6("gp", 1.8, 5.8, -20, expr="laugh_smug")
    light("gpw", "AREA", (-6, -4, 9), 700, hexc("#ffd8a0"), 6, target=(1.8, 5.8, 4.5)); F(g, -20, d=9.0, lens=44)

def archives_sign():
    post_office("po"); indoor(-0.2, world=.25); keylight("ask", (12, 16, 9), (19.3, 22, 6.6), 300)
    S((13.5, 19.0, 6.8), (19.3, 22, 6.6), (15.6, 20.6, 6.7), (19.3, 22, 6.6), lens=34, fstop=4)

def old_letter():
    hr("kt"); indoor(-0.2, world=.2)
    core.card("old", 4, 5.5, (0, 4, 5), core.img_mat("oldm", tex_lemon(sig=False, aged=True), emit=.12))
    keylight("pk", (-4, -3, 9), (0, 4, 5), 220)
    S((.3, -4.4, 5.3), (0, 4, 5.0), (-.2, -3.4, 5.1), (0, 4, 5.0), lens=24, fstop=5.6)

INS = {k: v for k, v in globals().items() if callable(v) and k in {x[3] for x in CC.SHOTS} and not (k[0] == "g" and k[1:].isdigit())}
def build(name):
    CUR["name"] = name; s = CC.SRC[name]
    if s in INS: INS[s]()
    else: W.SH6[s]()
if __name__ == "__main__":
    names = [n for n, *_ in CC.SHOTS] if A.SEL == "all" else A.SEL.split(",")
    for k in names:
        core.reset(); A._CTR.clear(); build(k)
