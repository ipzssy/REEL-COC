--!nocheck
-- Lot 25 (F487) : cou des douze gardiens (Assets.Gardiens). À lancer dans Studio, mode Édition, après install_gardiens5.luau.
-- Le cou fait partie du corps : c'est un tube ouvert, que la tête cache au repos. La charnière de la tête était à l'arrière de
-- sa boîte (cornes et couronne comprises), loin du cou : quand la gueule se levait, la tête s'en détachait et on voyait dans le
-- tube. Deux gestes, les mêmes pour tous : la charnière va au centre du bout du cou, et une calotte de la même peau (60 triangles
-- par tête, pièce « Cou », immobile avec le corps) referme le tube. Aucune pièce sculptée n'est modifiée.
-- Rejouable : un gardien déjà fait (attribut « Cou25 ») est laissé tel quel ; les maillages publiés sont réutilisés (IDS).
-- ETAPE : "mesurer", "poser" ou "annuler" (ancienne charnière gardée dans l'attribut « Avant25 » de la tête).
local ETAPE = "mesurer"
local IDS: { [string]: string } = {
	Gardien1 = "80640148159168",
	Gardien2 = "126282908197507",
	Gardien3 = "104662446721192",
	Gardien4 = "101042349284994",
	Gardien5 = "89987114445415",
	Gardien6 = "134290001733552",
	Gardien7 = "127268464096344",
	Gardien8 = "129065898347222",
	Gardien9 = "78917349454854",
	Gardien10 = "140558485710562",
	Gardien11 = "92590266458171",
	Gardien12 = "73734330697035",
}
local AssetService = game:GetService("AssetService")
local dossier = game:GetService("ReplicatedStorage").Assets.Gardiens
local ANNEAU = 12 -- points du bout de chaque cou
local HAUTEUR = 0.85 -- hauteur de la calotte, en rayons du cou
local ETAGES = { 0, 28, 56 } -- degrés, puis le sommet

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

-- bouts de cou du corps : boucles de 12 arêtes ouvertes { p = position (repère du gardien), u, v = teinte aux deux bouts de l'arête }
local function cous(corps: MeshPart, pv: CFrame)
	local em = AssetService:CreateEditableMeshAsync(corps.MeshContent, { FixedSize = false })
	local ech = corps.Size / corps.MeshSize
	local numero, cle, pos, n = {}, {}, {}, 0
	for _, s in em:GetVertices() do
		local p = em:GetPosition(s)
		local c = ("%d_%d_%d"):format(math.round(p.X * 200), math.round(p.Y * 200), math.round(p.Z * 200))
		if not numero[c] then
			n += 1
			numero[c], pos[n] = n, pv:PointToObjectSpace(corps.CFrame * (p * ech))
		end
		cle[s] = numero[c]
	end
	local aretes = {}
	for _, f in em:GetFaces() do
		local s, u = em:GetFaceVertices(f), em:GetFaceUVs(f)
		for i = 1, 3 do
			local j = i % 3 + 1
			local a, b = cle[s[i]], cle[s[j]]
			if a ~= b then
				local e = math.min(a, b) .. "_" .. math.max(a, b)
				aretes[e] = if aretes[e] == nil then { a, b, u[i], u[j] } else false
			end
		end
	end
	local suite = {}
	for _, e in aretes do
		if e then
			suite[e[1]] = e
		end
	end
	local out = {}
	while next(suite) do
		local depart = next(suite)
		local b, x = {}, depart
		while suite[x] do
			local e = suite[x]
			suite[x] = nil
			table.insert(b, { p = pos[e[1]], u = em:GetUV(e[3]), v = em:GetUV(e[4]) })
			x = e[2]
		end
		if x == depart and #b == ANNEAU then
			local c, r = Vector3.zero, 0
			for _, q in b do
				c += q.p / ANNEAU
			end
			for _, q in b do
				r += (q.p - c).Magnitude / ANNEAU
			end
			if r > 0.5 then
				table.insert(out, { points = b, centre = c, rayon = r })
			end
		end
	end
	em:Destroy()
	return out
end

local function calotte(em, sommets, cou, vers: Vector3, origine: Vector3)
	local n = Vector3.zero
	for i, q in cou.points do
		n += (q.p - cou.centre):Cross(cou.points[i % ANNEAU + 1].p - cou.centre)
	end
	n = n.Unit
	if n:Dot(vers - cou.centre) < 0 then
		n = -n
	end
	local dedans = cou.centre - n * cou.rayon
	local function etage(g: number, i: number): Vector3
		local a = math.rad(g)
		return cou.centre + (cou.points[i].p - cou.centre) * math.cos(a) + n * cou.rayon * HAUTEUR * math.sin(a)
	end
	local function face(p: { Vector3 }, uv: { Vector2 })
		local no = (p[2] - p[1]):Cross(p[3] - p[1])
		if no:Dot((p[1] + p[2] + p[3]) / 3 - dedans) < 0 then
			p, uv, no = { p[1], p[3], p[2] }, { uv[1], uv[3], uv[2] }, -no
		end
		local s = {}
		for i = 1, 3 do
			s[i] = em:AddVertex(p[i] - origine)
			sommets[s[i]] = p[i] - origine
		end
		local f = em:AddTriangle(s[1], s[2], s[3])
		local ni = em:AddNormal(no.Unit)
		em:SetFaceNormals(f, { ni, ni, ni })
		em:SetFaceUVs(f, { em:AddUV(uv[1]), em:AddUV(uv[2]), em:AddUV(uv[3]) })
	end
	local haut = cou.centre + n * cou.rayon * HAUTEUR
	for i, q in cou.points do
		local j = i % ANNEAU + 1
		for k = 1, #ETAGES - 1 do
			local a, b, c, d =
				etage(ETAGES[k], i), etage(ETAGES[k], j), etage(ETAGES[k + 1], j), etage(ETAGES[k + 1], i)
			face({ a, b, c }, { q.u, q.v, q.v })
			face({ a, c, d }, { q.u, q.v, q.u })
		end
		face({ etage(ETAGES[#ETAGES], i), etage(ETAGES[#ETAGES], j), haut }, { q.u, q.v, (q.u + q.v) / 2 })
	end
end

local lignes = {}
for i = 1, 12 do
	local m = dossier:FindFirstChild("Gardien" .. i)
	if not m then
		table.insert(lignes, i .. " absent")
		continue
	end
	local pv = m:GetPivot()
	if ETAPE == "annuler" then
		for _, t in m:GetChildren() do
			local avant = t:GetAttribute("Avant25")
			if avant then
				t.Charniere.Position = avant
				t:SetAttribute("Avant25", nil)
			end
		end
		local cou = m:FindFirstChild("Cou")
		if cou then
			cou:Destroy()
		end
		m:SetAttribute("Cou25", nil)
		table.insert(lignes, i .. " remis")
		continue
	elseif m:GetAttribute("Cou25") then
		table.insert(lignes, i .. " déjà fait")
		continue
	end
	local corps = m.Corps
	local bouts = cous(corps, pv)
	local em = AssetService:CreateEditableMesh({ FixedSize = false })
	local sommets, detail = {}, {}
	local origine = if bouts[1] then bouts[1].centre else Vector3.zero
	local tetes = {}
	for _, cle in { "", "2", "3" } do
		local tete = m:FindFirstChild("Tete" .. cle)
		if tete then
			local machoire = m:FindFirstChild("Machoire" .. cle) or tete
			local x = pv:PointToObjectSpace(machoire.Position).X
			local choix
			for _, b in bouts do
				if not choix or math.abs(b.centre.X - x) < math.abs(choix.centre.X - x) then
					choix = b
				end
			end
			assert(
				choix and math.abs(choix.centre.X - x) < 1,
				"bout du cou introuvable : gardien " .. i .. " tête " .. cle
			)
			local ecart = (pv:PointToObjectSpace(tete.Charniere.WorldPosition) - choix.centre).Magnitude
			table.insert(tetes, { tete, choix })
			table.insert(detail, ("tête%s : cou de %.2f, charnière à %.2f"):format(cle, choix.rayon, ecart))
			calotte(em, sommets, choix, pv:PointToObjectSpace(tete.Position), origine)
		end
	end
	if ETAPE == "poser" then
		local mi, ma = Vector3.one * 1e9, Vector3.one * -1e9
		for _, p in sommets do
			mi, ma = mi:Min(p), ma:Max(p)
		end
		local centre = (mi + ma) / 2
		for s, p in sommets do
			em:SetPosition(s, p - centre)
		end
		IDS[m.Name] = IDS[m.Name] or publier(em, "Cou " .. m.Name)
		local neuf = AssetService:CreateMeshPartAsync(
			Content.fromUri("rbxassetid://" .. IDS[m.Name]),
			{ CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Performance }
		)
		local p = corps:Clone()
		p:ClearAllChildren()
		p.Name = "Cou"
		p.PivotOffset = CFrame.identity
		p:ApplyMesh(neuf)
		p.TextureID = corps.TextureID -- ApplyMesh reprend celle du maillage neuf, donc aucune
		p.Size = ma - mi
		p.CFrame = pv * CFrame.new(origine + centre)
		p.Parent = m
		for _, t in tetes do
			t[1]:SetAttribute("Avant25", t[1].Charniere.Position)
			t[1].Charniere.WorldPosition = pv * t[2].centre
		end
		m:SetAttribute("Cou25", IDS[m.Name])
	end
	table.insert(
		lignes,
		("%d %s : %d triangles ; %s"):format(i, IDS[m.Name] or "-", #em:GetFaces(), table.concat(detail, " ; "))
	)
	em:Destroy()
end
return table.concat(lignes, "\n")
