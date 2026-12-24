--!nocheck
-- Lot 23 : exporte les bases, le village et le Colisée construits par le VRAI code (hors Studio, Lune) pour les regarder dans
-- Blender sans afficher aucune fenêtre (tools/apercu/rendre.py). Ce n'est PAS une capture du jeu : matières et lumières sont
-- approchées, et les modèles importés (crâne, griffes, têtes de dragon, lanternes) sont remplacés par leur secours.
-- Usage : lune run tools/apercu/exporter [r1 r2 r3 r4]  -> build/apercu.json (r = Rebirths des bases 1 à 4)
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local V3 = roblox.Vector3

-- formes de tools/studio/install_formes.luau, fabriquées avec un maillage factice
local formes = {}
local function factice()
	local m = { v = {}, f = {}, c = {}, n = {} }
	function m:AddVertex(p)
		table.insert(self.v, { p.X, p.Y, p.Z })
		return #self.v
	end
	function m:AddTriangle(a, b, c)
		table.insert(self.f, { a, b, c })
		return #self.f
	end
	function m:AddNormal(n)
		table.insert(self.n, { n.X, n.Y, n.Z })
		return #self.n
	end
	function m:AddColor(c)
		table.insert(self.c, { c.R, c.G, c.B })
		return #self.c
	end
	function m:SetFaceNormals(f, l)
		self.f[f][4] = l
	end
	function m:SetFaceColors(f, l)
		self.f[f][5] = l
	end
	return m
end
local source = fs.readFile("tools/studio/install_formes.luau")
local env = setmetatable({ _G = { FORMES_ESSAI = factice } }, {
	__index = function(_, k)
		return roblox[k] or _G[k] or getfenv(0)[k]
	end,
})
env.Vector3, env.Color3, env.math, env.typeof = roblox.Vector3, roblox.Color3, math, roblox.typeof or typeof
local brutes = luau.load(luau.compile(source), { debugName = "install_formes", environment = env })()
for nom, f in brutes do
	formes[nom] = { v = f.em.v, f = f.em.f, c = f.em.c, n = f.em.n }
end

_G.AVANT_MONDE = function(game)
	local d = roblox.Instance.new("Folder")
	d.Name = "Formes"
	d.Parent = game:GetService("ServerStorage"):FindFirstChild("Monde9Meshes")
	for nom, f in brutes do
		local m = roblox.Instance.new("MeshPart")
		m.Name = nom
		m:SetAttribute("Taille", f.taille)
		m:SetAttribute("Centre", f.centre)
		m:SetAttribute("Forme", nom)
		m.Parent = d
	end
end

require("./studio") -- ScaleTo, PivotTo, GetBoundingBox : non émulés par Lune
-- décors de Rebirth : posés en jeu quand l'attribut « Rebirths » de la base change ; ce signal n'existe pas dans Lune
local paliers: { { model: any, poser: () -> () } } = {}
_G.SIGNAL_MONDE = function(instance, _, nom)
	if nom ~= "Rebirths" then
		return nil
	end
	return {
		Connect = function(_, f)
			table.insert(paliers, { model = instance, poser = f })
			return { Disconnect = function() end }
		end,
	}
end
local Monde = require("../../tests/construire_monde")
local game, _, _, _, exiger = Monde.construire()
local colisee = game:GetService("ServerScriptService"):FindFirstChild("Colisee", true)
local ok, err = pcall(function()
	exiger(colisee).build(game.Workspace.Monde)
end)
if not ok then
	print("Colisée :", err)
end
for i, a in process.args do
	for _, p in paliers do
		if p.model.Name == "Base" .. i then
			p.model:SetAttribute("Rebirths", tonumber(a))
			local pose, faute = pcall(p.poser)
			if not pose then
				print(`Base{i}, {a} Rebirths : {faute}`)
			end
		end
	end
end

local pieces = {}
local function ajouter(racine, groupe)
	for _, d in racine:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.97 then
			local c = { d.CFrame:GetComponents() }
			local mesh = d:FindFirstChildOfClass("SpecialMesh")
			table.insert(pieces, {
				g = groupe,
				n = d.Name,
				k = d.ClassName,
				f = if d.ClassName == "Part" then d.Shape.Name else "",
				sm = if mesh then mesh.MeshType.Name else nil,
				forme = d:GetAttribute("Forme"),
				s = { d.Size.X, d.Size.Y, d.Size.Z },
				cf = c,
				c = { d.Color.R, d.Color.G, d.Color.B },
				m = d.Material.Name,
				t = d.Transparency,
				o = d.CastShadow,
			})
		end
	end
end
local monde = game.Workspace:FindFirstChild("Monde")
for _, enfant in monde:GetChildren() do
	if string.match(enfant.Name, "^Base%d") or enfant.Name == "Village" or enfant.Name == "ColiseeDesBlasons" then
		ajouter(enfant, enfant.Name)
	end
end
local _ = V3
if not fs.isDir("build") then
	fs.writeDir("build")
end
fs.writeFile("build/apercu.json", serde.encode("json", { pieces = pieces, formes = formes }))
print(#pieces .. " pièces exportées")
