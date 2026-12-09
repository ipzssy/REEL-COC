"""Procedural SFX library + cue sheet for Banque du Temps. build(END) -> float32 mono 48 kHz track."""
import numpy as np, json, os
from scipy import signal
SR = 48000
R = "/tmp/claude-0/s/047975074569/scratchpad"
cuts = json.load(open(R + "/ref2/cuts.json"))
rng = np.random.default_rng(7)

def t_(d): return np.arange(int(d * SR)) / SR
def env(n, a=.005, r=None, d=None):
    e = np.ones(n); na = max(1, int(a * SR)); e[:na] = np.linspace(0, 1, na)
    if d: e *= np.exp(-np.arange(n) / (d * SR))
    if r: nr = min(n, int(r * SR)); e[-nr:] *= np.linspace(1, 0, nr)
    return e
def bp(x, lo, hi, o=4): return signal.sosfilt(signal.butter(o, [lo, hi], "band", fs=SR, output="sos"), x)
def lp(x, f, o=4): return signal.sosfilt(signal.butter(o, f, "low", fs=SR, output="sos"), x)
def hp(x, f, o=4): return signal.sosfilt(signal.butter(o, f, "high", fs=SR, output="sos"), x)
def norm(x, p=.9): m = np.max(np.abs(x)) or 1; return x / m * p
def verb(x, dec=1.2, mix=.3):
    n = int(dec * SR); ir = rng.standard_normal(n) * np.exp(-np.arange(n) / (dec * SR / 5)); ir = lp(ir, 6000)
    w = signal.fftconvolve(x, ir)[:len(x) + n]; w = norm(w, np.max(np.abs(x)) * .8)
    y = np.zeros(len(w)); y[:len(x)] = x; return y * (1 - mix) + w * mix
def sweep(f0, f1, d, shape="sin"):
    f = np.geomspace(f0, f1, int(d * SR)); ph = 2 * np.pi * np.cumsum(f) / SR
    return np.sin(ph) if shape == "sin" else signal.sawtooth(ph, .5)

def mix(*parts):
    """parts: (array, offset_s, gain)"""
    n = max(int(o * SR) + len(a) for a, o, g in parts); y = np.zeros(n)
    for a, o, g in parts: i = int(o * SR); y[i:i + len(a)] += a * g
    return y

def whoosh(d=.5, lo=250, hi=3500):
    n = int(d * SR); x = rng.standard_normal(n + 2048)
    f, tt, Z = signal.stft(x, SR, nperseg=1024)
    u = np.clip(tt / d, 0, 1); fc = lo * (hi / lo) ** (np.sin(u * np.pi) * .9 + .05)
    M = np.exp(-(np.log((f[:, None] + 1) / fc[None, :])) ** 2 / (2 * .45 ** 2))
    _, y = signal.istft(Z * M, SR, nperseg=1024); y = y[:n]
    return norm(y * np.sin(np.linspace(0, np.pi, n)) ** 1.5, .7)
def beep_pay():
    a = np.sin(2 * np.pi * 1568 * t_(.075)) * env(int(.075 * SR), .003, .01); b = np.sin(2 * np.pi * 2093 * t_(.14)) * env(int(.14 * SR), .003, .06)
    x = np.concatenate([a, np.zeros(int(.02 * SR)), b]); x += .25 * np.sin(2 * np.pi * 2 * 1568 * np.arange(len(x)) / SR) * (np.abs(x) > 0)
    return norm(verb(x, .4, .15), .55)
def beep_err():
    x = np.concatenate([signal.square(2 * np.pi * 330 * t_(.12)) * env(int(.12 * SR), .003, .02), np.zeros(int(.05 * SR)),
                        signal.square(2 * np.pi * 262 * t_(.2)) * env(int(.2 * SR), .003, .05)])
    return norm(lp(x, 2500), .4)
def tick():
    n = int(.05 * SR); x = (np.sin(2 * np.pi * 2600 * t_(.05)) + .6 * rng.standard_normal(n)) * env(n, .0005, d=.006)
    return norm(hp(x, 800), .45)
def ding(f=1318, d=1.6):
    t = t_(d); x = sum(a * np.sin(2 * np.pi * f * k * t) * np.exp(-t * (2.2 + k * 1.3)) for k, a in ((1, 1), (2.76, .45), (5.4, .25), (8.9, .12)))
    return norm(verb(x * env(len(t), .002), 1.2, .25), .5)
def sparkle(d=1.0, n=14, lo=2200, hi=5200):
    x = np.zeros(int((d + .4) * SR))
    for k in range(n):
        f = rng.uniform(lo, hi); s = int(rng.uniform(0, d) * SR); tt = t_(.35)
        x[s:s + len(tt)] += np.sin(2 * np.pi * f * tt) * np.exp(-tt * 14) * rng.uniform(.4, 1)
    return norm(verb(x, 1.0, .35), .4)
