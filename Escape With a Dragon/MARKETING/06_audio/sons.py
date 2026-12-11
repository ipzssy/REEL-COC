"""Bruitages originaux des publicités, synthétisés de zéro (numpy) : aucun échantillon externe, aucun droit tiers.
Usage : python MARKETING/06_audio/sons.py  -> MARKETING/06_audio/sons/*.wav (mono, 48 kHz)"""
import pathlib, wave
import numpy as np
SR = 48000; OUT = pathlib.Path(__file__).parent / "sons"; OUT.mkdir(exist_ok=True)
rng = np.random.default_rng(11)
T = lambda d: np.arange(int(SR * d)) / SR
chute = lambda t, v: np.exp(-t * v)
def bande(x, bas, haut):  # filtre par transformée de Fourier
    f = np.fft.rfft(x); q = np.fft.rfftfreq(len(x), 1 / SR); f[(q < bas) | (q > haut)] = 0
    return np.fft.irfft(f, len(x))
def ton(f, t): return np.sin(2 * np.pi * np.cumsum(np.broadcast_to(f, t.shape)) / SR)
def ecrire(nom, x, crete=.85):
    n = min(len(x) // 2, 240); x = np.array(x, float); x[:n] *= np.linspace(0, 1, n); x[-n:] *= np.linspace(1, 0, n)
    x = (x / np.abs(x).max() * crete * 32767).astype("<i2")
    with wave.open(str(OUT / f"{nom}.wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(x.tobytes())
t = T(1.1); ecrire("impact", ton(38 + 70 * chute(t, 14), t) * chute(t, 4.2) + .25 * bande(rng.normal(size=len(t)), 80, 1800) * chute(t, 22))
t = T(.38); b = rng.normal(size=len(t)); e = np.sin(np.pi * t / t[-1]) ** 2
ecrire("passage", (bande(b, 400, 2200) * (1 - t / t[-1]) + bande(b, 1800, 7500) * t / t[-1]) * e, .6)
t = T(.09); ecrire("mot", ton(520 + 380 * t / t[-1], t) * chute(t, 38), .35)
t = T(1.6); ecrire("montee", (ton(110 * 2 ** (2 * t / t[-1]), t) * .5 + bande(rng.normal(size=len(t)), 900, 9000) * .5) * (t / t[-1]) ** 2.2, .7)
t = T(1.3); ecrire("rarete", sum(np.where(t > i * .075, ton(np.full_like(t, f), t) * chute(np.maximum(t - i * .075, 0), 4.5), 0) for i, f in enumerate((659, 831, 988, 1319, 1661))), .6)
t = T(.5); ecrire("piece", ton(np.where(t < .07, 1319., 1976.), t) * chute(t, 9), .45)
t = T(1.2); ecrire("souffle", bande(rng.normal(size=len(t)), 60, 900) * np.sin(np.pi * np.minimum(t / t[-1] * 1.4, 1)) * (1 + .5 * np.sin(2 * np.pi * 23 * t)), .75)
# musique originale « poursuite » : 24 s, 120 battements/min, la mineur ; nappe, basse, grosse caisse et charleston
d = 24; t = T(d); M = np.zeros(len(t)); bt = .5
def pose(x, a, v):
    i = int(a * SR); n = min(len(x), len(M) - i); M[i:i + n] += x[:n] * v
for m in range(6):
    for f in ((110, 164.8, 220, 261.6), (87.3, 130.8, 174.6, 261.6), (98, 146.8, 196, 246.9), (82.4, 123.5, 164.8, 207.7), (110, 164.8, 220, 329.6), (82.4, 123.5, 164.8, 207.7))[m]:
        q = T(4.1); pose(sum(ton(np.full_like(q, f * h * x), q) / h for h in (1, 2, 3) for x in (.997, 1.003)) * np.minimum(1, np.minimum(q / .5, (4.1 - q) / .4)), m * 4, .045)
    b = (55, 43.65, 49, 41.2, 55, 41.2)[m]
    for k in range(16):
        q = T(.22); pose(np.tanh(2.2 * ton(np.full_like(q, b * (2 if k % 4 == 3 else 1)), q)) * chute(q, 9), m * 4 + k * .25, .22)
for k in range(48):
    q = T(.3); pose(ton(48 + 110 * chute(q, 32), q) * chute(q, 11), k * bt, .6)
    q = T(.06); pose(bande(rng.normal(size=len(q)), 6000, 14000) * chute(q, 70), k * bt + .25, .16)
    if k % 2: q = T(.2); pose(bande(rng.normal(size=len(q)), 900, 6000) * chute(q, 24), k * bt, .3)
ecrire("musique_poursuite", M, .8)
print(*sorted(p.name for p in OUT.glob("*.wav")))
