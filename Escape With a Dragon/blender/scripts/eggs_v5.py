# CQ V5 — 8 familles d'œufs de collection (Feu, Glace, Nature, Électricité, Cristal, Lumière, Ténèbres, Cosmique).
# Modèles originaux. Chaque œuf : coquille (profil d'œuf), motifs procéduraux + fines fissures naturelles,
# ornements propres à la famille (silhouette reconnaissable), cuisson Color/Normal/Roughness, export FBX.
# Les 5 tailles validées (petit -> gros) sont une échelle appliquée en jeu (Catalog.Sizes).
#
#   "C:/Program Files/Blender Foundation/Blender 4.5/blender.exe" -b -P blender/scripts/eggs_v5.py
#   variables : FAMILLES=Feu,Glace  (sous-ensemble) · SANS_RENDU=1 · PLANCHE=1 (planche de présentation seule)
import bpy, bmesh, math, os, sys, random
from mathutils import Vector as V, Matrix

sys.path.append(os.path.dirname(__file__))
import lib_creature as L

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "oeufs"))
os.makedirs(ROOT, exist_ok=True)
H = 2.0  # hauteur de la coquille (m) ; ~2 studs après import (échelle décor)


# ---------------------------------------------------------------- coquille
def egg_shell(name, mat, faceted=False):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=48 if not faceted else 14, ring_count=32 if not faceted else 9,
                                         radius=1.0, location=(0, 0, 0))
    o = bpy.context.active_object
    o.name = name
    for v in o.data.vertices:
        x, y, z = v.co
        # profil d'œuf : base large, sommet plus étroit
        k = 1.0 - 0.16 * z
        v.co = V((x * 0.74 * k, y * 0.74 * k, (z + 1.0) * H / 2))
    o.data.materials.append(mat)
    if not faceted:
        for p in o.data.polygons:
            p.use_smooth = True
    return o


def shell_radius(z):
    """rayon de la coquille à la hauteur z (0..H)"""
    t = z / H * 2 - 1  # -1..1
    return math.sqrt(max(0.0, 1 - t * t)) * 0.74 * (1 - 0.16 * t)


def on_shell(theta, z, out=0.0):
    r = shell_radius(z) + out
    return V((math.cos(theta) * r, math.sin(theta) * r, z))


# ---------------------------------------------------------------- matériaux procéduraux
def node(nt, kind, loc=(0, 0), **inputs):
    n = nt.nodes.new(kind)
    n.location = loc
    for k, v in inputs.items():
        n.inputs[k].default_value = v
    return n


