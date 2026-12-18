--!nocheck
-- Plan de prises de vue de la visite (consigne « Collaboration visuelle », 2026-12-16).
-- Côté CLIENT pendant une séance de test : `python tools/visite/prise.py <id>` affiche le code à exécuter
-- (execute_luau, Client) ; la caméra se place, le monde est chargé autour (streaming), puis screen_capture et
-- `noter.py <manifeste> <section> <nom> dernier "<légende>"`. Rien n'est modifié côté serveur.
-- Les prises 3D exigent Studio au PREMIER PLAN (en arrière-plan, le monde n'est pas rendu).
local PRISES = {}
local function ajoute(id, section, legende, fn)
	table.insert(PRISES, { id = id, section = section, legende = legende, pose = fn })
end
local function pivot(chemin)
	local o = workspace
	for nom in string.gmatch(chemin, "[^%.]+") do
		o = o and o:FindFirstChild(nom)
	end
	return o and o:GetPivot().Position
end
-- biome n : centre le long de l'enfilade (mesuré sur la place v228 : 01 à z -325, pas d'environ 258 studs)
-- puis recentrage sur la boîte englobante réelle une fois le biome chargé (écart mesuré jusqu'à 24 studs au biome 12)
local function biome(n)
	local approx = Vector3.new(0, 60, -325 - 262 * (n - 1))
	pcall(function()
		game.Players.LocalPlayer:RequestStreamAroundAsync(approx, 5)
	end)
	local m = workspace:FindFirstChild("Monde")
		and workspace.Monde.ZoneSauvage:FindFirstChild(string.format("Biome%02d", n))
	if m and #m:GetDescendants() > 0 then
		local cf = m:GetBoundingBox()
		return cf.Position
	end
	return approx
end

ajoute("vue_aerienne", "02_village", "Vue aérienne : village, 4 bases et départ de l'enfilade des biomes", function()
	return Vector3.new(420, 520, 420), Vector3.new(0, 0, -400)
end)
ajoute("vue_aerienne_biomes", "08_biomes", "Vue aérienne de l'enfilade des 12 biomes", function()
	return Vector3.new(700, 900, -1500), Vector3.new(0, 0, -1700)
end)
ajoute("village", "02_village", "Village vu à hauteur de joueur", function()
	local c = pivot("Monde.Village") or Vector3.new(5, 0, 76)
	return Vector3.new(c.X + 60, 30, c.Z + 90), Vector3.new(c.X, 10, c.Z)
end)
for b = 1, 4 do
	ajoute("base" .. b, "03_bases", "Base " .. b .. " vue en plongée", function()
		local c = pivot("Monde.Base" .. b) or Vector3.zero
		local cote = if c.X < 0 then -1 else 1
		return c + Vector3.new(cote * 70, 60, 50), c + Vector3.new(0, 10, 0)
	end)
end
for n = 1, 12 do
	ajoute(string.format("biome%02d", n), "08_biomes", string.format("Biome %d : vue d'ensemble", n), function()
		local c = biome(n)
		return c + Vector3.new(90, 70, 110), c
	end)
end
-- gros plan sur une créature de VisuelsLocaux (argument : nom du modèle), pour les planches d'animation
ajoute("gros_plan", "05_dragons", "Gros plan", function(nom)
	local m = workspace.VisuelsLocaux:FindFirstChild(nom or "AlphaDraconis")
	if not m then
		return nil
	end
	local cf, taille = m:GetBoundingBox()
	local d = math.max(taille.Magnitude * 1.4, 8)
	return (cf * CFrame.new(d * 0.6, d * 0.25, -d * 0.8)).Position, cf.Position
end)

-- Vitrine LOCALE (rien côté serveur) : tous les dragons par famille, une rangée de mutations et les lézards, posés
-- loin au-dessus du monde (y = 1400) et animés en Repos. Prises « vitrine_<Famille> », « vitrine_mutations »,
-- « vitrine_lezards ». Supprimée par P.liberer().
local FAMILLES = {
	"Draconet",
	"Quadrupede",
	"Behemoth",
	"Plume",
	"Cristallin",
	"Astral",
	"Wyverne",
	"Spectral",
	"Hydre",
	"Amphiptere",
	"Raie",
	"Serpentin",
}
local RANGS = {
	"Commun",
	"PeuCommun",
	"Rare",
	"Epique",
	"Legendaire",
	"Mythique",
	"Divin",
	"Cosmique",
	"Celeste",
	"Transcendant",
	"Secret",
	"Primordial",
}
local MUTATIONS = { "Normal", "Or", "Diamant", "ArcEnCiel", "Radioactif", "Galactique", "Spectral", "Astral" }
local ORIGINE, PAS_X, PAS_Z = Vector3.new(4000, 1400, 0), 22, 34
local function rangee(r)
	return ORIGINE + Vector3.new(0, 0, r * PAS_Z)
end
local function vitrine()
	if workspace:FindFirstChild("VitrineLocale") then
		return workspace.VitrineLocale
	end
	local Shared = game.ReplicatedStorage.Shared
	local Catalog = require(Shared.Catalog)
	local MF = require(Shared.Util.ModelFactory)
	local CA = require(game.Players.LocalPlayer.PlayerScripts.Client.Controllers.CreatureAnim)
	local dossier = Instance.new("Folder")
	dossier.Name = "VitrineLocale"
	dossier.Parent = workspace
	local function poser(m, pos)
		for _, d in m:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
			end
		end
		m:PivotTo(CFrame.lookAt(pos, pos + Vector3.new(0, 0, 1)))
		m.Parent = dossier
		task.defer(CA.loop, m, "Repos")
	end
	local sol = Instance.new("Part")
	sol.Anchored, sol.Size = true, Vector3.new(PAS_X * 16, 1, PAS_Z * 16)
	sol.Position = ORIGINE + Vector3.new(PAS_X * 6, -1, PAS_Z * 7)
	sol.Color, sol.Material = Color3.fromRGB(70, 66, 80), Enum.Material.Slate
	sol.Parent = dossier
	for r, f in FAMILLES do
		local liste = {}
		for _, d in Catalog.Dragons do
			if d.archetype == f then
				table.insert(liste, d)
			end
		end
		table.sort(liste, function(a, b)
			return table.find(RANGS, a.rarity) < table.find(RANGS, b.rarity)
		end)
		for c, d in liste do
			poser(MF.dragon(d, nil), rangee(r) + Vector3.new(c * PAS_X, 0, 0))
		end
	end
	for c, m in MUTATIONS do
		local d = Catalog.Dragons.Infernus
		poser(MF.dragon(d, if m == "Normal" then nil else m), rangee(13) + Vector3.new(c * PAS_X, 0, 0))
	end
	local c = 0
	for _, l in Catalog.Lizards do
		c += 1
		local m = MF.lizard(l, Catalog.rarityColor(l.rarity))
		poser(m, rangee(14 + (c - 1) // 20) + Vector3.new(((c - 1) % 20 + 1) * 11, 0, 0))
	end
	return dossier
end
for r, f in FAMILLES do
	ajoute(
		"vitrine_" .. f,
		"05_dragons",
		"Vitrine en jeu : famille " .. f .. " (de Commun à la rareté la plus haute)",
		function()
			vitrine()
			local c = rangee(r) + Vector3.new(PAS_X * 6, 4, 0)
			return c + Vector3.new(0, 26, -95), c
		end
	)
end
ajoute("vitrine_mutations", "05_dragons", "Vitrine en jeu : Infernus avec les 8 mutations", function()
	vitrine()
	local c = rangee(13) + Vector3.new(PAS_X * 4.5, 4, 0)
	return c + Vector3.new(0, 22, -80), c
end)
ajoute("vitrine_lezards", "06_lezards", "Vitrine en jeu : les 60 lézards", function()
	vitrine()
	local c = rangee(15) + Vector3.new(110, 2, 0)
	return c + Vector3.new(0, 60, -110), c
end)

local P = {}
function P.liste()
	local t = {}
	for _, p in PRISES do
		table.insert(t, p.id .. " -> " .. p.section)
	end
	return table.concat(t, "\n")
end
function P.cadrer(id, arg)
	for _, p in PRISES do
		if p.id == id then
			local de, vers = p.pose(arg)
			if not de then
				return "ABSENT " .. id
			end
			pcall(function()
				game.Players.LocalPlayer:RequestStreamAroundAsync(vers, 5)
			end)
			local cam = workspace.CurrentCamera
			cam.CameraType = Enum.CameraType.Scriptable
			cam.CFrame = CFrame.lookAt(de, vers)
			task.wait(1.5)
			return string.format("%s | %s | %s", id, p.section, p.legende)
		end
	end
	return "inconnu : " .. id
end
function P.liberer()
	if workspace:FindFirstChild("VitrineLocale") then
		workspace.VitrineLocale:Destroy()
	end
	workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	return "caméra rendue au joueur"
end
return P
