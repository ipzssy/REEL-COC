-- Lecture seule : inventaire d'une place ouverte, pour comparer la place privée (cloud) et la copie .rbxl restaurée.
-- Même résultat attendu dans les deux cas (hors les 4 scripts si le report a déjà été fait d'un côté).
local function empreinte(s)
	s = string.gsub(s, "\r", "")
	local h = 0
	for i = 1, #s do
		h = (h * 131 + string.byte(s, i)) % 1000000007
	end
	return #s, h
end
local lignes = {}
for _, nom in
	{
		"Workspace",
		"ReplicatedStorage",
		"ServerScriptService",
		"ServerStorage",
		"StarterPlayer",
		"StarterGui",
		"Lighting",
		"SoundService",
	}
do
	local svc = game:GetService(nom)
	local n, scripts, octets, hh, maillages = 0, 0, 0, 0, 0
	for _, d in svc:GetDescendants() do
		n += 1
		if d:IsA("LuaSourceContainer") then
			scripts += 1
			local l, h = empreinte(d.Source)
			octets += l
			hh = (hh + h) % 1000000007
		elseif d:IsA("MeshPart") then
			maillages += 1
		end
	end
	table.insert(
		lignes,
		string.format(
			"%-20s objets %7d  scripts %4d  code %8d o  empreinte %10d  MeshParts %5d",
			nom,
			n,
			scripts,
			octets,
			hh,
			maillages
		)
	)
end
table.insert(lignes, "PlaceVersion " .. tostring(game.PlaceVersion) .. "  PlaceId " .. tostring(game.PlaceId))
return table.concat(lignes, "\n")
