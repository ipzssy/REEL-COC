# Début de vidéo plus posé (retour utilisateur 2026-12-11 : « le début est accéléré »).
# Causes : plan aérien coupé à ~0,7 s ; voix qui démarre à 0,00 s ; « Dans cette ville, » dit en ~0,5 s.
# Correctif : tout le montage est décalé de OFF ; le plan aérien gagne OFF ; « Dans cette ville, » est
# ralenti (HEAD_TEMPO) et suivi d'une courte pause ; le reste de la phrase 0 retombe exactement à son
# heure d'origine + OFF, donc la synchro image/voix du reste de la vidéo est inchangée.
import subprocess, json, re, os
import numpy as np, soundfile as sf
FPS = 30; OFF_F = 18; OFF = OFF_F / FPS; HEAD_TEMPO = 0.75; PAUSE = 0.15; SR = 48000
_W = None
def patch(VC, words_path):
    global _W
    _W = json.load(open(words_path))
    VC.CUTS[1:] = [c + OFF_F for c in VC.CUTS[1:]]
    t0 = VC.timing
    VC.timing = lambda: [[s + OFF, e + OFF] for s, e in t0()]
def _head_end():
    w = _W[0]
    for i, x in enumerate(w[:6]):
        if "ville" in x[0].lower(): return x[2]
    return None
def head(b, tempo, s0, tmpdir):
    """b : phrase 0 déjà au tempo ; s0 : son heure de départ (décalée). Renvoie (b2, nouveau s0)."""
    T = _head_end()
    if T is None: return b, s0
    n = int(T / tempo * SR); h = b[:n].copy(); r = b[n:]
    f = min(len(h), int(0.012 * SR)); h[-f:] *= np.linspace(1, 0, f)
    p = os.path.join(tmpdir, "head.wav"); sf.write(p, h, SR)
    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", p, "-af", f"rubberband=tempo={HEAD_TEMPO}:pitchq=quality", p + ".s.wav"], check=True)
    hs, _ = sf.read(p + ".s.wav")
    g = min(len(r), int(0.012 * SR)); r = r.copy(); r[:g] *= np.linspace(0, 1, g)
    b2 = np.concatenate([hs, np.zeros(int(PAUSE * SR)), r]).astype(np.float32)
    extra = (len(hs) - n) / SR + PAUSE
    return b2, max(0.05, s0 - extra)
