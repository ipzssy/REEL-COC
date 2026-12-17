-- Structures flottantes du village et des bases, HORS Studio (V253, 2026-12-17).
-- Usage : `lune run tests/run.luau` (produit build/test_base_reference.rbxlx), puis
--         `lune run tools/structures_flottantes.luau`   (n'appelle pas rojo build lui-même).
-- Construit le vrai WorldBuilder comme tests/basereference.spec.luau (DataModel émulé par Lune), puis :
--   1. regroupe les pièces visibles qui se touchent (boîtes englobantes élargies de 0,3 stud) en ensembles ;
--   2. un ensemble est « posé » si une de ses pièces descend au sol (y <= SOL + 0,6) ou touche le sol du village / d'une
--      base (pièces nommées Sol*, Place, Allee*, Pelouse*...) ;
--   3. liste les ensembles NON posés, sauf ce qui est volontairement suspendu (VOULUS ci-dessous).
-- Limite : les boîtes englobantes surestiment les contacts (boules, cylindres, pièces tournées) : un objet peut être
-- jugé posé alors qu'il frôle seulement son voisin. Compléter par tools/studio/structures_flottantes.luau (lancers de
-- rayons réels dans Studio). Les 12 biomes ne sont PAS analysés (dossier ZoneSauvage, hors périmètre).
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local PLACE = "build/test_base_reference.rbxlx"
local SOL = 0.6
local MARGE = 0.3
-- éléments volontairement en l'air (noms de pièces ou d'ancêtres) : vortex et sa tornade, cristaux magiques,
-- lanternes à chaîne, bannières, enseignes accrochées, oiseaux, nuages, étincelles
local VOULUS = {
	"Vortex",
	"Tornade",
	"Anneau",
	"Cristal",
	"Flottant",
	"Nuage",
	"Oiseau",
	"Etincelle",
	"Lucioles",
	"Runes",
	"Halo",
	"Chaine",
	"Barriere",
	"Limites",
	"Ciel",
}

local function lookAtCorrect(at, cible, haut)
	haut = haut or roblox.Vector3.new(0, 1, 0)
	local look = (cible - at).Unit
	local right = look:Cross(haut).Unit
	return roblox.CFrame.fromMatrix(at, right, right:Cross(look), -look)
end
local CFrameFix = setmetatable({ lookAt = lookAtCorrect }, { __index = roblox.CFrame })

assert(fs.isFile(PLACE), PLACE .. " absent : lancer d'abord `lune run tests/run.luau`")
roblox.implementMethod("Instance", "WaitForChild", function(self, name)
	return self:FindFirstChild(name)
end)
local signal = {
	Connect = function()
		return { Disconnect = function() end }
	end,
}
for _, m in { "GetPropertyChangedSignal", "GetAttributeChangedSignal" } do
	roblox.implementMethod("Instance", m, function()
		return signal
	end)
end
for _, m in { "FillBlock", "FillBall", "FillCylinder", "FillWedge", "FillRegion", "Clear", "WriteVoxels" } do
	pcall(roblox.implementMethod, "Terrain", m, function() end)
end
local game = roblox.deserializePlace(fs.readFile(PLACE))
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
pcall(makeEnv(wb).require(wb).build) -- les biomes échouent hors Studio : village et bases sont construits avant

local Vector3 = roblox.Vector3
local function aabb(p)
	local _, _, _, r00, r01, r02, r10, r11, r12, r20, r21, r22 = p.CFrame:GetComponents()
	local h = p.Size / 2
	local e = Vector3.new(
		math.abs(r00) * h.X + math.abs(r01) * h.Y + math.abs(r02) * h.Z,
		math.abs(r10) * h.X + math.abs(r11) * h.Y + math.abs(r12) * h.Z,
		math.abs(r20) * h.X + math.abs(r21) * h.Y + math.abs(r22) * h.Z
	)
	local c = p.CFrame.Position
	return c - e, c + e
end
local function voulu(p): boolean
	local o = p
	while o and o ~= game.Workspace do
		for _, v in VOULUS do
			if string.find(o.Name, v, 1, true) then
				return true
			end
		end
		o = o.Parent
	end
	return false
end

local monde = game.Workspace:FindFirstChild("Monde")
assert(monde, "Monde non construit")
local dossiers = { monde:FindFirstChild("Village") }
for i = 1, 4 do
	table.insert(dossiers, monde:FindFirstChild("Base" .. i))
