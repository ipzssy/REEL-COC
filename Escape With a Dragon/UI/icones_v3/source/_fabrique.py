"""Fabrique des icônes V3 (2026-12-17, PROPOSITION) : écrit icon_<clé>.svg pour les clés de Config/Icons.luau.

Chaque pièce est dessinée deux fois : un contour sombre épais (#1a0b04), puis la matière (dégradé du kit + filtre de relief).
Les 4 icônes V2 validées (coin, egg, orb, rebirth) sont des copies de UI/icones_v2/source.
Usage : python _fabrique.py   puis   python tools/rendu_ui.py icones_v3
"""

import math
from pathlib import Path

ICI = Path(__file__).parent
C = "#1a0b04"


def O(d, fill, f="relief", sw=12, extra=""):
    """Pièce avec contour épais + matière en relief."""
    filt = f' filter="url(#{f})"' if f else ""
    return (f'<path d="{d}" fill="{C}" stroke="{C}" stroke-width="{sw * 2}" stroke-linejoin="round" {extra}/>'
            f'<path d="{d}" fill="{fill}"{filt} {extra}/>')


def L(d, col=C, w=6, op=1, extra=""):
    return f'<path d="{d}" fill="none" stroke="{col}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round" opacity="{op}" {extra}/>'


def etoile(cx, cy, R, col="#fffbe0", k=0.2):
    q = R * k
    return (f'<path d="M{cx} {cy - R} Q{cx + q} {cy - q} {cx + R} {cy} Q{cx + q} {cy + q} {cx} {cy + R} '
            f'Q{cx - q} {cy + q} {cx - R} {cy} Q{cx - q} {cy - q} {cx} {cy - R}Z" fill="{col}"/>')


def reflet(cx, cy, rx, ry, rot=-35, op=0.3):
    return f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="#fff" opacity="{op}" transform="rotate({rot} {cx} {cy})"/>'


def rivets(pts, r=7):
    return "".join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="#fff1b0" stroke="#5a2a04" stroke-width="3"/>' for x, y in pts)


def gemme(cx, cy, r, g="gemme_rouge"):
    return (f'<circle cx="{cx}" cy="{cy}" r="{r + 12}" fill="{C}"/><circle cx="{cx}" cy="{cy}" r="{r + 7}" fill="url(#or)" filter="url(#relief)"/>'
            f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{C}"/><circle cx="{cx}" cy="{cy}" r="{r - 4}" fill="url(#{g})"/>'
            + reflet(cx - r * .3, cy - r * .35, r * .35, r * .18, -30, .8))


def svg(corps, halo=""):
    return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="512" height="512">\n<!--KIT-->\n'
            f'{halo}<g filter="url(#ombre)">\n{corps}\n</g>\n</svg>\n')


def pol(pts):
    return "M" + " L".join(f"{x:.1f} {y:.1f}" for x, y in pts) + " Z"


I = {}

# --- Sac à dos d'aventurier : cuir, rabat cousu, boucle dorée, couverture roulée, gemme draconique
I["backpack"] = svg(
    O("M150 150 Q118 150 112 186 L100 412 Q98 452 138 454 H374 Q414 452 412 412 L400 186 Q394 150 362 150 Z", "url(#cuir)")
    + O("M60 250 Q56 220 92 218 L118 220 L110 400 L80 402 Q58 400 58 372 Z", "url(#cuir)", sw=10)
    + O("M452 250 Q456 220 420 218 L394 220 L402 400 L432 402 Q454 400 454 372 Z", "url(#cuir)", sw=10)
    + O("M168 326 H344 Q362 326 362 346 V420 Q362 438 344 438 H168 Q150 438 150 420 V346 Q150 326 168 326 Z", "url(#cuir)", "relief_doux", 9)
    + L("M168 340 H344 M164 424 H348", "#f4d9a0", 4, .7, 'stroke-dasharray="10 9"')
    + O("M118 92 H394 Q430 92 430 128 Q430 164 394 164 H118 Q82 164 82 128 Q82 92 118 92 Z", "url(#tissu_rouge)", "relief_doux", 10)
    + L("M150 96 V160 M206 94 V162 M306 94 V162 M362 96 V160", "#f4e4c0", 9, .85)
    + O("M164 84 h28 v88 h-28 Z M320 84 h28 v88 h-28 Z", "url(#cuir)", sw=6)
    + O("M128 168 H384 L374 280 Q256 330 138 280 Z", "url(#cuir)")
    + L("M146 184 H366 L358 272 Q256 314 154 272 Z", "#f4d9a0", 4, .75, 'stroke-dasharray="11 9"')
    + O("M236 286 h40 v84 h-40 Z", "url(#cuir)", sw=6)
    + O("M218 330 h76 v52 h-76 Z", "url(#or)", sw=8) + f'<rect x="234" y="344" width="44" height="24" rx="4" fill="{C}"/>'
    + L("M256 336 V376", "url(#fer)", 8)
    + gemme(256, 224, 24)
    + rivets([(146, 196), (366, 196), (166, 360), (346, 360)])
    + reflet(170, 112, 40, 14, -8, .35))

