--!strict
-- Crochet de TEST réservé à Roblox Studio (jamais actif en jeu publié : Main ne le démarre que si RunService:IsStudio()).
-- Sert aux tests de charge : un script lancé depuis Studio ne partage pas l'état des modules du serveur,
-- il passe donc par cette BindableFunction (ServerStorage.StudioTest).
--   Invoke("fillBase", userId?) : 21 emplacements, 21 dragons variés, 10 lézards actifs.
--   Invoke("fillOthers")        : remplit VISUELLEMENT les bases 2 à 4 (21 dragons en vol + 10 lézards chacune,
--                                  Rebirths variés) pour mesurer les performances « 4 bases pleines » à 1 joueur.
--   Invoke("stats")             : nombre d'instances par base.
--   Invoke("grant", amount)     : phase 6 — crédite `amount` (simule du temps de jeu entre deux étapes du parcours
--                                  de progression ; toutes les dépenses restent faites par les vrais menus).
--   Invoke("profile")           : résumé du profil (argent, emplacements, Rebirth, améliorations, dragons).
--   Invoke("snapshot")          : état détaillé et comparable (dragons, mutations, lézards, œufs, lastSeen...).
--   Invoke("export")            : sauvegarde JSON en mémoire du 1er joueur (après sa déconnexion réelle).
--   Invoke("kick")              : déconnecte réellement le 1er joueur (PlayerRemoving -> sauvegarde réelle).
--   Invoke("foreignLock", age)  : pose le verrou d'un AUTRE serveur, vieux de `age` s, sur la sauvegarde.
--   Invoke("saveNow")           : sauvegarde immédiate (DataService.save) ; renvoie le succès.
--   Invoke("failWrites", n)     : les n prochaines écritures DataStore échouent (gestion d'erreur).
--   Invoke("crash")             : fermeture inattendue simulée (plus aucune écriture, verrou laissé).
--   Invoke("upgrade", "Strength=10") : niveau d'amélioration ; Invoke("chase") : état des poursuites.
--   Invoke("info")              : identifiant du serveur, DataStore réel ou mémoire.

local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")

local Shared = game.ReplicatedStorage.Shared
local GameConfig = require(Shared.Config.GameConfig)
local Catalog = require(Shared.Catalog)
local Session = require(script.Parent.Services.Session)
local BaseService = require(script.Parent.Services.BaseService)
local DataService = require(script.Parent.Services.DataService)
local HttpService = game:GetService("HttpService")

local StudioTestHook = {}

local function sortedKeys(t: { [string]: any }): { string }
	local keys = {}
	for k in t do
		table.insert(keys, k)
	end
	table.sort(keys)
	return keys
end

local function fillBase(player: Player): string
	local profile = Session.profile(player)
	if not profile then
		return "pas de profil"
	end
	profile.productionSlots = GameConfig.Base.MaxProductionSlots
	local species = sortedKeys(Catalog.Dragons)
	local sizes = sortedKeys(Catalog.Sizes)
	local mutations = sortedKeys(Catalog.Mutations)
	local n = 0
	for _ in profile.dragons do
		n += 1
	end
	local i = 0
	while n < GameConfig.Base.MaxProductionSlots do
		i += 1
		BaseService.createDragon(
			profile,
			species[(i - 1) % #species + 1],
			sizes[(i - 1) % #sizes + 1],
			mutations[(i - 1) % #mutations + 1]
		)
		n += 1
	end
	profile.upgrades.LizardSlots = GameConfig.Upgrades.LizardSlots.Max
	local lizards = sortedKeys(Catalog.Lizards)
	for k = 1, 10 do
		local uid = tostring(os.clock()) .. "_" .. k
		profile.lizards["test" .. k .. "_" .. string.sub(uid, -4)] =
			{ species = lizards[(k * 7 - 1) % #lizards + 1], obtainedAt = os.time() }
	end
	BaseService.refreshSlots(player)
	Session.sync(player)
	return ("base remplie : %d dragons, lézards actifs max"):format(n)
end

local function fillOthers(): string
	local monde = workspace:FindFirstChild("Monde")
	local species = sortedKeys(Catalog.Dragons)
	local lizards = sortedKeys(Catalog.Lizards)
	local now = workspace:GetServerTimeNow()
	local filled = 0
	for b = 2, 4 do
		local base = monde and monde:FindFirstChild("Base" .. b)
		if not base or base:GetAttribute("OwnerUserId") then
			continue
		end
		base:SetAttribute("Rebirths", (b - 1) * 3)
		for i = 1, GameConfig.Base.MaxProductionSlots do
			local slot = base:FindFirstChild("Perchoir" .. i)
			if slot then
				slot:SetAttribute("Unlocked", true)
				slot:SetAttribute("DragonSpecies", species[(i + b * 5) % #species + 1])
				slot:SetAttribute("TripDuration", 8 + (i % 5))
				slot:SetAttribute("TripStart", now - (i * 0.7) % 8)
			end
		end
		local f = base:FindFirstChild("Travailleurs") or Instance.new("Folder")
		f.Name = "Travailleurs"
		f.Parent = base
		for k = 1, 10 do
			local obj = Instance.new("Configuration")
			obj.Name = "LezardTest" .. k
			obj:SetAttribute("Species", lizards[(k * 7 + b * 13) % #lizards + 1])
			obj:SetAttribute("Phase", if k % 2 == 0 then "ToSell" else "ToCollector")
			obj:SetAttribute("PhaseStart", now - k * 0.4)
			obj:SetAttribute("PhaseDuration", 6)
			obj.Parent = f
		end
		filled += 1
	end
	return ("%d bases remplies visuellement"):format(filled)
end

local function stats(): string
	local out = {}
	local monde = workspace:FindFirstChild("Monde")
	for b = 1, 4 do
		local base = monde and monde:FindFirstChild("Base" .. b)
		if base then
			table.insert(out, ("Base%d=%d"):format(b, #base:GetDescendants()))
		end
	end
	table.insert(out, "workspace=" .. #workspace:GetDescendants())
	return table.concat(out, " ")
end

function StudioTestHook.start()
	local fn = Instance.new("BindableFunction")
	fn.Name = "StudioTest"
	fn.OnInvoke = function(command: string, userId: number?)
		if command == "fillBase" then
			local player = if userId then Players:GetPlayerByUserId(userId) else Players:GetPlayers()[1]
			return if player then fillBase(player) else "aucun joueur"
		elseif command == "upgrade" then
			-- Invoke("upgrade", "Strength=10") : fixe un niveau d'amélioration (tests de transport/poursuite)
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			local name, lvl = string.match(tostring(userId), "^(%w+)=(%d+)$")
			if not profile or not name then
				return "usage : upgrade Nom=niveau"
			end
			profile.upgrades[name] = tonumber(lvl)
			Session.sync(player)
			return `{name} = {lvl} ; force {Session.strength(profile)} ; bonus vitesse {Session.speedBonus(profile)}`
		elseif command == "indexCat" then
			-- Invoke("indexCat", "Commun") : découvre toute une catégorie d'Index (rareté, lizards, mutations,
			-- sizes) puis renvoie les bonus ; Invoke("indexCat", "reset") vide l'Index.
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			if not profile then
				return "aucun joueur"
			end
			local which = tostring(userId)
			if which == "reset" then
				for kind in profile.index do
					profile.index[kind] = {}
				end
				Session.discover(profile, "eggs", "__reset") -- invalide le cache des bonus
				profile.index.eggs = {}
			else
				local cat = Catalog.indexCatalog()
				if cat[which] then
					for _, id in cat[which] do
						Session.discover(profile, which, id)
					end
				else
					for _, d in Catalog.DragonList do
						if d.rarity == which then
							Session.discover(profile, "dragons", d.id)
						end
					end
				end
			end
			Session.sync(player)
			local b = Session.indexBonus(profile)
			return string.format(
				"argent %+.0f%% vitesse %+.0f%% chance %+.0f%% force %+.0f%% incub %+.0f%% récolte %+.0f%% prod %+.0f%% | force=%.1f vitesse=%.1f vente x%.3f",
				b.money * 100,
				b.speed * 100,
				b.luck * 100,
				b.strength * 100,
				b.incubation * 100,
				b.harvest * 100,
				b.production * 100,
				Session.strength(profile),
				GameConfig.Player.BaseWalkSpeed + Session.speedBonus(profile),
				Session.sellMultiplier(player, profile)
			)
		elseif command == "item" then
			-- Invoke("item", "FioleOr=3") : donne des fioles de mutation (les sources en jeu viennent en phase 9+)
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			local id, n = string.match(tostring(userId), "^(%w+)=(%d+)$")
			if not profile or not id or not Catalog.MutationItems[id] then
				return "usage : item FioleOr=3"
			end
			profile.items = profile.items or {}
			profile.items[id] = (profile.items[id] or 0) + tonumber(n) :: number
			Session.sync(player)
			return `{id} = {profile.items[id]}`
		elseif command == "mutShowcase" then
			-- Invoke("mutShowcase", "Braisillon") : la même espèce avec les 8 mutations, alignée au village (captures)
			local ModelFactory = require(game.ReplicatedStorage.Shared.Util.ModelFactory)
			local old = workspace:FindFirstChild("VitrineMutations")
			if old then
				old:Destroy()
			end
			local folder = Instance.new("Folder")
			folder.Name = "VitrineMutations"
			local sp = Catalog.Dragons[tostring(userId)] or Catalog.DragonList[1]
			for i, m in Catalog.MutationList do
				local model = ModelFactory.dragon(sp :: any, m.id)
				model:PivotTo(CFrame.new(-56 + (i - 1) * 16, 3, -120) * CFrame.Angles(0, math.pi, 0))
				model.Parent = folder
			end
			folder.Parent = workspace
			return "vitrine : " .. sp.name
		elseif command == "egg" then
			-- Invoke("egg", "OeufPrairie") : un œuf dans l'inventaire (contenu tiré par le vrai EggService)
			local EggService = require(script.Parent.Services.EggService)
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			local c = EggService.rollContent(tostring(userId))
			if not profile or not c then
				return "usage : egg OeufPrairie"
			end
			local uid = DataService.newUid(profile)
			profile.eggs[uid] = {
				eggId = c.eggId,
				rarity = c.rarity,
				size = c.size,
				species = c.species,
				mutation = c.mutation,
				rarityHint = c.rarity,
				state = "inventory",
			}
			Session.sync(player)
			return `œuf {uid} : {c.eggId} {c.rarity} {c.size} mutation tirée {c.mutation}`
		elseif command == "ripen" then
			-- Invoke("ripen") : les œufs en incubation sont prêts tout de suite (test d'éclosion)
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			local n = 0
			for _, e in (profile and profile.eggs or {}) do
				if e.state == "incubating" then
					e.startedAt = os.time() - (e.required or 0) - 1 -- l'éclosion lit startedAt + required
					e.readyAt = os.time() - 1
					n += 1
				end
			end
			return `{n} œuf(s) prêt(s)`
		elseif command == "dragon" then
			-- Invoke("dragon", "Braisillon=Normal") : crée un dragon (taille Moyen) via le vrai BaseService
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			local sp, mut = string.match(tostring(userId), "^(%w+)=(%w+)$")
			if not profile or not sp then
				return "usage : dragon Espece=Mutation"
			end
			local uid = BaseService.createDragon(profile, sp, "Moyen", mut :: string)
			BaseService.refreshSlots(player)
			Session.sync(player)
			return `dragon {uid} : {sp} {mut}`
		elseif command == "ride" then
			-- Invoke("ride", "Braisillon") : dragon Grand de l'espèce en monture, TOUTES les selles offertes (test)
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			if not profile then
				return "aucun joueur"
			end
			for _, z in GameConfig.Saddles do
				profile.saddles[z.id] = true
			end
			-- Invoke("ride", "Braisillon=Cuir") : selle choisie (Royale par défaut)
			local req = string.split(tostring(userId), "=")
			profile.saddle = req[2] or "Royale"
			local uid = BaseService.createDragon(profile, req[1], "Grand", req[3] or "Normal")
			if not uid then
				return "espèce inconnue"
			end
			local Mount = require(script.Parent.Services.MountService) :: any
			Mount.dismount(player)
			local ok, why = Mount.setRole(player, uid, "mount")
			if ok then
				ok, why = Mount.mount(player)
			end
			Session.sync(player)
			return `monture {uid} : {ok} {why or ""}`
		elseif command == "noSaddles" then
			-- Invoke("noSaddles") : retire toutes les selles (test d'achat réel)
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			if not profile then
				return "aucun joueur"
			end
			profile.saddles, profile.saddle = {}, ""
			Session.sync(player)
			return "selles retirées"
		elseif command == "chase" then
			-- état des poursuites : gardiens en chasse (biome, position Z) et porteur (biome, sécurisé)
			local out = {}
			for _, g in workspace:GetDescendants() do
				if g:IsA("BasePart") and g:GetAttribute("Guardian") and g:GetAttribute("Chasing") then
					table.insert(out, `G{g:GetAttribute("Guardian")}@z{math.floor(g.Position.Z)}`)
				end
			end
			for _, p in Players:GetPlayers() do
				local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
				table.insert(
					out,
					`{p.Name}: z{if r then math.floor(r.Position.Z) else "?"} œuf={tostring(
						p:GetAttribute("CarryingEgg")
					)} sécurisé={tostring(p:GetAttribute("EggSecured"))}`
				)
			end
			return table.concat(out, " | ")
		elseif command == "voleur" then
			-- Invoke("voleur", "3=1=200") : voleur de TEST (personnage sans compte) au nid 1 du biome 3 ; il vole l'œuf
			-- par le vrai EggService.pickUp puis court vers le village. 3e nombre : durée max en secondes.
			-- État lisible dans workspace.VoleurTest<n> (attributs Etat, Z).
			local EggService = require(script.Parent.Services.EggService) :: any
			local req = string.split(tostring(userId), "=")
			local biome, index = tonumber(req[1]) or 1, tonumber(req[2]) or 1
			local tag = tonumber(req[4]) or index -- 4e nombre : numéro du voleur (plusieurs voleurs d'un même nid)
			local nest = EggService.nestAt(biome, index)
			if not nest or not nest.model then
				return "nid vide"
			end
			local rig = Players:CreateHumanoidModelFromDescription(
				Instance.new("HumanoidDescription"),
				Enum.HumanoidRigType.R15
			)
			rig.Name = "VoleurTest" .. tag
			local hum = rig:FindFirstChildOfClass("Humanoid") :: Humanoid
			hum.WalkSpeed = GameConfig.Player.BaseWalkSpeed
			rig.Parent = workspace
			local p = nest.part.Position
			rig:PivotTo(CFrame.new(p.X - math.sign(p.X) * 12, 5, p.Z))
			local root = rig:FindFirstChild("HumanoidRootPart") :: BasePart
			root:SetNetworkOwner(nil)
			-- faux joueur : mêmes champs que ceux lus par EggService, aucun profil ni sauvegarde
			local fake = {
				Name = rig.Name,
				UserId = -tag,
				Parent = Players,
				Character = rig,
				SetAttribute = function(_, k: string, v: any)
					rig:SetAttribute(k, v)
				end,
				GetAttribute = function(_, k: string)
					return rig:GetAttribute(k)
				end,
			} :: any
			local notify = Session.notify
			Session.notify = function(who: any, kind: string, text: string)
				if typeof(who) == "Instance" then
					notify(who :: any, kind, text)
				else
					rig:SetAttribute("Etat", text)
				end
			end
			Session.Volatile[fake] = { baseIndex = 0, stunnedUntil = 0, friendCount = 0, joinedAt = os.time() } :: any
			task.wait(0.5)
			EggService.pickUp(fake, nest)
			local stop = os.clock() + (tonumber(req[3]) or 120)
			rig:GetAttributeChangedSignal("Deconnecter"):Connect(function()
				-- déconnexion simulée : même traitement que PlayerRemoving, puis le personnage disparaît
				EggService.simulateLeave(fake)
				Session.Volatile[fake] = nil
				rig:Destroy()
			end)
			task.spawn(function()
				while os.clock() < stop and rig.Parent and root.Position.Z < -190 do
					hum:MoveTo(Vector3.new(0, root.Position.Y, math.min(root.Position.Z + 30, -180)))
					task.wait(0.3)
				end
				rig:SetAttribute("Arrive", root.Position.Z >= -200)
				task.wait(8)
				if rig.Parent then
					EggService.finishTestThief(fake)
				end
				Session.Volatile[fake] = nil
				rig:Destroy()
			end)
			return `{rig.Name} : œuf en main {tostring(rig:GetAttribute("CarryingEgg"))}`
		elseif command == "vitesse" then
			-- Invoke("vitesse") : état de l'entraînement et des explorateurs (phase 9), vitesse réelle calculée
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			if not profile then
				return "aucun joueur"
			end
			local roles = {}
			for uid, l in profile.lizards do
				table.insert(roles, `{uid}:{l.species}:{l.role or "recolte"}:{l.level or 0}`)
			end
			table.sort(roles)
			local t = profile.training or {}
			return string.format(
				"argent=%d palier=%s progres=%.1f paye=%s | places explo=%d bonus explo=%.4f | vitesse libre=%.2f | %s",
				profile.money,
				tostring(t.level),
				t.progress or 0,
				tostring(t.unlocked),
				profile.explorerSlots or 0,
				Session.explorerBonus(profile, false),
				Session.freeSpeed(player),
				table.concat(roles, " ")
			)
		elseif command == "oeufs" then
			-- Invoke("oeufs", "2") : bilan des nids et des gardiens du biome 2 (aucun œuf dupliqué ni perdu)
			local EggService = require(script.Parent.Services.EggService) :: any
			return EggService.audit(tonumber(tostring(userId)) or 1)
		elseif command == "fillOthers" then
			return fillOthers()
		elseif command == "stats" then
			return stats()
		elseif command == "grant" then
			local player = Players:GetPlayers()[1]
			if player and typeof(userId) == "number" then
				Session.addMoney(player, userId, "studio")
				Session.sync(player)
				return "crédité " .. tostring(userId)
			end
			return "aucun joueur"
		elseif command == "profile" then
			local player = Players:GetPlayers()[1]
			local profile = player and Session.profile(player)
			if not profile then
				return "pas de profil"
			end
			local ups = {}
			for k, v in profile.upgrades do
				table.insert(ups, k .. "=" .. tostring(v))
			end
			table.sort(ups)
			local ds = {}
			for _, d in profile.dragons do
				table.insert(
					ds,
					("%s(niv%d,vol%d,slot%s)"):format(d.species, d.level or 1, d.speedLevel or 0, tostring(d.slot))
				)
			end
			local liz = 0
			for _ in profile.lizards do
				liz += 1
			end
			return ("argent=%d emplacements=%d rebirths=%d lezards=%d | %s | %s"):format(
				profile.money,
				profile.productionSlots,
				profile.rebirths,
				liz,
				table.concat(ups, ","),
				table.concat(ds, " ")
			)
		elseif command == "snapshot" then
			local player = Players:GetPlayers()[1]
			local p = player and Session.profile(player)
			if not p then
				return "pas de profil"
			end
			local ds = {}
			for uid, d in p.dragons do
				table.insert(
					ds,
					("%s:%s/niv%d/vol%d/%s/%s/slot%s"):format(
						uid,
						d.species,
						d.level or 1,
						d.speedLevel or 0,
						tostring(d.mutation),
						tostring(d.size),
						tostring(d.slot)
					)
						.. (if d.role then "/" .. d.role else "")
						.. (if d.locked then "/verrou" else "")
				)
			end
			table.sort(ds)
			local idx = {}
			for kind, t in p.index do
				table.insert(idx, kind .. "=" .. #sortedKeys(t))
			end
			table.sort(idx)
			local lz = {}
			for uid, l in p.lizards do
				table.insert(lz, uid .. ":" .. tostring(l.species or l.id or "?") .. (if l.active then "*" else ""))
			end
			table.sort(lz)
			local eg = {}
			for uid, e in p.eggs do
				table.insert(
					eg,
					("%s:%s/%s/pret-dans-%ds"):format(
						uid,
						tostring(e.state),
						tostring(e.eggId or e.rarity),
						math.floor((e.readyAt or 0) - os.time())
					)
				)
			end
			table.sort(eg)
			local ups = {}
			for k, v in p.upgrades do
				table.insert(ups, k .. "=" .. tostring(v))
			end
			table.sort(ups)
			return HttpService:JSONEncode({
				money = p.money,
				slots = p.productionSlots,
				rebirths = p.rebirths,
				upgrades = table.concat(ups, ","),
				dragons = ds,
				lizards = lz,
				eggs = eg,
				collector = p.collector,
				saddle = p.saddle,
				saddles = table.concat(sortedKeys(p.saddles), ","),
				items = p.items,
				index = table.concat(idx, ","),
				lastSeenAgo = os.time() - (p.lastSeen or 0),
				nextUid = p.nextUid,
			})
		elseif command == "export" then
			-- Enregistrement brut (DataStore RÉEL si l'accès API est actif, sinon mémoire)
			return DataService.studioRaw("P_" .. tostring(userId or Players:GetPlayers()[1].UserId))
		elseif command == "kick" then
			local player = Players:GetPlayers()[1]
			if player then
				player:Kick("Test de déconnexion (Studio)")
				return "déconnecté"
			end
			return "aucun joueur"
		elseif command == "foreignLock" then
			local player = Players:GetPlayers()[1]
			local key = "P_" .. tostring(if player then player.UserId else 0)
			local res = DataService.studioRaw(key, function(stored)
				stored.lock = { jobId = "AUTRE_SERVEUR", time = os.time() - (userId or 0) }
				return stored
			end)
			return if res then "verrou étranger posé" else "pas de sauvegarde"
		elseif command == "failWrites" then
			DataService.debug.failWrites = userId or 1
			return "prochaines écritures en échec : " .. tostring(DataService.debug.failWrites)
		elseif command == "crash" then
			-- Fermeture inattendue simulée : plus aucune écriture (ni départ, ni BindToClose), verrou laissé en place
			DataService.debug.frozen = true
			for _, p in Players:GetPlayers() do
				p:Kick("Test : fermeture inattendue du serveur (Studio)")
			end
			return "serveur gelé, joueurs expulsés sans sauvegarde"
		elseif command == "info" then
			return ("serveur=%s DataStore réel=%s verrou mort après %ds"):format(
				DataService.SERVER_ID,
				tostring(DataService.usingRealStore()),
				DataService.LOCK_STALE_SECONDS
			)
		elseif command == "schema" then
			-- Refonte V2 (phase 1) : version de la sauvegarde chargée, empreinte d'inventaire, incohérences, lecture seule
			local player = Players:GetPlayers()[1]
			local p = player and Session.profile(player)
			if not p then
				return "pas de profil"
			end
			local ProfileSchema = require(game.ReplicatedStorage.Shared.Logic.ProfileSchema)
			local fp = ProfileSchema.fingerprint(p)
			local bonus = {}
			for k, v in p.econBonuses or {} do
				table.insert(bonus, k .. "=" .. tostring(v))
			end
			table.sort(bonus)
			return ("schema=%s argent=%s rebirths=%d dragons=%d lezards=%d oeufs=%d nextUid=%s assistance=%s bonus[%s] incoherences=%d lectureSeule=%s essai=%s"):format(
				tostring(p.schema),
				tostring(p.money),
				fp.rebirths,
				fp.dragons,
				fp.lizards,
				fp.eggs,
				tostring(p.nextUid),
				tostring(p.assistance and p.assistance.level),
				table.concat(bonus, ","),
				#ProfileSchema.check(p, false),
				tostring(DataService.readOnly[player.UserId] == true),
				tostring(DataService.isTrialKey(player))
			)
		elseif command == "assist" then
			-- Refonte V2 (phase 1) : état de l'assistance ; arg facultatif « fait=<événement> », « niveau=<niveau> »,
			-- « chemin=on|off », « plus_tard » ou « argent=<n> » (profils d'essai seulement pour l'argent)
			local player = Players:GetPlayers()[1]
			local p = player and Session.profile(player)
			if not p then
				return "pas de profil"
			end
			local AssistanceService = require(script.Parent.Services.AssistanceService) :: any
			local a = tostring((userId :: any) or "")
			local cle, val = a:match("^(%w+)=(.+)$")
			if cle == "fait" then
				AssistanceService.fact(player, val, 1)
			elseif cle == "niveau" then
				p.assistance.level = val
			elseif cle == "chemin" then
				p.assistance.path = val == "on"
			elseif cle == "argent" and DataService.isTrialKey(player) then
				p.money = tonumber(val) or p.money
			end
			AssistanceService.refresh(player)
			Session.sync(player)
			local v: { [string]: any } = (Session.assistView and Session.assistView(player)) or {}
			local done, gr = sortedKeys(v.done or {}), sortedKeys(v.grimoire or {})
			return ("conseil=%s niveau=%s chemin=%s porteOeuf=%s appris[%d]=%s grimoire=%d"):format(
				tostring(v.hint),
				tostring(v.level),
				tostring(v.path),
				tostring(Session.Volatile[player] and Session.Volatile[player].carryingEgg ~= nil),
				#done,
				table.concat(done, ","),
				#gr
			)
		elseif command == "saveNow" then
			local player = Players:GetPlayers()[1]
			return if player then tostring(DataService.save(player, false)) else "aucun joueur"
		end
		return "commande inconnue"
	end
	fn.Parent = ServerStorage
	warn("[StudioTestHook] actif (Studio uniquement)")
end

return StudioTestHook
