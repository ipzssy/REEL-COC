--!nocheck
-- Construit le VRAI WorldBuilder hors Studio (place produite par `rojo build`, DataModel émulé par Lune).
-- Partagé par tests/basereference.spec.luau et tools/vue_dessus_v312.luau (V312, 2026-12-19).
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local DEBUG_MONDE = (require("@lune/process") :: any).env.DEBUG_MONDE ~= nil

local SORTIE = "build/test_base_reference.rbxlx"

local function lookAtCorrect(at, cible, haut)
	haut = haut or roblox.Vector3.new(0, 1, 0)
	local look = (cible - at).Unit
	local right = look:Cross(haut).Unit
	return roblox.CFrame.fromMatrix(at, right, right:Cross(look), -look)
end
local CFrameFix = setmetatable({ lookAt = lookAtCorrect }, { __index = roblox.CFrame })

-- Lune refuse de poser deux fois la même méthode : une seule fois, même quand deux suites d'un paquet construisent le monde
local posees = false
local function poserMethodes()
	if posees then
		return
	end
	posees = true
	roblox.implementMethod("Instance", "WaitForChild", function(self, name)
		return self:FindFirstChild(name)
	end)
	local signal = {
		Connect = function()
			return { Disconnect = function() end }
		end,
	}
	for _, m in { "GetPropertyChangedSignal", "GetAttributeChangedSignal" } do
		roblox.implementMethod("Instance", m, function(self, nom)
			-- outils (tools/apercu/exporter.luau) : suivre un signal, par exemple les Rebirths d'une base
			return _G.SIGNAL_MONDE and _G.SIGNAL_MONDE(self, m, nom) or signal
		end)
	end
	for _, m in { "FillBlock", "FillBall", "FillCylinder", "FillWedge", "FillRegion", "Clear", "WriteVoxels" } do
		pcall(roblox.implementMethod, "Terrain", m, function() end)
	end
end

local function construire()
	if not fs.isDir("build") then
		fs.writeDir("build")
	end
	local r = process.exec("rojo", { "build", "default.project.json", "-o", SORTIE })
	assert(r.ok, "rojo build : " .. r.stderr)
	poserMethodes()
	local game = roblox.deserializePlace(fs.readFile(SORTIE))
	-- cristaux à facettes (tools/studio/install_cristaux.luau) : dans Studio seulement, donc des gabarits ici
	local parent = game:GetService("ServerStorage")
	for _, nom in { "Monde9Meshes", "Cristaux" } do
		local d = roblox.Instance.new("Folder")
		d.Name, d.Parent = nom, parent
		parent = d
	end
	for _, nom in { "Double", "Pointe" } do
		local m = roblox.Instance.new("MeshPart")
		m.Name, m.Parent = nom, parent
	end
	if _G.AVANT_MONDE then
		_G.AVANT_MONDE(game) -- tools/apercu/exporter.luau : ajoute les formes modelées par code
	end
	local Random = {}
	Random.__index = Random
	function Random.new(seed)
		return setmetatable({ s = seed or 1 }, Random)
	end
	function Random:NextNumber(a, b)
		self.s = (self.s * 1103515245 + 12345) % 2147483648
		return (a or 0) + self.s / 2147483648 * ((b or 1) - (a or 0))
	end
	function Random:NextInteger(a, b)
		return math.floor(self:NextNumber(a, b + 1))
	end
	local cache = {}
	local function makeEnv(scriptInst)
		local env = setmetatable({}, {
			__index = function(_, k)
				return roblox[k] or _G[k] or getfenv(0)[k]
			end,
		})
		for k, v in roblox do
			env[k] = v
		end
		for _, k in
			{ "math", "string", "table", "print", "pairs", "ipairs", "tostring", "tonumber", "type", "setmetatable" }
		do
			env[k] = _G[k] or getfenv(1)[k]
		end
		for _, k in { "getmetatable", "pcall", "xpcall", "error", "select", "next", "rawget", "rawset", "assert" } do
			env[k] = _G[k] or getfenv(1)[k]
		end
		for _, k in { "utf8", "bit32", "os", "buffer", "unpack" } do
			env[k] = _G[k] or getfenv(1)[k]
		end
		env.CFrame = CFrameFix
		env.game = game
		env.workspace = game.Workspace
		env.script = scriptInst
		env.Random = Random
		env.typeof = roblox.typeof or typeof
		env.task = {
			spawn = function() end,
			delay = function() end,
			defer = function() end,
			wait = function()
				return 0
			end,
		}
		env.require = function(m)
			if cache[m] == nil then
				-- deux écritures non émulées par Lune (Part.Position, CollectionService:AddTag(inst, tag))
				local src = m.Source
					:gsub("plaque%.Position", "plaque.CFrame.Position")
					:gsub("CollectionService:AddTag%(([%w_]+), ", "%1:AddTag(")
				local fn = luau.load(luau.compile(src), { debugName = m:GetFullName(), environment = makeEnv(m) })
				cache[m] = fn()
			end
			return cache[m]
		end
		return env
	end
	local server = game:GetService("ServerScriptService"):FindFirstChild("Server", true)
	local wb = server:FindFirstChild("WorldBuilder", true)
	local WB = makeEnv(wb).require(wb)
	local okB, errB = pcall(WB.build)
	if not okB and DEBUG_MONDE then
		print("WB.build :", errB)
	end
	-- les biomes (après les bases) utilisent des propriétés non émulées : seules les bases comptent ici
	local shared = game:GetService("ReplicatedStorage"):FindFirstChild("Shared", true)
	local env = makeEnv(shared)
	return game,
		env.require(shared:FindFirstChild("HabitatsVol", true)),
		env.require(shared:FindFirstChild("Layout", true)),
		env.require(shared:FindFirstChild("BaseReference", true)),
		env.require
end

return { construire = construire, CFrameFix = CFrameFix }
