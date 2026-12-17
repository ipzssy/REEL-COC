"""Génère DRAGON_DATABASE.json, LIZARD_DATABASE.json, EGG_DATABASE.json et MUTATIONS.json.

Source de vérité unique des catalogues : modifier ce script puis relancer
    python3 tools/generate_databases.py
Toutes les valeurs numériques sont PROVISOIRES (voir ECONOMY.md).
Déterministe : même script = mêmes fichiers (graine fixe).
"""
import json, random, pathlib, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
rng = random.Random(20261209)

# Identité visuelle réelle des modèles (phase 7) : blender/scripts/dragon_identites.py
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent / "blender" / "scripts"))
import dragon_identites as IDENT  # noqa: E402
import lezard_identites as LIDENT  # noqa: E402

TRAITS = {
    "horns": {"aucune": "Aucune", "courbes": "Courbes", "droites": "Droites", "couronne": "Couronne", "ramure": "Bois de cerf",
              "belier": "Bélier", "lame": "Lame frontale", "multiples": "Multiples", "antennes": "Antennes", "croissant": "Croissant",
              "oreilles": "Oreilles"},
    "wings": {None: "Aucune", "aucune": "Aucune", "membrane": "Membrane", "dechiquetee": "Déchiquetées", "plumes": "Plumes",
              "energie": "Énergie", "cristal": "Cristal", "papillon": "Papillon", "feuilles": "Feuilles", "nageoires": "Nageoires",
              "lames": "Lames", "raie_ronde": "Voilure ronde", "raie_pointue": "Voilure pointue", "raie_voile": "Voilure en voile",
              "raie_cristal": "Voilure de cristal", "raie_papillon": "Voilure de papillon"},
    "tail": {"pointe": "Pointe", "massue": "Massue", "eventail": "Éventail", "flamme": "Flamme", "lame": "Lame", "double": "Double",
             "plumet": "Plumet", "cristal": "Cristal", "feuille": "Feuille", "faux": "Faux", "boucle": "Dard recourbé"},
    "scales": {"lisse": "Lisses", "plaques": "Plaques", "epines": "Épines dorsales", "cristaux": "Cristaux",
               "champignons": "Champignons", "rochers": "Rochers", "givre": "Givre", "feuilles": "Feuillage", "voile": "Voile dorsale",
               "flammes": "Flammes", "engrenages": "Engrenages", "arbre": "Arbre", "carapace": "Carapace", "fleurs": "Fleurs",
               "bulles": "Bulles"},
}


def silhouette(sid):
    e = IDENT.ESPECES[sid]
    return {k: TRAITS[k][e.get(src)] for k, src in (("horns", "cornes"), ("wings", "ailes"), ("tail", "queue"), ("scales", "dos"))}


RARITIES = [
    # id, nom, multiplicateur de production, couleur
    ("Commun", 1, "#B8C2CC"), ("PeuCommun", 2.5, "#5BD15B"), ("Rare", 6, "#3FA9F5"),
    ("Epique", 15, "#A45CF2"), ("Legendaire", 40, "#FFB627"), ("Mythique", 100, "#FF4D6D"),
    ("Divin", 260, "#FFF3A3"), ("Cosmique", 700, "#4B3BFF"), ("Celeste", 1800, "#7FF3FF"),
    ("Transcendant", 5000, "#FF7BF2"), ("Secret", 14000, "#1A1A1A"), ("Primordial", 40000, "#FF2A00"),
]
RARITY_LABEL = {"Commun": "Commun", "PeuCommun": "Peu commun", "Rare": "Rare", "Epique": "Épique",
                "Legendaire": "Légendaire", "Mythique": "Mythique", "Divin": "Divin", "Cosmique": "Cosmique",
                "Celeste": "Céleste", "Transcendant": "Transcendant", "Secret": "Secret", "Primordial": "Primordial"}