# --- Gantelet draconique (Force) : poing fermé de face, phalanges d'or, griffes, gemme
phal = ""
for i, x in enumerate([150, 206, 262, 318]):
    phal += O(f"M{x} 300 V170 Q{x} 140 {x + 26} 140 Q{x + 52} 140 {x + 52} 170 V300 Z", "url(#fer)", sw=9)
    phal += L(f"M{x + 6} 236 H{x + 46}", "#262e36", 5, .7)
    phal += O(f"M{x + 4} 168 Q{x + 26} 148 {x + 48} 168 V196 Q{x + 26} 184 {x + 4} 196 Z", "url(#or)", sw=5)
    phal += O(f"M{x + 14} 152 L{x + 26} 100 L{x + 38} 152 Z", "url(#ivoire)", "relief_doux", 6)
I["strength"] = svg(
    O("M172 480 L340 480 L352 380 L160 380 Z", "url(#fer)")
    + L("M204 404 L200 470 M256 404 V472 M308 404 L312 470", "#262e36", 5, .6)
    + O("M140 360 H372 V398 H140 Z", "url(#or)", sw=10)
    + O("M164 360 L180 332 L196 360 Z M240 360 L256 326 L272 360 Z M316 360 L332 332 L348 360 Z", "url(#or)", sw=6)
    + O("M146 290 H376 Q384 340 360 368 H156 Q134 340 146 290 Z", "url(#fer)")
    + phal
    + O("M120 230 Q104 300 150 320 L300 320 Q330 312 326 286 Q320 262 292 262 L176 262 Q168 230 140 220 Z", "url(#fer)", sw=11)
    + L("M150 296 H296", "#e6edf2", 5, .5)
    + gemme(256, 340, 16)
    + rivets([(166, 348), (346, 348), (176, 450), (336, 450)], 6)
    + reflet(200, 180, 40, 12, -10, .4),
    '<circle cx="256" cy="280" r="230" fill="url(#braise)" opacity=".35"/>')

# --- Ailes (Vitesse) : deux ailes membraneuses balayées, éclair d'or, traînées de vent
aile = "M246 300 L124 118 L28 132 Q84 176 44 214 Q110 224 82 270 Q150 272 166 316 Q206 304 226 330 Z"
aile_g = (O(aile, "url(#membrane_vent)", "relief_doux", 11)
          + L("M246 300 L124 118 M124 118 L28 132 M124 118 L44 214 M124 118 L82 270 M124 118 L166 316", "#0a2a55", 7)
          + O("M124 118 Q108 92 126 74 Q128 98 138 110 Z", "url(#ivoire)", "relief_doux", 5))
I["speed"] = svg(
    L("M20 330 H120 M40 370 H150 M70 410 H170 M392 330 H492 M362 370 H472 M342 410 H442", "#9ff6ff", 10, .55)
    + aile_g + f'<g transform="translate(512 0) scale(-1 1)">{aile_g}</g>'
    + O("M282 96 L204 268 H252 L222 430 L318 228 H268 L310 96 Z", "url(#or)", sw=11)
    + L("M286 112 L232 248", "#fffbe0", 5, .8),
    '<circle cx="256" cy="260" r="220" fill="url(#halo_cyan)" opacity=".7"/>')

