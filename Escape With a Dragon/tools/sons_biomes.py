"""CQ V9 : ambiances sonores ORIGINALES des biomes 1-9, synthétisées de zéro (numpy) : aucun échantillon, aucun droit tiers.
Usage : python tools/sons_biomes.py  -> assets/audio/ambiance/biomeN.wav + .ogg (mono 44,1 kHz, boucle de 36 s sans raccord).
Chaque boucle est générée sur 40 s puis la fin est fondue dans le début (4 s), d'où une boucle continue."""
import pathlib, subprocess, wave
import numpy as np

SR = 44100
D, XF = 40.0, 4.0
OUT = pathlib.Path(__file__).resolve().parent.parent / "assets" / "audio" / "ambiance"
OUT.mkdir(parents=True, exist_ok=True)
N = int(SR * D)
t = np.arange(N) / SR


def noise(rng):
    return rng.normal(size=N)


def band(x, lo, hi):
    f = np.fft.rfft(x)
    q = np.fft.rfftfreq(len(x), 1 / SR)
    g = np.exp(-0.5 * ((np.log(np.maximum(q, 1)) - np.log(np.sqrt(lo * hi))) / (0.5 * np.log(hi / lo) + 1e-9)) ** 2)
    return np.fft.irfft(f * g, len(x))


def lfo(rng, rate, depth=1.0):
    ph = rng.uniform(0, 6.28)
    return 1 + depth * (0.6 * np.sin(2 * np.pi * rate * t + ph) + 0.4 * np.sin(2 * np.pi * rate * 2.37 * t + ph * 1.7))


def tone(f, length):
    tt = np.arange(int(SR * length)) / SR
    return np.sin(2 * np.pi * np.cumsum(np.broadcast_to(f, tt.shape)) / SR), tt


def place(x, sig, at, gain):
    i = int(at * SR)
    n = min(len(sig), N - i)
    if n > 0:
        x[i : i + n] += sig[:n] * gain


def events(rng, rate, fn, x, margin=1.5):
    at = rng.uniform(0, 1 / rate)
    while at < D - margin:
        fn(x, at)
        at += rng.exponential(1 / rate) + 0.15


def norm(x, peak):
    return x / (np.abs(x).max() + 1e-9) * peak


def wind(rng, lo, hi, rate=0.07, depth=0.6):
    return band(noise(rng), lo, hi) * np.clip(lfo(rng, rate, depth), 0.1, None)


# ---------- éléments ----------
def bird(rng):
    def f(x, at):
        n = rng.integers(2, 6)
        base = rng.uniform(2600, 4200)
        for k in range(n):
            ln = rng.uniform(0.05, 0.12)
            tt = np.arange(int(SR * ln)) / SR
            sweep = base * (1 + rng.uniform(-0.3, 0.4) * tt / ln) + 300 * np.sin(2 * np.pi * rng.uniform(20, 45) * tt)
            s, _ = tone(sweep, ln)
            place(x, s * np.sin(np.pi * tt / ln) ** 2, at + k * rng.uniform(0.09, 0.16), rng.uniform(0.5, 1))
    return f


def hoot(rng):
    def f(x, at):
        for k in range(2):
            ln = 0.45
            tt = np.arange(int(SR * ln)) / SR
            s, _ = tone(380 - 40 * tt / ln, ln)
            place(x, (s + 0.2 * tone(760, ln)[0]) * np.sin(np.pi * tt / ln) ** 1.5, at + k * 0.6, 0.6)
    return f


def frog(rng):
    def f(x, at):
        fr = rng.uniform(180, 320)
        for k in range(rng.integers(2, 5)):
            ln = rng.uniform(0.12, 0.2)
            tt = np.arange(int(SR * ln)) / SR
            s, _ = tone(fr * (1 + 0.15 * tt / ln), ln)
            am = 0.5 + 0.5 * np.sign(np.sin(2 * np.pi * rng.uniform(28, 45) * tt))
            place(x, np.tanh(2.5 * s) * am * np.sin(np.pi * tt / ln), at + k * rng.uniform(0.22, 0.3), 1)
    return f


def bubble(rng):
    def f(x, at):
        ln = rng.uniform(0.04, 0.1)
        tt = np.arange(int(SR * ln)) / SR
        f0 = rng.uniform(300, 900)
        s, _ = tone(f0 * (1 + 2.5 * tt / ln), ln)
        place(x, s * np.exp(-tt * 40), at, rng.uniform(0.3, 1))
    return f


