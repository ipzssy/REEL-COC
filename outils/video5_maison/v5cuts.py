"""Découpage de la vidéo 5 (sans bpy) : partagé par anim_v5.py, sfxv5.py et assemble_v5.py."""
import json, os
FPS = 30
V3D = "/tmp/claude-0/s/047975074569/scratchpad/v5"
# ------------------------------------------------------------------ shot list: (name, narration segment, weight)
SHOTS = [
    ("h0", 0, 1.2), ("h1", 0, 1.0), ("h2", 0, .9),
    ("h3", 1, 1.0), ("h4", 1, 1.2),
    ("h5", 2, .8), ("h6", 2, 1.0), ("h7", 2, 1.0), ("h8", 2, 1.0),
    ("h9", 3, 1.0), ("h10", 3, 1.2), ("h11", 3, .8),
    ("h12", 4, 1.0), ("h13", 4, 1.0),
    ("h14", 5, 1.2), ("h15", 5, .8), ("h16", 5, 1.0),
    ("h17", 6, 1.0), ("h18", 6, .8), ("h19", 6, 1.2),
    ("h20", 7, 1.0), ("h21", 7, 1.0), ("h22", 7, 1.2),
    ("h23", 8, 1.0), ("h24", 8, 1.0),
    ("h25", 9, 1.0), ("h26", 9, .8), ("h27", 9, 1.2),
    ("h28", 10, 1.0), ("h29", 10, 1.0),
    ("h30", 11, 1.0), ("h31", 11, 1.0), ("h32", 11, 1.0),
    ("h33", 12, 1.2), ("h34", 12, 1.0), ("h35", 12, .8),
    ("h36", 13, 1.0), ("h37", 13, 1.2),
    ("h38", 14, 1.0), ("h39", 14, 1.2),
    ("h40", 15, 1.0), ("h41", 15, 1.0),
    ("h42", 16, 1.0), ("h43", 16, 1.0),
    ("h44", 17, 1.0), ("h45", 17, 1.3),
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