# --- Vitesse du joueur (V253) : botte de cuir ailée, revers et coque d'or, semelle de fer, aile membraneuse au talon,
# traînées de vent (même famille que « speed » : membrane_vent, halo cyan, traits #9ff6ff)
aile_botte = "M196 214 L74 96 L40 132 Q92 160 58 196 Q118 200 96 238 Q150 236 160 272 Q182 254 200 262 Z"
I["speedPlayer"] = svg(
    L("M18 300 H96 M30 350 H128 M50 404 H150 M22 452 H120", "#9ff6ff", 10, .55)
    + O(aile_botte, "url(#membrane_vent)", "relief_doux", 11)
    + L("M196 214 L74 96 M74 96 L40 132 M74 96 L58 196 M74 96 L96 238 M74 96 L160 272", "#0a2a55", 7)
    + O("M74 96 Q62 70 82 54 Q82 78 92 90 Z", "url(#ivoire)", "relief_doux", 5)
    + O("M196 120 H316 Q326 120 326 132 L330 276 Q338 304 378 316 L426 330 Q466 342 464 380 L462 404 H182 Q172 404 172 392 L184 132 Q186 120 196 120 Z", "url(#cuir)")
    + O("M380 318 L426 330 Q466 342 464 380 L462 404 H398 Q408 352 380 318 Z", "url(#or)", sw=9)
    + L("M330 182 L270 196 M330 222 L268 236 M332 262 L276 276", "#f4d9a0", 7, .9)
    + L("M196 300 Q260 318 330 300", "#f4d9a0", 4, .7, 'stroke-dasharray="10 8"')
    + O("M176 404 H464 Q470 404 468 418 L464 434 Q462 444 450 444 H186 Q170 444 170 430 Z", "url(#fer)", sw=9)
    + O("M182 86 H332 Q344 86 344 100 V136 Q344 148 332 148 H182 Q170 148 170 136 V100 Q170 86 182 86 Z", "url(#or)", sw=10)
    + gemme(257, 117, 14, "gemme_cyan")
    + rivets([(190, 430), (446, 430)], 6)
    + reflet(222, 200, 20, 60, 8, .3),
    '<circle cx="270" cy="270" r="226" fill="url(#halo_cyan)" opacity=".6"/>')

# --- Vitesse des lézards (V253) : lézard vert lancé de profil, pattes en pleine course, crête rouge, traînées de vent
# (lecture à 24 px : silhouette allongée en diagonale, distincte de la tête « lizard »)
I["speedLizard"] = svg(
    L("M14 292 H92 M28 346 H122 M10 402 H100", "#9ff6ff", 10, .55)
    + O("M342 300 L388 360 L414 356 L408 376 L376 380 L326 318 Z M214 330 L176 392 L154 392 L160 410 L190 410 L234 344 Z", "#1f6a2a", "relief_doux", 8)
    + O("M176 296 Q110 304 78 262 Q54 226 74 184 Q90 230 124 250 Q150 262 186 262 Z", "url(#vert)", sw=10)
    + O("M162 300 Q196 236 286 228 Q350 222 392 200 Q434 180 470 204 Q496 224 478 254 Q460 276 424 278 Q384 290 344 318 Q284 352 206 342 Q164 336 162 300 Z", "url(#vert)")
    + O("M214 232 l18 -30 18 26 Z M262 224 l20 -32 18 28 Z M312 216 l20 -30 16 26 Z M356 204 l18 -28 14 26 Z", "url(#tissu_rouge)", "relief_doux", 6)
    + O("M360 296 L436 330 L462 322 L458 342 L428 348 L348 318 Z M236 330 L254 398 L278 402 L266 418 L240 414 L214 340 Z", "url(#vert)", sw=8)
    + L("M200 322 Q280 330 350 300 Q400 280 440 262", "#0a3510", 6, .7)
    + "".join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="#0f4a1e" opacity=".55"/>' for x, y, r in [(236, 270, 12), (290, 262, 10), (200, 296, 8), (330, 250, 8)])
    + '<circle cx="436" cy="222" r="17" fill="url(#braise)" stroke="#1a0b04" stroke-width="6"/><ellipse cx="438" cy="223" rx="4" ry="11" fill="#1a0402"/><circle cx="432" cy="216" r="4" fill="#fff"/>'
    + '<ellipse cx="480" cy="236" rx="5" ry="3" fill="#0a3510"/>'
    + reflet(300, 240, 54, 12, -10, .35),
    '<circle cx="280" cy="280" r="226" fill="url(#halo_cyan)" opacity=".6"/>')

