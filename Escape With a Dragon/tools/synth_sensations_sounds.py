"""Sons ORIGINAUX du « game feel » V253 (prise d'œuf, poursuite, éclosion, entraînement), synthétisés de zéro (numpy) :
aucun échantillon externe, aucune licence tierce. Charte : SONS/CHARTE_SONORE.md (fantasy organique : cristal, souffle,
braises ; jamais 8-bit ni science-fiction).
Usage : python tools/synth_sensations_sounds.py -> blender/sensations/*.wav (mono 44,1 kHz 16 bits, crête -1 dBFS).
  oeuf_prise.wav            : tintement cristallin bref + souffle (prise d'un œuf commun)              -> Sons.PriseOeuf
  oeuf_prise_rare.wav       : arpège cristallin montant + scintillement (prise d'un œuf Rare et plus)   -> Sons.PriseOeufRare
  poursuite_coeur.wav       : battement de cœur grave « lub-dub » (0,5 s)                              -> Sons.Coeur
  poursuite_tension.wav     : boucle de tension (bourdon grave pulsé, 4 s, raccord sans clic)          -> Sons.Tension
  poursuite_echappe.wav     : accord chaud qui s'ouvre + étincelles (soulagement)                      -> Sons.Echappe
  poursuite_impact.wav      : choc sourd + souffle (rattrapé)                                           -> Sons.Impact
  eclosion_montee.wav       : montée (souffle filtré qui s'éclaircit + nappe qui grimpe, 2,8 s)        -> Sons.MonteeEclosion
  entrainement_palier.wav   : cloche claire + scintillement montant (palier de vol)                    -> Sons.Palier
  entrainement_quart.wav    : petit carillon (quart de séance)                                          -> Sons.Quart
À téléverser par le propriétaire, puis coller les identifiants dans Shared/Config/SensationsJeu (table Sons).
Tant qu'un id est vide, le jeu joue un son déjà importé (Controllers/SensationsFx, REPLIS) ou reste muet.
"""
import os
import wave
import numpy as np

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "blender", "sensations")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(253)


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


def lowpass(x, fc):
    a = np.exp(-2 * np.pi * fc / SR)
    y = np.zeros_like(x)
    for i in range(1, len(x)):
        y[i] = (1 - a) * x[i] + a * y[i - 1]
    return y


def save(name, x, crete=0.89, boucle=False):
    x = x / (np.max(np.abs(x)) + 1e-9) * crete
    if not boucle:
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
    if n > 0:
        dst[i:i + n] += src[:n]


def cloche(f, d, decl=6.0, brillance=1.0):
    """Timbre de cristal / cloche : partiels inharmoniques qui s'éteignent à des vitesses différentes."""
    t = t_(d)
    x = np.zeros_like(t)
    for k, (m, a) in enumerate([(1, 1), (2.76, 0.5 * brillance), (5.4, 0.25 * brillance), (8.9, 0.12 * brillance)]):
        x += a * np.sin(2 * np.pi * f * m * t) * np.exp(-t * decl * (1 + 0.6 * k))
    return x


def scintillement(d, n, fmin, fmax):
    out = np.zeros(int(SR * d))
    for _ in range(n):
        f = rng.uniform(fmin, fmax)
        place(out, cloche(f, 0.25, 18, 0.4) * rng.uniform(0.15, 0.35), rng.uniform(0, d - 0.25))
    return out


def souffle(d, f, q, forme="cloche"):
    t = t_(d)
    env = np.sin(np.pi * t / d) ** 2 if forme == "cloche" else (t / d) ** 2
    return bandpass(rng.standard_normal(len(t)), f, q) * env


def oeuf_prise():
    out = np.zeros(int(SR * 0.7))
    place(out, souffle(0.18, 1800, 1.2) * 0.25, 0)
    place(out, cloche(1320, 0.6, 7) * 0.8, 0.04)
    place(out, cloche(1980, 0.5, 9) * 0.45, 0.09)
    return out


def oeuf_prise_rare():
    out = np.zeros(int(SR * 1.3))
    place(out, souffle(0.3, 1500, 1.0) * 0.3, 0)
    for i, f in enumerate([880, 1108.7, 1318.5, 1760]):  # la majeur montant
        place(out, cloche(f, 0.9, 4.5) * (0.6 + 0.1 * i), 0.05 + i * 0.07)
    place(out, scintillement(1.0, 14, 2500, 5200), 0.25)
    return out


