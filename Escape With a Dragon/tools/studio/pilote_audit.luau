-- Pilote d'audit : module d'essai, jamais dans le jeu publié. Rangé dans ServerStorage.EssaisMCP.PiloteAudit (place privée).
-- Pendant un Play (profil d'essai isolé), côté SERVEUR : ServerStorage.EssaisMCP.PiloteAudit:Clone().Parent =
-- ReplicatedStorage ; côté CLIENT : return require(ReplicatedStorage:WaitForChild("PiloteAudit"))(_G)
-- Joue comme une personne au clavier (marche, vol), pose la caméra pour les captures, lit la console, liste les boutons et
-- mesure les images par seconde. Rien n'est injecté : ni argent, ni téléportation. Tout disparaît à l'arrêt du Play.
-- Attention : exécuter du code client remet la caméra du jeu en mode normal. Pendant une cinématique, une éclosion ou un
-- duel, n'utiliser que les captures et les touches.
return function(_G)
	local P = game.Players.LocalPlayer
	local RS = game:GetService("RunService")
	local LS = game:GetService("LogService")
	local St = game:GetService("Stats")
	local Shared = game.ReplicatedStorage.Shared
	local Layout = require(Shared.Config.Layout)
	local CL = require(Shared.Logic.CheminLumiere)

	-- ===== journal =====
	local J = { t0 = os.clock(), evts = {} }
	_G.JOURNAL = J
	_G.NOTE = function(s)
		table.insert(J.evts, string.format("%.1f %s", os.clock() - J.t0, s))
	end
	_G.SUITE = function(n) -- n dernières lignes du journal
		return table.concat(J.evts, "\n", math.max(1, #J.evts - (n or 12) + 1))
	end
	for _, a in
		{ "IntroEtape", "CarryingEgg", "Poursuite", "Monture", "EnVol", "Entrainement", "PisteNiveau", "EnDuel" }
	do
		P:GetAttributeChangedSignal(a):Connect(function()
			_G.NOTE(a .. " = " .. tostring(P:GetAttribute(a)))
		end)
	end
	_G.CONSOLE = function()
		local vus, ordre, t = {}, {}, {}
		for _, m in LS:GetLogHistory() do
			if m.messageType == Enum.MessageType.MessageError or m.messageType == Enum.MessageType.MessageWarning then
				if not vus[m.message] then
					table.insert(ordre, m.message)
				end
				vus[m.message] = (vus[m.message] or 0) + 1
			end
		end
		for _, k in ordre do
			table.insert(t, vus[k] .. "x " .. k)
		end
		return if #t > 0 then table.concat(t, "\n") else "aucune erreur ni alerte"
	end

	-- ===== déplacements =====
	local function racine()
		local c = P.Character
		return c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid")
	end
	_G.ARRET = function()
		pcall(function()
			RS:UnbindFromRenderStep("AuditMarche")
		end)
	end
	_G.MARCHER = function(points, opts)
		_G.STOPVOL()
		_G.ARRET()
		opts = opts or {}
		local i, tB, dp = 1, os.clock(), nil
		_G.ARRIVE = false
		RS:BindToRenderStep("AuditMarche", Enum.RenderPriority.Character.Value, function()
			local r, h = racine()
			if not r or not h then
				return
			end
			local c = points[i]
			if not c then
				_G.ARRET()
				P:Move(Vector3.zero, false)
				_G.ARRIVE = true
				return
			end
			local d = Vector3.new(c.X - r.Position.X, 0, c.Z - r.Position.Z)
			if d.Magnitude < (opts.rayon or 3) then
				i += 1
				return
			end
			P:Move(d.Unit, false)
			if not dp or (r.Position - dp).Magnitude > 2 then
				dp = r.Position
				tB = os.clock()
			elseif os.clock() - tB > 0.7 then
				_G.NOTE(string.format("BLOQUÉ en %.0f,%.0f vers le point %d : saut", r.Position.X, r.Position.Z, i))
				h.Jump = true
				tB = os.clock() + 0.3
			end
			local cam = workspace.CurrentCamera
			if opts.camera and cam.CameraType == Enum.CameraType.Custom then
				cam.CFrame = cam.CFrame:Lerp(
					CFrame.lookAt(r.Position - d.Unit * 13 + Vector3.new(0, 7, 0), r.Position + d.Unit * 30),
					0.12
				)
			end
		end)
	end
	local vol = game.ReplicatedStorage:FindFirstChild("EntreesVol")
	_G.STOPVOL = function()
		pcall(function()
			RS:UnbindFromRenderStep("AuditVol")
		end)
		P:Move(Vector3.zero, false)
		for _, n in { "Monter", "Descendre", "Elan" } do
			pcall(function()
				vol.VolAir[n]:Fire(false)
			end)
		end
	end
	_G.VOLER = function(points, opts) -- déjà en vol (touche F) ; passe par les mêmes actions que les touches
		_G.ARRET()
		_G.STOPVOL()
		opts = opts or {}
		_G.ARRIVE = false
		local i = 1
		RS:BindToRenderStep("AuditVol", Enum.RenderPriority.Character.Value, function()
			local r = racine()
			if not r then
				return
			end
			local c = points[i]
			if not c then
				_G.STOPVOL()
				_G.ARRIVE = true
				return
			end
			local d = c - r.Position
			if d.Magnitude < (opts.rayon or 6) then
				i += 1
				return
			end
			local h = Vector3.new(d.X, 0, d.Z)
			P:Move(if h.Magnitude > 1 then h.Unit * math.min(1, h.Magnitude / 6) else Vector3.zero, false)
			vol.VolAir.Monter:Fire(d.Y > 1.5) -- à redire à chaque image, sinon l'action retombe
			vol.VolAir.Descendre:Fire(d.Y < -1.5)
			vol.VolAir.Elan:Fire(opts.elan == true)
			local cam = workspace.CurrentCamera
			if opts.camera ~= false and cam.CameraType == Enum.CameraType.Custom and h.Magnitude > 2 then
				cam.CFrame = cam.CFrame:Lerp(
					CFrame.lookAt(r.Position - h.Unit * 22 + Vector3.new(0, 8, 0), r.Position + h.Unit * 30),
					0.1
				)
			end
		end)
	end
	-- vol jusqu'à un point en anticipant l'inertie de la monture (sinon elle dépasse d'une trentaine de studs)
	local entrees = game.ReplicatedStorage:WaitForChild("EntreesVol", 10)
	_G.PLANER = function(cible: Vector3, duree: number?)
		local h = P.Character.HumanoidRootPart
		_G.STOPVOL()
		local t0, calme = os.clock(), 0
		RS:BindToRenderStep("AuditPlaner", Enum.RenderPriority.Character.Value, function(dt)
			local v, d = h.AssemblyLinearVelocity, cible - h.Position
			local voulu = Vector3.new(d.X - v.X * 1.1, 0, d.Z - v.Z * 1.1)
			P:Move(
				if voulu.Magnitude > 0.8 then voulu.Unit * math.min(1, voulu.Magnitude / 10) else Vector3.zero,
				false
			)
			entrees.VolAir.Monter:Fire(d.Y > 1.5)
			entrees.VolAir.Descendre:Fire(d.Y < -1.5)
			calme = if Vector3.new(d.X, 0, d.Z).Magnitude < 3.5 and v.Magnitude < 5 then calme + dt else 0
		end)
		while os.clock() - t0 < (duree or 20) and calme < 0.4 do
			task.wait()
		end
		RS:UnbindFromRenderStep("AuditPlaner")
		P:Move(Vector3.zero, false)
		entrees.VolAir.Monter:Fire(false)
		entrees.VolAir.Descendre:Fire(false)
	end
	_G.DECOLLER = function()
		if P:GetAttribute("Monture") == nil then
			game.ReplicatedStorage.Remotes.ToggleMount:FireServer()
			task.wait(1.4)
		end
		entrees.VolSol.Decoller:Fire(true)
		task.wait(0.15)
		entrees.VolSol.Decoller:Fire(false)
		task.wait(2.2)
	end
	_G.POSER = function()
		entrees.VolAir.Atterrir:Fire(true)
		task.wait(0.15)
		entrees.VolAir.Atterrir:Fire(false)
		local t0 = os.clock()
		while P:GetAttribute("EnVol") and os.clock() - t0 < 12 do
			task.wait(0.1)
		end
	end
	_G.ATTENDRE = function(s) -- attend l'arrivée, s secondes au plus
		local t = os.clock()
		while os.clock() - t < (s or 20) and not _G.ARRIVE do
			task.wait(0.05)
		end
		local r = racine()
		return string.format(
			"%s en %.1f s, position %s",
			if _G.ARRIVE then "arrivé" else "PAS ARRIVÉ",
			os.clock() - t,
			tostring(r and r.Position)
		)
	end
	-- repère de la base (x, z locaux → monde) et points de passage du chemin de lumière du jeu
	_G.REPERES = function(x, z)
		local p = (Layout.Bases[P:GetAttribute("BaseIndex") or 1] * CFrame.new(x, 0, z)).Position
		return { x = p.X, z = p.Z }
	end
	_G.V = function(l)
		local t = {}
		for _, p in l do
			table.insert(t, Vector3.new(p.x, 0, p.z))
		end
		return t
	end
	_G.AU_NID = function(x, z)
		_G.MARCHER(_G.V(CL.versNid(_G.REPERES, { x = x, z = z })), { rayon = 3 })
	end
	_G.A_LA_BASE = function()
		local l = Layout.incubatorLocal(1)
		_G.MARCHER(_G.V(CL.versBase(_G.REPERES, _G.REPERES(l.X, l.Z))), { rayon = 3 })
	end

	-- ===== caméra et captures =====
	_G.CAM = function(pos, vers) -- caméra RÉELLE (le niveau de détail des biomes la suit) ; sans argument : rendue au jeu
		pcall(function()
			RS:UnbindFromRenderStep("AuditCam")
		end)
		if not pos then
			return
		end
		local cf = CFrame.lookAt(pos, vers)
		-- Focus juste devant la caméra : VueDegagee le prend pour le joueur, et efface tout ce qui se trouve entre la caméra et
		-- lui. Placé sur le point visé (jusqu'au lot 25), il rendait transparent tout le décor des premiers plans.
		local devant = cf * CFrame.new(0, 0, -1)
		RS:BindToRenderStep("AuditCam", Enum.RenderPriority.Last.Value, function()
			workspace.CurrentCamera.CFrame = cf
			workspace.CurrentCamera.Focus = devant
		end)
	end
	_G.DERRIERE = function(recul, haut) -- suit le joueur de dos
		_G.CAM()
		RS:BindToRenderStep("AuditCam", Enum.RenderPriority.Last.Value, function()
			local r = racine()
			if not r then
				return
			end
			local f = Vector3.new(r.CFrame.LookVector.X, 0, r.CFrame.LookVector.Z)
			if f.Magnitude < 0.1 then
				return
			end
			local but = r.Position + Vector3.new(0, 3, 0)
			local c = workspace.CurrentCamera
			c.CFrame = c.CFrame:Lerp(CFrame.lookAt(but - f.Unit * recul + Vector3.new(0, haut, 0), but), 0.25)
		end)
	end
	local caches = {}
	_G.HUDOFF = function(off)
		if off then
			for _, g in P.PlayerGui:GetChildren() do
				if g:IsA("ScreenGui") and g.Enabled then
					g.Enabled = false
					table.insert(caches, g)
				end
			end
		else
			for _, g in caches do
				g.Enabled = true
			end
			table.clear(caches)
		end
	end
	_G.VUE = function(i, piton) -- vue type d'un biome (ou de son nid perché) ; attendre 2 s : niveau de détail
		local zc = -200 - (i - 0.5) * 260
		if piton then
			_G.CAM(Vector3.new(14, 24, zc + 52), Vector3.new(74, 18, zc + 96))
		else
			_G.CAM(Vector3.new(-20, 26, zc + 124), Vector3.new(5, 8, zc))
		end
		task.wait(2.2)
	end

	-- pièces dont la boîte est traversée par un rayon, de la plus proche à la plus lointaine (décors sans collision compris)
	_G.RAYON = function(origine, vers, maxTaille)
		local dir, l = vers - origine, {}
		for _, p in workspace:GetDescendants() do
			if p:IsA("BasePart") and p.Transparency < 1 and p.Size.Magnitude < (maxTaille or 1e9) then
				local o, d = p.CFrame:PointToObjectSpace(origine), p.CFrame:VectorToObjectSpace(dir)
				local t0, t1 = 0, 1
				for _, a in { "X", "Y", "Z" } do
					local m = (p.Size :: any)[a] / 2
					local oa, da = (o :: any)[a], (d :: any)[a]
					if math.abs(da) < 1e-6 then
						if math.abs(oa) > m then
							t1 = -1
						end
					else
						local x, y = (-m - oa) / da, (m - oa) / da
						t0, t1 = math.max(t0, math.min(x, y)), math.min(t1, math.max(x, y))
					end
				end
				if t0 <= t1 then
					table.insert(l, { t0 * dir.Magnitude, p })
				end
			end
		end
		table.sort(l, function(a, b)
			return a[1] < b[1]
		end)
		local t = {}
		for i = 1, math.min(12, #l) do
			local p = l[i][2]
			table.insert(
				t,
				string.format(
					"%.0f studs : %s (%.0f×%.0f×%.0f)",
					l[i][1],
					p:GetFullName(),
					p.Size.X,
					p.Size.Y,
					p.Size.Z
				)
			)
		end
		return table.concat(t, "\n")
	end
	_G.DESSOUS = function(px, py, maxTaille) -- pièces sous un point de l'image (coordonnées de la capture)
		local r = workspace.CurrentCamera:ViewportPointToRay(px, py)
		return _G.RAYON(r.Origin, r.Origin + r.Direction * 1200, maxTaille)
	end

	-- ===== interfaces =====
	_G.BOUTONS = function(filtre)
		local out = {}
		for _, d in P.PlayerGui:GetDescendants() do
			if d:IsA("GuiButton") and d.Visible and d.AbsoluteSize.X > 14 then
				local vis, a = true, d.Parent
				while a and a:IsA("GuiObject") do
					if not a.Visible then
						vis = false
						break
					end
					a = a.Parent
				end
				if vis and a and a:IsA("ScreenGui") and a.Enabled then
					local txt = {}
					for _, l in d:GetDescendants() do
						if l:IsA("TextLabel") and l.Text ~= "" then
							table.insert(txt, l.Text)
						end
					end
					if d:IsA("TextButton") and d.Text ~= "" then
						table.insert(txt, d.Text)
					end
					local p, t = d.AbsolutePosition, d.AbsoluteSize
					local l = string.format(
						"%s/%s c=(%d,%d) %dx%d [%s]",
						a.Name,
						d.Name,
						p.X + t.X / 2,
						p.Y + t.Y / 2,
						t.X,
						t.Y,
						table.concat(txt, " · ")
					)
					if not filtre or l:find(filtre) then
						table.insert(out, l)
					end
				end
			end
		end
		return table.concat(out, "\n")
	end

	-- ===== performances (Studio affiché uniquement) =====
	local function lire(k)
		local ok, v = pcall(function()
			return (St :: any)[k]
		end)
		return ok and tonumber(v) or nil
	end
	_G.MESURE = function(duree)
		local n, t0, pire = 0, os.clock(), 0
		local cpu, gpu, k = 0, 0, 0
		local c = RS.RenderStepped:Connect(function(dt)
			n += 1
			pire = math.max(pire, dt)
			local a, b = lire("RenderCPUFrameTime"), lire("RenderGPUFrameTime")
			if a and b then
				cpu += a
				gpu += b
				k += 1
			end
		end)
		task.wait(duree or 4)
		c:Disconnect()
		return string.format(
			"%.1f img/s · cpu %.2f ms · gpu %.2f ms · pire image %.0f ms · dessins %s · triangles %s · mémoire %.0f Mo",
			n / (os.clock() - t0),
			cpu / math.max(1, k),
			gpu / math.max(1, k),
			pire * 1000,
			tostring(lire("SceneDrawcallCount")),
			tostring(lire("SceneTriangleCount")),
			St:GetTotalMemoryUsageMb()
		)
	end

	local r = racine()
	return string.format(
		"pilote prêt · base %s · étape %s · position %s · heure %.1f · cycle %.0f/360\n%s",
		tostring(P:GetAttribute("BaseIndex")),
		tostring(P:GetAttribute("IntroEtape")),
		tostring(r and r.Position),
		game.Lighting.ClockTime,
		workspace:GetServerTimeNow() % 360,
		_G.CONSOLE()
	)
end
