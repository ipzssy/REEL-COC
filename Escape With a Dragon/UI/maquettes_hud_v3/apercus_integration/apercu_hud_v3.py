# Aperçu (MAQUETTE, pas une capture en jeu) du HUD tel que Hud.luau + Royaume.caseV3 le construisent avec
# IconesV3.Actif = true. Mêmes formules que le code (rem, tailles, positions). Rendu par Edge sans fenêtre.
# V253 : style="leger" reproduit le cadre allégé (Royaume.LEGER, cases ET boutons Accueil / Sauvage) ; style="lourd"
# l'ancien (anneau de fer, cornières). Usage : python apercu_hud_v3.py <racine> <sortie> [nom_aperçu ...]
import subprocess, sys
from pathlib import Path

RACINE = Path(sys.argv[1]).resolve()
SORTIE = Path(sys.argv[2]).resolve()
SORTIE.mkdir(parents=True, exist_ok=True)
EDGE = r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
uri = lambda p: (RACINE / p).resolve().as_uri()
FOND = uri("CAPTURES/cq_v10_final/biomes/jour/b01_3_jour_trois_quarts.jpg")
V2 = "blender/interface_v2/ressources/"
V2NOM = dict(coin="piece", egg="oeuf", dragon="dragon", lizard="lezard", upgrade="ameliorer", rebirth="rebirth",
             index="grimoire", settings="reglages", stats="quete", backpack="sac", day="jour", night="nuit",
             home="bases", wild="sauvage", mount="monture")
ECRANS = dict(PC=(100, 56.25), Phone=(79.6, 36.8))
EMAUX = dict(bleu=("9ae8ff", "3aa8f0", "1c56b8"), vert=("c4ffa0", "5fd24a", "1f8a26"), rouge=("ffb4a0", "f2564a", "a8141e"),
             orange=("ffe0a0", "ff9a2a", "c4500a"), violet=("f0c4ff", "b46af0", "5a1eb0"), **{"or": ("fff6b0", "ffd03a", "d08a0a")})
EMAUX_HUD = dict(index="bleu", rebirth="violet", monture="vert", reglages="orange", sac="orange", dragons="rouge",
                 lezards="vert", oeufs="or", ameliorer="violet")


