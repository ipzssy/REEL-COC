# Assemble les rendus Blender en planches (PIL) et encode les animations (ffmpeg).
# Usage : python assembler.py <planches|expressions|comparaison|videos|tout>
import os, sys, glob, subprocess, shutil
from PIL import Image, ImageDraw, ImageFont, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, ".."))
REN = os.path.join(ROOT, "rendus")
FONTS = "C:/Windows/Fonts"

def font(size, bold=True):
    for f in (("GeorgiaPro-Bold.ttf" if bold else "GeorgiaPro-Regular.ttf"), "georgiab.ttf", "georgia.ttf", "arial.ttf"):
        p = os.path.join(FONTS, f)
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()

NOMS = {"braise": "Braise malicieuse", "protecteur": "Petit protecteur", "eclaireur": "Éclaireur des vents"}
INTENTION = {
    "braise": ["Espiègle et lumineux : toupet et crête de flammes,", "grands yeux émeraude, cornes courtes cerclées,",
               "queue en flamme. Lisible de loin, très « mascotte »."],
    "protecteur": ["Trapu et rassurant : cornes de bélier, plastron", "et plaques dorsales d'or martelé, queue-masse,",
                   "yeux ambre. Lien direct avec la DA médiévale."],
    "eclaireur": ["Léger et aérien : grandes ailes (×1,18), ailerons", "de membrane, cornes balayées vers l'arrière,",
                  "queue en plumes, yeux bleu ciel. Promesse de vol."],
}
FOND = (24, 16, 34)
OR = (255, 196, 70)
CONTOUR = (26, 11, 4)

