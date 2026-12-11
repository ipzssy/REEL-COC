# Identité visuelle des 60 lézards transporteurs (phase 7) : source unique pour Blender (lezard_especes.py) et le
# catalogue (tools/generate_databases.py : morphologie, taille, couleur des lueurs, description).
#
# Z(id, morphologie, palette, description, **traits)
#   morphologie : Gecko Cameleon Iguane Varan Basilic Moloch Collerette Scinque Heloderme Uromastyx Anolis Salamandre
#   palette : écaille joint ventre accent accent2 iris joues lueur (hexadécimal sRGB)
#   motif   : uni rayures bandes lignes taches perles degrade nebuleuse
#   queue   : normale flamme feuille cristal eclair plumes comete massue etoile
#   extra   : mousse fleurs rochers cristaux flammes eclairs etoiles halo couronne armure anneaux leurre lune cornes
#             grandes_cornes corne_nez ailes ailerons foulard lunettes veines bulles givre glitch oeil_frontal perles_dos
#             aureole voiles
#   taille  : échelle de l'espèce dans le jeu (1 = lézard v4 validé)
#   proportions : corps tete oeil queue_l pattes (multiplicateurs)

ESPECES = {}


def Z(_id, morpho, pal, desc, **kw):
    cols = pal.split()
    assert len(cols) == 8, (_id, len(cols))
    ESPECES[_id] = dict(morpho=morpho, pal=cols, desc=desc, **kw)


# ---------------------------------------------------------------- Commun
Z("Lezardeau", "Gecko", "7CC95A 3F7A34 F3F0A0 F2A23A 4F9A3E FFB300 FF8FA0 B8FF6A", "Tout jeune gecko, tête énorme et petit corps",
  taille=0.82, tete=1.12, corps=0.9, queue_l=0.8, oeil=1.12)
Z("PattesVertes", "Anolis", "C9A46A 7A5A34 F6E7BE 3FA84A 6BCB5A 3C7A2A FF9A8A 9AE66A", "Corps sable, pattes et gorge vert vif",
  taille=0.88, pattes_acc=True)
Z("GeckoBavard", "Gecko", "F08A4B 9A4320 FFE3B0 4AA8C9 F7C64A 3A7AD0 FF5C7A FFC06A", "Grande bouche ouverte, langue toujours dehors",
  taille=0.9, langue=True, motif="taches")
Z("Scinquet", "Scinque", "A97B4E 5E3F24 F2DDB0 5A3A20 D8B07A 2A1A10 F29A80 FFD08A", "Petit corps lisse, minuscules pattes",
  taille=0.82, corps=0.95)
Z("RayeDesSables", "Scinque", "E3C486 A07C44 FFF3CF 6A4424 B98A4E D07A1E F2A080 FFE08A", "Longues rayures brunes sur sable clair",
  taille=0.92, motif="lignes")
Z("AnolisRose", "Anolis", "F08FB4 A8476F FFE6EF D0357A FFC84A 5A2A9A FF4F7A FF9AD0", "Gorge fuchsia en éventail",
  taille=0.86)
Z("PetitVaran", "Varan", "B9873F 6B4518 F6DFA2 4E3414 E0B25A E8A010 F28A7A FFD06A", "Jeune varan curieux, langue fourchue",
  taille=0.84, tete=1.1, corps=0.92, motif="taches")
Z("TacheDos", "Salamandre", "3E4450 23262E F2C23A F2C23A E8902A F2D24A F28A6A FFD84A", "Peau sombre à grosses taches jaunes",
  taille=0.88, motif="taches")
Z("Moussu", "Iguane", "6F8F4A 3E5426 D8DBA0 4F7A2E 8FBF4A C8A020 E89A80 B6FF7A", "Dos couvert de mousse et de petites fleurs",
  taille=0.95, extra=["mousse", "fleurs"])
Z("Caillouteux", "Uromastyx", "8D8A84 55524C D9D2C2 6A665E B5AFA2 D9A030 D08A7A FFD9A0", "Cailloux posés sur le dos",
  taille=0.92, extra=["rochers"])
Z("Grimpeur", "Gecko", "4FB7A0 22685C E7F7C8 F26D4B F7D25A F2C230 FF8A90 8AFFE0", "Doigts géants à ventouses",
  taille=0.9, doigts=1.6, motif="bandes")
Z("BasilicJunior", "Basilic", "63B84E 2F6B2C E9F2A8 F0C23A 3F8E46 E86A10 FF9A90 D0FF6A", "Petite crête encore souple",
  taille=0.84, tete=1.12, crete=0.65)