def page(fmt, w, h, serie, titre, style="lourd"):
    e = ECRANS[fmt]
    R = min(w / e[0], h / e[1])
    tel = fmt == "Phone"
    touche = tel
    P = lambda r: r * R
    au_moins = lambda r, pxm: max(r, pxm / R) if touche else r
    corps = lambda r: P(max(r, 1.15) if tel else max(r, 0.9))

    def icone(cle):
        if serie == "V3":
            return uri(f"UI/icones_v3/export/icon_{cle}_256.png")
        return uri(V2 + f"icone_{V2NOM[cle]}.png")

    def txt(x, y, s, taille, couleur="#fff", trait=0.13, extra=""):
        return (f'<div class="t" style="left:{x}px;top:{y}px;font-size:{taille}px;color:{couleur};'
                f'-webkit-text-stroke:{P(trait) * 2:.1f}px #2a1406;{extra}">{s}</div>')

    out = []
    topbar = 58  # hauteur de la barre Roblox (px), approximation
    hautR = topbar / R
    bas = 0.8 if tel else 1.4
    t = au_moins(5.15 if tel else 7.3, 48)
    ecart = 1.25 if tel else 1.8

    def cadre_leger(x, y, W, H, em, cote=None):
        c = cote or min(W, H)
        r, m = 0.16 * c, 0.045 * c
        return (f'<div class="a" style="left:{x}px;top:{y + 0.03 * c}px;width:{W}px;height:{H}px;border-radius:{r}px;background:rgba(42,20,6,.2)"></div>'
                f'<div class="a or" style="left:{x}px;top:{y}px;width:{W}px;height:{H}px;border-radius:{r}px;box-shadow:0 0 0 {P(0.1):.1f}px #2a1406">'
                f'<div class="a" style="left:{m}px;top:{m}px;right:{m}px;bottom:{m}px;border-radius:{r - 0.6 * m}px;'
                f'background:linear-gradient(#{em[0]},#{em[1]} 50%,#{em[2]});box-shadow:0 0 0 {P(0.05):.1f}px rgba(42,20,6,.65);overflow:hidden">'
                f'<div class="a" style="left:8%;top:{0.025 * c}px;width:84%;height:34%;border-radius:{0.06 * c}px;'
                f'background:linear-gradient(rgba(255,255,255,.38),rgba(255,255,255,0))"></div></div></div>')

    def case_legere(x, y, cle, ic, nom):
        # Royaume.LEGER : rayon 0,16, liseré d'or 0,045, contour 0,1 rem, ombre 0,03 à 80 % de transparence, icône 70 %
        em = EMAUX[EMAUX_HUD[cle]]
        T = P(t)
        s = [cadre_leger(x, y, T, T, em)]
        ti = 0.7 * T
        s.append(f'<img class="a ic" src="{icone(ic)}" style="left:{x + (T - ti) / 2}px;top:{y + 0.09 * T}px;width:{ti}px;height:{ti}px">')
        fs = corps(t * 0.2)
        s.append(f'<div class="t c" style="left:{x - P(0.5)}px;width:{T + P(1)}px;top:{y + T + 0.08 * T - fs * 1.22}px;font-size:{fs}px;'
                 f'-webkit-text-stroke:{P(0.12) * 2:.1f}px #2a1406">{nom}</div>')
        return "".join(s)

    def case(x, y, cle, ic, nom):
        if style == "leger":
            return case_legere(x, y, cle, ic, nom)
        em = EMAUX[EMAUX_HUD[cle]]
        T = P(t)
        s = []
        s.append(f'<div class="a" style="left:{x}px;top:{y + 0.05 * T}px;width:{T}px;height:{T}px;border-radius:{0.16 * T}px;background:rgba(42,20,6,.4)"></div>')
        s.append(f'<div class="a fer" style="left:{x}px;top:{y}px;width:{T}px;height:{T}px;border-radius:{0.16 * T}px;box-shadow:0 0 0 {P(0.2):.1f}px #2a1406">')
        m1 = 0.09 * T
        s.append(f'<div class="a or" style="left:{m1}px;top:{m1}px;right:{m1}px;bottom:{m1}px;border-radius:{0.12 * T}px;box-shadow:0 0 0 {P(0.12):.1f}px #2a1406">')
        m2 = 0.075 * T
        s.append(f'<div class="a" style="left:{m2}px;top:{m2}px;right:{m2}px;bottom:{m2}px;border-radius:{0.08 * T}px;'
                 f'background:linear-gradient(#{em[0]},#{em[1]} 50%,#{em[2]});box-shadow:0 0 0 {P(0.1):.1f}px #2a1406;overflow:hidden">'
                 f'<div class="a" style="left:6%;top:{0.03 * T}px;width:88%;height:38%;border-radius:{0.06 * T}px;'
                 f'background:linear-gradient(rgba(255,255,255,.4),rgba(255,255,255,0))"></div></div></div>')
        c = 0.11 * T
        for cx, cy in ((0, 0), (1, 0), (0, 1), (1, 1)):
            px_ = 0.05 * T if cx == 0 else T - 0.05 * T
            py_ = 0.05 * T if cy == 0 else T - 0.05 * T
            s.append(f'<div class="a" style="left:{px_ - c / 2}px;top:{py_ - c / 2}px;width:{c}px;height:{c}px;transform:rotate(45deg);'
                     f'border-radius:{c * 0.18}px;background:linear-gradient(#fff,#fff 50%,#8c8c8c);box-shadow:0 0 0 {P(0.12):.1f}px #2a1406"></div>')
        s.append('</div>')
        ti = 0.72 * T
        s.append(f'<img class="a ic" src="{icone(ic)}" style="left:{x + (T - ti) / 2}px;top:{y + 0.1 * T}px;width:{ti}px;height:{ti}px">')
        fs = corps(t * 0.2)
        s.append(f'<div class="t c" style="left:{x - P(0.5)}px;width:{T + P(1)}px;top:{y + T + 0.08 * T - fs * 1.22}px;font-size:{fs}px;'
                 f'-webkit-text-stroke:{P(0.13) * 2:.1f}px #2a1406">{nom}</div>')
        return "".join(s)

    # plaque argent
    xa = max(1.4, 120 / R + 0.4) if tel else 1.4
    ya = 0.8 if tel else max(4.2, hautR + 0.3)
    out.append(f'<div class="a" style="left:{P(xa)}px;top:{P(ya)}px;width:{P(11.5)}px;height:{P(4) + P(0.3)}px;border-style:solid;'
               f'border-image:url({uri(V2 + "plaque.png")}) 40 60 40 60 fill / {P(1.2)}px {P(1.8)}px stretch"></div>')
    out.append(f'<img class="a ic" src="{icone("coin")}" style="left:{P(xa + 0.4)}px;top:{P(ya + 2 - 1.55)}px;width:{P(3.1)}px">')
    out.append(txt(P(xa + 3.9), P(ya + 0.2), "1,93 B", corps(1.8)))
    out.append(txt(P(xa + 3.9), P(ya + 2.3), "+358 M /min", corps(0.98), "#8dff6a", 0.1))
    # alerte lézards
    ha = au_moins(1.9, 28)
    out.append(f'<div class="a fl" style="left:{P(xa + 0.4)}px;top:{P(ya + 4.4)}px;height:{P(ha)}px;padding:0 {P(0.7)}px 0 {P(0.25)}px;gap:{P(0.3)}px;'
               f'border-radius:{P(0.95)}px;background:linear-gradient(#ffb07a,#f2563a 50%,#a8201a);box-shadow:0 0 0 {P(0.13):.1f}px #2a1406">'
               f'<img src="{icone("lizard")}" style="width:{P(au_moins(1.6, 24))}px">'
               f'<span class="t2" style="font-size:{corps(0.85)}px">Lézards débordés</span></div>')
    # navigation
    hNav = au_moins(3.6 if tel else 4.2, 48)
    lb = 10.2 if tel else 12.6
    tt = 1.3 if tel else 1.45
    ynav = 0.7 if tel else 0.9
    x0 = w / 2 - P(2 * lb + 0.8) / 2
    for i, (nom, img, ic) in enumerate((("Accueil", "bouton_bleu", "home"), ("Sauvage", "bouton_vert", "wild"))):
        x = x0 + i * P(lb + 0.8)
        hp = P(hNav)
        if style == "leger":  # Royaume.navV3 : même cadre que les cases, icône à 78 % de la hauteur
            em = EMAUX["bleu" if i == 0 else "vert"]
            out.append(cadre_leger(x, P(ynav), P(lb), hp, em, hp))
            out.append(f'<div class="a fl c2" style="left:{x}px;top:{P(ynav)}px;width:{P(lb)}px;height:{hp}px;gap:{P(0.45)}px">'
                       f'<img class="ic" src="{icone(ic)}" style="width:{hp * 0.78}px"><span class="t2" style="font-size:{corps(tt)}px;'
                       f'-webkit-text-stroke:{P(0.11) * 2:.1f}px #2a1406">{nom}</span></div>')
            continue
        out.append(f'<div class="a fl c2" style="left:{x}px;top:{P(ynav)}px;width:{P(lb)}px;height:{hp}px;border-style:solid;'
                   f'border-image:url({uri(V2 + img + ".png")}) 52 60 60 60 fill / {hp * 52 / 150}px {hp * 60 / 150}px {hp * 60 / 150}px stretch;'
                   f'gap:{P(0.4)}px;padding-bottom:{P(0.42)}px">'
                   f'<img src="{icone(ic)}" style="width:{P(tt * 1.45)}px;margin:-{P(1)}px 0"><span class="t2" style="font-size:{corps(tt)}px;'
                   f'-webkit-text-stroke:{P(0.11) * 2:.1f}px #2a1406">{nom}</span></div>')
    # jour / nuit
    hj = 3 if tel else min(max(hautR - 0.5, 2.2), 3.2)
    lj = 16 if tel else 19
    ti = au_moins(min(2.2, hj - 0.5), 24)
    xj = w - P(1.4 + lj)
    yj = P(0.8 if tel else 0.3)
    out.append(f'<div class="a fl" style="left:{xj}px;top:{yj}px;width:{P(lj)}px;height:{P(hj)}px;padding:0 {P(0.6)}px;gap:{P(0.45)}px;'
               f'border-radius:{P(hj / 2)}px;background:#f6e7c6;box-shadow:0 0 0 {P(0.2):.1f}px #2a1406,inset 0 0 0 {P(0.34):.1f}px #f6e7c6,inset 0 0 0 {P(0.48):.1f}px #ffcf4a">'
               f'<img src="{icone("day")}" style="width:{P(ti)}px"><span style="font:700 {corps(1)}px Segoe UI;color:#2a1406">Nuit dans</span>'
               f'<span style="font:900 {corps(1.1)}px Segoe UI;color:#2a1406">3:43</span>'
               f'<div style="flex:1;height:{P(0.85)}px;border-radius:99px;background:#ead4a4;box-shadow:0 0 0 {P(0.13):.1f}px #2a1406;overflow:hidden">'
               f'<div style="width:55%;height:100%;background:#ffb300"></div></div><img src="{icone("night")}" style="width:{P(ti)}px"></div>')
    # colonnes
    yg = 6 if tel else ya + 7
    yd = 6 if tel else max(7, hautR + 175 / R)
    for i, (cle, ic, nom) in enumerate((("index", "index", "Index"), ("rebirth", "rebirth", "Rebirth"))):
        out.append(case(P(1.4), P(yg + i * (t + ecart)), cle, ic, nom))
    for i, (cle, ic, nom) in enumerate((("monture", "mount", "Monture"), ("reglages", "settings", "Réglages"))):
        out.append(case(w - P(1.4 + t), P(yd + i * (t + ecart)), cle, ic, nom))
    out.append(f'<div class="a t2" style="right:{P(1.4 + t + 0.3)}px;top:{P(yd + t * 0.4) - corps(0.78) * 0.8}px;font-size:{corps(0.78)}px;'
               f'padding:{P(0.1)}px {P(0.5)}px;background:#2a1406;border-radius:{P(0.5)}px;box-shadow:0 0 0 {P(0.11):.1f}px #e09a1c">Aucune</div>')
    # barre du bas
    larg = 5 * t + 4 * 0.8
    yb = h - P(bas - (0 if tel else 0.4)) - P(t)
    for i, (cle, ic, nom) in enumerate((("sac", "backpack", "Sac"), ("dragons", "dragon", "Dragons"), ("lezards", "lizard", "Lézards"),
                                         ("oeufs", "egg", "Œufs"), ("ameliorer", "upgrade", "Améliorer"))):
        out.append(case(w / 2 - P(larg) / 2 + i * P(t + 0.8), yb, cle, ic, nom))
    # sac à dos
    ls, hs = (23, 3.3) if tel else (28, 3.7)
    ys = h - P(bas + t + (0.8 if tel else 0.7)) - P(hs)
    xs = w / 2 - P(ls) / 2
    cases = "".join(f'<div style="flex:1;border-radius:{P(0.25)}px;box-shadow:0 0 0 {P(0.1):.1f}px #2a1406;background:{"#ffb300" if k < 3 else "#ead4a4"}"></div>' for k in range(15))
    out.append(f'<div class="a" style="left:{xs}px;top:{ys}px;width:{P(ls)}px;height:{P(hs)}px;border-radius:{P(1.3)}px;background:#f6e7c6;'
               f'box-shadow:0 0 0 {P(0.2):.1f}px #2a1406,inset 0 0 0 {P(0.34):.1f}px #f6e7c6,inset 0 0 0 {P(0.48):.1f}px #ffcf4a">'
               f'<img class="a" src="{icone("backpack")}" style="left:{P(0.5)}px;top:{P(hs / 2 - (2.6 if tel else 2.9) / 2)}px;width:{P(2.6 if tel else 2.9)}px">'
               f'<div class="a" style="left:{P(4)}px;top:{P(0.25)}px;font:400 {corps(1.1)}px \'Segoe UI Black\';color:#2a1406">Sac à dos</div>'
               f'<div class="a" style="right:{P(1)}px;top:{P(0.25)}px;font:900 {corps(1.1)}px Segoe UI;color:#2a1406">3 / 15</div>'
               f'<div class="a" style="left:{P(4)}px;right:{P(1)}px;bottom:{P(0.5)}px;height:{P(0.9)}px;display:flex;gap:{P(0.18)}px">{cases}</div></div>')
    if tel:  # zones réservées par Roblox (positions de la maquette hud_mobile, à l'échelle)
        k = w / 1688
        out.append(f'<div class="roblox" style="left:{31 * k}px;bottom:{31 * k}px;width:{179 * k}px;height:{179 * k}px;border-radius:50%">Joystick Roblox</div>')
        out.append(f'<div class="roblox" style="right:{39 * k}px;bottom:{39 * k}px;width:{133 * k}px;height:{133 * k}px;border-radius:50%">Saut Roblox</div>')
    out.append(f'<div class="roblox" style="left:{12}px;top:{8}px;width:{150 if not tel else 117 * w / 1688}px;height:{min(52, topbar - 10)}px">Roblox</div>')
    T = P(t)
    out.append(f'<div class="note">MAQUETTE (pas une capture en jeu) · {titre} · {w}×{h} · 1 rem = {R:.1f} px · case {T:.0f} px · bouton nav {P(hNav):.0f} px</div>')
    css = """*{box-sizing:border-box;margin:0;padding:0}body{position:relative;overflow:hidden;background:url(%s) center/cover}
.a{position:absolute}.fl{display:flex;align-items:center}.c2{justify-content:center}
.fer{background:linear-gradient(#f2f5f8,#a8b0bc 50%%,#4e5560)}.or{background:linear-gradient(#fff3a6,#ffc93a 50%%,#b86400)}
.t{position:absolute;color:#fff;font-family:'Segoe UI Black','Arial Black',sans-serif;paint-order:stroke fill;white-space:nowrap;line-height:1.22}
.t.c{text-align:center}.t2{color:#fff;font-family:'Segoe UI Black',sans-serif;paint-order:stroke fill;-webkit-text-stroke:3px #2a1406;white-space:nowrap}
.ic{filter:drop-shadow(0 3px 2px rgba(0,0,0,.45))}
.roblox{position:absolute;border:3px dashed rgba(255,255,255,.6);border-radius:14px;color:rgba(255,255,255,.85);font:600 15px Segoe UI;display:flex;align-items:center;justify-content:center;background:rgba(0,0,0,.18)}
.note{position:absolute;left:50%%;transform:translateX(-50%%);top:%dpx;font:700 15px Segoe UI;color:#fff;background:rgba(120,0,0,.8);padding:4px 10px;border-radius:8px;white-space:nowrap}""" % (FOND, int(h * 0.42))
    return f'<!DOCTYPE html><html><head><meta charset="utf-8"><style>{css}</style></head><body style="width:{w}px;height:{h}px">{"".join(out)}</body></html>'


