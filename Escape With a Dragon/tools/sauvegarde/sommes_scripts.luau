-- Somme de contrôle de chaque script d'une construction Rojo (.rbxlx), pour comparer avec Studio.
-- Usage : lune run tools/sauvegarde/sommes_scripts.luau <build.rbxlx>
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local process = require("@lune/process")
local game = roblox.deserializePlace(fs.readFile(process.args[1]))
local rows = {}
for _, d in game:GetDescendants() do
	if d:IsA("LuaSourceContainer") then
		local s = d.Source:gsub("\r", "")
		local h = 0
		for k = 1, #s do
			h = (h * 31 + string.byte(s, k)) % 2147483647
		end
		table.insert(rows, d:GetFullName() .. "=" .. h)
	end
end
table.sort(rows)
print(table.concat(rows, "\n"))
