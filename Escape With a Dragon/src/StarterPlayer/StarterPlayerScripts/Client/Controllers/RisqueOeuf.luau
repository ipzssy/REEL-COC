--!strict
-- CQ final phase 1 : indicateur simple AVANT de voler un œuf : « Accessible », « Risqué » ou « Très difficile ».
-- Calculé pour CE joueur (vitesse, force, monture comprise par la vitesse réelle du personnage) avec la règle de
-- poursuite « porte ×1,2 » appliquée par le serveur. Aucun chiffre affiché : un seul mot, dans le texte de l'invite.
-- Le serveur reste seul juge de la poursuite ; ceci n'est qu'une estimation, modifiée localement.
local ProximityPromptService = game:GetService("ProximityPromptService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local GameConfig = require(game.ReplicatedStorage.Shared.Config.GameConfig)
local Catalog = require(game.ReplicatedStorage.Shared.Catalog)
local ProgressionInfo = require(game.ReplicatedStorage.Shared.Logic.ProgressionInfo)
local Sensations = require(game.ReplicatedStorage.Shared.Logic.Sensations)
local SensationsJeu = require(game.ReplicatedStorage.Shared.Config.SensationsJeu)
local State = require(script.Parent.State)
local SensationsFx = require(script.Parent.SensationsFx)
local Donnees = require(script.Parent.Parent.UI.Donnees)

local RisqueOeuf = {}

local BAL = GameConfig.Balance.Profiles[GameConfig.Balance.Active] or GameConfig.Balance.Profiles.Ancien
local CFG: ProgressionInfo.Cfg = {
	PenaltyPerKg = GameConfig.Eggs.CarrySpeedPenaltyPerKg,
	MinFactor = GameConfig.Eggs.MinCarrySpeedFactor,
	MaxStrengthLevel = GameConfig.Upgrades.Strength.Max,
	Relief = BAL.FloorStrengthRelief,
	GuardianBase = GameConfig.Guardian.BaseSpeed,
	GuardianPerBiome = BAL.GuardianSpeedPerBiome,
	Marge = 0.9,
	Biomes = 12,
	Seuils = GameConfig.Guardian.RiskThresholds, -- même règle que le mot affiché sur l'œuf
}

-- mot affiché pour cette invite (nil si ce n'est pas un œuf de nid ou si l'état n'est pas encore reçu)
function RisqueOeuf.mot(prompt: ProximityPrompt): (string?, string?)
	local biome, nid, taille =
		prompt:GetAttribute("OeufBiome"), prompt:GetAttribute("OeufNid"), prompt:GetAttribute("OeufTaille")
	local s = State.Current
	if type(biome) ~= "number" or type(nid) ~= "number" or type(taille) ~= "string" or not s then
		return nil, nil
	end
	local sz = Catalog.Sizes[taille]
	if not sz then
		return nil, nil
	end
	local v, f, nf = Donnees.mesuresPortage(s, 0, 0)
	-- à pied, mesuresPortage donne déjà la vitesse AVEC un œuf. En selle, le serveur ne garde que CarryFactor du bonus de
	-- la monture (Session.freeSpeed) ; audit F115 : compté en entier, il promettait « Accessible » à tort
	local char = Players.LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and hum.WalkSpeed > v and Players.LocalPlayer:GetAttribute("Monture") ~= nil then
		v += (hum.WalkSpeed - v) * GameConfig.Mounts.CarryFactor
	end
	local k = ProgressionInfo.facteur(sz.weightKg, BAL.CarryFloor[taille] or 0, f, nf, CFG)
	if Players.LocalPlayer:GetAttribute("IntroEtape") == "oeuf" then
		k = math.max(k, GameConfig.PremiereExperience.PortageMin) -- premier œuf : même règle que le serveur
	end
	local r = ProgressionInfo.risque(v * k, biome, nid, CFG, GameConfig.Guardian.RiskThresholds)
	return ProgressionInfo.LibelleRisque[r], r
end

-- Phase 2 (HUD) : dernier œuf regardé, pour l'indicateur de difficulté du HUD.
-- Signal : (mot, niveau, texte de l'œuf) ou (nil) quand l'invite disparaît.
RisqueOeuf.Change = Instance.new("BindableEvent")
RisqueOeuf.dernier = nil :: { mot: string, niveau: string, oeuf: string }?

-- ===== V253 « game feel » : moment de PRISE de l'œuf (purement visuel, le serveur a déjà tout décidé) =====
-- Invite déclenchée -> on retient le nid et la rareté ; quand le serveur confirme (attribut CarryingEgg du joueur),
-- arrêt sur image très court, voile et éclat à la couleur de la rareté, onde au nid, l'œuf « saute » du nid jusqu'au
-- dessus de la tête (copie locale ; le vrai œuf soudé est masqué le temps du saut), rebond, son, bandeau dès Rare.
-- Refus du serveur (nuit, baptême, distance) : CarryingEgg ne change pas, rien n'est joué.
local P = SensationsJeu.Prise
local derniereInvite: { pos: Vector3, rarete: string?, t: number }? = nil

local function onde(pos: Vector3, couleur: Color3, rayon: number)
	local p = Instance.new("Part")
	p.Name = "OndePrise"
	p.Shape = Enum.PartType.Cylinder
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.Material = Enum.Material.Neon
	p.Color = couleur
	p.Transparency = 0.2
	p.Size = Vector3.new(0.15, 1, 1)
	p.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2)
	p.Parent = Workspace:FindFirstChild("VisuelsLocaux") or Workspace
	TweenService:Create(p, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.15, rayon * 2, rayon * 2),
		Transparency = 1,
	}):Play()
	task.delay(0.55, p.Destroy, p)
