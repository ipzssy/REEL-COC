# Phase 3 — famille prototype « Quadrupède » (Braisillon) : ajoute 11 animations de vie aux 7 existantes, sur le même
# squelette, sans toucher au maillage ni aux actions validées. Enregistre une COPIE (l'original reste intact).
# Usage : blender -b blender/dragons_v2/braisillon/Braisillon.blend -P blender/scripts/phase3_braisillon.py -- <sortie.blend>
# Ensuite : export_anims.py sur la copie, puis envoi des seules nouvelles animations.
import sys, os, math
import bpy
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lib_creature as L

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

REST = dict(up=28, sweep=78, fold=150, fingers=-8, spread=-1)  # ailes repliées (même pose que « Repos »)

def legs(ph, amp, lift):
    """Allure diagonale : avant gauche avec arrière droit. amp = balancement (°), lift = flexion au lever (°)."""
    d = {}
    for s, dec in ((".L", 0.0), (".R", math.pi)):
        a = ph + dec           # arrière
        b = ph + dec + math.pi  # avant opposé (diagonale)
        d["Cuisse" + s] = [(X, amp * S(a))]
        d["Tibia" + s] = [(X, lift * max(0.0, C(a)))]
        d["Pied" + s] = [(X, -0.6 * lift * max(0.0, C(a)))]
        d["Epaule" + s] = [(X, amp * S(b))]
        d["AvantBras" + s] = [(X, -lift * max(0.0, C(b)))]
        d["Main" + s] = [(X, 0.6 * lift * max(0.0, C(b)))]
    return d

def couche():
    """Allongé : pattes repliées sous le corps."""
    d = {}
    for s in (".L", ".R"):
        d["Cuisse" + s] = [(X, 50)]; d["Tibia" + s] = [(X, 70)]; d["Pied" + s] = [(X, -60)]
        d["Epaule" + s] = [(X, -40)]; d["AvantBras" + s] = [(X, -60)]; d["Main" + s] = [(X, 70)]
    return d

NOUVELLES = {}
def action(nom, fin, cle, pas=2):
    act = L.new_action(arm, nom)
    for f in list(range(0, fin, pas)) + [fin]:
        P.key(f, cle(f))
    NOUVELLES[nom] = act

# 1. Marche (boucle 48) : allure diagonale, corps qui ondule légèrement
def marche(f):
    ph = f / 48 * 2 * math.pi
    return merge(wings(**REST), legs(ph, 22, 30), tail_wave(ph, 10, 2),
                 {"Torse": [(Z, 4 * S(ph))], "Cou1": [(Z, -3 * S(ph))], "Tete": [(X, 2 * S(2 * ph))],
                  "__root_loc": (0, 0, 0.04 * abs(S(ph)))})
action("Marche", 48, marche)

# 2. Course (boucle 24) : foulées amples, ailes à demi ouvertes pour l'équilibre
def course(f):
    ph = f / 24 * 2 * math.pi
    return merge(wings(up=18 + 6 * S(ph), sweep=50, fold=110, fingers=-4), legs(ph, 38, 48), tail_wave(ph, 14, 6),
                 {"Torse": [(X, 4 * S(2 * ph))], "Cou1": [(X, 14)], "Tete": [(X, -12)],
                  "__root_loc": (0, 0, 0.1 * abs(S(ph)))})
action("Course", 24, course)

# 3. Collecte (36) : baisse la tête au sol, ouvre la gueule, saisit l'orbe, se redresse
def collecte(f):
    t = f / 36
    bas = S(min(1, t / 0.45) * math.pi / 2) if t < 0.7 else S((1 - (t - 0.7) / 0.3) * math.pi / 2)
    gueule = 26 * max(0.0, S(min(1, max(0, (t - 0.25) / 0.3)) * math.pi)) if t < 0.55 else 6
    return merge(wings(**REST), tail_wave(t * 6, 6, 3),
                 {"Cou1": [(X, 38 * bas)], "Cou2": [(X, 22 * bas)], "Tete": [(X, 18 * bas)],
                  "Machoire": [(X, -gueule)], "Epaule.L": [(X, -8 * bas)], "Epaule.R": [(X, -8 * bas)],
                  "__root_loc": (0, 0, -0.08 * bas)})
action("Collecte", 36, collecte)

# 4. Dépôt (36) : se penche, desserre la gueule (l'orbe tombe), petit hochement satisfait
def depot(f):
    t = f / 36
    bas = S(min(1, t / 0.4) * math.pi / 2) if t < 0.6 else S((1 - (t - 0.6) / 0.4) * math.pi / 2)
    gueule = 6 if t < 0.35 else (24 if t < 0.55 else 0)
    hoche = 8 * S(max(0, t - 0.65) / 0.35 * 2 * math.pi)
    return merge(wings(**REST), tail_wave(t * 6, 8, 2),
                 {"Cou1": [(X, 30 * bas)], "Cou2": [(X, 16 * bas)], "Tete": [(X, 12 * bas + hoche)],
                  "Machoire": [(X, -gueule)]})
action("Depot", 36, depot)

# 5. Regard (72) : tourne la tête à gauche, à droite, puis revient
def regard(f):
    t = f / 72
    tour = 35 * S(t * 2 * math.pi)
    return merge(wings(**REST), tail_wave(t * 4, 5, 3),
                 {"Cou1": [(Z, tour * 0.4)], "Cou2": [(Z, tour * 0.3)], "Tete": [(Z, tour * 0.5), (X, -6 * abs(S(t * 2 * math.pi)))]})
