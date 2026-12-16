# -*- coding: utf-8 -*-
"""Données communes de la préparation « Bases et monde » (PROPOSITIONS PROVISOIRES, rien n'est intégré au jeu).

Deux catégories, toujours séparées :
- MESURÉ : recopié du code actuel (Layout.luau, GameConfig.luau, WorldBuilder.luau, blender/scripts/monde9/biomes9.py)
  le 2026-12-16. Ne pas modifier ici sans modifier la source.
- PROPOSÉ : nouvelles positions, pièces, thèmes et secrets, à valider.
"""

# ---------------------------------------------------------------- MESURÉ : plan d'une base (repère local) ----
# X droite, Y haut, -Z = devant (vers la place centrale). Source : src/ReplicatedStorage/Shared/Config/Layout.luau
BASE_SIZE = (110, 110)          # Layout.BaseSize (X, Z)
GATE_HALF = 22                  # Layout.GateHalf : ouverture avant ±22
FENCE_HALF = 54                 # WorldBuilder : half = BaseSize.X / 2 - 1
LOCAL = {
    "Vortex": (0, 78, 26),
    "Funnel": (0, 14, 18),
    "FunnelOutlet": (0, 3, 6),
    "Collector": (0, 1, -10),
    "SellZone": (0, 1, -44),
    "UpgradePanel": (-30, 0, -42),
    "Spawn": (0, 3, -36),
    "Showcase": (30, 0, -38),
}
FUSION = (-44.5, 0.3, -27)      # Layout.fusionCFrame (échelle 0,85)
MAX_SLOTS = 21                  # GameConfig.Base.MaxProductionSlots (validé)
MAX_INCUBATORS = 3              # GameConfig.Eggs.MaxIncubators (PROVISOIRE)
MAX_ROLL = 5                    # GameConfig.Roll.MaxRollSlots (validé, ajustable)
BASES_WORLD = [(-170, 60), (170, 60), (-170, 180), (170, 180)]  # Layout.Bases (origines)


def slot_local(i):
    """Layout.slotLocal : 3 rangées de 7 en arc ; le haut du pilier actuel est à y = p.Y."""
    row, col = (i - 1) // 7, (i - 1) % 7
    return ((col - 3) * 12.5, 2 + row * 3, 30 + row * 12 - abs(col - 3) * 2)


def incubator_local(i):
    return (-42, 1, 12 - (i - 1) * 11)


def roll_local(i):
    return (42, 1, 12 - (i - 1) * 11)


# ---------------------------------------------------------------- MESURÉ : zone sauvage --------------------
WILD_ENTRANCE_Z = -200
BIOME_LEN = 260
BIOME_WIDTH = 200               # murs latéraux à |x| = 100
PATH_HALF = 35                  # Layout.PathWidth = 70
FREE_CORRIDOR = 36              # maquettes V2 : |x| < 36 laissé libre (aucun décor)
NEST_CLEARING = 30              # WorldBuilder (CQ V5) : clairière de 30 studs autour de chaque nid
EMB_R = 52                      # biomes9.EMB_R : clairière de la structure emblématique


def biome_center_z(i):
    return WILD_ENTRANCE_Z - BIOME_LEN * (i - 0.5)


def nests(i):
    """Layout.nestLocal, en coordonnées locales au biome (x, zl) ; zl > 0 = côté village."""
    out = []
    for n in (1, 2, 3):
        side = 1 if n % 2 == 0 else -1
        out.append((side * 62, (n - 2) * 70))
    return out


def emblem(i):
    """biomes9.emblem_spot converti en Roblox : x = 122, zl = +75 (biomes 1-11) ; biome 12 : centre."""
    return (0.0, 0.0) if i == 12 else (122.0, 75.0)


def lair(i):
    """monde9.py : repaire du gardien côté +x pour les biomes impairs, -x pour les pairs, à zl = -75."""
    return (112.0 if i % 2 else -112.0, -75.0)


# biomes9.FALLS : (côté, dy Blender, largeur) ; Roblox zl = -dy
FALLS = {1: [(-1, -12, 16), (1, 30, 9)], 2: [(-1, 18, 14), (1, 40, 10)], 4: [(1, 95, 9)],
         5: [(-1, 18, 14), (-1, -82, 10)], 6: [(-1, 28, 10)], 8: [(1, 90, 8)], 10: [(-1, -22, 9)],
         12: [(-1, -40, 10), (1, -105, 10)]}


def falls(i):
    return [(s * 106, -dy, w) for s, dy, w in FALLS.get(i, [])]


