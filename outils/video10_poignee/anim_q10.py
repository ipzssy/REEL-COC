"""La poignée rouge, style Banque du Temps (q10). usage: runb.py anim_q10.py <q1,q2|all> [samples]
Dans cette ville, les portes ne s'ouvrent que si tu dis la vérité : poignées animées (rouge / orange / doré)."""
import sys, os, shutil, glob, math
sys.path.insert(0, "/tmp/claude-0/s/047975074569/scratchpad/r2bl")
import anim_v6 as W
from anim_v6 import *
from v9kit import rose
from v4kit import tex_tag, nightlook, bed
from anim3 import headpos
import anim as A
import q10cuts as CC
from PIL import Image, ImageDraw, ImageFont
import bpy

CUR = {"name": None}
PFX = os.environ.get("Q10PFX", "q10_")
VQ = "/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/q10tex"; os.makedirs(VQ, exist_ok=True)
def nfC(_=None): return CC.nf_of(CUR["name"])
def goC(_name=None, _nf=None): A.go(PFX + CUR["name"], nfC())
def shotC(name, l0, t0, l1, t1, lens=32, fstop=2.8, focus=None, ease="EASE_IN_OUT", lens1=None):
    nf = nfC(); c = cam(l0, t0, lens=lens, fstop=fstop, focus=focus or t0)
    camkeys(c, [(1, l0, t0, lens), (nf, l1, t1, lens1 or lens)], ease=ease); goC()
W.nf_of = nfC; W.shot = shotC; W.go = goC
def F(ch, rot, d=9.0, **kw): W.face("", ch, rot, d=d, **kw)
def S(l0, t0, l1, t1, **kw): shotC("", l0, t0, l1, t1, **kw)
def T(fr): return nfC() / FPS * fr
def FR(fr): return max(1, int(nfC() * fr))

def a0():
    if os.environ.get("TEST") or os.environ.get("NORENDER"): print("BUILT q0 (copy a0)"); return
    d = f"/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/anim/{PFX}q0"; os.makedirs(d, exist_ok=True)
    src = sorted(glob.glob("/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/anim/a0/f_*.png"))
    for j in range(nfC()): shutil.copy(src[min(j, len(src) - 1)], f"{d}/f_{j + 1:04d}.png")
    print("COPIED q0", nfC())

# ------------------------------------------------------------------ textures
def fnt(sz):
    for p in ("/tmp/claude-0/s/047975074569/scratchpad/bl/mont900.ttf", "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"):
        if os.path.exists(p): return ImageFont.truetype(p, sz)
    return ImageFont.load_default()

def hand(sz): return ImageFont.truetype(HAND, sz) if os.path.exists(HAND) else fnt(sz)

def tex_lies():
    p = f"{VQ}/lies.png"
    if os.path.exists(p): return p
    im = Image.new("RGB", (800, 1000), (250, 248, 240)); d = ImageDraw.Draw(im)
    for yy in range(160, 1000, 70): d.line((40, yy, 760, yy), fill=(170, 195, 230), width=2)
    d.line((110, 0, 110, 1000), fill=(225, 120, 120), width=3)
    d.text((140, 40), "Mes mensonges", font=hand(84), fill=(180, 30, 30))
    for i, t in enumerate(["les devoirs", "le vase de mamie", "le gâteau du voisin"]):
        d.text((140, 190 + i * 140), f"{i + 1}. {t}", font=hand(70), fill=(30, 40, 110))
    im.save(p); return p

def tex_parents():
    p = f"{VQ}/plate_parents.png"
    if not os.path.exists(p): tex_tag("PARENTS", p, w=700, h=240, size=100)
    return p

# ------------------------------------------------------------------ doors
RED, ORANGE, GOLD = "#e8261c", "#f08a1e", "#e0b040"
def hcol(m, keys):
    """keys: [(frame, hex, emission strength)] on a handle material (base + emission)."""
    b = m.node_tree.nodes.get("Principled BSDF")
    for f, h, e in keys:
        c = (*hexc(h), 1)
        b.inputs["Base Color"].default_value = c; b.inputs["Emission Color"].default_value = c; b.inputs["Emission Strength"].default_value = e
        for k in ("Base Color", "Emission Color", "Emission Strength"): b.inputs[k].keyframe_insert("default_value", frame=f)

