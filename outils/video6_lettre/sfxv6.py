"""Effets sonores + musique originale de la vidéo 6 « La lettre de mes 80 ans »."""
import numpy as np
import sfx3 as X3
from sfxv3 import *
import v6cuts as VC

_heart0 = LIB["heart"]
import math as _m
LIB["heart"] = lambda d=1.2: _heart0(.8 * _m.ceil(d / .8) + .45)[:int(d * SR)]

def S(n, off=0.0): return VC.CUTS[VC.IDX[n]] / 30 + off
def D(n, m=None):
    i = VC.IDX[n]; j = i + 1 if m is None else VC.IDX[m] + 1; return (VC.CUTS[j] - VC.CUTS[i]) / 30

def ring3(t, add, g=.7):          # la sonnette du vélo : trois coups
    for k in range(3): add(t + k * .32, "ding", g, f=1760, d=.25)

def cues():
    C = []; add = lambda t, nm, g=1.0, **k: C.append((t, nm, g, k))
    st = lambda t, g, **k: C.append((t, "steps", g, k))
    # 0 la règle : une lettre de toi à 80 ans
    add(0, "whoosh", .8, d=1.2, lo=150, hi=2500); add(0, "birds", .35, d=D("g0")); add(0, "drone", .3, d=D("g0", "g1"), f=62)
    add(S("g1"), "paper", .8); add(S("g1", .2), "sparkle", .45, d=.9); add(S("g2"), "scratch", .5); add(S("g2", .6), "scratch", .4)
    # 1 le facteur, trois coups de sonnette, la famille
    add(S("g3"), "birds", .3, d=D("g3", "g4")); st(S("g3"), .3, d=D("g3"), every=.3)
    ring3(S("g4", .05), add, .8); add(S("g5"), "paper", .7); add(S("g5", .2), "hum", .25, d=D("g5"))
    # 2 la lettre d'Inès
    add(S("g6"), "paper", .9); add(S("g7"), "paper", .5); add(S("g7", .2), "sparkle", .35, d=.8); add(S("g8"), "paper", .5)
    # 3 elle pleure de joie
    add(S("g9"), "rise", .5, d=D("g9")); add(S("g9", D("g9") * .5), "sparkle", .5, d=1.0)
    add(S("g10"), "cheer", .6, d=D("g10")); add(S("g10"), "laugh", .5, d=1.4)
    # 4 Sam, 12 ans, la sonnette, il détourne les yeux
    add(S("g11"), "pop", .7); add(S("g11", .1), "sparkle", .5, d=.8); ring3(S("g12"), add, .7)
    add(S("g12", D("g12") * .55), "drone", .4, d=D("g12") * .45, f=58)
    # 5 la feuille blanche
    add(S("g13"), "paper", 1.0); add(S("g13", .3), "heart", .6, d=D("g13", "g14")); add(S("g14"), "off", .6); add(S("g14", .1), "drone", .5, d=D("g14"), f=50)
    # 6 la tasse, le père part
    add(S("g15", D("g15") * .5), "clink", 1.0); add(S("g15", D("g15") * .5 + .03), "hit", .7); add(S("g15", D("g15") * .5 + .02), "splash", .4)
    st(S("g16"), .6, d=D("g16"), every=.45, heavy=1.2); add(S("g16", D("g16") * .85), "creak", .5, d=.6)
    # 7 la règle : tu n'arriveras jamais à 80 ans
    add(S("g17"), "drone", .6, d=D("g17", "g18"), f=46); add(S("g17", .2), "clocktick", .5, d=D("g17"), every=.5); add(S("g18"), "heart", .7, d=D("g18"))
    # 8 Inès sur le lit
    add(S("g19"), "hum", .25, d=D("g19")); add(S("g19", .6), "paper", .5)
    # 9 la nuit, la lampe
    add(S("g20"), "clocktick", .45, d=D("g20"), every=.6); add(S("g21"), "lever", .5); add(S("g21", .1), "hum", .35, d=D("g21"))
    # 10 l'encre au citron apparaît, souvenir de grand-père
    add(S("g22"), "rise", .8, d=D("g22")); add(S("g22", .3), "sparkle", .6, d=D("g22") * .8, n=18)
    add(S("g23"), "whoosh", .5, d=.6, lo=300, hi=3000); add(S("g23", .2), "laugh", .5, d=1.4); add(S("g23"), "birds", .3, d=D("g23"))
    # 11 la phrase
    add(S("g24"), "gong", .9, d=2.6, f=98); add(S("g24", .1), "heart", .6, d=D("g24"))
    # 12 la signature de grand-père, mort il y a 5 ans
    add(S("g25"), "hit", .7); add(S("g25", .05), "gasp", .6); add(S("g26"), "drone", .6, d=D("g26"), f=44); add(S("g26", .2), "wink", .3)
    # 13 la poste
    add(S("g27"), "bell", .6); st(S("g27"), .5, d=D("g27"), every=.4); add(S("g28"), "paper", .6)
    # 14 la postière, le rideau, les archives
    add(S("g29", D("g29") * .4), "warn", .4); add(S("g30", D("g30") * .15), "scratch", .5)
    add(S("g30", D("g30") * .15), "creak", .7, d=D("g30") * .6); add(S("g30", D("g30") * .8), "boom", .8, d=1.2, f=55)
    add(S("g31"), "drone", .5, d=D("g31"), f=50); add(S("g31", .3), "heart", .6, d=D("g31") * .8)
    # 15 le 13 juin, la sortie en bus
    add(S("g32"), "hit", .6); add(S("g32", .05), "clocktick", .5, d=D("g32"), every=.5)
    add(S("g33"), "engine", .6, d=D("g33")); add(S("g33", .2), "crowd", .4, d=D("g33"))
    # 16 la maîtresse rit, puis s'arrête
    add(S("g34"), "paper", .7); add(S("g35"), "laugh", .8, d=1.4); add(S("g36", D("g36") * .55), "off", .6)
    # 17 elle l'a reçue il y a trente ans, elle n'est pas montée
    add(S("g37"), "gasp", .8); add(S("g37"), "hit", .6); add(S("g38"), "drone", .5, d=D("g38", "g39"), f=48); add(S("g38", .2), "paper", .6)
    add(S("g39"), "engine", .5, d=D("g39")); add(S("g39", D("g39") * .3), "doorp", .5)
    return C

def build(END):
    tr = np.zeros(int((END + 4) * SR), np.float32)
    for t, n, g, k in cues():
        if t >= END: continue
        x = steps(**k) if n == "steps" else LIB[n](**k)
        i = int(t * SR); x = x[:len(tr) - i]; tr[i:i + len(x)] += (x * g).astype(np.float32)
    return tr[:int(END * SR)]

def music_v6(END):
    return X3.music(END, bpm=92, stops=((S("g14"), S("g14") + 1.0), (S("g24"), S("g24") + 1.2), (S("g37"), S("g37") + .8), (END - .7, END + 1)),
                    dark=(S("g13"), S("g21")), bright=(S("g22"), S("g23") + D("g23")))

if __name__ == "__main__":
    import soundfile as sf
    END = VC.CUTS[-1] / 30; a = build(END); b = music_v6(END)
    sf.write(R + "/v6/sfx_test.wav", a, SR); sf.write(R + "/v6/music_test.wav", b, SR); print("ok", round(END, 2), float(np.max(np.abs(a))))
