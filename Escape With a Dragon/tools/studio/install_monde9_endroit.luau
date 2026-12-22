-- Audit avant lancement (F78, F79) : remet à l'endroit les maillages de ServerStorage.Monde9Meshes (décor des biomes 1-9).
--
-- Constat : l'import Roblox des FBX fait un demi-tour (x et z changés de signe) ; miroir_fbx_roblox.py n'avait corrigé que
-- x. Chaque maillage restait donc retourné avant/arrière dans sa boîte (relief posé à l'envers : le sanctuaire du biome 1
-- était enterré) et ses faces regardaient vers l'intérieur (décor « creux », rattrapé par un affichage double face).
-- Remède : miroir en Z des sommets et des normales. Les faces regardent dehors sans rien changer d'autre ; seul le relief
-- (« U_Terrain », déjà retourné à l'export) demande aussi l'inversion de ses faces.
--
-- À lancer dans Studio (mode Édition, place privée), une étape à la fois, avec l'autorisation « asset:write » :
--   ETAPE = "envoyer" : crée les maillages corrigés (gratuit, environ 4 minutes, reprend où il s'est arrêté) ;
--   ETAPE = "etat"    : avancement de l'envoi ;
--   ETAPE = "poser"   : remplace les maillages des modèles ; les anciens identifiants vont dans
--                       ServerStorage.ArchivesMonde9.AvantEndroit (rien n'est perdu) ;
--   ETAPE = "annuler" : remet les anciens maillages.
local ETAPE = "etat"

local AssetService = game:GetService("AssetService") :: any
local ServerStorage = game:GetService("ServerStorage")
local A = Enum.MeshAttribute
local source = ServerStorage.Monde9Meshes

-- Maillage corrigé + faut-il l'afficher sur ses deux faces ? (surfaces ouvertes : eau, cascades, dalles, relief)
local function endroit(part: MeshPart): (any, boolean)
	local em = AssetService:CreateEditableMeshAsync((part :: any).MeshContent, { FixedSize = false })
	local relief = part.Name:find("^U_Terrain") ~= nil
	local vs, ns, fs = em:GetVertices(), em:GetNormals(), em:GetFaces()
	local v, n = em:BatchGetValues(vs), em:BatchGetValues(ns)
	for i, q in v do
		v[i] = Vector3.new(q.X, q.Y, -q.Z)
	end
	for i, q in n do
		n[i] = if relief then Vector3.new(q.X, q.Y, -q.Z) else Vector3.new(-q.X, -q.Y, q.Z)
	end
	em:BatchSetValues(vs, v)
	em:BatchSetValues(ns, n)
	if relief then
		for _, a in { A.Vertex, A.Normal, A.UV, A.Color } do
			local coins = em:BatchGetFaceAttributes(a, fs)
			for _, l in coins do
				l[1], l[3] = l[3], l[1]
			end
			em:BatchSetFaceAttributes(fs, coins)
		end
		return em, true
	end
	-- morceaux reliés entre eux, puis arêtes sans vis-à-vis (surface ouverte) et volume signé (morceau retourné)
	local parCle, nb, id, pos, par = {}, 0, {}, {}, {}
	for i, q in v do
		local cle = (math.round(q.X * 40) * 262144 + math.round(q.Y * 40)) * 262144 + math.round(q.Z * 40)
		if not parCle[cle] then
			nb += 1
			parCle[cle] = nb
			par[nb] = nb
		end
		id[vs[i]] = parCle[cle]
		pos[vs[i]] = q
	end
	local function racine(x: number): number
		while par[x] ~= x do
			par[x] = par[par[x]]
			x = par[x]
		end
		return x
	end
	local coins, arete, ouvert, volume = em:BatchGetFaceAttributes(A.Vertex, fs), {}, {}, {}
	for _, l in coins do
		local a, b, c = id[l[1]], id[l[2]], id[l[3]]
		if a ~= b and b ~= c and a ~= c then
			par[racine(a)] = racine(b)
			par[racine(b)] = racine(c)
			for _, e in { { a, b }, { b, c }, { c, a } } do
				local cle = e[1] * 1048576 + e[2]
				arete[cle] = (arete[cle] or 0) + 1
			end
		end
	end
	for cle, k in arete do
		local a, b = cle // 1048576, cle % 1048576
		if (arete[b * 1048576 + a] or 0) ~= k then
			ouvert[racine(a)] = true
		end
	end
	for _, l in coins do
		local r = racine(id[l[1]])
		volume[r] = (volume[r] or 0) + pos[l[1]]:Dot(pos[l[2]]:Cross(pos[l[3]])) / 6
	end
	for r, x in volume do
		if ouvert[r] or x < 0 then
			return em, true
		end
	end
	return em, false
end

local function modeles(): { MeshPart }
	local l = {}
	for _, p in source:GetDescendants() do
		if p:IsA("MeshPart") and p.Parent ~= source:FindFirstChild("Coutures") then -- parois : déjà à l'endroit
			table.insert(l, p)
		end
	end
	return l
end

-- identifiant corrigé d'un maillage (attribut « Endroit2 » sur le modèle tant que l'étape « poser » n'est pas faite)
local function envoyer(p: MeshPart): (string, boolean)
	local em, deux = endroit(p)
	local titre = string.format("Decor %s %s", (p.Parent :: Instance).Name:match("%d+") or "", (p.Name:gsub("_", " ")))
	for _ = 1, 8 do
		local ok, r = pcall(function()
			return AssetService:CreatePlatformContentAsync(em, Enum.AssetType.Mesh, { Name = titre })
		end)
		if ok then
			em:Destroy()
			return tostring(r.Uri):match("%d+") :: string, deux
		elseif typeof(r) == "table" and r.Code == "RateLimited" then
			task.wait((r.RetryAfter or 20) + 1)
		elseif typeof(r) == "table" and r.Code == "UploadFailed" and r.Retryable then
			task.wait(3)
		else
			em:Destroy()
			error(if typeof(r) == "table" then r.Code .. " " .. r.Message else tostring(r), 0)
		end
	end
	error("trop d'essais", 0)
end

-- change le maillage d'un modèle en gardant sa taille et ses réglages
local function changer(p: MeshPart, id: string, deux: boolean)
	local taille, avant = p.Size, (p :: any).MeshSize
	local neuf = AssetService:CreateMeshPartAsync(
		(Content :: any).fromUri("rbxassetid://" .. id),
		{ CollisionFidelity = p.CollisionFidelity, RenderFidelity = p.RenderFidelity }
	)
	if (neuf.MeshSize - avant).Magnitude > 0.02 * avant.Magnitude then
		error("taille différente : " .. p:GetFullName(), 0)
	end
	p:ApplyMesh(neuf)
	p.Size = taille;
	(p :: any).DoubleSided = deux
end

-- exécute `faire` sur une liste, plusieurs à la fois ; rend les erreurs
local function enParallele(liste: { any }, combien: number, faire: (any) -> ()): { string }
	local i, actifs, erreurs = 0, combien, {}
	for _ = 1, combien do
		task.spawn(function()
			while true do
				i += 1
				local x = liste[i]
				if x == nil then
					break
				end
				local ok, e = pcall(faire, x)
				if not ok then
					table.insert(erreurs, tostring(e))
				end
				task.wait()
			end
			actifs -= 1
		end)
	end
	repeat
		task.wait(0.2)
	until actifs == 0
	return erreurs
end

local function archives(): Instance
	local a = ServerStorage:FindFirstChild("ArchivesMonde9") or Instance.new("Folder")
	a.Name = "ArchivesMonde9"
	a.Parent = ServerStorage
	local f = a:FindFirstChild("AvantEndroit") or Instance.new("Folder")
	f.Name = "AvantEndroit"
	f.Parent = a
	return f
end

local function cle(nom: string): string -- un nom d'attribut n'accepte pas le point
	return (nom:gsub("%.", "__pt__"))
end

if ETAPE == "envoyer" then
	local reste = {}
	for _, p in modeles() do
		if not p:GetAttribute("Endroit2") then
			table.insert(reste, p)
		end
	end
	task.spawn(enParallele, reste, 6, function(p)
		local id, deux = envoyer(p)
		p:SetAttribute("Endroit2", id)
		p:SetAttribute("DeuxFaces", deux)
	end)
	return "envoi lancé : " .. #reste .. " maillages"
elseif ETAPE == "poser" then
	local faits = 0
	local arch = archives()
	local erreurs = enParallele(modeles(), 8, function(p)
		local id = p:GetAttribute("Endroit2")
		if not id then
			error("pas envoyé : " .. p:GetFullName(), 0)
		end
		local conf = arch:FindFirstChild(p.Parent.Name) or Instance.new("Configuration")
		conf.Name = p.Parent.Name
		conf.Parent = arch
		local ancien = p.MeshId:match("%d+")
		if ancien ~= id then
			changer(p, id, p:GetAttribute("DeuxFaces") == true)
			conf:SetAttribute(cle(p.Name), ancien)
		end
		faits += 1
	end)
	if #erreurs == 0 then
		for _, p in modeles() do
			p:SetAttribute("Endroit2", nil)
			p:SetAttribute("DeuxFaces", nil)
		end
		source:SetAttribute("Endroit", true) -- lu par Monde9.style : la double face est déjà réglée pièce par pièce
	end
	return string.format("%d maillages posés, %d erreurs %s", faits, #erreurs, table.concat(erreurs, " | "))
elseif ETAPE == "annuler" then
	local erreurs = enParallele(modeles(), 8, function(p)
		local conf = archives():FindFirstChild(p.Parent.Name)
		local ancien = conf and conf:GetAttribute(cle(p.Name))
		if ancien then
			p:SetAttribute("Endroit2", p.MeshId:match("%d+"))
			p:SetAttribute("DeuxFaces", p.DoubleSided)
			changer(p, ancien, true)
		end
	end)
	source:SetAttribute("Endroit", nil)
	return string.format("anciens maillages remis, %d erreurs", #erreurs)
end
local faits, total, deux = 0, 0, 0
for _, p in modeles() do
	total += 1
	if p:GetAttribute("Endroit2") or source:GetAttribute("Endroit") then
		faits += 1
	end
	if p:GetAttribute("DeuxFaces") or (p :: any).DoubleSided then
		deux += 1
	end
end
return string.format(
	"%d/%d maillages corrigés · %d à deux faces · posés : %s",
	faits,
	total,
	deux,
	tostring(source:GetAttribute("Endroit") == true)
)