CHOIX = set(sys.argv[3:])
for nom, fmt, w, h, serie, titre, style in (
    ("apercu_hud_v3_pc", "PC", 1920, 1080, "V3", "HUD V3 PC, icônes V3 téléversées", "lourd"),
    ("apercu_hud_v3_pc_repli", "PC", 1920, 1080, "V2", "HUD V3 PC, REPLI : ids V3 vides (icônes V2 actuelles)", "lourd"),
    ("apercu_hud_v3_telephone", "Phone", 1688, 780, "V3", "HUD V3 téléphone", "lourd"),
    ("apercu_hud_v3_petit_telephone", "Phone", 667, 375, "V3", "petit téléphone : minimum tactile 48 px", "lourd"),
    ("apercu_hud_v253_pc_leger", "PC", 1920, 1080, "V3", "V253 : cadres allégés + Accueil / Sauvage harmonisés", "leger"),
    ("apercu_hud_v253_telephone_leger", "Phone", 1688, 780, "V3", "V253 téléphone : cadres allégés", "leger"),
):
    if CHOIX and nom not in CHOIX:
        continue
    f = SORTIE / f"{nom}.html"
    f.write_text(page(fmt, w, h, serie, titre, style), encoding="utf8")
    import time
    png = SORTIE / (nom + ".png")
    for essai in range(4):
      subprocess.run([EDGE, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--allow-file-access-from-files",
                    f"--user-data-dir={SORTIE / '_profil_edge'}",
                    f"--window-size={w},{h}", f"--screenshot={SORTIE / (nom + '.png')}", f.as_uri()], check=True,
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
      for _ in range(20):
        if png.exists():
          break
        time.sleep(0.5)
      if png.exists():
        break
    print("rendu", nom)
