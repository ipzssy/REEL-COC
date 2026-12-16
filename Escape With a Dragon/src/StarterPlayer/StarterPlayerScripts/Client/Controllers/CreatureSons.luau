--!strict
-- Phase 3, lot 3 : sons ORIGINAUX des dragons (tools/synth_creature_sounds.py), joués avec certains gestes.
-- Son 3D attaché à la créature, groupe « Effets » (volume réglable), hauteur selon la taille (grand = grave).
-- Un modèle préchargé par son est copié à chaque lecture (un Sound neuf mettait ~0,33 s à démarrer, mesure CQ V3).
-- PROVISOIRE : volumes et portée à régler à l'écoute en jeu.

local SoundService = game:GetService("SoundService")

local CreatureSons = {}

-- animation -> { son, volume }
CreatureSons.PAR_GESTE = {
	Salut = { "rbxassetid://135078936728428", 0.55 },
	Caresse = { "rbxassetid://81189124560838", 0.6 },
	Flaire = { "rbxassetid://123152463959391", 0.45 },
	Gratte = { "rbxassetid://121613661527566", 0.45 },
	Decollage = { "rbxassetid://80845176996769", 0.4 },
} :: { [string]: { any } }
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
local dernier: { [Model]: number } = setmetatable({}, { __mode = "k" }) :: any

function CreatureSons.jouer(model: Model, geste: string)
	local m = modeles[geste]
	local racine = model.PrimaryPart
	if not m or not racine then
		return
	end
	local camera = workspace.CurrentCamera
	if camera and (camera.CFrame.Position - racine.Position).Magnitude > PORTEE then
		return
	end
	local maintenant = os.clock()
	if maintenant - (dernier[model] or -math.huge) < INTERVALLE then
		return
	end
	dernier[model] = maintenant
	local _, taille = model:GetBoundingBox()
	local s = m:Clone()
	s.SoundGroup = SoundService:FindFirstChild("Effets") :: SoundGroup?
	s.PlaybackSpeed = math.clamp(7 / math.max(taille.Magnitude, 1), 0.75, 1.25) * (0.95 + math.random() * 0.1)
	s.Parent = racine
	s:Play()
	s.Ended:Once(function()
		s:Destroy()
	end)
end

return CreatureSons