def shell_material(name, base, accent, pattern, crack=(0.12, 0.08, 0.06), rough=0.45, scale=3.0):
    """base/accent : couleurs ; pattern : 'lava' 'frost' 'leaf' 'bolt' 'facet' 'rays' 'swirl' 'stars'"""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Roughness"].default_value = rough
    tc = node(nt, "ShaderNodeTexCoord", (-1400, 0))
    coord = tc.outputs["Object"]
    mix_in = None
    if pattern == "lava":
        vor = node(nt, "ShaderNodeTexVoronoi", (-1100, 200))
        vor.feature = "DISTANCE_TO_EDGE"
        vor.inputs["Scale"].default_value = scale
        nt.links.new(coord, vor.inputs["Vector"])
        ramp = node(nt, "ShaderNodeValToRGB", (-850, 200))
        ramp.color_ramp.elements[0].position = 0.0
        ramp.color_ramp.elements[0].color = (*accent, 1)
        ramp.color_ramp.elements[1].position = 0.05
        ramp.color_ramp.elements[1].color = (*base, 1)
        # coulées irrégulières (pas de grille régulière) : coordonnées déformées par un bruit
        warp = node(nt, "ShaderNodeTexNoise", (-1300, 300))
        warp.inputs["Scale"].default_value = 1.6
        mixc = node(nt, "ShaderNodeMix", (-1200, 250))
        mixc.data_type = "VECTOR"
        mixc.inputs["Factor"].default_value = 0.35
        nt.links.new(coord, warp.inputs["Vector"])
        nt.links.new(coord, mixc.inputs[4])
        nt.links.new(warp.outputs["Color"], mixc.inputs[5])
        nt.links.new(mixc.outputs[1], vor.inputs["Vector"])
        nt.links.new(vor.outputs["Distance"], ramp.inputs["Fac"])
        mix_in = ramp.outputs["Color"]
    elif pattern in ("frost", "facet"):
        vor = node(nt, "ShaderNodeTexVoronoi", (-1100, 200))
        vor.inputs["Scale"].default_value = scale
        nt.links.new(coord, vor.inputs["Vector"])
        ramp = node(nt, "ShaderNodeValToRGB", (-850, 200))
        ramp.color_ramp.elements[0].color = (*base, 1)
        ramp.color_ramp.elements[1].color = (*accent, 1)
        nt.links.new(vor.outputs["Distance"], ramp.inputs["Fac"])
        mix_in = ramp.outputs["Color"]
    elif pattern == "leaf":
        wave = node(nt, "ShaderNodeTexWave", (-1100, 200))
        wave.wave_type = "RINGS"
        wave.inputs["Scale"].default_value = scale
        wave.inputs["Distortion"].default_value = 6
        nt.links.new(coord, wave.inputs["Vector"])
        ramp = node(nt, "ShaderNodeValToRGB", (-850, 200))
        ramp.color_ramp.elements[0].color = (*base, 1)
        ramp.color_ramp.elements[1].position = 0.85
        ramp.color_ramp.elements[1].color = (*accent, 1)
        nt.links.new(wave.outputs["Fac"], ramp.inputs["Fac"])
        mix_in = ramp.outputs["Color"]
    elif pattern == "bolt":
        wave = node(nt, "ShaderNodeTexWave", (-1100, 200))
        wave.wave_type = "BANDS"
        wave.bands_direction = "Z"
        wave.wave_profile = "SAW"
        wave.inputs["Scale"].default_value = scale
        wave.inputs["Distortion"].default_value = 9
        wave.inputs["Detail"].default_value = 1
        nt.links.new(coord, wave.inputs["Vector"])
        ramp = node(nt, "ShaderNodeValToRGB", (-850, 200))
        ramp.color_ramp.interpolation = "CONSTANT"
        ramp.color_ramp.elements[0].color = (*base, 1)
        ramp.color_ramp.elements[1].position = 0.9
        ramp.color_ramp.elements[1].color = (*accent, 1)
        nt.links.new(wave.outputs["Fac"], ramp.inputs["Fac"])
        mix_in = ramp.outputs["Color"]
    elif pattern == "rays":
        grad = node(nt, "ShaderNodeTexGradient", (-1100, 200))
        grad.gradient_type = "RADIAL"
        nt.links.new(coord, grad.inputs["Vector"])
        math_n = node(nt, "ShaderNodeMath", (-950, 200))
        math_n.operation = "SINE"
        mul = node(nt, "ShaderNodeMath", (-1030, 200))
        mul.operation = "MULTIPLY"
        mul.inputs[1].default_value = math.pi * 2 * 12
        nt.links.new(grad.outputs["Fac"], mul.inputs[0])
        nt.links.new(mul.outputs[0], math_n.inputs[0])
        ramp = node(nt, "ShaderNodeValToRGB", (-850, 200))
        ramp.color_ramp.elements[0].color = (*base, 1)
        ramp.color_ramp.elements[1].position = 0.75
        ramp.color_ramp.elements[1].color = (*accent, 1)
        nt.links.new(math_n.outputs[0], ramp.inputs["Fac"])
        mix_in = ramp.outputs["Color"]
    elif pattern == "swirl":
        noise = node(nt, "ShaderNodeTexNoise", (-1100, 200))
        noise.inputs["Scale"].default_value = scale
        noise.inputs["Distortion"].default_value = 4
        nt.links.new(coord, noise.inputs["Vector"])
        ramp = node(nt, "ShaderNodeValToRGB", (-850, 200))
        ramp.color_ramp.elements[0].position = 0.45
        ramp.color_ramp.elements[0].color = (*base, 1)
        ramp.color_ramp.elements[1].position = 0.62
        ramp.color_ramp.elements[1].color = (*accent, 1)
        nt.links.new(noise.outputs["Fac"], ramp.inputs["Fac"])
        mix_in = ramp.outputs["Color"]
    elif pattern == "stars":
        noise = node(nt, "ShaderNodeTexNoise", (-1100, 300))
        noise.inputs["Scale"].default_value = 2.2
        noise.inputs["Detail"].default_value = 6
        nt.links.new(coord, noise.inputs["Vector"])
        neb = node(nt, "ShaderNodeValToRGB", (-850, 300))
        neb.color_ramp.elements[0].position = 0.35
        neb.color_ramp.elements[0].color = (*base, 1)
        neb.color_ramp.elements[1].position = 0.75
        neb.color_ramp.elements[1].color = (*accent, 1)
        nt.links.new(noise.outputs["Fac"], neb.inputs["Fac"])
        vor = node(nt, "ShaderNodeTexVoronoi", (-1100, 0))
        vor.inputs["Scale"].default_value = 22
        nt.links.new(coord, vor.inputs["Vector"])
        st = node(nt, "ShaderNodeValToRGB", (-850, 0))
        st.color_ramp.elements[0].position = 0.0
        st.color_ramp.elements[0].color = (1, 1, 1, 1)
        st.color_ramp.elements[1].position = 0.11
        st.color_ramp.elements[1].color = (0, 0, 0, 1)
        nt.links.new(vor.outputs["Distance"], st.inputs["Fac"])
        add = node(nt, "ShaderNodeMix", (-600, 150))
        add.data_type = "RGBA"
        add.blend_type = "ADD"
        add.inputs["Factor"].default_value = 1.0
        nt.links.new(neb.outputs["Color"], add.inputs[6])
        nt.links.new(st.outputs["Color"], add.inputs[7])
        mix_in = add.outputs[2]
    # fissures naturelles : fines lignes sombres (Voronoi « distance au bord » très fin), surtout en haut
    cv = node(nt, "ShaderNodeTexVoronoi", (-1100, -250))
    cv.feature = "DISTANCE_TO_EDGE"
    cv.inputs["Scale"].default_value = 2.4
    cv.inputs["Randomness"].default_value = 1.0
    nt.links.new(coord, cv.inputs["Vector"])
    cr = node(nt, "ShaderNodeValToRGB", (-850, -250))
    cr.color_ramp.elements[0].position = 0.0
    cr.color_ramp.elements[0].color = (1, 1, 1, 1)
    cr.color_ramp.elements[1].position = 0.018
    cr.color_ramp.elements[1].color = (0, 0, 0, 1)
    nt.links.new(cv.outputs["Distance"], cr.inputs["Fac"])
    sep = node(nt, "ShaderNodeSeparateXYZ", (-1100, -450))
    nt.links.new(coord, sep.inputs["Vector"])
    hmask = node(nt, "ShaderNodeMapRange", (-850, -450))
    hmask.inputs["From Min"].default_value = 0.9
    hmask.inputs["From Max"].default_value = 1.9
    hmask.inputs["To Min"].default_value = 0.0
    hmask.inputs["To Max"].default_value = 0.85
    nt.links.new(sep.outputs["Z"], hmask.inputs["Value"])
    cm = node(nt, "ShaderNodeMath", (-600, -300))
    cm.operation = "MULTIPLY"
    nt.links.new(cr.outputs["Color"], cm.inputs[0])
    nt.links.new(hmask.outputs["Result"], cm.inputs[1])
    final = node(nt, "ShaderNodeMix", (-350, 100))
    final.data_type = "RGBA"
    final.inputs[7].default_value = (*crack, 1)
    nt.links.new(cm.outputs[0], final.inputs["Factor"])
    nt.links.new(mix_in, final.inputs[6])
    nt.links.new(final.outputs[2], bsdf.inputs["Base Color"])
    # relief : fissures légèrement creusées
    bump = node(nt, "ShaderNodeBump", (-300, -300))
    bump.inputs["Strength"].default_value = 0.35
    bump.invert = True
    nt.links.new(cm.outputs[0], bump.inputs["Height"])
    nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    return m