BIOMES = [
    ("Prairie", "Prairie enchantée", ["Nature", "Vent"]),
    ("Foret", "Forêt ancestrale", ["Nature", "Terre"]),
    ("Desert", "Désert oublié", ["Terre", "Feu"]),
    ("Marais", "Marais mystérieux", ["Poison", "Eau"]),
    ("Glace", "Royaume glacé", ["Glace", "Eau"]),
    ("Volcan", "Terres volcaniques", ["Feu", "Terre"]),
    ("Electrique", "Vallée électrique", ["Foudre", "Metal"]),
    ("Cristal", "Grottes de cristal", ["Cristal", "Lumiere"]),
    ("Celeste", "Royaume céleste", ["Lumiere", "Vent"]),
    ("Corrompu", "Terres corrompues", ["Tenebres", "Poison"]),
    ("Neant", "Royaume du néant", ["Neant", "Tenebres"]),
    ("Primordial", "Dimension primordiale", ["Cosmos", "Neant"]),
]

# Plans de corps = rigs réutilisables. Chaque espèce combine un rig + des modules
# (cornes, ailes, queue, écailles) : silhouettes réellement différentes, pas de simple recoloration.
ARCHETYPES = {
    "Draconet": "petit dragon trapu à grosse tête, 4 pattes, petites ailes",
    "Wyverne": "2 pattes, ailes servant de bras, long cou",
    "Quadrupede": "dragon classique 4 pattes + 2 ailes",
    "Serpentin": "corps de serpent long (type Lung), vole sans ailes",
    "Amphiptere": "serpent ailé sans pattes",
    "Behemoth": "massif, cuirassé, petites ailes puissantes",
    "Raie": "corps aplati type raie manta, planeur",
    "Hydre": "plusieurs têtes sur cou séparés",
    "Plume": "dragon à plumes (phénix/coatl)",
    "Cristallin": "corps facetté géométrique, ailes en lames",
    "Spectral": "squelette/ectoplasme semi-transparent",
    "Astral": "corps de nébuleuse, constellations, ailes d'énergie",
}
HORNS = ["Aucune", "Courbes", "Droites", "Couronne", "Bois de cerf", "Spirale", "Lame frontale", "Multiples"]
WINGS = ["Membrane", "Déchiquetées", "Plumes", "Énergie", "Cristal", "Papillon", "Doubles paires", "Aucune"]
TAILS = ["Pointe", "Massue", "Éventail", "Flamme", "Lame", "Double", "Plumet", "Spirale"]
SCALES = ["Lisses", "Plaques", "Épines dorsales", "Rayures", "Taches lumineuses", "Fourrure", "Écorce", "Givre"]

ELEMENT_ORB = {"Feu": "Feu", "Glace": "Glace", "Foudre": "Electricite", "Nature": "Nature", "Eau": "Eau",
               "Terre": "Terre", "Vent": "Vent", "Lumiere": "Lumiere", "Tenebres": "Tenebres", "Cristal": "Cristal",
               "Cosmos": "Cosmos", "Neant": "Neant", "Poison": "Poison", "Metal": "Metal"}

STARTER_DRAGON = "Brindeflamme"  # = GameConfig.StarterDragon (dragon de départ, montable)

