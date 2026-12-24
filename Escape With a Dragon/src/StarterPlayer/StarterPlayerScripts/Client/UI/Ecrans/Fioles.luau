--!strict
-- Sac, onglet Fioles : choisir une fiole, puis le dragon ou l'œuf qui la reçoit. Mutation garantie (serveur).
local UI = script.Parent.Parent
local Shared = game.ReplicatedStorage.Shared
local Catalog = require(Shared.Catalog)
local MutationStats = require(Shared.Logic.MutationStats)
local Commun = require(UI.Commun)
local Cartes = require(UI.Cartes)
local Donnees = require(UI.Donnees)
local Fenetre = require(UI.Fenetre)
local Kit = require(UI.Kit)
local px, dim, en, creer = Kit.px, Kit.dim, Kit.en, Kit.creer

local Ecran = { titre = "Sac", icone = "backpack", couleur = "sac", groupe = "sac" }

function Ecran.signature(s: { [string]: any }, etat: { [string]: any }): string
	local l = {}
	for id, n in s.items or {} do
		table.insert(l, id .. n)
	end
	for uid, d in s.dragons do
		table.insert(l, "d" .. uid .. d.mutation .. (d.level or 1))
	end
	for uid, e in s.eggs do
		table.insert(l, "e" .. uid .. (e.guaranteedMutation or ""))
	end
	table.sort(l)
	return (etat.fiole or "") .. "|" .. (etat.cibles or "") .. "|" .. table.concat(l, ",")
end

