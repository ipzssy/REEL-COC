# Identité visuelle des 93 espèces (phase 7) : source unique pour Blender (dragon_especes.py), la texture-palette
# (tools/make_dragon_atlas.py) et le catalogue (tools/generate_databases.py, champ « silhouette » et couleur des néons).
# Les 3 espèces de référence validées (Braisillon, Orageante, Astreon) gardent leur modèle d'origine ; Orageante et
# Astreon ne sont pas au catalogue, Braisillon y est.
#
# E(id, palette, description, **traits)
#   palette : corps ventre plaque accent accent2 corne membrane neon (hexadécimal sRGB)
#   cornes  : aucune courbes droites couronne ramure belier lame multiples antennes croissant oreilles
#   ailes   : membrane dechiquetee plumes energie cristal papillon feuilles nageoires lames aucune ; double=True
#   queue   : pointe massue eventail flamme lame double plumet cristal feuille faux boucle
#   dos     : lisse plaques epines cristaux champignons rochers givre feuilles voile flammes engrenages arbre carapace
#             fleurs bulles
#   cou     : aucune eclats plumes flammes feuilles fourrure petales
#   museau  : normal court long bec crane large
#   motif   : uni rayures taches nebuleuse degrade
#   extra   : halo anneaux trois_yeux barbillons coeur masque disque planetes nemes defenses aiguilles glitch brume
#             enclume chaines couronne_or fissures
#   proportions : corps tete cou queue_l pattes_l pattes_r aile (multiplicateurs), tete_l (longueur de museau)

ESPECES = {}

def E(_id, pal, desc, **kw):
    cols = pal.split()
    assert len(cols) == 8, (_id, len(cols))
    ESPECES[_id] = dict(pal=cols, desc=desc, **kw)

# ---------------------------------------------------------------- Draconet : petits, grosse tête
E("Brindeflamme", "C8452A F6C27A 8E2A1E FF9A2E FFD34D 5A2E22 E86A2C FFB030", "Bébé dragon de feu, toupet et queue en flamme",
  cornes="courbes", ailes="membrane", queue="flamme", dos="flammes", cou="aucune", museau="court", motif="degrade", aile=0.6)
E("PousseEcaille", "6FB04A DDE8A0 4C7E35 A6DB5A F2A7C3 7A5A36 8CCB5A C8FF6A", "Pousse sur la tête, ailes en feuilles",
  cornes="aucune", ailes="feuilles", queue="feuille", dos="feuilles", cou="feuilles", museau="court", motif="uni", aile=0.65, pousse=True)
E("FrimousseGivree", "BFE6F5 FFFFFF 8CC4E0 E8FBFF 7FB8E8 DDF4FF A9DCF2 9FF0FF", "Boule de neige à oreilles et col de fourrure",
  cornes="oreilles", ailes="nageoires", queue="plumet", dos="givre", cou="fourrure", museau="court", motif="taches", aile=0.7)
E("Rocaille", "8A7358 C9B08A 5E4E3C A88F6C D9C29A 4A3D30 7A6448 FFC766", "Caillou vivant, queue en massue",
  cornes="droites", ailes="membrane", queue="massue", dos="rochers", cou="aucune", museau="large", motif="uni", aile=0.45, corps=1.15)
E("Petillant", "F2C21E FFF3B0 C98A12 FFE95A 5B4BD6 3A3350 F7D84A 7FE8FF", "Antennes électriques, pelage hérissé",
  cornes="antennes", ailes="papillon", queue="lame", dos="epines", cou="eclats", museau="court", motif="rayures", aile=0.6)
E("Ferrailleur", "8E99A6 C7CDD4 5C6670 D9893A B35E2A 3C4248 A5AEB8 FFB347", "Bricolé d'engrenages et de plaques rivetées",
  cornes="lame", ailes="lames", queue="massue", dos="engrenages", cou="aucune", museau="large", motif="taches", aile=0.6)

# ---------------------------------------------------------------- Wyverne : deux pattes, ailes-bras
E("GalopinDesBrises", "9FE3D0 F3FFF9 63B8A4 D8FFF2 F7D774 5A7F78 BDF2E2 B8FFF0", "Petit coureur aux ailes de plumes courtes",
  cornes="aucune", ailes="plumes", queue="plumet", dos="lisse", cou="plumes", museau="bec", motif="degrade", pattes_l=1.2, corps=0.8, aile=0.85)
E("Cendrillon", "3B3536 8F7D78 262122 E2552B 7E7472 1C1819 4C4342 FF6A2B", "Cendre et braises sous la peau, ailes trouées",
  cornes="courbes", ailes="dechiquetee", queue="flamme", dos="epines", cou="aucune", museau="normal", motif="taches", extra=["fissures"], corps=0.85)
