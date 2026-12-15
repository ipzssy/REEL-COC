"""Sons d'INTERFACE ORIGINAUX (CQ intégration V2, cahier ANIMATIONS_ET_SONS.md), synthétisés de zéro (numpy) :
aucun échantillon externe, aucune licence tierce. Usage : python tools/synth_ui_sounds.py -> blender/sons/ui_*.wav
(mono 44,1 kHz 16 bits). Durées courtes (retour d'interface 60 à 450 ms) ; un refus reste sourd et bref.
  ui_clic.wav       : « clic de pierre » court et grave (appui d'un bouton)
  ui_refus.wav      : « bois sourd » très bref (action indisponible)
  ui_ouverture.wav  : souffle doux qui monte (ouverture d'un menu)
  ui_fermeture.wav  : souffle qui descend, plus court (fermeture)
  ui_enclume.wav    : marteau sur enclume + tintement (achat à la Forge)
  ui_equipe.wav     : deux notes claires montantes (dragons équipés)
"""
import os
import wave
import numpy as np

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "blender", "sons")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(31)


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
    x[-fade * 3 :] *= np.linspace(1, 0, fade * 3)
    with wave.open(os.path.join(OUT, name), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype(np.int16).tobytes())
    print("ECRIT", name, round(len(x) / SR, 3), "s")


def clic():
    t = t_(0.09)
    choc = bandpass(rng.standard_normal(len(t)), 1900, 6) * np.exp(-t * 90)
    corps = np.sin(2 * np.pi * 210 * t) * np.exp(-t * 55)
    return choc * 0.55 + corps


def refus():
    t = t_(0.12)
    bois = bandpass(rng.standard_normal(len(t)), 420, 5) * np.exp(-t * 45)
    sourd = np.sin(2 * np.pi * 140 * t) * np.exp(-t * 40)
    return bois * 0.6 + sourd


def souffle(d, f0, f1, montant):
    t = t_(d)
    k = t / t[-1]
    bruit = rng.standard_normal(len(t))
    f = f0 + (f1 - f0) * k
    y = np.zeros_like(t)
    # balayage d'un résonateur par petits blocs (filtre qui glisse)
    bloc = 512
    for i in range(0, len(t), bloc):
        seg = bruit[max(0, i - 64) : i + bloc]
        y[i : i + bloc] = bandpass(seg, float(f[min(i, len(f) - 1)]), 1.6)[-len(y[i : i + bloc]) :]
    env = np.sin(np.pi * np.clip(k, 0, 1)) ** (1.2 if montant else 0.8)
    ton = np.sin(2 * np.pi * np.cumsum(f * 0.25) / SR) * 0.25
    return (y * 0.8 + ton) * env


def enclume():
    t = t_(0.45)
    coup = bandpass(rng.standard_normal(len(t)), 2600, 9) * np.exp(-t * 70)
    partiels = sum(a * np.sin(2 * np.pi * f * t) * np.exp(-t * d) for f, a, d in (
        (1250, 1.0, 9), (2010, 0.6, 12), (3330, 0.35, 16), (4870, 0.2, 22)))
    return coup * 0.5 + partiels * 0.7


def equipe():
    t = t_(0.42)
    def note(f, debut):
        u = np.clip(t - debut, 0, None)
        return (np.sin(2 * np.pi * f * u) + 0.3 * np.sin(4 * np.pi * f * u)) * np.exp(-u * 9) * (t >= debut)
    return note(660, 0.0) + note(990, 0.11)


if __name__ == "__main__":
    save("ui_clic.wav", clic(), 0.7)
    save("ui_refus.wav", refus(), 0.6)
    save("ui_ouverture.wav", souffle(0.28, 300, 900, True), 0.6)
    save("ui_fermeture.wav", souffle(0.18, 800, 320, False), 0.55)
    save("ui_enclume.wav", enclume(), 0.75)
    save("ui_equipe.wav", equipe(), 0.7)
