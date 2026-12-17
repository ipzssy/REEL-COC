"""Index des ressources visuelles et sonores pour une relecture externe (ChatGPT) via GitHub.

Produit, dans POUR_CHATGPT/ :
- RESSOURCES_INDEX.md : chaque ressource avec son lien GitHub (page) et son lien brut (raw) ;
- planches/*.jpg      : planches contact (une image par dossier d'icônes ou de maquettes) ;
- sons/*.png          : forme d'onde + spectrogramme de chaque son local, avec niveaux mesurés (ffmpeg).

Usage : python tools/index_ressources.py   (depuis « Escape With a Dragon »). Nécessite Pillow et ffmpeg.
Ne modifie aucune ressource : lecture seule, sorties dans POUR_CHATGPT/ uniquement.
"""

from __future__ import annotations

import json
import unicodedata
import re
import subprocess
import sys
from pathlib import Path
from urllib.parse import quote

from PIL import Image, ImageDraw

DEPOT = "ipzssy/REEL-COC"
BRANCHE = "claude/escape-dragon-roblox-game-xn099v"
RACINE_DEPOT = "Escape With a Dragon"
ICI = Path(__file__).resolve().parent.parent
SORTIE = ICI / "POUR_CHATGPT"

# (titre, motifs glob relatifs au projet, planche contact ?)
GROUPES_IMAGES = [
    ("Interfaces V3 — maquettes HUD et menu (PROPOSITION)", ["UI/maquettes_hud_v3/export/hud_*.png", "UI/maquettes_hud_v3/export/menu_*.png"], True),
    ("Icônes V3 — les 23 icônes du jeu (PROPOSITION)", ["UI/icones_v3/export/_planche.png", "UI/icones_v3/export/_lisibilite.png", "UI/icones_v3/export/icon_*[!6].png"], True),
    ("Cadres, boutons, fenêtres V3 (PROPOSITION)", ["UI/cadres_v3/export/_planche.png", "UI/cadres_v3/export/*[!6].png"], True),
    ("Bases V4 — 3 concepts × 2/4/6/8 habitats, échelle réelle (PROPOSITION)", ["CONCEPTS/bases_v4/*.png", "CONCEPTS/bases_v4/plans/*.jpg", "CONCEPTS/bases_v4/rendus/*.jpg"], True),
    ("Concepts de base V3 (PROPOSITION)", ["CONCEPTS/bases_v3/*.png", "CONCEPTS/bases_v3/**/*.png"], True),
    ("Dragon de départ — concepts (PROPOSITION)", ["CONCEPTS/dragon_depart/*.png", "CONCEPTS/dragon_depart/**/*.png"], True),
    ("Icônes V2 — refonte draconique (PROPOSITION)", ["UI/icones_v2/export/_planche.png", "UI/icones_v2/export/icon_*[!6].png"], True),
    ("Sources des icônes V2 (SVG)", ["UI/icones_v2/source/*.svg"], False),
    ("Icônes V1 sauvegardées", ["ARCHIVES/icones_v1_2026-12-17/blender_icones/*.png"], False),
    ("Icônes du jeu (Blender)", ["blender/icones/*.png"], True),
    ("Ressources d'interface V2", ["blender/interface_v2/ressources/*.png"], True),
    ("Icônes des maquettes", ["tools/maquettes/build/icones/*.png"], True),
    ("Portraits des dragons", ["blender/portraits/dragons/*.png"], True),
    ("Portraits des lézards", ["blender/portraits/lezards/*.png"], True),
    ("Portraits des objets", ["blender/portraits/objets/*.png"], True),
    ("Maquettes d'origine", ["REFERENCES/maquettes/*.*"], True),
    ("Maquettes phase 8", ["REFERENCES/maquettes_phase8/*.png", "REFERENCES/maquettes_phase8/*.jpg"], True),
    ("Maquettes phase 9 (V2)", ["REFERENCES/maquettes_phase9/v2/*.png", "REFERENCES/maquettes_phase9/v2/*/*.png"], True),
    ("Tests d'outils (chaîne HTML → PNG)", ["OUTILS_TEST/**/*.png", "OUTILS_TEST/**/*.svg"], False),
    ("Captures réelles récentes", ["SUIVI_VISUEL/**/*.jpg", "SUIVI_VISUEL/**/*.png"], True),
]
GROUPES_SONS = [
    ("Sons originaux des dragons", ["blender/sons/*.wav"]),
    ("Sons originaux de la Force", ["blender/force/*.wav"]),
]
IMAGES = {".png", ".jpg", ".jpeg", ".svg"}


def lien(rel: str, brut: bool) -> str:
    chemin = quote(f"{RACINE_DEPOT}/{rel}")
    if brut:
        return f"https://raw.githubusercontent.com/{DEPOT}/{quote(BRANCHE, safe='')}/{chemin}".replace("%2F", "/")
    return f"https://github.com/{DEPOT}/blob/{BRANCHE}/{chemin}"


def fichiers(motifs: list[str]) -> list[Path]:
    vus: dict[Path, None] = {}
    for m in motifs:
        for p in sorted(ICI.glob(m)):
            if p.is_file() and "POUR_CHATGPT" not in p.parts:
                vus[p] = None
    return list(vus)


