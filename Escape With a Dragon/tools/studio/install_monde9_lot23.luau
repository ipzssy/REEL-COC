--!nocheck
-- Lot 23 (contrôle en 3D du 2026-12-24) : retouches des maillages des biomes, faites dans Studio (mode Édition). À lancer
-- APRÈS install_monde9_retouches.luau (étapes monuments, nids et teintes). Rejouable : une pièce déjà retouchée (attribut
-- « Retouche3 ») est laissée telle quelle ; son identifiant d'avant est rangé sous « <nom>__3 » dans
-- ServerStorage.ArchivesMonde9.AvantRetouche. L'encombrement des pièces ne change pas : Monde9Data reste valable.
--   nids      : les œufs de décor voisins sont retirés (on volait un œuf, il en restait un autre) ; les épis des roseaux du
--               marais sont reposés sur leur tige
--   teintes   : roches, sapins et racines presque noirs (l'import a gardé les couleurs linéaires de Blender)
--   cascades  : nappes continues au lieu de huit plaques penchées à l'envers ; l'écume suit la nappe (biome 9 compris)
--   porte 3   : linteau fendu mais appuyé sur ses deux obélisques (ses deux morceaux flottaient)
--   sphinx    : le sphinx de droite, noyé dans le rocher du nid perché (il n'en dépassait qu'une patte), retiré avec ses yeux
--   lave      : facettes orange et ambre au lieu d'un rouge uni ; champignons lumineux : volume peint dans le néon
--   copies    : « <nom>_blanc », même pièce sans couleur propre, pour les biomes 10 et 11 (Monde9.apply les teinte)
--   gardien12 : quinze plaques qui flottaient devant le poitrail du Primordrake, retirées (son cœur, serti sous le cou, reste)
-- ETAPE = "annuler" remet les maillages d'avant. Essayé hors Studio par tools/apercu/biomes.luau (_G.BANC).
local ETAPE = "tout"
local SEULEMENT = nil -- motif de nom : ne traite que ces pièces (nil = toutes)
local AssetService = game:GetService("AssetService")
local ServerStorage = game:GetService("ServerStorage")
local A = Enum.MeshAttribute
local source = ServerStorage.Monde9Meshes
local ECH = 0.411 -- studs du jeu par unité de maillage importé
local BLANC = Color3.new(1, 1, 1)
local PLAT = Vector3.new(1, 0, 1)
local HAUT = Vector3.new(0, 1, 0)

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
local arch = archives()

-- maillage ouvert dans le repère de la pièce, en studs du jeu, découpé en morceaux (faces reliées par des sommets communs)
local function ouvrir(part, ech)
	local em = AssetService:CreateEditableMeshAsync(part.MeshContent, { FixedSize = false })
	local vs, fs = em:GetVertices(), em:GetFaces()
	local monde, cleDe, parCle, pere = {}, {}, {}, {}
	for i, q in em:BatchGetValues(vs) do
		local w = q * ech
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
	return { em = em, ech = ech, monde = monde, morceaux = morceaux, faces = #fs, demi = part.MeshSize * ech / 2 }
end

local function retirer(o, m)
	for _, f in m.faces do
		o.em:RemoveFace(f)
	end
	for s in m.sommets do
		o.monde[s] = nil
	end
	m.faces, m.sommets, m.absent = {}, {}, true
end

local function attendu(nom: string, trouve: number, prevu: number)
	if trouve ~= prevu then
		error(string.format("%s : %d trouvés au lieu de %d, rien n'est changé", nom, trouve, prevu), 0)
	end
end

local function couleur(o, m)
	local c = o.em:GetFaceColors(m.faces[1])
	return if c and c[1] then o.em:GetColor(c[1]) else BLANC
end

local function sommet(o, w: Vector3): number
	-- jamais hors de l'encombrement : la taille de la pièce est inscrite dans Monde9Data
	w = w:Max(-o.demi):Min(o.demi)
	local s = o.em:AddVertex(w / o.ech)
	o.monde[s] = w
	return s
end

-- triangle ; col : une couleur, ou une par coin ; normales : une par coin, ou à plat ; `vers` : direction que la face doit
-- regarder
local function face(o, a: number, b: number, c: number, col, normales, vers: Vector3?)
	local n = (o.monde[b] - o.monde[a]):Cross(o.monde[c] - o.monde[a])
	if n.Magnitude < 1e-5 then
		return nil
	end
	if vers and n:Dot(vers) < 0 then
		b, c, n = c, b, -n
		if normales then
			normales = { normales[1], normales[3], normales[2] }
		end
		if typeof(col) ~= "Color3" then
			col = { col[1], col[3], col[2] }
		end
	end
	local f = o.em:AddTriangle(a, b, c)
	if normales then
		o.em:SetFaceNormals(f, {
			o.em:AddNormal(normales[1]),
			o.em:AddNormal(normales[2]),
			o.em:AddNormal(normales[3]),
		})
	else
		local ni = o.em:AddNormal(n.Unit)
		o.em:SetFaceNormals(f, { ni, ni, ni })
	end
	if typeof(col) == "Color3" then
		local ci = o.em:AddColor(col, 1)
		o.em:SetFaceColors(f, { ci, ci, ci })
	else
		o.em:SetFaceColors(f, { o.em:AddColor(col[1], 1), o.em:AddColor(col[2], 1), o.em:AddColor(col[3], 1) })
	end
	return f
end

local function normaleDe(o, f: number): Vector3
	local s = o.em:GetFaceVertices(f)
	local n = (o.monde[s[2]] - o.monde[s[1]]):Cross(o.monde[s[3]] - o.monde[s[1]])
	return if n.Magnitude > 1e-6 then n.Unit else HAUT
end

local function peindre(o, f: number, c: Color3)
	local ci = o.em:AddColor(Color3.new(math.min(1, c.R), math.min(1, c.G), math.min(1, c.B)), 1)
	o.em:SetFaceColors(f, { ci, ci, ci })
end

-- teintes --------------------------------------------------------------------------------------------------------------
-- couleur linéaire de Blender -> couleur du dessin, pour les teintes dont le canal le plus fort est sous `seuil`
local function versDessin(c: Color3, clair: number): Color3
	local function f(x: number): number
		local s = if x <= 0.0031308 then 12.92 * x else 1.055 * x ^ (1 / 2.4) - 0.055
		return math.clamp(s * clair, 0, 1)
	end
	return Color3.new(f(c.R), f(c.G), f(c.B))
end
local function eclaircir(o, seuil: number, clair: number, selon)
	for _, id in o.em:GetColors() do
		local c = o.em:GetColor(id)
		-- le fond noir des grottes des gardiens (une seule teinte dans les neuf biomes) reste noir
		local grotte = c and math.abs(c.R - 0.02) + math.abs(c.G - 0.015) + math.abs(c.B - 0.03) < 0.012
		if c and not grotte and math.max(c.R, c.G, c.B) < seuil then
			o.em:SetColor(id, versDessin(c, if selon then selon(c) else clair))
		end
	end
end
-- { biome, seuil, clarté, motifs }
local TEINTES = {
	{ 1, 1.01, 1, { "^U_SolChemin1_vc$" } },
	{ 2, 0.25, 1, { "^[ML]_pin_foret_vc$", "^[ML]_strate2_%d_vc$", "^U_Repaire2_vc$" } },
	{ 2, 0.16, 1, { "^U_Seuil2_vc$" } },
	{ 3, 1.01, 1, { "^U_SolChemin3_vc$" } },
	{ 3, 0.25, 1, { "^[ML]_cactus2_vc$" } },
	{ 4, 0.3, 1, { "^[ML]_strate4_%d_vc$", "^[ML]_arbre_mort_vc$", "^[ML]_paletuvier", "^[ML]_racine_geante" } },
	{ 4, 0.3, 1, { "^U_Seuil4_vc$", "^M_rocher_marais_vc$", "^U_Repaire4_vc$", "^U_RepaireRacines4_vc$" } },
	{ 4, 0.25, 1.15, { "^U_IlotNid4_%d_vc$" } },
	{ 5, 0.16, 1.3, { "^[ML]_sapin_neige_vc$" } },
	{ 5, 1.01, 1, { "^[ML]_strate5_%d_vc$", "^U_PalaisGlace_vc$", "^U_Seuil5_vc$", "^U_SolChemin5_vc$" } },
	{ 6, 0.3, 1.4, { "^[ML]_strate6_%d_vc$", "^M_obsidienne", "^[ML]_orgues_basalte" } },
	{ 6, 0.3, 1, { "^[ML]_basalte_vc$" } }, -- déjà plus claire que les autres roches : à 1,4 elle devenait gris perle
	{ 6, 0.3, 1.4, { "^M_roc_lave.*vc$", "^M_rocher_lave_vc$", "^[ML]_fumerolle_vc$", "^U_RocheNid6_%d_vc$" } },
	{ 6, 0.3, 1.4, { "^U_Seuil6_vc$", "^U_Forteresse_vc$", "^[ML]_arbre_calcine_vc$", "^M_roc_strates.*vc$" } },
	{ 6, 0.3, 1.4, { "^U_Cascade6_vc$", "^U_Repaire6_vc$", "^U_RepaireLave6_vc$", "^U_RiviereLave_vc$" } },
	{ 6, 0.35, 1.1, { "^U_SolChemin6_vc$" } }, -- traits et hexagones sombres seulement ; les dalles de cendre restent
	{ 7, 0.25, 0.9, { "^[ML]_strate7_%d_vc$", "^M_roc_flottant.*vc$", "^M_cristal_bleu_vc$", "^U_Repaire7_vc$" } },
	{ 7, 0.25, 0.9, { "^U_SoclesConducteurs_vc$", "^U_Tour_tesla_vc$", "^U_Seuil7_vc$" } },
	{ 7, 0.25, 1.6, { "^U_SolChemin7_vc$" } },
	{ 8, 0.3, 0.8, { "^[ML]_strate8_%d_vc$" } },
	{
		8,
		0.3,
		1,
		{ "^[ML]_geode_amethyste.*vc$", "^M_geode_%a+_vc$", "^M_cristal_titan_vc$", "^U_ArcheCristal8_%d_vc$" },
	},
	{ 8, 0.3, 1, { "^U_Cathedrale_vc$", "^U_CoteGrotte.*vc$", "^U_GeodeNid8_%d_vc$", "^U_GrotteGeode8_%d_vc$" } },
	{ 8, 0.3, 1, { "^U_Repaire8_vc$" } },
}

-- nids -----------------------------------------------------------------------------------------------------------------
local function nid(b: number)
	return function(o)
		local n = 0
		for _, m in o.morceaux do
			if #m.faces == 80 and m.taille.Y > 4.5 then
				retirer(o, m)
				n += 1
			end
		end
		attendu("œufs de décor du nid", n, b % 3)
		if b == 4 then
			local tiges, epis = {}, {}
			for _, m in o.morceaux do
				if #m.faces == 12 and m.taille.X < 0.5 and m.taille.Z < 0.5 and m.taille.Y > 4 then
					table.insert(tiges, m)
				elseif #m.faces == 20 and m.taille.X < 1 and m.taille.Y > 2 and m.taille.Y < 2.6 then
					table.insert(epis, m)
				end
			end
			attendu("épis des roseaux", #epis, 16)
			attendu("tiges des roseaux", #tiges, 16)
			for _, e in epis do
				local tige, pres = nil, 1e9
				for _, t in tiges do
					local d = ((t.centre - e.centre) * PLAT).Magnitude
					if d < pres then
						tige, pres = t, d
					end
				end
				local y = math.min(tige.max.Y + 0.2, o.demi.Y - e.taille.Y / 2)
				for s in e.sommets do
					o.monde[s] += Vector3.new(0, y - e.centre.Y, 0)
				end
			end
		end
	end
end

-- cascades -------------------------------------------------------------------------------------------------------------
-- courbe d'un étage d'après ses huit plaques, de haut en bas : points, direction d de l'eau, axe w de la largeur
local function courbe(o, bandes)
	table.sort(bandes, function(a, b)
		return a.centre.Y > b.centre.Y
	end)
	local n = #bandes
	local d = ((bandes[n].centre - bandes[1].centre) * PLAT).Unit
	local w = Vector3.new(-d.Z, 0, d.X)
	local function demi(m): number
		local x = 0
		for s in m.sommets do
			x = math.max(x, math.abs((o.monde[s] - m.centre):Dot(w)))
		end
		return x
	end
	local P, L = {}, {}
	local l1, l2 = demi(bandes[1]), demi(bandes[n])
	for k = 0, n do
		local a, b = bandes[math.max(1, k)].centre, bandes[math.min(n, k + 1)].centre
		P[k] = (a + b) / 2
		L[k] = l1 + (l2 - l1) * k / n
	end
	P[0] = bandes[1].centre + (bandes[1].centre - bandes[2].centre) / 2
	P[n] = bandes[n].centre + (bandes[n].centre - bandes[n - 1].centre) / 2
	return { P = P, L = L, n = n, d = d, w = w }
end
-- point de la courbe à la hauteur r (0 = haut, n = bas) et normale vers l'extérieur
local function surCourbe(q, r: number): (Vector3, Vector3, number)
	local k = math.clamp(math.floor(r), 0, q.n - 1)
	local u = r - k
	local p = q.P[k]:Lerp(q.P[k + 1], u)
	local function pente(j: number): Vector3
		return (q.P[math.min(q.n, j + 1)] - q.P[math.max(0, j - 1)]).Unit
	end
	local t = pente(k):Lerp(pente(k + 1), u).Unit
	return p, (q.d - t * q.d:Dot(t)).Unit, q.L[k] + (q.L[k + 1] - q.L[k]) * u
end
local COLONNES = { -1, -0.74, -0.42, -0.1, 0.24, 0.52, 0.78, 1 }

-- nappe continue à la place des plaques ; tons = { moyen, clair, profond } ; deux = visible aussi de derrière
local function nappe(o, q, tons, graine: number, deux: boolean?)
	local rnd = Random.new(graine)
	local epais = math.min(1.1, q.L[0] * 0.16)
	local rangs, nors = {}, {}
	for r = -1, q.n do
		local p, n, l = surCourbe(q, math.max(0, r))
		if r == -1 then -- l'eau arrive à plat par-dessus la lèvre de pierre
			p, n = p - q.d * 1.5 + HAUT * 0.15, (q.d + HAUT * 2).Unit
		end
		rangs[r], nors[r] = {}, {}
		for j, u in COLONNES do
			local bord = math.abs(u) == 1
			local large = u * l * (if bord then rnd:NextNumber(0.93, 1.03) else 1)
			local bosse = epais * (1 - u * u) + (if bord then 0 else (if j % 2 == 0 then 0.16 else -0.1) * epais)
			rangs[r][j] = sommet(o, p + q.w * large + n * bosse)
			nors[r][j] = (n + q.w * u * 0.5).Unit
		end
	end
	-- filets : une teinte par colonne, du haut en bas, qui ondule doucement et blanchit vers le pied
	local function ton(j: number, r: number): Color3
		local a, b = tons[j % 3 + 1], tons[(j + 1 + j // 3) % 3 + 1]
		local c = a:Lerp(b, 0.25 + 0.25 * math.sin(r * 0.9 + j * 2.3 + graine))
		return c:Lerp(tons[2], math.clamp((r + 1) / (q.n + 1), 0, 1) ^ 2 * 0.6)
	end
	for r = -1, q.n - 1 do
		for j = 1, #COLONNES - 1 do
			local c1, c2 = ton(j, r), ton(j, r + 1)
			local a, b = rangs[r][j], rangs[r][j + 1]
			local e, f = rangs[r + 1][j], rangs[r + 1][j + 1]
			local na, nb, ne, nf = nors[r][j], nors[r][j + 1], nors[r + 1][j], nors[r + 1][j + 1]
			local vers = (na + nf).Unit
			face(o, a, b, e, { c1, c1, c2 }, { na, nb, ne }, vers)
			face(o, b, f, e, { c1, c2, c2 }, { nb, nf, ne }, vers)
			if deux then
				face(o, a, b, e, { c1, c1, c2 }, { -na, -nb, -ne }, -vers)
				face(o, b, f, e, { c1, c2, c2 }, { -nb, -nf, -ne }, -vers)
			end
		end
	end
end

-- filets d'écume posés sur la nappe ; dec = décalage entre le repère de la nappe et celui de la pièce
local function ecume(o, q, dec: Vector3, graine: number, deux: boolean?)
	local rnd = Random.new(graine)
	local epais = math.min(1.1, q.L[0] * 0.16)
	local combien = math.clamp(math.round(q.L[0] * 0.9), 4, 8)
	for i = 1, combien do
		local u = -0.86 + 1.72 * (i - 0.5) / combien + rnd:NextNumber(-0.06, 0.06)
		local long = rnd:NextNumber(2.6, 5)
		local r0 = (q.n - long) * rnd:NextNumber(0.15, 1)
		local large = rnd:NextNumber(0.03, 0.06) * q.L[0]
		local pas = 6
		local g, d, ng = {}, {}, {}
		for k = 0, pas do
			local p, n, l = surCourbe(q, r0 + long * k / pas)
			-- effilé en haut, plus large vers le bas, ondulant
			local e = large * math.max(0.08, math.sin((k / pas) ^ 1.6 * math.pi))
			local v = u + 0.03 * math.sin(k * 1.7 + i)
			local c = p + q.w * v * l + n * (epais * (1 - u * u) + 0.2 * epais + 0.05) + dec
			g[k], d[k], ng[k] = sommet(o, c - q.w * e), sommet(o, c + q.w * e), (n + q.w * u * 0.5).Unit
		end
		for k = 0, pas - 1 do
			local a, b = ng[k], ng[k + 1]
			face(o, g[k], d[k], g[k + 1], BLANC, { a, a, b }, a)
			face(o, d[k], d[k + 1], g[k + 1], BLANC, { a, b, b }, a)
			if deux then
				face(o, g[k], d[k], g[k + 1], BLANC, { -a, -a, -b }, -a)
				face(o, d[k], d[k + 1], g[k + 1], BLANC, { -a, -b, -b }, -a)
			end
		end
	end
end

-- plaques d'eau d'une pièce, par étage (huit plaques par étage)
local function plaques(o, teinte: Color3)
	local l = {}
	for _, m in o.morceaux do
		if #m.faces == 12 then
			local c = couleur(o, m)
			if math.abs(c.R - teinte.R) + math.abs(c.G - teinte.G) + math.abs(c.B - teinte.B) < 0.05 then
				table.insert(l, m)
			end
		end
	end
	return l
end
local EAU, EAU8, LAVE = Color3.fromHex("8ce0ff"), Color3.new(0.216, 0.804, 1), Color3.new(1, 0.4, 0.1)
local TONS = {
	eau = { Color3.fromHex("8fdcfb"), Color3.fromHex("d3f4ff"), Color3.fromHex("5fc0ec") },
	eau8 = { Color3.fromHex("4fd0fb"), Color3.fromHex("b4efff"), Color3.fromHex("2ba6e2") },
	-- multipliées par l'orange de la pièce (NEON dans Monde9.luau)
	lave = { Color3.new(1, 0.62, 0.35), Color3.new(1, 0.95, 0.8), Color3.new(0.8, 0.35, 0.2) },
}
local COURBES = {} -- étages de chaque cascade, relus par la pièce d'écume qui la suit dans la liste

local function cascade(nom: string, teinte: Color3, tons)
	return function(o)
		local l = plaques(o, teinte)
		if #l == 0 or #l % 8 ~= 0 then
			error(nom .. " : " .. #l .. " plaques d'eau, rien n'est changé", 0)
		end
		table.sort(l, function(a, b)
			return a.centre.Y > b.centre.Y
		end)
		COURBES[nom] = {}
		for e = 1, #l / 8 do
			local q = courbe(o, table.move(l, e * 8 - 7, e * 8, 1, {}))
			table.insert(COURBES[nom], q)
		end
		for _, m in l do
			retirer(o, m)
		end
		for e, q in COURBES[nom] do
			nappe(o, q, tons, #nom * 100 + e)
		end
		eclaircir(o, 0.2, 1) -- lèvres et bassins de pierre
	end
end
-- place d'une pièce unique dans le jeu (Monde9Data)
local function place(b: number, nom: string): Vector3
	local d = require(game.ServerScriptService.Server.World.Monde9Data[string.format("Biome%02d", b)])
	local k
	for i, n in d.names do
		if n[1] == nom then
			k = i
		end
	end
	for l in d.parts:gmatch("[^\n]+") do
		local q = {}
		for m in l:gmatch("%S+") do
			table.insert(q, tonumber(m))
		end
		if q[1] == k then
			return Vector3.new(q[2], q[3], q[4])
		end
	end
	error(nom .. " : place inconnue", 0)
end
local function ecumeCascade(b: number, nom: string)
	return function(o)
		if not COURBES[nom] then -- la nappe a été posée lors d'un lancement précédent : ses plaques sont dans l'archive
			local avant =
				AssetService:CreateMeshPartAsync(Content.fromUri("rbxassetid://" .. arch:GetAttribute(nom .. "__3")))
			local v = ouvrir(avant, ECH)
			cascade(nom, if b == 8 then EAU8 else EAU, TONS.eau)(v)
			v.em:Destroy()
		end
		local n = 0
		for _, m in o.morceaux do
			if #m.faces % 12 == 0 and m.taille.Y > 2.5 then
				retirer(o, m)
				n += 1
			end
		end
		if n < 6 then
			error(nom .. " : " .. n .. " filets d'écume, rien n'est changé", 0)
		end
		local dec = place(b, nom) - place(b, (nom:gsub("_vc$", "_glow_f9fcff")))
		for e, q in COURBES[nom] do
			ecume(o, q, dec, #nom * 100 + e + 50)
		end
	end
end

-- trois chutes du palais solaire : plaques, filets d'écume et boules de brume empilées à leur pied
local function palais(o)
	local l = plaques(o, EAU)
	attendu("plaques des chutes du palais", #l, 24)
	local chutes = {}
	for _, m in l do
		local dans
		for _, c in chutes do
			if ((c[1].centre - m.centre) * PLAT).Magnitude < 9 then
				dans = c
			end
		end
		if dans then
			table.insert(dans, m)
		else
			table.insert(chutes, { m })
		end
	end
	attendu("chutes du palais", #chutes, 3)
	local courbes = {}
	for k, c in chutes do
		attendu("plaques d'une chute", #c, 8)
		courbes[k] = courbe(o, c)
	end
	for _, m in l do
		retirer(o, m)
	end
	for _, m in o.morceaux do
		if m.absent then
			continue
		end
		local c = couleur(o, m)
		if c.R > 0.97 and c.G > 0.97 and c.B > 0.97 then
			for _, q in courbes do
				local d = ((m.centre - q.P[q.n]) * PLAT).Magnitude
				if #m.faces % 12 == 0 and d < 14 and m.taille.Y > 4 and m.taille.Y < 5 then
					retirer(o, m) -- filet d'écume
					break
				elseif #m.faces == 20 and d < 15 and m.taille.X > 7 and m.taille.X < 14 then
					retirer(o, m) -- brume (transparente dans Blender, boules opaques ici)
					break
				end
			end
		end
	end
	for k, q in courbes do
		nappe(o, q, TONS.eau, 900 + k, true)
		ecume(o, q, Vector3.zero, 950 + k, true)
	end
end

-- porte du désert ------------------------------------------------------------------------------------------------------
-- poutre droite d'un bout à l'autre (points au milieu de ses deux bouts) ; les huit coins du pavé d'origine suivent
local function poutre(o, m, a: Vector3, b: Vector3, haut: number, large: number, biais: number)
	local axe = (b - a).Unit
	local lat = Vector3.new(0, 0, 1)
	local v = lat:Cross(axe).Unit
	if v.Y < 0 then
		v = -v
	end
	-- repère d'origine de la pièce : long côté d'après ses propres sommets (elle était penchée)
	local loin, u = 0, nil
	for s in m.sommets do
		for t in m.sommets do
			local e = o.monde[s] - o.monde[t]
			if e.Magnitude > loin then
				loin, u = e.Magnitude, e
			end
		end
	end
	local signeX = if u.X < 0 then -1 else 1
	local groupes = { {}, {} }
	for s in m.sommets do
		local w = o.monde[s] - m.centre
		table.insert(groupes[if w.X * signeX > 0 == (signeX > 0) then 2 else 1], s)
	end
	for g, l in groupes do
		local bout = if g == 1 then a else b
		local milieu = 0
		for _, s in l do
			milieu += o.monde[s].Y
		end
		milieu /= #l
		for _, s in l do
			local w = o.monde[s]
			local dessus = w.Y > milieu
			local p = bout
				+ v * (if dessus then haut / 2 else -haut / 2)
				+ lat * (if w.Z > m.centre.Z then large / 2 else -large / 2)
			-- la cassure : le bout libre est en biais
			o.monde[s] = p + axe * (if g == (if biais > 0 then 2 else 1) then (if dessus then biais else 0) else 0)
		end
	end
	for _, f in m.faces do
		local ni = o.em:AddNormal(normaleDe(o, f))
		o.em:SetFaceNormals(f, { ni, ni, ni })
	end
end
local function linteau(o)
	local l = {}
	for _, m in o.morceaux do
		if #m.faces == 12 and m.centre.Y > 5 then
			table.insert(l, m)
		end
	end
	attendu("morceaux du linteau", #l, 2)
	table.sort(l, function(a, b)
		return a.centre.X < b.centre.X
	end)
	-- encastrés dans les obélisques (x = ± 44, large de 4 studs à cette hauteur), au-dessus du panneau (haut à 35,4)
	poutre(o, l[1], Vector3.new(-44, 13.2, 0), Vector3.new(8.4, 12.4, 0), 6.4, 6, 2.2)
	poutre(o, l[2], Vector3.new(9.4, 12.2, 0), Vector3.new(44, 13.2, 0), 6.4, 6.4, -2.2)
end

-- temple du sphinx : sphinx de droite (douze pavés), puis ses deux yeux dans la pièce lumineuse
local function sphinx(yeux: boolean?)
	return function(o)
		local n = 0
		for _, m in o.morceaux do
			local c = m.centre
			local ici = if yeux then c.Z > 0 else c.X > -62 and c.X < -36 and c.Y < 2 and math.abs(c.Z - 35.8) < 4
			if ici then
				retirer(o, m)
				n += 1
			end
		end
		attendu("morceaux du sphinx de droite", n, if yeux then 2 else 12)
		eclaircir(o, 1.01, 1)
	end
end

-- lave et néons --------------------------------------------------------------------------------------------------------
-- coupe en deux, au milieu de leur plus long côté, les triangles trop grands (la forme ne change pas)
local function decouper(o, m, maxi: number)
	local pile, faites = m.faces, {}
	while #pile > 0 do
		local f = table.remove(pile)
		local s = o.em:GetFaceVertices(f)
		local loin, k = 0, 1
		for i = 1, 3 do
			local e = (o.monde[s[i]] - o.monde[s[i % 3 + 1]]).Magnitude
			if e > loin then
				loin, k = e, i
			end
		end
		if loin <= maxi or #faites > 2500 then
			table.insert(faites, f)
			continue
		end
		local a, b, c = s[k], s[k % 3 + 1], s[(k + 1) % 3 + 1]
		local n = normaleDe(o, f)
		local milieu = sommet(o, (o.monde[a] + o.monde[b]) / 2)
		o.em:RemoveFace(f)
		for _, t in { { a, milieu, c }, { milieu, b, c } } do
			local g = face(o, t[1], t[2], t[3], BLANC, nil, n)
			if g then
				table.insert(pile, g)
			end
		end
	end
	m.faces = faites
end
-- facettes de lave : coulées claires et croûtes sombres suivent un bruit continu, une légère variation par facette
local function lave(maxi: number, pas: number)
	return function(o)
		local rnd = Random.new(77)
		for _, m in o.morceaux do
			if m.absent then
				continue
			end
			if m.taille.X > maxi or m.taille.Z > maxi or m.taille.Y > maxi then
				decouper(o, m, maxi)
			end
			for _, f in m.faces do
				local s = o.em:GetFaceVertices(f)
				local c = (o.monde[s[1]] + o.monde[s[2]] + o.monde[s[3]]) / 3
				local t = math.noise(c.X / pas + 3.7, c.Y / pas + 1.3, c.Z / pas - 5.1) + rnd:NextNumber(-0.16, 0.16)
				peindre(o, f, TONS.lave[if t > 0.13 then 2 elseif t < -0.2 then 3 else 1])
			end
		end
	end
end
-- le néon ignore la lumière : le volume est peint, plus clair vers le haut
local LUMIERE = Vector3.new(-0.35, 0.85, 0.4).Unit
local function modele(o)
	for _, m in o.morceaux do
		for _, f in m.faces do
			local v = 0.56 + 0.44 * math.clamp((normaleDe(o, f):Dot(LUMIERE) + 0.35) / 1.35, 0, 1)
			peindre(o, f, Color3.new(v, v, v))
		end
	end
end

-- liste complète -------------------------------------------------------------------------------------------------------
local function dossierDe(b: number)
	return source[string.format("Biome%02d", b)]
end
local function noms(b: number, motifs): { string }
	local l, vus = {}, {}
	for _, p in dossierDe(b):GetDescendants() do
		if p:IsA("MeshPart") and not vus[p.Name] and not p.Name:find("_blanc$") then
			for _, m in motifs do
				if p.Name:find(m) then
					vus[p.Name] = true
					table.insert(l, p.Name)
					break
				end
			end
		end
	end
	table.sort(l)
	return l
end
local LISTE = {} -- { biome, nom, fonction, depuis (archive « __2 »), copie }
local function ajouter(b: number, motifs, faire, options)
	for _, nom in noms(b, motifs) do
		table.insert(LISTE, { b, nom, faire, options })
	end
end
for b = 1, 9 do
	if b % 3 ~= 0 or b == 4 then -- un seul œuf de décor (déjà devenu coussin) aux biomes 3, 6 et 9
		ajouter(b, { "^U_Nid" .. b .. "_%d_vc$" }, nid(b))
	end
end
for _, t in TEINTES do
	ajouter(t[1], t[4], function(o)
		eclaircir(o, t[2], t[3])
	end)
end
-- chemin de la forêt repris depuis le maillage d'origine : la mousse avait été éclaircie autant que la terre
ajouter(2, { "^U_SolChemin2_vc$" }, function(o)
	eclaircir(o, 0.25, 1, function(c)
		return if c.G > c.R * 1.15 then 0.9 else 1.3
	end)
end, "__2")
for _, c in
	{
		{ 1, "U_Cascade1_vc" },
		{ 1, "U_Cascade1_001_vc" },
		{ 2, "U_Cascade2_vc" },
		{ 2, "U_Cascade2_001_vc" },
		{ 4, "U_Cascade4_vc" },
		{ 5, "U_Cascade5_vc" },
		{ 5, "U_Cascade5_001_vc" },
		{ 8, "U_Cascade8_vc" },
	}
do
	local b, nom = c[1], c[2]
	ajouter(
		b,
		{ "^" .. nom .. "$" },
		cascade(nom, if b == 8 then EAU8 else EAU, if b == 8 then TONS.eau8 else TONS.eau)
	)
	ajouter(b, { "^" .. nom:gsub("_vc$", "_glow_f9fcff") .. "$" }, ecumeCascade(b, nom))
end
ajouter(9, { "^U_PalaisSolaire_vc$" }, palais)
ajouter(3, { "^U_Seuil3_vc$" }, linteau)
ajouter(3, { "^U_TempleSphinx_vc$" }, sphinx())
ajouter(3, { "^U_TempleSphinx_glow_ff492a$" }, sphinx(true))
ajouter(6, { "^U_Cascade6_glow_ff5a14$" }, function(o)
	cascade("U_Cascade6_glow_ff5a14", LAVE, TONS.lave)(o)
end)
for _, l in
	{
		{ "^U_RiviereLave_glow_ff5a14$", 9, 13 },
		{ "^U_Forteresse_glow_ff5a14$", 9, 13 },
		{ "^U_Volcan2?_glow_ff5a14$", 14, 17 },
		{ "^U_Fissures_glow_ff5a14$", 5, 9 },
		{ "^U_Nid6_%d_glow_ff5a14$", 5, 4 },
		{ "^U_RepaireLave6_glow_ff5a14$", 5, 5 },
		{ "^[ML]_%w[%w_]*_glow_ff5a14$", 5, 4 },
	}
do
	ajouter(6, { l[1] }, lave(l[2], l[3]))
end
ajouter(6, { "_glow_ff6a19$", "_glow_ff6a2a$", "_glow_ffaf30$", "_glow_ffba6b$" }, modele)
ajouter(4, { "^[ML]_champi.*_glow_2fdfc7$", "^[ML]_champi.*_glow_b459ff$", "^[ML]_champi.*_glow_7dff99$" }, modele)
ajouter(4, { "_glow_b6ff59$", "_glow_a8ff59$" }, modele, "copie")
ajouter(8, { "_glow_ffd26a$" }, modele, "copie")

local etat = { faites = {}, erreurs = {}, total = #LISTE, rang = 0 }
_G.LOT23 = etat

if ETAPE == "annuler" then
	for nom, id in arch:GetAttributes() do
		local court = nom:match("^(.+)__3$")
		local p = court and (source:FindFirstChild(court, true) or nil)
		if court == "Gardien12_Corps" then
			p = game.ReplicatedStorage.Assets.Gardiens.Gardien12.Corps
		end
		if p and p:GetAttribute("Retouche3") then
			local neuf = AssetService:CreateMeshPartAsync(
				Content.fromUri("rbxassetid://" .. id),
				{ CollisionFidelity = p.CollisionFidelity, RenderFidelity = p.RenderFidelity }
			)
			local deux, avant = p.DoubleSided, p.Size
			p:ApplyMesh(neuf)
			p.Size = avant
			p.DoubleSided = deux
			p:SetAttribute("Retouche3", nil)
			table.insert(etat.faites, court)
		end
	end
	for _, p in source:GetDescendants() do
		if p:IsA("MeshPart") and p.Name:find("_blanc$") then
			p.Parent = arch.Parent
		end
	end
	return #etat.faites .. " maillages d'avant remis"
end

for rang, r in LISTE do
	etat.rang = rang
	local b, nom, faire, option = r[1], r[2], r[3], r[4]
	if SEULEMENT and not nom:find(SEULEMENT) then
		continue
	end
	local p = dossierDe(b):FindFirstChild(nom, true)
	local copie = option == "copie"
	local fait = if copie then dossierDe(b):FindFirstChild(nom .. "_blanc", true) else p:GetAttribute("Retouche3")
	if fait then
		continue
	end
	local ok, err = pcall(function()
		local depart = p
		if option == "__2" and arch:GetAttribute(nom .. "__2") then
			depart =
				AssetService:CreateMeshPartAsync(Content.fromUri("rbxassetid://" .. arch:GetAttribute(nom .. "__2")))
		end
		local o = ouvrir(depart, ECH)
		faire(o)
		local mn, mx = Vector3.one * 1e9, Vector3.one * -1e9
		for _, w in o.monde do
			mn, mx = mn:Min(w), mx:Max(w)
		end
		-- un triangle de quelques millièmes de stud garde l'encombrement d'origine
		for _, coin in
			{
				if (mn + o.demi).Magnitude > 1e-3 then -o.demi else false,
				if (o.demi - mx).Magnitude > 1e-3 then o.demi else false,
			}
		do
			if coin then
				local s = {}
				for k, d in { Vector3.zero, Vector3.new(0.004, 0, 0), Vector3.new(0, 0.004, 0) } do
					s[k] = sommet(o, coin - d * math.sign(coin.X))
				end
				local f = o.em:AddTriangle(s[1], s[2], s[3])
				local ni, ci = o.em:AddNormal(HAUT), o.em:AddColor(Color3.new(0.5, 0.5, 0.5), 1)
				o.em:SetFaceNormals(f, { ni, ni, ni })
				o.em:SetFaceColors(f, { ci, ci, ci })
			end
		end
		for s, w in o.monde do
			o.em:SetPosition(s, w / o.ech)
		end
		o.em:RemoveUnused()
		local titre = string.format("Decor %02d %s%s", b, (nom:gsub("_", " ")), if copie then " blanc" else "")
		local neuf = AssetService:CreateMeshPartAsync(
			Content.fromUri("rbxassetid://" .. publier(o.em, titre)),
			{ CollisionFidelity = p.CollisionFidelity, RenderFidelity = p.RenderFidelity }
		)
		if (neuf.MeshSize - p.MeshSize).Magnitude > 0.05 then
			error("encombrement changé, rien n'est posé (" .. tostring(neuf.MeshSize) .. ")", 0)
		end
		local deux, avant, faces = p.DoubleSided, p.Size, #o.em:GetFaces()
		if copie then
			neuf.Name = nom .. "_blanc"
			neuf.Size = avant
			neuf.DoubleSided = deux
			neuf.Anchored = true
			neuf.Parent = p.Parent
		else
			arch:SetAttribute(nom .. "__3", p.MeshId:match("%d+"))
			p:ApplyMesh(neuf)
			p.Size = avant
			p.DoubleSided = deux
			p:SetAttribute("Retouche3", 1)
		end
		o.em:Destroy()
		table.insert(
			etat.faites,
			string.format("%s%s : %d → %d faces", nom, if copie then "_blanc" else "", o.faces, faces)
		)
	end)
	if not ok then
		table.insert(etat.erreurs, nom .. " : " .. tostring(err))
	end
end

-- Primordrake (texture gardée : les faces sont seulement retirées)
local corps = game.ReplicatedStorage:FindFirstChild("Assets")
corps = corps and corps:FindFirstChild("Gardiens")
corps = corps and corps:FindFirstChild("Gardien12")
corps = corps and corps:FindFirstChild("Corps")
if corps and not _G.BANC and not corps:GetAttribute("Retouche3") and not SEULEMENT then
	local ok, err = pcall(function()
		local o = ouvrir(corps, corps.Size.X / corps.MeshSize.X)
		local n = 0
		for _, m in o.morceaux do
			local c = m.centre
			if #m.faces == 12 and c.Z < -4.8 and c.Z > -5 and c.Y < -2.4 and c.Y > -4.2 and math.abs(c.X) < 1.8 then
				retirer(o, m)
				n += 1
			end
		end
		attendu("plaques du plastron", n, 15)
		o.em:RemoveUnused()
		local neuf = AssetService:CreateMeshPartAsync(
			Content.fromUri("rbxassetid://" .. publier(o.em, "Gardien 12 Corps")),
			{ CollisionFidelity = corps.CollisionFidelity, RenderFidelity = corps.RenderFidelity }
		)
		if (neuf.MeshSize - corps.MeshSize).Magnitude > 0.05 then
			error("encombrement changé, rien n'est posé", 0)
		end
		local texture, taille, deux = corps.TextureID, corps.Size, corps.DoubleSided
		arch:SetAttribute("Gardien12_Corps__3", corps.MeshId:match("%d+"))
		corps:ApplyMesh(neuf)
		corps.TextureID, corps.Size, corps.DoubleSided = texture, taille, deux
		corps:SetAttribute("Retouche3", 1)
		table.insert(etat.faites, "Gardien12.Corps : 15 plaques retirées")
		o.em:Destroy()
	end)
	if not ok then
		table.insert(etat.erreurs, "Gardien12.Corps : " .. tostring(err))
	end
end
etat.fini = true
return string.format(
	"%d pièces retouchées, %d erreurs\n%s",
	#etat.faites,
	#etat.erreurs,
	table.concat(etat.erreurs, "\n")
) .. "\n" .. table.concat(etat.faites, "\n")
