"""Fabrique des éléments d'interface V3 (2026-12-17, PROPOSITION) : boutons, cases, plaques, fenêtre, bandeau, barres, fond.

Même DA que les icônes V3 : contour sombre épais, or martelé, fer forgé, cuir, émail vif, relief, rivets.
Chaque élément étirable a sa découpe 9-slice dans `decoupes.json` (SliceCenter Roblox = Rect(x0, y0, x1, y1)).
Usage : python _fabrique.py   puis   python tools/rendu_ui.py cadres_v3
"""

import json
from pathlib import Path

ICI = Path(__file__).parent
C = "#1a0b04"
DECOUPES = {}


def rr(x, y, w, h, r):
    return (f"M{x + r} {y} H{x + w - r} Q{x + w} {y} {x + w} {y + r} V{y + h - r} Q{x + w} {y + h} {x + w - r} {y + h} "
            f"H{x + r} Q{x} {y + h} {x} {y + h - r} V{y + r} Q{x} {y} {x + r} {y} Z")


def P(d, fill, f="", extra=""):
    filt = f' filter="url(#{f})"' if f else ""
    return f'<path d="{d}" fill="{fill}"{filt} {extra}/>'


def rivets(pts, r=6):
    return "".join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="#fff1b0" stroke="#5a2a04" stroke-width="2.5"/>' for x, y in pts)


def doc(w, h, corps, ombre=True):
    g = f'<g filter="url(#ombre)">{corps}</g>' if ombre else corps
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}">\n<!--KIT-->\n{g}\n</svg>\n')


E = {}

# --- Boutons d'action (Accueil, Sauvage, Acheter, Confirmer...) : cadre d'or, émail, lèvre 3D, reflet
for nom in ["or", "vert", "bleu", "rouge", "violet"]:
    w, h = 384, 136
    E[f"bouton_{nom}"] = doc(w, h,
        P(rr(10, 18, 364, 104, 34), "#3a1a04")
        + P(rr(10, 8, 364, 104, 34), C)
        + P(rr(15, 12, 354, 94, 30), "url(#or)", "relief")
        + P(rr(27, 22, 330, 72, 22), C)
        + P(rr(30, 25, 324, 66, 20), f"url(#email_{nom})", "relief_doux")
        + P(rr(42, 29, 300, 22, 11), "#fff", extra='opacity=".28"')
        + rivets([(22, 59), (362, 59)], 5))
    DECOUPES[f"bouton_{nom}"] = [56, 44, 328, 92]

# --- Cases du HUD (Index, Rebirth, Sac, Dragons...) : fer, biseau d'or, émail, écailles, griffes aux coins
for nom in ["bleu", "orange", "rouge", "vert", "or", "violet"]:
    s = 176
    griffes = "".join(P(d, "url(#ivoire)", "relief_doux", f'stroke="{C}" stroke-width="5" stroke-linejoin="round"') for d in [
        "M18 42 L12 14 L40 20 Z", "M158 42 L164 14 L136 20 Z", "M18 134 L12 162 L40 156 Z", "M158 134 L164 162 L136 156 Z"])
    E[f"case_{nom}"] = doc(s, s,
        P(rr(10, 10, 156, 156, 34), C)
        + P(rr(14, 14, 148, 148, 30), "url(#fer)", "relief")
        + P(rr(24, 24, 128, 128, 24), C)
        + P(rr(27, 27, 122, 122, 22), "url(#or)", "relief")
        + P(rr(35, 35, 106, 106, 18), C)
        + P(rr(38, 38, 100, 100, 16), f"url(#email_{nom})", "relief_doux")
        + f'<clipPath id="c{nom}"><path d="{rr(38, 38, 100, 100, 16)}"/></clipPath>'
        + f'<rect x="38" y="38" width="100" height="100" fill="url(#motif_ecailles)" opacity=".22" clip-path="url(#c{nom})"/>'
        + P(rr(46, 42, 84, 22, 11), "#fff", extra='opacity=".25"')
        + griffes)

# --- Cases du HUD ALLÉGÉES (V253, 2026-12-17, demande du propriétaire) : nouveaux fichiers case_<émail>_v2, les cases
# ci-dessus restent. Plus d'anneau de fer ni de griffes : contour sombre fin, liseré d'or mince (7 px sur 176, 4 %),
# émail sur 76 % du côté au lieu de 57 %, écailles plus discrètes, ombre plus douce (filtre local ombre_douce).
OMBRE_DOUCE = ('<defs><filter id="ombre_douce" x="-20%" y="-20%" width="140%" height="150%">'
               '<feDropShadow dx="0" dy="5" stdDeviation="5" flood-color="#160700" flood-opacity=".35"/></filter></defs>')
