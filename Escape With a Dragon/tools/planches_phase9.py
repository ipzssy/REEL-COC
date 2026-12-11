# Planches annotées des maquettes de la phase 9 (carte et Ultimate Admin Control).
# Usage : python tools/planches_phase9.py  ->  REFERENCES/maquettes_phase9/planches/*.jpg
import os, glob
from PIL import Image, ImageDraw, ImageFont, ImageFilter

R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
M = os.path.join(R, "REFERENCES", "maquettes_phase9")
C, A, OUT = os.path.join(M, "carte"), os.path.join(M, "admin"), os.path.join(M, "planches")
os.makedirs(OUT, exist_ok=True)
FB = os.path.join(R, "tools", "maquettes", "build")
fT = lambda s: ImageFont.truetype(os.path.join(FB, "FredokaOne-Regular.ttf"), s)
fB = lambda s: ImageFont.truetype(os.path.join(FB, "BuilderSans-Bold.otf"), s)
BG, GOLD, WHITE, GREY = (12, 16, 34), (255, 214, 106), (240, 244, 255), (150, 165, 200)
BIOMES = ["Prairie enchantée", "Forêt ancestrale", "Désert oublié", "Marais mystérieux", "Royaume glacé", "Terres volcaniques",
          "Vallée électrique", "Grottes de cristal", "Royaume céleste", "Terres corrompues", "Royaume du néant", "Dimension primordiale"]
GARDIENS = ["Seigneur des Saisons", "Roi des Ronces", "Sphinx draconique", "Hydre des tourbières", "Cryodrake souverain", "Infernus",
            "Fulgurion", "Géode impériale", "Solaris", "Corrupteur", "Voidling ancien", "Omega Draconis"]

def img(p, w=None, h=None):
    if not os.path.exists(p):
        im = Image.new("RGB", (w or 800, h or 450), (40, 40, 60))
        ImageDraw.Draw(im).text((20, 20), "manquant : " + os.path.basename(p), fill=(255, 120, 120), font=fB(22))
        return im
    im = Image.open(p).convert("RGB")
    if os.path.basename(p) in ("carte.png", "carte_noel.png"):  # ciel vide retiré
        im = im.crop((int(im.width * 0.26), int(im.height * 0.12), im.width, int(im.height * 0.97)))
        if w and h:
            r = w / h
            cw = min(im.width, int(im.height * r)); ch = int(cw / r)
            x0 = im.width - cw; y0 = (im.height - ch) // 2
            im = im.crop((x0, y0, x0 + cw, y0 + ch))
    if w and h:
        im = im.resize((w, h), Image.LANCZOS)
    elif w:
        im = im.resize((w, round(im.height * w / im.width)), Image.LANCZOS)
    return im