# ---------------------------------------------------------------- Peu commun
Z("CameleonRieur", "Cameleon", "7BD14B 3D7A26 FFF2A0 FF9A2E 3FB0D0 FFC21A FF6F8A C0FF5A", "Sourire géant, queue en spirale",
  taille=0.95, motif="bandes", sourire=1.35)
Z("IguaneBougon", "Iguane", "5F8E7A 2F4F44 C9D8B0 C9563A E0A050 D08A10 C87A70 A0FFD0", "Sourcils froncés et grand fanon",
  taille=1.0, sourcils=1.7)
Z("ColleretteOrange", "Collerette", "D98A4A 7E4420 FBE3B4 F25A1E FFB23A F2C010 FF7A60 FF9A3A", "Large collerette orange vif",
  taille=0.96)
Z("GeckoNocturne", "Gecko", "3A3F7A 1C1E45 A9B4E8 8C7BF0 C7D4FF E8F04A B080E0 B0A0FF", "Yeux immenses, croissant de lune sur le front",
  taille=0.92, oeil=1.2, extra=["lune"])
Z("CoureurDesDunes", "Varan", "E8B25A A06A22 FFF0C4 C23A2E F2D88A 6A3A10 F29070 FFCE6A", "Foulard rouge au cou, longues pattes",
  taille=0.98, pattes=1.15, corps=0.9, extra=["foulard"])
Z("MolochPiquant", "Moloch", "D8A55A 8A5520 F8E6B8 8E3A1E F2C878 E0A010 E88A70 FFC070", "Couvert d'épines de la tête à la queue",
  taille=0.95, motif="taches")
Z("ScinqueBleu", "Scinque", "2E4A6A 16273C DCEBF2 2FA8F0 6FD0FF F2A020 F28A9A 5AD0FF", "Queue bleu électrique",
  taille=0.95, motif="degrade", langue=True)
Z("VaranRodeur", "Varan", "4C5A48 262F24 C9C9A0 8A9A5A 2E3A2A F2C210 C88A7A C8FF8A", "Camouflage de marais, allure basse",
  taille=1.02, motif="taches")
Z("SalamandreTachetee", "Salamandre", "1F2026 0F1014 F5A623 F57C1F FFD23A FFCF3A F26A5A FFA02A", "Noire à taches orange, branchies en plumes",
  taille=0.96, motif="taches")
Z("AnolisRubis", "Anolis", "C42A3C 6E1020 FFD6C2 FF4A5E FFC04A F2D030 FF8A90 FF5A6A", "Écailles rubis, gorge dorée",
  taille=0.95, extra=["perles_dos"])

# ---------------------------------------------------------------- Rare
Z("BasilicVeloce", "Basilic", "2FA8D8 14557A E4FAFF FFD23A F26A2A F2A010 FF9AA0 5AE0FF", "Lunettes de course et crête profilée",
  taille=1.0, pattes=1.15, extra=["lunettes"], motif="lignes")
Z("HelodermePerle", "Heloderme", "F2A79A 8E4A46 FFF0E6 FFFFFF E86A7A 5A2A3A FF7A90 FFE0F0", "Écailles en perles nacrées",
  taille=1.02, motif="perles", extra=["perles_dos"])
Z("UromastyxDore", "Uromastyx", "E8B82E 946A10 FFF2B0 B5701A FFE27A 6A3A08 F2A060 FFE25A", "Queue en massue dorée",
  taille=1.02, motif="bandes")
Z("CameleonArc", "Cameleon", "F25A5A 8A2A6A FFF3C0 3FB6F2 6FD65A FFC81A FF8AB0 FF9AE0", "Bandes de toutes les couleurs",
  taille=1.02, motif="arc")
Z("VaranDesRives", "Varan", "3F8F9A 1C4A52 DDF2D8 2F6E5A 8FD6C0 F2B020 F29A90 7AF2E0", "Nageoires sur le dos et la queue",
  taille=1.05, extra=["ailerons"], motif="bandes")
Z("GeckoLunaire", "Gecko", "C9D2F2 7A84B8 FFFFFF 8E9CF0 F2E8B0 6A7AF0 D8A8F0 D8E4FF", "Peau nacrée, lune sur le front, étoiles au dos",
  taille=1.0, extra=["lune", "etoiles"])
Z("MolochCuivre", "Moloch", "B8673A 5A2A14 F2C69A 3FA08A E8955A 4AD0B0 E88A6A 6AF2D0", "Épines de cuivre vert-de-grisées",
  taille=1.02, metal=True)
Z("ColleretteRoyale", "Collerette", "5A3FA8 2A1C5A E8DCFF F2C23A 8E6FE0 F2D24A D88AE0 FFD86A", "Collerette violette bordée d'or",
  taille=1.04, motif="taches")
