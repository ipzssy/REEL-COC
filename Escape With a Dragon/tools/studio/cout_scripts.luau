-- Coût des SCRIPTS du client, script par script (contexte Server, pendant un Play, après pilote_audit).
-- Ce n'est PAS une mesure d'images par seconde : le rendu n'est pas compté. Valable aussi quand Studio est réduit.
-- `SECONDES` de relevé ; le total et chaque script sont donnés en millisecondes par image.
local SECONDES = 10

local SPS = game:GetService("ScriptProfilerService")
local joueur = game.Players:GetPlayers()[1]

-- nombre d'images pendant le relevé : compté par le moteur au même moment
local recu: string? = nil
local ecoute = SPS.OnNewData:Connect(function(pl, json)
	if pl then
		recu = json
	end
end)
SPS:ClientStart(joueur, 1000)
local debut = os.clock()
task.wait(SECONDES)
SPS:ClientRequestData(joueur)
local duree = os.clock() - debut
local limite = os.clock() + 20
while not recu and os.clock() < limite do
	task.wait(0.1)
end
SPS:ClientStop(joueur)
ecoute:Disconnect()
if not recu then
	return "aucune donnée reçue"
end

local d = SPS:DeserializeJSON(recu)
local parScript: { [string]: number } = {}
local total = 0
-- le temps du moteur appelé par un script (« [C] ») est compté dans ce script
local function parcourir(id: number, source: string)
	local n = d.Nodes[id]
	if not n then
		return
	end
	local t = n.Duration or 0
	total += t
	parScript[source] = (parScript[source] or 0) + t
	for f, enfant in n.Children or {} do
		local fn = d.Functions[tonumber(f)]
		local s = fn and fn.Source
		parcourir(enfant, if s and s ~= "" and s ~= "[C]" then s:match("([^%.]+)$") or s else source)
	end
end
for _, c in d.Categories do
	parcourir(c.NodeId, "(moteur)")
end

local liste = {}
for s, t in parScript do
	table.insert(liste, { s, t })
end
table.sort(liste, function(a, b)
	return a[2] > b[2]
end)
local L = { string.format("%.1f s de relevé ; %.1f ms de scripts par seconde", duree, total * 1000 / duree) }
for i = 1, math.min(18, #liste) do
	table.insert(L, string.format("%-22s %.2f ms/s", liste[i][1], liste[i][2] * 1000 / duree))
end
return (table.concat(L, "\n"):gsub(joueur.Name, "JOUEUR"))
