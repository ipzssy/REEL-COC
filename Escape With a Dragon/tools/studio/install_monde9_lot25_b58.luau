--!nocheck
-- Lot 25, biomes 5 à 8 (et 11) : retouches des maillages, faites dans Studio (mode Édition) APRÈS install_monde9_lot24.luau.
-- Rejouable : une pièce déjà retouchée (attribut « Retouche5 ») est laissée telle quelle ; son identifiant d'avant est rangé
-- sous « <nom>__5 » avec les autres. Même encombrement : Monde9Data reste valable.
--   biome 5 : fenêtres du palais de glace ramenées sur le mur des tours ; bords des aurores lissés (dents de scie)
--   biome 6 : la chute de lave passe devant la roche qui la coupait en deux ; fentes des rochers tracées sur les facettes
--   biome 7 : éclairs menés aux disques, fil des nids tendu de borne en borne, lampes mates ôtées (Monde9 pose les vraies)
--   biome 8 : dalles lisses au pied des grands arcs amincies, cachées dans les colonnes de falaise (Monde9Complements)
-- ETAPE = "annuler" remet les maillages d'avant. Essayé hors Studio par tools/apercu/biomes.luau.
local ETAPE = "tout"
local SEULEMENT = nil -- motif de nom : ne traite que ces pièces (nil = toutes)
local AssetService = game:GetService("AssetService")
local source = game:GetService("ServerStorage").Monde9Meshes
local arch = game:GetService("ServerStorage").ArchivesMonde9.AvantRetouche -- créé par les lots d'avant
local ECH = 0.411 -- studs du jeu par unité de maillage importé
local V = Vector3.new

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

-- maillage ouvert dans le repère de la pièce, en studs du jeu, découpé en morceaux (faces reliées par des sommets communs) ;
-- n = morceaux ou nœuds touchés, comparé au nombre prévu avant de publier
local function ouvrir(part)
	local em = AssetService:CreateEditableMeshAsync(part.MeshContent, { FixedSize = false })
	local fs, monde, premier, pere, morceaux = em:GetFaces(), {}, {}, {}, {}
	for _, s in em:GetVertices() do
		local w = em:GetPosition(s) * ECH
		local cle = string.format("%d,%d,%d", math.round(w.X * 50), math.round(w.Y * 50), math.round(w.Z * 50))
		premier[cle] = premier[cle] or s
		monde[s], pere[s] = w, premier[cle]
	end
	local function racine(s: number): number
		while pere[s] ~= s do
			pere[s] = pere[pere[s]]
			s = pere[s]
		end
		return s
	end
	local coins = em:BatchGetFaceAttributes(Enum.MeshAttribute.Vertex, fs)
	for _, l in coins do
		pere[racine(l[1])] = racine(l[2])
		pere[racine(l[2])] = racine(l[3])
	end
	for i, l in coins do
		local r, w = racine(l[1]), monde[l[1]]
		local m = morceaux[r] or { faces = {}, sommets = {}, min = w, max = w }
		morceaux[r] = m
		table.insert(m.faces, fs[i])
		for _, s in l do
			m.sommets[s] = true
			m.min, m.max = m.min:Min(monde[s]), m.max:Max(monde[s])
		end
		m.centre = (m.max + m.min) / 2
	end
	return { em = em, monde = monde, morceaux = morceaux, demi = part.MeshSize * ECH / 2, n = 0 }
end
local function retirer(o, m)
	for _, f in m.faces do
		o.em:RemoveFace(f)
	end
	o.n += 1
end
local function sommet(o, w: Vector3, c: number)
	local s = o.em:AddVertex(w / ECH)
	o.monde[s] = w
	return { s = s, c = c }
end
-- triangle tourné vers le dehors de la pièce, une couleur par coin
local function face(o, a, b, c)
	local n = (o.monde[b.s] - o.monde[a.s]):Cross(o.monde[c.s] - o.monde[a.s])
	if n:Dot(o.monde[a.s]) < 0 then
		b, c, n = c, b, -n
	end
	local f, ni = o.em:AddTriangle(a.s, b.s, c.s), o.em:AddNormal(n.Unit)
	o.em:SetFaceNormals(f, { ni, ni, ni })
	o.em:SetFaceColors(f, { a.c, b.c, c.c })
end
-- sommets des morceaux de plus de six faces, rangés par nœud (`cle` donne son numéro)
local function noeuds(o, cle: (Vector3) -> number)
	local g = {}
	for _, m in o.morceaux do
		for s in if #m.faces > 6 then m.sommets else {} do
			local w = o.monde[s]
			local k = cle(w)
			local q = g[k] or { l = {}, min = w, max = w }
			o.n += if g[k] then 0 else 1
			g[k] = q
			table.insert(q.l, s)
			q.min, q.max = q.min:Min(w), q.max:Max(w)
		end
	end
	return g
end

