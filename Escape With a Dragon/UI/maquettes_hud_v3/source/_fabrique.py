"""Maquettes HUD V3 (2026-12-17, PROPOSITION) : PC 1920×1080, téléphone 1688×780 (844×390 ×2), menu ouvert PC.

Composées avec les PNG de UI/icones_v3 et UI/cadres_v3 ; découpes 9-slice de UI/cadres_v3/decoupes.json appliquées en CSS
(border-image), comme le fera SliceCenter dans Roblox. Fond : capture réelle du jeu (biome 1, sans HUD).
Le contenu reprend le HUD actuel (Hud.luau) : mêmes éléments, mêmes places ; seul l'habillage change.
Usage : python _fabrique.py   puis   python tools/rendu_ui.py maquettes_hud_v3
"""

import json
from pathlib import Path

from PIL import Image

ICI = Path(__file__).parent
UI = ICI.parent.parent
DEC = json.loads((UI / "cadres_v3" / "decoupes.json").read_text(encoding="utf-8"))
I = "../../icones_v3/export/icon_{}.png"
K = "../../cadres_v3/export/{}.png"
FOND = "../../../CAPTURES/cq_v10_final/biomes/jour/b01_3_jour_trois_quarts.jpg"
PORTRAIT = "../../../blender/portraits/dragons/{}.png"


def neuf(nom, ech=1.0):
    """Style CSS 9-slice d'un élément de cadres_v3 (ech = échelle des bords)."""
    w, h = Image.open(UI / "cadres_v3" / "export" / f"{nom}.png").size
    x0, y0, x1, y1 = DEC[nom]
    t, r, b, l = y0, w - x1, h - y1, x0
    return (f"border-style:solid;border-image:url({K.format(nom)}) {t} {r} {b} {l} fill / "
            f"{t * ech:.0f}px {r * ech:.0f}px {b * ech:.0f}px {l * ech:.0f}px stretch;")


CSS = """<style>
*{box-sizing:border-box;margin:0;padding:0}
body{width:%(W)dpx;height:%(H)dpx;overflow:hidden;position:relative;font-family:'Segoe UI Black','Arial Black',sans-serif;
 background:url(%(fond)s) center/cover}
.a{position:absolute}
.t{color:#fff;paint-order:stroke fill;-webkit-text-stroke:var(--c,7px) #1a0b04;letter-spacing:.5px;white-space:nowrap}
.case{position:absolute;background:url(%(case)s) center/100%% 100%%}
.case img{position:absolute;left:14%%;top:10%%;width:72%%;height:72%%;filter:drop-shadow(0 4px 3px rgba(0,0,0,.5))}
.case .t{position:absolute;left:50%%;bottom:-4%%;transform:translateX(-50%%)}
.roblox{position:absolute;border:3px dashed rgba(255,255,255,.55);border-radius:18px;color:rgba(255,255,255,.8);
 font:600 18px 'Segoe UI',sans-serif;display:flex;align-items:center;justify-content:center;background:rgba(0,0,0,.18)}
.note{position:absolute;right:12px;bottom:8px;font:600 16px 'Segoe UI',sans-serif;color:#fff;background:rgba(0,0,0,.55);
 padding:4px 10px;border-radius:8px}
</style>"""


def page(W, H, corps, titre):
    return (f'<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8"><meta name="taille" content="{W}x{H}">'
            f"<title>{titre}</title>" + CSS % {"W": W, "H": H, "fond": FOND, "case": K.format("case_bleu")}
            + f"</head><body>{corps}<div class=\"note\">MAQUETTE V3 — PROPOSITION · fond : capture réelle du jeu · valeurs d'exemple</div></body></html>")


def case(x, y, s, couleur, icone, label, fs):
    return (f'<div class="case" style="left:{x}px;top:{y}px;width:{s}px;height:{s}px;background-image:url({K.format("case_" + couleur)})">'
            f'<img src="{I.format(icone)}"><div class="t" style="font-size:{fs}px;--c:{fs / 4.5:.0f}px">{label}</div></div>')


def bouton(x, y, w, h, couleur, icone, label, fs, ech):
    return (f'<div class="a" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;{neuf("bouton_" + couleur, ech)}'
            f'display:flex;align-items:center;justify-content:center;gap:{fs * .3:.0f}px;padding-bottom:{h * .08:.0f}px">'
            f'<img src="{I.format(icone)}" style="width:{fs * 1.6:.0f}px;margin:-{fs:.0f}px 0">'
            f'<span class="t" style="font-size:{fs}px;--c:{fs / 5:.0f}px">{label}</span></div>')


