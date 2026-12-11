--!strict
-- Phase 7 (CQ performances, 4 bases pleines) : qui mérite d'être animé à cette image ?
-- · hors du champ de la caméra : ni squelette animé ni déplacement à chaque image (4 fois par seconde suffisent) ;
-- · dans le champ : les N créatures les plus proches (GraphicsProfile.creatureFull) ont leur squelette animé, les
--   créatures en vol passant avant celles au repos. Les autres continuent de se déplacer.
local Workspace = game:GetService("Workspace")

local GraphicsProfile = require(script.Parent.GraphicsProfile)

local Champ = {}
Champ.HORS_CHAMP = 0.25 -- secondes entre deux mises à jour d'une créature invisible
local PROCHE = 30 -- studs : toujours considérée visible (ombres, demi-tours de caméra)
local RECLASSEMENT = 0.4 -- secondes

local position, regard, seuil = Vector3.zero, Vector3.zAxis, -1
local candidats: { { m: Model, score: number } } = {}
local retenus: { [Model]: boolean } = {}
local prochain = 0
local temoin = false -- mesure comparative en Studio : Workspace.TestSansChamp = true désactive ce module

-- À appeler une fois par image, avant les créatures.
function Champ.image(clock: number)
	temoin = Workspace:GetAttribute("TestSansChamp") == true
	local cam = Workspace.CurrentCamera
	local cf = cam.CFrame
	position, regard = cf.Position, cf.LookVector
	local v = cam.ViewportSize
	local tv = math.tan(math.rad(cam.FieldOfView / 2))
	local diagonale = math.atan(tv * math.sqrt(1 + (v.X / math.max(1, v.Y)) ^ 2))
	seuil = math.cos(math.min(math.pi, diagonale + 0.16))
	if clock >= prochain then
		prochain = clock + RECLASSEMENT
		table.sort(candidats, function(a, b)
			return a.score < b.score
		end)
		table.clear(retenus)
		for i = 1, math.min(#candidats, GraphicsProfile.get().creatureFull) do
			retenus[candidats[i].m] = true
		end
		table.clear(candidats)
	end
end

function Champ.visible(p: Vector3): boolean
	local d = p - position
	local l = d.Magnitude
	return temoin or l < PROCHE or regard:Dot(d) > seuil * l
end

-- Créature visible : s'inscrit pour le prochain classement et dit si elle est retenue maintenant.
function Champ.animee(m: Model, dist: number, calme: boolean): boolean
	table.insert(candidats, { m = m, score = if calme then dist * 1.5 + 10 else dist })
	return temoin or retenus[m] == true
end

return Champ
