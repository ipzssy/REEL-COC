# Portraits sur fond transparent des œufs (blender/oeufs) et des selles / station (objets_phase7.py). Phase 8.
# Usage : blender -b -P portraits_objets.py -- <dossier> oeufs|objets
import sys, os, math, glob, runpy
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import bpy
from mathutils import Vector as V
import lib_creature as L

out, genre = os.path.abspath(sys.argv[sys.argv.index("--") + 1]), sys.argv[sys.argv.index("--") + 2]
os.makedirs(out, exist_ok=True)
rendre = L.render


def transparent(sc, chemin, res):
    sc.render.film_transparent = True
    sc.render.image_settings.color_mode = "RGBA"
    sc.render.threads_mode = "FIXED"
    sc.render.threads = int(os.environ.get("FILS", "4"))
    sc.cycles.samples = 24
    for o in list(bpy.data.objects):
        if o.name.startswith("Sol") and o.type == "MESH":
            o.hide_render = True
    rendre(sc, os.path.join(out, os.path.basename(chemin)), (448, 448))


if genre == "objets":
    L.render = transparent
    sys.argv = [sys.argv[0], "--", os.path.join(os.environ["TEMP"], "objets_portraits"), "apercu"]
    runpy.run_path(os.path.join(HERE, "objets_phase7.py"), run_name="__main__")
else:
    for f in sorted(glob.glob(os.path.join(HERE, "..", "oeufs", "*", "Oeuf_*.fbx"))):
        nom = os.path.basename(f)[:-4]
        sc = L.reset()
        bpy.ops.import_scene.fbx(filepath=f)
        obs = [o for o in bpy.data.objects if o.type == "MESH"]
        m = L.principled("Oeuf", (1, 1, 1), rough=0.35)
        t = m.node_tree.nodes.new("ShaderNodeTexImage")
        t.image = bpy.data.images.load(f[:-4] + "_Color.png")
        b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        m.node_tree.links.new(t.outputs[0], b.inputs["Base Color"])
        for o in obs:
            o.data.materials.clear()
            o.data.materials.append(m)
        bpy.context.view_layer.update()
        pts = [o.matrix_world @ V(c) for o in obs for c in o.bound_box]
        lo, hi = [V([f2(p[i] for p in pts) for i in range(3)]) for f2 in (min, max)]
        c, r = (lo + hi) / 2, (hi - lo).length / 2
        L.studio(sc, sky=(0.6, 0.62, 0.9), strength=0.8)
        L.camera(sc, c + V((-0.35, -1, 0.28)).normalized() * r * 3.6, c, 62)
        transparent(sc, nom + ".png", None)
        print("[oeuf]", nom, flush=True)
