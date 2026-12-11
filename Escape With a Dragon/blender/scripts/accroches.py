# Points d'accroche des ornements de mutation, par espèce (tête, dos, queue), mesurés sur les maillages des dragons.
# + palettes des sept mutations : même grille que la palette des espèces (dragon_identites.py), couleurs remplacées matière par
# matière, en gardant les nuances de chaque facette. Une texture par mutation habille donc les 92 espèces.
# Usage : blender -b -P blender/scripts/accroches.py -- <dossier_textures>
import sys, os, math
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import numpy as np, bpy
from mathutils import Vector as V
from mathutils.bvhtree import BVHTree
import dragon_identites as I
import dragon_especes as D

VOULUS = ["Tete", "Cou1", "Torse", "Ventre", "Bassin", "Queue1", "Queue2", "Queue3", "Queue4", "Corps1", "Corps2", "Corps3", "Corps5", "Corps7", "Corps9", "Corps11"]

def accroches():
    li = ["--!strict", "-- GÉNÉRÉ par blender/scripts/accroches.py : ne pas modifier à la main.",
          "-- Par espèce et par os : point de la surface au-dessus de l'os {x, y, z}, repère du modèle (Y haut, -Z avant),",
          "-- en fraction de la plus grande dimension du corps, par rapport à l'origine de l'os.", "",
          "local Accroches: { [string]: { [string]: { number } } } = {"]
    for sid in I.IDS:
        d = D.Dragon(sid)
        vs = d.c.v
        grand = max(max(v[i] for v in vs) - min(v[i] for v in vs) for i in range(3))
        fs = [f for f in d.c.f if d.c.tag[f[0]] not in (5, 6)]  # sans les ailes
        bvh = BVHTree.FromPolygons(vs, fs)
        e = []
        for n, a, b, _ in d.bones:
            if n not in VOULUS: continue
            a, b = V(a), V(b)
            m = a.lerp(b, .5)
            h, _, _, _ = bvh.ray_cast(m, V((0, 0, 1)))  # première surface rencontrée en sortant du corps
            if h is None or (h - m).length > grand * .16: h = m + V((0, 0, grand * .05))
            q = (h - a) / grand
            e.append("%s = { %.3f, %.3f, %.3f }" % (n, -q.x, q.z, q.y))
        li.append(f"\t{sid} = {{ " + ", ".join(e) + " },")
    li += ["}", "", "return Accroches", ""]
    open(os.path.join(D.ROOT, "src", "ReplicatedStorage", "Shared", "Config", "Accroches.luau"), "w", encoding="utf-8", newline="\n").write("\n".join(li))

# corps ventre plaque accent accent2 corne membrane dent gueule sombre ; (rugosité, métal) ; contraste des facettes
T = {
    "Or": ("E0A21C FFE694 B06C0C FFCB3A 7E450A FFF3C4 F3BC3C FFFDF0 9C2A1C 3A1C04", (.22, .95), (.74, 1, 1.22)),
    "Diamant": ("86DDF6 F4FFFF 3F9FDA C9F8FF 2C74C4 FFFFFF A4EAFF FFFFFF 5A8CE0 123A6E", (.06, .25), (.68, 1, 1.3)),
    "ArcEnCiel": (None, (.3, .15), (.9, 1, 1.1)),
    "Radioactif": ("26351A B8F02C 16210F 8CFF1E 4E7A12 E4FF62 5CC420 F4FFD0 C8FF3C 0A1206", (.5, .0), (.7, 1, 1.35)),
    "Galactique": ("21145E 6B35D8 0E0830 38C4FF FF4FD2 E6DCFF 4420A6 FFFFFF FF5FD0 070418", (.2, .35), (.62, 1, 1.5)),
    "Spectral": ("A9C6EA F4FAFF 6686C4 CFE8FF 4A62A6 F0F8FF 9CC0F0 FFFFFF 3A4C90 101C44", (.35, .0), (.8, 1, 1.15)),
    "Astral": ("FFF1CF FFFFFF E3A93A 86B6FF C07F1C FFD25A FFE6A6 FFFFFF D87A5A 2A2450", (.25, .35), (.82, 1, 1.08)),
}
EMET = {"Radioactif": (1, 3, 5, 8), "Galactique": (3, 4), "Astral": (3,), "Spectral": (3,)}  # matières qui luisent
import colorsys
ARC = [(.97, .72, .95), (.13, .4, 1), (.6, .75, .95), (.08, .8, 1), (.78, .65, .95), (.15, .5, 1), (.45, .6, .95), (0, 0, 1), (.93, .6, .7), (.7, .6, .2)]

def palettes(out):
    os.makedirs(out, exist_ok=True)
    src = bpy.data.images.load(os.path.join(D.ROOT, "blender", "dragons_v3", "Palette_Color.png"))
    w = src.size[0]; px = np.array(src.pixels[:]).reshape(w, w, 4); c = w // I.GRILLE
    for nom, (cols, (ro, me), nua) in T.items():
        col = np.zeros_like(px); col[..., 3] = 1
        r, m, e = col.copy(), col.copy(), col.copy()
        for sid in I.IDS:
            for k in range(10):
                refs = []
                for q in range(3):
                    x, y = I.cellule(sid, k, q); yy = I.GRILLE - 1 - y
                    s = (slice(yy * c, (yy + 1) * c), slice(x * c, (x + 1) * c))
                    lum = float(px[s][..., :3].mean())
                    if cols: b = np.array([int(cols.split()[k][j:j + 2], 16) / 255 for j in (0, 2, 4)])
                    else:
                        h, sa, va = ARC[k]; b = np.array(colorsys.hsv_to_rgb((h + (q - 1) * .085 + I.IDS.index(sid) * .03 * 0) % 1, sa, va))
                    f = nua[q] * (.88 + .24 * lum)  # garde un peu du clair/foncé d'origine de l'espèce
                    v = np.clip(b * f, 0, 1)
                    col[s][..., :3] = v
                    dur = k in (7, 8, 9)
                    r[s][..., :3] = .4 if dur else ro
                    m[s][..., :3] = 0 if dur else me * (1 if k in (0, 2, 4, 5) else .6)
                    e[s][..., :3] = 1 if k in EMET.get(nom, ()) else 0
        for suf, a in (("Color", col), ("Roughness", r), ("Metalness", m), ("Emissive", e)):
            if suf == "Emissive" and nom not in EMET: continue
            im = bpy.data.images.new(nom + suf, w, w); im.pixels = a.ravel().tolist(); im.filepath_raw = os.path.join(out, f"{nom}_{suf}.png"); im.file_format = "PNG"; im.save()

a = sys.argv[sys.argv.index("--") + 1:]
palettes(os.path.abspath(a[0])); accroches()
print("[accroches] ok")
