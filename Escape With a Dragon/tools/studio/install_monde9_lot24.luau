--!nocheck
-- Lot 24 (deuxième contrôle en 3D du 2026-12-24) : retouches des maillages des biomes, faites dans Studio (mode Édition). À
-- lancer APRÈS install_monde9_lot23.luau. Rejouable : une pièce déjà retouchée (attribut « Retouche4 ») est laissée telle
-- quelle ; son identifiant d'avant est rangé sous « <nom>__4 » dans ServerStorage.ArchivesMonde9.AvantRetouche.
-- L'encombrement des pièces ne change pas : Monde9Data reste valable. Les biomes 10 à 12 reprennent les mêmes pièces.
--   arcs, géodes : les cristaux pendaient dans le vide ou semblaient collés à la roche ; chacun sort d'une gangue de pierre,
--                  ajoutée à l'arc ou à la coquille (les cristaux, eux, ne bougent pas)
--   repaires     : le fond noir (boîte de 40 x 32) dépassait de l'arche ; il en prend la forme, bord caché dans les rochers
--   glaçons      : ôtés de leur rang dans le vide, neuf nouveaux accrochés sous les rochers de l'arche (U_Repaire5_vc)
--   néons        : bobine du biome 7 et clé de voûte de la porte 5, volume peint dans les couleurs de sommets
--   éclairs      : arcs des deux pylônes retirés du jeu ; cuivre : anneaux plus larges que le cristal, centrés sur lui
--   fissures     : bandes mises bout à bout (elles étaient centrées sur leur point de départ), effilées
--   aurore       : quatre rideaux continus au lieu de barres séparées
--   lave         : tons fondus (rivière à cœur clair et bords sombres, douves, cascade, volcans, repaire, nids, roches)
--                  au lieu de grands triangles jaunes, orange et rouges
--   nuages       : ronds, dessus clair, dessous sombre, au lieu de blocs anguleux presque noirs
--   portes 3, 4  : trou du linteau refermé ; lianes accrochées à la racine
-- ETAPE = "annuler" remet les maillages d'avant. Essayé hors Studio par tools/apercu/biomes.luau (_G.BANC).
local ETAPE = "tout"
local SEULEMENT = nil -- motif de nom : ne traite que ces pièces (nil = toutes)
local AssetService = game:GetService("AssetService")
local ServerStorage = game:GetService("ServerStorage")
local A = Enum.MeshAttribute
local source = ServerStorage.Monde9Meshes
local ECH = 0.411 -- studs du jeu par unité de maillage importé
local BLANC = Color3.new(1, 1, 1)
local HAUT = Vector3.new(0, 1, 0)
local V = Vector3.new

local function publier(em, titre: string): string
	for _ = 1, 8 do
		local ok, r = pcall(function()
			return AssetService:CreatePlatformContentAsync(em, Enum.AssetType.Mesh, { Name = titre })
		end)
		if ok then
			return tostring(r.Uri):match("%d+") :: string
		elseif typeof(r) == "table" and r.Code == "RateLimited" then
			task.wait((r.RetryAfter or 20) + 1)
		elseif typeof(r) == "table" and r.Code == "UploadFailed" then
			task.wait(3) -- le serveur répond parfois « 500 » (5 envois sur 57 le 2026-12-24) : on recommence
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
	return {
		nom = part.Name,
		em = em,
		ech = ech,
		monde = monde,
		morceaux = morceaux,
		faces = #fs,
		demi = part.MeshSize * ech / 2,
	}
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

-- outils du lot 24 -----------------------------------------------------------------------------------------------------
local function maillageDe(b: number, nom: string)
	return ouvrir(source[string.format("Biome%02d", b)]:FindFirstChild(nom, true), ECH)
end

-- places d'une pièce dans le jeu (Monde9Data) : repère et taille de chaque exemplaire
local PLACES = {}
local function places(b: number, nom: string)
	if not PLACES[b] then
		local d = require(game.ServerScriptService.Server.World.Monde9Data[string.format("Biome%02d", b)])
		PLACES[b] = {}
		for l in d.parts:gmatch("[^\n]+") do
			local q = {}
			for m in l:gmatch("%S+") do
				table.insert(q, tonumber(m))
			end
			if #q >= 16 then
				local n = d.names[q[1]][1]
				PLACES[b][n] = PLACES[b][n] or {}
				table.insert(PLACES[b][n], {
					cf = CFrame.new(q[2], q[3], q[4], q[5], q[6], q[7], q[8], q[9], q[10], q[11], q[12], q[13]),
					taille = V(q[14], q[15], q[16]),
				})
			end
		end
	end
	return PLACES[b][nom] or error(nom .. " : place inconnue", 0)
end
-- fonction qui passe du repère de la pièce `x` à celui de la pièce `y` (posées ensemble dans le jeu)
local function passage(b: number, x, y)
	local q = places(b, y.nom)[1]
	local p, pres = nil, 1e9
	for _, r in places(b, x.nom) do
		local d = (r.cf.Position - q.cf.Position).Magnitude
		if d < pres then
			p, pres = r, d
		end
	end
	local kx, ky = p.taille.Y / (2 * x.demi.Y), q.taille.Y / (2 * y.demi.Y)
	local rel = q.cf:ToObjectSpace(p.cf)
	return function(w: Vector3): Vector3
		return (rel * (w * kx)) / ky
	end
end

