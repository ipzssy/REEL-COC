# Cycle complet de Brindeflamme v2 (exécuté par rendre.py, modes « cycle » et « video ») :
# repos -> accroupi -> décollage -> battements -> récupération de l'orbe -> transport -> dépôt -> retour -> atterrissage -> repos.
# Les poses viennent des PISTES RÉELLES (Repos / Vol / Plane refaites pour v2 ; Decollage, Collecte, Depot, Atterrissage = pistes de la famille dont seul le repli des ailes est adapté), mélangées
# comme le fait le jeu (fondu de 0,25 s ; Collecte et Dépôt joués en vol avec un poids de 0,65). Le déplacement du
# dragon dans l'espace (montée, trajet) est fait par le jeu : il est reproduit ici par une trajectoire simple.
# (Ce fichier est lu par rendre.py : scene, arm, monde, camera, rendu, mat, link, ECH, BAS existent déjà.)
import math
from mathutils import Vector as V, Quaternion, Euler

FPS = 24
# (étiquette, piste, durée en images, vitesse de lecture, piste de fond si couche à 0,65)
SEGMENTS = [
    ("Repos", "Repos", 36, 1.0, None),
    ("Préparation (accroupi) et décollage", "Decollage", 36, 1.0, None),
    ("Battements d'ailes", "Vol", 36, 1.2, None),
    ("Récupération de l'orbe", "Collecte", 36, 1.0, "Vol"),
    ("Transport", "Vol", 24, 1.2, None),
    ("Transport (plané)", "Plane", 24, 1.0, None),
    ("Dépôt", "Depot", 36, 1.0, "Vol"),
    ("Retour", "Vol", 48, 1.2, None),
    ("Atterrissage", "Atterrissage", 30, 1.0, None),
    ("Repos", "Repos", 36, 1.0, None),
]
TOTAL = sum(s[2] for s in SEGMENTS)
FONDU = 6  # 0,25 s


def courbes(act):
    d = {}
    for fc in act.fcurves:
        if not fc.data_path.startswith('pose.bones["'):
            continue
        b = fc.data_path.split('"')[1]
        prop = fc.data_path.rsplit(".", 1)[1]
        d.setdefault(b, {}).setdefault(prop, {})[fc.array_index] = fc
    return d


CACHE = {}


def echantillon(nom, t):
    """Pose (os -> (quaternion, position)) de la piste à l'image t (bouclée si piste en boucle)."""
    act = bpy.data.actions[nom]
    if nom not in CACHE:
        CACHE[nom] = courbes(act)
    f0, f1 = act.frame_range
    boucle = nom.split("_")[0] in ("Repos", "Vol", "Plane")
    t = f0 + ((t % (f1 - f0)) if boucle else min(t, f1 - f0))
    out = {}
    for b, props in CACHE[nom].items():
        q = props.get("rotation_quaternion", {})
        l = props.get("location", {})
        quat = Quaternion([q[i].evaluate(t) if i in q else (1, 0, 0, 0)[i] for i in range(4)]).normalized()
        loc = V([l[i].evaluate(t) if i in l else 0.0 for i in range(3)])
        out[b] = (quat, loc)
    return out


def melange(a, b, w):
    out = {}
    for k in set(a) | set(b):
        qa, la = a.get(k, (Quaternion(), V()))
        qb, lb = b.get(k, (Quaternion(), V()))
        out[k] = (qa.slerp(qb, w), la.lerp(lb, w))
    return out


def pose_globale(f):
    """Pose à l'image globale f, avec fondu depuis le segment précédent."""
    debut = 0
    prec = None
    for i, (lab, nom, n, vit, fond) in enumerate(SEGMENTS):
        if f < debut + n or i == len(SEGMENTS) - 1:
            loc = f - debut
            p = echantillon(nom, loc * vit)
            if fond:
                p = melange(echantillon(fond, loc * 1.2), p, 0.65)
            if prec is not None and loc < FONDU:
                w = loc / FONDU
                w = w * w * (3 - 2 * w)
                p = melange(prec(loc), p, w)
            return p, lab, i
        # pose de fin du segment précédent, prolongée pendant le fondu
        def fin(x, nom=nom, n=n, vit=vit, fond=fond):
            p = echantillon(nom, (n + x) * vit)
            return melange(echantillon(fond, (n + x) * 1.2), p, 0.65) if fond else p
        prec = fin
        debut += n
    raise RuntimeError