# ---------------------------------------------------------------- ornements
def spike(name, base_pt, direction, length, radius, mat, seg=8, curve=0.0):
    """corne/épine : cône (légèrement courbé vers le haut si curve>0)"""
    tip = base_pt + direction.normalized() * length + V((0, 0, curve))
    return L.cone(name, base_pt, tip, radius, mat, seg)


def shard(name, base_pt, direction, length, radius, mat):
    o = L.cone(name, base_pt, base_pt + direction.normalized() * length, radius, mat, 6)
    return o


def leaf(name, theta, z, mat, length=0.9, width=0.42):
    bm = bmesh.new()
    n = 8
    pts = []
    for i in range(n + 1):
        t = i / n
        w = math.sin(math.pi * t) * width
        pts.append((t, w))
    verts_l, verts_r, verts_c = [], [], []
    for t, w in pts:
        verts_c.append(bm.verts.new((0, t * length, 0.06 * math.sin(math.pi * t))))
        verts_l.append(bm.verts.new((-w / 2, t * length, 0)))
        verts_r.append(bm.verts.new((w / 2, t * length, 0)))
    for i in range(n):
        bm.faces.new((verts_l[i], verts_l[i + 1], verts_c[i + 1], verts_c[i]))
        bm.faces.new((verts_c[i], verts_c[i + 1], verts_r[i + 1], verts_r[i]))
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    o = L.link(bpy.data.objects.new(name, me))
    o.data.materials.append(mat)
    sol = o.modifiers.new("ep", "SOLIDIFY")
    sol.thickness = 0.03
    # posée contre la coquille, pointe vers le haut, inclinée vers l'extérieur
    p = on_shell(theta, z, 0.02)
    # feuille dressée contre la coquille, face vers l'extérieur, pointe légèrement écartée
    o.matrix_world = Matrix.Translation(p) @ Matrix.Rotation(theta + math.pi / 2, 4, "Z") @ Matrix.Rotation(
        math.radians(128), 4, "X")
    L.apply_all(o)
    return o


