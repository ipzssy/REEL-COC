--!nocheck
-- Lot 26 (F485) : traits noirs sur les ailes des gardiens (Auréon, Primordrake et, moins visibles, les autres). À lancer dans
-- Studio, mode Édition. La tranche des plumes est si fine qu'elle occupe moins d'un pixel et demi dans la texture : la cuisson
-- de Blender l'a laissée sur le fond noir de l'image. Le liseré des îlots, mêlé de ce noir, reprend la couleur franche de sa
-- voisine, puis le fond est rempli avec la couleur la plus proche. Enfin chaque tranche reprend la couleur de la face qu'elle
-- touche sur le modèle. L'intérieur des îlots ne change pas, et les vraies faces noires (gardiens 6 et 11) sont gardées.
-- La texture est lue dans la place, corrigée ici et enregistrée comme nouvelle image : aucun fichier du disque n'est envoyé.
-- Rejouable : un gardien déjà traité par cette version (attribut « TextureVersion ») est laissé tel quel ; « TextureAvant » garde
-- l'identifiant de la texture d'origine, toujours relue comme point de départ.
-- ETAPE = "annuler" remet les anciennes textures. SEULEMENT = { 9 } ne traite que ces gardiens.
-- Les fonctions « remplir » et « raccorder » sont essayées hors Studio par tests/textures_gardiens.spec.luau.
local ETAPE = "remplir"
local SEULEMENT = nil
-- 1 : le liseré sombre s'étalait sur les tranches ; 2 : une tranche pouvait prendre la couleur d'un îlot sans rapport
local VERSION = 3

