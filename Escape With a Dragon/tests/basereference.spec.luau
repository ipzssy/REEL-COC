-- Cotes de CONSTRUCTION (Layout.LocalBrut, HabitatsVol.habitatBrut) : la base est réduite ensuite d un bloc (EchelleBase).
-- Base de référence V253 (Shared/Config/BaseReference, WorldBuilder.buildBaseReference) : budget et dégagements.
-- Construit le VRAI WorldBuilder hors Studio (place produite par `rojo build`, DataModel émulé par Lune) et vérifie :
--   * budget : <= 900 pièces, <= 12 lumières, aucun BillboardGui actif dans la base 1 ;
--   * rond d'apparition : aucune pièce au-dessus du sol (y > 0,6) jusqu'à 20 studs dans un rayon de 7 studs autour de
--     Layout.LocalBrut.Spawn (0, 3, -22) (point fixé pour la première expérience) ;
--   * sortie des dragons : pour chaque habitat, rien (hors verrou, lit et brindilles) dans la colonne au-dessus du lit
--     (rayon 4,5, de sol + 0,6 à sol + 6) ni devant l'ouverture (largeur 10, 10 studs au-delà du lit, même hauteur),
--     décor des autres habitats compris ;
--   * visibilité : depuis le point d'apparition et le centre de la cour, aucune grande pièce opaque (>= 2,5 studs) ne
--     coupe la ligne de vue vers chaque dragon posé (lit + 2,5 et lit + 5).
-- Limites : pas de modèles Blender (station de fusion), pas de rendu ; Lune inverse la composante Z de CFrame.lookAt
-- (bug connu) : une version correcte est injectée dans l'environnement des modules.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local SORTIE = "build/test_base_reference.rbxlx"

local function lookAtCorrect(at, cible, haut)
	haut = haut or roblox.Vector3.new(0, 1, 0)
	local look = (cible - at).Unit
	local right = look:Cross(haut).Unit
	return roblox.CFrame.fromMatrix(at, right, right:Cross(look), -look)
end
local CFrameFix = setmetatable({ lookAt = lookAtCorrect }, { __index = roblox.CFrame })

local function construire()
	if not fs.isDir("build") then
		fs.writeDir("build")
	end
	local r = process.exec("rojo", { "build", "default.project.json", "-o", SORTIE })
	assert(r.ok, "rojo build : " .. r.stderr)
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
	local game = roblox.deserializePlace(fs.readFile(SORTIE))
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
	pcall(WB.build) -- les biomes (après les bases) utilisent des propriétés non émulées : seules les bases comptent ici
	local shared = game:GetService("ReplicatedStorage"):FindFirstChild("Shared", true)
	local env = makeEnv(shared)
	return game,
		env.require(shared:FindFirstChild("HabitatsVol", true)),
		env.require(shared:FindFirstChild("Layout", true)),
		env.require(shared:FindFirstChild("BaseReference", true))
end

