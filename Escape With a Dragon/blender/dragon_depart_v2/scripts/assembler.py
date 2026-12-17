# Planches (Pillow, Python système) et vidéo (ffmpeg) de Brindeflamme « Braise malicieuse » v2.
# Usage : python assembler.py chrono <dossier_cycle> <sortie.jpg>
#         python assembler.py vues <dossier_vues> <sortie.jpg>
#         python assembler.py expressions <dossier_expressions> <sortie.jpg>
#         python assembler.py video <dossier_images_video> <sortie.mp4>
import sys, os, json, glob, subprocess, shutil
from PIL import Image, ImageDraw, ImageFont

FONT = "C:/Windows/Fonts/georgiab.ttf" if os.path.exists("C:/Windows/Fonts/georgiab.ttf") else "C:/Windows/Fonts/GeorgiaPro-Bold.ttf"
FONT2 = "C:/Windows/Fonts/georgia.ttf" if os.path.exists("C:/Windows/Fonts/georgia.ttf") else "C:/Windows/Fonts/GeorgiaPro-Regular.ttf"
FOND, OR, CREME = (38, 22, 12), (240, 178, 60), (250, 236, 210)


def police(t, gras=True):
    try:
        return ImageFont.truetype(FONT if gras else FONT2, t)
    except OSError:
        return ImageFont.load_default()


def etiquette(d, xy, texte, t=20):
    f = police(t)
    x, y = xy
    l, h = d.textbbox((0, 0), texte, font=f)[2:]
    d.rectangle((x, y, x + l + 14, y + h + 10), fill=(20, 10, 4))
    d.text((x + 7, y + 3), texte, font=f, fill=CREME)


def titre(img, haut, sous):
    d = ImageDraw.Draw(img)
    d.text((24, 14), haut, font=police(34), fill=OR)
    d.text((26, 58), sous, font=police(17, False), fill=CREME)
    d.line((0, 92, img.width, 92), fill=OR, width=3)


def chrono(dossier, sortie):
    imgs = json.load(open(os.path.join(dossier, "cycle_images.json"), encoding="utf-8"))
    w, h, col = 640, 400, 4
    lig = (len(imgs) + col - 1) // col
    pl = Image.new("RGB", (col * w + (col + 1) * 8, 100 + lig * (h + 8) + 8), FOND)
    titre(pl, "Brindeflamme « Braise malicieuse » v2 — cycle complet (planche chronologique)",
          "PROPOSITION PROVISOIRE · rendu Blender EEVEE (pas Roblox) · Repos / Vol / Plane refaits pour v2 ; "
          "Decollage, Collecte, Depot, Atterrissage = pistes de la famille, repli des ailes adapté · 24 images/s")
    d = ImageDraw.Draw(pl)
    for k, (f, lab) in enumerate(imgs):
        im = Image.open(os.path.join(dossier, f"cycle_{f:03d}.jpg"))
        x, y = 8 + (k % col) * (w + 8), 100 + (k // col) * (h + 8)
        pl.paste(im, (x, y))
        etiquette(d, (x + 6, y + 6), f"{k + 1}. {lab}  ·  {f / 24:.2f} s", 19)
    pl.save(sortie, quality=90)


def vues(dossier, sortie):
    W = 1280
    noms = [("vue_face", "Face"), ("vue_profil", "Profil"), ("vue_34", "Trois quarts"), ("vue_dessus", "Dessus")]
    pl = Image.new("RGB", (W * 2 + 24, 100 + 2 * (640 + 8) + 8 + 514), FOND)
    titre(pl, "Brindeflamme « Braise malicieuse » v2 — taille de jeu",
          "Personnage Roblox (5 studs) · NOUVEAU modèle v2 (PROPOSITION, même échelle que v1 : 9 studs pour 10,955 unités, "
          "× DragonScale 1,35) · Brindeflamme v1 à côté · EEVEE, pas Roblox")
    d = ImageDraw.Draw(pl)
    for k, (n, lab) in enumerate(noms):
        im = Image.open(os.path.join(dossier, n + ".jpg"))
        x, y = 8 + (k % 2) * (W + 8), 100 + (k // 2) * (640 + 8)
        pl.paste(im, (x, y))
        etiquette(d, (x + 8, y + 8), lab, 22)
    y = 100 + 2 * (640 + 8)
    bas = (("gros_tete", "Tête : iris peint, cornes balayées, collerettes"),
           ("ailes_ouvertes", "Ailes ouvertes (piste Accueil)"),
           ("en_vol", "En vol (piste Vol refaite, pattes repliées)"),
           ("selle_cavalier", "Selle + personnage 5 studs (os Ventre)"))
    for k, (n, lab) in enumerate(bas):
        p = os.path.join(dossier, n + ".jpg")
        if not os.path.exists(p):
            continue
        im = Image.open(p).resize((632, 506))
        x = 8 + k * (632 + 8)
        pl.paste(im, (x, y))
        etiquette(d, (x + 8, y + 8), lab, 18)
    pl.save(sortie, quality=90)


def expressions(dossier, sortie):
    labs = json.load(open(os.path.join(dossier, "expressions.json"), encoding="utf-8"))
    w, h = 480, 400
    pl = Image.new("RGB", (len(labs) * (w + 8) + 8, 100 + 2 * (h + 8) + 8), FOND)
    titre(pl, "Brindeflamme « Braise malicieuse » v2 — expressions",
          "Paupières = os Paupiere.L/.R (enfants de Tete) tournés EXACTEMENT comme le jeu : CFrame.Angles(0, 0, a) "
          "avec a = 0 / 0,9 / 1,8 rad · EEVEE, pas Roblox")
    d = ImageDraw.Draw(pl)
    for k, lab in enumerate(labs):
        for r, suf in enumerate(("", "_face")):
            im = Image.open(os.path.join(dossier, f"expr_{k}{suf}.jpg")).resize((w, h))
            x, y = 8 + k * (w + 8), 100 + r * (h + 8)
            pl.paste(im, (x, y))
            if r == 0:
                etiquette(d, (x + 6, y + 6), lab, 19)
    pl.save(sortie, quality=90)


def video(dossier, sortie):
    eti = json.load(open(os.path.join(dossier, "cycle_etiquettes.json"), encoding="utf-8"))["etiquettes"]
    tmp = os.path.join(dossier, "_lab")
    os.makedirs(tmp, exist_ok=True)
    fichiers = sorted(glob.glob(os.path.join(dossier, "v_*.jpg")))
    for k, fpath in enumerate(fichiers):
        im = Image.open(fpath).convert("RGB")
        d = ImageDraw.Draw(im)
        f = int(os.path.basename(fpath)[2:5])
        etiquette(d, (12, 12), eti[f], 24)
        etiquette(d, (12, im.height - 44), "Brindeflamme « Braise malicieuse » v2 — PROPOSITION · rendu Blender, pas Roblox", 16)
        im.save(os.path.join(tmp, f"l_{k:04d}.jpg"), quality=92)
    ff = shutil.which("ffmpeg") or "ffmpeg"
    subprocess.run([ff, "-y", "-framerate", "24", "-i", os.path.join(tmp, "l_%04d.jpg"), "-c:v", "libx264",
                    "-pix_fmt", "yuv420p", "-crf", "27", "-preset", "slow", "-movflags", "+faststart", sortie], check=True)
    shutil.rmtree(tmp)


if __name__ == "__main__":
    m, a, b = sys.argv[1:4]
    {"chrono": chrono, "vues": vues, "expressions": expressions, "video": video}[m](a, b)
