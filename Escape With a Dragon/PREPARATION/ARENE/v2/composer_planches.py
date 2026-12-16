# -*- coding: utf-8 -*-
"""Arène v2 — mise en page des rendus Blender (PROVISOIRE).

1. Ajoute un bandeau « MAQUETTE PROVISOIRE — rendu Blender, pas une capture du jeu » + légende sur chaque vue du Colisée.
2. Assemble la planche des 8 emblèmes de rang (deux propositions de noms).
3. Assemble une planche-contact des vues du Colisée.
Entrées : v2/brut/*.png (rendus Blender non annotés). Sorties : v2/*.png. Aucune ressource externe (polices Windows).

Usage : python composer_planches.py
"""
import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

ICI = os.path.dirname(os.path.abspath(__file__))
BRUT = os.path.join(ICI, "brut")
FONTS = "C:/Windows/Fonts/"


def police(f, t):
    return ImageFont.truetype(FONTS + f, t)


TITRE, UI, TEXTE = "georgiab.ttf", "segoeuib.ttf", "segoeui.ttf"
MENTION = "MAQUETTE PROVISOIRE · rendu Blender hors jeu, PAS une capture du jeu · rien n'est intégré · 1 unité = 1 stud"

VUES = [
    ("aerienne", "Vue aérienne d'ensemble",
     "Colisée Ø 140 (emprise 150 × 190 avec le parvis) · 4 tours h 44 · gueule d'entrée au sud · loge au nord · allée vers le village"),
    ("entree", "L'entrée-gueule vue depuis l'allée",
     "Porte d'Honneur : passage 20 × 13 dans la gueule · langue = tapis rouge · 2 dragons gardiens (modèle Hydre de la phase 3, pierre)"),
    ("piste", "Depuis la piste vers les gradins",
     "Piste Ø 72, runes Ø 56 et Ø 24 · vrais modèles phase 3 : Braisillon contre Orageante · couronne cyan = Reflet (IA) · cercle rouge = télégraphe"),
    ("loge", "La loge des Champions (tribune nord)",
     "Loge 30 × 16, plancher à 14 studs · dais, trône et trophées de saison · statues des Maîtres primordiaux de fin de saison"),
    ("depuis_loge", "Depuis la loge vers la piste et la gueule",
     "Point de vue des spectateurs et de la caméra « tribune » du mode spectateur · 7 rangs de gradins, 817 silhouettes stylisées"),
]


def bandeau(img, titre, legende):
    w, h = img.size
    d = ImageDraw.Draw(img, "RGBA")
    d.rectangle([0, 0, w, 58], fill=(20, 8, 6, 205))
    d.text((22, 8), titre, font=police(TITRE, 34), fill=(255, 214, 120))
    tw = d.textlength("Colisée des Blasons", font=police(UI, 22))
    d.text((w - tw - 22, 16), "Colisée des Blasons", font=police(UI, 22), fill=(240, 220, 200))
    d.rectangle([0, h - 70, w, h], fill=(20, 8, 6, 205))
    d.text((22, h - 64), legende, font=police(TEXTE, 21), fill=(245, 235, 220))
    d.text((22, h - 34), MENTION, font=police(UI, 19), fill=(255, 190, 70))
    return img


