--!strict
-- Arène : file d'attente et appariement des duels classés sur un serveur (logique pure). PROVISOIRE.
-- Fenêtre de cote ±50 qui s'élargit de 25 toutes les 5 s (plafond ±300) ; même adversaire au plus 2 fois par heure ;
-- au-delà du délai sans adversaire présent, le joueur est apparié à un Reflet (IA, clairement signalé).

local AreneFile = {}

export type Entree = { id: number, cote: number, depuis: number }
export type Rencontre = { a: number, b: number, t: number }

function AreneFile.fenetre(e: Entree, maintenant: number, cfg: any): number
	local f = cfg.File
	local pas = math.floor(math.max(0, maintenant - e.depuis) / f.PasElargissement)
	return math.min(f.FenetreMax, f.Fenetre + f.Elargissement * pas)
end

-- Nombre de rencontres récentes entre a et b (fenêtre glissante).
function AreneFile.rencontres(historique: { Rencontre }, a: number, b: number, maintenant: number, cfg: any): number
	local n = 0
	for _, r in historique do
		if
			maintenant - r.t < cfg.File.MemeAdversaireFenetre and ((r.a == a and r.b == b) or (r.a == b and r.b == a))
		then
			n += 1
		end
	end
	return n
end

function AreneFile.noter(historique: { Rencontre }, a: number, b: number, maintenant: number, cfg: any)
	table.insert(historique, { a = a, b = b, t = maintenant })
	local i = 1
	while i <= #historique do
		if maintenant - historique[i].t >= cfg.File.MemeAdversaireFenetre then
			table.remove(historique, i)
		else
			i += 1
		end
	end
end

function AreneFile.compatibles(x: Entree, y: Entree, historique: { Rencontre }, maintenant: number, cfg: any): boolean
	if x.id == y.id then
		return false
	end
	local fen = math.max(AreneFile.fenetre(x, maintenant, cfg), AreneFile.fenetre(y, maintenant, cfg))
	if math.abs(x.cote - y.cote) > fen then
		return false
	end
	return AreneFile.rencontres(historique, x.id, y.id, maintenant, cfg) < cfg.File.MemeAdversaireMax
end

-- Apparie la file : les plus anciens d'abord, avec l'adversaire compatible le plus proche en cote.
-- Retire de la file les joueurs appariés. Renvoie les paires et les joueurs dont l'attente dépasse le délai du Reflet
-- (eux aussi retirés).
function AreneFile.apparier(
	file: { Entree },
	historique: { Rencontre },
	maintenant: number,
	cfg: any
): ({ { Entree } }, { Entree })
	table.sort(file, function(x, y)
		if x.depuis ~= y.depuis then
			return x.depuis < y.depuis
		end
		return x.id < y.id
	end)
	local paires, reflets = {}, {}
	local pris: { [number]: boolean } = {}
	for i, x in file do
		if not pris[i] then
			local meilleur, ecart = nil, math.huge
			for j, y in file do
				if j ~= i and not pris[j] and AreneFile.compatibles(x, y, historique, maintenant, cfg) then
					local d = math.abs(x.cote - y.cote)
					if d < ecart then
						meilleur, ecart = j, d
					end
				end
			end
			if meilleur then
				pris[i], pris[meilleur] = true, true
				table.insert(paires, { x, file[meilleur] })
			elseif maintenant - x.depuis >= cfg.File.DelaiReflet then
				pris[i] = true
				table.insert(reflets, x)
			end
		end
	end
	for i = #file, 1, -1 do
		if pris[i] then
			table.remove(file, i)
		end
	end
	return paires, reflets
end

-- Compétence de l'IA d'un Reflet selon sa cote (bornée).
function AreneFile.competence(cote: number, cfg: any): number
	local f = cfg.File
	local x = (cote - f.CompetenceCoteBasse) / (f.CompetenceCoteHaute - f.CompetenceCoteBasse)
	return math.clamp(f.CompetenceMin + x * (f.CompetenceMax - f.CompetenceMin), f.CompetenceMin, f.CompetenceMax)
end

-- Choisit l'instantané d'équipe (Reflet) le plus proche en cote, jamais celui du joueur lui-même.
export type Instantane = { proprietaire: number, nom: string, cote: number, equipe: { any } }
function AreneFile.choisirReflet(instantanes: { Instantane }, id: number, cote: number): Instantane?
	local meilleur, ecart = nil, math.huge
	for _, s in instantanes do
		if s.proprietaire ~= id and #s.equipe > 0 then
			local d = math.abs(s.cote - cote)
			if d < ecart then
				meilleur, ecart = s, d
			end
		end
	end
	return meilleur
end

return AreneFile
