-- Formes du décor sans collision, pour dégager la vue (audit F310). À exécuter en mode Édition (execute_luau).
-- La caméra de Roblox ne voit ni les arbres des biomes, ni le crâne d'entrée des bases : ils n'ont pas de collision et
-- sont exclus des tests de vue. Ce script lit chaque maillage et note, sur une grille grossière, les cases qui
-- contiennent de la matière. Controllers/VueDegagee s'en sert pour rendre transparent ce qui cache le joueur.
-- Il écrit le module Client/Controllers/FormesDecor dans Studio et renvoie le même texte, à copier dans le dépôt.
-- Avancement dans _G.FORMES ; relancer la même commande jusqu'à « fini ».
-- À relancer après TOUTE retouche des maillages des biomes (install_monde9_retouches, _lot23, _lot24, install_signes_crane) : un maillage
-- retouché change d'identifiant, et un décor absent de la table ne s'efface plus devant le joueur (lot 23 : 132 pièces).
local AssetService = game:GetService("AssetService")
local W = game.ServerScriptService.Server.World
local Layout = require(game.ReplicatedStorage.Shared.Config.Layout)

-- posés à plat, au ciel, ou porteurs d'un texte : jamais effacés
local SAUF = {
	"Terrain",
	"SolChemin",
	"_Txt",
	"Panneau",
	"Aurore",
	"Eclairs",
	"Arcs",
	"Eau",
	"Fissures",
	"RiviereLave",
	"nenuphars",
	"Passerelle", -- F325 : un seul maillage pour tout le chemin du marais ; il s'effaçait d'un bout à l'autre
	"eclats_sol",
}
-- hors des biomes : cerisiers, crâne d'entrée (crâne, dents, cornes, runes), statue du village, rochers des rives
local AUTRES = {
	77658133992697,
	73955328403706,
	105818940820170,
	123621454800434,
	78694286278923, -- runes du crâne, maillage du lot 24 (install_signes_crane.luau)
	95582082404207,
	100069529810359,
	102194874083606,
	120108230851681,
	73890146543993,
	105265954918020,
	110382110869591,
	112125401591834,
	117760775657833,
	126747093713958,
	127935119074227,
	72595106097395,
	75691295916549,
	92715563415279,
}
local LETTRES = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

local function nombres(s: string): { number }
	local t = {}
	for n in s:gmatch("[%-%d%.eE]+") do
		table.insert(t, tonumber(n) :: number)
	end
	return t
end

-- maillage → plus grande taille rencontrée dans le couloir jouable
local function besoins(): { { id: number, taille: Vector3 } }
	local par: { [number]: Vector3 } = {}
	for _, m in W.Monde9Data:GetChildren() do
		local raw = require(m:Clone()) :: any
		local dossier = game.ServerStorage.Monde9Meshes:FindFirstChild(m.Name)
		for ligne in raw.parts:gmatch("[^\n]+") do
			local t = nombres(ligne)
			local lod = t[17] or 0
			if #t < 16 or lod == 0 or lod == 2 then
				continue
			end
			local nom = raw.names[t[1]][1] :: string
			local taille = Vector3.new(t[14], t[15], t[16])
			if math.abs(t[2]) - math.min(taille.X, taille.Z) / 2 > Layout.BiomeWidth / 2 + 10 then
				continue
			end
			if math.max(taille.X, taille.Y, taille.Z) < 6 then
				continue
			end
			if t[3] + taille.Y / 2 < 4 then
				continue -- F325 : ne monte jamais à hauteur du joueur (dalles, socles, étangs), ne peut pas le cacher
			end
			local exclu = false
			for _, s in SAUF do
				exclu = exclu or nom:find(s, 1, true) ~= nil
			end
			for _, court in { nom, nom .. "_blanc" } do -- « _blanc » : copie claire des biomes 10 à 12 (lot 23)
				local src = not exclu and dossier and dossier:FindFirstChild(court, true)
				local id = src and tonumber((src :: MeshPart).MeshId:match("%d+"))
				if id and (not par[id] or taille.Magnitude > par[id].Magnitude) then
					par[id] = taille
				end
			end
		end
	end
	-- rocher des nids perchés (forme « Piton », install_formes.luau) : 34 studs de haut, on en fait le tour à pied
	local formes = game.ServerStorage.Monde9Meshes:FindFirstChild("Formes")
	local piton = formes and formes:FindFirstChild("Piton")
	local idPiton = piton and tonumber((piton :: MeshPart).MeshId:match("%d+"))
	if idPiton then
		par[idPiton] = (piton :: any):GetAttribute("Taille") * (Layout.NidPercheLocal.Y + 4)
	end
	local l = {}
	for id, taille in par do
		table.insert(l, { id = id, taille = taille })
	end
	for _, id in AUTRES do
		if not par[id] then
			table.insert(l, { id = id, taille = Vector3.zero })
		end
	end
	table.sort(l, function(a, b)
		return a.id < b.id
	end)
	return l
