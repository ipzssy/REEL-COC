"""SFX + procedural music for Baron Pistache (ref3). build(END) -> sfx track; music(END) -> music track (48 kHz mono)."""
import numpy as np, json
from sfx import *            # library: whoosh, pay, tick, ding, sparkle, boom, rise, hit, crowd, pop, drone, steps, ...
import sfx as _S
cuts3 = json.load(open(R + "/ref3/cuts.json"))
rng3 = np.random.default_rng(11)
def S3(i, off=0.0): return cuts3[i] / 30 + off
def D3(i, j=None): j = (i + 1) if j is None else j; return (cuts3[j] - cuts3[i]) / 30

# ---------------------------------------------------------------- new sounds
def engine(d=2.5, f=38, rev=1.0):
    t = t_(d); ph = 2 * np.pi * np.cumsum(f * (1 + .08 * np.sin(2 * np.pi * 3 * t)) * rev) / SR
    x = np.sign(np.sin(ph)) * .4 + np.sin(2 * ph) * .3 + rng3.standard_normal(len(t)) * .08
    return norm(lp(x, 900) * env(len(t), .15, .4), .7)
def scooter(d=2.0): return engine(d, f=95, rev=1.0) * .8
def scratch():
    t = t_(.45); f = np.interp(t, [0, .15, .45], [900, 300, 60]); x = np.sin(2 * np.pi * np.cumsum(f) / SR) + rng3.standard_normal(len(t)) * .5
    return norm(bp(x, 150, 3500) * env(len(t), .002, .08), .8)
def squelch(d=.7):
    t = t_(d); f = np.interp(t, [0, d], [420, 90]); x = np.sin(2 * np.pi * np.cumsum(f) / SR) * (1 + .6 * np.sin(2 * np.pi * 23 * t))
    x += lp(rng3.standard_normal(len(t)), 700) * .6
    return norm(x * env(len(t), .01, d * .5, d=d * .5), .85)
def splash(d=1.2): return mix((norm(hp(rng3.standard_normal(int(d * SR)), 600) * env(int(d * SR), .005, d=.25), .7), 0, 1), (squelch(.8), 0, .8))
def puff(): return norm(bp(rng3.standard_normal(int(.35 * SR)), 300, 2500) * env(int(.35 * SR), .01, d=.08), .6)
def creak(d=1.0):
    t = t_(d); f = 180 + 60 * np.sin(2 * np.pi * 1.3 * t); ph = np.cumsum(f) / SR
    x = (np.sin(2 * np.pi * ph * 1.0) > .95).astype(float) * 1.0
    x = bp(x + rng3.standard_normal(len(t)) * .02, 300, 2400); return norm(x * env(len(t), .05, .3), .6)
def clocktick(d=2.0, every=.5, loud=1.0):
    out = np.zeros(int(d * SR))
    for k in range(int(d / every)):
        s = _S.tick() * (1.0 if k % 2 else .7) * loud; i = int(k * every * SR); out[i:i + len(s)] += s[:len(out) - i]
    return out
def gong(d=3.0, f=110):
    t = t_(d); x = sum(np.sin(2 * np.pi * f * m * t) / (k + 1) * np.exp(-t * (1.2 + k)) for k, m in enumerate([1, 2.4, 3.9, 5.4]))
    return norm(x * env(len(t), .003), .9)
def feedback(d=1.0):
    t = t_(d); return norm(np.sin(2 * np.pi * 2900 * t) * env(len(t), .3, .2) * .5 + np.sin(2 * np.pi * 1450 * t) * .2 * env(len(t), .3, .2), .35)
def gasp(d=1.4): return norm(bp(rng3.standard_normal(int(d * SR)), 500, 3000) * np.linspace(1, .2, int(d * SR)) * env(int(d * SR), .08, .3), .5)
def cheer(d=3.0): return mix((_S.crowd(d), 0, 1), (norm(bp(rng3.standard_normal(int(d * SR)), 1500, 6000) * env(int(d * SR), .3, 1.0), .3), 0, 1))
def chime_wink():
    return mix((_S.ding(f=1760, d=.8), 0, .7), (_S.ding(f=2637, d=1.0), .08, .5))
LIB.update(engine=engine, scooter=scooter, scratch=scratch, squelch=squelch, splash=splash, puff=puff, creak=creak,
           clocktick=clocktick, gong=gong, feedback=feedback, gasp=gasp, cheer=cheer, wink=chime_wink)