def power_down():
    a = sweep(900, 55, .9) * env(int(.9 * SR), .002, .1) ** 1.0; nz = lp(rng.standard_normal(len(a)), 1200) * .2 * np.linspace(1, 0, len(a))
    th = np.sin(2 * np.pi * 50 * t_(.35)) * np.exp(-t_(.35) * 9)
    return norm(np.concatenate([a + nz, th * .9]), .6)
def boom(d=1.6, f=48):
    t = t_(d); x = np.sin(2 * np.pi * f * t * (1 + .6 * np.exp(-t * 6))) * np.exp(-t * 2.2) + .4 * lp(rng.standard_normal(len(t)), 300) * np.exp(-t * 5)
    return norm(x * env(len(t), .003), .85)
def magic_rise(d=1.6):
    a = sweep(180, 2400, d, "tri") * np.linspace(0, 1, int(d * SR)) ** 2
    return norm(mix((lp(a, 5000), 0, .5), (sparkle(d, 30), 0, .8)), .6)
def hit():
    return norm(mix((boom(1.2, 60), .3, 1), (whoosh(.35, 600, 5000)[::-1], 0, .6)), .8)
def siren(d=2.2):
    t = t_(d); f = np.where((t * 2.4) % 1 < .5, 660, 880); ph = 2 * np.pi * np.cumsum(f) / SR
    x = signal.sawtooth(ph, .5) * env(len(t), .05, .3); return norm(lp(x, 2200) * .9, .3)
def door_bell():
    return norm(mix((ding(1760, 1.4), 0, 1), (ding(2349, 1.2), .09, 1)), .45)
def step(heavy=1.0):
    n = int(.12 * SR); x = (lp(rng.standard_normal(n), 900) + .5 * np.sin(2 * np.pi * 90 * t_(.12))) * env(n, .001, d=.03)
    return norm(x, .35 * heavy)
def steps(d, every=.42, heavy=1.0, room=0.0):
    x = np.zeros(int((d + .2) * SR))
    for k, s in enumerate(np.arange(0, d, every)):
        st = step(heavy * rng.uniform(.8, 1.1)); i = int(s * SR); x[i:i + len(st)] += st
    return verb(x, 1.4, room) if room else x
def crowd(d=2.4):
    n = int(d * SR); x = np.zeros(n)
    for k in range(34):
        f0 = rng.uniform(170, 420); s = rng.uniform(0, d * .35); dd = rng.uniform(.6, d - s); tt = t_(dd)
        f = f0 * (1 + .25 * np.sin(np.pi * tt / dd)) * (1 + .02 * np.sin(2 * np.pi * 6 * tt))
        v = signal.sawtooth(2 * np.pi * np.cumsum(f) / SR) * np.sin(np.pi * tt / dd) ** .6
        v = bp(v, 400, 2800, 2) + .6 * bp(v, 900, 1400, 2); i = int(s * SR); x[i:i + len(v)] += v[:n - i] * rng.uniform(.4, 1)
    x += .5 * bp(rng.standard_normal(n), 500, 4000) * np.sin(np.linspace(0, np.pi, n)) ** .5
    for k in range(40):   # claps
        i = int(rng.uniform(.2, d - .1) * SR); c = hp(rng.standard_normal(int(.03 * SR)), 1200) * env(int(.03 * SR), .0005, d=.006); x[i:i + len(c)] += c * .8
    return norm(verb(x * env(n, .2, .5), .9, .2), .55)
def hum(d=2.0):
    t = t_(d); x = sum(a * np.sin(2 * np.pi * f * t) for f, a in ((55, 1), (110, .6), (165, .3), (220, .15))) * (1 + .2 * np.sin(2 * np.pi * 3 * t))
    return norm(x * env(len(t), .3, .3), .35)
def lever():
    t = t_(.6); m = sum(a * np.sin(2 * np.pi * f * t) * np.exp(-t * dk) for f, a, dk in ((420, 1, 9), (1130, .6, 14), (2350, .4, 22)))
    return norm(mix((boom(.6, 70), 0, .7), (m, 0, .6)), .7)
def sand(d=2.5, loud=1.0):
    n = int(d * SR); x = lp(hp(rng.standard_normal(n), 300), 2600) * (.6 + .4 * rng.random(n) ** 8)
    return norm(x * env(n, .4, .5), .35 * loud)
def heartbeat(d=1.2):
    x = np.zeros(int(d * SR))
    for s in np.arange(0, d - .3, .8):
        for o, a in ((0, 1), (.18, .7)):
            b = boom(.25, 55)[:int(.25 * SR)] * a; i = int((s + o) * SR); x[i:i + len(b)] += b
    return norm(x, .6)
