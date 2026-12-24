--!nocheck
-- Audit avant lancement (F160) : trois incubateurs occupés, un quatrième œuf dans les mains. Avant, rien ne permettait de
-- le poser : plus de vol, plus de téléportation, plus de duel jusqu'à l'éclosion. Exécute le VRAI code d'EggService (les
-- fonctions sont prises telles quelles dans le fichier ; seuls le monde et les autres services sont remplacés).
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local GameConfig = require("../src/ReplicatedStorage/Shared/Config/GameConfig")
local Incubation = require("../src/ReplicatedStorage/Shared/Logic/Incubation")

local lignes =
	string.split((string.gsub(fs.readFile("src/ServerScriptService/Server/Services/EggService.luau"), "\r", "")), "\n")
local function bloc(debut) -- de la ligne qui commence par « debut » jusqu'au « end » en première colonne
	for i, l in lignes do
		if string.sub(l, 1, #debut) == debut then
			local fin = i
			while lignes[fin] ~= "end" do
				fin += 1
			end
			return table.concat(lignes, "\n", i, fin)
		end
	end
	error("introuvable dans EggService : " .. debut)
end
local morceaux = {}
for _, d in
	{
		"local function usedIncubators(",
		"local function incubateursPleins(",
		"local function oeufPret(",
		"local function majInvites(",
		"local function release(",
		"local function storeCarried(",
		"local function setSecured(",
		"local function dropOrKeep(",
		"local function duree(",
		"local function eclosionSeule(",
		"local function startIncubation(",
		"local function nearbyFreeIncubator(",
		"function EggService.placeEgg(",
		"function EggService.useIncubator(",
		"function EggService.refreshIncubators(",
		"function EggService.hatchReady(",
	}
do
	table.insert(morceaux, bloc(d))
end
local NOMS = {
	"carried",
	"Session",
	"DataService",
	"GameConfig",
	"Catalog",
	"Incubation",
	"Assistance",
	"BaseService",
	"Layout",
	"poserAuSol",
	"rendreAuNid",
	"effective",
	"os",
	"task",
	"EggService",
	"Net",
	"require",
	"script",
	"EggFamilies",
	"showIncubating",
}
local corps = "local E = ...\nlocal "
	.. table.concat(NOMS, ", ")
	.. " = E."
	.. table.concat(NOMS, ", E.")
	.. "\n"
	.. table.concat(morceaux, "\n")
	.. "\nreturn { setSecured = setSecured, dropOrKeep = dropOrKeep }"
local charger = luau.load(corps, { debugName = "EggService (extrait)" })

local V = {}
V.__index = V
V.__sub = function(a, b)
	return setmetatable({ Magnitude = math.abs(a.x - b.x) }, V)
end
local function vec(x)
	return setmetatable({ x = x, Magnitude = 0 }, V)
end

local CONTENU = { eggId = "OeufVolcan", rarity = "Epique", size = "Moyen", species = "X", mutation = "Normal" }

-- un joueur dans sa base, « occupes » incubateurs pris, un œuf dans les mains
local function partie(occupes)
	local horloge = 1000000
	local rien = function() end
	local J = { messages = {} }
	local profil = {
		eggs = {},
		stats = { eggsStolen = 0, eggsHatched = 9 },
		dragons = {},
		index = { dragons = {}, eggs = {} },
		nextUid = 10,
	}
	local base = { incubators = {} }
	for i = 1, 3 do
		local invite = { ActionText = "?" }
		base.incubators[i] = {
			Position = vec(4 * i),
			invite = invite,
			SetAttribute = rien,
			FindFirstChild = function(_, n)
				return if n == "PoserOeuf" then invite else nil
			end,
		}
	end
	local racine = { Position = vec(4) }
	local joueur = {
		Parent = true,
		attributs = {},
		Character = {
			FindFirstChild = function(_, n)
				return if n == "HumanoidRootPart" then racine else nil
			end,
			FindFirstChildOfClass = function()
				return { WalkSpeed = 9 }
			end,
		},
	}
	function joueur:SetAttribute(k, v)
		self.attributs[k] = v
	end
	function joueur:GetAttribute(k)
		return self.attributs[k]
	end
	local E = {
		carried = {},
		GameConfig = GameConfig,
		Incubation = Incubation,
		poserAuSol = rien,
		rendreAuNid = rien,
		showIncubating = rien,
		EggService = { refreshFlight = rien },
		Session = {
			Volatile = { [joueur] = { baseIndex = 1, carryingEgg = {} } },
			profile = function()
				return profil
			end,
			fact = rien,
			sync = rien,
			discover = rien,
			notify = function(_, _, texte)
				table.insert(J.messages, texte)
			end,
			freeSpeed = function()
				return 18
			end,
			indexBonus = function()
				return { incubation = 0 }
			end,
			rarityName = function(r)
				return r
			end,
		},
		DataService = {
			newUid = function(p)
				p.nextUid += 1
				return tostring(p.nextUid)
			end,
		},
		Catalog = {
			Incubation = { Epique = { small = 1200, big = 3600 } },
			Sizes = { Moyen = { incubationT = 0.25 } },
		},
		Assistance = {
			firstEggFast = function()
				return false
			end,
		},
		BaseService = {
			baseOf = function()
				return base
			end,
		},
		Layout = {
			biomeAt = function()
				return 0
			end,
		},
		effective = function(a, b)
			return b - a
		end,
		os = {
			time = function()
				return horloge
			end,
			clock = os.clock,
		},
		task = { delay = rien },
		Net = {},
		require = rien,
		script = { Parent = {} },
		EggFamilies = {},
	}
	local interne = charger(E)
	for i = 1, occupes do
		profil.eggs[tostring(i)] = {
			rarity = "Epique",
			size = "Moyen",
			state = "incubating",
			incubator = i,
			startedAt = horloge,
			required = 1579,
			readyAt = horloge + 1579 + 60 * i,
		}
	end
	function J.porter(uid)
		E.carried[joueur] =
			{ content = CONTENU, nest = {}, model = { Destroy = rien }, secured = false, checked = true, uid = uid }
		interne.setSecured(joueur, true)
	end
	function J.appuyer(i)
		racine.Position = vec(4 * i)
		E.EggService.useIncubator(joueur, 1, i)
	end
	function J.enMain()
		return E.carried[joueur] ~= nil
	end
	function J.reserve()
		local n = 0
		for _, e in profil.eggs do
			n += if e.state == "inventory" then 1 else 0
		end
		return n
	end
	function J.invite(i)
		return base.incubators[i].invite.ActionText
	end
	function J.dernier()
		return J.messages[#J.messages] or ""
	end
	J.profil, J.joueur, J.E, J.interne = profil, joueur, E, interne
	return J
end

return function(T)
	local function contient(texte, mot, nom)
		T.ok(string.find(texte, mot, 1, true) ~= nil, nom .. " : " .. texte)
	end
	-- 1. trois incubateurs pris : le message et l'invite l'annoncent, E range l'œuf
	local J = partie(3)
	J.porter()
	contient(J.dernier(), "range-le en réserve", "arrivée au village, incubateurs pris")
	T.eq(J.invite(2), "Ranger l'œuf en réserve", "invite d'un incubateur pris, œuf en main")
	J.appuyer(3)
	T.eq(J.enMain(), false, "l'œuf quitte les mains")
	T.eq(J.reserve(), 1, "l'œuf est en réserve")
	contient(J.dernier(), "en réserve (menu Œufs)", "le joueur sait où est son œuf")
	contient(J.dernier(), "se libère dans 27 min", "la place annoncée est la première qui se libère")
	T.eq(J.invite(2), "Éclore / voir l'incubation", "invite redevenue normale")
	J.appuyer(1)
	T.eq(J.reserve(), 1, "mains vides : E ne range rien de plus")
	contient(J.dernier(), "Incubation en cours", "mains vides : temps restant")
	-- plusieurs voyages de suite, sans limite
	J.porter()
	J.appuyer(3)
	T.eq(J.reserve(), 2, "un deuxième œuf rejoint la réserve")

	-- 2. une éclosion libère une place : E y pose le plus ancien œuf de la réserve
	J.profil.eggs["2"] = nil
	J.E.EggService.refreshIncubators(J.joueur)
	T.eq(J.invite(2), "Poser l'œuf", "incubateur libéré")
	J.appuyer(2)
	T.eq(J.reserve(), 1, "un œuf quitte la réserve")
	T.eq(J.profil.eggs["11"].state, "incubating", "le plus ancien d'abord")

	-- 3. une place libre : rien ne change (l'œuf ne va pas en réserve à l'insu du joueur)
	local K = partie(2)
	K.porter()
	contient(K.dernier(), "pose-le dans un incubateur", "arrivée au village, une place libre")
	T.eq(K.invite(1), "Éclore / voir l'incubation", "incubateur pris")
	T.eq(K.invite(3), "Poser l'œuf", "incubateur libre")
	K.appuyer(1)
	T.eq(K.enMain(), true, "E sur un incubateur pris : l'œuf reste en main")
	K.appuyer(3)
	T.eq(K.enMain(), false, "E sur l'incubateur libre : posé")
	T.eq(K.reserve(), 0, "il incube, il n'est pas en réserve")

	-- 4. œuf pas encore à l'abri : jamais rangé
	local L = partie(3)
	L.porter()
	L.interne.setSecured(L.joueur, false)
	L.appuyer(1)
	T.eq(L.enMain(), true, "œuf poursuivable : il reste en main")
	T.eq(L.reserve(), 0, "rien en réserve")
	T.eq(L.invite(1), "Éclore / voir l'incubation", "invite normale hors du village")

	-- 5. trois incubateurs pris, un œuf déjà prêt : E le fait éclore, l'invite et le message ne parlent plus de réserve
	local M = partie(3)
	M.profil.eggs["2"].startedAt -= 5000
	M.porter()
	contient(M.dernier(), "Fais éclore ton œuf prêt", "arrivée au village, un œuf prêt")
	T.eq(M.invite(1), "Éclore / voir l'incubation", "un œuf prêt passe avant la réserve")
end