action("Regard", 72, regard, 3)

# 6. Étirement (60) : pattes avant tendues, croupe haute, ailes déployées vers le ciel
def etirement(f):
    k = S(min(1.0, f / 60 * 1.6) * math.pi / 2) * (1 if f < 42 else (60 - f) / 18)
    return merge(wings(up=28 + 30 * k, sweep=78 - 90 * k, fold=150 - 130 * k, fore=10 * k, fingers=-8 + 18 * k, spread=-1 + 6 * k),
                 tail_wave(f / 8, 6, 10 * k),
                 {"Epaule.L": [(X, -30 * k)], "Epaule.R": [(X, -30 * k)], "AvantBras.L": [(X, 20 * k)], "AvantBras.R": [(X, 20 * k)],
                  "Torse": [(X, 12 * k)], "Cou1": [(X, -10 * k)], "Tete": [(X, -14 * k)], "Machoire": [(X, -10 * k)],
                  "__root_loc": (0, 0, -0.12 * k)})
action("Etirement", 60, etirement)

# 7. Secoue (36) : s'ébroue de la tête à la queue
def secoue(f):
    t = f / 36
    env = S(t * math.pi)
    v = 14 * env * S(t * 7 * 2 * math.pi)
    return merge(wings(up=28 + 10 * env, sweep=78 - 20 * env, fold=150 - 40 * env, fingers=-8 + 10 * env * S(t * 14 * math.pi)),
                 {f"Queue{i + 1}": [(Z, v * (0.6 + 0.2 * i))] for i in range(5)},
                 {"Cou1": [(Y, v)], "Tete": [(Y, -v * 0.8)], "Torse": [(Y, v * 0.5)], "Bassin": [(Y, -v * 0.3)]})
action("Secoue", 36, secoue, 1)

# 8. Toilettage (72) : se retourne vers l'aile gauche, la mordille, revient
def toilettage(f):
    t = f / 72
    k = S(min(1, t / 0.3) * math.pi / 2) if t < 0.75 else S((1 - (t - 0.75) / 0.25) * math.pi / 2)
    croc = 10 * max(0.0, S(t * 10 * math.pi)) if 0.3 < t < 0.75 else 0
    w = wings(**REST)
    w["AileBras.L"] = [(Y, -(28 + 14 * k)), (Z, 78 - 30 * k)]
    return merge(w, tail_wave(t * 4, 5, 3),
                 {"Cou1": [(Z, 40 * k)], "Cou2": [(Z, 35 * k), (X, 8 * k)], "Tete": [(Z, 30 * k), (X, 10 * k)],
                  "Machoire": [(X, -croc)], "Torse": [(Z, 8 * k)]})
action("Toilettage", 72, toilettage, 2)

# 9. Sommeil (boucle 96) : couché, tête posée, respiration lente
def sommeil(f):
    ph = f / 96 * 2 * math.pi
    return merge(wings(up=22, sweep=84, fold=158, fingers=-10, spread=-2), couche(),
                 {f"Queue{i + 1}": [(Z, 18 + 3 * i + 1.5 * S(ph - i * 0.5)), (X, -4)] for i in range(5)},
                 {"Ventre": [(X, 2.5 * S(ph))], "Torse": [(X, 1.5 * S(ph))], "Cou1": [(X, 30), (Z, -14)], "Cou2": [(X, 16)],
                  "Tete": [(X, 14 + 1.5 * S(ph))], "__root_loc": (0, 0, -0.32)})
action("Sommeil", 96, sommeil, 4)

# 10. Content (36) : petit bond sur place, ailes qui frétillent, queue qui fouette
def content(f):
    t = f / 36
    saut = max(0.0, S(t * 2 * math.pi)) if t < 0.5 else 0.0
    return merge(wings(up=28 + 22 * saut, sweep=78 - 40 * saut, fold=150 - 70 * saut, fingers=6 * saut, spread=3 * saut),
                 tail_wave(t * 16, 18, -4),
                 {"Cou1": [(X, -10 * saut)], "Tete": [(X, -12 * saut + 6 * S(t * 4 * math.pi))], "Machoire": [(X, -8 * saut)],
                  "Cuisse.L": [(X, -15 * saut)], "Cuisse.R": [(X, -15 * saut)], "__root_loc": (0, 0, 0.35 * saut)})
action("Content", 36, content, 1)

# 11. Bâillement (48) : tête levée, gueule grande ouverte, ailes légèrement soulevées
def baillement(f):
    t = f / 48
    k = S(min(1, t / 0.45) * math.pi / 2) if t < 0.7 else S((1 - (t - 0.7) / 0.3) * math.pi / 2)
    return merge(wings(up=28 + 8 * k, sweep=78 - 10 * k, fold=150 - 12 * k, fingers=-8),
                 tail_wave(t * 3, 4, 3),
                 {"Cou1": [(X, -14 * k)], "Cou2": [(X, -8 * k)], "Tete": [(X, -18 * k)], "Machoire": [(X, -38 * k)]})
action("Baillement", 48, baillement)

for a in NOUVELLES.values():
    L.cyclic_ease(a)
arm.animation_data.action = bpy.data.actions["Repos"]
bpy.ops.wm.save_as_mainfile(filepath=SORTIE, copy=True)
print("[phase3] actions :", sorted(a.name for a in bpy.data.actions), "->", SORTIE)
