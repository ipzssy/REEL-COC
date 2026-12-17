"""Sons ORIGINAUX de l'entraînement de FORCE du personnage (corrections du propriétaire, 2026-12-16), synthétisés de
zéro (numpy) : aucun échantillon externe, aucune licence tierce.
Usage : python tools/synth_force_sounds.py -> blender/force/*.wav (mono 44,1 kHz 16 bits).
  force_repetition.wav : souffle d'effort + choc sourd de pierre + tintement runique bref (une répétition validée)
  force_niveau.wav     : coup de gong grave puis arpège montant brillant (niveau de Force gagné)
À téléverser par le propriétaire, puis coller les identifiants dans Config/EntrainementForce (SonRepetition, SonNiveau).
"""
import os
import wave
import numpy as np

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "blender", "force")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(57)


def t_(d):
    return np.arange(int(SR * d)) / SR


def bandpass(x, f, q):
    w = 2 * np.pi * f / SR
    r = np.exp(-w / (2 * q))
    b1, b2 = 2 * r * np.cos(w), -r * r
    y = np.zeros_like(x)
    for i in range(2, len(x)):
        y[i] = x[i] + b1 * y[i - 1] + b2 * y[i - 2]
    return y / (np.max(np.abs(y)) + 1e-9)


def save(name, x, crete=0.89):
    x = x / (np.max(np.abs(x)) + 1e-9) * crete
    fade = int(SR * 0.004)
    x[:fade] *= np.linspace(0, 1, fade)
    x[-fade * 3:] *= np.linspace(1, 0, fade * 3)
    with wave.open(os.path.join(OUT, name), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype(np.int16).tobytes())
    print("ECRIT", name, round(len(x) / SR, 3), "s")


def place(dst, src, at):
    i = int(at * SR)
    n = min(len(src), len(dst) - i)
    dst[i:i + n] += src[:n]


def repetition():
    out = np.zeros(int(SR * 0.55))
    # souffle d'effort : bruit filtré qui monte puis retombe
    t = t_(0.22)
    souffle = bandpass(rng.standard_normal(len(t)), 900, 1.5) * np.sin(np.pi * t / 0.22) ** 2
    place(out, souffle * 0.35, 0.0)
    # choc sourd de pierre (barre qui arrive en haut)
    t = t_(0.25)
    choc = np.sin(2 * np.pi * 75 * t * (1 - 0.3 * t)) * np.exp(-t * 22)
    craque = bandpass(rng.standard_normal(len(t)), 1400, 4) * np.exp(-t * 70)
    place(out, choc + craque * 0.4, 0.2)
    # tintement runique (deux partiels inharmoniques)
    t = t_(0.3)
    tint = (np.sin(2 * np.pi * 1320 * t) + 0.5 * np.sin(2 * np.pi * 1980 * 1.01 * t)) * np.exp(-t * 14)
    place(out, tint * 0.22, 0.22)
    return out


def niveau():
    out = np.zeros(int(SR * 1.6))
    # gong grave : partiels inharmoniques à décroissances différentes
    t = t_(1.5)
    gong = sum(
        a * np.sin(2 * np.pi * f * t) * np.exp(-t * d)
        for f, a, d in ((98, 1.0, 2.2), (162, 0.6, 3.0), (231, 0.45, 3.8), (347, 0.3, 5.0))
    )
    place(out, gong * 0.7, 0.0)
    # arpège montant (do mi sol do) en cloches claires
    for k, f in enumerate((523.25, 659.25, 783.99, 1046.5)):
        t = t_(0.6)
        cloche = (np.sin(2 * np.pi * f * t) + 0.35 * np.sin(2 * np.pi * f * 2.76 * t)) * np.exp(-t * 6)
        place(out, cloche * 0.4, 0.12 + k * 0.09)
    # scintillement final
    t = t_(0.5)
    sc = bandpass(rng.standard_normal(len(t)), 6000, 3) * np.exp(-t * 8)
    place(out, sc * 0.12, 0.5)
    return out


save("force_repetition.wav", repetition())
save("force_niveau.wav", niveau())
