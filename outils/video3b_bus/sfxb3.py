"""Effets sonores du Bus des compliments, version style Banque (b3)."""
import numpy as np
import sfxv3 as SV
from sfxv3 import *
import b3cuts as BC
def S(n, off=0.0): return BC.CUTS[BC.IDX[n]] / 30 + off
def D(n, m=None):
    i = BC.IDX[n]; j = i + 1 if m is None else BC.IDX[m] + 1; return (BC.CUTS[j] - BC.CUTS[i]) / 30

def cues():
    C = []; add = lambda t, nm, g=1.0, **k: C.append((t, nm, g, k))
    add(0, "whoosh", .8, d=1.2, lo=150, hi=2500); add(0, "birds", .6, d=D("b0", "b2"))
    add(S("b1", .1), "coins", .7) if "coins" in LIB else add(S("b1", .1), "pop", .5); add(S("b1", D("b1") * .45), "warn", .6)
    add(S("b2"), "engine", .5, d=D("b2", "b3"), f=42)
    add(S("b3", D("b3") * .35), "doorp", .9); C.append((S("b3"), "steps", .5, dict(d=D("b3"), every=.45)))
    add(S("b4", D("b4") * .5), "pop", .5); add(S("b5"), "whoosh", .5, d=.4); add(S("b5", .2), "tick", .6)
    add(S("b6", .05), "bip", 1.0); add(S("b6", .1), "sparkle", .4, d=.8)
    add(S("b7"), "buzz", 1.0, d=D("b7", "b8")); add(S("b9"), "whoosh", .7, d=.5); add(S("b9", D("b9") * .78), "hit", .9)
    add(S("b10"), "birds", .5, d=D("b10", "b11")); add(S("b11", .1), "pop", .6); add(S("b12"), "whoosh", .5, d=.4)
    add(S("b13", D("b13") * .5), "pop", .4); add(S("b14"), "hit", .5); add(S("b14", .2), "warn", .4); add(S("b15"), "drone", .3, d=D("b15"), f=70)
    add(S("b16"), "rain", .9, d=D("b16", "b17")); C.append((S("b16"), "steps", .45, dict(d=D("b16", "b17"), every=.5)))
    for k in range(4): add(S("b17", .4 + k * .5), "splash_step", .8)
    add(S("b17", D("b17") * .3), "engine", .7, d=D("b17") * .7, f=40)
    add(S("b18"), "ding", .7, f=988, d=1.5); add(S("b19"), "sparkle", .5, d=.9)
    add(S("b20", D("b20") * .2), "doorp", .7); C.append((S("b20"), "steps", .5, dict(d=D("b20") * .8, every=.4)))
    add(S("b21"), "sparkle", .5, d=1.0); add(S("b22", .05), "bip", 1.0); add(S("b22", .25), "bip", .8)
    add(S("b23"), "whoosh", .6, d=.4); add(S("b23", .15), "ding", .7, f=1318, d=1.2)
    add(S("b24"), "cheer", .8, d=D("b24")); add(S("b25"), "whoosh", .6, d=.4)
    for k in range(3): add(S("b25", .1 + k * D("b25") / 3), "tick", .8)
    add(S("b25", D("b25") * .7), "ding", .8, f=1568, d=1.0); add(S("b26"), "sparkle", .5, d=1.0)
    add(S("b27"), "rain", 1.0, d=D("b27", "b29")); add(S("b27", D("b27") * .5), "engine", .6, d=D("b27") * .5, f=40)
    add(S("b28"), "drone", .4, d=D("b28", "b29"), f=70); add(S("b29"), "heart", .8, d=D("b29", "b30"))
    add(S("b31"), "drone", .35, d=D("b31", "b32"), f=70); add(S("b32"), "tick", .6)
    add(S("b33", .05), "bip", 1.1); add(S("b34"), "laugh", .9, d=D("b34")); add(S("b35"), "sparkle", .7, d=1.2); add(S("b35", .2), "pop", .6)
    add(S("b36"), "drone", .6, d=D("b36", "b38"), f=55); add(S("b36", .2), "whoosh", .4, d=.6)
    C.append((S("b37"), "steps", .4, dict(d=D("b37"), every=.55, room=.4))); add(S("b38", .3), "creak", .7, d=1.2)
    add(S("b39", D("b39") * .4), "paper", .9); add(S("b40"), "hit", .6); add(S("b40", .2), "paper", .6); add(S("b41"), "warn", .4); add(S("b41", .1), "paper", .5)
    add(S("b42"), "gasp", .8); add(S("b42"), "hit", .8); add(S("b43"), "whoosh", .5, d=.4); add(S("b43", .3), "tick", .7)
    add(S("b44", .3), "bip", .7); add(S("b46"), "paper", .7); add(S("b46"), "drone", .4, d=D("b46"), f=60)
    add(S("b47"), "crowd", .7, d=D("b47", "b52")); add(S("b48"), "cheer", .6, d=D("b48")); add(S("b49", D("b49") * .6), "feedback", .6, d=.8)
    add(S("b51"), "drone", .5, d=D("b51", "b53"), f=60); add(S("b52"), "heart", .7, d=D("b52", "b53"))
    add(S("b54"), "buzz", 1.2, d=D("b54", "b55")); add(S("b54"), "hit", 1.0); add(S("b54", .1), "boom", .7, d=1.6)
    add(S("b55"), "gasp", 1.0, d=1.6); add(S("b55", .3), "crowd", .6, d=D("b55"))
    add(S("b56", D("b56") * .5), "hit", .9); add(S("b56", D("b56") * .5), "off", .8)
    add(S("b57"), "rain", 1.0, d=D("b57", "b58")); C.append((S("b57"), "steps", .5, dict(d=D("b57"), every=.55)))
    add(S("b59"), "engine", .4, d=D("b59"), f=40); add(S("b59", .2), "sparkle", .5, d=1.0)
    add(S("b60"), "doorp", .8); C.append((S("b60", .4), "steps", .45, dict(d=D("b60") - .4, every=.45)))
    add(S("b62", .3), "wink", .7); add(S("b63", .05), "bip", 1.1); add(S("b63", .15), "sparkle", .8, d=1.6, n=26)
    add(S("b64"), "ding", .6, f=1318, d=2.0); add(S("b65"), "engine", .4, d=D("b65"), f=40)
    return C

def build(END):
    tr = np.zeros(int((END + 4) * SR), np.float32)
    for t, n, g, k in cues():
        if t >= END: continue
        x = steps(**k) if n == "steps" else LIB[n](**k)
        i = int(t * SR); x = x[:len(tr) - i]; tr[i:i + len(x)] += (x * g).astype(np.float32)
    return tr[:int(END * SR)]

if __name__ == "__main__":
    END = BC.CUTS[-1] / 30; a = build(END); print("ok", round(END, 2), float(np.max(np.abs(a))))