def door(n, x, y, w=3.6, h=7.4, col="#8a5530", handle=GOLD, hkeys=None, ang=None, glass=False, glow=True, sign=None):
    """Door in a wall plane facing -Y, hinge on its left edge; opens inward (+Y) with ang=[(frame, deg)]."""
    hg = core.empty(n + "_hg", (x - w / 2, y, 0))
    Dm = mat(n + "_dm", hexc(col), rough=.55)
    if glass:
        box(n + "_lo", (w, .3, h * .5), (w / 2, 0, h * .25), Dm, .04, parent=hg)
        box(n + "_top", (w, .3, .5), (w / 2, 0, h - .25), Dm, .04, parent=hg)
        for sx in (.25, w - .25): box(f"{n}_st{sx}", (.5, .3, h * .5), (sx, 0, h * .75), Dm, .03, parent=hg)
        box(n + "_gl", (w - 1.0, .08, h * .5 - .5), (w / 2, 0, h * .75 - .25), mat("glass_q", hexc("#cfe6ff"), rough=.05, alpha=.18), 0, parent=hg)
    else:
        box(n + "_pn", (w, .3, h), (w / 2, 0, h / 2), Dm, .05, parent=hg)
        for zz in (h * .28, h * .72): box(f"{n}_in{int(zz)}", (w - 1.0, .06, h * .32), (w / 2, -.17, zz), mat(n + "_di", hexc(col), rough=.45), .08, parent=hg)
    hm = mat(n + "_hm", hexc(handle), rough=.25, metal=.7, emit=hexc(handle), estr=.4)
    cyl(n + "_hp", .32, .1, (w - .55, -.2, 3.2), mat("hplate", hexc("#3a2a1a"), rough=.4), 20, rot=(90, 0, 0), parent=hg)
    sphere(n + "_h", .3, (w - .55, -.5, 3.2), hm, parent=hg); cyl(n + "_hs", .09, .35, (w - .55, -.3, 3.2), hm, 10, rot=(90, 0, 0), parent=hg)
    if hkeys: hcol(hm, hkeys)
    elif handle == RED: hcol(hm, [(1, RED, 4.5)])
    if glow and (handle == RED or (hkeys and hkeys[0][1] == RED)):
        light(n + "_hl", "POINT", (x + w / 2 - .55, y - 1.2, 3.2), 25, hexc("#ff3a20"), .2)
    F_ = mat("dframe", hexc("#f2ece0"), rough=.5)
    box(n + "_fl", (.35, .5, h + .3), (x - w / 2 - .18, y, (h + .3) / 2), F_, .03); box(n + "_fr", (.35, .5, h + .3), (x + w / 2 + .18, y, (h + .3) / 2), F_, .03)
    box(n + "_ft", (w + .7, .5, .35), (x, y, h + .18), F_, .03)
    if sign: core.card(n + "_sg", 1.8, .62, (x, y - .2, h - 1.1), core.img_mat(n + "_sgm", sign, emit=.15))
    if ang:
        for f, a in ang: hg.rotation_euler[2] = math.radians(a); hg.keyframe_insert("rotation_euler", index=2, frame=f)
    return hg, hm

def wall(n, y, door_x=0.0, w=3.6, h=7.4, col="#e8dcc4", H=14.0, L=40.0):
    """Wall plane at y (thickness toward +Y) with a door-sized gap at door_x."""
    Wm = mat(n + "_wm", hexc(col), rough=.85); x0, x1 = door_x - w / 2 - .35, door_x + w / 2 + .35
    if abs(door_x) > L / 2: box(n + "_wf", (L, .4, H), (0, y + .35, H / 2), Wm, 0); return
    box(n + "_wl", (x0 + L / 2, .4, H), ((x0 - L / 2) / 2, y + .35, H / 2), Wm, 0)
    box(n + "_wr", (L / 2 - x1, .4, H), ((x1 + L / 2) / 2, y + .35, H / 2), Wm, 0)
    box(n + "_wt", (x1 - x0, .4, H - h - .35), (door_x, y + .35, (H + h + .35) / 2), Wm, 0)

def floor(n, col="#a0683a", size=60):
    box(n + "_fl", (size, size, .4), (0, 0, -.2), mat(n + "_flm", hexc(col), rough=.6), 0)

def warm_behind(n, x, y, power=900):
    """Lit room behind a door (seen when it opens)."""
    box(n + "_bk", (16, .4, 14), (x, y + 9, 7), mat("bk_warm", hexc("#f6dca8"), rough=.8), 0)
    light(n + "_wl", "AREA", (x, y + 4, 6), power, hexc("#ffd8a0"), 6, rot=(90, 0, 0))

# ------------------------------------------------------------------ sets
TOM = (4.0, 7.2)          # Tom standing in front of his bedroom door (door at x=4, wall y=12)
def bedroom(hkeys=None, ang=None, handle=RED, night=False, behind=False):
    floor("bq", "#8a5a3a"); wall("bq", 12, door_x=4, col="#b8c8ea")
    Wl = mat("bq_side", hexc("#b8c8ea"), rough=.85)
    box("bq_l", (.4, 30, 14), (-12, 0, 7), Wl, 0); box("bq_r", (.4, 30, 14), (12, 0, 7), Wl, 0)
    bed("bq_bed", -6, 6, 0, blanket="#d0602a")
    box("bq_winf", (.5, 6, 5.4), (-11.8, 4, 7.2), mat("bq_wf", hexc("#f2f2f2"), rough=.4), .1)
    core.card("bq_win", 5.2, 4.6, (-11.5, 4, 7.2), mat("bq_sky", hexc("#bfe2ff"), emit=hexc("#cfe8ff"), estr=.3 if night else 2.0), facing="+X")
    door("bqd", 4, 12, handle=handle, hkeys=hkeys, ang=ang)
    box("bq_desk", (4, 2, 2.6), (-8, 10, 1.3), mat("bq_desk", hexc("#b07a4a"), rough=.5), .06)
    if behind: warm_behind("bqb", 4, 12)
    if night: nightlook(expo=-0.25); light("bq_lamp", "POINT", (-8, 10, 5), 140, hexc("#ffc070"), .6)
    else: indoor(-0.1, world=.3); keylight("bqk", (-4, -6, 10), (2, 8, 4), 420); light("bq_sun", "AREA", (-10.5, 4, 8), 900, hexc("#fff2d0"), 5, rot=(0, -70, 0))