def plaque(x, y, w, h, icone, lignes, ech):
    """Plaque de cuir à logement rond (monnaie, jour/nuit, sac)."""
    socle = h * 0.92
    html = (f'<div class="a" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;{neuf("plaque_monnaie", ech)}"></div>'
            f'<img class="a" src="{I.format(icone)}" style="left:{x + h * .5 - socle * .36:.0f}px;top:{y + h * .5 - socle * .36:.0f}px;width:{socle * .72:.0f}px">')
    return html + f'<div class="a" style="left:{x + h * 1.08:.0f}px;top:{y:.0f}px;height:{h}px;width:{w - h * 1.2:.0f}px;display:flex;flex-direction:column;justify-content:center">{lignes}</div>'


def barre(x, y, w, h, frac, ech):
    hb = h * 36 / 84
    return (f'<div class="a" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;{neuf("barre_cadre", ech)}"></div>'
            f'<div class="a" style="left:{x + h * .26:.0f}px;top:{y + h * .26:.0f}px;width:{(w - h * .52) * frac:.0f}px;height:{hb:.0f}px;{neuf("barre_remplissage", ech)}"></div>')


def hud(W, H, k, mobile=False):
    """k = échelle générale ; mobile = place des contrôles tactiles Roblox."""
    e = k * .55
    c = []
    c.append(f'<div class="roblox" style="left:{14 * k:.0f}px;top:{10 * k:.0f}px;width:{150 * k:.0f}px;height:{52 * k:.0f}px">Roblox</div>')
    # Monnaie + gain
    c.append(plaque(176 * k, 10 * k, 400 * k, 118 * k, "coin",
                    f'<div class="t" style="font-size:{46 * k:.0f}px;--c:{9 * k:.0f}px">1,93 B</div>'
                    f'<div class="t" style="font-size:{25 * k:.0f}px;--c:{6 * k:.0f}px;color:#9dff6a">+358 M /min</div>', e))
    # Alerte lézards
    c.append(f'<div class="a" style="left:{186 * k:.0f}px;top:{134 * k:.0f}px;width:{330 * k:.0f}px;height:{70 * k:.0f}px;{neuf("pastille_alerte", e)}'
             f'display:flex;align-items:center;gap:{8 * k:.0f}px;padding-left:{10 * k:.0f}px">'
             f'<img src="{I.format("lizard")}" style="width:{62 * k:.0f}px;margin:-{10 * k:.0f}px 0">'
             f'<span class="t" style="font-size:{25 * k:.0f}px;--c:{6 * k:.0f}px">Lézards débordés</span></div>')
    # Accueil / Sauvage
    mid = W / 2
    bw, bh = 290 * k, 104 * k
    c.append(bouton(mid - bw - 10 * k, 10 * k, bw, bh, "bleu", "home", "Accueil", 36 * k, e))
    c.append(bouton(mid + 10 * k, 10 * k, bw, bh, "vert", "wild", "Sauvage", 36 * k, e))
    # Jour / nuit
    jw = 410 * k
    c.append(plaque(W - jw - 14 * k, 10 * k, jw, 118 * k, "day",
                    f'<div class="t" style="font-size:{27 * k:.0f}px;--c:{6 * k:.0f}px">Nuit dans 3:43</div>'
                    f'<div style="position:relative;height:{44 * k:.0f}px"></div>', e))
    c.append(barre(W - jw + 110 * k, 70 * k, 200 * k, 40 * k, .62, e * .7))
    c.append(f'<img class="a" src="{I.format("night")}" style="left:{W - 104 * k:.0f}px;top:{56 * k:.0f}px;width:{66 * k:.0f}px">')
    # Colonnes latérales
    s = 140 * k
    c.append(case(18 * k, 224 * k, s, "bleu", "index", "Index", 28 * k))
    c.append(case(18 * k, 224 * k + s + 34 * k, s, "violet", "rebirth", "Rebirth", 28 * k))
    c.append(case(W - s - 18 * k, 224 * k, s, "vert", "mount", "Monture", 28 * k))
    c.append(case(W - s - 18 * k, 224 * k + s + 34 * k, s, "orange", "settings", "Réglages", 28 * k))
    c.append(f'<div class="a t" style="right:{s + 30 * k:.0f}px;top:{270 * k:.0f}px;font-size:{22 * k:.0f}px;--c:{5 * k:.0f}px;'
             f'background:rgba(26,11,4,.75);padding:{6 * k:.0f}px {12 * k:.0f}px;border-radius:{12 * k:.0f}px;border:{3 * k:.0f}px solid #e09a1c">Aucune</div>')
    # Force / vitesse
    c.append(f'<div class="a" style="left:{186 * k:.0f}px;top:{212 * k:.0f}px;display:flex;gap:{14 * k:.0f}px">'
             + "".join(f'<div style="display:flex;align-items:center;gap:{4 * k:.0f}px;background:rgba(26,11,4,.72);border:{3 * k:.0f}px solid #e09a1c;'
                       f'border-radius:{30 * k:.0f}px;padding:0 {14 * k:.0f}px 0 {4 * k:.0f}px;height:{50 * k:.0f}px">'
                       f'<img src="{I.format(ic)}" style="width:{58 * k:.0f}px;margin:-{8 * k:.0f}px 0">'
                       f'<span class="t" style="font-size:{24 * k:.0f}px;--c:{5 * k:.0f}px">{v}</span></div>' for ic, v in [("strength", "1 250"), ("speed", "32")])
             + "</div>")
    # Conseil
    tw, th = 640 * k, 190 * k
    c.append(f'<div class="a" style="left:{mid - tw / 2:.0f}px;top:{150 * k:.0f}px;width:{tw:.0f}px;height:{th:.0f}px;{neuf("bulle_conseil", e)}'
             f'display:flex;align-items:center;gap:{12 * k:.0f}px;padding:0 {70 * k:.0f}px">'
             f'<img src="{I.format("lizard")}" style="width:{110 * k:.0f}px">'
             f'<div style="font:700 {25 * k:.0f}px \'Segoe UI\',sans-serif;color:#3a1a06"><b style="font-family:\'Segoe UI Black\';color:#7a0e10">Conseil · Aide-le !</b><br>'
             f'Ramasse toi-même les orbes du bassin de collecte.</div></div>')
    # Sac à dos
    nb, ns = 15, 3
    sw = 520 * k
    sy = H - 330 * k
    c.append(plaque(mid - sw / 2, sy, sw, 104 * k, "backpack", "", e * .9))
    c.append(f'<div class="a t" style="left:{mid - sw / 2 + 118 * k:.0f}px;top:{sy + 14 * k:.0f}px;font-size:{24 * k:.0f}px;--c:{5 * k:.0f}px">Sac à dos</div>')
    c.append(f'<div class="a t" style="left:{mid + sw / 2 - 90 * k:.0f}px;top:{sy + 14 * k:.0f}px;font-size:{24 * k:.0f}px;--c:{5 * k:.0f}px">{ns} / {nb}</div>')
    cs = 25 * k
    for i in range(nb):
        x = mid - sw / 2 + 118 * k + i * (cs + 1.2 * k)
        cadre = "case_objet_legendaire" if i < ns else "case_objet_commune"
        c.append(f'<img class="a" src="{K.format(cadre)}" style="left:{x:.0f}px;top:{sy + 52 * k:.0f}px;width:{cs:.0f}px">')
        if i < ns:
            c.append(f'<img class="a" src="{I.format("egg")}" style="left:{x + cs * .15:.0f}px;top:{sy + 52 * k + cs * .12:.0f}px;width:{cs * .7:.0f}px">')
    # Barre de navigation
    n = [("orange", "backpack", "Sac"), ("rouge", "dragon", "Dragons"), ("vert", "lizard", "Lézards"), ("or", "egg", "Œufs"), ("violet", "upgrade", "Améliorer")]
    s = 140 * k
    g = 14 * k
    x0 = mid - (5 * s + 4 * g) / 2
    for i, (col, ic, lab) in enumerate(n):
        c.append(case(x0 + i * (s + g), H - s - 30 * k, s, col, ic, lab, 27 * k))
    if mobile:
        c.append(f'<div class="roblox" style="left:{40 * k:.0f}px;bottom:{40 * k:.0f}px;width:{230 * k:.0f}px;height:{230 * k:.0f}px;border-radius:50%">Joystick Roblox</div>')
        c.append(f'<div class="roblox" style="right:{50 * k:.0f}px;bottom:{50 * k:.0f}px;width:{170 * k:.0f}px;height:{170 * k:.0f}px;border-radius:50%">Saut Roblox</div>')
    return "".join(c)


