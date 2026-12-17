--!strict
-- Phase 3, lot 3 : sons ORIGINAUX des dragons (tools/synth_creature_sounds.py), joués avec certains gestes.
-- Son 3D attaché à la créature, groupe « Effets » (volume réglable), hauteur selon la taille (grand = grave).
-- Un modèle préchargé par son est copié à chaque lecture (un Sound neuf mettait ~0,33 s à démarrer, mesure CQ V3).
-- PROVISOIRE : volumes et portée à régler à l'écoute en jeu.

local SoundService = game:GetService("SoundService")
local HabitatsVol = require(game.ReplicatedStorage.Shared.Config.HabitatsVol)

local CreatureSons = {}

-- animation -> { son, volume }
CreatureSons.PAR_GESTE = {
	Salut = { "rbxassetid://135078936728428", 0.55 },
	Caresse = { "rbxassetid://81189124560838", 0.6 },
	Flaire = { "rbxassetid://123152463959391", 0.45 },
	Gratte = { "rbxassetid://121613661527566", 0.45 },
	Decollage = { "rbxassetid://80845176996769", 0.4 },
} :: { [string]: { any } }
-- V253 : sons du cycle de vol (déclenchés par Visuals, synchronisés sur les mouvements). Bruitages ORIGINAUX déjà
-- importés pour les gardiens (tools/synth_guardian_sounds.py) : battement d'ailes et pas lourd (contact au sol).
-- PROVISOIRE : à remplacer par des prises SFXMint dédiées (SONS/SELECTION_V1.md : ailes_battement, atterrissage).
CreatureSons.EVENEMENTS = {
	Battement = { "rbxassetid://121157025402918", 0.32 },
	Atterrissage = { "rbxassetid://111758387104647", 0.5 },
} :: { [string]: { any } }
local SONS = HabitatsVol.Sons
local PORTEES: { [string]: number } = {
	Battement = SONS.PorteeBattement,
	Atterrissage = SONS.PorteeAtterrissage,
	Decollage = SONS.PorteeDecollage,
}
local PORTEE = 70 -- studs
local INTERVALLE = 0.8 -- au plus un son par créature dans cet intervalle

local dossier = Instance.new("Folder")
dossier.Name = "SonsCreatures"
dossier.Parent = SoundService
local modeles: { [string]: Sound } = {}
for nom, def in CreatureSons.PAR_GESTE do
	local s = Instance.new("Sound")
	s.Name = nom
	s.SoundId = def[1]
	s.Volume = def[2]
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMinDistance = 10
	s.RollOffMaxDistance = PORTEE
	s.Parent = dossier
	modeles[nom] = s
end
for nom, def in CreatureSons.EVENEMENTS do
	local s = Instance.new("Sound")
	s.Name = nom
	s.SoundId = def[1]
	s.Volume = def[2]
	s.RollOffMode = Enum.RollOffMode.InverseTapered
	s.RollOffMinDistance = 8
	s.RollOffMaxDistance = PORTEES[nom] or PORTEE
	s.Parent = dossier
	modeles[nom] = s
end
local dernier: { [Model]: number } = setmetatable({}, { __mode = "k" }) :: any

-- V253 : nombre de sons de créatures en cours (limite globale) et de battements (limite propre).
local actifs, battements = 0, 0
local tailles: { [Model]: number } = setmetatable({}, { __mode = "k" }) :: any
local function tailleDe(model: Model): number
	local t = tailles[model]
	if not t then
		local _, ext = model:GetBoundingBox()
		t = ext.Magnitude
		tailles[model] = t
	end
	return t
end

-- Joue un son de cycle (« Battement », « Atterrissage », « Decollage ») sur la créature, si elle est assez proche et
-- si les limites de sons simultanés le permettent. force (0..1, facultatif) : volume relatif (battement puissant au
-- décollage, plus doux en croisière).
function CreatureSons.evenement(model: Model, nom: string, force: number?): boolean
	local m = modeles[nom]
	local racine = model.PrimaryPart
	if not m or not racine then
		return false
	end
	local camera = workspace.CurrentCamera
	if camera and (camera.CFrame.Position - racine.Position).Magnitude > (PORTEES[nom] or PORTEE) then
		return false
	end
	local estBattement = nom == "Battement"
	if actifs >= SONS.MaxSimultanes or (estBattement and battements >= SONS.MaxBattements) then
		return false
	end
	actifs += 1
	if estBattement then
		battements += 1
	end
	local s = m:Clone()
	s.SoundGroup = SoundService:FindFirstChild("Effets") :: SoundGroup?
	s.Volume = m.Volume * math.clamp(force or 1, 0.2, 1.3)
	-- grand dragon = plus grave ; légère variation à chaque battement (jamais deux fois le même son)
	s.PlaybackSpeed = math.clamp(7 / math.max(tailleDe(model), 1), 0.6, 1.25) * (0.93 + math.random() * 0.14)
	s.Parent = racine
	s:Play()
	local fini = false
	local function liberer()
		if fini then
			return
		end
		fini = true
		actifs -= 1
		if estBattement then
			battements -= 1
		end
		s:Destroy()
	end
	s.Ended:Once(liberer)
	task.delay(3, liberer) -- garde-fou : son jamais chargé ou parent détruit
	return true
end

function CreatureSons.jouer(model: Model, geste: string)
	if not CreatureSons.PAR_GESTE[geste] then
		return
	end
	local maintenant = os.clock()
	if maintenant - (dernier[model] or -math.huge) < INTERVALLE then
		return
	end
	-- V253 : même chemin que les sons du cycle (portée, limite de sons simultanés, hauteur selon la taille)
	if CreatureSons.evenement(model, geste) then
		dernier[model] = maintenant
	end
end

return CreatureSons
