"""Effets sonores du Miroir en avance (n8), calés sur le découpage n8cuts."""
import numpy as np
import n8cuts as VC
from sfxv3 import LIB, SR, steps
def S(n, off=0.0): return VC.CUTS[VC.IDX[n]] / 30 + off
def D(n, m=None):
    i = VC.IDX[n]; j = i + 1 if m is None else VC.IDX[m] + 1; return (VC.CUTS[j] - VC.CUTS[i]) / 30
def cues():
    C = []; add = lambda t, nm, g=1.0, **k: C.append((t, nm, g, k))
    add(S("n0"), "whoosh", .5); add(S("n1"), "drone", .25, d=D("n1", "n3"), f=60); add(S("n2"), "tick", .6); add(S("n2", .5), "tick", .6)
    add(S("n3"), "sparkle", .35, d=.8); add(S("n4"), "birds", .25, d=D("n4", "n6")); add(S("n5", .3), "hit", .35); add(S("n6", .5), "pop", .4)
    add(S("n8"), "ding", .35, f=1046, d=.8); add(S("n10"), "scratch", .4)
    add(S("n11"), "water", .3, d=D("n11")); add(S("n12"), "hit", .5); add(S("n12", .05), "drone", .35, d=D("n12", "n13"), f=55)
    add(S("n13"), "heart", .45, d=D("n13")); add(S("n14"), "puff", .5); add(S("n15"), "squelch", .4, d=1.2); add(S("n16"), "hit", .6)
    add(S("n17"), "gasp", .6); add(S("n18"), "squelch", .4, d=1.2); add(S("n19"), "warn", .35)
    add(S("n20"), "creak", .4); add(S("n22"), "hit", .6); add(S("n22", .05), "drone", .35, d=D("n22"), f=50)
    add(S("n23"), "steps", .45, d=D("n23")); add(S("n24"), "warn", .25); add(S("n25"), "splash_step", .5); add(S("n26"), "warn", .25)
    add(S("n28", .9), "clink", .7); add(S("n28", 1.0), "hit", .5); add(S("n30"), "clink", .5); add(S("n31"), "heart", .35, d=D("n31"))
    add(S("n32"), "engine", .35, d=D("n32", "n33")); add(S("n33"), "steps", .5, d=D("n33")); add(S("n34"), "engine", .3, d=D("n34"))
    add(S("n35"), "drone", .4, d=D("n35", "n36"), f=58); add(S("n36"), "hit", .5); add(S("n37"), "hum", .3, d=D("n37", "n39"))
    add(S("n39"), "gasp", .35); add(S("n40"), "heart", .45, d=D("n40")); add(S("n42"), "hit", .6); add(S("n42", .05), "drone", .45, d=D("n42"), f=45)
    add(S("n44"), "warn", .4); add(S("n45"), "laugh", .4, d=D("n45")); add(S("n46"), "whoosh", .5); add(S("n47"), "creak", .5)
    add(S("n48"), "gasp", .6); add(S("n48b"), "creak", .4); add(S("n49"), "boom", .6, d=1.6); add(S("n49"), "rain", .5, d=D("n49", "n50"))
    add(S("n51"), "crowd", .3, d=max(1.2, D("n51"))); add(S("n52"), "engine", .45, d=D("n52"))
    add(S("n53", .4), "boom", .7, d=1.8); add(S("n53", .45), "hit", .5); add(S("n53", .6), "siren", .2, d=1.4)
    add(S("n54"), "drone", .3, d=D("n54", "n55"), f=62); add(S("n54b"), "hit", .5); add(S("n55"), "water", .4, d=D("n55"))
    add(S("n56"), "wink", .7); add(S("n57"), "whoosh", .4); add(S("n58"), "squelch", .4, d=1.4); add(S("n58", .1), "drone", .35, d=D("n58"), f=48)
    add(S("n59"), "hit", .4)
    return C
def build(END):
    tr = np.zeros(int((END + 4) * SR), np.float32)
    for t, n, g, k in cues():
        if t >= END: continue
        x = steps(**k) if n == "steps" else LIB[n](**k)
        i = int(t * SR); x = x[:len(tr) - i]; tr[i:i + len(x)] += (x * g).astype(np.float32)
    return tr[:int(END * SR)]
if __name__ == "__main__":
    END = VC.CUTS[-1] / 30; a = build(END); print("ok", round(END, 2), float(np.max(np.abs(a))))
