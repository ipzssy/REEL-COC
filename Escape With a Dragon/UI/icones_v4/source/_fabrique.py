"""Fabrique des icônes V4 « finalisation » (2026-12-18) : reprend TOUTES les icônes V3 (même kit, même contour #1a0b04,
même lumière en haut à gauche, même ombre portée), redessine les 3 icônes jugées faibles (friends, stats, fusion) et
ajoute les icônes de fonctions qui n'en avaient pas : arena, medal, reward, chance, production, incubation.
Coin (Argent V3 validée), egg, orb, rebirth : inchangées.
Usage : python _fabrique.py   puis   python tools/rendu_ui.py icones_v4
"""

import math
from pathlib import Path

ICI = Path(__file__).parent
V3 = ICI.parent.parent / "icones_v3" / "source" / "_fabrique.py"

# helpers et icônes V3 (sans la boucle d'écriture finale)
src = V3.read_text(encoding="utf-8")
src = src[: src.rindex("for cle, contenu in I.items():")]
ns: dict = {"__file__": str(V3)}
exec(compile(src, str(V3), "exec"), ns)
I, O, L, svg, rivets, reflet, gemme, etoile, etoile_or, C = (
    ns["I"], ns["O"], ns["L"], ns["svg"], ns["rivets"], ns["reflet"], ns["gemme"], ns["etoile"], ns["etoile_or"], ns["C"])


def cercle(cx, cy, r):
    return f"M{cx - r} {cy} A{r} {r} 0 1 0 {cx + r} {cy} A{r} {r} 0 1 0 {cx - r} {cy} Z"


def boule(cx, cy, r, g, sw=9):
    return O(cercle(cx, cy, r), f"url(#{g})", "relief_doux", sw) + reflet(cx - r * .32, cy - r * .38, r * .38, r * .2, -30, .75)


# --- Arène : bouclier rond (bois, umbo d'or) et deux épées croisées
def epee():
    return (O("M242 330 V84 L256 40 L270 84 V330 Z", "url(#fer)", sw=9)
            + L("M256 70 V320", "#e6edf2", 5, .7)
            + O("M180 330 H332 Q344 343 332 356 H180 Q168 343 180 330 Z", "url(#or)", sw=9)
            + O("M242 356 H270 V430 H242 Z", "url(#cuir)", sw=8)
            + L("M242 376 H270 M242 396 H270 M242 416 H270", C, 4, .6)
            + gemme(256, 450, 14))


I["arena"] = svg(
    O(cercle(256, 270, 160), "url(#bois)")
    + L(cercle(256, 270, 122), "url(#fer)", 14)
    + L("M256 110 V430 M96 270 H416", C, 5, .35)
    + O(cercle(256, 270, 46), "url(#or)", sw=10) + reflet(240, 252, 18, 9, -30, .7)
    + f'<g transform="rotate(-40 256 256)">{epee()}</g><g transform="rotate(40 256 256)">{epee()}</g>'
    + rivets([(256, 128), (256, 412), (114, 270), (398, 270)]),
    '<circle cx="256" cy="270" r="230" fill="url(#braise)" opacity=".3"/>')

# --- Médaille draconique : rubans rouge et bleu, disque d'or martelé, étoile gravée, laurier
I["medal"] = svg(
    O("M150 40 H226 L300 230 H226 Z", "url(#tissu_rouge)", "relief_doux", 10)
    + O("M362 40 H286 L212 230 H286 Z", "url(#tissu_bleu)", "relief_doux", 10)
    + O(cercle(256, 320, 150), "url(#or)")
    + L(cercle(256, 320, 116), "#7a3a06", 7, .7)
    + L("M150 380 Q176 440 236 456 M362 380 Q336 440 276 456", "url(#feuillage)", 14)
    + "".join(O(f"M{x} {y} q14 -18 30 -10 q-10 18 -30 10 Z", "url(#feuillage)", "", 4) for x, y in [(150, 360), (166, 398), (190, 428), (322, 360), (306, 398), (282, 428)])
    + etoile_or(256, 306, 82, 8)
    + gemme(256, 306, 18)
    + reflet(196, 246, 44, 14, -30, .55) + etoile(390, 210, 22))

