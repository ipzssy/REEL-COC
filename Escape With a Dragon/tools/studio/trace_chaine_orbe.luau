-- À coller dans la barre de commande de Studio PENDANT un test Play (côté Serveur).
-- Journalise la chaîne d'orbe de chaque base pendant 90 s : apparition/disparition des orbes (dossier Monde.BaseN.Orbes)
-- et variations de l'argent des joueurs (leaderstats.Argent). Sert de preuve écrite à côté de la vidéo.
local Players = game:GetService("Players")
local t0 = os.clock()
local conns = {}
local function log(fmt, ...)
	print(("[chaine %.1fs] " .. fmt):format(os.clock() - t0, ...))
end
for _, base in workspace:WaitForChild("Monde"):GetChildren() do
	if base.Name:match("^Base%d$") then
		local function watch(folder)
			table.insert(
				conns,
				folder.ChildAdded:Connect(function(o)
					log("%s : orbe créée (%s)", base.Name, o.Name)
				end)
			)
			table.insert(
				conns,
				folder.ChildRemoved:Connect(function(o)
					log("%s : orbe retirée (%s)", base.Name, o.Name)
				end)
			)
		end
		local f = base:FindFirstChild("Orbes")
		if f then
			watch(f)
		end
		table.insert(
			conns,
			base.ChildAdded:Connect(function(c)
				if c.Name == "Orbes" then
					watch(c)
				end
			end)
		)
	end
end
for _, p in Players:GetPlayers() do
	local ls = p:FindFirstChild("leaderstats")
	local a = ls and ls:FindFirstChild("Argent")
	if a then
		local last = a.Value
		table.insert(
			conns,
			a.Changed:Connect(function(v)
				log("%s : argent %d -> %d (%+d)", p.Name, last, v, v - last)
				last = v
			end)
		)
	end
end
task.delay(90, function()
	for _, c in conns do
		c:Disconnect()
	end
	log("fin de la trace")
end)
log("trace démarrée (90 s)")
