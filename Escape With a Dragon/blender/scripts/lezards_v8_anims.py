# Gestes de personnalité des lézards (phase 3, 2026-12-16) pour les 4 jeux d'animations Lizard_*.
# Source : les .blend v4 de blender/lezard6 (squelette d'origine des 6 animations en ligne), COPIÉS dans
# blender/lezards_v8/anims/<Jeu>/<Jeu>.blend avec les nouvelles actions ; les originaux ne sont pas modifiés.
# Squelette inchangé (Racine, Bassin, Torse, Cou, Tete, Queue1-3, Paupiere.L/R, Avant/Arriere Haut/Bas .L/.R).
#
# Gestes communs : Regard · Content · Toilettage · Sommeil (boucle) · Salut
# Geste propre : Gecko « Lechage » (se lèche l'œil) · Varan « GouteAir » (langue qui goûte l'air)
#                Basilic « Dresse » (se dresse sur les pattes arrière) · Collerette « Deploiement » (collerette)
# Transitions : chaque geste NON bouclé commence et finit EXACTEMENT sur la pose de l'image 0 du Repos (enveloppe
# lissée), le Sommeil boucle sur lui-même (Roblox fond l'entrée et la sortie avec le temps de fondu de Play/Stop).
# Clignement : même convention que les animations v4 (paupière tournée de -115° autour de X) ; sur les modèles v8
# la paupière est inférieure et passe DEVANT l'œil (voir lezard_especes_v8.py).
#
# Usage : blender -b --factory-startup -P lezards_v8_anims.py -- <dossier anims> [Gecko Varan Basilic Collerette]
#   écrit <dossier>/<Jeu>/<Jeu>.blend, <Animation>.rbxmx (format export_anims.py, racine « Corps »), anims.json,
#   et <dossier>/<Jeu>/poses/ (poses clés rendues sur un lézard v8 de la morphologie) ; ensuite, sans Blender :
#   python lezards_v8_anims.py planches <dossier anims>   -> <dossier>/planche_<Jeu>.jpg légendées
import sys, os, math, json
ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
sys.dont_write_bytecode = True


