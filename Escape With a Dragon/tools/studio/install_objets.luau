-- Installe les objets 3D de la phase 7 (blender/scripts/objets_phase7.py) dans ReplicatedStorage.Assets.Objets, et les
-- palettes des mutations (blender/scripts/accroches.py) dans ReplicatedStorage.Assets.Mutations.
-- À exécuter dans Studio en mode Édition. Ré-exécutable. Données DIMS recopiées de blender/objets_v7/Objets.json.
local RS = game:GetService("ReplicatedStorage")
local LOT = 134875411022018
local PALETTE = { 96053753711238, 93133547922789, 93901869679125 } -- couleur, rugosité, métal
local DIMS = {
	Selle_Cuir = { c = Vector3.new(-0.0, 0.37, 0.2114), t = Vector3.new(2.93, 1.76, 3.2029) },
	Harnais_Cuir = { c = Vector3.new(-0.0, -1.0059, 0.0), t = Vector3.new(2.4377, 2.1982, 2.1) },
	Selle_Voltige = { c = Vector3.new(-0.0, 0.6954, 0.4386), t = Vector3.new(3.94, 1.5091, 3.7227) },
	Harnais_Voltige = { c = Vector3.new(-0.0, -1.0059, 0.0), t = Vector3.new(2.4377, 2.1982, 1.9) },
	Selle_Ondine = { c = Vector3.new(-0.0, 0.8755, 0.0258), t = Vector3.new(2.1158, 1.8759, 2.6754) },
	Harnais_Ondine = { c = Vector3.new(-0.0, -1.0059, 0.0), t = Vector3.new(2.4377, 2.1982, 2.1) },
	Selle_Course = { c = Vector3.new(-0.0, 0.6585, -0.015), t = Vector3.new(2.02, 1.423, 3.47) },
	Harnais_Course = { c = Vector3.new(-0.0, -1.0059, 0.0), t = Vector3.new(2.4377, 2.1982, 1.84) },
	Selle_Royale = { c = Vector3.new(-0.0, 1.4279, 0.0976), t = Vector3.new(2.3904, 2.9842, 2.8266) },
	Harnais_Royale = { c = Vector3.new(-0.0, -1.0059, 0.0), t = Vector3.new(2.4377, 2.1982, 2.7) },
	Station = { c = Vector3.new(-0.0, 4.2492, 0.0), t = Vector3.new(25.8, 8.4984, 10.2) },
	Station_Lueur = { c = Vector3.new(-0.0, 2.3325, 0.0), t = Vector3.new(23.64, 3.535, 7.84) },
	Station_Coeur = { c = Vector3.new(-0.0237, 3.8, 0.0237), t = Vector3.new(1.8407, 3.6, 1.8407) },
	Station_Anneau = { c = Vector3.new(-0.0, 4.0, 0.0), t = Vector3.new(5.5495, 0.478, 5.5495) },
	Orn_Couronne = { c = Vector3.new(-0.0, 0.37, 0.0), t = Vector3.new(1.2428, 0.76, 1.2428) },
	Orn_Lingot = { c = Vector3.new(-0.0, 0.35, 0.2), t = Vector3.new(0.6, 0.9, 0.7) },
	Orn_Diamants = { c = Vector3.new(-0.001, 0.4794, 0.0543), t = Vector3.new(0.8159, 1.3411, 0.6856) },
	Orn_Plume = { c = Vector3.new(-0.0, 0.575, 0.225), t = Vector3.new(0.8, 1.35, 0.45) },
	Orn_Cloques = { c = Vector3.new(0.0057, 0.1, -0.0205), t = Vector3.new(0.9685, 0.6, 0.8742) },
	Orn_Etoile = { c = Vector3.new(-0.0, 0.0, 0.0), t = Vector3.new(1.0, 1.4, 0.3141) },
	Orn_Planete = { c = Vector3.new(-0.0, 0.0, 0.0), t = Vector3.new(1.6157, 0.84, 1.7082) },
	Orn_Flamme = { c = Vector3.new(-0.0, 0.5699, 0.2449), t = Vector3.new(0.7711, 1.5131, 0.8895) },
	Orn_Chaine = { c = Vector3.new(-0.0, -0.6, 0.0), t = Vector3.new(0.425, 1.625, 0.425) },
	Orn_Halo = { c = Vector3.new(-0.0, 0.0, -0.018), t = Vector3.new(3.0, 2.5981, 0.176) },
}
-- couleur des 92 espèces, couleur de Braisillon, rugosité, métal, lueur, force de la lueur
local LISSE, BRUT, VERRE, METAL, SEMI = 72852869832291, nil, 76657353599603, 99664138314394, 110906475834202
local MUTATIONS = {
	Or = { 133843967305682, 137120423726952, LISSE, METAL },
	Diamant = { 73187376312181, 79101008183094, VERRE, SEMI },
	ArcEnCiel = { 96127126549987, 121776335319101, LISSE, SEMI },
	Radioactif = { 114775295520475, 116282358823688, BRUT, nil, 105081073916178, 1.5 },
	Galactique = { 102308063330139, 111910949363544, LISSE, SEMI, 118425641329223, 1.6 },
	Spectral = { 123242823855253, 127322563748579, BRUT, nil },
	Astral = { 88412393119108, 103315087195779, LISSE, METAL, 71302896549423, 1.2 },
}
local function uri(id): string
	return if id then "rbxassetid://" .. id else ""