# --- Tête de dragon (rouge, cornes d'ivoire, œil de braise, crocs)
I["dragon"] = svg(
    O("M180 196 Q120 150 70 150 Q40 152 30 130 Q90 110 150 136 Q196 150 226 176 Z", "url(#ivoire)", sw=11)
    + L("M80 140 Q84 152 76 158 M112 134 Q116 148 108 156 M146 144 Q148 158 140 166", "#8a7444", 5)
    + O("M226 166 Q196 100 150 70 Q130 56 136 34 Q196 46 236 96 Q262 130 270 160 Z", "url(#ivoire)", sw=11)
    + L("M156 58 Q166 66 160 78 M190 70 Q196 84 188 94 M220 96 Q226 110 216 118", "#8a7444", 5)
    + O("M128 482 Q104 372 168 296 L292 322 Q262 402 286 482 Z", "url(#ecaille_rouge)", "relief_doux")
    + O("M150 470 Q140 400 178 330 L210 336 Q184 404 196 470 Z", "url(#parchemin)", "relief_doux", 6)
    + L("M156 440 H192 M162 406 H190 M172 372 H196", "#b8853e", 5)
    + O("M108 330 L76 312 L110 296 Z M120 286 L84 260 L126 252 Z M146 244 L118 212 L160 214 Z", "url(#or)", sw=7)
    + O("M166 316 Q146 220 214 176 Q282 140 340 176 L440 214 Q470 228 462 260 L452 286 Q440 300 410 298 L340 300 Q300 344 236 340 Z", "url(#ecaille_rouge)")
    + O("M318 300 L440 306 Q448 330 420 338 L326 346 Q300 340 318 300 Z", "url(#ecaille_rouge)", "relief_doux", 9)
    + f'<path d="M318 300 L440 306 L430 318 L330 322 Z" fill="#3a0404"/>'
    + O("M350 300 l8 20 8 -20 Z M384 302 l8 18 8 -18 Z M418 304 l6 15 6 -15 Z M364 324 l7 -14 7 14 Z", "url(#ivoire)", "", 3)
    + O("M308 188 Q340 176 372 196 L360 204 Q336 196 312 204 Z", "#5a0606", "", 5)
    + O("M316 216 Q342 200 366 218 Q342 234 316 216 Z", "url(#braise)", "", 5)
    + '<path d="M341 205 L343 229" stroke="#1a0402" stroke-width="5"/>'
    + '<ellipse cx="436" cy="238" rx="7" ry="4" fill="#1a0402" transform="rotate(20 436 238)"/>'
    + L("M200 250 Q230 236 260 246 M220 282 Q250 270 282 282", "#5a0606", 5, .6)
    + reflet(250, 196, 46, 16, -20, .35))

# --- Tête de lézard (vert, collerette, gros œil)
fan = "".join(f"M300 260 L{300 + 170 * math.cos(math.radians(a)):.0f} {260 + 170 * math.sin(math.radians(a)):.0f} " for a in range(-150, -10, 20))
I["lizard"] = svg(
    O("M300 260 L153 175 Q170 90 250 82 Q310 60 370 92 Q440 118 455 175 Z", "url(#tissu_rouge)", "relief_doux", 11)
    + O("M300 260 L153 175 Q140 230 160 300 Q300 330 455 175 Z", "url(#or)", "relief_doux", 0)
    + L(fan, "#7a1a06", 6, .7)
    + O("M330 482 Q330 380 360 320 L250 300 Q220 400 220 482 Z", "url(#vert)", "relief_doux")
    + O("M52 300 Q46 230 120 212 Q200 190 280 210 Q356 230 372 290 Q380 350 320 362 Q220 380 120 360 Q60 352 52 300 Z", "url(#vert)")
    + L("M70 316 Q150 334 250 318", "#0a3510", 6, .8)
    + O("M200 218 Q236 180 278 206 Q286 252 244 262 Q206 262 200 218 Z", "url(#vert)", sw=8)
    + '<circle cx="242" cy="232" r="22" fill="url(#braise)" stroke="#1a0b04" stroke-width="6"/><ellipse cx="244" cy="233" rx="5" ry="15" fill="#1a0402"/><circle cx="236" cy="224" r="5" fill="#fff"/>'
    + "".join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="#0f4a1e" opacity=".55"/>' for x, y, r in [(300, 300, 12), (150, 262, 9), (182, 300, 7), (330, 262, 8), (270, 420, 13), (300, 380, 9)])
    + '<ellipse cx="78" cy="276" rx="6" ry="4" fill="#0a3510"/>'
    + reflet(140, 236, 46, 14, -8, .35))

