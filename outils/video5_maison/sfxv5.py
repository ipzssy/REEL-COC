"""Effets sonores + musique originale de la vidéo 5 « La maison qui rétrécit »."""
import numpy as np
import sfx3 as X3
from sfxv3 import *
import v5cuts as VC

_heart0 = LIB["heart"]
LIB["heart"] = lambda d=1.2: _heart0(d + 1.0)[:int(d * SR)]

def S(n, off=0.0): return VC.CUTS[VC.IDX[n]] / 30 + off
def D(n, m=None):
    i = VC.IDX[n]; j = i + 1 if m is None else VC.IDX[m] + 1; return (VC.CUTS[j] - VC.CUTS[i]) / 30

def shrink(t, add, g=1.0):        # la maison perd un centimètre : craquement + petit « pouf » descendant
    add(t, "creak", .8 * g, d=.7); add(t + .05, "off", .6 * g); add(t + .3, "puff", .5 * g)

def cues():
    C = []; add = lambda t, nm, g=1.0, **k: C.append((t, nm, g, k))
    st = lambda t, g, **k: C.append((t, "steps", g, k))
    # 0 la ville, la règle, -1 cm
    add(0, "whoosh", .8, d=1.2, lo=150, hi=2500); add(0, "drone", .4, d=D("h0", "h1"), f=60); add(0, "birds", .3, d=D("h0"))
    add(S("h1"), "gong", .8, d=2.5, f=98); add(S("h1", .3), "sparkle", .4, d=.8); shrink(S("h2", .2), add)
    # 1 le boulanger, les enfants et le vase
    add(S("h3"), "bell", .5); shrink(S("h3", D("h3") * .6), add, .8)
    add(S("h4"), "clink", .9); add(S("h4", .05), "hit", .5); shrink(S("h4", D("h4") * .6), add, .8)
    # 2 Léo, la maison minuscule, les mensonges à maman
    add(S("h5"), "pop", .6); add(S("h5"), "hum", .3, d=D("h5", "h8")); add(S("h6", .2), "creak", .5, d=.6)
    add(S("h7"), "heart", .6, d=D("h7")); shrink(S("h8", D("h8") * .5), add)
    # 3 l'école
    add(S("h9"), "crowd", .5, d=D("h9")); add(S("h10"), "laugh", .6, d=1.4); add(S("h10", .3), "paper", .6)
    shrink(S("h11", .2), add, .8)
    # 4 la maison du maire, six étages
    add(S("h12"), "rise", .7, d=D("h12")); add(S("h12", .2), "gong", .7, d=3.0, f=110); add(S("h13"), "sparkle", .5, d=1.2)
    # 5 le serment des élections, la maison ne bouge pas
    add(S("h14"), "crowd", .6, d=D("h14", "h15")); add(S("h14", .3), "feedback", .4, d=.6); add(S("h15"), "cheer", .5, d=D("h15"))
    add(S("h16"), "warn", .5); add(S("h16", .1), "drone", .5, d=D("h16"), f=55)
    # 6 la fenêtre peinte
    st(S("h17"), .5, d=D("h17"), every=.42); add(S("h18"), "sparkle", .5, d=.8); add(S("h19"), "gasp", .9); add(S("h19"), "hit", .6)
    # 7 la façade en carton, la cabane derrière
    add(S("h20"), "scratch", .7); add(S("h20", .3), "paper", .8); add(S("h21"), "creak", .7, d=1.0)
    add(S("h22"), "drone", .6, d=D("h22", "h24"), f=50); add(S("h22", .2), "heart", .7, d=D("h22"))
    # 8 le maire ment depuis 30 ans
    add(S("h23"), "clocktick", .6, d=D("h23", "h24"), every=.5); add(S("h24", D("h24") * .7), "hit", .6)
    # 9 personne ne croit Léo
    add(S("h25"), "crowd", .5, d=D("h25", "h26")); add(S("h26"), "laugh", .8, d=1.4); add(S("h27"), "err", .6)
    add(S("h27", .2), "drone", .4, d=D("h27"), f=52)
    # 10 il dit la vérité à sa mère
    add(S("h28"), "heart", .8, d=D("h28")); add(S("h29"), "rise", .6, d=D("h29")); add(S("h29", .2), "sparkle", .4, d=1.0)
    # 11 seul à l'école
    st(S("h30"), .5, d=D("h30", "h31"), every=.5); add(S("h31"), "hum", .3, d=D("h31", "h32")); add(S("h32", .3), "wink", .4)
    # 12 la maison grandit
    add(S("h33"), "rise", 1.0, d=D("h33", "h35")); add(S("h33", .1), "creak", .8, d=1.0); add(S("h34"), "sparkle", .7, d=D("h34"), n=22)
    add(S("h34", .2), "creak", .6, d=.8); add(S("h35"), "gasp", .8); add(S("h35", .2), "ding", .6, f=1318, d=1.2)
    # 13 les voisins tirent la façade
    add(S("h36"), "crowd", .7, d=D("h36", "h37")); add(S("h36", .4), "creak", .8, d=1.2); st(S("h37"), .7, d=D("h37"), every=.38, heavy=1.4)
    # 14 le carton tombe, la boîte à chaussures
    add(S("h38"), "boom", .9, d=2.0, f=44); add(S("h38", .05), "paper", 1.0); add(S("h38", .1), "puff", .8)
    add(S("h39"), "gasp", .7); add(S("h39", .5), "laugh", .7, d=1.4)
    # 15 il perd les élections contre la mère de Léo
    add(S("h40"), "gong", 1.0, d=3.0, f=98); add(S("h40", .2), "cheer", .9, d=D("h40", "h41")); add(S("h41", .3), "sparkle", .5, d=1.0)
    # 16 des amis, enfin de la place
    add(S("h42"), "laugh", .6, d=1.4); add(S("h42"), "birds", .4, d=D("h42", "h43")); add(S("h43"), "pop", .6); add(S("h43", .2), "sparkle", .5, d=.8)
    # 17 la coupe de cheveux, « oui », -1 cm
    add(S("h44"), "ding", .6, f=988, d=1.2); add(S("h45"), "heart", .7, d=D("h45") * .5)
    shrink(S("h45", D("h45") * .55), add, 1.2); add(S("h45", D("h45") * .55 + .4), "boom", .6, d=1.6, f=40)
    return C

def build(END):
    tr = np.zeros(int((END + 4) * SR), np.float32)
    for t, n, g, k in cues():
        if t >= END: continue
        x = steps(**k) if n == "steps" else LIB[n](**k)
        i = int(t * SR); x = x[:len(tr) - i]; tr[i:i + len(x)] += (x * g).astype(np.float32)
    return tr[:int(END * SR)]

def music_v5(END):
    return X3.music(END, bpm=100, stops=((S("h19"), S("h19") + .8), (S("h38"), S("h38") + 1.0), (S("h45", D("h45") * .55), END + 1)),
                    dark=(S("h19"), S("h28")), bright=(S("h33"), END + 1))

if __name__ == "__main__":
    import soundfile as sf
    END = VC.CUTS[-1] / 30; a = build(END); b = music_v5(END)
    sf.write(R + "/v5/sfx_test.wav", a, SR); sf.write(R + "/v5/music_test.wav", b, SR); print("ok", round(END, 2), float(np.max(np.abs(a))))
