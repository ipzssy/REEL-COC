"""Montage vertical 1080×1920 à partir d'une fiche JSON (voir exemple_fiche.json).
  python monter.py mots <voix.wav> <fr|en>      -> <voix>.mots.json : minutage de chaque mot (logiciel local, à relire)
  python monter.py rendre <fiche.json> <sortie.mp4>
La mention « EN DÉVELOPPEMENT » est incrustée sur toute la vidéo ; elle ne s'enlève qu'avec "jeu_sorti": true."""
import json, os, pathlib, re, subprocess, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
ICI = pathlib.Path(__file__).resolve().parent; L, H = 1080, 1920
POLICE = ICI.parents[1] / "tools/maquettes/build/FredokaOne-Regular.ttf"  # recréée par tools/maquettes/donnees.py
COUL = {"blanc": "#FFFFFF", "or": "#FFC93C", "rouge": "#FF5B66", "vert": "#7BEE4A", "bleu": "#59D0FF", "violet": "#C58BFF"}
NUIT = "#150F3A"; MENTION = {"fr": "JEU EN DÉVELOPPEMENT", "en": "GAME IN DEVELOPMENT"}
Y_MOTS, MARGE = .60, 70           # mots au-dessus de la description TikTok
police = lambda t: ImageFont.truetype(str(POLICE), int(t))

def texte(t, taille, coul="#FFFFFF", contour=.13, maxi=L - 2 * MARGE - 120):
    while True:
        f, c = police(taille), int(taille * contour); x0, y0, x1, y1 = f.getbbox(t, stroke_width=c)
        if x1 - x0 <= maxi or taille < 40: break
        taille *= .92
    im = Image.new("RGBA", (x1 - x0 + 24, y1 - y0 + 34)); d = ImageDraw.Draw(im)
    d.text((12 - x0, 22 - y0), t, font=f, fill="#00000088", stroke_width=c, stroke_fill="#00000088")
    d.text((12 - x0, 12 - y0), t, font=f, fill=coul, stroke_width=c, stroke_fill=NUIT)
    return im

def pastille(t):
    f = police(34); w = int(f.getlength(t)) + 92; im = Image.new("RGBA", (w, 66)); d = ImageDraw.Draw(im)
    d.rounded_rectangle((0, 0, w - 1, 65), 33, fill="#150F3AE6", outline="#FFC93C", width=4)
    d.ellipse((26, 25, 42, 41), fill="#FFC93C"); d.text((56, 33), t, font=f, fill="#FFFFFF", anchor="lm"); return im

def poser(fond, im, cx, cy, e=1.0):
    if e != 1: im = im.resize((max(1, int(im.width * e)), max(1, int(im.height * e))), Image.BILINEAR)
    fond.paste(im, (int(cx - im.width / 2), int(cy - im.height / 2)), im)

rebond = lambda i: (.45, .95, 1.12, 1.05)[i] if i < 4 else 1.0   # arrivée d'un mot : 4 images

