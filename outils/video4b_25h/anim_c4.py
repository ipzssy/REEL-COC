"""La 25e heure, style Banque du Temps (c4). usage: runb.py anim_c4.py <c1,c2|all> [samples]
Réutilise les plans w* de anim_v4 (recadrés) + inserts dynamiques façon Banque."""
import sys, os, shutil, glob, math
sys.path.insert(0, "/tmp/claude-0/s/047975074569/scratchpad/r2bl")
import anim_v4 as W
from anim_v4 import *
import anim as A
import c4cuts as CC
from PIL import Image, ImageDraw
CUR = {"name": None}
PFX = os.environ.get("C4PFX", "c4_")
def nfC(_=None): return CC.nf_of(CUR["name"])
def goC(_name=None, _nf=None): A.go(PFX + CUR["name"], nfC())
# recul caméra des plans serrés (têtes ~45-50 % de la largeur, comme Banque)
DZ = {"w5": 1.6, "w6": 1.5, "w15": 1.5, "w19": 1.9, "w23": 2.0, "w35": 1.7, "w37": 1.4, "w39": 1.5, "w44": 1.35}
def _away(l, t, k): return tuple(t[i] + (l[i] - t[i]) * k for i in range(3))
def shotC(name, l0, t0, l1, t1, lens=32, fstop=2.8, focus=None, ease="EASE_IN_OUT", lens1=None):
    k = DZ.get(CC.SRC.get(CUR["name"], ""), 1.0)
    if k != 1.0: l0 = _away(l0, t0, k); l1 = _away(l1, t1, k)
    nf = nfC(); c = cam(l0, t0, lens=lens, fstop=fstop, focus=focus or t0)
    camkeys(c, [(1, l0, t0, lens), (nf, l1, t1, lens1 or lens)], ease=ease); goC()
W.nf_of = nfC; W.shot = shotC; W.go = goC

# ------------------------------------------------------------------ inserts
def a0():
    if os.environ.get("TEST") or os.environ.get("NORENDER"): print("BUILT c0 (copy a0)"); return
    d = f"{A.OUT if hasattr(A, 'OUT') else ''}" or ""
    d = f"/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/anim/{PFX}c0"; os.makedirs(d, exist_ok=True)
    src = sorted(glob.glob("/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/anim/a0/f_*.png"))
    for j in range(nfC()): shutil.copy(src[min(j, len(src) - 1)], f"{d}/f_{j + 1:04d}.png")
    print("COPIED c0", nfC())