# --- Amélioration : écu de fer, flèche d'or
I["upgrade"] = svg(
    O("M256 48 L430 100 Q432 340 256 470 Q80 340 82 100 Z", "url(#fer)")
    + L("M256 80 L400 122 Q398 324 256 432 Q114 324 112 122 Z", "#f0c040", 6, .85)
    + O("M256 116 L374 248 H306 V390 H206 V248 H138 Z", "url(#or)", sw=11)
    + L("M256 140 L346 238", "#fffbe0", 5, .7)
    + gemme(256, 300, 18, "gemme_verte")
    + rivets([(118, 118), (394, 118), (256, 448)])
    + reflet(180, 140, 50, 16, -25, .3))

# --- Codex (Index) : livre de cuir, coins d'or, œil de dragon
I["index"] = svg(
    O("M392 96 L420 104 V436 L392 446 Z", "url(#parchemin)", "relief_doux", 9)
    + L("M400 120 V430 M410 116 V432", "#b8853e", 3)
    + O("M112 84 H392 Q404 84 404 98 V440 Q404 454 392 454 H112 Q96 454 96 438 V100 Q96 84 112 84 Z", "url(#cuir)")
    + O("M96 100 Q96 84 112 84 H150 V454 H112 Q96 454 96 438 Z", "#5a260c", "relief_doux", 0)
    + L("M110 130 H140 M110 404 H140", "url(#or)", 10)
    + O("M404 96 L344 96 L404 156 Z M404 442 L344 442 L404 382 Z M150 96 L196 96 L150 142 Z M150 442 L196 442 L150 396 Z", "url(#or)", sw=7)
    + L("M180 130 H370 V410 H180 Z", "#f4d9a0", 4, .55, 'stroke-dasharray="10 8"')
    + O("M180 270 Q275 170 370 270 Q275 370 180 270 Z", "url(#or)", sw=10)
    + O("M206 270 Q275 200 344 270 Q275 340 206 270 Z", "url(#gemme_cyan)", "", 5)
    + '<ellipse cx="275" cy="270" rx="10" ry="40" fill="#061a45"/>' + reflet(250, 246, 18, 8, -25, .8)
    + O("M392 240 H440 V300 H392 Z", "url(#or)", sw=8)
    + reflet(220, 110, 70, 10, 0, .25))

# --- Réglages : engrenage de fer, cœur d'or et gemme
dents = []
for i in range(10):
    a0 = math.radians(i * 36)
    for da, r in [(-13, 166), (-9, 208), (9, 208), (13, 166), (23, 166)]:
        a = a0 + math.radians(da)
        dents.append((256 + r * math.cos(a), 256 + r * math.sin(a)))
I["settings"] = svg(
    O(pol(dents) + " M256 166 A90 90 0 1 0 256.1 166 Z", "url(#fer)", extra='fill-rule="evenodd"')
    + L("M256 120 A136 136 0 0 1 380 200", "#e6edf2", 6, .45)
    + O("M256 160 A96 96 0 1 1 255.9 160 Z M256 200 A56 56 0 1 0 256.1 200 Z", "url(#or)", extra='fill-rule="evenodd"')
    + gemme(256, 256, 34, "gemme_cyan")
    + rivets([(256 + 128 * math.cos(math.radians(a)), 256 + 128 * math.sin(math.radians(a))) for a in range(18, 360, 72)], 6))