def torus(name, major, minor, mat, loc=(0, 0, H / 2), rot=(0, 0, 0), seg=48):
    bpy.ops.mesh.primitive_torus_add(major_radius=major, minor_radius=minor, major_segments=seg, minor_segments=10,
                                     location=loc, rotation=rot)
    o = bpy.context.active_object
    o.name = name
    o.data.materials.append(mat)
    for p in o.data.polygons:
        p.use_smooth = True
    L.bake_transform(o)
    return o


def band(name, z, mat, thick=0.07, height=0.09):
    r = shell_radius(z) + 0.015
    return torus(name, r, thick, mat, loc=(0, 0, z), rot=(0, 0, 0))


# ---------------------------------------------------------------- familles
FAMILIES = {
    # nom : (base, accent, motif, fissures, rugosité, échelle motif)
    "Feu": ((0.30, 0.05, 0.03), (1.0, 0.45, 0.05), "lava", (0.05, 0.02, 0.01), 0.55, 2.6),
    "Glace": ((0.40, 0.72, 1.0), (0.88, 0.97, 1.0), "frost", (0.25, 0.42, 0.62), 0.18, 5.0),
    "Nature": ((0.20, 0.52, 0.18), (0.62, 0.86, 0.30), "leaf", (0.10, 0.22, 0.06), 0.5, 3.0),
    "Electricite": ((0.12, 0.14, 0.42), (1.0, 0.88, 0.15), "bolt", (0.04, 0.04, 0.12), 0.35, 2.2),
    "Cristal": ((0.62, 0.30, 0.90), (1.0, 0.62, 0.95), "facet", (0.30, 0.12, 0.42), 0.12, 3.5),
    "Lumiere": ((1.0, 0.93, 0.70), (1.0, 0.75, 0.25), "rays", (0.55, 0.40, 0.18), 0.3, 1.0),
    "Tenebres": ((0.07, 0.04, 0.12), (0.45, 0.15, 0.70), "swirl", (0.03, 0.0, 0.06), 0.4, 2.8),
    "Cosmique": ((0.04, 0.05, 0.20), (0.55, 0.25, 0.85), "stars", (0.02, 0.02, 0.08), 0.3, 1.0),
}


