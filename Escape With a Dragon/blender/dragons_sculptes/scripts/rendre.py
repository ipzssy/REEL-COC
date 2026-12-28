# Rendus de contrôle EEVEE des dragons sculptés (et des modèles actuels, avec les mêmes caméras et la même lumière).
# Usage : blender -b <fichier.blend> -P rendre.py -- <vues.json | nom de jeu> <dossier_sortie> [prefixe]
#   jeux intégrés : rapide (4 vues), complet (10 vues), poses (animations de la famille)
#   vues.json = [{ "nom", "action", "image", "ang" (0 = face, -90 = profil gauche, 180 = dos), "haut" (degrés),
#                  "sur" ("tout" | "tete" | "corps" | [x, y, z]), "zoom" (1 = cadré), "taille" [l, h], "sol" (bool),
#                  "fond" "ciel" | "nuit" | "gris", "perso" ([x, y] : place d'un personnage de 5 studs), "leve" (hauteur ajoutée), "ouvre" (degrés de mâchoire),
#                  "ferme" (paupières 0..1), "duree" et "pas" (suite d'images), "boucle" (longueur de la piste rejouée),
#                  "tourne" (degrés parcourus par la caméra), "cligne" [images] }]
#   "sur" accepte aussi {"os": [noms d'os], "r": marge}
# Un rendu Blender n'est PAS une preuve d'intégration dans Roblox.
import sys, os, math, json
import bpy
from mathutils import Vector as V, Quaternion

argv = sys.argv[sys.argv.index("--") + 1:]
JEU, OUT = argv[0], os.path.abspath(argv[1])
PREF = argv[2] if len(argv) > 2 else ""
os.makedirs(OUT, exist_ok=True)
sc = bpy.context.scene
arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
NOM = arm.name[3:]
corps = bpy.data.objects.get(NOM)
neon = bpy.data.objects.get(NOM + "_Neon")
if corps is None:                       # anciens fichiers des familles : les maillages liés au squelette
    lies = [o for o in bpy.data.objects if o.type == "MESH" and o.find_armature() == arm]
    neon = next((o for o in lies if "neon" in o.name.lower()), None)
    corps = max((o for o in lies if o != neon), key=lambda o: len(o.data.polygons))
for o in list(bpy.data.objects):
    if o.type in ("LIGHT", "CAMERA") or (o.type == "MESH" and o not in (corps, neon)):
        bpy.data.objects.remove(o, do_unlink=True)

T, Q = dict(taille=[760, 620]), dict(taille=[560, 460])
JEUX = {
    "rapide": [dict(nom="34", action="Repos", ang=-38, haut=14, **T), dict(nom="face", action="Repos", ang=0, haut=6, **T),
               dict(nom="tete", action="Repos", ang=-32, haut=10, sur="tete", **T), dict(nom="vol", action="Vol", image=4, ang=-42, haut=24, sol=False, **T)],
    "complet": [dict(nom="34", action="Repos", ang=-38, haut=14, **T), dict(nom="face", action="Repos", ang=0, haut=6, **T),
                dict(nom="profil", action="Repos", ang=-90, haut=5, **T), dict(nom="dos", action="Repos", ang=145, haut=22, **T),
                dict(nom="dessus", action="Vol", image=8, ang=-1, haut=80, sol=False, **T), dict(nom="dessous", action="Plane", ang=-25, haut=-38, sol=False, **T),
                dict(nom="tete", action="Repos", ang=-32, haut=10, sur="tete", **T), dict(nom="tete_face", action="Repos", ang=0, haut=2, sur="tete", **T),
                dict(nom="tete_profil", action="Repos", ang=-90, haut=2, sur="tete", **T), dict(nom="vol", action="Vol", image=4, ang=-42, haut=24, sol=False, **T),
                dict(nom="vol_haut", action="Vol", image=0, ang=-30, haut=8, sol=False, **T), dict(nom="ferme", action="Repos", ang=-32, haut=10, sur="tete", ferme=1.0, ouvre=22, **T)],
    "poses": [dict(nom=a + str(i), action=a, image=i, ang=-48, haut=12, sol=a not in ("Vol", "Plane", "Collecte", "Depot"), **Q)
              for a, l in (("Repos", (0, 24)), ("Vol", (0, 6, 12, 18)), ("Plane", (12,)), ("Marche", (8, 24)), ("Course", (4, 12)),
                           ("Rugissement", (20,)), ("Presentation", (40,)), ("Sommeil", (48,)), ("Decollage", (18,)), ("Collecte", (18,))) for i in l],
}
VUES = JEUX[JEU] if JEU in JEUX else json.load(open(JEU, encoding="utf-8"))


