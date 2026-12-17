"""Rendu des sources d'interface SVG/HTML en PNG transparents (chaîne HTML → PNG, 2026-12-17).

Pour chaque série `UI/<serie>/source/` :
- les fichiers `*.svg` / `*.html` (sauf ceux qui commencent par `_`) reçoivent le kit `_kit.svg` à la place de `<!--KIT-->` ;
- le résultat est écrit dans `UI/<serie>/export/<nom>.svg|html` puis rendu par Edge (ou Chrome) sans fenêtre en
  `<nom>.png` (taille = attributs width/height, sinon 512 × 512), fond transparent ;
- une copie réduite `<nom>_256.png` et une planche `UI/<serie>/export/_planche.png` (fond sombre et fond clair) sont produites.
Ensuite l'index pour ChatGPT est régénéré (`tools/index_ressources.py`).

Usage : python tools/rendu_ui.py [serie ...]   (depuis « Escape With a Dragon »). Nécessite Pillow.
"""

from __future__ import annotations

import re
import subprocess
import sys
from pathlib import Path

from PIL import Image

ICI = Path(__file__).resolve().parent.parent
NAVIGATEURS = [
    Path(r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"),
    Path(r"C:\Program Files\Google\Chrome\Application\chrome.exe"),
]


def navigateur() -> Path:
    for n in NAVIGATEURS:
        if n.exists():
            return n
    raise SystemExit("Ni Edge ni Chrome trouvé.")


def taille(texte: str) -> tuple[int, int]:
    m = re.search(r'<meta name="taille" content="(\d+)x(\d+)"', texte)
    if m:
        return int(m.group(1)), int(m.group(2))
    w = re.search(r'<svg[^>]*\bwidth="(\d+)"', texte)
    h = re.search(r'<svg[^>]*\bheight="(\d+)"', texte)
    return (int(w.group(1)) if w else 512, int(h.group(1)) if h else 512)


def rendre(source: Path, sortie_png: Path, w: int, h: int) -> None:
    subprocess.run([str(navigateur()), "--headless=new", "--disable-gpu", "--hide-scrollbars",
                    "--default-background-color=00000000", f"--window-size={w},{h}",
                    f"--screenshot={sortie_png}", source.resolve().as_uri()],
                   check=True, capture_output=True)


def planche(pngs: list[Path], cible: Path, colonnes: int = 6) -> None:
    """Grille : chaque case montre l'icône sur fond sombre (gauche) et sur fond clair (droite)."""
    case = 220
    lignes = (len(pngs) + colonnes - 1) // colonnes
    feuille = Image.new("RGBA", (case * 2 * min(colonnes, len(pngs)), case * lignes), (0, 0, 0, 0))
    for i, p in enumerate(pngs):
        im = Image.open(p).convert("RGBA")
        im.thumbnail((case - 20, case - 20), Image.LANCZOS)
        x0, y0 = (i % colonnes) * case * 2, (i // colonnes) * case
        for j, fond in enumerate([(40, 28, 18, 255), (236, 226, 206, 255)]):
            bloc = Image.new("RGBA", (case, case), fond)
            bloc.alpha_composite(im, ((case - im.width) // 2, (case - im.height) // 2))
            feuille.paste(bloc, (x0 + j * case, y0))
    feuille.save(cible)


def lisibilite(pngs: list[Path], cible: Path, tailles=(24, 32, 48, 64, 128)) -> None:
    """Test de lisibilité : chaque icône réduite à 24, 32, 48, 64 et 128 px sur fond de HUD sombre, puis clair."""
    marge, haut = 16, max(tailles) + 16
    larg = sum(tailles) + marge * (len(tailles) + 1)
    feuille = Image.new("RGBA", (larg * 2, haut * len(pngs)), (0, 0, 0, 255))
    for i, p in enumerate(pngs):
        im = Image.open(p).convert("RGBA")
        for j, fond in enumerate([(32, 24, 40, 255), (226, 214, 190, 255)]):
            bloc = Image.new("RGBA", (larg, haut), fond)
            x = marge
            for t in tailles:
                petit = im.resize((t, t), Image.LANCZOS)
                bloc.alpha_composite(petit, (x, (haut - t) // 2))
                x += t + marge
            feuille.paste(bloc, (j * larg, i * haut))
    feuille.save(cible)


def serie(nom: str) -> list[Path]:
    src = ICI / "UI" / nom / "source"
    exp = ICI / "UI" / nom / "export"
    exp.mkdir(parents=True, exist_ok=True)
    kit_fichier = src / "_kit.svg"
    kit = ""
    if kit_fichier.exists():
        k = kit_fichier.read_text(encoding="utf-8")
        kit = k[k.index("<defs>"): k.rindex("</defs>") + len("</defs>")]
    pngs = []
    for f in sorted(list(src.glob("*.svg")) + list(src.glob("*.html"))):
        if f.name.startswith("_"):
            continue
        texte = f.read_text(encoding="utf-8").replace("<!--KIT-->", kit)
        cible = exp / f.name
        cible.write_text(texte, encoding="utf-8")
        w, h = taille(texte)
        png = exp / f"{f.stem}.png"
        rendre(cible, png, w, h)
        im = Image.open(png).convert("RGBA")
        if im.getpixel((0, 0))[3] != 0:
            print(f"ATTENTION : fond non transparent pour {png.name}")
        im.resize((im.width // 2, im.height // 2), Image.LANCZOS).save(exp / f"{f.stem}_256.png")
        pngs.append(png)
        print(f"{nom}/{png.name} {im.size}")
    icones = [p for p in pngs if p.stem.startswith("icon_")]
    if icones:
        lisibilite(icones, exp / "_lisibilite.png")
    if pngs:
        planche(pngs, exp / "_planche.png")
    return pngs


def main(args: list[str]) -> int:
    series = args or sorted(p.name for p in (ICI / "UI").iterdir() if (p / "source").is_dir())
    for s in series:
        serie(s)
    subprocess.run([sys.executable, str(ICI / "tools" / "index_ressources.py")], check=True)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