# (nom, élément, archétype) — 93 espèces
DRAGONS = {
 "Commun": [("Brindeflamme","Feu","Draconet"),("Pousse-Écaille","Nature","Draconet"),("Galopin des Brises","Vent","Wyverne"),
   ("Mottard","Terre","Behemoth"),("Clapotin","Eau","Serpentin"),("Frimousse Givrée","Glace","Draconet"),("Bourdrake","Nature","Amphiptere"),
   ("Cendrillon","Feu","Wyverne"),("Galet-Dos","Terre","Quadrupede"),("Trèfle-Aile","Nature","Plume"),("Ventelot","Vent","Raie"),
   ("Mousseron","Nature","Behemoth"),("Rocaille","Terre","Draconet"),("Pétillant","Foudre","Draconet"),("Bulleron","Eau","Raie")],
 "PeuCommun": [("Sylvecroc","Nature","Quadrupede"),("Dunerôdeur","Terre","Wyverne"),("Vasebrume","Poison","Serpentin"),
   ("Grêlon","Glace","Wyverne"),("Braisillon","Feu","Quadrupede"),("Étincelle-Fouet","Foudre","Amphiptere"),("Ronceflamme","Nature","Hydre"),
   ("Scarabrûle","Feu","Behemoth"),("Nénuphar Royal","Eau","Plume"),("Siffle-Tempête","Vent","Serpentin"),("Ferrailleur","Metal","Draconet"),
   ("Lucioline","Lumiere","Raie")],
 "Rare": [("Chêne-Ancien","Nature","Behemoth"),("Mirage Doré","Terre","Serpentin"),("Croc-Venin","Poison","Wyverne"),
   ("Banquise","Glace","Behemoth"),("Magmaroc","Feu","Behemoth"),("Voltrave","Foudre","Quadrupede"),("Quartzelle","Cristal","Cristallin"),
   ("Nuée Blanche","Vent","Plume"),("Marécageon","Poison","Hydre"),("Sabre-Sable","Terre","Cristallin"),("Aurore Polaire","Glace","Raie"),
   ("Forgeron","Metal","Quadrupede")],
 "Epique": [("Gardien Sylvestre","Nature","Plume"),("Pharaon Écarlate","Feu","Serpentin"),("Hydre des Tourbières","Poison","Hydre"),
   ("Blizzardion","Glace","Wyverne"),("Pyroclaste","Feu","Hydre"),("Tonnerrebec","Foudre","Plume"),("Prisme Vivant","Cristal","Cristallin"),
   ("Séraphin des Nues","Lumiere","Amphiptere"),("Ombre-Griffe","Tenebres","Wyverne"),("Abysséa","Eau","Serpentin")],
 "Legendaire": [("Roi des Ronces","Nature","Hydre"),("Sphinx Draconique","Terre","Quadrupede"),("Reine des Brumes","Poison","Raie"),
   ("Cryodrake Souverain","Glace","Quadrupede"),("Infernus","Feu","Wyverne"),("Fulgurion","Foudre","Serpentin"),("Géode Impériale","Cristal","Behemoth"),
   ("Solaris","Lumiere","Plume"),("Corrupteur","Tenebres","Hydre"),("Titan de Fer","Metal","Behemoth")],
 "Mythique": [("Yggdrake","Nature","Serpentin"),("Phénix Draconique","Feu","Plume"),("Léviathan Gelé","Glace","Serpentin"),
   ("Arc-Tonnerre","Foudre","Cristallin"),("Kaléidra","Cristal","Raie"),("Archange Écaillé","Lumiere","Wyverne"),
   ("Nécrodrake","Tenebres","Spectral"),("Voidling Ancien","Neant","Spectral")],
 "Divin": [("Ascendrake","Lumiere","Quadrupede"),("Seigneur des Saisons","Nature","Plume"),("Tempestas","Foudre","Hydre"),
   ("Cœur de Glacier","Glace","Cristallin"),("Ardent Éternel","Feu","Behemoth"),("Faucheur Pâle","Tenebres","Spectral")],
 "Cosmique": [("Nébulor","Cosmos","Astral"),("Pulsar","Cosmos","Raie"),("Comète Rugissante","Cosmos","Amphiptere"),
   ("Trou Noir","Neant","Behemoth"),("Orion Draconis","Cosmos","Quadrupede"),("Supernova","Feu","Astral")],
 "Celeste": [("Zénith","Lumiere","Astral"),("Halo Éternel","Lumiere","Serpentin"),("Gardien des Étoiles","Cosmos","Wyverne"),
   ("Aurélion","Lumiere","Plume"),("Constellation Vivante","Cosmos","Astral")],
 "Transcendant": [("Éclipse Absolue","Neant","Astral"),("Chronodrake","Cosmos","Serpentin"),("Omniscient","Cristal","Hydre"),
   ("Spectre Infini","Neant","Spectral")],
 "Secret": [("???-Glitch","Neant","Cristallin"),("Dragon Oublié","Tenebres","Spectral"),("L'Origine Fêlée","Cosmos","Behemoth")],
 "Primordial": [("Alpha Draconis","Cosmos","Astral"),("Omega Draconis","Neant","Hydre")],
}

