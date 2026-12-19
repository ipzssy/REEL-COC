-- V324 (brief §11) : installe l'entrée de base en crâne de dragon (blender/v324/entree_crane/EntreeCrane.fbx) dans
-- ReplicatedStorage.Assets.EntreeCrane. WorldBuilder.buildBaseV312 la pose à la porte de chaque base (nom du
-- propriétaire sur la Plaque, variantes de Renaissance 1/3/6). Sans ce modèle, la porte V312 reste inchangée.
-- Échelle : l'envoi est normalisé à 2048 unités de large ; le modèle Blender mesure 38,54 studs BRUTS (la base est
-- ensuite réduite ×0,8 par EchelleBase avec tout le reste). Origine = sol au centre de l'ouverture, avant = −Z.
-- À exécuter en mode Édition, dans la place PRIVÉE. Ré-exécutable. Aucune collision (la porte V312 invisible les garde).
local RS = game:GetService("ReplicatedStorage")
local MODELE = 101491550237175 -- v2 (crâne à mâchoires, 2026-12-19) ; v1 conservée : 134249324156690
local LARGEUR_BRUTE = 38.31 -- v1 : 38,54

local OS = Color3.fromRGB(214, 200, 172)
local IVOIRE = Color3.fromRGB(236, 226, 200)
local OR = Color3.fromRGB(232, 182, 72)
local RUNE = Color3.fromRGB(255, 176, 70)
local REGLAGES = {
	Crane = { Enum.Material.Limestone, OS },
	Cornes = { Enum.Material.Limestone, IVOIRE },
	Dents = { Enum.Material.Marble, IVOIRE },
	Yeux = { Enum.Material.Neon, RUNE },
	Runes = { Enum.Material.Neon, RUNE },
	Plaque = { Enum.Material.Slate, Color3.fromRGB(180, 170, 150) },
	Variante1_CornesOr = { Enum.Material.Foil, OR },
	Variante2_Runes = { Enum.Material.Neon, RUNE },
	Variante3_Couronne = { Enum.Material.Foil, OR },
	Variante3_Gemme = { Enum.Material.Neon, Color3.fromRGB(120, 220, 255) },
}

local assets = RS:FindFirstChild("Assets") or Instance.new("Folder")
assets.Name = "Assets"
assets.Parent = RS
local lot = game:GetObjects("rbxassetid://" .. MODELE)[1]
local m = Instance.new("Model")
m.Name = "EntreeCrane"
local n = 0
for _, d in lot:GetDescendants() do
	if d:IsA("MeshPart") then
		local r = REGLAGES[d.Name]
		if r then
			d.Material, d.Color = r[1], r[2]
		end
		d.CastShadow = d.Material ~= Enum.Material.Neon
		d.Anchored = true
		d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
		d.Parent = m
		n += 1
	end
end
lot:Destroy()
m.WorldPivot = CFrame.new()
m:ScaleTo(LARGEUR_BRUTE / 2048)
m:SetAttribute("Provisoire", true)
-- l'installation précédente est CONSERVÉE (renommée), jamais détruite
local ancien = assets:FindFirstChild("EntreeCrane")
if ancien then
	local garde = assets:FindFirstChild("EntreeCrane_precedente")
	if garde then
		garde:Destroy()
	end
	ancien.Name = "EntreeCrane_precedente"
end
m.Parent = assets
local _, taille = m:GetBoundingBox()
return string.format("EntreeCrane installée : %d pièces, taille %s", n, tostring(taille))