for nom in ["bleu", "orange", "rouge", "vert", "or", "violet"]:
    s = 176
    E[f"case_{nom}_v2"] = doc(s, s, OMBRE_DOUCE + '<g filter="url(#ombre_douce)">'
        + P(rr(10, 10, 156, 156, 30), C)
        + P(rr(13, 13, 150, 150, 27), "url(#or)", "relief")
        + P(rr(20, 20, 136, 136, 22), C, extra='opacity=".6"')
        + P(rr(21.5, 21.5, 133, 133, 21), f"url(#email_{nom})", "relief_doux")
        + f'<clipPath id="c{nom}2"><path d="{rr(21.5, 21.5, 133, 133, 21)}"/></clipPath>'
        + f'<rect x="21" y="21" width="134" height="134" fill="url(#motif_ecailles)" opacity=".13" clip-path="url(#c{nom}2)"/>'
        + P(rr(32, 26, 112, 26, 13), "#fff", extra='opacity=".2"')
        + '</g>', ombre=False)

# --- Plaque de monnaie : cuir sombre, liseré d'or, logement rond pour l'icône
E["plaque_monnaie"] = doc(480, 140,
    P(rr(58, 16, 410, 108, 44), C)
    + P(rr(62, 20, 402, 100, 40), "url(#or)", "relief")
    + P(rr(72, 29, 382, 82, 32), "url(#cuir_nuit)", "relief_doux")
    + '<circle cx="70" cy="70" r="64" fill="#1a0b04"/><circle cx="70" cy="70" r="58" fill="url(#fer)" filter="url(#relief)"/>'
    + '<circle cx="70" cy="70" r="44" fill="#1a0b04"/><circle cx="70" cy="70" r="40" fill="url(#creux)"/>'
    + rivets([(70, 18), (70, 122), (18, 70), (122, 70)], 5))
DECOUPES["plaque_monnaie"] = [150, 48, 420, 92]

# --- Pastille d'alerte (Lézards débordés)
E["pastille_alerte"] = doc(380, 84,
    P(rr(8, 8, 364, 64, 32), C) + P(rr(12, 12, 356, 56, 28), "url(#or)", "relief")
    + P(rr(20, 18, 340, 44, 22), "url(#email_rouge)", "relief_doux") + P(rr(32, 21, 316, 14, 7), "#fff", extra='opacity=".28"'))
DECOUPES["pastille_alerte"] = [40, 30, 340, 54]

# --- Fenêtre de menu : cadre de bois, parchemin, équerres de fer, griffes d'or
eq = ""
for sx, sy, tx, ty in [(1, 1, 0, 0), (-1, 1, 1024, 0), (1, -1, 0, 768), (-1, -1, 1024, 768)]:
    eq += (f'<g transform="translate({tx} {ty}) scale({sx * 1.5} {sy * 1.5})">'
           + P("M10 18 H150 V62 H62 V150 H18 Q10 150 10 142 Z", C)
           + P("M16 24 H144 V56 H56 V144 H24 Q16 144 16 136 Z", "url(#fer)", "relief")
           + rivets([(36, 40), (90, 40), (124, 40), (36, 90), (36, 124)], 6)
           + P("M26 32 L10 10 L52 24 Z", "url(#or)", "relief", f'stroke="{C}" stroke-width="5" stroke-linejoin="round"')
           + '</g>')
E["fenetre"] = doc(1024, 768,
    P(rr(16, 24, 992, 728, 44), C)
    + P(rr(22, 30, 980, 716, 40), "url(#bois)", "relief")
    + '<path d="M40 60 H984 M40 720 H984" stroke="#4a2a10" stroke-width="4" opacity=".5"/>'
    + P(rr(74, 86, 876, 606, 24), C)
    + P(rr(80, 92, 864, 594, 20), "url(#parchemin)")
    + '<rect x="80" y="92" width="864" height="594" rx="20" fill="#b8853e" filter="url(#texture)" opacity=".35"/>'
    + '<rect x="80" y="92" width="864" height="594" rx="20" fill="url(#vignette)" opacity=".45"/>'
    + eq)
DECOUPES["fenetre"] = [232, 232, 792, 536]

# --- Bandeau de titre : ruban rouge à queues pliées, liserés d'or
E["bandeau_titre"] = doc(760, 170,
    P("M20 70 H130 V150 H20 L60 110 Z", C) + P("M26 76 H124 V144 H30 L64 110 Z", "#7a0e10", "relief_doux")
    + P("M740 70 H630 V150 H740 L700 110 Z", C) + P("M734 76 H636 V144 H730 L696 110 Z", "#7a0e10", "relief_doux")
    + P("M100 20 H660 Q676 20 676 36 V118 Q676 134 660 134 H100 Q84 134 84 118 V36 Q84 20 100 20 Z", C)
    + P("M104 26 H656 Q670 26 670 40 V114 Q670 128 656 128 H104 Q90 128 90 114 V40 Q90 26 104 26 Z", "url(#tissu_rouge)", "relief_doux")
    + '<path d="M96 40 H664 M96 114 H664" stroke="url(#or)" stroke-width="7"/>'
    + '<path d="M110 50 H650" stroke="#fff" stroke-width="10" opacity=".18" stroke-linecap="round"/>')
DECOUPES["bandeau_titre"] = [150, 20, 610, 134]

