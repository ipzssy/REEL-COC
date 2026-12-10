"""Découpage de la vidéo 3 (sans bpy) : partagé par anim_v4.py, sfxv4.py et assemble_v4.py."""
import json, os
FPS = 30
V3D = "/tmp/claude-0/s/047975074569/scratchpad/v4"
# ------------------------------------------------------------------ shot list: (name, narration segment, weight)
SHOTS = [
    ("w0", 0, 1.2), ("w1", 0, 1.0),
    ("w2", 1, 1.2), ("w3", 1, .8), ("w4", 1, 1.0), ("w5", 1, .7),
    ("w6", 2, 1.0), ("w7", 2, .8), ("w8", 2, 1.0),
    ("w9", 3, 1.0), ("w10", 3, 1.0), ("w11", 3, 1.2),
    ("w12", 4, 1.0), ("w13", 4, 1.0), ("w14", 4, .8),
    ("w15", 5, 1.0), ("w16", 5, 1.0),
    ("w17", 6, 1.0), ("w18", 6, 1.0), ("w19", 6, .8),
    ("w20", 7, 1.0), ("w21", 7, 1.2), ("w22", 7, .8),
    ("w23", 8, 1.0),
    ("w24", 9, 1.0), ("w25", 9, 1.2), ("w26", 9, .8),
    ("w27", 10, .8), ("w28", 10, .8), ("w29", 10, 1.0),
    ("w30", 11, 1.0), ("w31", 11, 1.0),
    ("w32", 12, 1.0), ("w33", 12, 1.0),
    ("w34", 13, .8), ("w35", 13, 1.2),
    ("w36", 14, 1.0), ("w37", 14, .8),
    ("w38", 15, 1.2), ("w39", 15, 1.0),
    ("w40", 16, 1.0), ("w41", 16, .7), ("w42", 16, 1.0),
    ("w43", 17, 1.0), ("w44", 17, 1.4),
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