# ---------------------------------------------------------------- trajectoire dans le décor (studs)
PERCHOIR, ORBE, DEPOT = V((0, 0, 0)), V((-17, 0, 0)), V((-31, 0, 0))
H_ORBE = 3.2   # sommet du socle de l'orbe


def lisse(x):
    x = max(0.0, min(1.0, x))
    return x * x * (3 - 2 * x)


def bornes(i):
    a = sum(s[2] for s in SEGMENTS[:i])
    return a, a + SEGMENTS[i][2]


def trajectoire(f):
    """Position (x, y, z) et cap (radians autour de Z) du dragon."""
    def seg(i):
        a, b = bornes(i)
        return (f - a) / (b - a)
    pos, cap = V(PERCHOIR), -math.pi / 2   # cap -90° : le museau regarde vers -X
    if f < bornes(1)[0]:
        return pos, cap
    if f < bornes(2)[0]:                       # décollage : on quitte le sol après l'accroupi (40 %)
        t = seg(1)
        return V((-2.5 * lisse((t - 0.4) / 0.6), 0, 4.0 * lisse((t - 0.38) / 0.62))), cap
    if f < bornes(3)[0]:                       # montée et trajet vers l'orbe
        t = seg(2)
        return V((-2.5 - 7.5 * t, 0, 4.0 + 3.0 * math.sin(t * math.pi * 0.9))), cap
    if f < bornes(4)[0]:                       # piqué sur l'orbe, saisie, remontée
        t = seg(3)
        z = 6.3 - 3.4 * math.sin(min(1.0, t * 1.1) * math.pi)
        return V((-10 - 7 * t, 0, max(z, 2.2))), cap
    if f < bornes(6)[0]:                       # transport (battements puis plané)
        t = (f - bornes(4)[0]) / (bornes(6)[0] - bornes(4)[0])
        return V((-17 - 9.5 * t, 0, 5.8 + 0.6 * math.sin(t * math.pi))), cap
    if f < bornes(7)[0]:                       # dépôt au-dessus du panier
        t = seg(6)
        return V((-26.5 - 4.5 * lisse(t), 0, 5.8 - 1.3 * math.sin(t * math.pi))), cap
    if f < bornes(8)[0]:                       # demi-tour et retour
        t = seg(7)
        cap = -math.pi / 2 + math.pi * lisse(t / 0.55)
        x = -31 + 2.5 * math.sin(lisse(t / 0.55) * math.pi) * 0 + 27.0 * lisse((t - 0.25) / 0.75)
        y = -4.0 * math.sin(lisse(t / 0.55) * math.pi)
        return V((x, y, 5.5 + 0.8 * math.sin(t * math.pi))), cap
    if f < bornes(9)[0]:                       # atterrissage
        t = seg(8)
        return V((-4.0 + 4.0 * lisse(t), 0, 5.5 * (1 - lisse(t / 0.8)))), math.pi / 2
    return V(PERCHOIR), math.pi / 2


# ---------------------------------------------------------------- décor
def decor():
    pierre, bois = mat("Pierre", (0.55, 0.52, 0.48), 0.9), mat("Bois", (0.45, 0.28, 0.14), 0.85)
    bpy.ops.mesh.primitive_cylinder_add(radius=5.2, depth=0.3, location=(0, 0, -0.1), vertices=24)
    bpy.context.active_object.data.materials.append(pierre)
    bpy.ops.mesh.primitive_cylinder_add(radius=0.9, depth=H_ORBE, location=(ORBE.x, 0, H_ORBE / 2), vertices=10)
    bpy.context.active_object.data.materials.append(pierre)
    bpy.ops.mesh.primitive_cylinder_add(radius=2.2, depth=1.6, location=(DEPOT.x, 0, 0.8), vertices=16)
    bpy.context.active_object.data.materials.append(bois)
    feuil, tronc = mat("Feuillage", (0.12, 0.33, 0.12), 0.9), bois
    for k, (x, y) in enumerate(((-8, 14), (-22, 16), (-38, 12), (6, 15), (-45, -2), (12, 6), (-30, 22))):
        s = 1.0 + 0.25 * (k % 3)
        bpy.ops.mesh.primitive_cylinder_add(radius=0.5 * s, depth=3 * s, location=(x, y, 1.5 * s), vertices=8)
        bpy.context.active_object.data.materials.append(tronc)
        bpy.ops.mesh.primitive_cone_add(radius1=2.6 * s, depth=6 * s, location=(x, y, 5.5 * s), vertices=10)
        bpy.context.active_object.data.materials.append(feuil)
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.75, location=(ORBE.x, 0, H_ORBE + 0.75), segments=16, ring_count=8)
    orbe = bpy.context.active_object
    orbe.name = "Orbe"
    orbe.data.materials.append(mat("OrbeMat", (1.0, 0.7, 0.2), 0.3, 1.2))
    bpy.ops.object.shade_smooth()
    return orbe


