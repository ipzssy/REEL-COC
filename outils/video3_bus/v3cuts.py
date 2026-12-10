"""Découpage de la vidéo 3 (sans bpy) : partagé par anim_v3.py, sfxv3.py et assemble_v3.py."""
import json, os
FPS = 30
V3D = "/tmp/claude-0/s/047975074569/scratchpad/v3"
# ------------------------------------------------------------------ shot list: (name, narration segment, weight)
SHOTS = [
    ("v0", 0, 1.0), ("v1", 0, 1.0),
    ("v2", 1, 1.0), ("v3", 1, .7), ("v4", 1, 1.0), ("v5", 1, .9),
    ("v6", 2, 1.0), ("v7", 2, 1.0), ("v8", 2, .8),
    ("v9", 3, 1.2), ("v10", 3, 1.0),
    ("v11", 4, 1.2), ("v12", 4, .7), ("v13", 4, 1.0),
    ("v14", 5, 1.0), ("v15", 5, 1.0),
    ("v16", 6, 1.0), ("v17", 6, 1.0),
    ("v18", 7, 1.0), ("v19", 7, .7), ("v20", 7, .5), ("v21", 7, 1.0),
    ("v22", 8, 1.0),
    ("v23", 9, 1.0), ("v24", 9, 1.0),
    ("v25", 10, 1.2), ("v26", 10, 1.0),
    ("v27", 11, .8), ("v28", 11, 1.0), ("v29", 11, 1.0),
    ("v30", 12, 1.2), ("v31", 12, 1.0),
    ("v32", 13, 1.0), ("v33", 13, 1.0), ("v34", 13, .7),
    ("v35", 14, .8), ("v36", 14, 1.0), ("v37", 14, .9),
    ("v38", 15, 1.2), ("v39", 15, 1.0),
    ("v40", 16, 1.0), ("v41", 16, 1.0),
    ("v42", 17, .8), ("v43", 17, 1.2),
]
TAIL = 1.2   # seconds after the last word

def timing():
    p = V3D + "/timing.json"
    if os.path.exists(p): return json.load(open(p))
    sc = json.load(open(V3D + "/narr/script.json")); t = 0.0; out = []
    for _, _, txt in sc:
        d = len(txt.split()) / 3.6; out.append([t, t + d]); t += d + .28
    return out

def make_cuts():
    tm = timing(); cuts = []
    for seg, (s, e) in enumerate(tm):
        sh = [x for x in SHOTS if x[1] == seg]; W = sum(w for _, _, w in sh); t = s
        for k, (_, _, w) in enumerate(sh):
            cuts.append(round((0.0 if not cuts else t) * FPS)); t += (e - s) * w / W
    cuts.append(round((tm[-1][1] + TAIL) * FPS)); return cuts
CUTS = make_cuts(); IDX = {n: i for i, (n, _, _) in enumerate(SHOTS)}
