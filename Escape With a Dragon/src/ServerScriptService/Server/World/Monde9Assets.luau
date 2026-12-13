--!strict
-- CQ V6 lot 2 : Models téléversés (Open Cloud, gratuit, compte créateur) pour le décor des maquettes V2.
-- Un Model par biome (blender/exports/monde9/biome<i>/Biome<ii>_Tout_RBX.fbx, pré-inversé en X). Ses MeshParts sont importés dans
-- ServerStorage.Monde9Meshes.Biome<ii> (enregistré avec la place) : Monde9 les y lit, sans requête au démarrage.
-- MeshParts importés avec CollisionFidelity = Box (décor sans collision). Orientation : FBX pré-inversé en X, faces du terrain retournées (blender/scripts/monde9/miroir_fbx_roblox.py).
-- Trace seulement : ces ids servent à réimporter (InsertService:LoadAsset) si le dossier est perdu.
local Monde9Assets: { [string]: number } = {
	-- CQ V7 : avec versions allégées « L_… » (niveaux de détail) ; versions V6 archivées dans ServerStorage.ArchivesMonde9
	Biome01 = 82399290936214,
	Biome02 = 106048116060111,
	Biome03 = 106469475403982,
	-- CQ V8 : biomes 4-6 corrigés (eau du marais, aurore en voiles, lave lumineuse), biomes 7-9 construits.
	-- Versions V7 des biomes 4-6 : 80546842852645, 93523711960112, 102369186448424 (archivées dans ServerStorage.ArchivesMonde9).
	Biome04 = 87197643666432,
	Biome05 = 109975367804097,
	Biome06 = 134742340238974,
	Biome07 = 74334462288515,
	Biome08 = 92726542008314,
	Biome09 = 87255524702893,
}
return Monde9Assets
