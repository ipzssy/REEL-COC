# Planche des mutations (phase 3, grande livraison) : quelques dragons v4 rendus avec la palette de chaque mutation,
# les MÊMES textures que le jeu (Assets.Mutations, blender/objets_v7/mutations/<Mutation>_{Color,Metalness,Roughness,
# Emissive}.png). Rendu Blender : ni ornements 3D, ni particules, ni lumière de mutation, ni transparence Spectral
# (ajoutés par le jeu) — NE REMPLACE PAS une capture Roblox.
# Usage : blender -b -P comparaison_mutations.py -- <dossier> <Espece ...>
import sys, os
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import bpy
import dragon_especes_v4  # noqa: F401  (applique la surcouche v4)
import dragon_especes as D
import lib_creature as L

MUTATIONS = ["Normal", "Or", "Diamant", "ArcEnCiel", "Radioactif", "Galactique", "Spectral", "Astral"]
MUTS = os.path.join(D.ROOT, "blender", "objets_v7", "mutations")


def appliquer(mat, mut):
    nt = mat.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    tex = next(n for n in nt.nodes if n.type == "TEX_IMAGE")
    if mut == "Normal":
        return
    tex.image = bpy.data.images.load(os.path.join(MUTS, f"{mut}_Color.png"), check_existing=True)
    for suf, entree in (("Metalness", "Metallic"), ("Roughness", "Roughness")):
        f = os.path.join(MUTS, f"{mut}_{suf}.png")
        if os.path.exists(f):
            t = nt.nodes.new("ShaderNodeTexImage")
            t.image = bpy.data.images.load(f, check_existing=True)
            t.image.colorspace_settings.name = "Non-Color"
            t.interpolation = "Closest"
            nt.links.new(t.outputs[0], b.inputs[entree])
    f = os.path.join(MUTS, f"{mut}_Emissive.png")
    if os.path.exists(f):
        t = nt.nodes.new("ShaderNodeTexImage")
        t.image = bpy.data.images.load(f, check_existing=True)
        t.interpolation = "Closest"
        nt.links.new(t.outputs[0], b.inputs["Emission Color"])
        b.inputs["Emission Strength"].default_value = 1.2


def main():
    a = sys.argv[sys.argv.index("--") + 1:]
    out = os.path.abspath(a[0])
    os.makedirs(out, exist_ok=True)
    res = int(os.environ.get("RES", "380"))
    for sid in a[1:]:
        for mut in MUTATIONS:
            scene = L.reset()
            d = D.Dragon(sid)
            arm, corps, neon, tri = d.construire()
            appliquer(corps.data.materials[0], mut)
            D.scene_apercu(scene, [corps, neon], os.path.join(out, f"{sid}_{mut}.png"), res)
            print("[mutation]", sid, mut, flush=True)


if __name__ == "__main__":
    main()
