# Lézards v8 (phase 3, 2026-12-16) : copie améliorée de lezard_especes.py (v7, inchangé). Objectif : lézards
# ATTACHANTS et RECONNAISSABLES à 30 studs, personnalité propre à chacun des 12 archétypes.
#   * yeux expressifs : bord sombre, iris en dégradé, grande pupille (fendue chez les « malins »), deux reflets,
#     paupière INFÉRIEURE (au repos sous l'œil) : l'animation de clignement existante (-115° autour de X) la fait
#     maintenant passer DEVANT l'œil (en v7 elle découvrait l'œil au lieu de le fermer) ;
#   * regard propre à l'archétype (caméléon qui louche, moloch timide, varan qui fixe devant) ;
#   * écailles plus grandes et joints plus fins (la v7 « mosaïque » devenait du bruit à distance), motif d'espèce
#     plus contrasté, dos plus sombre, ventre net ; densité de texture doublée sur les yeux et le visage ;
#   * silhouettes accentuées : massue de l'uromastyx, collerette plus large (pondérée au Cou : elle se déploie quand
#     le cou se redresse), crête du basilic, casque du caméléon, épines du moloch, fanon de l'iguane, gorge de l'anolis.
# MÊMES os (noms, têtes, queues) que la v7 : les animations Lizard_* restent compatibles. Même découpage Corps/Neon.
#
# Usage : blender -b -P lezard_especes_v8.py -- <dossier> <Espece|Morphologie|tous ...>
#   RENDU=0 sans aperçu · RES=420 · PACK=10 écrit <dossier>/packs/Lot_XX.fbx + textures/<Espece>.png (512 px)
#   + atlas/Lezards_XX.png + triangles.json + Lezards_v8.luau (dimensions ; N'ÉCRIT RIEN dans src/)
# Planche comparative (Python système + Pillow, sans Blender) :
#   python lezard_especes_v8.py planche <sortie.jpg>   (v7 à gauche, v8 à droite, 60 lézards)
# Chaque espèce = un maillage « <Espece> » (couleur cuite) + « <Espece>_Neon » (lueurs), un squelette.
import sys, os, math, random, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.dont_write_bytecode = True
import lezard_identites as I

ICI = os.path.dirname(os.path.abspath(__file__))
V7 = os.path.join(ICI, "..", "lezards_v7")
V8 = os.path.join(ICI, "..", "lezards_v8")


