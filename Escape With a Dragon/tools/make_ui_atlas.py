# Images de l'interface « Grand Ciel » (phase 8) : portraits regroupés par 16 (cases de 256), symboles, médaillons, motifs.
# Usage : python tools/make_ui_atlas.py   -> blender/interface/*.png et Shared/Config/Images.luau (ids : blender/interface/ids.json)
import base64, json, os, re, subprocess, tempfile
from PIL import Image, ImageFilter
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); S = os.path.join(R, "blender", "interface"); P = os.path.join(R, "blender", "portraits")
lire = lambda n: json.load(open(os.path.join(R, n), encoding="utf-8"))
def saigne(im):  # couleur étendue sous la transparence : pas de liseré clair au filtrage
    f = im.convert("RGBA"); out = Image.new("RGBA", f.size)
    for r in (24, 10, 4): out = Image.alpha_composite(out, f.filter(ImageFilter.GaussianBlur(r)).point(lambda v: v))
    rgb = Image.alpha_composite(out, f).convert("RGB"); rgb.putalpha(f.getchannel("A")); return rgb
cles = [("dragons", d["id"], "D_" + d["id"]) for d in lire("DRAGON_DATABASE.json")["dragons"]] + [("lezards", l["id"], "L_" + l["id"]) for l in lire("LIZARD_DATABASE.json")["lizards"]]
cles += [("objets", "Oeuf_" + f, "O_" + f) for f in "Cosmique Cristal Electricite Feu Glace Lumiere Nature Tenebres".split()] + [("objets", "Selle_" + f, "S_" + f) for f in "Cuir Voltige Ondine Course Royale".split()]
rects, C, N = {}, 256, 4
for a in range(0, len(cles), N * N):
    nom = f"Portraits{a // 16 + 1:02d}"; pl = Image.new("RGBA", (C * N, C * N))
    for k, (d, f, cle) in enumerate(cles[a:a + N * N]):
        x, y = k % N * C, k // N * C; im = Image.open(os.path.join(P, d, f + ".png")).convert("RGBA").resize((C - 4, C - 4), Image.LANCZOS)
        pl.paste(im, (x + 2, y + 2)); rects[cle] = (nom, x + 2, y + 2, C - 4)
    saigne(pl).save(os.path.join(S, nom + ".png"), optimize=True)

js = open(os.path.join(R, "tools/maquettes/composants.js"), encoding="utf-8").read()
PT = dict(re.findall(r'(\w+): "(M[^"]+)"', js.split("const P = {")[1].split("};")[0])); EL = re.findall(r'(\w+): \["(#\w+)", "([^"]+)"\]', js.split("const EL = {")[1].split("};")[0])
assert len(EL) == 14, len(EL)
g, i = [], 0
def case(cle, svg, vb="0 0 24 24"):
    global i
    x, y = i % 8 * 128, i // 8 * 128; i += 1; rects[cle] = ("Symboles", x, y, 128)
    g.append(f'<svg style="left:{x+8}px;top:{y+8}px;width:112px;height:112px" viewBox="{vb}">{svg}</svg>')
