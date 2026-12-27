--!nocheck
-- Lot 26 (F484) : fondu du sol aux frontières des biomes, fait dans Studio (mode Édition) APRÈS les lots 23 à 25.
-- Le sol changeait de couleur d'un coup, sur une ligne droite, à huit frontières sur onze : sable contre vase, vase contre
-- neige, nuages contre vase, rose contre bleu nuit... Les deux reliefs se rejoignent maintenant sur une teinte commune, par
-- un fondu irrégulier de 10 à 24 studs de chaque côté. Couleurs des sommets seulement : ni forme, ni collision, ni décor.
-- Les biomes 10 à 12 reprennent les reliefs des biomes 4, 8 et 9 : ils reçoivent chacun leur copie (« <nom>_blanc », que
-- Monde9.apply choisit déjà pour eux), sinon le fondu du marais vers la neige se verrait aussi dans les terres corrompues.
-- Rejouable : un relief déjà fondu (attribut « Retouche6 ») est laissé tel quel ; l'identifiant d'avant est rangé sous
-- « <nom>__6 ». ETAPE = "annuler" remet les reliefs d'avant et retire les trois copies.
-- Essayé hors Studio par tools/apercu/biomes.luau ; écarts de couleur mesurés par tools/apercu/frontieres.py.
local ETAPE = "fondre"
local AssetService = game:GetService("AssetService")
local source = game:GetService("ServerStorage").Monde9Meshes
local arch = game:GetService("ServerStorage").ArchivesMonde9.AvantRetouche -- créé par les lots d'avant

-- relief de chaque maquette : hauteur du centre, largeur, hauteur (mêmes valeurs que install_monde9_retouches.luau) ;
-- Monde9.apply l'étire à 260,4 studs de long
local RELIEF = {
	{ 47.81, 841.203, 95.62 },
	{ 58.376, 841.313, 116.753 },
	{ 60.077, 841.325, 120.153 },
	{ 48.727, 841.615, 101.855 },
	{ 72.382, 841.275, 144.763 },
	{ 61.455, 841.513, 126.11 },
	{ 63.48, 841.241, 126.959 },
	{ 80.747, 841.31, 161.494 },
	{ 52.408, 841.72, 104.815 },
}
local LONGUEUR = 260.4
local SOURCE = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 4, 8, 9 }
-- couleur que Monde9.apply donne à la pièce, multipliée par celle des sommets (REGLAGES ; GameConfig pour les biomes 11 et 12)
local TEINTE = {
	[9] = Color3.fromRGB(226, 230, 241),
	[10] = Color3.new(1, 0.64, 1),
	[11] = Color3.new(0.36, 0.34, 0.62),
	[12] = Color3.new(0.46, 0.43, 0.86),
}
local BLANC = Color3.new(1, 1, 1)
-- frontière k : entre les biomes k et k + 1. 1-2, 2-3 et 7-8 sont déjà fondues dans les maquettes
local FRONTIERES = { 3, 4, 5, 6, 8, 9, 10, 11 }

local function publier(em, titre: string, essai: number): string
	local ok, r = pcall(function()
		return AssetService:CreatePlatformContentAsync(em, Enum.AssetType.Mesh, { Name = titre })
	end)
	if ok then
		return tostring(r.Uri):match("%d+") :: string
	elseif essai == 8 or typeof(r) ~= "table" or (r.Code ~= "RateLimited" and r.Code ~= "UploadFailed") then
		error(if typeof(r) == "table" then r.Code .. " " .. r.Message else tostring(r), 0)
	end
	task.wait((r.RetryAfter or 3) + 1) -- trop d'envois, ou « 500 » passager du serveur : on recommence
	return publier(em, titre, essai + 1)
end

local function pieceDe(b: number): MeshPart
	local s = SOURCE[b]
	return source[string.format("Biome%02d", s)]:FindFirstChild("U_Terrain" .. s .. "_vc", true)
end
local function fois(c: Color3, t: Color3): Color3
	return Color3.new(c.R * t.R, c.G * t.G, c.B * t.B)
end