E("Dunerodeur", "D9AE68 F5E3B5 A87B3E E8C98A 8C4A2A 6B4522 C9954F FFD27A", "Rôdeur du désert, collerette et voile dorsale",
  cornes="droites", ailes="membrane", queue="pointe", dos="voile", cou="petales", museau="long", motif="rayures", cou_l=0.8)
E("Grelon", "7FB7E6 EAF7FF 4C86BE D6F1FF 3B62A8 F2FBFF 9CCBF0 B5F3FF", "Boules de grêle sur l'échine, queue-marteau",
  cornes="droites", ailes="nageoires", queue="massue", dos="bulles", cou="aucune", museau="court", motif="taches", corps=1.1)
E("CrocVenin", "5B7F2B C7E86B 3A5220 B4F03A 7B3FA0 E9E3B8 6C3F8C B6FF3D", "Cobra ailé : capuchon et longs crocs",
  cornes="aucune", ailes="dechiquetee", queue="double", dos="epines", cou="petales", museau="large", motif="rayures", extra=["defenses"], corps=0.85)
E("Blizzardion", "E4F1FA FFFFFF A3C3DC 6FC4F2 3E6FB5 B8D9EE CDE6F5 7FE9FF", "Crinière de blizzard et ailes de glace",
  cornes="belier", ailes="cristal", queue="cristal", dos="givre", cou="fourrure", museau="normal", motif="degrade", corps=1.15)
E("OmbreGriffe", "2B2138 5A4474 1B1426 7C3FC4 B04DE8 C9B8DC 3A2550 C45BFF", "Ombre furtive, ailes en lambeaux, queue-faux",
  cornes="croissant", ailes="dechiquetee", queue="faux", dos="lisse", cou="eclats", museau="long", motif="uni", corps=0.8, aile=1.15)
E("Infernus", "6E1512 E8782B 3A0B0B FF5A1F FFB52E 2A1512 A82515 FF7A1F", "Seigneur du brasier, couronne de cornes",
  cornes="multiples", ailes="membrane", queue="flamme", dos="flammes", cou="flammes", museau="normal", motif="degrade", extra=["fissures"], corps=1.15, aile=1.15)
E("ArchangeEcaille", "F4EAD2 FFFFFF D9A93A FFE08A FFFFFF E8BC4A FFF6DC FFF0A0", "Six ailes blanches, armure d'or et auréole",
  cornes="couronne", ailes="plumes", queue="plumet", dos="plaques", cou="plumes", museau="normal", motif="uni", double=True, extra=["halo"], aile=1.1)
E("GardienDesEtoiles", "1E2A66 C9B8F5 D4AF4A 6C7BFF E6C76A F2E2A8 2F3C8C FFE9A0", "Sentinelle céleste, planètes en orbite",
  cornes="ramure", ailes="energie", queue="eventail", dos="plaques", cou="eclats", museau="normal", motif="nebuleuse", extra=["planetes", "coeur"], aile=1.1)

# ---------------------------------------------------------------- Behemoth : massifs
E("Mottard", "8B5E3C C99A6B 5F3E26 A97A4C 7FAE4A 4A2F1E 8B5E3C E8B060", "Motte de terre à défenses, herbe sur le dos",
  cornes="aucune", ailes="aucune", queue="massue", dos="feuilles", cou="aucune", museau="large", motif="taches", extra=["defenses"])
E("Mousseron", "C9B79A F3E9D2 8E7B5E D94A3A FFF2E0 7B6A50 C9B79A FFB8A0", "Champignons rouges à pois plein le dos",
  cornes="oreilles", ailes="aucune", queue="plumet", dos="champignons", cou="aucune", museau="court", motif="uni", pattes_l=0.8)
E("Scarabrule", "4A1C14 E58A3C 7A1F14 FF7A22 2A100C 1E1210 C2441C FF8A30", "Scarabée de lave : corne unique et élytres",
  cornes="lame", ailes="papillon", queue="pointe", dos="carapace", cou="aucune", museau="court", motif="uni", extra=["fissures"], aile=0.7)
E("CheneAncien", "6B4A2E A88A5C 4A321F 5FA03C 8ED05A 7A5636 6B4A2E B8F070", "Un arbre entier pousse sur son échine",
  cornes="ramure", ailes="aucune", queue="feuille", dos="arbre", cou="feuilles", museau="normal", motif="rayures")