def pop():
    t = t_(.12); x = np.sin(2 * np.pi * (600 + 900 * np.exp(-t * 40)) * t) * np.exp(-t * 30); return norm(x, .45)
def clink():
    t = t_(.5); x = sum(np.sin(2 * np.pi * f * t) * np.exp(-t * 18) for f in (3100, 4520, 6100)); return norm(x, .25)
def water(d=1.6):
    n = int(d * SR); x = np.zeros(n)
    for k in range(18):
        i = int(rng.uniform(0, d - .15) * SR); m = int(.12 * SR); b = bp(rng.standard_normal(m), 600, 3000, 2) * env(m, .003, d=.03); x[i:i + m] += b
    return norm(x, .3)
def birds(d=3.0):
    x = np.zeros(int(d * SR))
    for k in range(10):
        f0 = rng.uniform(2800, 4200); s = int(rng.uniform(0, d - .3) * SR); tt = t_(.09)
        c = np.sin(2 * np.pi * np.cumsum(f0 + 900 * np.sin(2 * np.pi * 25 * tt)) / SR) * np.sin(np.pi * tt / .09)
        for r in range(rng.integers(1, 3)): i = s + r * int(.12 * SR); x[i:i + len(c)] += c[:len(x) - i] * .5
    return norm(verb(x, .8, .3), .18)
def drone(d=2.0, f=73):
    t = t_(d); x = (np.sin(2 * np.pi * f * t) + .5 * np.sin(2 * np.pi * f * 1.5 * t) + .3 * lp(rng.standard_normal(len(t)), 400)) * env(len(t), .4, .6)
    return norm(x, .3)
def warn():
    x = np.concatenate([np.sin(2 * np.pi * 988 * t_(.09)) * env(int(.09 * SR), .002, .02), np.zeros(int(.09 * SR))] * 3); return norm(x, .3)
def drain(d=1.4):
    return norm(mix((sweep(1800, 300, d) * env(int(d * SR), .02, .3), 0, .5), (sparkle(d, 16, 900, 2200), 0, 1)), .45)

LIB = dict(whoosh=whoosh, pay=beep_pay, err=beep_err, tick=tick, ding=ding, sparkle=sparkle, off=power_down, boom=boom, rise=magic_rise,
           hit=hit, siren=siren, bell=door_bell, crowd=crowd, hum=hum, lever=lever, sand=sand, heart=heartbeat, pop=pop, clink=clink,
           water=water, birds=birds, drone=drone, warn=warn, drain=drain)

def S(i, off=0.0): return cuts[i] / 30 + off
def D(i, j=None): j = (i + 1) if j is None else j; return (cuts[j] - cuts[i]) / 30

