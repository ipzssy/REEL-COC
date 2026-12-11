# Prépare build/ : données réelles du catalogue, polices Roblox locales, fonds tirés des captures du jeu.
import json, os, glob, shutil
from PIL import Image
ICI = os.path.dirname(os.path.abspath(__file__)); R = os.path.join(ICI, "..", ".."); B = os.path.join(ICI, "build")
os.makedirs(B, exist_ok=True)
lire = lambda n: json.load(open(os.path.join(R, n), encoding="utf-8"))
dd, ll, mm, ee = lire("DRAGON_DATABASE.json"), lire("LIZARD_DATABASE.json"), lire("MUTATIONS.json"), lire("EGG_DATABASE.json")
ELEM = {"Electricite": "Électricité", "Lumiere": "Lumière", "Tenebres": "Ténèbres"}
ARCH = {"Quadrupede": "Quadrupède", "Behemoth": "Béhémoth", "Amphiptere": "Amphiptère"}
BIO = {e["biome"]: e["name"][4:] for e in ee["eggs"] if e["biome"]}
def por(genre, sid, vieux):
    p = f"blender/portraits/{genre}/{sid}.png"
    return "../../" + (p if os.path.exists(os.path.join(R, p)) else f"{vieux}/{sid}.png")
D = dict(raretes=dd["rarities"], mutations=mm["mutations"],
    dragons={d["id"]: dict(n=d["name"], r=d["rarity"], el=ELEM.get(d["element"], d["element"]), arch=ARCH.get(d["archetype"], d["archetype"]), arch0=d["archetype"], prod=d["baseStats"]["baseProduction"], trip=d["baseStats"]["tripSeconds"], speed=d["baseStats"]["speed"], power=d["baseStats"]["power"], biome=BIO.get(d["homeBiome"], d["homeBiome"])) for d in dd["dragons"]},
    lezards={x["id"]: dict(n=x["name"], r=x["rarity"], v=x["moveSpeed"], cap=x["capacity"], prix=x["price"], poids=x["rollWeight"], desc=x["description"]) for x in ll["lizards"]},
    pd={d["id"]: por("dragons", d["id"], "blender/dragons_v3/apercus") for d in dd["dragons"]},
    pl={d["id"]: por("lezards", d["id"], "blender/lezards_v7/apercus") for d in ll["lizards"]},
    ob="../../blender/portraits/objets/", compte={})
for d in dd["dragons"]: D["compte"][d["rarity"]] = D["compte"].get(d["rarity"], 0) + 1
open(os.path.join(B, "donnees.js"), "w", encoding="utf-8").write("const D=" + json.dumps(D, ensure_ascii=False) + ";")
pol = sorted(glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Roblox\Versions\*\content\fonts\FredokaOne-Regular.ttf")))[-1]
for f in ("FredokaOne-Regular.ttf", "BuilderSans-Medium.otf", "BuilderSans-Bold.otf", "BuilderSans-ExtraBold.otf"):
    shutil.copy(os.path.join(os.path.dirname(pol), f), B)
C = os.path.join(R, "REFERENCES", "tests_studio_phase7")
for src, nom, boite in (("monture_phenix.jpg", "fond_hud", None), ("monture_voltrave.jpg", "fond_monture", None), ("monture_voltrave.jpg", "fond_base", None)):
    im = Image.open(os.path.join(C, src)); im.save(os.path.join(B, nom + ".jpg"), quality=92)
os.makedirs(os.path.join(B, "icones"), exist_ok=True)
for f in glob.glob(os.path.join(R, "blender", "icones", "icon_*.png")):  # marges vides retirées
    im = Image.open(f).convert("RGBA"); im = im.crop(im.getchannel("A").point(lambda a: 255 if a > 20 else 0).getbbox())
    c = max(im.size); q = Image.new("RGBA", (c, c)); q.paste(im, ((c - im.width) // 2, (c - im.height) // 2)); q.save(os.path.join(B, "icones", os.path.basename(f)))
