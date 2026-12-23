-- Contrôle d'interface : module d'essai, jamais dans le jeu publié. Rangé dans ServerStorage.EssaisMCP.PiloteInterface.
-- Même emploi que PiloteAudit : cloné dans ReplicatedStorage côté serveur pendant un Play, puis côté client :
-- return require(ReplicatedStorage:WaitForChild("PiloteInterface"))(_G)
return function(_G)
	local P = game.Players.LocalPlayer
	-- ===== interface : appareils simulés et contrôle automatique des écrans =====
	-- _G.APPAREIL("iphone_16_pro") simule un appareil (sans argument : écran normal) ; _G.FENETRE() : fenêtre ouverte et sa
	-- croix ; _G.VERIFUI(opts) : textes coupés, boutons hors de l'écran, trop petits ou superposés ; _G.LIRE() : résultat du
	-- contrôle fait tout seul 1 s après chaque ouverture de fenêtre. Un appareil simulé n'est pas un appareil réel.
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
	_G.AUTO, _G.AUTOOPT = {}, { minTexte = 9, minBouton = 24 }
	task.spawn(function()
		P.PlayerGui:WaitForChild("HUD").ChildAdded:Connect(function(f)
			if f.Name ~= "Fenetre" then
				return
			end
			task.wait(1)
			if f.Parent then
				table.insert(_G.AUTO, `## {_G.FENETRE()}\n{_G.VERIFUI(_G.AUTOOPT)}`)
			end
		end)
	end)
	_G.LIRE = function()
		local t = table.concat(_G.AUTO, "\n")
		table.clear(_G.AUTO)
		return t
	end
	return "contrôle d'interface prêt"
end