def creak(rng):
    def f(x, at):
        ln = rng.uniform(0.25, 0.7)
        tt = np.arange(int(SR * ln)) / SR
        clicks = (rng.random(len(tt)) < rng.uniform(0.002, 0.006)).astype(float)
        f0 = rng.uniform(900, 2200)
        res = np.convolve(clicks, np.sin(2 * np.pi * f0 * tt[:800]) * np.exp(-tt[:800] * 120), "same")
        place(x, res * np.sin(np.pi * tt / ln), at, 1)
        # « ping » de glace qui se fend
        if rng.random() < 0.4:
            s, t2 = tone(rng.uniform(2500, 5000) * np.exp(-np.arange(int(SR * 0.6)) / SR * 1.5), 0.6)
            place(x, s * np.exp(-t2 * 9), at + ln, 0.5)
    return f


def pop(rng):
    def f(x, at):
        ln = rng.uniform(0.15, 0.35)
        tt = np.arange(int(SR * ln)) / SR
        s, _ = tone(rng.uniform(60, 140) * (1 + tt / ln), ln)
        place(x, np.tanh(3 * s) * np.exp(-tt * 14), at, 1)
    return f


def crackle(rng, dens=0.01, lo=1500, hi=9000):
    c = (rng.random(N) < dens / 50) * rng.normal(size=N) * 4
    return band(c, lo, hi)


def zap(rng):
    def f(x, at):
        ln = rng.uniform(0.08, 0.25)
        tt = np.arange(int(SR * ln)) / SR
        b = rng.normal(size=len(tt)) * (np.sin(2 * np.pi * 120 * tt) > 0.2)
        place(x, b * np.exp(-tt * 12), at, 0.7)
    return f


def thunder(rng):
    def f(x, at):
        ln = 6.0
        tt = np.arange(int(SR * ln)) / SR
        r = np.random.default_rng(int(at * 1000)).normal(size=len(tt))
        env = (1 - np.exp(-tt * 8)) * np.exp(-tt * 0.7) * (1 + 0.6 * np.sin(2 * np.pi * 1.3 * tt) * np.exp(-tt))
        place(x, band(r, 30, 220) * env, at, 1)
    return f


def bell(rng, freqs, decay=1.6):
    def f(x, at):
        f0 = rng.choice(freqs)
        ln = 4.0
        tt = np.arange(int(SR * ln)) / SR
        s = sum(np.sin(2 * np.pi * f0 * p * tt) * np.exp(-tt * decay * p ** 0.6) / (1 + i) for i, p in enumerate((1, 2.76, 5.4, 8.93)))
        place(x, s * (1 - np.exp(-tt * 200)), at, rng.uniform(0.5, 1))
    return f


def pad(freqs, swell=0.05, det=(0.997, 1.003)):
    x = sum(np.sin(2 * np.pi * f * d * t) for f in freqs for d in det)
    return x * (0.75 + 0.25 * np.sin(2 * np.pi * swell * t))


def mix(*parts):
    return sum(norm(p, g) for p, g in parts)


