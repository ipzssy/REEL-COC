--!strict
-- CQ V6 lot 2 : Models téléversés (Open Cloud, gratuit, compte créateur) pour le décor des maquettes V2.
-- Un Model par biome (blender/exports/monde9/biome<i>/Biome<ii>_Tout_RBX.fbx, pré-inversé en X). Ses MeshParts sont importés dans
-- ServerStorage.Monde9Meshes.Biome<ii> (enregistré avec la place) : Monde9 les y lit, sans requête au démarrage.
-- MeshParts importés avec CollisionFidelity = Box (décor sans collision). Orientation : FBX pré-inversé en X, faces du terrain retournées (blender/scripts/monde9/miroir_fbx_roblox.py).
-- Trace seulement : ces ids servent à réimporter (InsertService:LoadAsset) si le dossier est perdu.
local Monde9Assets: { [string]: number } = {
	-- CQ V10 : sols de chemin propres à chaque biome, relief creusé sous l'eau (4) et la lave (6), glace en verre (5),
	-- nuages d'orage (7), arches variées (8), vert doux et palais agrandi (9). Versions précédentes archivées dans
	-- ServerStorage.ArchivesMonde9 (Biome0X_avantCQ10). Ids CQ V8 : B1 82399290936214, B2 106048116060111,
	-- B3 106469475403982, B4 87197643666432, B5 109975367804097, B6 134742340238974, B7 74334462288515,
	-- B8 92726542008314, B9 87255524702893.
	-- CQ V10 lot 2 : biomes 4-9 corrigés (eau du marais, chemins du volcan et du cristal, roches variées, Céleste sans
	-- pierres orange, flèches du palais, exports reproductibles). Ids du lot 1 : B4 102290023243891, B5 106759446865809,
	-- B6 85762603171444, B7 119350491570345, B8 133288731419857, B9 109202182399692 (archives : Biome0X_CQ10lot1).
	Biome01 = 127262277725669,
	Biome02 = 96219233966698,
	Biome03 = 100081998952608,
	Biome04 = 112512591988883,
	Biome05 = 115841497546209,
	Biome06 = 134708283900482,
	Biome07 = 131785737437302,
	Biome08 = 105248436556967,
	Biome09 = 72602526997857,
}
return Monde9Assets
