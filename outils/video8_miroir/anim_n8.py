"""Le miroir en avance, style Banque du Temps (n8). usage: runb.py anim_n8.py <n1,n2|all> [samples]
Décors de anim_v6 (rue, école, car) + salle de bain à faux miroir : le reflet est un double placé derrière un trou du mur,
dans une pièce symétrique, ce qui permet au reflet d'agir seul."""
import sys, os, shutil, glob, math
sys.path.insert(0, "/tmp/claude-0/s/047975074569/scratchpad/r2bl")
import anim_v6 as W
from anim_v6 import *
from v4kit import tex_tag, grey_man, nightlook
from v3kit import rainy
from anim3 import headpos
import anim as A
import n8cuts as CC
from PIL import Image, ImageDraw, ImageFilter
CUR = {"name": None}
PFX = os.environ.get("N8PFX", "n8_")
V8 = "/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/v8tex"; os.makedirs(V8, exist_ok=True)
def nfC(_=None): return CC.nf_of(CUR["name"])
def goC(_name=None, _nf=None): A.go(PFX + CUR["name"], nfC())
def shotC(name, l0, t0, l1, t1, lens=32, fstop=2.8, focus=None, ease="EASE_IN_OUT", lens1=None):
    nf = nfC(); c = cam(l0, t0, lens=lens, fstop=fstop, focus=focus or t0)
    camkeys(c, [(1, l0, t0, lens), (nf, l1, t1, lens1 or lens)], ease=ease); goC()
W.nf_of = nfC; W.shot = shotC; W.go = goC
def F(ch, rot, d=9.0, **kw): W.face("", ch, rot, d=d, **kw)
def S(l0, t0, l1, t1, **kw): shotC("", l0, t0, l1, t1, **kw)
def T(fr): return nfC() / FPS * fr

def a0():
    if os.environ.get("TEST") or os.environ.get("NORENDER"): print("BUILT n0 (copy a0)"); return
    d = f"/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/anim/{PFX}n0"; os.makedirs(d, exist_ok=True)
    src = sorted(glob.glob("/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/anim/a0/f_*.png"))
    for j in range(nfC()): shutil.copy(src[min(j, len(src) - 1)], f"{d}/f_{j + 1:04d}.png")
    print("COPIED n0", nfC())

# ------------------------------------------------------------------ textures
def tex_fog(txt, p, mirror=False, w=900, h=700):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    for k in range(260):
        import random as R; r = R.Random(k)
        x, y, s = r.randint(0, w), r.randint(0, h), r.randint(60, 160); d.ellipse((x - s, y - s, x + s, y + s), fill=(235, 240, 245, 14))
    im = im.filter(ImageFilter.GaussianBlur(30)); d = ImageDraw.Draw(im)
    if txt:
        f = fh(150); lines = txt.split("\n"); y = h / 2 - len(lines) * 85
        for ln in lines:
            tw = d.textlength(ln, font=f); d.text(((w - tw) / 2, y), ln, font=f, fill=(255, 255, 255, 235)); y += 170
    if mirror: im = im.transpose(Image.FLIP_LEFT_RIGHT)
    im.save(p); return p

