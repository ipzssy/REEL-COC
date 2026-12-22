-- Empreintes des scripts présents dans Studio (mode Édition), à comparer avec tools/studio/empreintes_depot.py :
-- même TOTAL = même code, à l'octet près. Ne modifie rien. DETAIL = true : une ligne par script.
local DETAIL = false

local function h(s: string): number
	local b = buffer.fromstring(s)
	local x = 7
	for i = 0, buffer.len(b) - 1 do
		x = (x * 31 + buffer.readu8(b, i)) % 1000000007
	end
	return x
end

local lignes: { string } = {}
local racines = {
	game:GetService("ReplicatedStorage"):FindFirstChild("Shared"),
	game:GetService("ServerScriptService"):FindFirstChild("Server"),
	game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts"),
}
for _, r in racines do
	for _, s in (r :: Instance):GetDescendants() do
		if s:IsA("LuaSourceContainer") and not s:FindFirstAncestor("Data") then
			local source = (s :: any).Source
			table.insert(lignes, `{s:GetFullName()}\t{#source}\t{h(source)}`)
			if #lignes % 25 == 0 then
				task.wait()
			end
		end
	end
end
table.sort(lignes)
return `{#lignes} scripts · TOTAL {h(table.concat(lignes, "\n"))}`
	.. (if DETAIL then "\n" .. table.concat(lignes, "\n") else "")
