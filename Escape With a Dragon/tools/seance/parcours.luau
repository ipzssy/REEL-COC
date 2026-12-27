-- Parcours de contrôle du Lot 24 en vraie 3D (troisième séance). À ranger dans ServerStorage.EssaisMCP.Parcours, jamais dans
-- src/ : il ne part pas dans le jeu. S'ajoute à la régie, après elle. Mode d'emploi : tools/seance/LISEZ_MOI.md
return function(_G)
	local RS, P = game.ReplicatedStorage, game.Players.LocalPlayer
	local REM = RS:WaitForChild("Remotes", 10)
	local V = Vector3.new
	local INC = V(-114.6, 5, -115.5)
	local L = {}
	_G.P = L
	local function cycle()
		return workspace:GetServerTimeNow() % 360
	end
	local function noter(nom)
		_G.N += 1
		_G.NUM(_G.N)
		_G.DIRE(_G.N .. " " .. nom)
	end

	-- quatre vues par biome (large, gardien, premier nid, porte), puis ce que chacun a de particulier
	local plus = {
		{
			{ "bassin", V(78, 14, -262), V(116, 3, -255) },
			{ "cascade", V(-70, 34, -300), V(-108, 33, -318) },
			{ "pont", V(72, 13, -285), V(118, 4, -262) },
			{ "butte", V(72, 20, -300), V(140, 10, -205) },
			{ "dos du repaire", V(66, 26, -470), V(112, 24, -405) },
		},
		{
			{ "cascade", V(-45, 45, -585), V(-107, 58, -608) },
			{ "repaire", V(8, 12, -607), V(80, 9, -607) },
			{ "pied de paroi", V(70, 12, -690), V(104, 3, -722) },
		},
		{
			{ "paroi 2-3", V(78, 10, -738), V(112, 6, -718) },
			{ "oasis", V(-34, 10, -760), V(-70, 1, -755) },
			{ "repaire", V(40, 20, -900), V(112, 24, -925) },
			{ "fissures", V(-12.3, 13, -924.5), V(-12.3, 0, -931.5) },
		},
		{
			{ "étang", V(84, 30, -1035), V(130, 1, -1035) },
			{ "étang de près", V(88, 14, -1050), V(130, 2, -1035) },
			{ "sanctuaire", V(62, 14, -1035), V(125, 9, -1035) },
			{ "roseaux", V(-22, 13, -1048), V(-62, 1, -1074) },
			{ "nid perché", V(20, 40, -990), V(74, 26, -1014) },
		},
		{
			{ "aurore", V(-30, 9, -1290), V(90, 150, -1400) },
			{ "repaire", V(60, 12, -1445), V(112, 22, -1445) },
			{ "falaise et glaçons", V(0, 24, -1440), V(-130, 70, -1400) },
			{ "fissures", V(20.1, 13, -1460.4), V(20.1, 0, -1467.4) },
		},
		{
			{ "douve", V(62, 16, -1540), V(120, 6, -1555) },
			{ "volcan", V(0, 30, -1600), V(-170, 70, -1675) },
			{ "nid 2", V(40, 12, -1615), V(62, 1, -1630) },
			{ "fissures", V(2.6, 13, -1535.6), V(2.6, 0, -1542.6) },
		},
		{
			{ "gardien de l'autre côté", V(34, 15, -1936), V(61, 10, -1907) },
			{ "nid perché", V(56, 41, -1782), V(74, 33, -1794) },
			{ "bobine", V(56, 41, -1782), V(74, 45, -1794) },
			{ "piton vu du sol", V(14, 24, -1838), V(74, 18, -1794) },
			{ "nuages d'orage", V(0, 12, -1800), V(-150, 190, -1860) },
		},
		{
			{ "arcs", V(30, 12, -2004), V(104, 26, -2050) },
			{ "pied des arcs", V(62, 15, -2010), V(103, 26, -2050) },
			{ "géode", V(-48, 10, -2060), V(-70, 5, -2052) },
			{ "dessous de l'arche", V(20, 75, -2080), V(45, 125, -2100) },
			{ "repaire", V(8, 12, -2167), V(80, 9, -2167) },
		},
		{
			{ "palais", V(30, 30, -2380), V(125, 30, -2338) },
			{ "chute du palais", V(70, 9, -2410), V(100, 12, -2391) },
			{ "temple rond", V(-10, 40, -2330), V(72, 6, -2400) },
			{ "île volante", V(20, 22, -2330), V(-150, 50, -2440) },
			{ "chute de l'île", V(-96, 78, -2352), V(-164, 64, -2415) },
		},
		{
			{ "étang", V(88, 14, -2610), V(130, 2, -2595) },
			{ "sanctuaire", V(62, 14, -2595), V(125, 9, -2595) },
			{ "nid perché", V(56, 41, -2562), V(74, 33, -2574) },
		},
		{
			{ "gardien de l'autre côté", V(34, 15, -2976), V(61, 10, -2947) },
		},
		{
			{ "temple rond", V(-10, 40, -3110), V(72, 6, -3180) },
			{ "fond et nuages", V(0, 30, -3180), V(-120, 55, -3330) },
			{ "chute de l'île", V(-50, 72, -3240), V(-140, 62, -3325) },
			{ "fin du monde", V(0, 8, -3280), V(0, 10, -3340) },
			{ "fin du monde de haut", V(-30, 40, -3200), V(10, 8, -3330) },
		},
	}
	L.biomes = {}
	for i, l in plus do
		local zc = -200 - (i - 0.5) * 260
		local function vue(nom, cam, vers, duree, charge)
			table.insert(L.biomes, { `b{i} {nom}`, cam, vers, duree, charge })
		end
		vue("large", V(-20, 26, zc + 124), V(5, 8, zc), 1.2, 1.6)
		vue("gardien", V(26, 13, zc + 14), V(61, 9, zc - 17))
		if i == 8 or i == 11 then
			vue("nid 1", V(-28, 9, zc + 88), V(-62, 3, zc + 70))
		else
			vue("nid 1", V(if i == 1 then -43 else -46, 10, zc + 79), V(-62, 4, zc + 70))
		end
		if i > 1 then
			vue("porte", V(-14, 12, zc + 174), V(0, 30, zc + 130))
		end
		for _, v in l do
			vue(v[1], v[2], v[3])
		end
	end
	L.base = {
		{ "base entrée", V(-50, 9, -95), V(-88, 8, -95), nil, 2 },
		{ "base lanternes d'entrée", V(-78, 5, -99), V(-90, 3, -90) },
		{ "base parvis rond", V(-44, 22, -78), V(-66, 0, -95) },
		{ "base cour", V(-88, 24, -95), V(-125, 0, -95) },
		{ "base fond de cour", V(-92, 16, -95), V(-150, 6, -95) },
		{ "base panneaux vus de la cour", V(-122, 9, -95), V(-86, 7, -95) },
		{ "base incubateurs", V(-97, 7, -97), V(-114.6, 3.5, -122) },
		{ "base autel de fusion", V(-99.6, 6, -109), V(-99.6, 3, -121) },
		{ "base collecteur de près", V(-106.5, 4, -97), V(-110.1, 2, -99.5) },
		{ "base collecteur vu de haut", V(-112.6, 12, -102), V(-112.6, 0, -95) },
		{ "base compteur", V(-101, 6, -95), V(-112.6, 3, -95) },
		{ "base tapis de vente", V(-104, 7, -73), V(-112.6, 0.1, -81.8) },
		{ "base abreuvoir", V(-106.5, 3.6, -105), V(-110.5, 0.9, -108.2) },
		{ "base paniers", V(-119, 6, -90), V(-108, 2, -108) },
		{ "base bannière de tour", V(-112, 9, -108), V(-87.6, 8, -126) },
		{ "base statue de la piste", V(-123, 5, -98.6), V(-127.7, 3.4, -102.6) },
		{ "base piste vue de haut", V(-118, 13, -95), V(-127.6, 1, -95) },
		{ "base socles du Roll", V(-110.6, 6.5, -83), V(-110.6, 2.5, -67.8) },
		{ "base levier du Roll", V(-119, 6, -84), V(-125.3, 3, -73) },
		{ "base habitats fermés", V(-112, 16, -95), V(-140, 1, -90) },
		{ "base toits", V(-60, 55, -60), V(-115, 0, -95) },
		{ "base côté ouest", V(-235, 60, -45), V(-150, 0, -68) },
	}
	L.village = {
		{ "village statue centrale", V(14, 13, -30), V(0, 9, -45), nil, 0.8 },
		{ "village arche fleurie", V(-52, 12, -82), V(-38, 15, -70) },
		{ "village trophées", V(-20.5, 7, -29), V(-26.1, 4.6, -36.5) },
		{ "village dos des classements", V(-60, 14, -20), V(-26, 10, -40) },
		{ "village lanterne", V(34, 9, -14), V(41.6, 8.5, -21) },
		{ "village fleurs", V(16.5, 4, -2), V(20.7, 1.1, -6.5) },
		{ "village grand cristal", V(10, 32, -33), V(0, 29.2, -45) },
		{ "village depuis le nord", V(0, 40, -140), V(0, 4, -60) },
		{ "village place", V(-30, 10, -78), V(10, 8, -40) },
		{ "village depuis l'arène", V(0, 14, 40), V(0, 12, -60) },
		{ "village avenue", V(0, 34, 62), V(0, 0, 0) },
	}
	L.colisee = {
		{ "colisée entrée", V(0, 14, 10), V(0, 14, 80), nil, 0.8 },
		{ "colisée nom", V(0, 20, 48), V(0, 25, 74) },
		{ "colisée stèle", V(-9, 9, 46), V(-12, 9, 62) },
		{ "colisée pupitre", V(-7, 7, 56), V(0.5, 4.5, 67) },
		{ "colisée tour et stèle", V(-14, 12, 38), V(-24, 13, 74) },
		{ "colisée façade", V(0, 14, 84), V(0, 18, 140) },
		{ "colisée façade de biais", V(-40, 20, 92), V(6, 16, 130) },
		{ "colisée ensemble", V(0, 40, 80), V(0, 14, 190) },
		{ "colisée toits et fanions", V(-20, 62, 96), V(-48, 56, 132) },
		{ "colisée gradins", V(0, 75, 70), V(0, 18, 130) },
		{ "colisée trône et tenture", V(0, 14, 178), V(0, 12, 232) },
		{ "colisée arcades", V(-86, 12, 130), V(-52, 8, 150) },
		{ "colisée frise de près", V(-74, 24, 140), V(-56, 22, 156) },
		{ "colisée bannières", V(62, 26, 266), V(46.4, 18, 226.4) },
		{ "colisée herses", V(94, 9, 186), V(68, 8, 185) },
		{ "colisée bord de piste", V(20, 12, 146), V(44, 0, 172) },
	}
	L.nuit = {
		{ "nuit barrière", V(0, 12, -128), V(0, 18, -200), nil, 0.6 },
		{ "nuit entrée de base", V(-50, 9, -95), V(-88, 8, -95) },
		{ "nuit lanternes d'entrée", V(-78, 5, -99), V(-90, 3, -90) },
		{ "nuit cour", V(-70, 9, -95), V(-120, 6, -95) },
		{ "nuit cour de haut", V(-88, 24, -95), V(-125, 0, -95) },
		{ "nuit incubateurs", V(-97, 7, -97), V(-114.6, 3.5, -122) },
		{ "nuit incubateur de près", V(-114.6, 6, -109), V(-114.6, 3, -122.2) },
		{ "nuit collecteur", V(-104, 5.5, -101), V(-112.6, 2, -95) },
		{ "nuit socles et levier", V(-119, 6, -84), V(-125.3, 3, -73) },
		{ "nuit habitats et orbes", V(-97, 8, -92), V(-120, 5, -100) },
		{ "nuit base à trois Rebirths", V(74, 6, -95), V(90, 0, -95) },
		{ "nuit base à neuf Rebirths", V(44, 12, 5), V(90, 9, 5) },
		{ "nuit village", V(0, 14, 40), V(0, 12, -60) },
		{ "nuit statue centrale", V(14, 13, -30), V(0, 9, -45) },
		{ "nuit lanterne", V(34, 9, -14), V(41.6, 8.5, -21) },
		{ "nuit place", V(-30, 10, -78), V(10, 8, -40) },
		{ "nuit village depuis le nord", V(0, 40, -140), V(0, 4, -60) },
		{ "nuit colisée entrée", V(0, 14, 10), V(0, 14, 80) },
		{ "nuit colisée ensemble", V(0, 40, 80), V(0, 14, 190) },
		{ "nuit quatre bases du ciel", V(0, 150, 150), V(0, 0, -60) },
		{ "nuit b1 nid 1", V(-40, 12, -246), V(-62, 4, -260) },
		{ "nuit b10 large", V(-20, 26, -2546), V(5, 8, -2670), 1.2, 1.8 },
	}
	L.pleines = {
		{ "pleine incubateurs", V(-97, 7, -97), V(-114.6, 3.5, -122), nil, 2 },
		{ "pleine cour", V(-88, 24, -95), V(-125, 0, -95) },
		{ "pleine collecteur et orbes", V(-104, 5.5, -101), V(-112.6, 2, -95) },
		{ "pleine orbes de près", V(-109, 4.6, -99), V(-112.8, 1.6, -95) },
		{ "pleine habitats et orbes", V(-97, 8, -92), V(-120, 5, -100) },
		{ "pleine dragons à gauche", V(-126, 8, -101), V(-137, 4, -110) },
		{ "pleine dragons à droite", V(-126, 8, -89), V(-137, 4, -80) },
		{ "pleine lézards au bassin", V(-104, 4, -90), V(-112, 1, -97) },
		{ "base 2, 3 Rebirths, seuil", V(74, 6, -95), V(90, 0, -95), nil, 0.8 },
		{ "base 2, 3 Rebirths, cour", V(88, 24, -95), V(125, 0, -95) },
		{ "base 3, 6 Rebirths, levier", V(-118, 7, 13), V(-126, 1.5, 24), nil, 0.8 },
		{ "base 3, 6 Rebirths, cour", V(-88, 24, 5), V(-125, 0, 5) },
		{ "base 3, 6 Rebirths, rempart", V(-62, 16, -34), V(-92, 5, -6) },
		{ "base 4, 9 Rebirths, entrée", V(44, 12, 5), V(90, 9, 5), nil, 0.8 },
		{ "base 4, 9 Rebirths, cour", V(88, 24, 5), V(125, 0, 5) },
		{ "base 4, 9 Rebirths, haut", V(60, 55, 40), V(115, 0, 5) },
		{ "base 4, 9 Rebirths, rempart", V(62, 16, 44), V(92, 5, 16) },
		{ "quatre bases du ciel", V(0, 150, 150), V(0, 0, -60) },
	}
	L.roll = {
		{ "roll cinq lézards", V(-110.6, 6.5, -83), V(-110.6, 2.5, -67.8), 1.3 },
		{ "roll socle et lézard de près", V(-116, 5, -74), V(-118.6, 3, -67.8), 1.3 },
		{ "panneau Production", V(-99, 6.5, -115), V(-87.3, 5.6, -115), 1.3 },
		{ "panneau Progression", V(-99, 6.5, -75), V(-87.3, 5.6, -75), 1.3 },
	}

	-- remet à plus tard ce que la nuit empêche de voir
	_G.RESTE = {}
	local tour = _G.TOUR
	_G.TOURNEE = function(liste, duree, deJour)
		for i, v in liste do
			if deJour and (cycle() > 295 or cycle() < 5) then
				table.move(liste, i, #liste, #_G.RESTE + 1, _G.RESTE)
				_G.DIRE(`nuit : {#liste - i + 1} vues remises à plus tard`)
				return
			end
			tour({ v }, duree)
		end
	end
	local function calme()
		_G.ARRET()
		P:Move(Vector3.zero, false)
	end

	-- premier jour, après ACTE1
	_G.JOUR1 = function()
		calme()
		_G.DIRE(tostring(_G.PREPARER()))
		_G.FOND()
		_G.CACHER(true)
		_G.DERRIERE_CAMERA = true
		_G.TOURNEE(L.biomes, nil, true)
		_G.TOURNEE(L.base, nil, true)
		task.spawn(function()
			_G.DIRE("base remplie : " .. tostring(_G.HS("fillBase")))
			_G.DIRE("autres : " .. tostring(_G.HS("fillOthers")))
		end)
		_G.TOURNEE(L.village, nil, true)
		_G.TOURNEE(L.colisee, nil, true)
		_G.ALLER(INC, V(-114.6, 5, -122))
		task.wait(0.8)
		_G.DIRE("œufs posés " .. _G.OEUFS({ "OeufVolcan", "OeufForet", "OeufDesert" }))
		_G.CACHER(false)
		_G.CAM()
		_G.DIRE("JOUR 1 FINI")
	end
	_G.NUIT = function()
		while cycle() < 302 do
			task.wait(0.1)
		end
		_G.CACHER(true)
		_G.DERRIERE_CAMERA = true
		_G.TOURNEE(L.nuit, 1.1)
		_G.CACHER(false)
		_G.CAM()
		noter("éclosion de nuit")
		_G.ECLORE()
		_G.SCENEVUE("Eclosion")
		_G.DIRE("NUIT FINIE")
	end
	-- deuxième jour : bases pleines, tornades, galerie
	_G.JOUR2 = function()
		while cycle() < 6.5 or cycle() > 290 do
			task.wait(0.1)
		end
		calme()
		_G.CACHER(true)
		_G.DERRIERE_CAMERA = true
		local reste = _G.RESTE
		_G.RESTE = {}
		_G.TOURNEE(reste)
		_G.TOURNEE(L.pleines)
		_G.TORNADES()
		_G.CACHER(false)
		_G.CAM()
		_G.DIRE("JOUR 2 FINI")
	end
	_G.TORNADES = function()
		for _, t in { { 2, 5, 7 }, { 8, 9, 11 } } do
			for b, stade in t do
				_G.HS("rebirths", b + 1, stade)
			end
			task.wait(1.2)
			_G.TOUR({
				{ "tornade stade " .. t[1], V(100, 16, -86), V(171, 40, -95), 1.3, 1.4 },
				{ "tornade stade " .. t[2], V(-100, 16, -4), V(-171, 40, 5), 1.3, 1.4 },
				{ "tornade stade " .. t[3], V(100, 16, 14), V(171, 40, 5), 1.3, 1.4 },
			})
		end
		for b, n in { 3, 6, 9 } do
			_G.HS("rebirths", b + 1, n)
		end
	end

	-- toutes les créatures du catalogue devant un fond neutre, chacune sous la couleur que le catalogue lui donne
	_G.GALERIE = function(prete, mutesSeuls)
		local Catalog = require(RS.Shared.Catalog)
		local MF = require(RS.Shared.Util.ModelFactory)
		local HAUT, Z = 420, -45
		local d = workspace:FindFirstChild("GalerieEssai")
		if d then
			d:Destroy()
		end
		d = Instance.new("Folder")
		d.Name = "GalerieEssai"
		d.Parent = workspace
		local pages = {}
		local function page(nom, liste, cols, large, haut)
			local n = #pages + 1
			local c = V((n - 4) * 150, HAUT, Z)
			local lignes = math.ceil(#liste / cols)
			local f = Instance.new("Folder")
			f.Name = nom
			local fond = Instance.new("Part")
			fond.Anchored, fond.CanCollide, fond.CastShadow = true, false, false
			fond.Size, fond.Color = V(cols * large + 14, lignes * haut + 10, 1), Color3.fromRGB(104, 118, 108)
			fond.Material, fond.Position, fond.Parent = Enum.Material.SmoothPlastic, c + V(0, 0, -9), f
			for i, x in liste do
				local col, lig = (i - 1) % cols, (i - 1) // cols
				local at = c + V((col - (cols - 1) / 2) * large, ((lignes - 1) / 2 - lig) * haut - 1, 0)
				local m = x.faire()
				local t = m:GetExtentsSize()
				m:ScaleTo(m:GetScale() * math.min((large - 1.2) / math.max(t.X, t.Z * 0.8), (haut - 2.6) / t.Y))
				for _, o in m:GetDescendants() do
					if o:IsA("BasePart") then
						o.Anchored, o.CanCollide, o.CanQuery = true, false, false
					end
				end
				m:PivotTo(CFrame.new(at) * CFrame.Angles(0, math.rad(215), 0))
				local cf = m:GetBoundingBox()
				m:PivotTo(m:GetPivot() + (at - cf.Position))
				m.Parent = f
				local a = Instance.new("Part")
				a.Anchored, a.CanCollide, a.Transparency, a.Size = true, false, 1, V(1, 1, 1)
				a.Position, a.Parent = at + V(0, haut / 2 - 0.2, 1), f
				local b = Instance.new("BillboardGui")
				b.Size, b.AlwaysOnTop, b.LightInfluence, b.Adornee = UDim2.fromScale(large * 0.86, 1.1), true, 0, a
				local e = Instance.new("TextLabel")
				e.Size, e.BorderSizePixel, e.TextScaled = UDim2.fromScale(1, 1), 0, true
				e.Text, e.Font = x.nom, Enum.Font.BuilderSansBold
				e.BackgroundColor3 = x.couleur
				local _, _, clair = x.couleur:ToHSV()
				e.TextColor3 = if clair > 0.6 then Color3.new() else Color3.new(1, 1, 1)
				e.Parent, b.Parent = b, a
				if i % 6 == 0 then
					task.wait()
				end
			end
			f.Parent = d
			table.insert(pages, { nom = nom, c = c, l = cols * large + 6, h = lignes * haut + 4 })
		end
		local dragons, lezards, mutes = {}, {}, {}
		for _, sp in Catalog.DragonList do
			table.insert(dragons, {
				nom = sp.id,
				couleur = Color3.fromHex(sp.neonColor),
				faire = function()
					return MF.dragon(sp)
				end,
			})
		end
		for _, sp in Catalog.LizardList do
			table.insert(lezards, {
				nom = sp.id,
				couleur = Color3.fromHex(sp.neonColor),
				faire = function()
					return MF.lizard(sp, Catalog.rarityColor(sp.rarity))
				end,
			})
		end
		for _, id in { "Voltrave", "ArcTonnerre", "Brindeflamme" } do
			for _, m in Catalog.MutationList do
				table.insert(mutes, {
					nom = m.id,
					couleur = Color3.fromHex(m.color or "ffffff"),
					faire = function()
						return MF.dragon(Catalog.Dragons[id] or Catalog.DragonList[1], m.id)
					end,
				})
			end
		end
		if not mutesSeuls then
			for i = 1, #dragons, 24 do
				page("dragons " .. i, table.move(dragons, i, math.min(i + 23, #dragons), 1, {}), 8, 12, 11)
			end
			for i = 1, #lezards, 30 do
				page("lézards " .. i, table.move(lezards, i, math.min(i + 29, #lezards), 1, {}), 10, 9.6, 11)
			end
		end
		page("mutations", mutes, 8, 12, 11)
		_G.DIRE(`galerie prête : {#dragons} dragons, {#lezards} lézards, {#mutes} mutés, {#pages} pages`)
		if prete then
			return pages
		end
		_G.CACHER(true)
		_G.DERRIERE_CAMERA = nil
		local champ = workspace.CurrentCamera.FieldOfView
		game:GetService("RunService"):BindToRenderStep("GalerieChamp", Enum.RenderPriority.Last.Value + 1, function()
			workspace.CurrentCamera.FieldOfView = 30
		end)
		for _, p in pages do
			local r = 1914 / 801
			local dist = math.max(p.h, p.l / r) / 2 / math.tan(math.rad(15))
			_G.TOUR({ { "galerie " .. p.nom, p.c + V(0, 0, dist + 4), p.c, 1.4, 0.5 } })
		end
		game:GetService("RunService"):UnbindFromRenderStep("GalerieChamp")
		workspace.CurrentCamera.FieldOfView = champ
		d:Destroy()
		_G.CACHER(false)
		_G.CAM()
		_G.DIRE("GALERIE FINIE")
		return pages
	end

	-- duel d'entraînement : jamais de duel classé
	_G.DUEL = function(mesure)
		local phase
		local lien = REM.ArenaEvent.OnClientEvent:Connect(function(n)
			phase = n
		end)
		local function attendre(n, s)
			local t = os.clock()
			repeat
				task.wait(0.05)
			until phase == n or os.clock() - t > s
			return phase == n
		end
		REM.ArenaQueue:FireServer("entrainement", "facile")
		_G.DIRE("duel, choix : " .. tostring(attendre("choix", 12)))
		task.wait(1.2)
		REM.ArenaPick:FireServer(1)
		_G.DIRE("duel, combat : " .. tostring(attendre("combat", 25)))
		if mesure then
			_G.DIRE("MESURE duel : " .. _G.MESURE(mesure))
		else
			task.wait(9)
		end
		REM.ArenaForfeit:FireServer()
		_G.DIRE("duel, résultat : " .. tostring(attendre("resultat", 8)))
		lien:Disconnect()
		_G.DIRE("DUEL FINI")
	end
	_G.DUELVU = function()
		calme()
		_G.CAM()
		noter("duel")
		_G.DUEL()
	end

	-- vrai Rebirth : la base est pleine et payée avec l'argent du profil d'essai
	_G.REBIRTH = function()
		calme()
		_G.HS("fillBase")
		_G.HS("grant", 5e6)
		_G.ALLER(V(-93.2, 5, -92.8), V(-125, 5, -92.8))
		task.wait(1)
		_G.CAM()
		noter("Rebirth")
		REM.Rebirth:FireServer()
		_G.SCENEVUE("Renaissance")
		_G.DIRE("REBIRTH FINI")
	end

	-- images par seconde : mêmes endroits que le 24 décembre à 16 h, plus le biome 6 et un duel. Ni film ni capture
	_G.MESURES = function()
		calme()
		_G.CACHER(false)
		local function mesurer(nom, cam, vers, s)
			_G.CAM(cam, vers)
			task.wait(s or 2)
			_G.DIRE("MESURE " .. nom .. " : " .. _G.MESURE(4))
		end
		_G.ALLER(V(-93.2, 5, -92.8), V(-125, 5, -92.8))
		task.wait(0.5)
		mesurer("base pleine", V(-76, 14, -95), V(-125, 6, -95))
		mesurer("base pleine, incubateurs", V(-97, 7, -97), V(-114.6, 3.5, -122))
		mesurer("village, bases pleines", V(0, 12, 40), V(0, 10, -60))
		mesurer("quatre bases du ciel", V(0, 150, 150), V(0, 0, -60))
		for _, i in { 2, 6, 8, 11 } do
			local zc = -200 - (i - 0.5) * 260
			_G.ALLER(V(20, 6, zc + 5), V(61, 6, zc - 17))
			mesurer("biome " .. i, V(-20, 26, zc + 124), V(5, 8, zc), 2.6)
		end
		-- avant la poursuite : l'œuf en main, l'incubateur propose de poser et non d'éclore. Un œuf neuf : une seule éclosion
		-- ouvre TOUS les œufs prêts, il n'en restait plus après l'acte de nuit
		_G.ALLER(INC, V(-114.6, 5, -122))
		task.wait(0.8)
		_G.OEUFS({ "OeufVolcan" })
		_G.ECLORE()
		_G.SCENEVUE("Eclosion", 5)
		_G.ALLER(V(-55, 7, -254), V(-62, 4, -260))
		task.wait(1.8)
		_G.CAM()
		local ok = _G.ESSAYER(3, function()
			_G.REGARDER(V(-62, 4, -260))
			task.wait(0.7)
			_G.INVITE1()
		end, function()
			return P:GetAttribute("CarryingEgg") and true or false
		end)
		_G.A_LA_BASE()
		_G.DERRIERE(-24, 9)
		_G.DIRE("MESURE poursuite (" .. tostring(ok) .. ") : " .. _G.MESURE(3))
		task.spawn(_G.FUSION, "ArcTonnerre", "Or")
		_G.SCENEVUE("FusionFx", 6)
		_G.ALLER(V(-60, 5, -95), V(0, 5, -120))
		task.wait(0.6)
		_G.CAM()
		_G.DECOLLER()
		_G.VOLER(
			{ V(-10, 40, -150), V(0, 44, -330), V(0, 46, -460), V(0, 44, -720), V(0, 44, -980) },
			{ rayon = 14, elan = true }
		)
		_G.DIRE("MESURE vol sur trois biomes : " .. _G.MESURE(12))
		_G.ATTENDRE(12)
		_G.STOPVOL()
		REM.ToggleMount:FireServer()
		task.wait(0.5)
		_G.DUEL(5)
		_G.DIRE("MESURES FINIES")
	end

	-- scènes filmées : fusion de couleur, Roll à cinq socles
	_G.FUSIONVUE = function()
		noter("fusion")
		task.spawn(_G.FUSION, "Voltrave", "Or")
		_G.SCENEVUE("FusionFx")
		_G.DIRE("FUSION FINIE")
	end
	_G.ROLLVU = function()
		calme()
		_G.DIRE(tostring(_G.HS("upgrade", "RollSlots=4")))
		task.wait(0.4)
		_G.ALLER(V(-124.5, 5, -78.5), V(-129.6, 5, -77.1))
		task.wait(0.8)
		_G.CAM()
		_G.REGARDER(V(-129.6, 6.5, -77.1))
		task.wait(0.5)
		noter("Roll, levier")
		_G.DIRE("levier : " .. tostring(_G.INVITE1()))
		_G.CAM(V(-110.6, 7, -86), V(-110.6, 2.5, -67.8))
		noter("Roll, tirage")
		task.wait(5)
		_G.DERRIERE_CAMERA = nil
		_G.TOUR(L.roll)
		_G.CAM()
		_G.DIRE("ROLL FINI")
	end
	-- vol au-dessus des deux premiers biomes, vu comme un joueur le voit
	_G.VOLVU = function()
		calme()
		_G.ALLER(V(-60, 5, -95), V(0, 5, -120))
		task.wait(0.6)
		_G.CAM()
		noter("vol")
		_G.DECOLLER()
		task.wait(1)
		_G.VOLER({ V(-10, 40, -150), V(0, 44, -330), V(0, 46, -460), V(0, 40, -600) }, { rayon = 14, elan = true })
		_G.DIRE("vol : " .. tostring(_G.ATTENDRE(24)))
		-- à pied : en selle, le jeu remet la scène du Rebirth à plus tard et refuse l'arène
		_G.STOPVOL()
		REM.ToggleMount:FireServer()
		task.wait(0.5)
		_G.DIRE("VOL FINI")
	end
	-- Revue courte des lots 25 et 26 : seulement ce qui a changé depuis la troisième séance. REVUE1 de jour (à lancer avant
	-- 130 s du cycle), REVUE2 de nuit, REVUE3 pour le Rebirth. L'éclosion mesurée (ECLOSIONMESURE) vient après le film
	local function choisir(liste, noms)
		local l = {}
		for _, nom in noms do
			local vue
			for _, v in liste do
				vue = if v[1] == nom then v else vue
			end
			if vue then
				table.insert(l, vue)
			else
				_G.DIRE("VUE INCONNUE " .. nom)
			end
		end
		return l
	end
	-- fait rugir un gardien sur cet ordinateur, le temps d'une vue (tête levée, cou tendu)
	local function rugir(i, mode)
		local b = workspace.Monde.ZoneSauvage:FindFirstChild(("Biome%02d"):format(i))
		local g = b and b:FindFirstChild("Gardien", true)
		if g then
			g:SetAttribute("Demo", mode)
		end
		return g ~= nil
	end
	local REVUE = {
		{ "pont", "bassin" },
		{ "pied de paroi", "repaire" },
		{ "paroi 2-3", "oasis", "repaire", "fissures" },
		{ "porte", "étang", "roseaux" },
		{ "aurore", "falaise et glaçons" },
		{ "volcan", "douve", "fissures" },
		{ "porte", "bobine", "nuages d'orage" },
		{ "porte", "arcs", "pied des arcs" },
		{ "porte", "palais", "chute du palais", "temple rond", "île volante", "chute de l'île" },
		{ "large", "étang", "nid perché" },
		{ "porte", "large" },
		{ "porte", "temple rond", "chute de l'île", "fond et nuages" },
	}
	-- lot 26 : sol des huit frontières (mêmes caméras que la planche 30a), falaise du biome 2, gardiens 9, 10 et 12 de près
	local LOT26 = {
		[2] = {
			{ "b2 falaise ouest", V(-10, 9, -600), V(-110, 28, -665) },
			{ "b2 falaise ouest du ciel", V(-60, 95, -560), V(-120, 35, -680) },
		},
	}
	for _, i in { 3, 4, 5, 6, 8, 9, 10, 11 } do
		local porte = -200 - i * 260
		LOT26[i] = { { `b{i} frontière {i}-{i + 1}`, V(0, 95, porte + 105), V(0, 0, porte - 4) } }
	end
	LOT26[12] = {}
	for _, i in { 9, 10, 12 } do
		local zc = -200 - (i - 0.5) * 260
		table.insert(LOT26[i], { `b{i} gardien de près`, V(44, 13, zc - 6), V(61, 11, zc - 17) })
	end
	_G.REVUE1 = function()
		calme()
		_G.DIRE(tostring(_G.PREPARER()))
		_G.FOND()
		_G.CACHER(true)
		_G.DERRIERE_CAMERA = true
		_G.TOURNEE(choisir(L.base, { "base parvis rond", "base habitats fermés", "base collecteur vu de haut" }))
		_G.TOURNEE({
			{ "enseigne de vente", V(-96, 6, -90), V(-108.9, 4.5, -78.2) },
			{ "enseigne de vente de près", V(-105, 6, -86), V(-108.9, 5.6, -78.2) },
		})
		task.spawn(function()
			_G.DIRE("base remplie : " .. tostring(_G.HS("fillBase")))
			_G.DIRE("autres : " .. tostring(_G.HS("fillOthers")))
		end)
		for i, noms in REVUE do
			local zc = -200 - (i - 0.5) * 260
			task.delay(0.9, function()
				if not rugir(i, "rugissement") then
					_G.DIRE("GARDIEN ABSENT " .. i)
				end
			end)
			_G.TOURNEE({ { `b{i} gardien qui rugit`, V(30, 14, zc + 10), V(61, 12, zc - 17), 1.4, 2 } }, nil, true)
			rugir(i, nil)
			for k, nom in noms do
				noms[k] = `b{i} {nom}`
			end
			_G.TOURNEE(choisir(L.biomes, noms), nil, true)
			_G.TOURNEE(LOT26[i] or {}, nil, true)
		end
		_G.TOURNEE(choisir(L.village, { "village statue centrale", "village place", "village dos des classements" }))
		_G.TOURNEE(choisir(L.colisee, { "colisée entrée", "colisée façade", "colisée façade de biais" }))
		_G.TOURNEE(choisir(L.pleines, { "pleine cour", "pleine dragons à gauche", "pleine dragons à droite" }))
		_G.TORNADES()
		_G.GALERIE(false, true) -- la page des dragons mutés manquait au film du 24 décembre
		_G.ALLER(INC, V(-114.6, 5, -122))
		task.wait(0.8)
		_G.DIRE("œufs posés " .. _G.OEUFS({ "OeufVolcan" }))
		_G.CACHER(false)
		_G.CAM()
		_G.DIRE("REVUE 1 FINIE")
	end
	_G.REVUE2 = function()
		while cycle() < 302 do
			task.wait(0.1)
		end
		_G.CACHER(true)
		_G.DERRIERE_CAMERA = true
		_G.TOURNEE(choisir(L.nuit, { "nuit cour", "nuit village", "nuit statue centrale", "nuit b1 nid 1" }), 1.1)
		_G.TOURNEE({
			{ "nuit b2 nid perché", V(56, 41, -482), V(74, 33, -494), nil, 1.2 },
			{ "nuit b10 large", V(-20, 26, -2546), V(5, 8, -2670), nil, 1.8 },
			{ "nuit b11 large", V(-20, 26, -2806), V(5, 8, -2930), nil, 1.8 },
		}, 1.1)
		_G.CACHER(false)
		_G.CAM()
		noter("éclosion de nuit")
		_G.ECLORE()
		_G.SCENEVUE("Eclosion")
		_G.DIRE("REVUE 2 FINIE")
	end
	_G.REVUE3 = function()
		_G.REBIRTH()
		_G.DIRE("REVUE 3 FINIE")
	end
	_G.ECLOSIONMESURE = function()
		calme()
		_G.ALLER(INC, V(-114.6, 5, -122))
		task.wait(0.8)
		_G.OEUFS({ "OeufVolcan" })
		_G.ECLORE()
		_G.SCENEVUE("Eclosion", 5)
		_G.DIRE("ECLOSION MESURÉE")
	end
	return "parcours prêt"
end
