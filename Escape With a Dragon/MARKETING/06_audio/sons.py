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
print(*sorted(p.name for p in OUT.glob("*.wav")))