E("Banquise", "CFE9F7 FFFFFF 9CCBE6 F2FCFF 5FA8DA E4F6FF CFE9F7 8FEBFF", "Icebergs sur le dos, défenses de morse",
  cornes="aucune", ailes="aucune", queue="cristal", dos="givre", cou="fourrure", museau="large", motif="degrade", extra=["defenses"])
E("Magmaroc", "3A302E 7A4A36 241D1C FF6A1E FFB02E 1C1615 4A2A20 FF7418", "Croûte de basalte fendue par le magma",
  cornes="droites", ailes="aucune", queue="massue", dos="rochers", cou="aucune", museau="large", motif="uni", extra=["fissures"], veines=34)
E("GeodeImperiale", "6A5A78 C9A8F0 453A52 C65BFF 7FE0FF E9C860 6A5A78 E08CFF", "Géode ouverte, couronne d'or",
  cornes="couronne", ailes="cristal", queue="cristal", dos="cristaux", cou="aucune", museau="normal", motif="taches", extra=["couronne_or", "coeur"], aile=0.55)
E("TitanDeFer", "707C88 B4BEC8 47515C C23B2A E0A83A 2E353C 8894A0 FF5A3A", "Forteresse blindée, lames et enclume",
  cornes="courbes", ailes="lames", queue="lame", dos="plaques", cou="aucune", museau="large", motif="uni", extra=["coeur", "defenses"], aile=0.6, corps=1.1)
E("ArdentEternel", "B82A14 FFD27A 7A160C FFB22E FFF0A0 E8C05A FF7A22 FFE070", "Brasier sacré : disque solaire et flammes d'or",
  cornes="belier", ailes="energie", queue="flamme", dos="flammes", cou="flammes", museau="normal", motif="degrade", extra=["disque", "coeur"], aile=0.75)
E("TrouNoir", "120E1C 3A2A5C 08060E 7A3CFF FF8A3C 2A2040 1A1430 FF9A50", "Anneau d'accrétion autour d'un corps de néant",
  cornes="croissant", ailes="aucune", queue="boucle", dos="lisse", cou="aucune", museau="court", motif="uni", extra=["anneaux", "coeur"], corps=1.1)
E("LOrigineFelee", "E9E4F2 FFFFFF 2A2440 8C6CFF FF7AD0 C9B36A E9E4F2 B48CFF", "Coquille blanche fêlée laissant voir le cosmos",
  cornes="multiples", ailes="energie", queue="cristal", dos="carapace", cou="eclats", museau="crane", motif="taches", extra=["fissures", "halo", "glitch"], veines=40, aile=0.7)

# ---------------------------------------------------------------- Serpentin : enroulés, sans ailes
E("Clapotin", "4AA8E8 E6F9FF 2F7CC0 8FE0FF FFD27A 2F6CA8 8FE0FF 9FF4FF", "Petit serpent d'eau à nageoires et barbillons",
  cornes="aucune", dos="voile", queue="eventail", cou="aucune", museau="court", motif="degrade", corps=0.85, extra=["barbillons"])
E("Vasebrume", "5E6B3A B9B77A 3E4826 9BC23A 7A4F9A 8A845A 9BC23A B8F04A", "Anguille de vase qui suinte la brume",
  cornes="antennes", dos="bulles", queue="pointe", cou="aucune", museau="large", motif="taches", extra=["brume", "barbillons"])
E("SiffleTempete", "C4E4EC FFFFFF 86B4C4 5FD0D8 3E7FA0 6A8C9A DFF6FA B0FFFF", "Ruban de vent, longue crinière de plumes",
  cornes="courbes", dos="lisse", queue="plumet", cou="plumes", museau="long", motif="rayures", corps=0.75)
E("MirageDore", "E0B050 FFF1C4 B07C24 FFD76A 3FB8B0 8A5A1C FFD76A 7FF5E8", "Serpent des sables aux anneaux turquoise",
  cornes="lame", dos="plaques", queue="lame", cou="petales", museau="normal", motif="rayures")
E("PharaonEcarlate", "A81E22 F5D58A D9A52E FFC93C 1F4FA0 F0C24A D9A52E FFB43C", "Némès d'or et de lapis, cobra royal",
  cornes="aucune", dos="plaques", queue="lame", cou="aucune", museau="normal", motif="rayures", extra=["nemes", "barbillons", "coeur"])
E("Abyssea", "14264A 4F9AC0 0C1830 2FD0C8 7A4FE0 2C4470 1FA0B0 5CFFE8", "Créature des abysses, leurre lumineux",
  cornes="antennes", dos="voile", queue="eventail", cou="aucune", museau="large", motif="taches", extra=["defenses", "barbillons", "planetes"], veines=10)