def planche(sortie):
    """v7 | v8 côte à côte pour les 60 lézards (Pillow, hors Blender)."""
    from PIL import Image, ImageDraw, ImageFont
    T, cols = 230, 6
    tri7 = json.load(open(os.path.join(V7, "triangles.json")))
    p8 = os.path.join(V8, "triangles.json")
    tri8 = json.load(open(p8)) if os.path.exists(p8) else {}
    W, H = 2 * T + 8, T + 40
    img = Image.new("RGB", (cols * W, (len(I.IDS) + cols - 1) // cols * H + 50), (24, 22, 34))
    dr = ImageDraw.Draw(img)
    f = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", 15)
    g = ImageFont.truetype("C:/Windows/Fonts/arial.ttf", 13)
    dr.text((10, 12), "Lézards : v7 (gauche) -> v8 (droite) · triangles corps+néon", fill=(255, 230, 140),
            font=ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", 24))
    for k, i in enumerate(I.IDS):
        x, y = k % cols * W, 50 + k // cols * H
        for j, d in enumerate((V7, V8)):
            p = os.path.join(d, "apercus", i + ".png")
            if os.path.exists(p):
                img.paste(Image.open(p).convert("RGB").resize((T, T)), (x + j * T, y))
        a, b = sum(tri7.get(i, [0, 0])), sum(tri8.get(i, [0, 0]))
        dr.text((x + 6, y + T + 2), f"{i} · {I.ESPECES[i]['morpho']}", fill=(255, 255, 255), font=f)
        dr.text((x + 6, y + T + 20), f"{a} -> {b} ({(b / a - 1) * 100:+.0f} %)" if a and b else "", fill=(190, 200, 230), font=g)
    img.save(sortie, quality=88)
    print(len(I.IDS), img.size)


if __name__ == "__main__" and len(sys.argv) > 2 and sys.argv[1] == "planche":
    planche(sys.argv[2])
    sys.exit(0)

import bpy, bmesh
from mathutils import Vector, Quaternion
from mathutils.kdtree import KDTree
from mathutils.bvhtree import BVHTree
import lib_creature as L

V = Vector
UP = V((0, 0, 1))

# ---- morphologies : demi-largeur/hauteur/longueur du crâne, museau, rayons du tronc, longueurs, queue, pattes, œil
B = dict(pads=False, tongue=False, sail_head=False, sail_back=False, frill=False, horns=False, bumps=False, spikes=0,
         eye=0.25, cells=6.0, rear=1.1, leg=1.0, curl=0.5, dz=0.0, tourelle=False, spirale=False, gorge=False,
         fanon=False, branchies=False, epines=False, massue=False, nageoire=False, perles=False, mains=False, ecart=1.0,
         # v8 : personnalité du visage
         regard=(0.0, 0.0), tete_r=1.0, fente=False, arcade=0.0, somnole=False, crete_k=1.0, lisse=False, sourire=1.0, cou_k=1.0)
# Personnalités (v8) : Gecko joyeux · Varan malin et curieux · Basilic énergique · Collerette frimeuse ·
# Caméléon farfelu (louche) · Iguane bougon · Moloch timide · Scinque doux · Héloderme endormi · Uromastyx
# débonnaire · Anolis vif et fier · Salamandre rieuse.
MORPHOS = {
    "Gecko": dict(B, head=(0.72, 0.6, 0.56), snout=0.42, tete_r=1.1, body=[(0.52, 0.45), (0.58, 0.5), (0.52, 0.45), (0.42, 0.36)],
                  blen=1.1, tail=1.8, tail_r=0.44, curl=0.8, leg=0.9, rear=1.0, pads=True, eye=0.33, cells=4.6,
                  sourire=1.2, regard=(0.0, 0.08)),
    "Varan": dict(B, head=(0.55, 0.42, 0.44), snout=0.75, body=[(0.46, 0.36), (0.52, 0.4), (0.5, 0.38), (0.42, 0.32)],
                  blen=1.7, tail=2.4, tail_r=0.36, curl=0.25, rear=1.05, tongue=True, bumps=True, eye=0.23, cells=5.2,
                  fente=True, arcade=0.6, regard=(-0.25, 0.0)),
    "Basilic": dict(B, head=(0.6, 0.5, 0.5), snout=0.5, body=[(0.44, 0.4), (0.5, 0.44), (0.46, 0.4), (0.36, 0.32)],
                    blen=1.3, tail=2.3, tail_r=0.26, rear=1.35, sail_head=True, sail_back=True, eye=0.27, cells=5.0,
                    crete_k=1.3, regard=(-0.2, 0.12)),
    "Collerette": dict(B, head=(0.62, 0.5, 0.5), snout=0.5, body=[(0.48, 0.4), (0.55, 0.45), (0.5, 0.42), (0.4, 0.34)],
                       blen=1.35, tail=2.0, tail_r=0.3, curl=0.6, spikes=12, frill=True, horns=True, eye=0.26, cells=5.0,
                       fente=True, arcade=0.45, regard=(-0.15, 0.05)),
    # corps haut et comprimé, casque, yeux en tourelle, mains en pince, queue en spirale
    "Cameleon": dict(B, head=(0.46, 0.5, 0.5), snout=0.42, body=[(0.34, 0.42), (0.4, 0.58), (0.38, 0.54), (0.28, 0.36)],
                     blen=1.25, tail=1.9, tail_r=0.26, leg=1.05, rear=1.05, dz=0.16, eye=0.27, cells=6.0,
                     tourelle=True, spirale=True, mains=True, crete_k=1.35, regard=(9.0, 0.0), sourire=1.1),
    # crête haute en peigne, fanon sous la gorge, disque de joue, longue queue
    "Iguane": dict(B, head=(0.54, 0.5, 0.5), snout=0.48, body=[(0.46, 0.42), (0.56, 0.48), (0.52, 0.44), (0.4, 0.34)],
                   blen=1.55, tail=2.7, tail_r=0.32, curl=0.35, rear=1.1, eye=0.24, fanon=True, cells=5.6,
                   arcade=0.9, crete_k=1.2, regard=(0.0, -0.1)),
    # corps plat couvert d'épines coniques, petite tête, queue courte
    "Moloch": dict(B, head=(0.5, 0.4, 0.42), snout=0.32, tete_r=1.06, body=[(0.5, 0.34), (0.72, 0.42), (0.68, 0.4), (0.42, 0.3)],
                   blen=1.25, tail=1.3, tail_r=0.32, curl=0.3, leg=0.95, rear=1.0, eye=0.26, epines=True, cells=4.8,
                   regard=(0.25, 0.3)),
    # corps long et lisse, museau en goutte, toutes petites pattes, queue épaisse
    "Scinque": dict(B, head=(0.46, 0.38, 0.5), snout=0.5, tete_r=1.06, body=[(0.47, 0.41), (0.5, 0.43), (0.49, 0.42), (0.44, 0.37)],
                    blen=2.0, tail=2.1, tail_r=0.42, curl=0.4, leg=0.66, rear=0.75, eye=0.24, cells=11.0, dz=-0.1,
                    lisse=True, sourire=1.1, regard=(0.0, 0.1)),
    # trapu, tête large et plate, queue-réserve boudinée, perles
    "Heloderme": dict(B, head=(0.66, 0.44, 0.54), snout=0.42, tete_r=1.03, body=[(0.56, 0.41), (0.66, 0.47), (0.64, 0.46), (0.5, 0.39)],
                      blen=1.6, tail=1.5, tail_r=0.5, curl=0.45, leg=0.82, rear=0.85, eye=0.23, perles=True, cells=7.0,
                      somnole=True, fente=True, regard=(0.0, -0.15)),
    # disque plat, petite tête ronde de tortue, queue-massue à anneaux d'épines
    "Uromastyx": dict(B, head=(0.5, 0.45, 0.42), snout=0.26, tete_r=1.12, body=[(0.52, 0.38), (0.7, 0.44), (0.66, 0.43), (0.46, 0.34)],
                      blen=1.35, tail=1.5, tail_r=0.52, curl=0.2, leg=0.9, rear=0.95, eye=0.28, massue=True, cells=5.0,
                      sourire=1.15, regard=(0.0, 0.05)),
    # fin et élancé, museau pointu, grande gorge colorée en éventail, longues pattes arrière
    "Anolis": dict(B, head=(0.46, 0.4, 0.5), snout=0.72, body=[(0.36, 0.34), (0.42, 0.38), (0.38, 0.35), (0.28, 0.27)],
                   blen=1.2, tail=2.6, tail_r=0.2, curl=0.7, leg=1.05, rear=1.35, eye=0.27, gorge=True, pads=True, cells=6.0,
                   arcade=0.35, regard=(-0.3, 0.1)),
    # peau lisse, tête large souriante, branchies en plumes, nageoire caudale, doigts ronds
    "Salamandre": dict(B, head=(0.74, 0.46, 0.5), snout=0.34, body=[(0.5, 0.38), (0.55, 0.42), (0.52, 0.4), (0.44, 0.34)],
                       blen=1.5, tail=1.9, tail_r=0.36, curl=0.4, leg=0.78, rear=0.8, eye=0.22, branchies=True,
                       nageoire=True, pads=True, cells=0.0, sourire=1.3, regard=(0.0, 0.0)),
}


# ---------------------------------------------------------------- matières
def noeud(nt, t, **kw):
    n = nt.nodes.new(t)
    for k, v in kw.items():
        if k in n.bl_rna.properties:
            setattr(n, k, v)
        else:
            n.inputs[k].default_value = v
    return n


def plage(nt, src, a, b, lisse=False):
    n = noeud(nt, "ShaderNodeMapRange")
    if lisse:
        n.interpolation_type = "SMOOTHSTEP"
    n.inputs["From Min"].default_value, n.inputs["From Max"].default_value = a, b
    nt.links.new(src, n.inputs["Value"])
    return n.outputs["Result"]


def melange(nt, fac, a, b, mode="MIX"):
    n = noeud(nt, "ShaderNodeMix")
    n.data_type, n.blend_type = "RGBA", mode
    for s, v in ((6, a), (7, b)):
        if isinstance(v, tuple):
            n.inputs[s].default_value = (*v[:3], 1)
        else:
            nt.links.new(v, n.inputs[s])
    if isinstance(fac, (int, float)):
        n.inputs["Factor"].default_value = fac
    else:
        nt.links.new(fac, n.inputs["Factor"])
    return n.outputs[2]


def calcul(nt, op, a, b=0.0):
    n = noeud(nt, "ShaderNodeMath")
    n.operation = op
    for s, v in ((0, a), (1, b)):
        if isinstance(v, (int, float)):
            n.inputs[s].default_value = v
        else:
            nt.links.new(v, n.inputs[s])
    return n.outputs[0]


def peau(nom, e, pal, cells, y0, y1):
    """Écailles rondes en tuiles (style v4 validé) + motif propre à l'espèce + ventre clair."""
    SC, RIM, BELLY, ACC, ACC2 = pal[:5]
    m = bpy.data.materials.new(nom)
    m.use_nodes = True
    nt = m.node_tree
    bsdf = nt.nodes["Principled BSDF"]
    bsdf.inputs["Roughness"].default_value = 0.3
    bsdf.inputs["Coat Weight"].default_value = 0.4
    lk = nt.links.new
    tc = noeud(nt, "ShaderNodeTexCoord").outputs["Object"]
    sep = noeud(nt, "ShaderNodeSeparateXYZ")
    lk(tc, sep.inputs[0])
    x, y = sep.outputs["X"], sep.outputs["Y"]
    nsep = noeud(nt, "ShaderNodeSeparateXYZ")
    lk(noeud(nt, "ShaderNodeNewGeometry").outputs["Normal"], nsep.inputs[0])
    haut = plage(nt, nsep.outputs["Z"], -0.15, 0.15)
    bruit = noeud(nt, "ShaderNodeTexNoise")
    bruit.inputs["Scale"].default_value = 2.2
    lk(tc, bruit.inputs["Vector"])
    mp = noeud(nt, "ShaderNodeMapping")
    mp.inputs["Scale"].default_value = (1.0, 0.75, 1.0)
    lk(tc, mp.inputs["Vector"])
    vor = None
    if cells:
        vor = noeud(nt, "ShaderNodeTexVoronoi")
        vor.feature = "DISTANCE_TO_EDGE"
        vor.inputs["Scale"].default_value, vor.inputs["Randomness"].default_value = cells, 0.45
        lk(mp.outputs[0], vor.inputs["Vector"])
    # --- motif
    mo = e.get("motif", "uni")
    col = SC
    yn = plage(nt, calcul(nt, "ADD", y, calcul(nt, "MULTIPLY", calcul(nt, "SUBTRACT", bruit.outputs[0], 0.5), 0.35)), y0, y1)
    if mo in ("bandes", "rayures"):
        s = calcul(nt, "SINE", calcul(nt, "MULTIPLY", yn, 46 if mo == "bandes" else 80))
        col = melange(nt, calcul(nt, "MULTIPLY", plage(nt, s, 0.25, 0.45), haut), SC, ACC2)
    elif mo == "lignes":
        s = calcul(nt, "COSINE", calcul(nt, "MULTIPLY", x, 19))
        col = melange(nt, calcul(nt, "MULTIPLY", plage(nt, s, 0.35, 0.55), haut), SC, ACC)
    elif mo == "taches":
        v2 = noeud(nt, "ShaderNodeTexVoronoi")
        v2.inputs["Scale"].default_value = 2.7
        lk(tc, v2.inputs["Vector"])
        col = melange(nt, calcul(nt, "MULTIPLY", plage(nt, v2.outputs["Distance"], 0.36, 0.31), haut), SC, ACC)
        col = melange(nt, calcul(nt, "MULTIPLY", plage(nt, v2.outputs["Distance"], 0.19, 0.15), haut), col, ACC2)
    elif mo == "perles":
        v2 = noeud(nt, "ShaderNodeTexVoronoi")
        v2.inputs["Scale"].default_value, v2.inputs["Randomness"].default_value = cells or 7, 0.45
        lk(mp.outputs[0], v2.inputs["Vector"])
        s2 = noeud(nt, "ShaderNodeSeparateColor")
        lk(v2.outputs["Color"], s2.inputs[0])
        col = melange(nt, plage(nt, s2.outputs[0], 0.6, 0.62), SC, ACC)
        col = melange(nt, plage(nt, s2.outputs[1], 0.8, 0.82), col, ACC2)
    elif mo == "degrade":
        col = melange(nt, plage(nt, yn, 0.35, 0.8, True), SC, ACC)
    elif mo == "nebuleuse":
        b2 = noeud(nt, "ShaderNodeTexNoise")
        b2.inputs["Scale"].default_value, b2.inputs["Detail"].default_value = 1.7, 4
        lk(tc, b2.inputs["Vector"])
        col = melange(nt, plage(nt, b2.outputs[0], 0.48, 0.62, True), SC, ACC)
        b3 = noeud(nt, "ShaderNodeTexNoise")
        b3.inputs["Scale"].default_value = 2.3
        mp3 = noeud(nt, "ShaderNodeMapping")
        mp3.inputs["Location"].default_value = (5, 3, 1)
        lk(tc, mp3.inputs["Vector"])
        lk(mp3.outputs[0], b3.inputs["Vector"])
        col = melange(nt, plage(nt, b3.outputs[0], 0.55, 0.68, True), col, ACC2)
    elif mo == "arc":
        rp = noeud(nt, "ShaderNodeValToRGB")
        tons = ["F2505A", "F29A3A", "F2DC4A", "5AD07A", "3FB0F2", "8A5AF0", "F25AB8"]
        for k, hx in enumerate(tons):
            el = rp.color_ramp.elements[k] if k < 2 else rp.color_ramp.elements.new(k / (len(tons) - 1))
            el.position = k / (len(tons) - 1)
            el.color = (*I.rgb(hx), 1)
        lk(yn, rp.inputs[0])
        col = melange(nt, 0.55 if e.get("clair") else 0.0, rp.outputs[0], (1.0, 1.0, 1.0))
    # v8 : contre-ombrage (dos un peu plus sombre, ventre net et franc) : lecture du volume à distance
    dosf = plage(nt, nsep.outputs["Z"], 0.45, 0.95, True)
    col = melange(nt, calcul(nt, "MULTIPLY", dosf, 0.28), col, tuple(c * 0.55 for c in SC))
    corps = melange(nt, plage(nt, nsep.outputs["Z"], -0.2, -0.5, True), col, BELLY)
    if vor:
        # v8 : joints plus fins et moins contrastés (teinte du corps assombrie vers le joint), écailles plus grandes
        lisse = e.get("_lisse")
        dome = plage(nt, vor.outputs["Distance"], 0.0, 0.07 if lisse else 0.12, True)
        eclat = plage(nt, vor.outputs["Distance"], 0.3, 0.48)
        k = 0.8 if e.get("metal") else 0.6
        brill = melange(nt, calcul(nt, "MULTIPLY", eclat, 0.3 if lisse else 0.55), corps,
                        tuple(min(1, c * k + 0.12) for c in RIM), "SCREEN")
        joint = melange(nt, 0.35 if lisse else 0.6, corps, RIM, "MULTIPLY" if lisse else "MIX")
        fin = melange(nt, dome, joint, brill)
        bp = noeud(nt, "ShaderNodeBump")
        bp.inputs["Strength"].default_value, bp.inputs["Distance"].default_value = 0.9, 0.04
        lk(dome, bp.inputs["Height"])
        lk(bp.outputs[0], bsdf.inputs["Normal"])
    else:  # peau lisse et humide : reflet doux sur le dos
        fin = melange(nt, plage(nt, nsep.outputs["Z"], 0.55, 1.0, True), corps, tuple(c * 0.45 + 0.06 for c in RIM), "SCREEN")
    if isinstance(fin, tuple):
        bsdf.inputs["Base Color"].default_value = (*fin, 1)
    else:
        lk(fin, bsdf.inputs["Base Color"])
    return m


# ---------------------------------------------------------------- un lézard
class Lezard:
    def __init__(self, sid):
        self.id, self.e = sid, I.ESPECES[sid]
        e = self.e
        self.rnd = random.Random(sid)
        M = self.M = dict(MORPHOS[e["morpho"]])
        kc, kt = e.get("corps", 1.0), e.get("tete", 1.0)
        M["head"] = tuple(a * kt for a in M["head"])
        M["snout"] *= kt
        M["body"] = [(a * kc, b * kc) for a, b in M["body"]]
        M["tail_r"] *= kc
        M["tail"] *= e.get("queue_l", 1.0)
        M["leg"] *= e.get("pattes", 1.0)
        M["eye"] *= e.get("oeil", 1.0) * (0.5 + 0.5 * kt)
        self.ex = set(e.get("extra", []))
        p = [I.rgb(h) for h in e["pal"]]
        self.pal = p
        self.parts, self.neon = [], []
        hw, hh, hl = M["head"]
        self.y_neck = -M["blen"] / 2
        self.dz = M["dz"]
        self.hc = V((0, self.y_neck - hl * 0.95, 0.62 + hh * 0.35 + self.dz))
        self.museau = self.hc + V((0, -hl - M["snout"] * 0.55, -hh * 0.35))
        y0, y1 = self.museau.y, M["blen"] / 2 + M["tail"]
        self.skin = peau("Ecailles", dict(e, _lisse=M["lisse"]), p, M["cells"], y0, y1)
        P = L.principled
        self.m = dict(
            lid=P("Paupiere", tuple(c * 0.85 + 0.04 for c in p[0]), rough=0.35), acc=P("Accent", p[3], rough=0.35),
            acc2=P("Accent2", p[4], rough=0.35), bouche=P("Bouche", (0.07, 0.02, 0.03)), joue=P("Joues", p[6]),
            griffe=P("Griffes", (0.95, 0.92, 0.85)), blanc=P("Reflet", (1, 1, 1)), pupille=P("Pupille", (0.01, 0.01, 0.015)),
            iris_o=P("IrisBord", tuple(c * 0.35 for c in p[5])), iris=P("Iris", p[5]),
            iris_i=P("IrisCoeur", tuple(min(1, c * 0.6 + 0.4) for c in p[5])), sombre=P("Sombre", tuple(c * 0.6 for c in p[1])),
            or_=P("Or", I.rgb("F2C23A")), roche=P("Roche", tuple(c * 0.5 + 0.12 for c in p[1])), neon=P("Neon", p[7], emit=p[7], emit_strength=2.5),
            mousse=P("Mousse", I.rgb("5FA03A")), vert=P("Feuille", I.rgb("8FD04A")), fleur=P("Fleur", I.rgb("FF9AC8")),
            jaune=P("Coeur", I.rgb("FFD84A")), glace=P("Glace", I.rgb("DDF6FF")))
        self.membres = self.pattes()
        self.tronc()
        self.tete()
        self.queue()
        self.ornements()
        for x in sorted(self.ex):
            getattr(self, "x_" + x)()

    # ---------------- outils
    def add(self, obj, tag, tri=0):
        if tri:
            L.decimate_to(obj, tri)
        L.tag_part(obj, tag)
        (self.neon if obj.data.materials and obj.data.materials[0] == self.m["neon"] else self.parts).append(obj)
        return obj

    def boule(self, c, r, mat, tag, seg=10, rings=7, rot=None):
        r = (r, r, r) if isinstance(r, (int, float)) else r
        return self.add(L.uv_sphere("B", c, r, self.m.get(mat, mat), seg, rings, rot), tag)

    def cone(self, a, b, r, mat, tag, seg=6):
        return self.add(L.cone("C", a, b, r, self.m.get(mat, mat), seg), tag)

    def maille(self, vs, fs, mat, tag, lisse=False):
        me = bpy.data.meshes.new("M")
        me.from_pydata([tuple(v) for v in vs], [], fs)
        bm = bmesh.new()
        bm.from_mesh(me)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(me)
        bm.free()
        o = L.link(bpy.data.objects.new("M", me))
        me.materials.append(self.m.get(mat, mat))
        for p in me.polygons:
            p.use_smooth = lisse
        return self.add(o, tag)

    def lame(self, a, b, w, ep, mat, tag, large=None, ventre=0.4):
        """Lame en losange de a vers b : largeur w selon « large », épaisseur ep."""
        a, b = V(a), V(b)
        d = (b - a).normalized()
        large = V(large) if large else (d.cross(UP) if abs(d.z) < 0.95 else V((1, 0, 0)))
        s = (large - d * large.dot(d)).normalized()
        n = d.cross(s)
        c = a.lerp(b, ventre)
        vs = [a, b, c + s * w, c - s * w, c + n * ep, c - n * ep]
        return self.maille(vs, [(0, 2, 4), (0, 4, 3), (0, 3, 5), (0, 5, 2), (1, 4, 2), (1, 3, 4), (1, 5, 3), (1, 2, 5)], mat, tag)

    def nappe(self, vs, fs, ep, mat, tag):
        """Membrane à deux faces, légèrement épaisse."""
        o = self.maille(vs, fs, mat, tag)
        md = o.modifiers.new("Ep", "SOLIDIFY")
        md.thickness = ep
        L.apply_all(o)
        if not o.data.attributes.get("part"):
            L.tag_part(o, tag)
        return o

    def anneau(self, c, nrm, R, r, mat, tag, n=28, k=5):
        nrm = V(nrm).normalized()
        a = nrm.orthogonal().normalized()
        b = nrm.cross(a)
        vs, fs = [], []
        for i in range(n):
            t = 2 * math.pi * i / n
            o = a * math.cos(t) + b * math.sin(t)
            for j in range(k):
                u = 2 * math.pi * j / k
                vs.append(V(c) + o * (R + r * math.cos(u)) + nrm * r * math.sin(u))
        for i in range(n):
            for j in range(k):
                fs.append((i * k + j, ((i + 1) % n) * k + j, ((i + 1) % n) * k + (j + 1) % k, i * k + (j + 1) % k))
        return self.maille(vs, fs, mat, tag, True)

    def cristal(self, a, b, r, mat, tag, n=5):
        a, b = V(a), V(b)
        d = (b - a).normalized()
        s = d.orthogonal().normalized()
        t = d.cross(s)
        vs = [a, b]
        for i in range(n):
            q = 2 * math.pi * i / n
            vs.append(a.lerp(b, 0.68) + (s * math.cos(q) + t * math.sin(q)) * r)
        for i in range(n):
            q = 2 * math.pi * i / n
            vs.append(a + (s * math.cos(q) + t * math.sin(q)) * r * 0.75)
        fs = []
        for i in range(n):
            j = (i + 1) % n
            fs += [(1, 2 + i, 2 + j), (2 + i, 2 + n + i, 2 + n + j, 2 + j), (0, 2 + n + j, 2 + n + i)]
        return self.maille(vs, fs, mat, tag)

    def toucher(self, c, d, loin=1.6):
        """Point de la peau vu depuis l'extérieur dans la direction d autour de c -> (point, normale)."""
        d = V(d).normalized()
        h = self.bvh.ray_cast(V(c) + d * loin, -d, loin * 1.2)
        if h[0] is None:
            return V(c) + d * 0.3, d
        return h[0], (h[1] if h[1].dot(d) > 0 else d)

    def axe(self, f):
        """Colonne vertébrale : f 0 = nuque, 1 = bassin, 2 = bout de la queue -> (centre, tag, rayon)."""
        M = self.M
        if f <= 1:
            y = self.y_neck + 0.05 + (M["blen"] - 0.1) * f
            return V((0, y, 0.57 + self.dz)), 0, M["body"][min(3, int(f * 3.99))][1]
        g = (f - 1) * (len(self.q) - 1)
        i = min(len(self.q) - 2, int(g))
        return self.q[i].lerp(self.q[i + 1], g - i), 5, self.qr[i] + (self.qr[i + 1] - self.qr[i]) * (g - i)

    def dos(self, f, a=0.0):
        """Point du dos à la fraction f, à l'angle a (degrés, 0 = dessus)."""
        c, tag, r = self.axe(f)
        t = math.radians(a)
        p, n = self.toucher(c, (math.sin(t), 0, math.cos(t)), 1.6 if tag == 0 else max(0.5, r * 3))
        return p, n, tag, r

    # ---------------- corps
    def pattes(self):
        M, e = self.M, self.e
        br, blen = M["body"], M["blen"]
        LG = {}
        sk = self.skin
        if e.get("pattes_acc"):
            sk = peau("EcaillesPattes", dict(e, motif="uni"), [self.pal[3], self.pal[1]] + self.pal[2:], M["cells"], -2, 2)
        for tag, (sx, front) in {1: (1, True), 2: (-1, True), 3: (1, False), 4: (-1, False)}.items():
            k = M["leg"] * (1.0 if front else M["rear"])
            sh = V((sx * br[1][0] * 0.75, self.y_neck + 0.25 if front else blen / 2 - 0.1, 0.52 + self.dz * 0.7))
            el = sh + V((sx * 0.32 * k, (-0.08 if front else 0.12) * k, 0.02))
            wr = V((el.x + sx * 0.06, el.y + (-0.1 if front else 0.0), 0.1))
            LG[tag] = [sh, el, wr]
            self.add(L.chain([sh, el, wr], [0.17 * k, 0.13 * k, 0.1 * k], "Patte", sk, 2), tag, 190)
            g = e.get("doigts", 1.0)
            if M["mains"]:  # pince de caméléon : deux gros doigts opposés
                for j in (-1, 1):
                    tip = wr + V((sx * 0.05 + j * 0.1, -0.16 - 0.02 * j, -0.06))
                    self.add(L.chain([wr, tip], [0.085, 0.07], "Doigt", sk, 1), tag, 40)
                    self.boule(tip + V((0, -0.02, -0.01)), 0.055, "acc", tag, 7, 5)
                continue
            n = 4 if M["pads"] else 3
            for j in range(n):
                a = math.radians(-35 + j * (70 / (n - 1))) * (1 if sx > 0 else -1)
                d = V((math.sin(a) * sx * 0.7 + sx * 0.3, -math.cos(a), 0)).normalized()
                tip = wr + d * 0.22 * k * (0.7 + 0.3 * g) + V((0, 0, -0.06))
                self.cone(wr + V((0, 0, -0.01)), tip + d * 0.05, 0.06 * k, sk, tag, 5)
                if M["pads"]:
                    self.boule(tip + d * 0.03, 0.075 * k * g, "acc", tag, 8, 5)
                else:
                    self.cone(tip - d * 0.02, tip + d * 0.1, 0.03, "griffe", tag, 4)
        return LG

    def tronc(self):
        M, yn, z = self.M, self.y_neck, self.dz
        blen = M["blen"]
        o = L.chain([V((0, yn - 0.35, 0.64 + z)), V((0, yn + blen * 0.3, 0.58 + z)), V((0, yn + blen * 0.7, 0.55 + z)),
                     V((0, blen / 2 + 0.1, 0.5 + z))], M["body"], "Tronc", self.skin, 2)
        self.add(o, 0, 620)
        self.corps_o = o

    def calotte(self, c, r, g, mat, tag, seg=16, rings=10, seuil=0.0):
        """Avant d'une sphère (côté g) : moitié moins de triangles qu'une sphère pleine."""
        o = L.uv_sphere("Cal", V(c), (r, r, r), self.m.get(mat, mat), seg, rings, V((0, 0, 1)).rotation_difference(V(g)).to_euler())
        b = bmesh.new()
        b.from_mesh(o.data)
        bmesh.ops.delete(b, geom=[v for v in b.verts if (v.co - V(c)).normalized().dot(V(g)) < seuil - 0.12], context="VERTS")
        b.to_mesh(o.data)
        b.free()
        return self.add(o, tag)

    def ovale(self, c, cote, vue, r, mat, tag, seg=14, rings=9, calotte=False):
        """Ellipsoïde orienté : r = (demi-axe latéral, selon la vue, vertical)."""
        vue = V(vue).normalized()
        cote = (V(cote) - vue * V(cote).dot(vue)).normalized()
        haut = cote.cross(vue).normalized()
        from mathutils import Matrix
        mx = Matrix((cote, vue, haut)).transposed()
        o = L.uv_sphere("O", V((0, 0, 0)), (1, 1, 1), self.m.get(mat, mat), seg, rings)
        o.data.transform(mx.to_4x4() @ Matrix.Diagonal((*r, 1.0)))
        o.data.transform(Matrix.Translation(V(c)))
        if calotte:
            b = bmesh.new()
            b.from_mesh(o.data)
            bmesh.ops.delete(b, geom=[v for v in b.verts if (v.co - V(c)).normalized().dot(vue) < -0.1], context="VERTS")
            b.to_mesh(o.data)
            b.free()
        return self.add(o, tag)

    def tete(self):
        M, e, hc, st, m = self.M, self.e, self.hc, self.museau, self.m
        hw, hh, hl = M["head"]
        k = M["tete_r"]
        t = self.add(L.chain([hc + V((0, hl * 0.9, -hh * 0.25)), hc, hc + V((0, -hl * 0.6, -hh * 0.12)), st],
                             [(hw * 0.85 * k, hh * 0.85 * k), (hw * k, hh * k), (hw * 0.86 * k, hh * 0.8 * k), (hw * 0.45, hh * 0.42)],
                             "Tete", self.skin, 2), 7, 700)
        self.tete_o = t
        bm = bmesh.new()
        bm.from_mesh(t.data)
        bt = BVHTree.FromBMesh(bm)
        bm.free()
        ER = M["eye"]
        self.yeux = {}
        m["contour"] = L.principled("Contour", tuple(c * 0.12 + 0.01 for c in self.pal[5]), rough=0.3)
        fente = M["fente"]
        for s, tag in ((-1, 8), (1, 9)):
            if M["tourelle"]:
                c = hc + V((s * hw * 0.78, -hl * 0.4, hh * 0.22))
                look = V((s * 0.8, -0.62, 0.1)).normalized()
                self.boule(c - look * ER * 0.3, (ER * 1.17,) * 3, self.skin, 7, 14, 9)
            else:
                c = hc + V((s * hw * 0.62 * k, -hl * 0.42, hh * 0.35))
                look = V((s * 0.42, -0.9, 0.05)).normalized()
            self.yeux[s] = (c, look)
            gx, gz = M["regard"]
            if gx > 5:  # caméléon : chaque œil regarde ailleurs
                g = (look + (V((0, -0.45, 0.05)) if s < 0 else V((0, 0.35, 0.4)))).normalized()
            else:
                g = (look + V((0, gx, gz))).normalized()
            cote = g.cross(UP).normalized()
            # couches de l'œil, chacune dépasse la précédente d'au moins 0,04 R (pas de chevauchement en escalier)
            # couches de l'œil (calottes avant seulement : l'arrière est caché dans le globe), chacune dépasse la
            # précédente d'au moins 0,04 R (pas de chevauchement en escalier)
            self.boule(c, ER, "lid", 7, 12, 8)                                    # globe couleur de peau (enchâssé)
            self.calotte(c + g * ER * 0.1, ER * 0.96, g, "contour", 7, 18, 10)    # bord sombre (lisible de loin)
            self.calotte(c + g * ER * 0.18, ER * 0.9, g, "iris_o", 7, 16, 10)
            self.calotte(c + g * ER * 0.28, ER * 0.82, g, "iris", 7, 16, 10)
            self.calotte(c + g * ER * 0.56 - UP * ER * 0.1, ER * 0.56, g, "iris_i", 7, 12, 8, 0.25)  # cœur clair en bas
            self.ovale(c + g * ER * 0.8, cote, g, (ER * (0.17 if fente else 0.42), ER * 0.36, ER * (0.58 if fente else 0.47)),
                       "pupille", 7, 14, 9, calotte=True)
            hc_ = UP - g * UP.dot(g)
            self.boule(c + g * ER * 0.98 + hc_ * ER * 0.34 - cote * s * ER * 0.24, ER * 0.22, "blanc", 7, 8, 5)
            self.boule(c + g * ER * 1.04 - hc_ * ER * 0.28 + cote * s * ER * 0.2, ER * 0.1, "blanc", 7, 6, 4)
            # paupière INFÉRIEURE : sous l'œil au repos ; -115° autour de X (clignement des animations) la monte devant
            lid = L.uv_sphere("Paupiere", c, (ER * 1.27,) * 3, m["lid"], 14, 9)  # couvre aussi pupille et reflets une fois fermée
            b = bmesh.new()
            b.from_mesh(lid.data)
            axe = V((0, 0.28, -0.96)).normalized()
            bmesh.ops.delete(b, geom=[v for v in b.verts if (v.co - c).normalized().dot(axe) < 0.22], context="VERTS")
            b.to_mesh(lid.data)
            b.free()
            md = lid.modifiers.new("Ep", "SOLIDIFY")
            md.thickness = ER * 0.06
            L.apply_all(lid)
            self.add(lid, tag)
            if M["somnole"]:  # héloderme : paupière haute mi-close, fixe (air endormi)
                cap = L.uv_sphere("Somnole", c, (ER * 1.2,) * 3, m["lid"], 16, 10)
                b = bmesh.new()
                b.from_mesh(cap.data)
                axe = V((s * 0.1, -0.45, 0.89)).normalized()
                bmesh.ops.delete(b, geom=[v for v in b.verts if (v.co - c).normalized().dot(axe) < 0.42], context="VERTS")
                b.to_mesh(cap.data)
                b.free()
                self.add(cap, 7)
            ar = M["arcade"] + max(0.0, e.get("sourcils", 1.0) - 1.0) * 1.2
            if ar > 0:  # arcade sourcilière inclinée vers le museau : air décidé, malin ou bougon
                self.ovale(c + UP * ER * (0.92 - 0.1 * ar) + V((s * ER * 0.05, ER * 0.1, 0)),
                           V((math.cos(s * 0.45 * ar), 0, math.sin(s * 0.45 * ar))), V((0, -1, 0.15)),
                           (ER * 0.95, ER * 0.6, ER * 0.24 * (0.8 + 0.4 * ar)), self.skin, 7, 10, 6)
        # sourire posé sur la peau, joues, narines
        large = e.get("sourire", 1.0) * M["sourire"]
        arc = []
        for k in range(9):
            t_ = (k / 8 - 0.5) * 2
            q = st + V((t_ * hw * 0.55 * large, 0.05 + abs(t_) ** 1.6 * hl * 0.55, -hh * 0.12 + abs(t_) * hh * 0.18 * large))
            h = bt.find_nearest(q)
            arc.append(h[0] + h[1] * 0.004 if h[0] else q)
        self.add(L.chain(arc, [0.03] * 9, "Bouche", m["bouche"], 1), 7, 120)
        for s in (-1, 1):
            q = bt.find_nearest(st + V((s * hw * 0.6, hl * 0.55, hh * 0.1)))
            self.boule(q[0] + q[1] * 0.01, (0.12, 0.06, 0.075), "joue", 7, 8, 5)
            q = bt.find_nearest(st + V((s * 0.09, -0.02, hh * 0.28)))
            self.boule(q[0], 0.028, "bouche", 7, 6, 4)
        if M["tongue"]:
            t0 = st + V((0, 0.02, -hh * 0.12))
            t1 = t0 + V((0, -0.28, -0.05))
            self.add(L.chain([t0, t1], [0.045, 0.04], "Langue", m["joue"], 1), 7, 40)
            for s in (-1, 1):
                self.cone(t1, t1 + V((s * 0.09, -0.15, -0.03)), 0.035, "joue", 7, 4)
        elif e.get("langue"):
            q = bt.find_nearest(st + V((0.03, -0.05, -hh * 0.22)))[0]
            self.boule(q + V((0, -0.05, -0.02)), (0.1, 0.15, 0.035), "joue", 7, 10, 6, (0.45, 0, 0))

    def queue(self):
        M, blen, z = self.M, self.M["blen"], self.dz
        pts, n = [], 7
        if M["spirale"]:
            n = 17
            R = 0.46
            for i in range(n):
                f = i / (n - 1)
                if f < 0.25:
                    pts.append(V((0, blen / 2 + 0.05 + M["tail"] * 0.42 * f / 0.25, 0.5 + z - 0.1 * f / 0.25)))
                else:
                    a = (f - 0.25) / 0.75 * math.pi * 3.3
                    r = R * (1 - 0.78 * (f - 0.25) / 0.75)
                    c = V((0, blen / 2 + 0.05 + M["tail"] * 0.42, 0.4 + z + R))
                    pts.append(c + V((0.05 * f, r * math.sin(a), -r * math.cos(a))))
        else:
            for i in range(n):
                f = i / (n - 1)
                ang = f * f * M["curl"] * 2.4
                y = blen / 2 + 0.05 + M["tail"] * f
                pts.append(V((0.9 * (1 - math.cos(ang)) * M["curl"], y - 0.6 * math.sin(ang) * M["curl"] * f,
                              0.5 + z * (1 - f) - 0.38 * f + 0.25 * math.sin(ang) * M["curl"] * f)))
        p = {"Heloderme": 0.75, "Scinque": 0.95, "Uromastyx": 0.55, "Moloch": 0.9, "Cameleon": 0.8}.get(self.e["morpho"], 1.2)
        rr = [max(0.035, M["tail_r"] * (1 - i / (n - 1)) ** p) for i in range(n)]
        if self.e["morpho"] == "Heloderme":  # boudins de réserve
            rr = [r * (1.0 if i % 2 else 1.14) for i, r in enumerate(rr)]
        self.q, self.qr = pts, rr
        o = self.add(L.chain(pts, rr, "Queue", self.skin, 2), 5, 620 if M["spirale"] else 420)
        bm = bmesh.new()
        for x in (self.corps_o, self.tete_o, o):
            bm.from_mesh(x.data)
        self.bvh = BVHTree.FromBMesh(bm)
        bm.free()
        # bout de queue propre à l'espèce
        b = pts[-1]
        d = (pts[-1] - pts[-2]).normalized()
        u = (UP - d * UP.dot(d)).normalized() if abs(d.z) < 0.95 else V((0, -1, 0))
        s = d.cross(u)
        t = self.e.get("queue", "normale")
        a0 = b - d * 0.08
        if t == "flamme":
            for k, (o_, h, w, mt) in enumerate(((V(), 0.85, 0.2, "neon"), (u * 0.12, 0.62, 0.17, "acc"), (-u * 0.1, 0.55, 0.15, "acc2"), (s * 0.12, 0.5, 0.14, "acc"), (-s * 0.12, 0.5, 0.14, "acc2"))):
                self.lame(a0, b + (d + UP * 0.35) * h + o_ * 2.4, w, 0.06, mt, 5, s if k % 2 else u)
        elif t == "cristal":
            for k, o_ in enumerate((V(), u * 0.5, -u * 0.4, s * 0.5, -s * 0.5)):
                self.cristal(a0, b + (d + o_).normalized() * (0.6 - 0.06 * k), 0.12, ("glace" if "givre" in self.ex else "acc", "acc2", "neon")[k % 3], 5)
        elif t == "eclair":
            q = [a0, b + d * 0.25 + s * 0.16, b + d * 0.3 - s * 0.1, b + d * 0.62 + s * 0.12, b + d * 0.62 - s * 0.14, b + d * 1.05]
            for i in range(5):
                self.lame(q[i], q[i + 1] + (q[i + 1] - q[i]) * 0.1, 0.1, 0.05, "neon" if i % 2 else "acc", 5, s, 0.5)
        elif t == "plumes":
            for k in range(7):
                a = math.radians(-60 + 20 * k)
                v = (d * math.cos(a) + s * math.sin(a) + UP * 0.12).normalized()
                self.lame(a0, b + v * (0.95 - 0.1 * abs(k - 3)), 0.12, 0.025, ("acc", "acc2", "acc", "acc2")[k % 4], 5, v.cross(UP), 0.65)
                self.boule(b + v * (0.8 - 0.1 * abs(k - 3)), (0.05, 0.05, 0.035), "neon", 5, 6, 4)
        elif t == "comete":
            for k in range(6):
                a = k * math.pi / 3
                o_ = (u * math.cos(a) + s * math.sin(a)) * 0.16
                self.lame(a0 + o_ * 0.3, b + d * (0.75 + 0.2 * (k % 2)) + o_ * 1.5, 0.09, 0.04, ("acc", "acc2", "neon")[k % 3], 5)
            self.boule(b, 0.15, "neon", 5, 10, 7)
        elif t == "etoile":
            self.boule(b + d * 0.18, 0.15, "neon", 5, 10, 7)
            for k in range(6):
                a = k * math.pi / 3
                v = u * math.cos(a) + d * math.sin(a)
                self.cone(b + d * 0.18 + v * 0.1, b + d * 0.18 + v * 0.42, 0.06, "acc" if k % 2 else "acc2", 5, 4)

    # ---------------- ornements propres à la morphologie
    def ornements(self):
        M, e, hc, yn, blen = self.M, self.e, self.hc, self.y_neck, self.M["blen"]
        hw, hh, hl = M["head"]
        K = e.get("crete", 1.0) * M["crete_k"]
        eclair = "eclairs" in self.ex
        if M["sail_head"]:
            prev = None
            for k in range(6):
                p, n = self.toucher(hc + V((0, hl * (-0.25 + 0.22 * k), 0)), UP)
                tip = p + V((0, 0.2 + 0.03 * k, (0.34 + 0.2 * math.sin(k / 5 * math.pi)) * K))
                self.cone(p - UP * 0.05, tip, 0.06, "acc", 7, 5)
                if prev:
                    self.nappe([prev[0] - UP * 0.03, p - UP * 0.03, p.lerp(tip, 0.82), prev[0].lerp(prev[1], 0.82)], [(0, 1, 2, 3)], 0.03, "neon" if eclair and k % 2 else "acc2", 7)
                prev = (p, tip)
        if M["sail_back"]:
            prev = None
            for k in range(10):
                p, n, tag, r = self.dos(0.06 + k * 0.115)
                h = 0.52 * math.sin((k + 1) / 11 * math.pi) ** 0.8 * K + 0.05
                tip = p + V((0, 0.1 + (0.1 if k % 2 and eclair else 0), h * (0.7 if eclair and k % 2 else 1)))
                self.cone(p - UP * 0.05, tip, 0.05, "acc", tag, 5)
                if prev:
                    self.nappe([prev[0] - UP * 0.03, p - UP * 0.03, p.lerp(tip, 0.85), prev[0].lerp(prev[1], 0.85)], [(0, 1, 2, 3)], 0.03, "acc2", tag)
                prev = (p, tip)
        if M["frill"]:
            for et in range(2 if e.get("double") else 1):
                n = 13
                n = 15
                R = 0.8 - 0.2 * et
                vs, fs = [], []
                for k in range(n):
                    a = (k / (n - 1) - 0.5) * math.pi * 1.45
                    o = V((math.sin(a), 0, math.cos(a)))
                    b = V((0, yn - 0.16 - 0.1 * et, 0.62 + self.dz)) + V((o.x * hw * 0.78, 0, o.z * hh * 0.78))
                    tip = b + o * R * (1.0 if k % 2 == 0 else 0.84) + V((0, 0.5, 0))  # rabattue en arrière au repos
                    vs += [b, tip]
                    self.cone(b, tip + (tip - b) * 0.12, 0.07 if k % 2 == 0 else 0.045, "or_" if et else "acc", 10, 5)
                for k in range(n - 1):
                    fs.append((2 * k, 2 * k + 2, 2 * k + 3, 2 * k + 1))
                self.nappe(vs, fs, 0.035, "acc2" if et == 0 else "acc", 10)
                # liseré clair au bord : la forme se lit de loin
                self.add(L.chain([vs[2 * k + 1] for k in range(n)], [0.03] * n, "Lisere", self.m["acc" if et == 0 else "or_"], 1), 10, 160)
        if M["horns"]:
            for s in (-1, 1):
                b, _ = self.toucher(hc + V((s * hw * 0.42, hl * 0.2, 0)), UP)
                self.cone(b - UP * 0.05, b + V((s * 0.18, 0.35, 0.3)), 0.08, "acc", 7, 7)
        if M["spikes"]:
            for i in range(11):
                p, n, tag, r = self.dos(0.05 + i * 0.15)
                h = 0.2 * (1 - i / 12) + 0.05
                self.cone(p - UP * 0.04, p + V((0, 0.07, h)), 0.06, "acc", tag, 5)
        if M["bumps"]:
            for k in range(10):
                p, n, tag, r = self.dos(0.04 + k * 0.15)
                self.boule(p, (0.075, 0.1, 0.06), "acc", tag, 8, 5)
        if M["tourelle"]:  # casque + petite crête du caméléon
            b = hc + V((0, hl * 0.35, hh * 0.45))
            self.add(L.chain([hc + V((0, -hl * 0.1, hh * 0.45)), b + V((0, 0.12, 0.16)), b + V((0, 0.4, 0.42 * M["crete_k"]))], [(hw * 0.62, 0.26), (hw * 0.52, 0.27), (0.08, 0.09)], "Casque", self.skin, 2), 7, 190)
            for s in (-1, 1):
                for k in range(4):
                    q = hc + V((s * hw * (0.62 - 0.14 * k), hl * (0.05 + 0.2 * k), hh * (0.75 + 0.2 * k)))
                    self.boule(q, 0.055, "acc", 7, 7, 5)
            for i in range(12):
                p, n, tag, r = self.dos(0.04 + i * 0.1)
                self.cone(p - UP * 0.03, p + V((0, 0.05, 0.13 - 0.004 * i)), 0.05, "acc", tag, 4)
            for i in range(5):  # barbe
                p, n = self.toucher(hc + V((0, -hl * 0.9 + i * 0.16, -0.1)), -UP)
                self.cone(p + UP * 0.03, p + V((0, 0.04, -0.12)), 0.045, "acc", 7, 4)
        if M["fanon"]:
            p0 = hc + V((0, -hl * 0.75, -hh * 0.5))
            p1 = V((0, yn - 0.02, 0.36 + self.dz))
            vs = [p0, p0.lerp(p1, 0.33) + V((0, 0, -0.27)), p0.lerp(p1, 0.66) + V((0, 0.02, -0.3)), p1, p0.lerp(p1, 0.5) + V((0, 0.02, 0.12))]
            self.nappe(vs, [(0, 1, 4), (1, 2, 4), (2, 3, 4)], 0.07, "acc", 7)
            for k in range(4):
                q = vs[0].lerp(vs[1], k / 3) if k < 3 else vs[2]
                self.cone(q + UP * 0.02, q + V((0, 0.0, -0.1)), 0.035, "acc2", 7, 4)
            for s in (-1, 1):  # disque de joue
                q, n = self.toucher(hc + V((0, hl * 0.2, -hh * 0.28)), (s, -0.15, -0.15))
                self.boule(q, (0.06, 0.13, 0.13), "acc2", 7, 10, 7)
            for i in range(17):  # crête en peigne
                p, n, tag, r = self.dos(0.02 + i * 0.1)
                h = (0.4 if tag == 0 else 0.34 * (1 - (i - 9) / 10)) * (0.8 + 0.2 * (i % 2)) * K
                self.lame(p - UP * 0.06, p + V((0, 0.16, h)), 0.085, 0.03, ("glace" if "givre" in self.ex else "acc") if i % 2 else "acc2", tag, (0, 1, 0), 0.3)
            for i in range(3):
                p, n = self.toucher(hc + V((0, hl * (-0.1 + 0.35 * i), 0)), UP)
                self.lame(p - UP * 0.05, p + V((0, 0.14, 0.2 + 0.08 * i)), 0.07, 0.03, "acc", 7, (0, 1, 0), 0.3)
        if M["epines"]:
            k = e.get("epines", 1.0)
            for i in range(7):
                for a in (-78, -45, -15, 15, 45, 78):
                    p, n, tag, r = self.dos(0.05 + i * 0.155 + (0.05 if (a // 10) % 2 else 0), a + self.rnd.uniform(-5, 5))
                    if tag:
                        continue
                    h = (0.36 if abs(a) in (45, 15) else 0.27) * k * self.rnd.uniform(0.85, 1.15)
                    self.cone(p - n * 0.05, p + (n + V((0, 0.25, 0))).normalized() * h, 0.085, "acc", tag, 5)
            for i in range(6):
                for a in (-70, 0, 70):
                    p, n, tag, r = self.dos(1.12 + i * 0.14, a)
                    self.cone(p - n * 0.03, p + (n + V((0, 0.4, 0))).normalized() * 0.2 * k * (1 - i / 9), 0.05, "acc", tag, 4)
            for s in (-1, 1):  # cornes de front et bosse de nuque
                b, _ = self.toucher(hc + V((s * hw * 0.5, hl * 0.1, 0)), UP)
                self.cone(b - UP * 0.06, b + V((s * 0.16, 0.1, 0.42 * k)), 0.11, "acc2", 7, 6)
            b, _ = self.toucher(V((0, yn - 0.12, 0.7)), UP)
            self.boule(b, (0.26, 0.22, 0.2), self.skin, 7, 10, 7)
            for s in (-1, 1):
                self.cone(b + V((s * 0.1, 0, 0.06)), b + V((s * 0.2, 0.05, 0.34 * k)), 0.08, "acc", 7, 5)
        if M["perles"]:
            for i in range(12):
                for a in (-50, -17, 17, 50):
                    p, n, tag, r = self.dos(0.05 + i * 0.12 + (0.06 if abs(a) > 20 else 0), a)
                    self.boule(p, 0.055 if tag == 0 else 0.045, "acc" if (i + a // 10) % 3 else "acc2", tag, 6, 4)
        if M["massue"]:
            for i in range(7):
                c, tag, r = self.axe(1.08 + i * 0.13)
                for j in range(7):
                    a = -96 + 32 * j
                    p, n, tag, r = self.dos(1.08 + i * 0.13, a)
                    self.cone(p - n * 0.05, p + (n + V((0, 0.5, 0))).normalized() * (0.3 - 0.012 * i), 0.09, "acc" if j % 2 else "acc2", 5, 4)
            b = self.q[-1]
            self.boule(b, (0.2, 0.2, 0.17), "acc", 5, 10, 7)
            for i in range(5):  # collier d'écailles
                p, n, tag, r = self.dos(0.02, -70 + 35 * i)
                self.boule(p, (0.1, 0.06, 0.06), "acc", tag, 7, 5)
        if M["gorge"]:
            p0 = hc + V((0, -hl * 0.85, -hh * 0.5))
            p1 = V((0, yn + 0.12, 0.34 + self.dz))
            vs, fs = [p0.lerp(p1, 0.5) + V((0, 0, 0.1))], []
            for k in range(9):
                a = math.pi * k / 8
                mid = p0.lerp(p1, 0.5)
                vs.append(mid + (p0 - mid) * math.cos(a) * 1.15 + V((0, -0.08, -0.62)) * math.sin(a))
            fs = [(0, k + 1, k + 2) for k in range(8)]
            self.nappe(vs, fs, 0.05, "acc", 7)
            vs2 = [vs[0]] + [vs[0].lerp(v, 0.6) for v in vs[1:]]
            self.nappe(vs2, fs, 0.075, "acc2", 7)
        if M["branchies"]:
            for s in (-1, 1):
                for j, (dy, dz, l) in enumerate(((0.0, 0.5, 0.5), (0.12, 0.2, 0.56), (0.2, -0.1, 0.46))):
                    b, _ = self.toucher(hc + V((0, hl * 0.35 + dy, 0)), (s, 0, dz))
                    t = b + V((s * l, 0.22, dz * 0.75 + 0.12))
                    self.cone(b, t, 0.065, "acc", 7, 5)
                    for q in range(4):
                        o = b.lerp(t, 0.35 + 0.2 * q)
                        for w in (-1, 1):
                            self.lame(o, o + V((s * 0.1, 0.06, w * 0.17)), 0.05, 0.02, "acc2", 7, (s, 0, 0))
        if M["nageoire"]:
            vs, fs = [], []
            for i in range(9):
                c, tag, r = self.axe(1.15 + i * 0.1)
                h = 0.26 * math.sin((i + 1) / 10 * math.pi) + 0.03
                vs += [c + UP * (r * 0.7), c + UP * (r * 0.9 + h), c - UP * (r * 0.8 + h * 0.6)]
            for i in range(8):
                fs += [(3 * i, 3 * i + 3, 3 * i + 4, 3 * i + 1), (3 * i, 3 * i + 2, 3 * i + 5, 3 * i + 3)]
            self.nappe(vs, fs, 0.04, "acc", 5)

    # ---------------- traits d'espèce
    def x_mousse(self):
        for i in range(16):
            p, n, tag, r = self.dos(self.rnd.uniform(0.0, 1.35), self.rnd.uniform(-60, 60))
            k = self.rnd.uniform(0.1, 0.2) * (1 if tag == 0 else 0.7)
            self.boule(p, (k, k, k * 0.5), "mousse" if i % 3 else "vert", tag, 7, 5)

    def x_fleurs(self):
        for i, (f, a) in enumerate(((0.2, 32), (0.55, -35), (0.85, 28))):
            p, n, tag, r = self.dos(f, a)
            s = n.orthogonal().normalized()
            t = n.cross(s)
            for k in range(5):
                v = s * math.cos(k * 1.2566) + t * math.sin(k * 1.2566)
                self.boule(p + n * 0.1 + v * 0.09, (0.06, 0.06, 0.035), "fleur", tag, 6, 4)
            self.boule(p + n * 0.13, 0.05, "jaune", tag, 6, 4)

    def x_rochers(self):
        for i in range(9 if self.id != "IguaneTitan" else 15):
            p, n, tag, r = self.dos(0.08 + (i * 0.37) % 1.0, (-1) ** i * self.rnd.uniform(18, 58))
            k = self.rnd.uniform(0.13, 0.22) * (1.25 if self.id == "IguaneTitan" else 1)
            o = L.uv_sphere("R", p, (k, k * 1.1, k * 0.75), self.m["roche" if i % 3 else "acc"], 6, 4)
            for v in o.data.vertices:
                v.co += V([self.rnd.uniform(-1, 1) for _ in range(3)]) * k * 0.16
            for q in o.data.polygons:
                q.use_smooth = False
            self.add(o, tag)

    def x_cristaux(self):
        for i in range(10):
            p, n, tag, r = self.dos(0.05 + i * 0.13, (-1) ** i * self.rnd.uniform(4, 34))
            v = (n + V((self.rnd.uniform(-0.3, 0.3), self.rnd.uniform(0, 0.6), 0))).normalized()
            self.cristal(p - n * 0.06, p + v * self.rnd.uniform(0.3, 0.58) * (1 if tag == 0 else 0.6), 0.11 if tag == 0 else 0.07, ("acc", "acc2", "neon")[i % 3], tag)
        for s in (-1, 1):
            b, _ = self.toucher(self.hc + V((s * self.M["head"][0] * 0.3, 0.1, 0)), UP)
            self.cristal(b - UP * 0.05, b + V((s * 0.1, 0.1, 0.32)), 0.08, "acc2", 7)

    def x_givre(self):
        g = self.m["glace"]
        for i in range(10):
            p, n, tag, r = self.dos(0.1 + i * 0.1, (-1) ** i * 48)
            self.cone(p - n * 0.04, p + (n + V((0, 0.3, 0.2))).normalized() * 0.26, 0.07, g, tag, 5)
        for i in range(5):  # stalactites du menton
            p, n = self.toucher(self.hc + V((0.07 * (-1) ** i, -0.5 + i * 0.14, -0.1)), -UP)
            self.cone(p + UP * 0.02, p + V((0, 0, -0.16)), 0.04, "neon" if i == 2 else g, 7, 5)

    def x_flammes(self):
        for i in range(9):
            p, n, tag, r = self.dos(0.0 + i * 0.16)
            h = 0.42 * (1 if tag == 0 else 0.7)
            self.lame(p - UP * 0.06, p + V((0.05 * (-1) ** i, 0.26, h)), 0.1, 0.05, ("neon", "acc", "acc2")[i % 3], tag, (0, 1, 0), 0.3)
        for s in (-1, 1):
            b, _ = self.toucher(self.hc + V((s * self.M["head"][0] * 0.35, 0.15, 0)), UP)
            self.lame(b - UP * 0.05, b + V((s * 0.12, 0.25, 0.38)), 0.09, 0.05, "acc2", 7, (0, 1, 0), 0.3)

    def x_eclairs(self):
        for s in (-1, 1):
            b, _ = self.toucher(self.hc + V((s * self.M["head"][0] * 0.5, 0.1, 0)), UP)
            q = [b - UP * 0.04, b + V((s * 0.2, 0.1, 0.16)), b + V((s * 0.12, 0.16, 0.24)), b + V((s * 0.36, 0.3, 0.5))]
            for i in range(3):
                self.lame(q[i], q[i + 1], 0.06, 0.04, "neon" if i == 1 else "acc", 7, (0, 1, 0), 0.5)

    def x_etoiles(self):
        for i in range(12):
            p, n, tag, r = self.dos(0.04 + i * 0.12, (-1) ** i * self.rnd.uniform(12, 62))
            s = n.orthogonal().normalized()
            t = n.cross(s)
            k = self.rnd.uniform(0.06, 0.11) * (1 if tag == 0 else 0.7)
            vs = [p + n * 0.035, p - n * 0.02]
            for j in range(8):
                a = j * math.pi / 4
                vs.append(p + n * 0.012 + (s * math.cos(a) + t * math.sin(a)) * (k if j % 2 == 0 else k * 0.4))
            self.maille(vs, [(0, 2 + j, 2 + (j + 1) % 8) for j in range(8)] + [(1, 2 + (j + 1) % 8, 2 + j) for j in range(8)], "neon", tag)

    def sommet(self):
        return max(self.toucher(self.hc + V((0, k, 0)), UP)[0].z for k in (-0.1, 0.1, 0.3))

    def x_halo(self):
        h = 0.5 if self.M["tourelle"] or self.M["sail_head"] else 0.3
        c = V((0, self.hc.y + 0.05, self.sommet() + h + 0.12))
        self.anneau(c, (0, -0.25, 1), 0.42, 0.045, "neon", 7, 24, 5)

    def x_aureole(self):  # disque solaire derrière la tête
        c = V((0, self.y_neck - 0.05, self.hc.z + 0.22))
        n = V((0, -1, 0.1))
        R = min(self.M["head"][0] + 0.34, c.z - 0.12)
        self.anneau(c, n, R, 0.05, "neon", 7, 30, 5)
        for k in range(16):
            a = math.pi * 2 * k / 16
            v = V((math.cos(a), 0.1 * math.sin(a), math.sin(a)))
            if v.z < -0.55:
                continue
            self.lame(c + v * (R - 0.02), c + v * (R + (0.34 if k % 2 == 0 else 0.2)), 0.08, 0.04, "acc" if k % 2 == 0 else "acc2", 7, v.cross(n))

    def x_couronne(self):
        z = self.sommet()
        y = self.hc.y + (0.02 if not self.M["tourelle"] else -0.12)
        c = V((0, y, z - 0.02))
        R = 0.25
        self.anneau(c, UP, R, 0.05, "or_", 7, 18, 5)
        for k in range(6):
            a = k * math.pi / 3
            v = V((math.cos(a), math.sin(a), 0))
            self.cone(c + v * R, c + v * (R + 0.05) + UP * 0.26, 0.07, "or_", 7, 5)
            self.boule(c + v * (R + 0.05) + UP * 0.28, 0.04, "neon" if k % 2 else "acc2", 7, 6, 4)

    def x_armure(self):
        for i in range(6):
            f = 0.04 + i * 0.18
            prev = []
            for a in (-82, -50, -17, 17, 50, 82):
                for df in (-0.085, 0.085):
                    c, tag, r = self.axe(min(0.99, max(0, f + df)))
                    p, n, _, _ = self.dos(min(0.99, max(0, f + df)), a)
                    prev.append(p + n * (0.075 if df > 0 else 0.045))
            fs = [(2 * k, 2 * k + 1, 2 * k + 3, 2 * k + 2) for k in range(5)]
            self.nappe(prev, fs, 0.05, "acc" if i % 2 == 0 else "acc2" if self.id == "VaranAntique" else "acc", 0)
            for a in (-50, 50):
                p, n, _, _ = self.dos(min(0.99, f), a)
                self.boule(p + n * 0.09, 0.035, "acc2", 0, 6, 4)
        # casque
        vs = []
        hw, hh, hl = self.M["head"]
        for y in (-0.55, -0.1, 0.35):
            for a in (-48, -18, 18, 48):
                t = math.radians(a)
                p, n = self.toucher(self.hc + V((0, hl * y, 0)), (math.sin(t), 0, math.cos(t)))
                vs.append(p + n * 0.05)
        self.nappe(vs, [(4 * r + c, 4 * r + c + 1, 4 * r + c + 5, 4 * r + c + 4) for r in range(2) for c in range(3) if not (r == 0 and c != 1)], 0.05, "acc", 7)

    def x_anneaux(self):
        c = V((0, 0, 0.62 + self.dz))
        R = self.M["body"][1][0] + 0.62
        self.anneau(c, (0.22, 0.12, 1), R, 0.035, "neon", 0, 34, 4)
        self.anneau(c, (0.22, 0.12, 1), R + 0.13, 0.045, "acc2", 0, 34, 4)
        for k in range(3):
            a = 0.6 + k * 2.1
            n = V((0.22, 0.12, 1)).normalized()
            s = n.orthogonal().normalized()
            p = c + (s * math.cos(a) + n.cross(s) * math.sin(a)) * (R + 0.07)
            self.boule(p, (0.13, 0.1, 0.08)[k], ("acc", "acc2", "acc")[k], 0, 10, 7)

    def x_leurre(self):  # baudroie : tige souple et lanterne
        b, _ = self.toucher(self.hc + V((0, 0.0, 0)), UP)
        q = [b - UP * 0.05, b + V((0, -0.1, 0.4)), b + V((0, -0.42, 0.62)), b + V((0, -0.72, 0.5))]
        self.add(L.chain(q, [0.06, 0.04, 0.03, 0.03], "Tige", self.m["acc2"], 2), 7, 90)
        self.boule(q[-1] - UP * 0.08, 0.14, "neon", 7, 12, 8)

    def x_lune(self):
        b, n = self.toucher(self.hc, (0, -0.55, 1))
        b += n * 0.03
        s = V((1, 0, 0))
        t = n.cross(s).normalized()
        R, vs, N = 0.17, [], 9
        for k in range(N):
            a = math.radians(-130 + 260 * k / (N - 1)) + math.pi / 2
            o = s * math.cos(a) + t * math.sin(a)
            w = 0.075 * math.sin(math.pi * k / (N - 1)) + 0.004
            vs += [b + o * (R + w * 0.4), b + o * (R - w)]
        self.nappe(vs, [(2 * k, 2 * k + 2, 2 * k + 3, 2 * k + 1) for k in range(N - 1)], 0.03, "neon", 7)

    def x_grandes_cornes(self):
        for s in (-1, 1):
            b, _ = self.toucher(self.hc + V((s * self.M["head"][0] * 0.5, 0.15, 0)), UP)
            q = [b - UP * 0.06, b + V((s * 0.22, 0.1, 0.26)), b + V((s * 0.3, 0.06, 0.55)), b + V((s * 0.16, -0.06, 0.78))]
            self.add(L.chain(q, [0.12, 0.1, 0.07, 0.025], "Corne", self.m["or_"], 1), 7, 90)

    def x_corne_nez(self):
        b, n = self.toucher(self.museau + V((0, 0.16, 0)), UP)
        self.cone(b - UP * 0.05, b + V((0, -0.12, 0.34)), 0.1, "acc2" if self.id != "VaranAntique" else "acc", 7, 7)
        b, n = self.toucher(self.museau + V((0, 0.38, 0)), UP)
        self.cone(b - UP * 0.05, b + V((0, -0.06, 0.2)), 0.07, "acc", 7, 6)

    def x_ailes(self):
        paires = ((0.12, 1.0), (0.45, 0.78), (0.75, 0.6)) if "six_ailes" in self.ex else ((0.18, 1.0),)
        for f, k in paires:
            for s in (-1, 1):
                p, n, tag, r = self.dos(f, s * 42)
                for j in range(6):
                    a = math.radians(72 - 24 * j)
                    v = V((s * math.cos(a) * 0.85, 0.35 + 0.12 * j, math.sin(a) * 0.8)).normalized()
                    self.lame(p - n * 0.05, p + v * (0.95 - 0.07 * abs(j - 1)) * k, 0.12 * k, 0.025, "acc" if j % 2 else "acc2", tag, v.cross(V((s * 0.3, 1, 0))), 0.65)
                self.boule(p, (0.1 * k, 0.12 * k, 0.1 * k), "acc", tag, 8, 5)

    def x_six_ailes(self):
        pass  # géré par x_ailes

    def x_ailerons(self):
        for i in range(7):
            p, n, tag, r = self.dos(0.15 + i * 0.22)
            h = 0.34 * (1 if tag == 0 else 0.75)
            self.nappe([p + V((0, -0.14, -0.05)), p + V((0, 0.12, -0.05)), p + V((0, 0.26, h)), p + V((0, 0.06, h * 0.8))], [(0, 1, 2, 3)], 0.04, "acc2" if i % 2 else "acc", tag)
        for s in (-1, 1):  # nageoires de joue
            b, _ = self.toucher(self.hc + V((0, self.M["head"][2] * 0.4, 0)), (s, 0, 0))
            vs = [b - V((s * 0.04, 0, 0))] + [b + V((s * 0.3 * math.cos(a), 0.26, 0.34 * math.sin(a))) for a in (-0.9, -0.3, 0.3, 0.9)]
            self.nappe(vs, [(0, 1, 2), (0, 2, 3), (0, 3, 4)], 0.035, "acc", 7)

    def x_foulard(self):
        c = V((0, self.y_neck - 0.12, 0.6 + self.dz))
        o = self.anneau(c, (0, 1, 0.12), self.M["body"][0][0] * 0.98, 0.1, "acc", 7, 18, 6)
        b, n = self.toucher(c, (0.75, 0, 0.75))
        for k, d in enumerate((V((0.3, 0.5, 0.06)), V((0.42, 0.36, -0.1)))):
            self.lame(b, b + d, 0.13, 0.03, "acc", 7, (0, 0, 1), 0.7)
        self.boule(b, 0.1, "acc", 7, 8, 5)

    def x_lunettes(self):
        for s in (-1, 1):
            c, look = self.yeux[s]
            R = self.M["eye"]
            self.anneau(c + look * R * 0.62, look, R * 1.0, 0.05, "acc2", 7, 18, 5)
        c = self.hc + V((0, -self.M["head"][2] * 0.1, self.M["head"][1] * 0.2))
        self.anneau(c, (0, 1, 0.55), self.M["head"][0] * 0.96, 0.035, "sombre", 7, 24, 4)

    def x_veines(self):
        r = self.rnd
        for i in range(11):
            f, a = r.uniform(0.02, 1.2), (-1) ** i * r.uniform(15, 85)
            pts = []
            for _ in range(4):
                p, n, tag, rr = self.dos(f, a)
                pts.append((p + n * 0.012, tag))
                f += r.uniform(0.04, 0.12)
                a += r.choice((-1, 1)) * r.uniform(12, 30)
            for (p, t), (q, t2) in zip(pts, pts[1:]):
                if 0.03 < (q - p).length < 0.5:
                    self.lame(p, q, 0.03, 0.02, "neon", t, None, 0.5)
        for s in (-1, 1):
            for k in range(2):
                p, n = self.toucher(self.hc + V((0, 0.15 - 0.2 * k, 0)), (s, 0, 0.1 - 0.3 * k))
                q, n2 = self.toucher(self.hc + V((0, 0.34 - 0.2 * k, 0)), (s, 0, 0.5 - 0.3 * k))
                self.lame(p + n * 0.01, q + n2 * 0.01, 0.028, 0.02, "neon", 7, None, 0.5)

    def x_bulles(self):
        for i in range(13):
            p, n, tag, r = self.dos(self.rnd.uniform(0.02, 1.3), self.rnd.uniform(-55, 55))
            self.boule(p + n * 0.02, self.rnd.uniform(0.07, 0.17) * (1 if tag == 0 else 0.7), "neon" if i % 3 == 0 else "acc" if i % 3 == 1 else "acc2", tag, 9, 6)

    def x_perles_dos(self):
        for i in range(9):
            p, n, tag, r = self.dos(0.08 + i * 0.16)
            self.boule(p + n * 0.02, 0.08 * (1 if tag == 0 else 0.7), "neon" if i % 2 == 0 else "acc2", tag, 8, 6)

    def x_oeil_frontal(self):
        b, n = self.toucher(self.hc, (0, -0.8, 1))
        self.boule(b, (0.13, 0.1, 0.13), "sombre", 7, 12, 8)
        self.boule(b + n * 0.05, 0.095, "neon", 7, 12, 8)
        self.boule(b + n * 0.12, (0.03, 0.03, 0.06), "pupille", 7, 8, 6)

    def x_voiles(self):
        for s in (-1, 1):
            for f, l in ((0.1, 0.9), (0.6, 0.75)):
                p, n, tag, r = self.dos(f, s * 60)
                vs, fs = [], []
                for i in range(5):
                    t = i / 4
                    c = p + V((s * (0.35 * t + 0.1 * math.sin(t * 5)), l * t, 0.22 * math.sin(t * 3.4) + 0.05))
                    w = 0.2 * (1 - t) ** 0.6 + 0.015
                    vs += [c + UP * w, c - UP * w * 0.8]
                fs = [(2 * i, 2 * i + 2, 2 * i + 3, 2 * i + 1) for i in range(4)]
                self.nappe(vs, fs, 0.03, "acc" if f < 0.5 else "acc2", tag)

    def x_glitch(self):
        for i in range(26):
            f, a = self.rnd.uniform(0, 1.7), self.rnd.uniform(-100, 100)
            p, n, tag, r = self.dos(f, a)
            k = self.rnd.uniform(0.05, 0.15)
            c = p + n * self.rnd.uniform(0.0, 0.3)
            vs = [c + V((x, y, z)) * k * 0.5 for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]
            self.maille(vs, [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)], ("neon", "acc", "acc2", "sombre")[i % 4], tag)

    # ---------------- assemblage
    def construire(self):
        M, hc = self.M, self.hc
        hw, hh, hl = M["head"]
        blen, yn, z = M["blen"], self.y_neck, self.dz
        corps = L.join(self.parts, self.id)
        neon = L.join(self.neon, self.id + "_Neon") if self.neon else None  # les communs n'ont pas de lueur
        n = len(self.q) - 1
        t = [tuple(self.q[round(n * k / 3)]) for k in range(4)]
        os_ = [("Racine", (0, 0, 0), (0, 0, 0.3), None, False), ("Bassin", (0, blen / 2, 0.5 + z), (0, 0, 0.56 + z), "Racine", False),
               ("Torse", (0, 0, 0.56 + z), (0, yn, 0.62 + z), "Bassin", True),
               ("Cou", (0, yn, 0.62 + z), tuple(hc + V((0, hl * 0.6, -hh * 0.2))), "Torse", True),
               ("Tete", tuple(hc + V((0, hl * 0.6, -hh * 0.2))), tuple(self.museau), "Cou", True),
               ("Queue1", t[0], t[1], "Bassin", False), ("Queue2", t[1], t[2], "Queue1", True), ("Queue3", t[2], t[3], "Queue2", True)]
        for s, sd in ((-1, ".R"), (1, ".L")):
            c = self.yeux[s][0]
            os_.append(("Paupiere" + sd, tuple(c), tuple(c + V((s * 0.3, 0, 0))), "Tete", False))
        for tag, (sd, parent, nm) in {1: (".L", "Torse", "Avant"), 2: (".R", "Torse", "Avant"),
                                      3: (".L", "Bassin", "Arriere"), 4: (".R", "Bassin", "Arriere")}.items():
            lp = self.membres[tag]
            os_ += [(nm + "Haut" + sd, tuple(lp[0]), tuple(lp[1]), parent, False), (nm + "Bas" + sd, tuple(lp[1]), tuple(lp[2]), nm + "Haut" + sd, True)]
        arm = L.armature("Squelette", os_)

        def permis(co, tag):
            if tag == 0:
                return ["Bassin", "Torse", "Cou"] if co.y < yn + 0.3 else ["Bassin", "Torse"]
            if tag == 7:
                return ["Tete", "Cou"] if co.y > hc.y + hl * 0.4 else ["Tete"]
            if tag in (8, 9):
                return ["Paupiere" + (".R" if tag == 8 else ".L")]
            if tag == 10:  # collerette : suit le cou seul (se redresse et se déploie quand le cou se lève)
                return ["Cou"]
            if tag == 5:
                return ["Bassin", "Queue1", "Queue2", "Queue3"]
            nm, sd = ("Avant" if tag in (1, 2) else "Arriere"), (".L" if tag in (1, 3) else ".R")
            return ["Torse" if nm == "Avant" else "Bassin", nm + "Haut" + sd, nm + "Bas" + sd]

        for o in filter(None, (corps, neon)):
            assert o.data.attributes.get("part"), "attribut part perdu"
            L.weight_by_segments(o, arm, permis)
        return arm, corps, neon, (L.tri_count(corps), L.tri_count(neon) if neon else 0)


# ---------------------------------------------------------------- cuisson, aperçu
def cuire(o, chemin, taille=512):
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.samples = 4
    for uv in list(o.data.uv_layers):
        o.data.uv_layers.remove(uv)
    o.data.uv_layers.new(name="UVMap").active = True
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True)
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.004)
    bpy.ops.object.mode_set(mode="OBJECT")
    # v8 : densité de texture accrue sur l'iris et la pupille (x2,2) et le visage (x1,3), puis nouveau rangement des
    # îlots ; le globe et la paupière (couleur unie, surtout cachés) ne sont PAS agrandis (place gardée pour le corps)
    yeux = {"Contour", "IrisBord", "Iris", "IrisCoeur", "Pupille", "Reflet", "Bouche"}
    me = o.data
    bm = bmesh.new()
    bm.from_mesh(me)
    uvl = bm.loops.layers.uv.active
    part = bm.verts.layers.int.get("part")
    for f in bm.faces:
        nom = me.materials[f.material_index].name.split(".")[0] if me.materials else ""
        k = 2.2 if nom in yeux else 0.6 if nom == "Paupiere" else 1.3 if part and all(v[part] == 7 for v in f.verts) else 1.0
        if k != 1.0:
            for lp in f.loops:
                lp[uvl].uv *= k
    bm.to_mesh(me)
    bm.free()
    sc.tool_settings.use_uv_select_sync = True
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.pack_islands(rotate=True, scale=True, margin=0.003)
    bpy.ops.object.mode_set(mode="OBJECT")
    img = bpy.data.images.new("Cuisson", taille, taille, alpha=False)
    for m in {m for m in o.data.materials}:
        nd = m.node_tree.nodes.new("ShaderNodeTexImage")
        nd.image = img
        m.node_tree.nodes.active = nd
    b = sc.render.bake
    b.use_pass_direct = b.use_pass_indirect = False
    b.use_pass_color, b.margin = True, 4
    bpy.ops.object.bake(type="DIFFUSE")
    img.filepath_raw, img.file_format = chemin, "PNG"
    img.save()


def alleger(corps, neon, cible=5300, plafond=None):
    """Réduction APRÈS la cuisson : UV et textures inchangées ; poids limités à 4 os.
    v8 : budget 5 300 (corps + néon) ; plafond = 1,28 × total v7 de l'espèce ; les yeux sont protégés (groupe
    « Protege » inversé : la décimation se fait ailleurs), puis le groupe est retiré avant l'export.
    Applique UNIQUEMENT la décimation : L.decimate_to applique aussi l'armature et perd les poids."""
    n = L.tri_count(neon) if neon else 0
    t = L.tri_count(corps)
    if plafond:
        cible = min(cible, plafond)
    bpy.ops.object.select_all(action="DESELECT")
    corps.select_set(True)
    bpy.context.view_layer.objects.active = corps
    yeux = {"Contour", "IrisBord", "Iris", "IrisCoeur", "Pupille", "Reflet"}
    idx = {i for i, ma in enumerate(corps.data.materials) if ma.name.split(".")[0] in yeux}
    pg = corps.vertex_groups.new(name="Protege")
    pg.add(sorted({v for p in corps.data.polygons if p.material_index in idx for v in p.vertices}), 1.0, "REPLACE")
    m = corps.modifiers.new("Dec", "DECIMATE")
    m.vertex_group, m.invert_vertex_group, m.vertex_group_factor = "Protege", True, 4.0
    m.ratio = min(1.0, max(cible - n, 600) / t)
    bpy.ops.object.modifier_move_to_index(modifier="Dec", index=0)
    bpy.ops.object.modifier_apply(modifier="Dec")
    corps.vertex_groups.remove(corps.vertex_groups["Protege"])
    bpy.ops.object.vertex_group_limit_total(group_select_mode="ALL", limit=4)
    bpy.ops.object.vertex_group_normalize_all(group_select_mode="ALL", lock_active=False)
    assert corps.vertex_groups and all(v.groups for v in corps.data.vertices), "poids perdus : " + corps.name
    assert any(x.type == "ARMATURE" for x in corps.modifiers), "armature perdue : " + corps.name
    return (L.tri_count(corps), n)


def apercu(sc, objs, chemin, res):
    L.studio(sc, sky=(0.42, 0.52, 0.72), strength=0.9)
    sc.cycles.samples = int(os.environ.get("SAMPLES", "20"))
    lo, hi = V((9, 9, 9)), V((-9, -9, -9))
    for o in objs:
        for v in o.data.vertices:
            for i in range(3):
                lo[i], hi[i] = min(lo[i], v.co[i]), max(hi[i], v.co[i])
    c = (lo + hi) / 2
    d = max(hi - lo) * 1.25 + 0.9
    L.ground_disc(L.principled("Sol", (0.2, 0.26, 0.36), rough=0.9), 30)
    L.camera(sc, c + V((-0.72, -0.62, 0.42)).normalized() * d * 0.98, c, 48)
    L.render(sc, chemin, (res, res))


def ecrire_config(a, out):
    """Dimensions (studs, avant LizardScale), même format que src/.../Config/Lezards.luau, écrites DANS le dossier v8
    (le jeu n'est pas modifié : à recopier lors de l'intégration)."""
    li = ["--!strict", "-- GÉNÉRÉ par blender/scripts/lezard_especes_v8.py (PACK) : ne pas modifier à la main.",
          "-- long = plus grande dimension du corps, dos = hauteur du dos (pose de l'orbe), taille = échelle de l'espèce.", "",
          "local Lezards: { [string]: { long: number, dos: number, taille: number } } = {"]
    li += [f"\t{k} = {{ long = {v[0]:.3f}, dos = {v[1]:.3f}, taille = {v[2]:.3f} }}," for k, v in sorted(a.items())]
    with open(os.path.join(out, "Lezards_v8.luau"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(li + ["}", "", "return Lezards", ""]))


def atlas(out):
    """Regroupe les textures par 4 (1024 px), même ordre et mêmes quarts que tools/make_lizard_atlas.py."""
    import numpy as np
    os.makedirs(os.path.join(out, "atlas"), exist_ok=True)
    for k in range(0, len(I.IDS), 4):
        px = np.zeros((1024, 1024, 4), dtype=np.float32)
        px[..., 3] = 1
        for q, sid in enumerate(I.IDS[k:k + 4]):
            p = os.path.join(out, "textures", sid + ".png")
            if not os.path.exists(p):
                continue
            im = bpy.data.images.load(p)
            a = np.array(im.pixels[:], dtype=np.float32).reshape(512, 512, 4)  # lignes de bas en haut
            x0, y0 = q % 2 * 512, (0 if q >= 2 else 512)
            px[y0:y0 + 512, x0:x0 + 512] = a
            bpy.data.images.remove(im)
        img = bpy.data.images.new("Atlas", 1024, 1024, alpha=False)
        img.pixels[:] = px.ravel()
        img.filepath_raw, img.file_format = os.path.join(out, "atlas", f"Lezards_{k // 4 + 1:02d}.png"), "PNG"
        img.save()
        bpy.data.images.remove(img)


def main():
    a = sys.argv[sys.argv.index("--") + 1:]
    out = os.path.abspath(a[0])
    ids = [i for i in I.IDS if "tous" in a or i in a[1:] or I.ESPECES[i]["morpho"] in a[1:]]
    for d in ("apercus", "textures", "packs"):
        os.makedirs(os.path.join(out, d), exist_ok=True)
    pack, res, bilan = int(os.environ.get("PACK", "0")), int(os.environ.get("RES", "420")), {}
    tri7 = json.load(open(os.path.join(V7, "triangles.json")))
    if pack:
        conf = {}
        for k in range(0, len(ids), pack):
            L.reset()
            lot = f"Lot_{(I.IDS.index(ids[k])) // pack + 1:02d}.fbx" if len(ids) < len(I.IDS) else f"Lot_{k // pack + 1:02d}.fbx"
            objs = []
            for sid in ids[k:k + pack]:  # tous à l'origine (voir dragon_especes.py)
                z = Lezard(sid)
                arm, corps, neon, tri = z.construire()
                t = 0.9 * (1 + 0.7 * (I.ESPECES[sid]["taille"] - 1))
                vs = [v.co for v in corps.data.vertices]
                bas = min(v.z for v in vs)
                conf[sid] = (t * max(max(v[i] for v in vs) - min(v[i] for v in vs) for i in range(3)), t * (z.dos(0.55)[0].z - bas), t / 0.9)
                arm.name, corps.name = "Os_" + sid, sid
                if neon:
                    neon.name = sid + "_Neon"
                cuire(corps, os.path.join(out, "textures", sid + ".png"))
                q = I.IDS.index(sid) % 4
                for li in corps.data.uv_layers.active.data:
                    li.uv = (li.uv[0] / 2 + (q % 2) * 0.5, li.uv[1] / 2 + (0.5 if q < 2 else 0.0))
                tri = alleger(corps, neon, plafond=int(sum(tri7[sid]) * 1.28))
                m = bpy.data.materials.new("Cuit")
                corps.data.materials.clear()
                corps.data.materials.append(m)
                for p in corps.data.polygons:
                    p.material_index = 0
                objs += [o for o in (arm, corps, neon) if o]
                bilan[sid] = tri
                print("[lezard]", sid, tri, "v7", tri7[sid], flush=True)
            L.export_fbx(os.path.join(out, "packs", lot), objs, actions=False)
            print("[lot]", lot, flush=True)
        ecrire_config(conf, out)
        p = os.path.join(out, "triangles.json")
        ancien = json.load(open(p)) if os.path.exists(p) else {}
        ancien.update(bilan)
        json.dump({i: ancien[i] for i in I.IDS if i in ancien}, open(p, "w"), indent=1)
        atlas(out)
        return
    for sid in ids:
        sc = L.reset()
        arm, corps, neon, tri = Lezard(sid).construire()
        print(f"[lezard] {sid} {I.ESPECES[sid]['morpho']} triangles {tri[0]}+{tri[1]} (avant allègement)", flush=True)
        if os.environ.get("RENDU") != "0":
            apercu(sc, [o for o in (corps, neon) if o], os.path.join(out, "apercus", sid + ".png"), res)
            if os.environ.get("TETE") == "1":  # gros plan du visage (lecture des yeux)
                os.makedirs(os.path.join(out, "apercus_tete"), exist_ok=True)
                z = V((0, 0, 0))
                c = (arm.pose.bones["Tete"].head + arm.pose.bones["Tete"].tail) / 2
                L.camera(sc, c + V((-0.55, -1.0, 0.45)).normalized() * 2.6, c, 50)
                L.render(sc, os.path.join(out, "apercus_tete", sid + ".png"), (300, 300))


if __name__ == "__main__":
    main()
