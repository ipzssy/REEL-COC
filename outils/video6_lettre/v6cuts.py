"""Découpage de la vidéo 6 (sans bpy) : partagé par anim_v5.py, sfxv5.py et assemble_v5.py."""
import json, os
FPS = 30
V3D = "/tmp/claude-0/s/047975074569/scratchpad/v6"
# ------------------------------------------------------------------ shot list: (name, narration segment, weight)
SHOTS = [
    ("g0", 0, 1.1), ("g1", 0, 1.0), ("g2", 0, 1.0),
    ("g3", 1, 1.2), ("g4", 1, .7), ("g5", 1, 1.0),
    ("g6", 2, 1.0), ("g7", 2, 1.2), ("g8", 2, 1.2),
    ("g9", 3, 1.0), ("g10", 3, 1.0),
    ("g11", 4, 1.0), ("g12", 4, 1.4),
    ("g13", 5, 1.2), ("g14", 5, 1.0),
    ("g15", 6, 1.2), ("g16", 6, 1.0),
    ("g17", 7, 1.0), ("g18", 7, 1.0),
    ("g19", 8, 1.0),
    ("g20", 9, 1.0), ("g21", 9, 1.0),
    ("g22", 10, 1.3), ("g23", 10, 1.0),
    ("g24", 11, 1.0),
    ("g25", 12, 1.0), ("g26", 12, 1.0),
    ("g27", 13, .9), ("g28", 13, 1.1),
    ("g29", 14, .9), ("g30", 14, 1.0), ("g31", 14, 1.2),
    ("g32", 15, 1.0), ("g33", 15, 1.0),
    ("g34", 16, 1.0), ("g35", 16, .8), ("g36", 16, 1.1),
    ("g37", 17, 1.0), ("g38", 17, 1.1), ("g39", 17, 1.2),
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