def coeur():
    out = np.zeros(int(SR * 0.55))
    for at, f, a in [(0.0, 58, 1.0), (0.16, 50, 0.7)]:
        t = t_(0.22)
        b = np.sin(2 * np.pi * f * t * (1 - 0.35 * t)) * np.exp(-t * 26) * (1 - np.exp(-t * 400))
        b += lowpass(rng.standard_normal(len(t)), 200) * np.exp(-t * 40) * 0.6
        place(out, b * a, at)
    return lowpass(out, 900)


def tension():
    d = 4.0
    t = t_(d)
    # bourdon grave (fréquences multiples de 1/d : la boucle se raccorde sans clic)
    x = 0.6 * np.sin(2 * np.pi * 55 * t) + 0.3 * np.sin(2 * np.pi * 82.5 * t) + 0.15 * np.sin(2 * np.pi * 110.25 * t)
    puls = 0.6 + 0.4 * np.sin(2 * np.pi * 2 * t) ** 2  # pulsation à 2 Hz (pile 8 cycles)
    # bruit filtré CIRCULAIRE : on filtre deux copies bout à bout et on garde la seconde (raccord continu)
    b = rng.standard_normal(len(t))
    vent = lowpass(np.concatenate([b, b]), 500)[len(t):]
    vent = vent / (np.max(np.abs(vent)) + 1e-9)
    x = x * puls + vent * 0.12
    return x


def echappe():
    out = np.zeros(int(SR * 1.6))
    t = t_(1.4)
    env = (1 - np.exp(-t * 6)) * np.exp(-t * 1.6)
    accord = sum(np.sin(2 * np.pi * f * t) * a for f, a in [(261.6, 1), (329.6, 0.7), (392, 0.6), (523.3, 0.4)])
    place(out, accord * env * 0.7, 0.0)
    place(out, souffle(0.5, 900, 0.8) * 0.3, 0)
    place(out, scintillement(1.1, 12, 2000, 4500), 0.2)
    return out


def impact():
    out = np.zeros(int(SR * 0.6))
    t = t_(0.45)
    choc = np.sin(2 * np.pi * 70 * t * (1 - 0.4 * t)) * np.exp(-t * 14)
    craque = bandpass(rng.standard_normal(len(t)), 1100, 3) * np.exp(-t * 45)
    place(out, choc + craque * 0.5, 0)
    place(out, souffle(0.35, 600, 0.9) * 0.3, 0.02)
    return out


def montee():
    d = 2.8
    t = t_(d)
    k = t / d
    bruit = rng.standard_normal(len(t))
    # souffle qui s'éclaircit : trois bandes qui montent
    x = np.zeros_like(t)
    seg = int(SR * 0.1)
    for i in range(0, len(t), seg):
        f = 400 + 3200 * (i / len(t)) ** 1.5
        x[i:i + seg] = bandpass(bruit[i:i + seg + 2], f, 1.5)[:len(x[i:i + seg])]
    x = lowpass(x, 6000) * k ** 1.5
    # nappe qui grimpe (glissando d'une quinte et demie)
    f = 220 * (2 ** (1.6 * k ** 1.3))
    phase = 2 * np.pi * np.cumsum(f) / SR
    nappe = (np.sin(phase) + 0.5 * np.sin(phase * 1.5) + 0.3 * np.sin(phase * 2)) * k ** 2
    return x * 0.5 + nappe * 0.6


def palier():
    out = np.zeros(int(SR * 1.5))
    place(out, cloche(784, 1.3, 2.8) * 0.9, 0)
    place(out, cloche(1175, 1.1, 3.5) * 0.5, 0.06)
    for i, f in enumerate([1568, 1976, 2349, 3136]):
        place(out, cloche(f, 0.4, 10, 0.5) * 0.3, 0.18 + i * 0.06)
    place(out, souffle(0.6, 2500, 1.0) * 0.12, 0.1)
    return out


def quart():
    out = np.zeros(int(SR * 0.5))
    place(out, cloche(1568, 0.45, 9, 0.6) * 0.7, 0)
    place(out, cloche(2093, 0.35, 11, 0.5) * 0.4, 0.05)
    return out


if __name__ == "__main__":
    save("oeuf_prise.wav", oeuf_prise())
    save("oeuf_prise_rare.wav", oeuf_prise_rare())
    save("poursuite_coeur.wav", coeur())
    save("poursuite_tension.wav", tension(), crete=0.7, boucle=True)
    save("poursuite_echappe.wav", echappe())
    save("poursuite_impact.wav", impact())
    save("eclosion_montee.wav", montee())
    save("entrainement_palier.wav", palier())
    save("entrainement_quart.wav", quart())
