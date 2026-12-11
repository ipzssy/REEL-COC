"""Les transparents, style Banque du Temps (p9). usage: runb.py anim_v9.py <p1,p2|all> [samples]
Quand plus personne ne pense à toi, tu deviens transparent : fondu par parties (v9kit.ghost)."""
import sys, os, shutil, glob, math
sys.path.insert(0, "/tmp/claude-0/s/047975074569/scratchpad/r2bl")
import anim_v6 as W
from anim_v6 import *
from v9kit import ghost, lina, rose
from v4kit import tex_tag, tex_clockface, nightlook
from anim3 import headpos
import anim as A
import p9cuts as CC
from PIL import Image, ImageDraw, ImageFont
import bpy

CUR = {"name": None}
PFX = os.environ.get("P9PFX", "p9_")
V9 = "/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/v9tex"; os.makedirs(V9, exist_ok=True)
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
    if os.environ.get("TEST") or os.environ.get("NORENDER"): print("BUILT p0 (copy a0)"); return
    d = f"/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/anim/{PFX}p0"; os.makedirs(d, exist_ok=True)
    src = sorted(glob.glob("/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/anim/a0/f_*.png"))
    for j in range(nfC()): shutil.copy(src[min(j, len(src) - 1)], f"{d}/f_{j + 1:04d}.png")
    print("COPIED p0", nfC())

# ------------------------------------------------------------------ textures
def fnt(sz):
    for p in ("/tmp/claude-0/s/047975074569/scratchpad/bl/mont900.ttf", "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"):
        if os.path.exists(p): return ImageFont.truetype(p, sz)
    return ImageFont.load_default()

def tex_roll():
    p = f"{V9}/roll.png"
    if os.path.exists(p): return p
    im = Image.new("RGB", (700, 960), (250, 248, 240)); d = ImageDraw.Draw(im); f = fnt(54); h = ImageFont.truetype(HAND, 64) if os.path.exists(HAND) else f
    d.text((40, 30), "APPEL - CM2", font=f, fill=(30, 30, 60)); d.line((40, 110, 660, 110), fill=(200, 60, 60), width=4)
    names = ["Adam", "Chloé", "Hugo", "Inès", "Lina", "Malo", "Nora", "Théo"]
    for i, nm in enumerate(names):
        y = 150 + i * 98; d.line((40, y + 80, 660, y + 80), fill=(160, 190, 230), width=2)
        if nm == "Lina":
            d.text((60, y), nm, font=h, fill=(205, 205, 210))
        else:
            d.text((60, y), nm, font=h, fill=(30, 30, 90)); d.text((560, y - 6), "✓" if False else "x", font=h, fill=(40, 150, 60))
    im.save(p); return p

def lina_photo(kind):
    """Photo of Lina (rendered once in 3D) with a white border; kind: balcony, bike, wave, sleep."""
    p = f"{V9}/photo_{kind}.png"
    if os.path.exists(p): return p
    core.reset(); env(); bpy.context.scene.view_settings.exposure = -0.05
    if kind == "sleep":
        bedroom4(win_view=False, lamp=True); indoor(-0.25, world=.2)
        l = lina("pl", -5, 6.5, 0, expr="content"); l.root.location.z = 1.8
        c = cam((3, -3, 10), (-5, 6.5, 4.2), lens=34)
    else:
        ground("#4fae3a"); box("pbgw", (30, .4, 20), (0, 8, 10), mat("pbgw", hexc("#e8c9a0"), rough=.8), 0)
        l = lina("pl", 0, 2, 0, expr="smile", z=3.6 if kind == "balcony" else 0.0)
        if kind == "balcony":
            box("bal", (8, 1.2, 1.6), (0, 0, 4.4), mat("balm", hexc("#3a3a3a"), rough=.4, metal=.5), .05)
            c = cam((2, -12, 8.4), (0, 2, 7.2), lens=40)
        elif kind == "bike":
            bicycle("pbk", 0, 1.6, 0); l.root.location.z = 1.0; l.pose(0, armL=(70, 10), armR=(70, -10))
            c = cam((-6, -10, 5), (0, 2, 3.8), lens=36)
        else:
            l.pose(0, armR=(160, -20)); c = cam((1, -9, 5.6), (0, 2, 4.6), lens=40)
    light("pk", "AREA", (-4, -6, 10), 900, hexc("#fff0dc"), 4, target=(0, 2, 4))
    sc = bpy.context.scene; sc.camera = c
    sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = 480, 600, 100
    raw = p.replace(".png", "_raw.png"); sc.render.filepath = raw; bpy.ops.render.render(write_still=True)
    im = Image.open(raw).convert("RGB"); out = Image.new("RGB", (im.width + 60, im.height + 120), (250, 250, 246)); out.paste(im, (30, 30))
    if kind == "sleep": ImageDraw.Draw(out).text((40, im.height + 50), "ce matin", font=ImageFont.truetype(HAND, 50) if os.path.exists(HAND) else fnt(40), fill=(60, 40, 40))
    out.save(p); core.reset(); return p