(ICI / "hud_pc.html").write_text(page(1920, 1080, hud(1920, 1080, 1.0), "HUD V3 PC"), encoding="utf-8")
(ICI / "hud_mobile.html").write_text(page(1688, 780, hud(1688, 780, .78, True), "HUD V3 téléphone"), encoding="utf-8")

# --- Menu ouvert (PC) : fenêtre, bandeau, onglets, grille de dragons par rareté, fiche détaillée
dragons = [("Braisillon", "commune"), ("Brindeflamme", "commune"), ("Clapotin", "commune"), ("Bulleron", "rare"),
           ("Cendrillon", "rare"), ("Banquise", "rare"), ("Bourdrake", "epique"), ("CheneAncien", "epique"),
           ("Abyssea", "epique"), ("ArcTonnerre", "legendaire"), ("Aurelion", "legendaire"), ("Chronodrake", "legendaire")]
W, H = 1920, 1080
m = [f'<div class="a" style="inset:0;background:rgba(10,5,2,.55)"></div>',
     f'<div class="a" style="left:260px;top:120px;width:1400px;height:900px;{neuf("fenetre", .62)}"></div>',
     f'<div class="a" style="left:610px;top:52px;width:700px;height:156px;{neuf("bandeau_titre", .9)}display:flex;align-items:center;justify-content:center;gap:10px;padding-bottom:30px">'
     f'<img src="{I.format("dragon")}" style="width:96px;margin:-20px 0"><span class="t" style="font-size:50px;--c:10px">Mes dragons</span></div>',
     f'<img class="a" src="{K.format("bouton_fermer")}" style="left:1580px;top:110px;width:104px">']
