"""Effets sonores + musique originale de la vidéo 3 « Le bus des compliments »."""
import numpy as np
import sfx3 as X3
from sfx3 import *
import v3cuts as VC

def S(n, off=0.0): return VC.CUTS[VC.IDX[n]] / 30 + off
def D(n, m=None):
    i = VC.IDX[n]; j = i + 1 if m is None else VC.IDX[m] + 1; return (VC.CUTS[j] - VC.CUTS[i]) / 30

def bip():                       # bip vert : deux notes montantes, propres
    return mix((X3._S.ding(f=1318, d=.35), 0, .8), (X3._S.ding(f=1760, d=.6), .11, .9))
def buzz(d=1.4):                 # sirène rouge : alternance deux tons + grésillement
    t = t_(d); f = np.where((t * 4).astype(int) % 2 == 0, 880, 660); x = np.sign(np.sin(2 * np.pi * np.cumsum(f) / SR)) * .5
    return norm(lp(x, 4000) * env(len(t), .01, .15), .7)
def rain(d=3.0):
    n = int(d * SR); x = bp(np.random.default_rng(5).standard_normal(n), 800, 9000) * .5
    drops = np.zeros(n); r = np.random.default_rng(6)
    for i in r.integers(0, n - 2000, int(d * 40)): drops[i:i + 400] += np.exp(-np.arange(400) / 60) * r.uniform(.2, .6)
    return norm((x + hp(drops, 1500)) * env(n, .3, .4), .5)
def door_pneu():                 # porte de bus pneumatique
    n = int(.7 * SR); x = hp(np.random.default_rng(8).standard_normal(n), 2000) * np.exp(-np.arange(n) / (.18 * SR))
    return mix((norm(x, .6), 0, 1), (X3._S.hit(), .45, .5))
def laugh(d=1.6):
    t = t_(d); f0 = 280 + 40 * np.sin(2 * np.pi * 1.5 * t); ph = 2 * np.pi * np.cumsum(f0) / SR
    am = (np.sin(2 * np.pi * 5.5 * t) > 0).astype(float) * np.exp(-t / d * 1.2)
    x = (np.sin(ph) + .5 * np.sin(2 * ph) + .25 * np.sin(3 * ph)) * lp(am, 40)
    return norm(bp(x + .15 * np.random.default_rng(9).standard_normal(len(t)) * am, 200, 4000), .6)
def splash_step(): return norm(bp(np.random.default_rng(10).standard_normal(int(.25 * SR)), 400, 5000) * env(int(.25 * SR), .005, d=.06), .5)
def paper(): return norm(bp(np.random.default_rng(11).standard_normal(int(.5 * SR)), 1500, 7000) * env(int(.5 * SR), .02, d=.12) * (1 + np.sin(np.arange(int(.5 * SR)) / 300)), .45)
LIB.update(bip=bip, buzz=buzz, rain=rain, doorp=door_pneu, laugh=laugh, splash_step=splash_step, paper=paper)

