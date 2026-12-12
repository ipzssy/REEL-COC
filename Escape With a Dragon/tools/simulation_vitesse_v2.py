# -*- coding: utf-8 -*-
"""Phase 9 V2 : simulation de vitesse (explorateurs + entraînement) AVANT toute valeur définitive.

Formules reprises de GameConfig.luau / Economy.luau (valeurs PROVISOIRES du jeu) :
  vitesse = 18 + 0,6 × niveau Vitesse ; force = 2 × niveau Force
  facteur œuf = max(0,45 ; 1 − 0,035 × max(0, poids − force × 0,5)) ; gardien = 14 + 1,6 × (biome − 1)
Propositions testées (PROVISOIRES, rien n'est intégré) :
  explorateur : +1 % (Commun) à +4 % (Primordial) + 0,15 %/niveau (niv. 20 max) ; 1 emplacement gratuit, 2 en pièces ;
                cumul plafonné à +12 % ; avec un œuf, 50 % du bonus seulement (la poursuite reste tendue)
  entraînement : +0,25 stud/s par palier d'objectifs, plafond +3 studs/s (permanent, gratuit)
Usage : python tools/simulation_vitesse_v2.py <image_sortie.png>
"""
import sys
from PIL import Image, ImageDraw, ImageFont

EGG_KG = 11  # œuf « Grand » (le plus lourd couramment ramené ; « Gros » = 16 kg, 4 %)

def carry(weight, force_lvl):
    return max(0.45, 1 - 0.035 * max(0, weight - force_lvl))  # force × 0,5 = niveau de Force

def profils(i):
    """Niveaux atteignables à l'arrivée au biome i (hypothèses prudentes, joueur gratuit sans achat)."""
    gratuit = dict(vit=min(30, 2 * (i - 1)), force=min(50, 2 * (i - 1) + 1), compagnons=0.04 + 0.01 * i,
                   expl=min(0.12, 0.02 + 0.008 * i) if i >= 2 else 0.0, entr=min(3.0, 0.25 * i))
    avance = dict(vit=30, force=50, compagnons=0.30, expl=0.12, entr=3.0)
    return gratuit, avance

def vitesse(p, egg=True, expl=True, entr=True):
    v = (18 + 0.6 * p["vit"]) * (1 + p["compagnons"])
    if expl:
        v *= 1 + p["expl"] * (0.5 if egg else 1.0)
    if entr:
        v += p["entr"]
    if egg:
        v *= carry(EGG_KG, p["force"])
    return v

def main(out):
    rows = []
    for i in range(1, 13):
        g, a = profils(i)
        gardien = 14 + 1.6 * (i - 1)
        rows.append((i, gardien, vitesse(g, True, False, False), vitesse(g, True, True, True), vitesse(a, True, True, True), vitesse(a, False, True, True)))
    print("| Biome | Gardien | Gratuit actuel (œuf) | Gratuit + explorateurs + entraînement (œuf) | Avancé (œuf) | Avancé (sans œuf) |")
    print("|---|---|---|---|---|---|")
    for r in rows:
        print("| %d | %.1f | %.1f | %.1f | %.1f | %.1f |" % r)
    W, H = 1600, 900
    im = Image.new("RGB", (W, H), (11, 17, 34))
    d = ImageDraw.Draw(im)
    try:
        f = ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", 26); fs = ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 20)
    except OSError:
        f = fs = ImageFont.load_default()
    d.text((60, 30), "Équilibrage de vitesse avec un œuf Grand (11 kg) — simulation PROVISOIRE", fill=(232, 238, 255), font=f)
    x0, y0, x1, y1 = 120, 110, 1090, 820
    vmin, vmax = 10, 60
    Y = lambda v: y1 - (v - vmin) / (vmax - vmin) * (y1 - y0)
    X = lambda i: x0 + (i - 1) / 11 * (x1 - x0)
    for v in range(10, 61, 10):
        d.line((x0, Y(v), x1, Y(v)), fill=(34, 48, 79)); d.text((70, Y(v) - 12), str(v), fill=(122, 137, 178), font=fs)
    for i in range(1, 13):
        d.text((X(i) - 6, y1 + 10), str(i), fill=(122, 137, 178), font=fs)
    d.text((x0 + 380, y1 + 40), "Biome", fill=(159, 176, 214), font=fs)
    d.text((20, y0 - 50), "studs/s", fill=(159, 176, 214), font=fs)
    series = [(1, (244, 63, 94), "Gardien du biome"), (2, (159, 176, 214), "Joueur gratuit actuel"), (3, (61, 224, 255), "Gratuit + explorateurs + entraînement"),
              (4, (251, 191, 36), "Joueur avancé (œuf)"), (5, (139, 92, 255), "Joueur avancé (sans œuf)")]
    for k, col, nom in series:
        pts = [(X(r[0]), Y(r[k])) for r in rows]
        d.line(pts, fill=col, width=5)
        for p in pts:
            d.ellipse((p[0] - 6, p[1] - 6, p[0] + 6, p[1] + 6), fill=col)
    for n, (k, col, nom) in enumerate(series):
        d.rectangle((1140, 150 + n * 50, 1170, 172 + n * 50), fill=col); d.text((1182, 146 + n * 50), nom, fill=(232, 238, 255), font=fs)
    marge = [r[3] - r[1] for r in rows]
    d.text((1140, 430), "Avance du joueur gratuit (œuf) :", fill=(232, 238, 255), font=fs)
    d.text((1140, 460), ("min %+.1f studs/s (biome %d)" % (min(marge), marge.index(min(marge)) + 1)).replace(".", ","), fill=(52, 211, 153) if min(marge) > 0 else (244, 63, 94), font=fs)
    d.text((1140, 510), ("Plafond avancé sans œuf : %.1f studs/s" % max(r[5] for r in rows)).replace(".", ","), fill=(232, 238, 255), font=fs)
    d.text((1140, 540), "(montures : plafond 60 inchangé)", fill=(122, 137, 178), font=fs)
    d.text((1140, 600), "Hypothèses : niveaux gratuits", fill=(122, 137, 178), font=fs)
    d.text((1140, 626), "≈ 2 par biome ; œuf Grand ; bonus", fill=(122, 137, 178), font=fs)
    d.text((1140, 652), "explorateurs ×0,5 avec un œuf.", fill=(122, 137, 178), font=fs)
    d.text((1140, 710), "Biomes 1-2 : écart déjà présent sans", fill=(251, 191, 36), font=fs)
    d.text((1140, 736), "explorateurs ; avec un œuf Petit (2 kg),", fill=(251, 191, 36), font=fs)
    d.text((1140, 762), "marge de +4,5 et +5,6 studs/s.", fill=(251, 191, 36), font=fs)
    im.save(out)

if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "equilibrage.png")