function Ecran.construire(ctx: Fenetre.Ctx)
	local s, etat, c = ctx.s, ctx.etat, ctx.corps
	local tel = Kit.tel()
	local miennes = {}
	for _, it in Catalog.MutationItemList do
		if ((s.items or {})[it.id] or 0) > 0 then
			table.insert(miennes, it)
		end
	end
	if #miennes == 0 then
		Commun.vide(
			c,
			"sparkle",
			"Aucune fiole pour l'instant. Une fiole donne une mutation garantie à un dragon ou à un œuf."
		)
		return
	end
	if not etat.fiole or ((s.items or {})[etat.fiole] or 0) < 1 then
		etat.fiole = miennes[1].id
	end
	local fiole = Catalog.MutationItems[etat.fiole]
	local lg = if tel then 23 else 25
	-- sous la liste : ce que fait la fiole choisie (la colonne restait vide avec une seule fiole)
	local hi, hr = 14, if tel then 4.4 else 5 -- au téléphone, avec 11, la phrase couvrait « Puissance » (audit F190)
	local zone = Kit.defile(c, en(0, 0, lg, ctx.h - hi - 0.6))
	local defile = #miennes * (hr + 0.6) > ctx.h - hi - 0.8 -- sinon les lignes prennent toute la largeur
	zone.Name = "Fioles"
	local liste = Kit.pile(zone, 0.6)
	Kit.marge(zone, 0.25, 0.25)
	for i, it in miennes do
		local a = it.id == fiole.id
		local m = Kit.MUTATION[it.applies]
		local b = creer("TextButton", nil, {
			Text = "",
			LayoutOrder = i,
			Size = dim(1, if defile then -0.9 else 0, 0, hr),
			BackgroundColor3 = Kit.PANNEAU,
		})
		Kit.coin(b, 1)
		Kit.contour(b, if a then 0.32 else 0.13, if a then Kit.OR else nil)
		local r = creer("Frame", b, {
			Position = dim(0, 0.8, 0.5, -1.5),
			Size = dim(0, 3, 0, 3),
			BackgroundColor3 = if m then m[1] else Kit.BLANC,
		})
		creer("UICorner", r, { CornerRadius = UDim.new(0.5, 0) })
		Kit.contour(r, 0.16)
		if Kit.CADRE_MUTATION[it.applies] then
			creer("UIGradient", r, { Color = Kit.CADRE_MUTATION[it.applies], Rotation = 45 })
			r.BackgroundColor3 = Kit.BLANC
		end
		Kit.icone(r, "sparkle", 2, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
		Kit.titre(
			b,
			it.name,
			1.25,
			{ Position = dim(0, 4.6, 0.5, -1.7), Size = dim(1, -8.6, 0, 1.7) },
			{ ajuste = true }
		)
		Kit.texte(
			b,
			"Mutation " .. Donnees.mutation(it.applies),
			{ t = 0.95, couleur = Kit.SOURD, ajuste = true },
			{ Position = dim(0, 4.6, 0.5, 0.1), Size = dim(1, -8.6, 0, 1.4) }
		)
		Kit.plaque(
			b,
			"× " .. s.items[it.id],
			Kit.NOIR,
			Kit.BLANC,
			1.1,
			{ AnchorPoint = Vector2.new(1, 0.5), Position = dim(1, -0.8, 0.5, 0) }
		)
		Kit.cliquable(b, "Fiole_" .. it.id, function()
			etat.fiole = it.id
			ctx.refaire()
		end)
		b.Parent = zone
	end
	local function canevas()
		zone.CanvasSize = UDim2.fromOffset(0, liste.AbsoluteContentSize.Y + px(0.6))
	end
	liste:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(canevas)
	canevas()

	do
		local mu = Catalog.Mutations[fiole.applies]
		local f = Kit.bande(c, en(0.25, ctx.h - hi, lg - 0.5, hi))
		f.Name = "EffetFiole"
		Kit.section(f, "Mutation " .. Donnees.mutation(fiole.applies), { Position = dim(0, 1, 0, 0.7) })
		local lignes = {
			{ "coin", string.format("Production × %s", Donnees.net(MutationStats.productionMult(mu))) },
			{
				"speed",
				string.format("Vitesse de vol + %d %%", math.floor((MutationStats.speed(1, mu) - 1) * 100 + 0.5)),
			},
			{ "strength", string.format("Puissance + %d", MutationStats.power(0, mu)) },
		}
		for i, l in lignes do
			Kit.puce(f, l[2], l[1], { t = 1, fond = Kit.PUITS }, { Position = dim(0, 1, 0, 1.3 + i * 2.4) })
		end
		Kit.texte(f, "Sur un dragon : tout de suite. Sur un œuf : à l'éclosion.", {
			t = 0.9,
			couleur = Kit.SOURD,
			multi = true,
		}, { Position = dim(0, 1, 1, -2.8), Size = dim(1, -2, 0, 0) })
	end

	-- cibles possibles
	local x0, ld = lg + 1.1, ctx.l - lg - 1.1
	etat.cibles = etat.cibles or "dragon"
	Kit.section(c, "Sur qui l'utiliser ?", { Position = dim(0, x0, 0, 0.4) })
	local hs = Kit.auDoigt(3)
	local choix = Kit.zone(c, en(x0 + ld - 20, 0, 20, hs))
	Kit.ligne(choix, 0, Enum.HorizontalAlignment.Right)
	Kit.segments(choix, "Cibles", { { "dragon", "Dragons" }, { "egg", "Œufs" } }, etat.cibles, {}, function(v)
		etat.cibles = v
		ctx.refaire()
	end)
	local puits = Kit.puits(c, en(x0, hs + 0.2, ld, ctx.h - hs - 0.2))
	local colonnes = if tel then 4 else 5
	local g, l, toile = Kit.grille(puits, { Name = "Cibles" }, px(ld), colonnes, 0.76)
	local cibles: { (Frame) -> Cartes.Carte } = {}
	local function appliquer(genre: string, uid: string, nom: string)
		Commun.confirmer(
			ctx,
			"Utiliser " .. fiole.name .. " ?",
			"sac",
			nom .. " reçoit la mutation " .. Donnees.mutation(fiole.applies) .. ". La fiole est consommée.",
			"Utiliser",
			"vert",
			function()
				ctx.envoyer("UseMutationItem", fiole.id, genre, uid)
			end
		)
	end
	if etat.cibles == "dragon" then
		local d = Donnees.dragons(s)
		table.sort(d, function(a, b)
			return if a.rang ~= b.rang then a.rang > b.rang else a.uid < b.uid
		end)
		for _, e in d do
			if MutationStats.canApply(e.d.mutation, fiole.applies, Catalog.mutationRank) then
				table.insert(cibles, function(case)
					return Commun.carteDragon(case, l, e, {
						clic = function()
							appliquer("dragon", e.uid, e.sp.name)
						end,
					})
				end)
			end
		end
	else
		local uids = {}
		for uid, e in s.eggs do
			if MutationStats.canApply(e.guaranteedMutation, fiole.applies, Catalog.mutationRank) then
				table.insert(uids, uid)
			end
		end
		table.sort(uids, function(a, b)
			return (tonumber(a) or 0) < (tonumber(b) or 0)
		end)
		for _, uid in uids do
			local e = s.eggs[uid]
			table.insert(cibles, function(case)
				return Cartes.oeuf(case, l, e, {
					cle = "Oeuf_" .. uid,
					clic = function()
						appliquer("egg", uid, (string.gsub(Donnees.nomOeuf(e.eggId), "^Œuf", "L'œuf")))
					end,
				})
			end)
		end
	end
	Commun.liste(ctx, g, toile, colonnes, #cibles, `{fiole.id} {etat.cibles}`, function(case, i)
		return cibles[i](case)
	end).change()
	if #cibles == 0 then
		Commun.vide(
			puits,
			if etat.cibles == "egg" then "egg" else "dragon",
			if etat.cibles == "egg"
				then "Aucun œuf ne gagnerait à recevoir cette fiole."
				else "Tes dragons ont tous une mutation au moins aussi forte."
		)
	end
end

return Ecran