def cues():
    C = []; add = lambda t, nm, g=1.0, **k: C.append((t, nm, g, k))
    add(0, "whoosh", .8, d=1.2, lo=150, hi=2500); add(0, "birds", .6, d=D("v0")); add(S("v0", .3), "engine", .5, d=D("v0", "v1"), f=42)
    add(S("v1", D("v1") * .35), "doorp", .9); C.append((S("v1"), "steps", .5, dict(d=D("v1"), every=.45)))
    add(S("v2", D("v2") * .5), "pop", .5); add(S("v3", .15), "bip", 1.0); add(S("v3", .2), "sparkle", .4, d=.8)
    add(S("v4", .3), "buzz", 1.0, d=D("v4") - .3); add(S("v5"), "whoosh", .7, d=.5); add(S("v5", D("v5") * .78), "hit", .9)
    add(S("v6"), "birds", .5, d=D("v6")); add(S("v7", D("v7") * .5), "pop", .4); add(S("v8"), "hit", .5); add(S("v8", .2), "warn", .4)
    add(S("v9"), "rain", .9, d=D("v9", "v10")); C.append((S("v9"), "steps", .45, dict(d=D("v9", "v10"), every=.5)))
    for k in range(5): add(S("v10", .4 + k * .7), "splash_step", .8)
    add(S("v10", D("v10") * .3), "engine", .7, d=D("v10") * .7, f=40)
    add(S("v11", D("v11") * .2), "doorp", .7); C.append((S("v11"), "steps", .5, dict(d=D("v11") * .8, every=.4)))
    add(S("v12", .1), "bip", 1.0); add(S("v12", .3), "bip", .8); add(S("v12", .5), "bip", .6); add(S("v13"), "sparkle", .6, d=1.2)
    add(S("v14"), "ding", .8, f=988, d=1.8); add(S("v14", .1), "sparkle", .7, d=1.4); add(S("v15"), "cheer", .8, d=D("v15"))
    add(S("v16"), "rain", 1.0, d=D("v16", "v17")); add(S("v16", D("v16") * .6), "engine", .6, d=D("v16") * .4, f=40)
    add(S("v17"), "heart", .8, d=D("v17", "v18")); add(S("v18", D("v18") * .9), "drone", .3, d=D("v19"), f=70)
    add(S("v20", .1), "bip", 1.1); add(S("v21"), "laugh", .9, d=D("v21")); add(S("v22"), "sparkle", .7, d=1.4); add(S("v22", .3), "pop", .6)
    add(S("v23"), "drone", .6, d=D("v23", "v24"), f=55); add(S("v23", .4), "creak", .7, d=1.2); C.append((S("v24"), "steps", .4, dict(d=D("v24"), every=.55, room=.4)))
    add(S("v25", D("v25") * .4), "paper", .9); add(S("v26"), "hit", .6); add(S("v26", .2), "paper", .6); add(S("v26", .1), "warn", .3)
    add(S("v27"), "gasp", .8); add(S("v27"), "hit", .8); add(S("v28"), "whoosh", .5, d=.4); add(S("v28", .3), "tick", .7); add(S("v29", .4), "bip", .7)
    add(S("v30"), "crowd", .7, d=D("v30", "v34")); add(S("v31", D("v31") * .6), "feedback", .6, d=.8)
    add(S("v33"), "drone", .5, d=D("v33", "v34"), f=60); add(S("v34"), "heart", .7, d=D("v34"))
    add(S("v35"), "buzz", 1.2, d=D("v35", "v36")); add(S("v35"), "hit", 1.0); add(S("v35", .1), "boom", .7, d=1.6)
    add(S("v36"), "gasp", 1.0, d=1.6); add(S("v36", .3), "crowd", .6, d=D("v36"))
    add(S("v37", D("v37") * .45), "hit", .9); add(S("v37", D("v37") * .45), "off", .8)
    add(S("v38"), "rain", 1.0, d=D("v38")); C.append((S("v38"), "steps", .5, dict(d=D("v38"), every=.55)))
    add(S("v39"), "engine", .4, d=D("v39"), f=40); add(S("v39", .2), "sparkle", .5, d=1.0)
    add(S("v40"), "doorp", .8); C.append((S("v40", .4), "steps", .45, dict(d=D("v40") - .4, every=.45)))
    add(S("v41", .3), "wink", .7); add(S("v42", .1), "bip", 1.1); add(S("v42", .2), "sparkle", .8, d=1.6, n=26)
    add(S("v43"), "ding", .6, f=1318, d=2.0)
    return C

def build(END):
    tr = np.zeros(int((END + 4) * SR), np.float32)
    for t, n, g, k in cues():
        if t >= END: continue
        x = steps(**k) if n == "steps" else LIB[n](**k)
        i = int(t * SR); x = x[:len(tr) - i]; tr[i:i + len(x)] += (x * g).astype(np.float32)
    return tr[:int(END * SR)]

def music_v3(END):
    return X3.music(END, bpm=118, stops=((S("v19"), S("v20") + .3), (S("v35"), S("v36") + 1.0)),
                    dark=(S("v23"), S("v35")), bright=(S("v38"), END + 1))

if __name__ == "__main__":
    import soundfile as sf
    END = VC.CUTS[-1] / 30; a = build(END); b = music_v3(END)
    sf.write(R + "/v3/sfx_test.wav", a, SR); sf.write(R + "/v3/music_test.wav", b, SR); print("ok", round(END, 2), float(np.max(np.abs(a))))