# ------------------------------------------------------------------ faux miroir
TILE = "#dfeef2"
def mroom(n, yw=10.0, hole=(-3.0, 3.0, 3.2, 9.2), wall=TILE, floor="#b8c8cc", depth=20, frame="#c8ccd2", night=False):
    """Mur en y=yw percé d'un trou (le miroir) + pièce symétrique derrière."""
    Wm = mat(n + "_w", hexc(wall), rough=.7); Fm = mat(n + "_f", hexc(floor), rough=.5)
    x0, x1, z0, z1 = hole; H = 16
    box(n + "_fl", (30, 2 * depth + 30, .4), (0, yw, -.2), Fm, 0)
    box(n + "_wl", (10 + x0 + 5, .4, H), ((-15 + x0) / 2, yw, H / 2), Wm, 0); box(n + "_wr", (15 - x1, .4, H), ((15 + x1) / 2, yw, H / 2), Wm, 0)
    box(n + "_wb", (x1 - x0, .4, z0), ((x0 + x1) / 2, yw, z0 / 2), Wm, 0); box(n + "_wt", (x1 - x0, .4, H - z1), ((x0 + x1) / 2, yw, (H + z1) / 2), Wm, 0)
    for sx in (-10, 10):
        box(f"{n}_side{sx}", (.4, 2 * depth + 10, H), (sx, yw, H / 2), Wm, 0)
    box(n + "_back", (30, .4, H), (0, yw + depth, H / 2), Wm, 0); box(n + "_front", (30, .4, H), (0, yw - depth, H / 2), Wm, 0)
    Fr = mat(n + "_fr", hexc(frame), rough=.25, metal=.6)
    for (sx, sz, x, z) in (((x1 - x0) + .8, .4, (x0 + x1) / 2, z0 - .2), ((x1 - x0) + .8, .4, (x0 + x1) / 2, z1 + .2), (.4, z1 - z0, x0 - .2, (z0 + z1) / 2), (.4, z1 - z0, x1 + .2, (z0 + z1) / 2)):
        box(f"{n}_fr{x}{z}", (sx, .5, sz), (x, yw - .15, z), Fr, .04)
        box(f"{n}_frb{x}{z}", (sx, .5, sz), (x, yw + .15, z), Fr, .04)
    G = mat(n + "_gl", hexc("#cfe6f0"), rough=.05, alpha=.07)
    plane(n + "_glass", x1 - x0, z1 - z0, ((x0 + x1) / 2, yw - .05, (z0 + z1) / 2), G, rot=(90, 0, 0))
    S_ = mat(n + "_sink", hexc("#f6f8fa"), rough=.2)
    for yy in (yw - 1.6, yw + 1.6):
        box(f"{n}_cnt{yy}", (9, 2.6, .5), (0, yy, 3.0), mat(n + "_cn", hexc("#8a6a50"), rough=.5), .06)
        box(f"{n}_cb{yy}", (8.6, 2.4, 2.8), (0, yy, 1.4), mat(n + "_cbm", hexc("#e8e2d8"), rough=.6), .06)
        cyl(f"{n}_bowl{yy}", 1.1, .3, (0, yy, 3.35), S_, 24)
        cyl(f"{n}_cup{yy}", .25, .7, (2.6, yy, 3.6), mat(n + "_cupm", hexc("#3a9ad8"), rough=.4), 16)
    pw = 160 if night else 420
    for yy in (yw - 6, yw + 6):
        light(f"{n}_l{yy}", "POINT", (0, yy, 12), pw, hexc("#fff0d8"), 1.0)
    indoor(-0.35 if night else -0.1, world=.12 if night else .25)

def mirror_y(yw, y): return 2 * yw - y
def pair(fn, n, x, y, rot, yw=10.0, ex_r=None, **kw):
    a = fn(n, x, y, rot, **kw); kw2 = dict(kw)
    if ex_r: kw2["expr"] = ex_r
    b = fn(n + "_r", x, mirror_y(yw, y), 180 - rot, **kw2); return a, b

def bath(noe_ex="content", refl_ex=None, night=False, refl=True, y=6.5):
    mroom("bt", night=night)
    if refl: return pair(sam, "noe", 0, y, 180, ex_r=refl_ex or noe_ex, expr=noe_ex)
    return sam("noe", 0, y, 180, expr=noe_ex), None

def brush(ch):
    box(ch.name + "_tb", (.12, .9, .12), (.25, -.9, -.45), mat("tbm", hexc("#2ad86a"), rough=.4), .03, parent=ch.head)

def fog_card(n, txt, mirror=False, x=0, z=6.2, s=1.0, grow=None, y=9.88):
    p = tex_fog(txt, f"{V8}/{n}.png", mirror=mirror)
    o = core.card(n, 4.6 * s, 3.6 * s, (x, y, z), core.img_mat(n + "m", p, alpha=True, emit=.25))
    if grow:
        f0, f1 = grow; o.scale = (.05, 1, .05); o.keyframe_insert("scale", frame=f0); o.scale = (1, 1, 1); o.keyframe_insert("scale", frame=f1)
    return o

# reflection position in the bath: noé y=6.5 -> refl y=13.5
RH_ = 13.5
def over_shoulder(lens=38, k0=(2.2, 1.0, 7.0), k1=(1.6, 2.6, 6.8), tgt=(0, RH_, 6.0)):
    S(k0, tgt, k1, tgt, lens=lens, fstop=3.2)