def planche(nom, titre, sous, cellules, cols, cw, ch, legende_h=46, marge=26):
    rows = (len(cellules) + cols - 1) // cols
    W = marge + cols * (cw + marge)
    Hh = 150 + rows * (ch + legende_h + marge) + 40
    P = Image.new("RGB", (W, Hh), BG)
    d = ImageDraw.Draw(P)
    d.text((marge, 26), titre, fill=GOLD, font=fT(46))
    d.text((marge, 88), sous, fill=GREY, font=fB(22))
    for k, (path, lab) in enumerate(cellules):
        x = marge + (k % cols) * (cw + marge)
        y = 150 + (k // cols) * (ch + legende_h + marge)
        im = path if isinstance(path, Image.Image) else img(path, cw, ch)
        im = im.resize((cw, ch), Image.LANCZOS) if im.size != (cw, ch) else im
        P.paste(im, (x, y))
        d.rectangle((x - 1, y - 1, x + cw, y + ch), outline=(60, 76, 120), width=2)
        d.text((x, y + ch + 10), lab, fill=WHITE, font=fB(24))
    d.text((marge, Hh - 34), "MAQUETTES PHASE 9 · RENDUS BLENDER ORIGINAUX · RIEN N'EST INTÉGRÉ AU JEU · DONNÉES FICTIVES", fill=(110, 120, 150), font=fB(18))
    P.save(os.path.join(OUT, nom + ".jpg"), quality=90)
    print("planche", nom, P.size)

c = lambda n: os.path.join(C, n)
# 1. carte vue du ciel (biomes nommés) + perspective
ciel = img(c("carte_ciel.png")).rotate(-90, expand=True)
k = 2400 / ciel.width
ciel = ciel.resize((2400, round(ciel.height * k)), Image.LANCZOS)
car = img(c("carte.png"), 2400)
W, Hh = 2460, 220 + ciel.height + 130 + car.height + 60
P = Image.new("RGB", (W, Hh), BG)
d = ImageDraw.Draw(P)
d.text((30, 26), "Carte complète : village, 4 bases et 12 biomes consécutifs", fill=GOLD, font=fT(50))
d.text((30, 94), "Vue du ciel (orthographique) : de gauche à droite, village puis biomes 1 à 12 collés bout à bout, sans portail indépendant.", fill=GREY, font=fB(24))
y0 = 190
P.paste(ciel, (30, y0))
# repères : village = y Blender -360..200, biomes de 260 ; carte totale -1900..1900 en y caméra (échelle 3800) -> largeur
span, y_min = 3800, 1480 - 1900
X = lambda yb: 30 + (yb - y_min) / span * 2400
d.text((X(-160) - 40, y0 + ciel.height + 12), "VILLAGE", fill=WHITE, font=fB(22))
for i in range(12):
    a, b = 200 + 260 * i, 200 + 260 * (i + 1)
    d.line((X(a), y0 + ciel.height + 6, X(a), y0 + ciel.height + 70), fill=(90, 110, 160), width=2)
    d.text((X(a) + 8, y0 + ciel.height + 12), f"{i + 1}", fill=GOLD, font=fT(30))
    d.text((X(a) + 8, y0 + ciel.height + 48), BIOMES[i], fill=WHITE, font=fB(15))
P.paste(car, (30, y0 + ciel.height + 110))
d.text((30, Hh - 44), "Perspective : la carte se lit comme un parcours linéaire du village (premier plan) jusqu'à la Dimension primordiale.", fill=GREY, font=fB(22))
P.save(os.path.join(OUT, "01_carte_complete.jpg"), quality=90)
print("planche 01")
# 2-3. biomes
for part, rng in ((2, range(0, 6)), (3, range(6, 12))):
    planche(f"0{part}_biomes_{rng[0] + 1}_a_{rng[-1] + 1}", f"Les biomes {rng[0] + 1} à {rng[-1] + 1}",
            "Chemin central de 70 studs, 3 nids alternés, repaire du gardien creusé dans la falaise, porte nommée à l'entrée du biome suivant.",
            [(c(f"biome{i + 1:02d}.png"), f"{i + 1}. {BIOMES[i]}") for i in rng], 3, 780, 439)
# 4. transitions
planche("04_transitions", "Transitions entre les biomes", "Fondu du relief, des couleurs et de la végétation sur 60 studs ; porte lumineuse nommée à chaque frontière.",
        [(c(f"transition{i:02d}_{i + 1:02d}.png"), f"{i} → {i + 1}  {BIOMES[i - 1]} → {BIOMES[i]}") for i in range(1, 12)], 4, 600, 338)
# 5. village
planche("05_village", "Village central", "Place et fontaine au dragon d'or, classements de performance (aucun classement de dépenses), routes vers les 4 bases et l'entrée sauvage, piste d'entraînement, zones d'événements.",
        [(c("village.png"), "Vue d'ensemble (bases aux stades Rebirth 0, 3, 7 et 11 pour comparaison)")], 1, 1600, 900)
# 6. bases
planche("06_bases", "Les quatre bases", "Perchoirs (21), entonnoir et vortex, collecteur, 4 incubateurs, 3 stations Roll, panneau d'améliorations, stand de vente, lézards porteurs.",
        [(c("bases.png"), "Les 4 bases autour de la place")] + [(c(f"base{k}.png"), f"Base {k}") for k in range(1, 5)][:3], 2, 780, 439)
planche("06b_bases_detail", "Les quatre bases (détail)", "Même plan pour les 4 bases ; couleur d'accent propre à chaque base ; le vortex dépend seulement du stade de Rebirth.",
        [(c(f"base{k}.png"), f"Base {k}") for k in range(1, 5)], 2, 780, 439)
# 7. rebirth
TI = {0: "Rebirth 0 : pierre et bois", 3: "Rebirth 3 : muret, bannières", 7: "Rebirth 7 : cristaux, cercle runique", 11: "Rebirth 11 : marbre, or, couronne céleste"}
planche("07_evolution_rebirth", "Évolution d'une base selon le Rebirth", "Le décor évolue par paliers ; le vortex suit les stades de VortexStages (identique pour tous les joueurs d'un même stade, jamais vendu).",
        [(c(f"rebirth_R{r:02d}.png"), TI[r]) for r in (0, 3, 7, 11)], 2, 780, 439)
# 8. nids et repaires
planche("08_nids_repaires", "Nids et repaires des gardiens", "3 nids par biome (œufs à la couleur de l'élément) ; repaire creusé dans la falaise, trésor, lueur, gardien endormi devant.",
        [(c("nids01.png"), "Nid de la Prairie enchantée")] + [(c(f"repaire{i:02d}.png"), f"Repaire {i} : {GARDIENS[i - 1]} (modèle provisoire)") for i in (2, 4, 6, 8, 10, 12)], 3, 700, 394)
# 9. entraînement et explorateurs
planche("09_entrainement_explorateurs", "Station d'entraînement de vitesse et lézards explorateurs",
        "Piste ovale à anneaux, chronomètre, dragon monté avec cavalier ; les explorateurs courent derrière le joueur dans les biomes (traînée lumineuse).",
        [(c("entrainement.png"), "Entraînement de vitesse avec le dragon"), (c("explorateurs.png"), "Lézards explorateurs (Forêt ancestrale)")], 2, 780, 439)
# 10. événements
planche("10_evenements", "Zones réservées aux événements", "Place des événements (scène, compte à rebours) et site d'atterrissage ; Chute Céleste : étoile filante, œuf, onde au sol.",
        [(c("evenements.png"), "Place des événements et site de la Chute Céleste (village)"), (c("chute_celeste.png"), "Chute Céleste dans un biome (Désert oublié)")], 2, 780, 439)
# 11. Noël
planche("11_noel", "Version Noël", "Village enneigé, grand sapin, cadeaux, bonshommes de neige, guirlandes ; les biomes gardent leur identité ; vortex inchangés.",
        [(c("village_noel.png"), "Village en Noël"), (c("carte_noel.png"), "Carte en Noël"), (c("rebirth_R03_noel.png"), "Base (Rebirth 3) en Noël"),
         (c("biome01_noel.png"), "Prairie enchantée en Noël"), (c("biome06_noel.png"), "Terres volcaniques en Noël"), (c("biome09_noel.png"), "Royaume céleste en Noël")], 3, 700, 394)
planche("12_normal_et_noel", "Carte normale et carte de Noël", "Même géométrie, mêmes chemins et collisions : seul le décor change (règle de SEASON_SYSTEM).",
        [(c("village.png"), "Normal"), (c("village_noel.png"), "Noël"), (c("carte.png"), "Normal"), (c("carte_noel.png"), "Noël")], 2, 780, 439)
# 13-14. Admin
pcs = sorted(glob.glob(os.path.join(A, "*_PC.jpg")))
tel = sorted(glob.glob(os.path.join(A, "*_Telephone.jpg")))
nom = lambda p: os.path.basename(p).split("_", 1)[1].rsplit("_", 1)[0].capitalize()
planche("13_admin_pc", "Ultimate Admin Control : PC", f"{len(pcs)} écrans : navigation latérale, palette de commandes (Ctrl K), confirmations, journal ; données fictives.",
        [(p, nom(p)) for p in pcs], 4, 560, 315)
planche("14_admin_telephone", "Ultimate Admin Control : téléphone", "Barre d'icônes, boutons d'au moins 34 px, actions essentielles accessibles d'un pouce ; même contrôle serveur.",
        [(p, nom(p)) for p in tel], 3, 700, 324)
