--!nocheck
-- Lot 25 (contrôle en 3D du 2026-12-24) : la chute d'eau des îles volantes (biomes 9 et 12), faite dans Studio (mode Édition).
-- Le jeu reprenait la cascade de glace du biome 5 : une feuille sans épaisseur (un fil, vue de côté), qui finissait sur un
-- disque bleu bordé de cailloux, suspendu dès que le nuage d'en dessous passait à sa version lointaine, plus basse.
-- Le pavé M_ile_glow_c2ecff du biome 9, inutilisé, devient la chute : nappe bombée et fermée, qui sort de l'herbe, passe le
-- bord de l'île et finit dans une écume pâle, assez haute pour s'enfoncer dans le sol. Même encombrement ; World/Monde9 la
-- pose à ses vraies proportions (CHUTE_ILE) dès qu'elle porte l'attribut « Retouche5 ».
-- Rejouable ; l'identifiant d'avant est rangé sous « M_ile_glow_c2ecff__5 » dans ServerStorage.ArchivesMonde9.AvantRetouche,
-- ETAPE = "annuler" le remet. Essayé hors Studio par tools/apercu/biomes.luau.
local ETAPE = "tout"
local AssetService = game:GetService("AssetService")
local ServerStorage = game:GetService("ServerStorage")
local V = Vector3.new
local NOM = "M_ile_glow_c2ecff"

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
local p = ServerStorage.Monde9Meshes.Biome09:FindFirstChild(NOM, true)
if not p then
	return NOM .. " introuvable"
end

local function poser(id: string, retouche: number?)
	local neuf = AssetService:CreateMeshPartAsync(
		Content.fromUri("rbxassetid://" .. id),
		{ CollisionFidelity = p.CollisionFidelity, RenderFidelity = p.RenderFidelity }
	)
	if (neuf.MeshSize - p.MeshSize).Magnitude > 0.05 then
		error("encombrement changé, rien n'est posé (" .. tostring(neuf.MeshSize) .. ")", 0)
	end
	local avant = p.Size
	p:ApplyMesh(neuf)
	p.Size = avant
	p:SetAttribute("Retouche5", retouche)
end
if ETAPE == "annuler" then
	if p:GetAttribute("Retouche5") then
		poser(arch:GetAttribute(NOM .. "__5"), nil)
	end
	return NOM .. " : maillage d'avant remis"
elseif p:GetAttribute("Retouche5") then
	return NOM .. " : déjà retouché"
end

-- dessin en seizièmes de la largeur de l'eau : x vers le large (0 = bord de l'île), y depuis le haut, z en travers.
-- La boîte (X0 à X1, HAUT, 2 LARGE) est ramenée à celle du pavé ; elle doit rester celle de CHUTE_ILE dans Monde9.luau.
local X0, X1, HAUT, LARGE = -7, 16.5, 110, 12
local BOITE = V(X1 - X0, HAUT, 2 * LARGE)
local taille = p.MeshSize
local em = AssetService:CreateEditableMesh({ FixedSize = false })
local ou = {} -- place de chaque sommet, dans les unités du dessin
local function sommet(q: Vector3): number
	q = V(math.clamp(q.X, X0, X1), math.clamp(q.Y, -HAUT, 0), math.clamp(q.Z, -LARGE, LARGE))
	local s = em:AddVertex((q - V((X0 + X1) / 2, -HAUT / 2, 0)) / BOITE * taille)
	ou[s] = q
	return s
end
-- triangle tourné vers `vers`, une couleur et une normale par coin
local function face(s, cols, nors, vers: Vector3)
	local n = (ou[s[2]] - ou[s[1]]):Cross(ou[s[3]] - ou[s[1]])
	if n.Magnitude < 1e-4 then
		return
	end
	local ordre = if n:Dot(vers) < 0 then { 1, 3, 2 } else { 1, 2, 3 }
	local f = em:AddTriangle(s[ordre[1]], s[ordre[2]], s[ordre[3]])
	local ni, ci = {}, {}
	for k, i in ordre do
		ni[k] = em:AddNormal((nors[i] * BOITE / taille).Unit) -- la pièce est étirée dans le jeu : normales corrigées
		ci[k] = em:AddColor(cols[i], 1)
	end
	em:SetFaceNormals(f, ni)
	em:SetFaceColors(f, ci)