# --- Bouton de fermeture : rubis serti, croix
E["bouton_fermer"] = doc(128, 128,
    '<circle cx="64" cy="62" r="54" fill="#1a0b04"/><circle cx="64" cy="62" r="49" fill="url(#or)" filter="url(#relief)"/>'
    '<circle cx="64" cy="62" r="38" fill="#1a0b04"/><circle cx="64" cy="62" r="35" fill="url(#gemme_rouge)"/>'
    '<path d="M46 44 L82 80 M82 44 L46 80" stroke="#1a0b04" stroke-width="16" stroke-linecap="round"/>'
    '<path d="M46 44 L82 80 M82 44 L46 80" stroke="#fff6e8" stroke-width="8" stroke-linecap="round"/>')

# --- Barre de progression : cadre de fer, creux, remplissage d'or séparé
E["barre_cadre"] = doc(640, 84,
    P(rr(8, 10, 624, 60, 30), C) + P(rr(12, 14, 616, 52, 26), "url(#fer)", "relief")
    + P(rr(22, 22, 596, 36, 18), "url(#creux)") + rivets([(34, 40), (606, 40)], 5))
DECOUPES["barre_cadre"] = [40, 40, 600, 44]
E["barre_remplissage"] = doc(596, 36,
    P(rr(0, 0, 596, 36, 18), "url(#email_or)", "relief_doux") + P(rr(10, 4, 576, 10, 5), "#fff", extra='opacity=".45"')
    + "".join(f'<path d="M{x} 0 L{x - 16} 36" stroke="#fff3a0" stroke-width="8" opacity=".25"/>' for x in range(40, 596, 48)), ombre=False)
DECOUPES["barre_remplissage"] = [18, 18, 578, 18]

# --- Case d'objet par rareté (sac, index)
for nom, cadre, gem in [("commune", "url(#fer)", "verre"), ("rare", "url(#email_bleu)", "gemme_cyan"),
                        ("epique", "url(#email_violet)", "gemme_violette"), ("legendaire", "url(#or)", "gemme_rouge")]:
    E[f"case_objet_{nom}"] = doc(176, 176,
        P(rr(10, 10, 156, 156, 26), C) + P(rr(14, 14, 148, 148, 22), cadre, "relief")
        + P(rr(28, 28, 120, 120, 14), C) + P(rr(31, 31, 114, 114, 12), "url(#creux)")
        + '<circle cx="146" cy="30" r="18" fill="#1a0b04"/>' + f'<circle cx="146" cy="30" r="13" fill="url(#{gem})"/>')
    DECOUPES[f"case_objet_{nom}"] = [40, 40, 136, 136]

# --- Onglets
E["onglet_actif"] = doc(256, 100, P("M14 92 V36 Q14 12 38 12 H218 Q242 12 242 36 V92 Z", C)
                        + P("M19 92 V38 Q19 17 40 17 H216 Q237 17 237 38 V92 Z", "url(#email_or)", "relief_doux")
                        + P(rr(34, 22, 188, 16, 8), "#fff", extra='opacity=".3"'))
E["onglet_inactif"] = doc(256, 100, P("M14 92 V36 Q14 12 38 12 H218 Q242 12 242 36 V92 Z", C)
                          + P("M19 92 V38 Q19 17 40 17 H216 Q237 17 237 38 V92 Z", "url(#cuir_nuit)", "relief_doux")
                          + '<path d="M22 38 Q22 20 40 20 H216 Q234 20 234 38" fill="none" stroke="url(#or)" stroke-width="5"/>')
DECOUPES["onglet_actif"] = DECOUPES["onglet_inactif"] = [48, 40, 208, 92]

# --- Bulle de conseil : parchemin entre deux rouleaux
E["bulle_conseil"] = doc(780, 230,
    P("M70 34 H710 V196 H70 Z", C) + P("M76 40 H704 V190 H76 Z", "url(#parchemin)", "relief_doux")
    + "".join(P(rr(x, 14, 44, 202, 22), C) + P(rr(x + 4, 18, 36, 194, 18), "url(#bois)", "relief")
              + P(rr(x - 4, 8, 52, 22, 11), "url(#or)", "relief") + P(rr(x - 4, 200, 52, 22, 11), "url(#or)", "relief")
              for x in [40, 696]))
DECOUPES["bulle_conseil"] = [120, 60, 660, 170]

# --- Fond de menu : cuir sombre texturé, écailles discrètes, vignette (sans ombre)
E["fond_menu"] = doc(1024, 1024,
    '<rect width="1024" height="1024" fill="url(#cuir_nuit)"/>'
    '<rect width="1024" height="1024" fill="#000" filter="url(#texture)" opacity=".9"/>'
    '<rect width="1024" height="1024" fill="url(#motif_ecailles)" opacity=".07"/>'
    '<rect width="1024" height="1024" fill="url(#vignette)"/>', ombre=False)

for nom, contenu in E.items():
    (ICI / f"{nom}.svg").write_text(contenu, encoding="utf-8", newline="\n")
(ICI.parent / "decoupes.json").write_text(json.dumps(
    {"$description": "SliceCenter Roblox (Rect x0,y0,x1,y1 en pixels de l'image) pour chaque élément étirable. PROPOSITION 2026-12-17.",
     **DECOUPES}, ensure_ascii=False, indent=1), encoding="utf-8")
print(len(E), "éléments écrits")