-- DEBUT remplir
-- px : pixels RVBA ; tris : { x1, y1, x2, y2, x3, y3 } en pixels ; respirer : appelée de temps en temps, pour rendre la main à
-- Studio. Rend le nombre de pixels de fond remplis, de faces noires gardées et de pixels de liseré repris.
local function remplir(
	px: buffer,
	w: number,
	h: number,
	tris: { { number } },
	respirer: (() -> ())?
): (number, number, number)
	-- état d'un pixel : 0 fond noir, 1 peint, 2 vraie face noire, 3 peint au bord d'un îlot (l'opacité ne compte pas)
	local etat = buffer.create(w * h)
	for k = 0, w * h - 1 do
		if bit32.band(buffer.readu32(px, k * 4), 0xFFFFFF) ~= 0 then
			buffer.writeu8(etat, k, 1)
		end
	end
	local gardees = 0
	for _, t in tris do
		local x1, y1, x2, y2, x3, y3 = t[1], t[2], t[3], t[4], t[5], t[6]
		local double = (x2 - x1) * (y3 - y1) - (x3 - x1) * (y2 - y1)
		local long = math.sqrt(
			math.max((x2 - x1) ^ 2 + (y2 - y1) ^ 2, (x3 - x2) ^ 2 + (y3 - y2) ^ 2, (x1 - x3) ^ 2 + (y1 - y3) ^ 2)
		)
		if long > 0 and math.abs(double) / long > 1.6 then
			local vus, sombres, liste = 0, 0, {}
			for y = math.max(0, math.floor(math.min(y1, y2, y3))), math.min(h - 1, math.ceil(math.max(y1, y2, y3))) do
				for x = math.max(0, math.floor(math.min(x1, x2, x3))), math.min(w - 1, math.ceil(math.max(x1, x2, x3))) do
					local cx, cy = x + 0.5, y + 0.5
					local a = ((x2 - cx) * (y3 - cy) - (x3 - cx) * (y2 - cy)) / double
					local b = ((x3 - cx) * (y1 - cy) - (x1 - cx) * (y3 - cy)) / double
					if a >= 0 and b >= 0 and a + b <= 1 then
						vus += 1
						if buffer.readu8(etat, y * w + x) ~= 1 then
							sombres += 1
							table.insert(liste, y * w + x)
						end
					end
				end
			end
			if vus > 0 and sombres / vus > 0.8 then -- vraie face noire : gardée, et sa couleur s'étend autour d'elle
				gardees += 1
				for _, k in liste do
					buffer.writeu8(etat, k, 2)
				end
			end
		end
	end
	if respirer then
		respirer()
	end
	-- liseré : un pixel peint qui touche le fond est mêlé de noir (bord adouci). Il prend la couleur la plus claire de son
	-- voisinage, de même teinte ; de préférence celle d'un pixel qui ne touche pas le fond
	local bords = {}
	for k = 0, w * h - 1 do
		if buffer.readu8(etat, k) == 0 then
			local x, y = k % w, k // w
			for v = math.max(0, y - 1), math.min(h - 1, y + 1) do
				for u = math.max(0, x - 1), math.min(w - 1, x + 1) do
					if buffer.readu8(etat, v * w + u) == 1 then
						buffer.writeu8(etat, v * w + u, 3)
						table.insert(bords, v * w + u)
					end
				end
			end
		end
	end
	if respirer then
		respirer()
	end
	local normes = buffer.create(w * h * 4) -- 0 = pas encore calculée
	local function norme(k: number): number
		local n = buffer.readf32(normes, k * 4)
		if n == 0 then
			local r, g, b = buffer.readu8(px, k * 4), buffer.readu8(px, k * 4 + 1), buffer.readu8(px, k * 4 + 2)
			n = math.sqrt(r * r + g * g + b * b)
			buffer.writef32(normes, k * 4, n)
		end
		return n
	end
	local reprises, rang = {}, {}
	for i, k in bords do
		local x, y, n = k % w, k // w, norme(k)
		local r, g, b = buffer.readu8(px, k * 4), buffer.readu8(px, k * 4 + 1), buffer.readu8(px, k * 4 + 2)
		local mieux, note = -1, n * 1.02
		for v = math.max(0, y - 2), math.min(h - 1, y + 2) do
			for q = v * w + math.max(0, x - 2), v * w + math.min(w - 1, x + 2) do
				local e = buffer.readu8(etat, q)
				if e == 1 or e == 3 then
					local n2 = norme(q)
					local valeur = if e == 1 then n2 else n2 * 0.8
					if valeur > note then
						local o = q * 4
						local commun = r * buffer.readu8(px, o)
							+ g * buffer.readu8(px, o + 1)
							+ b * buffer.readu8(px, o + 2)
						if commun > 0.985 * n * n2 then
							mieux, note = q, valeur
						end
					end
				end
			end
		end
		if mieux >= 0 then
			table.insert(rang, k)
			table.insert(reprises, buffer.readu32(px, mieux * 4))
		end
		if respirer and i % 40000 == 0 then
			respirer()
		end
	end
	for i, k in rang do
		buffer.writeu32(px, k * 4, reprises[i])
	end
	-- propagation de proche en proche depuis tous les pixels peints
	local file, n = table.create(w * h), 0
	for k = 0, w * h - 1 do
		if buffer.readu8(etat, k) ~= 0 then
			n += 1
			file[n] = k
		end
	end
	local peints, i = n, 0
	while i < n do
		i += 1
		local k = file[i]
		local x, y, c = k % w, k // w, buffer.readu32(px, k * 4)
		for sens = 1, 4 do
			local u = if sens == 1 then x - 1 elseif sens == 2 then x + 1 else x
			local v = if sens == 3 then y - 1 elseif sens == 4 then y + 1 else y
			if u >= 0 and u < w and v >= 0 and v < h then
				local q = v * w + u
				if buffer.readu8(etat, q) == 0 then
					buffer.writeu8(etat, q, 1)
					buffer.writeu32(px, q * 4, c)
					n += 1
					file[n] = q
				end
			end
		end
	end
	return n - peints, gardees, #rang
end
-- FIN remplir

-- DEBUT raccorder
-- Deux îlots côte à côte dans l'image n'ont rien à voir sur le modèle : la couleur d'une tranche vient donc de la face qu'elle
-- touche, au même endroit de l'arête commune. avant : pixels d'origine ; sommets : { a, b, c } par face, un même numéro pour un
-- même point. Rend le nombre de tranches raccordées et de tranches sans voisine peinte (elles suivent la tranche d'à côté).
local function raccorder(
	px: buffer,
	avant: buffer,
	w: number,
	h: number,
	tris: { { number } },
	sommets: { { number } }
): (number, number)
	local function fond(x: number, y: number): boolean
		return bit32.band(buffer.readu32(avant, (y * w + x) * 4), 0xFFFFFF) == 0
	end
	local function pixel(x: number, y: number): (number, number)
		return math.clamp(math.floor(x), 0, w - 1), math.clamp(math.floor(y), 0, h - 1)
	end
	local function cle(a: number, b: number): number
		return math.min(a, b) * 1048576 + math.max(a, b)
	end
	-- tranches : faces plus fines qu'un pixel et demi, posées sur le fond ; aretes : faces qui touchent chacun de leurs côtés
	local tranches, liste, aretes = {}, {}, {}
	for i, t in tris do
		local double = math.abs((t[3] - t[1]) * (t[6] - t[2]) - (t[5] - t[1]) * (t[4] - t[2]))
		local long = math.sqrt(
			math.max(
				(t[3] - t[1]) ^ 2 + (t[4] - t[2]) ^ 2,
				(t[5] - t[3]) ^ 2 + (t[6] - t[4]) ^ 2,
				(t[1] - t[5]) ^ 2 + (t[2] - t[6]) ^ 2
			)
		)
		if double <= 1.6 * long then
			local cx, cy = (t[1] + t[3] + t[5]) / 3, (t[2] + t[4] + t[6]) / 3
			local sombres = if fond(pixel(cx, cy)) then 1 else 0
			for k = 1, 5, 2 do
				if fond(pixel(0.4 * t[k] + 0.6 * cx, 0.4 * t[k + 1] + 0.6 * cy)) then
					sombres += 1
				end
			end
			if sombres >= 2 then
				tranches[i] = true
				table.insert(liste, i)
				local s = sommets[i]
				for k = 1, 3 do
					aretes[cle(s[k], s[k % 3 + 1])] = {}
				end
			end
		end
	end
	for i, s in sommets do
		for k = 1, 3 do
			local l = aretes[cle(s[k], s[k % 3 + 1])]
			if l and s[k] ~= s[k % 3 + 1] then
				table.insert(l, i)
			end
		end
	end
	-- la tranche i prend la couleur de la face j le long de leur arête commune (côté k de i, sommets ia et ib de j)
	local function peindre(i: number, k: number, j: number, ia: number, ib: number)
		local t, u = tris[i], tris[j]
		local k2 = k % 3 + 1
		local ax, ay, ux, uy = t[k * 2 - 1], t[k * 2], t[k2 * 2 - 1] - t[k * 2 - 1], t[k2 * 2] - t[k * 2]
		local n = ux * ux + uy * uy
		local gx, gy = (u[1] + u[3] + u[5]) / 3, (u[2] + u[4] + u[6]) / 3
		for y = math.max(0, math.floor(math.min(t[2], t[4], t[6])) - 1), math.min(h - 1, math.ceil(math.max(t[2], t[4], t[6]))) do
			for x = math.max(0, math.floor(math.min(t[1], t[3], t[5])) - 1), math.min(w - 1, math.ceil(math.max(t[1], t[3], t[5]))) do
				local cx, cy, pres = x + 0.5, y + 0.5, false
				for c = 1, 3 do -- à moins d'un pixel de l'un des trois côtés
					local c2 = c % 3 + 1
					local px1, py1 = t[c * 2 - 1], t[c * 2]
					local vx, vy = t[c2 * 2 - 1] - px1, t[c2 * 2] - py1
					local l = vx * vx + vy * vy
					local f = if l > 1e-9 then math.clamp(((cx - px1) * vx + (cy - py1) * vy) / l, 0, 1) else 0
					pres = pres or (px1 + vx * f - cx) ^ 2 + (py1 + vy * f - cy) ^ 2 <= 1
				end
				if pres and fond(x, y) then
					local f = if n > 1e-9 then math.clamp(((cx - ax) * ux + (cy - ay) * uy) / n, 0, 1) else 0.5
					local qx = u[ia * 2 - 1] + (u[ib * 2 - 1] - u[ia * 2 - 1]) * f
					local qy = u[ia * 2] + (u[ib * 2] - u[ia * 2]) * f
					local d = math.sqrt((gx - qx) ^ 2 + (gy - qy) ^ 2)
					local r = if d > 1.5 then 1.5 / d else 1 -- un pixel et demi vers l'intérieur de la face
					local vx, vy = pixel(qx + (gx - qx) * r, qy + (gy - qy) * r)
					buffer.writeu32(px, (y * w + x) * 4, buffer.readu32(px, (vy * w + vx) * 4))
				end
			end
		end
	end
	-- de proche en proche : une tranche raccordée sert de voisine à la suivante
	local reste = liste
	for _ = 1, 20 do
		local poses, suite = {}, {}
		for _, i in reste do
			local s, choix, note = sommets[i], nil, -1
			for k = 1, 3 do
				local a, b = s[k], s[k % 3 + 1]
				for _, j in aretes[cle(a, b)] do
					if j ~= i and not tranches[j] then
						local u = tris[j]
						local ia = table.find(sommets[j], a) :: number
						local ib = table.find(sommets[j], b) :: number
						local l = (u[ib * 2 - 1] - u[ia * 2 - 1]) ^ 2 + (u[ib * 2] - u[ia * 2]) ^ 2
						if l > note then
							choix, note = { i, k, j, ia, ib }, l
						end
					end
				end
			end
			table.insert(if choix then poses else suite, choix or i)
		end
		for _, c in poses do
			peindre(c[1], c[2], c[3], c[4], c[5])
		end
		for _, c in poses do
			tranches[c[1]] = nil
		end
		reste = suite
		if #poses == 0 then
			break
		end
	end
	-- petite pièce sans aucune face peinte (une dent d'Auréon) : couleur de la tranche raccordée la plus proche dans le modèle
	for _, i in reste do
		local proche: number?
		for _, j in liste do
			if not tranches[j] and (not proche or math.abs(j - i) < math.abs(proche - i)) then
				proche = j
			end
		end
		if proche then
			peindre(i, 1, proche, 1, 1)
		end
	end
	return #liste - #reste, #reste
end
-- FIN raccorder

local AssetService = game:GetService("AssetService")
local gardiens = game:GetService("ReplicatedStorage").Assets.Gardiens
local etat = { faites = {}, erreurs = {} }
_G.TEXTURES26 = etat -- à relire si l'appel expire avant la fin

local function pieces(m: Model): ({ MeshPart }, string)
	local l, id = {}, m.PrimaryPart.TextureID
	for _, p in m:GetDescendants() do
		if p:IsA("MeshPart") and p.TextureID == id and id ~= "" then
			table.insert(l, p)
		end
	end
	return l, id
end

-- une image neuve peut attendre le contrôle de Roblox : elle n'est posée qu'une fois relue, à l'identique
local function relue(id: string, px: buffer): boolean
	for _ = 1, 12 do
		local ok, img = pcall(function()
			return AssetService:CreateEditableImageAsync(Content.fromUri(id))
		end)
		if ok and img then
			local lu, differents = img:ReadPixelsBuffer(Vector2.zero, img.Size), 0
			img:Destroy()
			if buffer.len(lu) ~= buffer.len(px) then
				return false
			end
			for k = 0, buffer.len(px) - 4, 4 do
				if bit32.band(bit32.bxor(buffer.readu32(lu, k), buffer.readu32(px, k)), 0xFFFFFF) ~= 0 then
					differents += 1
				end
			end
			return differents < buffer.len(px) / 4000 -- moins d'un pixel sur mille
		end
		task.wait(5)
	end
	return false
end

local function traiter(m: Model): string?
	local l, id = pieces(m)
	local avant = m:GetAttribute("TextureAvant")
	if ETAPE == "annuler" then
		if not avant then
			return nil
		end
		for _, p in l do
			p.TextureID = avant
		end
		m:SetAttribute("TextureAvant", nil)
		m:SetAttribute("TextureVersion", nil)
		return m.Name .. " : ancienne texture remise"
	elseif m:GetAttribute("TextureVersion") == VERSION then
		return nil
	end
	assert(id ~= "" and #l > 0, "pas de texture")
	local origine = avant or id
	local img = AssetService:CreateEditableImageAsync(Content.fromUri(origine))
	local w, h = img.Size.X, img.Size.Y
	local px = img:ReadPixelsBuffer(Vector2.zero, img.Size)
	local avantPx = buffer.create(buffer.len(px))
	buffer.copy(avantPx, 0, px)
	local uvs, sommets, numero = {}, {}, 0
	for _, p in l do
		local em = AssetService:CreateEditableMeshAsync(p.MeshContent)
		local vues, points, faces = {}, {}, em:GetFaces()
		for _, f in faces do -- un même numéro pour les sommets posés au même endroit
			local s = {}
			for _, v in em:GetFaceVertices(f) do
				local q = em:GetPosition(v) * 2000
				q = Vector3.new(math.round(q.X), math.round(q.Y), math.round(q.Z))
				if not points[q] then
					numero += 1
					points[q] = numero
				end
				table.insert(s, points[q])
			end
			table.insert(sommets, s)
		end
		for _, ids in em:BatchGetFaceAttributes(Enum.MeshAttribute.UV, faces) do
			local t = {}
			for _, u in ids do
				vues[u] = vues[u] or em:GetUV(u)
				table.insert(t, vues[u].X)
				table.insert(t, vues[u].Y)
			end
			table.insert(uvs, t)
		end
		em:Destroy()
	end
	-- sens vertical de la texture : celui où le milieu des faces tombe sur des pixels peints
	local function lecture(retourne: boolean): ({ { number } }, number)
		local tris, peints = {}, 0
		for i, t in uvs do
			local q = {}
			for k = 1, 5, 2 do
				q[k], q[k + 1] = t[k] * w, (if retourne then 1 - t[k + 1] else t[k + 1]) * h
			end
			tris[i] = q
			local x = math.clamp(math.floor((q[1] + q[3] + q[5]) / 3), 0, w - 1)
			local y = math.clamp(math.floor((q[2] + q[4] + q[6]) / 3), 0, h - 1)
			if bit32.band(buffer.readu32(px, (y * w + x) * 4), 0xFFFFFF) ~= 0 then
				peints += 1
			end
		end
		return tris, peints / #uvs
	end
	local tris, part = lecture(false)
	local tris2, part2 = lecture(true)
	if part2 > part then
		tris, part = tris2, part2
	end
	assert(part > 0.9, string.format("texture illisible : %d %% des faces sur un pixel peint", part * 100))
	local n, gardees, repris = remplir(px, w, h, tris, task.wait)
	task.wait()
	local raccords, seules = raccorder(px, avantPx, w, h, tris, sommets)
	img:WritePixelsBuffer(Vector2.zero, img.Size, px)
	local r = AssetService:CreatePlatformContentAsync(
		img,
		Enum.AssetType.Image,
		{ Name = m.Name .. " Couleur bords remplis" }
	)
	local neuf = "rbxassetid://" .. (tostring(r.Uri):match("%d+") :: string)
	img:Destroy()
	assert(relue(neuf, px), "nouvelle image " .. neuf .. " illisible ou différente : rien n'est posé")
	for _, p in l do
		p.TextureID = neuf
	end
	m:SetAttribute("TextureAvant", origine)
	m:SetAttribute("TextureVersion", VERSION)
	return string.format(
		"%s : %s → %s (%dx%d, %d pièces, %.1f %% des faces lues, %d pixels remplis, %d faces noires gardées, %d pixels de bord repris, %d tranches raccordées, %d sans voisine)",
		m.Name,
		origine:match("%d+"),
		neuf:match("%d+"),
		w,
		h,
		#l,
		part * 100,
		n,
		gardees,
		repris,
		raccords,
		seules
	)
end

for i = 1, 12 do
	local m = gardiens:FindFirstChild("Gardien" .. i)
	if m and (not SEULEMENT or table.find(SEULEMENT, i)) then
		local ok, r = pcall(traiter, m)
		table.insert(if ok then etat.faites else etat.erreurs, if ok then r else m.Name .. " : " .. tostring(r))
	end
end
return string.format(
	"%d faites, %d erreurs\n%s\n%s",
	#etat.faites,
	#etat.erreurs,
	table.concat(etat.faites, "\n"),
	table.concat(etat.erreurs, "\n")
)
