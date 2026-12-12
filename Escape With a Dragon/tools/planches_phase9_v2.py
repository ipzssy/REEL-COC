# -*- coding: utf-8 -*-
"""Phase 9 V2 : planches de synthèse (une par section du contrôle qualité), 1920 px de large.
Usage : python tools/planches_phase9_v2.py  (depuis « Escape With a Dragon »)."""
import glob
import os
from PIL import Image, ImageDraw, ImageFont

V2 = "REFERENCES/maquettes_phase9/v2"
OUT = V2 + "/planches"
SECTIONS = [  # (fichier, titre, motif, colonnes, légende)
    ("01_admin_telephone", "Admin téléphone : interface tactile", "admin/M*_Mobile.jpg", 3, "Rail au pouce · recherche · favoris · aperçu 3D · confirmation par appui long"),
    ("02_admin_pc", "Admin PC : lisibilité, raccourcis, aperçus 3D", "admin/[0-9]*_PC.jpg", 2, "17 modules conservés · raccourcis personnalisables · spawn des gardiens"),
    ("03_biomes_emblemes", "12 structures emblématiques", "emblemes/embleme*.png", 4, "Une par biome, dans une clairière hors du chemin des poursuites"),
    ("04_biomes", "12 biomes consécutifs", "biomes/biome??.png", 4, "Relief en strates, cascades, particules, éclairage par biome"),
    ("05_transitions", "Transitions progressives", "transitions/transition*.png", 4, "Seuils propres à chaque élément, décor mélangé sur 60 studs"),
    ("06_village", "Village, bases et carte", "village/village*.png;carte/base?.png;carte/carte.png", 3, "Place, fontaine, cascades, entrée monumentale · 4 bases de 21 emplacements · carte du monde"),
    ("07_rebirth", "12 stades visuels de Rebirth", "rebirth/rebirth_R??.png", 4, "Même capacité (21) ; vortex identique par stade, jamais vendu"),
    ("08_gardiens", "12 gardiens exclusifs", "gardiens/gardien??.png", 4, "Repos · rugissement · sommeil ; avatar pour l'échelle"),
    ("09_nids_entrainement", "Nids et station d'entraînement", "nids/*.png;entrainement/*.png", 2, "12 nids propres ; 3 concepts : le dragon vole sur place"),
    ("10_explorateurs", "Lézards explorateurs", "jeu/*.jpg;jeu/*.png", 2, "Deux rôles · bonus plafonné · équilibrage simulé"),
    ("11_chute_celeste", "Chute Céleste", "chute/chute_plan?.png", 3, "Étoile filante · traînée · onde · rareté · récupération"),
    ("12_noel", "Noël", "noel/*.png", 3, "Village, bases et biomes festifs ; mêmes chemins et collisions"),
    ("13_optimisation", "Optimisation", "optimisation/*.png", 1, "Niveaux de détail mesurés (triangles réels)"),
]

def font(sz):
    try:
        return ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", sz)
    except OSError:
        return ImageFont.load_default()

def main():
    os.makedirs(OUT, exist_ok=True)
    for nom, titre, motif, cols, leg in SECTIONS:
        fs = sorted(f for m in motif.split(";") for f in glob.glob(os.path.join(V2, m)))
        if not fs:
            print("vide :", nom)
            continue
        W, pad, top = 1920, 14, 120
        cw = (W - pad * (cols + 1)) // cols
        ims = []
        for f in fs:
            im = Image.open(f).convert("RGB")
            ims.append(im.resize((cw, int(im.height * cw / im.width)), Image.LANCZOS))
        rows = [ims[i:i + cols] for i in range(0, len(ims), cols)]
        H = top + sum(max(i.height for i in r) + pad for r in rows) + pad
        P = Image.new("RGB", (W, H), (12, 18, 34))
        d = ImageDraw.Draw(P)
        d.text((24, 20), titre, fill=(236, 242, 255), font=font(44))
        d.text((26, 74), leg + "  ·  maquettes, rien n'est intégré", fill=(140, 160, 205), font=font(24))
        y = top
        for r in rows:
            for k, im in enumerate(r):
                P.paste(im, (pad + k * (cw + pad), y))
            y += max(i.height for i in r) + pad
        P.save(os.path.join(OUT, nom + ".jpg"), quality=88)
        print(nom, len(fs))

if __name__ == "__main__":
    main()