def biome(i, rng):
    z = np.zeros(N)
    if i == 1:  # Prairie : vent doux, oiseaux, herbes
        b = z.copy(); events(rng, 0.45, bird(rng), b)
        return mix((wind(rng, 150, 1200), 0.35), (band(noise(rng), 3000, 9000) * lfo(rng, 0.2, 0.5), 0.06), (b, 0.3))
    if i == 2:  # Forêt : feuillage, bourdon grave mystérieux, chouette lointaine
        h = z.copy(); events(rng, 0.06, hoot(rng), h)
        leaves = band(noise(rng), 1500, 7000) * np.clip(lfo(rng, 0.25, 0.9), 0.05, None) ** 2
        return mix((leaves, 0.22), (pad((55, 82.4, 98)) * 0.5, 0.12), (wind(rng, 100, 500), 0.2), (h, 0.18))
    if i == 3:  # Désert : vent sifflant qui balaye, sable qui crépite
        howl = band(noise(rng), 400, 900) * np.clip(lfo(rng, 0.05, 0.9), 0.05, None) ** 1.5
        return mix((wind(rng, 120, 900, 0.05), 0.35), (howl, 0.25), (crackle(rng, 0.6, 4000, 12000), 0.08))
    if i == 4:  # Marais : eau qui clapote, bulles, grenouilles, insectes
        f = z.copy(); events(rng, 0.5, frog(rng), f)
        bu = z.copy(); events(rng, 1.6, bubble(rng), bu, 0.3)
        lap = band(noise(rng), 80, 600) * np.clip(lfo(rng, 0.4, 0.8), 0.1, None)
        insects = band(noise(rng), 5000, 8000) * (0.6 + 0.4 * np.sin(2 * np.pi * 9 * t))
        return mix((lap, 0.3), (bu, 0.14), (f, 0.32), (insects, 0.04))
    if i == 5:  # Glace : vent froid aigu, craquements, pings de glace
        c = z.copy(); events(rng, 0.35, creak(rng), c)
        return mix((wind(rng, 600, 4000, 0.06), 0.3), (wind(rng, 80, 300, 0.03), 0.15), (c, 0.28))
    if i == 6:  # Volcan : grondement, bouillonnement de lave, crépitements
        p = z.copy(); events(rng, 1.2, pop(rng), p, 0.4)
        rumble = band(noise(rng), 25, 90) * np.clip(lfo(rng, 0.08, 0.5), 0.2, None)
        return mix((rumble, 0.5), (p, 0.2), (crackle(rng, 1.0, 1200, 7000), 0.12), (band(noise(rng), 200, 1200), 0.06))
    if i == 7:  # Électrique : bourdonnement d'énergie, grésillements, tonnerre lointain
        zz = z.copy(); events(rng, 0.5, zap(rng), zz, 0.4)
        th = z.copy(); events(rng, 0.07, thunder(rng), th, 6.5)
        hum = sum(np.sin(2 * np.pi * 60 * k * t) / k for k in (1, 2, 3, 5)) * (0.8 + 0.2 * np.sin(2 * np.pi * 0.3 * t))
        return mix((hum, 0.1), (zz, 0.12), (th, 0.45), (wind(rng, 100, 600), 0.12))
    if i == 8:  # Cristal : résonances minérales, carillons inharmoniques, scintillement
        bl = z.copy(); events(rng, 0.7, bell(rng, (523.3, 659.3, 784, 987.8, 1174.7)), bl, 4)
        shimmer = band(noise(rng), 6000, 12000) * (0.5 + 0.5 * np.sin(2 * np.pi * 0.15 * t))
        return mix((pad((130.8, 196, 246.9), 0.03), 0.12), (bl, 0.3), (shimmer, 0.03), (wind(rng, 200, 800), 0.06))
    if i == 9:  # Céleste : vent aérien, nappe harmonieuse (accord majeur), clochettes douces
        bl = z.copy(); events(rng, 0.25, bell(rng, (1046.5, 1318.5, 1568, 2093), 1.0), bl, 4)
        return mix((wind(rng, 300, 2500, 0.04, 0.4), 0.22), (pad((261.6, 329.6, 392, 523.3), 0.04), 0.13), (bl, 0.12))


NOMS = {1: "Prairie", 2: "Foret", 3: "Desert", 4: "Marais", 5: "Glace", 6: "Volcan", 7: "Electrique", 8: "Cristal", 9: "Celeste"}
for i in range(1, 10):
    x = biome(i, np.random.default_rng(900 + i))
    n = int(SR * XF)
    loop = x[: N - n].copy()
    w = np.linspace(0, 1, n)
    loop[:n] = loop[:n] * np.sqrt(w) + x[N - n :] * np.sqrt(1 - w)  # fin fondue dans le début : boucle continue
    loop = loop - loop.mean()
    loop = norm(loop, 0.7)
    rms = float(np.sqrt(np.mean(loop ** 2)))
    jump = float(abs(loop[0] - loop[-1]))
    nom = f"biome{i}_{NOMS[i]}"
    with wave.open(str(OUT / f"{nom}.wav"), "wb") as wv:
        wv.setnchannels(1); wv.setsampwidth(2); wv.setframerate(SR)
        wv.writeframes((loop * 32767).astype("<i2").tobytes())
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(OUT / f"{nom}.wav"), "-c:a", "libvorbis", "-q:a", "3", str(OUT / f"{nom}.ogg")], check=True)
    print(f"{nom}: {len(loop)/SR:.1f} s, crête 0,70, RMS {rms:.3f}, saut au raccord {jump:.4f}")
