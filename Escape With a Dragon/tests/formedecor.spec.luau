-- Vue dégagée (audit F310) : lecture des formes du décor et rencontre d'un rayon de la caméra.
local F = require("../src/ReplicatedStorage/Shared/Logic/FormeDecor")
local TEXTE = require("../src/StarterPlayer/StarterPlayerScripts/Client/Controllers/FormesDecor") :: string

return function(T)
	-- un « arbre » de 3 × 3 × 3 : tronc au centre des deux étages du bas, feuillage plein en haut
	local LETTRES = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local cases = table.create(27, 0)
	for x = 0, 2 do
		for z = 0, 2 do
			cases[1 + x + 3 * (2 + 3 * z)] = 1
		end
	end
	cases[1 + 1 + 3 * (0 + 3 * 1)] = 1
	cases[1 + 1 + 3 * (1 + 3 * 1)] = 1
	local s = ""
	for i = 1, 27, 6 do
		local v = 0
		for k = 0, 5 do
			v += (cases[i + k] or 0) * 2 ^ k
		end
		s ..= string.sub(LETTRES, v + 1, v + 1)
	end
	local f = F.lire("3 3 3 " .. s)
	T.ok(f ~= nil, "forme lue")
	assert(f)
	T.ok(F.plein(f, 0.5, 0.1, 0.5), "le tronc est plein")
	T.ok(not F.plein(f, 0.1, 0.1, 0.1), "sous le feuillage, l'air est libre")
	T.ok(F.plein(f, 0.1, 0.9, 0.9), "le feuillage est plein")
	T.ok(not F.plein(f, 1, 0.9, 0.9) and not F.plein(f, -0.01, 0.9, 0.9), "rien hors de la boîte")
	-- la caméra passe sous l'arbre : il ne s'efface pas ; à travers le tronc ou le feuillage : si
	T.ok(not F.traverse(f, -0.5, 0.2, 0.1, 1, 0, 0, 2, 0.05), "rayon sous le feuillage, à côté du tronc : libre")
	T.ok(F.traverse(f, -0.5, 0.2, 0.5, 1, 0, 0, 2, 0.05), "rayon dans le tronc : gêné")
	T.ok(F.traverse(f, 0.1, 0.95, 0.1, 0, -1, 0, 0.5, 0.05), "caméra dans le feuillage : gênée")
	T.ok(not F.traverse(f, -0.5, 0.2, 0.5, 1, 0, 0, 0.8, 0.05), "le joueur est devant le tronc : libre")
	T.ok(not F.traverse(f, -0.5, 0.9, 0.5, 0, 1, 0, 5, 0.05), "rayon parallèle, hors de la boîte : libre")
	T.eq(F.lire("3 3 3 " .. s .. "A"), nil, "longueur fausse : refusée")
	T.eq(F.lire("3 3 3 " .. string.sub(s, 1, -2) .. "?"), nil, "lettre inconnue : refusée")

	-- données livrées : chaque ligne se lit, aucun maillage en double, aucune forme vide ni entièrement pleine
	local vus, n = {}, 0
	for ligne in string.gmatch(TEXTE, "[^\n]+") do
		local id, reste = string.match(ligne, "^(%d+) (.+)$")
		local g = id and F.lire(reste)
		T.ok(g ~= nil, `ligne {n + 1} lisible`)
		if g and id then
			T.ok(not vus[id], `maillage {id} une seule fois`)
			vus[id] = true
			n += 1
			local plein = 0
			for _, c in g.cases do
				plein += if c then 1 else 0
			end
			T.ok(plein > 0, `maillage {id} : au moins une case pleine`)
		end
	end
	T.ok(n >= 300, `{n} maillages décrits`)
	-- F325 : la passerelle du marais et ses lanternes, un seul maillage chacune sur tout le chemin
	T.ok(not vus["133335516981195"] and not vus["140094193252163"], "la passerelle ne s'efface jamais")

	-- Lot 24 : le vrai VueDegagee, avec un faux décor. Une lueur s'efface et revient avec son décor, jamais l'inverse.
	local fs = require("@lune/fs")
	local luau = require("@lune/luau")
	local roblox = require("@lune/roblox")
	local V3, CF, Enum = roblox.Vector3.new, roblox.CFrame.new, roblox.Enum
	local function signal()
		local s = { suivis = {} }
		function s:Connect(f)
			table.insert(self.suivis, f)
		end
		function s:Fire(...)
			for _, f in self.suivis do
				f(...)
			end
		end
		return s
	end
	local function piece(nom, maillage, z, ensemble, neon)
		local p = {
			Name = nom,
			MeshId = "rbxassetid://" .. maillage,
			Material = if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic,
			CFrame = CF(0, 0, z),
			Position = V3(0, 0, z),
			Size = V3(8, 8, 2),
			LocalTransparencyModifier = 0,
			Parent = { Name = "Monde9" },
		}
		function p:IsA(c)
			return c == "MeshPart"
		end
		function p:GetAttribute(k)
			return if k == "Ensemble" then ensemble else nil
		end
		return p
	end
	-- 111 : maillage plein, qui a une forme ; 222 : petite lueur sans forme
	local corps = piece("U_Tour_vc", 111, -10, 10001, false)
	local lueur = piece("U_Tour_glow_ffcf59", 222, -10, 10001, true)
	local autre = piece("U_Autre_glow_ffcf59", 222, -10, 10002, true)
	local seule = piece("U_Seule_glow_ffcf59", 111, -210, 10003, true)
	local tour = piece("U_Seule_vc", 222, -210, 10003, false)
	local monde = { DescendantAdded = signal(), DescendantRemoving = signal() }
	function monde:GetDescendants()
		return { lueur, corps, autre } -- la lueur arrive avant son décor
	end
	local cam = { CameraType = Enum.CameraType.Custom, CFrame = CF(0, 0, 0), Focus = CF(0, 0, -20) }
	local heure, images = 0, signal()
	local services = {
		RunService = { RenderStepped = images },
		Workspace = {
			CurrentCamera = cam,
			WaitForChild = function()
				return monde
			end,
		},
		ReplicatedStorage = { Shared = { Logic = { FormeDecor = F } } },
	}
	local jeu = { ReplicatedStorage = services.ReplicatedStorage, Workspace = services.Workspace }
	function jeu:GetService(nom)
		return services[nom]
	end
	local Vue = luau.load(fs.readFile("src/StarterPlayer/StarterPlayerScripts/Client/Controllers/VueDegagee.luau"), {
		debugName = "VueDegagee",
		environment = setmetatable({
			game = jeu,
			workspace = services.Workspace,
			script = { Parent = { FormesDecor = "111 1 1 1 B" } },
			require = function(m)
				return m
			end,
			Vector3 = roblox.Vector3,
			CFrame = roblox.CFrame,
			Enum = Enum,
			os = {
				clock = function()
					return heure
				end,
			},
			task = {
				spawn = function(f)
					f()
				end,
			},
		}, { __index = getfenv() }),
	})()
	Vue.start()
	local function attendre(secondes)
		for _ = 1, secondes * 60 do
			heure += 1 / 60
			images:Fire(1 / 60)
		end
	end
	attendre(1.5)
	T.ok(math.abs(corps.LocalTransparencyModifier - 0.8) < 0.02, "décor qui gêne : effacé à 0,8")
	T.ok(math.abs(lueur.LocalTransparencyModifier - 0.98) < 0.02, "sa lueur en néon : effacée à 0,98")
	T.eq(autre.LocalTransparencyModifier, 0, "la lueur d'un autre décor reste pleine")
	cam.CFrame, cam.Focus = CF(300, 0, 0), CF(300, 0, -20)
	attendre(1.5)
	T.eq(corps.LocalTransparencyModifier, 0, "le décor revient")
	T.eq(lueur.LocalTransparencyModifier, 0, "sa lueur revient avec lui")
	monde.DescendantAdded:Fire(tour)
	monde.DescendantAdded:Fire(seule)
	cam.CFrame, cam.Focus = CF(0, 0, -200), CF(0, 0, -220)
	attendre(1.5)
	T.ok(math.abs(seule.LocalTransparencyModifier - 0.98) < 0.02, "une grande lueur qui gêne s'efface")
	T.eq(tour.LocalTransparencyModifier, 0, "mais n'efface pas son décor")
	monde.DescendantRemoving:Fire(seule)
	T.eq(seule.LocalTransparencyModifier, 0, "retirée puis rechargée, elle revient pleine")
	cam.CFrame, cam.Focus = CF(0, 0, 0), CF(0, 0, -20)
	lueur.LocalTransparencyModifier = 1 -- masquée de loin par Monde9Lod
	attendre(1.5)
	T.eq(lueur.LocalTransparencyModifier, 1, "une lueur masquée de loin le reste")
	for _, p in { corps, lueur, autre, tour } do
		monde.DescendantRemoving:Fire(p)
	end
	T.eq(Vue.stats(), 0, "plus rien à suivre une fois le décor parti")
end
