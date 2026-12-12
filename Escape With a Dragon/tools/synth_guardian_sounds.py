"""Bruitages ORIGINAUX des gardiens (CQ gardiens V3), synthétisés de zéro (numpy) : aucun échantillon externe,
aucune licence tierce. Usage : python tools/synth_guardian_sounds.py -> blender/sons/gardien_*.wav (mono 44,1 kHz 16 bits)
  gardien_rugissement.wav : rugissement grave à formants + grondement (2,4 s) ; GuardianFx varie la hauteur par gardien
  gardien_respiration.wav : souffle lent de sommeil, inspiration + expiration (3,2 s, en boucle)
  gardien_battement.wav   : battement d'aile lourd (0,6 s)
  gardien_claquement.wav  : claquement de mâchoire (0,4 s)
  gardien_pas.wav         : pas lourd au sol (0,5 s)
"""
import os
import wave
import numpy as np

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "blender", "sons")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(12)


def t_(d):
    return np.arange(int(SR * d)) / SR


def lowpass(x, fc):
    # filtre passe-bas d'ordre 1 répété (doux)
    a = np.exp(-2 * np.pi * fc / SR)
    y = np.empty_like(x)
    for _ in range(2):
        acc = 0.0
        for i in range(len(x)):
            acc = (1 - a) * x[i] + a * acc
            y[i] = acc
        x = y.copy()
    return y


def bandpass(x, f, q):
    # résonateur à deux pôles (formant)
    w = 2 * np.pi * f / SR
    r = np.exp(-w / (2 * q))
    b1, b2 = 2 * r * np.cos(w), -r * r
    y = np.zeros_like(x)
    for i in range(2, len(x)):
        y[i] = x[i] + b1 * y[i - 1] + b2 * y[i - 2]
    return y / (np.max(np.abs(y)) + 1e-9)


def save(name, x):
    x = x / (np.max(np.abs(x)) + 1e-9) * 0.89
    fade = int(SR * 0.01)
    x[:fade] *= np.linspace(0, 1, fade)
    x[-fade:] *= np.linspace(1, 0, fade)
    with wave.open(os.path.join(OUT, name), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype(np.int16).tobytes())
    print("ECRIT", name, round(len(x) / SR, 2), "s")


def rugissement():
    t = t_(2.4)
    k = t / t[-1]
    # fondamentale qui monte puis retombe, vibrato irrégulier (gorge)
    f0 = 70 + 55 * np.sin(np.pi * np.clip(k * 1.2, 0, 1)) ** 0.7
    f0 *= 1 + 0.04 * np.sin(2 * np.pi * 7.3 * t) + 0.03 * rng.standard_normal(len(t)).cumsum() / 300
    ph = 2 * np.pi * np.cumsum(f0) / SR
    src = np.sign(np.sin(ph)) * 0.6 + np.sin(ph) * 0.4 + 0.35 * rng.standard_normal(len(t))
    voix = bandpass(src, 320, 4) + 0.7 * bandpass(src, 780, 5) + 0.35 * bandpass(src, 1650, 6)
    grond = lowpass(rng.standard_normal(len(t)), 120) * 6 * (0.5 + 0.5 * np.sin(2 * np.pi * 23 * t))
    env = np.clip(k / 0.12, 0, 1) ** 1.5 * np.clip((1 - k) / 0.35, 0, 1) ** 1.2
    return (voix * 0.8 + grond * 0.5) * env


def respiration():
    t = t_(3.2)
    souffle = rng.standard_normal(len(t))
    insp = bandpass(souffle, 900, 1.2) * np.clip(np.sin(np.pi * t / 1.3), 0, None) ** 2 * (t < 1.3)
    exp_ = bandpass(souffle, 450, 1.0) * np.clip(np.sin(np.pi * (t - 1.5) / 1.6), 0, None) ** 1.5 * (t > 1.5)
    ronfle = np.sin(2 * np.pi * np.cumsum(48 + 4 * np.sin(2 * np.pi * 3 * t)) / SR) * 0.3 * (t > 1.5) * np.clip(
        np.sin(np.pi * (t - 1.5) / 1.6), 0, None)
    return insp * 0.5 + exp_ * 0.8 + ronfle


def battement():
    t = t_(0.6)
    bruit = lowpass(rng.standard_normal(len(t)), 260) * 8
    env = np.exp(-((t - 0.12) / 0.07) ** 2) + 0.4 * np.exp(-((t - 0.3) / 0.12) ** 2)
    boum = np.sin(2 * np.pi * 55 * t) * np.exp(-t * 9)
    return bruit * env + boum * 0.6


def claquement():
    t = t_(0.4)
    clac = lowpass(rng.standard_normal(len(t)), 2500) * 4 * np.exp(-np.maximum(t - 0.015, 0) * 60)
    os_ = bandpass(rng.standard_normal(len(t)), 1300, 8) * np.exp(-t * 25)
    sourd = np.sin(2 * np.pi * 95 * t) * np.exp(-t * 18)
    return clac * 0.6 + os_ * 0.5 + sourd * 0.7


def pas():
    t = t_(0.5)
    f = 48 * np.exp(-t * 3)
    boum = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 10)
    terre = lowpass(rng.standard_normal(len(t)), 400) * 5 * np.exp(-t * 14)
    return boum + terre * 0.5


if __name__ == "__main__":
    save("gardien_rugissement.wav", rugissement())
    save("gardien_respiration.wav", respiration())
    save("gardien_battement.wav", battement())
    save("gardien_claquement.wav", claquement())
    save("gardien_pas.wav", pas())
