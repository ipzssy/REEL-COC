--!strict
-- Corrections du propriétaire (2026-12-16 nuit) : récupération automatique du joueur tombé dans le vide ou coincé
-- hors des limites (logique : Shared/Logic/Recuperation, testée). Serveur autoritaire : le serveur mesure la
-- position, garde le dernier sol sûr et replace le personnage. JAMAIS de sanction : rien n'est retiré, l'œuf porté
-- est conservé (voir Recuperation.luau, règle 3), aucun signalement de mouvement (MoveWatch remis à zéro).
-- Écrit, non testé en jeu.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local Layout = require(Shared.Config.Layout)
local Espace = require(Shared.Config.Espace)
local Recuperation = require(Shared.Logic.Recuperation)
local Session = require(script.Parent.Session)
local BaseService = require(script.Parent.BaseService)
local MoveWatchService = require(script.Parent.MoveWatchService)

local RecuperationService = {}

local PAS = 0.25 -- secondes entre deux mesures
local MARGE = 8 -- PROVISOIRE : distance minimale d'un point de retour aux murs
local HAUTEUR_SOL_SUR = 30 -- PROVISOIRE : un appui plus haut (toit, arche) n'est pas un point de retour

type Suivi = { dernier: Recuperation.Point?, horsDepuis: number?, pauseJusqua: number }
local suivis: { [Player]: Suivi } = {}

-- Journal limité (les 50 dernières récupérations), consultable en Studio et par l'administration.
RecuperationService.Journal = {} :: { string }

local LIMITES: Recuperation.Limites = {
	seuil = Espace.SeuilChute,
	zNord = Espace.ZNord,
	zFin = Espace.ZFin,
	zEntree = Layout.WildEntranceZ,
	longueurBiome = Layout.BiomeLength,
	nbBiomes = Layout.BiomeCount,
	demiVillage = Layout.VillageSize.X / 2,
	demiBiome = Layout.BiomeWidth / 2,
	hauteurMurs = Espace.HauteurMurs,
	marge = MARGE,
	hauteurSolSur = HAUTEUR_SOL_SUR,
}
RecuperationService.Limites = LIMITES

local function point(v: Vector3): Recuperation.Point
	return { x = v.X, y = v.Y, z = v.Z }
end

-- Sol sous (x, z) : rayon vertical qui ignore les personnages (les murs invisibles n'ont pas CanQuery).
local function solSous(x: number, z: number, depuis: number): number?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignore = {}
	for _, pl in Players:GetPlayers() do
		if pl.Character then
			table.insert(ignore, pl.Character)
		end
	end
	params.FilterDescendantsInstances = ignore
	local hit = Workspace:Raycast(Vector3.new(x, depuis, z), Vector3.new(0, -(depuis + 60), 0), params)
	return if hit then hit.Position.Y else nil
end

function RecuperationService.recuperer(player: Player, raison: string)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local s = suivis[player]
	if not char or not root or not s then
		return
	end
	local v = Session.Volatile[player]
	local base: Recuperation.Point? = nil
	if v and v.baseIndex then
		base = point(BaseService.homeCFrame(v.baseIndex).Position)
	end
	local porteOeuf = player:GetAttribute("CarryingEgg") == true and player:GetAttribute("EggSecured") ~= true
	local p = point(root.Position)
	local cible, source = Recuperation.cible(LIMITES, p, s.dernier, porteOeuf, base)
	local y: number
	if source == "dernier_sol" or source == "base" then
		y = cible.y + 0.5
	else
		local sol = solSous(cible.x, cible.z, 60)
		y = if sol and sol < HAUTEUR_SOL_SUR then sol + 3.5 else 4
	end
	-- garde l'orientation horizontale du joueur ; vitesses remises à zéro (plus de chute en cours)
	local look = root.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	local dest = Vector3.new(cible.x, y, cible.z)
	local cf = if flat.Magnitude > 0.1 then CFrame.lookAt(dest, dest + flat) else CFrame.new(dest)
	char:PivotTo(cf)
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	MoveWatchService.resetPosition(player)
	s.pauseJusqua = os.clock() + Recuperation.Pause
	s.horsDepuis = nil
	player:SetAttribute("Recuperations", (tonumber(player:GetAttribute("Recuperations")) or 0) + 1)
	player:SetAttribute("RecupereA", Workspace:GetServerTimeNow()) -- le client peut jouer un fondu
	local line = string.format(
		"%s %d %s : (%.0f, %.0f, %.0f) -> (%.0f, %.0f, %.0f) [%s]%s",
		os.date("!%H:%M:%S"),
		player.UserId,
		raison,
		p.x,
		p.y,
		p.z,
		cible.x,
		y,
		cible.z,
		source,
		if porteOeuf then " œuf conservé" else ""
	)
	table.insert(RecuperationService.Journal, line)
	if #RecuperationService.Journal > 50 then
		table.remove(RecuperationService.Journal, 1)
	end
	print("[Recuperation] " .. line)
	Session.notify(player, "Info", "Tu es revenu sur la terre ferme.")
end

local function mesurer(player: Player, s: Suivi, now: number)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum or hum.Health <= 0 or root.Anchored or hum.Sit then
		s.horsDepuis = nil
		return
	end
	if now < s.pauseJusqua then
		return
	end
	local p = point(root.Position)
	local etat = Recuperation.etat(LIMITES, p)
	if etat == "chute" then
		RecuperationService.recuperer(player, "chute")
		return
	elseif etat == "hors" then
		s.horsDepuis = s.horsDepuis or now
		if now - (s.horsDepuis :: number) >= Recuperation.DelaiHors then
			RecuperationService.recuperer(player, "hors limites")
		end
		return
	end
	s.horsDepuis = nil
	if Recuperation.solSur(LIMITES, p, hum.FloorMaterial ~= Enum.Material.Air) then
		s.dernier = p
	end
end

function RecuperationService.start()
	local function suivre(player: Player)
		suivis[player] = { dernier = nil, horsDepuis = nil, pauseJusqua = 0 }
		player.CharacterAdded:Connect(function()
			local s = suivis[player]
			if s then
				-- nouvelle apparition : l'ancien dernier sol ne vaut plus (évite un retour vers une ancienne zone)
				s.dernier, s.horsDepuis, s.pauseJusqua = nil, nil, os.clock() + Recuperation.Pause
			end
		end)
	end
	Players.PlayerAdded:Connect(suivre)
	for _, player in Players:GetPlayers() do
		if not suivis[player] then
			suivre(player)
		end
	end
	Players.PlayerRemoving:Connect(function(player)
		suivis[player] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(PAS)
			local now = os.clock()
			for player, s in suivis do
				local ok, err = pcall(function()
					mesurer(player, s, now)
				end)
				if not ok then
					warn("[Recuperation] " .. tostring(err))
				end
			end
		end
	end)
end

return RecuperationService