end
local total = 0
for _, dossier in dossiers do
	if not dossier then
		continue
	end
	local P, mn, mx = {}, {}, {}
	for _, d in dossier:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			table.insert(P, d)
			local a, b = aabb(d)
			mn[#P], mx[#P] = a - Vector3.new(MARGE, MARGE, MARGE), b + Vector3.new(MARGE, MARGE, MARGE)
		end
	end
	-- grille 3D grossière pour éviter n²
	local CASE = 16
	local grille = {}
	local function cles(i)
		local l = {}
		for x = math.floor(mn[i].X / CASE), math.floor(mx[i].X / CASE) do
			for z = math.floor(mn[i].Z / CASE), math.floor(mx[i].Z / CASE) do
				table.insert(l, x .. ":" .. z)
			end
		end
		return l
	end
	for i = 1, #P do
		for _, k in cles(i) do
			grille[k] = grille[k] or {}
			table.insert(grille[k], i)
		end
	end
	local parent = {}
	for i = 1, #P do
		parent[i] = i
	end
	local function racine(i)
		while parent[i] ~= i do
			parent[i] = parent[parent[i]]
			i = parent[i]
		end
		return i
	end
	for i = 1, #P do
		for _, k in cles(i) do
			for _, j in grille[k] do
				if j > i then
					local a1, b1, a2, b2 = mn[i], mx[i], mn[j], mx[j]
					if
						a1.X <= b2.X
						and a2.X <= b1.X
						and a1.Y <= b2.Y
						and a2.Y <= b1.Y
						and a1.Z <= b2.Z
						and a2.Z <= b1.Z
					then
						parent[racine(i)] = racine(j)
					end
				end
			end
		end
	end
	local groupes = {}
	for i = 1, #P do
		local r = racine(i)
		groupes[r] = groupes[r] or {}
		table.insert(groupes[r], i)
	end
	local trouves = {}
	for _, g in groupes do
		local pose, tousVoulus, bas, noms = false, true, math.huge, {}
		for _, i in g do
			local p = P[i]
			if mn[i].Y + MARGE <= SOL or string.match(p.Name, "^Sol") then
				pose = true
			end
			if not voulu(p) then
				tousVoulus = false
			end
			bas = math.min(bas, mn[i].Y + MARGE)
			noms[p.Parent.Name .. "." .. p.Name] = true
		end
		if not pose and not tousVoulus then
			local l = {}
			for n in noms do
				table.insert(l, n)
			end
			table.sort(l)
			local c = P[g[1]].CFrame.Position
			table.insert(
				trouves,
				string.format(
					"  %3d pièce(s), bas à y = %.1f, vers (%.0f, %.0f, %.0f) : %s",
					#g,
					bas,
					c.X,
					c.Y,
					c.Z,
					table.concat(l, ", ", 1, math.min(#l, 6)) .. (if #l > 6 then ", …" else "")
				)
			)
		end
	end
	total += #trouves
	print(`{dossier.Name} : {#P} pièces visibles, {#trouves} ensemble(s) sans appui`)
	table.sort(trouves)
	for _, t in trouves do
		print(t)
	end
end
print(`TOTAL : {total} ensemble(s) sans appui (hors éléments volontairement suspendus)`)

-- Mode strict (`lune run tools/structures_flottantes.luau strict`) : pièce par pièce, ce qui n'a RIEN SOUS ELLE
-- (aucune pièce dont l'emprise couvre le milieu du dessous et dont le haut arrive au bas de la pièce, à 0,35 près).
-- Signale aussi ce qui est accroché de côté (enseignes, fenêtres, lierre) : liste à relire, pas une erreur.
local process = require("@lune/process")
if process.args[1] == "strict" then
	for _, dossier in dossiers do
		local P, mn, mx = {}, {}, {}
		for _, d in dossier:GetDescendants() do
			if d:IsA("BasePart") and d.Transparency < 1 then
				table.insert(P, d)
				mn[#P], mx[#P] = aabb(d)
			end
		end
		local l = {}
		for i, p in P do
			if mn[i].Y <= SOL or voulu(p) then
				continue
			end
			local c, e = (mn[i] + mx[i]) / 2, (mx[i] - mn[i]) * 0.25
			local appui = false
			for j = 1, #P do
				if
					j ~= i
					and mn[j].X <= c.X + e.X
					and mx[j].X >= c.X - e.X
					and mn[j].Z <= c.Z + e.Z
					and mx[j].Z >= c.Z - e.Z
					and mn[j].Y < mn[i].Y + 0.05
					and mx[j].Y >= mn[i].Y - 0.35
				then
					appui = true
					break
				end
			end
			if not appui then
				table.insert(l, string.format("  %s.%s  bas y = %.2f", p.Parent.Name, p.Name, mn[i].Y))
			end
		end
		table.sort(l)
		print(`[strict] {dossier.Name} : {#l} pièce(s) sans rien dessous`)
		for _, t in l do
			print(t)
		end
	end
end
