-- Audit avant lancement : qualité « Auto ». Le VRAI GraphicsProfile.luau pendant deux heures simulées : il baisse quand
-- l'appareil ne suit pas, et ne fait plus le va-et-vient (225 changements par heure avant la correction).
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local source = fs.readFile("src/StarterPlayer/StarterPlayerScripts/Client/Controllers/GraphicsProfile.luau")

-- cadence : images par seconde à chaque niveau. Renvoie le nombre de changements et la part du temps à chaque niveau.
local function simuler(cadence, tactile)
	local DUREE = 2 * 3600
	local image, profil
	local attributs = {}
	local services = {
		GuiService = {
			IsTenFootInterface = function()
				return false
			end,
		},
		Workspace = {
			GetAttribute = function(_, k)
				return attributs[k]
			end,
			SetAttribute = function(_, k, v)
				attributs[k] = v
			end,
			WaitForChild = function() end,
			CurrentCamera = { ViewportSize = { X = 1180, Y = 820 } },
		},
		RunService = {
			IsStudio = function()
				return false
			end,
			RenderStepped = {
				Connect = function(_, f)
					image = f
				end,
			},
		},
		Lighting = { GlobalShadows = true },
	}
	local t, changements, dernier, temps, alea = 0, 0, nil, {}, 7
	profil = luau.load(source, {
		debugName = "GraphicsProfile",
		environment = {
			game = {
				GetService = function(_, nom)
					return services[nom]
				end,
				ReplicatedStorage = { Shared = { Util = { Appareil = "Appareil" } } },
			},
			require = function() -- Shared/Util/Appareil (essayé à part : tests/appareil.spec.luau)
				return {
					mobile = function()
						return tactile
					end,
				}
			end,
			UserSettings = function()
				return { GameSettings = { SavedQualityLevel = { Value = 0 } } }
			end,
			task = {
				spawn = function(f)
					f()
				end,
				wait = function(s)
					local niveau = profil.level()
					if dernier and niveau ~= dernier then
						changements += 1
					end
					dernier = niveau
					temps[niveau] = (temps[niveau] or 0) + s / DUREE
					if t >= DUREE then
						error("fin de l'essai")
					end
					t += s
					for _ = 1, 40 do -- médiane de quarante images, cadence à ± 8 %
						alea = (alea * 1103515245 + 12345) % 2147483648
						image(1 / cadence[niveau] * (0.92 + 0.16 * alea / 2147483648))
					end
				end,
			},
		},
	})()
	local ok, erreur = pcall(profil.start)
	assert(not ok and string.find(tostring(erreur), "fin de l'essai", 1, true), tostring(erreur))
	return changements, temps
end

return function(T)
	local n, temps = simuler({ Eleve = 58, Moyen = 60, Faible = 60 }, false)
	T.eq(n, 0, "ordinateur assez rapide : aucun changement")
	T.near(temps.Eleve, 1, 0.01, "ordinateur assez rapide : toujours en Élevé")
	for _, x in
		{
			{ "PC à 45 images/s en Élevé", { Eleve = 45, Moyen = 60, Faible = 60 }, false, "Moyen" },
			{ "PC à 28 images/s en Élevé", { Eleve = 28, Moyen = 32, Faible = 45 }, false, "Moyen" },
			{ "tablette à 24 images/s en Moyen", { Eleve = 20, Moyen = 24, Faible = 34 }, true, "Faible" },
		}
	do
		n, temps = simuler(x[2], x[3])
		T.ok(n <= 16, `{x[1]} : {n} changements en deux heures`)
		T.ok((temps[x[4]] or 0) > 0.95, x[1] .. " : reste au niveau qui tient")
	end
end