-- axe de chaque tour (depuis le milieu de la pièce), puis distance de ses quatre fenêtres au mur
local TOURS = { V(0.23, 5.4, 0), V(-9.77, -3, -18), V(-9.77, -3, 18), V(10.23, -5.4, -22), V(10.23, -5.4, 22) }
local RECUL = { 2.5, 1.1, 1.1, 0.83, 0.83 }
local function fenetres(o)
	for _, m in o.morceaux do
		for i, t in TOURS do
			local d = t - m.centre
			if d.Magnitude < 9.5 and math.abs(d.Y) < 0.5 then
				for s in m.sommets do
					o.monde[s] += V(d.X, 0, d.Z).Unit * RECUL[i]
				end
				o.n += 1
			end
		end
	end
end

-- 113 colonnes de quatre sommets : une sur deux est un pli du rideau (lot 24), qui montait et descendait moins que les autres
local function aurore(o)
	local function colonne(w: Vector3): number
		return math.round((w.X + o.demi.X - 2.7) / ((o.demi.X * 2 - 5.4) / 110))
	end
	for k, q in noeuds(o, colonne) do
		local pli = if k % 2 == 1 and k > 0 and k < 111 then q.l else {}
		local voile = q.max.Y -- bas du voile, au-dessus de la frange
		for _, s in pli do
			local y = o.monde[s].Y
			voile = if y > q.min.Y + 1 then math.min(voile, y) else voile
		end
		for _, s in pli do
			local d = o.monde[s].Y - voile
			o.monde[s] += if d < -0.1 then V(0, -2.5, 0.5) else V(0, d / 4, -1.1 * d / (q.max.Y - voile))
		end
	end
end

-- le cône du volcan et l'éperon de sa base avancent jusqu'à 9 studs devant la nappe, entre 58 et 78 studs de haut : elle
-- coule dessus, puis tombe droit de leur bord. Plans relevés sur U_Volcan_vc (z depuis le milieu de la chute)
local function chute(o)
	local C = V(-114.33, 51.18, 0)
	for _, m in o.morceaux do
		for s in if #m.faces > 200 then m.sommets else {} do -- pas la flaque
			local w = o.monde[s] + C
			local y, bord = math.max(w.Y, 60), math.max(w.Y, (164.65 - 0.738 * w.Z) / 2.519)
			local cone = math.max(-90.73 - 0.517 * y, -85.59 - 0.574 * y - 0.481 * w.Z)
			o.monde[s] = V(math.max(w.X, cone + 1.4, -66.23 - 0.822 * bord - 0.738 * w.Z), w.Y, w.Z) - C
			o.n = 1
		end
	end
end