E("Fulgurion", "2C2F52 F2E08A 1C1E38 FFE23A 6FD0FF F5EBC0 FFE23A FFF05A", "Éclair vivant, échine en zigzag",
  cornes="multiples", dos="epines", queue="lame", cou="eclats", museau="long", motif="taches", veines=40, corps=0.9)
E("Yggdrake", "5C4A30 C9B27A 3E321F 4FA04A F5A8C8 8A6A40 7CC860 A8FF90", "Arbre-monde : ramure feuillue et fleurs",
  cornes="ramure", dos="fleurs", queue="feuille", cou="feuilles", museau="normal", motif="rayures", extra=["barbillons"], corps=1.1)
E("LeviathanGele", "3C78B8 DDF2FF 24508A A8E4FF E8FAFF CBEBFF A8E4FF 8CF0FF", "Léviathan pris dans la glace",
  cornes="droites", dos="givre", queue="cristal", cou="aucune", museau="large", motif="degrade", extra=["defenses"], corps=1.25)
E("HaloEternel", "FFF3D6 FFFFFF E8BC50 FFD870 FFFFFF E8BC50 FFF3D6 FFF2A8", "Dragon sacré nacré sous une auréole",
  cornes="couronne", dos="fleurs", queue="eventail", cou="plumes", museau="normal", motif="degrade", extra=["halo", "barbillons"])
E("Chronodrake", "24304E D8C48A B8903C E8C860 5C88D8 D8B050 24304E 8FD8FF", "Maître du temps : cadran, aiguilles et rouages",
  cornes="belier", dos="engrenages", queue="boucle", cou="aucune", museau="normal", motif="nebuleuse", extra=["aiguilles", "barbillons"])

# ---------------------------------------------------------------- Amphiptère : serpents ailés sans pattes
E("Bourdrake", "F0B82E FFF0B8 4A3520 3A2A1C FFD85A 4A3520 EAF4FF FFE27A", "Bourdon-dragon rayé, ailes d'insecte",
  cornes="antennes", ailes="papillon", queue="pointe", dos="lisse", cou="fourrure", museau="court", motif="rayures", double=True, corps=1.25, aile=0.7)
E("EtincelleFouet", "3A4FC0 C8E0FF 26348A FFE03A 7FD8FF F5E6A0 5F7CF0 FFF05A", "Fouet électrique à double pointe",
  cornes="droites", ailes="lames", queue="double", dos="epines", cou="aucune", museau="long", motif="rayures", corps=0.75, aile=0.8)
E("SeraphinDesNues", "F6F0FF FFFFFF F0C860 FFD9EC BFD8FF F0C860 FFFFFF FFF0C0", "Quatre ailes de nuage, queue de plumes",
  cornes="aucune", ailes="plumes", queue="plumet", dos="lisse", cou="plumes", museau="normal", motif="degrade", double=True, extra=["halo"])
E("CometeRugissante", "2A1E58 FFB86A 1A123A FF7A3C FFD86A F2D8B0 5A3CC0 FFC060", "Traînée de comète enflammée",
  cornes="courbes", ailes="energie", queue="flamme", dos="flammes", cou="flammes", museau="large", motif="nebuleuse", extra=["coeur"], corps=1.1)

# ---------------------------------------------------------------- Quadrupède
E("GaletDos", "7E8A86 C8D0C8 5A6460 9AA8A2 6FA05A 4C5450 8A9690 BFE8D0", "Galets polis empilés sur le dos",
  cornes="aucune", ailes="membrane", queue="massue", dos="rochers", cou="aucune", museau="court", motif="taches", aile=0.55, pattes_l=0.85, corps=1.1)
E("Sylvecroc", "3F6B34 C4C888 2C4A26 78A83C B5763C 8A6238 5C8C40 A8F05A", "Loup des bois à crinière de feuilles",
  cornes="oreilles", ailes="feuilles", queue="plumet", dos="feuilles", cou="feuilles", museau="long", motif="rayures", pattes_l=1.1, aile=0.75)
E("Braisillon", "3A2B28 C86A34 7A3A30 FF6A1E B8301C 6A4C44 5A2420 FF9A30", "Modèle de référence validé (dragon_v2.py)",
  cornes="courbes", ailes="membrane", queue="pointe", dos="epines", cou="eclats", museau="normal", motif="uni", reference=True)
