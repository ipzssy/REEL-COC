"""Effets sonores de La 25e heure, style Banque (c4) : reprend les repères de sfxv4 sur le nouveau découpage + inserts."""
import numpy as np, types
import c4cuts as CC
import sfxv4 as SV
from sfxv3 import LIB, SR, steps
IDX = dict(CC.IDX)
for n, _, _, s in CC.SHOTS:
    if s.startswith("w"): IDX[s] = CC.IDX[n]
SV.VC = types.SimpleNamespace(CUTS=CC.CUTS, IDX=IDX)
S, D = SV.S, SV.D
def cues():
    C = SV.cues(); add = lambda t, nm, g=1.0, **k: C.append((t, nm, g, k))
    for n in ("c1", "c11", "c48"):   # cadran qui défile puis s'arrête net
        add(S(n), "whoosh", .7, d=.5); add(S(n, .05), "clocktick", .9, d=D(n) * .7, every=.12)
        add(S(n, D(n) * .7), "hit", .8); add(S(n, D(n) * .7), "ding", .6, f=784, d=1.2)
    add(S("c4"), "sparkle", .6, d=D("c4")); add(S("c4"), "drone", .3, d=D("c4"), f=62)
    C.append((S("c22"), "steps", .9, dict(d=D("c22"), every=.38)))
    add(S("c26"), "hit", .5); add(S("c26", .1), "drone", .4, d=D("c26"), f=50)
    add(S("c15"), "pop", .5); add(S("c20"), "sparkle", .4, d=.8)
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
