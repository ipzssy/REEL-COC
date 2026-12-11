"""Les transparents (v9) : personnages qui s'effacent partie par partie."""
import sys; sys.path.insert(0, "/tmp/claude-0/s/047975074569/scratchpad/r2bl")
from v6kit import *
import bpy

PARTS = {"hands": ("hand",), "arms": ("hand", "armL", "armR", "cuff"), "legs": ("legL", "legR", "boot", "shoe"),
         "head": ("_head", "hair", "glarm", "glbr", "glh", "glr", "_hat"), "all": ("",)}

def _fade_mat(m, key):
    m2 = m.copy(); m2.name = m.name + "_g" + key; nt = m2.node_tree
    out = next(n for n in nt.nodes if n.type == "OUTPUT_MATERIAL")
    if not out.inputs["Surface"].links: return m2, None
    src = out.inputs["Surface"].links[0].from_socket
    tr = nt.nodes.new("ShaderNodeBsdfTransparent"); mx = nt.nodes.new("ShaderNodeMixShader")
    nt.links.new(tr.outputs[0], mx.inputs[1]); nt.links.new(src, mx.inputs[2]); nt.links.new(mx.outputs[0], out.inputs["Surface"])
    mx.inputs[0].default_value = 1.0; m2.surface_render_method = "BLENDED"
    try: m2.use_transparency_overlap = True
    except Exception: pass
    return m2, mx

def ghost(ch, part, keys):
    """keys: [(frame, visibility 0..1), ...] ; part in PARTS or a tuple of name fragments."""
    frags = PARTS.get(part, part) if isinstance(part, str) else part
    mixes = []
    for o in ch.coll.all_objects:
        if o.type != "MESH" or not any(f in o.name for f in frags): continue
        for sl in o.material_slots:
            if not sl.material: continue
            m2, mx = _fade_mat(sl.material, o.name); sl.link = "OBJECT"; sl.material = m2
            if mx: mixes.append(mx)
    for mx in mixes:
        for f, v in keys:
            mx.inputs[0].default_value = v; mx.inputs[0].keyframe_insert("default_value", frame=f)
    return mixes

def lina(n, x, y, rot, expr="content", z=0.0):
    return actor(n, "crush", x, y, rot, top="#f2c12e", bot="#2a4a9a", hair="#2a1a12", expr=expr, counter=False, z=z, skin="#c68a5c")

def rose(n, x, y, rot, expr="smile", z=0.0, hat=True):
    ch = actor(n, "grandma", x, y, rot, top="#c86a8a", bot="#4a3a5a", expr=expr, counter=False, z=z, hide=("gm_needle", "gm_knit", "gm_yarn"))
    if hat:
        H = mat("rosehat", hexc("#8a2a4a"), rough=.6); F = mat("roseflw", hexc("#f2e2a0"), rough=.5)
        cyl(n + "_hatb", 1.35, .12, (0, 0, .82), H, 24, parent=ch.head); cyl(n + "_hatt", .85, .7, (0, 0, 1.2), H, 24, parent=ch.head)
        sphere(n + "_hatf", .22, (.7, -.5, 1.05), F, parent=ch.head)
    return ch