def planche(titre: str, liste: list[Path], nom: str) -> Path | None:
    imgs = [p for p in liste if p.suffix.lower() in {".png", ".jpg", ".jpeg"}][:48]
    if not imgs:
        return None
    case, lab, cols = 192, 18, 8
    lignes = (len(imgs) + cols - 1) // cols
    feuille = Image.new("RGB", (cols * case, lignes * (case + lab) + 30), (32, 24, 16))
    d = ImageDraw.Draw(feuille)
    propre = unicodedata.normalize("NFKD", titre).encode("ascii", "ignore").decode()
    d.text((8, 8), f"{propre} - {len(imgs)} images", fill=(255, 200, 90))
    for i, p in enumerate(imgs):
        try:
            im = Image.open(p).convert("RGBA")
        except Exception:
            continue
        im.thumbnail((case - 8, case - 8))
        fond = Image.new("RGBA", im.size, (70, 55, 40, 255))
        fond.alpha_composite(im)
        x, y = (i % cols) * case, 30 + (i // cols) * (case + lab)
        feuille.paste(fond.convert("RGB"), (x + (case - im.width) // 2, y + (case - im.height) // 2))
        d.text((x + 4, y + case), p.stem[:30], fill=(230, 220, 200))
    cible = SORTIE / "planches" / f"{nom}.jpg"
    cible.parent.mkdir(parents=True, exist_ok=True)
    feuille.save(cible, quality=85)
    return cible


def mesure_son(p: Path) -> dict:
    r = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-i", str(p), "-af", "ebur128=peak=true", "-f", "null", "-"],
                       capture_output=True, text=True, errors="replace")
    txt = r.stderr
    def val(motif: str):
        m = re.findall(motif, txt)
        return float(m[-1]) if m else None
    dur = val(r"Duration: \d+:\d+:(\d+\.\d+)")
    return {"lufs_integre": val(r"I:\s+(-?\d+\.\d+) LUFS"), "crete_dbtp": val(r"Peak:\s+(-?\d+\.\d+) dBFS"), "duree_s": dur}


def image_son(p: Path, nom: str) -> Path:
    cible = SORTIE / "sons" / f"{nom}.png"
    cible.parent.mkdir(parents=True, exist_ok=True)
    filtre = ("[0:a]aformat=channel_layouts=mono,showwavespic=s=800x160:colors=0xffa040,format=rgb24[w];"
              "[0:a]aformat=channel_layouts=mono,showspectrumpic=s=800x240:legend=0:color=fiery:fscale=log,format=rgb24[s];"
              "[w][s]vstack=inputs=2")
    subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-i", str(p), "-filter_complex", filtre,
                    "-frames:v", "1", str(cible)], check=True)
    return cible


def main() -> int:
    SORTIE.mkdir(exist_ok=True)
    md = ["# RESSOURCES_INDEX.md — généré par `tools/index_ressources.py` (ne pas modifier à la main)", "",
          "Pour ChatGPT : ouvrir les liens **bruts** (raw) pour voir les images ; les planches contact montrent chaque",
          "famille d'un coup. Les sons ne s'écoutent pas depuis GitHub : leur fiche donne la durée, le volume",
          "(LUFS), la crête, et une image forme d'onde + spectrogramme. Pour une vraie écoute, le propriétaire",
          "télécharge le fichier et le dépose dans ChatGPT.", ""]
    for titre, motifs, avec_planche in GROUPES_IMAGES:
        liste = fichiers(motifs)
        if not liste:
            continue
        md.append(f"## {titre} ({len(liste)})")
        if avec_planche:
            nom = re.sub(r"[^a-z0-9]+", "_", unicodedata.normalize("NFKD", titre.lower()).encode("ascii", "ignore").decode()).strip("_")
            pl = planche(titre, liste, nom)
            if pl:
                rel = pl.relative_to(ICI).as_posix()
                md.append(f"Planche contact : [{rel}]({lien(rel, True)})")
        for p in liste:
            rel = p.relative_to(ICI).as_posix()
            md.append(f"- `{rel}` — [page]({lien(rel, False)}) · [brut]({lien(rel, True)})")
        md.append("")
    fiches = []
    for titre, motifs in GROUPES_SONS:
        liste = fichiers(motifs)
        if not liste:
            continue
        md.append(f"## {titre} ({len(liste)})")
        md.append("| Son | Durée (s) | LUFS intégré | Crête (dBFS) | Forme d'onde + spectre | Fichier |")
        md.append("|---|---|---|---|---|---|")
        for p in liste:
            rel = p.relative_to(ICI).as_posix()
            m = mesure_son(p)
            img = image_son(p, f"{p.parent.name}_{p.stem}").relative_to(ICI).as_posix()
            fiches.append({"fichier": rel, **m})
            md.append(f"| `{p.stem}` | {m['duree_s']} | {m['lufs_integre']} | {m['crete_dbtp']} | "
                      f"[image]({lien(img, True)}) | [brut]({lien(rel, True)}) |")
        md.append("")
    sel = ICI / "SONS" / "selection_v1.json"
    if sel.exists():
        d = json.loads(sel.read_text(encoding="utf-8"))
        md.append("## Sélection SFXMint V1 (en ligne, non téléchargée)")
        md.append("Chaque son a une page publique avec lecteur, description et licence CC0 :")
        for e in d["evenements"]:
            liens = " · ".join(f"[{s}](https://sfxmint.com/sounds/{s})" for s in e["sons"])
            md.append(f"- **{e['label']}** : {liens}")
        md.append("")
    (SORTIE / "RESSOURCES_INDEX.md").write_text("\n".join(md), encoding="utf-8")
    (SORTIE / "mesures_sons.json").write_text(json.dumps(fiches, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"Index écrit : {len(md)} lignes, {len(fiches)} sons mesurés")
    return 0


if __name__ == "__main__":
    sys.exit(main())
