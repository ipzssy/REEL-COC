--!nocheck
-- Audit avant lancement : retouches des maillages de la maquette, faites dans Studio (mode Édition), faute de pouvoir
-- réimporter les FBX. À lancer APRÈS install_monde9_endroit.luau. Rejouable : une pièce déjà retouchée (attribut
-- « Retouche ») est laissée telle quelle.
--   ETAPE = "monuments" : escaliers de l'arbre-mère, du temple du sphinx et du palais de glace remis à l'endroit (F83),
--                         brume et étang opaques du sanctuaire retirés (F81, l'eau est posée par Monde9.apply), rivière de
--                         lave arrêtée au bord du biome 6 (F82).
--   ETAPE = "coutures"  : parois de roche qui ferment les jours entre deux reliefs voisins (F59 : la mer se voyait sous la
--                         colline d'à côté). Rangées dans Monde9Meshes.Coutures, posées par Monde9.apply.
--   ETAPE = "nids"      : le gros œuf de décor posé au centre de chaque nid cachait l'œuf à voler ; il devient un coussin
--                         de paille (ou de neige, de cendre...) sur lequel l'œuf est posé, ses voisins s'écartent (F313).
--   ETAPE = "teintes"   : plaques presque noires des chemins des biomes 2, 4 et 10, troncs noirs de la forêt, bord en
--                         dents de scie du dallage des biomes 9 et 12 (F314).
--   ETAPE = "annuler"   : remet les maillages d'avant et range les parois.
-- Les identifiants d'avant restent dans ServerStorage.ArchivesMonde9.AvantRetouche. Les mêmes corrections sont faites à la
-- source (blender/scripts/monde9/emble9.py et cq8.py) pour les prochains exports.
local ETAPE = "monuments"
local AssetService = game:GetService("AssetService")
local ServerStorage = game:GetService("ServerStorage")
local A = Enum.MeshAttribute
local source = ServerStorage.Monde9Meshes

local function publier(em, titre: string): string
	for _ = 1, 8 do
		local ok, r = pcall(function()
			return AssetService:CreatePlatformContentAsync(em, Enum.AssetType.Mesh, { Name = titre })
		end)
		if ok then
			return tostring(r.Uri):match("%d+") :: string
		elseif typeof(r) == "table" and r.Code == "RateLimited" then
			task.wait((r.RetryAfter or 20) + 1)
		elseif typeof(r) == "table" and r.Code == "UploadFailed" and r.Retryable then
			task.wait(3)
		else
			error(if typeof(r) == "table" then r.Code .. " " .. r.Message else tostring(r), 0)
		end
	end
	error("trop d'essais", 0)
end

local function archives(): Instance
	local a = ServerStorage:FindFirstChild("ArchivesMonde9") or Instance.new("Folder")
	a.Name = "ArchivesMonde9"
	a.Parent = ServerStorage
	local f = a:FindFirstChild("AvantRetouche") or Instance.new("Configuration")
	f.Name = "AvantRetouche"
	f.Parent = a
	return f
end

-- maillage ouvert en coordonnées du jeu, découpé en morceaux (faces reliées par des sommets au même endroit)
local function ouvrir(part: MeshPart, cf: CFrame, taille: Vector3)
	local em = AssetService:CreateEditableMeshAsync(part.MeshContent, { FixedSize = false })
	local vs, fs = em:GetVertices(), em:GetFaces()
	local ech = taille / part.MeshSize
	local monde, cleDe, parCle, pere = {}, {}, {}, {}
	for i, q in em:BatchGetValues(vs) do
		local w = cf * (q * ech)
		monde[vs[i]] = w
		local cle = string.format("%d,%d,%d", math.round(w.X * 50), math.round(w.Y * 50), math.round(w.Z * 50))
		if not parCle[cle] then
			table.insert(pere, #pere + 1)
			parCle[cle] = #pere
		end
		cleDe[vs[i]] = parCle[cle]
	end
	local function racine(x: number): number
		while pere[x] ~= x do
			pere[x] = pere[pere[x]]
			x = pere[x]
		end
		return x
	end
	local coins = em:BatchGetFaceAttributes(A.Vertex, fs)
	for _, l in coins do
		pere[racine(cleDe[l[1]])] = racine(cleDe[l[2]])
		pere[racine(cleDe[l[2]])] = racine(cleDe[l[3]])
	end
	local morceaux, parRacine = {}, {}
	for i, l in coins do
		local r = racine(cleDe[l[1]])
		local m = parRacine[r]
		if not m then
			m = { faces = {}, sommets = {}, min = Vector3.one * 1e9, max = Vector3.one * -1e9 }
			parRacine[r] = m
			table.insert(morceaux, m)
		end
		table.insert(m.faces, fs[i])
		for _, s in l do
			m.sommets[s] = true
			m.min, m.max = m.min:Min(monde[s]), m.max:Max(monde[s])
		end
	end
	for _, m in morceaux do
		m.taille, m.centre = m.max - m.min, (m.max + m.min) / 2
	end
	return { em = em, part = part, cf = cf, ech = ech, monde = monde, morceaux = morceaux, faces = #fs }
end

local function retirer(o, m)
	for _, f in m.faces do
		o.em:RemoveFace(f)
	end
	for s in m.sommets do
		o.monde[s] = nil
	end
end

-- donne de nouvelles bornes à un pavé droit (les huit coins suivent)
local function pave(o, m, mn: Vector3, mx: Vector3)
	for s in m.sommets do
		local w = o.monde[s]
		o.monde[s] = Vector3.new(
			if w.X < m.centre.X then mn.X else mx.X,
			if w.Y < m.centre.Y then mn.Y else mx.Y,
			if w.Z < m.centre.Z then mn.Z else mx.Z
		)
	end
end

local function deplacer(o, m, d: Vector3)
	for s in m.sommets do
		o.monde[s] += d
	end
end

local function pareil(a: number, b: number): boolean
	return math.abs(a - b) < 0.06
end

-- pavés d'une taille donnée, du plus proche du monument (x grand) au plus éloigné
local function marches(o, tx: number, ty: number, tz: number?)
	local l = {}
	for _, m in o.morceaux do
		if #m.faces == 12 and pareil(m.taille.X, tx) and pareil(m.taille.Y, ty) then
			if not tz or pareil(m.taille.Z, tz) then
				table.insert(l, m)
			end
		end
	end
	table.sort(l, function(a, b)
		return a.centre.X > b.centre.X
	end)
	return l
end

local function attendu(nom: string, trouve: number, prevu: number)
	if trouve ~= prevu then
		error(string.format("%s : %d morceaux trouvés au lieu de %d, rien n'est changé", nom, trouve, prevu), 0)
	end
end

local function couleur(o, m): Color3?
	local c = o.em:GetFaceColors(m.faces[1])
	return if c and c[1] then o.em:GetColor(c[1]) else nil
end

type Retouche = { biome: number, nom: string, cf: CFrame, taille: Vector3, faire: (any) -> () }
local RETOUCHES: { Retouche } = {
	{
		biome = 2,
		nom = "U_ArbreMere_vc",
		cf = CFrame.new(120.408, 54.543, -513.138),
		taille = Vector3.new(101.188, 108.325, 99.802),
		faire = function(o)
			local l = marches(o, 2.2, 1)
			attendu("marches de l'arbre", #l, 5)
			for k, m in l do
				local demi = 5 + 0.3 * (k - 1)
				pave(
					o,
					m,
					Vector3.new(m.min.X, 1.4, m.centre.Z - demi),
					Vector3.new(m.max.X, 5.7 - 0.6 * (k - 1), m.centre.Z + demi)
				)
			end
		end,
	},
	{
		biome = 3,
		nom = "U_TempleSphinx_vc",
		cf = CFrame.new(132.148, 17.73, -784.795),
		taille = Vector3.new(126.297, 48.541, 147.994),
		faire = function(o)
			local l, porte = marches(o, 3, 1.6, 12), marches(o, 0.6, 7, 6.5)
			attendu("marches du temple", #l, 10)
			attendu("porte du temple", #porte, 1)
			for k, m in l do -- du sommet de la pyramide (x = 136) jusqu'au sol (x = 108)
				pave(
					o,
					m,
					Vector3.new(136 - 2.8 * k, 3.4, -781),
					Vector3.new(136 - 2.8 * (k - 1), 34.2 - 3 * (k - 1), -769)
				)
			end
			pave(o, porte[1], Vector3.new(136.7, 34.2, -777.2), Vector3.new(137.1, 39.4, -772.8))
		end,
	},
	{
		biome = 4,
		nom = "U_SanctuaireEngloutit_vc",
		cf = CFrame.new(127.062, 13.01, -1032.107),
		taille = Vector3.new(90.125, 28.827, 94.197),
		faire = function(o)
			local brume, etang = {}, {}
			for _, m in o.morceaux do
				local c = couleur(o, m)
				if c and c.R > 0.97 and c.G > 0.97 and c.B > 0.97 and #m.faces == 20 then
					table.insert(brume, m)
				elseif m.taille.X > 79 and m.taille.Y < 0.1 then
					table.insert(etang, m)
				end
			end
			attendu("brume", #brume, 10)
			attendu("étang", #etang, 1)
			for _, m in brume do
				retirer(o, m)
			end
			retirer(o, etang[1])
		end,
	},
	{
		biome = 5,
		nom = "U_PalaisGlace_vc",
		cf = CFrame.new(135.454, 39.057, -1295.411),
		taille = Vector3.new(98.791, 86.486, 114.413),
		faire = function(o)
			local l = marches(o, 2, 0.7, 16)
			attendu("marches du palais", #l, 12)
			for k, m in l do
				local x = 118.9 - 1.8 * (k - 1)
				pave(o, m, Vector3.new(x - 1.8, 0.5, m.min.Z), Vector3.new(x, 7.7 - 0.5 * (k - 1), m.max.Z))
			end
		end,
	},
	{
		biome = 6,
		nom = "U_RiviereLave_glow_ff5a14",
		cf = CFrame.new(0.187, -0.05, -1681.45),
		taille = Vector3.new(191.852, 0.6, 264.1),
		faire = function(o)
			local hors, lac = 0, nil
			for _, m in o.morceaux do
				if m.centre.X < 0 and m.centre.Z < -1630 - 120 then
					if m.taille.Y < 0.1 and m.taille.X > 21 then
						lac = m
					else
						retirer(o, m)
						hors += 1
					end
				end
			end
			attendu("coulées hors du biome 6", hors, 8)
			attendu("lac de lave", if lac then 1 else 0, 1)
			deplacer(o, lac, Vector3.new(-50 - lac.centre.X, 0, -1746 - lac.centre.Z))
		end,
	},
	{
		biome = 6,
		nom = "U_RiviereLave_vc",
		cf = CFrame.new(-0.046, 0.287, -1676.63),
		taille = Vector3.new(198.122, 2.115, 249.856),
		faire = function(o)
			local hors = {}
			for _, m in o.morceaux do
				if m.centre.X < 0 and m.centre.Z < -1630 - 116 then
					table.insert(hors, m)
				end
			end
			attendu("croûtes hors du biome 6", #hors, 17)
			for k, m in hors do -- elles bordent maintenant le lac, sauf là où la coulée y entre
				local a = math.rad(110 + (k - 0.5) / #hors * 305)
				local but = Vector3.new(-50 + math.cos(a) * 11.4, m.centre.Y, -1746 + math.sin(a) * 11.4)
				deplacer(o, m, but - m.centre)
			end
		end,
	},
}

if ETAPE == "monuments" then
	local out, arch = {}, archives()
	for _, r in RETOUCHES do
		local dossier = source:FindFirstChild(string.format("Biome%02d", r.biome))
		local p = dossier and dossier:FindFirstChild(r.nom, true)
		if not p or p:GetAttribute("Retouche") then
			table.insert(out, r.nom .. " : " .. (if p then "déjà retouché" else "absent"))
			continue
		end
		local o = ouvrir(p, r.cf, r.taille)
		r.faire(o)
		o.em:RemoveUnused()
		local mn, mx = Vector3.one * 1e9, Vector3.one * -1e9
		for _, w in o.monde do
			mn, mx = mn:Min(w), mx:Max(w)
		end
		local centre = (mn + mx) / 2
		for s, w in o.monde do
			o.em:SetPosition(s, (w - centre) / o.ech)
		end
		local id = publier(o.em, string.format("Decor %02d %s", r.biome, (r.nom:gsub("_", " "))))
		local neuf = AssetService:CreateMeshPartAsync(
			Content.fromUri("rbxassetid://" .. id),
			{ CollisionFidelity = p.CollisionFidelity, RenderFidelity = p.RenderFidelity }
		)
		local deux = p.DoubleSided
		arch:SetAttribute(r.nom, p.MeshId:match("%d+"))
		p:ApplyMesh(neuf)
		p.Size = neuf.MeshSize
		p.DoubleSided = deux
		p:SetAttribute("Retouche", 1)
		table.insert(
			out,
			string.format(
				"%s : %d → %d faces · cf %.3f %.3f %.3f · taille %.3f %.3f %.3f · id %s",
				r.nom,
				o.faces,
				#o.em:GetFaces(),
				centre.X,
				centre.Y,
				centre.Z,
				mx.X - mn.X,
				mx.Y - mn.Y,
				mx.Z - mn.Z,
				id
			)
		)
		o.em:Destroy()
	end
	return table.concat(out, "\n")
elseif ETAPE == "nids" or ETAPE == "teintes" then
	-- Ces retouches gardent exactement l'encombrement des pièces : Monde9Data ne change pas. Repère : celui de la pièce, en
	-- studs du jeu. Attribut « Retouche2 » ; l'identifiant d'avant est rangé sous « <nom>__2 ».
	local ECH = 0.411
	-- l'import a gardé les couleurs linéaires de Blender : les teintes sombres du dessin sont devenues presque noires
	local function versDessin(c: Color3, clair: number): Color3
		local function f(x: number): number
			local s = if x <= 0.0031308 then 12.92 * x else 1.055 * x ^ (1 / 2.4) - 0.055
			return math.clamp(s * clair, 0, 1)
		end
		return Color3.new(f(c.R), f(c.G), f(c.B))
	end
	local function eclaircir(o, seuil: number, clair: number)
		for _, id in o.em:GetColors() do
			local c = o.em:GetColor(id)
			if c and math.max(c.R, c.G, c.B) < seuil then
				o.em:SetColor(id, versDessin(c, clair))
			end
		end
	end
	local COUSSIN = { "d9b060", "c9a656", "c98f4e", "bfa050", "dcecf8", "7d6a62", "55619a", "9a82cc", "fff6dc" }
	-- hauteur du centre de chaque nid dans le jeu (Monde9Data) ; l'œuf est posé 2,5 studs au-dessus du sol (EggService)
	local CENTRE = {
		{ 3.08, 3.01, 3.04 },
		{ 2.69, 2.69, 2.69 },
		{ 3.22, 3.35, 3.26 },
		{ 4, 4.07, 4 },
		{ 3.04, 3, 2.9 },
		{ 2.63, 2.39, 2.46 },
		{ 3.12, 3.12, 3.12 },
		{ 2.72, 2.48, 2.58 },
		{ 2.93, 2.93, 2.94 },
	}
	local function nid(b: number, i: number)
		return function(o)
			if b == 2 or b == 4 then
				eclaircir(o, 0.16, 1)
			end
			local oeufs, fond = {}, nil
			for _, m in o.morceaux do
				if #m.faces == 80 and m.taille.Y > 4.5 then
					table.insert(oeufs, m)
				elseif #m.faces == 60 and m.taille.X > 14 then
					fond = m
				end
			end
			table.sort(oeufs, function(x, y)
				return x.taille.Y > y.taille.Y
			end)
			attendu("œufs de décor du nid", #oeufs, 1 + b % 3)
			attendu("fond du nid", if fond then 1 else 0, 1)
			local c = oeufs[1]
			local bas, haut = fond.max.Y - 0.05, 2.5 - CENTRE[b][i + 1] + 0.3
			for s in c.sommets do
				local w = o.monde[s]
				local u = math.clamp(((w.Y - c.centre.Y) / (c.taille.Y / 2) + 0.2) / 1.2, 0, 1)
				local k = 1.42 - 0.17 * u
				o.monde[s] = Vector3.new(
					c.centre.X + (w.X - c.centre.X) * k,
					bas + (haut - bas) * u,
					c.centre.Z + (w.Z - c.centre.Z) * k
				)
			end
			local rnd, col = Random.new(b * 10 + i), Color3.fromHex(COUSSIN[b])
			for _, f in c.faces do
				local s = o.em:GetFaceVertices(f)
				local n = (o.monde[s[2]] - o.monde[s[1]]):Cross(o.monde[s[3]] - o.monde[s[1]])
				if n.Magnitude > 1e-5 then
					local ni = o.em:AddNormal(n.Unit)
					o.em:SetFaceNormals(f, { ni, ni, ni })
				end
				local v = rnd:NextNumber(0.86, 1.08)
				local ci =
					o.em:AddColor(Color3.new(math.min(1, col.R * v), math.min(1, col.G * v), math.min(1, col.B * v)), 1)
				o.em:SetFaceColors(f, { ci, ci, ci })
			end
			for k = 2, #oeufs do
				local d = (oeufs[k].centre - c.centre) * Vector3.new(1, 0, 1)
				deplacer(o, oeufs[k], d.Unit * 0.9)
			end
		end
	end
	local function dallage(o)
		local rangs = {}
		for _, m in o.morceaux do
			local c = couleur(o, m)
			local _, sat = (c :: Color3):ToHSV()
			if #m.faces == 12 and sat < 0.25 then
				local k = math.round(m.centre.Z)
				rangs[k] = rangs[k] or {}
				table.insert(rangs[k], m)
			end
		end
		local n = 0
		for _, l in rangs do
			n += 1
			table.sort(l, function(x, y)
				return x.min.X < y.min.X
			end)
			local g, d = l[1], l[#l]
			pave(o, g, Vector3.new(-35.3, g.min.Y, g.min.Z), g.max)
			if d.max.X > 29.65 and d.min.X < 28.5 then
				pave(o, d, d.min, Vector3.new(29.65, d.max.Y, d.max.Z))
			elseif d.min.X >= 28.5 then
				retirer(o, d)
			end
		end
		attendu("rangées du dallage", n, 48)
	end
	local LISTE = {}
	if ETAPE == "nids" then
		for b = 1, 9 do
			for i = 0, 2 do
				table.insert(LISTE, { b, string.format("U_Nid%d_%d_vc", b, i), nid(b, i) })
			end
		end
	else
		local function tronc(o)
			eclaircir(o, 0.16, 1)
		end
		LISTE = {
			{
				2,
				"U_SolChemin2_vc",
				function(o)
					eclaircir(o, 0.25, 1.3)
				end,
			},
			{
				4,
				"U_SolChemin4_vc",
				function(o)
					eclaircir(o, 0.25, 1.7)
				end,
			},
			{ 9, "U_SolChemin9_vc", dallage },
			{ 2, "U_ArbreMere_vc", tronc },
			{ 2, "M_geant_vc", tronc },
			{ 2, "L_geant_vc", tronc },
			{ 2, "M_geant2_vc", tronc },
			{ 2, "L_geant2_vc", tronc },
		}
	end
	local out, arch = {}, archives()
	for _, r in LISTE do
		local p = source[string.format("Biome%02d", r[1])]:FindFirstChild(r[2], true)
		if not p or p:GetAttribute("Retouche2") then
			table.insert(out, r[2] .. " : " .. (if p then "déjà retouché" else "absent"))
			continue
		end
		local o = ouvrir(p, CFrame.new(), p.MeshSize * ECH)
		local demi = p.MeshSize * ECH / 2
		r[3](o)
		local mn, mx = Vector3.one * 1e9, Vector3.one * -1e9
		for _, w in o.monde do
			mn, mx = mn:Min(w), mx:Max(w)
		end
		-- un triangle de quelques millièmes de stud garde l'encombrement d'origine
		for _, coin in
			{ if (mn + demi).Magnitude > 1e-3 then -demi else nil, if (demi - mx).Magnitude > 1e-3 then demi else nil }
		do
			local s = {}
			for k, d in { Vector3.zero, Vector3.new(0.004, 0, 0), Vector3.new(0, 0.004, 0) } do
				local w = coin - d * math.sign(coin.X)
				s[k] = o.em:AddVertex(w / o.ech)
				o.monde[s[k]] = w
			end
			local f = o.em:AddTriangle(s[1], s[2], s[3])
			local ni, ci = o.em:AddNormal(Vector3.yAxis), o.em:AddColor(Color3.new(0.5, 0.5, 0.5), 1)
			o.em:SetFaceNormals(f, { ni, ni, ni })
			o.em:SetFaceColors(f, { ci, ci, ci })
		end
		for s, w in o.monde do
			o.em:SetPosition(s, w / o.ech)
		end
		o.em:RemoveUnused()
		local id = publier(o.em, string.format("Decor %02d %s", r[1], (r[2]:gsub("_", " "))))
		local neuf = AssetService:CreateMeshPartAsync(
			Content.fromUri("rbxassetid://" .. id),
			{ CollisionFidelity = p.CollisionFidelity, RenderFidelity = p.RenderFidelity }
		)
		if (neuf.MeshSize - p.MeshSize).Magnitude > 0.05 then
			error(r[2] .. " : encombrement changé, rien n'est posé (" .. tostring(neuf.MeshSize) .. ")", 0)
		end
		local deux, avant, faces = p.DoubleSided, p.Size, #o.em:GetFaces()
		arch:SetAttribute(r[2] .. "__2", p.MeshId:match("%d+"))
		p:ApplyMesh(neuf)
		p.Size = avant
		p.DoubleSided = deux
		p:SetAttribute("Retouche2", 1)
		table.insert(out, string.format("%s : %d → %d faces · id %s", r[2], o.faces, faces, id))
		o.em:Destroy()
	end
	return table.concat(out, "\n")
elseif ETAPE == "annuler" then
	local arch = archives()
	for nom, id in arch:GetAttributes() do -- nids et teintes : même encombrement, les données ne changent pas
		local court = nom:match("^(.+)__2$")
		local p = court and source:FindFirstChild(court, true)
		if p and p:GetAttribute("Retouche2") then
			local neuf = AssetService:CreateMeshPartAsync(
				Content.fromUri("rbxassetid://" .. id),
				{ CollisionFidelity = p.CollisionFidelity, RenderFidelity = p.RenderFidelity }
			)
			local deux, avant = p.DoubleSided, p.Size
			p:ApplyMesh(neuf)
			p.Size = avant
			p.DoubleSided = deux
			p:SetAttribute("Retouche2", nil)
		end
	end
	for _, r in RETOUCHES do
		local p = source[string.format("Biome%02d", r.biome)]:FindFirstChild(r.nom, true)
		local ancien = arch:GetAttribute(r.nom)
		if p and ancien and p:GetAttribute("Retouche") then
			local neuf = AssetService:CreateMeshPartAsync(
				Content.fromUri("rbxassetid://" .. ancien),
				{ CollisionFidelity = p.CollisionFidelity, RenderFidelity = p.RenderFidelity }
			)
			local deux = p.DoubleSided
			p:ApplyMesh(neuf)
			p.Size = neuf.MeshSize
			p.DoubleSided = deux
			p:SetAttribute("Retouche", nil)
		end
	end
	local c = source:FindFirstChild("Coutures")
	if c then
		c.Parent = arch.Parent
	end
	return "maillages d'avant remis (penser à remettre aussi les données de Monde9Data)"
end

-- ETAPE "coutures" -----------------------------------------------------------------------------------------------------
-- relief de chaque biome : hauteur du centre, largeur, hauteur (blender/exports/monde9/biomeN.json, pièce U_TerrainN_vc)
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
-- roche et dessus de chaque relief ; biomes 10 à 12 : ceux de leur biome source, teintés comme lui
local TEINTES = {
	{ "929293", "66aa56" },
	{ "6d6c55", "457034" },
	{ "bf7e4b", "d2a45f" },
	{ "5f5c4f", "597042" },
	{ "88b8d8", "d7e0e8" },
	{ "443437", "67413a" },
	{ "383c6d", "5467b2" },
	{ "4f4075", "66529b" },
	{ "e1dbe8", "edecef" },
}
local SOURCE = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 4, 8, 9 }
local TEINTE = { [10] = { 0.92, 0.5, 0.95 }, [11] = { 0.36, 0.34, 0.62 }, [12] = { 0.46, 0.43, 0.86 } }

-- bord avant (z le plus grand) et bord du fond d'un relief : points { x, hauteur } triés
local function bords(i: number)
	local p = source[string.format("Biome%02d", i)]:FindFirstChild("U_Terrain" .. i .. "_vc", true)
	local em = AssetService:CreateEditableMeshAsync(p.MeshContent, { FixedSize = false })
	local v = em:BatchGetValues(em:GetVertices())
	em:Destroy()
	local mn, mx = 1e9, -1e9
	for _, q in v do
		mn, mx = math.min(mn, q.Z), math.max(mx, q.Z)
	end
	local ex, ey = RELIEF[i][2] / p.MeshSize.X, RELIEF[i][3] / p.MeshSize.Y
	local function cote(z: number)
		local l, vu = {}, {}
		for _, q in v do
			if math.abs(q.Z - z) < (mx - mn) * 0.0005 then
				local x, y = q.X * ex, RELIEF[i][1] + q.Y * ey
				local k = math.round(x * 4)
				if vu[k] then
					vu[k][2] = math.max(vu[k][2], y)
				else
					vu[k] = { x, y }
					table.insert(l, vu[k])
				end
			end
		end
		table.sort(l, function(a, b)
			return a[1] < b[1]
		end)
		return l
	end
	return { avant = cote(mx), fond = cote(mn) }
end

local function hauteur(l, x: number): number
	if x <= l[1][1] then
		return l[1][2]
	end
	for k = 2, #l do
		if l[k][1] >= x then
			local a, b = l[k - 1], l[k]
			return a[2] + (b[2] - a[2]) * (x - a[1]) / math.max(1e-6, b[1] - a[1])
		end
	end
	return l[#l][2]
end

local function teintes(i: number): { Color3 }
	local r, m = {}, TEINTE[i] or { 1, 1, 1 }
	for k, h in TEINTES[SOURCE[i]] do
		local c = Color3.fromHex(h)
		r[k] = Color3.new(c.R * m[1], c.G * m[2], c.B * m[3])
	end
	return r
end

-- paroi d'un côté (1 = est, -1 = ouest) d'une couture. Une colonne à chaque sommet des deux bords, du bord du couloir
-- (|x| = 84) au bord de la carte : l'arête haute suit exactement le relief dominant, le pied descend sous l'autre, la
-- face regarde le plus bas. L'orientation des faces suit la grille, jamais leur normale (aux replis, une face sur deux
-- disparaissait et la mer se voyait par les trous) ; maillage visible des deux côtés.
local function paroi(bA, bB, zs: number, tA, tB, graine: number, cote: number)
	local rnd = Random.new(graine + cote)
	local xs = {}
	for _, l in { bA, bB } do
		for _, q in l do
			local x = q[1] * cote
			if x > 83 and x < 419.5 then
				table.insert(xs, x)
			end
		end
	end
	table.sort(xs)
	local cols, troncons = {}, {}
	for _, x in xs do
		if #cols == 0 or x - math.abs(cols[#cols].x) > 0.3 then
			local ha, hb = hauteur(bA, cote * x), hauteur(bB, cote * x)
			table.insert(cols, { x = cote * x, a = ha, b = hb, e = ha - hb })
		end
	end
	local k = 1
	while k <= #cols do
		if math.abs(cols[k].e) > 0.2 then
			local s = math.sign(cols[k].e)
			local d, f, haut = k, k, 0
			while f < #cols and cols[f + 1].e * s > 0.1 do
				f += 1
			end
			k = f + 1
			d, f = math.max(1, d - 1), math.min(#cols, f + 1)
			for q = d, f do
				haut = math.max(haut, cols[q].e * s)
			end
			if haut >= 0.5 then
				table.insert(troncons, { cols = table.move(cols, d, f, 1, {}), s = s, haut = haut })
			end
		else
			k += 1
		end
	end
	if #troncons == 0 then
		return nil
	end
	local em = AssetService:CreateEditableMesh({ FixedSize = false })
	local pos, mn, mx = {}, Vector3.one * 1e9, Vector3.one * -1e9
	for _, m in troncons do
		local rangs = math.clamp(math.ceil(m.haut / 7.5), 1, 9)
		local t = if m.s > 0 then tA else tB
		local ids = {}
		for c, q in m.cols do
			ids[c] = {}
			local sommet = (if m.s > 0 then q.a else q.b) + 0.02
			local force = math.clamp((sommet - math.min(q.a, q.b) - 1) / 14, 0, 1)
			local bas = math.min(q.a, q.b) - 2.5 - 4 * force
			local voisin = math.min(
				if c > 1 then math.abs(q.x - m.cols[c - 1].x) else 9,
				if c < #m.cols then math.abs(q.x - m.cols[c + 1].x) else 9
			)
			local dx = math.min(1.9, 0.3 * voisin) * force
			for r = 0, rangs do
				local u = r / rangs
				local milieu = r > 0 and r < rangs
				local y = bas
					+ (sommet - bas) * (u + (if milieu then force * rnd:NextNumber(-0.22, 0.22) / rangs else 0))
				local x = q.x + (if milieu then rnd:NextNumber(-dx, dx) else 0)
				local avance = 0.1
				if r < rangs then
					avance = force * (5.5 * (1 - u) ^ 1.3 + rnd:NextNumber(0, 2.6) + (if r % 2 == 1 then 2.2 else 0))
				end
				local p = Vector3.new(x, y, -m.s * avance)
				local id = em:AddVertex(p)
				ids[c][r], pos[id] = id, p
				mn, mx = mn:Min(p), mx:Max(p)
			end
		end
		local inverse = cote * m.s > 0
		local function face(a, b, c, rang: number)
			if inverse then
				b, c = c, b
			end
			local n = (pos[b] - pos[a]):Cross(pos[c] - pos[a])
			if n.Magnitude < 1e-4 then
				return
			end
			local f = em:AddTriangle(a, b, c)
			local ni = em:AddNormal(n.Unit)
			em:SetFaceNormals(f, { ni, ni, ni })
			local col = t[1]:Lerp(t[2], if rang == rangs - 1 then 0.35 else 0)
			local v = (0.8 + 0.22 * rang / rangs) * rnd:NextNumber(0.92, 1.06)
			local ci =
				em:AddColor(Color3.new(math.min(1, col.R * v), math.min(1, col.G * v), math.min(1, col.B * v)), 1)
			em:SetFaceColors(f, { ci, ci, ci })
		end
		for c = 1, #ids - 1 do
			for r = 0, rangs - 1 do
				local a, b, d, e = ids[c][r], ids[c + 1][r], ids[c + 1][r + 1], ids[c][r + 1]
				if (c + r) % 2 == 0 then
					face(a, b, d, r)
					face(a, d, e, r)
				else
					face(a, b, e, r)
					face(b, d, e, r)
				end
			end
		end
	end
	local centre = (mn + mx) / 2
	for id, p in pos do
		em:SetPosition(id, p - centre)
	end
	return em, centre + Vector3.new(0, 0, zs)
end

if source:FindFirstChild("Coutures") then
	return "parois déjà en place (supprimer Monde9Meshes.Coutures pour les refaire)"
end
local dossier, b = Instance.new("Folder"), {}
dossier.Name = "Coutures"
for i = 1, 9 do
	b[i] = bords(i)
end
for i = 1, 11 do
	for _, cote in { 1, -1 } do
		local em, centre =
			paroi(b[SOURCE[i]].fond, b[SOURCE[i + 1]].avant, -200 - i * 260, teintes(i), teintes(i + 1), i * 71, cote)
		if em then
			local nom = string.format("Couture_%02d_%s", i + 1, if cote > 0 then "E" else "O")
			local p = AssetService:CreateMeshPartAsync(
				Content.fromUri("rbxassetid://" .. publier(em, "Decor " .. nom:gsub("_", " "))),
				{ CollisionFidelity = Enum.CollisionFidelity.Box }
			)
			p.Name = nom
			p.DoubleSided = true
			p:SetAttribute("Centre", centre)
			p.Parent = dossier
			em:Destroy()
		end
	end
end
dossier.Parent = source
return #dossier:GetChildren() .. " parois de raccord"