def link(o):
    sc.collection.objects.link(o)
    return o


def mat(nom, rgb, rough=0.9, emit=0.0):
    m = bpy.data.materials.new(nom)
    m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Roughness"].default_value = rough
    if emit:
        b.inputs["Emission Color"].default_value = (*rgb, 1)
        b.inputs["Emission Strength"].default_value = emit
    return m


# ---------------------------------------------------------------- monde proche du jeu : ciel bleu, soleil chaud, herbe
FONDS = {"ciel": (((0.2, 0.45, 0.88), (0.62, 0.8, 0.95), (0.4, 0.62, 0.34), (0.36, 0.38, 0.33)), 0.95),
         "nuit": (((0.02, 0.03, 0.11), (0.07, 0.1, 0.24), (0.03, 0.05, 0.05), (0.04, 0.05, 0.09)), 0.7),
         "gris": (((0.36, 0.38, 0.42), (0.42, 0.44, 0.48), (0.26, 0.27, 0.29), (0.26, 0.27, 0.29)), 0.9)}
sc.render.engine = "BLENDER_EEVEE_NEXT"
vt = [i.identifier for i in bpy.types.ColorManagedViewSettings.bl_rna.properties["view_transform"].enum_items]
for v in ("Khronos PBR Neutral", "Standard"):
    try:
        sc.view_settings.view_transform = v
        break
    except TypeError:
        continue
sc.view_settings.look = "None"
sc.eevee.taa_render_samples = int(os.environ.get("ECH", "32"))
sc.eevee.use_shadows = True
w = bpy.data.worlds.new("Ciel")
sc.world = w
w.use_nodes = True
FOND = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
# ciel en dégradé ; sous l'horizon, l'herbe renvoie un peu de lumière sur les ventres et le dessous des ailes
_nt = w.node_tree
_tc, _sep, RAMPE = (_nt.nodes.new(x) for x in ("ShaderNodeTexCoord", "ShaderNodeSeparateXYZ", "ShaderNodeValToRGB"))
_ma = _nt.nodes.new("ShaderNodeMath")
_ma.operation = "MULTIPLY_ADD"
_ma.inputs[1].default_value, _ma.inputs[2].default_value = 0.5, 0.5
_nt.links.new(_tc.outputs["Generated"], _sep.inputs[0])
_nt.links.new(_sep.outputs[2], _ma.inputs[0])
_nt.links.new(_ma.outputs[0], RAMPE.inputs[0])
_lp, _mix = _nt.nodes.new("ShaderNodeLightPath"), _nt.nodes.new("ShaderNodeMix")
_mix.data_type = "RGBA"
_ec = [i for i in _mix.inputs if i.type == "RGBA"]          # sous l'horizon : décor vu par la caméra / lumière renvoyée, neutre
_mi = _nt.nodes.new("ShaderNodeMath")
_mi.operation = "LESS_THAN"
_mi.inputs[1].default_value = 0.5
_mu = _nt.nodes.new("ShaderNodeMath")
_mu.operation = "MULTIPLY"
_no = _nt.nodes.new("ShaderNodeMath")
_no.operation = "SUBTRACT"
_no.inputs[0].default_value = 1.0
_nt.links.new(_ma.outputs[0], _mi.inputs[0])
_nt.links.new(_lp.outputs["Is Camera Ray"], _no.inputs[1])
_nt.links.new(_mi.outputs[0], _mu.inputs[0])
_nt.links.new(_no.outputs[0], _mu.inputs[1])
_nt.links.new(_mu.outputs[0], _mix.inputs[0])
_nt.links.new(RAMPE.outputs[0], _ec[0])
REBOND = _ec[1]
_nt.links.new(next(o for o in _mix.outputs if o.type == "RGBA"), FOND.inputs[0])
while len(RAMPE.color_ramp.elements) < 4:
    RAMPE.color_ramp.elements.new(0.5)


def ciel(coul):
    zenith, horizon, sol, rebond = coul
    REBOND.default_value = (*rebond, 1)
    for e, (p, c) in zip(RAMPE.color_ramp.elements, ((0.0, sol), (0.49, sol), (0.515, horizon), (0.85, zenith))):
        e.position, e.color = p, (*c, 1)


LAMPES = []
for nom, e, coul, rot in (("Soleil", 3.4, (1.0, 0.96, 0.88), (46, 6, -34)), ("Contre", 1.3, (0.8, 0.9, 1.0), (62, 0, 158))):
    li = bpy.data.lights.new(nom, "SUN")
    li.energy, li.color, li.angle = e, coul, math.radians(6)
    LAMPES.append((li, e, coul))
    o = link(bpy.data.objects.new(nom, li))
    o.rotation_euler = [math.radians(x) for x in rot]