def cues():
    C = []   # (time, name, gain, kwargs)
    add = lambda t, nm, g=1.0, **k: C.append((t, nm, g, k))
    add(0.0, "whoosh", .9, d=1.4, lo=150, hi=2500); add(0.2, "birds", 1.0, d=3.2)
    for k in range(4): add(S(1, k * D(1) / 4), "tick", .8)
    add(S(1), "whoosh", .5, d=.3); add(S(2), "birds", .7, d=2.5); add(S(2) + .1, "whoosh", .3, d=.35)
    C.append((S(2), "steps", .5, dict(d=D(2), every=.42)))
    add(S(3, .45), "pay", 1.0); add(S(3, .35 * D(3)), "pop", .9)
    add(S(4, D(4) / 2), "pay", 1.0); add(S(4, .35 * D(4)), "pop", .9)
    add(S(5, .45), "pay", 1.0); add(S(5, .35 * D(5)), "pop", .9)
    for k in range(3): add(S(6, k * D(6) / 3), "tick", .9)
    add(S(6, D(6) * .66), "warn", .8)
    add(S(8), "off", 1.0); add(S(9), "drone", .6, d=D(9, 11), f=62)
    add(S(11, .3), "ding", .8); add(S(11, .2), "sparkle", .7, d=1.2)
    add(S(12), "whoosh", .5, d=.4); add(S(12, .5), "ding", .9, f=988, d=2.0)
    add(S(13), "sparkle", .8, d=D(13, 16), n=26)
    add(S(16, .5), "pay", 1.0); add(S(16, .7), "ding", .6, f=1568)
    add(S(17), "pop", .7); add(S(18), "tick", .8); add(S(18, D(18) / 2), "tick", .8)
    add(S(19), "bell", .9); add(S(20, .3), "sparkle", .9, d=1.6); add(S(20, .2), "pay", .6)
    add(S(21), "whoosh", .7, d=.5); add(S(21, .1), "pop", .8)
    C.append((S(21), "steps", .45, dict(d=D(21), every=.55)))
    add(S(22), "heart", 1.0, d=D(22, 25)); add(S(22), "warn", .7)
    add(S(25), "bell", .9); C.append((S(25), "steps", .5, dict(d=D(25) * .8, every=.55, room=.3)))
    add(S(26, .6), "pay", 1.0)
    add(S(28, .5), "sparkle", .5, d=1.0)
    f0 = D(29, 32) * .7; add(S(29), "rise", 1.0, d=f0); add(S(29, f0), "boom", 1.0); add(S(29, f0), "sparkle", .9, d=1.5, n=30)
    add(S(32), "ding", .8, f=880, d=2.2); add(S(32), "sparkle", .7, d=1.2)
    add(S(35), "drone", .7, d=D(35, 37)); add(S(37), "whoosh", .5, d=.4)
    add(S(38), "hit", 1.0); add(S(38, .1), "pop", .8); add(S(38, .4), "siren", .9, d=D(38, 41) - .2)
    add(S(41), "hit", .8)
    add(S(42), "err", .9); add(S(42, .3), "drain", 1.0, d=D(42, 47) - .3)
    add(S(47), "drain", .8, d=D(47)); add(S(48), "warn", .8)
    for k in range(2): add(S(48, k * D(48, 51) / 2), "tick", .9)
    C.append((S(51), "steps", .7, dict(d=D(51), every=.21, heavy=1.2)))
    add(S(52), "whoosh", .6, d=.5); add(S(53), "boom", .6, f=40); add(S(53), "sand", .6, d=D(53, 63))
    C.append((S(53), "steps", .5, dict(d=D(53), every=.5, room=.6)))
    add(S(54), "whoosh", .7, d=D(54, 59)); add(S(59), "sparkle", .6, d=1.0)
    add(S(60), "hum", .9, d=D(60)); add(S(60, .3), "warn", .5)
    add(S(61), "sand", 1.0, d=D(61, 63), loud=1.3); add(S(61), "sparkle", .5, d=D(61, 63), n=30)
    add(S(63), "boom", .9, f=38, d=2.2); add(S(64), "whoosh", .6, d=D(64)); add(S(65), "hit", .9)
    add(S(67), "drone", .8, d=D(67, 69), f=55); add(S(69), "ding", .7, f=880); add(S(69), "sparkle", .6, d=1.2)
    add(S(70, .2), "pay", 1.0); add(S(70), "hum", .8, d=D(70, 72)); add(S(71), "err", .8); add(S(71), "rise", .7, d=D(71))
    add(S(72, 15 / 30), "whoosh", .5, d=.3); add(S(72, 22 / 30), "lever", 1.0)
    add(S(74), "sand", 1.0, d=D(74), loud=1.6); add(S(74, .3), "boom", 1.0); add(S(74), "rise", .6, d=D(74))
    add(S(75), "crowd", 1.0, d=D(75, 78)); add(S(75), "ding", .6, f=1318); add(S(75), "sparkle", .6, d=1.5)
    add(S(78), "ding", .7, f=1046, d=2.0); add(S(80), "crowd", 1.0, d=D(80, 82))
    add(S(82), "drone", .7, d=D(82), f=58); add(S(82, .2), "warn", .5)
    for k in range(2): add(S(83, k * D(83, 86) / 2), "tick", .9)
    add(S(86), "drone", .5, d=D(86), f=49)
    add(S(87), "pop", .8); add(S(87), "water", 1.0, d=D(87, 89)); add(S(87, .6), "clink", 1.0); add(S(88, .3), "clink", .8)
    add(S(89, .3), "sparkle", .8, d=1.5)
    add(S(90), "whoosh", .7, d=.5); add(S(90, .1), "pop", .8); add(S(90), "birds", .8, d=D(90))
    add(S(91), "whoosh", .4, d=.3); add(S(93), "ding", .8, f=1568, d=2.0); add(S(93), "sparkle", .6, d=1.2)
    add(S(96), "ding", .8, f=988, d=2.0); add(S(96), "sparkle", .7, d=1.2)
    add(S(97), "boom", 1.0, f=42, d=2.4); add(S(97), "drone", .6, d=D(97, 100), f=55)
    return C

def build(END):
    tr = np.zeros(int((END + 4) * SR), np.float32)
    for t, n, g, k in cues():
        if t >= END: continue
        x = steps(**k) if n == "steps" else LIB[n](**k)
        i = int(t * SR); x = x[:len(tr) - i]; tr[i:i + len(x)] += (x * g).astype(np.float32)
    return tr[:int(END * SR)]

if __name__ == "__main__":
    import soundfile as sf
    END = cuts[100] / 30; tr = build(END); sf.write(R + "/r2bl/asm/sfx.wav", tr, SR); print("sfx", round(END, 2), np.max(np.abs(tr)))
