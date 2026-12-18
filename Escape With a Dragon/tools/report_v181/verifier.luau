-- Lecture seule : état des 4 scripts dans la place ouverte
local function empreinte(s)
	s = string.gsub(s, "\r", "")
	local h = 0
	for i = 1, #s do
		h = (h * 131 + string.byte(s, i)) % 1000000007
	end
	return #s, h
end

local res = {}
do
	local ok, s = pcall(function()
		return game.ReplicatedStorage.Shared.Logic.ProgressionInfo.Source
	end)
	if not ok then
		table.insert(res, "ProgressionInfo : INTROUVABLE")
	else
		local l, h = empreinte(s)
		local etat = if l == 2893 and h == 944355055
			then "version v181 (à reporter)"
			elseif l == 3425 and h == 759262966 then "déjà à jour"
			else ("INCONNU (" .. l .. " octets)")
		table.insert(res, "ProgressionInfo : " .. etat)
	end
end
do
	local ok, s = pcall(function()
		return game.StarterPlayer.StarterPlayerScripts.Client.Controllers.RisqueOeuf.Source
	end)
	if not ok then
		table.insert(res, "RisqueOeuf : INTROUVABLE")
	else
		local l, h = empreinte(s)
		local etat = if l == 2775 and h == 450406396
			then "version v181 (à reporter)"
			elseif l == 2868 and h == 20887583 then "déjà à jour"
			else ("INCONNU (" .. l .. " octets)")
		table.insert(res, "RisqueOeuf : " .. etat)
	end
end
do
	local ok, s = pcall(function()
		return game.StarterPlayer.StarterPlayerScripts.Client.UI.Ecrans.Ameliorations.Source
	end)
	if not ok then
		table.insert(res, "Ameliorations : INTROUVABLE")
	else
		local l, h = empreinte(s)
		local etat = if l == 11130 and h == 161630690
			then "version v181 (à reporter)"
			elseif l == 11262 and h == 563856235 then "déjà à jour"
			else ("INCONNU (" .. l .. " octets)")
		table.insert(res, "Ameliorations : " .. etat)
	end
end
do
	local ok, s = pcall(function()
		return game.ServerScriptService.Server.StudioTestHook.Source
	end)
	if not ok then
		table.insert(res, "StudioTestHook : INTROUVABLE")
	else
		local l, h = empreinte(s)
		local etat = if l == 37405 and h == 243902441
			then "version v181 (à reporter)"
			elseif l == 43294 and h == 787492382 then "déjà à jour"
			else ("INCONNU (" .. l .. " octets)")
		table.insert(res, "StudioTestHook : " .. etat)
	end
end
return table.concat(res, "\n")