-- fentes : pointe, paires gauche et droite, pointe, en millièmes de la demi-taille de la pièce ; couleurs de sommet qui
-- s'affichent en orange vif, et en rouge sombre aux pointes (loi du néon : Shared/Util/Neon.luau)
local PETIT = {
	"308,914,411 414,466,720 355,463,762 571,249,800 505,234,855 634,43,746 578,56,793 513,-420,844",
	"-64,964,471 -33,500,779 -97,527,751 -242,228,922 -311,233,908 -147,-403,889",
	"-259,944,-248 -306,664,-452 -255,604,-496 -687,374,-659",
	"254,915,-188 254,516,-551 313,513,-511 450,241,-660 505,252,-611 457,-239,-631",
}
local GRAND = {
	"417,868,163 559,482,343 543,454,402 870,93,235 835,100,287 800,-494,438",
	"-270,968,364 -218,511,663 -272,525,642 -399,233,796 -455,236,782 -315,-406,752",
	"-493,938,-195 -702,515,-432 -684,522,-491 -960,131,-336 -952,122,-398 -982,-191,-499",
	"26,967,-522 -86,585,-691 -34,650,-674 219,317,-946",
}
local function fentes(traces: { string })
	return function(o)
		for _, m in o.morceaux do
			retirer(o, m)
		end
		local vif, sombre = o.em:AddColor(Color3.new(0.5, 0.62, 1), 1), o.em:AddColor(Color3.new(0.45, 0.44, 1), 1)
		for _, t in traces do
			local p = {}
			for x, y, z in t:gmatch("(%-?%d+),(%-?%d+),(%-?%d+)") do
				table.insert(p, sommet(o, V(tonumber(x), tonumber(y), tonumber(z)) / 1000 * o.demi, vif))
			end
			p[1].c, p[#p].c = sombre, sombre
			for k = 1, #p - 2 do
				face(o, p[k], p[k + 1], p[k + 2])
			end
		end
	end
end

-- six éclairs partent des lampes de la bobine, un tous les 60 degrés ; les disques au sol sont 17 degrés plus loin
local function eclairs(o)
	local function rang(w: Vector3): number
		return math.round(math.deg(math.atan2(w.X + 0.37, w.Z + 0.83)) / 60) % 6
	end
	for k, q in noeuds(o, rang) do
		local a, b = math.rad(60 * k), math.rad(60 * k + 17.2)
		local pied = V(30 * math.sin(b) - 34 * math.sin(a), 0, 30 * math.cos(b) - 34 * math.cos(a))
		for _, s in q.l do
			o.monde[s] += pied * (q.max.Y - o.monde[s].Y) / (q.max.Y + o.demi.Y)
		end
	end
end

-- douze nœuds en cercle, un sur deux à une borne (angle de la première, hauteur) : ceux-là la touchent, les autres se
-- rapprochent de la ligne droite entre deux bornes
local function fil(angle: number, haut: number)
	local function rang(w: Vector3): number
		return math.round((math.deg(math.atan2(w.Z, w.X)) - angle) / 30) % 12
	end
	return function(o)
		for k, q in noeuds(o, rang) do
			local a, milieu, pli = math.rad(angle + 30 * k), (q.min + q.max) / 2, k % 2
			local r, y = 8 - 0.9 * pli, haut + 0.4 * pli * math.sign(milieu.Y - haut)
			for _, s in q.l do
				o.monde[s] += V(r * math.cos(a), y, r * math.sin(a)) - milieu
			end
		end
	end
end

local function lampes(o)
	for _, m in o.morceaux do
		local c = m.centre
		if math.max(math.abs(c.X + 22), math.abs(c.Y - 4.2), math.abs(math.abs(c.Z) - 38)) < 0.5 then
			retirer(o, m)
		end
	end
end

local function dalles(o)
	for _, m in o.morceaux do
		if #m.faces == 12 and m.max.Y - m.min.Y > 40 then
			for s in m.sommets do
				o.monde[s] = m.centre + (o.monde[s] - m.centre) * V(0.35, 1, 0.35)
			end
			o.n += 1
		end
	end
end

-- biome, pièce, retouche, morceaux ou nœuds prévus
local LISTE = {
	{ 5, "U_PalaisGlace_glow_8fe6ff", fenetres, 20 },
	{ 6, "U_Cascade6_glow_ff5a14", chute, 1 },
	{ 6, "M_roc_lave_glow_ff5a14", fentes(PETIT), 4 },
	{ 6, "M_roc_lave_g_glow_ff5a14", fentes(GRAND), 4 },
	{ 7, "U_CitadelleTesla_glow_9fe8ff", eclairs, 6 },
	{ 7, "U_CitadelleTesla_vc", lampes, 4 },
	{ 7, "U_Nid7_0_glow_dff3ff", fil(0, -0.14), 12 },
	{ 7, "U_Nid7_1_glow_dff3ff", fil(-14.4, -0.02), 12 },
	{ 7, "U_Nid7_2_glow_dff3ff", fil(-28.9, -0.08), 12 },
}
for _, k in { "0_glow_6affc7", "1_glow_7fe8ff", "2_glow_af79ff", "3_glow_6affc7" } do
	table.insert(LISTE, { 5, "U_Aurore" .. k, aurore, 113 })
end
for _, k in { "", "_001", "_003", "_004" } do
	table.insert(LISTE, { 8, "U_CoteGrotte" .. k .. "_vc", dalles, 2 })
end

local etat = { faites = {}, erreurs = {} }
_G.LOT25B58 = etat -- à relire si l'appel expire avant la fin
local function traiter(b: number, nom: string, retouche, prevu: number)
	local p = source[string.format("Biome%02d", b)]:FindFirstChild(nom, true)
	local annuler, id = ETAPE == "annuler", arch:GetAttribute(nom .. "__5")
	if (SEULEMENT and not nom:find(SEULEMENT)) or (p:GetAttribute("Retouche5") == 1) ~= annuler then
		return
	end
	if not annuler then
		arch:SetAttribute(nom .. "__5", p.MeshId:match("%d+"))
		local o = ouvrir(p)
		retouche(o)
		assert(o.n == prevu, string.format("%d morceaux au lieu de %d, rien n'est changé", o.n, prevu))
		local gris = o.em:AddColor(Color3.new(0.5, 0.5, 0.5), 1)
		for _, e in { -0.004, 0.004 } do -- un triangle minuscule à chaque bout garde l'encombrement d'origine
			local w = o.demi * math.sign(e)
			face(o, sommet(o, w, gris), sommet(o, w - V(e, 0, 0), gris), sommet(o, w - V(0, e, 0), gris))
		end
		for s, w in o.monde do
			o.em:SetPosition(s, w / ECH)
		end
		o.em:RemoveUnused()
		id = publier(o.em, string.format("Decor %02d %s", b, (nom:gsub("_", " "))), 1)
		o.em:Destroy()
	end
	local options = { CollisionFidelity = p.CollisionFidelity, RenderFidelity = p.RenderFidelity }
	local neuf = AssetService:CreateMeshPartAsync(Content.fromUri("rbxassetid://" .. id), options)
	assert((neuf.MeshSize - p.MeshSize).Magnitude < 0.05, "encombrement changé, rien n'est posé")
	local deux, avant = p.DoubleSided, p.Size
	p:ApplyMesh(neuf)
	p.Size, p.DoubleSided = avant, deux
	p:SetAttribute("Retouche5", if annuler then nil else 1)
	table.insert(etat.faites, nom)
end

for _, r in LISTE do
	local ok, err = pcall(traiter, table.unpack(r))
	if not ok then
		table.insert(etat.erreurs, r[2] .. " : " .. tostring(err))
	end
end
return string.format("%d faites, %d erreurs\n%s", #etat.faites, #etat.erreurs, table.concat(etat.erreurs, "\n"))