end

local function forme(id: number, taille: Vector3): string?
	local em = AssetService:CreateEditableMeshAsync(Content.fromAssetId(id))
	local pos: { [number]: Vector3 } = {}
	local lo, hi = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, v in em:GetVertices() do
		local p = em:GetPosition(v)
		pos[v] = p
		lo, hi = lo:Min(p), hi:Max(p)
	end
	local etendue = (hi - lo):Max(Vector3.one * 1e-4)
	if taille == Vector3.zero then
		taille = etendue
	end
	-- cases d'environ 4 studs, 6 à 18 dans la plus grande longueur
	local long = math.max(taille.X, taille.Y, taille.Z)
	local pas = long / math.clamp(math.round(long / 4), 6, 18)
	local nx = math.max(1, math.round(taille.X / pas))
	local ny = math.max(1, math.round(taille.Y / pas))
	local nz = math.max(1, math.round(taille.Z / pas))
	local plein = table.create(nx * ny * nz, 0)
	local n3 = Vector3.new(nx, ny, nz)
	for _, f in em:GetFaces() do
		local s = em:GetFaceVertices(f)
		local a = (pos[s[1]] - lo) / etendue * n3
		local b = (pos[s[2]] - lo) / etendue * n3
		local c = (pos[s[3]] - lo) / etendue * n3
		if (b - a):Cross(c - a).Magnitude < 1e-4 then
			continue -- repère d'encombrement laissé par install_monde9_retouches (invisible)
		end
		local k = math.ceil(math.max((b - a).Magnitude, (c - a).Magnitude, (c - b).Magnitude) * 2)
		k = math.clamp(k, 1, 60)
		for i = 0, k do
			for j = 0, k - i do
				local p = a + (b - a) * (i / k) + (c - a) * (j / k)
				local x = math.clamp(math.floor(p.X), 0, nx - 1)
				local y = math.clamp(math.floor(p.Y), 0, ny - 1)
				local z = math.clamp(math.floor(p.Z), 0, nz - 1)
				plein[1 + x + nx * (y + ny * z)] = 1
			end
		end
	end
	em:Destroy()
	local lettres = {}
	for i = 1, #plein, 6 do
		local v = 0
		for b = 0, 5 do
			v += (plein[i + b] or 0) * 2 ^ b
		end
		table.insert(lettres, LETTRES:sub(v + 1, v + 1))
	end
	return string.format("%.0f %d %d %d %s", id, nx, ny, nz, table.concat(lettres))
end

if not _G.FORMES then
	local l = besoins()
	_G.FORMES = { liste = l, lignes = {}, erreurs = {}, i = 0, fini = false }
	task.spawn(function()
		for i, b in l do
			local ok, r = pcall(forme, b.id, b.taille)
			if ok and r then
				table.insert(_G.FORMES.lignes, r)
			else
				table.insert(_G.FORMES.erreurs, b.id .. " " .. tostring(r))
			end
			_G.FORMES.i = i
			task.wait()
		end
		_G.FORMES.fini = true
	end)
end
local F = _G.FORMES
if not F.fini then
	return "en cours : " .. F.i .. " / " .. #F.liste
end
if #F.erreurs > 0 then
	return "erreurs : " .. table.concat(F.erreurs, "; ")
end
local texte = "--!strict\n"
	.. "-- Formes du décor sans collision (audit F310), écrit par tools/studio/formes_decor.luau : ne pas modifier à la main.\n"
	.. "-- Une ligne par maillage : identifiant, nombre de cases en x, y et z, puis cases pleines (6 par lettre).\n"
	.. "return [[\n"
	.. table.concat(F.lignes, "\n")
	.. "\n]]\n"
local ici = game.StarterPlayer.StarterPlayerScripts.Client.Controllers
local module = ici:FindFirstChild("FormesDecor") or Instance.new("ModuleScript")
module.Name = "FormesDecor"
module.Source = texte
module.Parent = ici
return texte .. "\nFIN " .. #F.lignes .. " maillages, " .. #texte .. " octets"
