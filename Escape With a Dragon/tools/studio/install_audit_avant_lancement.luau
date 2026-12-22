-- Audit avant lancement : réglages propres à la place (mode Édition), à refaire si la place est reconstruite.
-- 1. F58 : palettes de mutation des deux dragons sculptés. Relief et rugosité d'origine, AUCUNE couleur peinte : la
--    couleur vient de ModelFactory (TEINTE_VARIANTE). La palette commune dessinait un damier sur leur dépliage.
-- 2. F24 : ancien comparatif de modèles posé dans Workspace, rangé dans ServerStorage.EssaisMCP (rien n'est supprimé).
-- Relançable sans risque : met à jour ce qui existe déjà.
local VARIANTES = {
	Voltrave_Fulguraile = { N = "rbxassetid://88736370688148", R = "rbxassetid://109820218946503" },
	Brindeflamme_BraiseMalicieuseV2 = { N = "rbxassetid://93602846155629", R = "rbxassetid://72425922490958" },
}
local bilan = {}
local mutations = game.ReplicatedStorage.Assets.Mutations
for _, dossier in mutations:GetChildren() do
	for nom, cartes in VARIANTES do
		local sa = dossier:FindFirstChild(nom)
		if not sa then
			sa = Instance.new("SurfaceAppearance")
			sa.Name = nom
		end
		sa.ColorMap = ""
		sa.NormalMap = cartes.N
		sa.RoughnessMap = cartes.R
		sa.AlphaMode = Enum.AlphaMode.Overlay
		sa.Parent = dossier
	end
	table.insert(bilan, dossier.Name .. " " .. #dossier:GetChildren())
end
local comparatif = workspace:FindFirstChild("ComparatifTripo")
if comparatif then
	local range = game.ServerStorage:FindFirstChild("EssaisMCP")
	if not range then
		range = Instance.new("Folder")
		range.Name = "EssaisMCP"
		range.Parent = game.ServerStorage
	end
	comparatif.Parent = range
	table.insert(bilan, "ComparatifTripo rangé")
end
return table.concat(bilan, " · ")
