-- Régie d'une séance filmée dans Studio affiché (Lot 24) : partie du joueur. À ranger dans ServerStorage.EssaisMCP.Regie,
-- jamais dans src/ : elle ne part pas dans le jeu. Mode d'emploi : tools/seance/LISEZ_MOI.md
return function(_G)
	do
		local RS, P = game.ReplicatedStorage, game.Players.LocalPlayer
		local V = Vector3.new
		require(RS:WaitForChild("PiloteAudit", 20))(_G)
		require(RS:WaitForChild("PiloteInterface", 20))(_G)
		local R = RS:WaitForChild("EssaiRegie", 10)
		_G.ALLER = function(pos, vers)
			R.Aller:FireServer(pos, vers or pos + V(0, 0, -10))
		end
		_G.HS = function(...)
			return R.Crochet:InvokeServer(...)
		end
		_G.DIRE = function(l)
			R.Suivi:FireServer(((("%d · %s"):format(workspace:GetServerTimeNow() % 360, l)):gsub(P.Name, "JOUEUR")))
		end
		-- bande de repérage : rouge, vert, bleu puis 10 carrés noirs ou blancs (numéro de la vue)
		local g = Instance.new("ScreenGui")
		g.Name, g.DisplayOrder, g.IgnoreGuiInset, g.ResetOnSpawn = "BandeEssai", 10000, true, false
		local c = {}
		for i = 1, 13 do
			local f = Instance.new("Frame")
			f.Size, f.Position, f.BorderSizePixel = UDim2.fromOffset(12, 12), UDim2.new(0, 4 + (i - 1) * 12, 1, -14), 0
			f.BackgroundColor3 = if i == 1
				then Color3.new(1, 0, 0)
				elseif i == 2 then Color3.new(0, 1, 0)
				elseif i == 3 then Color3.new(0, 0, 1)
				else Color3.new()
			f.Parent = g
			c[i] = f
		end
		g.Parent = P.PlayerGui
		_G.NUM = function(n)
			for b = 0, 9 do
				c[4 + b].BackgroundColor3 = if bit32.extract(n, b) == 1 then Color3.new(1, 1, 1) else Color3.new()
			end
		end
		_G.N = 0
		local cachee = false
		_G.CACHER = function(oui)
			cachee = oui
			_G.HUDOFF(oui)
			g.Enabled = true
		end
		-- une vue : { nom, caméra, point visé, durée, chargement, place du personnage, point regardé }
		_G.TOUR = function(liste, duree)
			for _, v in liste do
				if _G.DERRIERE_CAMERA then
					-- le joueur 12 studs derrière la caméra : hors de l'image, et le monde chargé autour de la vue. Dans la zone
					-- sauvage, il reste entre les murs invisibles
					local q = v[2] - (v[3] - v[2]).Unit * 12
					local bord = if q.Z < -200 then 96 else 260
					_G.ALLER(V(math.clamp(q.X, -bord, bord), math.max(q.Y, 4), q.Z), v[3])
				elseif v[6] then
					_G.ALLER(v[6], v[7])
				end
				if cachee then
					_G.CACHER(true) -- une carte de résultat qui se ferme rend l'interface au jeu
				end
				_G.NUM(0)
				_G.CAM(v[2], v[3])
				task.wait(v[5] or 0.05)
				_G.N += 1
				_G.NUM(_G.N)
				_G.DIRE(_G.N .. " " .. v[1])
				task.wait(v[4] or duree or 1.15)
			end
			_G.NUM(0)
		end
		_G.ESSAYER = function(n, faire, vrai)
			for _ = 1, n do
				faire()
				task.wait(0.35)
				if vrai() then
					return true
				end
			end
			return false
		end
	end
	do
		local V = Vector3.new
		local BASE, OUEST = V(-93.2, 5, -92.8), V(-125, 5, -92.8)
		_G.L = {}
		_G.L.base = {
			{ "b1 incubateurs F31 F398", V(-97, 7, -97), V(-114.6, 3.5, -122), nil, 1.2, BASE, OUEST },
			{ "b1 pied d'incubateur F287", V(-119, 4, -115.5), V(-123.4, 1.2, -123) },
			{ "b1 socle d'éclosion", V(-114.6, 6, -109), V(-114.6, 3, -122.2) },
			{ "b1 autel de fusion", V(-99.6, 6, -109), V(-99.6, 3, -121) },
			{ "b1 cristaux du collecteur F137", V(-106.5, 4, -97), V(-110.1, 2, -99.5) },
			{ "b1 compteur F397", V(-101, 6, -95), V(-112.6, 3, -95) },
			{ "b1 tapis de vente F403", V(-104, 7, -73), V(-112.6, 0.1, -81.8) },
			{ "b1 abreuvoir F289", V(-106.5, 3.6, -105), V(-110.5, 0.9, -108.2) },
			{ "b1 bannière de tour F290", V(-112, 9, -108), V(-87.6, 8, -126) },
			{ "b1 statue de la piste F293", V(-123, 5, -98.6), V(-127.7, 3.4, -102.6) },
			{ "b1 socles du Roll F398", V(-110.6, 6.5, -83), V(-110.6, 2.5, -67.8) },
			{ "b1 levier du Roll", V(-119, 6, -84), V(-125.3, 3, -73) },
			{ "b1 habitats fermés F400", V(-112, 16, -95), V(-140, 1, -90) },
			{ "b1 entrée", V(-50, 9, -95), V(-88, 8, -95) },
			{ "b1 cour", V(-88, 24, -95), V(-125, 0, -95) },
			{ "b1 toits F402", V(-60, 55, -60), V(-115, 0, -95) },
			{ "b1 côté ouest F146", V(-235, 60, -45), V(-150, 0, -68) },
		}
		_G.L.village = {
			{ "village trophées F407 F292", V(-20.5, 7, -29), V(-26.1, 4.6, -36.5), nil, 0.6 },
			{ "village dos des classements F407", V(-60, 14, -20), V(-26, 10, -40) },
			{ "village lanterne F406", V(34, 9, -14), V(41.6, 8.5, -21) },
			{ "village fleurs F292 F405", V(16.5, 4, -2), V(20.7, 1.1, -6.5) },
			{ "village grand cristal F137", V(10, 32, -33), V(0, 29.2, -45) },
			{ "village depuis le nord", V(0, 40, -140), V(0, 4, -60) },
			{ "village place F405", V(-30, 10, -78), V(10, 8, -40) },
			{ "village depuis l'arène", V(0, 14, 40), V(0, 12, -60) },
			{ "village avenue F405", V(0, 34, 62), V(0, 0, 0) },
		}
		_G.L.colisee = {
			{ "colisée façade", V(0, 14, 78), V(0, 16, 140), nil, 0.8 },
			{ "colisée entrée F408", V(0, 14, 10), V(0, 14, 80) },
			{ "colisée tour F402", V(-14, 12, 38), V(-24, 13, 74) },
			{ "colisée gradins F408", V(0, 75, 70), V(0, 18, 130) },
			{ "colisée trône F408", V(0, 14, 178), V(0, 12, 232) },
			{ "colisée arcades F408", V(-86, 12, 130), V(-52, 8, 150) },
			{ "colisée bannières F286", V(62, 26, 266), V(46.4, 18, 226.4) },
			{ "colisée herses F408", V(94, 9, 186), V(68, 8, 185) },
			{ "colisée bord de piste F284", V(20, 12, 146), V(44, 0, 172) },
			{ "colisée ensemble", V(0, 40, 80), V(0, 14, 190) },
		}
		local plus = {
			{
				{ "bassin F415", V(78, 14, -262), V(116, 3, -255) },
				{ "cascade F414", V(-70, 34, -300), V(-108, 33, -318) },
			},
			{
				{ "cascade F414", V(-45, 45, -585), V(-107, 58, -608) },
				{ "porte de biais F419", V(-30, 9, -434), V(0, 17, -460) },
				{ "pied de paroi F92", V(70, 12, -690), V(104, 3, -722) },
			},
			{
				{ "paroi 2-3 F92", V(78, 10, -738), V(112, 6, -718) },
				{ "oasis F415", V(-34, 10, -760), V(-70, 1, -755) },
				{ "sphinx", V(24, 14, -784), V(84, 13, -758) },
			},
			{
				{ "paroi 3-4 F92", V(78, 10, -998), V(112, 6, -978) },
				{ "étang F81", V(84, 30, -1035), V(130, 1, -1035) },
				{ "étang de près F81", V(88, 14, -1050), V(130, 2, -1035) },
				{ "nid perché", V(20, 40, -990), V(74, 26, -1014) },
			},
			{ { "porte de biais F419", V(-30, 9, -1214), V(0, 17, -1240) } },
			{
				{ "douve F415", V(62, 16, -1540), V(120, 6, -1555) },
				{ "forteresse", V(20, 26, -1560), V(132, 14, -1575) },
				{ "cascade F414", V(-55, 30, -1590), V(-125, 40, -1600) },
			},
			{
				{ "nid perché F412", V(56, 41, -1782), V(74, 33, -1794) },
				{ "piton vu du sol F412", V(14, 24, -1838), V(74, 18, -1794) },
				{ "gardien de l'autre côté F416", V(34, 15, -1936), V(61, 10, -1907) },
			},
			{
				{ "porte F410", V(0, 10, -1978), V(0, 18, -2020) },
				{ "nid 2", V(26, 9, -2136), V(62, 3, -2150) },
				{ "nid 1 du chemin F411", V(-28, 9, -2062), V(-62, 3, -2080) },
			},
			{
				{ "palais F417", V(30, 30, -2380), V(125, 30, -2338) },
				{ "chute du palais F414", V(70, 9, -2410), V(100, 12, -2391) },
			},
			{
				{ "étang F81", V(88, 14, -2610), V(130, 2, -2595) },
				{ "nid perché", V(56, 41, -2562), V(74, 33, -2574) },
			},
			{
				{ "porte F410", V(0, 10, -2758), V(0, 18, -2800) },
				{ "gardien de l'autre côté F416", V(34, 15, -2976), V(61, 10, -2947) },
			},
			{
				{ "fin du monde F94", V(0, 8, -3280), V(0, 10, -3340) },
				{ "fin du monde de haut F94", V(-30, 40, -3200), V(10, 8, -3330) },
				{ "fin du monde de loin F94", V(0, 16, -3236), V(0, 26, -3322) },
			},
		}
		_G.L.biomes = {}
		for i = 1, 12 do
			local zc = -200 - (i - 0.5) * 260
			local n = `biome {i} `
			table.insert(
				_G.L.biomes,
				{ n .. "large", V(-20, 26, zc + 124), V(5, 8, zc), 1.3, 2, V(20, 6, zc + 5), V(61, 6, zc - 17) }
			)
			table.insert(_G.L.biomes, { n .. "gardien", V(26, 13, zc + 14), V(61, 9, zc - 17) })
			local cam = if i == 1
				then V(-43, 10, zc + 77)
				elseif i % 3 == 2 and i > 6 then V(-42, 10, zc + 72)
				else V(-46, 10, zc + 81)
			table.insert(_G.L.biomes, { n .. "nid 1", cam, V(-62, 4, zc + 70) })
			for _, v in plus[i] do
				table.insert(_G.L.biomes, { n .. v[1], v[2], v[3] })
			end
		end
		_G.L.pleines = {
			{ "base 1 pleine", V(-97, 7, -97), V(-114.6, 3.5, -122), nil, 2.4, BASE, OUEST },
			{ "base 1 pleine, cour", V(-88, 24, -95), V(-125, 0, -95) },
			{ "collecteur et orbes F399", V(-104, 5.5, -101), V(-112.6, 2, -95) },
			{ "orbes de près F399", V(-109, 4.6, -99), V(-112.8, 1.6, -95) },
			{ "habitats et orbes", V(-97, 8, -92), V(-120, 5, -100) },
			{ "base 2, 3 Rebirths, seuil F294", V(74, 6, -95), V(90, 0, -95) },
			{ "base 3, 6 Rebirths, levier F285", V(-118, 7, 13), V(-126, 1.5, 24) },
			{ "base 3, 6 Rebirths, cour F295", V(-93, 20, 5), V(-125, 0, 5) },
			{ "base 3, 6 Rebirths, rempart", V(-62, 16, -34), V(-92, 5, -6) },
			{ "base 4, 9 Rebirths, entrée F396", V(44, 12, 5), V(90, 9, 5) },
			{ "base 4, 9 Rebirths, cour F396", V(88, 24, 5), V(125, 0, 5) },
			{ "base 4, 9 Rebirths, haut F396 F402", V(60, 55, 40), V(115, 0, 5) },
			{ "base 4, 9 Rebirths, rempart F396", V(62, 16, 44), V(92, 5, 16) },
			{ "quatre bases du ciel", V(0, 150, 150), V(0, 0, -60) },
		}
		_G.L.nuit = {
			{ "nuit barrière F94", V(0, 12, -128), V(0, 18, -200), nil, 0.5 },
			{ "nuit nid 1 du biome 1", V(-40, 12, -246), V(-62, 4, -260) },
			{ "nuit entrée base 1", V(-50, 9, -95), V(-88, 8, -95) },
			{ "nuit cour base 1", V(-70, 9, -95), V(-120, 6, -95) },
			{ "nuit incubateurs F429", V(-97, 7, -97), V(-114.6, 3.5, -122) },
			{ "nuit incubateur de près F429", V(-114.6, 6, -109), V(-114.6, 3, -122.2) },
			{ "nuit habitats et orbes", V(-97, 8, -92), V(-120, 5, -100) },
			{ "nuit village F406", V(0, 14, 40), V(0, 12, -60) },
			{ "nuit lanterne F406", V(34, 9, -14), V(41.6, 8.5, -21) },
			{ "nuit place F406", V(-30, 10, -78), V(10, 8, -40) },
			{ "nuit village depuis le nord", V(0, 40, -140), V(0, 4, -60) },
			{ "nuit colisée entrée", V(0, 14, 10), V(0, 14, 80) },
			{ "nuit colisée ensemble", V(0, 40, 80), V(0, 14, 190) },
			{ "nuit base 4, 9 Rebirths", V(44, 12, 5), V(90, 9, 5) },
			{ "nuit quatre bases du ciel", V(0, 150, 150), V(0, 0, -60) },
		}
	end
	do
		local V = Vector3.new
		local P = game.Players.LocalPlayer
		local REM = game.ReplicatedStorage:FindFirstChild("Remotes", true)
		local JSON = game:GetService("HttpService")
		local INC = V(-114.6, 5, -115.5)
		local function porte()
			return P:GetAttribute("CarryingEgg") and true or false
		end
		local function noter(nom)
			_G.N += 1
			_G.NUM(_G.N)
			_G.DIRE(_G.N .. " " .. nom)
		end
		local function ecran(nom, s) -- attend l'ouverture d'un écran
			local t = os.clock()
			repeat
				task.wait()
				local g = P.PlayerGui:FindFirstChild(nom)
				if g and g.Enabled then
					return g
				end
			until os.clock() - t > (s or 16)
			return nil
		end
		local function bouton(g, s) -- attend le bouton visible de la carte (« Continuer » ou « Super ! »)
			local t = os.clock()
			repeat
				task.wait(0.05)
				for _, o in g:GetDescendants() do
					if
						(o:IsA("TextLabel") or o:IsA("TextButton"))
						and (o.Text:find("Continuer") or o.Text:find("^Super"))
						and o.TextTransparency < 0.5
						and o.AbsoluteSize.X > 4
					then
						return true
					end
				end
			until os.clock() - t > (s or 14) or not g.Parent or not g.Enabled
			return false
		end
		_G.SCENEVUE = function(nom, mesure) -- suit une scène : mesure pendant qu'elle joue, puis prévient quand la carte est là
			local g = ecran(nom)
			_G.DIRE("SCÈNE " .. nom .. " " .. (if g then "ouverte" else "ABSENTE"))
			if not g then
				return
			end
			if mesure then
				_G.DIRE("MESURE " .. nom .. " : " .. _G.MESURE(mesure))
			end
			_G.DIRE("CARTE " .. nom .. " " .. tostring(bouton(g)))
			local t = os.clock()
			repeat
				task.wait(0.1)
			until not g.Parent or not g.Enabled or os.clock() - t > 30
			_G.DIRE("FERMÉE " .. nom)
			task.wait(0.6)
		end
		local function lire()
			return JSON:JSONDecode(_G.HS("snapshot"))
		end
		_G.OEUFS = function(liste) -- œufs donnés puis posés dans les incubateurs libres
			for _, e in liste do
				_G.HS("egg", e)
			end
			task.wait(0.3)
			local n = 0
			for _, e in lire().eggs do
				local uid, etat = tostring(e):match("^([^:]+):([^/]+)")
				if etat == "inventory" then
					REM.PlaceEgg:FireServer(uid)
					n += 1
					task.wait(0.45)
				end
			end
			return n
		end
		_G.ECLORE = function() -- fait mûrir, puis ouvre le premier incubateur dont l'invite propose d'éclore
			_G.ARRET()
			P:Move(Vector3.zero, false)
			_G.ALLER(INC, V(-114.6, 5, -122)) -- après une vue lointaine, la base n'est plus chargée
			_G.HS("ripen")
			local t = os.clock()
			repeat
				task.wait(0.5)
				if P.PlayerGui:FindFirstChild("Eclosion") then
					_G.DIRE("premier œuf du profil : il éclot seul")
					return ""
				end
				for i = 1, 3 do
					local inc = workspace.Monde.Base1:FindFirstChild("Incubateur" .. i, true)
					local x = inc and inc:FindFirstChildWhichIsA("ProximityPrompt", true)
					if x and x.Enabled and x.ActionText:find("clore") then
						local q = inc:GetPivot().Position
						_G.ALLER(V(q.X, 5, -115.5), V(q.X, 5, -122))
						task.wait(0.6)
						_G.CAM()
						_G.REGARDER(q)
						task.wait(0.6)
						local r = tostring(_G.INVITE1())
						_G.DIRE("incubateur " .. i .. " : " .. r)
						return r
					end
				end
			until os.clock() - t > 5
			_G.DIRE("aucun œuf prêt")
			return ""
		end
		_G.FUSION = function(espece, mutation) -- deux dragons identiques, puis la fusion
			_G.HS("dragon", espece .. "=" .. mutation)
			_G.HS("dragon", espece .. "=" .. mutation)
			task.wait(0.3)
			local l = {}
			for _, d in lire().dragons do
				local uid, e, m = tostring(d):match("^([^:]+):([^/]+)/[^/]+/[^/]+/([^/]+)/")
				if e == espece and m == mutation then
					table.insert(l, uid)
				end
			end
			_G.ARRET()
			P:Move(Vector3.zero, false)
			_G.ALLER(V(-99.6, 5, -114), V(-99.6, 5, -120.5))
			task.wait(0.5)
			_G.DIRE("fusion " .. table.concat(l, " + "))
			REM.FuseDragons:FireServer(l[#l - 1], l[#l], true)
		end
		-- acte 1 : début du jeu, profil neuf. Rien n'est donné au joueur
		_G.ACTE1 = function()
			_G.TOUR({
				{ "anneau du premier œuf", V(-46, 10, -249), V(-62, 4, -260), 1.4, 0.5 },
				{ "premier œuf de près", V(-54, 7.5, -253.5), V(-62, 4, -260), 1.4 },
			})
			_G.CAM()
			noter("marche vers l'œuf")
			_G.AU_NID(-62, -260)
			_G.DERRIERE(14, 5)
			_G.DIRE(_G.ATTENDRE(30))
			_G.CAM()
			local ok = _G.ESSAYER(4, function()
				_G.REGARDER(V(-62, 4, -260))
				task.wait(0.6)
				_G.INVITE1()
			end, porte)
			noter("vol de l'œuf " .. tostring(ok))
			_G.A_LA_BASE()
			_G.DERRIERE(-17, 7)
			task.wait(4.5)
			_G.DERRIERE(14, 5)
			_G.DIRE(_G.ATTENDRE(30))
			_G.CAM()
			noter("pose de l'œuf")
			local inc = workspace.Monde["Base" .. (P:GetAttribute("BaseIndex") or 1)].Incubateur1:GetPivot().Position
			_G.ESSAYER(4, function()
				_G.REGARDER(inc)
				task.wait(0.6)
				_G.INVITE1()
			end, function()
				return not porte()
			end)
			noter("première éclosion")
			_G.SCENEVUE("Eclosion")
			_G.DIRE("ACTE 1 FINI")
		end
		-- acte 2 : visite de jour
		_G.ACTE2 = function()
			_G.DIRE(tostring(_G.PREPARER()))
			_G.FOND()
			_G.CACHER(true)
			_G.TOUR(_G.L.base)
			_G.TOUR(_G.L.village)
			_G.TOUR(_G.L.colisee)
			task.spawn(function()
				_G.DIRE("base remplie : " .. tostring(_G.HS("fillBase")))
				_G.DIRE("autres : " .. tostring(_G.HS("fillOthers")))
			end)
			_G.TOUR(_G.L.biomes)
			_G.ALLER(INC, V(-114.6, 5, -122))
			task.wait(1)
			_G.DIRE("œufs posés " .. _G.OEUFS({ "OeufVolcan", "OeufForet" }))
			_G.DIRE(tostring(_G.HS("ripen")))
			_G.OEUFS({ "OeufDesert" })
			_G.CACHER(false)
			_G.CAM()
			_G.DIRE("ACTE 2 FINI")
		end
		_G.ACTE2B = function()
			_G.ARRET()
			P:Move(Vector3.zero, false)
			_G.CACHER(true)
			_G.TOUR(_G.L.pleines)
			_G.CACHER(false)
			_G.CAM()
			_G.DIRE("ACTE 2B FINI")
		end
		-- acte 3 : visite de nuit, puis une éclosion de nuit
		_G.ACTE3 = function()
			while workspace:GetServerTimeNow() % 360 < 301.5 do
				task.wait(0.1)
			end
			_G.CACHER(true)
			_G.TOUR(_G.L.nuit, 1.3)
			_G.CACHER(false)
			_G.CAM()
			noter("éclosion de nuit")
			_G.ECLORE(3)
			_G.SCENEVUE("Eclosion")
			_G.DIRE("ACTE 3 FINI")
		end
		-- acte 4 : images par seconde, sans aucune capture
		_G.ACTE4 = function()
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
			for _, i in { 2, 8, 11 } do
				local zc = -200 - (i - 0.5) * 260
				_G.ALLER(V(20, 6, zc + 5), V(61, 6, zc - 17))
				mesurer("biome " .. i, V(-20, 26, zc + 124), V(5, 8, zc), 2.6)
			end
			_G.ALLER(V(-55, 7, -254), V(-62, 4, -260))
			task.wait(1.8)
			_G.CAM()
			local ok = _G.ESSAYER(3, function()
				_G.REGARDER(V(-62, 4, -260))
				task.wait(0.7)
				_G.INVITE1()
			end, porte)
			_G.A_LA_BASE()
			_G.DERRIERE(-24, 9)
			_G.DIRE("MESURE poursuite (" .. tostring(ok) .. ") : " .. _G.MESURE(3))
			_G.ECLORE(2)
			_G.SCENEVUE("Eclosion", 5)
			task.spawn(_G.FUSION, "ArcTonnerre", "Or")
			_G.SCENEVUE("FusionFx", 6)
			_G.DIRE("ACTE 4 FINI")
		end
		-- acte 5 : les mêmes scènes, filmées
		_G.ACTE5 = function()
			_G.ALLER(INC, V(-114.6, 5, -122))
			task.wait(0.6)
			_G.CAM()
			_G.HS("ripen")
			task.wait(0.4)
			noter("éclosion de jour")
			_G.ECLORE(1)
			_G.SCENEVUE("Eclosion")
			noter("fusion")
			task.spawn(_G.FUSION, "Voltrave", "Or")
			_G.SCENEVUE("FusionFx")
			_G.ALLER(INC, V(-114.6, 5, -122))
			task.wait(0.6)
			_G.OEUFS({ "OeufForet" })
			noter("fenêtres")
			_G.DIRE("ACTE 5 FINI")
		end
		-- acte 6 : le Roll à cinq socles, les panneaux
		_G.ACTE6 = function()
			_G.ARRET()
			P:Move(Vector3.zero, false)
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
			noter("Roll, cinq socles pendant le tirage")
			task.wait(5)
			_G.TOUR({
				{ "Roll, cinq lézards", V(-110.6, 6.5, -83), V(-110.6, 2.5, -67.8), 1.3 },
				{ "autel et lézard de près", V(-116, 5, -74), V(-118.6, 3, -67.8), 1.3 },
				{ "panneau Production", V(-99, 6.5, -113), V(-87.3, 5.6, -113), 1.3 },
				{ "panneau Progression", V(-99, 6.5, -77), V(-87.3, 5.6, -77), 1.3 },
			})
			_G.CAM()
			_G.DIRE("ACTE 6 FINI")
		end
		_G.JOUER = function(...)
			local l = { ... }
			task.spawn(function()
				for _, a in l do
					local ok, e = pcall(_G[a])
					if not ok then
						_G.DIRE("ERREUR " .. a .. " : " .. tostring(e))
					end
				end
			end)
			return "lancé"
		end
	end
	return "régie prête"
end
