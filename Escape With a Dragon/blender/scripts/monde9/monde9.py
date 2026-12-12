# Maquettes phase 9 : rendu des vues de la carte. Usage :
#   blender -b --factory-startup -P monde9.py -- <dossier_sortie> <vue> [vue ...] [--rapide] [--noel]
# Vues : biome1..biome12, transition1..transition11, ciel, carte, village, bases, rebirth, repaires, entrainement,
#        explorateurs, evenements (+ suffixe _noel avec --noel).
import sys, os, math, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
from mathutils import Vector as V
import lib9 as L
import biomes9 as B
import village9 as VG
import gardiens9 as GD

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
OUT = os.path.abspath(argv[0])
VUES = [a for a in argv[1:] if not a.startswith("--")]
RAPIDE = "--rapide" in argv
NOEL = "--noel" in argv
EMBLEME = "--sans-embleme" not in argv
B.NOEL = VG.NOEL = NOEL
os.makedirs(OUT, exist_ok=True)
RES = (960, 540) if RAPIDE else (1600, 900)
SPP = 20 if RAPIDE else 56

def fit(arm, length):
    """Met une créature importée à la longueur voulue (studs) en posant ses pieds au sol."""
    bpy.context.view_layer.update()
    pts = []
    for ch in arm.children_recursive:
        if ch.type == "MESH":
            pts += [ch.matrix_world @ V(cc) for cc in ch.bound_box]
    if not pts:
        return arm
    mn = V((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    mx = V((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    cur = max(mx.x - mn.x, mx.y - mn.y)
    k = length / max(cur, 0.01)
    base = arm.location.copy()
    arm.scale = arm.scale * k
    bpy.context.view_layer.update()
    pts = []
    for ch in arm.children_recursive:
        if ch.type == "MESH":
            pts += [ch.matrix_world @ V(cc) for cc in ch.bound_box]
    zmin = min(p.z for p in pts)
    arm.location.z += base.z - zmin
    return arm

def creature(name, loc, rot, length, c=None):
    a = L.import_creature(name, loc, rot, 1.0, c)
    if a:
        fit(a, length)
    return a

def finish(sc, amb, path, cam, res=None, spp=None):
    L.compositor(sc, **amb)
    L.camera(sc, *cam)
    L.render(sc, os.path.join(OUT, path + ("_noel" if NOEL else "") + ".png"), res or RES, spp or SPP)

def vue_biome(i):
    sc = L.reset()
    for j in (i - 1, i, i + 1):
        if 1 <= j <= 12:
            B.build_biome(j, detail=1.0 if j == i else 0.5, scatter=(j == i))
            if j == i:
                vue_biome_noel_extra(i)
    if i == 1:
        B.build_terrain(-120, B.Y0, 300, 6, "Village_bord")
    side = 1 if i % 2 else -1
    pos = B.lair(i, L.coll(f"Biome{i}"), side)
    if pos:
        creature(B.GUARDIANS[i], pos, -math.pi / 2 if side > 0 else math.pi / 2, 40 + 2 * i)
    amb = B.ambiance(sc, i)
    y0, y1 = B.biome_y(i)
    finish(sc, amb, f"biome{i:02d}", ((-42, y0 + 8, 74), (8, y0 + 200, 0), 22))
    if EMBLEME:
        cx, cy = B.emblem_spot(i)
        if i == 12:
            cam = ((0, cy - 150, 60), (0, cy + 40, 30), 22)
        else:
            cam = {2: ((-10, cy - 20, 125), (128, cy + 6, 40), 22), 9: ((-10, cy - 46, 60), (135, cy + 6, 34), 20)}.get(i, ((-4, cy - 22, 64), (130, cy + 10, 14), 20))
        finish(sc, amb, f"embleme{i:02d}", cam)

def vue_transition(i):
    sc = L.reset()
    for j in (i, i + 1):
        B.build_biome(j, detail=0.8)
    amb = B.ambiance(sc, i + 1 if i >= 5 else i)
    y = B.biome_y(i)[1]
    finish(sc, amb, f"transition{i:02d}_{i + 1:02d}", ((30, y - 130, 72), (-5, y + 40, 14), 24))

def amb_village(sc):
    if NOEL:  # crépuscule d'hiver chaleureux
        L.gradient_sky(sc, L.hexc("27306e"), L.hexc("ffc8a8"), 1.2, stars=0.25)
        L.add_sun(3.2, (1.0, 0.78, 0.55), 20, -35)
        return dict(mist_col=(0.85, 0.75, 0.8), mist=0.25, mist_start=260, mist_depth=1600)
    amb = B.ambiance(sc, 0)
    L.gradient_sky(sc, L.hexc("2a6cff"), L.hexc("9fdcff"), 1.15)
    amb.update(mist=0.14, mist_start=520, mist_depth=2200)
    return amb

def look(e, loc, tgt):
    bpy.context.view_layer.update()
    return tuple(e.matrix_world @ VG.lb(*loc)), tuple(e.matrix_world @ VG.lb(*tgt))

def vue_biome_noel_extra(i):
    if NOEL:
        VG.noel_biome(i, L.coll(f"Biome{i}"))

def vue_village():
    sc = L.reset()
    B.build_biome(1, detail=0.6, scatter=True)
    vue_biome_noel_extra(1)
    VG.village((0, 3, 7, 11), dragons=2, lizards=1)
    amb = amb_village(sc)
    finish(sc, amb, "village", ((0, -590, 215), (0, 70, 10), 24))
    finish(sc, amb, "village_place", ((-46, -88, 46), (6, 70, 8), 22))
    finish(sc, amb, "village_entree", ((52, 96, 22), (0, 182, 24), 24))
    finish(sc, amb, "village_cascades", ((150, -150, 70), (300, -10, 30), 22))

def vue_bases():
    sc = L.reset()
    VG.village((0, 0, 0, 0), dragons=5, lizards=2, extras=False)
    amb = amb_village(sc)
    finish(sc, amb, "bases", ((0, -470, 330), (0, -110, 0), 24))
    for k in range(1, 5):
        e = bpy.data.objects[f"Base{k}"]
        cam = look(e, (26, 50, -98), (0, 30, 16))
        finish(sc, amb, f"base{k}", (*cam, 18))

RB = tuple(range(12))
def vue_rebirth(stages=None):
    stages = stages or RB
    for r in stages:
        sc = L.reset()
        cv = L.coll("Village")
        B.build_terrain(-360, 200, 360, 6, "Village", cv)
        e = VG.base(1, r, dragons=5, lizards=2)
        rr = random.Random(7)
        for q in range(40):
            x, y = rr.uniform(-330, -20), rr.uniform(-200, 120)
            if abs(x + 170) < 75 and abs(y + 60) < 75:
                continue
            VG.put(rr.choice(["Cerisier", "ArbreVert", "ArbreVert"]), (x, y, 0.2), rr.uniform(0, 6), rr.uniform(1, 1.5), None, cv)
        amb = amb_village(sc)
        cam = look(e, (30, 62, -118), (0, 22, 8))
        finish(sc, amb, f"rebirth_R{r:02d}", (*cam, 24))

def vue_repaire(i):
    sc = L.reset()
    B.build_biome(i, detail=1.0, scatter=True)
    vue_biome_noel_extra(i)
    side = 1 if i % 2 else -1
    pos = B.lair(i, L.coll(f"Biome{i}"), side)
    if pos:
        creature(B.GUARDIANS[i], pos, -math.pi / 2 if side > 0 else math.pi / 2, 40 + 2 * i)
    amb = B.ambiance(sc, i)
    y0, y1 = B.biome_y(i)
    yl = y1 - 55
    finish(sc, amb, f"repaire{i:02d}", ((side * 18, yl - 95, 34), (side * 100, yl, 14), 24))

def vue_nids(i=1):
    sc = L.reset()
    B.build_biome(i, detail=1.0, scatter=True)
    vue_biome_noel_extra(i)
    amb = B.ambiance(sc, i)
    x, y = B.nests_of(i)[1]
    z = B.ground_z(x, y)
    finish(sc, amb, f"nids{i:02d}", ((x - 34, y - 30, z + 20), (x + 2, y + 6, z + 2), 30))

CONCEPT = "A"
def vue_entrainement():
    sc = L.reset()
    c = L.coll("Village")
    B.build_terrain(-330, 0, 330, 5, "Village", c)
    rnd = random.Random(3)
    VG.training_v2(c, rnd, CONCEPT, with_dragon=True)
    for q in range(30):
        x, y = rnd.uniform(-200, 200), rnd.uniform(-320, -80)
        if abs(x) < 105 and -275 < y < -150:
            continue
        VG.put(rnd.choice(["Cerisier", "ArbreVert", "ArbreVert"]), (x, y, 0.2), rnd.uniform(0, 6), rnd.uniform(1, 1.5), None, c)
    if NOEL:
        VG.snowfall(c, (-200, 200, -330, -80), 500, (3, 70))
    cams = {"A": ((70, -150, 40), (0, -205, 16), 24), "B": ((90, -140, 46), (10, -215, 14), 24), "C": ((90, -130, 64), (0, -195, 38), 24)}
    finish(sc, amb_village(sc), "entrainement" + CONCEPT, cams[CONCEPT])

def vue_explorateurs():
    sc = L.reset()
    i = 2
    B.build_biome(i, detail=1.0, scatter=True)
    c = L.coll("Explo")
    y0, y1 = B.biome_y(i)
    y = y0 + 120
    z = B.ground_z(4, y)
    VG.avatar_obj("Joueur", (4, y, z), math.pi, "course", c, shirt=L.hexc("3a7bff"))
    for q, (nm, dx, dy) in enumerate((("BasilicAstral", -7, -9), ("AnolisRubis", 8, -12), ("AnolisRose", -2, -20))):
        zz = B.ground_z(4 + dx, y + dy)
        VG.creature(nm, (4 + dx, y + dy, zz), math.pi / 2, 9.5, c)
        tm = L.Mesh()
        for k in range(6):
            tm.ico((4 + dx, y + dy - 3 - k * 2.2, zz + 1.2), 0.7 - k * 0.09, (0.6, 1, 0.9), 0, mat=L.mat_emit("Poussiere", (0.6, 1.0, 0.85), 4 - k * 0.5))
        tm.obj("Trace", c=c)
    finish(sc, B.ambiance(sc, i), "explorateurs", ((20, y + 26, z + 8), (2, y - 9, z + 3), 30))

def vue_evenements():
    sc = L.reset()
    B.build_biome(1, detail=0.6, scatter=False)
    VG.village(bases=False, extras=True)
    VG.star(L.coll("Village"), (175, 120, 4))
    finish(sc, amb_village(sc), "evenements", ((0, -90, 210), (0, 125, 0), 17))

def vue_chute(i=3):
    sc = L.reset()
    B.build_biome(i, detail=1.0, scatter=True)
    y0, y1 = B.biome_y(i)
    x, y = 70, y0 + 120
    VG.star(L.coll("Chute"), (x, y, B.ground_z(x, y) + 1), trail_from=(-150, y + 180, 260))
    finish(sc, B.ambiance(sc, i), "chute_celeste", ((-10, y - 120, 50), (50, y + 10, 22), 24))

def vue_gardien(i):
    """Planche de concept : repos, rugissement, sommeil + joueur pour l'échelle."""
    sc = L.reset()
    c = L.coll("Gardien")
    pr = B.BIOMES[i]
    gm = L.Mesh()
    gm.disc((0, 0, 0), 900, pr["g1"], 64)
    rnd = random.Random(i)
    for q in range(60):
        a, r = rnd.uniform(0, 6.28), rnd.uniform(70, 240)
        gm.ico((math.cos(a) * r, math.sin(a) * r + 60, 0), rnd.uniform(3, 9), L.shade(pr["cliff"], rnd.uniform(0.8, 1.1)), 1, (1, 1, 0.6), 0.2, q)
    gm.obj("Sol", c=c)
    GD.spawn(i, (-50, 14, 0), 1.25, "repos", c)
    GD.spawn(i, (2, 0, 0), -0.55, "rugissement", c)
    GD.spawn(i, (52, 18, 0), 1.4, "sommeil", c)
    VG.avatar_obj("Joueur", (-22, -26, 0), 2.6, "debout", c)
    amb = B.ambiance(sc, 1)
    L.gradient_sky(sc, L.shade(GD.get(i)["glow"], 0.55), L.hexc("e8f0ff"), 1.0)
    amb.update(mist=0.02)
    L.point((-30, -70, 70), 90000, (1, 0.95, 0.9), 40, c)
    L.point((40, 40, 40), 30000, GD.get(i)["glow"], 20, c)
    finish(sc, amb, f"gardien{i:02d}", ((0, -118, 32), (0, 8, 14), 30))

def vue_nids12():
    sc = L.reset()
    c = L.coll("Nids")
    gm = L.Mesh()
    gm.disc((0, 0, 0), 900, L.hexc("8fbf6a"), 64)
    for i in range(1, 13):
        x, y = ((i - 1) % 4 - 1.5) * 26, (1 - (i - 1) // 4) * 26
        gm.cyl((x, y, -0.4), (x, y, 0.1), 11.5, 11.5, L.shade(B.BIOMES[i]["g1"], 0.9), 24)
        o = GD.nest9(i, B.EGG[i]).obj(f"Nid{i}", c=c)
        o.location = (x, y, 0.1)
        B.text3d(f"{i}. {B.BIOMES[i]['nom']}", (x, y - 13, 0.3), 1.6, (1, 1, 1), rot=(0, 0, 0), extrude=0.1, glow=1.5, c=c)
    gm.obj("Sol", c=c)
    amb = B.ambiance(sc, 1)
    amb.update(mist=0.0)
    finish(sc, amb, "nids_12", ((0, -96, 70), (0, -2, 0), 34))

def vue_carte(top=False):
    sc = L.reset()
    for j in range(1, 13):
        B.build_biome(j, detail=0.35, scatter=False, step=8.0)
        vue_biome_noel_extra(j) if NOEL else None
    VG.village((0, 3, 7, 11), dragons=0, lizards=0)
    amb = amb_village(sc)
    amb.update(mist=0.12, mist_start=900, mist_depth=4000)
    if top:
        sc.render.resolution_percentage = 100
        finish(sc, amb, "carte_ciel", ((0, 1480, 2600), (0, 1480, 0), 1, 3800), res=(600, 3000) if not RAPIDE else (360, 1800))
    else:
        finish(sc, amb, "carte", ((-640, -820, 780), (0, 920, 0), 22))

for v in VUES:
    print("[monde9] vue", v)
    if v.startswith("biome"):
        vue_biome(int(v[5:]))
    elif v.startswith("transition"):
        vue_transition(int(v[10:]))
    elif v == "village":
        vue_village()
    elif v == "bases":
        vue_bases()
    elif v.startswith("rebirth"):
        vue_rebirth(tuple(int(s) for s in v[7:].split("-")) if len(v) > 7 else None)
    elif v.startswith("repaire"):
        vue_repaire(int(v[7:]))
    elif v == "nids12":
        vue_nids12()
    elif v == "nids":
        vue_nids()
    elif v.startswith("entrainement"):
        CONCEPT = v[12:] or "A"
        vue_entrainement()
    elif v == "explorateurs":
        vue_explorateurs()
    elif v == "evenements":
        vue_evenements()
    elif v == "chute":
        vue_chute()
    elif v.startswith("gardien"):
        vue_gardien(int(v[7:]))
    elif v == "carte":
        vue_carte()
    elif v == "ciel":
        vue_carte(top=True)
    else:
        print("[monde9] vue inconnue", v)
print("[monde9] terminé")
