--!strict
-- V324 (point 14 du brief) : spectacle du vol à dos de dragon. Purement LOCAL et visuel : aucune remote, aucune règle.
-- Module sans start() : appelé par Controllers/MountFx à chaque image (PreSimulation, après l'Animator).
--   * corps de la monture : pattes repliées en vol (dépliées pour se poser), tête tournée vers l'intérieur du virage
--     et gardant l'horizon, queue qui ondule plus fort avec l'effort et fait contrepoids dans les virages ;
--   * joueur local seulement : vent (boucle sonore dont volume et hauteur suivent la vitesse), lignes de vitesse qui
--     défilent autour du cavalier, particules de l'élément du dragon derrière la monture.
-- Réduction : Réglages > « Effets visuels » (aucun / légers / complets) × « Réduire les animations » × profil graphique
-- (SensationsVol.niveauEffets). Valeurs PROVISOIRES : Config/Sensations.Spectacle. ÉCRIT, NON TESTÉ EN JEU :
-- les axes des os (X = hausser, Y = tourner) sont ceux du squelette des lézards et gardiens, à vérifier en jeu.
local Workspace = game:GetService("Workspace")

local Shared = game.ReplicatedStorage.Shared
local Sensations = require(Shared.Config.Sensations)
local SensationsVol = require(Shared.Logic.SensationsVol)
local ModelFactory = require(Shared.Util.ModelFactory)
local GraphicsProfile = require(script.Parent.GraphicsProfile)
local State = require(script.Parent.State)

local VolSpectacle = {}
local SP = Sensations.Spectacle

-- Son livré avec le client Roblox (chute libre du personnage : souffle d'air), en attendant le vent original
-- (SONS/SELECTION_V1.md « vent_vol_continu », à téléverser par le propriétaire).
VolSpectacle.SonVent = "rbxasset://sounds/action_falling.ogg"

local function reglages(): { [string]: any }
	local s = State.Current
	local r = s and s.settings
	return if type(r) == "table" then r else {}
end

-- Niveau des effets (0..1) d'après les réglages du joueur et le profil graphique.
function VolSpectacle.niveau(): number
	local r = reglages()
	return SensationsVol.niveauEffets(r.effects, r.reduceMotion == true, GraphicsProfile.get().particles, SP :: any)
end

function VolSpectacle.volumeEffets(): number
	local v = reglages().volEffets
	return if type(v) == "number" then math.clamp(v, 0, 1) else 1
end

-- ===== Corps de la monture =====
export type Corps = {
	tete: Bone?,
	cou: Bone?,
	queue: { Bone },
	repli: number, -- 0 : pattes dépliées · 1 : repliées
	ecrit: { [Bone]: CFrame }, -- dernière transformation écrite (pour ne jamais cumuler d'une image à l'autre)
	ajout: { [Bone]: CFrame },
}

function VolSpectacle.preparerCorps(model: Model): Corps
	local c: Corps = { tete = nil, cou = nil, queue = {}, repli = 0, ecrit = {}, ajout = {} }
	local q: { [number]: Bone } = {}
	for _, d in model:GetDescendants() do
		if d:IsA("Bone") then
			if d.Name == "Tete" then
				c.tete = d
			elseif d.Name == "Cou" or d.Name == "Cou1" then -- audit : l'os s'appelle Cou1, le cou ne suivait jamais
				c.cou = d
			else
				local k = tonumber(string.match(d.Name, "^Queue(%d)$"))
				if k then
					q[k] = d
				end
			end
		end
	end
	for k = 1, 4 do
		if q[k] then
			table.insert(c.queue, q[k])
		end
	end
	return c
end

-- Ajoute une rotation à la pose de l'image SANS cumul : si l'Animator n'a pas réécrit l'os depuis la dernière image,
-- on retire d'abord notre ajout précédent.
local function ajouter(c: Corps, bone: Bone, rot: CFrame)
	local base = bone.Transform
	local ecrit, ajout = c.ecrit[bone], c.ajout[bone]
	if ecrit and ajout and base == ecrit then
		base = base * ajout:Inverse()
	end
	local t = base * rot
	bone.Transform = t
	c.ecrit[bone], c.ajout[bone] = t, rot
end

local REPLI_HAUT = { ["Epaule.L"] = true, ["Epaule.R"] = true, ["Cuisse.L"] = true, ["Cuisse.R"] = true }

-- etat : état de vol (« Vol », « Plane », « Decollage »…, nil au sol) ; effort : 0..1 (vitesse / élan).
function VolSpectacle.animerCorps(
	c: Corps,
	pattes: { { bone: Bone } },
	etat: string?,
	roulis: number,
	tangage: number,
	effort: number,
	dt: number,
	horloge: number
)
	c.repli = SensationsVol.repliPattes(c.repli, etat or "Sol", dt, SP :: any)
	if c.repli > 0.01 then
		for _, l in pattes do
			local a = (if REPLI_HAUT[l.bone.Name] then SP.PattesRepli else SP.PattesRepliBas) * c.repli
			ajouter(c, l.bone, CFrame.Angles(a, 0, 0))
		end
	end
	if not etat then
		return
	end
	local lacet, tang = SensationsVol.tete(roulis, tangage, SP :: any)
	if c.cou then
		ajouter(c, c.cou, CFrame.Angles(tang * 0.5, lacet * 0.5, 0))
	end
	if c.tete then
		ajouter(c, c.tete, CFrame.Angles(tang * 0.5, lacet * 0.5, 0))
	end
	for k, b in c.queue do
		ajouter(c, b, CFrame.Angles(0, SensationsVol.queue(horloge, k, roulis, effort, SP :: any), 0))
	end
end

-- ===== Effets du joueur local =====
type Local = {
	vent: Sound,
	porteur: Part, -- pièce invisible devant le cavalier : source des lignes de vitesse
	lignes: ParticleEmitter,
	element: ParticleEmitter?,
	elementDe: Instance?,
}
local loc: Local? = nil

local function dossier(): Instance
	return Workspace.CurrentCamera or Workspace
end

local function creerLocal(): Local
	local vent = Instance.new("Sound")
	vent.Name = "VentVol"
	vent.SoundId = VolSpectacle.SonVent
	vent.Looped = true
	vent.Volume = 0
	vent.Parent = game:GetService("SoundService")
	local porteur = Instance.new("Part")
	porteur.Name = "LignesVitesse"
	porteur.Anchored = true
	porteur.CanCollide, porteur.CanQuery, porteur.CanTouch = false, false, false
	porteur.Transparency = 1
	porteur.Size = Vector3.new(26, 16, 1)
	porteur.Parent = dossier()
	local pe = Instance.new("ParticleEmitter")
	pe.Name = "Lignes"
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Shape = Enum.ParticleEmitterShape.Box
	pe.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
	pe.EmissionDirection = Enum.NormalId.Front
	pe.Orientation = Enum.ParticleOrientation.VelocityParallel
	pe.Squash = NumberSequence.new(-2.5) -- étirées le long du mouvement : des traits, pas des points
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.08), NumberSequenceKeypoint.new(1, 0.02) })
	pe.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0.45),
		NumberSequenceKeypoint.new(1, 1),
	})
	pe.LightEmission = 0.6
	pe.Color = ColorSequence.new(Color3.fromRGB(235, 245, 255))
	pe.Lifetime = NumberRange.new(0.35, 0.5)
	pe.Speed = NumberRange.new(60, 90)
	pe.Rate = 0
	pe.Parent = porteur
	return { vent = vent, porteur = porteur, lignes = pe, element = nil, elementDe = nil }