# ================================================================== shots
def mirror_wide():                       # « les miroirs »
    a, b = bath("content"); a.pose(0, armR=(20, -5)); b.pose(0, armR=(20, -5))
    S((-6.5, -2, 6), (0, 10, 5.2), (-5.2, -.6, 5.8), (0, 10, 5.2), lens=26, fstop=5)

def tag10():                             # « dix secondes »
    mroom("bt"); core.card("t10", 5, 1.85, (0, 9.85, 6.2), core.img_mat("t10m", tex_tag("+10 SECONDES", f"{V8}/t10.png"), emit=.4))
    S((0, -1.8, 6.4), (0, 10, 6.2), (0, -.2, 6.3), (0, 10, 6.2), lens=30, fstop=5)

def refl_ahead():                        # le reflet lève la main avant lui
    a, b = bath("content", refl_ex="smile"); nf = nfC()
    b.pose(0, armR=(10, -5)); b.pose(T(.2), armR=(150, -15)); a.pose(0, armR=(10, -5)); a.pose(T(.85), armR=(10, -5)); a.pose(T(1.0), armR=(60, -10))
    over_shoulder()

def street_people():                     # personne ne se fait surprendre
    lies_street(leo_s=.9, mansion=False); env(); nf = nfC()
    for k, (x, y) in enumerate(((-9, LY - 8), (-10.5, LY + 2), (-8.5, LY + 10))):
        p = person(f"pp{k}", x, y, 180, 40 + k, expr="content"); p.walk(0, nf / FPS, (x, y, 0), (x, y + 4, 0), rate=2.0)
    S((-12.5, LY - 24, 6.2), (-9, LY, 4), (-11.8, LY - 20, 5.8), (-9, LY + 3, 4), lens=30, fstop=5)

def shop_mirror(n, people, x0=-12, yw=10.0):
    """Vitrine-miroir de rue : mur de boutique à trou + passants reflétés."""
    mroom(n, yw=yw, hole=(-6, 6, 1.0, 9.0), wall="#e8d6b8", floor="#b8b0a2", frame="#3a2a1a")
    for (nm, x, y, rot, seed, ex_, refl) in people:
        if refl: pair(person, nm, x, y, rot, yw=yw, seed=seed, expr=ex_)
        else: person(nm, x, y, rot, seed, expr=ex_)

def trip_refl():                         # le reflet trébuche
    shop_mirror("sm", [("pa", 0, 6.5, 180, 44, "content", False)]); nf = nfC()
    r = person("pa_r", 0, 13.5, 0, 44, expr="pop_shock"); r.pose(0, torso=(0, 0, 0)); r.pose(T(.4), torso=(0, 35, 0), armL=(90, 30), armR=(90, -30), legL=(-30, 0))
    S((5.0, 2.6, 6.2), (0, 13, 4.5), (4.2, 4.0, 6.0), (0, 13, 4.5), lens=34, fstop=4)

def step_macro():                        # il fait attention à la marche
    lies_street(leo_s=.9, mansion=False); env(); nf = nfC()
    box("stp", (6, 3, .8), (-9.5, LY + 2, .4), mat("stpm", hexc("#c8c2b8"), rough=.7), .08)
    p = person("ps", -9.5, LY - 1, 180, 44, expr="content"); p.pose(0, legL=(0, 0)); p.pose(T(.6), legL=(60, 0)); p.pose(T(1), legL=(40, 0), loc=(-9.5, LY + .3, 0))
    S((-14, LY - 3, 2.2), (-9.5, LY + 1.5, 1.0), (-13, LY - 2, 1.8), (-9.5, LY + 1.5, 1.0), lens=34, fstop=3)

def noe_face():
    lies_street(leo_s=.9, mansion=False); env(); n = sam("noe", -9.5, LY, -90, expr="smile"); F(n, -90, d=9.0, lens=44)

def noe_11():
    bath("smile", refl=False); S((-1.2, 12.6, 6.0), (0, 6.5, 5.2), (-.7, 11.6, 5.8), (0, 6.5, 5.2), lens=40, fstop=2.8)

def tally():                             # cent fois
    mroom("bt"); p = tex_fog("IIII IIII IIII\nIIII IIII IIII", f"{V8}/tally.png")
    core.card("tal", 4.6, 3.6, (0, 9.86, 6.2), core.img_mat("talm", p, alpha=True, emit=.25))
    S((-1, -.8, 6.6), (0, 10, 6.2), (.6, .8, 6.3), (0, 10, 6.2), lens=36, fstop=4)