def tom(x=TOM[0], y=TOM[1], rot=180, expr="worried", z=0.0, bag=False): return sam("tom", x, y, rot, expr=expr, z=z, bag=bag)

def facade(night=True, hkeys=None, ang=None, handle=RED, win_side=False):
    ground("#3a6a2a" if night else "#4fae3a"); floor("fq", "#8a8a84", 40)
    wall("fq", 0, door_x=0, col="#e6c8a0", H=16, L=34)
    box("fq_roof", (36, 10, .6), (0, 4.2, 16.4), mat("roofq", hexc("#a03a2a"), rough=.6), .1, rot=(-25, 0, 0))
    for wx in (-9, 9):
        box(f"fq_w{wx}", (4, .3, 3.6), (wx, -.1, 9.5), mat("fq_wn", hexc("#2a3a68" if night else "#bfe2ff"), emit=hexc("#ffd890" if night else "#d8eeff"), estr=.5 if night else 1.2), .05)
    door("fqd", 0, 0, col="#3a5a8a", handle=handle, hkeys=hkeys, ang=ang)
    box("fq_mat", (3.4, 1.8, .12), (0, -1.6, .06), mat("doormat", hexc("#8a6a3a"), rough=.95), .05)
    flat(core.card("fq_matt", 2.6, .9, (0, -1.6, .14), core.img_mat("matt", tex_tag("BIENVENUE", f"{VQ}/mat.png", bg=(138, 106, 58), fg=(60, 40, 20)), emit=0)))
    warm_behind("fqb", 0, 0, 600)
    if night:
        nightlook(expo=-0.35); light("fq_porch", "POINT", (0, -1.4, 8.4), 260, hexc("#ffc880"), .4)
        sphere("fq_bulb", .3, (0, -.6, 8.6), mat("bulbq", hexc("#fff2c0"), emit=hexc("#ffe0a0"), estr=10))
    else: env()

def hall(handles=(GOLD, GOLD, RED), web=False):
    floor("hq", "#9a6a42"); wall("hq", 8, door_x=99, col="#efe2c8", H=12)
    for k, (x, hc) in enumerate(zip((-8, 0, 8), handles)):
        door(f"hd{k}", x, 7.9, handle=hc, sign=tex_parents() if k == 2 else None, glow=True)
    if web:
        for k in range(7): box(f"web{k}", (.02, .02, 2.2), (6.6 + k * .12, 7.6, 7.2 - k * .16), mat("web", hexc("#e8e8e8"), rough=.9, alpha=.55), 0, rot=(0, 35 + k * 9, 0))
    box("hq_rug", (22, 3, .06), (0, 3, .03), mat("rugq", hexc("#8a2a3a"), rough=.9), .02)
    indoor(-0.2, world=.25); light("hq_l", "POINT", (0, 3, 11), 900, hexc("#ffe0b0"), 1)

def classdoor(kids=True, hkeys=None):
    floor("cq", "#c8c0b0"); wall("cq", 4, door_x=0, col="#e8e2a8", H=12)
    door("cqd", 0, 4, col="#5a8ac8", handle=RED, hkeys=hkeys, glass=True)
    floor_in = box("cq_in", (20, 14, .1), (0, 11, .05), mat("cq_inm", hexc("#d8ccb0"), rough=.7), 0)
    box("cq_board", (12, .3, 5), (0, 17.5, 7), mat("board", hexc("#2a4a3a"), rough=.8), .05)
    out = []
    if kids:
        for k, (x, y, sd) in enumerate(((-1.0, 6.2, 61), (1.0, 6.4, 62), (0, 8.4, 63), (-2.2, 9.2, 64), (2.2, 9.0, 65))):
            out.append(person(f"kd{k}", x, y, 0, sd, expr="smug" if k % 2 else "pop_shock"))
    teacher("tchq", 3.2, 12, -20, expr="worried")
    indoor(-0.1, world=.3); light("cq_in_l", "AREA", (0, 10, 11), 1600, hexc("#fff4e0"), 8); keylight("cqk", (-6, -8, 9), (0, 4, 4), 380)
    return out

def kitchenq(handle=GOLD, hkeys=None, people=("mom", "dad")):
    k = kitchen(people=people, ex_={"mom": "smile", "dad": "smile"})
    door("kqd", -6, 9.6, col="#7a4a2a", handle=handle, hkeys=hkeys)
    return k

# ================================================================== shots
def street_doors():                      # les portes ne s'ouvrent que si...
    lies_street(leo_s=.9, mansion=False); env()
    for k, (x, y) in enumerate(((-6, LY - 10), (-5, LY + 8))): person(f"sp{k}", x, y, 90, 70 + k, expr="smile")
    S((-26, LY - 20, 9), (0, LY, 6), (-22, LY - 15, 8), (0, LY, 6), lens=26, fstop=8)

def truth_open():                        # si tu dis la vérité
    nf = nfC(); facade(night=False, handle=GOLD, ang=[(1, 0), (int(nf * .25), 0), (nf, 70)])
    p = person("tp", .8, -3.4, 180, 80, expr="smile"); p.pose(0, armR=(70, 5))
    S((5, -11, 6), (0, 0, 4), (4.4, -9.4, 5.8), (0, 0, 4), lens=32, fstop=4)