try:
    from rbx.chars import EXPRS
except Exception:
    EXPRS = ()

def photo(n, kind, loc, w=1.4, rz=0, tilt=0, emit=.15):
    pth = lina_photo(kind) if kind in ("balcony", "bike", "wave", "sleep") else kind
    o = core.card(n, w, w * 1.25, loc, core.img_mat(n + "m", pth, emit=emit)); return flat(o, rz, tilt)

# ------------------------------------------------------------------ décors
def bedroom9(day=True):
    bedroom4(win_view=False, lamp=False)
    box("b9_winf", (7, .5, 6), (5, 11.9, 7.5), mat("b9_wf", hexc("#f2f2f2"), rough=.4), .1)
    core.card("b9_win", 6.2, 5.2, (5, 11.6, 7.5), mat("b9_sky", hexc("#bfe2ff"), emit=hexc("#d8eeff"), estr=2.2 if day else .3))
    if day: light("b9_sun", "AREA", (5, 10.5, 8), 1400, hexc("#fff2d0"), 5, rot=(-70, 0, 0))
    indoor(-0.1, world=.3)

def street9():
    lies_street(leo_s=.9, mansion=False); env()

def apart(n="ra", lamp=True):
    """Madame Rose's flat: room, table with photos, window to the street (+Y wall)."""
    hr(n); family_table(n + "t")
    box(n + "_winf", (7, .5, 6), (5, 11.9, 7.5), mat(n + "_wf", hexc("#f2f2f2"), rough=.4), .1)
    core.card(n + "_win", 6.2, 5.2, (5, 11.6, 7.5), mat(n + "_sky", hexc("#bfe2ff"), emit=hexc("#d8eeff"), estr=1.8))
    indoor(-0.15, world=.25); keylight(n + "k", (-8, -6, 10), (0, 4, 4), 380)