E("Voltrave", "2F3E8C DCE8FF 1E2860 FFE23A 5FB8FF F2F2FF 3C50B0 8FE8FF", "Étalon d'orage, crinière d'éclairs",
  cornes="lame", ailes="lames", queue="lame", dos="epines", cou="eclats", museau="long", motif="taches", pattes_l=1.25, corps=0.9)
E("Forgeron", "4A4440 A88A6A 2E2A28 E8702A C8A050 8A8A90 6A5040 FF8C30", "Enclume sur le dos, braises dans la gueule",
  cornes="belier", ailes="lames", queue="massue", dos="plaques", cou="aucune", museau="large", motif="uni", extra=["enclume", "coeur"], corps=1.15, aile=0.8)
E("SphinxDraconique", "D8B068 F8E8C0 B07A30 2A68A8 F0C850 8A6028 E0BC78 6FE0FF", "Sphinx : némès bleu et or, pattes de lion",
  cornes="aucune", ailes="plumes", queue="plumet", dos="lisse", cou="aucune", museau="court", motif="uni", extra=["nemes", "coeur"], aile=1.1)
E("CryodrakeSouverain", "9CD0F0 F4FCFF 5C98CC E0F6FF 3A68B8 F4FCFF B8E4F8 8FF0FF", "Roi des glaces, couronne et ailes de cristal",
  cornes="couronne", ailes="cristal", queue="cristal", dos="givre", cou="eclats", museau="normal", motif="degrade", extra=["couronne_or"], corps=1.1, aile=1.1)
E("Ascendrake", "FFF6E0 FFFFFF E0B040 FFE48C 9FD8FF E8C060 FFF0C8 FFF6B0", "Cerf-dragon de lumière, ailes de soleil",
  cornes="ramure", ailes="energie", queue="plumet", dos="lisse", cou="plumes", museau="long", motif="degrade", pattes_l=1.25, corps=0.85, extra=["halo", "coeur"])
E("OrionDraconis", "1A1E4C 8C78D8 C0A050 5C7CFF E8D890 E8D890 2A2C70 A8C8FF", "Chasseur stellaire : constellation et ceinture d'étoiles",
  cornes="multiples", ailes="energie", queue="lame", dos="plaques", cou="eclats", museau="normal", motif="nebuleuse", extra=["planetes"], veines=36, aile=1.1)

# ---------------------------------------------------------------- Plume : oiseaux-dragons
E("TrefleAile", "6CC04A F2F8D0 3F8A34 A8E05A FFFFFF E8A83C 4FA83C D0FF7A", "Ailes en trèfle, bec court",
  cornes="aucune", ailes="feuilles", queue="feuille", dos="lisse", cou="plumes", museau="bec", motif="degrade", corps=0.85, aile=0.8)
E("NenupharRoyal", "3FA8A0 E8FFF4 2C7A78 F58CC0 FFE070 E8C860 4FB878 FFC0E8", "Nénuphar en fleur sur la tête et le dos",
  cornes="aucune", ailes="nageoires", queue="eventail", dos="fleurs", cou="petales", museau="bec", motif="degrade")
E("NueeBlanche", "F4F8FC FFFFFF C8D8E8 A8D0F0 FFFFFF A8B8C8 F4F8FC D8F4FF", "Cygne-nuage au long cou",
  cornes="aucune", ailes="plumes", queue="plumet", dos="lisse", cou="aucune", museau="bec", motif="uni", cou_l=1.35, corps=0.85)
E("GardienSylvestre", "4A6A34 D8C890 7A5230 8CC04A D8843C 8A6238 5C8A3C C8FF80", "Hibou des bois à grands bois",
  cornes="ramure", ailes="feuilles", queue="eventail", dos="feuilles", cou="plumes", museau="bec", motif="rayures", corps=1.1, cou_l=0.75)
E("Tonnerrebec", "2E3468 F8E890 1E2248 FFD82A 6CB8FF FFB82A 3C48A0 FFF060", "Rapace d'orage au grand bec",
  cornes="lame", ailes="plumes", queue="lame", dos="epines", cou="eclats", museau="bec", motif="rayures", aile=1.1)
E("Solaris", "F0A020 FFF4C0 D87818 FFD840 FF7A28 FFE88C FFC030 FFF080", "Disque solaire porté derrière la tête",
  cornes="couronne", ailes="plumes", queue="eventail", dos="lisse", cou="plumes", museau="bec", motif="degrade", extra=["disque"], aile=1.1)
E("PhenixDraconique", "C82818 FFC850 8A1810 FF7A1E FFE050 FFC040 F05A1C FFB030", "Phénix aux ailes et à la traîne de feu",
  cornes="aucune", ailes="plumes", queue="flamme", dos="flammes", cou="flammes", museau="bec", motif="degrade", double=True, aile=1.15, queue_l=1.2)