def planches(racine):
    """Assemble les poses rendues (anims/<Jeu>/poses/) en planches légendées (Python système + Pillow)."""
    from PIL import Image, ImageDraw, ImageFont
    f = ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", 18)
    g = ImageFont.truetype("C:/Windows/Fonts/arial.ttf", 14)
    for jeu in sorted(os.listdir(racine)):
        d = os.path.join(racine, jeu, "poses")
        if not os.path.exists(os.path.join(d, "poses.json")):
            continue
        info = json.load(open(os.path.join(d, "poses.json"), encoding="utf-8"))
        T, n = 260, max(len(v) for v in info.values())
        img = Image.new("RGB", (150 + n * T, len(info) * (T + 4) + 44), (24, 22, 34))
        dr = ImageDraw.Draw(img)
        dr.text((10, 10), f"{jeu} : poses clés (image / 24 i/s) sur un lézard v8", fill=(255, 230, 140), font=f)
        for r, (nom, poses) in enumerate(info.items()):
            y = 44 + r * (T + 4)
            dr.text((10, y + T // 2 - 10), nom, fill=(255, 255, 255), font=f)
            for k, (im, fr) in enumerate(poses):
                img.paste(Image.open(os.path.join(d, im)).convert("RGB").resize((T, T)), (150 + k * T, y))
                dr.text((156 + k * T, y + 4), f"i. {fr}", fill=(255, 255, 255), font=g)
        sortie = os.path.join(racine, f"planche_{jeu}.jpg")
        img.save(sortie, quality=88)
        print(sortie, img.size)


if __name__ == "__main__" and len(sys.argv) > 2 and sys.argv[1] == "planches":
    planches(os.path.abspath(sys.argv[2]))
    sys.exit(0)

import bpy
from mathutils import Vector, Quaternion, Matrix
from xml.sax.saxutils import escape
import lib_creature as L

V = Vector
X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)
SOURCES = {"Gecko": "Lezard_Gecko_Jade", "Varan": "Lezard_Varan_Braise", "Basilic": "Lezard_Basilic_Azur",
           "Collerette": "Lezard_Collerette_Onyx"}
MODELE_V8 = {"Gecko": "Lezardeau", "Varan": "PetitVaran", "Basilic": "BasilicJunior", "Collerette": "ColleretteOrange"}
BOUCLES = ("Repos", "Vol", "Plane", "Nage", "Marche", "Course", "Transport", "Respiration", "Sommeil")


# ---------------------------------------------------------------- outils de pose
def lisse(t):
    t = max(0.0, min(1.0, t))
    return t * t * (3 - 2 * t)


def enveloppe(f, n, entree, sortie):
    """0 au début et à la fin, 1 au milieu ; montée sur « entree » images, descente sur « sortie »."""
    return lisse(f / entree) * lisse((n - f) / sortie)


def fusion(*ds):
    out = {}
    for d in ds:
        for k, v in d.items():
            out[k] = (out.get(k, []) + v) if not k.startswith("__") else v
    return out


def echelle(d, k):
    return {b: ([(a, g * k) for a, g in v] if not b.startswith("__") else tuple(c * k for c in v)) for b, v in d.items()}


def cligne(f=1.0, cote="LR"):
    a = 115 * f
    return {("Paupiere." + c): [(X, -a)] for c in cote}


def queue(ph, amp, leve=0.0):
    return {f"Queue{i + 1}": [(Z, amp * math.sin(ph - i * 0.9)), (X, leve)] for i in range(3)}


def repos0():
    """Pose de l'image 0 du Repos v4 (lizard_v4.py) : point de départ et d'arrivée de chaque geste."""
    ph = 0.0
    return fusion({"Torse": [(X, 2.5 * math.sin(ph * 2))], "Cou": [(Z, 10 * math.sin(ph)), (X, -3 * math.sin(ph * 2))],
                   "Tete": [(Z, 6 * math.sin(ph + 0.6))]}, queue(ph, 9, 4))


class Poseur(L.Poser):
    """L.Poser + déplacement de la Racine exprimé en axes MONDE (X droite, Y arrière, Z haut)."""

    def key(self, frame, pose):
        monde = pose.get("__monde")
        p = {k: v for k, v in pose.items() if k != "__monde"}
        super().key(frame, p)
        rb = self.arm.pose.bones[self.arm.data.bones[0].name]
        b = self.arm.data.bones[0]
        rb.location = b.matrix_local.to_3x3().inverted() @ V(monde) if monde else V()
        rb.keyframe_insert("location", frame=frame)


def geste(P, n, pas, corps, entree=8, sortie=10):
    """Clé toutes les « pas » images : pose = Repos(0) + enveloppe × corps(f)."""
    base = repos0()
    for f in list(range(0, n, pas)) + [n]:
        e = enveloppe(f, n, entree, sortie)
        P.key(f, fusion(base, echelle(corps(f), e)))


# ---------------------------------------------------------------- gestes communs
def regard(P):
    """Regarde à gauche, à droite, penche la tête, cligne : curiosité."""
    def c(f):
        t = f / 96
        yaw = 34 * math.sin(min(1, t / 0.55) * math.pi * 2) if t < 0.55 else 0
        roll = 16 * lisse((t - 0.55) / 0.15) * lisse((0.95 - t) / 0.15) if t > 0.55 else 0
        lev = -10 * lisse((t - 0.55) / 0.12) if t > 0.55 else 0
        return fusion({"Cou": [(Z, yaw * 0.6), (X, lev)], "Tete": [(Z, yaw * 0.4), (Y, roll)],
                       "Torse": [(Z, yaw * 0.12)]}, queue(t * 6, 6), cligne(1.0 if 44 <= f <= 48 else 0.0))
    geste(P, 96, 2, c, 10, 12)


def content(P):
    """Yeux rieurs (paupières à mi-hauteur), petit sautillement, queue qui frétille."""
    def c(f):
        t = f / 60
        hop = 0.07 * max(0.0, math.sin(t * math.pi * 6)) if 0.15 < t < 0.85 else 0.0
        return fusion({"Torse": [(X, -6 - 3 * math.sin(t * math.pi * 6)), (Y, 5 * math.sin(t * math.pi * 3))],
                       "Cou": [(X, -10), (Y, 8 * math.sin(t * math.pi * 3))], "Tete": [(Y, 10 * math.sin(t * math.pi * 3 + 0.6))],
                       "__monde": (0, 0, hop)}, queue(t * 22, 24, 10), cligne(0.45))
    geste(P, 60, 2, c, 8, 10)


def toilettage(P):
    """Se gratte la joue avec la patte arrière droite, œil fermé de plaisir."""
    def c(f):
        t = f / 72
        g = 1.0 if 0.2 < t < 0.8 else 0.0
        vib = math.sin(t * math.pi * 22) * g
        return fusion({"ArriereHaut.R": [(X, -75), (Y, -35)], "ArriereBas.R": [(X, -20 - 14 * vib)],
                       "Bassin": [(Y, -8)], "Torse": [(Z, -10), (Y, -6)], "Cou": [(Z, -24), (X, 6)],
                       "Tete": [(Y, -18), (Z, -8 - 3 * vib)]}, queue(t * 4, 8), cligne(1.0, "R"), cligne(0.5, "L"))
    geste(P, 72, 2, c, 12, 12)


def sommeil(P):
    """Couché, yeux fermés, respiration lente, queue enroulée : boucle de 120 images (Loop)."""
    for f in range(0, 121, 4):
        ph = f / 120 * math.pi * 2
        r = math.sin(ph)
        pose = fusion({"__monde": (0, 0, -0.12 - 0.01 * r),
                       "Torse": [(X, 1.8 * r)], "Bassin": [(X, -0.6 * r)],
                       "Cou": [(X, 14 + 1.5 * r), (Z, -12)], "Tete": [(X, 6), (Y, 8), (Z, -6)],
                       "AvantHaut.L": [(Y, 30)], "AvantBas.L": [(Y, -26)], "AvantHaut.R": [(Y, -30)], "AvantBas.R": [(Y, 26)],
                       "ArriereHaut.L": [(Y, 28)], "ArriereBas.L": [(Y, -24)], "ArriereHaut.R": [(Y, -28)], "ArriereBas.R": [(Y, 24)],
                       "Queue1": [(Z, 24), (X, 6)], "Queue2": [(Z, 30 + 2 * r)], "Queue3": [(Z, 34 + 3 * r)]},
                      cligne(1.0))
        P.key(f, pose)


def salut(P):
    """Lève la patte avant droite devant le visage et l'agite, tête penchée, yeux rieurs.
    (Sens vérifiés par rendu : X négatif sur AvantHaut/ArriereHaut = patte vers l'avant et vers le haut.)"""
    def c(f):
        t = f / 64
        g = lisse((t - 0.15) / 0.1) * lisse((0.85 - t) / 0.1)
        return fusion({"AvantHaut.R": [(X, -75 * g), (Y, -25 * g)], "AvantBas.R": [(Z, 30 * math.sin(t * math.pi * 8) * g), (X, -20 * g)],
                       "Torse": [(X, -10), (Y, -6)], "Cou": [(X, -8)], "Tete": [(Y, 14), (Z, -8)],
                       "AvantHaut.L": [(Y, -6)]}, queue(t * 10, 14, 8), cligne(0.4 * g))
    geste(P, 64, 2, c, 8, 10)


# ---------------------------------------------------------------- gestes propres
def lechage(P):
    """Gecko : penche la tête, ferme l'œil gauche et le « lèche » par petits coups de tête (pas d'os de langue)."""
    def c(f):
        t = f / 60
        g = lisse((t - 0.2) / 0.1) * lisse((0.85 - t) / 0.1)
        coup = max(0.0, math.sin(t * math.pi * 10)) * g
        return fusion({"Cou": [(X, -14), (Z, -16)], "Tete": [(Y, 26), (X, -10 - 8 * coup), (Z, -6 * coup)],
                       "Torse": [(Y, 4)]}, queue(t * 5, 6), cligne(0.25 + 0.75 * g, "L"), cligne(0.3 * coup, "R"))
    geste(P, 60, 2, c, 8, 10)


def goute_air(P):
    """Varan : allonge le cou, tête levée, trois petits coups de langue (coups de tête secs) en balayant l'air."""
    def c(f):
        t = f / 84
        coups = sum(math.exp(-((t - c_) / 0.025) ** 2) for c_ in (0.3, 0.5, 0.7))
        bal = 22 * math.sin((t - 0.2) / 0.6 * math.pi * 2) if 0.2 < t < 0.8 else 0
        return fusion({"Torse": [(X, -6)], "Cou": [(X, -16 - 4 * coups), (Z, bal * 0.6)], "Tete": [(X, -6 + 10 * coups), (Z, bal * 0.4)],
                       "__monde": (0, -0.04 * coups, 0)}, queue(t * 4, 10), cligne(1.0 if 58 <= f <= 61 else 0.0))
    geste(P, 84, 2, c, 12, 12)


def dresse(P):
    """Basilic : se dresse sur les pattes arrière, regarde au loin, redescend."""
    def c(f):
        t = f / 84
        h = lisse(t / 0.3) * lisse((1 - t) / 0.25)
        bal = 3 * math.sin(t * math.pi * 6) * h
        return fusion({"__monde": (0, 0.04 * h, 0.03 * h),  # le bassin pivote à la hanche : pieds arrière au sol
                       "Bassin": [(X, -38 * h)], "Torse": [(X, -14 * h + bal)], "Cou": [(X, 30 * h)], "Tete": [(X, 16 * h), (Z, 20 * math.sin(t * math.pi * 2) * h)],
                       "ArriereHaut.L": [(X, 36 * h)], "ArriereHaut.R": [(X, 36 * h)], "ArriereBas.L": [(X, -20 * h)], "ArriereBas.R": [(X, -20 * h)],
                       "AvantHaut.L": [(Y, 30 * h), (X, -20 * h)], "AvantHaut.R": [(Y, -30 * h), (X, -20 * h)],
                       "AvantBas.L": [(Y, -40 * h)], "AvantBas.R": [(Y, 40 * h)],
                       "Queue1": [(X, 26 * h)], "Queue2": [(X, -10 * h)], "Queue3": [(X, -8 * h)]}, queue(t * 6, 6))
    geste(P, 84, 2, c, 4, 4)


def deploiement(P):
    """Collerette : redresse le buste et bascule le cou vers l'avant : la collerette (pondérée au cou seul, rabattue
    en arrière au repos) se relève en éventail face au joueur ; la tête compense pour rester droite ; balance de
    gauche à droite, queue levée, puis replie."""
    def c(f):
        t = f / 90
        h = lisse(t / 0.22) * lisse((1 - t) / 0.22)
        bal = 14 * math.sin((t - 0.2) / 0.6 * math.pi * 2) * h if 0.2 < t < 0.8 else 0
        return fusion({"__monde": (0, 0, 0.06 * h),
                       "Torse": [(X, -22 * h), (Z, bal * 0.3)], "Bassin": [(X, -6 * h)],
                       "Cou": [(X, 38 * h), (Z, bal * 0.5)], "Tete": [(X, -34 * h), (Z, bal * 0.3)],
                       "AvantHaut.L": [(Y, -8 * h)], "AvantHaut.R": [(Y, 8 * h)]}, queue(t * 8, 10 * h, 22 * h),
                      cligne(1.0 if 70 <= f <= 73 else 0.0))
    geste(P, 90, 2, c, 4, 4)


GESTES = {"Regard": regard, "Content": content, "Toilettage": toilettage, "Sommeil": sommeil, "Salut": salut}
PROPRES = {"Gecko": {"Lechage": lechage}, "Varan": {"GouteAir": goute_air}, "Basilic": {"Dresse": dresse},
           "Collerette": {"Deploiement": deploiement}}


# ---------------------------------------------------------------- export (même format que scripts/export_anims.py)
FLIP = Matrix.Diagonal((-1.0, 1.0, -1.0, 1.0))


def exporter(arm, noms, out, racine="Corps", pas=2, unite=100.0):
    ref = [0]

    def nid():
        ref[0] += 1
        return "RBX%08X" % ref[0]

    def cf(name, m):
        p = m.to_translation() * unite
        r = m.to_3x3().normalized()
        vals = [p.x, p.y, p.z, r[0][0], r[0][1], r[0][2], r[1][0], r[1][1], r[1][2], r[2][0], r[2][1], r[2][2]]
        tags = ["X", "Y", "Z", "R00", "R01", "R02", "R10", "R11", "R12", "R20", "R21", "R22"]
        return f'<CoordinateFrame name="{name}">' + "".join(f"<{t}>{v:.6f}</{t}>" for t, v in zip(tags, vals)) + "</CoordinateFrame>"

    def pose(name, m, enfants, w=1.0):
        return (f'<Item class="Pose" referent="{nid()}"><Properties><string name="Name">{escape(name)}</string>{cf("CFrame", m)}'
                f'<token name="EasingDirection">0</token><token name="EasingStyle">0</token><float name="Weight">{w}</float>'
                f'</Properties>{"".join(enfants)}</Item>')

    def arbre(pb):
        return pose(pb.name, FLIP @ pb.matrix_basis @ FLIP, [arbre(c) for c in pb.children])

    fps = bpy.context.scene.render.fps / bpy.context.scene.render.fps_base
    rapport = {}
    for nom in noms:
        act = bpy.data.actions[nom]
        arm.animation_data.action = act
        f0, f1 = int(act.frame_range[0]), int(act.frame_range[1])
        boucle = nom in BOUCLES
        im = list(range(f0, f1 + 1, pas))
        if im[-1] != f1:
            im.append(f1)
        kf = []
        for f in im:
            bpy.context.scene.frame_set(f)
            racines = [arbre(pb) for pb in arm.pose.bones if pb.parent is None]
            kf.append(f'<Item class="Keyframe" referent="{nid()}"><Properties><string name="Name">Keyframe</string>'
                      f'<float name="Time">{(f - f0) / fps:.4f}</float></Properties>{pose(racine, Matrix.Identity(4), racines, 0.0)}</Item>')
        xml = ('<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" version="4">'
               f'<Item class="KeyframeSequence" referent="{nid()}"><Properties>'
               f'<string name="Name">{escape(nom)}</string><bool name="Loop">{"true" if boucle else "false"}</bool>'
               f'<token name="Priority">{2 if boucle else 3}</token></Properties>{"".join(kf)}</Item></roblox>')
        with open(os.path.join(out, nom + ".rbxmx"), "w", encoding="utf-8") as fh:
            fh.write(xml)
        rapport[nom] = {"images": len(im), "duree": round((f1 - f0) / fps, 3), "boucle": boucle}
    return fps, rapport


# ---------------------------------------------------------------- planche de poses (modèle v8)
def planche(jeu, blend, noms, out):
    import lezard_especes_v8 as G
    sc = L.reset()
    with bpy.data.libraries.load(blend) as (src, dst):
        dst.actions = [n for n in src.actions if n in noms]
    z = G.Lezard(MODELE_V8[jeu])
    arm, corps, neon, _ = z.construire()
    arm.animation_data_create()
    L.studio(sc, sky=(0.42, 0.52, 0.72), strength=0.9)
    sc.cycles.samples = 12
    L.ground_disc(L.principled("Sol", (0.2, 0.26, 0.36), rough=0.9), 30)
    d = os.path.join(out, "poses")
    os.makedirs(d, exist_ok=True)
    info = {}
    for nom in noms:
        act = bpy.data.actions[nom]
        arm.animation_data.action = act
        f0, f1 = int(act.frame_range[0]), int(act.frame_range[1])
        info[nom] = []
        for k in range(6):
            f = round(f0 + (f1 - f0) * (k / 5 if nom == "Sommeil" else (0.0, 0.2, 0.35, 0.5, 0.7, 1.0)[k]))
            sc.frame_set(f)
            # vue de trois quarts avant, côté droit du lézard (patte avant droite et patte arrière droite visibles)
            c = V((0, 0.45, 0.6))
            L.camera(sc, c + V((-1.0, -0.62, 0.42)).normalized() * 7.4, c, 40)
            L.render(sc, os.path.join(d, f"{nom}_{k}.png"), (260, 260))
            info[nom].append((f"{nom}_{k}.png", f))
    with open(os.path.join(d, "poses.json"), "w", encoding="utf-8") as fh:
        json.dump(info, fh, indent=1, ensure_ascii=False)
    return d, info


def main():
    a = sys.argv[sys.argv.index("--") + 1:]
    racine = os.path.abspath(a[0])
    jeux = [j for j in SOURCES if len(a) == 1 or j in a[1:]]
    bilan = {}
    for jeu in jeux:
        out = os.path.join(racine, "Lizard_" + jeu)
        os.makedirs(out, exist_ok=True)
        bpy.ops.wm.open_mainfile(filepath=os.path.join(ICI, "..", "lezard6", SOURCES[jeu] + ".blend"))
        bpy.context.scene.render.fps = 24
        arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
        noms = list(GESTES) + list(PROPRES[jeu])
        for nom in noms:
            if nom in bpy.data.actions:
                bpy.data.actions.remove(bpy.data.actions[nom])
        P = Poseur(arm)
        for nom, fn in list(GESTES.items()) + list(PROPRES[jeu].items()):
            L.new_action(arm, nom)
            fn(P)
            L.cyclic_ease(bpy.data.actions[nom])
        blend = os.path.join(out, f"Lizard_{jeu}.blend")
        arm.animation_data.action = bpy.data.actions["Repos"]
        bpy.ops.wm.save_as_mainfile(filepath=blend, copy=True)
        fps, rapport = exporter(arm, noms, out)
        with open(os.path.join(out, "anims.json"), "w", encoding="utf-8") as fh:
            json.dump({"jeu": "Lizard_" + jeu, "source": SOURCES[jeu] + ".blend", "fps": fps, "racine": "Corps",
                       "animations": rapport}, fh, indent=1, ensure_ascii=False)
        print("[anims]", jeu, rapport, flush=True)
        if os.environ.get("PLANCHE", "1") != "0":
            sortie, poses = planche(jeu, blend, noms, out)
            print("[planche]", sortie, poses, flush=True)
        bilan[jeu] = noms
    print("[fin]", bilan)


if __name__ == "__main__":
    main()