def vues():
    faites = []
    for nom, titre, leg in VUES:
        src = os.path.join(BRUT, f"colisee_{nom}.png")
        if not os.path.exists(src):
            continue
        img = Image.open(src).convert("RGB")
        bandeau(img, titre, leg).save(os.path.join(ICI, f"colisee_{nom}.png"))
        faites.append(nom)
    if faites:
        W, H = 1600, 990
        planche = Image.new("RGB", (W, H), (24, 12, 10))
        d = ImageDraw.Draw(planche)
        d.text((24, 12), "Colisée des Blasons — maquette artistique 3D (PROVISOIRE)", font=police(TITRE, 34), fill=(255, 214, 120))
        tw, th = 776, 436
        for i, nom in enumerate(faites[:4]):
            im = Image.open(os.path.join(BRUT, f"colisee_{nom}.png")).convert("RGB").resize((tw, th), Image.LANCZOS)
            x, y = 16 + (i % 2) * (tw + 16), 62 + (i // 2) * (th + 8)
            planche.paste(im, (x, y))
            d.rectangle([x, y, x + tw, y + 30], fill=(20, 8, 6))
            d.text((x + 10, y + 3), dict((n, t) for n, t, _ in VUES)[nom], font=police(UI, 19), fill=(255, 214, 120))
        d.text((24, H - 30), MENTION, font=police(UI, 18), fill=(255, 190, 70))
        planche.save(os.path.join(ICI, "colisee_planche_vues.png"))


RANGS = [
    ("1_bronze", "Bronze", "Écuyer de bronze", (176, 104, 52)),
    ("2_argent", "Argent", "Chevalier d'argent", (200, 205, 215)),
    ("3_or", "Or", "Baron d'or", (255, 196, 70)),
    ("4_emeraude", "Émeraude", "Comte d'émeraude", (60, 220, 120)),
    ("5_saphir", "Saphir", "Duc de saphir", (90, 150, 255)),
    ("6_rubis", "Rubis", "Prince de rubis", (255, 70, 80)),
    ("7_champion_draconique", "Champion draconique", "Roi-dragon", (255, 140, 40)),
    ("8_maitre_primordial", "Maître primordial", "Empereur primordial", (190, 140, 255)),
]
AJOUTS = ["écu, 3 écailles", "+ ailes, griffe", "+ tête de dragon, rubis", "+ cornes, émeraude",
          "+ couronne, saphir, étoiles", "+ flammes, couronne 5 pointes", "+ crâne cornu, épées, lauriers", "+ halo runique, 4 ailes, œil"]
SEUILS = ["0", "1 025", "1 075", "1 125", "1 175", "1 225", "1 290", "1 360"]


def emblemes():
    W, H = 1600, 900
    fond = Image.new("RGB", (W, H), (30, 10, 10))
    d = ImageDraw.Draw(fond, "RGBA")
    for y in range(H):  # dégradé rouge royal
        t = y / H
        d.line([(0, y), (W, y)], fill=(int(70 - 40 * t), int(14 - 6 * t), int(16 - 6 * t)))
    d.text((30, 18), "Arène des blasons — les 8 emblèmes de rang", font=police(TITRE, 40), fill=(255, 214, 120))
    d.text((32, 70), "Rendus 3D Blender originaux (facettes) · la matière monte et chaque palier ajoute un ornement · "
           "seuils de points PROVISOIRES", font=police(TEXTE, 20), fill=(240, 220, 200))
    cw, ch = 380, 362
    for i, (cle, nom, titre, coul) in enumerate(RANGS):
        x, y = 20 + (i % 4) * (cw + 15), 108 + (i // 4) * (ch + 8)
        d.rounded_rectangle([x, y, x + cw, y + ch], 18, fill=(0, 0, 0, 90), outline=(*coul, 255), width=3)
        src = os.path.join(BRUT, f"embleme_{cle}.png")
        if os.path.exists(src):
            em = Image.open(src).convert("RGBA").resize((262, 262), Image.LANCZOS)
            ombre = Image.new("RGBA", em.size, (0, 0, 0, 0))
            ombre.putalpha(em.split()[3].point(lambda a: int(a * 0.55)))
            ombre = ombre.filter(ImageFilter.GaussianBlur(8))
            fond.paste(ombre, (x + 59 + 6, y + 2 + 8), ombre)
            fond.paste(em, (x + 59, y + 2), em)
        d.text((x + 14, y + 10), str(i + 1), font=police(TITRE, 30), fill=(*coul, 255))
        tw = d.textlength(nom, font=police(TITRE, 28))
        d.text((x + (cw - tw) / 2, y + 258), nom, font=police(TITRE, 28), fill=(*coul, 255))
        t2 = "« " + titre + " »"
        tw = d.textlength(t2, font=police(UI, 20))
        d.text((x + (cw - tw) / 2, y + 294), t2, font=police(UI, 20), fill=(245, 235, 220))
        t3 = f"dès {SEUILS[i]} pts · {AJOUTS[i]}"
        tw = d.textlength(t3, font=police(TEXTE, 16))
        d.text((x + (cw - tw) / 2, y + 326), t3, font=police(TEXTE, 16), fill=(220, 200, 185))
    d.text((30, H - 30), "Noms : grand = matière (README) · « petit » = titre noble (RC_10 : Écuyer, Chevalier, Baron, Duc, "
           "Roi-dragon ; ajoutés : Comte, Prince, Empereur) · MAQUETTE PROVISOIRE, hors jeu",
           font=police(UI, 17), fill=(255, 190, 70))
    fond.save(os.path.join(ICI, "emblemes_8_rangs.png"))


if __name__ == "__main__":
    vues()
    emblemes()
    print("planches écrites dans", ICI)
