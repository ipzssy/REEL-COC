-- Banc d'essai : charge les VRAIS services serveur (src/ServerScriptService) hors de Roblox, avec un faux DataStore lent
-- partagé entre plusieurs serveurs. Sert aux déconnexions, sauvegardes et transactions simultanées (CQ phase 7).
-- Le temps est accéléré (ACCEL) : une attente de 60 s de jeu dure 60 / ACCEL s.
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local ltask = require("@lune/task")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local ACCEL = 200
local Faux = {}

local function json(v)
	return serde.encode("json", v)
end

-- Signal et instance génériques. inverse : dernier branché, premier servi (Roblox ne garantit aucun ordre)
local function signal(inverse)
	local fns = {}
	local s = {}
	function s:Connect(fn)
		table.insert(fns, fn)
		return { Disconnect = function() end }
	end
	function s:Fire(...)
		for i = 1, #fns do
			ltask.spawn(fns[if inverse then #fns + 1 - i else i], ...)
		end
	end
	return s
end

local function instance(class)
	local attrs, children = {}, {}
	local o = { ClassName = class, Name = class }
	local events = {}
	local methods = {}
	function methods.SetAttribute(_, k, v)
		attrs[k] = v
	end
	function methods.GetAttribute(_, k)
		return attrs[k]
	end
	function methods.FindFirstChild(_, n)
		return children[n]
	end
	methods.WaitForChild = methods.FindFirstChild
	function methods.FindFirstChildOfClass()
		return nil
	end
	function methods.Destroy() end
	function methods.GetChildren()
		return {}
	end
	methods.GetDescendants = methods.GetChildren
	function methods.ClearAllChildren() end
	function methods.Fire(self, ...)
		self.Event:Fire(...)
	end
	function methods.FireClient() end
	function methods.FireAllClients() end
	return setmetatable(o, {
		__index = function(_, k)
			if methods[k] then
				return methods[k]
			end
			if k == "Event" or k == "OnServerEvent" or k == "CharacterAdded" or k == "CharacterRemoving" then
				events[k] = events[k] or signal()
				return events[k]
			end
			return children[k]
		end,
		__newindex = function(t, k, v)
			rawset(t, k, v)
			if k == "Parent" and type(v) == "table" and v.__adopt then
				v.__adopt(t)
			end
		end,
	}),
		children
end

function Faux.conteneur(class)
	local o, children = instance(class)
	rawset(o, "__adopt", function(c)
		children[c.Name] = c
	end)
	return o
end

-- Stockage partagé entre serveurs. latence en secondes de jeu, avant et après la transformation (comme UpdateAsync).
function Faux.stockage(latence)
	return { data = {}, latence = latence or 1, ecritures = {} }
end

local ALIAS =
	{ Dragons = "DRAGON_DATABASE", Lizards = "LIZARD_DATABASE", Eggs = "EGG_DATABASE", Mutations = "MUTATIONS" }

-- options : accel (vitesse du temps ; 20 pour les cas où une seconde de jeu compte), arene (faux Colisée), inverse (les
-- écouteurs de départ servis à l'envers), avant (fonction appelée avant DataService, comme les services de Main.server)
function Faux.serveur(stock, jobId, options)
	local S = { jobId = jobId }
	local o = options or {}
	local ACCEL = o.accel or ACCEL
	local t0 = os.clock()
	local fige
	local function horloge()
		return fige or (os.clock() - t0) * ACCEL
	end
	-- plusieurs demandes dans la MÊME image : l'heure du serveur ne bouge pas pendant fn, même sur un ordinateur chargé
	function S.figer(fn)
		fige = horloge()
		fn()
		t0 = os.clock() - fige / ACCEL
		fige = nil
	end
	local function attendre(n)
		ltask.wait((n or 0) / ACCEL)
		return n
	end
	S.attendre = attendre
	-- Attend un fait, pas une durée : sur un ordinateur chargé, quelques centièmes de seconde réels ne suffisent pas toujours.
	function S.jusqua(fait)
		for _ = 1, 400 do
			if fait() then
				return true
			end
			attendre(1)
		end
		return false
	end
	S.refus = 0 -- demandes au stockage annulées par le service (verrou d'un autre serveur, version plus récente)

	local battement = signal()
	function S.battre(dt)
		battement:Fire(dt)
	end
	local joueurs = {}
	local Players = Faux.conteneur("Players")
	rawset(Players, "PlayerAdded", signal())
	rawset(Players, "PlayerRemoving", signal(o.inverse))
	rawset(Players, "GetPlayers", function()
		return table.clone(joueurs)
	end)
	rawset(Players, "GetPlayerByUserId", function(_, id)
		for _, p in joueurs do
			if p.UserId == id then
				return p
			end
		end
		return nil
	end)
	local fermeture = {}

	-- chemins de modules : script.Parent.X, game.ReplicatedStorage.Shared.X
	local noeud
	local cacheNoeuds = {}
	noeud = function(path)
		if cacheNoeuds[path] then
			return cacheNoeuds[path]
		end
		local n = setmetatable({ __path = path }, {
			__index = function(_, k)
				if k == "Parent" then
					return noeud((path:match("^(.*)/[^/]+$")))
				elseif k == "WaitForChild" or k == "FindFirstChild" then
					return function(_, c)
						return noeud(path .. "/" .. c)
					end
				end
				return noeud(path .. "/" .. k)
			end,
		})
		cacheNoeuds[path] = n
		return n
	end

	local RS = Faux.conteneur("ReplicatedStorage")
	rawset(RS, "Shared", noeud("src/ReplicatedStorage/Shared"))
	local DSS = {}
	function DSS.GetDataStore()
		if stock.coupe then
			error("DataStore coupé (essai)")
		end
		local store = {}
		function store:GetAsync(k)
			return stock.data[k] and serde.decode("json", stock.data[k])
		end
		function store:UpdateAsync(k, fn)
			attendre(stock.latence)
			local v = fn(stock.data[k] and serde.decode("json", stock.data[k]))
			if v == nil then
				S.refus += 1
				return nil
			end
			stock.data[k] = json(v) -- photo prise d'un coup, au moment de la transformation
			table.insert(stock.ecritures, stock.data[k])
			attendre(stock.latence)
			return serde.decode("json", stock.data[k])
		end
		return store
	end
	local services = {
		Players = Players,
		ReplicatedStorage = RS,
		DataStoreService = DSS,
		RunService = {
			Heartbeat = battement, -- déclenché seulement par S.battre : une manche d'arène reste en cours jusqu'à un abandon
			IsStudio = function()
				return false
			end,
			IsServer = function()
				return true
			end,
		},
		HttpService = {
			JSONEncode = function(_, v)
				return json(v)
			end,
			JSONDecode = function(_, v)
				return serde.decode("json", v)
			end,
			GenerateGUID = function()
				return jobId
			end,
		},
		ServerStorage = Faux.conteneur("ServerStorage"),
		Workspace = Faux.conteneur("Workspace"),
	}
	rawset(services.Workspace, "GetServerTimeNow", horloge)
	local game = {
		JobId = jobId,
		ReplicatedStorage = RS,
		GetService = function(_, n)
			return services[n] or Faux.conteneur(n)
		end,
		BindToClose = function(_, fn)
			table.insert(fermeture, fn)
		end,
	}

	-- monde minimal : 4 bases sans pièces
	local bases = {}
	for i = 1, 4 do
		local sign = Faux.conteneur("Part")
		local label = instance("TextLabel")
		label.Name = "Label"
		label.Parent = sign
		bases[i] = {
			model = Faux.conteneur("Model"),
			sign = sign,
			slots = {},
			incubators = {},
			collector = Faux.conteneur("Part"),
		}
		rawset(bases[i].collector, "CFrame", (roblox :: any).CFrame.new(0, 0, 0))
	end
	local oeufs = { Caught = instance("BindableEvent"), refreshCarrySpeed = function() end }
	local remplace = {
		["src/ServerScriptService/Server/World/WorldBuilder"] = { Bases = bases },
		["src/ServerScriptService/Server/Services/EggService"] = oeufs,
	}
	if o.arene then
		local cf = (roblox :: any).CFrame
		remplace["src/ServerScriptService/Server/World/Colisee"] = {
			Refs = {
				posteA = cf.new(0, 0, 0),
				posteB = cf.new(9, 0, 0),
				plotA = cf.new(0, 0, 5),
				plotB = cf.new(9, 0, 5),
				steles = {},
			},
		}
		remplace["src/ServerScriptService/Server/Services/MoveWatchService"] = { resetPosition = function() end }
		remplace["src/ReplicatedStorage/Shared/Util/ModelFactory"] = {
			dragon = function()
				local m = Faux.conteneur("Model")
				rawset(m, "PivotTo", function() end)
				rawset(m, "GetBoundingBox", function()
					return cf.new(), (roblox :: any).Vector3.one
				end)
				return m
			end,
		}
	end

	local modules = {}
	local function charger(n)
		local path = n.__path
		if remplace[path] then
			return remplace[path]
		end
		if modules[path] ~= nil then
			return modules[path]
		end
		local data = path:match("/Data/(%w+)$")
		if data then
			modules[path] = serde.decode("json", fs.readFile(ALIAS[data] .. ".json"))
			return modules[path]
		end
		local env = {
			script = n,
			game = game,
			workspace = services.Workspace,
			require = charger,
			typeof = function(v)
				return type(v)
			end,
			warn = function(...)
				table.insert(S.avertissements, table.concat({ ... }, " "))
			end,
			task = setmetatable({
				wait = attendre,
				delay = function(t, fn, ...)
					return ltask.delay(t / ACCEL, fn, ...)
				end,
			}, { __index = ltask }),
			os = { clock = horloge, time = os.time, date = os.date },
			Instance = { new = Faux.conteneur },
			Enum = roblox and (roblox :: any).Enum,
			Random = {
				new = function()
					return {
						NextInteger = function(_, a, b)
							return math.random(a, b)
						end,
						NextNumber = function()
							return math.random()
						end,
					}
				end,
			},
		}
		for _, k in { "CFrame", "Vector3", "Vector2", "Color3", "UDim2", "UDim" } do
			env[k] = (roblox :: any)[k] or require("@lune/roblox")[k]
		end
		local src = fs.readFile(path .. ".luau")
		modules[path] = luau.load(src, { debugName = path, environment = env, injectGlobals = true })()
		return modules[path]
	end
	S.avertissements = {}

	function S.service(nom)
		return charger(noeud("src/ServerScriptService/Server/Services/" .. nom))
	end
	S.shared = function(nom)
		return charger(noeud("src/ReplicatedStorage/Shared/" .. nom))
	end

	function S.rejoindre(userId)
		local p = Faux.conteneur("Player")
		rawset(p, "UserId", userId)
		rawset(p, "DisplayName", "Joueur" .. userId)
		rawset(p, "Parent", Players)
		rawset(p, "IsFriendsWith", function()
			return false
		end)
		rawset(p, "Kick", function(self, msg)
			self.expulse = msg
		end)
		table.insert(joueurs, p)
		Players.PlayerAdded:Fire(p)
		return p
	end
	function S.quitter(p)
		table.remove(joueurs, table.find(joueurs, p))
		rawset(p, "Parent", nil)
		Players.PlayerRemoving:Fire(p)
	end
	function S.profil(p)
		return S.service("DataService").Profiles[p]
	end
	function S.attendreProfil(p)
		for _ = 1, 400 do
			if S.profil(p) then
				attendre(1)
				return S.profil(p)
			end
			attendre(1)
		end
		return nil
	end
	-- message du client, par la vraie garde (types, fréquence)
	function S.envoyer(nom, p, ...)
		S.shared("Net").event(nom).OnServerEvent:Fire(p, ...)
	end
	S.messages = {} -- états envoyés aux clients (StateSync), dans l'ordre
	S.shared("Net").event("StateSync").FireClient = function(_, p, change, partiel, retires)
		table.insert(S.messages, { joueur = p, change = change, partiel = partiel, retires = retires })
	end
	function S.fermer()
		for _, fn in fermeture do
			fn()
		end
	end

	for _, nom in
		{ "BaseService", "FusionService", "MutationService", "UpgradeService", "RollService", "RebirthService" }
	do
		S.service(nom).start()
	end
	S.service("MountService").start()
	if o.avant then
		o.avant(S)
	end
	S.service("DataService").init()
	S.service("DataService").start()
	return S
end

return Faux
