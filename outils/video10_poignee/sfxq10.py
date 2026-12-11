"""Effets sonores du La poignée rouge (q10), calés sur le découpage q10cuts."""
import numpy as np
import q10cuts as VC
from sfxv3 import LIB, SR, steps
def S(n, off=0.0): return VC.CUTS[VC.IDX[n]] / 30 + off
def D(n, m=None):
    i = VC.IDX[n]; j = i + 1 if m is None else VC.IDX[m] + 1; return (VC.CUTS[j] - VC.CUTS[i]) / 30
def cues():
    C = []; add = lambda t, nm, g=1.0, **k: C.append((t, nm, g, k))
    add(S("q0"), "whoosh", .5); add(S("q1"), "steps", .3, d=D("q1")); add(S("q2"), "creak", .45); add(S("q2", .3), "ding", .3, f=1046, d=.6)
    add(S("q3"), "hit", .45); add(S("q3", .1), "creak", .35); add(S("q4"), "rise", .4, d=D("q4")); add(S("q4", D("q4") * .6), "hit", .5)
    add(S("q5"), "crowd", .25, d=D("q5")); add(S("q5b"), "sparkle", .35, d=.9); add(S("q6"), "pop", .4); add(S("q6", .2), "laugh", .25, d=D("q6"))
    add(S("q7"), "pop", .4); add(S("q8"), "ding", .35, f=880, d=.6); add(S("q9"), "clocktick", .3, d=D("q9")); add(S("q10"), "paper", .55)
    add(S("q11"), "birds", .3, d=D("q11")); add(S("q12"), "hit", .55); add(S("q12", .05), "drone", .3, d=D("q12", "q13"), f=55); add(S("q13"), "gasp", .5)
    add(S("q14"), "creak", .5); add(S("q14", .4), "creak", .4); add(S("q15"), "hit", .45); add(S("q16"), "hit", .5); add(S("q16", .25), "hit", .5); add(S("q16", .5), "hit", .5)
    add(S("q17"), "drone", .3, d=D("q17"), f=50); add(S("q18"), "hit", .5)
    add(S("q19"), "whoosh", .45); add(S("q20"), "steps", .45, d=D("q20")); add(S("q20", .1), "bell", .3); add(S("q21"), "hit", .45); add(S("q22"), "heart", .4, d=D("q22"))
    add(S("q23"), "crowd", .2, d=D("q23", "q25")); add(S("q24"), "hit", .35); add(S("q25"), "laugh", .3, d=D("q25"))
    add(S("q26"), "drone", .3, d=D("q26"), f=48); add(S("q27"), "rise", .35, d=D("q27")); add(S("q28"), "heart", .3, d=D("q28", "q28b"))
    add(S("q29"), "birds", .2, d=D("q29")); add(S("q30"), "hit", .45); add(S("q31"), "paper", .6)
    add(S("q32"), "whoosh", .45); add(S("q33"), "paper", .5); add(S("q34"), "sparkle", .4, d=.9)
    add(S("q35"), "whoosh", .4); add(S("q36"), "clink", .6); add(S("q36", .15), "clink", .5); add(S("q37"), "gasp", .45); add(S("q38"), "pop", .45); add(S("q39"), "hit", .4)
    add(S("q40"), "creak", .5); add(S("q41"), "sparkle", .35, d=.8); add(S("q42"), "creak", .4); add(S("q43"), "creak", .45)
    add(S("q44"), "whoosh", .45); add(S("q45"), "creak", .55); add(S("q45", .2), "rise", .45, d=1.2); add(S("q46"), "sparkle", .45, d=1.0); add(S("q47"), "ding", .4, f=1318, d=.8)
    add(S("q48"), "heart", .45, d=D("q48", "q49")); add(S("q50"), "pop", .4); add(S("q51"), "ding", .35, f=1046, d=.6)
    add(S("q52"), "clocktick", .3, d=D("q52")); add(S("q53"), "sparkle", .45, d=1.0); add(S("q54"), "sparkle", .4, d=.8)
    add(S("q55"), "steps", .4, d=D("q55")); add(S("q56"), "hit", .55); add(S("q56", .05), "drone", .35, d=D("q56", "q57"), f=48)
    add(S("q58"), "rise", .35, d=D("q58")); add(S("q59"), "creak", .35); add(S("q60"), "creak", .45); add(S("q61"), "steps", .35, d=D("q61"))
    add(S("q62"), "birds", .25, d=D("q62")); add(S("q62", .3), "clink", .4); add(S("q63"), "laugh", .3, d=D("q63")); add(S("q65"), "rise", .45, d=D("q65")); add(S("q66"), "boom", .45, d=1.4); add(S("q66", .1), "gasp", .5)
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
