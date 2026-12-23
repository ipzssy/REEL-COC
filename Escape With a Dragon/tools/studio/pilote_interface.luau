-- Contrôle d'interface : module d'essai, jamais dans le jeu publié. Rangé dans ServerStorage.EssaisMCP.PiloteInterface.
-- Même emploi que PiloteAudit : cloné dans ReplicatedStorage côté serveur pendant un Play, puis côté client :
-- return require(ReplicatedStorage:WaitForChild("PiloteInterface"))(_G)
return function(_G)
	local P = game.Players.LocalPlayer
	-- ===== interface : appareils simulés et contrôle automatique des écrans =====
	-- _G.APPAREIL("iphone_16_pro") simule un appareil (sans argument : écran normal) ; _G.FENETRE() : fenêtre ouverte et sa
	-- croix ; _G.VERIFUI(opts) : textes coupés, boutons hors de l'écran, trop petits ou superposés ; _G.LIRE() : résultat du
	-- contrôle fait tout seul 1 s après chaque ouverture de fenêtre (VERIFUI, DEBORDS et BOUCLES). Un appareil simulé
	-- n'est pas un appareil réel.
	local TS, US, GS =
		game:GetService("TextService"), game:GetService("UserInputService"), game:GetService("GuiService")
	_G.APPAREIL = function(id)
		local svc = game:GetService("StudioDeviceSimulatorService") :: any
		if id then
			svc:SetDeviceAsync(id)
		else
			svc:StopSimulationAsync()
		end
		task.wait(1)
		local v = workspace.CurrentCamera.ViewportSize
		return `appareil {svc:GetDeviceAsync()} · écran {v.X}x{v.Y} · tactile {US.TouchEnabled} · clavier {US.KeyboardEnabled} · télé {GS:IsTenFootInterface()}`
	end
	-- Invites du monde (E) visibles. Sur un appareil tactile simulé, la touche E ne les déclenche pas : il faut appuyer
	-- dessus. Donne pour chacune le point à passer à l'outil souris, décalage de l'encoche compris.
	local PPS, invites = game:GetService("ProximityPromptService"), {}
	PPS.PromptShown:Connect(function(p)
		invites[p] = true
	end)
	PPS.PromptHidden:Connect(function(p)
		invites[p] = nil
	end)
	_G.INVITE = function()
		local cam, l = workspace.CurrentCamera, {}
		-- un clic se donne depuis le bord de l'appareil, l'interface depuis la zone sûre (sans l'encoche)
		local ok, large = pcall(function()
			local s = game:GetService("StudioDeviceSimulatorService")
			return s:GetDeviceInfoAsync(s:GetDeviceAsync()).Width
		end)
		local dx = if ok and large then (large - cam.ViewportSize.X) / 2 else 0
		for p in invites do
			local o = p.Parent
			local pos = if o:IsA("Attachment")
				then o.WorldPosition
				elseif o:IsA("Model") then o:GetPivot().Position
				else o.Position
			local v = cam:WorldToViewportPoint(pos)
			table.insert(
				l,
				`{p.Name} « {p.ActionText} » appui {p.HoldDuration} s : ({math.round(v.X + dx)},{math.round(v.Y - 58)})`
			)
		end
		return if #l > 0 then table.concat(l, "\n") else "aucune invite"
	end
	_G.FENETRE = function()
		local f = P.PlayerGui.HUD:FindFirstChild("Fenetre")
		if not f then
			return "aucune fenêtre"
		end
		local pan = f:FindFirstChild("Panneau", true)
		local l = {}
		for _, d in f:GetDescendants() do
			if d:IsA("GuiButton") and (d.Name:find("Fermer") or d.Name:find("^Onglet_")) then
				local c = d.AbsolutePosition + d.AbsoluteSize / 2
				table.insert(l, `{d.Name} ({math.round(c.X)},{math.round(c.Y)})`)
			end
		end
		return `{f:GetAttribute("Menu")} · panneau {pan and tostring(pan.AbsolutePosition)} {pan and tostring(
			pan.AbsoluteSize
		)} · {table.concat(l, " ")}`
	end
	local function besoin(o, largeur)
		local p = Instance.new("GetTextBoundsParams")
		p.Text = if o.ContentText ~= "" then o.ContentText else o.Text
		p.Font, p.Size, p.Width, p.RichText = o.FontFace, o.TextSize, largeur, false
		local ok, v = pcall(function()
			return TS:GetTextBoundsAsync(p)
		end)
		return if ok then v else nil
	end
	local function chemin(o)
		local t, a = { o.Name }, o.Parent
		while a and not a:IsA("ScreenGui") and #t < 4 do
			table.insert(t, 1, a.Name)
			a = a.Parent
		end
		return table.concat(t, "/")
	end
	-- partie visible d'un élément, une fois coupé par ses parents ; nil s'il ne se voit pas
	local function visible(o)
		local p, s = o.AbsolutePosition, o.AbsoluteSize
		local g, h, d, b, defile = p.X, p.Y, p.X + s.X, p.Y + s.Y, false
		local a = o
		while a and a:IsA("GuiObject") do
			if not a.Visible or (a:IsA("CanvasGroup") and a.GroupTransparency > 0.95) then
				return nil, false
			end
			if a ~= o and a.ClipsDescendants then
				local q, t = a.AbsolutePosition, a.AbsoluteSize
				g, h, d, b = math.max(g, q.X), math.max(h, q.Y), math.min(d, q.X + t.X), math.min(b, q.Y + t.Y)
				defile = defile or a:IsA("ScrollingFrame")
			end
			a = a.Parent
		end
		if not a or not a:IsA("ScreenGui") or not a.Enabled or d - g < 1 or b - h < 1 then
			return nil, false
		end
		return { g, h, d, b }, defile
	end
	-- opts : minTexte, minBouton (pixels), sauf = { [ScreenGui] = true }, max (lignes)
	_G.VERIFUI = function(opts)
		opts = opts or {}
		local marge, v = GS:GetGuiInset(), workspace.CurrentCamera.ViewportSize
		local out, boutons, petits = {}, {}, {}
		local vus = {}
		local function dire(l, x)
			if not vus[x] then
				vus[x] = true
				table.insert(l, x)
			end
		end
		for _, sg in P.PlayerGui:GetChildren() do
			if
				not sg:IsA("ScreenGui")
				or not sg.Enabled
				or sg.Name == "TouchGui"
				or (opts.sauf and opts.sauf[sg.Name])
			then
				continue
			end
			for _, o in sg:GetDescendants() do
				if not o:IsA("GuiObject") then
					continue
				end
				local z, defile = nil, false
				local texte = (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox"))
					and o.Text ~= ""
					and o.TextTransparency < 0.9
				if texte or o:IsA("GuiButton") then
					z, defile = visible(o)
				end
				if not z then
					continue
				end
				local p, s = o.AbsolutePosition, o.AbsoluteSize
				if texte then
					if o.TextScaled then
						if not o.TextFits then
							dire(out, `TEXTE NE TIENT PAS {sg.Name}:{chemin(o)} « {o.Text} »`)
						end
					else
						local b = besoin(o, if o.TextWrapped then math.max(1, s.X) else 5000)
						if b and not o.TextWrapped and b.X > s.X + 1.5 then
							dire(
								out,
								`TEXTE COUPÉ {sg.Name}:{chemin(o)} « {o.Text} » {math.floor(s.X)} px, il faut {math.ceil(
									b.X
								)}`
							)
						elseif b and b.Y > s.Y + math.max(2, o.TextSize * 0.35) then
							dire(
								out,
								`TEXTE COUPÉ EN HAUTEUR {sg.Name}:{chemin(o)} « {o.Text} » {math.floor(s.Y)} px, il faut {math.ceil(
									b.Y
								)}`
							)
						end
					end
					local t = if o.TextScaled then o.TextBounds.Y else o.TextSize
					if t < (opts.minTexte or 9) then
						dire(petits, `{string.format("%.1f", t)} « {o.Text} »`)
					end
				end
				if
					o:IsA("GuiButton")
					and o.Interactable
					and o.Name ~= "Fond"
					and o.Name ~= "Voile"
					and s.X < v.X * 0.9
				then
					local dehors = p.X < -2
						or p.Y < -marge.Y - 2
						or p.X + s.X > v.X + 2
						or p.Y + s.Y > v.Y - marge.Y + 2
					if dehors and not defile then
						dire(
							out,
							`BOUTON HORS ÉCRAN {sg.Name}:{chemin(o)} ({math.floor(p.X)},{math.floor(p.Y)}) {math.floor(
								s.X
							)}x{math.floor(s.Y)}`
						)
					end
					if math.min(s.X, s.Y) < (opts.minBouton or 0) then
						dire(out, `BOUTON PETIT {sg.Name}:{chemin(o)} {math.floor(s.X)}x{math.floor(s.Y)}`)
					end
					table.insert(boutons, { o = o, z = z, sg = sg })
				end
			end
		end
		local fen = P.PlayerGui:FindFirstChild("HUD") and P.PlayerGui.HUD:FindFirstChild("Fenetre")
		for i, a in boutons do
			for j = i + 1, #boutons do
				local b = boutons[j]
				if a.o:IsDescendantOf(b.o) or b.o:IsDescendantOf(a.o) then
					continue
				end
				local w = math.min(a.z[3], b.z[3]) - math.max(a.z[1], b.z[1])
				local h = math.min(a.z[4], b.z[4]) - math.max(a.z[2], b.z[2])
				local petit = math.min((a.z[3] - a.z[1]) * (a.z[4] - a.z[2]), (b.z[3] - b.z[1]) * (b.z[4] - b.z[2]))
				if w > 2 and h > 2 and w * h > 0.12 * petit then
					-- une fenêtre recouvre normalement les boutons du HUD placés derrière elle
					local fa, fb = fen and a.o:IsDescendantOf(fen), fen and b.o:IsDescendantOf(fen)
					if fa == fb or a.sg ~= b.sg then
						dire(
							out,
							`BOUTONS SUPERPOSÉS {a.sg.Name}:{chemin(a.o)} et {b.sg.Name}:{chemin(b.o)} ({math.floor(w)}x{math.floor(
								h
							)})`
						)
					end
				end
			end
		end
		return `écran {v.X}x{v.Y} · {#boutons} boutons · {#out} remarques\n`
			.. table.concat(out, "\n", 1, math.min(#out, opts.max or 30))
			.. (
				if #petits > 0
					then `\npetits textes ({#petits}) : ` .. table.concat(petits, " · ", 1, math.min(#petits, 14))
					else ""
			)
	end
	-- _G.DEBORDS(tol) : éléments peints qui sortent de leur cadre (fond visible et contour, ou corps de la fenêtre).
	-- Marge à l'échelle de l'écran : les ornements dépassent un peu partout. Rien sur ce qui défile ou se coupe.
	local function peint(o)
		return (o.BackgroundTransparency < 0.9 and o.AbsoluteSize.X > 3 and o.AbsoluteSize.Y > 3)
			or ((o:IsA("ImageLabel") or o:IsA("ImageButton")) and o.Image ~= "" and o.ImageTransparency < 0.9)
			or ((o:IsA("TextLabel") or o:IsA("TextButton")) and o.Text ~= "" and o.TextTransparency < 0.9)
	end
	local function cadre(o)
		return o.Name == "Corps" or (o.BackgroundTransparency < 0.9 and o:FindFirstChildOfClass("UIStroke") ~= nil)
	end
	-- le cadre d'un élément, ou nil s'il est coupé avant ou n'a pas de cadre
	local function cadreDe(o, racine)
		local a = o.Parent
		while a and a ~= racine and a:IsA("GuiObject") do
			if a.ClipsDescendants then
				return nil
			elseif cadre(a) then
				return a
			end
			a = a.Parent
		end
		return nil
	end
	-- texte : seulement la place écrite
	local function ecrit(o)
		local p, s, t = o.AbsolutePosition, o.AbsoluteSize, o.TextBounds
		local gx, gy =
			if o.TextXAlignment == Enum.TextXAlignment.Left
				then 0
				elseif o.TextXAlignment == Enum.TextXAlignment.Right then 1
				else 0.5,
			if o.TextYAlignment == Enum.TextYAlignment.Top
				then 0
				elseif o.TextYAlignment == Enum.TextYAlignment.Bottom then 1
				else 0.5
		return p + Vector2.new((s.X - t.X) * gx, (s.Y - t.Y) * gy), t
	end
	_G.DEBORDS = function(tol)
		tol = tol or math.max(5, workspace.CurrentCamera.ViewportSize.Y / 70)
		local hud = P.PlayerGui:FindFirstChild("HUD")
		local out, vus = {}, {}
		for _, nom in { "Fenetre", "Dialogue" } do
			local racine = hud and hud:FindFirstChild(nom)
			for _, o in racine and racine:GetDescendants() or {} do
				local a = if o:IsA("GuiObject") and peint(o) and visible(o) then cadreDe(o, racine) else nil
				if not a then
					continue
				end
				local texte = o:IsA("TextLabel") or o:IsA("TextButton")
				local p, s = o.AbsolutePosition, o.AbsoluteSize
				if texte and o.BackgroundTransparency >= 0.9 then
					p, s = ecrit(o)
				end
				local q, t = a.AbsolutePosition, a.AbsoluteSize
				local cotes = {
					gauche = q.X - p.X,
					droite = p.X + s.X - q.X - t.X,
					haut = q.Y - p.Y,
					bas = p.Y + s.Y - q.Y - t.Y,
				}
				for cote, m in cotes do
					local cle = `{a.Name}>{o.Name}:{cote}:{math.round(m / 3)}`
					if m > tol and not vus[cle] then
						vus[cle] = true
						table.insert(
							out,
							`DÉBORDE {a.Name} > {o.Parent.Name}/{o.Name} {if texte then o.Text else ""} : {math.round(
								m
							)} px, {cote}`
						)
					end
				end
			end
		end
		return if #out > 0 then table.concat(out, "\n", 1, math.min(#out, 25)) else "rien ne déborde"
	end
	-- _G.PETITS(seuil) : boutons visibles plus petits qu'un doigt (fenêtre et HUD)
	_G.PETITS = function(seuil)
		local l, vus = {}, {}
		for _, o in P.PlayerGui.HUD:GetDescendants() do
			if o:IsA("GuiButton") and o.Interactable and o.Name ~= "Fond" and o.Name ~= "Voile" and visible(o) then
				local s = o.AbsoluteSize
				local c = `{o.Name} {math.floor(s.X)}x{math.floor(s.Y)}`
				if s.X > 1 and math.min(s.X, s.Y) < seuil and not vus[c] then
					vus[c] = true
					table.insert(l, c)
				end
			end
		end
		return if #l > 0 then table.concat(l, " | ") else "aucun"
	end
	-- _G.HUDB() : boutons du HUD et leur point à cliquer
	_G.HUDB = function()
		local l = {}
		for _, x in P.PlayerGui.HUD:GetDescendants() do
			if
				x:IsA("GuiButton")
				and table.find({
					"sac",
					"dragons",
					"lezards",
					"oeufs",
					"ameliorer",
					"index",
					"rebirth",
					"arene",
					"cadeau",
					"monture",
					"reglages",
				}, x.Name)
			then
				local c = x.AbsolutePosition + x.AbsoluteSize / 2
				table.insert(l, `{x.Name} ({math.round(c.X)},{math.round(c.Y)})`)
			end
		end
		return table.concat(l, " ")
	end
	-- _G.BOUCLES() : avertissements « re-entrancy » du moteur, c'est-à-dire une taille qui se recalcule sans fin (F356)
	_G.BOUCLES = function()
		local n = 0
		for _, e in game:GetService("LogService"):GetLogHistory() do
			if e.message:find("re-entrancy", 1, true) then
				n += 1
			end
		end
		return n
	end
	_G.AUTO, _G.AUTOOPT = {}, { minTexte = 9, minBouton = 24 }
	task.spawn(function()
		P.PlayerGui:WaitForChild("HUD").ChildAdded:Connect(function(f)
			if f.Name ~= "Fenetre" then
				return
			end
			task.wait(1)
			if f.Parent then
				local boucles = _G.BOUCLES()
				table.insert(
					_G.AUTO,
					`## {_G.FENETRE()}\n{_G.VERIFUI(_G.AUTOOPT)}\n{_G.DEBORDS()}`
						.. (if boucles > 0 then `\nTAILLE EN BOUCLE : {boucles} avertissements` else "")
				)
			end
		end)
	end)
	_G.LIRE = function()
		local t = table.concat(_G.AUTO, "\n")
		table.clear(_G.AUTO)
		return t
	end
	-- ===== tour des boutons : textes affichés, boutons de la fenêtre et effet de chaque clic =====
	-- _G.TXT(motif, racine) : textes visibles ; _G.BTN(motif) : boutons de la fenêtre et du dialogue, avec le point à
	-- cliquer ; _G.HEURE() et _G.DEPUIS(t, motif) : textes apparus depuis t ; _G.BILAN() : ce qu'a changé chaque clic
	-- (« AUCUN EFFET » = bouton muet). Les boutons hors du HUD (duel, éclosion) ne sont pas suivis par BILAN.
	local PG = P.PlayerGui
	local function visible(o)
		while o and o ~= PG do
			if (o:IsA("GuiObject") and not o.Visible) or (o:IsA("ScreenGui") and not o.Enabled) then
				return false
			end
			o = o.Parent
		end
		return o ~= nil
	end
	local function estTexte(o)
		return o:IsA("TextLabel") or o:IsA("TextButton")
	end
	_G.TXT = function(motif, racine)
		local l = {}
		for _, o in (racine or PG):GetDescendants() do
			if
				estTexte(o)
				and o.Text ~= ""
				and o.Text:find(motif or ".")
				and not table.find(l, o.Text)
				and visible(o)
			then
				table.insert(l, o.Text)
			end
		end
		return table.concat(l, " | ")
	end
	_G.BTN = function(motif)
		local l = {}
		for _, nom in { "Dialogue", "Calque", "Fenetre" } do
			local racine = PG.HUD:FindFirstChild(nom)
			for _, o in if racine then racine:GetDescendants() else {} do
				if o:IsA("GuiButton") and o.Name ~= "Fond" and visible(o) then
					local c = o.AbsolutePosition + o.AbsoluteSize / 2
					local t = if o:IsA("TextButton") and o.Text ~= "" then { o.Text } else {}
					for _, q in o:GetDescendants() do
						if q:IsA("TextLabel") and q.Text ~= "" and q.Visible then
							table.insert(t, q.Text)
						end
					end
					local s = string.format("%s (%d,%d) %s", o.Name, c.X, c.Y, table.concat(t, "/"))
					if not motif or s:find(motif) then
						table.insert(l, s)
					end
				end
			end
		end
		return table.concat(l, "\n")
	end
	local journal, clics, cours = {}, {}, nil
	_G.HEURE = function()
		return math.floor(os.clock() * 10) / 10
	end
	_G.DEPUIS = function(t, motif)
		local l = {}
		for _, x in journal do
			if x[1] >= t and x[2]:find(motif or "%a%a%a") then
				table.insert(l, x[2])
			end
		end
		return table.concat(l, " / ")
	end
	local function dansMenu(o)
		local h = PG:FindFirstChild("HUD")
		for _, nom in { "Dialogue", "Calque", "Fenetre", "Messages" } do
			local r = h and h:FindFirstChild(nom)
			if r and o:IsDescendantOf(r) then
				return true
			end
		end
		return false
	end
	local function effet(texte)
		if cours and os.clock() - cours.t < 1.1 then
			cours.n += 1
			if texte and #texte > 2 and #cours.textes < 7 and not table.find(cours.textes, texte) then
				table.insert(cours.textes, texte)
			end
		end
	end
	local function noter(o)
		if o.Text ~= "" then
			table.insert(journal, { _G.HEURE(), (o.Text:gsub("\n", " ")) })
			if #journal > 4000 then
				table.remove(journal, 1)
			end
		end
		if dansMenu(o) and not o.Text:find("^%d+:%d+$") then
			effet(o.Text)
		end
	end
	local function suivre(o)
		if estTexte(o) then
			o:GetPropertyChangedSignal("Text"):Connect(function()
				noter(o)
			end)
		end
	end
	for _, racine in { PG, workspace } do
		for _, o in racine:GetDescendants() do
			suivre(o)
		end
		racine.DescendantAdded:Connect(function(o)
			suivre(o)
			if estTexte(o) then
				task.defer(function()
					if o.Parent then
						noter(o)
					end
				end)
			end
		end)
	end
	PG.DescendantRemoving:Connect(function(o)
		if o.Name == "Dialogue" or o.Name == "Fenetre" or o.Name == "Calque" then
			effet("[fermé : " .. o.Name .. "]")
		end
	end)
	US.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			local nom = "?"
			for _, o in PG:GetGuiObjectsAtPosition(i.Position.X, i.Position.Y) do
				if o:IsA("GuiButton") then
					nom = o.Name
					break
				end
			end
			cours = { t = os.clock(), nom = nom, n = 0, textes = {} }
			table.insert(clics, cours)
		end
	end)
	_G.BILAN = function()
		local l = {}
		for i, c in clics do
			table.insert(
				l,
				`{i}. {c.nom} : {if c.n == 0 then "AUCUN EFFET" else `{c.n} effets`} {table.concat(c.textes, " / ")}`
			)
		end
		table.clear(clics)
		return table.concat(l, "\n")
	end
	return "contrôle d'interface prêt"
end