LIZARD_ARCH = ["Gecko", "Cameleon", "Iguane", "Varan", "Basilic", "Moloch", "Collerette", "Scinque", "Heloderme", "Uromastyx", "Anolis", "Salamandre"]
LIZARDS = {
 "Commun": ["Lézardeau","Pattes-Vertes","Gecko Bavard","Scinquet","Rayé des Sables","Anolis Rose","Petit Varan","Tache-Dos","Moussu","Caillouteux","Grimpeur","Basilic Junior"],
 "PeuCommun": ["Caméléon Rieur","Iguane Bougon","Collerette Orange","Gecko Nocturne","Coureur des Dunes","Moloch Piquant","Scinque Bleu","Varan Rôdeur","Salamandre Tachetée","Anolis Rubis"],
 "Rare": ["Basilic Véloce","Héloderme Perlé","Uromastyx Doré","Caméléon Arc","Varan des Rives","Gecko Lunaire","Moloch Cuivré","Collerette Royale","Iguane de Jade"],
 "Epique": ["Salamandre Ardente","Caméléon Spectral","Varan Cuirassé","Gecko Cristal","Basilic Tonnerre","Héloderme Venimeux","Iguane Glaciaire","Scinque Comète"],
 "Legendaire": ["Roi Varan","Moloch d'Obsidienne","Caméléon Prisme","Basilic Solaire","Gecko des Abysses","Collerette Impériale","Iguane Titan"],
 "Mythique": ["Salamandre du Phénix","Caméléon du Néant","Varan Antique","Gecko Galactique","Basilic Astral"],
 "Divin": ["Lézard Doré Sacré","Uromastyx Divin","Gecko Séraphin","Caméléon Oracle"],
 "Cosmique": ["Varan Nébuleuse","Gecko Quasar"],
 "Celeste": ["Basilic Céleste"],
 "Transcendant": ["Caméléon Infini"],
 "Secret": ["Lézard ???"],
}

SIZES = [  # id, nom, fréquence %, multiplicateur de puissance, poids (kg), facteur d'incubation (0=petit,1=gros)
    ("Petit", "Petit", 40, 1.0, 2, 0.0), ("Moyen", "Moyen", 30, 1.15, 4, 0.25), ("DemiGrand", "Demi-grand", 17, 1.3, 7, 0.5),
    ("Grand", "Grand", 9, 1.5, 11, 0.75), ("Gros", "Gros", 4, 1.8, 16, 1.0),
]
# Incubation (secondes) [petit, gros] — tableau du cahier des charges, provisoire.
INCUBATION = {"Commun": (15, 300), "PeuCommun": (30, 600), "Rare": (120, 1200), "Epique": (1200, 3600),
              "Legendaire": (2700, 7200), "Mythique": (3600, 14400), "Divin": (7200, 21600), "Cosmique": (10800, 28800),
              "Celeste": (14400, 36000), "Transcendant": (18000, 43200), "Secret": (21600, 57600), "Primordial": (28800, 72000)}

MUTATIONS = [  # id, nom, multiplicateur de production, chance naturelle (%), effets, vitesse de vol ×, puissance +
    # (phase 7 : chaque mutation change aussi les statistiques — vitesse et puissance PROVISOIRES)
    ("Normal", "Normal", 1.0, None, "Aucun effet", 1.0, 0),
    ("Or", "Or", 1.5, 6.0, "Écailles métal doré, reflets spéculaires, étincelles dorées", 1.05, 5),
    ("Diamant", "Diamant", 2.0, 2.5, "Écailles translucides cyan, réfraction, éclats scintillants", 1.10, 10),
    ("ArcEnCiel", "Arc-en-ciel", 3.0, 1.0, "Teinte animée cyclique HSV, traînée arc-en-ciel en vol", 1.15, 15),
    ("Radioactif", "Radioactif", 4.0, 0.4, "Vert néon émissif, particules de bulles toxiques, pulsation lumineuse", 1.20, 20),
    ("Galactique", "Galactique", 6.0, 0.15, "Texture d'espace étoilé défilante, poussière d'étoiles", 1.25, 30),
    ("Spectral", "Spectral", 8.0, 0.06, "Semi-transparent, ondulation fantôme, échos de silhouette", 1.30, 40),
    ("Astral", "Astral", 12.0, 0.02, "Aura céleste, anneaux orbitaux, constellations sur le corps", 1.40, 50),
]


def slug(s):
    import unicodedata, re
    s = unicodedata.normalize("NFKD", s).encode("ascii", "ignore").decode()
    return re.sub(r"[^A-Za-z0-9]+", "", s.title())


def biome_range(r_index):
    """Biomes (index 0-based) où une rareté peut apparaître : centre ~ r_index, largeur 4."""
    return [b for b in range(12) if b - 3 <= r_index <= b + 2 or (r_index == 0 and b < 4)]