# Cascades du village (biomes9.VFALLS) converties : ("x", côté, z Roblox, largeur) / ("y", x, z Roblox, largeur)
VILLAGE_FALLS = [(-305, -70, 16), (305, 10, 14), (120, 275, 14), (-130, 275, 12)]

BIOMES = [
    # nom, couleur du sol, couleur des falaises, vitesse du gardien (WORLD_DESIGN.md)
    ("Prairie enchantée", (120, 196, 96), (120, 150, 110), 14.0),
    ("Forêt ancestrale", (62, 128, 70), (92, 104, 84), 15.6),
    ("Désert oublié", (226, 190, 120), (196, 150, 98), 17.2),
    ("Marais mystérieux", (82, 112, 84), (70, 82, 72), 18.8),
    ("Royaume glacé", (214, 236, 248), (150, 182, 210), 20.4),
    ("Terres volcaniques", (82, 62, 60), (60, 44, 44), 22.0),
    ("Vallée électrique", (110, 120, 150), (80, 86, 120), 23.6),
    ("Grottes de cristal", (120, 96, 160), (84, 66, 124), 25.2),
    ("Royaume céleste", (236, 232, 214), (196, 210, 236), 26.8),
    ("Terres corrompues", (88, 70, 96), (62, 46, 72), 28.4),
    ("Royaume du néant", (46, 36, 70), (30, 22, 48), 30.0),
    ("Dimension primordiale", (40, 34, 80), (26, 20, 60), 31.6),
]