def tex_face_nohands(label=None):
    p = f"{V4}/clockNH{'_' + label if label else ''}.png"
    if os.path.exists(p): return p
    src = tex_clockface(0, 0, label, p=p + ".tmp.png"); im = Image.open(src).convert("RGB"); d = ImageDraw.Draw(im); c = 512
    d.ellipse((c - 352, c - 352, c + 352, c + 352), fill=(255, 236, 190))   # efface les aiguilles (cadran intérieur)
    for k in range(12):   # remet les chiffres
        nums = ["XII", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI"]; a = math.radians(k * 30 - 90)
        d.text((c + math.cos(a) * 385, c + math.sin(a) * 385), nums[k], font=ftt(70), fill=(40, 26, 10), anchor="mm")
    if label: d.text((c, c + 170), label, font=ftt(90), fill=(170, 30, 20), anchor="mm")
    im.save(p); os.remove(src); return p

def spin(h0, m0, h1, m1, label=None, roll=-14):
    """Gros plan du cadran, aiguilles 3D qui tournent vite jusqu'à l'heure (équivalent du compteur qui défile de Banque)."""
    nf = nfC(); box("bg", (60, 1, 60), (0, 3, 0), mat("bgc", hexc("#120c08"), rough=.8), 0)
    core.card("cf", 8, 8, (0, 0, 0), core.img_mat("cfm" + str(label), tex_face_nohands(label), emit=1.6))
    cyl("ring", 4.3, .5, (0, .32, 0), mat("ring", hexc("#c9a043"), rough=.3, metal=.8), 64, rot=(90, 0, 0))
    K = mat("hand", hexc("#1a120a"), rough=.4, metal=.3)
    ph = core.empty("ph", (0, -.15, 0)); pm = core.empty("pm", (0, -.2, 0))
    box("hh", (.32, .06, 1.9), (0, 0, .85), K, .04, parent=ph); box("hm", (.18, .06, 2.95), (0, 0, 1.35), K, .03, parent=pm)
    sphere("hub", .22, (0, -.25, 0), K)
    t0 = h0 * 60 + m0; t1 = h1 * 60 + m1
    if t1 <= t0: t1 += 720
    for f, tm in ((1, t0 - 90), (int(nf * .7), t1), (nf, t1)):   # 1 h 30 défile en 0,7 du plan puis s'arrête net
        pm.rotation_euler.y = math.radians(tm * 6); ph.rotation_euler.y = math.radians(tm * .5)
        pm.keyframe_insert("rotation_euler", frame=f); ph.keyframe_insert("rotation_euler", frame=f)
    light("ck", "AREA", (2, -6, 5), 500, hexc("#ffd690"), 6); light("cg", "POINT", (0, -3, 0), 300, hexc("#ffb050"), 2)
    indoor(-0.5, world=.05)
    c = cam((3.0, -17.0, 2.6), (0, 0, 0), lens=40, fstop=2.8, focus=(0, 0, 0), roll=roll)
    camkeys(c, [(1, (3.0, -17.0, 2.6), (0, 0, 0), 40), (nf, (1.4, -12.5, 1.1), (0, 0, 0), 40)]); goC()

def drops():
    """La pluie figée en l'air, la caméra glisse entre les gouttes (lampadaire flou derrière)."""
    town3(8); frozen_drops((-12, 8, 0), (12, 12), h=9, k=420, seed=21, r=.045, L=.55); nightlook(expo=-0.4)
    light("dk", "AREA", (-8, -5, 7), 380, hexc("#cfe0ff"), 4, target=(-12, 2, 4))
    shotC("", (-9.5, -7.5, 4.6), (-12, 4, 4.2), (-10.6, -4.0, 4.4), (-12.5, 6, 4.2), lens=40, fstop=2.0)

def nina_face(expr):
    bedroom4(); n = nina("nina", 2, 2, 0, expr=expr)
    light("nfk", "AREA", (3, -6, 8), 260, hexc("#ffd8a0"), 5, target=(2, 2, 4)); indoor(-0.45, world=.1)
    hp = headpos(n); t = (hp.x, hp.y, hp.z - .4)
    shotC("", (hp.x + .6, hp.y - 9.0, hp.z + .1), t, (hp.x + .5, hp.y - 8.1, hp.z + .1), t, lens=46, fstop=2.0)

def steps():
    """Gros plan bas : les chaussures de l'homme en gris qui avancent sur la place figée."""
    plaza_set(0, 0, "25"); nf = nfC(); g = grey_man("gm", 2, 4, 180); mo.walk(g, 0, nf / FPS, [(2, 4, 0), (2, -1.5, 0)])
    frozen_drops((2, 10, 0), (14, 8), h=6, k=120, seed=5); nightlook(expo=-0.35)
    light("sk", "AREA", (5, -6, 3), 700, hexc("#cfe0ff"), 3, target=(2, 0, 1))
    shotC("", (3.4, -7.5, .9), (2, 0, 1.0), (3.2, -6.6, .8), (2, -1.5, 1.0), lens=36, fstop=2.2)

def case():
    """Gros plan de la valise posée, la poignée dorée accroche la lumière."""
    plaza_set(0, 0, "25"); s = suitcase("cs", None, (0, 0, .58)); nightlook(expo=-0.3)
    light("ck2", "SPOT", (2.5, -3, 4), 2200, hexc("#ffe2b0"), .4); light("ck3", "AREA", (-3, 2, 3), 120, hexc(NIGHT_BLUE), 3)
    shotC("", (2.4, -6.2, 2.2), (0, 0, .6), (1.6, -4.6, 1.7), (0, 0, .6), lens=42, fstop=2.4, ease="LINEAR")

INS = {"a0": a0, "spin_minuit": lambda: spin(23, 58, 0, 0), "spin_pile": lambda: spin(23, 59, 0, 0, roll=12),
       "spin_une": lambda: spin(0, 55, 1, 0, "25"), "drops": drops, "nina_grin": lambda: nina_face("smile"),
       "nina_smile": lambda: nina_face("content"), "steps": steps, "case": case}
def build(name):
    CUR["name"] = name; s = CC.SRC[name]
    if s in INS: INS[s]()
    else: W.SH4[s]()
if __name__ == "__main__":
    names = [n for n, *_ in CC.SHOTS] if A.SEL == "all" else A.SEL.split(",")
    for k in names:
        core.reset(); A._CTR.clear(); build(k)