E("SeigneurDesSaisons", "5C8A48 FFF0D0 8A5A34 F5A0C0 E88838 9A6C40 F5D060 D8FFA0", "Printemps, été, automne, hiver sur ses ailes",
  cornes="ramure", ailes="feuilles", queue="eventail", dos="arbre", cou="petales", museau="normal", motif="taches", double=True, aile=1.1)
E("Aurelion", "FFD860 FFFFFF E8A830 FFF0A8 FFFFFF FFFFFF FFEFA0 FFF8C0", "Aigle d'or céleste, auréole et couronne",
  cornes="couronne", ailes="plumes", queue="plumet", dos="plaques", cou="plumes", museau="bec", motif="degrade", double=True, extra=["halo", "couronne_or"], aile=1.15)

# ---------------------------------------------------------------- Raie : planeurs
E("Ventelot", "A8DCE0 FFFFFF 70B0BC E0FAFA F8E0A0 5C8A94 C8F0F0 C8FFFF", "Cerf-volant vivant à longs rubans",
  cornes="aucune", ailes="raie_pointue", queue="plumet", dos="lisse", museau="court", motif="rayures", corps=0.85)
E("Bulleron", "3C98D8 E0F8FF 2468A8 90E0FF FFB8D8 2468A8 5CB4E8 A0F4FF", "Raie ronde couverte de bulles",
  cornes="antennes", ailes="raie_ronde", queue="pointe", dos="bulles", museau="court", motif="taches", corps=1.1)
E("Lucioline", "3A3A58 F8F0A0 26263C F0E050 A8F070 8A8468 50507C F8FF80", "Luciole nocturne, ventre lumineux",
  cornes="antennes", ailes="raie_papillon", queue="plumet", dos="bulles", museau="court", motif="taches", extra=["coeur"], corps=0.85)
E("AurorePolaire", "2C5C80 D0F8F0 1C3C5C 60F0B8 B07CF0 C0E8F8 48C8B8 80FFD0", "Voile d'aurore boréale ondulant",
  cornes="croissant", ailes="raie_voile", queue="eventail", dos="voile", museau="normal", motif="degrade")
E("ReineDesBrumes", "5C3878 D8B8F0 3C2454 A0E048 C878E0 E0C8F0 7C50A0 B8FF60", "Reine toxique à traîne de brume",
  cornes="couronne", ailes="raie_voile", queue="double", dos="epines", museau="normal", motif="taches", extra=["brume", "couronne_or"], corps=1.1)
E("Kaleidra", "D860C8 FFFFFF 6C48D8 48E0E8 FFE050 F0D8FF F080E0 A0F8FF", "Kaléidoscope de facettes colorées",
  cornes="lame", ailes="raie_cristal", queue="cristal", dos="cristaux", museau="normal", motif="nebuleuse")
E("Pulsar", "18204C B0D0FF 0E1430 3CC8FF F070FF D0E0FF 283C90 70E8FF", "Étoile battante : anneaux et faisceaux",
  cornes="antennes", ailes="raie_pointue", queue="lame", dos="lisse", museau="normal", motif="nebuleuse", extra=["anneaux", "coeur"], veines=30)

# ---------------------------------------------------------------- Hydre : trois têtes
E("Ronceflamme", "5C7A34 E0C880 3C5224 E85C28 F0A030 5C3C24 7C9A44 FFA040", "Trois boutons de rose épineux en feu",
  cornes="aucune", ailes="aucune", queue="flamme", dos="epines", cou="petales", museau="court", motif="rayures", corps=0.9)
E("Marecageon", "4C6448 B8C090 34482F 8CA84C C8A860 7C7050 5C7850 C0E860", "Hydre-grenouille des marais à roseaux",
  cornes="antennes", ailes="aucune", queue="massue", dos="champignons", cou="aucune", museau="large", motif="taches", pattes_l=0.85)
E("HydreDesTourbieres", "3A3C2C 98A060 26281C 80C030 70408C B8B080 4C5038 A8F030", "Crânes moussus et brume verte",
  cornes="courbes", ailes="nageoires", queue="double", dos="bulles", cou="feuilles", museau="crane", motif="taches", extra=["brume"], aile=0.7)
E("Pyroclaste", "4C2420 F08838 301614 FF5818 FFC040 1C1210 803020 FF7820", "Volcan à trois cratères",
  cornes="droites", ailes="aucune", queue="flamme", dos="rochers", cou="flammes", museau="large", motif="uni", extra=["fissures"], veines=32)
