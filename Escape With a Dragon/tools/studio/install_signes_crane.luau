--!nocheck
-- Lot 24 (F464) : signes gravés sur le crâne d'entrée des bases (Assets.EntreeCrane.Runes et Variante2_Runes). À lancer dans
-- Studio, mode Édition. Rejouable : une pièce déjà corrigée (attribut « Signes24 ») est laissée telle quelle.
-- Deux des huit motifs tirés par blender/scripts/v324_modeles.py (une hampe et deux bras levés de part et d'autre) avaient la
-- forme d'une rune reprise par des groupes extrémistes : hors de question dans un jeu pour enfants. Un des deux bras passe du
-- même côté que l'autre, plus bas (deux barres parallèles, comme les autres signes). Seuls ces traits bougent : même nombre de
-- triangles, encombrement repris à quelques centièmes de stud. ETAPE : "compter", "corriger" ou "annuler" (remet le maillage d'avant, gardé en attribut).
local ETAPE = "corriger"
local AssetService = game:GetService("AssetService")
local crane = game:GetService("ReplicatedStorage").Assets.EntreeCrane

local function publier(em, titre: string): string
	for _ = 1, 8 do
		local ok, r = pcall(function()
			return AssetService:CreatePlatformContentAsync(em, Enum.AssetType.Mesh, { Name = titre })
		end)
		if ok then
			return tostring(r.Uri):match("%d+") :: string
		elseif typeof(r) == "table" and r.Code == "RateLimited" then
			task.wait((r.RetryAfter or 20) + 1)
		else
			error(if typeof(r) == "table" then r.Code .. " " .. r.Message else tostring(r), 0)
		end
	end
	error("trop d'essais", 0)
end

-- traits (boîtes) du maillage : sommets, centre, axe long, longueur
local function lire(em)
	local pere, parCle, pos = {}, {}, {}
	local function racine(x)
		while pere[x] ~= x do
			pere[x] = pere[pere[x]]
			x = pere[x]
		end
		return x
	end
	for _, v in em:GetVertices() do
		local p = em:GetPosition(v)
		pos[v], pere[v] = p, v
		local k = ("%.2f %.2f %.2f"):format(p.X, p.Y, p.Z)
		if parCle[k] then
			pere[v] = racine(parCle[k])
		else
			parCle[k] = v
		end
	end
	for _, f in em:GetFaces() do
		local s = em:GetFaceVertices(f)
		for i = 2, #s do
			pere[racine(s[i])] = racine(s[1])
		end
	end
	local par = {}
	for v in pere do
		local r = racine(v)
		par[r] = par[r] or {}
		table.insert(par[r], v)
	end
	local traits = {}
	for _, vs in par do
		local coins, vus = {}, {}
		for _, v in vs do
			local p = pos[v]
			local k = ("%.2f %.2f %.2f"):format(p.X, p.Y, p.Z)
			if not vus[k] then
				vus[k] = true
				table.insert(coins, p)
			end
		end
		local axe, long = Vector3.yAxis, 0
		for i = 1, #coins do
			for j = i + 1, #coins do
				local d = coins[j] - coins[i]
				if d.Magnitude > long then
					axe, long = d.Unit, d.Magnitude
				end
			end
		end
		table.sort(coins, function(a, b)
			return a:Dot(axe) < b:Dot(axe)
		end)
		local a, b, m = Vector3.zero, Vector3.zero, #coins / 2
		for i, p in coins do
			if i <= m then
				a += p / m
			else
				b += p / m
			end
		end
		table.insert(traits, { vs = vs, a = a, b = b, c = (a + b) / 2, l = (b - a).Magnitude })
	end
	return traits, pos
end

local function boite(pos)
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, p in pos do
		lo, hi = lo:Min(p), hi:Max(p)
	end
	return lo, hi
end

local sortie = {}
for _, nom in { "Runes", "Variante2_Runes" } do
	local d = crane:FindFirstChild(nom)
	if ETAPE == "annuler" then
		local avant = d:GetAttribute("MaillageAvant24")
		if avant then
			d:ApplyMesh(AssetService:CreateMeshPartAsync(Content.fromUri(avant)))
			d.Size, d.CFrame = d:GetAttribute("TailleAvant24"), d:GetAttribute("CadreAvant24")
			d:SetAttribute("MaillageAvant24", nil)
			d:SetAttribute("Signes24", nil)
		end
		table.insert(sortie, nom .. " : maillage d'avant remis")
		continue
	elseif d:GetAttribute("Signes24") and ETAPE == "corriger" then
		table.insert(sortie, nom .. " : déjà corrigé")
		continue
	end
	local em = AssetService:CreateEditableMeshAsync(d.MeshContent, { FixedSize = false })
	local traits, pos = lire(em)
	local lo, hi = boite(pos)
	-- les traits d'un même signe se touchent : on part de chaque hampe, la longueur la plus fréquente parmi les longs traits
	-- (les croix du motif 6 sont plus longues, mais rares)
	local hampeL, fois = 0, 0
	for _, t in traits do
		local n = 0
		for _, u in traits do
			n += if math.abs(u.l - t.l) < 0.5 then 1 else 0
		end
		if t.l > 70 and n > fois then
			hampeL, fois = t.l, n
		end
	end
	local taille = hampeL / 2.11 -- hampe = 2 unités, plus la largeur du trait (0,11)
	local vus = 0
	for _, h in traits do
		if math.abs(h.l - hampeL) > hampeL * 0.02 then
			continue
		end
		local axe = (h.b - h.a).Unit
		local bras = {}
		for _, t in traits do
			if t ~= h and (t.c - h.c).Magnitude < taille * 1.1 then
				-- pied = bout le plus proche de la hampe ; il faut un trait qui PART de la hampe, en biais
				local function ecart(p)
					local r = p - h.c
					return (r - axe * r:Dot(axe)).Magnitude
				end
				local p, q = t.a, t.b
				if ecart(p) > ecart(q) then
					p, q = q, p
				end
				local v = q - p
				local travers = v - axe * v:Dot(axe)
				if ecart(p) < taille * 0.12 and travers.Magnitude > taille * 0.4 then
					table.insert(bras, { t = t, pied = (p - h.c):Dot(axe), monte = v:Dot(axe), u = travers })
				end
			end
		end
		for i = 1, #bras do
			for j = i + 1, #bras do
				local x, y = bras[i], bras[j]
				local memePied = math.abs(x.pied - y.pied) < taille * 0.1
				local memePente = math.abs(x.monte - y.monte) < taille * 0.1 and math.abs(x.monte) > taille * 0.2
				local opposes = (x.u + y.u).Magnitude < taille * 0.15
				if memePied and memePente and opposes then
					vus += 1
					local garde, moins = nil, math.huge -- celui des deux bras dont le départ change le moins l'encombrement
					for _, k in { x, y } do
						-- demi-tour autour de la hampe, puis descente d'une demi-unité vers le pied du signe
						local bas = -axe * math.sign(x.monte) * taille * 0.5
						local neuf = table.clone(pos)
						for _, v in k.t.vs do
							local r = pos[v] - h.c
							local le = axe * r:Dot(axe)
							neuf[v] = h.c + le - (r - le) + bas
						end
						local a, b = boite(neuf)
						local change = (a - lo).Magnitude + (b - hi).Magnitude
						if change < moins then
							garde, moins = { vs = k.t.vs, pos = neuf }, change
						end
					end
					for _, v in garde.vs do
						pos[v] = garde.pos[v]
						em:SetPosition(v, pos[v])
					end
				end
			end
		end
	end
	local a, b = boite(pos)
	local ecart = ((a + b) - (lo + hi)) / 2
	if ETAPE == "corriger" and vus > 0 then
		local avant = d.MeshContent.Uri
		local id = publier(em, "EntreeCrane_" .. nom .. "_signes")
		local neuf = AssetService:CreateMeshPartAsync(Content.fromAssetId(tonumber(id)))
		local tailleAvant, cadreAvant = d.Size, d.CFrame
		local echelle = d.Size / d.MeshSize
		assert((neuf.MeshSize - (b - a)).Magnitude < 0.5 and ecart.Magnitude < 20, "encombrement inattendu")
		d:ApplyMesh(neuf)
		d.Size = neuf.MeshSize * echelle
		d.CFrame *= CFrame.new(ecart * echelle)
		d:SetAttribute("MaillageAvant24", avant)
		d:SetAttribute("TailleAvant24", tailleAvant)
		d:SetAttribute("CadreAvant24", cadreAvant)
		d:SetAttribute("Signes24", true)
	end
	em:Destroy()
	table.insert(
		sortie,
		("%s : %d signes à reprendre, encombrement décalé de %.3f"):format(nom, vus, ecart.Magnitude)
	)
end
return table.concat(sortie, "\n")