def liar_pull():                         # un seul mensonge
    nf = nfC(); facade(night=False, handle=RED); p = person("lp", .9, -2.6, 180, 81, expr="pop_shock")
    for f in range(0, nf, 6): p.pose(f / FPS, armR=(75, 5), armL=(75, -5), torso=(0, -12 if (f // 6) % 2 else -4, 0))
    S((5, -9, 5.6), (0, -1, 4), (4.4, -8, 5.4), (0, -1, 4), lens=32, fstop=4)

def handle_turns_red():                  # la poignée devient rouge
    nf = nfC(); facade(night=False, hkeys=[(1, GOLD, .4), (int(nf * .3), GOLD, .4), (int(nf * .7), RED, 5.0)])
    S((2.4, -3.2, 3.5), (1.25, -.5, 3.2), (2.1, -2.6, 3.45), (1.25, -.5, 3.2), lens=50, fstop=2.2)

def street_honest():                     # personne ne ment
    lies_street(leo_s=.9, mansion=False); env()
    a = person("ha", -8.6, LY - 2, 160, 50, expr="laugh_smug"); b = person("hb", -10.2, LY + 2, -20, 51, expr="smile")
    S((-2.6, LY - 6.5, 5.8), (-9.4, LY, 4.4), (-3.0, LY - 5.6, 5.6), (-9.4, LY, 4.4), lens=32, fstop=3.5)

def gold_row():                          # jamais
    hall(handles=(GOLD, GOLD, GOLD))
    S((-11, 2.6, 4.2), (-6.5, 7.2, 3.2), (6, 2.6, 4.2), (9.4, 7.2, 3.2), lens=38, fstop=3)

def kid_spill():                         # même pas pour une petite bêtise
    k = kitchen(people=("mom",), ex_={"mom": "smile"}); m = k["mom"]
    t = sam("kid", -1.2, 1.4, 180, expr="worried"); t.pose(0, armR=(30, 0)); t.pose(T(.5), armR=(100, -10))
    cup("spc", (-1.2, 2.6, 3.2)); box("spill", (1.6, 1.1, .03), (-1.0, 3.0, 3.17), mat("milk", hexc("#f8f8f2"), rough=.1), .3)
    S((3.6, -4.4, 6.2), (-1, 3, 4.4), (3.1, -3.6, 6.0), (-1, 3, 4.4), lens=32, fstop=3.5)

def tom_face():
    bedroom(handle=GOLD); t = tom(-2, 5, 0, expr="smile"); F(t, 0, d=8.6, lens=44)

def tom_wave():
    bedroom(handle=GOLD); t = tom(-2, 5, 0, expr="laugh_smug"); t.pose(0, armR=(20, -5)); t.pose(T(.4), armR=(160, -20))
    S((-1.6, -5.4, 5.2), (-2, 5, 4.0), (-1.7, -4.2, 5.0), (-2, 5, 4.0), lens=34, fstop=3.5)

def night_lie():                         # hier soir, j'ai dit à maman
    k = kitchen(people=("mom",), ex_={"mom": "smile"}); nightlook(expo=-0.2, world=.2)
    light("nl_l", "POINT", (0, 3, 9), 500, hexc("#ffc070"), .8)
    t = sam("tom", -1.4, .6, 160, expr="laugh_smug"); t.pose(0, armR=(40, -10))
    S((4, -5.4, 6), (-.6, 3, 4.4), (3.4, -4.6, 5.8), (-.6, 3, 4.4), lens=32, fstop=3.5)

def notebook_blank():                    # mes devoirs (cahier vide)
    hr("kt"); indoor(-0.15, world=.25); keylight("nbk", (-4, -6, 10), (0, 3, 3), 400)
    box("nb_desk", (8, 5, .3), (0, 3, 3.0), mat("nbd", hexc("#b07a4a"), rough=.5), .05)
    for i, dx in enumerate((-1.05, 1.05)): flat(core.card(f"nb{i}", 2.0, 2.7, (dx, 3, 3.17), core.img_mat(f"nbm{i}", tex_blank(), emit=.1)))
    cyl("pen", .07, 2.0, (2.6, 2.4, 3.22), mat("penm", hexc("#2a4ad8"), rough=.3), 10, rot=(0, 90, 30))
    S((0, -.4, 7.6), (0, 3, 3.15), (0, .6, 6.6), (0, 3, 3.15), lens=36, fstop=4)

def bedroom_wake():                      # ce matin
    bedroom(); t = tom(-6, 6.6, 0, expr="content", z=1.8); t.pose(0, armR=(10, -5), armL=(10, 5)); t.pose(T(.6), armR=(170, -10), armL=(170, 10))
    S((2, -2, 8), (-6, 6.6, 5.6), (1.6, -1.2, 7.8), (-6, 6.6, 5.6), lens=36, fstop=4)

def door_red():                          # la poignée de ma chambre était rouge
    bedroom(); t = tom(expr="worried")
    S((7.4, 3.2, 5.6), (4, 12, 3.6), (6.8, 4.6, 5.0), (5.2, 12, 3.4), lens=30, fstop=3.5)

def handle_hot():                        # et brûlante
    nf = nfC(); bedroom(); t = tom(4.2, 9.6, 180, expr="pop_shock")
    t.pose(0, armR=(60, -10)); t.pose(T(.35), armR=(82, -14)); t.pose(T(.5), armR=(20, 10)); ex(t, T(.5), "pop_shock")
    for k in range(5): sphere(f"steam{k}", .12, (5.65 + k * .06, 11.3, 3.6 + k * .45), mat("steam", hexc("#ffffff"), rough=.9, alpha=.35))
    S((7.6, 10.2, 4.4), (5.3, 11.5, 3.3), (7.3, 10.5, 4.3), (5.3, 11.5, 3.3), lens=36, fstop=2.6)

def tom_pull():                          # j'ai tiré
    nf = nfC(); bedroom(); t = tom(5.2, 10.2, 180, expr="determined")
    for f in range(0, nf, 6): t.pose(f / FPS, armR=(78, 0), armL=(78, 0), torso=(0, -18 if (f // 6) % 2 else -6, 0))
    S((10, 5.4, 5.4), (5, 11, 3.8), (9.4, 6.2, 5.2), (5, 11, 3.8), lens=32, fstop=3)

def tom_push():                          # j'ai poussé
    nf = nfC(); bedroom(); t = tom(4.6, 10.4, 180, expr="determined")
    for f in range(0, nf, 6): t.pose(f / FPS, armR=(90, 5), armL=(90, -5), torso=(0, 22 if (f // 6) % 2 else 12, 0))
    S((-1.4, 6, 5.0), (4.4, 11, 4), (-.8, 6.8, 5.0), (4.4, 11, 4), lens=32, fstop=3)

def tom_knock():                         # j'ai frappé
    nf = nfC(); bedroom(); t = tom(3.6, 10.0, 180, expr="determined")
    for f in range(0, nf, 5): t.pose(f / FPS, armR=(115 if (f // 5) % 2 else 85, 0))
    S((7.6, 4.0, 6.4), (3.6, 10.6, 4.8), (7.2, 4.8, 6.2), (3.6, 10.6, 4.8), lens=32, fstop=3)

def door_still():                        # la porte n'a pas bougé
    bedroom(); t = tom(TOM[0] - 1.6, 8.2, 160, expr="sad"); t.pose(0, armR=(10, 10), armL=(10, -10))
    S((-4, -4, 7.4), (3.2, 10, 4.4), (-3.2, -3.2, 7.2), (3.2, 10, 4.4), lens=28, fstop=5)

def tom_angry():                         # d'un millimètre
    bedroom(); t = tom(2.6, 6.4, -20, expr="angry_shout"); F(t, -20, d=8.0, lens=44)

def window_climb():                      # je suis sorti par la fenêtre
    nf = nfC(); bedroom(); t = tom(-10.6, 4, -90, expr="determined", z=1.6)
    t.pose(0, legL=(80, 0), armL=(120, -10), armR=(100, 10)); t.pose(T(1), legL=(95, 0), armL=(140, -10), armR=(120, 10))
    box("wsill", (1.4, 6, 1.6), (-11.2, 4, .8), mat("sill", hexc("#f2f2f2"), rough=.4), .05)
    S((0, 0, 7.4), (-10.4, 4, 4.6), (-.8, .6, 7.2), (-10.4, 4, 4.6), lens=30, fstop=4)

def school_walk():                       # à l'école
    schoolyard(); env(); nf = nfC(); t = sam("tom", 0, -6, 180, expr="worried", bag=True)
    t.walk(0, nf / FPS, (0, -10, 0), (0, -4, 0), rate=2.0)
    S((6, -26, 6), (0, 6, 6), (5, -22, 6), (0, 6, 6), lens=30, fstop=5)

def class_door():                        # la porte de la classe
    classdoor(kids=True); t = sam("tom", .4, -2.6, 180, expr="worried", bag=True)
    S((6, -9, 6.4), (0, 3, 4.2), (5.2, -7.8, 6.2), (0, 3, 4.2), lens=30, fstop=4)

def tom_front_class():                   # fermée devant moi
    classdoor(kids=True); t = sam("tom", .4, -2.2, 180, expr="sad", bag=True); F(t, 180, d=5.0, lens=34, side=-.8)

def kids_glass():                        # toute la classe me regardait
    classdoor(kids=True); t = sam("tom", .4, -2.2, 180, expr="sad", bag=True)
    S((2.6, -6.6, 5.4), (0, 4, 5.4), (2.0, -5.0, 5.4), (0, 4, 5.4), lens=36, fstop=3.5)

def kids_close():                        # à travers la vitre
    classdoor(kids=True)
    S((0, -2.6, 5.4), (0, 6.4, 4.6), (0, -1.6, 5.3), (0, 6.4, 4.6), lens=40, fstop=3.5)

def kids_whisper():                      # ils savaient
    out = classdoor(kids=True); a, b = out[0], out[1]; a.root.rotation_euler[2] = math.radians(-50); b.root.rotation_euler[2] = math.radians(50)
    a.pose(0, armR=(60, -20)); b.pose(0, armL=(110, 0))
    S((0, -1.4, 5.2), (0, 6.3, 4.6), (0, -.6, 5.1), (0, 6.3, 4.6), lens=46, fstop=2.8)

def house_night():                       # le soir
    facade(night=True, handle=GOLD); t = sam("tom", 1.2, -6, 180, expr="worried", bag=True)
    S((-9, -22, 7), (0, 0, 6), (-7.6, -18, 6.6), (0, 0, 6), lens=30, fstop=6)

def house_handle():                      # la porte de la maison aussi était rouge
    nf = nfC(); facade(night=True, hkeys=[(1, GOLD, .4), (int(nf * .25), GOLD, .4), (int(nf * .6), RED, 5.0)])
    S((2.8, -3.6, 3.6), (1.25, -.5, 3.2), (2.4, -2.9, 3.5), (1.25, -.5, 3.2), lens=48, fstop=2.2)

def tom_mat():                           # j'ai dormi
    facade(night=True); t = sleeper()
    S((5.6, -7, 4.2), (0, -1.6, 1), (5.0, -6.2, 4.0), (0, -1.6, 1), lens=32, fstop=4)

def mat_close():                         # sur le paillasson
    facade(night=True); t = sleeper()
    S((-1.6, -5.6, 2.6), (0, -1.6, 1.6), (-1.2, -4.8, 2.5), (0, -1.6, 1.6), lens=34, fstop=3)

def sleeper():
    t = sam("tom", 0, -1.6, 0, expr="sleepy"); t.pose(0, hipz=-1.4, legL=(90, 0), legR=(90, 0), armL=(40, 10), armR=(40, -10), head=(0, 25, 10)); return t

def tom_sit_mat():                       # alors j'ai compris
    facade(night=True); t = sam("tom", 0, -1.8, 0, expr="worried"); t.pose(0, hipz=-1.4, legL=(90, 0), legR=(90, 0))
    F(t, 0, d=8.2, lens=40)

def tom_realize():                       # il fallait avouer
    facade(night=True); t = sam("tom", 0, -1.8, 0, expr="determined"); t.pose(0, hipz=-1.4, legL=(90, 0), legR=(90, 0))
    F(t, 0, d=6.2, lens=46)

def lies_list():                         # tous mes mensonges
    hr("kt"); indoor(-0.2, world=.25); keylight("llk", (-4, -6, 10), (0, 3, 3), 400)
    box("ll_desk", (8, 5, .3), (0, 3, 3.0), mat("nbd", hexc("#b07a4a"), rough=.5), .05)
    flat(core.card("ll", 2.6, 3.25, (0, 3, 3.17), core.img_mat("llm", tex_lies(), emit=.15)))
    S((0, 1.0, 7.6), (0, 3.2, 3.15), (0, 1.6, 6.8), (0, 3.2, 3.15), lens=38, fstop=4)

def shout(lie_keys=None):
    nf = nfC(); facade(night=True, hkeys=lie_keys); t = sam("tom", .3, -2.6, 180, expr="angry_shout")
    t.pose(0, armR=(30, -20), armL=(30, 20)); t.pose(T(.3), armR=(150, -25), armL=(150, 25), head=(0, -12, 0)); return t

def tom_shout():                         # j'ai crié devant la porte
    t = shout(); S((4.4, -8.6, 4.6), (0, -1, 4.6), (3.8, -7.4, 4.6), (0, -1, 4.6), lens=30, fstop=3.5)

def handle_less():                       # un peu moins rouge
    nf = nfC(); facade(night=True, hkeys=[(1, RED, 5.0), (int(nf * .3), RED, 5.0), (int(nf * .8), "#ee5a1e", 3.2)])
    S((2.8, -3.6, 3.6), (1.25, -.5, 3.2), (2.4, -2.9, 3.5), (1.25, -.5, 3.2), lens=48, fstop=2.2)

def tom_shout2():                        # c'est moi qui...
    t = shout(lie_keys=[(1, "#ee5a1e", 3.2)]); S((1.1, -.7, 4.9), (.3, -2.6, 4.7), (1.0, -.8, 4.9), (.3, -2.6, 4.7), lens=22, fstop=2.8)

def vase_broken():                       # le vase de mamie
    hr("kt"); indoor(-0.15, world=.25); keylight("vbk", (-6, -6, 10), (0, 3, 1), 420)
    shards("vs", (0, 3, .1), k=9, col="#4a7ad8", spread=1.4, seed=5)
    for k in range(3): sphere(f"flw{k}", .3, (-.6 + k * .7, 3.4, .25), mat("flwq", hexc("#f0c020"), rough=.6))
    S((0, -2.6, 4.6), (0, 3, .3), (0, -1.8, 4.0), (0, 3, .3), lens=36, fstop=3.5)

def mamie():                             # de mamie
    hr("kt"); indoor(-0.15, world=.25); keylight("mmk", (-6, -6, 10), (0, 4, 4), 420)
    g = rose("mamie", 0, 4, 0, expr="pop_shock", hat=False); F(g, 0, d=8.4, lens=42)

def cake_slice():                        # le gâteau du voisin
    k = kitchen(people=(), ex_={}); cake((0, 3, 3.15))
    for o in [o for o in bpy.data.objects if o.name.startswith("num")]: bpy.data.objects.remove(o, do_unlink=True)
    for i in range(6): sphere(f"cr{i}", .07, (-.8 + i * .35, 1.6 + (i % 2) * .3, 3.2), mat("cake", hexc("#f2e2c8"), rough=.6))
    S((2.0, -1.6, 5.6), (0, 3, 3.6), (1.6, -1.0, 5.2), (0, 3, 3.6), lens=40, fstop=3)

def neighbor():                          # du voisin
    facade(night=False, handle=GOLD); n_ = person("vois", 0, -3, 0, 90, expr="pop_shock"); n_.pose(0, armR=(80, -10))
    cyl("vplate", .8, .08, (.9, -4.4, 3.2), mat("plate", hexc("#f6f6f6"), rough=.2), 24)
    F(n_, 0, d=8.6, lens=40)

def crack(f_keys, hk, near=False, kid=False):
    facade(night=True, hkeys=hk, ang=f_keys)
    if kid: sam("tom", .3, -3.4, 180, expr="determined")
    if near: light("crk", "POINT", (1.6, 2.4, 4.2), 600, hexc("#ffd8a0"), .5); S((1.0, -5.2, 4.8), (1.6, .3, 4.2), (1.1, -4.6, 4.7), (1.6, .3, 4.2), lens=34, fstop=2.8)
    else: S((3.6, -9, 5.4), (0, 0, 4), (3.0, -8, 5.2), (0, 0, 4), lens=32, fstop=4)

def door_crack():                        # à chaque vérité, la porte s'ouvrait
    nf = nfC(); crack([(1, 0), (int(nf * .4), 0), (nf, 6)], [(1, "#ee5a1e", 3.2), (nf, ORANGE, 2.2)], kid=True)

def handle_orange():                     # un peu plus
    nf = nfC(); facade(night=True, hkeys=[(1, "#ee5a1e", 3.2), (nf, ORANGE, 1.8)], ang=[(1, 6), (nf, 9)])
    S((2.8, -3.6, 3.6), (1.25, -.5, 3.2), (2.4, -2.9, 3.5), (1.25, -.5, 3.2), lens=48, fstop=2.2)

def crack_close():                       # un centimètre
    nf = nfC(); crack([(1, 9), (nf, 12)], [(1, ORANGE, 1.8)], near=True)

def crack_more():                        # puis deux
    nf = nfC(); crack([(1, 12), (nf, 20)], [(1, ORANGE, 1.6), (nf, "#f0a030", 1.0)], near=True)

def tom_last():                          # au dernier mensonge
    t = shout(lie_keys=[(1, "#f0a030", 1.0)]); hg = bpy.data.objects["fqd_hg"]; hg.rotation_euler[2] = math.radians(20)
    S((-4.4, -8.6, 4.8), (0, -1, 4.6), (-3.8, -7.4, 4.8), (0, -1, 4.6), lens=30, fstop=3.5)

def door_wide():                         # elle s'est ouverte en grand
    nf = nfC(); facade(night=True, hkeys=[(1, "#f0a030", 1.0), (int(nf * .4), GOLD, .6)], ang=[(1, 20), (int(nf * .6), 100)])
    t = sam("tom", .3, -3.0, 180, expr="pop_shock")
    S((0, -11, 5.2), (0, 0, 4), (0, -9.6, 5.0), (0, 0, 4), lens=30, fstop=4)

def mom_scene(expr="smile", hug=False, tx=0.0):
    facade(night=True, handle=GOLD, ang=[(1, 100)]); m = mom6("mom", 0, 1.6, 0, expr=expr)
    t = sam("tom", tx, -1.2 if hug else -2.8, 180, expr="laugh_smug" if hug else "pop_shock")
    if hug: m.pose(0, armR=(70, -30), armL=(70, 30)); t.pose(0, armR=(80, -20), armL=(80, 20))
    return m, t

def mom_behind():                        # maman m'attendait derrière
    m, t = mom_scene("content"); S((2.6, -8, 5.4), (0, 1.6, 4.8), (2.2, -6.6, 5.4), (0, 1.6, 4.8), lens=34, fstop=3)

def mom_smile():                         # et elle souriait
    m, t = mom_scene("smile", tx=2.6); F(m, 0, d=6.0, lens=46)

def hug():                               # elle m'a serré dans ses bras
    m, t = mom_scene("smile", hug=True); S((5.4, -5, 5.6), (0, .2, 4.6), (4.6, -4.2, 5.4), (0, .2, 4.6), lens=34, fstop=3)

def mom_whisper():                       # elle m'a dit
    m, t = mom_scene("content", hug=True); S((1.9, -2.6, 5.6), (0, 1.6, 5.2), (1.8, -2.3, 5.6), (0, 1.6, 5.2), lens=40, fstop=2.8)

def tom_surprise():                      # moi aussi
    facade(night=True, handle=GOLD, ang=[(1, 100)]); t = sam("tom", .4, -3.0, 10, expr="pop_shock"); F(t, 10, d=8.0, lens=44)

def mom_wink():                          # une fois
    m, t = mom_scene("wink", hug=True); S((-1.9, -2.6, 5.6), (0, 1.6, 5.2), (-1.8, -2.3, 5.6), (0, 1.6, 5.2), lens=42, fstop=2.8)

def tom_bed():                           # j'ai dormi dans mon lit
    bedroom(handle=GOLD, night=True); t = tom(-6, 6.6, 0, expr="content", z=1.8); t.pose(0, hipz=-1.4, legL=(90, 0), legR=(90, 0))
    S((1.6, -1.6, 7.6), (-6, 6.6, 4.8), (1.2, -.8, 7.4), (-6, 6.6, 4.8), lens=36, fstop=4)

def gold_hall():                         # toutes les poignées étaient dorées
    hall(handles=(GOLD, GOLD, GOLD)); S((-12, -2, 6), (-4, 7.8, 4), (-10, -1, 5.6), (0, 7.8, 4), lens=28, fstop=5)

def gold_macro():                        # dorées
    hall(handles=(GOLD, GOLD, GOLD)); S((-4.6, 5.0, 3.6), (-6.65, 7.4, 3.2), (-4.9, 5.6, 3.5), (-6.65, 7.4, 3.2), lens=48, fstop=2.2)

def hall_pan():                          # sauf une
    hall(); S((-14, 0, 5.4), (-8, 7.8, 4), (-2, 0, 5.4), (8, 7.8, 4), lens=30, fstop=4)

def parents_door():                      # celle de la chambre de mes parents
    hall(); S((8, -1.6, 6.6), (8, 7.8, 5.2), (8, -.4, 6.4), (8, 7.8, 5.4), lens=34, fstop=4)

def tom_stare():                         # mes parents
    hall(); t = sam("tom", 5.0, 3.0, 150, expr="worried"); S((6.0, 6.6, 4.9), (5.0, 3.0, 4.6), (5.9, 6.4, 4.9), (5.0, 3.0, 4.6), lens=30, fstop=2.8)

def red_macro_web():                     # elle est rouge
    hall(web=True); S((10.8, 5.0, 3.6), (9.35, 7.4, 3.2), (10.5, 5.6, 3.5), (9.35, 7.4, 3.2), lens=48, fstop=2.2)

def web_frame():                         # depuis des années
    hall(web=True); S((9.6, 3.4, 7.4), (7, 7.6, 6.6), (9.2, 4.2, 7.2), (7, 7.6, 6.6), lens=40, fstop=3)

def parents_out(nf):
    facade(night=True, handle=GOLD); W_ = mat("ladder", hexc("#9a7a4a"), rough=.6)
    for sx in (-.8, .8): box(f"lad{sx}", (.2, .2, 11), (9 + sx, -2.2, 5.2), W_, .02, rot=(-12, 0, 0))
    for k in range(8): zz = 1 + k * 1.3; box(f"rung{k}", (1.8, .16, .16), (9, -2.2 + (zz - 5.2) * math.tan(math.radians(12)), zz), W_, .02)
    d = dad6("dad", 9, -3.2, 180, expr="content", z=4.0); m = mom6("mom", 6.4, -4.2, 160, expr="content")
    d.pose(0, armR=(150, 0), armL=(130, 0), legL=(40, 0)); d.pose(T(.5), armR=(130, 0), armL=(150, 0), legR=(40, 0), legL=(0, 0)); d.pose(T(1), armR=(150, 0), armL=(130, 0), legL=(40, 0), legR=(0, 0))
    d.root.location.z = 4.0; d.root.keyframe_insert("location", index=2, frame=1); d.root.location.z = 5.4; d.root.keyframe_insert("location", index=2, frame=nf)
    return d, m

def parents_window():                    # mes parents passent par la fenêtre
    d, m = parents_out(nfC()); S((-2, -18, 7), (7.6, -1, 7), (-1, -16, 7), (7.6, -1, 7.4), lens=32, fstop=5)

def ladder():                            # tous les soirs
    d, m = parents_out(nfC()); S((14, -9, 9), (9, -2, 8.4), (13.4, -8, 9.4), (9, -2, 9.2), lens=36, fstop=3.5)

def kitchen_morning():                   # ce matin
    k = kitchenq(); t = sam("tom", SAM[0], SAM[1], SAM[2], expr="content"); cup("km1", (-1.2, 3, 3.45)); cup("km2", (1.2, 3, 3.45), col="#f2c8d8")
    S((0, -8, 7.4), (0, 4, 4.4), (0, -6.6, 7.0), (0, 4, 4.4), lens=30, fstop=4)

def dad_smile():                         # papa
    k = kitchenq(); F(k["dad"], DAD[2], d=8.4, lens=42)

def dad_says():                          # ici, tout va bien
    k = kitchenq(); d = k["dad"]; ex(d, 0, "laugh_smug"); d.pose(0, armR=(60, -20)); F(d, DAD[2], d=6.4, lens=44)

def kitchen_handle():                    # la poignée de la cuisine est devenue rouge
    nf = nfC(); kitchenq(hkeys=[(1, GOLD, .4), (int(nf * .2), GOLD, .4), (int(nf * .65), RED, 5.0)])
    S((-3.6, 6.4, 3.7), (-4.75, 9.1, 3.2), (-3.9, 6.9, 3.6), (-4.75, 9.1, 3.2), lens=46, fstop=2.2)

def tom_terror():                        # rouge
    k = kitchenq(handle=RED); t = sam("tom", SAM[0], SAM[1], SAM[2], expr="pop_shock"); F(t, SAM[2], d=8.0, lens=44)

INS = {k: v for k, v in globals().items() if callable(v) and k in {x[3] for x in CC.SHOTS}}
def build(name):
    CUR["name"] = name; tex_lies(); tex_parents(); tex_blank()
    core.reset(); A._CTR.clear(); INS[CC.SRC[name]]()
if __name__ == "__main__":
    names = [n for n, *_ in CC.SHOTS] if A.SEL == "all" else A.SEL.split(",")
    for k in names:
        core.reset(); A._CTR.clear(); build(k)
