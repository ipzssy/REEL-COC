"""Classement automatique des captures réelles de Roblox Studio pour la collaboration Claude × ChatGPT.

Usage :
  python tools/visite/classer.py tools/visite/visite_complete.json      -> CAPTURES/VISITE_COMPLETE/
  python tools/visite/classer.py SUIVI_VISUEL/<date>_<nom>/suivi.json   -> même format, dans ce dossier

Le manifeste JSON décrit des sections :
  {"dossier": "CAPTURES/VISITE_COMPLETE", "titre": "...", "date": "2026-12-16", "place": "v223",
   "sections": [{"id": "01_arrivee", "titre": "...", "description": "...", "statut": "VALIDÉ|PROVISOIRE|...",
                 "defauts": ["..."], "medias": [{"src": "C:/.../x.jpg", "nom": "angle_haut", "legende": "..."},
                                                {"src": "C:/.../v.mp4", "nom": "sequence", "legende": "..."}]}]}

Pour chaque vidéo : copie compressée avec le son (H.264 + AAC), planche de contact horodatée (12 images),
séquence chronologique de 8 images numérotées. Pour chaque image : copie en JPEG qualité 92.
Écrit un README.md par section, puis régénère INDEX_VISUEL.md (liens GitHub directs) à la racine du projet.
Rejouable : une section déjà traitée est refaite à l'identique (les sources doivent encore exister).
"""

from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
import urllib.parse

from PIL import Image, ImageDraw, ImageFont

RACINE = os.path.normpath(os.path.join(os.path.dirname(__file__), "..", ".."))
DEPOT = "https://github.com/ipzssy/REEL-COC"
BRANCHE = "claude/escape-dragon-roblox-game-xn099v"
PREFIXE = "Escape With a Dragon"


def lien(chemin_relatif: str, dossier: bool = False) -> str:
    sorte = "tree" if dossier else "blob"
    p = urllib.parse.quote(f"{PREFIXE}/{chemin_relatif}".replace("\\", "/"))
    return f"{DEPOT}/{sorte}/{BRANCHE}/{p}"


def brut(chemin_relatif: str) -> str:
    p = urllib.parse.quote(f"{PREFIXE}/{chemin_relatif}".replace("\\", "/"))
    return f"https://raw.githubusercontent.com/ipzssy/REEL-COC/{BRANCHE}/{p}"


def police(taille: int):
    for f in ("C:/Windows/Fonts/arialbd.ttf", "C:/Windows/Fonts/arial.ttf", "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"):
        if os.path.exists(f):
            return ImageFont.truetype(f, taille)
    return ImageFont.load_default()


def duree(video: str) -> float:
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", video],
        capture_output=True, text=True, check=True,
    ).stdout.strip()
    return float(out or 0)


def a_du_son(video: str) -> bool:
    out = subprocess.run(
        ["ffprobe", "-v", "error", "-select_streams", "a", "-show_entries", "stream=index", "-of", "csv=p=0", video],
        capture_output=True, text=True,
    ).stdout.strip()
    return out != ""


def image_a(video: str, t: float, sortie: str) -> None:
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", f"{t:.2f}", "-i", video, "-frames:v", "1", "-q:v", "2", sortie], check=True)


