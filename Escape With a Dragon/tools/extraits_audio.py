# CQ V10 : extraits d'écoute des ambiances (mixage du jeu : gains d'Ambiance.luau, fondus d'Ambiance.poids, lissage 1,5 s).
# python tools/extraits_audio.py → CAPTURES/cq_v10/audio/*.wav (puis mp3 via ffmpeg)
import wave, numpy as np, os, re
D = "assets/audio/ambiance"; OUT = "CAPTURES/cq_v10/audio"; SR = 44100
noms = sorted(f for f in os.listdir(D) if f.endswith(".wav"))
src = open("src/StarterPlayer/StarterPlayerScripts/Client/Controllers/Ambiance.luau", encoding="utf-8").read()
gain = {int(b): float(g) for b, g in re.findall(r'\[(\d+)\] = \{ id = "[^"]+", gain = ([0-9.]+)', src)}
def lire(f):
    w = wave.open(os.path.join(D, f)); a = np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(np.float32) / 32768
    return a
S = {i + 1: lire(f) for i, f in enumerate(noms)}
def boucle(a, start, n):
    idx = (np.arange(n) + start) % len(a); return a[idx]
def ecrire(nom, x):
    x = np.clip(x, -1, 1); w = wave.open(os.path.join(OUT, nom), "wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((x * 32767).astype(np.int16).tobytes()); w.close()
# 1) 9 extraits de 12 s au gain du jeu (volume Ambiance par défaut 0,5), 1 s de silence entre eux
parts = []
for b in range(1, 10):
    x = boucle(S[b], 0, 12 * SR) * gain[b] * 0.5 * 2  # ×2 : écoute confortable, rapport entre biomes conservé
    f = np.minimum(1, np.arange(len(x)) / (0.5 * SR)); x *= f * f[::-1]
    parts += [x, np.zeros(SR)]
ecrire("01_neuf_ambiances_12s.wav", np.concatenate(parts))
# 2) raccords de boucle : 4 s de fin + 4 s de début, enchaînés sans fondu (on doit ne rien entendre de spécial)
parts = []
for b in range(1, 10):
    a = S[b] * gain[b]; parts += [a[-4 * SR:], a[:4 * SR], np.zeros(SR)]
ecrire("02_raccords_de_boucle.wav", np.concatenate(parts))
# 3) traversée 1→9 à 40 studs/s (allure de course), fondus du jeu : 60 studs de part et d'autre, lissage 1,5 s
L, B, V = 260, 60, 40.0
dur = int((9 * L + 60) / V * SR); vol = {b: 0.0 for b in S}; out = np.zeros(dur, dtype=np.float32)
pas = 441
for i0 in range(0, dur, pas):
    d = -60 + V * i0 / SR
    w = {}
    if d < 0: w[1] = max(0, 1 + d / B)
    else:
        b = int(d // L) + 1; within = d - (b - 1) * L
        if b > 9: b, within = 9, L - 1
        if within < B and b > 1: x = 0.5 * (1 - within / B); w[b - 1], w[b] = x, 1 - x
        elif L - within < B and b < 9: x = 0.5 * (1 - (L - within) / B); w[b + 1], w[b] = x, 1 - x
        else: w[b] = 1
    k = (pas / SR) / 1.5
    for b in S:
        v0 = vol[b]; vol[b] += ((w.get(b, 0) * gain[b]) - vol[b]) * k
        if vol[b] > 0.003 or v0 > 0.003:
            ramp = np.linspace(v0, vol[b], pas, dtype=np.float32)
            out[i0:i0 + pas] += boucle(S[b], i0, pas)[:len(out[i0:i0 + pas])] * ramp[:len(out[i0:i0 + pas])]
ecrire("03_traversee_biomes_1-9.wav", out * 2 * 0.5)
print("ok", {b: gain[b] for b in gain})
