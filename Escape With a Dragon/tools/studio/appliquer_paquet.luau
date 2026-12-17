-- Applique dans Studio (mode Édition) un paquet construit par tools/studio/paquet_sync.py et envoyé sur Roblox.
-- Remplacer PAQUET par l'id du modèle (ou le passer en tête du code). Chaque enfant du paquet est nommé par son chemin
-- « Service|Dossier|...|Nom » : le script correspondant est créé au besoin, sa Source remplacée.
local PAQUET = 0 -- remplacer par l'id du modèle (tools/studio/.paquet_id, non versionné)
local RACINES = {
	ReplicatedStorage = game:GetService("ReplicatedStorage"),
	ServerScriptService = game:GetService("ServerScriptService"),
	StarterPlayer = game:GetService("StarterPlayer"),
}
local paquet = game:GetObjects("rbxassetid://" .. PAQUET)[1]
local n, faits = 0, {}
for _, src in paquet:GetChildren() do
	if src:IsA("LuaSourceContainer") then
		local parts = string.split(src.Name, "|")
		local p: Instance = assert(RACINES[parts[1]], parts[1])
		for i = 2, #parts - 1 do
			local f = p:FindFirstChild(parts[i])
			if not f then
				f = Instance.new("Folder")
				f.Name = parts[i]
				f.Parent = p
			end
			p = f
		end
		local nom = parts[#parts]
		local s = p:FindFirstChild(nom)
		if not s then
			s = Instance.new(src.ClassName)
			s.Name = nom
			s.Parent = p
		end
		(s :: any).Source = (src :: any).Source
		n += 1
		table.insert(faits, nom)
	end
end
paquet:Destroy()
game:GetService("ChangeHistoryService"):SetWaypoint("Paquet de synchronisation " .. PAQUET)
return n .. " scripts : " .. table.concat(faits, ", ")
