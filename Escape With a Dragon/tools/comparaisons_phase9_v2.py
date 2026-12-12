# -*- coding: utf-8 -*-
"""Phase 9 V2 : comparaisons avant (V1) / après (V2), une image 1920 × 640 par paire.
Usage : python tools/comparaisons_phase9_v2.py  (depuis « Escape With a Dragon »)."""
import os
from PIL import Image, ImageDraw, ImageFont

R = "REFERENCES/maquettes_phase9"
V2 = R + "/v2"
OUT = V2 + "/comparaisons"
PAIRES = [  # (nom, avant, après, légende)
    ("village", "carte/village.png", "village/village.png", "Village : maisons à colombages, tours, ruisseau, entrée monumentale"),
    ("village_noel", "carte/village_noel.png", "noel/village_noel.png", "Village de Noël : toits enneigés, guirlandes, arche déplacée"),
    ("entrainement", "carte/entrainement.png", "entrainement/entrainementA.png", "Entraînement : piste ovale → dragon qui vole sur place"),
    ("chute_celeste", "carte/chute_celeste.png", "chute/chute_plan3.png", "Chute Céleste : image fixe → cinématique en 5 plans"),
    ("explorateurs", "carte/explorateurs.png", "jeu/explorateurs_scene.png", "Lézards explorateurs : scène refaite, mêmes lézards que l'interface"),
    ("gardien06", "carte/repaire06.png", "gardiens/gardien06.png", "Gardien du volcan : dragon ordinaire → Titan de magma exclusif"),
    ("nids", "carte/nids01.png", "nids/nids_12.png", "Nids : un modèle → 12 nids propres aux biomes"),
    ("rebirth_R07", "carte/rebirth_R07.png", "rebirth/rebirth_R07.png", "Base R7 : décor signature et socles des perchoirs"),
    ("rebirth_R11", "carte/rebirth_R11.png", "rebirth/rebirth_R11.png", "Base R11 : stade final (même capacité, 21 emplacements)"),
] + [(f"transition{i:02d}", f"carte/transition{i:02d}_{i + 1:02d}.png", f"transitions/transition{i:02d}_{i + 1:02d}.png", f"Transition {i} → {i + 1} : seuil propre à l'élément") for i in (1, 5, 9)] + [
    (f"biome{i:02d}", f"carte/biome{i:02d}.png", f"emblemes/embleme{i:02d}.png", f"Biome {i} : structure emblématique") for i in (3, 7, 11)] + [
    ("admin_tel_spawn", "admin/05_spawn_Telephone.jpg", "admin/M03_spawn_Mobile.jpg", "Admin téléphone : PC rétréci → interface tactile"),
    ("admin_tel_distribution", "admin/06_distribution_Telephone.jpg", "admin/M09_distribution_Mobile.jpg", "Admin téléphone : distribution guidée au pouce"),
    ("admin_pc_spawn", "admin/05_spawn_PC.jpg", "admin/22_gardiens_PC.jpg", "Admin PC : spawn des gardiens avec aperçu 3D"),
]

def font(sz, b=True):
    try:
        return ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf" if b else "C:/Windows/Fonts/segoeui.ttf", sz)
    except OSError:
        return ImageFont.load_default()

def fit(im, w, h):
    r = min(w / im.width, h / im.height)
    return im.resize((int(im.width * r), int(im.height * r)), Image.LANCZOS)

def main():
    os.makedirs(OUT, exist_ok=True)
    faits, manque = 0, []
    for nom, a, b, leg in PAIRES:
        pa, pb = os.path.join(R, a), os.path.join(V2, b)
        if not (os.path.exists(pa) and os.path.exists(pb)):
            manque.append(nom)
            continue
        W, H, top = 1920, 640, 70
        im = Image.new("RGB", (W, H), (12, 18, 34))
        d = ImageDraw.Draw(im)
        d.text((24, 18), leg, fill=(236, 242, 255), font=font(30))
        for k, (p, lab, col) in enumerate(((pa, "AVANT (V1)", (160, 170, 195)), (pb, "APRÈS (V2)", (61, 224, 255)))):
            x0 = 16 + k * 952
            t = fit(Image.open(p).convert("RGB"), 936, H - top - 14)
            im.paste(t, (x0 + (936 - t.width) // 2, top))
            d.rounded_rectangle((x0 + 10, top + 10, x0 + 200, top + 50), 10, fill=(8, 13, 26))
            d.text((x0 + 22, top + 14), lab, fill=col, font=font(24))
        im.save(os.path.join(OUT, f"avant_apres_{nom}.jpg"), quality=90)
        faits += 1
    print(f"{faits} comparaisons ; manquantes : {manque}")

if __name__ == "__main__":
    main()