Z("IguaneDeJade", "Iguane", "2FA872 10583A D2F7DC 7FF0BE 1E7A54 F2D84A F29AA0 8AFFD0", "Crête de jade translucide",
  taille=1.05, extra=["perles_dos"])

# ---------------------------------------------------------------- Épique
Z("SalamandreArdente", "Salamandre", "2A1A1E 14090C FF8A2A FF4A1A FFC23A FFD23A FF6A4A FF7A1E", "Braises sous la peau, queue en flamme",
  taille=1.06, queue="flamme", extra=["flammes", "veines"], motif="taches")
Z("CameleonSpectral", "Cameleon", "A9D8D0 5A8A90 F2FFFC 6FE0D0 C8A8F0 F2F2FF B0A0E0 9AFFF0", "Voiles fantômes et lueurs froides",
  taille=1.04, extra=["voiles", "veines"], motif="degrade")
Z("VaranCuirasse", "Varan", "6A727E 343A44 B8BEC8 9AA4B2 C23A2E F26A1A B07A70 FF8A4A", "Plaques d'acier rivetées, tête casquée",
  taille=1.12, extra=["armure"], corps=1.1, metal=True)
Z("GeckoCristal", "Gecko", "8FD6F2 3F86B0 F2FDFF F08AE0 7AF2E8 B04AF0 F0A0D8 A0F0FF", "Gros cristaux roses et turquoise",
  taille=1.04, queue="cristal", extra=["cristaux"])
Z("BasilicTonnerre", "Basilic", "2A2F6A 12143A F2E86A FFE02A 5A6AF0 FFF04A B08AE0 FFF05A", "Crête en éclairs, yeux d'orage",
  taille=1.08, queue="eclair", extra=["eclairs", "veines"])
Z("HelodermeVenimeux", "Heloderme", "2A2A32 121218 9AF23A 8AE82A C04AF0 C8F23A A05AD0 A0FF3A", "Bulles de venin vertes sur le dos",
  taille=1.08, motif="bandes", extra=["bulles", "veines"])
Z("IguaneGlaciaire", "Iguane", "9FD4F2 4A84B5 F7FDFF DDF4FF 5AB0F0 2A7AF0 B0B8F0 B0F0FF", "Crête de glace et stalactites",
  taille=1.08, extra=["givre"], queue="cristal")
Z("ScinqueComete", "Scinque", "2B2F55 14162E F2D8FF FFA83A 6AD0FF FFD04A E08AE0 FFC06A", "Traîne de comète au bout de la queue",
  taille=1.06, queue="comete", extra=["etoiles"], motif="nebuleuse")

# ---------------------------------------------------------------- Légendaire
Z("RoiVaran", "Varan", "8A2A2A 440E10 F2C98A F2B92A D84A2A FFC21A E0806A FFD24A", "Couronne d'or et cape royale d'écailles",
  taille=1.18, extra=["couronne", "perles_dos"], corps=1.08, motif="bandes")
Z("MolochDObsidienne", "Moloch", "1E1C26 0C0B12 5A4A6A 3A3548 C23AF0 E05AFF 8A5AB0 D05AFF", "Épines d'obsidienne aux arêtes violettes",
  taille=1.14, extra=["veines"], epines=1.35)
Z("CameleonPrisme", "Cameleon", "E8E4F8 9A8FD0 FFFFFF FF7AB8 6AE0F2 7A5AF2 F2A0D0 F0C0FF", "Casque de prisme, peau irisée",
  taille=1.14, extra=["cristaux"], motif="arc", clair=True)
Z("BasilicSolaire", "Basilic", "F2A01E 9A4A0A FFF4B8 FFD83A F2501E F2501E FF9A6A FFE04A", "Crête en rayons et disque solaire",
  taille=1.16, extra=["aureole"], crete=1.25, queue="flamme")
Z("GeckoDesAbysses", "Gecko", "14304A 081624 3A7A9A 2AE0D0 6A4AF0 7AFFF0 4A90B0 4AFFE8", "Leurre lumineux et taches bioluminescentes",
  taille=1.12, oeil=1.1, extra=["leurre", "etoiles", "ailerons"])
Z("ColleretteImperiale", "Collerette", "F2EFE6 A89A78 FFFFFF D8232E F2BE2A B0101A F2A0A0 FFD05A", "Double collerette rouge et or",
  taille=1.16, extra=["grandes_cornes"], double=True)
Z("IguaneTitan", "Iguane", "7A6A58 3A3026 D8C8A8 4E4438 A8927A F28A1A B88A78 FFA040", "Colosse au dos de montagne",
  taille=1.3, corps=1.15, tete=0.95, extra=["rochers", "corne_nez"])