# --- Récompenses : coffre au trésor ouvert, pièces et gemmes, lueur
I["reward"] = svg(
    O("M96 214 Q96 96 256 96 Q416 96 416 214 V236 H96 Z", "url(#bois)")
    + L("M150 104 V236 M362 104 V236", "url(#or)", 18)
    + O("M120 226 H392 L380 262 H132 Z", C, "", 2)
    + "".join(O(cercle(x, y, r), "url(#or)", "relief_doux", 6) for x, y, r in [(186, 244, 30), (244, 232, 34), (306, 240, 30), (350, 252, 24), (150, 256, 22)])
    + gemme(270, 214, 16, "gemme_verte") + gemme(204, 214, 13, "gemme_cyan")
    + O("M84 250 H428 V430 Q428 456 402 456 H110 Q84 456 84 430 Z", "url(#bois)")
    + L("M84 300 H428", "#5a2a04", 6, .7)
    + O("M84 250 H428 V284 H84 Z", "url(#or)", sw=8)
    + O("M138 250 H174 V456 H138 Z M338 250 H374 V456 H338 Z", "url(#or)", sw=7)
    + O("M226 284 H286 V356 Q256 378 226 356 Z", "url(#fer)", sw=8)
    + f'<circle cx="256" cy="318" r="9" fill="{C}"/>'
    + rivets([(156, 300), (156, 430), (356, 300), (356, 430)], 6)
    + etoile(420, 150, 30) + etoile(96, 160, 18),
    '<circle cx="256" cy="230" r="220" fill="url(#braise)" opacity=".55"/>')

# --- Chance : trèfle à quatre feuilles, cœur de gemme, étincelles
feuille = "M256 256 C200 236 150 196 160 150 C170 108 222 104 240 140 C252 112 300 108 308 150 C318 196 280 230 256 256 Z"
I["chance"] = svg(
    L("M262 300 Q300 400 250 470", C, 34) + L("M262 300 Q300 400 250 470", "url(#feuillage)", 18)
    + "".join(f'<g transform="rotate({a} 256 256)">' + O(feuille, "url(#feuillage)", "relief_doux", 11)
              + L("M256 250 L232 160", "#e8ffd0", 5, .55) + "</g>" for a in (0, 90, 180, 270))
    + gemme(256, 256, 26, "gemme_verte")
    + etoile(420, 96, 30) + etoile(96, 400, 22) + etoile(440, 380, 16),
    '<circle cx="256" cy="256" r="220" fill="url(#halo_cyan)" opacity=".45"/>')

# --- Production : coupe d'or d'où montent trois orbes, flèche de hausse
I["production"] = svg(
    boule(256, 112, 46, "gemme_cyan") + boule(176, 196, 38, "gemme_cyan") + boule(330, 200, 40, "gemme_cyan")
    + L("M232 250 V170 M280 250 V180 M196 262 L176 240 M318 262 L336 246", "#9ff6ff", 7, .55, 'stroke-dasharray="4 14"')
    + etoile(256, 210, 16) + etoile(206, 130, 12) + etoile(300, 148, 10)
    + O("M100 266 H412 Q404 370 316 392 L300 420 H212 L196 392 Q108 370 100 266 Z", "url(#or)")
    + L("M112 300 H400", "#7a3a06", 6, .6)
    + O("M176 420 H336 L350 462 H162 Z", "url(#fer)", sw=9)
    + gemme(256, 336, 18)
    + O("M408 140 L456 196 H428 V262 H388 V196 H360 Z", "url(#gemme_verte)", "relief_doux", 9)
    + reflet(170, 300, 40, 12, -10, .45),
    '<circle cx="256" cy="230" r="220" fill="url(#halo_cyan)" opacity=".55"/>')

# --- Incubation : œuf écailleux couvé dans un nid de paille, braises dessous
oeuf = "M256 60 C340 60 380 190 380 262 C380 340 326 384 256 384 C186 384 132 340 132 262 C132 190 172 60 256 60 Z"
I["incubation"] = svg(
    O("M70 398 Q256 330 442 398 Q470 430 430 460 Q256 500 82 460 Q42 430 70 398 Z", "url(#braise)", "", 10)
    + O("M150 440 q20 -60 50 -40 q-6 -40 30 -60 q10 50 40 40 q30 -30 50 10 q20 -20 40 20 Z", "url(#braise)", "relief_doux", 8)
    + O(oeuf, "url(#ecaille_rouge)")
    + f'<path d="{oeuf}" fill="url(#motif_ecailles)" opacity=".55"/>'
    + L("M232 150 L252 196 L230 230 L254 262", "#ffd36b", 7, .95)
    + reflet(210, 140, 34, 60, 20, .35)
    + O("M60 330 Q256 420 452 330 Q470 380 430 408 Q256 470 82 408 Q42 380 60 330 Z", "url(#bois)")
    + L("M90 360 Q180 390 250 392 M262 392 Q350 388 420 358 M80 384 Q256 440 432 384", "#f4d9a0", 6, .8)
    + L("M110 340 L170 380 M380 340 L330 384 M220 372 L260 410 M300 366 L268 410", "#5a2a04", 5, .7),
    '<circle cx="256" cy="250" r="230" fill="url(#braise)" opacity=".5"/>')