end

-- nappe ------------------------------------------------------------------------------------------------------------------
-- de l'herbe au pied : x, y du milieu, bombé vers l'avant, creux vers l'arrière, demi-largeur
local RANGS = {
	{ -6.5, -3.4, 0.2, 0.6, 6.6 },
	{ -3, -1.4, 0.9, 0.6, 7 },
	{ 0.4, -1.2, 1.2, 0.6, 7.2 },
	{ 2.7, -1.8, 1.6, 0.6, 7.3 },
	{ 4.1, -4.2, 2.2, 0.8, 7.4 },
	{ 4.9, -10, 2.7, 1, 7.4 },
	{ 5.6, -24, 3, 1.1, 7.5 },
	{ 6.3, -44, 3.2, 1.2, 7.7 },
	{ 7, -66, 3.3, 1.2, 7.9 },
	{ 7.6, -88, 3.4, 1.2, 8.1 },
	{ 8.1, -110, 3.4, 1.2, 8.3 },
}
local DEVANT = { -1, -0.74, -0.42, -0.1, 0.24, 0.52, 0.78, 1 }
local DOS = { 0.6, -0.6 }
-- mêmes bleus que les autres cascades du jeu (lot 23) : moyen, clair, profond
local TONS = { Color3.fromHex("8fdcfb"), Color3.fromHex("d3f4ff"), Color3.fromHex("5fc0ec") }
local rnd = Random.new(25)
local anneaux, normales = {}, {}
for r, q in RANGS do
	local a, b = RANGS[math.max(1, r - 1)], RANGS[math.min(#RANGS, r + 1)]
	local n = V(a[2] - b[2], b[1] - a[1], 0).Unit -- vers le ciel sur l'herbe, vers le large ensuite
	anneaux[r], normales[r] = {}, {}
	for j, u in DEVANT do
		local bord = math.abs(u) == 1
		local large = u * q[5] * (if bord then rnd:NextNumber(0.94, 1.03) else 1)
		local bosse = q[3] * (1 - u * u + (if bord then 0 elseif j % 2 == 0 then 0.1 else -0.06))
		anneaux[r][j] = sommet(V(q[1], q[2], large) + n * bosse)
		normales[r][j] = (n + V(0, 0, u * 0.9)).Unit
	end
	for _, u in DOS do
		table.insert(anneaux[r], sommet(V(q[1], q[2], u * q[5]) - n * q[4]))
		table.insert(normales[r], (V(0, 0, u * 0.5) - n).Unit)
	end
end
-- filets : une teinte par colonne, du haut en bas, qui ondule et blanchit vers le pied
local function ton(j: number, r: number): Color3
	local a, b = TONS[j % 3 + 1], TONS[(j + 1 + j // 3) % 3 + 1]
	local c = a:Lerp(b, 0.25 + 0.25 * math.sin(r * 0.9 + j * 2.3))
	return c:Lerp(TONS[2], ((r - 1) / (#RANGS - 1)) ^ 2 * 0.6)
end
local tour = #DEVANT + #DOS
for r = 1, #RANGS - 1 do
	for j = 1, tour do
		local k = j % tour + 1
		local a, b, c, d = anneaux[r][j], anneaux[r][k], anneaux[r + 1][j], anneaux[r + 1][k]
		local na, nb, nc, nd = normales[r][j], normales[r][k], normales[r + 1][j], normales[r + 1][k]
		local haut, bas = ton(j, r), ton(j, r + 1)
		local vers = na + nb + nc + nd
		face({ a, b, c }, { haut, haut, bas }, { na, nb, nc }, vers)
		face({ b, d, c }, { haut, bas, bas }, { nb, nd, nc }, vers)
	end
end

-- écume ------------------------------------------------------------------------------------------------------------------
-- boules pâles à l'ombrage doux autour du pied : x, z, rayon, hauteur ; ce qui est caché dans une voisine n'est pas construit
local BOULES = {
	{ 11.7, 0.4, 4.6, 4.4 },
	{ 10.4, 6, 4, 3.7 },
	{ 10.9, -5.6, 3.8, 3.3 },
	{ 7.2, 9, 2.9, 2.6 },
	{ 6.8, -8.9, 3, 2.9 },
	{ 3.8, 5.4, 2.9, 2.1 },
	{ 3.6, -5, 2.7, 2 },
}
local BLANC, OMBRE = Color3.new(1, 1, 1), Color3.fromHex("bfe2f6")
local function sphere() -- 80 faces
	local d = (1 + math.sqrt(5)) / 2
	local pts, f = {}, {}
	for _, q in { { 0, 1, d }, { 0, 1, -d }, { 0, -1, d }, { 0, -1, -d } } do
		table.insert(pts, V(q[1], q[2], q[3]).Unit)
		table.insert(pts, V(q[2], q[3], q[1]).Unit)
		table.insert(pts, V(q[3], q[1], q[2]).Unit)
	end
	local cote = 2 / math.sqrt(1 + d * d) * 1.01
	for i = 1, 12 do
		for j = i + 1, 12 do
			for k = j + 1, 12 do
				local a, b, c = pts[i], pts[j], pts[k]
				if math.max((a - b).Magnitude, (b - c).Magnitude, (a - c).Magnitude) < cote then
					local x, y, z = (a + b).Unit, (b + c).Unit, (c + a).Unit
					table.move({ { a, x, z }, { x, b, y }, { z, y, c }, { x, y, z } }, 1, 4, #f + 1, f)
				end
			end
		end
	end
	return f
end
local ronds = sphere()
local function centre(q): (Vector3, Vector3)
	return V(q[1], -HAUT + 0.3 * q[4], q[2]), V(q[3], q[4], q[3])
end
for i, q in BOULES do
	local c, rayon = centre(q)
	for _, t in ronds do
		local s, cols, nors, caches = {}, {}, {}, 0
		for k, w in t do
			local place = c + w * rayon
			local cache = place.Y < -HAUT
			for j, autre in BOULES do
				local c2, r2 = centre(autre)
				cache = cache or (j ~= i and ((place - c2) / r2).Magnitude < 0.9)
			end
			caches += if cache then 1 else 0
			s[k], nors[k] = place, (w / rayon).Unit
			cols[k] = OMBRE:Lerp(BLANC, math.clamp(0.55 + 0.6 * w.Y, 0, 1))
		end
		if caches < 3 then
			face({ sommet(s[1]), sommet(s[2]), sommet(s[3]) }, cols, nors, nors[1] + nors[2] + nors[3])
		end
	end
end

-- deux grains tiennent l'encombrement aux coins de la boîte
for _, coin in { V(X0, -HAUT, -LARGE), V(X1, 0, LARGE) } do
	local vers = V(if coin.X < 0 then 0.03 else -0.03, 0, 0)
	local haut = V(0, if coin.Y < -1 then 0.03 else -0.03, 0)
	local s = { sommet(coin), sommet(coin + vers), sommet(coin + haut) }
	face(s, { BLANC, BLANC, BLANC }, { V(0, 1, 0), V(0, 1, 0), V(0, 1, 0) }, V(0, 0, coin.Z))
end

local avant, faces = p.MeshId:match("%d+"), #em:GetFaces()
poser(publier(em, "Decor 09 chute des iles"), 1)
arch:SetAttribute(NOM .. "__5", avant)
em:Destroy()
return string.format("%s : %d faces (nappe et écume)", NOM, faces)
