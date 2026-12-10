"""Effets sonores + musique originale de la vidéo 4 « La 25e heure »."""
import numpy as np
import sfx3 as X3
from sfxv3 import *          # rain, bip, laugh, splash_step, paper... + LIB
import v4cuts as VC

_heart0 = LIB["heart"]
LIB["heart"] = lambda d=1.2: _heart0(d + 1.0)[:int(d * SR)]   # évite un débordement en fin de battement

def S(n, off=0.0): return VC.CUTS[VC.IDX[n]] / 30 + off
def D(n, m=None):
    i = VC.IDX[n]; j = i + 1 if m is None else VC.IDX[m] + 1; return (VC.CUTS[j] - VC.CUTS[i]) / 30

def cues():
    C = []; add = lambda t, nm, g=1.0, **k: C.append((t, nm, g, k))
    st = lambda t, g, **k: C.append((t, "steps", g, k))
    # 0-1 la ville, minuit, la 25e heure
    add(0, "whoosh", .8, d=1.2, lo=150, hi=2500); add(0, "drone", .4, d=D("w0", "w1"), f=55); add(0, "clocktick", .6, d=D("w0"), every=.5)
    add(S("w1"), "gong", 1.0, d=3.0, f=98); add(S("w1", .2), "sparkle", .5, d=1.0)
    # 2-5 tout s'arrête
    add(S("w2"), "off", 1.0); add(S("w2"), "hit", .7); add(S("w2", .1), "drone", .5, d=D("w2", "w5"), f=62)
    add(S("w3", .1), "sparkle", .4, d=.8); add(S("w4"), "hum", .3, d=D("w4")); add(S("w5"), "heart", .6, d=D("w5"))
    # 6-8 Nina
    add(S("w6"), "pop", .6); add(S("w6", .1), "sparkle", .5, d=.8); add(S("w7"), "ding", .7, f=1318, d=1.4)
    add(S("w7", .1), "clocktick", .5, d=D("w7"), every=.5); add(S("w8"), "drone", .4, d=D("w8"), f=70)
    # 9-11 les bêtises
    add(S("w9"), "paper", .8); add(S("w9", .3), "scratch", .5); add(S("w10"), "pop", .7); add(S("w10", .3), "laugh", .5, d=1.0)
    add(S("w11"), "sparkle", .6, d=D("w11"), n=22); st(S("w11"), .4, d=D("w11"), every=.42)
    # 12-14 aider
    add(S("w12"), "water", .7, d=D("w12") * .62); add(S("w12", D("w12") * .62), "tick", .9); add(S("w13", .1), "creak", .6, d=.8)
    add(S("w13", D("w13") * .7), "hit", .5); st(S("w14"), .4, d=D("w14"), every=.42); add(S("w14", .2), "sparkle", .5, d=1.0)
    # 15-16 des pas
    add(S("w15"), "drone", .6, d=D("w15", "w19"), f=52); st(S("w15", .2), .9, d=D("w15") - .2, every=.62, heavy=1.4)
    add(S("w15", D("w15") * .45), "gasp", .8); st(S("w16"), 1.0, d=D("w16"), every=.62, heavy=1.6)
    # 17-19 la fontaine, l'homme gris
    add(S("w17"), "heart", .8, d=D("w17")); st(S("w18"), .7, d=D("w18"), every=.62, heavy=1.4); add(S("w19"), "hit", .7); add(S("w19", .1), "warn", .4)
    # 20-22 dans les maisons
    add(S("w20", D("w20") * .7), "creak", .8, d=1.0); st(S("w20"), .6, d=D("w20"), every=.62, heavy=1.4)
    add(S("w21"), "drone", .6, d=D("w21", "w22"), f=48); add(S("w21", .3), "sand", .9, d=D("w21") - .3)
    add(S("w22"), "creak", .6, d=.8); st(S("w22"), .6, d=D("w22"), every=.62, heavy=1.4)
    # 23 abonne-toi
    add(S("w23"), "whoosh", .6, d=.5); add(S("w23", .2), "pop", .8); add(S("w23", .5), "ding", .6, f=988, d=1.2)
    # 24-26 l'horloge, la valise
    st(S("w24"), .6, d=D("w24"), every=.62, heavy=1.4); add(S("w24"), "clocktick", .6, d=D("w24", "w26"), every=.5)
    add(S("w25"), "creak", .9, d=1.0); add(S("w25", .4), "clink", .7); add(S("w26"), "sparkle", .6, d=D("w26"), n=20)
    # 27-29 les prénoms
    for n in ("w27", "w28", "w29"): add(S(n), "hit", .6); add(S(n, .05), "clink", .6)
    add(S("w29"), "heart", .8, d=D("w29")); add(S("w29"), "drone", .5, d=D("w29"), f=58)
    # 30-31 il vole le temps
    add(S("w30"), "sand", 1.0, d=D("w30", "w31")); add(S("w31"), "gong", .6, d=3.0, f=73); add(S("w31"), "clocktick", .9, d=D("w31"), every=.25, loud=1.4)
    # 32-33 la 25e heure, c'est lui
    add(S("w32"), "rise", .6, d=D("w32")); add(S("w33"), "gong", .9, d=3.0, f=98); add(S("w33"), "clocktick", .5, d=D("w33"), every=.5)
    # 34-35 face à face
    st(S("w34"), .5, d=D("w34"), every=.4); add(S("w35"), "hit", .8); add(S("w35"), "drone", .6, d=D("w35", "w39"), f=50)
    # 36-37 le sablier vide
    add(S("w36"), "clink", .8); add(S("w36", .1), "sparkle", .6, d=1.2); add(S("w37"), "gasp", 1.0, d=1.4); add(S("w37"), "hit", .9)
    # 38-39 « il faut la rembourser »
    add(S("w38"), "boom", .6, d=2.0, f=44); add(S("w39"), "heart", 1.0, d=D("w39")); add(S("w39", D("w39") * .8), "hit", .8)
    # 40-42 une heure : la ville repart
    add(S("w40"), "gong", 1.0, d=3.0, f=98); add(S("w40"), "rain", .9, d=D("w40", "w41")); add(S("w40", .3), "engine", .6, d=D("w40") - .3, f=40)
    add(S("w41"), "whoosh", .5, d=.6); add(S("w42"), "drone", .5, d=D("w42"), f=58); add(S("w42", .3), "sparkle", .4, d=.8)
    # 43-44 ce soir, minuit moins une
    add(S("w43"), "clocktick", 1.1, d=D("w43", "w44") - .6, every=.5, loud=1.5); add(S("w44"), "heart", 1.0, d=D("w44"))
    add(S("w44", D("w44") - .6), "boom", .9, d=2.0, f=40)
    return C

def build(END):
    tr = np.zeros(int((END + 4) * SR), np.float32)
    for t, n, g, k in cues():
        if t >= END: continue
        x = steps(**k) if n == "steps" else LIB[n](**k)
        i = int(t * SR); x = x[:len(tr) - i]; tr[i:i + len(x)] += (x * g).astype(np.float32)
    return tr[:int(END * SR)]

def music_v4(END):
    return X3.music(END, bpm=96, stops=((S("w2"), S("w3")), (S("w37"), S("w38") + .4), (S("w44", D("w44") - .6), END + 1)),
                    dark=(S("w15"), END + 1), bright=(S("w9"), S("w15")))

if __name__ == "__main__":
    import soundfile as sf
    END = VC.CUTS[-1] / 30; a = build(END); b = music_v4(END)
    sf.write(R + "/v4/sfx_test.wav", a, SR); sf.write(R + "/v4/music_test.wav", b, SR); print("ok", round(END, 2), float(np.max(np.abs(a))))
