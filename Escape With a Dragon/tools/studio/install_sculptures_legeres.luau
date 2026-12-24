-- Lot 23 : versions légères des sculptures (tête de dragon 19 774 triangles, griffe 4 980). Une base complète montre 32
-- griffes et 9 têtes : 337 000 triangles, plus que tout le reste réuni, pour des objets de 3 à 6 studs. Le maillage déjà en
-- place est lu, simplifié par contraction d'arêtes (erreur quadrique de Garland et Heckbert) et enregistré à côté :
-- ReplicatedStorage.Assets.Decor.<Nom>Legere. L'original reste, pour les grandes statues (World/Sculptures choisit).
-- Mode Édition, place ouverte ; gratuit ; rejouable (ce qui existe déjà est laissé). Puis enregistrer la place.
-- Essai hors de Studio : tools/apercu/sculptures.luau.

local CIBLES = {
	{ nom = "TeteDragon", pieces = { Tete = 2400, Cornes = 900, Yeux = 160 } },
	{ nom = "Griffe", pieces = { Griffe = 380, Socle = 440 } },
}

-- Simplifie un morceau d'un seul tenant. X, Y, Z : coordonnées par sommet ; F : { a, b, c } par face.
local function allegerMorceau(X, Y, Z, F, cible)
	-- sommets soudés par position (l'import en garde plusieurs au même endroit)
	local cle, soude, x, y, z = {}, {}, {}, {}, {}
	for i = 1, #X do
		local k = string.format("%.2f %.2f %.2f", X[i], Y[i], Z[i])
		if not cle[k] then
			table.insert(x, X[i])
			table.insert(y, Y[i])
			table.insert(z, Z[i])
			cle[k] = #x
		end
		soude[i] = cle[k]
	end
	local faces = {}
	for _, f in F do
		local a, b, c = soude[f[1]], soude[f[2]], soude[f[3]]
		if a ~= b and b ~= c and a ~= c then
			table.insert(faces, { a, b, c })
		end
	end
	-- quadrique d'un sommet : somme des plans de ses faces, pondérés par leur aire
	local q = table.create(#x)
	for i = 1, #x do
		q[i] = table.create(10, 0)
	end
	local function normale(a, b, c)
		local ux, uy, uz = x[b] - x[a], y[b] - y[a], z[b] - z[a]
		local vx, vy, vz = x[c] - x[a], y[c] - y[a], z[c] - z[a]
		return uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
	end
	local function plan(liste, nx, ny, nz, d, w)
		for _, s in liste do
			local s_ = q[s]
			s_[1] += w * nx * nx
			s_[2] += w * nx * ny
			s_[3] += w * nx * nz
			s_[4] += w * nx * d
			s_[5] += w * ny * ny
			s_[6] += w * ny * nz
			s_[7] += w * ny * d
			s_[8] += w * nz * nz
			s_[9] += w * nz * d
			s_[10] += w * d * d
		end
	end
	local aretes = {}
	for _, f in faces do
		local nx, ny, nz = normale(f[1], f[2], f[3])
		local l = math.sqrt(nx * nx + ny * ny + nz * nz)
		if l > 1e-9 then
			nx, ny, nz = nx / l, ny / l, nz / l
			plan(f, nx, ny, nz, -(nx * x[f[1]] + ny * y[f[1]] + nz * z[f[1]]), l / 2)
		end
		for k = 1, 3 do
			local a, b = f[k], f[k % 3 + 1]
			local n = math.min(a, b) * 1e6 + math.max(a, b)
			aretes[n] = (aretes[n] or 0) + 1
		end
	end
	-- bords ouverts : un plan perpendiculaire à la face les empêche de reculer
	for _, f in faces do
		for k = 1, 3 do
			local a, b = f[k], f[k % 3 + 1]
			if aretes[math.min(a, b) * 1e6 + math.max(a, b)] == 1 then
				local nx, ny, nz = normale(f[1], f[2], f[3])
				local ex, ey, ez = x[b] - x[a], y[b] - y[a], z[b] - z[a]
				local px, py, pz = ey * nz - ez * ny, ez * nx - ex * nz, ex * ny - ey * nx
				local l = math.sqrt(px * px + py * py + pz * pz)
				if l > 1e-9 then
					px, py, pz = px / l, py / l, pz / l
					plan({ a, b }, px, py, pz, -(px * x[a] + py * y[a] + pz * z[a]), 10 * (ex * ex + ey * ey + ez * ez))
				end
			end
		end
	end
	local function cout(s, px, py, pz)
		return s[1] * px * px
			+ 2 * s[2] * px * py
			+ 2 * s[3] * px * pz
			+ 2 * s[4] * px
			+ s[5] * py * py
			+ 2 * s[6] * py * pz
			+ 2 * s[7] * py
			+ s[8] * pz * pz
			+ 2 * s[9] * pz
			+ s[10]
	end
	local passes = 0
	while #faces > cible and passes < 80 do
		passes += 1
		local autour = {}
		for i, f in faces do
			for k = 1, 3 do
				local l = autour[f[k]]
				if l then
					table.insert(l, i)
				else
					autour[f[k]] = { i }
				end
			end
		end
		-- toutes les arêtes, de la moins chère à la plus chère
		local vues, liste = {}, {}
		for _, f in faces do
			for k = 1, 3 do
				local a, b = f[k], f[k % 3 + 1]
				local n = math.min(a, b) * 1e6 + math.max(a, b)
				if not vues[n] then
					vues[n] = true
					local s = table.create(10)
					for i = 1, 10 do
						s[i] = q[a][i] + q[b][i]
					end
					-- meilleure place : là où l'erreur est nulle (3 équations), sinon un bout ou le milieu de l'arête
					local c11, c12, c13 =
						s[5] * s[8] - s[6] * s[6], s[3] * s[6] - s[2] * s[8], s[2] * s[6] - s[3] * s[5]
					local det = s[1] * c11 + s[2] * c12 + s[3] * c13
					local mx, my, mz = (x[a] + x[b]) / 2, (y[a] + y[b]) / 2, (z[a] + z[b]) / 2
					local long2 = (x[a] - x[b]) ^ 2 + (y[a] - y[b]) ^ 2 + (z[a] - z[b]) ^ 2
					local px, py, pz, prix = mx, my, mz, cout(s, mx, my, mz)
					local trace = s[1] + s[5] + s[8]
					if det > 1e-4 * trace * trace * trace / 27 then
						local c22, c23, c33 =
							s[1] * s[8] - s[3] * s[3], s[2] * s[3] - s[1] * s[6], s[1] * s[5] - s[2] * s[2]
						local ox = -(c11 * s[4] + c12 * s[7] + c13 * s[9]) / det
						local oy = -(c12 * s[4] + c22 * s[7] + c23 * s[9]) / det
						local oz = -(c13 * s[4] + c23 * s[7] + c33 * s[9]) / det
						if (ox - mx) ^ 2 + (oy - my) ^ 2 + (oz - mz) ^ 2 < long2 then
							px, py, pz, prix = ox, oy, oz, cout(s, ox, oy, oz)
						end
					end
					for _, bout in { a, b } do
						local p = cout(s, x[bout], y[bout], z[bout])
						if p < prix then
							px, py, pz, prix = x[bout], y[bout], z[bout], p
						end
					end
					-- à erreur égale (zones plates), les arêtes courtes d'abord : triangles réguliers
					table.insert(liste, { a, b, px, py, pz, math.max(prix, 0) + 1e-4 * trace * long2, s })
				end
			end
		end
		table.sort(liste, function(u, v)
			return u[6] < v[6]
		end)
		local fige, mortes, reste, avant = {}, {}, #faces, #faces
		local plafond = math.max(cible, math.floor(#faces * 0.8))
		for _, e in liste do
			if reste <= plafond then
				break
			end
			local a, b = e[1], e[2]
			if not fige[a] and not fige[b] then
				-- deux voisins communs, pas plus (sinon la surface se replie), et aucune face ne se retourne
				local va, communs, bon = {}, 0, true
				for _, i in autour[a] do
					for k = 1, 3 do
						va[faces[i][k]] = true
					end
				end
				local vb = {}
				for _, i in autour[b] do
					for k = 1, 3 do
						local s = faces[i][k]
						if s ~= a and s ~= b and not vb[s] then
							vb[s] = true
							communs += if va[s] then 1 else 0
						end
					end
				end
				bon = communs <= 2
				for t, sommet in { a, b } do
					if not bon then
						break
					end
					local autre = if t == 1 then b else a
					for _, i in autour[sommet] do
						local f = faces[i]
						if f[1] ~= autre and f[2] ~= autre and f[3] ~= autre then
							local nx, ny, nz = normale(f[1], f[2], f[3])
							local sx, sy, sz = x[sommet], y[sommet], z[sommet]
							x[sommet], y[sommet], z[sommet] = e[3], e[4], e[5]
							local mx, my, mz = normale(f[1], f[2], f[3])
							x[sommet], y[sommet], z[sommet] = sx, sy, sz
							local l = math.sqrt((nx * nx + ny * ny + nz * nz) * (mx * mx + my * my + mz * mz))
							if nx * mx + ny * my + nz * mz < 0.25 * l + 1e-9 then
								bon = false
								break
							end
						end
					end
				end
				if bon then
					for s in va do
						fige[s] = true
					end
					for s in vb do
						fige[s] = true
					end
					fige[b] = true
					x[a], y[a], z[a], q[a] = e[3], e[4], e[5], e[7]
					for _, i in autour[b] do
						local f = faces[i]
						if f[1] == a or f[2] == a or f[3] == a then
							mortes[i] = true
							reste -= 1
						else
							for k = 1, 3 do
								if f[k] == b then
									f[k] = a
								end
							end
						end
					end
				end
			end
		end
		local neuves = table.create(reste)
		for i, f in faces do
			if not mortes[i] then
				table.insert(neuves, f)
			end
		end
		faces = neuves
		if task then
			task.wait()
		end
		if #faces == avant then
			break
		end
	end
	-- seuls les sommets utilisés, et une normale par coin : lisse sous 63 degrés, arête vive au-delà
	local rang, sx, sy, sz, sortie = {}, {}, {}, {}, {}
	local fn, autour = {}, {}
	for i, f in faces do
		local nx, ny, nz = normale(f[1], f[2], f[3])
		fn[i] = { nx, ny, nz, math.max(math.sqrt(nx * nx + ny * ny + nz * nz), 1e-9) }
		local g = {}
		for k = 1, 3 do
			local s = f[k]
			if not rang[s] then
				table.insert(sx, x[s])
				table.insert(sy, y[s])
				table.insert(sz, z[s])
				rang[s] = #sx
			end
			g[k] = rang[s]
			autour[s] = autour[s] or {}
			table.insert(autour[s], i)
		end
		sortie[i] = g
	end
	local normales = {}
	for i, f in faces do
		local n, coins = fn[i], {}
		for k = 1, 3 do
			local ax, ay, az = 0, 0, 0
			for _, j in autour[f[k]] do
				local m = fn[j]
				if (n[1] * m[1] + n[2] * m[2] + n[3] * m[3]) / (n[4] * m[4]) > 0.45 then
					ax, ay, az = ax + m[1], ay + m[2], az + m[3]
				end
			end
			local l = math.max(math.sqrt(ax * ax + ay * ay + az * az), 1e-9)
			coins[k] = { ax / l, ay / l, az / l }
		end
		normales[i] = coins
	end
	return sx, sy, sz, sortie, normales
end

-- Simplifie un maillage morceau par morceau : chaque dent, chaque petite corne garde sa part (12 faces au moins). Tout
-- ensemble, elles disparaissaient les premières : trop petites pour peser dans l'erreur.
local function alleger(X, Y, Z, F, cible)
	local cle, soude, pere = {}, {}, {}
	for i = 1, #X do
		local k = string.format("%.2f %.2f %.2f", X[i], Y[i], Z[i])
		cle[k] = cle[k] or i
		soude[i], pere[i] = cle[k], i
	end
	local function racine(i)
		while pere[i] ~= i do
			pere[i] = pere[pere[i]]
			i = pere[i]
		end
		return i
	end
	for _, f in F do
		local a, b, c = racine(soude[f[1]]), racine(soude[f[2]]), racine(soude[f[3]])
		pere[b] = a
		pere[racine(c)] = a
	end
	local morceaux, ordre, somme = {}, {}, 0
	for _, f in F do
		local id = racine(soude[f[1]])
		local m = morceaux[id]
		if not m then
			m = { faces = {}, aire = 0 }
			morceaux[id] = m
			table.insert(ordre, m)
		end
		table.insert(m.faces, f)
		local a, b, c = f[1], f[2], f[3]
		local ux, uy, uz = X[b] - X[a], Y[b] - Y[a], Z[b] - Z[a]
		local vx, vy, vz = X[c] - X[a], Y[c] - Y[a], Z[c] - Z[a]
		m.aire += math.sqrt((uy * vz - uz * vy) ^ 2 + (uz * vx - ux * vz) ^ 2 + (ux * vy - uy * vx) ^ 2) / 2
	end
	for _, m in ordre do
		m.poids = math.sqrt(m.aire * #m.faces) -- grand ou détaillé : plus de faces
		somme += m.poids
	end
	local sx, sy, sz, sortie, normales = {}, {}, {}, {}, {}
	for _, m in ordre do
		local rang, x, y, z, faces = {}, {}, {}, {}, {}
		for i, f in m.faces do
			local g = {}
			for k = 1, 3 do
				local v = f[k]
				if not rang[v] then
					table.insert(x, X[v])
					table.insert(y, Y[v])
					table.insert(z, Z[v])
					rang[v] = #x
				end
				g[k] = rang[v]
			end
			faces[i] = g
		end
		local but = math.max(12, math.floor(cible * m.poids / somme))
		local x2, y2, z2, f2, n2 = allegerMorceau(x, y, z, faces, but)
		local base = #sx
		for i = 1, #x2 do
			table.insert(sx, x2[i])
			table.insert(sy, y2[i])
			table.insert(sz, z2[i])
		end
		for i, g in f2 do
			table.insert(sortie, { g[1] + base, g[2] + base, g[3] + base })
			table.insert(normales, n2[i])
		end
	end
	return sx, sy, sz, sortie, normales, #ordre
end

if _G.ESSAI_SCULPTURES then
	return { alleger = alleger, CIBLES = CIBLES }
end

local AssetService = game:GetService("AssetService")
local decor = game:GetService("ReplicatedStorage").Assets.Decor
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

local bilan = {}
for _, c in CIBLES do
	local source = decor:FindFirstChild(c.nom)
	if source and not decor:FindFirstChild(c.nom .. "Legere") then
		local m = source:Clone()
		m.Name = c.nom .. "Legere"
		for _, p in m:GetDescendants() do
			if p:IsA("MeshPart") then
				local em = AssetService:CreateEditableMeshAsync(p.MeshContent, { FixedSize = false })
				local X, Y, Z, F, rang = {}, {}, {}, {}, {}
				local bas, haut = Vector3.one * math.huge, -Vector3.one * math.huge
				for _, id in em:GetVertices() do
					local v = em:GetPosition(id)
					table.insert(X, v.X)
					table.insert(Y, v.Y)
					table.insert(Z, v.Z)
					rang[id] = #X
					bas, haut = bas:Min(v), haut:Max(v)
				end
				for _, id in em:GetFaces() do
					local s = em:GetFaceVertices(id)
					table.insert(F, { rang[s[1]], rang[s[2]], rang[s[3]] })
				end
				em:Destroy()
				local x, y, z, f, normales = alleger(X, Y, Z, F, c.pieces[p.Name] or 400)
				-- même encombrement et même centre que l'original : la pièce garde sa taille et sa place
				local b2, h2 = Vector3.one * math.huge, -Vector3.one * math.huge
				for i = 1, #x do
					local v = Vector3.new(x[i], y[i], z[i])
					b2, h2 = b2:Min(v), h2:Max(v)
				end
				local neuf = AssetService:CreateEditableMesh({ FixedSize = false })
				local ids, blanc = {}, neuf:AddColor(Color3.new(1, 1, 1), 1)
				for i = 1, #x do
					ids[i] = neuf:AddVertex(
						((Vector3.new(x[i], y[i], z[i]) - b2) / (h2 - b2) - Vector3.one / 2) * (haut - bas)
					)
				end
				for i, g in f do
					local face = neuf:AddTriangle(ids[g[1]], ids[g[2]], ids[g[3]])
					local n = {}
					for k = 1, 3 do
						local v = normales[i][k]
						n[k] = neuf:AddNormal(Vector3.new(v[1], v[2], v[3]))
					end
					neuf:SetFaceNormals(face, n)
					neuf:SetFaceColors(face, { blanc, blanc, blanc })
				end
				local modele = AssetService:CreateMeshPartAsync(
					Content.fromUri("rbxassetid://" .. publier(neuf, "Decor " .. m.Name .. " " .. p.Name)),
					{ CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Automatic }
				)
				neuf:Destroy()
				local taille, cf = p.Size, p.CFrame
				p:ApplyMesh(modele)
				p.Size, p.CFrame = taille, cf
				table.insert(bilan, string.format("%s.%s : %d -> %d faces", m.Name, p.Name, #F, #f))
			end
		end
		m.Parent = decor
	end
end
return if #bilan > 0 then table.concat(bilan, "\n") else "déjà en place"
