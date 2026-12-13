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
	Biome04 = 80546842852645,
	Biome05 = 93523711960112,
	Biome06 = 102369186448424,
}
return Monde9Assets