# ---------------------------------------------------------------- PROPOSÉ : secrets des biomes -------------
# x, zl : centre de l'alcôve secrète (repère local du biome, zl > 0 = côté village).
# entree : point d'ouverture dans le mur latéral (|x| = 100) ; sortie : point de retour (zl_sortie <= zl_entree :
# jamais de gain vers le village). parcours : points de passage (pour la carte et la vérification).
SECRETS = [
    dict(b=1, nom="L'Arbre creux aux pétales", type="Passage caché + élément interactif", x=-132, zl=-28, r=20,
         entree=(-100, -22), sortie=(-100, -22), parcours=[(-100, -22), (-116, -26), (-132, -28)],
         indice="Des pétales s'échappent d'une fente du tronc d'un cerisier géant collé à la falaise.",
         defi="Dans la clairière cachée, toucher 5 pierres fleuries dans l'ordre d'éclosion des boutons.",
         recompense="Écaille de mémoire n° 1 · ornement de base « Guirlande de pétales »"),
    dict(b=2, nom="La Vigie des Anciens Bois", type="Chemin secondaire (canopée) + ruine", x=-124, zl=20, r=22,
         entree=(-100, 52), sortie=(-100, 40), parcours=[(-100, 52), (-118, 56), (-128, 36), (-124, 10), (-112, 4),
                                                         (-104, 22), (-100, 40)],
         indice="Racines en escalier qui montent le long de la falaise, lanternes de mousse accrochées.",
         defi="Passerelles de branches jusqu'à une vigie en ruine ; retour par un toboggan de racines.",
         recompense="Écaille n° 2 · page du grimoire « Les premiers dragonniers »"),
    dict(b=3, nom="Le Tombeau ensablé", type="Passage caché + ruine", x=-130, zl=4, r=20,
         entree=(-100, 8), sortie=(-100, 8), parcours=[(-100, 8), (-116, 6), (-130, 4)],
         indice="Le sable s'écoule en spirale vers une dalle en forme d'œil au pied de la falaise.",
         defi="Tourner 3 statues de dragons-chacals vers le soleil : l'escalier de la crypte apparaît.",
         recompense="Écaille n° 3 · ornement « Urnes des sables »"),
    dict(b=4, nom="Le Sanctuaire englouti", type="Chemin secondaire (nénuphars) + ruine", x=128, zl=-22, r=22,
         entree=(100, -4), sortie=(100, -4), parcours=[(100, -4), (112, -10), (122, -2), (132, -14), (128, -22)],
         indice="Des nénuphars géants s'illuminent un à un quand on s'en approche.",
         defi="Sauter de nénuphar en nénuphar (champignons rebondissants) jusqu'à un autel à demi immergé.",
         recompense="Écaille n° 4 · ornement « Lanternes des marais »"),
    dict(b=5, nom="La Grotte derrière la cascade gelée", type="Passage caché", x=-132, zl=-18, r=20,
         entree=(-100, -18), sortie=(-100, -18), parcours=[(-100, -18), (-114, -18), (-132, -18)],
         indice="Une fissure bleutée et un souffle de neige derrière le rideau de glace de la cascade.",
         defi="Traverser le rideau gelé ; un dragon ancien pris dans la glace raconte une partie de la légende.",
         recompense="Écaille n° 5 · fresque « Le Dragon de givre » (Index)"),
    dict(b=6, nom="La Forge des anciens", type="Élément interactif + ruine", x=130, zl=-26, r=22,
         entree=(100, -12), sortie=(100, -12), parcours=[(100, -12), (114, -16), (122, -30), (130, -26)],
         indice="Un marteau géant fiché dans la roche, des étincelles qui jaillissent par intervalles.",
         defi="Abaisser un levier : un pont d'obsidienne descend au-dessus d'une rigole de lave (dans l'alcôve).",
         recompense="Écaille n° 6 · ornement « Enclume draconique »"),
    dict(b=7, nom="Le Pylône endormi", type="Élément interactif + passage en boucle", x=-128, zl=8, r=20,
         entree=(-100, 18), sortie=(-100, 0), parcours=[(-100, 18), (-118, 22), (-134, 10), (-124, -4), (-100, 0)],
         indice="Un arc électrique interrompu entre deux cristaux, un troisième cristal tourné de travers.",
         defi="Tourner 3 cristaux pour refermer le circuit : la porte de maintenance s'ouvre (tunnel en boucle).",
         recompense="Écaille n° 7 · ornement « Cristaux-tempête »"),
    dict(b=8, nom="La Salle des échos", type="Élément interactif (mélodie) + passage caché", x=128, zl=-30, r=20,
         entree=(100, -20), sortie=(100, -20), parcours=[(100, -20), (114, -24), (128, -30)],
         indice="Quatre cristaux sonnent tout seuls une petite mélodie à l'approche de la paroi.",
         defi="Rejouer la mélodie de 4 notes en touchant les cristaux : une géode s'ouvre.",
         recompense="Écaille n° 8 · ornement « Géode chantante »"),
    dict(b=9, nom="L'Escalier de nuages", type="Chemin secondaire (plateformes)", x=-136, zl=22, r=24,
         entree=(-100, 30), sortie=(-100, 26), parcours=[(-100, 30), (-112, 40), (-126, 34), (-138, 24), (-130, 10),
                                                         (-112, 16), (-100, 26)],
         indice="Des nuages plus denses que les autres, toujours légèrement visibles, dorés au soleil.",
         defi="Monter de nuage en nuage jusqu'à un petit temple ; redescente lente « en plume ».",
         recompense="Écaille n° 9 · ornement « Plumes d'or »"),
    dict(b=10, nom="Le Sanctuaire purifié", type="Élément interactif + ruine", x=128, zl=-28, r=22,
         entree=(100, -14), sortie=(100, -14), parcours=[(100, -14), (114, -18), (128, -28)],
         indice="Trois braseros éteints autour d'une brume violette qui cache une ruine.",
         defi="Allumer les 3 braseros (toucher les flammèches de lumière) : la brume se dissipe.",
         recompense="Écaille n° 10 · ornement « Brasero de purification »"),
    dict(b=11, nom="La Faille inversée", type="Passage caché", x=-130, zl=0, r=20,
         entree=(-100, 4), sortie=(-100, 4), parcours=[(-100, 4), (-116, 2), (-130, 0)],
         indice="Une faille dont les débris flottent « vers le bas » au lieu de tomber.",
         defi="Entrer dans une salle au décor à l'envers (gravité du joueur inchangée).",
         recompense="Écaille n° 11 · ornement « Fragment du néant »"),
    dict(b=12, nom="L'Atlas des étoiles", type="Élément interactif (constellation) + ruine", x=128, zl=-34, r=22,
         entree=(100, -22), sortie=(100, -22), parcours=[(100, -22), (114, -26), (128, -34)],
         indice="Des étoiles posées au sol dessinent une constellation incomplète.",
         defi="Déplacer 3 étoiles pour compléter la constellation : l'observatoire s'ouvre.",
         recompense="Écaille n° 12 · ornement « Sphère armillaire »"),
]

# Grotte du Dragon oublié (village) : coordonnées Roblox du monde (PROPOSÉ, à caler sur le village refait)
GROTTE = dict(
    entree=(-292, -70),           # derrière la cascade ouest du village (VFALLS : x -305, z -70, largeur 16)
    tunnel=[(-292, -70), (-318, -74), (-340, -88), (-352, -112)],
    sanctuaire=(-360, -124),
    fragments=[("Dent de pierre n° 1", (0, -112), "sous l'arche du pont du ruisseau, côté berge"),
               ("Dent de pierre n° 2", (-250, 150), "dans le creux d'un vieux cerisier, bord ouest"),
               ("Dent de pierre n° 3", (120, 262), "au pied de la cascade nord, derrière l'écume")],
)