# --- Statistiques : parchemin et trois barres (or, rubis, saphir)
I["stats"] = svg(
    O("M100 96 H412 V420 H100 Z", "url(#parchemin)", "relief_doux")
    + O("M84 70 H428 Q446 70 446 92 Q446 114 428 114 H84 Q66 114 66 92 Q66 70 84 70 Z", "url(#bois)", sw=10)
    + O("M84 402 H428 Q446 402 446 424 Q446 446 428 446 H84 Q66 446 66 424 Q66 402 84 402 Z", "url(#bois)", sw=10)
    + L("M130 380 H384", "#8a5428", 6)
    + O("M146 300 h56 v80 h-56 Z", "url(#gemme_rouge)", sw=8) + O("M228 230 h56 v150 h-56 Z", "url(#gemme_cyan)", sw=8)
    + O("M310 150 h56 v230 h-56 Z", "url(#or)", sw=8)
    + L("M150 270 L246 200 L330 128", "#5a2a04", 7, .8) + etoile(338, 124, 22, "#fffbe0")
    + reflet(180, 140, 50, 10, 0, .3))

# --- Jour : soleil de flammes
rayons = ""
for i in range(12):
    a = math.radians(i * 30)
    R = 220 if i % 2 == 0 else 180
    p = lambda r, da: (256 + r * math.cos(a + math.radians(da)), 256 + r * math.sin(a + math.radians(da)))
    (x1, y1), (x2, y2), (x3, y3), (cx, cy) = p(120, -13), p(R, 0), p(120, 13), p(R * .8, -10)
    rayons += f"M{x1:.0f} {y1:.0f} Q{cx:.0f} {cy:.0f} {x2:.0f} {y2:.0f} Q{p(R * .75, 8)[0]:.0f} {p(R * .75, 8)[1]:.0f} {x3:.0f} {y3:.0f} Z "
I["day"] = svg(O(rayons, "url(#soleil)", "relief_doux", 10)
               + O("M256 116 A140 140 0 1 1 255.9 116 Z", "url(#soleil)")
               + L("M256 150 A106 106 0 0 1 352 220", "#fffbe0", 8, .6)
               + reflet(206, 196, 40, 18, -30, .45),
               '<circle cx="256" cy="256" r="240" fill="url(#braise)" opacity=".45"/>')

# --- Nuit : croissant de lune et étoiles
I["night"] = svg(
    O("M300 56 A206 206 0 1 0 456 330 A160 160 0 1 1 300 56 Z", "url(#lune)")
    + '<g opacity=".35" fill="#3a4a86"><circle cx="150" cy="300" r="22"/><circle cx="200" cy="390" r="14"/><circle cx="132" cy="210" r="11"/></g>'
    + etoile(380, 140, 38, "url(#or)") + etoile(440, 236, 22, "#fffbe0") + etoile(332, 64, 16, "#fffbe0")
    + reflet(160, 160, 60, 18, -50, .35),
    '<circle cx="180" cy="300" r="200" fill="url(#halo_cyan)" opacity=".25"/>')

# --- Maison : demeure de pierre, toit de tuiles, porte de bois, bannière
I["home"] = svg(
    O("M330 120 h44 v90 h-44 Z", "url(#pierre)", sw=9)
    + O("M128 236 H384 V454 H128 Z", "url(#pierre)")
    + L("M128 290 H384 M128 344 H384 M128 398 H384 M200 236 V290 M310 236 V290 M160 290 V344 M256 290 V344 M352 290 V344 M200 344 V398 M310 344 V398", "#5a5246", 4, .55)
    + O("M78 254 L256 86 L434 254 Z", "url(#ecaille_rouge)")
    + '<clipPath id="toit"><path d="M78 254 L256 86 L434 254 Z"/></clipPath><rect x="70" y="80" width="380" height="180" fill="url(#motif_ecailles)" clip-path="url(#toit)"/>'
    + L("M78 254 L256 86 L434 254", "url(#or)", 10)
    + O("M212 454 V364 Q212 318 256 318 Q300 318 300 364 V454 Z", "url(#bois)", sw=10)
    + L("M242 330 V452 M270 330 V452", "#4a2a10", 4) + '<circle cx="286" cy="398" r="7" fill="url(#or)" stroke="#1a0b04" stroke-width="3"/>'
    + O("M150 286 h44 v44 h-44 Z M318 286 h44 v44 h-44 Z", "url(#braise)", "", 7)
    + L("M256 86 V30", "#4a2a10", 7) + O("M258 32 L306 44 L258 58 Z", "url(#tissu_bleu)", "relief_doux", 5)
    + reflet(200, 176, 60, 14, -42, .3))

