-- Régie d'une séance filmée dans Studio affiché (Lot 24) : partie du serveur. À ranger dans
-- ServerStorage.EssaisMCP.RegieServeur, jamais dans src/ : elle ne part pas dans le jeu.
return function(_G)
	local p
	repeat
		p = game.Players:GetPlayers()[1]
		task.wait(0.1)
	until p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
	for _, nom in { "PiloteAudit", "PiloteInterface", "Regie", "Parcours" } do
		local m = game.ServerStorage.EssaisMCP:FindFirstChild(nom)
		if m and not game.ReplicatedStorage:FindFirstChild(nom) then
			m:Clone().Parent = game.ReplicatedStorage
		end
	end
	_G.H = function(...)
		return game.ServerStorage.StudioTest:Invoke(...)
	end
	_G.SUIVI = {}
	if not game.ReplicatedStorage:FindFirstChild("EssaiRegie") then
		local f = Instance.new("Folder")
		f.Name = "EssaiRegie"
		local a = Instance.new("RemoteEvent")
		a.Name = "Aller"
		a.Parent = f
		local j = Instance.new("RemoteEvent")
		j.Name = "Suivi"
		j.Parent = f
		local c = Instance.new("RemoteFunction")
		c.Name = "Crochet"
		c.Parent = f
		a.OnServerEvent:Connect(function(q, pos, vers)
			q.Character:PivotTo(CFrame.lookAt(pos, vers))
		end)
		j.OnServerEvent:Connect(function(_, l)
			table.insert(_G.SUIVI, l)
		end)
		c.OnServerInvoke = function(_, nom, ...)
			if nom == "rebirths" then
				local b, n = ...
				workspace.Monde["Base" .. b]:SetAttribute("Rebirths", n)
				return "ok"
			end
			return game.ServerStorage.StudioTest:Invoke(nom, ...)
		end
		f.Parent = game.ReplicatedStorage
	end
	_G.LIRE = function(n)
		return ((table.concat(_G.SUIVI, "\n", math.max(1, #_G.SUIVI - (n or 12) + 1))):gsub(p.Name, "JOUEUR"))
	end
	-- attend une ligne du suivi (texte simple), s secondes au plus
	_G.JUSQUA = function(texte, s, n)
		local t, d = os.clock(), _G.VU or 0
		repeat
			for i = d + 1, #_G.SUIVI do
				if _G.SUIVI[i]:find(texte, 1, true) then
					_G.VU = i
					return "OK " .. _G.LIRE(n or 6)
				end
			end
			task.wait(0.05)
		until os.clock() - t > (s or 60)
		return "PAS VU « " .. texte .. " » : " .. _G.LIRE(n or 6)
	end
	return ("serveur prêt, cycle %d"):format(workspace:GetServerTimeNow() % 360)
end