-- relief du biome b avant fondu : chaque sommet n'a qu'une couleur ; couleurs lues comme on les voit (teinte comprise)
local function ouvrir(b: number)
	local p, r = pieceDe(b), RELIEF[SOURCE[b]]
	local avant = arch:GetAttribute(p.Name .. "__6")
	local contenu = if avant then Content.fromUri("rbxassetid://" .. avant) else p.MeshContent
	local em = AssetService:CreateEditableMeshAsync(contenu, { FixedSize = false })
	local taille = p.MeshSize
	local o = { b = b, em = em, faces = em:GetFaces(), points = {}, teinte = TEINTE[b] or BLANC, nord = {}, sud = {} }
	o.coins = em:BatchGetFaceAttributes(Enum.MeshAttribute.Vertex, o.faces)
	o.couleurs = em:BatchGetFaceAttributes(Enum.MeshAttribute.Color, o.faces)
	local vues = {}
	for i, coins in o.coins do
		for k, s in coins do
			local id = o.couleurs[i][k]
			vues[id] = vues[id] or fois(em:GetColor(id), o.teinte)
			if not o.points[s] then
				local q = em:GetPosition(s)
				o.points[s] = {
					x = q.X * r[2] / taille.X,
					y = r[1] + q.Y * r[3] / taille.Y,
					z = q.Z * LONGUEUR / taille.Z,
					c = vues[id],
				}
			end
		end
	end
	-- bords : colonnes triées ; dans un repli, le point le plus haut (celui qu'on voit)
	for cote, l in { [1] = o.nord, [-1] = o.sud } do
		local colonnes = {}
		for _, q in o.points do
			if q.z * cote > LONGUEUR / 2 - 1.5 then
				local x = math.round(q.x * 4)
				if not colonnes[x] or colonnes[x].y < q.y then
					colonnes[x] = q
				end
			end
		end
		for _, q in colonnes do
			table.insert(l, q)
		end
		table.sort(l, function(u, v)
			return u.x < v.x
		end)
	end
	return o
end

-- hauteur et couleur d'un bord à l'abscisse x
local function auBord(l, x: number): (number, Color3)
	if x <= l[1].x then
		return l[1].y, l[1].c
	end
	for k = 2, #l do
		if l[k].x >= x then
			local u, v = l[k - 1], l[k]
			local t = (x - u.x) / math.max(1e-6, v.x - u.x)
			return u.y + (v.y - u.y) * t, u.c:Lerp(v.c, t)
		end
	end
	return l[#l].y, l[#l].c
end

-- teinte commune des deux bords de la frontière k, et force du fondu : nulle là où une falaise domine l'autre biome
local function commune(k: number, nord, sud, x: number): (Color3, number)
	local ya, ca = auBord(nord.sud, x)
	local yb, cb = auBord(sud.nord, x)
	local c = ca:Lerp(cb, 0.5 + 0.35 * math.clamp(1.6 * math.noise(x / 23, k * 7.3), -1, 1))
	-- un sommet blanc ne dépasse pas la teinte de sa pièce : la nuit du biome 11 borne la teinte commune
	local a, b = nord.teinte, sud.teinte
	c = Color3.new(math.min(c.R, a.R, b.R), math.min(c.G, a.G, b.G), math.min(c.B, a.B, b.B))
	return c, math.clamp(1 - (math.abs(ya - yb) - 0.6) / 3, 0, 1)
end

local etat = { faites = {}, erreurs = {} }
_G.LOT26 = etat -- à relire si l'appel expire avant la fin
local copies = { [10] = true, [11] = true, [12] = true }

if ETAPE == "annuler" then
	for b = 1, 12 do
		local p = pieceDe(b)
		local copie, id = p.Parent:FindFirstChild(p.Name .. "_blanc"), arch:GetAttribute(p.Name .. "__6")
		if copies[b] and copie then
			copie:Destroy()
		elseif not copies[b] and id and p:GetAttribute("Retouche6") then
			local options = { CollisionFidelity = p.CollisionFidelity, RenderFidelity = p.RenderFidelity }
			local neuf = AssetService:CreateMeshPartAsync(Content.fromUri("rbxassetid://" .. id), options)
			local avant = p.Size
			p:ApplyMesh(neuf)
			p.Size = avant
			p:SetAttribute("Retouche6", nil)
			arch:SetAttribute(p.Name .. "__6", nil)
		else
			continue
		end
		table.insert(etat.faites, b)
	end
	return #etat.faites .. " reliefs d'avant remis"
end

local reliefs = {}
for b = 3, 12 do
	reliefs[b] = ouvrir(b)
end
for b, o in reliefs do
	-- [1] = frontière au nord (biome b - 1), [-1] = au sud (biome b + 1)
	o.fondus = {}
	for _, k in FRONTIERES do
		if k == b then
			o.fondus[-1] = k
		elseif k == b - 1 then
			o.fondus[1] = k
		end
	end
	for _, q in o.points do
		for cote, k in o.fondus do
			local d = LONGUEUR / 2 - q.z * cote
			local portee = math.clamp(17 + 14 * math.noise(q.x / 19, k * 3.7 + 50, cote * 9.1), 10, 24)
			if d < portee then
				local u = math.clamp(1 - d / portee, 0, 1)
				local c, force = commune(k, reliefs[k], reliefs[k + 1], q.x)
				q.neuf = (q.neuf or q.c):Lerp(c, u * u * (3 - 2 * u) * force)
			end
		end
	end
end

for b = 3, 12 do
	local o, p = reliefs[b], pieceDe(b)
	local nom = p.Name
	local fait = if copies[b] then p.Parent:FindFirstChild(nom .. "_blanc") else p:GetAttribute("Retouche6")
	if fait or not next(o.fondus) then
		o.em:Destroy()
		continue
	end
	local ok, err = pcall(function()
		local ids, n = {}, 0
		local function couleur(s: number, id: number): number
			local q = o.points[s]
			if not q.neuf then
				return id
			end
			if not ids[s] then
				local t = o.teinte
				local c = q.neuf
				ids[s] =
					o.em:AddColor(Color3.new(math.min(1, c.R / t.R), math.min(1, c.G / t.G), math.min(1, c.B / t.B)), 1)
				n += 1
			end
			return ids[s]
		end
		for i, f in o.faces do
			local s, c = o.coins[i], o.couleurs[i]
			if o.points[s[1]].neuf or o.points[s[2]].neuf or o.points[s[3]].neuf then
				o.em:SetFaceColors(f, { couleur(s[1], c[1]), couleur(s[2], c[2]), couleur(s[3], c[3]) })
			end
		end
		local titre =
			string.format("Decor %02d %s%s", SOURCE[b], (nom:gsub("_", " ")), if copies[b] then " blanc" else "")
		local options = { CollisionFidelity = p.CollisionFidelity, RenderFidelity = p.RenderFidelity }
		local neuf =
			AssetService:CreateMeshPartAsync(Content.fromUri("rbxassetid://" .. publier(o.em, titre, 1)), options)
		assert((neuf.MeshSize - p.MeshSize).Magnitude < 0.05, "encombrement changé, rien n'est posé")
		local deux, avant = p.DoubleSided, p.Size
		if copies[b] then
			neuf.Name, neuf.Size, neuf.DoubleSided, neuf.Anchored = nom .. "_blanc", avant, deux, true
			neuf.Parent = p.Parent
		else
			arch:SetAttribute(nom .. "__6", p.MeshId:match("%d+"))
			p:ApplyMesh(neuf)
			p.Size, p.DoubleSided = avant, deux
			p:SetAttribute("Retouche6", 1)
		end
		table.insert(etat.faites, string.format("%s (biome %d) : %d sommets repeints", nom, b, n))
	end)
	o.em:Destroy()
	if not ok then
		table.insert(etat.erreurs, string.format("%s (biome %d) : %s", nom, b, tostring(err)))
	end
end
return string.format(
	"%d faites, %d erreurs\n%s\n%s",
	#etat.faites,
	#etat.erreurs,
	table.concat(etat.faites, "\n"),
	table.concat(etat.erreurs, "\n")
)