for i, (lab, act) in enumerate([("Dragons", 1), ("Lézards", 0), ("Œufs", 0)]):
    m.append(f'<div class="a" style="left:{360 + i * 230}px;top:206px;width:220px;height:86px;background:url({K.format("onglet_actif" if act else "onglet_inactif")}) center/100% 100%;'
             f'display:flex;align-items:center;justify-content:center;padding-top:8px"><span class="t" style="font-size:30px;--c:6px">{lab}</span></div>')
for i, (nom, rar) in enumerate(dragons):
    x, y = 346 + (i % 4) * 192, 300 + (i // 4) * 220
    etoiles = {"commune": 1, "rare": 2, "epique": 3, "legendaire": 4}[rar]
    sel = 'outline:6px solid #fff3a0;outline-offset:-4px;border-radius:30px;' if i == 0 else ""
    m.append(f'<div class="a" style="left:{x}px;top:{y}px;width:176px;height:176px;background:url({K.format("case_objet_" + rar)}) center/100% 100%;{sel}">'
             f'<img src="{PORTRAIT.format(nom)}" style="position:absolute;left:22px;top:20px;width:132px;height:132px;object-fit:contain">'
             f'<div class="t" style="position:absolute;left:0;right:0;bottom:-30px;text-align:center;font-size:22px;--c:5px">{nom}</div>'
             f'<div style="position:absolute;left:24px;bottom:22px;color:#ffd54a;font-size:20px;-webkit-text-stroke:3px #1a0b04;paint-order:stroke fill">{"★" * etoiles}</div></div>')
m.append(f'<div class="a" style="left:1140px;top:300px;width:420px;height:640px;background:rgba(90,38,12,.18);border:4px solid #b8853e;border-radius:26px"></div>')
m.append(f'<img class="a" src="{K.format("case_objet_commune")}" style="left:1230px;top:312px;width:240px">')
m.append(f'<img class="a" src="{PORTRAIT.format("Braisillon")}" style="left:1262px;top:342px;width:176px">')
m.append('<div class="a t" style="left:1140px;width:420px;top:556px;text-align:center;font-size:40px;--c:8px">Braisillon</div>')
m.append('<div class="a" style="left:1140px;width:420px;top:608px;text-align:center;font:700 22px Segoe UI;color:#5a260c">Commun · Feu · niveau 3</div>')
for j, (ic, lab, val) in enumerate([("orb", "Production", "+12 orbes /min"), ("speed", "Vol", "Rapide"), ("strength", "Robustesse", "2 / 5")]):
    m.append(f'<div class="a" style="left:1170px;top:{650 + j * 62}px;display:flex;align-items:center;gap:10px">'
             f'<img src="{I.format(ic)}" style="width:56px"><span style="font:800 24px Segoe UI;color:#3a1a06">{lab} :</span>'
             f'<span style="font:900 24px Segoe UI Black;color:#7a0e10">{val}</span></div>')
m.append(bouton(1160, 846, 186, 84, "vert", "home", "Placer", 28, .5))
m.append(bouton(1356, 846, 186, 84, "violet", "fusion", "Fusion", 28, .5))
(ICI / "menu_dragons_pc.html").write_text(page(W, H, "".join(m), "Menu V3"), encoding="utf-8")
print("3 maquettes écrites")