# ---------------------------------------------------------------- Mythique
Z("SalamandreDuPhenix", "Salamandre", "E8381E 7A0E0A FFE08A FFB02A FF6A1E FFE85A FF9A6A FFC83A", "Ailes de plumes ardentes et traîne de phénix",
  taille=1.18, queue="plumes", extra=["ailes", "flammes"], motif="degrade")
Z("CameleonDuNeant", "Cameleon", "16121F 08060E 3A2A55 7A3AF0 2A1A45 F23AC8 6A3A9A B04AFF", "Corps de nuit traversé de fissures violettes",
  taille=1.18, extra=["veines", "anneaux", "oeil_frontal"])
Z("VaranAntique", "Varan", "9A8A5A 4E4426 E8DCB0 5F9A7A C8A24A 4AF2C0 C09A80 7AFFD0", "Armure de temple gravée de runes",
  taille=1.24, extra=["armure", "veines", "corne_nez"], corps=1.08)
Z("GeckoGalactique", "Gecko", "3A1F6E 180B34 F0B8FF E84AB8 4AC8F2 FFE04A C86AE8 F07AFF", "Galaxie sur la peau, planètes en orbite",
  taille=1.16, motif="nebuleuse", extra=["etoiles", "anneaux"])
Z("BasilicAstral", "Basilic", "2A4A9A 101E48 DCE8FF A8D8FF F2D87A F2F2A0 A0A8F0 C0E8FF", "Voile d'étoiles et traîne de comète",
  taille=1.2, motif="nebuleuse", extra=["etoiles", "voiles"], queue="comete")

# ---------------------------------------------------------------- Divin
Z("LezardDoreSacre", "Collerette", "F2C53A 9A6E10 FFF8D0 FFFFFF E89A1E 2A8AF2 F2B070 FFEFA0", "Doré de la tête aux pattes, collerette blanche",
  taille=1.22, metal=True, extra=["halo", "couronne"])
Z("UromastyxDivin", "Uromastyx", "FBF4E2 C8A85A FFFFFF F2C23A F2E2A8 3AA0F2 F2B8A0 FFF0B0", "Carapace blanche et massue d'or",
  taille=1.24, extra=["halo", "armure"], motif="bandes")
Z("GeckoSeraphin", "Gecko", "FFF6F2 E0B8C8 FFFFFF FFD86A F2A8C8 5AB8F2 FFA8C0 FFF2C0", "Trois paires de petites ailes et un halo",
  taille=1.2, extra=["halo", "ailes", "six_ailes"], queue="plumes")
Z("CameleonOracle", "Cameleon", "E8D8F8 8A6AC0 FFFFFF F2C84A 8A4AE8 8A3AF2 E0A0E8 E8B0FF", "Troisième œil et anneaux de divination",
  taille=1.22, extra=["oeil_frontal", "anneaux", "couronne"], motif="taches")

# ---------------------------------------------------------------- Cosmique et au-delà
Z("VaranNebuleuse", "Varan", "4A1E78 1E0A3A F2A8E8 3AC0F2 F25AB0 8AF2FF E07AD8 FF8AF0", "Nébuleuse vivante, ceinture d'astéroïdes",
  taille=1.3, motif="nebuleuse", extra=["etoiles", "anneaux", "rochers"], queue="comete")
Z("GeckoQuasar", "Gecko", "0E1A3E 050A1C 6AC8FF FFFFFF 3A7AF2 FFFFFF 5A9AF2 A8E8FF", "Disque de lumière et jets d'étoile",
  taille=1.26, extra=["aureole", "veines", "etoiles"], queue="etoile")
Z("BasilicCeleste", "Basilic", "DCEBFF 8AA8E0 FFFFFF F2D06A A8C8FF F2B020 F2B8D0 FFF4D0", "Crête d'ailes, halo et couronne du ciel",
  taille=1.32, extra=["halo", "ailes", "etoiles"], crete=1.35, queue="plumes")
Z("CameleonInfini", "Cameleon", "F2F4FF 6A7AE0 FFFFFF 5AF2E0 F25AD8 F2C82A C8A8F8 C8FFF8", "Spirale sans fin, peau changeante",
  taille=1.36, motif="arc", clair=True, extra=["halo", "anneaux", "etoiles", "veines"], queue="etoile")
Z("Lezard", "Collerette", "1A1A22 F23AB8 2A2A35 3AF2E0 F23AB8 FFFFFF F23AB8 5AFFF0", "??? — des morceaux de lui manquent",
  taille=1.34, extra=["glitch", "veines", "oeil_frontal"], motif="taches")


def rgb(hx):
    """Hexadécimal sRGB -> linéaire (Blender)."""
    out = []
    for i in (0, 2, 4):
        c = int(hx[i:i + 2], 16) / 255
        out.append(c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4)
    return tuple(out)


IDS = list(ESPECES)
assert len(IDS) == 60, len(IDS)
