--!nocheck
-- Lot 25 (troisième contrôle en 3D du 2026-12-24) : trois petites retouches de maillage, faites dans Studio (mode Édition). À
-- lancer APRÈS install_monde9_lot24.luau. Rejouable : une pièce déjà retouchée (attribut « Retouche5 ») est laissée telle
-- quelle ; son identifiant d'avant est rangé sous « <nom>__5 » dans ServerStorage.ArchivesMonde9.AvantRetouche.
--   rocher moussu (biome 1)      : la pointe de pierre traversait la mousse, réduite à un anneau vert ; elle passe dessous
--   champignons géants (4 et 10) : les lamelles noires dépassaient sous le bord du chapeau, comme des dents
--   temple du sphinx (3)         : les dorures citron prennent l'or des nids du désert
-- La chute des îles volantes (biomes 9 et 12) a son propre script : install_monde9_lot25_chutes.luau.
-- ETAPE = "annuler" remet les maillages d'avant. Essayé hors Studio par tools/apercu/biomes.luau.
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

local function normaleDe(o, f: number): Vector3
	local s = o.em:GetFaceVertices(f)
	local n = (o.monde[s[2]] - o.monde[s[1]]):Cross(o.monde[s[3]] - o.monde[s[1]])
	return if n.Magnitude > 1e-6 then n.Unit else HAUT
end

local function peindre(o, f: number, c: Color3)
	local ci = o.em:AddColor(Color3.new(math.min(1, c.R), math.min(1, c.G), math.min(1, c.B)), 1)
	o.em:SetFaceColors(f, { ci, ci, ci })
end

-- ombrage à plat recalculé après un déplacement de sommets
local function aplatir(o)
	for _, m in o.morceaux do
		for _, f in m.faces do
			local ni = o.em:AddNormal(normaleDe(o, f))
			o.em:SetFaceNormals(f, { ni, ni, ni })
		end
	end
end

local function rocherMousse(o)
	local roches, mousses = 0, 0
	for _, m in o.morceaux do
		local c = couleur(o, m)
		local verte = c.G > 2 * c.R
		if verte then
			mousses += 1
		else
			roches += 1
		end
		for s in m.sommets do
			local w = o.monde[s]
			if not verte and w.Y > 1.6 then
				o.monde[s] = V(w.X, 1.6 + (w.Y - 1.6) * 0.35, w.Z)
			elseif verte and w.Y > 2.1 then
				o.monde[s] = V(w.X, o.demi.Y, w.Z) -- la mousse devient le point le plus haut : l'encombrement ne change pas
			elseif verte and w.Y > 1.7 then
				o.monde[s] = w + V(0, 0.12, 0)
			end
		end
	end
	attendu("pierres du rocher moussu", roches, 3)
	attendu("mousses du rocher", mousses, 1)
	aplatir(o)
end

local function lamelles(o)
	local n = 0
	for _, m in o.morceaux do
		local c = couleur(o, m)
		if c.R < 0.05 and c.G < 0.2 and m.taille.Y < 0.7 then
			retirer(o, m)
			n += 1
		end
	end
	if n < 4 then
		error(n .. " groupes de lamelles seulement, rien n'est changé", 0)
	end
end

local function dorures(o)
	local n = 0
	for _, m in o.morceaux do
		for _, f in m.faces do
			local ci = o.em:GetFaceColors(f)
			local c = o.em:GetColor(ci[1])
			if c.R > 0.9 and c.G > 0.72 and c.G < 0.92 and c.B < 0.45 then
				peindre(o, f, Color3.new(1, 0.631, 0.067))
				n += 1
			end
		end
	end
	if n == 0 then
		error("aucune dorure citron", 0)
	end
end

local LISTE = {
	{ 1, "M_rocher_mousse_vc", rocherMousse },
	{ 3, "U_TempleSphinx_vc", dorures },
}
for _, k in { "M_champi_geant_vc", "M_champi_geant_b_vc", "L_champi_geant_vc", "L_champi_geant_b_vc" } do
	table.insert(LISTE, { 4, k, lamelles })
end

local etat = { faites = {}, erreurs = {}, absents = {}, total = #LISTE, rang = 0 }
_G.LOT25 = etat

if ETAPE == "annuler" then
	for nom, id in arch:GetAttributes() do
		local court = nom:match("^(.+)__5$")
		local p = court and source:FindFirstChild(court, true)
		if p and p:GetAttribute("Retouche5") then
			local neuf = AssetService:CreateMeshPartAsync(
				Content.fromUri("rbxassetid://" .. id),
				{ CollisionFidelity = p.CollisionFidelity, RenderFidelity = p.RenderFidelity }
			)
			local deux, avant = p.DoubleSided, p.Size
			p:ApplyMesh(neuf)
			p.Size = avant
			p.DoubleSided = deux
			p:SetAttribute("Retouche5", nil)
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
	if p:GetAttribute("Retouche5") then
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
		arch:SetAttribute(nom .. "__5", p.MeshId:match("%d+"))
		p:ApplyMesh(neuf)
		p.Size = avant
		p.DoubleSided = deux
		p:SetAttribute("Retouche5", 1)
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
