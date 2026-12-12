--!strict
-- Remplit les 4 panneaux de classement du village (CQ V4 : panneaux lisibles).
-- PROVISOIRE : classement des joueurs PRÉSENTS sur le serveur (top 5), rafraîchi toutes les 10 s.
-- Le classement global (OrderedDataStore, saisons) reste prévu en phase 10 ; aucun classement de dépenses.

local Players = game:GetService("Players")

local Session = require(script.Parent.Session)
local WorldBuilder = require(script.Parent.Parent.World.WorldBuilder)

local LeaderboardService = {}

local function short(n: number): string
	local units = { "", "K", "M", "B", "T", "Qa", "Qi" }
	local i = 1
	while n >= 1000 and i < #units do
		n /= 1000
		i += 1
	end
	return if i == 1 then tostring(math.floor(n)) else ("%.1f%s"):format(n, units[i])
end

local function count(t: { [any]: any }?): number
	local n = 0
	for _ in (t or {}) :: { [any]: any } do
		n += 1
	end
	return n
end

-- titre du panneau -> valeur d'un profil
local METRICS: { [string]: (profile: { [string]: any }) -> number } = {
	["Meilleurs récolteurs"] = function(p)
		return p.totalEarned or 0
	end,
	["Richesse"] = function(p)
		return p.money or 0
	end,
	["Collection"] = function(p)
		return count(p.index and p.index.dragons)
	end,
	["Rebirth"] = function(p)
		return p.rebirths or 0
	end,
}

local function refresh()
	local village = WorldBuilder.Village
	if not village then
		return
	end
	for _, board in village:GetChildren() do
		local title = board:GetAttribute("Leaderboard") :: string?
		local metric = title and METRICS[title]
		local gui = board:FindFirstChild("Ecran")
		if not metric or not gui then
			continue
		end
		local rows = {}
		for _, player in Players:GetPlayers() do
			local profile = Session.profile(player)
			-- Admin (phase 9) : un profil ayant reçu un don de l'Admin ne figure jamais dans les classements publics
			if profile and not profile.adminGranted then
				table.insert(rows, { name = player.DisplayName, value = metric(profile) })
			end
		end
		table.sort(rows, function(a, b)
			return a.value > b.value
		end)
		for r = 1, 5 do
			local label = gui:FindFirstChild("Ligne" .. r) :: TextLabel?
			if label then
				local row = rows[r]
				label.Text = if row
					then ("%d. %s  ·  %s"):format(r, row.name, short(row.value))
					else ("%d.  —"):format(r)
			end
		end
	end
end

function LeaderboardService.start()
	task.spawn(function()
		while true do
			pcall(refresh)
			task.wait(10)
		end
	end)
end

LeaderboardService.refresh = refresh
return LeaderboardService