end

-- l'œuf porté (soudé à la tête par le serveur)
local function oeufPorte(): BasePart?
	local char = Players.LocalPlayer.Character
	local o = char and char:FindFirstChild("Oeuf")
	return if o and o:IsA("BasePart") then o else nil
end

local function sautOeuf(oeuf: BasePart, depart: Vector3)
	local fantome = oeuf:Clone()
	for _, d in fantome:GetDescendants() do
		if d:IsA("WeldConstraint") or d:IsA("Weld") or d:IsA("ProximityPrompt") then
			d:Destroy()
		end
	end
	fantome.Anchored = true
	fantome.CanCollide, fantome.CanQuery, fantome.CanTouch = false, false, false
	fantome.Massless = true
	fantome.Parent = Workspace:FindFirstChild("VisuelsLocaux") or Workspace
	local taille = oeuf.Size
	oeuf.LocalTransparencyModifier = 1
	local t = Instance.new("NumberValue")
	t.Value = 0
	local function poser(k: number)
		if not oeuf.Parent or not fantome.Parent then
			return
		end
		local b = oeuf.Position
		local x, y, z = Sensations.arc(depart.X, depart.Y, depart.Z, b.X, b.Y, b.Z, P.SautHauteur, k)
		fantome.CFrame = CFrame.new(x, y, z) * CFrame.Angles(0, k * math.pi * 2, 0)
	end
	poser(0)
	t.Changed:Connect(poser)
	local tw = TweenService:Create(t, TweenInfo.new(P.SautDuree, Enum.EasingStyle.Linear), { Value = 1 })
	tw:Play()
	tw.Completed:Wait()
	t:Destroy()
	-- rebond à l'arrivée, puis le vrai œuf reprend sa place
	if fantome.Parent and not SensationsFx.reduit() then
		fantome.Size = taille * P.Rebond
		local r = TweenService:Create(fantome, TweenInfo.new(0.16, Enum.EasingStyle.Back), { Size = taille })
		r:Play()
		r.Completed:Wait()
	end
	fantome:Destroy()
	if oeuf.Parent then
		oeuf.LocalTransparencyModifier = 0
	end
end

local function prise()
	local inv = derniereInvite
	derniereInvite = nil
	if not inv or os.clock() - inv.t > P.FenetreSecondes then
		return
	end
	local oeuf = oeufPorte()
	local rarete = (oeuf and oeuf:GetAttribute("Rarity") :: string?) or inv.rarete or "Commun"
	local r = Catalog.Rarities[rarete]
	local ordre = if r then r.order else 1
	local couleur = Catalog.rarityTexte(rarete)
	local fx = Sensations.prise(ordre, P, SensationsJeu.RaretesMax)
	SensationsFx.arretImage(fx.arret)
	SensationsFx.flash(couleur, fx.flash, 0.35 + 0.25 * Sensations.intensite(ordre, SensationsJeu.RaretesMax))
	onde(inv.pos - Vector3.new(0, 0.6, 0), couleur, fx.onde)
	SensationsFx.eclat(inv.pos, fx.eclat, couleur, 10 + ordre)
	if ordre >= P.BandeauDes then
		SensationsFx.son("PriseOeufRare", 0.9)
		SensationsFx.bandeau(`Œuf {if r then r.name else rarete} !`, couleur, "Rapporte-le dans ta base !", 1.4)
	else
		SensationsFx.son("PriseOeuf", 0.9)
	end
	SensationsFx.PriseOeuf:Fire(rarete)
	if not oeuf then
		-- l'œuf soudé peut arriver une image après l'attribut : on l'attend un court instant
		local t0 = os.clock()
		repeat
			task.wait()
			oeuf = oeufPorte()
		until oeuf or os.clock() - t0 > 0.5
	end
	if oeuf then
		local l = Instance.new("PointLight")
		l.Color = couleur
		l.Range = fx.lumiere
		l.Brightness = 3
		l.Parent = oeuf
		TweenService:Create(l, TweenInfo.new(0.6), { Brightness = 0 }):Play()
		task.delay(0.65, l.Destroy, l)
		task.spawn(sautOeuf, oeuf, inv.pos)
	end
end

function RisqueOeuf.start()
	ProximityPromptService.PromptTriggered:Connect(function(prompt)
		if type(prompt:GetAttribute("OeufTexte")) ~= "string" then
			return
		end
		local parent = prompt.Parent
		if parent and parent:IsA("BasePart") then
			derniereInvite = {
				pos = parent.Position,
				rarete = parent:GetAttribute("Rarity") :: string?,
				t = os.clock(),
			}
		end
	end)
	Players.LocalPlayer:GetAttributeChangedSignal("CarryingEgg"):Connect(function()
		if Players.LocalPlayer:GetAttribute("CarryingEgg") == true then
			task.spawn(prise)
		end
	end)
	ProximityPromptService.PromptShown:Connect(function(prompt)
		local base = prompt:GetAttribute("OeufTexte")
		if type(base) ~= "string" then
			return
		end
		local mot, niveau = RisqueOeuf.mot(prompt)
		prompt.ObjectText = if mot then base .. " · " .. mot else base
		if mot and niveau then
			RisqueOeuf.dernier = { mot = mot, niveau = niveau, oeuf = base }
			RisqueOeuf.Change:Fire(mot, niveau, base)
		end
	end)
	ProximityPromptService.PromptHidden:Connect(function(prompt)
		if type(prompt:GetAttribute("OeufTexte")) == "string" then
			RisqueOeuf.Change:Fire(nil)
		end
	end)
end

return RisqueOeuf
