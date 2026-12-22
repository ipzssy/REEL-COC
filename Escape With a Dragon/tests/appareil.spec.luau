--!nocheck
-- Audit F168 : le VRAI Shared/Util/Appareil.luau face à des appareils réels ou tordus. Un téléphone reste un téléphone,
-- même avec un clavier Bluetooth ou une manette ; un ordinateur portable à écran tactile reste un ordinateur.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local source = fs.readFile("src/ReplicatedStorage/Shared/Util/Appareil.luau")
local Enum = { PreferredInput = { Touch = "Touch", Gamepad = "Gamepad", KeyboardAndMouse = "KeyboardAndMouse" } }

-- a : ecran {l, h}, doigt (écran tactile), clavier, prefere, tele, essai (Studio)
local function lire(a)
	local services = {
		GuiService = {
			IsTenFootInterface = function()
				return a.tele == true
			end,
		},
		RunService = {
			IsStudio = function()
				return a.essai ~= nil
			end,
		},
		UserInputService = setmetatable({ TouchEnabled = a.doigt == true, KeyboardEnabled = a.clavier == true }, {
			__index = function(_, k)
				if k == "PreferredInput" and a.prefere then
					return Enum.PreferredInput[a.prefere]
				end
				error(k .. " inconnu")
			end,
		}),
		Workspace = {
			CurrentCamera = { ViewportSize = { X = a.ecran[1], Y = a.ecran[2] } },
			GetAttribute = function()
				return a.essai
			end,
		},
	}
	local M = luau.load(source, {
		debugName = "Appareil",
		environment = {
			game = {
				GetService = function(_, nom)
					return services[nom]
				end,
			},
			Enum = Enum,
		},
	})()
	return M.format(), M.tactile(), M.mobile()
end

return function(T)
	for _, x in
		{
			-- nom, appareil, format, joue au doigt
			{ "téléphone", { ecran = { 750, 401 }, doigt = true, prefere = "Touch" }, "Phone", true },
			{
				"téléphone qui annonce un clavier",
				{ ecran = { 750, 401 }, doigt = true, clavier = true, prefere = "Touch" },
				"Phone",
				true,
			},
			{
				"téléphone, clavier Bluetooth utilisé",
				{ ecran = { 750, 401 }, doigt = true, clavier = true, prefere = "KeyboardAndMouse" },
				"Phone",
				false,
			},
			{
				"téléphone et manette",
				{ ecran = { 750, 401 }, doigt = true, prefere = "Gamepad" },
				"Phone",
				false,
			},
			{ "tablette", { ecran = { 1179, 761 }, doigt = true, prefere = "Touch" }, "Tablet", true },
			{
				"tablette avec clavier, au doigt",
				{ ecran = { 1179, 761 }, doigt = true, clavier = true, prefere = "Touch" },
				"Tablet",
				true,
			},
			{
				"tablette avec clavier et souris utilisés",
				{ ecran = { 1179, 761 }, doigt = true, clavier = true, prefere = "KeyboardAndMouse" },
				"PC",
				false,
			},
			{
				"ordinateur portable à écran tactile",
				{ ecran = { 1366, 768 }, doigt = true, clavier = true, prefere = "KeyboardAndMouse" },
				"PC",
				false,
			},
			{
				"ordinateur",
				{ ecran = { 1914, 801 }, clavier = true, prefere = "KeyboardAndMouse" },
				"PC",
				false,
			},
			{
				"petite fenêtre d'ordinateur",
				{ ecran = { 700, 400 }, clavier = true, prefere = "KeyboardAndMouse" },
				"PC",
				false,
			},
			{ "console", { ecran = { 1920, 1080 }, tele = true, prefere = "Gamepad" }, "Console", false },
			-- PreferredInput absent (ancienne version de Roblox)
			{ "téléphone, ancien Roblox", { ecran = { 750, 401 }, doigt = true }, "Phone", true },
			{ "ordinateur, ancien Roblox", { ecran = { 1914, 801 }, clavier = true }, "PC", false },
			-- essais dans Studio
			{
				"Studio : format demandé",
				{ ecran = { 1914, 801 }, clavier = true, prefere = "KeyboardAndMouse", essai = "Phone" },
				"Phone",
				true,
			},
		}
	do
		local format, doigt, mobile = lire(x[2])
		T.eq(format, x[3], x[1] .. " : format")
		T.eq(doigt, x[4], x[1] .. " : joue au doigt")
		T.eq(mobile, x[3] == "Phone" or x[3] == "Tablet", x[1] .. " : appareil mobile")
	end
end
