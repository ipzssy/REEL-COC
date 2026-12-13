--!strict
-- CQ V6 lot 2 : Models téléversés (Open Cloud, gratuit, compte créateur) pour le décor des maquettes V2.
-- Un Model par biome (blender/exports/monde9/biome<i>/Biome<ii>_Tout_RBX.fbx, pré-inversé en X). Ses MeshParts sont importés dans
-- ServerStorage.Monde9Meshes.Biome<ii> (enregistré avec la place) : Monde9 les y lit, sans requête au démarrage.
-- Orientation : FBX pré-inversé en X, faces du terrain retournées (blender/scripts/monde9/miroir_fbx_roblox.py).
-- Trace seulement : ces ids servent à réimporter (InsertService:LoadAsset) si le dossier est perdu.
local Monde9Assets: { [string]: number } = {
	Biome01 = 124944798463842,
	Biome02 = 98539706212970,
	Biome03 = 80330081354501,
}
return Monde9Assets