def cues():
    C = []; add = lambda t, nm, g=1.0, **k: C.append((t, nm, g, k))
    add(0, "whoosh", .8, d=1.2, lo=150, hi=2500); add(0, "engine", .6, d=D3(0)); add(S3(1), "whoosh", .4, d=.3); add(S3(1, .2), "sparkle", .5, d=.8)
    add(S3(2), "whoosh", .5, d=.5); add(S3(3), "pop", 1.0); add(S3(3, .05), "sparkle", .9, d=1.4, n=30); add(S3(3), "crowd", .5, d=D3(3))
    C.append((S3(4), "steps", .55, dict(d=D3(4), every=.4, heavy=1.2)))
    add(S3(5), "drone", .6, d=D3(5, 8), f=55); add(S3(7), "whoosh", .6, d=.5); add(S3(8), "hit", .9); add(S3(8, .1), "sparkle", .8, d=1.6)
    add(S3(11), "scooter", .7, d=D3(11)); add(S3(12, .4), "bell", .8); add(S3(13), "heart", .9, d=D3(13, 15))
    add(S3(15), "engine", .8, d=D3(15, 17)); add(S3(15), "whoosh", .4, d=.4); add(S3(17, .6), "whoosh", .4, d=.3)
    add(S3(18), "hit", .9); add(S3(18, .05), "ding", .8, f=988, d=1.6)
    add(S3(20), "crowd", .6, d=D3(20, 24)); add(S3(21), "whoosh", .4, d=.35); add(S3(23), "pop", .8)
    add(S3(24), "gong", .8); add(S3(24, .1), "sparkle", .6, d=1.2)
    C.append((S3(25), "steps", .5, dict(d=D3(25), every=.22)))
    add(S3(26), "scratch", 1.0); add(S3(27), "whoosh", .8, d=.5); add(S3(27, D3(27) * .9), "hit", .8)
    add(S3(28, .3), "wink", .5); add(S3(29), "crowd", .5, d=D3(29, 32)); add(S3(30), "pop", .9); add(S3(30, .1), "gasp", .6)
    add(S3(32), "drone", .4, d=D3(32, 34), f=65); add(S3(34), "sparkle", .6, d=1.2)
    add(S3(35), "gong", .8); add(S3(35, .2), "sparkle", .7, d=1.5); add(S3(37), "squelch", .7)
    add(S3(38, .3), "wink", .4); add(S3(39), "hit", .7); add(S3(39, .1), "ding", .6, f=3136, d=.8)
    add(S3(41), "whoosh", .9, d=.4); add(S3(41, .4), "puff", 1.0); add(S3(41, .7), "puff", .9); add(S3(41, 1.0), "puff", .8)
    add(S3(42), "puff", .9); add(S3(42, .3), "sparkle", .4, d=1.0)
    add(S3(43), "whoosh", .7, d=.5); add(S3(43, D3(43) * .55), "splash", 1.0); add(S3(43, D3(43) * .7), "squelch", .8)
    add(S3(44), "gong", .8); add(S3(44), "crowd", .4, d=D3(44)); C.append((S3(44), "steps", .5, dict(d=D3(44), every=.25, room=.4)))
    add(S3(45), "drone", .5, d=D3(45, 49), f=50); add(S3(46), "clocktick", .9, d=D3(46, 49))
    add(S3(49), "creak", .9, d=D3(49) * .8); add(S3(50), "heart", .7, d=D3(50, 53)); add(S3(51), "creak", .8, d=1.2)
    add(S3(53), "rise", .8, d=1.2); add(S3(53, 1.0), "ding", .5, f=659, d=2.0); add(S3(54), "whoosh", .5, d=.7)
    add(S3(55), "hit", 1.0); add(S3(55), "boom", .8, d=2.0); add(S3(55, .2), "warn", .5)
    add(S3(58), "whoosh", .5, d=.4); add(S3(59), "gasp", .7); add(S3(61), "drone", .4, d=D3(61), f=60)
    add(S3(62), "clocktick", 1.0, d=D3(62), every=.33); add(S3(62), "heart", .8, d=D3(62))
    add(S3(64), "creak", 1.0, d=D3(64) * .9); add(S3(65), "hit", .9); add(S3(67), "whoosh", .5, d=.4); add(S3(68), "pop", .6)
    add(S3(69, .2), "sparkle", .5, d=.9); add(S3(72), "feedback", .7, d=.9); add(S3(72, .2), "pop", .5)
    add(S3(74), "gasp", .8, d=1.6); add(S3(74), "crowd", .6, d=D3(74, 76))
    add(S3(76), "hit", 1.0); add(S3(76, .2), "whoosh", .5, d=.6); add(S3(77, D3(77) * .5), "clink", .8)
    add(S3(78), "boom", .8, d=1.5); add(S3(78, .1), "warn", .5); add(S3(78), "engine", .4, d=D3(78, 80))
    add(S3(80), "cheer", 1.0, d=D3(80, 84)); add(S3(80), "sparkle", .9, d=2.0, n=40); add(S3(82), "pop", .7)
    add(S3(84), "scooter", .7, d=D3(84, 86)); add(S3(85, .3), "pop", .5)
    add(S3(86), "whoosh", .6, d=.6); add(S3(86), "sparkle", .9, d=1.8, n=30); add(S3(86), "engine", .5, d=D3(86, 88))
    add(S3(88, D3(88, 90) * .45), "wink", 1.0)
    add(S3(90), "ding", .7, f=1318, d=1.6); add(S3(90, .1), "sparkle", .6, d=1.2)
    add(S3(92), "whoosh", .5, d=.4); add(S3(94), "hit", .9); add(S3(94, .05), "ding", .8, f=988, d=1.8)
    return C