E("RoiDesRonces", "34582C D0C878 4C3420 C82850 78B040 6C4828 447038 FF6088", "Roi épineux : couronne et roses",
  cornes="couronne", ailes="feuilles", queue="faux", dos="fleurs", cou="eclats", museau="normal", motif="rayures", extra=["couronne_or"], aile=0.9, corps=1.1)
E("Corrupteur", "241830 804CA0 160E20 B828C8 60E040 A898B8 3C2450 D840F0", "Chair corrompue, un œil de trop par tête",
  cornes="belier", ailes="dechiquetee", queue="double", dos="epines", cou="eclats", museau="long", motif="taches", extra=["trois_yeux", "brume"], aile=0.9)
E("Tempestas", "405078 F0F4FF 2A3858 FFE850 80D0FF E8ECF8 607CB8 B0F0FF", "Trois vents, un seul orage",
  cornes="multiples", ailes="energie", queue="lame", dos="lisse", cou="plumes", museau="normal", motif="degrade", extra=["anneaux"], veines=34)
E("Omniscient", "D8D0F0 FFFFFF 7C68C8 A070FF 70E8FF E8C868 C0B0F0 D0A0FF", "Trois têtes, trois yeux, savoir absolu",
  cornes="croissant", ailes="cristal", queue="cristal", dos="cristaux", cou="aucune", museau="normal", motif="degrade", extra=["trois_yeux", "halo", "coeur"])
E("OmegaDraconis", "100C18 C83048 06040A FF2848 FFFFFF D8D0D0 280C18 FF3858", "Fin de toute chose : noir absolu et rouge sang",
  cornes="multiples", ailes="dechiquetee", queue="faux", dos="plaques", cou="eclats", museau="crane", motif="uni", extra=["anneaux", "fissures", "coeur"], double=True, corps=1.15, aile=1.15, veines=40)

# ---------------------------------------------------------------- Cristallin : géométriques
E("Quartzelle", "F0C8E8 FFFFFF D898D0 FFE0F8 B8E0FF F8F0FF F0D0F0 FFC8F8", "Quartz rose, petite et élégante",
  cornes="droites", ailes="cristal", queue="cristal", dos="cristaux", cou="aucune", museau="court", motif="degrade", corps=0.8, aile=0.8)
E("SabreSable", "E0BC70 F8ECC8 B88840 F0D898 8C5C2C F8E8C0 E8CC88 FFE0A0", "Verre du désert, crocs en sabre",
  cornes="lame", ailes="lames", queue="faux", dos="epines", cou="aucune", museau="long", motif="rayures", extra=["defenses"], corps=0.9)
E("PrismeVivant", "A8E8F0 FFFFFF 60B0E0 F080D0 F8E060 E8FFFF B8F0F8 C0FFFF", "Prisme qui décompose la lumière",
  cornes="multiples", ailes="cristal", queue="cristal", dos="cristaux", cou="aucune", museau="normal", motif="nebuleuse")
E("ArcTonnerre", "3C2C80 F0E8FF 281C58 F8E840 60C8F8 F0E8C0 5C48B8 FFF870", "Cristal de foudre, arc entre les cornes",
  cornes="croissant", ailes="cristal", queue="lame", dos="cristaux", cou="eclats", museau="normal", motif="taches", extra=["anneaux"], veines=34)
E("CurDeGlacier", "70B8E8 F8FFFF 3C78B8 D8F8FF F0709C E8FCFF A0D8F8 FF90B8", "Cœur rose battant dans un glacier bleu",
  cornes="couronne", ailes="cristal", queue="cristal", dos="givre", cou="aucune", museau="normal", motif="degrade", extra=["coeur", "halo"], corps=1.15, aile=1.1)
E("Glitch", "181820 00F0D0 101018 FF2080 00E8F8 F0F0F0 202030 40FFE0", "Corps qui se désagrège en pixels",
  cornes="lame", ailes="energie", queue="lame", dos="plaques", cou="aucune", museau="large", motif="nebuleuse", extra=["glitch", "trois_yeux"])

# ---------------------------------------------------------------- Spectral : ossements et brume, sans pattes arrière
E("Necrodrake", "3C4048 D8D4C0 282C34 60E890 8C98A0 E0DCC8 303840 70FFA0", "Dracoliche : crâne et côtes apparentes",
  cornes="courbes", ailes="dechiquetee", queue="double", dos="epines", cou="aucune", museau="crane", motif="uni", extra=["cotes", "brume"])
