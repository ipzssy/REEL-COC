--!nocheck
-- Lot 23 : petites formes de décor modelées par code, créées dans Studio (mode Édition) sans aucun fichier à importer.
-- Rangées dans ServerStorage.Monde9Meshes.Formes ; Shared/Util/Build.luau (Build.forme) les pose. Chaque forme est dessinée à
-- la taille 1, posée sur son pied (y = 0). Attributs : « Taille » et « Centre » de l'encombrement dans ce repère.
--   Cone    : toit de tour évasé (16 pans)          Disque  : cylindre vertical, étirable en ovale
--   Tige    : tige, deux feuilles et cœur (couleurs par sommet)      Corolle : six pétales blancs, teintés par la pièce
--   Coupe   : trophée à deux anses                 Piton   : colonne de roche à sommet plat (support des nids perchés)
--   Anneau  : margelle ronde, ouverte au milieu    Talus   : disque au bord en pente douce (dessus = 0,92 du pied)
-- Rejouable : une forme déjà rangée est laissée telle quelle (la supprimer pour la refaire, aussi après un changement de
-- collision : elle ne se choisit qu'à la création).
-- Hors Studio (tools/apercu/exporter.luau) : _G.FORMES_ESSAI donne un maillage factice, rien n'est publié.
local ESSAI = _G.FORMES_ESSAI
local V, C = Vector3.new, Color3.new
local BLANC = C(1, 1, 1)

local function atelier(em)
	local o = { em = em, min = V(1e9, 1e9, 1e9), max = V(-1e9, -1e9, -1e9), pos = {} }
	function o.sommet(p)
		local id = em:AddVertex(p)
		o.pos[id] = p
		o.min, o.max = o.min:Min(p), o.max:Max(p)
		return id
	end
	-- triangle à plat ; couleurs : une seule, ou une par sommet
	function o.face(a, b, c, couleur, normales)
		local n = (o.pos[b] - o.pos[a]):Cross(o.pos[c] - o.pos[a])
		if n.Magnitude < 1e-7 then
			return
		end
		local f = em:AddTriangle(a, b, c)
		if normales then
			em:SetFaceNormals(f, { em:AddNormal(normales[1]), em:AddNormal(normales[2]), em:AddNormal(normales[3]) })
		else
			local ni = em:AddNormal(n.Unit)
			em:SetFaceNormals(f, { ni, ni, ni })
		end
		if typeof(couleur) == "Color3" then
			local ci = em:AddColor(couleur, 1)
			em:SetFaceColors(f, { ci, ci, ci })
		else
			em:SetFaceColors(f, { em:AddColor(couleur[1], 1), em:AddColor(couleur[2], 1), em:AddColor(couleur[3], 1) })
		end
	end
	-- les deux côtés (pétales, feuilles)
	function o.double(a, b, c, couleur)
		o.face(a, b, c, couleur)
		o.face(a, c, b, if typeof(couleur) == "Color3" then couleur else { couleur[1], couleur[3], couleur[2] })
	end
	-- solide de révolution : profil { rayon, hauteur } de bas en haut ; lisse = ombrage continu autour de l'axe
	function o.tour(profil, cotes, lisse, clair)
		local rangs = {}
		for k, p in profil do
			rangs[k] = {}
			if p[1] < 1e-4 then
				rangs[k][0] = o.sommet(V(0, p[2], 0))
			else
				for i = 0, cotes - 1 do
					local a = i / cotes * math.pi * 2
					rangs[k][i] = o.sommet(V(math.cos(a) * p[1], p[2], math.sin(a) * p[1]))
				end
			end
		end
		for k = 1, #profil - 1 do
			local p, q = profil[k], profil[k + 1]
			local pente = V(q[2] - p[2], p[1] - q[1], 0)
			pente = if pente.Magnitude > 1e-6 then pente.Unit else V(0, 1, 0)
			for i = 0, cotes - 1 do
				local j = (i + 1) % cotes
				local function normale(s)
					local a = s / cotes * math.pi * 2
					return V(math.cos(a) * pente.X, pente.Y, math.sin(a) * pente.X)
				end
				local a, b = rangs[k][i] or rangs[k][0], rangs[k][j] or rangs[k][0]
				local d, c = rangs[k + 1][i] or rangs[k + 1][0], rangs[k + 1][j] or rangs[k + 1][0]
				local v = clair and clair(k, i) or 1
				local col = C(v, v, v)
				if p[1] >= 1e-4 then
					o.face(a, d, b, col, lisse and { normale(i), normale(i), normale(j) } or nil)
				end
				if q[1] >= 1e-4 then
					o.face(b, d, c, col, lisse and { normale(j), normale(i), normale(j) } or nil)
				end
			end
		end
	end
	return o
end

local FORMES = {
	{
		"Cone",
		function(o)
			-- avant-toit évasé puis pente raide : la silhouette d'un toit de tour, pas d'un entonnoir
			o.tour(
				{ { 0, 0 }, { 0.5, 0 }, { 0.5, 0.03 }, { 0.36, 0.17 }, { 0.235, 0.4 }, { 0.115, 0.7 }, { 0, 1 } },
				16,
				false,
				function(k, i)
					return (if i % 2 == 0 then 0.86 else 1) * (if k <= 2 then 0.8 else 1)
				end
			)
		end,
	},
	{
		"Disque",
		function(o)
			o.tour({ { 0, 0 }, { 0.5, 0 }, { 0.5, 1 }, { 0, 1 } }, 40, true, nil)
		end,
	},
	{
		"Anneau",
		function(o)
			o.tour(
				{ { 0.41, 0 }, { 0.5, 0 }, { 0.5, 0.86 }, { 0.487, 1 }, { 0.423, 1 }, { 0.41, 0.86 }, { 0.41, 0 } },
				40,
				true,
				nil
			)
		end,
		"PreciseConvexDecomposition", -- le joueur monte sur la margelle de la fontaine, le milieu reste ouvert
	},
	{
		"Talus",
		function(o)
			o.tour({ { 0, 0 }, { 0.5, 0 }, { 0.46, 1 }, { 0, 1 } }, 64, true, nil)
		end,
		"Hull", -- on marche dessus : la boîte englobante aurait des coins invisibles
	},
	{
		"Tige",
		function(o)
			local vert, feuille = C(0.24, 0.52, 0.25), C(0.36, 0.68, 0.33)
			local axe = { V(0, 0, 0), V(0.022, 0.3, 0.008), V(0.03, 0.58, 0), V(0, 0.84, 0) }
			local rangs = {}
			for k, p in axe do
				rangs[k] = {}
				local r = 0.03 - k * 0.003
				for i = 0, 3 do
					local a = i * math.pi / 2
					rangs[k][i] = o.sommet(p + V(math.cos(a) * r, 0, math.sin(a) * r))
				end
			end
			for k = 1, #axe - 1 do
				for i = 0, 3 do
					local j = (i + 1) % 4
					o.face(rangs[k][i], rangs[k + 1][i], rangs[k][j], vert)
					o.face(rangs[k][j], rangs[k + 1][i], rangs[k + 1][j], vert)
				end
			end
			for s, f in { { 0.2, 0.4 }, { 0.36, 3.7 } } do
				local base = V(0.02, f[1], 0.004)
				local d = V(math.cos(f[2]), 0, math.sin(f[2]))
				local t = V(-d.Z, 0, d.X)
				local l = if s == 1 then 0.27 else 0.21
				local a = o.sommet(base)
				local m = o.sommet(base + d * l * 0.55 + V(0, 0.1, 0))
				local g = o.sommet(base + d * l * 0.5 + t * 0.065 + V(0, 0.13, 0))
				local h = o.sommet(base + d * l * 0.5 - t * 0.065 + V(0, 0.13, 0))
				local p = o.sommet(base + d * l + V(0, 0.08, 0))
				o.double(a, g, m, feuille)
				o.double(a, m, h, feuille)
				o.double(g, p, m, feuille)
				o.double(m, p, h, feuille)
			end
			-- cœur doré, bombé, au centre de la corolle
			local coeur = C(1, 0.76, 0.2)
			local haut, ceinture, dessous = o.sommet(V(0, 0.925, 0)), {}, o.sommet(V(0, 0.83, 0))
			for i = 0, 7 do
				local a = i / 8 * math.pi * 2
				ceinture[i] = o.sommet(V(math.cos(a) * 0.085, 0.875, math.sin(a) * 0.085))
			end
			for i = 0, 7 do
				local j = (i + 1) % 8
				o.face(ceinture[i], haut, ceinture[j], if i % 2 == 0 then coeur else C(0.93, 0.66, 0.14))
				o.face(ceinture[i], ceinture[j], dessous, C(0.8, 0.55, 0.12))
			end
		end,
	},
	{
		"Corolle",
		function(o)
			local coeur, bord = C(0.74, 0.74, 0.74), BLANC
			for k = 0, 5 do
				local a = k * math.pi / 3 + (if k % 2 == 0 then 0.05 else -0.04)
				local d, t = V(math.cos(a), 0, math.sin(a)), V(-math.sin(a), 0, math.cos(a))
				local y = if k % 2 == 0 then 0.862 else 0.85 -- un pétale sur deux passe devant son voisin
				local b = o.sommet(d * 0.03 + V(0, y, 0))
				local m = o.sommet(d * 0.2 + V(0, y + 0.03, 0))
				local g = o.sommet(d * 0.19 + t * 0.115 + V(0, y + 0.055, 0))
				local h = o.sommet(d * 0.19 - t * 0.115 + V(0, y + 0.055, 0))
				local pg = o.sommet(d * 0.305 + t * 0.06 + V(0, y + 0.06, 0))
				local ph = o.sommet(d * 0.305 - t * 0.06 + V(0, y + 0.06, 0))
				local p = o.sommet(d * 0.335 + V(0, y + 0.045, 0))
				o.double(b, g, m, { coeur, bord, C(0.9, 0.9, 0.9) })
				o.double(b, m, h, { coeur, C(0.9, 0.9, 0.9), bord })
				o.double(m, g, pg, { C(0.9, 0.9, 0.9), bord, bord })
				o.double(m, pg, p, { C(0.9, 0.9, 0.9), bord, bord })
				o.double(m, p, ph, { C(0.9, 0.9, 0.9), bord, bord })
				o.double(m, ph, h, { C(0.9, 0.9, 0.9), bord, bord })
			end
		end,
	},
	{
		"Piton",
		function(o)
			-- 11 pans irréguliers, ressauts de strates, corniche évasée et sommet parfaitement plat (cotes en studs ÷ 34)
			local profil = {
				{ 15.2, 0 },
				{ 13.4, 4 },
				{ 11.4, 9.4 },
				{ 12.6, 10.6 },
				{ 10.3, 17.4 },
				{ 11.6, 20.2 },
				{ 10.2, 21.4 },
				{ 9.8, 27.2 },
				{ 12.2, 30.6 },
				{ 13.3, 32.5 },
				{ 12.6, 34 },
			}
			local N, rangs = 11, {}
			local dernier = #profil
			for k, p in profil do
				rangs[k] = {}
				for i = 0, N - 1 do
					local a = (i + math.noise(i * 1.7, k * 0.13, 4.2) * 0.5) / N * math.pi * 2
					local bosse = math.noise(i * 0.9 + 0.31, k * 0.8 + 0.17, 7.7)
					local rayon = p[1] * (1 + bosse * (if k >= dernier - 1 then 0.09 else 0.26))
					local y = if k == 1 or k == dernier
						then p[2]
						else p[2] + math.noise(i * 1.3 + 0.7, k * 1.1, 2.9) * 1.6
					rangs[k][i] = o.sommet(V(math.cos(a) * rayon, y, math.sin(a) * rayon) / 34)
				end
			end
			local function ton(k, i)
				-- dessous des ressauts plus sombres, arêtes hautes plus claires
				local base = if k == 3 or k == 5 or k >= dernier - 3 then 0.84 else 0.97
				return base * (1 + math.noise(i * 2.3 + 0.11, k * 1.9 + 0.23, 1.3) * 0.22)
			end
			for k = 1, dernier - 1 do
				for i = 0, N - 1 do
					local j = (i + 1) % N
					local v, w = ton(k, i), ton(k, i + 20)
					if (i + k) % 2 == 0 then
						o.face(rangs[k][i], rangs[k + 1][i], rangs[k][j], C(v, v, v))
						o.face(rangs[k][j], rangs[k + 1][i], rangs[k + 1][j], C(w, w, w))
					else
						o.face(rangs[k][i], rangs[k + 1][i], rangs[k + 1][j], C(v, v, v))
						o.face(rangs[k][i], rangs[k + 1][j], rangs[k][j], C(w, w, w))
					end
				end
			end
			local haut = o.sommet(V(0, 1, 0))
			for i = 0, N - 1 do
				local v = 1 + math.noise(i * 1.9 + 0.37, 3.3, 9.1) * 0.08
				o.face(rangs[dernier][i], haut, rangs[dernier][(i + 1) % N], C(v, v, v))
			end
		end,
	},
	{
		"Coupe",
		function(o)
			o.tour({
				{ 0, 0 },
				{ 0.2, 0 },
				{ 0.2, 0.06 },
				{ 0.15, 0.09 },
				{ 0.055, 0.15 },
				{ 0.042, 0.31 },
				{ 0.082, 0.35 },
				{ 0.082, 0.38 },
				{ 0.05, 0.42 },
				{ 0.15, 0.49 },
				{ 0.245, 0.62 },
				{ 0.285, 0.8 },
				{ 0.3, 0.96 },
				{ 0.325, 0.985 },
				{ 0.31, 1 },
				{ 0.28, 0.97 },
				{ 0.225, 0.68 },
				{ 0, 0.56 },
			}, 20, true, nil)
			-- deux anses : tube courbé du bord jusqu'au bas de la coupe
			for _, s in { 1, -1 } do
				local points = {}
				for k = 0, 9 do
					local a = math.rad(118 - k / 9 * 236)
					points[k] = V(s * (0.268 + 0.155 * math.cos(a)), 0.745 + 0.155 * math.sin(a), 0)
				end
				local rangs = {}
				for k = 0, 9 do
					local av, ap = points[math.max(0, k - 1)], points[math.min(9, k + 1)]
					local dir = (ap - av).Unit
					local u = V(0, 0, 1)
					local w = dir:Cross(u).Unit
					rangs[k] = {}
					for i = 0, 5 do
						local a = i / 6 * math.pi * 2
						local n = u * math.cos(a) + w * math.sin(a)
						rangs[k][i] = { o.sommet(points[k] + n * 0.03), n }
					end
				end
				for k = 0, 8 do
					for i = 0, 5 do
						local j = (i + 1) % 6
						local a, b, c, d = rangs[k][i], rangs[k][j], rangs[k + 1][j], rangs[k + 1][i]
						-- sens des faces : vers l'extérieur du tube
						local n = (o.pos[b[1]] - o.pos[a[1]]):Cross(o.pos[d[1]] - o.pos[a[1]])
						if n:Dot(a[2] + b[2]) > 0 then
							o.face(a[1], b[1], d[1], BLANC, { a[2], b[2], d[2] })
							o.face(b[1], c[1], d[1], BLANC, { b[2], c[2], d[2] })
						else
							o.face(a[1], d[1], b[1], BLANC, { a[2], d[2], b[2] })
							o.face(b[1], d[1], c[1], BLANC, { b[2], d[2], c[2] })
						end
					end
				end
			end
		end,
	},
}

if ESSAI then
	local out = {}
	for _, f in FORMES do
		local em = ESSAI()
		local o = atelier(em)
		f[2](o)
		out[f[1]] = { em = em, taille = o.max - o.min, centre = (o.max + o.min) / 2 }
	end
	return out
end

local AssetService = game:GetService("AssetService")
local source = game:GetService("ServerStorage").Monde9Meshes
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

local dossier = source:FindFirstChild("Formes") or Instance.new("Folder")
dossier.Name = "Formes"
local faites = {}
for _, f in FORMES do
	if not dossier:FindFirstChild(f[1]) then
		local em = AssetService:CreateEditableMesh({ FixedSize = false })
		local o = atelier(em)
		f[2](o)
		local centre = (o.max + o.min) / 2
		for id, p in o.pos do
			em:SetPosition(id, p - centre)
		end
		local p =
			AssetService:CreateMeshPartAsync(Content.fromUri("rbxassetid://" .. publier(em, "Decor Forme " .. f[1])), {
				CollisionFidelity = Enum.CollisionFidelity[f[3] or "Box"],
				RenderFidelity = Enum.RenderFidelity.Performance,
			})
		p.Name = f[1]
		p.Anchored = true
		p:SetAttribute("Taille", o.max - o.min)
		p:SetAttribute("Centre", centre)
		p.Parent = dossier
		table.insert(faites, string.format("%s (%d faces)", f[1], #em:GetFaces()))
		em:Destroy()
	end
end
dossier.Parent = source
return #dossier:GetChildren() .. " formes en place ; créées : " .. table.concat(faites, ", ")
