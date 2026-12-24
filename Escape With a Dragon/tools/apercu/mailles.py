"""Lot 23 : lit les maquettes des biomes (blender/exports/monde9/biomeN/BiomeNN_Tout.fbx) sans fenêtre et les écrit en JSON pour
tools/apercu/biomes.luau, dans le repère du jeu (studs, x, y, z) avec leurs couleurs telles que Roblox les a importées.
Usage : "C:/Program Files/Blender Foundation/Blender 4.5/blender.exe" -b -noaudio -P tools/apercu/mailles.py -- 1 2 3
Sortie : build/mailles/biomeN.json : { nom : { v : [x, y, z, ...], f : [a, b, c, ...], p : [[r, g, b], ...], c : [couleur par coin] } }"""
import re
import bpy, json, os, sys, time

BIOMES = [int(a) for a in sys.argv[sys.argv.index("--") + 1:]]
os.makedirs("build/mailles", exist_ok=True)
for b in BIOMES:
    t0 = time.time()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=os.path.abspath("blender/exports/monde9/biome%d/Biome%02d_Tout.fbx" % (b, b)), colors_type="LINEAR")
    sortie = {}
    for o in bpy.data.objects:
        if o.type != "MESH":
            continue
        me = o.data
        me.transform(o.matrix_world)
        if o.matrix_world.determinant() < 0:
            me.flip_normals()
        me.calc_loop_triangles()
        col = me.color_attributes[0] if len(me.color_attributes) else None
        v = []
        for s in me.vertices:
            x, y, z = s.co
            v += [round(x, 3), round(z, 3), round(-y, 3)]
        f, c, pal, ids = [], [], [], {}
        for t in me.loop_triangles:
            for k in range(3):
                f.append(t.vertices[k] + 1)
                if col is None:
                    q = (1.0, 1.0, 1.0)
                elif col.domain == "CORNER":
                    q = tuple(round(a, 3) for a in col.data[t.loops[k]].color[:3])
                else:
                    q = tuple(round(a, 3) for a in col.data[t.vertices[k]].color[:3])
                if q not in ids:
                    pal.append(q)
                    ids[q] = len(pal)
                c.append(ids[q])
        sortie[re.sub(r"\.\d{3}$", "", o.name)] = {"v": v, "f": f, "p": pal, "c": c}
    json.dump(sortie, open("build/mailles/biome%d.json" % b, "w"), separators=(",", ":"))
    print("MAILLES biome %d : %d pièces, %.1f Mo, %.1f s" % (b, len(sortie), os.path.getsize("build/mailles/biome%d.json" % b) / 1e6, time.time() - t0))