def build_dragons():
    out = []
    for ri, (rid, mult, color) in enumerate(RARITIES):
        for i, (name, elem, arch) in enumerate(DRAGONS[rid]):
            allowed = biome_range(ri)
            # biome préférant l'élément, sinon répartition cyclique
            pref = [b for b in allowed if elem in BIOMES[b][2]]
            biome = (pref or allowed)[i % len(pref or allowed)]
            base_speed = {"Draconet": 14, "Wyverne": 18, "Quadrupede": 16, "Serpentin": 20, "Amphiptere": 19, "Behemoth": 11,
                          "Raie": 21, "Hydre": 13, "Plume": 20, "Cristallin": 17, "Spectral": 19, "Astral": 22}[arch]
            base_str = {"Behemoth": 9, "Hydre": 8, "Quadrupede": 7, "Wyverne": 6, "Cristallin": 6}.get(arch, 5)
            out.append({
                "id": slug(name) or f"Dragon{ri}{i}", "name": name, "rarity": rid, "element": elem,
                "orbType": ELEMENT_ORB[elem], "homeBiome": BIOMES[biome][0], "archetype": arch,
                "silhouette": {"horns": HORNS[rng.randrange(len(HORNS))],
                               "wings": "Aucune" if arch in ("Serpentin", "Hydre") and rng.random() < .5 else (WINGS[rng.randrange(len(WINGS) - 1)] if arch not in ("Plume",) else "Plumes"),
                               "tail": TAILS[rng.randrange(len(TAILS))], "scales": SCALES[rng.randrange(len(SCALES))]},
                "baseStats": {"power": round((10 + ri * 12) * rng.uniform(0.9, 1.1)), "speed": base_speed,
                              "strength": base_str + ri, "baseProduction": round(5 * rng.uniform(0.9, 1.15), 2),
                              "tripSeconds": round(9 - min(4, ri * 0.3), 1)},
                "baseSize": round(rng.uniform(0.9, 1.1) * (1 + ri * 0.06), 2),
                "baseWeightKg": round(rng.uniform(40, 80) * (1 + ri * 0.15)),
                # V253 suite : le dragon de départ se monte dès les premières minutes (harnais d'apprenti gratuit,
                # Config/Sensations.Monture.Depart) ; ses statistiques de débutant ne changent pas.
                "saddleCompatible": (arch not in ("Draconet", "Spectral") and ri >= 2) or name == STARTER_DRAGON,
                "canFly": True,
                "model": f"Dragon_{arch}", "status": "PROVISOIRE",
            })
    for d in out:  # les tirages ci-dessus restent : ils fixent les statistiques déjà équilibrées
        d["silhouette"] = silhouette(d["id"])
        d["neonColor"] = IDENT.neon(d["id"])
        d["description"] = IDENT.ESPECES[d["id"]]["desc"]
    assert len(out) == 93, len(out)
    assert len({d["id"] for d in out}) == 93
    return out


def build_lizards():
    out = []
    lri = {r[0]: i for i, r in enumerate(RARITIES)}
    for rid, names in LIZARDS.items():
        ri = lri[rid]
        for i, name in enumerate(names):
            sid = slug(name) or f"Lezard{ri}{i}"
            ident = LIDENT.ESPECES[sid]  # morphologie, taille et description du modèle 3D
            arch = ident["morpho"]
            assert arch in LIZARD_ARCH, arch
            out.append({
                "id": sid, "name": name, "rarity": rid, "archetype": arch,
                "moveSpeed": round(10 + ri * 2.2 + rng.uniform(-0.5, 0.5), 1),  # studs/s
                "capacity": 1 + ri // 2 + (1 if rng.random() < .3 else 0),  # orbes par trajet
                "price": round(250 * (4.2 ** ri)),
                "rollWeight": round(1000 / (3.1 ** ri), 4),
                "size": ident["taille"], "neonColor": "#" + ident["pal"][7].lstrip("#"), "description": ident["desc"],
                "model": f"Lizard_{arch}", "status": "PROVISOIRE",
            })
    assert len(out) == 60, len(out)
    assert len({l["id"] for l in out}) == 60
    return out


