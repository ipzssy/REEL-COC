--!strict
-- V315 (2026-12-19) : sculptures ORIGINALES modelées dans Blender (blender/scripts/sculptures_v315.py), importées dans
-- ReplicatedStorage.Assets.Decor.<Nom> par tools/studio/install_sculptures.luau (pivot = centre de la base posée au sol,
-- avant = -Z). Sans modèle importé (tests Lune, place sans assets) : nil, l'appelant garde son assemblage de pièces.
--   TeteDragon : MeshPart « Tete » (pierre), « Cornes » (ivoire), « Yeux » (néon)
--   Griffe     : MeshPart « Griffe » (talon ivoire recourbé vers -Z), « Socle » (doigt de pierre écailleux)
-- Lot 23 : <Nom>Legere = la même sculpture en cinq fois moins de triangles (tools/studio/install_sculptures_legeres.luau),
-- prise sous LEGERE_SOUS studs : une base complète en porte 41, soit 337 000 triangles avec les originaux.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Neon = require(ReplicatedStorage.Shared.Util.Neon)

local Sculptures = {}

local LEGERE_SOUS = 10 -- studs : les statues du portail de l'arène et de la porte 1 (15 et 17) gardent l'original

export type Teintes = { [string]: { couleur: Color3, matiere: Enum.Material } }

local DEFAUT: { [string]: Teintes } = {
	TeteDragon = {
		Tete = { couleur = Color3.fromRGB(168, 156, 142), matiere = Enum.Material.Slate },
		Cornes = { couleur = Color3.fromRGB(232, 222, 198), matiere = Enum.Material.Marble },
		Yeux = { couleur = Neon.BRAISE, matiere = Enum.Material.Neon },
	},
	Griffe = {
		Griffe = { couleur = Color3.fromRGB(232, 222, 198), matiere = Enum.Material.Marble },
		Socle = { couleur = Color3.fromRGB(130, 114, 102), matiere = Enum.Material.Slate },
	},
}

function Sculptures.disponible(nom: string): boolean
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local decor = assets and assets:FindFirstChild("Decor")
	local m = decor and decor:FindFirstChild(nom)
	return m ~= nil and m:IsA("Model")
end

-- Pose la sculpture `nom` : base au sol en cf (avant = -Z de cf), plus grande dimension = taille (studs).
-- teintes : couleurs et matériaux par MeshPart (sinon DEFAUT). Décor sans collision, ni requête, ni contact.
function Sculptures.poser(parent: Instance, nom: string, cf: CFrame, taille: number, teintes: Teintes?): Model?
	if not Sculptures.disponible(nom) then
		return nil
	end
	local decor = (ReplicatedStorage :: any).Assets.Decor
	local legere = if taille < LEGERE_SOUS then decor:FindFirstChild(nom .. "Legere") else nil
	local m = (legere or decor[nom]):Clone() :: Model
	m.Name = nom
	local _, t = m:GetBoundingBox()
	local plus = math.max(t.X, t.Y, t.Z)
	if plus > 0 then
		m:ScaleTo(m:GetScale() * taille / plus)
	end
	local regles = teintes or DEFAUT[nom] or {}
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			local r = regles[d.Name] or (DEFAUT[nom] or {})[d.Name]
			if r then
				d.Color = r.couleur
				d.Material = r.matiere
			end
			if d.Size.Magnitude < 6 then
				d.CastShadow = false
			end
		end
	end
	m:PivotTo(cf)
	m.Parent = parent
	return m
end

return Sculptures
