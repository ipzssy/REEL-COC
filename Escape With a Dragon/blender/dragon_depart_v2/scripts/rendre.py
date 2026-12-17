# Rendus de contrôle EEVEE (JPEG) de Brindeflamme « Braise malicieuse » v2.
# Usage : blender -b ../Brindeflamme_BraiseMalicieuseV2.blend -P rendre.py -- <mode> <dossier_rendus>
#   mode : apercu | vues | expressions | cycle | video
# Échelle : 1 unité Blender = 1 stud en jeu ; MÊME facteur que v1 (9 studs pour 10,955 unités, × DragonScale 1,35).
# Personnage Roblox : 5 studs. Le v1 est chargé depuis blender/dragon_depart_v1 (non modifié) pour comparer.
import sys, os, math, json
import bpy
from mathutils import Vector as V, Quaternion, Euler

HERE = os.path.dirname(os.path.abspath(__file__))
PROJET = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
V1_BLEND = os.path.join(PROJET, "blender", "dragon_depart_v1", "Brindeflamme_BraiseMalicieuse.blend")
argv = sys.argv[sys.argv.index("--") + 1:]
MODE, OUT = argv[0], os.path.abspath(argv[1])
os.makedirs(OUT, exist_ok=True)
STATS = json.load(open(os.path.join(HERE, "..", "stats.json"), encoding="utf-8"))
ECH = 1.35 * 9 / 10.955                      # studs en jeu par unité Blender (identique à v1)
scene = bpy.context.scene
arm = bpy.data.objects["Os_Brindeflamme"]
corps = bpy.data.objects["Brindeflamme"]
neon = bpy.data.objects["Brindeflamme_Neon"]
vs = [v.co for v in corps.data.vertices]
arm.scale = (ECH,) * 3
BAS = min(v.z for v in vs) * ECH
for pb in arm.pose.bones:
    pb.rotation_mode = "QUATERNION"
if os.environ.get("SANS_NORMALE"):
    for m in corps.data.materials:
        for l in list(m.node_tree.links):
            if l.to_socket.name == "Normal":
                m.node_tree.links.remove(l)


def link(o):
    scene.collection.objects.link(o)
    return o


def mat(nom, rgb, rough=0.8, emit=0.0):
    m = bpy.data.materials.new(nom)
    m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Roughness"].default_value = rough
    if emit:
        b.inputs["Emission Color"].default_value = (*rgb, 1)
        b.inputs["Emission Strength"].default_value = emit
    return m


def boite(nom, c, taille, m, rot=None):
    bpy.ops.mesh.primitive_cube_add(size=1, location=c)
    o = bpy.context.active_object
    o.name = nom
    o.scale = taille
    if rot:
        o.rotation_euler = rot
    o.data.materials.append(m)
    return o


def personnage(x, y, z=0.0, assis=False, ecart=1.0):
    """Personnage Roblox R6 simplifié : 5 studs debout (jambes 2, torse 2, tête 1)."""
    peau, haut, bas = mat("Peau", (0.96, 0.8, 0.25)), mat("Haut", (0.05, 0.3, 0.75)), mat("Bas", (0.12, 0.45, 0.15))
    objs = []
    if assis:   # à califourchon : cuisses sur les flancs, jambes qui descendent vers l'avant
        for sx in (-1, 1):
            objs.append(boite("Jambe", (x + sx * (ecart + 0.35), y - 0.35, z - 0.55), (1, 1, 2), bas,
                              (math.radians(-28), math.radians(sx * 32), 0)))
        base = z
    else:
        for sx in (-0.5, 0.5):
            objs.append(boite("Jambe", (x + sx, y, z + 1.0), (1, 1, 2), bas))
        base = z + 2.0
    for sx in (-1.5, 1.5):
        objs.append(boite("Bras", (x + sx, y - (0.5 if assis else 0), base + 1.0 + (0.15 if assis else 0)), (1, 1, 2), peau,
                          (math.radians(-50), 0, 0) if assis else None))
    objs.append(boite("Torse", (x, y, base + 1.0), (2, 1, 2), haut))
    bpy.ops.mesh.primitive_cylinder_add(radius=0.6, depth=1.0, location=(x, y, base + 2.5))
    t = bpy.context.active_object
    t.data.materials.append(peau)
    bpy.ops.object.shade_smooth()
    objs.append(t)
    return objs