bpy.ops.mesh.primitive_plane_add(size=600)
SOL = bpy.context.active_object
SOL.data.materials.append(mat("Herbe", (0.2, 0.36, 0.13), 0.95))
cam = link(bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")))
sc.camera = cam
cam.data.lens = 50
cam.data.clip_end = 2000
for pb in arm.pose.bones:
    pb.rotation_mode = "QUATERNION"
PERSO = []


def personnage(x, y, z, u):
    """Personnage Roblox de 5 studs (u = unités Blender par stud)."""
    peau, haut, bas = mat("Peau", (0.95, 0.72, 0.2)), mat("Haut", (0.04, 0.25, 0.7)), mat("Bas", (0.08, 0.36, 0.12))
    for c, t, m in (((-0.5, 0, 1), (1, 1, 2), bas), ((0.5, 0, 1), (1, 1, 2), bas), ((0, 0, 3), (2, 1, 2), haut), ((-1.5, 0, 3), (1, 1, 2), peau),
                    ((1.5, 0, 3), (1, 1, 2), peau), ((0, 0, 4.55), (1.15, 1.15, 1.1), peau)):
        bpy.ops.mesh.primitive_cube_add(size=1, location=(x + c[0] * u, y + c[1] * u, z + c[2] * u))
        o = bpy.context.active_object
        o.scale = (t[0] * u * 0.98, t[1] * u * 0.98, t[2] * u * 0.98)
        o.data.materials.append(m)
        PERSO.append(o)


def poser(v, image):
    for o in PERSO:
        o.hide_render = True
    a = bpy.data.actions.get(v.get("action", "Repos"))
    for pb in arm.pose.bones:          # aucune trace de la vue d'avant (les pistes n'animent pas les paupières)
        pb.rotation_quaternion, pb.location = (1, 0, 0, 0), (0, 0, 0)
    arm.animation_data_create()
    arm.animation_data.action = a
    if a and getattr(a, "slots", None) and len(a.slots):
        arm.animation_data.action_slot = a.slots[0]
    if not a:
        for pb in arm.pose.bones:
            pb.rotation_quaternion, pb.location = (1, 0, 0, 0), (0, 0, 0)
    sc.frame_set(image)
    if v.get("ouvre") or v.get("ferme") is not None:
        if a:                          # l'expression s'ajoute à la pose lue dans la piste
            q = {pb.name: (pb.rotation_quaternion.copy(), pb.location.copy()) for pb in arm.pose.bones}
            arm.animation_data.action = None
            for pb in arm.pose.bones:
                pb.rotation_quaternion, pb.location = q[pb.name]
        pb = arm.pose.bones.get("Machoire")
        if pb and v.get("ouvre"):
            b = arm.data.bones["Machoire"]
            ax = b.matrix_local.to_3x3().inverted() @ V((1, 0, 0))
            pb.rotation_quaternion = Quaternion(ax.normalized(), math.radians(v["ouvre"])) @ pb.rotation_quaternion
        for c in (".L", ".R"):         # exactement la rotation du jeu : CFrame.Angles(0, 0, 1,8 × fermeture)
            pb = arm.pose.bones.get("Paupiere" + c)
            if pb:
                pb.rotation_quaternion = Quaternion((0, 0, 1), -1.8 * (v.get("ferme") or 0.0))
    bpy.context.view_layer.update()


def points(objs):
    dg = bpy.context.evaluated_depsgraph_get()
    out = []
    for o in objs:
        ev = o.evaluated_get(dg)
        me = ev.to_mesh()
        n = len(me.vertices)
        pas = max(1, n // 1500)
        out += [o.matrix_world @ me.vertices[i].co for i in range(0, n, pas)]
        ev.to_mesh_clear()
    return out


def cadrer(v):
    pts = points([o for o in (corps, neon) if o] + (PERSO if v.get("perso") else []))
    lo, hi = V([min(p[i] for p in pts) for i in range(3)]), V([max(p[i] for p in pts) for i in range(3)])
    sur = v.get("sur", "tout")
    if sur == "tete":
        pb = arm.pose.bones["Tete"]
        t = arm.matrix_world @ pb.head
        d = arm.matrix_world @ pb.tail - t
        c = t + d * v.get("avance", 0.3) + V((0, 0, d.length * v.get("monte", 0.16)))
        r = d.length * v.get("large", 0.95)
        pts = [c + V((sx * r, sy * r * 0.8, sz * r * 0.8)) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]
    elif sur == "corps":
        b = arm.pose.bones
        c = arm.matrix_world @ ((b["Torse"].head + b["Bassin"].head) / 2)
        r = (arm.matrix_world @ b["Tete"].head - arm.matrix_world @ b["Bassin"].head).length
        pts = [c + V((sx * r, sy * r, sz * r * 0.7)) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]
    elif isinstance(sur, list):
        c = V(sur[:3])
        r = sur[3] if len(sur) > 3 else 3.0
        pts = [c + V((sx * r, sy * r, sz * r)) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]
    elif isinstance(sur, dict):             # autour d'os nommés
        b = [arm.matrix_world @ p for n in sur["os"] for p in (arm.pose.bones[n].head, arm.pose.bones[n].tail)]
        r = sur.get("r", 1.0)
        pts = [p + V((sx * r, sy * r, sz * r)) for p in b for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]
        c = sum(b, V()) / len(b)
    else:
        c = (lo + hi) / 2
    a, h = math.radians(v.get("ang", -38)), math.radians(v.get("haut", 12))
    d = V((math.sin(a) * math.cos(h), -math.cos(a) * math.cos(h), math.sin(h)))
    q = (-d).to_track_quat("-Z", "Y")
    cam.rotation_mode = "QUATERNION"
    cam.rotation_quaternion = q
    l, ht = v.get("taille", [760, 620])
    fx = 36.0 / (2 * cam.data.lens) * (1.0 if l >= ht else l / ht)
    fy = fx * ht / l
    droite, haut_ = q @ V((1, 0, 0)), q @ V((0, 1, 0))
    dist = 0.5
    for _ in range(3):                  # recentrage sur la projection puis distance qui fait tout tenir
        xs = [(p - c).dot(droite) for p in pts]
        ys = [(p - c).dot(haut_) for p in pts]
        c = c + droite * (min(xs) + max(xs)) / 2 + haut_ * (min(ys) + max(ys)) / 2
        dist = max(max(abs((p - c).dot(droite)) / fx, abs((p - c).dot(haut_)) / fy) + (p - c).dot(d) for p in pts)
    dist = dist * 1.06 / v.get("zoom", 1.0)
    cam.location = c + d * dist
    return lo, hi, c, dist


def viser(ang, haut, c, dist):
    """même cible et même distance, autre angle (film)"""
    a, h = math.radians(ang), math.radians(haut)
    d = V((math.sin(a) * math.cos(h), -math.cos(a) * math.cos(h), math.sin(h)))
    cam.rotation_quaternion = (-d).to_track_quat("-Z", "Y")
    cam.location = c + d * dist


for v in VUES:
    f0 = int(v.get("image", 0))
    images = range(f0, f0 + int(v["duree"]), int(v.get("pas", 1))) if v.get("duree") else [f0]
    cadre = None
    for k, f in enumerate(images):
        w = v
        if v.get("boucle"):
            f = f0 + (f - f0) % v["boucle"]
        if v.get("cligne"):
            w = dict(v, ferme=max([0.0] + [1 - abs(k - i) / 3.0 for i in v["cligne"]]))
        poser(w, f)
        if v.get("perso"):                  # [x, y] = place des pieds, à la hauteur du sol de la pose
            if not PERSO:
                x, y = v["perso"]
                personnage(x, y, min(p.z for p in points([corps])), v.get("unites_par_stud", 1.0))
                bpy.context.view_layer.update()
            for o in PERSO:
                o.hide_render = False
        if cadre is None or not v.get("fixe", True):
            cadre = cadrer(v)
        lo, hi, c, dist = cadre
        if v.get("tourne"):
            viser(v.get("ang", -38) + v["tourne"] * k / max(1, len(images) - 1), v.get("haut", 12), c, dist)
        SOL.hide_render = not v.get("sol", True)
        SOL.location.z = lo.z if k == 0 else SOL.location.z
        nuit = v.get("fond") == "nuit"
        for li, e, teinte in LAMPES:
            li.energy, li.color = (e * 0.3, (0.55, 0.68, 1.0)) if nuit else (e, teinte)
        coul, force = FONDS[v.get("fond", "ciel")]
        ciel(coul)
        FOND.inputs[1].default_value = force
        sc.render.resolution_x, sc.render.resolution_y = v.get("taille", [760, 620])
        sc.render.resolution_percentage = 100
        sc.render.image_settings.file_format = "JPEG"
        sc.render.image_settings.quality = 92
        sc.render.filepath = os.path.join(OUT, PREF + v["nom"] + (f"_{k:04d}" if v.get("duree") else "") + ".jpg")
        bpy.ops.render.render(write_still=True)
print("[rendus]", len(VUES), "vues ->", OUT, flush=True)