def build(fam):
    base, accent, pattern, crack, rough, scale = FAMILIES[fam]
    shell_mat = shell_material(f"Coquille_{fam}", base, accent, pattern, crack, rough, scale)
    parts = [egg_shell(f"Oeuf_{fam}", shell_mat, faceted=(fam == "Cristal"))]
    rnd = random.Random(hash(fam) & 0xffff)
    if fam == "Feu":
        horn = L.principled("Obsidienne", (0.08, 0.05, 0.05), rough=0.35)
        tipm = L.principled("Braise", (1.0, 0.5, 0.1), rough=0.4)
        for i in range(5):
            th = i / 5 * math.pi * 2 + 0.3
            p = on_shell(th, H * 0.72, -0.03)
            out = V((math.cos(th), math.sin(th), 0.9))
            parts.append(spike(f"Corne{i}", p, out, 0.42, 0.11, horn, curve=0.12))
        for i in range(7):  # petites écailles de braise à la base
            th = i / 7 * math.pi * 2
            p = on_shell(th, H * 0.18, -0.02)
            parts.append(spike(f"Ecaille{i}", p, V((math.cos(th), math.sin(th), -0.3)), 0.18, 0.08, tipm))
    elif fam == "Glace":
        ice = L.principled("Glace", (0.55, 0.85, 1.0), rough=0.1)
        for i in range(8):
            th = i / 8 * math.pi * 2 + rnd.uniform(-0.2, 0.2)
            p = on_shell(th, H * rnd.uniform(0.06, 0.16), -0.05)
            d = V((math.cos(th), math.sin(th), rnd.uniform(0.9, 1.6)))
            parts.append(shard(f"Eclat{i}", p, d, rnd.uniform(0.7, 1.15), rnd.uniform(0.15, 0.22), ice))
        for i in range(3):
            th = rnd.uniform(0, math.pi * 2)
            p = on_shell(th, H * 0.8, -0.03)
            parts.append(shard(f"Givre{i}", p, V((math.cos(th), math.sin(th), 1.4)), 0.25, 0.06, ice))
    elif fam == "Nature":
        lm = L.principled("Feuille", (0.18, 0.55, 0.12), rough=0.6)
        lm2 = L.principled("FeuilleClaire", (0.42, 0.72, 0.18), rough=0.6)
        for i in range(5):
            th = i / 5 * math.pi * 2 + 0.2
            parts.append(leaf(f"Feuille{i}", th, H * 0.05, lm if i % 2 == 0 else lm2, 1.1, 0.62))
        vine = L.principled("Liane", (0.36, 0.24, 0.10), rough=0.7)
        parts.append(band("Liane", H * 0.55, vine, 0.04))
        flower = L.principled("Fleur", (1.0, 0.55, 0.75), rough=0.5)
        heart = L.principled("CoeurFleur", (1.0, 0.85, 0.3), rough=0.5)
        fp = on_shell(0.8, H * 0.55, 0.05)
        parts.append(L.uv_sphere("Fleur", fp, (0.12, 0.12, 0.05), flower, 12, 8))
        parts.append(L.uv_sphere("CoeurFleur", fp + V((0, 0, 0.03)), (0.05, 0.05, 0.04), heart, 10, 6))
    elif fam == "Electricite":
        metal = L.principled("Cuivre", (0.85, 0.55, 0.25), rough=0.3)
        bolt = L.principled("Eclair", (1.0, 0.9, 0.2), rough=0.4)
        parts.append(band("Anneau1", H * 0.32, metal, 0.05))
        parts.append(band("Anneau2", H * 0.68, metal, 0.045))
        for i in range(4):  # pointes conductrices au sommet
            th = i / 4 * math.pi * 2 + 0.4
            p = on_shell(th, H * 0.86, -0.02)
            parts.append(spike(f"Pointe{i}", p, V((math.cos(th) * 0.5, math.sin(th) * 0.5, 1)), 0.3, 0.05, bolt))
    elif fam == "Cristal":
        cm = L.principled("Amethyste", (0.75, 0.40, 1.0), rough=0.08)
        cm2 = L.principled("Rose", (1.0, 0.60, 0.90), rough=0.08)
        for i in range(9):
            th = rnd.uniform(-0.9, 0.9) + (0 if i < 6 else math.pi)
            z = H * rnd.uniform(0.12, 0.45)
            p = on_shell(th, z, -0.06)
            d = V((math.cos(th), math.sin(th), rnd.uniform(0.4, 1.4)))
            parts.append(shard(f"Cristal{i}", p, d, rnd.uniform(0.35, 0.75), rnd.uniform(0.09, 0.17),
                               cm if i % 3 else cm2))
    elif fam == "Lumiere":
        gold = L.principled("Or", (1.0, 0.78, 0.30), rough=0.25)
        parts.append(band("Ceinture", H * 0.45, gold, 0.06))
        for i in range(10):  # couronne de rayons
            th = i / 10 * math.pi * 2
            p = on_shell(th, H * 0.88, -0.02)
            parts.append(spike(f"Rayon{i}", p, V((math.cos(th) * 0.8, math.sin(th) * 0.8, 1)),
                               0.32 if i % 2 == 0 else 0.2, 0.05, gold))
        parts.append(L.uv_sphere("Joyau", on_shell(0.0, H * 0.45, 0.07), (0.09, 0.09, 0.11),
                                 L.principled("Ambre", (1.0, 0.55, 0.15), rough=0.1), 12, 8))
    elif fam == "Tenebres":
        thorn = L.principled("Epine", (0.55, 0.22, 0.85), rough=0.35)
        for i in range(4):  # rangées d'épines le long de 4 méridiens
            th = i / 4 * math.pi * 2 + 0.6
            for j, z in enumerate((0.3, 0.5, 0.7)):
                p = on_shell(th, H * z, -0.02)
                parts.append(spike(f"Epine{i}_{j}", p, V((math.cos(th), math.sin(th), 0.6)), 0.38 - j * 0.06,
                                   0.08, thorn))
        eye = L.principled("OeilViolet", (0.6, 0.2, 0.95), rough=0.2)
        parts.append(L.uv_sphere("Gemme", on_shell(math.pi * 1.25, H * 0.52, 0.04), (0.09, 0.09, 0.12), eye, 12, 8))
    elif fam == "Cosmique":
        ring = L.principled("Anneau", (0.65, 0.55, 1.0), rough=0.2)
        parts.append(torus("AnneauPlanete", 0.98, 0.045, ring, loc=(0, 0, H * 0.48),
                           rot=(math.radians(22), math.radians(-10), 0)))
        star = L.principled("Etoile", (1.0, 0.95, 0.7), rough=0.3)
        for i in range(5):  # petites lunes en orbite fixe
            a = i / 5 * math.pi * 2
            p = V((math.cos(a) * 0.98, math.sin(a) * 0.98, H * 0.48))
            p = Matrix.Rotation(math.radians(22), 3, "X") @ (p - V((0, 0, H * 0.48))) + V((0, 0, H * 0.48))
            parts.append(L.uv_sphere(f"Lune{i}", p, (0.07, 0.07, 0.07), star, 10, 6))
    for o in parts:
        L.apply_all(o)
    egg = L.join(parts, f"Oeuf_{fam}")
    return egg


