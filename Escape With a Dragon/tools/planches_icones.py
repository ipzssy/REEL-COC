"""Planches de livraison des icônes V4 (2026-12-18) : collection numérotée, avant/après, lisibilité 32/48/64/128 px.
Usage : python tools/planches_icones.py   (depuis « Escape With a Dragon »). Sorties : UI/icones_v4/export/_*.png
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ICI = Path(__file__).resolve().parent.parent
V3 = ICI / "UI" / "icones_v3" / "export"
V4 = ICI / "UI" / "icones_v4" / "export"

# clé -> (nom affiché, clé de l'icône utilisée AVANT pour cette fonction, ou None)
NOMS = {
    "coin": ("Argent", "coin"), "backpack": ("Sac à dos", "backpack"), "dragon": ("Dragons", "dragon"),
    "lizard": ("Lézards", "lizard"), "egg": ("Œufs", "egg"), "upgrade": ("Améliorations", "upgrade"),
    "mount": ("Monture", "mount"), "rebirth": ("Renaissance", "rebirth"), "index": ("Index", "index"),
    "arena": ("Arène", "strength"), "home": ("Accueil", "home"), "wild": ("Zone sauvage", "wild"),
    "settings": ("Réglages", "settings"), "strength": ("Force", "strength"), "speedPlayer": ("Vitesse joueur", "speedPlayer"),
    "speedLizard": ("Vitesse lézards", "speedLizard"), "speed": ("Vitesse", "speed"), "orb": ("Orbes", "orb"),
    "incubation": ("Incubation", "egg"), "fusion": ("Fusion", "fusion"), "chance": ("Chance", "sparkle"),
    "production": ("Production", "dragon"), "reward": ("Récompenses", None), "medal": ("Médailles", None),
    "friends": ("Compagnons", "friends"), "stats": ("Détails / quêtes", "stats"), "roll": ("Roll", "roll"),
    "sparkle": ("Étoile / bonus", "sparkle"), "lock": ("Verrou", "lock"), "day": ("Jour", "day"), "night": ("Nuit", "night"),
}
CHANGEES = ["arena", "incubation", "chance", "production", "reward", "medal", "friends", "stats", "fusion"]


def police(t):
    for f in ["C:/Windows/Fonts/seguibl.ttf", "C:/Windows/Fonts/segoeuib.ttf", "C:/Windows/Fonts/arialbd.ttf"]:
        if Path(f).exists():
            return ImageFont.truetype(f, t)
    return ImageFont.load_default()


def icone(d: Path, cle: str, t: int) -> Image.Image:
    im = Image.open(d / f"icon_{cle}.png").convert("RGBA")
    return im.resize((t, t), Image.LANCZOS)


def collection():
    case, col = 230, 8
    cles = list(NOMS)
    lignes = (len(cles) + col - 1) // col
    f = Image.new("RGBA", (case * col, case * lignes + 70), (34, 24, 16, 255))
    d = ImageDraw.Draw(f)
    d.text((20, 18), "Escape With a Dragon — icônes V4 (finalisation 2026-12-18)", font=police(30), fill="#ffd36b")
    for i, k in enumerate(cles):
        x, y = (i % col) * case, (i // col) * case + 70
        f.alpha_composite(icone(V4, k, 160), (x + 35, y + 8))
        d.text((x + 10, y + 6), str(i + 1), font=police(24), fill="#ffffff")
        nom = NOMS[k][0] + (" ★" if k in CHANGEES else "")
        w = d.textlength(nom, font=police(20))
        d.text((x + (case - w) / 2, y + 180), nom, font=police(20), fill="#f4e4c0")
    f.save(V4 / "_collection_numerotee.png")


def avant_apres():
    case = 200
    f = Image.new("RGBA", (case * len(CHANGEES), case * 2 + 110), (34, 24, 16, 255))
    d = ImageDraw.Draw(f)
    d.text((14, 10), "AVANT (V3)", font=police(26), fill="#c9b48a")
    d.text((14, case + 60), "APRÈS (V4)", font=police(26), fill="#ffd36b")
    for i, k in enumerate(CHANGEES):
        x = i * case
        av = NOMS[k][1]
        if av:
            f.alpha_composite(icone(V3, av, 150), (x + 25, 45))
        else:
            d.text((x + 50, 100), "aucune", font=police(22), fill="#8a7a5a")
        f.alpha_composite(icone(V4, k, 150), (x + 25, case + 95))
        w = d.textlength(NOMS[k][0], font=police(18))
        d.text((x + (case - w) / 2, case * 2 + 82), NOMS[k][0], font=police(18), fill="#f4e4c0")
    f.save(V4 / "_avant_apres.png")


def lisibilite():
    tailles, marge = (32, 48, 64, 128), 14
    larg = sum(tailles) + marge * 5 + 170
    haut = 128 + 16
    cles = list(NOMS)
    moitie = (len(cles) + 1) // 2
    f = Image.new("RGBA", (larg * 4, haut * moitie), (0, 0, 0, 255))
    d = ImageDraw.Draw(f)
    for i, k in enumerate(cles):
        cx, cy = (i // moitie) * larg * 2, (i % moitie) * haut
        for j, fond in enumerate([(32, 24, 40, 255), (226, 214, 190, 255)]):
            bloc = Image.new("RGBA", (larg, haut), fond)
            bd = ImageDraw.Draw(bloc)
            bd.text((8, 8), NOMS[k][0], font=police(17), fill="#ffffff" if j == 0 else "#2a1a0a")
            x = 170
            for t in tailles:
                bloc.alpha_composite(icone(V4, k, t), (x, (haut - t) // 2))
                x += t + marge
            f.paste(bloc, (cx + j * larg, cy))
    f.save(V4 / "_lisibilite_32_48_64_128.png")


def controle():
    """Transparence aux coins, marges (boîte occupée) : chiffres pour le rapport."""
    for k in NOMS:
        im = Image.open(V4 / f"icon_{k}_256.png").convert("RGBA")
        coins = [im.getpixel(p)[3] for p in [(0, 0), (255, 0), (0, 255), (255, 255)]]
        b = im.getchannel("A").point(lambda a: 255 if a > 24 else 0).getbbox()
        occ = max(b[2] - b[0], b[3] - b[1]) / 256
        alerte = "" if max(coins) == 0 and 0.75 <= occ <= 1.0 else "  <-- à vérifier"
        print(f"{k:12s} coins alpha={max(coins)} occupation={occ:.0%}{alerte}")


collection()
avant_apres()
lisibilite()
controle()
print("planches écrites dans", V4)
