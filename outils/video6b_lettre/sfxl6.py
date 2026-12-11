"""Effets sonores de La lettre de mes 80 ans, style Banque (l6) : repères de sfxv6 sur le nouveau découpage + inserts."""
import numpy as np, types
import l6cuts as CC
import sfxv6 as SV
from sfxv3 import LIB, SR, steps
IDX = dict(CC.IDX)
for n, _, _, s, _a in CC.SHOTS:
    if s[0] == "g" and s[1:].isdigit() and s not in IDX: IDX[s] = CC.IDX[n]
IDX["g0"] = CC.IDX["l0"]
SV.VC = types.SimpleNamespace(CUTS=CC.CUTS, IDX=IDX)
S, D = SV.S, SV.D
def cues():
    C = [(t, n, g, (dict(k, d=max(k["d"], 1.2)) if n == "cheer" and "d" in k else k)) for t, n, g, k in SV.cues()]; add = lambda t, nm, g=1.0, **k: C.append((t, nm, g, k))
    add(S("l4"), "paper", .6); add(S("l4", .1), "sparkle", .4, d=.8); add(S("l7b"), "paper", .5)
    add(S("l9"), "paper", .7); add(S("l12"), "ding", .4, f=880, d=.8); add(S("l14b"), "sparkle", .4, d=.8)
    add(S("l15"), "pop", .5); add(S("l19"), "hit", .4); add(S("l20b"), "paper", .7); add(S("l22"), "gasp", .6)
    add(S("l24b"), "hum", .3, d=D("l24b")); add(S("l29"), "paper", .5); add(S("l30"), "heart", .4, d=D("l30"))
    add(S("l34"), "squelch", .4); add(S("l34", .1), "sparkle", .4, d=.8); add(S("l37"), "engine", .4, d=D("l37"))
    add(S("l38"), "hit", .6); add(S("l38", .05), "warn", .4); add(S("l40"), "gasp", .6); add(S("l41"), "laugh", .3, d=1.0)
    add(S("l48"), "hit", .5); add(S("l48", .05), "drone", .4, d=D("l48"), f=50); add(S("l51"), "engine", .5, d=D("l51"))
    add(S("l57"), "paper", .5)
    return C
def build(END):
    tr = np.zeros(int((END + 4) * SR), np.float32)
    for t, n, g, k in cues():
        if t >= END: continue
        x = steps(**k) if n == "steps" else LIB[n](**k)
        i = int(t * SR); x = x[:len(tr) - i]; tr[i:i + len(x)] += (x * g).astype(np.float32)
    return tr[:int(END * SR)]
if __name__ == "__main__":
    END = CC.CUTS[-1] / 30; a = build(END); print("ok", round(END, 2), float(np.max(np.abs(a))))
