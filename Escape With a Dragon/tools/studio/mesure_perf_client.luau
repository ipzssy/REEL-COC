-- Contrôle qualité V248 : attribution de la baisse d'images/s (47,6 FPS avec quatre bases remplies).
-- À exécuter CÔTÉ CLIENT pendant un test Play (execute_luau dans le contexte client, ou barre de commande de Studio
-- basculée sur « Client »). Aucun require de module du jeu (il en créerait une copie) : le script ne fait que
-- MASQUER LOCALEMENT des catégories (rien n'est répliqué ni sauvegardé), mesure 10 s, puis RESTAURE tout.
-- Préparation : serveur -> game.ServerStorage.StudioTest:Invoke("fillBase") puis Invoke("fillOthers") ; placer la
-- caméra au même endroit pour chaque série (ex. village, les 4 bases visibles) ; fenêtre Studio AU PREMIER PLAN,
-- PC au repos (sinon Studio bride à 15 images/s : aucune conclusion possible).
-- Lecture : sortie « [mesurePerf] ... » et attribut local workspace.MesurePerfResultat (JSON).
-- Réglages :
local DUREE = 10 -- secondes de mesure par scénario
local REPOS = 2 -- secondes de stabilisation après chaque changement
local SEULEMENT = nil -- ex. { "vortex", "lezards" } pour ne mesurer que ces catégories (référence toujours mesurée)

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
assert(RunService:IsClient(), "mesure_perf_client : à lancer CÔTÉ CLIENT (les dragons et le vortex sont locaux)")

local monde = workspace:WaitForChild("Monde")
local visuels = workspace:FindFirstChild("VisuelsLocaux")
local moi = Players.LocalPlayer

local function bases()
	local out = {}
	for b = 1, 4 do
		local base = monde:FindFirstChild("Base" .. b)
		if base then
			table.insert(out, base)
		end
	end
	return out
end
local function estMienne(base)
	return base:GetAttribute("OwnerUserId") == moi.UserId
end

-- ===== comptage (même grille que Invoke("mesurePerf") côté serveur) =====
local function compter(racines)
	local c = {
		total = 0,
		parties = 0,
		maillages = 0,
		lumieres = 0,
		particules = 0,
		beams = 0,
		trails = 0,
		guis = 0,
		animes = 0,
	}
	for _, r in racines do
		for _, d in r:GetDescendants() do
			c.total += 1
			if d:IsA("BasePart") then
				c.parties += 1
				if d:IsA("MeshPart") then
					c.maillages += 1
				end
			elseif d:IsA("Light") then
				c.lumieres += 1
			elseif d:IsA("ParticleEmitter") then
				c.particules += 1
			elseif d:IsA("Beam") then
				c.beams += 1
			elseif d:IsA("Trail") then
				c.trails += 1
			elseif d:IsA("SurfaceGui") or d:IsA("BillboardGui") then
				c.guis += 1
			elseif d:IsA("AnimationController") or d:IsA("Humanoid") then
				c.animes += 1
			end
		end
	end
	return c
end

-- ===== catégories de VisuelsLocaux =====
local function especesDragons()
	local s = {}
	for _, base in bases() do
		for _, p in base:GetChildren() do
			local sp = p:GetAttribute("DragonSpecies")
			if sp then
				s[sp] = true
			end
		end
	end
	return s
end
local function categorie(inst, dragons)
	local n = inst.Name
	if string.sub(n, 1, 6) == "Vortex" then
		return "vortex"
	elseif n == "OrbesDragon" or n == "Orbe" or n == "OrbeHabitat" then
		return "orbes"
	elseif inst:IsA("Model") and dragons[n] then
		return "dragons"
	elseif inst:IsA("Model") then
		return "lezards_et_autres" -- surtout les lézards (Visuals) ; aussi d'éventuels autres modèles locaux
	end
	return "autres"
end
local function inventaireVisuels()
	local par = {}
	if not visuels then
		return par
	end
	local dragons = especesDragons()
	for _, x in visuels:GetChildren() do
		local k = categorie(x, dragons)
		par[k] = par[k] or {}
		table.insert(par[k], x)
	end
	return par
end

-- ===== masquages locaux réversibles =====
local restaurer = {}
local function reparenter(liste)
	for _, x in liste do
		local p = x.Parent
		x.Parent = nil
		table.insert(restaurer, function()
			if x.Parent == nil then
				x.Parent = p
			end
		end)
	end
end
local function viderAttribut(inst, nom)
	local v = inst:GetAttribute(nom)
	if v ~= nil then
		inst:SetAttribute(nom, nil) -- local : Visuals détruit le dragon, le serveur ne renvoie que ses propres changements
		table.insert(restaurer, function()
			inst:SetAttribute(nom, v)
		end)
	end
end
local function desactiver(classe)
	for _, d in workspace:GetDescendants() do
		if d:IsA(classe) and d.Enabled then
			d.Enabled = false
			table.insert(restaurer, function()
				d.Enabled = true
			end)
		end
	end
end
local SYSTEMES = { Travailleurs = true, Orbes = true }
local MASQUES = {
	vortex = function()
		-- parties tournantes du vortex (VortexFx les garde en mémoire et ne les reconstruit pas)
		local l = {}
		for _, x in (visuels or workspace):GetChildren() do
			if string.sub(x.Name, 1, 6) == "Vortex" then
				table.insert(l, x)
			end
		end
		reparenter(l)
	end,
	dragonsAutres = function()
		for _, base in bases() do
			if not estMienne(base) then
				for _, p in base:GetChildren() do
					if string.match(p.Name, "^Perchoir%d+$") then
						viderAttribut(p, "DragonSpecies")
					end
				end
			end
		end
	end,
	dragonsTous = function()
		for _, base in bases() do
			for _, p in base:GetChildren() do
				if string.match(p.Name, "^Perchoir%d+$") then
					viderAttribut(p, "DragonSpecies")
				end
			end
		end
	end,
	lezards = function()
		for _, base in bases() do
			local tr = base:FindFirstChild("Travailleurs")
			if tr then
				reparenter(tr:GetChildren()) -- Visuals détruit le lézard dont l'objet n'a plus de parent
			end
		end
	end,
	decorBases = function()
		-- décor fixe des 4 bases (hors perchoirs, lézards, orbes : nécessaires aux autres scripts)
		for _, base in bases() do
			local l = {}
			for _, x in base:GetChildren() do
				if not string.match(x.Name, "^Perchoir%d+$") and not SYSTEMES[x.Name] then
					table.insert(l, x)
				end
			end
			reparenter(l)
		end
	end,
	decorMonde = function()
		-- tout le reste du monde (village, biomes) sauf les bases, les visuels locaux et les personnages
		local l = {}
		for _, x in workspace:GetChildren() do
			local perso = Players:GetPlayerFromCharacter(x) ~= nil
			if x ~= monde and x ~= visuels and not perso and not x:IsA("Terrain") and not x:IsA("Camera") then
				table.insert(l, x)
			end
		end
		for _, x in monde:GetChildren() do
			if not string.match(x.Name, "^Base%d$") then
				table.insert(l, x)
			end
		end
		reparenter(l)
	end,
	lumieres = function()
		desactiver("Light")
	end,
	particules = function()
		desactiver("ParticleEmitter")
		desactiver("Beam")
		desactiver("Trail")
	end,
}
local ORDRE =
	{ "vortex", "dragonsAutres", "dragonsTous", "lezards", "decorBases", "decorMonde", "lumieres", "particules" }

local function toutRestaurer()
	for i = #restaurer, 1, -1 do
		pcall(restaurer[i])
	end
	table.clear(restaurer)
end

-- ===== mesure =====
local function mesurer()
	task.wait(REPOS)
	local dts = {}
	local fin = os.clock() + DUREE
	while os.clock() < fin do
		table.insert(dts, RunService.RenderStepped:Wait())
	end
	local tot = 0
	for _, d in dts do
		tot += d
	end
	table.sort(dts)
	return {
		fps = #dts / tot,
		images = #dts,
		p95ms = dts[math.max(1, math.floor(#dts * 0.95))] * 1000,
		maxms = dts[#dts] * 1000,
		memoireMo = math.floor(game:GetService("Stats"):GetTotalMemoryUsageMb()),
	}
end

local function lancer()
	local res = { inventaire = {}, scenarios = {} }
	local inv = inventaireVisuels()
	for k, l in inv do
		res.inventaire["visuels." .. k] = compter(l)
		res.inventaire["visuels." .. k].objets = #l
	end
	for _, base in bases() do
		res.inventaire[base.Name] = compter({ base })
	end
	print("[mesurePerf] inventaire client :")
	for k, c in res.inventaire do
		print(
			("[mesurePerf]   %-18s objets %4s · total %6d · pièces %5d · maillages %4d · lumières %3d · particules %3d · Beam %4d · GUI 3D %3d · animés %3d"):format(
				k,
				tostring(c.objets or "-"),
				c.total,
				c.parties,
				c.maillages,
				c.lumieres,
				c.particules,
				c.beams,
				c.guis,
				c.animes
			)
		)
	end
	local ref = mesurer()
	res.scenarios.reference = ref
	print(
		("[mesurePerf] référence : %.1f images/s (p95 %.1f ms, max %.0f ms, %d Mo)"):format(
			ref.fps,
			ref.p95ms,
			ref.maxms,
			ref.memoireMo
		)
	)
	for _, nom in ORDRE do
		if SEULEMENT and not table.find(SEULEMENT, nom) then
			continue
		end
		local ok, err = pcall(MASQUES[nom])
		local m = mesurer()
		toutRestaurer()
		m.gain = m.fps - ref.fps
		m.erreur = if ok then nil else tostring(err)
		res.scenarios["sans_" .. nom] = m
		print(
			("[mesurePerf] sans %-14s : %.1f images/s (%+.1f) p95 %.1f ms%s"):format(
				nom,
				m.fps,
				m.gain,
				m.p95ms,
				if ok then "" else " ERREUR " .. tostring(err)
			)
		)
	end
	-- tout masqué (plafond atteignable)
	for _, nom in { "vortex", "dragonsTous", "lezards", "decorBases" } do
		pcall(MASQUES[nom])
	end
	local tout = mesurer()
	toutRestaurer()
	tout.gain = tout.fps - ref.fps
	res.scenarios.sans_creatures_vortex_decorBases = tout
	print(
		("[mesurePerf] sans vortex + créatures + décor des bases : %.1f images/s (%+.1f)"):format(tout.fps, tout.gain)
	)
	local fin = mesurer()
	res.scenarios.reference_fin = fin
	print(
		("[mesurePerf] référence (fin, tout restauré) : %.1f images/s — écart avec le début %.1f (stabilité de la mesure)"):format(
			fin.fps,
			fin.fps - ref.fps
		)
	)
	workspace:SetAttribute("MesurePerfResultat", HttpService:JSONEncode(res))
	print("[mesurePerf] terminé : workspace.MesurePerfResultat (JSON)")
end

-- en tâche de fond : l'appel rend la main tout de suite (environ 2 min 30 au total avec DUREE = 10)
task.spawn(function()
	local ok, err = pcall(lancer)
	toutRestaurer()
	if not ok then
		warn("[mesurePerf] échec : " .. tostring(err))
	end
end)
return ("mesure lancée : ~%d s ; lire la sortie [mesurePerf]"):format((#ORDRE + 3) * (DUREE + REPOS))