-- cristal à n pans (4n - 2 faces, monde9/lib9.py « shard ») : pied, pointe, rayon
local function eclat(o, m, vers)
	local pts, vus = {}, {}
	for s in m.sommets do
		local w = o.monde[s]
		local cle = string.format("%d,%d,%d", math.round(w.X * 40), math.round(w.Y * 40), math.round(w.Z * 40))
		if not vus[cle] then
			vus[cle] = true
			table.insert(pts, if vers then vers(w) else w)
		end
	end
	local n = (#m.faces + 2) / 4
	local function loinDe(c: Vector3)
		table.sort(pts, function(a, b)
			return (a - c).Magnitude > (b - c).Magnitude
		end)
	end
	local c = Vector3.zero
	for _, w in pts do
		c += w / #pts
	end
	loinDe(c)
	local pointe = pts[1]
	loinDe(pointe)
	local pied, rayon = Vector3.zero, 0
	for i = 1, n do
		pied += pts[i] / n
	end
	for i = 1, n do
		rayon += (pts[i] - pied).Magnitude / n
	end
	return { pied = pied, pointe = pointe, rayon = rayon, axe = (pointe - pied).Unit, long = (pointe - pied).Magnitude }
end

-- endroits où une droite (point p, direction d) SORT des faces d'un maillage
local function sorties(o, faces, p: Vector3, d: Vector3)
	local l = {}
	for _, f in faces do
		local s = o.em:GetFaceVertices(f)
		local a, b, c = o.monde[s[1]], o.monde[s[2]], o.monde[s[3]]
		local n = (b - a):Cross(c - a)
		local k = n:Dot(d)
		if k > 1e-6 then
			local t = n:Dot(a - p) / k
			local w = p + d * t
			if
				(b - a):Cross(w - a):Dot(n) >= 0
				and (c - b):Cross(w - b):Dot(n) >= 0
				and (a - c):Cross(w - c):Dot(n) >= 0
			then
				table.insert(l, { t = t, face = f })
			end
		end
	end
	return l
end

-- manchon : suite d'anneaux { centre, rayon } le long d'un axe, facettes à plat ; un rayon nul ferme le bout
local function manchon(o, anneaux, axe: Vector3, pans: number, col: Color3, rnd, bosses: number)
	local u = axe:Cross(if math.abs(axe.Z) < 0.8 then V(0, 0, 1) else V(1, 0, 0)).Unit
	local v = axe:Cross(u)
	local rangs = {}
	local tour = rnd:NextNumber(0, 1)
	for i, q in anneaux do
		rangs[i] = {}
		for k = 1, pans do
			local a = (k + tour + i * 0.5) / pans * 2 * math.pi
			local r = q[2] * (1 + rnd:NextNumber(-bosses, bosses))
			rangs[i][k] = sommet(o, q[1] + (u * math.cos(a) + v * math.sin(a)) * r)
		end
	end
	for i = 1, #anneaux - 1 do
		local milieu = (anneaux[i][1] + anneaux[i + 1][1]) / 2
		for k = 1, pans do
			local j = k % pans + 1
			local a, b, c, d = rangs[i][k], rangs[i][j], rangs[i + 1][k], rangs[i + 1][j]
			local vers = (o.monde[a] + o.monde[b] + o.monde[c] + o.monde[d]) / 4 - milieu
			for _, t in { { a, b, c }, { b, d, c } } do
				local g = rnd:NextNumber(0.9, 1.12)
				face(
					o,
					t[1],
					t[2],
					t[3],
					Color3.new(math.min(1, col.R * g), math.min(1, col.G * g), math.min(1, col.B * g)),
					nil,
					vers
				)
			end
		end
	end
end

-- couleur de sommet qui, multipliée par celle de la pièce au néon, s'affiche `vue` (loi mesurée : Shared/Util/Neon.luau)
local function neon(vue: Color3, piece: Color3): Color3
	local gris = 0.3 * vue.R + 0.59 * vue.G + 0.11 * vue.B
	local function canal(v: number, p: number): number
		local x = math.clamp((gris + (v - gris) / 1.1 - 0.5) / 1.1 + 0.5, 0, 1)
		local l = math.sqrt((if x <= 0.04045 then x / 12.92 else ((x + 0.055) / 1.055) ^ 2.4) / 19)
		return math.clamp((if l <= 0.0031308 then l * 12.92 else 1.055 * l ^ (1 / 2.4) - 0.055) / p, 0, 1)
	end
	return Color3.new(canal(vue.R, piece.R), canal(vue.G, piece.G), canal(vue.B, piece.B))
end
local function rampe(tons, t: number): Color3
	local k = math.clamp(t, 0, 0.9999) * (#tons - 1)
	local i = math.floor(k)
	return tons[i + 1]:Lerp(tons[i + 2], k - i)
end

-- cristaux des arcs et des géodes (biome 8) ------------------------------------------------------------------------------
-- chaque cristal sort d'une gangue de roche, ajoutée à la pierre qui le porte. Sous les arcs, il pendait jusqu'à 8 studs trop
-- bas ; dans les géodes, il s'enfonçait à peine dans une roche lisse et sombre, et semblait flotter devant.
local function gangues(base: string, nb: number, pans: number, manques: number?)
	return function(o)
		local rnd, n, enfouis = Random.new(#base * 7 + nb), 0, 0
		local roche = {}
		for _, m in o.morceaux do
			table.move(m.faces, 1, #m.faces, #roche + 1, roche)
		end
		for _, p in source.Biome08:GetDescendants() do
			if p:IsA("MeshPart") and p.Name:find("^" .. base .. "_glow_%x+$") then
				local g = maillageDe(8, p.Name)
				local vers = passage(8, g, o)
				for _, m in g.morceaux do
					local q = eclat(g, m, vers)
					local r = q.rayon
					-- dernière sortie de la roche avant le milieu du cristal ; à défaut, la plus proche derrière le pied
					local avant, apres
					for _, x in sorties(o, roche, q.pied, q.axe) do
						if x.t >= 0 and x.t < 0.6 * q.long and (not apres or x.t > apres.t) then
							apres = x
						elseif x.t < 0 and x.t > -30 and (not avant or x.t > avant.t) then
							avant = x
						end
					end
					local x = apres or avant
					n += 1
					if not x then
						enfouis += 1 -- tout entier dans la pierre ou sous le sol
						continue
					end
					local ici = o.em:GetFaceColors(x.face)
					local col = if ici and ici[1] then o.em:GetColor(ici[1]) else couleur(o, o.morceaux[1])
					-- socle évasé dans la roche, taille plus fine s'il y a du vide, bourrelet au pied, bord refermé dans le cristal
					local s = math.max(x.t, 0)
					local anneaux = { { q.pied + q.axe * (x.t - 1.7 * r), 1.75 * r } }
					if x.t < -0.5 * r then
						table.insert(anneaux, { q.pied + q.axe * (x.t + 0.25 * r), 1.5 * r })
						table.insert(anneaux, { q.pied + q.axe * (x.t * 0.4), 1.22 * r })
					end
					table.insert(anneaux, { q.pied + q.axe * (s + 0.7 * r), 1.36 * r })
					table.insert(anneaux, { q.pied + q.axe * (s + 1.6 * r), 0.93 * r })
					manchon(o, anneaux, q.axe, pans, col, rnd, 0.11)
				end
				g.em:Destroy()
			end
		end
		attendu("cristaux à enchâsser", n, nb)
		if enfouis > (manques or 1) then
			error(string.format("%s : %d cristaux sans roche derrière eux, rien n'est changé", o.nom, enfouis), 0)
		end
	end
end

-- repaires des gardiens --------------------------------------------------------------------------------------------------
-- rochers de l'arche (13), rangés d'un pied à l'autre
local function arche(o)
	local l = {}
	for _, m in o.morceaux do
		if #m.faces == 20 and m.taille.Y > 9 then
			table.insert(l, m)
		end
	end
	attendu("rochers de l'arche", #l, 13)
	table.sort(l, function(a, b)
		return a.centre.Z < b.centre.Z
	end)
	return l
end
-- le fond noir passe par le cœur des rochers : l'ouverture reste noire, rien ne dépasse de côté ni au-dessus
local function fond(o)
	local rocs, boite, n = arche(o), nil, 0
	for _, m in o.morceaux do
		if #m.faces == 12 and math.abs(m.taille.Z - 40) < 1 and math.abs(m.taille.Y - 32) < 1 then
			boite, n = m, n + 1
		end
	end
	attendu("fond noir", n, 1)
	local noir, bas, x1 = couleur(o, boite), boite.min.Y, boite.min.X
	retirer(o, boite)
	local tour = { V(0, bas, rocs[1].centre.Z) }
	for _, m in rocs do
		table.insert(tour, V(0, m.centre.Y, m.centre.Z))
	end
	table.insert(tour, V(0, bas, rocs[13].centre.Z))
	local devant, derriere = {}, {}
	for i, w in tour do
		devant[i], derriere[i] = sommet(o, w + V(x1, 0, 0)), sommet(o, w + V(x1 + 2, 0, 0))
	end
	local milieu = V(0, bas, (tour[1].Z + tour[15].Z) / 2)
	local ca, cb = sommet(o, milieu + V(x1, 0, 0)), sommet(o, milieu + V(x1 + 2, 0, 0))
	for i = 1, #tour - 1 do
		local dehors = (tour[i] + tour[i + 1]) / 2 - milieu
		face(o, ca, devant[i], devant[i + 1], noir, nil, V(-1, 0, 0))
		face(o, cb, derriere[i], derriere[i + 1], noir, nil, V(1, 0, 0))
		face(o, devant[i], devant[i + 1], derriere[i], noir, nil, dehors)
		face(o, devant[i + 1], derriere[i + 1], derriere[i], noir, nil, dehors)
	end
	return rocs, x1, milieu.Z
end
-- repaire de glace : neuf glaçons pendus aux rochers, devant le noir. Ils étaient en rang à 30 studs de haut, sans rien
-- toucher ; leur propre pièce (U_RepaireGlace5_vc) est trop basse pour les remonter, ils passent dans celle de l'arche.
local GLACE = { Color3.fromHex("dff4ff"), Color3.fromHex("b9e4ff") }
local function fondGlace(o)
	local rocs, x1, z0 = fond(o)
	local faces, rnd = {}, Random.new(5)
	for _, m in rocs do
		table.move(m.faces, 1, #m.faces, #faces + 1, faces)
	end
	for i = -4, 4 do
		local r = rnd:NextNumber(0.75, 1.05) * (1 - 0.05 * math.abs(i))
		local p = V(x1 - 1.5 - rnd:NextNumber(0, 0.4), 60, z0 + i * 2.5 + rnd:NextNumber(-0.6, 0.6))
		-- dessous le plus bas des rochers à cet endroit
		local bas = 0
		for _, x in sorties(o, faces, p, V(0, -1, 0)) do
			bas = math.max(bas, x.t)
		end
		local long = (if i % 2 == 0 then 8.5 else 5.5) * (1 - 0.07 * math.abs(i)) * rnd:NextNumber(0.85, 1.15)
		local haut = p - V(0, bas - 1.2 - 1.2 * r, 0)
		local tete = p - V(rnd:NextNumber(-0.3, 0.3), bas + long, rnd:NextNumber(-0.3, 0.3))
		manchon(o, {
			{ haut + V(0, 0.2, 0), 0 },
			{ haut, 1.25 * r },
			{ haut:Lerp(tete, 0.45), 0.7 * r },
			{ tete, 0 },
		}, V(0, -1, 0), 5, GLACE[i % 2 + 1], rnd, 0.08)
	end
end
local function glacons(o)
	local n = 0
	for _, m in o.morceaux do
		if #m.faces == 14 and math.abs(m.centre.Z) < 27 then
			retirer(o, m)
			n += 1
		end
	end
	attendu("glaçons", n, 18)
end

-- cristaux au néon -------------------------------------------------------------------------------------------------------
-- le néon ignore la lumière : la taille se peint. Tons tels que le joueur les voit, du plus éclairé au plus sombre
local TONS = {
	Color3.fromRGB(205, 250, 255),
	Color3.fromRGB(96, 214, 255),
	Color3.fromRGB(34, 142, 232),
	Color3.fromRGB(16, 84, 176),
}
-- plus soutenus sur la porte 5, dont l'arche est presque blanche
local TONS_CLEF = {
	Color3.fromRGB(140, 230, 255),
	Color3.fromRGB(64, 184, 255),
	Color3.fromRGB(26, 122, 224),
	Color3.fromRGB(14, 70, 160),
}
local SOLEIL = V(-0.5, 0.62, 0.6).Unit
-- un groupe de faces = une facette de la pierre, un seul ton ; `deuxCotes` : éclairée pareil devant et derrière
local function tailler(o, groupes, piece: Color3, tons, deuxCotes: boolean?)
	for _, g in groupes do
		local n = Vector3.zero
		for _, f in g do
			n += normaleDe(o, f)
		end
		n = n.Unit
		local d = (if deuxCotes then V(n.X, n.Y, math.abs(n.Z)) else n):Dot(SOLEIL)
		local c = neon(tons[if d > 0.62 then 1 elseif d > 0.12 then 2 elseif d > -0.36 then 3 else 4], piece)
		for _, f in g do
			peindre(o, f, c)
		end
	end
end
-- six cristaux de la grande bobine ; le cœur (80 faces) et les anneaux du sol (96) gardent leur lueur unie
local function bobine(o)
	local n = 0
	for _, m in o.morceaux do
		if #m.faces == 22 then
			local facettes = {}
			for _, f in m.faces do
				table.insert(facettes, { f })
			end
			tailler(o, facettes, Color3.fromHex("6ad0ff"), TONS)
			n += 1
		end
	end
	attendu("cristaux de la bobine", n, 6)
end
-- clé de voûte de la porte 5 : un pavé uni devient une pierre taillée, dans la même boîte. L'arche a une coupe en losange
-- (arête à 3,9 studs du milieu) : les deux pointes de côté restent en avant de cette arête, sinon elle les couperait.
local function clef(o)
	attendu("clé de voûte", #o.morceaux, 1)
	attendu("faces de la clé", #o.morceaux[1].faces, 12)
	retirer(o, o.morceaux[1])
	local d, faces = o.demi, {}
	local tour = { { 1, 0, 1 }, { 0.72, 0.66, 0.75 }, { 0, 1, 0.4 }, { -0.72, 0.66, 0.75 } }
	local bords = {}
	for sens = -1, 1, 2 do
		local table_, bord = {}, {}
		for k = 1, 8 do
			local q = tour[(k - 1) % 4 + 1]
			local x, y = if k > 4 then -q[1] else q[1], if k > 4 then -q[2] else q[2]
			table_[k] = sommet(o, V(x * 0.5 * d.X, y * 0.5 * d.Y, sens * d.Z))
			bord[k] = sommet(o, V(x * d.X, y * d.Y, sens * q[3] * d.Z))
		end
		bords[sens] = bord
		local dessus = {}
		for k = 1, 8 do
			local j = k % 8 + 1
			local vers = (o.monde[bord[k]] + o.monde[bord[j]]) / 2
			table.insert(faces, {
				face(o, table_[k], table_[j], bord[k], BLANC, nil, vers),
				face(o, table_[j], bord[j], bord[k], BLANC, nil, vers),
			})
			if k > 1 and k < 8 then
				table.insert(dessus, face(o, table_[1], table_[k], table_[j], BLANC, nil, V(0, 0, sens)))
			end
		end
		table.insert(faces, dessus)
	end
	for k = 1, 8 do
		local j = k % 8 + 1
		local a, b, c, e = bords[-1][k], bords[-1][j], bords[1][k], bords[1][j]
		local vers = (o.monde[a] + o.monde[b]) * V(1, 1, 0)
		table.insert(faces, { face(o, a, b, c, BLANC, nil, vers), face(o, b, e, c, BLANC, nil, vers) })
	end
	tailler(o, faces, Color3.fromHex("7edfff"), TONS_CLEF, true)
end

-- biome 7 : éclairs et cuivre --------------------------------------------------------------------------------------------
-- pylônes d'un même côté, dans l'ordre (biomes9.py l. 532-551) ; ceux de rang 2 et 5 sont retirés par Monde9.hidesSpot
local function eclairs(o)
	local p = {}
	for _, q in places(7, "M_pylone_vc") do
		table.insert(p, q.cf.Position)
	end
	attendu("pylônes", #p, 8)
	local centre = places(7, o.nom)[1].cf.Position
	local arcs = { { 1, 3 }, { 3, 5, true }, { 5, 7, true }, { 2, 4, true }, { 4, 6 }, { 6, 8 } } -- true : à retirer
	local n = 0
	for _, m in o.morceaux do
		local pres, choix = 1e9, nil
		for _, a in arcs do
			local u, v = p[a[1]] - centre, p[a[2]] - centre
			local d = (v - u) * V(1, 0, 1)
			local w = (m.centre - u) * V(1, 0, 1)
			local e = (w - d * math.clamp(w:Dot(d) / d:Dot(d), 0, 1)).Magnitude
			if e < pres then
				pres, choix = e, a
			end
		end
		if choix[3] then
			n += #m.faces / 12
			retirer(o, m)
		end
	end
	attendu("tronçons d'éclair sans pylône", n, 27)
end
-- anneaux de cuivre : rayon 2,6 à 1,85 pour un cristal de rayon 2,2 et penché ; ils suivent son axe
local function cuivre(cristal: string)
	return function(o)
		local g = maillageDe(7, cristal)
		local vers = passage(7, g, o)
		local axe
		for _, m in g.morceaux do
			if #m.faces == 22 then
				axe = eclat(g, m, vers)
			end
		end
		g.em:Destroy()
		local l = {}
		for _, m in o.morceaux do
			if m.taille.Y < 1 then
				table.insert(l, m)
			end
		end
		attendu("anneaux de cuivre", #l, 4)
		table.sort(l, function(a, b)
			return a.centre.Y < b.centre.Y
		end)
		for k, m in l do
			local c = axe.pied + axe.axe * ((m.centre.Y - axe.pied.Y) / axe.axe.Y)
			local r = (m.taille.X + m.taille.Z) / 4 - 0.32 -- du centre au milieu du cuivre
			for s in m.sommets do
				local w = o.monde[s]
				local d = (w - m.centre) * V(1, 0, 1)
				o.monde[s] = V(c.X, w.Y, c.Z) + d.Unit * (d.Magnitude + 2.98 - 0.07 * k - r)
			end
		end
	end
end

-- fissures du sol --------------------------------------------------------------------------------------------------------
-- bande posée à plat : axe de sa longueur, d'après ses faces du dessus
local function bande(o, m)
	for _, f in m.faces do
		if math.abs(normaleDe(o, f).Y) > 0.9 then
			local s, c = o.em:GetFaceVertices(f), {}
			for i = 1, 3 do
				c[i] = o.monde[s[i % 3 + 1]] - o.monde[s[i]]
			end
			table.sort(c, function(a, b)
				return a.Magnitude > b.Magnitude
			end)
			return { m = m, c = m.centre, u = c[2].Unit, long = c[2].Magnitude, large = c[3].Magnitude }
		end
	end
	return nil
end
-- chaque bande était centrée sur son point de départ (cq10.py l. 163, 189, 205) : la suivante commence donc à une longueur
-- entière de ce centre. On retrouve ainsi les chaînes, puis on avance chaque bande d'une demi-longueur.
local function fissures(large: number, nb: number)
	return function(o)
		local l, plats = {}, {}
		for _, m in o.morceaux do
			if #m.faces == 24 and m.taille.Y < 0.1 then -- deux bandes qui se touchent par un coin
				for k = 0, 1 do
					local x = { faces = table.move(m.faces, k * 12 + 1, k * 12 + 12, 1, {}), sommets = {} }
					local mn, mx = V(1e9, 1e9, 1e9), V(-1e9, -1e9, -1e9)
					for _, f in x.faces do
						for _, v in o.em:GetFaceVertices(f) do
							x.sommets[v] = true
							mn, mx = mn:Min(o.monde[v]), mx:Max(o.monde[v])
						end
					end
					x.centre, x.taille = (mn + mx) / 2, mx - mn
					table.insert(plats, x)
				end
			elseif #m.faces == 12 and m.taille.Y < 0.1 then
				table.insert(plats, m)
			end
		end
		for _, m in plats do
			local q = bande(o, m)
			if q and math.abs(q.large - large) < 0.02 and q.long > 0.9 and q.long < 3.3 then
				table.insert(l, q)
			end
		end
		attendu("bandes des fissures", #l, nb)
		for _, q in l do
			for _, r in l do
				if r ~= q and not r.avant then
					for _, sens in { 1, -1 } do
						if ((q.c + q.u * sens * q.long - r.c) * V(1, 0, 1)).Magnitude < 0.06 then
							q.suite, r.avant, q.u = r, q, q.u * sens
						end
					end
				end
				if q.suite then
					break
				end
			end
		end
		local seules = 0
		for _, q in l do
			if not q.avant then
				local chaine, x = {}, q
				while x and #chaine < 8 do
					table.insert(chaine, x)
					x = x.suite
				end
				seules += if #chaine == 1 then 1 else 0
				for i, r in chaine do
					if i > 1 and i == #chaine and r.u:Dot(chaine[i - 1].u) < 0 then
						r.u = -r.u -- le dernier tronçon continue vers l'avant
					end
					-- largeur aux deux bouts : naît fine, s'ouvre, s'effile
					local w0 = if i == 1 then 0.5 else 1.75 - 1.35 * (i - 1) / #chaine
					local w1 = if i == #chaine then 0.3 else 1.75 - 1.35 * i / #chaine
					local lat = V(-r.u.Z, 0, r.u.X)
					for s in r.m.sommets do
						local d = o.monde[s] - r.c
						local bout = if d:Dot(r.u) > 0 then w1 else w0
						local w = o.monde[s] + r.u * (r.long / 2) + lat * d:Dot(lat) * (bout - 1)
						o.monde[s] = w:Max(-o.demi):Min(o.demi)
					end
				end
			end
		end
		if seules > nb * 0.04 then
			error(string.format("%s : %d bandes sans suite, rien n'est changé", o.nom, seules), 0)
		end
	end
end

-- aurores (biome 5) ------------------------------------------------------------------------------------------------------
-- 56 bandes hautes et 56 franges séparées deviennent un rideau continu : un rayon par bande, un pli entre deux
local function aurore(o)
	local hautes, basses = {}, {}
	for _, m in o.morceaux do
		table.insert(if m.taille.Y > 15 then hautes else basses, m)
	end
	attendu("bandes de l'aurore", #hautes, 56)
	attendu("franges de l'aurore", #basses, 56)
	local claire, sombre = couleur(o, hautes[1]), couleur(o, basses[1])
	local function parX(a, b)
		return a.centre.X < b.centre.X
	end
	table.sort(hautes, parX)
	table.sort(basses, parX)
	local rangs = {}
	local function colonne(x: number, z: number, haut: number, bas: number, frange: number, pli: number)
		local h = haut - bas
		local c = {
			sommet(o, V(x, haut, z + pli)),
			sommet(o, V(x, bas + h * 0.45, z + pli * 0.6)),
			sommet(o, V(x, bas, z)),
			sommet(o, V(x, frange, z - pli * 0.5)),
		}
		table.insert(rangs, { c = c, rayon = pli == 0 })
	end
	for i, m in hautes do
		local f, g = basses[i], hautes[i + 1]
		if i == 1 then
			colonne(-o.demi.X, m.centre.Z, m.min.Y + 2, m.min.Y, f.min.Y + 4, 1)
		end
		colonne(m.centre.X, m.centre.Z, m.max.Y, m.min.Y, f.min.Y, 0)
		if g then
			local a, b = (m.max.Y + g.max.Y) / 2, (m.min.Y + g.min.Y) / 2
			colonne(
				(m.centre.X + g.centre.X) / 2,
				(m.centre.Z + g.centre.Z) / 2,
				a - (a - b) * 0.2,
				b,
				(f.min.Y + basses[i + 1].min.Y) / 2 + 2.5,
				1.8
			)
		else
			colonne(o.demi.X, m.centre.Z, m.min.Y + 2, m.min.Y, f.min.Y + 4, 1)
		end
	end
	for _, m in o.morceaux do
		retirer(o, m)
	end
	-- hauteur : s'éteint vers le haut, vif au bas du voile, frange plus sombre ; les plis sont un peu plus sombres
	local function ton(r, k: number): Color3
		local c = if k == 4 then sombre elseif k == 1 then sombre:Lerp(claire, 0.3) else claire
		local g = if r.rayon then 1 else 0.86
		return Color3.new(c.R * g, c.G * g, c.B * g)
	end
	for i = 1, #rangs - 1 do
		local a, b = rangs[i], rangs[i + 1]
		for k = 1, 3 do
			for _, vers in { V(0, 0, 1), V(0, 0, -1) } do -- visible des deux côtés
				face(o, a.c[k], b.c[k], a.c[k + 1], { ton(a, k), ton(b, k), ton(a, k + 1) }, nil, vers)
				face(o, b.c[k], b.c[k + 1], a.c[k + 1], { ton(b, k), ton(b, k + 1), ton(a, k + 1) }, nil, vers)
			end
		end
	end
end

-- coulées de lave (biome 6) ----------------------------------------------------------------------------------------------
-- coupe en deux, au milieu de leur plus long côté, les triangles trop grands (lot 23)
local function decouper(o, faces, maxi: number)
	local faites = {}
	while #faces > 0 do
		local f = table.remove(faces)
		local s = o.em:GetFaceVertices(f)
		local loin, k = 0, 1
		for i = 1, 3 do
			local e = (o.monde[s[i]] - o.monde[s[i % 3 + 1]]).Magnitude
			if e > loin then
				loin, k = e, i
			end
		end
		if loin <= maxi then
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
				table.insert(faces, g)
			end
		end
	end
	return faites
end
-- du bord au cœur de la coulée, tels que le joueur les voit
local LAVE = {
	Color3.fromRGB(168, 38, 10),
	Color3.fromRGB(226, 74, 14),
	Color3.fromRGB(255, 122, 24),
	Color3.fromRGB(255, 164, 42),
	Color3.fromRGB(255, 204, 84),
}
-- la couleur ne dépend que de l'endroit : deux tronçons qui se chevauchent ont la même, leurs joints ne se voient plus
local function coulees(o)
	local PLAT = V(1, 0, 1)
	local tronc, lacs = {}, {}
	for _, m in o.morceaux do
		if m.taille.Y < 0.1 then
			table.insert(lacs, { c = m.centre, r = m.taille.X / 2 })
			continue
		end
		local pts = {}
		for s in m.sommets do
			table.insert(pts, o.monde[s] * PLAT)
		end
		local a, b, loin = nil, nil, 0
		for i, u in pts do
			for j = i + 1, #pts do
				if (pts[j] - u).Magnitude > loin then
					a, b, loin = u, pts[j], (pts[j] - u).Magnitude
				end
			end
		end
		local c, ecart = nil, 0
		for _, w in pts do
			local h = (w - a):Cross((b - a).Unit).Magnitude
			if h > ecart then
				c, ecart = w, h
			end
		end
		table.insert(tronc, { c = (a + b) / 2, cotes = { c - a, c - b }, ouest = m.centre.X < 0 })
	end
	attendu("lacs de lave", #lacs, 2)
	-- largeur de chaque coulée : le côté que tous ses tronçons ont en commun
	for _, ouest in { true, false } do
		local large, mieux = 0, -1
		for _, q in tronc do
			for _, c in q.cotes do
				local n = 0
				for _, r in tronc do
					if q.ouest == ouest and r.ouest == ouest then
						for _, e in r.cotes do
							n += if math.abs(e.Magnitude - c.Magnitude) < 0.06 then 1 else 0
						end
					end
				end
				if n > mieux then
					large, mieux = c.Magnitude, n
				end
			end
		end
		for _, q in tronc do
			if q.ouest == ouest then
				local un, deux = q.cotes[1], q.cotes[2]
				local axe = if math.abs(un.Magnitude - large) < math.abs(deux.Magnitude - large) then deux else un
				q.u, q.l, q.demi = axe.Unit, (axe.Magnitude - 1.2) / 2, large / 2
			end
		end
	end
	local function ton(w: Vector3): Color3
		local k = 1
		for _, q in tronc do
			local d = (w - q.c) * PLAT
			k = math.min(k, (d - q.u * math.clamp(d:Dot(q.u), -q.l, q.l)).Magnitude / q.demi)
		end
		for _, q in lacs do
			k = math.min(k, ((w - q.c) * PLAT).Magnitude / q.r)
		end
		local bruit = math.noise(w.X / 6.3 + 3.7, w.Z / 6.3 - 5.1, 0.5)
		return neon(rampe(LAVE, 0.1 + 0.72 * (1 - k * k) + 0.5 * bruit), Color3.fromHex("ffa028"))
	end
	for _, m in o.morceaux do
		local dessus = {}
		for _, f in m.faces do
			if normaleDe(o, f).Y < -0.9 then
				o.em:RemoveFace(f) -- le dessous ne se voit jamais
			else
				table.insert(dessus, f)
			end
		end
		local ids = {}
		for _, f in decouper(o, dessus, 4.6) do
			local l = {}
			for i, s in o.em:GetFaceVertices(f) do
				ids[s] = ids[s] or o.em:AddColor(ton(o.monde[s]), 1)
				l[i] = ids[s]
			end
			o.em:SetFaceColors(f, l)
		end
	end
end

-- autres laves (douves, cascade, volcans, repaire, nids, fissures) : mêmes tons, fondus d'un sommet à l'autre par un bruit lent, bord
-- de la nappe plus sombre. `haut` : longueur du bruit à la verticale (filets d'une cascade)
local function laves(maxi: number, pas: number, haut: number?)
	return function(o)
		for _, m in o.morceaux do
			local faces = decouper(o, m.faces, maxi)
			local function cle(w: Vector3): string
				return string.format("%d,%d,%d", math.round(w.X * 30), math.round(w.Y * 30), math.round(w.Z * 30))
			end
			local aretes, bord = {}, {}
			for _, f in faces do
				local s = o.em:GetFaceVertices(f)
				for i = 1, 3 do
					local a, b = cle(o.monde[s[i]]), cle(o.monde[s[i % 3 + 1]])
					local e = if a < b then a .. ";" .. b else b .. ";" .. a
					aretes[e] = (aretes[e] or 0) + 1
				end
			end
			for e, n in aretes do
				if n == 1 then
					local a, b = e:match("^(.-);(.+)$")
					bord[a], bord[b] = true, true
				end
			end
			for _, f in faces do
				local l = {}
				for i, s in o.em:GetFaceVertices(f) do
					local w = o.monde[s]
					local bruit = math.noise(w.X / pas + 3.7, w.Y / (haut or pas) + 1.3, w.Z / pas - 5.1)
					local t = 0.56 + 0.75 * bruit - (if bord[cle(w)] then 0.3 else 0)
					l[i] = o.em:AddColor(neon(rampe(LAVE, t), Color3.fromHex("ffa028")), 1)
				end
				o.em:SetFaceColors(f, l)
			end
		end
	end
end

-- roches à veines de lave, basaltes et fumerolles (jusqu'à 47 studs sur le relief) : une couleur par facette, plus claire
-- vers le haut, dans des tons voisins
local function braises(o)
	for _, m in o.morceaux do
		for _, f in m.faces do
			local s = o.em:GetFaceVertices(f)
			local c = (o.monde[s[1]] + o.monde[s[2]] + o.monde[s[3]]) / 3
			local bruit = math.noise(c.X / 4 + 3.7, c.Y / 4 + 1.3, c.Z / 4 - 5.1)
			local t = 0.46 + 0.3 * normaleDe(o, f).Y + 0.5 * bruit
			peindre(o, f, neon(rampe(LAVE, t), Color3.fromHex("ffa028")))
		end
	end
end

-- nuages d'orage (biome 7) -----------------------------------------------------------------------------------------------
-- sphère à facettes : 20 faces, ou 80
local function sphere(fine: boolean)
	local d = (1 + math.sqrt(5)) / 2
	local p, f = {}, {}
	for _, q in { { 0, 1, d }, { 0, 1, -d }, { 0, -1, d }, { 0, -1, -d } } do
		table.insert(p, V(q[1], q[2], q[3]).Unit)
		table.insert(p, V(q[2], q[3], q[1]).Unit)
		table.insert(p, V(q[3], q[1], q[2]).Unit)
	end
	local cote = 2 / math.sqrt(1 + d * d)
	for a = 1, 12 do
		for b = a + 1, 12 do
			for c = b + 1, 12 do
				local l = math.max((p[a] - p[b]).Magnitude, (p[b] - p[c]).Magnitude, (p[a] - p[c]).Magnitude)
				if l < cote * 1.01 then
					table.insert(f, { p[a], p[b], p[c] })
				end
			end
		end
	end
	if fine then
		local g = {}
		for _, t in f do
			local x, y, z = (t[1] + t[2]).Unit, (t[2] + t[3]).Unit, (t[3] + t[1]).Unit
			for _, q in { { t[1], x, z }, { x, t[2], y }, { z, y, t[3] }, { x, y, z } } do
				table.insert(g, q)
			end
		end
		return g
	end
	return f
end
local CIEL = { Color3.fromRGB(104, 114, 158), Color3.fromRGB(150, 161, 200), Color3.fromRGB(214, 222, 243) }
-- onze masses anguleuses, presque noires (couleurs linéaires de Blender) ; la version lointaine n'avait que 4 à 8 faces par
-- masse. Mêmes places, refaites en boules à l'ombrage doux ; ce qui est caché dans une voisine n'est pas construit.
local function nuage(fine: boolean)
	return function(o)
		local nom = "M_nuage_orage_vc"
		local src, vers = o, nil
		if o.nom ~= nom or #o.morceaux ~= 11 then
			local id = arch:GetAttribute(nom .. "__4")
			src = if id
				then ouvrir(AssetService:CreateMeshPartAsync(Content.fromUri("rbxassetid://" .. id)), ECH)
				else maillageDe(7, nom)
			src.nom = nom
			vers = passage(7, src, o)
		end
		attendu("masses du nuage", #src.morceaux, 11)
		if src ~= o then
			src.em:Destroy()
		end
		local l, mn, mx = {}, V(1e9, 1e9, 1e9), V(-1e9, -1e9, -1e9)
		for _, m in src.morceaux do
			local c, r = m.centre, m.taille / 2
			if vers then
				c, r = vers(m.centre), vers(m.max) - vers(m.centre)
			end
			mn, mx = mn:Min(c - r), mx:Max(c + r)
			table.insert(l, { c = c, r = r })
		end
		local k = o.demi * 2 / (mx - mn)
		for _, q in l do
			q.c, q.r = (q.c - (mn + mx) / 2) * k, q.r * k
		end
		for _, m in o.morceaux do
			retirer(o, m)
		end
		local boule = sphere(fine)
		local function cache(w: Vector3, sauf): boolean
			for _, q in l do
				local d = (w - q.c) / q.r
				if q ~= sauf and d.Magnitude < 0.86 and d.Y > -0.4 then
					return true
				end
			end
			return false
		end
		for _, q in l do
			for _, t in boule do
				local s, n, c, dedans = {}, {}, {}, 0
				for i, p in t do
					local y = if p.Y < -0.35 then -0.35 + (p.Y + 0.35) * 0.4 else p.Y -- ventre plat
					local w = q.c + V(p.X, y, p.Z) * q.r
					dedans += if cache(w, q) then 1 else 0
					n[i] = (p / q.r).Unit
					c[i] = rampe(CIEL, 0.5 + 0.38 * n[i].Y + 0.34 * w.Y / o.demi.Y)
					s[i] = w
				end
				if dedans < 3 then
					face(o, sommet(o, s[1]), sommet(o, s[2]), sommet(o, s[3]), c, n, n[1] + n[2] + n[3])
				end
			end
		end
	end
end

-- portes -----------------------------------------------------------------------------------------------------------------
-- porte 4 : l'arche est une racine (emble9.py l. 531) ; les lianes partaient toutes à 38 studs, sous elle ou au-dessus
local RACINE = { V(0, 41, 0), V(12, 42, 0), V(30, 34, 2), V(40, 18, -2), V(46, 0, 0) }
local function lianes(o)
	local pose = places(4, o.nom)[1].cf.Position
	local n = 0
	for _, m in o.morceaux do
		if #m.faces == 8 and m.taille.X < 1 and m.taille.Y > 5 then
			n += 1
			local x = math.abs(m.centre.X)
			local cible
			for i = 1, #RACINE - 1 do
				local a, b = RACINE[i], RACINE[i + 1]
				if x >= a.X and x <= b.X then
					cible = a:Lerp(b, (x - a.X) / (b.X - a.X))
				end
			end
			local haut, nb = Vector3.zero, 0
			for s in m.sommets do
				if o.monde[s].Y > m.centre.Y then
					haut += o.monde[s]
					nb += 1
				end
			end
			haut /= nb
			cible = V(m.centre.X, cible.Y - pose.Y, cible.Z - 980 - pose.Z)
			for s in m.sommets do
				if o.monde[s].Y > m.centre.Y then
					o.monde[s] += cible - haut
				end
			end
		end
	end
	attendu("lianes de la porte 4", n, 12)
end
-- porte 3 : entre les deux moitiés du linteau, un petit triangle de vide paraissait un éclat gris
local function fente(o)
	local l = {}
	for _, m in o.morceaux do
		if #m.faces == 12 and m.centre.Y > 5 then
			table.insert(l, m)
		end
	end
	attendu("moitiés du linteau", #l, 2)
	local m = if l[1].centre.X > l[2].centre.X then l[1] else l[2]
	local n = 0
	for s in m.sommets do
		local w = o.monde[s]
		if w.X < 15 and w.Y < 12.2 then
			o.monde[s] = V(7, w.Y, w.Z)
			n += 1
		end
	end
	if n < 2 then
		error("bout cassé introuvable, rien n'est changé", 0)
	end
	for _, f in m.faces do
		local ni = o.em:AddNormal(normaleDe(o, f))
		o.em:SetFaceNormals(f, { ni, ni, ni })
	end
end

-- liste complète ---------------------------------------------------------------------------------------------------------
local LISTE = {
	{ 3, "U_SolChemin3_vc", fissures(0.16, 124) },
	{ 5, "U_SolChemin5_vc", fissures(0.14, 226) },
	{ 6, "U_SolChemin6_vc", fissures(0.14, 119) },
	{ 3, "U_Seuil3_vc", fente },
	{ 4, "U_Seuil4_vc", lianes },
	{ 5, "U_Seuil5_glow_7edfff", clef },
	{ 5, "U_RepaireGlace5_vc", glacons },
	{ 6, "U_RiviereLave_glow_ff5a14", coulees },
	{ 6, "U_Forteresse_glow_ff5a14", laves(6.5, 9) },
	{ 6, "U_Cascade6_glow_ff5a14", laves(9, 3.2, 26) },
	{ 6, "U_Volcan_glow_ff5a14", laves(14, 12, 22) },
	{ 6, "U_Volcan2_glow_ff5a14", laves(14, 12, 22) },
	{ 6, "U_RepaireLave6_glow_ff5a14", laves(5, 5) },
	{ 6, "U_Fissures_glow_ff5a14", laves(5, 7) },
	{ 7, "U_CitadelleTesla_glow_6ad0ff", bobine },
	{ 7, "U_ArcsPylones_glow_9fe8ff", eclairs },
	{ 7, "L_nuage_orage_vc", nuage(false) },
	{ 7, "M_nuage_orage_vc", nuage(true) },
	{ 8, "U_CoteGrotte_vc", gangues("U_CoteGrotte", 10, 6) },
	{ 8, "U_CoteGrotte_001_vc", gangues("U_CoteGrotte_001", 12, 6) },
	{ 8, "U_CoteGrotte_002_vc", gangues("U_CoteGrotte_002", 8, 6) },
	{ 8, "U_CoteGrotte_003_vc", gangues("U_CoteGrotte_003", 8, 6) },
	{ 8, "U_CoteGrotte_004_vc", gangues("U_CoteGrotte_004", 7, 6) },
	{ 8, "M_geode_amethyste_vc", gangues("M_geode_amethyste", 16, 5) },
	{ 8, "M_geode_amethyste_g_vc", gangues("M_geode_amethyste_g", 16, 5) },
	{ 8, "L_geode_amethyste_vc", gangues("M_geode_amethyste", 16, 4, 3) }, -- roches simplifiées : quelques axes à côté
	{ 8, "L_geode_amethyste_g_vc", gangues("M_geode_amethyste_g", 16, 4, 3) },
}
for b = 1, 9 do
	table.insert(LISTE, { b, "U_Repaire" .. b .. "_vc", if b == 5 then fondGlace else fond })
end
for _, k in { "Aurore0_glow_6affc7", "Aurore1_glow_7fe8ff", "Aurore2_glow_af79ff", "Aurore3_glow_6affc7" } do
	table.insert(LISTE, { 5, "U_" .. k, aurore })
end
for _, k in { "roc_lave", "roc_lave_g", "basalte", "fumerolle" } do
	table.insert(LISTE, { 6, "M_" .. k .. "_glow_ff5a14", braises })
end
for k = 0, 2 do
	table.insert(LISTE, { 6, "U_Nid6_" .. k .. "_glow_ff5a14", laves(5, 5) })
end
for _, k in { "", "_g" } do
	for _, v in { "M", "L" } do -- la version lointaine a les mêmes anneaux
		table.insert(LISTE, { 7, v .. "_conducteur" .. k .. "_vc", cuivre("M_conducteur" .. k .. "_glow_9fdfff") })
	end
end
for k = 0, 2 do
	table.insert(LISTE, { 8, "U_GeodeNid8_" .. k .. "_vc", gangues("U_GeodeNid8_" .. k, 16, 5) })
	table.insert(LISTE, { 8, "U_GrotteGeode8_" .. k .. "_vc", gangues("U_GrotteGeode8_" .. k, 16, 5) })
end

local etat = { faites = {}, erreurs = {}, absents = {}, total = #LISTE, rang = 0 }
_G.LOT24 = etat

if ETAPE == "annuler" then
	for nom, id in arch:GetAttributes() do
		local court = nom:match("^(.+)__4$")
		local p = court and source:FindFirstChild(court, true)
		if p and p:GetAttribute("Retouche4") then
			local neuf = AssetService:CreateMeshPartAsync(
				Content.fromUri("rbxassetid://" .. id),
				{ CollisionFidelity = p.CollisionFidelity, RenderFidelity = p.RenderFidelity }
			)
			local deux, avant = p.DoubleSided, p.Size
			p:ApplyMesh(neuf)
			p.Size = avant
			p.DoubleSided = deux
			p:SetAttribute("Retouche4", nil)
			table.insert(etat.faites, court)
		end
	end
	return #etat.faites .. " maillages d'avant remis"
end

for rang, r in LISTE do
	etat.rang = rang
	local b, nom, faire = r[1], r[2], r[3]
	if SEULEMENT and not nom:find(SEULEMENT) then
		continue
	end
	local dossier = source:FindFirstChild(string.format("Biome%02d", b))
	local p = dossier and dossier:FindFirstChild(nom, true)
	if not p then
		table.insert(etat.absents, nom)
		continue
	end
	if p:GetAttribute("Retouche4") then
		continue
	end
	local ok, err = pcall(function()
		local o = ouvrir(p, ECH)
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
				for k, d in { Vector3.zero, V(0.004, 0, 0), V(0, 0.004, 0) } do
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
		local neuf = AssetService:CreateMeshPartAsync(
			Content.fromUri("rbxassetid://" .. publier(o.em, string.format("Decor %02d %s", b, (nom:gsub("_", " "))))),
			{ CollisionFidelity = p.CollisionFidelity, RenderFidelity = p.RenderFidelity }
		)
		if (neuf.MeshSize - p.MeshSize).Magnitude > 0.05 then
			error("encombrement changé, rien n'est posé (" .. tostring(neuf.MeshSize) .. ")", 0)
		end
		local deux, avant, faces = p.DoubleSided, p.Size, #o.em:GetFaces()
		arch:SetAttribute(nom .. "__4", p.MeshId:match("%d+"))
		p:ApplyMesh(neuf)
		p.Size = avant
		p.DoubleSided = deux
		p:SetAttribute("Retouche4", 1)
		o.em:Destroy()
		table.insert(etat.faites, string.format("%s : %d → %d faces", nom, o.faces, faces))
	end)
	if not ok then
		table.insert(etat.erreurs, nom .. " : " .. tostring(err))
	end
end

etat.fini = true
return string.format(
	"%d maillages retouchés, %d introuvables, %d erreurs\n%s\n%s",
	#etat.faites,
	#etat.absents,
	#etat.erreurs,
	table.concat(etat.erreurs, "\n"),
	table.concat(etat.faites, "\n")
)