def cadre(img, size, titre=None):
    """Image redimensionnée dans un cadre doré à contour sombre épais, légende en bas."""
    w, h = size
    im = img.copy()
    im.thumbnail((w - 16, h - 16))
    c = Image.new("RGB", (w, h), FOND)
    c.paste(im, ((w - im.width) // 2, (h - im.height) // 2))
    d = ImageDraw.Draw(c)
    d.rectangle([0, 0, w - 1, h - 1], outline=CONTOUR, width=6)
    d.rectangle([5, 5, w - 6, h - 6], outline=OR, width=3)
    if titre:
        f = font(22)
        tw = d.textlength(titre, font=f)
        d.rounded_rectangle([12, h - 44, 24 + tw, h - 12], 8, fill=CONTOUR)
        d.text((18, h - 42), titre, font=f, fill=(255, 236, 200))
    return c

def titre_bandeau(c, texte, sous=None, h=100):
    d = ImageDraw.Draw(c)
    d.rectangle([0, 0, c.width, h], fill=(40, 20, 12))
    d.rectangle([0, h - 6, c.width, h], fill=OR)
    f = font(46)
    d.text((28, 14), texte, font=f, fill=(255, 226, 150), stroke_width=3, stroke_fill=CONTOUR)
    if sous:
        d.text((30, 66), sous, font=font(22, False), fill=(240, 220, 200))

def wrap(d, text, f, width):
    out, cur = [], ""
    for w in text.split():
        t = (cur + " " + w).strip()
        if d.textlength(t, font=f) > width and cur:
            out.append(cur)
            cur = w
        else:
            cur = t
    if cur:
        out.append(cur)
    return out

def ld(name):
    return Image.open(os.path.join(REN, name)).convert("RGB")

def planche(v):
    c = Image.new("RGB", (1600, 1600), FOND)
    titre_bandeau(c, f"Brindeflamme — « {NOMS[v]} »",
                  "Dragon de départ (Commun, Draconet de feu) · concept Blender, non intégré au jeu")
    c.paste(cadre(ld(f"{v}_34.png"), (800, 700), "3/4 face"), (0, 100))
    c.paste(cadre(ld(f"{v}_dos.png"), (800, 700), "Dos, ailes ouvertes"), (800, 100))
    c.paste(cadre(ld(f"{v}_face.png"), (400, 400), "Face"), (0, 800))
    c.paste(cadre(ld(f"{v}_profil.png"), (800, 400), "Profil"), (400, 800))
    c.paste(cadre(ld(f"{v}_oeil.png"), (400, 400), "Œil"), (1200, 800))
    c.paste(cadre(ld(f"{v}_cornes.png"), (400, 400), "Cornes"), (0, 1200))
    c.paste(cadre(ld(f"{v}_ecailles.png"), (400, 400), "Écailles"), (400, 1200))
    c.paste(cadre(ld(f"{v}_membrane.png"), (400, 400), "Membrane (contre-jour)"), (800, 1200))
    # panneau d'intention
    p = Image.new("RGB", (400, 400), (44, 26, 18))
    d = ImageDraw.Draw(p)
    d.rectangle([0, 0, 399, 399], outline=CONTOUR, width=6)
    d.rectangle([5, 5, 394, 394], outline=OR, width=3)
    d.text((22, 20), "Intention", font=font(30), fill=(255, 220, 140))
    y = 66
    f17 = font(17, False)
    for line in wrap(d, " ".join(INTENTION[v]), f17, 350):
        d.text((22, y), line, font=f17, fill=(245, 230, 210))
        y += 26
    info = os.path.join(REN, f"{v}_infos.txt")
    tris = "?"
    if os.path.exists(info):
        for l in open(info, encoding="utf-8"):
            if l.startswith("triangles="):
                tris = l.split("=")[1].strip()
    y += 14
    for line in (f"Maillage concept : {int(tris):,} triangles".replace(",", " ") if tris != "?" else "",
                 "(à réduire sous 20 000 pour Roblox)", "Contour sombre épais : coque inversée",
                 "(rendu de concept ; voir README)"):
        d.text((22, y), line, font=font(16, False), fill=(220, 200, 180))
        y += 24
    c.paste(p, (1200, 1200))
    out = os.path.join(ROOT, f"planche_{v}.png")
    c.save(out)
    print("planche :", out)

EXPR = [("content", "Content"), ("curieux", "Curieux"), ("determine", "Déterminé"),
        ("fatigue", "Fatigué"), ("endormi", "Endormi"), ("effraye", "Effrayé")]

def expressions(v):
    c = Image.new("RGB", (1560, 1140), FOND)
    titre_bandeau(c, f"Expressions — « {NOMS[v]} »",
                  "Paupières, sourcils, pupilles, gueule et port de tête (paupière haute animée par un os)")
    for i, (k, nom) in enumerate(EXPR):
        x, y = (i % 3) * 520, 100 + (i // 3) * 520
        c.paste(cadre(ld(f"{v}_expr_{k}.png"), (520, 520), nom), (x, y))
    out = os.path.join(ROOT, f"planche_expressions_{v}.png")
    c.save(out)
    print("expressions :", out)

def comparaison(reco):
    c = Image.new("RGB", (1600, 1000), FOND)
    titre_bandeau(c, "Premier dragon : 3 partis pris pour Brindeflamme",
                  f"Même espèce, même squelette, mêmes animations · recommandation : « {NOMS[reco]} »")
    for i, v in enumerate(("braise", "protecteur", "eclaireur")):
        x = i * 533
        c.paste(cadre(ld(f"{v}_34.png"), (533, 470), f"{i + 1}. {NOMS[v]}"), (x, 100))
        c.paste(cadre(ld(f"{v}_dos.png"), (533, 300), "Ailes ouvertes"), (x, 570))
        p = Image.new("RGB", (533, 130), (44, 26, 18))
        d = ImageDraw.Draw(p)
        d.rectangle([0, 0, 532, 129], outline=CONTOUR, width=6)
        d.rectangle([5, 5, 527, 124], outline=OR if v == reco else (120, 90, 60), width=3)
        yy = 12
        f16 = font(16, False)
        for line in wrap(d, " ".join(INTENTION[v]), f16, 495):
            d.text((18, yy), line, font=f16, fill=(245, 230, 210))
            yy += 23
        if v == reco:
            import math
            cx, cy, R = 30, yy + 14, 11
            pts = [(cx + (R if k % 2 == 0 else R * 0.45) * math.sin(k * math.pi / 5),
                    cy - (R if k % 2 == 0 else R * 0.45) * math.cos(k * math.pi / 5)) for k in range(10)]
            d.polygon(pts, fill=(255, 210, 90), outline=CONTOUR)
            d.text((48, yy + 2), "Recommandé", font=font(20), fill=(255, 210, 90))
        c.paste(p, (x, 870))
    out = os.path.join(ROOT, "planche_comparaison.png")
    c.save(out)
    print("comparaison :", out)

def ffmpeg():
    p = shutil.which("ffmpeg")
    if p:
        return p
    g = glob.glob(os.path.expanduser("~/AppData/Local/Microsoft/WinGet/Packages/Gyan.FFmpeg*/*/bin/ffmpeg.exe"))
    return g[0]

def videos(v):
    os.makedirs(os.path.join(ROOT, "animations"), exist_ok=True)
    for name in ("repos", "battement", "decollage", "plane_virage", "atterrissage"):
        d = os.path.join(REN, f"{v}_{name}")
        if not os.path.isdir(d):
            print("absent :", d)
            continue
        loop = 2 if name == "battement" else 1
        out = os.path.join(ROOT, "animations", f"{v}_{name}.mp4")
        cmd = [ffmpeg(), "-y", "-loglevel", "error", "-stream_loop", str(loop - 1), "-framerate", "24",
               "-i", os.path.join(d, "f_%04d.png"), "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "20", out]
        subprocess.run(cmd, check=True)
        print("vidéo :", out)

if __name__ == "__main__":
    what = sys.argv[1] if len(sys.argv) > 1 else "tout"
    vs = sys.argv[2:] or ["braise", "protecteur", "eclaireur"]
    if what in ("planches", "tout"):
        for v in vs:
            planche(v)
    if what in ("expressions", "tout"):
        expressions(vs[0])
    if what in ("comparaison", "tout"):
        comparaison(vs[0])
    if what in ("videos", "tout"):
        videos(vs[0])