# --- Nature sauvage : trois sapins et rochers
def sapin(x, y, s, g="feuillage"):
    t = O(f"M{x - 12 * s} {y} h{24 * s} v{40 * s} h-{24 * s} Z", "url(#bois)", sw=7)
    for k in range(3):
        yy = y - k * 62 * s
        w = (110 - k * 26) * s
        t += O(f"M{x} {yy - 110 * s} L{x + w} {yy} Q{x} {yy - 18 * s} {x - w} {yy} Z", f"url(#{g})", sw=9)
    return t
I["wild"] = svg(
    sapin(146, 330, .82) + sapin(370, 320, .86)
    + O("M40 440 Q60 380 140 384 Q256 360 380 384 Q460 384 474 440 Z", "url(#feuillage)", "relief_doux", 10)
    + sapin(256, 380, 1.05)
    + O("M70 450 Q80 410 120 414 Q150 420 150 450 Z M360 452 Q368 420 400 418 Q440 420 446 452 Z", "url(#pierre)", sw=8)
    + etoile(420, 120, 18, "#fffbe0"))

# --- Roll : dé d'ivoire, rubis, arêtes d'or
def pip(cx, cy, rx, ry, rot):
    return f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" transform="rotate({rot} {cx} {cy})" fill="url(#gemme_rouge)" stroke="{C}" stroke-width="4"/>'
I["roll"] = svg(
    O("M256 70 L432 168 V362 L256 460 L80 362 V168 Z", "url(#ivoire)", "relief_doux")
    + '<path d="M80 168 L256 266 V460 L80 362 Z" fill="#d8c79c" opacity=".75"/><path d="M432 168 L256 266 V460 L432 362 Z" fill="#9c8656" opacity=".6"/>'
    + L("M80 168 L256 266 L432 168 M256 266 V460", "url(#or)", 9)
    + L("M256 70 L432 168 V362 L256 460 L80 362 V168 Z", "url(#or)", 6)
    + pip(256, 168, 28, 16, 0)
    + pip(130, 250, 13, 20, -28) + pip(206, 370, 13, 20, -28)
    + pip(306, 302, 13, 20, 28) + pip(344, 346, 13, 20, 28) + pip(382, 238, 13, 20, 28)
    + etoile(446, 90, 26) + etoile(84, 96, 16))

# --- Amis : deux aventuriers souriants (capuche arrondie, visage, fermoir d'or)
def aventurier(x, g, s=1, y=0):
    d = (f"M{x - 112 * s} {470} Q{x - 118 * s} {340 + y} {x - 78 * s} {290 + y} Q{x - 92 * s} {160 + y} {x} {150 + y} "
         f"Q{x + 92 * s} {160 + y} {x + 78 * s} {290 + y} Q{x + 118 * s} {340 + y} {x + 112 * s} 470 Z")
    return (O(d, f"url(#{g})")
            + O(f"M{x} {252 + y} m-{50 * s} 0 a{50 * s} {56 * s} 0 1 0 {100 * s} 0 a{50 * s} {56 * s} 0 1 0 -{100 * s} 0 Z", "url(#peau)", "relief_doux", 6)
            + f'<circle cx="{x - 18 * s}" cy="{248 + y}" r="{7 * s}" fill="{C}"/><circle cx="{x + 18 * s}" cy="{248 + y}" r="{7 * s}" fill="{C}"/>'
            + L(f"M{x - 18 * s} {272 + y} Q{x} {288 + y} {x + 18 * s} {272 + y}", C, 6)
            + f'<circle cx="{x - 34 * s}" cy="{266 + y}" r="{9 * s}" fill="#ff8a7a" opacity=".6"/><circle cx="{x + 34 * s}" cy="{266 + y}" r="{9 * s}" fill="#ff8a7a" opacity=".6"/>'
            + gemme(x, 352 + y, 12 * s, "gemme_cyan"))
I["friends"] = svg(aventurier(338, "tissu_bleu", .86, 12) + aventurier(184, "tissu_rouge") + reflet(140, 210, 26, 12, -60, .3))

# --- Éclat : étoile d'or et gemme
def etoile_or(cx, cy, R, sw=11):
    q = R * .22
    d = (f"M{cx} {cy - R} Q{cx + q} {cy - q} {cx + R} {cy} Q{cx + q} {cy + q} {cx} {cy + R} "
         f"Q{cx - q} {cy + q} {cx - R} {cy} Q{cx - q} {cy - q} {cx} {cy - R}Z")
    return O(d, "url(#or)", sw=sw)
I["sparkle"] = svg(etoile_or(236, 276, 196) + gemme(236, 276, 26, "gemme_cyan") + etoile_or(410, 110, 62, 8) + etoile_or(420, 400, 40, 7),
                   '<circle cx="236" cy="276" r="220" fill="url(#braise)" opacity=".4"/>')

# --- Monture : selle de cuir, tapis brodé, étrier de fer
I["mount"] = svg(
    O("M86 238 H426 Q436 320 410 356 H102 Q76 320 86 238 Z", "url(#tissu_rouge)", "relief_doux")
    + L("M100 346 H412", "url(#or)", 10) + L("M110 366 V384 M140 366 V384 M170 366 V384 M200 366 V384 M312 366 V384 M342 366 V384 M372 366 V384 M402 366 V384", "url(#or)", 7)
    + O("M244 260 h28 v130 h-28 Z", "url(#cuir)", sw=7)
    + O("M214 386 H302 L292 450 H224 Z M234 404 L238 432 H278 L282 404 Z", "url(#fer)", sw=8, extra='fill-rule="evenodd"')
    + O("M96 246 Q92 150 146 136 Q176 132 192 176 Q256 214 320 186 Q336 110 384 92 Q420 86 416 128 Q402 170 416 246 Q256 290 96 246 Z", "url(#cuir)")
    + L("M108 236 Q100 160 146 148 M404 236 Q394 168 404 130 Q402 104 384 104", "url(#or)", 8)
    + L("M150 226 Q256 262 370 226", "#f4d9a0", 4, .7, 'stroke-dasharray="11 9"')
    + gemme(390, 112, 14)
    + rivets([(160, 234), (352, 234)])
    + reflet(220, 210, 50, 12, 10, .3))

# --- Cadenas : anse de fer, corps d'or, entrée de serrure
I["lock"] = svg(
    O("M164 250 V176 A92 92 0 0 1 348 176 V250 H300 V178 A44 44 0 0 0 212 178 V250 Z", "url(#fer)")
    + O("M132 226 H380 Q408 226 408 254 V430 Q408 458 380 458 H132 Q104 458 104 430 V254 Q104 226 132 226 Z", "url(#or)")
    + L("M104 280 H408 M104 404 H408", "#7a3a06", 6, .7)
    + O("M212 290 H300 V394 H212 Z", "url(#fer)", sw=8)
    + f'<path d="M256 310 a20 20 0 0 1 12 36 l8 34 h-40 l8 -34 a20 20 0 0 1 12 -36 Z" fill="{C}"/>'
    + rivets([(134, 256), (378, 256), (134, 428), (378, 428)])
    + reflet(170, 250, 40, 12, 0, .4))

# --- Fusion : fiole d'alchimie, liquide violet, cerclage d'or
fiole = "M220 80 H292 V196 A144 144 0 1 1 220 196 Z"
I["fusion"] = svg(
    O(fiole, "url(#verre)", "relief_doux")
    + '<clipPath id="liq"><path d="' + fiole + '"/></clipPath>'
    + '<g clip-path="url(#liq)"><rect x="80" y="276" width="360" height="200" fill="url(#gemme_violette)"/>'
    + '<path d="M80 280 Q170 256 256 280 Q340 304 440 276" fill="none" stroke="#f2b8ff" stroke-width="8"/></g>'
    + "".join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="#f6d0ff" opacity=".85"/>' for x, y, r in [(220, 360, 12), (284, 320, 9), (300, 400, 15), (190, 420, 7), (252, 170, 8), (266, 120, 6)])
    + O("M204 186 H308 V214 H204 Z", "url(#or)", sw=8)
    + O("M226 40 H286 V86 H226 Z", "url(#bois)", sw=8)
    + reflet(190, 300, 22, 70, 20, .55),
    '<circle cx="256" cy="320" r="220" fill="url(#halo_violet)" opacity=".8"/>')

for cle, contenu in I.items():
    (ICI / f"icon_{cle}.svg").write_text(contenu, encoding="utf-8", newline="\n")
print(len(I), "icônes écrites")
