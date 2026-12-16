"""Planches de comparaison pour la collaboration visuelle (phase 3, grande livraison).
Usage : python tools/visite/comparaisons.py <dossier_sortie>
  familles.jpg        : les 93 dragons rangés par FAMILLE (une ligne par famille, du plus commun au plus rare)
  raretes.jpg         : un dragon par rareté et par famille quand il existe (lecture de la progression)
  avant_apres.jpg     : v3 (haut) / v4 (bas) sur une sélection
  mutations.jpg       : 3 dragons × 8 mutations (si blender/dragons_v4/mutations existe)
  lezards.jpg         : 60 lézards par archétype (v8 si disponible, sinon v7)
Toutes ces images sont des RENDUS BLENDER des modèles du jeu, pas des captures Roblox : l'en-tête le rappelle.
"""
import io
import json
import os
import sys

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
DR = json.load(io.open(os.path.join(ROOT, "DRAGON_DATABASE.json"), encoding="utf-8"))["dragons"]
RANGS = ["Commun", "PeuCommun", "Rare", "Epique", "Legendaire", "Mythique", "Divin", "Cosmique", "Celeste",
         "Transcendant", "Secret", "Primordial"]
FAMILLES = ["Draconet", "Quadrupede", "Behemoth", "Plume", "Cristallin", "Astral", "Wyverne", "Spectral", "Hydre",
            "Amphiptere", "Raie", "Serpentin"]
JEU = {"Draconet": "Quadrupède", "Quadrupede": "Quadrupède", "Behemoth": "Quadrupède", "Plume": "Quadrupède",
       "Cristallin": "Quadrupède", "Astral": "Quadrupède", "Wyverne": "Wyverne", "Spectral": "Wyverne",
       "Hydre": "Hydre", "Amphiptere": "Amphiptère", "Raie": "Raie", "Serpentin": "Serpentin"}
FOND, TEXTE, GRIS = (24, 22, 34), (255, 255, 255), (170, 170, 190)


def police(t):
    return ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", t)


def entete(img, texte):
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, img.width, 44], fill=(60, 20, 20))
    d.text((14, 10), texte, fill=TEXTE, font=police(22))


def vignette(src, ident, T):
    f = os.path.join(src, ident + ".png")
    if not os.path.exists(f):
        return None
    return Image.open(f).convert("RGB").resize((T, T))