def build_eggs(dragons):
    eggs = []
    for bi, (bid, bname, elems) in enumerate(BIOMES):
        weights = {}
        for ri, (rid, _, _) in enumerate(RARITIES):
            if bi in biome_range(ri) and any(d["rarity"] == rid for d in dragons):
                # poids décroissant avec l'écart au biome
                weights[rid] = round(100 / (3.2 ** max(0, ri - max(0, bi - 2))), 4)
        eggs.append({"id": f"Oeuf{bid}", "name": f"Œuf {bname}", "biome": bid, "biomeIndex": bi + 1,
                     "rarityWeights": weights, "spawnsPerDay": 6 + bi // 2,
                     "notifyFromRarity": "Legendaire", "status": "PROVISOIRE"})
    for sid, name, mut in (("OeufOr", "Œuf d'Or", "Or"), ("OeufDiamant", "Œuf de Diamant", "Diamant"), ("OeufArcEnCiel", "Œuf Arc-en-ciel", "ArcEnCiel")):
        eggs.append({"id": sid, "name": name, "biome": None, "event": "PluieOeufs", "forcedMutation": mut,
                     "rarityWeights": {"Commun": 50, "PeuCommun": 30, "Rare": 14, "Epique": 5, "Legendaire": 1},
                     "status": "PROVISOIRE"})
    return {
        "sizes": [{"id": a, "name": b, "spawnPercent": c, "powerMult": d, "weightKg": e, "incubationT": f} for a, b, c, d, e, f in SIZES],
        "incubationSeconds": {k: {"small": v[0], "big": v[1]} for k, v in INCUBATION.items()},
        "incubationInterpolation": "géométrique : small * (big/small)^t, t = incubationT de la taille",
        "nightIncubationSpeed": 2.0,
        "eggs": eggs,
    }


def main():
    dragons = build_dragons()
    meta = {"rarities": [{"id": r[0], "name": RARITY_LABEL[r[0]], "productionMult": r[1], "color": r[2], "order": i + 1}
                         for i, r in enumerate(RARITIES)],
            "biomes": [{"id": b[0], "name": b[1], "index": i + 1, "elements": b[2]} for i, b in enumerate(BIOMES)],
            "archetypes": ARCHETYPES}
    files = {
        "DRAGON_DATABASE.json": {"_comment": "Généré par tools/generate_databases.py — valeurs PROVISOIRES", **meta, "dragons": dragons},
        "LIZARD_DATABASE.json": {"_comment": "Généré par tools/generate_databases.py — valeurs PROVISOIRES",
                                 "archetypes": LIZARD_ARCH, "lizards": build_lizards()},
        "EGG_DATABASE.json": {"_comment": "Généré par tools/generate_databases.py — valeurs PROVISOIRES", **build_eggs(dragons)},
        "MUTATIONS.json": {"_comment": "Généré par tools/generate_databases.py — valeurs PROVISOIRES",
                           "mutations": [{"id": a, "name": b, "mult": c, "naturalChancePercent": d, "visual": e, "speedMult": f,
                                          "powerBonus": g} for a, b, c, d, e, f, g in MUTATIONS],
                           "fusionRecipes": [
                               {"inputs": ["Or", "Or"], "result": "Diamant", "sameSpecies": True, "successPercent": 100},
                               {"inputs": ["Diamant", "Diamant"], "result": "ArcEnCiel", "sameSpecies": True, "successPercent": 100},
                               {"inputs": ["ArcEnCiel", "ArcEnCiel"], "result": "Radioactif", "sameSpecies": True, "successPercent": 100},
                               {"inputs": ["Radioactif", "Radioactif"], "result": "Galactique", "sameSpecies": True, "successPercent": 100},
                               {"inputs": ["Galactique", "Galactique"], "result": "Spectral", "sameSpecies": True, "successPercent": 100},
                               {"inputs": ["Spectral", "Spectral"], "result": "Astral", "sameSpecies": True, "successPercent": 100},
                               {"inputs": ["Normal", "Normal"], "result": "Or", "sameSpecies": True, "successPercent": 100,
                                "note": "Fusion déterministe : pas de hasard, le résultat est affiché avant confirmation"},
                           ],
                           "mutationItems": [{"id": f"Fiole{m[0]}", "name": f"Fiole {m[1]}", "applies": m[0],
                                             "note": "Garantit la mutation : sur un dragon (immédiat) ou un œuf (à l'éclosion)"}
                                            for m in MUTATIONS[1:]]},
    }
    for fname, data in files.items():
        (ROOT / fname).write_text(json.dumps(data, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
        print("écrit", fname)


if __name__ == "__main__":
    main()