def table_photos(n="tp", k=12, new=False):
    kinds = ["balcony", "bike", "wave"]
    for i in range(k):
        x = -2.8 + (i % 4) * 1.8; y = 1.6 + (i // 4) * 1.6
        photo(f"{n}{i}", kinds[i % 3], (x, y, 3.23), w=1.3, rz=(i * 37) % 30 - 15)
    if new: photo(n + "new", "sleep", (0, -.2, 3.26), w=1.6, rz=4)

def stairs(n="st", k=10):
    Wd = mat(n + "_w", hexc("#9a6a42"), rough=.6); Wl = mat(n + "_wl", hexc("#e8dcc4"), rough=.85)
    for i in range(k): box(f"{n}{i}", (5, 1.4, .9 * (i + 1)), (0, i * 1.4, .45 * (i + 1)), Wd, .03)
    box(n + "_wall", (.4, 30, 20), (-2.7, 6, 10), Wl, 0); box(n + "_rail", (.2, 16, .2), (2.4, 6, 4.5 + 3), mat(n + "_rl", hexc("#3a2a1a"), rough=.4), .05, rot=(33, 0, 0))
    indoor(-0.15, world=.3); light(n + "_l", "POINT", (0, 8, 14), 800, hexc("#fff0d8"), 1)

def bakery9():
    Wl = mat("bk9w", hexc("#f2e6d0"), rough=.8); box("bk9fl", (30, 30, .4), (0, 0, -.2), mat("bk9f", hexc("#c8b8a0"), rough=.6), 0)
    box("bk9back", (30, .4, 14), (0, 8, 7), Wl, 0); box("bk9cnt", (14, 2.4, 3.2), (0, 3, 1.6), mat("bk9c", hexc("#8a5a3a"), rough=.5), .08)
    box("bk9top", (14.2, 2.6, .3), (0, 3, 3.35), mat("bk9t", hexc("#f4f0ea"), rough=.25), .04)
    B = mat("bread", hexc("#d8963a"), rough=.6)
    for i in range(7):
        sphere(f"br{i}", .5, (-5 + i * 1.6, 7.2, 5.2), B, scale=(1.6, .8, .7)); sphere(f"bs{i}", .5, (-5 + i * 1.6, 7.2, 7.4), B, scale=(1.4, .8, .7))
    core.card("bk9sign", 8, 1.8, (0, 7.75, 10.4), core.img_mat("bk9s", tex_sign("BOULANGERIE", bg=(250, 238, 210), size=110), emit=.3))
    indoor(-0.1, world=.3); keylight("bk9k", (-6, -8, 10), (0, 3, 4), 420)

def phone(ch, side=1):
    box(ch.name + "_ph", (.25, .5, .9), (side * .95, -.1, -.1), mat("phm", hexc("#1a1a1a"), rough=.3), .05, parent=ch.head)

def hat_only(r): ghost(r, "all", [(1, .06)])

# ================================================================== shots
def street_ghost():                      # personne ne pense à toi
    street9(); nf = nfC()
    p = person("pg", -9.5, LY, 180, 21, expr="sad"); p.walk(0, nf / FPS, (-9.5, LY - 3, 0), (-9.5, LY + 1, 0), rate=1.6)
    ghost(p, "all", [(1, .9), (nf, .25)])
    for k, (x, y) in enumerate(((-8.2, LY + 6), (-10.8, LY - 8))): person(f"po{k}", x, y, 0, 30 + k, expr="content")
    S((-13.0, LY - 14, 5.5), (-9.5, LY, 4), (-12.6, LY - 11, 5.2), (-9.5, LY, 4), lens=34, fstop=4)

def ghost_close():                       # tu deviens transparent
    street9(); nf = nfC(); p = person("pg", -9.5, LY, -90, 21, expr="sad"); ghost(p, "all", [(1, .8), (nf, .2)]); F(p, -90, d=8.6, lens=44)

def hands_fade():                        # d'abord les mains
    street9(); nf = nfC(); p = person("ph", -9.5, LY, -90, 22, expr="worried"); p.pose(0, armR=(110, -30), armL=(110, 30))
    ghost(p, "hands", [(1, 1.0), (nf, .1)]); F(p, -90, d=10.5, lens=34)

def face_fade():                         # puis le visage
    street9(); nf = nfC(); p = person("pf", -9.5, LY, -90, 22, expr="pop_shock"); ghost(p, "hands", [(1, .1)])
    ghost(p, "head", [(1, 1.0), (nf, .15)]); F(p, -90, d=8.0, lens=44)

def phones():                            # tout le monde s'appelle
    street9(); out = []
    for k, (x, y, r) in enumerate(((-8.4, LY - 2, -60), (-10.6, LY + 4, -120), (-9.0, LY + 10, -80))):
        p = person(f"pp{k}", x, y, r, 40 + k, expr="laugh_smug" if k == 1 else "smile"); phone(p); p.pose(0, armR=(120, -40)); out.append(p)
    S((-17, LY - 10, 6), (-9.5, LY + 3, 4.4), (-16, LY - 7.5, 5.8), (-9.5, LY + 3, 4.4), lens=32, fstop=4)

def hello():                             # tout le monde se dit bonjour
    street9(); nf = nfC(); a = person("ha", -8.6, LY - 2, 160, 50, expr="smile"); b = person("hb", -10.2, LY + 2, -20, 51, expr="laugh_smug")
    for ch in (a, b):
        ch.pose(0, armR=(20, -5))
        for f in range(int(nf * .2), nf, 8): ch.pose(f / FPS, armR=(160, -20 + 25 * ((f // 8) % 2)))
    S((-5.0, LY - 6, 5.6), (-9.4, LY, 4.4), (-5.4, LY - 4.6, 5.4), (-9.4, LY, 4.4), lens=34, fstop=3.5)

def sun_fingers():                       # voir le jour à travers ses doigts
    street9(); nf = nfC(); p = person("ps", -9.5, LY, 180, 23, expr="worried"); p.pose(0, armR=(165, -10))
    ghost(p, "hands", [(1, .25)]); F(p, 180, d=11, lens=32)

def lina_face():
    bedroom9(); l = lina("lina", 2, 4, 0, expr="smile"); F(l, 0, d=8.6, lens=44)

def lina_10():
    bedroom9(); l = lina("lina", 2, 4, 0, expr="smile"); l.pose(0, armR=(20, -5)); l.pose(T(.4), armR=(150, -20))
    S((2.4, -6, 5.2), (2, 4, 4.0), (2.3, -4.6, 5.0), (2, 4, 4.0), lens=34, fstop=3.5)

def bedroom_wake():                      # ce matin
    bedroom9(); nf = nfC(); l = lina("lina", -5, 6.5, 0, expr="content"); l.root.location.z = 1.8
    l.pose(0, armR=(10, -5), armL=(10, 5)); l.pose(T(.6), armR=(170, -10), armL=(170, 10))
    S((6, -6, 8), (-3, 6, 3), (5, -4.6, 7.6), (-3, 6, 3), lens=28, fstop=5)

def lina_hand_sun():                     # j'ai vu le soleil à travers ma main
    bedroom9(); nf = nfC(); l = lina("lina", 4, 7.5, 0, expr="pop_shock"); l.pose(0, armR=(165, -10))
    ghost(l, "hands", [(1, .6), (nf, .2)]); F(l, 0, d=11, lens=32)

def lina_run():
    hr("kt"); family_table("ft"); indoor(-0.1, world=.25); nf = nfC(); l = lina("lina", -8, -6, -50, expr="pop_shock")
    ghost(l, "hands", [(1, .2)]); ACT.run(l, 0, nf / FPS, (-9, -8, 0), (-3, -2, 0))
    S((6, -14, 6), (-5, -4, 4), (5, -12.5, 5.8), (-3, -2, 4), lens=30, fstop=4)

def mom_phone():
    k = kitchen(people=("mom",), ex_={"mom": "laugh_smug"}); m = k["mom"]; phone(m); m.pose(0, armR=(130, -40)); F(m, 0, d=8.5, lens=44)

def mom_ignore():                        # elle ne m'a même pas regardée
    k = kitchen(people=("mom",), ex_={"mom": "smile"}); m = k["mom"]; phone(m); m.pose(0, armR=(130, -40)); nf = nfC()
    l = lina("lina", -1.2, 1.6, 180, expr="sad"); ghost(l, "hands", [(1, .2)])
    for f in range(0, nf, 8): l.pose(f / FPS, armL=(150, 10 + 25 * ((f // 8) % 2)))
    S((3.5, -6, 6.2), (-1.4, 4, 4.4), (3, -5, 6), (-1.4, 4, 4.4), lens=32, fstop=3.5)

def school_ext():
    schoolyard(); env(); nf = nfC(); l = lina("lina", 0, -6, 180, expr="worried"); ghost(l, "hands", [(1, .2)])
    l.walk(0, nf / FPS, (0, -10, 0), (0, -4, 0), rate=2.0)
    S((6, -26, 6), (0, 6, 6), (5, -22, 6), (0, 6, 6), lens=30, fstop=5)

def teacher_list():                      # la maîtresse a fait l'appel
    class_room();
    for o in list(bpy.data.objects):
        if o.name.startswith("sam"): bpy.data.objects.remove(o, do_unlink=True)
    t = [o for o in bpy.data.objects if o.name == "tch"]
    S((-3.6, -2.4, 5.6), (2.2, 2, 4.8), (-2.8, -1.4, 5.4), (2.2, 2, 4.8), lens=36, fstop=3)

def roll_sheet():                        # elle a sauté mon nom
    schoolyard(); env(); box("rdesk", (8, 5, .3), (0, 0, 3), mat("rd", hexc("#b07a4a"), rough=.5), .05)
    photo("roll", tex_roll(), (0, 0, 3.17), w=3.0, rz=0)
    sphere("pen", .12, (1.2, -.6, 3.3), mat("penm", hexc("#2a4ad8"), rough=.3), scale=(1, 12, 1))
    S((0, -3.2, 8.6), (0, .2, 3.2), (0, -2.4, 7.4), (0, .4, 3.2), lens=36, fstop=4)

def lina_sad():
    schoolyard(); env(); l = lina("lina", 0, 0, 0, expr="sad_tear"); ghost(l, "hands", [(1, .15)]); F(l, 0, d=8.6, lens=44)

def clock_noon():                        # à midi
    schoolyard(); env(); core.card("clk", 5, 5, (0, 32.8, 18), core.img_mat("clkm", tex_clockface(12, 0), emit=.6))
    S((0, 14, 16), (0, 33, 18), (0, 18, 17), (0, 33, 18), lens=36, fstop=6)

def legs_gone():                         # mes jambes avaient disparu
    schoolyard(); env(); nf = nfC(); l = lina("lina", 0, 0, -20, expr="pop_shock"); ghost(l, "hands", [(1, .1)])
    ghost(l, ("legL", "legR"), [(1, .8), (int(nf * .6), .0)]); ghost(l, ("pleat", "panel", "jcollar"), [(1, 1.0)])
    S((3, -9, 3.2), (0, 0, 2.6), (2.6, -8, 3.6), (0, 0, 3.4), lens=34, fstop=3.5)

def shoes_walk():                        # mes chaussures traversaient la cour toutes seules
    schoolyard(); env(); nf = nfC(); l = lina("lina", -6, -4, -90, expr="sad")
    ghost(l, ("arm", "hand", "cuff", "_head", "hair", "col", "panel", "pleat", "jcollar", "clip", "legL", "legR", "torso", "body", "shirt"), [(1, .0)])
    l.walk(0, nf / FPS, (-7, -4, 0), (3, -4, 0), rate=2.0)
    for k in range(3): kid(f"yk{k}", -4 + k * 4, 5, 0, 80 + k, expr="laugh_smug")
    S((0, -13, 2.0), (-2, -4, 1.0), (1, -12, 2.0), (2, -4, 1.0), lens=32, fstop=3.5)

def lina_street():
    street9(); nf = nfC(); l = lina("lina", -9.5, LY - 4, 180, expr="worried"); ghost(l, "hands", [(1, .1)]); ghost(l, "legs", [(1, .05)])
    l.walk(0, nf / FPS, (-9.5, LY - 5, 0), (-9.5, LY + 1, 0), rate=2.0)
    S((-16, LY - 16, 5), (-9.5, LY, 3.5), (-15, LY - 11, 4.6), (-9.5, LY + 3, 3.5), lens=30, fstop=4)

def lina_ask():                          # n'importe qui
    street9(); nf = nfC(); l = lina("lina", -9.5, LY, 180, expr="worried"); ghost(l, "hands", [(1, .1)]); ghost(l, "legs", [(1, .05)])
    for f in range(0, nf, 8): l.pose(f / FPS, armR=(150, -20 + 25 * ((f // 8) % 2)))
    p = person("pa", -9.0, LY + 7, 180, 61, expr="content"); p.walk(0, nf / FPS, (-9.0, LY + 7, 0), (-9.0, LY + 11, 0), rate=2.0)
    S((-13, LY - 6, 5.2), (-9.5, LY + 3, 4.2), (-12.4, LY - 5, 5.0), (-9.5, LY + 3, 4.2), lens=32, fstop=3.5)

def lina_alone():
    street9(); l = lina("lina", -9.5, LY, -90, expr="sad_tear"); ghost(l, "hands", [(1, .1)]); ghost(l, "legs", [(1, .05)]); F(l, -90, d=8.6, lens=44)

def baker():
    bakery9(); b = W.person("bkr", 0, 5.4, 0, 71, expr="smile"); F(b, 0, d=8.4, lens=44)

def coins():                             # rendu ma monnaie
    bakery9(); nf = nfC(); G = mat("coin", hexc("#e8c040"), rough=.2, metal=.9)
    for k in range(4):
        c = cyl(f"cn{k}", .32, .08, (-1 + k * .5, 1.4, 6), G, 20)
        c.location.z = 6; c.keyframe_insert("location", frame=1); c.location.z = 3.6 + k * .02; c.keyframe_insert("location", frame=max(2, int(nf * (.4 + k * .1))))
    S((2.4, -2.2, 5.4), (0, 1.6, 3.8), (2, -1.6, 5.2), (0, 1.6, 3.8), lens=40, fstop=3)

def lady_behind():                       # à la dame derrière moi
    bakery9(); b = W.person("bkr", 0, 5.4, 0, 71, expr="smile"); b.pose(0, armR=(80, -10))
    l = lina("lina", -.6, .2, 180, expr="sad"); ghost(l, "all", [(1, .35)])
    lady = W.person("lady", .8, -2.8, 180, 72, expr="smile"); lady.pose(0, armR=(70, -10))
    S((6, -6, 6.4), (0, 1, 4.4), (5.4, -5, 6.2), (0, 1, 4.4), lens=30, fstop=4)

def building():                          # la vieille dame du troisième
    street9(); S((-30, LY - 10, 4), (1, LY - 4, 10), (-28, LY - 8, 5), (1, LY - 4, 12), lens=28, fstop=6)

def rose_window():
    apart(); r = rose("rose", 4.6, 9.4, 180, expr="sad"); hat_only(r)
    S((-1, -2, 7), (4.6, 9.4, 6.4), (0, -.6, 6.8), (4.6, 9.4, 6.4), lens=34, fstop=3)

def rose_name():                         # Madame Rose
    apart(); r = rose("rose", 0, 6.6, 0, expr="smile"); ghost(r, "all", [(1, .3)]); hp = headpos(r)
    core.card("rtag", 3.2, 1.2, (0, 4.2, hp.z + 2.6), core.img_mat("rtagm", tex_tag("MME ROSE", f"{V9}/tag_rose.png"), emit=.4))
    S((0, -3.6, hp.z + 1.2), (0, 6.6, hp.z + 1.2), (0, -2.6, hp.z + 1.2), (0, 6.6, hp.z + 1.2), lens=34, fstop=5)

def rose_ghost():                        # presque invisible
    apart(); nf = nfC(); r = rose("rose", 0, 6.6, 0, expr="sad"); ghost(r, "all", [(1, .4), (nf, .1)]); F(r, 0, d=8.4, lens=42)

def hat_float():                         # on ne voyait plus que son chapeau
    apart(); nf = nfC(); r = rose("rose", 0, 6.6, 0, expr="sad"); hat_only(r)
    r.walk(0, nf / FPS, (0, 6.6, 0), (-1.2, 6.2, 0), rate=1.2); hp = headpos(r)
    S((1.4, -.6, hp.z + 1.0), (0, 6.6, hp.z + .8), (1.1, .4, hp.z + 1.0), (-.8, 6.3, hp.z + .8), lens=40, fstop=3)

def rose_door():                         # personne ne venait la voir
    stairs(); D = mat("dr", hexc("#6a3a22"), rough=.5); box("rdoor", (4, .4, 8), (0, 16, 12.6 + 4), D, .06)
    core.card("rplate", 1.6, .6, (1.3, 15.75, 17.6), core.img_mat("rplm", tex_tag("ROSE", f"{V9}/tag_rose2.png"), emit=.2))
    for k in range(6): box(f"cb{k}", (.02, .02, 2.4), (-1.9 + k * .15, 15.7, 20.6 - k * .2), mat("web", hexc("#e8e8e8"), rough=.9, alpha=.5), 0, rot=(0, 30 + k * 10, 0))
    S((1.6, 6, 15), (0, 16, 16), (1.2, 8, 15.2), (0, 16, 16), lens=30, fstop=4)

def rose_alone():                        # depuis des années
    apart(); r = rose("rose", 4.6, 9.4, 180, expr="sad"); ghost(r, "all", [(1, .15)])
    S((-6, -4, 9), (3.6, 8, 5), (-5, -2.6, 8.6), (3.6, 8, 5), lens=28, fstop=5)

def stairs_climb(happy=False):
    stairs(); nf = nfC(); l = lina("lina", 0, 0, 180, expr="smile" if happy else "worried", z=.9)
    if not happy: ghost(l, "hands", [(1, .1)]); ghost(l, "legs", [(1, .05)])
    piv = l.root; piv.location = (0, 0, .9); piv.keyframe_insert("location", frame=1); piv.location = (0, 6 * 1.4, .9 * 7); piv.keyframe_insert("location", frame=nf)
    S((3.6, -8, 8), (0, 4, 6), (3.6, -4, 11), (0, 8, 9), lens=30, fstop=4)

def stairs9(): stairs_climb(False)
def stairs_happy(): stairs_climb(True)
W.stairs_fn = stairs9

def rose_room():                         # sur sa table
    apart(); table_photos(); r = rose("rose", 4.6, 6, -90, expr="smile"); ghost(r, "all", [(1, .2)])
    S((-3.6, -1.6, 8.6), (0, 3, 3.2), (-3.0, -1.0, 8.2), (0, 3, 3.2), lens=30, fstop=5)

def photos():                            # des dizaines de photos
    apart(); table_photos(); S((-1.6, -1.6, 7.4), (0, 2.6, 3.2), (-1.0, -.4, 6.4), (0, 2.6, 3.2), lens=34, fstop=4)

def lina_shock():                        # toutes de moi
    apart(); table_photos(); l = lina("lina", 0, -2.6, 180, expr="pop_shock"); ghost(l, "hands", [(1, .1)]); ghost(l, "legs", [(1, .05)])
    F(l, 180, d=8.0, lens=44)

def photo_close(kind):
    apart(); table_photos(k=6); photo("pc", kind, (0, 0, 3.25), w=2.2, rz=2)
    S((0, -2.6, 7.6), (0, .2, 3.25), (0, -1.6, 6.6), (0, .2, 3.25), lens=40, fstop=4)

def photo_balcony(): photo_close("balcony")
def photo_bike(): photo_close("bike")
def photo_wave(): photo_close("wave")

def lina_think():                        # sans le savoir
    apart(); table_photos(); l = lina("lina", 0, -2.6, 180, expr="worried"); ghost(l, "hands", [(1, .2)]); F(l, 180, d=8.0, lens=44)

def window_view():                       # elle me regardait par la fenêtre
    street9(); r = rose("rose", -24, LY, -90, expr="smile"); ghost(r, "all", [(1, .2)])
    l = lina("lina", 0, LY + 2, 90, expr="smile", z=6.0); box("bal9", (5, 3, .4), (.5, LY + 2, 5.8), mat("bal9m", hexc("#3a3a3a"), rough=.4, metal=.5), .05)
    l.pose(0, armR=(160, -20))
    S((-26, LY - 1, 7.6), (0, LY + 2, 8), (-25, LY - .6, 7.4), (0, LY + 2, 8), lens=48, fstop=6)

def tag5():                              # depuis cinq ans
    apart(); table_photos(); core.card("t5", 4, 1.5, (0, 3.2, 7.0), core.img_mat("t5m", tex_tag("5 ANS", f"{V9}/tag_5ans.png"), emit=.4))
    S((0, -4.6, 7.4), (0, 3.2, 6.6), (0, -3.6, 7.3), (0, 3.2, 6.6), lens=34, fstop=6)

def rose_watching():                     # elle pensait à moi tous les jours
    apart(); r = rose("rose", 4.6, 9.4, 180, expr="smile"); ghost(r, "all", [(1, .5)])
    S((7.6, 4, 7.4), (4.6, 9.4, 6.4), (7.2, 5, 7.2), (4.6, 9.4, 6.4), lens=36, fstop=3)

def lina_realize(): apart(); l = lina("lina", 0, -2.6, 180, expr="pop_shock"); ghost(l, "hands", [(1, .2)]); F(l, 180, d=8.4, lens=44)
def rose_smile(): apart(); r = rose("rose", 0, 6.6, 0, expr="smile"); ghost(r, "all", [(1, .25)]); F(r, 0, d=8.4, lens=42)

def lina_hand_half():                    # qui me gardait visible
    apart(); nf = nfC(); l = lina("lina", 0, 2, 180, expr="worried"); l.pose(0, armR=(140, -10)); ghost(l, "hands", [(1, .15), (nf, .5)]); hp = headpos(l)
    S((hp.x + 1.4, hp.y + 4.2, hp.z + .3), (hp.x + .2, hp.y, hp.z - .1), (hp.x + 1.1, hp.y + 3.4, hp.z + .3), (hp.x + .2, hp.y, hp.z - .1), lens=34, fstop=3)

def lina_ashamed(): apart(); l = lina("lina", 0, -2.6, 180, expr="sad"); ghost(l, "hands", [(1, .3)]); F(l, 180, d=8.4, lens=44)

def two(ex_l="content", ex_r="smile", rv=.25, lv=.3, keys_r=None, keys_l=None):
    apart(); l = lina("lina", -1.6, 3, 90, expr=ex_l); r = rose("rose", 1.6, 3, -90, expr=ex_r)
    l.pose(0, armR=(70, -5)); r.pose(0, armR=(70, 5))
    ghost(r, "all", keys_r or [(1, rv)]); ghost(l, "hands", keys_l or [(1, lv)]); return l, r

def hands_hold():                        # je lui ai pris la main
    l, r = two(); S((0, -6.4, 5.0), (0, 3, 3.8), (0, -5.4, 4.8), (0, 3, 3.8), lens=44, fstop=3)

def lina_eyes():                         # j'ai pensé à elle
    l, r = two(ex_l="content"); hp = headpos(l)
    S((hp.x + 2.4, hp.y - 2.4, hp.z + .3), (hp.x, hp.y, hp.z - .2), (hp.x + 2.0, hp.y - 2.0, hp.z + .3), (hp.x, hp.y, hp.z - .2), lens=40, fstop=2.8)

def glow():                              # très fort
    nf = nfC(); l, r = two(ex_l="determined", keys_r=[(1, .25), (nf, .7)])
    light("glw", "POINT", (0, 3, 4.5), 1, hexc("#ffe0a0"), .5).data.keyframe_insert("energy", frame=1)
    g = bpy.data.objects["glw"]; g.data.energy = 900; g.data.keyframe_insert("energy", frame=nf)
    S((0, -9, 6), (0, 3, 4.4), (0, -7, 5.8), (0, 3, 4.4), lens=34, fstop=3.5)

def fingers_back():                      # ses doigts sont revenus
    nf = nfC(); l, r = two(keys_r=[(1, .3), (nf, 1.0)])
    S((0, -3.8, 4.4), (0, 3, 3.8), (0, -3.0, 4.3), (0, 3, 3.8), lens=50, fstop=3)

def rose_smile_back():                   # puis son sourire
    nf = nfC(); apart(); r = rose("rose", 0, 6.6, 0, expr="laugh_smug"); ghost(r, "all", [(1, .5), (nf, 1.0)]); F(r, 0, d=8.4, lens=42)

def legs_back():                         # et mes jambes aussi
    apart(); nf = nfC(); l = lina("lina", 0, 2, -20, expr="laugh_smug"); ghost(l, ("legL", "legR"), [(1, .0), (int(nf * .6), 1.0)])
    S((3, -7, 3.2), (0, 2, 2.6), (2.6, -6, 3.6), (0, 2, 3.4), lens=34, fstop=3.5)

def tea():                               # tous les jours
    apart(); l = lina("lina", -2.2, 3, 90, expr="laugh_smug"); r = rose("rose", 2.2, 3, -90, expr="laugh_smug")
    cup("c1", (-1.2, 3, 3.45)); cup("c2", (1.2, 3, 3.45), col="#f2c8d8")
    S((0, -8, 7), (0, 3, 4.4), (0, -6.6, 6.6), (0, 3, 4.4), lens=32, fstop=4)

def table_new():                         # mais hier, sur sa table
    apart(lamp=False); table_photos(new=True); indoor(-0.4, world=.15)
    S((-4, -5, 9), (0, 1, 3.2), (-3.2, -3.6, 8.2), (0, 0, 3.2), lens=32, fstop=5)

def new_photo():                         # une nouvelle photo de moi
    apart(); table_photos(k=6, new=True); indoor(-0.35, world=.15)
    S((0, -2.8, 7.2), (0, -.2, 3.2), (0, -2.0, 6.0), (0, -.2, 3.2), lens=40, fstop=4)

def photo_bedroom():                     # prise ce matin
    apart(); photo("pz", "sleep", (0, 0, 3.25), w=2.6, rz=0); indoor(-0.35, world=.15)
    S((0, -1.8, 7.6), (0, .1, 3.25), (0, -1.2, 6.6), (0, .1, 3.25), lens=44, fstop=4)

def lina_terror():                       # dans ma chambre
    bedroom9(day=False); nightlook(expo=-0.3); l = lina("lina", 2, 4, 0, expr="pop_shock"); F(l, 0, d=8.0, lens=46)

INS = {k: v for k, v in globals().items() if callable(v) and k in {x[3] for x in CC.SHOTS}}
INS["stairs"] = stairs9
def build(name):
    CUR["name"] = name
    for kd in ("balcony", "bike", "wave", "sleep"): lina_photo(kd)
    core.reset(); A._CTR.clear(); INS[CC.SRC[name]]()
if __name__ == "__main__":
    names = [n for n, *_ in CC.SHOTS] if A.SEL == "all" else A.SEL.split(",")
    for k in names:
        core.reset(); A._CTR.clear(); build(k)