def etiqueter(img: Image.Image, texte: str) -> Image.Image:
    d = ImageDraw.Draw(img)
    f = police(max(14, img.width // 40))
    x0, y0, x1, y1 = d.textbbox((0, 0), texte, font=f)
    d.rectangle((0, 0, x1 - x0 + 16, y1 - y0 + 12), fill=(0, 0, 0))
    d.text((8, 4), texte, font=f, fill=(255, 230, 120))
    return img


def traiter_video(src: str, dest_dir: str, nom: str) -> dict:
    os.makedirs(dest_dir, exist_ok=True)
    video = os.path.join(dest_dir, f"{nom}.mp4")
    cmd = ["ffmpeg", "-v", "error", "-y", "-i", src, "-c:v", "libx264", "-preset", "medium", "-crf", "26", "-pix_fmt", "yuv420p"]
    cmd += ["-c:a", "aac", "-b:a", "128k"] if a_du_son(src) else ["-an"]
    subprocess.run(cmd + ["-movflags", "+faststart", video], check=True)
    d = duree(video)
    tmp = os.path.join(dest_dir, "_tmp.jpg")
    # planche de contact : 12 images réparties, horodatées
    vignettes = []
    for i in range(12):
        t = d * (i + 0.5) / 12
        image_a(video, t, tmp)
        im = Image.open(tmp).convert("RGB")
        im.thumbnail((640, 640))
        vignettes.append(etiqueter(im, f"{i + 1:02d}  {t:5.1f} s"))
    w, h = vignettes[0].size
    planche = Image.new("RGB", (w * 4 + 5 * 6, h * 3 + 4 * 6), (20, 14, 8))
    for i, v in enumerate(vignettes):
        planche.paste(v, (6 + (i % 4) * (w + 6), 6 + (i // 4) * (h + 6)))
    planche.save(os.path.join(dest_dir, f"{nom}_planche.jpg"), quality=90)
    # séquence chronologique pleine résolution : 8 images
    seq = os.path.join(dest_dir, f"{nom}_sequence")
    if os.path.isdir(seq):
        shutil.rmtree(seq)
    os.makedirs(seq)
    for i in range(8):
        t = d * (i + 0.5) / 8
        image_a(video, t, tmp)
        etiqueter(Image.open(tmp).convert("RGB"), f"{i + 1}/8  {t:5.1f} s").save(
            os.path.join(seq, f"{i + 1:02d}_{t:05.1f}s.jpg"), quality=92
        )
    os.remove(tmp)
    return {"video": video, "duree": d, "son": a_du_son(video), "planche": os.path.join(dest_dir, f"{nom}_planche.jpg"), "sequence": seq}


def traiter_image(src: str, dest_dir: str, nom: str) -> dict:
    os.makedirs(dest_dir, exist_ok=True)
    sortie = os.path.join(dest_dir, f"{nom}.jpg")
    im = Image.open(src).convert("RGB")
    im.save(sortie, quality=92)
    return {"image": sortie, "taille": im.size}


def rel(p: str) -> str:
    return os.path.relpath(p, RACINE).replace("\\", "/")


def main(manifeste: str) -> None:
    m = json.load(open(manifeste, encoding="utf-8"))
    base = os.path.join(RACINE, m["dossier"])
    os.makedirs(base, exist_ok=True)
    resume = []
    for s in m["sections"]:
        dsec = os.path.join(base, s["id"])
        os.makedirs(dsec, exist_ok=True)
        lignes = [f"# {s['titre']}", "", f"**Statut :** {s.get('statut', 'à évaluer')} — place privée {m.get('place', '?')}, {m.get('date', '')}", ""]
        lignes += [s.get("description", ""), ""]
        entrees = []
        for med in s.get("medias", []):
            src = med["src"]
            if not os.path.exists(src):
                print(f"  ! source absente, ignorée : {src}")
                continue
            if src.lower().endswith(".mp4"):
                r = traiter_video(src, dsec, med["nom"])
                son = "avec le son" if r["son"] else "sans piste audio"
                lignes.append(f"### Vidéo « {med['nom']} » ({r['duree']:.0f} s, {son})")
                lignes.append(med.get("legende", ""))
                lignes.append("")
                lignes.append(f"- Vidéo : [{os.path.basename(r['video'])}]({lien(rel(r['video']))})")
                lignes.append(f"- Planche de contact : [{os.path.basename(r['planche'])}]({lien(rel(r['planche']))})")
                lignes.append(f"- Séquence chronologique (8 images) : [{os.path.basename(r['sequence'])}/]({lien(rel(r['sequence']), True)})")
                lignes.append(f"\n![planche]({brut(rel(r['planche']))})\n")
                entrees.append(("vidéo", med["nom"], r["video"], r["planche"], r["sequence"]))
            else:
                r = traiter_image(src, dsec, med["nom"])
                lignes.append(f"### Capture « {med['nom']} » ({r['taille'][0]} × {r['taille'][1]})")
                lignes.append(med.get("legende", ""))
                lignes.append(f"\n![{med['nom']}]({brut(rel(r['image']))})\n")
                entrees.append(("image", med["nom"], r["image"], None, None))
        if s.get("anterieures"):
            lignes += ["## Captures Studio réelles des séances précédentes (déjà sur GitHub)", ""]
            for x in s["anterieures"]:
                lignes.append(f"- {x.get('date', '')} — [{os.path.basename(x['chemin'])}]({lien(x['chemin'])}) : {x.get('legende', '')}")
                if x["chemin"].lower().endswith((".jpg", ".png")):
                    lignes.append(f"\n  ![{os.path.basename(x['chemin'])}]({brut(x['chemin'])})\n")
            lignes.append("")
        if s.get("a_filmer"):
            lignes += ["## Reste à filmer (Studio au premier plan, accord du propriétaire requis)", ""] + [f"- {x}" for x in s["a_filmer"]] + [""]
        if s.get("defauts"):
            lignes += ["## Défauts connus et éléments provisoires", ""] + [f"- {x}" for x in s["defauts"]] + [""]
        open(os.path.join(dsec, "README.md"), "w", encoding="utf-8").write("\n".join(lignes))
        resume.append((s, dsec, entrees))
        print(f"OK {s['id']} : {len(entrees)} média(s)")
    ecrire_index(m, base, resume)


def ecrire_index(m: dict, base: str, resume: list) -> None:
    """INDEX_VISUEL.md à la racine : une entrée par manifeste, régénérée à chaque passage."""
    chemin = os.path.join(RACINE, "INDEX_VISUEL.md")
    marque_debut = f"<!-- debut:{m['dossier']} -->"
    marque_fin = f"<!-- fin:{m['dossier']} -->"
    bloc = [marque_debut, f"## {m['titre']}", "", f"Dossier : [{m['dossier']}]({lien(m['dossier'], True)}) — place privée {m.get('place', '?')}, {m.get('date', '')}", ""]
    for s, dsec, entrees in resume:
        bloc.append(f"### [{s['titre']}]({lien(rel(dsec), True)}) — {s.get('statut', 'à évaluer')}")
        for sorte, nom, f, planche, seq in entrees:
            if sorte == "vidéo":
                bloc.append(f"- vidéo [{nom}]({lien(rel(f))}) · [planche]({lien(rel(planche))}) · [séquence]({lien(rel(seq), True)})")
            else:
                bloc.append(f"- capture [{nom}]({lien(rel(f))})")
        for x in s.get("anterieures", []):
            bloc.append(f"- antérieure ({x.get('date', '')}) [{os.path.basename(x['chemin'])}]({lien(x['chemin'])})")
        if s.get("a_filmer"):
            bloc.append(f"- reste à filmer : {'; '.join(s['a_filmer'])}")
        bloc.append("")
    bloc.append(marque_fin)
    entete = (
        "# INDEX VISUEL — Escape With a Dragon\n\n"
        "Captures RÉELLES de Roblox Studio (place privée de test), classées automatiquement par `tools/visite/classer.py`.\n"
        "Destiné au propriétaire et à ChatGPT (direction artistique, gameplay, contrôle qualité). Aucune maquette ni rendu\n"
        "Blender ici, sauf mention contraire. Rien n'est publié : la place est privée.\n\n"
    )
    texte = open(chemin, encoding="utf-8").read() if os.path.exists(chemin) else entete
    if marque_debut in texte:
        a = texte.index(marque_debut)
        b = texte.index(marque_fin) + len(marque_fin)
        texte = texte[:a] + "\n".join(bloc) + texte[b:]
    else:
        texte = texte.rstrip() + "\n\n" + "\n".join(bloc) + "\n"
    open(chemin, "w", encoding="utf-8").write(texte)
    print("INDEX_VISUEL.md mis à jour")


if __name__ == "__main__":
    main(sys.argv[1])