def export(fam, egg):
    out = os.path.join(ROOT, fam)
    os.makedirs(out, exist_ok=True)
    # métal / verre : la passe couleur sortirait noire -> couleur de base seule
    for mat in egg.data.materials:
        b = next((n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
        if b:
            b.inputs["Metallic"].default_value = 0.0
            b.inputs["Transmission Weight"].default_value = 0.0
    for uv in list(egg.data.uv_layers):
        egg.data.uv_layers.remove(uv)
    tex = L.bake_textures(egg, out, f"Oeuf_{fam}", size=1024)
    L.export_fbx(os.path.join(out, f"Oeuf_{fam}.fbx"), [egg], actions=False)
    print(f"[oeuf {fam}] triangles={L.tri_count(egg)} textures={list(tex)}")


wanted = os.environ.get("FAMILLES")
fams = wanted.split(",") if wanted else list(FAMILIES)
L.reset()
scene = bpy.context.scene
built = {}
for i, fam in enumerate(fams):
    egg = build(fam)
    if os.environ.get("PLANCHE") != "1":
        export(fam, egg)
    built[fam] = egg

if os.environ.get("SANS_RENDU") == "1":
    sys.exit(0)
# planche de présentation : les 8 familles alignées
for i, fam in enumerate(fams):
    o = built[fam]
    o.location = V(((i % 4) * 2.6 - 3.9, (i // 4) * 3.2, 0))
L.studio(scene)
scene.cycles.samples = 48
L.ground_disc(L.principled("Sol", (0.32, 0.30, 0.38), rough=0.9), 14)
L.camera(scene, (0.0, -11.5, 5.2), (0.0, 1.6, 1.1), 40)
L.render(scene, os.path.join(ROOT, "planche_oeufs.png"), (1600, 900))
print("[oeufs] planche rendue")
