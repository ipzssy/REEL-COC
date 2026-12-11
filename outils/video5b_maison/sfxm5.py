"""Effets sonores de La maison qui rétrécit, style Banque (m5) : repères de sfxv5 sur le nouveau découpage + inserts."""
import numpy as np, types
import m5cuts as CC
import sfxv5 as SV
from sfxv3 import LIB, SR, steps
IDX = dict(CC.IDX)
for n, _, _, s, _a in CC.SHOTS:
    if s[0] == "h" and s[1:].isdigit() and s not in IDX: IDX[s] = CC.IDX[n]
IDX["h0"] = CC.IDX["m0"]; IDX["h32"] = CC.IDX["m44"]
SV.VC = types.SimpleNamespace(CUTS=CC.CUTS, IDX=IDX)
S, D = SV.S, SV.D
def cues():
    C = SV.cues(); add = lambda t, nm, g=1.0, **k: C.append((t, nm, g, k))
    add(S("m3"), "gasp", .5); add(S("m4"), "crowd", .4, d=D("m4")); add(S("m6"), "pop", .4); add(S("m8"), "clink", .8)
    add(S("m13"), "drone", .3, d=D("m13"), f=60); add(S("m19"), "rise", .6, d=D("m19")); add(S("m19", D("m19") * .8), "ding", .5, f=1175, d=.8)
    add(S("m23"), "warn", .4); add(S("m27"), "hit", .5); add(S("m27", .1), "sparkle", .4, d=.8)
    add(S("m29"), "scratch", .7); add(S("m29", .1), "paper", .6); add(S("m32"), "creak", .5, d=.8)
    add(S("m41"), "heart", .5, d=D("m41")); add(S("m46"), "creak", .8, d=.8); add(S("m46", .1), "rise", .5, d=D("m46"))
    add(S("m49"), "crowd", .5, d=D("m49")); add(S("m50"), "hit", .4); add(S("m55"), "gasp", .6)
    add(S("m56"), "pop", .6); add(S("m56", .3), "laugh", .4, d=1.2); add(S("m61"), "sparkle", .5, d=1.0)
    add(S("m63"), "ding", .5, f=988, d=1.0); add(S("m63", .1), "pop", .6); add(S("m65"), "wink", .5)
    add(S("m67", D("m67") * .3), "off", .5)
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