def familles(src, out, T=220):
    par = {f: sorted([d for d in DR if d["archetype"] == f], key=lambda d: RANGS.index(d["rarity"])) for f in FAMILLES}
    cols = max(len(v) for v in par.values())
    G = 230
    img = Image.new("RGB", (G + cols * T, 50 + len(FAMILLES) * (T + 24)), FOND)
    entete(img, "93 dragons par famille (v4) — RENDU BLENDER des modèles du jeu, pas une capture Roblox")
    dr = ImageDraw.Draw(img)
    for r, f in enumerate(FAMILLES):
        y = 50 + r * (T + 24)
        dr.text((12, y + T // 2 - 30), f, fill=TEXTE, font=police(24))
        dr.text((12, y + T // 2 + 2), f"{len(par[f])} espèces", fill=GRIS, font=police(16))
        dr.text((12, y + T // 2 + 24), f"animations : {JEU[f]}", fill=GRIS, font=police(14))
        for c, d in enumerate(par[f]):
            v = vignette(src, d["id"], T)
            if v:
                img.paste(v, (G + c * T, y))
            dr.text((G + c * T + 6, y + T + 2), f"{d['name']} · {d['rarity']}", fill=TEXTE, font=police(13))
    img.save(os.path.join(out, "familles.jpg"), quality=88)


def raretes(src, out, T=200):
    img = Image.new("RGB", (190 + len(RANGS) * T, 50 + len(FAMILLES) * (T + 6) + 30), FOND)
    entete(img, "Progression des raretés par famille (v4) — RENDU BLENDER, pas une capture Roblox")
    dr = ImageDraw.Draw(img)
    for c, r in enumerate(RANGS):
        dr.text((190 + c * T + 6, 52), r, fill=TEXTE, font=police(16))
    for l, f in enumerate(FAMILLES):
        y = 80 + l * (T + 6)
        dr.text((10, y + T // 2 - 12), f, fill=TEXTE, font=police(20))
        for c, r in enumerate(RANGS):
            d = next((d for d in DR if d["archetype"] == f and d["rarity"] == r), None)
            v = d and vignette(src, d["id"], T)
            if v:
                img.paste(v, (190 + c * T, y))
    img.save(os.path.join(out, "raretes.jpg"), quality=88)


def avant_apres(v3, v4, out, ids, T=300):
    img = Image.new("RGB", (len(ids) * T, 50 + 2 * T + 40), FOND)
    entete(img, "Avant (v3, en haut) / après (v4, en bas) : pupilles, cornes cerclées, écailles, runes des raretés hautes")
    dr = ImageDraw.Draw(img)
    for c, i in enumerate(ids):
        for r, src in enumerate((v3, v4)):
            v = vignette(src, i, T)
            if v:
                img.paste(v, (c * T, 50 + r * T))
        d = next(d for d in DR if d["id"] == i)
        dr.text((c * T + 6, 50 + 2 * T + 8), f"{d['name']} · {d['rarity']}", fill=TEXTE, font=police(15))
    img.save(os.path.join(out, "avant_apres.jpg"), quality=88)


def mutations(src, out, T=240):
    muts = ["Normal", "Or", "Diamant", "ArcEnCiel", "Radioactif", "Galactique", "Spectral", "Astral"]
    ids = sorted({f.rsplit("_", 1)[0] for f in os.listdir(src) if f.endswith(".png")})
    img = Image.new("RGB", (170 + len(muts) * T, 80 + len(ids) * T), FOND)
    entete(img, "Mutations : palettes du jeu sur 3 dragons v4 — RENDU BLENDER (sans ornements, particules ni lumière du jeu)")
    dr = ImageDraw.Draw(img)
    for c, m in enumerate(muts):
        dr.text((170 + c * T + 8, 52), m, fill=TEXTE, font=police(18))
    for l, i in enumerate(ids):
        dr.text((10, 80 + l * T + T // 2 - 10), i, fill=TEXTE, font=police(17))
        for c, m in enumerate(muts):
            v = vignette(src, f"{i}_{m}", T)
            if v:
                img.paste(v, (170 + c * T, 80 + l * T))
    img.save(os.path.join(out, "mutations.jpg"), quality=88)


def lezards(out, T=200):
    db = json.load(io.open(os.path.join(ROOT, "LIZARD_DATABASE.json"), encoding="utf-8"))
    L = db if isinstance(db, list) else db.get("lizards", [])
    src, version = None, ""
    for v in ("lezards_v8", "lezards_v7"):
        p = os.path.join(ROOT, "blender", v, "apercus")
        if os.path.isdir(p) and os.listdir(p):
            src, version = p, v
            break
    if not src:
        return
    arch = sorted({x.get("archetype") for x in L})
    cols = max(sum(1 for x in L if x.get("archetype") == a) for a in arch)
    img = Image.new("RGB", (200 + cols * T, 50 + len(arch) * (T + 22)), FOND)
    entete(img, f"60 lézards par archétype ({version}) — RENDU BLENDER, pas une capture Roblox")
    dr = ImageDraw.Draw(img)
    for r, a in enumerate(arch):
        y = 50 + r * (T + 22)
        dr.text((10, y + T // 2 - 12), a, fill=TEXTE, font=police(20))
        for c, x in enumerate([x for x in L if x.get("archetype") == a]):
            ident = x.get("model") or x.get("id")
            v = vignette(src, x["id"], T) or vignette(src, ident, T)
            if v:
                img.paste(v, (200 + c * T, y))
            dr.text((200 + c * T + 4, y + T + 2), x.get("name", x["id"]), fill=TEXTE, font=police(12))
    img.save(os.path.join(out, "lezards.jpg"), quality=88)


if __name__ == "__main__":
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    v3 = os.path.join(ROOT, "blender", "dragons_v3", "apercus")
    v4 = os.path.join(ROOT, "blender", "dragons_v4", "apercus")
    familles(v4, out)
    raretes(v4, out)
    avant_apres(v3, v4, out, ["Brindeflamme", "Infernus", "PhenixDraconique", "Yggdrake", "TrouNoir", "AlphaDraconis"])
    m = os.path.join(ROOT, "blender", "dragons_v4", "mutations")
    if os.path.isdir(m):
        mutations(m, out)
    lezards(out)
    print("planches écrites dans", out)