end
local function dossier(nom: string): Folder
	local f = RS.Assets:FindFirstChild(nom)
	if f then
		f:Destroy()
	end
	local n = Instance.new("Folder")
	n.Name = nom
	n.Parent = RS.Assets
	return n
end

local objets = dossier("Objets")
local lot = game:GetObjects(uri(LOT))[1]
local n = 0
for _, p in lot:GetDescendants() do
	local d = p:IsA("MeshPart") and DIMS[p.Name]
	if d then
		p:ClearAllChildren()
		p.Size = d.t
		p.CFrame = CFrame.new(d.c)
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.CastShadow = p.Name == "Station"
		p:SetAttribute("Centre", d.c)
		p:SetAttribute("Taille", d.t)
		p.Color = Color3.new(1, 1, 1)
		if p.Name:find("_Lueur") or p.Name:find("_Coeur") then
			p.Material = Enum.Material.Neon
		elseif not table.find({ "Orn_Diamants", "Orn_Plume", "Orn_Cloques", "Orn_Etoile", "Orn_Flamme" }, p.Name) then
			local sa = Instance.new("SurfaceAppearance")
			sa.ColorMap, sa.RoughnessMap, sa.MetalnessMap = uri(PALETTE[1]), uri(PALETTE[2]), uri(PALETTE[3])
			sa.Parent = p
		end
		p.Parent = objets
		n += 1
	end
end
lot:Destroy()

local muts = dossier("Mutations")
for nom, m in MUTATIONS do
	local f = Instance.new("Folder")
	f.Name = nom
	for i, cle in { "Palette", "Braisillon" } do
		local sa = Instance.new("SurfaceAppearance")
		sa.Name = cle
		sa.ColorMap, sa.RoughnessMap, sa.MetalnessMap = uri(m[i]), uri(m[3]), uri(m[4])
		if m[5] and i == 1 then
			sa.EmissiveMaskContent = Content.fromUri(uri(m[5]))
			sa.EmissiveStrength = m[6]
		end
		if nom == "Spectral" then -- corps de fantôme : teinté et réellement translucide
			sa.Color = Color3.fromRGB(90, 190, 225)
			sa.AlphaMode = Enum.AlphaMode.Transparency
		elseif nom == "Astral" then -- ivoire chaud, distinct du Diamant
			sa.Color = Color3.fromRGB(255, 226, 178)
		end
		sa.Parent = f
	end
	f.Parent = muts
end
return n .. " objets, " .. #muts:GetChildren() .. " mutations"