def charger_v1(x, y):
    with bpy.data.libraries.load(V1_BLEND, link=False) as (src, dst):
        dst.objects = [n for n in src.objects if n in ("Os_Brindeflamme", "Brindeflamme", "Brindeflamme_Neon")]
    a1 = None
    for o in dst.objects:
        scene.collection.objects.link(o)
        if o.type == "ARMATURE":
            a1 = o
    a1.animation_data_create()
    a1.animation_data.action = bpy.data.actions.get("Repos.001") or a1.animation_data.action
    c1 = next(o for o in dst.objects if o.type == "MESH" and not o.name.startswith("Brindeflamme_Neon") and o.parent == a1)
    v1 = [p.co for p in c1.data.vertices]
    a1.scale = (ECH,) * 3                        # même facteur que v2 : comparaison de taille honnête
    a1.location = (x, y, -min(p.z for p in v1) * ECH)
    return a1, [o for o in dst.objects]


def monde(sol=True, fond=(0.55, 0.68, 0.85)):
    try:
        scene.render.engine = "BLENDER_EEVEE_NEXT"
    except TypeError:
        scene.render.engine = "BLENDER_EEVEE"
    vt = [i.identifier for i in bpy.types.ColorManagedViewSettings.bl_rna.properties["view_transform"].enum_items]
    scene.view_settings.view_transform = "AgX" if "AgX" in vt else "Standard"
    scene.view_settings.look = "None"
    try:
        scene.eevee.taa_render_samples = 48
        scene.eevee.use_shadows = True
    except Exception:
        pass
    w = bpy.data.worlds.new("Ciel")
    scene.world = w
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value = (*fond, 1)
    bg.inputs[1].default_value = 0.9
    s = bpy.data.lights.new("Soleil", "SUN")
    s.energy = 3.2
    s.angle = math.radians(8)
    so = link(bpy.data.objects.new("Soleil", s))
    so.rotation_euler = (math.radians(48), math.radians(8), math.radians(-35))
    r = bpy.data.lights.new("Contre", "SUN")
    r.energy = 1.2
    r.color = (1.0, 0.86, 0.75)
    ro = link(bpy.data.objects.new("Contre", r))
    ro.rotation_euler = (math.radians(65), 0, math.radians(160))
    if sol:
        bpy.ops.mesh.primitive_plane_add(size=400, location=(0, 0, 0))
        p = bpy.context.active_object
        p.data.materials.append(mat("Herbe", (0.3, 0.5, 0.2), 0.95))
    arm.location.z = -BAS


def camera(pos, cible, lens=50, ortho=None):
    c = bpy.data.cameras.new("Cam")
    o = link(bpy.data.objects.new("Cam", c))
    o.location = pos
    o.rotation_euler = (V(cible) - V(pos)).to_track_quat("-Z", "Y").to_euler()
    c.lens = lens
    if ortho:
        c.type = "ORTHO"
        c.ortho_scale = ortho
    c.clip_end = 1000
    scene.camera = o
    return o


def rendu(chemin, res=(960, 720)):
    scene.render.resolution_x, scene.render.resolution_y = res
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "JPEG"
    scene.render.image_settings.quality = 90
    scene.render.filepath = chemin
    bpy.ops.render.render(write_still=True)


def action(nom, obj=None):
    obj = obj or arm
    obj.animation_data_create()
    a = bpy.data.actions[nom]
    obj.animation_data.action = a
    if getattr(a, "slots", None) and len(a.slots):
        obj.animation_data.action_slot = a.slots[0]


def sans_action():
    if arm.animation_data:
        arm.animation_data.action = None
    for pb in arm.pose.bones:
        pb.rotation_quaternion = (1, 0, 0, 0)
        pb.location = (0, 0, 0)


