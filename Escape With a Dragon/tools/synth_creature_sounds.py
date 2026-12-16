"""Sons ORIGINAUX des dragons (phase 3, lot 3), synthétisés de zéro (numpy) : aucun échantillon externe, aucune licence
tierce. Usage : python tools/synth_creature_sounds.py -> blender/sons/dragon_*.wav (mono 44,1 kHz 16 bits).
Petites créatures : plus aigus et plus courts que les gardiens ; CreatureSons varie la hauteur selon la taille.
  dragon_salut.wav       : trille montante, gazouillis amical (0,7 s)        -> animation Salut
  dragon_ronron.wav      : ronronnement grave pulsé (1,6 s)                 -> animation Caresse
  dragon_reniflement.wav : trois reniflements rapides (0,9 s)              -> animation Flaire
  dragon_grattement.wav  : trois coups de griffe sur la pierre (0,9 s)     -> animation Gratte
  dragon_battement.wav   : battement d'aile léger (0,35 s)                 -> Decollage
"""
import os
import wave
import numpy as np

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "blender", "sons")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(77)


def t_(d):
    return np.arange(int(SR * d)) / SR


def resonance(x, f, q):
    w = 2 * np.pi * f / SR
    r = np.exp(-w / (2 * q))
    b1, b2 = 2 * r * np.cos(w), -r * r
    y = np.zeros_like(x)
    for i in range(2, len(x)):
        y[i] = x[i] + b1 * y[i - 1] + b2 * y[i - 2]
    return y / (np.max(np.abs(y)) + 1e-9)


def passe_bas(x, fc, ordre=4):
    # pôle simple répété (pente d'environ 6 dB/octave par passage)
    a = np.exp(-2 * np.pi * fc / SR)
    for _ in range(ordre):
        y = np.empty_like(x)
        acc = 0.0
        for i in range(len(x)):
            acc = (1 - a) * x[i] + a * acc
            y[i] = acc
        x = y
    return x


def env(n, att, rel):
    e = np.ones(n)
    a, r = int(att * SR), int(rel * SR)
    e[:a] = np.linspace(0, 1, a)
    e[-r:] *= np.linspace(1, 0, r) ** 1.5
    return e


def save(name, x, crete=0.89):
    x = x / (np.max(np.abs(x)) + 1e-9) * crete
    f = int(SR * 0.006)
    x[:f] *= np.linspace(0, 1, f)
    x[-f:] *= np.linspace(1, 0, f)
    with wave.open(os.path.join(OUT, name), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype(np.int16).tobytes())
    print("ECRIT", name, round(len(x) / SR, 2), "s")


def salut():
    t = t_(0.7)
    f0 = 380 + 260 * (t / t[-1]) ** 0.7 + 25 * np.sin(2 * np.pi * 17 * t)  # trille
    ph = 2 * np.pi * np.cumsum(f0) / SR
    voix = sum(np.sin(k * ph) / k ** 1.2 for k in range(1, 7))
    voix = 0.6 * resonance(voix, 950, 6) + 0.4 * resonance(voix, 2300, 8)
    souffle = resonance(rng.standard_normal(len(t)), 3000, 2) * 0.12
    return save("dragon_salut.wav", (voix + souffle) * env(len(t), 0.03, 0.25))


def ronron():
    t = t_(1.6)
    pouls = (0.55 + 0.45 * np.sin(2 * np.pi * 26 * t)) ** 2  # pulsation de ronronnement
    base = np.sin(2 * np.pi * 85 * t) + 0.5 * np.sin(2 * np.pi * 170 * t)
    bruit = passe_bas(rng.standard_normal(len(t)), 320)
    bruit /= np.max(np.abs(bruit)) + 1e-9
    respir = 0.75 + 0.25 * np.sin(2 * np.pi * 0.9 * t)  # deux respirations
    return save("dragon_ronron.wav", (0.6 * base + 0.8 * bruit) * pouls * respir * env(len(t), 0.12, 0.4), 0.8)


def reniflement():
    x = np.zeros(int(SR * 0.9))
    for i, (debut, f) in enumerate([(0.03, 2600), (0.22, 3000), (0.42, 3300)]):
        n = int(SR * 0.11)
        b = resonance(rng.standard_normal(n), f, 1.6) * env(n, 0.012, 0.07)
        s = int(debut * SR)
        x[s : s + n] += b * (0.8 + 0.1 * i)
    return save("dragon_reniflement.wav", x, 0.7)


def grattement():
    x = np.zeros(int(SR * 0.9))
    for debut in (0.02, 0.3, 0.58):
        n = int(SR * 0.18)
        raclement = resonance(rng.standard_normal(n), 1500, 1.2) * env(n, 0.005, 0.12)
        cliquetis = np.zeros(n)
        for c in rng.integers(0, n - 200, 6):
            cliquetis[c : c + 120] += resonance(rng.standard_normal(120), 4200, 3) * np.linspace(1, 0, 120)
        s = int(debut * SR)
        x[s : s + n] += raclement + 0.6 * cliquetis
    return save("dragon_grattement.wav", x, 0.75)


def battement():
    t = t_(0.35)
    souffle = passe_bas(rng.standard_normal(len(t)), 700)
    souffle /= np.max(np.abs(souffle)) + 1e-9
    forme = np.exp(-((t - 0.09) / 0.045) ** 2) + 0.35 * np.exp(-((t - 0.2) / 0.06) ** 2)
    claque = np.sin(2 * np.pi * 110 * t) * np.exp(-t * 30)
    return save("dragon_battement.wav", souffle * forme + 0.3 * claque, 0.8)


if __name__ == "__main__":
    salut()
    ronron()
    reniflement()
    grattement()
    battement()