# --- Compagnons (friends) : cœur de rubis aux ailes de dragon (lien avec ses dragons compagnons)
coeur = "M256 440 C120 350 70 270 90 196 C110 128 200 112 256 176 C312 112 402 128 422 196 C442 270 392 350 256 440 Z"
aile_c = "M150 230 L20 120 Q50 170 24 204 Q80 206 64 250 Q110 248 120 288 Z"
I["friends"] = svg(
    O(aile_c, "url(#membrane_vent)", "relief_doux", 10)
    + L("M150 230 L20 120 M60 160 L24 204 M90 210 L64 250", "#0a2a55", 6)
    + f'<g transform="translate(512 0) scale(-1 1)">' + O(aile_c, "url(#membrane_vent)", "relief_doux", 10)
    + L("M150 230 L20 120 M60 160 L24 204 M90 210 L64 250", "#0a2a55", 6) + "</g>"
    + O(coeur, "url(#gemme_rouge)")
    + L("M256 400 C150 330 110 266 126 206", "#ffb0b0", 6, .5)
    + reflet(170, 196, 44, 20, -35, .6)
    + O("M226 250 Q256 220 286 250 L256 300 Z", "url(#or)", sw=7)
    + etoile(416, 92, 26))

# --- Détails / quêtes (stats) : parchemin déroulé, lignes d'écriture, sceau de cire
I["stats"] = svg(
    O("M120 96 H392 Q420 96 420 124 V392 Q420 420 392 420 H120 Z", "url(#parchemin)")
    + O("M96 80 H136 Q160 80 160 104 V112 H96 Q72 112 72 96 Q72 80 96 80 Z", "url(#parchemin)", "relief_doux", 9)
    + O("M96 404 H392 Q440 404 440 432 Q440 460 392 460 H96 Q72 460 72 432 Q72 404 96 404 Z", "url(#parchemin)", "relief_doux", 10)
    + L("M168 168 H372 M168 216 H372 M168 264 H340 M168 312 H300", "#8a6a3a", 10, .8)
    + L("M150 168 h0 M150 216 h0 M150 264 h0 M150 312 h0", "#b23a1a", 16)
    + O(cercle(352, 360, 44), "url(#gemme_rouge)", "relief_doux", 9)
    + L("M334 360 L348 374 L372 344", "#ffe3c0", 8)
    + reflet(180, 130, 50, 10, 0, .4))

# --- Fusion : deux essences (rouge, bleue) qui convergent en une gemme violette, tourbillon d'étincelles
I["fusion"] = svg(
    L("M120 380 Q120 220 246 200", "#ff8a6a", 14, .55) + L("M392 380 Q392 220 266 200", "#7fdcff", 14, .55)
    + boule(130, 380, 70, "ecaille_rouge") + boule(382, 380, 70, "gemme_cyan")
    + O("M256 60 L330 170 L256 300 L182 170 Z", "url(#gemme_violette)", "relief_doux")
    + L("M256 60 L256 300 M182 170 H330", "#f2b8ff", 5, .6)
    + reflet(226, 140, 18, 40, 25, .6)
    + etoile(256, 360, 34) + etoile(70, 220, 20) + etoile(442, 220, 20),
    '<circle cx="256" cy="230" r="220" fill="url(#halo_violet)" opacity=".8"/>')

for vieux in [p for p in ICI.glob("icon_*.svg") if p.stem[5:] in I]:
    vieux.unlink()
for cle, contenu in I.items():
    (ICI / f"icon_{cle}.svg").write_text(contenu, encoding="utf-8", newline="\n")
print(len(I), "icônes écrites")