def brushing():
    a, b = bath("content"); brush(a); brush(b); nf = nfC()
    for ch in (a, b):
        for f in range(0, nf, 6): ch.pose(f / FPS, armR=(120 + 10 * (f // 6 % 2), -25))
    over_shoulder(lens=34)

def refl_stop():                         # le reflet s'arrête
    a, b = bath("content", refl_ex="neutral"); brush(a); brush(b); nf = nfC()
    for f in range(0, nf, 6): a.pose(f / FPS, armR=(120 + 10 * (f // 6 % 2), -25))
    b.pose(0, armR=(120, -25)); b.pose(T(.3), armR=(10, -5))
    over_shoulder(lens=40, k0=(1.6, 2.0, 6.8), k1=(1.2, 3.4, 6.6))

def refl_stare():                        # il me regarde droit dans les yeux
    a, b = bath("pop_shock", refl_ex="smug"); F(b, 0, d=5.6, lens=40)

def noe_shock():
    a, b = bath("pop_shock", refl_ex="neutral"); F(a, 180, d=5.4, lens=40)

def refl_blow():                         # il souffle sur la vitre
    a, b = bath("worried", refl_ex="neutral"); nf = nfC()
    b.pose(0, head=(0, 0, 0)); b.pose(T(.3), head=(0, 12, 0), loc=(0, 12.6, 0))
    fog_card("fogb", "", grow=(int(nf * .3), nf))
    S((1.8, 3.0, 6.8), (0, 10, 6.0), (1.2, 4.6, 6.6), (0, 10, 6.0), lens=36, fstop=3)

def refl_write():                        # avec son doigt
    a, b = bath("worried", refl_ex="neutral"); nf = nfC(); fog_card("fogw", "", y=9.88)
    b.pose(0, armR=(150, 10), loc=(0, 12.4, 0)); b.pose(T(1), armR=(150, -25), loc=(0, 12.4, 0))
    fog_card("fogt", "Ne sors\npas.", y=9.87, grow=(1, nf))
    S((.6, 6.4, 6.6), (0, 10, 6.4), (.4, 7.2, 6.5), (0, 10, 6.4), lens=40, fstop=3.2)

def fog_text():                          # « Ne sors pas. »
    mroom("bt"); fog_card("fogw", "", y=9.88); fog_card("fogt", "Ne sors\npas.", y=9.87)
    S((-.6, 5.2, 6.4), (0, 10, 6.2), (0, 6.8, 6.2), (0, 10, 6.2), lens=36, fstop=3.5)

def noe_hand():                          # mon doigt a bougé tout seul
    a, b = bath("pop_shock", refl=True); nf = nfC();
    a.pose(0, armR=(20, -5)); a.pose(T(.5), armR=(150, 10)); a.pose(T(1), armR=(150, -25))
    fog_card("fogw", "", y=9.84); fog_card("fogm", "Ne sors\npas.", mirror=True, y=9.83, grow=(int(nf * .5), nf))
    S((-2.4, 1.6, 7.2), (0, 9.8, 6.0), (-1.8, 2.6, 7.0), (0, 9.8, 6.0), lens=34, fstop=3)

def fog_mirror():                        # à l'envers
    mroom("bt"); fog_card("fogw", "", y=9.84); fog_card("fogm", "Ne sors\npas.", mirror=True, y=9.83)
    S((.6, 5.4, 6.4), (0, 10, 6.2), (0, 6.6, 6.2), (0, 10, 6.2), lens=36, fstop=3.5)

def hall(n="hl"):
    mroom(n, yw=10, hole=(-2.2, 2.2, 2.0, 10.0), wall="#e8c9a0", floor="#8a5a3a", frame="#6a4a2a")
    box(n + "_door", (5, .3, 9), (-7, 9.7, 4.5), mat(n + "_dm", hexc("#5a3a22"), rough=.5), .06)

def mom_call():
    hall(); m = mom6("mom", 5, 2, -40, expr="smile"); n = sam("noe", -1, 6, 180, expr="content", bag=True)
    m.pose(0, armR=(20, 0)); m.pose(T(.3), armR=(110, -20)); S((8, -6, 7), (2, 4, 5), (7, -4.5, 6.6), (2, 4, 5), lens=30, fstop=4)

def hall_mirror():                       # devant le miroir de l'entrée
    hall(); pair(sam, "noe", 0, 6.2, 180, expr="content", bag=True)
    S((2.2, 1.0, 7.0), (0, 13.8, 5.8), (1.6, 2.4, 6.8), (0, 13.8, 5.8), lens=36, fstop=3.5)

def hall_empty():                        # mon reflet n'était plus là
    hall(); n = sam("noe", 0, 6.2, 180, expr="pop_shock", bag=True)
    S((2.2, 1.0, 7.0), (0, 13.8, 5.8), (1.6, 2.4, 6.8), (0, 13.8, 5.8), lens=36, fstop=3.5)

def noe_walk():
    lies_street(leo_s=.9, mansion=False); env(); nf = nfC(); n = sam("noe", -9.5, LY - 6, 180, expr="worried", bag=True)
    n.walk(0, nf / FPS, (-9.5, LY - 6, 0), (-9.5, LY + 2, 0), rate=2.2)
    S((-16, LY - 18, 5), (-9.5, LY, 3.5), (-15, LY - 11, 4.6), (-9.5, LY + 3, 3.5), lens=30, fstop=4)

def bakery_window():                     # ni dans la vitrine du boulanger
    shop_mirror("bk", [("bk1", -3.5, 6.0, 180, 51, "content", True), ("bk2", 3.8, 5.0, 180, 52, "smile", True)])
    sam("noe", 0, 6.4, 180, expr="worried", bag=True)
    core.card("bksign", 8, 1.8, (0, 9.6, 10.4), core.img_mat("bks", tex_sign("BOULANGERIE", bg=(250, 238, 210), size=110), emit=.3))
    S((6.0, .4, 6.8), (-1, 12, 5.4), (5.4, 1.8, 6.5), (-1, 12, 5.4), lens=30, fstop=4)

def puddle():                            # ni dans les flaques
    lies_street(leo_s=.9, mansion=False); env(); nf = nfC()
    P = mat("pud", hexc("#9ac8ec"), rough=.02, emit=hexc("#9ac8ec"), estr=.35)
    sphere("pd", 1, (-9.5, LY, .35), P, scale=(2.6, 1.6, .04), seg=24)
    S((-9.5, LY + 5.2, 4.2), (-9.5, LY, .35), (-9.5, LY + 4.4, 3.6), (-9.5, LY - .3, .35), lens=30, fstop=4)

def glasses():                           # ni dans les lunettes des passants
    lies_street(leo_s=.9, mansion=False); env(); t = teacher("pas", -9.5, LY, -90, expr="content"); F(t, -90, d=7.0, lens=44)

def glazier_shop():
    lies_street(leo_s=.9, mansion=False); env()
    core.card("vsign", 9, 2, (-6.2, LY - 22 + 2, 12), core.img_mat("vsm", tex_sign("VITRIER", bg=(230, 240, 246), size=130), emit=.3), facing="-X")
    g = grandpa6("ans", -8, LY - 20, -90, expr="content"); n = sam("noe", -11.5, LY - 26, -40, expr="worried", bag=True)
    G = mat("pane", hexc("#cfe6f0"), rough=.05, alpha=.35); box("pane", (.1, 3.4, 4.4), (-9.6, LY - 20, 4.4), G, .02)
    S((-22, LY - 34, 6), (-9, LY - 21, 4), (-20, LY - 31, 5.6), (-9, LY - 21, 4), lens=30, fstop=4)

def pane_drop():                         # il a lâché son carreau
    lies_street(leo_s=.9, mansion=False); env(); nf = nfC(); g = grandpa6("ans", -8, LY - 20, -90, expr="pop_shock")
    G = mat("pane", hexc("#cfe6f0"), rough=.05, alpha=.4); p = box("pane", (.1, 3.4, 4.4), (-9.6, LY - 20, 4.4), G, .02)
    for f, z, r in ((1, 4.4, 0), (int(nf * .55), .4, 0), (int(nf * .6), .3, 20)):
        p.location.z = z; p.rotation_euler = (math.radians(r), 0, 0); p.keyframe_insert("location", frame=f); p.keyframe_insert("rotation_euler", frame=f)
    S((-15, LY - 26, 4), (-9.6, LY - 20, 2.5), (-14, LY - 25, 3.4), (-9.6, LY - 20, 1.5), lens=34, fstop=3)

def anselme_face():
    lies_street(leo_s=.9, mansion=False); env(); g = grandpa6("ans", -8, LY - 20, -90, expr="worried"); F(g, -90, d=9.0, lens=44)

def shards():                            # éclats de verre
    lies_street(leo_s=.9, mansion=False); env(); G = mat("sh", hexc("#8ac4e8"), rough=.03, emit=hexc("#9ad0f0"), estr=.35)
    grandpa6("ans", -8, LY - 18.5, -90, expr="pop_shock")
    for k in range(9): box(f"sh{k}", (1.2, .8, .06), (-9.6 + (k % 3) * 1.2 - 1.2, LY - 20 + (k // 3) * 1.0 - 1, .38), G, .01, rot=(0, 0, k * 41))
    S((-13.5, LY - 24, 3.4), (-9.6, LY - 20, .4), (-12.8, LY - 23, 2.8), (-9.6, LY - 20, .4), lens=34, fstop=4)

def noe_worried():
    lies_street(leo_s=.9, mansion=False); env(); n = sam("noe", -11.5, LY - 26, -90, expr="worried", bag=True); F(n, -90, d=9.0, lens=44)

def road_school():                       # il part le voir en premier
    schoolyard(); env(); bus("sbus", -2, 2, 0, col=BUS_Y, length=24)
    S((-6, -40, 4), (0, 20, 4), (-5, -30, 4), (0, 20, 4), lens=30, fstop=6)

def noe_run():
    lies_street(leo_s=.9, mansion=False); env(); nf = nfC(); n = sam("noe", -9.5, LY, 180, expr="pop_shock", bag=True)
    ACT.run(n, 0, nf / FPS, (-9.5, LY - 4, 0), (-9.5, LY + 8, 0))
    S((-9.5, LY + 22, 4.5), (-9.5, LY + 2, 3.5), (-9.5, LY + 20, 4.5), (-9.5, LY + 6, 3.5), lens=40, fstop=4)

def bus_kids(n="sbus", ex_="sad_tear", k=6):
    bus(n, -2, 2, 0, col=BUS_Y, length=24)
    out = []
    for i in range(k): out.append(kid(f"bk{i}", -2 + (1.3 if i % 2 else -1.3), -6 + i * 2.6, 0, 60 + i, expr=ex_, z=2.2))
    return out

def bus_front():                         # dans les vitres du car
    schoolyard(); env(); bus_kids(ex_="content"); n = sam("noe", 10, -12, 60, expr="worried", bag=True)
    S((18, -26, 6), (-2, 0, 4), (15, -21, 5.6), (-2, 0, 4), lens=30, fstop=5)

def bus_window():                        # les reflets de toute ma classe
    bus_interior("bi"); indoor(-0.15, world=.3)
    for i in range(8): kid(f"wk{i}", -2.4 if i % 2 else 2.4, -12 + (i // 2) * 5.4, 180, 60 + i, expr="sad_tear", z=1.6)
    S((-3.2, 16, 5.6), (1.4, -2, 4.6), (-3.0, 14.6, 5.4), (1.4, -2, 4.6), lens=26, fstop=6)

def yard_empty():                        # mais pas les élèves
    schoolyard(); env(); bus("sbus", -2, 2, 0, col=BUS_Y, length=24); sam("noe", 6, -8, 140, expr="pop_shock", bag=True)
    S((-14, -30, 12), (2, 0, 2), (-11, -25, 10), (2, 0, 2), lens=26, fstop=6)

def bus_inside(ex_="sad_tear"):
    bus_interior("bi"); indoor(-0.2, world=.3); out = []
    for i in range(6): out.append(kid(f"ik{i}", -2.4 if i % 2 else 2.4, 2 + (i // 2) * 4, 180, 70 + i, expr=ex_, z=1.6))
    return out

def refl_seated():
    bus_inside("sad"); S((0, 18, 6.2), (0, 2, 4.4), (0, 16, 6.0), (0, 2, 4.4), lens=28, fstop=4)

def belt_macro():
    ks = bus_inside("sad"); k = ks[0]; hp = headpos(k)
    box("belt", (.25, .06, 3.2), (hp.x, hp.y + .9, hp.z - 2.2), mat("beltm", hexc("#2a2a2a"), rough=.5), .02, rot=(0, 30, 0))
    S((hp.x + 1.6, hp.y + 4, hp.z - 1.6), (hp.x, hp.y, hp.z - 2.3), (hp.x + 1.2, hp.y + 3.2, hp.z - 1.8), (hp.x, hp.y, hp.z - 2.3), lens=40, fstop=2.8)

def kid_cry():
    ks = bus_inside("sad_tear"); F(ks[2], 180, d=8.0, lens=44)

def refl_front():                        # le mien, au premier rang
    ks = bus_inside("sad_tear"); r = sam("noer", 2.4, 13.4, 180, expr="sad_tear", z=1.6); F(r, 180, d=5.4, lens=30)

def driver_back():
    bus_interior("bi"); indoor(-0.2, world=.3); g = grey_man("drv", 0, -8, 180, expr="smug", z=1.6)
    S((2.6, 4, 7), (0, -8, 5), (2.0, 2, 6.6), (0, -8, 5), lens=32, fstop=3.2)

def rearview_empty():                    # pas de reflet du tout
    bus_interior("bi"); indoor(-0.2, world=.3); grey_man("drv", 0, -8, 180, expr="smug", z=1.6)
    Fr = mat("rvf", hexc("#1a1a1a"), rough=.4); box("rv", (2.8, .3, 1.2), (0, -4.4, 7.0), Fr, .2)
    plane("rvg", 2.5, .9, (0, -4.57, 7.0), mat("rvgm", hexc("#9ab8c8"), rough=.1, emit=hexc("#d0dde8"), estr=.6), rot=(90, 0, 0))
    S((3.2, -7.4, 7.4), (0, -4.4, 7.0), (2.8, -6.8, 7.3), (0, -4.4, 7.0), lens=28, fstop=4)

def kids_bored():
    bus_inside("content"); S((-2.6, 17.5, 6.4), (0, 4, 4.4), (-2.2, 16.5, 6.2), (0, 4, 4.4), lens=28, fstop=5)

def noe_shout():
    schoolyard(); env(); n = sam("noe", 6, -8, -150, expr="pop_shock", bag=True); n.pose(0, armL=(150, 20), armR=(150, -20)); F(n, -150, d=9.0, lens=44)

def kids_laugh():
    schoolyard(); env(); nf = nfC(); out = []
    for i in range(5):
        k = kid(f"yk{i}", -4 + i * 2.4, -6 - (i % 2) * 1.5, 0, 80 + i, expr="laugh_smug"); cheer(k, nf, ph=i * .5); out.append(k)
    S((0, -18, 5), (0, -6, 3.6), (0, -15.5, 4.6), (0, -6, 3.6), lens=32, fstop=4)

def grab_mirror():
    schoolyard(); env(); bus("sbus", -2, 2, 0, col=BUS_Y, length=24); n = sam("noe", 2.6, -12.6, 160, expr="angry", bag=True)
    n.pose(0, armR=(40, -10)); n.pose(T(.5), armR=(160, -30))
    S((8, -20, 6), (2, -12, 5), (6.6, -18.4, 6), (2, -12, 5.4), lens=34, fstop=3.5)

def turn_mirror():
    schoolyard(); env(); nf = nfC(); bus("sbus", -2, 2, 0, col=BUS_Y, length=24)
    piv = core.empty("rvp", (3.4, -11.8, 7.5)); m = box("rvm", (.2, 1.6, 2.2), (0, 0, 0), mat("rvmm", hexc("#1a1a1a"), rough=.4), .1, parent=piv)
    plane("rvmg", 1.4, 2.0, (.12, 0, 0), mat("rvmgm", hexc("#b8d8e8"), rough=.05, emit=hexc("#a8c8d8"), estr=.6), rot=(90, 0, 90), parent=piv)
    piv.rotation_euler = (0, 0, 0); piv.keyframe_insert("rotation_euler", frame=1); piv.rotation_euler = (0, 0, math.radians(70)); piv.keyframe_insert("rotation_euler", frame=nf)
    S((7, -16, 8), (3.4, -11.8, 7.5), (6.2, -15, 7.8), (3.4, -11.8, 7.5), lens=40, fstop=3)

def kids_see():
    schoolyard(); env()
    for i in range(5): kid(f"yk{i}", -4 + i * 2.4, -6 - (i % 2) * 1.5, 0, 80 + i, expr="pop_shock")
    S((0, -16, 5), (0, -6, 3.6), (0, -14, 4.6), (0, -6, 3.6), lens=32, fstop=4)

def crash_vision(nf=None):               # le car renversé dans le fossé, sous la pluie
    ground("#3a6a2a"); road(-22, -400, -22, 400, 18); nf = nfC()
    b = bus("cbus", -8, 0, 0, col=BUS_Y, length=24)[0]; b.rotation_euler = (0, math.radians(80), math.radians(12)); b.location.z = 2
    rainy((-8, 0, 0), (40, 40), nf); nightlook(expo=-0.6)
    light("cr", "AREA", (-20, -20, 14), 900, hexc("#9ab0d0"), 10)
    S((-30, -30, 8), (-8, 0, 2), (-26, -25, 7), (-8, 0, 2), lens=30, fstop=5)

def crash_close():
    crash_vision(); S((-36, -34, 10), (-8, 0, 3), (-31, -29, 8.6), (-8, 0, 3), lens=44, fstop=6)

def kids_out():                          # plus personne n'est monté
    schoolyard(); env(); bus("sbus", -2, 2, 0, col=BUS_Y, length=24)
    for i in range(6): kid(f"ok{i}", 8 + (i % 3) * 2.4, -8 - (i // 3) * 2.4, 140, 90 + i, expr="worried")
    sam("noe", 6, -6, 140, expr="worried", bag=True)
    S((22, -26, 7), (4, -4, 3.5), (19, -22, 6.4), (4, -4, 3.5), lens=30, fstop=5)

def bus_leave():
    schoolyard(); env(); nf = nfC(); b = bus("sbus", -2, 2, 0, col=BUS_Y, length=24)[0]
    b.location.y = 2; b.keyframe_insert("location", frame=1); b.location.y = 40; b.keyframe_insert("location", frame=nf)
    S((14, -24, 5), (-2, 10, 4), (13, -22, 5), (-2, 30, 4), lens=30, fstop=5)

def kids_hear():
    schoolyard(); env()
    for i in range(5): kid(f"yk{i}", -4 + i * 2.4, -6 - (i % 2) * 1.5, 180, 90 + i, expr="pop_shock")
    sam("noe", 0, -9, 180, expr="sad", bag=True)
    S((0, 4, 5), (0, -7, 3.6), (0, 2.6, 4.6), (0, -7, 3.6), lens=32, fstop=4)

def night_bath():
    a, b = bath("content", refl_ex="content", night=True); over_shoulder(lens=32)

def refl_back():
    a, b = bath("pop_shock", refl_ex="content", night=True); F(b, 0, d=5.6, lens=40)

def refl_wet():
    a, b = bath("pop_shock", refl_ex="sad", night=True)
    Wt = mat("wet", hexc("#8ab8e8"), rough=.05, alpha=.5)
    for k in range(6): sphere(f"dr{k}", .12, (-.6 + k * .25, RH_ - .9, 5.2 - (k % 3) * .6), Wt, scale=(1, 1, 1.6))
    F(b, 0, d=5.6, lens=40)

def refl_wink():
    a, b = bath("pop_shock", refl_ex="wink", night=True); F(b, 0, d=5.6, lens=40)

def refl_aside():                        # il s'est écarté
    a, b = bath("worried", refl_ex="neutral", night=True); nf = nfC()
    b.pose(T(.1), loc=(0, RH_, 0)); b.pose(T(.9), loc=(-6, RH_ + 2, 0))
    over_shoulder(lens=34)

def unknown_write():                     # quelqu'un d'autre écrit
    mroom("bt", night=True); nf = nfC(); fog_card("fogw2", "", y=9.88)
    fog_card("fogx", "Bonjour,\nNoé.", y=9.87, grow=(int(nf * .2), nf))
    S((-.4, 5.0, 6.4), (0, 10, 6.2), (0, 6.6, 6.2), (0, 10, 6.2), lens=36, fstop=3.5)

def noe_last():
    a, b = bath("pop_shock", refl=False, night=True); F(a, 180, d=5.4, lens=40)

INS = {k: v for k, v in globals().items() if callable(v) and k in {x[3] for x in CC.SHOTS}}
def build(name):
    CUR["name"] = name; INS[CC.SRC[name]]()
if __name__ == "__main__":
    names = [n for n, *_ in CC.SHOTS] if A.SEL == "all" else A.SEL.split(",")
    for k in names:
        core.reset(); A._CTR.clear(); build(k)