def expression(haut=0.0, bas=0.0, machoire=0.0, tete_y=0.0, tete_z=0.0, oreille_l=0.0, oreille_r=0.0, cou_x=0.0):
    """Pose d'expression. haut : fermeture de la paupière haute en RADIANS, appliquée EXACTEMENT comme le jeu
    (CFrame.Angles(0, 0, a) sur l'os Roblox = rotation Blender de -a autour de l'axe Z local de l'os)."""
    sans_action()
    pb = arm.pose.bones
    for c in (".L", ".R"):
        pb["Paupiere" + c].rotation_quaternion = Quaternion((0, 0, 1), -haut)
        pb["PaupiereBas" + c].rotation_quaternion = Quaternion((0, 0, 1), bas)

    def rw(nom, axe, deg):
        b = arm.data.bones[nom]
        ax = b.matrix_local.to_3x3().inverted() @ V(axe)
        pb[nom].rotation_quaternion = Quaternion(ax.normalized(), math.radians(deg)) @ pb[nom].rotation_quaternion
    rw("Machoire", (1, 0, 0), -machoire)
    rw("Tete", (0, 1, 0), tete_y)
    rw("Tete", (0, 0, 1), tete_z)
    rw("Cou1", (1, 0, 0), cou_x)
    rw("Oreille.L", (0, 1, 0), -oreille_l)
    rw("Oreille.L", (1, 0, 0), -0.4 * oreille_l)
    rw("Oreille.R", (0, 1, 0), oreille_r)
    rw("Oreille.R", (1, 0, 0), -0.4 * oreille_r)
    bpy.context.view_layer.update()


def tete_monde():
    bpy.context.view_layer.update()
    pb = arm.pose.bones["Tete"]
    return arm.matrix_world @ pb.head, (arm.matrix_world.to_3x3() @ (pb.tail - pb.head)).normalized()


def selle_et_cavalier():
    """Selle simple + personnage de 5 studs assis sur l'os d'assise du jeu (Ventre)."""
    bpy.context.view_layer.update()
    a = STATS["assise"]
    p = arm.matrix_world @ arm.pose.bones["Ventre"].head
    dos = p.z + a["dos_au_dessus_os"] * ECH
    cuir, orm = mat("Cuir", (0.36, 0.18, 0.08), 0.6), mat("OrSelle", (0.95, 0.7, 0.2), 0.3)
    bpy.ops.mesh.primitive_uv_sphere_add(radius=1, location=(p.x, p.y, dos + 0.05), segments=16, ring_count=8)
    s = bpy.context.active_object
    s.scale = (a["demi_largeur"] * ECH * 1.05, 1.15, 0.28)
    s.data.materials.append(cuir)
    bpy.ops.object.shade_smooth()
    bpy.ops.mesh.primitive_torus_add(major_radius=1.0, minor_radius=0.06, location=(p.x, p.y, dos + 0.12))
    t = bpy.context.active_object
    t.scale = (a["demi_largeur"] * ECH * 1.07, 1.18, 1)
    t.data.materials.append(orm)
    boite("Pommeau", (p.x, p.y - 0.95, dos + 0.45), (0.35, 0.3, 0.55), cuir)
    return [s, t] + personnage(p.x, p.y + 0.15, dos + 0.2, assis=True, ecart=a["demi_largeur"] * ECH)


if MODE == "apercu":
    monde()
    if os.environ.get("ACTION"):
        action(os.environ["ACTION"])
        scene.frame_set(int(os.environ.get("IMAGE", "0")))
    else:
        sans_action()
    cz = float(os.environ.get("CZ", "4.0"))
    dist = float(os.environ.get("DIST", "22"))
    for nom, ang, h in (("apercu_34", -40, 0.35), ("apercu_face", 0, 0.12), ("apercu_profil", -90, 0.1),
                        ("apercu_dos", 150, 0.5)):
        a = math.radians(ang)
        cible = V((0, 0, cz))
        dd = V((math.sin(a), -math.cos(a), h)).normalized()
        camera(cible + dd * dist, cible, 50)
        rendu(os.path.join(OUT, nom + ".jpg"), (720, 600))
    th, _ = tete_monde()
    camera(th + V((-4.6, -6.4, 1.4)), th + V((0, -1.2, 0.2)), 50)
    rendu(os.path.join(OUT, "apercu_tete.jpg"), (720, 600))

