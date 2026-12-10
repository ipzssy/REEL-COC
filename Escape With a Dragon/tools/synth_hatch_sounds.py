"""Sons originaux de l'éclosion (CQ V5), synthétisés de zéro (numpy) : aucun échantillon externe.
Usage : python tools/synth_hatch_sounds.py  -> blender/sons/*.wav (mono 44,1 kHz 16 bits)
  charge.wav   : montée d'énergie scintillante (2,6 s)
  fissure.wav  : craquement sec de coquille (0,35 s)
  eclat.wav    : souffle + éclat de cristal (2,2 s)
  revelation.wav : arpège magique ascendant + nappe (2,6 s)
"""
import os
import wave
import numpy as np

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "blender", "sons")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(7)


def t_(d):
    return np.arange(int(SR * d)) / SR


def env(n, a, r, shape=2.0):
    """attaque a, relâchement r (fractions de n)"""
    e = np.ones(n)
    na, nr = max(1, int(n * a)), max(1, int(n * r))
    e[:na] = np.linspace(0, 1, na) ** shape
    e[-nr:] *= np.linspace(1, 0, nr) ** shape
    return e


def lowpass(x, k):
    """filtre passe-bas simple (moyenne exponentielle), k dans ]0,1]"""
    y = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc += k * (v - acc)
        y[i] = acc
    return y


def bell(f, d, decay=3.0):
    t = t_(d)
    s = np.zeros_like(t)
    for mult, amp in ((1, 1), (2.76, 0.45), (5.4, 0.25), (8.9, 0.12)):  # partiels inharmoniques de cloche
        s += amp * np.sin(2 * np.pi * f * mult * t) * np.exp(-t * decay * mult ** 0.6)
    return s


def save(name, x):
    x = x / (np.max(np.abs(x)) + 1e-9) * 0.85
    data = (x * 32767).astype(np.int16)
    with wave.open(os.path.join(OUT, name), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())
    print(name, f"{len(x) / SR:.2f}s")


# 1. charge : nappe qui monte (glissando) + scintillements aléatoires de plus en plus denses
d = 2.6
t = t_(d)
f = 180 + 520 * (t / d) ** 2
ph = 2 * np.pi * np.cumsum(f) / SR
pad = 0.5 * np.sin(ph) + 0.25 * np.sin(2 * ph + 0.3) + 0.15 * np.sin(3.01 * ph)
pad *= env(len(t), 0.5, 0.08, 1.5) * (0.4 + 0.6 * t / d)
spark = np.zeros_like(t)
for _ in range(70):
    at = rng.uniform(0, d) ** 0.6 * d ** 0.4  # plus dense vers la fin
    i = int(at * SR)
    b = bell(rng.uniform(1800, 4200), 0.25, 18) * 0.12
    j = min(len(spark), i + len(b))
    spark[i:j] += b[: j - i]
save("charge.wav", pad + spark)

# 2. fissure : bruit filtré très court + petits clics
d = 0.35
t = t_(d)
n = rng.standard_normal(len(t))
crk = (n - lowpass(n, 0.25)) * np.exp(-t * 28)
for k in range(5):
    i = int(rng.uniform(0, 0.12) * SR)
    crk[i: i + 60] += rng.uniform(-1, 1, 60) * 1.5 * np.exp(-np.arange(60) / 12)
save("fissure.wav", crk)

# 3. éclat : souffle (bruit qui s'ouvre puis se ferme) + accord de cloches cristallines
d = 2.2
t = t_(d)
n = rng.standard_normal(len(t))
whoosh = lowpass(n, 0.08) * np.exp(-((t - 0.12) ** 2) / 0.02) * 3
chord = sum(bell(f, d, 1.6) for f in (523.25, 659.25, 783.99, 1046.5)) * 0.35
sub = np.sin(2 * np.pi * 70 * t) * np.exp(-t * 5) * 0.6  # impact grave
save("eclat.wav", whoosh + chord + sub)

# 4. révélation : arpège ascendant (gamme pentatonique) + nappe tenue
d = 2.6
t = t_(d)
out = np.zeros_like(t)
notes = (587.33, 659.25, 783.99, 880.0, 1174.66, 1318.5)
for k, fq in enumerate(notes):
    i = int(k * 0.11 * SR)
    b = bell(fq, d - k * 0.11, 2.2) * 0.4
    out[i: i + len(b)] += b[: len(out) - i]
padf = (293.66, 440.0, 587.33)
pad = sum(np.sin(2 * np.pi * f * t) * (0.5 + 0.5 * np.sin(2 * np.pi * 5.5 * t) * 0.1) for f in padf) * 0.18
pad *= env(len(t), 0.25, 0.4, 1.5)
save("revelation.wav", out + pad)
