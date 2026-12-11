"""Effets sonores du Transparents (p9), calés sur le découpage p9cuts."""
import numpy as np
import p9cuts as VC
from sfxv3 import LIB, SR, steps
def S(n, off=0.0): return VC.CUTS[VC.IDX[n]] / 30 + off
def D(n, m=None):
    i = VC.IDX[n]; j = i + 1 if m is None else VC.IDX[m] + 1; return (VC.CUTS[j] - VC.CUTS[i]) / 30
def cues():
    C = []; add = lambda t, nm, g=1.0, **k: C.append((t, nm, g, k))
    add(S("p0"), "whoosh", .5); add(S("p1"), "drone", .25, d=D("p1", "p3"), f=60); add(S("p2"), "sparkle", .35, d=.9); add(S("p3"), "rise", .35, d=1.2)
    add(S("p4"), "crowd", .25, d=max(1.2, D("p4", "p5"))); add(S("p5"), "ding", .3, f=1046, d=.6); add(S("p6"), "sparkle", .3, d=.8)
    add(S("p7"), "pop", .4); add(S("p9"), "birds", .3, d=D("p9", "p10")); add(S("p10"), "hit", .45); add(S("p10", .05), "drone", .3, d=D("p10"), f=55)
    add(S("p11"), "steps", .5, d=D("p11")); add(S("p12"), "laugh", .25, d=D("p12")); add(S("p13"), "heart", .4, d=D("p13"))
    add(S("p14"), "bell", .3); add(S("p15"), "paper", .5); add(S("p16"), "hit", .5); add(S("p17"), "heart", .35, d=D("p17"))
    add(S("p18"), "gong", .3, d=1.6); add(S("p19"), "whoosh", .4); add(S("p19", .1), "gasp", .4); add(S("p20"), "steps", .45, d=D("p20"))
    add(S("p21"), "steps", .35, d=D("p21")); add(S("p23"), "drone", .3, d=D("p23"), f=50)
    add(S("p24"), "bell", .3); add(S("p25"), "clink", .6); add(S("p25", .3), "clink", .5); add(S("p26"), "hit", .35)
    add(S("p27"), "whoosh", .35); add(S("p29"), "sparkle", .35, d=.8); add(S("p30"), "drone", .3, d=D("p30", "p31"), f=62); add(S("p31"), "pop", .35)
    add(S("p32"), "creak", .45); add(S("p33"), "clocktick", .4, d=D("p33"))
    add(S("p34"), "steps", .45, d=D("p34")); add(S("p35"), "creak", .3); add(S("p36"), "paper", .6); add(S("p37"), "hit", .6); add(S("p37", .05), "gasp", .5)
    add(S("p38"), "paper", .5); add(S("p39"), "paper", .5); add(S("p40"), "paper", .5); add(S("p41"), "heart", .35, d=D("p41"))
    add(S("p42"), "birds", .3, d=D("p42")); add(S("p43"), "ding", .35, f=880, d=.8); add(S("p44"), "hum", .25, d=D("p44"))
    add(S("p45"), "hit", .45); add(S("p47"), "sparkle", .3, d=.8); add(S("p48"), "heart", .35, d=D("p48"))
    add(S("p49"), "heart", .45, d=D("p49", "p50")); add(S("p51"), "rise", .5, d=D("p51")); add(S("p51", .2), "sparkle", .5, d=1.2)
    add(S("p52"), "sparkle", .5, d=1.0); add(S("p53"), "ding", .4, f=1318, d=.8); add(S("p54"), "sparkle", .45, d=1.0)
    add(S("p55"), "steps", .45, d=D("p55")); add(S("p56"), "laugh", .35, d=D("p56")); add(S("p56", .2), "clink", .4)
    add(S("p57"), "drone", .35, d=D("p57"), f=48); add(S("p58"), "hit", .6); add(S("p59"), "boom", .45, d=1.4); add(S("p60"), "gasp", .5)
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