end

local function emetteurElement(parent: Instance, element: string): ParticleEmitter
	local couleur = (ModelFactory.ElementColors :: any)[element] or Color3.fromRGB(255, 255, 255)
	local pe = Instance.new("ParticleEmitter")
	pe.Name = "SillageElement"
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.EmissionDirection = Enum.NormalId.Back
	pe.Color = ColorSequence.new(couleur, couleur:Lerp(Color3.new(1, 1, 1), 0.4))
	pe.LightEmission = 0.8
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) })
	pe.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) })
	pe.Lifetime = NumberRange.new(0.6, 1)
	pe.Speed = NumberRange.new(4, 8)
	pe.SpreadAngle = Vector2.new(25, 25)
	pe.Rate = 0
	pe.Parent = parent
	return pe
end

-- Un pas d'effets pour la monture du joueur local. racineMonture : pièce du modèle de la monture (sillage élémentaire).
function VolSpectacle.majLocal(
	enVol: boolean,
	vitesse: number,
	elan: number,
	cavalier: BasePart,
	racineMonture: BasePart?,
	element: string?
)
	if not loc then
		if not enVol then
			return
		end
		loc = creerLocal()
	end
	local l = loc :: Local
	local niveau = VolSpectacle.niveau()
	-- vent : volume selon la vitesse × volume des effets du joueur (le son n'est pas un « effet visuel »)
	local vol, hauteur = SensationsVol.vent(vitesse, elan, enVol, SP :: any)
	l.vent.Volume = vol * VolSpectacle.volumeEffets()
	l.vent.PlaybackSpeed = hauteur
	if enVol and not l.vent.IsPlaying then
		l.vent:Play()
	elseif not enVol and l.vent.IsPlaying then
		l.vent:Stop()
	end
	local lignes, taux = SensationsVol.tauxEffets(vitesse, elan, enVol, niveau, SP :: any)
	l.lignes.Rate = lignes
	if lignes > 0 then
		-- devant le cavalier, face à lui : les traits filent vers l'arrière, autour de la caméra
		local avant = cavalier.AssemblyLinearVelocity * Vector3.new(1, 0.4, 1)
		if avant.Magnitude > 1 then
			local d = avant.Unit
			local pos = cavalier.Position + d * 22 + Vector3.new(0, 3, 0)
			l.porteur.CFrame = CFrame.lookAt(pos, pos - d)
		end
		l.lignes.Speed = NumberRange.new(vitesse * 1.3, vitesse * 1.8)
	end
	-- sillage élémentaire
	if racineMonture and element and l.elementDe ~= racineMonture then
		if l.element then
			l.element:Destroy()
		end
		l.element = emetteurElement(racineMonture, element)
		l.elementDe = racineMonture
	end
	if l.element then
		l.element.Rate = taux
	end
end

function VolSpectacle.nettoyer()
	local l = loc
	if not l then
		return
	end
	loc = nil
	l.vent:Destroy()
	l.porteur:Destroy()
	if l.element then
		l.element:Destroy()
	end
end

return VolSpectacle