# ---------------------------------------------------------------- PROPOSÉ : thèmes de base -----------------
# couleurs : pierre, toit, bois/métal, accent, lumière ; « orn » = famille d'ornements dessinée sur la planche
THEMES = [
    dict(id="VillageMedieval", nom="Bourg des Dragonniers", sous="Village médiéval (thème par défaut)",
         pierre=(203, 184, 154), toit=(154, 59, 46), bois=(122, 85, 50), accent=(232, 184, 74), lum=(255, 196, 107),
         ciel=(150, 200, 240), orn="bannieres",
         materiaux="Pierre taillée beige, colombages, tuiles brun-rouge, ferronnerie dorée",
         obtention="Offert dès le départ"),
    dict(id="ForetEnchantee", nom="Sylve ancienne", sous="Forêt enchantée",
         pierre=(143, 162, 122), toit=(63, 143, 74), bois=(107, 74, 43), accent=(95, 224, 192), lum=(184, 255, 138),
         ciel=(150, 210, 190), orn="foret",
         materiaux="Pierre moussue, bois vivant, toits de feuilles, racines enlaçant les tours",
         obtention="Écailles 1 et 2 (Prairie, Forêt)"),
    dict(id="Glace", nom="Bastion de givre", sous="Glace",
         pierre=(207, 230, 245), toit=(124, 196, 240), bois=(184, 199, 214), accent=(158, 243, 255), lum=(207, 246, 255),
         ciel=(178, 214, 240), orn="glace",
         materiaux="Pierre bleu pâle, glace translucide, argent, neige sur les créneaux",
         obtention="Écaille 5 + 1re évasion réussie au biome 5"),
    dict(id="ForteresseInfernale", nom="Forteresse infernale", sous="Feu",
         pierre=(70, 56, 60), toit=(42, 34, 38), bois=(168, 88, 42), accent=(255, 106, 31), lum=(255, 138, 61),
         ciel=(120, 70, 70), orn="feu",
         materiaux="Basalte, fer noirci, bronze, rigoles de lave (lumière, sans dégâts)",
         obtention="Écaille 6 + 1re évasion réussie au biome 6"),
    dict(id="PalaisCristal", nom="Palais de cristal", sous="Cristal",
         pierre=(237, 227, 242), toit=(180, 140, 255), bois=(200, 205, 220), accent=(247, 168, 255), lum=(233, 200, 255),
         ciel=(200, 180, 240), orn="cristal",
         materiaux="Marbre blanc rosé, toits de cristal améthyste, argent poli, grappes de cristaux",
         obtention="Écaille 8 + 1re évasion réussie au biome 8"),
    dict(id="Celeste", nom="Cité des nuées", sous="Céleste",
         pierre=(244, 241, 232), toit=(111, 168, 232), bois=(230, 200, 120), accent=(255, 214, 107), lum=(255, 244, 201),
         ciel=(160, 205, 250), orn="ciel",
         materiaux="Pierre blanche, toits bleu ciel, ailes d'or, nuages au pied des tours",
         obtention="Écaille 9 + 1re évasion réussie au biome 9"),
    dict(id="SanctuaireDivin", nom="Sanctuaire divin", sous="Divin",
         pierre=(246, 238, 220), toit=(242, 193, 78), bois=(220, 190, 120), accent=(255, 250, 220), lum=(255, 240, 184),
         ciel=(250, 230, 180), orn="divin",
         materiaux="Marbre ivoire, or, colonnes cannelées, auréoles et statues ailées",
         obtention="Grotte du Dragon oublié + 6 Écailles (au choix)"),
    dict(id="CitadelleCosmique", nom="Citadelle cosmique", sous="Cosmique",
         pierre=(30, 33, 71), toit=(61, 44, 141), bois=(170, 180, 210), accent=(125, 249, 255), lum=(156, 140, 255),
         ciel=(20, 18, 50), orn="cosmos",
         materiaux="Pierre de nuit, toits violets étoilés, argent, anneaux orbitaux",
         obtention="Écailles 11 et 12 + 1re évasion réussie au biome 12"),
    dict(id="Primordial", nom="Aire primordiale", sous="Primordial",
         pierre=(74, 64, 56), toit=(230, 211, 163), bois=(120, 100, 80), accent=(255, 176, 224), lum=(138, 240, 255),
         ciel=(60, 40, 70), orn="primordial",
         materiaux="Roche ancienne, ossements fossiles monumentaux, ambre, runes prismatiques",
         obtention="Les 12 Écailles + Grotte du Dragon oublié (jamais vendu)"),
]

BASE_IDENTITE = [(150, 70, 255), (60, 190, 255), (255, 190, 40), (40, 200, 110)]  # violet, cyan, or, vert (maquette)