for n, d in PT.items(): case("P_" + n, f'<path d="{d}" fill="none" stroke="#fff" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round"/>')
for n, c, d in EL: case("E_" + n, f'<circle cx="16" cy="16" r="15" fill="{c}" stroke="#14233f" stroke-width="2"/><ellipse cx="12" cy="9" rx="7" ry="4.500" fill="#fff" opacity=".28"/><g transform="translate(6.400 6.400) scale(.8)"><path d="{d}" fill="#fff" stroke="#14233f" stroke-width="1.700" stroke-linejoin="round"/></g>', "0 0 32 32")
case("fleche", '<path d="M8 2h8v10h5l-9 10L3 12h5z" fill="#ffb300" stroke="#14233f" stroke-width="1.500" stroke-linejoin="round"/>')
case("pas", '<path d="M4 3l16 9-16 9 4-9z" fill="#ffb300" stroke="#14233f" stroke-width="1.700" stroke-linejoin="round"/>')
case("pasBlanc", '<path d="M4 3l16 9-16 9 4-9z" fill="#fff"/>')
assert i <= 40, i
rects["lueur"] = ("Symboles", 0, 640, 384); g.append('<div style="left:0;top:640px;width:384px;height:384px;background:radial-gradient(closest-side,#fff,#fff0)"></div>')
rects["orbe"] = ("Symboles", 384, 640, 384); g.append('<svg style="left:392px;top:648px;width:368px;height:368px" viewBox="0 0 100 100"><defs><radialGradient id="o" cx=".34" cy=".28" r=".8"><stop offset="0" stop-color="#fff"/><stop offset=".5" stop-color="#fff" /><stop offset="1" stop-color="#a9a9b4"/></radialGradient></defs><circle cx="50" cy="50" r="46" fill="url(#o)" stroke="#14233f" stroke-width="6"/></svg>')
def page(nom, w, h, corps):
    with tempfile.TemporaryDirectory() as t:
        f = os.path.join(t, "p.html"); open(f, "w", encoding="utf-8").write(f"<style>*{{margin:0}}body{{width:{w}px;height:{h}px;overflow:hidden}}body>*{{position:absolute}}</style>{corps}")
        nav = next(x for x in ("C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe", "C:/Program Files/Google/Chrome/Application/chrome.exe") if os.path.exists(x))
        o = os.path.join(t, "o.png"); subprocess.run([nav, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--default-background-color=00000000", "--user-data-dir=" + os.path.join(t, "u"), f"--window-size={max(w,600)},{max(h,400)}", "--screenshot=" + o, "file:///" + f.replace("\\", "/")], check=True, stderr=subprocess.DEVNULL)
        im = Image.open(o).convert("RGBA").crop((0, 0, w, h)); return im
def blanc(im): b = Image.new("RGBA", im.size, "#ffffff"); b.putalpha(im.getchannel("A")); return b
sy = page("Symboles", 1024, 1024, "".join(g))
saigne(sy).save(os.path.join(S, "Symboles.png"), optimize=True)
blanc(page("Rayons", 1024, 1024, '<div style="width:1024px;height:1024px;background:repeating-conic-gradient(from 5deg,#fff 0 10deg,#fff0 10deg 20deg)"></div>')).save(os.path.join(S, "Rayons.png"), optimize=True)
ec = "<g fill='none' stroke='#fff' stroke-width='2.5'><path d='M0 0a22 22 0 0 0 44 0M-22 19a22 22 0 0 0 44 0M22 19a22 22 0 0 0 44 0M0 38a22 22 0 0 0 44 0M-22 -19a22 22 0 0 0 44 0M22 -19a22 22 0 0 0 44 0'/></g>"
blanc(page("Ecailles", 176, 152, f'<svg width="176" height="152" viewBox="0 0 44 38">{ec}</svg>')).save(os.path.join(S, "Ecailles.png"))
blanc(page("Frange", 128, 64, '<svg width="128" height="64" viewBox="0 0 128 64"><circle cx="64" cy="0" r="63" fill="#fff"/></svg>')).save(os.path.join(S, "Frange.png"))

ids_f = os.path.join(S, "ids.json"); ids = json.load(open(ids_f)) if os.path.exists(ids_f) else {}
noms = sorted(f[:-4] for f in os.listdir(S) if f.endswith(".png"))
L = ["--!strict", "-- GÉNÉRÉ par tools/make_ui_atlas.py : ne pas modifier à la main. Images originales de l'interface (phase 8).",
     "-- Portraits : D_<dragon>, L_<lézard>, O_<famille d'œuf>, S_<selle>. Symboles : P_<nom>, E_<élément>, fleche, pas, lueur, orbe.",
     "local Images = {}", "Images.Ids = {"] + [f'\t{n} = "{ids.get(n, "")}",' for n in noms] + ["} :: { [string]: string }", "-- clé -> { image, x, y, côté }", "Images.Rects = {"]
L += [f'\t{k} = {{ "{v[0]}", {v[1]}, {v[2]}, {v[3]} }},' for k, v in rects.items()] + ["} :: { [string]: { any } }", "return Images", ""]
open(os.path.join(R, "src/ReplicatedStorage/Shared/Config/Images.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(L))
print(noms, sum(os.path.getsize(os.path.join(S, n + ".png")) for n in noms) // 1024, "Ko", len(rects), "images")
