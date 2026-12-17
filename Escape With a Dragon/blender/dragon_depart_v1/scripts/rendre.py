# Rendus de contrôle EEVEE (JPEG qualité 90) de Brindeflamme « Braise malicieuse » v1.
# Usage : blender -b ../Brindeflamme_BraiseMalicieuse.blend -P rendre.py -- <mode> <dossier_rendus>
#   mode : apercu | vues | cycle | video
# Échelle : 1 unité Blender = 1 stud. Le dragon est mis à 12,15 studs (9 studs × DragonScale 1,35, taille Moyen),
# comme en jeu ; personnage Roblox de 5 studs ; ancien Brindeflamme v4 reconstruit à la même taille.
import sys, os, math, json
import bpy
from mathutils import Vector as V, Quaternion, Euler

HERE = os.path.dirname(os.path.abspath(__file__))
PROJET = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, os.path.join(PROJET, "blender", "scripts"))
argv = sys.argv[sys.argv.index("--") + 1:]
MODE, OUT = argv[0], os.path.abspath(argv[1])
os.makedirs(OUT, exist_ok=True)
LONG_JEU = 9 * 1.35
scene = bpy.context.scene
arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
corps = bpy.data.objects["Brindeflamme"]
neon = bpy.data.objects["Brindeflamme_Neon"]
vs = [v.co for v in corps.data.vertices]
LONG = max(max(v[i] for v in vs) - min(v[i] for v in vs) for i in range(3))
ECH = LONG_JEU / LONG
arm.scale = (ECH,) * 3
BAS = min(v.z for v in vs) * ECH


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


def boite(nom, c, taille, m):
    bpy.ops.mesh.primitive_cube_add(size=1, location=c)
    o = bpy.context.active_object
    o.name = nom
    o.scale = taille
    o.data.materials.append(m)
    return o


def personnage(x, y):
    """Personnage Roblox R6 simplifié : 5 studs de haut (jambes 2, torse 2, tête 1)."""
    peau, haut, bas = mat("Peau", (0.96, 0.8, 0.25)), mat("Haut", (0.05, 0.3, 0.75)), mat("Bas", (0.12, 0.45, 0.15))
    for sx in (-0.5, 0.5):
        boite("Jambe", (x + sx, y, 1.0), (1, 1, 2), bas)
        boite("Bras", (x + sx * 3, y, 3.0), (1, 1, 2), peau)
    boite("Torse", (x, y, 3.0), (2, 1, 2), haut)
    bpy.ops.mesh.primitive_cylinder_add(radius=0.6, depth=1.0, location=(x, y, 4.5))
    t = bpy.context.active_object
    t.data.materials.append(peau)
    bpy.ops.object.shade_smooth()


def ancien(x, y):
    """Brindeflamme v4 actuel (dragon_especes_v4.py), reconstruit sans rien modifier, à la même taille de jeu."""
    import dragon_especes_v4 as V4
    D = V4.D
    dd = D.Dragon("Brindeflamme")
    a, c, n, tri = dd.construire()
    v2 = [p.co for p in c.data.vertices]
    lg = max(max(p[i] for p in v2) - min(p[i] for p in v2) for i in range(3))
    e = LONG_JEU / lg
    a.scale = (e,) * 3
    a.location = (x, y, -min(p.z for p in v2) * e)
    return a


def monde(sol=True):
    try:
        scene.render.engine = "BLENDER_EEVEE_NEXT"
    except TypeError:
        scene.render.engine = "BLENDER_EEVEE"
    scene.view_settings.view_transform = "AgX" if "AgX" in [i.identifier for i in bpy.types.ColorManagedViewSettings.bl_rna.properties["view_transform"].enum_items] else "Standard"
    scene.view_settings.look = "None"
    try:
        scene.eevee.taa_render_samples = 32
        scene.eevee.use_shadows = True
    except Exception:
        pass
    w = bpy.data.worlds.new("Ciel")
    scene.world = w
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value = (0.55, 0.68, 0.85, 1)
    bg.inputs[1].default_value = 0.9
    s = bpy.data.lights.new("Soleil", "SUN")
    s.energy = 3.2
    s.angle = math.radians(8)
    so = link(bpy.data.objects.new("Soleil", s))
    so.rotation_euler = (math.radians(48), math.radians(8), math.radians(-35))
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