E("VoidlingAncien", "1C1430 6C48A8 100A1E A048FF 48C8F0 504070 2C2050 B868FF", "Ancien du vide aux tentacules",
  cornes="antennes", ailes="energie", queue="double", dos="bulles", cou="aucune", museau="large", motif="nebuleuse", extra=["trois_yeux", "brume", "barbillons"])
E("FaucheurPale", "D8DCE0 F8F8F8 A0A8B0 383C48 B0E0E8 F0F0E8 484C58 C0F8FF", "Faucheur blanc à queue-faux et cape",
  cornes="croissant", ailes="dechiquetee", queue="faux", dos="lisse", cou="fourrure", museau="crane", motif="uni", extra=["cape", "cotes"], aile=1.15)
E("SpectreInfini", "4860A8 C8D8FF 304080 80A8FF E0B0FF C8D8FF 5C78C8 A8C8FF", "Fantôme sans fin, anneaux emboîtés",
  cornes="belier", ailes="energie", queue="boucle", dos="lisse", cou="plumes", museau="normal", motif="degrade", extra=["anneaux", "brume", "masque"], aile=1.1)
E("DragonOublie", "54483C A89878 3C3228 786C50 C8A860 98886C 5C5040 FFD890", "Idole oubliée : masque, chaînes et mousse",
  cornes="ramure", ailes="dechiquetee", queue="pointe", dos="feuilles", cou="aucune", museau="crane", motif="taches", extra=["masque", "chaines", "brume"])

# ---------------------------------------------------------------- Astral : élancés, lumière et orbites
E("Nebulor", "38246C F098D0 24164C C858E8 50B8F8 E8C8F8 5038A0 F0A0FF", "Nébuleuse rose et violette",
  cornes="ramure", ailes="energie", queue="plumet", dos="voile", cou="eclats", museau="normal", motif="nebuleuse", extra=["planetes"])
E("Supernova", "F8F0E0 FFD060 C83818 FF7828 FFE070 FFF0C0 FF9840 FFD060", "Étoile qui explose : rayons et cœur blanc",
  cornes="multiples", ailes="energie", queue="flamme", dos="flammes", cou="flammes", museau="normal", motif="degrade", extra=["disque", "coeur"], aile=1.1)
E("Zenith", "FFFCF0 FFFFFF 78B8F0 FFE898 A8D8FF F0C858 E8F4FF FFF8C8", "Midi absolu : blanc, bleu ciel et or",
  cornes="lame", ailes="plumes", queue="eventail", dos="plaques", cou="plumes", museau="long", motif="uni", extra=["halo", "disque"], aile=1.1)
E("ConstellationVivante", "101C48 5878D0 0C1434 90B0FF F8F0C0 D8E4FF 1C2C70 D8E8FF", "Dessin d'étoiles reliées, presque transparent",
  cornes="ramure", ailes="energie", queue="eventail", dos="lisse", cou="aucune", museau="long", motif="uni", extra=["planetes", "halo"], veines=60, double=True)
E("EclipseAbsolue", "0C0A12 F0A838 06050A F8C858 483860 F8D880 1C1428 FFC850", "Lune noire devant un soleil d'or",
  cornes="croissant", ailes="dechiquetee", queue="boucle", dos="lisse", cou="eclats", museau="normal", motif="uni", extra=["disque", "anneaux"], aile=1.15)
E("AlphaDraconis", "F0F0FF FFFFFF C8A040 70A0FF FFD870 F0C850 D0E0FF E0F0FF", "Le premier dragon : toutes les étoiles en lui",
  cornes="multiples", ailes="plumes", queue="eventail", dos="cristaux", cou="plumes", museau="normal", motif="nebuleuse", extra=["halo", "anneaux", "coeur", "couronne_or"], double=True, corps=1.1, aile=1.2, veines=40)

IDS = list(ESPECES)  # ordre = ligne de la texture-palette (ne pas réordonner après l'envoi des modèles)
MATS = ["corps", "ventre", "plaque", "accent", "accent2", "corne", "membrane", "dent", "gueule", "sombre"]
GRILLE = 64  # cellules par côté de la texture-palette

def couleurs(_id):
    return ESPECES[_id]["pal"][:7] + ["F8F4E8", "8C2030", "14101A"]

def neon(_id):
    return ESPECES[_id]["pal"][7]

def cellule(_id, mat, nuance):
    """Cellule (colonne, ligne depuis le haut) : 3 nuances (0 sombre, 1 normale, 2 claire) par matière."""
    k = IDS.index(_id) * len(MATS) * 3 + mat * 3 + nuance
    return k % GRILLE, k // GRILLE

if __name__ == "__main__":
    print(len(ESPECES))