return function(T)
	local ok, game, HV, Layout, BaseReference = pcall(construire)
	T.ok(ok, "construction de la base hors Studio : " .. tostring(game))
	if not ok then
		return
	end
	T.ok(BaseReference.estReference(1), "la base 1 est la base de référence")
	local b1 = game.Workspace:FindFirstChild("Monde") and game.Workspace.Monde:FindFirstChild("Base1")
	T.ok(
		b1 ~= nil and b1:GetAttribute("ArchitectureReference") == true,
		"Base1 construite en architecture de référence"
	)
	if not b1 then
		return
	end
	local origin = Layout.Bases[1]
	local Vector3, CFrame = roblox.Vector3, CFrameFix

	-- 1. Budget
	local pieces, lumieres, bb = 0, 0, 0
	for _, d in b1:GetDescendants() do
		if d:IsA("BasePart") then
			pieces += 1
		elseif d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then
			lumieres += 1
		elseif d:IsA("BillboardGui") and d.Enabled then
			bb += 1
		end
	end
	T.ok(pieces <= 900, `base 1 : {pieces} pièces (<= 900)`)
	T.ok(lumieres <= 12, `base 1 : {lumieres} lumières (<= 12)`)
	T.eq(bb, 0, "base 1 : aucun BillboardGui actif")
	for _, nom in { "Collecteur", "ZoneVente", "PanneauAmeliorations", "Vortex", "Sol", "Dalle", "CristalCollecteur" } do
		T.ok(b1:FindFirstChild(nom) ~= nil, `pièce de gameplay {nom} présente`)
	end

	local function aabb(ref, p)
		local _, _, _, r00, r01, r02, r10, r11, r12, r20, r21, r22 = ref:ToObjectSpace(p.CFrame):GetComponents()
		local h = p.Size / 2
		local e = Vector3.new(
			math.abs(r00) * h.X + math.abs(r01) * h.Y + math.abs(r02) * h.Z,
			math.abs(r10) * h.X + math.abs(r11) * h.Y + math.abs(r12) * h.Z,
			math.abs(r20) * h.X + math.abs(r21) * h.Y + math.abs(r22) * h.Z
		)
		local c = ref:ToObjectSpace(p.CFrame).Position
		return c - e, c + e
	end
	local function dedans(p, w)
		local l = p.CFrame:PointToObjectSpace(w)
		local hs = p.Size / 2
		return math.abs(l.X) <= hs.X and math.abs(l.Y) <= hs.Y and math.abs(l.Z) <= hs.Z
	end

	-- 2. Rond d'apparition (rayon 7, du sol à 20 studs)
	local sp = Layout.LocalBrut.Spawn
	T.ok(sp ~= nil, "Layout.LocalBrut.Spawn défini")
	local centre = Vector3.new(0, 3, -22)
	local intrus = {}
	for _, d in b1:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			local mn, mx = aabb(origin, d)
			local cx, cz = math.clamp(centre.X, mn.X, mx.X), math.clamp(centre.Z, mn.Z, mx.Z)
			if math.sqrt((cx - centre.X) ^ 2 + (cz - centre.Z) ^ 2) < 7 and mx.Y > 0.6 and mn.Y < 20 then
				table.insert(intrus, d.Name)
			end
		end
	end
	T.eq(#intrus, 0, "rond d'apparition dégagé (" .. table.concat(intrus, ", ") .. ")")

	-- 3. Colonne au-dessus du lit et sortie horizontale devant chaque habitat
	local col = Layout.LocalBrut.Collector
	local ignores = { Lit = true, Brindille = true }
	for i = 1, #HV.Habitats do
		local h = HV.habitatBrut(i)
		if b1:FindFirstChild("Perchoir" .. i) then
			local frame = origin * CFrame.lookAt(Vector3.new(h.x, 0, h.z), Vector3.new(col.X, 0, col.Z))
			local fautes = {}
			for _, d in b1:GetDescendants() do
				if
					d:IsA("BasePart")
					and d.Transparency < 1
					and not d:FindFirstAncestor("Verrou")
					and not ignores[d.Name]
					and d.Name ~= ("Dalle" .. i)
				then
					local mn, mx = aabb(frame, d)
					if mx.Y > h.sol + 0.6 and mn.Y < h.sol + 6 and mx.X > -5.5 and mn.X < 5.5 and mn.Z < 5 then
						local touche = false
						for y = h.sol + 0.6, h.sol + 6, 0.5 do
							for x = math.max(-5, mn.X), math.min(5, mx.X), 0.5 do
								for z = math.max(-15, mn.Z), math.min(4.5, mx.Z), 0.5 do
									local colonne = x * x + z * z < 4.5 * 4.5
									if
										(colonne or z <= 0) and dedans(d, frame:PointToWorldSpace(Vector3.new(x, y, z)))
									then
										touche = true
										break
									end
								end
								if touche then
									break
								end
							end
							if touche then
								break
							end
						end
						if touche then
							table.insert(fautes, d.Parent.Name .. "." .. d.Name)
						end
					end
				end
			end
			T.eq(#fautes, 0, `habitat {i} : lit et sortie dégagés (` .. table.concat(fautes, ", ") .. ")")
		end
	end

	-- 4. Lignes de vue vers chaque dragon posé
	local function coupe(d, a, b)
		local la, lb = d.CFrame:PointToObjectSpace(a), d.CFrame:PointToObjectSpace(b)
		local dir = lb - la
		local t0, t1 = 0, 1
		local h = d.Size / 2
		for _, ax in { "X", "Y", "Z" } do
			local o, v, e = la[ax], dir[ax], h[ax]
			if math.abs(v) < 1e-9 then
				if o < -e or o > e then
					return false
				end
			else
				local u0, u1 = (-e - o) / v, (e - o) / v
				if u0 > u1 then
					u0, u1 = u1, u0
				end
				t0, t1 = math.max(t0, u0), math.min(t1, u1)
				if t0 > t1 then
					return false
				end
			end
		end
		return true
	end
	for nom, oeil in { apparition = Vector3.new(0, 5.5, -22), cour = Vector3.new(0, 6, 0) } do
		for i = 1, #HV.Habitats do
			local h = HV.habitatBrut(i)
			local hab = b1:FindFirstChild("Habitat" .. i)
			local caches = {}
			for _, hy in { 2.5, 5 } do
				local a = origin:PointToWorldSpace(oeil)
				local b = origin:PointToWorldSpace(Vector3.new(h.x, h.sol + hy, h.z))
				for _, d in b1:GetDescendants() do
					if
						d:IsA("BasePart")
						and d.Transparency < 0.1
						and d.Material ~= roblox.Enum.Material.Glass
						and not d:FindFirstAncestor("Verrou")
						and math.max(d.Size.X, d.Size.Y, d.Size.Z) >= 2.5
						and not ignores[d.Name]
						and not (hab and d:IsDescendantOf(hab) and (d.Name == "Socle" or d.Name == "Dalle" .. i))
						and coupe(d, a, b)
					then
						caches[d.Parent.Name .. "." .. d.Name] = true
					end
				end
			end
			local l = {}
			for k in caches do
				table.insert(l, k)
			end
			T.eq(#l, 0, `vue {nom} -> habitat {i} (` .. table.concat(l, ", ") .. ")")
		end
	end
end
