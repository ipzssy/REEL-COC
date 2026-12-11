# Portraits des cartes (phase 8) : tête et poitrail, fond transparent, lumière de contour de la couleur de rareté.
# Mêmes maillages que le jeu (dragon_especes.py, lezard_especes.py) : aucun modèle n'est modifié.
# Usage : blender -b -P portraits.py -- <dossier> dragons|lezards <Espece ...|tous>
#   variables : RES=512, SAMPLES=24, FILS=3 (cœurs utilisés). Un portrait déjà présent n'est pas refait.
import sys, os, math, json
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import bpy
from mathutils import Vector as V
import lib_creature as L

RACINE = os.path.join(HERE, "..", "..")


def lin(hx):
    return [((int(hx[i:i + 2], 16) / 255) ** 2.2) for i in (1, 3, 5)]


def soleil(nom, force, couleur, rot):
    o = L.link(bpy.data.objects.new(nom, bpy.data.lights.new(nom, "SUN")))
    o.data.energy, o.data.color = force, couleur
    o.data.angle = math.radians(6)
    o.rotation_euler = [math.radians(a) for a in rot]


def cadrer(sc, arm, objs, dragon):
    pts = [o.matrix_world @ v.co for o in objs for v in o.data.vertices]
    if dragon:  # autour de la ou des têtes (os « Tete »), avec le cou et le poitrail
        tetes = [b for b in arm.data.bones if b.name.startswith("Tete")]
        mil = [(b.head_local + b.tail_local) / 2 for b in tetes]
        lon = max(b.length for b in tetes)
        r = lon * (1.55 if len(tetes) == 1 else 1.0)
        av = [p for p in pts if min((p - m).length for m in mil) < r]
        d = V((-0.62, -1.0, 0.16)).normalized()
    else:
        av = pts
        d = V((-0.80, -0.75, 0.42)).normalized()
    cam = L.camera(sc, V((0, 0, 0)) + d, V((0, 0, 0)), 85)
    bpy.context.view_layer.update()
    R = cam.matrix_world.to_3x3()
    dx, dy = R @ V((1, 0, 0)), R @ V((0, 1, 0))
    xs, ys = sorted(p.dot(dx) for p in av), sorted(p.dot(dy) for p in av)
    q = lambda t, f: t[min(len(t) - 1, int(f * len(t)))]
    x0, x1, y0, y1 = q(xs, .004), q(xs, .996), q(ys, .004), q(ys, .996)
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = max(x1 - x0, y1 - y0) * 1.06
    cam.location = dx * (x0 + x1) / 2 + dy * (y0 + y1) / 2 + d * 60
    cam.data.clip_end = 400


def rendre(sc, arm, objs, chemin, couleur, dragon):
    res = int(os.environ.get("RES", "512"))
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = int(os.environ.get("SAMPLES", "24"))
    sc.cycles.use_denoising = True
    sc.render.threads_mode = "FIXED"
    sc.render.threads = int(os.environ.get("FILS", "3"))
    sc.view_settings.view_transform = "Standard"
    sc.render.film_transparent = True
    sc.render.image_settings.color_mode = "RGBA"
    w = bpy.data.worlds.new("Ciel")
    sc.world = w
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value = (0.50, 0.52, 0.78, 1)
    bg.inputs[1].default_value = 0.6
    soleil("Cle", 2.9, (1, 0.95, 0.86), (48, 0, -62))
    soleil("Contour", 4.0, lin(couleur), (70, 0, 150))
    soleil("Contour2", 2.2, (0.75, 0.8, 1), (60, 0, 80))
    cadrer(sc, arm, objs, dragon)
    L.render(sc, chemin, (res, res))


def main():
    a = sys.argv[sys.argv.index("--") + 1:]
    out, genre, voulus = os.path.abspath(a[0]), a[1], a[2:]
    dragon = genre == "dragons"
    base = json.load(open(os.path.join(RACINE, "DRAGON_DATABASE.json" if dragon else "LIZARD_DATABASE.json"), encoding="utf-8"))
    raretes = {r["id"]: r["color"] for r in json.load(open(os.path.join(RACINE, "DRAGON_DATABASE.json"), encoding="utf-8"))["rarities"]}
    raretes["Secret"] = "#D9C8FF"
    if dragon:
        import dragon_especes as G
        faire = lambda s: G.Dragon(s).construire()
    else:
        import lezard_especes as G
        faire = lambda s: G.Lezard(s).construire()
    os.makedirs(out, exist_ok=True)
    for x in base[genre if dragon else "lizards"]:
        sid = x["id"]
        chemin = os.path.join(out, sid + ".png")
        if ("tous" not in voulus and sid not in voulus) or os.path.exists(chemin):
            continue
        sc = L.reset()
        arm, corps, neon, _ = faire(sid)
        rendre(sc, arm, [o for o in (corps, neon) if o], chemin, raretes[x["rarity"]], dragon)
        print("[portrait]", sid, flush=True)


main()
