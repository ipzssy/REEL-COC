# Phase 3, lot 2 — famille prototype « Quadrupède » : 4 animations de vie et de relation avec le joueur, ajoutées à la copie
# Braisillon_Phase3.blend (le lot 1 et les 7 actions validées restent intacts). Enregistre une NOUVELLE copie.
# Usage : blender -b blender/dragons_v3/prototype/Braisillon_Phase3.blend -P blender/scripts/phase3_braisillon_lot2.py -- <sortie.blend>
import sys, os, math
import bpy
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib_creature as L

# mêmes outils de pose que le lot 1 (copie volontaire : le lot 1 s'exécute en entier quand on l'importe)
argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
SORTIE = os.path.abspath(argv[0])
arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
P = L.Poser(arm)
X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)
S, C = math.sin, math.cos


def wings(up, sweep=0.0, fore=0.0, fingers=0.0, spread=0.0, fold=0.0):
    p = {}
    for side, sgn in ((".L", 1), (".R", -1)):
        p["AileBras" + side] = [(Y, -sgn * up), (Z, sgn * sweep)]
        p["AileAvantBras" + side] = [(Y, -sgn * fore), (Z, -sgn * fold)]
        for i in range(4):
            p[f"Doigt{i + 1}" + side] = [(Y, -sgn * fingers), (Z, sgn * (spread * (i - 1.5) + fold * (0.95 + 0.02 * i)))]
    return p


def merge(*ds):
    out = {}
    for d in ds:
        for k, v in d.items():
            out[k] = out.get(k, []) + v if k != "__root_loc" else v
    return out


def tail_wave(ph, amp=8.0, pitch=0.0):
    return {f"Queue{i + 1}": [(Z, amp * S(ph - i * 0.7)), (X, pitch)] for i in range(5)}


def env(t, monte=0.3, descend=0.25):
    """Enveloppe 0 → 1 → 0 : montée douce, palier, retour doux."""
    if t < monte:
        return S(t / monte * math.pi / 2)
    if t > 1 - descend:
        return S((1 - t) / descend * math.pi / 2)
    return 1.0


REST = dict(up=28, sweep=78, fold=150, fingers=-8, spread=-1)
NOUVELLES = {}


def action(nom, fin, cle, pas=2):
    act = L.new_action(arm, nom)
    for f in list(range(0, fin, pas)) + [fin]:
        P.key(f, cle(f))
    NOUVELLES[nom] = act


# 1. Caresse (72) : baisse et penche la tête vers la main du joueur, se frotte (va-et-vient), queue qui remue,
#    une patte avant qui piétine de plaisir.
def caresse(f):
    t = f / 72
    k = env(t, 0.25, 0.25)
    frotte = 10 * k * S(t * 3 * 2 * math.pi)
    return merge(wings(up=28 + 6 * k, sweep=78 - 6 * k, fold=150 - 10 * k, fingers=-8 + 4 * k), tail_wave(t * 14, 6 + 12 * k, -2 * k),
                 {"Cou1": [(X, 14 * k), (Z, 12 * k)], "Cou2": [(X, 6 * k), (Z, 10 * k + frotte * 0.5)],
                  "Tete": [(Y, 22 * k + frotte), (X, 8 * k)], "Machoire": [(X, -3 * k)],
                  "Epaule.L": [(X, -10 * k * max(0.0, S(t * 4 * 2 * math.pi)))], "Torse": [(Z, 5 * k)]})
action("Caresse", 72, caresse)


# 2. Salut (48) : le propriétaire approche — redresse la tête, la penche (curiosité), deux battements d'ailes
#    courts, queue qui fouette.
def salut(f):
    t = f / 48
    k = env(t, 0.2, 0.3)
    bat = max(0.0, S(t * 4 * math.pi)) if t < 0.5 else 0.0
    return merge(wings(up=28 + 26 * bat, sweep=78 - 50 * bat, fold=150 - 90 * bat, fingers=-8 + 12 * bat, spread=4 * bat),
                 tail_wave(t * 18, 16 * k, -6 * k),
                 {"Cou1": [(X, -14 * k)], "Cou2": [(X, -6 * k)], "Tete": [(Y, 16 * k * S(t * math.pi)), (X, -8 * k)],
                  "Machoire": [(X, -10 * max(0.0, S(t * 3 * math.pi)) * k)], "__root_loc": (0, 0, 0.06 * bat)})
action("Salut", 48, salut, 1)


# 3. Gratte (48) : gratte le sol de la patte avant droite, trois fois, en regardant le sol (« Rugissement » existe
#    déjà parmi les animations validées : on ne le refait pas).
def gratte(f):
    t = f / 48
    k = env(t, 0.2, 0.25)
    coup = max(0.0, S(t * 3 * 2 * math.pi)) * k
    return merge(wings(**REST), tail_wave(t * 6, 6, 2),
                 {"Epaule.R": [(X, -35 * coup + 10 * k)], "AvantBras.R": [(X, -45 * coup)], "Main.R": [(X, 30 * coup)],
                  "Cou1": [(X, 18 * k), (Z, -8 * k)], "Tete": [(X, 10 * k), (Z, -6 * k)], "Torse": [(Z, -3 * k)]})
action("Gratte", 48, gratte, 1)


# 4. Flaire (48) : museau au sol, petits coups de nez à gauche puis à droite (avant de chercher l'orbe, ou au hasard).
def flaire(f):
    t = f / 48
    k = env(t, 0.25, 0.25)
    cote = 14 * k * S(t * 2 * math.pi)
    renif = 3 * k * S(t * 16 * math.pi)
    return merge(wings(**REST), tail_wave(t * 5, 5, 3),
                 {"Cou1": [(X, 30 * k), (Z, cote * 0.5)], "Cou2": [(X, 16 * k), (Z, cote * 0.5)],
                  "Tete": [(X, 14 * k + renif), (Z, cote * 0.4)], "Epaule.L": [(X, -6 * k)], "Epaule.R": [(X, -6 * k)],
                  "__root_loc": (0, 0, -0.05 * k)})
action("Flaire", 48, flaire, 1)

for a in NOUVELLES.values():
    L.cyclic_ease(a)
arm.animation_data.action = bpy.data.actions["Repos"]
bpy.ops.wm.save_as_mainfile(filepath=SORTIE, copy=True)
print("[phase3 lot2] actions :", sorted(a.name for a in bpy.data.actions), "->", SORTIE)