def build(END):
    tr = np.zeros(int((END + 4) * SR), np.float32)
    for t, n, g, k in cues():
        if t >= END: continue
        x = steps(**k) if n == "steps" else LIB[n](**k)
        i = int(t * SR); x = x[:len(tr) - i]; tr[i:i + len(x)] += (x * g).astype(np.float32)
    return tr[:int(END * SR)]

# ---------------------------------------------------------------- original music: playful pizzicato game-show loop
def _pluck(f, d=.28, amp=1.0):
    n = int(d * SR); p = max(2, int(SR / f)); buf = rng3.uniform(-1, 1, p); out = np.zeros(n)
    for i in range(n):                         # Karplus-Strong
        out[i] = buf[i % p]; buf[i % p] = .5 * (buf[i % p] + buf[(i + 1) % p]) * .996
    return out * amp
_PC = {}
def pluck(f, d=.28, amp=1.0):
    k = (round(f, 1), d)
    if k not in _PC: _PC[k] = _pluck(f, d)
    return _PC[k] * amp
def note(m): return 440 * 2 ** ((m - 69) / 12)
def music(END, bpm=124, stops=((28.5, 29.9),), dark=(48.7, 77.0), bright=(81.7, 99.0)):
    beat = 60 / bpm; out = np.zeros(int((END + 2) * SR))
    prog = [(60, [60, 64, 67]), (57, [57, 60, 64]), (53, [53, 57, 60]), (55, [55, 59, 62])]
    mel = [72, 76, 79, 76, 74, 72, 71, 72, 69, 72, 76, 74, 72, 71, 69, 67]
    t = 0.0; k = 0
    while t < END:
        bar = int(t / (4 * beat)) % 4; root, ch = prog[bar]
        minor = dark[0] <= t < dark[1]
        if minor: root, ch = [(57, [57, 60, 64]), (53, [53, 57, 60]), (52, [52, 55, 59]), (57, [57, 60, 64])][bar]
        if not any(a <= t < b for a, b in stops):
            i = int(t * SR); add = lambda x, i=i: out.__setitem__(slice(i, i + len(x)), out[i:i + len(x)] + x[:len(out) - i])
            if k % 2 == 0: add(pluck(note(root - 12), .45, .9))                     # bass on beats
            else: add(pluck(note(ch[(k // 2) % 3]), .25, .45))                    # off-beat chord pluck
            if not minor or k % 4 == 0:
                m = mel[k % 16] - (3 if minor and mel[k % 16] % 12 in (4, 11) else 0)
                add(pluck(note(m), .22, .5 if not minor else .3))
            if bright[0] <= t < bright[1] and k % 2 == 1: add(pluck(note(mel[(k + 5) % 16] + 12), .18, .25))
        t += beat / 2; k += 1
    x = lp(out, 5000); x = norm(x, .6)
    return x[:int(END * SR)].astype(np.float32)

if __name__ == "__main__":
    import soundfile as sf, time
    END = cuts3[96] / 30; t0 = time.time()
    a = build(END); b = music(END); sf.write(R + "/r2bl/asm3_sfx.wav", a, SR); sf.write(R + "/r2bl/asm3_music.wav", b, SR)
    print("ok", round(END, 2), np.max(np.abs(a)), round(time.time() - t0, 1), "s")