elif MODE == "vues":
    monde()
    action("Repos")
    scene.frame_set(0)
    perso = personnage(-11.5, 0)
    a1, objs1 = charger_v1(12.0, 0)
    a1.animation_data.action = None
    cible = V((0.5, 0, 3.8))
    for nom, ang, h, dist in (("vue_face", 0, 0.1, 58), ("vue_profil", -90, 0.06, 64),
                              ("vue_34", -38, 0.32, 60), ("vue_dessus", -20, 3.5, 58)):
        a = math.radians(ang)
        dd = V((math.sin(a), -math.cos(a), h)).normalized()
        if nom == "vue_profil":
            for o in perso:
                o.location.x += 11.5
                o.location.y -= 13
            a1.location.x -= 12.0
            a1.location.y += 19
            camera(V((0, 3.0, 3.8)) + dd * dist, V((0, 3.0, 3.8)), 50)
        else:
            camera(cible + dd * dist, cible, 50)
        rendu(os.path.join(OUT, nom + ".jpg"), (1280, 640))
        if nom == "vue_profil":
            for o in perso:
                o.location.x -= 11.5
                o.location.y += 13
            a1.location.x += 12.0
            a1.location.y -= 19
    for o in perso + objs1:
        o.hide_render = True
    # gros plans du nouveau modèle seul
    sans_action()
    th, _ = tete_monde()
    camera(th + V((-6.5, -9.0, 2.2)), th + V((0, -1.5, 0.3)), 50)
    rendu(os.path.join(OUT, "gros_tete.jpg"), (800, 640))
    action("Accueil")
    scene.frame_set(31)
    camera(V((-17, -28, 17)), V((0, 0.5, 5.5)), 50)
    rendu(os.path.join(OUT, "ailes_ouvertes.jpg"), (800, 640))
    action("Vol")
    scene.frame_set(7)
    arm.location.z = -BAS + 5.0
    camera(V((-22, -24, 16)), V((0, 1, 9.5)), 50)
    rendu(os.path.join(OUT, "en_vol.jpg"), (800, 640))
    arm.location.z = -BAS
    action("Repos")
    scene.frame_set(0)
    cav = selle_et_cavalier()
    camera(V((-24, -15, 11)), V((0, 0.8, 5.5)), 50)
    rendu(os.path.join(OUT, "selle_cavalier.jpg"), (800, 640))

elif MODE == "expressions":
    monde(sol=False, fond=(0.32, 0.38, 0.5))
    corps.hide_render = False
    poses = [
        ("Yeux ouverts (repos)", dict()),
        ("Clignement : mi-clos (jeu 50/100)", dict(haut=0.9)),
        ("Clignement : fermé (jeu 100/100)", dict(haut=1.8)),
        ("Joie", dict(haut=math.radians(-6), bas=math.radians(34), machoire=30, tete_y=-12, oreille_l=38, oreille_r=38,
                      cou_x=-8)),
        ("Curiosité", dict(haut=math.radians(-14), bas=math.radians(-4), machoire=4, tete_y=18, tete_z=-8,
                           oreille_l=40, oreille_r=-10, cou_x=-6)),
        ("Fierté (sourcils bas)", dict(haut=math.radians(22), bas=math.radians(14), tete_z=0, cou_x=-6, oreille_l=-20,
                                      oreille_r=-20)),
    ]
    lab = []
    for k, (nom, kw) in enumerate(poses):
        expression(**kw)
        th, td = tete_monde()
        cible = th + td * 1.1 + V((0, 0, 0.25))
        camera(cible + V((-5.6, -8.4, 2.6)), cible, 50)
        rendu(os.path.join(OUT, f"expr_{k}.jpg"), (720, 600))
        camera(cible + V((0.0, -10.5, 2.0)), cible, 50)
        rendu(os.path.join(OUT, f"expr_{k}_face.jpg"), (720, 600))
        lab.append(nom)
    json.dump(lab, open(os.path.join(OUT, "expressions.json"), "w", encoding="utf-8"), ensure_ascii=False)

elif MODE in ("cycle", "video"):
    exec(open(os.path.join(HERE, "cycle.py"), encoding="utf-8").read())