monde()
orbe = decor()
arm.rotation_mode = "XYZ"
pbs = arm.pose.bones
for pb in pbs:
    pb.rotation_mode = "QUATERNION"
cyc = bpy.data.actions.new("Cycle")
arm.animation_data_create()
arm.animation_data.action = cyc
etiquettes = []
cam = camera((0, -27, 7), (0, 0, 3), 40)
cam_pos = None
depot_debut, depot_fin = bornes(6)
coll_a, coll_b = bornes(3)
lache = None
for f in range(TOTAL):
    p, lab, i = pose_globale(f)
    for pb in pbs:
        q, l = p.get(pb.name, (Quaternion(), V()))
        pb.rotation_quaternion = q
        pb.location = l
        pb.keyframe_insert("rotation_quaternion", frame=f)
        pb.keyframe_insert("location", frame=f)
    pos, cap = trajectoire(f)
    arm.location = (pos.x, pos.y, pos.z - BAS)
    arm.rotation_euler = (0, 0, cap)
    arm.keyframe_insert("location", frame=f)
    arm.keyframe_insert("rotation_euler", frame=f)
    scene.frame_set(f)
    bpy.context.view_layer.update()
    # orbe : saisie au milieu de la récupération, portée sous la gueule, lâchée au milieu du dépôt, chute dans le panier
    bouche = arm.matrix_world @ pbs["Machoire"].tail
    if f < coll_a + 18:
        o = V((ORBE.x, 0, H_ORBE + 0.75))
    elif f < depot_debut + 18:
        o = bouche + V((0, 0, -0.95))
    else:
        if lache is None:
            lache = (f, bouche + V((0, 0, -0.95)))
        dt = (f - lache[0]) / FPS
        o = lache[1] + V((0, 0, -0.5 * 30 * dt * dt))
        o.z = max(o.z, 1.6 + 0.5)
        o.x = lache[1].x + (DEPOT.x - lache[1].x) * min(1, dt * 3)
    orbe.location = o
    orbe.keyframe_insert("location", frame=f)
    # caméra rapprochée qui suit le dragon (de côté, un peu au-dessus), lissée
    voulu = V((pos.x + 3.0, pos.y - 26.0, pos.z + 6.5))
    cam_pos = voulu if cam_pos is None else cam_pos.lerp(voulu, 0.18)
    cam.location = cam_pos
    cible = V((pos.x, pos.y, pos.z + 3.4))
    cam.rotation_euler = (cible - cam_pos).to_track_quat("-Z", "Y").to_euler()
    cam.keyframe_insert("location", frame=f)
    cam.keyframe_insert("rotation_euler", frame=f)
    etiquettes.append(lab)

scene.frame_start, scene.frame_end = 0, TOTAL - 1
json.dump({"etiquettes": etiquettes, "fps": FPS, "segments": [(s[0], s[1], s[2]) for s in SEGMENTS]},
          open(os.path.join(OUT, "cycle_etiquettes.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=0)

if MODE == "cycle":
    # 16 images clés pour la planche chronologique
    IMAGES = [(4, "Repos"), (44, "Accroupi"), (58, "Décollage"), (66, "Envol"), (80, "Battement (haut)"),
              (86, "Battement (bas)"), (126, "Récupération"), (150, "Transport (battements)"), (176, "Transport (plané)"),
              (208, "Dépôt"), (232, "Retour : demi-tour"), (262, "Retour"), (282, "Atterrissage : freinage"),
              (296, "Atterrissage : contact"), (306, "Repliement"), (330, "Repos")]
    for f, lab in IMAGES:
        scene.frame_set(f)
        rendu(os.path.join(OUT, f"cycle_{f:03d}.jpg"), (640, 400))
    json.dump(IMAGES, open(os.path.join(OUT, "cycle_images.json"), "w", encoding="utf-8"), ensure_ascii=False)
else:
    try:
        scene.eevee.taa_render_samples = 16
    except Exception:
        pass
    debut = int(os.environ.get("DEBUT", "0"))
    for f in range(debut, TOTAL):
        scene.frame_set(f)
        rendu(os.path.join(OUT, f"v_{f:03d}.jpg"), (960, 540))