def action(nom):
    arm.animation_data_create()
    a = bpy.data.actions[nom]
    arm.animation_data.action = a
    if getattr(a, "slots", None) and len(a.slots):
        arm.animation_data.action_slot = a.slots[0]


if MODE == "apercu":
    monde()
    if os.environ.get("ACTION"):
        action(os.environ["ACTION"])
        scene.frame_set(int(os.environ.get("IMAGE", "0")))
    else:
        arm.animation_data.action = None
        for pb in arm.pose.bones:
            pb.rotation_quaternion = (1, 0, 0, 0)
            pb.location = (0, 0, 0)
    for nom, ang, h in (("apercu_34", -40, 0.35), ("apercu_face", 0, 0.12), ("apercu_profil", -90, 0.1)):
        a = math.radians(ang)
        cible = V((0, 0, 3.6))
        d = V((math.sin(a), -math.cos(a), h)).normalized()
        camera(cible + d * 19, cible, 50)
        rendu(os.path.join(OUT, nom + ".jpg"), (720, 600))

elif MODE == "vues":
    # planche : face / profil / 3/4 / dessus, avec personnage de 5 studs et ancien Brindeflamme
    monde()
    action("Repos")
    scene.frame_set(0)
    avant = set(bpy.data.objects)
    personnage(-9.5, 0)
    perso = [o for o in bpy.data.objects if o not in avant]
    vieux = ancien(11.5, 0)
    vieux.animation_data_create()
    vieux.animation_data.action = None
    cible = V((1.0, 0, 3.4))
    for nom, ang, h, dist, lens in (("vue_face", 0, 0.1, 52, 50), ("vue_profil", -90, 0.06, 52, 50),
                                    ("vue_34", -38, 0.32, 54, 50), ("vue_dessus", -20, 3.5, 50, 50)):
        a = math.radians(ang)
        d = V((math.sin(a), -math.cos(a), h)).normalized()
        if nom == "vue_profil":
            # de profil, les trois sont alignés le long du regard : on les place l'un derrière l'autre en Y
            for o in perso:
                o.location.x += 9.5
                o.location.y -= 11
            vieux.location.x -= 11.5
            vieux.location.y += 17
            cible = V((0, 5.5, 3.4))
            d = V((math.sin(a), -math.cos(a), h)).normalized()
            camera(cible + d * 58, cible, 50)
        else:
            camera(cible + d * dist, cible, lens)
        rendu(os.path.join(OUT, nom + ".jpg"), (1280, 640))
        if nom == "vue_profil":
            for o in perso:
                o.location.x -= 9.5
                o.location.y += 11
            vieux.location.x += 11.5
            vieux.location.y -= 17
            cible = V((1.0, 0, 3.4))
    # gros plans du nouveau modèle seul (même éclairage)
    for o in list(bpy.data.objects):
        if o.name.startswith(("Jambe", "Bras", "Torse", "Cylinder")) or (o.type in ("ARMATURE", "MESH") and o != arm and o.parent is not None and o.parent != arm) or o == vieux:
            o.hide_render = True
    for o in vieux.children:
        o.hide_render = True
    for nom, ang, h, dist, cz in (("gros_tete", -35, 0.25, 10, 6.2), ("ailes_ouvertes", -150, 0.6, 26, 4.5),
                                  ("gros_profil_vol", -75, 0.15, 24, 4.5)):
        if nom == "ailes_ouvertes":
            action("Presentation_famille")
            scene.frame_set(40)
        if nom == "gros_profil_vol":
            action("Vol")
            scene.frame_set(2)
        a = math.radians(ang)
        cib = V((0, -3.2 if nom == "gros_tete" else 0, cz))
        d = V((math.sin(a), -math.cos(a), h)).normalized()
        camera(cib + d * dist, cib, 50)
        rendu(os.path.join(OUT, nom + ".jpg"), (800, 640))

elif MODE in ("cycle", "video"):
    exec(open(os.path.join(HERE, "cycle.py"), encoding="utf-8").read())
