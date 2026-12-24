-- Ornements des dragons mutés (Lot 24, F465) : le VRAI module MutationFx sur de faux objets. Il retire les ornements d'un
-- dragon lointain ; mis à l'échelle pendant ce temps, le dragon doit les retrouver à SA taille. Avant : à l'éclosion d'un
-- dragon muté, une couronne treize fois trop grande couvrait la scène.
local roblox = require("@lune/roblox")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local CFrame, Vector3 = roblox.CFrame, roblox.Vector3
local source = fs.readFile("src/StarterPlayer/StarterPlayerScripts/Client/Controllers/MutationFx.luau")

-- objet factice : hiérarchie et attributs, comme une Instance
local function objet(classe: string, nom: string, props: any?): any
	local o: any = { _classe = classe, Name = nom, _enfants = {}, _attr = {} }
	for k, v in props or {} do
		o[k] = v
	end
	local m: any = {}
	function m.GetChildren(_)
		return table.clone(o._enfants)
	end
	function m.GetDescendants(_)
		local out = {}
		for _, e in o._enfants do
			table.insert(out, e)
			for _, x in e:GetDescendants() do
				table.insert(out, x)
			end
		end
		return out
	end
	function m.IsA(_, c)
		return o._classe == c or (c == "BasePart" and o._classe == "Part")
	end
	function m.FindFirstChild(self, n, profond)
		for _, e in if profond then self:GetDescendants() else o._enfants do
			if e.Name == n then
				return e
			end
		end
		return nil
	end
	function m.GetAttribute(_, n)
		return o._attr[n]
	end
	function m.SetAttribute(_, n, v)
		o._attr[n] = v
	end
	function m.IsDescendantOf(_, a)
		local p = o._parent
		while p do
			if p == a then
				return true
			end
			p = p.Parent
		end
		return false
	end
	return setmetatable({}, {
		__index = function(_, k)
			if k == "Parent" then
				return o._parent
			elseif k == "Position" then
				return o.CFrame.Position
			end
			return if o[k] ~= nil then o[k] else m[k]
		end,
		__newindex = function(self, k, v)
			if k ~= "Parent" then
				o[k] = v
				return
			end
			if o._parent then
				local freres = o._parent._enfants
				table.remove(freres, table.find(freres, self))
			end
			o._parent = v
			if v then
				table.insert(v._enfants, self)
			end
		end,
	})
end

-- dragon muté : un corps, un os, une couronne ; ScaleTo multiplie tous les descendants présents, comme le moteur
local function dragon(): (any, any, any, any)
	local m = objet("Model", "Dragon")
	local corps = objet("Part", "Corps", { Size = Vector3.new(4, 4, 8), CFrame = CFrame.new(0, 2, 0) })
	corps.Parent = m
	m.PrimaryPart = corps
	local tete = CFrame.new(0, 4, -4)
	objet("Bone", "Tete", { WorldCFrame = tete, TransformedWorldCFrame = tete }).Parent = corps
	local dossier = objet("Folder", "Ornements")
	local couronne = objet("Part", "Couronne", { Size = Vector3.new(1, 0.7, 1), CFrame = CFrame.new(0, 4.5, -4) })
	couronne:SetAttribute("Os", "Tete")
	couronne.Parent = dossier
	dossier.Parent = m
	m:SetAttribute("Mutation", "Or")
	local echelle = 1.35
	m.GetScale = function()
		return echelle
	end
	m.ScaleTo = function(self, n)
		for _, d in self:GetDescendants() do
			if d:IsA("BasePart") then
				d.Size *= n / echelle
			end
		end
		echelle = n
	end
	return m, corps, couronne, dossier
end

return function(T)
	local monde = objet("Workspace", "Workspace")
	monde.CurrentCamera = { CFrame = CFrame.new(0, 0, 30) }
	monde.BulkMoveTo = function(_, parts, poses)
		for i, p in parts do
			p.CFrame = poses[i]
		end
	end
	local marques: { any } = {}
	local image: (number) -> (), sorti: (any) -> ()
	local services = {
		Workspace = monde,
		CollectionService = {
			GetTagged = function()
				return marques
			end,
			GetInstanceRemovedSignal = function()
				return {
					Connect = function(_, f)
						sorti = f
					end,
				}
			end,
		},
		RunService = {
			BindToRenderStep = function(_, _, _, f)
				image = f
			end,
		},
	}
	local ok, MutationFx = pcall(function()
		return luau.load(source, {
			debugName = "MutationFx",
			environment = {
				game = {
					GetService = function(_, n)
						return services[n]
					end,
				},
				script = { Parent = {} },
				require = function()
					return {
						get = function()
							return { animFar = 170, lights = true }
						end,
					}
				end,
				Enum = {
					RenderPriority = { Last = { Value = 2000 } },
					BulkMoveMode = { FireCFrameChanged = 1 },
				},
				CFrame = CFrame,
				Color3 = roblox.Color3,
				math = math,
				os = os,
				table = table,
			},
		})()
	end)
	T.ok(ok, "module chargé : " .. tostring(MutationFx))
	if not ok then
		return
	end
	MutationFx.start()
	local function images(n)
		for _ = 1, n do
			image(1 / 60)
		end
	end
	for _, taille in { 0.12, 0.9, 1.35, 2.6 } do
		local m, corps, couronne, dossier = dragon()
		local rapport = couronne.Size.X / corps.Size.Z
		local function juste(quand: string)
			local r = couronne.Size.X / corps.Size.Z / rapport
			T.ok(
				math.abs(r - 1) < 0.01,
				string.format("échelle %.2f, %s : ornement à sa taille (x%.2f)", taille, quand, r)
			)
		end
		corps.CFrame = CFrame.new(0, -400, 0)
		m.Parent = monde
		table.clear(marques)
		table.insert(marques, m)
		images(3)
		T.eq(dossier.Parent, nil, "dragon lointain : ornements retirés")
		m:ScaleTo(taille)
		corps.CFrame = CFrame.new(0, 0, 0)
		images(3)
		T.eq(dossier.Parent, m, "dragon proche : ornements remis")
		juste("de retour près de la caméra")
		-- il grandit sous les yeux du joueur (éclosion), s'éloigne, revient
		m:ScaleTo(taille * 1.5)
		images(3)
		juste("après avoir grandi")
		corps.CFrame = CFrame.new(0, -400, 0)
		images(3)
		corps.CFrame = CFrame.new(0, 0, 0)
		images(3)
		juste("après un aller et retour")
		-- il quitte le monde pendant que ses ornements sont retirés (Visuals range les créatures lointaines), puis change
		-- d'échelle et revient
		corps.CFrame = CFrame.new(0, -400, 0)
		images(3)
		m:ScaleTo(taille)
		m.Parent = nil
		table.clear(marques)
		sorti(m)
		T.eq(dossier.Parent, m, "dragon rangé : ornements rendus")
		juste("rangé hors du monde")
		m:ScaleTo(taille * 0.8)
		corps.CFrame = CFrame.new(0, 0, 0)
		m.Parent = monde
		table.insert(marques, m)
		images(3)
		juste("ressorti")
	end
end
