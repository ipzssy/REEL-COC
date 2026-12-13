-- Outil d'aperçu (tools/preview/apercu.sh). Exécute WorldBuilder.build() hors Studio et exporte les pièces en JSON (aperçu visuel uniquement).
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local serde = require("@lune/serde")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local placePath, outPath = process.args[1], process.args[2]
roblox.implementMethod("Instance", "WaitForChild", function(self, name)
	return self:FindFirstChild(name)
end)
local game = roblox.deserializePlace(fs.readFile(placePath))

-- Random minimal (LCG déterministe)
local Random = {}
Random.__index = Random
function Random.new(seed)
	return setmetatable({ s = seed or 1 }, Random)
end
function Random:NextNumber(a, b)
	self.s = (self.s * 1103515245 + 12345) % 2147483648
	local f = self.s / 2147483648
	return (a or 0) + f * ((b or 1) - (a or 0))
end
function Random:NextInteger(a, b)
	return math.floor(self:NextNumber(a, b + 1))
end

local cache = {}
local function makeEnv(scriptInst)
	local env = setmetatable({}, {
		__index = function(_, k)
			local v = roblox[k]
			if v ~= nil then
				return v
			end
			return _G[k] or getfenv(0)[k]
		end,
	})
	for k, v in roblox do
		env[k] = v
	end
	for _, k in
		{
			"math",
			"string",
			"table",
			"print",
			"pairs",
			"ipairs",
			"tostring",
			"tonumber",
			"type",
			"setmetatable",
			"getmetatable",
			"pcall",
			"xpcall",
			"error",
			"select",
			"next",
			"rawget",
			"rawset",
			"assert",
			"utf8",
			"bit32",
			"os",
			"buffer",
			"unpack",
		}
	do
		env[k] = _G[k] or getfenv(1)[k]
	end
	env.game = game
	env.workspace = game.Workspace
	env.script = scriptInst
	env.Random = Random
	env.typeof = roblox.typeof or typeof
	env.task = {
		spawn = function(f, ...) end,
		delay = function() end,
		wait = function()
			return 0
		end,
		defer = function() end,
	}
	env.require = function(m)
		if cache[m] then
			return cache[m]
		end
		local fn = luau.load(luau.compile(m.Source), { debugName = m:GetFullName(), environment = makeEnv(m) })
		local r = fn()
		cache[m] = r
		return r
	end
	return env
end

local server = game:GetService("ServerScriptService"):FindFirstChild("Server", true)
local wbModule = server:FindFirstChild("WorldBuilder", true)
local WB = makeEnv(wbModule).require(wbModule)
WB.build()

local parts = {}
for _, d in game.Workspace:GetDescendants() do
	if d:IsA("BasePart") and d.Transparency < 0.95 then
		local cf = d.CFrame
		local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cf:GetComponents()
		local shape = if d.ClassName == "WedgePart"
			then "Wedge"
			elseif d.ClassName == "Part" then d.Shape.Name
			else "Block"
		table.insert(parts, {
			n = d.Name,
			s = shape,
			sz = { d.Size.X, d.Size.Y, d.Size.Z },
			p = { x, y, z },
			r = { r00, r01, r02, r10, r11, r12, r20, r21, r22 },
			c = { d.Color.R, d.Color.G, d.Color.B },
			t = d.Transparency,
			m = d.Material.Name,
		})
	end
end
fs.writeFile(outPath, serde.encode("json", parts))
print(#parts, "pièces exportées")
