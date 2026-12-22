-- En-tête des paquets de tools/studio/patch_lignes.py (mode Édition). À exécuter une fois : pose _G.P et _G.N, puis
-- chaque paquet commence par : local P, N, FIN = _G.P, _G.N, _G.FIN  et finit par : return FIN()
local bilan: { string } = {}
local ecrits = 0

local function h(s: string): number
	local b = buffer.fromstring(s)
	local x = 7
	for i = 0, buffer.len(b) - 1 do
		x = (x * 31 + buffer.readu8(b, i)) % 1000000007
	end
	return x
end

local function trouver(chemin: string, creer: boolean?): (Instance?, string)
	local morceaux = string.split(chemin, "/")
	local o: Instance = game:GetService(morceaux[1] :: any)
	for i = 2, #morceaux - 1 do
		local s = o:FindFirstChild(morceaux[i])
		if not s then
			if not creer then
				return nil, morceaux[#morceaux]
			end
			local d = Instance.new("Folder")
			d.Name = morceaux[i]
			d.Parent = o
			s = d
		end
		o = s :: Instance
	end
	return o, morceaux[#morceaux]
end

-- script modifié : blocs { ligne, lignes retirées, empreinte du texte, texte } dans l'ordre du fichier d'origine
_G.P = function(chemin: string, avant: number, apres: number, blocs: { { any } })
	local parent, nom = trouver(chemin)
	local s = parent and parent:FindFirstChild(nom) :: any
	if not s then
		table.insert(bilan, "ABSENT " .. chemin)
		return
	end
	local source = s.Source
	local e = h(source)
	if e == apres then
		table.insert(bilan, "déjà à jour " .. nom)
		return
	elseif e ~= avant then
		table.insert(bilan, "AUTRE VERSION dans Studio : " .. chemin)
		return
	end
	local v = string.split(source, "\n")
	local r: { string } = {}
	local k = 1
	for i, b in blocs do
		if b[4] and h(b[4]) ~= b[3] then
			table.insert(bilan, `BLOC {i} MAL RECOPIÉ (ligne {b[1]}) : {chemin}`)
		end
		while k < b[1] do
			table.insert(r, v[k])
			k += 1
		end
		k += b[2]
		if b[4] then
			for _, l in string.split(b[4], "\n") do
				table.insert(r, l)
			end
		end
	end
	while k <= #v do
		table.insert(r, v[k])
		k += 1
	end
	local neuf = table.concat(r, "\n")
	if h(neuf) ~= apres then
		table.insert(bilan, "REFUSÉ (empreinte différente) : " .. chemin)
		return
	end
	s.Source = neuf
	ecrits += 1
end

-- nouveau script
_G.N = function(chemin: string, classe: string, apres: number, texte: string)
	if h(texte) ~= apres then
		table.insert(bilan, "REFUSÉ (texte mal recopié) : " .. chemin)
		return
	end
	local parent, nom = trouver(chemin, true)
	local s = (parent :: Instance):FindFirstChild(nom) :: any
	if not s then
		s = Instance.new(classe :: any)
		s.Name = nom
		s.Source = texte
		s.Parent = parent
	else
		s.Source = texte
	end
	ecrits += 1
end

_G.FIN = function(): string
	local t = ecrits .. " scripts écrits" .. (if #bilan > 0 then "\n" .. table.concat(bilan, "\n") else "")
	ecrits = 0
	table.clear(bilan)
	return t
end
return "prêt"