def images(plan, base, fps):
    """Images brutes du plan, recadrées en 9:16 (`centre` = partie gardée ; `pivoter` = rush filmé couché)."""
    n, v = round(plan["duree"] * fps), plan.get("vitesse", 1); cx, cy = plan.get("centre", [.5, .5])
    vf = (["transpose=" + str(plan.get("sens", 2))] if plan.get("pivoter") else []) + [f"setpts=(PTS-STARTPTS)/{v}", f"fps={fps}",
        f"scale={L}:{H}:force_original_aspect_ratio=increase:flags=lanczos", f"crop={L}:{H}:(iw-ow)*{cx}:(ih-oh)*{cy}"]
    p = subprocess.Popen(["ffmpeg", "-v", "error", "-ss", str(plan.get("debut", 0)), "-i", str(base / plan["src"]), "-t", str(plan["duree"] + .2),
        "-vf", ",".join(vf), "-an", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE)
    der = None
    for _ in range(n):
        b = p.stdout.read(L * H * 3)
        if len(b) == L * H * 3: der = Image.frombytes("RGB", (L, H), b)
        if der is None: sys.exit(f"rush vide ou trop court : {plan['src']}")
        yield der
    p.stdout.close(); p.kill(); p.wait()

def habiller(im, plan, i, n):
    a, b = plan.get("zoom", [1.0, 1.06]); z = a + (b - a) * i / max(1, n - 1); e = plan.get("entree", "coupe"); flou = 0
    if e == "noir" and i == 0: return Image.new("RGB", (L, H))
    if e in ("choc", "noir") and i < 7: z *= (1.34, 1.2, 1.1, 1.04, .99, .995, 1)[i]; flou = (26, 16, 9, 4, 0, 0, 0)[i]
    z = max(z, 1); w, h = L / z, H / z; im = im.resize((L, H), Image.BILINEAR, ((L - w) / 2, (H - h) / 2, (L + w) / 2, (H + h) / 2))
    return im.resize((L, H // flou), Image.BOX).resize((L, H), Image.BICUBIC) if flou else im

def carton(fin, i):
    y = np.linspace(0, 1, H)[:, None, None]; g = np.array([74, 54, 184]) * (1 - y) + np.array([21, 15, 58]) * y
    im = Image.fromarray(np.repeat(g, L, 1).astype("uint8"))
    for k, (t, s, c, yy) in enumerate(((fin["texte"], 118, "#FFC93C", .42), (fin["sous"], 64, "#FFFFFF", .53))):
        if i >= k * 4: poser(im, texte(t, s, c), L / 2, H * yy, rebond(i - k * 4))
    return im

def son(f, base, duree, tmp):
    e, fl, noms = [], [], []
    def ajoute(src, filtre):
        e.extend(["-i", str(src)]); fl.append(f"[{len(noms)}:a]aresample=48000,aformat=channel_layouts=stereo,{filtre}[s{len(noms)}]"); noms.append(f"[s{len(noms)}]")
    for nom, t, v in f.get("sons", []): ajoute(ICI.parent / "06_audio/sons" / f"{nom}.wav", f"volume={v},adelay={int(t * 1000)}:all=1")
    if f.get("voix"): ajoute(base / f["voix"], "volume=1.0")
    if f.get("musique"): ajoute(base / f["musique"]["fichier"], f"atrim=0:{duree},volume={f['musique'].get('volume', .18)},afade=t=out:st={duree - .6}:d=.6")
    if not noms: return None
    fl.append("".join(noms) + f"amix=inputs={len(noms)}:normalize=0,apad,atrim=0:{duree},loudnorm=I=-14:TP=-1.5:LRA=7,aresample=48000[o]")
    subprocess.run(["ffmpeg", "-v", "error", "-y", *e, "-filter_complex", ";".join(fl), "-map", "[o]", str(tmp)], check=True); return tmp

def rendre(fiche, sortie):
    fiche, sortie = pathlib.Path(fiche).resolve(), pathlib.Path(sortie).resolve(); base = fiche.parent
    f = json.loads(fiche.read_text("utf-8")); fps, lg = f.get("fps", 30), f.get("langue", "fr")
    mots = f.get("mots", []); mots = json.loads((base / mots).read_text("utf-8")) if isinstance(mots, str) else mots
    couleurs = {k.lower(): v for k, v in f.get("couleurs", {}).items()}; nu = lambda m: re.sub(r"[^\w'’-]", "", m).lower()
    duree = sum(p["duree"] for p in f["plans"]) + f.get("fin", {}).get("duree", 0)
    sortie.parent.mkdir(parents=True, exist_ok=True); wav = son(f, base, duree, sortie.with_suffix(".tmp.wav"))
    enc = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{L}x{H}", "-r", str(fps), "-i", "-", *(["-i", str(wav), "-c:a", "aac", "-b:a", "192k"] if wav else []),
        "-c:v", "libx264", "-preset", "medium", "-crf", "18", "-pix_fmt", "yuv420p", "-movflags", "+faststart", str(sortie)], stdin=subprocess.PIPE)
    mention = None if f.get("jeu_sorti") else pastille(MENTION[lg]); cache, k = {}, 0
    def flux():
        for p in f["plans"]:
            n = round(p["duree"] * fps)
            for i, im in enumerate(images(p, base, fps)): yield habiller(im, p, i, n), True
        if "fin" in f:
            for i in range(round(f["fin"]["duree"] * fps)): yield carton(f["fin"], i), False
    for im, jeu in flux():
        t = k / fps; a = f.get("accroche")
        if jeu and a and a["de"] <= t < a["a"]:
            for j, (tx, c) in enumerate(a["lignes"]):
                i = int((t - a["de"]) * fps) - j * 5
                if i >= 0: poser(im, cache.setdefault((tx, c, "a"), texte(tx, 150, COUL[c])), L / 2, H * (.2 + .085 * j), rebond(i))
        for m in mots if jeu else []:
            if m[1] <= t < m[2]:
                c = m[3] if len(m) > 3 else couleurs.get(nu(m[0]), "blanc")
                poser(im, cache.setdefault((m[0], c), texte(m[0], 128 if c != "blanc" else 104, COUL[c])), L / 2, H * Y_MOTS, rebond(int((t - m[1]) * fps + .01)))
        if mention: poser(im, mention, L / 2, H * .085)
        enc.stdin.write(im.tobytes()); k += 1
    enc.stdin.close(); enc.wait(); wav and os.remove(wav)
    print(f"{sortie.name} : {k} images, {k / fps:.2f} s, {len(f['plans'])} plans ({sum(p['duree'] for p in f['plans']) / len(f['plans']):.2f} s en moyenne), mention {'oui' if mention else 'NON (jeu_sorti)'}")

def minuter(voix, langue):
    os.environ["HF_HUB_OFFLINE"] = "1"
    from faster_whisper import WhisperModel
    pcm = subprocess.run(["ffmpeg", "-v", "error", "-i", voix, "-ac", "1", "-ar", "16000", "-f", "f32le", "-"], capture_output=True, check=True).stdout
    seg, _ = WhisperModel("small", device="cpu", compute_type="int8").transcribe(np.frombuffer(pcm, np.float32), language=langue, word_timestamps=True)
    w = [[x.word.strip(), round(x.start, 2), round(x.end, 2)] for s in seg for x in s.words]
    for i in range(len(w) - 1): w[i][2] = w[i + 1][1] if w[i + 1][1] - w[i][2] < .35 else w[i][2]   # un mot reste affiché jusqu'au suivant
    out = pathlib.Path(voix).with_suffix(".mots.json"); out.write_text(json.dumps(w, ensure_ascii=False), "utf-8"); print(out, len(w), "mots : à relire avant le montage")

if __name__ == "__main__":
    {"rendre": rendre, "mots": minuter}[sys.argv[1]](*sys.argv[2:])
